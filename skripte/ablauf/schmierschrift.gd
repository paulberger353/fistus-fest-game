class_name Schmierschrift
extends Node3D
## „Fistus  fest" aus viel Ketchup und etwas Senf quer über die leere Wand (L-ENDE-04). Bewusst klein, krumm und verkleckert.
## Jeder Buchstabe ist ein eigenes Netz aus wackligen Strichen, damit einer nach dem anderen erscheint. Vorn ist +z.

const KETCHUP := Color("#c41f14")
const SENF := Color("#dba51c")
## Breite und Striche je Zeichen, Grundlinie 0, Kleinbuchstaben 0,6 hoch, Oberlänge 1
const ZEICHEN := {
	"F": [0.6, [[Vector2(0.1, 1.08), Vector2(0.06, 0.5), Vector2(0.13, -0.08)], [Vector2(0.0, 1.0), Vector2(0.3, 0.95), Vector2(0.68, 1.1)], [Vector2(0.04, 0.5), Vector2(0.48, 0.58)]]],
	"i": [0.24, [[Vector2(0.12, 0.6), Vector2(0.07, 0.3), Vector2(0.15, -0.03)], [Vector2(0.14, 0.84), Vector2(0.2, 0.78)]]],
	"s": [0.5, [[Vector2(0.46, 0.55), Vector2(0.22, 0.66), Vector2(0.04, 0.48), Vector2(0.22, 0.32), Vector2(0.43, 0.2), Vector2(0.28, -0.02), Vector2(-0.02, 0.06)]]],
	"t": [0.46, [[Vector2(0.2, 1.0), Vector2(0.15, 0.45), Vector2(0.22, 0.02), Vector2(0.42, 0.04)], [Vector2(-0.04, 0.6), Vector2(0.44, 0.7)]]],
	"u": [0.52, [[Vector2(0.04, 0.6), Vector2(0.03, 0.18), Vector2(0.2, -0.03), Vector2(0.4, 0.14), Vector2(0.44, 0.62)], [Vector2(0.43, 0.4), Vector2(0.5, -0.06)]]],
	"f": [0.42, [[Vector2(0.48, 0.94), Vector2(0.28, 1.04), Vector2(0.17, 0.75), Vector2(0.2, -0.16)], [Vector2(-0.03, 0.5), Vector2(0.42, 0.6)]]],
	"e": [0.5, [[Vector2(0.04, 0.3), Vector2(0.42, 0.38), Vector2(0.32, 0.62), Vector2(0.1, 0.54), Vector2(0.02, 0.22), Vector2(0.2, -0.02), Vector2(0.46, 0.1)]]],
}

var _zufall := RandomNumberGenerator.new()
var _punkte := PackedVector3Array()
## Drehung des Buchstabens, damit die Nasen trotzdem senkrecht laufen
var _dreh := 0.0


## hoehe: Höhe des großen F in Metern. Der Text sitzt mittig um den Ursprung.
static func neu(text: String, hoehe: float) -> Schmierschrift:
	var s := Schmierschrift.new()
	s.name = "Schmierschrift"
	s.process_mode = Node.PROCESS_MODE_ALWAYS
	s._zufall.seed = 7
	var x := 0.0
	for z in text:
		if not ZEICHEN.has(z):
			x += 0.36
			continue
		s._buchstabe(z, x, s.get_child_count() % 5 == 3)
		x += ZEICHEN[z][0] + s._zufall.randf_range(0.08, 0.22)
	for n: Node3D in s.get_children():
		n.position.x -= x / 2.0
	s.scale = Vector3(hoehe, hoehe, 1.0)
	s.zeige(0)
	return s


func buchstaben() -> int:
	return get_child_count()


func zeige(wie_viele: int) -> void:
	for i in get_child_count():
		get_child(i).visible = i < wie_viele


func _buchstabe(zeichen: String, x: float, senf: bool) -> void:
	_punkte.clear()
	_dreh = _zufall.randf_range(-0.2, 0.2)
	for zug: Array in ZEICHEN[zeichen][1]:
		_strich(zug)
		# Nicht getroffen, noch mal drüber
		if _zufall.randf() < 0.45:
			_strich(zug.map(func(p: Vector2) -> Vector2: return p + Vector2(_zufall.randf_range(-0.07, 0.07), _zufall.randf_range(-0.07, 0.07))))
	# Es läuft herunter, mal kurz, mal bis über die Leuchtwand
	for i in _zufall.randi_range(3, 6):
		var zug: Array = ZEICHEN[zeichen][1][_zufall.randi() % ZEICHEN[zeichen][1].size()]
		_nase(zug[_zufall.randi() % zug.size()], _zufall.randf_range(0.15, 0.7) if i > 1 else _zufall.randf_range(0.8, 1.7))
	# Und daneben geht auch was
	for i in _zufall.randi_range(6, 12):
		_klecks(_daneben(), _zufall.randf_range(0.01, 0.05))
	var m := _netz(SENF if senf else KETCHUP)
	# Jeder steht anders: hoch, tief, schief, mal größer
	m.position = Vector3(x, _zufall.randf_range(-0.16, 0.16), get_child_count() * 0.03)
	m.rotation.z = _dreh
	m.scale = Vector3.ONE * _zufall.randf_range(0.82, 1.18)
	add_child(m)
	# Dazu ein fetter Batzen Ketchup, ab und zu ein Spritzer Senf quer darüber
	_punkte.clear()
	if _zufall.randf() < 0.35 and not senf:
		var ab := _daneben()
		_strich([ab, ab + Vector2(_zufall.randf_range(0.15, 0.4), _zufall.randf_range(-0.2, 0.2))])
		_nase(ab, _zufall.randf_range(0.2, 0.7))
	else:
		var ab := _daneben()
		for i in 3:
			_klecks(ab + Vector2(_zufall.randf_range(-0.08, 0.08), _zufall.randf_range(-0.08, 0.08)), _zufall.randf_range(0.05, 0.11))
		for i in 2:
			_nase(ab + Vector2(_zufall.randf_range(-0.06, 0.06), 0), _zufall.randf_range(0.3, 1.3))
		senf = true
	var dazu := _netz(KETCHUP if senf else SENF)
	dazu.position.z = 0.02
	m.add_child(dazu)


func _daneben() -> Vector2:
	return Vector2(_zufall.randf_range(-0.3, 0.8), _zufall.randf_range(-0.35, 1.2))


func _netz(ton: Color) -> MeshInstance3D:
	var normalen := PackedVector3Array()
	normalen.resize(_punkte.size())
	normalen.fill(Vector3.BACK)
	var felder := []
	felder.resize(Mesh.ARRAY_MAX)
	felder[Mesh.ARRAY_VERTEX] = _punkte.duplicate()
	felder[Mesh.ARRAY_NORMAL] = normalen
	var netz := ArrayMesh.new()
	netz.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, felder)
	var stoff := StandardMaterial3D.new()
	stoff.albedo_color = ton
	stoff.emission_enabled = true
	stoff.emission = ton
	stoff.emission_energy_multiplier = 0.35
	stoff.roughness = 0.25
	stoff.cull_mode = BaseMaterial3D.CULL_DISABLED
	var m := MeshInstance3D.new()
	m.mesh = netz
	m.material_override = stoff
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return m


## Zug durch alle Punkte, weich gebogen, mal dick, mal dünn, mit zittriger Hand
func _strich(zug: Array) -> void:
	var weg := PackedVector2Array()
	for i in zug.size() - 1:
		var a: Vector2 = zug[maxi(i - 1, 0)]
		var d: Vector2 = zug[mini(i + 2, zug.size() - 1)]
		for k in 5:
			var p: Vector2 = zug[i].cubic_interpolate(zug[i + 1], a, d, k / 5.0)
			weg.append(p + Vector2(_zufall.randf_range(-0.014, 0.014), _zufall.randf_range(-0.014, 0.014)))
	weg.append(zug[-1])
	var vorher := PackedVector2Array()
	# Mal drückt er die Flasche leer, mal kommt kaum was
	var dick := _zufall.randf_range(0.03, 0.07)
	for i in weg.size():
		var quer := (weg[mini(i + 1, weg.size() - 1)] - weg[maxi(i - 1, 0)]).orthogonal().normalized() * dick
		dick = clampf(dick + _zufall.randf_range(-0.022, 0.022), 0.014, 0.095)
		var kante := PackedVector2Array([weg[i] + quer, weg[i] - quer])
		if i > 0:
			_viereck(vorher[0], vorher[1], kante[1], kante[0])
		vorher = kante
	_klecks(weg[0], 0.06)
	_klecks(weg[-1], 0.075)


func _nase(ab: Vector2, lang: float) -> void:
	var dick := _zufall.randf_range(0.014, 0.036)
	var oben := ab
	for i in 4:
		# Schlingert ein wenig und wird nach unten dünner
		var unten := ab + Vector2(_zufall.randf_range(-0.018, 0.018), -lang * (i + 1) / 4.0).rotated(-_dreh)
		var a := dick * (1.0 - i * 0.18)
		var b := dick * (1.0 - (i + 1) * 0.18)
		_viereck(oben + Vector2(-a, 0), oben + Vector2(a, 0), unten + Vector2(b, 0), unten + Vector2(-b, 0))
		oben = unten
	_klecks(oben, dick * _zufall.randf_range(0.9, 1.6))


func _klecks(mitte: Vector2, radius: float) -> void:
	var rand := PackedVector2Array()
	for i in 7:
		rand.append(mitte + Vector2.from_angle(TAU * i / 7.0) * radius * _zufall.randf_range(0.7, 1.25))
	for i in 7:
		_dreieck(mitte, rand[i], rand[(i + 1) % 7])


func _viereck(a: Vector2, b: Vector2, c: Vector2, d: Vector2) -> void:
	_dreieck(a, b, c)
	_dreieck(a, c, d)


func _dreieck(a: Vector2, b: Vector2, c: Vector2) -> void:
	for p: Vector2 in [a, b, c]:
		_punkte.append(Vector3(p.x, p.y, 0))
