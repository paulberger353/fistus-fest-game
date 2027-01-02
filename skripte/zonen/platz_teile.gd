class_name PlatzTeile
## Beschläge für die Vorlagen aus strasse.glb: Häuser, Wagen, Laternen, Zäune, Bänke, Büsche. Gebaut wird im Maß der Vorlage.
## Was auf einer Fläche sitzen soll, wird mit einem Strahl auf ihr Netz geworfen, damit nichts schwebt.

const GLAS := Color("#02040a")


static func baue(k: Kulisse, name_: String) -> void:
	if name_.begins_with("haus_"):
		_haus(k, name_)
		return
	match name_:
		"laterne": _laterne(k)
		"gitterzaun": _gitterzaun(k)
		"bretterzaun": _bretterzaun(k)
		"bank": _bank(k)
		"busch", "busch_breit": _busch(k, name_)
		"blumenkasten": _blumenkasten(k)
		"betonsperre": _betonsperre(k)
		"palette": _palette(k)
		"hydrant": _hydrant(k)
		"halteverbot": _halteverbot(k)
		"sack": Feinbau.muellsack(k, Vector3.ZERO, 0.31)
		"karton": Feinbau.karton(k, Vector3.ZERO, Vector3(0.6, 0.45, 0.42))
		"klima": Feinbau.klimageraet(k, Vector2.ZERO, Color("#a4a8b0"), 1.6)


static func _r(k: Kulisse, a: float, b: float) -> float:
	return k.zufall.randf_range(a, b)


## Lage auf dem Netz: Ursprung am Treffer, z nach außen. Leer, wenn der Strahl vorbeigeht.
static func _treffer(t: TriangleMesh, von: Vector3, hin: Vector3) -> Dictionary:
	var h := t.intersect_ray(von, hin)
	if h.is_empty():
		return {}
	var n: Vector3 = h.normal if h.normal.dot(hin) < 0.0 else -h.normal
	var x := Vector3.UP.cross(n)
	x = x.normalized() if x.length() > 0.05 else Vector3.RIGHT
	return {"ort": h.position, "n": n, "lage": Transform3D(Basis(x, n.cross(x), n), h.position)}


# --- Häuser -------------------------------------------------------------------

## Fenster der Vorderseite als Rechtecke, dazu ob Licht brennt. Glas erkennt man an der Farbe.
static func _fenster_von(netz: Mesh) -> Array:
	var liste := []
	for s in netz.get_surface_count():
		var a := netz.surface_get_arrays(s)
		var p: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
		var c: PackedColorArray = a[Mesh.ARRAY_COLOR]
		var e: PackedInt32Array = a[Mesh.ARRAY_INDEX]
		for i in range(0, e.size(), 3):
			var u := p[e[i]]
			var v := p[e[i + 1]]
			var w := p[e[i + 2]]
			if (w - u).cross(v - u).normalized().z < 0.9 or s == 0 and absf(c[e[i]].b - GLAS.b) + absf(c[e[i]].r - GLAS.r) > 0.012:
				continue
			var r := Rect2(Vector2(u.x, u.y), Vector2.ZERO).expand(Vector2(v.x, v.y)).expand(Vector2(w.x, w.y))
			liste.append([r, s > 0, u.z])
	# Scheiben desselben Fensters liegen höchstens eine Sprosse auseinander
	var neu := true
	while neu:
		neu = false
		for i in range(liste.size() - 1, 0, -1):
			for j in i:
				if (liste[i][0] as Rect2).grow(0.09).intersects(liste[j][0]):
					liste[j] = [liste[j][0].merge(liste[i][0]), liste[j][1] or liste[i][1], maxf(liste[j][2], liste[i][2])]
					liste.remove_at(i)
					neu = true
					break
	return liste.filter(func(f: Array) -> bool: return f[0].size.x > 0.3 and f[0].size.x < 1.1 and f[0].size.y > 0.5 and f[0].size.y < 1.6)


## Wandfarbe: der Ton mit der größten Fläche nach vorn
static func _wandton(netz: Mesh) -> Color:
	var je := {}
	var a := netz.surface_get_arrays(0)
	var p: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
	var c: PackedColorArray = a[Mesh.ARRAY_COLOR]
	var e: PackedInt32Array = a[Mesh.ARRAY_INDEX]
	for i in range(0, e.size(), 3):
		var n := (p[e[i + 2]] - p[e[i]]).cross(p[e[i + 1]] - p[e[i]])
		if n.normalized().z > 0.9:
			je[c[e[i]]] = je.get(c[e[i]], 0.0) + n.length()
	var bester := Color.GRAY
	for t: Color in je:
		if je[t] > je.get(bester, 0.0):
			bester = t
	return bester.linear_to_srgb()


static func _haus(k: Kulisse, name_: String) -> void:
	var netz: Mesh = Sache.hole_netz(name_).mesh
	var t := netz.generate_triangle_mesh()
	var box := netz.get_aabb()
	var ton := _wandton(netz)
	var stein := ton.lerp(Color("#b8b0b4"), 0.5)
	var hoch := box.end.y
	var tief := func(x: float, y: float) -> float:
		var h := t.intersect_ray(Vector3(x, y, box.end.z + 4.0), Vector3.FORWARD)
		return -INF if h.is_empty() else h.position.z
	# Freie glatte Wand der Größe g um p? Gibt ihre Tiefe zurück, sonst -INF
	var frei := func(p: Vector2, g: Vector2) -> float:
		var z: float = tief.call(p.x, p.y)
		for e: Vector2 in [Vector2(-1, -1), Vector2(0, -1), Vector2(1, -1), Vector2(1, 0), Vector2(1, 1), Vector2(0, 1), Vector2(-1, 1), Vector2(-1, 0)]:
			if absf(tief.call(p.x + e.x * g.x / 2.0, p.y + e.y * g.y / 2.0) - z) > 0.004:
				return -INF
		return z
	var auf := func(p: Vector2, z: float, macht: Callable) -> void: Feinbau.an(k, Transform3D(Basis.IDENTITY, Vector3(p.x, p.y, z)), macht)
	var belegt: Array[Rect2] = []
	# Fenster: Bank auf Konsolen, Laibungssteine, Läden oder Blumenkasten, drinnen Vorhang und Topf
	var nr := 0
	for f: Array in _fenster_von(netz):
		var r: Rect2 = f[0]
		var m := r.get_center()
		var g := r.size
		var glas: float = f[2]
		nr += 1
		var wand: float = maxf(tief.call(m.x, r.position.y - 0.42), glas + 0.03)
		if wand > glas + 0.25:
			wand = glas + 0.06
		belegt.append(r.grow(0.35))
		auf.call(m, wand, func() -> void:
			for i in 4:
				k.quader(Vector3((i - 1.5) * (g.x + 0.34) / 4.0, -g.y / 2.0 - 0.17, 0.09), Vector3((g.x + 0.34) / 4.0 - 0.01, 0.065, 0.2), k.schwanke(stein, 0.12), 0.012)
			for s: float in [-1.0, 1.0]:
				k.quader(Vector3(s * g.x * 0.42, -g.y / 2.0 - 0.3, 0.05), Vector3(0.08, 0.14, 0.1), stein.darkened(0.2), 0.02)
				k.schliere(Vector2(s * (g.x / 2.0 + 0.1), -g.y / 2.0 - 0.18), 0.03, _r(k, 0.2, 0.55), 0.004, ton.darkened(0.45))
			# Schlussstein und Kämpfer
			if tief.call(m.x, r.end.y + 0.24) < wand + 0.02:
				for i in 5:
					Feinbau.an(k, Feinbau.dreh_z((i - 2) * -7.0, Vector3((i - 2) * g.x * 0.235, g.y / 2.0 + 0.1 - absf(i - 2) * 0.012, 0)), func() -> void:
						k.quader(Vector3(0, 0, 0.035), Vector3(g.x * 0.225, 0.2 if i == 2 else 0.15, 0.09 if i == 2 else 0.07), k.schwanke(stein, 0.12), 0.012))
			var laden: bool = nr % 3 != 0 and tief.call(m.x - g.x * 0.5 - 0.34, m.y) > glas - 0.05 and tief.call(m.x + g.x * 0.5 + 0.34, m.y) > glas - 0.05
			if laden:
				var lt := ton.lerp([Color("#3f6a5a"), Color("#8a4a3a"), Color("#4a5a7a")][name_.length() % 3], 0.75)
				for s: float in [-1.0, 1.0]:
					Feinbau.an(k, Feinbau.dreh_z(-4.0 if nr % 5 == 1 and s > 0.0 else 0.0, Vector3(s * (g.x / 2.0 + 0.27), 0, 0.03)), func() -> void:
						k.quader(Vector3(0, -g.y / 2.0, 0), Vector3(0.36, g.y, 0.03), lt.darkened(0.25))
						for x: float in [-0.155, 0.155]:
							k.quader(Vector3(x, -g.y / 2.0, 0.02), Vector3(0.045, g.y, 0.03), lt, 0.005)
						for i in 9:
							Feinbau.an(k, Transform3D(Basis(Vector3.RIGHT, 0.5), Vector3(0, -g.y * 0.43 + i * g.y * 0.107, 0.022)), func() -> void:
								k.quader(Vector3.ZERO, Vector3(0.27, 0.012, 0.055), k.schwanke(lt.lightened(0.1), 0.1)))
						for y: float in [-0.36, 0.36]:
							k.quader(Vector3(-s * 0.17, y * g.y, 0.03), Vector3(0.08, 0.035, 0.02), Feinbau.EISEN))
			if nr % 4 == 1:
				k.quader(Vector3(0, -g.y / 2.0 - 0.105, 0.17), Vector3(g.x + 0.1, 0.15, 0.16), Color("#8a4a34"), 0.015)
				for i in 9:
					var o := Vector3((i - 4) * g.x * 0.125, -g.y / 2.0 + 0.04, 0.17)
					Feinbau.grasbueschel(k, o, 0.2, Color("#4f7a3e"), 5)
					k.drehteil(o + Vector3(_r(k, -0.03, 0.03), _r(k, 0.08, 0.17), 0.03), [[0.0, 0.015], [0.015, 0.045], [0.035, 0.02]], Feinbau.eine(k, [Color("#e0508a"), Color("#f0c84a"), Color("#e87848"), Color("#e8e0f0")]), 6))
		# Drinnen: Vorhang, Lampe oder jemand, der zuschaut
		auf.call(m, glas + 0.004, func() -> void:
			if f[1]:
				for s: float in [-1.0, 1.0]:
					if (nr + int(s)) % 3:
						k.vieleck(PackedVector2Array([Vector2(s * g.x * 0.49, -g.y * 0.48), Vector2(s * g.x * 0.49, g.y * 0.49), Vector2(s * g.x * 0.12, g.y * 0.49), Vector2(s * g.x * 0.3, -g.y * 0.1), Vector2(s * g.x * 0.34, -g.y * 0.48)]), 0.0, Color("#a04a5a").lerp(Color("#6a5a8a"), k.zufall.randf()))
				if nr % 3 == 0:
					k.klecks(Vector2(g.x * 0.08, -g.y * 0.02), Vector2(0.09, 0.11), 0.002, Color("#2a2030"), 9)
					k.vieleck(PackedVector2Array([Vector2(-g.x * 0.22, -g.y * 0.48), Vector2(g.x * 0.38, -g.y * 0.48), Vector2(g.x * 0.28, -g.y * 0.16), Vector2(-g.x * 0.12, -g.y * 0.16)]), 0.002, Color("#2a2030"))
			else:
				k.vieleck(PackedVector2Array([Vector2(-g.x * 0.4, -g.y * 0.42), Vector2(-g.x * 0.2, -g.y * 0.42), Vector2(g.x * 0.3, g.y * 0.42), Vector2(g.x * 0.1, g.y * 0.42)]), 0.0, Color("#26304a")))
	# Tür: Lampe, Klingeln, Briefkästen, Zettel. Gesucht wird rechts und links der Mitte die erste glatte Stelle
	for s: float in [-1.0, 1.0]:
		var x := 0.55
		while x < box.size.x / 2.0 - 0.3:
			var p := Vector2(s * x, 1.5)
			var z: float = frei.call(p, Vector2(0.34, 0.6))
			if z > -INF and not belegt.any(func(r: Rect2) -> bool: return r.grow(-0.3).has_point(p)):
				auf.call(Vector2(p.x, 0.0), z, func() -> void:
					if s > 0.0:
						Feinbau.klingelschild(k, Vector2(0, 1.5), 6, 1)
						Feinbau.aufkleber(k, Vector2(0.02, 1.1), 0.1)
					else:
						Feinbau.schaltkasten(k, Vector2(0, 1.5), Vector2(0.3, 0.45)))
				belegt.append(Rect2(p - Vector2(0.3, 0.5), Vector2(0.6, 1.0)))
				var l: float = tief.call(p.x, 2.45)
				if l > -INF:
					auf.call(Vector2(p.x, 2.45), l, func() -> void: Feinbau.wandlampe(k, Vector2.ZERO, Color("#ffca80"), true, 1.2))
				break
			x += 0.12
	# Abgeplatzter Putz mit Ziegeln, dazu Schollen, Risse und Leim
	var suche := int(box.size.x * hoch * 2.4)
	for i in suche:
		var p := Vector2(_r(k, box.position.x + 0.3, box.end.x - 0.3), _r(k, 0.7, hoch - 0.7))
		if belegt.any(func(r: Rect2) -> bool: return r.has_point(p)):
			continue
		var g := Vector2(_r(k, 0.4, 0.95), _r(k, 0.3, 0.7))
		var z: float = frei.call(p, g * 1.25)
		if z == -INF:
			continue
		var fleck := func() -> void:
			match i % 6:
				0, 1:
					k.klecks(Vector2.ZERO, g * 0.56, 0.004, ton.lightened(0.18), 11)
					k.klecks(Vector2.ZERO, g * 0.5, 0.006, Color("#3a2428"), 11)
					var n := Vector2i(int(g.x / 0.2), int(g.y / 0.085))
					for a in n.x:
						for b in n.y:
							var q := Vector2((a + 0.5 + (0.5 if b % 2 else 0.0)) / n.x - 0.5, (b + 0.5) / n.y - 0.5)
							if q.length() < _r(k, 0.36, 0.5):
								k._stein(q * g - Vector2(0.092, 0.034), q * g + Vector2(0.092, 0.034), _r(k, 0.012, 0.035), k.schwanke(Color("#8a4b3a"), 0.18))
				2, 3:
					k.klecks(Vector2(0.01, -0.016), g * 0.42, 0.003, ton.darkened(0.4), 9)
					k.klecks(Vector2.ZERO, g * 0.4, 0.005, k.schwanke(ton.lightened(0.05), 0.12), 9)
				4: Feinbau.riss(k, Vector2(0, g.y / 2.0), -1.6, g.y * 1.1, 0.014)
				5:
					for j in 3:
						k.schliere(Vector2(_r(k, -0.3, 0.3) * g.x, g.y * 0.5), 0.04, g.y * _r(k, 0.5, 1.2), 0.004 + j * 0.001, ton.darkened(0.3))
		auf.call(p, z, fleck)
		if i % 6 < 2:
			belegt.append(Rect2(p - g / 2.0, g))
	# Papier und Farbe am Fuß
	for i in int(box.size.x * 3.0):
		var p := Vector2(_r(k, box.position.x + 0.4, box.end.x - 0.4), _r(k, 1.1, 1.8))
		var z: float = frei.call(p, Vector2(0.6, 0.7))
		if z > -INF and not belegt.any(func(r: Rect2) -> bool: return r.has_point(p)):
			auf.call(p, z, func() -> void:
				if i % 2:
					Feinbau.plakatrest(k, Vector2.ZERO, Vector2(0.5, 0.65), 0.008)
				else:
					Feinbau.kritzel(k, Vector2.ZERO, 0.6, Feinbau.eine(k, [Color("#46d8c8"), Color("#ff6ac0"), Color("#e8c24a")]), 0.008))
			belegt.append(Rect2(p - Vector2(0.4, 0.4), Vector2(0.8, 0.8)))
	# Klimageräte und Schüsseln an den oberen Stockwerken
	var zahl := 0
	for i in 160:
		if zahl >= 2 + int(box.size.x / 5.0):
			break
		var p := Vector2(_r(k, box.position.x + 0.7, box.end.x - 0.7), _r(k, 2.9, minf(hoch - 1.2, 9.5)))
		var z: float = frei.call(p + Vector2(0, 0.15), Vector2(1.0, 1.0))
		if z > -INF and not belegt.any(func(r: Rect2) -> bool: return r.intersects(Rect2(p - Vector2(0.45, 0.4), Vector2(0.9, 0.8)))):
			zahl += 1
			belegt.append(Rect2(p - Vector2(0.6, 0.8), Vector2(1.2, 1.7)))
			auf.call(p, z, func() -> void: Feinbau.klimageraet(k, Vector2.ZERO, Color("#a09c98"), 1.1))
	# Fallrohr, Kabel über die Gesimse, Dachrinne
	var rohr_x := box.end.x - 0.5
	var vorn := -INF
	for i in 30:
		vorn = maxf(vorn, tief.call(rohr_x, 0.3 + i * (hoch - 0.9) / 30.0))
	var wand_z: float = tief.call(rohr_x, hoch * 0.4)
	auf.call(Vector2(rohr_x, 0), wand_z - 0.01, func() -> void: Feinbau.fallrohr(k, 0.0, hoch - 0.5, ton.darkened(0.5).lerp(Color("#6a5a4a"), 0.5), 0.05))
	var h2 := 3.0
	while h2 < hoch - 1.0:
		var punkte := []
		var x := box.position.x + 0.2
		while x < box.end.x - 0.1:
			var z: float = tief.call(x, h2)
			if z > -INF:
				punkte.append(Vector3(x, h2 + _r(k, -0.02, 0.02), z + 0.025))
			x += 0.75
		if punkte.size() > 2 and k.zufall.randf() < 0.75:
			Feinbau.kabel(k, punkte, 0.012, Color("#1a171e"), 0.02)
		h2 += _r(k, 2.2, 3.4)
	# Wäsche zwischen zwei Fenstern
	var mitte: float = tief.call(0.0, hoch * 0.55)
	if box.size.x > 3.0 and mitte > -INF:
		var y := hoch * 0.55 + 0.4
		var a := Vector3(-minf(box.size.x * 0.3, 2.2), y, mitte + 0.42)
		var b := Vector3(minf(box.size.x * 0.3, 2.2), y - 0.08, mitte + 0.42)
		for e: Vector3 in [a, b]:
			k.rohr(Vector3(e.x, e.y, mitte), e, 0.014, Feinbau.EISEN, 5)
		Feinbau.kabel(k, [a, b], 0.005, Color("#d8d4c8"), 0.05, false)
		for i in 6:
			var o := a.lerp(b, (i + 0.8) / 7.0) + Vector3(0, -0.12, 0)
			var wt: Color = Feinbau.eine(k, [Color("#d8d4e0"), Color("#c85a5a"), Color("#5a8ac0"), Color("#e0c060"), Color("#6aa88a")])
			Feinbau.an(k, Transform3D(Basis(Vector3.RIGHT, _r(k, -0.1, 0.1)), o), func() -> void:
				if i % 3 == 0:
					k.quader(Vector3(0, -0.46, 0), Vector3(0.3, 0.46, 0.02), wt, 0.0)
					for s: float in [-1.0, 1.0]:
						k.quader(Vector3(s * 0.2, -0.2, 0), Vector3(0.12, 0.17, 0.018), wt.darkened(0.08), 0.0)
				elif i % 3 == 1:
					for s: float in [-1.0, 1.0]:
						k.quader(Vector3(s * 0.075, -0.62, 0), Vector3(0.13, 0.62, 0.02), wt, 0.0)
				else:
					k.quader(Vector3(0, -0.5, 0), Vector3(0.36, 0.5, 0.012), wt, 0.0)
					k.quader(Vector3(0, -0.42, 0), Vector3(0.362, 0.06, 0.016), wt.lightened(0.3), 0.0)
				for s: float in [-0.1, 0.1]:
					k.quader(Vector3(s, -0.02, 0), Vector3(0.015, 0.06, 0.02), Color("#c8a060")))
	# Antennen und Schüssel auf dem Dach
	for i in 3:
		var o := Vector3(_r(k, -0.35, 0.35) * box.size.x, hoch - 0.3, box.end.z - _r(k, 1.0, 2.2))
		k.rohr(o, o + Vector3(0, 1.7, 0), 0.02, Feinbau.STAHL, 5)
		for j in 5:
			k.rohr(o + Vector3(-0.35 + j * 0.03, 1.0 + j * 0.15, 0), o + Vector3(0.35 - j * 0.03, 1.0 + j * 0.15, 0), 0.008, Feinbau.STAHL, 4)


# --- Wagen --------------------------------------------------------------------

## Räder, Leisten, Kühler, Nieten und Sitze hinter den Scheiben. Hängt sich an Strassenmoebel.autoteile
static func wagen(k: Kulisse, name_: String) -> void:
	var netz: Mesh = Sache.hole_netz(name_).mesh
	var t := netz.generate_triangle_mesh()
	var box := netz.get_aabb()
	var bus := name_ == "bus"
	var vorn := Vector3.LEFT if bus else Vector3.BACK
	var lang := box.size.x if bus else box.size.z
	var breit := box.size.z if bus else box.size.x
	var hoch := box.size.y
	var mitte := box.get_center() * Vector3(1, 0, 1)
	# l läuft nach vorn, seite ist +1 oder -1
	var wurf := func(s: float, l: float, y: float) -> Dictionary:
		var quer := vorn.cross(Vector3.UP) * s
		return _treffer(t, mitte + quer * 6.0 + vorn * l + Vector3.UP * y, -quer)
	# Räder: dort berührt das Netz den Boden
	var laengs: Array[float] = []
	for s in netz.get_surface_count():
		for p: Vector3 in netz.surface_get_arrays(s)[Mesh.ARRAY_VERTEX]:
			if p.y < 0.03:
				laengs.append((p - mitte).dot(vorn))
	laengs.sort()
	var raeder: Array[float] = []
	var gruppe: Array[float] = []
	for l: float in laengs + ([INF] as Array[float]):
		if not gruppe.is_empty() and l - gruppe[-1] > 0.35:
			raeder.append((gruppe[0] + gruppe[-1]) / 2.0)
			gruppe = []
		gruppe.append(l)
	for s: float in [-1.0, 1.0]:
		for l: float in raeder:
			var nabe: Dictionary = wurf.call(s, l, hoch * 0.17)
			if nabe.is_empty():
				continue
			var r := 0.2
			for i in 30:
				var h: Dictionary = wurf.call(s, l, 0.04 + i * 0.025)
				if h.is_empty() or absf((h.ort - nabe.ort).dot(nabe.n)) > 0.07:
					if i > 8:
						r = (0.04 + i * 0.025) / 2.0
						break
			r = clampf(r, 0.2, 0.48)
			var m: Vector3 = nabe.ort
			m.y = r
			var quer := vorn.cross(Vector3.UP) * s
			var x := Vector3.UP.cross(quer)
			Feinbau.an(k, Transform3D(Basis(x, Vector3.UP, quer) * Basis(Vector3.RIGHT, PI / 2.0), m + quer * 0.004), func() -> void:
				k.belag = Kulisse.METALL
				k.drehteil(Vector3.ZERO, [[0.0, r * 0.66], [0.014, r * 0.64], [0.02, r * 0.56]], Color("#9a9ea8"), 16)
				k.drehteil(Vector3(0, 0.02, 0), [[0.0, r * 0.5], [0.002, r * 0.5]], Color("#2a2a32"), 16)
				for i in 8:
					var v := Vector3(cos(TAU * i / 8.0), 0, sin(TAU * i / 8.0))
					k.rohr(v * r * 0.12 + Vector3(0, 0.026, 0), v * r * 0.56 + Vector3(0, 0.022, 0), 0.016, Color("#b8bcc8"), 4)
				k.drehteil(Vector3(0, 0.02, 0), [[0.0, r * 0.2], [0.03, r * 0.17], [0.04, r * 0.06]], Color("#c8ccd4"), 10)
				for i in 5:
					var v := Vector3(cos(TAU * i / 5.0), 0, sin(TAU * i / 5.0)) * r * 0.3
					k.drehteil(v + Vector3(0, 0.02, 0), [[0.0, 0.016], [0.016, 0.014]], Color("#5a5e66"), 6)
				k.belag = -1)
			# Radlauf
			for i in 11:
				var w := PI * i / 10.0
				var h: Dictionary = wurf.call(s, l + cos(w) * r * 1.24, r + sin(w) * r * 1.24)
				if not h.is_empty() and absf((h.ort - m).dot(quer)) < 0.16:
					Feinbau.an(k, Transform3D(Basis(x, Vector3.UP, quer), h.ort), func() -> void:
						k.lage = k.lage * Feinbau.dreh_z(rad_to_deg(w) * (1.0 if x.dot(vorn) > 0.0 else -1.0) + 90.0)
						k.quader(Vector3(0, -0.022, 0.0), Vector3(r * 0.42, 0.045, 0.03), Color("#1e1c24"), 0.006))
		# Zierleisten, Nieten, Tankdeckel, Beulen
		for y: float in ([0.36, 0.42, 0.62] if bus else [0.34]):
			var n := roundi(lang / 0.16)
			for i in n:
				var h: Dictionary = wurf.call(s, lang * ((i + 0.5) / n - 0.5) * 0.95, hoch * y)
				if h.is_empty() or absf(h.n.y) > 0.5 or absf(h.n.dot(vorn)) > 0.4:
					continue
				Feinbau.an(k, h.lage, func() -> void:
					if y == 0.62:
						k.drehteil(Vector3.ZERO, [[0.0, 0.012], [0.01, 0.007]], Color("#8a7a3a"), 6, Basis(Vector3.RIGHT, PI / 2.0))
					else:
						k.quader(Vector3(0, -0.015, 0.006), Vector3(lang / n, 0.03, 0.016), Color("#c8ccd4") if not bus else Color("#3a3a40"), 0.004))
		var deckel: Dictionary = wurf.call(s, -lang * 0.34, hoch * 0.46)
		if s > 0.0 and not deckel.is_empty():
			Feinbau.an(k, deckel.lage, func() -> void:
				k.drehteil(Vector3.ZERO, [[0.0, 0.085], [0.008, 0.08]], Color("#2a2830"), 12, Basis(Vector3.RIGHT, PI / 2.0))
				k.drehteil(Vector3(0, 0, 0.006), [[0.0, 0.07], [0.008, 0.066]], Color("#8a8e98"), 12, Basis(Vector3.RIGHT, PI / 2.0)))
		for i in (26 if bus else 14):
			var h: Dictionary = wurf.call(s, _r(k, -0.45, 0.45) * lang, _r(k, 0.24, 0.5) * hoch)
			if h.is_empty() or absf(h.n.y) > 0.4:
				continue
			var fleck := func() -> void:
				match i % 4:
					0: k.klecks(Vector2.ZERO, Vector2(_r(k, 0.03, 0.09), _r(k, 0.02, 0.06)), 0.005, Feinbau.ROST, 8)
					1: k.feld(Vector2.ZERO, Vector2(_r(k, 0.15, 0.5), 0.008), 0.004, Color("#c8c4c8"), _r(k, -12, 12))
					2: Feinbau.aufkleber(k, Vector2.ZERO, _r(k, 0.08, 0.14), 0.006)
					3: k.klecks(Vector2.ZERO, Vector2(_r(k, 0.05, 0.14), _r(k, 0.02, 0.05)), 0.004, Color("#4a3e3a"), 9)
			Feinbau.an(k, h.lage, fleck)
		# Hinter den Scheiben sitzt etwas: Lehnen, Kopfstützen, Lichtkante
		var scheiben := 12 if bus else 4
		for i in scheiben:
			var l := lang * ((0.88 * (i + 0.5) / scheiben - 0.46) if bus else (-0.16 + i * 0.1))
			for u in 3:
				var h: Dictionary = wurf.call(s, l + (u - 1) * 0.055, hoch * (0.71 if bus else 0.72))
				if h.is_empty() or absf(h.n.dot(vorn)) > 0.5:
					continue
				if (i + u) % 3 != 2:
					Feinbau.an(k, h.lage, func() -> void: k.vieleck(PackedVector2Array([Vector2(-0.02, -0.16), Vector2(0.015, -0.16), Vector2(0.075, 0.16), Vector2(0.04, 0.16)]), 0.005, Color("#a8d0e0") if not bus else Color("#3a4e70")))
	# Bug und Heck: Kühler, Ringe um die Leuchten, Stoßstange, Auspuff
	for richtung: Vector3 in [vorn, -vorn]:
		var quer := Vector3.UP.cross(richtung)
		var vorn_wurf := func(x: float, y: float) -> Dictionary: return _treffer(t, mitte + richtung * 12.0 + quer * x * breit + Vector3.UP * y * hoch, -richtung)
		for i in (13 if bus else 9):
			for j in (2 if bus else 1):
				var h: Dictionary = vorn_wurf.call((i - (6.0 if bus else 4.0)) * (0.045 if bus else 0.04), (0.24 + j * 0.05) if bus else 0.36)
				if not h.is_empty() and richtung == vorn:
					Feinbau.an(k, h.lage, func() -> void: k.quader(Vector3(0, -0.055, 0.008), Vector3(0.016, 0.11, 0.022), Color("#b8bcc8"), 0.004))
		for s: float in [-1.0, 1.0]:
			var h: Dictionary = vorn_wurf.call(s * (0.36 if richtung == vorn else 0.38), 0.27 if bus else (0.37 if richtung == vorn else 0.4))
			if not h.is_empty():
				Feinbau.an(k, h.lage * Transform3D(Basis.IDENTITY, Vector3(0, 0, 0.012)), func() -> void:
					for e: Array in [[0.0, 0.075, 0.21, 0.02], [0.0, -0.075, 0.21, 0.02], [0.1, 0.0, 0.02, 0.16], [-0.1, 0.0, 0.02, 0.16]]:
						k.quader(Vector3(e[0], e[1] - e[3] / 2.0, 0.008), Vector3(e[2], e[3], 0.03), Color("#c8ccd4"), 0.004)
					for q in 3:
						k.quader(Vector3(-0.05 + q * 0.05, -0.06, 0.012), Vector3(0.006, 0.12, 0.006), Color("#a8a4a0")))
		for i in 13:
			var h: Dictionary = vorn_wurf.call((i - 6) * 0.075, 0.13 if bus else 0.17)
			if not h.is_empty():
				Feinbau.an(k, h.lage, func() -> void:
					k.quader(Vector3(0, -0.02, 0.01), Vector3(0.075 * breit * 0.94, 0.035, 0.03), Color("#8a8e98"), 0.006)
					if i % 4 == 0:
						Feinbau.schraube(k, Vector2(0, 0.0), 0.026, 0.01))
		var glas: Dictionary = vorn_wurf.call(-0.2, 0.66 if bus else 0.74)
		if not glas.is_empty():
			Feinbau.an(k, glas.lage, func() -> void:
				k.vieleck(PackedVector2Array([Vector2(-0.12, -0.16), Vector2(0.02, -0.16), Vector2(0.2, 0.16), Vector2(0.06, 0.16)]), 0.008, Color("#a8d0e0") if not bus else Color("#3a4e70"))
				# Strafzettel, Parkscheibe, Duftbaum
				if richtung == vorn:
					k.feld(Vector2(0.3, -0.1), Vector2(0.13, 0.09), 0.012, Color("#e8e4d8"), 8)
					k.feld(Vector2(0.3, -0.085), Vector2(0.1, 0.015), 0.013, Color("#c23a3a"), 8))
	# Antenne, Auspuff und bei Kleinwagen ein Dachgepäckträger
	var dach: Dictionary = _treffer(t, mitte + vorn * lang * 0.02 + Vector3.UP * (hoch + 3.0), Vector3.DOWN)
	if not dach.is_empty():
		var o: Vector3 = dach.ort
		var quer := vorn.cross(Vector3.UP)
		k.rohr(o + quer * breit * 0.3 + Vector3.DOWN * 0.05, o + quer * breit * 0.32 - vorn * 0.25 + Vector3.UP * 0.7, 0.006, Feinbau.STAHL, 4)
		if name_ in ["auto_kombi", "auto_silber", "auto_rot"]:
			for s: float in [-0.22, 0.22]:
				k.rohr(o + vorn * s - quer * breit * 0.3 + Vector3.UP * 0.07, o + vorn * s + quer * breit * 0.3 + Vector3.UP * 0.07, 0.014, Feinbau.STAHL, 5)
				for e: float in [-0.28, 0.28]:
					k.rohr(o + vorn * s + quer * breit * e + Vector3.DOWN * 0.06, o + vorn * s + quer * breit * e + Vector3.UP * 0.07, 0.012, Feinbau.EISEN, 5)
			for i in 5:
				k.rohr(o - vorn * 0.34 + quer * (i - 2) * breit * 0.12 + Vector3.UP * 0.09, o + vorn * 0.34 + quer * (i - 2) * breit * 0.12 + Vector3.UP * 0.09, 0.009, Feinbau.STAHL, 4)
	k.rohr(mitte - vorn * lang * 0.44 + vorn.cross(Vector3.UP) * breit * 0.28 + Vector3.UP * 0.17, mitte - vorn * lang * 0.505 + vorn.cross(Vector3.UP) * breit * 0.28 + Vector3.UP * 0.17, 0.035, Color("#5a5a62"), 9)


# --- Straßenmöbel ---------------------------------------------------------------

static func _laterne(k: Kulisse) -> void:
	var t: TriangleMesh = (Sache.hole_netz("laterne").mesh as Mesh).generate_triangle_mesh()
	var an := func(w: float, y: float, macht: Callable) -> void:
		var v := Vector3(sin(w), 0, cos(w))
		var h := _treffer(t, v * 2.0 + Vector3.UP * y, -v)
		if not h.is_empty():
			Feinbau.an(k, Transform3D(Basis(Vector3.UP, w), h.ort), macht)
	for i in 8:
		an.call(TAU * i / 8.0, 0.06, func() -> void: Feinbau.schraube(k, Vector2.ZERO, 0.0, 0.018, Feinbau.ROST))
	an.call(0.0, 0.75, func() -> void:
		k.quader(Vector3(0, -0.13, 0.004), Vector3(0.1, 0.26, 0.02), Color("#4a4e58"), 0.006)
		Feinbau.schrauben(k, [Vector2(0, 0.1), Vector2(0, -0.1)], 0.014, 0.008))
	for i in 9:
		an.call(i * 2.4, 1.0 + i * 0.12, func() -> void: Feinbau.aufkleber(k, Vector2.ZERO, 0.085, 0.014 + i * 0.0006))
	an.call(1.1, 1.62, func() -> void:
		k.quader(Vector3(0, -0.16, 0.01), Vector3(0.2, 0.3, 0.008), Color("#d8d0bc"))
		k.feld(Vector2(0, 0.06), Vector2(0.15, 0.05), 0.0155, Color("#b8344a"))
		for i in 5:
			k.feld(Vector2(0, -0.02 - i * 0.025), Vector2(0.14, 0.008), 0.0155, Color("#4a4450"))
		for i in 6:
			k.quader(Vector3(-0.083 + i * 0.033, -0.22, 0.01), Vector3(0.028, 0.065, 0.005), Color("#d8d0bc")))
	# Schellen, Kabel am Mast, Fahrradschloss
	for y: float in [1.9, 2.7, 3.4]:
		for i in 10:
			an.call(TAU * i / 10.0, y, func() -> void: k.quader(Vector3(0, -0.02, 0.0), Vector3(0.062, 0.04, 0.016), Feinbau.STAHL.darkened(0.2)))
	var vor := Vector3.INF
	for i in 17:
		var h := _treffer(t, Vector3(0, 1.0 + i * 0.18, -2), Vector3.BACK)
		if not h.is_empty():
			var p: Vector3 = h.ort + Vector3(0, 0, -0.012)
			if vor != Vector3.INF and vor.distance_to(p) < 0.3:
				k.rohr(vor, p, 0.01, Color("#15131a"), 5)
			vor = p
	for i in 12:
		var a := Vector3(sin(TAU * i / 12.0), 0, cos(TAU * i / 12.0)) * 0.17
		var b := Vector3(sin(TAU * (i + 1) / 12.0), 0, cos(TAU * (i + 1) / 12.0)) * 0.17
		k.rohr(a + Vector3(0, 0.62 + sin(i * 0.9) * 0.05, 0), b + Vector3(0, 0.62 + sin((i + 1) * 0.9) * 0.05, 0), 0.014, Color("#b8344a"), 5)
	# Gehäuse: Streben und Kranz um das Glas
	for i in 6:
		an.call(TAU * i / 6.0, 4.02, func() -> void: k.quader(Vector3(0, -0.03, 0.004), Vector3(0.1, 0.05, 0.02), Feinbau.EISEN, 0.005))
		var v := Vector3(sin(TAU * i / 6.0), 0, cos(TAU * i / 6.0))
		k.rohr(v * 0.15 + Vector3.UP * 3.86, v * 0.27 + Vector3.UP * 4.0, 0.012, Feinbau.EISEN, 5)
		k.kugel(v * 0.28 + Vector3.UP * 4.02, 0.018, Color("#c8a03a"), 6)
	for i in 6:
		Feinbau.grasbueschel(k, Vector3(sin(i * 1.05), 0, cos(i * 1.05)) * 0.27, 0.13, Color("#5a7238"), 5)


static func _gitterzaun(k: Kulisse) -> void:
	var gruen := Color("#2f8a68")
	for i in 16:
		var x := -0.9375 + i * 0.125
		if i % 4 == 2:
			continue
		k.rohr(Vector3(x, 0.06, 0), Vector3(x, 0.98, 0), 0.011, gruen.darkened(0.1), 5)
		k.drehteil(Vector3(x, 0.98, 0), [[0.0, 0.012], [0.02, 0.024], [0.09, 0.002]], Color("#b8b0d0"), 5)
	# Ringe zwischen den Holmen
	for j in 8:
		var m := Vector3(-0.875 + j * 0.25, 0.7, 0)
		for i in 9:
			var a := Vector3(cos(TAU * i / 9.0), sin(TAU * i / 9.0), 0) * 0.055
			var b := Vector3(cos(TAU * (i + 1) / 9.0), sin(TAU * (i + 1) / 9.0), 0) * 0.055
			k.rohr(m + a, m + b, 0.007, gruen.lightened(0.1), 4)
	for x: float in [-0.75, -0.25, 0.25, 0.75]:
		for y: float in [0.2, 0.8]:
			for s: float in [0.0, 180.0]:
				Feinbau.an(k, Feinbau.dreh_y(s, Vector3(x, y, 0)), func() -> void: Feinbau.schraube(k, Vector2.ZERO, 0.075, 0.014, Feinbau.ROST))
	for i in 5:
		Feinbau.grasbueschel(k, Vector3(_r(k, -0.95, 0.95), 0, _r(k, -0.1, 0.1)), _r(k, 0.12, 0.26), Color("#5a7238"), 6)
	for i in 8:
		k.klecks(Vector2(-0.75 + (i % 4) * 0.5 + _r(k, -0.03, 0.03), _r(k, 0.1, 0.9)), Vector2(0.025, 0.04), 0.078, Feinbau.ROST, 7)


static func _bretterzaun(k: Kulisse) -> void:
	var t: TriangleMesh = (Sache.hole_netz("bretterzaun").mesh as Mesh).generate_triangle_mesh()
	for s: float in [1.0, -1.0]:
		for i in 130:
			var h := _treffer(t, Vector3(_r(k, -0.85, 0.85), _r(k, 0.1, 1.6), s * 2.0), Vector3(0, 0, -s))
			if h.is_empty() or absf(h.n.z) < 0.95:
				continue
			Feinbau.an(k, h.lage, func() -> void:
				if i % 6 == 0:
					Feinbau.schraube(k, Vector2.ZERO, 0.0, 0.009, Feinbau.ROST)
				elif i % 11 == 1:
					k.klecks(Vector2.ZERO, Vector2(0.026, 0.034), 0.003, Color("#3a2018"), 8)
					k.klecks(Vector2.ZERO, Vector2(0.012, 0.018), 0.004, Color("#1a0e0a"), 7)
				else:
					k.feld(Vector2.ZERO, Vector2(0.006, _r(k, 0.08, 0.34)), 0.0025, Color("#7a4028"), _r(k, -2, 2)))
	for i in 6:
		Feinbau.grasbueschel(k, Vector3(_r(k, -0.85, 0.85), 0, _r(k, -0.16, 0.16)), _r(k, 0.1, 0.3), Color("#5a7238"), 7)


static func _bank(k: Kulisse) -> void:
	# Latten auf der Sitzfläche, dazwischen Schatten
	k.quader(Vector3(0, 0.435, 0), Vector3(1.72, 0.012, 0.62), Color("#3a2018"))
	for i in 5:
		var z := -0.255 + i * 0.1275
		k.quader(Vector3(0, 0.443, z), Vector3(1.8 + _r(k, -0.015, 0.015), 0.03, 0.112), k.schwanke(Color("#a8623c"), 0.16), 0.008)
		for x: float in [-0.62, 0.62]:
			for q: float in [-0.028, 0.028]:
				k.drehteil(Vector3(x + q, 0.473, z), [[0.0, 0.011], [0.004, 0.008]], Feinbau.STAHL, 6)
		for m in 6:
			k.matte(Vector3(_r(k, -0.75, 0.75), 0.4742, z + _r(k, -0.04, 0.04)), Vector2(_r(k, 0.1, 0.5), 0.005), Color("#6a3a24"))
	# Eingeritztes, Kaugummi, vergessene Dose
	for i in 5:
		k.kugel(Vector3(_r(k, -0.7, 0.7), 0.42, 0.31), 0.012, Feinbau.eine(k, [Color("#e0a0b8"), Color("#a0c8b0"), Color("#d8d4c8")]), 5)
	for s: float in [-1.0, 1.0]:
		k.rohr(Vector3(-0.3 + s * 0.05, 0.4745, 0.02), Vector3(-0.3, 0.4745, 0.1), 0.004, Color("#e0b080"), 3)
		k.rohr(Vector3(-0.3 + s * 0.05, 0.4745, 0.02), Vector3(-0.3 + s * 0.02, 0.4745, -0.01), 0.004, Color("#e0b080"), 3)
		k.rohr(Vector3(s * 0.55, 0.1, -0.26), Vector3(s * 0.55, 0.1, 0.26), 0.018, Feinbau.EISEN, 6)
		for z: float in [-0.29, 0.29]:
			k.quader(Vector3(s * 0.55, 0.0, z * 0.8), Vector3(0.2, 0.05, 0.12), Color("#8a8690"), 0.01)
	k.rohr(Vector3(-0.55, 0.1, 0), Vector3(0.55, 0.1, 0), 0.016, Feinbau.EISEN, 6)
	k.dose(Vector3(0.7, 0.474, 0.12), Color("#33507a"))
	for i in 10:
		Feinbau.kippe(k, Vector3(_r(k, -0.9, 0.9), 0.012, _r(k, 0.3, 0.8)))
	for i in 4:
		Feinbau.grasbueschel(k, Vector3([-0.62, 0.62][i % 2] + _r(k, -0.1, 0.1), 0, _r(k, -0.25, 0.25)), 0.14, Color("#5a7238"), 5)


## Blätter dicht an dicht auf dem groben Körper
static func _busch(k: Kulisse, name_: String) -> void:
	var netz: Mesh = Sache.hole_netz(name_).mesh
	var t := netz.generate_triangle_mesh()
	var box := netz.get_aabb()
	var m := box.get_center()
	k.belag = Kulisse.STANDARD
	# Lockere Kugel aus Blättern um die alten Zacken
	for i in 620:
		var y := 1.0 - 1.75 * (i + 0.5) / 620.0
		var w := i * 2.39996
		var r := Vector3(cos(w) * sqrt(1.0 - y * y), y, sin(w) * sqrt(1.0 - y * y))
		var o := Vector3(m.x, box.size.y * 0.46, m.z) + r * Vector3(box.size.x * 0.44, box.size.y * 0.5, box.size.z * 0.44) * _r(k, 0.72, 1.08)
		if o.y < 0.02:
			continue
		var lang := _r(k, 0.08, 0.17)
		var quer := r.cross(Vector3.UP + Vector3(k.zufall.randf(), 0, k.zufall.randf()) * 0.4).normalized() * lang * 0.42
		var ab := (r * 0.8 + Vector3.UP * _r(k, -0.7, 0.5)).normalized() * lang
		var f := k.schwanke(Color("#3f6e44").lerp(Color("#7a9a44"), clampf(r.y * 0.5 + 0.2, 0.0, 1.0)), 0.22)
		Feinbau.blatt(k, o, o + ab * 0.45 - quer, o + ab, r, f, true)
		Feinbau.blatt(k, o, o + ab * 0.45 + quer, o + ab, r, f.lightened(0.1), true)
	for i in 9:
		var w := TAU * i / 9.0
		k.rohr(Vector3(m.x, 0, m.z), Vector3(m.x + cos(w) * box.size.x * 0.36, box.size.y * _r(k, 0.5, 0.9), m.z + sin(w) * box.size.z * 0.36), 0.012, Color("#5e4030"), 4)
	for i in 14:
		var w := k.zufall.randf() * TAU
		k.kugel(Vector3(m.x + cos(w) * box.size.x * 0.44, _r(k, 0.25, 0.8) * box.size.y, m.z + sin(w) * box.size.z * 0.44), 0.022, Color("#c8344a"), 5)
	k.belag = -1


static func _blumenkasten(k: Kulisse) -> void:
	var t: TriangleMesh = (Sache.hole_netz("blumenkasten").mesh as Mesh).generate_triangle_mesh()
	for i in 60:
		var h := _treffer(t, Vector3(_r(k, -0.5, 0.5), 2.0, _r(k, -0.34, 0.34)), Vector3.DOWN)
		if h.is_empty() or h.ort.y < 0.1:
			continue
		var o: Vector3 = h.ort
		Feinbau.grasbueschel(k, o + Vector3.DOWN * 0.03, 0.17, Color("#3f7a4a"), 7)
		if i % 3 == 0:
			var p := o + Vector3(0, _r(k, 0.08, 0.17), 0)
			k.rohr(o, p, 0.006, Color("#4f7a3e"), 3)
			var ton: Color = Feinbau.eine(k, [Color("#e0508a"), Color("#f0c84a"), Color("#e87848"), Color("#a88aff")])
			for j in 6:
				var v := Vector3(cos(TAU * j / 6.0), 0.4, sin(TAU * j / 6.0)) * 0.05
				Feinbau.blatt(k, p, p + v, p + v.rotated(Vector3.UP, 0.8), Vector3.UP, ton, true)
			k.kugel(p + Vector3.UP * 0.01, 0.014, Color("#ffd860"), 5)
	# Fugen und Kanten am Trog, Müll darin
	for s: Array in [[0.0, 0.48, 1.2], [180.0, 0.48, 1.2], [90.0, 0.64, 0.86], [-90.0, 0.64, 0.86]]:
		Feinbau.an(k, Feinbau.dreh_y(s[0]), func() -> void:
			k.quader(Vector3(0, 0.0, s[1] - 0.01), Vector3(s[2], 0.035, 0.05), Color("#8a86a0"), 0.01))
	k.dose(Vector3(0.4, 0.22, 0.3), Color("#a83a34"), true, 1.0)
	for i in 7:
		Feinbau.kippe(k, Vector3(_r(k, -0.6, 0.6), 0.02, _r(k, 0.5, 0.7)))


static func _betonsperre(k: Kulisse) -> void:
	var t: TriangleMesh = (Sache.hole_netz("betonsperre").mesh as Mesh).generate_triangle_mesh()
	for s: float in [1.0, -1.0]:
		for i in 34:
			var h := _treffer(t, Vector3(_r(k, -0.9, 0.9), _r(k, 0.08, 0.78), s * 2.0), Vector3(0, 0, -s))
			if h.is_empty():
				continue
			var fleck := func() -> void:
				match i % 5:
					0: Feinbau.riss(k, Vector2.ZERO, _r(k, 0, TAU), 0.35, 0.008, 0.004)
					1: k.klecks(Vector2.ZERO, Vector2(_r(k, 0.03, 0.09), _r(k, 0.02, 0.06)), 0.004, Color("#8a8680"), 8)
					2: k.klecks(Vector2.ZERO, Vector2(0.014, 0.014), 0.004, Color("#2a282c"), 7)
					3: Feinbau.aufkleber(k, Vector2.ZERO, 0.12, 0.006)
					4: k.schliere(Vector2.ZERO, 0.02, _r(k, 0.1, 0.3), 0.004, Feinbau.ROST)
			Feinbau.an(k, h.lage, fleck)
		for x: float in [-0.7, 0.0, 0.7]:
			var h := _treffer(t, Vector3(x, 0.62, s * 2.0), Vector3(0, 0, -s))
			if not h.is_empty():
				Feinbau.an(k, h.lage, func() -> void:
					k.quader(Vector3(0, -0.05, 0.008), Vector3(0.18, 0.1, 0.016), Color("#2a282e"), 0.004)
					k.quader(Vector3(0, -0.04, 0.012), Vector3(0.15, 0.08, 0.016), Color("#e07a2a"), 0.004))
	for x: float in [-0.5, 0.5]:
		var h := _treffer(t, Vector3(x, 3, 0), Vector3.DOWN)
		if not h.is_empty():
			var o: Vector3 = h.ort
			for i in 6:
				var a := o + Vector3(cos(PI * i / 6.0) * 0.09, sin(PI * i / 6.0) * 0.1 - 0.01, 0)
				var b := o + Vector3(cos(PI * (i + 1) / 6.0) * 0.09, sin(PI * (i + 1) / 6.0) * 0.1 - 0.01, 0)
				k.rohr(a, b, 0.011, Feinbau.ROST, 5)


static func _palette(k: Kulisse) -> void:
	for i in 6:
		var x := -0.5 + i * 0.2
		for z: float in [-0.52, 0.0, 0.52]:
			for s: float in [-0.03, 0.03]:
				k.drehteil(Vector3(x + s, 0.18, z), [[0.0, 0.009], [0.003, 0.007]], Feinbau.EISEN, 6)
	for i in 34:
		k.matte(Vector3(_r(k, -0.55, 0.55), 0.1815, _r(k, -0.4, 0.4)), Vector2(0.005, _r(k, 0.1, 0.4)), Color("#6a4a30"))
	for s: float in [0.0, 180.0]:
		Feinbau.an(k, Feinbau.dreh_y(s), func() -> void:
			k.feld(Vector2(0.0, 0.09), Vector2(0.12, 0.05), 0.602, Color("#4a3020"))
			for i in 8:
				k.feld(Vector2(_r(k, -0.55, 0.55), _r(k, 0.03, 0.16)), Vector2(_r(k, 0.05, 0.2), 0.004), 0.602, Color("#5a3a24")))


static func _hydrant(k: Kulisse) -> void:
	for i in 8:
		var v := Vector3(cos(TAU * i / 8.0), 0, sin(TAU * i / 8.0))
		k.drehteil(v * 0.2 + Vector3.UP * 0.04, [[0.0, 0.02], [0.02, 0.018]], Feinbau.STAHL, 6)
		k.drehteil(v * 0.155 + Vector3.UP * 0.6, [[0.0, 0.016], [0.016, 0.014]], Color("#c8a03a"), 6)
	for s: float in [-1.0, 1.0]:
		var vor := Vector3(s * 0.2, 0.44, 0.04)
		for i in 7:
			var p := Vector3(s * (0.2 - i * 0.012), 0.44 - sin(PI * (i + 1) / 7.0) * 0.12 + i * 0.01, 0.05 + i * 0.018)
			k.rohr(vor, p, 0.008, Feinbau.STAHL, 4)
			vor = p
	Feinbau.an(k, Transform3D(Basis.IDENTITY, Vector3(0, 0.3, 0)), func() -> void: Feinbau.aufkleber(k, Vector2.ZERO, 0.09, 0.165))


static func _halteverbot(k: Kulisse) -> void:
	k.drehteil(Vector3.ZERO, [[0.0, 0.13], [0.03, 0.12], [0.06, 0.05]], Color("#6a666e"), 9)
	for i in 4:
		k.drehteil(Vector3(cos(PI * i / 2.0) * 0.095, 0.03, sin(PI * i / 2.0) * 0.095), [[0.0, 0.014], [0.014, 0.012]], Feinbau.STAHL, 6)
	for y: float in [1.86, 2.24]:
		k.quader(Vector3(-0.03, y, 0), Vector3(0.05, 0.035, 0.2), Feinbau.STAHL, 0.005)
	for s: float in [0.0, 90.0, 180.0, 270.0]:
		Feinbau.an(k, Feinbau.dreh_y(s), func() -> void:
			for i in 2:
				Feinbau.aufkleber(k, Vector2(0, _r(k, 0.9, 1.6)), 0.07, 0.036 + i * 0.001))


## Ein paar Fliegen über dem Müll
static func fliegen(ort: Vector3) -> CPUParticles3D:
	var p := CPUParticles3D.new()
	p.name = "Fliegen"
	p.position = ort
	p.amount = 9
	p.lifetime = 2.6
	p.preprocess = 2.0
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	p.emission_box_extents = Vector3(0.9, 0.25, 0.4)
	p.gravity = Vector3.ZERO
	p.spread = 180.0
	p.initial_velocity_min = 0.25
	p.initial_velocity_max = 0.6
	p.orbit_velocity_min = -0.4
	p.orbit_velocity_max = 0.4
	var form := SphereMesh.new()
	form.radius = 0.011
	form.height = 0.018
	form.radial_segments = 4
	form.rings = 2
	var stoff := StandardMaterial3D.new()
	stoff.albedo_color = Color("#15131a")
	stoff.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	form.material = stoff
	p.mesh = form
	p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	p.visibility_range_end = 14.0
	return p
