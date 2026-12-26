class_name Pfuetze
extends MeshInstance3D
## Pfütze mit eckigem, gewölbtem Rand, nassem Glanz und Spritzern drumherum. Wer hindurchläuft, rutscht vielleicht aus.
## Fistus nicht.

const ECKEN := 15

var radius := 0.6
var farbe := Color("#d8c24a", 0.6)
## Kotze: trüb und mit Brocken
var brocken := false
var _rest := 0.0
var _drin := []


static func neu(ort: Vector3) -> Pfuetze:
	var p := Pfuetze.new()
	p.radius = Werte.spanne("fistus", "drang.pfuetze")
	p.position = ort + Vector3.UP * 0.008
	return p


func _ready() -> void:
	_rest = Werte.zahl("fistus", "drang.pfuetze_bleibt")
	mesh = _baue_netz()
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# Sie breitet sich aus, statt fertig dazuliegen
	scale = Vector3(0.12, 1, 0.12)
	create_tween().tween_property(self, "scale", Vector3.ONE, 1.1).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)


func _physics_process(delta: float) -> void:
	_rest -= delta
	if _rest <= 0.0:
		queue_free()
		return
	for k: Kaempfer in get_tree().get_nodes_in_group("figuren"):
		var drin := not k.liegt and not k.fliegt and k.global_position.distance_to(global_position) < radius
		if drin and not k in _drin:
			_drin.append(k)
			if k.velocity.length() > 0.5 and Spiel.zufall.randf() < Werte.zahl("fistus", "drang.rutschen"):
				k.rutsche_aus()
		elif not drin:
			_drin.erase(k)


## Innen flach, zum Rand gewölbt und dunkler. Das Aussehen würfelt für sich, die Regeln merken davon nichts.
func _baue_netz() -> ArrayMesh:
	var s := StandardMaterial3D.new()
	s.vertex_color_use_as_albedo = true
	s.vertex_color_is_srgb = true
	s.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	s.roughness = 0.16 if brocken else 0.04
	s.metallic_specular = 0.9
	var b := SurfaceTool.new()
	b.begin(Mesh.PRIMITIVE_TRIANGLES)
	b.set_material(s)
	_lache(b, Vector2.ZERO, radius, ECKEN)
	for i in 7:
		var w := randf() * TAU
		_lache(b, Vector2.from_angle(w) * radius * randf_range(1.12, 1.4), radius * randf_range(0.04, 0.11), 6)
	var netz := b.commit()
	if brocken:
		var d := SurfaceTool.new()
		d.begin(Mesh.PRIMITIVE_TRIANGLES)
		var m := StandardMaterial3D.new()
		m.vertex_color_use_as_albedo = true
		m.vertex_color_is_srgb = true
		m.roughness = 0.35
		d.set_material(m)
		for i in 26:
			var o := Vector2.from_angle(randf() * TAU) * radius * sqrt(randf()) * 0.85
			_brocken(d, Vector3(o.x, 0.012, o.y), randf_range(0.012, 0.032), [Color("#d8c987"), Color("#c4733a"), Color("#7d8a3c"), Color("#e6dcb4")][i % 4])
		d.commit(netz)
	return netz


func _lache(b: SurfaceTool, mitte: Vector2, r: float, ecken: int) -> void:
	var rand := farbe.darkened(0.38)
	rand.a = minf(farbe.a + 0.15, 1.0)
	var hell := farbe.lightened(0.1)
	var gross := []
	for e in ecken:
		gross.append(randf_range(0.80, 1.0))
	for e in ecken:
		var n := (e + 1) % ecken
		var a := Vector2.from_angle(TAU * e / ecken)
		var c := Vector2.from_angle(TAU * n / ecken)
		var dick := minf(0.011, r * 0.1)
		# Drei Ringe: Fläche, Wulst, Kante am Boden
		var p: Array = []
		for k: Array in [[0.0, 0.5], [0.86, 0.55], [0.95, 1.0], [1.0, 0.0]]:
			var x: Vector2 = mitte + a * r * gross[e] * k[0]
			var y: Vector2 = mitte + c * r * gross[n] * k[0]
			p.append([Vector3(x.x, dick * k[1], x.y), Vector3(y.x, dick * k[1], y.y)])
		var schraeg := Vector3(a.x, 0.9, a.y).normalized()
		var schraeg2 := Vector3(c.x, 0.9, c.y).normalized()
		_dreieck(b, [p[0][0], p[1][0], p[1][1]], [Vector3.UP, Vector3.UP, Vector3.UP], [hell, farbe, farbe])
		var innen := Vector3(-a.x * 0.5, 1.0, -a.y * 0.5).normalized()
		_viereck(b, p[1], p[2], [innen, innen, Vector3.UP, Vector3.UP], farbe, rand)
		_viereck(b, p[2], p[3], [Vector3.UP, Vector3.UP, schraeg, schraeg2], rand, rand)


func _viereck(b: SurfaceTool, i: Array, a: Array, n: Array, fi: Color, fa: Color) -> void:
	_dreieck(b, [i[0], a[0], a[1]], [n[0], n[2], n[3]], [fi, fa, fa])
	_dreieck(b, [i[0], a[1], i[1]], [n[0], n[3], n[1]], [fi, fa, fi])


func _dreieck(b: SurfaceTool, ecken: Array, normalen: Array, farben: Array) -> void:
	for i in 3:
		b.set_color(farben[i])
		b.set_normal(normalen[i])
		b.add_vertex(ecken[i])


func _brocken(b: SurfaceTool, ort: Vector3, g: float, f: Color) -> void:
	var spitze := ort + Vector3(0, g * 0.7, 0)
	var dreh := randf() * TAU
	for e in 4:
		var x := ort + Vector3(cos(dreh + TAU * e / 4), 0, sin(dreh + TAU * e / 4)) * g
		var y := ort + Vector3(cos(dreh + TAU * (e + 1) / 4), 0, sin(dreh + TAU * (e + 1) / 4)) * g
		var n := (y - x).cross(spitze - x).normalized()
		if n.y < 0.0:
			n = -n
		_dreieck(b, [x, y, spitze], [n, n, n], [f, f, f.lightened(0.15)])
