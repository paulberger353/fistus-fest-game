class_name Teilchen
extends Node3D
## Ausgeschlagener Zahn oder Glasscherbe: fliegt im Bogen, prallt auf, bleibt eine Weile liegen.

static var _alle: Array = []

var _tempo := Vector3.ZERO
var _dreh := Vector3.ZERO
var _name := ""
var _spruenge := 0


static func leeren() -> void:
	_alle.clear()


## name_: „zahn" oder „scherbe"
static func wirf(name_: String, ort: Vector3, tempo: Vector3) -> void:
	var t := Teilchen.new()
	t._name = name_
	t._tempo = tempo
	t._dreh = Vector3(randf_range(-14, 14), randf_range(-14, 14), randf_range(-14, 14))
	t.position = ort
	t.add_to_group("teilchen")
	var n := Sache.hole_netz(name_)
	n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	t.add_child(n)
	Spiel.zone.add_child(t)
	_alle = _alle.filter(func(x: Variant) -> bool: return is_instance_valid(x))
	_alle.append(t)
	if _alle.size() > int(Werte.zahl("kampf", "wucht.teile")):
		_alle.pop_front().queue_free()


func _physics_process(delta: float) -> void:
	_tempo.y -= Kaempfer.SCHWERKRAFT * delta
	var weg := _tempo * delta
	var stoss := get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(global_position, global_position + weg, Kaempfer.EBENE_WELT))
	rotation += _dreh * delta
	if stoss.is_empty():
		global_position += weg
		if global_position.y < -10.0:
			queue_free()
		return
	global_position = stoss.position + stoss.normal * 0.012
	if _spruenge == 0:
		Ton.spiele("zahn_faellt" if _name == "zahn" else "flasche_faellt", global_position)
	_spruenge += 1
	_tempo = _tempo.bounce(stoss.normal) * 0.38
	_dreh *= 0.5
	if _spruenge > 3 and stoss.normal.y > 0.6:
		set_physics_process(false)
		create_tween().tween_callback(queue_free).set_delay(Werte.zahl("kampf", "wucht.flecken_bleiben"))
