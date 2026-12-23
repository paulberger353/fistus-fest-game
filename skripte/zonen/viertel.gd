class_name Viertel
extends RefCounted
## Alles rund um den Vorplatz: Straße mit Häuserzeile im Süden, Park im Osten, Lieferhof im Westen,
## dazu die Einzelheiten an der Fassade des Clubs. Begehbar sind x -34 bis 34 und z bis 28.

const RAND := 34.0
const HAUSKANTE := 28.0
const ASPHALT := Color("#26262e")
const GEHWEG := Color("#55555f")
const STRICH := Color("#c8c4b8")

var bau: Bau


func _init(bau_: Bau) -> void:
	bau = bau_


func baue() -> void:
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
	bau.sperre(Vector3(-31.35, 0, 16), Vector3(5.3, 3, 0.3))
	bau.sperre(Vector3(-21.7, 0, 16), Vector3(3.4, 3, 0.3))
	# An beiden Enden ist die Straße gesperrt
	for x: float in [-RAND + 1.0, RAND - 1.0]:
		var hell := []
		for i in 4:
			bau.moebel("betonsperre", Vector3(x, 0, 19.4 + i * 1.75), 90.0, 0.85)
			hell.append([Vector3(x, 0.72, 19.4 + i * 1.75), 0.0, 0.7])
		bau.reihe("warnlicht", hell)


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
			["haus_mitte", Vector3(RAND, 0, 4.8), -90.0], ["haus_hoch", Vector3(RAND, 0, 10.4), -90.0],
			["haus_vier", Vector3(-20.3, 0, -10), 90.0], ["haus_balkon", Vector3(-20.3, 0, -15.4), 90.0],
			["haus_hoch", Vector3(-9, 0, -20), 0.0], ["haus_breit", Vector3(24, 0, -16.4), 0.0], ["haus_vier_rot", Vector3(13.2, 0, -21), 0.0]]:
		_haus(h[0], h[1], h[2])


## ort ist die Mitte der Vorderkante am Boden
func _haus(name_: String, ort: Vector3, dreh: float) -> void:
	var n: MeshInstance3D = bau.netz(name_, ort, dreh)
	var vorn := Basis(Vector3.UP, deg_to_rad(dreh)) * Vector3.BACK
	n.position -= vorn * (n.mesh.get_aabb().size.z / 2.0 + 0.1)
	n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


func _strasse() -> void:
	for i in 23:
		bau.flaeche(Vector2(-45 + i * 4.0, 21.92), Vector2(-43 + i * 4.0, 22.08), STRICH, 0.0, 0.004)
	for i in 7:
		bau.flaeche(Vector2(0.4, 18.9 + i * 0.95), Vector2(4.4, 19.4 + i * 0.95), STRICH, 0.0, 0.006)
	bau.moebel("bus", Vector3(-12.5, 0, 20.1))
	bau.moebel("auto_taxi", Vector3(8.4, 0, 24.3), 90.0)
	bau.moebel("auto_flach", Vector3(14.2, 0, 24.3), 90.0)
	bau.moebel("lieferwagen", Vector3(21.5, 0, 24.2), -90.0)
	bau.moebel("auto_rot", Vector3(-19.5, 0, 24.3), 90.0)
	bau.moebel("auto_silber", Vector3(-26.0, 0, 19.8), -90.0)
	for o: Vector3 in [Vector3(6.2, 0, 17.6), Vector3(-9.2, 0, 26.6)]:
		bau.moebel("hydrant", o)
	for o: Vector3 in [Vector3(6.6, 0, 26.1), Vector3(24.6, 0, 26.1), Vector3(-16.4, 0, 26.1)]:
		bau.moebel("halteverbot", o, 90.0)
	bau.moebel("bank", Vector3(-3.5, 0, 27.4), 180.0)
	bau.moebel("bank", Vector3(17.5, 0, 27.4), 180.0)
	var toepfe := []
	for x: float in [-29.5, -21.2, -7.4, 1.6, 12.0, 27.0]:
		bau.sperre(Vector3(x, 0, 27.5), Vector3(1.3, 0.6, 0.9))
		toepfe.append([Vector3(x, 0, 27.5), 180.0])
	bau.reihe("blumenkasten", toepfe)
	var huetchen := []
	for p: Vector2 in [Vector2(-31.6, 20.2), Vector2(-31.2, 22.0), Vector2(-31.7, 24.1), Vector2(31.4, 19.6), Vector2(31.0, 21.8), Vector2(31.6, 24.0), Vector2(17.6, 23.2), Vector2(18.0, 25.0)]:
		huetchen.append([Vector3(p.x, 0, p.y), p.x * 40.0])
	bau.reihe("huetchen", huetchen)
	_tonne("tonne_strasse_1", Vector3(-1.0, 0, 27.4))
	_tonne("tonne_strasse_2", Vector3(23.6, 0, 17.4))
	_rad("fahrrad_strasse", Vector3(10.4, 0, 17.0), 80.0)


func _park() -> void:
	var kies := Color("#8a7a5c")
	bau.flaeche(Vector2(20, -0.9), Vector2(28.6, 2.9), kies)
	bau.flaeche(Vector2(25.0, 2.9), Vector2(28.6, 16), kies)
	bau.flaeche(Vector2(25.0, -12), Vector2(28.6, -0.9), kies)
	for p: Array in [["baum", 22.4, 7.0], ["baum_eiche", 31.4, 12.6], ["baum", 31.6, 5.4], ["baum_eiche", 22.2, -5.2], ["baum", 31.2, -3.4], ["baum_eiche", 31.0, -11.6], ["baum", 22.6, -13.2], ["baum_eiche", 22.4, 13.4]]:
		var gross := 1.0 + 0.12 * sin(p[1] * 3.0 + p[2])
		bau.netz(p[0], Vector3(p[1], 0, p[2]), p[2] * 50.0, gross)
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
	for p: Array in [[24.2, 5.6, 90.0], [29.4, 9.0, -90.0], [24.2, -7.4, 90.0], [29.4, -5.8, -90.0]]:
		bau.moebel("bank", Vector3(p[0], 0, p[1]), p[2])
	# Rundes Beet am Ende des Wegs
	bau.moebel("baum_eiche", Vector3(26.8, 0, -13.4), 0.0, 0.5)
	_tonne("tonne_park", Vector3(24.3, 0, 3.9))
	_rad("fahrrad_park", Vector3(29.5, 0, 14.2), 20.0)


func _lieferhof() -> void:
	bau.moebel("muellwagen", Vector3(-31.4, 0, 1.2), 0.0)
	bau.moebel("container", Vector3(-26.4, 0, -2.9), 0.0, 1.1)
	bau.moebel("container", Vector3(-23.6, 0, -2.9), 0.0, 1.1)
	bau.moebel("lieferwagen", Vector3(-22.4, 0, 3.0), 180.0)
	# Rolltore in der Halle
	for x: float in [-31.4, -21.6]:
		for i in 6:
			bau.zone.add_child(Bau.klotz(Vector3(x, 0.1 + i * 0.5, -3.82), Vector3(3.0, 0.46, 0.06), Color("#6c7078").darkened(0.12 * (i % 2))))
	var paletten := []
	for p: Array in [[-32.6, 13.4, 4], [-31.0, 13.6, 2], [-22.0, 13.8, 3]]:
		bau.sperre(Vector3(p[0], 0, p[1]), Vector3(1.2, 0.18 * p[2], 1.2))
		for i in p[2]:
			paletten.append([Vector3(p[0], 0.18 * i, p[1]), i * 7.0 + p[0]])
	bau.reihe("palette", paletten)
	var kartons := []
	for p: Array in [[-32.6, 0.72, 13.4], [-32.4, 1.25, 13.5], [-22.0, 0.54, 13.7], [-29.6, 0.0, -3.1], [-29.0, 0.0, -2.8], [-29.4, 0.53, -3.0]]:
		kartons.append([Vector3(p[0], p[1], p[2]), p[0] * 31.0])
	bau.reihe("karton", kartons)
	var saecke := []
	for p: Vector2 in [Vector2(-25.0, -2.6), Vector2(-24.9, -1.9), Vector2(-27.9, -2.7), Vector2(-28.2, -2.0), Vector2(-25.4, -2.2)]:
		saecke.append([Vector3(p.x, 0, p.y), p.x * 90.0, 1.2])
	bau.reihe("muellsack", saecke)
	bau.stapel("lieferhof_kisten", Vector3(-28.6, 0, 9.8), Vector3(1.2, 1.4, 1.2))
	bau.stapel("lieferhof_kisten_2", Vector3(-27.1, 0, 10.4), Vector3(1.0, 1.0, 1.0), Color("#6a5236"))
	_tonne("tonne_hof", Vector3(-20.9, 0, 7.4))
	bau.flaeche(Vector2(-29.6, 3.4), Vector2(-26.6, 5.8), Color("#141826"), 0.0, 0.002).material_override = Bau.farbe(Color("#141826"), 0.0, 0.08)


## Der Club bekommt Fenster, Sockel, Gesims, Rohre und Klimakästen
func _fassade() -> void:
	var z := -15.8
	bau.zone.add_child(Bau.klotz(Vector3(-3.6, 0, z), Vector3(16.8, 0.9, 0.12), Color("#33263e")))
	bau.zone.add_child(Bau.klotz(Vector3(13.6, 0, z), Vector3(12.8, 0.9, 0.12), Color("#33263e")))
	bau.zone.add_child(Bau.klotz(Vector3(0, 7.6, z), Vector3(40, 0.4, 0.4), Color("#7a6088")))
	var farben := [Color("#ff4fb8"), Color("#5a6cff"), Color("#1a1626"), Color("#ffb060"), Color("#1a1626"), Color("#8a4fff")]
	var i := 0
	for x: float in [-18, -15.4, -9.6, -7.2, -4.8, -2.4, 0, 12.2, 14.6, 17.0]:
		var f: Color = farben[i % farben.size()]
		bau.zone.add_child(Bau.klotz(Vector3(x, 5.2, z - 0.05), Vector3(1.5, 1.5, 0.16), Color("#241a2e")))
		bau.zone.add_child(Bau.klotz(Vector3(x, 5.3, z + 0.02), Vector3(1.3, 1.3, 0.08), f, 0.0 if f.v < 0.2 else 0.7))
		bau.zone.add_child(Bau.klotz(Vector3(x, 5.3, z + 0.07), Vector3(0.07, 1.3, 0.05), Color("#241a2e")))
		bau.zone.add_child(Bau.klotz(Vector3(x, 5.1, z + 0.08), Vector3(1.7, 0.1, 0.3), Color("#7a6088")))
		i += 1
	# Vordach über der Tür
	bau.zone.add_child(Bau.klotz(Vector3(6, 5.6, -15.0), Vector3(5.0, 0.18, 1.8), Color("#241a2e")))
	for x: float in [3.6, 8.4]:
		bau.zone.add_child(Bau.klotz(Vector3(x, 5.56, -14.1), Vector3(0.1, 0.24, 0.1), Color("#ff3fae"), 1.5))
	bau.zone.add_child(Bau.klotz(Vector3(6, 5.62, -14.08), Vector3(5.0, 0.08, 0.05), Color("#ff3fae"), 1.5))
	for x: float in [-16.6, -11.2, 10.8, 15.8]:
		_klima(Vector3(x, 3.6, -15.5), 0.0)
	for x: float in [-13.4, 11.4, 19.4]:
		bau.zone.add_child(Bau.klotz(Vector3(x, 0, z + 0.1), Vector3(0.14, 7.6, 0.14), Color("#7a4a34")))
	# Plakate ohne Aufschrift
	for p: Array in [[-10.2, "#ff5a3c", "#ffd24a"], [-8.9, "#2f8a80", "#f3efe9"], [12.0, "#ffd24a", "#c2141c"], [13.4, "#5a6cff", "#ff8fd0"], [16.4, "#f3efe9", "#2f7fb0"]]:
		bau.zone.add_child(Bau.klotz(Vector3(p[0], 1.2, z + 0.06), Vector3(0.95, 1.35, 0.03), Color(p[1])))
		bau.zone.add_child(Bau.klotz(Vector3(p[0], 1.6, z + 0.08), Vector3(0.5, 0.5, 0.03), Color(p[2])))


## Kleinkram auf dem alten Vorplatz und im Hinterhof
func _vorplatz() -> void:
	# Stellplätze, Gullys, Flicken und Pfützen
	for x: float in [7.2, 10.9, 13.2, 16.9]:
		bau.flaeche(Vector2(x, 2.8), Vector2(x + 0.12, 9.4), STRICH)
	for p: Vector2 in [Vector2(-1.5, 3.2), Vector2(4.6, 13.8), Vector2(-13.6, 8.4), Vector2(-16.2, -6.0)]:
		bau.flaeche(p, p + Vector2(0.7, 0.7), Color("#1c1c22"))
		for i in 3:
			bau.flaeche(p + Vector2(0.1, 0.12 + i * 0.2), p + Vector2(0.6, 0.18 + i * 0.2), Color("#4a4a54"), 0.0, 0.004)
	for p: Array in [[-10, 9, 3.2, 1.8], [2, 6, 2.4, 2.6], [11, -2.4, 3.0, 1.6], [-17.6, 9.4, 1.8, 3.2]]:
		bau.flaeche(Vector2(p[0], p[1]), Vector2(p[0] + p[2], p[1] + p[3]), Color("#2b2b33"))
	for p: Array in [[-7.4, 5.6, 2.2, 1.2], [3.2, 9.8, 1.4, 1.9], [-13.0, 11.6, 2.6, 1.3], [-18.9, -8.6, 1.2, 1.7]]:
		bau.flaeche(Vector2(p[0], p[1]), Vector2(p[0] + p[2], p[1] + p[3]), Color("#141826"), 0.0, 0.003).material_override = Bau.farbe(Color("#141826"), 0.0, 0.08)
	bau.reihe("muellsack", [[Vector3(-15.2, 0, -11.9), 30.0, 1.2], [Vector3(-14.8, 0, -11.3), 110.0, 1.0], [Vector3(-19.2, 0, -12.6), 70.0, 1.3], [Vector3(16.0, 0, -3.0), 20.0]])
	bau.reihe("offener_karton", [[Vector3(-13.4, 0, -12.9), 20.0], [Vector3(-18.8, 0, -14.8), 60.0, 1.2]])
	bau.reihe("palette", [[Vector3(-19.0, 0, -14.6), 5.0], [Vector3(-13.0, 0, -9.0), 88.0, 0.9]])
	for z: float in [-8.6, -12.4]:
		_klima(Vector3(-19.6, 2.6, z), 90.0)
	bau.zone.add_child(Bau.klotz(Vector3(-19.75, 0, -7.4), Vector3(0.14, 5.0, 0.14), Color("#7a4a34")))
	bau.moebel("blumenkasten", Vector3(1.9, 0, -14.9))
	bau.moebel("blumenkasten", Vector3(10.4, 0, -14.9))
	bau.moebel("bank", Vector3(-10.6, 0, 13.6), 90.0)
	_rad("fahrrad_platz", Vector3(-18.6, 0, 13.8), 75.0)


func _klima(ort: Vector3, dreh: float) -> void:
	var k := Node3D.new()
	k.position = ort
	k.rotation_degrees.y = dreh
	k.add_child(Bau.klotz(Vector3.ZERO, Vector3(0.95, 0.62, 0.42), Color("#a4a8b0")))
	k.add_child(Bau.klotz(Vector3(-0.12, 0.08, 0.21), Vector3(0.5, 0.46, 0.03), Color("#2c2e36")))
	for i in 4:
		k.add_child(Bau.klotz(Vector3(-0.12, 0.13 + i * 0.1, 0.225), Vector3(0.48, 0.02, 0.02), Color("#8a8e98")))
	for x: float in [-0.3, 0.3]:
		k.add_child(Bau.klotz(Vector3(x, -0.08, 0), Vector3(0.05, 0.08, 0.5), Color("#4a4c54")))
	bau.zone.add_child(k)


func _tonne(kennung: String, ort: Vector3) -> void:
	bau.ding(kennung, ort, Vector3(0.5, 0.9, 0.5), 1, "muelleimer_kippt").mit(Sache.hole_netz("tonne"))


func _rad(kennung: String, ort: Vector3, dreh: float) -> void:
	var d := bau.ding(kennung, ort, Vector3(0.5, 1.0, 1.8), 1, "metall_kippt")
	d.rotation_degrees.y = dreh
	d.mit(Sache.hole_netz("fahrrad"))


func _licht() -> void:
	var orte := [Vector3(-24, 0, 17.6), Vector3(-1.5, 0, 26.4), Vector3(20.6, 0, 17.6), Vector3(-29, 0, 26.4), Vector3(29.5, 0, 26.4), Vector3(24.4, 0, 0.0), Vector3(29.3, 0, 7.0), Vector3(24.4, 0, -9.6), Vector3(-26.4, 0, 14.6)]
	var staender := []
	for o: Vector3 in orte:
		staender.append([o, 0.0])
		bau.sperre(o, Vector3(0.3, 4.5, 0.3))
		bau.licht(o + Vector3.UP * 4.3, Color("#ffd9a0"), 2.4, 11.0)
	bau.reihe("laterne", staender)
