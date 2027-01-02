class_name BuehnenKulisse
extends RefCounted
## So sieht die Bühne der Zone 4 aus: Hauptbühne, Seitenbühnen, Brücke und Unterbühne. Kollisionen stehen in BuehnenPlan.

const B := BuehnenPlan.BODEN
const O := BuehnenPlan.OBEN
const U := BuehnenPlan.UNTEN
const STAHL := BackstageRaum.STAHL
const DUNKEL := BackstageRaum.DUNKEL
const HOLZ := BackstageRaum.HOLZ
const PAPIER := BackstageRaum.PAPIER
const GOLD := BackstageRaum.GOLD
const ROT := Color("#8a2430")


## Gibt die Unterbühne zurück. Sie ist nur zu sehen, wenn Fistus an einem Abgang oder unten ist.
static func stelle_auf(z: Zone) -> Node3D:
	for t: Array in [["haupt", haupt], ["ost", ost], ["west", west], ["bruecke", bruecke]]:
		_knoten(z, t[0], t[1], t[0] != "bruecke")
	var unten := _knoten(z, "unten", unterbuehne, true)
	_licht(z.bau, unten)
	return unten


static func _knoten(z: Zone, name_: String, macht: Callable, schatten: bool) -> Node3D:
	var n := Node3D.new()
	n.name = "Buehne_" + name_
	z.add_child(n)
	BackstageRaum.baue(n, "buehne_" + name_, hash(name_) % 997, macht, schatten)
	RaumFein.haenge(n, name_)
	return n


static func _wort(i: int) -> String:
	return Texte.alle("wand.buehne")[i].replace(" / ", "\n")


static func _licht(bau: Bau, unten: Node3D) -> void:
	# Hinter der Bühne ist es blau, bei den Perücken rot, auf der Brücke warm
	bau.licht(Vector3(9.6, B + 2.7, -19.6), Color("#6a90ff"), 2.0, 6.0)
	bau.licht(Vector3(10.2, B + 2.2, -14.0), Color("#6a88ff"), 1.7, 4.8)
	bau.licht(Vector3(-9.4, B + 2.6, -20.0), Color("#ff6a50"), 1.9, 6.0)
	bau.licht(Vector3(-9.4, B + 2.0, -14.7), Color("#ffd08a"), 1.7, 4.8)
	for p: Array in [[0.0, 2.3, 1.0, 5.0], [-11.7, 1.75, 2.0, 5.2], [11.7, 1.75, 2.0, 5.2]]:
		bau.licht(Vector3(p[0], O + p[1], -13.0), Color("#ffb878"), p[2], p[3])
	for p: Array in [[Vector3(0, U + 1.75, -18.4), Color("#ffc070"), 1.8, 5.6], [Vector3(-5.0, U + 1.6, -20.0), Color("#ff60b0"), 0.9, 4.0], [Vector3(5.0, U + 1.6, -17.0), Color("#ff60b0"), 0.9, 4.0]]:
		bau.licht(p[0], p[1], p[2], p[3]).reparent(unten)
	for s: float in [-1.0, 1.0]:
		bau.licht(Vector3(s * 9.0, U + 1.7, -18.5), Color("#8ab0ff"), 0.8, 3.4).reparent(unten)


# --- Hauptbühne ----------------------------------------------------------------

static func haupt(k: Kulisse) -> void:
	k.stelle(Vector3.ZERO)
	k.dielen(Rect2(-7.85, -31.8, 15.7, 19.8), B + 0.006, Color("#3f3238"), 0.34, 3.4)
	_vorderkante(k)
	_oben(k)
	# Roter Stoff an den Seiten. Vor den Portalen ist er zur Seite gerafft.
	for s: float in [-1.0, 1.0]:
		# Er beginnt hinter der Brücke, sonst hinge er in ihrem Durchgang
		for i in 62:
			var z := -13.9 - i * 0.285
			if z < -17.9 and z > -21.1:
				continue
			k.stelle(Vector3(s * (7.66 - (i % 2) * 0.12), B, z), -s * 90.0)
			k.quader(Vector3.ZERO, Vector3(0.3, 6.6, 0.1), k.schwanke(ROT, 0.14), 0.03)
		k.stelle(Vector3(s * 7.7, B, -19.5), -s * 90.0)
		# Schabracke über dem Portal, darunter eine Leiste mit Birnen
		for i in 11:
			k.quader(Vector3(-1.5 + i * 0.3, 3.02 + 0.10 * absf(sin(i * 0.63)), 0), Vector3(0.31, 3.55, 0.1), k.schwanke(ROT, 0.14), 0.03)
		k.quader(Vector3(0, 2.96, 0.07), Vector3(3.2, 0.09, 0.05), GOLD, 0.01)
		k.stoff = "hell"
		for i in 9:
			k.kugel(Vector3(-1.4 + i * 0.35, 2.94, 0.11), 0.03, Color("#ffd890"), 5)
		k.stoff = "matt"
	k.stelle(Vector3.ZERO)
	_marken(k)
	# Kabel an den Rändern entlang, die Mitte bleibt frei
	for i in 26:
		var s := 1.0 if i % 2 else -1.0
		var a := Vector3(s * k.zufall.randf_range(4.4, 7.2), B + 0.018, k.zufall.randf_range(-29.5, -14.0))
		k.kabel(a, a + Vector3(s * k.zufall.randf_range(-0.3, 0.4), 0, k.zufall.randf_range(-2.4, 2.4)), 0.0, [DUNKEL, Color("#8a3a2a"), Color("#2f4a7a")][i % 3], 0.014)
	k.muell(Rect2(-7, -31, 14, 18), 110, B + 0.012, [BuehnenPlan.KAMPF, Rect2(-2.6, -31, 5.2, 2)] as Array[Rect2])
	# Hinten: Kisten und Verstärker
	for p: Array in [[Vector3(6.9, B, -31.2), Vector3(0.95, 1.2, 0.7)], [Vector3(-7.2, B, -31.2), Vector3(0.8, 1.3, 0.7)], [Vector3(5.5, B, -31.25), Vector3(0.9, 0.8, 0.6)], [Vector3(-5.5, B, -31.25), Vector3(0.8, 1.0, 0.6)]]:
		BackstageRaum._case(k, p[0], p[1], true)
	# Ständer mit Udos Handtuch
	k.stelle(Vector3(6.1, B, -30.6), -18)
	k.quader(Vector3.ZERO, Vector3(0.5, 0.03, 0.36), DUNKEL, 0.01)
	k.rohr(Vector3(0, 0, -0.08), Vector3(0, 1.32, -0.08), 0.018, STAHL, 6)
	k.rohr(Vector3(-0.3, 1.32, -0.1), Vector3(0.3, 1.32, -0.1), 0.014, STAHL, 6)
	k.stelle(Vector3.ZERO)


static func _vorderkante(k: Kulisse) -> void:
	k.quader(Vector3(0, 0.93, -11.98), Vector3(16, 0.085, 0.12), STAHL, 0.02)
	k.stoff = "hell"
	k.quader(Vector3(0, 0.80, -11.94), Vector3(15.9, 0.045, 0.03), Color("#ff4fb4"))
	k.quader(Vector3(0, 0.12, -11.94), Vector3(15.9, 0.02, 0.03), Color("#ff9a4a"))
	k.stoff = "matt"
	for i in 10:
		k.quader(Vector3(-7.2 + i * 1.6, 0.16, -11.97), Vector3(1.5, 0.6, 0.06), Color("#2a2430"), 0.02)
		for j in 5:
			k.quader(Vector3(-7.2 + i * 1.6, 0.22 + j * 0.105, -11.93), Vector3(1.3, 0.03, 0.02), Color("#14111a"))


## Gestänge unter der Decke, Scheinwerfer an der Unterseite der Brücke, hängende Boxen vor der Bühne
static func _oben(k: Kulisse) -> void:
	k.traverse(Vector3(-7.7, 7.6, -13.0), Vector3(7.7, 7.6, -13.0), 0.34)
	for z: float in [-19.4, -26.4]:
		k.traverse(Vector3(-7.6, 7.3, z), Vector3(7.6, 7.3, z), 0.32)
	var toene := [Color("#ffd080"), Color("#ff5fc0"), Color("#5fd8ff"), Color("#ffb04a"), Color("#a07aff"), Color("#ff7a4a"), Color("#ffd080")]
	for i in 7:
		k.scheinwerfer(Vector3(-6 + i * 2.0, O - 0.42, -13.75), Vector3(-4 + i * 1.3, B, -18.5), toene[i], 1.1)
		k.scheinwerfer(Vector3(-6 + i * 2.0, 6.95, -19.4), Vector3(-5 + i * 1.6, B, -16), toene[6 - i], 1.1)
		if i % 2:
			k.scheinwerfer(Vector3(-6 + i * 2.0, 6.95, -26.4), Vector3(-5 + i * 1.6, B, -24), toene[i], 1.1)
	for s: float in [-1.0, 1.0]:
		for i in 4:
			k.stelle(Vector3(s * 7.0, 4.1 - i * 0.42, -11.75 - i * i * 0.03), -s * 8.0, i * 7.0)
			k.box(Vector3.ZERO, Vector3(1.0, 0.4, 0.5), Color("#1c1822"), Color("#8a3a6a"), 1)
		k.stelle(Vector3.ZERO)
		k.rohr(Vector3(s * 7.0, 4.5, -11.8), Vector3(s * 7.0, 7.5, -12.8), 0.02, STAHL, 4)


## Klebeband am Boden: wo wer zu stehen hat
static func _marken(k: Kulisse) -> void:
	var weiss := Color("#e8e0d0")
	for p: Array in [[Vector3(0, 0, -16.2), 0, 0.0], [Vector3(-3.0, 0, -14.2), 1, 8.0], [Vector3(3.2, 0, -18.4), 1, -10.0], [Vector3(-6.7, 0, -13.35), 2, 4.0]]:
		k.lage = Transform3D.IDENTITY
		var o: Vector3 = p[0] + Vector3.UP * (B + 0.013)
		k.matte(o, Vector2(0.42, 0.06), weiss, 45)
		k.matte(o + Vector3.UP * 0.001, Vector2(0.42, 0.06), weiss, -45)
		k.lage = Transform3D(Basis(Vector3.UP, deg_to_rad(p[2])) * Basis(Vector3.RIGHT, -PI / 2.0), o + Vector3(0, 0, 0.36))
		BackstageRaum.schreibe(k, _wort(p[1]), Vector2.ZERO, 0.17, weiss, 0.0, "blase", 2.0, 0.002)
	k.lage = Transform3D.IDENTITY


# --- Seitenbühnen ----------------------------------------------------------------

## Innenwände, Treppe, Abgang und Schilder sind auf beiden Seiten gleich, nur gespiegelt
static func _seite(k: Kulisse, s: float, dielen: Color, wand: Color) -> void:
	k.stelle(Vector3.ZERO)
	var a := BuehnenPlan.AB
	for r: Array in [[8.15, a.x, -21.85, -12.35], [a.x, a.y, -21.85, BuehnenPlan.AB_BIS], [a.x, a.y, BuehnenPlan.AB_VON, -12.35], [a.y, 12.85, -21.85, -12.35]]:
		var f := Rect2(minf(s * r[0], s * r[1]), r[2], r[1] - r[0], r[3] - r[2])
		if s > 0.0:
			k.dielen(f, B + 0.006, dielen, 0.26, 2.2)
		else:
			k.fliesen(f, B + 0.004, dielen, 0.7, dielen.lightened(0.05))
	# Wände: gestrichen bis Schulterhöhe, darüber nackte Steine. Links und rechts vertauschen sich mit der Seite.
	for w: Array in [[Vector3(s * 12.85, B, 0), -s * 90.0, [Vector2(-22, -12.35)]], [Vector3(s * 8.15, B, 0), s * 90.0, [Vector2(-22, -21.05), Vector2(-17.95, -12.35)]], [Vector3(0, B, -21.85), 0.0, [Vector2(minf(s * 8.15, s * 12.85), maxf(s * 8.15, s * 12.85))]]]:
		k.stelle(w[0], w[1])
		for q: Vector2 in w[2]:
			var von := q
			if w[1] != 0.0 and w[1] < 0.0:
				von = q
			elif w[1] > 0.0:
				von = Vector2(-q.y, -q.x)
			k.feld(Vector2((von.x + von.y) / 2.0, 0.8), Vector2(von.y - von.x, 1.6), 0.004, wand)
			k.feld(Vector2((von.x + von.y) / 2.0, 1.62), Vector2(von.y - von.x, 0.05), 0.008, wand.lightened(0.25))
			k.mauer(Vector2(von.x, 1.68), Vector2(von.y, 3.4), wand.darkened(0.3), Vector2(0.5, 0.2), 0.55)
			# Oben bleibt der Durchgang zur Brücke frei
			var auf := Vector2(von.y, von.y)
			if absf(w[0].x) > 0.0 and absf(w[0].x) < 9.0 and q.y > -13.0:
				auf = Vector2(-q.y, 13.68) if w[1] > 0.0 else Vector2(-13.68, q.y)
			for m: Array in [[von.x, auf.x, 3.4, 6.9], [auf.x, auf.y, 6.06, 6.9], [auf.y, von.y, 3.4, 6.9]]:
				k.mauer(Vector2(m[0], m[2]), Vector2(m[1], m[3]), wand.darkened(0.3), Vector2(0.8, 0.3), 0.3)
	k.stelle(Vector3(s * 10.5, B, -12.35), 180)
	k.mauer(Vector2(-2.3, 0.05), Vector2(2.3, 3.2), wand.darkened(0.2), Vector2(0.5, 0.2), 0.5)
	k.mauer(Vector2(-2.3, 3.9), Vector2(2.3, 6.9), wand.darkened(0.2), Vector2(0.8, 0.3), 0.35)
	k.stelle(Vector3.ZERO)
	# Treppe hinauf, Geländer, Absatz
	var x := s * BuehnenPlan.AUF
	var innen := s * (BuehnenPlan.AUF - BuehnenPlan.AUF_BREIT / 2.0)
	var steil := (O - B) / (BuehnenPlan.AUF_BIS - BuehnenPlan.AUF_VON)
	ClubUmbau.stufen(k, Vector3(x, B, BuehnenPlan.AUF_VON), Vector3(x, O, BuehnenPlan.AUF_BIS), BuehnenPlan.AUF_BREIT - 0.1, BuehnenPlan.GITTER, true)
	ClubUmbau.gelaender(k, Vector3(innen, B, BuehnenPlan.AUF_VON - 0.1), Vector3(innen, B, BuehnenPlan.AUF_VON + 1.3), STAHL)
	ClubUmbau.gelaender(k, Vector3(innen, B + 1.3 * steil, BuehnenPlan.AUF_VON + 1.3), Vector3(innen, O, BuehnenPlan.AUF_BIS), STAHL)
	# Abgang: Betonstufen, Geländer um das Loch, Warnstreifen davor
	var m := s * (a.x + a.y) / 2.0
	ClubUmbau.stufen(k, Vector3(m, U, BuehnenPlan.AB_BIS), Vector3(m, B, BuehnenPlan.AB_VON), a.y - a.x - 0.06, Color("#6a646a"), false)
	for g: Array in [[a.x, BuehnenPlan.AB_BIS, a.x, BuehnenPlan.AB_VON], [a.y, BuehnenPlan.AB_BIS, a.y, BuehnenPlan.AB_VON], [a.x, BuehnenPlan.AB_BIS, a.y, BuehnenPlan.AB_BIS]]:
		ClubUmbau.gelaender(k, Vector3(s * g[0], B, g[1]), Vector3(s * g[2], B, g[3]), STAHL)
	BackstageRaum._warnband(k, Vector3(s * a.x, B + 0.012, BuehnenPlan.AB_VON + 0.12), Vector3(s * a.y, B + 0.012, BuehnenPlan.AB_VON + 0.12), 0.16)
	# Schilder: über dem Abgang an der Südwand, neben der Brückentreppe an der Nordwand
	k.stelle(Vector3(m, B, -12.39), 180)
	_schild(k, _wort(3), Vector2(0, 2.35), Vector2(1.5, 0.34), Color("#2a4a8a"), Color("#f0ead8"))
	k.stelle(Vector3(x, B, -21.81))
	_schild(k, _wort(4), Vector2(0, 2.3), Vector2(1.2, 0.5), Color("#c07a20"), Color("#201a18"))
	k.stelle(Vector3.ZERO)


static func _schild(k: Kulisse, text: String, ort: Vector2, g: Vector2, grund: Color, ton: Color) -> void:
	k.kasten(Vector3(ort.x, ort.y, 0.025), Vector3(g.x, g.y, 0.03), grund)
	for s: float in [-1.0, 1.0]:
		k.schraube(Vector2(ort.x + s * (g.x / 2.0 - 0.05), ort.y + g.y / 2.0 - 0.05), 0.042)
	var zeilen := text.split("\n")
	for i in zeilen.size():
		var h := g.y / zeilen.size()
		BackstageRaum.schreibe(k, zeilen[i], Vector2(ort.x, ort.y + g.y / 2.0 - h * (i + 0.5)), h * 0.62, ton, 0.0, "titel", g.x * 0.88, 0.046)


static func ost(k: Kulisse) -> void:
	_seite(k, 1.0, Color("#5a4636"), Color("#3c4a5a"))
	# Tür zurück ins Lager, von innen verrammelt
	k.stelle(Vector3(9.4, B, -21.85))
	k.kasten(Vector3(0, 1.08, 0.03), Vector3(1.3, 2.16, 0.06), Color("#4a5a50"))
	for y: float in [0.7, 1.35]:
		k.stelle(Vector3(9.4, B + y, -21.77), 0, 0, 7.0 if y > 1.0 else -6.0)
		k.quader(Vector3.ZERO, Vector3(1.6, 0.14, 0.04), k.schwanke(HOLZ, 0.1), 0.01)
	k.stelle(Vector3(9.4, B, -21.79))
	BackstageRaum.zettel_mit(k, _wort(5), Vector2(0, 1.75), Vector2(0.62, 0.42), -3)
	# Inspizientenpult an der Wand zur Bühne: Schalter, zwei kleine Bildschirme, Holgers Ablaufplan
	k.stelle(Vector3(8.15, B, -15.6), 90)
	k.quader(Vector3(0, 0, 0.27), Vector3(1.5, 0.95, 0.5), Color("#2c3440"), 0.02)
	k.lage = k.lage * Transform3D(Basis(Vector3.RIGHT, 0.45), Vector3(0, 1.0, 0.3))
	k.quader(Vector3.ZERO, Vector3(1.5, 0.05, 0.5), Color("#3a4454"), 0.01)
	for i in 24:
		k.quader(Vector3(-0.62 + (i % 12) * 0.112, 0.05, -0.1 + (i / 12) * 0.16), Vector3(0.05, 0.03, 0.07), [Color("#c23a3a"), Color("#e0b040"), Color("#4a9a5a"), PAPIER][i * 7 % 4], 0.004)
	k.stelle(Vector3(8.15, B, -15.6), 90)
	for x: float in [-0.42, 0.42]:
		k.quader(Vector3(x, 1.3, 0.14), Vector3(0.66, 0.46, 0.2), DUNKEL, 0.03)
		k.stoff = "hell"
		k.feld(Vector2(x, 1.53), Vector2(0.56, 0.36), 0.246, Color("#3a5a78"))
		# Beide zeigen Udo
		k.feld(Vector2(x, 1.5), Vector2(0.12, 0.2), 0.248, Color("#e0c8a0"))
		k.feld(Vector2(x, 1.6), Vector2(0.17, 0.07), 0.249, Color("#e0b84a"))
		k.feld(Vector2(x, 1.55), Vector2(0.12, 0.03), 0.250, Color("#201a28"))
		k.stoff = "matt"
	k.stelle(Vector3(8.2, B, -15.6), 90)
	BackstageRaum.zettel_mit(k, _wort(6), Vector2(1.25, 1.7), Vector2(0.62, 0.85), 2)
	_schild(k, _wort(7), Vector2(0, 2.35), Vector2(1.9, 0.3), Color("#8a2430"), Color("#ffe8c0"))
	# Kabelrollen und Feuerlöscher an der Wand, darunter Kisten
	for i in 3:
		BackstageRaum._kabelrolle(k, Vector2(-1.45 - i * 0.02, 1.0 + i * 0.5), 0.2, [Color("#c25a20"), DUNKEL, Color("#2f5a8a")][i])
	BackstageRaum._feuerloescher(k, -2.1)
	k.stelle(Vector3(8.62, B, -13.0), 4)
	BackstageRaum._case(k, Vector3.ZERO, Vector3(0.7, 0.9, 0.9), true)
	# Unter der Treppe wartet Ibiza aus Pappe
	k.stelle(Vector3(12.8, B, -14.9), -90)
	k.lage = k.lage * Transform3D(Basis.from_scale(Vector3.ONE * 0.8), Vector3.ZERO)
	BackstageFlure._strandkulisse(k, 0.0)
	# Seilzüge an der Nordwand
	k.stelle(Vector3(10.7, B, -21.8))
	for i in 5:
		var x := -0.36 + i * 0.18
		k.rohr(Vector3(x, 0.2, 0.05), Vector3(x, 6.8, 0.05), 0.012, k.schwanke(Color("#c8b88a"), 0.1), 4)
		k.quader(Vector3(x, 0.55 + (i % 2) * 0.2, 0.05), Vector3(0.09, 0.34, 0.07), k.schwanke(Color("#5a5e66"), 0.15), 0.01)
	k.rohr(Vector3(-0.5, 1.1, 0.08), Vector3(0.5, 1.1, 0.08), 0.025, HOLZ, 6)
	k.stelle(Vector3.ZERO)
	k.muell(Rect2(8.4, -21.4, 1.5, 8.6), 14, B + 0.012, [] as Array[Rect2])


static func west(k: Kulisse) -> void:
	_seite(k, -1.0, Color("#5a2c3a"), Color("#6a3040"))
	# Regal mit zwölf Köpfen steht als Zerstörbares in Zone4. Hier das Schild darüber und die Stange mit zwölf gleichen Hemden
	k.stelle(Vector3(-9.6, B, -21.8))
	BackstageRaum.zettel_mit(k, _wort(8), Vector2(0, 2.35), Vector2(1.0, 0.62), 2, Color("#e8d8c0"))
	k.stelle(Vector3(-12.3, B, -14.6), 90)
	k.rohr(Vector3(-1.4, 1.75, 0), Vector3(1.4, 1.75, 0), 0.022, STAHL, 6)
	for x: float in [-1.4, 1.4]:
		k.rohr(Vector3(x, 0, 0), Vector3(x, 1.75, 0), 0.022, STAHL, 6)
		k.rohr(Vector3(x, 0.03, -0.3), Vector3(x, 0.03, 0.3), 0.02, STAHL, 6)
	for i in 12:
		BackstageRaum._bluse(k, Vector3(-1.25 + i * 0.227, 1.68, 0), Color("#d8a83a"))
	# Schminktisch mit Birnenspiegel an der Wand zur Bühne
	k.stelle(Vector3(-8.43, B, -15.4), -90)
	BackstageRaum._schminktisch(k)
	k.stelle(Vector3(-8.15, B, -15.4), -90)
	k.quader(Vector3(0, 1.05, 0.03), Vector3(1.7, 1.15, 0.05), GOLD, 0.02)
	k.feld(Vector2(0, 1.62), Vector2(1.5, 0.98), 0.062, Color("#5a5670"))
	k.feld(Vector2(-0.3, 1.7), Vector2(0.12, 1.1), 0.063, Color("#7a7690"), 24)
	BackstageRaum.schreibe(k, _wort(9), Vector2(0.18, 1.72), 0.11, Color("#c0306a"), 6, "blase", 1.2, 0.066)
	k.stoff = "hell"
	for i in 9:
		k.kugel(Vector3(-0.8 + i * 0.2, 2.16, 0.08), 0.04, Color("#ffe0a0"), 6)
	for s: float in [-1.0, 1.0]:
		for i in 5:
			k.kugel(Vector3(s * 0.8, 1.2 + i * 0.2, 0.08), 0.04, Color("#ffe0a0") if i != 2 or s > 0.0 else Color("#4a4038"), 6)
	k.stoff = "matt"
	# Hocker, Haarspray in Mengen, einzelner Schuh
	k.stelle(Vector3(-8.5, B, -13.95))
	k.walze(Vector3.ZERO, 0.17, 0.03, DUNKEL, 10)
	k.walze(Vector3(0, 0.03, 0), 0.03, 0.4, STAHL, 6)
	k.walze(Vector3(0, 0.43, 0), 0.19, 0.08, Color("#c0306a"), 10)
	k.stelle(Vector3.ZERO)
	for i in 22:
		var p := Vector3(-8.35 - k.zufall.randf() * 0.5, B, -13.9 + k.zufall.randf() * 1.3)
		if i % 4 == 0:
			k.dose(p + Vector3.UP * 0.01, [Color("#e0b84a"), Color("#d04a8a"), Color("#4ab0c8")][i % 3], true, i * 40.0)
		else:
			k.walze(p, 0.03, 0.2, [Color("#e0b84a"), Color("#d04a8a"), Color("#4ab0c8")][i % 3], 7)
			k.walze(p + Vector3.UP * 0.2, 0.02, 0.03, PAPIER, 6)
	BackstageRaum._boa(k, Vector3(-8.2, B + 2.6, -17.8), Vector3(-8.2, B + 2.3, -14.4), 0.35, Color("#e85aa0"))


# --- Lichtbrücke -------------------------------------------------------------------

static func bruecke(k: Kulisse) -> void:
	k.stelle(Vector3.ZERO)
	var b := BuehnenPlan.BRUECKE
	var ton := Color("#6a6e78")
	# Gitterrost: Längsstäbe und Querlatten auf der Platte
	for i in 7:
		k.quader(Vector3(0, O, b.position.y + 0.08 + i * 0.18), Vector3(b.size.x, 0.012, 0.03), ton.darkened(0.12 * (i % 2)))
	for i in 65:
		k.quader(Vector3(-12.8 + i * 0.4, O, b.get_center().y), Vector3(0.05, 0.016, b.size.y), ton.darkened(0.08))
	k.traverse(Vector3(-13, O - 0.42, b.end.y - 0.1), Vector3(13, O - 0.42, b.end.y - 0.1), 0.3)
	var x := BuehnenPlan.AUF - BuehnenPlan.AUF_BREIT / 2.0
	for s: float in [-1.0, 1.0]:
		ClubUmbau.gelaender(k, Vector3(s * 8.15, O, b.position.y + 0.04), Vector3(s * x, O, b.position.y + 0.04), STAHL)
		ClubUmbau.gelaender(k, Vector3(s * x, O, BuehnenPlan.AUF_BIS), Vector3(s * x, O, b.position.y + 0.04), STAHL)
	_enden(k)
	_rohrgelaender(k, -7.85, 7.85, b.position.y + 0.04)
	_rohrgelaender(k, -7.85, 7.85, b.end.y - 0.04)
	# Rückseiten der Scheinwerfer, die in den Saal leuchten, mit heißem Rand
	for i in 6:
		var o := Vector3(-6.5 + i * 2.6, O + 1.32, b.end.y + 0.1)
		k.scheinwerfer(o, Vector3(o.x * 0.7, 0, -4), [Color("#ff5fc0"), Color("#5fd8ff"), Color("#ffb04a")][i % 3], 0.9)
	# Kiste des Beleuchters: Thermoskanne, Zeitung, Klappstuhl
	k.stelle(Vector3(-12.65, O, -12.55), 0)
	k.quader(Vector3.ZERO, Vector3(0.6, 0.45, 0.34), HOLZ, 0.015)
	k.walze(Vector3(-0.2, 0.45, 0.02), 0.045, 0.24, Color("#3a6a5a"), 10)
	k.walze(Vector3(-0.2, 0.69, 0.02), 0.04, 0.05, PAPIER, 10)
	k.stelle(Vector3(-12.35, O, -12.4), 180)
	BackstageRaum.zettel_mit(k, _wort(10), Vector2(0, 1.35), Vector2(0.6, 0.36), 4)
	k.stelle(Vector3(9.8, O, -12.4), 180)
	_schild(k, _wort(11), Vector2(0, 2.0), Vector2(1.4, 0.28), Color("#d8b030"), Color("#201a18"))
	k.stelle(Vector3.ZERO)
	k.kabel(Vector3(-12.6, O + 0.03, -13.4), Vector3(12.6, O + 0.03, -13.45), 0.0, DUNKEL, 0.02)
	for i in 6:
		k.kabel(Vector3(-6.5 + i * 2.6, O + 1.3, -12.5), Vector3(-5.6 + i * 2.6, O + 0.04, -13.4), 0.2, DUNKEL, 0.012)


## An beiden Enden hängt ein Arbeitslicht, daneben der Kram des Beleuchters
static func _enden(k: Kulisse) -> void:
	for s: float in [-1.0, 1.0]:
		k.stelle(Vector3(s * 11.7, O, -12.4), 180)
		k.quader(Vector3(0, 2.0, 0.05), Vector3(0.34, 0.22, 0.08), DUNKEL, 0.02)
		k.quader(Vector3(0, 2.2, 0.1), Vector3(0.4, 0.03, 0.2), STAHL)
		k.stoff = "hell"
		k.quader(Vector3(0, 2.03, 0.1), Vector3(0.26, 0.16, 0.03), Color("#ffe2a8"))
		k.stoff = "matt"
		k.kabel(Vector3(0.1, 2.05, 0.05), Vector3(0.9 * s, 0.05, 0.05), 0.12, DUNKEL, 0.012)
		# Kabelrollen an der Außenwand
		k.stelle(Vector3(s * 12.85, O, -13.6), -s * 90.0)
		for i in 3:
			BackstageRaum._kabelrolle(k, Vector2((i - 1) * 0.52, 1.75 - (i % 2) * 0.25), 0.2, [Color("#c25a20"), Color("#2f5a8a"), Color("#4a7a4a")][i if s > 0.0 else 2 - i])
	# Ost: Ersatzscheinwerfer auf ihrer Kiste. Die Gegenseite hat die Stulle.
	k.stelle(Vector3(12.6, O, -12.6))
	BackstageRaum._case(k, Vector3.ZERO, Vector3(0.44, 0.42, 0.4), false)
	k.stelle(Vector3.ZERO)
	k.scheinwerfer(Vector3(12.58, O + 0.62, -12.68), Vector3(11.0, O + 0.9, -15.0), Color("#6a5a48"), 0.85)
	k.stelle(Vector3(10.6, O, -12.4), 180)
	BackstageRaum.zettel_mit(k, _wort(18), Vector2(0, 1.5), Vector2(0.62, 0.42), -3)
	k.stelle(Vector3(-10.6, O, -12.4), 180)
	_schild(k, _wort(11), Vector2(0, 1.95), Vector2(1.4, 0.28), Color("#d8b030"), Color("#201a18"))
	k.stelle(Vector3.ZERO)


## Drei Rohre auf Stützen
static func _rohrgelaender(k: Kulisse, a: float, e: float, z: float) -> void:
	for y: float in [0.15, 0.6, 1.08]:
		k.rohr(Vector3(a, O + y, z), Vector3(e, O + y, z), 0.022 if y < 1.0 else 0.03, STAHL.darkened(0.1), 6)
	var n := roundi((e - a) / 1.6)
	for i in n + 1:
		k.quader(Vector3(lerpf(a, e, float(i) / n), O, z), Vector3(0.05, 1.08, 0.05), STAHL.darkened(0.2))


# --- Unterbühne --------------------------------------------------------------------

static func unterbuehne(k: Kulisse) -> void:
	k.stelle(Vector3.ZERO)
	var f := BuehnenPlan.KELLER
	var decke := B - 0.4
	k.stoff = "hell"
	# Durch die Ritzen der Bühnenbretter fällt das Licht der Schau
	for i in 13:
		k.quader(Vector3(-6.3 + i * 1.05, decke - 0.006, f.get_center().y), Vector3(0.018, 0.004, 6.6), Color("#ff6ab8").lerp(Color("#ffc060"), (i % 4) / 4.0))
	k.stoff = "matt"
	# Balkenlage und Stützen
	for i in 5:
		k.quader(Vector3(0, decke - 0.17, -21.3 + i * 1.4), Vector3(13.9, 0.17, 0.12), k.schwanke(Color("#5a4230"), 0.12))
	for x: float in [-4.6, 4.6]:
		for z: float in [-20.6, -16.4]:
			k.quader(Vector3(x, U, z), Vector3(0.2, decke - U, 0.2), k.schwanke(HOLZ, 0.1), 0.015)
			k.quader(Vector3(x, U, z), Vector3(0.34, 0.08, 0.34), Color("#5a5660"), 0.01)
	for w: Array in [[Vector3(0, U, f.position.y), 0.0, 7.0], [Vector3(0, U, f.end.y), 180.0, 7.0]]:
		k.stelle(w[0], w[1])
		k.mauer(Vector2(-w[2], 0.02), Vector2(w[2], 2.15), Color("#5e565c"), Vector2(0.55, 0.24), 0.7)
	for s: float in [-1.0, 1.0]:
		k.stelle(Vector3(s * 7.0, U, 0), -s * 90.0)
		for q: Vector2 in [Vector2(-22, -19.25), Vector2(-17.75, -15)]:
			var a := q if s > 0.0 else Vector2(-q.y, -q.x)
			k.mauer(Vector2(a.x, 0.02), Vector2(a.y, 2.15), Color("#5e565c"), Vector2(0.55, 0.24), 0.7)
		# Gang zum Abgang
		k.stelle(Vector3(s * 9.2, U, BuehnenPlan.GANG))
		k.mauer(Vector2(-2.1, 0.02), Vector2(2.3, 2.1), Color("#565a64"), Vector2(0.55, 0.24), 0.6)
		k.quader(Vector3(-0.4, 1.75, 0.05), Vector3(0.22, 0.12, 0.08), DUNKEL, 0.02)
		k.stoff = "hell"
		k.quader(Vector3(-0.4, 1.77, 0.08), Vector3(0.16, 0.08, 0.04), Color("#a8c8ff"))
		k.stoff = "matt"
	k.stelle(Vector3.ZERO)
	ClubUmbau._birne(k, Vector3(0, U + 1.72, -18.4), decke)
	# Tonbandtisch: hier wohnt der Applaus
	k.stelle(Vector3(-3.0, U, -21.95))
	BackstageRaum.zettel_mit(k, _wort(12), Vector2(-0.4, 1.72), Vector2(0.8, 0.3), -3)
	for i in 14:
		k.quader(Vector3(0.75 + (i % 7) * 0.075, 0.9 + (i / 7) * 0.36, 0.12), Vector3(0.06, 0.28, 0.2), k.schwanke([Color("#8a4a30"), Color("#3a5a6a"), Color("#c0a050")][i % 3], 0.1), 0.004)
	k.quader(Vector3(0.98, 0.86, 0.14), Vector3(0.7, 0.03, 0.26), HOLZ)
	k.quader(Vector3(0.98, 1.22, 0.14), Vector3(0.7, 0.03, 0.26), HOLZ)
	# Die Versenkung klemmt: Scherenhub mit Kette, Zettel dran
	k.stelle(Vector3(3.0, U, -20.4), 6)
	k.quader(Vector3.ZERO, Vector3(1.7, 0.12, 1.3), Color("#4a4e58"), 0.02)
	k.quader(Vector3(0, 1.1, 0), Vector3(1.7, 0.1, 1.3), Color("#5a5e68"), 0.02)
	for z: float in [-0.5, 0.5]:
		k.rohr(Vector3(-0.7, 0.12, z), Vector3(0.7, 1.1, z), 0.035, GOLD.darkened(0.2), 6)
		k.rohr(Vector3(0.7, 0.12, z), Vector3(-0.7, 1.1, z), 0.035, GOLD.darkened(0.2), 6)
	k.lage = k.lage * Transform3D(Basis.IDENTITY, Vector3(0, 0, 0.68))
	BackstageRaum.zettel_mit(k, _wort(13), Vector2(0, 0.75), Vector2(0.75, 0.5), 3, Color("#e8d070"))
	# Alte Deko: Sonne, Pappstern, Kisten, Kabelsalat, Mausefalle
	k.stelle(Vector3(5.7, U, -21.2), -20)
	BackstageRaum._holzkiste(k, Vector3.ZERO, Vector3(1.0, 0.8, 0.7))
	BackstageRaum._karton(k, Vector3(0.05, 0.8, 0), Vector3(0.6, 0.42, 0.5), 12, true)
	k.stelle(Vector3(-6.0, U, -15.6), 160)
	BackstageRaum._holzkiste(k, Vector3.ZERO, Vector3(1.1, 0.7, 0.6))
	k.lage = k.lage * Transform3D(Basis(Vector3.RIGHT, -0.18), Vector3(0.1, 1.2, 0.34))
	var stern := PackedVector2Array()
	for i in 10:
		stern.append(Vector2.from_angle(PI / 2.0 + i * TAU / 10.0) * (0.62 if i % 2 == 0 else 0.27))
	for i in 5:
		k.vieleck(PackedVector2Array([Vector2.ZERO, stern[(i * 2 + 9) % 10], stern[i * 2], stern[i * 2 + 1]]), 0.02, GOLD.lightened(0.08 * (i % 2)))
	k.stelle(Vector3(2.4, U, -15.05), 180)
	BackstageRaum.schreibe(k, _wort(14), Vector2(0, 1.35), 0.26, Color("#e0d8c8"), -3, "blase", 3.4)
	BackstageRaum._kritzel(k, Vector2(1.6, 0.9), Vector2(0.7, 0.5), Color("#c04a6a"))
	k.stelle(Vector3.ZERO)
	for i in 14:
		var a := Vector3(k.zufall.randf_range(-6.4, 6.4), U + 0.02, k.zufall.randf_range(-21.4, -15.6))
		k.kabel(a, (a + Vector3(k.zufall.randf_range(-2.5, 2.5), 0, k.zufall.randf_range(-1, 1))).clamp(Vector3(-6.6, U + 0.02, -21.6), Vector3(6.6, U + 0.02, -15.4)), 0.0, [DUNKEL, Color("#8a3a2a"), Color("#2f4a7a")][i % 3], 0.016)
	k.muell(Rect2(-6.6, -21.5, 13.2, 6.2), 40, U + 0.012, [] as Array[Rect2])
	BackstageRaum._boden_dreck(k, Rect2(-6.8, -21.8, 13.6, 6.6), 6, 9, U)


# --- Einzelteile -----------------------------------------------------------------

## Zwölf Perückenköpfe auf zwei Brettern, einer ist nackt
static func peruecken(k: Kulisse) -> void:
	for y: float in [0.0, 0.62, 1.24]:
		k.quader(Vector3(0, y, 0), Vector3(1.5, 0.04, 0.36), HOLZ.lightened(0.05), 0.005)
	for x: float in [-0.74, 0.74]:
		k.quader(Vector3(x, 0, 0), Vector3(0.04, 1.8, 0.36), HOLZ)
	for i in 12:
		var o := Vector3(-0.56 + (i % 4) * 0.375, 0.04 + (i / 4) * 0.62, 0.02)
		k.walze(o, 0.05, 0.12, Color("#d8c0a8"), 7)
		k.kugel(o + Vector3(0, 0.2, 0), 0.1, Color("#d8c0a8"), 8)
		if i == 6:
			continue
		var ton := k.schwanke(Color("#e0b84a"), 0.1)
		k.kugel(o + Vector3(0, 0.25, -0.025), 0.115, ton, 8)
		for j in 7:
			var w := PI + PI * j / 6.0
			k.quader(o + Vector3(cos(w) * 0.1, 0.0, sin(w) * 0.09 - 0.01), Vector3(0.055, 0.24, 0.045), ton.darkened(0.05 * (j % 3)), 0.01)


static func tonband(k: Kulisse) -> void:
	k.quader(Vector3(0, 0, 0), Vector3(1.3, 0.75, 0.6), HOLZ, 0.015)
	k.quader(Vector3(0, 0.75, -0.02), Vector3(0.9, 0.5, 0.28), Color("#8a8f98"), 0.02)
	for x: float in [-0.22, 0.22]:
		k.drehteil(Vector3(x, 1.06, 0.125), [[0.0, 0.17], [0.02, 0.17]], Color("#4a2c24"), 14, Basis(Vector3.RIGHT, PI / 2.0))
		k.drehteil(Vector3(x, 1.06, 0.147), [[0.0, 0.07], [0.012, 0.07]], PAPIER, 10, Basis(Vector3.RIGHT, PI / 2.0))
	for i in 5:
		k.quader(Vector3(-0.24 + i * 0.12, 0.79, 0.13), Vector3(0.07, 0.05, 0.03), DUNKEL if i != 2 else Color("#c23a3a"), 0.005)
	k.lage = Transform3D(Basis.IDENTITY, Vector3(0, 0, 0.31))
	BackstageRaum.zettel_mit(k, _wort(15), Vector2(-0.3, 0.5), Vector2(0.5, 0.17), -2)
	BackstageRaum.zettel_mit(k, _wort(16), Vector2(0.3, 0.47), Vector2(0.55, 0.17), 3)
	k.lage = Transform3D.IDENTITY


## Zeigt nach +z, also über die Menge
static func kanone(k: Kulisse) -> void:
	k.belag = Kulisse.METALL
	k.quader(Vector3(0, 0, 0), Vector3(0.44, 0.05, 0.4), DUNKEL, 0.01)
	for x: float in [-0.17, 0.17]:
		k.quader(Vector3(x, 0.05, 0), Vector3(0.04, 0.85, 0.12), STAHL)
	k.drehteil(Vector3(0, 0.62, -0.28), [[0.0, 0.05], [0.04, 0.12], [0.35, 0.12], [0.36, 0.14], [0.72, 0.15], [0.74, 0.17], [0.8, 0.17]], Color("#c0306a"), 12, Basis(Vector3.RIGHT, deg_to_rad(52)))
	k.belag = -1
	for i in 9:
		k.kasten(Vector3(k.zufall.randf_range(-0.3, 0.3), 0.012, k.zufall.randf_range(-0.3, 0.2)), Vector3(0.05, 0.004, 0.03), [GOLD, Color("#4ab0c8"), Color("#e85aa0")][i % 3], Basis(Vector3.UP, i * 1.3))
	k.stelle(Vector3(0, 0, -0.07), 180)
	BackstageRaum.zettel_mit(k, _wort(17), Vector2(0, 0.42), Vector2(0.52, 0.22), -3)
	k.stelle(Vector3.ZERO)


static func stulle(k: Kulisse) -> void:
	k.quader(Vector3.ZERO, Vector3(0.26, 0.006, 0.2), PAPIER, 0.0, 14)
	var brot := Color("#a87844")
	for i in 2:
		k.quader(Vector3(0, 0.006 + i * 0.045, 0), Vector3(0.15, 0.024, 0.11), brot, 0.008, 8)
	k.quader(Vector3(0, 0.03, 0), Vector3(0.16, 0.012, 0.115), Color("#e0b0a0"), 0.0, 5)
	k.quader(Vector3(0.005, 0.042, 0), Vector3(0.155, 0.009, 0.118), Color("#e8c84a"), 0.0, 11)
	# Bissspur
	for i in 3:
		k.kugel(Vector3(0.075, 0.03, -0.03 + i * 0.03), 0.022, PAPIER.darkened(0.1), 5)
