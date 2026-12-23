class_name Rauschbild
extends RefCounted
## Ein Regler je Substanz für den gemeinsamen Vollbildeffekt in shader/bild.gdshader.
## Die Regler blenden in einer Sekunde über, die Kamera und der Ton richten sich nach denselben Werten.

const SUBSTANZEN := ["bier", "schnaps", "cannabis", "kokain", "pilze", "pille"]

## Substanz -> 0 bis 1
static var staerke := {}

## Kurzes Blinzeln: so viele Sekunden ist es schwarz
static var _blinzelt := 0.0

var _uhr := 0.0
var _blick := Vector3.ZERO
var _zug := Vector2.ZERO


func schritt(delta: float, bild: ShaderMaterial) -> void:
	_uhr += delta
	var k := Spiel.koerper
	for s: String in SUBSTANZEN:
		var an := k.hat(s) and Spiel.szene == null
		staerke[s] = move_toward(staerke.get(s, 0.0), 1.0 if an else 0.0, delta / Werte.zahl("substanzen", "bild.blende"))
	var schnaps: float = staerke.schnaps
	bild.set_shader_parameter("doppelt", schnaps)
	bild.set_shader_parameter("versatz", Vector2(cos(_uhr * 0.9), sin(_uhr * 1.3) * 0.5) * Werte.zahl("substanzen", "bild.doppelt_weite"))
	bild.set_shader_parameter("dunst", staerke.cannabis)
	bild.set_shader_parameter("scharf", staerke.kokain)
	bild.set_shader_parameter("welle", staerke.pilze)
	bild.set_shader_parameter("bunt", staerke.pille)
	bild.set_shader_parameter("uhr", _uhr)
	bild.set_shader_parameter("schwarz", 1.0 if _blinzelt > 0.0 else 0.0)
	_blinzelt = maxf(_blinzelt - delta, 0.0)
	_ziehe(delta, bild)


static func blinzle(dauer: float) -> void:
	_blinzelt = dauer


## Lichter ziehen entgegen der Kopfbewegung Spuren
func _ziehe(delta: float, bild: ShaderMaterial) -> void:
	var c := Spiel.get_viewport().get_camera_3d()
	if c == null or staerke.pille <= 0.0:
		return
	var neu := c.global_rotation
	var weg := Vector2(angle_difference(_blick.y, neu.y), angle_difference(_blick.x, neu.x))
	_blick = neu
	_zug = _zug.lerp((weg / maxf(delta, 0.001) * 0.03).limit_length(0.06), minf(delta * 8.0, 1.0))
	bild.set_shader_parameter("zug", _zug + Vector2(0.012, 0.004))


## Zusätzliches Rollen der Kamera in Grad
static func rollen(uhr: float) -> float:
	var weit := maxf(staerke.get("bier", 0.0) * Werte.zahl("substanzen", "bild.rollen_bier"), staerke.get("schnaps", 0.0) * Werte.zahl("substanzen", "bild.rollen_schnaps"))
	return sin(uhr * TAU * Werte.zahl("substanzen", "bild.rollen_takt")) * weit


## Beim Überschäumen verschwimmt das Bild in Wellen, dazwischen ist es klar genug zum Laufen.
static func schaumblick() -> float:
	var k := Spiel.koerper
	if not k.schaeumt or Spiel.szene != null:
		return 0.0
	return lerpf(0.2, 0.75, clampf(k.schaum / Werte.zahl("fistus", "filmriss.schaum"), 0.0, 1.0)) * (0.65 + 0.35 * sin(k.schaum * 5.0))
