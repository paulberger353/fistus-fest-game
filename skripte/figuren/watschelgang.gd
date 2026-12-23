class_name Watschelgang
extends SkeletonModifier3D
## Übertriebener Gang: Knie bis zur Brust, Fuß schnippt nach vorn, Hüfte schwingt, Ellbogen flattern.
## Der Takt hängt am zurückgelegten Weg, im Stand klingt alles aus.

const SCHRITT := 0.62

var wer: Kaempfer
var _phase := 0.0
var _kraft := 0.0
var _ort := Vector3.INF


static func neu(wer_: Kaempfer) -> Watschelgang:
	var w := Watschelgang.new()
	w.wer = wer_
	return w


func _process_modification_with_delta(delta: float) -> void:
	var ort := wer.global_position
	var weg := Vector2(ort.x - _ort.x, ort.z - _ort.z).length() if _ort.is_finite() else 0.0
	_ort = ort
	var geht := Vector2(wer.velocity.x, wer.velocity.z).length() > 0.2 and not wer.liegt and not wer.fliegt
	_kraft = move_toward(_kraft, 1.0 if geht else 0.0, delta * 3.0)
	if _kraft <= 0.0:
		return
	_phase += minf(weg, 0.3) / SCHRITT * PI
	var sk := get_skeleton()
	var s := sin(_phase)
	var huefte := sk.find_bone("Hips")
	var h := sk.get_bone_global_pose(huefte)
	h.origin.y += 0.07 * absf(s) * _kraft
	h.origin.x += 0.05 * s * _kraft
	h.basis = Basis(Vector3.UP, 0.35 * s * _kraft) * Basis(Vector3.BACK, 0.16 * s * _kraft) * h.basis
	sk.set_bone_global_pose(huefte, h)
	_drehe(sk, "Spine", Basis(Vector3.RIGHT, -0.24 * _kraft) * Basis(Vector3.BACK, -0.3 * s * _kraft))
	_drehe(sk, "Head", Basis(Vector3.RIGHT, (0.3 + 0.18 * cos(_phase * 2.0)) * _kraft) * Basis(Vector3.BACK, 0.28 * s * _kraft))
	for seite: Array in [["Left", 1.0], ["Right", -1.0]]:
		var hoch := maxf(0.0, s * seite[1])
		# Erst das Knie hoch, dann schnippt der Unterschenkel nach vorn
		var kick := maxf(0.0, cos(_phase + (0.0 if seite[1] > 0.0 else PI)) * -1.0) * hoch * 2.0
		_drehe(sk, seite[0] + "UpperLeg", Basis(Vector3.RIGHT, -1.45 * hoch * _kraft), true)
		_drehe(sk, seite[0] + "LowerLeg", Basis(Vector3.RIGHT, (1.7 * hoch * (1.0 - clampf(kick, 0.0, 1.0)) - 1.45 * hoch) * _kraft), true)
		_drehe(sk, seite[0] + "UpperArm", Basis(Vector3.BACK, seite[1] * (0.75 + 0.35 * sin(_phase * 2.0)) * _kraft))


## Dreht einen Knochen im Raum des Skeletts, fest: von der Ruhelage statt von der laufenden Bewegung aus
func _drehe(sk: Skeleton3D, name_: String, dreh: Basis, fest := false) -> void:
	var b := sk.find_bone(name_)
	var g := sk.get_bone_global_pose(b)
	var grund := g.basis
	if fest:
		grund = Basis(g.basis.get_rotation_quaternion().slerp(sk.get_bone_global_rest(b).basis.get_rotation_quaternion(), _kraft))
	sk.set_bone_global_pose(b, Transform3D(dreh * grund, g.origin))
