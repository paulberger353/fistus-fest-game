class_name Boss
extends Gegner
## Gemeinsame Regeln aller Bosse: Phasen mit Kerben, kurze Betäubung, begrenzter Rückstoß.

signal phase_beginnt(nummer: int)
signal besiegt

const DATEI := "bosse"

var phase := 1
## Leben, bei denen die nächste Phase beginnt, absteigend
var kerben: Array[float] = []
var kampf_laeuft := false
## Ruhezeit beim Phasenwechsel
var wechsel_zeit := 0.0
## Laufender Sturmlauf: name, richtung, rest in Metern, getroffen
var sturm := {}
## So lange lässt er sich nach einem Konter nicht noch einmal kontern
var konter_sperre := 0.0


func _init() -> void:
	super()
	ist_boss = true
	nur_ko = true
	nicht_packbar = true
	bleibt_liegen = true
	gibt_auf = false
	angriff_datei = DATEI


## Füllung der Leiste oben, 0 bis 1
func anteil() -> float:
	return leben / leben_max


func beginne_kampf() -> void:
	if kampf_laeuft or liegt:
		return
	kampf_laeuft = true
	werde_wuetend()
	Ereignisse.boss_beginnt.emit(self)


func _schadensfaktor(t: Treffer) -> float:
	var f := super(t)
	if Werte.gibt_es(DATEI, "gemeinsam.faktor_" + t.angriff):
		f *= Werte.zahl(DATEI, "gemeinsam.faktor_" + t.angriff)
	return f


func nimm_treffer(t: Treffer) -> bool:
	if wechsel_zeit > 0.0:
		return false
	t.rueckstoss = minf(t.rueckstoss, Werte.zahl(DATEI, "gemeinsam.rueckstoss"))
	return super(t)


func _physics_process(delta: float) -> void:
	konter_sperre = maxf(konter_sperre - delta, 0.0)
	super(delta)


func darf_gekontert_werden(name_: String) -> bool:
	return konter_sperre <= 0.0 and super(name_)


func konter_grundfenster() -> float:
	return Konter.wert("fenster_boss")


func konter_offen() -> float:
	return Konter.wert("offen_boss")


func werde_gekontert() -> void:
	konter_sperre = konter_offen() + Konter.wert("boss_sperre")
	super()


## Angesagte schwere Angriffe laufen weiter, auch wenn Fistus trifft
func ist_im_schweren_angriff() -> bool:
	return not sturm.is_empty() or not angriff.is_empty() and Werte.gibt_es(DATEI, angriff + ".schwer") and Werte.ja(DATEI, angriff + ".schwer")


func _taumle(t: Treffer) -> void:
	if t.taeter == Spiel.fistus and ist_im_schweren_angriff():
		return
	if not t.schwer:
		t.taumeln = 0.0
	if t.taumeln > 0.0 and _taumelschutz <= 0.0:
		super(t)
		_taumelschutz = Werte.zahl(DATEI, "gemeinsam.taumelschutz")
	elif t.betaeubt > 0.0:
		betaeube(t.betaeubt)


func betaeube(dauer: float) -> void:
	if _betaeubungsschutz > 0.0:
		return
	_betaeubungsschutz = Werte.zahl(DATEI, "gemeinsam.betaeubt_abstand")
	super(minf(dauer, Werte.zahl(DATEI, "gemeinsam.betaeubt")))


## Überschüssiger Schaden verfällt an der Kerbe.
func _bei_treffer(_t: Treffer) -> void:
	if phase <= kerben.size() and leben <= kerben[phase - 1]:
		leben = kerben[phase - 1]
		naechste_phase()


func naechste_phase() -> void:
	phase += 1
	wechsel_zeit = Werte.zahl(DATEI, "gemeinsam.phasenwechsel")
	_abbrechen()
	stehe()
	phase_beginnt.emit(phase)
	_bei_phase(phase)


func _bei_phase(_nummer: int) -> void:
	pass


func _verhalten(delta: float) -> void:
	if wechsel_zeit > 0.0:
		wechsel_zeit -= delta
		if Spiel.fistus:
			schaue_zu(Spiel.fistus.global_position, delta)
		return
	if not sturm.is_empty():
		_stuerme(delta)
	elif kampf_laeuft:
		_kampfverhalten(delta)


# --- Sturmlauf ------------------------------------------------------------

## Rennt geradeaus. tempo und weite stehen in den Werten des Angriffs.
func beginne_sturm(name_: String) -> void:
	var weg := Spiel.fistus.global_position - global_position
	weg.y = 0
	var r := weg.normalized() if weg.length() > 0.1 else -global_basis.z
	sturm = {"name": name_, "richtung": r, "rest": Werte.zahl(DATEI, name_ + ".weite"), "getroffen": false}


func _stuerme(delta: float) -> void:
	var tempo := Werte.zahl(DATEI, sturm.name + ".tempo")
	direkt = sturm.richtung * tempo
	schaue_zu(global_position + sturm.richtung, delta)
	if figur:
		figur.halte("rennen")
	sturm.rest -= tempo * delta
	var f := Spiel.fistus
	if f and not sturm.getroffen and abstand(f) < 1.2 and not f.ist_unverwundbar():
		sturm.getroffen = true
		f.nimm_treffer(baue_treffer(sturm.name).ziele(f))
	for i in get_slide_collision_count():
		var was := get_slide_collision(i).get_collider()
		if was != f and absf(get_slide_collision(i).get_normal().y) < 0.5 and not was is Kaempfer:
			if was is Zerstoerbar and was.art != "dixi":
				was.zerstoere(false)
			_sturm_vorbei(true)
			return
	if sturm.rest <= 0.0:
		_sturm_vorbei(false)


## krachte heißt: Einrichtung oder Wand hat ihn gestoppt
func _sturm_vorbei(_krachte: bool) -> void:
	sturm = {}


func _abbrechen() -> void:
	super()
	sturm = {}


func _kampfverhalten(delta: float) -> void:
	kaempfe(delta)


func _bei_fall(t: Treffer) -> void:
	super(t)
	kampf_laeuft = false
	_melde_sieg()


func _melde_sieg() -> void:
	Ereignisse.schandtat.emit("boss", global_position, self)
	Ereignisse.boss_endet.emit(self)
	besiegt.emit()
