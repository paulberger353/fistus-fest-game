class_name Holger
extends Kaempfer
## Tourmanager mit Klemmbrett. Kämpft nie, flieht zweimal und bleibt erst im Lager. Dort ruft er Leute,
## bis die Zettel am Klemmbrett alle sind. Danach geht ihm die Puste aus.

signal entkommen(wohin: String)
signal liegt_endlich

## So lange rennt er höchstens gegen ein Hindernis an
const STOCKT := 3.0

enum Lage { FLUR, FLIEHT, GARDEROBE, LAGER }

var lage := Lage.FLUR
## Schaden seit dem Betreten der Garderobe
var verlust := 0.0
var geduckt := 0.0
## Ecken des Lagers, in die er rennt
var ecken: Array[Vector3] = []
var brett: Klemmbrett
## Keine Zettel mehr: Er läuft langsam, und das Klemmbrett hilft ihm nicht mehr
var ausser_puste := false

var _wege: Array[Vector3] = []
var _wohin := ""
var _ecke := Vector3.INF
## Sekunden ohne Fortschritt auf dem Weg zur Ecke und der kürzeste Abstand bisher
var _stockt := 0.0
var _rest := INF
## So lange hält er beim Rufen das Brett hoch und bleibt dabei stehen
var _zeigt := 0.0
## Als Udo im Blick: So lange schaut er ihn sich schon an
var _mustert := 0.0
var _wild := 0.0
var _ohren := 0.0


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
	figur = Figur.spielfigur("holger", Color.WHITE, name_text)
	figur.scale = Vector3.ONE * 0.9
	add_child(figur)
	brett = Klemmbrett.neu(int(Werte.zahl("figuren", "holger.rufe")))
	figur.in_hand(brett, "Left")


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
	if not Tarnung.gilt():
		sagt(Texte.zufall("holger.flucht"))
	elif wohin == "lager":
		Spiel.zone.tarnung.sprich(self, Texte.text("double.holger_garderobe"))


func _verhalten(delta: float) -> void:
	_wild = maxf(_wild - delta, 0.0)
	if _ohren > 0.0 and lage != Lage.FLIEHT:
		_ohren -= delta
		stehe()
		figur.halte("ducken")
		return
	if Tarnung.gilt():
		_erkenne(delta)
		if lage == Lage.LAGER:
			_ecke = Vector3.INF
			geduckt = 0.0
			stehe()
			if abstand(Spiel.fistus) < 9.0:
				schaue_zu(Spiel.fistus.global_position, delta * 0.5)
			return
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


## So oft kann er noch rufen
func rufe_uebrig() -> int:
	return brett.zettel


## Reißt einen Zettel ab und ruft. Sind alle weg, geht ihm die Puste aus, und niemand kommt mehr.
func rufe() -> bool:
	if ausser_puste:
		return false
	var satz: String = Texte.alle("holger.ruft")[mini(int(Werte.zahl("figuren", "holger.rufe")) - brett.zettel, Texte.alle("holger.ruft").size() - 1)]
	if not brett.reisse_ab(0.6):
		ausser_puste = true
		figur.gangart = "torkeln"
		sagt(Texte.text("holger.leer"))
		return false
	Ton.spiele("klemmbrett", global_position)
	_zeigt = 1.5
	if not liegt:
		figur.spiele("zuprosten", _zeigt, "oben")
	sagt(satz)
	return true


func lauftempo() -> float:
	return Werte.zahl("figuren", "holger.tempo_muede" if ausser_puste else "holger.tempo") * (Werte.zahl("zonen", "tarnung.tempo_wild") if _wild > 0.0 else 1.0)


# --- Fistus als Udo, siehe Tarnung -------------------------------------------

## Wen er schon einmal selbst abbekommen hat, den erkennt er auch unter der Perücke
func kennt_ihn() -> bool:
	return Spiel.stand.merker.get("holger_kennt", false)


func _erkenne(delta: float) -> void:
	if not kennt_ihn() or lage == Lage.FLIEHT or not hat_im_blick():
		_mustert = maxf(_mustert - delta * 0.5, 0.0)
		return
	_mustert += delta
	if _mustert >= Werte.zahl("zonen", "tarnung.verrat"):
		_mustert = 0.0
		Spiel.zone.tarnung.fliege_auf("holger")


## Das war gar nicht Udo! Eine Weile rennt er schneller
func raste_aus() -> void:
	_ohren = 0.0
	if liegt:
		return
	_wild = Werte.zahl("zonen", "tarnung.wild")
	Spiel.zone.tarnung.sprich(self, Texte.text("double.holger_ertappt"))


func halte_ohren_zu(dauer: float) -> void:
	if not liegt and lage != Lage.FLIEHT:
		_ohren = dauer


## Ab dem Zwischenspeicher: Beide Fluchten sind vorbei
func schon_da(wohin: String, leben_: float) -> void:
	_wohin = wohin
	leben = clampf(leben_, 1.0, leben_max)
	_angekommen()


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
	if _zeigt > 0.0:
		_zeigt -= delta
		stehe()
		schaue_zu(f.global_position, delta)
		return
	if geduckt > 0.0:
		geduckt -= delta
		stehe()
		schaue_zu(f.global_position, delta)
		figur.halte("benommen" if ausser_puste else "ducken")
		return
	if _ecke != Vector3.INF:
		if laufe_zu(_ecke, lauftempo()):
			_ecke = Vector3.INF
			geduckt = Werte.zahl("figuren", "holger.ducken")
			Ton.spiele("klemmbrett", global_position)
			return
		var rest := weit(global_position, _ecke)
		_stockt += delta
		if rest < _rest - 0.2:
			_rest = rest
			_stockt = 0.0
		elif _stockt > STOCKT:
			_nimm_ecke(_ecke)
		return
	if abstand(f) < Werte.zahl("figuren", "holger.abstand"):
		_nimm_ecke()
		if _ecke.distance_to(global_position) < 1.0:
			geduckt = Werte.zahl("figuren", "holger.ducken")
			_ecke = Vector3.INF
		return
	stehe()
	schaue_zu(f.global_position, delta)
	figur.halte("winken")


## Die Ecke, die am weitesten von Fistus weg ist. Kommt er dort nicht hin, eine andere.
func _nimm_ecke(ausser := Vector3.INF) -> void:
	var f := Spiel.fistus.global_position
	_ecke = Vector3.INF
	for e in ecken:
		if e != ausser and (_ecke == Vector3.INF or e.distance_to(f) > _ecke.distance_to(f)):
			_ecke = e
	_stockt = 0.0
	_rest = INF


func _schadensfaktor(t: Treffer) -> float:
	return super(t) * (Werte.zahl("figuren", "holger.ducken_faktor") if geduckt > 0.0 and not ausser_puste else 1.0)


func nimm_treffer(t: Treffer) -> bool:
	var vorher := leben
	if not super(t):
		return false
	verlust += vorher - leben
	if t.taeter == Spiel.fistus:
		Spiel.stand.merker["holger_kennt"] = true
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
