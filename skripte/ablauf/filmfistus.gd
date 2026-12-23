class_name Filmfistus
extends Node3D
## Fistus als feine Filmfigur für Nahaufnahmen: viele einzelne Teile ohne Skelett, von Hand geführt.
## Er schaut nach +z. Maße wie an der stehenden Figur, links und rechts sind seine eigenen Seiten.

const OBERARM := 0.27
const UNTERARM := 0.25
const SCHULTER := Vector3(0.178, 1.43, 0.0)
const HALS := Vector3(0, 1.57, 0)
const AUGE := Vector3(0.05, 1.752, 0.102)
const KRAWATTE := Vector3(0, 1.425, 0)
const LIPPE := Vector3(0.027, 1.6235, 0.1155)

## Farben und Kleinteile je Wahnsinnsstufe wie an den Köpfen im Spiel
const STUFEN := [
	{"weiss": "#f2e9e4", "auge": 0.0325, "ring": "#a44d57", "nase": "#d98a70", "luecke": [], "adern": 3.0, "pupille": 0.30, "lid": 34.0},
	{"weiss": "#f0c9c4", "auge": 0.0340, "ring": "#8d3947", "nase": "#d96553", "luecke": ["o3"], "adern": 5.0, "pupille": 0.38, "lid": 42.0},
	{"weiss": "#e99a98", "auge": 0.0365, "ring": "#7c3b58", "nase": "#d96553", "luecke": ["o3", "u4", "u6"], "adern": 9.0, "pupille": 0.50, "lid": 52.0},
	{"weiss": "#e7797e", "auge": 0.0390, "ring": "#5c283f", "nase": "#d77060", "luecke": ["o2", "o3", "o5", "u4", "u6"], "adern": 14.0, "pupille": 0.66, "lid": 62.0},
]

static var _kisten := {}

## Ausdruck, jeweils 0 bis 1
var mund := 0.0
var froh := 0.0
var lang := 0.0
var verliebt := 0.0
## Brauen: gehoben und innen hochgezogen
var brauen := 0.0
var kummer := 0.0
var blinzeln := 0.0
## Punkt in der Welt, auf den beide Augen schauen
var blick := Vector3(0, 1.75, 3.0)
## Neigen (vorn unten ist positiv), drehen, kippen in Bogenmaß
var kopfhaltung := Vector3.ZERO

var kopf := Node3D.new()
var rumpf := Node3D.new()
var kiefer := Node3D.new()
var krawatte := Node3D.new()
## „Left" und „Right": aermel, unterarm und je Handform ein Netz
var arme := {}
## Hier hängt an der rechten Hand, was sie hält
var griff := Node3D.new()

var _stufe := 1
var _formen: Array[MeshInstance3D] = []
var _augen: Array[Node3D] = []
var _brauen: Array[Node3D] = []
var _joint := Node3D.new()
var _stoffe := {}
var _tropfen: Node3D
var _uhr := 0.0


static func leeren() -> void:
	_kisten.clear()


## Alle Netze einer Modelldatei, Name -> Mesh
static func kiste(datei: String) -> Dictionary:
	if not _kisten.has(datei):
		var netze := {}
		var szene: Node = load("res://modelle/%s.glb" % datei).instantiate()
		for m: MeshInstance3D in szene.find_children("*", "MeshInstance3D", true, false):
			netze[String(m.name)] = m.mesh
		szene.free()
		_kisten[datei] = netze
	return _kisten[datei]


static func neu(stufe: int, kleidung: Array) -> Filmfistus:
	var f := Filmfistus.new()
	f._stufe = clampi(stufe, 1, 4)
	f._baue(kleidung)
	return f


func _baue(kleidung: Array) -> void:
	add_child(rumpf)
	add_child(kopf)
	kopf.position = HALS
	kopf.add_child(kiefer)
	rumpf.add_child(krawatte)
	krawatte.position = KRAWATTE
	krawatte.rotation_degrees.z = -Aussehen.SCHIEF[_stufe - 1] * 0.5
	var k := kiste("film_messer_koerper")
	for n: String in ["hemd", "hose", "guertel", "schnalle", "hals", "brusthaar", "kragen", "knoepfe"]:
		teil(k[n], rumpf)
	teil(k.krawatte, krawatte)
	_baue_kopf(kleidung)
	for seite: String in ["Left", "Right"]:
		var a := {"aermel": teil(k.aermel, self), "unterarm": teil(k.unterarm, self), "hand": Node3D.new(), "formen": {}}
		teil(k.armhaare, a.unterarm)
		add_child(a.hand)
		for form: String in ["griff", "halten", "zeigen", "offen"]:
			var h := Node3D.new()
			var netze := kiste("film_messer_hand_" + form)
			for n: String in netze:
				teil(netze[n], h)
			# Gebaut ist die rechte Hand, die linke ist gespiegelt
			h.scale.x = -1.0 if seite == "Left" else 1.0
			h.visible = form == "offen"
			a.hand.add_child(h)
			a.formen[form] = h
		arme[seite] = a
	arme.Right.hand.add_child(griff)
	for t: String in kleidung:
		if t in Aussehen.FUNDSTUECKE:
			_ziehe_an(t)
	arm("Left", Vector3(0.25, 0.93, 0.05), Vector3(0.6, 1.1, -0.4), Vector3.DOWN, Vector3(1, 0, 0.2))
	arm("Right", Vector3(-0.25, 0.93, 0.05), Vector3(-0.6, 1.1, -0.4), Vector3.DOWN, Vector3(-1, 0, 0.2))
	zeige()


func _baue_kopf(kleidung: Array) -> void:
	var k := kiste("film_messer_kopf")
	var s: Dictionary = STUFEN[_stufe - 1]
	var namen := ["kopf", "haarkappe", "schweiss_1"]
	for i in _stufe - 1:
		namen.append("stoppeln_%d" % (i + 1))
	if _stufe >= 3:
		namen.append_array(["pulver", "schweiss_2"])
	if _stufe == 4:
		namen.append("schweiss_3")
	if not kleidung.any(func(t: String) -> bool: return Aussehen.stelle(t) == "kopf"):
		namen.append("haare_%d" % _stufe)
	for n: String in namen:
		var m := teil(k[n], kopf, -HALS)
		if m.mesh.get_blend_shape_count() > 0:
			_formen.append(m)
	for n: String in k:
		if n.begins_with("zahn_") and n.trim_prefix("zahn_") in s.luecke:
			continue
		if n.begins_with("zahn_o") or n == "zahnfleisch_o":
			teil(k[n], kopf, -HALS)
		elif n.begins_with("zahn_u") or n in ["zahnfleisch_u", "zunge"]:
			teil(k[n], kiefer, -HALS)
	_tropfen = teil(k.tropfen, kopf)
	_joint.position = LIPPE - HALS
	_joint.rotation = Vector3(0.10, 0.55, 0)
	kiefer.add_child(_joint)
	teil(k.joint, _joint)
	teil(k.glut, _joint)
	for v: float in [1.0, -1.0]:
		var a := Node3D.new()
		a.position = Vector3(AUGE.x * v, AUGE.y, AUGE.z) - HALS
		kopf.add_child(a)
		var ball := teil(k.auge, a)
		var stoff := ShaderMaterial.new()
		stoff.shader = load("res://shader/film_auge.gdshader")
		stoff.set_shader_parameter("weiss", Color(s.weiss))
		stoff.set_shader_parameter("adern", s.adern)
		stoff.set_shader_parameter("seite", v)
		ball.material_override = stoff
		for n: String in ["lid_oben", "lid_unten"]:
			teil(k[n], a)
		_augen.append(a)
		var b := Node3D.new()
		b.position = Vector3(AUGE.x * v, 1.797, 0.112) - HALS
		kopf.add_child(b)
		teil(k["braue_l" if v > 0.0 else "braue_r"], b, -b.position - HALS)
		_brauen.append(b)


func teil(netz: Mesh, eltern: Node3D, ort := Vector3.ZERO) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	m.mesh = netz
	m.position = ort
	for i in netz.get_surface_count():
		var alt := netz.surface_get_material(i)
		m.set_surface_override_material(i, _stoff(alt.resource_name if alt else "Farbe"))
	eltern.add_child(m)
	return m


## Fundstücke aus dem Spiel sitzen an denselben Stellen
func _ziehe_an(name_: String) -> void:
	var orte: Array = [[arme.Left.aermel, Vector3(0, -0.12, 0)], [arme.Right.aermel, Vector3(0, -0.12, 0)]]
	if name_ != "schwimmfluegel":
		orte = [[kopf, -HALS] if Aussehen.stelle(name_) in ["kopf", "augen"] else [rumpf, Vector3.ZERO]]
	for o: Array in orte:
		var n := Sache.hole_netz(name_)
		o[0].add_child(n)
		n.position = o[1]
		if name_ == "schwimmfluegel":
			n.rotation.z = PI / 2.0


func _stoff(name_: String) -> Material:
	if not _stoffe.has(name_):
		_stoffe[name_] = _webe(name_)
	return _stoffe[name_]


func _webe(name_: String) -> Material:
	var s: Dictionary = STUFEN[_stufe - 1]
	if name_ in ["Film", "Stoff", "Haar", "Leder"]:
		var m := ShaderMaterial.new()
		m.shader = load("res://shader/film.gdshader")
		match name_:
			"Film":
				m.set_shader_parameter("haut", true)
				m.set_shader_parameter("nass", 0.6)
				m.set_shader_parameter("ring", Color(s.ring))
				m.set_shader_parameter("nase", Color(s.nase))
			"Stoff":
				m.set_shader_parameter("rau", 0.97)
				m.set_shader_parameter("gewebe", 0.14)
				m.set_shader_parameter("schmutz", [0.12, 0.24, 0.38, 0.52][_stufe - 1])
				for f: String in ["blut", "bier", "kotze"]:
					m.set_shader_parameter(f, Spiel.stand.flecken[f])
			"Haar":
				m.set_shader_parameter("rau", 0.95)
				m.set_shader_parameter("kantig", 0.25)
			"Leder":
				m.set_shader_parameter("rau", 0.8)
		return m
	return film_stoff(name_)


## Metall, Holz, Zähne und leuchtende Stoffe, die auch Messer, Kram und Kulisse brauchen
static func film_stoff(name_: String) -> Material:
	if name_ in ["Leuchten", "Farbe"]:
		return Materialien.hole(name_)
	if name_ in ["Metall", "Klinge", "Holz"]:
		var alt := ShaderMaterial.new()
		alt.shader = load("res://shader/film_%s.gdshader" % ("holz" if name_ == "Holz" else "klinge"))
		if name_ == "Metall":
			alt.set_shader_parameter("rau", 0.52)
			alt.set_shader_parameter("rost", 0.15)
			alt.set_shader_parameter("angelaufen", Color("#5a4a26"))
		return alt
	var m := StandardMaterial3D.new()
	m.vertex_color_use_as_albedo = true
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	match name_:
		"Schmelz":
			m.albedo_color = Color(0.86, 0.76, 0.56)
			m.roughness = 0.5
			m.metallic_specular = 0.3
		"Schminke":
			m.albedo_color = Color(0.80, 0.70, 0.64)
			m.roughness = 0.78
			m.metallic_specular = 0.2
		"Tropfen":
			m.albedo_color = Color(1.0, 0.94, 0.82, 0.26)
			m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			m.roughness = 0.16
			m.metallic_specular = 0.5
		"Folie":
			m.metallic = 0.75
			m.roughness = 0.45
	return m


## Führt eine Hand: Gelenk an diesen Ort, der Ellbogen zeigt zum Pol, die Finger zeigen nach finger, der Handrücken nach ruecken.
func arm(seite: String, gelenk: Vector3, pol: Vector3, finger: Vector3, ruecken: Vector3) -> void:
	var a: Dictionary = arme[seite]
	var s := SCHULTER * Vector3(1.0 if seite == "Left" else -1.0, 1, 1)
	var strecke := gelenk - s
	var d := clampf(strecke.length(), 0.08, OBERARM + UNTERARM - 0.002)
	var r := strecke.normalized()
	gelenk = s + r * d
	var ab := (OBERARM * OBERARM - UNTERARM * UNTERARM + d * d) / (2.0 * d)
	var quer := pol - s
	quer = (quer - r * quer.dot(r)).normalized()
	var ellbogen := s + r * ab + quer * sqrt(maxf(OBERARM * OBERARM - ab * ab, 0.0))
	var hand := Basis.looking_at(finger, ruecken)
	a.aermel.transform = Transform3D(_haengend(ellbogen - s, Vector3.BACK), s)
	a.unterarm.transform = Transform3D(_haengend(gelenk - ellbogen, hand.y), ellbogen)
	a.hand.transform = Transform3D(hand, gelenk)


## Achsen eines Teils, das nach unten hängend gebaut ist
static func _haengend(richtung: Vector3, vorn: Vector3) -> Basis:
	var y := -richtung.normalized()
	if absf(y.dot(vorn.normalized())) > 0.95:
		vorn = Vector3.UP if absf(y.y) < 0.9 else Vector3.RIGHT
	var x := y.cross(vorn).normalized()
	return Basis(x, y, x.cross(y))


func handform(seite: String, form: String) -> void:
	for f: String in arme[seite].formen:
		arme[seite].formen[f].visible = f == form


## Nur der rechte Arm bleibt, für die Aufnahmen des Messers. ebene 2 sieht die Kamera der Spiegelung weiterhin.
func nur_arm(ja: bool) -> void:
	for wurzel: Node3D in [rumpf, kopf, arme.Left.aermel, arme.Left.unterarm, arme.Left.hand]:
		for m: VisualInstance3D in wurzel.find_children("*", "VisualInstance3D", true, false):
			m.layers = 2 if ja else 1
		if wurzel is VisualInstance3D:
			(wurzel as VisualInstance3D).layers = 2 if ja else 1


## Spiegelbild des Messers in den Pupillen, 0 bis 1
func messer_im_auge(wert: float) -> void:
	for a in _augen:
		((a.get_child(0) as MeshInstance3D).material_override as ShaderMaterial).set_shader_parameter("messerbild", wert)


## Überträgt Ausdruck, Blick und Haltung auf die Teile. In jedem Bild aufrufen.
func zeige(delta := 0.0) -> void:
	_uhr += delta
	kopf.transform = Transform3D(Basis.from_euler(kopfhaltung), HALS)
	var auf := clampf(mund + verliebt * 0.42, 0.0, 1.0)
	var werte := {"mund_auf": auf, "froh": clampf(froh + verliebt * 0.9, 0.0, 1.0), "lang": lang, "stirn_hoch": clampf(brauen + verliebt * 0.8, 0.0, 1.0)}
	for m in _formen:
		for n: String in werte:
			m.set_blend_shape_value(m.find_blend_shape_by_name(n), werte[n])
	kiefer.position = Vector3(0, -0.036, -0.010) * auf
	_joint.rotation = Vector3(0.10 + 0.75 * auf + 0.04 * sin(_uhr * 2.3), 0.55, 0)
	var s: Dictionary = STUFEN[_stufe - 1]
	for i in 2:
		var v := 1.0 if i == 0 else -1.0
		var a := _augen[i]
		a.scale = Vector3.ONE * s.auge * (1.0 + 0.22 * verliebt)
		var ziel := a.global_transform.affine_inverse() * blick if a.is_inside_tree() else Vector3(0, 0, 9)
		ziel = ziel.normalized()
		var ball: MeshInstance3D = a.get_child(0)
		ball.rotation = Vector3(-asin(clampf(ziel.y, -0.45, 0.45)), clampf(atan2(ziel.x, maxf(ziel.z, 0.1)), -0.52, 0.52), 0)
		var stoff: ShaderMaterial = ball.material_override
		stoff.set_shader_parameter("pupille", lerpf(s.pupille, 0.74, verliebt) + 0.012 * sin(_uhr * 5.0))
		var offen: float = lerpf(s.lid, 74.0, verliebt) - lang * 12.0 + ziel.y * 28.0
		(a.get_child(1) as Node3D).rotation_degrees.x = -lerpf(offen, -4.0, blinzeln)
		(a.get_child(2) as Node3D).rotation_degrees.x = lerpf(lerpf(38.0, 50.0, verliebt) - froh * 8.0 - ziel.y * 14.0, 8.0, blinzeln)
		var b := _brauen[i]
		var hoch := brauen + verliebt * 0.9
		b.position = Vector3(AUGE.x * v, 1.797 + 0.015 * hoch + 0.006 * verliebt, 0.1125 + 0.004 * hoch) - HALS
		b.rotation = Vector3(0, 0, v * (0.10 * float(_stufe - 2) - 0.32 * kummer - 0.16 * verliebt))
	# Ein Tropfen läuft die Schläfe hinunter
	var t := fmod(_uhr * 0.16 + 0.2, 1.0)
	_tropfen.position = Vector3(-0.0905 - 0.010 * sin(t * PI), lerpf(1.835, 1.690, t * t), 0.076 + 0.002 * sin(t * 9.0)) - HALS
	_tropfen.scale = Vector3.ONE * smoothstep(0.0, 0.12, t) * smoothstep(1.0, 0.9, t) * 1.2


func glut_ort() -> Vector3:
	return _joint.global_transform * Vector3(0, 0, 0.085)
