class_name Losreissen
extends Control
## Die Taste und der Balken, solange die Security Fistus trägt.

const BALKEN := Rect2(0, 50, 360, 28)

var _text: Tastentext
var _wert := 0.0


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	Flaechen.setze(self, Flaechen.Anker.UNTEN_MITTE, 780, 640, 360, 78)
	_text = Flaechen.text("", 28)
	_text.size = Vector2(360, 44)
	_text.pocht = true
	add_child(_text)
	visible = false


func _process(_delta: float) -> void:
	var r: Rauswurf = Spiel.zone.rauswurf if Spiel.zone else null
	var g: Zwischengegner = Spiel.zone.zwischen.gegner if Spiel.zone and Spiel.zone.zwischen and Spiel.szene == null else null
	var klammert := is_instance_valid(g) and g.haelt_fest()
	visible = r != null and r._im_klo < 0.0 or klammert
	if klammert:
		_text.schreibe("{taste:ausweichen:schnell}  " + Texte.text("wort.losreissen"))
		_wert = clampf(g.anteil_gerissen(), 0.0, 1.0)
		queue_redraw()
	elif visible:
		_text.schreibe("{taste:ausweichen:schnell}  " + Texte.text("wort.losreissen"))
		_wert = clampf(r.balken / 100.0, 0.0, 1.0)
		queue_redraw()


func _draw() -> void:
	draw_style_box(Flaechen.kasten(Color("#1a1020", 0.8), Flaechen.DUNKEL, 10, 4), BALKEN)
	if _wert > 0.0:
		draw_style_box(Flaechen.kasten(Flaechen.GELB, Flaechen.GELB.lightened(0.25), 7, 2), Rect2(BALKEN.position + Vector2(4, 4), Vector2(maxf((BALKEN.size.x - 8.0) * _wert, 14.0), BALKEN.size.y - 8.0)))
