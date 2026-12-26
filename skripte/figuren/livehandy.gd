class_name Livehandy
extends Node3D
## Vivis Handy mit Ringlicht am Stab. Es streamt, auch wenn es am Boden liegt, und zeigt, wie viele zuschauen.

var gehalten := true
var zuschauer := 0.0

var _tempo := Vector3.ZERO
var _dreh := 0.0
var _fliegt := false
var _schild: Label3D
var _licht: OmniLight3D
var _gezeigt := -1


func _ready() -> void:
	zuschauer = Werte.zahl("figuren", "vivi.zuschauer")
	add_child(Einrichtung.hole("livehandy", 6, _baue, false, 30.0))
	_licht = OmniLight3D.new()
	_licht.position = Vector3(0, 0.55, -0.2)
	_licht.light_color = Color("#fff0d8")
	_licht.light_energy = 0.9
	_licht.omni_range = 2.6
	_licht.distance_fade_enabled = true
	_licht.distance_fade_begin = 14.0
	_licht.distance_fade_length = 4.0
	add_child(_licht)
	_schild = Label3D.new()
	_schild.font = Flaechen.schrift("maschine")
	_schild.font_size = 40
	_schild.pixel_size = 0.0021
	_schild.outline_size = 12
	_schild.modulate = Color("#ff5a5a")
	_schild.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_schild.position.y = 0.8
	_schild.visibility_range_end = 14.0
	add_child(_schild)


## Stab nach oben, der Ring schaut nach −z, der Ursprung ist die Griffstelle
static func _baue(k: Kulisse) -> void:
	k.rohr(Vector3(0, -0.12, 0), Vector3(0, 0.1, 0), 0.016, Color("#1c1c24"), 7)
	k.rohr(Vector3(0, 0.1, 0), Vector3(0, 0.42, 0), 0.007, Color("#b8bcc8"), 6)
	k.quader(Vector3(0, 0.47, 0.0), Vector3(0.085, 0.165, 0.012), Color("#1a1a22"), 0.004)
	var ecken := 18
	for i in ecken:
		var a := TAU * i / ecken
		var b := TAU * (i + 1) / ecken
		var m := Vector3(0, 0.55, -0.004)
		k.stoff = "hell"
		k.rohr(m + Vector3(cos(a), sin(a), 0) * 0.13, m + Vector3(cos(b), sin(b), 0) * 0.13, 0.013, Color("#fff6e8"), 5)
		k.stoff = "matt"
		k.rohr(m + Vector3(cos(a) * 0.13, sin(a) * 0.13, 0.011), m + Vector3(cos(b) * 0.13, sin(b) * 0.13, 0.011), 0.013, Color("#ff5fb0"), 5)
	k.stoff = "hell"
	k.quader(Vector3(0, 0.482, 0.007), Vector3(0.072, 0.142, 0.002), Color("#6ad0ff"))
	k.quader(Vector3(0.0, 0.6, 0.0085), Vector3(0.03, 0.012, 0.002), Color("#ff4040"))
	k.stoff = "matt"


func _process(delta: float) -> void:
	if _fliegt:
		_tempo.y -= Kaempfer.SCHWERKRAFT * delta
		var strahl := PhysicsRayQueryParameters3D.create(global_position + Vector3.UP * 0.2, global_position + _tempo * delta + Vector3.DOWN * 0.03, Kaempfer.EBENE_WELT)
		var stoss := get_world_3d().direct_space_state.intersect_ray(strahl)
		global_position += _tempo * delta
		rotate_object_local(Vector3.RIGHT, _dreh * delta)
		if not stoss.is_empty():
			if stoss.normal.y > 0.6:
				_lande(stoss.position)
			else:
				_tempo = Vector3(0, minf(_tempo.y, 0.0), 0)
				global_position = stoss.position + stoss.normal * 0.1
		elif global_position.y < -5.0:
			_lande(Vector3(global_position.x, 0, global_position.z))
	elif not gehalten:
		zaehle(Werte.zahl("figuren", "vivi.zuschauer_liegt") * delta)
	if int(zuschauer) != _gezeigt:
		_gezeigt = int(zuschauer)
		_schild.text = Texte.text("vivi.zuschauer") % _mit_punkt(_gezeigt)


static func _mit_punkt(zahl: int) -> String:
	return str(zahl) if zahl < 1000 else "%d.%03d" % [zahl / 1000, zahl % 1000]


## Anteil 0,15 heißt 15 % mehr
func zaehle(anteil: float) -> void:
	zuschauer = minf(zuschauer * (1.0 + anteil), Werte.zahl("figuren", "vivi.zuschauer_grenze"))


## Aus der Hand geschlagen: Es fliegt im Bogen und bleibt in der Zone, auch wenn Vivi weg ist.
func fliege(wohin: Node, richtung: Vector3) -> void:
	if not gehalten:
		return
	gehalten = false
	_fliegt = true
	_dreh = 11.0
	richtung.y = 0
	_tempo = richtung.normalized() * 2.4 + Vector3.UP * 3.2
	reparent(wohin)


func liegt_schon() -> bool:
	return not gehalten and not _fliegt


## Bleibt mit dem Ring nach oben schräg an der Stabkante liegen
func _lande(ort: Vector3) -> void:
	_fliegt = false
	global_position = ort + Vector3.UP * 0.03
	global_rotation = Vector3(PI / 2.0 - 0.12, global_rotation.y, 0)
	_schild.top_level = true
	_schild.global_position = ort + Vector3.UP * 0.55
	_licht.top_level = true
	_licht.global_position = ort + Vector3.UP * 0.35
	Ton.spiele("handy_faellt", global_position)
