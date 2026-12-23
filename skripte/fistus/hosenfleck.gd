class_name Hosenfleck
## Schneidet den nassen Fleck in das Netz von Fistus' Hose. Maße in Metern am stehenden Modell.

## Oberkante der Bänder: [Höhe, Innenkante am Bein, Breite, ab welchem Wert die Fläche nass ist]
const SCHRITT := [0.86, 0.0, 0.11, 0.05]
const KNIE := [0.48, 0.036, 0.12, 0.5]
const SAUM := [0.05, 0.052, 0.06, 1.0]
const OBEN := 0.93
const RAND := 0.015
const BAENDER := 14
## So weit springt der eckige Rand vor und zurück
const ZACKE := 0.006
const TROCKEN := 2.0


## Baut die Fläche aus einzelnen Dreiecken neu auf. In ARRAY_TEX_UV steht danach je Ecke (Schwelle, Rand).
static func schneide(teile: Array, haut: Skin) -> Array:
	var ecken: PackedVector3Array = teile[Mesh.ARRAY_VERTEX]
	if haut == null or teile[Mesh.ARRAY_COLOR] == null or teile[Mesh.ARRAY_BONES] == null:
		return teile
	var farben: PackedColorArray = teile[Mesh.ARRAY_COLOR]
	var normalen: PackedVector3Array = teile[Mesh.ARRAY_NORMAL]
	var knochen: PackedInt32Array = teile[Mesh.ARRAY_BONES]
	var gewichte: PackedFloat32Array = teile[Mesh.ARRAY_WEIGHTS]
	var je := knochen.size() / ecken.size()
	var reihen: PackedInt32Array = teile[Mesh.ARRAY_INDEX] if teile[Mesh.ARRAY_INDEX] else PackedInt32Array(range(ecken.size()))
	var neu := {"v": PackedVector3Array(), "n": PackedVector3Array(), "c": PackedColorArray(), "b": PackedInt32Array(), "w": PackedFloat32Array(), "uv": PackedVector2Array()}
	for i in range(0, reihen.size(), 3):
		var p := []
		for e in 3:
			var k := reihen[i + e]
			p.append({"v": ecken[k], "n": normalen[k], "c": farben[k], "b": knochen.slice(k * je, (k + 1) * je), "w": gewichte.slice(k * je, (k + 1) * je)})
		if not Flecken.gleich(Flecken.HOSE, farben[reihen[i]]):
			_male(neu, p, Vector2(TROCKEN, 0))
			continue
		# Erst links und rechts trennen, dann in Bänder
		for seite: float in [1.0, -1.0]:
			var rest := _teile(p, func(q: Dictionary) -> float: return q.v.x * seite)[0] as Array
			var hoch := OBEN + RAND
			for b in BAENDER + 1:
				if rest.is_empty():
					break
				# Das oberste Band ist nur der Rand über dem Schritt
				var tief := OBEN if b == 0 else OBEN - (OBEN - SAUM[0]) * b / BAENDER
				if b == 0:
					var drueber := _teile(rest, func(q: Dictionary) -> float: return q.v.y - hoch)
					_male(neu, drueber[0], Vector2(TROCKEN, 0))
					rest = drueber[1]
				var schnitt := _teile(rest, func(q: Dictionary) -> float: return q.v.y - tief)
				rest = schnitt[1]
				_band(neu, schnitt[0], seite, hoch, tief, b)
				hoch = tief
			_male(neu, rest, Vector2(TROCKEN, 0))
	var fertig := []
	fertig.resize(Mesh.ARRAY_MAX)
	fertig[Mesh.ARRAY_VERTEX] = neu.v
	fertig[Mesh.ARRAY_NORMAL] = neu.n
	fertig[Mesh.ARRAY_COLOR] = neu.c
	fertig[Mesh.ARRAY_BONES] = neu.b
	fertig[Mesh.ARRAY_WEIGHTS] = neu.w
	fertig[Mesh.ARRAY_TEX_UV] = neu.uv
	return fertig


static func _band(neu: Dictionary, p: Array, seite: float, hoch: float, tief: float, b: int) -> void:
	if p.is_empty():
		return
	var ab := schwelle((hoch + tief) / 2.0)
	var kante := func(y: float) -> float:
		var zacke_oben := ZACKE if b % 2 == 0 else -ZACKE
		return aussen(y) + lerpf(-zacke_oben, zacke_oben, inverse_lerp(tief, hoch, y))
	var innen := _teile(p, func(q: Dictionary) -> float: return kante.call(q.v.y) - q.v.x * seite)
	_male(neu, innen[0], Vector2(ab, 1.0 if b == 0 else 0.0))
	var rand := _teile(innen[1], func(q: Dictionary) -> float: return kante.call(q.v.y) + RAND - q.v.x * seite)
	_male(neu, rand[0], Vector2(ab, 1.0))
	_male(neu, rand[1], Vector2(TROCKEN, 0))


## Äußere Grenze des Flecks in dieser Höhe, gemessen von der Körpermitte
static func aussen(y: float) -> float:
	return _an(y, 1) + _an(y, 2)


## Ab diesem Wert von „nass" ist die Höhe erreicht
static func schwelle(y: float) -> float:
	return _an(y, 3)


static func _an(y: float, spalte: int) -> float:
	if y >= KNIE[0]:
		return lerpf(KNIE[spalte], SCHRITT[spalte], clampf(inverse_lerp(KNIE[0], SCHRITT[0], y), 0.0, 1.0))
	return lerpf(SAUM[spalte], KNIE[spalte], clampf(inverse_lerp(SAUM[0], KNIE[0], y), 0.0, 1.0))


## Teilt ein Vieleck: [wo mass >= 0 ist, der Rest]
static func _teile(p: Array, mass: Callable) -> Array:
	var ja := []
	var nein := []
	for i in p.size():
		var a: Dictionary = p[i]
		var b: Dictionary = p[(i + 1) % p.size()]
		var ma: float = mass.call(a)
		var mb: float = mass.call(b)
		if ma >= 0.0:
			ja.append(a)
		if ma <= 0.0:
			nein.append(a)
		if ma * mb < 0.0:
			var z := _zwischen(a, b, ma / (ma - mb))
			ja.append(z)
			nein.append(z)
	return [ja if ja.size() > 2 else [], nein if nein.size() > 2 else []]


## Die Gewichte werden mitgemischt, sonst risse das Netz am gebeugten Knie auf
static func _zwischen(a: Dictionary, b: Dictionary, t: float) -> Dictionary:
	var summe := {}
	for q: Array in [[a, 1.0 - t], [b, t]]:
		for i in q[0].b.size():
			if q[0].w[i] > 0.0:
				summe[q[0].b[i]] = summe.get(q[0].b[i], 0.0) + q[0].w[i] * q[1]
	var namen := summe.keys()
	namen.sort_custom(func(x: int, y: int) -> bool: return summe[x] > summe[y])
	var knochen := PackedInt32Array()
	var gewichte := PackedFloat32Array()
	knochen.resize(a.b.size())
	gewichte.resize(a.b.size())
	var ganz := 0.0
	for i in mini(namen.size(), knochen.size()):
		ganz += summe[namen[i]]
	for i in mini(namen.size(), knochen.size()):
		knochen[i] = namen[i]
		gewichte[i] = summe[namen[i]] / ganz
	return {"v": a.v.lerp(b.v, t), "n": a.n.lerp(b.n, t).normalized(), "c": a.c, "b": knochen, "w": gewichte}


static func _male(neu: Dictionary, p: Array, uv: Vector2) -> void:
	for i in range(1, p.size() - 1):
		for q: Dictionary in [p[0], p[i], p[i + 1]]:
			neu.v.append(q.v)
			neu.n.append(q.n)
			neu.c.append(q.c)
			neu.b.append_array(q.b)
			neu.w.append_array(q.w)
			neu.uv.append(uv)
