class_name Huckepack
extends Boss
## Strich reitet auf Kante. Wer beim Sturmlauf im letzten Moment ausweicht, lässt sie blind gegen die Wand rennen.

## Die Hälfte des Lebens ist weg
signal haelfte

var strich: Node3D
var blind_lauf := 0.0
var _sturm_in := 0.0
var _becher_in := 0.0
var _becher_ansage := 0.0
var _zweiter := 0.0
var _haelfte_gemeldet := false
var _reiter: Figur


func _init() -> void:
	super()
	kennung = "huckepack"
	name_text = "Kante"
	stimme = "kante"
	angriffe = ["huckepack_doppel"]


func _ready() -> void:
	super()
	leben_max = Werte.zahl(DATEI, "huckepack.leben")
	leben = leben_max
	figur = Figur.spielfigur("chef", Color("#8a8f9c"), "")
	figur.scale = Vector3.ONE * 1.139
	add_child(figur)
	_reiter = Figur.spielfigur("gast", Color("#d0b050"), Texte.text("boss.huckepack"))
	_reiter.scale = Vector3.ONE * 0.889
	_reiter.position = Vector3(0, 1.15, 0.1)
	_reiter.grundhaltung = "sitzen_reden"
	add_child(_reiter)
	strich = Node3D.new()
	strich.set_script(load("res://skripte/figuren/stimme.gd"))
	strich.stimme = "strich"
	strich.position.y = 0.6
	add_child(strich)
	_sturm_in = Werte.spanne(DATEI, "huckepack.sturm")
	_becher_in = Werte.zahl(DATEI, "huckepack.becher_abstand")
	Spiel.fistus.ausgewichen.connect(_bei_ausweichen)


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
	_strich_ruft()


func _sturm_vorbei(krachte: bool) -> void:
	super(krachte)
	pause = 1.0
	if blind_lauf <= 0.0:
		return
	blind_lauf = 0.0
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


func _bei_treffer(t: Treffer) -> void:
	super(t)
	if not _haelfte_gemeldet and leben <= Werte.zahl(DATEI, "huckepack.messer_bei") and leben > 0.0:
		_haelfte_gemeldet = true
		haelfte.emit()


func _bei_fall(t: Treffer) -> void:
	_reiter.position.y = 0.0
	_reiter.position.x = 0.9
	_reiter.falle(0.5)
	super(t)


func soll_ausweichen() -> bool:
	return not sturm.is_empty() and not sturm.getroffen or super()


func gefahr() -> float:
	return 2.3 if not sturm.is_empty() else super()
