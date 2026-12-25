class_name Klemmbrett
extends Node3D
## Holgers Klemmbrett. Oben stecken gelbe Schichtzettel: Für jeden Ruf reißt er einen ab, so sieht man, wie viele Leute noch kommen.

const HOLZ := Color("#8a6a40")
const ZETTEL := Color("#ffd23a")

var zettel := 0
var _liste: Array[Node3D] = []


static func neu(zahl: int) -> Klemmbrett:
	var k := Klemmbrett.new()
	k.zettel = zahl
	k.add_child(Bau.klotz(Vector3(0, 0, 0), Vector3(0.24, 0.32, 0.016), HOLZ))
	for s: float in [-1.0, 1.0]:
		k.add_child(Bau.klotz(Vector3(0, 0.015, s * 0.011), Vector3(0.20, 0.27, 0.005), Color("#ece6d6")))
		for i in 5:
			k.add_child(Bau.klotz(Vector3(-0.01 * (i % 2), 0.05 + i * 0.04, s * 0.0145), Vector3(0.15 - 0.03 * (i % 3), 0.009, 0.002), Color("#5a6a8a") if i != 3 else Color("#d0402e")))
	k.add_child(Bau.klotz(Vector3(0, 0.285, 0), Vector3(0.13, 0.04, 0.045), Color("#b8bcc6")))
	for i in zahl:
		var z := Node3D.new()
		z.position = Vector3((i - (zahl - 1) / 2.0) * 0.082, 0.30, 0)
		z.rotation_degrees.z = (i - (zahl - 1) / 2.0) * -9.0
		z.add_child(Bau.klotz(Vector3.ZERO, Vector3(0.072, 0.13, 0.006), ZETTEL))
		z.add_child(Bau.klotz(Vector3(0, 0.055, 0), Vector3(0.016, 0.055, 0.009), Color("#c8281e")))
		z.add_child(Bau.klotz(Vector3(0, 0.03, 0), Vector3(0.016, 0.014, 0.009), Color("#c8281e")))
		k.add_child(z)
		k._liste.append(z)
	return k


## Der nächste Zettel flattert nach so vielen Sekunden davon. false heißt: Es ist keiner mehr da.
func reisse_ab(nach := 0.0) -> bool:
	if zettel <= 0:
		return false
	zettel -= 1
	var z: Node3D = _liste.pop_back()
	if not z.is_inside_tree() or Spiel.zone == null:
		z.queue_free()
		return true
	var warte := z.create_tween()
	warte.tween_interval(maxf(nach, 0.01))
	warte.tween_callback(_fliege.bind(z))
	return true


func _fliege(z: Node3D) -> void:
	if Spiel.zone == null:
		z.queue_free()
		return
	var von := z.global_transform
	z.reparent(Spiel.zone)
	z.global_transform = von
	z.scale = Vector3.ONE * 1.6
	var t := z.create_tween()
	t.tween_property(z, "position", von.origin + Vector3(0.3, 0.7, 0.2), 0.35).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
	for i in 4:
		t.tween_property(z, "position", Vector3(von.origin.x + 0.3 + (0.35 if i % 2 else -0.25), maxf(von.origin.y + 0.7 - (i + 1) * 0.52, 0.02), von.origin.z + 0.2 + i * 0.12), 0.45).set_trans(Tween.TRANS_SINE)
		t.parallel().tween_property(z, "rotation", Vector3(PI / 2.0 if i == 3 else 0.6 * i, i * 1.3, 0.8 if i % 2 else -0.8), 0.45)
	t.tween_interval(6.0)
	t.tween_callback(z.queue_free)
