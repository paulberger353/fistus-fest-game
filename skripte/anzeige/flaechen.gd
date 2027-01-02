class_name Flaechen
## Bausteine für Anzeigen: Schriften, Texte, Kästen, Anker. Maße gelten für 1920 × 1080.

const DUNKEL := Color("#1a1020")
const HELL := Color("#f7efe2")
const ROT := Color("#c2141c")
const GELB := Color("#f3b23c")
const PINK := Color("#ff3fae")

enum Anker { UNTEN_LINKS, OBEN_LINKS, OBEN_MITTE, OBEN_RECHTS, MITTE, UNTEN_MITTE, UNTEN_RECHTS, LINKS, RECHTS }

const PUNKT := {
	Anker.UNTEN_LINKS: Vector2(0, 1),
	Anker.OBEN_LINKS: Vector2(0, 0), Anker.OBEN_MITTE: Vector2(0.5, 0), Anker.OBEN_RECHTS: Vector2(1, 0),
	Anker.MITTE: Vector2(0.5, 0.5), Anker.UNTEN_MITTE: Vector2(0.5, 1), Anker.UNTEN_RECHTS: Vector2(1, 1),
	Anker.LINKS: Vector2(0, 0.5), Anker.RECHTS: Vector2(1, 0.5),
}


static func schrift(name_: String) -> Font:
	return load({"titel": "res://schrift/Bungee-Regular.ttf", "blase": "res://schrift/LilitaOne-Regular.ttf",
		"maschine": "res://schrift/CourierPrime-Bold.ttf", "schwung": "res://schrift/Pacifico-Regular.ttf"}[name_])


static func setze(c: Control, anker: Anker, x: float, y: float, b: float, h: float) -> void:
	var p: Vector2 = PUNKT[anker]
	c.anchor_left = p.x
	c.anchor_right = p.x
	c.anchor_top = p.y
	c.anchor_bottom = p.y
	c.offset_left = x - p.x * 1920.0
	c.offset_top = y - p.y * 1080.0
	c.offset_right = c.offset_left + b
	c.offset_bottom = c.offset_top + h


static func text(inhalt: String, gross: int, art := "blase", farbe := HELL) -> Tastentext:
	var l := Tastentext.new()
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.add_theme_font_override("font", schrift(art))
	l.add_theme_font_size_override("font_size", gross)
	l.add_theme_color_override("font_color", farbe)
	l.add_theme_color_override("font_outline_color", DUNKEL)
	l.add_theme_constant_override("outline_size", maxi(4, gross / 5))
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.schreibe(inhalt)
	return l


static func kasten(farbe: Color, rand := DUNKEL, ecke := 14, dick := 4) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = farbe
	s.border_color = rand
	s.set_border_width_all(dick)
	s.set_corner_radius_all(ecke)
	s.content_margin_left = 16
	s.content_margin_right = 16
	s.content_margin_top = 8
	s.content_margin_bottom = 8
	return s


## Schiebt ein Rechteck auf dem kürzesten Weg aus allen anderen heraus, ohne das Bild zu verlassen.
## Findet sich kein freier Fleck, kommt der zuletzt versuchte zurück.
static func weiche_aus(r: Rect2, sperren: Array[Rect2], bild: Rect2, luft := 8.0) -> Rect2:
	r.position = r.position.clamp(bild.position, (bild.end - r.size).max(bild.position))
	for i in 10:
		var im_weg := sperren.filter(func(s: Rect2) -> bool: return s.intersects(r))
		if im_weg.is_empty():
			return r
		var beste := r
		var kurz := INF
		for s: Rect2 in sperren:
			if not s.intersects(r):
				continue
			for ort: Vector2 in [Vector2(r.position.x, s.position.y - r.size.y - luft), Vector2(r.position.x, s.end.y + luft), Vector2(s.position.x - r.size.x - luft, r.position.y), Vector2(s.end.x + luft, r.position.y)]:
				var neu := Rect2(ort, r.size)
				if not bild.encloses(neu):
					continue
				var strafe := ort.distance_to(r.position)
				for t in sperren:
					if t.intersects(neu):
						strafe += 700.0
				if strafe < kurz:
					kurz = strafe
					beste = neu
		if beste == r:
			return r
		r = beste
	return r


## Textkasten, dessen Größe dem Text folgt
static func blase(gross: int, farbe: Color, schriftfarbe: Color) -> PanelContainer:
	var p := PanelContainer.new()
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p.add_theme_stylebox_override("panel", kasten(farbe))
	var l := text("", gross, "blase", schriftfarbe)
	l.add_theme_constant_override("outline_size", 0)
	p.add_child(l)
	return p


## Setzt den Text einer Blase und begrenzt ihre Breite
static func fuelle(p: PanelContainer, inhalt: String, breite: float) -> Vector2:
	var l: Tastentext = p.get_child(0)
	l.schreibe(inhalt)
	inhalt = l.text
	var f := l.get_theme_font("font")
	var g := l.get_theme_font_size("font_size")
	var eine := f.get_string_size(inhalt, HORIZONTAL_ALIGNMENT_LEFT, -1, g).x + 4.0
	var b := minf(eine, breite - 32.0)
	var h := f.get_multiline_string_size(inhalt, HORIZONTAL_ALIGNMENT_LEFT, b, g).y
	h += roundf(h / f.get_height(g)) * l.get_theme_constant("line_spacing")
	# Ohne clip_text bestimmt der Umbruch bei alter Breite die Höhe, dann ist der Kasten viel zu hoch
	l.clip_text = true
	l.custom_minimum_size = Vector2(b, h)
	p.size = Vector2(b + 32.0, h + 16.0)
	return p.size
