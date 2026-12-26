class_name Klebearm
extends SkeletonModifier3D
## Führt Hände an feste Punkte in der Welt: Oberarm und Unterarm knicken so, dass die Hand dort ankommt.
## Greta klebt damit an der Theke, egal was ihr Körper gerade tut.

## "Left" und "Right" -> Punkt in der Welt. Fehlt die Seite, bewegt sich der Arm wie sonst.
var ziele := {}
## 0 bis 1 je Seite, wie stark der Punkt zieht
var kraft := {}
## Wohin die Finger zeigen, in der Welt
var finger := {}
## Wo die Hände nach dem Führen wirklich sind, in der Welt. Außerhalb dieses Schritts kennt das Skelett nur die Bewegung.
var hand := {}


func _process_modification_with_delta(_delta: float) -> void:
	var s := get_skeleton()
	for seite: String in ziele:
		var staerke: float = kraft.get(seite, 1.0)
		if staerke > 0.0:
			_fuehre(s, seite, s.global_transform.affine_inverse() * (ziele[seite] as Vector3), staerke)
		hand[seite] = s.global_transform * s.get_bone_global_pose(s.find_bone(seite + "Hand")).origin


func _fuehre(s: Skeleton3D, seite: String, nach: Vector3, staerke: float) -> void:
	var o := s.find_bone(seite + "UpperArm")
	var u := s.find_bone(seite + "LowerArm")
	var h := s.find_bone(seite + "Hand")
	var schulter := s.get_bone_global_pose(o).origin
	var oben := schulter.distance_to(s.get_bone_global_pose(u).origin)
	var unten := s.get_bone_global_pose(u).origin.distance_to(s.get_bone_global_pose(h).origin)
	nach = s.get_bone_global_pose(h).origin.lerp(nach, staerke)
	var weg := nach - schulter
	var weit := clampf(weg.length(), absf(oben - unten) + 0.01, oben + unten - 0.005)
	var hin := weg.normalized()
	# Der Ellbogen zeigt nach unten und außen
	var ab := Vector3.DOWN + Vector3(signf(schulter.x), 0, 0) * 0.5
	ab = (ab - hin * ab.dot(hin)).normalized()
	var laengs := (oben * oben - unten * unten + weit * weit) / (2.0 * weit)
	var ellbogen := schulter + hin * laengs + ab * sqrt(maxf(oben * oben - laengs * laengs, 0.0))
	_richte(s, o, ellbogen)
	_richte(s, u, schulter + hin * weit)
	if finger.has(seite):
		var lage := s.get_bone_global_pose(h)
		_richte(s, h, lage.origin + s.global_basis.inverse() * (finger[seite] as Vector3))


static func _richte(s: Skeleton3D, i: int, nach: Vector3) -> void:
	var lage := s.get_bone_global_pose(i)
	var hin := (nach - lage.origin).normalized()
	if hin.is_finite() and hin.length() > 0.5:
		lage.basis = Basis(Quaternion(lage.basis.y.normalized(), hin)) * lage.basis
		s.set_bone_global_pose(i, lage)
