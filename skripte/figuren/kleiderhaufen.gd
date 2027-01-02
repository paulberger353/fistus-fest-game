class_name Kleiderhaufen
extends Node3D
## Ein ausgezogenes Kleidungsstück: fliegt im Bogen und bleibt als zerknautschter Haufen liegen, Schuhe fallen auf die Seite.

## Mehr liegen nie herum, die ältesten verschwinden zuerst
const HOECHSTENS := 28
const GROSS := 0.62

static var _alle: Array[Node3D] = []

var liegt := false
var _tempo := Vector3.ZERO
var _boden := 0.0
var _dreht := Vector3.ZERO
var _netz: MeshInstance3D
var _knautsch := []
var _auftrag := -1
var _schuh := false


## Übernimmt das Netz so, wie es gerade am Körper sitzt.
static func wirf(stueck: MeshInstance3D, ziel: Vector3, hoch: float, schuh: bool) -> Kleiderhaufen:
	var h := Kleiderhaufen.new()
	h._schuh = schuh
	var netz := _erstarre(stueck)
	var lage := stueck.global_transform
	var mitte := lage * netz.get_aabb().get_center()
	h.position = mitte
	var m := MeshInstance3D.new()
	m.mesh = netz
	m.transform = Transform3D(lage.basis, lage.origin - mitte)
	for i in netz.get_surface_count():
		netz.surface_set_material(i, stueck.mesh.surface_get_material(i))
	Materialien.anwenden(m)
	for n: String in ["toenung", "hemd"]:
		var wert: Variant = stueck.get_instance_shader_parameter(n)
		if wert != null:
			m.set_instance_shader_parameter(n, wert)
	h.add_child(m)
	h._netz = m
	stueck.queue_free()
	h._boden = ziel.y
	var dauer := sqrt(8.0 * hoch / Kaempfer.SCHWERKRAFT)
	h._tempo = (ziel - mitte) / dauer
	h._tempo.y = (ziel.y + 0.05 - mitte.y) / dauer + Kaempfer.SCHWERKRAFT * dauer / 2.0
	h._dreht = Vector3(9.0, 4.0, 6.0) if schuh else Vector3(0.6, 2.0, 0.4)
	if not schuh:
		for i in netz.get_surface_count():
			h._knautsch.append(netz.surface_get_arrays(i))
		h._auftrag = WorkerThreadPool.add_task(h._zerknautsche.bind(m.transform))
	return h


## Das Netz in der Haltung von jetzt. Ohne Bildschirm kennt der Zeichner keine Skelette, dort wird selbst gerechnet.
static func _erstarre(stueck: MeshInstance3D) -> ArrayMesh:
	if DisplayServer.get_name() != "headless":
		return stueck.bake_mesh_from_current_skeleton_pose()
	var sk := stueck.get_parent() as Skeleton3D
	var bild := range(stueck.skin.get_bind_count()).map(func(i: int) -> Transform3D: return sk.get_bone_global_pose(sk.find_bone(stueck.skin.get_bind_name(i))) * stueck.skin.get_bind_pose(i))
	var aus := ArrayMesh.new()
	for s in stueck.mesh.get_surface_count():
		var f := stueck.mesh.surface_get_arrays(s)
		var ecken: PackedVector3Array = f[Mesh.ARRAY_VERTEX]
		var kn: PackedInt32Array = f[Mesh.ARRAY_BONES]
		var gw: PackedFloat32Array = f[Mesh.ARRAY_WEIGHTS]
		var je := kn.size() / ecken.size()
		for i in ecken.size():
			var p := Vector3.ZERO
			for k in range(i * je, i * je + je):
				p += (bild[kn[k]] * ecken[i]) * gw[k]
			ecken[i] = p
		f[Mesh.ARRAY_VERTEX] = ecken
		f[Mesh.ARRAY_BONES] = null
		f[Mesh.ARRAY_WEIGHTS] = null
		aus.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, f)
	return aus


func _enter_tree() -> void:
	_alle = _alle.filter(func(k: Variant) -> bool: return is_instance_valid(k))
	_alle.append(self)
	if _alle.size() > HOECHSTENS:
		_alle.pop_front().queue_free()


func _exit_tree() -> void:
	_warte()


func _warte() -> void:
	if _auftrag >= 0:
		WorkerThreadPool.wait_for_task_completion(_auftrag)
		_auftrag = -1


func _physics_process(delta: float) -> void:
	_tempo.y -= Kaempfer.SCHWERKRAFT * delta
	var weg := _tempo * delta
	var stoss := get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(global_position, global_position + weg, Kaempfer.EBENE_WELT))
	if stoss.is_empty():
		global_position += weg
		rotation += _dreht * delta
		if global_position.y < _boden:
			_lande(_boden)
	elif stoss.normal.y > 0.6:
		global_position = stoss.position
		_lande(stoss.position.y)
	else:
		_tempo = Vector3(0, minf(_tempo.y, 0.0), 0)


func _lande(hoehe: float) -> void:
	liegt = true
	set_physics_process(false)
	global_position.y = hoehe + 0.004
	rotation = Vector3(0, rotation.y, 0)
	if _schuh:
		# Auf die Seite gekippt, tiefster Punkt am Boden
		_netz.rotation = Vector3(0.0, _netz.rotation.y, _netz.rotation.z)
		var k := _netz.transform * _netz.mesh.get_aabb()
		_netz.position.y -= k.position.y
		Ton.spiele("koerper_faellt", global_position, "koerper")
		return
	_warte()
	var neu := ArrayMesh.new()
	for i in _knautsch.size():
		neu.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, _knautsch[i])
		neu.surface_set_material(i, _netz.mesh.surface_get_material(i))
	_knautsch.clear()
	_netz.mesh = neu
	_netz.transform = Transform3D.IDENTITY
	Materialien.anwenden(_netz)


## Drückt das Stück flach und schiebt es in Falten zusammen. Die Falten hängen nur am Ort, darum reißt nichts auf.
func _zerknautsche(lage: Transform3D) -> void:
	var tief := 1e9
	for f: Array in _knautsch:
		var ecken: PackedVector3Array = f[Mesh.ARRAY_VERTEX]
		for i in ecken.size():
			ecken[i] = lage * ecken[i]
			tief = minf(tief, ecken[i].y)
		f[Mesh.ARRAY_VERTEX] = ecken
	for f: Array in _knautsch:
		var ecken: PackedVector3Array = f[Mesh.ARRAY_VERTEX]
		var normalen: PackedVector3Array = f[Mesh.ARRAY_NORMAL]
		var plan := lage.basis.orthonormalized()
		for i in ecken.size():
			var p := ecken[i]
			var h := p.y - tief
			var falte := sin(p.x * 23.0 + p.z * 9.0) * cos(p.z * 19.0 - p.x * 6.0)
			ecken[i] = Vector3((p.x + 0.045 * sin(p.z * 17.0)) * GROSS, h * 0.26 + 0.034 * (1.0 + falte) * smoothstep(0.62, 0.0, Vector2(p.x, p.z).length()) + 0.004, (p.z + 0.045 * sin(p.x * 15.0)) * GROSS)
			var n := plan * normalen[i]
			normalen[i] = (Vector3(n.x * 0.45, n.y, n.z * 0.45) + Vector3(-0.35 * cos(p.x * 23.0 + p.z * 9.0), 0.0, 0.3 * sin(p.z * 19.0))).normalized()
		f[Mesh.ARRAY_VERTEX] = ecken
		f[Mesh.ARRAY_NORMAL] = normalen
