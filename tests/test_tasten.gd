extends RefCounted
## Jede genannte Taste steht als Kappe da und folgt der Belegung

var lauf: SceneTree


func _klammern() -> Array[RegExMatch]:
	return RegEx.create_from_string("\\{taste:([^}]*)\\}").search_all(_alles())


static func _alles() -> String:
	var t := ""
	for a: String in Texte._abschnitte:
		t += "\n".join(Texte._abschnitte[a]) + "\n"
	return t


func test_texte() -> void:
	var gefunden := _klammern()
	lauf.pruefe(gefunden.size() >= 49, "Klammern in den Texten: %d" % gefunden.size())
	for k in gefunden:
		var teile := k.get_string(1).split(":")
		lauf.pruefe(Belegung.STANDARD.has(teile[0]) and (teile.size() == 1 or Kappe.ARTEN.has(teile[1])), "Klammer kennt Aktion und Art: %s" % k.get_string())
	# Kein Satz nennt eine Taste mit Namen. Nur die Listen, aus denen die Namen kommen, und die Beschriftung der Belegung dürfen das
	var namen := RegEx.create_from_string("(?i)\\b(leertaste|umschalttaste|linksklick|rechtsklick|maustaste|mausrad|esc|strg|eingabetaste|f[1-9])\\b|\\b(drück|drücke|taste) [A-Z]\\b|\\bWASD\\b")
	for a: String in Texte._abschnitte:
		if a == "tasten":
			continue
		for satz: String in Texte._abschnitte[a]:
			lauf.pruefe(namen.search(satz) == null, "%s nennt eine Taste als Text: %s" % [a, satz])


## Aus dem Code kommt eine Taste nur über die Klammer ins Bild
func test_code() -> void:
	var erlaubt := ["kappe.gd", "tastentext.gd", "texte.gd", "einstellungen.gd"]
	var suche := RegEx.create_from_string("taste_text\\(|tastenname_fuer\\(|tastenname\\(")
	for pfad in _skripte("res://skripte"):
		if not pfad.get_file() in erlaubt:
			lauf.pruefe(suche.search(FileAccess.get_file_as_string(pfad)) == null, "%s schreibt keinen Tastennamen als Text" % pfad)


static func _skripte(ordner: String) -> PackedStringArray:
	var alle := PackedStringArray()
	for d in DirAccess.get_files_at(ordner):
		if d.ends_with(".gd"):
			alle.append(ordner.path_join(d))
	for o in DirAccess.get_directories_at(ordner):
		alle.append_array(_skripte(ordner.path_join(o)))
	return alle


## Alle Sätze mit Taste einmal als Beschriftung: keine Klammer, kein Name, für jede Taste genau eine Kappe an ihrem Platz
func test_kappen_im_satz() -> void:
	for gross: int in [18, 34, 60]:
		for a: String in Texte._abschnitte:
			for satz: String in Texte._abschnitte[a]:
				if not "{taste:" in satz:
					continue
				var l := Flaechen.text(satz, gross)
				l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
				l.size = Vector2(gross * 16, 40)
				lauf.root.add_child(l)
				await lauf.process_frame
				var gut: bool = l._kappen.size() == satz.count("{taste:") and not "{" in l.text
				for k: Dictionary in l._kappen:
					var von: Rect2 = l.get_character_bounds(k.ab)
					var bis: Rect2 = l.get_character_bounds(k.bis)
					gut = gut and von.size.x > 0.0 and absf(von.position.y - bis.position.y) < 1.0 and bis.end.x - von.position.x >= Kappe.breite(k.name, gross)
					# Die Kappe bleibt in der Beschriftung
					gut = gut and von.position.x >= -1.0 and bis.end.x <= l.size.x + 1.0
				lauf.pruefe(gut, "Größe %d: %s %s" % [gross, satz, l._kappen.map(func(k: Dictionary) -> Array: return [l.get_character_bounds(k.ab), l.get_character_bounds(k.bis), Kappe.breite(k.name, gross)]) if not gut else ""])
				l.free()


func test_umbelegen() -> void:
	var l := Flaechen.text("Tritt zu: {taste:treten}!", 40)
	lauf.root.add_child(l)
	var s := Kappenschild.neu("{taste:treten} Eintreten", 0.2)
	lauf.root.add_child(s)
	var liste := Hilfen.Tastenliste.new()
	lauf.root.add_child(liste)
	await lauf.process_frame
	lauf.pruefe(l.lesbar() == "Tritt zu: F!" and Kappe.maus("treten") == Kappe.KEINE_MAUS, "Erst steht F da: %s" % l.lesbar())
	var schmal: int = l.text.length()
	Einstellungen.setze_taste("treten", KEY_BACKSPACE)
	await lauf.process_frame
	await lauf.process_frame
	lauf.pruefe(Texte.tastenname("Backspace") in l.lesbar() and l.text.length() > schmal, "Umbelegt, sofort breiter: %s" % l.lesbar())
	lauf.pruefe(Texte.tastenname("Backspace") in s.lesbar() and s._fassung == Einstellungen.fassung, "Auch im Raum")
	Einstellungen.setze_taste("treten", -MOUSE_BUTTON_MIDDLE)
	await lauf.process_frame
	await lauf.process_frame
	lauf.pruefe(Kappe.maus("treten") == MOUSE_BUTTON_MIDDLE and l._fassung == Einstellungen.fassung, "Eine Maustaste wird zur Maus")
	Einstellungen.standard_tasten()
	await lauf.process_frame
	await lauf.process_frame
	lauf.pruefe(l.text.length() == schmal, "Zurück auf Standard, wieder schmal")
	l.free()
	s.free()
	liste.free()


func test_arten() -> void:
	lauf.pruefe(Kappe.druck(Kappe.Art.TIPPEN, 0.7) == 0.0, "Tippen steht still")
	lauf.pruefe(Kappe.druck(Kappe.Art.HALTEN, 0.8) == 1.0 and Kappe.druck(Kappe.Art.HALTEN, 1.55) < 0.1, "Halten bleibt unten und kommt wieder hoch")
	var wechsel := 0
	for i in 60:
		wechsel += int((Kappe.druck(Kappe.Art.SCHNELL, i / 60.0) > 0.5) != (Kappe.druck(Kappe.Art.SCHNELL, (i + 1) / 60.0) > 0.5))
	lauf.pruefe(wechsel >= 6, "Schnell hämmert: %d Wechsel in einer Sekunde" % wechsel)
