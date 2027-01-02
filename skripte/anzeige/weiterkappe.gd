class_name Weiterkappe
extends Control
## „Weitermachen" im freien Spiel, solange der Abspann noch aussteht: große pulsierende Kappe unten in der Mitte.
## Gezählt wird nur, wenn nichts in Reichweite liegt, sonst gehört die Taste dem Ding vor ihm.

signal gedrueckt

const BREIT := 620.0
const HOCH := 132.0

var da := false
## Sekunden, die er die Taste schon hält
var haelt := 0.0
var _uhr := 0.0
var _zeigt := 0.0
var _los := false
var _fertig := false


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	Flaechen.setze(self, Flaechen.Anker.UNTEN_MITTE, 960.0 - BREIT / 2.0, 800, BREIT, HOCH)
	pivot_offset = Vector2(BREIT, HOCH) / 2.0
	visible = false


func dauer() -> float:
	return Werte.zahl("zonen", "frei.halten")


## Darf die Taste gerade zählen?
func zaehlt() -> bool:
	var f := Spiel.fistus
	return da and not _fertig and f != null and Spiel.szene == null and not Spiel.laedt and f.kann_steuern() and Spiel.zone.gegner_name().is_empty() \
		and Spiel.zone.rauswurf == null and not Spiel.eigener_zeiger and not is_instance_valid(f.haende.ziel)


func _physics_process(delta: float) -> void:
	# Wer die Taste noch vom Aufheben hält, muss sie erst loslassen
	if not Input.is_action_pressed("benutzen"):
		_los = true
	if zaehlt() and _los and Input.is_action_pressed("benutzen"):
		haelt += delta
		if haelt >= dauer():
			_fertig = true
			gedrueckt.emit()
	else:
		if not zaehlt():
			_los = false
		haelt = maxf(haelt - delta * 3.0, 0.0)


func _process(delta: float) -> void:
	_uhr += delta
	var soll := da and not _fertig and Spiel.szene == null and Spiel.zone != null and Spiel.zone.gegner_name().is_empty() and not Spiel.eigener_zeiger
	_zeigt = move_toward(_zeigt, 1.0 if soll else 0.0, delta * 3.0)
	visible = _zeigt > 0.01
	if not visible:
		return
	modulate.a = _zeigt * (1.0 if zaehlt() else 0.45)
	scale = Vector2.ONE * (1.0 + 0.035 * sin(_uhr * 4.2) + 0.03 * haelt)
	queue_redraw()


func _draw() -> void:
	var wort := Texte.alle("frei.weitermachen")
	var puls := 0.5 + 0.5 * sin(_uhr * 4.2)
	var feld := Rect2(0, 0, BREIT, HOCH)
	draw_style_box(Flaechen.kasten(Color("#1c1026", 0.88), Flaechen.GELB.lerp(Color.WHITE, puls * 0.4), 26, 5), feld)
	# Der Kasten füllt sich, solange er hält
	var anteil := clampf(haelt / dauer(), 0.0, 1.0)
	if anteil > 0.0:
		draw_style_box(Flaechen.kasten(Color(Flaechen.GELB, 0.55), Color(0, 0, 0, 0), 20, 0), Rect2(8, 8, (BREIT - 16) * anteil, HOCH - 16))
	Kappe.zeichne(self, Vector2(34, 27.0), "benutzen", 60.0, Flaechen.GELB, Kappe.Art.HALTEN, _uhr)
	var x := 34.0 + Kappe.breite("benutzen", 60.0) + 28.0
	draw_string(Flaechen.schrift("titel"), Vector2(x, 66), wort[0], HORIZONTAL_ALIGNMENT_LEFT, BREIT - x - 20, 48, Flaechen.HELL)
	draw_string(Flaechen.schrift("blase"), Vector2(x, 104), wort[1], HORIZONTAL_ALIGNMENT_LEFT, BREIT - x - 20, 25, Color("#ffdf94"))
