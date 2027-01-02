class_name Kappe
## Zeichnet Tasten: Buchstaben und Wörter als Kappe, Maustasten als kleine Maus mit hervorgehobener Taste.
## Ein Name ist eine Aktion aus der Belegung, „umsehen" (Maus bewegen) oder nach einem = die Beschriftung selbst, etwa „=F1".

enum Art { TIPPEN, HALTEN, SCHNELL }

const ARTEN := {"": Art.TIPPEN, "halten": Art.HALTEN, "schnell": Art.SCHNELL}
const MAUS_BEWEGEN := 100
const KEINE_MAUS := -1


## Was auf der Kappe steht. Für Maustasten der Name, wie er in reinem Text stünde.
static func wort(name_: String) -> String:
	if name_.begins_with("="):
		return name_.substr(1)
	if name_ == "umsehen":
		return Texte.text("steuerung.maus")
	return Einstellungen.taste_text(name_)


## Nummer der Maustaste, MAUS_BEWEGEN für Umsehen, sonst KEINE_MAUS
static func maus(name_: String) -> int:
	if name_ == "umsehen":
		return MAUS_BEWEGEN
	var code: int = Einstellungen.tasten.get(name_, 0)
	return -code if code < 0 else KEINE_MAUS


static func breite(name_: String, gross: float) -> float:
	if maus(name_) != KEINE_MAUS:
		return roundf(gross * (1.5 if maus(name_) == MAUS_BEWEGEN else 1.0))
	return maxf(Flaechen.schrift("blase").get_string_size(wort(name_), HORIZONTAL_ALIGNMENT_LEFT, -1, int(gross)).x + gross * 0.62, gross * 1.3)


static func hoehe(gross: float) -> float:
	return roundf(gross * 1.3)


## So weit ist die Taste gerade unten, 0 bis 1
static func druck(art: Art, uhr: float) -> float:
	match art:
		Art.HALTEN:
			var t := fmod(uhr, 1.6)
			return clampf(t * 6.0, 0.0, 1.0) if t < 1.25 else clampf(1.0 - (t - 1.25) * 8.0, 0.0, 1.0)
		Art.SCHNELL:
			return maxf(sin(uhr * 26.0), 0.0)
	return 0.0


## Zeichnet eine Kappe mit der linken oberen Ecke bei ort. farbe trägt Ton und Deckkraft, uhr treibt die Bewegung.
static func zeichne(auf: CanvasItem, ort: Vector2, name_: String, gross: float, farbe := Flaechen.HELL, art := Art.TIPPEN, uhr := 0.0) -> void:
	var feld := Rect2(ort, Vector2(breite(name_, gross), hoehe(gross)))
	var tief := maxf(gross * 0.13, 2.0)
	var d := druck(art, uhr) * tief
	var deckend := farbe.a
	var dunkel := Color(Flaechen.DUNKEL, deckend)
	var kappe := Rect2(feld.position + Vector2(0, d), feld.size - Vector2(0, tief))
	if maus(name_) != KEINE_MAUS:
		_zeichne_maus(auf, feld, maus(name_), farbe, d / tief)
	else:
		var ecke := maxi(roundi(gross * 0.28), 3)
		var rand := maxi(roundi(gross * 0.09), 1)
		auf.draw_style_box(Flaechen.kasten(Color(farbe.darkened(0.55), deckend), dunkel, ecke, rand), Rect2(feld.position + Vector2(0, tief), feld.size - Vector2(0, tief)))
		auf.draw_style_box(Flaechen.kasten(farbe, dunkel, ecke, rand), kappe)
		auf.draw_string(Flaechen.schrift("blase"), kappe.position + Vector2(0, kappe.size.y / 2.0 + gross * 0.35), wort(name_), HORIZONTAL_ALIGNMENT_CENTER, kappe.size.x, int(gross), dunkel)
	match art:
		Art.HALTEN:
			# Balken unter der Kappe füllt sich, solange sie unten ist
			var t := clampf(fmod(uhr, 1.6) / 1.25, 0.0, 1.0)
			var balken := Rect2(feld.position.x, feld.end.y, feld.size.x, maxf(gross * 0.1, 2.0))
			auf.draw_rect(balken, Color(Flaechen.DUNKEL, deckend * 0.8))
			auf.draw_rect(Rect2(balken.position, Vector2(balken.size.x * t, balken.size.y)), Color(Flaechen.GELB, deckend))
		Art.SCHNELL:
			# Kleine Striche links und rechts zeigen das Hämmern
			for seite: float in [-1.0, 1.0]:
				var x := feld.get_center().x + seite * (feld.size.x / 2.0 + gross * 0.14)
				for h: float in [-0.28, 0.0, 0.28]:
					var y := feld.get_center().y + h * gross
					auf.draw_line(Vector2(x, y), Vector2(x + seite * gross * (0.12 + 0.12 * d / tief), y + h * gross * 0.4), Color(Flaechen.GELB, deckend), maxf(gross * 0.07, 1.5), true)


static func _zeichne_maus(auf: CanvasItem, feld: Rect2, taste: int, farbe: Color, unten: float) -> void:
	var a := farbe.a
	var dunkel := Color(Flaechen.DUNKEL, a)
	var b := roundf(feld.size.y * 0.72)
	var r := Rect2(feld.get_center().x - b / 2.0, feld.position.y, b, feld.size.y)
	var strich := maxf(feld.size.y * 0.07, 1.5)
	var ecke := roundi(b * 0.46)
	auf.draw_style_box(Flaechen.kasten(farbe, dunkel, ecke, roundi(strich)), r)
	var kante := r.position.y + r.size.y * 0.44
	var mitte := r.get_center().x
	var ton := Color(Flaechen.ROT.lightened(0.12 * (1.0 - unten)), a)
	if taste == MOUSE_BUTTON_LEFT or taste == MOUSE_BUTTON_RIGHT:
		# Die gemeinte Taste ist rot, ihr äußeres Eck folgt der Rundung
		var s := Flaechen.kasten(ton, dunkel, 0, roundi(strich))
		var hier := Rect2(r.position.x if taste == MOUSE_BUTTON_LEFT else mitte - strich / 2.0, r.position.y, b / 2.0 + strich / 2.0, kante - r.position.y)
		if taste == MOUSE_BUTTON_LEFT:
			s.corner_radius_top_left = ecke
		else:
			s.corner_radius_top_right = ecke
		auf.draw_style_box(s, hier)
	auf.draw_line(Vector2(r.position.x + strich / 2.0, kante), Vector2(r.end.x - strich / 2.0, kante), dunkel, strich)
	auf.draw_line(Vector2(mitte, r.position.y + strich), Vector2(mitte, kante), dunkel, strich)
	if taste in [MOUSE_BUTTON_MIDDLE, MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN, MOUSE_BUTTON_WHEEL_LEFT, MOUSE_BUTTON_WHEEL_RIGHT]:
		var rad := Rect2(mitte - b * 0.13, r.position.y + r.size.y * 0.12, b * 0.26, r.size.y * 0.3)
		auf.draw_style_box(Flaechen.kasten(ton, dunkel, roundi(b * 0.12), maxi(roundi(strich * 0.7), 1)), rad)
		var hin: Vector2 = {MOUSE_BUTTON_WHEEL_UP: Vector2.UP, MOUSE_BUTTON_WHEEL_DOWN: Vector2.DOWN, MOUSE_BUTTON_WHEEL_LEFT: Vector2.LEFT, MOUSE_BUTTON_WHEEL_RIGHT: Vector2.RIGHT}.get(taste, Vector2.ZERO)
		if hin != Vector2.ZERO:
			_pfeil(auf, Vector2(mitte, r.position.y + r.size.y * 0.72), hin, b * 0.2, dunkel)
	elif taste == MAUS_BEWEGEN:
		for hin: Vector2 in [Vector2.LEFT, Vector2.RIGHT]:
			_pfeil(auf, r.get_center() + hin * (b * 0.5 + feld.size.y * 0.2), hin, feld.size.y * 0.15, farbe)
	elif taste > MOUSE_BUTTON_WHEEL_RIGHT:
		# Daumentasten sitzen an der Seite
		for i in 2:
			var da := taste == MOUSE_BUTTON_XBUTTON1 + i
			auf.draw_rect(Rect2(r.position.x - strich, kante + r.size.y * (0.22 - 0.18 * i), strich * 2.4, r.size.y * 0.14), ton if da else dunkel)


static func _pfeil(auf: CanvasItem, ort: Vector2, hin: Vector2, g: float, farbe: Color) -> void:
	var quer := hin.orthogonal()
	auf.draw_colored_polygon(PackedVector2Array([ort + hin * g, ort - hin * g * 0.5 + quer * g, ort - hin * g * 0.5 - quer * g]), farbe)
