class_name Baumelt
extends Node3D
## Loses Stück vom Clubschild. Es hängt am Kabel, pendelt leicht und lässt sich mit einer Flasche abwerfen.
## Dann scheppert es aufs Vordach, rutscht vor und fällt auf den Teppich.

const KENNUNG := "schild_lose"
## Weg nach dem Treffer, in Metern von der Aufhängung aus: Vordach, Dachkante, Boden
const VORDACH := Vector3(0.0, -1.75, 0.75)
const KANTE := Vector3(-0.2, -2.15, 2.1)

var gefallen := false
var _zeit := 0.0
var _neigung := 0.0
var _kabel: MeshInstance3D
var _teil: Node3D


## teil hängt mit seiner Mitte um laenge unter der Aufhängung
static func neu(teil: Node3D, kabel: MeshInstance3D, laenge: float, groesse: Vector3) -> Baumelt:
	var b := Baumelt.new()
	b._teil = teil
	b._kabel = kabel
	b.add_child(teil)
	b.add_child(kabel)
	var k := Bau.koerper(groesse)
	# Bau.koerper misst ab der Unterkante
	k.position = Vector3(0, -laenge - groesse.y + 0.1, 0.05)
	b.add_child(k)
	return b


func _ready() -> void:
	if Spiel.zone and Spiel.zone.hat_kennung_zerstoert(KENNUNG):
		gefallen = true
		_raeume_auf()
		rotation = Vector3.ZERO
		_teil.position = _boden()
		_teil.rotation = Vector3(-1.45, 0, 0.5)


func _process(delta: float) -> void:
	if gefallen:
		return
	_zeit += delta
	rotation.z = _neigung + 0.045 * sin(_zeit * 1.7) + 0.02 * sin(_zeit * 0.63)
	rotation.x = 0.02 * sin(_zeit * 1.1)


## Fistus' Flasche landet hier, siehe Geschoss
func nimm_treffer(t: Treffer) -> bool:
	if gefallen or t.taeter != Spiel.fistus:
		return false
	gefallen = true
	Ereignisse.zerstoert.emit(KENNUNG, global_position)
	Ereignisse.schandtat.emit("ei_schild", global_position, null)
	Ton.spiele("neonbuchstabe_faellt", global_position)
	_raeume_auf()
	var w := create_tween()
	w.tween_property(_teil, "position", VORDACH, 0.35).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
	w.parallel().tween_property(_teil, "rotation", Vector3(-0.9, 0.3, 0.7), 0.35)
	w.tween_callback(func() -> void: Ton.spiele("metall_kippt", _teil.global_position))
	w.tween_property(_teil, "position", KANTE, 0.55).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
	w.tween_property(_teil, "position", _boden(), 0.75).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
	w.parallel().tween_property(_teil, "rotation", Vector3(-1.45 - TAU, 0, 0.5), 0.75)
	w.tween_callback(func() -> void: Ton.spiele("neonbuchstabe_faellt", _teil.global_position))
	return true


func _boden() -> Vector3:
	return Vector3(-0.35, 0.12 - global_position.y, 2.9)


func _raeume_auf() -> void:
	_kabel.queue_free()
	for k in get_children():
		if k is StaticBody3D:
			k.queue_free()
