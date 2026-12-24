class_name Tripwelt
extends Node3D
## Was Fistus im Trip auf der Bühne sieht: Spirale statt Vorhang, Augen, die ihm folgen, Pilze, die aus dem Boden wachsen,
## kreisende Flaschen und Ringe. Nichts davon hat Kollision, alles bleibt außerhalb des Kampfplatzes.

const MITTE := Vector3(0, 1.0, -15.6)
const BUNT: Array[Color] = [Color("#ff3fae"), Color("#29d8e6"), Color("#ffc23a"), Color("#8a4bff"), Color("#5fe06a"), Color("#ff6a3a")]

var _uhr := 0.0
var _spirale: Node3D
var _gegen: Node3D
var _augen: Array[Node3D] = []
var _pilze: Array[Node3D] = []
var _kreis: Node3D
var _ringe: Array[Node3D] = []


func _ready() -> void:
	name = "Tripwelt"
	_spirale = _teil("spirale", _baue_spirale)
	_spirale.position = Vector3(0, 4.6, -19.3)
	_gegen = _teil("strahlen", _baue_strahlen)
	_gegen.position = Vector3(0, 4.6, -19.5)
	var z := RandomNumberGenerator.new()
	z.seed = 4
	for i in 11:
		var a := _teil("auge_%d" % (i % 3), _baue_auge.bind(i % 3))
		var w := lerpf(-1.15, 1.15, i / 10.0)
		a.position = Vector3(sin(w) * 9.0, 4.4 + (i % 3) * 1.1, -10.2 - cos(w) * 1.5 + (i % 2) * 0.8) if i % 2 else Vector3(sin(w) * 7.0, 5.0 + (i % 3) * 0.7, -18.6)
		a.set_meta("gross", z.randf_range(0.7, 1.5))
		a.set_meta("ort", a.position)
		_augen.append(a)
	for p: Array in [[Vector3(-7.0, 1, -16.6), 2.6], [Vector3(6.9, 1, -16.4), 2.2], [Vector3(-6.3, 1, -19.0), 3.4], [Vector3(4.3, 1, -19.2), 2.9], [Vector3(-3.0, 1, -19.3), 1.9], [Vector3(6.6, 1, -18.9), 3.6], [Vector3(-7.2, 1, -12.6), 1.5], [Vector3(7.2, 1, -12.6), 1.7]]:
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


func _baue_ring(k: Kulisse, ton: Color) -> void:
	k.stoff = "hell"
	for i in 28:
		var a := Vector2.from_angle(TAU * i / 28.0)
		var b := Vector2.from_angle(TAU * (i + 1) / 28.0)
		k.viereck(Vector3(a.x * 0.96, 0, a.y * 0.96), Vector3(a.x, 0, a.y), Vector3(b.x, 0, b.y), Vector3(b.x * 0.96, 0, b.y * 0.96), ton)


func _process(delta: float) -> void:
	_uhr += delta
	var da := smoothstep(0.0, 1.6, _uhr)
	_spirale.rotation.z = -_uhr * 0.9
	_spirale.scale = Vector3.ONE * da * (1.0 + sin(_uhr * 2.2) * 0.06)
	_gegen.rotation.z = _uhr * 0.12
	_gegen.scale = Vector3(da, da, 1.0) * 0.72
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
