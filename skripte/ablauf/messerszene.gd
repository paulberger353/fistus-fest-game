class_name Messerszene
extends Zwischenszene
## Fistus greift fünfmal in die Hosentasche und verliebt sich in das Messer. Als Film mit eigenen feinen Modellen
## (quellen/film_messer.py) auf einer eigenen kleinen Bühne: Fistus schaut nach +z, der Club liegt hinter ihm.

const SCHNITTE := [0.0, 2.0, 4.5, 7.83, 11.17, 15.33]
## Trübe Kneipenlampe, beim Refrain mit einem Hauch Rosa
const WARM := Color("#ffc98a")
const ROSA := Color("#f2b89e")
const RAND_LINKS := Color("#c9783c")
const RAND_RECHTS := Color("#7f8f68")
## Ebene, die nur die Kamera für das Spiegelbild in der Klinge sieht
const EBENE_SPIEGEL := 2

## Haltungen eines Arms: Handgelenk, Ellbogen zeigt nach, Finger zeigen nach, Handrücken zeigt nach
const HAENGT := [Vector3(-0.270, 0.955, 0.060), Vector3(-0.7, 1.1, -0.5), Vector3(0.05, -1, 0.12), Vector3(-0.8, 0, 0.5)]
const TASCHE := [Vector3(-0.158, 0.985, 0.142), Vector3(-0.8, 1.2, -0.4), Vector3(0.16, -1, -0.30), Vector3(-0.35, 0, 1)]
const TASTET := [Vector3(-0.175, 1.030, 0.165), Vector3(-0.8, 1.2, -0.3), Vector3(0.20, -1, -0.12), Vector3(-0.30, 0.1, 1)]
const ZIEHT := [Vector3(-0.250, 1.150, 0.260), Vector3(-0.9, 1.0, -0.3), Vector3(0.25, -0.25, 0.9), Vector3(-0.5, 0.8, 0.2)]
const ZEIGT := [Vector3(-0.285, 1.400, 0.290), Vector3(-0.8, 0.8, 0.0), Vector3(0.32, 0.90, 0.10), Vector3(-0.22, 0.12, -1)]
const WIRFT := [Vector3(-0.440, 1.450, 0.200), Vector3(-0.7, 0.9, -0.2), Vector3(-0.60, 0.75, 0.15), Vector3(-0.30, 0.20, -0.90)]
const HERZ := [Vector3(0.150, 1.270, 0.190), Vector3(0.7, 0.9, 0.0), Vector3(-0.80, 0.42, 0.02), Vector3(0.12, 0.10, 1)]
## Messer neben dem Gesicht, Handrücken zur Kamera
const HAELT := [Vector3(-0.240, 1.500, 0.250), Vector3(-0.7, 0.8, 0.0), Vector3(0.96, 0.20, 0.10), Vector3(-0.10, 0.05, 1)]
## Lage des Messers in der Faust und zwischen den Fingerspitzen am Ende des Griffs
const IN_FAUST := Transform3D(Basis(Vector3(0, -1, 0), Vector3(-1, 0, 0), Vector3(0, 0, -1)), Vector3(-0.010, -0.0375, -0.079))
const SPITZEN_NORMAL := Vector3(0, 0.40, -0.92)
const SPITZEN_LAENGS := Vector3(-0.75, -0.60, -0.26)
const SPITZEN_ORT := Vector3(-0.0145, -0.0645, -0.1255)

var griffe := 0
var _seit := 0.0
var _refrain := -1.0
var _kamera: Camera3D
var _buehne: SubViewport
var _halter: SubViewportContainer
var _figur: Filmfistus
var _messer: Blondie
var _teile: Array[Node3D] = []
var _hinweis_griff: Label
var _satz: Label
var _schnitt := -1
var _umwelt: Environment
var _himmel: ShaderMaterial
var _linse: CameraAttributesPractical
var _haupt: SpotLight3D
var _fuell: OmniLight3D
var _saeume: Array[SpotLight3D] = []
var _leuchten: Array[ShaderMaterial] = []
var _kegel: MeshInstance3D
var _kugel: Node3D
## Kulisse und Licht. Für den Blick aus seinen Augen dreht sich beides mit, der Club liegt dann vor ihm.
var _umgebung := Node3D.new()
var _rauch: MeshInstance3D
var _sterne: Array[MeshInstance3D] = []
var _schwebt := Node3D.new()
var _spiegel: SubViewport
var _spiegelkamera: Camera3D
var _blass: ShaderMaterial
var _blende: ShaderMaterial
## Farben und Korn des Filmmaterials
var _korn: ShaderMaterial
var _wurf := Vector3.ZERO
var _farbe := 0.0


func _init() -> void:
	super()
	kennung = "messer"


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
	_korn = ShaderMaterial.new()
	_korn.shader = load("res://shader/film_korn.gdshader")
	_halter.material = _korn
	_leuchten.append(_korn)
	flaeche.add_child(_halter)
	flaeche.move_child(_halter, 1)
	_buehne = SubViewport.new()
	_buehne.own_world_3d = true
	_buehne.msaa_3d = Viewport.MSAA_4X
	_halter.add_child(_buehne)
	_umwelt = Environment.new()
	_umwelt.background_mode = Environment.BG_COLOR
	_umwelt.background_color = Color("#17100b")
	var himmel := Sky.new()
	_himmel = ShaderMaterial.new()
	_himmel.shader = load("res://shader/film_himmel.gdshader")
	himmel.sky_material = _himmel
	_umwelt.sky = himmel
	_umwelt.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	_umwelt.ambient_light_color = Color("#6e543f")
	_umwelt.ambient_light_energy = 0.42
	_umwelt.reflected_light_source = Environment.REFLECTION_SOURCE_SKY
	_umwelt.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	_umwelt.tonemap_white = 1.6
	_umwelt.glow_enabled = true
	_umwelt.glow_intensity = 0.10
	_umwelt.glow_bloom = 0.0
	_umwelt.glow_hdr_threshold = 1.4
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
	var k := Filmfistus.kiste("film_messer_kulisse")
	for n: String in ["club", "roehren"]:
		var m := MeshInstance3D.new()
		m.mesh = k[n]
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_umgebung.add_child(m)
		Materialien.anwenden(m)
	var kugel := MeshInstance3D.new()
	kugel.mesh = k.spiegelkugel
	kugel.position = Vector3(-1.05, 2.75, -2.6)
	for i in kugel.mesh.get_surface_count():
		kugel.set_surface_override_material(i, Filmfistus.film_stoff("Klinge") if kugel.mesh.surface_get_material(i).resource_name == "Klinge" else Materialien.hole("Farbe"))
	_umgebung.add_child(kugel)
	_kugel = kugel
	for x: float in [-4.6, 0.0, 4.6]:
		var l := OmniLight3D.new()
		l.position = Vector3(x, 2.6, -4.6)
		l.light_color = [Color("#d8743a"), Color("#a8703c"), Color("#7a8a58")][int(signf(x)) + 1]
		l.light_energy = 2.8
		l.omni_range = 5.5
		_umgebung.add_child(l)
	# Die Aussehen-Streuung ist reine Zierde und braucht nicht den Zufall des Spiels
	var z := RandomNumberGenerator.new()
	z.seed = 11
	# Die Menge steht im Dunkeln, nur das Gegenlicht zeichnet sie
	var dunkel := ShaderMaterial.new()
	dunkel.shader = load("res://shader/farbe.gdshader")
	dunkel.set_shader_parameter("kante", 0.40)
	dunkel.set_shader_parameter("links", RAND_LINKS)
	dunkel.set_shader_parameter("rechts", RAND_RECHTS)
	for g in 3:
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_colors = true
		mm.mesh = k["gast_%d" % (g + 1)]
		mm.instance_count = 16
		for i in 16:
			var b := Basis(Vector3.UP, z.randf_range(-0.6, 0.6)).scaled(Vector3.ONE * z.randf_range(0.92, 1.08))
			mm.set_instance_transform(i, Transform3D(b, Vector3((i - 7.5) * 0.72 + g * 0.24 + z.randf_range(-0.12, 0.12), z.randf_range(-0.05, 0.06), -2.5 - g * 0.75 + z.randf_range(-0.25, 0.25))))
			mm.set_instance_color(i, Color(0.20, 0.15, 0.11) * z.randf_range(0.7, 1.3))
		var m := MultiMeshInstance3D.new()
		m.multimesh = mm
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		m.material_override = dunkel
		_umgebung.add_child(m)
	_streue(0, 46, z, func(i: int) -> Array:
		var tief := z.randf_range(2.2, 5.5)
		return [Vector3(z.randf_range(-1.1, 1.1) * tief, 1.55 + z.randf_range(-0.42, 0.60) * tief, -tief), z.randf_range(0.05, 0.13) * tief * 0.8, [Color("#d8743a"), Color("#ffb46a"), Color("#b84a34"), Color("#ffd8a0"), Color("#8a9a60")][i % 5]])
	_streue(1, 260, z, func(_i: int) -> Array:
		return [Vector3(z.randf_range(-1.3, 1.3), z.randf_range(0.7, 2.1), z.randf_range(-1.2, 1.1)), z.randf_range(0.003, 0.009), Color("#ffe8d0")])
	_kegel = MeshInstance3D.new()
	var kegel := CylinderMesh.new()
	kegel.top_radius = 0.10
	kegel.bottom_radius = 1.05
	kegel.height = 3.6
	kegel.radial_segments = 48
	kegel.cap_top = false
	kegel.cap_bottom = false
	_kegel.mesh = kegel
	_kegel.material_override = _rauchstoff(true, Color(1.0, 0.80, 0.55, 0.13))
	_kegel.position = Vector3(-0.35, 2.15, -0.95)
	_kegel.rotation = Vector3(0.10, 0, -0.12)
	_umgebung.add_child(_kegel)
	# Kneipenrauch zieht in Bahnen durch den Raum
	for i in 6:
		var wolke := MeshInstance3D.new()
		wolke.mesh = QuadMesh.new()
		(wolke.mesh as QuadMesh).size = Vector2(4.2, 1.9) * (1.0 + 0.25 * i)
		wolke.position = Vector3([0.9, -1.1, 0.4, -0.6, 1.4, -1.6][i], 1.45 + 0.12 * (i % 3), -0.55 - 0.55 * i)
		var stoff := _rauchstoff(false, Color(0.46, 0.34, 0.23, 0.13))
		stoff.set_shader_parameter("schwaden", true)
		wolke.material_override = stoff
		wolke.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_umgebung.add_child(wolke)


func _rauchstoff(kegel: bool, ton: Color) -> ShaderMaterial:
	var s := ShaderMaterial.new()
	s.shader = load("res://shader/film_rauch.gdshader")
	s.set_shader_parameter("kegel", kegel)
	s.set_shader_parameter("ton", ton)
	_leuchten.append(s)
	return s


func _lichtstoff(art: int, hell: float) -> ShaderMaterial:
	var s := ShaderMaterial.new()
	s.shader = load("res://shader/film_licht.gdshader")
	s.set_shader_parameter("art", art)
	s.set_shader_parameter("hell", hell)
	_leuchten.append(s)
	return s


## Viele Lichtkreise oder Staubkörner in einem Zeichenaufruf. gib(i) -> [Ort, Größe, Farbe]
func _streue(art: int, zahl: int, z: RandomNumberGenerator, gib: Callable) -> void:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.use_custom_data = true
	mm.mesh = QuadMesh.new()
	mm.instance_count = zahl
	for i in zahl:
		var a: Array = gib.call(i)
		mm.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3.ONE * a[1]), a[0]))
		mm.set_instance_color(i, a[2])
		mm.set_instance_custom_data(i, Color(z.randf(), z.randf(), 0, 0))
	var m := MultiMeshInstance3D.new()
	m.multimesh = mm
	m.material_override = _lichtstoff(art, 0.20 if art == 0 else 0.45)
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_umgebung.add_child(m)


func _baue_teile() -> void:
	_figur = Filmfistus.neu(Spiel.koerper.stufe(), Spiel.stand.kleidung)
	_buehne.add_child(_figur)
	_rauch = MeshInstance3D.new()
	var band := PlaneMesh.new()
	band.size = Vector2(0.022, 0.42)
	band.orientation = PlaneMesh.FACE_Z
	band.subdivide_depth = 26
	_rauch.mesh = band
	_rauch.material_override = _rauchstoff(false, Color(0.80, 0.74, 0.64, 0.36))
	_rauch.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_buehne.add_child(_rauch)
	_messer = Blondie.neu()
	_messer.visible = false
	_figur.griff.add_child(_messer)
	for i in 5:
		var q := MeshInstance3D.new()
		q.mesh = QuadMesh.new()
		q.material_override = _lichtstoff(2, 0.45)
		q.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		q.visible = false
		_messer.add_child(q)
		_sterne.append(q)
	var kram := Filmfistus.kiste("film_messer_kram")
	for i in 4:
		var t := Node3D.new()
		for n: String in ["kram_%d" % (i + 1)] + (["fusseln"] if i == 3 else []):
			var netz := MeshInstance3D.new()
			netz.mesh = kram[n]
			netz.material_override = _figur._stoff("Stoff") if i < 2 else (Filmfistus.film_stoff("Folie") if i == 2 else _figur._stoff("Haar"))
			t.add_child(netz)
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
	_spiegelkamera.fov = 24.0
	_spiegelkamera.near = 0.02
	_spiegel.add_child(_spiegelkamera)
	# Vom Kampf hängen Blutstropfen, ein Becher und sein Bier in der Luft
	_buehne.add_child(_schwebt)
	var becher := Sache.hole_netz("becher")
	becher.position = Vector3(0.44, 1.62, 0.35)
	becher.rotation = Vector3(0.7, 0.4, -1.9)
	_schwebt.add_child(becher)
	var z := RandomNumberGenerator.new()
	z.seed = 5
	var perle := SphereMesh.new()
	perle.radial_segments = 14
	perle.rings = 8
	for i in 46:
		var p := MeshInstance3D.new()
		p.mesh = perle
		var bier := i % 2 == 0
		p.material_override = Bau.farbe(Color("#d89a2a") if bier else Color("#a01018"), 0.35, 0.03)
		p.position = Vector3(0.40, 1.66, 0.36) + Vector3(-z.randf() * 0.34, z.randfn() * 0.06 + 0.05, z.randfn() * 0.07) if bier else Vector3(z.randf_range(-0.62, -0.20), z.randf_range(1.15, 1.85), z.randf_range(0.05, 0.5))
		p.scale = Vector3(1, z.randf_range(1.0, 1.7), 1) * z.randf_range(0.008, 0.026)
		p.rotation = Vector3(z.randf() * 3.0, 0, z.randf() * 3.0)
		_schwebt.add_child(p)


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
	_rauch.global_position = _figur.glut_ort() + Vector3(0, 0.21, 0)
	for s in _leuchten:
		s.set_shader_parameter("uhr", zeit)


## Der Refrain macht das Licht nur weicher und etwas röter, es bleibt eine Kneipe
func _faerbe() -> void:
	var t := smoothstep(0.0, 1.0, _farbe)
	_haupt.light_color = WARM.lerp(Color("#ffc2a0"), t)
	_haupt.light_energy = lerpf(2.5, 2.2, t)
	_fuell.light_color = Color("#a8805c").lerp(ROSA, t)
	_fuell.light_energy = lerpf(0.35, 0.55, t)
	_saeume[0].light_color = RAND_LINKS.lerp(ROSA, t * 0.4)
	_saeume[0].light_energy = lerpf(1.6, 2.0, t)
	_saeume[1].light_color = RAND_RECHTS.lerp(ROSA, t * 0.4)
	_saeume[1].light_energy = lerpf(1.1, 1.4, t)
	_umwelt.ambient_light_color = Color("#6e543f").lerp(Color("#8a604c"), t)
	_umwelt.background_color = Color("#17100b").lerp(Color("#2c1812"), t)


## Erstes Bild, damit beim Aufblenden schon alles steht
func _spiele_vorspiel() -> void:
	_suche()
	_faerbe()
	_figur.zeige()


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
	_figur.kopfhaltung = Vector3(0.36 * runter, 0.10 * sin((zeit - 1.6) * 5.5) * runter, 0.03 * sin(zeit * 2.0))
	_figur.blick = auge.lerp(Vector3(-0.1, 0.9, 0.35), runter)
	_figur.brauen = 0.7 * runter
	_figur.kummer = 0.3 * runter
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
	_figur.handform("Right", "halten" if t > 0.10 and t < 1.0 else "offen")
	var teil := _teile[mini(griffe, 4) - 1]
	for i in 4:
		_teile[i].visible = _teile[i] == teil and t > 0.24 and t < 1.6
	var faust: Transform3D = _figur.arme.Right.hand.transform
	var spitze := faust * Vector3(-0.0225, -0.0605, -0.130)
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
	_figur.blick = Vector3(-0.12, 0.9, 0.35).lerp(teil.position + Vector3(0, -0.04, 0), schaut).lerp(auge, smoothstep(1.7, 1.9, t))
	_figur.brauen = lerpf(0.7, 0.35, traurig)
	_figur.kummer = 0.3 + 0.7 * traurig
	_figur.lang = traurig
	_figur.mund = 0.10 + 0.25 * schaut * (1.0 - traurig)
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
		ende()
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
	_rauch.layers = EBENE_SPIEGEL if nah else 1
	_kegel.visible = not nah
	_umgebung.rotation.y = PI if nah else 0.0
	_umwelt.sky_rotation.y = PI if nah else 0.0
	_linse.dof_blur_amount = 0.45 if nah else 0.30
	_schwebt.visible = false
	_spiegel.render_target_update_mode = SubViewport.UPDATE_ALWAYS if n == 3 else SubViewport.UPDATE_DISABLED
	_figur.messer_im_auge(1.0 if n == 4 else 0.0)
	_figur.kummer = 0.0
	_figur.lang = 0.0
	if n == 0:
		return
	_messer.visible = true
	_figur.handform("Right", "zeigen" if n == 1 else "griff")
	if n == 1:
		var x := SPITZEN_NORMAL.normalized()
		var y := (SPITZEN_LAENGS - x * x.dot(SPITZEN_LAENGS)).normalized()
		var b := Basis(x, y, x.cross(y))
		_messer.transform = Transform3D(b, SPITZEN_ORT + b * Vector3(0, 0.044, 0.001))
	else:
		_messer.transform = IN_FAUST
	if n == 1:
		Ton.musik("refrain")
	if nah:
		Ton.spiele("glitzern")


## Die Hand stockt in der Tasche, dann trifft es ihn wie ein Schlag
func _stockt(t: float) -> void:
	var h := TASCHE.duplicate()
	h[0] += Vector3(0.005 * sin(t * 46.0), 0.010 * sin(t * 31.0), 0) * smoothstep(0.55, 0.35, t)
	_fuehre("Right", h)
	_fuehre("Left", HAENGT)
	_figur.handform("Right", "offen")
	var liebe := smoothstep(0.55, 0.95, t)
	_figur.verliebt = liebe + 0.10 * sin(clampf((t - 0.95) / 0.35, 0.0, 1.0) * PI)
	_figur.brauen = 0.7 * (1.0 - liebe)
	_figur.kopfhaltung = Vector3(0.36, 0, 0).lerp(Vector3(-0.04, 0.05, 0.08), liebe)
	_figur.blinzeln = clampf(1.0 - absf(t - 0.50) / 0.10, 0.0, 1.0)
	_figur.blick = Vector3(-0.12, 0.9, 0.35).lerp(_kamera.position + Vector3(0, 0.1, 0.5), liebe)
	var zoom := smoothstep(0.35, 0.95, t)
	_stelle(Vector3(0.05, 1.57, 1.27).lerp(Vector3(0.07, 1.68, 1.12), zoom), Vector3(-0.09, 1.58, 0).lerp(Vector3(0, 1.675, 0.05), zoom), lerpf(45.0, 30.0, zoom) - 1.5 * t)
	_linse.dof_blur_far_distance = 2.0


## Stellt die rechte Hand so, dass das Messer von seinen Augen aus mit dieser Steigung im Bild liegt.
## dreh dreht es um seine Längsachse, das Gesicht zeigt bei 0 genau zu ihm.
func _richte_messer(gelenk: Vector3, steigung: float, dreh: float) -> void:
	var laengs := Vector3(-cos(steigung), sin(steigung), 0)
	var flach := Vector3(0, 0, 1).rotated(laengs, dreh)
	var ziel := Basis(flach, laengs, flach.cross(laengs))
	var hand := ziel * _messer.basis.orthonormalized().inverse()
	_figur.arm("Right", gelenk, Vector3(-0.9, 0.6, 0.0), -hand.z, hand.y)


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
	_figur.verliebt = 1.0
	_figur.mund = _sprich(t, 0.35, 2.2) - 0.12
	_figur.kopfhaltung = Vector3(0.03 + 0.02 * sin(t * 2.0), -0.13, 0.13 + 0.05 * sin(t * 1.4))
	_figur.blick = _messer.global_transform * Vector3(0, 0.17, 0)
	_figur.blinzeln = maxf(clampf(1.0 - absf(t - 2.55) / 0.10, 0.0, 1.0), clampf(1.0 - absf(t - 2.85) / 0.10, 0.0, 1.0))
	_stelle(Vector3(0.10, 1.60, 1.20), Vector3(-0.045, 1.610, 0.05), lerpf(45.0, 28.0, smoothstep(0.0, 1.0, t / 3.33)))
	_linse.dof_blur_far_distance = 1.9
	_linse.dof_blur_far_transition = 1.4
	# Es lässt ihn nicht aus den Augen und lächelt ihn an
	_messer.blick = _figur.kopf.global_transform * Vector3(0, 0.15, 0.12)
	_messer.lid = _lidschlag(t, 0.75) + _lidschlag(t, 2.70)
	_messer.laecheln = 0.7 + 0.3 * smoothstep(1.6, 2.2, t)
	_messer.mund_auf = 0.55 * smoothstep(2.2, 2.5, t)
	_messer.mund_rund = 0.0
	_messer.brauen = 0.5 + 0.5 * sin(t * 2.2)
	_funkle(t, [0.7, 9.0, 2.9, 9.0, 9.0])


## Mund zu einem gesprochenen Satz: Silben von ab bis bis
static func _sprich(t: float, ab: float, bis: float) -> float:
	if t < ab or t > bis:
		return 0.0
	return 0.42 * absf(sin((t - ab) * 9.5)) * smoothstep(0.0, 0.1, t - ab)


func _spiegle(t: float) -> void:
	var steigung := 1.88 + 0.03 * sin(t * 1.1)
	_richte_messer(Vector3(-0.170, 1.420, 0.330), steigung, 0.12 * sin(t * 1.3) - 0.02)
	_figur.verliebt = 1.0
	_figur.kopfhaltung = Vector3.ZERO
	_figur.mund = 0.0
	_figur.blinzeln = _lidschlag(t, 1.75)
	# Oben auf der Klinge spiegelt sich sein Auge, darunter schaut sie ihn an und formt lautlos etwas
	_spiegelkamera.look_at_from_position(Vector3(-0.045 + 0.010 * sin(t * 0.9), 1.755, 0.46), Vector3(-0.052, 1.752, 0.10))
	_figur.blick = _spiegelkamera.position
	_messer.spiegle(_spiegel.get_texture(), smoothstep(0.1, 0.7, t), steigung)
	var mitte := _messer.global_transform * Vector3(0, 0.154, 0.002)
	_stelle(mitte + Vector3(0.012 - 0.010 * t, 0.030, -0.285 + 0.012 * t), mitte, 36.0, 1.6)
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
	_figur.verliebt = 1.0 + 0.06 * sin(t * 6.0)
	_figur.mund = _sprich(t, 0.5, 1.7) - 0.1
	_figur.kopfhaltung = Vector3(0, 0, 0.05 * sin(t * 1.2))
	_figur.blick = _kamera.position
	_figur.blinzeln = clampf(1.0 - absf(t - 2.45) / 0.11, 0.0, 1.0)
	var zoom := smoothstep(0.0, 1.0, t / 4.16)
	_stelle(Vector3(0, 1.735, 1.12), Vector3(0, lerpf(1.700, 1.752, minf(zoom * 1.6, 1.0)), 0.10), lerpf(28.0, 14.0, zoom), 0.6)
	_linse.dof_blur_far_distance = 1.6
	_dunkle(zoom)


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
			_sterne[i].scale = Vector3.ONE * 0.070 * smoothstep(0.0, 1.0, w)


func _ergebnis() -> void:
	Spiel.stand.dauerhaft.messer = true
	Filmfistus.leeren()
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
