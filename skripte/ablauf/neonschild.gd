class_name Neonschild
extends Node3D
## „UDOPIA" über der Bühne: Blech mit Leuchtbuchstaben an zwei Stahlseilen und einem Stromkabel (L-ENDE-04).
## Am Ende reißt erst das rechte Seil, das Kabel fängt den Schwung ab und reißt mit Funken, die Ecke schlägt auf,
## das linke Seil gibt nach, und alles kracht auf die Bühne und zerbricht in seine Buchstaben.

signal reisst(was: String, ort: Vector3)

enum Lage { HAENGT, AM_SEIL, AM_BODEN, KAPUTT }

const HOCH := 1.9
const TON := Color("#ff3fae")
const BLECH := Color("#2a2230")
const STAHL := Color("#8a909a")
const DECKE := 7.95
## Hier sitzen die Seile und das Kabel, als Anteil der halben Breite
const SEIL_BEI := 0.84
const KABEL_BEI := 0.3
## So weit kippt es, bis das Kabel stramm ist, in rad
const KABEL_HAELT := 0.36
## Sekunden, in denen die drei Halterungen nachgeben
const KNACKT := 1.2
const RISS_1 := 1.9
const RISS_KABEL := 3.6
const RISS_2 := 5.35
const SCHRITT := 1.0 / 240.0
## Wo die Teile liegen bleiben: x, Höhe über dem Boden, z vor der Ausgangslage, dann Drehung um x, y, z
const LIEGT := [[-3.35, 0.72, 2.0, -0.95, 0.35, 0.1], [-2.75, 0.13, 3.7, -1.52, 0.5, 0.0], [-0.95, 0.15, 3.35, -1.55, -0.3, 0.0],
	[1.0, 0.86, 2.65, -0.42, 0.12, 0.16], [2.75, 0.14, 2.7, -1.53, -0.7, 0.0], [3.75, 0.9, 1.35, -0.3, -0.25, -0.12]]

var lage := Lage.HAENGT
var zeit := 0.0
var breit := 0.0
var teile: Array[Node3D] = []

var _wort := ""
var _ganz: Node3D
var _stoffe: Array[StandardMaterial3D] = []
var _licht: OmniLight3D
var _mitten: Array[float] = []
var _breiten: Array[float] = []
var _seile: Array[Seil] = []
var _start := Transform3D.IDENTITY
var _boden := 0.0
var _winkel := 0.0
var _tempo := 0.0
var _drehpunkt := Vector3.ZERO
var _rest := 0.0
var _seit := 0.0
var _von: Array[Transform3D] = []
var _kanten: Array[MeshInstance3D] = []
var _aufschlag := false
## Liegt endgültig, nichts rechnet mehr
var _ruht := false
var _gekracht := 0


static func neu(wort: String) -> Neonschild:
	var n := Neonschild.new()
	n._wort = wort
	return n


func _ready() -> void:
	var schrift: Font = Bau.weltschrift("titel")
	var gross := Bau.PUNKTE
	for z in _wort:
		_breiten.append(schrift.get_string_size(z, HORIZONTAL_ALIGNMENT_LEFT, -1, gross).x * 1.8 / gross + 0.06)
	var x := 0.0
	for b in _breiten:
		_mitten.append(x + b / 2.0)
		x += b
	breit = x
	for i in _mitten.size():
		_mitten[i] -= x / 2.0
	_ganz = Node3D.new()
	add_child(_ganz)
	Kulisse.haenge_an(_ganz, Kulisse.hole("neonschild_%s_%d" % [_wort, roundi(global_position.y * 10.0)], 31, func(k: Kulisse) -> void:
		for i in _breiten.size():
			_tafel(k, _mitten[i], _breiten[i], i, false)
		for s: float in [-1.0, 1.0]:
			k.rohr(Vector3(s * _halb() * SEIL_BEI, HOCH / 2.0, 0), Vector3(s * _halb() * SEIL_BEI, DECKE - global_position.y, 0), 0.018, STAHL, 5)
		# Das Kabel hängt durch und läuft lose zur Traverse
		var vorher := Vector3(_halb() * KABEL_BEI, HOCH / 2.0, -0.02)
		for i in range(1, 9):
			var s := i / 8.0
			var p := Vector3(_halb() * KABEL_BEI + s * 1.1, lerpf(HOCH / 2.0, DECKE - global_position.y, s) - sin(s * PI) * 0.16, -0.02 + sin(s * PI) * 0.1)
			k.rohr(vorher, p, 0.024, Color("#17131a"), 5)
			vorher = p))
	var stoff := _leuchtstoff()
	var m := MeshInstance3D.new()
	m.mesh = _schrift(_wort)
	m.material_override = stoff
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_ganz.add_child(m)


func _halb() -> float:
	return breit / 2.0


static func _leuchtstoff() -> StandardMaterial3D:
	var s := StandardMaterial3D.new()
	s.albedo_color = TON
	s.emission_enabled = true
	s.emission = TON
	s.emission_energy_multiplier = 1.0
	s.roughness = 0.4
	return s


func _schrift(text: String) -> TextMesh:
	var t := TextMesh.new()
	t.text = text
	t.font = Bau.weltschrift("titel")
	t.font_size = 64
	t.pixel_size = 1.8 / 64.0
	t.depth = 0.1
	t.curve_step = 2.0
	return t


## Ein Stück Blech mit Rahmen, Nieten und Glühbirnen. aus: Die Birnen sind dunkel
func _tafel(k: Kulisse, x: float, b: float, i: int, aus: bool) -> void:
	var h := HOCH / 2.0
	k.quader(Vector3(x, -h, -0.13), Vector3(b, HOCH, 0.07), k.schwanke(BLECH, 0.03))
	for y: float in [-h, h - 0.09]:
		k.quader(Vector3(x, y, -0.07), Vector3(b, 0.09, 0.13), Color("#6a3a5c"), 0.01)
	var ecke := i == 0 or i == _breiten.size() - 1
	if ecke:
		k.quader(Vector3(x + (b / 2.0 - 0.045) * (-1.0 if i == 0 else 1.0), -h, -0.07), Vector3(0.09, HOCH, 0.13), Color("#6a3a5c"), 0.01)
	k.stoff = "hell"
	var zahl := maxi(int(b / 0.26), 1)
	for n in zahl:
		for y: float in [-h + 0.045, h - 0.045]:
			k.kugel(Vector3(x - b / 2.0 + (n + 0.5) * b / zahl, y, 0.01), 0.035, Color("#ffe9b0") if not aus else Color("#5a5048"), 5)
	k.stoff = "matt"
	# Hinten Streben und Kabelsalat
	k.quader(Vector3(x, -0.05, -0.18), Vector3(b, 0.1, 0.05), STAHL.darkened(0.4))


## Die ausgefransten Kanten, an denen es gerissen ist, mit losen Drähten
func _bruchkante(k: Kulisse, b: float, i: int) -> void:
	var h := HOCH / 2.0
	for s: float in [-1.0, 1.0]:
		if i == 0 and s < 0.0 or i == _breiten.size() - 1 and s > 0.0:
			continue
		var kante := s * b / 2.0
		var y := -h
		var n := 0
		while y < h - 0.1:
			var lang := 0.16 + 0.1 * ((i * 7 + n * 5) % 4)
			var weit := 0.05 + 0.05 * ((i * 3 + n * 7) % 3)
			var spitze := Vector3(kante + s * weit, y + lang * 0.6, -0.10 + 0.03 * (n % 3))
			var a := Vector3(kante - s * 0.01, y, -0.1)
			var c := Vector3(kante - s * 0.01, minf(y + lang, h), -0.1)
			k.dreieck(a, spitze, c, Color("#a08c9c"))
			k.dreieck(c, spitze, a, Color("#a08c9c"))
			y += lang
			n += 1
		# Lose Drähte
		k.rohr(Vector3(kante, 0.2, -0.1), Vector3(kante + s * 0.2, 0.02, 0.06), 0.012, Color("#c23a34"), 4)
		k.rohr(Vector3(kante, 0.12, -0.1), Vector3(kante + s * 0.26, -0.14, -0.02), 0.012, Color("#3f6fb0"), 4)


## Tauscht das feste Schild gegen lose Buchstaben, Seile und Kabel.
func zerlege(boden: float) -> void:
	if not teile.is_empty():
		return
	_start = global_transform
	_boden = boden
	_ganz.visible = false
	for i in _wort.length():
		var t := Node3D.new()
		t.position = Vector3(_mitten[i], 0, 0)
		add_child(t)
		Kulisse.haenge_an(t, Kulisse.hole("neonteil_%s_%d" % [_wort, i], 40 + i, func(k: Kulisse) -> void: _tafel(k, 0.0, _breiten[i], i, true)), true)
		for m in Kulisse.haenge_an(t, Kulisse.hole("neonbruch_%s_%d" % [_wort, i], 60 + i, func(k: Kulisse) -> void: _bruchkante(k, _breiten[i], i))):
			m.visible = false
			_kanten.append(m)
		var m := MeshInstance3D.new()
		m.mesh = _schrift(_wort[i])
		_stoffe.append(_leuchtstoff())
		m.material_override = _stoffe[i]
		t.add_child(m)
		teile.append(t)
	_licht = OmniLight3D.new()
	_licht.light_color = TON
	_licht.omni_range = 7.0
	_licht.position = Vector3(0, 0, 0.9)
	add_child(_licht)
	var stahl := StandardMaterial3D.new()
	stahl.albedo_color = STAHL
	stahl.metallic = 0.6
	stahl.roughness = 0.35
	var gummi := StandardMaterial3D.new()
	gummi.albedo_color = Color("#17131a")
	gummi.roughness = 0.6
	for a: Array in [[-SEIL_BEI, 0.0, 0.018, stahl, 1.0], [SEIL_BEI, 0.0, 0.018, stahl, 1.0], [KABEL_BEI, 1.1, 0.026, gummi, 1.32]]:
		var an := to_global(Vector3(_halb() * float(a[0]), HOCH / 2.0, 0))
		var s := Seil.neu(Vector3(an.x + float(a[1]), DECKE, an.z), an, a[2], a[3], 16, a[4])
		s.boden = boden
		add_child(s)
		_seile.append(s)


## Halterung n in der Welt: 0 links, 1 rechts, 2 Kabel
func halterung(n: int) -> Vector3:
	return to_global(Vector3(_halb() * [-SEIL_BEI, SEIL_BEI, KABEL_BEI][n], HOCH / 2.0, 0))


func _ecke_unten() -> Vector3:
	return to_global(Vector3(_halb(), -HOCH / 2.0, 0))


## Rechnet weiter bis zu dieser Sekunde der Szene
func stelle(bis: float) -> void:
	var delta := bis - zeit
	if _ruht or teile.is_empty() or delta <= 0.0:
		return
	_rest += delta
	while _rest >= SCHRITT:
		_rest -= SCHRITT
		zeit += SCHRITT
		_ein_schritt()
	for n in 3:
		if _seile[n].unten_fest:
			_seile[n].unten = halterung(n)
		_seile[n].rechne(delta)
	_flackere()
	zeit = bis - _rest


func _ein_schritt() -> void:
	match lage:
		Lage.HAENGT:
			if zeit >= RISS_1:
				lage = Lage.AM_SEIL
				_drehpunkt = halterung(0)
				_loese(1, 0.35, 5.0)
			elif zeit > KNACKT:
				# Die erste Litze ist durch, es sackt ein Stück ab und zittert
				var seit := zeit - KNACKT
				_winkel = 0.018 + 0.012 * exp(-seit * 5.0) * sin(seit * 42.0)
				_haenge_um(_start * Vector3(-_halb() * SEIL_BEI, HOCH / 2.0, 0), Vector3(-_halb() * SEIL_BEI, HOCH / 2.0, 0))
		Lage.AM_SEIL:
			_schwinge()
		Lage.AM_BODEN:
			_tempo -= 1.95 * cos(_winkel - 0.25) * SCHRITT
			_winkel += _tempo * SCHRITT
			if _winkel <= 0.0:
				_winkel = 0.0
				_haenge_um(_drehpunkt, Vector3(_halb(), -HOCH / 2.0, 0))
				_zerbrich()
				return
			_haenge_um(_drehpunkt, Vector3(_halb(), -HOCH / 2.0, 0))
		Lage.KAPUTT:
			_seit += SCHRITT
			_wirf_teile(_seit)


## Am linken Seil: Das Kabel fängt es ab, danach pendelt es weiter, bis die Ecke aufschlägt
func _schwinge() -> void:
	var an := Vector3(-_halb() * SEIL_BEI, HOCH / 2.0, 0)
	_tempo += (2.0 * cos(_winkel + 0.29) - 0.3 * _tempo) * SCHRITT
	if _seile[2].riss == 0:
		if _winkel > KABEL_HAELT:
			_tempo -= ((_winkel - KABEL_HAELT) * 150.0 + _tempo * 2.4) * SCHRITT
		if zeit >= RISS_KABEL:
			_loese(2, 0.55, 3.0)
			_tempo += 0.15
	_winkel += _tempo * SCHRITT
	_haenge_um(_drehpunkt, an)
	var e := _ecke_unten()
	if e.y < _boden:
		if not _aufschlag:
			_aufschlag = true
			reisst.emit("ecke", e)
		_winkel -= (_boden - e.y) / (breit * 0.6)
		_tempo = -absf(_tempo) * 0.22
		_haenge_um(_drehpunkt, an)
	if zeit >= RISS_2:
		lage = Lage.AM_BODEN
		_loese(0, 0.5, 6.0)
		_drehpunkt = _ecke_unten()
		_drehpunkt.y = _boden
		_tempo = 0.0


## Dreht das ganze Schild um einen Punkt, der in der Welt stehen bleibt
func _haenge_um(welt: Vector3, hier: Vector3) -> void:
	var b := _start.basis * Basis(Vector3.BACK, -_winkel)
	global_transform = Transform3D(b, welt - b * hier)


func _loese(n: int, wo: float, wucht: float) -> void:
	_seile[n].unten = halterung(n)
	_seile[n].reisse(wo, wucht)
	reisst.emit(["seil", "seil", "kabel"][n], _seile[n].rissort())


func _zerbrich() -> void:
	lage = Lage.KAPUTT
	_seit = 0.0
	reisst.emit("kracht", global_position)
	for k in _kanten:
		k.visible = true
	for s in _seile:
		s.unten_fest = false
	var hier := Vector3(_start.origin.x, _boden + 0.45, _start.origin.z)
	_von = []
	for t in teile:
		_von.append(t.global_transform)
	global_transform = Transform3D(_start.basis, hier)
	for i in teile.size():
		teile[i].global_transform = _von[i]


func _ziel(i: int) -> Transform3D:
	var z: Array = LIEGT[i]
	return Transform3D(Basis(Vector3.UP, z[4]) * Basis(Vector3.RIGHT, z[3]) * Basis(Vector3.BACK, z[5]), Vector3(_start.origin.x + z[0], _boden + z[1], _start.origin.z + z[2]))


## Jedes Teil fliegt im Bogen, je weiter, desto höher, springt noch einmal und bleibt liegen
func _wirf_teile(t: float) -> void:
	for i in teile.size():
		var nach := _ziel(i)
		var von := _von[i]
		var weit := Vector2(nach.origin.x - von.origin.x, nach.origin.z - von.origin.z).length()
		var dauer := 0.42 + weit * 0.17
		var s := minf(t / dauer, 1.0)
		var hoch := sin(s * PI) * (0.25 + weit * 0.5)
		var huepf := clampf((t - dauer) / 0.26, 0.0, 1.0)
		if t >= dauer and _gekracht & (1 << i) == 0:
			_gekracht |= 1 << i
			reisst.emit("teil", nach.origin)
		var ort := von.origin.lerp(nach.origin, s) + Vector3.UP * (hoch + sin(huepf * PI) * 0.07)
		var dreh := von.basis.get_rotation_quaternion().slerp(nach.basis.get_rotation_quaternion(), smoothstep(0.0, 1.0, s))
		teile[i].global_transform = Transform3D(Basis(dreh) * Basis(Vector3.BACK, sin(huepf * TAU) * 0.05), ort)


## Wie hell Buchstabe i gerade ist
func _helligkeit(i: int) -> float:
	var zuckt := 0.15 if int(zeit * 23.0 + i * 3) % 5 == 0 or int(zeit * 13.0 + i * 5) % 7 == 0 else 1.0
	if lage == Lage.HAENGT:
		return zuckt if zeit > 0.35 and (i + int(zeit * 3.0)) % 3 == 0 or zeit > KNACKT else 1.0
	if lage != Lage.KAPUTT and _seile[2].riss == 0:
		return zuckt if i % 2 == 0 or zeit < RISS_1 + 0.5 else 0.08
	# Ohne Strom glimmt nur noch einer nach und gibt auf
	if i == 3 and lage == Lage.KAPUTT and _seit > 0.8 and _seit < 2.4:
		return 0.8 if int(_seit * 17.0) % 4 == 0 or int(_seit * 9.0) % 5 == 0 else 0.04
	return 0.55 * exp(-(zeit - RISS_KABEL) * 9.0) if lage != Lage.KAPUTT else 0.0


func _flackere() -> void:
	var summe := 0.0
	for i in _stoffe.size():
		var h := _helligkeit(i)
		summe += h
		_stoffe[i].emission_energy_multiplier = h
		_stoffe[i].albedo_color = Color("#5a2c48").lerp(TON, h)
	_licht.light_energy = 2.2 * summe / _stoffe.size()


## Wie es am Schluss daliegt, auch wenn die Szene übersprungen wird
func liegt() -> void:
	zerlege(_boden if not teile.is_empty() else BuehnenPlan.BODEN)
	for s in _seile:
		s.visible = false
	for k in _kanten:
		k.visible = true
	lage = Lage.KAPUTT
	_ruht = true
	global_transform = Transform3D(_start.basis, Vector3(_start.origin.x, _boden + 0.45, _start.origin.z))
	for i in teile.size():
		teile[i].global_transform = _ziel(i)
	for s in _stoffe:
		s.emission_energy_multiplier = 0.0
		s.albedo_color = Color("#5a2c48")
	_licht.light_energy = 0.0
	_licht.visible = false


