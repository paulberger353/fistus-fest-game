class_name Dreierwahl
extends PanelContainer
## Kleine Auswahl für Udo: ein Titel und drei Zeilen auf den Antworttasten. Das Spiel läuft dabei weiter. Zu ist sie nach der
## Wahl, mit dem zweiten Benutzen, wenn Fistus weggeht, getroffen wird oder die Zeit um ist.

const BREITE := 500.0
const GRAU := Color("#9a8f98")

## Nr. 0 bis 2, Zeilen mit Grund in gesperrt gehen gerade nicht
var gesperrt := {}
var _wer: Node3D
var _dann: Callable
var _rest := 0.0
var _leben := 0.0
static var _offene: WeakRef = weakref(null)


static func offene() -> Dreierwahl:
	var d: Dreierwahl = _offene.get_ref()
	return d if d and not d.is_queued_for_deletion() else null


static func frage(titel: String, zeilen: Array, gesperrt_: Dictionary, wer: Node3D, dann: Callable) -> Dreierwahl:
	if offene():
		offene().queue_free()
	var d := Dreierwahl.new()
	d.gesperrt = gesperrt_
	d._wer = wer
	d._dann = dann
	d._baue(titel, zeilen)
	_offene = weakref(d)
	Spiel.zone.anzeige.hilfen.nimm_auf(d)
	return d


func _baue(titel: String, zeilen: Array) -> void:
	name = "Dreierwahl"
	process_mode = Node.PROCESS_MODE_PAUSABLE
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_rest = Werte.zahl("zonen", "tarnung.wahl")
	_leben = Spiel.koerper.leben
	var rand := Flaechen.kasten(Color("#1a1020", 0.86), Flaechen.GELB, 12, 3)
	rand.content_margin_left = 26
	rand.content_margin_right = 26
	add_theme_stylebox_override("panel", rand)
	var v := VBoxContainer.new()
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_theme_constant_override("separation", 4)
	add_child(v)
	v.add_child(Flaechen.text(titel, 28, "titel", Flaechen.GELB))
	for i in zeilen.size():
		var text := "{taste:%s}  %s" % [Pruefung.ANTWORTEN[i], zeilen[i]]
		if gesperrt.has(i):
			text += " (%s)" % gesperrt[i]
		var l := Flaechen.text("", 26, "blase", GRAU if gesperrt.has(i) else Flaechen.HELL)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		l.custom_minimum_size = Vector2(BREITE - 52.0, 42)
		l.schreibe(text)
		v.add_child(l)
	# Rechts der Mitte, links redet die Krawatte, unten stehen Porträt und Hand
	Flaechen.setze(self, Flaechen.Anker.UNTEN_MITTE, 1124, 592, BREITE, 196)


func _physics_process(delta: float) -> void:
	var f := Spiel.fistus
	_rest -= delta
	if f == null or Spiel.szene != null or not is_instance_valid(_wer) or not Tarnung.gilt() or not f.kann_steuern():
		queue_free()
		return
	# Mit jedem Schlag, den er einsteckt, vergeht ihm das Kommandieren
	if _rest <= 0.0 or Spiel.koerper.leben < _leben - 0.5 or _wer is Kaempfer and _wer.liegt or _weg(f) > Werte.zahl("zonen", "tarnung.befehl_weit"):
		queue_free()
		return
	_leben = Spiel.koerper.leben
	for i in 3:
		if Input.is_action_just_pressed(Pruefung.ANTWORTEN[i]) and not gesperrt.has(i):
			waehle(i)
			return
	if Input.is_action_just_pressed("benutzen") and _rest < Werte.zahl("zonen", "tarnung.wahl") - 0.15:
		queue_free()


func _weg(f: Fistus) -> float:
	return Kaempfer.weit(_wer.global_position, f.global_position)


func waehle(nr: int) -> void:
	queue_free()
	Ton.spiele("menue_wahl")
	_dann.call(nr)
