class_name Viertel
extends RefCounted
## Alles rund um den Vorplatz: Straße mit Häuserzeile im Süden, Park im Osten, Lieferhof im Westen,
## dazu die Einzelheiten an der Fassade des Clubs. Begehbar sind x -34 bis 34 und z bis 28.

const RAND := 34.0
const HAUSKANTE := 28.0
const ASPHALT := Color("#26262e")
const GEHWEG := Color("#55555f")
const STRICH := Color("#c8c4b8")

## Häuser mit eigenen Stufen für die Ferne, je Modell nur einmal gerechnet
static var _haeusernetze := {}

var bau: Bau


func _init(bau_: Bau) -> void:
	bau = bau_


func baue() -> void:
	PlatzFein.lade()
	_boden()
	_grenzen()
	_haeuser()
	_strasse()
	_park()
	_lieferhof()
	_fassade()
	_vorplatz()
	_licht()


func _boden() -> void:
	bau.boden(Vector2(-RAND, 16), Vector2(RAND, HAUSKANTE), GEHWEG)
	bau.boden(Vector2(20, -16), Vector2(RAND, 16), Color("#28402e"))
	bau.boden(Vector2(-RAND, -4), Vector2(-20, 16), Color("#3a3838"))
	bau.flaeche(Vector2(-46, 18.5), Vector2(46, 25.5), ASPHALT)
	for z: float in [18.5, 25.5]:
		bau.zone.add_child(Bau.klotz(Vector3(0, 0, z), Vector3(92, 0.05, 0.22), Color("#8a8a92")))


func _grenzen() -> void:
	# Bauzaun mit zwei Lücken zur Straße, die Mauer am Parkplatz bleibt
	for s: Array in [[-20.0, -11.0], [-7.5, -0.5]]:
		bau.sperre(Vector3((s[0] + s[1]) / 2.0, 0, 16), Vector3(s[1] - s[0], 3.0, 0.3))
	bau.wand(Vector2(5, 16), Vector2(20, 16), 2.2, Color("#8a8a90"))
	var zaun := []
	for s: Array in [[-20.0, 3], [-7.5, 2]]:
		for i in s[1]:
			zaun.append([Vector3(s[0] + 1.5 + i * 3.0, 0, 16), 0.0, 1.5])
	# Park: Zaun an drei Seiten, Tor zur Straße
	for i in 4:
		zaun.append([Vector3(21.5 + i * 1.5 if i < 2 else 29.5 + (i - 2) * 3.0, 0, 16), 0.0, 1.5])
	for i in 11:
		zaun.append([Vector3(RAND, 0, -14.5 + i * 3.0), 90.0, 1.5])
	bau.reihe("gitterzaun", zaun)
	PlatzFein.reihe(bau.zone, "gitterzaun", zaun, 26.0)
	bau.sperre(Vector3(22.25, 0, 16), Vector3(4.5, 3, 0.3))
	bau.sperre(Vector3(31.0, 0, 16), Vector3(6.0, 3, 0.3))
	bau.sperre(Vector3(RAND, 0, 6), Vector3(0.3, 4, 44))
	bau.sperre(Vector3(-RAND, 0, 12), Vector3(0.3, 4, 32))
	bau.sperre(Vector3(0, 0, HAUSKANTE + 0.15), Vector3(RAND * 2.0, 8, 0.3))
	# Park und Lieferhof nach Norden
	bau.wand(Vector2(20, -16), Vector2(RAND, -16), 7.0, Color("#5c3c3a"))
	bau.wand(Vector2(-RAND, -4), Vector2(-20, -4), 6.0, Color("#54504e"))
	var bretter := []
	for i in 7:
		bretter.append([Vector3(-RAND + 0.05, 0, -2.6 + i * 2.7), 90.0, 1.5])
	for x: float in [-32.65, -30.0]:
		bretter.append([Vector3(x, 0, 16), 0.0, 1.5])
	bretter.append([Vector3(-22.0, 0, 16), 0.0, 1.5])
	bau.reihe("bretterzaun", bretter)
	PlatzFein.reihe(bau.zone, "bretterzaun", bretter, 24.0)
	bau.sperre(Vector3(-31.35, 0, 16), Vector3(5.3, 3, 0.3))
	bau.sperre(Vector3(-21.7, 0, 16), Vector3(3.4, 3, 0.3))
	# An beiden Enden ist die Straße gesperrt
	for x: float in [-RAND + 1.0, RAND - 1.0]:
		var hell := []
		var sperren := []
		for i in 4:
			bau.moebel("betonsperre", Vector3(x, 0, 19.4 + i * 1.75), 90.0, 0.85)
			sperren.append([Vector3(x, 0, 19.4 + i * 1.75), 90.0, 0.85])
			hell.append([Vector3(x, 0.72, 19.4 + i * 1.75), 0.0, 0.7])
		bau.reihe("warnlicht", hell)
		PlatzFein.reihe(bau.zone, "betonsperre", sperren, 22.0)


func _haeuser() -> void:
	var zeile := [["haus_vier", 5.6], ["haus_schild", 5.0], ["haus_schmal", 2.6], ["haus_breit", 15.7], ["haus_balkon", 5.0], ["haus_hoch", 5.0], ["haus_mitte", 5.6],
			["haus_vier_rot", 5.6], ["haus_schmal", 2.6], ["haus_schild", 5.0], ["haus_balkon", 5.0], ["haus_vier", 5.6]]
	var x := -RAND - 0.6
	for h: Array in zeile:
		_haus(h[0], Vector3(x + h[1] / 2.0, 0, HAUSKANTE), 180.0)
		x += h[1] + 0.05
	# Abschluss der Straße an beiden Enden, dahinter die Nachbarschaft
	for h: Array in [["haus_breit", Vector3(-46, 0, 22), 90.0], ["haus_breit", Vector3(46, 0, 22), -90.0],
			["haus_mitte", Vector3(-RAND, 0, 1), 90.0], ["haus_hoch", Vector3(-RAND, 0, 6.6), 90.0], ["haus_vier_rot", Vector3(-RAND, 0, 12.2), 90.0],
			["haus_balkon", Vector3(RAND, 0, -12), -90.0], ["haus_vier", Vector3(RAND, 0, -6.4), -90.0], ["haus_schild", Vector3(RAND, 0, -0.8), -90.0],
			["haus_mitte", Vector3(RAND, 0, 4.8), -90.0], ["haus_hoch", Vector3(RAND, 0, 10.4), -90.0]]:
		_haus(h[0], h[1], h[2])


## Vom Platz aus sind Fensterrahmen und Gesimse nur ein paar Bildpunkte groß. Die gröberen Netze stecken schon im Modell,
## Godot nähme sie von selbst aber erst ab 300 m.
static func _mit_stufen(name_: String, netz: ArrayMesh) -> ArrayMesh:
	if not _haeusernetze.has(name_):
		_haeusernetze[name_] = Netzstufen.kopiere(netz, Callable(), func(liste: Array, voll: int) -> Dictionary: return Netzstufen.waehle(liste, voll, [22.0, 48.0], [0.5, 0.25]))
	return _haeusernetze[name_]


## ort ist die Mitte der Vorderkante am Boden
func _haus(name_: String, ort: Vector3, dreh: float) -> void:
	var n: MeshInstance3D = bau.netz(name_, ort, dreh)
	n.mesh = _mit_stufen(name_, n.mesh)
	var vorn := Basis(Vector3.UP, deg_to_rad(dreh)) * Vector3.BACK
	n.position -= vorn * (n.mesh.get_aabb().size.z / 2.0 + 0.1)
	n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	PlatzFein.haenge_an(n, name_ if name_ != "haus_vier_rot" else "haus_vier", 30.0)


func _strasse() -> void:
	for i in 23:
		bau.flaeche(Vector2(-45 + i * 4.0, 21.92), Vector2(-43 + i * 4.0, 22.08), STRICH, 0.0, 0.004)
	for i in 7:
		bau.flaeche(Vector2(0.4, 18.9 + i * 0.95), Vector2(4.4, 19.4 + i * 0.95), STRICH, 0.0, 0.006)
	bau.moebel("bus", Vector3(-12.5, 0, 20.1)).add_child(Strassenmoebel.autoteile("bus"))
	bau.moebel("auto_taxi", Vector3(-5.0, 0, 24.3), 90.0).add_child(Strassenmoebel.autoteile("auto_taxi"))
	bau.moebel("auto_flach", Vector3(14.2, 0, 24.3), 90.0).add_child(Strassenmoebel.autoteile("auto_flach"))
	bau.moebel("lieferwagen", Vector3(21.5, 0, 24.2), -90.0).add_child(Strassenmoebel.autoteile("lieferwagen"))
	bau.moebel("auto_rot", Vector3(-19.5, 0, 24.3), 90.0).add_child(Strassenmoebel.autoteile("auto_rot"))
	bau.moebel("auto_silber", Vector3(-26.0, 0, 19.8), -90.0).add_child(Strassenmoebel.autoteile("auto_silber"))
	_baugrube()
	for o: Vector3 in [Vector3(6.2, 0, 17.6), Vector3(-9.2, 0, 26.6)]:
		PlatzFein.haenge_an(bau.moebel("hydrant", o), "hydrant", 16.0)
	for o: Vector3 in [Vector3(6.6, 0, 26.1), Vector3(24.6, 0, 26.1), Vector3(-16.4, 0, 26.1)]:
		PlatzFein.haenge_an(bau.moebel("halteverbot", o, 90.0), "halteverbot", 16.0)
	PlatzFein.haenge_an(bau.moebel("bank", Vector3(-3.5, 0, 27.4), 180.0), "bank", 24.0)
	PlatzFein.haenge_an(bau.moebel("bank", Vector3(17.5, 0, 27.4), 180.0), "bank", 24.0)
	var toepfe := []
	for x: float in [-29.5, -21.2, -7.4, 1.6, 12.0, 27.0]:
		bau.sperre(Vector3(x, 0, 27.5), Vector3(1.3, 0.6, 0.9))
		toepfe.append([Vector3(x, 0, 27.5), 180.0])
	bau.reihe("blumenkasten", toepfe)
	PlatzFein.reihe(bau.zone, "blumenkasten", toepfe, 20.0)
	var huetchen := []
	for p: Vector2 in [Vector2(-31.6, 20.2), Vector2(-31.2, 22.0), Vector2(-31.7, 24.1), Vector2(31.4, 19.6), Vector2(31.0, 21.8), Vector2(31.6, 24.0), Vector2(17.6, 23.2), Vector2(18.0, 25.0)]:
		huetchen.append([Vector3(p.x, 0, p.y), p.x * 40.0])
	bau.reihe("huetchen", huetchen)
	_tonne("tonne_strasse_1", Vector3(-1.0, 0, 27.4))
	_tonne("tonne_strasse_2", Vector3(23.6, 0, 17.4))
	_rad("fahrrad_strasse", Vector3(10.4, 0, 17.0), 80.0)
	_kram()


## Kleine Geschichten auf der Straße, damit keine Fläche über 5 × 5 m leer bleibt
func _kram() -> void:
	bau.sperre(Vector3(29.4, 0, 20.6), Vector3(1.1, 0.8, 2.3))
	bau.sperre(Vector3(27.05, 0, 20.7), Vector3(0.5, 0.95, 0.7))
	_stelle(Strassenkram.wohnzimmer(), Vector3(28.3, 0, 20.6))
	bau.licht(Vector3(29.4, 1.6, 19.4), Color("#ffc88a"), 1.8, 5.0)
	bau.licht(Vector3(27.5, 0.8, 20.7), Color("#8fb6d8"), 0.8, 2.6)
	bau.ding("pizzaroller", Vector3(15.0, 0, 19.7), Vector3(1.0, 0.75, 1.8), int(Werte.zahl("welt", "tritte.tisch")), "metall_kippt").mit(Strassenkram.pizzaroller())
	bau.sperre(Vector3(20.9, 0, 20.6), Vector3(1.3, 1.05, 1.3))
	_stelle(Strassenkram.schacht(), Vector3(20.9, 0, 20.6))
	bau.licht(Vector3(20.9, 0.5, 20.6), Color("#e0a040"), 0.8, 2.4)
	bau.sperre(Vector3(-27.0, 0, 24.0), Vector3(2.7, 0.9, 1.2))
	_stelle(Strassenkram.verschenken(), Vector3(-27.0, 0, 24.0), 180.0)
	bau.tafel(Texte.alle("schild.verschenken")[0], Vector3(-27.983, 1.17, 23.935), 168, 0.052, Color("#2a211c"), Color("#d8c8a0"), "papier", 0.42)
	bau.sperre(Vector3(-12.6, 0, 26.7), Vector3(0.95, 2.4, 0.95))
	_stelle(Strassenkram.telefonzelle(), Vector3(-12.6, 0, 26.7))
	bau.licht(Vector3(-12.6, 1.9, 26.4), Color("#d8f0c0"), 1.0, 3.2)
	bau.tafel(Texte.alle("schild.telefon")[0], Vector3(-12.6, 2.25, 26.18), 180, 0.075, Color("#2a211c"), Color("#d8a82a"), "blech", 0.86)
	bau.sperre(Vector3(2.4, 0, 20.95), Vector3(1.2, 1.1, 0.95))
	bau.sperre(Vector3(2.4, 0, 23.05), Vector3(1.2, 0.8, 0.95))
	_stelle(Strassenkram.verkehrsinsel(), Vector3(2.4, 0, 22.0))
	bau.sperre(Vector3(-20.5, 0, 19.9), Vector3(1.6, 0.8, 1.4))
	_stelle(Strassenkram.leihroller(), Vector3(-20.5, 0, 19.9))
	bau.ding("einkaufswagen_strasse", Vector3(-2.9, 0, 19.6), Vector3(0.9, 0.6, 0.9), 1, "metall_kippt").mit(Platzmoebel.einkaufswagen(true))
	# Der Poller in der Einfahrt hat Marias Wagen kennengelernt
	bau.sperre(Vector3(2.3, 0, 16.2), Vector3(0.24, 0.9, 0.24))
	_stelle(Platzmoebel.poller(17.0), Vector3(2.3, 0, 16.2))


func _stelle(n: Node3D, ort: Vector3, dreh := 0.0) -> void:
	n.position = ort
	n.rotation_degrees.y = dreh
	bau.zone.add_child(n)


## Schranken an drei Seiten, von Süden kommt man ans Zelt
func _baugrube() -> void:
	var m := Vector3(8, 0, 22.5)
	bau.sperre(m + Vector3(0, 0, -1.3), Vector3(4.0, 1.0, 0.2))
	bau.sperre(m + Vector3(1.0, 0, 0.1), Vector3(2.0, 1.0, 2.6))
	bau.sperre(m + Vector3(-1.05, 0, -0.1), Vector3(1.6, 1.4, 1.9))
	var n := Platzmoebel.baugrube()
	n.position = m
	bau.zone.add_child(n)
	bau.licht(m + Vector3(-1.0, 1.0, 0.9), Color("#ffb020"), 1.4, 4.0)
	bau.tafel(Texte.alle("schild.baugrube")[0], m + Vector3(0.95, 1.2, 1.36), 0, 0.13, Color("#2a211c"), Color("#e8c23a"), "blech", 1.7)


func _park() -> void:
	var kies := Color("#8a7a5c")
	bau.flaeche(Vector2(20, -0.9), Vector2(28.6, 2.9), kies)
	bau.flaeche(Vector2(25.0, 2.9), Vector2(28.6, 16), kies)
	bau.flaeche(Vector2(25.0, -12), Vector2(28.6, -0.9), kies)
	for p: Array in [["baum", 21.2, 4.6], ["baum_eiche", 31.4, 12.6], ["baum", 31.6, 5.4], ["baum_eiche", 22.2, -5.2], ["baum", 31.2, -3.4], ["baum_eiche", 31.0, -11.6], ["baum", 22.6, -13.2], ["baum_eiche", 22.4, 13.4]]:
		var gross := 1.0 + 0.12 * sin(p[1] * 3.0 + p[2])
		var b := Strassenmoebel.baum(int(p[1] + p[2]) % 3)
		b.position = Vector3(p[1], 0, p[2])
		b.rotation_degrees.y = p[2] * 50.0
		b.scale = Vector3.ONE * gross
		bau.zone.add_child(b)
		bau.sperre(Vector3(p[1], 0, p[2]), Vector3(0.6, 3.0, 0.6))
	var buesche := []
	var breite := []
	for i in 14:
		(buesche if i % 2 else breite).append([Vector3(33.0, 0, -14.6 + i * 2.2), i * 77.0, 1.0 + 0.2 * sin(i * 2.0)])
	for i in 6:
		(buesche if i % 2 else breite).append([Vector3(20.9 + i * 0.75, 0, -15.1), i * 50.0])
		(breite if i % 2 else buesche).append([Vector3(20.9, 0, 8.4 + i * 1.1), i * 63.0])
	bau.reihe("busch", buesche)
	bau.reihe("busch_breit", breite)
	PlatzFein.reihe(bau.zone, "busch", buesche)
	PlatzFein.reihe(bau.zone, "busch_breit", breite)
	for p: Array in [[21.5, 7.2, 90.0], [30.9, 9.0, -90.0], [24.2, -7.4, 90.0], [24.2, -3.0, 90.0]]:
		PlatzFein.haenge_an(bau.moebel("bank", Vector3(p[0], 0, p[1]), p[2]), "bank", 24.0)
	# Rundes Beet am Ende des Wegs
	bau.sperre(Vector3(27, 0, -13.4), Vector3(3.2, 0.9, 1.8))
	var beet := Platzmoebel.hanfbeet()
	beet.position = Vector3(27, 0, -13.4)
	bau.zone.add_child(beet)
	bau.tafel(Texte.alle("schild.beet")[0], Vector3(28.12, 0.95, -12.415), 0, 0.12, Color("#2a211c"), Color("#b08a56"), "pappe", 1.4)
	_tonne("tonne_park", Vector3(21.5, 0, 3.4))
	bau.ding("kugelgrill", Vector3(28.9, 0, -10.2), Vector3(0.62, 0.9, 0.62), 1, "metall_kippt").mit(Strassenkram.kugelgrill())
	bau.licht(Vector3(28.9, 1.1, -10.2), Color("#ff8a3a"), 1.0, 3.0)
	_rad("fahrrad_park", Vector3(29.5, 0, 14.2), 20.0)


func _lieferhof() -> void:
	bau.moebel("muellwagen", Vector3(-32.55, 0, 9.4), 0.0).add_child(Strassenmoebel.autoteile("muellwagen"))
	bau.moebel("lieferwagen", Vector3(-29.2, 0, 1.05), 0.0).add_child(Strassenmoebel.autoteile("lieferwagen"))
	bau.moebel("container", Vector3(-21.2, 0, 4.0), -90.0, 1.1)
	bau.moebel("container", Vector3(-21.2, 0, 14.4), -90.0, 1.1)
	var paletten := []
	for p: Array in [[-32.8, 13.6, 4], [-31.2, 13.9, 2], [-21.0, 5.9, 3]]:
		bau.sperre(Vector3(p[0], 0, p[1]), Vector3(1.2, 0.18 * p[2], 1.2))
		for i in p[2]:
			paletten.append([Vector3(p[0], 0.18 * i, p[1]), i * 7.0 + p[0]])
	bau.reihe("palette", paletten)
	PlatzFein.reihe(bau.zone, "palette", paletten, 18.0)
	var kartons := []
	for p: Array in [[-32.8, 0.72, 13.6], [-32.6, 1.25, 13.7], [-21.0, 0.54, 5.8]]:
		kartons.append([Vector3(p[0], p[1], p[2]), p[0] * 31.0])
	bau.reihe("karton", kartons)
	var saecke := []
	for p: Vector2 in [Vector2(-25.4, 2.5), Vector2(-24.9, 2.9), Vector2(-26.4, -0.7), Vector2(-26.5, 0.1), Vector2(-20.7, 2.7)]:
		saecke.append([Vector3(p.x, 0, p.y), p.x * 90.0, 1.2])
	PlatzFein.reihe(bau.zone, "sack", saecke, 40.0)
	bau.stapel("lieferhof_kisten", Vector3(-29.6, 0, 13.6), Vector3(1.2, 1.4, 1.2))
	bau.stapel("lieferhof_kisten_2", Vector3(-26.6, 0, 3.0), Vector3(1.0, 1.0, 1.0), Color("#6a5236"))
	_tonne("tonne_hof", Vector3(-20.9, 0, 7.4))


## Der Club bekommt Fenster, Sockel, Gesims, Rohre und Klimakästen
## Das Clubgebäude mit allen Schäden, dazu Klimakästen und Licht von unten
func _fassade() -> void:
	bau.zone.add_child(Clubhaus.neu())
	for x: float in [-16.6, -9.6, 11.9, 16.6]:
		_klima(Vector3(x, 3.6, -15.5), 0.0)
	bau.strahler(Vector3(-6, 0.6, -9.0), Vector3(-3, 11, -15.5), Color("#b06cff"), 5.0, 38.0, 22.0)
	bau.strahler(Vector3(13, 0.6, -8.0), Vector3(8, 13.5, -16.0), Color("#ff9a5a"), 5.0, 36.0, 24.0)


## Kleinkram auf dem alten Vorplatz und im Hinterhof
func _vorplatz() -> void:
	# Stellplätze. Gullys, Flicken und Pfützen liegen in PlatzKulisse
	for x: float in [7.2, 10.9, 13.2, 16.9]:
		bau.flaeche(Vector2(x, 2.8), Vector2(x + 0.12, 9.4), STRICH)
	PlatzFein.reihe(bau.zone, "sack", [[Vector3(-15.2, 0, -11.9), 30.0, 1.2], [Vector3(-14.8, 0, -11.3), 110.0, 1.0], [Vector3(-19.2, 0, -12.6), 70.0, 1.3], [Vector3(16.0, 0, -3.0), 20.0]], 40.0)
	PlatzFein.reihe(bau.zone, "karton", [[Vector3(-13.4, 0, -12.9), 20.0], [Vector3(-18.8, 0, -14.8), 60.0, 1.2]], 30.0)
	bau.reihe("palette", [[Vector3(-19.0, 0, -14.6), 5.0], [Vector3(-13.0, 0, -9.0), 88.0, 0.9]])
	for z: float in [-8.6, -12.4]:
		_klima(Vector3(-19.6, 2.6, z), 90.0)
	bau.zone.add_child(Bau.klotz(Vector3(-19.75, 0, -7.4), Vector3(0.14, 5.0, 0.14), Color("#7a4a34")))
	PlatzFein.haenge_an(bau.moebel("blumenkasten", Vector3(1.9, 0, -14.9)), "blumenkasten", 20.0)
	PlatzFein.haenge_an(bau.moebel("blumenkasten", Vector3(10.4, 0, -14.9)), "blumenkasten", 20.0)
	PlatzFein.haenge_an(bau.moebel("bank", Vector3(-10.6, 0, 13.6), 90.0), "bank", 24.0)
	_rad("fahrrad_platz", Vector3(-18.6, 0, 13.8), 75.0)


func _klima(ort: Vector3, dreh: float) -> void:
	var k := Node3D.new()
	k.rotation_degrees.y = dreh
	# ort war die Mitte des Kastens, gebaut wird ab der Wand
	k.position = ort - k.basis.z * 0.3
	PlatzFein.haenge_an(k, "klima", 40.0)
	bau.zone.add_child(k)


func _tonne(kennung: String, ort: Vector3) -> void:
	bau.ding(kennung, ort, Vector3(0.5, 0.9, 0.5), 1, "muelleimer_kippt").mit(Sache.hole_netz("tonne"))


func _rad(kennung: String, ort: Vector3, dreh: float) -> void:
	var d := bau.ding(kennung, ort, Vector3(0.5, 1.0, 1.8), 1, "metall_kippt")
	d.rotation_degrees.y = dreh
	d.mit(Sache.hole_netz("fahrrad"))


func _licht() -> void:
	var orte := [Vector3(-24, 0, 17.6), Vector3(-1.5, 0, 26.4), Vector3(20.6, 0, 17.6), Vector3(-29, 0, 26.4), Vector3(29.5, 0, 26.4), Vector3(24.4, 0, 0.0), Vector3(30.7, 0, 7.0), Vector3(23.8, 0, -9.6), Vector3(-26.4, 0, 14.6)]
	var staender := []
	for o: Vector3 in orte:
		staender.append([o, 0.0])
		bau.sperre(o, Vector3(0.3, 4.5, 0.3))
		bau.licht(o + Vector3.UP * 4.3, Color("#ffd9a0"), 2.4, 11.0)
	bau.reihe("laterne", staender)
	PlatzFein.reihe(bau.zone, "laterne", staender, 24.0)
