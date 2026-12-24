class_name Titelraum
extends Node3D
## Hinter dem Hauptmenü: Fistus auf dem Sofa in der Ecke, vor ihm der volle Tisch, dahinter tanzt der Club.
## Eigene kleine Kulisse ohne Kollision, sie braucht keine laufende Zone.

const AUGE := Vector3(-0.25, 1.38, 3.05)
const ZIEL := Vector3(-0.18, 1.02, 0)

var _uhr := 0.0
var _kamera: Camera3D
var _kugel: Node3D
var _fistus: Figur
var _laser: Array[MeshInstance3D] = []
var _farben: Array[OmniLight3D] = []


func _ready() -> void:
	_umgebung()
	Kulisse.haenge_an(self, Kulisse.hole("titel_raum", 12, _baue_raum))
	Kulisse.haenge_an(self, Kulisse.hole("titel_tisch", 5, _baue_tisch), true)
	_kugel = Node3D.new()
	_kugel.position = Vector3(-0.75, 3.0, -5.2)
	add_child(_kugel)
	Kulisse.haenge_an(_kugel, Kulisse.hole("titel_kugel", 3, _baue_kugel))
	var sofa := Node3D.new()
	sofa.position = Vector3(1.05, 0, -0.35)
	add_child(sofa)
	Kulisse.haenge_an(sofa, Kulisse.hole("titel_sofa", 4, _baue_sofa), true)
	var menge := Menge.neu(46, [Rect2(-8, -9.5, 14.5, 6.2)], Vector3(-1, 0, -14))
	add_child(menge)
	_fistus = Figur.spielfigur("fistus")
	_fistus.position = Vector3(0.9, 0.02, -0.12)
	_fistus.rotation.y = PI - 0.16
	add_child(_fistus)
	Aussehen.wende_an(_fistus, 2, [])
	_fistus.grundhaltung = "sitzen"
	for i in 6:
		var m := MeshInstance3D.new()
		var z := BoxMesh.new()
		z.size = Vector3(0.022, 0.022, 14)
		var s := StandardMaterial3D.new()
		s.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		s.albedo_color = [Color("#ff4fb4"), Color("#4fd8ff"), Color("#5fe08a")][i % 3] * 1.3
		s.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
		s.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		z.material = s
		m.mesh = z
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(m)
		_laser.append(m)
	_kamera = Camera3D.new()
	_kamera.fov = 42.0
	_kamera.current = true
	add_child(_kamera)
	_bewege(0.0)


func _umgebung() -> void:
	var u := WorldEnvironment.new()
	var e := Environment.new()
	e.background_mode = Environment.BG_COLOR
	e.background_color = Color("#120a1c")
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color("#8a6a8c")
	e.ambient_light_energy = 0.42
	e.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	e.tonemap_white = 3.0
	e.glow_enabled = true
	e.glow_intensity = 0.7
	e.glow_bloom = 0.05
	e.glow_hdr_threshold = 1.0
	e.fog_enabled = true
	e.fog_light_color = Color("#4a1f4a")
	e.fog_density = 0.045
	e.ssao_enabled = Einstellungen.werte.grafikstufe != "niedrig"
	u.environment = e
	add_child(u)
	var warm := SpotLight3D.new()
	warm.light_color = Color("#ffc98a")
	warm.light_energy = 9.0
	warm.spot_range = 9.0
	warm.spot_angle = 38.0
	warm.shadow_enabled = true
	add_child(warm)
	warm.look_at_from_position(Vector3(2.7, 3.1, 2.6), Vector3(0.6, 0.7, 0.1), Vector3.UP)
	for p: Array in [[Vector3(-1.6, 2.3, -1.2), Color("#ff4fb4"), 3.2, 4.5], [Vector3(2.6, 1.9, -1.0), Color("#ff9a4a"), 2.6, 4.0], [Vector3(-4, 3.0, -6), Color("#4fb8ff"), 5.0, 7.5], [Vector3(2.6, 3.0, -7), Color("#ff4fb4"), 5.0, 7.5], [Vector3(-0.8, 1.6, 2.3), Color("#ffb070"), 0.9, 3.0]]:
		var o := OmniLight3D.new()
		o.position = p[0]
		o.light_color = p[1]
		o.light_energy = p[2]
		o.omni_range = p[3]
		add_child(o)
		_farben.append(o)


func _baue_raum(k: Kulisse) -> void:
	k.dielen(Rect2(-9, -11, 18, 15), 0.0, Color("#5c3a30"))
	k.muell(Rect2(-4, -3, 8, 4), 60, 0.005)
	k.stelle(Vector3(0, 0, -11))
	k.quader(Vector3(0, 0, -0.3), Vector3(20, 6, 0.4), Color("#2c1c2c"))
	k.mauer(Vector2(-9, 0), Vector2(9, 5.5), Color("#6a3c38"))
	k.stelle(Vector3.ZERO)
	# Bühne mit Leuchtwand ganz hinten
	k.quader(Vector3(-1, 0, -10.2), Vector3(9, 0.9, 1.4), Color("#2a2030"))
	k.stoff = "hell"
	for x in 22:
		var hoch := 2 + int(absf(sin(x * 1.7)) * 6.0)
		for y in 8:
			k.feld(Vector2(-4.7 + x * 0.35, 1.2 + y * 0.24), Vector2(0.3, 0.19), -10.7, Color("#ff5fae").lerp(Color("#ffc060"), y / 7.0) if y < hoch else Color("#2a1430"))
	k.stoff = "matt"
	for x: float in [-6.4, 4.5]:
		for i in 3:
			k.box(Vector3(x, 0.0 + i * 1.05, -9.8), Vector3(1.2, 1.0, 0.9), Color("#24202c"), Color("#ff8ac8"), 2)
	k.quader(Vector3(-0.9, 0.9, -9.7), Vector3(2.4, 0.9, 0.7), Color("#4a2f4a"))
	k.traverse(Vector3(-8, 4.4, -7.5), Vector3(8, 4.4, -7.5), 0.35)
	k.traverse(Vector3(-8, 4.6, -3.5), Vector3(8, 4.6, -3.5), 0.35)
	for i in 6:
		k.scheinwerfer(Vector3(-6.5 + i * 2.6, 4.2, -7.4), Vector3(-1 + (i - 2.5), 0, -4), [Color("#ff6ac0"), Color("#6ad0ff"), Color("#ffc060")][i % 3], 1.2)
	k.lichterkette(Vector3(-5, 3.6, -3.4), Vector3(0.6, 3.3, -1.6), 0.6, [Color("#ffd28a"), Color("#ff9ac8"), Color("#9ad8ff")], 0.3)
	k.lichterkette(Vector3(0.6, 3.3, -1.6), Vector3(4.5, 3.1, -1.2), 0.5, [Color("#ffd28a"), Color("#ffb060")], 0.3)
	# Ecke hinter dem Sofa
	k.stelle(Vector3(2.7, 0, -1.35), -14)
	k.quader(Vector3(0.2, 0, -0.16), Vector3(3.2, 3.4, 0.16), Color("#3a2024"))
	k.taefelung(-1.4, 1.8, 1.05, Color("#6a4030"))
	k.mauer(Vector2(-1.4, 1.1), Vector2(1.8, 3.3), Color("#8a4a3c"))
	k.stelle(Vector3(2.7, 0, -1.35) + Vector3(0, 0, 0.055).rotated(Vector3.UP, deg_to_rad(-14)), -14)
	k.plakat(Vector2(-0.75, 1.95), Vector2(0.6, 0.85), Color("#d8b03a"), Color("#a02848"), 1, 4)
	k.rahmen(Vector2(0.2, 2.2), Vector2(0.5, 0.6), Color("#c08a3a"), Color("#4a2a5a"), -6)
	k.plakat(Vector2(0.95, 1.8), Vector2(0.55, 0.75), Color("#2f8a94"), Color("#f0c040"), 2, -5)
	k.stelle(Vector3.ZERO)
	# Stehlampe
	k.drehteil(Vector3(2.35, 0, -0.75), [[0.0, 0.17], [0.03, 0.17], [0.05, 0.03]], Color("#8a6a3a"), 9)
	k.rohr(Vector3(2.35, 0, -0.75), Vector3(2.35, 1.6, -0.75), 0.018, Color("#a8803a"), 6)
	k.stoff = "hell"
	k.drehteil(Vector3(2.35, 1.5, -0.75), [[0.0, 0.25], [0.3, 0.15]], Color("#ffcf80"), 10)
	k.stoff = "matt"


func _baue_sofa(k: Kulisse) -> void:
	var stoff := Color("#7a3f58")
	k.quader(Vector3(0, 0.08, 0), Vector3(2.1, 0.24, 0.9), stoff.darkened(0.3))
	k.quader(Vector3(0, 0.3, -0.42), Vector3(2.1, 0.68, 0.24), stoff, 0.06)
	for x: float in [-1.0, 1.0]:
		k.quader(Vector3(x * 1.06, 0.06, 0), Vector3(0.24, 0.6, 0.98), stoff.darkened(0.12), 0.05)
		for z: float in [-0.4, 0.4]:
			k.quader(Vector3(x * 0.95, 0, z), Vector3(0.09, 0.09, 0.09), Color("#3a2418"))
		k.quader(Vector3(x * 0.48, 0.31, 0.06), Vector3(0.93, 0.17, 0.8), k.schwanke(stoff.lightened(0.08), 0.06), 0.05)
		k.quader(Vector3(x * 0.48, 0.48, -0.27), Vector3(0.9, 0.46, 0.16), k.schwanke(stoff.lightened(0.05), 0.06), 0.05, x * 2.0)
	k.lache(Vector3(-0.62, 0.482, 0.12), 0.13, Color("#4a2434"))
	k.stelle(Vector3(0.78, 0.48, -0.05), 24, -28)
	k.quader(Vector3.ZERO, Vector3(0.42, 0.4, 0.12), Color("#d8a03a"), 0.05)
	k.stelle(Vector3(-0.8, 0.48, 0.05), 100, 0, 88)
	k.flasche(Vector3.ZERO, 0.28, 0.038, Color("#3a6a34"))
	k.stelle(Vector3.ZERO)


func _baue_tisch(k: Kulisse) -> void:
	k.stelle(Vector3(0.35, 0, 1.45), 5)
	k.quader(Vector3(0, 0.50, 0), Vector3(2.5, 0.06, 0.85), Color("#8a5a36"), 0.012)
	for i in 5:
		k.quader(Vector3(0, 0.545, -0.34 + i * 0.17), Vector3(2.46, 0.022, 0.16), k.schwanke(Color("#9a663e"), 0.12))
	for x: float in [-1.1, 1.1]:
		for z: float in [-0.33, 0.33]:
			k.quader(Vector3(x, 0, z), Vector3(0.08, 0.5, 0.08), Color("#6a4028"))
	var y := 0.567
	for f: Array in [[-1.02, -0.18, 0.31, "#4a2a16"], [-0.86, -0.26, 0.29, "#2f6a34"], [-0.55, -0.3, 0.33, "#c8d8d8"], [0.98, -0.2, 0.31, "#3a6a30"], [1.12, 0.02, 0.29, "#4a2a16"], [0.8, -0.3, 0.27, "#6a4a1c"]]:
		k.flasche(Vector3(f[0], y, f[1]), f[2], 0.042, Color(f[3]), Color("#e0d4b0"), 9)
	for i in 6:
		k.drehteil(Vector3(-0.72 + 0.004 * (i % 2), y + i * 0.022, -0.06), [[0.0, 0.034], [0.09, 0.046]], Color("#c8282e"), 9)
	k.becher(Vector3(-0.3, y, -0.22))
	k.becher(Vector3(0.52, y + 0.035, 0.1), Color("#c4262c"), true, 40)
	k.lache(Vector3(0.38, y + 0.002, 0.16), 0.13, Color("#c88a2e"))
	k.dose(Vector3(-0.98, y, 0.16), Color("#3a5fb0"))
	k.dose(Vector3(0.16, y + 0.03, -0.24), Color("#c8a02e"), true, 70)
	k.dose(Vector3(1.05, y, 0.24), Color("#2f8a5a"))
	k.teller(Vector3(-0.42, y, 0.14), 0.16)
	k.vieleck(PackedVector2Array([Vector2(-0.02, 0.1), Vector2(-0.14, -0.06), Vector2(0.09, -0.09)]), 0.02, Color("#e0a83a"), k.lage * Transform3D(Basis(Vector3.RIGHT, -PI / 2.0), Vector3(-0.42, y + 0.01, 0.14)))
	# Aschenbecher mit Kippen
	k.drehteil(Vector3(0.02, y, 0.1), [[0.0, 0.075], [0.034, 0.095], [0.034, 0.075], [0.012, 0.06]], Color("#30303a"), 10)
	for i in 9:
		var w := i * 0.7
		k.rohr(Vector3(0.02 + cos(w) * 0.02, y + 0.018, 0.1 + sin(w) * 0.02), Vector3(0.02 + cos(w) * 0.088, y + 0.046, 0.1 + sin(w) * 0.088), 0.006, Color("#e8dcc0"), 5)
	k.muell(Rect2(-1.1, -0.35, 2.2, 0.7), 26, y)
	k.stelle(Vector3.ZERO)
	for f: Array in [[Vector3(-0.55, 0, 0.65), 0], [Vector3(1.75, 0, 0.75), 1]]:
		k.flasche(f[0], 0.3, 0.042, Color("#3a5a2c"), Color("#d8c890"), 8)


func _baue_kugel(k: Kulisse) -> void:
	k.rohr(Vector3(0, 0.3, 0), Vector3(0, 3, 0), 0.02, Color("#8a8a98"), 5)
	for i in 9:
		var a := PI * i / 9.0 - PI / 2.0
		var e := PI * (i + 1) / 9.0 - PI / 2.0
		for j in 16:
			var w := TAU * j / 16.0
			var v := TAU * (j + 0.88) / 16.0
			k.stoff = "hell" if (i * 7 + j * 5) % 6 == 0 else "matt"
			var ton: Color = [Color("#fff0ff"), Color("#ff9ad8"), Color("#9ae8ff")][(i + j) % 3] if k.stoff == "hell" else k.schwanke(Color("#9aa0b8"), 0.25)
			var p := func(h: float, r: float) -> Vector3: return Vector3(cos(h) * cos(r), sin(h), cos(h) * sin(r)) * 0.42
			k.viereck(p.call(a, w), p.call(e, w), p.call(e, v), p.call(a, v), ton)
	k.stoff = "matt"


func _process(delta: float) -> void:
	_bewege(delta)


func _bewege(delta: float) -> void:
	_uhr += delta
	_fistus.laufe(0.0)
	_kugel.rotation.y = _uhr * 0.4
	for i in _laser.size():
		var von := Vector3(-0.75 + (i - 2.5) * 0.3, 3.9, -7.2)
		var nach := Vector3(sin(_uhr * 0.5 + i * 1.3) * 7.0, 1.6 + sin(_uhr * 0.8 + i) * 1.6, 1.0)
		_laser[i].look_at_from_position(von + (nach - von).normalized() * 7.0, nach + (nach - von), Vector3.UP)
	for i in [2, 3]:
		_farben[i].light_energy = 3.5 + 3.0 * pow(maxf(sin(_uhr * 4.1 + i * PI), 0.0), 3.0)
	# Ruhige Kamera, die leicht schwankt wie er
	_kamera.look_at_from_position(AUGE + Vector3(sin(_uhr * 0.31) * 0.09, sin(_uhr * 0.43) * 0.03, 0), ZIEL, Vector3.UP.rotated(Vector3.BACK, sin(_uhr * 0.27) * 0.012))
