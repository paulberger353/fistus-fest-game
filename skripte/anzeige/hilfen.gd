class_name Hilfen
extends Control
## Zielpunkt, Tasten zum Ziel, Tasten zur Sache in der Hand, Steuerungsübersicht und Aufgabe.
## Dauerhaft steht da, was fast immer geht. Jede andere Taste erscheint genau dann, wenn sie gerade etwas bewirkt. F1 zeigt alle.

const GRAU := Color(1, 1, 1, 0.42)
const UEBERSICHT := [["bewegen", ["vor", "links", "zurueck", "rechts"]], ["umsehen", []], ["rennen", ["rennen"]], ["ausweichen", ["ausweichen"]],
	["schlagen", ["schlagen"]], ["treten", ["treten"]], ["benutzen", ["benutzen"]], ["konsumieren", ["konsumieren"]], ["werfen", ["werfen"]],
	["pinkeln", ["pinkeln"]], ["beleidigen", ["beleidigen"]], ["schnorren", ["schnorren"]], ["lied", ["lied"]], ["packen", ["packen"]], ["zustechen", ["zustechen"]], ["kopfnuss", ["kopfnuss"]], ["raserei", ["raserei"]], ["karte", ["karte"]]]
const DAUERHAFT := ["bewegen", "umsehen", "rennen", "ausweichen", "schlagen", "treten", "zustechen", "kopfnuss", "pinkeln", "beleidigen"]
## Muss man lernen oder finden, vorher steht es nicht in der Übersicht
const GELERNT := ["packen", "kopfnuss", "raserei"]

var _punkt: Zielpunkt
var _ziel: Tastenliste
var _hand: Tastenliste
var _uebersicht: Tastenliste
var _aufgabe: Aufgabenzettel
var _tafel: Zieltafel
var _wegweiser: Wegweiser
var _status: Statusanzeige
var rueckmeldung: Rueckmeldung
var amok: Amokleiste
var tarnung: Tarnanzeige
## Schlussparty: nur Tafel am Ding und Tasten zur Hand
var nur_noetig := false


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_wegweiser = Wegweiser.new()
	add_child(_wegweiser)
	_status = Statusanzeige.new()
	add_child(_status)
	_uebersicht = Tastenliste.new()
	_uebersicht.unterlegt = true
	add_child(_uebersicht)
	_hand = Tastenliste.new()
	_hand.gross = 23
	add_child(_hand)
	_ziel = Tastenliste.new()
	_ziel.gross = 24
	add_child(_ziel)
	_tafel = Zieltafel.new()
	add_child(_tafel)
	rueckmeldung = Rueckmeldung.new()
	add_child(rueckmeldung)
	amok = Amokleiste.new()
	add_child(amok)
	_aufgabe = Aufgabenzettel.new()
	_aufgabe.position = Vector2(30, 30)
	add_child(_aufgabe)
	tarnung = Tarnanzeige.new()
	add_child(tarnung)
	_punkt = Zielpunkt.new()
	Flaechen.setze(_punkt, Flaechen.Anker.MITTE, 920, 500, 80, 80)
	add_child(_punkt)


func _unhandled_key_input(e: InputEvent) -> void:
	if e is InputEventKey and e.pressed and not e.echo and e.physical_keycode == KEY_F1:
		Einstellungen.werte.steuerung_zeigen = not Einstellungen.werte.steuerung_zeigen
		Einstellungen.speichere()


## oben_frei: Oben hängt gerade keine Lebensleiste
func zeige(f: Fistus, oben_frei := true) -> void:
	var frei := f.kann_steuern() and not f.in_pruefung
	var tobt := f.raserei_zeit > 0.0
	_punkt.visible = not f.in_pruefung
	var gegner := _im_visier(f) if frei or tobt else null
	var z := f.haende.ziel if is_instance_valid(f.haende.ziel) and not tobt else null
	_punkt.zeige(z != null, gegner != null)
	_punkt.position.x = size.x / 2.0 - 40.0 + rueckmeldung.ruetteln()
	var delta := get_process_delta_time()
	_wegweiser.zeige(f, frei and f.karte.anteil < 0.5, delta)
	rueckmeldung.zeige(f, delta)
	amok.zeige(f, oben_frei, delta)
	_zeige_namen(f, z)
	_zeige_ziel(f, z, gegner if not tobt else null)
	_zeige_hand(f, frei)
	_zeige_uebersicht(f)
	var text := Spiel.zone.zettel() if Spiel.zone else ""
	_aufgabe.schreibe(text)
	tarnung.zeige(_aufgabe.get_rect().end.y if _aufgabe.visible else 20.0, delta)
	if nur_noetig:
		for c: Control in [_punkt, _wegweiser, _status, _uebersicht, _aufgabe, rueckmeldung, _ziel, amok, tarnung]:
			c.visible = false
	rueckmeldung.aufgabe_ende = tarnung.get_rect().end.y if tarnung.visible else _aufgabe.get_rect().end.y if _aufgabe.visible else 30.0


## Die Auswahl als Udo, siehe Dreierwahl
func nimm_auf(wahl: Dreierwahl) -> void:
	add_child(wahl)


func feiert_nicht_mehr() -> void:
	nur_noetig = false
	for c: Control in [_punkt, _wegweiser, _status, _uebersicht, _aufgabe, rueckmeldung, _ziel]:
		c.visible = true


## Wen die Faust jetzt träfe
func _im_visier(f: Fistus) -> Kaempfer:
	for k: Kaempfer in f.get_tree().get_nodes_in_group("figuren"):
		var weg := k.global_position + Vector3.UP * 1.1 - f.augen()
		if not k.liegt and k.is_visible_in_tree() and Vector2(weg.x, weg.z).length() < 1.9 and rad_to_deg(f.vorn().angle_to(Vector3(weg.x, 0, weg.z))) < 24.0:
			return k
	return null


func _zeige_ziel(f: Fistus, z: Node3D, gegner: Kaempfer) -> void:
	var k := get_viewport().get_camera_3d()
	var ab := f.abgang.angebot
	if k and not ab.is_empty() and is_instance_valid(ab.ort) and is_instance_valid(ab.opfer):
		var ort: Vector3 = ab.ort.blickpunkt(f.global_position)
		_tafel.zeige(["benutzen"], ab.ort.wort(), ab.opfer.name_text if not ab.opfer.name_text.is_empty() else Texte.text("ding.gast"), "", false, size / 2.0 if k.is_position_behind(ort) else k.unproject_position(ort), size, _aufgabe.get_rect() if _aufgabe.visible else Rect2())
	elif z and k:
		var ort: Vector3 = z.griffpunkt() if z.has_method("griffpunkt") else z.global_position
		var punkt := size / 2.0 if k.is_position_behind(ort) else k.unproject_position(ort)
		var tasten: Array = ["benutzen"] + (["treten"] if z is Holztor and Spiel.stand.dauerhaft.pflichtbier else [])
		var frei_ab := _aufgabe.get_rect() if _aufgabe.visible else Rect2()
		_tafel.zeige(tasten, f.haende.wort, Dingname.von(z), f.haende.wort_halten, Spiel.zone.zeuge() != null and z is not Holztor and z is not Tuer, punkt, size, frei_ab)
	else:
		_tafel.visible = false
	var zeilen := []
	# Schlagen, Treten und Beleidigen stehen schon unten
	if gegner and not gegner.nicht_packbar and not gegner.unverwundbar and Spiel.kann("packen") and not f.angriffe.gepackter and not Einstellungen.werte.steuerung_zeigen:
		zeilen.append([["packen"], Texte.text("steuerung.packen"), Flaechen.HELL])
	_ziel.zeige(zeilen)
	_ziel.position = (size / 2.0 + Vector2(58, -_ziel.size.y / 2.0 + 24)).round()


## Namen über den Köpfen nur bei dem, den man aus der Nähe ansieht, und nie doppelt zur Tafel am Ding
func _zeige_namen(f: Fistus, z: Node3D) -> void:
	var blick := -f.kamera.global_basis.z
	# Im Kampf stehen die Namen der Bosse schon oben an der Leiste, der Rest stört nur
	var kampf := Spiel.kampf.laeuft()
	for n: Label3D in get_tree().get_nodes_in_group("namen"):
		var weg := n.global_position - f.augen()
		n.visible = not kampf and not (z and z.is_ancestor_of(n)) and weg.length() < 7.0 and absf(rad_to_deg(Vector2(weg.x, weg.z).angle_to(Vector2(blick.x, blick.z)))) < 14.0 and rad_to_deg(weg.angle_to(blick)) < 40.0
		# Aus der Nähe wird die Schrift nicht größer als aus drei Metern
		n.pixel_size = 0.0035 * clampf(weg.length() / 3.0, 0.3, 1.2)


## Was gerade zusätzlich geht: [Aktion, Wort, Farbe]. Grundtasten stehen nur unten in der Zeile, nie doppelt.
func _lage(f: Fistus, frei: bool) -> Array:
	var liste := []
	if not frei:
		return liste
	var s := Spiel.hand
	if f.angriffe.gepackter and not f.abgang.angebot.is_empty():
		liste = [["benutzen", f.abgang.angebot.ort.wort(), Flaechen.GELB], ["werfen", Texte.text("steuerung.werfen"), Flaechen.HELL], ["packen", Texte.text("steuerung.loslassen"), Flaechen.HELL]]
	elif f.angriffe.gepackter:
		liste = [["schlagen", Texte.text("steuerung.schwingen"), Flaechen.HELL], ["werfen", Texte.text("steuerung.werfen"), Flaechen.HELL], ["packen", Texte.text("steuerung.loslassen"), Flaechen.HELL]]
	elif s:
		if s.voll():
			var art := "waffe" if s.ist_waffe() else Werte.wort("substanzen", s.substanz() + ".art")
			liste.append(["konsumieren", Texte.text({"essen": "steuerung.essen", "alkohol": "steuerung.trinken", "waffe": "steuerung.spruehen"}.get(art, "steuerung.nehmen")), Flaechen.GELB if s.pflicht else Flaechen.HELL])
		if not s.pflicht:
			liste.append(["werfen", Texte.text("steuerung.werfen"), Flaechen.HELL])
	if not f.angriffe.gepackter and not Spiel.mund.is_empty():
		liste.append(["schnippen", Texte.text("steuerung.schnippen"), Flaechen.HELL])
	return liste


func _zeige_hand(f: Fistus, frei: bool) -> void:
	var zeilen := [] if Einstellungen.werte.steuerung_zeigen else _lage(f, frei).map(func(e: Array) -> Array: return [[e[0]], e[1], e[2]])
	_hand.zeige(zeilen)
	# Rechts neben dem Porträt über dem Glas, die Hand daneben bleibt frei
	_hand.position = Vector2(size.x / 2.0 + 166.0, size.y - _hand.size.y - 214.0).round()


## Bewirkt die Taste jetzt etwas?
func _geht(aktion: String, f: Fistus) -> bool:
	var traegt := f.angriffe.gepackter != null
	# Die Security hat ihn: Umsehen geht noch, Losreißen steht am Balken
	if f.gehalten:
		return aktion == "umsehen"
	# Was die anderen Tasten im Amoklauf tun, steht groß in seiner eigenen Leiste
	if f.raserei_zeit > 0.0:
		return aktion in ["bewegen", "umsehen", "ausweichen"]
	match aktion:
		"bewegen", "rennen", "ausweichen": return not f.in_pruefung
		"benutzen": return not f.abgang.angebot.is_empty() or f.haende.ziel != null and not traegt
		"konsumieren": return Spiel.hand != null and Spiel.hand.voll() and not traegt
		"werfen": return traegt or (Spiel.hand != null and not Spiel.hand.pflicht)
		"kopfnuss": return not traegt
		"pinkeln", "packen": return not f.in_pruefung and not traegt
		"schnorren", "lied": return not f.in_pruefung and not traegt and not Spiel.kampf.laeuft()
		"raserei": return Spiel.koerper.wut >= 100.0
	return true


func _zeige_uebersicht(f: Fistus) -> void:
	var zeilen := []
	var alle: bool = Einstellungen.werte.steuerung_zeigen
	var lage := {}
	for e: Array in _lage(f, f.kann_steuern() and not f.in_pruefung):
		lage[e[0]] = e
	for p: Array in UEBERSICHT:
		if not alle and (not p[0] in DAUERHAFT or lage.has(p[0]) or not _geht(p[0], f)):
			continue
		if (p[0] in GELERNT and not Spiel.kann(p[0])) or (p[0] == "zustechen" and not Spiel.stand.dauerhaft.messer):
			continue
		var wort := Texte.text(("aktion." if p[0] in ["schnorren", "lied"] else "steuerung.") + p[0])
		var ton := Flaechen.HELL if _geht(p[0], f) else GRAU
		if p[0] == "pinkeln" and Spiel.koerper.drang >= 50.0 and ton != GRAU:
			ton = Flaechen.GELB
		if lage.has(p[0]):
			wort = lage[p[0]][1]
			ton = lage[p[0]][2]
		zeilen.append([p[1] if not p[1].is_empty() else ["umsehen"], wort, ton])
		if alle and p[0] == "treten":
			zeilen.append([p[1], Texte.text("steuerung.konter"), ton])
	if alle:
		if lage.has("schnippen"):
			zeilen.append([["schnippen"], lage.schnippen[1], Flaechen.HELL])
		if Tarnung.gilt():
			zeilen.append([["benutzen"], Texte.text("steuerung.double"), Flaechen.HELL])
		zeilen.append([["=Esc"], Texte.text("steuerung.pause"), Flaechen.HELL])
	zeilen.append([["=F1"], Texte.text("steuerung.ausblenden" if alle else "steuerung.zeigen"), Flaechen.HELL])
	# Sonst eine schmale Zeile ganz unten, mit F1 die volle Liste rechts. Lange Tastennamen machen die Schrift kleiner, nie die Zeile länger als das Bild.
	_uebersicht.quer = not alle
	if f.angriffe.konter.leuchtet:
		_uebersicht.leuchte("treten")
	_uebersicht.fuelle({"kopfnuss": f.angriffe.kopfnuss_bereit(), "treten": 1.0})
	_uebersicht.passe_ein(zeilen, 24 if alle else 17, Vector2(size.x - 24.0 if not alle else 620.0, size.y - 230.0))
	_uebersicht.position = (Vector2(size.x - _uebersicht.size.x - 30.0, 210.0) if alle else Vector2((size.x - _uebersicht.size.x) / 2.0, size.y - _uebersicht.size.y - 1.0)).round()


func halte_frei(flaechen: Array[Rect2]) -> void:
	_wegweiser.sperren = flaechen


## Alles, was fest im Bild steht. Dort liegen weder Sprechblasen noch Marken.
func belegt() -> Array[Rect2]:
	var liste := _status.belegt()
	for c: Control in [_aufgabe, _tafel, _ziel, _hand, _uebersicht]:
		if c.visible and c.size.x > 20.0 and not (c is Tastenliste and c._zeilen.is_empty()):
			liste.append(Rect2(c.position, c.size))
	for c: Control in [tarnung, Dreierwahl.offene()]:
		if c and c.visible:
			liste.append(Rect2(c.position, c.size))
	liste.append_array(rueckmeldung.belegt())
	liste.append_array(amok.belegt())
	return liste


## Zeilen aus Tastenkappen und Wort: [[Aktionen], Wort, Farbe]
class Tastenliste extends Control:
	var gross := 26
	var unterlegt := false
	## Alles nebeneinander in einer Zeile
	var quer := false
	var _zeilen := []
	var _spalte := 0.0
	var _art := false
	var _platz := Vector2.ZERO
	var _fassung := -1
	## Aktion -> 0 bis 1: So weit ist die Kappe wieder gefüllt
	var _voll := {}
	## Aktion -> Rest des Aufleuchtens, sobald sie wieder voll ist
	var _blitz := {}

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	## Kappe, die gerade etwas Besonderes kann
	func leuchte(aktion: String) -> void:
		_blitz[aktion] = 1.0

	## Kappen, die sich nach dem Benutzen erst wieder füllen
	func fuelle(stand: Dictionary) -> void:
		for a: String in stand:
			var vorher: float = _voll.get(a, 1.0)
			if stand[a] >= 1.0 and vorher < 1.0:
				_blitz[a] = 1.0
			if stand[a] != vorher or _blitz.get(a, 0.0) > 0.0:
				_blitz[a] = maxf(_blitz.get(a, 0.0) - (get_process_delta_time() * 2.5 if stand[a] == vorher else 0.0), 0.0)
				queue_redraw()
			_voll[a] = stand[a]

	func _kappe(ort: Vector2, t: String, farbe: Color) -> void:
		var voll: float = _voll.get(t, 1.0)
		var blitz: float = _blitz.get(t, 0.0)
		if voll >= 1.0 and blitz <= 0.0:
			Kappe.zeichne(self, ort, t, gross, Color(Flaechen.HELL, farbe.a))
			return
		var feld := Rect2(ort, Vector2(Kappe.breite(t, gross), Kappe.hoehe(gross)))
		if voll >= 1.0:
			# Wieder da: Sie springt auf und wirft einen Ring
			var g := gross * (1.0 + 0.45 * blitz)
			draw_style_box(Flaechen.kasten(Color(Flaechen.GELB, blitz * 0.5), Color(Flaechen.GELB, blitz), 8, 3), feld.grow(gross * 0.7 * (1.0 - blitz) + 2.0))
			Kappe.zeichne(self, feld.get_center() - Vector2(Kappe.breite(t, g), Kappe.hoehe(g)) / 2.0, t, g, Flaechen.HELL.lerp(Flaechen.GELB, blitz))
			return
		# Dunkle Kappe, von unten steigt es rot auf
		Kappe.zeichne(self, ort, t, gross, Color("#7d6f74"))
		var innen := feld.grow_individual(-2.0, -2.0, -2.0, -gross * 0.13 - 1.0)
		var h := innen.size.y * voll
		draw_rect(Rect2(innen.position.x, innen.end.y - h, innen.size.x, h), Color(Flaechen.ROT.lerp(Flaechen.GELB, voll), 0.75))
		draw_line(Vector2(innen.position.x, innen.end.y - h), Vector2(innen.end.x, innen.end.y - h), Flaechen.HELL, 2.0)
		draw_string(Flaechen.schrift("blase"), innen.position + Vector2(0, innen.size.y / 2.0 + gross * 0.35), Kappe.wort(t), HORIZONTAL_ALIGNMENT_CENTER, innen.size.x, gross, Flaechen.DUNKEL)

	## Wie zeige, aber so klein geschrieben, dass alles in den Platz passt
	func passe_ein(zeilen: Array, schrift: int, platz: Vector2) -> void:
		if zeilen == _zeilen and quer == _art and platz == _platz and _fassung == Einstellungen.fassung:
			return
		_platz = platz
		gross = schrift
		while true:
			_zeilen = []
			zeige(zeilen)
			if gross <= 10 or (size.x <= platz.x and size.y <= platz.y):
				return
			gross -= 1

	func zeige(zeilen: Array) -> void:
		if zeilen == _zeilen and quer == _art and _fassung == Einstellungen.fassung:
			return
		_fassung = Einstellungen.fassung
		_art = quer
		_zeilen = zeilen
		_spalte = 0.0
		var wort := 0.0
		for z: Array in zeilen:
			var b := 0.0
			for t: String in z[0]:
				b += _breit(t) + 6.0
			_spalte = maxf(_spalte, b)
			wort = maxf(wort, _text_breit(z[1]))
		var rand := 14.0 if unterlegt else 0.0
		size = Vector2(_spalte + wort + 14.0 + rand * 2.0, zeilen.size() * _hoch() + rand * 2.0)
		if quer:
			var lang := 24.0
			for z: Array in zeilen:
				lang += _stueck(z)
			size = Vector2(lang - 8.0, _hoch() + 4.0)
		queue_redraw()

	func _stueck(z: Array) -> float:
		var b := _text_breit(z[1]) + 26.0
		for t: String in z[0]:
			b += _breit(t) + 4.0
		return b

	func _hoch() -> float:
		return gross * 1.62

	func _text_breit(t: String) -> float:
		return Flaechen.schrift("blase").get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, gross).x

	func _breit(t: String) -> float:
		return Kappe.breite(t, gross)

	func _draw() -> void:
		if _zeilen.is_empty():
			return
		if quer:
			_zeichne_quer()
			return
		var rand := 14.0 if unterlegt else 0.0
		if unterlegt:
			draw_style_box(Flaechen.kasten(Color("#1a1020", 0.62), Color("#1a1020", 0.0), 14, 0), Rect2(Vector2.ZERO, size))
		var s := Flaechen.schrift("blase")
		var y := rand
		for z: Array in _zeilen:
			var farbe: Color = z[2]
			var b := 0.0
			for t: String in z[0]:
				b += _breit(t) + 6.0
			var x := rand + _spalte - b
			for t: String in z[0]:
				_kappe(Vector2(x, y + (_hoch() - Kappe.hoehe(gross)) / 2.0), t, farbe)
				x += _breit(t) + 6.0
			var ort := Vector2(rand + _spalte + 8.0, y + _hoch() / 2.0 + gross * 0.33)
			draw_string_outline(s, ort, z[1], HORIZONTAL_ALIGNMENT_LEFT, -1, gross, 9, Color(Flaechen.DUNKEL, farbe.a))
			draw_string(s, ort, z[1], HORIZONTAL_ALIGNMENT_LEFT, -1, gross, farbe)
			y += _hoch()

	func _zeichne_quer() -> void:
		draw_style_box(Flaechen.kasten(Color("#1a1020", 0.55), Color(0, 0, 0, 0), 10, 0), Rect2(Vector2.ZERO, size))
		var s := Flaechen.schrift("blase")
		var x := 12.0
		for z: Array in _zeilen:
			var farbe: Color = z[2]
			for t: String in z[0]:
				_kappe(Vector2(x, 2.0 + (_hoch() - Kappe.hoehe(gross)) / 2.0), t, farbe)
				x += _breit(t) + 4.0
			draw_string(s, Vector2(x + 3.0, 2.0 + _hoch() / 2.0 + gross * 0.35), z[1], HORIZONTAL_ALIGNMENT_LEFT, -1, gross, farbe)
			x += _text_breit(z[1]) + 26.0


## Großer Punkt. Auf etwas Benutzbarem öffnet er sich zum gelben Ring, vor einem Gegner wird er rot.
class Zielpunkt extends Control:
	var _offen := 0.0
	var _ziel := false
	var _gegner := false

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func zeige(ziel: bool, gegner: bool) -> void:
		var davor := _offen
		_offen = move_toward(_offen, 1.0 if ziel else 0.0, get_process_delta_time() * 8.0)
		if davor != _offen or ziel != _ziel or gegner != _gegner:
			_ziel = ziel
			_gegner = gegner
			queue_redraw()

	func _draw() -> void:
		var m := size / 2.0
		var farbe := Flaechen.GELB if _ziel else (Color("#ff5a4a") if _gegner else Color.WHITE)
		draw_circle(m, 9.5, Color(Flaechen.DUNKEL, 0.85), true, -1.0, true)
		draw_circle(m, 6.5, farbe, true, -1.0, true)
		if _offen > 0.0:
			var r := lerpf(10.0, 23.0, _offen)
			draw_arc(m, r, 0, TAU, 40, Color(Flaechen.DUNKEL, 0.8 * _offen), 9.0, true)
			draw_arc(m, r, 0, TAU, 40, Color(farbe, _offen), 5.0, true)
