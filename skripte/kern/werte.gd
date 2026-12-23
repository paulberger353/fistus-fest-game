extends Node
## Liest alle Zahlen zum Einstellen aus werte/*.cfg. Zuerst gilt die eingepackte Datei,
## danach die gleichnamige im Ordner werte neben der EXE. Fehler beenden nie das Spiel.

const ORDNER := "res://werte/"

## Meldungen zu fehlerhaften Zeilen, Testversionen zeigen sie oben links
var fehler: Array[String] = []

var _dateien := {}


func _enter_tree() -> void:
	for datei in DirAccess.get_files_at(ORDNER):
		if datei.ends_with(".cfg"):
			var name_ := datei.get_basename()
			_dateien[name_] = lies(FileAccess.get_file_as_string(ORDNER + datei), datei, fehler)
	if not OS.has_feature("editor"):
		_lies_daneben(OS.get_executable_path().get_base_dir().path_join("werte"))
	for f in fehler:
		push_warning(f)


func _lies_daneben(ordner: String) -> void:
	for name_: String in _dateien:
		var pfad := ordner.path_join(name_ + ".cfg")
		if FileAccess.file_exists(pfad):
			ueberlagere(_dateien[name_], FileAccess.get_file_as_string(pfad), name_ + ".cfg", fehler)


func zahl(datei: String, name_: String) -> float:
	var w: Variant = _hole(datei, name_)
	if w is float:
		return w
	push_error("Kein Zahlenwert: %s, %s" % [datei, name_])
	return 0.0


func ja(datei: String, name_: String) -> bool:
	var w: Variant = _hole(datei, name_)
	if w is bool:
		return w
	push_error("Kein Schalter: %s, %s" % [datei, name_])
	return false


func wort(datei: String, name_: String) -> String:
	return str(_hole(datei, name_))


func gibt_es(datei: String, name_: String) -> bool:
	return _dateien.has(datei) and _dateien[datei].has(name_)


## Zahl oder Ersatz, für Werte, die nur manche Abschnitte haben
func zahl_oder(datei: String, name_: String, sonst: float) -> float:
	return zahl(datei, name_) if gibt_es(datei, name_) else sonst


## Zufällige Zahl zwischen <name>_von und <name>_bis
func spanne(datei: String, name_: String) -> float:
	return Spiel.zufall.randf_range(zahl(datei, name_ + "_von"), zahl(datei, name_ + "_bis"))


## Alle Namen eines Abschnitts ohne den Abschnitt davor
func namen(datei: String, abschnitt: String) -> Array[String]:
	var liste: Array[String] = []
	for n: String in _dateien.get(datei, {}):
		if n.begins_with(abschnitt + "."):
			liste.append(n.trim_prefix(abschnitt + "."))
	return liste


func dateien() -> Array:
	return _dateien.keys()


func _hole(datei: String, name_: String) -> Variant:
	if not gibt_es(datei, name_):
		push_error("Wert fehlt: %s.cfg, %s" % [datei, name_])
		return 0.0
	return _dateien[datei][name_]


## Liest einen Text im Format der Wertedateien. Fehlerhafte Zeilen werden gemeldet und übersprungen.
static func lies(text: String, datei: String, meldungen: Array[String]) -> Dictionary:
	var werte := {}
	for z in _zeilen(text, datei, meldungen):
		werte[z.name] = z.wert
	return werte


## Übernimmt Werte aus einer zweiten Datei, wenn Art und Größe zum eingepackten Wert passen.
static func ueberlagere(werte: Dictionary, text: String, datei: String, meldungen: Array[String]) -> void:
	var eingepackt := werte.duplicate()
	for z in _zeilen(text, datei, meldungen):
		var wo := "%s, Zeile %d: " % [datei, z.zeile]
		if not eingepackt.has(z.name):
			meldungen.append(wo + "‚%s' ist unbekannt" % z.name)
			continue
		var alt: Variant = eingepackt[z.name]
		if alt is float and not z.wert is float:
			meldungen.append(wo + "‚%s' ist keine Zahl" % z.roh)
		elif alt is bool and not z.wert is bool:
			meldungen.append(wo + "‚%s' ist weder ja noch nein" % z.roh)
		elif alt is float and not _erlaubt(z.name, alt, z.wert):
			meldungen.append(wo + "‚%s' ist zu klein oder zu groß" % z.roh)
		else:
			werte[z.name] = z.roh if alt is String else z.wert


static func _erlaubt(name_: String, alt: float, neu: float) -> bool:
	if name_.ends_with("_db"):
		return neu >= -60.0 and neu <= 12.0
	return neu >= 0.0 and neu <= (100.0 if alt == 0.0 else alt * 20.0)


static func _zeilen(text: String, datei: String, meldungen: Array[String]) -> Array[Dictionary]:
	var liste: Array[Dictionary] = []
	var abschnitt := ""
	var nr := 0
	for zeile in text.trim_prefix("\uFEFF").split("\n"):
		nr += 1
		zeile = zeile.strip_edges()
		if zeile.is_empty() or zeile.begins_with(";") or zeile.begins_with("#"):
			continue
		if zeile.contains(" ;"):
			zeile = zeile.get_slice(" ;", 0).strip_edges()
		if zeile.begins_with("[") and zeile.ends_with("]"):
			abschnitt = zeile.substr(1, zeile.length() - 2).strip_edges()
			continue
		var stelle := zeile.find("=")
		if stelle < 1 or abschnitt.is_empty():
			meldungen.append("%s, Zeile %d: ‚%s' ist kein Wert" % [datei, nr, zeile])
			continue
		var roh := zeile.substr(stelle + 1).strip_edges()
		liste.append({"name": abschnitt + "." + zeile.substr(0, stelle).strip_edges(), "wert": _deute(roh), "roh": roh, "zeile": nr})
	return liste


static func _deute(roh: String) -> Variant:
	if roh == "ja":
		return true
	if roh == "nein":
		return false
	var punkt := roh.replace(",", ".")
	return punkt.to_float() if punkt.is_valid_float() else roh
