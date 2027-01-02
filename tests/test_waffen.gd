extends RefCounted
## Zehn Schlagwaffen: jede trifft, hält so lange wie versprochen, lässt sich werfen und kann etwas Eigenes.

var lauf: SceneTree


func _schlag(a: Arena, art: String) -> void:
	Spiel.fistus.angriffe.schlage(art)
	await Arena.warte(lauf, Werte.zahl("kampf", art + ".dauer") + 0.35)


func test_vollstaendig() -> void:
	lauf.pruefe(Waffen.ARTEN.size() == 10, "Zehn Waffen: %d" % Waffen.ARTEN.size())
	for art: String in Waffen.ARTEN:
		lauf.pruefe(Sache.neu(art).ist_waffe(), art + " ist eine Waffe")
		for n: String in ["schaden", "reichweite", "winkel", "dauer", "taumeln", "rueckstoss", "betaeubt", "blut", "haelt", "wurf"]:
			lauf.pruefe(Werte.gibt_es("kampf", "%s.%s" % [art, n]), "%s hat %s" % [art, n])
		lauf.pruefe(Texte.gibt_es("waffe." + art) and Texte.gibt_es("ding." + art), art + " hat Namen und Spruch")
		for t: String in [Waffen.ARTEN[art].klang, Waffen.ARTEN[art].ende]:
			lauf.pruefe(["%s.wav", "%s_1.wav", "%s.ogg", "%s_1.ogg"].any(func(n: String) -> bool: return ResourceLoader.exists("res://ton/" + n % t)), "Ton %s da" % t)
		var netz := Waffen.netz(art)
		lauf.pruefe(netz.get_aabb().size.y > 0.3 and netz.get_aabb().position.y > -0.05, "%s steht aufrecht" % art)
		lauf.pruefe(_orte_zu(art) > 0, art + " liegt irgendwo herum")


func _orte_zu(art: String) -> int:
	var n := 0
	for liste: Array in Waffenplatz.ORTE.values():
		n += liste.filter(func(e: Array) -> bool: return e[0] == art).size()
	return n


## An keiner sperrigen Waffe hängt Fistus in einem Gang fest: Gegenüber der nächsten Wand bleiben 90 cm für seine 70
func test_vorbeikommen() -> void:
	for nummer: int in Waffenplatz.ORTE:
		var z := await Zonenlauf.neu(lauf, nummer)
		await Arena.warte(lauf, 0.2)
		var raum := z.get_world_3d().direct_space_state
		for e: Array in Waffenplatz.ORTE[nummer]:
			if not e[0] in Waffenplatz.SPERRIG:
				continue
			var ab := Vector3(e[1].x, floorf(e[1].y + 0.3) + 0.45, e[1].z)
			var frei: Array[float] = []
			for i in 16:
				var t := raum.intersect_ray(PhysicsRayQueryParameters3D.create(ab, ab + Vector3.RIGHT.rotated(Vector3.UP, TAU * i / 16.0) * 3.0, 1))
				frei.append(ab.distance_to(t.position) if t else 3.0)
			var gegenueber := frei[(frei.find(frei.min()) + 8) % 16]
			lauf.pruefe(gegenueber >= 1.06, "Zone %d: %s lässt Platz: %.2f m" % [nummer, e[0], gegenueber])
		await Zonenlauf.weg(z, lauf)


func test_trifft_und_haelt() -> void:
	for art: String in Waffen.ARTEN:
		var a := await Arena.neu(lauf, 2)
		var k := a.puppe(Vector3(0, 0, -1.2), 9999.0)
		var hin := []
		var c := func(was: String) -> void: hin.append(was)
		Ereignisse.waffe_hin.connect(c)
		Spiel.hand = Sache.neu(art)
		var haelt := int(Werte.zahl("kampf", art + ".haelt"))
		var vorher := k.leben
		for i in haelt:
			lauf.pruefe(Spiel.hand != null, "%s hält Schlag %d" % [art, i + 1])
			k.global_position = Vector3(0, 0, -1.2)
			k.velocity = Vector3.ZERO
			await _schlag(a, art)
		lauf.pruefe(k.leben <= vorher - Werte.zahl("kampf", art + ".schaden") * 0.5 * haelt, "%s tut weh: %.1f" % [art, vorher - k.leben])
		lauf.pruefe(Spiel.hand == null and hin == [art], "%s ist nach %d Treffern hin: %s" % [art, haelt, hin])
		Ereignisse.waffe_hin.disconnect(c)
		await Arena.weg(a, lauf)


## Tritt und Messer nutzen nur sich selbst ab
func test_tritt_schont_die_waffe() -> void:
	var a := await Arena.neu(lauf, 2)
	a.puppe(Vector3(0, 0, -1.2), 9999.0)
	Spiel.hand = Sache.neu("huetchen")
	for angriff: String in ["tritt", "zustechen", "kopfnuss"]:
		Spiel.fistus.haende.hat_getroffen(angriff)
	lauf.pruefe(Spiel.hand != null and Spiel.hand.schlaege == 0, "Der Pylon bleibt ganz")
	await Arena.weg(a, lauf)


## In die Luft geschlagen nutzt sich nichts ab
func test_daneben() -> void:
	var a := await Arena.neu(lauf, 2)
	Spiel.hand = Sache.neu("gitarre")
	await _schlag(a, "gitarre")
	lauf.pruefe(Spiel.hand != null and Spiel.hand.schlaege == 0, "Daneben kostet nichts")
	await Arena.weg(a, lauf)


func test_wurf() -> void:
	for art: String in ["zwerg", "fisch", "barhocker"]:
		var a := await Arena.neu(lauf, 2)
		var k := a.puppe(Vector3(0, 0, -4), 500.0)
		Spiel.hand = Sache.neu(art)
		Spiel.fistus.haende.wirf()
		await Arena.warte(lauf, 1.6)
		lauf.pruefe(Spiel.hand == null and k.leben < 500.0, "%s fliegt und trifft: %.1f" % [art, 500.0 - k.leben])
		await Arena.weg(a, lauf)


func test_huetchen() -> void:
	var a := await Arena.neu(lauf, 2)
	var k := a.gegner(Vector3(0, 0, -1.2), 500.0)
	k.figur = Figur.spielfigur("gast_05")
	k.add_child(k.figur)
	Spiel.hand = Sache.neu("huetchen")
	await _schlag(a, "huetchen")
	lauf.pruefe(k.has_meta("huetchen") and k.blind_zeit > 2.0, "Es sitzt, und er sieht nichts: %.1f s" % k.blind_zeit)
	await Arena.warte(lauf, Werte.zahl("kampf", "huetchen.blind") + 0.3)
	lauf.pruefe(not k.has_meta("huetchen"), "Danach nimmt er es ab")
	await Arena.weg(a, lauf)


## Mit jeder Waffe in der Hand stehen die passenden Tasten da, beim Löscher zusätzlich das Sprühen
func test_tasten() -> void:
	var z := await Zonenlauf.neu(lauf, 1)
	for art: String in Waffen.ARTEN:
		Spiel.hand = Sache.neu(art)
		var worte: Array = z.anzeige.hilfen._lage(Spiel.fistus, true).map(func(e: Array) -> String: return e[1])
		lauf.pruefe(Texte.text("steuerung.werfen") in worte, art + " lässt sich werfen")
		lauf.pruefe((Texte.text("steuerung.spruehen") in worte) == (art == "loescher"), art + ": Sprühen nur beim Löscher")
	Spiel.hand = null
	await Zonenlauf.weg(z, lauf)


func test_schaum() -> void:
	var a := await Arena.neu(lauf, 2)
	var vorn := a.puppe(Vector3(0, 0, -2.0), 100.0)
	var hinten := a.puppe(Vector3(0, 0, 2.0), 100.0)
	for k: Kaempfer in [vorn, hinten]:
		if not k.is_in_group("figuren"):
			k.add_to_group("figuren")
	var s := Sache.neu("loescher")
	Spiel.hand = s
	var voll := s.portionen
	s.schlaege = 1
	lauf.pruefe(s.voll(), "Auch nach einem Schlag ist noch Schaum drin")
	lauf.pruefe(Dingname.von_sache(s) == Texte.text("ding.loescher"), "Und er heißt noch Feuerlöscher: " + Dingname.von_sache(s))
	Spiel.fistus.haende.konsumiere()
	await Arena.warte(lauf, Werte.zahl("kampf", "loescher.schaum_dauer") + 0.2)
	lauf.pruefe(s.portionen == voll - 1, "Ein Stoß weniger: %d" % s.portionen)
	var boss := a.puppe(Vector3(0, 0, -1.5), 100.0)
	boss.ist_boss = true
	boss.add_to_group("figuren")
	Waffen.spruehe(Spiel.fistus)
	lauf.pruefe(boss.blind_zeit <= 0.0, "Ein Boss wischt sich den Schaum weg")
	lauf.pruefe(vorn.blind_zeit > 0.0 and hinten.blind_zeit <= 0.0, "Nur wer vorn steht, sieht nichts")
	await Arena.weg(a, lauf)


## Alle Plätze sind erreichbar: nichts steckt in der Wand oder schwebt, und es kommt Nachschub
func test_plaetze() -> void:
	for nummer in range(1, 5):
		var z := await Zonenlauf.neu(lauf, nummer)
		var plaetze := z.get_tree().get_nodes_in_group("waffenplatz")
		lauf.pruefe(plaetze.size() == 5, "Zone %d hat fünf Waffenplätze: %d" % [nummer, plaetze.size()])
		var raum := z.get_world_3d().direct_space_state
		var karte := z.get_world_3d().navigation_map
		var bis := Time.get_ticks_msec() + 20000
		while NavigationServer3D.map_get_path(karte, z.start, z.start + Vector3(1, 0, 0), true).is_empty() and Time.get_ticks_msec() < bis:
			await lauf.physics_frame
		for v: Vorrat in plaetze:
			lauf.pruefe(v.stuecke().size() == 1, "Zone %d: Bei %s liegt etwas" % [nummer, v.global_position])
			# Auf einem Möbel liegt kein Weg, gefragt ist der Boden davor
			var davor := v.global_position
			while davor.y > 0.1 and NavigationServer3D.map_get_closest_point(karte, davor).y > v.global_position.y:
				davor.y -= 0.2
			var weg := NavigationServer3D.map_get_path(karte, z.start, davor, true)
			var rest := Vector2(weg[-1].x - v.global_position.x, weg[-1].z - v.global_position.z).length() if weg else 99.0
			lauf.pruefe(rest < 1.5 and absf(weg[-1].y - v.global_position.y) < 1.6, "Zone %d: Der Weg vom Start endet %.1f m vor %s" % [nummer, rest, v.global_position])
			# Von irgendwo ringsum kommt Fistus mit freiem Blick heran
			var ziel := v.global_position + Vector3.UP * 0.25
			var frei := false
			for i in 16:
				var steht := v.global_position + Vector3(1.3, 0, 0).rotated(Vector3.UP, TAU * i / 16.0)
				var boden := raum.intersect_ray(PhysicsRayQueryParameters3D.create(steht + Vector3.UP * 0.4, steht + Vector3.DOWN * 1.6, Kaempfer.EBENE_WELT))
				if boden.is_empty():
					continue
				var auge: Vector3 = boden.position + Vector3.UP * 1.6
				if raum.intersect_ray(PhysicsRayQueryParameters3D.create(auge, ziel, Kaempfer.EBENE_WELT)).is_empty():
					frei = true
			lauf.pruefe(frei, "Zone %d: %s bei %s ist erreichbar" % [nummer, v.stuecke()[0].sache.art if v.stuecke() else "?", v.global_position])
			# Gemessen wird am Netz selbst, manche Waffe steht kopfüber
			var kasten := AABB(v.global_position, Vector3.ZERO)
			for m: MeshInstance3D in v.stuecke()[0].find_children("*", "MeshInstance3D", true, false):
				kasten = m.global_transform * m.get_aabb()
			var mitte := kasten.get_center()
			var drunter := raum.intersect_ray(PhysicsRayQueryParameters3D.create(mitte, Vector3(mitte.x, kasten.position.y - 0.15, mitte.z), Kaempfer.EBENE_WELT))
			var wand := false
			for i in 16:
				wand = wand or not raum.intersect_ray(PhysicsRayQueryParameters3D.create(v.global_position + Vector3.UP * 0.2, v.global_position + Vector3.UP * 0.2 + Vector3(0.45, 0, 0).rotated(Vector3.UP, TAU * i / 16.0), Kaempfer.EBENE_WELT)).is_empty()
			lauf.pruefe(not drunter.is_empty() or wand, "Zone %d: Bei %s schwebt nichts" % [nummer, v.global_position])
		await Zonenlauf.weg(z, lauf)
