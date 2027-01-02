extends Zone
## Vorplatz: Hinterhof mit Pflicht-Bier, Schlange, drei Wege durch die Tür. Pflichtenheft, Kapitel 14.

## Ort und Blickpunkt der Plätze, dazu was man dort tut. Sie stehen so, dass jeder Treffpunkt drei bis vier hat.
const PLAETZE := [
	# Feuertonne
	[-10.2, 0.4, -9, -0.5, "haende_waermen"], [-8.0, 0.6, -9, -0.5, "haende_waermen"], [-8.9, -2.0, -9, -0.5], [-11.0, 1.4, -9, -0.5, "zuprosten"],
	# Auto mit den Kästen Bier
	[8, 3.2, 9, 5], [10.4, 3.4, 9, 5, "zuprosten"], [11.8, 5.6, 9, 4], [6.0, 9.4, 9, 12],
	# Dixis
	[-15.2, 5.4, -17, 5, "frieren"], [-14.6, 6.8, -17, 7],
	# Bänke und Imbiss
	[8.4, -0.2, 9.5, -1.6, "groelen"], [13.2, -6.2, 16, -7], [13.4, -8.0, 16, -7, "telefon"],
	# Haltestelle, Straße, Park, Lieferhof
	[-2.6, 11.2, -4, 14], [-9, 5, -4, 2], [-2.4, 26.6, 3, 20, "zeigen"], [28.2, 8.2, 26, 4, "telefon"], [26.9, -2.8, 29.6, -5.5], [-24.2, 5.2, -28, 4], [-25.0, 8.6, -28, 4, "frieren"],
	# Noch frei
	[12.6, 8.0, 9, 6], [12, 12.6, 9, 8], [4.5, 7.0, 9, 5], [18.4, 26.8, 14, 22], [26.4, -8.8, 28, -5], [-10.4, 17.4, -4, 20, "frieren"], [13.2, -0.3, 12.6, -1.6], [25.6, 5.6, 26.6, 6.6, "boden_sitzen"], [26.9, 6.9, 25.6, 5.6, "boden_sitzen"], [-25.6, 5.8, -28, 3], [29.6, -8.6, 28, -5], [-12.6, 3.2, -20, 0, "zeigen"]]
## Worauf man sitzen kann: Mitte des Möbels, Drehung, Abstand der Plätze zur Mitte, Blickwinkel im Möbel, Sitzhöhe,
## Ausstieg vor (1) oder hinter (-1) dem Sitz und die Kennung, falls das Möbel umkippen kann
const SITZE := [
	# Biertische, mit dem Gesicht zum Tisch
	[Vector3(8.75, 0, -2), 90.0, [-0.55, 0.55], 0.0, 0.48, -1.0, "bierbank_1_links"], [Vector3(10.25, 0, -2), 90.0, [-0.55, 0.55], 180.0, 0.48, -1.0, "bierbank_1_rechts"],
	[Vector3(11.75, 0, -2), 90.0, [0.0], 0.0, 0.48, -1.0, "bierbank_2_links"], [Vector3(13.25, 0, -2), 90.0, [-0.55, 0.55], 180.0, 0.48, -1.0, "bierbank_2_rechts"],
	# Bänke an der Schlange und vor dem Imbiss
	[Vector3(-3.9, 0, -5.0), 12.0, [-0.55, 0.55], 0.0, 0.48, 1.0, "bierbank_schlange"], [Vector3(12.6, 0, -10.2), 78.0, [-0.55, 0.55], 0.0, 0.48, 1.0, "bierbank"],
	# Campingstühle am Auto mit dem Bier
	[Vector3(6.4, 0, 4.0), 0.0, [0.0], 90.0, 0.41, 1.0, "campingstuhl_1"], [Vector3(6.4, 0, 5.5), 0.0, [0.0], 90.0, 0.41, 1.0, "campingstuhl_2"], [Vector3(6.4, 0, 7.0), 0.0, [0.0], 90.0, 0.41, 1.0, "campingstuhl_3"],
	# Kisten an der Feuertonne
	[Vector3(-9.4, 0, 1.0), 165.0, [0.0], 0.0, 0.43, 1.0, ""], [Vector3(-7.6, 0, -1.3), -60.0, [0.0], 0.0, 0.43, 1.0, ""],
	# Bänke an der Haltestelle, im Park und an der Häuserzeile
	[Vector3(-10.6, 0, 13.6), 90.0, [-0.45, 0.45], 0.0, 0.44, 1.0, ""], [Vector3(21.5, 0, 7.2), 90.0, [-0.45, 0.45], 0.0, 0.44, 1.0, ""], [Vector3(24.2, 0, -3.0), 90.0, [-0.45, 0.45], 0.0, 0.44, 1.0, ""],
	[Vector3(17.5, 0, 27.4), 180.0, [-0.45, 0.45], 0.0, 0.44, 1.0, ""]]
## Hier bleibt frei, wer nur reden will: Clubtür, Holztor, Weg zum Anstellen, Außentreppe, Tore nach Westen und Osten, Ausgang
const GASSEN: Array[Rect2] = [Rect2(4.2, -16, 3.6, 8.5), Rect2(-14, -6.5, 3.5, 3), Rect2(-9.6, -7.6, 2, 2), Rect2(-13.6, -4, 2.4, 2.2), Rect2(-22, 8, 4, 5), Rect2(18, -1.4, 4, 4.8), Rect2(-15, 14, 2, 2)]
## Hinter die Müllinsel, an den Blumenkasten, ins Gebüsch, an den Container, an die Dixis, an den Bordstein
const KOTZORTE := [[Vector3(4.9, 0, -0.9), Vector3(3, 0, -1.6)], [Vector3(16.6, 0, -0.6), Vector3(17.6, 0, -1.8)], [Vector3(22.2, 0, 11.7), Vector3(20.9, 0, 11.7)], [Vector3(-22.9, 0, 14.4), Vector3(-21.2, 0, 14.4)],
	[Vector3(-14.4, 0, 8.6), Vector3(-17, 0, 8.6)], [Vector3(-6.4, 0, 17.0), Vector3(-6.4, 0, 19)]]

enum Lage { HINTERHOF, VORPLATZ, PRUEFUNG, FREI, KAMPF, OFFEN }

const TUER := Vector3(6, 0, -16)
const VOR_TUER := Vector3(6, 0, -10.6)
const TAFELN := 8

var lage := Lage.HINTERHOF
var kante: Kante
var strich: Strich
var tuer: Tuer
var leben: PlatzLeben
var tor: Holztor
var schlange: Schlange
var hawaii: Hawaiigast
var malte: BioBernd
var _rad: Zerstoerbar
var bier: Benutzbar
var anstellen: Benutzbar
var pruefung: Pruefung
var kofferraum: Vorrat
var maria_auto: MariaAuto
var erwischt_zahl := 0

var _tafel := 0
var _tafel_zeit := 0.0
var _getan := {}
var _gedreht := 0.0
var _letzter_blick := 0.0
var _schubs_pause := 0.0
var _kommentar := 0.0
var _neon: Label3D
var _verlaesst := false
## Sekunden, seit er aus dem Hinterhof heraus ist
var _auf_dem_platz := 0.0
var _gast_fehlt := false
var _dixi_pause := 5.0
var _dixi: Zerstoerbar
## Jemand hat gepetzt, die nächste Prüfung hat eine Frage mehr
var _gepetzt := false


func _baue() -> void:
	nummer = 1
	start = Vector3(-17, 0.02, -9.0)
	start_blick = 215.0
	schritt = "schritt_asphalt"
	boden_klang(Rect2(4.5, -15, 3, 7), "schritt_teppich")
	PlatzBoden.klaenge(self)
	ausgang = Vector3(-14, 0, 15.0)
	umwelt = bau.umgebung(Color("#100b26"), Color("#9a90b8"), 0.82, 0.006)
	bau.boden(Vector2(-20, -16), Vector2(20, 16), Color("#34343e"))
	bau.boden(Vector2(4, -19), Vector2(8, -16), Color("#281c30"))
	var haus := Color("#5a4668")
	bau.wand(Vector2(-20, -16), Vector2(20, -16), 8.0, haus, [[6.0, 2.2, 3.2]])
	# Die Westmauer ist dort niedriger, wo man vom Absatz und vom Dach auf den Platz schaut
	var west := Color("#6a5a50")
	bau.wand(Vector2(-20, -16), Vector2(-20, -4), 5.0, west)
	bau.wand(Vector2(-20, -4), Vector2(-20, -2.4), PlatzEbenen.DACH, west)
	bau.wand(Vector2(-20, -2.4), Vector2(-20, -1.5), 5.0, west)
	bau.wand(Vector2(-20, -1.5), Vector2(-20, 1.5), PlatzEbenen.DACH, west)
	bau.wand(Vector2(-20, 1.5), Vector2(-20, 16), 5.0, west, [[10.5, 4.6, 3.4]])
	bau.wand(Vector2(20, -16), Vector2(20, 16), 7.0, Color("#6a4238"), [[1.0, 3.8, 3.6]])
	Viertel.new(bau).baue()
	PlatzEbenen.new(bau).baue()
	# Höher als das Geländer der Außentreppe, sonst fällt man zurück in den Hinterhof
	bau.wand(Vector2(-20, -4), Vector2(-12, -4), 5.0, Color("#6a4a40"))
	bau.wand(Vector2(-12, -16), Vector2(-12, -4), 3.0, Color("#6a4a40"), [[-5.0, 1.9, 3.0]])
	var name_ := Leuchtschild.neu(Texte.alle("schild.eingang")[0])
	name_.position = Vector3(6, 6.85, -15.72)
	add_child(name_)
	Ton.schleife("neon_brummt", name_, "Umgebung", 14.0)
	_neon = bau.schild("▼", Vector3(6, 3.6, -15.53), 0, 0.5, Color("#ff3030"), true)
	add_child(Bau.klotz(Vector3(6, 3.33, -15.6), Vector3(0.6, 0.54, 0.06), Color("#221a28")))
	bau.tafel(Texte.alle("schild.eingang")[1], Vector3(9.75, 2.1, -15.8), 0, 0.12, Color("#f3efe9"), Color("#27304a"), "blech", 2.0)
	bau.flaeche(Vector2(4.6, -15.8), Vector2(7.4, -8), Color("#8a1a24"))
	_baue_hinterhof()
	_baue_vorplatz()
	_baue_licht()
	PlatzKulisse.stelle_auf(self)
	tuer = Tuer.neu(TUER, 2.2, 3.2)
	tuer.verschlossen = true
	tuer.geoeffnet.connect(func() -> void: _neon.modulate = Color("#40ff60"))
	add_child(tuer)
	Ton.schleife("umgebung_vorplatz", self)
	Ton.schleife("menge_gemurmel", self, "Umgebung", 0.0, Werte.zahl("ton", "gemurmel.vorplatz_db"))


func _baue_hinterhof() -> void:
	bau.sperre(Vector3(-17, 0, -11.4), Vector3(2.4, 1.25, 1.5))
	var tonne := Strassenmoebel.container()
	tonne.position = Vector3(-17, 0, -11.4)
	add_child(tonne)
	bau.tafel(Texte.alle("schild.hinterhof")[0], Vector3(-17, 0.82, -10.62), 0, 0.2, Color("#f3efe9"), Color("#2c3a34"))
	bau.tafel(Texte.alle("schild.hinterhof")[1], Vector3(-16.9, 0.46, -10.672), 0, 0.12, Color("#8a1a1c"), Color("#b08a56"), "pappe").rotation_degrees.z = -4.0
	bau.kasten(Vector3(-15, 0, -16), Vector3(1.2, 2.2, 0.5), Color("#4a4a55"))
	bau.tafel(Texte.alle("schild.hinterhof")[2], Vector3(-15, 2.5, -15.8), 0, 0.14, Color("#f3efe9"), Color("#7a2a26"), "blech", 3.0)
	_zu("notausgang", Vector3(-15, 1.1, -15.7))
	add_child(PlatzTeile.fliegen(Vector3(-17, 1.55, -11.35)))
	bau.stapel("hof_kisten", Vector3(-13.2, 0, -14.6), Vector3(1.0, 1.2, 1.0))
	bau.sperre(Vector3(-17.8, 0, -8.2), Vector3(0.8, 0.75, 0.8))
	_stelle(Platzmoebel.waschmaschine(), Vector3(-17.8, 0, -8.2), 115.0)
	bau.ding("hof_tonne", Vector3(-19.2, 0, -5.2), Vector3(0.6, 1.0, 0.6), 1, "muelleimer_kippt").mit(Strassenmoebel.tonne())
	if Spiel.stand.dauerhaft.pflichtbier:
		lage = Lage.VORPLATZ
		return
	tor = Holztor.neues()
	tor.position = Vector3(-12, 0, -5)
	add_child(tor)
	bier = Benutzbar.neu(Texte.text("wort.nehmen"), Vector3(-15, 0, -7), _nimm_bier)
	bier.hoehe = 0.1
	bier.add_child(Sache.hole_netz("flasche_gruen"))
	add_child(bier)
	bau.licht(Vector3(-15, 1.2, -7), Color("#ffd070"), 1.2, 3.0)


## Hier geht nie etwas, aber E sagt, warum
func _zu(name_: String, ort: Vector3) -> void:
	var b := Benutzbar.neu("", ort)
	b.aktiv = false
	b.grund = Texte.text("gesperrt." + name_)
	add_child(b)


func _baue_vorplatz() -> void:
	# Dixis
	for i in 2:
		var d := bau.ding("dixi_%d" % (i + 1), Vector3(-17.5, 0, 4.8 + i * 2.2), Vector3(1.2, 2.3, 1.2), int(Werte.zahl("welt", "tritte.box")), "dixi_kippt", "dixi")
		d.ueber_kante = true
		d.mit(Strassenmoebel.dixi())
		var nass := Strassenmoebel.dixi_lache()
		nass.name = "DixiLache%d" % (i + 1)
		nass.position = d.position
		nass.visible = d.kaputt
		add_child(nass)
		d.zerstoert.connect(nass.show)
		if i == 1:
			_dixi = d
	_dixi.nimm_mit(bau.tafel(Texte.alle("schild.dixi")[0], Vector3(-16.84, 1.78, 7.0), 90, 0.1, Color("#1f3f56"), Color("#e2dcc8"), "papier", 1.0))
	# Lastenrad und Klapptisch
	_rad = bau.ding("lastenrad", Vector3(-4, 0, 0.6), Vector3(0.7, 1.1, 2.0), int(Werte.zahl("welt", "tritte.tisch")), "lastenrad_kippt")
	_rad.ueber_kante = true
	_rad.mit(Strassenmoebel.lastenrad())
	_rad.nimm_mit(bau.tafel(Texte.alle("schild.lastenrad")[0], Vector3(-4, 1.4, -0.1), 180, 0.14, Color("#2a211c"), Color("#b08a56"), "pappe", 1.5))
	_rad.mit(Bau.klotz(Vector3(0, 0.5, -0.66), Vector3(0.05, 1.05, 0.04), Color("#7a5a38")))
	bau.tisch("klapptisch", Vector3(-5.8, 0, 0.8), Vector3(1.4, 0.77, 0.7), Color("#d8d0b8")).mit(Bau.klotz(Vector3(-0.2, 0.77, 0), Vector3(0.22, 0.012, 0.3), Color("#f3efe9")))
	_baue_mitte()
	# Bushaltestelle
	bau.sperre(Vector3(-4, 0, 14.6), Vector3(4.0, 2.4, 0.15))
	bau.sperre(Vector3(-4, 0, 13.9), Vector3(2.6, 0.45, 0.5))
	var halt := Strassenmoebel.haltestelle()
	halt.position = Vector3(-4, 0, 14.6)
	add_child(halt)
	bau.licht(Vector3(-4, 2.1, 13.6), Color("#ffe0b0"), 1.4, 4.0)
	bau.tafel(Texte.alle("schild.bus")[1], Vector3(-4, 1.6, 14.568), 180, 0.105, Color("#fff0c8"), Color("#8a2a6a"), "papier", 1.1)
	# Autos, das mit den Kästen Bier zuerst
	_auto(Vector3(9, 0, 6.9), "auto_rot", 0.0)
	_auto(Vector3(15, 0, 5), "auto_silber", 0.0)
	_auto(Vector3(15.6, 0, 10), "auto_kombi", 180.0)
	var blech := Scheppern.new()
	blech.position = Vector3(9, 0.9, 4.4)
	add_child(blech)
	_auto(Vector3(9.4, 0, 12.2), "auto_taxi", 90.0)
	maria_auto = MariaAuto.neu(self, Vector3(1.0, 0, 5.8), 155.0)
	add_child(maria_auto)
	bau.tafel(Texte.alle("schild.parkplatz")[1], Vector3(12, 1.45, 15.76), 180, 0.2, Color("#f3efe9"), Color("#2a4a7a"), "blech", 4.4)
	kofferraum = Vorrat.neu("kofferraum", Vector3(9, 0.8, 4.35))
	kofferraum.immer_bier = true
	for i in 4:
		kofferraum.platz(["flasche_gruen", "flasche_braun"], Vector3(-0.6 + i * 0.25, 0, 0.05 * (i % 2)))
	kofferraum.platz(["schnaps"], Vector3(0.45, 0, 0)).platz(["joint"], Vector3(0.65, 0, 0.05))
	add_child(kofferraum)
	add_child(Bau.klotz(Vector3(9, 0.68, 4.4), Vector3(1.6, 0.1, 0.7), Color("#2a2020")))
	for i in 3:
		var s := bau.ding("campingstuhl_%d" % (i + 1), Vector3(6.4, 0, 4.0 + i * 1.5), Vector3(0.6, 0.8, 0.6), 1, "metall_kippt")
		s.mit(Strassenmoebel.campingstuhl(i))
	# Imbiss
	Imbisswagen.neu(bau, Vector3(17.6, 0, -7))
	_zu("imbiss", Vector3(15.9, 1.3, -7))
	var t := bau.stehtisch("imbisstisch", Vector3(14, 0, -7))
	t.vorrat = Vorrat.neu("imbisstisch", Vector3(14, 1.1, -7)).platz(["rest"], Vector3(-0.2, 0, 0.1)).platz(["rest"], Vector3(0.05, 0, -0.2)).platz(["pommes"], Vector3(0.2, 0, 0.15))
	add_child(t.vorrat)
	# Zum Umtreten: Tisch und Bank für die Kundschaft
	bau.bierbank("bierbank", Vector3(12.6, 0, -10.2), 78.0)
	bau.fest.add_child(Muelleimer.neuer("muelleimer_imbiss", Vector3(15.4, 0, -3.4)))
	add_child(Vorrat.neu("imbissboden", Vector3(14.6, 0.02, -3.0), false).platz(["bratwurst"], Vector3(0, 0, 0)).platz(["pizza"], Vector3(-0.5, 0, 0.35)))
	bau.fest.add_child(Muelleimer.neuer("muelleimer_vorplatz", Vector3(1.0, 0, -5.4)))
	for i in 3:
		add_child(Absperrung.neu(i + 1, Vector3(-1.4, 0, [-14.0, -11.6, -9.4][i])))
	# Je eine Zigarette, die noch glimmt
	for i in 2:
		var a := bau.moebel("standaschenbecher", [Vector3(9.2, 0, -14.6), Vector3(12.9, 0, -5.2)][i])
		add_child(Vorrat.neu("standaschenbecher", a.position + Vector3.UP * 0.92, false).platz(["zigarette"], Vector3(0.03, 0, 0.03)))
	bau.tafel(Texte.alle("schild.schlange")[0], Vector3(-7.4, 1.7, -9.3), 0, 0.16, Color("#2a211c"), Color("#d8b24a"), "blech", 1.7)
	bau.sperre(Vector3(-7.4, 0, -9.35), Vector3(0.5, 1.95, 0.3))
	add_child(Bau.klotz(Vector3(-7.4, 0, -9.35), Vector3(0.07, 1.95, 0.05), Color("#5a5660")))
	add_child(Bau.klotz(Vector3(-7.4, 0, -9.35), Vector3(0.5, 0.05, 0.4), Color("#4a4650")))


## Feuertonne, Müllinsel und Biertische füllen die Mitte
func _baue_mitte() -> void:
	bau.ding("feuertonne", Vector3(-9, 0, -0.5), Vector3(0.62, 0.95, 0.62), int(Werte.zahl("welt", "tritte.tisch")), "metall_kippt").mit(Platzmoebel.feuertonne())
	var feuer := Feuer.new()
	feuer.oben = 0.9
	feuer.hoch = 0.6
	feuer.halb = Vector2(0.2, 0.2)
	feuer.position = Vector3(-9, 0, -0.5)
	add_child(feuer)
	# Es gehört dahin: Davor rennt niemand weg, und niemand löscht es
	feuer.remove_from_group("feuer")
	for i in 3:
		var p: Array = [[-10.4, -1.2, 40.0], [-9.4, 1.0, 100.0], [-7.6, -1.3, -30.0]][i]
		var sitz := bau.sperre(Vector3(p[0], 0, p[1]), Vector3(0.62, 0.43, 0.44))
		sitz.rotation_degrees.y = p[2]
		sitz.add_child(Platzmoebel.kistensitz(i))
	bau.sperre(Vector3(3, 0, -1.6), Vector3(2.7, 0.5, 2.7))
	bau.sperre(Vector3(3, 0, -1.6), Vector3(0.4, 2.6, 0.4))
	_stelle(Platzmoebel.muellinsel(), Vector3(3, 0, -1.6))
	bau.tafel(Texte.alle("schild.muellinsel")[0], Vector3(3.0, 1.0, -0.36), 0, 0.13, Color("#f3efe9"), Color("#2a5a8a"), "blech", 1.5)
	for i in 2:
		var x := 9.5 + i * 3.0
		bau.ding("biertisch_%d" % (i + 1), Vector3(x, 0, -2), Vector3(0.6, 0.77, 2.2), int(Werte.zahl("welt", "tritte.tisch")), "tisch_kippt").mit(Platzmoebel.biertisch(i))
		for s: float in [-0.75, 0.75]:
			bau.bierbank("bierbank_%d_%s" % [i + 1, "links" if s < 0 else "rechts"], Vector3(x + s, 0, -2), 90.0)
	bau.ding("bollerwagen", Vector3(-7.8, 0, -4.4), Vector3(0.75, 0.75, 1.2), 1, "tisch_kippt").mit(Strassenkram.bollerwagen())
	bau.bierbank("bierbank_schlange", Vector3(-3.9, 0, -5.0), 12.0)
	bau.ding("malerleiter", Vector3(-8.7, 0, -12.9), Vector3(0.6, 1.9, 0.9), 1, "metall_kippt").mit(Strassenkram.malerleiter())
	bau.sperre(Vector3(11.3, 0, 2.1), Vector3(2.4, 0.77, 1.3))
	_stelle(Strassenkram.tischtennis(), Vector3(11.3, 0, 2.1))
	bau.sperre(Vector3(-1.9, 0, -1.9), Vector3(1.0, 2.9, 1.0))
	_stelle(Platzmoebel.litfasssaeule(), Vector3(-1.9, 0, -1.9))
	bau.ding("einkaufswagen", Vector3(-1.0, 0, 10.4), Vector3(0.6, 1.0, 0.9), 1, "metall_kippt").mit(Platzmoebel.einkaufswagen())
	bau.sperre(Vector3(4.5, 0, 13.4), Vector3(2.6, 1.0, 1.5))
	_stelle(Platzmoebel.fahrradleichen(), Vector3(4.5, 0, 13.4))
	bau.stapel("pfandkisten", Vector3(-17.3, 0, 0.4), Vector3(1.2, 1.3, 1.0), Color("#8a5a2a"))
	bau.sperre(Vector3(-16.4, 0, 12.6), Vector3(0.24, 0.9, 0.24))
	_stelle(Platzmoebel.poller(6.0), Vector3(-16.4, 0, 12.6))
	bau.moebel("blumenkasten", Vector3(17.6, 0, -1.8))


func _stelle(n: Node3D, ort: Vector3, dreh := 0.0) -> void:
	n.position = ort
	n.rotation_degrees.y = dreh
	add_child(n)


## Der Kasten ist flacher als das Auto, damit man Flaschen vom Dach und aus dem Kofferraum sieht
func _auto(ort: Vector3, modell: String, dreh: float) -> void:
	var b := bau.sperre(ort, Vector3(2.0, 1.3, 4.1))
	b.rotation_degrees.y = dreh
	b.add_child(Sache.hole_netz(modell))
	b.add_child(Strassenmoebel.autoteile(modell))


func _baue_licht() -> void:
	var mond := DirectionalLight3D.new()
	mond.rotation_degrees = Vector3(-55, 35, 0)
	mond.light_color = Color("#9fb0ff")
	mond.light_energy = 0.55
	mond.shadow_enabled = true
	# Zwei Stufen bis zur Straße reichen, dahinter wirft nichts mehr sichtbar Schatten
	mond.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
	mond.directional_shadow_max_distance = 48.0
	mond.directional_shadow_split_1 = 0.28
	mond.add_to_group("hauptlicht")
	add_child(mond)
	bau.licht(Vector3(6, 4.2, -13.5), Color("#ff4fb8"), 4.0, 9.0)
	bau.licht(Vector3(-15, 3.4, -9), Color("#ffb060"), 3.4, 9.0)
	bau.licht(Vector3(13.5, 3.6, 8.5), Color("#ffb878"), 2.6, 9.0)
	bau.licht(Vector3(-17.5, 3.0, 11), Color("#ff9a6a"), 2.2, 8.0)
	for p: Vector3 in [Vector3(-7, 4.6, 12), Vector3(8, 4.6, 1.5), Vector3(-12, 4.6, 2)]:
		bau.moebel("laterne", Vector3(p.x, 0, p.z))
		bau.licht(p, Color("#ffc27a"), 5.2, 12.0)


func _bevoelkere() -> void:
	Fundessen.verteile(self)
	Waffenplatz.stelle_auf(self)
	Revier.stelle_auf(self)
	# Zuerst die mit festem Platz, danach verteilen sich die Gesichter der Gäste
	leben = PlatzLeben.neu(self)
	add_child(leben)
	leben.baue()
	kante = Kante.new()
	strich = Strich.new()
	kante.partner = strich
	strich.partner = kante
	for p: Array in [[kante, Vector3(4, 0, -13)], [strich, Vector3(8, 0, -13)]]:
		p[0].position = p[1]
		p[0].posten = p[1]
		p[0].rotation.y = PI
		p[0].schaut = p[1] + Vector3(0, 0, 5)
		sprecher[p[0].name_text] = p[0]
		add_child(p[0])
		p[0].besiegt.connect(_tuersteher_besiegt)
	schlange = Schlange.new()
	schlange.position = Vector3(-2, 0, -10)
	for o: Vector2 in [Vector2(2.4, -12.8), Vector2(0.4, -12.8), Vector2(-1.6, -12.8), Vector2(-3.8, -12.8), Vector2(-4.4, -10.5), Vector2(-2.4, -10.5),
			Vector2(-0.4, -10.5), Vector2(1.8, -10.5), Vector2(1.6, -8.2), Vector2(-1.2, -8.0), Vector2(-4.0, -7.6), Vector2(-7.0, -7.0)]:
		schlange.plaetze.append(platz(o.x, o.y, 6, -14))
	add_child(schlange)
	schlange.schlaegerei.connect(_schlaegerei)
	schlange.vorbei.connect(_schlaegerei_vorbei)
	for i in 11:
		var g := Gast.neu("", schlange.plaetze[i].ort)
		g.gib_etwas()
		schlange.stelle_an(g, true)
	hawaii = Hawaiigast.neuer()
	hawaii.set_meta("schlange", true)
	hawaii.hemd_weg.connect(hemd_genommen)
	schlange.hawaii = hawaii
	stelle_gast(schlange.plaetze[-1], hawaii)
	malte = BioBernd.neuer()
	stelle_gast(platz(-4.6, 2.6, -4, 8), malte)
	_rad.zerstoert.connect(func() -> void:
		if is_instance_valid(malte) and Spiel.fistus and Spiel.fistus.kann_steuern():
			malte.provoziert())
	# Eine Tätigkeit gehört zum Platz, nicht zu dem, der gerade dort steht. Die ersten sind von Anfang an besetzt.
	for p: Array in PLAETZE:
		plaetze.append(platz(p[0], p[1], p[2], p[3], p[4] if p.size() > 4 else ""))
	var sitze := Gesellschaft.sitzplaetze(get_tree(), SITZE)
	plaetze.append_array(sitze)
	# Jeder dritte sitzt von Anfang an
	for i in 22:
		stelle_gast(sitze[(i / 3) * 3 % sitze.size() + i / 15] if i % 3 == 2 else plaetze[i - i / 3])
	var g := Gesellschaft.neu(self)
	g.gassen = GASSEN
	g.kotzorte = KOTZORTE
	add_child(g)
	sollzahl = int(Werte.zahl("zonen", "zone1.gaeste") - Werte.zahl("zonen", "zone1.schlange"))
	anstellen = Benutzbar.neu(Texte.text("wort.anstellen"), Vector3(-8.6, 0, -6.6), _stelle_dich_an)
	anstellen.hoehe = 1.1
	add_child(anstellen)
	Ereignisse.schandtat.connect(_bei_schandtat)
	Spiel.koerper.ruelpst.connect(func() -> void: _pruefungsfehler())
	Spiel.koerper.macht_in_die_hose.connect(func() -> void: _pruefungsfehler())
	Ton.musik("techno")
	var hoeren := Hoerraum.neu(Werte.zahl("ton", "raum.draussen"))
	hoeren.notausgang = Vector3(-15, 0, -15)
	add_child(hoeren)
	if Spiel.ist_frei():
		_ohne_einlass()
		return
	var f := Spiel.fistus
	f.gehalten = true
	get_tree().create_timer(Werte.zahl("zonen", "hinterhof.klettern"), false).timeout.connect(_ist_geklettert)


## Freies Spiel: Kai und Jannik feiern drinnen, die Tür steht offen, und niemand muss sich mehr anstellen
func _ohne_einlass() -> void:
	for t: Tuersteher in [kante, strich]:
		t.liegt = true
		t.visible = false
		t.collision_layer = 0
		t.collision_mask = 0
		t.remove_from_group("figuren")
		t.process_mode = Node.PROCESS_MODE_DISABLED
	lage = Lage.OFFEN
	schlange.gesperrt = true
	tuer.verschlossen = false
	tuer.oeffne()


func _ist_geklettert() -> void:
	if Spiel.fistus and Spiel.fistus.gehalten:
		Spiel.fistus.gehalten = false
		Spiel.fistus.sagt(Texte.zufall("fistus.container"))


func zaehle_gaeste() -> int:
	return super() - get_tree().get_nodes_in_group("figuren").filter(func(k: Kaempfer) -> bool: return k.has_meta("schlange") and k.kennung.is_empty() and not k.liegt and not k.tut in [Gast.Tut.GEHT, Gast.Tut.FLIEHT]).size()


func hat_hemd() -> bool:
	return "hawaiihemd" in Spiel.stand.kleidung


func hemd_genommen() -> void:
	Spiel.stand.merke(Spiel.stand.kleidung, "hawaiihemd")
	krawatte.hinweis("anstellen", true)


func hawaii_zurueck(h: Hawaiigast) -> void:
	h.nimm_platz(schlange.plaetze[-1])


func gegner_name() -> String:
	return "tuersteher" if lage == Lage.KAMPF else "zwischen" if zwischen and zwischen.kaempft() else ""


func darf_lernen() -> bool:
	return super() and lage != Lage.PRUEFUNG and Spiel.stand.dauerhaft.pflichtbier


# --- Zwischenkampf --------------------------------------------------------

## Vor Prüfung und Türstehern, egal auf welchem Weg er hinein will
func zwischenkampf_faellig(gefordert: bool) -> String:
	if lage != Lage.VORPLATZ or not zwischen.steht_aus(["vorplatz"]) or schlange.lage != Schlange.Lage.RUHIG or leben.spielt() or _verlaesst:
		return ""
	if gefordert or _auf_dem_platz >= Werte.zahl("zwischenkampf", "vorplatz.spaetestens"):
		return "vorplatz"
	if _auf_dem_platz < Werte.zahl("zwischenkampf", "vorplatz.ab"):
		return ""
	var nah := Werte.zahl("zwischenkampf", "vorplatz.nah")
	return "vorplatz" if [anstellen, kante, schlange].any(func(n: Node3D) -> bool: return fistus_nah(n.global_position, nah)) else ""


## Erst der Gast, dann alles andere am Eingang. Wer es trotzdem versucht, lockt ihn an.
func _erst_der_gast() -> bool:
	if not zwischen or not zwischen.steht_aus(["vorplatz"]):
		return false
	zwischen.fordere()
	if not zwischen.laeuft() and not Ton.redet(kante):
		kante.sagt(Texte.zufall("tuersteher.erst_der"))
	return true


# --- Hinterhof ------------------------------------------------------------

func _nimm_bier() -> void:
	Spiel.fistus.haende.greife(Werte.zahl("welt", "klauen.tisch"), func() -> void:
		if not is_instance_valid(bier) or not bier.aktiv:
			return
		bier.aktiv = false
		bier.visible = false
		var s := Sache.neu("flasche_gruen")
		s.pflicht = true
		s.portionen = 1
		Spiel.fistus.haende.nimm(s))


func _hinterhof(delta: float) -> void:
	var f := Spiel.fistus
	_gedreht += absf(angle_difference(_letzter_blick, f.rotation.y))
	_letzter_blick = f.rotation.y
	if _gedreht > 0.4:
		_getan[1] = true
	for p: Array in [[2, "vor"], [2, "links"], [2, "rechts"], [2, "zurueck"], [4, "schlagen"], [5, "treten"], [6, "ausweichen"]]:
		if Input.is_action_just_pressed(p[1]):
			_getan[p[0]] = true
	if Input.is_action_pressed("rennen") and Vector2(f.velocity.x, f.velocity.z).length() > 4.0:
		_getan[3] = true
	if Spiel.hand and Spiel.hand.pflicht:
		# Wer das Bier schon hat, braucht die Tafeln davor nicht mehr
		if _tafel < 7:
			_tafel = 7
			_tafel_zeit = 99.0
		_getan[7] = true
	if Spiel.stand.dauerhaft.pflichtbier:
		_getan[7] = true
		_getan[8] = true
	_tafel_zeit += delta
	if _tafel == 0 or (_tafel <= TAFELN and _getan.get(_tafel, false) and _tafel_zeit >= Werte.zahl("zonen", "hinterhof.tafel")):
		_tafel += 1
		_tafel_zeit = 0.0
		Ereignisse.tafel.emit(Texte.text("tafel.%d" % _tafel) if _tafel <= TAFELN else "")
		if _tafel > TAFELN:
			var l := Kappenschild.neu("{taste:treten}  " + Texte.text("wort.eintreten"), 0.2, Color("#ffe08a"))
			l.position = Vector3(-12.25, 2.0, -5)
			l.rotation_degrees.y = -90
			add_child(l)
			tor.zerstoert.connect(l.queue_free)
	if tor.kaputt:
		lage = Lage.VORPLATZ


## Die Marke bleibt immer da und zeigt auf das, was die Aufgabe oben links nennt.
## Vor dem Club gibt es mehrere Wege hinein, geführt wird der mit dem Hemd.
func wegziel() -> Vector3:
	if zwischen and zwischen.laeuft():
		return super()
	match _aufgabe_name():
		"bier":
			return bier.global_position + Vector3.UP * 0.7
		"trinken", "tor":
			return tor.global_position + Vector3.UP * 2.7 if tor else VOR_TUER + Vector3.UP * 2.0
		"pruefung", "tuersteher":
			# Über dem roten Zeichen des Gegners
			return kante.kopf() + Vector3.UP * 0.95
		"anstellen", "verfolgt":
			return anstellen.global_position + Vector3.UP * 1.6
		"aufhetzen":
			return schlange.global_position + Vector3.UP * 2.3
		"einlass", "hemd":
			if is_instance_valid(hawaii):
				return hawaii.hemd_ort()
	return tuer.global_position + Vector3.UP * 2.0


func aufgabe() -> String:
	if zwischen and zwischen.laeuft():
		return zwischen.aufgabe()
	var name_ := _aufgabe_name()
	var text := Texte.text("aufgabe." + name_)
	return text % _rest_provokationen() if name_ == "aufhetzen" else text


func _aufgabe_name() -> String:
	if lage == Lage.HINTERHOF:
		if Spiel.stand.dauerhaft.pflichtbier:
			return "tor"
		return "trinken" if Spiel.hand and Spiel.hand.pflicht else "bier"
	if lage == Lage.PRUEFUNG:
		return "pruefung"
	if lage == Lage.KAMPF:
		return "tuersteher"
	if lage == Lage.FREI:
		return "lauf"
	if _eingang_frei() or lage == Lage.OFFEN:
		return "hinein"
	if schlange.lage == Schlange.Lage.GLEICH:
		return "gleich"
	if hat_hemd():
		return "verfolgt" if _verfolgt() else "anstellen"
	if is_instance_valid(hawaii) and (hawaii.liegt or is_instance_valid(hawaii.liegendes)):
		return "hemd"
	if schlange.lage == Schlange.Lage.RUHIG and schlange.provokationen > 0 and schlange.genug_da():
		return "aufhetzen"
	# Einmal geflogen: Jetzt will er es den beiden zeigen. Hemd und Aufhetzen gehen weiter.
	return "tuersteher" if erwischt_zahl > 0 else "einlass"


func _rest_provokationen() -> int:
	return int(Werte.zahl("zonen", "aufhetzen.provokationen")) - schlange.provokationen


## Was gerade nicht geht, nennt bei E seinen Grund
func _setze_gruende() -> void:
	tuer.grund = Texte.text("gesperrt.clubtuer_kampf" if lage == Lage.KAMPF else "gesperrt.clubtuer")
	var warum := ""
	if lage == Lage.VORPLATZ and _verfolgt():
		warum = "verfolgt"
	elif schlange.lage != Schlange.Lage.RUHIG:
		warum = "schlaegerei"
	elif lage == Lage.KAMPF:
		warum = "tuersteher"
	elif lage == Lage.OFFEN:
		warum = "offen"
	elif zwischen.laeuft():
		warum = "zwischen"
	anstellen.aktiv = warum.is_empty()
	anstellen.grund = "" if warum.is_empty() else Texte.text("gesperrt.anstellen_" + warum)


# --- Tür ------------------------------------------------------------------

func _ablauf(delta: float) -> void:
	var f := Spiel.fistus
	if f == null or Spiel.szene != null or _verlaesst:
		return
	_schubs_pause -= delta
	_kommentar -= delta
	if lage == Lage.HINTERHOF:
		_hinterhof(delta)
		return
	_auf_dem_platz += delta
	# Solange der Gast fehlt, zählt das Aufhetzen nicht
	if zwischen.steht_aus(["vorplatz"]) != _gast_fehlt:
		_gast_fehlt = not _gast_fehlt
		schlange.gesperrt = _gast_fehlt or lage == Lage.KAMPF
	_setze_gruende()
	_hinweise(f)
	_dixi_rede(delta)
	_hol_zurueck(f)
	var weit := Kaempfer.weit(f.global_position, TUER)
	if lage == Lage.VORPLATZ and weit < 17.0 and weit > 7.0 and not _verfolgt() and schlange.lage == Schlange.Lage.RUHIG and not zwischen.laeuft():
		leben.beginne_vorspiel()
	if freies_spiel == null and _eingang_frei() and f.global_position.z < TUER.z - 0.5 and absf(f.global_position.x - TUER.x) < 2.0:
		_hinein()
		return
	if lage == Lage.VORPLATZ and _schubs_pause <= 0.0 and absf(f.global_position.x - TUER.x) < 3.0 and f.global_position.z < -12.4:
		_schubse(f, "tuersteher.anstellen" if hat_hemd() else "tuersteher.weg")


## Wer beim Zufallen in der Türnische steckt oder sonst wie aus der Karte rutscht, käme nie wieder heraus.
func _hol_zurueck(f: Fistus) -> void:
	var o := f.global_position
	if not tuer.offen and o.z < TUER.z - 0.15 and absf(o.x - TUER.x) < 2.2:
		f.global_position = VOR_TUER + Vector3(0, 0, -1.6)
		f.velocity = Vector3.ZERO
	elif o.y < -4.0:
		setze_an_container()


func _schubse(f: Fistus, texte: String) -> void:
	_schubs_pause = 1.5
	f.brich_ab()
	f.stosse(Vector3(0, 0, 1) * Werte.zahl("zonen", "pruefung.wegschubsen") * 5.0)
	kante.figur.spiele("schieben", 0.7)
	Ton.spiele("schlag_leicht", f.global_position)
	kante.sagt(Texte.zufall(texte))


## Während des Vorspiels steht die Tür für einen anderen offen
func _eingang_frei() -> bool:
	return tuer.offen and not leben.spielt()


func _hinein() -> void:
	_verlaesst = true
	Spiel.stand.kleidung.erase("hawaiihemd")
	Spiel.stand.merker["geschmuggelt"] = not Spiel.stand.merker.tuersteher_besiegt
	Spiel.betrete(2)


func _verfolgt() -> bool:
	return Spiel.kampf.angreifer() > 0


## Für den Testspieler: Der nächste Gast, der hinter Fistus her ist
func _verfolger() -> Gast:
	var bester: Gast = null
	if _verfolgt():
		for k: Kaempfer in get_tree().get_nodes_in_group("figuren"):
			if k is Gast and k.wuetend and not k.liegt and (bester == null or k.abstand(Spiel.fistus) < bester.abstand(Spiel.fistus)):
				bester = k
	return bester


func _stelle_dich_an() -> void:
	var f := Spiel.fistus
	if lage != Lage.VORPLATZ or _verfolgt() or schlange.lage != Schlange.Lage.RUHIG or f.angriffe.gepackter or _erst_der_gast():
		return
	f.global_position = VOR_TUER
	f.velocity = Vector3.ZERO
	f.schaue_an(Vector3(6, 1.7, -13))
	if not hat_hemd():
		_schubse(f, "tuersteher.weg")
		return
	f.sagt(Texte.text("fistus.anstellen"))
	lage = Lage.PRUEFUNG
	f.in_pruefung = true
	Spiel.koerper.steht_still = true
	pruefung = Pruefung.new()
	pruefung.zusatz = 1 if _gepetzt else 0
	_gepetzt = false
	if krawatte.darf("pruefung"):
		krawatte.hinweis("pruefung", true)
		# Solange sie redet, übt er schon mal mit der Waage
		pruefung.vorlauf = 2.2 + 0.05 * Texte.mit_tasten(Texte.text("hinweis.pruefung")).length()
	pruefung.fertig.connect(_pruefung_vorbei)
	add_child(pruefung)


func maus_bewegt(waagerecht: float) -> void:
	if pruefung:
		# drehe liefert rad, die Waage rechnet 0,05° je Pixel
		var pixel := waagerecht / Werte.zahl("fistus", "kamera.maus")
		pruefung.waage.ziehe(pixel * Werte.zahl("zonen", "pruefung.maus"))


func _pruefungsfehler() -> void:
	if pruefung:
		pruefung.zaehle_fehler()


func _ende_der_pruefung() -> void:
	if pruefung:
		pruefung.queue_free()
		pruefung = null
	Spiel.fistus.in_pruefung = false
	Spiel.koerper.steht_still = false


## Ziegelwand unter dem Lüftungskasten. Gerüchte kommen hier nur im freien Spiel an
func ruf_stellen() -> Array[Dictionary]:
	return [{"ort": Vector3(-15.5, 1.65, -4.25), "dreh": 180.0}]


func _pruefung_vorbei(bestanden: bool) -> void:
	_ende_der_pruefung()
	if lage != Lage.PRUEFUNG:
		return
	lage = Lage.VORPLATZ
	if not bestanden:
		if schlange.lage == Schlange.Lage.RUHIG:
			tuer.schliesse()
		erwischt()
		return
	lage = Lage.OFFEN
	ruf.melde("thomas")
	kante.sagt(Texte.zufall("tuersteher.bestanden"))
	Spiel.fistus.sagt(Texte.text("fistus.bestanden"))
	_gib_tuer_frei()


func _gib_tuer_frei() -> void:
	tuer.verschlossen = false
	tuer.oeffne()


## Einmal heißt Container, zweimal Kampf. Alle Wege zählen zusammen.
func erwischt() -> void:
	erwischt_zahl += 1
	if erwischt_zahl >= 2:
		beginne_kampf()
	else:
		await Containerwurf.new().starte(self)
		if is_inside_tree():
			_stell_trost_hin()
			await Aufrappeln.new().starte(self)


func setze_an_container() -> void:
	var f := Spiel.fistus
	f.global_position = start
	f.velocity = Vector3.ZERO
	f.rotation.y = deg_to_rad(start_blick)
	f.neigung = 0.0
	Spiel.koerper.behalte_pegel(Spiel.koerper.pegel)


## Zwei Flaschen, die jemand neben dem Container vergessen hat: Das neue Ziel verlangt noch einen Schluck
func _stell_trost_hin() -> void:
	if has_node("Trost"):
		return
	var v := Vorrat.neu("kasten", Vector3(-15.55, 0.02, -10.7))
	v.name = "Trost"
	v.platz(["flasche_braun"], Vector3(-0.1, 0, 0.05))
	v.platz(["flasche_braun"], Vector3(0.12, 0, -0.04))
	add_child(v)


## Vor den beiden Türstehern. Sie sind geladen, der nächste Fehler gibt wieder Prügel, die anderen Wege gehen auch.
func _ab_zwischenspeicher(_kennung: String) -> void:
	erwischt_zahl = 1
	Spiel.fistus.gehalten = false
	stelle_ab(Vector3(6, 0, -4.4), Vector3(6, 0, -16), Vector3(4.6, 0, -4.6))


# --- Aufhetzen ------------------------------------------------------------

func _schlaegerei() -> void:
	if lage != Lage.VORPLATZ:
		return
	lage = Lage.FREI
	kante.posten = Vector3(-1, 0, -9.4)
	strich.posten = Vector3(-3, 0, -11.6)
	krawatte.sage(Texte.text("krawatte.lauf"), 0, true)
	_gib_tuer_frei()


func _schlaegerei_vorbei() -> void:
	if lage != Lage.FREI or _verlaesst:
		return
	lage = Lage.VORPLATZ
	kante.posten = Vector3(4, 0, -13)
	strich.posten = Vector3(8, 0, -13)
	tuer.schliesse()
	tuer.verschlossen = true
	_neon.modulate = Color("#ff3030")
	if fistus_nah(TUER, Werte.zahl("zonen", "aufhetzen.erwischt")):
		erwischt()


# --- Kampf ----------------------------------------------------------------

func beginne_kampf() -> void:
	if lage == Lage.KAMPF or _erst_der_gast():
		return
	Spiel.kampf.raeume_buehne()
	_ende_der_pruefung()
	lage = Lage.KAMPF
	zwischenspeicher("tuersteher")
	schlange.gesperrt = true
	tuer.schliesse()
	tuer.verschlossen = true
	_neon.modulate = Color("#ff3030")
	kante.beginne_kampf()
	strich.beginne_kampf()
	strich.sagt(Texte.zufall("tuersteher.streit"))
	krawatte.hinweis("kante", true)
	Ton.musik("techno_kampf")


func _tuersteher_besiegt() -> void:
	lage = Lage.OFFEN
	Spiel.stand.merker["tuersteher_besiegt"] = true
	ruf.melde("tuersteher")
	Spiel.stand.dauerhaft.niederlagen.erase("tuersteher")
	tuer.verschlossen = false
	_neon.modulate = Color("#40ff60")
	Ton.musik("techno")


func tuersteher_beleidigt() -> void:
	if lage == Lage.PRUEFUNG:
		pruefung.zaehle_fehler()
	else:
		kante.sagt(Texte.zufall("tuersteher.beleidigt"))
		kante.figur.spiele("beleidigen", 0.0, "oben")


func _bei_schandtat(art: String, ort: Vector3, opfer: Node) -> void:
	# Mitten auf dem Vorplatz riecht er, wenn jemand an seine Tomaten geht
	if art in ["pinkeln", "feuer"] and Kaempfer.weit(ort, Vector3(27, 0, -13.4)) < 3.4 and is_instance_valid(malte):
		malte.provoziert()
	if lage == Lage.PRUEFUNG and art == "beleidigen" and not opfer is Tuersteher:
		pruefung.zaehle_fehler()
	elif _kommentar <= 0.0 and lage == Lage.VORPLATZ and ort.distance_to(kante.global_position) < 12.0 and not opfer is Tuersteher:
		_kommentar = 25.0
		var alle := Texte.alle("tuersteher.schandtat")
		kante.sagt(alle[1] if art == "pinkeln" else alle[0])


func petzziel(ort: Vector3) -> Kaempfer:
	if lage in [Lage.KAMPF, Lage.OFFEN] or kante.liegt:
		return null
	return kante if kante.global_position.distance_to(ort) < strich.global_position.distance_to(ort) else strich


func gepetzt(_wer: Gast, bei: Kaempfer) -> void:
	_gepetzt = true
	bei.sagt(Texte.text("tuersteher.petzen"))
	for t: Tuersteher in [kante, strich]:
		t.mustere(Werte.zahl("figuren", "petzen.mustern"))


func ort_der_schlaegerei() -> Vector3:
	return schlange.global_position if schlange.lage in [Schlange.Lage.PRUEGELT, Schlange.Lage.NACHLAUF] else Vector3.INF


# --- Drumherum ------------------------------------------------------------

func _hinweise(f: Fistus) -> void:
	if f.global_position.distance_to(kofferraum.global_position) < 8.0 and f.sieht(kofferraum):
		krawatte.hinweis("kofferraum")
	if not hat_hemd() and lage == Lage.VORPLATZ:
		if fistus_nah(TUER, 6.0):
			krawatte.hinweis("hemd")
		if is_instance_valid(hawaii) and hawaii.hat_hemd and not hawaii.liegt and fistus_nah(hawaii.global_position, 5.0):
			krawatte.hinweis("hawaiigast")


func _dixi_rede(delta: float) -> void:
	_dixi_pause -= delta
	if _dixi_pause > 0.0 or not fistus_nah(_dixi.global_position, 7.0):
		return
	_dixi_pause = Spiel.zufall.randf_range(9.0, 15.0)
	if not _dixi.has_node("Mann"):
		var m := Node3D.new()
		m.name = "Mann"
		m.set_script(load("res://skripte/figuren/stimme.gd"))
		m.stimme = "kabine"
		m.stimmhoehe = 0.9
		_dixi.add_child(m)
	Ereignisse.sprechblase.emit(_dixi.get_node("Mann"), Texte.zufall("dixi.liegt" if _dixi.kaputt else "dixi.mann"), 0.0)


# --- Testspieler ----------------------------------------------------------

func naechstes_ziel() -> Dictionary:
	if freies_spiel:
		return freies_spiel.testziel()
	if lage == Lage.HINTERHOF:
		return _ziel_hinterhof()
	var gast := zwischen.ziel() if zwischen else {}
	if not gast.is_empty():
		return gast
	if _eingang_frei():
		return {"name": "durch die Tür", "tat": "gehen", "ort": Vector3(6, 0, -17.4)}
	if lage == Lage.PRUEFUNG:
		return {"name": "Prüfung Frage %d" % pruefung._nummer, "tat": "pruefung", "pruefung": pruefung}
	if lage == Lage.KAMPF:
		return {"name": "Kampf gegen Jannik %d" % int(kante.leben / 50.0), "tat": "schlagen", "ziel": kante, "boss": true}
	if lage == Lage.OFFEN:
		return {"name": "Tür öffnen", "tat": "benutzen", "ziel": tuer}
	match Aufruf.wert("weg"):
		"aufhetzen" when _verfolger() != null:
			return {"name": "Verfolger hauen", "tat": "schlagen", "ziel": _verfolger()}
		"kampf":
			return {"name": "Jannik hauen", "tat": "schlagen", "ziel": kante}
		"aufhetzen":
			var g := schlange.gaeste().filter(func(k: Gast) -> bool: return k != hawaii and not k.wuetend)
			if schlange.lage != Schlange.Lage.RUHIG or g.is_empty():
				return {"name": "Tür abwarten %d" % schlange.lage, "tat": "gehen", "ort": Vector3(6, 0, -10.5)}
			return {"name": "Schlange ärgern %d" % schlange.provokationen, "tat": "beleidigen", "ziel": g[schlange.provokationen % g.size()]}
	if hat_hemd():
		if _verfolger() != null:
			return {"name": "Verfolger hauen", "tat": "schlagen", "ziel": _verfolger()}
		# Unter Bier rülpst er, und jeder Rülpser ist in der Prüfung ein Fehler
		if Spiel.koerper.hat("bier"):
			return {"name": "Bier abklingen lassen", "tat": "warten", "eilig": true}
		return {"name": "Anstellen", "tat": "benutzen", "ziel": anstellen, "eilig": true}
	if hawaii.liegt or is_instance_valid(hawaii.liegendes):
		return {"name": "Hemd nehmen", "tat": "benutzen", "ziel": hawaii.hemd_ziel()}
	return {"name": "Hawaiigast hauen %d" % int(hawaii.leben / 10.0), "tat": "schlagen", "ziel": hawaii}


func _ziel_hinterhof() -> Dictionary:
	var name_ := "Tafel %d" % _tafel
	match _tafel:
		1: return {"name": name_, "tat": "umsehen"}
		2: return {"name": name_, "tat": "taste", "taste": "vor"}
		3: return {"name": name_, "tat": "gehen", "ort": Vector3(-14, 0, -12.5) if fmod(_tafel_zeit, 4.0) < 2.0 else Vector3(-18, 0, -6)}
		4: return {"name": name_, "tat": "taste", "taste": "schlagen"}
		5: return {"name": name_, "tat": "taste", "taste": "treten"}
		6: return {"name": name_, "tat": "taste", "taste": "ausweichen"}
		7: return {"name": name_, "tat": "benutzen", "ziel": bier}
		8: return {"name": name_, "tat": "taste", "taste": "konsumieren"}
	return {"name": "Tor eintreten", "tat": "treten", "ziel": tor}


func starte_boss(_name: String, _phase: int) -> void:
	Zwischenkampf.gilt_als_besiegt(["vorplatz"])
	Spiel.fistus.global_position = kante.global_position + Vector3(0, 0, 3.0)
	Spiel.fistus.schaue_an(kante.mitte())
	beginne_kampf()
