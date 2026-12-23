class_name Menue
extends Control
## Hauptmenü als schlichte Liste, davor beim Programmstart der Warnhinweis.

const WARNZEIT := 3.0

static var _gewarnt := false

var seite: Control


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var h := ColorRect.new()
	h.color = Color("#140a24")
	h.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(h)
	if _gewarnt or Aufruf.hat("selbstlauf") or Aufruf.nimmt_auf() or Aufruf.testlauf():
		zeige_haupt()
	else:
		zeige_warnung()
	if Aufruf.nimmt_auf() and not Aufruf.film():
		await get_tree().create_timer(0.5).timeout
		Aufruf.fotografieren(self)


func _wechsle(neu: Control) -> void:
	if seite and is_instance_valid(seite):
		seite.queue_free()
	seite = neu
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
	Flaechen.setze(logo, Flaechen.Anker.MITTE, 460, 60, 1000, 440)
	s.add_child(logo)
	var l := Liste.new()
	Flaechen.setze(l, Flaechen.Anker.MITTE, 410, 540, 1100, 440)
	var veraltet := Spiel.stand_veraltet()
	var da := not veraltet and Spiel.lies_stand()
	if veraltet:
		l.zeile(Texte.text("menue.alt"))
	if da:
		l.punkt(Texte.text("menue.weiter"), func() -> void: Spiel.lade_stand())
	l.punkt(Texte.text("menue.neu"), _frage_neu if da else Spiel.neues_spiel)
	l.punkt(Texte.text("menue.einstellungen"), _zeige_einstellungen)
	l.punkt(Texte.text("menue.beenden"), func() -> void: get_tree().quit())
	for k in l.get_children():
		k.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	s.add_child(l)
	var v := Flaechen.text(str(ProjectSettings.get_setting("application/config/version")), 22, "maschine")
	Flaechen.setze(v, Flaechen.Anker.UNTEN_RECHTS, 1700, 1030, 200, 40)
	s.add_child(v)
	_wechsle(s)
	l.waehle()


func _frage_neu() -> void:
	_wechsle(Liste.frage(Texte.text("menue.frage_neu"), Spiel.neues_spiel, zeige_haupt))


func _zeige_einstellungen() -> void:
	var e := Einstellungsseite.new()
	e.zu.connect(zeige_haupt)
	_wechsle(e)
