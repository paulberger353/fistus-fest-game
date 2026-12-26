class_name Tripblasen
extends Control
## Im Trip reden Blondie und die Krawatte durcheinander: sie klein und ruhig in Rosa neben dem Messer,
## die Krawatte riesig in Rot an ihrem gewohnten Platz.

const ROSA := Color("#f7a6c8")

var blondie: PanelContainer
var krawatte: PanelContainer
var _blondie_rest := 0.0
var _krawatte_rest := 0.0


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	blondie = Flaechen.blase(26, ROSA, Flaechen.DUNKEL)
	krawatte = Flaechen.blase(40, Flaechen.ROT, Color("#ffe9d8"))
	for b: Control in [blondie, krawatte]:
		b.visible = false
		add_child(b)
	Ereignisse.blondie.connect(func(t: String, dauer: float) -> void:
		_blondie_rest = dauer
		Flaechen.fuelle(blondie, t, 450))
	Ereignisse.krawatte_schreit.connect(func(t: String, dauer: float) -> void:
		_krawatte_rest = dauer
		Flaechen.fuelle(krawatte, t, 720))


func _process(delta: float) -> void:
	if get_tree().paused:
		return
	_blondie_rest -= delta
	_krawatte_rest -= delta
	blondie.visible = _blondie_rest > 0.0
	krawatte.visible = _krawatte_rest > 0.0
	blondie.position = Vector2(size.x / 2.0 + 470.0, size.y - 350.0)
	# Sie schreit so, dass die Blase wackelt
	var wackelt := Vector2(sin(_krawatte_rest * 47.0), cos(_krawatte_rest * 39.0)) * 3.0
	krawatte.position = Vector2(size.x / 2.0 - 96.0 - krawatte.size.x, size.y - 410.0 - krawatte.size.y) + wackelt
	queue_redraw()


func _draw() -> void:
	if blondie.visible:
		_zipfel(blondie.get_rect(), Vector2(size.x / 2.0 + 440.0, size.y - 250.0), ROSA)
	if krawatte.visible:
		_zipfel(krawatte.get_rect(), Vector2(size.x / 2.0 - 190.0, size.y - 370.0), Flaechen.ROT)


func _zipfel(r: Rect2, ziel: Vector2, ton: Color) -> void:
	Sprechblasen.zipfel_auf(self, r, ziel, ton)


func belegt() -> Array[Rect2]:
	var liste: Array[Rect2] = []
	for b: Control in [blondie, krawatte]:
		if b.visible:
			liste.append(b.get_rect().grow(3.0))
	return liste


func leere() -> void:
	_blondie_rest = 0.0
	_krawatte_rest = 0.0
