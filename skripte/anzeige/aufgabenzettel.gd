class_name Aufgabenzettel
extends PanelContainer
## Was als Nächstes zu tun ist, oben links: der erste Satz groß, alles Weitere klein darunter.
## Bei einem neuen Ziel leuchtet der Rand kurz auf.

const BREITE := 420.0

var _ziel: Tastentext
var _dazu: Tastentext
var _text := ""
var _neu := 0.0
var _rand: StyleBoxFlat


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	visible = false
	_rand = Flaechen.kasten(Color("#1a1020", 0.76), Flaechen.GELB, 8, 0)
	_rand.border_width_left = 7
	_rand.content_margin_left = 20
	add_theme_stylebox_override("panel", _rand)
	var v := VBoxContainer.new()
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_theme_constant_override("separation", 1)
	add_child(v)
	var kopf := Flaechen.text(Texte.text("anzeige.aufgabe"), 17, "titel", Flaechen.GELB)
	_ziel = Flaechen.text("", 25)
	_dazu = Flaechen.text("", 19, "blase", Color("#d8cbbd"))
	for l: Label in [kopf, _ziel, _dazu]:
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		l.add_theme_constant_override("outline_size", 0)
		l.add_theme_constant_override("line_spacing", 0)
		v.add_child(l)


## Zerlegt in den ersten Satz und den Rest
static func teile(text: String) -> PackedStringArray:
	var schnitt := -1
	for z: String in ["! ", ". ", "? "]:
		var i := text.find(z)
		# „K. o." ist kein Satzende
		while i > 0 and text[i - 1] == "K":
			i = text.find(z, i + 1)
		if i > 0 and (schnitt < 0 or i < schnitt):
			schnitt = i
	return [text, ""] if schnitt < 0 else [text.left(schnitt + 1), text.substr(schnitt + 2)]


func schreibe(text: String) -> void:
	visible = not text.is_empty()
	if not visible:
		return
	if text != _text:
		var t := teile(text)
		# Ein Zähler, der weiterzählt, ist kein neues Ziel
		if t[0] != _ziel.roh:
			_neu = 1.0
		_text = text
		_passe(_ziel, t[0])
		_passe(_dazu, t[1])
		_dazu.visible = not t[1].is_empty()
		# Erst wenn die Zeilen ihre neue Höhe kennen, sonst bleibt unten ein leerer Rand
		reset_size.call_deferred()
	if _neu > 0.0:
		_neu = maxf(_neu - get_process_delta_time() * 0.7, 0.0)
		_rand.bg_color = Color("#1a1020", 0.76).lerp(Color("#7a4a10", 0.92), _neu)
		_rand.border_width_left = 7 + roundi(_neu * 9.0)


func _passe(l: Tastentext, text: String) -> void:
	l.schreibe(text)
	text = l.text
	var f := l.get_theme_font("font")
	var g := l.get_theme_font_size("font_size")
	var breit := minf(f.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, g).x + 4.0, BREITE - 36.0)
	l.clip_text = true
	l.custom_minimum_size = Vector2(maxf(breit, 90.0), f.get_multiline_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, breit, g).y)
