class_name Messerliebe
extends Node
## Was Fistus über Blondie sagt (Lastenheft A.7): beim ersten Stich eines Kampfs, wenn ihn jemand trifft,
## solange sie draußen ist, und selten, wenn sie blutig ist.

var fistus: Fistus

var _erster := true
var _stiche := 0
var _blut_pause := 0.0


func _ready() -> void:
	Ereignisse.treffer.connect(_treffer)
	fistus.angriffe.zugeschlagen.connect(_schlag)


func _physics_process(delta: float) -> void:
	_blut_pause = maxf(_blut_pause - delta, 0.0)
	if not Spiel.kampf.laeuft() and fistus.angriffe.messer_zeit <= 0.0:
		_erster = true


func _schlag(angriff: String) -> void:
	if angriff != "messer" or not _erster:
		return
	_erster = false
	_sage("fistus.blondie", "blondie")


func _treffer(t: Treffer, ziel: Node) -> void:
	if ziel == fistus:
		if t.taeter is Kaempfer and fistus.angriffe.messer_zeit > 0.0:
			_sage("fistus.blondie_getroffen", "blondie")
	elif t.taeter == fistus and t.angriff == "messer" and ziel is Kaempfer:
		_stiche += 1
		if _stiche >= Werte.zahl("sprache", "chancen.blondie_stiche") and _blut_pause <= 0.0 and _sage("fistus.blondie_blutig", "blondie_blutig"):
			_stiche = 0
			_blut_pause = Werte.zahl("sprache", "chancen.blondie_pause")


func _sage(abschnitt: String, chance: String) -> bool:
	if Spiel.zufall.randf() >= Werte.zahl("sprache", "chancen." + chance):
		return false
	fistus.sagt(Texte.zufall(abschnitt))
	# Sonst ruft er gleich FRESSE darüber
	fistus.verschiebe_spruch(Werte.zahl("sprache", "chancen.blondie_ruhe"))
	return true
