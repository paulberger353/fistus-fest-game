class_name ClubRaum
extends RefCounted
## Der Club-Raum für Zone 2, Zone 4 und die Schlussparty: Halle, Bühne, Tanzfläche, Theke, Klos. Der Rest steht in ClubAnbauten.

## Netze ab so vielen Dreiecken werden in Felder von so vielen Metern zerlegt
const ZERLEGT_AB := 3500
const FELD := 10.0
const LILA := Color("#33201f")
const DUNKEL := Color("#2b1b1c")
const PLATTEN: Array[Color] = [Color("#ff3fae"), Color("#29c8d6"), Color("#8a4bff"), Color("#ffb03a"), Color("#3f2a5a"), Color("#3f2a5a")]

var zone: Zone
var bau: Bau
var platten: MultiMesh
var kugel: Node3D
## Bierfass und Tisch in der linken Ecke neben der Bühne
const FASS := Vector3(-10.85, 0, -10.45)
const FASSTISCH := Vector3(-9.6, 0, -10.25)
const TISCHHOCH := 0.76

## Wandstellen für Plakate. Zone 2 und der Club im freien Spiel nutzen dieselben, siehe Zone.ruf_stellen
const RUF_STELLEN: Array[Dictionary] = [
	{"ort": Vector3(14.765, 1.85, 2.15), "dreh": -90.0}, {"ort": Vector3(-14.75, 1.65, 2.6), "dreh": 90.0, "wo": "theke"},
	{"ort": Vector3(-10.25, 2.15, 11.755), "dreh": 180.0, "wo": "eingang"}, {"ort": Vector3(-9.2, 1.95, -11.74), "dreh": 0.0},
	{"ort": Vector3(0.95, 2.05, 11.755), "dreh": 180.0}, {"ort": Vector3(14.765, 2.05, -3.0), "dreh": -90.0}]

var fass: Node3D
var fasstisch: StaticBody3D
var ingo_schild: Neonschild
var lichtspiel: Lichtspiel
var anbauten: ClubAnbauten
## Wandspiegel über den Waschbecken, nur in Zone 2
var spiegel: Spiegel
var _takt := 0.0


func _init(zone_: Zone) -> void:
	zone = zone_
	bau = zone_.bau
	anbauten = ClubAnbauten.new(zone_)


## alles: Zone 2 mit jedem Raum. Auf der Bühne reichen Halle und Empore, alle Türen sind zu, bis oeffne() sie zur Party aufmacht.
func baue(alles := true) -> void:
	ClubFein.lade()
	zone.umwelt = bau.umgebung(Color("#0c0a1c"), Color("#94788c"), 1.5, 0.012)
	zone.umwelt.volumetric_fog_emission = Color("#301420")
	zone.umwelt.volumetric_fog_emission_energy = 0.2
	bau.boden(Vector2(-15, -12), Vector2(15, 12), DUNKEL)
	for k: Array in ClubAnbauten.KLAENGE:
		zone.boden_klang(k[0], k[1])
	bau.boden(Vector2(-14, 12), Vector2(-10, 15), DUNKEL)
	# Halle 30 × 24, 7 m hoch
	anbauten.hallenwaende(LILA)
	zone.add_child(Bau.klotz(Vector3(0, 7, 0), Vector3(30.3, 0.2, 24.3), Color("#171216")))
	for i in 6:
		zone.add_child(Bau.klotz(Vector3(0, 6.5, -10 + i * 4), Vector3(29.6, 0.4, 0.3), Color("#2c1b2c")))
	# Zone 4 baut sich ihre größere Bühne selbst (BuehnenPlan)
	if alles:
		_buehne()
	else:
		BuehnenPlan.baue(self)
	_tanzflaeche()
	_theke()
	if alles:
		_klos()
	_deko()
	anbauten.baue(alles)
	anbauten.zeichne_ein(alles)
	anbauten.verdecke()
	var sicht := zone.get_viewport()
	sicht.use_occlusion_culling = true
	zone.tree_exiting.connect(func() -> void: sicht.use_occlusion_culling = false)
	ClubKulisse.stelle_auf(zone, alles)
	ClubFein.stelle_auf(zone, ["halle", "klub"] if alles else ["halle", "fest"])
	RaumFein.haenge(zone, "halle")
	if alles:
		RaumFein.haenge(zone, "haenger_klub")
	if alles:
		ClubHalle.stelle_auf(bau)
	_zerlege()
	lichtspiel = Lichtspiel.neu(bau)
	if not alles:
		lichtspiel.wand_z -= BuehnenPlan.TIEFER
	zone.add_child(lichtspiel)


## Große Netze reichen durch die ganze Halle und kosten sonst auch das, was hinter ihm liegt
func _zerlege() -> void:
	for m: MeshInstance3D in zone.find_children("*", "MeshInstance3D", true, false):
		if m.skin == null and m.get_child_count() == 0 and m.mesh is ArrayMesh and m.mesh.get_surface_count() == 1 and not m.mesh.surface_get_format(0) & Mesh.ARRAY_FORMAT_INDEX and m.mesh.surface_get_array_len(0) > ZERLEGT_AB * 3:
			var g := m.get_aabb().size
			if maxf(g.x, g.z) > FELD * 1.5:
				Netzstufen.teile(m, FELD)


## Zur Schlussparty: Klos, Gasse, Raucherhof, Spielecke und die Stahltür der Empore gehen auf. alles: auch Kühlraum und Leergut
func oeffne(alles := false) -> void:
	if spiegel:
		return
	_klos()
	ClubKulisse.stelle_klos(zone)
	Abgangsorte.oeffne_klos(zone)
	anbauten.oeffne(alles)
	_zerlege()
	_hofmoebel()
	var hoeren := Hoerraum.neu(0.0).raum(ClubAnbauten.KLOS, "klos").raum(ClubAnbauten.HOF, "raucherhof").raum(ClubAnbauten.GASSE, "raucherhof").raum(ClubAnbauten.SPIEL, "spielecke")
	if alles:
		hoeren.raum(ClubAnbauten.KUEHL, "kuehlraum").raum(ClubAnbauten.LEERGUT, "leergut")
	zone.add_child(hoeren)


func _buehne() -> void:
	bau.kasten(Vector3(0, 0, -16), Vector3(16, 1.0, 8), Color("#2a1a3c"))
	bau.wand(Vector2(-8, -20), Vector2(8, -20), 8.0, Color("#241820"))
	bau.wand(Vector2(-8, -20), Vector2(-8, -12), 8.0, Color("#241820"))
	bau.wand(Vector2(8, -20), Vector2(8, -12), 8.0, Color("#241820"))
	zone.add_child(Bau.klotz(Vector3(0, 8, -16), Vector3(16.3, 0.2, 8.3), Color("#171216")))
	bau.netz("djpult", Vector3(0, 1.0, -17.2), 0, 1.3).add_child(ClubFein.dazu("pult", 26.0))
	ingo_schild = Neonschild.neu(Texte.alle("schild.buehne")[0])
	ingo_schild.position = Vector3(0, 5.6, -19.3)
	zone.add_child(ingo_schild)
	for x: float in [-1, 1]:
		ClubFein.standschild(bau, Texte.alle("schild.buehne")[1 if x < 0 else 2], Vector3(x * 6.7, 3.2, -12.05), 0.2, Color("#ffe08a"), Color("#3a1030"), 1.02)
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
	for x: float in [-6.4, 6.4]:
		for z: float in [-8.4, 2.2]:
			var b := bau.ding("box_%d_%d" % [x, z], Vector3(x, 0, z), Vector3(0.7, 1.4, 0.6), int(Werte.zahl("welt", "tritte.box")), "box_tritt")
			var n := Sache.hole_netz("box_kurz")
			n.rotation_degrees.y = 180.0 if z > 0.0 else 0.0
			n.add_child(ClubFein.dazu("box"))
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
	var preise := bau.schild(Texte.text("schild.bar"), Vector3(-10.66, 2.66, 0.5), 90, 0.13, Color("#ffe08a"), true)
	preise.name = "Preise"
	preise.outline_size = 0
	preise.width = 2.7 / preise.pixel_size
	preise.add_child(Schriftzug.tafel(Bau.textmass(preise), Color("#241a18"), "blech", 7))


func _klos() -> void:
	bau.boden(Vector2(-1, 12), Vector2(9, 20), Color("#7f9aa0"))
	bau.sperre(Vector3(0.9, 0, 19.35), Vector3(1.6, 0.8, 0.7))
	var tropft := Node3D.new()
	tropft.position = Vector3(4, 1, 16)
	zone.add_child(tropft)
	Ton.schleife("umgebung_klo", tropft, "Umgebung", 9.0)
	var fliese := Color("#7f8f88")
	bau.wand(Vector2(-1, 12), Vector2(-1, 20), 3.5, fliese)
	bau.wand(Vector2(9, 12), Vector2(9, 20), 3.0, fliese, [[16.8, 1.2, 2.2]])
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
	spiegel = Spiegel.neu(Vector2(1.6, 0.9))
	spiegel.name = "Klospiegel"
	spiegel.position = Vector3(8.76, 1.65, 14.5)
	spiegel.rotation.y = -PI / 2.0
	zone.add_child(spiegel)
	# Auch im Spiegel sollen Wände verdecken, was dahinter liegt
	spiegel._bild.use_occlusion_culling = true
	# In einer Zeile zwischen Lampe und Rohr: Tiefer läge es hinter seiner Sprechblase
	var haende := bau.schild(Texte.alle("schild.klos")[0], Vector3(8.815, 2.40, 14.5), -90, 0.085)
	haende.width = 3.0 / haende.pixel_size
	bau.schild(Texte.alle("schild.klos")[1], Vector3(-0.8, 1.8, 15.3), 90, 0.1)
	bau.licht(Vector3(4, 2.6, 16), Color("#d8f0ff"), 1.8, 7.0)


func _deko() -> void:
	# Garderobe: Tresen längs der Westwand, dahinter die Jacken
	bau.schild(Texte.alle("schild.garderobe")[0], Vector3(-14.79, 2.55, 8.8), 90, 0.16)
	bau.kasten(Vector3(-13.4, 0, 8.7), Vector3(0.5, 1.0, 2.6), Color("#4a3040"))
	var st := bau.ding("jackenstaender", Vector3(-14.4, 0, 8.1), Vector3(0.5, 1.7, 0.5), 1, "metall_kippt")
	st.mit(Einrichtung.jackenstaender())
	var auf := bau.ding("aufsteller", Vector3(-9.8, 0, 10.6), Vector3(0.6, 1.8, 0.2), 1, "pappe")
	auf.mit(Einrichtung.aufsteller())
	for i in 7:
		zone.add_child(Bau.klotz(Vector3(-12.75 + i * 0.25, 0.1, 12), Vector3(0.2, 2.3, 0.02), Color(0.7, 0.85, 0.9, 0.5)))
	bau.kasten(Vector3(-12, 0, 13.2), Vector3(3.6, 2.6, 0.2), Color("#4a3550"))
	# Fässer und Kisten aus der Kulisse
	bau.sperre(Vector3(-11.9, 0, -11.35), Vector3(3.4, 1.0, 0.7))
	bau.sperre(Vector3(14.2, 0, -11.42), Vector3(1.1, 1.5, 0.8))
	bau.sperre(Vector3(8.7, 0, -11.4), Vector3(0.8, 1.1, 0.7))
	bau.sperre(Vector3(14.6, 0, 5.5), Vector3(0.4, 1.4, 1.3))
	# Warme Inseln: Eingang, Theke, Tische, Chill-Ecke. Farbe nur an der Tanzfläche
	bau.licht(Vector3(-11.4, 2.8, 9.6), Color("#ffb070"), 3.1, 7.0)
	bau.licht(Vector3(-12.6, 2.9, -5.5), Color("#ffa850"), 3.6, 6.5)
	bau.licht(Vector3(-12.6, 2.9, 0.2), Color("#ffa850"), 3.6, 6.5)
	bau.licht(Vector3(-13.6, 5.6, -3), Color("#ff5a4a"), 2.5, 6.5)
	bau.licht(Vector3(-13.6, 5.6, 5.5), Color("#ff5a4a"), 2.0, 6.0)
	for x: float in [-6.0, 7.0]:
		bau.licht(Vector3(x, 5.6, 10.4), Color("#ffb060"), 2.8, 7.0)
	bau.licht(Vector3(-4, 4.4, -6), Color("#b04aff"), 3.1, 9.0)
	bau.licht(Vector3(5, 4.4, -6), Color("#ff4fa0"), 3.1, 9.0)
	bau.licht(Vector3(9.5, 3.6, -6.5), Color("#2fb8c8"), 2.5, 7.0)
	bau.licht(Vector3(12.4, 2.4, 8.4), Color("#ffab4a"), 2.6, 6.5)
	for x: float in [-3.0, 3.0]:
		bau.licht(Vector3(x, 2.6, 4.8), Color("#ffbc70"), 3.4, 6.0)
	bau.licht(Vector3(-8.6, 2.5, 7.4), Color("#ffbc70"), 2.5, 5.0)
	# Vor der Theke fiel sonst alles ins Schwarze (L-GRAFIK-04)
	bau.licht(Vector3(-8.9, 3.0, 0.4), Color("#ffbc70"), 3.9, 7.0)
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
	b.mit(RaumFein.dazu("buffet"))
	b.art = "buffet"
	b.klang = "buffet_kippt"
	b.anpinkelbar = true
	zone.add_child(Vorrat.neu("buffet", Vector3(-7.0, 0.02, 7.6), false).platz(["pizza"], Vector3.ZERO))
	var pong := bau.ding("bierpong", Vector3(-9, 0, -1.4), Vector3(0.9, 0.78, 2.4), 2)
	pong.mit(Einrichtung.bierpong(pong.groesse))
	pong.mit(ClubFein.dazu("pong"))
	# Als Pappe an der Tischkante: Frei darüber schwebend verdeckte es von hier die Preistafel
	var turnier := bau.tafel(Texte.alle("schild.spiele")[0], Vector3(-8.5, 0.5, -1.4), 90, 0.13, Color("#2a211c"), Color("#b08a56"), "pappe")
	turnier.name = "Turnier"
	turnier.rotation_degrees.z = -3.0
	pong.nimm_mit(turnier)
	# Chill-Ecke
	bau.sperre(Vector3(13.6, 0, 8.4), Vector3(0.9, 0.8, 2.2))
	var couch := bau.netz("sofa", Vector3(13.6, 0, 8.4), -90)
	couch.add_child(Einrichtung.hole("sofa_flicken", 15, ClubHalle.sofa))
	couch.add_child(RaumFein.dazu("sofa"))
	var tisch := bau.ding("chilltisch", Vector3(11.8, 0, 8.4), Vector3(0.8, 0.5, 1.3), 2)
	tisch.mit(Einrichtung.chilltisch(tisch.groesse))
	# Pulver liegt nur hier, wo es auch die Tütchen gibt (L-GRAFIK-05)
	var linien := Einrichtung.hole("pulver", 16, ClubHalle.pulver)
	linien.position = Vector3(0.02, tisch.groesse.y + 0.004, -0.28)
	tisch.mit(linien)
	tisch.mit(ClubFein.dazu("chilltisch"))
	tisch.vorrat = Vorrat.neu("chill", Vector3(11.8, 0.5, 8.4)).platz(["tuetchen"], Vector3(-0.2, 0, -0.45)).platz(["tuetchen"], Vector3(0.15, 0, -0.5)).platz(["pille"], Vector3(-0.2, 0, 0.0)).platz(["pille"], Vector3(0.2, 0, -0.05)).platz(["joint"], Vector3(-0.1, 0, 0.4)).platz(["pilz"], Vector3(0.2, 0, 0.45), Werte.zahl("welt", "nachschub.chill_pilz"))
	zone.add_child(tisch.vorrat)
	bau.netz("lampe", Vector3(14.2, 0, 10.4), 0, 2.2)
	# Sie leuchtet dem Bärtigen ins Gesicht
	bau.licht(Vector3(13.3, 1.55, 9.9), Color("#ffc878"), 1.9, 3.6)
	bau.schild(Texte.text("schild.chill"), Vector3(14.795, 2.0, 8.4), -90, 0.14)
	if zone.nummer == 2:
		_hofmoebel()
	# Fass
	bau.sperre(FASS, Vector3(0.7, 1.0, 0.7))
	fass = bau.netz("fass", FASS)
	# Der Tisch daneben gehört dem Handstand
	fasstisch = bau.sperre(FASSTISCH, Vector3(1.4, TISCHHOCH, 0.86))
	var platte := Einrichtung.hole("fasstisch", 21, _fasstisch)
	platte.position = FASSTISCH
	zone.add_child(platte)
	bau.stehtisch("prahltisch", Vector3(9, 0, 6))
	bau.kasten(Vector3(9.2, 0, -2), Vector3(1.6, 0.45, 1.6), Color("#4a4460"))
	bau.schild(Texte.text("schild.podest"), Vector3(8.385, 0.25, -2), -90, 0.14)


## Bohlen auf Böcken, nass vom Bier, mit Bechern am Rand
static func _fasstisch(k: Kulisse) -> void:
	for i in 4:
		k.quader(Vector3(0, TISCHHOCH - 0.07, -0.32 + i * 0.214), Vector3(1.4, 0.07, 0.205), k.schwanke(Color("#8a5a34"), 0.12), 0.01)
	for x: float in [-0.52, 0.52]:
		for z: float in [-0.3, 0.3]:
			k.rohr(Vector3(x, 0, z * 1.15), Vector3(x, TISCHHOCH - 0.06, z * 0.5), 0.035, Color("#5a3a24"), 6)
		k.quader(Vector3(x, 0.3, 0), Vector3(0.05, 0.05, 0.5), Color("#5a3a24"))
	k.quader(Vector3(0, 0.31, 0), Vector3(1.04, 0.05, 0.05), Color("#5a3a24"))
	k.lache(Vector3(0.08, TISCHHOCH + 0.004, 0.05), 0.36, Color("#d8a03a"))
	k.lache(Vector3(-0.5, TISCHHOCH + 0.004, -0.2), 0.12, Color("#d8a03a"))
	k.becher(Vector3(0.58, TISCHHOCH, -0.28))
	k.becher(Vector3(0.6, TISCHHOCH, 0.26), Color("#c4262c"), true, 40.0)
	k.becher(Vector3(-0.6, TISCHHOCH, 0.28))
	for i in 4:
		k.becher(Vector3(0.45 + i * 0.05, 0.0, 0.62 + (i % 2) * 0.12), Color("#c4262c"), true, i * 70.0)


func _hofmoebel() -> void:
	for i in 4:
		var h := bau.stehtisch("hoftisch_%d" % (i + 1), [Vector3(18, 0, -4.4), Vector3(27.4, 0, 4.6), Vector3(26.2, 0, -2.6), Vector3(19.4, 0, 3.4)][i])
		# Zwei Bier und zwei Joints im ganzen Hof (Pflichtenheft, Kapitel 11), die anderen Tische sind schon leer getrunken
		if i < 2:
			h.vorrat = Vorrat.neu("raucherhof", h.position + Vector3.UP * 1.1).platz(["flasche_gruen"], Vector3(-0.2, 0, 0)).platz(["joint"], Vector3(0.15, 0, 0.1))
			zone.add_child(h.vorrat)
	var hof := Sache.hole_netz("aschenbecher")
	hof.position = Vector3(18.18, 1.1, -4.6)
	zone.add_child(hof)
	zone.add_child(Vorrat.neu("aschenbecher", hof.position, false).platz(["zigarette"], Vector3(0.02, 0.012, 0.02)).platz(["zigarette"], Vector3(-0.03, 0.012, -0.01)))
