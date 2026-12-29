class_name Funkenflug
extends Node3D
## Ein Stoß Funken mit Lichtblitz, etwa wenn ein Stromkabel reißt. Räumt sich selbst weg.

const TON := Color("#ffd27a")

var _licht: OmniLight3D
var _uhr := 0.0
var _kraft := 1.0


## kraft 1 ist ein kleiner Kurzschluss, 3 ein gerissenes Kabel
static func neu(ort: Vector3, kraft := 1.0, richtung := Vector3.DOWN) -> Funkenflug:
	var f := Funkenflug.new()
	f.top_level = true
	# In Zwischenszenen steht das Spiel, die Funken nicht
	f.process_mode = Node.PROCESS_MODE_ALWAYS
	f.position = ort
	f._kraft = kraft
	var p := CPUParticles3D.new()
	p.one_shot = true
	p.explosiveness = 0.82
	p.amount = int(26 * kraft)
	p.lifetime = 1.3
	p.direction = richtung
	p.spread = 62.0
	p.initial_velocity_min = 1.0
	p.initial_velocity_max = 3.2 + kraft * 1.3
	p.gravity = Vector3(0, -8.5, 0)
	p.damping_min = 0.4
	p.damping_max = 1.2
	p.scale_amount_min = 0.5
	p.scale_amount_max = 1.5
	p.particle_flag_align_y = true
	var kurve := Curve.new()
	kurve.add_point(Vector2(0, 1))
	kurve.add_point(Vector2(0.6, 0.7))
	kurve.add_point(Vector2(1, 0))
	p.scale_amount_curve = kurve
	var strich := BoxMesh.new()
	strich.size = Vector3(0.012, 0.09, 0.012)
	var stoff := StandardMaterial3D.new()
	stoff.albedo_color = TON
	stoff.emission_enabled = true
	stoff.emission = TON
	stoff.emission_energy_multiplier = 5.0
	stoff.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	strich.material = stoff
	p.mesh = strich
	p.emitting = true
	f.add_child(p)
	f._licht = OmniLight3D.new()
	f._licht.light_color = Color("#cfe4ff")
	f._licht.omni_range = 3.0 + 1.6 * kraft
	f.add_child(f._licht)
	f._process(0.0)
	return f


func _process(delta: float) -> void:
	_uhr += delta
	# Zwei, drei Zuckungen statt eines gleichmäßigen Abklingens
	_licht.light_energy = 7.0 * _kraft * exp(-_uhr * 7.0) * (1.0 if int(_uhr * 30.0) % 3 != 1 else 0.25)
	if _uhr > 1.8:
		queue_free()
