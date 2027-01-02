class_name RaumFein
## Die kleinen Dinge in den Anbauten des Clubs: Empore, Kühlraum, Leergut, Spielecke und Gasse. Dazu die Verteilung für alles
## aus MoebelFein und BuehnenseitenFein. Keine Kollision, kein Schatten. Die Netze liegen fertig in modelle/raum_fein.res.
## Neu backen nach Änderungen an den Quellen: quellen/raum_netze.gd

const LAGER := "raum_fein"
## Ändert sich eine davon, muss neu gebacken werden
const QUELLEN := ["res://skripte/welt/kulisse.gd", "res://skripte/welt/feinbau.gd", "res://skripte/welt/netzlager.gd",
	"res://skripte/zonen/raum_fein.gd", "res://skripte/zonen/moebel_fein.gd", "res://skripte/zonen/buehnenseiten_fein.gd", "res://skripte/ablauf/pultsaal_fein.gd", "res://skripte/zonen/hallen_fein.gd", "res://skripte/zonen/wandwerk.gd"]
const STAHL := ClubKulisse.STAHL
const SCHWARZ := ClubKulisse.SCHWARZ
const MESSING := ClubKulisse.MESSING
const HOLZ := ClubKulisse.HOLZ
const DUNKELHOLZ := ClubKulisse.DUNKELHOLZ
const CHROM := MoebelFein.CHROM
const PAPIER := MoebelFein.PAPIER
const OBEN := ClubAnbauten.OBEN
const EIS := Color("#d8f0fa")


## Wo, Name, Sichtweite in Metern, Kachel in Metern, Bauplan. wo: Knoten aus ClubAnbauten oder Teil der Bühne
static func stuecke() -> Array:
	return [
		["empore", "empore_gelaender", 26.0, 9.0, _empore_gelaender], ["empore", "empore_unten", 20.0, 8.0, _empore_unten], ["empore", "empore_oben", 13.0, 7.0, _empore_oben],
		["kuehl", "kuehlraum", 14.0, 9.0, _kuehl], ["leergut", "leergutgang", 14.0, 9.0, _leergut], ["spiel", "spielecke", 16.0, 9.0, _spiel], ["gasse", "gassenkram", 18.0, 9.0, _gasse],
		["haenger_klub", "haenger_klub", 26.0, 30.0, BuehnenseitenFein.haenger_klub], ["haupt", "haenger_fest", 28.0, 30.0, BuehnenseitenFein.haenger_fest],
		["ost", "seite_ost", 20.0, 9.0, BuehnenseitenFein.ost], ["west", "seite_west", 20.0, 9.0, BuehnenseitenFein.west],
		["bruecke", "lichtbruecke", 22.0, 9.0, BuehnenseitenFein.bruecke], ["unten", "unterbuehne", 16.0, 8.0, BuehnenseitenFein.unten],
		["halle", "wandschmuck", 24.0, 7.5, HallenFein.waende], ["halle", "blechdecke", 24.0, 8.0, HallenFein.decke], ["halle", "papierketten", 30.0, 10.0, HallenFein.schmuck],
		["halle", "maserung", 15.0, 7.5, HallenFein.boden], ["hof", "hofschmuck", 22.0, 8.0, HallenFein.hof],
		["pultsaal", "pultsaal", 34.0, 12.0, PultsaalFein.saal]]


## Verfeinerung für etwas, das umfallen oder fliegen kann: Name, Bauplan
static func dinge() -> Dictionary:
	return {"stehtisch_0": MoebelFein.stehtisch, "stehtisch_1": MoebelFein.stehtisch, "stehtisch_2": MoebelFein.stehtisch, "stehtisch_3": MoebelFein.stehtisch,
		"buffet": MoebelFein.buffet, "sofa": MoebelFein.sofa, "kicker": MoebelFein.kicker, "automat": MoebelFein.automat, "merch": MoebelFein.merch, "lichtpult": MoebelFein.lichtpult,
		"sperrmuell": MoebelFein.sperrmuell, "boxenturm": MoebelFein.boxenturm, "schlagzeug": MoebelFein.schlagzeug}


static func lade() -> void:
	Netzlager.verteile(Netzlager.hole(LAGER, QUELLEN))


## Hängt alles für diesen Ort unter wurzel, dann verschwindet es auch mit ihm
static func haenge(wurzel: Node3D, wo: String) -> void:
	var fertig: Dictionary = Netzlager.hole(LAGER, QUELLEN).get("kacheln", {})
	for s: Array in stuecke():
		if s[0] != wo:
			continue
		var n := Node3D.new()
		n.name = "Fein_" + s[1]
		wurzel.add_child(n)
		for t: Dictionary in fertig[s[1]] if fertig.has(s[1]) else baue(s):
			Kulisse.haenge_an(n, t, false, s[2])


static func baue(s: Array) -> Array:
	var k := Kulisse.new(hash(s[1]) % 1000)
	s[4].call(k)
	return Netzlager.kacheln(k.netze(), s[3])


static func dazu(name_: String, weite := 18.0) -> Node3D:
	lade()
	var n := Node3D.new()
	Kulisse.haenge_an(n, Kulisse.hole("raumfein_" + name_, hash(name_) % 1000, dinge()[name_]), false, weite)
	return n


# --- Hilfen ------------------------------------------------------------------------

static func _r(k: Kulisse, a: float, b: float) -> float:
	return k.zufall.randf_range(a, b)


## Tropfen an einer senkrechten Fläche, in Wandlage
static func _tropfen(k: Kulisse, o: Vector2, z: float, r: float, ton := EIS) -> void:
	k.dreieck(Vector3(o.x - r, o.y, z), Vector3(o.x, o.y + r * 2.2, z), Vector3(o.x, o.y, z + r), ton)
	k.dreieck(Vector3(o.x, o.y, z + r), Vector3(o.x, o.y + r * 2.2, z), Vector3(o.x + r, o.y, z), ton.lightened(0.2))
	k.dreieck(Vector3(o.x - r, o.y, z), Vector3(o.x, o.y, z + r), Vector3(o.x, o.y - r, z), ton.darkened(0.1))
	k.dreieck(Vector3(o.x, o.y, z + r), Vector3(o.x + r, o.y, z), Vector3(o.x, o.y - r, z), ton)


## Spinnwebe in einer Ecke: a und b sind die Enden der beiden Schenkel, o der Winkel
static func _webe(k: Kulisse, o: Vector3, a: Vector3, b: Vector3) -> void:
	var ton := Color("#9a96a0")
	for i in 5:
		var t := (i + 1) / 5.0
		k.rohr(o.lerp(a, t), o.lerp(b, t) - (b - o) * 0.06 * t, 0.0013, ton, 3)
	for i in 4:
		k.rohr(o, a.lerp(b, i / 3.0), 0.0011, ton, 3)


## Backsteinwand in Wandlage: Dübel, Nägel mit Schnur, Plakatreste, Putznasen, Moos am Fuß. frei: Bereiche ohne alles
static func _wandspuren(k: Kulisse, a: float, e: float, hoch: float, dicht := 1.0, moos := false, frei: Array[Rect2] = []) -> void:
	for i in int((e - a) * hoch * 4.0 * dicht):
		var o := Vector2(_r(k, a + 0.1, e - 0.1), _r(k, 0.25, hoch - 0.15))
		if frei.any(func(r: Rect2) -> bool: return r.has_point(o)):
			continue
		match i % 8:
			0:
				k.drehteil(Vector3(o.x, o.y, 0.03), [[0.0, 0.009], [0.014, 0.008]], Color("#c8c4b8"), 7, Basis(Vector3.RIGHT, PI / 2.0))
				k.klecks(o, Vector2(0.02, 0.018), 0.0415, Color("#2a2428"), 7)
			1:
				k.rohr(Vector3(o.x, o.y, 0.02), Vector3(o.x, o.y + 0.006, 0.075), 0.0035, STAHL, 5)
				k.kugel(Vector3(o.x, o.y + 0.006, 0.076), 0.007, STAHL.lightened(0.2), 5)
				k.rohr(Vector3(o.x, o.y, 0.07), Vector3(o.x + _r(k, -0.03, 0.03), o.y - _r(k, 0.08, 0.3), 0.06), 0.0025, Color("#c8b88a"), 3)
			2, 3:
				k.quader(Vector3(o.x, o.y, 0.036), Vector3(_r(k, 0.03, 0.1), _r(k, 0.01, 0.03), 0.016), Color("#8a8480"), 0.006, 0.0)
			4:
				for j in 3:
					k.kasten(Vector3(o.x + j * 0.05, o.y + _r(k, -0.03, 0.03), 0.043), Vector3(0.016, 0.002, 0.004), CHROM, Basis(Vector3.BACK, _r(k, -0.7, 0.7)))
			5: k.klecks(o, Vector2(_r(k, 0.03, 0.1), _r(k, 0.02, 0.06)), 0.0418 + (i % 7) * 0.0002, Color("#2f2a2e"), 8)
			6: k.schliere(o, _r(k, 0.008, 0.02), _r(k, 0.15, 0.5), 0.0424 + (i % 7) * 0.0002, Color("#3a3438"))
			7: Feinbau.aufkleber(k, o, _r(k, 0.07, 0.13), 0.043)
	if moos:
		for i in int((e - a) * 7.0):
			var x := _r(k, a + 0.05, e - 0.05)
			if not frei.any(func(r: Rect2) -> bool: return x > r.position.x and x < r.end.x and r.position.y < 0.3):
				k.kugel(Vector3(x, _r(k, 0.0, 0.05), 0.045), _r(k, 0.02, 0.05), k.schwanke(Color("#4a5a34"), 0.25), 5)


## Kiste voller Flaschen von oben: Fächer, Hälse mit Lippe, hier und da ein Korken. o wie bei ClubUmbau._kasten_grob
static func _kastenhaelse(k: Kulisse, o: Vector3, gross: bool) -> void:
	for i in 4:
		k.quader(o + Vector3(0, 0.235, -0.165 + i * 0.11), Vector3(0.37, 0.04, 0.006), Color("#2a2428"))
		k.quader(o + Vector3(-0.195 + i * 0.13, 0.235, 0), Vector3(0.006, 0.04, 0.32), Color("#2a2428"))
	for i in 9:
		var h := o + Vector3(-0.13 + (i % 3) * 0.13, 0.35, -0.11 + (i / 3) * 0.11)
		if not gross:
			continue
		var glas: Color = Feinbau.eine(k, [Color("#5a3018"), Color("#5a3018"), Color("#3f6a34")])
		k.drehteil(h + Vector3(0, -0.11, 0), [[0.0, 0.03], [0.04, 0.026], [0.07, 0.0255]], glas, 9)
		k.drehteil(h, [[0.0, 0.016], [0.045, 0.0145], [0.047, 0.018], [0.06, 0.018], [0.061, 0.012]], glas, 9)
		if k.zufall.randf() < 0.3:
			k.drehteil(h + Vector3(0, 0.058, 0), [[0.0, 0.02], [0.006, 0.0195], [0.012, 0.015]], Feinbau.eine(k, [MESSING, Color("#c23a2a"), CHROM]), 10)


## Kastenseite in Wandlage: Griffloch mit Wulst, Rippen, Etikett, Schrammen. Mitte unten ist der Nullpunkt
static func _kastenseite(k: Kulisse, ton: Color, b := 0.33) -> void:
	BackstageWindfang.leistenrahmen(k, Vector2(-0.11, 0.085), Vector2(0.11, 0.205), [[0.0, 0.0], [0.0, 0.012], [0.014, 0.014], [0.018, 0.004]], ton.lightened(0.12))
	for s: float in [-1.0, 1.0]:
		for j in 3:
			k.quader(Vector3(s * (b / 2.0 - 0.01 - j * 0.02), 0.02, 0.003), Vector3(0.008, 0.23, 0.008), ton.darkened(0.14))
	k.quader(Vector3(0, 0.012, 0.003), Vector3(b - 0.03, 0.01, 0.01), ton.lightened(0.15))
	k.quader(Vector3(0, 0.246, 0.003), Vector3(b - 0.03, 0.014, 0.012), ton.lightened(0.15))
	k.klecks(Vector2(0, 0.055), Vector2(0.06, 0.02), 0.0045, PAPIER.darkened(0.1), 11)
	k.feld(Vector2(0, 0.055), Vector2(0.07, 0.008), 0.005, ton.darkened(0.5))
	for j in 3:
		k.feld(Vector2(_r(k, -0.14, 0.14), _r(k, 0.03, 0.24)), Vector2(_r(k, 0.03, 0.09), 0.003), 0.0032, ton.lightened(0.4), _r(k, -60, 60))


# --- Empore ------------------------------------------------------------------------

## Geländer, Treppe und die Birnen der Lichterketten, alles vom Saal aus zu sehen
static func _empore_gelaender(k: Kulisse) -> void:
	k.stelle(Vector3.ZERO)
	for g: Array in ClubAnbauten.kanten_empore():
		BuehnenseitenFein.gelaender(k, g[0], g[1])
	BuehnenseitenFein.stufen(k, Vector3(0.5, 0, 8), Vector3(-6, OBEN, 8), 1.5, HOLZ.lightened(0.05), false)
	# Stirnbretter: Profilleiste, Nägel, Stöße, Kabel der Leuchtleiste mit Schellen
	for g: Array in [[Vector3(-12.2, 0, -10), Vector3(-12.2, 0, 8.8), Vector3.RIGHT], [Vector3(-12.2, 0, 8.8), Vector3(-7.6, 0, 8.8), Vector3.FORWARD], [Vector3(-7.6, 0, 7.2), Vector3(-6.0, 0, 7.2), Vector3.FORWARD], [Vector3(-6.0, 0, 8.8), Vector3(15, 0, 8.8), Vector3.FORWARD]]:
		var a: Vector3 = g[0]
		var e: Vector3 = g[1]
		var hin: Vector3 = g[2]
		var n := int(a.distance_to(e) / 0.3)
		var d := (e - a).normalized()
		var b := Basis(Vector3.UP, atan2(d.x, d.z))
		for y: float in [-0.015, -0.24]:
			k.kasten((a + e) / 2.0 + Vector3.UP * (OBEN + y) + hin * 0.042, Vector3(0.018, 0.035, a.distance_to(e)), HOLZ.lightened(0.14), b)
		for i in n:
			var p := a + d * (i + 0.5) * a.distance_to(e) / n + Vector3.UP * OBEN + hin * 0.036
			for y: float in [-0.07, -0.19]:
				k.kugel(p + Vector3.UP * y, 0.008, MESSING, 6)
			# Zierraute zwischen den Nägeln
			if i % 2 == 0:
				k.kasten(p + Vector3.UP * -0.13, Vector3(0.016, 0.075, 0.075), HOLZ.darkened(0.25), b * Basis(Vector3.RIGHT, PI / 4.0))
				k.kasten(p + Vector3.UP * -0.13 + hin * 0.006, Vector3(0.016, 0.042, 0.042), MESSING.darkened(0.15), b * Basis(Vector3.RIGHT, PI / 4.0))
			if i % 8 == 3:
				k.kasten(p + Vector3.UP * -0.13 + d * 0.15, Vector3(0.004, 0.26, 0.004), Color("#2a1c18"), b)
	for o in ClubAnbauten.stuetzen():
		_stuetze(k, o)


## Gusseisen: Blattkranz am Kopf, Perlstab, Kanneluren, Schrauben am Fuß, Kabelbinder, Kaugummi und Aufkleber
static func _stuetze(k: Kulisse, o: Vector2) -> void:
	var eisen := Color("#4a4454")
	k.stelle(Vector3(o.x, 0, o.y))
	for i in 12:
		var w := TAU * i / 12.0
		var d := Vector3(cos(w), 0, sin(w))
		var q := Vector3(-d.z, 0, d.x)
		# Blatt: unten schmal, oben nach außen gebogen
		Feinbau.blatt(k, d * 0.1 + Vector3.UP * 2.98 - q * 0.022, d * 0.1 + Vector3.UP * 2.98 + q * 0.022, d * 0.15 + Vector3.UP * 3.12, d, eisen.lightened(0.1), true)
		Feinbau.blatt(k, d * 0.15 + Vector3.UP * 3.12, d * 0.1 + Vector3.UP * 2.98 + q * 0.022, d * 0.205 + Vector3.UP * 3.16, d + Vector3.UP, eisen.lightened(0.18), true)
		Feinbau.blatt(k, d * 0.15 + Vector3.UP * 3.12, d * 0.205 + Vector3.UP * 3.16, d * 0.1 + Vector3.UP * 2.98 - q * 0.022, d + Vector3.UP, eisen.lightened(0.14), true)
		k.kugel(d * 0.114 + Vector3.UP * 2.93, 0.012, MESSING.darkened(0.2), 6)
		k.rohr(d * 0.099 + Vector3.UP * 0.44, d * 0.087 + Vector3.UP * 2.88, 0.008, eisen.lightened(0.07), 5)
		k.kugel(d * 0.128 + Vector3.UP * 0.34, 0.013, MESSING.darkened(0.2), 6)
	for i in 4:
		var d := Vector3(cos(i * PI / 2.0 + 0.78), 0, sin(i * PI / 2.0 + 0.78))
		k.drehteil(d * 0.145 + Vector3.UP * 0.08, [[0.0, 0.02], [0.006, 0.02], [0.007, 0.013], [0.022, 0.011]], CHROM.darkened(0.2), 7)
	for y: float in [1.95, 2.45]:
		k.drehteil(Vector3(0, y, 0), [[0.0, 0.1], [0.002, 0.103], [0.014, 0.103], [0.016, 0.1]], Feinbau.eine(k, [PAPIER, SCHWARZ, Color("#c8902e")]), 14)
	# Ein Kabel läuft an der Stütze hinunter zur Dose
	var w0 := _r(k, 0, TAU)
	var hin := Vector3(cos(w0), 0, sin(w0))
	Feinbau.kabel(k, [hin * 0.112 + Vector3.UP * 3.0, hin * 0.115 + Vector3.UP * 2.2, hin * 0.118 + Vector3.UP * 1.3, hin * 0.122 + Vector3.UP * 0.6], 0.008, SCHWARZ, 0.0)
	for i in 6:
		var w := _r(k, 0, TAU)
		k.kugel(Vector3(cos(w), 0, sin(w)) * 0.1 + Vector3.UP * _r(k, 0.9, 1.5), _r(k, 0.008, 0.014), Feinbau.eine(k, [Color("#d8a8b0"), Color("#b8c8b0"), Color("#d8d0c0")]), 5)
	k.stelle(Vector3.ZERO)


## Unterseite: Fugen und Nägel der Bohlen, Bolzen an den Balken, Leitungen, Lampenkränze, Spinnweben
static func _empore_unten(k: Kulisse) -> void:
	k.stelle(Vector3.ZERO)
	var y := OBEN - 0.2165
	for r: Rect2 in [ClubAnbauten.WEST, ClubAnbauten.SUED, ClubAnbauten.ABSATZ]:
		var laengs := r.size.x > r.size.y
		var n := int((r.size.y if laengs else r.size.x) / 0.2)
		for i in n:
			var q := (i + 0.5) * 0.2
			var lang := r.size.x if laengs else r.size.y
			var stueck := ceili(lang / 1.9)
			for j in stueck:
				var m := (j + 0.5) * lang / stueck
				var o := Vector3(r.position.x + m, y - 0.006, r.position.y + q) if laengs else Vector3(r.position.x + q, y - 0.006, r.position.y + m)
				var g := Vector3(lang / stueck - 0.015, 0.012, 0.185) if laengs else Vector3(0.185, 0.012, lang / stueck - 0.015)
				k.kasten(o, g, k.schwanke(DUNKELHOLZ.lightened(0.05), 0.2))
				for s: float in [-0.45, 0.45]:
					for u: float in [-0.05, 0.05]:
						var v := Vector3(s * g.x, -0.007, u) if laengs else Vector3(u, -0.007, s * g.z)
						k.kasten(o + v, Vector3(0.012, 0.004, 0.012), STAHL.darkened(0.2), Basis(Vector3.UP, 0.78))
	# Balken: Winkel, Bolzen, Risse im Holz
	for i in 16:
		var x := -13.9 + i * 1.9
		for z: float in [9.15, 10.35, 11.6]:
			for s: float in [-1.0, 1.0]:
				k.quader(Vector3(x + s * 0.074, OBEN - 0.35, z), Vector3(0.008, 0.11, 0.16), STAHL.darkened(0.15), 0.002)
				for u: float in [-0.05, 0.05]:
					k.kugel(Vector3(x + s * 0.08, OBEN - 0.3, z + u), 0.012, CHROM.darkened(0.15), 6)
		for j in 5:
			k.kasten(Vector3(x + _r(k, -0.05, 0.05), OBEN - 0.3807, _r(k, 9.2, 11.5)), Vector3(0.004, 0.001, _r(k, 0.1, 0.5)), Color("#1c1210"))
		_webe(k, Vector3(x + 0.07, OBEN - 0.225, 11.9), Vector3(x + 0.4, OBEN - 0.225, 11.9), Vector3(x + 0.07, OBEN - 0.37, 11.9))
	for i in 10:
		var z := -9.4 + i * 1.95
		for x: float in [-14.7, -13.65, -12.6]:
			for s: float in [-1.0, 1.0]:
				k.quader(Vector3(x, OBEN - 0.35, z + s * 0.074), Vector3(0.16, 0.11, 0.008), STAHL.darkened(0.15), 0.002)
				for u: float in [-0.05, 0.05]:
					k.kugel(Vector3(x + u, OBEN - 0.3, z + s * 0.08), 0.012, CHROM.darkened(0.15), 6)
		_webe(k, Vector3(-14.9, OBEN - 0.225, z + 0.07), Vector3(-14.9, OBEN - 0.225, z + 0.42), Vector3(-14.9, OBEN - 0.37, z + 0.07))
	# Leitungen unter den Balken, an jedem eine Schelle
	for l: Array in [[Vector3(-14.4, OBEN - 0.43, 11.3), Vector3(14.6, OBEN - 0.43, 11.3), 0.035, Color("#8a5a3a")], [Vector3(-14.4, OBEN - 0.42, 11.42), Vector3(14.6, OBEN - 0.42, 11.42), 0.022, Color("#9a3a34")],
			[Vector3(-14.5, OBEN - 0.43, -9.6), Vector3(-14.5, OBEN - 0.43, 8.8), 0.035, Color("#8a5a3a")], [Vector3(-14.38, OBEN - 0.42, -9.6), Vector3(-14.38, OBEN - 0.42, 8.8), 0.022, Color("#8a8e96")]]:
		Feinbau.rohrleitung(k, [l[0], l[1]], l[2], l[3], 1.9)
	for i in 7:
		var o := Vector3(-12.9 + i * 4.3, OBEN - 0.46, 11.42)
		k.rohr(o + Vector3.UP * 0.03, o + Vector3.DOWN * 0.05, 0.011, MESSING, 7)
		k.drehteil(o + Vector3.DOWN * 0.075, [[0.0, 0.032], [0.004, 0.032], [0.006, 0.009], [0.03, 0.009]], MESSING.lightened(0.1), 10)
	for i in 3:
		Feinbau.kabel(k, range(16).map(func(j: int) -> Vector3: return Vector3(-13.9 + j * 1.9, OBEN - 0.39, 9.35 + i * 0.03)), 0.009, [SCHWARZ, Color("#7a2f2a"), Color("#2a4060")][i], 0.05, i == 1)
		Feinbau.kabel(k, range(10).map(func(j: int) -> Vector3: return Vector3(-12.9 - i * 0.03, OBEN - 0.39, -9.4 + j * 1.95)), 0.009, [SCHWARZ, Color("#7a2f2a"), Color("#2a4060")][i], 0.05, i == 1)
	# Lampen: Korb aus Draht und Rosette
	for x: float in [-9.0, -4.4, 1.3, 7.0, 12.3]:
		var o := Vector3(x, OBEN - 0.31, 10.4)
		k.drehteil(o + Vector3.UP * 0.088, [[0.0, 0.13], [0.012, 0.14], [0.02, 0.14]], MESSING.darkened(0.2), 16)
		for i in 8:
			var w := TAU * i / 8.0
			var d := Vector3(cos(w), 0, sin(w))
			k.rohr(o + d * 0.125 + Vector3.UP * 0.09, o + d * 0.11 + Vector3.DOWN * 0.01, 0.004, SCHWARZ, 4)
			k.rohr(o + d * 0.11 + Vector3.DOWN * 0.01, o + Vector3.DOWN * 0.045, 0.004, SCHWARZ, 4)
		MoebelFein.draht(k, o + Vector3.UP * 0.03, 0.117, 0.004, SCHWARZ, 16)


## Oben: Tränen im Riffelblech, Schrauben je Platte, Wandleisten, Beschläge an Bank, Stühlen und Lümmelecke
static func _empore_oben(k: Kulisse) -> void:
	k.stelle(Vector3.ZERO)
	var y := OBEN + 0.0068
	for r: Rect2 in [ClubAnbauten.WEST, ClubAnbauten.SUED, ClubAnbauten.ABSATZ]:
		var nx := int((r.size.x - 0.1) / 0.15)
		var nz := int((r.size.y - 0.1) / 0.15)
		for i in nx:
			for j in nz:
				var o := Vector3(r.position.x + 0.1 + i * 0.15, y, r.position.y + 0.1 + j * 0.15)
				var d := Vector3(0.7, 0, 0.7 if (i + j) % 2 else -0.7)
				var q := Vector3(-d.z, 0, d.x) * 0.014
				var h := Vector3.UP * 0.0045
				var ton := Color("#7d7076") if (i * 7 + j * 3) % 5 else Color("#6a5f66")
				Feinbau.blatt(k, o - d * 0.045, o + d * 0.045, o + q, Vector3.UP, ton)
				Feinbau.blatt(k, o - d * 0.045 + h * 0.2, o + d * 0.045 + h * 0.2, o - q + h * 0.2, Vector3.UP, ton.lightened(0.16))
		for i in int(r.size.x / 0.98) + 1:
			for j in int(r.size.y / 0.98) + 1:
				for e: Vector2 in [Vector2(0.06, 0.06), Vector2(0.9, 0.06)]:
					var p := Vector2(r.position.x + 0.02 + i * 0.98 + e.x, r.position.y + 0.02 + j * 0.98 + e.y)
					if r.grow(-0.05).has_point(p):
						k.drehteil(Vector3(p.x, y, p.y), [[0.0, 0.014], [0.004, 0.012]], CHROM.darkened(0.2), 7)
	# Wände: Leiste, Kabelkanal, Dosen, Spuren
	for w: Array in [[Vector3(-14.85, OBEN, -0.6), 90.0, -9.3, 9.3], [Vector3(0, OBEN, 11.85), 180.0, -14.8, 14.8], [Vector3(14.85, OBEN, 10.4), -90.0, -1.5, 1.5]]:
		k.stelle(w[0], w[1])
		Feinbau.sockelleiste(k, w[2], w[3], 0.14, 0.05, Color("#3a2a26"))
		Feinbau.kabel(k, range(int((w[3] - w[2]) / 1.6) + 1).map(func(j: int) -> Vector3: return Vector3(w[2] + 0.1 + j * 1.6, 2.55, 0.06)), 0.011, SCHWARZ, 0.03)
		_wandspuren(k, w[2], w[3], 2.4, 0.6)
		var x: float = w[2] + 1.0
		while x < w[3] - 0.5:
			BackstageFein._dose(k, Vector2(x, 0.34))
			x += 4.6
	# Bank: Ziernägel, Keder und Knöpfe, unter der Sitzfläche Kassetten
	k.stelle(Vector3(-14.55, OBEN, -3.6), 90)
	for i in 6:
		var x := -1.92 + i * 0.768
		for j in 9:
			k.kugel(Vector3(x - 0.33 + j * 0.082, 0.43, 0.283), 0.008, MESSING, 6)
		for p: Vector2 in [Vector2(-0.18, 0.72), Vector2(0.18, 0.72), Vector2(0, 0.88), Vector2(-0.18, 1.0), Vector2(0.18, 1.0)]:
			k.kugel(Vector3(x + p.x, p.y, -0.138), 0.014, MESSING.darkened(0.1), 7)
		k.rohr(Vector3(x - 0.33, 0.536, 0.265), Vector3(x + 0.33, 0.536, 0.265), 0.008, Color("#5a1c26"), 6)
		k.rohr(Vector3(x - 0.33, 1.075, -0.15), Vector3(x + 0.33, 1.075, -0.15), 0.008, Color("#5a1c26"), 6)
		BackstageWindfang.leistenrahmen(k, Vector2(x - 0.34, 0.14), Vector2(x + 0.34, 0.4), [[0.0, 0.25], [0.0, 0.262], [0.012, 0.268], [0.04, 0.252]], DUNKELHOLZ.lightened(0.16))
	k.stelle(Vector3.ZERO)
	for z: float in [2.4, 5.6]:
		MoebelFein.ascher(k, Vector3(-14.42, OBEN + 0.78, z - 0.16), 0.05, 7)
		for i in 20:
			var w := TAU * i / 20.0
			k.kugel(Vector3(-14.3 + cos(w) * 0.34, OBEN + 0.76, z + sin(w) * 0.34), 0.007, MESSING, 5)
	# Galgen: Seil in Schlägen, Knoten, Haken, Bolzen
	for i in 26:
		k.kasten(Vector3(-11.55, OBEN + 2.0, -4).lerp(Vector3(-12.3, OBEN + 1.15, -4), i / 25.0), Vector3(0.03, 0.01, 0.03), Color("#a8945a"), Basis(Vector3.BACK, 0.4))
	for i in 4:
		MoebelFein.draht(k, Vector3(-12.45, OBEN + 1.06 + i * 0.022, -4), 0.072, 0.011, Color("#c8b48a"), 12)
	for p: Vector3 in [Vector3(-12.45, 2.1, -3.95), Vector3(-12.4, 1.65, -3.95), Vector3(-11.95, 2.08, -3.95)]:
		Feinbau.an(k, Transform3D(Basis.IDENTITY, Vector3(p.x, OBEN + p.y, p.z)), func() -> void: Feinbau.schraube(k, Vector2.ZERO, 0.0, 0.018, CHROM))
	# Lümmelecke: Fransen, Muster, Quasten an den Kissen, Klammern an der Leine, Lampenfransen
	k.stelle(Vector3(-4, OBEN, 10.7))
	for s: float in [-1.0, 1.0]:
		for i in 74:
			k.kasten(Vector3(s * 2.34, 0.012, -1.13 + i * 0.031), Vector3(0.09, 0.004, 0.009), k.schwanke(Color("#c8a878"), 0.2), Basis(Vector3.UP, _r(k, -0.3, 0.3)))
	for i in 27:
		for s: float in [-1.0, 1.0]:
			k.matte(Vector3(-1.95 + i * 0.15, 0.0185, s * 0.74), Vector2(0.07, 0.07), [Color("#c89a4a"), Color("#a83a3a"), Color("#6a8a9a")][i % 3], 45)
			k.matte(Vector3(-1.95 + i * 0.15, 0.019, s * 0.74), Vector2(0.03, 0.03), Color("#2a1c28"), 45)
	for i in 13:
		k.matte(Vector3(-1.2 + i * 0.2, 0.0195, 0.0), Vector2(0.12, 0.12), Color("#c89a4a"), 45)
		k.matte(Vector3(-1.2 + i * 0.2, 0.02, 0.0), Vector2(0.06, 0.06), Color("#3a4a6a"), 45)
	for p: Vector3 in [Vector3(-1.75, 0, 0.75), Vector3(1.9, 0, -0.1), Vector3(1.75, 0, 0.55)]:
		MoebelFein.draht(k, p + Vector3.UP * 0.09, 0.338, 0.01, Color("#d8b060"), 20)
		k.kugel(p + Vector3.UP * 0.18, 0.022, Color("#d8b060"), 7)
	for x: float in [-2.9, 3.0]:
		for i in 28:
			var w := TAU * i / 28.0
			k.kasten(Vector3(x + cos(w) * 0.238, 1.43, 0.9 + sin(w) * 0.238), Vector3(0.008, 0.06, 0.008), Color("#e0b060"))
		k.rohr(Vector3(x + 0.05, 1.46, 0.9), Vector3(x + 0.05, 1.3, 0.9), 0.002, MESSING, 4)
		k.kugel(Vector3(x + 0.05, 1.29, 0.9), 0.01, MESSING, 6)
	for i in 5:
		var x := -2.2 + i * 1.05
		for s: float in [-0.13, 0.13] if i % 2 == 0 else [-0.07, 0.07]:
			k.quader(Vector3(x + s, 2.18, 1.045), Vector3(0.012, 0.08, 0.018), Color("#d8b888") if i % 2 else Color("#4a8ab0"), 0.002)
	k.stelle(Vector3.ZERO)
	Feinbau.streu(k, Rect2(-14.6, -8.0, 2.2, 15.5), 70, ["kippe", "korken", "papier", "konfetti", "kippe"], OBEN + 0.0125)
	Feinbau.streu(k, Rect2(-1.0, 9.1, 15.4, 2.5), 110, ["kippe", "korken", "papier", "konfetti", "zettel", "kippe"], OBEN + 0.0125)


# --- Kühlraum -----------------------------------------------------------------------

static func _kuehl(k: Kulisse) -> void:
	# Paneele: Nietenreihen an jeder Naht, Reif am Fuß, Tropfen
	for w: Array in [[Vector3(-22.85, 0, -7), 90.0, []], [Vector3(-15.15, 0, -7), -90.0, [-2.0, 0.8]], [Vector3(-19, 0, -10.85), 0.0, []], [Vector3(-19, 0, -3.15), 180.0, [-2.0, 0.6]]]:
		k.stelle(w[0], w[1])
		var tuer: Array = w[2]
		for i in 9:
			var x := minf(-3.85 + i, 3.85)
			if not tuer.is_empty() and absf(x - tuer[0]) < tuer[1] + 0.05:
				continue
			for j in 15:
				k.kugel(Vector3(x, 0.1 + j * 0.19, 0.081), 0.009, CHROM, 5)
		for i in 95:
			var o := Vector2(_r(k, -3.75, 3.75), _r(k, 0.1, 2.7))
			if tuer.is_empty() or absf(o.x - tuer[0]) > tuer[1] + 0.1:
				_tropfen(k, o, 0.0462, _r(k, 0.005, 0.012))
		for i in 34:
			var x := _r(k, -3.8, 3.8)
			if tuer.is_empty() or absf(x - tuer[0]) > tuer[1] + 0.15:
				k.kugel(Vector3(x, _r(k, 0.0, 0.05), 0.06), _r(k, 0.03, 0.09), k.schwanke(Color("#e8f4fa"), 0.06), 6)
	# Kältemaschine: Lüfterflügel, Lamellen, isolierte Rohre, Tropfblech, Typenschild
	k.stelle(Vector3(-19, 0, -10.85))
	for i in 2:
		var m := Vector2(-0.28 + i * 0.96, 2.41)
		MoebelFein.gitter(k, m, 0.25, 0.655, 6, Color("#8a949c"))
		for j in 5:
			Feinbau.an(k, Transform3D(Basis(Vector3.BACK, j * TAU / 5.0), Vector3(m.x, m.y, 0.642)), func() -> void: k.kasten(Vector3(0.11, 0, 0), Vector3(0.17, 0.09, 0.006), Color("#aab4bc"), Basis(Vector3.RIGHT, 0.3)))
	for i in 46:
		k.quader(Vector3(-0.72 + i * 0.041, 2.13, 0.018), Vector3(0.006, 0.56, 0.02), Color("#a8b4bc"))
	Feinbau.rohrleitung(k, [Vector3(1.15, 2.5, 0.2), Vector3(1.9, 2.5, 0.2), Vector3(1.9, 2.84, 0.2), Vector3(3.7, 2.84, 0.2)], 0.05, Color("#2a2a30"), 0.7)
	Feinbau.rohrleitung(k, [Vector3(1.15, 2.35, 0.2), Vector3(2.05, 2.35, 0.2), Vector3(2.05, 2.72, 0.2), Vector3(3.7, 2.72, 0.2)], 0.018, Color("#b0683a"), 0.7)
	for i in 30:
		k.drehteil(Vector3(1.2 + i * 0.08, (2.44 if i < 9 else 2.78) - 0.12, 0.2), [[0.0, 0.002], [_r(k, 0.08, 0.13), 0.014]], EIS, 5)
	k.quader(Vector3(0.2, 2.04, 0.36), Vector3(1.96, 0.05, 0.66), CHROM.darkened(0.1), 0.01)
	for i in 26:
		var x := -0.72 + i * 0.073
		k.drehteil(Vector3(x, 1.9 - _r(k, 0.0, 0.16), 0.68), [[0.0, 0.002], [0.16, 0.014]], EIS, 5)
	k.quader(Vector3(1.0, 2.2, 0.625), Vector3(0.14, 0.09, 0.006), MESSING, 0.002)
	# Fässer: Zapfkopf, Ventil, Aufkleber, Griffe, Kondenswasser
	k.stelle(Vector3.ZERO)
	for i in 15:
		var unten := i < 8
		var o := Vector3(-22.45, 0, -8.55 + i * 0.66) if unten else Vector3(-22.48, 0.72, -8.2 + (i - 8) * 0.66)
		k.drehteil(o + Vector3.UP * 0.66, [[0.0, 0.225], [0.05, 0.225], [0.055, 0.205], [0.0, 0.2]], Color("#8a93a0"), 18)
		if not unten or i > 6:
			k.drehteil(o + Vector3.UP * 0.7, [[0.0, 0.045], [0.02, 0.045], [0.026, 0.03], [0.05, 0.028]], CHROM, 12)
			for j in 3:
				var w := TAU * j / 3.0
				k.kasten(o + Vector3(cos(w) * 0.2, 0.725, sin(w) * 0.2), Vector3(0.016, 0.05, 0.12), Color("#9aa3b0"), Basis(Vector3.UP, -w))
		k.stelle(o, 90)
		Feinbau.an(k, Transform3D(Basis.IDENTITY, Vector3(0, 0, 0.272)), func() -> void:
			k.klecks(Vector2(0, 0.31), Vector2(0.075, 0.05), 0.002, [Color("#c23a2a"), Color("#d8b03a"), Color("#3a6a8a"), Color("#3f7a4a")][i % 4], 14)
			k.klecks(Vector2(0, 0.31), Vector2(0.05, 0.03), 0.003, PAPIER, 12)
			k.feld(Vector2(0, 0.31), Vector2(0.06, 0.008), 0.004, SCHWARZ)
			k.feld(Vector2(0.0, 0.12), Vector2(0.07, 0.05), 0.002, PAPIER, _r(k, -9, 9)))
		for j in 34:
			var w := _r(k, -1.2, 1.2)
			Feinbau.an(k, Transform3D(Basis(Vector3.UP, w), Vector3.ZERO), func() -> void: _tropfen(k, Vector2(0, _r(k, 0.06, 0.62)), 0.262, _r(k, 0.004, 0.009)))
		k.stelle(Vector3.ZERO)
	# Angestochen: Hahn, Schlauch, Eimer mit Schaum
	k.rohr(Vector3(-22.05, 0.9, -6.25), Vector3(-22.02, 0.84, -6.25), 0.012, MESSING, 8)
	k.kasten(Vector3(-22.1, 0.97, -6.25), Vector3(0.014, 0.08, 0.02), Color("#c23a2a"))
	k.drehteil(Vector3(-21.98, 0.013, -6.2), [[0.0, 0.11], [0.2, 0.14], [0.205, 0.15], [0.2, 0.135], [0.03, 0.105]], Color("#5a7a9a"), 16)
	for i in 22:
		k.kugel(Vector3(-21.98 + _r(k, -0.09, 0.09), 0.17 + _r(k, 0, 0.02), -6.2 + _r(k, -0.09, 0.09)), _r(k, 0.014, 0.03), Color("#f0e6d0"), 6)
	# Regal: Lochreihen, Gitterroste, Etiketten, Löcher im Käse, Gurken im Glas, Eier, Schrauben
	for x: float in [-19.55, -18.85]:
		for z: float in [-8.35, -6.6, -4.85]:
			for j in 20:
				k.kasten(Vector3(x + signf(x + 19.2) * 0.0255, 0.1 + j * 0.105, z), Vector3(0.002, 0.03, 0.012), Color("#22262c"))
			k.drehteil(Vector3(x, 0.0, z), [[0.0, 0.05], [0.012, 0.045], [0.016, 0.03]], SCHWARZ, 9)
	for b in 4:
		var y: float = [0.25, 0.85, 1.45, 2.05][b]
		for s: float in [-1.0, 1.0]:
			k.stelle(Vector3(-19.2 + s * 0.381, y, -6.6), s * 90.0)
			for i in 9:
				k.quader(Vector3(-1.6 + i * 0.4, 0.004, 0.002), Vector3(0.11, 0.032, 0.004), PAPIER, 0.001)
				k.feld(Vector2(-1.61 + i * 0.4, 0.02), Vector2(0.07, 0.006), 0.0045, SCHWARZ)
			for i in 12:
				k.drehteil(Vector3(-1.72 + i * 0.31, -0.07 - _r(k, 0, 0.04), -0.01), [[0.0, 0.002], [_r(k, 0.07, 0.11), 0.01]], EIS, 5)
		k.stelle(Vector3.ZERO)
		# Kleines, das vorn an der Kante steht
		for i in 13:
			var o := Vector3(-18.9, y + 0.042, -8.2 + i * 0.27)
			match (i + b) % 4:
				0:
					k.drehteil(o, [[0.0, 0.034], [0.01, 0.036], [0.09, 0.036], [0.1, 0.028]], Color("#8aa06a"), 11)
					k.drehteil(o + Vector3.UP * 0.1, [[0.0, 0.034], [0.018, 0.034]], [MESSING, Color("#c23a2a")][i % 2], 14)
				1:
					k.quader(o, Vector3(0.11, 0.025, 0.2), Color("#8a8690"), 0.006)
					for j in 10:
						k.drehteil(o + Vector3(-0.025 + (j % 2) * 0.05, 0.018, -0.08 + (j / 2) * 0.04), [[0.0, 0.014], [0.014, 0.018], [0.028, 0.014], [0.038, 0.004]], k.schwanke(Color("#e0c0a0"), 0.1), 8)
				2: k.dose(o, Feinbau.BUNT[(i * 3 + b) % Feinbau.BUNT.size()])
				3: k.quader(o, Vector3(0.09, 0.06, 0.13), k.schwanke(Color("#e0d8b0"), 0.1), 0.006, _r(k, -20, 20))
	# Haken, Netze und Anhänger an Wurst und Schinken
	for i in 11:
		var z := -8.0 + i * 0.27
		var vor := Vector3(-17.3, 2.76, z)
		for j in 7:
			var w := PI / 2.0 - j * 0.75
			var p := Vector3(-17.3 + cos(w) * 0.032, 2.725 + sin(w) * 0.034, z)
			if j > 0:
				k.rohr(vor, p, 0.0045, CHROM, 5)
			vor = p
		if i % 4 == 1:
			for j in 9:
				var w := TAU * j / 9.0
				for p: Array in [[2.02, 0.07, 2.13, 0.143], [2.13, 0.143, 2.3, 0.123], [2.3, 0.123, 2.48, 0.05]]:
					k.rohr(Vector3(-17.3 + cos(w) * p[1], p[0], z + sin(w) * p[1]), Vector3(-17.3 + cos(w + 0.35) * p[3], p[2], z + sin(w + 0.35) * p[3]), 0.003, PAPIER, 4)
					k.rohr(Vector3(-17.3 + cos(w) * p[1], p[0], z + sin(w) * p[1]), Vector3(-17.3 + cos(w - 0.35) * p[3], p[2], z + sin(w - 0.35) * p[3]), 0.003, PAPIER, 4)
		else:
			for j in 5:
				MoebelFein.draht(k, Vector3(-17.3, 2.17 + j * 0.07, z), 0.036, 0.0028, PAPIER, 10)
		k.kasten(Vector3(-17.25, 2.44, z + 0.02), Vector3(0.002, 0.06, 0.04), Color("#e8c860") if i % 2 else PAPIER, Basis(Vector3.RIGHT, _r(k, -0.3, 0.3)))
	# Kisten: Hälse und Seiten zur Raummitte hin
	for i in 9:
		k.stelle(Vector3(-15.75 + ((i / 3) % 2) * 0.02 - 0.21, (i % 3) * 0.29, -6.6 + (i / 3) * 0.62), -90)
		_kastenseite(k, ClubUmbau.KASTENFARBEN[(i * 5 + i / 3) % 4], 0.3)
	for i in 6:
		k.stelle(Vector3(-16.18 - 0.21, (i % 3) * 0.29, -6.3 + (i / 3) * 0.7), -90)
		_kastenseite(k, ClubUmbau.KASTENFARBEN[(i * 3) % 4], 0.3)
	# Palette: Nägel, Packband und Frischhaltefolie
	k.stelle(Vector3.ZERO)
	for i in 5:
		for x: float in [-22.2, -21.4, -20.6]:
			for u: float in [-0.03, 0.03]:
				k.drehteil(Vector3(x + u, 0.245, -10.7 + i * 0.16), [[0.0, 0.007], [0.002, 0.006]], STAHL, 6)
	# Boden: Abfluss, Eisplatten, Fußspuren aus Reif
	Feinbau.gully(k, Vector3(-18.0, 0.0105, -7.2), 0.0, Vector2(0.42, 0.42))
	for i in 7:
		var o: Vector3 = [Vector3(-22.3, 0.013, -10.3), Vector3(-15.7, 0.013, -10.4), Vector3(-20.5, 0.013, -8.4), Vector3(-17.3, 0.013, -9.2), Vector3(-17.6, 0.013, -4.6), Vector3(-19.9, 0.013, -3.7), Vector3(-16.4, 0.013, -7.6)][i]
		Feinbau.pfuetzenrand(k, o + Vector3.UP * 0.001, Vector2(_r(k, 0.5, 0.9), _r(k, 0.4, 0.7)), _r(k, 0, 180), Color("#b8d4de"))
		for j in 16:
			var w := _r(k, 0, TAU)
			var d := _r(k, 0.1, 0.5)
			k.kugel(o + Vector3(cos(w) * d, 0.0, sin(w) * d), _r(k, 0.008, 0.022), EIS, 5)
	for i in 14:
		k.matte(Vector3(-16.2 - i * 0.16, 0.0125, -8.9 + sin(i * 0.5) * 0.3 + (i % 2) * 0.16), Vector2(0.22, 0.085), Color("#a8c0ca"), 12)
	# Röhren: Fassungen und Abstandhalter, Streifenvorhang mit Klemmleiste
	for i in 6:
		k.kasten(Vector3(-14.985, 2.15, -9.66 + i * 0.27), Vector3(0.05, 0.05, 0.2), CHROM)
		for s: float in [-0.06, 0.06]:
			k.kugel(Vector3(-15.012, 2.15, -9.66 + i * 0.27 + s), 0.01, STAHL, 6)
	Feinbau.streu(k, Rect2(-22.0, -10.0, 6.0, 6.4), 40, ["kiesel", "papier", "korken", "zettel"], 0.0125)


# --- Leergut --------------------------------------------------------------------------

static func _leergut(k: Kulisse) -> void:
	k.stelle(Vector3.ZERO)
	# Türme wie in ClubUmbau: Hälse obenauf, Kastenseiten zum Gang
	for i in 6:
		var hoch := [7, 6, 7, 5, 6, 4][i] as int
		for r in 2:
			_kastenhaelse(k, Vector3(-18.6 + r * 0.42, (hoch - 1) * 0.29, -1.35 + i * 0.58 + ((hoch - 1) % 2) * 0.02), true)
		for y in hoch:
			k.stelle(Vector3(-18.6 + 0.42 + 0.212, y * 0.29, -1.35 + i * 0.58 + (y % 2) * 0.02), 90)
			_kastenseite(k, ClubUmbau.KASTENFARBEN[(i * 3 + y / 2 + 1) % 4])
			k.stelle(Vector3.ZERO)
	for i in 6:
		var hoch := [5, 4, 5, 3, 4, 2][i] as int
		_kastenhaelse(k, Vector3(-15.6 + ((hoch - 1) % 2) * 0.03, (hoch - 1) * 0.29, 0.35 + i * 0.4), true)
		for y in hoch:
			k.stelle(Vector3(-15.6 + (y % 2) * 0.03 - 0.212, y * 0.29, 0.35 + i * 0.4), -90)
			_kastenseite(k, ClubUmbau.KASTENFARBEN[(i + y) % 4])
			k.stelle(Vector3.ZERO)
	for i in 6:
		var hoch := [4, 3, 2, 4, 4, 1][i] as int
		_kastenhaelse(k, Vector3(-18.55 + (i % 3) * 0.46, (hoch - 1) * 0.29, 4.4 + (i / 3) * 0.5), true)
		if i % 3 == 2:
			for y in hoch:
				k.stelle(Vector3(-18.55 + 0.92 + 0.212, y * 0.29, 4.4 + (i / 3) * 0.5), 90)
				_kastenseite(k, ClubUmbau.KASTENFARBEN[(i * 2 + y) % 4])
				k.stelle(Vector3.ZERO)
	# Wände: Leisten, Spuren, Rohre mit Ventil, Schaltkasten, Haken mit Schürze
	for w: Array in [[Vector3(-18.85, 0, 1.5), 90.0, -4.3, 4.3, []], [Vector3(-15.15, 0, 1.5), -90.0, -4.3, 4.3, [Rect2(2.2, 0, 1.8, 2.5), Rect2(-1.6, 1.0, 2.2, 1.3)]], [Vector3(-17, 0, 5.85), 180.0, -1.8, 1.8, []], [Vector3(-17, 0, -2.85), 0.0, -1.8, 1.8, [Rect2(-0.8, 0, 1.6, 2.5)]]]:
		k.stelle(w[0], w[1])
		var frei: Array[Rect2] = []
		frei.assign(w[4])
		_wandspuren(k, w[2], w[3], 2.7, 1.1, false, frei)
		Feinbau.kabel(k, range(int((w[3] - w[2]) / 1.2) + 1).map(func(j: int) -> Vector3: return Vector3(w[2] + 0.1 + j * 1.2, 2.68, 0.06)), 0.011, SCHWARZ, 0.03)
		for s: float in [w[2], w[3]]:
			_webe(k, Vector3(s, 2.88, 0.05), Vector3(s - signf(s) * 0.4, 2.88, 0.05), Vector3(s, 2.5, 0.05))
	k.stelle(Vector3(-17, 0, 5.85), 180)
	Feinbau.schaltkasten(k, Vector2(-1.1, 1.5), Vector2(0.44, 0.6))
	Feinbau.fallrohr(k, 1.5, 2.9, Color("#6a5a4a"), 0.05)
	k.stelle(Vector3.ZERO)
	for x: float in [-18.3, -16.0]:
		for i in 7:
			var z := -2.3 + i * 1.2
			k.drehteil(Vector3(x, 2.75, z - 0.03), [[0.0, 0.062], [0.06, 0.062]], STAHL, 12, Basis(Vector3.RIGHT, PI / 2.0))
			k.rohr(Vector3(x, 2.8, z), Vector3(x, 2.92, z), 0.009, STAHL, 6)
			for j in 3:
				k.kugel(Vector3(x + _r(k, -0.02, 0.02), 2.695, z + _r(k, 0.1, 1.0)), 0.007, Color("#a8b8c0"), 5)
	k.drehteil(Vector3(-16.0, 2.64, 2.6), [[0.0, 0.07], [0.012, 0.075], [0.024, 0.07]], Color("#c23a2a"), 14)
	# Fliegenfänger an der Decke, zwei kleben schon
	for o: Vector3 in [Vector3(-17.3, 2.9, 0.4), Vector3(-16.7, 2.9, 3.6)]:
		k.rohr(o, o + Vector3.DOWN * 0.1, 0.002, PAPIER, 4)
		for i in 26:
			var w := i * 0.45
			k.kasten(o + Vector3(0, -0.11 - i * 0.021, 0), Vector3(0.045, 0.021, 0.002), Color("#c89a3a"), Basis(Vector3.UP, w))
			if i % 3 == 0:
				k.kasten(o + Vector3(cos(w) * 0.01, -0.11 - i * 0.021, -sin(w) * 0.01) + Vector3(sin(w), 0, cos(w)) * 0.004, Vector3(0.008, 0.006, 0.006), SCHWARZ, Basis(Vector3.UP, w))
		k.drehteil(o + Vector3.DOWN * 0.69, [[0.0, 0.012], [0.04, 0.012]], Color("#3a7a4a"), 9)
	# Sackkarren: Nieten, Gummigriffe, Felgen
	k.stelle(Vector3(-16.0, 0, 3.4))
	for z: float in [0.0, 0.34]:
		k.rohr(Vector3(0.31, 1.18, z), Vector3(0.36, 1.33, z), 0.024, SCHWARZ, 9)
	for z: float in [-0.06, 0.4]:
		k.drehteil(Vector3(0.02, 0.12, z - 0.002), [[0.0, 0.07], [0.054, 0.07]], Color("#c8ccd0"), 14, Basis(Vector3.RIGHT, PI / 2.0))
		k.drehteil(Vector3(0.02, 0.12, z - 0.006), [[0.0, 0.02], [0.062, 0.02]], SCHWARZ, 9, Basis(Vector3.RIGHT, PI / 2.0))
	k.stelle(Vector3.ZERO)
	# Boden: Scherben, Korken, klebrige Ringe, Risse zwischen den Platten
	Feinbau.streu(k, Rect2(-17.9, -2.6, 2.1, 8.2), 190, ["korken", "korken", "scherben", "kippe", "papier", "zettel", "korken"], 0.0125)
	for i in 46:
		k._ring(Vector3(_r(k, -17.8, -15.9), 0.0115 + i * 0.00002, _r(k, -2.5, 5.5)), 0.03, 0.037, Color("#3a2c1c"), 16)
	Feinbau.an(k, Feinbau.liegend(Vector3(-17, 0.0092, 1.5)), func() -> void:
		for i in 9:
			Feinbau.riss(k, Vector2(_r(k, -0.9, 0.9), _r(k, -4.0, 4.0)), _r(k, 0, TAU), _r(k, 0.4, 1.0), 0.012, 0.0, Color("#26242a")))


# --- Spielecke ----------------------------------------------------------------------------

static func _spiel(k: Kulisse) -> void:
	# Holz und Steine ringsum: Füllungen, Nägel, Spuren, Kabel
	for w: Array in [[Vector3(-9.85, 0, 16), 90.0, -3.85, 3.85], [Vector3(-1.15, 0, 16), -90.0, -3.85, 3.85], [Vector3(-5.5, 0, 19.85), 180.0, -4.35, 4.35]]:
		k.stelle(w[0], w[1])
		var x: float = w[2]
		while x < w[3] - 0.05:
			var b := minf(0.32, w[3] - x)
			if b > 0.2:
				BackstageWindfang.leistenrahmen(k, Vector2(x + 0.05, 0.24), Vector2(x + b - 0.05, 0.96), [[0.0, 0.045], [0.0, 0.056], [0.012, 0.06], [0.03, 0.046]], HOLZ.darkened(0.02))
				for y: float in [0.2, 1.0]:
					k.kugel(Vector3(x + b / 2.0, y, 0.046), 0.007, MESSING.darkened(0.2), 5)
				if k.zufall.randf() < 0.5:
					k.klecks(Vector2(x + b / 2.0 + _r(k, -0.06, 0.06), _r(k, 0.3, 0.9)), Vector2(0.014, 0.022), 0.0462, DUNKELHOLZ.darkened(0.3), 9)
			x += 0.32
		k.rohr(Vector3(w[2], 1.125, 0.1), Vector3(w[3], 1.125, 0.1), 0.014, HOLZ.lightened(0.2), 7)
		Feinbau.an(k, Transform3D(Basis.IDENTITY, Vector3(0, 1.1, 0)), func() -> void: _wandspuren(k, w[2], w[3], 2.1, 0.55))
		Feinbau.kabel(k, range(int((w[3] - w[2]) / 1.5) + 1).map(func(j: int) -> Vector3: return Vector3(w[2] + 0.08 + j * 1.5, 3.2, 0.06)), 0.01, SCHWARZ, 0.03)
		BackstageFein._dose(k, Vector2(w[2] + 0.42, 1.3))
	# Dartscheibe: Draht, Zahlen als Striche, Flügel der Pfeile
	k.stelle(Vector3(-9.85, 0, 16), 90)
	Feinbau.an(k, Transform3D(Basis(Vector3.RIGHT, PI / 2.0), Vector3(1.6, 1.75, 0.146)), func() -> void:
		for r: float in [0.055, 0.15, 0.165, 0.235, 0.25]:
			MoebelFein.draht(k, Vector3(0, 0.012, 0), r, 0.0018, CHROM, 30)
		for i in 20:
			var w := TAU * (i + 0.5) / 20.0
			var d := Vector3(cos(w), 0, sin(w))
			k.rohr(d * 0.03 + Vector3.UP * 0.012, d * 0.25 + Vector3.UP * 0.012, 0.0016, CHROM, 4)
			var v := TAU * i / 20.0
			k.kasten(Vector3(cos(v) * 0.274, 0.0, sin(v) * 0.274), Vector3(0.022, 0.003, 0.006), PAPIER, Basis(Vector3.UP, -v))
			if i % 3 == 0:
				k.kasten(Vector3(cos(v + 0.05) * 0.274, 0.0, sin(v + 0.05) * 0.274), Vector3(0.022, 0.003, 0.006), PAPIER, Basis(Vector3.UP, -v)))
	for i in 3:
		var p := Vector3(1.6 + [0.12, -0.42, 0.7][i], 1.75 + [0.09, 0.3, -0.5][i], 0.06) + Vector3(0.018, 0.018, 0.14)
		for j in 4:
			k.kasten(p + Vector3(cos(j * PI / 2.0), sin(j * PI / 2.0), 0) * 0.013, Vector3(0.026, 0.002, 0.04), [Color("#c23a2a"), Color("#2f5a8a"), Color("#e0b040")][i], Basis(Vector3.BACK, j * PI / 2.0))
		k.rohr(p - Vector3(0.008, 0.008, 0.06), p - Vector3(0.002, 0.002, 0.01), 0.009, MESSING, 7)
	# Abstandhalter, Trafo und Kabel der Leuchtröhre
	k.stelle(Vector3(-9.8, 0, 16), 90)
	for p: Vector2 in [Vector2(-1.9, 2.95), Vector2(-1.4, 3.15), Vector2(-0.9, 2.95), Vector2(-0.4, 3.15), Vector2(0.1, 2.95)]:
		k.rohr(Vector3(p.x, p.y, 0.0), Vector3(p.x, p.y, 0.08), 0.01, Color("#a8c8d0"), 8)
		k.drehteil(Vector3(p.x, p.y, 0.0), [[0.0, 0.022], [0.01, 0.02]], SCHWARZ, 9, Basis(Vector3.RIGHT, PI / 2.0))
	k.quader(Vector3(-2.3, 2.84, 0.05), Vector3(0.26, 0.14, 0.1), SCHWARZ.lightened(0.1), 0.01)
	Feinbau.kabel(k, [Vector3(-2.17, 2.9, 0.06), Vector3(-1.9, 2.94, 0.05)], 0.006, SCHWARZ, 0.03, false)
	# Plakate: Klebestreifen und Eselsohren
	for p: Array in [[Vector2(-2.6, 2.1), -4.0], [Vector2(3.1, 2.2), 4.0]]:
		for e: Vector2 in Feinbau.ecken(p[0], Vector2(0.82, 1.12), 0.02):
			k.feld(e, Vector2(0.11, 0.035), 0.022, Color("#d8d0b0"), 45.0 if (e - p[0]).x * (e - p[0]).y < 0.0 else -45.0)
	# Pokale: Henkel, Sockel, Schildchen, kleine Figur. Regal mit Konsolen und Staub
	k.stelle(Vector3(-1.15, 0, 16), -90)
	for i in 6:
		var h := [0.34, 0.24, 0.42, 0.2, 0.3, 0.26][i] as float
		var ton := MESSING if i != 3 else CHROM
		var x := -0.2 + i * 0.32
		k.quader(Vector3(x, 1.75, 0.14), Vector3(0.14, 0.035, 0.14), DUNKELHOLZ, 0.006)
		k.quader(Vector3(x, 1.758, 0.2115), Vector3(0.07, 0.018, 0.003), ton.lightened(0.2), 0.001)
		for s: float in [-1.0, 1.0]:
			var vor := Vector3(x + s * 0.055, 1.75 + h * 0.62, 0.14)
			for j in range(1, 8):
				var w := -PI / 2.0 + j * PI / 7.0
				var p := Vector3(x + s * (0.062 + cos(w) * 0.05), 1.75 + h * 0.8 + sin(w) * h * 0.18, 0.14)
				k.rohr(vor, p, 0.0055, ton, 6)
				vor = p
		MoebelFein.draht(k, Vector3(x, 1.75 + h, 0.14), 0.075, 0.005, ton.lightened(0.15), 16)
		MoebelFein.draht(k, Vector3(x, 1.75 + h * 0.72, 0.14), 0.066, 0.003, ton.darkened(0.2), 14)
		k.kugel(Vector3(x, 1.75 + h * 0.5, 0.14), 0.02, ton, 8)
	for x: float in [-0.25, 1.45]:
		k.quader(Vector3(x, 1.48, 0.02), Vector3(0.05, 0.22, 0.03), HOLZ, 0.006)
		k.kasten(Vector3(x, 1.61, 0.12), Vector3(0.035, 0.035, 0.26), HOLZ, Basis(Vector3.RIGHT, -0.75))
	BackstageWindfang.leistenrahmen(k, Vector2(-2.44, 1.31), Vector2(-1.36, 2.69), [[0.0, 0.0], [0.0, 0.055], [0.02, 0.066], [0.055, 0.05]], HOLZ.lightened(0.05))
	k.quader(Vector3(-1.9, 1.3, 0.09), Vector3(0.9, 0.02, 0.07), HOLZ, 0.004)
	for i in 4:
		k.quader(Vector3(-2.2 + i * 0.16, 1.32, 0.09), Vector3(0.05, 0.012, 0.012), [PAPIER, Color("#e0b040"), Color("#d8609a"), PAPIER][i], 0.003, _r(k, -30, 30))
	for i in 30:
		k.feld(Vector2(-2.15 + (i % 10) * 0.06, 2.3 - (i / 10) * 0.32), Vector2(0.007, 0.07), 0.0622, PAPIER, _r(k, -7, 7))
	# Shirts: Bügel, Nähte, Kragen, Preisschild
	k.stelle(Vector3(-5, 0, 19.84), 180)
	for i in 9:
		var x := -1.6 + i * 0.4
		var ton: Color = [Color("#e84a9a"), Color("#2a2430"), Color("#e8e0d0")][i % 3]
		k.rohr(Vector3(x, 2.25, 0.22), Vector3(x, 2.17, 0.22), 0.004, CHROM, 5)
		MoebelFein.draht(k, Vector3(x, 2.25, 0.22), 0.022, 0.0035, CHROM, 10)
		for s: float in [-1.0, 1.0]:
			k.rohr(Vector3(x, 2.18, 0.22), Vector3(x + s * 0.17, 2.1, 0.22), 0.007, Color("#d8b888"), 6)
			for j in 8:
				k.kasten(Vector3(x + s * 0.165, 1.62 + j * 0.06, 0.249), Vector3(0.003, 0.03, 0.003), ton.lightened(0.35))
			k.kasten(Vector3(x + s * 0.205, 1.94, 0.248), Vector3(0.12, 0.006, 0.004), ton.darkened(0.35), Basis(Vector3.BACK, s * 0.1))
		for j in 9:
			k.kasten(Vector3(x - 0.14 + j * 0.035, 1.568, 0.249), Vector3(0.02, 0.003, 0.003), ton.lightened(0.35))
		k.kasten(Vector3(x + 0.1, 1.7, 0.262), Vector3(0.05, 0.07, 0.002), PAPIER, Basis(Vector3.BACK, _r(k, -0.3, 0.3)))
	BackstageWindfang.leistenrahmen(k, Vector2(2.27, 1.27), Vector2(3.13, 2.33), [[0.0, 0.0], [0.0, 0.055], [0.016, 0.064], [0.045, 0.05]], HOLZ.lightened(0.05))
	# Sessel: Keder, Knöpfe, Beine, Schaumstoff. Kiste davor bleibt frei
	k.stelle(Vector3(-9.2, 0, 13.6), 90)
	for x: float in [-0.48, 0.48]:
		for p: Vector2 in [Vector2(-0.22, 0.58), Vector2(0.22, 0.58), Vector2(0, 0.7), Vector2(-0.22, 0.8), Vector2(0.22, 0.8)]:
			k.kugel(Vector3(x + p.x, p.y, -0.226), 0.017, Color("#4a3018"), 7)
			for s: float in [-1.0, 1.0]:
				k.kasten(Vector3(x + p.x + s * 0.045, p.y, -0.229), Vector3(0.07, 0.006, 0.004), Color("#4a3018"), Basis(Vector3.BACK, s * 0.4))
		for s: float in [-1.0, 1.0]:
			k.rohr(Vector3(x + s * 0.285, 0.49, -0.24), Vector3(x + s * 0.285, 0.49, 0.37), 0.009, Color("#4a3018"), 6)
			for z: float in [-0.3, 0.36]:
				k.drehteil(Vector3(x + s * 0.38, 0.0, z), [[0.0, 0.018], [0.03, 0.03], [0.06, 0.034]], DUNKELHOLZ, 9)
		k.rohr(Vector3(x - 0.28, 0.49, 0.385), Vector3(x + 0.28, 0.49, 0.385), 0.009, Color("#4a3018"), 6)
		for i in 14:
			k.kugel(Vector3(x - 0.4 + i * 0.062, 0.1, 0.421), 0.007, MESSING, 5)
		for i in 9:
			k.kugel(Vector3(x + _r(k, -0.2, 0.2), 0.505, _r(k, 0.1, 0.3)), _r(k, 0.006, 0.02), Color("#e0d09a"), 5)
	# Lampe über dem Kicker: Blechrand, Kettenglieder, Fransen. Balken mit Winkeln, Spinnweben
	k.stelle(Vector3.ZERO)
	for x: float in [-5.6, -4.4]:
		for i in 22:
			k.kasten(Vector3(x, 2.36 + i * 0.048, 16), Vector3(0.026, 0.05, 0.007), MESSING.darkened(0.1), Basis(Vector3.UP, PI / 2.0 * (i % 2)))
	for s: float in [-1.0, 1.0]:
		k.quader(Vector3(-5, 2.17, 16 + s * 0.212), Vector3(1.72, 0.024, 0.012), MESSING, 0.003)
		k.quader(Vector3(-5 + s * 0.852, 2.17, 16), Vector3(0.012, 0.024, 0.43), MESSING, 0.003)
		for i in 44:
			k.kasten(Vector3(-5.83 + i * 0.0386, 2.14, 16 + s * 0.212), Vector3(0.008, 0.06, 0.006), k.schwanke(Color("#c8a040"), 0.2))
	for i in 5:
		var z := 12.9 + i * 1.6
		for x: float in [-9.7, -7.4, -5.1, -2.8, -1.3]:
			for s: float in [-1.0, 1.0]:
				k.quader(Vector3(x, 3.29, z + s * 0.074), Vector3(0.14, 0.1, 0.008), STAHL.darkened(0.15), 0.002)
				for u: float in [-0.04, 0.04]:
					k.kugel(Vector3(x + u, 3.34, z + s * 0.08), 0.011, CHROM.darkened(0.1), 6)
		_webe(k, Vector3(-9.82, 3.4, z + 0.08), Vector3(-9.82, 3.4, z + 0.5), Vector3(-9.82, 3.05, z + 0.08))
		Feinbau.kabel(k, [Vector3(-9.6, 3.25, z), Vector3(-7.4, 3.25, z), Vector3(-5.1, 3.25, z), Vector3(-2.8, 3.25, z), Vector3(-1.4, 3.25, z)], 0.008, SCHWARZ, 0.03)
	for i in 21:
		for s: float in [-1.0, 1.0]:
			k.quader(Vector3(-5.5 + s * 2.18, 3.398, 12.3 + i * 0.37), Vector3(4.2, 0.01, 0.34), k.schwanke(Color("#2c2432"), 0.2))
	# Teppich: Noppen, Brandlöcher, Kaugummi, Kleinkram
	for i in 620:
		var p := Vector3(_r(k, -9.7, -1.3), 0.0092, _r(k, 12.3, 19.7))
		k.matte(p, Vector2(0.03, 0.007), Color("#5f4260") if i % 2 else Color("#3a2338"), _r(k, 0, 180))
	for i in 34:
		var p := Vector3(_r(k, -9.5, -1.5), 0.0122, _r(k, 12.5, 19.3))
		k.drehteil(p, [[0.0, _r(k, 0.012, 0.022)], [0.0015, 0.006]], SCHWARZ if i % 2 else Color("#d8a8b0"), 8)
	Feinbau.streu(k, Rect2(-9.4, 12.4, 8.0, 6.4), 150, ["kippe", "korken", "papier", "konfetti", "zettel", "scherben", "kippe"], 0.0132, [Rect2(-6.2, 15.2, 2.4, 1.6)] as Array[Rect2])


# --- Gasse ---------------------------------------------------------------------------------

static func _gasse(k: Kulisse) -> void:
	# Mauern: Spuren, Moos, Gräser am Fuß
	for w: Array in [[Vector3(9.15, 0, 16), 90.0, -3.8, 3.8, [Rect2(-1.6, 0, 1.6, 2.5), Rect2(1.0, 1.7, 1.2, 1.3)]], [Vector3(12, 0, 12.15), 0.0, -2.8, 3.5, [Rect2(0.2, 1.6, 2.8, 1.5)]], [Vector3(17.85, 0, 16), -90.0, -3.8, 3.8, []],
			[Vector3(13.5, 0, 19.85), 180.0, -4.3, -1.1, []], [Vector3(13.5, 0, 19.85), 180.0, 2.1, 4.3, []]]:
		k.stelle(w[0], w[1])
		var frei: Array[Rect2] = []
		frei.assign(w[4])
		_wandspuren(k, w[2], w[3], 2.9, 1.2, true, frei)
		for i in int((w[3] - w[2]) * 2.6):
			var x := _r(k, w[2], w[3])
			if not frei.any(func(r: Rect2) -> bool: return r.position.y < 0.3 and x > r.position.x - 0.1 and x < r.end.x + 0.1):
				Feinbau.grasbueschel(k, Vector3(x, 0.01, _r(k, 0.06, 0.14)), _r(k, 0.08, 0.26), k.schwanke(Color("#5a7238"), 0.2), 9)
	# Hallenwand: Leitungen, Lampe, Lüftung, Kamera. Klowand: Lüftergitter mit Nieten
	k.stelle(Vector3(12, 0, 12.2))
	Feinbau.rohrleitung(k, [Vector3(-2.2, 3.5, 0.08), Vector3(3.4, 3.5, 0.08)], 0.04, Color("#8a5a3a"), 0.9)
	Feinbau.rohrleitung(k, [Vector3(-2.2, 3.62, 0.07), Vector3(3.4, 3.62, 0.07)], 0.022, STAHL, 0.9)
	Feinbau.lueftung(k, Vector2(-1.2, 2.9), Vector2(0.6, 0.45))
	Feinbau.schaltkasten(k, Vector2(-1.9, 1.5), Vector2(0.42, 0.6))
	Feinbau.klimageraet(k, Vector2(0.4, 4.3))
	Feinbau.kamera(k, Vector2(3.1, 3.0), -30)
	for y: float in [0.5, 1.7, 2.9, 4.1, 5.3]:
		k.drehteil(Vector3(-2.4, y, 0.07), [[0.0, 0.082], [0.05, 0.082]], STAHL, 12)
		for s: float in [-1.0, 1.0]:
			k.kugel(Vector3(-2.4 + s * 0.09, y + 0.025, 0.09), 0.013, CHROM, 6)
	k.stelle(Vector3(9.15, 0, 16), 90)
	BackstageWindfang.leistenrahmen(k, Vector2(1.14, 1.89), Vector2(2.06, 2.81), [[0.0, 0.33], [0.0, 0.37], [0.014, 0.378], [0.05, 0.355]], STAHL.lightened(0.1))
	Feinbau.schrauben(k, Feinbau.ecken(Vector2(1.6, 2.35), Vector2(0.92, 0.92), 0.03), 0.37, 0.011, CHROM)
	for i in 17:
		k.rohr(Vector3(1.24 + i * 0.045, 1.98, 0.372), Vector3(1.24 + i * 0.045, 2.72, 0.372), 0.0035, Color("#4a4c54"), 4)
	for i in 20:
		k.kugel(Vector3(1.3 + _r(k, 0, 0.6), 1.9 - _r(k, 0, 0.03), 0.3), _r(k, 0.01, 0.025), Color("#6a7a4a"), 5)
	# Tor: Spitzen, Schellen, Scharniere, Ketten
	k.stelle(Vector3(13.5, 0, 19.85), 180)
	for i in 17:
		var x := -0.78 + i * 0.16
		var h := 2.72 + (i % 2) * 0.1
		k.drehteil(Vector3(x, h, -0.05), [[0.0, 0.022], [0.03, 0.03], [0.05, 0.022], [0.15, 0.002]], STAHL.darkened(0.15), 7)
		for y: float in [0.16, 2.66]:
			k.quader(Vector3(x, y - 0.03, -0.012), Vector3(0.05, 0.06, 0.016), STAHL.darkened(0.1), 0.003)
		k.drehteil(Vector3(x, 1.5, -0.05), [[0.0, 0.018], [0.01, 0.026], [0.04, 0.026], [0.05, 0.018]], STAHL.darkened(0.1), 8)
	for x: float in [-0.83, 1.83]:
		for y: float in [0.45, 1.4, 2.35]:
			k.drehteil(Vector3(x, y, 0.0), [[0.0, 0.03], [0.14, 0.03]], STAHL.lightened(0.05), 10)
			k.quader(Vector3(x - signf(x - 0.5) * 0.1, y + 0.03, -0.01), Vector3(0.2, 0.08, 0.014), STAHL.lightened(0.05), 0.004)
	# Container: Griffe, Rollen, Scharnierstange, Warnstreifen, Beulen und Aufkleber
	k.stelle(Vector3(11.4, 0, 13.0))
	for x: float in [-1.05, 1.05]:
		for z: float in [-0.48, 0.48]:
			k.drehteil(Vector3(x - 0.03, 0.075, z), [[0.0, 0.075], [0.06, 0.075]], SCHWARZ, 14, Basis(Vector3.BACK, -PI / 2.0))
			k.drehteil(Vector3(x - 0.035, 0.075, z), [[0.0, 0.03], [0.07, 0.03]], CHROM, 10, Basis(Vector3.BACK, -PI / 2.0))
			k.quader(Vector3(x, 0.1, z), Vector3(0.1, 0.05, 0.12), STAHL, 0.005)
	k.rohr(Vector3(-1.2, 1.1, 0.7), Vector3(1.2, 1.1, 0.7), 0.02, STAHL, 9)
	for x: float in [-1.2, -0.4, 0.4, 1.2]:
		k.rohr(Vector3(x, 1.1, 0.7), Vector3(x, 1.1, 0.62), 0.016, STAHL, 7)
	for i in 6:
		for y: float in [0.24, 0.66, 1.08]:
			k.kugel(Vector3(-1.05 + i * 0.42, y, 0.648), 0.014, Color("#3a7a62"), 6)
	for i in 14:
		k.kasten(Vector3(-1.1 + i * 0.17, 0.155, 0.624), Vector3(0.1, 0.05, 0.004), Color("#d8b030") if i % 2 else Color("#a83a2a"), Basis(Vector3.BACK, 0.5))
	for i in 5:
		k.quader(Vector3(-0.84 + i * 0.42, 0.4 + (i % 2) * 0.2, 0.6225), Vector3(0.2, 0.14, 0.003), [Color("#e0a83a"), PAPIER, Color("#e05a8a"), Color("#2fa8a0"), PAPIER][i], 0.001)
		k.quader(Vector3(-0.84 + i * 0.42, 0.45 + (i % 2) * 0.2, 0.6255), Vector3(0.13, 0.02, 0.002), SCHWARZ)
	for i in 30:
		k.kasten(Vector3(_r(k, -1.2, 1.2), _r(k, 0.25, 1.15), 0.6222), Vector3(_r(k, 0.03, 0.12), _r(k, 0.008, 0.03), 0.002), Color("#7a4a30"), Basis(Vector3.BACK, _r(k, -0.3, 0.3)))
	# Säcke: Knoten und Falten
	for i in 6:
		var o := Vector3([1.7, 2.1, 1.85, -1.75, 2.45, 1.5][i], 0, [0.3, 0.05, 0.75, 0.2, 0.5, 1.0][i])
		k.drehteil(o + Vector3.UP * 0.45, [[0.0, 0.074], [0.014, 0.08], [0.028, 0.074]], Color("#c23a2a") if i % 2 else Color("#d8b030"), 9)
		for j in 11:
			var w := TAU * j / 11.0
			var d := Vector3(cos(w), 0, sin(w))
			k.rohr(o + d * 0.295 + Vector3.UP * 0.13, o + d * 0.262 + Vector3.UP * 0.335, 0.008, Color("#3a3a46"), 4)
			k.rohr(o + d * 0.262 + Vector3.UP * 0.335, o + d * 0.085 + Vector3.UP * 0.45, 0.008, Color("#3a3a46"), 4)
			Feinbau.blatt(k, o + d * 0.06 + Vector3.UP * 0.53, o + d.rotated(Vector3.UP, 0.5) * 0.06 + Vector3.UP * 0.53, o + d.rotated(Vector3.UP, 0.25) * 0.14 + Vector3.UP * 0.6, Vector3.UP, Color("#3a3a46"), true)
	# Tonnen: Räder, Griffe, Rippen, Nummern
	k.stelle(Vector3(9.55, 0, 18.7), 90)
	for s: float in [-1.0, 1.0]:
		var x := -s * 0.32
		var ton := Color("#3f4a54") if s < 0 else Color("#8a6a2a")
		k.rohr(Vector3(x - 0.24, 1.1, 0.345), Vector3(x + 0.24, 1.1, 0.345), 0.014, ton.darkened(0.2), 8)
		for u: float in [-0.22, 0.22]:
			k.rohr(Vector3(x + u, 1.1, 0.345), Vector3(x + u, 1.1, 0.3), 0.012, ton.darkened(0.2), 7)
		for j in 5:
			k.quader(Vector3(x - 0.2 + j * 0.1, 0.14, 0.3), Vector3(0.016, 0.5, 0.012), ton.lightened(0.1), 0.003)
		k.quader(Vector3(x, 0.72, 0.3), Vector3(0.2, 0.13, 0.008), PAPIER, 0.002)
		for j in 3:
			k.feld(Vector2(x - 0.05 + j * 0.05, 0.785), Vector2(0.024, 0.07), 0.309, SCHWARZ)
		Feinbau.aufkleber(k, Vector2(x + 0.12, 0.95), 0.1, 0.302)
	# Paletten: Nägel und Brandzeichen an den Stirnseiten
	k.stelle(Vector3(17.4, 0, 15.4), 90)
	for i in 5:
		for j in 5:
			for x: float in [-0.7, 0.0, 0.7]:
				for u: float in [-0.025, 0.025]:
					if i == 4:
						k.drehteil(Vector3(x + u, i * 0.145 + 0.1152, -0.35 + j * 0.17), [[0.0, 0.007], [0.002, 0.006]], STAHL, 6)
		for x: float in [-0.7, 0.0, 0.7]:
			k.quader(Vector3(x, i * 0.145 + 0.02, 0.4), Vector3(0.07, 0.045, 0.002), Color("#3a2618"))
			k.quader(Vector3(x, i * 0.145 + 0.03, 0.4015), Vector3(0.045, 0.022, 0.002), Color("#8a6238"))
	# Boden: Risse, Flicken, Gully, Kanaldeckel, Kies, Laub, Scherben, Kippen
	k.stelle(Vector3.ZERO)
	Feinbau.gully(k, Vector3(16.9, 0.012, 13.0), 0)
	Feinbau.kanaldeckel(k, Vector3(14.3, 0.0125, 15.0), 0.4)
	for p: Array in [[Vector3(10.9, 0.0118, 17.4), Vector2(1.1, 0.8), 12.0], [Vector3(15.6, 0.0118, 18.6), Vector2(0.9, 1.1), -20.0]]:
		Feinbau.flicken(k, p[0], p[1], p[2], Color("#3a3942"))
	Feinbau.an(k, Feinbau.liegend(Vector3(13.5, 0.0118, 16)), func() -> void:
		for i in 26:
			Feinbau.riss(k, Vector2(_r(k, -3.8, 3.8), _r(k, -3.4, 3.4)), _r(k, 0, TAU), _r(k, 0.5, 1.5), 0.016, i * 0.00003, Color("#232229"), 2))
	for p: Vector3 in [Vector3(12.0, 0.023, 16.6), Vector3(15.5, 0.02, 13.9)]:
		Feinbau.pfuetzenrand(k, p, Vector2(1.3, 1.3) if p.x < 13.0 else Vector2(0.55, 0.5), 0, Color("#5f5a60"))
	Feinbau.streu(k, Rect2(9.4, 12.6, 8.2, 7.0), 300, ["kippe", "korken", "kiesel", "kiesel", "laub", "laub", "scherben", "papier", "zettel", "kiesel"], 0.0135, [Rect2(10.1, 12.3, 2.6, 1.4)] as Array[Rect2])
	# Wäscheleine: Klammern. Lampe am Mast: Kabel und Falter
	for i in 12:
		var t := (i + 1) / 13.0
		var p := Vector3(9.3, 2.95, 15.0).lerp(Vector3(17.7, 3.05, 13.4), t) + Vector3.DOWN * 0.4 * 4.0 * t * (1.0 - t)
		k.quader(p + Vector3(0, -0.05, 0), Vector3(0.014, 0.08, 0.02), [Color("#d8b888"), Color("#4a8ab0"), Color("#c23a4a")][i % 3], 0.003)
	k.rohr(Vector3(14.82, 0.3, 19.5), Vector3(14.85, 3.6, 19.5), 0.01, SCHWARZ, 5)
	for y: float in [0.6, 1.4, 2.2, 3.0]:
		k.drehteil(Vector3(14.9, y, 19.55), [[0.0, 0.096], [0.02, 0.096]], CHROM.darkened(0.2), 12)
