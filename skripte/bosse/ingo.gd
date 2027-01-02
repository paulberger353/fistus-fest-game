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
## So lange hält er den Applaus vom Band für echt
var verbeugt_zeit := 0.0
var _posiert := false

var _eroeffnet := false
var _schlaege := 0
var _pult_in := 0.0
var _geht_zum_pult := false
var _nimmt := -1.0
var _leer_gemerkt := false
## Im Nebel schlägt er dorthin, wo er Fistus zuletzt sah
var _zuletzt := Vector3.INF
var _blick_in := 0.0
var _redet_in := 0.0
var _staub: Node3D
## So lange ist Fistus schon außer Sicht
var _allein := 0.0
const MITTE := Vector3(0, BuehnenPlan.BODEN, -18.5)


func _init() -> void:
	super()
	kennung = "ingo"
	name_text = "DJ Udo"
	stimme = "ingo"
	angriffe = ["ingo_staender", "ingo_platte"]


func _ready() -> void:
	super()
	leben_max = Werte.zahl(DATEI, "ingo.leben")
	leben = leben_max
	kerben = [Werte.zahl(DATEI, "ingo.phase_2"), 1.0]
	figur = Figur.spielfigur("udo", Color.WHITE, name_text)
	figur.scale = Vector3.ONE * 1.04
	add_child(figur)
	figur.in_hand(Sache.hole_netz("mikrofonstaender"), "Right")


func beginne_kampf() -> void:
	super()
	_pult_in = Werte.zahl(DATEI, "ingo.pult_alle")


## Im Trip zeigt die Leiste oben, was er noch aushält: Sie beginnt halb voll und sinkt mit Fistus' Wut.
func anteil() -> float:
	return trip.rest() if trip else super()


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
	# Durch das Portal geht er nicht hinterher. Wer dort knapp außer Reichweite steht, bekommt Platten.
	var am_rand := absf(global_position.x) > BuehnenPlan.UDO_RAND - 0.4 and not BuehnenPlan.auf_der_buehne(Spiel.fistus.global_position)
	var ab := reichweite("ingo_staender") if am_rand else Werte.zahl(DATEI, "ingo.platte_ab")
	return "ingo_platte" if not _eroeffnet or weit >= ab else "ingo_staender"


func clip_fuer(name_: String) -> String:
	return "werfen" if name_ == "ingo_platte" else "staender"


func pause_nach(name_: String) -> float:
	if name_ == "ingo_platte":
		return Werte.zahl(DATEI, "ingo_platte.abstand") - Werte.zahl(DATEI, "ingo_platte.ansage")
	return super(name_)


## Er verlässt die Hauptbühne nie und bleibt so weit vom Rand weg, dass sein Bauch nicht im Portal steckt.
func laufe_zu(ziel: Vector3, tempo_: float) -> bool:
	if absf(ziel.x) > BuehnenPlan.UDO_RAND:
		ziel.z = clampf(ziel.z, BuehnenPlan.PORTAL - 1.2, BuehnenPlan.PORTAL + 1.2)
		ziel.x = signf(ziel.x) * BuehnenPlan.UDO_RAND
	return super(ziel, tempo_)


func _physics_process(delta: float) -> void:
	super(delta)
	if kampf_laeuft:
		global_position.x = clampf(global_position.x, -BuehnenPlan.UDO_RAND - 0.08, BuehnenPlan.UDO_RAND + 0.08)


## Zurückgehauene Platten treffen ihn nur, wenn Fistus selbst auf der Bühne steht. Von abseits duckt er sich weg,
## sonst wäre er aus der Deckung heraus ohne Risiko zu besiegen.
func nimm_treffer(t: Treffer) -> bool:
	if t.angriff == "platte_zurueck" and not BuehnenPlan.auf_der_buehne(Spiel.fistus.global_position):
		if angriff.is_empty():
			figur.spiele("ducken", 0.5)
		return false
	return super(t)


func _kampfverhalten(delta: float) -> void:
	if phase == 3:
		return
	if wirkung_zeit > 0.0:
		wirkung_zeit -= delta
		if wirkung_zeit <= 0.0:
			_werde_klar()
	_zeige_wirkung(delta)
	verbeugt_zeit -= delta
	if verbeugt_zeit <= 0.0 and not BuehnenPlan.im_ring(Spiel.fistus.global_position):
		_bleibt_allein(delta)
		return
	_allein = 0.0
	if pose_zeit > 0.0:
		pose_zeit -= delta
		stehe()
		schaue_zu(publikum, delta)
		if not _posiert:
			_posiert = true
			figur.spiele("pose", maxf(pose_zeit, 0.5))
		return
	_posiert = false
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
	if _im_nebel(delta):
		return
	super(delta)


## Applaus vom Band: Er dreht sich zur Menge, verbeugt sich und ist offen. Falsch heißt: Gerade wirkt es nicht.
func verbeuge() -> bool:
	if not kampf_laeuft or liegt or phase > 2:
		return false
	if not angriff.is_empty():
		_abbrechen()
	_nimmt = -1.0
	_geht_zum_pult = false
	verbeugt_zeit = Werte.zahl(DATEI, "ingo.verbeugen")
	pose_zeit = verbeugt_zeit
	_posiert = false
	oeffne(pose_zeit)
	sagt(Texte.text("ingo.jubelband"))
	return true


## Fistus steckt unter der Bühne: Es dröhnt über ihm, und aus den Ritzen rieselt Staub.
func _stampfe() -> void:
	Ton.spiele("basstrommel", global_position)
	Ereignisse.wucht.emit(0.0, Werte.zahl("kampf", "wucht.wackeln_schwer") * 0.5)
	var s := CPUParticles3D.new()
	s.name = "Staub"
	s.one_shot = true
	s.explosiveness = 0.7
	s.amount = 36
	s.lifetime = 1.6
	s.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	s.emission_box_extents = Vector3(1.2, 0.02, 0.8)
	s.direction = Vector3.DOWN
	s.spread = 12.0
	s.gravity = Vector3(0, -1.6, 0)
	s.initial_velocity_min = 0.1
	s.initial_velocity_max = 0.5
	var korn := BoxMesh.new()
	korn.size = Vector3(0.02, 0.02, 0.02)
	s.mesh = korn
	s.material_override = Bau.farbe(Color("#9a8a74"))
	Spiel.zone.add_child(s)
	s.global_position = Vector3(global_position.x, BuehnenPlan.BODEN - 0.45, global_position.z)
	s.finished.connect(s.queue_free)
	s.emitting = true


## Fistus ist auf der Brücke, unter der Bühne oder an der Seite. Udo bleibt vor seinem Publikum:
## Sieht er ihn, fliegen Platten, sonst posiert er. Leben und Vorrat bleiben, wie sie sind.
func _bleibt_allein(delta: float) -> void:
	var f := Spiel.fistus
	pose_zeit = 0.0
	_geht_zum_pult = false
	_nimmt = -1.0
	if angriff == "ingo_staender":
		_abbrechen()
	if not angriff.is_empty():
		_fuehre_aus(delta)
		return
	pause = maxf(pause - delta, 0.0)
	if abstand(f) < 3.6 and absf(f.global_position.y - global_position.y) < 1.0:
		# Um die Ecke lauert er ihm nicht auf
		laufe_zu(MITTE, kampftempo())
		return
	if freie_bahn(f):
		_allein = 0.0
		stehe()
		schaue_zu(f.global_position, delta)
		if pause <= 0.0:
			beginne("ingo_platte")
		return
	_allein += delta
	if not laufe_zu(MITTE, kampftempo()):
		return
	schaue_zu(publikum, delta)
	var alle := Werte.zahl(DATEI, "ingo.allein_pose")
	if fmod(_allein, alle) < delta:
		if f.global_position.y < BuehnenPlan.BODEN - 1.0:
			_stampfe()
		figur.spiele("pose", minf(alle * 0.6, 2.5))
		if fmod(_allein, alle * 3.0) < delta:
			sagt(Texte.alle("ingo.pose")[0])


## Nebel: Er sucht die Stelle ab, an der Fistus zuletzt stand. Erst ganz nah erkennt er ihn wieder.
func _im_nebel(delta: float) -> bool:
	var f := Spiel.fistus
	var n: Nebelmaschine = Spiel.zone.get("nebel")
	if n == null or not n.dicht():
		_zuletzt = Vector3.INF
		return false
	if _zuletzt == Vector3.INF:
		_zuletzt = f.global_position
		_blick_in = Werte.zahl(DATEI, "buehne.nebel_blick")
		sagt(Texte.text("ingo.nebel"))
	_blick_in -= delta
	if abstand(f) < Werte.zahl(DATEI, "buehne.nebel_nah") or _blick_in <= 0.0:
		_blick_in = Werte.zahl(DATEI, "buehne.nebel_blick")
		_zuletzt = f.global_position
	if not angriff.is_empty():
		_fuehre_aus(delta)
		return true
	pause = maxf(pause - delta, 0.0)
	if weit(global_position, _zuletzt) > 1.5:
		laufe_zu(_zuletzt, kampftempo() * 0.7)
		return true
	stehe()
	schaue_zu(_zuletzt, delta)
	if pause <= 0.0:
		beginne("ingo_staender")
	return true


## Wohin er beim Ausholen schaut
func zielt_auf() -> Vector3:
	if _zuletzt != Vector3.INF:
		return _zuletzt
	var f := Spiel.fistus.global_position
	if wirkung == "pilze" and _daneben(_schlaege + 1):
		return f + (f - global_position).cross(Vector3.UP).normalized() * 1.6
	return f


## Der Ständer federt zurück und trifft ihn am Hut
func _bei_konter(_name: String) -> void:
	figur.spiele("staender", 0.35, "oben", 0.5)
	create_tween().tween_callback(func() -> void:
		if gekontert_zeit > 0.0:
			figur.zucke(-global_basis.z, "kopf", 0.8, true)
			Ton.spiele("klatschen_klaps", kopf())).set_delay(0.25)
	sagt(Texte.text("boss.konter_udo"))


func _daneben(schlag: int) -> bool:
	return wirkung == "schnaps" and schlag % 3 == 0 or wirkung == "pilze" and schlag % 2 == 0


func _werde_klar() -> void:
	wirkung = ""
	stimmhoehe = 1.0
	figur.gangart = ""
	figur.position = Vector3.ZERO
	if _staub:
		_staub.queue_free()
		_staub = null


## Kokain: Pulver im Gesicht, er zuckt. Pilze: Er redet mit Leuten, die nicht da sind.
func _zeige_wirkung(delta: float) -> void:
	if wirkung == "kokain":
		figur.position = Vector3(sin(wirkung_zeit * 47.0), 0, sin(wirkung_zeit * 61.0)) * 0.012
	elif wirkung == "pilze":
		_redet_in -= delta
		if _redet_in <= 0.0 and angriff.is_empty():
			_redet_in = Werte.zahl(DATEI, "ingo.pilze_redet")
			sagt(Texte.zufall("ingo.pilze_redet"))


func _pudere() -> void:
	_staub = Node3D.new()
	Kulisse.haenge_an(_staub, Kulisse.hole("udo_staub", 6, func(k: Kulisse) -> void:
		k.stoff = "hell"
		for p: Array in [[Vector3(0.0, 0.0, 0.0), 0.022], [Vector3(0.022, -0.014, -0.004), 0.018], [Vector3(-0.02, -0.018, -0.003), 0.02], [Vector3(0.034, 0.02, 0.012), 0.012], [Vector3(-0.03, 0.03, 0.01), 0.011], [Vector3(0.004, -0.045, 0.004), 0.015]]:
			k.kugel(p[0], p[1], Color("#d8d4dc"), 6)
		k.stoff = "matt"))
	figur.am_kopf(_staub, Vector3(0, 0.075, -0.135))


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
	_werde_klar()
	wirkung = was
	_redet_in = 3.0
	if was == "kokain":
		_pudere()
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
	if not _daneben(_schlaege):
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
		_werde_klar()
		unverwundbar = true
		Spiel.zone.beginne_trip()


## Was er am Boden sagt, kommt im harten Schnitt (skripte/ablauf/schnitt.gd)
func _bei_fall(t: Treffer) -> void:
	super(t)
	if Spiel.zone.get("trip") == null and not Spiel.zone.has_method("beginne_party"):
		sagt(Texte.text("ingo.boden"), 6.0)


func gefahr() -> float:
	return super() if angriff == "ingo_staender" else 0.0
