class_name Feinbau
## Kleinkram und Beschläge für Räume und Straßen: Leisten, Schrauben, Kabel, Rohre, Risse, Aufkleber, Müll, Lampen, Fenster, Regalfüllung.
## Alles zeichnet in eine Kulisse und nimmt deren Lage. Wandteile stehen auf der Ebene z = 0 und zeigen nach +z, Bodenteile liegen auf y.
## Nichts hier hat eine Kollision. Wer viel davon baut, speichert die Netze vorab, siehe Netzlager.

const STAHL := Color("#7b8088")
const EISEN := Color("#3a3c44")
const ROST := Color("#8a4a28")
const PAPIER := Color("#cfc6b0")
const KREIDE := Color("#b9b6c4")
const TEER := Color("#1c1a22")
const BUNT: Array[Color] = [Color("#d8503a"), Color("#e0b030"), Color("#3f9a8a"), Color("#4a78b8"), Color("#d8609a"), Color("#8a62b0"), Color("#7aa040"), Color("#d8d0bc")]
const GLASTOENE: Array[Color] = [Color("#3f6a34"), Color("#5a3820"), Color("#3f7a5c"), Color("#7a5a28")]


# --- Hilfen ---------------------------------------------------------------

## Baut an einer anderen Stelle weiter und kehrt danach zurück. lage gilt innerhalb der jetzigen Lage.
static func an(k: Kulisse, lage: Transform3D, macht: Callable) -> void:
	var war := k.lage
	k.lage = war * lage
	macht.call()
	k.lage = war


static func dreh_y(grad: float, ort := Vector3.ZERO) -> Transform3D:
	return Transform3D(Basis(Vector3.UP, deg_to_rad(grad)), ort)


static func dreh_z(grad: float, ort := Vector3.ZERO) -> Transform3D:
	return Transform3D(Basis(Vector3.BACK, deg_to_rad(grad)), ort)


## Boden als Zeichenfläche: Was sonst an der Wand hängt, liegt damit auf y und zeigt nach oben
static func liegend(ort: Vector3, grad := 0.0) -> Transform3D:
	return Transform3D(Basis(Vector3.UP, deg_to_rad(grad)) * Basis(Vector3.RIGHT, -PI / 2.0), ort)


static func eine(k: Kulisse, liste: Array) -> Variant:
	return liste[k.zufall.randi() % liste.size()]


static func rnd(k: Kulisse, a: float, b: float) -> float:
	return k.zufall.randf_range(a, b)


## Dreieck, das nach hin schaut, egal wie herum die Ecken stehen
static func blatt(k: Kulisse, a: Vector3, b: Vector3, c: Vector3, hin: Vector3, ton: Color, beidseitig := false) -> void:
	if (c - a).cross(b - a).dot(hin) < 0.0:
		var t := b
		b = c
		c = t
	k.dreieck(a, b, c, ton)
	if beidseitig:
		k.dreieck(a, c, b, ton.darkened(0.22))


## Band mit Dicke zwischen zwei Linien gleicher Länge in der Ebene z = 0
static func _band(k: Kulisse, innen: PackedVector2Array, aussen: PackedVector2Array, z: float, ton: Color, z_aussen := INF) -> void:
	var za := z if z_aussen == INF else z_aussen
	for i in innen.size():
		var j := (i + 1) % innen.size()
		var t := k.schwanke(ton, 0.08)
		blatt(k, Vector3(innen[i].x, innen[i].y, z), Vector3(aussen[i].x, aussen[i].y, za), Vector3(aussen[j].x, aussen[j].y, za), Vector3.BACK, t)
		blatt(k, Vector3(innen[i].x, innen[i].y, z), Vector3(aussen[j].x, aussen[j].y, za), Vector3(innen[j].x, innen[j].y, z), Vector3.BACK, t)


static func _umriss(k: Kulisse, r: Vector2, ecken: int, wild := 0.2) -> PackedVector2Array:
	var p := PackedVector2Array()
	for i in ecken:
		p.append(Vector2.from_angle(TAU * i / ecken) * r * rnd(k, 1.0 - wild, 1.0 + wild * 0.6))
	return p


# --- Kleinteile an der Wand ------------------------------------------------

## Sechskant mit Scheibe
static func schraube(k: Kulisse, ort: Vector2, z := 0.0, r := 0.014, ton := STAHL) -> void:
	an(k, Transform3D(Basis(Vector3.RIGHT, PI / 2.0), Vector3(ort.x, ort.y, z)), func() -> void:
		k.drehteil(Vector3.ZERO, [[0.0, r * 1.7], [r * 0.3, r * 1.6]], ton.darkened(0.25), 8)
		k.drehteil(Vector3(0, r * 0.3, 0), [[0.0, r], [r * 0.75, r * 0.88]], ton, 6))


static func schrauben(k: Kulisse, orte: Array, z := 0.0, r := 0.014, ton := STAHL) -> void:
	for o: Vector2 in orte:
		schraube(k, o, z, r, ton)


## Vier Schrauben in den Ecken einer Platte
static func ecken(mitte: Vector2, g: Vector2, rand := 0.05) -> Array:
	var h := g / 2.0 - Vector2.ONE * rand
	return [mitte + Vector2(-h.x, -h.y), mitte + Vector2(h.x, -h.y), mitte + h, mitte + Vector2(-h.x, h.y)]


## Leiste am Fuß der Wand in Stücken: Brett, Rundstab, Fugen, Nägel, hier und da abgestoßen oder lose
static func sockelleiste(k: Kulisse, a: float, e: float, hoch := 0.14, tief := 0.025, ton := Color("#4a3a34"), stueck := 1.6) -> void:
	var n := maxi(1, roundi((e - a) / stueck))
	for i in n:
		var l := a + (e - a) * i / n
		var r := a + (e - a) * (i + 1) / n
		var t := k.schwanke(ton, 0.1)
		an(k, dreh_z(rnd(k, -0.5, 0.5) if k.zufall.randf() < 0.2 else 0.0, Vector3((l + r) / 2.0, 0, 0)), func() -> void:
			var b := r - l - 0.008
			k.quader(Vector3(0, 0, tief / 2.0), Vector3(b, hoch * 0.8, tief), t, 0.006)
			k.quader(Vector3(0, hoch * 0.8, tief * 0.35), Vector3(b, hoch * 0.2, tief * 0.7), t.lightened(0.12), 0.005)
			for x: float in [-0.42, 0.0, 0.42]:
				k.klecks(Vector2(x * b, hoch * 0.45), Vector2(0.006, 0.006), tief + 0.001, t.darkened(0.55), 5)
			if k.zufall.randf() < 0.5:
				k.klecks(Vector2(rnd(k, -0.4, 0.4) * b, hoch * 0.72), Vector2(rnd(k, 0.03, 0.08), 0.014), tief + 0.0015, t.lightened(0.3), 6))


## Fugen als feine dunkle Linien. abstand: Breite und Höhe der Platten, 0 lässt eine Richtung weg
static func fugen(k: Kulisse, von: Vector2, bis: Vector2, abstand: Vector2, z := 0.004, ton := Color("#26222c"), breit := 0.012) -> void:
	if abstand.x > 0.0:
		for i in range(1, ceili((bis.x - von.x) / abstand.x)):
			k.feld(Vector2(von.x + i * abstand.x, (von.y + bis.y) / 2.0), Vector2(breit, bis.y - von.y), z, ton)
	if abstand.y > 0.0:
		for i in range(1, ceili((bis.y - von.y) / abstand.y)):
			k.feld(Vector2((von.x + bis.x) / 2.0, von.y + i * abstand.y), Vector2(bis.x - von.x, breit), z, ton)


## Kabel entlang der Punkte, dazwischen durchhängend, mit Schellen an jedem Punkt
static func kabel(k: Kulisse, punkte: Array, r := 0.012, ton := Color("#1a171e"), haengt := 0.05, schellen := true) -> void:
	for i in punkte.size() - 1:
		var a: Vector3 = punkte[i]
		var b: Vector3 = punkte[i + 1]
		var n := clampi(roundi(a.distance_to(b) / 0.35), 3, 12)
		var vor := a
		for j in range(1, n + 1):
			var t := float(j) / n
			var p := a.lerp(b, t) + Vector3.DOWN * haengt * 4.0 * t * (1.0 - t)
			k.rohr(vor, p, r, ton, 5)
			vor = p
	if schellen:
		for p: Vector3 in punkte:
			k.quader(p + Vector3(0, -r * 1.6, 0), Vector3(r * 2.6, r * 3.2, r * 2.8), STAHL.darkened(0.2), 0.003)


## Rohrleitung mit Muffen an den Knicken und Schellen auf der Strecke
static func rohrleitung(k: Kulisse, punkte: Array, r := 0.04, ton := STAHL, schelle := 1.1) -> void:
	for i in punkte.size() - 1:
		var a: Vector3 = punkte[i]
		var b: Vector3 = punkte[i + 1]
		k.rohr(a, b, r, ton, 8)
		var d := (b - a).normalized()
		for p: Vector3 in [a + d * r * 0.6, b - d * r * 0.6]:
			k.rohr(p - d * r * 0.8, p + d * r * 0.8, r * 1.28, ton.lightened(0.08), 8)
		var n := int(a.distance_to(b) / schelle)
		for j in n:
			var m := a.lerp(b, (j + 0.5) / n)
			k.rohr(m - d * 0.016, m + d * 0.016, r * 1.2, ton.darkened(0.4), 8)
			k.quader(Vector3(m.x, m.y - 0.02, m.z / 2.0), Vector3(0.03, 0.04, maxf(m.z, 0.02)), ton.darkened(0.5))
	for p: Vector3 in punkte:
		k.kugel(p, r * 1.05, ton, 8)


## Fallrohr von unten bis hoch: Bogen am Fuß, Muffen, Schellen mit Schrauben, Trichter, Rost
static func fallrohr(k: Kulisse, x: float, hoch: float, ton := Color("#6a5a4a"), r := 0.055) -> void:
	var z := r + 0.07
	k.rohr(Vector3(x, 0.32, z), Vector3(x, hoch - 0.2, z), r, ton, 8)
	k.rohr(Vector3(x, 0.34, z), Vector3(x + 0.02, 0.16, z + 0.12), r, ton, 8)
	k.rohr(Vector3(x + 0.02, 0.17, z + 0.11), Vector3(x + 0.03, 0.12, z + 0.24), r * 1.1, ton.darkened(0.1), 8)
	an(k, Transform3D(Basis.IDENTITY, Vector3(x, hoch - 0.24, z)), func() -> void:
		k.drehteil(Vector3.ZERO, [[0.0, r * 1.05], [0.05, r * 1.2], [0.2, r * 2.2], [0.25, r * 2.3]], ton.lightened(0.05), 8))
	var y := 0.7
	while y < hoch - 0.4:
		k.rohr(Vector3(x, y - 0.018, z), Vector3(x, y + 0.018, z), r * 1.22, ton.darkened(0.35), 8)
		k.quader(Vector3(x, y - 0.025, 0.03), Vector3(0.2, 0.05, 0.06), ton.darkened(0.4), 0.005)
		for s: float in [-0.08, 0.08]:
			schraube(k, Vector2(x + s, y), 0.06, 0.009)
		if k.zufall.randf() < 0.6:
			k.schliere(Vector2(x + rnd(k, -0.07, 0.07), y - 0.03), 0.025, rnd(k, 0.2, 0.7), 0.05, ROST.darkened(0.4))
		y += rnd(k, 1.2, 1.5)
	y = 1.9
	while y < hoch - 0.6:
		k.rohr(Vector3(x, y, z), Vector3(x, y + 0.09, z), r * 1.14, ton.lightened(0.1), 8)
		y += 2.0


## Dachrinne in x-Richtung: halbe Schale, Haken, Endkappen, Dreck darin
static func regenrinne(k: Kulisse, a: Vector3, lang: float, ton := Color("#6a5a4a"), r := 0.08) -> void:
	for i in 5:
		var w := PI + PI * i / 5.0
		var v := PI + PI * (i + 1) / 5.0
		var p := Vector3(0, sin(w), cos(w)) * r
		var q := Vector3(0, sin(v), cos(v)) * r
		var l := Vector3(lang, 0, 0)
		var t := k.schwanke(ton, 0.06)
		var hin := (p + q) / 2.0
		blatt(k, a + p, a + q, a + q + l, hin, t, true)
		blatt(k, a + p, a + q + l, a + p + l, hin, t, true)
	k.rohr(a + Vector3(0, 0, r), a + Vector3(lang, 0, r), 0.012, ton.lightened(0.12), 5)
	for i in maxi(2, roundi(lang / 0.8)):
		var x := a.x + lang * (i + 0.5) / maxi(2, roundi(lang / 0.8))
		k.quader(Vector3(x, a.y - 0.01, a.z), Vector3(0.025, 0.02, r * 2.2), ton.darkened(0.4))
		if k.zufall.randf() < 0.4:
			grasbueschel(k, Vector3(x + 0.2, a.y - 0.03, a.z), 0.14, Color("#566a34"), 5)


# --- Geräte an der Wand -----------------------------------------------------

## Außengerät mit Lüfterrad hinter dem Gitter, Lamellen, Konsolen, Schlauch und Tropfspur. ort ist die Mitte der Unterkante.
static func klimageraet(k: Kulisse, ort: Vector2, ton := Color("#a8a49c"), tropft := 0.9) -> void:
	an(k, Transform3D(Basis.IDENTITY, Vector3(ort.x, ort.y, 0)), func() -> void:
		k.quader(Vector3(0, 0, 0.27), Vector3(0.94, 0.62, 0.36), ton, 0.025)
		k.quader(Vector3(0, 0.62, 0.27), Vector3(0.98, 0.025, 0.4), ton.darkened(0.12), 0.01)
		k.quader(Vector3(-0.14, 0.05, 0.452), Vector3(0.54, 0.52, 0.006), ton.darkened(0.72))
		var m := Vector3(-0.14, 0.31, 0.458)
		for i in 5:
			var w := TAU * i / 5.0 + 0.3
			var v := Vector3(cos(w), sin(w), 0)
			var q := Vector3(-sin(w), cos(w), 0)
			blatt(k, m + v * 0.05 - q * 0.03, m + v * 0.21 - q * 0.02, m + v * 0.19 + q * 0.1, Vector3.BACK, Color("#5a5c66"))
			blatt(k, m + v * 0.05 - q * 0.03, m + v * 0.19 + q * 0.1, m + v * 0.05 + q * 0.04, Vector3.BACK, Color("#4a4c56"))
		for r: float in [0.09, 0.15, 0.2, 0.25]:
			for i in 14:
				var p := m + Vector3(cos(TAU * i / 14.0), sin(TAU * i / 14.0), 0.0) * r + Vector3(0, 0, 0.02)
				var q := m + Vector3(cos(TAU * (i + 1) / 14.0), sin(TAU * (i + 1) / 14.0), 0.0) * r + Vector3(0, 0, 0.02)
				k.rohr(p, q, 0.005, ton.lightened(0.1), 3)
		for i in 4:
			var v := Vector3(cos(PI * i / 4.0), sin(PI * i / 4.0), 0) * 0.255
			k.rohr(m - v + Vector3(0, 0, 0.022), m + v + Vector3(0, 0, 0.022), 0.006, ton.lightened(0.1), 3)
		k.quader(Vector3(0.29, 0.12, 0.452), Vector3(0.26, 0.4, 0.008), ton.lightened(0.06))
		for i in 6:
			k.quader(Vector3(0.29, 0.34 + i * 0.026, 0.458), Vector3(0.2, 0.01, 0.008), ton.darkened(0.55))
		k.feld(Vector2(0.27, 0.22), Vector2(0.13, 0.07), 0.459, PAPIER)
		k.feld(Vector2(0.27, 0.235), Vector2(0.1, 0.012), 0.4605, Color("#a83a30"))
		schrauben(k, ecken(Vector2(0, 0.31), Vector2(0.94, 0.62), 0.03), 0.451, 0.008)
		for s: float in [-0.32, 0.32]:
			k.quader(Vector3(s, -0.05, 0.24), Vector3(0.045, 0.04, 0.48), EISEN)
			k.quader(Vector3(s, -0.34, 0.02), Vector3(0.045, 0.32, 0.035), EISEN)
			k.rohr(Vector3(s, -0.3, 0.03), Vector3(s, -0.03, 0.42), 0.013, EISEN, 5)
			schraube(k, Vector2(s, -0.26), 0.038, 0.01)
		k.rohr(Vector3(0.44, 0.1, 0.2), Vector3(0.53, 0.05, 0.12), 0.018, Color("#c8c4b8"), 6)
		k.rohr(Vector3(0.53, 0.05, 0.12), Vector3(0.53, -0.5, 0.04), 0.018, Color("#c8c4b8"), 6)
		k.schliere(Vector2(0.53, -0.5), 0.05, tropft, 0.006, Color("#3a2a24"))
		for i in 3:
			k.schliere(Vector2(-0.3 + i * 0.25, 0.04), 0.018, rnd(k, 0.03, 0.1), 0.4605, ROST.darkened(0.2)))


## Wandlampe mit Gehäuse, Glas und Schutzkorb. an_: leuchtet sie?
static func wandlampe(k: Kulisse, ort: Vector2, ton := Color("#ffc87a"), an_ := true, gross := 1.0) -> void:
	an(k, Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * gross), Vector3(ort.x, ort.y, 0)), func() -> void:
		k.quader(Vector3(0, -0.09, 0.02), Vector3(0.2, 0.2, 0.04), EISEN, 0.01)
		schrauben(k, ecken(Vector2(0, 0.01), Vector2(0.2, 0.2), 0.025), 0.04, 0.008)
		k.rohr(Vector3(0, 0.04, 0.03), Vector3(0, 0.07, 0.17), 0.018, EISEN, 6)
		k.drehteil(Vector3(0, 0.0, 0.18), [[0.0, 0.085], [0.05, 0.08], [0.09, 0.03], [0.11, 0.02]], EISEN.lightened(0.1), 8)
		k.stoff = "hell" if an_ else "matt"
		k.drehteil(Vector3(0, -0.15, 0.18), [[0.0, 0.03], [0.03, 0.055], [0.15, 0.062]], ton if an_ else Color("#6a6458"), 8)
		k.stoff = "matt"
		for i in 6:
			var v := Vector3(cos(TAU * i / 6.0), 0, sin(TAU * i / 6.0))
			k.rohr(Vector3(0, 0.0, 0.18) + v * 0.078, Vector3(0, -0.13, 0.18) + v * 0.074, 0.005, EISEN, 4)
			k.rohr(Vector3(0, -0.13, 0.18) + v * 0.074, Vector3(0, -0.175, 0.18), 0.005, EISEN, 4)
			var u := Vector3(cos(TAU * (i + 1) / 6.0), 0, sin(TAU * (i + 1) / 6.0))
			k.rohr(Vector3(0, -0.07, 0.18) + v * 0.077, Vector3(0, -0.07, 0.18) + u * 0.077, 0.005, EISEN, 4))


## Leuchtstoffröhre im Blechgehäuse, längs in x. ort ist die Mitte oben, sie hängt nach unten.
static func roehrenlampe(k: Kulisse, ort: Vector3, lang := 1.2, ton := Color("#dff0ff"), an_ := true) -> void:
	k.quader(ort + Vector3(0, -0.05, 0), Vector3(lang, 0.05, 0.13), Color("#8a8f98"), 0.01)
	for s: float in [-1.0, 1.0]:
		k.quader(ort + Vector3(s * (lang / 2.0 - 0.02), -0.11, 0), Vector3(0.035, 0.07, 0.11), Color("#5a5e66"), 0.006)
		var o := ort + Vector3(0, -0.05, s * 0.09)
		blatt(k, o + Vector3(-lang / 2.0, 0, -s * 0.03), o + Vector3(lang / 2.0, 0, -s * 0.03), o + Vector3(lang / 2.0, -0.05, s * 0.03), Vector3(0, -0.5, -s), Color("#b8bcc4"), true)
		blatt(k, o + Vector3(-lang / 2.0, 0, -s * 0.03), o + Vector3(lang / 2.0, -0.05, s * 0.03), o + Vector3(-lang / 2.0, -0.05, s * 0.03), Vector3(0, -0.5, -s), Color("#b8bcc4"), true)
	k.stoff = "hell" if an_ else "matt"
	k.rohr(ort + Vector3(-lang / 2.0 + 0.04, -0.085, 0), ort + Vector3(lang / 2.0 - 0.04, -0.085, 0), 0.019, ton if an_ else Color("#8a8a8a"), 7)
	k.stoff = "matt"


## Strahler mit Bügel und Kühlrippen. hin: Richtung des Lichts
static func strahler(k: Kulisse, ort: Vector3, hin: Vector3, ton := Color("#ffe0a8"), gross := 1.0) -> void:
	an(k, Transform3D(Basis.looking_at(-hin.normalized(), Vector3.UP if absf(hin.normalized().y) < 0.95 else Vector3.RIGHT).scaled(Vector3.ONE * gross), ort), func() -> void:
		k.quader(Vector3(0, -0.09, 0), Vector3(0.26, 0.18, 0.09), EISEN, 0.015)
		for i in 7:
			k.quader(Vector3(-0.105 + i * 0.035, -0.08, -0.06), Vector3(0.01, 0.16, 0.04), EISEN.lightened(0.08))
		k.quader(Vector3(0, -0.1, 0.05), Vector3(0.29, 0.2, 0.02), EISEN.lightened(0.15), 0.008)
		k.stoff = "hell"
		k.quader(Vector3(0, -0.075, 0.058), Vector3(0.23, 0.15, 0.008), ton)
		k.stoff = "matt"
		for s: float in [-1.0, 1.0]:
			k.quader(Vector3(s * 0.15, -0.02, -0.03), Vector3(0.012, 0.03, 0.16), STAHL)
		k.quader(Vector3(0, -0.02, -0.115), Vector3(0.31, 0.03, 0.012), STAHL))


## Klingeltafel: Rahmen, Namensschilder, Knöpfe, Sprechgitter. Ein paar Namen sind überklebt.
static func klingelschild(k: Kulisse, ort: Vector2, zeilen := 5, spalten := 1) -> void:
	var g := Vector2(0.1 + spalten * 0.17, 0.2 + zeilen * 0.055)
	an(k, Transform3D(Basis.IDENTITY, Vector3(ort.x, ort.y, 0)), func() -> void:
		k.quader(Vector3(0, -g.y / 2.0, 0.012), Vector3(g.x, g.y, 0.024), Color("#8f8d88"), 0.006)
		schrauben(k, ecken(Vector2.ZERO, g, 0.016), 0.024, 0.006)
		for i in 5:
			k.quader(Vector3(0, g.y / 2.0 - 0.045 - i * 0.016, 0.0245), Vector3(g.x * 0.5, 0.006, 0.004), Color("#2a2a30"))
		for s in spalten:
			for z in zeilen:
				var p := Vector2(-g.x / 2.0 + 0.045 + s * 0.17, g.y / 2.0 - 0.16 - z * 0.055)
				k.quader(Vector3(p.x + 0.04, p.y - 0.017, 0.0245), Vector3(0.088, 0.034, 0.005), PAPIER if k.zufall.randf() < 0.75 else eine(k, BUNT), 0.0, 0.0)
				k.feld(Vector2(p.x + 0.036, p.y), Vector2(rnd(k, 0.035, 0.066), 0.008), 0.0285, Color("#3a3440"))
				k.quader(Vector3(p.x + 0.108, p.y - 0.011, 0.027), Vector3(0.022, 0.022, 0.01), Color("#d8d4c8"), 0.003))


## Briefkästen nebeneinander, aus manchen quillt Werbung
static func briefkaesten(k: Kulisse, ort: Vector2, spalten := 3, zeilen := 2, ton := Color("#7a808a")) -> void:
	for s in spalten:
		for z in zeilen:
			var o := Vector3(ort.x + (s - (spalten - 1) / 2.0) * 0.3, ort.y + z * 0.36, 0.09)
			k.quader(o, Vector3(0.28, 0.34, 0.18), k.schwanke(ton, 0.08), 0.012)
			k.quader(o + Vector3(0, 0.24, 0.092), Vector3(0.21, 0.045, 0.008), ton.darkened(0.6))
			k.quader(o + Vector3(0, 0.28, 0.1), Vector3(0.23, 0.02, 0.02), ton.lightened(0.15))
			k.quader(o + Vector3(-0.03, 0.17, 0.092), Vector3(0.12, 0.03, 0.006), PAPIER)
			k.quader(o + Vector3(0.09, 0.1, 0.092), Vector3(0.022, 0.022, 0.012), STAHL, 0.004)
			if k.zufall.randf() < 0.5:
				for i in 3:
					an(k, Transform3D(Basis(Vector3.RIGHT, rnd(k, 0.2, 0.8)), o + Vector3(rnd(k, -0.05, 0.05), 0.262 + i * 0.006, 0.09)), func() -> void:
						k.quader(Vector3.ZERO, Vector3(0.16, 0.006, rnd(k, 0.1, 0.18)), k.schwanke(eine(k, BUNT), 0.1), 0.0, rnd(k, -12, 12)))


## Sicherungskasten mit Tür, Scharnieren, Warnzeichen und Kabelbaum nach unten
static func schaltkasten(k: Kulisse, ort: Vector2, g := Vector2(0.5, 0.7), ton := Color("#7a8078")) -> void:
	an(k, Transform3D(Basis.IDENTITY, Vector3(ort.x, ort.y, 0)), func() -> void:
		k.quader(Vector3(0, -g.y / 2.0, 0.08), Vector3(g.x, g.y, 0.16), ton, 0.012)
		k.quader(Vector3(0, -g.y / 2.0 + 0.03, 0.165), Vector3(g.x - 0.05, g.y - 0.06, 0.015), ton.lightened(0.07), 0.006)
		for y: float in [-0.3, 0.3]:
			k.quader(Vector3(-g.x / 2.0 + 0.012, y * g.y - 0.03, 0.17), Vector3(0.03, 0.07, 0.025), EISEN)
		k.quader(Vector3(g.x / 2.0 - 0.06, -0.03, 0.175), Vector3(0.03, 0.08, 0.02), EISEN, 0.005)
		var o := Vector2(0, g.y * 0.2)
		k.vieleck(PackedVector2Array([o + Vector2(-0.08, -0.06), o + Vector2(0.08, -0.06), o + Vector2(0, 0.08)]), 0.174, Color("#e0b830"))
		k.vieleck(PackedVector2Array([o + Vector2(0.012, 0.045), o + Vector2(-0.022, -0.004), o + Vector2(-0.002, -0.004), o + Vector2(-0.012, -0.045), o + Vector2(0.022, 0.008), o + Vector2(0.002, 0.008)]), 0.1755, Color("#1a1a1c"))
		for i in 4:
			k.rohr(Vector3(-0.12 + i * 0.08, -g.y / 2.0, 0.07), Vector3(-0.12 + i * 0.08, -g.y / 2.0 - 0.08, 0.07), 0.014, EISEN, 6)
			k.rohr(Vector3(-0.12 + i * 0.08, -g.y / 2.0 - 0.07, 0.07), Vector3(-0.1 + i * 0.05, -ort.y + g.y * 0.0 if ort.y < 1.6 else -g.y / 2.0 - 0.7, 0.03), 0.009, [Color("#1a171e"), Color("#4a4a52"), Color("#6a3a30"), Color("#1a171e")][i], 5)
		aufkleber(k, Vector2(-g.x * 0.15, -g.y * 0.25), 0.09, 0.174))


## Überwachungskamera mit Arm und Dach
static func kamera(k: Kulisse, ort: Vector2, dreh := 20.0) -> void:
	an(k, Transform3D(Basis.IDENTITY, Vector3(ort.x, ort.y, 0)), func() -> void:
		k.quader(Vector3(0, -0.07, 0.015), Vector3(0.12, 0.14, 0.03), Color("#8f8d88"), 0.008)
		schrauben(k, ecken(Vector2.ZERO, Vector2(0.12, 0.14), 0.02), 0.03, 0.006)
		k.rohr(Vector3(0, 0, 0.02), Vector3(0, -0.02, 0.16), 0.02, Color("#a8a49c"), 6)
		k.kugel(Vector3(0, -0.02, 0.17), 0.035, Color("#8f8d88"), 7)
		k.lage = k.lage * Transform3D(Basis(Vector3.UP, deg_to_rad(dreh)) * Basis(Vector3.RIGHT, 0.35), Vector3(0, -0.08, 0.2))
		k.quader(Vector3(0, -0.05, 0.05), Vector3(0.11, 0.1, 0.27), Color("#c8c4b8"), 0.015)
		k.quader(Vector3(0, 0.055, 0.07), Vector3(0.14, 0.012, 0.34), Color("#a8a49c"), 0.005)
		k.quader(Vector3(0, -0.035, 0.186), Vector3(0.08, 0.07, 0.01), Color("#14141a"))
		k.stoff = "hell"
		k.quader(Vector3(0.03, 0.02, 0.192), Vector3(0.012, 0.012, 0.004), Color("#ff3020"))
		k.stoff = "matt")


## Lüftungsgitter mit schrägen Lamellen und Dreckfahne
static func lueftung(k: Kulisse, ort: Vector2, g := Vector2(0.5, 0.35), ton := Color("#6a6e76")) -> void:
	an(k, Transform3D(Basis.IDENTITY, Vector3(ort.x, ort.y, 0)), func() -> void:
		k.quader(Vector3(0, -g.y / 2.0, 0.005), Vector3(g.x, g.y, 0.01), Color("#121016"))
		for s: float in [-1.0, 1.0]:
			k.quader(Vector3(s * (g.x / 2.0 - 0.015), -g.y / 2.0, 0.02), Vector3(0.03, g.y, 0.04), ton)
			k.quader(Vector3(0, s * (g.y / 2.0 - 0.015) - 0.015, 0.02), Vector3(g.x, 0.03, 0.04), ton)
		var n := maxi(3, roundi(g.y / 0.05))
		for i in n:
			an(k, Transform3D(Basis(Vector3.RIGHT, 0.6), Vector3(0, -g.y / 2.0 + g.y * (i + 0.5) / n, 0.02)), func() -> void:
				k.quader(Vector3.ZERO, Vector3(g.x - 0.05, 0.006, 0.04), k.schwanke(ton.lightened(0.05), 0.08)))
		schrauben(k, ecken(Vector2.ZERO, g, 0.015), 0.04, 0.007)
		for i in 3:
			k.schliere(Vector2(rnd(k, -0.4, 0.4) * g.x, -g.y / 2.0), 0.03, rnd(k, 0.15, 0.6), 0.004, Color("#2c2430")))


## Fenster mit Rahmen, Flügeln, Bank, Sturz, Griff, Vorhang. art: licht, dunkel, kaputt, bretter. ort ist die Mitte.
static func fenster(k: Kulisse, ort: Vector2, g: Vector2, art := "licht", rahmen := Color("#5a4030"), ton := Color("#ffc870"), stein := Color("#7a727a")) -> void:
	var h := g / 2.0
	an(k, Transform3D(Basis.IDENTITY, Vector3(ort.x, ort.y, 0)), func() -> void:
		# Sturz aus drei Steinen und Bank mit Gefälle, Tropfkante und Konsolen
		for i in 3:
			k.quader(Vector3((i - 1) * (g.x + 0.3) / 3.0, h.y + 0.06, 0.035), Vector3((g.x + 0.3) / 3.0 - 0.012, 0.17, 0.07 + 0.02 * (i % 2)), k.schwanke(stein, 0.1), 0.012)
		k.quader(Vector3(0, -h.y - 0.13, 0.09), Vector3(g.x + 0.34, 0.06, 0.18), stein.darkened(0.12), 0.012)
		k.quader(Vector3(0, -h.y - 0.07, 0.105), Vector3(g.x + 0.38, 0.035, 0.21), stein, 0.012)
		for s: float in [-1.0, 1.0]:
			k.quader(Vector3(s * (h.x + 0.04), -h.y - 0.25, 0.05), Vector3(0.09, 0.13, 0.1), stein.darkened(0.2), 0.02)
			k.quader(Vector3(s * (h.x + 0.07), -h.y - 0.03, 0.02), Vector3(0.12, g.y + 0.08, 0.04), k.schwanke(stein.darkened(0.08), 0.08), 0.008)
			k.schliere(Vector2(s * (h.x + 0.1), -h.y - 0.25), 0.04, rnd(k, 0.25, 0.8), 0.004, Color("#362c38"))
		# Leibung und Scheibe
		k.quader(Vector3(0, -h.y, 0.02), Vector3(g.x, g.y, 0.04), Color("#14111a"))
		var licht := art == "licht"
		k.stoff = "hell" if licht else "matt"
		if art != "kaputt":
			k.feld(Vector2.ZERO, g - Vector2.ONE * 0.08, 0.043, ton if licht else Color("#20283a"))
		k.stoff = "matt"
		if licht:
			for s: float in [-1.0, 1.0]:
				# Vorhang in Falten
				for i in 4:
					var x := s * (h.x - 0.05 - i * g.x * 0.055)
					var weit := g.x * 0.055
					k.vieleck(PackedVector2Array([Vector2(x, -h.y + 0.05), Vector2(x, h.y - 0.05), Vector2(x - s * weit, h.y - 0.05), Vector2(x - s * weit * (0.55 if i == 3 else 1.0), -h.y + 0.05)]), 0.047 + 0.002 * (i % 2), ton.lerp(Color("#8a3a4c"), 0.72).darkened(0.16 * (i % 2)))
			if k.zufall.randf() < 0.4:
				k.quader(Vector3(rnd(k, -0.2, 0.2) * g.x, -h.y + 0.05, 0.046), Vector3(0.12, 0.22, 0.004), Color("#4a3a34"))
				k.klecks(Vector2(0, -h.y + 0.34), Vector2(0.14, 0.12), 0.051, Color("#3f5a34"), 9)
		elif art == "kaputt":
			for i in 7:
				var a := Vector2.from_angle(TAU * i / 7.0 + 0.3)
				var b := Vector2.from_angle(TAU * i / 7.0 + 1.0)
				k.vieleck(PackedVector2Array([a * h * 0.95, b * h * 0.95, (a + b) * 0.5 * h * rnd(k, 0.25, 0.75)]), 0.046, k.schwanke(Color("#7f97ad"), 0.2))
		else:
			k.vieleck(PackedVector2Array([Vector2(-h.x * 0.7, -h.y * 0.8), Vector2(-h.x * 0.3, -h.y * 0.8), Vector2(h.x * 0.6, h.y * 0.8), Vector2(h.x * 0.25, h.y * 0.8)]), 0.045, Color("#2f3a52"))
		# Blendrahmen, zwei Flügel mit Sprossen, Griff
		for s: float in [-1.0, 1.0]:
			k.quader(Vector3(s * (h.x - 0.025), -h.y, 0.055), Vector3(0.05, g.y, 0.06), rahmen, 0.008)
			k.quader(Vector3(0, s * (h.y - 0.025) - 0.025, 0.055), Vector3(g.x, 0.05, 0.06), rahmen, 0.008)
			k.quader(Vector3(s * h.x * 0.5, h.y * 0.32, 0.06), Vector3(h.x - 0.07, 0.03, 0.03), rahmen.lightened(0.08))
			k.quader(Vector3(s * 0.027, -h.y + 0.05, 0.062), Vector3(0.045, g.y - 0.1, 0.05), rahmen.lightened(0.06), 0.006)
		k.quader(Vector3(0.027, -0.05, 0.09), Vector3(0.016, 0.1, 0.02), STAHL, 0.004)
		if art == "bretter":
			for i in 3:
				an(k, dreh_z(rnd(k, -9, 9), Vector3(0, -h.y * 0.62 + i * h.y * 0.6, 0.1 + i * 0.012)), func() -> void:
					brett(k, g.x + 0.3, 0.17, Color("#7a5a40"))))


## Brett in der Wandebene, längs in x, mit Maserung und zwei Nägeln je Ende
static func brett(k: Kulisse, lang: float, breit: float, ton: Color, dick := 0.025) -> void:
	var t := k.schwanke(ton, 0.16)
	k.quader(Vector3(0, -breit / 2.0, 0), Vector3(lang, breit, dick), t, 0.005)
	for i in 3:
		k.feld(Vector2(rnd(k, -0.2, 0.2) * lang, (i - 1) * breit * 0.28), Vector2(lang * rnd(k, 0.3, 0.7), 0.005), dick / 2.0 + 0.001, t.darkened(0.28), rnd(k, -0.6, 0.6))
	if k.zufall.randf() < 0.6:
		k.klecks(Vector2(rnd(k, -0.35, 0.35) * lang, rnd(k, -0.2, 0.2) * breit), Vector2(0.022, 0.014), dick / 2.0 + 0.0015, t.darkened(0.45), 7)
	for s: float in [-1.0, 1.0]:
		for y: float in [-0.25, 0.25]:
			schraube(k, Vector2(s * (lang / 2.0 - 0.06), y * breit), dick / 2.0, 0.005, ROST)


## Kleiner Aufkleber ohne Schrift: rund, eckig, Streifen, Stern oder Gesicht
static func aufkleber(k: Kulisse, ort: Vector2, gross := 0.1, z := 0.004, dreh := INF) -> void:
	var ton: Color = eine(k, BUNT)
	var bild: Color = eine(k, BUNT)
	if bild == ton:
		bild = Color("#efe6d2")
	an(k, dreh_z(rnd(k, -25, 25) if dreh == INF else dreh, Vector3(ort.x, ort.y, z)), func() -> void:
		var s := gross / 2.0
		match k.zufall.randi() % 5:
			0:
				k.vieleck(_umriss(k, Vector2.ONE * s, 10, 0.02), 0.0, Color("#efe6d2"))
				k.vieleck(_umriss(k, Vector2.ONE * s * 0.86, 10, 0.02), 0.0008, ton)
				var stern := PackedVector2Array()
				for i in 10:
					stern.append(Vector2.from_angle(TAU * i / 10.0 + PI / 2.0) * s * (0.66 if i % 2 == 0 else 0.28))
				k.vieleck(stern, 0.0016, bild)
			1:
				k.feld(Vector2.ZERO, Vector2(gross * 1.5, gross * 0.8), 0.0, Color("#efe6d2"))
				k.feld(Vector2(0, gross * 0.1), Vector2(gross * 1.4, gross * 0.46), 0.0008, ton)
				k.feld(Vector2(0, -gross * 0.26), Vector2(gross * 1.1, gross * 0.08), 0.0008, bild.darkened(0.3))
			2:
				for i in 3:
					k.feld(Vector2(0, (i - 1) * gross * 0.28), Vector2(gross * 1.3, gross * 0.28), 0.0, [ton, Color("#efe6d2"), bild][i])
			3:
				k.vieleck(_umriss(k, Vector2.ONE * s, 9, 0.03), 0.0, ton)
				for x: float in [-0.36, 0.36]:
					k.feld(Vector2(x * s, s * 0.25), Vector2(s * 0.18, s * 0.36), 0.0008, Color("#1a1620"))
				k.vieleck(PackedVector2Array([Vector2(-s * 0.55, -s * 0.12), Vector2(s * 0.55, -s * 0.12), Vector2(s * 0.3, -s * 0.52), Vector2(-s * 0.3, -s * 0.52)]), 0.0008, Color("#1a1620"))
			4:
				k.vieleck(PackedVector2Array([Vector2(-s, -s * 0.8), Vector2(s, -s * 0.8), Vector2(0, s)]), 0.0, ton)
				k.vieleck(PackedVector2Array([Vector2(-s * 0.55, -s * 0.55), Vector2(s * 0.55, -s * 0.55), Vector2(0, s * 0.45)]), 0.0008, bild)
		# Eine Ecke ist abgekratzt
		if k.zufall.randf() < 0.5:
			k.klecks(Vector2(s * 0.7, -s * 0.5), Vector2(s * 0.35, s * 0.25), 0.0024, Color("#a8a294"), 6))


## Was von Plakaten übrig bleibt: Leimrand, Fetzen in Lagen, eine Ecke steht ab
static func plakatrest(k: Kulisse, ort: Vector2, g: Vector2, z := 0.004) -> void:
	an(k, dreh_z(rnd(k, -5, 5), Vector3(ort.x, ort.y, z)), func() -> void:
		var h := g / 2.0
		k.vieleck(PackedVector2Array([Vector2(-h.x, -h.y * 0.9), Vector2(h.x * 0.9, -h.y), Vector2(h.x, h.y * 0.95), Vector2(-h.x * 0.95, h.y)]), 0.0, Color("#77706a"))
		for i in k.zufall.randi_range(3, 5):
			var m := Vector2(rnd(k, -0.5, 0.5) * h.x, rnd(k, -0.5, 0.6) * h.y)
			var s := Vector2(h.x, h.y) * rnd(k, 0.3, 0.55)
			k.klecks(m, s * 1.08, 0.002 + i * 0.002, PAPIER.darkened(0.1), 9)
			k.klecks(m, s, 0.003 + i * 0.002, k.schwanke(eine(k, BUNT), 0.15).darkened(0.12), 9)
			for j in 2:
				k.feld(m + Vector2(0, -s.y * 0.2 - j * 0.05), Vector2(s.x * rnd(k, 0.5, 1.1), 0.022), 0.004 + i * 0.002, Color("#2a2430"))
		for e: Vector2 in [Vector2(-1, 1), Vector2(1, 1)]:
			var o := e * h * Vector2(0.95, 0.92)
			blatt(k, Vector3(o.x, o.y, 0.014), Vector3(o.x - e.x * g.x * 0.28, o.y, 0.014), Vector3(o.x - e.x * g.x * 0.1, o.y - g.y * 0.2, 0.05), Vector3.BACK, PAPIER, true))


## Gesprühter Schnörkel aus der Dose mit Nebel und Tropfen
static func kritzel(k: Kulisse, ort: Vector2, gross: float, ton: Color, z := 0.004) -> void:
	var p := ort + Vector2(-gross * 0.5, rnd(k, -0.1, 0.1) * gross)
	var w := rnd(k, 0.8, 1.4)
	for i in 16:
		var q := p + Vector2(gross / 15.0, sin(i * w + gross * 9.0) * gross * 0.17)
		var quer := (q - p).normalized().orthogonal() * gross * 0.024
		k.vieleck(PackedVector2Array([p - quer, q - quer, q + quer, p + quer]), z + i * 0.0002, ton)
		if i % 5 == 2:
			k.schliere(q, gross * 0.012, gross * rnd(k, 0.12, 0.45), z + 0.003, ton.darkened(0.08))
		p = q
	for i in 8:
		k.klecks(ort + Vector2(rnd(k, -0.6, 0.6), rnd(k, -0.3, 0.3)) * gross, Vector2.ONE * gross * 0.012, z, ton, 5)


## Riss in Wand oder Boden, verzweigt. Die Fläche ist die Ebene z = 0, für den Boden in liegend() aufrufen.
static func riss(k: Kulisse, ort: Vector2, richtung: float, lang: float, breit := 0.02, z := 0.004, ton := Color("#17141b"), tiefe := 1) -> void:
	var p := ort
	var w := richtung
	var weit := 0.0
	var schritt := maxf(lang / 9.0, 0.07)
	while weit < lang:
		var q := p + Vector2.from_angle(w) * schritt * rnd(k, 0.7, 1.3)
		var quer := (q - p).normalized().orthogonal() * breit * (1.0 - 0.8 * weit / lang)
		k.vieleck(PackedVector2Array([p - quer, q - quer * 0.85, q + quer * 0.85, p + quer]), z, ton)
		# Abgebrochene helle Kante
		if k.zufall.randf() < 0.35:
			k.vieleck(PackedVector2Array([p + quer, q + quer, (p + q) / 2.0 + quer * rnd(k, 2.5, 4.0)]), z - 0.0006, ton.lightened(0.24))
		if tiefe > 0 and k.zufall.randf() < 0.3:
			riss(k, q, w + (rnd(k, 0.5, 1.2) if k.zufall.randf() < 0.5 else -rnd(k, 0.5, 1.2)), lang * 0.35, breit * 0.6, z, ton, tiefe - 1)
		weit += p.distance_to(q)
		p = q
		w += rnd(k, -0.6, 0.6)


# --- Boden -----------------------------------------------------------------

## Bordstein aus Steinen mit Fase, Fugen, abgesackten und angeschlagenen Stücken. hoch: über dem Boden
static func bordstein(k: Kulisse, a: Vector3, b: Vector3, hoch := 0.1, tief := 0.18, ton := Color("#77737c"), stueck := 0.9) -> void:
	var n := maxi(1, roundi(a.distance_to(b) / stueck))
	var lang := a.distance_to(b) / n
	var dreh := rad_to_deg(-atan2(b.z - a.z, b.x - a.x))
	for i in n:
		var z := k.zufall.randf()
		var t := k.schwanke(ton, 0.13)
		an(k, dreh_y(dreh + (rnd(k, -1.6, 1.6) if z < 0.25 else 0.0), a.lerp(b, (i + 0.5) / n)), func() -> void:
			var h := hoch * (rnd(k, 0.75, 0.9) if z < 0.15 else 1.0)
			k.quader(Vector3.ZERO, Vector3(lang - 0.022, h, tief), t, 0.02)
			k.quader(Vector3(0, 0, 0), Vector3(lang, h * 0.7, tief * 0.86), t.darkened(0.5))
			# Angeschlagene Ecke und Gummiabrieb
			if z > 0.55:
				k.matte(Vector3(rnd(k, -0.35, 0.35) * lang, h + 0.0015, tief * 0.28), Vector2(rnd(k, 0.06, 0.2), 0.05), t.lightened(0.22), rnd(k, -8, 8))
			if z > 0.7:
				k.matte(Vector3(rnd(k, -0.2, 0.2) * lang, h + 0.0018, -tief * 0.15), Vector2(rnd(k, 0.15, 0.5), 0.03), TEER.lightened(0.1), rnd(k, -4, 4)))


## Pflaster aus einzelnen Steinen mit Fase, versetzt, einige fehlen oder stehen hoch. frei: Rechtecke, die leer bleiben
static func pflaster(k: Kulisse, f: Rect2, y: float, ton := Color("#5f5b64"), stein := Vector2(0.24, 0.16), hoch := 0.018, frei: Array[Rect2] = [], fehlt := 0.02) -> void:
	k.matte(Vector3(f.get_center().x, y, f.get_center().y), f.size, ton.darkened(0.6))
	var reihen := ceili(f.size.y / stein.y)
	for j in reihen:
		var x := f.position.x - (stein.x * 0.5 if j % 2 else 0.0)
		while x < f.end.x - 0.02:
			var a := maxf(x, f.position.x)
			var e := minf(x + stein.x, f.end.x)
			var m := Vector2((a + e) / 2.0, f.position.y + (j + 0.5) * stein.y)
			x += stein.x
			if e - a < 0.05 or m.y > f.end.y or k.zufall.randf() < fehlt or frei.any(func(r: Rect2) -> bool: return r.has_point(m)):
				continue
			_pflasterstein(k, Vector3(m.x, y, m.y), Vector2(e - a - 0.014, stein.y - 0.014), hoch * rnd(k, 0.7, 1.25), k.schwanke(ton, 0.2))


## Deckel mit Fase, ohne Unterseite: zehn Dreiecke
static func _pflasterstein(k: Kulisse, o: Vector3, g: Vector2, hoch: float, ton: Color) -> void:
	var h := g / 2.0
	var i := h - Vector2.ONE * minf(0.014, minf(h.x, h.y) * 0.4)
	var u := [Vector3(-h.x, 0, -h.y), Vector3(h.x, 0, -h.y), Vector3(h.x, 0, h.y), Vector3(-h.x, 0, h.y)]
	var v := [Vector3(-i.x, hoch, -i.y), Vector3(i.x, hoch, -i.y), Vector3(i.x, hoch, i.y), Vector3(-i.x, hoch, i.y)]
	v[k.zufall.randi() % 4].y *= 0.7
	k.dreieck(o + v[0], o + v[1], o + v[2], ton)
	k.dreieck(o + v[0], o + v[2], o + v[3], ton)
	for s in 4:
		var t := (s + 1) % 4
		var c := ton.darkened(0.3) if s in [2, 3] else ton.lightened(0.08)
		k.dreieck(o + u[s], o + u[t], o + v[t], c)
		k.dreieck(o + u[s], o + v[t], o + v[s], c)


## Straßenablauf mit Rahmen, Stegen, Schmutzkorb und verstopftem Laub
static func gully(k: Kulisse, ort: Vector3, dreh := 0.0, g := Vector2(0.72, 0.5)) -> void:
	an(k, dreh_y(dreh, ort), func() -> void:
		k.matte(Vector3(0, 0.0004, 0), g + Vector2.ONE * 0.24, TEER, 1.0)
		k.matte(Vector3(0, 0.0012, 0), g, Color("#08070b"))
		for s: float in [-1.0, 1.0]:
			k.quader(Vector3(0, 0, s * g.y / 2.0), Vector3(g.x + 0.1, 0.018, 0.06), Color("#5a5862"), 0.006)
			k.quader(Vector3(s * g.x / 2.0, 0, 0), Vector3(0.06, 0.018, g.y), Color("#5a5862"), 0.006)
		var n := roundi(g.x / 0.075)
		for i in n:
			k.quader(Vector3(-g.x / 2.0 + g.x * (i + 0.5) / n, 0, 0), Vector3(0.03, 0.016, g.y - 0.04), k.schwanke(Color("#6a6874"), 0.12), 0.005)
		k.quader(Vector3.ZERO, Vector3(g.x - 0.03, 0.013, 0.035), Color("#55535e"))
		for i in 6:
			laubblatt(k, Vector3(rnd(k, -0.5, 0.5) * g.x, 0.019, rnd(k, 0.1, 0.5) * g.y), rnd(k, 0.05, 0.09)))


## Runder Deckel mit Rahmen, Rautenmuster und Hebelöchern
static func kanaldeckel(k: Kulisse, ort: Vector3, r := 0.42, ton := Color("#4f4d57")) -> void:
	an(k, dreh_y(rnd(k, 0, 90), ort), func() -> void:
		k.drehteil(Vector3.ZERO, [[0.0, r * 1.22], [0.003, r * 1.2]], TEER, 14)
		k.drehteil(Vector3.ZERO, [[0.0, r * 1.1], [0.01, r * 1.08], [0.011, r]], ton.lightened(0.12), 16)
		k.drehteil(Vector3(0, 0.0112, 0), [[0.0, r * 0.97], [0.001, r * 0.96]], ton.darkened(0.25), 16)
		var n := 7
		for i in n:
			for j in n:
				var p := Vector2(i - (n - 1) / 2.0, j - (n - 1) / 2.0) * r * 0.26
				if p.length() < r * 0.86:
					k.quader(Vector3(p.x, 0.012, p.y), Vector3(r * 0.17, 0.006, r * 0.09), k.schwanke(ton.lightened(0.06), 0.12), 0.002, 45.0 if (i + j) % 2 else -45.0)
		for s: float in [-1.0, 1.0]:
			k.matte(Vector3(s * r * 0.7, 0.019, 0), Vector2(0.06, 0.035), Color("#08070b")))


## Geflickter Asphalt: eckiger Umriss, Teernaht mit Wulst, gröberes Korn
static func flicken(k: Kulisse, ort: Vector3, g: Vector2, dreh := 0.0, ton := Color("#2b2932")) -> void:
	an(k, liegend(ort, dreh), func() -> void:
		var h := g / 2.0
		var r := PackedVector2Array()
		for e: Vector2 in [Vector2(-1, -1), Vector2(0, -1), Vector2(1, -1), Vector2(1, 0.1), Vector2(1, 1), Vector2(0.2, 1), Vector2(-1, 1), Vector2(-1, -0.1)]:
			r.append(e * h + Vector2(rnd(k, -0.05, 0.05), rnd(k, -0.05, 0.05)))
		var aussen := PackedVector2Array()
		var rand := PackedVector2Array()
		for p in r:
			aussen.append(p * (1.0 + 0.09 / maxf(h.length(), 0.3)) + p.normalized() * rnd(k, 0.0, 0.05))
			rand.append(p * (1.0 - 0.03 / maxf(h.length(), 0.3)))
		_band(k, r, aussen, 0.004, TEER, 0.0004)
		_band(k, rand, r, 0.0024, TEER.lightened(0.06), 0.004)
		k.vieleck(rand, 0.0022, ton)
		for i in int(g.x * g.y * 16.0):
			k.klecks(Vector2(rnd(k, -0.9, 0.9) * h.x, rnd(k, -0.9, 0.9) * h.y), Vector2.ONE * rnd(k, 0.012, 0.035), 0.0032, k.schwanke(ton.lightened(0.08), 0.35), 5))


## Eingetrockneter Schlammrand um eine Pfütze: Schollen, Kiesel, ein paar Blätter und Kippen
static func pfuetzenrand(k: Kulisse, ort: Vector3, g: Vector2, dreh := 0.0, ton := Color("#55504e")) -> void:
	an(k, dreh_y(-dreh, ort), func() -> void:
		var n := roundi((g.x + g.y) * 13.0)
		for i in n:
			var w := TAU * i / n + rnd(k, -0.05, 0.05)
			var p := Vector2(cos(w) * g.x, sin(w) * g.y) * rnd(k, 1.04, 1.34)
			var o := Vector3(p.x, 0.0, p.y)
			if i % 5 == 3:
				kiesel(k, o, rnd(k, 0.012, 0.035))
			elif i % 5 == 4:
				ding(k, "laub" if k.zufall.randf() < 0.5 else "kippe", o + Vector3.UP * 0.01)
			else:
				an(k, liegend(o + Vector3.UP * 0.0105, rnd(k, 0, 360)), func() -> void:
					k.klecks(Vector2.ZERO, Vector2(rnd(k, 0.06, 0.17), rnd(k, 0.03, 0.08)), 0.0, k.schwanke(ton, 0.22), 7)))


static func kiesel(k: Kulisse, ort: Vector3, r: float, ton := Color("#6f6a70")) -> void:
	k.drehteil(ort, [[0.0, r], [r * 0.5, r * rnd(k, 0.75, 0.95)], [r * 0.85, r * 0.35]], k.schwanke(ton, 0.25), 5, Basis(Vector3.UP, k.zufall.randf() * TAU))


## Grasbüschel oder Unkraut aus geknickten Halmen
static func grasbueschel(k: Kulisse, ort: Vector3, hoch: float, ton := Color("#4f7a3e"), halme := 9) -> void:
	for i in halme:
		var w := k.zufall.randf() * TAU
		var v := Vector3(cos(w), 0, sin(w))
		var q := Vector3(-v.z, 0, v.x) * hoch * 0.045
		var o := ort + v * rnd(k, 0.0, 0.18) * hoch
		var h := hoch * rnd(k, 0.6, 1.1)
		var m := o + Vector3.UP * h * 0.6 + v * h * rnd(k, 0.05, 0.2)
		var s := m + Vector3.UP * h * rnd(k, 0.1, 0.4) + v * h * rnd(k, 0.15, 0.45)
		var t := k.schwanke(ton, 0.25)
		for seite: float in [-1.0, 1.0]:
			k.dreieck(o - q * seite, m - q * seite * 0.8, o + q * seite, t)
			k.dreieck(m - q * seite * 0.8, m + q * seite * 0.8, o + q * seite, t)
			k.dreieck(m - q * seite * 0.8, s, m + q * seite * 0.8, t.lightened(0.12))


## Blatt mit Knick in der Mitte
static func laubblatt(k: Kulisse, ort: Vector3, gross: float, ton := Color(0, 0, 0, 0)) -> void:
	var t: Color = ton if ton.a > 0.0 else k.schwanke(eine(k, [Color("#8a5a2a"), Color("#6a4a24"), Color("#a0742e"), Color("#5a5a30"), Color("#8a4224")]), 0.15)
	an(k, dreh_y(rnd(k, 0, 360), ort), func() -> void:
		var a := Vector3(-gross * 0.55, 0, 0)
		var e := Vector3(gross * 0.6, gross * 0.12, 0)
		for s: float in [-1.0, 1.0]:
			var m := Vector3(0, gross * rnd(k, 0.08, 0.28), s * gross * 0.32)
			blatt(k, a, m, e, Vector3.UP, t if s > 0.0 else t.lightened(0.12), true))


## Weggeworfene Zigarette mit Filter und Asche
static func kippe(k: Kulisse, ort: Vector3) -> void:
	var w := k.zufall.randf() * TAU
	var v := Vector3(cos(w), 0, sin(w))
	var o := ort + Vector3.UP * 0.005
	k.rohr(o, o + v * 0.022, 0.0052, Color("#c8863a"), 5)
	k.rohr(o + v * 0.022, o + v * rnd(k, 0.035, 0.06), 0.0048, Color("#e0d8c8"), 5)
	k.matte(o + v * 0.066 + Vector3.DOWN * 0.0035, Vector2(0.016, 0.01), Color("#4a464c"), rad_to_deg(-w))


## Kronkorken mit Zacken
static func kronkorken(k: Kulisse, ort: Vector3) -> void:
	var t: Color = eine(k, [Color("#c8a040"), Color("#a83a30"), Color("#3a7a5a"), Color("#9aa0a8"), Color("#4a6a9a")])
	k.drehteil(ort, [[0.0, 0.0165], [0.004, 0.0145], [0.0065, 0.012]], t, 9)


static func scherben(k: Kulisse, ort: Vector3, r := 0.22, zahl := 12, ton := Color(0, 0, 0, 0)) -> void:
	var t: Color = ton if ton.a > 0.0 else eine(k, GLASTOENE)
	var war := k.belag
	k.belag = Kulisse.GLAS
	for i in zahl:
		var w := k.zufall.randf() * TAU
		var o := ort + Vector3(cos(w), 0, sin(w)) * r * k.zufall.randf()
		var s := rnd(k, 0.012, 0.045)
		var d := k.zufall.randf() * TAU
		blatt(k, o + Vector3(cos(d), 0.05, sin(d)) * s, o + Vector3(cos(d + 2.0), 0.02, sin(d + 2.0)) * s, o + Vector3(cos(d + 4.2), rnd(k, 0.1, 0.6), sin(d + 4.2)) * s, Vector3.UP, k.schwanke(t.lightened(0.15), 0.25), true)
	k.belag = war


## Zerknülltes Papier, Kassenbon oder platt getretene Tüte
static func papierknaeuel(k: Kulisse, ort: Vector3, r := 0.035, ton := PAPIER) -> void:
	var ringe := []
	for p: Array in [[0.0, 0.5], [0.5, 1.0], [1.1, 0.95], [1.6, 0.4]]:
		var ring := []
		for i in 6:
			var w := TAU * i / 6.0
			ring.append(Vector3(cos(w), 0, sin(w)) * r * p[1] * rnd(k, 0.65, 1.2) + Vector3.UP * r * (p[0] + rnd(k, -0.12, 0.12)))
		ringe.append(ring)
	k._ringe(ort, Basis.IDENTITY, ringe, k.schwanke(ton, 0.12))


static func zettel(k: Kulisse, ort: Vector3, g := Vector2(0.15, 0.21), ton := PAPIER) -> void:
	an(k, dreh_y(rnd(k, 0, 360), ort), func() -> void:
		var h := g / 2.0
		var t := k.schwanke(ton, 0.1)
		var falz := rnd(k, 0.006, 0.03)
		for s: float in [-1.0, 1.0]:
			blatt(k, Vector3(0, falz, -h.y), Vector3(0, falz, h.y), Vector3(s * h.x, 0.002, h.y), Vector3.UP, t if s > 0.0 else t.darkened(0.12))
			blatt(k, Vector3(0, falz, -h.y), Vector3(s * h.x, 0.002, h.y), Vector3(s * h.x, 0.002 + rnd(k, 0.0, 0.03), -h.y), Vector3.UP, t if s > 0.0 else t.darkened(0.12)))


## Offener Pizzakarton mit Rand, Fettfleck und Rest
static func pizzakarton(k: Kulisse, ort: Vector3, dreh := 0.0) -> void:
	an(k, dreh_y(dreh, ort), func() -> void:
		var p := Color("#b8925c")
		k.quader(Vector3.ZERO, Vector3(0.36, 0.006, 0.36), p)
		for s: float in [-1.0, 1.0]:
			k.quader(Vector3(s * 0.178, 0, 0), Vector3(0.006, 0.04, 0.36), p.darkened(0.1))
			k.quader(Vector3(0, 0, s * 0.178), Vector3(0.36, 0.04, 0.006), p.darkened(0.15))
		an(k, liegend(Vector3(0, 0.007, 0)), func() -> void:
			k.klecks(Vector2(0.02, 0.0), Vector2(0.13, 0.11), 0.0, p.darkened(0.3), 11)
			k.klecks(Vector2(-0.06, 0.05), Vector2(0.05, 0.03), 0.001, Color("#a83a24"), 8))
		an(k, Transform3D(Basis(Vector3.RIGHT, -1.95), Vector3(0, 0.04, -0.18)), func() -> void:
			k.quader(Vector3(0, 0, -0.18), Vector3(0.36, 0.006, 0.36), p.lightened(0.08))
			k.quader(Vector3(0, -0.003, -0.18), Vector3(0.24, 0.003, 0.1), Color("#b83a2c")))
		blatt(k, Vector3(0.05, 0.02, 0.1), Vector3(0.14, 0.02, 0.03), Vector3(-0.02, 0.012, -0.06), Vector3.UP, Color("#d89a3a"))
		k.rohr(Vector3(0.05, 0.022, 0.1), Vector3(0.14, 0.022, 0.03), 0.013, Color("#b8743a"), 6))


## Müllsack mit Falten, Wulst und zugebundenem Zipfel. r ist die halbe Breite.
static func muellsack(k: Kulisse, ort: Vector3, r := 0.32, ton := Color("#2b2934")) -> void:
	var war := k.belag
	k.belag = Kulisse.GUMMI
	var n := 14
	var ringe := []
	var dreh := k.zufall.randf() * TAU
	for p: Array in [[0.0, 0.62], [0.18, 0.95], [0.52, 1.04], [0.86, 0.9], [1.1, 0.6], [1.26, 0.24], [1.34, 0.12], [1.42, 0.22], [1.52, 0.3]]:
		var ring := []
		for i in n:
			var falte: float = 1.0 + (0.09 if i % 2 else -0.07) * (0.4 + p[0])
			ring.append(Vector3(cos(TAU * i / n + dreh), 0, sin(TAU * i / n + dreh)) * r * p[1] * falte * rnd(k, 0.94, 1.06) + Vector3.UP * r * (p[0] + (rnd(k, -0.05, 0.05) if p[0] > 0.0 else 0.0)))
		ringe.append(ring)
	k._ringe(ort, Basis(Vector3.BACK, rnd(k, -0.12, 0.12)), ringe, k.schwanke(ton, 0.15))
	k.belag = war
	k.drehteil(ort + Vector3.UP * r * 1.32, [[0.0, r * 0.15], [r * 0.06, r * 0.15]], eine(k, [Color("#c8a040"), Color("#c23a2c"), Color("#d8d0bc")]), 7)


## Karton mit offenen Laschen, Klebeband und Aufdruck
static func karton(k: Kulisse, ort: Vector3, g: Vector3, dreh := 0.0, offen := true, ton := Color("#a07848")) -> void:
	an(k, dreh_y(dreh, ort), func() -> void:
		var t := k.schwanke(ton, 0.12)
		if offen:
			k.quader(Vector3.ZERO, Vector3(g.x, 0.012, g.z), t.darkened(0.4))
			for s: float in [-1.0, 1.0]:
				k.quader(Vector3(s * (g.x / 2.0 - 0.006), 0, 0), Vector3(0.012, g.y, g.z), t)
				k.quader(Vector3(0, 0, s * (g.z / 2.0 - 0.006)), Vector3(g.x, g.y, 0.012), t.darkened(0.07))
				an(k, Transform3D(Basis(Vector3.BACK, s * -rnd(k, 0.5, 1.2)), Vector3(s * g.x / 2.0, g.y, 0)), func() -> void:
					k.quader(Vector3(s * g.x * 0.2, -0.004, 0), Vector3(g.x * 0.4, 0.008, g.z), t.lightened(0.1)))
				an(k, Transform3D(Basis(Vector3.RIGHT, s * rnd(k, 0.4, 1.3)), Vector3(0, g.y, s * g.z / 2.0)), func() -> void:
					k.quader(Vector3(0, -0.004, s * g.z * 0.2), Vector3(g.x, 0.008, g.z * 0.4), t.lightened(0.05)))
		else:
			k.quader(Vector3.ZERO, g, t, 0.008)
			k.quader(Vector3(0, g.y, 0), Vector3(0.05, 0.002, g.z), Color("#c8b48a"))
			k.quader(Vector3(0, g.y * 0.75, g.z / 2.0), Vector3(0.05, g.y * 0.25, 0.002), Color("#c8b48a"))
		k.feld(Vector2(-g.x * 0.2, g.y * 0.45), Vector2(g.x * 0.34, g.y * 0.2), g.z / 2.0 + 0.002, t.darkened(0.45))
		for i in 3:
			k.feld(Vector2(g.x * 0.25, g.y * (0.3 + i * 0.12)), Vector2(g.x * 0.2, g.y * 0.04), g.z / 2.0 + 0.002, t.darkened(0.45)))


## Pfandflaschen in einer Reihe oder im Haufen, manche liegen
static func flaschen(k: Kulisse, ort: Vector3, zahl := 5, r := 0.3) -> void:
	for i in zahl:
		var o := ort + Vector3(rnd(k, -r, r), 0, rnd(k, -r, r) * 0.6)
		var t: Color = eine(k, GLASTOENE)
		if k.zufall.randf() < 0.3:
			an(k, Transform3D(Basis(Vector3.UP, k.zufall.randf() * TAU) * Basis(Vector3.RIGHT, PI / 2.0), o + Vector3.UP * 0.033), func() -> void: flasche(k, Vector3.ZERO, t))
		else:
			flasche(k, o, t)


## Bierflasche mit Bauch, Schulter, Hals, Lippe und Etikett mit Streifen
static func flasche(k: Kulisse, ort: Vector3, ton: Color, hoch := 0.25, r := 0.033) -> void:
	var war := k.belag
	k.belag = Kulisse.GLAS
	k.drehteil(ort, [[0.0, r * 0.9], [hoch * 0.03, r], [hoch * 0.52, r], [hoch * 0.6, r * 0.86], [hoch * 0.72, r * 0.42], [hoch * 0.92, r * 0.36], [hoch * 0.93, r * 0.46], [hoch, r * 0.44]], ton, 9)
	k.belag = Kulisse.PUTZ
	k.drehteil(ort + Vector3.UP * hoch * 0.13, [[0.0, r * 1.05], [hoch * 0.29, r * 1.05]], PAPIER, 9)
	k.drehteil(ort + Vector3.UP * hoch * 0.22, [[0.0, r * 1.08], [hoch * 0.09, r * 1.08]], eine(k, BUNT), 9)
	k.belag = war


## Streut Kleinkram. was: Namen aus kippe, korken, scherben, papier, zettel, laub, kiesel, gras, dose, becher, flasche, konfetti. frei: bleibt leer
static func streu(k: Kulisse, f: Rect2, zahl: int, was: Array, y := 0.004, frei: Array[Rect2] = []) -> void:
	for i in zahl:
		var p := Vector2(rnd(k, f.position.x, f.end.x), rnd(k, f.position.y, f.end.y))
		if not frei.any(func(r: Rect2) -> bool: return r.has_point(p)):
			ding(k, eine(k, was), Vector3(p.x, y, p.y))


static func ding(k: Kulisse, was: String, o: Vector3) -> void:
	match was:
		"kippe": kippe(k, o)
		"korken": kronkorken(k, o)
		"scherben": scherben(k, o, 0.14, 7)
		"papier": papierknaeuel(k, o, rnd(k, 0.022, 0.045), eine(k, [PAPIER, Color("#d8d4c8"), Color("#c8783a"), Color("#8ab0c0")]))
		"zettel": zettel(k, o, Vector2(0.07, 0.15) if k.zufall.randf() < 0.5 else Vector2(0.15, 0.21), eine(k, [PAPIER, Color("#c8b45a"), Color("#b86a8a"), Color("#6a9aa0")]))
		"laub": laubblatt(k, o + Vector3.UP * 0.003, rnd(k, 0.05, 0.11))
		"kiesel": kiesel(k, o, rnd(k, 0.01, 0.03))
		"gras": grasbueschel(k, o, rnd(k, 0.08, 0.2), Color("#5a7238"), 6)
		"dose": k.dose(o, eine(k, [Color("#33507a"), Color("#8a8f98"), Color("#3f7d4a"), Color("#a83a34")]), true, k.zufall.randf() * TAU)
		"becher": k.becher(o, Color("#b8262a"), k.zufall.randf() < 0.8, k.zufall.randf() * TAU)
		"flasche":
			var t: Color = eine(k, GLASTOENE)
			an(k, Transform3D(Basis(Vector3.UP, k.zufall.randf() * TAU) * Basis(Vector3.RIGHT, PI / 2.0), o + Vector3.UP * 0.033), func() -> void: flasche(k, Vector3.ZERO, t))
		"konfetti":
			for j in 9:
				k.matte(o + Vector3(rnd(k, -0.25, 0.25), 0.002 + j * 0.0004, rnd(k, -0.25, 0.25)), Vector2(0.026, 0.018), eine(k, BUNT), rnd(k, 0, 180))


# --- Regale ----------------------------------------------------------------

## Füllt ein Regalbrett von links nach rechts. ort ist die linke hintere Ecke oben auf dem Brett, tief zeigt nach +z.
## was: Namen aus flaschen, dosen, glaeser, kartons, buecher, kram
static func regalfuellung(k: Kulisse, ort: Vector3, breit: float, tief: float, hoch: float, was := ["flaschen", "dosen", "kartons", "kram"]) -> void:
	var x := 0.02
	while x < breit - 0.06:
		var b := minf(rnd(k, 0.18, 0.42), breit - x - 0.02)
		var o := ort + Vector3(x, 0, 0)
		var reihen := maxi(1, int(tief / 0.09))
		match eine(k, was):
			"flaschen":
				for i in maxi(1, int(b / 0.075)):
					for j in mini(reihen, 2):
						var h := minf(rnd(k, 0.22, 0.31), hoch * 0.95)
						if k.zufall.randf() < 0.9:
							flasche(k, o + Vector3(0.035 + i * 0.075, 0, tief - 0.05 - j * 0.085), eine(k, GLASTOENE + [Color("#8aa0a8"), Color("#7a2a2a")] as Array), h, 0.031)
			"dosen":
				for i in maxi(1, int(b / 0.075)):
					for j in 2 if hoch > 0.27 else 1:
						k.dose(o + Vector3(0.035 + i * 0.075, j * 0.121, tief - 0.045), eine(k, BUNT))
			"glaeser":
				for i in maxi(1, int(b / 0.08)):
					for j in mini(reihen, 2):
						k.drehteil(o + Vector3(0.04 + i * 0.08, 0, tief - 0.05 - j * 0.085), [[0.0, 0.024], [0.01, 0.026], [0.1, 0.033]], Color("#a8b8c0"), 8)
			"kartons":
				var g := Vector3(b * 0.92, minf(rnd(k, 0.12, 0.3), hoch * 0.92), tief * 0.85)
				karton(k, o + Vector3(b / 2.0, 0, tief / 2.0), g, rnd(k, -4, 4), false)
			"buecher":
				var u := 0.0
				while u < b - 0.03:
					var d := rnd(k, 0.018, 0.045)
					k.quader(o + Vector3(u + d / 2.0, 0, tief - 0.1), Vector3(d - 0.002, minf(rnd(k, 0.16, 0.26), hoch * 0.95), 0.16), k.schwanke(eine(k, BUNT).darkened(0.2), 0.15), 0.002, 0.0)
					u += d
			"kram":
				for i in 4:
					var p := o + Vector3(rnd(k, 0.04, maxf(b - 0.04, 0.05)), 0, rnd(k, 0.06, maxf(tief - 0.05, 0.07)))
					match i:
						0: k.drehteil(p, [[0.0, 0.045], [0.09, 0.05], [0.1, 0.03]], eine(k, BUNT), 8)
						1: papierknaeuel(k, p, 0.035)
						2: k.quader(p, Vector3(0.1, 0.05, 0.07), eine(k, BUNT), 0.006, rnd(k, 0, 90))
						3: k.drehteil(p, [[0.0, 0.028], [0.05, 0.03], [0.055, 0.012], [0.09, 0.01]], Color("#c8c4b8"), 7)
		x += b + 0.015
