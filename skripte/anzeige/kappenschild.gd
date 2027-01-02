class_name Kappenschild
extends Sprite3D
## Text mit Tastenkappen, der im Raum hängt, etwa über dem Holztor.

var _text: Tastentext
var _bild: SubViewport
var _fassung := -1


static func neu(inhalt: String, hoehe: float, ton := Flaechen.GELB) -> Kappenschild:
	var s := Kappenschild.new()
	s._text = Flaechen.text(inhalt, 72, "blase", ton)
	s._text.autowrap_mode = TextServer.AUTOWRAP_OFF
	s.pixel_size = hoehe / 72.0
	return s


func _ready() -> void:
	_bild = SubViewport.new()
	_bild.transparent_bg = true
	_bild.disable_3d = true
	add_child(_bild)
	_bild.add_child(_text)
	texture = _bild.get_texture()
	shaded = false
	alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
	_male()


func _process(_delta: float) -> void:
	if _fassung != Einstellungen.fassung:
		_male()


func _male() -> void:
	_fassung = Einstellungen.fassung
	_text._setze_um()
	var g := Tastentext.mass(_text.roh, _text.get_theme_font("font"), 72) + Vector2(48, 40)
	_text.size = g
	_bild.size = Vector2i(g.ceil())
	_bild.render_target_update_mode = SubViewport.UPDATE_ONCE


func lesbar() -> String:
	return _text.lesbar()
