class_name Schauding
extends Node3D
## Was Fistus isst, trinkt und raucht, fein genug für die Nähe: Füllstand, Bisse, Glut und Rauch im Glas.
## Ursprung ist der Boden der Sache, +y zeigt zur Öffnung oder zum Mundstück. griff ist die Höhe, an der die Hand zupackt.

const ALLE: Array[String] = ["flasche_gruen", "flasche_braun", "flasche_radler", "flasche_alkoholfrei", "schnaps", "gin", "einmachglas", "dose", "becher", "rest", "hugo", "joint",
	"zigarette", "tuetchen", "pilz", "pille", "pizza", "doener", "pommes", "bratwurst", "sockengurke", "keule", "trittburger", "fischbroetchen", "mettigel", "kippentorte", "shake", "humpen", "bong", "ballbecher"]
const HILFEN: Array[String] = ["feuerzeug", "schein", "fritten"]
const BIER := Color("#e08a12")
const SCHAUM := Color("#ffe6ae")

var art := ""
## Höhe der Öffnung, die am Mund sitzt
var hoch := 0.26
var griff := 0.09
## Halbe Dicke an der Griffstelle
var dick := 0.034
var fuellung := 1.0
var bisse := 0
var glut := 0.0
var trueb := 0.0

var _saft: ShaderMaterial
var _essen: ShaderMaterial
var _glas: ShaderMaterial
var _glutstoff: StandardMaterial3D
var _rand := PackedVector3Array()
var _schwapp := Vector2.ZERO
var _schwapp_tempo := Vector2.ZERO
var _ort_alt := Vector3.INF
var _tempo_alt := Vector3.ZERO
var _teile := {}
var _biss_orte := []


## Kennt diese Sache ein Schaustück?
static func kennt(name_: String) -> bool:
	return name_ in ALLE


static func neu(name_: String) -> Schauding:
	var s := Schauding.new()
	s.art = name_
	s._baue()
	return s


# --- Bau ---------------------------------------------------------------------

func _haenge(name_: String, macht: Callable, eigene := {}) -> Array[MeshInstance3D]:
	var netze: Dictionary = Kulisse.hole("schau_" + name_, 7, macht)
	var liste: Array[MeshInstance3D] = []
	for s: String in netze:
		var m := MeshInstance3D.new()
		m.mesh = netze[s]
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		m.material_override = eigene[s] if eigene.has(s) else (_glasstoff() if s == "glas" else Materialien.hole("Leuchten" if s == "hell" else "Farbe"))
		add_child(m)
		liste.append(m)
	return liste


func _glasstoff() -> ShaderMaterial:
	if _glas == null:
		_glas = _shader("res://shader/schauglas.gdshader")
	return _glas


static func _shader(pfad: String) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = load(pfad)
	return m


## Inhalt eines Gefäßes als Drehkörper. profil: [Höhe, Halbmesser]
func _fuelle(name_: String, profil: Array, ton: Color, oben: Color, schaum := 0.0, sprudel := 0.0, eckig := Vector2.ZERO) -> void:
	_saft = _shader("res://shader/schaufluessig.gdshader")
	_saft.set_shader_parameter("ton", ton)
	_saft.set_shader_parameter("oben", oben)
	_saft.set_shader_parameter("schaum", schaum)
	_saft.set_shader_parameter("sprudel", sprudel)
	_haenge(name_ + "_saft", func(k: Kulisse) -> void:
		k.streuung = 0.0
		if eckig == Vector2.ZERO:
			k.drehteil(Vector3.ZERO, profil, Color.WHITE, 12)
		else:
			var ringe := profil.map(func(p: Array) -> Array: return k._achteck(eckig.x * p[1], eckig.y * p[1], 0.006 * p[1], p[0]))
			k._ringe(Vector3.ZERO, Basis.IDENTITY, ringe, Color.WHITE), {"matt": _saft})
	for p: Array in profil:
		for i in 8:
			var w := TAU * i / 8.0
			_rand.append(Vector3(cos(w) * p[1] * (eckig.x if eckig.x > 0.0 else 1.0), p[0], sin(w) * p[1] * (eckig.y if eckig.y > 0.0 else 1.0)))


func _baue() -> void:
	match art:
		"flasche_gruen": _bierflasche(Color("#2f8a3a"), BIER, Color("#efe3c2"), Color("#b3261e"))
		"flasche_braun": _bierflasche(Color("#8a4a18"), BIER, Color("#e8c24a"), Color("#26456e"))
		"flasche_radler": _bierflasche(Color("#c9a23a"), Color("#f0c838"), Color("#f7f0d0"), Color("#5a9a2a"))
		"flasche_alkoholfrei": _bierflasche(Color("#3a78c0"), Color("#d8a040"), Color("#e8eef4"), Color("#2a5aa8"))
		"schnaps": _schnapsflasche()
		"gin": _ginflasche()
		"einmachglas": _einmachglas()
		"dose": _dose()
		"becher", "rest": _becher(art == "rest")
		"ballbecher":
			_becher(false)
			_haenge_ball()
		"hugo": _hugo()
		"humpen": _humpen()
		"shake": _shake()
		"joint": _stange(true)
		"zigarette": _stange(false)
		"tuetchen": _pulver()
		"pilz": _pilz()
		"pille": _pille()
		"pizza": _pizza()
		"doener": _doener()
		"bratwurst": _wurst()
		"pommes": _pommes()
		"sockengurke", "keule", "trittburger", "fischbroetchen", "mettigel", "kippentorte": _gericht()
		"bong": _bong()
		"feuerzeug": _feuerzeug()
		"schein": _schein()
		"fritten": _fritten()


## Schlanke Flasche mit langem Hals, rundem Etikett und Kronkorkenrand
func _bierflasche(glas: Color, saft: Color, etikett: Color, zeichen: Color) -> void:
	hoch = 0.265
	griff = 0.042
	_haenge(art, func(k: Kulisse) -> void:
		k.streuung = 0.02
		k.stoff = "glas"
		k.drehteil(Vector3.ZERO, [[0.0, 0.029], [0.006, 0.034], [0.145, 0.034], [0.170, 0.027], [0.190, 0.0165], [0.250, 0.0135], [0.252, 0.0165], [0.262, 0.0165], [0.265, 0.013]], glas, 12)
		k.stoff = "matt"
		k.belag = Kulisse.PUTZ
		# Etikett rundum mit Band, vorn und hinten ein Feld mit Stern
		k.drehteil(Vector3(0, 0.082, 0), [[0.0, 0.0346], [0.060, 0.0346]], etikett, 12)
		k.drehteil(Vector3(0, 0.086, 0), [[0.0, 0.0350], [0.006, 0.0350]], zeichen, 12)
		k.drehteil(Vector3(0, 0.132, 0), [[0.0, 0.0350], [0.006, 0.0350]], zeichen, 12)
		for w in 4:
			k.lage = Transform3D(Basis(Vector3.UP, w * PI / 2.0 + PI / 12.0), Vector3(0, 0.112, 0))
			var rauten := PackedVector2Array([Vector2(-0.017, 0), Vector2(0, -0.019), Vector2(0.017, 0), Vector2(0, 0.019)])
			k.vieleck(rauten, 0.0362, zeichen)
			k.vieleck(PackedVector2Array([Vector2(-0.008, 0), Vector2(0, -0.010), Vector2(0.008, 0), Vector2(0, 0.010)]), 0.0370, etikett.lightened(0.3))
		k.lage = Transform3D.IDENTITY
		k.belag = Kulisse.METALL
		k.drehteil(Vector3(0, 0.205, 0), [[0.0, 0.0166], [0.028, 0.0150]], zeichen.lightened(0.1), 12))
	_fuelle(art, [[0.004, 0.026], [0.010, 0.0305], [0.143, 0.0305], [0.168, 0.0235], [0.188, 0.0135], [0.262, 0.0105]], saft, SCHAUM, 0.012, 1.0)
	_glas.set_shader_parameter("mitte", 0.42)


## Kantige Klarglasflasche mit breiten Schultern, rotem Etikett und kurzem Hals: aus jeder Richtung anders als Bier
func _schnapsflasche() -> void:
	hoch = 0.225
	griff = 0.172
	dick = 0.017
	_haenge(art, func(k: Kulisse) -> void:
		k.streuung = 0.02
		k.stoff = "glas"
		var e := func(x: float, z: float, y: float) -> Array: return k._achteck(x, z, 0.012, y)
		k._ringe(Vector3.ZERO, Basis.IDENTITY, [e.call(0.046, 0.027, 0.0), e.call(0.050, 0.030, 0.006), e.call(0.050, 0.030, 0.128), e.call(0.040, 0.024, 0.146)], Color("#d8f0f4"))
		k.drehteil(Vector3(0, 0.144, 0), [[0.0, 0.021], [0.010, 0.0165], [0.066, 0.0155], [0.068, 0.020], [0.080, 0.020], [0.081, 0.015]], Color("#d8f0f4"), 10)
		k.stoff = "matt"
		k.belag = Kulisse.PUTZ
		for s: float in [1.0, -1.0]:
			k.lage = Transform3D(Basis(Vector3.UP, 0.0 if s > 0.0 else PI), Vector3(0, 0.066, 0))
			k.vieleck(PackedVector2Array([Vector2(-0.040, -0.042), Vector2(0.040, -0.042), Vector2(0.040, 0.042), Vector2(-0.040, 0.042)]), 0.0312, Color("#c2141c"))
			k.vieleck(PackedVector2Array([Vector2(-0.034, -0.036), Vector2(0.034, -0.036), Vector2(0.034, -0.028), Vector2(-0.034, -0.028)]), 0.0318, Color("#f4e6c0"))
			# Grinsender Totenkopf aus Kanten
			k.vieleck(PackedVector2Array([Vector2(-0.018, -0.004), Vector2(-0.010, -0.018), Vector2(0.010, -0.018), Vector2(0.018, -0.004), Vector2(0.016, 0.020), Vector2(0.0, 0.028), Vector2(-0.016, 0.020)]), 0.0320, Color("#f4efe2"))
			for x: float in [-0.007, 0.007]:
				k.vieleck(PackedVector2Array([Vector2(x - 0.004, 0.002), Vector2(x + 0.004, 0.002), Vector2(x + 0.005, 0.011), Vector2(x - 0.005, 0.011)]), 0.0326, Color("#1a0a10"))
			for x in 3:
				k.vieleck(PackedVector2Array([Vector2(-0.0075 + x * 0.006, -0.016), Vector2(-0.0045 + x * 0.006, -0.016), Vector2(-0.0045 + x * 0.006, -0.009), Vector2(-0.0075 + x * 0.006, -0.009)]), 0.0326, Color("#1a0a10"))
		k.lage = Transform3D.IDENTITY
		k.belag = Kulisse.LACK
		k.drehteil(Vector3(0, 0.196, 0), [[0.0, 0.0172], [0.012, 0.0172]], Color("#c2141c"), 10))
	_fuelle(art, [[0.006, 0.92], [0.126, 0.92], [0.142, 0.72], [0.152, 0.40], [0.222, 0.30]], Color("#bfe4f2"), Color("#f2fcff"), 0.0, 0.0, Vector2(0.047, 0.027))
	_glas.set_shader_parameter("mitte", 0.20)


## Bauchige türkise Flasche mit Wacholderzweig und Korken am Band
func _ginflasche() -> void:
	hoch = 0.215
	griff = 0.160
	dick = 0.016
	_haenge(art, func(k: Kulisse) -> void:
		k.streuung = 0.02
		k.stoff = "glas"
		k.drehteil(Vector3.ZERO, [[0.0, 0.040], [0.010, 0.049], [0.060, 0.054], [0.095, 0.050], [0.120, 0.034], [0.135, 0.019], [0.195, 0.0165], [0.197, 0.022], [0.212, 0.022], [0.215, 0.016]], Color("#36b8c4"), 9)
		k.stoff = "matt"
		k.belag = Kulisse.PUTZ
		for s: float in [0.0, PI]:
			k.lage = Transform3D(Basis(Vector3.UP, s + PI / 9.0), Vector3(0, 0.056, 0))
			var oval := PackedVector2Array()
			for i in 10:
				oval.append(Vector2(cos(TAU * i / 10.0) * 0.024, sin(TAU * i / 10.0) * 0.032))
			k.vieleck(oval, 0.0535, Color("#1a2f4a"))
			for i in 3:
				k.vieleck(PackedVector2Array([Vector2(-0.002, -0.022 + i * 0.013), Vector2(0.014, -0.012 + i * 0.013), Vector2(0.002, -0.014 + i * 0.013), Vector2(-0.014, -0.012 + i * 0.013)]), 0.0545, Color("#8fd8a0"))
			k.vieleck(PackedVector2Array([Vector2(-0.006, 0.016), Vector2(0, 0.010), Vector2(0.006, 0.016), Vector2(0, 0.024)]), 0.0545, Color("#e8c860"))
		k.lage = Transform3D.IDENTITY
		k.belag = Kulisse.HOLZ
		k.rohr(Vector3(0.018, 0.182, 0), Vector3(0.034, 0.150, 0.008), 0.0016, Color("#d8c08a"), 4)
		k.drehteil(Vector3(0.034, 0.128, 0.008), [[0.0, 0.009], [0.022, 0.011]], Color("#b98a50"), 7))
	_fuelle(art, [[0.006, 0.037], [0.014, 0.045], [0.060, 0.050], [0.094, 0.046], [0.118, 0.030], [0.134, 0.0155], [0.212, 0.013]], Color("#a8ecee"), Color("#eaffff"))
	_glas.set_shader_parameter("mitte", 0.34)


func _einmachglas() -> void:
	hoch = 0.135
	griff = 0.055
	dick = 0.046
	_haenge(art, func(k: Kulisse) -> void:
		k.streuung = 0.02
		k.stoff = "glas"
		k.drehteil(Vector3.ZERO, [[0.0, 0.042], [0.008, 0.047], [0.100, 0.047], [0.115, 0.040], [0.135, 0.040]], Color("#cfe8d0"), 10)
		k.stoff = "matt"
		k.belag = Kulisse.STOFF
		k.drehteil(Vector3(0, 0.030, 0), [[0.0, 0.0476], [0.045, 0.0476]], Color("#d9c79a"), 10)
		# Handgemaltes Blatt
		for i in 5:
			var w := deg_to_rad(-70.0 + i * 35.0)
			var d := Vector2(sin(w), cos(w))
			var q := Vector2(d.y, -d.x)
			k.lage = Transform3D(Basis(Vector3.UP, PI / 10.0), Vector3(0, 0.044, 0))
			k.vieleck(PackedVector2Array([Vector2.ZERO, d * 0.013 + q * 0.0035, d * (0.024 - absf(i - 2) * 0.003), d * 0.013 - q * 0.0035]), 0.0470, Color("#3f7a2a"))
			k.lage = Transform3D(Basis(Vector3.UP, PI + PI / 10.0), Vector3(0, 0.044, 0))
			k.vieleck(PackedVector2Array([Vector2.ZERO, d * 0.013 + q * 0.0035, d * (0.024 - absf(i - 2) * 0.003), d * 0.013 - q * 0.0035]), 0.0470, Color("#3f7a2a"))
		k.lage = Transform3D.IDENTITY
		k.belag = Kulisse.METALL
		k.drehteil(Vector3(0, 0.116, 0), [[0.0, 0.0415], [0.006, 0.0415]], Color("#b8a870"), 10))
	_fuelle(art, [[0.006, 0.040], [0.012, 0.043], [0.098, 0.043], [0.113, 0.037], [0.134, 0.037]], Color("#6a9a28"), Color("#b8d860"))


func _dose() -> void:
	hoch = 0.124
	griff = 0.030
	dick = 0.033
	_haenge(art, func(k: Kulisse) -> void:
		k.streuung = 0.02
		k.belag = Kulisse.METALL
		k.drehteil(Vector3.ZERO, [[0.0, 0.025], [0.010, 0.0325], [0.106, 0.0325], [0.119, 0.0275]], Color("#2f63c0"), 14)
		k.drehteil(Vector3(0, 0.034, 0), [[0.0, 0.0330], [0.048, 0.0330]], Color("#e6ebf2"), 14)
		k.drehteil(Vector3(0, 0.054, 0), [[0.0, 0.0334], [0.010, 0.0334]], Color("#d8262c"), 14)
		# Deckel mit Rand, Öffnung und Lasche
		k.drehteil(Vector3(0, 0.119, 0), [[0.0, 0.0278], [0.005, 0.0282], [0.0051, 0.0255], [0.002, 0.0250]], Color("#c9ced6"), 14)
		k.belag = Kulisse.STANDARD
		k.matte(Vector3(0, 0.1232, -0.013), Vector2(0.016, 0.014), Color("#140a06"))
		k.belag = Kulisse.METALL
		k.quader(Vector3(0, 0.1225, 0.006), Vector3(0.012, 0.002, 0.020), Color("#e8ecf2"))
		# Kondenswasser
		k.belag = Kulisse.NASS
		for i in 26:
			var w := k.zufall.randf() * TAU
			var y := k.zufall.randf_range(0.014, 0.10)
			k.lage = Transform3D(Basis(Vector3.UP, w), Vector3(0, y, 0))
			k.vieleck(PackedVector2Array([Vector2(-0.0011, 0), Vector2(0, -0.0024), Vector2(0.0011, 0), Vector2(0, 0.0012)]), 0.0338, Color("#dff2ff"))
		k.lage = Transform3D.IDENTITY)
	# Durch das Loch sieht man es stehen
	_fuelle(art, [[0.004, 0.022], [0.012, 0.030], [0.105, 0.030], [0.1185, 0.025]], BIER, SCHAUM, 0.01)


func _becher(kippe: bool) -> void:
	hoch = 0.118
	griff = 0.058
	dick = 0.038
	_haenge("becher", func(k: Kulisse) -> void:
		k.streuung = 0.02
		k.belag = Kulisse.LACK
		var rot := Color("#d0202a")
		var ringe := []
		for p: Array in [[0.0, 0.029], [0.030, 0.0335], [0.032, 0.0345], [0.064, 0.0385], [0.066, 0.0395], [0.112, 0.0450], [0.118, 0.0475]]:
			ringe.append(k._ring_punkte(p[1], p[0], 14))
		k._ringe(Vector3.ZERO, Basis.IDENTITY, ringe, rot, false)
		# Innen weiß, Rand als Wulst
		var innen := [k._ring_punkte(0.0475, 0.118, 14), k._ring_punkte(0.0435, 0.117, 14), k._ring_punkte(0.0275, 0.004, 14)]
		k._ringe(Vector3.ZERO, Basis.IDENTITY, innen, Color("#f4eee6"), false)
		k.drehteil(Vector3(0, 0.0, 0), [[0.0, 0.029], [0.004, 0.0275]], Color("#f4eee6"), 14)
		k.streuung = 0.0)
	_fuelle("becher", [[0.005, 0.0272], [0.112, 0.0425]], BIER if not kippe else Color("#a87830"), SCHAUM if not kippe else Color("#d8c08a"), 0.007 if not kippe else 0.0, 0.0)
	if kippe:
		var k := Sache.hole_netz("kippe")
		k.position = Vector3(-0.004, 0.070, -0.012)
		k.rotation_degrees = Vector3(68, 10, 0)
		k.scale = Vector3.ONE * 1.35
		add_child(k)
		_teile.kippe = k


func _haenge_ball() -> void:
	_teile.ball = _haenge("pingpong", func(k: Kulisse) -> void:
		k.belag = Kulisse.LACK
		k.kugel(Vector3(0.004, 0, 0.002), 0.0185, Color("#fff8ee"), 9))[0]
	(_teile.ball as Node3D).position.y = 0.09


func _hugo() -> void:
	hoch = 0.180
	griff = 0.052
	dick = 0.008
	_haenge(art, func(k: Kulisse) -> void:
		k.streuung = 0.02
		k.stoff = "glas"
		k.drehteil(Vector3.ZERO, [[0.0, 0.034], [0.004, 0.034], [0.009, 0.006], [0.078, 0.005], [0.092, 0.020], [0.112, 0.038], [0.150, 0.041], [0.180, 0.034]], Color("#e6fff2"), 12)
		k.stoff = "matt"
		k.belag = Kulisse.STANDARD
		for i in 4:
			k.lage = Transform3D(Basis.from_euler(Vector3(0.5, i * 1.5, 0.3)), Vector3(0.010 * cos(i * 1.6), 0.168, 0.010 * sin(i * 1.6)))
			k.vieleck(PackedVector2Array([Vector2(-0.007, 0), Vector2(0, -0.012), Vector2(0.007, 0), Vector2(0, 0.016)]), 0.0, Color("#3fae4a"))
			k.vieleck(PackedVector2Array([Vector2(0.007, 0), Vector2(0, 0.012), Vector2(-0.007, 0), Vector2(0, -0.016)]), -0.001, Color("#2f8a3a"))
		k.lage = Transform3D.IDENTITY)
	_fuelle(art, [[0.084, 0.008], [0.094, 0.018], [0.113, 0.0345], [0.150, 0.0375], [0.178, 0.031]], Color("#f2e27a"), Color("#fffbe0"), 0.002, 1.0)
	_glas.set_shader_parameter("mitte", 0.22)


## Glaskrug vom Zapfhahn
func _humpen() -> void:
	hoch = 0.155
	griff = 0.070
	dick = 0.042
	_haenge(art, func(k: Kulisse) -> void:
		k.streuung = 0.02
		k.stoff = "glas"
		k.drehteil(Vector3.ZERO, [[0.0, 0.041], [0.014, 0.043], [0.016, 0.039], [0.140, 0.043], [0.155, 0.044]], Color("#e2d2a4"), 10)
		# Eingepresste Felder
		for i in 10:
			k.lage = Transform3D(Basis(Vector3.UP, TAU * i / 10.0), Vector3(0, 0.055, 0))
			k.vieleck(PackedVector2Array([Vector2(-0.009, -0.022), Vector2(0.009, -0.022), Vector2(0.010, 0.022), Vector2(-0.010, 0.022)]), 0.0405, Color("#c89a48"))
		k.lage = Transform3D.IDENTITY)
	_fuelle(art, [[0.015, 0.035], [0.139, 0.0395], [0.152, 0.040]], BIER, SCHAUM, 0.014, 1.0)
	_glas.set_shader_parameter("mitte", 0.08)


func _shake() -> void:
	hoch = 0.268
	griff = 0.090
	dick = 0.040
	_haenge(art, func(k: Kulisse) -> void:
		k.streuung = 0.02
		k.stoff = "glas"
		k.drehteil(Vector3.ZERO, [[0.0, 0.034], [0.006, 0.037], [0.020, 0.024], [0.032, 0.030], [0.080, 0.040], [0.170, 0.046], [0.176, 0.049], [0.182, 0.049]], Color("#ffe8f0"), 12)
		k.stoff = "matt"
		k.belag = Kulisse.LACK
		# Sahne mit Kirsche und Streuseln, der Halm ragt heraus
		k.rohr(Vector3(0.012, 0.04, 0.0), Vector3(0.0, 0.268, 0.0), 0.0052, Color("#ff3f8f"), 7)
		for i in 5:
			k.lage = Transform3D(Basis(Vector3.RIGHT, 0.0), Vector3(0.0, 0.186 + i * 0.016, 0.0))
			k.belag = Kulisse.LACK)
	_haenge("shake_streifen", func(k: Kulisse) -> void:
		k.belag = Kulisse.LACK
		for i in 7:
			var y := 0.196 + i * 0.010
			k.drehteil(Vector3(0.0022 - i * 0.0004, y, 0), [[0.0, 0.0055], [0.004, 0.0055]], Color("#ffffff"), 7))
	_teile.sahne = _haenge("shake_sahne", func(k: Kulisse) -> void:
		k.streuung = 0.05
		k.belag = Kulisse.STANDARD
		k.drehteil(Vector3(0, 0.166, 0), [[0.0, 0.040], [0.014, 0.043], [0.030, 0.030], [0.040, 0.018]], Color("#fff6ea"), 9)
		k.belag = Kulisse.LACK
		k.kugel(Vector3(-0.022, 0.205, 0.010), 0.011, Color("#d0142a"), 7)
		k.rohr(Vector3(-0.022, 0.214, 0.010), Vector3(-0.034, 0.232, 0.014), 0.0012, Color("#3a7a2a"), 4)
		for i in 12:
			var w := k.zufall.randf() * TAU
			k.quader(Vector3(cos(w) * 0.033, 0.184 + k.zufall.randf() * 0.006, sin(w) * 0.033), Vector3(0.003, 0.003, 0.008), [Color("#4fd8ff"), Color("#ffd34d"), Color("#5fe08a"), Color("#a06aff")][i % 4], 0.0, k.zufall.randf() * 180.0))[0]
	_fuelle(art, [[0.022, 0.020], [0.034, 0.026], [0.080, 0.0365], [0.172, 0.0425]], Color("#ff9ac0"), Color("#ffd8e6"), 0.004)
	_glas.set_shader_parameter("mitte", 0.14)


## Joint oder Zigarette. Mundstück unten, Glut oben: hier zeigt +y vom Mund weg.
func _stange(dreh: bool) -> void:
	hoch = 0.100 if dreh else 0.085
	griff = 0.022
	dick = 0.005
	_haenge(art, func(k: Kulisse) -> void:
		k.streuung = 0.03
		k.belag = Kulisse.PUTZ
		if dreh:
			k.drehteil(Vector3.ZERO, [[0.0, 0.0040], [0.018, 0.0042]], Color("#d9b98a"), 7)
			k.drehteil(Vector3(0, 0.018, 0), [[0.0, 0.0044], [0.040, 0.0066], [0.068, 0.0078]], Color("#f0ead8"), 7)
			for i in 5:
				k.drehteil(Vector3(0, 0.024 + i * 0.011, 0), [[0.0, 0.0050 + i * 0.0006], [0.0012, 0.0051 + i * 0.0006]], Color("#d8d0ba"), 7)
		else:
			k.drehteil(Vector3.ZERO, [[0.0, 0.0042], [0.024, 0.0042]], Color("#d98a3a"), 8)
			k.drehteil(Vector3(0, 0.024, 0), [[0.0, 0.0043], [0.052, 0.0043]], Color("#f6f3ec"), 8))
	_glutstoff = StandardMaterial3D.new()
	_glutstoff.albedo_color = Color("#3a1408")
	_glutstoff.emission_enabled = true
	_glutstoff.emission = Color("#ff6a14")
	_glutstoff.emission_energy_multiplier = 0.0
	var r := 0.0076 if dreh else 0.0042
	var oben := 0.086 if dreh else 0.076
	var g := MeshInstance3D.new()
	var z := CylinderMesh.new()
	z.top_radius = r * 0.92
	z.bottom_radius = r * 1.02
	z.height = 0.007
	z.radial_segments = 8
	z.rings = 1
	g.mesh = z
	g.position.y = oben + 0.0035
	g.material_override = _glutstoff
	add_child(g)
	_teile.asche = _haenge(art + "_asche", func(k: Kulisse) -> void:
		k.belag = Kulisse.PUTZ
		k.streuung = 0.14
		k.drehteil(Vector3.ZERO, [[0.0, r * 0.92], [0.005, r * 1.0], [0.009, r * 0.82], [0.013, r * 0.55]], Color("#a8a29c"), 7))[0]
	(_teile.asche as Node3D).position.y = oben + 0.006
	(_teile.asche as Node3D).scale.y = 0.05


## Kleiner Spiegel mit zwei Linien. Die Tüte liegt daneben.
func _pulver() -> void:
	hoch = 0.0
	griff = 0.0
	dick = 0.010
	_haenge(art, func(k: Kulisse) -> void:
		k.streuung = 0.02
		k.belag = Kulisse.GLAS
		k.quader(Vector3(0, 0.0, 0), Vector3(0.150, 0.006, 0.100), Color("#4a5a78"), 0.002)
		k.belag = Kulisse.LACK
		for s: float in [-1.0, 1.0]:
			k.quader(Vector3(0, 0.0, s * 0.051), Vector3(0.158, 0.010, 0.006), Color("#e84a9a"), 0.002)
			k.quader(Vector3(s * 0.076, 0.0, 0), Vector3(0.006, 0.010, 0.100), Color("#e84a9a"), 0.002)
		k.belag = Kulisse.PUTZ
		k.quader(Vector3(0.052, 0.007, -0.034), Vector3(0.026, 0.004, 0.018), Color("#e8f0f6"), 0.001, 24.0))
	_essen = _shader("res://shader/gebissen.gdshader")
	_essen.set_shader_parameter("innen", Color("#ffffff"))
	_haenge("pulver_linie", func(k: Kulisse) -> void:
		k.belag = Kulisse.PUTZ
		k.streuung = 0.05
		for i in 22:
			var x := -0.056 + i * 0.0053
			k.lage = Transform3D(Basis(Vector3.UP, k.zufall.randf() * TAU), Vector3(x, 0.006, 0.016 + sin(i * 1.7) * 0.0012))
			k.drehteil(Vector3.ZERO, [[0.0, 0.0052], [0.0045 + k.zufall.randf() * 0.002, 0.0014]], Color("#ffffff"), 5)
		k.lage = Transform3D.IDENTITY, {"matt": _essen})


## Gerollter Schein
func _schein() -> void:
	hoch = 0.120
	_haenge(art, func(k: Kulisse) -> void:
		k.streuung = 0.03
		k.belag = Kulisse.PUTZ
		k.drehteil(Vector3.ZERO, [[0.0, 0.0062], [0.120, 0.0070]], Color("#7ab088"), 8)
		k.drehteil(Vector3(0, 0.022, 0), [[0.0, 0.0068], [0.016, 0.0071]], Color("#c8d8a8"), 8)
		k.drehteil(Vector3(0, 0.1195, 0), [[0.0, 0.0062], [0.001, 0.0040]], Color("#24402c"), 8))


func _feuerzeug() -> void:
	hoch = 0.070
	dick = 0.012
	_haenge(art, func(k: Kulisse) -> void:
		k.streuung = 0.02
		k.belag = Kulisse.LACK
		k._ringe(Vector3.ZERO, Basis.IDENTITY, [k._achteck(0.011, 0.0065, 0.003, 0.0), k._achteck(0.0125, 0.0075, 0.003, 0.003), k._achteck(0.0125, 0.0075, 0.003, 0.052), k._achteck(0.011, 0.0065, 0.003, 0.055)], Color("#ff4fb4"))
		k.belag = Kulisse.METALL
		k.quader(Vector3(0.002, 0.055, 0), Vector3(0.015, 0.014, 0.013), Color("#c8ccd4"), 0.002)
		k.quader(Vector3(-0.009, 0.056, 0), Vector3(0.008, 0.005, 0.010), Color("#2a2a34"), 0.001)
		k.drehteil(Vector3(-0.004, 0.062, -0.005), [[0.0, 0.0045], [0.010, 0.0045]], Color("#6a6e78"), 7, Basis(Vector3.RIGHT, PI / 2.0)))


func _pilz() -> void:
	hoch = 0.075
	griff = 0.008
	dick = 0.009
	_mach_essbar("pilz", Color("#cdbd98"), [[Vector3(0.020, 0.074, 0.0), 0.022], [Vector3(-0.020, 0.070, 0.0), 0.026], [Vector3(0.0, 0.055, 0.0), 0.034]], func(k: Kulisse) -> void:
		k.streuung = 0.05
		k.belag = Kulisse.HAUT
		k.drehteil(Vector3.ZERO, [[0.0, 0.0115], [0.012, 0.009], [0.045, 0.0085]], Color("#ecdfc2"), 8)
		k.drehteil(Vector3(0, 0.040, 0), [[0.0, 0.009], [0.003, 0.031], [0.010, 0.034], [0.024, 0.026], [0.033, 0.012], [0.036, 0.003]], Color("#8a4a22"), 9)
		k.belag = Kulisse.PUTZ
		for i in 8:
			var w := TAU * i / 8.0 + 0.3
			var r := 0.020 + 0.006 * (i % 2)
			k.lage = Transform3D(Basis(Quaternion(Vector3.UP, Vector3(cos(w) * 0.75, 0.65, sin(w) * 0.75).normalized())), Vector3(cos(w) * r, 0.0655 - r * 0.32 + 0.004 * (i % 2), sin(w) * r))
			k.drehteil(Vector3.ZERO, [[0.0, 0.0042], [0.0018, 0.0030]], Color("#f0dcb0"), 5)
		k.lage = Transform3D.IDENTITY)


## Zweifarbige Kapsel, groß genug für die offene Hand
func _pille() -> void:
	hoch = 0.0
	griff = 0.0
	dick = 0.0
	_haenge(art, func(k: Kulisse) -> void:
		k.streuung = 0.03
		k.belag = Kulisse.LACK
		var b := Basis(Vector3.BACK, PI / 2.0)
		k.drehteil(Vector3(0.0, 0.009, 0), [[0.0, 0.0092], [0.010, 0.0092], [0.016, 0.0066], [0.019, 0.0025]], Color("#ff3f9a"), 8, b)
		k.drehteil(Vector3(0.0, 0.009, 0), [[0.0, 0.0086], [0.010, 0.0086], [0.016, 0.0062], [0.019, 0.0022]], Color("#5fe8ff"), 8, Basis(Vector3.BACK, -PI / 2.0))
		k.belag = Kulisse.STANDARD
		k.quader(Vector3(-0.010, 0.0175, 0), Vector3(0.008, 0.0015, 0.004), Color("#ffffff"))
		k.quader(Vector3(0.010, 0.0170, 0), Vector3(0.008, 0.0015, 0.004), Color("#ffffff")))


func _mach_essbar(name_: String, innen: Color, bisse_: Array, macht: Callable) -> void:
	_essen = _shader("res://shader/gebissen.gdshader")
	_essen.set_shader_parameter("innen", innen)
	_biss_orte = bisse_
	_haenge(name_, macht, {"matt": _essen})


## Pizzastück: Spitze oben am Mund, Rand unten in der Hand
func _pizza() -> void:
	hoch = 0.170
	griff = 0.012
	dick = 0.010
	_mach_essbar("pizza", Color("#f8e2a8"), [[Vector3(0.0, 0.176, 0.0), 0.040], [Vector3(0.022, 0.140, 0.0), 0.036], [Vector3(-0.026, 0.122, 0.0), 0.038], [Vector3(0.026, 0.092, 0.0), 0.040]], func(k: Kulisse) -> void:
		k.streuung = 0.05
		k.belag = Kulisse.PUTZ
		var stueck := func(rand: PackedVector2Array, z0: float, z1: float, ton: Color) -> void:
			k.vieleck(rand, z1, ton)
			k.vieleck(rand, -z0, ton.darkened(0.2), Transform3D(Basis(Vector3.UP, PI), Vector3.ZERO))
			for i in rand.size():
				var a := rand[i]
				var b := rand[(i + 1) % rand.size()]
				k.viereck(Vector3(a.x, a.y, z0), Vector3(b.x, b.y, z0), Vector3(b.x, b.y, z1), Vector3(a.x, a.y, z1), ton.darkened(0.12))
				k.viereck(Vector3(b.x, b.y, z0), Vector3(a.x, a.y, z0), Vector3(a.x, a.y, z1), Vector3(b.x, b.y, z1), ton.darkened(0.12))
		stueck.call(PackedVector2Array([Vector2(-0.064, 0.018), Vector2(0.064, 0.018), Vector2(0.004, 0.170), Vector2(-0.004, 0.170)]), -0.005, 0.002, Color("#d9a24a"))
		k.belag = Kulisse.LACK
		stueck.call(PackedVector2Array([Vector2(-0.056, 0.024), Vector2(0.056, 0.024), Vector2(0.034, 0.082), Vector2(0.004, 0.160), Vector2(-0.005, 0.158), Vector2(-0.036, 0.084)]), 0.002, 0.005, Color("#ffc63a"))
		# Rand als dicker Wulst mit Blasen
		k.belag = Kulisse.PUTZ
		for i in 7:
			var x := -0.066 + i * 0.022
			k.kugel(Vector3(x, 0.013 + 0.004 * sin(i * 0.52), 0.001), 0.0165 + 0.002 * (i % 2), Color("#c98a3a").lightened(0.1 * (i % 3)), 7)
		k.belag = Kulisse.LACK
		for p: Vector3 in [Vector3(-0.026, 0.046, 0.013), Vector3(0.024, 0.060, 0.014), Vector3(-0.008, 0.094, 0.013), Vector3(0.004, 0.132, 0.010)]:
			var salami := PackedVector2Array()
			for i in 9:
				salami.append(Vector2(p.x, p.y) + Vector2.from_angle(TAU * i / 9.0) * p.z * k.zufall.randf_range(0.92, 1.08))
			stueck.call(salami, 0.004, 0.0068, Color("#b3221e"))
			for i in 4:
				var q := Vector2(p.x, p.y) + Vector2.from_angle(i * 1.7) * p.z * 0.5
				k.vieleck(PackedVector2Array([q + Vector2(-0.0016, 0), q + Vector2(0, -0.0016), q + Vector2(0.0016, 0), q + Vector2(0, 0.0016)]), 0.0072, Color("#f0a890"))
		for p: Vector3 in [Vector3(0.002, 0.040, 20), Vector3(0.012, 0.108, 70), Vector3(-0.022, 0.072, -40)]:
			k.quader(Vector3(p.x, p.y, 0.006), Vector3(0.014, 0.004, 0.003), Color("#3f8a3a"), 0.0, p.z)
		# Käsefäden
		for x: float in [-0.030, 0.012, 0.028]:
			k.dreieck(Vector3(x - 0.004, 0.085 - absf(x), 0.003), Vector3(x + 0.004, 0.085 - absf(x), 0.003), Vector3(x + 0.001, 0.060 - absf(x), 0.012), Color("#ffd860")))


func _doener() -> void:
	hoch = 0.165
	griff = 0.045
	dick = 0.030
	_mach_essbar("doener", Color("#c89058"), [[Vector3(-0.030, 0.172, 0.0), 0.036], [Vector3(0.026, 0.166, 0.0), 0.040], [Vector3(-0.020, 0.134, 0.0), 0.040], [Vector3(0.030, 0.124, 0.0), 0.040]], func(k: Kulisse) -> void:
		k.streuung = 0.06
		k.belag = Kulisse.PUTZ
		# Zwei Brothälften, unten in Papier gewickelt
		for s: float in [-1.0, 1.0]:
			var ringe := []
			for p: Array in [[0.0, 0.030, 0.012], [0.050, 0.052, 0.013], [0.110, 0.060, 0.013], [0.150, 0.056, 0.012], [0.156, 0.052, 0.006]]:
				var ring := []
				for i in 10:
					var w := TAU * i / 10.0
					ring.append(Vector3(cos(w) * p[1], p[0], sin(w) * p[2] + s * 0.023))
				ringe.append(ring)
			k._ringe(Vector3.ZERO, Basis.IDENTITY, ringe, Color("#dcae68") if s > 0.0 else Color("#cf9c58"))
		k.belag = Kulisse.LEDER
		for i in 34:
			var x := k.zufall.randf_range(-0.046, 0.046)
			k.quader(Vector3(x, 0.110 + k.zufall.randf() * 0.048 - absf(x) * 0.3, k.zufall.randf_range(-0.011, 0.011)), Vector3(0.020, 0.005, 0.006), [Color("#8a4a24"), Color("#6e3818"), Color("#a86030")][i % 3], 0.0, k.zufall.randf() * 180.0)
		for i in 12:
			var x := -0.048 + i * 0.0087
			k.quader(Vector3(x, 0.146 + 0.010 * sin(i * 2.1), k.zufall.randf_range(-0.014, 0.014)), Vector3(0.014, 0.012, 0.0015), Color("#6cc04a").darkened(0.2 * (i % 2)), 0.0, k.zufall.randf() * 180.0)
		k.belag = Kulisse.LACK
		for x: float in [-0.028, 0.006, 0.034]:
			k.quader(Vector3(x, 0.150, 0.006), Vector3(0.018, 0.010, 0.004), Color("#d8302a"), 0.002, 20.0)
		for x: float in [-0.012, 0.022, 0.042]:
			k.kugel(Vector3(x, 0.158 - absf(x) * 0.3, 0.0), 0.0075, Color("#fdf8ea"), 6)
		k.belag = Kulisse.PUTZ
		for s: float in [-1.0, 1.0]:
			k.viereck(Vector3(-0.034 * s, -0.004, 0.038 * s), Vector3(0.034 * s, -0.004, 0.038 * s), Vector3(0.060 * s, 0.084, 0.040 * s), Vector3(-0.060 * s, 0.076, 0.040 * s), Color("#f2eee4"))
			for i in 4:
				k.viereck(Vector3((-0.050 + i * 0.026) * s, 0.060, 0.0406 * s), Vector3((-0.048 + i * 0.024) * s, 0.012, 0.0396 * s), Vector3((-0.040 + i * 0.024) * s, 0.012, 0.0396 * s), Vector3((-0.040 + i * 0.026) * s, 0.060, 0.0406 * s), Color("#d8302a"))
		k.drehteil(Vector3(0, -0.006, 0), [[0.0, 0.030], [0.02, 0.040]], Color("#e8e2d4"), 10))


## Bratwurst im Brötchen, der Senf läuft im Zickzack
func _wurst() -> void:
	hoch = 0.215
	griff = 0.060
	dick = 0.026
	_mach_essbar("bratwurst", Color("#f0c8a0"), [[Vector3(0, 0.218, 0.006), 0.026], [Vector3(0, 0.190, 0.004), 0.034], [Vector3(0, 0.160, 0.0), 0.038]], func(k: Kulisse) -> void:
		k.streuung = 0.06
		k.belag = Kulisse.LACK
		var ringe := [[0.0, 0.004], [0.006, 0.012], [0.02, 0.0155], [0.195, 0.0155], [0.209, 0.012], [0.215, 0.004]]
		k.drehteil(Vector3(0, 0, 0.012), ringe, Color("#a8562a"), 9)
		for i in 5:
			k.lage = Transform3D(Basis(Vector3.BACK, 0.5), Vector3(0.0, 0.044 + i * 0.034, 0.012))
			k.drehteil(Vector3(0, -0.002, 0), [[0.0, 0.0158], [0.005, 0.0158]], Color("#5a2a14"), 9)
		k.lage = Transform3D.IDENTITY
		k.belag = Kulisse.PUTZ
		for s: float in [-1.0, 1.0]:
			k.drehteil(Vector3(s * 0.015, 0.030, -0.006), [[0.0, 0.010], [0.012, 0.020], [0.070, 0.024], [0.130, 0.020], [0.142, 0.010]], Color("#e0b068") if s > 0.0 else Color("#d8a45c"), 8)
		k.belag = Kulisse.LACK
		for i in 14:
			var a := Vector3(0.006 * (1 if i % 2 else -1), 0.026 + i * 0.012, 0.0285)
			var b := Vector3(-a.x, a.y + 0.012, 0.0285)
			k.rohr(a, b, 0.0028, Color("#f2b81a"), 5))


## Die Gerichte aus gerichte.gd sind in der Hand dieselben wie am Fundort
func _gericht() -> void:
	var m: Dictionary = Gerichte.MASSE[art]
	hoch = m.hoch
	griff = m.griff
	dick = m.dick
	_mach_essbar("gericht_" + art, m.innen, m.bisse, Gerichte.baue(art))


## Schale mit Fritten, in drei Griffen geleert. Den Bissen hält die andere Hand.
func _pommes() -> void:
	hoch = 0.080
	griff = 0.020
	dick = 0.040
	_haenge("pommes_schale", func(k: Kulisse) -> void:
		k.streuung = 0.03
		k.belag = Kulisse.PUTZ
		var u := k._achteck(0.050, 0.034, 0.006, 0.0)
		var o := k._achteck(0.066, 0.048, 0.006, 0.042)
		k._ringe(Vector3.ZERO, Basis.IDENTITY, [u, o], Color("#f4efe6"), false)
		k._ringe(Vector3.ZERO, Basis.IDENTITY, [k._achteck(0.065, 0.047, 0.006, 0.042), k._achteck(0.049, 0.033, 0.006, 0.003)], Color("#e2dccf"), false)
		k.quader(Vector3(0, 0, 0), Vector3(0.098, 0.004, 0.066), Color("#e2dccf"))
		for x in 6:
			k.quader(Vector3(-0.045 + x * 0.018, 0.012, 0.0385), Vector3(0.008, 0.022, 0.001), Color("#d8262c")))
	for g in 3:
		_teile["fritten_%d" % g] = _haenge("pommes_%d" % g, func(k: Kulisse) -> void:
			k.zufall.seed = 20 + g
			k.streuung = 0.08
			k.belag = Kulisse.LACK
			for i in 11:
				var ort := Vector3(k.zufall.randf_range(-0.044, 0.044), 0.006 + (2 - g) * 0.012, k.zufall.randf_range(-0.026, 0.026))
				k.lage = Transform3D(Basis.from_euler(Vector3(k.zufall.randf_range(-0.6, 0.6), k.zufall.randf() * TAU, k.zufall.randf_range(-0.7, 0.7))), ort)
				k.quader(Vector3.ZERO, Vector3(0.008, 0.052 + k.zufall.randf() * 0.018, 0.008), Color("#f6c83c"), 0.0015)
			k.lage = Transform3D.IDENTITY
			if g == 0:
				k.drehteil(Vector3(0.012, 0.046, 0.0), [[0.0, 0.026], [0.012, 0.022], [0.022, 0.008]], Color("#fdf4dc"), 8)
				k.drehteil(Vector3(-0.026, 0.044, 0.008), [[0.0, 0.018], [0.014, 0.012], [0.020, 0.004]], Color("#c81e1e"), 8))[0]


## Drei Fritten mit Mayo in den Fingern
func _fritten() -> void:
	hoch = 0.070
	_haenge("pommes_bissen", func(k: Kulisse) -> void:
		k.streuung = 0.08
		k.belag = Kulisse.LACK
		for i in 3:
			k.lage = Transform3D(Basis.from_euler(Vector3(0.12 * (i - 1), i * 0.6, 0.16 * (i - 1))), Vector3(0.007 * (i - 1), 0, 0.003 * (i % 2)))
			k.quader(Vector3.ZERO, Vector3(0.0085, 0.070, 0.0085), Color("#f6c83c").lightened(0.1 * i), 0.0015)
		k.lage = Transform3D.IDENTITY
		k.drehteil(Vector3(0, 0.052, 0), [[0.0, 0.010], [0.010, 0.013], [0.020, 0.007]], Color("#fdf4dc"), 7))


func _bong() -> void:
	hoch = 0.360
	griff = 0.215
	dick = 0.027
	_haenge(art, func(k: Kulisse) -> void:
		k.streuung = 0.02
		k.stoff = "glas"
		k.drehteil(Vector3.ZERO, [[0.0, 0.056], [0.008, 0.060], [0.030, 0.074], [0.066, 0.078], [0.098, 0.062], [0.122, 0.032], [0.140, 0.026], [0.335, 0.025], [0.340, 0.033], [0.356, 0.033], [0.360, 0.028]], Color("#38d8a8"), 10)
		k.stoff = "matt"
		k.belag = Kulisse.LACK
		for y: float in [0.150, 0.262]:
			k.drehteil(Vector3(0, y, 0), [[0.0, 0.0262], [0.010, 0.0262]], Color("#ff4fb4"), 10)
		# Steckrohr mit Kopf nach vorn
		k.belag = Kulisse.METALL
		k.rohr(Vector3(0, 0.060, -0.050), Vector3(0, 0.150, -0.112), 0.0080, Color("#c0c6d0"), 7)
		k.lage = Transform3D(Basis(Vector3.RIGHT, -0.35), Vector3(0, 0.148, -0.112))
		k.drehteil(Vector3.ZERO, [[0.0, 0.007], [0.010, 0.017], [0.024, 0.020], [0.025, 0.016], [0.020, 0.013]], Color("#d8a03a"), 9)
		k.belag = Kulisse.STANDARD
		k.drehteil(Vector3(0, 0.016, 0), [[0.0, 0.014], [0.008, 0.010]], Color("#4f7a2a"), 8)
		k.lage = Transform3D.IDENTITY)
	_glutstoff = StandardMaterial3D.new()
	_glutstoff.albedo_color = Color("#2a1408")
	_glutstoff.emission_enabled = true
	_glutstoff.emission = Color("#ff6a14")
	_glutstoff.emission_energy_multiplier = 0.0
	var g := MeshInstance3D.new()
	var z := CylinderMesh.new()
	z.top_radius = 0.010
	z.bottom_radius = 0.013
	z.height = 0.005
	z.radial_segments = 8
	g.mesh = z
	g.position = Vector3(0, 0.172, -0.120)
	g.rotation.x = -0.35
	g.material_override = _glutstoff
	add_child(g)
	_fuelle(art, [[0.006, 0.054], [0.030, 0.069], [0.066, 0.073], [0.096, 0.058], [0.120, 0.029]], Color("#5a9aa0"), Color("#c8f0ea"), 0.002, 0.0)
	fuellung = 0.62
	_glas.set_shader_parameter("mitte", 0.30)


# --- Zustand -----------------------------------------------------------------

## Nimmt den nächsten Bissen weg. n: so viele Bisse sind getan
func beisse(n: int) -> void:
	bisse = n
	if _essen and not _biss_orte.is_empty():
		var liste: Array[Vector4] = []
		for b: Array in _biss_orte:
			liste.append(Vector4(b[0].x, b[0].y, b[0].z, b[1]))
		while liste.size() < 6:
			liste.append(Vector4(0, 99, 0, 0.001))
		_essen.set_shader_parameter("bisse", liste)
		_essen.set_shader_parameter("zahl", mini(n, _biss_orte.size()))
	for g in 3:
		if _teile.has("fritten_%d" % g):
			(_teile["fritten_%d" % g] as Node3D).visible = n <= g


func biss_zahl() -> int:
	return 3 if art == "pommes" else _biss_orte.size()


## So viel der Pulverlinie ist von rechts her schon weg
func ziehe_linie(anteil: float) -> void:
	if _essen:
		_essen.set_shader_parameter("weg_ab", lerpf(0.064, -0.064, anteil) if anteil > 0.0 else 10.0)


func teil(name_: String) -> Node3D:
	return _teile.get(name_)


func setze_glut(wert: float) -> void:
	glut = wert
	if _glutstoff:
		_glutstoff.emission_energy_multiplier = wert * 5.0


func setze_trueb(wert: float) -> void:
	trueb = wert
	if _glas:
		_glas.set_shader_parameter("trueb", wert)


## Wasser im Kolben sprudelt, 0 bis 1
func blubbere(wert: float) -> void:
	if _saft:
		_saft.set_shader_parameter("sprudel", minf(wert * 1.2, 1.0))
		_saft.set_shader_parameter("schaum", 0.002 + 0.016 * wert)


func hat_saft() -> bool:
	return _saft != null


## Ort der Öffnung, des Mundstücks oder der Glut in der Welt
func oben() -> Vector3:
	return global_transform * Vector3(0, hoch, 0)


func _process(delta: float) -> void:
	if _saft == null or not is_visible_in_tree():
		return
	# Schwappt gegen die Bewegung und pendelt aus
	var ort := global_position
	if not _ort_alt.is_finite() or ort.distance_to(_ort_alt) > 0.5:
		_ort_alt = ort
		_tempo_alt = Vector3.ZERO
	var tempo := (ort - _ort_alt) / maxf(delta, 0.001)
	var stoss := (tempo - _tempo_alt).limit_length(3.0)
	_ort_alt = ort
	_tempo_alt = tempo
	_schwapp_tempo += Vector2(stoss.x, stoss.z) * 0.9 - _schwapp * 90.0 * delta - _schwapp_tempo * 4.5 * delta
	_schwapp = (_schwapp + _schwapp_tempo * delta).limit_length(0.3)
	stelle_spiegel()


## Höhe des Spiegels aus dem Füllstand und der Lage des Gefäßes
func stelle_spiegel() -> void:
	if _saft == null or not is_inside_tree():
		return
	var hoch_ := Vector3(-_schwapp.x, 1.0, -_schwapp.y).normalized()
	var t := global_transform
	var tief := INF
	var hoechst := -INF
	var mitte := 0.0
	for p in _rand:
		var h := hoch_.dot(t * p)
		tief = minf(tief, h)
		hoechst = maxf(hoechst, h)
		mitte += h / _rand.size()
	var w := lerpf(tief, hoechst, fuellung) if fuellung > 0.004 else tief - 1.0
	_saft.set_shader_parameter("spiegel", Vector4(hoch_.x, hoch_.y, hoch_.z, w))
	if _teile.has("kippe"):
		(_teile.kippe as Node3D).position.y = 0.010 + 0.10 * fuellung
