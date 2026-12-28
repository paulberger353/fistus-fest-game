class_name Uebergang
extends Zwischenszene
## Der Weg in den Trip, 6 s: Udo robbt zur Nebelmaschine, kippt seinen geheimen Vorrat hinein, auch wenn sie umgetreten ist,
## und beide atmen tief ein.

const KIPPT_AB := 3.0
const ATMET_AB := 4.5
const SCHWADEN := 26
const BUNT: Array[Color] = [Color("#ff4fb8"), Color("#36dcea"), Color("#ffc83e"), Color("#9a5cff"), Color("#6be874")]

var _udo: Kaempfer
var _figuren: Array[Figur] = []
var _kamera: Camera3D
var _buehne := Node3D.new()
var _nebel: MultiMesh
var _farbe: ColorRect
var _maschine := Vector3.ZERO
var _teil := 0


static func neu(udo: Kaempfer) -> Uebergang:
	var u := Uebergang.new()
	u.kennung = "trip"
	u._udo = udo
	return u


func _spiele() -> void:
	var z := Spiel.zone
	_maschine = (z.get("nebel") as Node3D).global_position
	z.add_child(_buehne)
	Spiel.fistus.sicht.visible = false
	_udo.visible = false
	var d := _stelle("udo", _maschine + Vector3(-3.0, 0, -0.1), -PI / 2.0)
	d.grundhaltung = "robben"
	var f := _stelle("fistus", _maschine + Vector3(0.5, 0, -2.6), PI * 0.90)
	Aussehen.wende_an(f)
	Aussehen.joint(f, true)
	_kamera = Camera3D.new()
	_buehne.add_child(_kamera)
	_kamera.make_current()
	_baue_schwaden()
	_farbe = ColorRect.new()
	_farbe.set_anchors_preset(Control.PRESET_FULL_RECT)
	_farbe.color = Color(1.0, 0.4, 0.8, 0.0)
	flaeche.add_child(_farbe)
	flaeche.move_child(_farbe, 0)
	# Der echte Udo ist versteckt, sein letzter Satz verschwindet mit ihm
	z.anzeige.blasen.leere()
	var mund := Mund.new()
	mund.figur = d
	_buehne.add_child(mund)
	Ereignisse.sprechblase.emit(mund, Texte.text("ingo.trip"), 0.0)
	_schritt(0.0)


func _stelle(modell: String, ort: Vector3, dreh: float) -> Figur:
	var f := Figur.spielfigur(modell)
	f.process_mode = Node.PROCESS_MODE_ALWAYS
	f.position = ort
	f.rotation.y = dreh
	_buehne.add_child(f)
	_figuren.append(f)
	return f


func _baue_schwaden() -> void:
	var k := SphereMesh.new()
	k.radius = 0.5
	k.height = 1.0
	k.radial_segments = 14
	k.rings = 7
	var s := ShaderMaterial.new()
	s.shader = load("res://shader/schwaden.gdshader")
	k.material = s
	_nebel = MultiMesh.new()
	_nebel.transform_format = MultiMesh.TRANSFORM_3D
	_nebel.use_colors = true
	_nebel.mesh = k
	_nebel.instance_count = SCHWADEN
	for i in SCHWADEN:
		_nebel.set_instance_color(i, Color(BUNT[i % BUNT.size()], 0.62))
	var m := MultiMeshInstance3D.new()
	m.multimesh = _nebel
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_buehne.add_child(m)


func _schritt(delta: float) -> void:
	var d := _figuren[0]
	if _teil == 0:
		# Er zieht sich in Rucken voran
		var t := clampf(zeit / KIPPT_AB, 0.0, 1.0)
		var ruck := t + 0.035 * sin(zeit * TAU / 0.6)
		d.position.x = _maschine.x - lerpf(3.0, 0.98, ruck)
		if zeit >= KIPPT_AB:
			_teil = 1
			d.position = _maschine + Vector3(-0.52, 0, -0.05)
			d.grundhaltung = "knien"
			d.loese()
			d.spiele("vorrat_kippen", ATMET_AB - KIPPT_AB + 0.1)
			d.in_hand(Buehnenteile.beutel(), "Right", 0.24, true)
			Ton.spiele("nebelmaschine", _maschine)
	elif _teil == 1 and zeit >= ATMET_AB:
		_teil = 2
		for f in _figuren:
			f.loese()
			f.grundhaltung = "stehen"
			f.spiele("einatmen", 1.5)
		d.in_hand(null, "Right")
		var platz := _maschine + Vector3(-1.5, 0, -0.9)
		d.position = platz + Vector3(0.62, 0, 0)
		d.rotation.y = PI + 0.25
		_figuren[1].position = platz - Vector3(0.62, 0, 0)
		_figuren[1].rotation.y = PI - 0.25
		Ton.stimme(null, "luftholen")
		Ton.stimme(_udo, "luftholen")
	for f in _figuren:
		f.laufe(0.0)
	_fahre()
	_wehe()
	_farbe.color.a = smoothstep(ATMET_AB + 0.6, _dauer(), zeit) * 0.85
	if zeit >= _dauer():
		ende()


func _dauer() -> float:
	return Werte.zahl("bosse", "trip.uebergang")


## Der Lautsprecherturm steht rechts von der Kamera, und Fistus schaut rechts von Udo zu: Dessen Blase soll ihn nicht verdecken.
func _fahre() -> void:
	match _teil:
		0:
			var t := smoothstep(0.0, KIPPT_AB, zeit)
			_kamera.fov = 46.0
			_kamera.look_at_from_position(_maschine + Vector3(lerpf(-1.2, 0.0, t), 0.72, 2.6), _maschine + Vector3(lerpf(-1.8, -0.37, t), 0.6, -0.2))
		1:
			_kamera.fov = 38.0
			_kamera.look_at_from_position(_maschine + Vector3(0.45, 1.1, 2.85 - (zeit - KIPPT_AB) * 0.1), _maschine + Vector3(0.04, 0.93, -0.25))
		2:
			_kamera.fov = 44.0 - (zeit - ATMET_AB) * 5.0
			_kamera.look_at_from_position(_maschine + Vector3(-1.5, 1.35, 1.75), _maschine + Vector3(-1.5, 1.36, -0.9))


## Bunte Schwaden quellen aus der Maschine und füllen langsam das Bild
func _wehe() -> void:
	var ab := KIPPT_AB + 0.45
	for i in SCHWADEN:
		var alter := (zeit - ab - i * 0.075)
		if alter <= 0.0:
			_nebel.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3.ONE * 0.0001), _maschine))
			continue
		var t := 1.0 - exp(-alter * 0.9)
		var w := i * 2.4
		var g := 0.15 + t * 1.15
		_nebel.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3(g, g * 0.72, g)), _maschine + Vector3(cos(w) * t * 1.9 - t * 1.1, 0.35 + t * (0.7 + (i % 5) * 0.30), sin(w) * t * 1.0 - t * 0.9)))


func _ergebnis() -> void:
	_buehne.queue_free()
	Spiel.fistus.sicht.visible = true
	_udo.visible = true
	# Beide stehen sich danach in der Mitte gegenüber
	Spiel.fistus.global_position = Vector3(0, _maschine.y + 0.02, -13.6)
	Spiel.fistus.velocity = Vector3.ZERO
	Spiel.fistus.schaue_an(Vector3(0, _maschine.y + 1.5, -17.0))
	Spiel.fistus.reset_physics_interpolation()
	Spiel.fistus.kamera.make_current()
	Spiel.koerper.leben = minf(Spiel.koerper.leben + Werte.zahl("bosse", "trip.erholung"), Werte.zahl("fistus", "leben.start"))


## Spricht mit Udos Stimme, wo gerade der Kopf der Figur ist
class Mund extends Node3D:
	var stimme := "ingo"
	var figur: Figur

	func _init() -> void:
		process_mode = Node.PROCESS_MODE_ALWAYS

	func _process(_delta: float) -> void:
		global_position = kopf()

	func kopf() -> Vector3:
		var s := figur.skelett
		return s.global_transform * s.get_bone_global_pose(s.find_bone("Head")).origin + Vector3.UP * 0.35


func naechstes_ziel() -> Dictionary:
	return {"name": "Übergang in den Trip"}
