extends Node
## Alle sichtbaren Texte aus texte/deutsch.txt. Danach gilt die gleichnamige Datei im Ordner texte neben der EXE.

const DATEI := "res://texte/deutsch.txt"

var _abschnitte := {}
var _zuletzt := {}
## Die Anzeige fragt jedes Bild nach, deshalb einmal zerlegt
var _tasten := {}


func _enter_tree() -> void:
	_abschnitte = lies(FileAccess.get_file_as_string(DATEI))
	if not OS.has_feature("editor"):
		var daneben := OS.get_executable_path().get_base_dir().path_join("texte/deutsch.txt")
		if FileAccess.file_exists(daneben):
			_abschnitte.merge(lies(FileAccess.get_file_as_string(daneben)), true)


static func lies(text: String) -> Dictionary:
	var abschnitte := {}
	var name_ := ""
	for zeile in text.trim_prefix("\uFEFF").split("\n"):
		zeile = zeile.strip_edges()
		if zeile.is_empty() or zeile.begins_with(";"):
			continue
		if zeile.begins_with("[") and zeile.ends_with("]"):
			name_ = zeile.substr(1, zeile.length() - 2)
			abschnitte[name_] = []
		elif not name_.is_empty():
			abschnitte[name_].append(zeile)
	return abschnitte


func gibt_es(abschnitt: String) -> bool:
	return not _abschnitte.get(abschnitt, []).is_empty()


func alle(abschnitt: String) -> Array:
	if not gibt_es(abschnitt):
		push_error("Text fehlt: " + abschnitt)
		return [abschnitt]
	return _abschnitte[abschnitt].duplicate()


## Klammern wie {taste:benutzen} bleiben stehen: Tastentext zeichnet dort eine Kappe, mit_tasten schreibt den Namen hin.
## Die erste Variante, für Texte, von denen es nur eine gibt
func text(abschnitt: String) -> String:
	return alle(abschnitt)[0]


## Zufällige Variante. Die zuletzt benutzte Hälfte kommt nicht noch einmal.
func zufall(abschnitt: String) -> String:
	var liste := alle(abschnitt)
	var zuletzt: Array = _zuletzt.get_or_add(abschnitt, [])
	var frei := range(liste.size()).filter(func(i: int) -> bool: return not i in zuletzt)
	var wahl: int = frei[Spiel.zufall.randi() % frei.size()]
	zuletzt.append(wahl)
	while zuletzt.size() > liste.size() / 2:
		zuletzt.pop_front()
	return liste[wahl]


## Zerlegt einen Dialog in Teile: [{wer = "Kante", text = "Nein."}, …], ohne Sprecher ist wer leer.
func dialog(ganzer: String) -> Array[Dictionary]:
	var teile: Array[Dictionary] = []
	for t in ganzer.split(" / "):
		var wer := ""
		var stelle := t.find(": ")
		if stelle > 0 and t.substr(0, stelle) in _abschnitte.get("sprecher", []):
			wer = t.substr(0, stelle)
			t = t.substr(stelle + 2)
		teile.append({"wer": wer, "text": t})
	return teile


## Nur für Stellen ohne Bild: Vergleiche, Tests, Sprache
func mit_tasten(roh: String) -> String:
	var fertig := roh
	var ab := fertig.find("{taste:")
	while ab >= 0:
		var bis := fertig.find("}", ab)
		if bis < 0:
			break
		fertig = fertig.substr(0, ab) + Kappe.wort(fertig.substr(ab + 7, bis - ab - 7).get_slice(":", 0)) + fertig.substr(bis + 1)
		ab = fertig.find("{taste:")
	return fertig


## Übersetzt den Namen, den Godot einer Taste gibt
func tastenname(name_: String) -> String:
	if _tasten.is_empty():
		for z: String in _abschnitte.get("tasten", []):
			_tasten[z.get_slice("=", 0)] = z.get_slice("=", 1)
	return _tasten.get(name_, name_)


## Angezeigter Name der Taste einer Aktion
func tastenname_fuer(aktion: String) -> String:
	return Einstellungen.taste_text(aktion)
