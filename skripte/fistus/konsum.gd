class_name Konsum
extends Node3D
## Führt vor, wie Fistus isst, trinkt und raucht. Hier steht je Sache ihre Bewegung, die Hände folgen ihr (ichsicht.gd).
## Alle Orte sind von der Kamera aus gemessen: x rechts, y hoch, z nach hinten, für die linke Hand. Rechts wird gespiegelt.
## Schlüssel einer Bahn: [Anteil der Dauer, Ort der Öffnung, Kippen/Gieren/Rollen in Grad]. Kippen 0 steht aufrecht, 90 liegt die Sache mit dem Boden nach vorn.

const MUND := Vector3(0.0, -0.049, -0.150)
## So tief darf die Öffnung in der Bildmitte höchstens liegen, y je z. Darunter läge sie hinter dem Porträt.
const UNTERKANTE := 0.33

const BAHN := {
	"flasche": [[0.17, Vector3(-0.050, -0.070, -0.200), Vector3(62, 26, -14)], [0.25, MUND, Vector3(84, 24, -6)], [0.45, MUND, Vector3(96, 23, -5)], [0.80, MUND, Vector3(116, 22, -4)], [0.86, Vector3(-0.04, -0.07, -0.19), Vector3(74, 24, -8)]],
	"hals": [[0.22, Vector3(-0.020, -0.060, -0.200), Vector3(72, 58, -10)], [0.32, Vector3(-0.004, -0.058, -0.165), Vector3(82, 46, -8)], [0.42, Vector3(-0.004, -0.050, -0.165), Vector3(136, 22, -8)], [0.58, Vector3(-0.004, -0.050, -0.165), Vector3(142, 20, -8)], [0.68, Vector3(-0.07, -0.08, -0.26), Vector3(66, 54, -14)], [0.90, Vector3(-0.10, -0.08, -0.30), Vector3(40, 44, -12)]],
	"dose": [[0.17, Vector3(-0.040, -0.070, -0.210), Vector3(48, 20, -10)], [0.25, Vector3(0, -0.050, -0.165), Vector3(80, 18, -5)], [0.45, Vector3(0, -0.048, -0.165), Vector3(98, 18, -4)], [0.80, Vector3(0, -0.044, -0.165), Vector3(124, 18, -4)], [0.87, Vector3(-0.04, -0.07, -0.21), Vector3(60, 20, -8)]],
	"becher": [[0.18, Vector3(-0.035, -0.070, -0.220), Vector3(34, 10, -8)], [0.26, Vector3(0, -0.040, -0.185), Vector3(56, 8, -4)], [0.45, Vector3(0, -0.036, -0.182), Vector3(74, 8, -3)], [0.80, Vector3(0, -0.028, -0.180), Vector3(102, 8, -2)], [0.87, Vector3(-0.04, -0.07, -0.22), Vector3(40, 10, -8)]],
	"shake": [[0.16, Vector3(-0.030, -0.045, -0.215), Vector3(56, 38, -6)], [0.22, Vector3(0, -0.056, -0.165), Vector3(70, 38, -4)], [0.82, Vector3(0, -0.054, -0.165), Vector3(76, 38, -4)], [0.90, Vector3(-0.05, -0.05, -0.23), Vector3(44, 34, -8)]],
	"humpen": [[0.52, Vector3(-0.04, -0.060, -0.240), Vector3(38, 10, -8)], [0.60, Vector3(0, -0.040, -0.190), Vector3(60, 8, -4)], [0.70, Vector3(0, -0.036, -0.186), Vector3(80, 8, -3)], [0.88, Vector3(0, -0.028, -0.184), Vector3(104, 8, -2)], [0.93, Vector3(-0.05, -0.08, -0.25), Vector3(40, 10, -8)]],
	"essen": [[0.10, Vector3(-0.026, -0.072, -0.285), Vector3(96, 20, -4)], [0.92, Vector3(-0.026, -0.072, -0.285), Vector3(96, 20, -4)]],
	"pilz": [[0.14, Vector3(-0.012, -0.030, -0.215), Vector3(34, 10, -10)], [0.90, Vector3(-0.012, -0.030, -0.215), Vector3(34, 10, -10)]],
	"pille": [[0.20, Vector3(-0.040, -0.090, -0.285), Vector3(26, 0, 0)], [0.44, Vector3(-0.030, -0.080, -0.265), Vector3(30, 0, 0)], [0.58, Vector3(-0.012, -0.085, -0.190), Vector3(58, 0, 0)], [0.70, Vector3(-0.02, -0.095, -0.210), Vector3(46, 0, 0)]],
	"pulver": [[0.14, Vector3(-0.020, -0.078, -0.290), Vector3(40, 0, 0)], [0.22, Vector3(-0.012, -0.070, -0.270), Vector3(44, 0, 0)], [0.70, Vector3(-0.012, -0.070, -0.270), Vector3(44, 0, 0)], [0.84, Vector3(-0.05, -0.15, -0.32), Vector3(28, 0, 0)]],
	"glimmt": [[0.12, Vector3(0.012, -0.070, -0.140), Vector3(-62, -14, 0)], [0.62, Vector3(0.012, -0.070, -0.140), Vector3(-62, -14, 0)], [0.72, Vector3(-0.100, -0.085, -0.270), Vector3(-34, 30, 26)], [0.90, Vector3(-0.110, -0.095, -0.280), Vector3(-34, 30, 26)]],
	"bong": [[0.22, Vector3(-0.02, -0.050, -0.250), Vector3(50, 12, -4)], [0.30, Vector3(0, -0.058, -0.180), Vector3(72, 36, 0)], [0.68, Vector3(0, -0.056, -0.180), Vector3(75, 36, 0)], [0.76, Vector3(-0.05, -0.09, -0.280), Vector3(46, 14, -4)]],
}

## Haltung in der Hand, wenn er nichts damit tut, vom Körper aus und für die linke Hand: Ort der Öffnung und Drehung
const RUHE := {
	"flasche": [Vector3(-0.235, -0.125, -0.420), Vector3(-6, 8, 10)],
	"hals": [Vector3(-0.255, -0.095, -0.430), Vector3(-4, 14, 8)],
	"dose": [Vector3(-0.235, -0.205, -0.400), Vector3(4, 10, 8)],
	"becher": [Vector3(-0.235, -0.205, -0.400), Vector3(6, 8, 6)],
	"shake": [Vector3(-0.235, -0.120, -0.420), Vector3(-4, 8, 10)],
	"essen": [Vector3(-0.170, -0.190, -0.340), Vector3(72, 40, 0)],
	"pilz": [Vector3(-0.215, -0.185, -0.380), Vector3(16, 10, 8)],
	"pille": [Vector3(-0.215, -0.235, -0.380), Vector3(24, 0, 0)],
	"pulver": [Vector3(-0.215, -0.235, -0.380), Vector3(28, 0, 0)],
	"glimmt": [Vector3(-0.200, -0.200, -0.360), Vector3(-34, 30, 26)],
}

## Kopf dazu: [Anteil, Drehung in Grad, Versatz]
const KOPF := {
	"flasche": [[0.0], [0.22, Vector3(-1, 0, 0)], [0.32, Vector3(5, 0, 0)], [0.78, Vector3(12, 0, 1)], [0.92, Vector3(-1, 0, 0)], [1.0]],
	"hals": [[0.0], [0.30, Vector3(-3, 0, 0)], [0.42, Vector3(21, 0, 2), Vector3(0, -0.01, 0.02)], [0.58, Vector3(19, 0, 1), Vector3(0, -0.01, 0.02)], [0.68, Vector3(-6, 0, 0), Vector3(0, -0.02, -0.02)], [1.0]],
	"dose": [[0.0], [0.22, Vector3(-1, 0, 0)], [0.32, Vector3(5, 0, 0)], [0.78, Vector3(13, 0, 0)], [0.92, Vector3(-2, 0, 0)], [1.0]],
	"becher": [[0.0], [0.24, Vector3(-3, 0, 0)], [0.78, Vector3(9, 0, 0)], [0.92, Vector3(-1, 0, 0)], [1.0]],
	"humpen": [[0.0], [0.10, Vector3(-8, -4, 0)], [0.46, Vector3(-8, -4, 0)], [0.60, Vector3(-2, 0, 0)], [0.86, Vector3(9, 0, 0)], [1.0]],
	"shake": [[0.0], [0.2, Vector3(-4, 0, 0)], [0.82, Vector3(-3, 0, 0)], [0.9, Vector3(2, 0, 0)], [1.0]],
	"pille": [[0.0], [0.25, Vector3(-4, 0, 0)], [0.46, Vector3(-3, 0, 0)], [0.60, Vector3(13, 0, 0)], [0.80, Vector3(9, 0, 0)], [1.0]],
	"pulver": [[0.0], [0.20, Vector3(-9, -4, -2), Vector3(-0.02, -0.02, -0.02)], [0.66, Vector3(-10, 5, 2), Vector3(0.02, -0.02, -0.02)], [0.76, Vector3(9, 0, 0)], [0.88, Vector3(5, 0, 0)], [1.0]],
	"glimmt": [[0.0], [0.15, Vector3(-2, 0, 0)], [0.56, Vector3(-1, 0, 0)], [0.70, Vector3(5, 0, 0)], [0.90, Vector3(3, 0, 0)], [1.0]],
	"bong": [[0.0], [0.10, Vector3(-8, 0, 0)], [0.30, Vector3(-6, 0, 0)], [0.66, Vector3(-4, 0, 0)], [0.74, Vector3(7, 0, 0)], [0.80, Vector3(2, 1, 0)], [1.0]],
	"essen": [[0.0], [1.0]],
	"pilz": [[0.0], [1.0]],
}

## Schluckmomente je Bahn, als Anteile der Dauer: von, bis, wie oft
const SCHLUCKE := {"flasche": [0.26, 0.82, 4], "dose": [0.26, 0.82, 4], "becher": [0.27, 0.82, 4], "hals": [0.42, 0.58, 1], "shake": [0.24, 0.82, 6], "humpen": [0.62, 0.89, 3]}
## Zeitpunkte, an denen er zubeißt
const BISSE := {"pizza": [0.20, 0.42, 0.64, 0.84], "doener": [0.20, 0.42, 0.64, 0.84], "bratwurst": [0.22, 0.52, 0.80], "pommes": [0.26, 0.54, 0.82], "pilz": [0.24, 0.50, 0.74]}
## Um so viel rückt das Stück je Bissen vor, damit die Bisskante am Mund liegt
const BISSTIEFE := {"pizza": 0.026, "doener": 0.018, "bratwurst": 0.030, "pilz": 0.012}

## Was er bei Dingen ohne eigene Sache in der Hand hat, je Substanz
const DING := {"zapfhahn": "humpen", "bong": "bong", "bierpong": "ballbecher", "schluck": "flasche_braun", "zug": "joint", "schnaps": "schnaps", "kokain": "tuetchen", "pilz": "pilz", "pille": "pille", "bier": "flasche_gruen"}

var fistus: Fistus
var ding: Schauding
var seite := "Left"
var bahn := ""
var substanz := ""
## Lage der Hände am Ding: Seite → [Form, Transform3D]
var griffe := {}
## Beide Hände gehören der Vorführung
var laeuft := false

var _handlung := {}
var _voll := 1.0
var _leer := 0.0
var _von_welt := Vector3.INF
var _knoten: Node3D
var _hilfe: Node3D
var _versteckt: Array[Node3D] = []
var _gebissen := 0
var _schluck := 0
var _gemeldet := {}
var _uhr := 0.0
var _schuettelt := 0.0
var _strahl: MeshInstance3D
var _flamme: Node3D
var _welche := 0
var _eigen := false
var _am_griff := Transform3D.IDENTITY


func _ready() -> void:
	top_level = true
	_flamme = Node3D.new()
	_flamme.top_level = true
	var z := MeshInstance3D.new()
	z.mesh = Feuer._baue_zacke()
	z.scale = Vector3(0.011, 0.034, 0.011)
	z.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_flamme.add_child(z)
	var licht := OmniLight3D.new()
	licht.light_color = Color("#ffb060")
	licht.light_energy = 0.5
	licht.omni_range = 0.7
	_flamme.add_child(licht)
	_flamme.visible = false
	add_child(_flamme)


## Welche Bahn zu welcher Sache gehört
static func bahn_zu(art: String) -> String:
	match art:
		"schnaps", "gin": return "hals"
		"dose": return "dose"
		"becher", "rest", "hugo", "einmachglas", "ballbecher": return "becher"
		"humpen", "shake", "pilz", "pille", "bong": return art
		"tuetchen": return "pulver"
		"joint", "zigarette": return "glimmt"
		"pizza", "doener", "bratwurst", "pommes": return "essen"
	if Gerichte.ist(art):
		return "essen"
	return "flasche"


## Wie die linke Hand die Sache hält: [Form, Griffstelle am Ding, Finger, Handfläche]. Richtungen vom Ding aus,
## bei Kleinem von der Kamera aus, wenn das Ding auf seiner Bahn ist: So deckt die Hand es nicht zu.
static func griff_zu(s: Schauding) -> Array:
	match s.art:
		"schnaps", "gin": return ["hals", Vector3(0, s.griff, 0), Vector3(-0.5, 0, -0.85), Vector3(0.85, 0, -0.5)]
		"hugo": return ["hals", Vector3(0, s.griff, 0), Vector3(-0.3, 0, -0.95), Vector3(0.95, 0, -0.3)]
		"pizza": return ["teller", Vector3(0.062, s.griff + 0.016, -0.010)] + _vom_blick(s, Vector3(0.90, 0.20, -0.38), Vector3(-0.10, 0.62, 0.78))
		"pilz": return ["spitz", Vector3(0, s.griff, 0)] + _vom_blick(s, Vector3(0.90, 0.30, -0.30), Vector3(0.25, 0.20, 0.94))
		"joint", "zigarette": return ["spitz", Vector3(0, s.griff, 0)] + _vom_blick(s, Vector3(0.45, 0.85, 0.05), Vector3(0.70, -0.30, -0.65))
		"pille": return ["teller", Vector3.ZERO, Vector3(0.25, 0, -0.97), Vector3(0, 1, 0)]
		"tuetchen": return ["teller", Vector3(-0.045, -0.010, 0.0), Vector3(0.45, 0, -0.90), Vector3(0, 1, 0)]
		"pommes": return ["teller", Vector3(-0.015, -0.006, 0.0), Vector3(0.45, 0, -0.90), Vector3(0, 1, 0)]
		"bong": return ["glas", Vector3(0, 0.200, 0), Vector3(-0.7, 0, -0.7), Vector3(0.7, 0, -0.7)]
		"humpen": return ["glas", Vector3(0, s.griff - 0.012, 0), Vector3(-0.15, 0, -1), Vector3(1, 0, -0.15)]
	var um := Basis(Vector3.UP, _spin(s.art))
	return ["glas", Vector3(0, s.griff, 0), um * Vector3(-0.45, 0, -0.9), um * Vector3(0.9, 0, -0.45)]


## Drehung des Dings um die eigene Achse, damit seine Schauseite zu sehen ist
static func _spin(art: String) -> float:
	return PI if art in ["pizza", "bratwurst", "dose"] else 0.0


static func _vom_blick(s: Schauding, finger: Vector3, flaeche: Vector3) -> Array:
	var grad: Vector3 = BAHN[bahn_zu(s.art)][1][2]
	var ding_an := (Basis.from_euler(grad * (PI / 180.0)) * Basis(Vector3.UP, _spin(s.art))).inverse()
	return [ding_an * finger, ding_an * flaeche]


## Ruhehaltung der Hand im Körperraum, für rechts gerechnet: [Ort, Drehung in Grad]
static func ruhe(s: Schauding) -> Array:
	var r: Array = RUHE.get(bahn_zu(s.art), RUHE.flasche)
	var grad: Vector3 = (r[1] as Vector3) * Vector3(1, -1, -1)
	if s.art in ["doener", "bratwurst"] or Gerichte.ist(s.art):
		grad = Vector3(20, 0, 0)
	elif s.art == "pommes":
		grad = Vector3(24, 0, 0)
	var dreh := Basis.from_euler(grad * (PI / 180.0)) * Basis(Vector3.UP, _spin(s.art))
	var t := Transform3D(dreh, _spiegel(r[0], "Right") - dreh.y * (0.0 if bahn_zu(s.art) == "glimmt" else s.hoch)) * griff_an(s, "Right")
	return [t.origin, t.basis.get_euler() * (180.0 / PI)]


static func _spiegel(v: Vector3, s: String) -> Vector3:
	return v if s == "Left" else Vector3(-v.x, v.y, v.z)


static func griff_an(s: Schauding, hand: String) -> Transform3D:
	var g := griff_zu(s)
	return Figur.handgriff(hand, g[0], _spiegel(g[1], hand), _spiegel(g[2], hand), _spiegel(g[3], hand), s.dick)


## Schaustück für die Sache in der linken Hand, auch zum bloßen Halten
static func schau(s: Sache) -> Schauding:
	if s.schlaege > 0 or not Schauding.kennt(s.art):
		return null
	var d := Schauding.neu(s.art)
	var ganz := int(Werte.zahl("substanzen", s.substanz() + ".portionen"))
	d.fuellung = stand(s.portionen, ganz)
	if s.art == "rest" and not s.kippe and d.teil("kippe"):
		d.teil("kippe").visible = false
	return d


## Füllstand bei so vielen Portionen: Voll ist nicht randvoll, leer bleibt ein Rest
static func stand(portionen: int, ganz: int) -> float:
	return 0.0 if portionen <= 0 else 0.93 * portionen / maxf(ganz, 1.0)


# --- Ablauf ------------------------------------------------------------------

## Los geht's. dauer in Sekunden, ding_name leer heißt: was in der linken Hand steckt.
func beginne(substanz_: String, ding_name := "") -> void:
	ende()
	substanz = substanz_
	_handlung = fistus.handlung
	laeuft = true
	_gemeldet = {}
	_gebissen = 0
	_schluck = 0
	_welche = 0
	_von_welt = Vector3.INF
	_knoten = null
	seite = "Left"
	_eigen = not ding_name.is_empty()
	if _eigen:
		seite = "Right" if Spiel.hand else "Left"
		if ding_name == "bong":
			seite = "Left"
		if is_instance_valid(fistus.haende.ziel) and ding_name in ["bong", "humpen", "ballbecher"]:
			_von_welt = fistus.haende.ziel.global_position
			if ding_name == "bong":
				_knoten = fistus.haende.ziel
				_knoten.visible = false
		_nimm_ding(ding_name)
	else:
		ding = fistus.haende.schauding
	if ding == null:
		laeuft = false
		return
	bahn = bahn_zu(ding.art)
	_voll = ding.fuellung
	_leer = 0.0
	if not _eigen and Spiel.hand:
		_leer = stand(Spiel.hand.portionen - 1, int(Werte.zahl("substanzen", Spiel.hand.substanz() + ".portionen")))
	if ding.art == "humpen":
		_voll = 0.93
		ding.fuellung = 0.0
	_am_griff = ding.transform
	griffe = {seite: [griff_zu(ding)[0], griff_an(ding, seite)]}
	if ding.hat_saft() and ding.art in ["flasche_gruen", "flasche_braun", "flasche_radler", "flasche_alkoholfrei"] and not _eigen and _voll > 0.9:
		_werfe(Color("#d8b040"), 1, ding.oben(), Vector3(0.4, 1.6, -0.6), 0.010, 0.8)


func andere() -> String:
	return "Right" if seite == "Left" else "Left"


func _nimm_ding(name_: String) -> void:
	_verstecke(seite)
	ding = Schauding.neu(name_)
	fistus.figur.fasse(ding, seite, griff_an(ding, seite), false)
	if ding.hat_saft():
		ding.fuellung = 0.93 if name_ != "bong" else 0.50


func _verstecke(s: String) -> void:
	var alt := fistus.figur.sache_in_hand(s)
	if alt and alt.visible and alt != ding:
		alt.visible = false
		_versteckt.append(alt)


## Hilfsding in der anderen Hand: Feuerzeug, gerollter Schein, Fritten
func _hilf(name_: String) -> void:
	if _hilfe:
		return
	_verstecke(andere())
	_hilfe = Schauding.neu(name_)
	fistus.figur.fasse(_hilfe, andere(), _hilfsgriff(name_), false)


func _hilfsgriff(name_: String) -> Transform3D:
	var h := andere()
	match name_:
		"feuerzeug": return Figur.handgriff(h, "hals", _spiegel(Vector3(0, 0.026, 0), seite), _spiegel(Vector3(-0.5, 0, -0.85), seite), _spiegel(Vector3(-0.85, 0, 0.5), seite), 0.012)
		"schein": return Figur.handgriff(h, "spitz", Vector3(0, 0.062, 0), _spiegel(Vector3(-0.95, 0.10, -0.25), seite), _spiegel(Vector3(-0.25, -0.20, -0.95), seite))
	return Figur.handgriff(h, "spitz", Vector3(0, -0.026, 0), _spiegel(Vector3(-0.97, 0.05, -0.20), seite), _spiegel(Vector3(-0.20, -0.25, -0.95), seite))


## Alles zurück, auch mitten in der Bewegung
func ende() -> void:
	if not laeuft:
		return
	laeuft = false
	_flamme.visible = false
	if is_instance_valid(_strahl):
		_strahl.queue_free()
		_strahl = null
	if is_instance_valid(_hilfe):
		_hilfe.queue_free()
	_hilfe = null
	if is_instance_valid(_knoten):
		_knoten.visible = true
	if _eigen and is_instance_valid(ding):
		ding.queue_free()
	elif is_instance_valid(ding):
		# Abgebrochen: Es ist wieder so voll wie vorher
		ding.top_level = false
		ding.transform = _am_griff
		ding.visible = true
		if Spiel.hand:
			ding.fuellung = stand(Spiel.hand.portionen, int(Werte.zahl("substanzen", Spiel.hand.substanz() + ".portionen")))
			ding.beisse(0)
	for v in _versteckt:
		if is_instance_valid(v):
			v.visible = true
	_versteckt.clear()
	ding = null
	griffe = {}


func anteil() -> float:
	if not laeuft or _handlung.is_empty():
		return 0.0
	return clampf((_handlung.zeit + (Engine.get_physics_interpolation_fraction() / Engine.physics_ticks_per_second)) / _handlung.dauer, 0.0, 1.0)


func _process(delta: float) -> void:
	_uhr += delta
	_schuettelt = maxf(_schuettelt - delta, 0.0)
	if not laeuft:
		return
	if fistus.handlung != _handlung or not is_instance_valid(ding):
		ende()
		return
	_spiele(anteil())


## Einmal je Vorführung
func _einmal(was: String) -> bool:
	if _gemeldet.has(was):
		return false
	_gemeldet[was] = true
	return true


func _spiele(u: float) -> void:
	if ding.art == "ballbecher":
		_pong(u)
		return
	if SCHLUCKE.has(bahn):
		_trinke(u)
	if bahn in ["essen", "pilz"]:
		_iss(u)
	match bahn:
		"pille": _wirf_ein(u)
		"pulver": _zieh(u)
		"glimmt": _rauche(u)
		"bong": _bong(u)
		"humpen": _zapfe(u)
	if bahn == "hals" and u > 0.62 and _einmal("schuettelt"):
		_schuettelt = 0.7
		Ton.stimme(fistus, "wuergen" if substanz == "gin" else "grunzen")
	if ding.art in ["rest", "einmachglas"] and u > 0.86 and _einmal("schuettelt"):
		_schuettelt = 0.6


func _trinke(u: float) -> void:
	var s: Array = SCHLUCKE[bahn]
	var f := clampf(inverse_lerp(s[0], s[1], u), 0.0, 1.0)
	if u < s[0]:
		return
	# In Schlucken, nicht gleichmäßig
	var n: int = s[2]
	var stufe := floorf(f * n)
	var rest := smoothstep(0.25, 0.85, f * n - stufe)
	ding.fuellung = lerpf(_voll, _leer, minf((stufe + rest) / n, 1.0))
	if int(stufe) > _schluck and stufe < n:
		_schluck = int(stufe)
		if bahn != "shake":
			_werfe(Color("#e8a030") if bahn != "hals" else Color("#d0f0ff"), 2, _zur_welt(MUND + Vector3(0, -0.010, -0.02)), Vector3(0, -0.2, -0.25), 0.0035, 0.5)
	var sahne := ding.teil("sahne")
	if sahne:
		sahne.position.y = -0.135 * (1.0 - clampf(ding.fuellung / 0.9, 0.0, 1.0))
		sahne.scale = Vector3.ONE * lerpf(0.62, 1.0, clampf(ding.fuellung / 0.9, 0.0, 1.0))


static func _bisszeiten(art: String) -> Array:
	return Gerichte.MASSE[art].zeiten if Gerichte.ist(art) else BISSE[art]


func _iss(u: float) -> void:
	var zeiten := _bisszeiten(ding.art)
	if ding.art == "pommes" and u > 0.02:
		_hilf("fritten")
		# Er hat erst etwas in den Fingern, wenn er in der Schale war
		_hilfe.visible = false
		for z: float in zeiten:
			if u > z - 0.12 and u < z:
				_hilfe.visible = true
	if _gebissen < zeiten.size() and u >= zeiten[_gebissen]:
		_gebissen += 1
		ding.beisse(_gebissen)
		var krume: Color = {"pizza": Color("#e0ac54"), "doener": Color("#d8b070"), "bratwurst": Color("#c87838"), "pommes": Color("#f6c83c"), "pilz": Color("#b08050")}.get(ding.art, Color.WHITE)
		if Gerichte.ist(ding.art):
			krume = Gerichte.MASSE[ding.art].krume
		_werfe(krume, 9, _zur_welt(Vector3(0.0, -0.085, -0.15)), Vector3(0, 0.25, -0.45), 0.0055, 0.9)
		if ding.art == "doener":
			_werfe(Color("#6cc04a"), 4, _zur_welt(Vector3(0.0, -0.085, -0.15)), Vector3(0, 0.2, -0.4), 0.007, 0.9)
		if _gebissen == zeiten.size() and ding.art != "pommes":
			ding.visible = ding.art == "bratwurst"


## Aus der Handfläche hochgeworfen und geschnappt
func _wirf_ein(u: float) -> void:
	if u > 0.46 and _einmal("fliegt"):
		var p := ding
		var welt := p.global_transform
		p.visible = false
		_hilfe = Schauding.neu("pille")
		_hilfe.top_level = true
		add_child(_hilfe)
		_hilfe.global_transform = welt
	if _hilfe and u > 0.46:
		var f := clampf((u - 0.46) / 0.14, 0.0, 1.0)
		var von := _zur_welt(Vector3(-0.030, -0.070, -0.262))
		var nach := _zur_welt(Vector3(0.0, -0.085, -0.100))
		_hilfe.global_position = von.lerp(nach, f) + Vector3.UP * sin(f * PI) * 0.055
		_hilfe.rotation += Vector3(0.21, 0.13, 0.0)
		_hilfe.visible = f < 1.0


func _zieh(u: float) -> void:
	if u > 0.02:
		_hilf("schein")
	var f := clampf(inverse_lerp(0.26, 0.66, u), 0.0, 1.0)
	ding.ziehe_linie(f)
	if u > 0.26 and u < 0.66 and int(_uhr * 30.0) % 3 == 0:
		_werfe(Color.WHITE, 1, ding.global_transform * Vector3(lerpf(0.056, -0.056, f), 0.010, 0.016), Vector3(0, 0.25, 0.1), 0.0022, 0.25)
	if u > 0.72 and _einmal("staub"):
		_qualme(4, _zur_welt(Vector3(0.0, -0.07, -0.15)), 0.25, 0.028, 0.5, Color(1, 1, 1, 0.5))


func _rauche(u: float) -> void:
	var frei := u > 0.125 and u < 0.62
	if frei != ding.top_level:
		ding.top_level = frei
		if not frei:
			ding.transform = _am_griff
	if frei:
		ding.global_transform = fistus.kamera.global_transform * lage(u)
	var zuendet := u < 0.34
	if u > 0.01 and u < 0.42 and _hilfe == null and not _gemeldet.has("weg"):
		_hilf("feuerzeug")
	_flamme.visible = u > 0.13 and zuendet and _hilfe != null
	if _flamme.visible:
		_setze_flamme(_hilfe.global_transform * Vector3(0, 0.072, 0))
	var glut := smoothstep(0.18, 0.26, u) * (0.75 + 0.25 * sin(_uhr * 23.0))
	var zieht := smoothstep(0.30, 0.38, u) * (1.0 - smoothstep(0.56, 0.64, u))
	ding.setze_glut(glut * (0.35 + zieht * 0.9))
	var asche := ding.teil("asche")
	if asche and not _gemeldet.has("asche"):
		asche.scale.y = lerpf(0.05, 1.0, smoothstep(0.30, 0.62, u))
	if u > 0.20 and int(_uhr * 60.0) % 5 == 0:
		_qualme(1, ding.global_transform * Vector3(0, ding.hoch, 0), 0.05, 0.007, 0.7, Color(0.85, 0.84, 0.9, 0.35), Vector3.UP * 0.16)
	if u > 0.42 and _einmal("weg") and _hilfe:
		_hilfe.queue_free()
		_hilfe = null
	if u > 0.68 and _einmal("aus"):
		_puste(9, 0.045)
	if u > 0.68 and u < 0.82 and int(_uhr * 60.0) % 4 == 0:
		_puste(1, 0.040)
	if u > 0.80 and _einmal("asche") and asche:
		asche.scale.y = 0.05
		_werfe(Color("#a8a29c"), 5, ding.global_transform * Vector3(0, ding.hoch, 0), Vector3(0, -0.1, 0), 0.005, 0.8)


func _bong(u: float) -> void:
	# Links hält das Rohr, rechts erst mit, dann das Feuerzeug, am Ende wieder mit
	var hilft := u > 0.28 and u < 0.68
	if hilft:
		_hilf("feuerzeug")
	elif _hilfe:
		_hilfe.queue_free()
		_hilfe = null
	_flamme.visible = u > 0.33 and u < 0.56
	if _flamme.visible and _hilfe:
		_setze_flamme(_hilfe.global_transform * Vector3(0, 0.072, 0))
	var brennt := smoothstep(0.35, 0.42, u) * (1.0 - smoothstep(0.62, 0.70, u))
	ding.setze_glut(brennt * (0.8 + 0.2 * sin(_uhr * 31.0)))
	ding.setze_trueb(smoothstep(0.38, 0.60, u) * (1.0 - smoothstep(0.61, 0.68, u)))
	ding.blubbere(smoothstep(0.36, 0.42, u) * (1.0 - smoothstep(0.62, 0.68, u)))
	if u > 0.40 and u < 0.64 and int(_uhr * 60.0) % 6 == 0:
		_qualme(1, ding.global_transform * Vector3(0, 0.180, -0.122), 0.05, 0.010, 0.7, Color(0.85, 0.84, 0.9, 0.4), Vector3.UP * 0.2)
	if u > 0.74 and _einmal("wolke"):
		_puste(16, 0.085)
		Ton.stimme(fistus, "husten")
		_schuettelt = 0.45
	if u > 0.74 and u < 0.92 and int(_uhr * 60.0) % 3 == 0:
		_puste(1, 0.08)
	if u > 0.86 and _einmal("nochmal"):
		_puste(7, 0.06)
		_schuettelt = 0.3


func _zapfe(u: float) -> void:
	if u > 0.50:
		if is_instance_valid(_strahl):
			_strahl.queue_free()
			_strahl = null
		return
	ding.fuellung = 0.93 * smoothstep(0.12, 0.46, u)
	if u > 0.10 and u < 0.46:
		if _strahl == null:
			_strahl = MeshInstance3D.new()
			var z := CylinderMesh.new()
			z.top_radius = 0.0055
			z.bottom_radius = 0.0040
			z.height = 1.0
			z.radial_segments = 6
			_strahl.mesh = z
			_strahl.top_level = true
			_strahl.material_override = zapfstoff()
			add_child(_strahl)
		var oben := ding.global_transform * Vector3(0.0, ding.hoch + 0.05, 0.0)
		var unten := ding.global_transform * Vector3(0.012, lerpf(0.02, ding.hoch * 0.9, ding.fuellung), 0.0)
		var lang := maxf(oben.y - unten.y, 0.01)
		_strahl.global_transform = Transform3D(Basis.from_scale(Vector3(1.0 + 0.15 * sin(_uhr * 40.0), lang, 1.0)), Vector3(unten.x, unten.y + lang * 0.5, unten.z))
	elif is_instance_valid(_strahl):
		_strahl.queue_free()
		_strahl = null


static func zapfstoff() -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = Color("#f0a020")
	m.emission_enabled = true
	m.emission = Color("#c87810")
	m.emission_energy_multiplier = 0.5
	m.roughness = 0.1
	return m


## Fünf Becher nacheinander, in jedem schwimmt der Ball. Leere fliegen über die Schulter.
const PONG := 5

func _pong(u: float) -> void:
	var n := mini(int(u * PONG), PONG - 1)
	if n != _welche:
		_welche = n
		_werfe(Color.WHITE, 1, ding.global_position, Vector3(-0.9, 0.9, -0.5), 1.0, 0.9)
		var b: Ballen = get_child(-1)
		b.mesh = (Sache.hole_netz("becher") as MeshInstance3D).mesh
		b.material_override = Materialien.hole("Farbe")
		_schluck = 0
	var v := u * PONG - n
	ding.fuellung = 0.62 * (1.0 - smoothstep(0.34, 0.80, v))
	var ball := ding.teil("ball")
	if ball:
		ball.position.y = 0.022 + 0.105 * ding.fuellung


# --- Lage --------------------------------------------------------------------

## Der Teil der Vorführung, in dem das Ding seine Bahn hat, 0 ist Ruhehaltung
func am_mund(u: float) -> float:
	var b: Array = BAHN[bahn]
	var erst: float = b[0][0]
	var letzt: float = b[-1][0]
	if ding.art == "ballbecher":
		return smoothstep(0.0, 0.03, u) * (1.0 - smoothstep(0.96, 1.0, u))
	return smoothstep(0.0, erst, u) * (1.0 - smoothstep(letzt, 1.0, u))


## Lage des Dings vor der Kamera
func lage(u: float) -> Transform3D:
	var b: Array = BAHN[bahn]
	var zeit := u
	if ding.art == "ballbecher":
		zeit = 0.12 + (u * PONG - _welche) * 0.80
	var i := 0
	while i < b.size() - 2 and zeit > b[i + 1][0]:
		i += 1
	var f := smoothstep(0.0, 1.0, clampf(inverse_lerp(b[i][0], b[i + 1][0], zeit), 0.0, 1.0))
	var ort := (b[i][1] as Vector3).lerp(b[i + 1][1], f)
	var grad := (b[i][2] as Vector3).lerp(b[i + 1][2], f)
	if SCHLUCKE.has(bahn) and u > SCHLUCKE[bahn][0] and u < SCHLUCKE[bahn][1]:
		# Bei jedem Schluck ruckt der Boden kurz nach oben
		var s: Array = SCHLUCKE[bahn]
		grad.x += maxf(sin(inverse_lerp(s[0], s[1], u) * TAU * s[2]), 0.0) * (4.0 if bahn != "shake" else 0.8)
	if ding.art == "ballbecher":
		# Der nächste kommt von unten links, der leere fliegt weg
		var v := u * PONG - _welche
		ort += Vector3(-0.16, -0.10, -0.10) * (1.0 - smoothstep(0.0, 0.20, v)) + Vector3(-0.30, -0.02, 0.0) * smoothstep(0.88, 1.0, v)
		grad.z += 70.0 * smoothstep(0.86, 1.0, v)
	if bahn in ["essen", "pilz"] and ding.art != "pommes":
		var beisst := 0.0
		for z: float in _bisszeiten(ding.art):
			beisst = maxf(beisst, smoothstep(z - 0.085, z - 0.01, u) * (1.0 - smoothstep(z + 0.015, z + 0.075, u)))
		var gradb := Basis.from_euler(grad * (PI / 180.0))
		ort = ort.lerp(Vector3(0.0, -0.062, -0.150), beisst) + gradb.y * (Gerichte.MASSE[ding.art].tiefe if Gerichte.ist(ding.art) else BISSTIEFE[ding.art]) * _weich_bisse(u)
		grad.x += 14.0 * beisst
	if ding.art == "pizza":
		grad.x += 16.0
	if ding.art == "pommes":
		ort = Vector3(-0.165, -0.050, -0.365)
		grad = Vector3(42, 0, 0)
	if bahn == "pulver":
		ort.x += sin(u * 9.0) * 0.004
	var mittig := 1.0 - smoothstep(0.15, 0.40, absf(ort.x / ort.z))
	ort.y = maxf(ort.y, lerpf(ort.y, ort.z * UNTERKANTE, mittig))
	ort = _spiegel(ort, seite)
	if seite == "Right":
		grad *= Vector3(1, -1, -1)
	var dreh := Basis.from_euler(grad * (PI / 180.0)) * Basis(Vector3.UP, _spin(ding.art))
	var t := Transform3D(dreh, ort - dreh.y * (ding.hoch if not bahn in ["glimmt"] else 0.0))
	return _vom_tisch(t, u)


func _weich_bisse(u: float) -> float:
	var n := 0.0
	for z: float in _bisszeiten(ding.art):
		n += smoothstep(z + 0.01, z + 0.09, u)
	return minf(n, ding.biss_zahl() - 1)


## Bong und Krug stehen zuerst in der Welt, die Hände holen sie dort ab
func _vom_tisch(t: Transform3D, u: float) -> Transform3D:
	if _von_welt == Vector3.INF or ding.art == "ballbecher":
		return t
	var cam := fistus.kamera.global_transform.affine_inverse()
	var ort := cam * _von_welt
	if ding.art == "humpen":
		# Unter den Hahn, auf den er ja gerade schaut
		ort = _spiegel(Vector3(-0.045, -0.130, -0.420), seite)
	var schulter := Vector3(-0.10, -0.24, 0.0)
	ort = schulter + (ort - schulter).limit_length(0.52)
	# Aufrecht in der Welt, auch wenn er schräg hinsieht
	var steht := Transform3D(cam.basis.orthonormalized() * fistus.global_basis.orthonormalized(), ort)
	var f := 0.0
	if ding.art == "humpen":
		f = 1.0 - smoothstep(0.46, 0.54, u)
		steht.basis *= Basis(Vector3.BACK, deg_to_rad(-24.0 * (1.0 - smoothstep(0.2, 0.44, u))))
	else:
		f = 1.0 - smoothstep(0.08, 0.24, u) * (1.0 - smoothstep(0.84, 0.97, u))
	return t.interpolate_with(steht, f) if f > 0.0 else t


## Soll für ichsicht: [Lage der Hand vor der Kamera, Form, wie sehr sie gilt] oder leer
func hand(s: String, u: float) -> Array:
	if not laeuft or ding == null:
		return []
	var t := lage(u)
	if s == seite:
		var gilt := am_mund(u)
		if ding.art in ["bong", "humpen"]:
			gilt = smoothstep(0.0, 0.08, u) * (1.0 - smoothstep(0.95, 1.0, u))
		if bahn == "glimmt":
			# Sie hängt im Mundwinkel, die Hand geht so lange weg
			gilt *= 1.0 - smoothstep(0.13, 0.20, u) * (1.0 - smoothstep(0.52, 0.61, u))
		return [t * (griffe[seite][1] as Transform3D), griffe[seite][0], gilt]
	return _zweite(s, u, t)


func _zweite(s: String, u: float, t: Transform3D) -> Array:
	match bahn:
		"glimmt":
			if u < 0.42:
				var glut := t * Vector3(0, ding.hoch, 0)
				var fb := Basis.from_euler(_spiegel_grad(Vector3(-8, -20, 22), seite))
				var f := Transform3D(fb, glut + Vector3(0, -0.016, 0) - fb.y * 0.070)
				return [f * _hilfsgriff("feuerzeug"), "hals", smoothstep(0.0, 0.10, u) * (1.0 - smoothstep(0.34, 0.42, u))]
		"bong":
			var halt := Figur.handgriff(s, "glas", Vector3(0, 0.085, 0), _spiegel(Vector3(0, 0.0, -1), s), _spiegel(Vector3(1, 0, 0), s), 0.056)
			var an := t * halt
			var gilt := smoothstep(0.0, 0.08, u) * (1.0 - smoothstep(0.95, 1.0, u))
			var feuer := smoothstep(0.26, 0.33, u) * (1.0 - smoothstep(0.60, 0.70, u))
			if feuer > 0.0:
				var kopf := t * Vector3(0, 0.176, -0.120)
				var fb := Basis.from_euler(_spiegel_grad(Vector3(-14, -10, 16), seite))
				var f := Transform3D(fb, kopf + _spiegel(Vector3(0.012, 0.0, 0), seite) - fb.y * 0.070) * _hilfsgriff("feuerzeug")
				an = an.interpolate_with(f, feuer)
			return [an, "hals" if feuer > 0.5 else "glas", gilt]
		"pulver":
			var x := lerpf(0.056, -0.056, clampf(inverse_lerp(0.26, 0.66, u), 0.0, 1.0))
			var unten := t * Vector3(x, 0.012, 0.016)
			var nase := _spiegel(Vector3(0.045 + x * 0.2, -0.040, -0.125), seite)
			var hoch := (nase - unten).normalized()
			var seitlich := Vector3.RIGHT.slide(hoch).normalized()
			var f := Transform3D(Basis(seitlich, hoch, seitlich.cross(hoch)), unten)
			return [f * _hilfsgriff("schein"), "spitz", smoothstep(0.02, 0.20, u) * (1.0 - smoothstep(0.70, 0.82, u))]
		"essen":
			if ding.art == "pommes":
				var schale := Transform3D(Basis.from_euler(Vector3(0.5, 0.0, 0.2)), t * _spiegel(Vector3(0.095, 0.085, 0.0), seite))
				var mund := Transform3D(Basis.from_euler(Vector3(1.0, 0.0, 0.1)), _spiegel(Vector3(0.030, -0.098, -0.190), seite))
				var f := 0.0
				for z: float in BISSE.pommes:
					f = maxf(f, smoothstep(z - 0.12, z - 0.01, u) * (1.0 - smoothstep(z + 0.01, z + 0.12, u)))
				return [schale.interpolate_with(mund, f) * _hilfsgriff("fritten"), "spitz", smoothstep(0.0, 0.10, u) * (1.0 - smoothstep(0.90, 1.0, u))]
		"humpen":
			if u < 0.50:
				var hebel := lage(minf(u, 0.4)) * _spiegel(Vector3(0.075, ding.hoch + 0.075, -0.03), seite)
				var f := Transform3D(Basis.from_euler(_spiegel_grad(Vector3(20.0 + 40.0 * smoothstep(0.08, 0.14, u) * (1.0 - smoothstep(0.42, 0.48, u)), 0, 0), seite)), hebel)
				return [f * Figur.handgriff(s, "hals", Vector3.ZERO, _spiegel(Vector3(0, 0, -1), s), _spiegel(Vector3(1, 0, 0), s), 0.016), "hals", smoothstep(0.0, 0.08, u) * (1.0 - smoothstep(0.44, 0.50, u))]
	return []


static func _spiegel_grad(grad: Vector3, s: String) -> Vector3:
	return (grad if s == "Left" else grad * Vector3(1, -1, -1)) * (PI / 180.0)


## Drehung in Grad und Versatz des Kopfes
func kopf(u: float) -> Array:
	var dreh := Vector3.ZERO
	var ort := Vector3.ZERO
	if laeuft and ding:
		var b: Array = KOPF[bahn if ding.art != "ballbecher" else "becher"]
		var zeit := u if ding.art != "ballbecher" else 0.12 + (u * PONG - _welche) * 0.80
		var i := 0
		while i < b.size() - 2 and zeit > b[i + 1][0]:
			i += 1
		var f := smoothstep(0.0, 1.0, clampf(inverse_lerp(b[i][0], b[i + 1][0], zeit), 0.0, 1.0))
		dreh = (b[i][1] if b[i].size() > 1 else Vector3.ZERO).lerp(b[i + 1][1] if b[i + 1].size() > 1 else Vector3.ZERO, f)
		ort = (b[i][2] if b[i].size() > 2 else Vector3.ZERO).lerp(b[i + 1][2] if b[i + 1].size() > 2 else Vector3.ZERO, f)
		if bahn in ["essen", "pilz"]:
			# Er kaut
			dreh.x += sin(_uhr * 15.0) * 0.55 * smoothstep(0.24, 0.3, u)
		if seite == "Right":
			dreh *= Vector3(1, -1, -1)
	return [dreh, ort]


## Nachbeben: Es schüttelt ihn. Läuft auch weiter, wenn die Hand schon wieder frei ist.
func beben() -> Vector3:
	if _schuettelt <= 0.0:
		return Vector3.ZERO
	var stark := minf(_schuettelt / 0.4, 1.0)
	return Vector3(sin(_uhr * 47.0) * 0.8, sin(_uhr * 58.0) * 2.6, sin(_uhr * 41.0) * 2.2) * stark


func _zur_welt(ort: Vector3) -> Vector3:
	return fistus.kamera.global_transform * ort


func _setze_flamme(ort: Vector3) -> void:
	_flamme.global_transform = Transform3D(Basis.from_scale(Vector3(1.0, 1.0 + sin(_uhr * 31.0) * 0.18, 1.0)), ort)


# --- Teilchen ------------------------------------------------------------------

func _puste(zahl: int, gross: float) -> void:
	_qualme(zahl, _zur_welt(Vector3(0.0, -0.085, -0.17)), 0.55, gross, 1.5, Color(0.88, 0.87, 0.93, 0.62), -fistus.kamera.global_basis.z * 0.75 + Vector3.UP * 0.10)


## Rauchballen, die größer werden und sich auflösen
func _qualme(zahl: int, ort: Vector3, streut: float, gross: float, lebt: float, ton: Color, weg := Vector3.ZERO) -> void:
	for i in zahl:
		add_child(Ballen.neu(ort + Vector3(randf_range(-1, 1), randf_range(-1, 1), randf_range(-1, 1)) * gross * 0.5, weg * randf_range(0.55, 1.1) + Vector3(randf_range(-1, 1), randf_range(-0.6, 1), randf_range(-1, 1)) * streut * 0.35, gross * randf_range(0.7, 1.3), lebt * randf_range(0.7, 1.2), ton, false))


## Krümel, Tropfen und Asche fallen
func _werfe(ton: Color, zahl: int, ort: Vector3, tempo: Vector3, gross: float, lebt: float) -> void:
	var b := fistus.kamera.global_basis
	for i in zahl:
		var wohin := b * (tempo + Vector3(randf_range(-0.35, 0.35), randf_range(-0.15, 0.3), randf_range(-0.2, 0.2)))
		add_child(Ballen.neu(ort + b * Vector3(randf_range(-0.02, 0.02), randf_range(-0.01, 0.01), 0), wohin, gross * randf_range(0.7, 1.4), lebt, ton.lightened(randf_range(0.0, 0.2)), true))


class Ballen extends MeshInstance3D:
	static var _kugel: SphereMesh
	static var _krume: BoxMesh
	static var _qualm: ShaderMaterial
	static var _fest: StandardMaterial3D

	var _tempo := Vector3.ZERO
	var _lebt := 1.0
	var _uhr := 0.0
	var _gross := 0.05
	var _faellt := false
	var _ton := Color.WHITE

	static func leeren() -> void:
		_kugel = null
		_krume = null
		_qualm = null
		_fest = null

	static func neu(ort: Vector3, tempo: Vector3, gross: float, lebt: float, ton: Color, faellt: bool) -> Ballen:
		if _kugel == null:
			_kugel = SphereMesh.new()
			_kugel.radius = 0.5
			_kugel.height = 1.0
			_kugel.radial_segments = 9
			_kugel.rings = 5
			_krume = BoxMesh.new()
			_krume.size = Vector3(1.0, 0.7, 0.85)
			_qualm = ShaderMaterial.new()
			_qualm.shader = load("res://shader/qualm.gdshader")
			_fest = StandardMaterial3D.new()
			_fest.vertex_color_use_as_albedo = true
		var b := Ballen.new()
		b.top_level = true
		b.mesh = _krume if faellt else _kugel
		b.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		if faellt:
			b.material_override = _fest.duplicate()
			(b.material_override as StandardMaterial3D).albedo_color = ton
		else:
			b.material_override = _qualm
		b._tempo = tempo
		b._lebt = lebt
		b._gross = gross
		b._faellt = faellt
		b._ton = ton
		b.position = ort
		b.rotation = Vector3(randf() * TAU, randf() * TAU, 0)
		b.scale = Vector3.ONE * gross
		b.set_instance_shader_parameter("ton", ton)
		return b

	func _process(delta: float) -> void:
		_uhr += delta
		var f := _uhr / _lebt
		if f >= 1.0:
			queue_free()
			return
		if _faellt:
			_tempo.y -= 4.5 * delta
			rotation += Vector3(9, 5, 3) * delta
			scale = Vector3.ONE * _gross * (1.0 - smoothstep(0.75, 1.0, f))
		else:
			_tempo = _tempo.lerp(Vector3.UP * 0.10, 1.0 - exp(-delta * 2.2))
			scale = Vector3.ONE * _gross * lerpf(0.7, 2.7, sqrt(f))
			set_instance_shader_parameter("ton", Color(_ton.r, _ton.g, _ton.b, _ton.a * smoothstep(0.0, 0.08, f) * (1.0 - smoothstep(0.35, 1.0, f))))
		global_position += _tempo * delta
