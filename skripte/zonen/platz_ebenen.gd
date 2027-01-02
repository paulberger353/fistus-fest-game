class_name PlatzEbenen
extends RefCounted
## Zweite Höhe rund um den Vorplatz: Außentreppe, Dach der Pfandgarage, Laderampe mit Auffahrt und der Pavillon.
## Dazu die Räume und Entdeckungen für die Karte.

const DACH := 3.4
const RAMPE := 1.2
const PAVILLON := 0.6
const GELAENDER := 1.1
const STAHL := Color("#5c6470")
const BETON := Color("#6a6764")

## Name, von, bis, Boden, Decke
const RAEUME := [
	["hinterhof", Vector2(-20, -16), Vector2(-12, -4), 0.0, 5.0],
	["eingang", Vector2(2, -16), Vector2(14, -5), 0.0, 5.0],
	["schlange", Vector2(-12, -16), Vector2(2, -5), 0.0, 5.0],
	["platzmitte", Vector2(-12, -5), Vector2(14, 3), 0.0, 5.0],
	["imbiss", Vector2(14, -16), Vector2(20, 3), 0.0, 5.0],
	["parkplatz", Vector2(0, 3), Vector2(20, 16), 0.0, 5.0],
	["haltestelle", Vector2(-12, 3), Vector2(0, 16), 0.0, 5.0],
	["dixis", Vector2(-20, -2.4), Vector2(-12, 16), 0.0, 5.0],
	["aussentreppe", Vector2(-20, -4), Vector2(-12, -2.4), 1.7, 5.0],
	["dach", Vector2(-26, -4), Vector2(-20, 2), DACH, 5.0],
	["laderampe", Vector2(-34, -4), Vector2(-26, -1.2), RAMPE, 5.0],
	["lieferhof", Vector2(-34, -1.2), Vector2(-20, 16), 0.0, 5.0],
	["park", Vector2(20, -16), Vector2(34, 16), 0.0, 5.0],
	["pavillon", Vector2(25.5, -6.5), Vector2(30.5, -1.5), PAVILLON, 3.0],
	["strasse", Vector2(-34, 16), Vector2(34, 28), 0.0, 5.0],
]
const ENTDECKUNGEN := [
	["penthouse", Vector3(-23, DACH, -1), 2.2],
	["falschlieferung", Vector3(-29.2, RAMPE, -1.6), 1.8],
	["akkord", Vector3(28, PAVILLON, -5), 2.6],
	["tomaten", Vector3(27, 0, -13.4), 2.2],
	["baugrube", Vector3(8, 0, 22.5), 3.2],
	["fahrplan", Vector3(-11, 0, 18.4), 2.4],
	["leergut", Vector3(-14.5, 0, 14), 2.0],
]
## Vor der Tür, Lieferhof, Westplatz, Parkwiese
const KAMPFPLAETZE: Array[Rect2] = [Rect2(3, -14, 9, 9), Rect2(-31, 4, 8, 8), Rect2(-13, 3, 8, 8), Rect2(22, 3, 8, 8)]

const KIES := Color("#6c675f")
const BUNT: Array[Color] = [Color("#ff5fb0"), Color("#ffc24a"), Color("#4fe0d0"), Color("#ff7a3a")]

var bau: Bau
## Alle Geländer als Strecken, gezeichnet werden sie in einem Netz
var _stangen: Array[PackedVector3Array] = []


func _init(bau_: Bau) -> void:
	bau = bau_


func baue() -> void:
	_treppe()
	_dach()
	_laderampe()
	_pavillon()
	for t: Array in [["gelaender", _male_gelaender], ["garage", _male_garage], ["treppe", _male_treppe], ["rampe", _male_rampe], ["penthouse", _male_penthouse], ["pavillon", _male_pavillon]]:
		var k := Node3D.new()
		k.name = "Ebene_" + t[0]
		bau.zone.add_child(k)
		Kulisse.haenge_an(k, Kulisse.hole("ebene_" + t[0], hash(t[0]) % 1000, t[1]), t[0] != "gelaender")
	for r: Array in RAEUME:
		bau.raum("raum." + r[0], r[1], r[2], r[3], r[4])
	for e: Array in ENTDECKUNGEN:
		bau.entdeckung("entdeckung." + e[0], e[1], e[2])
	bau.riss.kampfplaetze.assign(KAMPFPLAETZE)
	bau.marke("raum.eingang", Vector3(6, 0, -16), Vector2(2.2, 0.6), "wahrzeichen")
	bau.marke("raum.imbiss", Vector3(17.6, 0, -7), Vector2(2.4, 5.0))
	bau.marke("raum.haltestelle", Vector3(-4, 0, 14.6), Vector2(4.0, 1.2))


## Füße auf y = ab. Fest ist es bis oben hin, damit niemand hindurchfällt.
func gelaender(von: Vector2, bis: Vector2, ab: float, bis_hoehe := -1.0) -> void:
	var ende := ab if bis_hoehe < 0.0 else bis_hoehe
	var a := Vector3(von.x, ab, von.y)
	var e := Vector3(bis.x, ende, bis.y)
	var weg := e - a
	var flach := Vector3(weg.x, 0, weg.z)
	var b := bau.sperre(Vector3.ZERO, Vector3(flach.length(), GELAENDER, 0.08))
	b.position = Vector3((a.x + e.x) / 2.0, minf(ab, ende), (a.z + e.z) / 2.0)
	b.rotation.y = atan2(-flach.z, flach.x)
	if ab != ende:
		(b.get_child(0) as CollisionShape3D).shape = _schraeg(flach.length(), ab, ende)
		b.get_child(0).position = Vector3.ZERO
	_stangen.append(PackedVector3Array([a, e]))


## Geländer an der Schräge: ein Vieleck mit Dicke, unten bis zum Boden des niedrigen Endes
func _schraeg(lang: float, ab: float, ende: float) -> ConvexPolygonShape3D:
	var f := ConvexPolygonShape3D.new()
	var tief := minf(ab, ende)
	var punkte := PackedVector3Array()
	for z: float in [-0.04, 0.04]:
		for p: Array in [[-lang / 2.0, ab], [lang / 2.0, ende]]:
			punkte.append(Vector3(p[0], p[1] - tief, z))
			punkte.append(Vector3(p[0], p[1] - tief + GELAENDER, z))
	f.points = punkte
	return f


## Unter einer Schräge ist zu, sonst läuft jemand darunter und klemmt fest
func _fuelle(unten: Vector3, oben: Vector3, breite: float, stuecke := 6) -> void:
	for i in stuecke:
		var m := unten.lerp(oben, (i + 0.5) / stuecke)
		var hoch := unten.lerp(oben, float(i) / stuecke).y - 0.34
		if hoch < 0.1:
			continue
		var weg := oben - unten
		bau.sperre(Vector3(m.x, 0, m.z), Vector3(absf(weg.x) / stuecke, hoch, breite) if absf(weg.x) > absf(weg.z) else Vector3(breite, hoch, absf(weg.z) / stuecke))


func _treppe() -> void:
	var unten := Vector3(-12.6, 0, -3.13)
	var oben := Vector3(-18.2, DACH, -3.13)
	bau.treppe(unten, oben, 1.44, STAHL, true, false)
	_fuelle(unten, oben, 1.44)
	# Absatz und das Stück durch die Mauer
	bau.sperre(Vector3(-19.1, 0, -3.13), Vector3(1.8, DACH, 1.44))
	gelaender(Vector2(-12.9, -2.4), Vector2(-18.2, -2.4), 0.18, DACH)
	gelaender(Vector2(-18.2, -2.4), Vector2(-19.85, -2.4), DACH)
	bau.licht(Vector3(-18.9, 4.9, -3.4), Color("#ff4030"), 1.6, 5.0)
	bau.tafel(Texte.alle("schild.aussentreppe")[0], Vector3(-13.6, 2.3, -3.775), 0, 0.12, Color("#f3efe9"), Color("#2c7a4a"), "blech", 1.6)


func _dach() -> void:
	# Die Garage ist zu, begehbar ist nur das Dach
	bau.sperre(Vector3(-23, 0, -1), Vector3(6, DACH, 6))
	gelaender(Vector2(-26, 1.95), Vector2(-20.15, 1.95), DACH)
	gelaender(Vector2(-25.95, -2.6), Vector2(-25.95, 1.95), DACH)
	gelaender(Vector2(-20.0, -1.5), Vector2(-20.0, 1.5), DACH)
	bau.sperre(Vector3(-24.9, DACH, -0.9), Vector3(1.5, 1.2, 1.9))
	bau.sperre(Vector3(-23.1, DACH, 0.95), Vector3(1.5, 0.3, 1.5))
	bau.sperre(Vector3(-21.4, DACH, 1.5), Vector3(0.5, 0.8, 0.5))
	bau.sperre(Vector3(-25.4, DACH, 1.4), Vector3(0.5, 1.0, 0.5))
	bau.licht(Vector3(-23.4, DACH + 1.9, 0.2), Color("#ffc070"), 1.8, 5.0)
	bau.tafel(Texte.alle("schild.penthouse")[0], Vector3(-21.3, DACH + 1.12, -1.96), 180, 0.1, Color("#3a2a1c"), Color("#d8b24a"), "blech", 0.9)
	bau.tafel(Texte.alle("schild.pfandgarage")[0], Vector3(-23, 3.02, 2.16), 0, 0.2, Color("#f3efe9"), Color("#7a2a26"), "blech", 2.6)


func _laderampe() -> void:
	bau.sperre(Vector3(-30, 0, -2.6), Vector3(8, RAMPE, 2.8))
	bau.treppe(Vector3(-33.0, 0, 5.0), Vector3(-33.0, RAMPE, -1.2), 1.7, BETON, false, false)
	_fuelle(Vector3(-33.0, 0, 5.0), Vector3(-33.0, RAMPE, -1.2), 1.7, 8)
	gelaender(Vector2(-32.12, 4.6), Vector2(-32.12, -1.2), 0.08, RAMPE)
	gelaender(Vector2(-32.12, -1.24), Vector2(-30.5, -1.24), RAMPE)
	gelaender(Vector2(-27.9, -1.24), Vector2(-26.05, -1.24), RAMPE)
	bau.treppe(Vector3(-30.0, RAMPE, -3.2), Vector3(-26.0, DACH, -3.2), 1.3, STAHL, true, false)
	for i in 5:
		var hoch := (DACH - RAMPE) * i / 5.0 - 0.34
		if hoch > 0.05:
			bau.sperre(Vector3(-29.6 + i * 0.8, RAMPE, -3.2), Vector3(0.8, hoch, 1.3))
	gelaender(Vector2(-29.7, -2.52), Vector2(-26.0, -2.52), RAMPE + 0.17, DACH)
	bau.licht(Vector3(-31.6, 4.4, -2.6), Color("#cfe4ff"), 3.0, 8.0)
	bau.tafel(Texte.alle("schild.laderampe")[0], Vector3(-30.6, 2.7, -3.70), 0, 0.12, Color("#2a211c"), Color("#d8b24a"), "blech", 1.4)


func _pavillon() -> void:
	bau.sperre(Vector3(28, 0, -4), Vector3(5, PAVILLON, 5))
	bau.treppe(Vector3(28, 0, -0.1), Vector3(28, PAVILLON, -1.5), 2.2, BETON, true, false)
	bau.treppe(Vector3(28, 0, -7.9), Vector3(28, PAVILLON, -6.5), 2.2, BETON, true, false)
	for z: float in [-6.46, -1.54]:
		bau.sperre(Vector3(26.2, PAVILLON, z), Vector3(1.3, 0.9, 0.1))
		bau.sperre(Vector3(29.8, PAVILLON, z), Vector3(1.3, 0.9, 0.1))
	for x: float in [25.54, 30.46]:
		bau.sperre(Vector3(x, PAVILLON, -4), Vector3(0.1, 0.9, 4.9))
	bau.licht(Vector3(28, 2.9, -4), Color("#ffb46a"), 3.2, 7.5)


# --- Aussehen --------------------------------------------------------------

func _male_gelaender(k: Kulisse) -> void:
	k.belag = Kulisse.METALL
	for s in _stangen:
		var n := maxi(1, roundi(s[0].distance_to(s[1]) / 1.2))
		for i in n + 1:
			var p := s[0].lerp(s[1], float(i) / n)
			k.rohr(p, p + Vector3.UP * GELAENDER, 0.028, STAHL, 6)
			k.quader(p, Vector3(0.12, 0.02, 0.12), STAHL.darkened(0.2))
		for h: float in [0.38, 0.74, GELAENDER]:
			k.rohr(s[0] + Vector3.UP * h, s[1] + Vector3.UP * h, 0.03 if h == GELAENDER else 0.018, STAHL if h < GELAENDER else Color("#c8a03a"), 6)


## Stufen aus Gitterrost zwischen zwei Wangen
func _stufen(k: Kulisse, unten: Vector3, oben: Vector3, breite: float, n: int) -> void:
	var weg := oben - unten
	k.belag = Kulisse.METALL
	for i in n:
		var p := unten + Vector3(weg.x * (i + 0.5) / n, weg.y * (i + 1.0) / n, weg.z * (i + 0.5) / n)
		var tief := Vector2(weg.x, weg.z).length() / n + 0.03
		for r in 4:
			var d := (r - 1.5) / 4.0 * tief
			k.quader(p + Vector3(d if weg.x != 0.0 else 0.0, -0.05, d if weg.x == 0.0 else 0.0), Vector3(tief / 5.0, 0.045, breite) if weg.x != 0.0 else Vector3(breite, 0.045, tief / 5.0), STAHL.lightened(0.05 * (i % 2)))
		k.quader(p + Vector3(-signf(weg.x) * tief * 0.46, -0.052, 0) if weg.x != 0.0 else p + Vector3(0, -0.052, -signf(weg.z) * tief * 0.46), Vector3(0.03, 0.055, breite) if weg.x != 0.0 else Vector3(breite, 0.055, 0.03), Color("#c8a03a"))
	for s: float in [-1.0, 1.0]:
		var q := Vector3(0, 0, s * breite / 2.0) if weg.x != 0.0 else Vector3(s * breite / 2.0, 0, 0)
		var h := Vector3.UP * 0.12
		k.viereck(unten + q - h, unten + q + h, oben + q + h, oben + q - h, STAHL.darkened(0.25))
		k.viereck(oben + q - h, oben + q + h, unten + q + h, unten + q - h, STAHL.darkened(0.25))
	k.belag = -1


func _male_treppe(k: Kulisse) -> void:
	_stufen(k, Vector3(-12.6, 0, -3.13), Vector3(-18.2, DACH, -3.13), 1.44, 18)
	# Dahinter Blech, damit man nicht darunter schaut
	var blech := Color("#4a3c3a")
	for i in 9:
		var x := -13.2 - i * 0.62
		var hoch := maxf(0.0, (-12.6 - x) / 5.6 * DACH - 0.2)
		k.quader(Vector3(x, 0, -2.5), Vector3(0.58, hoch, 0.04), k.schwanke(blech, 0.12))
	k.belag = Kulisse.PUTZ
	k.quader(Vector3(-19.1, 0, -3.13), Vector3(1.8, DACH - 0.02, 1.44), BETON, 0.03)
	k.stelle(Vector3(-19.1, 0, -2.41))
	k.putzstelle(Vector2(0.2, 1.3), Vector2(0.5, 0.7), BETON, Color("#7a4638"))
	k.belag = -1
	k.stelle(Vector3.ZERO)
	# Notleuchte am Absatz
	k.quader(Vector3(-18.9, 4.55, -3.8), Vector3(0.36, 0.2, 0.12), Color("#3a3e46"))
	k.stoff = "hell"
	k.quader(Vector3(-18.9, 4.58, -3.72), Vector3(0.28, 0.13, 0.05), Color("#ff3a28"))
	k.stoff = "matt"


func _male_garage(k: Kulisse) -> void:
	k.belag = Kulisse.PUTZ
	k.quader(Vector3(-23, 0, -1), Vector3(5.96, DACH - 0.12, 5.96), BETON)
	k.quader(Vector3(-23, DACH - 0.14, -1), Vector3(6.06, 0.1, 6.06), Color("#7c766e"))
	k.belag = -1
	# Vorn: Rolltor, Rahmen, Schrammen, Bemaltes
	k.stelle(Vector3(-23, 0, 2.0))
	for i in 14:
		k.quader(Vector3(0, 0.02 + i * 0.185, 0.0), Vector3(3.2, 0.165, 0.05), k.schwanke(Color("#6c7078"), 0.08), 0.01)
	for x: float in [-1.7, 1.7]:
		k.quader(Vector3(x, 0, 0.02), Vector3(0.16, 2.7, 0.12), Color("#4a4e56"))
	k.quader(Vector3(0, 2.62, 0.04), Vector3(3.6, 0.24, 0.2), Color("#4a4e56"))
	k.klecks(Vector2(-0.6, 1.2), Vector2(0.7, 0.5), 0.057, Color("#e0508a"), 9)
	k.klecks(Vector2(-0.6, 1.22), Vector2(0.5, 0.34), 0.06, Color("#f0c84a"), 9)
	for i in 4:
		k.schliere(Vector2(-1.0 + i * 0.28, 0.85), 0.05, k.zufall.randf_range(0.2, 0.6), 0.062, Color("#e0508a"))
	k.putzstelle(Vector2(2.35, 1.0), Vector2(0.4, 0.7), BETON, Color("#7a4638"))
	k.putzstelle(Vector2(-2.4, 2.3), Vector2(0.35, 0.5), BETON, Color("#7a4638"))
	k.stelle(Vector3(-26.0, 0, 0.4), -90)
	k.putzstelle(Vector2(0.3, 1.6), Vector2(0.8, 0.9), BETON, Color("#7a4638"))
	k.plakat(Vector2(-0.9, 1.6), Vector2(0.7, 0.95), Color("#3a7a9a"), Color("#f0d060"), 3, 4)
	k.stelle(Vector3.ZERO)
	# Dachfläche: Kies mit Pappbahnen und einer Blechkante
	k.belag = Kulisse.PUTZ
	k.matte(Vector3(-23, DACH + 0.004, -1), Vector2(5.9, 5.9), KIES)
	for i in 4:
		k.matte(Vector3(-23, DACH + 0.007, -3.2 + i * 1.5), Vector2(5.8, 0.09), KIES.darkened(0.35))
	for i in 170:
		k.matte(Vector3(k.zufall.randf_range(-25.8, -20.2), DACH + 0.009, k.zufall.randf_range(-3.8, 1.8)), Vector2.ONE * k.zufall.randf_range(0.04, 0.11), k.schwanke(KIES.lightened(0.1), 0.35), i * 31.0)
	k.belag = Kulisse.METALL
	for s: Array in [[Vector3(-23, DACH, 1.95), Vector3(6, 0.12, 0.1)], [Vector3(-25.96, DACH, -0.3), Vector3(0.1, 0.12, 4.6)], [Vector3(-20.0, DACH, 0), Vector3(0.34, 0.1, 3.0)]]:
		k.quader(s[0], s[1], Color("#8a8e96"))
	k.belag = -1
	k.muell(Rect2(-25.6, -2.2, 5.2, 3.8), 24, DACH + 0.012)


func _male_rampe(k: Kulisse) -> void:
	k.belag = Kulisse.PUTZ
	k.quader(Vector3(-30, 0, -2.6), Vector3(8, RAMPE - 0.02, 2.78), BETON)
	k.fliesen(Rect2(-34, -4, 8, 2.8), RAMPE, Color("#7a7670"), 1.0)
	# Auffahrt: Schräge mit Rillen
	var u := Vector3(-33.0, 0, 5.0)
	var o := Vector3(-33.0, RAMPE, -1.2)
	for i in 12:
		var a := u.lerp(o, i / 12.0)
		var b := u.lerp(o, (i + 1) / 12.0)
		k.viereck(a + Vector3(-0.85, 0.004, 0), b + Vector3(-0.85, 0.004, 0), b + Vector3(0.85, 0.004, 0), a + Vector3(0.85, 0.004, 0), k.schwanke(Color("#726e68"), 0.08))
		k.viereck(Vector3(a.x + 0.85, 0, a.z), a + Vector3(0.85, 0, 0), b + Vector3(0.85, 0, 0), Vector3(b.x + 0.85, 0, b.z), BETON.darkened(0.15))
	k.belag = -1
	# Kante gelb-schwarz, dazu Gummipuffer
	k.stelle(Vector3(0, 0, -1.2))
	for i in 20:
		k.feld(Vector2(-33.8 + i * 0.4 + 0.2, RAMPE - 0.08), Vector2(0.4, 0.15), 0.004, Color("#c8a03a") if i % 2 else Color("#26242a"))
	k.belag = Kulisse.GUMMI
	for x: float in [-30.2, -28.2]:
		k.quader(Vector3(x, 0.55, 0.06), Vector3(0.22, 0.45, 0.14), Color("#1e1e22"), 0.03)
	k.belag = -1
	k.stelle(Vector3.ZERO)
	_stufen(k, Vector3(-30.0, RAMPE, -3.2), Vector3(-26.0, DACH, -3.2), 1.3, 12)
	for i in 6:
		var x := -29.4 + i * 0.62
		k.quader(Vector3(x, RAMPE, -2.6), Vector3(0.58, maxf(0.0, (x + 30.0) / 4.0 * 2.2 - 0.2), 0.04), k.schwanke(Color("#4a3c3a"), 0.12))
	# Rolltor der Halle, halb offen: dahinter Dunkelheit und Kisten
	k.stelle(Vector3(-32.3, RAMPE, -3.84))
	k.feld(Vector2(0, 1.2), Vector2(2.5, 2.4), 0.0, Color("#0c0a10"))
	for i in 7:
		k.quader(Vector3(0, 1.0 + i * 0.2, 0.02), Vector3(2.5, 0.18, 0.05), k.schwanke(Color("#6c7078"), 0.08), 0.01)
	for x: float in [-1.32, 1.32]:
		k.quader(Vector3(x, 0, 0.03), Vector3(0.14, 2.5, 0.12), Color("#4a4e56"))
	k.quader(Vector3(0, 2.42, 0.05), Vector3(2.8, 0.26, 0.24), Color("#4a4e56"))
	k.stoff = "hell"
	k.quader(Vector3(0.7, 3.1, 0.12), Vector3(0.9, 0.08, 0.1), Color("#e8f4ff"))
	k.stoff = "matt"
	k.stelle(Vector3.ZERO)


## Uwes Zuhause: Zelt, Planschbecken, Grill, Klingel und eine Topfpflanze, die keine Tomate ist
func _male_penthouse(k: Kulisse) -> void:
	k.stelle(Vector3(-24.9, DACH, -0.9))
	k.belag = Kulisse.STOFF
	for s: float in [-1.0, 1.0]:
		var a := Vector3(s * 0.8, 0.02, -1.0)
		var e := Vector3(s * 0.8, 0.02, 1.0)
		var f := Vector3(0, 1.25, -0.95)
		var g := Vector3(0, 1.25, 0.95)
		for i in 5:
			var v := i / 5.0
			var w := (i + 1) / 5.0
			var ton := Color("#c8663a") if i % 2 else Color("#d8943c")
			k.viereck(a.lerp(e, v), f.lerp(g, v), f.lerp(g, w), a.lerp(e, w), ton)
			k.viereck(a.lerp(e, w), f.lerp(g, w), f.lerp(g, v), a.lerp(e, v), ton.darkened(0.3))
	k.dreieck(Vector3(-0.8, 0.02, -1.0), Vector3(0.8, 0.02, -1.0), Vector3(0, 1.25, -0.95), Color("#a8502e"))
	k.dreieck(Vector3(0.8, 0.02, -1.0), Vector3(-0.8, 0.02, -1.0), Vector3(0, 1.25, -0.95), Color("#a8502e"))
	k.quader(Vector3(0, 0.01, 0.1), Vector3(1.3, 0.09, 1.7), Color("#4a5a8a"), 0.03)
	k.quader(Vector3(0.1, 0.09, -0.6), Vector3(0.5, 0.12, 0.32), Color("#d8d0c0"), 0.05, 12.0)
	k.belag = -1
	# Planschbecken mit Entenmuster
	k.stelle(Vector3(-23.1, DACH, 0.95))
	k.belag = Kulisse.GUMMI
	for r: Array in [[0.0, Color("#4a9ad0")], [0.12, Color("#f0c84a")], [0.24, Color("#4a9ad0")]]:
		k.drehteil(Vector3(0, r[0], 0), [[0.0, 0.8], [0.03, 0.86], [0.09, 0.86], [0.12, 0.8]], r[1], 14)
	k.belag = Kulisse.NASS
	k.drehteil(Vector3(0, 0.31, 0), [[0.0, 0.74], [0.052, 0.73]], Color("#3a86b0"), 14)
	k.belag = -1
	k.kugel(Vector3(0.5, 0.42, -0.32), 0.06, Color("#f0c020"), 7)
	k.kugel(Vector3(0.53, 0.5, -0.32), 0.04, Color("#f0c020"), 7)
	k.quader(Vector3(0.58, 0.485, -0.32), Vector3(0.04, 0.015, 0.03), Color("#e06a20"))
	# Grill
	k.stelle(Vector3(-21.4, DACH, 1.5))
	k.belag = Kulisse.METALL
	k.drehteil(Vector3(0, 0.55, 0), [[0.0, 0.1], [0.08, 0.22], [0.18, 0.27]], Color("#2a2a30"), 10)
	for i in 3:
		k.rohr(Vector3(0, 0.6, 0), Vector3(cos(i * TAU / 3.0), 0, sin(i * TAU / 3.0)) * 0.3, 0.014, STAHL, 5)
	for i in 7:
		k.rohr(Vector3(-0.21 + i * 0.07, 0.74, -0.2), Vector3(-0.21 + i * 0.07, 0.74, 0.2), 0.005, STAHL, 3)
	k.belag = -1
	for i in 3:
		k.rohr(Vector3(-0.12, 0.76, -0.1 + i * 0.09), Vector3(0.08, 0.76, -0.08 + i * 0.09), 0.018, Color("#5a2a1a"), 6)
	# Klingel am Pfosten
	k.stelle(Vector3(-21.3, DACH, -1.9))
	k.quader(Vector3.ZERO, Vector3(0.07, 1.45, 0.07), Color("#8a6236"))
	k.quader(Vector3(0, 0.8, -0.045), Vector3(0.12, 0.16, 0.03), Color("#c8c4b8"))
	k.kugel(Vector3(0, 0.88, -0.07), 0.022, Color("#d03028"), 7)
	k.stelle(Vector3.ZERO)
	k.pflanze(Vector3(-25.4, DACH, 1.4), 1.0, Color("#a8583a"), Color("#4c8a3c"))
	for s: Array in [[Vector3(-25.9, DACH + 2.0, 1.9), Vector3(-20.1, DACH + 1.9, 1.7)], [Vector3(-25.9, DACH + 2.0, 1.9), Vector3(-21.3, DACH + 1.45, -1.9)]]:
		k.lichterkette(s[0], s[1], 0.35, BUNT)
	k.rohr(Vector3(-25.9, DACH, 1.9), Vector3(-25.9, DACH + 2.0, 1.9), 0.03, STAHL, 6)


func _male_pavillon(k: Kulisse) -> void:
	var weiss := Color("#ded6c2")
	k.stelle(Vector3(28, 0, -4))
	k.belag = Kulisse.HOLZ
	k.quader(Vector3.ZERO, Vector3(4.96, PAVILLON - 0.03, 4.96), Color("#5a4230"))
	for i in 17:
		for s: float in [-1.0, 1.0]:
			k.quader(Vector3(-2.35 + i * 0.294, 0.02, s * 2.5), Vector3(0.26, PAVILLON - 0.06, 0.03), k.schwanke(weiss.darkened(0.2), 0.12))
			k.quader(Vector3(s * 2.5, 0.02, -2.35 + i * 0.294), Vector3(0.03, PAVILLON - 0.06, 0.26), k.schwanke(weiss.darkened(0.2), 0.12))
	k.dielen(Rect2(-2.55, -2.55, 5.1, 5.1), PAVILLON + 0.004, Color("#8a6040"), 0.24, 2.2)
	for s: float in [-1.0, 1.0]:
		for i in 3:
			k.quader(Vector3(0, 0, s * (3.9 - i * 0.46 - 0.23)), Vector3(2.2, 0.2 * (i + 1) - 0.005, 0.48), Color("#8a6040").lightened(0.05 * i), 0.01)
		# Brüstung mit Kreuzen
		for f: Array in [[Vector3(-1.8, 0, s * 2.46), 1.3, 0.0], [Vector3(1.8, 0, s * 2.46), 1.3, 0.0], [Vector3(s * 2.46, 0, -1.2), 2.4, 90.0], [Vector3(s * 2.46, 0, 1.2), 2.4, 90.0]]:
			var war := k.lage
			k.lage = war * Transform3D(Basis(Vector3.UP, deg_to_rad(f[2])), f[0] + Vector3.UP * PAVILLON)
			k.quader(Vector3(0, 0.82, 0), Vector3(f[1], 0.08, 0.11), weiss, 0.01)
			k.quader(Vector3(0, 0.08, 0), Vector3(f[1], 0.06, 0.07), weiss)
			var n := roundi(f[1] / 0.6)
			for i in n:
				var a := Vector3(-f[1] / 2.0 + f[1] * i / n, 0.12, 0)
				var e := a + Vector3(f[1] / n, 0.7, 0)
				k.rohr(a, e, 0.018, weiss, 4)
				k.rohr(Vector3(a.x, e.y, 0), Vector3(e.x, a.y, 0), 0.018, weiss, 4)
			k.lage = war
	for x: float in [-2.35, 2.35]:
		for z: float in [-2.35, 2.35]:
			k.quader(Vector3(x, PAVILLON, z), Vector3(0.17, 2.6, 0.17), weiss, 0.03)
			k.quader(Vector3(x, PAVILLON + 2.3, z), Vector3(0.3, 0.12, 0.3), weiss, 0.03)
	for s: float in [-1.0, 1.0]:
		k.quader(Vector3(0, PAVILLON + 2.45, s * 2.35), Vector3(5.0, 0.18, 0.16), weiss)
		k.quader(Vector3(s * 2.35, PAVILLON + 2.45, 0), Vector3(0.16, 0.18, 5.0), weiss)
	k.belag = Kulisse.METALL
	# Zeltdach aus grünem Blech, eine Bahn fehlt
	var spitze := Vector3(0, PAVILLON + 4.0, 0)
	for i in 4:
		var b := Basis(Vector3.UP, i * PI / 2.0)
		for j in 6:
			if i == 1 and j == 3:
				continue
			var a := b * Vector3(-2.95 + j * 5.9 / 6.0, 0, 2.95) + Vector3.UP * (PAVILLON + 2.6)
			var e := b * Vector3(-2.95 + (j + 1) * 5.9 / 6.0, 0, 2.95) + Vector3.UP * (PAVILLON + 2.6)
			var ton := k.schwanke(Color("#3f7a5e"), 0.12)
			k.dreieck(a, spitze, e, ton)
			k.dreieck(e, spitze, a, ton.darkened(0.45))
	k.kugel(spitze + Vector3.UP * 0.1, 0.13, Color("#c8a03a"), 8)
	k.belag = -1
	for i in 4:
		var b := Basis(Vector3.UP, i * PI / 2.0)
		k.lichterkette(b * Vector3(-2.7, 0, 2.7) + Vector3.UP * (PAVILLON + 2.5), b * Vector3(2.7, 0, 2.7) + Vector3.UP * (PAVILLON + 2.5), 0.3, BUNT)
	k.stelle(Vector3.ZERO)
	k.muell(Rect2(25.8, -6.2, 4.4, 4.4), 14, PAVILLON + 0.01)
