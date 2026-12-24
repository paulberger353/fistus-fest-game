class_name Statusanzeige
extends Control
## Unten in der Mitte: Fistus' Kopf, links seine Leber (Leben), rechts das Bierglas (Pegel), dazu die Blase bei Druck
## und Dampf aus den Ohren bei Wut. Maße wie in Kapitel 19.

const BILDTAKT := 1.0 / 15.0
const RAHMEN := [Color("#d9a441"), Color("#d98a2e"), Color("#c8502a"), Color("#b3203a")]
## Umriss der Leber, 0 bis 1
const LEBER := [Vector2(0.02, 0.42), Vector2(0.10, 0.18), Vector2(0.28, 0.05), Vector2(0.50, 0.07), Vector2(0.66, 0.16), Vector2(0.86, 0.14), Vector2(0.99, 0.26),
	Vector2(0.94, 0.45), Vector2(0.78, 0.58), Vector2(0.60, 0.66), Vector2(0.46, 0.82), Vector2(0.28, 0.97), Vector2(0.11, 0.90), Vector2(0.03, 0.68)]

var _fenster: SubViewport
var _bild: TextureRect
var _kopf: Node3D
var _kopfstufe := -1
var _kamera: Camera3D
var _rest := 0.0
var _uhr := 0.0
var _schlag := 0.0
var _heilung := 0.0
var _leben := 100.0
var _pegel := 0.0


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	Flaechen.setze(self, Flaechen.Anker.UNTEN_MITTE, 700, 780, 560, 270)


func _ready() -> void:
	_fenster = SubViewport.new()
	_fenster.size = Vector2i(168, 168)
	_fenster.own_world_3d = true
	_fenster.transparent_bg = true
	_fenster.msaa_3d = Viewport.MSAA_4X
	_fenster.positional_shadow_atlas_size = 0
	_fenster.render_target_update_mode = SubViewport.UPDATE_DISABLED
	add_child(_fenster)
	var u := WorldEnvironment.new()
	u.environment = Environment.new()
	u.environment.background_mode = Environment.BG_COLOR
	u.environment.background_color = Color(0, 0, 0, 0)
	u.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	u.environment.ambient_light_color = Color("#8a7690")
	u.environment.ambient_light_energy = 0.7
	_fenster.add_child(u)
	for p: Array in [[Vector3(-35, 35, 0), Color("#ffd9a8"), 1.5], [Vector3(-10, -150, 0), Color("#ff5ab4"), 0.9]]:
		var l := DirectionalLight3D.new()
		l.rotation_degrees = p[0]
		l.light_color = p[1]
		l.light_energy = p[2]
		_fenster.add_child(l)
	_kamera = Camera3D.new()
	_kamera.fov = 24.0
	_fenster.add_child(_kamera)
	_bild = TextureRect.new()
	_bild.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_bild.texture = _fenster.get_texture()
	_bild.position = Vector2(176, 88)
	_bild.size = Vector2(168, 168)
	_bild.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	# Der Kopf bleibt im runden Rahmen
	var m := ShaderMaterial.new()
	m.shader = load("res://shader/portraet.gdshader")
	_bild.material = m
	_bild.show_behind_parent = true
	add_child(_bild)
	Ereignisse.treffer.connect(func(_t: Treffer, z: Node) -> void:
		if z is Fistus:
			_schlag = 1.0)


func _wechsle_kopf(stufe: int) -> void:
	if stufe == _kopfstufe:
		return
	_kopfstufe = stufe
	if _kopf:
		_kopf.free()
	_kopf = Node3D.new()
	_fenster.add_child(_kopf)
	var netz: MeshInstance3D = Sache.hole_netz("kopf_stufe_%d" % stufe)
	var kasten := netz.mesh.get_aabb()
	netz.position = -kasten.get_center()
	_kopf.add_child(netz)
	var weit := maxf(kasten.size.y, kasten.size.x) * 0.60 / tan(deg_to_rad(12.0))
	# Die Modelle schauen nach +z
	_kamera.position = Vector3(0, 0.0, weit)
	_kamera.near = 0.02


func _process(delta: float) -> void:
	if not is_visible_in_tree():
		return
	var k := Spiel.koerper
	_uhr += delta
	_schlag = maxf(_schlag - delta * 2.4, 0.0)
	_heilung = maxf(_heilung - delta * 1.5, 0.0)
	if k.leben > _leben + 2.0:
		_heilung = 1.0
	_leben = lerpf(_leben, k.leben, minf(delta * 8.0, 1.0)) if absf(_leben - k.leben) > 0.1 else k.leben
	_pegel = lerpf(_pegel, k.pegel, minf(delta * 4.0, 1.0)) if absf(_pegel - k.pegel) > 0.1 else k.pegel
	_rest -= delta
	if _rest <= 0.0:
		_rest = BILDTAKT
		_wechsle_kopf(clampi(k.stufe(), 1, 4))
		var suff := clampf(k.pegel / 100.0, 0.0, 1.2)
		var irre := (_kopfstufe - 1) / 3.0
		_kopf.rotation = Vector3(sin(_uhr * 1.7) * 0.05 + suff * 0.10 - _schlag * 0.45, sin(_uhr * 0.9) * (0.16 + suff * 0.28) + sin(_uhr * 31.0) * 0.03 * irre, sin(_uhr * 1.3) * suff * 0.22 + _schlag * 0.35)
		_kopf.scale = Vector3.ONE * (1.0 - _schlag * 0.08)
		(_bild.material as ShaderMaterial).set_shader_parameter("blut", clampf((60.0 - k.leben) / 60.0, 0.0, 1.0))
		(_bild.material as ShaderMaterial).set_shader_parameter("schlag", _schlag)
		_fenster.render_target_update_mode = SubViewport.UPDATE_ONCE
	queue_redraw()


func _draw() -> void:
	var k := Spiel.koerper
	_zeichne_dampf(k)
	_zeichne_leber(k)
	_zeichne_glas(k)
	_zeichne_blase(k)
	var m := Vector2(260, 172)
	var ton: Color = RAHMEN[clampi(_kopfstufe - 1, 0, 3)]
	if _schlag > 0.0:
		ton = ton.lerp(Color("#ff3020"), _schlag)
	draw_arc(m, 88.0, 0, TAU, 14, Flaechen.DUNKEL, 13.0, true)
	draw_arc(m, 88.0, 0, TAU, 14, ton, 6.0, true)
	draw_arc(m, 88.0, PI * 1.05, PI * 1.6, 6, ton.lightened(0.5), 3.0, true)


static func _in(r: Rect2, punkte: Array) -> PackedVector2Array:
	var p := PackedVector2Array()
	for v: Vector2 in punkte:
		p.append(r.position + v * r.size)
	return p


func _zahl(ort: Vector2, text: String, ton := Flaechen.HELL, gross := 26) -> void:
	var s := Flaechen.schrift("blase")
	var b := s.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, gross).x
	draw_string_outline(s, ort - Vector2(b / 2.0, 0), text, HORIZONTAL_ALIGNMENT_LEFT, -1, gross, 9, Flaechen.DUNKEL)
	draw_string(s, ort - Vector2(b / 2.0, 0), text, HORIZONTAL_ALIGNMENT_LEFT, -1, gross, ton)


## Füllt nur den Teil unterhalb von y
func _fuelle_bis(form: PackedVector2Array, y: float, ton: Color) -> void:
	var weit := PackedVector2Array([Vector2(-50, y), Vector2(700, y), Vector2(700, 400), Vector2(-50, 400)])
	for teil in Geometry2D.intersect_polygons(form, weit):
		if teil.size() > 2:
			draw_colored_polygon(teil, ton)


func _zeichne_leber(k: Koerper) -> void:
	var wackel := Vector2.ZERO
	if k.leben < 25.0:
		wackel = Vector2(sin(_uhr * 41.0), cos(_uhr * 37.0)) * 3.0
	wackel += Vector2(sin(_uhr * 60.0) * 7.0 * _schlag, 0)
	var r := Rect2(Vector2(14, 146) + wackel, Vector2(146, 104))
	var form := _in(r, LEBER)
	var anteil := clampf(_leben / 100.0, 0.0, 1.0)
	# Rosig über Braun zu Schwarz
	var ton := Color("#5a3524").lerp(Color("#d8604f"), clampf((anteil - 0.45) / 0.55, 0.0, 1.0)) if anteil > 0.45 else Color("#1d1512").lerp(Color("#5a3524"), anteil / 0.45)
	if _heilung > 0.0:
		ton = ton.lerp(Color("#8cf0a4"), _heilung * 0.6)
	var rand := form.duplicate()
	rand.append(form[0])
	draw_polyline(rand, Flaechen.DUNKEL, 13.0, true)
	draw_colored_polygon(form, Color("#2a1a1c"))
	_fuelle_bis(form, r.position.y + r.size.y * (1.0 - anteil * 0.95), ton)
	# Kanten wie bei den Modellen: helle Fläche oben, dunkler Lappen unten, Spalt
	draw_colored_polygon(_in(r, [Vector2(0.12, 0.22), Vector2(0.29, 0.09), Vector2(0.50, 0.11), Vector2(0.60, 0.20), Vector2(0.38, 0.30), Vector2(0.18, 0.36)]), Color(1, 0.86, 0.78, 0.10 + 0.22 * anteil))
	draw_colored_polygon(_in(r, [Vector2(0.05, 0.66), Vector2(0.24, 0.72), Vector2(0.46, 0.80), Vector2(0.28, 0.95), Vector2(0.12, 0.88)]), Color(0, 0, 0, 0.22))
	draw_polyline(_in(r, [Vector2(0.62, 0.17), Vector2(0.58, 0.36), Vector2(0.63, 0.50), Vector2(0.58, 0.64)]), Color(0, 0, 0, 0.45), 4.0, true)
	# Je kränker, desto mehr Flecken
	var flecken := [Vector2(0.22, 0.50), Vector2(0.42, 0.44), Vector2(0.78, 0.34), Vector2(0.30, 0.76), Vector2(0.50, 0.62), Vector2(0.14, 0.62), Vector2(0.70, 0.46), Vector2(0.36, 0.24)]
	for i in roundi((1.0 - anteil) * flecken.size()):
		draw_circle(r.position + flecken[i] * r.size, 5.0 + (i * 5) % 4, Color(0.06, 0.03, 0.03, 0.75))
	if k.leben < 25.0:
		var t := fposmod(_uhr * 0.9, 1.0)
		draw_circle(r.position + Vector2(0.24, 0.97) * r.size + Vector2(0, t * 16.0), 5.0 * (1.0 - t * 0.5), Color("#a8141c", 1.0 - t))
	_zahl(r.position + Vector2(74, 66) - wackel, "%d" % ceili(k.leben), Color("#ff9a86") if k.leben < 25.0 else Flaechen.HELL, 32)


func _zeichne_glas(k: Koerper) -> void:
	var voll := clampf(_pegel / 100.0, 0.0, 1.0)
	var kipp := sin(_uhr * 6.0) * 0.05 if k.pegel <= 1.0 else sin(_uhr * 2.0) * 0.012
	var fuss := Vector2(412, 252)
	draw_set_transform(fuss, kipp, Vector2.ONE)
	var glas := PackedVector2Array([Vector2(-46, -122), Vector2(46, -122), Vector2(38, 0), Vector2(-38, 0)])
	# Henkel
	draw_arc(Vector2(44, -62), 27.0, -PI * 0.42, PI * 0.42, 9, Flaechen.DUNKEL, 20.0, true)
	draw_arc(Vector2(44, -62), 27.0, -PI * 0.42, PI * 0.42, 9, Color("#cfe2ea", 0.9), 9.0, true)
	var rand := glas.duplicate()
	rand.append(glas[0])
	draw_polyline(rand, Flaechen.DUNKEL, 13.0, true)
	draw_colored_polygon(glas, Color("#3b3148", 0.92))
	if voll > 0.01:
		var y := lerpf(-6.0, -112.0, voll)
		# Fast leer schwappt es weniger, sonst reicht die Welle unter den Boden
		var welle := sin(_uhr * 2.6) * minf(3.0, (-5.0 - y) * 0.8)
		var breit := func(h: float) -> float: return lerpf(34.0, 42.0, -h / 122.0)
		draw_colored_polygon(PackedVector2Array([Vector2(-breit.call(y), y + welle), Vector2(breit.call(y), y - welle), Vector2(33, -5), Vector2(-33, -5)]), Flaechen.GELB if k.pegel < 90.0 else Color("#ee8a2a"))
		draw_colored_polygon(PackedVector2Array([Vector2(-breit.call(y), y + welle), Vector2(-breit.call(y) + 16, y + welle), Vector2(-18, -5), Vector2(-33, -5)]), Color(1, 0.93, 0.6, 0.45))
		for i in 7:
			var t := fposmod(_uhr * (0.35 + (i % 3) * 0.12) + i * 0.23, 1.0)
			draw_circle(Vector2(-22.0 + (i * 17) % 46, lerpf(-8.0, y + 8.0, t)), 2.0 + i % 2, Color(1, 0.97, 0.8, 0.75))
		var h := 6.0 + voll * 11.0
		for i in 6:
			var x := lerpf(-breit.call(y) + 6.0, breit.call(y) - 6.0, i / 5.0)
			draw_circle(Vector2(x, y - h * 0.35 + sin(_uhr * 1.5 + i) * 1.5), h * 0.62 + (i % 2) * 2.0, Color("#fff4dc"))
	draw_line(Vector2(34, -112), Vector2(28, -16), Color(1, 1, 1, 0.35), 5.0, true)
	draw_line(Vector2(-39, -121), Vector2(39, -121), Color(1, 1, 1, 0.55), 4.0, true)
	draw_set_transform(Vector2.ZERO)
	_zahl(fuss + Vector2(0, -44), "%d %%" % roundi(k.pegel), Color("#ff9a86") if k.pegel >= 90.0 else Flaechen.HELL, 28)
	if k.schaeumt:
		for i in 24:
			var quillt := fposmod(i * 0.37 + _uhr * (0.35 + (i % 5) * 0.08), 1.0)
			var seite := -1.0 if i % 2 == 0 else 1.0
			var ort := fuss + Vector2(seite * (12.0 + quillt * 48.0), -126.0 - sin(quillt * PI) * 25.0 + quillt * quillt * 70.0)
			var gr := 7.0 + (i % 4) * 2.5
			draw_circle(ort, gr + 2.0, Color("#b98a4a", 0.7 * (1.0 - quillt)))
			draw_circle(ort, gr, Color("#fff6e0", 1.0 - quillt * 0.6))


func _zeichne_blase(k: Koerper) -> void:
	if k.drang < 50.0:
		return
	var druck := clampf((k.drang - 50.0) / 50.0, 0.0, 1.0)
	var m := Vector2(520, 208)
	if k.drang >= 100.0:
		m += Vector2(sin(_uhr * 45.0), cos(_uhr * 39.0)) * 2.5
	var r := 25.0 + druck * 10.0 + sin(_uhr * (3.0 + druck * 7.0)) * 1.6
	var ton := Color("#e8d23c").lerp(Color("#d8301c"), clampf((k.drang - 85.0) / 15.0, 0.0, 1.0))
	var form := PackedVector2Array()
	for i in 12:
		var w := TAU * i / 12.0
		form.append(m + Vector2(cos(w) * r, sin(w) * r * (1.12 if sin(w) > 0.0 else 0.95)))
	var hals := PackedVector2Array([m + Vector2(-9, r * 0.9), m + Vector2(9, r * 0.9), m + Vector2(5, r + 17), m + Vector2(-5, r + 17)])
	for p: PackedVector2Array in [hals, form]:
		var rand := p.duplicate()
		rand.append(p[0])
		draw_polyline(rand, Flaechen.DUNKEL, 11.0, true)
	draw_colored_polygon(hals, ton.darkened(0.25))
	draw_colored_polygon(form, ton.darkened(0.4))
	_fuelle_bis(form, m.y + r - r * 2.0 * clampf(k.drang / 100.0, 0.0, 1.0), ton)
	draw_colored_polygon(PackedVector2Array([m + Vector2(-r * 0.65, -r * 0.2), m + Vector2(-r * 0.2, -r * 0.7), m + Vector2(-r * 0.05, -r * 0.4), m + Vector2(-r * 0.4, 0)]), Color(1, 1, 1, 0.45))
	_zahl(m + Vector2(0, 10), "%d" % roundi(k.drang), Flaechen.HELL, 24)


## Aus beiden Ohren ab halber Wut, bei voller Wut ein dicker Strahl
func _zeichne_dampf(k: Koerper) -> void:
	if not Spiel.kann("raserei") or k.wut < 50.0:
		return
	var kraft := clampf((k.wut - 50.0) / 50.0, 0.15, 1.0)
	var ton := Color("#ffe9de").lerp(Color("#ff7a4a"), 1.0 if k.wut >= 100.0 else 0.0)
	for seite: float in [-1.0, 1.0]:
		for i in 7:
			var t := fposmod(_uhr * (0.8 + kraft * 0.9) + i / 7.0, 1.0)
			var ort := Vector2(260.0 + seite * (84.0 + t * (34.0 + 22.0 * kraft)), 150.0 - t * (46.0 + 44.0 * kraft) + sin(_uhr * 5.0 + i) * 3.0)
			draw_circle(ort, (6.0 + t * 15.0) * (0.6 + kraft * 0.6), Color(ton, (1.0 - t) * 0.75))
	_zahl(Vector2(260, 78), "%s %d" % [Texte.text("anzeige.wut"), roundi(k.wut)], Color("#ffb08a"), 20)
