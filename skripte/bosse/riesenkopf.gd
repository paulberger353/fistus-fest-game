class_name Riesenkopf
extends Node3D
## Udos Kopf am Himmel, zwölf Meter hoch. Er schwebt dorthin, wo Fistus hinsieht, lästert und spuckt alle paar Sekunden eine Platte.

const HOCH := 12.0
const WEIT := 18.0
const MITTE := Vector3(0, 8.4, -15.6)
const FORMEN: Array[String] = ["lid_zu", "braue_zorn", "mund_auf", "mund_laecheln"]

## Für Sprechblase und Ton
var stimme := "riesenkopf"
var blasenfarbe := Color("#fdce64")
var gespuckt := 0
## Udo ist am Ende, es fliegen keine Platten mehr
var verstummt := false

var _netz: MeshInstance3D
var _winkel := PI
var _uhr := 0.0
var _platte_in := 0.0
var _redet := 0.0
var _silbe := 0.0
var _silbe_in := 0.0
var _lacht_in := -1.0
var _saetze: Array[String] = []
var _werte := {}


func _ready() -> void:
	name = "Riesenkopf"
	_netz = MeshInstance3D.new()
	_netz.mesh = kopfnetz("udo")
	var s := ShaderMaterial.new()
	s.shader = load("res://shader/trip_riese.gdshader")
	_netz.material_override = s
	_netz.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var k := _netz.mesh.get_aabb()
	_netz.position = -k.get_center() * HOCH / k.size.y
	_netz.scale = Vector3.ONE * HOCH / k.size.y
	add_child(_netz)
	_platte_in = Werte.zahl("bosse", "trip.platte_alle")
	_schwebe(0.0)


## Nur Kopf und Hals einer Figur, mit ihren Gesichtsformen und ohne Skelett
static func kopfnetz(figur: String) -> ArrayMesh:
	var modell: Node = load("res://modelle/%s.glb" % figur).instantiate()
	var m: MeshInstance3D = modell.find_children("*", "MeshInstance3D", true, false)[0]
	var kopf: Array[int] = []
	for i in m.skin.get_bind_count():
		if m.skin.get_bind_name(i) in [&"Head", &"Neck"]:
			kopf.append(i)
	var quelle: ArrayMesh = m.mesh
	var neu := ArrayMesh.new()
	# Sonst zählt jede Gesichtsform als Versatz, und der Kopf fliegt 50 m in die Höhe
	neu.blend_shape_mode = quelle.blend_shape_mode
	for i in quelle.get_blend_shape_count():
		neu.add_blend_shape(quelle.get_blend_shape_name(i))
	for f in quelle.get_surface_count():
		var a := quelle.surface_get_arrays(f)
		var knochen: PackedInt32Array = a[Mesh.ARRAY_BONES]
		var gewichte: PackedFloat32Array = a[Mesh.ARRAY_WEIGHTS]
		var orte: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
		var je := knochen.size() / orte.size()
		var drin := func(v: int) -> bool:
			var g := 0.0
			for j in je:
				if knochen[v * je + j] in kopf:
					g += gewichte[v * je + j]
			return g > 0.9
		var alt: PackedInt32Array = a[Mesh.ARRAY_INDEX]
		# Nur die benutzten Ecken behalten, sonst zählt der Körper zur Größe
		var platz := {}
		var reihe := PackedInt32Array()
		for d in range(0, alt.size(), 3):
			if drin.call(alt[d]) and drin.call(alt[d + 1]) and drin.call(alt[d + 2]):
				for j in 3:
					var v := alt[d + j]
					if not platz.has(v):
						platz[v] = platz.size()
					reihe.append(platz[v])
		if reihe.is_empty():
			continue
		var formen: Array[Array] = []
		for form: Array in quelle.surface_get_blend_shape_arrays(f):
			formen.append(_waehle(form, platz, true))
		var flaeche := _waehle(a, platz, false)
		flaeche[Mesh.ARRAY_INDEX] = reihe
		neu.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, flaeche, formen)
	modell.free()
	return neu


static func _waehle(a: Array, platz: Dictionary, form: bool) -> Array:
	var aus := []
	aus.resize(Mesh.ARRAY_MAX)
	for art: int in [Mesh.ARRAY_VERTEX, Mesh.ARRAY_NORMAL] if form else [Mesh.ARRAY_VERTEX, Mesh.ARRAY_NORMAL, Mesh.ARRAY_COLOR, Mesh.ARRAY_TEX_UV]:
		if a[art] == null:
			continue
		var neu: Variant = a[art].duplicate()
		neu.resize(platz.size())
		for v: int in platz:
			neu[platz[v]] = a[art][v]
		aus[art] = neu
	return aus


## Die Blase hängt neben seinem Mund
func kopf() -> Vector3:
	return global_position + global_basis.x * 5.6 + Vector3.DOWN * 0.6


func mund() -> Vector3:
	return global_position + global_basis.z * 5.0 + Vector3.DOWN * 3.4


func laestert() -> bool:
	return _redet > 0.0


## Jeder Satz einmal, dann von vorn
func laestere() -> void:
	if _saetze.is_empty():
		_saetze.assign(Texte.alle("ingo.riesenkopf"))
	var satz: String = _saetze.pop_front()
	_redet = maxf(Sprechblasen.dauer_fuer(satz), Ton.satzdauer(self, satz) + 0.3)
	_lacht_in = _redet
	Ereignisse.sprechblase.emit(self, satz, _redet)


func _physics_process(delta: float) -> void:
	_uhr += delta
	_redet -= delta
	_schwebe(delta)
	if _lacht_in > 0.0:
		_lacht_in -= delta
		if _lacht_in <= 0.0:
			Ton.stimme(self, "lachen")
	if not verstummt:
		_platte_in -= delta
	if _platte_in <= 0.0:
		_platte_in = Werte.zahl("bosse", "trip.platte_alle")
		_spucke()
	_bewege_gesicht(delta)


func _schwebe(delta: float) -> void:
	var f := Spiel.fistus
	if f:
		var vorn := -f.global_basis.z
		_winkel = rotate_toward(_winkel, atan2(vorn.x, vorn.z), delta * 0.5)
	var ort := MITTE + Vector3(sin(_winkel), 0, cos(_winkel)) * WEIT + Vector3.UP * sin(_uhr * 0.8) * 0.5
	position = ort
	var nach := f.augen() if f else MITTE
	look_at(nach, Vector3.UP, true)
	rotate_object_local(Vector3.BACK, sin(_uhr * 0.6) * 0.09)


func _spucke() -> void:
	gespuckt += 1
	Ton.stimme(self, "spucken")
	Ton.spiele("platte_flug", null, "stimmen")
	Spiel.zone.add_child(Spuckplatte.neu(mund(), Spiel.fistus))


func _bewege_gesicht(delta: float) -> void:
	_silbe_in -= delta
	if _silbe_in <= 0.0:
		_silbe_in = randf_range(0.08, 0.17)
		_silbe = 0.1 if _silbe > 0.4 else randf_range(0.5, 1.0)
	var spuckt := Werte.zahl("bosse", "trip.platte_alle") - _platte_in < 0.35
	var soll := {"mund_auf": 1.0 if spuckt else _silbe if _redet > 0.0 else 0.0, "mund_laecheln": 0.0 if spuckt else 0.7,
		"braue_zorn": 0.5 + 0.4 * sin(_uhr * 1.3), "lid_zu": 1.0 if fmod(_uhr, 4.3) < 0.16 else 0.0}
	for f in FORMEN:
		var i := _netz.find_blend_shape_by_name(f)
		if i >= 0:
			_werte[f] = lerpf(_werte.get(f, 0.0), soll[f], 1.0 - exp(-delta * 24.0))
			_netz.set_blend_shape_value(i, _werte[f])


## Eine Riesenplatte: Sie fliegt auf ihn zu, macht Eindruck und sonst nichts
class Spuckplatte extends Node3D:
	const FLUG := 1.7
	var _von := Vector3.ZERO
	var _nach := Vector3.ZERO
	var _zeit := 0.0
	var _ziel: Fistus

	static func neu(von: Vector3, ziel: Fistus) -> Spuckplatte:
		var p := Spuckplatte.new()
		p._von = von
		p._ziel = ziel
		p._nach = ziel.mitte()
		p.position = von
		p.add_to_group("spuckplatten")
		p.add_child(Sache.hole_netz("schallplatte"))
		p.scale = Vector3.ONE * 5.0
		return p

	func _physics_process(delta: float) -> void:
		_zeit += delta
		var t := _zeit / FLUG
		if t < 1.0:
			position = _von.lerp(_nach, t) + Vector3.UP * sin(t * PI) * 1.6
			scale = Vector3.ONE * lerpf(5.0, 1.6, t)
			rotation = Vector3(0.5, _zeit * 9.0, 0.3)
			return
		if t - delta / FLUG < 1.0:
			var nah := is_instance_valid(_ziel) and _ziel.mitte().distance_to(_nach) < 1.0
			Ton.spiele("platte_trifft", global_position)
			if nah:
				# Mitten ins Gesicht, es tut nur nicht weh
				Ereignisse.wucht.emit(0.0, 0.2)
			Konfetti.platze(_nach, [Color("#15101c"), Color("#fdce64")])
		queue_free()
