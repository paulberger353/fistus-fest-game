class_name Ladebildschirm
extends CanvasLayer
## Ein Bierglas füllt sich mit dem Fortschritt. Vor einer Zone steht ihr Bild dahinter, dazu ihr Name, ein Spruch und ein Tipp.

## Zone, die geladen wird, 0 für alles andere
var zone := 0
var _glas: Glas


func _init() -> void:
	layer = 20
	process_mode = Node.PROCESS_MODE_ALWAYS


func _ready() -> void:
	var r := TextureRect.new()
	var g := GradientTexture2D.new()
	g.gradient = Gradient.new()
	g.gradient.set_color(0, Color("#4a2338"))
	g.gradient.set_color(1, Color("#120918"))
	g.fill = GradientTexture2D.FILL_RADIAL
	g.fill_from = Vector2(0.5, 0.42)
	g.fill_to = Vector2(1.05, 0.9)
	r.texture = g
	r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	r.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(r)
	_glas = Glas.new()
	var l := Flaechen.text(Texte.zufall("laden"), 40)
	var bild := "res://bilder/laden_%d.jpg" % zone
	if zone == 0 or not ResourceLoader.exists(bild):
		Flaechen.setze(_glas, Flaechen.Anker.MITTE, 760, 190, 400, 520)
		r.add_child(_glas)
		Flaechen.setze(l, Flaechen.Anker.MITTE, 310, 770, 1300, 140)
		r.add_child(l)
		return
	_zeige_zone(r, load(bild), l)


## Bild der Zone, unten ein dunkler Streifen mit Glas, Name, Spruch und Tipp
func _zeige_zone(grund: Control, bild: Texture2D, spruch: Label) -> void:
	var b := TextureRect.new()
	b.texture = bild
	b.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	b.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	b.set_anchors_preset(Control.PRESET_FULL_RECT)
	grund.add_child(b)
	var dunkel := TextureRect.new()
	var g := GradientTexture2D.new()
	g.gradient = Gradient.new()
	g.gradient.offsets = PackedFloat32Array([0.0, 0.42, 0.72, 1.0])
	g.gradient.colors = PackedColorArray([Color("#120918", 0.35), Color("#120918", 0.10), Color("#120918", 0.86), Color("#120918", 0.97)])
	g.fill_to = Vector2(0, 1)
	dunkel.texture = g
	dunkel.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	dunkel.set_anchors_preset(Control.PRESET_FULL_RECT)
	grund.add_child(dunkel)
	_glas.tresen = false
	_glas.scale = Vector2.ONE * 0.62
	Flaechen.setze(_glas, Flaechen.Anker.UNTEN_LINKS, 90, 720, 400, 520)
	grund.add_child(_glas)
	var name_ := Flaechen.text(Texte.text("zone.%d" % zone), 76, "titel", Flaechen.GELB)
	Flaechen.setze(name_, Flaechen.Anker.UNTEN_LINKS, 380, 712, 1300, 100)
	spruch.add_theme_font_size_override("font_size", 32)
	Flaechen.setze(spruch, Flaechen.Anker.UNTEN_LINKS, 380, 812, 1400, 60)
	var tipp := Flaechen.text("%s  %s" % [Texte.text("laden.tipp"), Texte.zufall("tipp.zone%d" % zone)], 30, "blase", Color("#ffdf94"))
	Flaechen.setze(tipp, Flaechen.Anker.UNTEN_LINKS, 380, 890, 1400, 110)
	for l: Label in [name_, spruch, tipp]:
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		grund.add_child(l)
	tipp.vertical_alignment = VERTICAL_ALIGNMENT_TOP


func lade(pfad: String) -> void:
	var baum := Spiel.get_tree()
	Vorbau.lade_shader()
	ResourceLoader.load_threaded_request(pfad)
	var stand := []
	var zeit := 0.0
	var mindestens := 0.0 if Aufruf.hat("selbstlauf") or Aufruf.testlauf() or Aufruf.nimmt_auf() else _mindestzeit()
	while true:
		await baum.process_frame
		zeit += baum.root.get_process_delta_time()
		var s := ResourceLoader.load_threaded_get_status(pfad, stand)
		if _glas:
			_glas.stand = minf(stand[0] if not stand.is_empty() else 0.0, zeit / maxf(mindestens, 0.01))
		if s == ResourceLoader.THREAD_LOAD_FAILED or s == ResourceLoader.THREAD_LOAD_INVALID_RESOURCE:
			push_error("Szene lässt sich nicht laden: " + pfad)
			break
		if s == ResourceLoader.THREAD_LOAD_LOADED and zeit >= mindestens:
			break
	Spiel.vergiss_zone()
	var szene: PackedScene = ResourceLoader.load_threaded_get(pfad)
	if szene:
		baum.change_scene_to_packed(szene)
		await baum.scene_changed
		await baum.process_frame
		await Vorbau.zeige()
	_fertig()


## So lange steht er mindestens da, damit man den Tipp lesen kann
func _mindestzeit() -> float:
	return Werte.zahl("szenen", "dauer.laden")


## Der neue Raum steht. Die Tür im freien Spiel geht hier erst auf.
func _fertig() -> void:
	queue_free()


## Eckiges Bierglas mit Henkel, Blasen, Schaum und Tresen darunter
class Glas extends Control:
	var stand := 0.0
	## Mit Tresen und Untersetzer darunter
	var tresen := true
	var _zeigt := 0.0
	var _uhr := 0.0

	func _process(delta: float) -> void:
		_uhr += delta
		_zeigt = maxf(_zeigt, lerpf(_zeigt, stand, minf(delta * 9.0, 1.0)))
		queue_redraw()

	func _draw() -> void:
		var o := Vector2(70, 40)
		var b := 230.0
		var h := 400.0
		# Tresen und Untersetzer
		if tresen:
			draw_rect(Rect2(-240, o.y + h + 12, 880, 34), Color("#7a4a2c"))
			draw_rect(Rect2(-240, o.y + h + 12, 880, 7), Color("#a86c3e"))
			draw_rect(Rect2(-240, o.y + h + 46, 880, 12), Color("#3a2016"))
		draw_colored_polygon(PackedVector2Array([Vector2(30, o.y + h + 14), Vector2(340, o.y + h + 14), Vector2(326, o.y + h + 2), Vector2(44, o.y + h + 2)]), Color("#e0d4b8"))
		# Henkel
		var henkel := PackedVector2Array([o + Vector2(b - 4, 90), o + Vector2(b + 62, 104), o + Vector2(b + 88, 150), o + Vector2(b + 82, 240), o + Vector2(b + 50, 288), o + Vector2(b - 12, 300)])
		draw_polyline(henkel, Flaechen.DUNKEL, 42.0)
		draw_polyline(henkel, Color("#a8c4d0"), 26.0)
		draw_polyline(henkel, Color("#dcecf2"), 7.0)
		var l := func(y: float) -> float: return o.x + 14.0 * y / h
		var r := func(y: float) -> float: return o.x + b - 14.0 * y / h
		draw_colored_polygon(PackedVector2Array([o + Vector2(-10, -10), o + Vector2(b + 10, -10), o + Vector2(b - 4, h + 10), o + Vector2(4, h + 10)]), Flaechen.DUNKEL)
		draw_colored_polygon(PackedVector2Array([o, o + Vector2(b, 0), o + Vector2(b - 14, h), o + Vector2(14, h)]), Color("#4a4458"))
		var voll := h - 14.0 - (h - 74.0) * _zeigt
		if _zeigt > 0.01:
			for i in 6:
				var y0 := lerpf(voll, h - 14.0, i / 6.0)
				var y1 := lerpf(voll, h - 14.0, (i + 1) / 6.0)
				draw_colored_polygon(PackedVector2Array([Vector2(l.call(y0) + 12, o.y + y0), Vector2(r.call(y0) - 12, o.y + y0), Vector2(r.call(y1) - 12, o.y + y1 + 1), Vector2(l.call(y1) + 12, o.y + y1 + 1)]), Color("#ffc640").lerp(Color("#d87a1c"), i / 5.0))
			for i in 16:
				var hoch := fmod(_uhr * (0.25 + (i % 5) * 0.06) + i * 0.137, 1.0)
				var y := lerpf(h - 20.0, voll + 16.0, hoch)
				draw_circle(Vector2(o.x + 34 + fmod(i * 53.0, b - 68.0) + sin(_uhr * 3.0 + i) * 3.0, o.y + y), 3.0 + i % 3, Color(1, 0.95, 0.75, 0.75), true, -1.0, true)
			# Schaumkrone, läuft bei vollem Glas über
			for i in 9:
				var x := o.x + 24 + i * (b - 48.0) / 8.0
				draw_circle(Vector2(x, o.y + voll - 6 + sin(i * 2.1 + _uhr) * 3.0), 23.0 + (i * 7 % 9), Color("#fff4dc"))
			if _zeigt > 0.9:
				var lauf := (_zeigt - 0.9) * 10.0
				draw_rect(Rect2(o.x + 6, o.y + voll - 4, 20, 120.0 * lauf), Color("#fff4dc"))
				draw_circle(Vector2(o.x + 16, o.y + voll - 4 + 120.0 * lauf), 13.0, Color("#fff4dc"))
		# Rillen und Glanz
		for i in 4:
			var x := o.x + 44 + i * 47.0
			draw_line(Vector2(x, o.y + 96), Vector2(x + (1.5 - i) * 3.0, o.y + h - 28), Color(1, 1, 1, 0.13), 9.0)
		draw_line(o + Vector2(24, 26), o + Vector2(33, h - 40), Color(1, 1, 1, 0.5), 8.0)
		draw_rect(Rect2(o.x + 14, o.y + h - 14, b - 28, 14), Color("#a8c4d0"))
