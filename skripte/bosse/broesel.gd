class_name Broesel
extends Boss
## Security-Chef vor der Backstage-Tür. Vor der gewonnenen Prügelei nimmt er Fistus nicht ernst.

## Fistus spricht ihn an, schlägt ihn oder greift nach dem Shake
signal angesprochen

## Hocker mit dem Shake, stellt die Zone hin
var hocker: Zerstoerbar
var shake_da := true
var schnell := false
var ernst := false

var _faust_links := false
var _griff_in := 0.0
var _ramme_in := 0.0
var _wild_in := 0.0
var _haelt := 0.0
var _wild := 0.0
var _wild_treffer := 0.0
var _schluchzt := 0.0
var _trinkt := -1.0
var _geht_trinken := false


func _init() -> void:
	super()
	kennung = "broesel"
	name_text = "Albrecht"
	stimme = "broesel"
	angriffe = ["broesel_faust"]


func _ready() -> void:
	super()
	leben_max = Werte.zahl(DATEI, "broesel.leben")
	leben = leben_max
	kerben = [Werte.zahl(DATEI, "broesel.phase_2"), Werte.zahl(DATEI, "broesel.phase_3")]
	figur = Figur.spielfigur("chef", Color("#4a4a58"), name_text)
	figur.scale = Vector3.ONE * 1.17
	figur.grundhaltung = "arme_verschraenkt"
	add_child(figur)
	_griff_in = Werte.spanne(DATEI, "broesel.griff")
	_ramme_in = 2.0
	_wild_in = 2.0


func _hoehe() -> float:
	return 2.1


func hinweis(f: Node3D) -> String:
	return Texte.text("wort.ansprechen") if not kampf_laeuft and not liegt else super(f)


func benutze(f: Node3D) -> void:
	if liegt:
		super(f)
	else:
		angesprochen.emit()


func beleidigt() -> void:
	if not kampf_laeuft:
		angesprochen.emit()


func angepinkelt() -> void:
	beleidigt()


func beklaut(_was: String) -> void:
	pass


func beruhige_dich() -> void:
	pass


func nimm_treffer(t: Treffer) -> bool:
	if not kampf_laeuft:
		if t.taeter == Spiel.fistus and not liegt:
			angesprochen.emit()
		if not kampf_laeuft:
			return false
	return super(t)


func beginne_kampf() -> void:
	if kampf_laeuft or liegt:
		return
	super()
	figur.grundhaltung = "stehen"
	pause = 1.5
	sagt(Texte.text("broesel.phase_1" if shake_da else "broesel.shake_vorher"))


func kampftempo() -> float:
	return Werte.zahl(DATEI, "broesel.tempo") * (Werte.zahl(DATEI, "broesel.shake_tempo") if schnell else 1.0)


func pause_nach(name_: String) -> float:
	return Werte.spanne(DATEI, "broesel_faust.pause") if name_ == "broesel_faust" else 1.2


func clip_fuer(name_: String) -> String:
	match name_:
		"broesel_griff": return "packen" if Bewegungen.gibt_es("packen") else "schieben"
		"broesel_ramme": return ""
		"broesel_wild": return "rundumschlag"
	_faust_links = not _faust_links
	return "schlag_links" if _faust_links else "schlag_rechts"


func _bei_phase(nummer: int) -> void:
	if nummer == 2:
		if shake_da:
			sagt(Texte.text("broesel.phase_2"))
			_geht_trinken = true
		else:
			sagt(Texte.text("broesel.shake_weg"))
	else:
		if _geht_trinken:
			verliere_shake()
		_geht_trinken = false
		_trinkt = -1.0
		sagt(Texte.text("broesel.phase_3"))
		Ton.spiele("stoff_reisst", global_position)
		Ton.stimme(self, "heulen")


## Geklaut, umgekippt oder ausgetrunken
func verliere_shake() -> void:
	shake_da = false
	if _geht_trinken and kampf_laeuft and phase == 2:
		_geht_trinken = false
		_trinkt = -1.0
		sagt(Texte.text("broesel.shake_weg"))


func _kampfverhalten(delta: float) -> void:
	var f := Spiel.fistus
	_griff_in -= delta
	_ramme_in -= delta
	_wild_in -= delta
	if _haelt > 0.0:
		_halte_fistus(delta)
		return
	if _wild > 0.0:
		_schlage_um_sich(delta)
		return
	if _schluchzt > 0.0:
		_schluchzt -= delta
		stehe()
		figur.halte("kopfschuetteln")
		return
	if _geht_trinken:
		_trinke(delta)
		return
	if angriff.is_empty() and f.angreifbar():
		var weit := abstand(f)
		if phase == 3 and _wild_in <= 0.0 and weit < 3.5:
			beginne("broesel_wild")
			return
		if phase == 2 and _ramme_in <= 0.0 and weit >= Werte.zahl(DATEI, "broesel.ramme_ab") and weit < 9.0:
			beginne("broesel_ramme")
			return
		if phase < 3 and _griff_in <= 0.0 and weit <= Werte.zahl(DATEI, "broesel_griff.reichweite"):
			beginne("broesel_griff")
			return
	super(delta)


func triff(name_: String) -> void:
	var f := Spiel.fistus
	match name_:
		"broesel_griff":
			_griff_in = Werte.spanne(DATEI, "broesel.griff")
			if abstand(f) <= Werte.zahl(DATEI, "broesel_griff.reichweite") and winkel_zu(f.global_position) < 60.0 and not f.ist_unverwundbar():
				_haelt = Werte.zahl(DATEI, "broesel_griff.haelt")
				f.brich_ab()
				f.gehalten = true
		"broesel_ramme":
			_ramme_in = Werte.spanne(DATEI, "broesel.ramme")
			beginne_sturm(name_)
		"broesel_wild":
			_wild = Werte.zahl(DATEI, "broesel_wild.dauer")
			_wild_treffer = 0.0
		_: super(name_)


func _halte_fistus(delta: float) -> void:
	var f := Spiel.fistus
	_haelt -= delta
	stehe()
	f.global_position = f.global_position.lerp(global_position - global_basis.z * 1.0, minf(delta * 10.0, 1.0))
	figur.halte("tragen")
	if _haelt <= 0.0:
		f.gehalten = false
		figur.spiele("werfen", 0.6)
		f.nimm_treffer(baue_treffer("broesel_griff").ziele(f))


func _schlage_um_sich(delta: float) -> void:
	var f := Spiel.fistus
	_wild -= delta
	_wild_treffer -= delta
	rotation.y += delta * 9.0
	figur.halte("raserei")
	var weg := f.global_position - global_position
	weg.y = 0
	if weg.length() > 0.8:
		direkt = weg.normalized() * kampftempo() * 0.8
	if _wild_treffer <= 0.0 and abstand(f) <= Werte.zahl(DATEI, "broesel_wild.reichweite") and f.nimm_treffer(baue_treffer("broesel_wild").ziele(f)):
		_wild_treffer = 0.8
	if _wild <= 0.0:
		_wild_in = Werte.spanne(DATEI, "broesel.wild")
		_schluchzt = Werte.zahl(DATEI, "broesel_wild.schluchzen")
		oeffne(_schluchzt)
		Ton.stimme(self, "schluchzen")


func _trinke(delta: float) -> void:
	if _trinkt < 0.0:
		if abstand_zum(hocker.global_position) < 1.5 or laufe_zu(hocker.global_position, kampftempo() * 1.5):
			_trinkt = Werte.zahl(DATEI, "broesel.shake")
			oeffne(_trinkt)
			figur.spiele("trinken", _trinkt)
			Ton.spiele("schluerfen", global_position)
		return
	stehe()
	_trinkt -= delta
	if _trinkt <= 0.0:
		_trinkt = -1.0
		_geht_trinken = false
		shake_da = false
		schnell = true
		Spiel.zone.shake_getrunken()


func abstand_zum(ort: Vector3) -> float:
	return Vector2(ort.x - global_position.x, ort.z - global_position.z).length()


func _abbrechen() -> void:
	super()
	_wild = 0.0
	if _haelt > 0.0:
		_haelt = 0.0
		Spiel.fistus.gehalten = false


## Klaps und Wurf auf die Tanzfläche, ohne Schaden
func klaps(ziel: Vector3) -> void:
	var f := Spiel.fistus
	schaue_zu(f.global_position)
	figur.spiele("werfen", 0.8)
	Ton.spiele("klatschen_klaps", f.global_position)
	Ton.stimme(self, "lachen")
	var weg := ziel - f.global_position
	weg.y = 0
	f.brich_ab()
	# Der Stoß klingt mit dem Faktor 5 je Sekunde ab, also fliegt er ein Fünftel davon in Metern
	f.stosse(weg.normalized() * Werte.zahl("zonen", "zone2.wurf") * 5.0)
	f.stuerze(0.8)


func _bei_fall(t: Treffer) -> void:
	super(t)
	sagt(Texte.text("broesel.boden"))


func ist_im_schweren_angriff() -> bool:
	return _wild > 0.0 or _haelt > 0.0 or super()


func soll_ausweichen() -> bool:
	return not sturm.is_empty() and not sturm.getroffen or _wild > 0.0 and Spiel.fistus.ausweich_pause <= 0.0 or super()


func gefahr() -> float:
	return 2.5 if not sturm.is_empty() or _wild > 0.0 else super()
