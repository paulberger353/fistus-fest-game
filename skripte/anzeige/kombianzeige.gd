class_name Kombianzeige
extends Control
## Der Multiplikator neben den Punkten, ab ×2, darunter ein Balken mit der restlichen Zeit der Kombi.

var _zahl: Label
var _balken: ColorRect


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	Flaechen.setze(self, Flaechen.Anker.OBEN_RECHTS, 1470, 36, 80, 58)
	_zahl = Flaechen.text("", 40, "titel", Flaechen.GELB)
	_zahl.size = Vector2(80, 48)
	add_child(_zahl)
	_balken = ColorRect.new()
	_balken.color = Flaechen.GELB
	_balken.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_balken.position.y = 52
	add_child(_balken)


func _process(_delta: float) -> void:
	var w := Spiel.wertung
	visible = w.multiplikator > 1
	if visible:
		_zahl.text = "×%d" % w.multiplikator
		_balken.size = Vector2(80.0 * w.kombi_rest / Werte.zahl("punkte", "kombi.zeit"), 6)
