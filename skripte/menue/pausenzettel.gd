class_name Pausenzettel
extends Control
## Der Bierdeckel neben dem Pausenmenü: Zone, Ziel, Punkte, Wahnsinn und die Angriffe mit ihren Tasten.
## Was er noch nicht kann, steht mit dem Weg dorthin darunter.

const PAPIER := Color("#e9dcc0")
const TINTE := Color("#33222c")
const BLASS := Color("#8d7a72")
const RAND := 56.0

## Kürzel, Taste, wie man es lernt. Leer heißt: kann er immer.
const ANGRIFFE := [["schlagen", "schlagen"], ["treten", "treten"], ["flasche", "schlagen"], ["kopfnuss", "schlagen"], ["packen", "packen"], ["messer", "zustechen"], ["raserei", "raserei"]]

var _y := 0.0


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_y = 44.0
	_zeile(Texte.text("zone.%d" % Spiel.zone.nummer), 46, "titel", Color("#a8323c"))
	_y += 6.0
	_zeile(Texte.text("anzeige.aufgabe"), 18, "titel", BLASS)
	var t := Aufgabenzettel.teile(Spiel.zone.aufgabe())
	_zeile(t[0] if not t[0].is_empty() else Texte.text("pause.kein_ziel"), 28)
	if not t[1].is_empty():
		_zeile(t[1], 20, "blase", Color("#5c4650"))
	_y += 16.0
	var y := _y
	var dritt := (size.x - RAND * 2.0) / 3.0
	var stufe := clampi(Spiel.koerper.stufe(), 1, 4)
	var werte := [[Texte.text("pause.punkte"), str(Spiel.stand.punkte)], [Texte.text("pause.taten"), str(Spiel.stand.dauerhaft.arten.size())], [Texte.text("pause.wahnsinn"), Texte.text("pause.stufe") % stufe]]
	for i in 3:
		_y = y
		_zeile(werte[i][0], 18, "titel", BLASS, RAND + dritt * i, dritt)
		_zeile(werte[i][1], 34, "maschine", TINTE if i < 2 else Statusanzeige.RAHMEN[stufe - 1].darkened(0.25), RAND + dritt * i, dritt)
	_y += 18.0
	_zeile(Texte.text("pause.angriffe"), 18, "titel", BLASS)
	_y += 4.0
	for a: Array in ANGRIFFE:
		_angriff(a[0], a[1])


static func kann(name_: String) -> bool:
	match name_:
		"schlagen", "treten": return Spiel.stand.dauerhaft.pflichtbier
		"messer": return Spiel.stand.dauerhaft.messer
	return Spiel.kann(name_)


func _angriff(name_: String, aktion: String) -> void:
	var da := kann(name_)
	var kappe := Hilfen._taste(aktion) if da else "?"
	var s := Flaechen.schrift("blase")
	var b := maxf(s.get_string_size(kappe, HORIZONTAL_ALIGNMENT_LEFT, -1, 20).x + 20.0, 38.0)
	var k := Panel.new()
	k.mouse_filter = Control.MOUSE_FILTER_IGNORE
	k.add_theme_stylebox_override("panel", Flaechen.kasten(TINTE if da else Color(0, 0, 0, 0), TINTE if da else Color(BLASS, 0.7), 7, 2))
	k.position = Vector2(RAND, _y + 4.0)
	k.size = Vector2(b, 36)
	add_child(k)
	var l := Flaechen.text(kappe, 20, "blase", PAPIER if da else BLASS)
	l.add_theme_constant_override("outline_size", 0)
	l.size = k.size
	k.add_child(l)
	var x := RAND + 132.0
	var y := _y
	_zeile(Texte.text("angriff." + name_) if da else Texte.text("pause.unbekannt"), 21, "titel", TINTE if da else BLASS, x, size.x - x - RAND)
	_y = y + 25.0
	_zeile(Texte.text(("angriff_was." if da else "angriff_wie.") + name_), 19, "blase", Color("#5c4650") if da else BLASS, x, size.x - x - RAND)
	_y = y + 57.0


func _zeile(text: String, gross: int, art := "blase", ton := TINTE, x := RAND, breite := -1.0) -> void:
	var b := breite if breite > 0.0 else size.x - RAND * 2.0
	var l := Flaechen.text(text, gross, art, ton)
	l.add_theme_constant_override("outline_size", 0)
	l.add_theme_constant_override("line_spacing", 0)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	l.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	l.position = Vector2(x, _y)
	l.size = Vector2(b, Flaechen.schrift(art).get_multiline_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, b, gross).y + 2.0)
	add_child(l)
	_y += l.size.y


## Pappe mit abgestoßenen Ecken, Zierrand und dem Ring vom letzten Glas
func _draw() -> void:
	var g := size
	var e := 26.0
	var form := PackedVector2Array([Vector2(e, 0), Vector2(g.x - e * 0.7, 3), Vector2(g.x, e), Vector2(g.x - 3, g.y - e * 1.3), Vector2(g.x - e, g.y), Vector2(e * 0.8, g.y - 2), Vector2(0, g.y - e), Vector2(2, e * 1.2)])
	var tief := PackedVector2Array()
	for p in form:
		tief.append(p + Vector2(8, 12))
	draw_colored_polygon(tief, Color(0, 0, 0, 0.45))
	draw_colored_polygon(form, PAPIER)
	form.append(form[0])
	draw_polyline(form, Color("#b49b74"), 5.0, true)
	draw_rect(Rect2(20, 22, g.x - 40, g.y - 44), Color("#a8323c", 0.55), false, 3.0)
	var ring := Vector2(g.x - 128, 136)
	draw_arc(ring, 92, 0.35, TAU - 0.2, 40, Color("#c98f3a", 0.34), 11.0, true)
	draw_arc(ring, 84, 1.6, 4.4, 24, Color("#c98f3a", 0.22), 5.0, true)
	for f: Vector3 in [Vector3(0.78, 0.86, 15), Vector3(0.83, 0.89, 7), Vector3(0.9, 0.5, 9)]:
		draw_circle(Vector2(f.x * g.x, f.y * g.y), f.z, Color("#c98f3a", 0.22), true, -1.0, true)
