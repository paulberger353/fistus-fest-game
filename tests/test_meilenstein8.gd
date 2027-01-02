extends RefCounted
## Abnahmen aus Kapitel 24 mit Meilenstein 8, die in keiner anderen Datei stehen

var lauf: SceneTree


func _treffer(schaden: float) -> Treffer:
	return Treffer.neu(Spiel.fistus, "faust", schaden)


func _albrecht(phase: int, vor := Callable()) -> Zone:
	var z := await Zonenlauf.neu(lauf, 2, vor)
	z.starte_boss("broesel", phase)
	await Arena.warte(lauf, 1.2)
	var b: Broesel = z.broesel
	b.pause = 99.0
	for n: String in ["_griff_in", "_ramme_in", "_wild_in", "_glatze_in"]:
		b.set(n, 99.0)
	Spiel.fistus.schutz_zeit = 999.0
	return z


## L-BOSS-03: Nur wer austrinkt, wird schnell. Geklaut, umgekippt oder abgebrochen bleibt er langsam.
func test_shake() -> void:
	for wie: String in ["getrunken", "geklaut", "umgekippt", "abgebrochen"]:
		var z := await _albrecht(1)
		var b: Broesel = z.broesel
		var langsam := b.kampftempo()
		Spiel.fistus.global_position = Vector3(3, 0.02, 8)
		match wie:
			"geklaut":
				z._shake_weg()
			"umgekippt":
				z.hocker.zerstoert.emit()
		b.nimm_treffer(_treffer(9999.0))
		lauf.pruefe(b.phase == 2, "%s: Phase 2" % wie)
		if wie == "abgebrochen":
			for i in 900:
				if b._trinkt > 0.0:
					break
				await lauf.physics_frame
			lauf.pruefe(b._trinkt > 0.0 and b.ist_offen(), "Beim Trinken ist er offen")
			b.wechsel_zeit = 0.0
			var leben := b.leben
			lauf.pruefe(b.nimm_treffer(_treffer(20.0)) and b.leben < leben and b._trinkt > 0.0, "Treffer unterbrechen ihn nicht")
			b.nimm_treffer(_treffer(9999.0))
			lauf.pruefe(b.phase == 3, "Fällt vorher auf 400")
		for i in 900:
			if b.schnell:
				break
			await lauf.physics_frame
		lauf.pruefe(b.schnell == (wie == "getrunken"), "%s: schnell ist %s" % [wie, b.schnell])
		lauf.pruefe(absf(b.kampftempo() / langsam - (1.5 if b.schnell else 1.0)) < 0.01, "%s: Tempo mal %.2f" % [wie, b.kampftempo() / langsam])
		lauf.pruefe(not z.shake.visible and not z.shake.aktiv and Spiel.stand.merker.shake_weg, "%s: Der Shake ist weg" % wie)
		await Zonenlauf.weg(z, lauf)


## L-BOSS-10: 1,8-mal so zäh wie das Duo und immer verwundbar, egal was er gerade macht, außer 1 s beim Phasenwechsel.
func test_immer_verwundbar() -> void:
	lauf.pruefe(Werte.zahl("bosse", "broesel.leben") == 1.8 * Werte.zahl("bosse", "huckepack.leben"), "1,8-mal so viel Leben wie das Duo")
	var z := await _albrecht(1)
	var b: Broesel = z.broesel
	Spiel.fistus.global_position = Vector3(8, 0.02, -2)
	for name_: String in ["", "broesel_faust", "broesel_griff", "broesel_ramme", "broesel_glatze", "broesel_wild"]:
		b._abbrechen()
		if not name_.is_empty():
			b.beginne(name_)
		await lauf.physics_frame
		var leben := b.leben
		lauf.pruefe(b.nimm_treffer(_treffer(10.0)) and b.leben < leben, "Verwundbar bei „%s“" % name_)
	b._abbrechen()
	b.nimm_treffer(_treffer(9999.0))
	await Arena.warte(lauf, 0.9)
	lauf.pruefe(not b.nimm_treffer(_treffer(10.0)), "Kurz nach dem Wechsel nicht")
	await Arena.warte(lauf, 0.2)
	lauf.pruefe(b.nimm_treffer(_treffer(10.0)), "Nach 1 s wieder")
	await Zonenlauf.weg(z, lauf)


## L-DRAUSSEN-06: 600 Leben, der Trick klappt nur unter 2,5 m, danach ist das Duo 4 s offen.
func test_duo_werte() -> void:
	for weit: float in [3.4, 2.1]:
		var z := await Zonenlauf.neu(lauf, 2)
		z.beginne_pruegelei()
		await Zonenlauf.einmarsch_vorbei(lauf)
		var h: Huckepack = z.pruegelei.huckepack
		lauf.pruefe(h.leben_max == 600.0, "%.0f Leben" % h.leben_max)
		h._becher_in = 99.0
		h.pause = 99.0
		h.global_position = Vector3(8, 0, 10.6)
		Spiel.fistus.global_position = Vector3(12.6, 0.02, 10.6)
		h.beginne_sturm("huckepack_sturm")
		while h.abstand(Spiel.fistus) > weit:
			await lauf.physics_frame
		await Arena.tippe(lauf, "ausweichen")
		lauf.pruefe((h.blind_lauf > 0.0) == (weit < 2.5), "Ausweichen bei %.1f m: blind ist %s" % [weit, h.blind_lauf > 0.0])
		if weit < 2.5:
			while not h.ist_offen():
				await lauf.physics_frame
			await Arena.warte(lauf, 3.7)
			lauf.pruefe(h.ist_offen(), "Nach 3,7 s noch offen")
			await Arena.warte(lauf, 0.5)
			lauf.pruefe(not h.ist_offen(), "Nach 4,2 s nicht mehr")
		await Zonenlauf.weg(z, lauf)


## L-CLUB-12: Das Duo bringt einmal Boss-Punkte, danach startet die Prügelei nicht noch einmal.
func test_einmal_punkte() -> void:
	var z := await Zonenlauf.neu(lauf, 2, func() -> void: Spiel.stand.dauerhaft.messer = true)
	var taten: Array[String] = []
	var merke := func(art: String, _ort: Vector3, _wer: Variant) -> void: taten.append(art)
	Ereignisse.schandtat.connect(merke)
	z.beginne_pruegelei()
	await Zonenlauf.einmarsch_vorbei(lauf)
	var h: Huckepack = z.pruegelei.huckepack
	h.nimm_treffer(_treffer(320.0))
	await Arena.warte(lauf, 0.2)
	lauf.pruefe(Spiel.szene == null, "Wer das Messer hat, sieht die Szene nicht noch einmal")
	h.nimm_treffer(_treffer(9999.0))
	await Arena.warte(lauf, 0.5)
	lauf.pruefe(taten.count("boss") == 1, "%d-mal Boss-Punkte" % taten.count("boss"))
	Spiel.koerper.erhoehe_wahnsinn(100.0)
	Spiel.stand.dauerhaft.club_arten = ["klauen", "reissen", "beleidigen", "ko", "pinkeln"]
	Spiel.fistus.global_position = z.TANZMITTE
	await Arena.warte(lauf, 0.5)
	lauf.pruefe(not z.pruegelei.laeuft, "Gewonnen ist gewonnen")
	Ereignisse.schandtat.disconnect(merke)
	await Zonenlauf.weg(z, lauf)


## L-MESSER-01 und 05: Vor der Szene tut die Taste nichts, danach sticht sie sofort, auch nach Niederlage und Laden.
func test_messer_taste() -> void:
	var z := await Zonenlauf.neu(lauf, 2)
	var f := Spiel.fistus
	f.global_position = Vector3(8, 0.02, 5)
	await Arena.tippe(lauf, "zustechen")
	await Arena.warte(lauf, 0.2)
	lauf.pruefe(f.angriffe.messer_zeit <= 0.0 and f.handlung.is_empty(), "Ohne Blondie passiert nichts")
	z.beginne_pruegelei()
	await Zonenlauf.einmarsch_vorbei(lauf)
	z.pruegelei.huckepack.nimm_treffer(_treffer(320.0))
	await Arena.warte(lauf, 0.1)
	lauf.pruefe(Spiel.szene is Messerszene, "Die Szene kommt mitten im Kampf")
	Spiel.szene.ende()
	await Arena.warte(lauf, 0.1)
	lauf.pruefe(z.pruegelei.laeuft and z.pruegelei.huckepack.kampf_laeuft, "Der Kampf läuft weiter")
	await Arena.tippe(lauf, "zustechen")
	await Arena.warte(lauf, 0.1)
	lauf.pruefe(f.angriffe.messer_zeit > 0.0, "Die Taste sticht sofort")
	# Nach einer Niederlage lädt das Spiel den Stand vom Anfang der Prügelei, das Messer bleibt trotzdem
	Spiel._sichere_dauerhaft()
	var gelesen := Spielstand.aus_daten(Spiel._gespeichert)
	lauf.pruefe(gelesen.dauerhaft.messer and gelesen.dauerhaft.pruegelei_ausgeloest and not gelesen.merker.pruegelei_gewonnen, "Im Stand steht das Messer, die Prügelei ist noch offen")
	await Zonenlauf.weg(z, lauf)


## L-MESSER-03 und 06: Refrain und Schnitt fallen zusammen, und die Fehlgriffe kommen in fester Reihenfolge, je Taste einer.
func test_griffe_und_schnitt() -> void:
	var z := await Zonenlauf.neu(lauf, 2)
	var s := Messerszene.new()
	s.starte(z)
	while s.zeit < 1.6:
		await lauf.process_frame
	var reihe := []
	var musik_ab := -1.0
	while s._refrain < 0.0 or musik_ab < 0.0:
		if s.griffe < 5 and Engine.get_process_frames() % 20 == 0:
			Arena.tippe(lauf, "benutzen")
		for i in s._teile.size():
			if s._teile[i].is_visible_in_tree() and not i in reihe:
				reihe.append(i)
		if Ton.musikstueck == "refrain" and musik_ab < 0.0:
			musik_ab = s.zeit
		await lauf.process_frame
	lauf.pruefe(reihe == [0, 1, 2, 3], "Pfandbon, Taschentuch, Kondom, Frikadelle: %s" % [reihe])
	while not s._messer.is_visible_in_tree():
		await lauf.process_frame
	lauf.pruefe(absf(s.zeit - musik_ab) <= 0.05, "Refrain bei %.2f s, Messer bei %.2f s" % [musik_ab, s.zeit])
	s.ende()
	await Zonenlauf.weg(z, lauf)


## L-MESSER-06: Je Tastendruck ein Griff, ohne Taste kommt er nach 2,5 s von selbst, und alles dauert 23 bis 32 s.
func test_griffe_im_takt() -> void:
	var z := await Zonenlauf.neu(lauf, 2)
	var s := Messerszene.new()
	s.starte(z)
	var ab: Array[float] = []
	while s.griffe < 3:
		var vorher := s.griffe
		await lauf.process_frame
		if s.griffe > vorher:
			ab.append(s.zeit)
	lauf.pruefe(absf(ab[2] - ab[1] - 2.5) < 0.1, "Ohne Taste liegen %.2f s zwischen zwei Griffen" % (ab[2] - ab[1]))
	for n in 2:
		var seit := s.zeit
		while s.zeit < seit + 1.4:
			await lauf.process_frame
		var vorher := s.griffe
		Arena.tippe(lauf, "benutzen")
		for i in 15:
			await lauf.process_frame
		lauf.pruefe(s.griffe == vorher + 1, "Ein Druck ist genau ein Griff: %d, dann %d" % [vorher, s.griffe])
	var dauer := 0.0
	while is_instance_valid(s) and not s.beendet:
		dauer = s.zeit
		await lauf.process_frame
	lauf.pruefe(dauer >= 23.0 and dauer <= 32.0, "Die Szene dauert %.1f s" % dauer)
	await Zonenlauf.weg(z, lauf)


## Meilenstein 8, L-ZONE-07 im Club: Zwei Securitys stecken ihn kopfüber ins Klo und spülen, die Beine zappeln, danach die Ausrede.
func test_niederlage_im_club() -> void:
	var z := await Zonenlauf.neu(lauf, 2)
	var n := Niederlage.new()
	n.starte(lauf.root)
	await lauf.process_frame
	var k: Klotaufe = n.find_children("*", "Klotaufe", true, false)[0]
	var netze := k.leute.map(func(f: Figur) -> Mesh: return (f.find_children("*", "MeshInstance3D", true, false)[0] as MeshInstance3D).mesh)
	lauf.pruefe(netze.size() == 2 and netze[0] != netze[1], "Zwei verschiedene Securitys")
	var sk := k.fistus.skelett
	var tief := 9.0
	var hoch := 0.0
	var fuss := []
	var satz_ab := -1.0
	var dauer := 0.0
	while is_instance_valid(n) and not n.beendet:
		dauer = n.zeit
		var kopf: Vector3 = (k.fistus.global_transform * sk.transform * sk.get_bone_global_pose(sk.find_bone("Head"))).origin
		var knie: Vector3 = (k.fistus.global_transform * sk.transform * sk.get_bone_global_pose(sk.find_bone("LeftFoot"))).origin
		lauf.pruefe(kopf.y < 0.85 and knie.y > kopf.y + 0.5, "Kopfüber bei %.1f s: Kopf %.2f, Fuß %.2f" % [n.zeit, kopf.y, knie.y])
		if n.zeit > 0.5 and n.zeit < 1.3:
			tief = minf(tief, kopf.y)
		elif n.zeit > 1.5 and n.zeit < 1.8:
			hoch = maxf(hoch, kopf.y)
		fuss.append(knie)
		if satz_ab < 0.0:
			for l: Label in n.find_children("*", "Label", true, false):
				if l.text in Texte.alle("niederlage"):
					satz_ab = n.zeit
		await lauf.process_frame
	await lauf.process_frame
	lauf.pruefe(not lauf.root.disable_3d, "Danach ist die Zone wieder zu sehen")
	lauf.pruefe(tief < 0.6, "Der Kopf steckt in der Schüssel: %.2f" % tief)
	lauf.pruefe(hoch > tief + 0.15, "Hoch und wieder hinein: %.2f und %.2f" % [hoch, tief])
	var weg := 0.0
	for i in range(1, fuss.size()):
		weg += (fuss[i] - fuss[i - 1]).length()
	lauf.pruefe(weg > 6.0, "Die Beine zappeln: %.1f m" % weg)
	lauf.pruefe(satz_ab >= 2.5 and satz_ab < 2.8, "Die Ausrede kommt bei %.1f s" % satz_ab)
	lauf.pruefe(absf(dauer - 5.0) <= 0.5, "Dauert %.1f s" % dauer)
	await Zonenlauf.weg(z, lauf)


## Kein Haar, kein Ohr und keine Stirn ragt durch die Schüssel, zu keinem Zeitpunkt und von keiner Seite. Der Kopf steckt bis zum Kinn darin.
func test_kopf_in_der_schuessel() -> void:
	var b := Filmbild.neu("klo")
	lauf.root.add_child(b)
	await lauf.process_frame
	var k: Klotaufe = b.find_children("*", "Klotaufe", true, false)[0]
	var sk := k.fistus.skelett
	var kopf := sk.find_bone("Head")
	var schlimm := 0
	var hoch := 0.0
	var proben := 0
	b.set_process(false)
	k.set_process(false)
	for i in 100:
		var zeit := i * 0.05
		k.setze(zeit)
		b._bewege(0.05)
		await lauf.process_frame
		for netz: MeshInstance3D in k.fistus.find_children("*", "MeshInstance3D", true, false):
			if not netz.is_visible_in_tree():
				continue
			for p: Vector3 in _kopfpunkte(netz, sk, kopf):
				var o := p - Klotaufe.SCHUESSEL
				proben += 1
				hoch = maxf(hoch, o.y)
				if o.y < 0.1 or o.y < Klotaufe.RAND and Vector2(o.x, o.z).length() > Klotaufe.weite(o.y):
					schlimm += 1
	lauf.pruefe(proben > 10000, "Genug Punkte geprüft: %d" % proben)
	lauf.pruefe(schlimm == 0, "%d von %d Kopfpunkten stecken in der Wand" % [schlimm, proben])
	lauf.pruefe(hoch < Klotaufe.RAND + 0.03, "Bis zum Kinn darin: höchster Kopfpunkt %.2f, Rand %.2f" % [hoch, Klotaufe.RAND])
	b.queue_free()
	await lauf.process_frame


## Alles, was am Kopfknochen hängt, in Weltlage
func _kopfpunkte(netz: MeshInstance3D, sk: Skeleton3D, kopf: int) -> PackedVector3Array:
	var aus := PackedVector3Array()
	var am_kopf := netz.get_parent() is BoneAttachment3D and (netz.get_parent() as BoneAttachment3D).bone_idx == kopf
	if netz.skin == null and not am_kopf:
		return aus
	var bind := -1
	if netz.skin:
		for i in netz.skin.get_bind_count():
			if netz.skin.get_bind_bone(i) == kopf or netz.skin.get_bind_name(i) == "Head":
				bind = i
	for f in netz.mesh.get_surface_count():
		var daten := netz.mesh.surface_get_arrays(f)
		var punkte: PackedVector3Array = daten[Mesh.ARRAY_VERTEX]
		if am_kopf:
			for p in punkte:
				aus.append(netz.global_transform * p)
			continue
		var knochen: PackedInt32Array = daten[Mesh.ARRAY_BONES]
		var gewicht: PackedFloat32Array = daten[Mesh.ARRAY_WEIGHTS]
		var je := knochen.size() / punkte.size()
		var lage := sk.global_transform * sk.get_bone_global_pose(kopf) * netz.skin.get_bind_pose(bind)
		for i in punkte.size():
			for j in je:
				if knochen[i * je + j] == bind and gewicht[i * je + j] > 0.9:
					aus.append(lage * punkte[i])
	return aus


## Kapitel 16: 4 s Einmarsch. Erst Fistus von außen, dann rennen sie durch den Eingang, dann zurück in seine Augen.
func test_kai_sitzt_fest() -> void:
	var z := await Zonenlauf.neu(lauf, 2)
	z.beginne_pruegelei()
	while not (Spiel.szene is Einmarsch and Spiel.szene.zeit > 1.4):
		await lauf.process_frame
	var h: Huckepack = z.pruegelei.huckepack
	var weit := _sitzt(h)
	var verdeckt := 0
	var geredet := false
	while Spiel.szene:
		weit = maxf(weit, _sitzt(h))
		for b: Dictionary in z.anzeige.blasen._fremde:
			if b.wer == h and b.rest > 0.0 and Spiel.szene.zeit < 2.95:
				geredet = true
				var kamera := lauf.root.get_camera_3d()
				verdeckt += 1 if b.feld.get_rect().has_point(kamera.unproject_position(_knochen(h._reiter, "Head") + Vector3.UP * 0.1)) else 0
		await lauf.process_frame
	lauf.pruefe(geredet and verdeckt == 0, "Janniks Blase steht in %d Bildern vor Kais Gesicht" % verdeckt)
	lauf.pruefe(weit < 0.2, "Beim Hereinrennen: %.2f m vom Nacken" % weit)
	Spiel.fistus.schutz_zeit = 999.0
	Spiel.fistus.global_position = h.global_position + Vector3(0, 0, -1.6)
	weit = 0.0
	var tief := 9.0
	for i in 420:
		await lauf.physics_frame
		await lauf.process_frame
		weit = maxf(weit, _sitzt(h))
		tief = minf(tief, _knochen(h._reiter, "Hips").y)
	lauf.pruefe(weit < 0.3, "Im Kampf: %.2f m vom Nacken" % weit)
	lauf.pruefe(tief < 1.5, "Er geht mit herunter, Hüfte bis %.2f m" % tief)
	await Zonenlauf.weg(z, lauf)


## Zu weit weg zählt voll, steckt er im Kopf, auch. Abstand zwischen Kais Hüfte und Janniks Nacken
func _sitzt(h: Huckepack) -> float:
	var weg := h.global_basis.inverse() * (_knochen(h._reiter, "Hips") - _knochen(h.figur, "Neck"))
	return 9.0 if weg.z < 0.02 and _knochen(h.figur, "Neck").y > 1.55 else weg.length()


func _knochen(f: Figur, name_: String) -> Vector3:
	return (f.skelett.global_transform * f.skelett.get_bone_global_pose(f.skelett.find_bone(name_))).origin


func test_einmarsch() -> void:
	for fall: String in ["duo", "security", "übersprungen"]:
		var z := await Zonenlauf.neu(lauf, 2, func() -> void: Spiel.stand.merker["tuersteher_besiegt"] = fall == "security")
		var f := Spiel.fistus
		f.global_position = z.TANZMITTE + Vector3.UP * 0.02
		Ereignisse.krawatte.emit("Der braucht seine Hose gerade nicht.", 9.0)
		f.sagt("Prost.", 9.0)
		z.beginne_pruegelei()
		await lauf.process_frame
		lauf.pruefe(Spiel.szene is Einmarsch and lauf.paused, "%s: Die Szene läuft" % fall)
		var s: Einmarsch = Spiel.szene
		var kamera := s._kamera
		var weg := 0.0
		var ab := Vector3.INF
		var dauer := 0.0
		var allein := true
		var rein: Array[String] = []
		var freie_sicht := true
		var unter_balken := false
		var alle_frei := true
		while is_instance_valid(s) and not s.beendet:
			dauer = s.zeit
			rein.append_array(Filmprobe.stoert(z, [z.pruegelei.huckepack, z.pruegelei.huckepack.strich] if z.pruegelei.huckepack else z.pruegelei._gegner))
			for b: Dictionary in z.anzeige.blasen._fremde:
				if dauer > 1.1 and b.rest > 0.0 and is_instance_valid(b.feld):
					var hoch_: float = z.anzeige.blasen.size.y
					var feld: Rect2 = b.feld.get_rect()
					unter_balken = unter_balken or feld.position.y < hoch_ * 0.12 or feld.end.y > hoch_ * 0.88
			if dauer > 2.6 and dauer < 2.95:
				# Am Ende steht jeder frei im Bild, keiner hinter der Säule oder unter dem Rand
				for k: Kaempfer in s._kommen:
					for hoch_ist: float in [1.0, 1.6]:
						var ort := k.global_position + Vector3.UP * hoch_ist
						var strahl := PhysicsRayQueryParameters3D.create(kamera.global_position, ort, Kaempfer.EBENE_WELT)
						var im_bild_ := lauf.root.get_visible_rect().grow(-40.0).has_point(kamera.unproject_position(ort))
						alle_frei = alle_frei and im_bild_ and z.get_world_3d().direct_space_state.intersect_ray(strahl).is_empty()
			if dauer < 2.9:
				var ziel := f.global_position if dauer < 0.95 else kamera.global_position
				for k: Node in lauf.get_nodes_in_group("figuren"):
					if k is Kaempfer and k != f and k.visible and not k in s._kommen and Menge.im_weg(k.global_position, kamera.global_position, ziel):
						freie_sicht = false
				freie_sicht = freie_sicht and z.menge.sicht.size() == 2
			if fall == "übersprungen" and dauer > 0.4:
				s.ende()
				break
			if dauer < 0.9:
				var hin := f.global_position + Vector3.UP * 1.25
				allein = allein and s._kommen.is_empty() and kamera.current and rad_to_deg((-kamera.global_basis.z).angle_to(hin - kamera.global_position)) < 5.0 and Ton.musikstueck == ""
			elif not s._kommen.is_empty():
				if ab == Vector3.INF:
					ab = s._kommen[0].global_position
				weg = maxf(weg, ab.distance_to(s._kommen[0].global_position))
			await lauf.process_frame
		if fall != "übersprungen":
			lauf.pruefe(absf(dauer - 4.0) < 0.1, "%s: %.1f s" % [fall, dauer])
			lauf.pruefe(weg > 3.0, "%s: Sie rennen %.1f m herein" % [fall, weg])
		lauf.pruefe(rein.is_empty(), "%s: Krawatte, alte Blasen und Anzeige sind weg, noch da: %s" % [fall, rein.slice(0, 5)])
		lauf.pruefe(alle_frei, "%s: Alle stehen frei vor der Tür" % fall)
		lauf.pruefe(not unter_balken, "%s: Der Ruf steht nicht unter dem Balken" % fall)
		lauf.pruefe(freie_sicht, "%s: Keiner steht vor der Kamera" % fall)
		lauf.pruefe(z.menge.sicht.is_empty() and lauf.get_nodes_in_group("figuren").all(func(k: Node) -> bool: return not k is Pruegelgast or k.visible), "%s: Danach sind alle wieder da" % fall)
		lauf.pruefe(allein, "%s: In der Stille ist nur Fistus im Bild" % fall)
		await Arena.warte(lauf, 0.3)
		lauf.pruefe(f.kamera.current and f.figur.visible and not lauf.paused and Ton.musikstueck == "techno_schlaegerei", "%s: Danach sieht er wieder selbst" % fall)
		lauf.pruefe(z.find_children("*", "Camera3D", false, false).is_empty(), "%s: Die Szenenkamera ist weg" % fall)
		lauf.pruefe(z.menge.process_mode == Node.PROCESS_MODE_INHERIT and f.figur.process_mode == Node.PROCESS_MODE_INHERIT, "%s: In der Pause steht wieder alles" % fall)
		if fall == "security":
			lauf.pruefe(z.pruegelei._gegner.size() == 3 and z.pruegelei._gegner.all(func(g: Security) -> bool: return g.wuetend and g.global_position.z < z.ausgang.z), "Drei sind drin")
		else:
			var h: Huckepack = z.pruegelei.huckepack
			lauf.pruefe(h.kampf_laeuft and Kaempfer.weit(h.global_position, z.ausgang) < 4.0, "%s: Das Duo ist drin und kämpft" % fall)
		await Zonenlauf.weg(z, lauf)
