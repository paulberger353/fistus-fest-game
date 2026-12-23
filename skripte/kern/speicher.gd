class_name Speicher
## Schreibt erst eine neue Datei und benennt dann um. Die vorige bleibt als .alt liegen.


static func schreibe(pfad: String, text: String) -> bool:
	DirAccess.make_dir_recursive_absolute(pfad.get_base_dir())
	var f := FileAccess.open(pfad + ".neu", FileAccess.WRITE)
	if f == null:
		push_warning("Speichern fehlgeschlagen: " + pfad)
		return false
	f.store_string(text)
	f.close()
	if FileAccess.file_exists(pfad):
		if FileAccess.file_exists(pfad + ".alt"):
			DirAccess.remove_absolute(pfad + ".alt")
		DirAccess.rename_absolute(pfad, pfad + ".alt")
	return DirAccess.rename_absolute(pfad + ".neu", pfad) == OK


## Liest JSON, null bei fehlender oder kaputter Datei
static func lies_json(pfad: String) -> Variant:
	if not FileAccess.file_exists(pfad):
		return null
	var leser := JSON.new()
	return leser.data if leser.parse(FileAccess.get_file_as_string(pfad)) == OK else null


static func loesche(pfad: String) -> void:
	for p: String in [pfad, pfad + ".alt", pfad + ".neu"]:
		if FileAccess.file_exists(p):
			DirAccess.remove_absolute(p)
