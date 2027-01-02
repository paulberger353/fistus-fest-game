extends RefCounted
## L-KAMPF-16: Tritt im letzten Moment des Ausholens. Fenster, Vormerkung, Wuchtschlag, Bosse, Abbruch, Hinweise.

const FIGUREN := ["meckerer_schlag", "schlaeger_schlag", "security_griff", "security_schlag", "security_stock", "roadie_staender", "lauch_schlag", "runa_ohrfeige", "ralle_lappen"]
const ZWISCHEN := ["klammern", "drehtritt", "schubs", "anlauf"]

var lauf: SceneTree


func _vor(f: Fistus, weite := 1.3) -> Vector3:
	return f.global_position + f.vorn() * weite


## Gegner, der nur auf Zuruf zuschlägt
func _gegner(a: Arena, leben := 500.0) -> Gegner:
	var g := a.gegner(_vor(Spiel.fistus), leben)
	g.wuetend = true
	g.pause = 99.0
	return g


func _schritt(n := 1) -> void:
	for i in n:
		await lauf.physics_frame


## Bis zum ersten Bild des Fensters
func _bis_fenster(g: Gegner) -> void:
	for i in 400:
		if g.im_konterfenster() or g.angriff.is_empty():
			return
		await lauf.physics_frame


func _tritt() -> void:
	Input.action_press("treten")
	await _schritt(2)
	Input.action_release("treten")


func test_jeder_markierte_angriff() -> void:
	var a := await Arena.neu(lauf)
	var f := Spiel.fistus
	for datei: String in ["figuren", "zwischenkampf"]:
		for name_: String in FIGUREN if datei == "figuren" else ZWISCHEN:
			var g := _gegner(a)
			g.angriff_datei = datei
			g.angriffe = [name_]
			await _schritt(2)
			var vorher := Spiel.koerper.leben
			g.beginne(name_)
			await _bis_fenster(g)
			lauf.pruefe(g.im_konterfenster() and g._zeichen.visible, "%s hat ein Fenster, der Stern steht da" % name_)
			await _tritt()
			await _schritt(20)
			lauf.pruefe(g.figur == null or g.figur._grund_an.contains("torkeln"), "%s: Er torkelt" % name_)
			lauf.pruefe(g.angriff.is_empty() and g.gekontert_zeit > 0.0 and g.konter_zahl == 1, "%s bricht ab, er steht offen (%.2f s)" % [name_, g.gekontert_zeit])
			await _schritt(40)
			lauf.pruefe(Spiel.koerper.leben >= vorher, "%s trifft Fistus nicht" % name_)
			g.queue_free()
			f.taumel_zeit = 0.0
			await _schritt(30)
	await Arena.weg(a, lauf)


func test_zu_frueh_und_vorgemerkt() -> void:
	var a := await Arena.neu(lauf)
	var f := Spiel.fistus
	for fall: Array in [[0.10, true], [0.21, false]]:
		var g := _gegner(a)
		await _schritt(2)
		g.beginne("security_griff")
		g.ansage_ganz = 1.0
		g.ansage_rest = 1.0
		while g.ansage_rest > g.konterfenster() + float(fall[0]) + 0.01:
			await _schritt()
		await _tritt()
		await _schritt(45)
		lauf.pruefe((g.konter_zahl == 1) == fall[1], "Druck %.2f s vor dem Fenster: %d Konter" % [fall[0], g.konter_zahl])
		if not fall[1]:
			lauf.pruefe(g.angriff.is_empty() and g.leben < 500.0, "Der normale Tritt bricht ihn trotzdem ab, wie bisher")
		g.queue_free()
		await _schritt(40)
	# Niemand holt aus: gewöhnlicher Tritt
	await _tritt()
	lauf.pruefe(f.handlung.get("name", "") == "tritt" and not f.handlung.has("konter"), "Ohne Gegner tritt er wie immer")
	await Arena.weg(a, lauf)


## Der Druck zählt in jedem Bild des Fensters, bei jeder Bildrate
func test_jedes_bild() -> void:
	var a := await Arena.neu(lauf)
	for hz: int in [30, 60, 144]:
		Engine.physics_ticks_per_second = hz
		var g := _gegner(a, 99999.0)
		var daneben := []
		var bilder := 0
		for n in 80:
			g.global_position = _vor(Spiel.fistus)
			g.gekontert_zeit = 0.0
			g.konter_zahl = 0
			await _schritt(2)
			g.beginne("security_schlag")
			await _bis_fenster(g)
			await _schritt(n)
			Input.action_press("treten")
			# Die Engine meldet einen Druck erst im nächsten Bild. Ist der Schlag bis dahin gefallen, kam er zu spät.
			await _schritt()
			if g.angriff.is_empty():
				bilder = n
				Input.action_release("treten")
				await _schritt(ceili(0.8 * hz))
				break
			await _schritt()
			Input.action_release("treten")
			await _schritt(ceili(0.4 * hz))
			if g.konter_zahl != 1:
				daneben.append(n)
			Spiel.fistus.schutz_zeit = 0.0
		lauf.pruefe(daneben.is_empty() and bilder >= int(0.3 * hz), "%d Hz: %d Bilder, daneben %s" % [hz, bilder, daneben])
		g.queue_free()
		await _schritt(int(0.6 * hz))
	Engine.physics_ticks_per_second = 60
	await Arena.weg(a, lauf)


func test_fenster_im_rausch() -> void:
	var a := await Arena.neu(lauf)
	var g := _gegner(a)
	g.beginne("security_griff")
	for p: Array in [[0.0, 0.30], [50.0, 0.375], [100.0, 0.45]]:
		Spiel.koerper.pegel = p[0]
		g.ansage_ganz = 0.65
		lauf.pruefe(is_equal_approx(g.konterfenster(), p[1]), "Pegel %.0f: %.3f s" % [p[0], g.konterfenster()])
		g.ansage_ganz = 0.4
		lauf.pruefe(g.konterfenster() <= 0.4 * 0.7 + 0.001, "Kurze Ansage behält ein Stück Vorwarnung: %.3f" % g.konterfenster())
	Spiel.koerper.pegel = 0.0
	g.ansage_ganz = 0.65
	for z: float in [0.5, 1.5]:
		Spiel.zeitlauf = z
		lauf.pruefe(g.konterfenster() / z >= 0.299, "Zeitlauf %.1f: in echter Zeit %.2f s" % [z, g.konterfenster() / z])
	Spiel.zeitlauf = 1.0
	await Arena.weg(a, lauf)


func test_wuchtschlag() -> void:
	var a := await Arena.neu(lauf)
	var f := Spiel.fistus
	for wund: bool in [false, true]:
		var g := _gegner(a)
		await _schritt(2)
		var treffer := []
		var merke := func(t: Treffer, z: Node) -> void:
			if z == g:
				treffer.append(t)
		Ereignisse.treffer.connect(merke)
		g.beginne("schlaeger_schlag")
		await _bis_fenster(g)
		await _tritt()
		await _schritt(28)
		if wund:
			g.wund_zeit = 5.0
		var vorher := g.leben
		await Arena.tippe(lauf, "schlagen")
		await _schritt(30)
		lauf.pruefe(absf(vorher - g.leben - 36.0) < 0.5, "Wuchtschlag%s: %.1f Schaden" % [" mit blutiger Nase" if wund else "", vorher - g.leben])
		var t: Treffer = treffer.back()
		lauf.pruefe(t.wucht and t.zaehne >= 4 and t.zaehne <= 6 and t.rueckstoss >= 5.0, "%d Zähne, %.1f m" % [t.zaehne, t.rueckstoss])
		lauf.pruefe(g.gekontert_zeit <= 0.0, "Die Offenheit ist verbraucht")
		await _schritt(40)
		g.global_position = _vor(f)
		vorher = g.leben
		await Arena.tippe(lauf, "schlagen")
		await _schritt(30)
		lauf.pruefe(vorher - g.leben > 0.0 and vorher - g.leben < 30.0, "Danach wieder normal: %.1f" % (vorher - g.leben))
		Ereignisse.treffer.disconnect(merke)
		g.queue_free()
		await _schritt(40)
	await Arena.weg(a, lauf)


func test_wann_nicht() -> void:
	var a := await Arena.neu(lauf)
	var f := Spiel.fistus
	var k := f.angriffe.konter
	var g := _gegner(a)
	await _schritt(2)
	g.beginne("security_griff")
	await _bis_fenster(g)
	await _schritt()
	lauf.pruefe(g._zeichen.visible and k.ziel() == g, "Sonst ginge es")
	g.eingefroren = 9.0
	var faelle := {
		"Amoklauf": [func() -> void: f.raserei_zeit = 5.0, func() -> void: f.raserei_zeit = 0.0],
		"Türprüfung": [func() -> void: f.in_pruefung = true, func() -> void: f.in_pruefung = false],
		"Festgehalten": [func() -> void: f.gehalten = true, func() -> void: f.gehalten = false],
		"Trinkt gerade": [func() -> void: f.beginne("konsumieren", 9.0, 1.0, func() -> void: pass), func() -> void: f.handlung = {}]}
	for name_: String in faelle:
		faelle[name_][0].call()
		lauf.pruefe(not k.versuche(), "%s: kein Konter" % name_)
		if name_ != "Trinkt gerade":
			g._zeichen._physics_process(0.0)
			lauf.pruefe(not g._zeichen.visible, "%s: auch kein Zeichen" % name_)
		faelle[name_][1].call()
	g._abbrechen()
	var opfer := a.puppe(f.global_position + Vector3(0, 0, 8), 50.0)
	f.angriffe.gepackter = opfer
	lauf.pruefe(not k.versuche(), "Mit einem Gepackten: kein Konter")
	f.angriffe.gepackter = null
	await Arena.weg(a, lauf)
	# Draufhauen verhindert ihn nicht
	a = await Arena.neu(lauf)
	g = _gegner(a)
	await _schritt(2)
	g.beginne("security_griff")
	await _bis_fenster(g)
	Spiel.fistus.angriffe.schlage("leicht")
	await _tritt()
	await _schritt(15)
	lauf.pruefe(g.konter_zahl == 1, "Aus dem eigenen Schlag heraus geht es")
	await Arena.weg(a, lauf)


## Zwei zugleich im Fenster: Es zählt, wen er ansieht, und der andere trifft ihn so lange nicht
func test_zwei_zugleich() -> void:
	var a := await Arena.neu(lauf)
	var f := Spiel.fistus
	var g := _gegner(a)
	var daneben := _gegner(a)
	daneben.global_position = f.global_position + f.vorn().rotated(Vector3.UP, 0.7) * 1.2
	await _schritt(2)
	daneben.beginne("security_schlag")
	g.beginne("security_schlag")
	await _bis_fenster(g)
	await _schritt(12)
	var vorher := Spiel.koerper.leben
	await _tritt()
	await _schritt(16)
	lauf.pruefe(g.konter_zahl == 1 and daneben.konter_zahl == 0, "Der in der Blickmitte zählt")
	lauf.pruefe(daneben.angriff.is_empty() and Spiel.koerper.leben >= vorher, "Der Schlag des anderen geht im Schutz ins Leere")
	await Arena.weg(a, lauf)


## Umbelegt zählt die neue Taste, und überall steht sie so da
func test_umbelegt() -> void:
	var a := await Arena.neu(lauf)
	var alt: Dictionary = Einstellungen.tasten.duplicate(true)
	Einstellungen.setze_taste("treten", KEY_J)
	Einstellungen.werte.steuerung_zeigen = true
	var g := _gegner(a)
	await _schritt(2)
	g.beginne("security_griff")
	await _bis_fenster(g)
	await _schritt(2)
	await lauf.process_frame
	lauf.pruefe(g._zeichen._kappe.lesbar().contains("J"), "Kappe am Gegner: %s" % g._zeichen._kappe.lesbar())
	lauf.pruefe(Einstellungen.taste_text("treten") == "J", "Leiste und Hinweis nehmen %s" % Einstellungen.taste_text("treten"))
	lauf.pruefe(a.anzeige.hilfen._uebersicht._blitz.get("treten", 0.0) > 0.8, "Die Kappe in der Leiste leuchtet")
	var weg := func(code: Key, an: bool) -> void:
		var e := InputEventKey.new()
		e.physical_keycode = code
		e.keycode = code
		e.pressed = an
		Input.parse_input_event(e)
		Input.flush_buffered_events()
	weg.call(KEY_F, true)
	await _schritt(2)
	weg.call(KEY_F, false)
	lauf.pruefe(g.eingefroren <= 0.0 and not g.angriff.is_empty(), "Die alte Taste tut nichts mehr")
	weg.call(KEY_J, true)
	await _schritt(2)
	weg.call(KEY_J, false)
	await _schritt(15)
	lauf.pruefe(g.konter_zahl == 1, "Die neue kontert")
	Einstellungen.werte.steuerung_zeigen = false
	Einstellungen.tasten = alt
	Einstellungen.wende_an()
	await Arena.weg(a, lauf)


## Egal, was den Kontertritt unterbricht, und in welchem Bild: Niemand bleibt eingefroren, die Zeit läuft normal weiter
func test_abbruch() -> void:
	var a := await Arena.neu(lauf)
	var f := Spiel.fistus
	for art: String in ["ab", "weg", "tot", "szene"]:
		for n in 21:
			# Die Abgebrochenen treffen ihn, ohne das verlöre er irgendwann und das Spiel lüde neu
			Spiel.koerper.leben = 100.0
			var g := _gegner(a)
			await _schritt(2)
			g.beginne("schlaeger_schlag")
			await _bis_fenster(g)
			Input.action_press("treten")
			await _schritt(2 + n)
			Input.action_release("treten")
			match art:
				"ab": f.brich_ab()
				"weg": g.free()
				"tot": g.falle(Treffer.neu(null, "aufprall", 1.0))
				"szene":
					var s := Zwischenszene.new()
					Spiel.szene_beginnt(s)
					await _schritt(20)
					lauf.pruefe(not g._zeichen.visible and Engine.time_scale == 1.0, "In der Szene kein Stern und keine Zeitlupe (%d)" % n)
					Spiel.szene_endet(s)
					s.free()
			await _schritt(75)
			var gut := f.handlung.is_empty() and Engine.time_scale == 1.0 and f.angriffe.konter._opfer == null
			if is_instance_valid(g):
				gut = gut and g.eingefroren <= 0.0 and (g.liegt or g.angriff.is_empty())
				g.queue_free()
			lauf.pruefe(gut, "Abbruch „%s“ nach %d Bildern" % [art, n])
			await _schritt(40)
	await Arena.weg(a, lauf)


func test_hinweise_und_punkte() -> void:
	var a := await Arena.neu(lauf)
	var kr := a.krawatte
	var wie_oft := func(n: String) -> int: return kr._wartend.filter(func(w: Dictionary) -> bool: return w.name == n).size() + Spiel.stand.dauerhaft.hinweise.count(n)
	var g := _gegner(a)
	await _schritt(2)
	for i in 3:
		g.beginne("schlaeger_schlag")
		await _schritt(60)
	lauf.pruefe(wie_oft.call("konter") == 1, "Die Krawatte erklärt es einmal: %d" % wie_oft.call("konter"))
	Spiel.stand.merke(Spiel.stand.dauerhaft.hinweise, "konter")
	for i in 5:
		a.krawatte._wartend = a.krawatte._wartend.filter(func(w: Dictionary) -> bool: return w.name != "konter")
		g.global_position = _vor(Spiel.fistus)
		g.beginne("schlaeger_schlag")
		await _schritt(80)
	lauf.pruefe(wie_oft.call("konter_nochmal") == 1, "Und erinnert einmal: %d" % wie_oft.call("konter_nochmal"))
	lauf.pruefe("konter" in Krawatte.NUR_EINMAL and "konter_nochmal" in Krawatte.NUR_EINMAL, "Auch nach Niederlagen nicht wieder")
	var taten := []
	var merke := func(art: String, _o: Vector3, _w: Node) -> void: taten.append(art)
	Ereignisse.schandtat.connect(merke)
	for i in 5:
		g.global_position = _vor(Spiel.fistus)
		Spiel.fistus.schutz_zeit = 0.0
		g.gekontert_zeit = 0.0
		await _schritt(3)
		g.beginne("schlaeger_schlag")
		await _bis_fenster(g)
		await _schritt(2)
		if i == 0:
			var kappe: Kappenschild = g._zeichen._kappe
			lauf.pruefe(kappe != null and kappe.visible and kappe.lesbar().contains(Einstellungen.taste_text("treten")), "Die belegte Taste hängt am Gegner")
			lauf.pruefe(Spiel.fistus.angriffe.konter.leuchtet, "Die Kappe in der Leiste leuchtet")
		elif i == 4:
			lauf.pruefe(not g._zeichen._kappe.visible, "Ab dem vierten Mal nicht mehr")
		await _tritt()
		await _schritt(45)
	Ereignisse.schandtat.disconnect(merke)
	lauf.pruefe(taten.count("konter") == 3 and g.konter_zahl == 5, "Punkte je Gegner dreimal: %d bei %d Kontern" % [taten.count("konter"), g.konter_zahl])
	await Arena.weg(a, lauf)


## Die drei Zwischenkämpfer: Jede Kampfart hat genau einen markierten Angriff, und er hört wirklich auf
func test_zwischengegner() -> void:
	for art: String in Zwischengegner.ARTEN:
		var a := await Arena.neu(lauf)
		var f := Spiel.fistus
		Spiel.koerper.steht_still = true
		var gast := Gast.neu("meckerer")
		gast.position = _vor(f, 1.4)
		a.add_child(gast)
		await _schritt()
		var g := Zwischengegner.aus(gast, "club_1", art)
		a.add_child(g)
		gast.queue_free()
		await _schritt()
		g.beginne_kampf()
		g.wartet = false
		var markiert := []
		for i in 6:
			g._zaehlt = i
			for weit: float in [1.0, 5.0]:
				var n := g.waehle_angriff(weit)
				if g.darf_gekontert_werden(n) and not n in markiert:
					markiert.append(n)
		lauf.pruefe(markiert.size() == 1, "%s hat einen markierten Angriff: %s" % [art, markiert])
		g.global_position = _vor(f, 1.4)
		g.beginne(markiert[0])
		await _bis_fenster(g)
		f.schaue_an(g.mitte())
		await _tritt()
		await _schritt(16)
		lauf.pruefe(g.figur._grund_an.contains("torkeln"), "%s torkelt" % art)
		lauf.pruefe(g.konter_zahl == 1 and g.gekontert_zeit > 0.0 and g.angriff.is_empty() and not f.gehalten and g.konter_sperre > 0.0, "%s steht offen" % art)
		await _schritt(90)
		lauf.pruefe(g.kann_handeln() and not g.liegt, "%s kämpft danach weiter" % art)
		await Arena.weg(a, lauf)


# --- Bosse ----------------------------------------------------------------

func _boss(b: Boss, name_: String) -> void:
	var f := Spiel.fistus
	Spiel.koerper.leben = 100.0
	b.pause = 99.0
	b.wechsel_zeit = 0.0
	f.brich_ab()
	f.global_position = b.global_position - b.global_basis.z * 1.4
	f.schaue_an(b.mitte())
	await _schritt(3)
	var vorher := b.leben
	b.beginne(name_)
	await _schritt(2)
	var k := f.angriffe.konter
	lauf.pruefe(b.konterbar() and b._zeichen.visible and b._zeichen._stern.visible == not b is Kante, "%s holt aus und zeigt es (%s)" % [name_, [b.konterbar(), k.moeglich(), b.abstand(f), b.freie_bahn(f), f.boden_zeit, f.gehalten, Spiel.szene]])
	await _bis_fenster(b)
	await _tritt()
	await _schritt(14)
	lauf.pruefe(b.konter_zahl > 0 and b.angriff.is_empty() and b.gekontert_zeit > 0.5, "%s gekontert, offen %.2f s" % [name_, b.gekontert_zeit])
	lauf.pruefe(vorher - b.leben > 0.0 and Spiel.koerper.leben >= 100.0, "Er nimmt %.0f Schaden, Fistus keinen" % (vorher - b.leben))
	lauf.pruefe(b.benommen(), "Er gilt als benommen")
	if b is Broesel or b is Huckepack:
		lauf.pruefe(b.figur._grund_an.contains(b.konter_haltung), "Haltung %s: %s" % [b.konter_haltung, b.figur._grund_an])
	var ort := b.global_position
	vorher = b.leben
	var treffer := []
	var merke := func(t: Treffer, z: Node) -> void:
		if z == b:
			treffer.append(t)
	Ereignisse.treffer.connect(merke)
	await _schritt(12)
	await Arena.tippe(lauf, "schlagen")
	await _schritt(20)
	Ereignisse.treffer.disconnect(merke)
	var wucht: Treffer = treffer.back() if not treffer.is_empty() else null
	lauf.pruefe(wucht != null and wucht.wucht and wucht.rueckstoss <= 0.5 and wucht.zaehne in [4, 5, 6], "Wuchtschlag mit höchstens 0,5 m Rückstoß und 4 bis 6 Zähnen")
	lauf.pruefe(vorher - b.leben >= 35.0 and Kaempfer.weit(ort, b.global_position) <= 0.75, "Wuchtschlag %.0f, geschoben %.2f m" % [vorher - b.leben, Kaempfer.weit(ort, b.global_position)])
	lauf.pruefe(b.konter_sperre > Konter.wert("boss_sperre") - 1.0, "Gesperrt: %.1f s" % b.konter_sperre)
	b.beginne(name_)
	await _schritt(2)
	lauf.pruefe(not b.konterbar() and not b._zeichen.visible, "In der Sperre erscheint nichts")
	b._abbrechen()


func test_jannik() -> void:
	var z := await Zonenlauf.neu(lauf, 1)
	Spiel.koerper.steht_still = true
	await Arena.warte(lauf, 1.2)
	z.starte_boss("", 1)
	await Arena.warte(lauf, 0.3)
	z.strich.pause = 99.0
	z.strich.global_position = z.kante.global_position + z.kante.global_basis * Vector3(0.9, 0, -1.2)
	await _boss(z.kante, "kante_schwinger")
	lauf.pruefe(not z.strich.klammert and Spiel.fistus.bremse == 1.0, "Kai hängt nicht mehr am Bein")
	await Zonenlauf.weg(z, lauf)


func test_huckepack() -> void:
	var z := await Zonenlauf.neu(lauf, 2)
	z.beginne_pruegelei()
	await Zonenlauf.einmarsch_vorbei(lauf)
	for g: Node in lauf.get_nodes_in_group("figuren"):
		if g is Gegner and not g is Huckepack:
			g.pause = 999.0
	var h: Huckepack = z.pruegelei.huckepack
	h._becher_in = 99.0
	h._sturm_in = 99.0
	await _boss(h, "huckepack_doppel")
	lauf.pruefe(h._zweiter <= 0.0, "Der zweite Schlag fällt aus")
	await Zonenlauf.weg(z, lauf)


func test_albrecht() -> void:
	for phase: int in [1, 3]:
		var z := await Zonenlauf.neu(lauf, 2)
		z.starte_boss("broesel", phase)
		await Arena.warte(lauf, 2.6)
		var b: Broesel = z.broesel
		b._abbrechen()
		b._geht_trinken = false
		for n: String in ["_griff_in", "_ramme_in", "_wild_in", "_glatze_in"]:
			b.set(n, 0.0 if n == ("_wild_in" if phase == 3 else "_griff_in") else 99.0)
		await _boss(b, "broesel_wild" if phase == 3 else "broesel_griff")
		lauf.pruefe((b._wild_in if phase == 3 else b._griff_in) > 0.5, "Er wiederholt denselben Angriff nicht sofort")
		await Zonenlauf.weg(z, lauf)


func test_udo() -> void:
	var z := await Zonenlauf.neu(lauf, 4)
	z.starte_boss("ingo", 1)
	await Arena.warte(lauf, 1.0)
	var i: Ingo = z.ingo
	i._abbrechen()
	i._eroeffnet = true
	i.pose_zeit = 0.0
	i.global_position = Ingo.MITTE
	await _boss(i, "ingo_staender")
	await Zonenlauf.weg(z, lauf)


## Der Stern verriete den echten: Im Trip hat ihn keiner der drei
func test_trip() -> void:
	var z := await Zonenlauf.neu(lauf, 4)
	var f := Spiel.fistus
	f.schutz_zeit = 999.0
	z.starte_boss("ingo", 2)
	await Arena.warte(lauf, 1.2)
	z.ingo.nimm_treffer(Treffer.neu(f, "leicht", 9000.0))
	for i in 1500:
		if z.trip and z.trip.teil == Trip.Teil.KAMPF:
			break
		await lauf.physics_frame
	var wer := {}
	var sterne := 0
	var trifft := 0
	for i in 900:
		for u: TripIngo in z.trip.ingos:
			if not u.angriff.is_empty():
				wer[u] = true
				if u.abstand(f) <= Konter.wert("reichweite"):
					trifft += 1
			if u.konterbar() or u._zeichen != null:
				sterne += 1
		var naechster: TripIngo = z.trip.ingos[i / 300]
		f.global_position = naechster.global_position - naechster.global_basis.z * 1.2
		f.schaue_an(naechster.mitte())
		if f.angriffe.konter.ziel(9.0) != null:
			sterne += 1
		await lauf.physics_frame
	lauf.pruefe(z.trip.ingos.size() == 3 and trifft > 0, "%d der drei holen vor ihm aus" % wer.size())
	lauf.pruefe(sterne == 0, "Keiner hat einen Stern, keiner lässt sich kontern")
	await Zonenlauf.weg(z, lauf)


## Bringt der Kontertritt ihn in die nächste Phase, gewinnt der Phasenwechsel
func test_phasenwechsel() -> void:
	var z := await Zonenlauf.neu(lauf, 2)
	z.starte_boss("broesel", 1)
	await Arena.warte(lauf, 2.6)
	var b: Broesel = z.broesel
	var f := Spiel.fistus
	b._abbrechen()
	b.pause = 99.0
	b.leben = float(b.kerben[0]) + 1.0
	f.global_position = b.global_position - b.global_basis.z * 1.4
	f.schaue_an(b.mitte())
	await _schritt(3)
	b.beginne("broesel_griff")
	await _bis_fenster(b)
	await _tritt()
	await _schritt(15)
	lauf.pruefe(b.phase == 2 and b.konter_zahl == 0 and b.gekontert_zeit <= 0.0 and b.konter_sperre <= 0.0, "Phase %d, der Konter verfällt" % b.phase)
	lauf.pruefe(b.eingefroren <= 0.0 and b.angriff.is_empty(), "Nichts bleibt hängen")
	await Zonenlauf.weg(z, lauf)


## Konter ist Kür: Er verkürzt den Kampf gegen Albrecht höchstens um ein Fünftel
func test_kampfdauer() -> void:
	var mit := 0.0
	var ohne := 0.0
	# Zwei Kämpfe im Mittel, ein einzelner schwankt um ein paar Sekunden
	for saat: int in [7, 11]:
		mit += await _kampf(true, saat) / 2.0
		ohne += await _kampf(false, saat) / 2.0
	print("Albrecht: ohne Konter %.1f s, mit Konter %.1f s" % [ohne, mit])
	lauf.pruefe(ohne < 400.0 and mit < 400.0, "Beide gewinnen: %.1f und %.1f s" % [ohne, mit])
	lauf.pruefe(mit >= ohne * 0.8, "Mit Konter %.0f %% der Zeit" % (100.0 * mit / ohne))


## Läuft ihm nach und haut drauf, bis er liegt
func _kampf(kontert: bool, saat: int) -> float:
	var z := await Zonenlauf.neu(lauf, 2)
	Spiel.zufall.seed = saat
	z.starte_boss("broesel", 1)
	var b: Broesel = z.broesel
	var f := Spiel.fistus
	var zeit := 0.0
	var an := false
	while not b.liegt and zeit < 400.0:
		Spiel.koerper.leben = 100.0
		if Spiel.szene == null and not f.gehalten:
			var weg := (f.global_position - b.global_position).slide(Vector3.UP)
			if weg.length() > 1.5 and b.sturm.is_empty():
				f.global_position = f.global_position.move_toward(b.global_position + weg.normalized() * 1.3, 5.0 / 60.0)
			f.schaue_an(b.mitte())
		an = not an
		var tritt := kontert and b.im_konterfenster()
		for t: String in ["treten", "schlagen"]:
			if an and (t == "treten") == tritt:
				Input.action_press(t)
			else:
				Input.action_release(t)
		await lauf.physics_frame
		zeit += 1.0 / 60.0
	if kontert:
		lauf.pruefe(b.konter_zahl >= 3, "Er hat %d-mal gekontert" % b.konter_zahl)
	for t: String in ["treten", "schlagen"]:
		Input.action_release(t)
	await Zonenlauf.weg(z, lauf)
	return zeit
