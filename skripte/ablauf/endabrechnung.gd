class_name Endabrechnung
extends Zwischenszene
## Nach dem Schlussgag (L-ENDE-03): Partyfotos mit Kommentaren, Urkunde mit Rang, Statistik als Kassenbon, Abspann.
## Jede Taste springt zum nächsten Teil, die Leertaste halten überspringt alles. Von selbst geht es auch weiter, nach rund 60 s.
## Gezeigt wird der Stand beim „Weitermachen". Was er danach noch anstellt, ändert nichts mehr daran.

enum Teil { FOTOS, URKUNDE, BON, ABSPANN }

const ZEILEN := ["liter", "schnaps", "drogen", "bepinkelt", "ko", "tot", "kotzen", "filmrisse", "klamotten", "braende", "auslacher", "geraecht", "nuechtern", "spielzeit"]
const MIT_KOMMA := ["liter", "nuechtern", "spielzeit"]
const JE_FOTO := 3.5
const DAUER := {Teil.URKUNDE: 6.0, Teil.BON: 14.0, Teil.ABSPANN: 12.0}
## Vorher zählt ein Tastendruck nicht, sonst überspringt der letzte Schlag alles
const FRUEHESTENS := 0.6
## So lange fährt der Bon herein und zählen die Zahlen hoch, in Sekunden
const RAUS := 0.9
const ZAEHLT := 3.2
const BREIT := 700.0
const TINTE := Color("#2c2430")
## Kommentare, die nur zu einem Bild passen: Nummer des Satzes und die Arten dazu
const NUR := {3: Fotograf.PINKELN, 6: ["ausziehen"], 4: ["ko", "flug", "tot_flasche", "tot_messer", "auslacher"], 7: ["ko", "flug"]}

var teil := -1
## Was gezeigt wird: Bild, Art und Kommentar
var bilder: Array[Dictionary] = []

var _ab := 0.0
var _abzuege: Array[Control] = []
var _blitz: ColorRect
var _bon: Bon
var _zahlen: Array[Label] = []
var _stempel: Stempel
var _urkunde: Urkunde
var _rolle: Control
## Punkte, Zahlen und Schwerpunkte beim Weitermachen
var _punkte := 0
var _zahlenwerk := {}
var _schwerpunkte := {}
var _party_in := 1.5


func _init() -> void:
	super()
	kennung = "abrechnung"
	balken = false


func _spiele() -> void:
	var a: Dictionary = Spiel.stand.merker.abschluss
	_punkte = int(a.get("punkte", Spiel.stand.punkte))
	_zahlenwerk = a.get("statistik", Spiel.stand.statistik)
	_schwerpunkte = a.get("schwerpunkte", Spiel.stand.schwerpunkte)
	schwarz(1.0)
	zeige_bild("abrechnung")
	Ton.musik("cancan_schleife")
	Ton.musik_naeher(Werte.zahl("szenen", "abspann.musik_db"))
	var fotos := Fotograf.waehle(Spiel.stand.fotos)
	var saetze := kommentare(fotos.map(func(f: Dictionary) -> String: return f.art))
	for i in fotos.size():
		var b := Fotograf.lade(fotos[i])
		if b:
			bilder.append({"bild": b, "art": fotos[i].art, "text": saetze[i]})
	_drucke_zeiten()
	_naechster_teil()
	# Gleich an seinen Platz, sonst blitzt es ein Bild lang oben links auf
	_schritt(0.0)


## Zu jedem Bild ein anderer Satz. Wer nur zu bestimmten Bildern passt, kommt dort zuerst dran und sonst nie.
static func kommentare(arten: Array) -> Array[String]:
	var alle := Texte.alle("foto.kommentar")
	var frei: Array[int] = []
	for i in alle.size():
		frei.append(i)
	var aus: Array[String] = []
	aus.resize(arten.size())
	for nur_passende: bool in [true, false]:
		for i in arten.size():
			if not aus[i].is_empty():
				continue
			for n in frei:
				if NUR.has(n) if not nur_passende else not (NUR.has(n) and arten[i] in NUR[n]):
					continue
				aus[i] = alle[n]
				frei.erase(n)
				break
	return aus


## Zeit je Zone samt Fehlversuchen im Protokoll, bis die Länge des Spiels feststeht
func _drucke_zeiten() -> void:
	var teile := []
	for n in range(1, 5):
		teile.append("%s %.1f" % [Texte.text("zone.%d" % n), float(Spiel.stand.dauerhaft.zeiten.get(str(n), 0.0))])
	print("Minuten je Zone: ", "  ".join(teile))


func _naechster_teil() -> void:
	teil += 1
	_ab = zeit
	match teil:
		Teil.FOTOS:
			if bilder.is_empty():
				_naechster_teil()
				return
			_blitz = ColorRect.new()
			_blitz.color = Color(1, 1, 1, 0)
			_blitz.set_anchors_preset(Control.PRESET_FULL_RECT)
			_blitz.mouse_filter = Control.MOUSE_FILTER_IGNORE
			flaeche.add_child(_blitz)
		Teil.URKUNDE:
			for a in _abzuege:
				a.queue_free()
			_abzuege.clear()
			if _blitz:
				_blitz.queue_free()
				_blitz = null
			_baue_urkunde()
		Teil.BON:
			_urkunde.queue_free()
			_urkunde = null
			_baue_bon()
		Teil.ABSPANN:
			_bon.queue_free()
			_stempel.queue_free()
			_baue_abspann()
		_:
			ende()


# --- Fotos ----------------------------------------------------------------

func _wirf(i: int) -> void:
	var a := Abzug.new()
	a.size = Vector2(820, 800)
	a.pivot_offset = a.size / 2.0
	var bild := TextureRect.new()
	bild.texture = ImageTexture.create_from_image(bilder[i].bild)
	bild.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	Flaechen.setze(bild, Flaechen.Anker.OBEN_LINKS, 34, 40, 752, 564)
	var m := ShaderMaterial.new()
	m.shader = load("res://shader/handyfoto.gdshader")
	var w := i * 2.4 + 0.7
	m.set_shader_parameter("ruck", Vector2(cos(w), sin(w) * 0.6) * (0.007 + 0.004 * (i % 3)))
	m.set_shader_parameter("saat", float(i))
	bild.material = m
	a.add_child(bild)
	var l := Flaechen.text(bilder[i].text, 34, "blase", TINTE)
	l.add_theme_constant_override("outline_size", 0)
	Flaechen.setze(l, Flaechen.Anker.OBEN_LINKS, 50, 622, 720, 130)
	a.add_child(l)
	flaeche.add_child(a)
	flaeche.move_child(_blitz, -1)
	_abzuege.append(a)
	Ton.spiele("kamera_ausloeser")


func _zeige_fotos(t: float) -> void:
	var nr := mini(int(t / JE_FOTO), bilder.size() - 1)
	while _abzuege.size() <= nr:
		_wirf(_abzuege.size())
	for i in _abzuege.size():
		var seit := t - i * JE_FOTO
		var s := 1.0 - pow(1.0 - clampf(seit / 0.38, 0.0, 1.0), 3.0)
		var seite := 1.0 if i % 2 else -1.0
		var liegt := Vector2(550 + sin(i * 2.1) * 150.0, 130 + cos(i * 3.7) * 36.0)
		_abzuege[i].position = Vector2(550 + seite * 1500.0, 700).lerp(liegt, s)
		_abzuege[i].rotation = lerpf(seite * 1.4, seite * (0.035 + 0.03 * (i % 3)), s)
		_abzuege[i].scale = Vector2.ONE * lerpf(1.5, 1.0, s)
	_blitz.color.a = 0.75 * maxf(1.0 - (t - nr * JE_FOTO) / 0.22, 0.0)


# --- Urkunde --------------------------------------------------------------

func _neuer_stempel() -> Stempel:
	var s := Stempel.new()
	s.size = Vector2(800, 250)
	s.pivot_offset = s.size / 2.0
	s.rotation = -0.09
	var rang := Flaechen.text(Texte.text("rang.%d" % Wertung.rang(_punkte)), 46, "titel", Flaechen.ROT)
	Flaechen.setze(rang, Flaechen.Anker.OBEN_LINKS, 30, 24, 740, 130)
	var schwer := Flaechen.text("%s %s" % [Texte.text("rang.schwerpunkt"), Texte.text("schwerpunkt." + Wertung.schwerpunkt(_schwerpunkte))], 34, "maschine", Flaechen.ROT)
	Flaechen.setze(schwer, Flaechen.Anker.OBEN_LINKS, 30, 158, 740, 60)
	for l: Label in [rang, schwer]:
		l.add_theme_constant_override("outline_size", 0)
		s.add_child(l)
	return s


func _baue_urkunde() -> void:
	_urkunde = Urkunde.new()
	_urkunde.size = Vector2(1180, 830)
	_urkunde.pivot_offset = _urkunde.size / 2.0
	flaeche.add_child(_urkunde)
	for z: Array in [["urkunde.titel", 92, "titel", 74, 110], ["urkunde.text", 36, "maschine", 214, 110], ["", 58, "maschine", 700, 80]]:
		var l := Flaechen.text(Texte.text(z[0]) if not z[0].is_empty() else "%s: %d" % [Texte.text("statistik.punkte"), _punkte], z[1], z[2], TINTE)
		l.add_theme_constant_override("outline_size", 0)
		Flaechen.setze(l, Flaechen.Anker.OBEN_LINKS, 90, z[3], 1000, z[4])
		_urkunde.add_child(l)
	_stempel = _neuer_stempel()
	_stempel.position = Vector2(190, 378)
	_stempel.visible = false
	_urkunde.add_child(_stempel)


func _zeige_urkunde(t: float) -> void:
	var s := 1.0 - pow(1.0 - clampf(t / 0.6, 0.0, 1.0), 3.0)
	_urkunde.position = Vector2(370, lerpf(1100.0, 120.0, s))
	_urkunde.rotation = lerpf(0.12, 0.012, s)
	_stemple(t - 1.1)


func _stemple(t: float) -> void:
	if t >= 0.0 and not _stempel.visible:
		_stempel.visible = true
		Ton.spiele("stempel")
	_stempel.scale = Vector2.ONE * lerpf(1.7, 1.0, clampf(t / 0.12, 0.0, 1.0))


# --- Kassenbon ------------------------------------------------------------

func _baue_bon() -> void:
	_bon = Bon.new()
	_bon.set_anchors_preset(Control.PRESET_TOP_LEFT)
	_bon.position = Vector2(150, 1080)
	_bon.size = Vector2(BREIT, 960)
	flaeche.add_child(_bon)
	_zeile(Texte.text("schild.eingang"), 38, "titel", 32, 52)
	_zahlen = [_zeile("", 54, "maschine", 90, 74)]
	for i in ZEILEN.size():
		var y := 192.0 + i * 36.0
		_zeile(Texte.text("statistik." + ZEILEN[i]), 27, "maschine", y, 36, HORIZONTAL_ALIGNMENT_LEFT)
		_zahlen.append(_zeile("", 27, "maschine", y, 36, HORIZONTAL_ALIGNMENT_RIGHT))
	# Auch die Zeit je Zone samt Fehlversuchen, bis die Länge des Spiels feststeht
	for n in range(1, 5):
		var y := 718.0 + (n - 1) * 26.0
		_zeile(Texte.text("zone.%d" % n), 22, "maschine", y, 26, HORIZONTAL_ALIGNMENT_LEFT)
		_zeile(_mit_komma(float(Spiel.stand.dauerhaft.zeiten.get(str(n), 0.0))), 22, "maschine", y, 26, HORIZONTAL_ALIGNMENT_RIGHT)
	_zeile(Texte.text("ruf.bon") % [Ruf.erreicht(Spiel.stand).size(), Ruf.TATEN.size()], 22, "maschine", 822, 26)
	_stempel = _neuer_stempel()
	_stempel.position = Vector2(960, 50)
	flaeche.add_child(_stempel)
	_zaehle(0.0)


static func _mit_komma(w: float) -> String:
	return ("%.1f" % w).replace(".", ",")


## Die Zahlen laufen von oben nach unten hoch, jede etwas später
func _zaehle(anteil: float) -> void:
	_zahlen[0].text = "%s: %d" % [Texte.text("statistik.punkte"), roundi(_punkte * (1.0 - pow(1.0 - anteil, 3.0)))]
	for i in ZEILEN.size():
		var s := clampf(anteil * 2.0 - float(i) / ZEILEN.size(), 0.0, 1.0)
		var w := float(_zahlenwerk.get(ZEILEN[i], 0.0)) * s
		_zahlen[i + 1].text = _mit_komma(w) if ZEILEN[i] in MIT_KOMMA else "%d" % roundi(w)


func _zeile(inhalt: String, gross: int, art: String, y: float, h: float, seite := HORIZONTAL_ALIGNMENT_CENTER) -> Label:
	var l := Flaechen.text(inhalt, gross, art, TINTE)
	l.add_theme_constant_override("outline_size", 0)
	l.horizontal_alignment = seite
	l.autowrap_mode = TextServer.AUTOWRAP_OFF
	Flaechen.setze(l, Flaechen.Anker.OBEN_LINKS, 56, y, BREIT - 112, h)
	_bon.add_child(l)
	return l


## Der Bon läuft aus dem Drucker nach oben, dann rattern die Zahlen
func _zeige_bon(t: float) -> void:
	_bon.position.y = lerpf(1080.0, 60.0, 1.0 - pow(1.0 - clampf(t / RAUS, 0.0, 1.0), 3.0))
	_zaehle(clampf((t - RAUS * 0.6) / ZAEHLT, 0.0, 1.0))


# --- Abspann --------------------------------------------------------------

## Alles auf einer Tafel, klein, aber lesbar. Die Lizenzen stehen hier nur zusammengefasst, ganz im Menü und in der Datei.
func _baue_abspann() -> void:
	var dunkel := ColorRect.new()
	dunkel.color = Color(0.05, 0.02, 0.08, 0.78)
	dunkel.set_anchors_preset(Control.PRESET_FULL_RECT)
	flaeche.add_child(dunkel)
	_rolle = Control.new()
	flaeche.add_child(_rolle)
	var y := 0.0
	var zeilen := [[ProjectSettings.get_setting("application/config/name"), 110, "titel", 150.0], [Texte.text("abspann.von"), 56, "titel", 100.0], [Texte.text("abspann.lied"), 34, "blase", 90.0]]
	for z in Texte.alle("abspann.dank"):
		zeilen.append([z, 28, "maschine", 46.0])
	zeilen.append(["", 28, "maschine", 20.0])
	zeilen.append([Texte.text("abspann.lizenz"), 30, "blase", 50.0])
	for z: Array in zeilen:
		var l := Flaechen.text(z[0], z[1], z[2])
		Flaechen.setze(l, Flaechen.Anker.OBEN_LINKS, 60, y, 1800, z[3])
		_rolle.add_child(l)
		y += z[3]
	_rolle.size = Vector2(1920, y)


## Steht still und wandert nur ein kleines Stück, damit man in Ruhe lesen kann
func _zeige_abspann(t: float) -> void:
	var ganz: float = DAUER[Teil.ABSPANN]
	_rolle.position.y = (1080.0 - _rolle.size.y) / 2.0 + lerpf(16.0, -16.0, t / ganz)
	_rolle.modulate.a = clampf(t / 0.6, 0.0, 1.0) * clampf((ganz - t) / 0.8, 0.0, 1.0)


# --- Ablauf ---------------------------------------------------------------

func dauer_teil() -> float:
	return JE_FOTO * bilder.size() if teil == Teil.FOTOS else float(DAUER.get(teil, 0.0))


func darf_ueberspringen() -> bool:
	return true


## Nebenan feiern sie ohne ihn weiter: gedämpft und von weit her
func _party_nebenan(delta: float) -> void:
	_party_in -= delta
	if _party_in > 0.0:
		return
	_party_in = randf_range(4.0, 7.0)
	var k := get_viewport().get_camera_3d()
	if k:
		Ton.spiele(["menge_groelen", "menge_jubel", "menge_lachen"].pick_random(), k.global_position + Vector3(14, 0, 9), "stimmen", "Stimmen")


func _schritt(delta: float) -> void:
	_party_nebenan(delta)
	var t := zeit - _ab
	if t >= dauer_teil():
		_naechster_teil()
		if beendet:
			return
		t = 0.0
	match teil:
		Teil.FOTOS: _zeige_fotos(t)
		Teil.URKUNDE: _zeige_urkunde(t)
		Teil.BON: _zeige_bon(t)
		Teil.ABSPANN: _zeige_abspann(t)


func _input(e: InputEvent) -> void:
	if beendet or zeit - _ab < FRUEHESTENS or not blaettert(e) or not e.is_pressed() or e.is_echo():
		return
	get_viewport().set_input_as_handled()
	# Bei den Fotos kommt erst das nächste
	if teil == Teil.FOTOS and int((zeit - _ab) / JE_FOTO) < bilder.size() - 1:
		_ab = zeit - (int((zeit - _ab) / JE_FOTO) + 1) * JE_FOTO
	else:
		_naechster_teil()


## Maustasten, Buchstaben, Ziffern, Leertaste, Enter und Pfeile. Esc hält an, und wer mit Alt+Tab, Druck oder dem
## Lautstärkeregler hantiert, will nichts überspringen.
static func blaettert(e: InputEvent) -> bool:
	if e is InputEventMouseButton:
		return e.button_index in [MOUSE_BUTTON_LEFT, MOUSE_BUTTON_RIGHT]
	if not e is InputEventKey or e.is_action("pause") or e.alt_pressed or e.ctrl_pressed or e.meta_pressed:
		return false
	var k: Key = e.keycode if e.keycode != KEY_NONE else e.physical_keycode
	return k in [KEY_ENTER, KEY_KP_ENTER, KEY_BACKSPACE, KEY_LEFT, KEY_RIGHT, KEY_UP, KEY_DOWN] or k < KEY_SPECIAL


func _ergebnis() -> void:
	Ton.musik_naeher(0.0)


func naechstes_ziel() -> Dictionary:
	return {"name": ["Fotos", "Urkunde", "Statistik", "Abspann"][clampi(teil, 0, 3)], "taste": "benutzen"} if zeit - _ab > FRUEHESTENS + 0.6 else {}


## Ein Foto im weißen Rahmen eines Handys
class Abzug extends Control:
	func _draw() -> void:
		var s := StyleBoxFlat.new()
		s.set_corner_radius_all(46)
		s.bg_color = Color(0, 0, 0, 0.4)
		draw_style_box(s, Rect2(Vector2(16, 20), size))
		s.bg_color = Color("#f4f1ec")
		s.border_color = Color("#cfc8c0")
		s.set_border_width_all(4)
		draw_style_box(s, Rect2(Vector2.ZERO, size))
		draw_circle(Vector2(size.x / 2.0, 21), 7.0, Color("#3a3438"))
		# Herz, Sprechblase und Strich zum Wischen
		draw_rect(Rect2(size.x / 2.0 - 90, size.y - 22, 180, 7), Color("#3a3438"))


## Amtliches Papier mit doppeltem Zierrand
class Urkunde extends Control:
	func _draw() -> void:
		draw_rect(Rect2(Vector2(16, 20), size), Color(0, 0, 0, 0.45))
		draw_rect(Rect2(Vector2.ZERO, size), Color("#f2e8d2"))
		draw_rect(Rect2(24, 24, size.x - 48, size.y - 48), Color("#b98a2e"), false, 8.0)
		draw_rect(Rect2(40, 40, size.x - 80, size.y - 80), Color("#b98a2e"), false, 2.0)
		for x: float in [32.0, size.x - 32.0]:
			for y: float in [32.0, size.y - 32.0]:
				draw_circle(Vector2(x, y), 20.0, Color("#b98a2e"))
				draw_circle(Vector2(x, y), 11.0, Color("#f2e8d2"))
		draw_arc(Vector2(size.x - 210, size.y - 130), 84, 0.3, 5.6, 40, Color(0.62, 0.38, 0.1, 0.24), 11.0, true)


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
		for y: float in [176.0, 708.0, 848.0]:
			for i in 30:
				draw_rect(Rect2(56 + i * (size.x - 112) / 30.0, y, 12, 4), TINTE)
		var x := 170.0
		var i := 0
		while x < size.x - 170.0:
			var b := 2.0 + (i * 7 + i * i * 3) % 7
			draw_rect(Rect2(x, 866, b, 56), TINTE)
			x += b + 3.0 + (i * 5) % 5
			i += 1


## Roter Stempelabdruck mit doppeltem Rand
class Stempel extends Control:
	func _draw() -> void:
		draw_rect(Rect2(Vector2.ZERO, size), Color("#f2e8d2", 0.94))
		draw_rect(Rect2(8, 8, size.x - 16, size.y - 16), Flaechen.ROT, false, 9.0)
		draw_rect(Rect2(24, 24, size.x - 48, size.y - 48), Flaechen.ROT, false, 3.0)
