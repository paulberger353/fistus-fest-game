class_name Pultkulisse
extends Node3D
## Der Saal vor dem Pult für alle Bilder am Pult: Eröffnung, Sprung und Schlussgag. Tief statt schwarz: Halle mit Empore,
## Bar, Traversen, hängenden Boxen, Lasern und Dunst, und in jeder Ebene feiern Leute.
## Der Saalboden liegt bei −1, der Bühnenboden bei 0, das Pult schaut nach +z.

const BODEN := -1.0
const BREIT := 12.0
const VORN := 1.1
const HINTEN := 27.0
const DECKE := 6.0
## Laufboden der Empore und wo sie an den Seiten und hinten beginnt
const OBEN := 1.75
const SEITE := 9.4
const RUECKEN := 21.5
const FARBEN := [Color("#ff4fb4"), Color("#4fc8ff"), Color("#ffb84f"), Color("#8a5cff")]

## Der Film, dem der Saal gehört. Von ihm hängt ab, ob hinten auch gelacht oder gegähnt wird.
var film: Filmbild
var menge: Array[Menge] = []
var _laser: Array[Node3D] = []
var _kegel: Array[Node3D] = []
var _kugel: Node3D
var _uhr := 0.0
var _stimmung := ""


static func neu(film_: Filmbild) -> Pultkulisse:
	var p := Pultkulisse.new()
	p.film = film_
	p.name = "Pultkulisse"
	return p


func _ready() -> void:
	Kulisse.haenge_an(self, Kulisse.hole("pult_halle", 41, _halle))
	Kulisse.haenge_an(self, Kulisse.hole("pult_empore", 42, _empore))
	Kulisse.haenge_an(self, Kulisse.hole("pult_technik", 43, _technik))
	Kulisse.haenge_an(self, Kulisse.hole("pult_bar", 44, _bar))
	RaumFein.haenge(self, "pultsaal")
	var schild := Label3D.new()
	schild.text = Texte.text("szene.udopia")
	schild.font = Flaechen.schrift("titel")
	schild.font_size = 200
	schild.pixel_size = 0.0085
	schild.outline_size = 0
	# Nach Udos Ende leuchtet sein Name nirgends mehr
	schild.modulate = Color("#3a3448") if film is Schlussfilm else Color("#4fd8ff") * 1.7
	schild.position = Vector3(0, 4.35, RUECKEN - 0.35)
	schild.rotation.y = PI
	add_child(schild)
	_stelle_menge()
	_haenge_licht()


# --- Bau ------------------------------------------------------------------

static func _halle(k: Kulisse) -> void:
	for x: float in [-BREIT, 9.0]:
		k.dielen(Rect2(x, VORN, BREIT - 9.0, 12.0), BODEN, Color("#54352e"))
	k.dielen(Rect2(-BREIT, 13.1, BREIT * 2.0, HINTEN - 13.1), BODEN, Color("#4c302c"))
	for s: float in [-1.0, 1.0]:
		k.stelle(Vector3(s * (BREIT + 0.1), BODEN, 14.0), 90.0 if s < 0 else -90.0)
		k.quader(Vector3.ZERO, Vector3(27, 7.2, 0.15), Color("#3a2028"))
		k.stelle(Vector3(s * BREIT, BODEN, 14.0), 90.0 if s < 0 else -90.0)
		k.mauer(Vector2(-13, 0), Vector2(13, 6.6), Color("#74403a"))
		for i in 5:
			k.plakat(Vector2(-10.6 + i * 5.2, 1.7), Vector2(0.85, 1.2), FARBEN[(i + (1 if s > 0 else 0)) % 4].darkened(0.25), Color("#f0d8a0"), i % 3, -4.0 + i * 2.0)
	k.stelle(Vector3(0, BODEN, HINTEN), 180.0)
	k.quader(Vector3(0, 0, -0.15), Vector3(BREIT * 2.0, 7.2, 0.15), Color("#321c26"))
	k.mauer(Vector2(-BREIT, 0), Vector2(BREIT, 6.6), Color("#6a3634"))
	k.stelle(Vector3.ZERO)
	# Decke mit Trägern, Rohren und Lüftung
	k.quader(Vector3(0, DECKE, 14.0), Vector3(BREIT * 2.0, 0.2, 27.0), Color("#241a28"))
	for i in 7:
		var z := 3.0 + i * 3.9
		k.quader(Vector3(0, DECKE - 0.42, z), Vector3(BREIT * 2.0, 0.42, 0.26), Color("#3a2c3a"), 0.02)
	for x: float in [-7.4, 7.9]:
		k.rohr(Vector3(x, DECKE - 0.62, VORN), Vector3(x, DECKE - 0.62, HINTEN), 0.3, Color("#8a8f9a"), 10)
		for i in 9:
			k.rohr(Vector3(x, DECKE - 0.62, 2.4 + i * 2.9), Vector3(x, DECKE - 0.62, 2.5 + i * 2.9), 0.34, Color("#6a6f7a"), 10)
	for x: float in [-3.1, -2.85, 4.4]:
		k.rohr(Vector3(x, DECKE - 0.5, VORN), Vector3(x, DECKE - 0.5, HINTEN), 0.05, Color("#a05a3a"), 6)
	# Säulen mit Lichtleisten
	for s: float in [-1.0, 1.0]:
		for i in 6:
			var o := Vector3(s * SEITE, BODEN, 2.6 + i * 3.8)
			k.quader(o, Vector3(0.42, DECKE - BODEN, 0.42), Color("#4a3a46"), 0.03)
			k.quader(o, Vector3(0.62, 0.35, 0.62), Color("#2c222c"), 0.03)
			k.stoff = "hell"
			k.quader(o + Vector3(-s * 0.225, 0.5, 0), Vector3(0.02, 2.1, 0.08), FARBEN[(i * 3 + (2 if s > 0 else 0)) % 4])
			k.quader(o + Vector3(0, 0.5, -0.225), Vector3(0.08, 2.1, 0.02), FARBEN[(i * 3 + (2 if s > 0 else 0)) % 4])
			k.stoff = "matt"
	# Stehtische am Rand, darauf steht, was so steht
	for i in 8:
		var s := -1.0 if i % 2 else 1.0
		var o := Vector3(s * (10.7 + 0.2 * (i % 3)), BODEN, 4.2 + (i / 2) * 4.3)
		k.walze(o, 0.26, 0.04, Color("#2a2a32"), 10)
		k.rohr(o, o + Vector3(0, 1.05, 0), 0.04, Color("#6a7078"), 6)
		k.walze(o + Vector3(0, 1.05, 0), 0.36, 0.04, Color("#7a4a30"), 12)
		for j in 3:
			var w := j * 2.1 + i
			if j % 2:
				k.flasche(o + Vector3(cos(w) * 0.2, 1.09, sin(w) * 0.2), 0.27, 0.036, Color("#3a6a34"))
			else:
				k.becher(o + Vector3(cos(w) * 0.2, 1.09, sin(w) * 0.2))
	k.muell(Rect2(-9, 9.5, 18, 11), 130, BODEN + 0.006)
	for i in 5:
		k.lache(Vector3(-6.5 + i * 3.1, BODEN + 0.012, 10.6 + (i % 3) * 2.7), 0.45 + 0.1 * (i % 3), Color("#2a2038"), 9)


static func _empore(k: Kulisse) -> void:
	var holz := Color("#5a3a30")
	var stahl := Color("#8088a0")
	for s: float in [-1.0, 1.0]:
		k.quader(Vector3(s * (SEITE + BREIT) / 2.0, OBEN - 0.22, 14.0), Vector3(BREIT - SEITE, 0.22, 26.0), holz)
		k.stoff = "hell"
		k.quader(Vector3(s * (SEITE - 0.02), OBEN - 0.17, 14.0), Vector3(0.03, 0.07, 26.0), Color("#ff5fae") if s < 0 else Color("#5fc8ff"))
		k.stoff = "matt"
		for h: float in [0.5, 1.0]:
			k.rohr(Vector3(s * SEITE, OBEN + h, 1.2), Vector3(s * SEITE, OBEN + h, RUECKEN), 0.03 if h > 0.6 else 0.018, stahl, 6)
		for i in 14:
			k.rohr(Vector3(s * SEITE, OBEN, 1.3 + i * 1.55), Vector3(s * SEITE, OBEN + 1.0, 1.3 + i * 1.55), 0.022, stahl, 6)
	k.quader(Vector3(0, OBEN - 0.22, (RUECKEN + HINTEN) / 2.0), Vector3(SEITE * 2.0, 0.22, HINTEN - RUECKEN), holz)
	k.stoff = "hell"
	k.quader(Vector3(0, OBEN - 0.17, RUECKEN - 0.02), Vector3(SEITE * 2.0, 0.07, 0.03), Color("#ffb84f"))
	k.stoff = "matt"
	for h: float in [0.5, 1.0]:
		k.rohr(Vector3(-SEITE, OBEN + h, RUECKEN), Vector3(SEITE, OBEN + h, RUECKEN), 0.03 if h > 0.6 else 0.018, stahl, 6)
	for i in 13:
		k.rohr(Vector3(-SEITE + i * 1.565, OBEN, RUECKEN), Vector3(-SEITE + i * 1.565, OBEN + 1.0, RUECKEN), 0.022, stahl, 6)
	# Tücher und Banner am Geländer
	for i in 5:
		var x := -7.4 + i * 3.7
		k.stelle(Vector3(x, 0, RUECKEN - 0.05), 180.0)
		k.plakat(Vector2(0, OBEN + 0.48), Vector2(1.5, 0.75), FARBEN[(i + 1) % 4].darkened(0.3), Color("#ffe8b0"), i % 3, -2.0 + i)
	k.stelle(Vector3.ZERO)


## Traversen, hängende Boxen, Scheinwerfer, Lichterketten
static func _technik(k: Kulisse) -> void:
	for i in 4:
		var z := 3.2 + i * 4.6
		k.traverse(Vector3(-SEITE, 4.75, z), Vector3(SEITE, 4.75, z), 0.32)
		k.lichterkette(Vector3(-SEITE, 4.5, z + 0.9), Vector3(SEITE, 4.5, z + 0.9), 1.0, [Color("#ffd890"), Color("#ff7ac0"), Color("#7ad0ff")])
		for j in 7:
			k.scheinwerfer(Vector3(-7.2 + j * 2.4, 4.55, z), Vector3(-7.2 + j * 2.4 + (j - 3) * 0.5, BODEN, z + (1.5 if i % 2 else -1.5)), FARBEN[(i + j) % 4], 1.15)
	for s: float in [-1.0, 1.0]:
		k.traverse(Vector3(s * 6.4, 4.75, 3.2), Vector3(s * 6.4, 4.75, 17.0), 0.28)
		# Bananenförmig hängende Boxen, sie strahlen in den Saal
		for i in 6:
			k.stelle(Vector3(s * 7.7, 4.15 - i * 0.4, 1.7 + i * i * 0.022), s * -10.0, i * 3.2)
			k.box(Vector3.ZERO, Vector3(1.05, 0.38, 0.6), Color("#1e1c26"), Color("#5a5a6a"), 2)
		k.stelle(Vector3.ZERO)
		k.rohr(Vector3(s * 7.7, 4.5, 1.7), Vector3(s * 7.7, DECKE, 1.7), 0.02, Color("#9aa0aa"), 5)
		for i in 3:
			k.stelle(Vector3(s * 8.3, BODEN, 1.75), s * -14.0)
			k.box(Vector3(0, i * 0.92, 0), Vector3(1.25, 0.9, 0.85), Color("#1e1c26"), FARBEN[i].darkened(0.3), 2)
		k.stelle(Vector3.ZERO)
	# Technikpult mitten im Saal mit Schirmen
	k.quader(Vector3(3.9, BODEN, 18.8), Vector3(2.6, 0.95, 0.9), Color("#2a2630"), 0.03)
	k.stoff = "hell"
	for i in 3:
		k.quader(Vector3(3.05 + i * 0.85, BODEN + 1.0, 18.75), Vector3(0.6, 0.36, 0.03), [Color("#5fe0a0"), Color("#ff9a5f"), Color("#5fb0ff")][i])
	k.stoff = "matt"


## Bar unter der hinteren Empore, Regale voller Flaschen im Gegenlicht
static func _bar(k: Kulisse) -> void:
	k.quader(Vector3(-2.0, BODEN, 24.6), Vector3(11.0, 1.08, 0.6), Color("#5a3424"), 0.03)
	k.quader(Vector3(-2.0, BODEN + 1.08, 24.55), Vector3(11.3, 0.07, 0.8), Color("#8a5a38"), 0.02)
	k.stoff = "hell"
	k.quader(Vector3(-2.0, BODEN + 0.12, 24.28), Vector3(10.8, 0.05, 0.03), Color("#ff9a4f"))
	k.quader(Vector3(-2.0, BODEN + 1.1, 26.75), Vector3(10.6, 1.35, 0.03), Color("#c8743a"))
	k.stoff = "matt"
	for h in 3:
		k.quader(Vector3(-2.0, BODEN + 1.15 + h * 0.46, 26.55), Vector3(10.6, 0.04, 0.34), Color("#4a2c22"))
		for i in 26:
			var x := -7.1 + i * 0.41
			if (i * 7 + h * 5) % 9 == 0:
				continue
			k.flasche(Vector3(x, BODEN + 1.19 + h * 0.46, 26.5), 0.27 + 0.05 * ((i + h) % 3), 0.045, [Color("#3a6a34"), Color("#7a3a20"), Color("#c0c8d0"), Color("#8a2a4a")][(i * 3 + h) % 4])
	# Ausgang mit Licht dahinter
	k.stelle(Vector3(7.6, BODEN, 26.9), 180.0)
	k.stoff = "hell"
	k.quader(Vector3(0, 0, 0), Vector3(2.2, 2.35, 0.03), Color("#e8a060"))
	k.quader(Vector3(0, 2.45, 0.06), Vector3(0.7, 0.24, 0.03), Color("#4fe08a"))
	k.stoff = "matt"
	for s: float in [-1.0, 1.0]:
		k.quader(Vector3(s * 1.17, 0, 0.04), Vector3(0.14, 2.45, 0.16), Color("#3a2a2c"))
	k.stelle(Vector3.ZERO)


# --- Leute, Licht und Dunst -----------------------------------------------

func _stelle_menge() -> void:
	var hinten := Menge.neu(70, [Rect2(-8.6, 9.6, 17.2, 11.2), Rect2(-11.6, 3.0, 1.7, 15.0), Rect2(9.9, 3.0, 1.7, 15.0)] as Array[Rect2], Vector3(0, 0, -2))
	hinten.position.y = BODEN
	var oben := Menge.neu(40, [Rect2(-11.3, 2.0, 1.5, 18.6), Rect2(9.8, 2.0, 1.5, 18.6), Rect2(-9.0, RUECKEN + 0.4, 18.0, 1.5)] as Array[Rect2], Vector3(0, 0, -2), hinten)
	oben.position.y = OBEN
	for m: Menge in [hinten, oben]:
		add_child(m)
		menge.append(m)


func _haenge_licht() -> void:
	for l: Array in [[Vector3(-6, 3.4, 9.5), "#ff4fb4", 4.0, 9.0], [Vector3(6, 3.4, 12.0), "#4fb8ff", 4.0, 9.0], [Vector3(-5, 3.4, 17.5), "#8a5cff", 4.0, 9.0], [Vector3(5, 3.2, 19.5), "#ffa04f", 3.6, 9.0],
		[Vector3(-2, 0.6, 24.2), "#ffa050", 3.0, 7.0], [Vector3(-10.6, 3.6, 8.0), "#ff7ac0", 2.2, 7.0], [Vector3(10.6, 3.6, 14.0), "#7ad0ff", 2.2, 7.0], [Vector3(0, 3.8, 23.5), "#ffc070", 2.6, 9.0]]:
		var o := OmniLight3D.new()
		o.position = l[0]
		o.light_color = Color(l[1])
		o.light_energy = l[2]
		o.omni_range = l[3]
		add_child(o)
	# Lichtkegel im Dunst
	for i in 10:
		var ton: Color = FARBEN[i % 4]
		var k := _strahlkoerper(0.12, 1.5, 6.2, ton, 0.075)
		k.position = Vector3(-7.2 + (i % 5) * 3.6, 4.5, 7.8 if i < 5 else 17.0)
		add_child(k)
		_kegel.append(k)
	# Laser fächern von den Traversen über die Köpfe
	for i in 12:
		var l := _strahlkoerper(0.014, 0.014, 24.0, Color("#5fff8a") if i < 6 else Color("#ff4fd0"), 0.85)
		l.position = Vector3(-6.4 if i < 6 else 6.4, 4.4, 20.6)
		add_child(l)
		_laser.append(l)
	_kugel = Node3D.new()
	_kugel.position = Vector3(3.4, 3.9, 11.5)
	add_child(_kugel)
	Kulisse.haenge_an(_kugel, Kulisse.hole("pult_kugel", 45, func(k: Kulisse) -> void:
		k.rohr(Vector3(0, 0.4, 0), Vector3(0, 2.0, 0), 0.015, Color("#9aa0aa"), 5)
		for y in 9:
			var h := -0.4 + y * 0.1
			var r := sqrt(maxf(0.17 - h * h, 0.0))
			for i in 16:
				var w := TAU * i / 16.0
				k.stoff = "hell" if (i * 5 + y * 3) % 7 == 0 else "matt"
				k.quader(Vector3(cos(w) * r, h - 0.045, sin(w) * r), Vector3(0.09 * r / 0.41 + 0.05, 0.088, 0.05), Color("#dfe8f4"), 0.0, -rad_to_deg(w) + 90.0)
		k.stoff = "matt"))
	# Dunst über der Menge
	for i in 3:
		var q := MeshInstance3D.new()
		var f := QuadMesh.new()
		f.size = Vector2(26, 4.6)
		q.mesh = f
		q.material_override = _dunst([Color("#ff70b0"), Color("#70a0ff"), Color("#ffb070")][i], 0.085)
		q.position = Vector3(0, 1.2, 11.5 + i * 4.5)
		q.rotation.y = PI
		add_child(q)


static func _dunst(ton: Color, kraft: float) -> StandardMaterial3D:
	var g := Gradient.new()
	g.set_color(0, Color(1, 1, 1, 0))
	g.set_color(1, Color(1, 1, 1, 0))
	g.add_point(0.45, Color(1, 1, 1, 1))
	var t := GradientTexture2D.new()
	t.gradient = g
	t.fill_from = Vector2(0, 0)
	t.fill_to = Vector2(0, 1)
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.disable_fog = true
	m.albedo_texture = t
	m.albedo_color = Color(ton, kraft)
	return m


## Leuchtender Körper, der vom Ursprung nach unten läuft: Kegel oder Laser
static func _strahlkoerper(oben: float, unten: float, lang: float, ton: Color, kraft: float) -> Node3D:
	var n := Node3D.new()
	var mi := MeshInstance3D.new()
	var c := CylinderMesh.new()
	c.top_radius = oben
	c.bottom_radius = unten
	c.height = lang
	c.radial_segments = 14 if unten > 0.1 else 5
	c.rings = 1
	c.cap_top = false
	c.cap_bottom = false
	mi.mesh = c
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.position.y = -lang / 2.0
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.disable_fog = true
	m.albedo_color = Color(ton, kraft)
	mi.material_override = m
	n.add_child(mi)
	return n


func _process(delta: float) -> void:
	_uhr += delta
	var ruhig := _stimmung == "muede"
	for i in _kegel.size():
		_kegel[i].rotation = Vector3(sin(_uhr * 0.8 + i * 1.3) * 0.42, 0, cos(_uhr * 0.6 + i * 2.1) * 0.38)
	for i in _laser.size():
		var seite := 1.0 if i < 6 else -1.0
		var n := i % 6
		# Von hinten schräg nach vorn über die Köpfe, der Fächer geht auf und zu
		var hin := Vector3(seite * (n * 0.13 - 0.12) * (1.4 + sin(_uhr * 0.9)), -0.07 - 0.05 * sin(_uhr * 0.7 + seite), -1.0).normalized()
		_laser[i].basis = Basis(Quaternion(Vector3.DOWN, hin))
		_laser[i].visible = not ruhig or n % 3 == 0
	if _kugel:
		_kugel.rotation.y += delta * 0.5
	_passe_an()


## Hinten und oben macht jeder mit, was vorn passiert
func _passe_an() -> void:
	var neu_ := "feiert"
	if film is Schlussfilm:
		var m: int = film.get("_wie_muede")
		neu_ = "feiert" if m < 1 else "halb" if m < 3 else "muede"
	elif film is Eroeffnungsfilm:
		neu_ = {0: "feiert", 1: "still", 2: "lacht"}.get(film.einstellung, "still")
	if neu_ == _stimmung:
		return
	_stimmung = neu_
	for m in menge:
		match neu_:
			"feiert":
				m.nimm_haltung("")
				m.huepfe(7.0, 0.08)
			"still": m.huepfe(7.0, 0.0)
			"lacht":
				m.nimm_haltung("lacht", 1.0, 0.1)
				m.huepfe(16.0, 0.02)
			"halb":
				m.nimm_haltung("muede", 0.5)
				m.huepfe(5.0, 0.04)
			"muede":
				m.nimm_haltung("muede")
				m.huepfe(3.0, 0.005)
