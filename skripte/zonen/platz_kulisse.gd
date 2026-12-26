class_name PlatzKulisse
## Was den Vorplatz und den Hinterhof füllt: aufgerissener Asphalt, Pfützen, Mauern mit Ziegeln, Putz und Bemaltem,
## Nachthimmel und Lichterketten. Ohne Kollision, alles liegt flach an Boden oder Wand.

const ASPHALT := Color("#3d3b44")
const ZIEGEL := Color("#7a4638")
const PUTZ := Color("#8a7868")
const ROSA := Color("#ff5fb0")
const WARM: Array[Color] = [Color("#ffc46a"), Color("#ffb04a"), Color("#ffd890")]
const BUNT: Array[Color] = [Color("#ff5fb0"), Color("#ffc24a"), Color("#4fe0d0"), Color("#ff7a3a")]
## Ort, Größe und Drehung der Pfützen
const PFUETZEN := [[Vector2(2.6, -10.4), Vector2(2.3, 1.2), 12.0], [Vector2(8.9, -9.6), Vector2(1.5, 1.0), -20.0], [Vector2(12.6, -1.2), Vector2(2.5, 1.3), 30.0], [Vector2(-6.4, 6.4), Vector2(2.8, 1.5), -12.0],
	[Vector2(-13.8, 9.6), Vector2(1.7, 1.1), 40.0], [Vector2(4.4, 10.4), Vector2(1.9, 1.0), 5.0], [Vector2(-9.2, -5.4), Vector2(1.6, 1.0), 60.0], [Vector2(-16.4, -13.2), Vector2(1.5, 0.8), 0.0], [Vector2(-14.2, -9.9), Vector2(1.2, 0.8), 70.0]]


## Was sich in den Pfützen als Streifen spiegelt: Ort, halbe Breite, Farbe, Helligkeit
const SPIEGELT := [
	[Vector3(-7, 4.6, 12), 0.16, Color("#ffc27a"), 1.3], [Vector3(8, 4.6, 1.5), 0.16, Color("#ffc27a"), 1.3], [Vector3(-12, 4.6, 2), 0.16, Color("#ffc27a"), 1.3],
	[Vector3(-9, 1.3, -0.5), 0.3, Color("#ff7a24"), 1.2], [Vector3(-17.5, 3.0, 5.9), 0.3, Color("#c8ffd8"), 0.5],
	[Vector3(6, 6.8, -15.6), 1.7, Color("#ff3aa0"), 0.75], [Vector3(6, 2.0, -15.6), 0.9, Color("#ff2a5a"), 0.7],
	[Vector3(-8.0, 5.4, -15.6), 0.6, Color("#ff4fc0"), 0.5], [Vector3(-1.4, 9.4, -15.6), 0.7, Color("#a06aff"), 0.3], [Vector3(16.4, 2.2, -7), 0.9, Color("#ffb050"), 0.9],
	[Vector3(-14.6, 3.6, -9), 0.2, Color("#ffb060"), 0.9], [Vector3(-1.5, 4.3, 26.4), 0.2, Color("#ffd9a0"), 1.0], [Vector3(20.6, 4.3, 17.6), 0.2, Color("#ffd9a0"), 1.0], [Vector3(-18.3, 3.6, -3), 0.14, Color("#ff2a20"), 0.9]]


static func stelle_auf(wurzel: Node3D) -> void:
	for t: Array in [["boden", _boden], ["draussen", _draussen], ["osten", _osten], ["westen", _westen], ["hof", _hof], ["sueden", _sueden], ["ketten", _ketten]]:
		var k := Node3D.new()
		k.name = "Kulisse_" + t[0]
		wurzel.add_child(k)
		Kulisse.haenge_an(k, Kulisse.hole("platz_" + t[0], hash(t[0]) % 1000, t[1]))
	PlatzBoden.stelle_auf(wurzel)
	wurzel.add_child(_himmel())
	_pfuetzen(wurzel)


# --- Boden -----------------------------------------------------------------

## Eckiges Mosaik aus Asphaltplatten, jede etwas anders, dazu Flicken, Risse, Gullys und Markierung
static func _boden(k: Kulisse) -> void:
	_platten(k, Rect2(-20, -16, 40, 32), ASPHALT)
	# Flicken mit Teernaht
	for f: Array in [[Vector3(-1.5, 0.005, 3.2), Vector2(2.6, 1.7), 8.0], [Vector3(4.2, 0.005, -4.0), Vector2(1.8, 2.6), -14.0], [Vector3(-10.6, 0.005, -1.4), Vector2(2.2, 1.4), 24.0], [Vector3(11.4, 0.005, -12.2), Vector2(2.4, 1.3), 4.0], [Vector3(-3.4, 0.005, 10.6), Vector2(3.2, 1.6), -6.0]]:
		k.matte(f[0], f[1] + Vector2.ONE * 0.12, Color("#1c1a22"), f[2])
		k.matte(f[0] + Vector3.UP * 0.001, f[1], k.schwanke(Color("#2d2b34"), 0.1), f[2])
	# Risse
	for i in 46:
		var p := Vector3(k.zufall.randf_range(-19, 19), 0.0065, k.zufall.randf_range(-15, 15))
		var w := k.zufall.randf() * TAU
		var breit := k.zufall.randf_range(0.02, 0.045)
		for s in k.zufall.randi_range(3, 7):
			var weg := Vector3(cos(w), 0, sin(w)) * k.zufall.randf_range(0.3, 0.8)
			var quer := Vector3(-sin(w), 0, cos(w)) * breit
			k.viereck(p - quer, p + quer, p + weg + quer * 0.7, p + weg - quer * 0.7, Color("#17151c"))
			p += weg
			breit *= 0.8
			w += k.zufall.randf_range(-0.8, 0.8)
		# In manchen wächst etwas
		if i % 4 == 0:
			for h in 5:
				var o := p + Vector3(k.zufall.randf_range(-0.12, 0.12), 0, k.zufall.randf_range(-0.12, 0.12))
				var r := Vector3(k.zufall.randf_range(-0.08, 0.08), k.zufall.randf_range(0.10, 0.24), k.zufall.randf_range(-0.08, 0.08))
				k.dreieck(o + Vector3(-0.018, 0, 0), o + r, o + Vector3(0.018, 0, 0), k.schwanke(Color("#5f7a36"), 0.2))
				k.dreieck(o + Vector3(0.018, 0, 0), o + r, o + Vector3(-0.018, 0, 0), k.schwanke(Color("#5f7a36"), 0.2))
	# Gullys
	for g: Vector3 in [Vector3(2.4, 0.007, -8.7), Vector3(-8.4, 0.007, 3.6), Vector3(11.8, 0.007, 1.4), Vector3(-15.6, 0.007, -11.9)]:
		k.matte(g, Vector2(0.78, 0.58), Color("#5a5862"))
		k.matte(g + Vector3.UP * 0.001, Vector2(0.66, 0.46), Color("#0c0b10"))
		for i in 7:
			k.quader(g + Vector3(-0.27 + i * 0.09, 0, 0), Vector3(0.035, 0.012, 0.46), Color("#6a6874"))
	k.drehteil(Vector3(-2.6, 0.002, -3.6), [[0.0, 0.48], [0.012, 0.46]], Color("#5a5862"), 12)
	for i in 4:
		k.matte(Vector3(-2.6, 0.0165, -3.6), Vector2(0.72 - i * 0.05, 0.05), Color("#3a3842"), i * 45.0)
	# Gelbe Randmarkierung vor dem Eingang und abgewetzte Pfeile
	for i in 9:
		if i != 4:
			k.matte(Vector3(-0.6 + i * 1.5, 0.0055, -7.4), Vector2(1.05, 0.13), k.schwanke(Color("#b8963a"), 0.15), k.zufall.randf_range(-2.0, 2.0))
	for p: Vector3 in [Vector3(4.6, 0.0055, 14.0), Vector3(-9.6, 0.0055, 13.4)]:
		k.matte(p, Vector2(0.22, 1.7), Color("#9a968e"))
		k.dreieck(p + Vector3(-0.42, 0, -0.75), p + Vector3(0, 0, -1.5), p + Vector3(0.42, 0, -0.75), Color("#9a968e"))
	# Reifenspuren hinter Maria
	for s: float in [-0.8, 0.8]:
		for i in 12:
			var w := i / 11.0
			k.matte(Vector3(-0.8 - w * 5.2 + s * 0.61, 0.0062, 8.6 + w * 4.0 + s * 0.79), Vector2(0.17, 0.62), Color("#24222a"), -52.4)
	k.muell(Rect2(-11, -15, 30, 29), 150, 0.004, [Rect2(4.4, -16, 3.2, 8.4)])
	k.muell(Rect2(-11, -15.4, 12, 6), 46, 0.004)
	k.muell(Rect2(12, -10, 6, 8), 30, 0.004)
	# Laub und Dreck sammeln sich am Rand
	for i in 200:
		var seite := i % 3
		var weit := absf(k.zufall.randfn(0.0, 0.32))
		var lang := k.zufall.randf_range(-15.0, 15.0)
		var p := Vector3(19.7 - weit, 0.008, lang) if seite == 0 else (Vector3(-19.7 + weit, 0.008, lang) if seite == 1 else Vector3(lang * 1.25, 0.008, -15.7 + weit))
		k.matte(p, Vector2(0.09, 0.055), [Color("#8a5a2a"), Color("#6a4a24"), Color("#a0742e"), Color("#5a5a30")][i % 4], k.zufall.randf() * 180.0)


static func _platten(k: Kulisse, f: Rect2, grund: Color) -> void:
	var nx := roundi(f.size.x / 1.53)
	var nz := roundi(f.size.y / 1.53)
	var netz := []
	for i in nx + 1:
		var spalte := []
		for j in nz + 1:
			var p := Vector3(f.position.x + f.size.x * i / nx, 0.003, f.position.y + f.size.y * j / nz)
			if i > 0 and i < nx:
				p.x += k.zufall.randf_range(-0.55, 0.55)
			if j > 0 and j < nz:
				p.z += k.zufall.randf_range(-0.55, 0.55)
			spalte.append(p)
		netz.append(spalte)
	for i in nx:
		for j in nz:
			var a: Vector3 = netz[i][j]
			var b: Vector3 = netz[i + 1][j]
			var c: Vector3 = netz[i + 1][j + 1]
			var d: Vector3 = netz[i][j + 1]
			var ton := k.schwanke(grund, 0.1)
			if k.zufall.randf() < 0.09:
				ton = ton.darkened(0.15)
			k.dreieck(a, b, c, ton)
			k.dreieck(a, c, d, k.schwanke(ton, 0.05))


## Park, Lieferhof und Gehwege
static func _draussen(k: Kulisse) -> void:
	_platten(k, Rect2(-34, -4, 14, 20), Color("#42403f"))
	k.muell(Rect2(-33, -3, 12.6, 18), 60, 0.004)
	k.fliesen(Rect2(-34, 16.15, 68, 2.2), 0.016, Color("#625f68"), 1.1, Color(0, 0, 0, 0), 0.03)
	k.fliesen(Rect2(-34, 25.65, 68, 2.35), 0.016, Color("#625f68"), 1.1, Color(0, 0, 0, 0), 0.03)
	k.muell(Rect2(-32, 16.2, 64, 2), 60, 0.02)
	k.muell(Rect2(-32, 25.8, 64, 2), 40, 0.02)
	for i in 26:
		var p := Vector3(k.zufall.randf_range(-33, 33), 0.0065, k.zufall.randf_range(19, 25))
		var w := k.zufall.randf() * TAU
		for t in 4:
			var weg := Vector3(cos(w), 0, sin(w)) * k.zufall.randf_range(0.4, 1.0)
			var quer := Vector3(-sin(w), 0, cos(w)) * 0.03
			k.viereck(p - quer, p + quer, p + weg + quer, p + weg - quer, Color("#141218"))
			p += weg
			w += k.zufall.randf_range(-0.7, 0.7)
	for g: Vector3 in [Vector3(-6, 0.0065, 20.2), Vector3(13, 0.0065, 23.6), Vector3(-24, 0.0065, 23.0)]:
		k.drehteil(g, [[0.0, 0.42], [0.008, 0.4]], Color("#4a4852"), 12)
		for i in 3:
			k.matte(g + Vector3.UP * 0.0095, Vector2(0.62, 0.05), Color("#2c2a32"), i * 60.0)
	# Wiese: helle und dunkle Flecken, Halme, Blumen, Laub. Der Kiesweg bleibt frei
	var weg_: Array[Rect2] = [Rect2(19.9, -1.0, 8.8, 4.0), Rect2(24.9, 2.8, 3.8, 13.4), Rect2(24.9, -12.2, 3.8, 11.6)]
	var frei := func(p: Vector2) -> bool: return not weg_.any(func(r: Rect2) -> bool: return r.has_point(p))
	for i in 90:
		var p := Vector2(k.zufall.randf_range(20.6, 33.4), k.zufall.randf_range(-15.2, 15.4))
		if frei.call(p):
			PlatzBoden.fleck(k, Vector3(p.x, 0.0022 + i * 0.00002, p.y), k.zufall.randf_range(0.6, 1.5), k.schwanke(Color("#3a5a3e"), 0.22), Color("#28402e"))
	for r: Rect2 in weg_:
		k.matte(Vector3(r.get_center().x, 0.0075, r.get_center().y), r.size - Vector2.ONE * 0.2, Color("#94845f"))
		for i in 70:
			k.matte(Vector3(k.zufall.randf_range(r.position.x + 0.2, r.end.x - 0.2), 0.0085, k.zufall.randf_range(r.position.y + 0.2, r.end.y - 0.2)), Vector2.ONE * k.zufall.randf_range(0.05, 0.14), k.schwanke(Color("#a89a76"), 0.3), i * 37.0)
	var halm := func(o: Vector3, h: float, ton: Color) -> void:
		var r := Vector3(k.zufall.randf_range(-0.3, 0.3), 1, k.zufall.randf_range(-0.3, 0.3)) * h
		var w := k.zufall.randf() * TAU
		var q := Vector3(cos(w), 0, sin(w)) * 0.022
		k.dreieck(o - q, o + r, o + q, ton)
		k.dreieck(o + q, o + r, o - q, ton)
	for i in 420:
		var p := Vector2(k.zufall.randf_range(20.4, 33.6), k.zufall.randf_range(-15.4, 15.6))
		if not frei.call(p):
			continue
		var ton := k.schwanke(Color("#4f7a3e"), 0.3)
		for h in 5:
			halm.call(Vector3(p.x + k.zufall.randf_range(-0.12, 0.12), 0, p.y + k.zufall.randf_range(-0.12, 0.12)), k.zufall.randf_range(0.12, 0.3), ton)
		if i % 6 == 0:
			var h := k.zufall.randf_range(0.2, 0.3)
			k.rohr(Vector3(p.x, 0, p.y), Vector3(p.x, h, p.y), 0.008, Color("#4f7a3e"), 3)
			k.drehteil(Vector3(p.x, h, p.y), [[0.0, 0.015], [0.02, 0.06], [0.035, 0.02]], [Color("#ff8ac0"), Color("#ffd860"), Color("#f0f0ff"), Color("#a08aff")][i / 6 % 4], 6)
	for i in 160:
		k.matte(Vector3(k.zufall.randf_range(20.4, 33.6), 0.0095, k.zufall.randf_range(-15.4, 15.6)), Vector2(0.12, 0.07), [Color("#b07a2a"), Color("#8a4a24"), Color("#c0943a")][i % 3], k.zufall.randf() * 180.0)
	k.muell(Rect2(21, -14, 12, 28), 34, 0.01)


## Glatte dunkle Flächen, in denen sich Neon und Laternen spiegeln. Nach außen werden sie flacher, dann nur noch feucht.
static func _pfuetzen(wurzel: Node3D) -> void:
	var z := RandomNumberGenerator.new()
	z.seed = 9
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_normal(Vector3.UP)
	for p: Array in PFUETZEN:
		var form := []
		for i in 14:
			var w := TAU * i / 14.0
			form.append((Vector2(cos(w), sin(w)) * (p[1] as Vector2) * z.randf_range(0.72, 1.06)).rotated(deg_to_rad(p[2])))
		# Anteil am Umriss und Tiefe: Mitte, Wasser, Ufer, feuchter Asphalt, trocken
		var ringe := [[0.0, 1.0], [0.55, 0.95], [0.95, 0.5], [1.12, 0.34], [1.6, 0.0]]
		for i in 14:
			for r in ringe.size() - 1:
				var ecken := []
				for e: Array in [[r, i], [r, i + 1], [r + 1, i + 1], [r + 1, i]]:
					var o: Vector2 = p[0] + form[e[1] % 14] * ringe[e[0]][0]
					ecken.append([Vector3(o.x, 0.0095, o.y), ringe[e[0]][1]])
				for e: int in ([0, 2, 3] if r == 0 else [0, 1, 2, 0, 2, 3]):
					st.set_color(Color(ecken[e][1], 0, 0))
					st.add_vertex(ecken[e][0])
	var m := MeshInstance3D.new()
	m.name = "Pfuetzen"
	m.mesh = st.commit()
	var s := ShaderMaterial.new()
	s.shader = load("res://shader/pfuetze.gdshader")
	s.set_shader_parameter("grundhell", 0.55)
	s.set_shader_parameter("lampe", SPIEGELT.map(func(l: Array) -> Vector4: return Vector4(l[0].x, l[0].y, l[0].z, l[1])))
	s.set_shader_parameter("lampenfarbe", PackedVector3Array(SPIEGELT.map(func(l: Array) -> Vector3: return Vector3(l[2].r, l[2].g, l[2].b) * l[3])))
	m.material_override = s
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	wurzel.add_child(m)


# --- Mauern ----------------------------------------------------------------

## Ziegel unten, abgeplatzter Putz oben, Abdeckplatten. loecher: [Mitte, Breite, Höhe]
static func _mauer(k: Kulisse, a: float, e: float, hoch: float, ziegel: Color, putz: Color, loecher := []) -> void:
	var x := a
	var stein := Vector2(0.46, 0.19)
	for l: Array in loecher + [[e + 0.5, 1.0, 0.0]]:
		var bis: float = l[0] - l[1] / 2.0
		if bis - x > 0.2:
			k.quader(Vector3((x + bis) / 2.0, 0, 0.05), Vector3(bis - x, 0.34, 0.12), Color("#57525a"), 0.03)
			k.mauer(Vector2(x, 0.34), Vector2(bis, hoch), ziegel, stein, 0.97)
			# Putzreste: große eckige Fladen, unten zerfressen
			var p := x + k.zufall.randf_range(0.4, 1.4)
			while p < bis - 0.9:
				var g := Vector2(k.zufall.randf_range(1.0, 2.3), k.zufall.randf_range(0.9, hoch * 0.52))
				g.x = minf(g.x, (bis - p) * 1.3)
				var o := Vector2(p + g.x * 0.3, hoch - g.y * k.zufall.randf_range(0.35, 1.0) - 0.2)
				if o.x - g.x * 0.55 > x and o.x + g.x * 0.55 < bis and o.y + g.y * 0.6 < hoch + 0.1:
					k.klecks(o + Vector2(0.02, -0.03), g * 1.05, 0.046, putz.darkened(0.45), 12)
					k.klecks(o, g, 0.056, k.schwanke(putz, 0.12), 12)
				p += g.x + k.zufall.randf_range(0.6, 2.4)
		if l[2] > 0.0:
			var r: float = l[0] + l[1] / 2.0
			k.mauer(Vector2(bis, l[2] + 0.22), Vector2(r, hoch), ziegel, stein, 0.97)
			k.quader(Vector3(l[0], l[2] - 0.02, 0.05), Vector3(l[1] + 0.5, 0.26, 0.14), Color("#6a626a"), 0.03)
			for s: float in [bis, r]:
				k.quader(Vector3(s, 0, 0.05), Vector3(0.26, l[2], 0.14), Color("#6a626a"), 0.03)
		x = l[0] + l[1] / 2.0
	var n := ceili((e - a) / 0.9)
	for i in n:
		k.quader(Vector3(a + (i + 0.5) * (e - a) / n, hoch, 0), Vector3((e - a) / n - 0.02, 0.1, 0.5), k.schwanke(Color("#6a646c"), 0.12), 0.02)


static func _fallrohr(k: Kulisse, x: float, hoch: float, ton := Color("#6a5a4a")) -> void:
	k.rohr(Vector3(x, 0.3, 0.13), Vector3(x, hoch, 0.13), 0.06, ton, 7)
	k.rohr(Vector3(x, 0.32, 0.13), Vector3(x + 0.05, 0.12, 0.32), 0.06, ton, 7)
	for i in int(hoch / 1.4):
		k.quader(Vector3(x, 0.8 + i * 1.4, 0.09), Vector3(0.18, 0.05, 0.17), ton.darkened(0.35))


## Efeu, der über die Mauerkrone hängt
static func _efeu(k: Kulisse, x: float, hoch: float, breit: float, lang: float) -> void:
	for i in int(breit * lang * 34):
		var u := k.zufall.randf_range(-0.5, 0.5)
		var t := k.zufall.randf() * k.zufall.randf() * lang * (1.0 - absf(u) * 0.9)
		var o := Vector3(x + u * breit, hoch + 0.12 - t, 0.09 + k.zufall.randf() * 0.1 + (0.12 if t < 0.2 else 0.0))
		var g := k.zufall.randf_range(0.09, 0.17)
		var ton := k.schwanke(Color("#3f6236"), 0.3)
		var kipp := k.zufall.randf_range(-0.05, 0.05)
		k.dreieck(o + Vector3(-g * 0.6, 0, 0), o + Vector3(0, g * 0.5, 0.03), o + Vector3(kipp, -g, 0.05), ton)
		k.dreieck(o + Vector3(kipp, -g, 0.05), o + Vector3(0, g * 0.5, 0.03), o + Vector3(g * 0.6, 0, 0), ton.lightened(0.1))


static func _fenster(k: Kulisse, o: Vector2, g: Vector2, an: bool, ton := Color("#ffc870")) -> void:
	k.quader(Vector3(o.x, o.y - g.y / 2.0 - 0.12, 0.09), Vector3(g.x + 0.34, 0.12, 0.24), Color("#7a727a"), 0.02)
	k.quader(Vector3(o.x, o.y - g.y / 2.0, 0.05), Vector3(g.x + 0.18, g.y + 0.14, 0.1), Color("#4a3428"))
	k.stoff = "hell" if an else "matt"
	k.feld(o, g, 0.106, ton if an else Color("#1a2030"))
	k.stoff = "matt"
	if an:
		k.vieleck(PackedVector2Array([o + Vector2(-g.x / 2, -g.y / 2), o + Vector2(-g.x * 0.18, g.y * 0.5), o + Vector2(-g.x / 2, g.y / 2)]), 0.112, Color("#a8485a"))
		k.vieleck(PackedVector2Array([o + Vector2(g.x / 2, -g.y / 2), o + Vector2(g.x / 2, g.y / 2), o + Vector2(g.x * 0.18, g.y * 0.5)]), 0.112, Color("#8a3a4c"))
	k.quader(Vector3(o.x, o.y - g.y / 2.0, 0.11), Vector3(0.05, g.y, 0.03), Color("#5a4030"))
	k.quader(Vector3(o.x, o.y + g.y * 0.12, 0.11), Vector3(g.x, 0.05, 0.03), Color("#5a4030"))


static func _klima(k: Kulisse, o: Vector2) -> void:
	k.quader(Vector3(o.x, o.y, 0.26), Vector3(0.9, 0.6, 0.4), Color("#a8a49c"), 0.03)
	for i in 6:
		k.quader(Vector3(o.x - 0.12, o.y + 0.09 + i * 0.075, 0.465), Vector3(0.52, 0.03, 0.02), Color("#5a5860"))
	for s: float in [-0.3, 0.3]:
		k.quader(Vector3(o.x + s, o.y - 0.07, 0.24), Vector3(0.05, 0.07, 0.46), Color("#5a4a42"))
	k.schliere(Vector2(o.x + 0.2, o.y - 0.05), 0.1, 0.8, 0.052, Color("#4a2e24"))


## Lange Ostmauer hinter dem Imbiss: Brandmauer eines Hauses mit Fenstern, Feuertreppe und verblichener Werbung
static func _osten(k: Kulisse) -> void:
	k.stelle(Vector3(19.85, 0, 0), -90)
	_mauer(k, -15.8, 15.8, 7.0, ZIEGEL, PUTZ, [[1.0, 3.8, 3.6]])
	for f: Array in [[Vector2(-13.4, 4.9), true], [Vector2(-10.2, 4.9), false], [Vector2(-3.0, 4.9), true], [Vector2(5.4, 4.9), false], [Vector2(8.4, 4.9), true], [Vector2(13.6, 4.9), false], [Vector2(13.6, 2.3), true]]:
		_fenster(k, f[0], Vector2(1.0, 1.35), f[1], Color("#ffc870") if f[0].x < 6.0 else Color("#ff9a70"))
	# Verblichene Hauswerbung: Bierglas
	var o := Vector2(9.0, 2.05)
	k.klecks(o, Vector2(4.6, 3.1), 0.058, Color("#c8a45a"), 12)
	k.klecks(o, Vector2(4.2, 2.75), 0.06, Color("#2f6a6a"), 12)
	k.vieleck(PackedVector2Array([o + Vector2(-0.42, -0.85), o + Vector2(0.36, -0.85), o + Vector2(0.44, 0.6), o + Vector2(-0.5, 0.6)]), 0.064, Color("#e8a83a"))
	k.vieleck(PackedVector2Array([o + Vector2(-0.6, 0.55), o + Vector2(0.54, 0.55), o + Vector2(0.6, 0.82), o + Vector2(0.2, 1.08), o + Vector2(-0.3, 1.04), o + Vector2(-0.64, 0.8)]), 0.067, Color("#f0e4cc"))
	k.vieleck(PackedVector2Array([o + Vector2(0.4, 0.35), o + Vector2(0.4, 0.15), o + Vector2(0.72, 0.05), o + Vector2(0.72, -0.35), o + Vector2(0.38, -0.45), o + Vector2(0.38, -0.65), o + Vector2(0.92, -0.45), o + Vector2(0.92, 0.18)]), 0.064, Color("#e8c890"))
	for i in 12:
		var w := TAU * i / 12.0
		var r := Vector2(cos(w) * 1.35, sin(w) * 0.98)
		if absf(r.x) > 0.95 or absf(r.y) > 0.9:
			k.vieleck(PackedVector2Array([o + r, o + r * 1.38 + r.orthogonal() * 0.05, o + r * 1.38 - r.orthogonal() * 0.05]), 0.063, Color("#d8b45a"))
	for i in 5:
		k.klecks(o + Vector2(k.zufall.randf_range(-1.9, 1.9), k.zufall.randf_range(-1.1, 1.1)), Vector2(0.5, 0.35), 0.071, k.schwanke(ZIEGEL, 0.1), 7)
	# Feuertreppe über dem Durchgang zum Park
	for y: float in [4.1]:
		k.quader(Vector3(-5.6, y, 0.6), Vector3(3.4, 0.06, 1.0), Color("#3a3438"))
		for i in 12:
			k.rohr(Vector3(-7.25 + i * 0.3, y, 1.08), Vector3(-7.25 + i * 0.3, y + 0.95, 1.08), 0.014, Color("#4a4248"), 4)
		k.rohr(Vector3(-7.3, y + 0.95, 1.08), Vector3(-3.9, y + 0.95, 1.08), 0.022, Color("#4a4248"), 5)
		for s: float in [-7.2, -4.0]:
			k.rohr(Vector3(s, y, 1.05), Vector3(s, y - 0.9, 0.08), 0.025, Color("#3a3438"), 4)
		k.quader(Vector3(-5.6, y + 0.05, 0.1), Vector3(0.95, 2.0, 0.1), Color("#5a3a34"))
		k.pflanze(Vector3(-4.4, y + 0.06, 0.7), 0.5)
	_fallrohr(k, -11.8, 6.9)
	_fallrohr(k, 4.0, 6.9)
	_klima(k, Vector2(-1.6, 2.2))
	_klima(k, Vector2(11.9, 5.0))
	_efeu(k, 14.6, 7.0, 2.6, 3.4)
	_efeu(k, 3.2, 7.0, 1.6, 1.8)
	k.plakat(Vector2(-2.9, 1.75), Vector2(0.8, 1.1), Color("#c8a83a"), Color("#8a2a5a"), 0, 3)
	k.plakat(Vector2(-3.8, 1.65), Vector2(0.75, 1.0), Color("#a83a4a"), Color("#f0d060"), 2, -4)
	k.lage = k.lage.translated_local(Vector3(0, 0, 0.05))
	k.plakat(Vector2(4.9, 1.6), Vector2(0.8, 1.1), Color("#3a7a8a"), Color("#f0a040"), 1, 2)
	k.plakat(Vector2(-13.9, 1.9), Vector2(0.9, 1.2), Color("#c05a30"), Color("#2a2a4a"), 1, -3)
	# Leitung zum Sicherungskasten
	k.quader(Vector3(-0.6 - 2.3, 2.6, 0.08), Vector3(0.4, 0.55, 0.14), Color("#7a8078"))
	k.kabel(Vector3(-2.9, 3.1, 0.06), Vector3(-10.5, 3.3, 0.06), 0.16, Color("#1a161c"))


static func _westen(k: Kulisse) -> void:
	# Zum Vorplatz: lokal x = -z
	k.stelle(Vector3(-19.85, 0, 0), 90)
	# Niedrig ist sie vor dem Dach der Pfandgarage und am Absatz der Außentreppe
	for s: Array in [[-15.8, -1.5, 5.0, [[-10.5, 4.6, 3.4]]], [-1.5, 1.5, PlatzEbenen.DACH, []], [1.5, 2.4, 5.0, []], [2.4, 3.9, PlatzEbenen.DACH, []]]:
		_mauer(k, s[0], s[1], s[2], Color("#6e5248"), Color("#8c8070"), s[3])
	k.lage = k.lage.translated_local(Vector3(0, 0, 0.05))
	# Gemaltes: Auge mit Tränen und Pfeil
	var o := Vector2(-0.4, 2.7)
	var auge := func(g: float, z: float, ton: Color) -> void:
		k.vieleck(PackedVector2Array([o + Vector2(-1.3, 0) * g, o + Vector2(-0.6, -0.55) * g, o + Vector2(0.5, -0.6) * g, o + Vector2(1.3, 0) * g, o + Vector2(0.5, 0.6) * g, o + Vector2(-0.6, 0.58) * g]), z, ton)
	auge.call(1.14, 0.012, Color("#3ad0c0"))
	auge.call(1.0, 0.015, Color("#efe4d0"))
	k.klecks(o, Vector2(0.86, 0.86), 0.018, Color("#e0508a"), 11)
	k.klecks(o, Vector2(0.4, 0.4), 0.021, Color("#1a1018"), 9)
	k.klecks(o + Vector2(0.12, 0.13), Vector2(0.13, 0.13), 0.024, Color("#ffffff"), 7)
	for i in 5:
		k.schliere(o + Vector2(-0.6 + i * 0.32, -0.5), 0.09, k.zufall.randf_range(0.5, 1.3), 0.016, Color("#3ad0c0"))
	k.plakat(Vector2(2.6, 1.7), Vector2(0.9, 1.2), Color("#b8436a"), Color("#f0d060"), 2, -3)
	k.plakat(Vector2(-7.2, 1.7), Vector2(0.9, 1.2), Color("#3a6a9a"), Color("#f0c050"), 0, 4)
	k.lage = k.lage.translated_local(Vector3(0, 0, -0.05))
	_fallrohr(k, 1.6, 4.9)
	_efeu(k, -14.4, 5.0, 2.4, 2.8)
	_efeu(k, 0.4, 5.0, 1.8, 0.9)
	_efeu(k, -5.4, 5.0, 1.5, 2.4)
	_klima(k, Vector2(-3.3, 3.7))
	# Laderampe hinter der Mauer: die Außenseite
	k.stelle(Vector3(-20.15, 0, 0), -90)
	_mauer(k, 1.5, 15.8, 5.0, Color("#6e5248"), Color("#7c766e"), [[10.5, 4.6, 3.4]])
	_mauer(k, -2.4, -1.5, 5.0, Color("#6e5248"), Color("#7c766e"))
	k.stelle(Vector3(-32, 0, -3.85))
	_mauer(k, -2.0, 11.9, 6.0, Color("#6a5450"), Color("#7c7670"), [[-0.3, 2.7, 4.0]])
	for x: float in [1.0, 4.5]:
		_fenster(k, Vector2(x, 4.2), Vector2(1.3, 1.0), x > 0.0, Color("#a8d8ff"))
	_fallrohr(k, 8.0, 5.9)
	_klima(k, Vector2(1.8, 2.6))


## Enger Hinterhof, in dem alles anfängt
static func _hof(k: Kulisse) -> void:
	var rot := Color("#7e5040")
	k.stelle(Vector3(-19.85, 0, 0), 90)
	_mauer(k, 4.15, 15.8, 5.0, Color("#6e5248"), Color("#8c8070"))
	_fallrohr(k, 13.8, 4.9)
	k.lage = k.lage.translated_local(Vector3(0, 0, 0.05))
	k.plakat(Vector2(8.2, 1.8), Vector2(0.9, 1.2), Color("#d8b03a"), Color("#a02848"), 1, 5)
	k.plakat(Vector2(9.2, 1.7), Vector2(0.85, 1.15), Color("#a83a5a"), Color("#f0d060"), 0, -3)
	k.plakat(Vector2(6.0, 1.9), Vector2(0.8, 1.05), Color("#2f8a94"), Color("#f0c040"), 2, -6)
	k.stelle(Vector3(-12.15, 0, 0), -90)
	_mauer(k, -15.8, -4.15, 3.0, rot, Color("#93806c"), [[-5.0, 1.9, 3.0]])
	_efeu(k, -12.6, 3.0, 2.2, 1.5)
	k.stelle(Vector3(-16, 0, -4.15), 180)
	_mauer(k, -3.85, 3.85, 5.0, rot, Color("#93806c"))
	_efeu(k, 2.2, 5.0, 2.0, 1.3)
	# Vom Vorplatz aus gesehen
	k.stelle(Vector3(-16, 0, -3.85))
	_mauer(k, -3.85, 4.15, 5.0, rot, Color("#93806c"))
	_efeu(k, 2.6, 5.0, 2.0, 1.2)
	k.stelle(Vector3(-11.85, 0, 0), 90)
	_mauer(k, 4.0, 15.8, 3.0, rot, Color("#93806c"), [[5.0, 1.9, 3.0]])
	k.lage = k.lage.translated_local(Vector3(0, 0, 0.05))
	# Krone und Kringel aus der Dose
	for p: Array in [[Vector2(9.0, 1.5), Color("#ff5fb0")], [Vector2(12.4, 1.6), Color("#5fd0ff")]]:
		var q: Vector2 = p[0]
		k.neon([], 0.0, p[1])
		var punkte := [Vector2(-0.8, -0.4), Vector2(-0.95, 0.45), Vector2(-0.4, 0.05), Vector2(0, 0.62), Vector2(0.4, 0.05), Vector2(0.95, 0.45), Vector2(0.8, -0.4), Vector2(-0.8, -0.4)] if q.x < 10.0 else [Vector2(-0.9, 0.3), Vector2(-0.3, 0.5), Vector2(-0.5, -0.3), Vector2(0.2, -0.4), Vector2(0.1, 0.4), Vector2(0.9, 0.2), Vector2(0.6, -0.4)]
		for i in punkte.size() - 1:
			var a: Vector2 = q + punkte[i]
			var b: Vector2 = q + punkte[i + 1]
			var s := (b - a).normalized().orthogonal() * 0.055
			k.vieleck(PackedVector2Array([a - s, b - s, b + s, a + s]), 0.016 + i * 0.001, p[1])
	# Müllecke am Boden
	k.stelle(Vector3.ZERO)
	k.muell(Rect2(-19.5, -15.6, 7.0, 11.2), 90, 0.004)
	for s: Array in [[Vector3(-19.1, 0, -9.6), 0.42], [Vector3(-18.9, 0, -8.9), 0.34], [Vector3(-19.3, 0, -9.1), 0.3], [Vector3(-12.8, 0, -12.9), 0.38], [Vector3(-13.0, 0, -12.2), 0.3]]:
		var r: float = s[1]
		k.drehteil(s[0], [[0.0, r * 0.8], [r * 0.5, r], [r * 1.1, r * 0.72], [r * 1.45, r * 0.18], [r * 1.6, r * 0.24]], k.schwanke(Color("#33303c"), 0.2), 7)
	for i in 3:
		k.stelle(Vector3(-19.55 + i * 0.05, 0, -13.9 + i * 0.12), 90, 0, 0)
		k.lage = k.lage * Transform3D(Basis(Vector3.RIGHT, -0.12 - i * 0.04), Vector3.ZERO)
		for b in 5:
			k.quader(Vector3(0, 0.05 + b * 0.23, 0), Vector3(1.15, 0.12, 0.025), k.schwanke(Color("#8a6238"), 0.2))
		for x: float in [-0.5, 0.0, 0.5]:
			k.quader(Vector3(x, 0.03, -0.05), Vector3(0.09, 1.1, 0.07), Color("#6a4a2a"))


static func _sueden(k: Kulisse) -> void:
	k.stelle(Vector3(12.5, 0, 15.85), 180)
	_mauer(k, -7.3, 7.3, 2.2, Color("#75605a"), Color("#8d8a88"))
	_efeu(k, -5.2, 2.2, 2.4, 0.9)
	_efeu(k, 5.8, 2.2, 1.8, 1.2)
	k.stelle(Vector3(12.5, 0, 16.15))
	_mauer(k, -7.5, 7.5, 2.2, Color("#75605a"), Color("#8d8a88"))
	k.stelle(Vector3(31, 0, -15.85))
	_mauer(k, -11.0, 11.0, 7.0, Color("#6e4a44"), Color("#7c6e68"))
	for x: float in [-8.0, -4.0, 0.0, 5.0]:
		for y: float in [2.4, 5.2]:
			_fenster(k, Vector2(x, y), Vector2(1.1, 1.4), int(x + y) % 3 != 0)
	_efeu(k, 7.4, 7.0, 3.0, 4.4)
	k.stelle(Vector3(20.15, 0, 0), 90)
	_mauer(k, -15.8, 15.8, 7.0, ZIEGEL, PUTZ, [[-1.0, 3.8, 3.6]])
	for x: float in [-12.0, -7.0, 4.0, 9.0]:
		_fenster(k, Vector2(x, 4.8), Vector2(1.0, 1.35), x < 0.0)
	_efeu(k, 7.0, 7.0, 3.2, 4.6)
	_efeu(k, -9.6, 7.0, 2.2, 3.0)


# --- Oben ------------------------------------------------------------------

static func _ketten(k: Kulisse) -> void:
	var mitte := Vector3(8, 4.75, 1.5)
	for z: Array in [[Vector3(3.2, 5.0, -15.4), mitte, 0.75], [Vector3(-7, 4.7, 12), Vector3(-12, 4.7, 2), 0.6], [mitte, Vector3(19.7, 4.9, -3.6), 0.7], [Vector3(-12, 4.7, 2), Vector3(-6.5, 5.1, -15.4), 0.8], [Vector3(11.0, 5.0, -15.4), Vector3(19.7, 4.6, -11.0), 0.45]]:
		k.lichterkette(z[0], z[1], z[2], WARM + ([BUNT[0], BUNT[2]] as Array[Color]), 0.55)
	# Lichthof unter jeder Laterne
	for p: Vector3 in [Vector3(-7, 0, 12), Vector3(8, 0, 1.5), Vector3(-12, 0, 2)]:
		k.quader(p + Vector3(0, 1.5, 0.09), Vector3(0.24, 0.32, 0.012), Color("#e8dcc0"))
		k.quader(p + Vector3(0.02, 1.2, 0.09), Vector3(0.2, 0.26, 0.012), Color("#e0b84a"))


## Sterne, Mond und ein paar Wolken weit draußen, je ein Netz ohne Licht und Nebel
static func _himmel() -> Node3D:
	var n := MeshInstance3D.new()
	n.name = "Himmel"
	var z := RandomNumberGenerator.new()
	z.seed = 21
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var flaeche := func(richtung: Vector3, ecken: int, r: float, weit: float, ton: Color, flach := 1.0) -> void:
		var b := Basis.looking_at(richtung)
		var o := richtung * weit
		st.set_color(ton)
		for i in ecken:
			for v: Vector3 in [Vector3.ZERO, Vector3(cos(TAU * i / ecken), sin(TAU * i / ecken) * flach, 0) * r, Vector3(cos(TAU * (i + 1) / ecken), sin(TAU * (i + 1) / ecken) * flach, 0) * r]:
				st.add_vertex(o + b * v)
	for i in 420:
		var w := z.randf() * TAU
		var h := asin(z.randf_range(0.12, 0.98))
		var gross := 0.10 + pow(z.randf(), 5.0) * 0.32
		flaeche.call(Vector3(cos(w) * cos(h), sin(h), sin(w) * cos(h)), 4, gross, 150.0, [Color("#fff4e0"), Color("#c8d4ff"), Color("#ffd8c0")][i % 3] * z.randf_range(0.45, 1.0))
	# Mond mit Kratern über dem Club
	var m := Vector3(-0.42, 0.52, -0.74).normalized()
	flaeche.call(m, 14, 11.5, 149.0, Color("#262048"))
	flaeche.call(m, 14, 9.0, 148.0, Color("#3a3058"))
	flaeche.call(m, 11, 6.4, 147.0, Color("#ffe9c0"))
	var b := Basis.looking_at(m)
	for c: Array in [[Vector2(-2.2, 1.6), 1.4], [Vector2(1.8, -1.4), 1.9], [Vector2(2.6, 2.4), 0.9], [Vector2(-1.6, -3.0), 1.0]]:
		flaeche.call((m * 146.0 + b * Vector3(c[0].x, c[0].y, 0)).normalized(), 7, c[1], 146.0, Color("#dcbf92"))
	# Flache Wolkenbänke, von unten rosa vom Club
	for i in 13:
		var w := -PI / 2.0 + (i - 6) * 0.46 + z.randf_range(-0.15, 0.15)
		var h := z.randf_range(0.16, 0.42)
		for t in 4:
			var r := Vector3(cos(w + t * 0.05), sin(h) + (t % 2) * 0.02, sin(w + t * 0.05)).normalized()
			flaeche.call(r, 8, z.randf_range(6.0, 13.0), 144.0 - t * 0.5 - i * 0.02, Color("#2c1f48").lerp(Color("#4a2a58"), t / 3.0), 0.24)
	n.mesh = st.commit()
	var s := StandardMaterial3D.new()
	s.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	s.vertex_color_use_as_albedo = true
	s.vertex_color_is_srgb = true
	s.disable_fog = true
	s.cull_mode = BaseMaterial3D.CULL_DISABLED
	n.material_override = s
	n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return n
