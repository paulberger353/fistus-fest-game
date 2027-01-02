class_name Klotaufe
extends Node3D
## Niederlage im Club: Zwei Securitys tunken Fistus kopfüber in die Schüssel und spülen, seine Beine zappeln.
## Die Schüssel ist so groß, dass sein Kopf bis zum Kinn darin verschwindet, zu jedem Zeitpunkt.

## Mitte der Schüssel und Höhe des gefliesten Sockels
const SCHUESSEL := Vector3(0, 0, -0.75)
const SOCKEL := 0.16
const RAND := 0.82
## Innenwand: Höhe, Halbmesser. Außen kommt die Keramik dazu
const INNEN := [[0.1, 0.05], [0.12, 0.27], [0.3, 0.31], [0.5, 0.335], [0.74, 0.36], [RAND, 0.355]]
const DICK := 0.045
const WASSER := 0.44
## So hoch hängt er zu welcher Zeit über der tiefsten Stelle
const HOEHE := [[0.0, 0.12], [0.33, 0.17], [0.5, 0.0], [1.33, 0.0], [1.6, 0.16], [1.77, 0.17], [1.93, 0.0]]
const SCHEITEL := 0.29
const PLATSCHT := [0.48, 1.91]
const SPUELT := 2.2
## Danach lassen sie los, er bleibt von allein stecken
const LOS := 3.1
const WEISS := Color("#e6e6de")
const HAARE := Color("#74522f")
const STRAEHNEN := 17
const RINGE := 5
const ECKEN := 26

var fistus: Figur
var leute: Array[Figur] = []

var _uhr := 0.0
var _stehen: Array[Transform3D] = []
var _wasser: MeshInstance3D
var _flaeche := ImmediateMesh.new()
var _haare := ImmediateMesh.new()
var _spritzer: CPUParticles3D
var _schwall: CPUParticles3D
var _pfuetze: MeshInstance3D
var _stoff: StandardMaterial3D
## Wie aufgewühlt das Wasser gerade ist, 0 bis 1
var _wild := 0.0


func _ready() -> void:
	leute[0].spiele("eintunken_links")
	leute[1].spiele("eintunken_rechts")
	for l in leute:
		_stehen.append(l.transform)
	_stoff = StandardMaterial3D.new()
	_stoff.vertex_color_use_as_albedo = true
	_stoff.roughness = 0.25
	_stoff.emission_enabled = true
	_stoff.emission = Color("#2f6f84")
	_stoff.emission_energy_multiplier = 0.35
	_wasser = _netz(_flaeche, _stoff)
	var matt := StandardMaterial3D.new()
	matt.vertex_color_use_as_albedo = true
	matt.roughness = 0.6
	matt.cull_mode = BaseMaterial3D.CULL_DISABLED
	_netz(_haare, matt)
	_spritzer = _tropfen(70, 0.8, 0.2, 58.0, 1.5, 3.6)
	_schwall = _tropfen(90, 0.6, 0.34, 80.0, 0.5, 1.5)
	_schwall.explosiveness = 0.0
	_schwall.one_shot = false
	_schwall.position.y = RAND
	var k := Kulisse.new(5)
	k.lache(Vector3.ZERO, 1.0, Color("#5f94a0"), 15)
	_pfuetze = Kulisse.haenge_an(self, k.netze())[0]
	_pfuetze.position = SCHUESSEL + Vector3(0.1, 0.018, 0.75)
	setze(0.0)


func _netz(m: Mesh, stoff: Material) -> MeshInstance3D:
	var n := MeshInstance3D.new()
	n.mesh = m
	n.material_override = stoff
	n.position = SCHUESSEL
	add_child(n)
	return n


func _tropfen(zahl: int, lebt: float, weit: float, streut: float, von: float, bis: float) -> CPUParticles3D:
	var t := CPUParticles3D.new()
	var form := PrismMesh.new()
	form.size = Vector3(0.03, 0.055, 0.03)
	var m: StandardMaterial3D = _stoff.duplicate()
	m.vertex_color_use_as_albedo = false
	m.albedo_color = Color("#a9dcea")
	form.material = m
	t.mesh = form
	t.position = SCHUESSEL + Vector3.UP * (RAND - 0.1)
	t.emitting = false
	t.one_shot = true
	t.explosiveness = 0.9
	t.amount = zahl
	t.lifetime = lebt
	t.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	t.emission_sphere_radius = weit
	t.direction = Vector3.UP
	t.spread = streut
	t.initial_velocity_min = von
	t.initial_velocity_max = bis
	t.gravity = Vector3(0, -9.0, 0)
	t.scale_amount_min = 0.4
	t.scale_amount_max = 1.4
	add_child(t)
	return t


func _process(delta: float) -> void:
	setze(_uhr + delta)


## Alles auf diesen Zeitpunkt
func setze(zeit: float) -> void:
	for p: float in PLATSCHT:
		if _uhr < p and zeit >= p:
			_spritzer.restart()
			Ton.spiele("platschen")
	if _uhr < SPUELT and zeit >= SPUELT:
		Ton.spiele("klospuelung")
		_spritzer.restart()
		_schwall.emitting = true
	if zeit > SPUELT + 1.3:
		_schwall.emitting = false
	_uhr = zeit
	# Losgelassen kippt er gegen den Spülkasten, der Kopf klemmt fest
	var kippt := smoothstep(LOS, LOS + 0.5, _uhr)
	var lage := Basis(Vector3.RIGHT, PI - kippt * 0.045) * Basis(Vector3.UP, sin(_uhr * 7.0) * 0.06)
	# Gesicht und Haartolle liegen vor der Halsachse, also hängt er etwas weiter hinten
	var hals := SCHUESSEL + Vector3(0, SCHEITEL + 0.24 + hoehe(_uhr), -0.075)
	fistus.transform = Transform3D(lage, hals - lage * Vector3(0, 1.6, 0))
	_stemme()
	# Beim Spülen steigt das Wasser im Kreis bis über den Rand und läuft wieder ab
	var steigt := clampf((_uhr - SPUELT) / 0.6, 0.0, 1.0) * clampf((SPUELT + 2.4 - _uhr) / 0.9, 0.0, 1.0)
	_wild = steigt
	for p: float in PLATSCHT:
		if _uhr >= p:
			_wild = maxf(_wild, exp(-(_uhr - p) * 2.2))
	_wasser.position.y = lerpf(WASSER, RAND - 0.03, steigt)
	_zeichne_wasser(steigt)
	_zeichne_haare(steigt)
	var nass := 0.5 + 0.55 * smoothstep(PLATSCHT[0], PLATSCHT[0] + 0.4, _uhr) + 0.7 * smoothstep(SPUELT + 0.4, SPUELT + 1.6, _uhr)
	_pfuetze.scale = Vector3(nass, 1.0, nass * 0.72)


## Sie stemmen ihn mit ihrem ganzen Gewicht hinein, gehen beim Hochziehen in die Knie und treten danach zurück
func _stemme() -> void:
	var tief := 1.0 - hoehe(_uhr) / 0.17
	var weg := smoothstep(LOS, LOS + 0.7, _uhr)
	for i in leute.size():
		var s := -1.0 if i == 0 else 1.0
		var ruck := sin(_uhr * 11.0 + i * 1.7) * 0.012 * tief * (1.0 - weg)
		var t := _stehen[i]
		t.origin += Vector3(s * (0.1 + 0.26 * weg) + ruck, -0.03 * tief * (1.0 - weg), 0.2 * weg)
		t.basis = t.basis * Basis(Vector3.RIGHT, -0.05 * tief * (1.0 - weg) + 0.06 * (1.0 - tief) * (1.0 - weg))
		leute[i].transform = t
	if weg > 0.0 and leute[1].grundhaltung != "jubeln":
		leute[0].grundhaltung = "arme_verschraenkt"
		leute[1].grundhaltung = "jubeln"
		for l in leute:
			l.loese()


static func hoehe(zeit: float) -> float:
	for i in range(1, HOEHE.size()):
		if zeit < HOEHE[i][0]:
			return lerpf(HOEHE[i - 1][1], HOEHE[i][1], smoothstep(HOEHE[i - 1][0], HOEHE[i][0], zeit))
	return HOEHE[-1][1]


## Halbmesser der Innenwand in dieser Höhe
static func weite(y: float) -> float:
	for i in range(1, INNEN.size()):
		if y < INNEN[i][0]:
			return lerpf(INNEN[i - 1][1], INNEN[i][1], clampf(inverse_lerp(INNEN[i - 1][0], INNEN[i][0], y), 0.0, 1.0))
	return INNEN[-1][1]


## Wellen aus der Mitte, beim Spülen ein Strudel
func _hoch(w: float, r: float) -> float:
	var welle := sin(r * 34.0 - _uhr * 13.0) * 0.012 + sin(w * 3.0 + _uhr * 9.0) * 0.016 * r / 0.3
	return welle * (0.25 + _wild) - 0.05 * _wild * (1.0 - r / 0.35) * (1.0 if _uhr > SPUELT else 0.3)


func _zeichne_wasser(steigt: float) -> void:
	_flaeche.clear_surfaces()
	_flaeche.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
	var aussen := weite(_wasser.position.y) - 0.004
	for i in RINGE:
		for e in ECKEN:
			var p: Array[Vector3] = []
			for q: Vector2i in [Vector2i(i, e), Vector2i(i, e + 1), Vector2i(i + 1, e + 1), Vector2i(i + 1, e)]:
				var r := aussen * q.x / RINGE
				var w := TAU * q.y / ECKEN + steigt * q.x * 0.35
				p.append(Vector3(cos(w) * r, _hoch(w, r), sin(w) * r))
			for d: Array in [[0, 1, 2], [0, 2, 3]]:
				var n := (p[d[2]] - p[d[0]]).cross(p[d[1]] - p[d[0]])
				if n.length_squared() < 1e-12:
					continue
				n = n.normalized()
				# Von oben sichtbar: Vorn ist, wo die Ecken im Uhrzeigersinn liegen
				if n.y < 0.0:
					n = -n
					d = [d[0], d[2], d[1]]
				var schaum := clampf(_wild * 0.7 + n.x * 1.6 + sin(e * 2.4 + i + _uhr * 3.0) * 0.12, 0.0, 1.0)
				_flaeche.surface_set_color(Color("#4f98ae").lerp(Color("#d8f2f6"), schaum).srgb_to_linear())
				_flaeche.surface_set_normal(n)
				for k: int in d:
					_flaeche.surface_add_vertex(p[k])
	_flaeche.surface_end()


## Nasse Strähnen treiben rund um den Kopf auf dem Wasser, im Strudel legen sie sich in die Runde
func _zeichne_haare(steigt: float) -> void:
	_haare.clear_surfaces()
	_haare.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
	var y := _wasser.position.y + 0.008
	for i in STRAEHNEN:
		var w0 := TAU * i / STRAEHNEN + sin(i * 7.3) * 0.12
		var lang := 0.075 + 0.045 * absf(sin(i * 3.1))
		var ton := HAARE.lightened(0.05 + 0.1 * absf(sin(i * 5.7))).srgb_to_linear()
		var zuletzt: Array[Vector3] = []
		for g in 5:
			var t := g / 4.0
			var w := w0 + _uhr * steigt * 1.2 + t * (0.25 * sin(_uhr * 4.0 + i) + 0.9 * steigt)
			var r := minf(0.15 + lang * t, weite(y) - 0.02)
			var breit := 0.02 * (1.0 - t * 0.85)
			var mitte := Vector3(cos(w) * r, y + _hoch(w, r), sin(w) * r)
			var quer := Vector3(-sin(w), 0, cos(w)) * breit
			var jetzt: Array[Vector3] = [mitte - quer, mitte + Vector3.UP * breit * 0.7, mitte + quer]
			if g > 0:
				for s in 2:
					for v: Vector3 in [zuletzt[s], jetzt[s + 1], zuletzt[s + 1], zuletzt[s], jetzt[s], jetzt[s + 1]]:
						_haare.surface_set_color(ton if s == 0 else ton * 0.8)
						_haare.surface_set_normal(Vector3(cos(w) * 0.3, 1, sin(w) * 0.3).normalized())
						_haare.surface_add_vertex(v)
			zuletzt = jetzt
	_haare.surface_end()


## Sockel, Schüssel mit dicker Wand und Innenraum, hochgeklappte Brille, Spülkasten mit Kette, Bürste, Risse und Kalk
static func baue_schuessel(k: Kulisse) -> void:
	var o := SCHUESSEL
	k.stelle(o)
	k.quader(Vector3(0, 0, -0.12), Vector3(1.18, SOCKEL - 0.02, 1.3), Color("#7f979c"), 0.015)
	for i in 5:
		for s: float in [0.53, -0.77]:
			k.quader(Vector3(-0.47 + i * 0.235, 0.012, s), Vector3(0.222, SOCKEL - 0.045, 0.02), k.schwanke(Color("#c4d2d0"), 0.08), 0.006)
	k.quader(Vector3(0, SOCKEL - 0.02, -0.12), Vector3(1.22, 0.022, 1.34), Color("#a9b9b8"), 0.008)
	k.aus(Kulisse.LACK, func() -> void:
		var aussen := [[SOCKEL, 0.36], [SOCKEL + 0.03, 0.37], [SOCKEL + 0.06, 0.335], [SOCKEL + 0.14, 0.325], [0.4, 0.35], [0.52, 0.375], [0.66, 0.4], [0.74, 0.425], [0.76, 0.43], [RAND - 0.015, 0.43], [RAND, 0.42]]
		for i in range(INNEN.size() - 1, -1, -1):
			aussen.append([INNEN[i][0], INNEN[i][1]])
		k.drehteil(Vector3.ZERO, aussen, WEISS, 28)
		# Fuß mit Schrauben, Zulauf nach hinten
		for s: float in [-1.0, 1.0]:
			k.drehteil(Vector3(s * 0.4, SOCKEL, 0.05), [[0.0, 0.03], [0.012, 0.03], [0.022, 0.018], [0.03, 0.0]], Color("#8f9a9c"), 6)
		k.quader(Vector3(0, 0.34, -0.43), Vector3(0.36, 0.26, 0.2), WEISS.darkened(0.06), 0.03)
		# Spülkasten mit schief liegendem Deckel
		k.quader(Vector3(0, 0.74, -0.56), Vector3(0.62, 0.44, 0.22), WEISS, 0.03)
		k.quader(Vector3(0, 0.9, -0.446), Vector3(0.5, 0.012, 0.008), WEISS.darkened(0.2))
		k.stelle(o + Vector3(0.03, 1.185, -0.55), 4.0, 0.0, 2.0)
		k.quader(Vector3.ZERO, Vector3(0.68, 0.05, 0.27), WEISS.lightened(0.15), 0.018)
		# Brille hochgeklappt, mit Sprung
		k.stelle(o + Vector3(0, RAND + 0.03, -0.4), 0.0, -9.0)
		for i in 22:
			var a := TAU * i / 22.0
			var b := TAU * (i + 1) / 22.0
			var p := func(w: float, r: float, z: float) -> Vector3: return Vector3(cos(w) * r, 0.4 + sin(w) * r * 1.05, z)
			var ton := Color("#2f3a46") if i != 5 else Color("#161c24")
			k.viereck(p.call(a, 0.27, 0.03), p.call(a, 0.39, 0.02), p.call(b, 0.39, 0.02), p.call(b, 0.27, 0.03), ton)
			k.viereck(p.call(a, 0.39, 0.02), p.call(a, 0.39, -0.01), p.call(b, 0.39, -0.01), p.call(b, 0.39, 0.02), ton.darkened(0.2))
			k.viereck(p.call(a, 0.27, -0.01), p.call(a, 0.27, 0.03), p.call(b, 0.27, 0.03), p.call(b, 0.27, -0.01), ton.darkened(0.3))
		for s: float in [-0.12, 0.12]:
			k.quader(Vector3(s, -0.03, 0.0), Vector3(0.05, 0.06, 0.06), Color("#8f9a9c"), 0.01))
	k.stelle(o)
	# Kalk und Rostfahnen unter dem Rand, ein Riss
	for i in 11:
		var w := TAU * (i + 0.3 * sin(i * 4.0)) / 11.0
		var r0 := weite(0.68) - 0.004
		var lang := 0.1 + 0.09 * absf(sin(i * 2.7))
		var q := Vector3(-sin(w), 0, cos(w)) * 0.014
		var oben := Vector3(cos(w) * r0, 0.69, sin(w) * r0)
		var unten := Vector3(cos(w) * (weite(0.69 - lang) - 0.004), 0.69 - lang, sin(w) * (weite(0.69 - lang) - 0.004))
		k.viereck(oben - q, oben + q, unten + q * 0.3, unten - q * 0.3, Color("#b08a50") if i % 3 else Color("#8fa07a"))
	var bruch := [Vector3(0.12, 0.79, 0.415), Vector3(0.15, 0.66, 0.404), Vector3(0.11, 0.6, 0.386), Vector3(0.14, 0.52, 0.358), Vector3(0.1, 0.45, 0.352)]
	for i in bruch.size() - 1:
		k.rohr(bruch[i], bruch[i + 1], 0.0035, Color("#5a5a58"), 3)
	# Rohr mit Muffen, Kette mit Griff
	k.rohr(Vector3(0.18, 1.2, -0.62), Vector3(0.18, 2.6, -0.62), 0.028, Color("#a8803a"), 8)
	for y: float in [1.25, 1.8, 2.35]:
		k.drehteil(Vector3(0.18, y, -0.62), [[0.0, 0.03], [0.0, 0.042], [0.06, 0.042], [0.06, 0.03]], Color("#8a6428"), 8)
	for i in 12:
		k.rohr(Vector3(-0.36, 1.5 - i * 0.045, -0.5), Vector3(-0.36 + 0.004 * (i % 2), 1.462 - i * 0.045, -0.5), 0.007 if i % 2 else 0.011, Color("#b4b8b8"), 4)
	k.drehteil(Vector3(-0.36, 0.86, -0.5), [[0.0, 0.012], [0.02, 0.03], [0.07, 0.024], [0.1, 0.008]], Color("#d8c8a0"), 7)
	k.rohr(Vector3(-0.36, 1.5, -0.5), Vector3(-0.1, 1.5, -0.5), 0.012, Color("#8f9a9c"), 5)
	# Bürste im Topf, daneben Zettel und Aufkleber
	k.drehteil(Vector3(-0.78, 0, -0.35), [[0.0, 0.075], [0.03, 0.08], [0.2, 0.065], [0.21, 0.05], [0.04, 0.05]], Color("#c8d0d0"), 10)
	k.rohr(Vector3(-0.78, 0.08, -0.35), Vector3(-0.72, 0.56, -0.33), 0.012, Color("#e0e0d8"), 6)
	k.kugel(Vector3(-0.72, 0.58, -0.33), 0.02, Color("#e0e0d8"), 6)
	k.stelle(o + Vector3(0, 0, -0.448))
	k.feld(Vector2(-0.16, 0.99), Vector2(0.14, 0.09), 0.002, Color("#f0d23a"), 8.0)
	k.feld(Vector2(-0.16, 0.99), Vector2(0.1, 0.018), 0.004, Color("#1c1a22"), 8.0)
	k.feld(Vector2(0.2, 0.86), Vector2(0.09, 0.09), 0.002, Color("#c23a6a"), -12.0)
	k.stelle(Vector3.ZERO)
