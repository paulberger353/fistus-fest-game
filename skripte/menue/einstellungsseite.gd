class_name Einstellungsseite
extends Control
## Alle Einstellungen, geordnet nach Ton, Steuerung und Bild, und die Tastenbelegung. Alles gilt sofort, gespeichert wird beim Verlassen.

signal zu

const WARTEN := 8.0
const STUFEN := ["niedrig", "mittel", "hoch"]

## Aktion, für die gerade eine Taste gesucht wird
var sucht := ""

var _seite: Control
var _tasten := {}
var _meldung: Label
var _rest := 0.0


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	process_mode = Node.PROCESS_MODE_ALWAYS
	_zeige_haupt()


func _wechsle(neu: Control) -> void:
	if _seite:
		_seite.queue_free()
	_seite = neu
	add_child(neu)


func _zeige_haupt() -> void:
	var l := Liste.new()
	var spalten := HBoxContainer.new()
	spalten.add_theme_constant_override("separation", 40)
	l.add_child(spalten)
	var links := VBoxContainer.new()
	links.add_theme_constant_override("separation", 28)
	spalten.add_child(links)
	var ton := _gruppe(links, "ton")
	for name_: String in ["musik", "geraeusche"]:
		_regler(ton, name_, 0.0, 1.0, 0.05)
	var hand := _gruppe(links, "steuerung")
	_regler(hand, "maus", 0.2, 3.0, 0.1)
	_schalter(hand, "rennen", func() -> String: return Texte.text("menue.umschalten" if Einstellungen.werte.rennen_umschalten else "menue.halten"),
		func() -> void: Einstellungen.setze("rennen_umschalten", not Einstellungen.werte.rennen_umschalten))
	hand.punkt(Texte.text("menue.tasten"), _zeige_tasten)
	var bild := _gruppe(spalten, "bild")
	_schalter(bild, "bildmodus", func() -> String: return Texte.text("menue.modus_" + Einstellungen.werte.bildmodus), Einstellungen.naechster_bildmodus)
	_schalter(bild, "aufloesung", func() -> String:
		var a := Einstellungen.aufloesung()
		return "%d × %d" % [a.x, a.y], _naechste_aufloesung)
	_schalter(bild, "grafik", func() -> String: return Texte.text("menue.stufe_" + Einstellungen.werte.grafikstufe),
		func() -> void: Einstellungen.setze("grafikstufe", STUFEN[(STUFEN.find(Einstellungen.werte.grafikstufe) + 1) % STUFEN.size()]))
	var platz := Control.new()
	platz.custom_minimum_size.y = 14
	l.add_child(platz)
	var z := l.punkt(Texte.text("menue.zurueck"), schliesse)
	_wechsle(l.mitte())
	z.grab_focus()


## Dunkles Brett mit Überschrift, darin eine Liste
func _gruppe(eltern: Control, name_: String) -> Liste:
	var p := PanelContainer.new()
	var k := Flaechen.kasten(Color("#1c0f1c", 0.82), Color("#8a5a4a"), 12, 3)
	k.content_margin_left = 30
	k.content_margin_right = 30
	k.content_margin_top = 18
	k.content_margin_bottom = 28
	p.add_theme_stylebox_override("panel", k)
	p.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	eltern.add_child(p)
	var l := Liste.new()
	l.alignment = BoxContainer.ALIGNMENT_BEGIN
	p.add_child(l)
	var t := Flaechen.text(Texte.text("menue.gruppe_" + name_), 30, "titel", Flaechen.GELB)
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	l.add_child(t)
	return l


func _naechste_aufloesung() -> void:
	var alle := Einstellungen.auswahl(Einstellungen.monitor())
	var a: Vector2i = alle[(alle.find(Einstellungen.aufloesung()) + 1) % alle.size()]
	Einstellungen.setze("aufloesung", "%dx%d" % [a.x, a.y])


func _schalter(l: Liste, name_: String, stand: Callable, tat: Callable) -> void:
	var titel := Texte.text("menue." + name_)
	var b := l.punkt("%s: %s" % [titel, stand.call()], func() -> void: pass)
	b.name = name_
	b.pressed.connect(func() -> void:
		tat.call()
		b.text = "%s: %s" % [titel, stand.call()])


func _regler(l: Liste, name_: String, von: float, bis: float, schritt: float) -> void:
	var z := HBoxContainer.new()
	z.custom_minimum_size = Vector2(Liste.BREITE, 56)
	z.add_theme_constant_override("separation", 20)
	var t := Flaechen.text("", 30)
	t.custom_minimum_size = Vector2(400, 0)
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	var r := HSlider.new()
	r.name = name_
	r.custom_minimum_size = Vector2(300, 40)
	r.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_forme(r)
	r.min_value = von
	r.max_value = bis
	r.step = schritt
	r.value = Einstellungen.werte[name_]
	var schreibe := func(w: float) -> void:
		t.text = "%s: %s" % [Texte.text("menue." + name_), ("%.1f" % w).replace(".", ",") if name_ == "maus" else "%d %%" % roundi(w * 100.0)]
	schreibe.call(r.value)
	r.value_changed.connect(func(w: float) -> void:
		Einstellungen.setze(name_, w)
		schreibe.call(w))
	if name_ != "maus":
		var bus := "Musik" if name_ == "musik" else "Geraeusche"
		r.drag_ended.connect(func(_anders: bool) -> void: Ton.spiele("probeton", null, "trinken", bus))
	z.add_child(t)
	z.add_child(r)
	l.add_child(z)


## Dicke Schiene, gelb gefüllt, mit einem Kronkorken zum Ziehen
static func _forme(r: HSlider) -> void:
	for a: Array in [["slider", Color("#2a1626")], ["grabber_area", Flaechen.GELB], ["grabber_area_highlight", Color("#ffd873")]]:
		var k := Flaechen.kasten(a[1], Color("#8a5a4a"), 6, 2)
		k.content_margin_top = 9
		k.content_margin_bottom = 9
		r.add_theme_stylebox_override(a[0], k)
	var g := GradientTexture2D.new()
	g.width = 34
	g.height = 34
	g.fill = GradientTexture2D.FILL_RADIAL
	g.fill_from = Vector2(0.5, 0.5)
	g.fill_to = Vector2(1.0, 0.5)
	g.gradient = Gradient.new()
	g.gradient.interpolation_mode = Gradient.GRADIENT_INTERPOLATE_CONSTANT
	g.gradient.offsets = PackedFloat32Array([0.0, 0.6, 0.85, 0.99])
	g.gradient.colors = PackedColorArray([Color("#fff4dc"), Color("#c8303a"), Color("#1a0d18"), Color(0, 0, 0, 0)])
	for n: String in ["grabber", "grabber_highlight"]:
		r.add_theme_icon_override(n, g)


# --- Tasten ---------------------------------------------------------------

func _zeige_tasten() -> void:
	_tasten.clear()
	var s := VBoxContainer.new()
	s.set_anchors_preset(Control.PRESET_FULL_RECT)
	s.alignment = BoxContainer.ALIGNMENT_CENTER
	s.add_theme_constant_override("separation", 18)
	var g := GridContainer.new()
	g.columns = 3
	g.add_theme_constant_override("h_separation", 24)
	g.add_theme_constant_override("v_separation", 10)
	g.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	for a: String in Belegung.STANDARD:
		var b := Liste.knopf("", _suche.bind(a), 580, 58)
		b.name = a
		b.add_theme_font_size_override("font_size", 26)
		g.add_child(b)
		var l := Flaechen.text("", 26)
		l.set_anchors_preset(Control.PRESET_FULL_RECT)
		b.add_child(l)
		_tasten[a] = b
	s.add_child(g)
	_meldung = Flaechen.text("", 30, "blase", Flaechen.GELB)
	_meldung.custom_minimum_size = Vector2(0, 44)
	s.add_child(_meldung)
	for p: Array in [["menue.standard", _frage_standard], ["menue.zurueck", _zeige_haupt]]:
		var b := Liste.knopf(Texte.text(p[0]), p[1])
		b.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		s.add_child(b)
	_wechsle(s)
	_beschrifte()
	_tasten.vor.grab_focus()


func _beschrifte() -> void:
	for a: String in _tasten:
		_tasten[a].get_child(0).schreibe("%s:  %s" % [Texte.text("aktion." + a), Texte.text("menue.taste_druecken") if a == sucht else "{taste:%s}" % a])


func _frage_standard() -> void:
	_wechsle(Liste.frage(Texte.text("menue.frage_tasten"), func() -> void:
		Einstellungen.standard_tasten()
		_zeige_tasten(), _zeige_tasten))


func _suche(aktion: String) -> void:
	sucht = aktion
	_rest = WARTEN
	_meldung.text = ""
	_beschrifte()


func _brich_ab() -> void:
	sucht = ""
	_beschrifte()


func _process(delta: float) -> void:
	if sucht.is_empty():
		return
	_rest -= delta
	if _rest <= 0.0:
		_brich_ab()


func _input(e: InputEvent) -> void:
	if sucht.is_empty():
		if e.is_action_pressed("ui_cancel"):
			get_viewport().set_input_as_handled()
			Ton.spiele("menue_zurueck", null, "trinken", "Geraeusche")
			if _tasten.is_empty() or not is_instance_valid(_tasten.vor) or _tasten.vor.is_queued_for_deletion():
				schliesse()
			else:
				_tasten.clear()
				_zeige_haupt()
		return
	if not (e is InputEventKey or e is InputEventMouseButton) or not e.is_pressed() or e.is_echo():
		return
	get_viewport().set_input_as_handled()
	if e is InputEventKey and (e.physical_keycode == KEY_ESCAPE or e.keycode == KEY_ESCAPE):
		_brich_ab()
		return
	var ergebnis := Einstellungen.setze_taste(sucht, Belegung.aus_ereignis(e))
	if ergebnis == "verboten":
		_meldung.text = Texte.text("menue.gehoert_nicht")
	elif not ergebnis.is_empty():
		_meldung.text = Texte.text("menue.getauscht").format({"name": Texte.text("aktion." + ergebnis)})
	_brich_ab()


func schliesse() -> void:
	Einstellungen.speichere()
	zu.emit()
	queue_free()
