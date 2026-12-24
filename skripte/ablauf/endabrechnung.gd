class_name Endabrechnung
extends Zwischenszene
## Rang, Punkte und Statistik nach der Schlussparty als Kassenbon mit Stempel. Weiter geht es mit einer Taste.

const ZEILEN := ["liter", "schnaps", "drogen", "bepinkelt", "ko", "tot", "nuechtern", "spielzeit"]
const HOECHSTENS := 20.0
const FRUEHESTENS := 1.5
## So lange fährt der Bon herein, in Sekunden
const RAUS := 0.9
const BREIT := 700.0
const TINTE := Color("#2c2430")

var _bon: Bon
var _stempel: Stempel


func _init() -> void:
	super()
	balken = false


func _spiele() -> void:
	var s := Spiel.stand
	schwarz(1.0)
	zeige_bild("abrechnung")
	_bon = Bon.new()
	_bon.set_anchors_preset(Control.PRESET_TOP_LEFT)
	_bon.position = Vector2(150, 1080)
	_bon.size = Vector2(BREIT, 960)
	flaeche.add_child(_bon)
	_zeile(Texte.text("schild.eingang"), 40, "titel", 44, 56)
	_zeile("%s: %d" % [Texte.text("statistik.punkte"), s.punkte], 58, "maschine", 112, 80)
	for i in ZEILEN.size():
		var y := 238.0 + i * 50.0
		_zeile(Texte.text("statistik." + ZEILEN[i]), 32, "maschine", y, 46, HORIZONTAL_ALIGNMENT_LEFT)
		_zeile(_wert(ZEILEN[i]), 32, "maschine", y, 46, HORIZONTAL_ALIGNMENT_RIGHT)
	# Zeit je Zone samt Fehlversuchen, bis die Länge des Spiels feststeht
	var zeiten: Dictionary = s.dauerhaft.zeiten
	var teile := []
	for n in range(1, 5):
		var wert := "%.1f" % float(zeiten.get(str(n), 0.0))
		teile.append("%s %s" % [Texte.text("zone.%d" % n), wert])
		var y := 680.0 + (n - 1) * 34.0
		_zeile(Texte.text("zone.%d" % n), 24, "maschine", y, 32, HORIZONTAL_ALIGNMENT_LEFT)
		_zeile(wert.replace(".", ","), 24, "maschine", y, 32, HORIZONTAL_ALIGNMENT_RIGHT)
	print("Minuten je Zone: ", "  ".join(teile))
	_stempel = Stempel.new()
	_stempel.pivot_offset = Vector2(400, 125)
	_stempel.rotation = -0.09
	_stempel.size = Vector2(800, 250)
	_stempel.position = Vector2(960, 50)
	_stempel.visible = false
	flaeche.add_child(_stempel)
	var rang := Flaechen.text(Texte.text("rang.%d" % Wertung.rang(s.punkte)), 46, "titel", Flaechen.ROT)
	Flaechen.setze(rang, Flaechen.Anker.OBEN_LINKS, 30, 24, 740, 130)
	var schwer := Flaechen.text("%s %s" % [Texte.text("rang.schwerpunkt"), Texte.text("schwerpunkt." + Wertung.schwerpunkt(s.schwerpunkte))], 34, "maschine", Flaechen.ROT)
	Flaechen.setze(schwer, Flaechen.Anker.OBEN_LINKS, 30, 158, 740, 60)
	for l: Label in [rang, schwer]:
		l.add_theme_constant_override("outline_size", 0)
		_stempel.add_child(l)


func _wert(name_: String) -> String:
	var w := float(Spiel.stand.statistik.get(name_, 0.0))
	return ("%.1f" % w).replace(".", ",") if name_ in ["liter", "nuechtern", "spielzeit"] else "%d" % w


func _zeile(inhalt: String, gross: int, art: String, y: float, h: float, seite := HORIZONTAL_ALIGNMENT_CENTER) -> void:
	var l := Flaechen.text(inhalt, gross, art, TINTE)
	l.add_theme_constant_override("outline_size", 0)
	l.horizontal_alignment = seite
	l.autowrap_mode = TextServer.AUTOWRAP_OFF
	Flaechen.setze(l, Flaechen.Anker.OBEN_LINKS, 56, y, BREIT - 112, h)
	_bon.add_child(l)


## Der Bon läuft aus dem Drucker nach oben, dann knallt der Stempel mit dem Rang daneben
func _schritt(_delta: float) -> void:
	var t := clampf(zeit / RAUS, 0.0, 1.0)
	_bon.position.y = lerpf(1080.0, 60.0, 1.0 - pow(1.0 - t, 3.0))
	if zeit >= RAUS and not _stempel.visible:
		_stempel.visible = true
		Ton.spiele("stempel")
	_stempel.scale = Vector2.ONE * lerpf(1.7, 1.0, clampf((zeit - RAUS) / 0.12, 0.0, 1.0))
	if zeit >= HOECHSTENS:
		ende()


func _input(e: InputEvent) -> void:
	if zeit >= FRUEHESTENS and (e is InputEventKey or e is InputEventMouseButton) and e.is_pressed():
		get_viewport().set_input_as_handled()
		ende()


func naechstes_ziel() -> Dictionary:
	return {"name": "Statistik", "taste": "benutzen"} if zeit > FRUEHESTENS else {}


## Kassenzettel mit gezackten Kanten, Strichelei und Strichcode
class Bon extends Control:
	func _draw() -> void:
		var form := PackedVector2Array()
		for i in 29:
			form.append(Vector2(i * size.x / 28.0, 0.0 if i % 2 else 14.0))
		for i in 29:
			form.append(Vector2(size.x - i * size.x / 28.0, size.y - (0.0 if i % 2 else 14.0)))
		var schatten := PackedVector2Array()
		for p in form:
			schatten.append(p + Vector2(14, 18))
		draw_colored_polygon(schatten, Color(0, 0, 0, 0.45))
		draw_colored_polygon(form, Color("#f2e8d2"))
		# Knicke und ein Bierrand
		for y: float in [310.0, 655.0]:
			draw_rect(Rect2(0, y - 26, size.x, 26), Color(0.3, 0.2, 0.1, 0.05))
			draw_rect(Rect2(0, y, size.x, 3), Color(1, 1, 1, 0.55))
		draw_arc(Vector2(size.x - 120, 800), 92, 0.3, 5.6, 40, Color(0.62, 0.38, 0.1, 0.24), 11.0, true)
		draw_arc(Vector2(size.x - 116, 803), 78, 2.0, 4.4, 24, Color(0.62, 0.38, 0.1, 0.14), 6.0, true)
		for y: float in [214.0, 658.0, 826.0]:
			for i in 30:
				draw_rect(Rect2(56 + i * (size.x - 112) / 30.0, y, 12, 4), TINTE)
		var x := 170.0
		var i := 0
		while x < size.x - 170.0:
			var b := 2.0 + (i * 7 + i * i * 3) % 7
			draw_rect(Rect2(x, 850, b, 66), TINTE)
			x += b + 3.0 + (i * 5) % 5
			i += 1


## Roter Stempelabdruck mit doppeltem Rand
class Stempel extends Control:
	func _draw() -> void:
		draw_rect(Rect2(Vector2.ZERO, size), Color("#f2e8d2", 0.94))
		draw_rect(Rect2(8, 8, size.x - 16, size.y - 16), Flaechen.ROT, false, 9.0)
		draw_rect(Rect2(24, 24, size.x - 48, size.y - 48), Flaechen.ROT, false, 3.0)
