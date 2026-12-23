class_name Schaum
extends Control
## Schaum quillt über den Pegelbalken, daneben blinkt die Taste, die ihn rettet.

var _uhr := 0.0
var _taste: Label


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)


func _ready() -> void:
	_taste = Flaechen.text("", 28, "blase", Flaechen.GELB)
	Flaechen.setze(_taste, Flaechen.Anker.UNTEN_MITTE, 1170, 890, 280, 48)
	add_child(_taste)


func _process(delta: float) -> void:
	visible = Spiel.koerper.schaeumt
	if not visible:
		return
	_uhr += delta
	_taste.text = "[%s] %s" % [Texte.tastenname_fuer("hals"), Texte.text("aktion.hals")]
	_taste.modulate.a = 1.0 if fmod(_uhr, 0.5) < 0.35 else 0.35
	queue_redraw()


func _draw() -> void:
	var links := 36.0
	var oben := size.y - 118.0
	for i in 26:
		var x := links + fposmod(i * 47.0 + sin(_uhr * 2.0 + i) * 6.0, 330.0)
		var quillt := fposmod(i * 0.37 + _uhr * (0.35 + (i % 5) * 0.08), 1.0)
		var r := 7.0 + (i % 4) * 3.0
		var ort := Vector2(x, oben + 8.0 - quillt * 25.0)
		draw_circle(ort, r + 2.0, Color("#b98a4a", 0.7 * (1.0 - quillt)))
		draw_circle(ort, r, Color("#fff6e0", 1.0 - quillt * 0.7))
