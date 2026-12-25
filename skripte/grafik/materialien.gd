class_name Materialien
## Ordnet den Materialnamen aus den Modellen die Materialien im Spiel zu.

static var _cache := {}


static func hole(name_: String) -> Material:
	if not _cache.has(name_):
		_cache[name_] = _bauen(name_)
	return _cache[name_]


## Vor dem Beenden aufrufen, sonst meldet Godot nicht freigegebene Ressourcen.
static func leeren() -> void:
	_cache.clear()


## Setzt die Materialien für einen Knoten und alles darunter.
static func anwenden(wurzel: Node) -> void:
	var netze := wurzel.find_children("*", "MeshInstance3D", true, false)
	if wurzel is MeshInstance3D:
		netze.append(wurzel)
	for m: MeshInstance3D in netze:
		for i in m.mesh.get_surface_count():
			var alt := m.mesh.surface_get_material(i)
			m.set_surface_override_material(i, hole(alt.resource_name if alt else "Farbe"))


static func _bauen(name_: String) -> Material:
	match name_:
		"Flecken":
			return _shader("res://shader/flecken.gdshader")
		"Matt", "Lack", "Gebraucht":
			# Marias Wagen und die Fahrt: ohne Glanz, „Gebraucht" dazu mit Flecken, Kratzern und Rissen
			var u := _shader("res://shader/gebraucht.gdshader")
			u.set_shader_parameter("dreck", {"Matt": 0.0, "Lack": 0.42, "Gebraucht": 0.80}[name_])
			return u
		"Leuchten":
			return _shader("res://shader/leuchten.gdshader")
		"Glas":
			var g := StandardMaterial3D.new()
			g.vertex_color_use_as_albedo = true
			g.albedo_color = Color(1, 1, 1, 0.45)
			g.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			g.roughness = 0.08
			g.metallic_specular = 0.8
			g.rim_enabled = true
			g.rim = 0.6
			return g
		"Spiegel":
			var s := StandardMaterial3D.new()
			s.vertex_color_use_as_albedo = true
			s.metallic = 0.35
			s.emission_enabled = true
			s.emission = Color("#6a5a9a")
			s.emission_energy_multiplier = 0.35
			s.roughness = 0.22
			return s
	var f := _shader("res://shader/farbe.gdshader")
	if name_ == "Kulisse":
		# Wände und Einrichtung ohne den farbigen Saum, damit sich die Figuren abheben
		f.set_shader_parameter("kante", 0.12)
		f.set_shader_parameter("saum", 0.12)
		f.set_shader_parameter("abnutzung", 1.0)
	return f


static func _shader(pfad: String) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = load(pfad)
	return m
