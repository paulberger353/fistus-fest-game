class_name Stern
## Funkeln: ein flacher Stern mit vier langen und vier kurzen Zacken, der immer zur Kamera zeigt.

static var _netz: ArrayMesh


static func neu() -> MeshInstance3D:
	if _netz == null:
		_netz = _baue()
	var m := MeshInstance3D.new()
	m.mesh = _netz
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	m.visible = false
	var s := StandardMaterial3D.new()
	s.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	s.albedo_color = Color("#fff6d8") * 1.8
	s.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	s.vertex_color_use_as_albedo = true
	s.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	s.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	s.billboard_keep_scale = true
	s.cull_mode = BaseMaterial3D.CULL_DISABLED
	s.disable_fog = true
	s.no_depth_test = true
	m.material_override = s
	return m


static func _baue() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 16:
		var a := TAU * i / 16.0
		var b := TAU * (i + 1) / 16.0
		for p: Vector3 in [Vector3.ZERO, _zacke(i, a), _zacke(i + 1, b)]:
			st.set_color(Color(1, 1, 1, 0.9 if p == Vector3.ZERO else 0.15))
			st.add_vertex(p)
	return st.commit()


static func _zacke(i: int, w: float) -> Vector3:
	var r: float = 0.05 if i % 2 else (0.42 if i % 4 == 0 else 0.18)
	return Vector3(cos(w), sin(w), 0) * r
