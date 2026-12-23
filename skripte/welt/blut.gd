class_name Blut
## Spritzer und Flecken aus eckigen Dreiecken.

const FARBEN := [Color("#a3191e"), Color("#7c0203")]

static var _netz: ArrayMesh
static var _stoff: StandardMaterial3D
static var _flecken: Array = []


static func _dreieck() -> ArrayMesh:
	if _netz == null:
		_netz = ArrayMesh.new()
		var a := []
		a.resize(Mesh.ARRAY_MAX)
		a[Mesh.ARRAY_VERTEX] = PackedVector3Array([Vector3(-0.5, 0, -0.3), Vector3(0.5, 0, -0.2), Vector3(0, 0, 0.6)])
		a[Mesh.ARRAY_NORMAL] = PackedVector3Array([Vector3.UP, Vector3.UP, Vector3.UP])
		_netz.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)
		_stoff = StandardMaterial3D.new()
		_stoff.vertex_color_use_as_albedo = true
		_stoff.cull_mode = BaseMaterial3D.CULL_DISABLED
		_stoff.roughness = 0.4
		_netz.surface_set_material(0, _stoff)
	return _netz


static func leeren() -> void:
	_netz = null
	_stoff = null
	_flecken.clear()


## Spritzer aus der Figur in Schlagrichtung, dazu Zähne bei schweren Treffern
static func spritze(z: Kaempfer, t: Treffer) -> void:
	if not Spiel.laeuft() or t.blut <= 0:
		return
	var anzahl := t.blut
	if z.liegt:
		anzahl = clampi(t.blut * 2, 20, 60)
	_wolke(z.mitte() + Vector3.UP * 0.3, t.richtung, anzahl, FARBEN[0], 0.07)
	if t.angriff in ["schwer", "kopfnuss", "tritt"]:
		_wirf("zahn", 1 + Spiel.zufall.randi() % 2, z, t.richtung)
		if Spiel.fistus:
			Spiel.fistus.sichtfeld_ruck = 1.0
	elif t.angriff == "flasche":
		_wirf("scherbe", 5, z, t.richtung)
	elif t.angriff in ["messer", "splitter"] and not z.liegt:
		_an_wand(z, t.richtung)
	if z.tot:
		_lache(z)
	Spiel.stand.flecken.blut = minf(Spiel.stand.flecken.blut + Werte.zahl("kampf", "flecken.blut"), 1.0)
	if t.toetet or z.liegt:
		fleck(z.global_position + t.richtung * 0.4, 0.45)
		Ton.spiele("blut_spritzt", z.global_position)


## Zähne und Scherben fliegen einzeln und bleiben liegen
static func _wirf(name_: String, anzahl: int, z: Kaempfer, richtung: Vector3) -> void:
	for i in anzahl:
		var quer := Vector3(randf_range(-1, 1), 0, randf_range(-1, 1))
		Teilchen.wirf(name_, z.mitte() + Vector3.UP * 0.45, richtung * randf_range(1.6, 3.2) + quer * 0.8 + Vector3.UP * randf_range(1.8, 3.2))


## Klingen spritzen bis an die nächste Wand, sonst auf den Boden
static func _an_wand(z: Kaempfer, richtung: Vector3) -> void:
	var von := z.mitte()
	var stoss := z.get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(von, von + richtung * 2.5 + Vector3.DOWN * 0.2, Kaempfer.EBENE_WELT))
	if stoss.is_empty() or stoss.normal.y > 0.5:
		fleck(z.global_position + richtung * 0.6, 0.45)
	else:
		fleck(stoss.position, 0.45, stoss.normal)


## Unter einem Toten wächst der Fleck auf 1 m
static func _lache(z: Kaempfer) -> void:
	var m := fleck(z.global_position, 0.9)
	m.scale = Vector3.ONE * 0.1
	m.set_meta("lache", z)
	var t := m.create_tween()
	t.tween_interval(1.8)
	var kennung := z.get_instance_id()
	t.tween_callback(func() -> void:
		var wer := instance_from_id(kennung) as Kaempfer
		if wer:
			# Unter dem Rumpf, nicht unter den Füßen
			var rumpf := wer.huefte()
			m.global_position = Vector3(rumpf.x, wer.global_position.y + 0.014, rumpf.z))
	t.tween_property(m, "scale", Vector3.ONE, 5.0).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)


static func _wolke(ort: Vector3, richtung: Vector3, anzahl: int, farbe: Color, gross: float) -> void:
	var p := CPUParticles3D.new()
	p.mesh = _dreieck()
	p.amount = anzahl
	p.lifetime = 0.9
	p.one_shot = true
	p.explosiveness = 1.0
	p.direction = (richtung + Vector3.UP * 0.6).normalized()
	p.spread = 38.0
	p.initial_velocity_min = 2.0
	p.initial_velocity_max = 5.5
	p.scale_amount_min = gross * 0.6
	p.scale_amount_max = gross * 1.5
	p.particle_flag_rotate_y = true
	p.angular_velocity_max = 500.0
	p.color = farbe
	Spiel.zone.add_child(p)
	p.global_position = ort
	p.emitting = true
	p.finished.connect(p.queue_free)


## Fleck am Boden, höchstens 120 gleichzeitig, vergeht nach 45 s
static func fleck(ort: Vector3, radius: float, normale := Vector3.UP) -> MultiMeshInstance3D:
	var m := MultiMeshInstance3D.new()
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.mesh = _dreieck()
	mm.instance_count = 9
	for i in 9:
		var w := Spiel.zufall.randf() * TAU
		var b := Basis(Vector3.UP, w).scaled(Vector3.ONE * radius * Spiel.zufall.randf_range(0.5, 1.1))
		mm.set_instance_transform(i, Transform3D(b, Vector3(cos(w), 0, sin(w)) * radius * 0.45 * Spiel.zufall.randf() + Vector3.UP * 0.001 * i))
		mm.set_instance_color(i, FARBEN[i % 2])
	m.multimesh = mm
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	Spiel.zone.add_child(m)
	m.global_position = ort + normale * 0.012
	if normale.y < 0.9:
		m.global_basis = Basis(Quaternion(Vector3.UP, normale))
	_flecken = _flecken.filter(func(f: Variant) -> bool: return is_instance_valid(f))
	_flecken.append(m)
	if _flecken.size() > int(Werte.zahl("kampf", "wucht.flecken")):
		_flecken.pop_front().queue_free()
	var t := m.create_tween()
	t.tween_interval(Werte.zahl("kampf", "wucht.flecken_bleiben"))
	t.tween_callback(m.queue_free)
	return m
