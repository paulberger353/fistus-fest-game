class_name Zonenlauf
extends RefCounted
## Stellt für Tests eine echte Zone hin, ohne Menü und Ladebildschirm.


static func neu(lauf: SceneTree, nummer: int, vorher := Callable()) -> Zone:
	Spiel.zufall.seed = 3
	Spiel.schreibt = true
	Spiel.setze_uebungsstand(nummer)
	Spiel.stand.dauerhaft.pflichtbier = true
	Spiel.koerper.pegel = 50.0
	Spiel.kampf = Kampfleitung.new()
	Spiel._prueft_angriffe = false
	if vorher.is_valid():
		vorher.call()
	var z: Zone = load("res://szenen/%s.tscn" % Spiel.SZENEN["zone%d" % nummer]).instantiate()
	# Wege sofort berechnen: Im Hintergrund werden sie auf voller Maschine erst fertig, wenn der Test schon läuft
	NavigationServer3D.map_set_use_async_iterations(lauf.root.find_world_3d().navigation_map, false)
	lauf.root.add_child(z)
	Spiel.koerper.steht_still = true
	Spiel.fistus.schutz_zeit = 0.0
	await Arena.warte(lauf, 0.1)
	return z


static func weg(z: Zone, lauf: SceneTree) -> void:
	for aktion: String in Belegung.STANDARD:
		Input.action_release(aktion)
	# Eine Klammer im Bild heißt: Hier steht ein Text, der keine Kappe zeichnen kann
	for n in lauf.root.find_children("*", "", true, false):
		if (n is Label or n is Label3D or n is RichTextLabel) and "{taste:" in n.text and "fehler" in lauf:
			lauf.fehler += 1
			printerr("  Klammer statt Kappe an %s: %s" % [n.get_path(), n.text])
	# Erst abmelden: Sonst folgt auf die beendete Szene gleich die nächste
	z.queue_free()
	if Spiel.szene:
		Spiel.szene.ende()
	await lauf.process_frame
	await lauf.process_frame


## Große Prügelei bis in den Kampf: Der Einmarsch wird übersprungen
static func pruegelei(z: Zone, lauf: SceneTree) -> void:
	z.beginne_pruegelei()
	await einmarsch_vorbei(lauf)


static func einmarsch_vorbei(lauf: SceneTree) -> void:
	for i in 5:
		if Spiel.szene is Einmarsch:
			Spiel.szene.ende()
			break
		await lauf.process_frame
	await Arena.warte(lauf, 0.2)


## Wartet, bis die laufende Zwischenszene vorbei ist
static func szene_vorbei(lauf: SceneTree) -> void:
	var n := 0
	while Spiel.szene and n < 3000:
		await lauf.process_frame
		n += 1


## Schlussparty ohne den Sprung vom Pult davor
static func party(z: Zone, lauf: SceneTree) -> void:
	z.springe_zu("party")
	for i in 30:
		if Spiel.szene:
			break
		await lauf.process_frame
	if Spiel.szene:
		Spiel.szene.ende()
	await lauf.process_frame
