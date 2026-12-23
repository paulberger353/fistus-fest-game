class_name Endabrechnung
extends Zwischenszene
## Rang, Punkte und Statistik nach der Schlussparty. Weiter geht es mit einer Taste.

const ZEILEN := ["liter", "schnaps", "drogen", "bepinkelt", "ko", "tot", "nuechtern", "spielzeit"]
const HOECHSTENS := 20.0
const FRUEHESTENS := 1.5


func _init() -> void:
	super()
	balken = false


func _spiele() -> void:
	var s := Spiel.stand
	schwarz(1.0)
	var titel := "%s\n%s %s" % [Texte.text("rang.%d" % Wertung.rang(s.punkte)), Texte.text("rang.schwerpunkt"), Texte.text("schwerpunkt." + Wertung.schwerpunkt(s.schwerpunkte))]
	_zeile(titel, 52, "titel", 60, 190, Flaechen.GELB)
	_zeile("%s: %d" % [Texte.text("statistik.punkte"), s.punkte], 56, "maschine", 270, 80)
	for i in ZEILEN.size():
		_zeile("%s: %s" % [Texte.text("statistik." + ZEILEN[i]), _wert(ZEILEN[i])], 36, "maschine", 380 + i * 54, 50)
	# Zeit je Zone samt Fehlversuchen, bis die Länge des Spiels feststeht
	var zeiten: Dictionary = s.dauerhaft.zeiten
	var teile := []
	for n in range(1, 5):
		teile.append("%s %.1f" % [Texte.text("zone.%d" % n), float(zeiten.get(str(n), 0.0))])
	_zeile("  ".join(teile), 26, "maschine", 850, 40)
	print("Minuten je Zone: ", "  ".join(teile))
	Ton.spiele("stempel")


func _wert(name_: String) -> String:
	var w := float(Spiel.stand.statistik.get(name_, 0.0))
	return ("%.1f" % w).replace(".", ",") if name_ in ["liter", "nuechtern", "spielzeit"] else "%d" % w


func _zeile(inhalt: String, gross: int, art: String, y: float, h: float, farbe := Flaechen.HELL) -> void:
	var l := Flaechen.text(inhalt, gross, art, farbe)
	Flaechen.setze(l, Flaechen.Anker.OBEN_MITTE, 160, y, 1600, h)
	flaeche.add_child(l)


func _schritt(_delta: float) -> void:
	if zeit >= HOECHSTENS:
		ende()


func _input(e: InputEvent) -> void:
	if zeit >= FRUEHESTENS and (e is InputEventKey or e is InputEventMouseButton) and e.is_pressed():
		get_viewport().set_input_as_handled()
		ende()


func naechstes_ziel() -> Dictionary:
	return {"name": "Statistik", "taste": "benutzen"} if zeit > FRUEHESTENS else {}
