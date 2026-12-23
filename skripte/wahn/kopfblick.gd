class_name Kopfblick
extends SkeletonModifier3D
## Dreht den Kopf einer Figur zu einem Punkt, egal welche Bewegung sie gerade macht.

var ziel := Vector3.ZERO
var knochen := "Head"
## 0 lässt den Kopf in Ruhe, 1 dreht ganz hin
var staerke := 0.0
var grenze := 85.0


static func an(figur: Figur, grenze_ := 85.0, knochen_ := "Head") -> Kopfblick:
	var k := Kopfblick.new()
	k.grenze = grenze_
	k.knochen = knochen_
	figur.skelett.add_child(k)
	return k


func _process_modification_with_delta(_delta: float) -> void:
	var s := get_skeleton()
	var i := s.find_bone(knochen)
	if staerke <= 0.001 or i < 0:
		return
	var lage := s.get_bone_global_pose(i)
	var weg := s.global_transform.affine_inverse() * ziel - lage.origin
	# Die Modelle schauen in ihrem Skelett nach +z
	var vorn := lage.basis * s.get_bone_global_rest(i).basis.inverse() * Vector3.BACK
	var dreh := clampf(wrapf(atan2(weg.x, weg.z) - atan2(vorn.x, vorn.z), -PI, PI), -deg_to_rad(grenze), deg_to_rad(grenze))
	lage.basis = Basis(Vector3.UP, dreh * staerke) * lage.basis
	s.set_bone_global_pose(i, lage)
