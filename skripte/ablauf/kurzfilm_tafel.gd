class_name KurzfilmTafel
extends Control
## Standbild am Ende eines Kurzfilms: SKILL FREIGESCHALTET, Name, Tastenkappe und ein Satz auf einem schrägen Band.
## Auch die Messer-Szene endet damit.

const DAUER := 1.5
const TASTE_MESSER := "zustechen"

var angriff := ""
## Seit dem Beginn des Standbilds, vorher unter null
var zeit := -1.0


static func neu(angriff_: String) -> KurzfilmTafel:
	var t := KurzfilmTafel.new()
	t.angriff = angriff_
	t.name = "KurzfilmTafel"
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	t.set_anchors_preset(Control.PRESET_FULL_RECT)
	t.visible = false
	return t


func _ready() -> void:
	var taste: String = Freischaltung.TASTE.get(angriff, TASTE_MESSER)
	for p: Array in [[Texte.text("angriff.idee"), 44, "blase", Flaechen.HELL, 654, 56], [Texte.text("angriff." + angriff), 118, "titel", Flaechen.GELB, 702, 136],
			["{taste:%s}" % taste, 58, "blase", Flaechen.HELL, 842, 74], [Texte.text("angriff.%s.satz" % angriff), 34, "blase", Flaechen.HELL, 920, 50]]:
		var l := Flaechen.text(p[0], p[1], p[2], p[3])
		Flaechen.setze(l, Flaechen.Anker.UNTEN_MITTE, 110, p[4], 1700, p[5])
		add_child(l)


## Knallt herein und steht dann. t: Sekunden seit dem Beginn
func zeige(t: float) -> void:
	if zeit < 0.0:
		visible = true
		Ton.spiele("titel_knallt")
		Ton.spiele("thron_fanfare")
	zeit = maxf(t, 0.0)
	var da := smoothstep(0.02, 0.16, zeit)
	for l: Control in get_children():
		l.modulate.a = da
		l.pivot_offset = l.size / 2.0
		l.scale = Vector2.ONE * lerpf(1.7, 1.0, da)
	queue_redraw()


func _draw() -> void:
	var b := size.x
	var h := size.y
	var da := smoothstep(0.0, 0.12, zeit)
	var weit := b * da
	draw_colored_polygon(_band(0.0, weit, h * 0.605, h * 0.925, h * 0.035), Color(0.055, 0.035, 0.045, 0.90))
	for y: float in [0.597, 0.919]:
		draw_colored_polygon(_band(b - weit, b, h * y, h * (y + 0.012), h * 0.035), Flaechen.GELB)
	var blitz := 1.0 - smoothstep(0.0, 0.18, zeit)
	if blitz > 0.0:
		draw_rect(Rect2(Vector2.ZERO, size), Color(1.0, 0.97, 0.88, blitz * 0.85))


## Streifen von links nach rechts, der rechts um schraeg höher liegt
static func _band(von: float, bis: float, oben: float, unten: float, schraeg: float) -> PackedVector2Array:
	var a := schraeg * 0.5
	return PackedVector2Array([Vector2(von, oben + a), Vector2(maxf(bis, von + 1.0), oben - a), Vector2(maxf(bis, von + 1.0), unten - a), Vector2(von, unten + a)])
