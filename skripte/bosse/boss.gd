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


func _init() -> void:
	super()
	ist_boss = true
	nur_ko = true
	nicht_packbar = true
	bleibt_liegen = true
	gibt_auf = false
	angriff_datei = DATEI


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


func _taumle(t: Treffer) -> void:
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
	if kampf_laeuft:
		_kampfverhalten(delta)


func _kampfverhalten(delta: float) -> void:
	kaempfe(delta)


func _bei_fall(t: Treffer) -> void:
	super(t)
	kampf_laeuft = false
	Ereignisse.schandtat.emit("boss", global_position, self)
	Ereignisse.boss_endet.emit(self)
	besiegt.emit()
