class_name Schallkegel
extends Node3D
## Sichtbarer Schall aus dem Megafon: Bögen, die nach vorn wachsen und verblassen.

const DAUER := 0.6
const BOEGEN := 4
## So viel vom Radius nimmt der klare Teil hinter dem hellen Rand ein
const SCHWEIF := 0.16

var _weite := 5.0
var _halb := 0.5
var _alter := 0.0
var _boegen: Array[MeshInstance3D] = []


static func neu(ort: Vector3, weite: float, winkel: float) -> Schallkegel:
	var s := Schallkegel.new()
	s.position = ort
	s._weite = weite
	s._halb = deg_to_rad(winkel / 2.0)
	return s


func _ready() -> void:
	var stoff := StandardMaterial3D.new()
	stoff.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	stoff.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	stoff.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	stoff.cull_mode = BaseMaterial3D.CULL_DISABLED
	stoff.vertex_color_use_as_albedo = true
	for i in BOEGEN:
		var m := MeshInstance3D.new()
		m.mesh = _bogen()
		m.material_override = stoff.duplicate()
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(m)
		_boegen.append(m)
	_process(0.0)


## Dünne, durchsichtige Schale mit Radius 1 vor −z: vorn ein schmaler heller Rand, dahinter fast klar.
## An den Seiten läuft sie aus, dadurch wirkt sie wie Luft und nicht wie Pappe.
func _bogen() -> ArrayMesh:
	var s := SurfaceTool.new()
	s.begin(Mesh.PRIMITIVE_TRIANGLES)
	var ringe := [[1.0 - SCHWEIF, 0.0], [0.985, 0.13], [0.995, 0.75], [1.005, 0.0]]
	for r in ringe.size() - 1:
		for i in 14:
			var ecken := []
			for e: Array in [[i, r], [i + 1, r], [i + 1, r + 1], [i, r + 1]]:
				var w := lerpf(-_halb, _halb, e[0] / 14.0)
				var am_rand := 1.0 - pow(absf(e[0] / 7.0 - 1.0), 3.0)
				var radius: float = ringe[e[1]][0]
				ecken.append([Vector3(sin(w), 0.12 * (1.0 - radius) / SCHWEIF, -cos(w)) * radius, Color(1.0, 0.93, 0.76, ringe[e[1]][1] * am_rand)])
			for n: int in [0, 1, 2, 0, 2, 3]:
				s.set_color(ecken[n][1])
				s.add_vertex(ecken[n][0])
	return s.commit()


## Die Bögen starten nacheinander, werden beim Fliegen größer und höher und verblassen dabei.
func _process(delta: float) -> void:
	_alter += delta
	if _alter > DAUER:
		queue_free()
		return
	for i in BOEGEN:
		var t := clampf(_alter / DAUER * 1.5 - i * 0.16, 0.0, 1.0)
		_boegen[i].scale = Vector3.ONE * maxf(_weite * t, 0.01)
		_boegen[i].rotation.x = lerpf(-0.06, 0.06, i / float(BOEGEN - 1))
		_boegen[i].visible = t > 0.0 and t < 1.0
		_boegen[i].material_override.albedo_color.a = 0.8 * pow(1.0 - t, 1.3)
