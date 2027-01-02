class_name Schmierschrift
extends Node3D
## „Fistus  fest" aus viel Ketchup und etwas Senf quer über die leere Wand (L-ENDE-04). Bewusst klein, krumm und verkleckert.
## Jeder Buchstabe ist ein eigenes Netz aus wackligen Strichen und wächst Strich für Strich an der Flasche entlang,
## danach laufen die Nasen herunter. Vorn ist +z.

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

## Zeigt jede Ecke erst, wenn der Buchstabe so weit ist: bis 1 die Striche, bis 2 die Nasen
const SHADER := """shader_type spatial;
render_mode cull_disabled;
uniform vec4 ton : source_color;
uniform float fertig = 0.0;
varying float dran;
void vertex() { dran = UV.x; }
void fragment() {
	if (dran > fertig) { discard; }
	ALBEDO = ton.rgb;
	EMISSION = ton.rgb * 0.35;
	ROUGHNESS = 0.22;
	NORMAL = FRONT_FACING ? NORMAL : -NORMAL;
}"""

static var _shader: Shader

var _zufall := RandomNumberGenerator.new()
var _punkte := PackedVector3Array()
## Zu jeder Ecke, wann sie erscheint
var _wann := PackedFloat32Array()
var _dran := 0.0
## Je Buchstabe der Weg der Flasche: Stellen und wann sie dort ist
var _wege: Array[Dictionary] = []
var _weg_jetzt := {}
## Die ganze Bahn der Flasche in einem Zug: Stelle, zurückgelegter Weg, Buchstabe und wie weit der ist.
## Zwischen zwei Buchstaben setzt er nicht ab, dort tropft nur ein dünner Faden.
var _bahn := PackedVector3Array()
var _bahn_weg := PackedFloat32Array()
var _bahn_wer := PackedInt32Array()
var _bahn_wann := PackedFloat32Array()
var _faeden: Array[MeshInstance3D] = []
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
	s._verbinde()
	s.zeige(0)
	return s


func buchstaben() -> int:
	return _wege.size()


## Alle Buchstaben und die Fäden dazwischen als eine Bahn, in den Maßen der Schrift
func _verbinde() -> void:
	var weg := 0.0
	for i in _wege.size():
		var n: Node3D = get_child(i)
		var orte: PackedVector2Array = _wege[i].orte
		var lage := Transform3D(Basis.from_scale(scale), Vector3.ZERO) * n.transform
		if i > 0:
			var von := _bahn[-1]
			var nach := lage * Vector3(orte[0].x, orte[0].y, 0)
			var teile := clampi(int(von.distance_to(nach) / 0.05), 4, 40)
			var ab := weg
			for k in range(1, teile + 1):
				var s := k / float(teile)
				# Der Arm sackt unterwegs etwas durch
				var p := von.lerp(nach, s) - Vector3(0, sin(s * PI) * 0.12 * minf(von.distance_to(nach), 1.0), 0)
				weg += p.distance_to(_bahn[-1])
				_merke(p, weg, i - 1, 1.0 + s)
			_faden(ab, _faeden.size() % 5 == 3)
		for k in orte.size():
			var p := lage * Vector3(orte[k].x, orte[k].y, 0)
			if k > 0 or i == 0:
				weg += p.distance_to(_bahn[-1]) if not _bahn.is_empty() else 0.0
				_merke(p, weg, i, _wege[i].wann[k])


func _merke(ort: Vector3, weg: float, wer: int, wann: float) -> void:
	_bahn.append(ort)
	_bahn_weg.append(weg)
	_bahn_wer.append(wer)
	_bahn_wann.append(wann)


## Dünner Tropffaden entlang der letzten Verbindung, mal Strich, mal nur Tropfen
func _faden(ab: float, senf: bool) -> void:
	_leere()
	var k := _bahn.size() - 1
	while k > 0 and _bahn_weg[k - 1] >= ab:
		var a := Vector2(_bahn[k - 1].x, _bahn[k - 1].y)
		var b := Vector2(_bahn[k].x, _bahn[k].y)
		_dran = _bahn_wann[k]
		if _zufall.randf() < 0.55:
			var quer := (b - a).orthogonal().normalized() * _zufall.randf_range(0.004, 0.009)
			_viereck(a + quer, a - quer, b - quer, b + quer)
		if _zufall.randf() < 0.4:
			_klecks(a + Vector2(0, _zufall.randf_range(-0.03, 0.0)), _zufall.randf_range(0.008, 0.02))
		k -= 1
	if _punkte.is_empty():
		_klecks(Vector2(_bahn[-1].x, _bahn[-1].y), 0.012)
	var m := _netz(SENF if senf else KETCHUP)
	m.name = "Faden%d" % _faeden.size()
	m.position.z = _bahn[-1].z
	m.scale = Vector3(1.0 / scale.x, 1.0 / scale.y, 1.0)
	_faeden.append(m)
	add_child(m)


## Länge der ganzen Bahn in Metern
func laenge() -> float:
	return _bahn_weg[-1]


## Wo die Flasche nach so vielen Metern ist: Ort in der Welt, Buchstabe und Anteil daran (über 1: unterwegs zum nächsten)
func bei(meter: float) -> Dictionary:
	var k := clampi(_bahn_weg.bsearch(meter), 1, _bahn.size() - 1)
	var s := clampf(inverse_lerp(_bahn_weg[k - 1], _bahn_weg[k], meter), 0.0, 1.0) if _bahn_weg[k] > _bahn_weg[k - 1] else 1.0
	var wer := _bahn_wer[k]
	var wann := lerpf(_bahn_wann[k - 1] if _bahn_wer[k - 1] == wer else 0.0, _bahn_wann[k], s)
	return {"ort": global_transform.origin + global_basis.orthonormalized() * _bahn[k - 1].lerp(_bahn[k], s), "wer": wer, "wann": wann}


## Bis hierher ist geschrieben. nass: je Buchstabe, wie weit die Nasen schon gelaufen sind, 0 bis 1
func schreibe(meter: float, nass: PackedFloat32Array) -> void:
	var jetzt := bei(meter)
	for i in _wege.size():
		var fertig := 1.0 if i < jetzt.wer else minf(jetzt.wann, 1.0) if i == jetzt.wer and meter > 0.0 else 0.0
		_setze(i, fertig + (nass[i] if fertig >= 1.0 else 0.0))
	for i in _faeden.size():
		_zeige_faden(i, 2.0 if i < jetzt.wer else jetzt.wann if i == jetzt.wer else 0.0)


func _zeige_faden(i: int, bis: float) -> void:
	_faeden[i].visible = bis > 1.0
	(_faeden[i].material_override as ShaderMaterial).set_shader_parameter("fertig", bis)


func zeige(wie_viele: int) -> void:
	for i in _wege.size():
		_setze(i, 2.0 if i < wie_viele else 0.0)
	for i in _faeden.size():
		_zeige_faden(i, 2.0 if i + 1 < wie_viele else 0.0)


## So viele Buchstaben sind geschrieben, der letzte vielleicht erst halb. Die Nasen laufen hinterher.
func stelle(geschrieben: float) -> void:
	for i in _wege.size():
		var weit := geschrieben - i
		_setze(i, clampf(weit, 0.0, 1.0) + clampf((weit - 1.0) * 0.45, 0.0, 1.0))


func _setze(i: int, fertig: float) -> void:
	var m: MeshInstance3D = get_child(i)
	m.visible = fertig > 0.0
	m.material_override.set_shader_parameter("fertig", fertig)
	var dazu: MeshInstance3D = m.get_child(0)
	dazu.visible = fertig > 1.0
	dazu.material_override.set_shader_parameter("fertig", fertig)


## Ort der Flaschenspitze in der Welt, wenn so viel geschrieben ist
func stift(geschrieben: float) -> Vector3:
	var i := clampi(int(geschrieben), 0, _wege.size() - 1)
	var w: Dictionary = _wege[i]
	var zeit := clampf(geschrieben - i, 0.0, 1.0)
	var orte: PackedVector2Array = w.orte
	var wann: PackedFloat32Array = w.wann
	var k := wann.bsearch(zeit)
	k = clampi(k, 1, orte.size() - 1)
	var s := clampf(inverse_lerp(wann[k - 1], wann[k], zeit), 0.0, 1.0) if wann[k] > wann[k - 1] else 1.0
	var o := orte[k - 1].lerp(orte[k], s)
	return (get_child(i) as Node3D).to_global(Vector3(o.x, o.y, 0))


func _buchstabe(zeichen: String, x: float, senf: bool) -> void:
	_leere()
	_dreh = _zufall.randf_range(-0.2, 0.2)
	_weg_jetzt = {"orte": PackedVector2Array(), "wann": PackedFloat32Array()}
	for zug: Array in ZEICHEN[zeichen][1]:
		var ab := _dran + (0.08 if not _weg_jetzt.orte.is_empty() else 0.0)
		_strich(zug)
		# Die Tülle spritzt manchmal doppelt: Der zweite Strahl wächst neben dem ersten mit
		if _zufall.randf() < 0.45:
			var bis := _dran
			var weg := _weg_jetzt
			_weg_jetzt = {}
			_dran = ab
			_strich(zug.map(func(p: Vector2) -> Vector2: return p + Vector2(_zufall.randf_range(-0.07, 0.07), _zufall.randf_range(-0.07, 0.07))))
			_weg_jetzt = weg
			_dran = bis
	# Bis hier gezählt wurden Meter, daraus wird der Anteil am Buchstaben
	var ganz := maxf(_dran, 0.01)
	for i in _wann.size():
		_wann[i] /= ganz
	for i in _weg_jetzt.wann.size():
		_weg_jetzt.wann[i] /= ganz
	_wege.append(_weg_jetzt)
	_weg_jetzt = {}
	# Es läuft herunter, mal kurz, mal bis über die Leuchtwand
	for i in _zufall.randi_range(3, 6):
		var zug: Array = ZEICHEN[zeichen][1][_zufall.randi() % ZEICHEN[zeichen][1].size()]
		_nase(zug[_zufall.randi() % zug.size()], _zufall.randf_range(0.15, 0.7) if i > 1 else _zufall.randf_range(0.8, 1.7))
	# Und daneben geht auch was
	for i in _zufall.randi_range(6, 12):
		_dran = _zufall.randf()
		_klecks(_daneben(), _zufall.randf_range(0.01, 0.05))
	var m := _netz(SENF if senf else KETCHUP)
	# Jeder steht anders: hoch, tief, schief, mal größer
	m.position = Vector3(x, _zufall.randf_range(-0.16, 0.16), get_child_count() * 0.03)
	m.rotation.z = _dreh
	m.scale = Vector3.ONE * _zufall.randf_range(0.82, 1.18)
	add_child(m)
	# Dazu ein fetter Batzen Ketchup, ab und zu ein Spritzer Senf quer darüber
	_leere()
	_dran = 1.0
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
	var wann := PackedVector2Array()
	for w in _wann:
		wann.append(Vector2(w, 0))
	felder[Mesh.ARRAY_TEX_UV] = wann
	var netz := ArrayMesh.new()
	netz.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, felder)
	if _shader == null:
		_shader = Shader.new()
		_shader.code = SHADER
	var stoff := ShaderMaterial.new()
	stoff.shader = _shader
	stoff.set_shader_parameter("ton", ton)
	var m := MeshInstance3D.new()
	m.mesh = netz
	m.material_override = stoff
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return m


func _leere() -> void:
	_punkte.clear()
	_wann.clear()
	_dran = 0.0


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
			_dran += weg[i].distance_to(weg[i - 1])
			_viereck(vorher[0], vorher[1], kante[1], kante[0])
		vorher = kante
		if not _weg_jetzt.is_empty():
			# Beim Absetzen springt die Flasche zum nächsten Strich, das dauert auch
			if i == 0 and not _weg_jetzt.orte.is_empty():
				_dran += 0.08
			_weg_jetzt.orte.append(weg[i])
			_weg_jetzt.wann.append(_dran)
	_klecks(weg[0], 0.06)
	_klecks(weg[-1], 0.075)


func _nase(ab: Vector2, lang: float) -> void:
	var beginn := _zufall.randf_range(1.0, 1.25)
	var dick := _zufall.randf_range(0.014, 0.036)
	var oben := ab
	for i in 4:
		# Schlingert ein wenig und wird nach unten dünner
		var unten := ab + Vector2(_zufall.randf_range(-0.018, 0.018), -lang * (i + 1) / 4.0).rotated(-_dreh)
		_dran = beginn + 0.72 * (i + 1) / 4.0 * clampf(lang, 0.3, 1.0)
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
		_wann.append(_dran)
