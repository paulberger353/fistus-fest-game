class_name Kloschuessel
## Schüssel mit Innenraum, Brille, Wasser und Spülkasten. In die passt ein ganzer Kopf, denn der Rauswurf endet hier.
## Ursprung am Boden in der Mitte der Schüssel, vorn ist −z.

const ECKEN := 26
const WEISS := Color("#e9ecea")
const BRILLE := Color("#363c48")
const WASSER := Color("#4fa3c0")
const RAND := 0.47
const PEGEL := 0.22
## Höhe, Halbmesser: außen hinauf, über den Rand und innen wieder hinab
const PROFIL := [[0.0, 0.17], [0.025, 0.175], [0.05, 0.15], [0.12, 0.135], [0.2, 0.15], [0.29, 0.2], [0.36, 0.232], [0.4, 0.25], [RAND - 0.02, 0.262], [RAND, 0.255], [RAND, 0.215], [0.44, 0.205], [0.36, 0.208], [0.27, 0.185], [0.19, 0.13], [0.15, 0.06], [0.14, 0.0]]
const LANG := 1.22

static var _netze := {}
static var _wasser: ArrayMesh


static func neu(ort: Vector3) -> StaticBody3D:
	var b := Bau.koerper(Vector3(0.5, RAND, 0.66))
	b.position = ort
	b.add_to_group("kloschuessel")
	if _netze.is_empty():
		_baue()
	Kulisse.haenge_an(b, _netze, true)
	var w := MeshInstance3D.new()
	w.name = "Wasser"
	w.mesh = _wasser
	w.material_override = Materialien.hole("Kulisse")
	w.position.y = PEGEL
	w.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	b.add_child(w)
	return b


static func leeren() -> void:
	_netze = {}
	_wasser = null


## Das Wasser steigt als Strudel fast bis zum Rand und läuft wieder ab
static func spuele(b: Node3D) -> void:
	var w: Node3D = b.get_node("Wasser")
	var t := w.create_tween()
	t.tween_method(func(z: float) -> void:
		var hoch := smoothstep(0.0, 0.25, z) * (1.0 - smoothstep(0.55, 1.0, z))
		w.position.y = lerpf(PEGEL, RAND - 0.05, hoch)
		w.rotation = Vector3(0.12 * hoch, -TAU * 3.0 * z * z, 0.0)
		w.scale = Vector3(1.0 + 0.2 * hoch, 1.0, 1.0 + 0.2 * hoch), 0.0, 1.0, 2.4)


## Die Schüssel, die diesem Ort am nächsten steht
static func bei(ort: Vector3, baum: SceneTree) -> Node3D:
	var beste: Node3D = null
	for b: Node3D in baum.get_nodes_in_group("kloschuessel"):
		if beste == null or b.global_position.distance_squared_to(ort) < beste.global_position.distance_squared_to(ort):
			beste = b
	return beste


static func _baue() -> void:
	var k := Kulisse.new(8)
	k.belag = Kulisse.LACK
	var oval := Transform3D(Basis.from_scale(Vector3(1, 1, LANG)), Vector3.ZERO)
	k.lage = oval
	k.drehteil(Vector3.ZERO, PROFIL, WEISS, ECKEN)
	# Kalk unter dem Rand und ein Riss vorn
	for i in 9:
		var w := TAU * (i + 0.3 * sin(i * 4.0)) / 9.0
		var q := Vector3(-sin(w), 0, cos(w)) * 0.009
		var aus := Vector3(cos(w), 0, sin(w))
		var lang := 0.05 + 0.05 * absf(sin(i * 2.7))
		k.viereck(aus * 0.203 + Vector3.UP * 0.44 - q, aus * 0.203 + Vector3.UP * 0.44 + q, aus * 0.204 + Vector3.UP * (0.44 - lang) + q * 0.3, aus * 0.204 + Vector3.UP * (0.44 - lang) - q * 0.3, Color("#b89a64") if i % 3 else Color("#93a07e"))
	# Brille liegt auf, hinten Scharniere
	var ring := func(w: float, r: float, y: float) -> Vector3: return Vector3(cos(w) * r, RAND + y, sin(w) * r)
	for i in ECKEN:
		var a := TAU * i / ECKEN
		var b := TAU * (i + 1) / ECKEN
		var ton := BRILLE if i != 4 else BRILLE.darkened(0.4)
		k.viereck(ring.call(a, 0.262, 0.018), ring.call(b, 0.262, 0.018), ring.call(b, 0.21, 0.02), ring.call(a, 0.21, 0.02), ton)
		k.viereck(ring.call(a, 0.266, 0.002), ring.call(b, 0.266, 0.002), ring.call(b, 0.262, 0.018), ring.call(a, 0.262, 0.018), ton.darkened(0.15))
		k.viereck(ring.call(a, 0.21, 0.02), ring.call(b, 0.21, 0.02), ring.call(b, 0.212, 0.0), ring.call(a, 0.212, 0.0), ton.darkened(0.25))
	k.stelle(Vector3.ZERO)
	for s: float in [-1.0, 1.0]:
		k.quader(Vector3(s * 0.1, RAND, 0.3), Vector3(0.045, 0.035, 0.06), Color("#9aa4a8"), 0.008)
		k.drehteil(Vector3(s * 0.185, 0.0, 0.05), [[0.0, 0.016], [0.012, 0.016], [0.02, 0.006]], Color("#9aa4a8"), 6)
	# Zulauf, Spülkasten mit Deckel und Drücker, Rohr zur Wand
	k.quader(Vector3(0, 0.22, 0.31), Vector3(0.22, 0.2, 0.14), WEISS.darkened(0.05), 0.02)
	k.quader(Vector3(0, 0.42, 0.37), Vector3(0.46, 0.4, 0.18), WEISS, 0.025)
	k.quader(Vector3(0, 0.82, 0.37), Vector3(0.5, 0.045, 0.215), WEISS.lightened(0.2), 0.016)
	k.quader(Vector3(0.12, 0.73, 0.274), Vector3(0.09, 0.028, 0.02), Color("#9aa4a8"), 0.006)
	k.rohr(Vector3(-0.2, 0.5, 0.42), Vector3(-0.27, 0.5, 0.42), 0.014, Color("#8f9a9c"), 7)
	k.rohr(Vector3(-0.27, 0.5, 0.42), Vector3(-0.27, 0.12, 0.42), 0.01, Color("#8f9a9c"), 7)
	k.belag = -1
	k.stelle(Vector3(0, 0, 0.279), 180.0)
	k.feld(Vector2(0.13, 0.6), Vector2(0.1, 0.07), 0.002, Color("#f0d23a"), 9.0)
	k.feld(Vector2(0.13, 0.6), Vector2(0.07, 0.014), 0.004, Color("#1c1a22"), 9.0)
	k.feld(Vector2(-0.05, 0.53), Vector2(0.07, 0.07), 0.002, Color("#c23a6a"), -14.0)
	_netze = k.netze()
	# Wasser mit leichten Wellen, etwas kleiner als die engste Stelle auf seiner Höhe
	var n := Kulisse.new(9)
	n.belag = Kulisse.NASS
	n.lage = oval
	var punkt := func(w: float, r: float) -> Vector3: return Vector3(cos(w) * r, sin(w * 3.0 + r * 40.0) * 0.004, sin(w) * r)
	for i in 14:
		var a := TAU * i / 14.0
		var b := TAU * (i + 1) / 14.0
		var ton := WASSER.lerp(Color("#d6eff4"), 0.18 + 0.18 * sin(i * 2.3))
		n.dreieck(punkt.call(0.0, 0.0), punkt.call(a, 0.075), punkt.call(b, 0.075), ton)
		n.viereck(punkt.call(a, 0.075), punkt.call(a, 0.142), punkt.call(b, 0.142), punkt.call(b, 0.075), ton.darkened(0.08))
	_wasser = n.netze()["matt"]
