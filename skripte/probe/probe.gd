extends Node3D
## Probeszene für die Technik: Raum, Licht, Menge, Figuren, Schlag und Ton. Kein Spielinhalt.
## Bild:  -- --foto=/pfad/bild.png --ansicht=ego|titel
## Film:  --write-movie build/film.avi --fixed-fps 24

var kamera: Camera3D
var fistus: Figur
var gast: Figur
var ton: AudioStreamPlayer
var anzeige: Messanzeige
var kugel: Node3D
var punkte: OmniLight3D
var requisiten: Node3D
var umwelt: Environment
var ansicht := "ego"
var aufnahme := false
var tempo := Vector3.ZERO


func _ready() -> void:
	aufnahme = Aufruf.nimmt_auf()
	if Aufruf.wert("ansicht"):
		ansicht = Aufruf.wert("ansicht")
	requisiten = load("res://modelle/requisiten.glb").instantiate()
	_umgebung()
	_raum()
	_licht()
	_menge()
	_figuren()
	_tisch()
	requisiten.free()
	if not aufnahme:
		anzeige = Messanzeige.new()
		anzeige.hinweis = "WASD laufen, Maus umsehen, Linksklick schlagen, R neu, 1 bis 4 Grafikstufe, F11 Vollbild, Esc beenden"
		add_child(anzeige)
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	stufe_setzen(Grafikstufe.startwert())
	if Aufruf.film():
		_film()
	elif aufnahme:
		_fotopose()
		Aufruf.fotografieren(self)


func stufe_setzen(stufe: String) -> void:
	Grafikstufe.anwenden(stufe, self, umwelt)
	# Lichtprojektion gibt es im OpenGL-Modus nicht, die Discokugel wäre dort ein weißer Fleck
	punkte.visible = RenderingServer.get_current_rendering_method() != "gl_compatibility"
	if anzeige:
		anzeige.stufe = stufe
		anzeige.neu_beginnen()


func _exit_tree() -> void:
	Materialien.leeren()


func ding(name_: String, pos: Vector3, dreh := 0.0, gross := 1.0, kipp := 0.0) -> Node3D:
	var n: Node3D = requisiten.get_node(name_).duplicate()
	add_child(n)
	n.position = pos
	n.rotation_degrees = Vector3(0, dreh, kipp)
	n.scale = Vector3.ONE * gross
	Materialien.anwenden(n)
	return n


func _flaeche(pos: Vector3, groesse: Vector3, farbe: Color, rau := 0.8, leuchten := 0.0) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	var b := BoxMesh.new()
	b.size = groesse
	m.mesh = b
	var s := StandardMaterial3D.new()
	s.albedo_color = farbe
	s.roughness = rau
	if leuchten > 0.0:
		s.emission_enabled = true
		s.emission = farbe
		s.emission_energy_multiplier = leuchten
	m.material_override = s
	m.position = pos
	add_child(m)
	return m


func _umgebung() -> void:
	var e := Environment.new()
	e.background_mode = Environment.BG_COLOR
	e.background_color = Color("#140a24")
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color("#7a4bb0")
	e.ambient_light_energy = 0.42
	e.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	e.tonemap_exposure = 1.0
	e.tonemap_white = 3.0
	e.glow_enabled = true
	e.glow_intensity = 0.55
	e.glow_bloom = 0.02
	e.glow_hdr_threshold = 1.0
	e.ssao_enabled = true
	e.ssao_intensity = 1.6
	e.volumetric_fog_enabled = true
	e.volumetric_fog_density = 0.022
	e.volumetric_fog_albedo = Color("#c9a0ff")
	e.volumetric_fog_emission = Color("#2a1050")
	e.volumetric_fog_emission_energy = 0.2
	e.adjustment_enabled = true
	e.adjustment_saturation = 1.12
	var w := WorldEnvironment.new()
	w.environment = e
	add_child(w)
	umwelt = e


func _raum() -> void:
	_flaeche(Vector3(0, -0.1, -4), Vector3(18, 0.2, 22), Color("#2b1b33"), 0.45)
	for i in 9:
		_flaeche(Vector3(0, 0.002, 5 - i * 2.2), Vector3(18, 0.004, 0.03), Color("#160d1c"))
	_flaeche(Vector3(0, 3, -13), Vector3(18, 6.4, 0.3), Color("#4a2b63"))
	_flaeche(Vector3(-8, 3, -4), Vector3(0.3, 6.4, 22), Color("#3d2456"))
	_flaeche(Vector3(8, 3, -4), Vector3(0.3, 6.4, 22), Color("#3a2a58"))
	_flaeche(Vector3(0, 6.1, -4), Vector3(18, 0.2, 22), Color("#1c1028"))
	for i in 5:
		_flaeche(Vector3(0, 5.75, 4 - i * 3.6), Vector3(16, 0.35, 0.28), Color("#2c1b2c"))
	_flaeche(Vector3(0, 0.35, -10.6), Vector3(11, 0.7, 4.4), Color("#2a1a3c"))
	_flaeche(Vector3(0, 0.62, -8.38), Vector3(11, 0.06, 0.04), Color("#ff3fae"), 0.5, 2.5)
	ding("djpult", Vector3(-2.3, 0.7, -10.4))
	for x: float in [-4.7, 4.7, 3.7]:
		ding("box_hoch", Vector3(x, 0.7, -11), -x * 3)
	ding("box_kurz", Vector3(-4.7, 3.0, -11), 14)
	ding("box_kurz", Vector3(4.7, 3.0, -11), -14)
	kugel = ding("discokugel", Vector3(0.7, 4.55, -4.2), 0, 1.0)
	_flaeche(Vector3(0.7, 5.6, -4.2), Vector3(0.03, 1.1, 0.03), Color("#888888"))
	ding("sofa", Vector3(4.7, 0, -1.6), -62)
	ding("lampe", Vector3(6.2, 0.62, -3.0), 0, 1.5)
	_flaeche(Vector3(6.2, 0.31, -3.0), Vector3(0.7, 0.62, 0.7), Color("#4a2b1d"))
	ding("fass", Vector3(-4.6, 0, -2.9))
	# Lichterkette
	var birne := SphereMesh.new()
	birne.radius = 0.05
	birne.height = 0.1
	birne.radial_segments = 8
	birne.rings = 4
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.mesh = birne
	mm.instance_count = 90
	for i in 90:
		var t := (i % 30) / 29.0
		var z: float = [-7.5, -3.5, 0.5][i / 30]
		mm.set_instance_transform(i, Transform3D(Basis(), Vector3(lerpf(-7.8, 7.8, t), 5.35 - absf(sin(t * PI * 4)) * 0.55, z)))
		mm.set_instance_color(i, [Color("#ffc46a"), Color("#ffb04a"), Color("#ff7ad0")][i % 3])
	var mi := MultiMeshInstance3D.new()
	mi.multimesh = mm
	mi.material_override = Materialien.hole("Leuchten")
	add_child(mi)
	# Laser
	var farben: Array[Color] = [Color("#ff2f7a"), Color("#29e6d6"), Color("#a34bff")]
	for i in 9:
		var von := Vector3([-4.7, 4.7, 0.0][i % 3], 5.2, -11.5)
		var bis := Vector3(-8 + i * 2.0, 2.6 + (i * 37 % 5) * 0.7, 3.5)
		var l := _flaeche((von + bis) / 2, Vector3(0.018, 0.018, von.distance_to(bis)), farben[i % 3], 1.0, 1.6)
		l.look_at_from_position((von + bis) / 2, bis)
		l.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


func _spot(von: Vector3, nach: Vector3, farbe: Color, kraft: float, winkel: float, schatten := false, nebel := 1.0) -> SpotLight3D:
	var s := SpotLight3D.new()
	add_child(s)
	s.look_at_from_position(von, nach, Vector3.FORWARD if absf((nach - von).normalized().y) > 0.98 else Vector3.UP)
	s.light_color = farbe
	s.light_energy = kraft
	s.spot_angle = winkel
	s.spot_range = 16
	s.spot_attenuation = 0.7
	s.shadow_enabled = schatten
	s.light_volumetric_fog_energy = nebel
	return s


func _punkt(pos: Vector3, farbe: Color, kraft: float, weite: float) -> void:
	var o := OmniLight3D.new()
	o.position = pos
	o.light_color = farbe
	o.light_energy = kraft
	o.omni_range = weite
	add_child(o)


func _licht() -> void:
	_spot(Vector3(0.7, 5.6, -6.6), Vector3(0.7, 0, -7.0), Color("#ffc67a"), 17, 18, true, 6.0).add_to_group("hauptlicht")
	_spot(Vector3(2.6, 4.2, 5.2), Vector3(0.2, 1.1, 1.2), Color("#ffe2c4"), 2.6, 34, true, 0.2)
	_spot(Vector3(-5.5, 4.6, 2.5), Vector3(-1.5, 0.8, 0.0), Color("#ff9ae0"), 2.6, 38, true, 0.4)
	_punkt(Vector3(-5, 3.5, -6), Color("#a02bff"), 3.4, 10)
	_punkt(Vector3(5.5, 3.6, -6), Color("#ff2fa0"), 2.6, 9)
	_punkt(Vector3(-6.5, 2.4, 0.5), Color("#e03bff"), 1.8, 7)
	_punkt(Vector3(6.6, 3.4, -5.0), Color("#1fd6c8"), 3, 8)
	_punkt(Vector3(6.2, 1.3, -2.8), Color("#ffab4a"), 2.2, 5)
	punkte = OmniLight3D.new()
	punkte.position = Vector3(0.7, 4.0, -4.2)
	punkte.omni_range = 16
	punkte.light_energy = 5
	punkte.light_projector = _punktmuster()
	punkte.shadow_enabled = true
	add_child(punkte)


func _punktmuster() -> Texture2D:
	var b := Image.create(1024, 512, false, Image.FORMAT_RGB8)
	var z := RandomNumberGenerator.new()
	z.seed = 11
	var farben: Array[Color] = [Color("#ffffff"), Color("#ff8ae0"), Color("#8af0ff"), Color("#c79aff")]
	for i in 420:
		var x := z.randi_range(0, 1010)
		var y := z.randi_range(60, 480)
		b.fill_rect(Rect2i(x, y, 9, 9), farben[i % 4] * z.randf_range(0.5, 1.0))
	return ImageTexture.create_from_image(b)


func _menge() -> void:
	var z := RandomNumberGenerator.new()
	z.seed = 5
	var hemden: Array[Color] = [Color("#7a2f6b"), Color("#2f5f8a"), Color("#b0413e"), Color("#3f7d5a"), Color("#c58b2f"), Color("#4a3f8f"), Color("#8f8aa5")]
	for art in 2:
		var vorlage: Node = load("res://modelle/menge%d.glb" % (art + 1)).instantiate()
		var netz: Mesh = vorlage.find_children("*", "MeshInstance3D", true, false)[0].mesh
		vorlage.free()
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_colors = true  # OpenGL rechnet sonst mit Schwarz
		mm.use_custom_data = true
		mm.mesh = netz
		var orte: Array[Vector3] = []
		while orte.size() < 55:
			var p := Vector3(z.randf_range(-7.3, 7.3), 0, z.randf_range(-7.9, -2.6))
			if absf(p.x - 0.7) < 1.5 or (p.x > 3.6 and p.z > -3.6):
				continue
			orte.append(p)
		mm.instance_count = orte.size()
		for i in orte.size():
			var g := z.randf_range(0.92, 1.06)
			mm.set_instance_transform(i, Transform3D(Basis(Vector3.UP, z.randf_range(-0.9, 0.9)).scaled(Vector3.ONE * g), orte[i]))
			var h := hemden[z.randi() % hemden.size()].srgb_to_linear()
			mm.set_instance_color(i, Color.WHITE)
			mm.set_instance_custom_data(i, Color(h.r, h.g, h.b, z.randf()))
		var mi := MultiMeshInstance3D.new()
		mi.multimesh = mm
		var s := ShaderMaterial.new()
		s.shader = load("res://shader/menge.gdshader")
		mi.material_override = s
		mi.add_to_group("menge")
		add_child(mi)


func _figuren() -> void:
	var albrecht := Figur.neu("albrecht")
	albrecht.scale = Vector3.ONE * 1.3
	albrecht.position = Vector3(0.7, 0, -6.6)
	add_child(albrecht)
	albrecht.spieler.play("drohen")
	gast = Figur.neu("hawaiigast")
	add_child(gast)
	gast.position = Vector3(-0.55, 0, 0.1)
	gast.rotation_degrees.y = 20
	gast.spieler.play("ruhe")
	fistus = Figur.neu("fistus")
	add_child(fistus)
	fistus.position = Vector3(0.1, 0, 1.5)
	fistus.rotation_degrees.y = 180
	fistus.spieler.play("ruhe")
	var griff := BoneAttachment3D.new()
	griff.bone_name = "LeftHand"
	fistus.skelett.add_child(griff)
	var pulle: Node3D = requisiten.get_node("schnaps").duplicate()
	griff.add_child(pulle)
	Materialien.anwenden(pulle)
	pulle.position = Vector3(0.0, 0.13, 0.02)
	pulle.rotation_degrees = Vector3(90, 0, 0)
	pulle.translate_object_local(Vector3(0, -0.14, 0))
	pulle.visible = ansicht == "titel"
	for i in 3:
		var k := Figur.neu("hawaiigast")
		add_child(k)
		k.position = Vector3([-1.6, 2.7, 3.0][i], 0, [-4.6, -4.4, -5.6][i])
		k.rotation_degrees.y = [70, -40, 160][i]
		k.spieler.play("umfallen")
		k.spieler.seek(0.86, true)
		k.spieler.pause()
		k.liegt = true
	kamera = Camera3D.new()
	kamera.fov = 72
	kamera.near = 0.03
	add_child(kamera)
	ton = AudioStreamPlayer.new()
	ton.stream = load("res://ton/schlag.wav")
	add_child(ton)


func _tisch() -> void:
	var o := Vector3(-1.15, 0, 1.75)
	ding("tisch", o, 8)
	var h := 0.768
	var liste := [["flasche_gruen", -0.72, -0.10, 0], ["flasche_braun", -0.60, -0.26, 0], ["becher", -0.12, -0.18, 0], ["becher", -0.02, -0.26, 0], ["becher", 0.42, 0.20, 20],
		["aschenbecher", 0.20, -0.05, 0], ["dose", 0.68, 0.10, 0], ["dose", 0.72, -0.20, 0], ["schnaps", 0.55, -0.26, 0]]
	for e: Array in liste:
		ding(e[0], o + Vector3(e[1], h, e[2]).rotated(Vector3.UP, deg_to_rad(8)), e[3])
	for i in 5:
		ding(["becher", "dose", "flasche_braun"][i % 3], Vector3(1.6 + i * 0.62, 0.045, 0.2 - (i * 7 % 4) * 0.5), i * 50, 1.0, 90)


func schlagen() -> void:
	fistus.spieler.play("schlag")
	fistus.spieler.queue("ruhe")
	await get_tree().create_timer(0.24).timeout
	var d := gast.global_position - fistus.global_position
	d.y = 0
	if d.length() < 2.2 and -d.normalized().dot(kamera.global_basis.z) > 0.5:
		ton.pitch_scale = randf_range(0.92, 1.08)
		ton.play()
		gast.treffer()


func _unhandled_input(e: InputEvent) -> void:
	if aufnahme:
		return
	if e is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		fistus.rotation.y -= e.relative.x * 0.0022
		kamera.rotation.x = clampf(kamera.rotation.x - e.relative.y * 0.0022, -1.2, 1.2)
	elif e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
		schlagen()
	elif e is InputEventKey and e.pressed and not e.echo:
		if e.keycode == KEY_ESCAPE:
			get_tree().quit()
		elif e.keycode >= KEY_1 and e.keycode <= KEY_4:
			stufe_setzen(Grafikstufe.WERTE.keys()[e.keycode - KEY_1])
		elif e.keycode == KEY_R:
			get_tree().reload_current_scene()
		elif e.keycode == KEY_F11:
			var voll := DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED if voll else DisplayServer.WINDOW_MODE_FULLSCREEN)


func _process(delta: float) -> void:
	kugel.rotation.y += delta * 0.4
	punkte.rotation.y += delta * 0.25
	if aufnahme:
		if Aufruf.film():
			_ego_kamera()
		return
	var r := Vector3(float(Input.is_physical_key_pressed(KEY_D)) - float(Input.is_physical_key_pressed(KEY_A)), 0, float(Input.is_physical_key_pressed(KEY_S)) - float(Input.is_physical_key_pressed(KEY_W))).normalized()
	tempo = tempo.lerp(r.rotated(Vector3.UP, fistus.rotation.y + PI) * 3.6, minf(1, delta * 10))
	fistus.position = (fistus.position + tempo * delta).clamp(Vector3(-7, 0, -7.6), Vector3(7, 0, 5.5))
	_ego_kamera()


func _ego_kamera() -> void:
	fistus.skelett.set_bone_pose_scale(fistus.skelett.find_bone("Head"), Vector3.ONE * 0.001)
	fistus.skelett.set_bone_pose_scale(fistus.skelett.find_bone("Neck"), Vector3.ONE * 0.001)
	kamera.global_position = fistus.global_position + Vector3(0, 1.66, 0) + fistus.global_basis.z * 0.02
	kamera.rotation.y = fistus.rotation.y + PI


func _fotopose() -> void:
	fistus.spieler.play("schlag")
	fistus.spieler.seek(0.29, true)
	fistus.spieler.pause()
	gast.liegt = true
	gast.spieler.play("umfallen")
	gast.spieler.seek(0.31, true)
	gast.spieler.pause()
	if ansicht == "titel":
		gast.position = Vector3(-1.75, 0.45, 0.3)
		gast.rotation_degrees.y = 62
		fistus.spieler.play("titelpose")
		fistus.spieler.seek(0.1, true)
		fistus.spieler.pause()
		fistus.position = Vector3(0.78, -0.04, 1.72)
		fistus.rotation_degrees.y = -20
		kamera.fov = 58
		kamera.look_at_from_position(Vector3(0.0, 1.50, 3.3), Vector3(0.06, 1.33, 0.0))
	else:
		_ego_kamera()
		kamera.rotation.x = -0.12


## Kurzer Ablauf in Ego-Sicht: umsehen, Gast umhauen, in die Menge gehen.
func _film() -> void:
	var vorn := fistus.rotation.y
	fistus.rotation.y = vorn + 0.45
	var w := create_tween().set_trans(Tween.TRANS_SINE)
	w.tween_property(fistus, "rotation:y", vorn - 0.05, 1.6)
	w.tween_callback(schlagen)
	w.tween_interval(1.1)
	w.tween_property(fistus, "position", Vector3(0.6, 0, -2.0), 2.0)
	w.parallel().tween_property(fistus, "rotation:y", vorn - 0.35, 2.0)
	w.tween_property(fistus, "rotation:y", vorn + 0.55, 1.8)
	w.tween_interval(0.3)
	w.tween_callback(get_tree().quit)
