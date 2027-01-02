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

## Hängt die Netze schau_<name> an, je Stoff eins. eigene: Stoff statt des üblichen
func _haenge(name_: String, eigene := {}) -> Array[MeshInstance3D]:
	return _stelle_hin(Handsachen.netze("schau_" + name_), eigene)


func _stelle_hin(netze: Dictionary, eigene: Dictionary) -> Array[MeshInstance3D]:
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
	var saft := func(k: Kulisse) -> void:
		k.streuung = 0.0
		if eckig == Vector2.ZERO:
			k.drehteil(Vector3.ZERO, profil, Color.WHITE, 12)
		else:
			var ringe := profil.map(func(p: Array) -> Array: return k._achteck(eckig.x * p[1], eckig.y * p[1], 0.006 * p[1], p[0]))
			k._ringe(Vector3.ZERO, Basis.IDENTITY, ringe, Color.WHITE)
	_stelle_hin(Kulisse.hole("schau_%s_saft" % name_, 7, saft), {"matt": _saft})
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
	_haenge(art)
	_fuelle(art, [[0.004, 0.026], [0.010, 0.0305], [0.143, 0.0305], [0.168, 0.0235], [0.188, 0.0135], [0.262, 0.0105]], saft, SCHAUM, 0.012, 1.0)
	_glas.set_shader_parameter("mitte", 0.42)


## Kantige Klarglasflasche mit breiten Schultern, rotem Etikett und kurzem Hals: aus jeder Richtung anders als Bier
func _schnapsflasche() -> void:
	hoch = 0.225
	griff = 0.172
	dick = 0.017
	_haenge(art)
	_fuelle(art, [[0.006, 0.92], [0.126, 0.92], [0.142, 0.72], [0.152, 0.40], [0.222, 0.30]], Color("#bfe4f2"), Color("#f2fcff"), 0.0, 0.0, Vector2(0.047, 0.027))
	_glas.set_shader_parameter("mitte", 0.20)


## Bauchige türkise Flasche mit Wacholderzweig und Korken am Band
func _ginflasche() -> void:
	hoch = 0.215
	griff = 0.160
	dick = 0.016
	_haenge(art)
	_fuelle(art, [[0.006, 0.037], [0.014, 0.045], [0.060, 0.050], [0.094, 0.046], [0.118, 0.030], [0.134, 0.0155], [0.212, 0.013]], Color("#a8ecee"), Color("#eaffff"))
	_glas.set_shader_parameter("mitte", 0.34)


func _einmachglas() -> void:
	hoch = 0.135
	griff = 0.055
	dick = 0.046
	_haenge(art)
	_fuelle(art, [[0.006, 0.040], [0.012, 0.043], [0.098, 0.043], [0.113, 0.037], [0.134, 0.037]], Color("#6a9a28"), Color("#b8d860"))


func _dose() -> void:
	hoch = 0.124
	griff = 0.030
	dick = 0.033
	_haenge(art)
	# Durch das Loch sieht man es stehen
	_fuelle(art, [[0.004, 0.022], [0.012, 0.030], [0.105, 0.030], [0.1185, 0.025]], BIER, SCHAUM, 0.01)


func _becher(kippe: bool) -> void:
	hoch = 0.118
	griff = 0.058
	dick = 0.038
	_haenge("becher")
	_fuelle("becher", [[0.005, 0.0272], [0.112, 0.0425]], BIER if not kippe else Color("#a87830"), SCHAUM if not kippe else Color("#d8c08a"), 0.007 if not kippe else 0.0, 0.0)
	if kippe:
		var k := Sache.hole_netz("kippe")
		k.position = Vector3(-0.004, 0.070, -0.012)
		k.rotation_degrees = Vector3(68, 10, 0)
		k.scale = Vector3.ONE * 1.35
		add_child(k)
		_teile.kippe = k


func _haenge_ball() -> void:
	_teile.ball = _haenge("pingpong")[0]
	(_teile.ball as Node3D).position.y = 0.09


func _hugo() -> void:
	hoch = 0.180
	griff = 0.052
	dick = 0.008
	_haenge(art)
	_fuelle(art, [[0.084, 0.008], [0.094, 0.018], [0.113, 0.0345], [0.150, 0.0375], [0.178, 0.031]], Color("#f2e27a"), Color("#fffbe0"), 0.002, 1.0)
	_glas.set_shader_parameter("mitte", 0.22)


## Glaskrug vom Zapfhahn
func _humpen() -> void:
	hoch = 0.155
	griff = 0.070
	dick = 0.042
	_haenge(art)
	_fuelle(art, [[0.015, 0.035], [0.139, 0.0395], [0.152, 0.040]], BIER, SCHAUM, 0.014, 1.0)
	_glas.set_shader_parameter("mitte", 0.08)


func _shake() -> void:
	hoch = 0.268
	griff = 0.090
	dick = 0.040
	_haenge(art)
	_haenge("shake_streifen")
	_teile.sahne = _haenge("shake_sahne")[0]
	_fuelle(art, [[0.022, 0.020], [0.034, 0.026], [0.080, 0.0365], [0.172, 0.0425]], Color("#ff9ac0"), Color("#ffd8e6"), 0.004)
	_glas.set_shader_parameter("mitte", 0.14)


## Joint oder Zigarette. Mundstück unten, Glut oben: hier zeigt +y vom Mund weg.
func _stange(dreh: bool) -> void:
	hoch = 0.100 if dreh else 0.085
	griff = 0.022
	dick = 0.005
	_haenge(art)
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
	_teile.asche = _haenge(art + "_asche")[0]
	(_teile.asche as Node3D).position.y = oben + 0.006
	(_teile.asche as Node3D).scale.y = 0.05


## Kleiner Spiegel mit zwei Linien. Die Tüte liegt daneben.
func _pulver() -> void:
	hoch = 0.0
	griff = 0.0
	dick = 0.010
	_haenge(art)
	_essen = _shader("res://shader/gebissen.gdshader")
	_essen.set_shader_parameter("innen", Color("#ffffff"))
	_haenge("pulver_linie", {"matt": _essen})


## Gerollter Schein
func _schein() -> void:
	hoch = 0.120
	_haenge(art)


func _feuerzeug() -> void:
	hoch = 0.070
	dick = 0.012
	_haenge(art)


func _pilz() -> void:
	hoch = 0.075
	griff = 0.008
	dick = 0.009
	_mach_essbar(Color("#cdbd98"), [[Vector3(0.020, 0.074, 0.0), 0.022], [Vector3(-0.020, 0.070, 0.0), 0.026], [Vector3(0.0, 0.055, 0.0), 0.034]])


## Zweifarbige Kapsel, groß genug für die offene Hand
func _pille() -> void:
	hoch = 0.0
	griff = 0.0
	dick = 0.0
	_haenge(art)


func _mach_essbar(innen: Color, bisse_: Array, netze := Handsachen.netze("schau_" + art)) -> void:
	_essen = _shader("res://shader/gebissen.gdshader")
	_essen.set_shader_parameter("innen", innen)
	_biss_orte = bisse_
	_stelle_hin(netze, {"matt": _essen})


## Pizzastück: Spitze oben am Mund, Rand unten in der Hand
func _pizza() -> void:
	hoch = 0.170
	griff = 0.012
	dick = 0.010
	_mach_essbar(Color("#f8e2a8"), [[Vector3(0.0, 0.176, 0.0), 0.040], [Vector3(0.022, 0.140, 0.0), 0.036], [Vector3(-0.026, 0.122, 0.0), 0.038], [Vector3(0.026, 0.092, 0.0), 0.040]])


func _doener() -> void:
	hoch = 0.165
	griff = 0.045
	dick = 0.030
	_mach_essbar(Color("#c89058"), [[Vector3(-0.030, 0.172, 0.0), 0.036], [Vector3(0.026, 0.166, 0.0), 0.040], [Vector3(-0.020, 0.134, 0.0), 0.040], [Vector3(0.030, 0.124, 0.0), 0.040]])


## Bratwurst im Brötchen, der Senf läuft im Zickzack
func _wurst() -> void:
	hoch = 0.215
	griff = 0.060
	dick = 0.026
	_mach_essbar(Color("#f0c8a0"), [[Vector3(0, 0.218, 0.006), 0.026], [Vector3(0, 0.190, 0.004), 0.034], [Vector3(0, 0.160, 0.0), 0.038]])


## Die Gerichte aus gerichte.gd sind in der Hand dieselben wie am Fundort
func _gericht() -> void:
	var m: Dictionary = Gerichte.MASSE[art]
	hoch = m.hoch
	griff = m.griff
	dick = m.dick
	_mach_essbar(m.innen, m.bisse, Handsachen.netze("gericht_" + art))


## Schale mit Fritten, in drei Griffen geleert. Den Bissen hält die andere Hand.
func _pommes() -> void:
	hoch = 0.080
	griff = 0.020
	dick = 0.040
	_haenge("pommes_schale")
	for g in 3:
		_teile["fritten_%d" % g] = _haenge("pommes_%d" % g)[0]


## Drei Fritten mit Mayo in den Fingern
func _fritten() -> void:
	hoch = 0.070
	_haenge("pommes_bissen")


func _bong() -> void:
	hoch = 0.360
	griff = 0.215
	dick = 0.027
	_haenge(art)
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
