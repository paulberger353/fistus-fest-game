extends RefCounted
## Regeln, die sich über alle Zonen ziehen und mit der Bühne fertig sind: Niederlagen, Namen, keine Ökos hinter der Bühne

var lauf: SceneTree


## L-ZONE-07: Jede der vier Szenen dauert fünf Sekunden, zeigt ihren Ort und eine Ausrede.
func test_vier_niederlagen() -> void:
	var orte := {1: "container", 2: "klo", 3: "kiste", 4: "haende"}
	var z := await Zonenlauf.neu(lauf, 4)
	for nummer: int in orte:
		Spiel.stand.zone = nummer
		var n := Niederlage.new()
		n.starte(z)
		await lauf.process_frame
		lauf.pruefe(n.kennung == "niederlage_%d" % nummer and n._kulisse.art == orte[nummer], "Zone %d: %s" % [nummer, n._kulisse.art])
		lauf.pruefe(n._kulisse._figuren.size() >= 1, "Fistus ist dabei")
		var bilder := 1
		var ausrede := false
		while is_instance_valid(n) and not n.beendet and bilder < 600:
			for l: Label in n.flaeche.find_children("*", "Label", false, false):
				ausrede = ausrede or l.text in Texte.alle("niederlage")
			bilder += 1
			await lauf.physics_frame
		lauf.pruefe(ausrede, "Zone %d: mit einer Ausrede" % nummer)
		lauf.pruefe(absf(bilder / 60.0 - 5.0) < 0.5, "Zone %d: %.2f s" % [nummer, bilder / 60.0])
		await lauf.process_frame
	Spiel.stand.zone = 4
	await Zonenlauf.weg(z, lauf)


## L-HUMOR-07: Alle Namen der Tabelle stehen genau so über den Köpfen, in den Leisten und auf den Schildern.
func test_namen() -> void:
	var alle := {}
	for nummer in [1, 2, 3, 4]:
		var z := await Zonenlauf.neu(lauf, nummer)
		for k: Kaempfer in lauf.get_nodes_in_group("figuren"):
			alle[k.name_text] = true
		# Winge kämpft nicht mit, er steht in seinem Wagen, und Maurice kommt erst ab 60 % Pegel
		if nummer == 1 and not z.find_children("*", "Winge", true, false).is_empty():
			alle["Winge"] = true
		if nummer == 2:
			Spiel.koerper.pegel = 90.0
			for i in 60 * 40:
				await lauf.physics_frame
				if lauf.get_nodes_in_group("figuren").any(func(k: Kaempfer) -> bool: return k is Maurice):
					alle["Maurice"] = true
					break
		if nummer == 4:
			z.ingo.beginne_kampf()
			await Arena.warte(lauf, 0.1)
			lauf.pruefe(z.anzeige._boss_name.text == "DJ Udo", "Die Leiste heißt: " + z.anzeige._boss_name.text)
		await Zonenlauf.weg(z, lauf)
	for n: String in ["DJ Udo", "Jannik", "Kai", "Albrecht", "Bio-Bernd", "Greta Grün", "Leopold von Schnöselburg", "Vivi Vibes", "Spitzer", "Winge", "Maurice", "Holger", "Till"]:
		lauf.pruefe(alle.has(n), "Es gibt " + n)
	lauf.pruefe("Spitzer's Schuppen" in Texte.alle("schild.eingang"), "Der Club heißt Spitzer's Schuppen")
	var worte := _alle_texte()
	for n: String in ["Blondie", "Bärchen"]:
		lauf.pruefe(n in worte, n + " kommt vor")


## L-CLUB-02: Hinter der Bühne und bei Udo gibt es keine Ökos, und nirgends steht eine echte Partei.
func test_keine_oekos() -> void:
	for nummer in [3, 4]:
		var z := await Zonenlauf.neu(lauf, nummer)
		var falsch := lauf.get_nodes_in_group("figuren").filter(func(k: Kaempfer) -> bool: return k.kennung in ["malte", "runa"] or k.stimme in ["malte", "runa"] or k.name_text in ["Bio-Bernd", "Greta Grün"])
		lauf.pruefe(falsch.is_empty(), "Zone %d: keine Ökos %s" % [nummer, falsch])
		lauf.pruefe(z.get("maria_auto") == null and lauf.get_nodes_in_group("zerstoerbar").all(func(d: Zerstoerbar) -> bool: return d.kennung != "lastenrad"), "Zone %d: kein Lastenrad" % nummer)
		await Zonenlauf.weg(z, lauf)
	var partei := RegEx.create_from_string("\\b(CDU|CSU|SPD|FDP|AfD|BSW|NPD|Volt|Die Linke|Die Grünen|Bündnis 90)\\b")
	var fund := partei.search(_alle_texte())
	lauf.pruefe(fund == null, "Keine echte Partei: " + (fund.get_string() if fund else ""))


func _alle_texte() -> String:
	var worte := ""
	for ab: String in Texte._abschnitte:
		worte += "\n".join(Texte.alle(ab)) + "\n"
	return worte


## Die Platzhalter aus der Anfangszeit sind weg: Albrecht und der Mann im Hawaiihemd haben eigene Dateien.
func test_keine_platzhalter() -> void:
	for alt: String in ["chef", "gast"]:
		lauf.pruefe(not ResourceLoader.exists("res://modelle/%s.glb" % alt), "%s.glb gibt es nicht mehr" % alt)
	for neu: String in ["albrecht", "hawaiigast"]:
		lauf.pruefe(ResourceLoader.exists("res://modelle/%s.glb" % neu), "%s.glb ist da" % neu)
	var a := await Arena.neu(lauf)
	var b := Broesel.new()
	a.add_child(b)
	lauf.pruefe(b.figur.name == "albrecht", "Albrecht ist Albrecht: %s" % b.figur.name)
	await Arena.weg(a, lauf)
