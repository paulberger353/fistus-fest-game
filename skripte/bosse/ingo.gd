class_name Ingo
extends Boss
## DJ Ibiza Ingo. Phase 1 und 2 kämpft er selbst, Phase 3 ist der Trip.

var pult: Pult
## Hier steht er, wenn er sich bedient
var pult_platz := Vector3.ZERO
## Dorthin posiert er
var publikum := Vector3.ZERO
var trip: Trip
var wirkung := ""
var wirkung_zeit := 0.0
var pose_zeit := 0.0

var _eroeffnet := false
var _schlaege := 0
var _pult_in := 0.0
var _geht_zum_pult := false
var _nimmt := -1.0
var _leer_gemerkt := false


func _init() -> void:
	super()
	kennung = "ingo"
	name_text = "DJ Detlef"
	stimme = "ingo"
	angriffe = ["ingo_staender", "ingo_platte"]


func _ready() -> void:
	super()
	leben_max = Werte.zahl(DATEI, "ingo.leben")
	leben = leben_max
	kerben = [Werte.zahl(DATEI, "ingo.phase_2"), 1.0]
	figur = Figur.spielfigur("detlef", Color.WHITE, name_text)
	figur.scale = Vector3.ONE * 1.04
	add_child(figur)
	figur.in_hand(Sache.hole_netz("mikrofonstaender"), "Right")


func beginne_kampf() -> void:
	super()
	_pult_in = Werte.zahl(DATEI, "ingo.pult_alle")


## Während des Trips zeigt die Leiste oben seine Wut-Anzeige
func anteil() -> float:
	return trip.wut / 100.0 if trip else super()


func nuechtern() -> bool:
	return phase == 2 and pult.rest() == 0 and wirkung.is_empty()


func kampftempo() -> float:
	var t := Werte.zahl(DATEI, "ingo.tempo")
	if wirkung == "kokain":
		t *= Werte.zahl(DATEI, "ingo.kokain_tempo")
	elif nuechtern():
		t *= Werte.zahl(DATEI, "ingo.nuechtern_tempo")
	return t


func waehle_angriff(weit: float) -> String:
	return "ingo_platte" if not _eroeffnet or weit >= Werte.zahl(DATEI, "ingo.platte_ab") else "ingo_staender"


func clip_fuer(name_: String) -> String:
	return "werfen" if name_ == "ingo_platte" else "staender"


func pause_nach(name_: String) -> float:
	if name_ == "ingo_platte":
		return Werte.zahl(DATEI, "ingo_platte.abstand") - Werte.zahl(DATEI, "ingo_platte.ansage")
	return super(name_)


func _kampfverhalten(delta: float) -> void:
	if phase == 3:
		return
	if wirkung_zeit > 0.0:
		wirkung_zeit -= delta
		if wirkung_zeit <= 0.0:
			wirkung = ""
			stimmhoehe = 1.0
			figur.gangart = ""
	if pose_zeit > 0.0:
		pose_zeit -= delta
		stehe()
		schaue_zu(publikum, delta)
		figur.halte("jubeln")
		return
	if _nimmt > 0.0:
		_nimm_portion(delta)
		return
	if phase == 2:
		_pult_in -= delta
		if pult.rest() == 0:
			_geht_zum_pult = false
			if not _leer_gemerkt:
				_leer_gemerkt = true
				sagt(Texte.text("ingo.pult_leer"))
		elif _pult_in <= 0.0 and angriff.is_empty():
			_geht_zum_pult = true
	if _geht_zum_pult:
		if laufe_zu(pult_platz, kampftempo()):
			_geht_zum_pult = false
			_nimmt = Werte.zahl(DATEI, "ingo.pult_nehmen")
			figur.spiele("trinken", _nimmt)
		return
	super(delta)


func _nimm_portion(delta: float) -> void:
	stehe()
	schaue_zu(pult.global_position, delta)
	_nimmt -= delta
	if _nimmt > 0.0:
		return
	_nimmt = -1.0
	_pult_in = Werte.zahl(DATEI, "ingo.pult_alle")
	wirke(pult.nimm_eine())


func wirke(was: String) -> void:
	if was.is_empty():
		return
	wirkung = was
	stimmhoehe = Werte.zahl_oder("ton", "rede.%s" % was, 1.0)
	wirkung_zeit = Werte.zahl(DATEI, "ingo.%s_dauer" % was)
	_schlaege = 0
	figur.gangart = "torkeln" if was == "schnaps" else ""
	Ton.spiele({"kokain": "schniefen", "schnaps": "gluckern", "pilze": "kauen"}[was], global_position)
	sagt(Texte.text("ingo." + was))


func triff(name_: String) -> void:
	if name_ == "ingo_platte":
		_wirf_platte()
		return
	Ton.spiele("staender", global_position)
	_schlaege += 1
	var daneben := wirkung == "schnaps" and _schlaege % 3 == 0 or wirkung == "pilze" and _schlaege % 2 == 0
	if not daneben:
		super(name_)
	if _schlaege % int(Werte.zahl(DATEI, "ingo.pose_nach")) == 0:
		pose_zeit = Werte.zahl(DATEI, "ingo.pose")
		oeffne(pose_zeit)
		sagt(Texte.zufall("ingo.pose"))


func baue_treffer(name_: String) -> Treffer:
	var t := super(name_)
	if wirkung == "schnaps":
		t.schaden *= Werte.zahl(DATEI, "ingo.schnaps_schaden")
	elif nuechtern():
		t.schaden *= Werte.zahl(DATEI, "ingo.nuechtern_schaden")
	return t


func _wirf_platte() -> void:
	if not _eroeffnet:
		sagt(Texte.text("ingo.platte"))
	_eroeffnet = true
	var von := global_position + Vector3.UP * 1.35 - global_basis.z * 0.5
	Spiel.zone.add_child(Platte.wirf(self, baue_treffer("ingo_platte"), von, Spiel.fistus.mitte()))
	Ton.spiele("platte_flug", von)


## Ein Treffer am Pult unterbricht ihn immer, auch im Taumelschutz
func _bei_treffer(t: Treffer) -> void:
	if _nimmt > 0.0:
		_nimmt = -1.0
		_pult_in = Werte.zahl(DATEI, "ingo.pult_alle")
	if t.taeter == Spiel.fistus and t.schaden > 0.0:
		Spiel.koerper.erhoehe_wahnsinn(Werte.zahl("fistus", "wahnsinn.ingo_treffer"))
	super(t)


func _bei_phase(nummer: int) -> void:
	pose_zeit = 0.0
	_geht_zum_pult = false
	_nimmt = -1.0
	if nummer == 2:
		_pult_in = Werte.zahl(DATEI, "ingo.pult_alle")
		sagt(Texte.text("ingo.phase_2"))
	else:
		wirkung = ""
		stimmhoehe = 1.0
		figur.gangart = ""
		unverwundbar = true
		Spiel.zone.beginne_trip()


func _bei_fall(t: Treffer) -> void:
	super(t)
	sagt(Texte.text("ingo.boden"), 6.0)


func gefahr() -> float:
	return super() if angriff == "ingo_staender" else 0.0
