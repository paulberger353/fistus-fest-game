extends Zone
## Der Club: Theke mit Ralle, Prügelei auf der Tanzfläche, Brösel vor der Backstage-Tür. Pflichtenheft, Kapitel 14.

const TANZ := Rect2(-6, -8, 12, 10)
const TANZMITTE := Vector3(0, 0, -3)
## Bierkästen rund um Albrechts Kampfplatz: Einer ist immer weit genug weg von ihm, um in Ruhe zu trinken
const BIERSTELLEN: Array[Vector3] = [Vector3(7.6, 0, -6.2), Vector3(14.5, 0, -4.2), Vector3(7.25, 0, 2.2), Vector3(14.5, 0, 3.4), Vector3(-7.25, 0, -8.4)]

## Zeilen wie in Gesellschaft.sitzplaetze: Biertische im Hof, Bänke an der Nordmauer, Stammstück am Feuer, Sessel in der Spielecke, Bank auf der Empore
const HOFSITZE := [[Vector3(20.65, 0, 7.6), 90.0, [0.55, -0.55], 0.0, 0.48, -1.0, "biertischbank_1_1"], [Vector3(22.15, 0, 7.6), 90.0, [-0.05], 180.0, 0.48, -1.0, "biertischbank_1_2"],
	[Vector3(24.25, 0, 7.6), 90.0, [0.4], 0.0, 0.48, -1.0, "biertischbank_2_1"], [Vector3(25.75, 0, 7.6), 90.0, [0.55, -0.55], 180.0, 0.48, -1.0, "biertischbank_2_2"]]
const SITZE := [[Vector3(19.6, 0, -6.2), 0.0, [-0.55, 0.55], 0.0, 0.48, 1.0, "hofbank_1"], [Vector3(-9.2, 0, 13.6), 90.0, [-0.48, 0.48], 0.0, 0.5, 1.0, ""], [Vector3(-14.5, ClubAnbauten.OBEN, -3.6), 90.0, [-0.55, 0.55], 0.0, 0.54, 1.0, ""],
	[Vector3(22.2, 0, -6.2), 0.0, [-0.55, 0.55], 0.0, 0.48, 1.0, "hofbank_2"], [Vector3(-14.5, ClubAnbauten.OBEN, -3.6), 90.0, [-1.7, 1.7], 0.0, 0.54, 1.0, ""]]
## So viele der Sitze sind von Anfang an besetzt
const SITZEN_SCHON := 6
## Diese Stehplätze bleiben am Anfang frei. Die beiden vor der Wand, 29 und 30, sind gleich besetzt.
const NOCH_FREI := [2, 3, 4, 9, 16, 17, 18, 20, 21, 22, 23, 24, 25, 26]
## So viele Plätze ohne Sitz gibt gastplaetze() her
const GASTPLAETZE := 31
## Hier bleibt niemand stehen, um zu reden: Eingang, Spielecke, Klos, Klo zur Gasse, Hoftür, Backstage-Tür, Hallentreppe, Leergut, Gasse zum Hof, Außentreppe, Stahltür, Gang auf der Empore
const GASSEN: Array[Rect2] = [Rect2(-13.4, 9.2, 2.8, 3), Rect2(-8, 11.2, 6, 1.6), Rect2(2.9, 10.8, 2.2, 2.6), Rect2(7.9, 15.9, 2.2, 1.8), Rect2(13.8, -1.3, 2.6, 2.6), Rect2(9.6, -12, 2.8, 2.8),
	Rect2(0.4, 7, 1.8, 2), Rect2(-16, 3.6, 2.4, 2), Rect2(15.4, 11, 2.8, 2.2), Rect2(15.1, 0.4, 1.9, 1.9), Rect2(13.8, 9.2, 2.4, 1.8), Rect2(-14.1, -10, 1.1, 19)]
## Klos, Gasse und drei Ecken im Hof: [Ort, Blick]
const KOTZORTE := [[Vector3(0.0, 0, 17.6), Vector3(-1, 0, 17.6)], [Vector3(16.9, 0, 19.0), Vector3(17.8, 0, 19.8)], [Vector3(28.1, 0, -5.8), Vector3(28.9, 0, -6.6)], [Vector3(28.2, 0, 9.0), Vector3(29, 0, 9.0)],
	[Vector3(18.7, 0, 11.1), Vector3(18.7, 0, 12)]]

## Greta steht am Südende der Theke, ihre linke Hand klebt auf der Platte
const GRETA := Vector3(-10.16, 0, 1.4)
const GRETA_HAND := Vector3(-10.6, 1.13, 1.12)

var raum: ClubRaum
var ralle: Ralle
var runa: Greta
var vivi: Vivi
var kopfsteher: Kopfsteher
var baertiger: Baertiger
var konstantin: Konstantin
var broesel: Broesel
var ingo: Node3D
var ingo_figur: Figur
var pruegelei: Pruegelei
var ostereier: Ostereier
var backstage: Tuer
var theke: Vorrat
var shake: Benutzbar
var hocker: Zerstoerbar
var zapfhahn: Benutzbar
var bong: Benutzbar
## Steht rauchend in der Chill-Ecke
var raucher: Gast
var bierpong: Benutzbar
var pong_becher: Array[Node3D] = []
var spieler: Array[Gast] = []
var wachen: Array[Security] = []
var aerger := Aerger.new()
var tausch: Mengentausch
var funde: ClubFunde

var _zeit := 0.0
var _durchsage := 20.0
var _klaps_pause := 0.0
var _bierpong_neu := 0.0
var _bong_neu := 0.0
var _eingeladen := 0.0
var _wache_neu := 0.0
var _verlaesst := false
var _schaulustige: Array[Node] = []
var zuschauer: Zuschauer
## Wen die Aufgabe gerade vorschlägt, damit die Marke nicht von Gast zu Gast springt
var _opfer: Gast


func _baue() -> void:
	nummer = 2
	start = Vector3(-12, 0.02, 10.4)
	start_blick = -35.0
	ausgang = Vector3(-12, 0, 11.0)
	eingang_klang = "streifenvorhang"
	foto_platz = Vector3(3.5, 0.02, 7.0)
	foto_blick = 50.0
	raum = ClubRaum.new(self)
	raum.baue()
	raum.moebel()
	# Nur Fistus kommt nicht auf die Bühne, Würfe schon
	var kante := Bau.koerper(Vector3(16, 6.0, 0.25))
	kante.collision_layer = ClubAnbauten.EBENE_FISTUS_SPERRE
	kante.position = Vector3(0, 0, -11.9)
	add_child(kante)
	for i in 8:
		add_child(Bau.klotz(Vector3(-7 + i * 2.0, 0, -11.6), Vector3(1.9, 1.05, 0.06), Color(0.55, 0.55, 0.62, 0.55)))
	backstage = Tuer.neu(Vector3(11, 0, -12), 1.6, 2.4)
	backstage.verschlossen = not _broesel_besiegt()
	backstage.grund = Texte.text("gesperrt.backstage")
	add_child(backstage)
	bau.schild(Texte.text("schild.tuer"), Vector3(11, 3.6, -11.795), 0, 0.24, Color("#ffe08a"))
	bau.boden(Vector2(9, -15), Vector2(13, -12), Color("#281c30"))
	theke = Vorrat.neu("theke", Vector3(-11, 1.15, -4.6))
	for i in 4:
		theke.platz(["schnaps"], Vector3(0, 0, i * 0.35))
	theke.genommen.connect(func(_a: String) -> void: _an_der_theke())
	add_child(theke)
	zapfhahn = Benutzbar.neu(Texte.text("wort.zapfen"), Vector3(-11, 1.15, -1.4), _zapfe)
	zapfhahn.add_child(Bau.klotz(Vector3.ZERO, Vector3(0.12, 0.45, 0.3), Color("#d8c060")))
	zapfhahn.konsum = "zapfhahn"
	zapfhahn.ragt = 0.45
	add_child(zapfhahn)
	var fass := Benutzbar.neu(Texte.text("wort.zapfen"), ClubRaum.FASS + Vector3(0, 1.0, 0.1), func() -> void:
		Spiel.fistus.haende.greife(Werte.zahl("welt", "klauen.tisch"), func() -> void:
			Spiel.fistus.haende.nimm(Sache.neu("becher"))
			Spiel.fistus.haende.melde_diebstahl(Vector3(-10, 0, -10))))
	fass.konsum = "bier"
	fass.netz = raum.fass
	add_child(fass)
	bong = Benutzbar.neu(Texte.text("wort.nehmen"), Vector3(11.8, 0.55, 9.0), func() -> void:
		Spiel.fistus.haende.trinke_direkt("bong", func() -> void:
			bong.aktiv = false
			_bong_neu = Werte.zahl("welt", "nachschub.bong")))
	bong.add_child(Sache.hole_netz("bong"))
	bong.konsum = "bong"
	bong.ragt = 0.45
	add_child(bong)
	bierpong = Benutzbar.neu(Texte.text("wort.austrinken"), Vector3(-9, 0.85, -1.4), _trinke_bierpong)
	bierpong.konsum = "bierpong"
	add_child(bierpong)
	for i in 20:
		var b := Sache.hole_netz("becher")
		b.position = Vector3(-0.27 + (i % 4) * 0.18, -0.07, (-1.1 + (i % 10) / 4 * 0.18) * (1 if i < 10 else -1))
		b.visibility_range_end = 26.0
		bierpong.add_child(b)
		pong_becher.append(b)
	add_child(_sperrgrund(ausgang + Vector3(0, 1.2, 0.6), "gesperrt.eingang"))
	add_child(_sperrgrund(Vector3(13, 1.2, 19.8), "gesperrt.tor"))
	_baue_hocker()
	for o in BIERSTELLEN:
		bierkasten(o)
	Ton.schleife("umgebung_club", self)
	Ton.schleife("menge_gemurmel", self, "Umgebung", 0.0, Werte.zahl("ton", "gemurmel.club_db"))


func _baue_hocker() -> void:
	hocker = bau.ding("hocker", Vector3(13, 0, -10.4), Vector3(0.45, 0.75, 0.45), 1, "tisch_kippt")
	hocker.mit(Bau.klotz(Vector3(0, 0.7, 0), Vector3(0.45, 0.05, 0.45), Color("#5a3a28")))
	hocker.mit(Bau.klotz(Vector3.ZERO, Vector3(0.1, 0.7, 0.1), Color("#333038")))
	hocker.zerstoert.connect(func() -> void: _shake_weg())
	shake = Benutzbar.neu(Texte.text("wort.klauen"), Vector3(13, 0.76, -10.4), func() -> void:
		Spiel.fistus.haende.greife(Werte.zahl("welt", "klauen.tisch"), func() -> void:
			if not shake.visible:
				return
			_shake_weg()
			Spiel.fistus.haende.nimm(Sache.neu("shake"))
			Spiel.fistus.haende.melde_diebstahl(hocker.global_position)
			_sprich_broesel_an()))
	shake.add_child(Sache.hole_netz("shake"))
	shake.konsum = "shake"
	shake.ragt = 0.25
	add_child(shake)


## Hier geht es nicht weiter, und E sagt warum
func _sperrgrund(ort: Vector3, text: String) -> Benutzbar:
	var b := Benutzbar.neu("", ort)
	b.aktiv = false
	b.grund = Texte.text(text)
	return b


func _broesel_besiegt() -> bool:
	return "broesel" in Spiel.stand.verletzt


func schritt_bei(ort: Vector3) -> String:
	var oben := ClubAnbauten.klang_oben(ort)
	return super(ort) if oben.is_empty() else oben


func _bevoelkere() -> void:
	Fundessen.verteile(self)
	Waffenplatz.stelle_auf(self)
	Revier.stelle_auf(self)
	Spiel.fistus.collision_mask |= ClubAnbauten.EBENE_FISTUS_SPERRE
	menge = Menge.neu(int(Werte.zahl("zonen", "zone2.menge")), [TANZ], Vector3(0, 0, -16))
	menge.verdeckt = ClubAnbauten.hinter_wand
	add_child(menge)
	tausch = Mengentausch.neu(menge)
	add_child(tausch)
	_stelle_personal()
	_stelle_gaeste()
	pruegelei = Pruegelei.new()
	pruegelei.gewonnen.connect(_pruegelei_gewonnen)
	add_child(pruegelei)
	aerger.zone = self
	add_child(aerger)
	ostereier = Ostereier.neu(self, TANZ)
	add_child(ostereier)
	funde = ClubFunde.neu(self, raum)
	add_child(funde)
	var g := Gesellschaft.neu(self)
	g.gassen = GASSEN
	g.kotzorte = KOTZORTE
	g.sicht = Werte.zahl("zonen", "zone2.gespraeche_sicht")
	g.stoffe = {"schniefen": [ClubAnbauten.KLOS, ClubAnbauten.GASSE], "einwerfen": [Rect2(-12, -10, 26, 20), ClubAnbauten.SPIEL]}
	add_child(g)
	add_child(Hoerraum.neu(0.0).raum(ClubAnbauten.KLOS, "klos").raum(ClubAnbauten.HOF, "raucherhof").raum(ClubAnbauten.GASSE, "raucherhof")
		.raum(ClubAnbauten.KUEHL, "kuehlraum").raum(ClubAnbauten.LEERGUT, "leergut").raum(ClubAnbauten.SPIEL, "spielecke"))
	Ton.musik("techno")


func _stelle_personal() -> void:
	ralle = Ralle.neuer()
	ralle.theke = Rect2(-14.6, -8, 3.3, 9.9)
	ralle = _wenn_da(platz(-12.4, -2.6, -8, -2.6), ralle)
	runa = Greta.neuer()
	runa.klebt = GRETA_HAND
	runa = _wenn_da(platz(GRETA.x, GRETA.z, -4, 2.6), runa)
	vivi = Vivi.neuer()
	var pv := platz(9.2, -2, 0, -2)
	pv.ort.y = 0.45
	vivi = _wenn_da(pv, vivi)
	konstantin = Konstantin.neuer()
	konstantin.hof = Vector3(26.6, 0, -4.6)
	konstantin = _wenn_da(platz(9.8, 6.6, 9, 6), konstantin)
	raucher = _wenn_da(platz(12.7, 10.3, 9, 8), Raucher.neuer())
	kopfsteher = Kopfsteher.neuer()
	kopfsteher.fass = ClubRaum.FASS + Vector3(0.25, 0.72, 0.06)
	kopfsteher.tisch = ClubRaum.TISCHHOCH
	kopfsteher.fallort = ClubRaum.FASSTISCH + Vector3(0.35, 0, 1.45)
	kopfsteher = _wenn_da(platz(ClubRaum.FASSTISCH.x, ClubRaum.FASSTISCH.z, -8.0, -4), kopfsteher)
	if kopfsteher:
		kopfsteher.add_collision_exception_with(raum.fasstisch)
	# Dicht am Tisch, davor geht es zur Theke
	for i in 3:
		var o: Vector2 = [Vector2(-10.6, -9.5), Vector2(-8.3, -10.2), Vector2(-8.6, -11.2)][i]
		var g := _wenn_da(platz(o.x, o.y, ClubRaum.FASSTISCH.x, ClubRaum.FASSTISCH.z), Fassfreund.neuer(i)) as Fassfreund
		if g and kopfsteher:
			kopfsteher.freunde.append(g)
	# Eigener Lichtkegel: Die Ecke soll man vom Eingang aus sehen
	bau.strahler(Vector3(-8.9, 5.2, -7.2), ClubRaum.FASSTISCH + Vector3(0, 1.4, 0), Color("#ffe2a0"), 14.0, 24.0, 9.0)
	raum.lichtspiel.fester_kegel(Vector3(-8.9, 5.2, -7.2), ClubRaum.FASSTISCH, Color("#8a6c3c"))
	baertiger = Baertiger.neuer_baertiger()
	stelle_gast(platz(13.55, 8.85, 8, 8.85, "sitzen"), baertiger)
	broesel = Broesel.new()
	broesel.position = Vector3(11, 0, -10)
	broesel.rotation.y = PI
	broesel.hocker = hocker
	broesel.angesprochen.connect(_sprich_broesel_an)
	broesel.besiegt.connect(_broesel_liegt)
	sprecher["Albrecht"] = broesel
	broesel.shake_da = not Spiel.stand.merker.shake_weg
	if Spiel.stand.merker.shake_weg:
		shake.visible = false
		shake.aktiv = false
	add_child(broesel)
	ingo = Node3D.new()
	ingo.set_script(load("res://skripte/figuren/stimme.gd"))
	ingo.stimme = "ingo"
	ingo.position = Vector3(0, 1.0, -18.2)
	add_child(ingo)
	ingo_figur = Figur.spielfigur("udo", Color.WHITE, "DJ Udo")
	ingo_figur.rotation.y = PI
	ingo_figur.grundhaltung = "tanzen_1"
	ingo.add_child(ingo_figur)
	Einstecker.an(ingo, ingo_figur, Einstecker.Art.SITZT, "udo.geschlagen")
	sprecher["Udo"] = ingo
	for p in _posten():
		neue_wache(p, p.ort)


## Einer am Rand der Tanzfläche, einer an der Tür zum Hof
func _posten() -> Array[Dictionary]:
	return posten(self)


static func posten(z: Zone) -> Array[Dictionary]:
	return [z.platz(-8.4, 4.8, -4, 0), z.platz(13.9, 1.9, 6, 0)]


## Wer schon zu Boden ging, kommt erst zur Schlussparty wieder
func _wenn_da(p: Dictionary, g: Gast) -> Gast:
	if war_schon_dran(g.kennung):
		g.free()
		return null
	return stelle_gast(p, g)


func neue_wache(p: Dictionary, ort: Vector3) -> Security:
	var s := Security.neu(false)
	s.posten = p
	s.position = ort
	s.geschlagen.connect(_security_geschlagen)
	add_child(s)
	wachen.append(s)
	return s


## Plätze der Gäste ohne Namen, dieselben wie im freien Spiel nach dem Ende
static func gastplaetze(z: Zone) -> Array[Dictionary]:
	var alle: Array[Dictionary] = []
	for p: Array in [[-5.2, 5.2, -4.5, 4.4], [-3.8, 5.3, -4.5, 4.4], [-1.9, 5.3, -1.5, 4.4], [-0.6, 4.9, -1.5, 4.4], [1.9, 5.2, 1.5, 4.4], [4.9, 5.3, 4.5, 4.4], [3.9, 5.1, 4.5, 4.4],
			[-9.9, -4.4, -11, -4.4], [-9.9, -5.8, -11, -5.8], [-9.6, 0.4, -11, 0.4], [0.6, 14.6, -0.7, 14], [7.9, 16.7, 8.6, 16.7],
			[17.2, -4.0, 18, -4.4], [18.9, -4.3, 18, -4.4], [26.6, 4.9, 27.4, 4.6], [27.8, 3.8, 27.4, 4.6], [20.1, 10.3, 19.2, 9.9], [26.8, -2.0, 26.2, -2.6],
			[6.4, 7.6, 9, 6], [8.6, 7.4, 9, 6], [11.0, 6.6, 12, 8], [1.6, 10.2, 0, 0], [-2.0, 10.8, -4, 10], [-2.4, 14.4, -5, 16]]:
		alle.append(z.platz(p[0], p[1], p[2], p[3]))
	for p: Array in [[-12.75, -6.7, 0, -3], [-12.75, 1.4, 0, -3], [2.4, 9.35, 0, -3], [8.65, 10.35, 8, 9.8], [7.45, 10.45, 8, 9.8]]:
		alle.append(_oben(z, p[0], p[1], p[2], p[3]))
	# Mit dem Rücken zur Wand: unter der Empore und an der Hofmauer
	alle.append_array([z.platz(8.6, 11.4, 8.2, 6), z.platz(28.4, -1.6, 24, -1)])
	return alle


static func _oben(z: Zone, x: float, y: float, bx: float, bz: float) -> Dictionary:
	var p := z.platz(x, y, bx, bz)
	p.ort.y = ClubAnbauten.OBEN
	p.blick.y = ClubAnbauten.OBEN
	return p


func _stelle_gaeste() -> void:
	plaetze.append_array(gastplaetze(self))
	var schlaeger: Array[Gast] = []
	for i in 2:
		var g := Gast.neu("schlaeger")
		g.gesteuert = true
		stelle_gast(platz(-5.6 + i * 1.1, 10.4, -5 - i * 1.0 + 0.5, 10.4), g)
		schlaeger.append(g)
	set_meta("raufbolde", schlaeger)
	sollzahl = int(Werte.zahl("zonen", "zone2.gaeste"))
	for i in plaetze.size():
		if not i in NOCH_FREI:
			stelle_gast(plaetze[i])
			# Auf dem Klo hat man die Hände frei
			if ClubAnbauten.in_flaeche(plaetze[i].ort, ClubAnbauten.KLOS):
				plaetze[i].wer.sache = null
	var sitze := Gesellschaft.sitzplaetze(get_tree(), SITZE)
	plaetze.append_array(sitze)
	for i in SITZEN_SCHON:
		stelle_gast(sitze[i])
	for i in 4:
		var g := Gast.neu("meckerer")
		g.kennung = "kicker_%d" % (i + 1)
		g.steht_fest = true
		_wenn_da(platz(-5.45 + (i % 2) * 0.9, 15.25 + (i / 2) * 1.5, -5.45 + (i % 2) * 0.9, 16.0), g)
	# Runde an der Feuertonne: zwei stehen, zwei sitzen, alle rauchen
	for i in 4:
		var g := Gast.neu("aengstlich" if i % 2 else "meckerer")
		g.kennung = "feuer_%d" % (i + 1)
		g.statist = true
		g.steht_fest = true
		g.sache = Sache.neu("joint" if i == 0 else "zigarette")
		var w: float = [1.25, 1.95, 4.2, 5.1][i]
		var weg := Vector3(sin(w), 0, cos(w))
		var p := {"ort": ClubUmbau.FEUER + weg * (2.15 if i % 2 else 1.35), "blick": ClubUmbau.FEUER}
		if i % 2:
			p.sitz = ClubUmbau.FEUER + weg * 1.5 + Vector3.UP * 0.41
		_wenn_da(p, g)
	_stelle_hofrunden()
	for i in 4:
		var g := Gast.neu("meckerer")
		g.kennung = "bierpong_%d" % (i + 1)
		g.statist = true
		g.steht_fest = true
		g.sache = Sache.neu("becher")
		g = _wenn_da(platz(-9.4 + (i % 2) * 0.9, -3.1 + (i / 2) * 3.85, -9, -1.4), g)
		if g:
			spieler.append(g)


## Der Hof ist voll: zwei Tischrunden auf den Bierbänken, zwei an der Palettenbar, zwei am Grill, einer an der Mauer
func _stelle_hofrunden() -> void:
	var stehen: Array[Dictionary] = [platz(23.9, -5.45, 24.7, -5.6), platz(25.1, -5.4, 24.3, -5.5), platz(22.6, 9.95, 23.2, 10.7), platz(23.9, 9.9, 23.2, 10.6, "arme_verschraenkt"), platz(28.55, 3.1, 24, 2.4, "anlehnen")]
	var runden := Gesellschaft.sitzplaetze(get_tree(), HOFSITZE) + stehen
	var haben := ["becher", "flasche_braun", "", "", "becher", "zigarette", "flasche_gruen", "becher", "flasche_braun", "", "joint"]
	for i in runden.size():
		var g := Gast.neu(["meckerer", "meckerer", "aengstlich", "schlaeger"][i % 4])
		g.kennung = "hof_%d" % (i + 1)
		g.statist = true
		g.steht_fest = true
		if not haben[i].is_empty():
			g.sache = Sache.neu(haben[i])
		_wenn_da(runden[i], g)


# --- Theke, Bong, Bierpong ------------------------------------------------

func _zapfe() -> void:
	Spiel.fistus.haende.trinke_direkt("zapfhahn", func() -> void:
		Spiel.fistus.haende.melde_diebstahl(zapfhahn.global_position)
		_an_der_theke())


func _an_der_theke() -> void:
	wunschliste.merke_teil("bar")
	if is_instance_valid(ralle):
		ralle.erwische()


## Solange er die Becher leert, vergessen alle vier ihr Spiel und starren ihn an.
func _trinke_bierpong() -> void:
	if not Spiel.fistus.ist_frei():
		return
	Spiel.fistus.haende.trinke_direkt("bierpong", _nach_bierpong)
	var dauer := Werte.zahl("substanzen", "bierpong.dauer") + Werte.zahl("zonen", "zone2.bierpong_starren")
	for g: Variant in spieler:
		if is_instance_valid(g) and not g.liegt and not g.wuetend:
			g.starrt = dauer
			g.figur.mimik.zeige("fassungslos", dauer)


func _nach_bierpong() -> void:
	Ereignisse.schandtat.emit("bierpong", bierpong.global_position, null)
	bierpong.aktiv = false
	for b in pong_becher:
		b.visible = false
	_bierpong_neu = Werte.zahl("welt", "bierpong.neu")
	var da := spieler.filter(func(g: Variant) -> bool: return is_instance_valid(g) and not g.liegt)
	if not da.is_empty():
		da[0].sagt(Texte.zufall("bierpong.danach"))


## Ist am Lichtpult alles aus, sieht ihn nur, wer direkt daneben steht.
func darf_lernen() -> bool:
	return super() and not pruegelei.laeuft


func zeuge() -> Kaempfer:
	var z := super()
	return null if z and funde and funde.dunkel > 0.0 and z.abstand(Spiel.fistus) > 2.5 else z


# --- Security -------------------------------------------------------------

## Wer einen schlägt, hat gleich zwei gegen sich.
func _security_geschlagen() -> void:
	aerger.mindestens(Werte.zahl("figuren", "aerger.schlag"))


func tat_gesehen(art: String, _opfer: Node) -> void:
	# Ein Kampf mit Zuschauern ist hier Unterhaltung
	if zwischen.kaempft():
		return
	aerger.tat(art)


func toetung_gesehen() -> void:
	aerger.mindestens(Werte.zahl("figuren", "aerger.hoechstens"))


func petzziel(ort: Vector3) -> Kaempfer:
	var bester: Security = null
	for s: Variant in wachen:
		if is_instance_valid(s) and not s.liegt and (bester == null or s.global_position.distance_to(ort) < bester.global_position.distance_to(ort)):
			bester = s
	return bester


func gepetzt(_wer: Gast, _bei: Kaempfer) -> void:
	aerger.erhoehe(Werte.zahl("figuren", "aerger.petzen"))


## Vor der mittleren Kabine
func klo_ziel() -> Vector3:
	return Vector3(5.2, 0, 18.3)


func ort_der_schlaegerei() -> Vector3:
	return TANZMITTE if pruegelei.laeuft else Vector3.INF


## Zwei stehen immer da. Fällt einer aus, kommt nach einer Weile Ersatz.
func _pruefe_security(delta: float) -> void:
	wachen = wachen.filter(func(s: Variant) -> bool: return is_instance_valid(s))
	if pruegelei.laeuft or broesel.kampf_laeuft:
		return
	var am_posten := wachen.filter(func(s: Security) -> bool: return not s.liegt and not s.posten.is_empty())
	if am_posten.size() >= 2:
		_wache_neu = Werte.zahl("figuren", "security.nachschub")
		return
	_wache_neu -= delta
	if _wache_neu <= 0.0:
		_wache_neu = Werte.zahl("figuren", "security.nachschub")
		var frei := _posten().filter(func(p: Dictionary) -> bool:
			return not am_posten.any(func(s: Security) -> bool: return s.posten.ort.distance_to(p.ort) < 0.5))
		neue_wache(frei[0], ausgang)


## Was auf die Bühne fliegt, kommentiert Udo über die Anlage (L-CLUB-15).
func wurf_landet(ort: Vector3) -> void:
	if ort.z < ClubAnbauten.BUEHNE.end.y + 0.1 and ort.x > ClubAnbauten.BUEHNE.position.x and ort.x < ClubAnbauten.BUEHNE.end.x:
		funde.beworfen()


# --- Große Prügelei -------------------------------------------------------

func _auf_tanzflaeche() -> bool:
	var f := Spiel.fistus
	return TANZ.has_point(Vector2(f.global_position.x, f.global_position.z)) and f.global_position.y < 1.6 and f.boden_zeit <= 0.0 and not f.gehalten and Spiel.szene == null


func _pruegelei_faellig() -> bool:
	if Spiel.stand.merker.pruegelei_gewonnen or pruegelei.laeuft:
		return false
	if Spiel.stand.dauerhaft.pruegelei_ausgeloest:
		return true
	return Spiel.koerper.stufe() >= 3 and Spiel.stand.dauerhaft.club_arten.size() >= int(Werte.zahl("zonen", "pruegelei.arten"))


# --- Zwischenkämpfe -------------------------------------------------------

## Der erste auf der Tanzfläche, bevor die Prügelei losgeht. War sie früher dran, kommen beide danach. Albrecht wartet.
func zwischenkampf_faellig(_gefordert: bool) -> String:
	if _verlaesst or broesel.liegt or not _in_der_halle():
		return ""
	if Spiel.stand.merker.pruegelei_gewonnen:
		for k: String in ["club_1", "club_2"]:
			if zwischen.steht_aus([k]):
				return k
		return ""
	return "club_1" if zwischen.steht_aus(["club_1"]) and _zeit >= Werte.zahl("zwischenkampf", "club_1.ab") and _auf_tanzflaeche() else ""


func ruf_stellen() -> Array[Dictionary]:
	return ClubRaum.RUF_STELLEN


## Die Prügelei und Albrecht gehen vor. Auf der Tanzfläche wartet er, bis sie vorbei ist.
func raecher_passt() -> bool:
	return not _verlaesst and not pruegelei.laeuft and not broesel.kampf_laeuft and _in_der_halle() and (Spiel.stand.merker.pruegelei_gewonnen or not _pruegelei_faellig() and not _auf_tanzflaeche())


## Halle ohne Klos, Hof und Empore
func _in_der_halle() -> bool:
	var o := Spiel.fistus.global_position
	return o.y < 1.2 and Rect2(-13, -11, 26, 19).has_point(Vector2(o.x, o.z))


func beginne_pruegelei() -> void:
	Spiel.kampf.raeume_buehne()
	Spiel.stand.dauerhaft.pruegelei_ausgeloest = true
	zwischenspeicher("pruegelei")
	sollzahl = 0
	for s: Variant in wachen:
		if not is_instance_valid(s) or s.liegt:
			continue
		# Wer nicht zu sehen ist, ist schon weg. Die anderen gehen durch den Eingang.
		if not Spiel.fistus.sieht(s):
			s.queue_free()
			continue
		s.uebernimm("")
		s.posten = {}
		s.erledigt = true
	wachen.clear()
	tausch.aktiv = false
	pruegelei.beginne(self)
	_verstopfe(true)


## Schaulustige vor den Durchgängen
func _verstopfe(an: bool) -> void:
	raum.anbauten.schliesse_ein(an)
	for n in _schaulustige:
		n.queue_free()
	_schaulustige.clear()
	if not an:
		return
	for r: Rect2 in [Rect2(3.0, 10.2, 2.0, 1.4), Rect2(13.2, -1.0, 1.4, 2.0), Rect2(0.7, 7.2, 1.2, 1.6)]:
		var vorige := _schaulustige.filter(func(n: Node) -> bool: return n is Menge)
		var m := Menge.neu(5, [r], TANZMITTE, vorige[-1] if not vorige.is_empty() else null)
		m.verdeckt = ClubAnbauten.hinter_wand
		add_child(m)
		_schaulustige.append(m)
		var mitte := r.get_center()
		var k := Bau.koerper(Vector3(r.size.x + 0.3, 2.4, r.size.y + 0.3))
		k.position = Vector3(mitte.x, 0, mitte.y)
		add_child(k)
		_schaulustige.append(k)
		var g := _sperrgrund(Vector3(mitte.x, 1.2, mitte.y), "gesperrt.schaulustige")
		add_child(g)
		_schaulustige.append(g)
	for o: Vector3 in [Vector3(-14.8, 1.2, -9), Vector3(-14.8, 1.2, 4.6)]:
		var g := _sperrgrund(o, "gesperrt.eingeschlossen")
		add_child(g)
		_schaulustige.append(g)
	# Oben drängen sich alle ans Geländer
	var oben := Menge.neu(16, [Rect2(-5.4, 9.3, 17, 1.6), Rect2(-13.9, -8, 1.3, 14)], TANZMITTE, menge)
	oben.hoehe = ClubAnbauten.OBEN
	oben.verdeckt = ClubAnbauten.hinter_wand
	add_child(oben)
	_schaulustige.append(oben)


func nach_messerszene() -> void:
	pruegelei.nach_messer()


func _pruegelei_gewonnen() -> void:
	Spiel.stand.merker["pruegelei_gewonnen"] = true
	Spiel.kampf.raeume_buehne()
	tausch.aktiv = true
	Spiel.stand.dauerhaft.niederlagen.erase("pruegelei")
	sollzahl = int(Werte.zahl("zonen", "zone2.gaeste"))
	_wache_neu = Werte.zahl("figuren", "security.nachschub")
	_verstopfe(false)
	Spiel.speichere()


## Am Rand der Tanzfläche oder vor Albrecht. Die Prügelei beginnt erst, wenn Fistus die Fläche betritt.
func _ab_zwischenspeicher(kennung: String) -> void:
	if kennung == "broesel":
		# Auch in einem Stand aus der Zeit, als sich noch niemand in den Weg stellte
		Zwischenkampf.gilt_als_besiegt(["club_1", "club_2"])
		# Der Kasten neben ihm steht hier sowieso
		Spiel.fistus.position = Vector3(8.8, 0.02, -5.2)
		Spiel.fistus.rotation.y = atan2(8.8 - broesel.position.x, -5.2 - broesel.position.z)
		mitleid(kennung, BIERSTELLEN[0] + Vector3(0, 0, 0.7), Spiel.fistus.position)
	else:
		stelle_ab(Vector3(-6.2, 0, 4.6), TANZMITTE, Vector3(-7.2, 0, 4.2))


# --- Brösel ---------------------------------------------------------------

func _sprich_broesel_an() -> void:
	if broesel.kampf_laeuft or broesel.liegt or Spiel.szene != null:
		return
	if zwischen.laeuft():
		return
	if Spiel.stand.merker.pruegelei_gewonnen:
		if zwischen.steht_aus(["club_1", "club_2"]):
			if _klaps_pause <= 0.0:
				_klaps_pause = 6.0
				broesel.sagt(Texte.zufall("broesel.erst_der"))
			return
		_beginne_broesel()
		return
	if _klaps_pause > 0.0 or pruegelei.laeuft:
		return
	broesel.sagt(Texte.text("broesel.brav"))
	if broesel.abstand(Spiel.fistus) > Werte.zahl("zonen", "zone2.wurf_abstand"):
		Ton.stimme(broesel, "lachen")
		return
	_klaps_pause = Werte.zahl("zonen", "zone2.wurf_pause")
	broesel.klaps(TANZMITTE)
	krawatte.sage(Texte.zufall("krawatte.brav"), 0, true)


func _beginne_broesel() -> void:
	Spiel.kampf.raeume_buehne()
	zwischenspeicher("broesel")
	Spiel.kampf.ruhe = 0.0
	aerger.loese_auf()
	for s: Variant in wachen:
		if is_instance_valid(s):
			s.beruhige_dich()
	broesel.beginne_kampf()
	tausch.aktiv = false
	zuschauer = Zuschauer.neu(self, broesel)
	add_child(zuschauer)
	Ton.musik("techno_kampf")


func _shake_weg() -> void:
	if not shake.visible:
		return
	shake.visible = false
	shake.aktiv = false
	Spiel.stand.merker["shake_weg"] = true
	broesel.verliere_shake()


func shake_getrunken() -> void:
	shake.visible = false
	shake.aktiv = false
	Spiel.stand.merker["shake_weg"] = true


func _broesel_liegt() -> void:
	backstage.verschlossen = false
	Spiel.stand.dauerhaft.niederlagen.erase("broesel")
	tausch.aktiv = true
	if zuschauer:
		zuschauer.loese_auf()
		zuschauer = null
	Ton.musik("techno")
	Ton.spiele("menge_jubel", null, "stimmen", "Stimmen")


func starte_boss(name_: String, phase: int) -> void:
	Zwischenkampf.gilt_als_besiegt(["club_1", "club_2"])
	Spiel.stand.merker["tuersteher_besiegt"] = name_ != "huckepack"
	if name_ == "huckepack":
		Spiel.fistus.global_position = Vector3(-6, 0.02, 4)
		beginne_pruegelei()
		return
	Spiel.stand.merker["pruegelei_gewonnen"] = true
	Spiel.fistus.global_position = Vector3(9, 0.02, -6)
	Spiel.fistus.schaue_an(broesel.mitte())
	_beginne_broesel()
	for i in phase - 1:
		broesel.leben = broesel.kerben[i]
		broesel.naechste_phase()


func gegner_name() -> String:
	if pruegelei.laeuft:
		return "pruegelei"
	if broesel.kampf_laeuft:
		return "broesel"
	return "zwischen" if zwischen and zwischen.kaempft() else ""


# --- Ablauf ---------------------------------------------------------------

func _ablauf(delta: float) -> void:
	var f := Spiel.fistus
	if f == null or _verlaesst:
		return
	raum.schritt(delta)
	ingo_figur.laufe(0.0)
	_zeit += delta
	_klaps_pause -= delta
	if _zeit >= 2.0 and _zeit - delta < 2.0 and Spiel.stand.dauerhaft.niederlagen.is_empty():
		krawatte.sage(Texte.text("krawatte.zone_2"), 1)
	_pruefe_security(delta)
	_raufe(delta)
	for k: Kaempfer in get_tree().get_nodes_in_group("figuren"):
		ClubAnbauten.hebe_ueber(k)
		_hole_von_der_buehne(k, delta)
	if _bierpong_neu > 0.0:
		_bierpong_neu -= delta
		if _bierpong_neu <= 0.0:
			bierpong.aktiv = true
			for b in pong_becher:
				b.visible = true
	if _bong_neu > 0.0:
		_bong_neu -= delta
		bong.aktiv = _bong_neu <= 0.0
	_durchsage -= delta
	if _durchsage <= 0.0:
		_durchsage = Werte.spanne("zonen", "zone2.durchsage")
		if not pruegelei.laeuft and not broesel.kampf_laeuft and not zwischen.kaempft():
			var ansage := ruf.naechste_durchsage()
			if ansage.is_empty():
				ansage = Texte.zufall("ingo.durchsage")
			Ton.spiele("mikro_knackt")
			Ton.mach_leiser(maxf(Sprechblasen.dauer_fuer(ansage), Ton.satzdauer(ingo, ansage) + 0.3))
			Ereignisse.sprechblase.emit(ingo, ansage, 0.0)
	_eingeladen -= delta
	if bierpong.aktiv and _eingeladen <= 0.0 and fistus_nah(bierpong.global_position, 3.0) and not spieler.is_empty() and is_instance_valid(spieler[0]) and not spieler[0].liegt:
		_eingeladen = 40.0
		spieler[0].sagt(Texte.zufall("bierpong.einladung"))
	ostereier.schritt(delta, not pruegelei.laeuft and not broesel.kampf_laeuft and not zwischen.kaempft())
	_hinweise()
	if _pruegelei_faellig() and _auf_tanzflaeche() and not zwischen.laeuft() and Spiel.kampf.frei_fuer_grosses():
		beginne_pruegelei()
	if backstage.offen and f.global_position.z < -12.6 and f.global_position.x > 9.0:
		_verlaesst = true
		Spiel.betrete(3)


## Fistus kommt nicht auf die Bühne. Damit ein Kampf dort nicht stecken bleibt, muss jeder Gegner wieder herunter.
func _hole_von_der_buehne(k: Kaempfer, delta: float) -> void:
	var o := k.global_position
	if k.liegt or k.fliegt or k.gepackt or o.z > -11.6 or absf(o.x) > 8.2 or not (k is Gegner and k.wuetend or k.ist_boss):
		k.remove_meta("oben")
		return
	var seit: float = k.get_meta("oben", 0.0) + delta
	k.set_meta("oben", seit)
	if seit > Werte.zahl("zonen", "zone2.buehne_laengstens"):
		k.remove_meta("oben")
		k.velocity = Vector3.ZERO
		# Sonst liefe er seinen alten Weg oben zu Ende
		k.stehe()
		k.global_position = Vector3(clampf(o.x, -5.5, 5.5), 0.05, -10.0)


## Zwei Raufbolde an der Südwand, an die sich alle gewöhnt haben
func _raufe(delta: float) -> void:
	for g: Variant in get_meta("raufbolde"):
		if is_instance_valid(g) and g.kann_handeln() and not g.wuetend and not g.liegt and Spiel.zufall.randf() < delta * 0.5:
			g.figur.spiele(["schlag_links", "schlag_rechts", "treffer_kopf"][Spiel.zufall.randi() % 3], 0.8)


func _hinweise() -> void:
	if fistus_nah(zapfhahn.global_position, 3.0):
		krawatte.hinweis("zapfhahn")
	if bierpong.aktiv and fistus_nah(bierpong.global_position, 4.0):
		krawatte.hinweis("bierpong")
	if is_instance_valid(vivi) and fistus_nah(vivi.global_position, 8.0):
		krawatte.hinweis("vivi")
	if shake.visible and fistus_nah(shake.global_position, 5.0):
		krawatte.hinweis("shake")


## Schandtaten, die er hier noch nicht begangen hat und die gerade gehen: art, ort (INF heißt: überall)
func vorschlaege() -> Array[Dictionary]:
	var getan: Array = Spiel.stand.dauerhaft.club_arten
	if not is_instance_valid(_opfer) or _opfer.liegt or not _opfer.tut in [Gast.Tut.ALLTAG, Gast.Tut.MECKERT] or not "reissen" in getan and _opfer.sache == null or _opfer.abstand(Spiel.fistus) > 14.0:
		_opfer = _naechster_gast(not "reissen" in getan)
	var gast := _opfer.kopf() + Vector3.UP * 0.45 if _opfer else Vector3.INF
	var liegt := false
	for k: Kaempfer in get_tree().get_nodes_in_group("figuren"):
		liegt = liegt or k.liegt and not k.hinweis_halten().is_empty()
	var alle: Array[Dictionary] = [
		{"art": "bierpong", "geht": bierpong.aktiv, "ort": bierpong.global_position + Vector3.UP},
		{"art": "reissen", "geht": _opfer != null and _opfer.sache != null, "ort": gast},
		{"art": "klauen", "geht": true, "ort": theke.global_position + Vector3.UP * 0.7},
		{"art": "beleidigen", "geht": _opfer != null, "ort": gast},
		{"art": "pinkeln", "geht": Spiel.koerper.drang > 15.0, "ort": Vector3.INF},
		{"art": "buffet", "geht": not hat_kennung_zerstoert("buffet"), "ort": Vector3(-9, 1.7, 7)},
		{"art": "ausziehen", "geht": liegt, "ort": Vector3.INF},
		{"art": "zerstoeren", "geht": not hat_kennung_zerstoert("prahltisch"), "ort": Vector3(9, 1.9, 6)},
		{"art": "ko", "geht": _opfer != null, "ort": gast},
		{"art": "lied", "geht": _opfer != null, "ort": gast},
		{"art": "schnorren", "geht": _opfer != null, "ort": gast},
	]
	return alle.filter(func(v: Dictionary) -> bool: return v.geht and not v.art in getan and not (v.art == "klauen" and "klauen_heimlich" in getan))


func _naechster_gast(mit_getraenk: bool) -> Gast:
	var bester: Gast = null
	for k: Kaempfer in get_tree().get_nodes_in_group("figuren"):
		if k is Gast and k.kennung.is_empty() and not k.has_meta("menge") and not k.liegt and k.tut == Gast.Tut.ALLTAG and (k.sache != null or not mit_getraenk) and (bester == null or k.abstand(Spiel.fistus) < bester.abstand(Spiel.fistus)):
			bester = k
	return bester if bester or not mit_getraenk else _naechster_gast(false)


## Wahnsinn in Prozent dessen, was für die große Prügelei reicht
func _irre() -> int:
	return clampi(int(100.0 * Spiel.stand.dauerhaft.wahnsinn / Werte.zahl("fistus", "wahnsinn.stufe_3")), 0, 100)


## Das Ziel bleibt immer markiert, egal wer Fistus gerade angreift.
func wegziel() -> Vector3:
	if backstage.offen:
		return Vector3(11, 1.5, -13.6)
	if broesel.liegt:
		return backstage.global_position + Vector3.UP * 1.6
	if pruegelei.laeuft:
		var g := pruegelei.naechster_gegner()
		return g.kopf() + Vector3.UP * 0.45 if g else ausgang + Vector3.UP * 1.9
	if broesel.kampf_laeuft or Spiel.stand.merker.pruegelei_gewonnen:
		return broesel.kopf() + Vector3.UP * 0.45
	if _pruegelei_faellig():
		return TANZMITTE + Vector3.UP * 1.5
	if Spiel.stand.dauerhaft.club_arten.size() >= int(Werte.zahl("zonen", "pruegelei.arten")):
		return Vector3(11.8, 1.4, 8.4)
	for v in vorschlaege():
		if v.ort.is_finite():
			return v.ort
	return broesel.kopf() + Vector3.UP * 0.45


func aufgabe() -> String:
	if zwischen.laeuft():
		return zwischen.aufgabe()
	if Spiel.stand.merker.pruegelei_gewonnen and not broesel.liegt and not broesel.kampf_laeuft and zwischen.steht_aus(["club_1", "club_2"]):
		return Texte.text("aufgabe.zwischen_kommt")
	var d := Spiel.stand.dauerhaft
	if broesel.liegt:
		return Texte.text("aufgabe.backstage")
	if broesel.kampf_laeuft or Spiel.stand.merker.pruegelei_gewonnen:
		return Texte.text("aufgabe.albrecht")
	if pruegelei.laeuft:
		return pruegelei.aufgabe()
	if _pruegelei_faellig():
		return Texte.text("aufgabe.tanzflaeche")
	var arten := int(Werte.zahl("zonen", "pruegelei.arten"))
	if d.club_arten.size() >= arten:
		return Texte.text("aufgabe.wahnsinn") % _irre()
	var ideen := vorschlaege()
	return Texte.text("aufgabe.krawall") % [d.club_arten.size(), arten, _irre()] + ("" if ideen.is_empty() else "\n" + Texte.text("aufgabe.krawall_idee") % Texte.text("aufgabe.tat_" + ideen[0].art))



# --- Testspieler ----------------------------------------------------------

func naechstes_ziel() -> Dictionary:
	if backstage.offen:
		return {"name": "nach hinten", "tat": "gehen", "ort": Vector3(11, 0, -13.6)}
	if broesel.liegt:
		return {"name": "Backstage-Tür öffnen", "tat": "benutzen", "ziel": backstage}
	var gast := zwischen.ziel() if zwischen else {}
	if not gast.is_empty():
		return gast
	if pruegelei.laeuft:
		return _ziel_pruegelei()
	if broesel.kampf_laeuft:
		return {"name": "Albrecht Phase %d, %d" % [broesel.phase, int(broesel.leben / 100.0)], "tat": "schlagen", "ziel": broesel, "boss": true}
	var nah: Gegner = null
	for k: Kaempfer in get_tree().get_nodes_in_group("figuren"):
		if k is Gegner and k.wuetend and not k.liegt and k.abstand(Spiel.fistus) < 6.0 and (nah == null or k.abstand(Spiel.fistus) < nah.abstand(Spiel.fistus)):
			nah = k
	if nah:
		return {"name": "Sich wehren %d" % Spiel.stand.statistik.get("ko", 0), "tat": "schlagen", "ziel": nah}
	if Spiel.stand.merker.pruegelei_gewonnen and zwischen.steht_aus(["club_1", "club_2"]):
		return {"name": "Unter die Leute", "tat": "gehen", "ort": Vector3(-1.5, 0, 4.0)}
	if Spiel.stand.merker.pruegelei_gewonnen:
		return {"name": "Albrecht ansprechen", "tat": "benutzen", "ziel": broesel}
	if _pruegelei_faellig():
		return {"name": "Auf die Tanzfläche", "tat": "gehen", "ort": TANZMITTE}
	return _ziel_schandtat()


func _ziel_pruegelei() -> Dictionary:
	var h: Huckepack = pruegelei.huckepack if is_instance_valid(pruegelei.huckepack) else null
	if h and not h.liegt:
		return {"name": "Huckepack %d" % int(h.leben / 50.0), "tat": "schlagen", "ziel": h, "boss": true}
	var naechster := pruegelei.naechster_gegner()
	if naechster:
		return {"name": "Welle %d, %d K. o." % [pruegelei.welle, Spiel.stand.statistik.get("ko", 0)], "tat": "schlagen", "ziel": naechster, "boss": true}
	return {"name": "Prügelei Welle %d" % pruegelei.welle, "tat": "warten"}


## Der Reihe nach alles, was sich nicht gehört, bis es für die Prügelei reicht
func _ziel_schandtat() -> Dictionary:
	var name_ := "Schandtaten %d, Wahnsinn %d" % [Spiel.stand.dauerhaft.club_arten.size(), int(Spiel.stand.dauerhaft.wahnsinn / 3.0)]
	var arten: Array = Spiel.stand.dauerhaft.club_arten
	if bierpong.aktiv and not "bierpong" in arten:
		return {"name": name_, "tat": "benutzen", "ziel": bierpong}
	if Spiel.koerper.drang > 15.0 and not "pinkeln" in arten and not "klo" in arten:
		return {"name": name_, "tat": "halten", "taste": "pinkeln", "ort": Vector3(3.0, 0, 9.0)}
	for t: Zerstoerbar in get_tree().get_nodes_in_group("zerstoerbar"):
		if not t.kaputt and t.tritte < 3 and t != hocker and t.kennung != "bierpong":
			return {"name": name_, "tat": "treten", "ziel": t, "weite": 1.5}
	var g: Gast = null
	for k: Kaempfer in get_tree().get_nodes_in_group("figuren"):
		if k is Gast and k.kennung.is_empty() and not k.liegt and k.tut != Gast.Tut.FLIEHT and k.tut != Gast.Tut.GEHT and (g == null or k.abstand(Spiel.fistus) < g.abstand(Spiel.fistus)):
			g = k
	if g == null:
		return {"name": name_, "tat": "warten"}
	if not "beleidigen" in arten:
		return {"name": name_, "tat": "beleidigen", "ziel": g}
	if g.sache and not "reissen" in arten:
		return {"name": name_, "tat": "benutzen", "ziel": g}
	return {"name": name_, "tat": "schlagen", "ziel": g}
