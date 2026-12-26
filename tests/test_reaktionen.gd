extends RefCounted
## Trefferreaktionen nach Ort und Richtung, Arten umzufallen und aufzustehen. Kapitel 10 und 21.

var lauf: SceneTree


func _huefte(f: Figur) -> Vector3:
	return f.skelett.get_bone_global_pose(f.skelett.find_bone("Hips")).origin


## Alle Fallclips enden flach auf dem Boden
func test_landen_flach() -> void:
	var f := Figur.spielfigur("security_2")
	lauf.root.add_child(f)
	await lauf.process_frame
	for clip: String in ["umfallen_1", "umfallen_2", "umfallen_3", "purzeln_ruecken", "purzeln_seite"]:
		f.unten.play(Bewegungen.clip(clip), 0.0)
		f.unten.seek(Bewegungen.laenge(clip), true)
		await lauf.process_frame
		var h := _huefte(f).y
		lauf.pruefe(h < 0.4, "%s endet mit der Hüfte bei %.2f m" % [clip, h])
	f.free()


## Der Kopf fliegt zur richtigen Seite, der Tritt klappt den Bauch zusammen, von hinten biegt es ihn durch
func test_ort_des_treffers() -> void:
	var a := await Arena.neu(lauf)
	var k := a.puppe(Vector3(0, 0, -3), 500.0)
	k.figur = Figur.spielfigur("security_2")
	k.add_child(k.figur)
	await lauf.physics_frame
	var vorn := k.global_basis.z
	for fall: Array in [["links", vorn, "treffer_links"], ["rechts", vorn, "treffer_rechts"], ["bauch", vorn, "treffer_bauch"], ["brust", vorn, "treffer_brust"], ["kopf", vorn, "treffer_kopf"], ["kopf", -vorn, "treffer_ruecken"], ["", -k.global_basis.x, "treffer_links"], ["", k.global_basis.x, "treffer_rechts"]]:
		k._taumelschutz = 0.0
		var t := Treffer.neu(null, "leicht", 1.0)
		t.richtung = fall[1]
		t.ort = fall[0] if fall[0] != "" else "kopf"
		k.nimm_treffer(t)
		lauf.pruefe(k.figur.unten.current_animation == Bewegungen.clip(fall[2]), "%s: %s" % [fall[2], k.figur.unten.current_animation])
	await Arena.weg(a, lauf)


## Ein schwerer Treffer sieht anders aus als ein leichter: weiter gebogen, die Knie geben nach, er bleibt aber stehen
func test_staerke() -> void:
	var a := await Arena.neu(lauf)
	var k := a.puppe(Vector3(0, 0, -3), 5000.0)
	k.figur = Figur.spielfigur("security_2")
	k.add_child(k.figur)
	await lauf.physics_frame
	for ort: String in ["kopf", "brust", "links", "rechts", "bauch", "ruecken"]:
		var tief := []
		for schwer: bool in [false, true]:
			k._taumelschutz = 0.0
			var t := Treffer.neu(null, "schwer" if schwer else "leicht", 1.0)
			t.richtung = k.global_basis.z * (-1.0 if ort == "ruecken" else 1.0)
			t.ort = ort
			t.schwer = schwer
			k.nimm_treffer(t)
			var clip := k.figur.unten.current_animation
			lauf.pruefe(clip == Bewegungen.clip("treffer_" + ort + ("_schwer" if schwer else "")), "%s: %s" % [ort, clip])
			# Das Überblenden braucht ein paar Bilder
			await Arena.warte(lauf, 0.15)
			tief.append(_huefte(k.figur).y)
		lauf.pruefe(tief[0] - tief[1] > 0.08 and tief[1] > 0.6, "%s: Die Knie geben nach, er steht noch: %s" % [ort, tief])
		# Mitten im Taumeln unterbrochen steht er danach wieder gerade
		k.figur.spiele("schlag_links", 0.3)
		await Arena.warte(lauf, 0.8)
		lauf.pruefe(absf(_huefte(k.figur).y - tief[0]) < 0.04, "%s: Danach wieder aufrecht: %.2f" % [ort, _huefte(k.figur).y])
	await Arena.weg(a, lauf)


## Von hinten gestoßen fällt er nach vorn und steht von der Seite auf, sonst vom Rücken
func test_fallen_und_aufstehen() -> void:
	var a := await Arena.neu(lauf)
	var arten := {}
	for i in 24:
		var k := a.puppe(Vector3(-6 + i % 12, 0, -3 - i / 12), 5.0)
		k.figur = Figur.spielfigur("security_2")
		k.add_child(k.figur)
		var t := Treffer.neu(null, "leicht", 99.0)
		var hinten := i % 3 == 0
		t.richtung = k.global_basis.z * (-1.0 if hinten else 1.0)
		k.figur.falle(1.0 if i < 18 else 3.0, hinten)
		var clip := k.figur.unten.current_animation
		arten[clip] = true
		if i < 18:
			lauf.pruefe((clip == "umfallen_3") == hinten, "Stoß von %s: %s" % ["hinten" if hinten else "vorn", clip])
		k.figur.stehe_auf()
		var auf := k.figur.unten.current_animation
		lauf.pruefe(auf == ("aufstehen_2" if clip in ["umfallen_3", "purzeln_seite"] else "aufstehen_1"), "%s, dann %s" % [clip, auf])
	lauf.pruefe(arten.size() >= 4, "Arten zu fallen: %s" % [arten.keys()])
	await Arena.weg(a, lauf)
