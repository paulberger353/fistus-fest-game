class_name Tarnanzeige
extends Control
## Unter dem Aufgabenzettel: was für Udo noch fehlt, danach eine kleine Perücke mit „Getarnt als Udo". Sie kippt und wackelt
## genauso wie die auf seinem Kopf. Nach dem Auffliegen steht dort eine Weile, was hilft.

const HOCH := 46.0
const AUFGEFLOGEN := 6.0
const HAAR := Color("#e0b45e")
const MATTE := Color("#b98a3e")

var _rest := 0.0
var _davor := ""
## Was gerade dasteht, für Tests
var text := ""


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	visible = false


func zeige(unter: float, delta: float) -> void:
	var z := Texte.alle("anzeige.double")
	var jetzt := Tarnung.zustand()
	if jetzt == "auf" and _davor == "an":
		_rest = AUFGEFLOGEN
	elif jetzt != "auf":
		_rest = 0.0
	_davor = jetzt
	_rest = maxf(_rest - delta, 0.0)
	text = ""
	if Tarnung.gilt():
		text = z[4]
	elif _rest > 0.0:
		text = z[5]
	elif Tarnung.gesucht() and Spiel.zone.nummer == 3:
		text = z[0]
	visible = not text.is_empty()
	if not visible:
		return
	position = Vector2(30.0, unter + 10.0)
	size = Vector2(_breit(text, 21) + (104.0 if _mit_bild() else 32.0), HOCH)
	if not _mit_bild():
		var breit := 20.0
		for i in 3:
			breit += _breit(z[i + 1], 18) + 42.0
		size = Vector2(maxf(size.x, breit), 66.0)
	queue_redraw()


func _mit_bild() -> bool:
	return Tarnung.gilt() or _rest > 0.0


func _breit(was: String, gross: int) -> float:
	return Flaechen.schrift("blase").get_string_size(was, HORIZONTAL_ALIGNMENT_LEFT, -1, gross).x


func _draw() -> void:
	var s := Flaechen.schrift("blase")
	var warnt := _rest > 0.0 or Tarnung.rutscht() > 0.0
	draw_style_box(Flaechen.kasten(Color("#1a1020", 0.76), Color("#ff8a78") if _rest > 0.0 else Flaechen.GELB, 8, 2), Rect2(Vector2.ZERO, size))
	if _mit_bild():
		draw_string(s, Vector2(82, 30), text, HORIZONTAL_ALIGNMENT_LEFT, -1, 21, Color("#ff8a78") if warnt else Flaechen.HELL)
		_peruecke(Vector2(44, 25), deg_to_rad(Tarnung.schraege()))
		return
	draw_string(s, Vector2(16, 27), text, HORIZONTAL_ALIGNMENT_LEFT, -1, 21, Flaechen.GELB)
	var x := 16.0
	var z := Texte.alle("anzeige.double")
	# Reihenfolge wie im Text: Perücke, Shirt, Brille
	var teile := ["peruecke", Aussehen.UDOSHIRT, "sonnenbrille"]
	for i in 3:
		var hat := Tarnung.traegt(teile[i])
		draw_rect(Rect2(x, 39, 15, 15), Color("#f7efe2"), false, 2.0)
		if hat:
			draw_polyline(PackedVector2Array([Vector2(x + 2, 46), Vector2(x + 7, 52), Vector2(x + 17, 36)]), Flaechen.GELB, 3.0, true)
		draw_string(s, Vector2(x + 22, 53), z[i + 1], HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Color("#b9aeb4") if hat else Flaechen.HELL)
		x += _breit(z[i + 1], 18) + 42.0


## Udos Vokuhila von der Seite, mit Zettel
func _peruecke(ort: Vector2, schief: float) -> void:
	draw_set_transform(ort, schief, Vector2.ONE)
	draw_colored_polygon(PackedVector2Array([Vector2(2, -6), Vector2(17, -8), Vector2(21, 4), Vector2(28, 17), Vector2(18, 14), Vector2(14, 18), Vector2(9, 12), Vector2(6, 4)]), MATTE)
	draw_colored_polygon(PackedVector2Array([Vector2(-22, 0), Vector2(-26, -8), Vector2(-18, -8), Vector2(-16, -16), Vector2(-9, -12), Vector2(-4, -19), Vector2(2, -13), Vector2(10, -16), Vector2(17, -9), Vector2(20, 2), Vector2(8, 1), Vector2(5, 7), Vector2(1, 1), Vector2(-10, -2)]), HAAR)
	draw_rect(Rect2(6, 5, 11, 13), Color("#f2efe2"))
	draw_string(Flaechen.schrift("titel"), Vector2(8, 16), "7", HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Flaechen.DUNKEL)
	draw_set_transform(Vector2.ZERO)
