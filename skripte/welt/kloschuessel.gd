class_name Kloschuessel
## Einfache eckige Schüssel mit Brille, Wasser und Spülkasten. Vorläufig, bis die Möbel des Clubs kommen.
## Ursprung am Boden in der Mitte der Schüssel, vorn ist −z.

const ECKEN := 10
const WEISS := Color("#eef3f3")
const BRILLE := Color("#3a3f4a")
const WASSER := Color("#4fa3c0")
## Von außen unten über den Rand bis hinab zum Wasser: Halbmesser, Höhe, Farbe
const PROFIL := [[0.15, 0.0, WEISS], [0.12, 0.12, WEISS], [0.21, 0.36, WEISS], [0.235, 0.42, WEISS], [0.245, 0.45, BRILLE], [0.165, 0.455, BRILLE], [0.155, 0.41, WEISS], [0.125, 0.29, WEISS], [0.0, 0.28, WASSER]]

static var _netz: ArrayMesh


static func neu(ort: Vector3) -> StaticBody3D:
	var b := Bau.koerper(Vector3(0.46, 0.45, 0.62))
	b.position = ort
	if _netz == null:
		_netz = _forme()
	var m := MeshInstance3D.new()
	m.mesh = _netz
	b.add_child(m)
	b.add_child(Bau.klotz(Vector3(0, 0.40, 0.37), Vector3(0.44, 0.42, 0.17), WEISS))
	b.add_child(Bau.klotz(Vector3(0, 0.82, 0.37), Vector3(0.48, 0.04, 0.20), WEISS))
	b.add_child(Bau.klotz(Vector3(0.12, 0.72, 0.275), Vector3(0.09, 0.03, 0.03), Color("#9aa4a8")))
	return b


static func leeren() -> void:
	_netz = null


static func _forme() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_smooth_group(-1)
	for i in PROFIL.size() - 1:
		for e in ECKEN:
			var p := [_punkt(i, e), _punkt(i, e + 1), _punkt(i + 1, e + 1), _punkt(i + 1, e)]
			for k: int in [0, 2, 1, 0, 3, 2]:
				st.set_color((PROFIL[i + 1][2] as Color).srgb_to_linear())
				st.add_vertex(p[k])
	st.generate_normals()
	var s := StandardMaterial3D.new()
	s.vertex_color_use_as_albedo = true
	s.roughness = 0.35
	s.cull_mode = BaseMaterial3D.CULL_DISABLED
	st.set_material(s)
	return st.commit()


static func _punkt(ring: int, ecke: int) -> Vector3:
	var w := TAU * ecke / ECKEN
	return Vector3(cos(w) * PROFIL[ring][0], PROFIL[ring][1], sin(w) * PROFIL[ring][0] * 1.25)
