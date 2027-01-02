class_name Aufwachort
extends Node3D
## Ein fremder Ort, an dem Fistus nach dem Filmriss zu sich kommt. Zwei je Zone (Pflichtenheft, Kapitel 9).
## Alles hier läuft, während das Spiel steht.

const ORTE := {1: ["dixi", "lastenrad"], 2: ["discokugel", "sofa"], 3: ["plattenkoffer", "portraet"], 4: ["basstrommel", "vorhang"]}

## Halbmesser der Discokugel
const KUGEL := 0.8

var ort := ""
var zone: Zone
## Hier steht er danach, und dorthin schaut er
var boden := Vector3.ZERO
var blick := 0.0

var _puppe: Figur
var _halter: Node3D
var _uhr := 0.0
var _takt := 0.0
var _von := Transform3D.IDENTITY
var _nach := Transform3D.IDENTITY
var _ziel := Vector3.ZERO
var _innen := Transform3D.IDENTITY
var _baeriger: Figur
var _schwankt: Node3D
var _versteckt: Array[Node3D] = []


## Zufällig einer von zweien, nie zweimal hintereinander derselbe. Brennt er gerade, gilt der andere.
static func waehle(z: Zone) -> String:
	var beide: Array = ORTE.get(z.nummer, ORTE[1])
	var letzter: String = Spiel.stand.dauerhaft.get("filmriss_ort", "")
	var frei := beide.filter(func(o: String) -> bool: return o != letzter)
	var o: String = frei[Spiel.zufall.randi() % frei.size()]
	return beide[1 - beide.find(o)] if brennt(z, o) else o


static func brennt(z: Zone, ort_: String) -> bool:
	var mitte := lage(ort_)
	for f: Node in z.get_tree().get_nodes_in_group("feuer"):
		if f is Node3D and f.global_position.distance_to(mitte) < 1.8:
			return true
	return false


static func lage(ort_: String) -> Vector3:
	return {"dixi": Vector3(-17.5, 0, 4.8), "lastenrad": Vector3(-4, 0, 0.6), "discokugel": Vector3(0, 5.4, -3), "sofa": Vector3(13.6, 0, 8.4),
		"plattenkoffer": Vector3(12.0, 0, 14.4), "portraet": Vector3(16, 1.7, 14.8), "basstrommel": Vector3(-5.2, 1, -30), "vorhang": Vector3(-2.2, 4.6, -30.9),
		"muelleimer_vorplatz": Vector3(1.0, 0, -5.4), "muelleimer_imbiss": Vector3(15.4, 0, -3.4)}[ort_]


static func neu(ort_: String, z: Zone) -> Aufwachort:
	var a := Aufwachort.new()
	a.ort = ort_
	a.zone = z
	a.process_mode = Node.PROCESS_MODE_ALWAYS
	return a


func _figur(haltung: String) -> Figur:
	_halter = Node3D.new()
	add_child(_halter)
	_puppe = Figur.spielfigur("fistus")
	_halter.add_child(_puppe)
	Aussehen.wende_an(_puppe)
	Aussehen.joint(_puppe, true)
	_puppe.grundhaltung = haltung
	return _puppe


func _auge(von: Vector3, nach: Vector3) -> void:
	_von = Transform3D(Basis.looking_at(nach - von), von)
	_ziel = nach


## Stellt den Ort her, wie er sein muss, legt Fistus hinein und legt die Kameras fest.
func stelle_auf() -> void:
	Spiel.fistus.sicht.visible = false
	var m := lage(ort)
	call("_" + ort, m)
	# Wer zwischen Kamera und Fistus steht, ist kurz nicht da
	for k: Kaempfer in zone.get_tree().get_nodes_in_group("figuren"):
		var nah := Geometry3D.get_closest_point_to_segment(k.mitte(), _von.origin, _von * Vector3(0, 0, -_von.origin.distance_to(_ziel)))
		if k.visible and not k.liegt and k.kennung != "malte" and nah.distance_to(k.mitte()) < 1.5:
			k.visible = false
			_versteckt.append(k)
	_versteckt.append_array(Abgangsort.verstecke(get_tree(), m))
	if _nach == Transform3D.IDENTITY:
		_nach = Transform3D(Basis(Vector3.UP, blick), boden + Vector3.UP * 1.66)


## Das Klo liegt auf der Seite, die Tür ist nach unten aufgeklappt, er hängt rücklings heraus.
func _dixi(m: Vector3) -> void:
	_kippe_um("dixi_1", Vector3.FORWARD)
	add_child(_kiste(m + Vector3(0.655, 0.62, -1.11), Vector3(0.04, 0.92, 1.86), Color("#0d141c")))
	add_child(_kiste(m + Vector3(1.08, 0.03, -1.11), Vector3(0.92, 0.05, 1.86), Color("#d8e4ea")))
	_figur("wach_dixi")
	_halter.position = m + Vector3(-0.56, 0.08, -1.1)
	_halter.rotation = Vector3(0, deg_to_rad(90), 0)
	boden = m + Vector3(3.4, 0.02, -3.0)
	blick = deg_to_rad(-90)
	_auge(m + Vector3(3.7, 1.5, -2.9), m + Vector3(1.0, 0.42, -1.0))
	# Kopfüber über die Schwelle
	_innen = Transform3D(Basis(Vector3.UP, deg_to_rad(-90)) * Basis(Vector3.BACK, deg_to_rad(155)), m + Vector3(1.35, 0.42, -1.1))


func _lastenrad(m: Vector3) -> void:
	_stelle_hin("lastenrad")
	_figur("wach_lastenrad")
	_halter.position = m + Vector3(-0.155, 0.62, 0.06)
	_halter.rotation = Vector3(0, PI, 0)
	_halter.scale = Vector3.ONE * 0.86
	add_child(_decke(m + Vector3(0, 0.80, -0.30)))
	boden = m + Vector3(1.4, 0.02, -0.6)
	blick = deg_to_rad(20)
	_auge(m + Vector3(1.5, 2.0, -2.5), m + Vector3(0.0, 0.9, -0.5))
	_innen = Transform3D(Basis(Vector3.UP, deg_to_rad(-20)) * Basis(Vector3.BACK, deg_to_rad(-62)), m + Vector3(0.12, 1.02, -0.98))
	# Bio-Bernd redet weiter. Ist er weg, schwebt die Blase trotzdem über dem Rad.
	var malte: Variant = zone.get("malte")
	var wer: Node3D
	if is_instance_valid(malte) and not malte.liegt and malte.global_position.distance_to(m) < 4.0:
		wer = malte
	else:
		wer = load("res://skripte/figuren/stimme.gd").new()
		wer.stimme = "malte"
		add_child(wer)
		wer.position = m + Vector3(-0.7, 0, 0.6)
	Ereignisse.sprechblase.emit(wer, Texte.text("malte.lastenrad"), 6.0)


## Nach der Fahrt mit Maria sitzt er an den Mülleimer gelehnt. Steht nicht in ORTE, der Filmriss führt nie hierher.
func _muelleimer(m: Vector3) -> void:
	_figur("boden_sitzen")
	_halter.position = m + Vector3(0.03, 0, 0.46)
	_halter.rotation = Vector3(deg_to_rad(7), deg_to_rad(188), 0)
	for s: Array in [["flasche_gruen", Vector3(0.62, 0.04, 0.75), 60.0], ["pizza", Vector3(-0.55, 0.02, 0.62), 0.0]]:
		var n := Sache.hole_netz(s[0])
		n.position = m + s[1]
		if s[0] == "flasche_gruen":
			n.rotation_degrees = Vector3(90, s[2], 0)
		add_child(n)
	boden = m + Vector3(0.1, 0.02, 1.3)
	blick = PI
	_auge(m + Vector3(1.5, 1.45, 3.0), m + Vector3(0, 0.55, 0.3))
	_innen = Transform3D(Basis(Vector3.UP, PI) * Basis(Vector3.BACK, deg_to_rad(20)), m + Vector3(0.03, 0.86, 0.62))


func _muelleimer_vorplatz(m: Vector3) -> void:
	_muelleimer(m)


func _muelleimer_imbiss(m: Vector3) -> void:
	_muelleimer(m)


func _discokugel(m: Vector3) -> void:
	# Er hängt mit dem Bauch an der Kugel und dreht sich mit ihr
	_figur("stehen")
	_halter.position = m
	_puppe.position = Vector3(0, -1.32, KUGEL + 0.16)
	var klammer := Klammer.new()
	_puppe.skelett.add_child(klammer)
	boden = Vector3(0, 0.02, -2.4)
	blick = 0.0
	_auge(Vector3(3.0, 2.4, 0.9), m + Vector3(0, -0.9, 0))
	_innen = Transform3D(Basis(Vector3.RIGHT, deg_to_rad(-28)), m + Vector3(0, -0.45, 0.5))


func _sofa(m: Vector3) -> void:
	# Beide sitzen vorn auf der Kante, sonst stecken ihre Beine im Polster
	m += Vector3(Baertiger.VOR.z, Baertiger.VOR.y, 0)
	_baeriger = Figur.spielfigur("baertiger")
	add_child(_baeriger)
	_baeriger.position = m + Vector3(-0.05, 0.0, 0.42)
	_baeriger.rotation.y = deg_to_rad(90)
	_baeriger.grundhaltung = "sitzen"
	_baeriger.mimik.ruhe = "weg"
	var arm := Umarmung.new()
	arm.zu = m + Vector3(0.05, 1.05, -0.18)
	_baeriger.skelett.add_child(arm)
	for k: Kaempfer in zone.get_tree().get_nodes_in_group("figuren"):
		if not k.liegt and k.global_position.distance_to(m) < 1.6:
			k.visible = false
			_versteckt.append(k)
	_figur("sitzen")
	_halter.position = m + Vector3(-0.05, 0.0, -0.18)
	_halter.rotation = Vector3(deg_to_rad(-4), deg_to_rad(90), 0)
	_halter.rotate_x(deg_to_rad(16))
	boden = lage(ort) + Vector3(-1.3, 0.02, -2.2)
	blick = deg_to_rad(90)
	_auge(m + Vector3(-2.4, 1.7, -1.3), m + Vector3(0, 0.8, 0.1))
	_innen = Transform3D(Basis(Vector3.UP, deg_to_rad(90)) * Basis(Vector3.BACK, deg_to_rad(-22)), m + Vector3(-0.35, 1.2, 0.0))
	Ton.stimme(_baeriger, "schnarchen")


func _plattenkoffer(m: Vector3) -> void:
	# Der Koffer steht schon da. Fistus steckt darin, die Knie neben den Ohren
	_figur("wach_plattenkoffer")
	_halter.position = m + Vector3(0, 0.06, 0.02)
	_halter.scale = Vector3.ONE * 0.9
	boden = Vector3(13.2, 0.02, 12.9)
	blick = deg_to_rad(-20)
	_auge(m + Vector3(1.6, 1.8, -2.3), m + Vector3(0, 0.55, 0))
	_innen = Transform3D(Basis(Vector3.UP, 0.5) * Basis(Vector3.BACK, 0.35), m + Vector3(0, 0.75, -0.1))
	_oeffne_garderobe()


func _portraet(m: Vector3) -> void:
	# Er steckt von hinten drin: nur Kopf und Arme schauen heraus
	_figur("wach_portraet")
	_halter.position = m + Vector3(0, -1.56, -0.02)
	for k: Node in _puppe.skelett.get_children():
		if k is MeshInstance3D and k.skin or k is BoneAttachment3D and not k.has_meta("aussehen"):
			k.visible = false
	var leinwand := zone.get_node_or_null("Leinwand")
	if leinwand:
		leinwand.reiss()
	boden = m + Vector3(-0.9, -m.y + 0.02, -1.3)
	blick = deg_to_rad(10)
	_auge(m + Vector3(1.1, 0.25, -2.6), m + Vector3(0, -0.15, 0))
	_innen = Transform3D(Basis(Vector3.RIGHT, deg_to_rad(-6)), m + Vector3(0, 0.05, -0.2))
	Ton.spiele("stoff_reisst")
	_oeffne_garderobe()


func _basstrommel(m: Vector3) -> void:
	# Die heile Trommel vor dem Schlagzeug ist so lange weg, vor dem Trommler liegt die offene mit Fistus darin
	var trommel := Buehnenteile.basstrommel_offen()
	trommel.position = m + Vector3(0, 0, 0.98)
	add_child(trommel)
	_figur("boden_sitzen")
	_halter.position = m + Vector3(0, 0.10, 0.80)
	_halter.rotation.y = PI
	_halter.scale = Vector3.ONE * 0.80
	boden = m + Vector3(0.6, 0.02, 2.4)
	blick = deg_to_rad(-90)
	_auge(m + Vector3(1.25, 1.35, 3.6), m + Vector3(0, 0.78, 0.8))
	_innen = Transform3D(Basis(Vector3.UP, PI) * Basis(Vector3.BACK, 0.2), m + Vector3(0, 0.85, 1.35))


func _vorhang(m: Vector3) -> void:
	# Er hängt über der Bühne, nur der Kopf schaut heraus
	_schwankt = Node3D.new()
	_schwankt.position = m + Vector3(0, 1.16, 0)
	add_child(_schwankt)
	add_child(_kiste(m + Vector3(0, 1.18, 0), Vector3(5.0, 0.07, 0.07), Color("#4a4a55")))
	var rolle := Buehnenteile.vorhang_rolle()
	rolle.position.y = -1.16
	_schwankt.add_child(rolle)
	_figur("stehen")
	remove_child(_halter)
	_schwankt.add_child(_halter)
	_halter.position = Vector3(-1.0, -1.16, 0)
	_halter.rotation = Vector3(0, 0, deg_to_rad(-90))
	for k: Node in _puppe.skelett.get_children():
		if k is MeshInstance3D and k.skin:
			k.visible = false
	boden = Vector3(m.x, 1.02, m.z + 1.6)
	blick = deg_to_rad(-90)
	_auge(m + Vector3(1.9, -0.5, 2.5), m + Vector3(0.25, 0.1, 0))
	_innen = Transform3D(Basis(Vector3.UP, PI) * Basis(Vector3.RIGHT, deg_to_rad(-38)) * Basis(Vector3.BACK, 1.2), m + Vector3(0.75, 0, 0.35))


static func _kiste(ort_: Vector3, groesse: Vector3, farbe: Color) -> MeshInstance3D:
	var k := BoxMesh.new()
	k.size = groesse
	k.material = Bau.farbe(farbe)
	var m := MeshInstance3D.new()
	m.mesh = k
	m.position = ort_
	return m


func _ding(kennung: String) -> Zerstoerbar:
	for z: Zerstoerbar in zone.get_tree().get_nodes_in_group("zerstoerbar"):
		if z.kennung == kennung:
			return z
	return null


## Das Dixi liegt schon oder fällt jetzt, mit der Öffnung zu ihm
## Eine Decke, die sich über den Schläfer wölbt und über den Rand der Kiste hängt
func _decke(ort_: Vector3) -> Node3D:
	var n := Einrichtung.hole("aufwach_decke", 7, func(k: Kulisse) -> void:
		var stoff := Color("#7a4a68")
		var oval := Basis.from_scale(Vector3(0.88, 1.0, 1.12))
		k.drehteil(Vector3.ZERO, [[-0.20, 0.455], [0.02, 0.45], [0.17, 0.42], [0.30, 0.31], [0.36, 0.14], [0.37, 0.0]], stoff, 9, oval)
		# Zwei Flicken und eine umgeschlagene Kante
		k.drehteil(Vector3(0.10, 0.30, -0.10), [[0.0, 0.10], [0.03, 0.085], [0.032, 0.0]], Color("#d6a552"), 4, Basis(Vector3.RIGHT, -0.35))
		k.drehteil(Vector3(-0.15, 0.24, 0.16), [[0.0, 0.08], [0.03, 0.07], [0.032, 0.0]], Color("#4f8a7a"), 4, Basis(Vector3.BACK, 0.6))
		k.drehteil(Vector3(0, -0.21, 0), [[0.0, 0.47], [0.05, 0.47]], stoff.lightened(0.2), 9, oval))
	n.position = ort_
	return n


func _kippe_um(kennung: String, weg := Vector3.RIGHT) -> void:
	var z := _ding(kennung)
	if z == null:
		return
	if not z.kaputt:
		z.fallrichtung = weg
		z.zerstoere(false)
	if z._modell:
		z._lege_um(weg)


func _stelle_hin(kennung: String) -> void:
	var z := _ding(kennung)
	if z and z.kaputt:
		z.kaputt = false
		z.collision_layer = Kaempfer.EBENE_WELT
		z._modell.quaternion = Quaternion.IDENTITY


## Danach steht die Tür offen. Die Roadies darin bleiben friedlich.
func _oeffne_garderobe() -> void:
	var t: Tuer = zone.get("garderobe")
	if t and not t.offen:
		t.oeffne()


## Steht dort schon jemand, dann knapp daneben
func freier_boden() -> Vector3:
	var figuren := get_tree().get_nodes_in_group("figuren")
	var f := Spiel.fistus
	for weit: float in [0.0, 0.6, 1.1, 1.6]:
		for i in 8:
			var o := boden + Vector3.RIGHT.rotated(Vector3.UP, i * PI / 4.0) * weit
			var frei := figuren.all(func(k: Kaempfer) -> bool: return k.liegt or Vector2(k.global_position.x - o.x, k.global_position.z - o.z).length() > 0.85)
			if frei and not f.test_move(Transform3D(f.global_basis, o + Vector3.UP * 0.1), Vector3.UP * 0.01):
				return o
	return boden


func zeige_von_aussen(k: Camera3D) -> void:
	k.cull_mask = Aussehen.AUSSEN
	k.fov = 58.0
	k.global_transform = _von


func zeige_von_innen(k: Camera3D) -> void:
	k.fov = Spiel.fistus.kamera.fov
	k.cull_mask = Aussehen.INNEN
	if _puppe:
		_puppe.visible = false
	k.global_transform = _innen


## Er befreit sich: 0 steckt fest, 1 steht
func befreie(k: Camera3D, f: float) -> void:
	var weit := smoothstep(0.25, 1.0, f)
	var t := _innen.interpolate_with(_nach, weit)
	if ort == "discokugel":
		# Er lässt los und plumpst auf die Tanzfläche
		var faellt := pow(clampf((f - 0.35) / 0.4, 0.0, 1.0), 2.0)
		t = _innen.interpolate_with(_nach, clampf((f - 0.8) / 0.2, 0.0, 1.0))
		t.origin = _innen.origin.lerp(_nach.origin + Vector3.DOWN * 1.2 * (1.0 - clampf((f - 0.8) / 0.2, 0.0, 1.0)), faellt)
	t.basis = t.basis.orthonormalized() * Basis(Vector3.BACK, sin(f * 24.0) * 0.12 * (1.0 - f))
	k.global_transform = t


func _process(delta: float) -> void:
	_uhr += delta
	for f: Figur in [_puppe, _baeriger]:
		if f:
			f.laufe(0.0)
	match ort:
		"discokugel":
			if _halter:
				var kugel: Node3D = zone.get("raum").kugel if zone.get("raum") else null
				if kugel:
					kugel.rotation.y += delta * 0.5
				# Während er von außen zu sehen ist, dreht er sich vor der Kugel vorbei
				_halter.rotation.y = 0.2 + _uhr * 0.5
		"basstrommel":
			# Der Trommler spielt weiter
			_takt -= delta
			var trommler: Variant = zone.get("_trommler")
			if is_instance_valid(trommler):
				trommler.process_mode = Node.PROCESS_MODE_ALWAYS
				trommler.laufe(0.0)
			if _takt <= 0.0:
				_takt = 0.47
				Ton.spiele("basstrommel")
				if _halter:
					_halter.position.y += 0.05
			# Jeder Schlag hebt ihn an
			if _halter:
				_halter.position.y = lerpf(_halter.position.y, lage(ort).y + 0.10, 1.0 - exp(-delta * 9.0))
		"vorhang":
			_schwankt.rotation.x = sin(_uhr * 1.7) * 0.10


## Räumt weg, was nur für den Augenblick da war
func raeume_auf() -> void:
	Spiel.fistus.sicht.visible = true
	for k: Variant in _versteckt:
		if is_instance_valid(k):
			k.visible = true
	if _baeriger:
		_baeriger.visible = false
	if _halter:
		_halter.visible = false
	var trommler: Variant = zone.get("_trommler")
	if is_instance_valid(trommler):
		trommler.process_mode = Node.PROCESS_MODE_INHERIT
	set_process(false)


## Legt den Arm, der näher dran ist, um die Schultern des Nachbarn
class Umarmung extends SkeletonModifier3D:
	var zu := Vector3.ZERO

	func _process_modification_with_delta(_delta: float) -> void:
		var s := get_skeleton()
		var ziel := s.global_transform.affine_inverse() * zu
		var seite := "Left" if s.get_bone_global_pose(s.find_bone("LeftUpperArm")).origin.distance_to(ziel) < s.get_bone_global_pose(s.find_bone("RightUpperArm")).origin.distance_to(ziel) else "Right"
		# Hinter dem Nacken entlang, der Unterarm hängt drüben nach vorn herunter
		_richte(s, seite + "UpperArm", ziel + Vector3(0, 0.22, -0.12))
		_richte(s, seite + "LowerArm", ziel + (ziel - s.get_bone_global_pose(s.find_bone(seite + "UpperArm")).origin).normalized() * 0.18 + Vector3(0, -0.02, 0.22))

	func _richte(s: Skeleton3D, knochen: String, nach: Vector3) -> void:
		var i := s.find_bone(knochen)
		var lage := s.get_bone_global_pose(i)
		lage.basis = Basis(Quaternion(lage.basis.y.normalized(), (nach - lage.origin).normalized())) * lage.basis
		s.set_bone_global_pose(i, lage)


## Arme und Beine umklammern die Kugel vor dem Bauch. Richtungen im Raum der Figur, für links, rechts gespiegelt.
class Klammer extends SkeletonModifier3D:
	const GLIEDER := [["UpperArm", Vector3(0.92, 0.24, 0.34)], ["LowerArm", Vector3(0.06, 0.05, 1.0)], ["UpperLeg", Vector3(0.66, 0.05, 0.75)], ["LowerLeg", Vector3(-0.30, -0.25, 0.92)]]

	func _process_modification_with_delta(_delta: float) -> void:
		var s := get_skeleton()
		for g: Array in GLIEDER:
			for seite: String in ["Left", "Right"]:
				var i := s.find_bone(seite + g[0])
				var lage := s.get_bone_global_pose(i)
				var nach: Vector3 = g[1] * Vector3(signf(lage.origin.x), 1, 1)
				lage.basis = Basis(Quaternion(lage.basis.y.normalized(), nach.normalized())) * lage.basis
				s.set_bone_global_pose(i, lage)
