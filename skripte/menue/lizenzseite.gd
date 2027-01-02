class_name Lizenzseite
extends Control
## Alle Lizenzen aus texte/lizenzen.txt zum Durchblättern, dazu wohin die Datei neben dem Spiel liegt.

signal zu

const ZEILE := 40.0

var _rolle: ScrollContainer


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var kopf := Flaechen.text(Texte.text("menue.lizenzen"), 64, "titel", Flaechen.GELB)
	Flaechen.setze(kopf, Flaechen.Anker.MITTE, 210, 60, 1500, 100)
	add_child(kopf)
	var hin := Flaechen.text(Texte.text("menue.lizenzen_hinweis"), 28, "blase", Color("#ffdf94"))
	Flaechen.setze(hin, Flaechen.Anker.MITTE, 210, 160, 1500, 60)
	add_child(hin)
	_rolle = ScrollContainer.new()
	Flaechen.setze(_rolle, Flaechen.Anker.MITTE, 230, 240, 1460, 640)
	_rolle.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_rolle.follow_focus = true
	add_child(_rolle)
	var l := Label.new()
	l.text = FileAccess.get_file_as_string("res://texte/lizenzen.txt").strip_edges()
	l.add_theme_font_override("font", Flaechen.schrift("maschine"))
	l.add_theme_font_size_override("font_size", 25)
	l.add_theme_color_override("font_color", Flaechen.HELL)
	l.add_theme_constant_override("line_spacing", 9)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size.x = 1420
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_rolle.add_child(l)
	var b := Liste.knopf(Texte.text("menue.zurueck"), func() -> void: zu.emit(), 400)
	Flaechen.setze(b, Flaechen.Anker.MITTE, 760, 920, 400, 66)
	add_child(b)
	b.grab_focus()


func _process(delta: float) -> void:
	var hin := Input.get_axis("ui_up", "ui_down")
	if hin != 0.0:
		_rolle.scroll_vertical += int(hin * ZEILE * 18.0 * delta)
