class_name Entkleidung
## Nimmt einer Figur Hose oder Rock ab. Darunter kommen eine gemusterte Unterhose und nackte Beine zum Vorschein.
## Das Netz der Figur wird dafür umgemalt und am Beinansatz geschnitten, Schuhe und Oberteil bleiben.

const FARBEN := [Color("#f2c4d0"), Color("#8fc4d8"), Color("#78b088"), Color("#d6a552")]
## Muster je Grundfarbe: Vielecke in der Ebene (x nach links, y nach oben), 1 ist ein halbes Muster hoch
const MUSTER := [
	[["#c4283a", [Vector2(0, -1), Vector2(0.95, 0.15), Vector2(0.85, 0.75), Vector2(0.4, 0.95), Vector2(0, 0.55), Vector2(-0.4, 0.95), Vector2(-0.85, 0.75), Vector2(-0.95, 0.15)]]],
	[["#f2c83a", [Vector2(-0.9, 0.1), Vector2(-0.6, -0.55), Vector2(0.4, -0.6), Vector2(0.75, -0.1), Vector2(0.2, 0.15)]],
		["#f2c83a", [Vector2(0.15, 0.1), Vector2(0.65, 0.05), Vector2(0.8, 0.55), Vector2(0.45, 0.85), Vector2(0.1, 0.55)]], ["#e87a28", [Vector2(0.72, 0.3), Vector2(1.15, 0.36), Vector2(0.75, 0.55)]]],
	[["#f2cf3a", [Vector2(-0.95, 0.45), Vector2(-0.55, -0.35), Vector2(0.1, -0.65), Vector2(0.9, -0.4), Vector2(0.2, -0.15), Vector2(-0.35, 0.2)]], ["#5a3a1c", [Vector2(-1.05, 0.75), Vector2(-0.95, 0.4), Vector2(-0.75, 0.5)]]],
	[["#4a2c18", [Vector2(-0.8, 0.1), Vector2(-0.5, -0.7), Vector2(0.1, -0.5), Vector2(-0.1, 0.0), Vector2(-0.4, 0.5)]], ["#4a2c18", [Vector2(0.1, 0.75), Vector2(0.3, 0.2), Vector2(0.8, 0.0), Vector2(0.7, 0.7)]]]]
## Halbe Größe eines Musters in Metern, Abstand untereinander und wie weit es über dem Stoff liegt
const MUSTER_GROSS := 0.033
const MUSTER_ABSTAND := 0.082
const MUSTER_HOCH := 0.007
const ROCK := ["gast_06", "gast_10", "gast_18", "gast_19"]
## Unterkante der Unterhose am stehenden Modell, in Metern
const SAUM := 0.70
const HAUT := Color("#d9a07a")


## Gibt die Farbe der ausgezogenen Hose zurück.
static func zieh_aus(figur: Figur, modell: String, unterhose: Color) -> Color:
	var hose := Color("#3a3f55")
	for m: MeshInstance3D in figur.skelett.find_children("*", "MeshInstance3D", true, false):
		if m.skin == null:
			continue  # was er in der Hand hält
		var toenung: Variant = m.get_instance_shader_parameter("toenung")
		var hemd: Variant = m.get_instance_shader_parameter("hemd")
		var neu := ArrayMesh.new()
		for s in m.mesh.get_surface_count():
			var stoff := m.mesh.surface_get_material(s)
			var teile := m.mesh.surface_get_arrays(s)
			if stoff == null or stoff.resource_name == "Farbe" or stoff.resource_name.is_empty():
				var a := Arbeit.new(figur.skelett, m.skin, teile, unterhose)
				if a.finde_hose():
					hose = a.hosenfarbe
					teile = a.male(modell in ROCK)
			neu.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, teile)
			neu.surface_set_material(s, stoff)
		m.mesh = neu
		Materialien.anwenden(m)
		if toenung != null:
			m.set_instance_shader_parameter("toenung", toenung)
		if hemd != null:
			m.set_instance_shader_parameter("hemd", hemd)
	return hose


## Ein Netz während des Umbaus
class Arbeit:
	var hosenfarbe := Color("#3a3f55")

	var _sk: Skeleton3D
	var _teile: Array
	var _ecken: PackedVector3Array
	var _farben: PackedColorArray
	var _knochen: PackedInt32Array
	var _gewichte: PackedFloat32Array
	var _reihen: PackedInt32Array
	var _licht: PackedVector2Array
	var _je := 4
	var _namen := {}
	var _haut: Color
	var _unterhose: Color
	var _torso := {}
	var _neu := {"v": PackedVector3Array(), "n": PackedVector3Array(), "c": PackedColorArray(), "b": PackedInt32Array(), "w": PackedFloat32Array(), "uv": PackedVector2Array()}

	func _init(sk: Skeleton3D, haut_: Skin, teile: Array, unterhose: Color) -> void:
		_sk = sk
		_teile = teile
		_unterhose = unterhose.srgb_to_linear()
		_ecken = teile[Mesh.ARRAY_VERTEX]
		_farben = teile[Mesh.ARRAY_COLOR]
		_knochen = teile[Mesh.ARRAY_BONES]
		_gewichte = teile[Mesh.ARRAY_WEIGHTS]
		_je = _knochen.size() / _ecken.size()
		_licht = teile[Mesh.ARRAY_TEX_UV] if teile[Mesh.ARRAY_TEX_UV] else PackedVector2Array()
		_reihen = teile[Mesh.ARRAY_INDEX] if teile[Mesh.ARRAY_INDEX] else PackedInt32Array(range(_ecken.size()))
		for i in haut_.get_bind_count():
			_namen[i] = String(haut_.get_bind_name(i)) if not String(haut_.get_bind_name(i)).is_empty() else sk.get_bone_name(haut_.get_bind_bone(i))

	## Der Knochen, an dem die Ecke am stärksten hängt
	func _teil(i: int) -> String:
		var bester := i * _je
		for k in range(1, _je):
			if _gewichte[i * _je + k] > _gewichte[bester]:
				bester = i * _je + k
		return (_namen[_knochen[bester]] as String).trim_prefix("Left").trim_prefix("Right")

	static func _wort(c: Color) -> String:
		return c.linear_to_srgb().to_html(true)

	static func _haeufigste(zahl: Dictionary) -> String:
		var bester := ""
		for k: String in zahl:
			if bester.is_empty() or zahl[k] > zahl[bester]:
				bester = k
		return bester

	func finde_hose() -> bool:
		var hand := {}
		var bein := {}
		for i in range(0, _reihen.size(), 3):
			var e := _reihen[i]
			var teil := _teil(e)
			var w := _wort(_farben[e])
			var gross := (_ecken[_reihen[i + 1]] - _ecken[e]).cross(_ecken[_reihen[i + 2]] - _ecken[e]).length()
			match teil:
				"Hand": hand[w] = hand.get(w, 0.0) + gross
				"UpperLeg", "LowerLeg": bein[w] = bein.get(w, 0.0) + gross
				"Chest", "UpperChest", "Spine", "Shoulder", "UpperArm": _torso[w] = true
		_haut = Color.html(_haeufigste(hand)).srgb_to_linear() if not hand.is_empty() else HAUT.srgb_to_linear()
		bein.erase(_wort(_haut))
		if bein.is_empty():
			return false
		hosenfarbe = Color.html(_haeufigste(bein))
		hosenfarbe.a = 1.0
		return true

	func male(rock: bool) -> Array:
		var hautwort := _wort(_haut)
		var ansatz := _beinansatz() if rock else 0.0
		for i in range(0, _reihen.size(), 3):
			var e := [_reihen[i], _reihen[i + 1], _reihen[i + 2]]
			var teile := e.map(_teil)
			var bein: bool = teile.all(func(t: String) -> bool: return t in ["UpperLeg", "LowerLeg", "Hips"])
			var huefte: bool = teile.all(func(t: String) -> bool: return t == "Hips")
			var w := _wort(_farben[e[0]])
			var hoch: float = maxf(_ecken[e[0]].y, maxf(_ecken[e[1]].y, _ecken[e[2]].y))
			if rock and bein and w == hautwort and hoch > ansatz + 0.02:
				continue  # Reste unter dem Rock, das ganze Bein fängt erst darunter an
			if not bein or w == hautwort or huefte and (_torso.has(w) or rock and w != _wort(hosenfarbe.srgb_to_linear())) or hoch < 0.30 and _farben[e[0]].a > 0.5 and w != _wort(hosenfarbe.srgb_to_linear()) and _strumpf(e):
				_dreieck(e.map(_punkt), Color.TRANSPARENT)
			elif rock:
				# Vom Rock bleibt nur der Bund, die Hosenbeine kommen neu dazu
				_schneide(e.map(_punkt), 0.80, _unterhose, Color.TRANSPARENT, false)
			else:
				_schneide(e.map(_punkt), SAUM, _unterhose, _haut, true)
		if rock:
			for s: String in ["Left", "Right"]:
				_hosenbein(s)
		_bemustere()
		var teile_neu := []
		teile_neu.resize(Mesh.ARRAY_MAX)
		teile_neu[Mesh.ARRAY_VERTEX] = _neu.v
		teile_neu[Mesh.ARRAY_NORMAL] = _neu.n
		teile_neu[Mesh.ARRAY_COLOR] = _neu.c
		teile_neu[Mesh.ARRAY_BONES] = _neu.b
		teile_neu[Mesh.ARRAY_WEIGHTS] = _neu.w
		teile_neu[Mesh.ARRAY_TEX_UV] = _neu.uv
		return teile_neu

	## Setzt acht bis zwölf Muster vorn, hinten und außen auf den Stoff
	func _bemustere() -> void:
		var nr := -1
		for i in FARBEN.size():
			if (FARBEN[i] as Color).srgb_to_linear().is_equal_approx(_unterhose):
				nr = i
		if nr < 0:
			return
		var stoff := []
		for i in range(0, _neu.v.size(), 3):
			if _neu.c[i].is_equal_approx(_unterhose):
				var m: Vector3 = (_neu.v[i] + _neu.v[i + 1] + _neu.v[i + 2]) / 3.0
				var n: Vector3 = _neu.n[i]
				# Innen an den Beinen, oben und unten sieht man nichts
				if absf(n.y) < 0.6 and (absf(m.x) > 0.045 or m.y > 0.84) and n.x * m.x > -0.02:
					stoff.append([m, n, i, sin(i * 12.9898) * 43758.5453 - floorf(sin(i * 12.9898) * 43758.5453)])
		stoff.sort_custom(func(a: Array, b: Array) -> bool: return a[3] < b[3])
		var orte: Array[Vector3] = []
		for s: Array in stoff:
			var m: Vector3 = s[0]
			if orte.size() >= 12:
				break
			if orte.any(func(o: Vector3) -> bool: return o.distance_to(m) < MUSTER_ABSTAND):
				continue
			orte.append(m)
			var n: Vector3 = s[1]
			var quer := Vector3.UP.cross(n).normalized().rotated(n, (s[3] * 40.0 - floorf(s[3] * 40.0) - 0.5) * 0.9)
			var hoch := n.cross(quer)
			for form: Array in MUSTER[nr]:
				var ecken := (form[1] as Array).map(func(p: Vector2) -> Dictionary:
					return {"v": m + n * MUSTER_HOCH + (quer * p.x + hoch * p.y) * MUSTER_GROSS, "c": _unterhose, "b": _neu.b.slice(s[2] * _je, (s[2] + 1) * _je), "w": _neu.w.slice(s[2] * _je, (s[2] + 1) * _je)})
				for k in range(1, ecken.size() - 1):
					var ton := Color(form[0]).srgb_to_linear()
					var d: Vector3 = (ecken[k + 1].v - ecken[0].v).cross(ecken[k].v - ecken[0].v)
					_dreieck([ecken[0], ecken[k], ecken[k + 1]] if d.dot(n) > 0.0 else [ecken[0], ecken[k + 1], ecken[k]], ton)

	## Strümpfe liegen am Bein an und sind keine Hose, erkennbar an einer anderen Farbe
	func _strumpf(e: Array) -> bool:
		return absf(_farben[e[0]].get_luminance() - hosenfarbe.srgb_to_linear().get_luminance()) > 0.02

	func _punkt(i: int) -> Dictionary:
		return {"v": _ecken[i], "c": _farben[i], "b": _knochen.slice(i * _je, (i + 1) * _je), "w": _gewichte.slice(i * _je, (i + 1) * _je), "uv": _licht[i] if i < _licht.size() else Vector2.ZERO}

	## Farbe mit Alpha 0 heißt: so lassen, wie sie ist
	func _dreieck(p: Array, farbe: Color) -> void:
		var n: Vector3 = (p[2].v - p[0].v).cross(p[1].v - p[0].v).normalized()
		if n.length() < 0.5:
			return
		for q: Dictionary in p:
			_neu.v.append(q.v)
			_neu.n.append(n)
			_neu.c.append(q.c if farbe.a <= 0.0 else farbe)
			_neu.b.append_array(q.b)
			_neu.w.append_array(q.w)
			_neu.uv.append(q.get("uv", Vector2.ZERO))

	## Oberhalb der Kante eine Farbe, darunter die andere oder gar nichts
	func _schneide(p: Array, kante: float, oben: Color, unten: Color, behalten: bool) -> void:
		var drueber := p.filter(func(q: Dictionary) -> bool: return q.v.y >= kante)
		if drueber.size() == 3:
			_dreieck(p, oben)
			return
		if drueber.is_empty():
			if behalten:
				_dreieck(p.map(_schmaler), unten)
			return
		while (p[0].v.y >= kante) == (p[1].v.y >= kante) or (p[0].v.y >= kante) == (p[2].v.y >= kante):
			p = [p[1], p[2], p[0]]
		# p[0] liegt allein auf seiner Seite
		var a := _zwischen(p[0], p[1], kante)
		var b := _zwischen(p[0], p[2], kante)
		var spitze := [p[0], a, b]
		var stumpf := [[a, p[1], p[2]], [a, p[2], b]]
		if p[0].v.y >= kante:
			_dreieck(spitze, oben)
			if behalten:
				for t: Array in stumpf:
					_dreieck(t.map(_schmaler), unten)
		else:
			for t: Array in stumpf:
				_dreieck(t, oben)
			if behalten:
				_dreieck(spitze.map(_schmaler), unten)

	func _zwischen(p: Dictionary, q: Dictionary, kante: float) -> Dictionary:
		var t: float = inverse_lerp(p.v.y, q.v.y, kante)
		var naeher := p if t < 0.5 else q
		return {"v": p.v.lerp(q.v, t), "c": p.c, "b": naeher.b, "w": naeher.w, "uv": p.get("uv", Vector2.ZERO)}

	## Das Bein ist schlanker als das Hosenbein
	func _schmaler(q: Dictionary) -> Dictionary:
		var m := _achse("Left" if q.v.x > 0.0 else "Right", q.v.y)
		var neu := q.duplicate()
		neu.v = Vector3(lerpf(m.x, q.v.x, 0.78), q.v.y, lerpf(m.z, q.v.z, 0.78))
		return neu

	func _achse(s: String, y: float) -> Vector3:
		var o := _sk.get_bone_global_rest(_sk.find_bone(s + "UpperLeg")).origin
		var k := _sk.get_bone_global_rest(_sk.find_bone(s + "LowerLeg")).origin
		var f := _sk.get_bone_global_rest(_sk.find_bone(s + "Foot")).origin
		return o.lerp(k, clampf(inverse_lerp(o.y, k.y, y), 0.0, 1.0)) if y > k.y else k.lerp(f, clampf(inverse_lerp(k.y, f.y, y), 0.0, 1.0))

	## Unter dem Rock hat das Modell keine Oberschenkel, darum entstehen Hosenbein und Bein hier neu.
	func _hosenbein(s: String) -> void:
		var gewichte := PackedFloat32Array()
		gewichte.resize(_je)
		gewichte[0] = 1.0
		var ansatz := _beinansatz()
		var ringe := [[0.88, 0.086, _unterhose], [0.78, 0.092, _unterhose], [0.60, 0.088, _unterhose], [0.61, 0.074, _haut]]
		var knie := _sk.get_bone_global_rest(_sk.find_bone(s + "LowerLeg")).origin.y
		if ansatz < 0.58:
			if ansatz < knie:
				ringe.append([knie, 0.060, _haut])
			ringe.append([ansatz - 0.03, 0.052, _haut])
		for r in ringe.size() - 1:
			var ton: Color = _unterhose if r < 2 else _haut
			for i in 10:
				var p := []
				for q: Array in [[r, i], [r, i + 1], [r + 1, i], [r + 1, i + 1]]:
					var w: float = TAU * q[1] / 10.0
					var y: float = ringe[q[0]][0]
					var m := _achse(s, y)
					var gross: float = ringe[q[0]][1]
					var knochen := PackedInt32Array()
					knochen.resize(_je)
					knochen[0] = _bindung(s + ("UpperLeg" if y > knie - 0.01 else "LowerLeg"))
					p.append({"v": Vector3(m.x + cos(w) * gross * 0.94, y, m.z + sin(w) * gross * 1.1), "c": ton, "b": knochen, "w": gewichte})
				_dreieck([p[0], p[1], p[2]], ton)
				_dreieck([p[1], p[3], p[2]], ton)

	func _bindung(name_: String) -> int:
		for i: int in _namen:
			if _namen[i] == name_:
				return i
		return 0

	## Höhe, in der die Beine unter dem Rock ganz herum gehen. Weiter oben fehlen Flächen, die der Rock immer verdeckt.
	func _beinansatz() -> float:
		var ringe := {}
		for i in range(0, _reihen.size(), 3):
			var e := [_reihen[i], _reihen[i + 1], _reihen[i + 2]]
			if e.all(func(n: int) -> bool: return _teil(n) in ["LowerLeg", "UpperLeg"]) and _wort(_farben[e[0]]) == _wort(_haut):
				var hoch := snappedf(maxf(_ecken[e[0]].y, maxf(_ecken[e[1]].y, _ecken[e[2]].y)), 0.005)
				ringe[hoch] = ringe.get(hoch, 0) + 1
		var ganz := ringe.keys().filter(func(h: float) -> bool: return ringe[h] >= 24)
		return ganz.max() if not ganz.is_empty() else 0.0
