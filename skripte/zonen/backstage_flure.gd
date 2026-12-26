class_name BackstageFlure
extends BackstageRaum
## Wege im Backstage: Flur mit Nischen, Kreuzung mit Detlefs Kopf, Flur Ost, Kostümgang, Technikgang, Kabelboden.

const ROT := Color("#c4262c")
const BLAU := Color("#3f78c0")
const ROSA := Color("#e85aa0")
const GRUEN := Color("#3f9a5a")


static func _wort(name_: String, i := 0) -> String:
	return Texte.alle(name_)[i].replace(" / ", "\n")


## Alle Leitlinien in einem Netz. An der Kreuzung laufen sie durcheinander, die grüne im Kreis.
static func leitlinien(k: Kulisse) -> void:
	k.streuung = 0.1
	var bahn := func(punkte: Array, ton: Color) -> void: leitlinie(k, punkte, ton)
	bahn.call([Vector2(0.4, -0.35), Vector2(3.4, 0.1), Vector2(5.6, -0.4), Vector2(9.5, -0.5), Vector2(11.6, -0.2), Vector2(14, 0.9), Vector2(15.2, -0.8), Vector2(18.6, 0.6), Vector2(21.5, 0), Vector2(28.7, 0.1), Vector2(33, 0.6), Vector2(39.6, 2.5)], ROT)
	bahn.call([Vector2(0.4, -0.1), Vector2(2.9, 0.6), Vector2(3.9, 0.7), Vector2(4, 2.9), Vector2(5.2, 3.3), Vector2(7.4, 2.9)], GELB)
	bahn.call([Vector2(5.2, 3.3), Vector2(8.8, 3.4), Vector2(11.7, 3.2), Vector2(13.0, 2.4), Vector2(12.6, 0.8), Vector2(14.8, 0.0)], GELB)
	bahn.call([Vector2(0.4, -0.6), Vector2(1, -0.9), Vector2(1, -9.6), Vector2(1.6, -11), Vector2(12, -10.8), Vector2(21.6, -11.2), Vector2(22.8, -11)], BLAU)
	bahn.call([Vector2(0.4, 0.15), Vector2(3.4, 0.35), Vector2(5.6, -0.1), Vector2(9.6, -0.2), Vector2(12.4, -0.9), Vector2(13.6, 1.4), Vector2(15.8, 1.7), Vector2(16, 4.4), Vector2(16, 7), Vector2(16, 12.6)], ROSA)
	# Grün führt nirgendwohin
	var kreis := []
	for i in 18:
		var w := TAU * i / 15.0
		kreis.append(Vector2(16.2 + cos(w) * (2.9 - i * 0.03), 0.4 + sin(w) * (2.5 - i * 0.03)))
	kreis.append(Vector2(19.0, -3.0))
	kreis.append(Vector2(19.7, -4.7))
	bahn.call(kreis, GRUEN)
	# Pfeilspitzen und Wörter
	for p: Array in [[Vector3(20.2, 0.022, 0.15), 90.0, ROT], [Vector3(27.6, 0.022, 0.1), 90.0, ROT], [Vector3(38.9, 0.022, 2.3), 75.0, ROT], [Vector3(4, 0.022, 2.6), 0.0, GELB], [Vector3(1, 0.022, -4.4), 180.0, BLAU], [Vector3(11.0, 0.022, -10.8), 90.0, BLAU], [Vector3(16, 0.022, 6.7), 0.0, ROSA]]:
		var war := k.lage
		k.lage = Transform3D(Basis(Vector3.UP, deg_to_rad(p[1])), p[0])
		k.viereck(Vector3(-0.24, 0, -0.1), Vector3(0, 0, 0.3), Vector3(0, 0, 0.12), Vector3(-0.17, 0, -0.18), p[2])
		k.viereck(Vector3(0, 0, 0.12), Vector3(0, 0, 0.3), Vector3(0.24, 0, -0.1), Vector3(0.17, 0, -0.18), p[2])
		k.lage = war


# --- Flur West -------------------------------------------------------------------

static func flur(k: Kulisse) -> void:
	decke = 3.2
	var unten := Color("#424d58")
	var oben := Color("#6a7078")
	streiche(k, "flur", unten, oben)
	seite(k, "flur", "n")
	k.putzstelle(Vector2(2.3, 2.5), Vector2(0.42, 0.28), oben, ROST)
	k.plakat(Vector2(2.0, 1.75), Vector2(0.55, 0.8), Color("#c8b48a"), Color("#8a2430"), 0, -3)
	k.plakat(Vector2(2.68, 1.6), Vector2(0.45, 0.62), Color("#2a3a5a"), GELB, 2, 4)
	_feuerloescher(k, 5.4)
	_kabelrolle(k, Vector2(7.6, 1.75), 0.24, Color("#c8601c"))
	_kabelrolle(k, Vector2(7.65, 2.45), 0.2, Color("#22222a"))
	schreibe(k, _wort("wand.flur", 5), Vector2(7.6, 1.25), 0.07, PAPIER, -3, "maschine", 0.8)
	_schaltkasten(k, 10.45, 1.3, true)
	for x: float in [5.08, 7.98]:
		k.rohr(Vector3(x, 0.12, 0.05), Vector3(x, 3.15, 0.05), 0.035, ROHR.darkened(0.1), 8)
		for y: float in [0.6, 1.7, 2.8]:
			k.kasten(Vector3(x, y, 0.045), Vector3(0.11, 0.05, 0.09), STAHL.darkened(0.3))
	# Südwand: elf Zettel, elf Handschriften, eine Antwort
	seite(k, "flur", "s")
	k.feld(Vector2(-6.0, 1.72), Vector2(2.3, 1.15), 0.012, Color("#8a6a48"))
	k.rahmen(Vector2(-6.0, 1.72), Vector2(2.3, 1.15), HOLZ, Color("#7a5c40"))
	zettel_mit(k, _wort("wand.flur", 0), Vector2(-6.0, 1.95), Vector2(0.66, 0.34), 2, PAPIER.lightened(0.2))
	var arten := ["maschine", "blase", "schwung", "titel"]
	var farben := [DUNKEL, ROT, Color("#2f5a8a"), Color("#2f6a3a"), Color("#6a2a6a")]
	for i in 11:
		var o := Vector2(-6.95 + (i % 6) * 0.38 + (0.17 if i > 5 else 0.0), 1.42 if i > 5 else 2.12 if i in [0, 1, 4, 5] else 1.62)
		if i in [2, 3]:
			o = Vector2(-6.24 + (i - 2) * 0.48, 1.64)
		zettel_mit(k, _wort("wand.flur", 1 + i % 3), o, Vector2(0.27 + 0.03 * (i % 3), 0.19), k.zufall.randf_range(-11, 11), [PAPIER, Color("#e8e0a0"), Color("#c8dce0"), Color("#e8c8c8")][i % 4], farben[i % 5], arten[i % 4])
	k.plakat(Vector2(-9.2, 1.75), Vector2(0.75, 1.05), Color("#2a2036"), ROSA, 0, 3)
	k.plakat(Vector2(-9.95, 1.6), Vector2(0.5, 0.7), Color("#c8b48a"), Color("#8a2430"), 4, -4)
	k.plakat(Vector2(-10.45, 2.0), Vector2(0.45, 0.6), Color("#a8324a"), GELB, 5, 6)
	k.plakat(Vector2(-1.7, 1.75), Vector2(0.75, 1.05), Color("#e8dcc0"), Color("#2a2036"), 4, 2)
	_kritzel(k, Vector2(-2.75, 1.6), Vector2(0.55, 0.2), Color("#2fd0c8"), 9)
	schreibe(k, _wort("wand.flur", 6), Vector2(-2.7, 2.35), 0.075, PAPIER, 5, "schwung", 1.2)
	k.putzstelle(Vector2(-8.2, 2.7), Vector2(0.6, 0.35), oben, ROST)
	# Stirnwand am Eingang: Tür zum Club mit Lichtspalt
	seite(k, "flur", "w")
	_zarge(k, 0.0, 1.3, 2.3)
	k.quader(Vector3(0, 0.02, 0.012), Vector3(1.22, 2.24, 0.02), Color("#54453e"), 0.006)
	for y: float in [0.35, 1.35]:
		k.quader(Vector3(0, y, 0.026), Vector3(0.9, 0.7, 0.012), Color("#61504a"), 0.004)
	k.rohr(Vector3(-0.45, 1.05, 0.07), Vector3(0.45, 1.05, 0.07), 0.022, STAHL)
	_hell(k, func() -> void:
		k.kasten(Vector3(0, 0.012, 0.03), Vector3(1.2, 0.012, 0.014), Color("#c85aff"))
		k.kasten(Vector3(0, 2.62, 0.04), Vector3(0.46, 0.17, 0.02), Color("#2fbf6a")))
	_flurdecke(k, 0.15, 10.85, [1.5, 5.5, 9.5])
	_betonboden(k, Rect2(0.15, -1.35, 10.7, 2.7), 26)
	_nischen(k)


## Lüftungskanal, Rohre, Kabel und Lampengehäuse unter der Decke
static func _flurdecke(k: Kulisse, von: float, bis: float, lampen: Array) -> void:
	k.stelle(Vector3.ZERO)
	var blech := Color("#878e96")
	var o := decke
	var x := von
	while x < bis - 0.05:
		var e := minf(x + 1.5, bis)
		k.kasten(Vector3((x + e) / 2.0, o - 0.26, 0.82), Vector3(e - x - 0.04, 0.3, 0.46), k.schwanke(blech, 0.08))
		k.kasten(Vector3(x + 0.02, o - 0.26, 0.82), Vector3(0.06, 0.35, 0.51), blech.darkened(0.25))
		x = e
	_rohrzug(k, Vector3(von, o - 0.2, -1.18), Vector3(bis, o - 0.2, -1.18), 0.085, ROHR)
	_rohrzug(k, Vector3(von, o - 0.14, -0.9), Vector3(bis, o - 0.14, -0.9), 0.045, ROST)
	_rohrzug(k, Vector3(von, o - 0.12, -0.68), Vector3(bis, o - 0.12, -0.68), 0.032, Color("#54707c"))
	_kabelbuendel(k, Vector3(von, o - 0.2, -0.4), Vector3(bis, o - 0.2, -0.4))
	for lx: float in lampen:
		k.quader(Vector3(lx, o - 0.13, 0), Vector3(1.34, 0.09, 0.28), Color("#a8acb0"), 0.02)
		for s: float in [-0.64, 0.64]:
			k.quader(Vector3(lx + s, o - 0.22, 0), Vector3(0.07, 0.1, 0.24), Color("#6a6e74"), 0.012)


static func _betonboden(k: Kulisse, f: Rect2, muell_: int) -> void:
	k.stelle(Vector3.ZERO)
	var x := f.position.x + 1.25
	while x < f.end.x:
		k.matte(Vector3(x, 0.002, f.get_center().y), Vector2(0.016, f.size.y), Color("#35353a"))
		x += 1.25
	_boden_dreck(k, f.grow(-0.3), int(f.get_area() / 6.0), int(f.get_area() / 3.0))
	k.stelle(Vector3.ZERO)
	k.muell(Rect2(f.position, Vector2(f.size.x, 0.25)), muell_ / 2)
	k.muell(Rect2(f.position.x, f.end.y - 0.25, f.size.x, 0.25), muell_ / 2)
	_kippen(k, f, muell_ * 2)


## Automat, Windfang und Spinde
static func _nischen(k: Kulisse) -> void:
	decke = 2.5
	streiche(k, "automat", Color("#39434e"), Color("#4e5a68"), 1.0, 0.5)
	k.stelle(Vector3(4.1, 0, -2.45))
	k.quader(Vector3.ZERO, Vector3(1.0, 1.9, 0.75), Color("#2f4a78"), 0.03)
	k.feld(Vector2(-0.12, 1.1), Vector2(0.62, 1.2), 0.378, Color("#101420"))
	for i in 5:
		k.kasten(Vector3(-0.12, 0.62 + i * 0.23, 0.385), Vector3(0.6, 0.015, 0.02), STAHL)
		for j in 5:
			if (i * 5 + j) % 4 != 1:
				k.aus(Kulisse.LACK, func() -> void: k.kasten(Vector3(-0.34 + j * 0.11, 0.69 + i * 0.23, 0.384), Vector3(0.075, 0.12, 0.012), [ROT, GELB, GRUEN, ROSA, BLAU][(i + j) % 5]))
	# Der Schokoriegel hängt seit 2009 schief in der Spirale
	k.kasten(Vector3(-0.01, 0.8, 0.392), Vector3(0.05, 0.15, 0.012), Color("#7a4a2a"), Basis(Vector3.BACK, 0.6))
	_hell(k, func() -> void:
		k.kasten(Vector3(0, 1.8, 0.38), Vector3(0.92, 0.12, 0.012), Color("#8ac0ff"))
		for s: float in [-0.44, 0.2]:
			k.kasten(Vector3(s, 1.1, 0.38), Vector3(0.018, 1.2, 0.01), Color("#a8d8ff"))
		for i in 6:
			k.kasten(Vector3(0.3 + (i % 2) * 0.09, 1.3 - (i / 2) * 0.09, 0.38), Vector3(0.055, 0.055, 0.01), Color("#ffd070") if i != 3 else ROT))
	k.quader(Vector3(-0.1, 0.2, 0.36), Vector3(0.6, 0.24, 0.05), Color("#16161c"), 0.01)
	k.feld(Vector2(0.36, 0.7), Vector2(0.12, 0.2), 0.379, STAHL)
	for i in 5:
		k.feld(Vector2(0.1 + i * 0.05, 0.42 + 0.07 * (i % 2)), Vector2(0.14, 0.01), 0.379, STAHL, 40.0 + i * 13)
	seite(k, "automat", "o")
	_zettel(k, Vector2(-2.3, 1.6), Vector2(0.3, 0.4), 5)
	# Windfang vor dem VIP-Raum
	for s: String in ["n", "w", "o"]:
		var w := seite(k, "windfang", s)
		anstrich(k, w, 0.0, w.hoch, Color("#5a2c46"))
		if s != "n":
			_polster(k, w.a, w.e, 1.65, Color("#7a2444"))
		zargen(k, w, GOLD.darkened(0.3))
	seite(k, "windfang", "n")
	schreibe(k, Texte.alle("schild.vip")[0], Vector2(6.5, 2.37), 0.075, Color("#ffe08a"), 0, "titel", 1.2, 0.08)
	k.stelle(Vector3.ZERO)
	k.matte(Vector3(6.5, 0.008, -2.2), Vector2(1.05, 1.3), Color("#a02848"))
	# Spinde mit der Vermisstenanzeige
	streiche(k, "spinde", Color("#3c423a"), Color("#4a5048"), 1.0, 0.5)
	seite(k, "spinde", "n")
	for i in 4:
		var x := 8.38 + i * 0.41
		k.quader(Vector3(x, 0.06, 0.2), Vector3(0.39, 1.8, 0.4), k.schwanke(Color("#4f6a5e"), 0.1), 0.012)
		k.feld(Vector2(x, 0.97), Vector2(0.33, 1.68), 0.402, k.schwanke(Color("#5a786a"), 0.08))
		for j in 4:
			k.kasten(Vector3(x, 1.6 + j * 0.045, 0.406), Vector3(0.2, 0.014, 0.006), DUNKEL)
		k.kasten(Vector3(x + 0.13, 1.0, 0.42), Vector3(0.025, 0.12, 0.03), STAHL)
	zettel_mit(k, _wort("wand.flur", 4), Vector2(9.22, 1.32), Vector2(0.34, 0.42), -4, PAPIER.lightened(0.2))
	k.stelle(Vector3(8.6, 1.86, -2.62))
	_karton(k, Vector3.ZERO, Vector3(0.5, 0.3, 0.36), 6)
	# Wandtelefon, der Hörer baumelt
	seite(k, "spinde", "o")
	k.quader(Vector3(-2.0, 1.25, 0.05), Vector3(0.2, 0.32, 0.1), Color("#b8262a"), 0.02)
	k.kabel(Vector3(-2.0, 1.25, 0.08), Vector3(-1.86, 0.75, 0.09), 0.12, DUNKEL)
	k.quader(Vector3(-1.86, 0.55, 0.09), Vector3(0.06, 0.22, 0.05), Color("#b8262a"), 0.015)
	k.stelle(Vector3.ZERO)
	decke = 3.2


# --- Kreuzung --------------------------------------------------------------------

static func kreuzung(k: Kulisse) -> void:
	decke = 5.2
	var unten := Color("#3a3440")
	var oben := Color("#5c5662")
	streiche(k, "kreuzung", unten, oben, 1.4, 0.7)
	# Mauerwerk schaut oben durch den Putz
	for s: Array in [["n", 11.6, 14.6], ["n", 17.4, 20.4], ["s", -20.4, -17.2], ["s", -14.2, -11.6], ["w", -4.4, -1.6], ["o", 1.6, 4.6]]:
		seite(k, "kreuzung", s[0])
		k.putzstelle(Vector2((s[1] + s[2]) / 2.0, k.zufall.randf_range(3.3, 4.2)), Vector2(s[2] - s[1], 1.1), oben, ROST)
	# Schilder über den Türen
	for t: Array in [["s", -16.0, 3, ROSA], ["w", -3.2, 4, GELB], ["n", 13.5, 5, PAPIER], ["n", 18.5, 6, PAPIER]]:
		seite(k, "kreuzung", t[0])
		k.quader(Vector3(t[1], 2.42, 0.03), Vector3(1.5, 0.34, 0.05), DUNKEL, 0.012)
		schreibe(k, _wort("wand.kreuzung", t[2]), Vector2(t[1], 2.59), 0.15, t[3], 0, "titel", 1.36, 0.06)
	for s: Array in [["o", 0.0], ["w", 0.0]]:
		seite(k, "kreuzung", s[0])
		for t: float in [-1.0, 1.0]:
			k.quader(Vector3(s[1] + t * 1.3, 0, 0.05), Vector3(0.2, 2.9, 0.1), Color("#2e2a30"), 0.02)
			for i in 11:
				k.feld(Vector2(s[1] + t * 1.3, 0.2 + i * 0.25), Vector2(0.2, 0.12), 0.102, GELB if i % 2 else DUNKEL, 0)
		k.quader(Vector3(s[1], 2.8, 0.05), Vector3(2.8, 0.22, 0.1), Color("#2e2a30"), 0.02)
	seite(k, "kreuzung", "o")
	schreibe(k, Texte.alle("schild.flur")[2], Vector2(0, 3.35), 0.42, Color("#ffe08a"), 0, "titel", 2.4)
	k.vieleck(PackedVector2Array([Vector2(1.5, 3.55), Vector2(1.9, 3.35), Vector2(1.5, 3.15)]), 0.013, Color("#ffe08a"))
	# Nordwand: die grüne Linie klettert hoch und entschuldigt sich
	seite(k, "kreuzung", "n")
	k.feld(Vector2(19.72, 0.5), Vector2(0.09, 1.0), 0.02, GRUEN, 2)
	schreibe(k, _wort("wand.kreuzung", 0), Vector2(19.75, 1.2), 0.17, GRUEN.lightened(0.1), -4, "blase", 1.9)
	zettel_mit(k, _wort("wand.kreuzung", 1), Vector2(15.2, 1.75), Vector2(0.52, 0.66), -3)
	_feuerloescher(k, 12.2)
	_schaltkasten(k, 17.3, 1.4, true)
	schreibe(k, _wort("wand.kreuzung", 2), Vector2(16.0, 2.35), 0.11, Color("#e85048"), 3, "blase", 1.6)
	seite(k, "kreuzung", "s")
	k.plakat(Vector2(-18.2, 1.9), Vector2(1.0, 1.4), Color("#2a2036"), ROSA, 4, 3)
	k.plakat(Vector2(-19.2, 1.75), Vector2(0.7, 0.95), Color("#c8b48a"), Color("#8a2430"), 5, -4)
	_kabelrolle(k, Vector2(-12.3, 2.6), 0.3, Color("#c8601c"))
	_kabelrolle(k, Vector2(-13.0, 2.55), 0.27, Color("#22222a"))
	_kabelrolle(k, Vector2(-13.7, 2.65), 0.3, Color("#24406a"))
	seite(k, "kreuzung", "w")
	k.plakat(Vector2(1.9, 2.3), Vector2(0.8, 1.1), Color("#a8324a"), PAPIER, 2, -3)
	_kritzel(k, Vector2(-2.0, 1.7), Vector2(0.7, 0.2), PAPIER, 10)
	seite(k, "kreuzung", "o")
	k.plakat(Vector2(-1.95, 2.2), Vector2(0.7, 1.0), Color("#2f6a5a"), PAPIER, 3, 4)
	for i in 5:
		_zettel(k, Vector2(-4.4 + i * 0.36, 1.8 + 0.09 * (i % 2)), Vector2(0.26, 0.36), k.zufall.randf_range(-7, 7))
	# Bohlen, hohl und abgetreten
	k.stelle(Vector3.ZERO)
	k.dielen(Rect2(11.15, -4.85, 9.7, 9.7), 0.012, Color("#5e4a34"), 0.32, 2.4)
	for i in 16:
		fleck(k, Vector3(k.zufall.randf_range(11.6, 20.4), 0.016, k.zufall.randf_range(-4.4, 4.4)), k.zufall.randf_range(0.12, 0.4), [Color("#3a2c20"), Color("#4a3826")][i % 2])
	for i in 24:
		k.matte(Vector3(k.zufall.randf_range(12, 20), 0.019, k.zufall.randf_range(-4, 4)), Vector2(k.zufall.randf_range(0.3, 1.1), 0.02), Color("#8a7050"), k.zufall.randf_range(0, 180))
	k.muell(Rect2(11.3, -4.8, 9.4, 0.7), 16, 0.02)
	k.muell(Rect2(11.3, 4.0, 9.4, 0.7), 16, 0.02)
	_kippen(k, Rect2(11.4, -4.6, 9.2, 9.2), 60)
	# Unter der Decke: Traversenkreuz mit Laufkran, Scheinwerfer, Kabel
	k.traverse(Vector3(11.3, 4.75, 0), Vector3(20.7, 4.75, 0), 0.34)
	k.traverse(Vector3(16, 4.75, -4.7), Vector3(16, 4.75, 4.7), 0.34)
	for s: Array in [[12.6, -0.05, 1.5], [14.0, 0.05, -2.0], [18.4, 0.0, 2.2], [19.6, 0.0, -1.6]]:
		k.scheinwerfer(Vector3(s[0], 4.42, s[1]), Vector3(16, 1.5, 0), Color("#5a4a30"), 1.0)
	_rohrzug(k, Vector3(11.3, 4.95, -4.5), Vector3(20.7, 4.95, -4.5), 0.13, Color("#878e96"))
	_rohrzug(k, Vector3(11.3, 4.95, 4.4), Vector3(20.7, 4.95, 4.4), 0.09, ROHR)
	_kabelbuendel(k, Vector3(11.3, 4.9, 2.2), Vector3(20.7, 4.9, 2.2))
	_kabelbuendel(k, Vector3(11.3, 4.9, -2.6), Vector3(20.7, 4.9, -2.6))
	# Kabel vom Boxenstapel quer an der Wand entlang
	for i in 3:
		var v := Vector3(20.7, 0.03, 1.9 - i * 0.08)
		for p: Vector3 in [Vector3(20.5, 0.03, 1.5 - i * 0.08), Vector3(19.6, 0.03, 4.6 - i * 0.07), Vector3(17.4, 0.03, 4.72 - i * 0.07)]:
			k.rohr(v, p, 0.018, [DUNKEL, Color("#c8601c"), Color("#24406a")][i], 4)
			v = p


## Detlefs Kopf aus Pappmaché, 2,5 m hoch, Unterkante auf 0, schaut nach +z. Die Brille leuchtet.
static func kopf(k: Kulisse) -> void:
	var haut := Color("#e0a882")
	var blond := Color("#e8c45a")
	k.belag = Kulisse.PUTZ
	var ringe := []
	for p: Array in [[0.0, 0.34, 0.3, 0.0], [0.12, 0.5, 0.46, 0.06], [0.4, 0.72, 0.74, 0.08], [0.85, 0.86, 0.9, 0.02], [1.3, 0.9, 0.94, 0.0], [1.75, 0.86, 0.9, -0.03], [2.1, 0.66, 0.7, -0.06], [2.3, 0.3, 0.34, -0.06]]:
		var r := []
		for i in 12:
			var w := TAU * (i + 0.5) / 12.0
			r.append(Vector3(cos(w) * p[1], p[0], sin(w) * p[2] + p[3]))
		ringe.append(r)
	k._ringe(Vector3.ZERO, Basis.IDENTITY, ringe, haut)
	# Zeitungsfetzen im Pappmaché
	for i in 34:
		var w := k.zufall.randf() * TAU
		var y := k.zufall.randf_range(0.25, 1.9)
		var r := 0.88 if y > 0.6 and y < 1.8 else 0.7
		k.lage = Transform3D(Basis(Vector3.UP, w), Vector3(sin(w) * r, y, cos(w) * r * 1.03))
		k.feld(Vector2.ZERO, Vector2(k.zufall.randf_range(0.14, 0.3), k.zufall.randf_range(0.1, 0.2)), 0.02, k.schwanke(haut.lerp(PAPIER, k.zufall.randf_range(0.15, 0.5)), 0.08), k.zufall.randf_range(-40, 40))
	k.lage = Transform3D.IDENTITY
	# Nase, Ohren, Kinn
	k.dreieck(Vector3(-0.13, 1.5, 0.9), Vector3(0.0, 0.98, 1.22), Vector3(-0.2, 0.95, 0.9), haut.lightened(0.06))
	k.dreieck(Vector3(0.13, 1.5, 0.9), Vector3(0.2, 0.95, 0.9), Vector3(0.0, 0.98, 1.22), haut.darkened(0.12))
	k.dreieck(Vector3(-0.13, 1.5, 0.9), Vector3(0.13, 1.5, 0.9), Vector3(0.0, 0.98, 1.22), haut.lightened(0.1))
	k.dreieck(Vector3(-0.2, 0.95, 0.9), Vector3(0.0, 0.98, 1.22), Vector3(0.2, 0.95, 0.9), haut.darkened(0.3))
	for s: float in [-1.0, 1.0]:
		k.quader(Vector3(s * 0.92, 1.0, 0.0), Vector3(0.14, 0.42, 0.26), haut.darkened(0.08), 0.05)
	k.quader(Vector3(0, 0.1, 0.62), Vector3(0.46, 0.24, 0.26), haut.lightened(0.04), 0.08)
	# Mund mit Zähnen, einer fehlt
	k.quader(Vector3(0, 0.42, 0.78), Vector3(0.7, 0.26, 0.16), Color("#4a141c"), 0.04)
	for i in 7:
		if i != 4:
			k.quader(Vector3(-0.27 + i * 0.09, 0.53, 0.86), Vector3(0.08, 0.13, 0.05), Color("#f6f4ea"), 0.012)
	# Schnauzer
	for s: float in [-1.0, 1.0]:
		k.rohr(Vector3(0, 0.82, 0.98), Vector3(s * 0.34, 0.76, 0.92), 0.12, Color("#b08030"), 7)
		k.rohr(Vector3(s * 0.34, 0.76, 0.92), Vector3(s * 0.56, 0.48, 0.74), 0.08, Color("#a87628"), 7)
		k.rohr(Vector3(s * 0.56, 0.48, 0.74), Vector3(s * 0.66, 0.6, 0.72), 0.04, Color("#a87628"), 6)
		k.quader(Vector3(s * 0.36, 1.66, 0.84), Vector3(0.44, 0.1, 0.1), blond.darkened(0.35), 0.03, 0)
	# Mähne aus dicken Strähnen
	k.belag = Kulisse.HAAR
	for i in 40:
		# Rundherum, nur vorn vor dem Gesicht nicht
		var w := PI * 0.36 + i * PI * 1.28 / 39.0
		var a := Vector3(sin(w) * 0.8, 1.95 - 0.1 * (i % 3), cos(w) * 0.82 - 0.05)
		var b := a + Vector3(a.x * 0.28, -0.7 - 0.12 * (i % 4), a.z * 0.25)
		var c := b + Vector3(a.x * 0.2, -0.45 - 0.1 * (i % 3), a.z * 0.2)
		var t := k.schwanke(blond, 0.18)
		k.rohr(a, b, 0.15, t, 5)
		k.rohr(b, c, 0.11, t.darkened(0.08), 5)
	for i in 18:
		var w := i * 2.4
		var r := 0.18 + 0.03 * i
		k.rohr(Vector3(cos(w) * r * 0.5, 2.24, sin(w) * r * 0.5 - 0.05), Vector3(cos(w) * (r + 0.24), 2.06 + 0.2 * (1.0 - i / 18.0), sin(w) * (r + 0.24) - 0.05), 0.14, k.schwanke(blond.lightened(0.1), 0.15), 5)
	k.belag = Kulisse.LACK
	# Sonnenbrille mit leuchtenden Gläsern
	for s: float in [-1.0, 1.0]:
		var glas := func(gross: float, z: float, ton: Color) -> void:
			var m := Vector2(s * 0.37, 1.34)
			k.vieleck(PackedVector2Array([m + Vector2(-0.32, 0.2) * gross, m + Vector2(0.32, 0.2) * gross, m + Vector2(0.3, -0.08) * gross, m + Vector2(0.12, -0.24) * gross, m + Vector2(-0.12, -0.24) * gross, m + Vector2(-0.3, -0.08) * gross]), z, ton)
		k.quader(Vector3(s * 0.37, 1.12, 0.92), Vector3(0.66, 0.44, 0.1), Color("#1c1430"), 0.05)
		glas.call(1.06, 1.025, GOLD)
		_hell(k, func() -> void: glas.call(0.88, 1.035, Color("#b060ff") if s < 0 else Color("#ff5ab0")))
		k.rohr(Vector3(s * 0.7, 1.46, 0.95), Vector3(s * 0.95, 1.42, 0.05), 0.035, GOLD, 6)
	k.rohr(Vector3(-0.1, 1.42, 1.02), Vector3(0.1, 1.42, 1.02), 0.04, GOLD, 6)
	# Drahtkorb oben, daran hängt der Haken
	k.belag = Kulisse.METALL
	for i in 4:
		var w := TAU * i / 4.0 + 0.4
		k.rohr(Vector3(cos(w) * 0.4, 2.2, sin(w) * 0.4), Vector3(0, 2.62, 0), 0.018, STAHL, 5)
	_ring(k, Vector3(0, 2.68, 0), 0.07, 0.022, STAHL.lightened(0.1))
	k.belag = -1


## Nach dem Absturz: Schalen, Mähne und Brille liegen in Stücken auf dem Boden
static func kopf_kaputt(k: Kulisse) -> void:
	var haut := Color("#e0a882")
	k.belag = Kulisse.PUTZ
	for i in 26:
		var w := k.zufall.randf() * TAU
		var r := k.zufall.randf_range(0.1, 1.5)
		var o := Vector3(cos(w) * r, 0.02, sin(w) * r)
		var a := k.zufall.randf_range(0.2, 0.55)
		var hoch := k.zufall.randf_range(0.04, 0.2)
		var d := k.zufall.randf() * TAU
		var p := []
		for j in 4:
			p.append(o + Vector3(cos(d + TAU * j / 4.0) * a, 0.0 if j % 2 else hoch, sin(d + TAU * j / 4.0) * a * 0.7))
		var ton := k.schwanke(haut if i % 3 else PAPIER, 0.12)
		k.viereck(p[0], p[1], p[2], p[3], ton)
		k.viereck(p[3], p[2], p[1], p[0], ton.darkened(0.35))
	k.belag = Kulisse.HAAR
	for i in 16:
		var w := i * 1.3
		var o := Vector3(cos(w) * (0.4 + i * 0.05), 0.06, sin(w) * (0.4 + i * 0.05))
		k.rohr(o, o + Vector3(cos(w * 2.0), 0.02, sin(w * 2.0)) * 0.55, 0.07, k.schwanke(Color("#e8c45a"), 0.2), 5)
	k.belag = Kulisse.LACK
	for s: float in [-1.0, 1.0]:
		k.quader(Vector3(0.5 * s + 0.2, 0.05, 0.6), Vector3(0.6, 0.08, 0.42), Color("#1c1430"), 0.03, 20 * s)
		_hell(k, func() -> void: k.matte(Vector3(0.5 * s + 0.2, 0.135, 0.6), Vector2(0.44, 0.28), Color("#6a3a90"), 20 * s))
	k.belag = -1


## Vier Kabeltrommeln auf einem Haufen, 0,9 × 1,3 × 2,4 m
static func trommelstapel(k: Kulisse) -> void:
	for p: Array in [[Vector3(0, 0.42, -0.75), 0.42, "#c8601c"], [Vector3(0.02, 0.42, 0.2), 0.42, "#22222a"], [Vector3(-0.02, 0.36, 0.95), 0.3, "#24406a"], [Vector3(0, 1.02, -0.28), 0.34, "#8a2f34"]]:
		var o: Vector3 = p[0]
		var r: float = p[1]
		for s: float in [-1.0, 1.0]:
			k.drehteil(o + Vector3(s * 0.3, 0, 0), [[-0.025, r], [0.025, r]], k.schwanke(HOLZ, 0.1), 14, Basis(Vector3.BACK, PI / 2.0))
			k.drehteil(o + Vector3(s * 0.34, 0, 0), [[-0.01, r * 0.3], [0.01, r * 0.3]], STAHL, 10, Basis(Vector3.BACK, PI / 2.0))
		for i in 7:
			_ring(k, o + Vector3(-0.24 + i * 0.08, 0, 0), r * 0.72, 0.042, k.schwanke(Color(p[2]), 0.14), Vector3.UP, Vector3.BACK, 12)
	k.kabel(Vector3(0.1, 0.8, -0.5), Vector3(0.38, 0.03, 0.5), 0.1, Color("#c8601c"), 0.02)


## Holgers Stehpult mit Funkgerät, Kaffee und Plänen, 0,8 × 1,2 × 1,6 m, vorn ist -x
static func stehpult(k: Kulisse) -> void:
	k.stelle(Vector3.ZERO, -90)
	for x: float in [-0.7, 0.7]:
		k.quader(Vector3(x, 0, 0), Vector3(0.06, 1.05, 0.6), CASE, 0.01)
	k.quader(Vector3(0, 0.25, -0.05), Vector3(1.4, 0.04, 0.5), HOLZ.darkened(0.2))
	k.quader(Vector3(0, 1.05, 0), Vector3(1.6, 0.05, 0.8), HOLZ, 0.012)
	_case(k, Vector3(-0.3, 0.29, -0.05), Vector3(0.7, 0.5, 0.45))
	_karton(k, Vector3(0.42, 0.29, -0.05), Vector3(0.45, 0.4, 0.4), 4, true)
	for i in 9:
		k.quader(Vector3(k.zufall.randf_range(-0.55, 0.5), 1.1 + i * 0.002, k.zufall.randf_range(-0.2, 0.2)), Vector3(0.21, 0.002, 0.3), k.schwanke(PAPIER, 0.08), 0.0, k.zufall.randf_range(-40, 40))
	for i in 5:
		k.walze(Vector3(0.62 - i * 0.09, 1.1, -0.28 + 0.05 * (i % 2)), 0.035, 0.09, [PAPIER, ROT, DUNKEL][i % 3], 8, 0.04)
	k.quader(Vector3(-0.62, 1.1, 0.1), Vector3(0.07, 0.17, 0.05), DUNKEL, 0.012)
	k.rohr(Vector3(-0.6, 1.27, 0.1), Vector3(-0.6, 1.42, 0.1), 0.006, DUNKEL, 4)
	k.quader(Vector3(0.05, 1.1, -0.34), Vector3(0.5, 0.34, 0.03), Color("#3a3f4a"), 0.01)
	_hell(k, func() -> void: k.feld(Vector2(0.05, 1.28), Vector2(0.44, 0.27), -0.322, Color("#3a7a6a")))
	k.stelle(Vector3.ZERO)


## Boxenturm, vorn ist -x
static func boxenstapel(k: Kulisse, g: Vector3) -> void:
	k.stelle(Vector3.ZERO, -90)
	for i in 2:
		var x := -g.z / 4.0 + i * g.z / 2.0
		k.box(Vector3(x, 0, 0), Vector3(g.z / 2.0 - 0.04, 1.2, g.x), Color("#2a2832"), [ROSA, GELB][i], 2)
		k.box(Vector3(x + 0.03, 1.21, 0), Vector3(g.z / 2.0 - 0.1, 0.95, g.x - 0.06), Color("#33303c"), [GELB, ROSA][i], 1)
	k.becher(Vector3(-0.4, 2.16, 0.1))
	k.stelle(Vector3.ZERO)


## Winde an der Wand, Mitte unten auf 0,9 m Höhe. Rot und beschriftet, damit jeder hintritt.
static func winde(k: Kulisse) -> void:
	k.quader(Vector3(0, 0, 0.06), Vector3(0.6, 0.62, 0.12), Color("#5a5e66"), 0.02)
	k.drehteil(Vector3(0, 0.32, 0.12), [[0.0, 0.2], [0.05, 0.22], [0.09, 0.12], [0.2, 0.12], [0.24, 0.22], [0.28, 0.2]], ROT, 12, Basis(Vector3.RIGHT, PI / 2.0))
	for i in 5:
		_ring(k, Vector3(0, 0.32, 0.22 + i * 0.022), 0.135, 0.012, STAHL)
	k.rohr(Vector3(0, 0.32, 0.4), Vector3(0.24, 0.5, 0.42), 0.02, STAHL, 6)
	k.rohr(Vector3(0.24, 0.5, 0.42), Vector3(0.24, 0.5, 0.56), 0.028, Color("#1c1c22"), 7)
	for i in 6:
		k.feld(Vector2(-0.25 + i * 0.1, 0.04), Vector2(0.06, 0.05), 0.125, GELB if i % 2 else DUNKEL)


# --- Flur Ost und Kostümgang ----------------------------------------------------

static func flur_ost(k: Kulisse) -> void:
	decke = 3.2
	streiche(k, "flur_ost", Color("#4e3638"), Color("#6a5450"))
	seite(k, "flur_ost", "n")
	for i in 4:
		schreibe(k, _wort("wand.flur_ost", i), Vector2(22.4 + i * 1.75, 1.95 + 0.12 * (i % 2)), 0.15, [PAPIER, Color("#e8a090"), PAPIER, GELB][i], [-3, 4, -6, 2][i], ["blase", "maschine", "schwung", "blase"][i], 1.6)
		k.vieleck(PackedVector2Array([Vector2(22.9 + i * 1.75, 1.75), Vector2(23.15 + i * 1.75, 1.67), Vector2(22.9 + i * 1.75, 1.59)]), 0.013, PAPIER)
	_schaltkasten(k, 28.4, 1.2)
	seite(k, "flur_ost", "s")
	k.plakat(Vector2(-25.4, 1.75), Vector2(0.8, 1.1), Color("#2a2036"), ROSA, 0, 3)
	k.plakat(Vector2(-26.4, 1.65), Vector2(0.6, 0.85), Color("#c8b48a"), Color("#8a2430"), 1, -4)
	_feuerloescher(k, -27.4)
	_kabelrolle(k, Vector2(-28.2, 1.8), 0.27, Color("#c8601c"))
	_flurdecke(k, 21.15, 28.85, [23.0, 27.0])
	_betonboden(k, Rect2(21.15, -1.35, 7.7, 2.7), 18)
	# Roter Schein unter der Lagertür
	_hell(k, func() -> void: k.kasten(Vector3(28.84, 0.012, 0), Vector3(0.02, 0.014, 1.7), Color("#ffb070")))
	for z: float in [-1.0, 1.0]:
		_warnband(k, Vector3(26.8, 0.012, z), Vector3(28.8, 0.012, z))


## Bühnenjacken nach Jahren sortiert, sie werden immer weiter
static func kostuem(k: Kulisse) -> void:
	decke = 2.8
	streiche(k, "kostuem", Color("#3c2030"), Color("#5a3c4c"), 0.9, 0.3)
	k.stelle(Vector3.ZERO)
	k.matte(Vector3(25, 0.012, 7), Vector2(7.6, 1.2), Color("#6a2438"))
	k.matte(Vector3(25, 0.017, 7), Vector2(7.5, 0.9), Color("#7a3048"))
	k.rohr(Vector3(21.4, 1.95, 7.62), Vector3(28.6, 1.95, 7.62), 0.025, STAHL, 8)
	for x: float in [21.4, 23.8, 26.2, 28.6]:
		k.rohr(Vector3(x, 1.95, 7.62), Vector3(x, decke, 7.62), 0.012, STAHL, 5)
	var toene := [Color("#c9a040"), ROT, Color("#2f8ab0"), Color("#7a3ab0"), Color("#b8bcc8"), ROSA]
	for i in 34:
		var x := 21.6 + i * 0.205
		var weit := 0.75 + 0.55 * i / 33.0
		_jacke(k, Vector3(x, 1.86, 7.62), toene[i % 6], weit)
	seite(k, "kostuem", "s")
	for i in 8:
		var x := -21.9 - i * 0.9
		k.quader(Vector3(x, 2.06, 0.28), Vector3(0.3, 0.13, 0.02), PAPIER)
		schreibe(k, _wort("wand.kostuem", i), Vector2(x, 2.125), 0.085, DUNKEL, 0, "maschine", 0.28, 0.292)
	# Gegenüber hat der Schneider jedes Jahr nachgemessen
	seite(k, "kostuem", "n")
	for i in 8:
		var x := 24.1 + i * 0.56 if i < 4 else 24.6 + i * 0.56
		if absf(x - 26.5) < 0.75:
			continue
		var dick := 0.085 + 0.017 * i
		var c := Color("#e8c890")
		k.klecks(Vector2(x, 1.62), Vector2(0.06, 0.075), 0.015, c, 8)
		k.vieleck(PackedVector2Array([Vector2(x - 0.1, 1.5), Vector2(x + 0.1, 1.5), Vector2(x + dick, 1.12), Vector2(x + 0.07, 0.95), Vector2(x + 0.09, 0.5), Vector2(x - 0.09, 0.5), Vector2(x - 0.07, 0.95), Vector2(x - dick, 1.12)]), 0.016, c)
		k.feld(Vector2(x, 1.12), Vector2(dick * 2.0 + 0.1, 0.014), 0.019, ROT)
	# Schuhe unter den Jacken, Hutschachteln gegenüber
	k.stelle(Vector3.ZERO)
	for i in 16:
		for z: float in [7.5, 7.66]:
			k.quader(Vector3(21.7 + i * 0.44, 0.02, z), Vector3(0.11, 0.09, 0.28), [Color("#e8e2d4"), DUNKEL, GOLD, ROT][i % 4], 0.035)
	for p: Array in [[22.4, 0.0, 0.19, 0.22, "#c0306a"], [22.42, 0.22, 0.17, 0.2, "#d8a830"], [23.0, 0.0, 0.17, 0.3, "#2f6a7a"], [28.3, 0.0, 0.18, 0.24, "#7a3ab0"], [24.9, 0.0, 0.16, 0.26, "#b8bcc8"]]:
		k.walze(Vector3(p[0], p[1], 6.36), p[2], p[3], Color(p[4]), 12)
		k.walze(Vector3(p[0], p[1] + p[3] - 0.05, 6.36), p[2] + 0.012, 0.055, Color(p[4]).darkened(0.25), 12)
	_rohrzug(k, Vector3(21.2, 2.62, 6.35), Vector3(28.8, 2.62, 6.35), 0.07, ROHR)


## Jacke auf dem Bügel, seitlich auf der Stange. weit 1 ist Größe L.
static func _jacke(k: Kulisse, ort: Vector3, ton: Color, weit := 1.0) -> void:
	var war := k.lage
	k.lage = war * Transform3D(Basis(Vector3.UP, k.zufall.randf_range(-0.15, 0.15)), ort)
	var t := k.schwanke(ton, 0.14)
	var b := 0.24 * weit
	var ringe := []
	for p: Array in [[-1.0, b * 0.95, 0.05 * weit], [-0.55, b * 1.05, 0.055 * weit], [-0.16, b * 1.12, 0.05], [0.0, b * 0.3, 0.03]]:
		ringe.append([Vector3(-p[2], p[0], -p[1]), Vector3(p[2], p[0], -p[1]), Vector3(p[2], p[0], p[1]), Vector3(-p[2], p[0], p[1])])
	k._ringe(Vector3.ZERO, Basis.IDENTITY, ringe, t)
	for s: float in [-1.0, 1.0]:
		k.quader(Vector3(0, -0.75, s * b * 1.12), Vector3(0.09, 0.62, 0.1), t.darkened(0.12), 0.03)
		for i in 5:
			k.kasten(Vector3(s * 0.058 * weit, -0.3 - i * 0.14, b * 0.1), Vector3(0.008, 0.03, 0.03), t.lightened(0.55))
	_ring(k, Vector3(0, 0.07, 0), 0.035, 0.006, STAHL, Vector3.RIGHT, Vector3.UP, 8)
	k.lage = war


# --- Technikgang und Kabelboden --------------------------------------------------

## Gitterrost: Querstäbe über einem dunklen Schacht mit Rohren
static func _rost(k: Kulisse, f: Rect2, y := 0.0) -> void:
	k.stelle(Vector3.ZERO)
	k.aus(Kulisse.METALL, func() -> void:
		var laengs := f.size.x > f.size.y
		var n := int((f.size.x if laengs else f.size.y) / 0.11)
		for i in n:
			var t := (i + 0.5) / n
			var m := Vector3(f.position.x + f.size.x * (t if laengs else 0.5), y + 0.012, f.position.y + f.size.y * (0.5 if laengs else t))
			k.matte(m, Vector2(0.045, f.size.y) if laengs else Vector2(f.size.x, 0.045), Color("#6a7078"))
		for i in 4:
			var t := 0.08 + i * 0.28
			var m := Vector3(f.get_center().x if laengs else f.position.x + f.size.x * t, y + 0.016, f.position.y + f.size.y * t if laengs else f.get_center().y)
			k.matte(m, Vector2(f.size.x, 0.035) if laengs else Vector2(0.035, f.size.y), Color("#8a9098")))


static func _gangwand(k: Kulisse, raum: String) -> void:
	streiche(k, raum, Color("#2c333e"), Color("#444c58"), 0.9, 0.4)
	# Stahlrahmen alle 2,2 m
	for s: String in ["n", "s", "w", "o"]:
		var w := seite(k, raum, s)
		for f: Vector2 in w.frei:
			if f.y - f.x < 2.5:
				continue
			var x := f.x + 1.1
			while x < f.y - 0.3:
				k.quader(Vector3(x, 0, 0.05), Vector3(0.12, w.hoch, 0.1), Color("#565c66"), 0.01)
				for y: float in [0.3, 1.5, 2.6]:
					k.schraube(Vector2(x, y), 0.102, 0.018, false)
				x += 2.2


static func gang_west(k: Kulisse) -> void:
	decke = 3.0
	_gangwand(k, "gang_west")
	_rost(k, Rect2(0.15, -10, 1.7, 8.35))
	seite(k, "gang_west", "o")
	schreibe(k, _wort("wand.gang", 3), Vector2(-3.4, 1.75), 0.1, PAPIER, -2, "blase", 1.9)
	zettel_mit(k, _wort("wand.gang", 1), Vector2(-6.4, 1.6), Vector2(0.6, 0.72), 3)
	for i in 3:
		_kabelrolle(k, Vector2(-8.0 - i * 0.55, 1.8), 0.22, [Color("#22222a"), Color("#c8601c"), Color("#24406a")][i])
	seite(k, "gang_west", "w")
	_schaltkasten(k, 4.6, 1.3, true)
	_schaltkasten(k, 5.6, 1.3)
	# Alte Kulisse aus einem Musikvideo, sie lehnt hier seit Jahren
	_strandkulisse(k, 7.75)
	for i in 5:
		k.quader(Vector3(2.4 + i * 0.3, 0.02, 0.1 + i * 0.03), Vector3(0.1, 2.3 - 0.14 * (i % 3), 0.05), k.schwanke(HOLZ, 0.15), 0.006, (i % 3 - 1) * 2.0)
	k.stelle(Vector3.ZERO)
	for i in 3:
		_rohrzug(k, Vector3(0.35 + i * 0.2, 2.75 - i * 0.05, -1.7), Vector3(0.35 + i * 0.2, 2.75 - i * 0.05, -11.8), 0.07 - i * 0.015, [ROHR, ROST, Color("#54707c")][i])
	_punktlichter(k, [Vector3(1.8, 2.3, -3), Vector3(1.8, 2.3, -6), Vector3(1.8, 2.3, -9)])


static func gang_nord(k: Kulisse) -> void:
	decke = 3.0
	_gangwand(k, "gang_nord")
	_rost(k, Rect2(0.15, -11.85, 21.85, 1.7))
	seite(k, "gang_nord", "s")
	# Strichliste neben der Tür der Raucher
	schreibe(k, _wort("wand.gang", 0), Vector2(-7.4, 2.0), 0.17, PAPIER, 1, "blase", 2.6)
	for i in 48:
		var x := -6.4 - (i % 24) * 0.075 - (i % 24) / 5 * 0.06
		k.feld(Vector2(x, 1.6 - 0.24 * (i / 24)), Vector2(0.012, 0.16), 0.012, PAPIER, k.zufall.randf_range(-8, 8))
	seite(k, "gang_nord", "n")
	for x: float in [4.4, 15.4]:
		_schaltkasten(k, x, 1.3, x > 10.0)
	_feuerloescher(k, 11.0)
	# Verflossene Tourneen, je älter, desto mehr fehlt davon
	for i in 5:
		k.plakat(Vector2(5.5 + i * 0.95, 1.62 + 0.05 * (i % 2)), Vector2(0.78, 1.1), [Color("#e83a9a"), Color("#c8b48a"), Color("#2f8ab0"), Color("#d8a830"), Color("#5a3a80")][i], [GELB, Color("#8a2430"), PAPIER, DUNKEL, ROSA][i], i, [-2, 1, -1, 3, -3][i])
	_dartscheibe(k, Vector2(13.1, 1.72))
	for i in 3:
		_ventil(k, Vector2(2.7 + i * 0.5, 1.1 + 0.22 * (i % 2)), [ROT, GELB, ROT][i])
	# Leiter, quer an die Wand gehängt
	for y: float in [0.42, 0.78]:
		k.quader(Vector3(17.9, y, 0.12), Vector3(3.2, 0.05, 0.03), STAHL.lightened(0.1), 0.006)
	for i in 9:
		k.quader(Vector3(16.5 + i * 0.35, 0.42, 0.12), Vector3(0.035, 0.4, 0.025), STAHL)
	for i in 6:
		_zettel(k, Vector2(17.0 + i * 0.4, 1.6 + 0.1 * (i % 2)), Vector2(0.24, 0.33), k.zufall.randf_range(-8, 8))
	schreibe(k, _wort("wand.gang", 2), Vector2(20.6, 2.35), 0.15, GELB, 0, "titel", 1.9)
	# Lüftungsgitter in die Instrumentenkammer
	seite(k, "gang_nord", "s")
	k.quader(Vector3(-18.5, 1.3, 0.02), Vector3(1.4, 0.7, 0.04), STAHL.darkened(0.3), 0.01)
	k.feld(Vector2(-18.5, 1.65), Vector2(1.28, 0.58), 0.043, Color("#3a2c1c"))
	for i in 8:
		k.kasten(Vector3(-18.5, 1.4 + i * 0.072, 0.052), Vector3(1.28, 0.025, 0.012), DUNKEL)
	k.stelle(Vector3.ZERO)
	for i in 4:
		_rohrzug(k, Vector3(2.0, 2.75 - (i % 2) * 0.12, -11.65 + i * 0.2), Vector3(22.0, 2.75 - (i % 2) * 0.12, -11.65 + i * 0.2), 0.08 - i * 0.012, [ROHR, ROST, Color("#54707c"), Color("#878e96")][i])
	_kabelbuendel(k, Vector3(2.0, 2.7, -10.6), Vector3(22.0, 2.7, -10.6))
	_punktlichter(k, [Vector3(3, 2.3, -11.8), Vector3(7, 2.3, -11.8), Vector3(11, 2.3, -11.8), Vector3(15, 2.3, -11.8), Vector3(19, 2.3, -11.8)])
	# Kleinkram auf halber Strecke
	_case(k, Vector3(7.6, 0, -11.6), Vector3(1.0, 0.5, 0.42))
	k.stelle(Vector3.ZERO)
	_karton(k, Vector3(19.4, 0, -11.62), Vector3(0.5, 0.36, 0.36), 8, true)
	_bierkiste(k, Vector3(18.7, 0, -11.62), false)
	_kippen(k, Rect2(12.2, -11.8, 3, 1.5), 50)


## Pappstrand mit Sonnenuntergang und Palmen, 2,6 m breit, lehnt in Wandlage
static func _strandkulisse(k: Kulisse, x: float) -> void:
	var war := k.lage
	k.lage = war * Transform3D(Basis(Vector3.RIGHT, deg_to_rad(-5)), Vector3(x, 0.02, 0.24))
	k.quader(Vector3(0, 0, -0.02), Vector3(2.6, 2.1, 0.03), HOLZ.darkened(0.2))
	var toene := [Color("#5a2a80"), Color("#a83a88"), Color("#e8604a"), Color("#f0a040")]
	for i in 4:
		k.feld(Vector2(0, 1.88 - i * 0.32), Vector2(2.56, 0.34), 0.004 + i * 0.0006, toene[i])
	var sonne := PackedVector2Array()
	for i in 13:
		sonne.append(Vector2(0.3 + cos(PI * i / 12.0) * 0.42, 0.78 + sin(PI * i / 12.0) * 0.42))
	k.vieleck(sonne, 0.0085, Color("#ffe08a"))
	k.feld(Vector2(0, 0.6), Vector2(2.56, 0.36), 0.0095, Color("#2a5a8a"))
	for i in 9:
		k.feld(Vector2(0.3 + k.zufall.randf_range(-0.3, 0.3), 0.74 - i * 0.034), Vector2(k.zufall.randf_range(0.15, 0.5), 0.014), 0.0105, Color("#f0b060"))
	k.feld(Vector2(0, 0.22), Vector2(2.56, 0.42), 0.0115, Color("#e0c088"))
	for p: Array in [[-0.85, 1.55, 0.12], [0.98, 1.3, -0.1]]:
		var fuss := Vector2(p[0], 0.25)
		var kopf_ := Vector2(p[0] + p[2], p[1])
		k.vieleck(PackedVector2Array([fuss + Vector2(-0.05, 0), kopf_ + Vector2(-0.025, 0), kopf_ + Vector2(0.025, 0), fuss + Vector2(0.05, 0)]), 0.013, Color("#4a2c20"))
		for i in 7:
			var w := PI * (0.02 + i * 0.16)
			var ab := Vector2(cos(w), sin(w) * 0.6)
			var spitze := kopf_ + ab * 0.52 + Vector2(0, -0.2)
			k.vieleck(PackedVector2Array([kopf_, kopf_ + ab * 0.28 + Vector2(0, 0.07), spitze, kopf_ + ab * 0.26 + Vector2(0, -0.04)]), 0.0145 + i * 0.0003, Color("#1f4a34").lightened(0.03 * (i % 3)))
	schreibe(k, _wort("wand.gang", 4), Vector2(-0.1, 0.36), 0.2, Color("#c4262c"), 2, "titel", 1.5, 0.0145)
	k.feld(Vector2(-0.1, 0.26), Vector2(0.95, 0.03), 0.0165, DUNKEL, 4)
	schreibe(k, _wort("wand.gang", 5), Vector2(0.62, 0.17), 0.13, DUNKEL, -4, "blase", 1.2, 0.0145)
	k.lage = war


## Dartscheibe mit Holgers Gesicht, sein Bart hat die meisten Löcher
static func _dartscheibe(k: Kulisse, ort: Vector2) -> void:
	for i in 4:
		k.klecks(ort, Vector2.ONE * (0.34 - i * 0.075), 0.02 + i * 0.002, [DUNKEL, Color("#c4262c"), PAPIER, Color("#2f6a4a")][i], 18)
	k.klecks(ort + Vector2(0, 0.02), Vector2(0.13, 0.17), 0.03, Color("#c89070"), 9)
	k.klecks(ort + Vector2(0, -0.09), Vector2(0.12, 0.09), 0.032, Color("#4a3424"), 7)
	for s: float in [-1.0, 1.0]:
		k.feld(ort + Vector2(s * 0.05, 0.06), Vector2(0.03, 0.016), 0.034, DUNKEL, s * -18)
	for p: Vector2 in [Vector2(0.03, -0.07), Vector2(-0.04, -0.1), Vector2(0.02, -0.12), Vector2(-0.22, 0.05), Vector2(0.45, 0.24)]:
		var a := Vector3(ort.x + p.x, ort.y + p.y, 0.02)
		k.rohr(a, a + Vector3(0.01, 0.03, 0.12), 0.006, STAHL, 4)
		k.quader(a + Vector3(0.012, 0.01, 0.14), Vector3(0.03, 0.05, 0.05), [GELB, ROSA, GRUEN][int(absf(p.x * 100)) % 3], 0.004)
	k.feld(ort + Vector2(0.62, -0.05), Vector2(0.3, 0.42), 0.014, PAPIER, 3)
	for i in 7:
		k.feld(ort + Vector2(0.62, 0.1 - i * 0.05), Vector2(0.2 - 0.02 * (i % 3), 0.012), 0.017, DUNKEL, 3)


static func _ventil(k: Kulisse, ort: Vector2, ton: Color) -> void:
	k.rohr(Vector3(ort.x, 0.0, 0.1), Vector3(ort.x, 2.6, 0.1), 0.045, ROHR, 7)
	k.quader(Vector3(ort.x, ort.y - 0.08, 0.1), Vector3(0.14, 0.16, 0.14), STAHL, 0.02)
	k.rohr(Vector3(ort.x, ort.y, 0.16), Vector3(ort.x, ort.y, 0.28), 0.016, STAHL, 5)
	_ring(k, Vector3(ort.x, ort.y, 0.28), 0.11, 0.016, ton)
	for i in 3:
		var w := TAU * i / 3.0
		k.rohr(Vector3(ort.x, ort.y, 0.28), Vector3(ort.x + cos(w) * 0.11, ort.y + sin(w) * 0.11, 0.28), 0.009, ton, 4)


static func _punktlichter(k: Kulisse, orte: Array) -> void:
	k.stelle(Vector3.ZERO)
	for o: Vector3 in orte:
		k.quader(o + Vector3(0, -0.07, 0), Vector3(0.14, 0.14, 0.14), DUNKEL, 0.02)
		_hell(k, func() -> void: k.kugel(o, 0.075, Color("#5aa0ff"), 8))


static func gang_treppe(k: Kulisse) -> void:
	decke = 5.4
	_gangwand(k, "gang_treppe")
	_rost(k, Rect2(22, -11.85, 1.0, 1.7))
	k.stelle(Vector3.ZERO)
	# Riffelblech auf den Stufen und Handläufe
	var stufen := 16
	for i in stufen:
		var y := 2.8 * (i + 1.0) / stufen
		var x := 23.0 + 5.0 * (i + 0.5) / stufen
		k.kasten(Vector3(x - 0.15, y - 0.03, -11), Vector3(0.02, 0.06, 1.68), GELB if i in [0, 15] else Color("#7a8088"))
		for j in 5:
			k.kasten(Vector3(x + 0.02, y + 0.004, -11.6 + j * 0.3), Vector3(0.16, 0.006, 0.03), STAHL.darkened(0.2), Basis(Vector3.UP, 0.6 if j % 2 else -0.6))
	for z: float in [-11.78, -10.22]:
		k.rohr(Vector3(23, 0.95, z), Vector3(28, 3.75, z), 0.025, GELB.darkened(0.15), 7)
		for i in 5:
			var x := 23.4 + i * 1.1
			k.rohr(Vector3(x, 0.95 + (x - 23) * 0.56, z), Vector3(x, (x - 23) * 0.56, z), 0.016, GELB.darkened(0.2), 5)
	_rost(k, Rect2(28, -11.85, 2.85, 1.7), 2.8)
	seite(k, "gang_treppe", "o")
	k.plakat(Vector2(-11.0, 4.3), Vector2(0.8, 1.1), Color("#2a2036"), GELB, 5, -3)
	k.stelle(Vector3.ZERO)
	_rohrzug(k, Vector3(22.1, 5.15, -11.6), Vector3(30.8, 5.15, -11.6), 0.1, ROHR)
	_kabelbuendel(k, Vector3(22.1, 5.1, -10.6), Vector3(30.8, 5.1, -10.6))
	_punktlichter(k, [Vector3(24, 3.0, -11.8), Vector3(27, 4.3, -11.8), Vector3(29.6, 4.9, -11.8)])


## Nest eines Roadies aus Vorhangstoff, Boden auf 2,8 m
static func kabelboden(k: Kulisse) -> void:
	decke = 2.6
	streiche(k, "kabelboden", Color("#3c2c36"), Color("#54404a"), 0.9, 0.3)
	k.stelle(Vector3(0, 2.8, 0))
	k.dielen(Rect2(29.15, -9.85, 1.7, 1.7), 0.012, Color("#5a4632"), 0.24, 1.2)
	k.aus(Kulisse.STOFF, func() -> void:
		for i in 12:
			var w := TAU * i / 12.0
			k.quader(Vector3(30.36 + cos(w) * 0.38, 0.01, -9.3 + sin(w) * 0.34), Vector3(0.34, 0.16, 0.24), k.schwanke(Color("#7a2030"), 0.15), 0.06, -rad_to_deg(w))
		k.quader(Vector3(30.36, 0.01, -9.3), Vector3(0.75, 0.07, 0.6), Color("#8a2a3a"), 0.03))
	# Kissen mit Holgers Gesicht
	_kissen(k, Vector3(30.55, 0.1, -9.42), Color("#d8c8b0"), 20, 0.5)
	k.stelle(Vector3(30.5, 3.1, -9.16), 12, -25)
	k.feld(Vector2(0, 0), Vector2(0.24, 0.24), 0.0, Color("#e8b898"))
	for x: float in [-0.05, 0.05]:
		k.feld(Vector2(x, 0.03), Vector2(0.035, 0.03), 0.004, DUNKEL)
	k.feld(Vector2(0, 0.075), Vector2(0.16, 0.02), 0.004, Color("#6a4a2e"))
	k.feld(Vector2(0, -0.06), Vector2(0.1, 0.02), 0.004, Color("#8a2a2a"))
	seite(k, "kabelboden", "o")
	k.lichterkette(Vector3(-9.8, 2.1, 0.06), Vector3(-8.2, 2.1, 0.06), 0.16, [Color("#ffd24a"), Color("#ff8a5a")], 0.2)
	for i in 3:
		k.plakat(Vector2(-9.5 + i * 0.45, 1.45 + 0.1 * (i % 2)), Vector2(0.34, 0.46), [Color("#c8b48a"), Color("#2a3a5a"), Color("#a8324a")][i], PAPIER, i + 2, -4 + 5 * i)
	k.stelle(Vector3(0, 2.8, 0))


## Türblatt, x von der Angel aus, beide Seiten
static func tuer(k: Kulisse, art: String, breite: float, hoch: float) -> void:
	if art == "holz":
		BackstageRaum.tuerblatt(k, breite, hoch)
		return
	for s: float in [-1.0, 1.0]:
		k.stelle(Vector3(breite / 2.0, 0, s * 0.06), 0 if s > 0 else 180)
		match art:
			"blech":
				k.quader(Vector3(0, 0.02, 0.006), Vector3(breite - 0.02, hoch - 0.04, 0.012), Color("#46564e"), 0.003)
				for i in int(hoch / 0.24):
					k.kasten(Vector3(0, 0.2 + i * 0.24, 0.016), Vector3(breite - 0.12, 0.03, 0.012), Color("#56685e"))
				for i in 7:
					k.feld(Vector2(-breite / 2.0 + (i + 0.5) * breite / 7.0, 0.09), Vector2(breite / 14.0, 0.16), 0.024, GELB if i % 2 else DUNKEL, 20)
				k.rohr(Vector3(-breite * 0.36, 1.05, 0.09), Vector3(breite * 0.36, 1.05, 0.09), 0.022, STAHL)
				k.feld(Vector2(0, 1.62), Vector2(0.4, 0.3), 0.025, PAPIER, -5)
				for i in 3:
					k.feld(Vector2(0, 1.7 - i * 0.07), Vector2(0.28 - i * 0.05, 0.02), 0.028, DUNKEL, -5)
			"polster":
				_polster(k, -breite / 2.0 + 0.04, breite / 2.0 - 0.04, hoch - 0.1, Color("#8a2450"))
			"vorhang":
				k.belag = Kulisse.STOFF
				for i in 9:
					k.rohr(Vector3(-breite / 2.0 + 0.07 + i * breite / 9.0, 0.02, 0.0), Vector3(-breite / 2.0 + 0.09 + i * breite / 9.2, hoch - 0.03, 0.0), 0.075, k.schwanke(Color("#7a2444"), 0.14), 6)
				k.belag = -1
				k.quader(Vector3(0, hoch - 0.08, 0.02), Vector3(breite, 0.07, 0.08), GOLD.darkened(0.2), 0.01)
			"schwing":
				k.quader(Vector3(0, 0.02, 0.006), Vector3(breite - 0.02, hoch - 0.04, 0.012), Color("#8a9298"), 0.003)
				k.quader(Vector3(0, 0.02, 0.016), Vector3(breite - 0.06, 0.4, 0.01), Color("#6a7278"), 0.003)
				k.drehteil(Vector3(0, 1.55, 0.012), [[0.0, 0.2], [0.02, 0.2]], DUNKEL, 14, Basis(Vector3.RIGHT, PI / 2.0))
				k.aus(Kulisse.GLAS, func() -> void: k.drehteil(Vector3(0, 1.55, 0.02), [[0.0, 0.165], [0.016, 0.165]], Color("#c8b880"), 14, Basis(Vector3.RIGHT, PI / 2.0)))
				k.klecks(Vector2(0.24, 1.1), Vector2(0.09, 0.12), 0.02, Color("#a86a3a"), 8)
			"schrank":
				var holz := Color("#7a5a38")
				for t: float in [-1.0, 1.0]:
					k.quader(Vector3(t * breite * 0.25, 0.06, 0.006), Vector3(breite * 0.48, hoch - 0.12, 0.02), holz, 0.008)
					for y: float in [0.2, 1.2]:
						k.quader(Vector3(t * breite * 0.25, y, 0.026), Vector3(breite * 0.36, 0.84, 0.014), holz.lightened(0.1), 0.01)
					k.kugel(Vector3(t * 0.07, 1.05, 0.05), 0.03, GOLD, 8)
	k.stelle(Vector3.ZERO)
