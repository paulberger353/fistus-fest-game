class_name Tastenprobe
extends CanvasLayer
## Alle Kappen auf einem Blatt: jede Aktion, jede Maustaste, die drei Arten zu drücken und mehrere Schriftgrößen.

const MAUS := [MOUSE_BUTTON_LEFT, MOUSE_BUTTON_RIGHT, MOUSE_BUTTON_MIDDLE, MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN, MOUSE_BUTTON_XBUTTON1, MOUSE_BUTTON_XBUTTON2]


func _ready() -> void:
	layer = 50
	var grund := ColorRect.new()
	grund.color = Color("#2a1638")
	grund.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(grund)
	var y := 24.0
	var aktionen := Belegung.STANDARD.keys()
	for i in aktionen.size():
		_satz("{taste:%s} %s" % [aktionen[i], Texte.text("aktion." + aktionen[i])], 26, Vector2(30 + i % 5 * 375, y + i / 5 * 44), 370)
	y += (aktionen.size() + 4) / 5 * 44 + 24
	for i in MAUS.size():
		var m := Mausprobe.new()
		m.taste = MAUS[i]
		m.position = Vector2(40 + i * 120, y)
		add_child(m)
	_satz("{taste:umsehen} {taste:=F1} {taste:=Esc}", 60, Vector2(900, y), 700)
	y += 120
	_satz("Tippen {taste:benutzen}, halten {taste:benutzen:halten}, schnell drücken {taste:hals:schnell}", 40, Vector2(30, y), 1860)
	y += 80
	for g: int in [18, 24, 34, 48]:
		_satz(Texte.text("tafel.5"), g, Vector2(30, y), 1860)
		y += g * 1.7
	_satz(Texte.text("tafel.1"), 34, Vector2(30, y), 520)
	_satz(Texte.text("tafel.4"), 34, Vector2(620, y), 520)
	_satz(Texte.text("szene.ueberspringen"), 48, Vector2(1220, y), 660)


func _satz(t: String, gross: int, ort: Vector2, breit: float) -> void:
	var l := Flaechen.text(t, gross)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	l.position = ort
	l.size = Vector2(breit, 0)
	add_child(l)


## Zeichnet eine Maustaste, die gerade keiner Aktion gehört
class Mausprobe extends Control:
	var taste := 0

	func _draw() -> void:
		Kappe._zeichne_maus(self, Rect2(0, 0, 80, 90), taste, Flaechen.HELL, 0.0)
