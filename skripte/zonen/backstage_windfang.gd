class_name BackstageWindfang
extends BackstageRaum
## Eingang zum VIP-Raum im Flur: Vordach mit Leuchtschrift, zwei Pfeiler um die Mauerecken, dahinter ein gepolsterter Windfang.
## Die Öffnung in der Wand ist breiter als der Raum dahinter, deshalb fassen die Pfeiler beide Kanten.

const MITTE := 6.5
## Innenseiten der Seitenwände, Tür und Vorderkante der Wand
const LINKS := 5.95
const RECHTS := 7.05
const HINTEN := -2.85
const VORN := -1.35
const HOCH := 2.36
const DACH := 2.42
const MESSING := Color("#c79a48")
const SAMT := Color("#7a2444")
const PFLAUME := Color("#3a1630")
const LICHT := Color("#ffe6a4")


## Rahmen mit Gehrung in Wandlage: profil als Liste aus [Abstand von außen nach innen, Höhe über der Wand]
static func leistenrahmen(k: Kulisse, von: Vector2, bis: Vector2, profil: Array, ton: Color) -> void:
	for i in profil.size() - 1:
		var p: Array = profil[i]
		var q: Array = profil[i + 1]
		var aussen := [Vector3(von.x + p[0], von.y + p[0], p[1]), Vector3(bis.x - p[0], von.y + p[0], p[1]), Vector3(bis.x - p[0], bis.y - p[0], p[1]), Vector3(von.x + p[0], bis.y - p[0], p[1])]
		var innen := [Vector3(von.x + q[0], von.y + q[0], q[1]), Vector3(bis.x - q[0], von.y + q[0], q[1]), Vector3(bis.x - q[0], bis.y - q[0], q[1]), Vector3(von.x + q[0], bis.y - q[0], q[1])]
		for s in 4:
			var f := ton.lightened(0.12) if s == 0 and q[1] < p[1] or s == 2 and q[1] > p[1] else ton.darkened(0.14 if s == 0 else 0.0)
			k.viereck(aussen[s], aussen[(s + 1) % 4], innen[(s + 1) % 4], innen[s], k.schwanke(f, 0.03))


## Gepolstertes Feld mit Knöpfen im Rautenmuster, in Wandlage
static func polster(k: Kulisse, von: Vector2, bis: Vector2, spalten: int, zeilen: int, ton: Color, tief := 0.06) -> void:
	var fein := 5
	var nx := spalten * fein
	var ny := zeilen * fein
	var g := bis - von
	var hoehe := func(i: int, j: int) -> float:
		var u := i / float(fein)
		var v := j / float(fein)
		# Rauten: zwei schräge Nähte, dazwischen wölbt sich der Stoff
		var a := absf(sin(PI * (u + v) / 2.0))
		var b := absf(sin(PI * (u - v) / 2.0))
		var rand_ := minf(minf(i, nx - i), minf(j, ny - j)) / float(fein)
		return tief * pow(a * b, 0.55) * minf(1.0, 0.25 + rand_ * 2.0) + 0.008
	k.belag = Kulisse.LEDER
	for i in nx:
		for j in ny:
			var e := []
			for d: Vector2i in [Vector2i(0, 0), Vector2i(1, 0), Vector2i(1, 1), Vector2i(0, 1)]:
				e.append(Vector3(von.x + g.x * (i + d.x) / nx, von.y + g.y * (j + d.y) / ny, hoehe.call(i + d.x, j + d.y)))
			var tal: float = (e[0].z + e[1].z + e[2].z + e[3].z) / 4.0 / tief
			var f := ton.darkened(0.34 * (1.0 - clampf(tal, 0.0, 1.0))).lightened(0.05 if e[2].z < e[1].z else 0.0)
			k.dreieck(e[0], e[2], e[1], f)
			k.dreieck(e[0], e[3], e[2], f)
	k.belag = -1
	for i in range(1, spalten):
		for j in range(1, zeilen):
			if (i + j) % 2 == 0:
				k.kugel(Vector3(von.x + g.x * i / spalten, von.y + g.y * j / zeilen, 0.012), 0.017, MESSING, 7)


static func baue_eingang(k: Kulisse) -> void:
	_pfeiler(k)
	_dach(k)
	_innen(k)


static func _pfeiler(k: Kulisse) -> void:
	for s: float in [-1.0, 1.0]:
		k.stelle(Vector3(MITTE + s * 0.71, 0, (VORN - 1.65) / 2.0))
		# Fuß, Schaft und Kapitell umfassen die Mauerecke, davor ein gerahmtes Polster
		k.quader(Vector3.ZERO, Vector3(0.36, 0.2, 0.46), DUNKEL.lightened(0.03), 0.02)
		k.quader(Vector3(0, 0.2, 0), Vector3(0.33, 0.035, 0.43), MESSING, 0.01)
		k.quader(Vector3(0, 0.235, 0), Vector3(0.3, HOCH - 0.36, 0.39), PFLAUME, 0.02)
		k.quader(Vector3(0, HOCH - 0.125, 0), Vector3(0.33, 0.035, 0.43), MESSING, 0.01)
		k.quader(Vector3(0, HOCH - 0.09, 0), Vector3(0.36, 0.1, 0.46), DUNKEL.lightened(0.03), 0.02)
		k.stelle(Vector3(MITTE + s * 0.71, 0, VORN + 0.045))
		leistenrahmen(k, Vector2(-0.11, 0.32), Vector2(0.11, HOCH - 0.2), [[0.0, 0.0], [0.0, 0.016], [0.012, 0.022], [0.03, 0.01], [0.034, 0.0]], MESSING)
		polster(k, Vector2(-0.076, 0.354), Vector2(0.076, HOCH - 0.234), 2, 20, SAMT, 0.03)
		# Wandleuchte: Teller, Arm, Schirm
		if s > 0.0:
			k.walze(Vector3(0, 1.9, 0.02), 0.03, 0.02, MESSING, 9)
	k.stelle(Vector3.ZERO)


## Das Vordach trägt den Schriftzug nach vorn und noch einmal zweizeilig nach beiden Seiten, für alle, die den Flur entlangkommen
static func _dach(k: Kulisse) -> void:
	var breit := 2.42
	var tief := 0.6
	var hoch := 0.46
	var m := Vector3(MITTE, DACH, VORN + tief / 2.0)
	k.stelle(m)
	k.quader(Vector3(0, 0.0, 0), Vector3(breit, hoch, tief), PFLAUME, 0.012)
	# Gesims oben und unten, um die Ecken auf Gehrung
	for y: float in [-0.012, hoch - 0.036]:
		for lage_: Array in [[0.05, 0.0], [0.03, 0.016], [0.04, 0.034]]:
			k.quader(Vector3(0, y + lage_[1], 0.02), Vector3(breit + lage_[0] * 2.0, 0.018, tief + 0.04), MESSING.darkened(0.12) if lage_[1] == 0.016 else MESSING, 0.006)
	var text: String = Texte.alle("schild.vip")[0]
	var war := k.lage
	# Vorn
	k.lage = war * Transform3D(Basis.IDENTITY, Vector3(0, 0, tief / 2.0))
	leistenrahmen(k, Vector2(-breit / 2.0 + 0.04, 0.06), Vector2(breit / 2.0 - 0.04, hoch - 0.055), [[0.0, 0.0], [0.0, 0.014], [0.012, 0.02], [0.026, 0.004]], MESSING)
	_leuchtwort(k, text, Vector2(0, hoch / 2.0), 0.185, 2.2)
	_birnen(k, breit, hoch)
	# Seiten
	var komma := text.find(", ")
	var zeilen := [text.substr(0, komma + 1), text.substr(komma + 2)] if komma > 0 else [text]
	for s: float in [-1.0, 1.0]:
		k.lage = war * Transform3D(Basis(Vector3.UP, s * PI / 2.0), Vector3(s * breit / 2.0, 0, 0))
		leistenrahmen(k, Vector2(-tief / 2.0 + 0.03, 0.06), Vector2(tief / 2.0 - 0.03, hoch - 0.055), [[0.0, 0.0], [0.0, 0.014], [0.012, 0.02], [0.026, 0.004]], MESSING)
		for i in zeilen.size():
			_leuchtwort(k, zeilen[i], Vector2(0, hoch / 2.0 + (0.078 if i == 0 else -0.078) * (zeilen.size() - 1)), 0.115, 0.5)
	k.lage = war
	# Unterseite: Kassette mit drei Strahlern, die nach unten leuchten
	k.kasten(Vector3(0, -0.004, 0), Vector3(breit - 0.12, 0.01, tief - 0.12), DUNKEL)
	for i in 3:
		var x := (i - 1) * 0.62
		k.drehteil(Vector3(x, -0.075, 0.02), [[0.0, 0.062], [0.012, 0.066], [0.05, 0.058], [0.075, 0.04]], MESSING, 12)
		k.walze(Vector3(x, -0.07, 0.02), 0.05, 0.004, DUNKEL, 12)
		_hell(k, func() -> void: k.walze(Vector3(x, -0.078, 0.02), 0.044, 0.006, LICHT, 12))
	# Zwei Stangen zur Decke und die Stromleitung
	for s: float in [-1.0, 1.0]:
		k.rohr(Vector3(s * 0.95, hoch, 0.16), Vector3(s * 0.95, 3.2 - DACH, 0.16), 0.012, STAHL, 6)
	k.rohr(Vector3(0.7, hoch, -0.22), Vector3(0.7, 3.2 - DACH, -0.22), 0.014, DUNKEL, 6)
	k.stelle(Vector3.ZERO)


## Dunkler Schatten hinter hellen Buchstaben, sonst verschwimmt es im Rosa
static func _leuchtwort(k: Kulisse, text: String, ort: Vector2, hoch: float, breit: float) -> void:
	var art := Flaechen.schrift("titel")
	var masse := Schriftzug.setze(text, art, 99.0, hoch)
	# Auf jeden Fall eine Zeile: Passt es nicht, wird es kleiner
	var weite := 0.0
	for s: Dictionary in masse.stellen:
		weite = maxf(weite, absf(s.x - masse.mitte.x) * 2.0 + hoch * 0.7)
	hoch *= minf(1.0, breit / maxf(weite, 0.01))
	schreibe(k, text, ort + Vector2(0.008, -0.008), hoch, Color("#1a0a16"), 0.0, "titel", 99.0, 0.006)
	_hell(k, func() -> void: schreibe(k, text, ort, hoch, LICHT, 0.0, "titel", 99.0, 0.014))


static func _birnen(k: Kulisse, breit: float, hoch: float) -> void:
	for y: float in [0.03, hoch - 0.026]:
		for i in 25:
			var x := -breit / 2.0 + 0.06 + i * (breit - 0.12) / 24.0
			k.walze(Vector3(x, y - 0.006, 0.045), 0.011, 0.012, MESSING.darkened(0.3), 6)
			_hell(k, func() -> void: k.kugel(Vector3(x, y, 0.056), 0.0125, LICHT if i % 2 else Color("#ff8ab8"), 6))


static func _innen(k: Kulisse) -> void:
	var tiefe := -1.65 - HINTEN
	# Seitenwände: Sockel, gerahmtes Polster, Messingschiene, darüber gestreifter Samt
	for s: float in [-1.0, 1.0]:
		k.stelle(Vector3(LINKS if s < 0.0 else RECHTS, 0, (HINTEN - 1.65) / 2.0), -s * 90.0)
		var a := -tiefe / 2.0
		var e := tiefe / 2.0
		k.feld(Vector2(0, 1.25), Vector2(tiefe, 2.5), 0.001, PFLAUME)
		k.quader(Vector3(0, 0, 0.02), Vector3(tiefe, 0.16, 0.04), DUNKEL, 0.008)
		k.quader(Vector3(0, 0.16, 0.017), Vector3(tiefe, 0.022, 0.034), MESSING, 0.006)
		leistenrahmen(k, Vector2(a + 0.03, 0.22), Vector2(e - 0.03, 1.72), [[0.0, 0.0], [0.0, 0.028], [0.014, 0.036], [0.034, 0.018], [0.04, 0.0]], MESSING)
		polster(k, Vector2(a + 0.07, 0.26), Vector2(e - 0.07, 1.68), 6, 8, SAMT, 0.05)
		k.quader(Vector3(0, 1.78, 0.02), Vector3(tiefe, 0.05, 0.04), MESSING, 0.01)
		for i in 9:
			var b := tiefe / 9.0
			k.aus(Kulisse.STOFF, func() -> void: k.feld(Vector2(a + (i + 0.5) * b, 2.16), Vector2(b, 0.64), 0.004, k.schwanke(SAMT.darkened(0.25 if i % 2 else 0.05), 0.05)))
		k.quader(Vector3(0, 2.44, 0.025), Vector3(tiefe, 0.06, 0.05), MESSING.darkened(0.15), 0.012)
	# Türseite: Rahmen zwischen den Wänden, darüber ein Sturz mit Socke
	k.stelle(Vector3(MITTE, 0, HINTEN))
	var halb := (RECHTS - LINKS) / 2.0
	for s: float in [-1.0, 1.0]:
		k.quader(Vector3(s * (halb - 0.03), 0, 0.012), Vector3(0.06, 2.2, 0.06), MESSING.darkened(0.2), 0.012)
	k.quader(Vector3(0, 2.2, 0.012), Vector3(halb * 2.0, 0.06, 0.07), MESSING, 0.012)
	k.feld(Vector2(0, 2.38), Vector2(halb * 2.0, 0.24), 0.002, PFLAUME)
	leistenrahmen(k, Vector2(-halb + 0.04, 2.29), Vector2(halb - 0.04, 2.43), [[0.0, 0.0], [0.0, 0.012], [0.01, 0.016], [0.02, 0.0]], MESSING)
	for i in 3:
		k.vieleck(Buehneneingang._stern(Vector2((i - 1) * 0.28, 2.36), 0.045), 0.01, MESSING)
	# Decke mit Einbaustrahler
	k.stelle(Vector3(MITTE, 2.5, (HINTEN - 1.65) / 2.0))
	k.kasten(Vector3(0, -0.004, 0), Vector3(halb * 2.0, 0.008, tiefe), PFLAUME.darkened(0.3))
	k.drehteil(Vector3(0, -0.03, 0), [[0.0, 0.1], [0.01, 0.105], [0.03, 0.09]], MESSING, 14)
	_hell(k, func() -> void: k.walze(Vector3(0, -0.034, 0), 0.075, 0.006, LICHT, 14))
	# Sturz der Maueröffnung von unten
	k.stelle(Vector3(MITTE, 0, (VORN - 1.65) / 2.0))
	k.quader(Vector3(0, HOCH, 0), Vector3(1.1, 0.05, 0.4), PFLAUME, 0.01)
	k.quader(Vector3(0, HOCH - 0.02, 0.17), Vector3(1.08, 0.03, 0.03), MESSING, 0.008)
	# Läufer mit Messingschienen bis unter das Vordach
	k.stelle(Vector3.ZERO)
	k.belag = Kulisse.STOFF
	k.kasten(Vector3(MITTE, 0.006, -1.8), Vector3(0.98, 0.012, 2.1), Color("#8a2444"))
	for s: float in [-1.0, 1.0]:
		k.kasten(Vector3(MITTE + s * 0.44, 0.0125, -1.8), Vector3(0.03, 0.002, 2.1), MESSING)
	for i in 16:
		k.kasten(Vector3(MITTE - 0.46 + i * 0.0613, 0.006, -0.735), Vector3(0.012, 0.006, 0.035), MESSING)
	k.belag = -1
	k.quader(Vector3(MITTE, 0.0, -1.62), Vector3(1.04, 0.018, 0.05), MESSING.darkened(0.1), 0.006)
