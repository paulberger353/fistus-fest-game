class_name Menge
extends Node3D
## Dichte Menge aus einfachen, wippenden Figuren ohne Kollision. Sie kann in andere Flächen ausweichen.

const HEMDEN: Array[Color] = [Color("#7a2f6b"), Color("#2f5f8a"), Color("#b0413e"), Color("#3f7d5a"), Color("#c58b2f"), Color("#4a3f8f"), Color("#8f8aa5")]

var flaechen: Array[Rect2] = []
var hoehe := 0.0
## Dorthin schauen alle
var blick := Vector3.ZERO
var _netze: Array[MultiMesh] = []
var _orte: Array[Vector3] = []
var _ziele: Array[Vector3] = []
var _rest := 0.0
var _z := RandomNumberGenerator.new()


static func neu(anzahl: int, flaechen_: Array[Rect2], blick_: Vector3) -> Menge:
	var m := Menge.new()
	m.flaechen = flaechen_
	m.blick = blick_
	m._z.seed = 5
	for i in anzahl:
		m._orte.append(m._platz(i, flaechen_))
	m._ziele = m._orte.duplicate()
	return m


## Gleichmäßig verteilte Plätze: die Flächen teilen sich die Köpfe nach ihrer Größe
func _platz(_i: int, in_: Array[Rect2]) -> Vector3:
	var ganz := 0.0
	for r in in_:
		ganz += r.get_area()
	var wahl := _z.randf() * ganz
	for r in in_:
		wahl -= r.get_area()
		if wahl <= 0.0:
			var bester := Vector3.ZERO
			var weit := -1.0
			for v in 8:
				var p := Vector3(_z.randf_range(r.position.x, r.end.x), 0, _z.randf_range(r.position.y, r.end.y))
				var nah := 99.0
				for o in _orte:
					nah = minf(nah, o.distance_to(p))
				if nah > weit:
					weit = nah
					bester = p
			return bester
	return Vector3.ZERO


func _ready() -> void:
	for art in 2:
		var vorlage: Node = load("res://modelle/menge%d.glb" % (art + 1)).instantiate()
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_colors = true
		mm.use_custom_data = true
		mm.mesh = vorlage.find_children("*", "MeshInstance3D", true, false)[0].mesh
		vorlage.free()
		mm.instance_count = (_orte.size() + 1 - art) / 2
		for i in mm.instance_count:
			var h := HEMDEN[_z.randi() % HEMDEN.size()].srgb_to_linear()
			mm.set_instance_color(i, Color.WHITE)
			mm.set_instance_custom_data(i, Color(h.r, h.g, h.b, _z.randf()))
		var mi := MultiMeshInstance3D.new()
		mi.multimesh = mm
		var s := ShaderMaterial.new()
		s.shader = load("res://shader/menge.gdshader")
		mi.material_override = s
		mi.custom_aabb = AABB(Vector3(-20, -1, -25), Vector3(40, 5, 50))
		mi.add_to_group("menge")
		add_child(mi)
		_netze.append(mm)
	_stelle(1.0)


func _stelle(anteil: float) -> void:
	for i in _orte.size():
		var p := _orte[i].lerp(_ziele[i], anteil)
		var weg := blick - p
		_netze[i % 2].set_instance_transform(i / 2, Transform3D(Basis(Vector3.UP, atan2(weg.x, weg.z) + sin(i * 2.4) * 0.35), p + Vector3.UP * hoehe))


## Alle laufen in andere Flächen
func weiche(neue: Array[Rect2], dauer := 1.5) -> void:
	flaechen = neue
	var alte := _orte
	_orte = []
	var ziele: Array[Vector3] = []
	for i in alte.size():
		var p := _platz(i, neue)
		_orte.append(p)
		ziele.append(p)
	_orte = alte
	_ziele = ziele
	_rest = dauer
	set_meta("dauer", dauer)


func _process(delta: float) -> void:
	if _rest <= 0.0:
		return
	_rest -= delta
	_stelle(clampf(1.0 - _rest / float(get_meta("dauer")), 0.0, 1.0))
	if _rest <= 0.0:
		_orte = _ziele.duplicate()


func enthaelt(ort: Vector3) -> bool:
	for r in flaechen:
		if r.has_point(Vector2(ort.x, ort.z)):
			return true
	return false
