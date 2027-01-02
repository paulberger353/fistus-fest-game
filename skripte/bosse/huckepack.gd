class_name Huckepack
extends Boss
## Strich reitet auf Kante. Wer beim Sturmlauf im letzten Moment ausweicht, lässt sie blind gegen die Wand rennen.

## Die Hälfte des Lebens ist weg
signal haelfte

## Kais Ursprung über Janniks: Er sitzt ihm im Nacken
## So sitzt Kai im Nacken: Hüfte neben Janniks Halsansatz, und Hüfte neben Kais eigenem Ursprung
const AM_NACKEN := Vector3(0, 0.05, 0.13)
const HUEFTE := Vector3(0, 0.80, 0)
## So weit legt er sich mit Jannik nach vorn und zur Seite, 1 wäre ganz
const NEIGT_SICH := 0.55

var strich: Node3D
var blind_lauf := 0.0
var _sturm_in := 0.0
var _becher_in := 0.0
var _becher_ansage := 0.0
var _zweiter := 0.0
var _haelfte_gemeldet := false
var _reiter: Figur
var _sattel: Sattel


func _init() -> void:
	super()
	kennung = "huckepack"
	name_text = "Jannik"
	stimme = "kante"
	angriffe = ["huckepack_doppel"]


func _ready() -> void:
	super()
	leben_max = Werte.zahl(DATEI, "huckepack.leben")
	leben = leben_max
	figur = Figur.spielfigur("kante")
	figur.scale = Vector3.ONE * 1.139
	add_child(figur)
	_reiter = Figur.spielfigur("kai", Color.WHITE, Texte.text("boss.huckepack"))
	_reiter.scale = Vector3.ONE * 0.889
	_reiter.grundhaltung = "huckepack_oben"
	_sattel = Sattel.new()
	_sattel.duo = self
	add_child(_sattel)
	_sattel.add_child(_reiter)
	figur.halte_oben("huckepack_unten")
	strich = Node3D.new()
	strich.set_script(load("res://skripte/figuren/stimme.gd"))
	strich.stimme = "strich"
	strich.position.y = 0.6
	add_child(strich)
	_sturm_in = Werte.spanne(DATEI, "huckepack.sturm")
	_becher_in = Werte.zahl(DATEI, "huckepack.becher_abstand")
	Spiel.fistus.ausgewichen.connect(_bei_ausweichen)


func _physics_process(delta: float) -> void:
	super(delta)
	if not liegt:
		_reiter.laufe(0.0)


## Kai macht jede Bewegung von Jannik mit
func reite() -> void:
	var s := figur.skelett
	var zu_mir := global_transform.affine_inverse() * s.global_transform
	var nacken := zu_mir * s.get_bone_global_pose(s.find_bone("Neck")).origin
	var huefte := zu_mir * s.get_bone_global_pose(s.find_bone("Hips")).origin
	var dreh := Basis(Quaternion.IDENTITY.slerp(Quaternion(Vector3.UP, (nacken - huefte).normalized()), NEIGT_SICH))
	_sattel.transform = Transform3D(dreh, nacken + dreh * AM_NACKEN - dreh * HUEFTE)


func _hoehe() -> float:
	return 2.05


func beginne_kampf() -> void:
	super()
	pause = 1.0


func kampftempo() -> float:
	return Werte.zahl(DATEI, "huckepack.tempo")


func clip_fuer(_name: String) -> String:
	return "haken"


func _strich_ruft() -> void:
	Ereignisse.sprechblase.emit(strich, Texte.text("huckepack.links"), 0.0)


func _kampfverhalten(delta: float) -> void:
	_sturm_in -= delta
	_wirf_becher(delta)
	if _zweiter > 0.0:
		_zweiter -= delta
		stehe()
		schaue_zu(Spiel.fistus.global_position, delta * 0.5)
		if _zweiter <= 0.0:
			figur.schlage_durch("schwinger")
			super.triff("huckepack_doppel")
		return
	if angriff.is_empty() and _sturm_in <= 0.0 and abstand(Spiel.fistus) > 2.0:
		beginne("huckepack_sturm", "")
		_strich_ruft()
		return
	super(delta)


func triff(name_: String) -> void:
	if name_ == "huckepack_sturm":
		_sturm_in = Werte.spanne(DATEI, "huckepack.sturm")
		beginne_sturm(name_)
		return
	super(name_)
	_zweiter = Werte.zahl(DATEI, "huckepack_doppel.zweiter")


func _wirf_becher(delta: float) -> void:
	if _becher_ansage > 0.0:
		_becher_ansage -= delta
		if _becher_ansage <= 0.0 and Spiel.fistus:
			var von := global_position + Vector3.UP * 2.6
			var weg := Spiel.fistus.mitte() - von
			var t := baue_treffer("huckepack_becher")
			var tempo := Werte.zahl(DATEI, "huckepack_becher.tempo")
			Spiel.zone.add_child(Geschoss.neu(t, Sache.hole_netz("becher"), von, weg.normalized() * tempo + Vector3.UP * weg.length() / tempo * 2.0))
		return
	_becher_in -= delta
	if _becher_in <= 0.0:
		_becher_in = Werte.zahl(DATEI, "huckepack.becher_abstand")
		_becher_ansage = Werte.zahl(DATEI, "huckepack_becher.ansage")
		_reiter.spiele("werfen", 0.9, "oben")


# --- Der Trick ------------------------------------------------------------

func _bei_ausweichen() -> void:
	if sturm.is_empty() or blind_lauf > 0.0 or sturm.getroffen or abstand(Spiel.fistus) > Werte.zahl(DATEI, "huckepack.trick_abstand"):
		return
	blind_lauf = Werte.zahl(DATEI, "huckepack.blind")
	sturm.getroffen = true
	sturm.rest = blind_lauf * Werte.zahl(DATEI, "huckepack_sturm.tempo")
	_blind(true)
	_strich_ruft()


## Kai klammert sich über Janniks Augen fest, der lässt die Beine los und tastet
func _blind(ja: bool) -> void:
	_reiter.grundhaltung = "augen_zuhalten" if ja else "huckepack_oben"
	figur.halte_oben("" if ja else "huckepack_unten")
	figur.gangart = "blind_rennen" if ja else ""


func _sturm_vorbei(krachte: bool) -> void:
	super(krachte)
	pause = 1.0
	if blind_lauf <= 0.0:
		return
	blind_lauf = 0.0
	_blind(false)
	Ton.spiele("wand_kracht" if krachte else "koerper_faellt", global_position)
	Ereignisse.wucht.emit(0.0, 0.3)
	var t := Treffer.neu(null, "aufprall", Werte.zahl(DATEI, "huckepack.trick_schaden"))
	nimm_treffer(t)
	if not liegt:
		oeffne(Werte.zahl(DATEI, "huckepack.trick_offen"), Werte.zahl(DATEI, "huckepack.trick_faktor"))
		betaeubt_zeit = Werte.zahl(DATEI, "huckepack.trick_offen")
		sagt(Texte.zufall("tuersteher.ups"))


func _abbrechen() -> void:
	super()
	_zweiter = 0.0
	_becher_ansage = 0.0
	if blind_lauf > 0.0:
		blind_lauf = 0.0
		_blind(false)


## Kai haut Jannik auf den Kopf, dann schwanken beide gegeneinander. Der zweite Schlag fällt aus, siehe _abbrechen.
func _bei_konter(_name: String) -> void:
	# Aufrecht, sonst kippt Kai nach vorn mit
	konter_haltung = "benommen"
	_reiter.spiele("hieb", 0.7, "oben")
	Ton.spiele("klatschen_klaps", global_position)
	var t := create_tween()
	for w: float in [0.16, -0.14, 0.09, 0.0]:
		t.tween_property(figur, "rotation:z", w, gekontert_zeit / 4.0).set_trans(Tween.TRANS_SINE)
		t.parallel().tween_property(_reiter, "rotation:z", -w * 1.6, gekontert_zeit / 4.0).set_trans(Tween.TRANS_SINE)
	sagt(Texte.text("boss.konter_huckepack"))


func _bei_treffer(t: Treffer) -> void:
	super(t)
	if not _haelfte_gemeldet and leben <= Werte.zahl(DATEI, "huckepack.messer_bei") and leben > 0.0:
		_haelfte_gemeldet = true
		haelfte.emit()


func _bei_fall(t: Treffer) -> void:
	_sattel.transform = Transform3D(Basis(), Vector3(0.9, 0, 0))
	_reiter.falle(0.5)
	super(t)


func soll_ausweichen() -> bool:
	return not sturm.is_empty() and not sturm.getroffen or super()


func gefahr() -> float:
	return 2.3 if not sturm.is_empty() else super()
