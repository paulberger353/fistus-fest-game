class_name Nebelmaschine
extends Zerstoerbar
## Ein Tritt, und sie nebelt die Bühne zu: Man sieht nur noch Umrisse, und Udo weiß nicht mehr, wo Fistus steht.

const TON := Color("#8f7f9c")
const BLASEN := 16

## So lange ist der Nebel noch dicht
var rest := 0.0

var _staerke := 0.0
var _umwelt: Environment
var _blasen: MultiMesh
var _uhr := 0.0


static func neu_maschine(umwelt: Environment) -> Nebelmaschine:
	var n := Nebelmaschine.new()
	n.kennung = "nebelmaschine"
	n.groesse = Vector3(0.6, 0.42, 0.44)
	n.klang = "metall_kippt"
	n._umwelt = umwelt
	n.mit(Einrichtung.hole("nebelmaschine", 3, _aussehen))
	return n


static func _aussehen(k: Kulisse) -> void:
	var blech := Color("#42464f")
	var duese := Color("#9aa1ab")
	k.quader(Vector3(0, 0.05, 0), Vector3(0.52, 0.27, 0.34), blech, 0.03)
	k.quader(Vector3(0, 0.32, -0.02), Vector3(0.44, 0.03, 0.24), blech.lightened(0.12), 0.01)
	# Tragbügel, Füße und der Tank mit dem Rest, den keiner benennen will
	for x: float in [-0.2, 0.2]:
		k.rohr(Vector3(x, 0.33, 0), Vector3(x * 0.8, 0.43, 0), 0.014, duese, 6)
		for z: float in [-0.12, 0.12]:
			k.walze(Vector3(x, 0, z), 0.03, 0.055, Color("#1a1a20"), 6)
	k.rohr(Vector3(-0.16, 0.43, 0), Vector3(0.16, 0.43, 0), 0.02, Color("#1a1a20"), 6)
	k.quader(Vector3(0.12, 0.08, 0.175), Vector3(0.2, 0.16, 0.03), Color("#6fae5a"), 0.01)
	k.rohr(Vector3(-0.13, 0.2, 0.16), Vector3(-0.13, 0.2, 0.29), 0.055, duese, 8)
	k.stoff = "hell"
	k.quader(Vector3(-0.22, 0.09, 0.172), Vector3(0.03, 0.03, 0.02), Color("#ff4a3a"))
	k.stoff = "matt"


func _ready() -> void:
	super()
	var k := SphereMesh.new()
	k.radius = 0.5
	k.height = 1.0
	k.radial_segments = 12
	k.rings = 6
	var s := ShaderMaterial.new()
	s.shader = load("res://shader/schwaden.gdshader")
	s.set_shader_parameter("ton", Color(TON.lightened(0.3), 0.34))
	k.material = s
	_blasen = MultiMesh.new()
	_blasen.transform_format = MultiMesh.TRANSFORM_3D
	_blasen.mesh = k
	_blasen.instance_count = BLASEN
	var m := MultiMeshInstance3D.new()
	m.name = "Schwaden"
	m.multimesh = _blasen
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	m.visible = false
	add_child(m)


## Dicht genug, dass man einander nicht mehr sieht
func dicht() -> bool:
	return rest > 0.0


func zerstoere(durch_fistus: bool) -> void:
	if kaputt:
		return
	super(durch_fistus)
	if Spiel.zone.nebel_erlaubt():
		neble(Werte.zahl("bosse", "buehne.nebel"))


func neble(dauer: float) -> void:
	rest = dauer
	Ton.spiele("nebelmaschine", global_position, "einrichtung")


## Der Kampf ist vorbei oder der Trip fängt an
func lichte() -> void:
	rest = 0.0


func _physics_process(delta: float) -> void:
	rest = maxf(rest - delta, 0.0)


func _process(delta: float) -> void:
	var soll := 1.0 if dicht() else 0.0
	if _staerke == soll and soll == 0.0:
		return
	_staerke = move_toward(_staerke, soll, delta / (0.9 if soll > 0.0 else 1.6))
	_uhr += delta
	# Nebel nach Entfernung wirkt auf jeder Grafikstufe
	_umwelt.fog_enabled = _staerke > 0.0
	_umwelt.fog_mode = Environment.FOG_MODE_DEPTH
	_umwelt.fog_light_color = TON
	_umwelt.fog_depth_begin = lerpf(6.0, 0.8, _staerke)
	_umwelt.fog_depth_end = lerpf(40.0, 6.5, _staerke)
	_umwelt.fog_density = 0.95 * _staerke
	var schwaden: Node3D = get_node("Schwaden")
	schwaden.visible = _staerke > 0.0
	for i in BLASEN:
		var t := fmod(_uhr * 0.14 + float(i) / BLASEN, 1.0)
		var w := i * 2.4 + _uhr * 0.1
		var g := (0.5 + t * 2.4) * sin(t * PI) * _staerke
		_blasen.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3(g, g * 0.5, g) + Vector3.ONE * 0.001), Vector3(cos(w) * t * 4.5, 0.15 + t * 0.5, sin(w) * t * 2.6)))
