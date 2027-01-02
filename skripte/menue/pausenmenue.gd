class_name Pausenmenue
extends CanvasLayer
## Hält das Spiel an. Links die Liste, rechts sein Bierdeckel mit Ziel, Punkten und allem, was er gelernt hat.
## Dahinter steht nur die Zone, ohne Hände und Anzeigen. In einer Szene geht nur Weiterspielen, damit ihr Ergebnis nie verloren geht.

var seite: Control
var _stand_vorher := false
var _versteckt: Array = []


func _init() -> void:
	layer = 12
	process_mode = Node.PROCESS_MODE_ALWAYS


func _ready() -> void:
	_stand_vorher = get_tree().paused
	get_tree().paused = true
	if Spiel.szene:
		Spiel.szene.process_mode = Node.PROCESS_MODE_DISABLED
	var h := ColorRect.new()
	h.color = Color("#140a24", 0.72)
	h.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(h)
	_verstecke()
	zeige_haupt()


## Hände, Krawatte und Anzeigen verschwinden, bis es weitergeht
func _verstecke() -> void:
	if Spiel.fistus and is_instance_valid(Spiel.fistus.figur) and Spiel.szene == null:
		_versteckt.append(Spiel.fistus.figur)
		for k in Spiel.fistus.kamera.get_children():
			if k is Node3D and k is not Light3D:
				_versteckt.append(k)
	if Spiel.laeuft() and Spiel.zone.get("anzeige"):
		_versteckt.append(Spiel.zone.anzeige)
	_versteckt = _versteckt.filter(func(n: Node) -> bool: return n.visible)
	for n: Node in _versteckt:
		n.visible = false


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
	if party and party.fahrt < 0.0 and Spiel.szene == null:
		l.punkt(Texte.text("menue.ueberspringen"), func() -> void:
			schliesse()
			party.ueberspringe())
	l.punkt(Texte.text("menue.einstellungen"), func() -> void:
		var e := Einstellungsseite.new()
		e.zu.connect(zeige_haupt)
		_wechsle(e))
	if Spiel.szene == null:
		# Im freien Spiel gibt es nichts, wohin man zurückwollte
		if not Spiel.ist_frei():
			l.punkt(Texte.text("menue.zone_neu"), func() -> void: _wechsle(Liste.frage(Texte.text("menue.frage_zone"), func() -> void:
				schliesse()
				Spiel.lade_stand(), zeige_haupt)))
		l.punkt(Texte.text("menue.aufgeben"), func() -> void: _wechsle(Liste.frage(Texte.text("menue.frage_aufgeben_frei" if Spiel.ist_frei() else "menue.frage_aufgeben"), func() -> void:
			schliesse()
			Spiel.ins_menue(), zeige_haupt)))
	for k in l.get_children():
		k.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	if not Spiel.laeuft():
		_wechsle(l.mitte())
		l.waehle()
		return
	var s := Control.new()
	s.set_anchors_preset(Control.PRESET_FULL_RECT)
	Flaechen.setze(l, Flaechen.Anker.MITTE, 130, 60, 760, 960)
	s.add_child(l)
	var zettel := Pausenzettel.new()
	Flaechen.setze(zettel, Flaechen.Anker.MITTE, 990, 130, 800, 820)
	s.add_child(zettel)
	_wechsle(s)
	l.waehle()


## Logo und darunter, was gerade zu tun ist
func _kopf() -> Control:
	var k := VBoxContainer.new()
	k.add_theme_constant_override("separation", 6)
	var logo := TextureRect.new()
	logo.texture = load("res://bilder/logo.png")
	logo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	logo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	logo.custom_minimum_size = Vector2(700, 300)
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
	for n: Variant in _versteckt:
		if is_instance_valid(n):
			n.visible = true
	if Spiel.szene:
		Spiel.szene.process_mode = Node.PROCESS_MODE_ALWAYS
	get_tree().paused = _stand_vorher
	Spiel.fange_maus()
	queue_free()
