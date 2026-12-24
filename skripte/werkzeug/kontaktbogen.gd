class_name Kontaktbogen
extends Node
## Kontaktbogen: alles nebeneinander in gleichem Licht und beschriftet, dann Ende. Braucht --foto=PFAD.
##   --bogen=fistus    die vier Stufen, daneben je Stufe der Kopf ohne Hintergrund als PFAD_stufe_1.png bis _4.png
##   --bogen=raucher   jedes andere Modell mit seinem Dateinamen, von vier Seiten und der Kopf von drei
##   --clip=NAME       Haltung aus der Bibliothek der Bewegungen, mit --zeit=SEKUNDEN der Moment darin

const FELD := Vector2i(480, 720)
const KOPF := 1024
const GRUND := Color("#3a3346")

var name_ := ""
var _fenster: SubViewport
var _kamera: Camera3D
var _text: Label3D
var _figur: Figur


static func gibt_es(wer: String) -> bool:
	return wer == "fistus" or ResourceLoader.exists("res://modelle/%s.glb" % wer)


func _ready() -> void:
	_baue()
	var gut := false
	if name_ == "fistus":
		gut = await _fistus()
	else:
		gut = await _modell()
	Materialien.leeren()
	get_tree().quit(0 if gut else 1)


func _baue() -> void:
	_fenster = SubViewport.new()
	_fenster.own_world_3d = true
	_fenster.transparent_bg = true
	_fenster.msaa_3d = Viewport.MSAA_8X
	_fenster.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(_fenster)
	var e := Environment.new()
	e.background_mode = Environment.BG_CLEAR_COLOR
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color("#d8d0e4")
	e.ambient_light_energy = 0.55
	e.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	e.tonemap_white = 3.0
	var w := WorldEnvironment.new()
	w.environment = e
	_fenster.add_child(w)
	for l: Array in [[Vector3(-35, 35, 0), Color("#fff0dc"), 1.5], [Vector3(-10, -60, 0), Color("#c8b4ff"), 0.45]]:
		var licht := DirectionalLight3D.new()
		licht.rotation_degrees = l[0]
		licht.light_color = l[1]
		licht.light_energy = l[2]
		_fenster.add_child(licht)
	_kamera = Camera3D.new()
	_fenster.add_child(_kamera)
	_text = Label3D.new()
	_text.font = Flaechen.schrift("blase")
	_text.font_size = 64
	_text.outline_size = 16
	_text.no_depth_test = true
	_text.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_fenster.add_child(_text)


## Neue Figur mit dem Gesicht zur Kamera
func _stelle(modell: String) -> void:
	if _figur:
		_figur.free()
	_figur = Figur.spielfigur(modell)
	_figur.rotation.y = PI
	_fenster.add_child(_figur)
	var clip := Aufruf.wert("clip")
	_figur.set_process(false)
	_figur.unten.play(Bewegungen.clip(clip if not clip.is_empty() else "stehen"), 0.0)
	_figur.unten.seek(float(Aufruf.wert("zeit")) if not Aufruf.wert("zeit").is_empty() else 0.0, true)
	_figur.unten.pause()


func _knipse(groesse: Vector2i, mitte: Vector3, hoehe: float, grad := 0.0, text := "") -> Image:
	_fenster.size = groesse
	_kamera.fov = 20.0
	var weit := hoehe / 2.0 / tan(deg_to_rad(10.0))
	_kamera.look_at_from_position(mitte + Vector3(0, 0, weit).rotated(Vector3.UP, deg_to_rad(grad)), mitte)
	_text.text = text
	_text.pixel_size = 0.0006 * hoehe
	_text.position = mitte + Vector3.DOWN * hoehe * 0.46
	for i in 4:
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	return _fenster.get_texture().get_image()


func _kopfmitte() -> Vector3:
	return _figur.skelett.global_transform * _figur.skelett.get_bone_global_pose(_figur.skelett.find_bone("Head")).origin + Vector3.UP * 0.13


func _lege(bogen: Image, feld: Image, spalte: int, zeile: int) -> void:
	feld.convert(Image.FORMAT_RGBA8)
	bogen.blend_rect(feld, Rect2i(Vector2i.ZERO, feld.get_size()), Vector2i(spalte * FELD.x, zeile * FELD.y))


func _leer(spalten: int, zeilen: int) -> Image:
	var b := Image.create_empty(FELD.x * spalten, FELD.y * zeilen, false, Image.FORMAT_RGBA8)
	b.fill(GRUND)
	return b


func _fistus() -> bool:
	var bogen := _leer(4, 2)
	var gut := true
	for s in range(1, 5):
		_stelle("fistus")
		Aussehen.wende_an(_figur, s, [])
		_lege(bogen, await _knipse(FELD, Vector3(0, 0.95, 0), 2.2, 0.0, "Stufe %d" % s), s - 1, 0)
		_lege(bogen, await _knipse(FELD, _kopfmitte(), 0.75, 0.0, "Stufe %d" % s), s - 1, 1)
		var kopf := await _knipse(Vector2i(KOPF, KOPF), _kopfmitte(), 0.62, 14.0)
		gut = kopf.save_png("%s_stufe_%d.png" % [Aufruf.wert("foto").trim_suffix(".png"), s]) == OK and gut
	return bogen.save_png(Aufruf.wert("foto")) == OK and gut


func _modell() -> bool:
	var bogen := _leer(4, 2)
	_stelle(name_)
	for i in 4:
		_lege(bogen, await _knipse(FELD, Vector3(0, 0.95, 0), 2.2, [0.0, 40.0, 90.0, 180.0][i], ["vorn", "schräg", "Seite", "hinten"][i]), i, 0)
	for i in 3:
		_lege(bogen, await _knipse(FELD, _kopfmitte(), 0.75, [0.0, 40.0, 90.0][i], name_), i, 1)
	_lege(bogen, await _knipse(FELD, Vector3(0, 0.12, 0.05), 0.85, 25.0, "Füße"), 3, 1)
	return bogen.save_png(Aufruf.wert("foto")) == OK
