extends RefCounted
## Der Ruf eilt voraus (L-HUMOR-08): zählen, auswählen, Plakate, Sätze, Geschenke und Rächer

const AUS_ZONE_1 := ["dixi", "tuersteher", "schlange", "thomas", "pinkeln", "feuer"]

var lauf: SceneTree


func _stand(taten: Dictionary) -> Spielstand:
	var s := Spielstand.new()
	s.merker["ruf"] = taten.duplicate(true)
	return s


## Stellt eine Zone hin, in der diese Gerüchte aus der Zone davor ankommen
func _zone(nummer: int, kennungen: Array, aus := 0) -> Zone:
	return await Zonenlauf.neu(lauf, nummer, func() -> void:
		var d := {}
		for k: String in kennungen:
			d[k] = Ruf.schwelle(k)
		Spiel.stand.merker["ruf"] = {str(aus if aus > 0 else nummer - 1): d})


func _frei(nummer: int, tuer: String, taten: Dictionary) -> Zone:
	return await Zonenlauf.neu(lauf, nummer, func() -> void:
		Spiel._setze_stand(Spielstand.aus_daten(Speicher.lies_json("res://tests/stand_ende.json")))
		Spiel.stand.merker.fest = "danach"
		Spiel.koerper.neustart()
		Spiel.stand.zone = nummer
		Spiel.stand.merker.tuer = tuer
		Spiel.stand.merker["ruf"] = taten.duplicate(true))


const ALLE := {"1": {"dixi": 1, "tuersteher": 1, "schlange": 1, "thomas": 1, "pinkeln": 3, "feuer": 1}, "2": {"bierpong": 1, "buffet": 1}, "3": {"thron": 1}}


func _stelle(z: Zone, ort: Vector3, blick := Vector3.INF) -> void:
	var f := Spiel.fistus
	f.global_position = ort
	f.velocity = Vector3.ZERO
	if blick != Vector3.INF:
		f.look_at(Vector3(blick.x, ort.y, blick.z))
	z.ruf._pause = 0.0


# --- Zählen und auswählen -------------------------------------------------------

func test_zaehlen() -> void:
	var z: Zone = await Zonenlauf.neu(lauf, 1)
	lauf.pruefe(z.ruf.aktiv.is_empty() and z.ruf.plakate.is_empty(), "Am Anfang eilt nichts voraus")
	var dixis := {}
	for d in lauf.get_nodes_in_group("zerstoerbar"):
		dixis[d.kennung] = d
	dixis["dixi_1"].zerstoere(true)
	lauf.pruefe(Ruf.zahl(Spiel.stand, "dixi", [1]) == 0, "Das leere Dixi gibt kein Gerücht")
	dixis["dixi_2"].zerstoere(true)
	lauf.pruefe(Ruf.zahl(Spiel.stand, "dixi", [1]) == 1, "Das besetzte Dixi zählt")
	for i in 2:
		Ereignisse.schandtat.emit(["pinkeln", "anpinkeln"][i], Vector3.ZERO, null)
	lauf.pruefe(Ruf.rang(Spiel.stand, "pinkeln", [1]) == 0.0, "Zweimal pinkeln fällt noch keinem auf")
	Ereignisse.schandtat.emit("hose", Vector3.ZERO, null)
	lauf.pruefe(Ruf.rang(Spiel.stand, "pinkeln", [1]) == 6.0, "Ab dem dritten Mal redet man darüber")
	z.schlange._beginne()
	lauf.pruefe(Ruf.zahl(Spiel.stand, "schlange", [1]) == 1, "Die aufgehetzte Schlange zählt")
	z.lage = z.Lage.PRUEFUNG
	z._pruefung_vorbei(true)
	lauf.pruefe(Ruf.zahl(Spiel.stand, "thomas", [1]) == 1, "Die bestandene Prüfung zählt")
	z._tuersteher_besiegt()
	lauf.pruefe(Ruf.zahl(Spiel.stand, "tuersteher", [1]) == 1, "Besiegte Türsteher zählen")
	Ereignisse.schandtat.emit("feuer", Vector3.ZERO, null)
	Ereignisse.schandtat.emit("thron", Vector3.ZERO, null)
	Ereignisse.schandtat.emit("buffet", Vector3.ZERO, null)
	lauf.pruefe(Ruf.erreicht(Spiel.stand) == (["dixi", "tuersteher", "schlange", "thomas", "pinkeln", "feuer"] as Array[String]), "Aus Zone 1 stammen genau sechs: %s" % [Ruf.erreicht(Spiel.stand)])
	await Zonenlauf.weg(z, lauf)
	z = await Zonenlauf.neu(lauf, 2)
	z._nach_bierpong()
	for d in lauf.get_nodes_in_group("zerstoerbar"):
		if d.kennung == "buffet":
			d.zerstoere(true)
	lauf.pruefe(Ruf.auswahl(Spiel.stand, 3) == (["bierpong", "buffet"] as Array[String]), "Bierpong und Buffet sprechen sich bis zum Backstage herum: %s" % [Ruf.auswahl(Spiel.stand, 3)])
	await Zonenlauf.weg(z, lauf)
	z = await Zonenlauf.neu(lauf, 3)
	for b in lauf.get_nodes_in_group("benutzbar"):
		if b is Benutzbar and b.wort == Texte.text("wort.thron"):
			b.benutzt.emit()
	await Arena.warte(lauf, 4.0)
	lauf.pruefe(Ruf.auswahl(Spiel.stand, 4) == (["thron"] as Array[String]), "Der Thron spricht sich bis zur Bühne herum: %s" % [Ruf.auswahl(Spiel.stand, 4)])
	await Zonenlauf.weg(z, lauf)


func test_auswahl() -> void:
	var s := _stand({"1": {"dixi": 1, "tuersteher": 1, "schlange": 1, "thomas": 1, "pinkeln": 3, "feuer": 1}})
	lauf.pruefe(Ruf.auswahl(s, 2) == (["dixi", "tuersteher", "schlange"] as Array[String]), "Von sechs gelten die drei mit dem höchsten Rang")
	lauf.pruefe(Ruf.auswahl(s, 2) == Ruf.auswahl(s, 2), "Zweimal dasselbe Ergebnis")
	lauf.pruefe(Ruf.auswahl(s, 3).is_empty() and Ruf.auswahl(s, 4).is_empty(), "Weiter als eine Zone trägt es nicht")
	# Gewicht 6 und dreimal darüber: 9, gleichauf mit den Türstehern, die in der Tabelle vorn stehen
	s = _stand({"1": {"tuersteher": 1, "schlange": 1, "thomas": 1, "pinkeln": 40}})
	lauf.pruefe(Ruf.auswahl(s, 2) == (["tuersteher", "pinkeln", "schlange"] as Array[String]), "Wer es oft genug tut, rückt vor: %s" % [Ruf.auswahl(s, 2)])
	s = _stand({"2": {"feuer": 1}, "3": {"feuer": 1, "thron": 1}})
	lauf.pruefe(Ruf.auswahl(s, 3) == (["feuer"] as Array[String]) and Ruf.auswahl(s, 4) == (["thron", "feuer"] as Array[String]), "Feuer wirkt jeweils in der nächsten Zone")
	var hemd := Ruf.auswahl(_stand({"1": {"thomas": 1, "pinkeln": 3}}), 2)
	var kampf := Ruf.auswahl(_stand({"1": {"tuersteher": 1, "pinkeln": 3}}), 2)
	lauf.pruefe(hemd != kampf and hemd[0] == "thomas" and kampf[0] == "tuersteher", "Zwei Wege in den Club ergeben zwei verschiedene Abende")
	s = _stand(ALLE)
	lauf.pruefe(Ruf.erreicht(s).size() == 9, "Alle neun sind erreichbar")
	lauf.pruefe(Ruf.auswahl(s, 4, true).size() == 7 and Ruf.auswahl(s, 3, true).size() == 3 and Ruf.auswahl(s, 1, true).is_empty(), "Im freien Spiel gelten alle, jedes an seinem Ort: %s" % [Ruf.auswahl(s, 3, true)])


func test_speichern() -> void:
	var alt := Spielstand.aus_daten(Speicher.lies_json("res://tests/stand_ende.json"))
	lauf.pruefe(alt != null and not alt.merker.has("ruf") and not alt.dauerhaft.has("ruf_erledigt"), "Ein alter Stand lädt ohne Zählung")
	for k: String in Ruf.erreicht(alt):
		lauf.pruefe(k in ["dixi", "tuersteher"], "Ohne Zählung verrät sich höchstens, was der Stand ohnehin weiß: %s" % k)
	var leer := Spielstand.new()
	leer.merker["tuersteher_besiegt"] = true
	leer.zerstoert.append("dixi_2")
	lauf.pruefe(Ruf.auswahl(leer, 2) == (["dixi", "tuersteher"] as Array[String]), "Türsteher und Dixi lassen sich nachträglich ablesen")
	var a: Arena = await Arena.neu(lauf, 1)
	Spiel.schreibt = true
	a.ruf.melde("thomas")
	Spiel.speichere()
	a.ruf.melde("schlange")
	Spiel.stand.dauerhaft["ruf_erledigt"] = ["dixi"]
	# Durch die Datei und zurück werden aus ganzen Zahlen Kommazahlen
	var daten: Dictionary = JSON.parse_string(JSON.stringify(Spiel._gespeichert))
	var neuer := Spielstand.aus_daten(daten)
	lauf.pruefe(Ruf.zahl(neuer, "thomas", [1]) == 1 and Ruf.zahl(neuer, "schlange", [1]) == 0, "Nach einer Niederlage zählt nur, was gespeichert war")
	lauf.pruefe(Ruf.erledigt("dixi") and not Ruf.erledigt("bierpong"), "Wer schon da war, steht dauerhaft fest")
	await Arena.weg(a, lauf)


# --- Plakate ----------------------------------------------------------------------

func test_plakat() -> void:
	var a: Arena = await Arena.neu(lauf, 1)
	DirAccess.make_dir_recursive_absolute(Fotograf.ordner())
	var bild := Image.create(960, 720, false, Image.FORMAT_RGB8)
	bild.fill(Color("#7a5a40"))
	bild.save_jpg(Fotograf.ordner() + "zz_ruf.jpg")
	var mit := Aushang.neu("PROBE", "foto", {"datei": "zz_ruf.jpg", "art": "schlange", "zone": 1})
	var ohne := Aushang.neu("PROBE", "foto")
	var weg := Aushang.neu("PROBE", "bleistift", {"datei": "zz_gibt_es_nicht.jpg", "art": "dixi", "zone": 1})
	for p: Aushang in [mit, ohne, weg]:
		a.add_child(p)
	lauf.pruefe(mit.zeigt_foto and not ohne.zeigt_foto and not weg.zeigt_foto, "Mit Foto, ohne Foto und mit gelöschter Datei")
	for p: Aushang in [mit, ohne, weg]:
		lauf.pruefe(p.find_children("*", "GeometryInstance3D", true, false).size() <= 4, "Ein Plakat kostet höchstens vier Zeichenaufrufe")
	# Der Fotograf war noch nicht fertig: Beim zweiten Versuch ist die Datei da
	bild.save_jpg(Fotograf.ordner() + "zz_gibt_es_nicht.jpg")
	await Arena.warte(lauf, 1.3)
	lauf.pruefe(weg.zeigt_foto, "Ein spätes Foto erscheint nach einer Sekunde")
	for d: String in ["zz_ruf.jpg", "zz_gibt_es_nicht.jpg"]:
		DirAccess.remove_absolute(Fotograf.ordner() + d)
	for k: String in Ruf.TATEN:
		var text := Texte.text("ruf.plakat." + k)
		lauf.pruefe(text.split(" ").size() <= 10, "%s: höchstens zehn Wörter" % k)
		var l := Aushang._schrift(text, Aushang.SCHRIFTFELD, Color.BLACK)
		lauf.pruefe(Bau.textmass(l).y <= Aushang.SCHRIFTFELD.y and l.pixel_size * l.font_size > 0.049, "%s: Die Schrift passt und ist groß genug (%.3f m)" % [k, l.pixel_size * l.font_size])
		l.free()
	await Arena.weg(a, lauf)


## Jedes Plakat liegt an der Wand an und steckt nicht hinter Möbeln
func _pruefe_waende(z: Zone, wo: String) -> void:
	var messung: Object = load("res://tests/test_schilder.gd").new()
	var netze: Array = messung._netze(z)
	var raum := z.get_world_3d().direct_space_state
	for k: String in z.ruf.plakate:
		var p: Aushang = z.ruf.plakate[k]
		lauf.pruefe(messung.abstand(p.schrift, netze) <= 0.03, "%s: Plakat %s liegt an" % [wo, k])
		var davor := p.global_position + p.global_basis.z * 1.2
		lauf.pruefe(raum.intersect_ray(PhysicsRayQueryParameters3D.create(davor, p.global_position + p.global_basis.z * 0.1, Kaempfer.EBENE_WELT)).is_empty(), "%s: Vor Plakat %s ist frei" % [wo, k])


# --- Folgen -------------------------------------------------------------------------

func _gast_mit(stimme: String, feste: Variant = null) -> bool:
	if is_instance_valid(feste):
		return Sprecher.fuer(feste) == stimme
	return lauf.get_nodes_in_group("figuren").any(func(k: Node) -> bool: return Sprecher.fuer(k) == stimme)


func test_club_folgen() -> void:
	# Erster Abend: Türsteher, Schlange, Thomas
	var z: Zone = await _zone(2, ["tuersteher", "schlange", "thomas"])
	lauf.pruefe(z.ruf.aktiv.size() == 3 and z.ruf.plakate.size() == 3, "Drei Gerüchte, drei Plakate")
	_pruefe_waende(z, "Club")
	var fans := lauf.get_nodes_in_group("figuren").filter(func(k: Node) -> bool: return k is Fan)
	lauf.pruefe(fans.size() == 3, "Drei Fans mit Getränk: %d" % fans.size())
	for s: String in ["mann_1", "frau_2", "mann_2"]:
		var g: Variant = z.ruf.folgen.feste.get("schlange." + s)
		lauf.pruefe(is_instance_valid(g) and Sprecher.fuer(g) == s and g.figur.skelett.has_node("BlauesAuge") and g.global_position.x < -9.0, "Theke: %s hat ein blaues Auge" % s)
	for g: Fan in fans:
		_stelle(z, g.global_position + (g.platz.blick - g.platz.ort).normalized().rotated(Vector3.UP, 0.9) * 1.4, g.global_position)
		g.treiben.brich_ab()
		for i in 600:
			z.ruf._pause = 0.0
			await lauf.physics_frame
			if g._gesagt:
				break
		lauf.pruefe(g._gesagt and z.ruf.schon(g.kennung_ruf + "." + g.stimme_ruf), "%s spricht Fistus an" % g.kennung_ruf)
		Spiel.hand = null
		var taten: Dictionary = Spiel.stand.statistik.duplicate()
		lauf.pruefe(g.hinweis(Spiel.fistus) == Texte.text("wort.nehmen"), "Sein Getränk darf er nehmen")
		g.benutze(Spiel.fistus)
		await Arena.warte(lauf, 1.5)
		lauf.pruefe(Spiel.hand != null and g.sache == null and z.ruf.schon("geschenk." + g.kennung_ruf), "%s: geschenkt und weg" % g.kennung_ruf)
		lauf.pruefe(not g.wuetend and Spiel.stand.statistik.get("diebstahl", 0) == taten.get("diebstahl", 0), "Ein Geschenk ist kein Diebstahl")
		Spiel.fistus.haende.leere()
	await Zonenlauf.weg(z, lauf)


func test_eimer() -> void:
	var z: Zone = await _zone(2, ["pinkeln"])
	_pruefe_waende(z, "Club")
	var e: Node3D = z.ruf.folgen.eimer
	lauf.pruefe(is_instance_valid(e) and not e.visible and not e.is_in_group("klo"), "Der Eimer steht erst unter der Theke")
	_stelle(z, RufFolgen.EIMER + Vector3(1.0, 0.02, 0.2), RufFolgen.EIMER)
	for i in 400:
		await lauf.physics_frame
		if e.is_in_group("klo"):
			break
	lauf.pruefe(e.visible and e.is_in_group("klo") and e.global_position.distance_to(RufFolgen.EIMER) < 0.05, "Ralle schiebt ihn vor")
	var gesagt := [""]
	var horch := func(wer: Node, text: String, _d: float) -> void:
		if wer is Ralle:
			gesagt[0] = text
	Ereignisse.sprechblase.connect(horch)
	_stelle(z, RufFolgen.EIMER + Vector3(0.8, 0.02, 0.0), RufFolgen.EIMER)
	Spiel.koerper.drang = 100.0
	Input.action_press("pinkeln")
	await Arena.warte(lauf, 3.0)
	Input.action_release("pinkeln")
	await Arena.warte(lauf, 1.0)
	lauf.pruefe(z.ruf.schon("geschenk.pinkeln") and gesagt[0] == "Geht doch.", "Benutzt er ihn, sagt Ralle „Geht doch.“: %s" % gesagt[0])
	var v := z.get_node_or_null("Geschenk_pinkeln") as Vorrat
	lauf.pruefe(v != null and v.stuecke().size() == 1 and v.stuecke()[0].sache.art == "schnaps", "Und es steht ein Schnaps da")
	Ereignisse.sprechblase.disconnect(horch)
	await Zonenlauf.weg(z, lauf)


func test_backstage_folgen() -> void:
	var z: Zone = await _zone(3, ["bierpong", "buffet", "feuer"])
	lauf.pruefe(z.ruf.plakate.size() == 3, "Drei Plakate")
	_pruefe_waende(z, "Backstage")
	var teller := z.get_node_or_null("Geschenk_buffet") as Vorrat
	var loescher := z.get_node_or_null("Geschenk_feuer") as Vorrat
	lauf.pruefe(teller != null and teller.stuecke().size() == 1 and not teller.klauen, "In der Küche steht ein Teller")
	lauf.pruefe(loescher != null and loescher.stuecke()[0].sache.art == "loescher" and Kaempfer.weit(loescher.global_position, z.ruf.plakate["feuer"].global_position) < 0.3, "Unter dem Rauchverbot hängt ein Löscher")
	_stelle(z, RufFolgen.TELLER + Vector3(-0.4, -0.9, 1.5), RufFolgen.TELLER)
	for i in 300:
		z.ruf._pause = 0.0
		await lauf.physics_frame
		if z.ruf.schon("buffet.roadie"):
			break
	lauf.pruefe(z.ruf.schon("buffet.roadie"), "Der Roadie in der Küche bedankt sich")
	teller.stuecke()[0].benutze(Spiel.fistus)
	await Arena.warte(lauf, 1.5)
	lauf.pruefe(z.ruf.schon("geschenk.buffet") and teller.stuecke().is_empty() and teller.plaetze[0].rest > 1e6, "Der Teller kommt nicht nach")
	await Zonenlauf.weg(z, lauf)


func test_buehne_folgen() -> void:
	var z: Zone = await _zone(4, ["thron", "feuer"])
	_pruefe_waende(z, "Bühne")
	lauf.pruefe(z.ruf.plakate.size() == 1 and z.find_children("Pappschild_*", "", false, false).size() == 2, "Ein Plakat und zwei Pappschilder in der Menge")
	var gesagt: Array[String] = []
	var horch := func(wer: Node, text: String, _d: float) -> void:
		if wer == z.ingo or wer == z.ruf.folgen._rufer:
			gesagt.append(text)
	Ereignisse.sprechblase.connect(horch)
	_stelle(z, Vector3(1.0, 1.02, -15.0), Vector3(1.0, 1, -11))
	await Arena.warte(lauf, 9.0)
	lauf.pruefe(Texte.text("ruf.thron.udo") in gesagt, "Udo hängt den Thron an seine Ansage: %s" % [gesagt])
	lauf.pruefe(Texte.text("ruf.thron.mann_1") in gesagt, "Aus der Menge fragt einer nach")
	var bier := z.get_node_or_null("Geschenk_thron") as Vorrat
	lauf.pruefe(bier != null and bier.stuecke().size() == 1, "Ein volles Bier steht am Bühnenrand")
	Ereignisse.sprechblase.disconnect(horch)
	await Zonenlauf.weg(z, lauf)


func test_durchsage() -> void:
	var z: Zone = await _zone(2, ["dixi", "tuersteher", "feuer"])
	var alle: Array[String] = []
	for i in 5:
		alle.append(z.ruf.naechste_durchsage())
	lauf.pruefe(alle == ([Texte.text("ruf.dixi.udo"), Texte.text("ruf.tuersteher.udo"), Texte.text("ruf.feuer.udo"), "", ""] as Array[String]), "Jedes Gerücht genau einmal, danach wieder Zufallssprüche: %s" % [alle])
	await Zonenlauf.weg(z, lauf)


## Jeder Satz hat eine Figur, die ihn wirklich sagen kann, und gehört genau einer Sprecherstimme.
func test_saetze() -> void:
	var zahl := 0
	for a: String in Texte._abschnitte:
		if not a.begins_with("ruf.") or a.get_slice_count(".") < 3 or a.begins_with("ruf.plakat.") or a.begins_with("ruf.name."):
			continue
		var wer: Array = Sprecher.SAETZE.keys().filter(func(s: String) -> bool: return a in Sprecher.SAETZE[s])
		lauf.pruefe(wer.size() == 1, "%s gehört genau einer Stimme: %s" % [a, wer])
		zahl += Texte.alle(a).size()
		var ende := a.get_slice(".", 2)
		if not ende in ["raecher", "kampf", "quitt"] and not wer.is_empty():
			lauf.pruefe(wer[0] == ende, "%s heißt wie seine Stimme" % a)
	lauf.pruefe(zahl == 33, "33 Aufnahmen, erlaubt sind 40: %d" % zahl)
	var a: Arena = await Arena.neu(lauf, 1)
	for s: String in RufFolgen.MODELLE:
		var g := RufFolgen._gast(s)
		a.add_child(g)
		lauf.pruefe(Sprecher.fuer(g) == s, "%s spricht mit %s" % [RufFolgen.MODELLE[s][1], s])
	for k: String in Ruf.RAECHER:
		var r := Raecher.neuer(k)
		a.add_child(r)
		lauf.pruefe("ruf.%s.raecher" % k in Sprecher.SAETZE[Sprecher.fuer(r)], "Der Rächer wegen %s hat seine Stimme" % k)
	await Arena.weg(a, lauf)


# --- Rächer ---------------------------------------------------------------------------

func _hol_raecher(z: Zone) -> Raecher:
	z.ruf._uhr = 30.0
	Spiel.kampf._buehne_frei = 999.0
	Spiel.kampf.ruhe = 999.0
	z.ruf.schicke_raecher()
	return z.ruf.raecher


## Fistus steht nur da: Er überlebt, und der Rächer ist irgendwann quitt.
func test_raecher_quitt() -> void:
	for n: int in [2, 3]:
		var z: Zone = await _zone(n, ["dixi" if n == 2 else "bierpong"])
		if n == 2:
			Spiel.stand.merker.pruegelei_gewonnen = true
			_stelle(z, Vector3(-8.0, 0.02, 2.5), Vector3(-8, 0, -5))
		else:
			z.schritt_nr = z.Schritt.TREPPE
			_stelle(z, Vector3(15.0, 0.02, 0.5), Vector3(20, 0, 0.5))
		await Arena.warte(lauf, 0.3)
		Spiel.koerper.leben = 60.0
		var r := _hol_raecher(z)
		lauf.pruefe(r != null and Spiel.kampf.buehne == r, "Zone %d: Er kommt und hat die Bühne für sich" % n)
		if r == null:
			await Zonenlauf.weg(z, lauf)
			continue
		lauf.pruefe(Ruf.erledigt(r.wegen) and not z.darf_lernen(), "Er kommt nur einmal, und gelernt wird solange nichts")
		var tiefste := 100.0
		for i in 60 * 75:
			await lauf.physics_frame
			tiefste = minf(tiefste, Spiel.koerper.leben)
			if r.lage == Raecher.Lage.QUITT:
				break
		lauf.pruefe(r.lage == Raecher.Lage.QUITT and r.leben > 0.0 and not r.wuetend, "Zone %d: Er ist quitt" % n)
		lauf.pruefe(tiefste > 0.0 and tiefste < 60.0, "Zone %d: Er trifft, aber nie zuletzt: %.1f Leben" % [n, tiefste])
		lauf.pruefe(Spiel.kampf.buehne == null and not Spiel.kampf.buehne_ruht() and Spiel.kampf.frei_fuer_grosses(), "Die Bühne ist frei, der nächste Einzelkampf wartet, Größeres nicht")
		lauf.pruefe(not z.ruf.schicke_raecher(), "Ein zweites Mal kommt er nicht")
		await Zonenlauf.weg(z, lauf)


func test_raecher_besiegt() -> void:
	var z: Zone = await _zone(2, ["dixi"])
	Spiel.stand.merker.pruegelei_gewonnen = true
	_stelle(z, Vector3(-8.0, 0.02, 2.5), Vector3(-8, 0, -5))
	await Arena.warte(lauf, 0.3)
	var r := _hol_raecher(z)
	lauf.pruefe(r != null and is_equal_approx(r.leben, 70.0), "Er hat 70 Leben")
	if r:
		var aerger: float = z.aerger.stand
		var t := Treffer.neu(Spiel.fistus, "gerade", 500.0)
		t.richtung = Vector3.BACK
		r.nimm_treffer(t)
		await Arena.warte(lauf, 0.3)
		lauf.pruefe(r.liegt and Spiel.kampf.buehne == null, "Besiegt liegt er, die Bühne ist frei")
		lauf.pruefe(is_equal_approx(z.aerger.stand, aerger), "Die Wachen geht das nichts an")
		await Arena.warte(lauf, Werte.zahl("kampf", "ko.liegezeit_bis") + 3.0)
		lauf.pruefe(not is_instance_valid(r) or not r.liegt and r.tut == Gast.Tut.GEHT, "Danach zieht er ab")
	await Zonenlauf.weg(z, lauf)


const STOERUNGEN := {2: ["pruegelei", "boss", "szene", "wache", "zwischenkampf", "pruefung", "nichts"], 3: ["boss", "szene", "pruefung", "nichts"]}


## Zufällige Orte, zufällige Störungen zu zufälligen Zeiten: Ein Rächer steht nie neben etwas anderem und tötet nie.
## STARTS=100 und AB=25 prüfen die lange Reihe in Stücken.
func test_raecher_zufall() -> void:
	var starts := int(OS.get_environment("STARTS")) if not OS.get_environment("STARTS").is_empty() else 5
	var ab := int(OS.get_environment("AB"))
	var wuerfel := RandomNumberGenerator.new()
	var da := 0
	var gestoert := 0
	var schlecht: Array[String] = []
	var tiefste := 100.0
	for lauf_nr in range(ab, starts):
		for n: int in STOERUNGEN:
			wuerfel.seed = 1000 * n + lauf_nr
			var z: Zone = await _zone(n, ["dixi"] if n == 2 else ["bierpong"])
			Spiel.zufall.seed = lauf_nr
			var karte := z.get_world_3d().navigation_map
			if n == 3:
				z.schritt_nr = z.Schritt.TREPPE
			else:
				Spiel.stand.merker.pruegelei_gewonnen = wuerfel.randf() < 0.5
			var feld := Rect2(-9, -9, 20, 17) if n == 2 else Rect2(1, -10, 27, 11)
			for i in 30:
				var o := Vector3(wuerfel.randf_range(feld.position.x, feld.end.x), 0, wuerfel.randf_range(feld.position.y, feld.end.y))
				var auf := NavigationServer3D.map_get_closest_point(karte, o)
				if auf.distance_to(o) < 0.5:
					_stelle(z, auf + Vector3.UP * 0.03)
					break
			Spiel.fistus.rotation.y = wuerfel.randf() * TAU
			Spiel.koerper.leben = wuerfel.randf_range(50.0, 100.0)
			z.ruf._uhr = 24.0
			Ruf.raecher_an = true
			var was: String = STOERUNGEN[n][wuerfel.randi() % STOERUNGEN[n].size()]
			var wann := wuerfel.randf_range(0.5, 18.0)
			var kam := false
			for i in 60 * 24:
				await lauf.physics_frame
				var zeit := i / 60.0
				if zeit >= wann and zeit - 1.0 / 60.0 < wann:
					gestoert += int(is_instance_valid(z.ruf.raecher) and z.ruf.raecher.stoert())
					_stoere(z, was)
					# Boss und Szene melden sich selbst, das übrige sieht der Ruf im nächsten Bild
					if not was in ["boss", "szene"]:
						continue
				var r: Variant = z.ruf.raecher
				tiefste = minf(tiefste, Spiel.koerper.leben) if not was in ["pruegelei", "wache", "zwischenkampf"] or zeit < wann else tiefste
				if is_instance_valid(r) and r.stoert():
					kam = true
					var grund := _ueberschneidet(z, r)
					if not grund.is_empty():
						schlecht.append("Start %d, Zone %d, %s: %s" % [lauf_nr, n, was, grund])
						break
				if zeit > wann + 3.0 and not (is_instance_valid(r) and r.stoert()):
					break
			da += int(kam)
			Ruf.raecher_an = false
			Zwischenkampf.an = false
			Spiel.fistus.in_pruefung = false
			if Spiel.szene:
				Spiel.szene.ende()
			await Zonenlauf.weg(z, lauf)
	var alle := (starts - ab) * STOERUNGEN.size()
	print("  Rächer: %d Starts, %d mal kam einer, %d mal mitten hinein gestört, tiefster Stand %.1f Leben, %d Überschneidungen" % [alle, da, gestoert, tiefste, schlecht.size()])
	lauf.pruefe(schlecht.is_empty(), "Keine Überschneidung: %s" % [schlecht.slice(0, 3)])
	lauf.pruefe(tiefste > 0.0, "Kein Tod durch einen Rächer: %.1f" % tiefste)
	lauf.pruefe(da > 0, "Es kam überhaupt einer: %d von %d" % [da, alle])


func _stoere(z: Zone, was: String) -> void:
	match was:
		"pruegelei":
			if not Spiel.stand.merker.pruegelei_gewonnen and not z.pruegelei.laeuft:
				z.beginne_pruegelei()
		"boss":
			if z.nummer == 2:
				z.starte_boss("broesel", 1)
			else:
				Ereignisse.boss_beginnt.emit(z.holger)
		"szene": Spiel.szene_beginnt(Zwischenszene.new())
		"wache": z.aerger.mindestens(Werte.zahl("figuren", "aerger.hoechstens"))
		"zwischenkampf": Zwischenkampf.an = true
		"pruefung": Spiel.fistus.in_pruefung = true


func _ueberschneidet(z: Zone, r: Raecher) -> String:
	if not z.gegner_name().is_empty():
		return "Gegner " + z.gegner_name()
	if Spiel.szene:
		return "Szene"
	if z.rauswurf or Spiel.fistus.in_pruefung:
		return "Rauswurf oder Prüfung"
	if z.zwischen and z.zwischen.laeuft():
		return "Zwischenkampf"
	if Spiel.kampf.buehne != r:
		return "Die Bühne gehört ihm nicht"
	if z.ruf._wache_unterwegs():
		return "Wache"
	if lauf.get_nodes_in_group("figuren").filter(func(k: Node) -> bool: return k is Raecher and k.stoert()).size() > 1:
		return "Zwei Rächer"
	return ""


# --- Freies Spiel ------------------------------------------------------------------------

func test_freies_spiel() -> void:
	for e: Array in [[1, "club", 0], [2, "", 0], [3, "club", 3], [4, "vorplatz", 7]]:
		if not FreiesSpiel.ANKUNFT.has(e[0]):
			continue
		var tuer: String = e[1] if FreiesSpiel.ANKUNFT[e[0]].has(e[1]) else FreiesSpiel.VORGABE[e[0]]
		var z: Zone = await _frei(e[0], tuer, ALLE)
		await Arena.warte(lauf, 0.5)
		lauf.pruefe(z.ruf.aktiv.size() == e[2] and z.ruf.plakate.size() == e[2], "Zone %d frei: %d Gerüchte, %d Plakate" % [e[0], z.ruf.aktiv.size(), z.ruf.plakate.size()])
		_pruefe_waende(z, "Zone %d frei" % e[0])
		if e[0] == 4:
			var saetze: Array[String] = []
			for i in 12:
				var s := z.ruf.naechste_durchsage()
				if not s.is_empty():
					saetze.append(s)
			lauf.pruefe(saetze.size() == 8 and Texte.alle("ruf.thron.udo")[1] in saetze and Texte.text("ruf.buffet.udo") in saetze, "Udo redet über alles, was er weiß: %d" % saetze.size())
			_stelle(z, Vector3(-7.0, 0.02, 5.6), Vector3(-7.5, 0, 3.7))
			for i in 300:
				await lauf.physics_frame
				if z.ruf.schon("frei.kai"):
					break
			lauf.pruefe(z.ruf.schon("frei.kai"), "Kai und Jannik erinnern sich")
			_stelle(z, Vector3(-8.5, 0.02, 9.5), Vector3(-8, 0, 2))
			await Arena.warte(lauf, 0.3)
			var r := _hol_raecher(z)
			lauf.pruefe(r != null and lauf.get_nodes_in_group("figuren").filter(func(k: Node) -> bool: return k is Raecher).size() == 1, "Ein einziger Rächer")
			if r:
				r.werde_quitt()
				lauf.pruefe(r.tut == Gast.Tut.ALLTAG and not r.platz.is_empty(), "Danach feiert er mit")
		await Zonenlauf.weg(z, lauf)
	# Feuer im Club spricht sich bis auf den Vorplatz herum
	var z: Zone = await _frei(1, FreiesSpiel.VORGABE[1], {"4": {"feuer": 1}})
	lauf.pruefe(z.ruf.aktiv == (["feuer"] as Array[String]) and z.ruf.plakate.size() == 1, "Auch rückwärts: Rauchverbot vor dem Club")
	_pruefe_waende(z, "Zone 1 frei")
	await Zonenlauf.weg(z, lauf)
