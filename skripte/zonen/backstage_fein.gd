class_name BackstageFein
extends BackstageRaum
## Die kleinen Dinge im Backstage, Raum für Raum: Leisten, Schalter, Leitungen, Lampen, Risse, Aufkleber, Werkzeug und Müll.
## Alles ohne Kollision und ohne Schatten. Damit das Laden kurz bleibt, liegen die Netze aller Räume fertig zerlegt in
## modelle/backstage_fein.res. Neu backen nach Änderungen: quellen/backstage_netze.gd

const LAGER := "backstage_fein"
## Ändert sich eine davon, muss neu gebacken werden
const QUELLEN := ["res://skripte/welt/kulisse.gd", "res://skripte/welt/schriftzug.gd", "res://skripte/welt/feinbau.gd", "res://skripte/welt/netzlager.gd",
	"res://skripte/zonen/backstage_raum.gd", "res://skripte/zonen/backstage_plan.gd", "res://skripte/zonen/backstage_flure.gd", "res://skripte/zonen/backstage_zimmer.gd",
	"res://skripte/zonen/backstage_lager.gd", "res://skripte/zonen/backstage_windfang.gd", "res://skripte/zonen/backstage_fein.gd", "res://skripte/zonen/backstage_ausstattung.gd"]
## Wörter, die in den Netzen stecken
const WOERTER := ["wand.flur", "wand.flur_ost", "wand.gang", "wand.instrumente", "wand.klo", "wand.kostuem", "wand.kreuzung", "wand.kueche", "wand.lager", "wand.raucher", "wand.vip", "schild.flur", "schild.vip"]
const DRECK := Color("#2a2730")

static var _da := {}
static var _gesucht := false


## Fertige Netze oder leer, dann baut sich alles wie früher selbst
static func fertig() -> Dictionary:
	if not _gesucht:
		_gesucht = true
		_da = Netzlager.hole(LAGER, QUELLEN)
		if not _da.is_empty() and not _da.kacheln.has(wortstempel()):
			push_warning("backstage_fein.res kennt die Texte von heute nicht, bitte neu backen")
			_da = {}
		Netzlager.verteile(_da)
	return _da


static func wortstempel() -> String:
	return "texte_" + "|".join(WOERTER.map(func(w: String) -> String: return "/".join(Texte.alle(w)))).md5_text()


static func raeume() -> Array:
	return [["flur", _flur], ["kreuzung", _kreuzung], ["flur_ost", _flur_ost], ["kostuem", _kostuem], ["gang_west", _gang_west], ["gang_nord", _gang_nord],
		["gang_treppe", _gang_treppe], ["kabelboden", _kabelboden], ["vip", _vip], ["kueche", _kueche], ["raucher", _raucher], ["instrumente", _instrumente],
		["klo", _klo], ["garderobe", _garderobe], ["lager", _lager], ["rampe", _rampe]]


static func _an(k: Kulisse, ort: Vector3, macht: Callable, dreh := 0.0) -> void:
	Feinbau.an(k, Feinbau.dreh_y(dreh, ort), macht)


static func _r(k: Kulisse, a: float, b: float) -> float:
	return k.zufall.randf_range(a, b)


# --- Für jeden Raum ----------------------------------------------------------------

## Leiste, Schrauben auf der Stoßkante, Risse, Aufkleber, Schalter und Steckdosen neben den Türen
static func _waende(k: Kulisse, raum: String, leiste: Color, stoss := 0.0, alt := 1.0) -> void:
	for s: String in ["n", "s", "w", "o"]:
		var w := seite(k, raum, s)
		for f: Vector2 in w.frei:
			var lang := f.y - f.x
			if lang < 0.2:
				continue
			if leiste.a > 0.0:
				Feinbau.sockelleiste(k, f.x, f.y, 0.15, 0.036, leiste)
			if stoss > 0.0:
				var x := f.x + 0.12
				while x < f.y - 0.05:
					Feinbau.schraube(k, Vector2(x, stoss + 0.035), 0.04, 0.012, STAHL.darkened(0.15))
					x += 0.55
				# Unter der Kante sammelt sich, was die Kisten abgeschabt haben
				for i in int(lang * 1.6 * alt):
					var o := Vector2(_r(k, f.x + 0.12, f.y - 0.12), _r(k, 0.25, stoss - 0.06))
					k.klecks(o, Vector2(_r(k, 0.02, 0.07), _r(k, 0.015, 0.04)), 0.0078, Color("#8a8680"), 7)
					k.klecks(o + Vector2(0.004, -0.003), Vector2(0.016, 0.012), 0.0082, Color("#5a4a44"), 6)
			if lang < 0.9:
				continue
			for i in int(lang * 0.45 * alt):
				Feinbau.riss(k, Vector2(_r(k, f.x + 0.3, f.y - 0.3), w.hoch - 0.06), -PI / 2.0 + _r(k, -0.5, 0.5), _r(k, 0.4, 1.0), 0.007, 0.0068, DRECK.lightened(0.08))
		for t: Dictionary in w.tueren:
			if t.ab > 0.0 or t.name == "buehne" or t.breite > 1.9:
				continue
			var x: float = t.m + t.breite / 2.0 + 0.3
			if w.frei.any(func(f: Vector2) -> bool: return x > f.x + 0.1 and x < f.y - 0.1):
				_schalter(k, Vector2(x, 1.12), w.hoch)
			x = t.m - t.breite / 2.0 - 0.28
			if w.frei.any(func(f: Vector2) -> bool: return x > f.x + 0.1 and x < f.y - 0.1):
				Feinbau.aufkleber(k, Vector2(x + 0.03, 1.38), 0.1, 0.009)
				Feinbau.aufkleber(k, Vector2(x - 0.03, 1.22), 0.08, 0.011)
				_dose(k, Vector2(x, 0.34))


## Lichtschalter mit Leitung im Rohr nach oben, ringsum speckig
static func _schalter(k: Kulisse, o: Vector2, hoch: float) -> void:
	k.klecks(o, Vector2(0.12, 0.15), 0.008, DRECK.lightened(0.16), 10)
	k.quader(Vector3(o.x, o.y - 0.045, 0.015), Vector3(0.09, 0.09, 0.028), Color("#cfcabb"), 0.008)
	k.quader(Vector3(o.x, o.y - 0.03, 0.03), Vector3(0.05, 0.06, 0.01), Color("#e4dfd0"), 0.004)
	Feinbau.rohrleitung(k, [Vector3(o.x, o.y + 0.045, 0.022), Vector3(o.x, hoch - 0.08, 0.022)], 0.012, Color("#8f8d88"), 0.6)


static func _dose(k: Kulisse, o: Vector2) -> void:
	for i in 2:
		var m := o + Vector2(i * 0.085, 0)
		k.quader(Vector3(m.x, m.y - 0.04, 0.012), Vector3(0.082, 0.082, 0.022), Color("#cfcabb"), 0.007)
		k.drehteil(Vector3(m.x, m.y, 0.022), [[0.0, 0.03], [0.004, 0.03]], Color("#a8a498"), 10, Basis(Vector3.RIGHT, PI / 2.0))
		for d: float in [-0.01, 0.01]:
			k.feld(m + Vector2(d, 0), Vector2(0.006, 0.006), 0.0268, DUNKEL)
	# Ein Stecker mit Kabel, das im Nichts endet
	if k.zufall.randf() < 0.6:
		k.walze(Vector3(o.x, o.y - 0.02, 0.05), 0.018, 0.04, DUNKEL, 8)
		k.kabel(Vector3(o.x, o.y - 0.02, 0.05), Vector3(o.x + 0.3, 0.02, 0.09), 0.05, DUNKEL, 0.007)


## Heizkörper aus Rippen mit Ventil, Rohren und Rost
static func _heizung(k: Kulisse, x: float, rippen := 9, ton := Color("#a8a294")) -> void:
	for i in rippen:
		var o := x + (i - (rippen - 1) / 2.0) * 0.085
		k.quader(Vector3(o, 0.16, 0.09), Vector3(0.05, 0.6, 0.12), k.schwanke(ton, 0.06), 0.02)
		k.quader(Vector3(o, 0.2, 0.09), Vector3(0.082, 0.05, 0.05), ton.darkened(0.12), 0.01)
		k.quader(Vector3(o, 0.66, 0.09), Vector3(0.082, 0.05, 0.05), ton.darkened(0.12), 0.01)
		if k.zufall.randf() < 0.5:
			k.feld(Vector2(o, _r(k, 0.25, 0.6)), Vector2(0.02, _r(k, 0.04, 0.12)), 0.1505, ROST)
	var e := x + rippen * 0.0425 + 0.02
	k.rohr(Vector3(e, 0.225, 0.09), Vector3(e + 0.12, 0.225, 0.09), 0.016, ton.darkened(0.2), 7)
	k.rohr(Vector3(e + 0.12, 0.225, 0.09), Vector3(e + 0.12, 0.0, 0.09), 0.016, ton.darkened(0.2), 7)
	k.rohr(Vector3(e, 0.685, 0.09), Vector3(e + 0.12, 0.685, 0.09), 0.016, ton.darkened(0.2), 7)
	k.rohr(Vector3(e + 0.12, 0.685, 0.09), Vector3(e + 0.12, 0.0, 0.05), 0.016, ton.darkened(0.2), 7)
	k.drehteil(Vector3(e + 0.03, 0.685, 0.1), [[0.0, 0.022], [0.03, 0.026], [0.06, 0.02]], PAPIER, 9, Basis(Vector3.RIGHT, PI / 2.0))


## Kabelpritsche unter der Decke: gelochtes Blech an Stangen, darauf dicke und dünne Kabel
static func _pritsche(k: Kulisse, a: Vector3, b: Vector3, breit := 0.3) -> void:
	var d := (b - a).normalized()
	var q := d.cross(Vector3.UP).normalized()
	var blech := Color("#7e858e")
	var lang := a.distance_to(b)
	for s: float in [-1.0, 1.0]:
		k.rohr(a + q * s * breit / 2.0, b + q * s * breit / 2.0, 0.016, blech, 4)
		k.rohr(a + q * s * breit / 2.0 + Vector3.UP * 0.06, b + q * s * breit / 2.0 + Vector3.UP * 0.06, 0.008, blech.lightened(0.1), 4)
	for i in int(lang / 0.3):
		var p := a + d * (i + 0.5) * 0.3
		k.rohr(p - q * breit / 2.0, p + q * breit / 2.0, 0.009, blech.darkened(0.1), 4)
	for i in maxi(1, int(lang / 1.8)):
		for s: float in [-1.0, 1.0]:
			var p := a + d * (i + 0.5) * 1.8 + q * s * breit / 2.0
			if (p - a).dot(d) < lang:
				k.rohr(p, Vector3(p.x, decke, p.z), 0.006, STAHL.darkened(0.2), 4)
	for i in 5:
		var v := q * (i - 2) * breit * 0.18 + Vector3.UP * 0.025
		var r := [0.016, 0.012, 0.02, 0.01, 0.014][i] as float
		k.rohr(a + v, b + v, r, [Color("#1c1c22"), Color("#c8601c"), Color("#2a2c36"), Color("#6a2a30"), Color("#24406a")][i], 6)


## Sprinklerleitung mit Köpfen
static func _sprinkler(k: Kulisse, a: Vector3, b: Vector3, abstand := 2.4) -> void:
	k.rohr(a, b, 0.024, Color("#9a3a34"), 7)
	for i in maxi(1, int(a.distance_to(b) / abstand)):
		var p := a + (b - a).normalized() * abstand * (i + 0.5)
		k.rohr(p, p + Vector3.DOWN * 0.1, 0.012, GOLD, 6)
		k.drehteil(p + Vector3.DOWN * 0.13, [[0.0, 0.034], [0.004, 0.034], [0.006, 0.01], [0.03, 0.01]], GOLD.lightened(0.1), 9)
		k.kasten(Vector3(p.x, (p.y + decke) / 2.0, p.z), Vector3(0.014, decke - p.y, 0.014), DUNKEL)


## Fetzen aus Klebeband auf dem Boden: Kreuz, Winkel oder Rest einer Markierung
static func _band(k: Kulisse, o: Vector3, ton: Color, dreh := 0.0, winkel := false) -> void:
	var b := Basis(Vector3.UP, deg_to_rad(dreh))
	for i in 2:
		var v := b * (Vector3(0.09, 0, 0) if i == 0 else Vector3(0, 0, 0.09)) if winkel else Vector3.ZERO
		k.matte(o + v + Vector3.UP * i * 0.0006, Vector2(0.26, 0.045), k.schwanke(ton, 0.08), dreh + i * 90)


## Haken mit Schraubplatte
static func _haken(k: Kulisse, o: Vector2) -> void:
	k.quader(Vector3(o.x, o.y - 0.03, 0.006), Vector3(0.03, 0.07, 0.01), STAHL.darkened(0.2), 0.003)
	k.rohr(Vector3(o.x, o.y, 0.01), Vector3(o.x, o.y - 0.02, 0.07), 0.006, STAHL, 5)
	k.rohr(Vector3(o.x, o.y - 0.02, 0.07), Vector3(o.x, o.y + 0.03, 0.08), 0.006, STAHL, 5)


## Bürodeckenlampe im Drahtkorb, hängt an der Decke
static func _korblampe(k: Kulisse, o: Vector3, ton: Color, an_ := true) -> void:
	k.drehteil(o + Vector3.UP * 0.02, [[0.0, 0.1], [0.05, 0.1], [0.07, 0.05]], STAHL.darkened(0.3), 10)
	if an_:
		_hell(k, func() -> void: k.drehteil(o + Vector3.DOWN * 0.13, [[0.0, 0.03], [0.04, 0.065], [0.15, 0.07]], ton, 9))
	else:
		k.drehteil(o + Vector3.DOWN * 0.13, [[0.0, 0.03], [0.04, 0.065], [0.15, 0.07]], Color("#8a8a80"), 9)
	for i in 6:
		var w := TAU * i / 6.0
		var v := Vector3(cos(w), 0, sin(w))
		k.rohr(o + v * 0.09 + Vector3.UP * 0.02, o + v * 0.085 + Vector3.DOWN * 0.1, 0.004, STAHL, 4)
		k.rohr(o + v * 0.085 + Vector3.DOWN * 0.1, o + v * 0.03 + Vector3.DOWN * 0.16, 0.004, STAHL, 4)
	_ring(k, o + Vector3.DOWN * 0.05, 0.088, 0.004, STAHL, Vector3.RIGHT, Vector3.BACK, 10)


## Kleine Bilderlampe aus Messing über einem Rahmen
static func _bildlampe(k: Kulisse, o: Vector2) -> void:
	k.quader(Vector3(o.x, o.y, 0.008), Vector3(0.06, 0.05, 0.014), GOLD, 0.004)
	k.rohr(Vector3(o.x, o.y + 0.03, 0.01), Vector3(o.x, o.y + 0.07, 0.15), 0.007, GOLD, 6)
	k.rohr(Vector3(o.x - 0.13, o.y + 0.06, 0.16), Vector3(o.x + 0.13, o.y + 0.06, 0.16), 0.022, GOLD, 8)
	_hell(k, func() -> void: k.kasten(Vector3(o.x, o.y + 0.04, 0.155), Vector3(0.22, 0.008, 0.016), Color("#ffdf9a")))


## Muster einer Tapete: kleine Rauten mit Punkt, versetzt
static func _tapete(k: Kulisse, f: Vector2, ab: float, bis: float, ton: Color, weit := 0.34) -> void:
	for i in int((f.y - f.x) / weit):
		for j in int((bis - ab) / weit):
			var m := Vector2(f.x + (i + 0.5) * weit + (weit / 2.0 if j % 2 else 0.0), ab + (j + 0.5) * weit)
			if m.x > f.y - 0.06:
				continue
			k.feld(m, Vector2(0.05, 0.05), 0.0088, ton, 45)
			k.feld(m, Vector2(0.022, 0.022), 0.0092, ton.lightened(0.3), 45)
			for d: Vector2 in [Vector2(0.055, 0), Vector2(-0.055, 0), Vector2(0, 0.055), Vector2(0, -0.055)]:
				k.feld(m + d, Vector2(0.012, 0.012), 0.0088, ton, 45)


## Fransen an einer Teppichkante
static func _fransen(k: Kulisse, a: Vector3, b: Vector3, hin: Vector3, ton: Color) -> void:
	var n := int(a.distance_to(b) / 0.045)
	for i in n:
		var p := a.lerp(b, (i + 0.5) / n)
		Feinbau.blatt(k, p + (b - a).normalized() * 0.014, p - (b - a).normalized() * 0.014, p + hin * _r(k, 0.06, 0.1) + (b - a).normalized() * _r(k, -0.02, 0.02), Vector3.UP, k.schwanke(ton, 0.15))


# --- Flur ------------------------------------------------------------------------

static func _flur(k: Kulisse) -> void:
	decke = 3.2
	_waende(k, "flur", Color("#2c2e36"), 1.1)
	seite(k, "flur", "s")
	_heizung(k, -9.7, 10)
	_heizung(k, -1.6, 9)
	k.dose(Vector3(-9.45, 0.76, 0.1), Color("#a83a34"))
	k.becher(Vector3(-1.75, 0.76, 0.1))
	for i in 7:
		_haken(k, Vector2(-9.0 + i * 0.16, 2.35))
	# Bandreste am Schwarzen Brett, Reißzwecken in allen Farben
	for i in 34:
		k.kugel(Vector3(_r(k, -7.1, -4.9), _r(k, 1.2, 2.25), 0.02), 0.009, Feinbau.eine(k, Feinbau.BUNT), 5)
	k.quader(Vector3(-6.0, 1.09, 0.03), Vector3(2.3, 0.03, 0.05), HOLZ, 0.006)
	Feinbau.plakatrest(k, Vector2(-3.55, 2.55), Vector2(0.5, 0.4), 0.009)
	seite(k, "flur", "n")
	Feinbau.lueftung(k, Vector2(7.6, 2.75), Vector2(0.5, 0.28))
	Feinbau.kamera(k, Vector2(10.2, 2.72), 30)
	Feinbau.plakatrest(k, Vector2(5.4, 2.5), Vector2(0.45, 0.6), 0.009)
	Feinbau.kabel(k, [Vector3(7.98, 0.5, 0.03), Vector3(7.6, 0.4, 0.03), Vector3(7.22, 0.46, 0.03)], 0.011)
	seite(k, "flur", "w")
	Feinbau.wandlampe(k, Vector2(0, 2.86), Color("#9affc0"), true, 0.7)
	for t: float in [-1.0, 1.0]:
		Feinbau.kabel(k, [Vector3(t * 0.95, 3.1, 0.02), Vector3(t * 0.95, 0.2, 0.02)], 0.012, Color("#24406a") if t > 0 else DUNKEL, 0.0)
	# Lampen: Schrauben, Drahtgitter, Staub
	k.stelle(Vector3.ZERO)
	for x: float in [1.5, 5.5, 9.5]:
		for i in 9:
			k.rohr(Vector3(x - 0.56 + i * 0.14, 3.1, -0.13), Vector3(x - 0.56 + i * 0.14, 2.93, 0.0), 0.004, STAHL, 4)
			k.rohr(Vector3(x - 0.56 + i * 0.14, 2.93, 0.0), Vector3(x - 0.56 + i * 0.14, 3.1, 0.13), 0.004, STAHL, 4)
		k.rohr(Vector3(x - 0.6, 2.93, 0), Vector3(x + 0.6, 2.93, 0), 0.004, STAHL, 4)
	# Gitter am Lüftungskanal, eins hängt nur noch an einer Ecke
	for i in 4:
		_an(k, Vector3(2.3 + i * 2.5, 2.94, 0.59), func() -> void: Feinbau.lueftung(k, Vector2.ZERO, Vector2(0.42, 0.2)), 180)
	_pritsche(k, Vector3(0.2, 2.86, 1.22), Vector3(10.8, 2.86, 1.22), 0.22)
	_sprinkler(k, Vector3(0.2, 3.04, 0.42), Vector3(10.8, 3.04, 0.42))
	_flurboden(k, Rect2(0.15, -1.35, 10.7, 2.7))
	# Spinde: Vorhängeschlösser, Namensschilder, Beulen, oben drauf alles, was keinem gehört
	seite(k, "spinde", "n")
	for i in 4:
		var x := 8.38 + i * 0.41
		Feinbau.schrauben(k, Feinbau.ecken(Vector2(x, 0.97), Vector2(0.33, 1.68), 0.02), 0.403, 0.007)
		_ring(k, Vector3(x + 0.13, 0.98, 0.44), 0.018, 0.005, STAHL, Vector3.RIGHT, Vector3.UP, 8)
		k.quader(Vector3(x + 0.13, 0.925, 0.44), Vector3(0.045, 0.045, 0.018), GOLD, 0.004)
		k.feld(Vector2(x, 1.5), Vector2(0.14, 0.05), 0.4035, PAPIER, _r(k, -4, 4))
		k.feld(Vector2(x, 1.5), Vector2(0.09, 0.01), 0.4045, DUNKEL, _r(k, -4, 4))
		for j in 3:
			k.kasten(Vector3(x, 0.24 + j * 0.045, 0.406), Vector3(0.2, 0.014, 0.006), DUNKEL)
		Feinbau.aufkleber(k, Vector2(x + _r(k, -0.08, 0.02), _r(k, 0.55, 0.85)), 0.11, 0.4035)
		Feinbau.aufkleber(k, Vector2(x + _r(k, -0.08, 0.08), _r(k, 1.12, 1.4)), 0.09, 0.4035)
		k.klecks(Vector2(x - 0.05, 0.4), Vector2(0.06, 0.05), 0.4028, Color("#3c5248"), 8)
	Feinbau.flaschen(k, Vector3(9.05, 1.87, 0.2), 4, 0.12)
	k.drehteil(Vector3(9.5, 1.87, 0.2), [[0.0, 0.15], [0.02, 0.13], [0.1, 0.11], [0.15, 0.05]], GELB, 12)
	# Automat: Leitung, Aufkleber, Dosen im Fach
	k.stelle(Vector3(4.1, 0, -2.45))
	Feinbau.schrauben(k, Feinbau.ecken(Vector2(0, 0.95), Vector2(1.0, 1.9), 0.03), 0.376, 0.01)
	for i in 4:
		Feinbau.aufkleber(k, Vector2(_r(k, 0.27, 0.42), 0.3 + i * 0.13), 0.1, 0.377)
	for i in 5:
		for j in 5:
			_ring(k, Vector3(-0.34 + j * 0.11, 0.645 + i * 0.23, 0.395), 0.03, 0.004, STAHL, Vector3.RIGHT, Vector3.BACK, 8)
	k.dose(Vector3(-0.2, 0.22, 0.4), Color("#3f7d4a"), true, 0.3)


static func _flurboden(k: Kulisse, f: Rect2) -> void:
	k.stelle(Vector3.ZERO)
	for z: float in [f.position.y + 0.16, f.end.y - 0.16]:
		Feinbau.streu(k, Rect2(f.position.x + 0.1, z - 0.14, f.size.x - 0.2, 0.28), int(f.size.x * 6), ["kippe", "korken", "kiesel", "papier", "konfetti", "kippe"], 0.004)
		Feinbau.streu(k, Rect2(f.position.x + 0.1, z - 0.12, f.size.x - 0.2, 0.24), int(f.size.x * 0.8), ["dose", "becher", "zettel", "scherben", "flasche"], 0.004)
	Feinbau.streu(k, f.grow(-0.4), int(f.get_area() * 1.3), ["kippe", "korken", "konfetti", "zettel"], 0.005)
	for i in int(f.size.x / 2.6):
		_band(k, Vector3(_r(k, f.position.x + 0.5, f.end.x - 0.5), 0.0075, _r(k, f.position.y + 0.5, f.end.y - 0.5)), Feinbau.eine(k, [PAPIER, GELB, Color("#c4262c")]), _r(k, 0, 90), i % 2 == 0)


# --- Kreuzung --------------------------------------------------------------------

static func _kreuzung(k: Kulisse) -> void:
	decke = 5.2
	_waende(k, "kreuzung", Color("#26222c"), 1.4)
	# Stahlstützen mit Fußplatten und Bolzen, oben laufen Unterzüge quer
	for s: String in ["n", "s"]:
		seite(k, "kreuzung", s)
		var v := 1.0 if s == "n" else -1.0
		for x: float in [11.45, 14.75, 17.02, 20.55]:
			_stuetze(k, x * v, 5.0)
	k.stelle(Vector3.ZERO)
	for x: float in [14.75, 17.02]:
		k.kasten(Vector3(x, 5.12, 0), Vector3(0.22, 0.03, 9.7), Color("#4a505a"))
		k.kasten(Vector3(x, 4.86, 0), Vector3(0.22, 0.03, 9.7), Color("#565c66"))
		k.kasten(Vector3(x, 4.99, 0), Vector3(0.04, 0.24, 9.7), Color("#3e434c"))
		for i in 16:
			for d: float in [-0.07, 0.07]:
				k.drehteil(Vector3(x + d, 4.832, -4.6 + i * 0.61), [[0.0, 0.016], [0.014, 0.014]], STAHL, 6)
	_pritsche(k, Vector3(11.3, 4.4, -4.4), Vector3(20.7, 4.4, -4.4), 0.36)
	_pritsche(k, Vector3(11.3, 4.3, 4.45), Vector3(20.7, 4.3, 4.45), 0.3)
	_sprinkler(k, Vector3(11.3, 4.75, -2.4), Vector3(20.7, 4.75, -2.4))
	_sprinkler(k, Vector3(11.3, 4.75, 2.6), Vector3(20.7, 4.75, 2.6))
	# Kettenzüge, an denen einmal etwas hing
	for p: Vector2 in [Vector2(13.1, -2.6), Vector2(19.0, 2.9)]:
		_kettenzug(k, Vector3(p.x, 4.86, p.y), 1.5)
	seite(k, "kreuzung", "n")
	Feinbau.wandlampe(k, Vector2(16.0, 3.0), Color("#ffc890"), true, 1.2)
	Feinbau.lueftung(k, Vector2(12.6, 3.0), Vector2(0.8, 0.5))
	_schluessel(k, Vector2(14.55, 1.55))
	Feinbau.kabel(k, [Vector3(17.3, 1.3, 0.03), Vector3(17.3, 0.4, 0.03), Vector3(16.6, 0.3, 0.03), Vector3(15.4, 0.34, 0.03)], 0.014)
	seite(k, "kreuzung", "s")
	Feinbau.wandlampe(k, Vector2(-12.2, 3.35), Color("#ffb070"), true, 1.2)
	Feinbau.wandlampe(k, Vector2(-19.6, 3.0), Color("#d890ff"), true, 1.2)
	Feinbau.plakatrest(k, Vector2(-17.4, 1.95), Vector2(0.5, 0.8), 0.009)
	Feinbau.kritzel(k, Vector2(-19.3, 2.75), 0.9, Color("#2fd0c8"), 0.009)
	for i in 6:
		_haken(k, Vector2(-14.6 + i * 0.13, 1.75))
	seite(k, "kreuzung", "w")
	Feinbau.schaltkasten(k, Vector2(4.35, 1.6), Vector2(0.45, 0.6))
	Feinbau.plakatrest(k, Vector2(4.2, 2.6), Vector2(0.6, 0.8), 0.009)
	Feinbau.lueftung(k, Vector2(2.6, 3.7), Vector2(1.0, 0.6))
	seite(k, "kreuzung", "o")
	Feinbau.kamera(k, Vector2(-1.75, 3.1), -20)
	Feinbau.lueftung(k, Vector2(-3.4, 3.7), Vector2(1.0, 0.6))
	Feinbau.kabel(k, [Vector3(3.0, 4.3, 0.03), Vector3(3.0, 2.3, 0.03), Vector3(3.6, 2.2, 0.04)], 0.016)
	k.stelle(Vector3.ZERO)
	for i in 9:
		_band(k, Vector3(_r(k, 12.4, 19.6), 0.0185, _r(k, -3.6, 3.6)), Feinbau.eine(k, [PAPIER, GELB, Color("#c4262c"), Color("#2f8ab0")]), _r(k, 0, 90), i % 2 == 0)
	Feinbau.streu(k, Rect2(11.4, -4.75, 9.1, 0.8), 46, ["kippe", "korken", "papier", "konfetti", "becher", "zettel"], 0.016)
	Feinbau.streu(k, Rect2(11.4, 3.95, 9.1, 0.8), 46, ["kippe", "korken", "papier", "konfetti", "dose", "scherben"], 0.016)
	Feinbau.streu(k, Rect2(12, -3.8, 8, 7.6), 60, ["kippe", "korken", "konfetti", "kippe", "papier"], 0.017)
	# Was die Roadies auf ihren Kisten vergessen
	Feinbau.pizzakarton(k, Vector3(12.7, 1.52, 4.45), 14)
	for i in 3:
		_ring(k, Vector3(13.6 + i * 0.13, 1.54 + 0.025 * i, 4.4), 0.055, 0.024, [DUNKEL, Color("#b8b4a8"), GELB][i], Vector3.RIGHT, Vector3.BACK, 12)
	Feinbau.flaschen(k, Vector3(20.45, 2.18, 3.9), 4, 0.16)


static func _stuetze(k: Kulisse, x: float, hoch: float) -> void:
	var t := Color("#565c66")
	k.quader(Vector3(x, 0, 0.1), Vector3(0.2, hoch, 0.022), t, 0.004)
	k.quader(Vector3(x, 0, 0.012), Vector3(0.2, hoch, 0.02), t.darkened(0.2), 0.004)
	k.quader(Vector3(x, 0, 0.055), Vector3(0.03, hoch, 0.08), t.darkened(0.3))
	k.quader(Vector3(x, 0, 0.09), Vector3(0.34, 0.025, 0.24), t.darkened(0.1), 0.008)
	for e: Vector2 in [Vector2(-0.13, 0.05), Vector2(0.13, 0.05), Vector2(-0.13, 0.17), Vector2(0.13, 0.17)]:
		k.drehteil(Vector3(x + e.x, 0.025, e.y), [[0.0, 0.018], [0.018, 0.016]], STAHL, 6)
	for y: float in [0.3, 1.0, 1.7, 2.4, 3.1, 3.8, 4.5]:
		for d: float in [-0.065, 0.065]:
			Feinbau.schraube(k, Vector2(x + d, y), 0.112, 0.013, STAHL)
	for i in 6:
		k.feld(Vector2(x + _r(k, -0.05, 0.05), _r(k, 0.1, 1.5)), Vector2(_r(k, 0.03, 0.1), 0.007), 0.1125, t.lightened(0.25), _r(k, -50, 50))
	for i in 9:
		k.vieleck(PackedVector2Array([Vector2(x - 0.1, 0.12 + i * 0.12), Vector2(x - 0.1, 0.18 + i * 0.12), Vector2(x + 0.1, 0.24 + i * 0.12), Vector2(x + 0.1, 0.18 + i * 0.12)]), 0.1118, GELB.darkened(0.15))


## Motor an der Decke, Kette mit einzelnen Gliedern, Haken
static func _kettenzug(k: Kulisse, o: Vector3, lang: float) -> void:
	k.quader(o + Vector3(0, -0.34, 0), Vector3(0.24, 0.26, 0.2), GELB.darkened(0.1), 0.03)
	k.rohr(o + Vector3(-0.17, -0.2, 0), o + Vector3(0.17, -0.2, 0), 0.075, DUNKEL, 10)
	k.rohr(o + Vector3(0, -0.08, 0), o, 0.02, STAHL, 6)
	for i in int(lang / 0.055):
		var y := -0.37 - i * 0.055
		_ring(k, o + Vector3(0, y, 0), 0.026, 0.006, STAHL, Vector3.RIGHT if i % 2 else Vector3.BACK, Vector3.UP, 6)
	var u := o + Vector3(0, -0.42 - lang, 0)
	k.drehteil(u, [[0.0, 0.03], [0.05, 0.035], [0.08, 0.02]], Color("#c4262c"), 8)
	for i in 6:
		var a := -PI * 0.5 - i * 0.75 + 1.6
		k.rohr(u + Vector3(cos(a), sin(a), 0) * 0.05 + Vector3.DOWN * 0.05, u + Vector3(cos(a - 0.75), sin(a - 0.75), 0) * 0.05 + Vector3.DOWN * 0.05, 0.012, STAHL, 6)


## Schlüsselbrett, an dem nur einer fehlt: der richtige
static func _schluessel(k: Kulisse, m: Vector2) -> void:
	k.quader(Vector3(m.x, m.y - 0.2, 0.014), Vector3(0.5, 0.4, 0.024), HOLZ, 0.008)
	for i in 3:
		for j in 6:
			var o := Vector2(m.x - 0.2 + j * 0.08, m.y + 0.13 - i * 0.12)
			k.rohr(Vector3(o.x, o.y, 0.026), Vector3(o.x, o.y + 0.004, 0.05), 0.004, GOLD, 5)
			if i * 6 + j == 8:
				k.feld(o + Vector2(0, -0.04), Vector2(0.03, 0.06), 0.0265, HOLZ.darkened(0.3))
				continue
			_ring(k, Vector3(o.x, o.y - 0.016, 0.044), 0.014, 0.003, STAHL, Vector3.RIGHT, Vector3.UP, 7)
			k.kasten(Vector3(o.x, o.y - 0.05, 0.044), Vector3(0.007, 0.045, 0.004), STAHL)
			k.kasten(Vector3(o.x + 0.007, o.y - 0.066, 0.044), Vector3(0.01, 0.012, 0.004), STAHL)
			k.quader(Vector3(o.x - 0.012, o.y - 0.075, 0.036), Vector3(0.024, 0.04, 0.004), Feinbau.eine(k, Feinbau.BUNT), 0.002)


# --- Flur Ost und Kostümgang -----------------------------------------------------

static func _flur_ost(k: Kulisse) -> void:
	decke = 3.2
	_waende(k, "flur_ost", Color("#2a2024"), 1.1)
	seite(k, "flur_ost", "n")
	for x: float in [23.0, 27.0]:
		Feinbau.wandlampe(k, Vector2(x, 2.62), Color("#ff5848"), true, 1.1)
	Feinbau.schrauben(k, [Vector2(21.6, 0.7), Vector2(22.6, 0.6), Vector2(24.6, 0.8)], 0.01, 0.02)
	Feinbau.plakatrest(k, Vector2(25.0, 1.4), Vector2(0.5, 0.55), 0.009)
	seite(k, "flur_ost", "s")
	_heizung(k, -25.6, 11)
	k.becher(Vector3(-25.4, 0.76, 0.1))
	Feinbau.kritzel(k, Vector2(-25.9, 2.6), 0.8, Color("#e85aa0"), 0.009)
	seite(k, "flur_ost", "o")
	Feinbau.kamera(k, Vector2(-1.15, 2.7), 25)
	k.stelle(Vector3.ZERO)
	_pritsche(k, Vector3(21.2, 2.86, 1.2), Vector3(28.8, 2.86, 1.2), 0.22)
	_sprinkler(k, Vector3(21.2, 3.04, 0.42), Vector3(28.8, 3.04, 0.42))
	for i in 3:
		_an(k, Vector3(22.3 + i * 2.6, 2.94, 0.59), func() -> void: Feinbau.lueftung(k, Vector2.ZERO, Vector2(0.42, 0.2)), 180)
	_flurboden(k, Rect2(21.15, -1.35, 7.7, 2.7))


static func _kostuem(k: Kulisse) -> void:
	decke = 2.8
	_waende(k, "kostuem", Color("#2a1a22"), 0.9)
	for s: String in ["n", "s"]:
		for f: Vector2 in seite(k, "kostuem", s).frei:
			_tapete(k, f, 1.1, 2.6, Color("#7a4a5e"))
	seite(k, "kostuem", "n")
	Feinbau.wandlampe(k, Vector2(25.0, 2.4), Color("#ff4a40"), true, 1.0)
	# Hutbrett über den Schachteln
	k.quader(Vector3(22.75, 1.95, 0.14), Vector3(1.3, 0.03, 0.26), HOLZ, 0.006)
	for i in 4:
		var c: Color = [Color("#c9a040"), Color("#2a2630"), Color("#c0306a"), Color("#2f8ab0")][i]
		var x := 22.28 + i * 0.31
		k.drehteil(Vector3(x, 1.98, 0.15), [[0.0, 0.14], [0.012, 0.14], [0.016, 0.085], [0.11, 0.075], [0.12, 0.0]], c, 12)
		k.drehteil(Vector3(x, 1.995, 0.15), [[0.0, 0.088], [0.022, 0.085]], c.darkened(0.45), 12)
	# Nähkram: Garnrollen auf Stiften, Schere am Faden
	for i in 10:
		var o := Vector3(23.35 + (i % 5) * 0.07, 1.62 - (i / 5) * 0.1, 0.03)
		k.drehteil(o, [[0.0, 0.022], [0.008, 0.022], [0.01, 0.016], [0.048, 0.016], [0.05, 0.022], [0.058, 0.022]], Feinbau.eine(k, Feinbau.BUNT), 8, Basis(Vector3.RIGHT, PI / 2.0))
	k.quader(Vector3(23.49, 1.46, 0.012), Vector3(0.4, 0.24, 0.02), HOLZ.darkened(0.2), 0.005)
	k.stelle(Vector3.ZERO)
	# Kleiderbügel ohne Jacke, Mottenkugeln, Knöpfe
	for i in 5:
		var x := 21.5 + i * 0.04
		k.rohr(Vector3(x, 1.86, 7.4), Vector3(x, 1.78, 7.62), 0.006, HOLZ, 5)
		k.rohr(Vector3(x, 1.86, 7.62), Vector3(x, 1.78, 7.82), 0.006, HOLZ, 5)
	for i in 70:
		k.drehteil(Vector3(_r(k, 21.3, 28.6), 0.018, _r(k, 6.3, 7.5)), [[0.0, 0.012], [0.004, 0.011]], Feinbau.eine(k, Feinbau.BUNT), 6)
	Feinbau.streu(k, Rect2(21.4, 6.3, 7.2, 1.2), 24, ["papier", "konfetti", "zettel"], 0.018)
	_fransen(k, Vector3(28.75, 0.019, 6.55), Vector3(28.75, 0.019, 7.45), Vector3.RIGHT, GOLD)
	_fransen(k, Vector3(21.25, 0.019, 6.55), Vector3(21.25, 0.019, 7.45), Vector3.LEFT, GOLD)


# --- Technikgang -----------------------------------------------------------------

static func _gangfein(k: Kulisse, raum: String) -> void:
	_waende(k, raum, Color(0, 0, 0, 0), 0.9, 1.3)


static func _gang_west(k: Kulisse) -> void:
	decke = 3.0
	_gangfein(k, "gang_west")
	seite(k, "gang_west", "w")
	Feinbau.rohrleitung(k, [Vector3(1.8, 1.05, 0.06), Vector3(6.2, 1.05, 0.06), Vector3(6.2, 2.7, 0.06)], 0.03, ROST)
	Feinbau.schaltkasten(k, Vector2(3.6, 1.7), Vector2(0.36, 0.44))
	seite(k, "gang_west", "o")
	Feinbau.rohrleitung(k, [Vector3(-9.6, 0.5, 0.07), Vector3(-2.0, 0.5, 0.07)], 0.045, Color("#54707c"))
	Feinbau.rohrleitung(k, [Vector3(-9.6, 0.34, 0.06), Vector3(-2.0, 0.34, 0.06)], 0.026, ROST)
	k.stelle(Vector3.ZERO)
	_pritsche(k, Vector3(1.6, 2.72, -1.8), Vector3(1.6, 2.72, -11.8), 0.26)
	Feinbau.streu(k, Rect2(0.3, -9.9, 1.4, 8.0), 50, ["kippe", "korken", "kiesel", "papier", "dose"], 0.018)


static func _gang_nord(k: Kulisse) -> void:
	decke = 3.0
	_gangfein(k, "gang_nord")
	seite(k, "gang_nord", "s")
	Feinbau.rohrleitung(k, [Vector3(-8.6, 0.42, 0.08), Vector3(-2.4, 0.42, 0.08)], 0.05, Color("#54707c"))
	Feinbau.rohrleitung(k, [Vector3(-21.6, 0.42, 0.08), Vector3(-14.6, 0.42, 0.08)], 0.05, ROST)
	Feinbau.rohrleitung(k, [Vector3(-21.6, 0.6, 0.06), Vector3(-14.6, 0.6, 0.06)], 0.024, STAHL)
	Feinbau.plakatrest(k, Vector2(-16.2, 1.7), Vector2(0.6, 0.8), 0.009)
	Feinbau.kritzel(k, Vector2(-11.7, 1.8), 1.0, Color("#e85aa0"), 0.009)
	seite(k, "gang_nord", "n")
	for i in 4:
		# Messuhren über den Ventilen
		var o := Vector2(2.45 + i * 0.32, 1.95)
		k.drehteil(Vector3(o.x, o.y, 0.03), [[0.0, 0.08], [0.03, 0.08], [0.034, 0.07]], GOLD, 12, Basis(Vector3.RIGHT, PI / 2.0))
		k.drehteil(Vector3(o.x, o.y, 0.062), [[0.0, 0.068], [0.002, 0.068]], PAPIER, 12, Basis(Vector3.RIGHT, PI / 2.0))
		k.feld(o + Vector2(0.012, 0.014), Vector2(0.006, 0.055), 0.0655, Color("#c4262c"), _r(k, -70, 70))
		for j in 7:
			k.feld(o + Vector2.from_angle(-0.6 + j * 0.72) * 0.055, Vector2(0.004, 0.012), 0.0652, DUNKEL, rad_to_deg(-0.6 + j * 0.72) - 90)
	Feinbau.schaltkasten(k, Vector2(14.6, 1.6), Vector2(0.4, 0.5))
	Feinbau.lueftung(k, Vector2(20.6, 1.2), Vector2(0.7, 0.45))
	k.stelle(Vector3.ZERO)
	_pritsche(k, Vector3(2.0, 2.72, -10.32), Vector3(21.9, 2.72, -10.32), 0.26)
	Feinbau.streu(k, Rect2(1.0, -11.8, 20.6, 1.5), 130, ["kippe", "korken", "kiesel", "papier", "kippe", "dose", "zettel"], 0.018)


static func _gang_treppe(k: Kulisse) -> void:
	decke = 5.4
	_gangfein(k, "gang_treppe")
	seite(k, "gang_treppe", "n")
	Feinbau.rohrleitung(k, [Vector3(22.4, 0.9, 0.07), Vector3(22.4, 4.6, 0.07), Vector3(30.4, 4.6, 0.07)], 0.045, ROST)
	Feinbau.lueftung(k, Vector2(25.6, 4.0), Vector2(0.9, 0.5))
	Feinbau.kritzel(k, Vector2(27.2, 3.9), 1.0, PAPIER, 0.009)
	k.stelle(Vector3.ZERO)
	for x: float in [24.5, 28.2]:
		_korblampe(k, Vector3(x, 5.3, -11), Color("#a8c8ff"))
	Feinbau.streu(k, Rect2(28.2, -11.7, 2.5, 1.4), 24, ["kippe", "korken", "papier", "dose"], 2.818)


static func _kabelboden(k: Kulisse) -> void:
	decke = 2.6
	_waende(k, "kabelboden", Color("#241c24"), 0.9)
	seite(k, "kabelboden", "o")
	for i in 5:
		_haken(k, Vector2(-9.6 + i * 0.12, 1.05))
	k.stelle(Vector3(0, 2.8, 0))
	Feinbau.pizzakarton(k, Vector3(29.5, 0.014, -8.5), 20)
	Feinbau.streu(k, Rect2(29.2, -8.9, 1.5, 0.7), 14, ["kippe", "korken", "papier", "becher"], 0.014)
	_korblampe(k, Vector3(30.2, 2.5, -9.1), Color("#ffc880"))


# --- VIP-Raum --------------------------------------------------------------------

static func _vip(k: Kulisse) -> void:
	decke = 3.5
	for s: String in ["n", "s", "w", "o"]:
		var w := seite(k, "vip", s)
		for f: Vector2 in w.frei:
			if f.y - f.x < 0.3:
				continue
			_tapete(k, f, 1.84, 3.2, Color("#8a4a5e"), 0.32)
			Feinbau.sockelleiste(k, f.x, f.y, 0.17, 0.07, Color("#3a1824"))
			# Goldleiste über dem Polster, Stuck unter der Decke
			k.quader(Vector3((f.x + f.y) / 2.0, 1.66, 0.05), Vector3(f.y - f.x, 0.06, 0.1), GOLD.darkened(0.15), 0.02)
			k.quader(Vector3((f.x + f.y) / 2.0, 3.3, 0.05), Vector3(f.y - f.x, 0.14, 0.1), Color("#4a2036"), 0.03)
			for i in int((f.y - f.x) / 0.14):
				k.quader(Vector3(f.x + 0.07 + i * 0.14, 3.26, 0.045), Vector3(0.07, 0.05, 0.06), GOLD.darkened(0.25), 0.008)
	seite(k, "vip", "n")
	for i in 3:
		_bildlampe(k, Vector2(2.75 + i * 0.95, 2.93))
	# Trafo und Zuleitung der Neonröhren
	k.quader(Vector3(7.72, 2.05, 0.05), Vector3(0.2, 0.12, 0.08), DUNKEL, 0.01)
	Feinbau.kabel(k, [Vector3(7.62, 2.1, 0.06), Vector3(7.35, 2.06, 0.05), Vector3(7.1, 2.12, 0.06)], 0.008)
	seite(k, "vip", "o")
	for p: Vector2 in [Vector2(-9.1, 2.8), Vector2(-3.4, 2.65)]:
		_bildlampe(k, p)
	# Gläser, Eiskübel und Zitronen auf der Anrichte, Griffe und Maserung davor
	for i in 7:
		_glas(k, Vector3(-5.75 + i * 0.1, 1.08, 0.85))
	k.drehteil(Vector3(-4.0, 1.08, 0.6), [[0.0, 0.08], [0.16, 0.11], [0.17, 0.12], [0.165, 0.1]], STAHL.lightened(0.2), 14)
	for i in 6:
		k.quader(Vector3(-4.0 + _r(k, -0.05, 0.05), 1.2 + i * 0.008, 0.6 + _r(k, -0.05, 0.05)), Vector3.ONE * 0.04, Color("#c8dce8"), 0.006, _r(k, 0, 90))
	for i in 4:
		k.drehteil(Vector3(-4.35 + i * 0.07, 1.08, 0.8 + 0.03 * (i % 2)), [[0.0, 0.01], [0.015, 0.03], [0.045, 0.03], [0.062, 0.008]], Color("#e0c030"), 9)
	for i in 4:
		for j in 5:
			k.feld(Vector2(-5.64 + i * 0.56 + _r(k, -0.2, 0.2), _r(k, 0.3, 0.85)), Vector2(0.004, _r(k, 0.1, 0.4)), 0.9835, Color("#34201a"))
	seite(k, "vip", "w")
	for p: Vector2 in [Vector2(5.4, 3.1), Vector2(7.7, 3.18)]:
		_bildlampe(k, p)
	k.stelle(Vector3.ZERO)
	# Decke: Kassetten zwischen den Balken
	for x: float in [2.8, 4.5, 6.7, 8.9, 10.5]:
		for i in 7:
			var g := 1.7 if x > 4 and x < 10 else 0.9
			var m := Vector3(x, 3.47, -9.45 + i * 0.98)
			k.kasten(m, Vector3(g, 0.03, 0.84), Color("#3a1e30"))
			k.kasten(m + Vector3.DOWN * 0.02, Vector3(g - 0.2, 0.02, 0.6), Color("#4a2840"))
			k.drehteil(m + Vector3.DOWN * 0.05, [[0.0, 0.02], [0.02, 0.05]], GOLD.darkened(0.2), 8)
	for x: float in [3.4, 5.6, 7.8, 10.0]:
		for i in 11:
			Feinbau.an(k, Transform3D(Basis(Vector3.RIGHT, PI / 2.0), Vector3(x, 3.38, -9.6 + i * 0.62)), func() -> void: Feinbau.schraube(k, Vector2.ZERO, 0.001, 0.016, GOLD.darkened(0.2)))
	# Teppiche mit Fransen, Podestkante mit Nieten
	_fransen(k, Vector3(6.5, 0.012, -3.2), Vector3(10.7, 0.012, -3.2), Vector3.BACK, GOLD)
	_fransen(k, Vector3(6.5, 0.012, -9.4), Vector3(10.7, 0.012, -9.4), Vector3.FORWARD, GOLD)
	_fransen(k, Vector3(2.25, 0.612, -4.3), Vector3(5.15, 0.612, -4.3), Vector3.BACK, GOLD)
	_fransen(k, Vector3(2.25, 0.612, -8.7), Vector3(5.15, 0.612, -8.7), Vector3.FORWARD, GOLD)
	for i in 3:
		for j in 26:
			k.drehteil(Vector3(6.402 - i * 0.3333, 0.2 * i + 0.1, -9.7 + j * 0.255), [[0.0, 0.012], [0.006, 0.008]], GOLD, 6, Basis(Vector3.BACK, -PI / 2.0))
	Feinbau.streu(k, Rect2(6.7, -9.6, 4.0, 6.2), 60, ["konfetti", "konfetti", "korken", "papier", "kippe"], 0.024, [Rect2(6.7, -7.4, 2.2, 1.6), Rect2(9.7, -6.2, 1.3, 2.8)])
	Feinbau.streu(k, Rect2(4.3, -9.4, 0.9, 5.8), 24, ["konfetti", "korken", "papier"], 0.622)
	# Leere Flaschen in der Ecke, Luftschlangen
	Feinbau.flaschen(k, Vector3(10.4, 0.01, -8.9), 9, 0.3)
	Feinbau.flaschen(k, Vector3(2.45, 0.61, -8.9), 6, 0.18)
	for i in 9:
		_luftschlange(k, Vector3(_r(k, 6.8, 10.4), 0.03, _r(k, -9.2, -3.6)), Feinbau.eine(k, Feinbau.BUNT))


static func _glas(k: Kulisse, o: Vector3) -> void:
	k.drehteil(o, [[0.0, 0.03], [0.004, 0.028], [0.008, 0.005], [0.07, 0.005], [0.085, 0.028], [0.13, 0.034], [0.15, 0.03]], Color("#b0bcc8"), 9)


static func _luftschlange(k: Kulisse, o: Vector3, ton: Color) -> void:
	var w := k.zufall.randf() * TAU
	var d := Vector3(cos(w), 0, sin(w))
	var p := o
	for i in 26:
		var a := i * 0.75
		var q := o + d * i * 0.018 + Vector3(0, 0.025 + 0.025 * cos(a), 0) + d.cross(Vector3.UP) * 0.03 * sin(a)
		k.rohr(p, q, 0.005, ton, 3)
		p = q


# --- Küche -----------------------------------------------------------------------

static func _kueche(k: Kulisse) -> void:
	decke = 3.2
	_waende(k, "kueche", Color(0, 0, 0, 0))
	seite(k, "kueche", "s")
	# Herd: Roste, Regler, Fettspritzer, Topfdeckel, Gewürze auf dem Bord
	for i in 4:
		var o := Vector3(-6.7 + (i % 2) * 0.5 + (i / 2) * 0.97, 0.95, 0.38)
		for j in 4:
			k.kasten(o, Vector3(0.36, 0.014, 0.014), DUNKEL, Basis(Vector3.UP, j * PI / 4.0))
		k.drehteil(o + Vector3.DOWN * 0.02, [[0.0, 0.05], [0.012, 0.045]], STAHL.darkened(0.3), 10)
	for i in 7:
		var x := -7.46 + i * 0.97
		Feinbau.schrauben(k, Feinbau.ecken(Vector2(x, 0.48), Vector2(0.93, 0.74), 0.04), 0.721, 0.007)
		k.kasten(Vector3(x + 0.475, 0.48, 0.722), Vector3(0.008, 0.76, 0.006), DUNKEL)
		for j in 3:
			k.schliere(Vector2(x + _r(k, -0.4, 0.4), 0.86), _r(k, 0.02, 0.05), _r(k, 0.1, 0.4), 0.7225, Color("#8a7a50"))
		for j in 5:
			k.feld(Vector2(x + _r(k, -0.35, 0.35), _r(k, 0.2, 0.7)), Vector2(_r(k, 0.05, 0.2), 0.004), 0.7228, Color("#c8d0d4"), _r(k, -30, 30))
	k.quader(Vector3(-3.05, 1.98, 0.14), Vector3(2.9, 0.035, 0.26), Color("#98a0a4"), 0.006)
	for x: float in [-4.3, -3.05, -1.8]:
		k.rohr(Vector3(x, 1.8, 0.02), Vector3(x, 1.98, 0.24), 0.01, STAHL, 5)
	Feinbau.regalfuellung(k, Vector3(-4.45, 2.015, 0.02), 2.8, 0.24, 0.34, ["dosen", "glaeser", "flaschen", "kram"])
	for i in 60:
		k.klecks(Vector2(_r(k, -7.4, -5.2), 1.0 + absf(_r(k, -0.7, 0.7))), Vector2.ONE * _r(k, 0.006, 0.02), 0.0185, Color("#8a6a28"), 6)
	# Kochinsel: Griffmulden, Mehl, Zwiebeln, Tomaten, Käse, Rührschüssel
	k.stelle(Vector3(5.7, 0, 4.9))
	for i in 6:
		for z: float in [-1.0, 1.0]:
			_an(k, Vector3(-2.0 + i * 0.8, 0.47, z * 0.626), func() -> void:
				k.quader(Vector3(0, -0.2, 0.0), Vector3(0.56, 0.44, 0.012), Color("#558a7e"), 0.012)
				for x: float in [-0.3, 0.3]:
					Feinbau.schraube(k, Vector2(-0.34, x * 0.8), 0.004, 0.012, STAHL)
				for j in 3:
					k.klecks(Vector2(_r(k, -0.3, 0.3), _r(k, -0.28, 0.2)), Vector2(0.02, 0.014), 0.013, Color("#2a4a44"), 6), 0.0 if z > 0 else 180.0)
	for i in 34:
		k.matte(Vector3(_r(k, -2.4, 2.4), 0.9212, _r(k, -0.62, 0.62)), Vector2(_r(k, 0.2, 0.9), 0.006), Color("#5a4028"), _r(k, -1.5, 1.5))
	for i in 18:
		k.matte(Vector3(_r(k, -1.9, -0.9), 0.9216, _r(k, -0.3, 0.5)), Vector2(_r(k, 0.05, 0.16), 0.004), Color("#4a3420"), _r(k, 0, 180))
	for i in 7:
		var o := Vector3(-0.72 + (i % 4) * 0.09, 0.92, -0.42 + (i / 4) * 0.1)
		k.drehteil(o, [[0.0, 0.012], [0.015, 0.036], [0.05, 0.036], [0.068, 0.008], [0.09, 0.006]], [Color("#c8823a"), Color("#a83a5a")][i % 2], 9)
	for i in 6:
		k.drehteil(Vector3(-0.3 + (i % 3) * 0.08, 0.92, -0.4 + (i / 3) * 0.08), [[0.0, 0.01], [0.015, 0.036], [0.05, 0.034], [0.06, 0.008]], Color("#c83428"), 9)
		k.drehteil(Vector3(-0.3 + (i % 3) * 0.08, 0.978, -0.4 + (i / 3) * 0.08), [[0.0, 0.014], [0.006, 0.004]], Color("#4a7a34"), 5)
	k.drehteil(Vector3(0.2, 0.92, 0.42), [[0.0, 0.07], [0.02, 0.1], [0.12, 0.17], [0.13, 0.175], [0.125, 0.155], [0.06, 0.11]], STAHL.lightened(0.15), 16)
	k.drehteil(Vector3(0.2, 0.98, 0.42), [[0.0, 0.11], [0.004, 0.0]], Color("#e8d8a8"), 12)
	k.rohr(Vector3(0.22, 0.99, 0.42), Vector3(0.36, 1.16, 0.34), 0.01, HOLZ, 6)
	# Töpfe: Haken und Stiele am Gestell
	for z: float in [-0.35, 0.35]:
		for i in 23:
			_ring(k, Vector3(-2.15 + i * 0.195, 2.45, z), 0.024, 0.004, STAHL, Vector3.UP, Vector3.BACK, 6)
	# Kelle, Schneebesen, Sieb zwischen den Töpfen
	for i in 6:
		var x := -1.76 + i * 0.66
		var z := 0.35 if i % 2 else -0.35
		k.rohr(Vector3(x, 2.42, z), Vector3(x, 2.12, z), 0.008, STAHL, 5)
		if i % 3 == 0:
			for j in 6:
				var v := Vector3(cos(TAU * j / 6.0), 0, sin(TAU * j / 6.0)) * 0.035
				k.rohr(Vector3(x, 2.12, z), Vector3(x, 2.02, z) + v, 0.003, STAHL, 4)
				k.rohr(Vector3(x, 2.02, z) + v, Vector3(x, 1.95, z), 0.003, STAHL, 4)
		else:
			k.drehteil(Vector3(x, 2.05, z), [[0.0, 0.015], [0.02, 0.05], [0.05, 0.055], [0.052, 0.045]], STAHL.lightened(0.1), 10)
	# Spüle: Siphon, Bürste, Spülmittel, Lappen, Bord mit Töpfen
	seite(k, "kueche", "w")
	k.quader(Vector3(-6.85, 1.62, 0.13), Vector3(1.2, 0.03, 0.24), Color("#98a0a4"), 0.006)
	Feinbau.regalfuellung(k, Vector3(-7.42, 1.65, 0.02), 1.14, 0.22, 0.32, ["glaeser", "dosen", "kram"])
	for i in 2:
		k.drehteil(Vector3(-5.45 + i * 0.13, 0.925, 0.12), [[0.0, 0.034], [0.13, 0.034], [0.15, 0.012], [0.19, 0.01]], [Color("#5ab04a"), Color("#e0b030")][i], 9)
	k.quader(Vector3(-5.1, 0.925, 0.12), Vector3(0.11, 0.035, 0.07), GELB, 0.006, 12)
	k.quader(Vector3(-5.1, 0.96, 0.12), Vector3(0.11, 0.012, 0.07), Color("#4a7a4a"), 0.003, 12)
	for x: float in [-7.0, -6.1, -5.2, -4.3, -3.5]:
		k.kasten(Vector3(x, 0.48, 0.6215), Vector3(0.008, 0.76, 0.006), DUNKEL)
		k.rohr(Vector3(x + 0.1, 0.4, 0.645), Vector3(x + 0.1, 0.56, 0.645), 0.009, STAHL, 6)
		k.schliere(Vector2(x + _r(k, 0.2, 0.6), 0.87), 0.04, _r(k, 0.1, 0.4), 0.622, Color("#8a8a68"))
	k.aus(Kulisse.STOFF, func() -> void: k.quader(Vector3(-4.55, 0.6, 0.655), Vector3(0.3, 0.32, 0.02), Color("#b8b0a0"), 0.008))
	for i in 3:
		k.feld(Vector2(-4.55, 0.68 + i * 0.07), Vector2(0.29, 0.016), 0.6665, Color("#b83a34"))
	# Kühlschrank: Dichtung, Scharniere, Magnete, Kühlschlitze. Durchreiche: Bonleiste
	seite(k, "kueche", "o")
	_an(k, Vector3(0, 0, 0.712), func() -> void:
		for y: float in [0.1, 1.24, 1.27, 1.96]:
			k.kasten(Vector3(8.65, y, 0), Vector3(0.9, 0.012, 0.006), Color("#6a6e70"))
		for y: float in [0.12, 1.2, 1.32, 1.9]:
			k.quader(Vector3(9.08, y - 0.03, 0.005), Vector3(0.05, 0.06, 0.02), STAHL, 0.005)
		for i in 13:
			Feinbau.aufkleber(k, Vector2(_r(k, 8.4, 9.0), _r(k, 0.6, 1.2) if i % 2 else _r(k, 1.72, 1.9)), 0.06, 0.004 + i * 0.0004)
		for i in 5:
			k.kasten(Vector3(8.65, 0.14 + i * 0.025, 0.004), Vector3(0.6, 0.01, 0.008), DUNKEL))
	k.quader(Vector3(7.5, 1.87, 0.08), Vector3(1.4, 0.035, 0.03), STAHL.lightened(0.15), 0.006)
	for i in 6:
		k.feld(Vector2(6.98 + i * 0.2, 1.79), Vector2(0.09, 0.17), 0.098, PAPIER, _r(k, -4, 4))
		for j in 4:
			k.feld(Vector2(6.98 + i * 0.2, 1.84 - j * 0.03), Vector2(_r(k, 0.03, 0.07), 0.006), 0.0986, DUNKEL)
	Feinbau.schaltkasten(k, Vector2(2.25, 1.55), Vector2(0.36, 0.5))
	# Buffet: Wärmelampen mit Kabel, Preisschilder, Servietten, Besteck
	seite(k, "kueche", "n")
	for x: float in [5.85, 6.5, 8.7, 9.35]:
		k.kabel(Vector3(x, 1.96, 0.4), Vector3(x + 0.2, 1.97, 0.4), 0.04, DUNKEL, 0.006)
		k.quader(Vector3(x, 0.92, 0.68), Vector3(0.12, 0.07, 0.006), PAPIER, 0.002)
		k.feld(Vector2(x, 0.96), Vector2(0.08, 0.012), 0.685, DUNKEL)
		for i in 5:
			k.feld(Vector2(x - 0.2 + i * 0.1, 0.965), Vector2(0.004, 0.08), 0.6206, Color("#6a7078"))
		k.rohr(Vector3(x + 0.15, 1.03, 0.45), Vector3(x + 0.3, 1.12, 0.6), 0.009, STAHL, 6)
	for i in 12:
		k.quader(Vector3(7.02 + i * 0.012, 0.92, 0.6), Vector3(0.009, 0.1, 0.1), PAPIER if i % 2 else Color("#c8605a"))
	Feinbau.plakatrest(k, Vector2(9.9, 2.35), Vector2(0.5, 0.6), 0.009)
	k.stelle(Vector3.ZERO)
	# Decke: Lüftung, Lampenkabel, Fliegenfänger
	_sprinkler(k, Vector3(1.3, 3.06, 4.0), Vector3(10.7, 3.06, 4.0))
	_pritsche(k, Vector3(1.3, 2.95, 7.4), Vector3(10.7, 2.95, 7.4), 0.24)
	for p: Vector2 in [Vector2(3.0, 5.2), Vector2(8.4, 3.6)]:
		k.rohr(Vector3(p.x, 3.2, p.y), Vector3(p.x, 3.05, p.y), 0.003, DUNKEL, 4)
		for i in 9:
			k.kasten(Vector3(p.x, 3.03 - i * 0.05, p.y), Vector3(0.045, 0.052, 0.002), Color("#c8a040"), Basis(Vector3.UP, i * 0.6))
			if i % 2:
				k.kugel(Vector3(p.x + 0.012, 3.03 - i * 0.05, p.y + 0.006), 0.008, DUNKEL, 5)
	for p: Vector2 in [Vector2(2.4, 7.9), Vector2(9.2, 7.6)]:
		_korblampe(k, Vector3(p.x, 3.12, p.y), Color("#ffe8b0"))
	Feinbau.gully(k, Vector3(2.7, 0.014, 5.5), 0, Vector2(0.4, 0.4))
	Feinbau.streu(k, Rect2(1.9, 2.6, 8.4, 1.5), 40, ["papier", "korken", "scherben", "kiesel", "kippe"], 0.016)
	Feinbau.streu(k, Rect2(1.9, 5.7, 8.2, 2.8), 60, ["papier", "korken", "scherben", "kiesel", "becher", "kiesel"], 0.016)
	# Salatblätter und Zwiebelringe, wo gekocht wurde
	for i in 24:
		k.matte(Vector3(_r(k, 3.4, 8.0), 0.017 + i * 0.0002, 5.75 + _r(k, 0, 0.5)), Vector2(0.07, 0.04), k.schwanke(Color("#88b04a"), 0.2), _r(k, 0, 180))
	# Müllsäcke und Kanister in der Ecke neben der Zeile
	Feinbau.muellsack(k, Vector3(8.75, 0.014, 8.95), 0.3)
	Feinbau.muellsack(k, Vector3(9.35, 0.014, 9.02), 0.26, Color("#3a4a78"))
	for i in 2:
		k.quader(Vector3(8.2 + i * 0.02, 0.014, 8.85 + i * 0.27), Vector3(0.18, 0.3, 0.24), [Color("#d8d0b0"), Color("#c8a83a")][i], 0.03)
		k.walze(Vector3(8.2, 0.31, 8.85 + i * 0.27), 0.026, 0.035, Color("#c4262c"), 8)


# --- Raucherkammer, Instrumente, Klo -------------------------------------------------

static func _raucher(k: Kulisse) -> void:
	decke = 3.0
	_waende(k, "raucher", Color("#2a261e"), 1.2, 1.4)
	for s: String in ["n", "s", "w", "o"]:
		var w := seite(k, "raucher", s)
		for f: Vector2 in w.frei:
			# Gelber Schleier und Brandflecken von ausgedrückten Kippen
			for i in int((f.y - f.x) * 1.6):
				k.schliere(Vector2(_r(k, f.x + 0.1, f.y - 0.1), 2.9), _r(k, 0.04, 0.12), _r(k, 0.5, 1.5), 0.0058, Color("#5a4c30"))
			for i in int((f.y - f.x) * 6):
				var o := Vector2(_r(k, f.x + 0.1, f.y - 0.1), _r(k, 0.5, 1.7))
				k.klecks(o, Vector2(0.014, 0.012), 0.0092, Color("#1e1a16"), 6)
				if i % 3 == 0:
					k.rohr(Vector3(o.x, o.y, 0.006), Vector3(o.x + 0.012, o.y - 0.02, 0.026), 0.005, PAPIER, 5)
			if f.y - f.x > 1.2:
				Feinbau.kritzel(k, Vector2(_r(k, f.x + 0.5, f.y - 0.5), 2.55), 0.7, Feinbau.eine(k, Feinbau.BUNT), 0.0098)
	k.stelle(Vector3.ZERO)
	Feinbau.streu(k, Rect2(11.3, -9.7, 4.4, 4.4), 330, ["kippe", "kippe", "kippe", "korken", "papier"], 0.013)
	Feinbau.streu(k, Rect2(11.4, -9.7, 4.2, 4.2), 16, ["dose", "becher", "scherben", "flasche"], 0.013, [Rect2(12.6, -9.6, 1.8, 3)])
	Feinbau.flaschen(k, Vector3(15.3, 0.012, -5.6), 8, 0.28)
	# Bank: Latten, Schrauben, gerissene Polster
	k.stelle(Vector3(11.42, 0, -7.5), 90)
	for i in 3:
		for z: float in [-0.18, 0.0, 0.18]:
			k.quader(Vector3(-1.0 + i, 0.12, z), Vector3(0.93, 0.04, 0.09), k.schwanke(HOLZ, 0.15), 0.006)
		Feinbau.schrauben(k, Feinbau.ecken(Vector2(-1.0 + i, 0.22), Vector2(0.95, 0.12), 0.03), 0.271, 0.009, ROST)
		for j in 5:
			k.kugel(Vector3(-1.32 + i + j * 0.16, 0.462, 0.0), 0.014, GOLD, 6)
	k.stelle(Vector3.ZERO)
	_ring(k, Vector3(15.2, 0.875, -6.8), 0.4, 0.012, STAHL, Vector3.RIGHT, Vector3.BACK, 18)


## Akustikschaum aus kleinen Pyramiden, ab und zu fehlt eine Platte
static func _schaum(k: Kulisse, a: Vector2, e: Vector2, ton: Color) -> void:
	var g := 0.5
	for i in int((e.x - a.x) / g):
		for j in int((e.y - a.y) / g):
			if k.zufall.randf() < 0.12:
				continue
			var o := a + Vector2(i, j) * g
			var t := k.schwanke(ton, 0.12)
			k.quader(Vector3(o.x + g / 2.0, o.y + 0.006, 0.012), Vector3(g - 0.012, g - 0.012, 0.022), t.darkened(0.2))
			for x in 5:
				for y in 5:
					var p := o + Vector2(0.01 + x * 0.096, 0.01 + y * 0.096)
					var s := Vector3(p.x + 0.048, p.y + 0.048, 0.075)
					var c := [Vector3(p.x, p.y, 0.024), Vector3(p.x, p.y + 0.096, 0.024), Vector3(p.x + 0.096, p.y + 0.096, 0.024), Vector3(p.x + 0.096, p.y, 0.024)]
					for n in 4:
						k.dreieck(c[n], c[(n + 1) % 4], s, [t, t.lightened(0.12), t.darkened(0.08), t.darkened(0.28)][n])


static func _instrumente(k: Kulisse) -> void:
	decke = 3.0
	_waende(k, "instrumente", Color("#241c18"), 1.0, 0.6)
	k.belag = Kulisse.STOFF
	seite(k, "instrumente", "n")
	_schaum(k, Vector2(16.2, 2.2), Vector2(20.8, 2.75), Color("#3c3844"))
	seite(k, "instrumente", "w")
	_schaum(k, Vector2(6.8, 1.9), Vector2(9.8, 2.75), Color("#44363c"))
	seite(k, "instrumente", "o")
	_schaum(k, Vector2(-9.8, 1.9), Vector2(-7.1, 2.75), Color("#44363c"))
	k.belag = -1
	k.stelle(Vector3.ZERO)
	for i in 26:
		Feinbau.zettel(k, Vector3(_r(k, 17.4, 19.4), 0.016 + i * 0.001, _r(k, -9.6, -6.0)), Vector2(0.21, 0.29))
	Feinbau.streu(k, Rect2(17.3, -9.6, 2.2, 4.0), 26, ["korken", "papier", "kippe"], 0.016)
	_korblampe(k, Vector3(18.5, 2.92, -7.4), Color("#ffc890"))
	# Becken und Trommel vor den Bässen
	for i in 3:
		k.drehteil(Vector3(17.62 - i * 0.03, 0.02 + i * 0.012, -6.1), [[0.0, 0.24 - i * 0.03], [0.012, 0.1], [0.04, 0.02]], GOLD.lightened(0.1), 18)
	k.drehteil(Vector3(17.6, 0.02, -5.55), [[0.0, 0.2], [0.02, 0.21], [0.03, 0.2], [0.24, 0.2], [0.25, 0.21], [0.27, 0.2]], Color("#8a2a34"), 18)
	k.drehteil(Vector3(17.6, 0.285, -5.55), [[0.0, 0.195], [0.004, 0.0]], PAPIER, 18)
	for i in 8:
		var w := TAU * i / 8.0
		var o := Vector3(17.6 + cos(w) * 0.212, 0.06, -5.55 + sin(w) * 0.212)
		k.rohr(o, o + Vector3.UP * 0.2, 0.006, STAHL, 5)


static func _klo(k: Kulisse) -> void:
	decke = 2.8
	_waende(k, "klo", Color(0, 0, 0, 0))
	seite(k, "klo", "w")
	for x: float in [-3.7, -2.6]:
		k.rohr(Vector3(x, 0.72, 0.16), Vector3(x, 0.52, 0.16), 0.02, STAHL, 8)
		_ring(k, Vector3(x, 0.5, 0.11), 0.05, 0.018, STAHL, Vector3.BACK, Vector3.UP, 10)
		k.drehteil(Vector3(x, 0.848, 0.22), [[0.0, 0.03], [0.004, 0.03]], DUNKEL, 10)
		for t: float in [-0.12, 0.12]:
			k.drehteil(Vector3(x + t, 0.86, 0.08), [[0.0, 0.02], [0.03, 0.026], [0.045, 0.014]], STAHL.lightened(0.2), 8)
		Feinbau.schrauben(k, Feinbau.ecken(Vector2(x, 1.6), Vector2(0.5, 0.7), 0.03), 0.032, 0.012)
		Feinbau.riss(k, Vector2(x + 0.1, 1.3), 1.2, 0.5, 0.004, 0.036, Color("#5a6a6a"))
		Feinbau.aufkleber(k, Vector2(x - 0.17, 1.85), 0.1, 0.034)
	# Handtrockner, er bläst seit Jahren kalt
	k.quader(Vector3(-3.15, 1.15, 0.09), Vector3(0.28, 0.24, 0.17), Color("#c8ccc8"), 0.04)
	k.drehteil(Vector3(-3.15, 1.1, 0.12), [[0.0, 0.03], [0.05, 0.035]], STAHL, 9)
	seite(k, "klo", "s")
	for i in 3:
		# Papierrollen, zwei leer
		_an(k, Vector3(-22.6 + i * 0.17, 0.95, 0.07), func() -> void:
			k.rohr(Vector3(-0.05, 0, 0), Vector3(0.05, 0, 0), 0.05 if i == 1 else 0.02, PAPIER if i == 1 else Color("#a08058"), 12)
			k.rohr(Vector3(-0.07, 0, 0), Vector3(0.07, 0, 0), 0.007, STAHL, 6))
	k.feld(Vector2(-22.43, 0.8), Vector2(0.1, 0.3), 0.122, PAPIER)
	Feinbau.rohrleitung(k, [Vector3(-24.9, 0.3, 0.05), Vector3(-24.9, 2.6, 0.05), Vector3(-27.6, 2.6, 0.05)], 0.035, ROST)
	seite(k, "klo", "n")
	Feinbau.lueftung(k, Vector2(25.0, 2.3), Vector2(0.5, 0.35))
	for i in 5:
		Feinbau.aufkleber(k, Vector2(_r(k, 24.4, 25.8), _r(k, 1.6, 2.0)), 0.12, 0.009 + i * 0.001)
	k.stelle(Vector3.ZERO)
	Feinbau.strahler(k, Vector3(26.4, 2.7, 2.5), Vector3(27.3, 0.4, 2.5), Color("#ffe0a0"))
	Feinbau.gully(k, Vector3(24.7, 0.014, 4.1), 0, Vector2(0.36, 0.36))
	Feinbau.streu(k, Rect2(22.3, 1.9, 3.7, 2.6), 40, ["papier", "kippe", "zettel", "korken", "kiesel"], 0.016)
	# Zeitungen neben dem Thron, Troddeln an der Kordel
	for i in 9:
		k.quader(Vector3(26.62, 0.306 + i * 0.012, 3.15), Vector3(0.22, 0.01, 0.3), k.schwanke(PAPIER, 0.15), 0.0, _r(k, -9, 9))
	for z: float in [1.95, 3.1]:
		for i in 7:
			var w := TAU * i / 7.0
			k.rohr(Vector3(26.2, 0.84, z), Vector3(26.2 + cos(w) * 0.025, 0.7, z + sin(w) * 0.025), 0.005, GOLD, 4)


# --- Garderobe -------------------------------------------------------------------

static func _garderobe(k: Kulisse) -> void:
	decke = 3.8
	for s: String in ["n", "s", "w", "o"]:
		for f: Vector2 in seite(k, "garderobe", s).frei:
			_tapete(k, f, 1.0, 3.5, Color("#8a5a60"), 0.34)
			for i in int((f.y - f.x) / 0.2):
				k.quader(Vector3(f.x + 0.1 + i * 0.2, decke - 0.2, 0.03), Vector3(0.1, 0.05, 0.05), Color("#5a3a30"), 0.01)
	seite(k, "garderobe", "n")
	for p: Vector2 in [Vector2(13.5, 2.86), Vector2(19.3, 2.62)]:
		_bildlampe(k, p)
	seite(k, "garderobe", "o")
	_bildlampe(k, Vector2(12.5, 2.74))
	seite(k, "garderobe", "s")
	for t: float in [-17.75, -14.2]:
		_bildlampe(k, Vector2(t, 1.72))
	# Schminkspiegel: Fotos im Rahmen, Kabel der Birnen
	k.stelle(Vector3(11.15, 0, 10.5), 90)
	for i in 5:
		var o := Vector2(-1.02 if i % 2 else 1.02, 1.12 + i * 0.2)
		k.feld(o + Vector2(0.03 if i % 2 else -0.03, 0.02), Vector2(0.1, 0.13), 0.085 + i * 0.0004, PAPIER, _r(k, -14, 14))
		k.feld(o + Vector2(0.03 if i % 2 else -0.03, 0.028), Vector2(0.08, 0.085), 0.0866 + i * 0.0004, Feinbau.eine(k, Feinbau.BUNT), 0.0)
	Feinbau.kabel(k, [Vector3(1.12, 1.0, 0.03), Vector3(1.3, 0.7, 0.03), Vector3(1.9, 0.5, 0.03)], 0.01)
	# Auf den Kommoden: Perückenköpfe, Tiegel, Pinsel, Lippenstifte, Sprühdosen
	k.stelle(Vector3(11.44, 0, 10.5), 90)
	for s: float in [-1.0, 1.0]:
		_peruecke(k, Vector3(s * 1.86, 0.8, -0.08), [Color("#e8c45a"), Color("#e85aa0")][int(s > 0)])
	for i in 22:
		var o := Vector3(_r(k, -1.15, 1.15), 0.8, _r(k, -0.16, 0.05))
		var c: Color = Feinbau.eine(k, Feinbau.BUNT)
		match i % 4:
			0: k.drehteil(o, [[0.0, 0.032], [0.024, 0.032], [0.026, 0.034], [0.04, 0.034]], c, 10)
			1:
				k.drehteil(o, [[0.0, 0.011], [0.035, 0.011], [0.036, 0.008], [0.055, 0.008]], GOLD, 7)
				k.drehteil(o + Vector3.UP * 0.055, [[0.0, 0.007], [0.018, 0.003]], Color("#c4262c"), 6)
			2: k.drehteil(o, [[0.0, 0.026], [0.15, 0.026], [0.165, 0.014], [0.19, 0.014]], c, 9)
			3: k.drehteil(o, [[0.0, 0.03], [0.05, 0.034], [0.055, 0.012], [0.07, 0.012], [0.072, 0.022], [0.095, 0.018]], c.lightened(0.25), 8)
	for i in 8:
		var w := i * 0.8
		k.rohr(Vector3(0.9, 0.82, 0.02), Vector3(0.9 + cos(w) * 0.05, 1.0, 0.02 + sin(w) * 0.05), 0.004, HOLZ, 5)
		k.drehteil(Vector3(0.9 + cos(w) * 0.05, 0.995, 0.02 + sin(w) * 0.05), [[0.0, 0.007], [0.02, 0.012], [0.04, 0.002]], DUNKEL, 6)
	k.drehteil(Vector3(0.9, 0.8, 0.02), [[0.0, 0.04], [0.1, 0.045], [0.1, 0.04]], Color("#4a78b8"), 10)
	# Schubladen: Rahmen, Schlüssellöcher, ein Strumpf klemmt
	for s: float in [-1.0, 1.0]:
		for i in 3:
			for t: float in [-0.4, 0.4]:
				Feinbau.schraube(k, Vector2(s * 1.6 + t, 0.215 + i * 0.22), 0.262, 0.008, GOLD.darkened(0.2))
			k.feld(Vector2(s * 1.6, 0.17 + i * 0.22), Vector2(0.008, 0.02), 0.2622, DUNKEL)
	k.aus(Kulisse.STOFF, func() -> void: k.quader(Vector3(1.75, 0.42, 0.275), Vector3(0.09, 0.16, 0.02), Color("#e85aa0"), 0.008, 0))
	# Teppichrand, Flitter, verstreute Schuhe und Zeitschriften
	k.stelle(Vector3.ZERO)
	for i in 190:
		var w := TAU * i / 190.0
		var v := Vector3(cos(w), 0, sin(w))
		Feinbau.blatt(k, Vector3(16, 0.012, 10) + v.rotated(Vector3.UP, 0.006) * 3.3, Vector3(16, 0.012, 10) + v.rotated(Vector3.UP, -0.006) * 3.3, Vector3(16, 0.016, 10) + v * _r(k, 3.36, 3.42), Vector3.UP, GOLD)
	for i in 60:
		var w := TAU * i / 60.0
		k.matte(Vector3(16 + cos(w) * 2.78, 0.0275, 10 + sin(w) * 2.78), Vector2(0.13, 0.13), GOLD.darkened(0.1) if i % 2 else Color("#e8a0b0"), -rad_to_deg(w) + 45)
	Feinbau.streu(k, Rect2(11.7, 5.5, 8.6, 8.8), 90, ["konfetti", "konfetti", "korken", "papier", "zettel"], 0.039)
	for i in 5:
		var o := Vector3(_r(k, 12.4, 13.4), 0.02 + i * 0.006, _r(k, 8.0, 9.0))
		k.quader(o, Vector3(0.21, 0.006, 0.28), Feinbau.eine(k, Feinbau.BUNT), 0.0, _r(k, 0, 180))
	for i in 7:
		_luftschlange(k, Vector3(_r(k, 12, 20), 0.045, _r(k, 6, 14)), Feinbau.eine(k, Feinbau.BUNT))
	# Decke: Rosette um die Discokugel, Haken und Strahler
	k.drehteil(Vector3(16, 3.72, 10), [[0.0, 0.5], [0.03, 0.62], [0.06, 0.62]], Color("#5a3a30"), 24)
	_ring(k, Vector3(16, 3.71, 10), 0.42, 0.022, GOLD, Vector3.RIGHT, Vector3.BACK, 24)
	for i in 16:
		var w := TAU * i / 16.0
		k.kasten(Vector3(16 + cos(w) * 0.55, 3.71, 10 + sin(w) * 0.55), Vector3(0.12, 0.02, 0.05), GOLD.darkened(0.2), Basis(Vector3.UP, -w))
	Feinbau.strahler(k, Vector3(16, 3.62, 7.9), Vector3(16, 0.5, 10.2), Color("#ffd2a8"))
	for z: float in [6.6, 10.0, 13.4]:
		for i in 14:
			k.kasten(Vector3(11.6 + i * 0.68, 3.675, z), Vector3(0.05, 0.02, 0.12), GOLD.darkened(0.35))


static func _peruecke(k: Kulisse, o: Vector3, ton: Color) -> void:
	k.drehteil(o, [[0.0, 0.07], [0.03, 0.07], [0.05, 0.035], [0.12, 0.035], [0.16, 0.06], [0.24, 0.08], [0.31, 0.06], [0.34, 0.0]], Color("#d8cdb8"), 10)
	k.belag = Kulisse.HAAR
	for i in 26:
		var w := PI * 0.25 + i * PI * 1.5 / 25.0 + PI / 2.0
		var v := Vector3(cos(w), 0, sin(w) * -1.0)
		var a := o + Vector3.UP * 0.33
		var b := o + v * 0.1 + Vector3.UP * 0.24
		var c := o + v * _r(k, 0.1, 0.13) + Vector3.UP * _r(k, 0.03, 0.12)
		k.rohr(a, b, 0.022, k.schwanke(ton, 0.2), 5)
		k.rohr(b, c, 0.018, k.schwanke(ton, 0.2).darkened(0.1), 5)
	k.belag = -1


# --- Lager -----------------------------------------------------------------------

static func _lager(k: Kulisse) -> void:
	decke = 6.0
	_waende(k, "lager", Color("#24221c"), 1.4)
	k.stelle(Vector3.ZERO)
	# Trapezblech unter dem Dach
	for i in 32:
		k.kasten(Vector3(29.35 + i * 0.4, 5.96, 0), Vector3(0.2, 0.06, 15.7), Color("#34323a") if i % 2 else Color("#3a3840"))
	for z: float in [-6.2, -2.7, 0.9, 4.5]:
		k.kasten(Vector3(35.5, 5.9, z), Vector3(12.7, 0.02, 0.2), Color("#4a4e58"))
		k.kasten(Vector3(35.5, 5.8, z), Vector3(12.7, 0.2, 0.03), Color("#3e424a"))
		k.kasten(Vector3(35.5, 5.7, z), Vector3(12.7, 0.02, 0.2), Color("#565c66"))
	_pritsche(k, Vector3(29.4, 5.35, 6.2), Vector3(41.6, 5.35, 6.2), 0.4)
	_sprinkler(k, Vector3(29.4, 5.6, -3.4), Vector3(41.6, 5.6, -3.4))
	_sprinkler(k, Vector3(29.4, 5.6, 1.9), Vector3(41.6, 5.6, 1.9))
	for p: Vector2 in [Vector2(33.4, 1.9), Vector2(38.0, -3.2)]:
		_kettenzug(k, Vector3(p.x, 5.7, p.y), 1.7)
	# Hallenstrahler über der Mitte
	k.drehteil(Vector3(35.4, 5.25, -0.8), [[0.0, 0.42], [0.02, 0.42], [0.3, 0.14], [0.45, 0.12], [0.46, 0.0]], Color("#5a6068"), 16)
	_hell(k, func() -> void: k.drehteil(Vector3(35.4, 5.255, -0.8), [[0.0, 0.0], [0.004, 0.38]], Color("#ffe8b8"), 16))
	for i in 8:
		var v := Vector3(cos(TAU * i / 8.0), 0, sin(TAU * i / 8.0))
		k.rohr(Vector3(35.4, 5.2, -0.8) + v * 0.42, Vector3(35.4, 5.12, -0.8), 0.006, STAHL, 4)
	seite(k, "lager", "w")
	_werkzeugwand(k, Vector2(-6.0, 1.75))
	Feinbau.rohrleitung(k, [Vector3(1.4, 0.2, 0.18), Vector3(1.4, 4.9, 0.18), Vector3(7.4, 4.9, 0.18)], 0.06, Color("#54707c"))
	Feinbau.lueftung(k, Vector2(4.2, 4.0), Vector2(1.3, 0.8))
	Feinbau.wandlampe(k, Vector2(-1.35, 3.0), Color("#ffb070"), true, 1.4)
	seite(k, "lager", "o")
	Feinbau.lueftung(k, Vector2(-1.4, 4.6), Vector2(1.3, 0.8))
	Feinbau.kritzel(k, Vector2(-2.6, 2.55), 1.1, Color("#e85aa0"), 0.009)
	Feinbau.schaltkasten(k, Vector2(6.0, 3.0), Vector2(0.8, 1.0))
	Feinbau.kabel(k, [Vector3(6.0, 2.5, 0.16), Vector3(5.2, 2.1, 0.16), Vector3(4.7, 0.3, 0.16)], 0.022)
	for i in 5:
		_haken(k, Vector2(-0.65 + i * 0.22, 1.85))
	# Absperrgurte und Schutzhelme an den Haken
	for i in 2:
		k.drehteil(Vector3(-0.43 + i * 0.44, 1.62, 0.13), [[0.0, 0.14], [0.02, 0.12], [0.1, 0.1], [0.15, 0.04]], [GELB, Color("#c8601c")][i], 12, Basis(Vector3.RIGHT, 0.5))
	seite(k, "lager", "s")
	Feinbau.rohrleitung(k, [Vector3(-41.6, 4.2, 0.18), Vector3(-29.4, 4.2, 0.18)], 0.07, ROST)
	Feinbau.rohrleitung(k, [Vector3(-41.6, 4.0, 0.17), Vector3(-29.4, 4.0, 0.17)], 0.035, STAHL)
	for x: float in [-40.2, -35.0, -30.6]:
		_oberlicht(k, Vector2(x, 5.0))
	Feinbau.plakatrest(k, Vector2(-30.3, 2.4), Vector2(0.9, 1.2), 0.009)
	seite(k, "lager", "n")
	Feinbau.rohrleitung(k, [Vector3(29.4, 5.2, 0.18), Vector3(41.6, 5.2, 0.18)], 0.05, Color("#54707c"))
	Feinbau.schaltkasten(k, Vector2(40.4, 1.5), Vector2(0.6, 0.8))
	Feinbau.kritzel(k, Vector2(35.3, 3.6), 1.2, PAPIER, 0.009)
	# Boden: Kabelbrücke, Bandkreuze, Reifenspuren, Paletten an der Wand
	k.stelle(Vector3.ZERO)
	_kabelbruecke(k, Vector3(31.4, 0.004, 3.55), Vector3(39.4, 0.004, 3.55))
	for s: float in [-0.34, 0.34]:
		var p := Vector3(38 + s, 0.0125, -6.4)
		for i in 26:
			var q := p + Vector3(-0.09 - 0.004 * i, 0, 0.16)
			k.matte((p + q) / 2.0, Vector2(0.09, 0.05), Color("#26221f"), 20)
			k.matte((p + q) / 2.0 + Vector3(0.0, 0, 0.08), Vector2(0.09, 0.04), Color("#2c2824"), -20)
			p = q
	for i in 12:
		_band(k, Vector3(_r(k, 31.8, 39.0), 0.0165, _r(k, -4.0, 2.6)), Feinbau.eine(k, [PAPIER, GELB, Color("#c4262c"), Color("#2f8ab0")]), _r(k, 0, 90), i % 2 == 0)
	Feinbau.streu(k, Rect2(30.8, -6.2, 9.4, 1.0), 50, ["kippe", "korken", "papier", "dose", "kiesel", "zettel"], 0.012)
	Feinbau.streu(k, Rect2(30.8, 2.9, 9.0, 1.0), 50, ["kippe", "korken", "papier", "becher", "kiesel", "scherben"], 0.012)
	Feinbau.streu(k, Rect2(31.0, -5.2, 9.0, 8.0), 90, ["kippe", "korken", "kiesel", "konfetti", "papier"], 0.0125)
	for i in 5:
		_palette(k, Vector3(29.62, i * 0.145, 3.75), 90 + _r(k, -3, 3))
	k.stelle(Vector3.ZERO)
	# Unter dem Steg: Kabel in Schlaufen, eigene Lampen
	for i in 6:
		k.kabel(Vector3(31.0 + i * 1.5, 2.62, -6.6), Vector3(32.5 + i * 1.5, 2.62, -6.6), 0.16, DUNKEL, 0.014)
		k.kabel(Vector3(31.0 + i * 1.5, 2.62, -6.62), Vector3(32.5 + i * 1.5, 2.62, -6.62), 0.24, Color("#c8601c"), 0.01)
	for x: float in [32.3, 35.2, 39.0]:
		_korblampe(k, Vector3(x, 2.58, -7.2), Color("#ffe2a0"))
	for x: float in [31.0, 33.7, 36.6, 40.0]:
		k.quader(Vector3(x, 0, -6.52), Vector3(0.3, 0.02, 0.3), Color("#444a54"), 0.006)
		for e: Vector2 in [Vector2(-0.11, -0.11), Vector2(0.11, -0.11), Vector2(-0.11, 0.11), Vector2(0.11, 0.11)]:
			k.drehteil(Vector3(x + e.x, 0.02, -6.52 + e.y), [[0.0, 0.018], [0.018, 0.016]], STAHL, 6)
		for i in 9:
			k.kasten(Vector3(x, 0.15 + i * 0.14, -6.4585), Vector3(0.12, 0.07, 0.002), GELB)
	# Bolzen am Geländer, Schweißnähte an den Längsträgern
	for i in 32:
		k.drehteil(Vector3(29.6 + i * 0.4, 2.72, -6.42), [[0.0, 0.014], [0.01, 0.012]], STAHL, 6, Basis(Vector3.RIGHT, PI / 2.0))


## Trübes Fenster hoch oben, vergittert, eine Scheibe mit Pappe geflickt
static func _oberlicht(k: Kulisse, m: Vector2) -> void:
	k.quader(Vector3(m.x, m.y - 0.42, 0.02), Vector3(1.9, 0.84, 0.05), Color("#3a3a36"), 0.01)
	for i in 4:
		for j in 2:
			var o := Vector2(m.x - 0.69 + i * 0.46, m.y - 0.19 + j * 0.38)
			if i * 2 + j == 5:
				k.feld(o, Vector2(0.42, 0.34), 0.052, KARTON)
				k.feld(o, Vector2(0.46, 0.04), 0.053, PAPIER, 24)
			else:
				_hell(k, func() -> void: k.feld(o, Vector2(0.42, 0.34), 0.052, [Color("#2a3050"), Color("#343a5c"), Color("#262a48")][(i + j) % 3]))
				k.vieleck(PackedVector2Array([o + Vector2(-0.21, -0.17), o + Vector2(-0.21, -0.06), o + Vector2(0.02, -0.17)]), 0.0535, Color("#4a4638"))
	for i in 9:
		k.rohr(Vector3(m.x - 0.9 + i * 0.225, m.y - 0.42, 0.1), Vector3(m.x - 0.9 + i * 0.225, m.y + 0.42, 0.1), 0.01, STAHL.darkened(0.3), 5)
	for y: float in [-0.3, 0.3]:
		k.rohr(Vector3(m.x - 0.95, m.y + y, 0.1), Vector3(m.x + 0.95, m.y + y, 0.1), 0.012, STAHL.darkened(0.3), 5)
	k.quader(Vector3(m.x, m.y - 0.47, 0.06), Vector3(2.0, 0.04, 0.14), Color("#565248"), 0.01)


## Lochwand mit aufgemalten Umrissen, Schlüsseln, Hämmern, Zangen und Klebeband
static func _werkzeugwand(k: Kulisse, m: Vector2) -> void:
	k.quader(Vector3(m.x, m.y - 0.55, 0.16), Vector3(2.0, 1.1, 0.03), Color("#6a5a3c"), 0.008)
	for i in 24:
		for j in 13:
			k.feld(Vector2(m.x - 0.94 + i * 0.082, m.y - 0.5 + j * 0.082), Vector2(0.01, 0.01), 0.1758, DUNKEL, 45)
	for i in 8:
		# Schraubenschlüssel, der Größe nach
		var x := m.x - 0.88 + i * 0.085
		var l := 0.2 + i * 0.022
		k.quader(Vector3(x, m.y + 0.42 - l, 0.19), Vector3(0.018, l, 0.01), STAHL.lightened(0.1), 0.003)
		_ring(k, Vector3(x, m.y + 0.42 - l, 0.19), 0.018, 0.007, STAHL.lightened(0.1), Vector3.RIGHT, Vector3.UP, 7)
		_ring(k, Vector3(x, m.y + 0.42, 0.19), 0.02, 0.008, STAHL.lightened(0.1), Vector3.RIGHT, Vector3.UP, 6)
	for i in 3:
		var x := m.x + 0.02 + i * 0.2
		k.rohr(Vector3(x, m.y + 0.02, 0.2), Vector3(x, m.y + 0.38, 0.2), 0.015, HOLZ.lightened(0.1), 7)
		k.quader(Vector3(x, m.y + 0.37, 0.2), Vector3(0.14, 0.05, 0.045), DUNKEL.lightened(0.1), 0.01)
	for i in 4:
		var x := m.x + 0.62 + i * 0.09
		for s: float in [-1.0, 1.0]:
			k.rohr(Vector3(x, m.y + 0.32, 0.19), Vector3(x + s * 0.03, m.y + 0.16, 0.19), 0.009, Feinbau.BUNT[i], 6)
			k.rohr(Vector3(x, m.y + 0.32, 0.19), Vector3(x + s * 0.008, m.y + 0.39, 0.19), 0.01, STAHL, 5)
	for i in 7:
		_ring(k, Vector3(m.x - 0.8 + i * 0.17, m.y - 0.15, 0.2), 0.05, 0.022, [DUNKEL, Color("#b8b4a8"), GELB, Color("#c4262c"), Color("#2f5a8a")][i % 5], Vector3.RIGHT, Vector3.UP, 14)
	# Säge und Umriss eines Bohrers, der seit Jahren verliehen ist
	k.vieleck(PackedVector2Array([Vector2(m.x + 0.45, m.y - 0.32), Vector2(m.x + 0.45, m.y - 0.2), Vector2(m.x + 0.9, m.y - 0.27), Vector2(m.x + 0.9, m.y - 0.32)]), 0.185, STAHL.lightened(0.2))
	k.quader(Vector3(m.x + 0.38, m.y - 0.35, 0.185), Vector3(0.14, 0.17, 0.02), HOLZ, 0.01)
	k.feld(Vector2(m.x - 0.45, m.y - 0.37), Vector2(0.24, 0.09), 0.1762, Color("#b8b098"))
	k.feld(Vector2(m.x - 0.52, m.y - 0.44), Vector2(0.07, 0.12), 0.1762, Color("#b8b098"), 10)


static func _palette(k: Kulisse, o: Vector3, dreh: float) -> void:
	k.stelle(o, dreh)
	for i in 6:
		k.quader(Vector3(0, 0.118, -0.35 + i * 0.14), Vector3(1.15, 0.022, 0.1), k.schwanke(HOLZ, 0.16), 0.003)
	for x: float in [-0.52, 0.0, 0.52]:
		for z: float in [-0.33, 0.0, 0.33]:
			k.quader(Vector3(x, 0.02, z), Vector3(0.1, 0.098, 0.1), k.schwanke(HOLZ.darkened(0.15), 0.1))
		k.quader(Vector3(x, 0, 0), Vector3(0.1, 0.02, 0.78), HOLZ.darkened(0.2))


## Überfahrbare Kabelrampe aus Gummi, drei Kanäle, gelbe Deckel
static func _kabelbruecke(k: Kulisse, a: Vector3, b: Vector3) -> void:
	var n := int(a.distance_to(b) / 0.8)
	for i in n:
		var m := a.lerp(b, (i + 0.5) / n)
		k.quader(m, Vector3(0.78, 0.018, 0.42), DUNKEL, 0.012)
		k.quader(m + Vector3.UP * 0.018, Vector3(0.78, 0.018, 0.26), DUNKEL.lightened(0.05), 0.01)
		k.quader(m + Vector3.UP * 0.036, Vector3(0.76, 0.008, 0.18), GELB.darkened(0.1), 0.004)
		for j in 9:
			k.kasten(m + Vector3(-0.32 + j * 0.08, 0.0455, 0), Vector3(0.02, 0.004, 0.14), GELB.darkened(0.3))
			for s: float in [-0.175, 0.175]:
				k.kasten(m + Vector3(-0.32 + j * 0.08, 0.021, s), Vector3(0.02, 0.006, 0.06), DUNKEL.lightened(0.14))


static func _rampe(k: Kulisse) -> void:
	decke = 3.5
	_waende(k, "rampe", Color("#1c1a1c"), 1.0)
	k.stelle(Vector3.ZERO)
	_korblampe(k, Vector3(38, 3.4, -9.6), Color("#ffb878"))
	_pritsche(k, Vector3(36.4, 3.2, -8.5), Vector3(36.4, 3.2, -10.8), 0.24)
	Feinbau.streu(k, Rect2(36.3, -10.4, 3.4, 2.0), 40, ["kippe", "korken", "kiesel", "papier", "dose"], 0.012)
	seite(k, "rampe", "n")
	# Gummipuffer, Rückstrahler, Zurrgurte vor der Ladung
	for s: float in [-1.0, 1.0]:
		k.quader(Vector3(38 + s * 0.7, 0.08, 0.34), Vector3(0.24, 0.2, 0.12), DUNKEL, 0.02)
		Feinbau.schrauben(k, Feinbau.ecken(Vector2(38 + s * 0.7, 0.18), Vector2(0.24, 0.2), 0.04), 0.401, 0.014)
		k.rohr(Vector3(38 - 1.18, 1.2 + s * 0.6, 0.47), Vector3(38 + 1.18, 1.35 + s * 0.6, 0.47), 0.016, Color("#c8601c"), 4)
		k.quader(Vector3(38 + s * 0.3, 1.25 + s * 0.6, 0.47), Vector3(0.12, 0.06, 0.04), STAHL, 0.008)
	for i in 14:
		k.kasten(Vector3(36.75 + i * 0.19, 0.31, 0.296), Vector3(0.09, 0.09, 0.004), Color("#d82020") if i % 2 else PAPIER)
