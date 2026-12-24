class_name Pausenmenue
extends CanvasLayer
## Hält das Spiel an. In einer Szene geht nur Weiterspielen, damit ihr Ergebnis nie verloren geht.

var seite: Control
var _stand_vorher := false


func _init() -> void:
	layer = 12
	process_mode = Node.PROCESS_MODE_ALWAYS


func _ready() -> void:
	_stand_vorher = get_tree().paused
	get_tree().paused = true
	if Spiel.szene:
		Spiel.szene.process_mode = Node.PROCESS_MODE_DISABLED
	var h := ColorRect.new()
	h.color = Color("#140a24", 0.66)
	h.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(h)
	zeige_haupt()


func _wechsle(neu: Control) -> void:
	if seite and is_instance_valid(seite):
		seite.queue_free()
	seite = neu
	add_child(neu)


func zeige_haupt() -> void:
	var l := Liste.new()
	l.add_child(_kopf())
	l.punkt(Texte.text("menue.weiter"), schliesse)
	var party: Party = Spiel.zone.get("party") if Spiel.laeuft() else null
	if party and Spiel.gesehen(Party.KENNUNG):
		l.punkt(Texte.text("menue.ueberspringen"), func() -> void:
			schliesse()
			party.rest = 0.0)
	l.punkt(Texte.text("menue.einstellungen"), func() -> void:
		var e := Einstellungsseite.new()
		e.zu.connect(zeige_haupt)
		_wechsle(e))
	if Spiel.szene == null:
		l.punkt(Texte.text("menue.zone_neu"), func() -> void: _wechsle(Liste.frage(Texte.text("menue.frage_zone"), func() -> void:
			schliesse()
			Spiel.lade_stand(), zeige_haupt)))
		l.punkt(Texte.text("menue.aufgeben"), func() -> void: _wechsle(Liste.frage(Texte.text("menue.frage_aufgeben"), func() -> void:
			schliesse()
			Spiel.ins_menue(), zeige_haupt)))
	_wechsle(l.mitte())
	l.waehle()


## Logo und darunter, was gerade zu tun ist
func _kopf() -> Control:
	var k := VBoxContainer.new()
	k.add_theme_constant_override("separation", 6)
	var logo := TextureRect.new()
	logo.texture = load("res://bilder/logo.png")
	logo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	logo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	logo.custom_minimum_size = Vector2(620, 270)
	k.add_child(logo)
	return k


func _unhandled_input(e: InputEvent) -> void:
	if e.is_action_pressed("pause"):
		get_viewport().set_input_as_handled()
		Ton.spiele("menue_zurueck", null, "trinken", "Geraeusche")
		schliesse()


func schliesse() -> void:
	if Spiel.pause != self:
		return
	Spiel.pause = null
	if Spiel.szene:
		Spiel.szene.process_mode = Node.PROCESS_MODE_ALWAYS
	get_tree().paused = _stand_vorher
	Spiel.fange_maus()
	queue_free()
