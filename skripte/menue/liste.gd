class_name Liste
extends VBoxContainer
## Senkrechte Liste aus Knöpfen. Maus, Pfeiltasten und Eingabe bedienen sie immer.

const BREITE := 720.0
const HOEHE := 66.0


func _init() -> void:
	alignment = BoxContainer.ALIGNMENT_CENTER
	add_theme_constant_override("separation", 14)


static func gestalte(b: Button, gross := 34) -> void:
	b.add_theme_font_override("font", Flaechen.schrift("blase"))
	b.add_theme_font_size_override("font_size", gross)
	for art: String in ["font_color", "font_hover_color", "font_focus_color", "font_pressed_color", "font_hover_pressed_color"]:
		b.add_theme_color_override(art, Flaechen.HELL)
	b.add_theme_color_override("font_hover_color", Color("#2a0f24"))
	b.add_theme_color_override("font_focus_color", Color("#2a0f24"))
	b.add_theme_color_override("font_pressed_color", Color("#2a0f24"))
	b.add_theme_color_override("font_hover_pressed_color", Color("#2a0f24"))
	b.add_theme_stylebox_override("normal", _brett(Color("#3a2030"), Color("#8a5a4a"), 0.0))
	b.add_theme_stylebox_override("hover", _brett(Flaechen.GELB, Color("#fff0c0"), 0.06))
	b.add_theme_stylebox_override("pressed", _brett(Color("#ff8a3a"), Color("#fff0c0"), 0.06))
	b.add_theme_stylebox_override("focus", _brett(Flaechen.GELB, Color("#fff0c0"), 0.06))
	b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	b.mouse_entered.connect(b.grab_focus)
	b.focus_entered.connect(func() -> void: Ton.spiele("menue_wahl", null, "trinken", "Geraeusche"))


## Schräges Schild mit Kante und Schlagschatten
static func _brett(farbe: Color, rand: Color, schraeg: float) -> StyleBoxFlat:
	var k := Flaechen.kasten(farbe, rand, 7, 3)
	k.skew = Vector2(schraeg, 0)
	k.border_width_bottom = 8
	k.border_color = rand if schraeg == 0.0 else farbe.darkened(0.35)
	k.shadow_color = Color(0, 0, 0, 0.45)
	k.shadow_size = 5
	k.shadow_offset = Vector2(4, 6)
	return k


static func knopf(text: String, tat: Callable, breite := BREITE, hoehe := HOEHE) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(breite, hoehe)
	gestalte(b)
	b.pressed.connect(func() -> void:
		Ton.spiele("menue_ok", null, "trinken", "Geraeusche")
		tat.call())
	return b


func punkt(text: String, tat: Callable) -> Button:
	var b := knopf(text, tat)
	add_child(b)
	return b


func zeile(text: String, gross := 32) -> Label:
	var l := Flaechen.text(text, gross)
	l.custom_minimum_size = Vector2(1100, 0)
	add_child(l)
	return l


## Setzt den Fokus auf den ersten Knopf
func waehle() -> void:
	for k in get_children():
		if k is Button and k.visible:
			k.grab_focus()
			return


func mitte() -> Liste:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	for k in get_children():
		k.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	return self


## Rückfrage mit „Weg damit" und „Lieber nicht", vorgewählt ist Nein.
static func frage(text: String, ja: Callable, nein: Callable) -> Liste:
	var l := Liste.new()
	l.zeile(text, 40)
	l.punkt(Texte.text("menue.ja"), ja)
	var b := l.punkt(Texte.text("menue.nein"), nein)
	b.ready.connect(b.grab_focus)
	return l.mitte()
