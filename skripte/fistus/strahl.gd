class_name Strahl
extends Node3D
## Der Strahl beim Pinkeln und Kotzen: ein wackliger Bogen, der dort endet, wo er auftrifft, mit Spritzern.

const STUECKE := 22
const ECKEN := 6

## Wo er auftrifft, INF ohne Treffer. liegt_flach: auf dem Boden, nicht an einer Wand
var ort := Vector3.INF
var liegt_flach := false
## Kotzen: dick, trüb, in Schüben und mit Brocken
var schwall := false

var _netz := MeshInstance3D.new()
var _spritzer: CPUParticles3D
var _an := 0.0
var _uhr := 0.0
var _druck := 1.0
var _punkte := PackedVector3Array()


func _ready() -> void:
	top_level = true
	_netz.mesh = ArrayMesh.new()
	_netz.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_netz)
	var m := StandardMaterial3D.new()
	m.albedo_color = Color("#ffe14d", 0.86)
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.roughness = 0.08
	m.metallic_specular = 0.8
	m.emission_enabled = true
	m.emission = Color("#c79a10")
	m.emission_energy_multiplier = 0.35
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	if schwall:
		m.albedo_color = Color("#bdb950")
		m.transparency = BaseMaterial3D.TRANSPARENCY_DISABLED
		m.roughness = 0.3
		m.emission = Color("#8f9a30")
		m.emission_energy_multiplier = 0.12
	_netz.material_override = m
	_spritzer = CPUParticles3D.new()
	var k := SphereMesh.new()
	k.radius = 0.011
	k.height = 0.022
	k.radial_segments = 6
	k.rings = 3
	k.material = m
	_spritzer.mesh = k
	_spritzer.amount = 46
	_spritzer.lifetime = 0.38
	_spritzer.direction = Vector3.UP
	_spritzer.spread = 62.0
	_spritzer.initial_velocity_min = 0.5
	_spritzer.initial_velocity_max = 1.7
	_spritzer.scale_amount_min = 0.4
	_spritzer.local_coords = false
	_spritzer.emitting = false
	if schwall:
		k.radius = 0.024
		k.height = 0.036
		k.radial_segments = 5
		k.rings = 2
		var verlauf := Gradient.new()
		verlauf.colors = PackedColorArray([Color("#b3a748"), Color("#d8c987"), Color("#c4733a"), Color("#7d8a3c")])
		verlauf.offsets = PackedFloat32Array([0.0, 0.55, 0.8, 1.0])
		verlauf.interpolation_mode = Gradient.GRADIENT_INTERPOLATE_CONSTANT
		var bunt := m.duplicate()
		bunt.albedo_color = Color.WHITE
		bunt.vertex_color_use_as_albedo = true
		bunt.vertex_color_is_srgb = true
		k.material = bunt
		_spritzer.color_initial_ramp = verlauf
		_spritzer.amount = 90
		_spritzer.lifetime = 0.5
		_spritzer.initial_velocity_max = 2.1
	add_child(_spritzer)


## In jedem Rechenschritt, solange es läuft. druck 0 bis 1.
func ziele(von: Vector3, richtung: Vector3, druck: float, delta: float) -> void:
	_uhr += delta
	_an = minf(_an + delta * 5.0, 1.0)
	var puls := 1.0 + sin(_uhr * 9.0) * 0.035 + sin(_uhr * 23.0) * 0.02
	var v := richtung * Werte.zahl("fistus", "kotzen.tempo" if schwall else "drang.strahl_tempo") * lerpf(0.45, 1.0, druck) * puls
	_druck = druck
	v = v.rotated(Vector3.UP, sin(_uhr * 2.7) * 0.025)
	var raum := get_world_3d().direct_space_state
	var p := von
	var dt := 0.034
	_punkte = PackedVector3Array([p])
	ort = Vector3.INF
	for i in int(STUECKE * _an):
		var q := p + v * dt
		v.y -= 9.8 * dt
		var frage := PhysicsRayQueryParameters3D.create(p, q, Kaempfer.EBENE_WELT | Kaempfer.EBENE_FIGUREN)
		var t := raum.intersect_ray(frage)
		if not t.is_empty():
			ort = t.position
			liegt_flach = t.normal.y > 0.7
			_punkte.append(ort)
			_spritzer.global_position = ort + t.normal * 0.01
			_spritzer.direction = t.normal
			break
		_punkte.append(q)
		p = q
	_spritzer.emitting = ort != Vector3.INF
	_baue()


func aus() -> void:
	_an = 0.0
	ort = Vector3.INF
	_spritzer.emitting = false
	(_netz.mesh as ArrayMesh).clear_surfaces()


## Ist der Anfang gerade zu sehen? Für Tests
func laenge() -> int:
	return _punkte.size() if _an > 0.0 else 0


func _baue() -> void:
	var n := (_netz.mesh as ArrayMesh)
	n.clear_surfaces()
	if _punkte.size() < 2:
		return
	global_transform = Transform3D.IDENTITY
	var ecken := PackedVector3Array()
	var normalen := PackedVector3Array()
	var reihen := PackedInt32Array()
	for i in _punkte.size():
		var d := (_punkte[mini(i + 1, _punkte.size() - 1)] - _punkte[maxi(i - 1, 0)]).normalized()
		var u := d.cross(Vector3.UP if absf(d.y) < 0.95 else Vector3.RIGHT).normalized()
		var w := u.cross(d)
		# Vorn ein dünner Strang, hinten zerfällt er in Tropfen
		var weit := float(i) / STUECKE
		var r := 0.0075 + 0.006 * weit + sin(i * 2.1 - _uhr * 34.0) * 0.0045 * weit
		if schwall:
			# Klumpen wandern den Strahl hinunter, am Mund ist er schmal
			r = (0.020 + 0.034 * sqrt(weit)) * lerpf(0.5, 1.0, _druck) * (1.0 + 0.38 * sin(i * 1.7 - _uhr * 26.0) + 0.16 * sin(i * 4.1 - _uhr * 41.0))
		var wackel := (u * sin(i * 0.9 - _uhr * 21.0) + w * cos(i * 1.3 - _uhr * 17.0)) * 0.012 * weit
		for e in ECKEN:
			var s := u * cos(TAU * e / ECKEN) + w * sin(TAU * e / ECKEN)
			ecken.append(_punkte[i] + wackel + s * r)
			normalen.append(s)
		if i > 0:
			for e in ECKEN:
				var a := (i - 1) * ECKEN + e
				var b := (i - 1) * ECKEN + (e + 1) % ECKEN
				reihen.append_array([a, b, a + ECKEN, b, b + ECKEN, a + ECKEN])
	var teile := []
	teile.resize(Mesh.ARRAY_MAX)
	teile[Mesh.ARRAY_VERTEX] = ecken
	teile[Mesh.ARRAY_NORMAL] = normalen
	teile[Mesh.ARRAY_INDEX] = reihen
	n.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, teile)
