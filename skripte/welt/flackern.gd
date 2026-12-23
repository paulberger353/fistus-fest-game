class_name Flackern
extends Node
## Defekte Leuchte: ruht meistens und zuckt dann zwei- oder dreimal. Jedes Zucken blendet weich,
## dazwischen liegt mindestens eine halbe Sekunde, damit daraus nie ein Stroboskop wird.

const BLENDE := 0.12
const ABSTAND := 0.55

## Leuchtstärke in Ruhe und beim Zucken
var ruhig := 1.25
var zuckt := 0.35
var pause := Vector2(4.0, 10.0)
var stoff: ShaderMaterial
var licht: Light3D
var staerke := 0.0
var _kraft := 0.0
var _zeit := 0.0
var _zucken := 0
var _dauer := 0.2
var _seit := 0.0
var _zufall := RandomNumberGenerator.new()


static func neu(netz: MeshInstance3D, ruhig_: float, zuckt_: float, pause_: Vector2, licht_: Light3D = null) -> Flackern:
	var f := Flackern.new()
	f.ruhig = ruhig_
	f.zuckt = zuckt_
	f.pause = pause_
	f.stoff = ShaderMaterial.new()
	f.stoff.shader = load("res://shader/leuchten.gdshader")
	netz.material_override = f.stoff
	f.licht = licht_
	if licht_:
		f._kraft = licht_.light_energy
	f._zufall.seed = hash(ruhig_ + zuckt_)
	f._zeit = f._zufall.randf_range(pause_.x, pause_.y)
	f._setze(ruhig_)
	return f


func _process(delta: float) -> void:
	_zeit -= delta
	if _zeit <= 0.0:
		if _zucken <= 0:
			_zucken = _zufall.randi_range(2, 3)
		else:
			_zucken -= 1
		_dauer = _zufall.randf_range(0.08, 0.3)
		_zeit = BLENDE * 2.0 + _dauer + _zufall.randf_range(ABSTAND, ABSTAND * 1.8) if _zucken > 0 else _zufall.randf_range(pause.x, pause.y)
		_seit = 0.0
	_seit += delta
	var anteil := 0.0
	if _zucken > 0:
		anteil = clampf(minf(_seit / BLENDE, (BLENDE * 2.0 + _dauer - _seit) / BLENDE), 0.0, 1.0)
	_setze(lerpf(ruhig, zuckt, anteil))


func _setze(wert: float) -> void:
	if is_equal_approx(wert, staerke):
		return
	staerke = wert
	stoff.set_shader_parameter("staerke", wert)
	if licht:
		licht.light_energy = _kraft * wert / ruhig
