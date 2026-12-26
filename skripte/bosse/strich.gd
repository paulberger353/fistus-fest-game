class_name Strich
extends Tuersteher
## 1,60 m, schnell, tritt gegen das Schienbein und hängt sich ans Bein, wenn Kante ausholt.

var klammert := false
var _kreist := 0.0
var _laestern := 3.0


func _init() -> void:
	super()
	kennung = "strich"
	name_text = "Kai"
	stimme = "strich"
	angriffe = ["strich_tritt"]


func _ready() -> void:
	super()
	_aufbauen("kai", Color.WHITE, 0.889)


func _hoehe() -> float:
	return 1.6


func clip_fuer(_name: String) -> String:
	return "tritt"


func kampftempo() -> float:
	return Werte.zahl(DATEI, "tuersteher.strich_tempo")


func pause_nach(_name: String) -> float:
	return Werte.zahl(DATEI, "strich_tritt.abstand") - Werte.zahl(DATEI, "strich_tritt.ansage")


## Fuchtelt eine halbe Runde versetzt, sonst stoßen sich beide im selben Moment
func streite(dauer: float) -> void:
	super(dauer)
	figur.spiele("streiten", 0.0, "", 0.5)


func klammere() -> void:
	var f := Spiel.fistus
	if not kann_handeln() or streit_zeit > 0.0 or f == null or abstand(f) > Werte.zahl(DATEI, "tuersteher.klammern") or f.raserei_zeit > 0.0:
		return
	_abbrechen()
	klammert = true
	collision_layer = 0
	f.bremse = Werte.zahl(DATEI, "tuersteher.klammern_tempo")


func lass_los() -> void:
	if not klammert:
		return
	klammert = false
	collision_layer = EBENE_FIGUREN
	if Spiel.fistus:
		Spiel.fistus.bremse = 1.0
	taumel_zeit = 0.3


func _physics_process(delta: float) -> void:
	if klammert and not liegt:
		var f := Spiel.fistus
		if f == null or f.boden_zeit > 0.0:
			lass_los()
		else:
			global_position = global_position.lerp(f.global_position + f.global_basis * Vector3(0.37, 0, 0.02), minf(delta * 20.0, 1.0))
			schaue_zu(f.global_position)
			figur.halte("bein_klammern")
			figur.laufe(0.0)
			return
	super(delta)


## Kein Schlag löst ihn, solange er hängt.
func _taumle(t: Treffer) -> void:
	if not klammert:
		super(t)


func _bei_fall(t: Treffer) -> void:
	lass_los()
	super(t)


func _kampfverhalten(delta: float) -> void:
	var f := Spiel.fistus
	_laestern -= delta
	if _laestern <= 0.0:
		_laestern = Spiel.zufall.randf_range(4.0, 8.0)
		sagt(Texte.zufall("tuersteher.laestern"))
	if not angriff.is_empty():
		_fuehre_aus(delta)
		return
	pause = maxf(pause - delta, 0.0)
	# Nie weiter als 5 m von Kante weg
	if abstand(partner) > Werte.zahl(DATEI, "tuersteher.strich_abstand") - 0.5:
		laufe_zu(partner.global_position, kampftempo())
		return
	if pause <= 0.0 and f.angreifbar():
		if abstand(f) <= Werte.zahl(DATEI, "strich_tritt.reichweite") * 0.9 and winkel_zu(f.global_position) < 40.0:
			beginne("strich_tritt")
		else:
			laufe_zu(f.global_position, kampftempo())
		return
	_kreist += delta * 1.2
	var ort := f.global_position + Vector3(sin(_kreist), 0, cos(_kreist)) * 2.2
	if ort.distance_to(partner.global_position) < Werte.zahl(DATEI, "tuersteher.strich_abstand") - 0.7:
		laufe_zu(ort, kampftempo() * 0.6)
	else:
		_kreist += delta * 4.0
		schaue_zu(f.global_position, delta)
