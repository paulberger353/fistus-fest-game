class_name ClubRaum
extends RefCounted
## Der Club-Raum für Zone 2, Zone 4 und die Schlussparty: Halle, Bühne, Tanzfläche, Theke, Klos, Raucherhof.

const LILA := Color("#33201f")
const DUNKEL := Color("#2b1b1c")
const PLATTEN: Array[Color] = [Color("#ff3fae"), Color("#29c8d6"), Color("#8a4bff"), Color("#ffb03a"), Color("#3f2a5a"), Color("#3f2a5a")]

var zone: Zone
var bau: Bau
var platten: MultiMesh
var kugel: Node3D
var fass: Node3D
var ingo_schild: Label3D
var lichtspiel: Lichtspiel
## Durchgänge: Eingang, Klos, Raucherhof, Backstage
var backstage: Tuer
var tuermer: Array[Zerstoerbar] = []
var _takt := 0.0


func _init(zone_: Zone) -> void:
	zone = zone_
	bau = zone_.bau


func baue() -> void:
	zone.umwelt = bau.umgebung(Color("#0c0a1c"), Color("#94788c"), 0.85, 0.012)
	zone.umwelt.volumetric_fog_emission = Color("#301420")
	zone.umwelt.volumetric_fog_emission_energy = 0.2
	bau.boden(Vector2(-15, -12), Vector2(15, 12), DUNKEL)
	zone.boden_klang(Rect2(-6, -8, 12, 10), "schritt_leuchtboden")
	zone.boden_klang(Rect2(-8, -20, 16, 8), "schritt_leuchtboden")
	zone.boden_klang(Rect2(-1, 12, 10, 8), "schritt_nass")
	bau.boden(Vector2(-1, 12), Vector2(9, 20), Color("#7f9aa0"))
	bau.boden(Vector2(15, -5), Vector2(24, 5), Color("#3a3a42"))
	bau.boden(Vector2(-14, 12), Vector2(-10, 15), DUNKEL)
	# Halle 30 × 24, 7 m hoch
	bau.wand(Vector2(-15, -12), Vector2(-15, 12), 7.0, LILA)
	bau.wand(Vector2(15, -12), Vector2(15, 12), 7.0, LILA, [[0.0, 1.8, 2.4]])
	bau.wand(Vector2(-15, 12), Vector2(15, 12), 7.0, LILA, [[-12.0, 1.8, 2.4], [4.0, 1.4, 2.3]])
	bau.wand(Vector2(-15, -12), Vector2(-8, -12), 7.0, LILA)
	bau.wand(Vector2(8, -12), Vector2(15, -12), 7.0, LILA, [[11.0, 1.6, 2.4]])
	zone.add_child(Bau.klotz(Vector3(0, 7, 0), Vector3(30.3, 0.2, 24.3), Color("#171216")))
	for i in 6:
		zone.add_child(Bau.klotz(Vector3(0, 6.5, -10 + i * 4), Vector3(29.6, 0.4, 0.3), Color("#2c1b2c")))
	_buehne()
	_tanzflaeche()
	_theke()
	_klos()
	_hof()
	_deko()
	ClubKulisse.stelle_auf(zone)
	lichtspiel = Lichtspiel.neu(bau)
	zone.add_child(lichtspiel)


func _buehne() -> void:
	bau.kasten(Vector3(0, 0, -16), Vector3(16, 1.0, 8), Color("#2a1a3c"))
	bau.wand(Vector2(-8, -20), Vector2(8, -20), 8.0, Color("#241820"))
	bau.wand(Vector2(-8, -20), Vector2(-8, -12), 8.0, Color("#241820"))
	bau.wand(Vector2(8, -20), Vector2(8, -12), 8.0, Color("#241820"))
	zone.add_child(Bau.klotz(Vector3(0, 8, -16), Vector3(16.3, 0.2, 8.3), Color("#171216")))
	bau.netz("djpult", Vector3(0, 1.0, -17.2), 0, 1.3)
	ingo_schild = bau.schild(Texte.alle("schild.buehne")[0], Vector3(0, 5.6, -19.7), 0, 1.3, Color("#ff3fae"), true)
	for x: float in [-1, 1]:
		bau.schild(Texte.alle("schild.buehne")[1 if x < 0 else 2], Vector3(x * 6.7, 3.4, -12.05), 0, 0.22, Color("#ffe08a"), true)
	bau.strahler(Vector3(0, 7.0, -12.5), Vector3(0, 1, -16.6), Color("#ffc67a"), 14.0, 26.0, 14.0, true).add_to_group("hauptlicht")


func _tanzflaeche() -> void:
	var platte := BoxMesh.new()
	platte.size = Vector3(0.96, 0.02, 0.96)
	platten = MultiMesh.new()
	platten.transform_format = MultiMesh.TRANSFORM_3D
	platten.use_colors = true
	platten.mesh = platte
	platten.instance_count = 120
	for i in 120:
		platten.set_instance_transform(i, Transform3D(Basis(), Vector3(-5.5 + i % 12, 0.012, -7.5 + i / 12)))
		platten.set_instance_color(i, PLATTEN[(i * 7) % 6].darkened(0.4))
	var m := MultiMeshInstance3D.new()
	m.multimesh = platten
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var s := StandardMaterial3D.new()
	s.vertex_color_use_as_albedo = true
	s.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.material_override = s
	zone.add_child(m)
	kugel = bau.netz("discokugel", Vector3(0, 5.4, -3), 0, 1.6)
	for x: float in [-6.6, 6.6]:
		for z: float in [-8.4, 2.2]:
			var b := bau.ding("box_%d_%d" % [x, z], Vector3(x, 0, z), Vector3(0.7, 1.4, 0.6), int(Werte.zahl("welt", "tritte.box")), "box_tritt")
			var n := Sache.hole_netz("box_kurz")
			n.rotation_degrees.y = 180.0 if z > 0.0 else 0.0
			b.mit(n)
			Boxschaden.an(b)


## Wechselt die Farben der Platten im Takt
func schritt(delta: float) -> void:
	kugel.rotation.y += delta * 0.5
	_takt -= delta
	if _takt > 0.0:
		return
	_takt = 0.47
	for i in 120:
		if randf() < 0.35:
			platten.set_instance_color(i, PLATTEN[randi() % 6].darkened(0.35))


func _theke() -> void:
	bau.kasten(Vector3(-11, 0, -3), Vector3(0.7, 1.1, 10), Color("#4a2a20"))
	bau.kasten(Vector3(-13.3, 0, 2.1), Vector3(3.9, 1.1, 0.3), Color("#4a2a20"))
	bau.kasten(Vector3(-14.7, 0, -3), Vector3(0.4, 2.4, 9), Color("#2c1a16"))
	# Die Preise hängen vorn an der Gläserstange, dahinter verdecken Lampen und Gläser nichts davon
	var preise := bau.schild(Texte.text("schild.bar"), Vector3(-10.62, 2.66, 0.5), 90, 0.13, Color("#ffe08a"), true)
	preise.name = "Preise"
	preise.outline_size = 0
	preise.width = 2.7 / preise.pixel_size
	preise.add_child(Schriftzug.tafel(Bau.textmass(preise), Color("#241a18"), "blech", 7))
	bau.kasten(Vector3(-13.75, 3.6, -3), Vector3(2.5, 0.2, 14), Color("#2c1c18"))


func _klos() -> void:
	var tropft := Node3D.new()
	tropft.position = Vector3(4, 1, 16)
	zone.add_child(tropft)
	Ton.schleife("umgebung_klo", tropft, "Umgebung", 9.0)
	var fliese := Color("#7f8f88")
	bau.wand(Vector2(-1, 12), Vector2(-1, 20), 3.0, fliese)
	bau.wand(Vector2(9, 12), Vector2(9, 20), 3.0, fliese)
	bau.wand(Vector2(-1, 20), Vector2(9, 20), 3.0, fliese)
	zone.add_child(Bau.klotz(Vector3(4, 3, 16), Vector3(10.3, 0.15, 8.3), Color("#5a6a70")))
	for i in 3:
		bau.kasten(Vector3(-0.75, 0.5, 14 + i * 1.3), Vector3(0.35, 0.7, 0.4), Color("#f0f4f4"))
		var klo := Node3D.new()
		klo.position = Vector3(-0.6, 0, 14 + i * 1.3)
		klo.add_to_group("klo")
		zone.add_child(klo)
		bau.fest.add_child(Kloschuessel.neu(Vector3(3.4 + i * 1.8, 0, 19.3)))
		var k2 := Node3D.new()
		k2.position = Vector3(3.4 + i * 1.8, 0, 19.2)
		k2.add_to_group("klo")
		zone.add_child(k2)
		bau.kasten(Vector3(2.5 + i * 1.8, 0.1, 19.1), Vector3(0.06, 2.0, 1.7), Color("#4a7a80"))
	bau.kasten(Vector3(8.6, 0.7, 14.5), Vector3(0.5, 0.2, 1.6), Color("#f0f4f4"))
	zone.add_child(Bau.klotz(Vector3(8.82, 1.2, 14.5), Vector3(0.04, 0.9, 1.6), Color("#c8e0f0"), 0.0, 0.1))
	bau.schild(Texte.alle("schild.klos")[0], Vector3(8.72, 2.44, 14.5), -90, 0.12)
	bau.schild(Texte.alle("schild.klos")[1], Vector3(-0.8, 1.8, 15.3), 90, 0.1)
	bau.licht(Vector3(4, 2.6, 16), Color("#d8f0ff"), 1.8, 7.0)


func _hof() -> void:
	bau.wand(Vector2(15, -5), Vector2(24, -5), 3.2, Color("#4a2e28"))
	bau.wand(Vector2(15, 5), Vector2(24, 5), 3.2, Color("#4a2e28"))
	bau.wand(Vector2(24, -5), Vector2(24, 5), 3.2, Color("#4a2e28"))
	bau.schild(Texte.text("schild.raucherhof"), Vector3(23.8, 2.2, 0), -90, 0.2)
	bau.sperre(Vector3(22.9, 0, -0.2), Vector3(0.6, 0.9, 0.6))
	bau.sperre(Vector3(19.8, 0, 0.9), Vector3(0.4, 2.2, 0.4))
	bau.sperre(Vector3(16.9, 0, 4.4), Vector3(2.4, 0.8, 0.9))
	bau.sperre(Vector3(19.6, 0, -4.4), Vector3(2.7, 1.0, 0.6))
	bau.sperre(Vector3(16.8, 0, -4.3), Vector3(1.4, 1.2, 0.8))
	bau.sperre(Vector3(0.9, 0, 19.35), Vector3(1.6, 0.8, 0.7))
	bau.sperre(Vector3(21.9, 0, 4.45), Vector3(1.1, 0.9, 0.5))
	bau.licht(Vector3(17.6, 2.9, -1.5), Color("#ffd9a0"), 2.0, 7.0)
	bau.licht(Vector3(19.8, 1.9, 0.9), Color("#ff8a3a"), 2.2, 5.0)
	bau.licht(Vector3(22.7, 1.4, -0.2), Color("#ff7a2a"), 2.4, 5.0)


func _deko() -> void:
	bau.schild(Texte.alle("schild.garderobe")[0], Vector3(-8.6, 2.4, 11.75), 180, 0.16)
	bau.kasten(Vector3(-8.6, 0, 11.4), Vector3(2.6, 1.0, 0.5), Color("#4a3040"))
	var st := bau.ding("jackenstaender", Vector3(-14, 0, 8.6), Vector3(0.5, 1.7, 0.5), 1, "metall_kippt")
	st.mit(Einrichtung.jackenstaender())
	var auf := bau.ding("aufsteller", Vector3(-9.8, 0, 9.4), Vector3(0.6, 1.8, 0.2), 1, "pappe")
	auf.mit(Einrichtung.aufsteller())
	for i in 7:
		zone.add_child(Bau.klotz(Vector3(-12.75 + i * 0.25, 0.1, 12), Vector3(0.2, 2.3, 0.02), Color(0.7, 0.85, 0.9, 0.5)))
	bau.kasten(Vector3(-12, 0, 13.2), Vector3(3.6, 2.6, 0.2), Color("#4a3550"))
	# Fässer und Kisten aus der Kulisse
	bau.sperre(Vector3(-11.9, 0, -11.35), Vector3(3.4, 1.0, 0.7))
	bau.sperre(Vector3(14.2, 0, -11.2), Vector3(1.1, 1.5, 0.9))
	bau.sperre(Vector3(8.7, 0, -11.4), Vector3(0.8, 1.1, 0.7))
	bau.sperre(Vector3(14.6, 0, 5.5), Vector3(0.4, 1.4, 1.3))
	# Warme Inseln: Eingang, Theke, Tische, Chill-Ecke. Farbe nur an der Tanzfläche
	bau.licht(Vector3(-12, 3.0, 8.4), Color("#ffb070"), 2.2, 7.5)
	bau.licht(Vector3(-12.6, 2.9, -5.5), Color("#ffa850"), 2.6, 6.5)
	bau.licht(Vector3(-12.6, 2.9, 0.2), Color("#ffa850"), 2.6, 6.5)
	bau.licht(Vector3(-13.6, 5.2, -3), Color("#ff9a5a"), 1.8, 6.5)
	bau.licht(Vector3(-4, 4.4, -6), Color("#b04aff"), 2.2, 9.0)
	bau.licht(Vector3(5, 4.4, -6), Color("#ff4fa0"), 2.2, 9.0)
	bau.licht(Vector3(9.5, 3.6, -6.5), Color("#2fb8c8"), 1.8, 7.0)
	bau.licht(Vector3(12.4, 2.4, 8.4), Color("#ffab4a"), 2.6, 6.5)
	for x: float in [-3.0, 3.0]:
		bau.licht(Vector3(x, 2.6, 4.8), Color("#ffbc70"), 2.4, 6.0)
	bau.licht(Vector3(-8.6, 2.5, 7.4), Color("#ffbc70"), 1.8, 5.0)
	# Albrecht steht im Licht, sonst verschwindet er vor seiner Tür
	bau.strahler(Vector3(10.2, 5.2, -7.2), Vector3(11, 1.0, -10.6), Color("#ffd9a0"), 9.0, 26.0, 9.0)
	bau.licht(Vector3(11, 2.9, -11.0), Color("#ffb060"), 1.6, 4.0)


## Vorhandene Einrichtung des Clubs: Stehtische, Buffet, Bierpong, Chill-Ecke, Fass
func moebel() -> void:
	for i in 4:
		var x := -4.5 + i * 3.0
		var t := bau.stehtisch("tanztisch_%d" % (i + 1), Vector3(x, 0, 4.4))
		t.vorrat = Vorrat.neu("tanztisch", Vector3(x, 1.1, 4.4)).platz(["becher", "flasche_gruen"], Vector3(-0.2, 0, 0.12)).platz(["becher", "flasche_braun"], Vector3(0.2, 0, 0.14)).platz(["becher"], Vector3(0, 0, -0.22)).platz(["rest"], Vector3(0.22, 0, -0.12))
		zone.add_child(t.vorrat)
	var eimer := Muelleimer.neuer("muelleimer_tanz", Vector3(-5.6, 0, 2.9))
	# Er kippt immer auf die Tanzfläche
	eimer.fallrichtung = Vector3(0.25, 0, -0.97)
	bau.fest.add_child(eimer)
	var b := bau.ding("buffet", Vector3(-9, 0, 7.0), Vector3(3.0, 0.85, 0.9), 2)
	b.mit(Einrichtung.buffet(b.groesse))
	b.art = "buffet"
	b.klang = "buffet_kippt"
	b.anpinkelbar = true
	zone.add_child(Vorrat.neu("buffet", Vector3(-7.0, 0.02, 7.6), false).platz(["pizza"], Vector3.ZERO))
	var pong := bau.ding("bierpong", Vector3(-9, 0, -1.4), Vector3(0.9, 0.78, 2.4), 2)
	pong.mit(Einrichtung.bierpong(pong.groesse))
	bau.schild(Texte.alle("schild.spiele")[0], Vector3(-9, 2.2, -1.4), 90, 0.14)
	# Chill-Ecke
	bau.sperre(Vector3(13.6, 0, 8.4), Vector3(0.9, 0.8, 2.2))
	bau.netz("sofa", Vector3(13.6, 0, 8.4), -90)
	var tisch := bau.ding("chilltisch", Vector3(11.8, 0, 8.4), Vector3(0.8, 0.5, 1.3), 2)
	tisch.mit(Einrichtung.chilltisch(tisch.groesse))
	tisch.vorrat = Vorrat.neu("chill", Vector3(11.8, 0.5, 8.4)).platz(["tuetchen"], Vector3(-0.2, 0, -0.45)).platz(["tuetchen"], Vector3(0.15, 0, -0.5)).platz(["pille"], Vector3(-0.2, 0, 0.0)).platz(["pille"], Vector3(0.2, 0, -0.05)).platz(["joint"], Vector3(-0.1, 0, 0.4)).platz(["pilz"], Vector3(0.2, 0, 0.45), Werte.zahl("welt", "nachschub.chill_pilz"))
	zone.add_child(tisch.vorrat)
	bau.netz("lampe", Vector3(14.2, 0, 10.4), 0, 2.2)
	bau.schild(Texte.text("schild.chill"), Vector3(14.75, 2.0, 8.4), -90, 0.14)
	# Raucherhof
	for i in 2:
		var h := bau.stehtisch("hoftisch_%d" % (i + 1), Vector3(18 + i * 3.4, 0, -2.2 + i * 4.2))
		h.vorrat = Vorrat.neu("raucherhof", h.position + Vector3.UP * 1.1).platz(["flasche_gruen"], Vector3(-0.2, 0, 0)).platz(["joint"], Vector3(0.15, 0, 0.1))
		zone.add_child(h.vorrat)
	var hof := Sache.hole_netz("aschenbecher")
	hof.position = Vector3(18.18, 1.1, -2.4)
	zone.add_child(hof)
	zone.add_child(Vorrat.neu("aschenbecher", hof.position, false).platz(["zigarette"], Vector3(0.02, 0.012, 0.02)).platz(["zigarette"], Vector3(-0.03, 0.012, -0.01)))
	# Fass
	bau.sperre(Vector3(-10, 0, -10.4), Vector3(0.7, 1.0, 0.7))
	fass = bau.netz("fass", Vector3(-10, 0, -10.4))
	bau.stehtisch("prahltisch", Vector3(9, 0, 6))
	bau.kasten(Vector3(9.2, 0, -2), Vector3(1.6, 0.45, 1.6), Color("#4a4460"))
	bau.schild(Texte.text("schild.podest"), Vector3(8.35, 0.25, -2), -90, 0.14)
