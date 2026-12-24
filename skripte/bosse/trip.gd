class_name Trip
extends Node
## Ingos dritte Phase: Übergang, drei Ingos, Wut-Anzeige bis 100, Ausrasten, harter Schnitt.

signal vorbei

enum Teil { UEBERGANG, KAMPF, WARTET, RASTET_AUS, VORBEI }

var wut := 0.0
var teil := Teil.UEBERGANG
var ingos: Array[TripIngo] = []
var ingo: Ingo
var welt: Tripwelt

var _rest := 0.0
## Wut aus Treffern, die noch nicht verrechnet ist
var _offen := 0.0
var _blinkt := 0.0


static func neu(ingo_: Ingo) -> Trip:
	var t := Trip.new()
	t.ingo = ingo_
	return t


func _ready() -> void:
	_rest = Werte.zahl("bosse", "trip.uebergang")
	Spiel.koerper.steht_still = true
	ingo.sagt(Texte.text("ingo.trip"))
	Ton.musik("")
	Ton.spiele("nebelmaschine", ingo.global_position)


func _physics_process(delta: float) -> void:
	match teil:
		Teil.UEBERGANG: _gehe_ueber(delta)
		Teil.KAMPF: _sammle(delta)
		Teil.WARTET: _warte(delta)
		Teil.RASTET_AUS:
			if Spiel.fistus.raserei_zeit <= 0.0:
				_schnitt()


func _gehe_ueber(delta: float) -> void:
	_rest -= delta
	Spiel.kampf.ruhe = 0.0
	ingo.figur.halte("knien")
	if _rest <= 2.0:
		Spiel.koerper.mindestens_wahnsinn(Werte.zahl("bosse", "trip.wahnsinn"))
	# Fehlt die Raserei noch, kommt jetzt erst ihr Moment
	if _rest > 0.0 or not Spiel.kann("raserei") or Spiel.szene != null:
		return
	teil = Teil.KAMPF
	ingo.visible = false
	ingo.collision_layer = 0
	Spiel.zone.anzeige.trip = 1.0
	welt = Tripwelt.new()
	Spiel.zone.add_child(welt)
	Ton.musik("trip")
	var mitte := ingo.global_position
	for i in 3:
		var t := TripIngo.neu(i == 2, Vector3(-3.5 + i * 3.5, mitte.y, -16.2 + (i % 2) * 1.4))
		t.getroffen.connect(_bei_treffer)
		Spiel.zone.add_child(t)
		ingos.append(t)


func _bei_treffer(echt: bool) -> void:
	if teil == Teil.KAMPF:
		_offen += Werte.zahl("bosse", "trip.wut_echt" if echt else "trip.wut_falsch")


## Zeit und Treffer zusammen steigen höchstens mit der Grenze aus den Werten.
func _sammle(delta: float) -> void:
	var je_zeit := Werte.zahl("bosse", "trip.wut_zeit") * delta
	var aus_treffern := minf(_offen, Werte.zahl("bosse", "trip.wut_hoechstens") * delta - je_zeit)
	_offen -= aus_treffern
	wut = minf(wut + je_zeit + aus_treffern, 100.0)
	Spiel.koerper.wut = minf(wut, 99.0)
	if wut >= 100.0:
		teil = Teil.WARTET


## Die Taste blinkt, bis er ausrastet.
func _warte(delta: float) -> void:
	Spiel.koerper.wut = 100.0
	_blinkt -= delta
	if _blinkt <= 0.0:
		_blinkt = 1.0
		Spiel.zone.anzeige.zeige_mitte("", Texte.tastenname_fuer("raserei"), "", 0.65)
	if Spiel.fistus.raserei_zeit > 0.0:
		teil = Teil.RASTET_AUS
		Spiel.fistus.raserei_zeit = Werte.zahl("bosse", "trip.ausrasten")
		Ton.spiele("anschwellen")


func _schnitt() -> void:
	teil = Teil.VORBEI
	for i in ingos:
		i.queue_free()
	ingos.clear()
	if is_instance_valid(welt):
		welt.queue_free()
	Spiel.zone.anzeige.trip = 0.0
	Ton.musik("")
	vorbei.emit()


## Für den Testspieler
func echter() -> TripIngo:
	for i in ingos:
		if i.echt:
			return i
	return null
