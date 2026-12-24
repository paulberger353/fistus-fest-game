class_name Schaum
extends Control
## Schäumt das Bierglas über, blinkt daneben die Taste, die ihn rettet. Den Schaum selbst malt die Statusanzeige.

var _uhr := 0.0
var _taste: Label


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)


func _ready() -> void:
	_taste = Flaechen.text("", 28, "blase", Flaechen.GELB)
	Flaechen.setze(_taste, Flaechen.Anker.UNTEN_MITTE, 1250, 930, 330, 48)
	add_child(_taste)


func _process(delta: float) -> void:
	visible = Spiel.koerper.schaeumt
	if not visible:
		return
	_uhr += delta
	_taste.text = "[%s] %s" % [Texte.tastenname_fuer("hals"), Texte.text("aktion.hals")]
	_taste.modulate.a = 1.0 if fmod(_uhr, 0.5) < 0.35 else 0.35
