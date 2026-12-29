class_name Lichtspiel
extends Node3D
## Alles Licht, das sich über der Tanzfläche bewegt: Punkte der Discokugel, Laser, Lichtkegel, Farbstrahler und die
## Leuchtwand hinter dem Pult. Zusammen fünf Netze und drei Strahler ohne Schatten.

const KUGEL := Vector3(0, 5.4, -3)
const PUNKTE := 150
const LASER := 8
## Näher als so viele Meter an der Kamera ist ein Laser unsichtbar, ab LASER_DA ganz da
const LASER_WEG := 1.0
const LASER_DA := 3.0
const SPALTEN := 30
const ZEILEN := 9
const PUNKTTAKT := 1.0 / 24.0
const TOENE: Array[Color] = [Color("#fff0d0"), Color("#ff9ad8"), Color("#9ae8ff"), Color("#ffd080")]

## Sekunden Strobo, höchstens drei Blitze je Sekunde
## So weit hinten hängt die Balkenwand der Bühne
var wand_z := -19.62
var strobo := 0.0
## 0 bis 1: So stark schleudert die Discokugel
var schleuder := 0.0

var _uhr := 0.0
var _dreh := 0.0
var _rest := 0.0
var _takt := 0.0
var _schlag := 0.0
var _richtung := PackedVector3Array()
var _flecken: MultiMesh
var _laser: MultiMesh
var _wand: MultiMesh
var _hoehe := PackedFloat32Array()
var _strahler: Array[SpotLight3D] = []
var _kegel: Array[MeshInstance3D] = []


static func neu(bau: Bau) -> Lichtspiel:
	var l := Lichtspiel.new()
	l.name = "Lichtspiel"
	for p: Array in [[0, 7.0], [1, 7.0], [2, 6.0]]:
		var s: Array = ClubKulisse.LEUCHTEN_OBEN[p[0]]
		l._strahler.append(bau.strahler(s[0], s[1], s[2], p[1], 24.0, 12.0))
	return l


static func _stoff(additiv: bool) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.vertex_color_use_as_albedo = true
	m.vertex_color_is_srgb = true
	m.disable_fog = true
	if additiv:
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
		m.cull_mode = BaseMaterial3D.CULL_DISABLED
	return m


func _schwarm(netz: Mesh, zahl: int, stoff: Material) -> MultiMesh:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.mesh = netz
	mm.instance_count = zahl
	var m := MultiMeshInstance3D.new()
	m.multimesh = mm
	m.material_override = stoff
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	m.custom_aabb = AABB(Vector3(-15, 0, -24), Vector3(30, 8, 36))
	add_child(m)
	return mm


func _ready() -> void:
	var z := RandomNumberGenerator.new()
	z.seed = 11
	var platte := QuadMesh.new()
	_flecken = _schwarm(platte, PUNKTE, _stoff(true))
	for i in PUNKTE:
		# Gleichmäßig verteilt, die obere Halbkugel dünner
		var y := lerpf(-0.97, 0.45, pow((i + 0.5) / PUNKTE, 0.9))
		var w := i * 2.39996 + z.randf() * 0.2
		_richtung.append(Vector3(cos(w) * sqrt(1.0 - y * y), y, sin(w) * sqrt(1.0 - y * y)))
		_flecken.set_instance_color(i, TOENE[i % 4].darkened(0.45 + z.randf() * 0.25))
	var strahl := BoxMesh.new()
	strahl.size = Vector3(0.014, 0.014, 1.0)
	# Dicht vor der Kamera wäre der dünne Strahl ein breiter Balken, dort blendet er aus
	var laserstoff := _stoff(true)
	laserstoff.distance_fade_mode = BaseMaterial3D.DISTANCE_FADE_PIXEL_ALPHA
	laserstoff.distance_fade_min_distance = LASER_WEG
	laserstoff.distance_fade_max_distance = LASER_DA
	_laser = _schwarm(strahl, LASER, laserstoff)
	for i in LASER:
		_laser.set_instance_color(i, Color("#3fff9a") if i % 2 == 0 else Color("#ff4fb4"))
	var kachel := BoxMesh.new()
	kachel.size = Vector3(0.43, 0.25, 0.05)
	_wand = _schwarm(kachel, SPALTEN * ZEILEN, _stoff(false))
	_hoehe.resize(SPALTEN)
	for i in SPALTEN * ZEILEN:
		_wand.set_instance_transform(i, Transform3D(Basis(), Vector3(-7.1 + (i % SPALTEN) * 0.49, 1.2 + (i / SPALTEN) * 0.30, wand_z)))
	for i in 4:
		var s: Array = ClubKulisse.LEUCHTEN_OBEN[i]
		_kegel.append(_baue_kegel(s[0], s[1], s[2]))
	_setze_wand()
	_setze_punkte()
	_setze_laser()


func _baue_kegel(von: Vector3, nach: Vector3, ton: Color) -> MeshInstance3D:
	var c := CylinderMesh.new()
	c.top_radius = 0.12
	c.bottom_radius = 1.5
	c.height = 1.0
	c.radial_segments = 14
	c.rings = 1
	c.cap_top = false
	c.cap_bottom = false
	var m := MeshInstance3D.new()
	m.mesh = c
	var s := ShaderMaterial.new()
	s.shader = load("res://shader/lichtkegel.gdshader")
	m.material_override = s
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(m)
	m.set_instance_shader_parameter("farbe", ton)
	_richte_kegel(m, von, nach)
	return m


## Steht still und zeigt immer auf dieselbe Stelle
func fester_kegel(von: Vector3, nach: Vector3, ton: Color) -> void:
	_baue_kegel(von, nach, ton)


func _richte_kegel(m: MeshInstance3D, von: Vector3, nach: Vector3) -> void:
	var y := von - nach
	var x := y.cross(Vector3.FORWARD).normalized()
	m.transform = Transform3D(Basis(x, y, x.cross(y).normalized()), (von + nach) / 2.0)


func _process(delta: float) -> void:
	_uhr += delta
	_dreh += delta * (0.5 + schleuder * 9.0)
	strobo = maxf(strobo - delta, 0.0)
	_schlag = maxf(_schlag - delta * 3.0, 0.0)
	_takt -= delta
	if _takt <= 0.0:
		_takt = 0.47
		_schlag = 1.0
	_rest -= delta
	if _rest > 0.0:
		return
	_rest = PUNKTTAKT
	_setze_punkte()
	_setze_laser()
	_setze_wand()
	for i in _kegel.size():
		var s: Array = ClubKulisse.LEUCHTEN_OBEN[i]
		var nach: Vector3 = s[1] + Vector3(sin(_uhr * 0.7 + i * 1.9) * 2.6, 0, cos(_uhr * 0.55 + i * 2.3) * 2.2)
		_richte_kegel(_kegel[i], s[0], nach)
		if i < _strahler.size() and is_instance_valid(_strahler[i]):
			_strahler[i].look_at(nach)
			_strahler[i].light_energy = 5.0 + _schlag * 4.0 if strobo <= 0.0 else (26.0 if fmod(strobo, 0.36) < 0.09 else 0.0)


func _setze_punkte() -> void:
	var dreh := Basis(Vector3.UP, _dreh)
	for i in PUNKTE:
		var d := dreh * _richtung[i]
		var t := 99.0
		var n := Vector3.UP
		# Boden oder Decke, dann die Seiten, dann vorn oder hinten: Die nächste Fläche in dieser Richtung zählt
		if absf(d.y) > 0.001:
			t = ((0.045 if d.y < 0.0 else 6.85) - KUGEL.y) / d.y
			n = Vector3.UP if d.y < 0.0 else Vector3.DOWN
		if absf(d.x) > 0.001:
			var hier := (14.6 * signf(d.x) - KUGEL.x) / d.x
			if hier < t:
				t = hier
				n = Vector3.RIGHT if d.x < 0.0 else Vector3.LEFT
		if absf(d.z) > 0.001:
			var hier := ((-11.7 if d.z < 0.0 else 11.6) - KUGEL.z) / d.z
			if hier < t:
				t = hier
				n = Vector3.BACK if d.z < 0.0 else Vector3.FORWARD
		var oben := _bis_empore(KUGEL, d)
		if oben < t:
			t = oben
			n = Vector3.UP
		var g := 0.035 + t * 0.013
		var o := KUGEL + d * t
		var x := n.cross(Vector3.FORWARD if absf(n.z) < 0.5 else Vector3.UP).normalized()
		_flecken.set_instance_transform(i, Transform3D(Basis(x * g * 1.5, n.cross(x) * g, n), o + n * 0.03))


## Wie weit es auf diesem Weg bis zum Boden der Empore ist, INF heißt: vorbei
static func _bis_empore(von: Vector3, d: Vector3) -> float:
	if d.y >= -0.001 or von.y < ClubAnbauten.OBEN:
		return INF
	var t := (ClubAnbauten.OBEN + 0.03 - von.y) / d.y
	var o := von + d * t
	return t if ClubAnbauten.in_flaeche(o, ClubAnbauten.WEST) or ClubAnbauten.in_flaeche(o, ClubAnbauten.SUED) else INF


func _setze_laser() -> void:
	for i in LASER:
		var von := Vector3(-3.5 + (i % 4) * 2.33, 6.3, -12.2) if i < 4 else Vector3(-6.3 if i % 2 else 6.3, 5.8, -8.2)
		var w := sin(_uhr * 0.9 + (i % 4) * 0.35) * 0.75 + (i % 4 - 1.5) * 0.18
		var d := Vector3(sin(w), -0.12 - 0.26 * absf(sin(_uhr * 0.6 + i)), cos(w)).normalized()
		var lang := 26.0
		if d.y < 0.0:
			lang = minf(lang, (von.y - 0.03) / -d.y)
		# Kein Strahl leuchtet durch die Wände des Saals
		lang = minf(lang, (11.9 - von.z) / d.z)
		if absf(d.x) > 0.01:
			lang = minf(lang, (14.8 - von.x * signf(d.x)) / absf(d.x))
		lang = minf(lang, _bis_empore(von, d))
		var x := d.cross(Vector3.UP).normalized()
		_laser.set_instance_transform(i, Transform3D(Basis(x, x.cross(d), d * lang), von + d * lang / 2.0))


## Balken wie an einer alten Anlage, die Wand steht nie still
func _setze_wand() -> void:
	for s in SPALTEN:
		var neu_ := 0.25 + 0.35 * absf(sin(_uhr * 2.1 + s * 0.8)) + 0.4 * _schlag * absf(sin(s * 1.7 + floorf(_uhr / 0.47)))
		_hoehe[s] = lerpf(_hoehe[s], neu_, 0.35)
		for z in ZEILEN:
			var an := float(z) / ZEILEN < _hoehe[s]
			var ton := Color("#ff3f9e").lerp(Color("#ffb03a"), float(z) / ZEILEN)
			_wand.set_instance_color(z * SPALTEN + s, ton if an else Color(0.05, 0.025, 0.07))
