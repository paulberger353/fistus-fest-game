class_name Lachzeichen
extends Sprite3D
## Das Zeichen über allen, die Fistus wegen seines Lieds ausgelacht haben. Wer es trägt, bringt beim Umhauen extra Punkte.

const NAME := "Lachzeichen"
const GROSS := 0.25
const GELB := Color("#fdce64")

var _alter := 0.0
var _unten := 0.0


## Hängt es an, falls die Figur noch keins hat
static func gib(wer: Kaempfer) -> void:
	if traegt(wer):
		return
	var z := Lachzeichen.new()
	z.name = NAME
	wer.add_child(z)
	Spiel.stand.zaehle("auslacher")


static func traegt(wer: Kaempfer) -> bool:
	return wer.has_node(NAME)


func _ready() -> void:
	texture = load("res://bilder/lachen.png")
	pixel_size = GROSS / texture.get_height()
	billboard = BaseMaterial3D.BILLBOARD_ENABLED
	shaded = false
	visibility_range_end = 20.0
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var wer: Kaempfer = get_parent()
	_unten = 1.8 * wer.figur.scale.y + 0.1 if wer.figur else wer.kopf().y - wer.global_position.y
	if wer.figur and wer.figur.schild:
		_unten = maxf(_unten, wer.figur.schild.position.y * wer.figur.scale.y + 0.12)
	scale = Vector3.ONE * 0.001
	Ereignisse.liegt.connect(_bei_liegt)


func _process(delta: float) -> void:
	_alter += delta
	# Springt auf 30 cm auf und federt auf 25 cm zurück
	var g := 1.2 * _alter / 0.2 if _alter < 0.2 else maxf(1.2 - 0.2 * (_alter - 0.2) / 0.1, 1.0)
	scale = Vector3.ONE * maxf(g, 0.001)
	position = Vector3.UP * (_unten + GROSS / 2.0 + sin(_alter * TAU) * 0.02)
	var k := get_viewport().get_camera_3d()
	if k == null or Spiel.zone == null or Spiel.zone.anzeige == null:
		return
	# Neben einer Sprechblase, nicht dahinter
	var breit := Spiel.zone.anzeige.blasen.breite_bei(get_parent())
	if breit > 0.0:
		var je_pixel := 2.0 * k.global_position.distance_to(global_position) * tan(deg_to_rad(k.fov) / 2.0) / 1080.0
		global_position -= k.global_basis.x * ((breit / 2.0 + 10.0) * je_pixel + GROSS / 2.0)


func _bei_liegt(wer: Kaempfer, _tot: bool, durch_fistus: bool) -> void:
	if wer != get_parent():
		return
	Ereignisse.liegt.disconnect(_bei_liegt)
	_zerspringe()
	name = "Weg"
	queue_free()
	if durch_fistus:
		Spiel.stand.zaehle("geraecht")
		Ereignisse.schandtat.emit("auslacher", wer.global_position, wer)


func _zerspringe() -> void:
	var p := CPUParticles3D.new()
	p.one_shot = true
	p.explosiveness = 1.0
	p.amount = 6
	p.lifetime = 0.9
	p.direction = Vector3.UP
	p.spread = 90.0
	p.initial_velocity_min = 1.2
	p.initial_velocity_max = 2.4
	p.angular_velocity_min = -400.0
	p.angular_velocity_max = 400.0
	var m := PrismMesh.new()
	m.size = Vector3(0.12, 0.11, 0.01)
	m.material = Bau.farbe(GELB, 1.0)
	p.mesh = m
	Spiel.zone.add_child(p)
	p.global_position = global_position
	p.finished.connect(p.queue_free)
	p.emitting = true
