class_name Blendung
extends CanvasLayer
## Das Bild wird weiß und kommt langsam zurück. Unter der Anzeige, damit Leben und Bier lesbar bleiben.

const AN := 0.08

var _weiss: ColorRect
var _dauer := 0.0
var _seit := 0.0
var _kraft := 1.0


func _init() -> void:
	layer = 0
	_weiss = ColorRect.new()
	_weiss.color = Color(1.0, 0.98, 0.94, 0.0)
	_weiss.set_anchors_preset(Control.PRESET_FULL_RECT)
	_weiss.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_weiss)


func blende(dauer: float, kraft := 1.0) -> void:
	_dauer = dauer
	_seit = 0.0
	_kraft = kraft


func aus() -> void:
	_dauer = 0.0
	_weiss.color.a = 0.0


## 0 bis 1
func staerke() -> float:
	return _weiss.color.a


func _process(delta: float) -> void:
	if _dauer <= 0.0:
		return
	_seit += delta
	# Die erste Hälfte ganz weiß, danach zeichnen sich wieder Umrisse ab
	_weiss.color.a = _kraft * minf(_seit / AN, clampf((_dauer - _seit) / (_dauer * 0.5), 0.0, 1.0))
	if _seit >= _dauer:
		aus()
