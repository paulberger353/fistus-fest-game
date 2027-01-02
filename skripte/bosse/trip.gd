class_name Trip
extends Node
## Ingos dritte Phase: Übergang, drei Ingos, Udos Rest sinkt mit jeder Wut, Ausrasten, harter Schnitt.

signal vorbei

enum Teil { UEBERGANG, KAMPF, WARTET, RASTET_AUS, VORBEI }

var wut := 0.0
var teil := Teil.UEBERGANG
var ingos: Array[TripIngo] = []
var ingo: Ingo
var welt: Tripwelt

const PAARE := 6

var riese: Riesenkopf
## So viele Wortwechsel gab es schon
var paare := 0

var _bereit := false
var _paar_in := 0.0
var _antwort := ""
var _antwort_in := -1.0
var _laestern_in := 1.0
## Wut aus Treffern, die noch nicht verrechnet ist
var _offen := 0.0
var _blinkt := 0.0
## So lange steht Udo schon am Ende, ohne dass die Taste kommt
var _wartet := 0.0


static func neu(ingo_: Ingo) -> Trip:
	var t := Trip.new()
	t.ingo = ingo_
	return t


func _ready() -> void:
	Spiel.koerper.steht_still = true
	# Im Trip schreit sie nur noch, Hinweise und Hetze sind aus
	Spiel.zone.krawatte.process_mode = Node.PROCESS_MODE_DISABLED
	Ereignisse.krawatte.emit("", 0.0)
	Ton.musik("")
	_beginne.call_deferred()


## Erst die Szene, dann steigt der Wahnsinn. Fehlt der Amoklauf noch, kommt jetzt ihr Moment.
func _beginne() -> void:
	await Uebergang.neu(ingo).starte(Spiel.zone)
	if is_inside_tree():
		Spiel.koerper.mindestens_wahnsinn(Werte.zahl("bosse", "trip.wahnsinn"))
		_bereit = true


## Udos Rest für die Leiste oben, 0 bis 1
func rest() -> float:
	return Werte.zahl("bosse", "trip.leiste_ab") * (1.0 - wut / 100.0)


func _physics_process(delta: float) -> void:
	match teil:
		Teil.UEBERGANG:
			if _bereit and Spiel.szene == null:
				if Spiel.kann("raserei"):
					_verwandle()
				else:
					# Ohne ihn ginge es hier nie weiter, darum wartet er nicht auf eine ruhige Sekunde
					Spiel.lerne_sofort("raserei")
		Teil.KAMPF:
			_sammle(delta)
			_rede(delta)
		Teil.WARTET:
			_warte(delta)
			_rede(delta)
		Teil.RASTET_AUS:
			if Spiel.fistus.raserei_zeit <= 0.0:
				_schnitt()


func _verwandle() -> void:
	teil = Teil.KAMPF
	Spiel.kampf.ruhe = 0.0
	ingo.visible = false
	ingo.collision_layer = 0
	Spiel.zone.anzeige.trip = 1.0
	welt = Tripwelt.new()
	Spiel.zone.add_child(welt)
	riese = Riesenkopf.new()
	Spiel.zone.add_child(riese)
	Ton.musik("trip")
	_paar_in = Werte.zahl("bosse", "trip.rede_erst")
	for i in 3:
		var t := TripIngo.neu(i == 2, Vector3(-3.5 + i * 3.5, ingo.global_position.y, -16.2 + (i % 2) * 1.4))
		t.getroffen.connect(_bei_treffer)
		t.verliert.connect(func(anzahl: int) -> void: Tripbeute.streue(t.mitte(), anzahl))
		Spiel.zone.add_child(t)
		ingos.append(t)


## Krawatte und Blondie, sechs Paare in fester Reihenfolge, danach schweigen beide. Dazwischen lästert der Kopf am Himmel.
func _rede(delta: float) -> void:
	if _antwort_in > 0.0:
		_antwort_in -= delta
		if _antwort_in <= 0.0:
			Ereignisse.krawatte_schreit.emit(_antwort, Sprechblasen.dauer_fuer(_antwort))
			Ton.spiele("krawatte_fauchen", null, "stimmen", "Stimmen")
	_paar_in -= delta
	if _paar_in <= 0.0:
		_paar_in = Spiel.zufall.randf_range(Werte.zahl("bosse", "trip.rede_von"), Werte.zahl("bosse", "trip.rede_bis"))
		if paare < PAARE:
			paare += 1
			_beginne_paar()
	_laestern_in -= delta
	if _laestern_in <= 0.0:
		_laestern_in = Werte.zahl("bosse", "trip.laestern_alle")
		riese.laestere()


func _beginne_paar() -> void:
	var teile := Texte.dialog(Texte.text("trip.%d" % paare))
	var satz: String = teile[0].text
	var lang := maxf(Sprechblasen.dauer_fuer(satz), Ton.satzlaenge("blondie", satz) + 0.3)
	Ereignisse.blondie.emit(satz, lang)
	Ton.erzaehle("blondie", satz, "Hall")
	_antwort = teile[1].text
	_antwort_in = minf(lang * 0.6, 2.6)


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
		_am_ende()


## Udos Leiste ist leer: Die falschen platzen ein letztes Mal und bleiben weg, der echte wankt nur noch.
func _am_ende() -> void:
	teil = Teil.WARTET
	_wartet = 0.0
	for i in ingos:
		i.gib_auf()
	riese.verstummt = true
	Ton.spiele("anschwellen")


## Die Taste blinkt, bis er ausrastet. Drückt niemand, rastet er nach einer Weile von selbst aus.
func _warte(delta: float) -> void:
	Spiel.koerper.wut = 100.0
	# Udo ist fertig. Wer die Taste erst suchen muss, stirbt dabei nicht mehr.
	Spiel.fistus.schutz_zeit = maxf(Spiel.fistus.schutz_zeit, 0.5)
	_blinkt -= delta
	if _blinkt <= 0.0:
		_blinkt = 1.0
		Spiel.zone.anzeige.zeige_mitte("", "{taste:raserei}", "", 0.65)
	_wartet += delta
	if _wartet >= Werte.zahl("bosse", "trip.selbst") and Spiel.fistus.raserei_zeit <= 0.0 and Spiel.szene == null:
		Spiel.fistus.beginne_raserei()
	if Spiel.fistus.raserei_zeit > 0.0:
		teil = Teil.RASTET_AUS
		Spiel.fistus.amoklauf.nur_noch(Werte.zahl("bosse", "trip.ausrasten"))
		Ton.spiele("anschwellen")


func _schnitt() -> void:
	teil = Teil.VORBEI
	for i in ingos:
		i.queue_free()
	ingos.clear()
	for n: Node in [welt, riese]:
		if is_instance_valid(n):
			n.queue_free()
	for n in get_tree().get_nodes_in_group("spuckplatten") + get_tree().get_nodes_in_group("tripbeute"):
		n.queue_free()
	Spiel.zone.anzeige.trip = 0.0
	Spiel.zone.anzeige.blasen.leere()
	Spiel.zone.krawatte.process_mode = Node.PROCESS_MODE_INHERIT
	Ton.musik("")
	vorbei.emit()


## Für den Testspieler
func echter() -> TripIngo:
	for i in ingos:
		if i.echt:
			return i
	return null
