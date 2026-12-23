class_name Fahrtbuehne
extends Node3D
## Bühne der Autofahrt mit Maria: der Wagen steht, die nächtliche Straße zieht vorbei.
## stelle(t) stellt alles für eine Sekunde der Fahrt her, ohne sich etwas zu merken. So ist jedes Bild wiederholbar.
## Raum wie im Wagen: +z fährt voraus, Maria sitzt bei +x am Steuer, Fistus bei −x.

const KNOPF := Vector3(-0.085, 0.792, 0.338)
const SPIEGEL := Vector3(0, 1.335, 0.385)
const ANZEIGE := Vector3(0, 0.895, 0.337)
const EINSTELLUNGEN := ["strasse", "scheibe", "radio", "wippen", "flasche", "dose", "joint", "seite", "pillen", "linien", "nase", "pilze", "trip", "feier", "kippt"]
## Einstellungen aus Fistus' Augen
const ICH := ["radio", "flasche", "joint", "pillen", "linien", "trip", "kippt"]
const SCHLEIFE := 132.0
const LATERNEN := 22.0
## Nase von Fistus im Raum des Kopfgelenks
const NASE := Vector3(0.0, 0.110, 0.120)
const NASENLOCH := Vector3(-0.012, -0.022, -0.004)
const MUND := Vector3(0.0, 0.060, 0.118)
## Pulverlinien auf dem Armaturenbrett: Mitte der vordersten
const LINIEN := Vector3(-0.37, 0.9775, 0.475)
const PUSTE := 64
const TROPFEN := 40
## Was im Spiel gerade wirkt, je von 0 bis 1
const MITTEL := ["alkohol", "gras", "pulver", "pillen", "pilze"]

var kamera: Camera3D
var fistus: Sitzfigur
var maria: Sitzfigur
var umwelt: Environment
## Wirkung je Mittel, für das Bild
var wirkt := {}
var rausch := 0.0
var lider := 0.0
var einstellung := ""

var _ab := {}
var _strasse: Node3D
var _laternen: Array[SpotLight3D] = []
var _neon: Array[OmniLight3D] = []
var _bordlicht: OmniLight3D
var _radiolicht: OmniLight3D
var _glutlicht: OmniLight3D
var _flammenlicht: OmniLight3D
var _wagen: MeshInstance3D
var _lenkrad: Node3D
var _knopf: Node3D
var _anzeige: Node3D
var _balken: Array[MeshInstance3D] = []
var _raeder: Array[Node3D] = []
var _duftbaum: Node3D
var _flasche: Node3D
var _inhalt: Node3D
var _joint: Node3D
var _feuerzeug: Node3D
var _flamme: Node3D
var _karte: Node3D
var _schein: Node3D
var _haufen: Node3D
var _linien: Array[Node3D] = []
var _rauch: MultiMesh
var _tropfen: MultiMesh
var _dose: Node3D
var _schaum: Node3D
var _bonbondose: Node3D
var _pillen: Node3D
var _tuete: Node3D
var _pilz: Node3D
var _zweite: Node3D
var _baumgesicht: MeshInstance3D
var _knopfgesicht: MeshInstance3D
var _hausstoffe: Array[ShaderMaterial] = []
var _laternenstoff: ShaderMaterial


func _init() -> void:
	name = "Fahrt"
	for e: String in EINSTELLUNGEN:
		_ab[e] = Werte.zahl("szenen", "maria.ab_" + e)


func ende() -> float:
	return Werte.zahl("szenen", "maria.ab_schwarz")


func beginn(e: String) -> float:
	return _ab[e]


func _ready() -> void:
	umwelt = Environment.new()
	umwelt.background_mode = Environment.BG_COLOR
	umwelt.background_color = Color("#0b0a20")
	umwelt.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	umwelt.ambient_light_color = Color("#8f86a4")
	umwelt.ambient_light_energy = 0.36
	umwelt.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	umwelt.glow_enabled = true
	umwelt.glow_intensity = 0.45
	umwelt.glow_bloom = 0.06
	umwelt.fog_enabled = true
	umwelt.fog_light_color = Color("#241a44")
	umwelt.fog_density = 0.012
	var we := WorldEnvironment.new()
	we.environment = umwelt
	add_child(we)
	kamera = Camera3D.new()
	kamera.near = 0.02
	kamera.far = 120.0
	add_child(kamera)
	_baue_strasse()
	_baue_wagen()
	_baue_sachen()
	_baue_licht()
	fistus = Sitzfigur.neu("fistus")
	add_child(fistus)
	maria = Sitzfigur.neu("maria")
	add_child(maria)
	_baue_rauch()
	stelle(_ab.strasse)


func _teil(datei: String, name_: String) -> Node3D:
	var m := MariaAuto.teil(datei, name_)
	add_child(m)
	return m


func _baue_wagen() -> void:
	_wagen = _teil("wagen", "wagen")
	# Die Scheiben spiegeln im Film weniger, sonst liegt ein Schleier auf den Gesichtern
	for i in _wagen.mesh.get_surface_count():
		if _wagen.get_surface_override_material(i) == Materialien.hole("Glas"):
			var glas: StandardMaterial3D = Materialien.hole("Glas").duplicate()
			glas.albedo_color.a = 0.14
			glas.rim = 0.25
			_wagen.set_surface_override_material(i, glas)
	_teil("innen", "innen")
	_teil("innen", "kram")
	_lenkrad = _teil("innen", "lenkrad")
	_knopf = _teil("innen", "knopf")
	_anzeige = _teil("innen", "anzeige")
	_anzeige.position = ANZEIGE
	_anzeige.rotation_degrees.x = 8.0
	for i in 12:
		var b := _teil("innen", "balken") as MeshInstance3D
		b.reparent(_anzeige, false)
		_balken.append(b)
	_duftbaum = _teil("innen", "duftbaum")
	_duftbaum.position = SPIEGEL
	for r: Vector3 in MariaAuto.RAEDER:
		var halter := Node3D.new()
		halter.position = r
		halter.rotation.y = 0.0 if r.x > 0.0 else PI
		add_child(halter)
		var rad := _teil("wagen", "rad")
		rad.reparent(halter, false)
		_raeder.append(rad)


func _baue_sachen() -> void:
	_flasche = _teil("innen", "schnapsflasche")
	# Dickes Glas, damit man die Flasche in der Hand auch vor hellem Grund erkennt
	for i in (_flasche as MeshInstance3D).mesh.get_surface_count():
		if (_flasche as MeshInstance3D).get_surface_override_material(i) == Materialien.hole("Glas"):
			var glas: StandardMaterial3D = Materialien.hole("Glas").duplicate()
			glas.albedo_color = Color(1.0, 0.86, 0.60, 0.72)
			(_flasche as MeshInstance3D).set_surface_override_material(i, glas)
	_inhalt = _teil("innen", "schnaps_inhalt")
	_inhalt.reparent(_flasche, false)
	_inhalt.position.y = -0.097
	_joint = _teil("innen", "joint")
	_teil("innen", "glut").reparent(_joint, false)
	_feuerzeug = _teil("innen", "feuerzeug")
	_flamme = _teil("innen", "flamme")
	_flamme.reparent(_feuerzeug, false)
	_flamme.position = Vector3(0, 0.060, 0)
	_karte = _teil("innen", "karte")
	_schein = _teil("innen", "schein")
	_dose = _teil("innen", "dose")
	_schaum = _teil("innen", "schaum")
	_schaum.reparent(_dose, false)
	_schaum.position = Vector3(0, 0.055, 0)
	_bonbondose = _teil("innen", "bonbondose")
	_pillen = _teil("innen", "pillen")
	_tuete = _teil("innen", "tuete")
	_pilz = _teil("innen", "pilz")
	# Die zweite Flasche ist grün
	_zweite = _teil("innen", "schnapsflasche")
	for i in (_zweite as MeshInstance3D).mesh.get_surface_count():
		if (_zweite as MeshInstance3D).get_surface_override_material(i) == Materialien.hole("Glas"):
			var gruen: StandardMaterial3D = Materialien.hole("Glas").duplicate()
			gruen.albedo_color = Color(0.30, 0.72, 0.34, 0.80)
			(_zweite as MeshInstance3D).set_surface_override_material(i, gruen)
	_baumgesicht = _teil("innen", "gesichtchen")
	_baumgesicht.reparent(_duftbaum, false)
	_baumgesicht.transform = Transform3D(Basis(Vector3.UP, PI).scaled(Vector3.ONE * 0.95), Vector3(0, -0.122, -0.002))
	_knopfgesicht = _teil("innen", "gesichtchen")
	_knopfgesicht.reparent(_knopf, false)
	var perlen := (MariaAuto.teil("innen", "tropfen")).mesh
	_tropfen = MultiMesh.new()
	_tropfen.transform_format = MultiMesh.TRANSFORM_3D
	_tropfen.use_colors = true
	_tropfen.mesh = perlen
	_tropfen.instance_count = TROPFEN
	var regen := MultiMeshInstance3D.new()
	regen.multimesh = _tropfen
	regen.material_override = Materialien.hole("Matt")
	regen.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	regen.custom_aabb = AABB(Vector3(-2, 0, -2), Vector3(4, 3, 4))
	add_child(regen)
	_haufen = _teil("innen", "haeufchen")
	_haufen.position = LINIEN + Vector3(0.20, -0.001, 0.07)
	_haufen.scale = Vector3.ONE * 0.62
	for i in 3:
		var l := _teil("innen", "linie")
		l.position = LINIEN + Vector3(-0.05, 0, i * 0.028)
		_linien.append(l)


func _baue_licht() -> void:
	for i in 3:
		var s := SpotLight3D.new()
		s.light_color = [Color("#ffb468"), Color("#ffa24c"), Color("#ffc080")][i]
		s.light_energy = 14.0
		s.spot_range = 15.0
		s.spot_angle = 62.0
		s.spot_attenuation = 0.8
		s.rotation_degrees.x = -90.0
		s.shadow_enabled = i < 2
		s.shadow_blur = 1.5
		add_child(s)
		_laternen.append(s)
	for i in 2:
		var n := OmniLight3D.new()
		n.light_color = [Color("#e0567a"), Color("#d8a040")][i]
		n.light_energy = 2.0
		n.omni_range = 9.0
		n.light_specular = 0.0
		add_child(n)
		_neon.append(n)
	_bordlicht = _omni(Vector3(0.0, 1.40, 0.22), Color("#ffa860"), 0.42, 1.6, false)
	_radiolicht = _omni(Vector3(0, 0.98, 0.10), Color("#8fd8dc"), 0.0, 1.1, false)
	_glutlicht = _omni(Vector3.ZERO, Color("#ff7a30"), 0.0, 0.5)
	_flammenlicht = _omni(Vector3.ZERO, Color("#ffb050"), 0.0, 0.8)
	for v: float in [-1.0, 1.0]:
		var s := SpotLight3D.new()
		s.position = Vector3(v * 0.62, 0.74, 2.15)
		s.rotation_degrees = Vector3(-7, 180, 0)
		s.light_color = Color("#fff0d0")
		s.light_energy = 9.0
		s.spot_range = 26.0
		s.spot_angle = 27.0
		add_child(s)


func _omni(ort: Vector3, ton: Color, kraft: float, weit: float, glanz := true) -> OmniLight3D:
	var l := OmniLight3D.new()
	l.position = ort
	l.light_color = ton
	l.light_energy = kraft
	l.omni_range = weit
	l.light_specular = 1.0 if glanz else 0.0
	add_child(l)
	return l


## Eine Schleife Stadt, die sich alle SCHLEIFE Meter wiederholt
func _baue_strasse() -> void:
	_strasse = Node3D.new()
	add_child(_strasse)
	var grund := Bau.klotz(Vector3(0, -0.21, 30), Vector3(60, 0.2, 260), Color("#23232e"), 0.0, 0.45)
	add_child(grund)
	for v: float in [-1.0, 1.0]:
		add_child(Bau.klotz(Vector3(v * 7.3, -0.1, 30), Vector3(4.4, 0.2, 260), Color("#4a4854")))
	var haeuser := [["haus_vier", 5.6], ["haus_schild", 5.0], ["haus_schmal", 2.6], ["haus_breit", 15.7], ["haus_balkon", 5.0], ["haus_hoch", 5.0], ["haus_mitte", 5.6], ["haus_vier_rot", 5.6]]
	for runde in 2:
		for v: float in [-1.0, 1.0]:
			var z := runde * SCHLEIFE - 30.0
			var i := 0 if v > 0.0 else 3
			while z < (runde + 1) * SCHLEIFE - 30.0 - 2.0:
				var h: Array = haeuser[i % haeuser.size()]
				var n := Sache.hole_netz(h[0]) as Node3D
				n.position = Vector3(v * 12.6, 0, z + h[1] / 2.0)
				n.rotation_degrees.y = -90.0 * v
				n.set_meta("weich", "haus")
				_strasse.add_child(n)
				z += h[1] + 0.1
				i += 1
			var k := 0
			while k * LATERNEN < SCHLEIFE:
				var la := Sache.hole_netz("laterne")
				la.position = Vector3(v * 5.6, 0, runde * SCHLEIFE - 30.0 + k * LATERNEN + (LATERNEN / 2.0 if v > 0.0 else 0.0))
				la.set_meta("weich", "laterne")
				_strasse.add_child(la)
				k += 1
			for a: Array in [["auto_flach", 9.0], ["auto_silber", 24.0], ["auto_taxi", 47.0], ["auto_kombi", 71.0], ["auto_flach", 84.0], ["auto_rot", 113.0]]:
				var w := Sache.hole_netz(a[0])
				w.position = Vector3(v * 4.0 if v < 0.0 else 4.2, 0, runde * SCHLEIFE - 30.0 + a[1] + (13.0 if v > 0.0 else 0.0))
				w.rotation_degrees.y = 0.0 if v < 0.0 else 180.0
				_strasse.add_child(w)
	for i in 44:
		_strasse.add_child(Bau.klotz(Vector3(1.75, -0.009, i * 6.0 - 30.0), Vector3(0.14, 0.012, 2.6), Color("#c8c4b4")))
	for m: GeometryInstance3D in _strasse.find_children("*", "GeometryInstance3D", true, false):
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_mache_weich()


## Häuser und Laternen bekommen eigene Stoffe, die schwanken und verlaufen können
func _mache_weich() -> void:
	for leuchtet: float in [0.0, 1.0]:
		var h: ShaderMaterial = Materialien.hole("Matt").duplicate()
		h.set_shader_parameter("leuchtet", leuchtet)
		_hausstoffe.append(h)
	_laternenstoff = Materialien.hole("Matt").duplicate()
	for n: Node in _strasse.get_children():
		if not n.has_meta("weich"):
			continue
		for m: MeshInstance3D in n.find_children("*", "MeshInstance3D", true, false) + ([n] if n is MeshInstance3D else []):
			for i in m.mesh.get_surface_count():
				var alt := m.get_surface_override_material(i)
				if n.get_meta("weich") == "laterne":
					m.set_surface_override_material(i, _laternenstoff)
				else:
					m.set_surface_override_material(i, _hausstoffe[1 if alt == Materialien.hole("Leuchten") else 0])


func _baue_rauch() -> void:
	var g := Gradient.new()
	g.set_color(0, Color(1, 1, 1, 0.55))
	g.set_color(1, Color(1, 1, 1, 0))
	g.add_point(0.45, Color(1, 1, 1, 0.22))
	var bild := GradientTexture2D.new()
	bild.gradient = g
	bild.fill = GradientTexture2D.FILL_RADIAL
	bild.fill_from = Vector2(0.5, 0.5)
	bild.fill_to = Vector2(0.5, 0.0)
	var stoff := StandardMaterial3D.new()
	stoff.albedo_texture = bild
	stoff.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	stoff.vertex_color_use_as_albedo = true
	stoff.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	stoff.billboard_keep_scale = true
	stoff.proximity_fade_enabled = true
	stoff.proximity_fade_distance = 0.06
	stoff.roughness = 1.0
	stoff.backlight_enabled = true
	stoff.backlight = Color(0.5, 0.5, 0.5)
	var karte := QuadMesh.new()
	karte.size = Vector2.ONE
	karte.material = stoff
	_rauch = MultiMesh.new()
	_rauch.transform_format = MultiMesh.TRANSFORM_3D
	_rauch.use_colors = true
	_rauch.mesh = karte
	_rauch.instance_count = PUSTE
	var m := MultiMeshInstance3D.new()
	m.multimesh = _rauch
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	m.custom_aabb = AABB(Vector3(-2, 0, -2), Vector3(4, 3, 4))
	add_child(m)


# --- Rechnen --------------------------------------------------------------

## 0 vor von, 1 nach bis, dazwischen weich
static func sanft(t: float, von: float, bis: float) -> float:
	return smoothstep(von, bis, t)


## Weg durch Stützpunkte [Zeit, Wert], dazwischen weich
static func weg(t: float, punkte: Array) -> Variant:
	if t <= punkte[0][0]:
		return punkte[0][1]
	for i in range(1, punkte.size()):
		if t < punkte[i][0]:
			return lerp(punkte[i - 1][1], punkte[i][1], smoothstep(punkte[i - 1][0], punkte[i][0], t))
	return punkte[-1][1]


## Lage eines Gegenstands: die Achse zeigt nach achse, oben etwa nach hoch
static func liegt(ort: Vector3, z: Vector3, hoch := Vector3.UP) -> Transform3D:
	var zz := z.normalized()
	var x := hoch.cross(zz).normalized()
	return Transform3D(Basis(x, zz.cross(x), zz), ort)


## Faust um eine Stange: der Daumen zeigt entlang der Stange, die Finger kommen aus finger
func _umfasse(wer: Sitzfigur, seite: String, form: String, ort: Vector3, daumen: Vector3, finger: Vector3, ellbogen := Vector3.ZERO) -> void:
	var d := daumen.normalized()
	var f := (finger - d * finger.dot(d)).normalized()
	wer.greife(seite, form, ort, f, f.cross(d) if seite == "rechts" else d.cross(f), ellbogen)


func _seit(e: String) -> float:
	return _zeit - _ab[e]


var _zeit := 0.0
## 0 bis 1: so stark wippen beide, erst wenn das Radio läuft
var _tanz := 0.0
## So viele Tropfen fliegen in diesem Bild schon
var _nass := 0
var _schlag := 0.0


func stelle(t: float) -> void:
	_zeit = t
	einstellung = EINSTELLUNGEN[0]
	for e: String in EINSTELLUNGEN:
		if t >= _ab[e]:
			einstellung = e
	var musik: float = _ab.radio + Werte.zahl("szenen", "maria.radio_an")
	_tanz = sanft(t, musik, musik + 1.2)
	_schlag = (t - musik) * Ton.TAKTE.ingo / 60.0
	_berechne_wirkung(t)
	lider = 0.0
	_stelle_strasse(t)
	_stelle_radio(t, musik)
	for s: Node3D in [_flasche, _joint, _feuerzeug, _karte, _schein, _dose, _bonbondose, _pillen, _tuete, _pilz, _zweite]:
		s.visible = false
	_flamme.visible = false
	_nass = 0
	_glutlicht.light_energy = 0.0
	_flammenlicht.light_energy = 0.0
	_fuehre_maria(t)
	_fuehre_fistus(t)
	fistus.ohne_kopf(einstellung in ICH)
	_wagen.visible = true
	_stelle_kamera(t)
	_stelle_rauch(t)
	while _nass < TROPFEN:
		_tropfe(Vector3.ZERO, 0.0, Color.WHITE)


## Was er gerade im Blut hat. Jedes Mittel kommt nach dem Schlucken und bleibt bis zum Schluss mit im Spiel.
func _berechne_wirkung(t: float) -> void:
	wirkt = {
		"alkohol": weg(t, [[_ab.flasche + 0.9, 0.0], [_ab.flasche + 2.5, 0.50], [_ab.dose + 2.2, 0.72], [_ab.pillen, 0.62], [_ab.trip, 0.45], [_ab.feier + 1.0, 0.80], [_ab.kippt + 1.4, 1.0]]),
		"gras": weg(t, [[_ab.joint + 0.9, 0.0], [_ab.joint + 2.0, 0.75], [_ab.seite + 1.0, 1.0], [_ab.pillen + 0.5, 0.75], [_ab.linien + 1.6, 0.35], [_ab.trip, 0.20], [_ab.feier + 1.0, 0.40], [_ab.kippt + 1.2, 0.70]]),
		"pillen": weg(t, [[_ab.pillen + 2.2, 0.0], [_ab.pillen + 3.1, 0.85], [_ab.linien + 1.4, 0.45], [_ab.nase + 1.0, 0.35], [_ab.pilze, 0.45], [_ab.trip, 0.55], [_ab.feier, 0.75], [_ab.kippt + 1.0, 0.80]]),
		"pulver": weg(t, [[_ab.linien + 1.8, 0.0], [_ab.linien + 2.6, 0.80], [_ab.nase + 1.0, 1.0], [_ab.pilze + 1.0, 0.45], [_ab.trip, 0.20], [_ab.feier + 0.8, 0.40], [_ab.kippt + 1.2, 0.35]]),
		"pilze": weg(t, [[_ab.pilze + 1.4, 0.0], [_ab.trip + 0.5, 0.95], [_ab.trip + 3.0, 1.0], [_ab.feier + 0.8, 0.70], [_ab.kippt + 1.2, 1.0]]),
	}
	rausch = weg(t, [[_ab.flasche, 0.0], [_ab.dose + 2.0, 0.45], [_ab.seite + 1.0, 0.70], [_ab.pilze, 0.75], [_ab.kippt + 1.5, 1.0]])
	# Wer die beiden von außen sieht, soll ihre Gesichter noch erkennen
	if not einstellung in ICH:
		for m: String in MITTEL:
			wirkt[m] *= 0.48


## Mit dem Joint wird alles langsamer, Straße und Bäumchen gehen dann nach dieser Uhr
func _fahrzeit(t: float) -> float:
	var ab: float = _ab.joint + 1.4
	return t - 0.55 * clampf(t - ab, 0.0, _ab.pillen + 1.0 - ab) - 0.35 * clampf(t - _ab.trip, 0.0, _ab.feier - _ab.trip)


func _stelle_strasse(t: float) -> void:
	var tempo := Werte.zahl("szenen", "maria.tempo")
	var weg_ := _fahrzeit(t) * tempo
	_strasse.position.z = -fposmod(weg_, SCHLEIFE)
	for i in _raeder.size():
		var v := 1.0 if i % 2 == 0 else -1.0
		_raeder[i].rotation.x = v * fposmod(weg_ / 0.345, TAU)
	for i in _laternen.size():
		# Abwechselnd rechts und links, jede wandert von vorn nach hinten über den Wagen
		var z := fposmod(-weg_ + i * LATERNEN / 2.0 * 1.0 + 1.0, LATERNEN * 1.5) - LATERNEN * 0.75
		_laternen[i].position = Vector3((1.0 if i % 2 == 0 else -1.0) * 3.4, 4.8, z)
		_laternen[i].rotation_degrees = Vector3(-90, 0, 0)
		_laternen[i].light_energy = 11.0 * (1.0 - smoothstep(LATERNEN * 0.5, LATERNEN * 0.75, absf(z)))
	for i in _neon.size():
		var z := fposmod(-weg_ * 1.0 + i * 31.0, 58.0) - 29.0
		_neon[i].position = Vector3(3.6 if i == 0 else -3.6, 1.9, z)
	var pilze: float = wirkt.pilze
	for h: ShaderMaterial in _hausstoffe:
		h.set_shader_parameter("wabern", 1.5 * pilze + 0.25 * wirkt.pillen)
		h.set_shader_parameter("uhr", t)
	_laternenstoff.set_shader_parameter("zerlaufen", pilze)
	_laternenstoff.set_shader_parameter("uhr", t)
	_duftbaum.scale = Vector3.ONE * (1.0 + pilze * (0.35 + 0.12 * sin(t * 2.6)))
	_baumgesicht.visible = pilze > 0.35
	_knopfgesicht.visible = pilze > 0.35
	_baumgesicht.set_blend_shape_value(0, _stimme(t, 0.8))
	_duftbaum.rotation = Vector3(0.10 * sin(t * 2.3) + 0.05, 0.5 * sin(t * 0.9), 0.16 * sin(t * 1.7 + 0.5))


func _stelle_radio(t: float, musik: float) -> void:
	var an := t >= musik
	_knopf.position = KNOPF
	var gedreht := -2.4 * sanft(t, musik - 0.55, musik + 0.35)
	_knopf.rotation = Vector3(0, 0, gedreht)
	_knopf.scale = Vector3.ONE * (1.0 + 0.45 * float(wirkt.pilze))
	# Sein Gesicht bleibt aufrecht, egal wie weit er gedreht ist
	_knopfgesicht.transform = Transform3D((Basis(Vector3.BACK, 0.22 * sin(_schlag * PI) - gedreht) * Basis(Vector3.UP, PI)).scaled(Vector3.ONE * 0.80), Vector3(0, 0, -0.026))
	_knopfgesicht.set_blend_shape_value(0, _stimme(t + 0.7, 0.9))
	var hell := sanft(t, musik, musik + 0.25) 
	_anzeige.visible = an and hell > 0.3
	for i in _balken.size():
		var puls := pow(1.0 - fposmod(_schlag, 1.0), 1.6)
		var h := 0.006 + 0.034 * (0.25 + 0.75 * absf(sin(_schlag * (1.1 + i * 0.37) + i * 1.9))) * (0.45 + 0.55 * puls)
		_balken[i].transform = Transform3D(Basis.from_scale(Vector3(0.0095, h, 0.002)), Vector3(-0.078 + i * 0.0142, -0.034, -0.004))
	_radiolicht.light_energy = 0.38 * hell * (0.8 + 0.2 * sin(_schlag * TAU))


func _stimme(t: float, tempo := 1.0) -> float:
	return clampf(0.35 + 0.45 * sin(t * 7.3 * tempo) + 0.35 * sin(t * 11.9 * tempo + 1.0), 0.0, 1.0)


# --- Figuren --------------------------------------------------------------

## Maria fährt: beide Hände am Lenkrad oder eine trommelt, der Blick geht auf die Straße. Sie singt und lacht mit.
## Soll sie einmal selbst mitmachen, bekommt sie hier wie Fistus je Einstellung eigene Hände.
func _fuehre_maria(t: float) -> void:
	var einschlag := deg_to_rad(5.0 * sin(t * 0.9) + 2.0 * sin(t * 2.1))
	_lenkrad.transform = MariaAuto.lenkrad_lage(einschlag)
	var w := _schlag * PI
	var a := _tanz
	var hin := 0.0
	match einstellung:
		"scheibe": hin = -34.0 * sanft(_seit("scheibe"), 0.5, 1.0) * (1.0 - sanft(_seit("scheibe"), 1.7, 2.2))
		"wippen": hin = -30.0 * sanft(_seit("wippen"), 1.2, 1.6) * (1.0 - sanft(_seit("wippen"), 2.2, 2.6))
		"joint": hin = -46.0 * sanft(_seit("joint"), 1.6, 2.0)
		"seite": hin = -26.0 * sanft(_seit("seite"), 0.6, 1.1)
		"nase": hin = -52.0 * sanft(_seit("nase"), 0.7, 1.2)
		"feier": hin = -38.0 * (sanft(_seit("feier"), 0.3, 0.7) - sanft(_seit("feier"), 1.1, 1.5) + sanft(_seit("feier"), 1.9, 2.2))
		"dose": hin = -40.0 * sanft(_seit("dose"), 0.3, 0.7)
		"pilze": hin = -44.0 * sanft(_seit("pilze"), 0.5, 0.9)
		"trip": hin = -56.0 * sanft(_seit("trip"), 1.6, 2.2)
		"kippt": hin = -52.0 * sanft(_seit("kippt"), 0.1, 0.5)
	# Sie schüttelt den Kopf über ihn
	var nein := 0.0
	match einstellung:
		"dose": nein = sanft(_seit("dose"), 0.9, 1.2)
		"pilze": nein = sanft(_seit("pilze"), 1.4, 1.8)
		"seite": nein = sanft(_seit("seite"), 1.6, 1.9)
	maria.kopfgroesse = 1.0 + wirkt.pilze * (0.20 + 0.26 * sin(t * 2.4)) if einstellung in ["trip", "kippt", "feier"] else 1.0
	maria.versatz = Vector3(0, 0.008 * a * absf(sin(w)), 0)
	maria.ruecken = Vector3(1.0 + 1.5 * a * sin(w * 2.0), hin * 0.08, 2.6 * a * sin(w))
	maria.brust = Vector3(1.5 + 0.8 * sin(t * 1.4), hin * 0.14, 3.2 * a * sin(w + 0.3))
	maria.hals = Vector3(2.0 * a * sin(w * 2.0), hin * 0.22, 0)
	maria.nicken = Vector3(1.0 + 5.0 * a * sin(w * 2.0 + 0.4), hin * 0.36, 7.0 * a * sin(w + 0.5))
	maria.nicken.y += 13.0 * nein * sin(t * 7.5)
	maria.nicken.z *= 1.0 - 0.7 * nein
	maria.blick = Vector2(-1.0 + 2.0 * sin(t * 1.1), clampf(hin * 0.42, -24.0, 24.0))
	var singt := _tanz * _stimme(t, 0.8)
	var lacht := 0.0
	if einstellung in ["nase", "kippt", "trip", "dose"]:
		lacht = 0.55 + 0.35 * sin(t * 17.0)
		maria.brust.x += 2.0 * sin(t * 17.0)
		singt = 0.0
	maria.miene("mund_auf", maxf(singt * 0.75, lacht * 0.8))
	maria.miene("laecheln", clampf(0.45 + 0.3 * a + lacht * 0.4 - singt * 0.2, 0.0, 1.0))
	maria.miene("spitz", singt * 0.35 * (0.5 + 0.5 * sin(t * 5.0)))
	maria.miene("brauen", 0.25 + 0.5 * a * (0.5 + 0.5 * sin(w)))
	maria.lider = 1.0 if fposmod(t, 2.7) < 0.11 else 0.10 + 0.30 * lacht
	MariaAuto.halte_lenkrad(maria, "links", 58.0, einschlag)
	if einstellung in ["wippen", "feier", "seite"] and _tanz > 0.5:
		# Eine Hand gibt im Takt den Kopf der Menge dazu
		var h := absf(sin(w))
		_umfasse_offen(maria, "rechts", Vector3(0.13, 1.03 + 0.05 * h, 0.04), Vector3(-0.22, 0.94, 0.20), Vector3(0.1, 0.25, -0.95))
	else:
		MariaAuto.halte_lenkrad(maria, "rechts", -52.0, einschlag)
	maria.richte_aus()


func _umfasse_offen(wer: Sitzfigur, seite: String, handgelenk: Vector3, finger: Vector3, handruecken: Vector3) -> void:
	wer.hand(seite, "offen", handgelenk, finger, handruecken)


func _fuehre_fistus(t: float) -> void:
	var w := _schlag * PI + 0.35
	var a := _tanz
	var f := fistus
	f.versatz = Vector3(0, 0.006 * a * absf(sin(w)), 0)
	f.becken = Vector3.ZERO
	f.ruecken = Vector3(1.0 + 2.0 * a * sin(w * 2.0), 0, 2.4 * a * sin(w))
	f.brust = Vector3(2.0 + 1.0 * sin(t * 1.7), 0, 3.0 * a * sin(w + 0.3))
	f.hals = Vector3(1.0 + 2.5 * a * sin(w * 2.0), 0, 0)
	f.nicken = Vector3(6.0 * a * sin(w * 2.0 + 0.4), 0, 6.0 * a * sin(w + 0.5))
	f.blick = Vector2.ZERO
	f.lider = 1.0 if fposmod(t + 0.9, 3.1) < 0.12 else 0.22 + 0.35 * rausch
	f.lid_schief = 0.16 * rausch
	f.pupille = 0.0
	f.miene("mund_auf", 0.0)
	f.miene("laecheln", 0.35)
	f.miene("spitz", 0.0)
	f.miene("brauen", 0.1)
	f.kopfgroesse = 1.0 + wirkt.pilze * 0.30 * sin(t * 2.4 + PI) if einstellung == "feier" else 1.0
	(f.am_kopf.get_node("Pulver") as Node3D).visible = t >= _ab.nase + 1.05
	_haufen.visible = true
	for l: Node3D in _linien:
		l.visible = t >= _ab.seite
		l.scale = Vector3.ONE
	_haufen.visible = t >= _ab.seite
	# Ruhelage der Hände auf den Oberschenkeln
	_lege_ab("rechts")
	_lege_ab("links")
	call("_f_" + einstellung, _seit(einstellung))
	f.richte_aus()


func _lege_ab(seite: String) -> void:
	var v := 1.0 if seite == "links" else -1.0
	fistus.hand(seite, "offen", Vector3(-0.37 + v * 0.125, 0.725 + 0.006 * _tanz * sin(_schlag * TAU), 0.015), Vector3(-v * 0.25, -0.12, 1.0), Vector3(v * 0.15, 1.0, 0.1))


func _drehe_kopf(grad: float, runter := 0.0) -> void:
	fistus.brust.y += grad * 0.18
	fistus.hals.y += grad * 0.27
	fistus.nicken.y += grad * 0.55
	fistus.hals.x += runter * 0.35
	fistus.nicken.x += runter * 0.65


func _im_kopf(ort: Vector3) -> Vector3:
	return fistus.am_kopf.transform * ort


## Flasche: opening zeigt nach achse, die Hand fasst sie am Bauch
func _halte_flasche(seite: String, ort: Vector3, achse: Vector3, finger: Vector3, voll := 0.8, ellbogen := Vector3.ZERO) -> void:
	_flasche.visible = true
	var y := achse.normalized()
	var x := y.cross(Vector3.BACK if absf(y.z) < 0.9 else Vector3.UP).normalized()
	_flasche.transform = Transform3D(Basis(x, y, x.cross(y)), ort)
	_inhalt.scale = Vector3(1, maxf(voll, 0.05), 1)
	_umfasse(fistus, seite, "griff", ort, y, finger, ellbogen)


## Joint zwischen Daumen und Zeigefinger: mundstueck und Richtung der Glut
func _halte_joint(seite: String, mundstueck: Vector3, achse: Vector3, finger: Vector3, handruecken: Vector3, zug := 0.0) -> void:
	_joint.visible = true
	_joint.transform = liegt(mundstueck, achse)
	fistus.greife(seite, "spitz", mundstueck + achse.normalized() * 0.034, finger, handruecken)
	_glutlicht.position = mundstueck + achse.normalized() * 0.12
	_glutlicht.light_energy = 0.25 + 1.1 * zug


func _f_strasse(_t: float) -> void:
	pass


func _f_scheibe(t: float) -> void:
	_drehe_kopf(30.0 * sanft(t, 0.8, 1.3))
	fistus.miene("laecheln", 0.35 + 0.5 * sanft(t, 1.0, 1.4))


func _f_radio(t: float) -> void:
	var an := Werte.zahl("szenen", "maria.radio_an")
	var hin := sanft(t, 0.15, an - 0.65) * (1.0 - sanft(t, an + 0.45, an + 1.1))
	fistus.versatz.z = 0.05 * hin
	fistus.ruecken += Vector3(10.0, -8.0, 0) * hin
	fistus.brust += Vector3(6.0, -10.0, 0) * hin
	var dreh := 0.9 * sanft(t, an - 0.55, an + 0.35)
	var ziel := KNOPF + Vector3(0, 0, -0.012)
	var ort: Vector3 = Vector3(-0.25, 0.74, 0.06).lerp(ziel, hin)
	var finger := Vector3(0.18, 0.10, 1.0).rotated(Vector3.BACK, 0.0)
	fistus.greife("links", "spitz", ort, finger, Vector3(0.35, 0.95, -0.05).rotated(Vector3.BACK, 0.45 - dreh))


func _f_wippen(t: float) -> void:
	# Greift nach unten und kommt mit der Flasche wieder hoch
	var tief := sanft(t, 0.15, 0.7) * (1.0 - sanft(t, 0.95, 1.6))
	fistus.ruecken += Vector3(16, 0, 3) * tief
	fistus.brust += Vector3(12, 0, 0) * tief
	fistus.nicken.x += 12.0 * tief
	fistus.miene("laecheln", 0.4 + 0.5 * sanft(t, 1.0, 1.5))
	fistus.miene("mund_auf", 0.5 * _stimme(t) * sanft(t, 1.5, 1.8))
	_drehe_kopf(26.0 * sanft(t, 1.5, 2.0), 0.0)
	var ort: Vector3 = weg(t, [[0.0, Vector3(-0.52, 0.76, 0.06)], [0.75, Vector3(-0.50, 0.62, 0.30)], [1.0, Vector3(-0.50, 0.62, 0.30)], [1.7, Vector3(-0.47, 1.02, 0.12)]])
	ort.y += 0.02 * _tanz * absf(sin(_schlag * PI)) * sanft(t, 1.5, 1.8)
	if t > 0.85:
		_halte_flasche("rechts", ort, Vector3(0.08, 1.0, -0.12), Vector3(0.75, 0.05, 0.65), 0.9)
	else:
		fistus.hand("rechts", "offen", ort + Vector3(0, 0.05, -0.12), Vector3(0.1, -0.5, 1.0), Vector3(-0.2, 1.0, 0.5))


func _f_flasche(t: float) -> void:
	# Erst schaut er sie an, dann setzt er an und kippt
	var an := sanft(t, 0.35, 1.0) * (1.0 - sanft(t, 2.15, 2.6))
	fistus.nicken.x -= 16.0 * an
	fistus.hals.x -= 6.0 * an
	fistus.richte_aus()
	var mund := _im_kopf(MUND + Vector3(0, 0.008, 0.004))
	var achse: Vector3 = Vector3(0.15, 0.95, -0.30).lerp(Vector3(0.05, -0.12 - 0.12 * sin(t * 5.0) * an, -1.0), an).normalized()
	var ort := Vector3(-0.44, 1.02, 0.16).lerp(mund - achse * 0.141, an)
	_halte_flasche("rechts", ort, achse, Vector3(0.85, 0.35, 0.35).lerp(Vector3(0.75, 0.65, 0.1), an), 0.85 - 0.5 * sanft(t, 0.9, 2.2), Vector3(-1.0, -0.7, 0.1))


func _f_joint(t: float) -> void:
	# Feuerzeug von links, ein Zug, dann schaut er zu Maria
	var im_mund := 1.0 - sanft(t, 1.35, 1.8)
	fistus.richte_aus()
	var mund := _im_kopf(MUND + Vector3(-0.004, 0.002, 0.002))
	var zug := sanft(t, 0.7, 1.0) * (1.0 - sanft(t, 1.3, 1.6))
	var hand_ort := Vector3(-0.50, 1.045, 0.20)
	_halte_joint("rechts", hand_ort.lerp(mund, im_mund), Vector3(0.25, 0.55, 0.8).lerp(Vector3(0.06, -0.10, 1.0), im_mund), Vector3(0.72, 0.62, 0.30), Vector3(-0.55, 0.45, 0.75), zug)
	var feuer := sanft(t, 0.0, 0.45) * (1.0 - sanft(t, 1.1, 1.6))
	var glut := _joint.transform * Vector3(0, 0, 0.118)
	_feuerzeug.visible = feuer > 0.02
	var fe := Vector3(-0.22, 0.78, 0.10).lerp(glut + Vector3(0.0, -0.085, 0.006), feuer)
	_feuerzeug.transform = Transform3D(Basis(Vector3.UP, 0.6), fe)
	_umfasse(fistus, "links", "griff", fe + Vector3(0, -0.012, 0), Vector3(-0.1, 1, 0), Vector3(-0.55, 0.0, 0.85))
	_flamme.visible = t > 0.42 and t < 1.15
	_flamme.scale = Vector3(1.0 + 0.15 * sin(t * 31.0), 1.0 + 0.2 * sin(t * 43.0), 1.0)
	if _flamme.visible:
		_flammenlicht.position = fe + Vector3(0, 0.09, -0.02)
		_flammenlicht.light_energy = 0.38 + 0.05 * sin(t * 15.0)


func _f_seite(t: float) -> void:
	# Bläst den Rauch zur Scheibe, dann will er trinken und kippt sich den Schnaps am Joint vorbei über das Hemd
	var blaest := sanft(t, 0.25, 0.55) * (1.0 - sanft(t, 1.25, 1.5))
	var trinkt := sanft(t, 1.45, 1.9)
	fistus.nicken.x -= 14.0 * sanft(t, 0.1, 0.5)
	fistus.miene("spitz", 0.95 * blaest)
	fistus.miene("mund_auf", maxf(0.25 * blaest, 0.55 * trinkt))
	fistus.lider = 0.62
	fistus.richte_aus()
	_halte_joint("rechts", Vector3(-0.485, 1.03, 0.13), Vector3(0.3, 0.6, 0.72), Vector3(0.72, 0.62, 0.30), Vector3(-0.55, 0.45, 0.75), 0.0)
	var mund := _im_kopf(MUND + Vector3(0.035, 0.012, 0.050))
	var achse: Vector3 = Vector3(0.05, 1.0, -0.05).lerp(Vector3(-0.35, -0.42, -0.62), trinkt).normalized()
	_halte_flasche("links", Vector3(-0.33, 0.80, 0.02).lerp(mund - achse * 0.150, trinkt), achse, Vector3(-0.7, 0.35, 0.55), 0.55 - 0.3 * trinkt, Vector3(0.8, -0.6, 0.1))
	if t > 1.8:
		_giesse(mund, achse * 0.35, t - 1.8, Color(0.92, 0.58, 0.20))


## Ein Strahl aus Tropfen, der seit alt Sekunden läuft
func _giesse(ort: Vector3, tempo: Vector3, alt: float, farbe: Color) -> void:
	for i in 22:
		var a := fposmod(alt * 1.9 + i / 22.0, 1.0) * 0.42
		if a > alt:
			continue
		var streu := Vector3(sin(i * 5.1), sin(i * 3.3), sin(i * 7.7)) * 0.10 * a
		_tropfe(ort + (tempo + streu) * a + Vector3.DOWN * 4.0 * a * a, 0.011 - 0.008 * a, farbe)


func _tropfe(ort: Vector3, gross: float, farbe: Color) -> void:
	if _nass >= TROPFEN:
		return
	_tropfen.set_instance_transform(_nass, Transform3D(Basis.from_scale(Vector3(1, 1.5, 1) * maxf(gross, 0.00001)), ort))
	_tropfen.set_instance_color(_nass, farbe)
	_nass += 1


## Eine Sache an ihrer Öffnung entlang y ausgerichtet
static func _steht(ort: Vector3, achse: Vector3) -> Transform3D:
	var y := achse.normalized()
	var x := y.cross(Vector3.BACK if absf(y.z) < 0.9 else Vector3.UP).normalized()
	return Transform3D(Basis(x, y, x.cross(y)), ort)


func _f_dose(t: float) -> void:
	# Zisch, Schaum bis an die Decke, auf einen Zug leer, zerdrückt und nach hinten geworfen
	var trinkt := sanft(t, 0.85, 1.15) * (1.0 - sanft(t, 1.95, 2.15))
	fistus.nicken.x -= 20.0 * trinkt
	fistus.miene("laecheln", 0.7)
	fistus.miene("mund_auf", 0.75 * sanft(t, 2.1, 2.3) + 0.35 * sanft(t, 0.45, 0.6) * (1.0 - trinkt))
	fistus.miene("brauen", 0.8)
	fistus.lider = 0.15 + 0.7 * trinkt
	fistus.richte_aus()
	var mund := _im_kopf(MUND + Vector3(0, 0.004, 0.006))
	var achse: Vector3 = Vector3(0.10, 1.0, 0.0).lerp(Vector3(0.05, -0.25, -1.0), trinkt).normalized()
	var ort := Vector3(-0.42, 1.03, 0.16).lerp(mund - achse * 0.062, trinkt)
	var wirft := sanft(t, 2.45, 2.62)
	ort = ort.lerp(Vector3(-0.60, 1.26, -0.02), wirft)
	_dose.visible = t < 2.60
	var platt := sanft(t, 2.18, 2.36)
	_dose.transform = _steht(ort, achse)
	_dose.scale = Vector3(1.0 + 0.25 * platt, 1.0 - 0.55 * platt, 1.0 - 0.35 * platt)
	_schaum.visible = t > 0.42 and t < 1.0
	_schaum.scale = Vector3.ONE * (0.3 + 1.1 * sanft(t, 0.42, 0.75))
	_umfasse(fistus, "rechts", "griff", ort, achse, Vector3(0.8, 0.25, 0.5), Vector3(-1.0, -0.6, 0.1))
	if t < 0.75:
		var weg_ := sanft(t, 0.45, 0.75)
		fistus.greife("links", "spitz", ort + Vector3(0.0, 0.066 + 0.05 * weg_, 0.0) + Vector3(0.12, -0.04, 0.0) * weg_, Vector3(-0.85, -0.25, 0.30), Vector3(0.1, 0.9, 0.4))
	if t > 0.42 and t < 1.15:
		for i in 26:
			var a := t - 0.42 - 0.012 * i
			if a > 0.0:
				var v := Vector3(0.55 * sin(i * 2.4), 1.7 + 0.5 * sin(i * 1.7), 0.45 * cos(i * 3.1))
				_tropfe(ort + Vector3(0, 0.07, 0) + v * a + Vector3.DOWN * 4.5 * a * a, 0.010 + 0.004 * sin(i), Color("#fff2cc"))
	elif trinkt > 0.5:
		_giesse(mund + Vector3(0.02, -0.02, 0.01), Vector3(0.05, 0.1, 0.12), t - 1.1, Color("#f0c860"))


func _f_pillen(t: float) -> void:
	# Dose schütteln, bunte Handvoll, alles auf einmal
	var schuettelt := sanft(t, 0.2, 0.4) * (1.0 - sanft(t, 1.0, 1.25))
	var isst := sanft(t, 1.65, 2.10) * (1.0 - sanft(t, 2.35, 2.75))
	fistus.nicken.x -= 14.0 * isst
	fistus.richte_aus()
	var mund := _im_kopf(MUND + Vector3(0, 0.0, 0.02))
	var kippt := sanft(t, 0.75, 1.1) * (1.0 - sanft(t, 1.35, 1.7))
	_bonbondose.visible = true
	var do := Vector3(-0.27, 1.04 + 0.016 * schuettelt * sin(t * 24.0), 0.17).lerp(Vector3(-0.330, 1.085, 0.175), kippt)
	do = do.lerp(Vector3(-0.20, 0.90, 0.16), sanft(t, 1.5, 2.0))
	var da: Vector3 = Vector3(0.0, 1.0, -0.35).lerp(Vector3(-0.92, -0.15, -0.2), kippt).normalized()
	_bonbondose.transform = _steht(do, da)
	fistus.greife("links", "griff", do + Vector3(0.022, -0.016, 0.0), Vector3(-0.35, 0.35, 0.90), Vector3(0.75, -0.62, 0.1))
	# Hohle Hand, der Handrücken nach unten
	var teller := Vector3(-0.405, 0.985, 0.155).lerp(mund + Vector3(0, -0.012, 0.02), isst)
	fistus.greife("rechts", "offen", teller, Vector3(0.78, 0.10, 0.55).lerp(Vector3(0.75, 0.55, -0.25), isst), Vector3(0.0, -1.0, 0.15).lerp(Vector3(-0.25, 0.1, 1.0), isst))
	_pillen.visible = t > 1.02 and t < 2.12
	_pillen.transform = Transform3D(Basis(Vector3.UP, 0.4 + t), teller + Vector3(0, 0.012, 0))
	_pillen.scale = Vector3.ONE * 1.5
	if t > 0.80 and t < 1.35:
		for i in 14:
			var a := t - 0.80 - 0.028 * i
			if a > 0.0 and a < 0.15:
				_tropfe(do + da * 0.03 + (teller - do - da * 0.03) * (a / 0.15) + Vector3(0.012 * sin(i * 3.0), 0, 0.012 * cos(i * 2.0)), 0.010, [Color("#ff5a8a"), Color("#4ad0e0"), Color("#ffd84a"), Color("#8ae05a"), Color("#b070ff")][i % 5])


func _f_pilze(t: float) -> void:
	# Aus der zerknitterten Tüte direkt in den Mund, zweimal. Es schmeckt ihm nicht.
	_weggeputzt()
	var runde := 0 if t < 1.75 else 1
	var s := t - 1.65 * runde
	var greift := sanft(s, 0.10, 0.40) * (1.0 - sanft(s, 0.55, 0.95))
	var im_mund := sanft(s, 0.55, 1.05) * (1.0 - sanft(s, 1.20, 1.50))
	var kaut := sanft(t, 1.25, 1.4)
	fistus.nicken.x += 10.0 * greift - 6.0 * im_mund
	fistus.miene("laecheln", 0.15)
	fistus.miene("mund_auf", 0.70 * sanft(s, 0.75, 1.0) * (1.0 - sanft(s, 1.12, 1.25)) + 0.30 * kaut * absf(sin(t * 8.0)) * (1.0 - im_mund))
	fistus.miene("spitz", 0.5 * kaut * absf(sin(t * 4.0)))
	fistus.miene("brauen", 0.9)
	fistus.lider = 0.45 + 0.4 * kaut * absf(sin(t * 2.0))
	fistus.richte_aus()
	var mund := _im_kopf(MUND + Vector3(0, 0.0, 0.022))
	_tuete.visible = true
	var tu := Vector3(-0.245, 1.015 + 0.010 * greift, 0.17)
	_tuete.transform = _steht(tu, Vector3(-0.25, 1.0, -0.10))
	fistus.greife("links", "griff", tu + Vector3(0.035, -0.02, 0.0), Vector3(-0.55, 0.05, 0.85), Vector3(0.85, 0.10, 0.50))
	var oeffnung := tu + Vector3(-0.022, 0.095, -0.01)
	var hand: Vector3 = Vector3(-0.44, 1.02, 0.15).lerp(oeffnung, greift).lerp(mund, im_mund)
	_pilz.visible = s > 0.42 and s < 1.14
	_pilz.transform = _steht(hand + Vector3(0.022, 0.026, 0.014), Vector3(0.45, 0.80, 0.25).lerp(Vector3(0.45, 0.25, -0.6), im_mund))
	_pilz.scale = Vector3.ONE * 1.7
	fistus.greife("rechts", "spitz", hand, Vector3(0.80, 0.25, 0.45).lerp(Vector3(0.55, 0.70, -0.20), im_mund), Vector3(-0.30, 0.85, 0.35).lerp(Vector3(-0.60, 0.40, 0.70), im_mund), Vector3(-1.0, -0.7, 0.1))


func _f_trip(t: float) -> void:
	# Er langt nach dem Duftbaum, der ihn ansingt
	_weggeputzt()
	fistus.richte_aus()
	var hin := sanft(t, 0.4, 1.0) * (1.0 - sanft(t, 1.5, 2.0))
	if hin > 0.02:
		fistus.hand("rechts", "offen", Vector3(-0.44, 0.92, 0.12).lerp(Vector3(-0.235, 1.12, 0.21), hin), Vector3(0.55, 0.45, 0.80), Vector3(-0.55, 0.75, -0.10))


## Zwischen den Beinen geparkt
func _flasche_ruht() -> void:
	_halte_flasche("links", Vector3(-0.33, 0.775, 0.02), Vector3(0.05, 1.0, -0.05), Vector3(-0.6, 0.0, 0.8), 0.35)


## b von 0 bis 1: mit der Nase über das Armaturenbrett
func _beuge(b: float) -> void:
	fistus.versatz.z += 0.17 * b
	fistus.versatz.y += 0.03 * b
	fistus.becken.x += 14.0 * b
	fistus.ruecken.x += 17.0 * b
	fistus.brust.x += 13.0 * b
	fistus.hals.x += 2.0 * b
	fistus.nicken.x += 14.0 * b


func _f_linien(t: float) -> void:
	# Karte schiebt die Linien zurecht, dann der gerollte Schein und tief drüber
	var b := 0.45 * sanft(t, 0.0, 0.5) + 0.55 * sanft(t, 1.15, 1.6)
	_beuge(b)
	fistus.richte_aus()
	var schiebt := 1.0 - sanft(t, 0.95, 1.25)
	if t < 1.2:
		_karte.visible = true
		var k := LINIEN + Vector3(0.035 + 0.045 * sin(t * 7.5), 0.034, 0.028 * (1.0 + sin(t * 3.0)))
		k = Vector3(-0.46, 1.06, 0.22).lerp(k, schiebt)
		_karte.transform = Transform3D(Basis(Vector3.UP, PI / 2.0 + 0.25) * Basis(Vector3.RIGHT, -0.22), k)
		fistus.greife("rechts", "spitz", k + Vector3(-0.016, 0.018, -0.030), Vector3(0.30, -0.38, 0.85), Vector3(-0.15, 0.88, 0.40))
	else:
		_ziehe(0, sanft(t, 1.55, 2.55), sanft(t, 1.15, 1.6), 0.105)
	fistus.hand("links", "offen", Vector3(-0.185, 1.005, 0.36), Vector3(0.10, -0.10, 1.0), Vector3(0.15, 1.0, 0.0))


## Schein von der Nase zur Linie, sie verschwindet von seiner rechten zur linken Seite. Der Kopf folgt ihr.
func _ziehe(nummer: int, f: float, b := 1.0, ueber := 0.060) -> void:
	var ziel := LINIEN + Vector3(-0.05 + 0.10 * f, 0.005, nummer * 0.028)
	var nase := _im_kopf(NASE + NASENLOCH)
	fistus.versatz += (ziel + Vector3(0, ueber, -0.5 * ueber) - nase) * b
	fistus.richte_aus()
	nase = _im_kopf(NASE + NASENLOCH)
	var achse := ziel - nase
	_schein.visible = true
	_schein.transform = liegt(nase, achse, Vector3.BACK)
	_schein.scale.z = clampf(achse.length() / 0.075, 0.6, 1.7)
	# Mit seinen Augen gesehen fasst er weit oben an, damit der Schein unter der Hand herausschaut
	var ich := ueber > 0.08
	fistus.greife("rechts", "spitz", nase + achse * (0.22 if ich else 0.62), Vector3(0.80, 0.15, 0.55) if ich else Vector3(0.97, -0.08, -0.12), Vector3(-0.30, 0.90, 0.20) if ich else Vector3(0.08, 0.98, 0.10), Vector3(-1.0, -0.2, -0.3))
	_linien[nummer].position = LINIEN + Vector3(-0.05 + 0.101 * f, 0, nummer * 0.028)
	_linien[nummer].scale.x = maxf(1.0 - f, 0.001)
	_linien[nummer].visible = f < 0.98


func _f_nase(t: float) -> void:
	# Noch eine: die Nase wandert über die zweite Linie, dann reißt er den Kopf hoch
	_linien[0].visible = false
	var hoch := sanft(t, 0.85, 1.08)
	_beuge(1.0 - hoch)
	fistus.nicken.x -= 12.0 * hoch * (1.0 - 0.6 * sanft(t, 1.2, 1.6))
	fistus.nicken.z += 3.0 * sin(t * 38.0) * hoch * (1.0 - sanft(t, 1.1, 1.7))
	if t > 1.0:
		fistus.lider = -0.35
		fistus.lid_schief = 0.0
		fistus.pupille = 1.0
		fistus.miene("mund_auf", 0.75)
		fistus.miene("brauen", 1.0)
		fistus.miene("laecheln", 0.6 * sanft(t, 1.4, 1.8))
	fistus.richte_aus()
	if t < 0.92:
		_ziehe(1, sanft(t, 0.0, 0.8), 1.0 - hoch, 0.078)
	else:
		_linien[1].visible = false
		fistus.hand("rechts", "offen", Vector3(-0.60, 0.93, 0.20).lerp(Vector3(-0.60, 1.06, 0.12), hoch), Vector3(0.0, 0.9, 0.5), Vector3(0.2, 0.3, -0.95))
	if hoch < 0.5:
		fistus.hand("links", "offen", Vector3(-0.25, 0.74, 0.06), Vector3(0.10, -0.10, 1.0), Vector3(0.15, 1.0, 0.0))


func _weggeputzt() -> void:
	for i in 2:
		_linien[i].visible = false


func _f_feier(t: float) -> void:
	_weggeputzt()
	var w := _schlag * PI
	fistus.nicken.z += 9.0 * sin(w)
	fistus.ruecken.z += 5.0 * sin(w)
	fistus.nicken.x += 6.0 * sin(w * 2.0)
	fistus.miene("mund_auf", 0.4 + 0.5 * _stimme(t))
	fistus.miene("laecheln", 0.8)
	fistus.miene("brauen", 0.8)
	fistus.lider = 0.02 + 0.3 * absf(sin(t * 1.3))
	fistus.pupille = 0.9
	fistus.richte_aus()
	_halte_flasche("rechts", Vector3(-0.63 + 0.02 * sin(w), 1.10 + 0.035 * absf(sin(w)), 0.10), Vector3(0.12 + 0.2 * sin(w), 1.0, -0.05), Vector3(0.8, 0.0, 0.6), 0.25)
	# Zwei Flaschen, der Joint klemmt im Mundwinkel
	var auf := Vector3(-0.17 - 0.02 * sin(w), 1.05 + 0.035 * absf(sin(w + 0.7)), 0.12)
	_zweite.visible = true
	_zweite.transform = _steht(auf, Vector3(-0.10 + 0.25 * sin(w + 0.6), 1.0, 0.0))
	_umfasse(fistus, "links", "griff", auf, _zweite.basis.y, Vector3(-0.8, 0.0, 0.6))
	_joint.visible = true
	_joint.transform = liegt(_im_kopf(MUND + Vector3(-0.026, 0.004, 0.0)), fistus.am_kopf.basis * Vector3(-0.45, -0.12, 1.0))
	_glutlicht.position = _joint.transform * Vector3(0, 0, 0.12)
	_glutlicht.light_energy = 0.25
	_giesse(_zweite.transform * Vector3(0, 0.15, 0), Vector3(0.25 * sin(w), 0.9, 0.1), 1.0, Color("#d8c890"))


func _f_kippt(t: float) -> void:
	_weggeputzt()
	fistus.ruecken.z -= 6.0 * sanft(t, 0.6, 2.0)
	fistus.richte_aus()
	_halte_flasche("rechts", Vector3(-0.44, lerpf(0.98, 0.80, sanft(t, 0.5, 1.6)), 0.14), Vector3(0.3 + 0.5 * sanft(t, 0.5, 1.6), 1.0, 0.15), Vector3(0.8, 0.0, 0.6), 0.12)
	lider = 0.55 * sanft(t, 0.35, 0.65) * (1.0 - sanft(t, 0.85, 1.1)) + sanft(t, 1.35, 2.0)


# --- Kamera ---------------------------------------------------------------

func _blicke(von: Vector3, nach: Vector3, winkel: float, kippe := 0.0, oben := Vector3.UP) -> void:
	kamera.look_at_from_position(von, nach, oben)
	kamera.rotate_object_local(Vector3.BACK, deg_to_rad(kippe))
	kamera.fov = winkel


func _stelle_kamera(t: float) -> void:
	var s := _seit(einstellung)
	# Fahrtwind im Bild: ein ganz kleines Zittern
	var z := Vector3(sin(t * 13.1), sin(t * 17.3 + 1.0), 0) * 0.0016
	match einstellung:
		"strasse":
			var f := sanft(s, 0.0, 3.2)
			_blicke(Vector3(3.6, 1.25, 5.8).lerp(Vector3(2.9, 1.5, 3.4), f) + z * 6.0, Vector3(0.0, 0.85, 0.2), 48.0)
		"scheibe":
			_blicke(Vector3(0.06 - 0.05 * s, 1.36, 2.05 - 0.06 * s) + z * 2.0, Vector3(0, 1.13, -0.2), 38.0)
		"wippen":
			_blicke(Vector3(-0.10 + 0.05 * s, 1.24, 0.86) + z, Vector3(-0.03, 1.13, -0.25), 62.0, 2.0 * sin(_schlag * PI * 0.5))
		"dose":
			_blicke(Vector3(-0.08 - 0.03 * s, 1.22, 0.98) + z, Vector3(-0.14, 1.15, -0.2), 50.0, -3.0)
		"pilze":
			_blicke(Vector3(-0.02 - 0.05 * s, 1.25, 0.90) + z, Vector3(-0.16, 1.15, -0.2), 50.0, 2.5 * sin(s * 1.8))
		"seite":
			_blicke(Vector3(1.22, 1.30, 0.42 - 0.06 * s) + z, Vector3(-0.05, 1.17, -0.16), 48.0)
		"nase":
			var hoch := sanft(s, 0.82, 1.12)
			_blicke(Vector3(0.10 - 0.10 * hoch, 1.06 + 0.06 * hoch, 0.55 + 0.05 * hoch) + z, Vector3(-0.40, 1.03, 0.36).lerp(Vector3(-0.37, 1.24, -0.10), hoch), 50.0)
		"feier":
			_blicke(Vector3(0.10 * sin(s * 1.3), 1.30, 1.55 - 0.10 * s) + z * 2.0, Vector3(0, 1.13, -0.2), 48.0, 4.0 * sin(_schlag * PI * 0.5))
		_:
			_ich(s, z)


## Fistus' Blick je Einstellung: Ziel, Öffnungswinkel, Neigung
func _ich(s: float, z: Vector3) -> void:
	var auge := fistus.augenort() + fistus.am_kopf.basis * Vector3(0, 0.005, 0.012) + z
	var ziel := Vector3(-0.2, 1.10, 1.5)
	var winkel := 66.0
	var kippe := 0.0
	match einstellung:
		"radio":
			var an := Werte.zahl("szenen", "maria.radio_an")
			ziel = weg(s, [[0.0, Vector3(-0.25, 1.05, 1.4)], [0.55, Vector3(-0.03, 0.84, 0.36)], [an + 0.6, Vector3(-0.01, 0.87, 0.36)], [an + 1.2, Vector3(-0.1, 1.0, 1.2)]])
			winkel = 60.0
		"flasche":
			var an := sanft(s, 0.35, 1.0) * (1.0 - sanft(s, 2.15, 2.6))
			ziel = Vector3(-0.42, 1.02, 0.45).lerp(Vector3(-0.36, 1.42, 1.0), an)
			kippe = 3.0 * sin(s * 2.0)
			winkel = 72.0
		"joint":
			ziel = weg(s, [[0.0, Vector3(-0.35, 1.06, 0.3)], [1.2, Vector3(-0.36, 1.08, 0.35)], [1.55, Vector3(-0.30, 1.16, 0.5)], [2.0, Vector3(0.36, 1.21, -0.12)]])
			kippe = 4.0 * sin(s * 1.6)
		"pillen":
			ziel = weg(s, [[0.0, Vector3(-0.34, 1.02, 0.30)], [1.6, Vector3(-0.38, 1.03, 0.28)], [2.1, Vector3(-0.36, 1.42, 1.0)], [2.6, Vector3(-0.30, 1.15, 1.2)], [3.2, Vector3(-0.1, 1.12, 1.2)]])
			kippe = 4.0 * sin(s * 1.9)
		"trip":
			ziel = weg(s, [[0.0, SPIEGEL + Vector3(-0.10, -0.10, 0.2)], [1.3, SPIEGEL + Vector3(-0.05, -0.12, 0.1)], [1.75, KNOPF + Vector3(0, 0.008, 0)], [2.45, KNOPF + Vector3(0, 0.012, 0)], [3.0, Vector3(0.36, 1.24, -0.12)]])
			winkel = weg(s, [[0.0, 58.0], [1.2, 36.0], [1.75, 19.0], [2.45, 19.0], [3.0, 62.0]])
			kippe = 9.0 * sin(s * 1.5)
		"linien":
			ziel = weg(s, [[0.0, LINIEN + Vector3(0.06, 0, 0.10)], [1.2, LINIEN + Vector3(0.03, 0, 0.04)], [1.7, LINIEN + Vector3(0.0, 0, 0.045)], [2.6, LINIEN + Vector3(0.05, 0, 0.045)]])
			winkel = 64.0
			kippe = 5.0 * sin(s * 1.4)
		"kippt":
			ziel = weg(s, [[0.0, Vector3(-0.2, 1.05, 1.3)], [0.5, Vector3(0.36, 1.22, -0.1)], [1.3, Vector3(0.36, 1.24, -0.1)], [2.2, Vector3(0.1, 1.6, 0.4)]])
			kippe = 24.0 * sanft(s, 0.7, 2.1) + 5.0 * sin(s * 3.0)
	if einstellung == "linien":
		# Etwas hinter den Augen, sonst füllt die Hand das Bild
		var b := sanft(s, 1.15, 1.6)
		auge += Vector3(0.05, 0.05, -0.03) * b
	_blicke(auge, ziel, winkel, kippe, Vector3(0, 0.3, 1) if einstellung == "linien" else Vector3.UP)


# --- Rauch ----------------------------------------------------------------

## Jede Wolke hängt nur an der Zeit: vom Joint steigen dünne Fäden, beim Ausatmen kommt ein Schwall aus dem Mund
func _stelle_rauch(t: float) -> void:
	var n := 0
	if _joint.visible:
		var glut := _joint.transform * Vector3(0, 0, 0.118)
		for i in 14:
			var alt := fposmod(t * 0.55 + i / 14.0, 1.0)
			var o := glut + Vector3(0.02 * sin(alt * 9.0 + i) * alt, 0.24 * alt, -0.05 * alt)
			_wolke(n, o, 0.012 + 0.07 * alt, 0.30 * (1.0 - alt) * smoothstep(0.0, 0.1, alt))
			n += 1
	if einstellung == "seite":
		var mund := _im_kopf(MUND + Vector3(0, 0, 0.012))
		var hin := fistus.am_kopf.basis * Vector3(0.05, 0.02, 1.0)
		for i in 40:
			var alt := _seit("seite") - 0.50 - i * 0.032
			if alt > 0.0 and alt < 1.6:
				var f := alt / 1.6
				var o: Vector3 = mund + hin * 0.42 * (1.0 - exp(-3.0 * alt)) + Vector3(0.05 * sin(i * 2.4) * f, 0.10 * f * f + 0.05 * sin(i * 1.7) * f, 0)
				_wolke(n, o, 0.035 + 0.34 * f, 0.50 * (1.0 - f))
				n += 1
	elif einstellung in ["pillen", "linien", "nase", "pilze", "trip", "feier", "kippt"]:
		for i in 8:
			var o := Vector3(-0.5 + 0.14 * i, 1.33 + 0.04 * sin(t * 0.7 + i * 2.0), 0.10 + 0.16 * sin(t * 0.4 + i * 1.3))
			_wolke(n, o, 0.34, 0.05)
			n += 1
	while n < PUSTE:
		_wolke(n, Vector3.ZERO, 0.0, 0.0)
		n += 1


func _wolke(i: int, ort: Vector3, gross: float, dicht: float) -> void:
	if i >= PUSTE:
		return
	_rauch.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3.ONE * maxf(gross, 0.0001)), ort))
	_rauch.set_instance_color(i, Color(0.80, 0.80, 0.88, dicht))
