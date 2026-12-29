class_name Karaoke
extends Control
## Karaoke-Zeile der Schlussparty: Jeder Tastendruck hängt eine Silbe an, der Ball hüpft im Takt darüber,
## und jede vierte Silbe grölt die Menge zurück.

signal gegroelt(silbe: String)

const LAGE := Rect2(410, 780, 1100, 60)
const GROSS := 40
const LUECKE := 26.0
## Schläge je Sekunde bei 120 Schlägen je Minute
const TAKT := 2.0
const BALL := 11.0
## So weit hinten in der Zeile steht die Silbe, die er gerade grölt
const STELLE := 0.62
const MENGE := Color("#7ad0ff")

## Je Silbe: text, breite, menge (grölt die Menge zurück)
var silben: Array[Dictionary] = []
var zahl := 0

var _schrift: Font
var _links := 0.0
var _uhr := 0.0
var _letzte := ""


func _ready() -> void:
	_schrift = Flaechen.schrift("titel")
	Flaechen.setze(self, Flaechen.Anker.UNTEN_MITTE, LAGE.position.x, LAGE.position.y, LAGE.size.x, LAGE.size.y)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	clip_contents = false


## Gedrückt halten zählt einmal, die Pause-Taste gar nicht
func _input(e: InputEvent) -> void:
	if get_tree().paused or not e.is_pressed() or e.is_echo() or not (e is InputEventKey or e is InputEventMouseButton or e is InputEventJoypadButton):
		return
	if e.is_action("pause") or e is InputEventMouseButton and e.button_index > MOUSE_BUTTON_MIDDLE:
		return
	groele()


func groele() -> void:
	var s := _letzte
	while s == _letzte:
		s = Texte.zufall("karaoke.silben")
	_letzte = s
	_haenge_an(s, false)
	zahl += 1
	if zahl % 4 == 0:
		_haenge_an(s, true)
	gegroelt.emit(s)


func _haenge_an(s: String, menge: bool) -> void:
	silben.append({"text": s, "breite": _schrift.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, GROSS).x, "menge": menge, "seit": 0.0})
	while silben.size() > 14:
		var weg: Dictionary = silben.pop_front()
		_links += weg.breite + LUECKE


func _process(delta: float) -> void:
	_uhr += delta
	var x := 0.0
	for s in silben:
		s.seit += delta
		x += s.breite + LUECKE
	var soll := LAGE.size.x * STELLE - x + LUECKE
	_links = lerpf(_links, soll, 1.0 - exp(-delta * 9.0)) if zahl > 1 else soll
	queue_redraw()


func _draw() -> void:
	draw_style_box(Flaechen.kasten(Color("#1a1020", 0.72), Flaechen.GELB, 12, 3), Rect2(Vector2.ZERO, LAGE.size))
	var x := _links
	var ball := Vector2(LAGE.size.x * 0.5, 0)
	for i in silben.size():
		var s := silben[i]
		var rechts: float = x + s.breite
		if i == silben.size() - 1 or i == silben.size() - 2 and silben[-1].menge and silben[-1].seit < 0.35:
			ball.x = clampf(x + s.breite * clampf(s.seit * 1.6, 0.1, 0.9), 20.0, LAGE.size.x - 20.0)
		# Was über den Rand läuft, wird blasser statt abgeschnitten
		var sicht := clampf((x - 14.0) / 90.0, 0.0, 1.0) if x < 104.0 else 1.0
		sicht *= clampf((LAGE.size.x - 14.0 - rechts) / 30.0 + 1.0, 0.0, 1.0)
		if sicht > 0.0:
			var ton: Color = MENGE if s.menge else Flaechen.HELL if i < silben.size() - 1 else Flaechen.GELB
			var ruck := maxf(0.0, 0.18 - s.seit) * 60.0
			var ort := Vector2(x, 45.0 - ruck)
			draw_string_outline(_schrift, ort, s.text, HORIZONTAL_ALIGNMENT_LEFT, -1, GROSS, 9, Color(Flaechen.DUNKEL, sicht))
			draw_string(_schrift, ort, s.text, HORIZONTAL_ALIGNMENT_LEFT, -1, GROSS, Color(ton, sicht))
		x = rechts + LUECKE
	ball.y = -16.0 - absf(sin(_uhr * TAKT * PI)) * 34.0
	draw_circle(ball, BALL + 4.0, Flaechen.DUNKEL)
	draw_circle(ball, BALL, Flaechen.ROT)
	draw_circle(ball + Vector2(-3.5, -4), 3.0, Color(1, 1, 1, 0.8))
