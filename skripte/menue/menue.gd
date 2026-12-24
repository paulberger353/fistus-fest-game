class_name Menue
extends Control
## Hauptmenü als Liste vor dem Titelraum, davor beim Programmstart der Warnhinweis.

const WARNZEIT := 3.0

static var _gewarnt := false

var seite: Control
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
	_schatten.self_modulate.a = 1.0
	(_schatten.texture as GradientTexture2D).gradient.set_color(1, Color("#0c0616", 0.0 if haupt else 0.84))
	add_child(neu)


## Beim ersten Mal mit Knopf, danach geht er von allein weg.
func zeige_warnung() -> void:
	_gewarnt = true
	var l := Liste.new()
	l.zeile(Texte.text("menue.warnung"), 40)
	l.zeile(Texte.text("menue.warnung_klein"), 28)
	if Spiel.gesehen("warnung"):
		_wechsle(l.mitte())
		await get_tree().create_timer(WARNZEIT).timeout
		zeige_haupt()
		return
	l.punkt(Texte.text("menue.verstanden"), func() -> void:
		Spiel.merke_gesehen("warnung")
		zeige_haupt())
	_wechsle(l.mitte())
	l.waehle()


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
		l.punkt(Texte.text("menue.weiter"), func() -> void: Spiel.lade_stand())
	l.punkt(Texte.text("menue.neu"), _frage_neu if da else Spiel.neues_spiel)
	l.punkt(Texte.text("menue.einstellungen"), _zeige_einstellungen)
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
	_wechsle(Liste.frage(Texte.text("menue.frage_neu"), Spiel.neues_spiel, zeige_haupt))


func _zeige_einstellungen() -> void:
	var e := Einstellungsseite.new()
	e.zu.connect(zeige_haupt)
	_wechsle(e)
