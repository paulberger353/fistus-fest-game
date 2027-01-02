class_name Anzeigenbogen
extends Node
## --bogen=anzeigen --foto=PFAD: die 16 Zustände aus Kapitel 19, zusammen 3840 × 2160, vier Bilder je Reihe,
## dazu jeder einzeln in 1920 × 1080 als PFAD_<name>.png. Der Test stellt dieselben Zustände her.

## Name: Zone
const ZUSTAENDE := {"frisch": 1, "voll": 2, "verletzt": 2, "boss": 2, "wut": 4, "krawatte": 2, "tuer": 1, "rauswurf": 2, "tafel": 1,
	"titel": 1, "mischung": 3, "idee": 4, "trip": 4, "party": 4, "test": 1, "tasten": 1}
const GROSS := Vector2i(1920, 1080)


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	var pfad := Aufruf.wert("foto").trim_suffix(".png")
	var bogen := Image.create(3840, 2160, false, Image.FORMAT_RGB8)
	bogen.fill(Color("#140a24"))
	get_window().size = GROSS
	var gut := true
	var i := 0
	var nur := Aufruf.wert("nur")
	for name_: String in ZUSTAENDE:
		if not nur.is_empty() and not name_ in nur.split(","):
			i += 1
			continue
		var z := await stelle(name_)
		for n in 4:
			await get_tree().process_frame
		await RenderingServer.frame_post_draw
		var b := get_viewport().get_texture().get_image()
		b.convert(Image.FORMAT_RGB8)
		gut = b.save_png("%s_%s.png" % [pfad, name_]) == OK and gut
		b.resize(960, 540, Image.INTERPOLATE_LANCZOS)
		bogen.blit_rect(b, Rect2i(0, 0, 960, 540), Vector2i(i % 4 * 960, i / 4 * 540))
		i += 1
		await raeume_auf(z)
	gut = bogen.save_png(pfad + ".png") == OK and gut
	Materialien.leeren()
	get_tree().quit(0 if gut else 1)


static func _warte(sekunden: float) -> void:
	await Engine.get_main_loop().create_timer(sekunden).timeout


## Stellt die Zone in diesen Zustand und gibt sie zurück
static func stelle(name_: String) -> Zone:
	var baum: SceneTree = Engine.get_main_loop()
	var nummer: int = ZUSTAENDE[name_]
	Spiel.zufall.seed = 3
	Spiel.setze_uebungsstand(nummer)
	Spiel.kampf = Kampfleitung.new()
	Spiel._prueft_angriffe = false
	Spiel.stand.dauerhaft.pflichtbier = name_ != "tafel"
	Spiel.stand.punkte = 12850
	var k := Spiel.koerper
	k.pegel = 45.0
	k.leben = 100.0
	var irre := {"voll": 3, "verletzt": 2, "krawatte": 3, "boss": 3, "mischung": 3, "wut": 4, "idee": 4, "trip": 4, "test": 1, "frisch": 1}
	if irre.get(name_, 1) > 1:
		Spiel.stand.dauerhaft.wahnsinn = Werte.zahl("fistus", "wahnsinn.stufe_%d" % irre[name_]) + 6.0
	# Alles gelernt, sonst käme die nächste Idee dazwischen
	Spiel.stand.dauerhaft.angriffe = ["flasche", "kopfnuss", "packen"] + (["raserei"] if nummer == 4 and name_ != "idee" else [])
	var z: Zone = load("res://szenen/%s.tscn" % Spiel.SZENEN["zone%d" % nummer]).instantiate()
	baum.root.add_child(z)
	k.steht_still = true
	Spiel.fistus.schutz_zeit = 999.0
	Spiel.fistus.gehalten = false
	await _warte(0.3)
	await _richte_ein(name_, z)
	return z


static func raeume_auf(z: Zone) -> void:
	var baum: SceneTree = Engine.get_main_loop()
	Werte.fehler.clear()
	baum.paused = false
	z.queue_free()
	if Spiel.szene:
		Spiel.szene.ende()
	for i in 3:
		await baum.process_frame



static func _nahe(z: Zone, zahl: int) -> Array[Kaempfer]:
	var liste: Array[Kaempfer] = []
	for k: Kaempfer in z.get_tree().get_nodes_in_group("figuren"):
		if k != Spiel.fistus and not k.liegt and k.is_visible_in_tree():
			liste.append(k)
	liste.sort_custom(func(a: Kaempfer, b: Kaempfer) -> bool: return a.abstand(Spiel.fistus) < b.abstand(Spiel.fistus))
	return liste.slice(0, zahl)


static func _richte_ein(name_: String, z: Zone) -> void:
	var f := Spiel.fistus
	var k := Spiel.koerper
	match name_:
		"frisch":
			k.pegel = 40.0
			f.global_position = Vector3(8.7, 0.02, 3.35)
			f.schaue_an(z.kofferraum.stuecke()[1].global_position + Vector3.UP * 0.1)
		"voll":
			k.pegel = 110.0
			k.leben = 60.0
			k.drang = 100.0
			# Überschäumen gibt es nur, wenn der Körper weiterläuft
			k.steht_still = false
			Spiel.wertung.multiplikator = 5
			Spiel.wertung.kombi_rest = 6.0
			z.wunschliste.aktiv = 1
			for art: String in ["klauen", "pinkeln", "beleidigen", "zerstoeren"]:
				Ereignisse.schandtat.emit(art, f.global_position, null)
			Spiel.wertung.multiplikator = 5
			Spiel.wertung.kombi_rest = 6.0
		"verletzt":
			k.leben = 15.0
			k.drang = 60.0
			var wer := _nahe(z, 3)
			var worte := ["mach mal platz, du suffkopp!", "Der blutet ja wie Sau!", "Lass den, der hat genug."]
			for i in wer.size():
				var ort: Vector3 = [Vector3(0, 0, -2.6), Vector3(-2.2, 0, 1.4), Vector3(2.2, 0, 1.4)][i]
				wer[i].set_physics_process(false)
				wer[i].global_position = f.to_global(ort)
				Ereignisse.sprechblase.emit(wer[i], worte[i], 6.0)
			z.anzeige._bogen.zeige(f.to_global(Vector3(2, 0, -1)))
		"boss":
			k.pegel = 80.0
			k.leben = 50.0
			z.starte_boss("broesel", 2)
			await _warte(0.6)
			if Spiel.szene:
				Spiel.szene.ende()
			await _warte(0.4)
			f.sagt("Komm her, Opa! Ich mach dich platt!")
			Ereignisse.krawatte.emit("Hau ihm auf die Glatze!", 6.0)
		"wut":
			k.wut = 100.0
			z.starte_boss("ingo", 1)
			await _warte(0.5)
		"krawatte":
			z.wunschliste.aktiv = 2
			Ereignisse.krawatte.emit("Der da vorne hat ein Bier. Du hast keins. Findest du das gerecht?", 6.0)
			await _warte(0.8)
		"tuer":
			var p := Pruefung.new()
			p.vorlauf = 0.05
			f.in_pruefung = true
			z.add_child(p)
			await _warte(0.4)
			p.set_physics_process(false)
			p.waage.neigung = 15.0
			f.kippen_extra = 15.0
			p._blase.position.x = 182.0 - 15.0 / Werte.zahl("zonen", "pruefung.kippt") * 180.0
			p._hilfe.zeige(15.0)
		"rauswurf":
			var r := Rauswurf.new()
			var zwei := z.get_tree().get_nodes_in_group("figuren").filter(func(g: Kaempfer) -> bool: return g is Security)
			r.traeger.assign(zwei.slice(0, 2))
			r.ziel = z.klo_ziel()
			z.rauswurf = r
			z.add_child(r)
			await _warte(0.2)
			r.set_physics_process(false)
			r.balken = 50.0
		"tafel":
			k.pegel = 0.0
			Ereignisse.tafel.emit(Texte.text("tafel.4"))
		"titel":
			z.anzeige.zeige_zonentitel(1)
			await _warte(0.8)
		"mischung":
			Ereignisse.mittelfeld.emit("", Texte.text("mischung.stammtisch"), "", 6.0)
		"idee":
			Spiel.merke_gesehen("idee_raserei")
			Idee.neu("raserei").starte(z)
			await _warte(0.3)
		"trip":
			z.starte_boss("ingo", 2)
			z.beginne_trip()
			while Spiel.szene == null:
				await _warte(0.05)
			Spiel.szene.ende()
			await _warte(0.5)
			z.trip.wut = 97.0
			k.wut = 100.0
			z.trip.teil = Trip.Teil.WARTET
			z.trip.set_physics_process(false)
			z.ingo.set_physics_process(false)
			z.anzeige.blasen.leere()
			var teile := Texte.dialog(Texte.text("trip.1"))
			Ereignisse.blondie.emit(teile[0].text, 6.0)
			Ereignisse.krawatte_schreit.emit(teile[1].text, 6.0)
			z.anzeige.zeige_mitte("", "{taste:raserei}", "", 6.0)
		"party":
			z.springe_zu("party")
			await _warte(0.4)
			if Spiel.szene:
				Spiel.szene.ende()
			await _warte(0.8)
			for i in 7:
				z.party.karaoke.groele()
			await _warte(0.5)
		"tasten":
			z.anzeige.visible = false
			var alle := Tastenprobe.new()
			z.add_child(alle)
		"test":
			Werte.fehler.assign(["werte/kampf.cfg: leicht.schaden gibt es, aber \"acht\" ist keine Zahl", "werte/bosse.cfg: Zeile 12 verstehe ich nicht"])
			z.anzeige._fehler.text = "\n".join(Werte.fehler)
			var m := Messanzeige.new()
			m.im_spiel = true
			z.add_child(m)
	await _warte(0.3)
