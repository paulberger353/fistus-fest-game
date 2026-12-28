class_name Tripwelt
extends Node3D
## Was Fistus im Trip auf der Bühne sieht: Die Wände fliegen davon, die Bühne schwebt in Farbwirbeln, jeder in der Menge hat sein Gesicht.
## Dazu Augen, die ihm folgen, Pilze, kreisende Flaschen und Ringe, ringsum schweben Joints, Pillen und Tütchen so groß wie Boote, und es regnet Kleinkram. Nichts davon hat Kollision, alles bleibt außerhalb des Kampfplatzes.

const MITTE := Vector3(0, 1.0, -15.6)
## Was ganz hier drin steht, bleibt: Pult, Türme, Bierkasten, Nebelmaschine
const BUEHNE := AABB(Vector3(-7.95, 0.98, -31.6), Vector3(15.9, 5.2, 19.7))
const FLIEGT := 1.8
## So viel größer als ihr eigener sitzt sein Kopf auf den Leuten
const KOPF := 1.32
const REGEN := 150
const BUNT: Array[Color] = [Color("#ff3fae"), Color("#29d8e6"), Color("#ffc23a"), Color("#8a4bff"), Color("#5fe06a"), Color("#ff6a3a")]

var _uhr := 0.0
var _spirale: Node3D
var _gegen: Node3D
var _augen: Array[Node3D] = []
var _pilze: Array[Node3D] = []
var _kreis: Node3D
var _ringe: Array[Node3D] = []
var _riesen: Array[Node3D] = []
var _regen: MultiMeshInstance3D
var _tropfen: Array[Vector4] = []
## Netz -> alter Ort, dazu die Richtung, in die es davonfliegt
var _versteckt: Array[Dictionary] = []
var _luft := {}
var _toene: Array[ShaderMaterial] = []
var _koepfe: MultiMeshInstance3D
var _verdeckt := Callable()


func _ready() -> void:
	name = "Tripwelt"
	_raeume_welt_weg()
	_baue_himmel()
	_setze_koepfe_auf()
	_spirale = _teil("spirale", _baue_spirale)
	_gegen = _teil("strahlen", _baue_strahlen)
	var z := RandomNumberGenerator.new()
	z.seed = 4
	for i in 11:
		var a := _teil("auge_%d" % (i % 3), _baue_auge.bind(i % 3))
		var w := lerpf(-1.15, 1.15, i / 10.0)
		a.position = Vector3(sin(w) * 9.0, 4.4 + (i % 3) * 1.1, -10.2 - cos(w) * 1.5 + (i % 2) * 0.8) if i % 2 else Vector3(sin(w) * 7.0, 5.0 + (i % 3) * 0.7, -30.6)
		a.set_meta("gross", z.randf_range(0.7, 1.5))
		a.set_meta("ort", a.position)
		_augen.append(a)
	for p: Array in [[Vector3(-7.1, 1, -18.9), 2.6], [Vector3(7.1, 1, -19.4), 2.2], [Vector3(-6.4, 1, -31.2), 3.4], [Vector3(4.0, 1, -31.2), 2.9], [Vector3(-3.0, 1, -31.3), 1.9], [Vector3(6.7, 1, -30.6), 3.6], [Vector3(-7.2, 1, -12.6), 1.5], [Vector3(7.2, 1, -12.6), 1.7]]:
		var n := _teil("pilz_%d" % (_pilze.size() % 3), _baue_pilz.bind(_pilze.size() % 3))
		n.position = p[0]
		n.set_meta("gross", p[1])
		n.scale = Vector3.ONE * 0.01
		_pilze.append(n)
	_kreis = _teil("kreis", _baue_kreis)
	_kreis.position = MITTE + Vector3.UP * 4.4
	for i in 5:
		var r := _teil("ring_%d" % i, _baue_ring.bind(BUNT[i]))
		_ringe.append(r)
	# Neben und hinter der Scholle, nie über dem Kampfplatz
	for p: Array in [["joint", Vector3(-11.5, 3.6, -16.0), 1.25], ["pille", Vector3(11.0, 4.4, -15.0), 1.1], ["tuete", Vector3(-12.5, 5.2, -22.5), 1.3], ["joint", Vector3(12.0, 6.0, -21.5), 1.5], ["pille", Vector3(-10.5, 2.6, -28.0), 1.3],
			["tuete", Vector3(11.5, 3.2, -27.5), 1.2], ["pille", Vector3(-4.6, 8.4, -34.5), 1.5], ["joint", Vector3(5.0, 8.0, -34.0), 1.3], ["tuete", Vector3(-9.6, 7.4, -12.2), 1.0], ["pille", Vector3(9.8, 7.8, -11.4), 0.9]]:
		var n := _teil("riesen" + p[0], {"joint": _baue_joint, "pille": _baue_pille, "tuete": _baue_tuete}[p[0]])
		n.set_meta("ort", p[1])
		n.set_meta("gross", p[2])
		_riesen.append(n)
	_baue_regen(z)


## Alles außer der Bühne selbst, den Figuren und der Menge verschwindet, Großes fliegt sichtbar davon.
func _raeume_welt_weg() -> void:
	for wurzel in Spiel.zone.get_children():
		if wurzel == self or wurzel is Menge or wurzel is Kaempfer or wurzel is Fistus or wurzel is Figur or wurzel is Riesenkopf or not wurzel is Node3D:
			continue
		var netze := wurzel.find_children("*", "VisualInstance3D", true, false)
		netze.append(wurzel)
		for n: Node in netze:
			if not n is GeometryInstance3D or not n.visible:
				continue
			var kasten: AABB = n.global_transform * n.get_aabb()
			# Von der Kulisse der Bühne bliebe sonst Stückwerk stehen
			if BUEHNE.encloses(kasten) and not "Buehne_" in str(n.get_path()):
				continue
			var weg := kasten.get_center() - MITTE
			_versteckt.append({"netz": n, "ort": n.position, "weg": weg.normalized() + Vector3.UP * 0.4, "gross": kasten.get_longest_axis_size() > 3.0 and kasten.position.y < 9.0})
	var sicht := get_viewport()
	_luft = {"verdeckt": sicht.use_occlusion_culling}
	sicht.use_occlusion_culling = false
	var u := Spiel.zone.umwelt
	for e: String in ["background_color", "fog_enabled", "volumetric_fog_enabled", "ambient_light_energy", "ambient_light_color"]:
		_luft[e] = u.get(e)
	u.background_color = Color("#120420")
	u.fog_enabled = false
	u.volumetric_fog_enabled = false
	u.ambient_light_color = Color("#c8a0e0")
	u.ambient_light_energy = maxf(u.ambient_light_energy, 1.1)


func _baue_himmel() -> void:
	var kugel := SphereMesh.new()
	kugel.radius = 46.0
	kugel.height = 92.0
	kugel.radial_segments = 40
	kugel.rings = 20
	_flaeche(kugel, MITTE, 0.26, false)
	# Die Bühne ist eine Scholle, darunter dreht sich alles weiter
	var platte := BoxMesh.new()
	platte.size = Vector3(16.0, 0.16, 20.0)
	_flaeche(platte, Vector3(0, 0.92, -22), 0.34, true)
	var scheibe := CylinderMesh.new()
	scheibe.top_radius = 21.0
	scheibe.bottom_radius = 21.0
	scheibe.height = 0.02
	scheibe.radial_segments = 40
	_flaeche(scheibe, Vector3(0, -0.04, -9.0), 0.22, true)
	var scholle := MeshInstance3D.new()
	var kegel := CylinderMesh.new()
	kegel.top_radius = 1.0
	kegel.bottom_radius = 0.55
	kegel.height = 0.84
	kegel.radial_segments = 14
	scholle.mesh = kegel
	scholle.scale = Vector3(8.6, 1.0, 10.6)
	scholle.position = Vector3(0, 0.42, -22)
	scholle.material_override = Bau.farbe(Color("#3a1450"))
	add_child(scholle)


func _flaeche(netz: Mesh, ort: Vector3, hell: float, boden: bool) -> void:
	var m := MeshInstance3D.new()
	m.mesh = netz
	m.position = ort
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var s := ShaderMaterial.new()
	s.shader = load("res://shader/trip_himmel.gdshader")
	s.set_shader_parameter("hell", hell)
	s.set_shader_parameter("boden", 1.0 if boden else 0.0)
	s.set_shader_parameter("da", 0.0)
	m.material_override = s
	_toene.append(s)
	add_child(m)


## Auf jedem Hals in der Menge sitzt Fistus. Der Kopf hüpft im selben Takt wie der Körper darunter.
func _setze_koepfe_auf() -> void:
	var menge := Spiel.zone.menge
	if menge == null:
		return
	# Die Wände sind weg, also verdecken sie auch keinen mehr
	_verdeckt = menge.verdeckt
	menge.verdeckt = Callable()
	var vorlage: Node = load("res://modelle/trip.glb").instantiate()
	var netz: Mesh = vorlage.find_children("*", "MeshInstance3D", true, false)[0].mesh
	vorlage.free()
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_custom_data = true
	mm.mesh = netz
	mm.instance_count = menge.anzahl()
	var hals := Vector3(0, 1.52, 0)
	for i in menge.anzahl():
		var p := menge.ort(i)
		var weg := menge.blick - p
		var steht := Transform3D(Basis(Vector3.UP, atan2(weg.x, weg.z) + menge.dreh(i)).scaled(Vector3.ONE * menge.groesse(i)), p + Vector3.UP * menge.hoehe)
		mm.set_instance_transform(i, steht * Transform3D(Basis.from_scale(Vector3.ONE * KOPF), hals - hals * KOPF))
		mm.set_instance_custom_data(i, menge.takt(i))
	_koepfe = MultiMeshInstance3D.new()
	_koepfe.name = "Koepfe"
	_koepfe.multimesh = mm
	_koepfe.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var s := ShaderMaterial.new()
	s.shader = load("res://shader/trip_kopf.gdshader")
	_koepfe.material_override = s
	add_child(_koepfe)


## Danach ist alles wieder, wie es war
func _exit_tree() -> void:
	for v in _versteckt:
		if is_instance_valid(v.netz):
			v.netz.position = v.ort
			v.netz.visible = true
	_versteckt.clear()
	if Spiel.zone and is_instance_valid(Spiel.zone.menge):
		Spiel.zone.menge.verdeckt = _verdeckt
	get_viewport().use_occlusion_culling = _luft.verdeckt
	for e: String in _luft:
		if e != "verdeckt" and Spiel.zone and Spiel.zone.umwelt:
			Spiel.zone.umwelt.set(e, _luft[e])


func _teil(name_: String, macht: Callable) -> Node3D:
	var n := Node3D.new()
	Kulisse.haenge_an(n, Kulisse.hole("trip_" + name_, hash(name_) % 100, macht))
	add_child(n)
	return n


func _baue_spirale(k: Kulisse) -> void:
	k.stoff = "hell"
	for arm in 6:
		var vor := Vector2.ZERO
		var breit := 0.0
		for i in 26:
			var r := 0.12 + i * 0.16
			var w := TAU * arm / 6.0 + i * 0.21
			var p := Vector2.from_angle(w) * r
			var b := 0.05 + i * 0.022
			if i > 0:
				var q := (p - vor).normalized().orthogonal()
				k.vieleck(PackedVector2Array([vor - q * breit, p - q * b, p + q * b, vor + q * breit]), arm * 0.002, BUNT[arm].darkened(0.15 + 0.012 * i))
			vor = p
			breit = b


func _baue_strahlen(k: Kulisse) -> void:
	for i in 18:
		k.vieleck(PackedVector2Array([Vector2.ZERO, Vector2.from_angle(TAU * i / 18.0) * 9.0, Vector2.from_angle(TAU * (i + 1) / 18.0) * 9.0]), 0.0, Color("#2a0f4a") if i % 2 else Color("#5a1450"))


func _baue_auge(k: Kulisse, art: int) -> void:
	k.lage = Transform3D(Basis(Vector3.RIGHT, PI / 2.0), Vector3.ZERO)
	k.drehteil(Vector3.ZERO, [[-0.34, 0.1], [-0.2, 0.28], [0.0, 0.36], [0.2, 0.29], [0.3, 0.19]], Color("#f2ead8"), 10)
	k.stoff = "hell"
	k.drehteil(Vector3(0, 0.27, 0), [[0.0, 0.2], [0.05, 0.17]], BUNT[art * 2], 10)
	k.stoff = "matt"
	k.drehteil(Vector3(0, 0.31, 0), [[0.0, 0.09], [0.03, 0.08]], Color("#120a18"), 8)
	for i in 7:
		var w := TAU * i / 7.0
		k.rohr(Vector3(cos(w) * 0.34, 0.06, sin(w) * 0.34), Vector3(cos(w + 0.25) * 0.24, 0.24, sin(w + 0.25) * 0.24), 0.008, Color("#c8303a"), 3)
	# Nerv hängt hinten heraus
	var vor := Vector3(0, -0.3, 0)
	for i in 6:
		var p := vor + Vector3(sin(i * 1.3) * 0.08, -0.12, 0.05 + i * 0.02)
		k.rohr(vor, p, 0.035 - i * 0.004, Color("#c85a6a"), 5)
		vor = p


func _baue_pilz(k: Kulisse, art: int) -> void:
	var hut: Color = [Color("#d8302f"), Color("#6a3fd0"), Color("#e0802a")][art]
	k.drehteil(Vector3.ZERO, [[0.0, 0.16], [0.1, 0.12], [0.5, 0.085], [0.66, 0.1]], Color("#efe2cc"), 8)
	k.drehteil(Vector3(0, 0.44, 0), [[0.0, 0.17], [0.05, 0.09]], Color("#d8c8b0"), 8)
	k.drehteil(Vector3(0, 0.6, 0), [[0.0, 0.42], [0.05, 0.45], [0.17, 0.36], [0.27, 0.2], [0.31, 0.06]], hut, 11)
	k.stoff = "hell"
	for i in 10:
		var w := i * 2.4
		var h := 0.68 + (i % 3) * 0.075
		var r := [0.425, 0.355, 0.24][i % 3] as float
		k.kugel(Vector3(cos(w) * r, h, sin(w) * r), 0.045 - (i % 3) * 0.006, Color("#fff0c8"), 5)
	k.stoff = "matt"


func _baue_kreis(k: Kulisse) -> void:
	for i in 12:
		var w := TAU * i / 12.0
		k.stelle(Vector3(cos(w) * 5.6, sin(w * 3.0) * 0.5, sin(w) * 2.6), rad_to_deg(w), i * 47.0, i * 31.0)
		match i % 4:
			0: k.flasche(Vector3(0, -0.2, 0), 0.5, 0.075, Color("#3f7a3a"), Color("#ffc23a"), 7)
			1: k.becher(Vector3.ZERO, Color("#ff3f5a"))
			2:
				k.drehteil(Vector3.ZERO, [[0.0, 0.28], [0.02, 0.28]], Color("#15101c"), 14)
				k.stoff = "hell"
				k.drehteil(Vector3(0, 0.021, 0), [[0.0, 0.1], [0.004, 0.1]], BUNT[i % 6], 10)
				k.stoff = "matt"
			3: k.drehteil(Vector3.ZERO, [[-0.09, 0.05], [-0.05, 0.1], [0.05, 0.1], [0.09, 0.05]], BUNT[(i + 2) % 6], 8)


## Zweieinhalb Meter, die Spitze glüht
func _baue_joint(k: Kulisse) -> void:
	k.belag = Kulisse.PUTZ
	k.drehteil(Vector3(0, -1.3, 0), [[0.0, 0.10], [0.5, 0.13]], Color("#d8b070"), 10)
	k.drehteil(Vector3(0, -0.8, 0), [[0.0, 0.13], [0.7, 0.18], [1.4, 0.24], [1.85, 0.25]], Color("#f4ecd8"), 10)
	for i in 3:
		k.drehteil(Vector3(0, -0.5 + i * 0.5, 0), [[0.0, 0.158 + i * 0.036], [0.03, 0.160 + i * 0.036]], Color("#d8ccb0"), 10, Basis(Vector3.BACK, 0.2))
	k.stoff = "hell"
	k.drehteil(Vector3(0, 1.05, 0), [[0.0, 0.255], [0.10, 0.24], [0.22, 0.12]], Color("#ff6a20"), 9)
	k.drehteil(Vector3(0, 1.20, 0), [[0.0, 0.17], [0.12, 0.06]], Color("#ffd060"), 7)
	k.stoff = "matt"


func _baue_pille(k: Kulisse) -> void:
	k.belag = Kulisse.LACK
	k.drehteil(Vector3.ZERO, [[-0.95, 0.10], [-0.86, 0.28], [-0.65, 0.40], [0.0, 0.42]], Color("#ff3fae"), 12)
	k.drehteil(Vector3.ZERO, [[0.0, 0.40], [0.65, 0.38], [0.86, 0.27], [0.95, 0.10]], Color("#fff4e0"), 12)
	# Sie grinst
	k.stoff = "hell"
	for s: float in [-1.0, 1.0]:
		k.kugel(Vector3(s * 0.13, 0.50, 0.36), 0.05, Color("#29103c"), 6)
	for i in 7:
		var w := PI * (0.2 + i * 0.1)
		k.kugel(Vector3(cos(w) * 0.17, 0.36 - sin(w) * 0.12, 0.39), 0.028, Color("#29103c"), 5)
	k.stoff = "matt"


func _baue_tuete(k: Kulisse) -> void:
	k.belag = Kulisse.LACK
	for s: float in [-1.0, 1.0]:
		k.lage = Transform3D(Basis(Vector3.UP, 0.0 if s > 0.0 else PI), Vector3.ZERO)
		k.vieleck(PackedVector2Array([Vector2(-0.62, -0.75), Vector2(0.62, -0.75), Vector2(0.66, 0.62), Vector2(-0.66, 0.62)]), 0.10, Color("#cfe4ee"))
		k.vieleck(PackedVector2Array([Vector2(-0.52, -0.66), Vector2(0.52, -0.66), Vector2(0.54, -0.02), Vector2(0.22, 0.12), Vector2(-0.16, 0.0), Vector2(-0.52, 0.16)]), 0.115, Color("#ffffff"))
		k.feld(Vector2(0, 0.52), Vector2(1.30, 0.11), 0.112, Color("#e8303a"))
	k.lage = Transform3D.IDENTITY
	k.quader(Vector3(0, -0.76, 0), Vector3(1.26, 0.06, 0.20), Color("#a8c4d4"))
	k.quader(Vector3(0, 0.60, 0), Vector3(1.34, 0.12, 0.20), Color("#e8303a"))
	for s: float in [-0.64, 0.64]:
		k.quader(Vector3(s, -0.74, 0), Vector3(0.05, 1.36, 0.19), Color("#b8d2e0"))


## Kleine Pillen fallen langsam rings um die Scholle, alle in einem Zeichenaufruf
func _baue_regen(z: RandomNumberGenerator) -> void:
	var k := CapsuleMesh.new()
	k.radius = 0.07
	k.height = 0.26
	k.radial_segments = 6
	k.rings = 1
	var stoff := StandardMaterial3D.new()
	stoff.vertex_color_use_as_albedo = true
	stoff.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	k.material = stoff
	var m := MultiMesh.new()
	m.transform_format = MultiMesh.TRANSFORM_3D
	m.use_colors = true
	m.mesh = k
	m.instance_count = REGEN
	for i in REGEN:
		var w := z.randf() * TAU
		var ort := MITTE + Vector3(cos(w) * z.randf_range(9.5, 17.0), 0, -6.0 + sin(w) * z.randf_range(12.0, 19.0))
		_tropfen.append(Vector4(ort.x, z.randf() * 14.0, ort.z, z.randf_range(0.7, 1.6)))
		m.set_instance_color(i, BUNT[i % BUNT.size()].lightened(0.25))
	_regen = MultiMeshInstance3D.new()
	_regen.multimesh = m
	_regen.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_regen.custom_aabb = AABB(Vector3(-20, -6, -45), Vector3(40, 22, 50))
	add_child(_regen)


func _baue_ring(k: Kulisse, ton: Color) -> void:
	k.stoff = "hell"
	for i in 28:
		var a := Vector2.from_angle(TAU * i / 28.0)
		var b := Vector2.from_angle(TAU * (i + 1) / 28.0)
		k.viereck(Vector3(a.x * 0.96, 0, a.y * 0.96), Vector3(a.x, 0, a.y), Vector3(b.x, 0, b.y), Vector3(b.x * 0.96, 0, b.y * 0.96), ton)


func _process(delta: float) -> void:
	_uhr += delta
	var da := smoothstep(0.0, 1.6, _uhr)
	if _uhr - delta < FLIEGT:
		var t := _uhr / FLIEGT
		for v in _versteckt:
			if is_instance_valid(v.netz):
				v.netz.position = v.ort + v.weg * t * t * 34.0
				v.netz.visible = v.gross and t < 1.0
		for s in _toene:
			s.set_shader_parameter("da", clampf(t, 0.0, 1.0))
	# Beide drehen sich wie ein Heiligenschein hinter dem Riesenkopf und verdecken ihn so nie
	var riese: Node3D = Spiel.zone.get_node_or_null("Riesenkopf") if is_instance_valid(Spiel.zone) else null
	var lage := riese.global_transform.orthonormalized() if riese else Transform3D(Basis.IDENTITY, MITTE + Vector3(0, 8.4, -25.0))
	var weit := maxf(da, 0.001) * (1.0 + sin(_uhr * 2.2) * 0.06)
	_spirale.global_transform = lage * Transform3D(Basis(Vector3.BACK, -_uhr * 0.9).scaled(Vector3(weit, weit, 1.0) * 3.3), Vector3(0, 0, -7.0))
	_gegen.global_transform = lage * Transform3D(Basis(Vector3.BACK, _uhr * 0.12).scaled(Vector3(weit, weit, 1.0) * 2.1), Vector3(0, 0, -7.8))
	_kreis.rotation.y = _uhr * 0.35
	_kreis.scale = Vector3.ONE * da
	var auge := Spiel.fistus.augen() if is_instance_valid(Spiel.fistus) else MITTE
	for i in _augen.size():
		var a := _augen[i]
		var gross: float = a.get_meta("gross") * maxf(da, 0.05)
		a.position = a.get_meta("ort") + Vector3(sin(_uhr * 0.7 + i) * 0.3, sin(_uhr * 1.1 + i * 2.0) * 0.35, 0)
		a.look_at(auge, Vector3.UP, true)
		a.scale = Vector3(gross, gross * (0.12 if fmod(_uhr + i * 0.77, 3.6) < 0.12 else 1.0), gross)
	for i in _pilze.size():
		var p := _pilze[i]
		var g: float = p.get_meta("gross") * maxf(ease(clampf((_uhr - 0.5 - i * 0.35) / 1.2, 0.0, 1.0), 0.35), 0.01)
		p.scale = Vector3(g * (1.0 - sin(_uhr * 3.0 + i) * 0.05), g * (1.0 + sin(_uhr * 3.0 + i) * 0.08), g)
		p.rotation.z = sin(_uhr * 1.3 + i * 1.7) * 0.10
	for i in _ringe.size():
		var t := fmod(_uhr * 0.22 + i / 5.0, 1.0)
		_ringe[i].position = Vector3(0, 1.03 + i * 0.002, -15.6)
		_ringe[i].scale = Vector3(0.3 + t * 7.0, 1.0, 0.3 + t * 3.6)
		_ringe[i].visible = da > 0.3
	for i in _riesen.size():
		var r := _riesen[i]
		var o: Vector3 = r.get_meta("ort")
		r.position = o + Vector3(sin(_uhr * 0.5 + i * 1.9) * 0.6, sin(_uhr * 0.8 + i) * 0.5, cos(_uhr * 0.4 + i) * 0.4)
		r.rotation = Vector3(sin(_uhr * 0.6 + i) * 0.35, sin(_uhr * 0.35 + i * 1.3) * 0.7, 0.5 + sin(_uhr * 0.45 + i * 2.0) * 0.6)
		r.scale = Vector3.ONE * (r.get_meta("gross") * maxf(smoothstep(0.3 + i * 0.12, 1.6 + i * 0.12, _uhr), 0.01))
	_regen.visible = da > 0.2
	for i in REGEN:
		var p := _tropfen[i]
		var y := 12.0 - fposmod(p.y + _uhr * p.w, 14.0)
		_regen.multimesh.set_instance_transform(i, Transform3D(Basis.from_euler(Vector3(_uhr * p.w + i, i * 1.7, _uhr * 0.8 * p.w)), Vector3(p.x, y, p.z)))
