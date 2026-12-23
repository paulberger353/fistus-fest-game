extends RefCounted
## Jede Handlung von Fistus muss in der Ich-Sicht zu sehen sein, der Körper beim Blick nach unten auch.

const KNOCHEN := ["Hips", "LeftHand", "RightHand", "LeftLowerLeg", "LeftFoot", "RightFoot"]

var lauf: SceneTree
var _orte := {}


## Bildort von -1 bis 1, hinter der Kamera weit draußen
func _im_bild(ort: Vector3) -> Vector2:
	var k := Spiel.fistus.kamera
	var p := k.global_transform.affine_inverse() * ort
	if p.z > -k.near:
		return Vector2(9, 9)
	var h := tan(deg_to_rad(k.fov) / 2.0) * -p.z
	return Vector2(p.x / (h * 16.0 / 9.0), p.y / h)


## Die endgültige Haltung gibt es nur, solange das Skelett sie meldet, danach steht wieder die Bewegung ohne Zusätze da.
func _lies_haltung() -> void:
	_orte.clear()
	var s := Spiel.fistus.figur.skelett
	s.skeleton_updated.connect(func() -> void:
		for k: String in KNOCHEN:
			_orte[k] = (s.global_transform * s.get_bone_global_pose(s.find_bone(k))).origin)


func _knochen(name_: String) -> Vector3:
	return _orte[name_]


func _drin(p: Vector2) -> bool:
	return absf(p.x) < 1.0 and absf(p.y) < 1.0


func test_schlag_und_tritt() -> void:
	var a := await Arena.neu(lauf)
	var f := Spiel.fistus
	_lies_haltung()
	for p: Array in [["leicht", "Hand", 0.35], ["schwer", "Hand", 0.4], ["tritt", "Foot", 0.75], ["kopfnuss", "Hand", 0.9], ["messer", "Hand", 0.4]]:
		if p[0] == "messer":
			Spiel.stand.dauerhaft.messer = true
		f.angriffe.schlage(p[0])
		var seite := "Left" if f.handlung.links else "Right"
		var m: float = f.handlung.moment
		await Arena.warte(lauf, m + 0.02)
		await lauf.process_frame
		var b := _im_bild(_knochen(seite + p[1]))
		lauf.pruefe(_drin(b) and absf(b.x) < p[2], "%s im Treffer bei %s" % [p[0], b])
		await Arena.warte(lauf, 1.0)
	await Arena.weg(a, lauf)


func test_blick_nach_unten() -> void:
	var a := await Arena.neu(lauf)
	var f := Spiel.fistus
	_lies_haltung()
	f.neigung = deg_to_rad(-80.0)
	await Arena.warte(lauf, 0.6)
	for k: String in ["Hips", "LeftFoot", "RightFoot"]:
		lauf.pruefe(_drin(_im_bild(_knochen(k))), "%s ist zu sehen: %s" % [k, _im_bild(_knochen(k))])
	await Arena.weg(a, lauf)


func test_pinkeln() -> void:
	var a := await Arena.neu(lauf)
	var f := Spiel.fistus
	_lies_haltung()
	Spiel.koerper.drang = 80.0
	f.neigung = deg_to_rad(-45.0)
	Input.action_press("pinkeln")
	await Arena.warte(lauf, 0.9)
	lauf.pruefe(f.unfug.strahl.laenge() > 5 and f.unfug.strahl.ort != Vector3.INF, "Der Strahl trifft auf")
	lauf.pruefe(_drin(_im_bild(f.unfug.strahl.ort)) and _drin(_im_bild(_knochen("RightHand"))), "Strahl und Hand sind zu sehen")
	var nah := f.unfug.strahl.ort.distance_to(f.global_position)
	f.neigung = deg_to_rad(0.0)
	await Arena.warte(lauf, 0.3)
	lauf.pruefe(f.unfug.strahl.ort.distance_to(f.global_position) > nah + 0.4, "Wer höher schaut, trifft weiter")
	Input.action_release("pinkeln")
	await Arena.warte(lauf, 0.8)
	lauf.pruefe(f.unfug.strahl.laenge() == 0 and f.ist_frei(), "Danach ist Schluss")
	await Arena.weg(a, lauf)


## Taumeln ist nur Optik: Richtung und Tempo bleiben, Hüfte und Knie bewegen sich seitlich, im Stand ist Ruhe.
func test_taumeln() -> void:
	var a := await Arena.neu(lauf)
	var f := Spiel.fistus
	_lies_haltung()
	Spiel.koerper.pegel = 0.0
	await Arena.warte(lauf, 0.3)
	lauf.pruefe(f.ich.taumel == 0.0, "Im Stand taumelt er nicht")
	var x := f.global_position.x
	Input.action_press("vor")
	var hin := [0.0, 0.0]
	var knie := [9.0, -9.0]
	for i in 90:
		await lauf.physics_frame
		await lauf.process_frame
		hin = [minf(hin[0], f.ich.ausschlag), maxf(hin[1], f.ich.ausschlag)]
		var k := f.to_local(_knochen("LeftLowerLeg")).x - f.to_local(_knochen("LeftFoot")).x
		knie = [minf(knie[0], k), maxf(knie[1], k)]
	Input.action_release("vor")
	lauf.pruefe(hin[0] < -0.4 and hin[1] > 0.4, "Er pendelt nach beiden Seiten: %s" % [hin])
	lauf.pruefe(knie[1] - knie[0] > 0.03, "Das Knie gibt seitlich nach: %.3f m" % (knie[1] - knie[0]))
	lauf.pruefe(absf(f.global_position.x - x) < 0.02, "Er läuft trotzdem geradeaus")
	await Arena.warte(lauf, 0.8)
	lauf.pruefe(f.ich.taumel == 0.0, "Danach steht er wieder ruhig")
	await Arena.weg(a, lauf)
