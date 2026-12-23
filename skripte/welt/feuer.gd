class_name Feuer
extends Node3D
## Flammen aus eckigen Zacken, dunkler Rauch und flackerndes Licht. Nur zum Ansehen, die Regeln stehen in Brennbar.

const ZACKEN := 11
const RAUCH := 7
const UNTEN := Color("#fdce64")
const MITTE := Color("#fba94f")
const OBEN := Color("#f38042")

static var _zacke: ArrayMesh
static var _wolke: ArrayMesh

## Halbe Breite und Tiefe der Glut
var halb := Vector2(0.3, 0.3)
var hoch := 1.0
## Oberkante der Sache: Dort lodern zwei Drittel der Zacken, der Rest leckt außen hoch. 0 heißt: alles am Boden.
var oben := 0.0

var _flammen: MultiMesh
var _rauch: MultiMesh
var _licht: OmniLight3D
var _uhr := 0.0
var _plaetze := []
var _staerke := 0.0
var _aus := false


static func leeren() -> void:
	_zacke = null
	_wolke = null


## Spitze Pyramide mit einem Knick, unten hell und oben rot
static func _baue_zacke() -> ArrayMesh:
	if _zacke:
		return _zacke
	var ecken := PackedVector3Array()
	var farben := PackedColorArray()
	var ringe := [[0.0, 0.5, UNTEN], [0.38, 0.62, MITTE], [1.0, 0.0, OBEN]]
	for i in 2:
		for e in 5:
			var p := []
			for q: Vector2i in [Vector2i(i, e), Vector2i(i, e + 1), Vector2i(i + 1, e), Vector2i(i + 1, e + 1)]:
				var r: Array = ringe[q.x]
				var w := TAU * q.y / 5.0
				p.append([Vector3(cos(w) * r[1], r[0], sin(w) * r[1]), (r[2] as Color).srgb_to_linear()])
			for n: int in [0, 2, 1, 1, 2, 3]:
				ecken.append(p[n][0])
				farben.append(p[n][1])
	_zacke = ArrayMesh.new()
	var a := []
	a.resize(Mesh.ARRAY_MAX)
	a[Mesh.ARRAY_VERTEX] = ecken
	a[Mesh.ARRAY_COLOR] = farben
	_zacke.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)
	_zacke.surface_set_material(0, Materialien.hole("Leuchten"))
	return _zacke


static func _baue_wolke() -> ArrayMesh:
	if _wolke:
		return _wolke
	var k := SphereMesh.new()
	k.radius = 0.5
	k.height = 1.0
	k.radial_segments = 5
	k.rings = 2
	_wolke = ArrayMesh.new()
	_wolke.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, k.get_mesh_arrays())
	var s := StandardMaterial3D.new()
	s.albedo_color = Color("#24082e", 0.42)
	s.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	s.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_wolke.surface_set_material(0, s)
	return _wolke


func _ready() -> void:
	add_to_group("feuer")
	_flammen = _reihe(_baue_zacke(), ZACKEN)
	_rauch = _reihe(_baue_wolke(), RAUCH)
	for i in ZACKEN:
		var w := i * 2.4
		var r := sqrt((i + 0.5) / ZACKEN)
		var y := oben
		if oben <= 0.0 or i % 3 == 2:
			y = 0.0
			r = r if oben <= 0.0 else 1.12
		_plaetze.append([Vector3(cos(w) * r * halb.x, y, sin(w) * r * halb.y), randf() * 10.0, 1.15 - r * 0.6, randf_range(4.0, 7.5)])
	_licht = OmniLight3D.new()
	_licht.light_color = Color("#ff9a3c")
	_licht.omni_range = 6.0
	_licht.shadow_enabled = false
	_licht.position.y = oben + hoch * 0.8
	add_child(_licht)
	Ton.schleife("feuer_lodert", self)
	_process(0.0)


func _reihe(netz: Mesh, anzahl: int) -> MultiMesh:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = netz
	mm.instance_count = anzahl
	var m := MultiMeshInstance3D.new()
	m.multimesh = mm
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(m)
	return mm


func _process(delta: float) -> void:
	_uhr += delta
	_staerke = move_toward(_staerke, 0.0 if _aus else 1.0, delta * (2.5 if _aus else 1.6))
	if _aus and _staerke <= 0.0:
		queue_free()
		return
	var s := maxf(_staerke, 0.02)
	var breit := clampf(minf(halb.x, halb.y) * 1.1, 0.17, 0.4)
	for i in ZACKEN:
		var p: Array = _plaetze[i]
		# Wachsen und schrumpfen, jede Zacke in ihrem Takt
		var puls: float = 0.62 + 0.38 * sin(_uhr * p[3] + p[1]) + 0.12 * sin(_uhr * 17.0 + p[1] * 3.0)
		var h: float = maxf(hoch * p[2] * puls, 0.12) * s
		var b: float = breit * (0.75 + 0.35 * p[2]) * s
		var neig := Basis(Vector3.BACK, sin(_uhr * 3.1 + p[1]) * 0.16) * Basis(Vector3.UP, p[1] + _uhr * 0.7)
		_flammen.set_instance_transform(i, Transform3D(neig * Basis.from_scale(Vector3(b, h, b)), p[0] + Vector3.UP * 0.01))
	for i in RAUCH:
		var t := fmod(_uhr * 0.33 + float(i) / RAUCH, 1.0)
		var g := (0.18 + t * 0.62) * s * (1.0 - smoothstep(0.75, 1.0, t))
		var ort := Vector3(sin(i * 2.1 + t * 3.0) * (halb.x * 0.5 + t * 0.3), oben + hoch * 0.8 + t * 2.4, cos(i * 1.7 + t * 2.0) * (halb.y * 0.5 + t * 0.3))
		_rauch.set_instance_transform(i, Transform3D(Basis(Vector3(0.3, 1, 0.2).normalized(), i + t * 2.0).scaled(Vector3.ONE * maxf(g, 0.001)), ort))
	_licht.light_energy = (3.2 + sin(_uhr * 11.0) * 0.5 + sin(_uhr * 27.0) * 0.4) * s


func geh_aus() -> void:
	_aus = true
	for k: Node in get_children():
		if k is AudioStreamPlayer3D:
			k.stop()
