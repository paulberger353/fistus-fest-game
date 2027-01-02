class_name Druckwelle
extends Node3D
## Ring, der über den Boden rast, dazu Staub. Nur fürs Auge.

const DAUER := 0.42

var _ring: MeshInstance3D
var _stoff: ShaderMaterial
var _uhr := 0.0
var _weite := 1.0


static func neu(ort: Vector3, weite: float, farbe: Color, staub := false) -> void:
	if Spiel.zone == null:
		return
	var d := Druckwelle.new()
	d.position = ort + Vector3.UP * 0.06
	d._weite = weite
	Spiel.zone.add_child(d)
	d._baue(farbe, staub)


func _baue(farbe: Color, staub: bool) -> void:
	_ring = MeshInstance3D.new()
	var q := PlaneMesh.new()
	q.size = Vector2.ONE * 2.0
	_ring.mesh = q
	_ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_stoff = ShaderMaterial.new()
	_stoff.shader = load("res://shader/druckwelle.gdshader")
	_stoff.set_shader_parameter("farbe", farbe)
	_ring.material_override = _stoff
	_ring.scale = Vector3.ONE * _weite
	add_child(_ring)
	if not staub:
		return
	var p := CPUParticles3D.new()
	p.one_shot = true
	p.explosiveness = 0.95
	p.amount = 46
	p.lifetime = 0.9
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_RING
	p.emission_ring_axis = Vector3.UP
	p.emission_ring_radius = 0.9
	p.emission_ring_inner_radius = 0.5
	p.emission_ring_height = 0.1
	p.direction = Vector3.UP
	p.spread = 75.0
	p.initial_velocity_min = 1.6
	p.initial_velocity_max = 4.2
	p.radial_accel_min = 4.0
	p.radial_accel_max = 9.0
	p.gravity = Vector3(0, -5.0, 0)
	p.damping_min = 2.0
	p.damping_max = 4.0
	p.scale_amount_min = 0.5
	p.scale_amount_max = 1.4
	var kugel := SphereMesh.new()
	kugel.radius = 0.09
	kugel.height = 0.18
	kugel.radial_segments = 8
	kugel.rings = 4
	var m := StandardMaterial3D.new()
	m.albedo_color = Color("#b9a48c", 0.8)
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.vertex_color_use_as_albedo = true
	m.roughness = 1.0
	kugel.material = m
	p.mesh = kugel
	var weg := Gradient.new()
	weg.set_color(0, Color(1, 1, 1, 1))
	weg.set_color(1, Color(1, 1, 1, 0))
	p.color_ramp = weg
	add_child(p)
	p.emitting = true


func _process(delta: float) -> void:
	_uhr += delta
	_stoff.set_shader_parameter("lauf", clampf(_uhr / DAUER, 0.0, 1.0))
	_ring.visible = _uhr < DAUER
	if _uhr > 1.4:
		queue_free()
