class_name Auflegen
extends Zwischenszene
## Nach dem Sieg: Das Neonschild kracht herunter, „Fistus  fest“ wird an die leere Wand geschmiert (L-ENDE-04),
## dann legt Fistus eine herumliegende Platte auf.

## So hoch über dem Bühnenboden bleibt das Schild liegen, so schief hängt es kurz vorher noch an einer Seite
const LIEGT := 1.45
const SCHIEF := 0.32

var schild: Label3D
var pult := Vector3.ZERO
var _kamera: Camera3D
var _figur: Figur
var _teil := 0
var _schrift: Schmierschrift
var _oben := Vector3.ZERO
var _gesehen := 0


func _init() -> void:
	super()
	kennung = "auflegen"


func _spiele() -> void:
	_kamera = Camera3D.new()
	Spiel.zone.add_child(_kamera)
	_kamera.fov = 50.0
	_kamera.look_at_from_position(Vector3(0, 3.6, -14.2), Vector3(0, 4.9, -23.0))
	_kamera.make_current()
	Ton.spiele("neon_brummt")
	_oben = schild.position
	_schmiere()


func _schritt(_delta: float) -> void:
	var bis := Werte.zahl("szenen", "dauer.schild")
	var lied := Werte.zahl("szenen", "dauer.lied")
	if _teil < 2:
		_falle(zeit / bis)
	if _teil == 0 and zeit >= bis * 0.15:
		_teil = 1
		Ton.spiele("neonbuchstabe_faellt")
	elif _teil == 1 and zeit >= bis:
		_teil = 2
		_figur = Figur.spielfigur("fistus")
		Flecken.bereite(_figur)
		_figur.process_mode = Node.PROCESS_MODE_ALWAYS
		_figur.position = pult + Vector3(0, 0, -1.1)
		_figur.rotation.y = PI
		Spiel.zone.add_child(_figur)
		Aussehen.wende_an(_figur)
		Aussehen.joint(_figur, true)
		_figur.spiele("aufheben", 1.6)
		_kamera.look_at_from_position(pult + Vector3(1.6, 2.2, 3.4), pult + Vector3(0, 1.2, -0.6))
	elif _teil == 2 and zeit >= bis + 1.8:
		_teil = 3
		_figur.spiele("benutzen", 1.0)
		Ton.spiele("nadel_knistern")
	elif zeit >= bis + lied:
		ende()


## anteil läuft von 0 bis 1: erst reißt eine Seite ab, dann kracht das Schild herunter, dann wird geschmiert
func _falle(anteil: float) -> void:
	var kippt := clampf((anteil - 0.15) / 0.08, 0.0, 1.0)
	var faellt := clampf((anteil - 0.28) / 0.1, 0.0, 1.0)
	schild.rotation.z = -SCHIEF * kippt * (1.0 - faellt * 0.7)
	schild.position = _oben.lerp(Vector3(_oben.x, LIEGT, _oben.z + 0.5), faellt * faellt)
	# Flackert, unten ist es aus
	schild.modulate.v = 0.25 if faellt >= 1.0 or (kippt > 0.0 and int(zeit * 14.0) % 3 == 0) else 1.0
	if faellt >= 1.0 and _gesehen == 0:
		_gesehen = 1
		Ton.spiele("turm_kracht")
	var wie_viele := int(clampf((anteil - 0.45) / 0.42, 0.0, 1.0) * _schrift.buchstaben())
	if wie_viele >= _gesehen and _gesehen > 0:
		_gesehen = wie_viele + 1
		Ton.spiele("quetschflasche")
		_schrift.zeige(wie_viele)


func _schmiere() -> void:
	_schrift = Schmierschrift.neu(Texte.text("schild.ende"), 1.9)
	_schrift.position = _oben + Vector3(0, -0.6, 0.3)
	Spiel.zone.add_child(_schrift)


func _ergebnis() -> void:
	if _schrift == null:
		_oben = schild.position
		_schmiere()
	_falle(1.0)
	_schrift.zeige(_schrift.buchstaben())
	if _figur:
		_figur.queue_free()
	Spiel.zone.beginne_party()
	_kamera.queue_free()
