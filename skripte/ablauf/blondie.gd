class_name Blondie
extends Node3D
## Das Messer als Filmfigur: Klinge nach +y, Schneide nach +z, der Griff liegt um den Ursprung.
## Das Gesicht sitzt auf der flachen Seite, die nach -x zeigt. Lider, Augäpfel, Brauen und Mund bewegen sich einzeln.

const AUGE := 0.0088
## Lage im Gesicht: rechts, oben, aus dem Stahl heraus
const AUGENORT := Vector3(0.0101, 0.0150, 0.0034)
const GESICHT := Vector3(-0.0014, 0.1165, 0.0016)

## Ausdruck, jeweils 0 bis 1
var lid := 1.0
var laecheln := 0.0
var mund_auf := 0.0
var mund_rund := 0.0
var brauen := 0.0
## Punkt in der Welt, auf den sie schaut
var blick := Vector3.ZERO

var gesicht := Node3D.new()
var augen: Array[Node3D] = []
var klinge: ShaderMaterial
var _schliff: ShaderMaterial
var _brauen: Array[Node3D] = []
var _mund: Array[MeshInstance3D] = []


static func neu() -> Blondie:
	var b := Blondie.new()
	b._baue()
	return b


func _baue() -> void:
	var netze := Filmfistus.kiste("film_messer")
	klinge = ShaderMaterial.new()
	klinge.shader = load("res://shader/film_klinge.gdshader")
	_schliff = klinge.duplicate()
	_schliff.set_shader_parameter("schliff", 1.0)
	var blank := Filmfistus.film_stoff("Klinge")
	for n: String in ["klinge", "schliff", "schneide", "kropf", "knauf", "griff", "erl", "nieten"]:
		_teil(netze[n], self, {"klinge": klinge, "schliff": _schliff, "griff": Filmfistus.film_stoff("Holz"), "nieten": Filmfistus.film_stoff("Metall")}.get(n, blank))
	# Im Gesicht zeigt +z aus dem Stahl heraus und +y zur Spitze
	gesicht.transform = Transform3D(Basis(Vector3(0, 0, 1), Vector3(0, 1, 0), Vector3(-1, 0, 0)), GESICHT)
	add_child(gesicht)
	var lack := Filmfistus.film_stoff("Schminke")
	# Augen und Fassungen sind in Augenradien gebaut
	var messing: ShaderMaterial = Filmfistus.film_stoff("Metall")
	messing.set_shader_parameter("mass", AUGE)
	for v: float in [-1.0, 1.0]:
		var a := Node3D.new()
		a.position = AUGENORT * Vector3(v, 1, 1)
		# Halb so tief wie breit, sonst käme das Auge auf der anderen Seite heraus
		a.scale = Vector3(1, 1, 0.5) * AUGE
		gesicht.add_child(a)
		var stoff := ShaderMaterial.new()
		stoff.shader = load("res://shader/film_auge.gdshader")
		stoff.set_shader_parameter("weiss", Color("#e6d8c0"))
		stoff.set_shader_parameter("iris", Color("#3f7894"))
		stoff.set_shader_parameter("adern", 4.0)
		stoff.set_shader_parameter("pupille", 0.52)
		stoff.set_shader_parameter("irisgroesse", 0.60)
		stoff.set_shader_parameter("innenring", Color("#8fb0a8"))
		_teil(netze.b_auge, a, stoff)
		_teil(netze.b_lid_oben, a, lack)
		_teil(netze.b_lid_unten, a, lack)
		_teil(netze.b_fassung, a, messing)
		augen.append(a)
		var b := Node3D.new()
		b.scale = Vector3(1, 1, 0.5) * AUGE * 0.92
		gesicht.add_child(b)
		_teil(netze["b_braue_l" if v > 0.0 else "b_braue_r"], b, lack)
		_brauen.append(b)
	for n: String in ["b_lippen", "b_schlund", "b_zaehne", "b_zunge"]:
		_mund.append(_teil(netze[n], gesicht, lack))
	zeige()


func _teil(netz: Mesh, eltern: Node3D, stoff: Material) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	m.mesh = netz
	m.material_override = stoff
	eltern.add_child(m)
	return m


## Lässt auf der ganzen Klinge ein Bild erscheinen. steigung: wie steil sie im Bild steht
func spiegle(bild: Texture2D, staerke: float, steigung: float) -> void:
	for s: ShaderMaterial in [klinge, _schliff]:
		s.set_shader_parameter("spiegel", bild)
		s.set_shader_parameter("staerke", staerke)
		s.set_shader_parameter("steigung", steigung)


## Wie weit der Mund offen steht, für Prüfungen
func mundform(name_: String) -> float:
	return _mund[0].get_blend_shape_value(_mund[0].find_blend_shape_by_name(name_))


## Überträgt Ausdruck und Blick auf die Teile. In jedem Bild aufrufen.
func zeige() -> void:
	var ziel := Vector3(0, 0, 1)
	if is_inside_tree():
		ziel = (gesicht.global_transform.affine_inverse() * blick - Vector3(0, AUGENORT.y, 0)).normalized()
	var quer := clampf(atan2(ziel.x, maxf(ziel.z, 0.05)), -0.62, 0.62)
	var hoch := clampf(asin(clampf(ziel.y, -1.0, 1.0)), -0.45, 0.45)
	for i in 2:
		var v := -1.0 if i == 0 else 1.0
		var a := augen[i]
		(a.get_child(0) as Node3D).rotation = Vector3(-hoch, quer, 0)
		(a.get_child(1) as Node3D).rotation_degrees.x = -lerpf(62.0 + hoch * 18.0 - laecheln * 6.0, -14.0, lid)
		(a.get_child(2) as Node3D).rotation_degrees.x = lerpf(52.0 - hoch * 12.0 - laecheln * 14.0, 16.0, lid)
		_brauen[i].position = Vector3(AUGENORT.x * v, 0.0262 + 0.0016 * brauen, 0.0011)
		_brauen[i].rotation.z = v * (-0.10 - 0.12 * brauen)
	for m in _mund:
		m.set_blend_shape_value(m.find_blend_shape_by_name("mund_auf"), mund_auf)
		m.set_blend_shape_value(m.find_blend_shape_by_name("froh"), laecheln)
		m.set_blend_shape_value(m.find_blend_shape_by_name("rund"), mund_rund)
