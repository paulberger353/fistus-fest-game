class_name Filmfigur
extends Node3D
## Fistus als feine, facettierte Filmfigur für Nahaufnahmen. Dieselbe Form wie die Spielfigur (quellen/fistus_*.py), nur mit
## mehr Flächen, einzelnen Fingern, beweglichen Augen und feiner Mimik. Gleiche Farben, gleiche Shader, gleiche Flecken.
## Er schaut nach +z, der Ursprung liegt zwischen den Füßen. „Left" und „Right" sind seine eigenen Seiten.
##
## Aufstellen
##   var f := Filmfigur.neu()                      genau wie Fistus gerade aussieht: Stufe, Kleidung, Unterwäsche, Flecken
##   var f := Filmfigur.neu({"stufe": 3, "kleidung": ["pylon"], "waesche": true, "flecken": {"blut": 0.4}, "nass": 1.0})
##   f.uebernimm({...})                            dasselbe später noch einmal, Fehlendes kommt aus dem Spielstand
##   In jedem Bild einmal f.zeige(delta). Vorher setzen, was sich ändert. zeige(0.0) stellt ohne Übergang.
## Körper
##   f.clip("stehen", zeit, tempo)                 Bewegung aus der gemeinsamen Bibliothek, leer: ausgestreckte Arme
##   f.zeit = 1.2                                  Stelle im Clip selbst bestimmen (tempo 0)
##   f.kopfhaltung = Vector3(neigen, drehen, kippen)   Bogenmaß, kommt zum Clip dazu, vorn unten ist positiv
##   f.dreh("Spine", Vector3(...))                 Knochen zusätzlich drehen, Bogenmaß um die Achsen der Figur
##   f.arm("Right", gelenk, pol, finger, ruecken)  führt die Hand: Handgelenk an diesen Ort (Raum der Figur), der Ellbogen zeigt zum Pol,
##                                                 die Finger zeigen nach finger, der Handrücken nach ruecken. f.arm_los("Right") gibt sie frei
##   f.atem, f.atemtempo, f.zittern                Stärke 0 bis 1, Atemzüge je Sekunde, Zittern der Hände 0 bis 1
## Hände
##   f.handform("Right", "griff", 1.0)             faust, griff, offen, locker, mittelfinger, glas, hals, spitz, teller, zeigen, gestreckt
##   f.finger("Right", 0, Vector3(20, 40, 10), 5)  ein Finger allein: 0 Zeige-, 1 Mittel-, 2 Ring-, 3 kleiner Finger, 4 Daumen. Grad je Glied, spreizen
##   f.gib(ding, "Right", griff)                   etwas in die Hand geben. griff wie bei Figur.handgriff(). f.nimm("Right") nimmt es wieder
##   f.hand("Right")                               Knoten im Handgelenk mit den Achsen der Handmodelle: Finger nach -z, Handrücken nach +y
## Gesicht, alles 0 bis 1 und frei mischbar
##   mund, spitz, breit, schief, zu, froh, lang, zorn, kraus, verliebt, brauen, kummer, blinzeln, zwinkern (x links, y rechts), staunen, wangen, zunge
##   f.laut("a", 0.8)                              Mundform für Sprache: a e i o u m f s, leer: Mund wie eingestellt
##   f.gesicht("wuetend")                          Ausdruck aus Mimik.GESICHTER als Grundlage, leer: keiner
##   f.formen["lippe_oben"] = 0.5                  jede Form direkt, Namen in FORMEN. Kommt oben drauf
##   f.blick = punkt                               Punkt in der Welt, Vector3.INF: geradeaus. f.schielen: wie stark die Stufe schielt
## Orte: f.kopfort(), f.augenort("Left"), f.glut_ort(), f.handort("Right"), alle in der Welt. f.joint(true) steckt ihm den Joint in den Mund.
## f.nur_arm(true): Kameras auf Ebene 1 sehen nur noch den rechten Arm, Ebene 2 sieht weiter alles.

const FINGER := ["Index", "Middle", "Ring", "Little", "Thumb"]
const FORMEN: Array[String] = ["lid_zu", "braue_zorn", "braue_hoch", "mund_auf", "mund_zorn", "mund_laecheln", "mund_spitz", "mund_breit", "mund_schief", "mund_zu",
	"lippe_oben", "lippe_unten", "kiefer_seite", "wangen_auf", "wange_hoch", "nase_kraus", "braue_links", "braue_rechts", "braue_kummer", "lid_links", "lid_rechts",
	"lid_unten", "lid_weit", "zunge_raus"]
## Beugung je Glied in Grad vom Zeige- zum kleinen Finger, dann die Richtungen der drei Daumenglieder und wie weit er spreizt.
## Dieselben Haltungen wie in quellen/fistus_hand.py, dazu „zeigen" und „gestreckt".
const HALTUNG := {
	"faust": [[[78, 98, 62], [80, 100, 62], [82, 100, 62], [84, 100, 62]], [Vector3(-0.10, 0.55, -0.62), Vector3(0.95, 0.22, -0.22), Vector3(0.96, 0.10, -0.10)], 0],
	"griff": [[[46, 62, 48], [50, 64, 48], [54, 66, 48], [58, 68, 48]], [Vector3(-0.35, 0.55, -0.75), Vector3(0.30, 0.62, -0.72), Vector3(0.62, 0.52, -0.58)], 0],
	"offen": [[[4, 8, 6], [2, 6, 5], [4, 8, 6], [8, 12, 8]], [Vector3(-0.78, 0.60, -0.15), Vector3(-0.60, 0.80, -0.10), Vector3(-0.48, 0.87, -0.05)], 7],
	"locker": [[[24, 30, 18], [30, 36, 22], [36, 42, 26], [42, 48, 28]], [Vector3(-0.50, 0.72, -0.48), Vector3(-0.20, 0.86, -0.47), Vector3(0.0, 0.88, -0.47)], 2],
	"glas": [[[36, 46, 34], [38, 48, 34], [40, 50, 36], [44, 52, 36]], [Vector3(-0.55, 0.45, -0.72), Vector3(-0.05, 0.55, -0.84), Vector3(0.35, 0.60, -0.72)], 0],
	"hals": [[[62, 74, 50], [64, 74, 50], [66, 76, 50], [70, 78, 52]], [Vector3(-0.35, 0.50, -0.78), Vector3(0.45, 0.45, -0.77), Vector3(0.85, 0.25, -0.45)], 0],
	"spitz": [[[52, 42, 20], [60, 60, 30], [70, 78, 40], [78, 86, 50]], [Vector3(-0.25, 0.50, -0.75), Vector3(0.05, 0.60, -0.80), Vector3(0.25, 0.75, -0.60)], 0],
	"teller": [[[14, 20, 12], [12, 18, 12], [14, 20, 14], [18, 24, 16]], [Vector3(-0.80, 0.55, -0.22), Vector3(-0.55, 0.80, -0.22), Vector3(-0.40, 0.90, -0.15)], 4],
	"mittelfinger": [[[78, 98, 62], [-4, 3, 2], [82, 100, 62], [84, 100, 62]], [Vector3(-0.10, 0.55, -0.62), Vector3(0.95, 0.22, -0.22), Vector3(0.96, 0.10, -0.10)], 0],
	"zeigen": [[[2, 5, 3], [76, 96, 60], [80, 100, 62], [84, 100, 62]], [Vector3(-0.10, 0.55, -0.62), Vector3(0.80, 0.42, -0.32), Vector3(0.90, 0.30, -0.20)], 0],
	"gestreckt": [[[0, 0, 0], [0, 0, 0], [0, 0, 0], [0, 0, 0]], [Vector3(-0.60, 0.78, -0.10), Vector3(-0.42, 0.90, -0.06), Vector3(-0.30, 0.95, -0.04)], 2],
}
## Mundformen für Sprache
const LAUTE := {
	"a": {"mund_auf": 0.85, "lippe_oben": 0.15}, "e": {"mund_auf": 0.35, "mund_breit": 0.7}, "i": {"mund_auf": 0.12, "mund_breit": 1.0, "mund_laecheln": 0.15},
	"o": {"mund_auf": 0.55, "mund_spitz": 0.65}, "u": {"mund_auf": 0.18, "mund_spitz": 1.0}, "m": {"mund_zu": 1.0, "mund_spitz": 0.1},
	"f": {"mund_zu": 0.45, "lippe_oben": 0.45, "mund_breit": 0.2}, "s": {"mund_auf": 0.05, "mund_breit": 0.6, "lippe_unten": 0.3},
}
## Seine linke und rechte Pupille je Stufe in Grad nach außen (+x) und oben, wie am Kopf der Spielfigur
const SCHIELT := [[Vector2(-4, 2), Vector2(-4, 2)], [Vector2(-7, 3), Vector2(3, 2)], [Vector2(-10, -5), Vector2(12, 4)], [Vector2(-13, -7), Vector2(17, 7)]]
## Glut des Joints an der stehenden Figur, wie joint_mund in quellen/rausch.py
const GLUT := Vector3(0.0888, 1.6440, 0.1935)
const AUGENWEITE := 34.0

var skelett: Skeleton3D
var stufe := 1

## Ausdruck
var mund := 0.0
var spitz := 0.0
var breit := 0.0
var schief := 0.0
var zu := 0.0
var froh := 0.0
var lang := 0.0
var zorn := 0.0
var kraus := 0.0
var verliebt := 0.0
var brauen := 0.0
var kummer := 0.0
var blinzeln := 0.0
var zwinkern := Vector2.ZERO
var staunen := 0.0
var wangen := 0.0
var zunge := 0.0
var formen := {}
var blick := Vector3.INF
var schielen := 1.0
## Haltung
var kopfhaltung := Vector3.ZERO
var zeit := 0.0
var atem := 0.35
var atemtempo := 0.28
var zittern := 0.0
## So schnell gehen Finger in eine neue Haltung über, 0: sofort
var fingertempo := 16.0

var _spieler := AnimationPlayer.new()
var _clip := ""
var _tempo := 1.0
var _kopf: MeshInstance3D
var _teile: Array[Node] = []
var _dreh := {}
var _arme := {}
var _finger := {}
var _fingerziel := {}
var _halter := {}
var _joint: Node3D
var _laut := ""
var _lautstark := 1.0
var _grundgesicht := ""
var _uhr := 0.0
var _plaetze := {}
var _nur_arm := false


static func neu(zustand := {}) -> Filmfigur:
	var f := Filmfigur.new()
	f._baue()
	f.uebernimm(zustand)
	return f


func _init() -> void:
	name = "Filmfigur"


func _baue() -> void:
	if skelett:
		return
	var modell: Node3D = load("res://modelle/film_fistus.glb").instantiate()
	add_child(modell)
	skelett = modell.find_children("*", "Skeleton3D", true, false)[0]
	for m: MeshInstance3D in skelett.find_children("*", "MeshInstance3D", false, false):
		Materialien.anwenden(m)
		m.visible = false
	_spieler.name = "Clips"
	skelett.get_parent().add_child(_spieler)
	_spieler.root_node = NodePath("..")
	_spieler.add_animation_library("", Bewegungen.bibliothek())
	_spieler.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
	for seite: String in ["Left", "Right"]:
		_finger[seite] = []
		_fingerziel[seite] = []
		for i in 15:
			_finger[seite].append(Quaternion.IDENTITY)
			_fingerziel[seite].append(Quaternion.IDENTITY)
		handform(seite, "locker")
		_finger[seite] = _fingerziel[seite].duplicate()
	for i in skelett.get_bone_count():
		_plaetze[skelett.get_bone_name(i)] = i


## Übernimmt den Zustand. Was in z fehlt, kommt aus dem laufenden Spiel, ohne Spiel gelten Stufe 1 und sauber.
func uebernimm(z := {}) -> void:
	_baue()
	var laeuft := Spiel.stand != null
	stufe = clampi(int(z.get("stufe", Spiel.koerper.stufe() if laeuft and Spiel.koerper else 1)), 1, 4)
	var kleidung: Array = z.get("kleidung", Spiel.stand.kleidung if laeuft else [])
	var in_waesche: bool = z.get("waesche", laeuft and Spiel.fistus != null and is_instance_valid(Spiel.fistus) and Spiel.fistus.figur.get_meta("waesche", false))
	for k in _teile:
		k.free()
	_teile.clear()
	var zeigt := ["haende"]
	if not in_waesche:
		zeigt.append_array(["hose", "arme", "hemd_%d" % stufe, "krawatte_%d" % stufe])
	for m: MeshInstance3D in skelett.find_children("*", "MeshInstance3D", false, false):
		m.visible = String(m.name) in zeigt
		if m.has_meta("roh"):
			m.mesh = m.get_meta("roh")
		if String(m.name) == "hemd_%d" % stufe and not in_waesche and Aussehen.UDOSHIRT in kleidung:
			m.set_meta("roh", m.mesh)
			m.mesh = Aussehen.faerbe_hemd(m.mesh)
			Materialien.anwenden(m)
	_haenge_ein("film_kopf_%d" % stufe)
	if in_waesche:
		_haenge_ein("film_waesche", "waesche_%d" % (1 if stufe < 3 else 2))
	if not in_waesche and Aussehen.UDOSHIRT in kleidung:
		_teile.append(Aussehen.haenge_aufdruck(skelett))
	for teil: String in kleidung:
		_teile.append_array(Aussehen.trage_an(skelett, teil))
	if z.has("flecken") or z.has("nass") or laeuft:
		var m: ShaderMaterial = Materialien.hole("Flecken")
		var f: Dictionary = z.get("flecken", Spiel.stand.flecken if laeuft and not z.has("nass") else {})
		for name_: String in ["blut", "bier", "kotze"]:
			m.set_shader_parameter(name_, float(f.get(name_, 0.0)))
		m.set_shader_parameter("nass", float(z.get("nass", Flecken.nass(Spiel.koerper.nass) if laeuft and Spiel.koerper else 0.0)))
	nur_arm(_nur_arm)


## Hängt Netze aus einer anderen Datei an sein Skelett, nur: allein dieses
func _haenge_ein(datei: String, nur := "") -> void:
	var szene: Node = load("res://modelle/%s.glb" % datei).instantiate()
	for m: MeshInstance3D in szene.find_children("*", "MeshInstance3D", true, false):
		if not nur.is_empty() and String(m.name) != nur:
			continue
		m.owner = null
		m.get_parent().remove_child(m)
		skelett.add_child(m)
		m.skeleton = m.get_path_to(skelett)
		Materialien.anwenden(m)
		_teile.append(m)
		if m.find_blend_shape_by_name("lid_zu") >= 0:
			_kopf = m
	szene.free()


# ---------- Körper ----------

func clip(name_: String, ab := 0.0, tempo := 1.0) -> void:
	if name_ != _clip:
		_clip = name_
		if name_.is_empty():
			_spieler.stop(true)
		else:
			_spieler.play(Bewegungen.clip(name_), 0.0)
	zeit = ab
	_tempo = tempo


func dreh(knochen: String, bogen: Vector3) -> void:
	if bogen == Vector3.ZERO:
		_dreh.erase(knochen)
	else:
		_dreh[knochen] = bogen


## anteil unter 1 mischt mit dem, was der Clip vorgibt
func arm(seite: String, gelenk: Vector3, pol: Vector3, finger_: Vector3, ruecken: Vector3, anteil := 1.0) -> void:
	_arme[seite] = [gelenk, pol, finger_, ruecken, anteil]


func arm_los(seite: String) -> void:
	_arme.erase(seite)


# ---------- Hände ----------

func handform(seite: String, form: String, anteil := 1.0) -> void:
	var h: Array = HALTUNG[form]
	for i in 4:
		_setze_finger(seite, i, _richtungen(h[0][i], (i - 1.4) * h[2]), anteil)
	_setze_finger(seite, 4, h[1], anteil)


## beugen: Grad im Grund-, Mittel- und Endgelenk. Beim Daumen gelten sie ab der gestreckten Haltung zur Handfläche hin.
func finger(seite: String, nr: int, beugen: Vector3, spreizen := 0.0) -> void:
	if nr < 4:
		_setze_finger(seite, nr, _richtungen([beugen.x, beugen.y, beugen.z], spreizen), 1.0)
		return
	var gestreckt: Array = HALTUNG.gestreckt[1]
	var faust: Array = HALTUNG.faust[1]
	var richt := []
	var summe := 0.0
	for i in 3:
		summe += beugen[i]
		var von: Vector3 = gestreckt[i].normalized()
		richt.append(von.rotated(von.cross(faust[i].normalized()).normalized(), deg_to_rad(summe)))
	_setze_finger(seite, 4, richt, 1.0)


func _richtungen(grad: Array, spreizen: float) -> Array:
	var s := deg_to_rad(spreizen)
	var summe := 0.0
	var aus := []
	for g: float in grad:
		summe += g
		var t := deg_to_rad(summe)
		aus.append(Vector3(sin(s) * cos(t), cos(s) * cos(t), -sin(t)))
	return aus


## Richtungen im Raum der Handmodelle (quellen/fistus_hand.py) in den Raum des Skeletts mit ausgestreckten Armen
static func _aus_hand(seite: String, v: Vector3) -> Vector3:
	return Vector3(v.y if seite == "Left" else -v.y, v.z, -v.x).normalized()


func _setze_finger(seite: String, nr: int, richt: Array, anteil: float) -> void:
	var davor := Quaternion.IDENTITY
	for i in 3:
		var k := _fingerknochen(seite, nr, i)
		var ruhe := skelett.get_bone_global_rest(k)
		# Der Knochen zeigt entlang seiner eigenen y-Achse
		var ganz := Quaternion(ruhe.basis.y.normalized(), _aus_hand(seite, richt[i]))
		var q := davor.inverse() * ganz
		davor = ganz
		_fingerziel[seite][nr * 3 + i] = (_fingerziel[seite][nr * 3 + i] as Quaternion).slerp(q, anteil)


func _fingerknochen(seite: String, nr: int, glied: int) -> int:
	return skelett.find_bone(seite + FINGER[nr] + (["Metacarpal", "Proximal", "Distal"] if nr == 4 else ["Proximal", "Intermediate", "Distal"])[glied])


## Knoten im Handgelenk, Achsen und Lage wie bei den Handmodellen der Ich-Sicht
func hand(seite: String) -> Node3D:
	if not _halter.has(seite):
		var b := BoneAttachment3D.new()
		b.bone_name = seite + "Hand"
		skelett.add_child(b)
		var h := Node3D.new()
		h.name = "Griff"
		b.add_child(h)
		h.basis = skelett.get_bone_global_rest(skelett.find_bone(b.bone_name)).basis.orthonormalized().inverse() * Figur.handlage(seite)
		_halter[seite] = h
	return _halter[seite]


func gib(ding: Node3D, seite := "Right", griff := Transform3D.IDENTITY) -> void:
	var h := hand(seite)
	if ding.get_parent():
		ding.reparent(h, false)
	else:
		h.add_child(ding)
	ding.transform = griff.affine_inverse()


## Gibt zurück, was er hielt, ohne es zu löschen
func nimm(seite := "Right") -> Node3D:
	var h := hand(seite)
	var k: Node3D = h.get_child(0) if h.get_child_count() > 0 else null
	if k:
		h.remove_child(k)
	return k


# ---------- Gesicht ----------

func laut(name_: String, staerke := 1.0) -> void:
	_laut = name_
	_lautstark = staerke


func gesicht(name_: String) -> void:
	_grundgesicht = name_


func joint(an: bool) -> void:
	if an and _joint == null:
		_joint = Aussehen.haenge_an_skelett(skelett, "joint_mund", "Head").get_parent()
	elif not an and _joint:
		_joint.free()
		_joint = null


# ---------- Orte in der Welt ----------

func kopfort() -> Transform3D:
	return skelett.global_transform * skelett.get_bone_global_pose(_plaetze["Head"])


## Mitte des Augapfels, -z schaut
func augenort(seite: String) -> Transform3D:
	var t := skelett.global_transform * skelett.get_bone_global_pose(_plaetze[seite + "Eye"])
	return Transform3D(Basis.looking_at(t.basis.y.normalized(), t.basis.z if absf(t.basis.z.normalized().dot(t.basis.y.normalized())) < 0.9 else Vector3.UP), t.origin)


func handort(seite: String) -> Transform3D:
	return skelett.global_transform * skelett.get_bone_global_pose(_plaetze[seite + "Hand"]) * hand(seite).transform


func glut_ort() -> Vector3:
	return skelett.global_transform * (_mitgenommen("Head") * GLUT)


## Was am Körper sitzt, von der Ruhelage zur jetzigen
func _mitgenommen(knochen: String) -> Transform3D:
	var i: int = _plaetze[knochen]
	return skelett.get_bone_global_pose(i) * skelett.get_bone_global_rest(i).affine_inverse()


# ---------- Je Bild ----------

func zeige(delta := 0.0) -> void:
	_uhr += delta
	skelett.reset_bone_poses()
	if not _clip.is_empty():
		var a := _spieler.get_animation(_spieler.current_animation) if not _spieler.current_animation.is_empty() else null
		if a == null:
			_spieler.play(Bewegungen.clip(_clip), 0.0)
			a = _spieler.get_animation(_spieler.current_animation)
		zeit += delta * _tempo
		var t := fposmod(zeit, a.length) if a.loop_mode != Animation.LOOP_NONE else clampf(zeit, 0.0, a.length - 0.001)
		_spieler.seek(t, true)
	_atme()
	for k: String in _dreh:
		_drehe(k, Basis.from_euler(_dreh[k]))
	if kopfhaltung != Vector3.ZERO:
		var h := Basis.from_euler(kopfhaltung * 0.5)
		_drehe("Neck", h)
		_drehe("Head", h)
	for seite: String in _arme:
		_fuehre(seite)
	if zittern > 0.0:
		for seite: String in ["Left", "Right"]:
			var w := 0.0 if seite == "Left" else 2.1
			_drehe(seite + "Hand", Basis.from_euler(Vector3(sin(_uhr * 41.0 + w), sin(_uhr * 53.0 + w), sin(_uhr * 47.0 - w)) * 0.035 * zittern))
	_stelle_finger(delta)
	_schaue()
	_verziehe()


## Dreht einen Knochen um die Achsen der Figur, alles daran geht mit
func _drehe(knochen: String, r: Basis) -> void:
	var i: int = _plaetze[knochen]
	var g := skelett.get_bone_global_pose(i)
	_setze_global(i, r * g.basis.orthonormalized())


func _setze_global(i: int, b: Basis) -> void:
	var eltern := skelett.get_bone_parent(i)
	var p := skelett.get_bone_global_pose(eltern).basis.orthonormalized() if eltern >= 0 else Basis.IDENTITY
	skelett.set_bone_pose_rotation(i, (p.inverse() * b).get_rotation_quaternion())


func _atme() -> void:
	if atem <= 0.0:
		return
	var s := sin(_uhr * TAU * atemtempo)
	_drehe("Spine", Basis(Vector3.RIGHT, -0.012 * s * atem))
	_drehe("UpperChest", Basis(Vector3.RIGHT, -0.040 * s * atem))
	_drehe("Neck", Basis(Vector3.RIGHT, 0.048 * s * atem))
	for v: Array in [["Left", 1.0], ["Right", -1.0]]:
		_drehe(v[0] + "Shoulder", Basis(Vector3.BACK, v[1] * 0.055 * maxf(0.0, s + 0.3) * atem))


## Zwei Knochen bis zum Handgelenk, danach die Hand
func _fuehre(seite: String) -> void:
	var z: Array = _arme[seite]
	var v := 1.0 if seite == "Left" else -1.0
	var o: int = _plaetze[seite + "UpperArm"]
	var u: int = _plaetze[seite + "LowerArm"]
	var h: int = _plaetze[seite + "Hand"]
	var vorher := [skelett.get_bone_pose_rotation(o), skelett.get_bone_pose_rotation(u), skelett.get_bone_pose_rotation(h)]
	var in_skelett := skelett.global_transform.affine_inverse() * global_transform if is_inside_tree() else Transform3D.IDENTITY
	var a := skelett.get_bone_rest(u).origin.length()
	var b := skelett.get_bone_rest(h).origin.length()
	var s := skelett.get_bone_global_pose(o).origin
	var strecke: Vector3 = in_skelett * (z[0] as Vector3) - s
	var d := clampf(strecke.length(), absf(a - b) + 0.06, a + b - 0.002)
	var r := strecke.normalized()
	var ab := (a * a - b * b + d * d) / (2.0 * d)
	var quer: Vector3 = in_skelett * (z[1] as Vector3) - s
	quer = (quer - r * quer.dot(r)).normalized()
	var ellbogen := s + r * ab + quer * sqrt(maxf(a * a - ab * ab, 0.0))
	var gelenk := s + r * d
	var aussen := Vector3(v, 0, 0)
	var finger_: Vector3 = (in_skelett.basis * (z[2] as Vector3)).normalized()
	var ruecken: Vector3 = (in_skelett.basis * (z[3] as Vector3)).normalized()
	# In der Grundhaltung zeigt der Ellbogen nach hinten und der Handrücken nach oben
	_richte(o, _achsen(aussen, Vector3.FORWARD), _achsen(ellbogen - s, quer))
	var unter := gelenk - ellbogen
	var ohne := _achsen(unter, quer) * _achsen(aussen, Vector3.FORWARD).inverse()
	var mit := _achsen(unter, ruecken) * _achsen(aussen, Vector3.UP).inverse()
	_setze_global(u, Basis(Quaternion(ohne).slerp(Quaternion(mit), 0.55)) * skelett.get_bone_global_rest(u).basis.orthonormalized())
	_richte(h, _achsen(aussen, Vector3.UP), _achsen(finger_, ruecken))
	if z[4] < 1.0:
		for i in 3:
			var k: int = [o, u, h][i]
			skelett.set_bone_pose_rotation(k, (vorher[i] as Quaternion).slerp(skelett.get_bone_pose_rotation(k), z[4]))


func _richte(i: int, ruhe: Basis, soll: Basis) -> void:
	_setze_global(i, soll * ruhe.inverse() * skelett.get_bone_global_rest(i).basis.orthonormalized())


static func _achsen(richtung: Vector3, zweite: Vector3) -> Basis:
	var x := richtung.normalized()
	if absf(x.dot(zweite.normalized())) > 0.995:
		zweite = Vector3.UP if absf(x.y) < 0.9 else Vector3.RIGHT
	var y := (zweite - x * zweite.dot(x)).normalized()
	return Basis(x, y, x.cross(y))


func _stelle_finger(delta: float) -> void:
	var k := 1.0 if delta <= 0.0 or fingertempo <= 0.0 else 1.0 - exp(-delta * fingertempo)
	for seite: String in ["Left", "Right"]:
		for nr in 5:
			for i in 3:
				var n := nr * 3 + i
				_finger[seite][n] = (_finger[seite][n] as Quaternion).slerp(_fingerziel[seite][n], k)
				var b := _fingerknochen(seite, nr, i)
				var ruhe := skelett.get_bone_global_rest(b).basis.orthonormalized()
				# Die Drehung ist im Raum der Grundhaltung gemeint, hier kommt sie in den des Knochens
				var lokal := ruhe.inverse() * Basis(_finger[seite][n] as Quaternion) * ruhe
				skelett.set_bone_pose_rotation(b, skelett.get_bone_rest(b).basis.get_rotation_quaternion() * lokal.get_rotation_quaternion())


func _schaue() -> void:
	var kopf := _mitgenommen("Head")
	for i in 2:
		var seite: String = ["Left", "Right"][i]
		var b: int = _plaetze[seite + "Eye"]
		var grad := Vector2.ZERO
		if blick.is_finite() and is_inside_tree():
			var ziel := kopf.affine_inverse() * (skelett.global_transform.affine_inverse() * blick) - skelett.get_bone_global_rest(b).origin
			grad = Vector2(rad_to_deg(atan2(ziel.x, maxf(ziel.z, 0.02))), rad_to_deg(atan2(ziel.y, maxf(Vector2(ziel.x, ziel.z).length(), 0.02)))).limit_length(AUGENWEITE)
		grad += (SCHIELT[stufe - 1][i] as Vector2) * schielen * (1.0 if not blick.is_finite() else 0.45)
		var r := Basis(Vector3.UP, deg_to_rad(grad.x)) * Basis(Vector3.RIGHT, deg_to_rad(-grad.y))
		_setze_global(b, kopf.basis.orthonormalized() * r * skelett.get_bone_global_rest(b).basis.orthonormalized())


func _verziehe() -> void:
	if _kopf == null:
		return
	var w := {}
	var dazu := func(quelle: Dictionary, k: float) -> void:
		for n: String in quelle:
			w[n] = w.get(n, 0.0) + quelle[n] * k
	dazu.call(Mimik.GESICHTER.get(_grundgesicht, {}), 1.0)
	dazu.call(LAUTE.get(_laut, {}), _lautstark)
	dazu.call({"mund_auf": mund, "mund_spitz": spitz, "mund_breit": breit, "mund_schief": schief, "mund_zu": zu, "zunge_raus": zunge, "wangen_auf": wangen}, 1.0)
	dazu.call({"mund_laecheln": 1.0, "wange_hoch": 0.55}, froh)
	dazu.call({"mund_laecheln": -1.25, "lippe_unten": 0.25, "mund_zu": 0.35}, lang)
	dazu.call({"braue_zorn": 1.0, "mund_zorn": 0.8, "nase_kraus": 0.45, "lid_unten": 0.25}, zorn)
	dazu.call({"nase_kraus": 1.0, "lippe_oben": 0.8, "wange_hoch": 0.4}, kraus)
	dazu.call({"mund_laecheln": 0.75, "braue_hoch": 0.35, "braue_kummer": 0.55, "lid_unten": 0.45, "wange_hoch": 0.4, "lid_zu": 0.12}, verliebt)
	dazu.call({"braue_hoch": brauen, "braue_kummer": kummer, "lid_zu": blinzeln, "lid_links": zwinkern.x, "lid_rechts": zwinkern.y}, 1.0)
	dazu.call({"lid_weit": 1.0, "braue_hoch": 0.9}, staunen)
	dazu.call(formen, 1.0)
	for i in FORMEN.size():
		var b := _kopf.find_blend_shape_by_name(FORMEN[i])
		if b >= 0:
			_kopf.set_blend_shape_value(b, clampf(w.get(FORMEN[i], 0.0), -1.3, 1.3))


func nur_arm(ja: bool) -> void:
	_nur_arm = ja
	for m: VisualInstance3D in skelett.find_children("*", "VisualInstance3D", true, false):
		var am_arm := String(m.name) in ["haende", "arme"] or _halter.has("Right") and (_halter.Right as Node3D).is_ancestor_of(m)
		m.layers = 1 if am_arm or not ja else 2
