class_name Kurzfilm
extends SubViewportContainer
## Kurze Filme zu den neuen Angriffen: Anlauf 1 s, Tat 2,5 s, dann das Standbild. Alle vier spielen auf derselben kleinen
## Bühne im Look der Messer-Szene, mit der Filmfigur und fünf Gästen. Jeder Ablauf ist eine Funktion der Zeit.
## Auf der Bühne schaut Fistus nach +z, wer ihm gegenübersteht, zu ihm. Die Bühne selbst steht fast quer zur Kamera.

const TAT := 1.0
const STAND := 3.5
const QUER := 76.0
const OPFER := ["gast_11", "gast_08", "gast_07", "gast_15", "gast_20"]
## Einstellungen: ab wann, Kamera von und nach, Ziel von und nach, Sichtfeld. Orte in der Welt, das Letzte ist das Standbild.
const EINSTELLUNGEN := {
	"flasche": [[0.0, Vector3(0.75, 1.25, 2.05), Vector3(0.55, 1.35, 1.75), Vector3(-0.55, 1.62, 0), Vector3(-0.45, 1.70, 0), 42.0],
		[0.86, Vector3(0.10, 1.45, 3.00), Vector3(0.15, 1.35, 2.80), Vector3(0.05, 1.25, 0), Vector3(0.15, 1.15, 0), 42.0],
		[1.62, Vector3(1.00, 1.30, 3.10), Vector3(1.10, 1.25, 2.85), Vector3(0.55, 1.10, 0.1), Vector3(0.75, 1.10, 0.1), 42.0],
		[2.40, Vector3(0.80, 0.80, 3.60), Vector3(1.10, 0.75, 3.40), Vector3(0.95, 0.95, 0.2), Vector3(1.20, 0.85, 0.2), 44.0]],
	"kopfnuss": [[0.0, Vector3(0.10, 1.62, 2.10), Vector3(0.05, 1.66, 1.50), Vector3(-0.10, 1.52, 0), Vector3(-0.08, 1.60, 0), 36.0],
		[1.22, Vector3(-0.25, 1.50, 1.75), Vector3(-0.15, 1.55, 1.60), Vector3(0.20, 1.58, 0), Vector3(0.30, 1.55, 0), 38.0],
		[2.05, Vector3(0.00, 1.60, 1.35), Vector3(0.02, 1.62, 1.10), Vector3(0.34, 1.58, 0), Vector3(0.35, 1.60, 0), 36.0],
		[2.62, Vector3(0.45, 1.10, 3.50), Vector3(0.55, 1.00, 3.30), Vector3(0.40, 0.95, 0), Vector3(0.55, 0.80, 0), 42.0]],
	"packen": [[0.0, Vector3(0.55, 1.15, 2.30), Vector3(0.45, 1.00, 2.10), Vector3(-0.25, 1.35, 0), Vector3(-0.15, 1.65, 0), 54.0],
		[1.10, Vector3(-0.35, 1.45, 2.55), Vector3(-0.25, 1.50, 2.30), Vector3(-0.02, 1.62, 0), Vector3(0.0, 1.66, 0), 48.0],
		[1.85, Vector3(0.85, 1.25, 3.90), Vector3(1.05, 1.15, 3.70), Vector3(0.70, 1.15, 0), Vector3(0.95, 1.05, 0), 46.0],
		[2.62, Vector3(1.50, 1.20, 4.50), Vector3(1.60, 1.10, 4.25), Vector3(1.45, 0.75, 0.3), Vector3(1.50, 0.65, 0.3), 46.0]],
	"faust": [[0.0, Vector3(0.10, 1.50, 2.50), Vector3(0.20, 1.50, 2.20), Vector3(0.05, 1.45, 0), Vector3(0.10, 1.45, 0), 42.0]],
	"stampfen": [[0.0, Vector3(0.80, 0.75, 3.70), Vector3(0.70, 0.60, 3.30), Vector3(-0.35, 1.05, 0), Vector3(-0.35, 0.80, 0), 48.0]],
	"bruellen": [[0.0, Vector3(-0.30, 1.35, 3.20), Vector3(-0.38, 1.45, 2.50), Vector3(-0.42, 1.30, 0), Vector3(-0.44, 1.45, 0), 46.0]],
	"raserei": [[0.0, Vector3(0.12, 1.30, 1.75), Vector3(0.05, 1.52, 0.95), Vector3(0, 1.55, 0), Vector3(0, 1.66, 0), 42.0]],
	"stand": [[0.0, Vector3(0.10, 1.38, 1.85), Vector3(0.10, 1.38, 1.80), Vector3(0, 1.22, 0), Vector3(0, 1.22, 0), 44.0]],
}
const RINGSUM := [Vector3(0.80, 0, 0.72), Vector3(1.25, 0, -0.15), Vector3(-1.05, 0, 0.45), Vector3(0.40, 0, -1.10), Vector3(-0.75, 0, -0.9)]
## Der Amoklauf in schnellen Schnitten: welcher Ablauf, ab wann, bis wann, wo er darin einsteigt und wie schnell er läuft
const AMOK := [["faust", 1.0, 1.55, 0.12, 1.0], ["packen", 1.55, 2.25, 2.05, 1.25], ["stampfen", 2.25, 2.90, 0.05, 1.0], ["bruellen", 2.90, 3.5, 0.0, 1.0]]
## Flasche am Hals in der Faust, der Bauch zeigt zur Daumenseite. Im Film ist sie größer als echt, sonst verschwindet sie in seiner Pranke
const HEIL := Transform3D(Basis(Vector3(0, 1.5, 0), Vector3(1.5, 0, 0), Vector3(0, 0, -1.5)), Vector3(-0.39, -0.050, -0.098))
const HAND_KRAGEN := [Vector3(-0.13, 1.30, 0.50), Vector3(-0.8, 0.9, 0.1), Vector3(0.10, 0.45, 1.0), Vector3(-0.9, 0.35, 0.0)]
const HAND_HOCH := [Vector3(-0.17, 1.72, 0.50), Vector3(-0.8, 1.0, 0.3), Vector3(0.10, 0.85, 0.75), Vector3(-0.85, 0.2, 0.2)]
const HAND_HINTEN := [Vector3(-0.38, 1.80, 0.12), Vector3(-0.9, 1.1, -0.4), Vector3(0.0, 1.0, 0.25), Vector3(-0.85, 0.2, 0.2)]
const HAND_WIRFT := [Vector3(-0.10, 1.45, 0.66), Vector3(-0.8, 1.0, 0.2), Vector3(0.10, 0.05, 1.0), Vector3(-0.3, 0.9, 0.1)]
const HAND_ZEIGT := [Vector3(-0.36, 1.46, 0.30), Vector3(-0.8, 0.8, 0.0), Vector3(0.25, 1.0, 0.10), Vector3(-0.25, 0.05, 1)]
## Kragen über den Füßen
const KRAGEN := 1.46

var angriff := ""
var zeit := 0.0
var tafel: KurzfilmTafel
var figur: Filmfigur
var gaeste: Array[Figur] = []
## Was schon passiert ist, damit es je Ablauf nur einmal kommt
var _war := {}
var _ablauf := ""
var _buehne: SubViewport
var _akt := Node3D.new()
var _kamera: Camera3D
var _linse: CameraAttributesPractical
var _umwelt: Environment
var _haupt: SpotLight3D
## Flasche heil und gebrochen, beide in seiner rechten Hand
var _heil: Node3D
var _bruch: Node3D
var _fliegt := []
var _lachen: Array[Node3D] = []
var _nase: Node3D
var _ruck := 0.0
## Unter 1 läuft das Fliegende in Zeitlupe
var _lupe := 1.0
var _rot: Array[StandardMaterial3D] = [_farbe(Color("#c4161c")), _farbe(Blut.FARBEN[0])]
var _zufall := RandomNumberGenerator.new()


static func neu(angriff_: String) -> Kurzfilm:
	var f := Kurzfilm.new()
	f.angriff = angriff_
	f.name = "Kurzfilm"
	f.stretch = true
	f.set_anchors_preset(Control.PRESET_FULL_RECT)
	f.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return f


func _ready() -> void:
	# Das Bild deckt alles ab, die Zone dahinter muss niemand malen
	add_to_group("filmbild")
	get_viewport().disable_3d = true
	_zufall.seed = 7
	_baue_buehne()
	_baue_leute()
	_beginne("faust" if angriff == "raserei" else angriff)
	schritt(0.0)


func _exit_tree() -> void:
	remove_from_group("filmbild")
	if get_tree().get_nodes_in_group("filmbild").all(func(n: Node) -> bool: return n.get_viewport() != get_viewport()):
		get_viewport().disable_3d = false


func _strahler(ort: Vector3, ziel: Vector3, ton: Color, kraft: float, winkel: float) -> SpotLight3D:
	var l := SpotLight3D.new()
	l.light_color = ton
	l.light_energy = kraft
	l.spot_angle = winkel
	l.spot_range = 10.0
	l.spot_attenuation = 0.6
	l.light_specular = 0.25
	_buehne.add_child(l)
	l.look_at_from_position(ort, ziel)
	return l


func _baue_buehne() -> void:
	_buehne = SubViewport.new()
	_buehne.own_world_3d = true
	_buehne.msaa_3d = Viewport.MSAA_4X
	_buehne.handle_input_locally = false
	add_child(_buehne)
	_umwelt = Environment.new()
	_umwelt.background_mode = Environment.BG_COLOR
	_umwelt.background_color = Color("#1c1214")
	_umwelt.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	_umwelt.ambient_light_color = Color("#7a604c")
	_umwelt.ambient_light_energy = 0.7
	_umwelt.reflected_light_source = Environment.REFLECTION_SOURCE_DISABLED
	_linse = CameraAttributesPractical.new()
	_linse.dof_blur_far_enabled = true
	_linse.dof_blur_far_transition = 1.8
	_linse.dof_blur_amount = 0.14
	_kamera = Camera3D.new()
	_kamera.environment = _umwelt
	_kamera.attributes = _linse
	_kamera.near = 0.02
	_buehne.add_child(_kamera)
	_kamera.current = true
	_haupt = _strahler(Vector3(-0.6, 3.6, 3.2), Vector3(0.5, 1.0, 0), Messerszene.WARM, 2.6, 36.0)
	_haupt.shadow_enabled = true
	_haupt.shadow_bias = 0.02
	_haupt.shadow_normal_bias = 0.6
	_strahler(Vector3(-2.2, 2.6, -1.9), Vector3(0, 1.4, 0), Messerszene.RAND_LINKS, 2.0, 40.0)
	_strahler(Vector3(3.2, 2.5, -1.7), Vector3(0.9, 1.2, 0), Messerszene.RAND_RECHTS, 1.8, 40.0)
	for x: float in [-4.6, 0.0, 4.6]:
		var l := OmniLight3D.new()
		l.position = Vector3(x, 2.6, -4.4)
		l.light_color = [Color("#ff5fae"), Color("#ffb060"), Color("#5fb0e0")][int(signf(x)) + 1]
		l.light_energy = 2.6
		l.omni_range = 5.5
		_buehne.add_child(l)
	Kulisse.haenge_an(_buehne, Kulisse.hole("messer_club", 23, Messerszene._clubkulisse))
	var menge := Menge.neu(34, [Rect2(-5.2, -4.5, 10.4, 1.5)] as Array[Rect2], Vector3.ZERO)
	_buehne.add_child(menge)
	menge.huepfe(0.0, 0.0)


func _baue_leute() -> void:
	_buehne.add_child(_akt)
	figur = Filmfigur.neu()
	_akt.add_child(figur)
	_heil = Node3D.new()
	_heil.add_child(Sache.hole_netz("flasche_gruen"))
	_bruch = Node3D.new()
	_bruch.add_child(Sache.hole_netz("flasche_gruen_ohne_boden"))
	for f: Node3D in [_heil, _bruch]:
		figur.gib(f, "Right")
		f.transform = HEIL
		# Durchsichtiges Glas geht vor der bunten Menge unter, im Film ist es deckend grün
		var m := f.get_child(0) as MeshInstance3D
		m.set_surface_override_material(m.mesh.get_surface_count() - 1, _farbe(Color("#2fa04a")))
	for n: String in OPFER:
		var g := Figur.spielfigur(n)
		g.scale = Vector3.ONE * float(Gast.MODELLE[n][0]) / 1.8
		_akt.add_child(g)
		g.process_mode = Node.PROCESS_MODE_DISABLED
		gaeste.append(g)


# ---------- Je Bild ----------

func schritt(delta: float) -> void:
	zeit += delta
	if zeit >= STAND:
		_steh(zeit - STAND)
		return
	if angriff != "raserei":
		_spiele_ab(angriff, zeit, delta)
		return
	if zeit < TAT:
		_bruelle(zeit, delta)
		return
	for a: Array in AMOK:
		if zeit >= a[1] and zeit < a[2]:
			if not _war.has("amok_" + a[0]):
				_beginne(a[0])
				_roete(0.6)
				_war["amok_" + a[0]] = true
				Ton.spiele("basstrommel")
			_spiele_ab(a[0], a[3] + (zeit - a[1]) * a[4], delta)


func _spiele_ab(name_: String, t: float, delta: float) -> void:
	_lupe = 1.0
	figur.position = Vector3.ZERO
	_akt.rotation.y = deg_to_rad(QUER)
	_akt.position = Vector3(-0.45, 0, 0)
	call("_tat_" + name_, t)
	figur.zeige(delta)
	_bewege_fliegendes(delta * _lupe)
	_filme(name_, t, delta)


## Alles auf Anfang für einen Ablauf
func _beginne(name_: String) -> void:
	_ablauf = name_
	_war.clear()
	for l: Array in [_fliegt.map(func(f: Array) -> Node: return f[0]), _lachen]:
		for n: Node in l:
			n.queue_free()
	_fliegt.clear()
	_lachen.clear()
	if _nase:
		_nase.queue_free()
		_nase = null
	_ruck = 0.0
	figur.arm_los("Left")
	figur.arm_los("Right")
	for k: String in ["Hips", "Spine"]:
		figur.dreh(k, Vector3.ZERO)
	for k: String in ["mund", "froh", "kraus", "staunen", "schief"]:
		figur.set(k, 0.0)
	figur.zorn = 1.0
	figur.kopfhaltung = Vector3.ZERO
	figur.handform("Left", "faust")
	figur.handform("Right", "griff" if name_ == "flasche" else "faust")
	_heil.visible = name_ == "flasche"
	_bruch.visible = false
	var orte: Array = {"flasche": [Vector3(0, 0, 0.92), Vector3(0.28, 0, 1.85), Vector3(-0.22, 0, 2.45), Vector3(1.25, 0, 2.9), Vector3(1.45, 0, 0.9)],
		"faust": [Vector3(0, 0, 0.95), Vector3(0.9, 0, 1.9), Vector3(1.3, 0, 0.4), Vector3(1.3, 0, 2.7), Vector3(1.9, 0, 1.2)],
		"kopfnuss": [Vector3(0, 0, 0.72), Vector3(1.25, 0, 1.6), Vector3(1.45, 0, 0.2), Vector3(1.5, 0, 2.5), Vector3(1.9, 0, 0.9)],
		"packen": [Vector3(0, 0, 0.62), Vector3(0.05, 0, 2.55), Vector3(0.62, 0, 2.75), Vector3(-0.42, 0, 2.85), Vector3(0.30, 0, 3.25)],
		"stampfen": RINGSUM, "bruellen": RINGSUM}[name_]
	for i in gaeste.size():
		gaeste[i].position = orte[i]
		gaeste[i].rotation = Vector3(0, [0.0, 0.15, -0.2, 0.5, 0.7][i], 0)
		gaeste[i].visible = true
		_miene(gaeste[i], "angst")


## Einmal je Ablauf, sobald t den Moment erreicht. Wer später einsteigt, verpasst, was lange vorbei ist.
func _jetzt(name_: String, t: float, wann: float) -> bool:
	if t < wann or _war.has(name_):
		return false
	_war[name_] = true
	return t < wann + 0.2


func _miene(g: Figur, art: String) -> void:
	if g.mimik:
		g.mimik.zeige(art, 99.0)
		g.mimik.schritt(1.0)


## Stellt einen Gast auf diese Stelle seiner Bewegung
func _haltung(g: Figur, clip: String, t: float) -> void:
	var name_ := Bewegungen.clip(clip)
	if g.unten.current_animation != name_:
		g.unten.play(name_, 0.0, 0.0)
	var lang := Bewegungen.laenge(clip)
	var endlos := g.unten.get_animation(name_).loop_mode != Animation.LOOP_NONE
	g.unten.seek(fposmod(t, lang) if endlos else clampf(t, 0.0, lang - 0.001), true)


## Fistus schlägt so zu, dass der Treffer des Clips genau auf den Moment fällt. Davor holt er lange aus.
func _schlage(clip: String, t: float, wann: float, ausholen := 0.4, tempo := 1.0) -> void:
	var treffer := Bewegungen.laenge(clip) * Figur.treffermoment(clip)
	var z := treffer * smoothstep(0.0, 1.0, (t - wann + ausholen) / ausholen) if t < wann else treffer + (t - wann) * tempo
	figur.clip(clip, z, 0.0)


## Kurzer Halt im Treffer
static func _halt(t: float, wann: float, dauer := 0.08) -> float:
	return t if t < wann else maxf(wann, t - dauer)


func _filme(name_: String, t: float, delta: float) -> void:
	var alle: Array = EINSTELLUNGEN[name_]
	var n := 0
	while n + 1 < alle.size() and t >= alle[n + 1][0]:
		n += 1
	var e: Array = alle[n]
	var bis: float = alle[n + 1][0] if n + 1 < alle.size() else (TAT if name_ == "raserei" else KurzfilmTafel.DAUER if name_ == "stand" else STAND)
	var w := smoothstep(0.0, 1.0, (t - e[0]) / maxf(bis - e[0], 0.1))
	_ruck = move_toward(_ruck, 0.0, delta * 0.28)
	var wackel := Vector3(sin(zeit * 71.0), sin(zeit * 83.0 + 1.0), 0) * _ruck + Vector3(sin(zeit * 1.3), sin(zeit * 1.9), 0) * 0.006
	var von: Vector3 = (e[1] as Vector3).lerp(e[2], w)
	var ziel: Vector3 = (e[3] as Vector3).lerp(e[4], w)
	_kamera.look_at_from_position(von + wackel, ziel + wackel * 0.6)
	_kamera.fov = e[5]
	_linse.dof_blur_far_distance = von.distance_to(ziel) + 1.3


# ---------- Die Abläufe ----------

## Erst zerbricht die Flasche am Kopf, dann sticht er mit dem Rest zu. Drei gehen zu Boden, jeder anders.
func _tat_flasche(t: float) -> void:
	var g := gaeste
	if _jetzt("bricht", t, TAT):
		Ton.spiele("glas_splittert")
		Ton.spiele("schlag_schwer")
		_ruck = 0.06
		_miene(g[0], "schmerz")
		_wirf("scherbe", 10, Vector3(0, 1.72, 0.80), Vector3(0, 1.7, 0.9), 1.7)
		_spritze(Vector3(0, 1.68, 0.86), Vector3(0, 0.8, 0.8), 40)
	_heil.visible = t < TAT
	_bruch.visible = t >= TAT
	for s: Array in [[1, 1.98, Vector3(0.24, 1.18, 1.62)], [2, 2.76, Vector3(-0.18, 1.18, 2.20)]]:
		if _jetzt("sticht_%d" % s[0], t, s[1]):
			Ton.spiele("stich")
			Ton.spiele("blut_spritzt")
			_ruck = 0.035
			_miene(g[s[0]], "schmerz")
			_spritze(s[2], Vector3(-0.3, 0.6, -0.9), 34)
			_spritze(s[2], Vector3(-0.9, 0.7, 0.3), 26)
	if _jetzt("faellt", t, 1.75):
		Ton.spiele("koerper_faellt")
		_lache(Vector3(0.1, 0, 1.6), 0.5)
	if _jetzt("faellt_2", t, 2.75):
		Ton.spiele("koerper_faellt")
		_lache(Vector3(0.3, 0, 2.5), 0.45)
	# Fistus: ausholen, zwei Schritte in die Gruppe, jeder mit einem Stich
	if t < 1.55:
		_schlage("hieb", _halt(t, TAT), TAT, 1.0, 1.1)
	elif t < 2.38:
		_schlage("stich", _halt(t, 1.98), 1.98, 0.42, 1.2)
	else:
		_schlage("stich", _halt(t, 2.76), 2.76, 0.38, 1.0)
	# Der rechte Arm schlägt von oben zu und sticht danach zweimal nach vorn
	var wege := [[0.0, Vector3(-0.30, 1.20, 0.30), 70.0], [0.55, Vector3(-0.34, 1.92, 0.02), 10.0], [0.86, Vector3(-0.34, 1.96, -0.04), -10.0], [TAT, Vector3(-0.08, 1.80, 0.50), 160.0], [TAT + 0.08, Vector3(-0.08, 1.78, 0.50), 160.0],
		[1.30, Vector3(-0.05, 1.22, 0.52), 185.0], [1.72, Vector3(-0.34, 1.12, 0.02), 150.0], [1.98, Vector3(0.0, 1.22, 0.64), 165.0], [2.10, Vector3(0.0, 1.20, 0.62), 165.0],
		[2.48, Vector3(-0.34, 1.16, 0.0), 150.0], [2.76, Vector3(-0.08, 1.24, 0.64), 165.0], [2.90, Vector3(-0.08, 1.22, 0.62), 165.0], [3.4, Vector3(-0.28, 1.25, 0.36), 120.0]]
	var n := 0
	while n + 2 < wege.size() and t >= wege[n + 1][0]:
		n += 1
	var w := smoothstep(0.0, 1.0, (t - wege[n][0]) / (wege[n + 1][0] - wege[n][0]))
	var hand: Vector3 = (wege[n][1] as Vector3).lerp(wege[n + 1][1], w)
	var neigt := deg_to_rad(lerpf(wege[n][2], wege[n + 1][2], w))
	figur.arm("Right", hand, Vector3(-0.8, hand.y - 0.35, -0.2), Vector3(0, cos(neigt), sin(neigt)), Vector3(-1, 0, 0))
	figur.position = Vector3(0, 0, 0.72 * smoothstep(1.5, 1.95, t) + 0.62 * smoothstep(2.3, 2.72, t))
	_tobe(t, TAT)
	_haltung(g[0], "erschrecken" if t < TAT else "treffer_kopf" if t < 1.22 else "umfallen_1", t if t < TAT else t - TAT if t < 1.22 else (t - 1.22) * 2.6)
	_haltung(g[1], "erschrecken" if t < 1.98 else "treffer_bauch" if t < 2.25 else "umfallen_2", t + 0.4 if t < 1.98 else t - 1.98 if t < 2.25 else (t - 2.25) * 1.3)
	_haltung(g[2], "aengstlich" if t < 2.76 else "treffer_brust" if t < 2.98 else "umfallen_3", t if t < 2.76 else t - 2.76 if t < 2.98 else 0.2 + (t - 2.98) * 3.2)
	_gaffe([3, 4], t, TAT)


## Stirn auf Nase. Die Zähne fliegen in Zeitlupe, er steht noch kurz und kippt dann um wie ein Brett.
func _tat_kopfnuss(t: float) -> void:
	var g := gaeste[0]
	const KNALL := 1.15
	if _jetzt("knallt", t, KNALL):
		Ton.spiele("kopfnuss")
		Ton.spiele("kopf_kracht")
		_ruck = 0.07
		_miene(g, "schmerz")
		_wirf("zahn", 7, Vector3(0, 1.60, 0.55), Vector3(-0.9, 1.5, 0.35), 2.4)
		_spritze(Vector3(0, 1.62, 0.55), Vector3(-0.5, 0.8, 0.4), 36)
		_blute(g)
	if _jetzt("zahn", t, 2.0):
		Ton.spiele("zahn_faellt")
	_lupe = 0.35 if t > KNALL + 0.06 and t < 2.05 else 1.0
	_schlage("kopfnuss", _halt(t, KNALL, 0.12), KNALL, 1.0, 0.7)
	_tobe(t, KNALL)
	if t < KNALL:
		_haltung(g, "aengstlich", t)
	elif t < KNALL + 0.75:
		_haltung(g, "treffer_kopf", (t - KNALL) * 0.5)
	else:
		_haltung(g, "stehen", t)
	if t > 1.95:
		# Er lässt ihn los und schaut zu, wie er wankt
		figur.clip("stehen", t, 0.0)
		figur.position.z = -0.30
	var kippt := clampf((t - 2.72) / 0.52, 0.0, 1.0)
	g.position = Vector3(0, 0, 0.72 + 0.10 * smoothstep(KNALL, KNALL + 0.2, t))
	var wankt := smoothstep(KNALL, KNALL + 0.4, t) * (1.0 - kippt)
	g.rotation = Vector3(0.05 * sin(t * 8.0) * wankt, 0.75 * smoothstep(1.6, 2.0, t), 0.07 * sin(t * 6.0) * wankt)
	g.rotation.x += kippt * kippt * PI / 2.0 - 0.05 * sin(clampf((t - 3.24) / 0.2, 0.0, 1.0) * PI)
	if _jetzt("liegt", t, 3.24):
		Ton.spiele("koerper_faellt")
		_ruck = 0.05
	_gaffe([1, 2, 3, 4], t, KNALL)


## Hebt einen am Kragen hoch, holt aus und wirft ihn in seine Freunde
func _tat_packen(t: float) -> void:
	var g := gaeste[0]
	const LOS := 2.22
	const KNALL := 2.62
	if _jetzt("packt", t, 0.30):
		Ton.spiele("griff_ton")
		_miene(g, "angst")
	var h := Messerszene._zwischen(HAND_KRAGEN, HAND_HOCH, (t - 0.38) / 0.55)
	if t > 1.80:
		h = Messerszene._zwischen(HAND_HOCH, HAND_HINTEN, (t - 1.80) / 0.25)
	if t > 2.05:
		h = Messerszene._zwischen(HAND_HINTEN, HAND_WIRFT, (t - 2.05) / 0.17)
	if t < 0.30:
		h[0] += Vector3(-0.10, -0.25, -0.30) * (1.0 - smoothstep(0.0, 0.30, t))
	h[0] += Vector3(0.012 * sin(t * 23.0), 0.010 * sin(t * 31.0), 0) * smoothstep(0.6, 1.0, t) * smoothstep(1.9, 1.7, t)
	figur.clip("breitbeinig", t, 0.0)
	figur.arm("Right", h[0], h[1], h[2], h[3])
	figur.handform("Right", "offen" if t < 0.28 or t > LOS else "faust")
	var wirft := smoothstep(2.05, 2.25, t)
	var holt := smoothstep(1.80, 2.02, t) * (1.0 - wirft)
	figur.dreh("Spine", Vector3(-0.10 * holt + 0.22 * wirft, -0.35 * holt + 0.40 * wirft, 0))
	figur.position.z = 0.25 * wirft
	_tobe(t, 2.0)
	if t < LOS:
		var kragen: Vector3 = figur.position + h[0] + (h[2] as Vector3).normalized() * 0.09
		g.position = Vector3(kragen.x, maxf(kragen.y - KRAGEN * g.scale.y, 0.0), kragen.z + 0.10)
		g.rotation = Vector3(0.10 * sin(t * 9.0) * smoothstep(0.5, 0.9, t), 0, 0.08 * sin(t * 7.0)) + Vector3(-0.5 * holt, 0, 0)
		_haltung(g, "aengstlich" if t < 0.5 else "panik", t)
	else:
		if _jetzt("fliegt", t, LOS):
			Ton.spiele("platte_flug")
		var f := clampf((t - LOS) / (KNALL - LOS), 0.0, 1.0)
		var aus := maxf(t - KNALL, 0.0)
		g.position = Vector3(-0.05, 0.62 + 0.75 * f - 0.55 * f * f, 0.70 + 0.35 * f) + Vector3(0, -2.4 * aus * aus, 0.55 * minf(aus * 1.6, 1.0))
		g.position.y = maxf(g.position.y, 0.16)
		# Rücklings mit dem Kopf voran in die Gruppe
		g.rotation = Vector3(PI / 2.0 * smoothstep(0.0, 0.6, f), 0, 0.5 * f)
		_haltung(g, "panik", t)
	if _jetzt("kegelt", t, KNALL):
		Ton.spiele("schlag_schwer")
		Ton.spiele("koerper_faellt")
		Ton.spiele("stuhl_scheppert")
		_ruck = 0.07
		_spritze(Vector3(0, 1.2, 2.4), Vector3(-0.5, 0.9, -0.2), 30)
		_wirf("zahn", 4, Vector3(0, 1.4, 2.4), Vector3(-0.8, 1.6, 0.2), 1.6)
		for i in range(1, 5):
			_miene(gaeste[i], "schmerz")
	# Wie Kegel, jeder in eine andere Richtung
	var weg := [Vector3.ZERO, Vector3(0.15, 0, 1.0), Vector3(0.9, 0, 0.5), Vector3(-0.30, 0, 0.9), Vector3(0.45, 0, 1.0)]
	var ab := [Vector3.ZERO, Vector3(0.05, 0, 2.55), Vector3(0.62, 0, 2.75), Vector3(-0.42, 0, 2.85), Vector3(0.30, 0, 3.25)]
	for i in range(1, 5):
		var spaet: float = KNALL + [0.0, 0.0, 0.06, 0.05, 0.14][i]
		if t < spaet:
			_haltung(gaeste[i], "streiten" if t < 1.3 else "erschrecken", t + i * 0.4)
		else:
			var u: float = t - spaet
			gaeste[i].position = ab[i] + weg[i] * smoothstep(0.0, 0.5, u) + Vector3(0, 0.35 * sin(clampf(u / 0.45, 0.0, 1.0) * PI), 0)
			_haltung(gaeste[i], ["", "umfallen_2", "umfallen_1", "umfallen_3", "umfallen_2"][i], u * [0.0, 1.0, 2.8, 3.0, 0.9][i])


## Nur im Amoklauf: ein Schwinger mit der blanken Faust
func _tat_faust(t: float) -> void:
	const KNALL := 0.42
	if _jetzt("sitzt", t, KNALL):
		Ton.spiele("schlag_schwer")
		_ruck = 0.06
		_miene(gaeste[0], "schmerz")
		_wirf("zahn", 3, Vector3(0, 1.6, 0.8), Vector3(-0.8, 1.4, 0.6), 1.8)
		_spritze(Vector3(0, 1.62, 0.8), Vector3(-0.5, 0.7, 0.8), 34)
	_schlage("schwinger", _halt(t, KNALL), KNALL, 0.30, 1.2)
	_tobe(t, KNALL)
	_haltung(gaeste[0], "aengstlich" if t < KNALL else "umfallen_2", t if t < KNALL else t - KNALL)
	_gaffe([1, 2, 3, 4], t, 0.0)


## Er springt und landet, die Welle wirft alle ringsum um
func _tat_stampfen(t: float) -> void:
	const KNALL := 0.28
	_akt.rotation.y = 0.0
	if _jetzt("landet", t, KNALL):
		Ton.spiele("container_aufprall")
		_ruck = 0.09
		for g in gaeste:
			_miene(g, "schmerz")
		var ring := MeshInstance3D.new()
		var form := TorusMesh.new()
		form.inner_radius = 0.86
		form.outer_radius = 1.0
		form.rings = 14
		form.ring_segments = 4
		ring.mesh = form
		ring.material_override = _farbe(Color("#ffd9a0"))
		_akt.add_child(ring)
		_lachen.append(ring)
	var hoch := sin(PI * clampf(t / KNALL, 0.0, 1.0)) if t < KNALL else 0.0
	figur.position.y = 0.55 * hoch
	figur.clip("stampfen", Bewegungen.laenge("stampfen") * clampf(0.5 * t / KNALL, 0.0, 1.0), 0.0)
	_tobe(t, KNALL)
	if t >= KNALL and not _lachen.is_empty():
		var w := 0.5 + (t - KNALL) * 7.0
		(_lachen[0] as Node3D).scale = Vector3(w, 0.5, w)
	for i in gaeste.size():
		var ort: Vector3 = RINGSUM[i]
		gaeste[i].rotation = Vector3(0, atan2(ort.x, ort.z), 0)
		gaeste[i].position = ort * (1.0 + 0.9 * maxf(t - KNALL, 0.0))
		_haltung(gaeste[i], "aengstlich" if t < KNALL else "umfallen_2", t if t < KNALL else (t - KNALL) * 1.3)


## Er brüllt, und alle laufen
func _tat_bruellen(t: float) -> void:
	_akt.rotation.y = 0.0
	if _jetzt("laut", t, 0.05) and Spiel.fistus:
		Ton.stimme(Spiel.fistus, "bruellen")
	figur.clip("bruellen", Bewegungen.laenge("bruellen") * clampf(0.3 + t * 0.7, 0.0, 1.0), 0.0)
	_tobe(t + 0.2, 0.15)
	_ruck = maxf(_ruck, 0.02)
	for i in gaeste.size():
		var ort: Vector3 = RINGSUM[i]
		gaeste[i].rotation = Vector3(0, atan2(-ort.x, -ort.z), 0)
		gaeste[i].position = ort * (1.0 + 2.2 * t)
		_haltung(gaeste[i], "panik", t + i * 0.21)


## Er brüllt in die Kamera, alles wird rot
func _bruelle(t: float, delta: float) -> void:
	if _jetzt("bruellt", t, 0.12):
		Ton.spiele("wut_kessel")
		if Spiel.fistus:
			Ton.stimme(Spiel.fistus, "bruellen")
	_akt.rotation.y = 0.0
	_akt.position = Vector3.ZERO
	var wut := smoothstep(0.15, 0.40, t)
	_ruck = maxf(_ruck, 0.016 * wut)
	figur.clip("faeuste_hoch", t, 0.0)
	figur.dreh("Spine", Vector3(0.20 - 0.30 * wut, 0, 0))
	figur.kopfhaltung = Vector3(0.30 - 0.36 * wut, 0, 0.05 * sin(t * 40.0) * wut)
	figur.blick = _kamera.position
	figur.zorn = 1.0
	figur.kraus = wut
	figur.mund = wut
	figur.zittern = wut
	_heil.visible = false
	_roete(wut)
	for i in gaeste.size():
		gaeste[i].position = [Vector3(-1.3, 0, -1.5), Vector3(-0.65, 0, -2.0), Vector3(0.75, 0, -1.9), Vector3(1.35, 0, -1.5), Vector3(2.0, 0, -2.2)][i]
		gaeste[i].rotation = Vector3(0, PI + [0.6, 0.2, -0.2, -0.6, -0.7][i], 0)
		_haltung(gaeste[i], "erschrecken", t + i * 0.3)
	figur.zeige(delta)
	_filme("raserei", t, delta)


func _roete(anteil: float) -> void:
	_haupt.light_color = Messerszene.WARM.lerp(Color("#ff7a5a"), anteil)
	_umwelt.ambient_light_color = Color("#7a604c").lerp(Color("#a03c34"), anteil)
	_umwelt.background_color = Color("#1c1214").lerp(Color("#4a1014"), anteil)


## Sein Gesicht beim Zuschlagen: Zähne zusammen, im Treffer brüllt er
func _tobe(t: float, wann: float) -> void:
	var laut := smoothstep(wann - 0.15, wann, t) * smoothstep(wann + 1.1, wann + 0.6, t)
	figur.zorn = 1.0
	figur.kraus = 0.5 + 0.5 * laut
	figur.mund = 0.10 + 0.75 * laut
	figur.blick = _akt.global_transform * Vector3(0, 1.55, 3.0)


## Die anderen gehen einen Schritt zurück
func _gaffe(wer: Array, t: float, wann: float) -> void:
	for i: int in wer:
		_haltung(gaeste[i], "aengstlich" if t < wann else "erschrecken", t + i * 0.37)


# ---------- Standbild ----------

func _steh(t: float) -> void:
	if not _war.has("stand"):
		_beginne(angriff if angriff != "raserei" else "faust")
		_war["stand"] = true
		_stelle_auf()
	_ruck = 0.0
	_filme("stand", t, 0.0)
	if tafel:
		tafel.zeige(t)


## Fistus von vorn über dem Band, hinter ihm das Ergebnis
func _stelle_auf() -> void:
	_akt.position = Vector3.ZERO
	_akt.rotation = Vector3.ZERO
	figur.position = Vector3.ZERO
	figur.dreh("Spine", Vector3.ZERO)
	figur.zorn = 0.55
	figur.kraus = 0.2
	figur.mund = 0.25
	figur.froh = 1.0
	figur.zittern = 0.0
	figur.blick = Vector3(0.10, 1.5, 1.85)
	figur.clip("breitbeinig", 0.4, 0.0)
	var links := [Vector3(0.30, 1.36, 0.30), Vector3(0.8, 0.8, 0.0), Vector3(-0.35, 1.0, 0.15), Vector3(0.3, 0.05, 1)]
	var orte := [Vector3(-1.05, 0, -1.0), Vector3(-0.62, 0, -1.7), Vector3(0.75, 0, -1.6), Vector3(1.15, 0, -1.0), Vector3(1.75, 0, -1.9)]
	for i in gaeste.size():
		gaeste[i].position = orte[i]
		gaeste[i].rotation = Vector3(0, PI + [0.7, 0.3, -0.3, -0.7, -0.7][i], 0)
		_haltung(gaeste[i], "erschrecken", 0.5 + i * 0.35)
	figur.arm("Left", links[0], links[1], links[2], links[3])
	match angriff:
		"flasche":
			_heil.visible = false
			_bruch.visible = true
			figur.arm("Right", HAND_ZEIGT[0], HAND_ZEIGT[1], Vector3(0.96, 0.20, 0.10), Vector3(-0.10, 0.05, 1))
			figur.kopfhaltung = Vector3(0.04, -0.08, 0.08)
			_miene(gaeste[0], "schmerz")
		"kopfnuss":
			# Er zeigt auf seine Stirn, daneben hält sich einer kaum noch auf den Beinen
			figur.arm("Right", Vector3(-0.30, 1.66, 0.22), Vector3(-0.9, 1.2, 0.0), Vector3(0.90, 0.42, -0.10), Vector3(-0.2, 0.2, 1))
			figur.handform("Right", "zeigen")
			figur.arm_los("Left")
			figur.kopfhaltung = Vector3(0.22, 0.06, -0.05)
			gaeste[0].position = Vector3(0.62, 0, -0.35)
			gaeste[0].rotation = Vector3(0, PI - 0.35, 0.12)
			_haltung(gaeste[0], "benommen", 0.3)
			_miene(gaeste[0], "schmerz")
			_blute(gaeste[0])
		"packen":
			# Einer hängt noch an seiner Hand
			figur.arm("Right", Vector3(-0.50, 1.55, 0.22), Vector3(-0.8, 0.9, 0.0), Vector3(-0.30, 0.95, 0.15), Vector3(-0.2, 0.0, 1))
			figur.kopfhaltung = Vector3(0.0, -0.10, 0.06)
			gaeste[0].position = Vector3(-0.62, 1.58 - KRAGEN * gaeste[0].scale.y, 0.10)
			gaeste[0].rotation = Vector3(0, PI + 0.45, 0.06)
			_haltung(gaeste[0], "panik", 0.2)
		"raserei":
			_roete(0.8)
			figur.froh = 0.0
			figur.zorn = 1.0
			figur.kraus = 1.0
			figur.mund = 1.0
			figur.arm("Right", Vector3(-0.42, 1.52, 0.26), Vector3(-0.8, 0.9, 0.0), Vector3(0.10, 1.0, 0.0), Vector3(0.0, 0.0, -1))
			figur.arm("Left", Vector3(0.42, 1.52, 0.26), Vector3(0.8, 0.9, 0.0), Vector3(-0.10, 1.0, 0.0), Vector3(0.0, 0.0, -1))
	# Die Finger sollen im Standbild schon liegen
	for i in 12:
		figur.zeige(0.05)


# ---------- Blut, Zähne, Scherben ----------

## Comic-Blut aus denselben eckigen Dreiecken wie im Spiel, nur größer. Ort und Richtung auf der Bühne
func _spritze(ort: Vector3, richtung: Vector3, anzahl: int) -> void:
	for i in anzahl:
		var m := MeshInstance3D.new()
		m.mesh = Blut._dreieck()
		m.material_override = _rot[i % 2]
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		m.scale = Vector3.ONE * (_zufall.randf_range(0.08, 0.13) if i % 4 == 0 else _zufall.randf_range(0.035, 0.08))
		m.rotation = Vector3(_zufall.randf() * TAU, _zufall.randf() * TAU, 0)
		m.position = ort + _streu() * 0.06
		_akt.add_child(m)
		var weit := richtung.normalized() * _zufall.randf_range(0.5, 3.2) + _streu() * 0.8 + Vector3.UP * 0.5
		_fliegt.append([m, weit, _streu() * 9.0])


func _streu() -> Vector3:
	return Vector3(_zufall.randf_range(-1, 1), _zufall.randf_range(-1, 1), _zufall.randf_range(-1, 1))


func _wirf(name_: String, zahl: int, ort: Vector3, richtung: Vector3, gross: float) -> void:
	for i in zahl:
		var n := Sache.hole_netz(name_)
		n.scale = Vector3.ONE * gross
		n.position = ort
		_akt.add_child(n)
		var streu := Vector3(_zufall.randf_range(-1, 1), _zufall.randf_range(-0.5, 0.9), _zufall.randf_range(-1, 1)) * 0.9
		_fliegt.append([n, richtung * _zufall.randf_range(0.8, 1.7) + streu, Vector3(_zufall.randf_range(-9, 9), _zufall.randf_range(-9, 9), 5)])


## Fleck am Boden, der sich ausbreitet
func _lache(ort: Vector3, radius: float) -> void:
	var l := Node3D.new()
	l.position = ort
	l.scale = Vector3.ONE * 0.05
	for i in 7:
		var m := MeshInstance3D.new()
		m.mesh = Blut._dreieck()
		m.material_override = _rot[i % 2]
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		m.position = Vector3(cos(i * 0.9), 0, sin(i * 0.9)) * radius * 0.35 + Vector3.UP * (0.012 + 0.001 * i)
		m.rotation.y = i * 2.1
		m.scale = Vector3.ONE * radius * _zufall.randf_range(0.8, 1.4)
		l.add_child(m)
	_akt.add_child(l)
	_lachen.append(l)


static func _farbe(ton: Color) -> StandardMaterial3D:
	var s := StandardMaterial3D.new()
	s.albedo_color = ton
	s.roughness = 0.4
	s.cull_mode = BaseMaterial3D.CULL_DISABLED
	return s


## Zwei Rinnsale aus der Nase, wie nach der Kopfnuss im Spiel, nur dicker
func _blute(g: Figur) -> void:
	if _nase:
		_nase.queue_free()
	var b := BoneAttachment3D.new()
	b.bone_name = "Head"
	g.skelett.add_child(b)
	var ruhe := g.skelett.get_bone_global_rest(g.skelett.find_bone("Head"))
	for s: float in [-1.0, 1.0]:
		var m := MeshInstance3D.new()
		m.mesh = Blut._dreieck()
		m.material_override = _rot[0]
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		b.add_child(m)
		var ort := Blut._nasenort(g) + Vector3(s * 0.013, -0.025, 0.004)
		m.transform = ruhe.affine_inverse() * Transform3D(Basis(Vector3.RIGHT, PI / 2.0) * Basis.from_scale(Vector3(0.022, 1.0, 0.10 + 0.02 * s)), ort)
	_nase = b


func _bewege_fliegendes(delta: float) -> void:
	for f: Array in _fliegt:
		var n: Node3D = f[0]
		if n.position.y <= 0.02 and f[1].y < 0.0:
			continue
		f[1] += Vector3(0, -7.5 * delta, 0)
		n.position += f[1] * delta
		n.rotation += f[2] * delta
	for l in _lachen:
		l.scale = Vector3.ONE * move_toward(l.scale.x, 1.0, delta * 1.4)
