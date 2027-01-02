class_name Messerszene
extends Zwischenszene
## Fistus greift fünfmal in die Hosentasche und verliebt sich in das Messer. Als Film im Look des Spiels auf einer eigenen
## kleinen Bühne: Fistus (Filmfigur, genau wie er gerade aussieht) schaut nach +z, der Club mit der stehengebliebenen
## Prügelei liegt hinter ihm. Messer und Kram aus der Tasche baut quellen/film_blondie.py.

const SCHNITTE := [0.0, 2.0, 4.5, 7.83, 11.17, 15.33]
## Trübe Kneipenlampe, beim Refrain mit einem Hauch Rosa
const WARM := Color("#ffdcb4")
const ROSA := Color("#f2b89e")
const RAND_LINKS := Color("#c9783c")
const RAND_RECHTS := Color("#7f8f68")
## Ebene, die nur die Kamera für das Spiegelbild in der Klinge sieht
const EBENE_SPIEGEL := 2

## Haltungen eines Arms: Handgelenk, Ellbogen zeigt nach, Finger zeigen nach, Handrücken zeigt nach
const HAENGT := [Vector3(-0.285, 0.950, 0.060), Vector3(-0.7, 1.1, -0.5), Vector3(0.05, -1, 0.12), Vector3(-0.8, 0, 0.5)]
const TASCHE := [Vector3(-0.185, 0.995, 0.130), Vector3(-0.9, 1.2, -0.4), Vector3(0.14, -1, -0.16), Vector3(-0.55, 0, 1)]
const TASTET := [Vector3(-0.205, 1.045, 0.160), Vector3(-0.9, 1.2, -0.3), Vector3(0.20, -1, -0.12), Vector3(-0.45, 0.1, 1)]
const ZIEHT := [Vector3(-0.270, 1.150, 0.260), Vector3(-0.9, 1.0, -0.3), Vector3(0.25, -0.25, 0.9), Vector3(-0.5, 0.8, 0.2)]
## Handrücken zur Kamera, was er zwischen den Fingern hat, steht oben heraus
const ZEIGT := [Vector3(-0.345, 1.350, 0.290), Vector3(-0.42, 0.3, 0.1), Vector3(-0.08, 1.0, 0.16), Vector3(0.12, -0.05, 1)]
## So hoch ist jedes Stück aus der Tasche
const HOEHE := [0.112, 0.092, 0.066, 0.078]
const WIRFT := [Vector3(-0.450, 1.450, 0.180), Vector3(-0.7, 0.9, -0.2), Vector3(-0.60, 0.75, 0.15), Vector3(-0.30, 0.20, -0.90)]
const HERZ := [Vector3(0.165, 1.270, 0.200), Vector3(0.7, 0.9, 0.0), Vector3(-0.80, 0.42, 0.02), Vector3(0.12, 0.10, 1)]
## Messer neben dem Gesicht, Handrücken zur Kamera
const HAELT := [Vector3(-0.295, 1.465, 0.250), Vector3(-0.7, 0.8, 0.0), Vector3(0.96, 0.20, 0.10), Vector3(-0.10, 0.05, 1)]
## Lage des Messers in der Faust, und wo sich Daumen und Zeigefinger bei spitzen Fingern treffen
const IN_FAUST := Transform3D(Basis(Vector3(0, -1, 0), Vector3(-1, 0, 0), Vector3(0, 0, -1)), Vector3(0.040, -0.050, -0.098))
## Im Film ist der Kram größer als echt, sonst verschwindet er in seiner Pranke
const KRAM := 1.45
const SPITZEN := Vector3(-0.046, -0.098, -0.113)
const SPITZEN_NORMAL := Vector3(0, 0.40, -0.92)
const SPITZEN_LAENGS := Vector3(-0.75, -0.60, -0.26)
## Wer hinter ihm mitten in der Prügelei stehen bleibt: Figur, Ort, Blickrichtung in Grad, Bewegung und wie weit sie schon ist
const RAUFER := [["gast_04", Vector3(-1.45, 0, -1.75), 70.0, "schlag_rechts", 0.45], ["gast_11", Vector3(-0.72, 0, -1.95), -95.0, "treffer_kopf", 0.35],
	["gast_07", Vector3(0.88, 0, -1.70), 95.0, "schlag_links", 0.45], ["gast_18", Vector3(1.55, 0, -1.85), -80.0, "treffer_brust", 0.35],
	["gast_13", Vector3(2.35, 0, -2.40), -60.0, "faeuste_hoch", 0.40], ["gast_02", Vector3(-2.35, 0, -2.45), 50.0, "drehtritt", 0.50],
	["gast_20", Vector3(0.10, 0, -2.75), 10.0, "bruellen", 0.45]]

var griffe := 0
var _seit := 0.0
var _refrain := -1.0
var _kamera: Camera3D
var _buehne: SubViewport
var _halter: SubViewportContainer
var _figur: Filmfigur
var _messer: Blondie
var _teile: Array[Node3D] = []
var _hinweis_griff: Tastentext
var _satz: Label
var _schnitt := -1
var _umwelt: Environment
var _linse: CameraAttributesPractical
var _haupt: SpotLight3D
var _fuell: OmniLight3D
var _saeume: Array[SpotLight3D] = []
var _kegel: MeshInstance3D
var _kugel: Node3D
## Kulisse und Licht. Für den Blick aus seinen Augen dreht sich beides mit, der Club liegt dann vor ihm.
var _umgebung := Node3D.new()
## Ballen aus dem Joint, von unten nach oben
var _rauch: Array[MeshInstance3D] = []
var _lichter: Array[Node3D] = []
## Das Messer als Widerschein vor jeder Pupille
var _widerschein: Array[MeshInstance3D] = []
var _sterne: Array[MeshInstance3D] = []
var _schwebt := Node3D.new()
var _spiegel: SubViewport
var _spiegelkamera: Camera3D
var _blass: ShaderMaterial
var _blende: ShaderMaterial
var _wurf := Vector3.ZERO
var _farbe := 0.0
## Nach dem letzten Schnitt: Name und Taste
var tafel: KurzfilmTafel


func _init() -> void:
	super()
	kennung = "messer"


## Von Anfang an mit gehaltener Taste, auch beim ersten Mal
func darf_ueberspringen() -> bool:
	return true


func _spiele() -> void:
	Ton.musik("suche")
	Ereignisse.einblendung.emit("")
	_baue_buehne()
	_baue_licht()
	_baue_kulisse()
	_baue_teile()
	_baue_texte()
	_spiele_vorspiel()


func _baue_buehne() -> void:
	var grau := ColorRect.new()
	grau.set_anchors_preset(Control.PRESET_FULL_RECT)
	_blass = ShaderMaterial.new()
	_blass.shader = load("res://shader/film_blass.gdshader")
	grau.material = _blass
	flaeche.add_child(grau)
	flaeche.move_child(grau, 0)
	_halter = SubViewportContainer.new()
	_halter.set_anchors_preset(Control.PRESET_FULL_RECT)
	_halter.stretch = true
	_halter.modulate.a = 0.0
	flaeche.add_child(_halter)
	flaeche.move_child(_halter, 1)
	_buehne = SubViewport.new()
	_buehne.own_world_3d = true
	_buehne.msaa_3d = Viewport.MSAA_4X
	_buehne.handle_input_locally = false
	_halter.add_child(_buehne)
	_umwelt = Environment.new()
	_umwelt.background_mode = Environment.BG_COLOR
	_umwelt.background_color = Color("#1c1214")
	_umwelt.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	_umwelt.ambient_light_color = Color("#6e543f")
	_umwelt.ambient_light_energy = 0.62
	_umwelt.reflected_light_source = Environment.REFLECTION_SOURCE_DISABLED
	_linse = CameraAttributesPractical.new()
	_linse.dof_blur_far_enabled = true
	_linse.dof_blur_far_distance = 3.2
	_linse.dof_blur_far_transition = 1.6
	_linse.dof_blur_amount = 0.20
	_kamera = Camera3D.new()
	_kamera.environment = _umwelt
	_kamera.attributes = _linse
	_kamera.cull_mask = 0xFFFFF & ~EBENE_SPIEGEL
	_kamera.near = 0.02
	_buehne.add_child(_kamera)
	_kamera.current = true


func _strahler(ort: Vector3, ziel: Vector3, ton: Color, kraft: float, winkel: float) -> SpotLight3D:
	var l := SpotLight3D.new()
	l.light_color = ton
	l.light_energy = kraft
	l.spot_angle = winkel
	l.spot_range = 9.0
	l.spot_attenuation = 0.6
	_umgebung.add_child(l)
	l.look_at_from_position(ort, ziel)
	return l


func _baue_licht() -> void:
	_buehne.add_child(_umgebung)
	_haupt = _strahler(Vector3(-1.1, 3.3, 2.3), Vector3(0, 1.35, 0), WARM, 2.6, 24.0)
	_haupt.shadow_enabled = true
	_haupt.light_specular = 0.25
	_haupt.shadow_bias = 0.02
	_haupt.shadow_normal_bias = 0.6
	_haupt.shadow_opacity = 0.8
	_haupt.light_size = 0.12
	# Gegenlicht von beiden Seiten hebt Haare und Schultern vom Dunkel ab
	_saeume.append(_strahler(Vector3(-1.7, 2.5, -1.9), Vector3(0, 1.5, 0), RAND_LINKS, 1.6, 30.0))
	_saeume.append(_strahler(Vector3(1.8, 2.3, -1.7), Vector3(0, 1.5, 0), RAND_RECHTS, 1.1, 30.0))
	_fuell = OmniLight3D.new()
	_fuell.position = Vector3(0.7, 1.2, 1.9)
	_fuell.light_color = Color("#a8805c")
	_fuell.light_energy = 0.35
	_fuell.light_specular = 0.1
	_fuell.omni_range = 5.0
	_umgebung.add_child(_fuell)


func _baue_kulisse() -> void:
	Kulisse.haenge_an(_umgebung, Kulisse.hole("messer_club", 23, _clubkulisse))
	_kugel = Node3D.new()
	_kugel.position = Vector3(-1.05, 2.62, -2.6)
	_umgebung.add_child(_kugel)
	Kulisse.haenge_an(_kugel, Kulisse.hole("messer_kugel", 5, _spiegelkugel))
	for x: float in [-4.6, 0.0, 4.6]:
		var l := OmniLight3D.new()
		l.position = Vector3(x, 2.6, -4.4)
		l.light_color = [Color("#ff5fae"), Color("#ffb060"), Color("#5fb0e0")][int(signf(x)) + 1]
		l.light_energy = 2.6
		l.omni_range = 5.5
		_umgebung.add_child(l)
	# Alle stehen still: Die Rangelei hinter ihm hält mitten im Schlag an
	for r: Array in RAUFER:
		var f := Figur.spielfigur(r[0])
		f.position = r[1]
		f.rotation.y = deg_to_rad(r[2])
		f.scale = Vector3.ONE * float(Gast.MODELLE[r[0]][0]) / 1.8
		_umgebung.add_child(f)
		f.spiele(r[3])
		f.unten.play(f.unten.current_animation, 0.0)
		f.unten.seek(f.unten.current_animation_length * r[4], true)
		if f.mimik:
			f.mimik.zeige("schmerz" if "treffer" in r[3] else "wuetend", 99.0)
			f.mimik.schritt(1.0)
		f.process_mode = Node.PROCESS_MODE_DISABLED
	var menge := Menge.neu(34, [Rect2(-5.2, -4.5, 10.4, 1.5)] as Array[Rect2], Vector3(0, 0, 0))
	_umgebung.add_child(menge)
	menge.huepfe(0.0, 0.0)
	# Die Streuung ist reine Zierde und braucht nicht den Zufall des Spiels
	var z := RandomNumberGenerator.new()
	z.seed = 11
	_lichter.append(_streue(8, 34, z, func(i: int) -> Array:
		var tief := z.randf_range(3.2, 5.2)
		return [Vector3(z.randf_range(-1.05, 1.05) * tief, 1.95 + z.randf_range(-0.10, 0.42) * tief, -tief), z.randf_range(0.05, 0.12) * tief * 0.5, Color([Color("#ff8a4a"), Color("#ffb46a"), Color("#ff5f8a"), Color("#ffd8a0"), Color("#7ab0d0")][i % 5], 0.30)]))
	_lichter.append(_streue(4, 90, z, func(_i: int) -> Array:
		return [Vector3(z.randf_range(-1.3, 1.3), z.randf_range(0.7, 2.1), z.randf_range(-1.2, 0.9)), z.randf_range(0.0015, 0.0045), Color(1.0, 0.91, 0.80, 0.40)]))
	_kegel = MeshInstance3D.new()
	var kegel := CylinderMesh.new()
	kegel.top_radius = 0.10
	kegel.bottom_radius = 1.05
	kegel.height = 3.6
	kegel.radial_segments = 14
	kegel.cap_top = false
	kegel.cap_bottom = false
	_kegel.mesh = kegel
	var strahl := ShaderMaterial.new()
	strahl.shader = load("res://shader/lichtkegel.gdshader")
	_kegel.material_override = strahl
	_kegel.set_instance_shader_parameter("farbe", Color(1.0, 0.78, 0.52, 0.75))
	_kegel.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_kegel.position = Vector3(-0.35, 2.15, -0.95)
	_kegel.rotation = Vector3(0.10, 0, -0.12)
	_umgebung.add_child(_kegel)


## Die Theke im Club: Backstein, Flaschenregal, Leuchtröhren, Traverse mit Scheinwerfern
static func _clubkulisse(k: Kulisse) -> void:
	k.dielen(Rect2(-6, -5.6, 12, 9.6), 0.0, Color("#4a3230"))
	k.quader(Vector3(0, 0, -5.75), Vector3(13, 5, 0.2), Color("#2a1a24"))
	k.stelle(Vector3(0, 0, -5.6))
	k.mauer(Vector2(-6, 0), Vector2(6, 4.4), Color("#6e3a36"))
	k.neon([Vector2(-3.3, 2.75), Vector2(-2.7, 3.25), Vector2(-2.1, 2.75), Vector2(-1.5, 3.25), Vector2(-0.9, 2.75)], 0.12, Color("#ff4fb4"), 0.03)
	k.neon([Vector2(1.0, 3.2), Vector2(2.2, 3.2), Vector2(2.2, 2.7), Vector2(3.4, 2.7)], 0.12, Color("#4fc8ff"), 0.03)
	k.plakat(Vector2(4.4, 2.2), Vector2(0.9, 1.25), Color("#d8b03a"), Color("#a02848"), 1, 4)
	k.plakat(Vector2(-4.4, 2.1), Vector2(0.9, 1.25), Color("#2f8a94"), Color("#f0c040"), 2, -5)
	k.stelle(Vector3.ZERO)
	for y: float in [1.35, 1.80, 2.25]:
		k.quader(Vector3(0, y, -5.42), Vector3(4.4, 0.05, 0.26), Color("#5a3a26"))
		for i in 21:
			k.flasche(Vector3(-2.05 + i * 0.205, y + 0.05, -5.40), k.zufall.randf_range(0.24, 0.34), 0.042, [Color("#3a6a34"), Color("#8a4a1c"), Color("#b87a28"), Color("#3a5a7a"), Color("#8a2a34")][i * 3 % 5], Color("#e0d4b0"), 8)
	k.quader(Vector3(0, 0, -4.75), Vector3(5.4, 1.02, 0.5), Color("#5c3826"), 0.02)
	k.quader(Vector3(0, 1.02, -4.72), Vector3(5.6, 0.07, 0.66), Color("#7a4c2c"), 0.02)
	k.traverse(Vector3(-6, 3.35, -2.9), Vector3(6, 3.35, -2.9), 0.30)
	for i in 6:
		k.scheinwerfer(Vector3(-4.0 + i * 1.6, 3.2, -2.9), Vector3((i - 2.5) * 0.7, 0, 0), [Color("#ff6ac0"), Color("#ffc060"), Color("#6ad0ff")][i % 3], 1.1)
	k.muell(Rect2(-3, -3, 6, 4), 70, 0.006)


static func _spiegelkugel(k: Kulisse) -> void:
	var reihen := 9
	for r in reihen:
		var a := PI * (r + 0.5) / reihen
		var zahl := maxi(int(18.0 * sin(a)), 5)
		for i in zahl:
			var b := Basis(Vector3.UP, TAU * i / zahl) * Basis(Vector3.RIGHT, a - PI / 2.0)
			var m := b.z * 0.21
			var x := b.x * 0.205 * sin(a) * PI / zahl * 0.92
			var y := b.y * 0.205 * PI / reihen / 2.0 * 0.92
			k.stoff = "hell" if (i * 7 + r * 5) % 9 == 0 else "matt"
			k.aus(Kulisse.METALL, func() -> void: k.viereck(m - x - y, m + x - y, m + x + y, m - x + y, [Color("#b8c0cc"), Color("#8a94a4"), Color("#e8c890"), Color("#c08aa0")][(i * 3 + r) % 4]))
	k.stoff = "matt"
	k.kugel(Vector3.ZERO, 0.2, Color("#3a3640"), 12)
	k.rohr(Vector3(0, 0.2, 0), Vector3(0, 1.0, 0), 0.012, Color("#3a3640"), 5)


## Lichtkreise und Staub als flache Vielecke in einem Zeichenaufruf. gib(i) -> [Ort, Größe, Farbe]
func _streue(ecken: int, zahl: int, z: RandomNumberGenerator, gib: Callable) -> Node3D:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.mesh = _vieleck(ecken, 1.0)
	mm.instance_count = zahl
	for i in zahl:
		var a: Array = gib.call(i)
		mm.set_instance_transform(i, Transform3D(Basis(Vector3.BACK, z.randf() * TAU).scaled(Vector3.ONE * a[1]), a[0]))
		mm.set_instance_color(i, a[2])
	var m := MultiMeshInstance3D.new()
	m.multimesh = mm
	m.material_override = _lichtstoff()
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_umgebung.add_child(m)
	return m


## Leuchtet, ohne Licht anzunehmen, und legt sich über das Bild
static func _lichtstoff() -> StandardMaterial3D:
	var s := StandardMaterial3D.new()
	s.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	s.vertex_color_use_as_albedo = true
	s.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	s.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	s.cull_mode = BaseMaterial3D.CULL_DISABLED
	return s


## Fläche mit so vielen Ecken in der xy-Ebene. innen unter 1 macht daraus einen Stern mit doppelt so vielen
static func _vieleck(ecken: int, innen: float) -> ArrayMesh:
	var n := ecken if innen >= 1.0 else ecken * 2
	var punkte := PackedVector3Array()
	var farben := PackedColorArray()
	for i in n:
		for k: int in [-1, i, (i + 1) % n]:
			var r := 0.0 if k < 0 else 1.0 if innen >= 1.0 or k % 2 == 0 else innen
			punkte.append(Vector3(cos(TAU * k / n), sin(TAU * k / n), 0) * r)
			farben.append(Color.WHITE)
	var a := []
	a.resize(Mesh.ARRAY_MAX)
	a[Mesh.ARRAY_VERTEX] = punkte
	a[Mesh.ARRAY_COLOR] = farben
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)
	return m


func _baue_teile() -> void:
	_figur = Filmfigur.neu()
	_buehne.add_child(_figur)
	_figur.clip("stehen", 0.0, 0.6)
	_figur.joint(true)
	_figur.schielen = 0.45
	var ballen := SphereMesh.new()
	ballen.radius = 0.5
	ballen.height = 1.0
	ballen.radial_segments = 7
	ballen.rings = 4
	var qualm := ShaderMaterial.new()
	qualm.shader = load("res://shader/qualm.gdshader")
	for i in 9:
		var r := MeshInstance3D.new()
		r.mesh = ballen
		r.material_override = qualm
		r.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_buehne.add_child(r)
		_rauch.append(r)
	_messer = Blondie.neu()
	_messer.visible = false
	_figur.gib(_messer, "Right")
	var stern := _vieleck(4, 0.10)
	for i in 5:
		var q := MeshInstance3D.new()
		q.mesh = stern
		q.material_override = _lichtstoff()
		(q.material_override as StandardMaterial3D).albedo_color = Color(1.0, 0.86, 0.66, 0.85)
		q.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		q.visible = false
		_messer.add_child(q)
		_sterne.append(q)
	var bild := Blondie.netze("film_blondie").pupille as Mesh
	for i in 2:
		var w := MeshInstance3D.new()
		w.mesh = bild
		w.material_override = _lichtstoff()
		(w.material_override as StandardMaterial3D).blend_mode = BaseMaterial3D.BLEND_MODE_MIX
		w.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		w.visible = false
		_buehne.add_child(w)
		_widerschein.append(w)
	var kram := Blondie.netze("film_kram")
	for i in 4:
		var t := Node3D.new()
		Blondie.haenge(kram["kram_%d" % (i + 1)], t)
		t.scale = Vector3.ONE * KRAM
		t.visible = false
		_buehne.add_child(t)
		_teile.append(t)
	# Zweite Kamera: Was sie von seinem Auge sieht, spiegelt sich in der Klinge
	_spiegel = SubViewport.new()
	_spiegel.size = Vector2i(768, 512)
	_spiegel.render_target_update_mode = SubViewport.UPDATE_DISABLED
	_buehne.add_child(_spiegel)
	_spiegelkamera = Camera3D.new()
	_spiegelkamera.environment = _umwelt
	_spiegelkamera.fov = 17.0
	_spiegelkamera.near = 0.02
	_spiegel.add_child(_spiegelkamera)
	# Vom Kampf hängen Blutstropfen, ein Becher und sein Bier in der Luft
	_buehne.add_child(_schwebt)
	var becher := Sache.hole_netz("becher")
	becher.position = Vector3(0.44, 1.62, 0.35)
	becher.rotation = Vector3(0.7, 0.4, -1.9)
	_schwebt.add_child(becher)
	Kulisse.haenge_an(_schwebt, Kulisse.hole("messer_tropfen", 5, func(k: Kulisse) -> void:
		k.aus(Kulisse.NASS, func() -> void:
			for i in 46:
				var bier := i % 2 == 0
				var z := k.zufall
				var ort := Vector3(0.40, 1.66, 0.36) + Vector3(-z.randf() * 0.34, z.randfn() * 0.06 + 0.05, z.randfn() * 0.07) if bier else Vector3(z.randf_range(-0.62, -0.20), z.randf_range(1.15, 1.85), z.randf_range(0.05, 0.5))
				k.kugel(ort, z.randf_range(0.004, 0.013), Color("#d89a2a") if bier else Color("#a01018"), 6))))


func _baue_texte() -> void:
	var rand := ColorRect.new()
	rand.set_anchors_preset(Control.PRESET_FULL_RECT)
	_blende = ShaderMaterial.new()
	_blende.shader = load("res://shader/film_rand.gdshader")
	rand.material = _blende
	flaeche.add_child(rand)
	flaeche.move_child(rand, 2)
	_hinweis_griff = Flaechen.text(Texte.text("szene.tasche"), 34)
	Flaechen.setze(_hinweis_griff, Flaechen.Anker.UNTEN_MITTE, 460, 860, 1000, 60)
	_hinweis_griff.pocht = true
	_hinweis_griff.visible = false
	flaeche.add_child(_hinweis_griff)
	_satz = Flaechen.text("", 46)
	Flaechen.setze(_satz, Flaechen.Anker.UNTEN_MITTE, 260, 846, 1400, 80)
	flaeche.add_child(_satz)


func _stelle(von: Vector3, nach: Vector3, winkel: float, unruhe := 1.0) -> void:
	# Aus der Hand gefilmt: ein Hauch Bewegung
	var w := Vector3(sin(zeit * 0.9) + 0.5 * sin(zeit * 2.3), sin(zeit * 1.1 + 1.0) + 0.4 * sin(zeit * 2.9), 0) * 0.0022 * unruhe * von.distance_to(nach)
	_kamera.look_at_from_position(von + w, nach - w * 0.5)
	_kamera.fov = winkel


func _schritt(delta: float) -> void:
	_seit += delta
	_kugel.rotation.y += delta * 0.5
	if _refrain >= 0.0:
		_verliebe(delta)
	else:
		_suche()
	if beendet:
		return
	_farbe = move_toward(_farbe, 1.0 if _refrain >= 0.0 else 0.0, delta / 1.2)
	_faerbe()
	_figur.zeige(delta)
	_messer.zeige()
	_rauche()
	_lichter[0].position = Vector3(sin(zeit * 0.31) * 0.05, sin(zeit * 0.47) * 0.04, 0)
	_lichter[1].position = Vector3(sin(zeit * 0.23) * 0.06, 0.012 * zeit, 0)
	for i in 2:
		if _widerschein[i].visible:
			var a := _figur.augenort(["Left", "Right"][i])
			var r := 0.0335 + 0.0032 * (_figur.stufe - 1)
			_widerschein[i].global_transform = Transform3D(a.basis.orthonormalized() * Basis(Vector3.UP, PI) * Basis(Vector3.BACK, -0.35).scaled(Vector3.ONE * r * 0.62), a.origin - a.basis.z.normalized() * r * 1.09)


## Der Refrain macht das Licht nur weicher und etwas röter, es bleibt eine Kneipe
func _faerbe() -> void:
	var t := smoothstep(0.0, 1.0, _farbe)
	_haupt.light_color = WARM.lerp(Color("#ffd0b8"), t)
	_haupt.light_energy = lerpf(2.1, 1.95, t)
	_fuell.light_color = Color("#a8805c").lerp(ROSA, t)
	_fuell.light_energy = lerpf(0.35, 0.55, t)
	_saeume[0].light_color = RAND_LINKS.lerp(ROSA, t * 0.4)
	_saeume[0].light_energy = lerpf(1.6, 2.0, t)
	_saeume[1].light_color = RAND_RECHTS.lerp(ROSA, t * 0.4)
	_saeume[1].light_energy = lerpf(1.1, 1.4, t)
	_umwelt.ambient_light_color = Color("#6e543f").lerp(Color("#8a604c"), t)
	_umwelt.background_color = Color("#1c1214").lerp(Color("#331a22"), t)


## Der Rauch steigt in kleinen kantigen Ballen und löst sich oben auf
func _rauche() -> void:
	var glut := _figur.glut_ort()
	for i in _rauch.size():
		var t := fposmod(zeit * 0.22 + float(i) / _rauch.size(), 1.0)
		var r := _rauch[i]
		r.global_position = glut + Vector3(0.022 * sin(t * 9.0 - zeit * 1.1) * t + 0.03 * t, 0.012 + 0.34 * t, -0.02 * t)
		r.scale = Vector3.ONE * lerpf(0.010, 0.048, t)
		r.rotation = Vector3(t * 3.0, i * 1.3, zeit * 0.4)
		r.set_instance_shader_parameter("ton", Color(0.80, 0.76, 0.72, 0.42 * smoothstep(0.0, 0.08, t) * (1.0 - t)))


## Erstes Bild, damit beim Aufblenden schon alles steht
func _spiele_vorspiel() -> void:
	_suche()
	_faerbe()
	_figur.zeige()
	_rauche()


static func _zwischen(a: Array, b: Array, t: float) -> Array:
	var w := smoothstep(0.0, 1.0, t)
	return [a[0].lerp(b[0], w), a[1].lerp(b[1], w), a[2].normalized().lerp(b[2].normalized(), w), a[3].normalized().lerp(b[3].normalized(), w)]


func _fuehre(seite: String, h: Array) -> void:
	if seite == "Left":
		var s := Vector3(-1, 1, 1)
		_figur.arm(seite, h[0] * s, h[1] * s, h[2] * s, h[3] * s)
	else:
		_figur.arm(seite, h[0], h[1], h[2], h[3])


## Alles bleibt stehen, die Kamera gleitet aus seinen Augen heraus, dann wühlt er in der Tasche.
func _suche() -> void:
	_blass.set_shader_parameter("anteil", clampf(zeit / 0.6, 0.0, 1.0))
	_halter.modulate.a = smoothstep(0.35, 0.95, zeit)
	# Steht der Film ganz im Bild, muss niemand mehr die Zone dahinter malen
	get_viewport().disable_3d = zeit > 1.0
	var weg := smoothstep(0.3, 2.3, zeit)
	var naeher := 0.0
	if griffe > 0:
		var ruck := smoothstep(0.0, 1.0, _seit / 0.9)
		naeher = 0.35 * ruck if griffe == 1 else 0.35 + (griffe - 2 + ruck) * 0.11
	_stelle(Vector3(0, 1.72, 0.55).lerp(Vector3(0.10, 1.44, 1.95), weg) + Vector3(-0.06, 0.24, -1) * naeher, Vector3(0, 1.72, 0).lerp(Vector3(-0.05, 1.33, 0), weg) + Vector3(-0.06, 0.38, 0) * naeher, 45.0)
	_linse.dof_blur_far_distance = _kamera.position.z + 1.0
	_schwebt.position.y = -0.05 * zeit
	_schwebt.visible = zeit < 3.4
	_hinweis_griff.visible = zeit >= 2.0 and griffe < 5
	var auge := _kamera.position
	if zeit < 3.0 or griffe == 0:
		_taste_ab(auge)
	else:
		_wuehle(auge)
	if zeit < 1.5:
		return
	var mindestens := Werte.zahl("szenen", "messer.griff")
	if zeit >= 3.0 and (_seit >= mindestens or griffe == 0) and (Input.is_action_just_pressed("benutzen") or _seit >= Werte.zahl("szenen", "messer.griff_von_selbst")):
		_greife()


func _taste_ab(auge: Vector3) -> void:
	var runter := smoothstep(1.2, 1.8, zeit)
	# Klopft abwechselnd beide Seiten ab
	var klopf := maxf(sin((zeit - 1.6) * 11.0), 0.0) * runter
	var klopf_l := maxf(-sin((zeit - 1.6) * 11.0), 0.0) * runter
	var rechts := _zwischen(HAENGT, TASTET, runter)
	var links := _zwischen(HAENGT, TASTET, runter)
	rechts[0] += Vector3(0.012, -0.02, -0.030) * klopf
	links[0] += Vector3(0.012, -0.02, -0.030) * klopf_l
	_fuehre("Right", rechts)
	_fuehre("Left", links)
	_figur.handform("Right", "gestreckt" if runter > 0.5 else "locker")
	_figur.handform("Left", "gestreckt" if runter > 0.5 else "locker")
	# Das Gewicht geht mit: Zu der Seite, die er abklopft, sinkt er ein
	var kippt := (klopf - klopf_l) * 0.05
	_figur.dreh("Spine", Vector3(0.07 * runter, 0.04 * kippt, kippt))
	_figur.dreh("Hips", Vector3(0, 0, -kippt * 0.6))
	_figur.kopfhaltung = Vector3(0.36 * runter, 0.10 * sin((zeit - 1.6) * 5.5) * runter, 0.03 * sin(zeit * 2.0) - kippt)
	_figur.blick = auge.lerp(Vector3(-0.1, 0.9, 0.35), runter)
	_figur.brauen = 0.7 * runter
	_figur.kummer = 0.3 * runter
	_figur.schief = 0.5 * runter * sin(zeit * 1.7)
	_figur.mund = 0.12
	_figur.blinzeln = _zwinkern(1.1)


## 1 für einen kurzen Augenblick um t herum
func _zwinkern(t: float) -> float:
	return clampf(1.0 - absf(zeit - t) / 0.09, 0.0, 1.0)


## Ein Griff: hineinfassen, herausziehen, enttäuscht anschauen, wegwerfen, wieder zur Tasche
func _wuehle(auge: Vector3) -> void:
	var t := _seit
	var ab := [0.0, 0.20, 0.36, 0.55, 0.92, 1.06, 1.45]
	var wege := [TASCHE, TASCHE, ZIEHT, ZEIGT, ZEIGT, WIRFT, TASTET]
	var n := 0
	while n + 2 < ab.size() and t >= ab[n + 1]:
		n += 1
	var h := _zwischen(wege[n], wege[n + 1], (t - ab[n]) / (ab[n + 1] - ab[n]))
	if n == 0:
		h[0] += Vector3(0.006 * sin(t * 50.0), 0.012 * sin(t * 34.0), 0)
	elif t > 0.55 and t < 0.92:
		h[0] += Vector3(0, 0.006 * sin(t * 14.0), 0)
	_fuehre("Right", h)
	_fuehre("Left", _zwischen(TASTET, HAENGT, minf(t * 2.0, 1.0)) if griffe == 1 else HAENGT)
	_figur.handform("Right", "griff" if t < 0.18 else "spitz" if t < 1.0 else "offen")
	_figur.handform("Left", "locker")
	# Schulter hinunter in die Tasche, beim Wegwerfen schwingt der Oberkörper nach
	var tief := smoothstep(0.0, 0.10, t) * smoothstep(0.45, 0.25, t)
	var wirft := smoothstep(0.92, 1.05, t) * smoothstep(1.50, 1.10, t)
	_figur.dreh("Hips", Vector3(0, 0, -0.03 * tief))
	_figur.dreh("Spine", Vector3(0.06 * tief, -0.10 * tief - 0.16 * wirft, 0.09 * tief + 0.05 * wirft))
	_figur.schief = 0.0
	var teil := _teile[mini(griffe, 4) - 1]
	for i in 4:
		_teile[i].visible = _teile[i] == teil and t > 0.24 and t < 1.6
	var spitze := _figur.handort("Right") * SPITZEN + Vector3(0, HOEHE[mini(griffe, 4) - 1] * KRAM * smoothstep(0.36, 0.55, t), 0.012)
	if t < 1.0:
		_wurf = spitze
		teil.position = spitze
		teil.rotation = Vector3(0.10 * sin(t * 13.0), -0.10 + 0.25 * sin(t * 6.0), 0.16 * sin(t * 11.0) * maxf(1.0 - (t - 0.5) * 1.6, 0.1))
	else:
		var f := t - 1.0
		teil.position = _wurf + Vector3(-2.1, 1.1, 0.35) * f + Vector3(0, -4.9, 0) * f * f
		teil.rotation = Vector3(f * 9.0, f * 5.0, f * 13.0)
	var schaut := smoothstep(0.30, 0.50, t) * smoothstep(1.35, 1.05, t)
	var traurig := smoothstep(0.55, 0.75, t) * smoothstep(1.45, 1.15, t)
	_figur.kopfhaltung = Vector3(0.36, 0, 0).lerp(Vector3(0.10, -0.24, 0.07), schaut) + Vector3(0, 0.07 * sin(t * 15.0) * traurig, 0)
	_figur.blick = Vector3(-0.12, 0.9, 0.35).lerp(teil.position + Vector3(0, -0.06, 0), schaut).lerp(auge, smoothstep(1.7, 1.9, t))
	_figur.brauen = lerpf(0.7, 0.35, traurig)
	_figur.kummer = 0.3 + 0.7 * traurig
	_figur.lang = traurig
	_figur.mund = 0.10 + 0.25 * schaut * (1.0 - traurig)
	_figur.staunen = 0.5 * schaut * (1.0 - traurig)
	# Vor dem Papiertaschentuch und der Frikadelle ekelt es selbst ihn
	_figur.kraus = traurig * [0.0, 0.8, 0.15, 0.45][mini(griffe, 4) - 1]
	_figur.blinzeln = clampf(1.0 - absf(t - 0.72) / 0.10, 0.0, 1.0)


func _greife() -> void:
	griffe += 1
	_seit = 0.0
	Ton.spiele("taschengriff")
	if griffe < 5:
		Ton.spiele("griff_ton")
		return
	_refrain = 0.0
	_hinweis_griff.visible = false
	Ton.musik("")
	Ton.spiele("trommelwirbel_hall")


## Gesicht, Messer, Gesicht, Messer, Augen. Die Schnitte liegen auf den Schlägen des Refrains.
func _verliebe(delta: float) -> void:
	_refrain += delta
	var n := 0
	while n + 1 < SCHNITTE.size() and _refrain >= SCHNITTE[n + 1]:
		n += 1
	if n >= SCHNITTE.size() - 1:
		_steh(_refrain - SCHNITTE[-1])
		return
	var t: float = _refrain - SCHNITTE[n]
	if n != _schnitt:
		_schneide(n)
	_satz.modulate.a = smoothstep(0.15, 0.45, t)
	for i in 4:
		_teile[i].visible = false
	match n:
		0: _stockt(t)
		1: _zeige_messer(t)
		2: _schmachte(t)
		3: _spiegle(t)
		4: _versinke(t)


func _schneide(n: int) -> void:
	_schnitt = n
	_satz.text = ["", "", Texte.text("messer.gesicht"), Texte.text("messer.klinge"), Texte.text("messer.augen")][n]
	var nah := n in [1, 3]
	_figur.nur_arm(nah)
	for r in _rauch:
		r.layers = EBENE_SPIEGEL if nah else 1
	_kegel.visible = not nah
	_umgebung.rotation.y = PI if nah else 0.0
	_linse.dof_blur_amount = 0.45 if nah else 0.30
	_schwebt.visible = false
	_spiegel.render_target_update_mode = SubViewport.UPDATE_ALWAYS if n == 3 else SubViewport.UPDATE_DISABLED
	for w in _widerschein:
		w.visible = n == 4
	for name_: String in ["kummer", "lang", "kraus", "schief", "staunen", "brauen"]:
		_figur.set(name_, 0.0)
	_figur.dreh("Hips", Vector3.ZERO)
	_figur.dreh("Spine", Vector3.ZERO)
	if n == 0:
		return
	_messer.visible = true
	_figur.handform("Right", "spitz" if n == 1 else "griff")
	_figur.handform("Left", "offen" if not nah else "locker")
	if nah:
		_fuehre("Left", HAENGT)
	if n == 1:
		var x := SPITZEN_NORMAL.normalized()
		var y := (SPITZEN_LAENGS - x * x.dot(SPITZEN_LAENGS)).normalized()
		var b := Basis(x, y, x.cross(y))
		_messer.transform = Transform3D(b, SPITZEN - b * Vector3(0, 0.030, 0))
	else:
		_messer.transform = IN_FAUST
	if n == 1:
		Ton.musik("refrain")
	if nah:
		Ton.spiele("glitzern")


## Schlagartig verliebt: Augen weit, Brauen hoch und innen verzogen, der Mund steht offen und lächelt
func _schwaerme(anteil: float) -> void:
	_figur.verliebt = anteil
	_figur.staunen = 0.55 * anteil
	_figur.mund = 0.42 * anteil
	_figur.wangen = 0.25 * anteil


## Die Hand stockt in der Tasche, dann trifft es ihn wie ein Schlag
func _stockt(t: float) -> void:
	var h := TASCHE.duplicate()
	h[0] += Vector3(0.005 * sin(t * 46.0), 0.010 * sin(t * 31.0), 0) * smoothstep(0.55, 0.35, t)
	_fuehre("Right", h)
	_fuehre("Left", HAENGT)
	_figur.handform("Right", "griff")
	var liebe := smoothstep(0.55, 0.95, t)
	_schwaerme(liebe + 0.10 * sin(clampf((t - 0.95) / 0.35, 0.0, 1.0) * PI))
	_figur.brauen = 0.7 * (1.0 - liebe)
	_figur.kopfhaltung = Vector3(0.36, 0, 0).lerp(Vector3(-0.04, 0.05, 0.08), liebe)
	_figur.blinzeln = clampf(1.0 - absf(t - 0.50) / 0.10, 0.0, 1.0)
	_figur.blick = Vector3(-0.12, 0.9, 0.35).lerp(_kamera.position + Vector3(0, 0.1, 0.5), liebe)
	var zoom := smoothstep(0.35, 0.95, t)
	_stelle(Vector3(0.05, 1.57, 1.27).lerp(Vector3(0.07, 1.68, 1.12), zoom), Vector3(-0.09, 1.58, 0).lerp(Vector3(0, 1.675, 0.05), zoom), lerpf(45.0, 30.0, zoom) - 1.5 * t)
	_linse.dof_blur_far_distance = 2.0


## Stellt die rechte Hand so, dass das Messer von seinen Augen aus mit dieser Steigung im Bild liegt.
## dreh dreht es um seine Längsachse, das Gesicht zeigt bei 0 genau zu ihm.
## Gibt zurück, wo es dann liegt: Der Halter an der Hand zieht erst ein Bild später nach.
func _richte_messer(gelenk: Vector3, steigung: float, dreh: float) -> Transform3D:
	var laengs := Vector3(-cos(steigung), sin(steigung), 0)
	var flach := Vector3(0, 0, 1).rotated(laengs, dreh)
	var ziel := Basis(flach, laengs, flach.cross(laengs))
	var hand := ziel * _messer.basis.orthonormalized().inverse()
	_figur.arm("Right", gelenk, Vector3(-0.9, 0.6, 0.0), -hand.z, hand.y)
	return Transform3D(hand, gelenk) * _messer.transform


## Aus seinen Augen: Mit spitzen Fingern hält er es ins Licht. Nach dem ersten Funkeln schlägt es die Augen auf,
## blinzelt, sieht sich kurz um, findet sein Gesicht und lächelt.
func _zeige_messer(t: float) -> void:
	var auf := smoothstep(-0.25, 0.60, t)
	_richte_messer(Vector3(-0.150, 1.420 - 0.22 * (1.0 - auf), 0.330), 2.20 + 0.04 * sin(t), lerpf(-0.60, 0.16, smoothstep(0.0, 1.5, t)))
	var ziel := Vector3(0.035, 1.560, 0.420)
	_stelle(ziel + Vector3(-0.02, 0.05, -0.43 + 0.035 * t), ziel, 36.0, 1.6)
	_linse.dof_blur_far_distance = 0.75
	_linse.dof_blur_far_transition = 0.7
	_messer.lid = 1.0 - smoothstep(0.85, 1.10, t) + _lidschlag(t, 1.28) + _lidschlag(t, 1.50)
	_messer.blick = _kamera.position.lerp(_kamera.position + Vector3(0.55, 0.05, 0), smoothstep(1.0, 1.1, t) * smoothstep(1.62, 1.48, t))
	_messer.laecheln = 0.25 + 0.75 * smoothstep(1.55, 1.95, t)
	_messer.mund_rund = 0.75 * smoothstep(1.0, 1.15, t) * smoothstep(1.65, 1.5, t)
	_messer.mund_auf = 0.30 * smoothstep(1.75, 2.05, t)
	_messer.brauen = smoothstep(0.9, 1.1, t)
	_funkle(t, [0.35, 0.70, 0.55, 2.0, 9.0])


## Ein Lidschlag um t0 herum, 0 bis 1
static func _lidschlag(t: float, t0: float) -> float:
	return smoothstep(0.11, 0.02, absf(t - t0))


func _schmachte(t: float) -> void:
	var h := HAELT.duplicate()
	h[0] += Vector3(0.0, 0.010 * sin(t * 1.9), 0)
	h[2] = (h[2] as Vector3).rotated(Vector3.UP, 0.10 * sin(t * 1.5))
	_fuehre("Right", h)
	_fuehre("Left", HERZ)
	_schwaerme(1.0)
	_figur.mund = 0.16 + _sprich(t, 0.35, 2.2)
	_figur.spitz = 0.5 * maxf(sin(t * 6.1), 0.0) * smoothstep(0.35, 0.5, t) * smoothstep(2.2, 2.0, t)
	# Er wiegt sich mit dem Messer im Takt
	_figur.dreh("Spine", Vector3(-0.03, 0.03 * sin(t * 1.5), 0.05 * sin(t * 1.9)))
	_figur.kopfhaltung = Vector3(0.03 + 0.02 * sin(t * 2.0), -0.13, 0.13 + 0.05 * sin(t * 1.4))
	_figur.blick = _messer.global_transform * Vector3(0, 0.17, 0)
	_figur.blinzeln = maxf(clampf(1.0 - absf(t - 2.55) / 0.10, 0.0, 1.0), clampf(1.0 - absf(t - 2.85) / 0.10, 0.0, 1.0))
	_stelle(Vector3(0.10, 1.60, 1.20), Vector3(-0.045, 1.610, 0.05), lerpf(45.0, 28.0, smoothstep(0.0, 1.0, t / 3.33)))
	_linse.dof_blur_far_distance = 1.9
	_linse.dof_blur_far_transition = 1.4
	# Es lässt ihn nicht aus den Augen und lächelt ihn an
	_messer.blick = gesichtsort()
	_messer.lid = _lidschlag(t, 0.75) + _lidschlag(t, 2.70)
	_messer.laecheln = 0.7 + 0.3 * smoothstep(1.6, 2.2, t)
	_messer.mund_auf = 0.55 * smoothstep(2.2, 2.5, t)
	_messer.mund_rund = 0.0
	_messer.brauen = 0.5 + 0.5 * sin(t * 2.2)
	_funkle(t, [0.7, 9.0, 2.9, 9.0, 9.0])


## Zwischen seinen Augen, in der Welt
func gesichtsort() -> Vector3:
	return (_figur.augenort("Left").origin + _figur.augenort("Right").origin) / 2.0


## Mund zu einem gesprochenen Satz: Silben von ab bis bis
static func _sprich(t: float, ab: float, bis: float) -> float:
	if t < ab or t > bis:
		return 0.0
	return 0.42 * absf(sin((t - ab) * 9.5)) * smoothstep(0.0, 0.1, t - ab)


func _spiegle(t: float) -> void:
	var steigung := 1.88 + 0.03 * sin(t * 1.1)
	var lage := _richte_messer(Vector3(-0.170, 1.420, 0.330), steigung, 0.12 * sin(t * 1.3) - 0.02)
	_schwaerme(1.0)
	_figur.kopfhaltung = Vector3.ZERO
	_figur.blinzeln = _lidschlag(t, 1.75)
	# Oben auf der Klinge spiegelt sich sein Auge, darunter schaut sie ihn an und formt lautlos etwas
	var auge := _figur.augenort("Right").origin
	_spiegelkamera.look_at_from_position(auge + Vector3(0.012 + 0.010 * sin(t * 0.9), 0.004, 0.36), auge + Vector3(0, 0.004, 0))
	_figur.blick = _spiegelkamera.position
	_messer.spiegle(_spiegel.get_texture(), smoothstep(0.1, 0.7, t), steigung)
	var mitte := lage * Vector3(0, 0.165, 0.002)
	_stelle(mitte + Vector3(0.012 - 0.010 * t, 0.030, -0.285 + 0.012 * t), mitte, 38.0, 1.6)
	_linse.dof_blur_far_distance = 0.50
	_linse.dof_blur_far_transition = 0.6
	_messer.lid = _lidschlag(t, 0.70) + _lidschlag(t, 2.55)
	_messer.blick = _kamera.position + Vector3(0.30, 0.02, 0) * smoothstep(0.15, 0.25, t) * smoothstep(0.62, 0.55, t)
	var formt := smoothstep(1.05, 1.15, t) * smoothstep(2.35, 2.2, t)
	_messer.mund_auf = formt * (0.25 + 0.65 * absf(sin((t - 1.05) * 6.2)))
	_messer.mund_rund = formt * maxf(sin((t - 1.05) * 6.2 + 1.2), 0.0) * 0.8
	_messer.laecheln = 1.0 - 0.5 * formt
	_messer.brauen = 0.3 + 0.7 * formt
	_funkle(t, [0.35, 2.45, 9.0, 9.0, 2.85])


func _versinke(t: float) -> void:
	_fuehre("Right", HAELT)
	_fuehre("Left", HERZ)
	_messer.spiegle(null, 0.0, 0.0)
	_schwaerme(1.0 + 0.06 * sin(t * 6.0))
	_figur.mund = 0.16 + _sprich(t, 0.5, 1.7)
	_figur.dreh("Spine", Vector3(-0.03, 0, 0.03 * sin(t * 1.2)))
	_figur.kopfhaltung = Vector3(0, 0, 0.05 * sin(t * 1.2))
	_figur.blick = _kamera.position
	_figur.blinzeln = clampf(1.0 - absf(t - 2.45) / 0.11, 0.0, 1.0)
	var zoom := smoothstep(0.0, 1.0, t / 4.16)
	var augen := gesichtsort()
	_stelle(Vector3(augen.x * 0.5, augen.y - 0.015, 1.12), Vector3(augen.x, augen.y - 0.045 * (1.0 - minf(zoom * 1.6, 1.0)), 0.10), lerpf(28.0, 14.0, zoom), 0.6)
	_linse.dof_blur_far_distance = 1.6
	_dunkle(zoom)


## Standbild wie bei jedem neuen Angriff: Er und sein Messer, darunter Name und Taste
func _steh(t: float) -> void:
	if tafel == null:
		_schneide(2)
		_schnitt = SCHNITTE.size() - 1
		_satz.visible = false
		_dunkle(0.2)
		tafel = KurzfilmTafel.neu("messer")
		flaeche.add_child(tafel)
	_schmachte(1.2)
	_figur.mund = 0.30
	_messer.mund_auf = 0.4
	_messer.laecheln = 1.0
	_stelle(Vector3(0.06, 1.52, 1.40 - 0.02 * t), Vector3(-0.045, 1.47, 0.05), 42.0, 0.0)
	tafel.zeige(t)
	if t >= KurzfilmTafel.DAUER:
		ende()


## Dunkelt am Rand ab
func _dunkle(anteil: float) -> void:
	_blende.set_shader_parameter("rand", anteil)


## Trübe Lichtreflexe an Schneide, Spitze und Kropf, jeder kommt zu seiner Zeit
func _funkle(t: float, zeiten: Array) -> void:
	var orte := [Vector3(0, 0.243, -0.001), Vector3(0, 0.150, 0.0255), Vector3(0, 0.205, 0.0190), Vector3(0, 0.090, 0.0262), Vector3(0, 0.180, -0.0150)]
	for i in 5:
		var w := 1.0 - absf(t - zeiten[i]) / 0.28
		_sterne[i].visible = w > 0.0
		if w > 0.0:
			_sterne[i].position = orte[i] + _messer.global_basis.inverse() * (_kamera.position - _messer.global_position).normalized() * 0.012
			_sterne[i].global_basis = _kamera.global_basis.rotated(_kamera.global_basis.z, t * 0.8 + i) * 0.030 * smoothstep(0.0, 1.0, w)


func _ergebnis() -> void:
	get_viewport().disable_3d = false
	Spiel.stand.dauerhaft.messer = true
	Ton.spiele("plattenkratzer")
	if Spiel.fistus:
		Spiel.fistus.schutz_zeit = Werte.zahl("szenen", "messer.schutz")
	Ereignisse.einblendung.emit(Texte.text("szene.zustechen"))
	if Spiel.laeuft():
		Spiel.zone.krawatte.sage(Texte.zufall("krawatte.eifersucht"), 0, true)
		Spiel.zone.nach_messerszene()


func naechstes_ziel() -> Dictionary:
	if griffe < 5 and zeit > 3.0:
		return {"name": "Griff in die Tasche %d" % griffe, "taste": "benutzen"}
	return {}
