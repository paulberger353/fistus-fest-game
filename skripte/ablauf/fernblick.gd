class_name Fernblick
extends Zwischenszene
## Blick durchs Fernglas vom Laufsteg. Danach steht Fistus wieder dort, wo er war.

const DAUER := 6.0


static func zeige(z: Node) -> void:
	if Spiel.szene == null:
		Fernblick.new().starte(z)


func _init() -> void:
	super()
	kennung = "fernblick"
	balken = false


func _spiele() -> void:
	schwarz(1.0)
	zeige_bild("fernglas")
	flaeche.add_child(Maske.new())
	var satz := Texte.text("fernglas.detlef")
	var l := Flaechen.text(satz, 44, "blase")
	Flaechen.setze(l, Flaechen.Anker.MITTE, 260, 860, 1400, 120)
	flaeche.add_child(l)
	Ton.erzaehle("detlef", satz)


func _schritt(_delta: float) -> void:
	if zeit >= DAUER or zeit > 0.6 and Input.is_action_just_pressed("benutzen"):
		ende()


## Zwei schwarze Ränder mit runden Löchern
class Maske extends Control:
	func _ready() -> void:
		set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _draw() -> void:
		var r := size.y * 0.44
		var m := [Vector2(size.x / 2.0 - r * 0.62, size.y / 2.0), Vector2(size.x / 2.0 + r * 0.62, size.y / 2.0)]
		# Alles außerhalb der beiden Kreise, Zeile für Zeile
		var schritt := 3.0
		var y := 0.0
		while y < size.y:
			var h: float = absf(y + schritt / 2.0 - size.y / 2.0)
			if h >= r:
				draw_rect(Rect2(0, y, size.x, schritt), Color.BLACK)
			else:
				var b := sqrt(r * r - h * h)
				draw_rect(Rect2(0, y, m[0].x - b, schritt), Color.BLACK)
				draw_rect(Rect2(m[1].x + b, y, size.x - m[1].x - b, schritt), Color.BLACK)
				var innen: float = (m[1].x - b) - (m[0].x + b)
				if innen > 0.0:
					draw_rect(Rect2(m[0].x + b, y, innen, schritt), Color.BLACK)
			y += schritt
