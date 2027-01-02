extends RefCounted
## Der Pegel überlebt Rauswurf und Niederlage: nie unter 25 %, nie über der Überdosis. Danach gibt es ein neues Ziel.

var lauf: SceneTree

## Vorher und danach in Prozent
const FAELLE := [[0.0, 25.0], [50.0, 50.0], [90.0, 90.0], [110.0, 99.0]]


func _neu() -> Zone:
	var z := await Zonenlauf.neu(lauf, 1, func() -> void: Spiel.stand.dauerhaft.pflichtbier = true)
	await Arena.warte(lauf, 0.4)
	return z


func test_regel() -> void:
	for fall: Array in FAELLE:
		var k := Koerper.new(Spielstand.new())
		k.stand.dauerhaft.pflichtbier = true
		k.schaeumt = fall[0] > 100.0
		k.neustart(fall[0])
		lauf.pruefe(k.pegel == fall[1] and not k.schaeumt, "Aus %.0f %% werden %.0f %%" % [fall[0], k.pegel])
	var nuechtern := Koerper.new(Spielstand.new())
	nuechtern.neustart(50.0)
	lauf.pruefe(nuechtern.pegel == 0.0, "Vor dem ersten Bier bleibt er nüchtern")


## Echter Rauswurf, danach liegt er im Müll und steht am Ende frei am Container
func test_rauswurf() -> void:
	for fall: Array in FAELLE:
		var z := await _neu()
		var ohne := z.aufgabe()
		Spiel.koerper.pegel = fall[0]
		z.erwischt()
		await lauf.process_frame
		lauf.pruefe(Spiel.szene is Containerwurf, "Er fliegt")
		Spiel.szene.ende()
		await lauf.process_frame
		await lauf.process_frame
		var s: Zwischenszene = Spiel.szene
		lauf.pruefe(s is Aufrappeln and s.darf_ueberspringen(), "Er wacht im Müll auf, überspringbar")
		var bilder := 0
		while Spiel.szene and bilder < 400:
			bilder += 1
			await lauf.process_frame
		lauf.pruefe(bilder > 150 and bilder < 200, "Das dauert rund 3 s: %d Bilder" % bilder)
		await lauf.process_frame
		var p := Spiel.koerper.pegel
		lauf.pruefe(absf(p - fall[1]) < 0.5, "Rauswurf mit %.0f %%: danach %.1f %%" % [fall[0], p])
		lauf.pruefe(Spiel.fistus.visible and Spiel.fistus.kamera.current and not lauf.paused, "Es geht aus seinen Augen weiter")
		lauf.pruefe(z.aufgabe() != ohne and z.aufgabe() == Texte.text("aufgabe.tuersteher"), "Neues Ziel: " + z.aufgabe())
		lauf.pruefe(z.has_node("Trost") and z.get_node("Trost").hat_bier(), "Bier steht bereit")
		await Zonenlauf.weg(z, lauf)


## Die anderen Wege behalten ihre Aufgabe
func test_andere_wege() -> void:
	var z := await _neu()
	z.erwischt_zahl = 1
	z.schlange.provoziere(z.schlange.gaeste()[0])
	lauf.pruefe(z._aufgabe_name() == "aufhetzen", "Aufhetzen geht weiter")
	z.schlange.provokationen = 0
	Spiel.stand.kleidung.append("hawaiihemd")
	lauf.pruefe(z._aufgabe_name() == "anstellen", "Mit Hemd kann er sich anstellen")
	await Zonenlauf.weg(z, lauf)


## Verlorene Prügelei: Spiel lädt den Zwischenspeicher, der Pegel kommt mit
func test_niederlage() -> void:
	for fall: Array in FAELLE:
		var z := await _neu()
		z.beginne_kampf()
		Spiel.koerper.pegel = fall[0]
		var alt := Spiel.koerper
		lauf.pruefe(Spiel.stand.merker.speicher == "tuersteher", "Der Kampf ist gespeichert")
		Spiel.lade_stand()
		lauf.pruefe(Spiel.koerper != alt and absf(Spiel.koerper.pegel - fall[1]) < 0.5, "Niederlage mit %.0f %%: danach %.1f %%" % [fall[0], Spiel.koerper.pegel])
		for i in 1200:
			if not Spiel.laedt:
				break
			await lauf.process_frame
		await lauf.process_frame
		var neu: Zone = Spiel.zone
		lauf.pruefe(neu != null and neu.aufgabe() == Texte.text("aufgabe.tuersteher"), "Neues Ziel nach der Niederlage")
		if is_instance_valid(z) and z != neu:
			z.queue_free()
		if neu:
			await Zonenlauf.weg(neu, lauf)
