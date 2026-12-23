class_name Holger
extends Kaempfer
## Tourmanager mit Klemmbrett. Kämpft nie, flieht zweimal und bleibt erst im Lager.

signal entkommen(wohin: String)
signal liegt_endlich

enum Lage { FLUR, FLIEHT, GARDEROBE, LAGER }

var lage := Lage.FLUR
## Schaden seit dem Betreten der Garderobe
var verlust := 0.0
var geduckt := 0.0
## Ecken des Lagers, in die er rennt
var ecken: Array[Vector3] = []

var _wege: Array[Vector3] = []
var _wohin := ""
var _ecke := Vector3.INF


static func neuer() -> Holger:
	var h := Holger.new()
	h.kennung = "holger"
	h.name_text = "Holger"
	h.stimme = "holger"
	h.leben = Werte.zahl("figuren", "holger.leben")
	h.leben_max = h.leben
	h.nur_ko = true
	h.nicht_packbar = true
	h.bleibt_liegen = true
	return h


func _ready() -> void:
	super()
	figur = Figur.spielfigur("gast", Color("#8a8a55"), name_text)
	figur.scale = Vector3.ONE * 0.9
	add_child(figur)
	figur.in_hand(Bau.klotz(Vector3.ZERO, Vector3(0.24, 0.32, 0.03), Color("#8a6a40")), "Left")


func _hoehe() -> float:
	return 1.62


## Rennt über diese Punkte und ist so lange unverwundbar
func fliehe(wege: Array[Vector3], wohin: String) -> void:
	lage = Lage.FLIEHT
	_wege = wege.duplicate()
	_wohin = wohin
	unverwundbar = true
	collision_layer = 0
	taumel_zeit = 0.0
	betaeubt_zeit = 0.0
	sagt(Texte.zufall("holger.flucht"))


func _verhalten(delta: float) -> void:
	match lage:
		Lage.FLIEHT:
			if _wege.is_empty():
				_angekommen()
			elif laufe_zu(_wege[0], Werte.zahl("figuren", "holger.fluchttempo")):
				_wege.remove_at(0)
		Lage.LAGER:
			_weiche_aus(delta)
		_:
			stehe()
			if Spiel.fistus:
				schaue_zu(Spiel.fistus.global_position, delta * 0.5)


func _angekommen() -> void:
	unverwundbar = false
	collision_layer = EBENE_FIGUREN
	lage = Lage.GARDEROBE if _wohin == "garderobe" else Lage.LAGER
	verlust = 0.0
	nicht_packbar = lage != Lage.LAGER
	stehe()
	entkommen.emit(_wohin)


## Rennt vor Fistus weg und duckt sich in jeder Ecke hinter das Klemmbrett
func _weiche_aus(delta: float) -> void:
	var f := Spiel.fistus
	if geduckt > 0.0:
		geduckt -= delta
		stehe()
		schaue_zu(f.global_position, delta)
		figur.halte("ducken")
		return
	if _ecke != Vector3.INF:
		if laufe_zu(_ecke, Werte.zahl("figuren", "holger.tempo")):
			_ecke = Vector3.INF
			geduckt = Werte.zahl("figuren", "holger.ducken")
			Ton.spiele("klemmbrett", global_position)
		return
	if abstand(f) < Werte.zahl("figuren", "holger.abstand"):
		_ecke = ecken[0]
		for e in ecken:
			if e.distance_to(f.global_position) > _ecke.distance_to(f.global_position):
				_ecke = e
		if _ecke.distance_to(global_position) < 1.0:
			geduckt = Werte.zahl("figuren", "holger.ducken")
			_ecke = Vector3.INF
		return
	stehe()
	schaue_zu(f.global_position, delta)
	figur.halte("rufen")


func _schadensfaktor(t: Treffer) -> float:
	return super(t) * (Werte.zahl("figuren", "holger.ducken_faktor") if geduckt > 0.0 else 1.0)


func nimm_treffer(t: Treffer) -> bool:
	var vorher := leben
	if not super(t):
		return false
	verlust += vorher - leben
	return true


func _bei_treffer(t: Treffer) -> void:
	if lage != Lage.LAGER:
		leben = maxf(leben, Werte.zahl("figuren", "holger.mindestens"))
	elif t.schwer and leben > 0.0 and betaeubt_zeit <= 0.0:
		var dauer := Werte.zahl("figuren", "holger.liegt")
		t.betaeubt = maxf(t.betaeubt, dauer)
		geduckt = 0.0
		_ecke = Vector3.INF


func _bei_fall(_t: Treffer) -> void:
	sagt(Texte.text("holger.boden"))
	liegt_endlich.emit()
