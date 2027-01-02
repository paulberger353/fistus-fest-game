class_name Schaum
extends Control
## Schäumt das Bierglas über, steht groß unter dem Fadenkreuz, was ihn rettet: die Taste, dazu ein Balken mit dem Rest der Zeit.
## Den Schaum selbst malt die Statusanzeige.

const FELD := Rect2(630, 566, 660, 168)
const BALKEN := Rect2(22, 126, 616, 24)
const GIFT := Color("#b8e23a")

var _uhr := 0.0
var _feld: Control
var _gross: Label
var _taste: Tastentext


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	visible = false


func _ready() -> void:
	_feld = Control.new()
	_feld.mouse_filter = Control.MOUSE_FILTER_IGNORE
	Flaechen.setze(_feld, Flaechen.Anker.UNTEN_MITTE, FELD.position.x, FELD.position.y, FELD.size.x, FELD.size.y)
	add_child(_feld)
	_gross = Flaechen.text(Texte.text("anzeige.ueberdosis"), 52, "titel", GIFT)
	_gross.position = Vector2(0, 6)
	_gross.size = Vector2(FELD.size.x, 62)
	_feld.add_child(_gross)
	_taste = Flaechen.text("", 34, "blase")
	_taste.position = Vector2(0, 70)
	_taste.size = Vector2(FELD.size.x, 46)
	_taste.pocht = true
	_feld.add_child(_taste)
	_feld.draw.connect(_male)


## 1, wenn es gerade anfängt, 0, wenn er umkippt
static func rest() -> float:
	return clampf(1.0 - Spiel.koerper.schaum / Werte.zahl("fistus", "filmriss.schaum"), 0.0, 1.0)


func _process(delta: float) -> void:
	var f := Spiel.fistus
	# Wer schon würgt oder getragen wird, braucht die Taste nicht mehr
	visible = Spiel.koerper.schaeumt and is_instance_valid(f) and not f.gehalten and not f.rausch.kotzt()
	if not visible:
		return
	_uhr += delta
	_taste.schreibe("{taste:hals}  " + Texte.text("anzeige.kotzen"))
	# Je knapper, desto schneller pocht es
	var poch := absf(sin(_uhr * lerpf(9.0, 4.0, rest())))
	_gross.pivot_offset = _gross.size / 2.0
	_gross.scale = Vector2.ONE * (1.0 + poch * 0.07)
	_taste.modulate = Color.WHITE.lerp(Flaechen.GELB, poch)
	_feld.queue_redraw()
	queue_redraw()


## Giftgrüner Rand ums ganze Bild
func _draw() -> void:
	var dick := lerpf(26.0, 12.0, rest())
	draw_rect(Rect2(Vector2.ZERO, size).grow(-dick / 2.0), Color(GIFT, 0.25 + 0.35 * absf(sin(_uhr * 4.0))), false, dick)


func _male() -> void:
	_feld.draw_style_box(Flaechen.kasten(Color(Flaechen.DUNKEL, 0.88), GIFT, 16, 5), Rect2(Vector2.ZERO, FELD.size))
	_feld.draw_style_box(Flaechen.kasten(Color("#0d0812"), Flaechen.DUNKEL, 8, 3), BALKEN)
	var r := rest()
	if r > 0.0:
		var ton := Flaechen.ROT.lerp(GIFT, smoothstep(0.15, 0.6, r))
		_feld.draw_style_box(Flaechen.kasten(ton, ton.lightened(0.25), 6, 2), Rect2(BALKEN.position + Vector2(3, 3), Vector2(maxf((BALKEN.size.x - 6.0) * r, 14.0), BALKEN.size.y - 6.0)))
