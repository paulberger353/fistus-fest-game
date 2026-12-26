class_name Hosenflug
extends Node3D
## Die weggeworfene Hose oder ein altes Kleidungsstück: fliegt erst durchs Bild, liegt dann eine Weile herum.

var _tempo := Vector3.ZERO
var _rest := 0.0


static func neu(von: Vector3, f: Fistus, farbe: Color) -> Hosenflug:
	var h := _werfe(von, f)
	var n := Sache.hole_netz("hose")
	n.set_instance_shader_parameter("toenung", farbe)
	n.position.y = 0.01
	h.add_child(n)
	return h


## Ein Kleidungsstück, das Fistus gegen ein neues tauscht
static func teil(name_: String, f: Fistus) -> Hosenflug:
	var h := _werfe(f.global_position, f)
	h._tempo.x *= -0.6
	var n := Sache.hole_netz(name_) as MeshInstance3D
	# Gebaut ist es dort, wo es an der Figur sitzt
	var kasten := n.get_aabb()
	n.position = Vector3(0, 0.01, 0) - Vector3(kasten.get_center().x, kasten.position.y, kasten.get_center().z)
	h.add_child(n)
	return h


static func _werfe(von: Vector3, f: Fistus) -> Hosenflug:
	var h := Hosenflug.new()
	h.position = f.augen() + f.vorn() * 0.95 + Vector3.DOWN * 0.45 if f else von + Vector3.UP * 0.5
	h._tempo = (f.vorn() * 1.6 + f.global_basis.x * 2.4 if f else Vector3.BACK) + Vector3.UP * 3.4
	h._rest = Werte.zahl("welt", "ausziehen.hose_bleibt")
	return h


func _physics_process(delta: float) -> void:
	_rest -= delta
	if _rest <= 0.0:
		queue_free()
	if _tempo == Vector3.ZERO:
		return
	_tempo.y -= Kaempfer.SCHWERKRAFT * delta
	var weg := _tempo * delta
	var stoss := get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(global_position, global_position + weg, Kaempfer.EBENE_WELT))
	if stoss.is_empty():
		global_position += weg
		rotation += Vector3(4.0, 3.0, 2.0) * delta
	elif stoss.normal.y > 0.6:
		global_position = stoss.position + Vector3.UP * 0.01
		rotation = Vector3(0, rotation.y, 0)
		_tempo = Vector3.ZERO
	else:
		_tempo = Vector3(0, minf(_tempo.y, 0.0), 0)
