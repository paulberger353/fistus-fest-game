class_name Menue
extends Control
## Hauptmenü als Liste vor dem Titelraum, davor beim Programmstart der Warnhinweis.

const WARNZEIT := 3.0
## So lange steht das Titelbild, danach blendet es ins Menü über
const TITELZEIT := 1.8

static var _gewarnt := false

var seite: Control
## Wohin Esc führt, leer heißt nirgends
var _zurueck: Callable
var _schatten: TextureRect


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	if DisplayServer.get_name() == "headless" or Aufruf.hat("selbstlauf"):
		var h := ColorRect.new()
		h.color = Color("#140a24")
		h.set_anchors_preset(Control.PRESET_FULL_RECT)
		add_child(h)
	else:
		add_child(Titelraum.new())
	# Links wird es dunkler, dort steht die Liste
	_schatten = TextureRect.new()
	var g := GradientTexture2D.new()
	g.gradient = Gradient.new()
	g.gradient.set_color(0, Color("#0c0616", 0.88))
	g.gradient.set_color(1, Color("#0c0616", 0.0))
	g.fill_to = Vector2(0.62, 0.0)
	_schatten.texture = g
	_schatten.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_schatten.set_anchors_preset(Control.PRESET_FULL_RECT)
	_schatten.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_schatten)
	if _gewarnt or Aufruf.hat("selbstlauf") or Aufruf.nimmt_auf() or Aufruf.testlauf():
		zeige_haupt()
	else:
		zeige_warnung()
	if Aufruf.nimmt_auf() and not Aufruf.film():
		await get_tree().create_timer(0.5).timeout
		Aufruf.fotografieren(self)


## Einstellungen, Rückfragen und Warnung liegen auf einer dunklen Fläche, damit man sie lesen kann
func _wechsle(neu: Control, haupt := false) -> void:
	if seite and is_instance_valid(seite):
		seite.queue_free()
	seite = neu
	_zurueck = Callable()
	_schatten.self_modulate.a = 1.0
	(_schatten.texture as GradientTexture2D).gradient.set_color(1, Color("#0c0616", 0.0 if haupt else 0.84))
	add_child(neu)


func _unhandled_input(e: InputEvent) -> void:
	if e.is_action_pressed("ui_cancel") and _zurueck.is_valid():
		get_viewport().set_input_as_handled()
		_zurueck.call()


## Beim ersten Mal mit Knopf, danach geht er von allein weg.
func zeige_warnung() -> void:
	_gewarnt = true
	var l := Liste.new()
	l.zeile(Texte.text("menue.warnung"), 40)
	l.zeile(Texte.text("menue.warnung_klein"), 28)
	if Spiel.gesehen("warnung"):
		_wechsle(l.mitte())
		await get_tree().create_timer(WARNZEIT).timeout
		zeige_titelbild()
		return
	l.punkt(Texte.text("menue.verstanden"), func() -> void:
		Spiel.merke_gesehen("warnung")
		zeige_titelbild())
	_wechsle(l.mitte())
	l.waehle()


## Das Menü liegt schon fertig darunter, das Bild verdeckt es nur
func zeige_titelbild() -> void:
	zeige_haupt()
	var b := TextureRect.new()
	b.texture = load("res://bilder/titelbild.png")
	b.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	b.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	b.mouse_filter = Control.MOUSE_FILTER_STOP
	b.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(b)
	# Solange es steht, löst auch die Tastatur nichts aus
	var wahl := get_viewport().gui_get_focus_owner()
	if wahl:
		wahl.release_focus()
	var t := b.create_tween()
	t.tween_interval(TITELZEIT)
	t.tween_callback(func() -> void:
		b.mouse_filter = Control.MOUSE_FILTER_IGNORE
		if is_instance_valid(wahl):
			wahl.grab_focus())
	t.tween_property(b, "modulate:a", 0.0, 0.5)
	t.tween_callback(b.queue_free)


func zeige_haupt() -> void:
	var s := Control.new()
	s.set_anchors_preset(Control.PRESET_FULL_RECT)
	var logo := TextureRect.new()
	logo.texture = load("res://bilder/logo.png")
	logo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	logo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	Flaechen.setze(logo, Flaechen.Anker.OBEN_LINKS, 70, 50, 860, 400)
	s.add_child(logo)
	var l := Liste.new()
	Flaechen.setze(l, Flaechen.Anker.UNTEN_LINKS, 110, 490, 780, 480)
	var veraltet := Spiel.stand_veraltet()
	var da := not veraltet and Spiel.lies_stand()
	if veraltet:
		l.zeile(Texte.text("menue.alt"))
	if da:
		l.punkt(Texte.text("menue.weiterfeiern" if Spiel.stand_ist_frei() else "menue.weiter"), func() -> void: Spiel.lade_stand())
	l.punkt(Texte.text("menue.neu"), _frage_neu if da else Spiel.neues_spiel)
	if Spiel.durchgespielt():
		l.punkt(Texte.text("menue.zonen"), _zeige_zonen)
	l.punkt(Texte.text("menue.einstellungen"), _zeige_einstellungen)
	l.punkt(Texte.text("menue.lizenzen"), _zeige_lizenzen)
	l.punkt(Texte.text("menue.beenden"), func() -> void: get_tree().quit())
	for k: Control in l.get_children():
		k.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		if k is Label:
			k.custom_minimum_size.x = 780
	s.add_child(l)
	var v := Flaechen.text(str(ProjectSettings.get_setting("application/config/version")), 22, "maschine")
	Flaechen.setze(v, Flaechen.Anker.UNTEN_RECHTS, 1700, 1030, 200, 40)
	s.add_child(v)
	_wechsle(s, true)
	l.waehle()


func _frage_neu() -> void:
	_wechsle(Liste.frage(Texte.text("menue.frage_neu_frei" if Spiel.stand_ist_frei() else "menue.frage_neu"), Spiel.neues_spiel, zeige_haupt))
	_zurueck = zeige_haupt


## Alle Lizenzen in voller Länge, im Abspann steht nur der Hinweis darauf
func _zeige_lizenzen() -> void:
	var l := Lizenzseite.new()
	l.zu.connect(zeige_haupt)
	_wechsle(l)
	_zurueck = zeige_haupt


## Vier Bilder nebeneinander, eins je Zone. Ein vorhandener Spielstand geht dabei verloren, deshalb die Rückfrage.
## Im freien Spiel ist es nur ein Sprung an diesen Ort, dabei geht nichts verloren.
func _zeige_zonen() -> void:
	var s := Control.new()
	s.set_anchors_preset(Control.PRESET_FULL_RECT)
	var oben := Flaechen.text(Texte.text("menue.zonen_frage"), 52, "titel", Flaechen.GELB)
	Flaechen.setze(oben, Flaechen.Anker.MITTE, 160, 150, 1600, 90)
	s.add_child(oben)
	var erster: Button
	for i in 4:
		var nummer := i + 1
		var x := 130 + i * 420
		var b := Liste.knopf(Texte.text("zone.%d" % nummer), func() -> void:
			if Spiel.lies_stand() and Spiel.stand_ist_frei():
				Spiel.springe_frei(nummer)
			elif Spiel.lies_stand():
				_wechsle(Liste.frage(Texte.text("menue.frage_neu"), Spiel.starte_zone.bind(nummer), _zeige_zonen))
				_zurueck = _zeige_zonen
			else:
				Spiel.starte_zone(nummer), 400, 74)
		Flaechen.setze(b, Flaechen.Anker.MITTE, x, 620, 400, 74)
		var bild := TextureRect.new()
		bild.texture = load("res://bilder/laden_%d.jpg" % nummer)
		bild.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		bild.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		bild.mouse_filter = Control.MOUSE_FILTER_STOP
		bild.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		Flaechen.setze(bild, Flaechen.Anker.MITTE, x, 330, 400, 280)
		bild.mouse_entered.connect(b.grab_focus)
		bild.gui_input.connect(func(e: InputEvent) -> void:
			if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
				b.pressed.emit())
		# Nur die gewählte Zone leuchtet
		bild.modulate = Color(0.5, 0.45, 0.55)
		b.focus_entered.connect(func() -> void: bild.modulate = Color.WHITE)
		b.focus_exited.connect(func() -> void: bild.modulate = Color(0.5, 0.45, 0.55))
		s.add_child(bild)
		s.add_child(b)
		if erster == null:
			erster = b
	var zurueck := Liste.knopf(Texte.text("menue.zurueck"), zeige_haupt, 400)
	Flaechen.setze(zurueck, Flaechen.Anker.MITTE, 760, 800, 400, 66)
	s.add_child(zurueck)
	_wechsle(s)
	_zurueck = zeige_haupt
	erster.grab_focus()


func _zeige_einstellungen() -> void:
	var e := Einstellungsseite.new()
	e.zu.connect(zeige_haupt)
	_wechsle(e)
