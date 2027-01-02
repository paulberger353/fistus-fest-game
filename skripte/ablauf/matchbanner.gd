class_name Matchbanner
extends Zwischenszene
## Einem der vier Bosse reicht es im freien Spiel: Ein Banner quer übers Bild fragt, ob geschlagen oder gefeiert wird.
## Zwei Gesichter, zwei Felder, Maus oder A und B. Das Spiel ruht so lange.
## Weil A auch Laufen und B auch Kopfnuss ist, zählt eine Eingabe erst nach 0,5 s und wenn vorher alles losgelassen wurde.

const FRUEHESTENS := 0.5
## So lange sieht man die Faust noch zuschlagen oder den Daumen, bevor es weitergeht
const NACHSATZ := 0.45
const HEREIN := 0.28
const FELD_A := Rect2(250, 830, 640, 150)
const FELD_B := Rect2(1030, 830, 640, 150)
const TASTEN := [MOUSE_BUTTON_LEFT, MOUSE_BUTTON_RIGHT]

## Leer, "a" oder "b"
var wahl := ""
var faust: Faustzeiger
var _wer: Array[String] = []
var _bild: Banner
var _los := false
var _seit_wahl := 0.0
## Was die Tastatur gerade meint, solange die Maus stillsteht
var _ueber := ""
static var _tester := 0


static func neu(wer: Array[String]) -> Matchbanner:
	var m := Matchbanner.new()
	m._wer = wer
	return m


func _init() -> void:
	super()
	kennung = "match"
	balken = false


func darf_ueberspringen() -> bool:
	return false


func _spiele() -> void:
	Spiel.eigener_zeiger = true
	_bild = Banner.new()
	_bild.wer = _wer
	_bild.set_anchors_preset(Control.PRESET_FULL_RECT)
	_bild.mouse_filter = Control.MOUSE_FILTER_IGNORE
	flaeche.add_child(_bild)
	faust = Faustzeiger.new()
	flaeche.add_child(faust)
	if DisplayServer.get_name() != "headless":
		flaeche.get_viewport().warp_mouse(flaeche.get_viewport().get_screen_transform() * (Vector2(960, 700) * _bild.massstab() + _bild.versatz()))
	Ton.spiele("titel_knallt")
	Ton.spiele("trommelwirbel_hall")


## Das Feld unter dem Zeiger
func feld_bei(ort: Vector2) -> String:
	var o := (ort - _bild.versatz()) / _bild.massstab()
	return "a" if FELD_A.has_point(o) else "b" if FELD_B.has_point(o) else ""


func zaehlt() -> bool:
	return _los and zeit >= FRUEHESTENS and wahl.is_empty() and not Spiel.ist_pause()


func _haelt_etwas() -> bool:
	if Input.is_physical_key_pressed(KEY_A) or Input.is_physical_key_pressed(KEY_B) or Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_B):
		return true
	for t: MouseButton in TASTEN:
		if Input.is_mouse_button_pressed(t):
			return true
	for aktion: String in Belegung.STANDARD:
		if Input.is_action_pressed(aktion):
			return true
	return false


func _schritt(delta: float) -> void:
	if not _haelt_etwas():
		_los = true
	_bild.zeit = zeit
	if wahl.is_empty():
		var hier := feld_bei(faust.get_local_mouse_position()) if not faust.folgt.is_finite() else feld_bei(faust.folgt)
		if hier != _ueber:
			_ueber = hier
			if not hier.is_empty():
				Ton.spiele("menue_wahl")
		_bild.ueber = _ueber
		faust.lage = {"a": Faustzeiger.Lage.AUSHOLEN, "b": Faustzeiger.Lage.DAUMEN}.get(_ueber, Faustzeiger.Lage.RUHE)
		return
	_seit_wahl += delta
	_bild.gewaehlt = _seit_wahl
	if _seit_wahl >= NACHSATZ:
		ende()


func waehle(was: String) -> void:
	wahl = was
	_ueber = was
	_bild.ueber = was
	faust.folgt = (FELD_A if was == "a" else FELD_B).get_center() * _bild.massstab() + _bild.versatz()
	faust.lage = Faustzeiger.Lage.AUSHOLEN if was == "a" else Faustzeiger.Lage.DAUMEN
	faust.schlage_zu()
	Ton.spiele("schlag_schwer" if was == "a" else "flasche_abgestellt")


func _input(e: InputEvent) -> void:
	if beendet or not zaehlt() or not e.is_pressed() or e.is_echo():
		return
	var was := ""
	if e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT:
		was = feld_bei(faust.get_local_mouse_position())
	elif e is InputEventKey:
		var k: Key = e.keycode if e.keycode != KEY_NONE else e.physical_keycode
		was = "a" if k == KEY_A else "b" if k == KEY_B else ""
	if was.is_empty():
		return
	get_viewport().set_input_as_handled()
	waehle(was)


func _ergebnis() -> void:
	Spiel.eigener_zeiger = false


## Der Testspieler nimmt abwechselnd beides
func naechstes_ziel() -> Dictionary:
	if not zaehlt():
		return {}
	_tester += 1
	return {"name": "Match-Banner %d" % _tester, "taste": "links" if _tester % 2 else "kopfnuss"}


## Das Band mit beiden Gesichtern, Namen und den zwei Feldern. Gezeichnet wird in 1920 mal 1080 und dann eingepasst.
class Banner extends Control:
	const ROT := Color("#d4213d")
	const ROT_TIEF := Color("#6d0f2c")
	const BLAU := Color("#1f86c4")
	const BLAU_TIEF := Color("#123765")
	const TINTE := Color("#1a0d18")

	var wer: Array[String] = []
	var zeit := 0.0
	var ueber := ""
	var gewaehlt := -1.0
	var _links: Gesicht
	var _rechts: Gesicht
	var _spruch := ""
	var _von_ihm := ""
	var _vorn: Control
	## Worauf gerade gezeichnet wird: hinter oder vor den Gesichtern
	var _auf: CanvasItem = self

	func _ready() -> void:
		_spruch = Texte.zufall("match.fistus")
		_von_ihm = Texte.zufall("match." + wer[0])
		_links = Gesicht.new()
		_links.leute = ["fistus"]
		add_child(_links)
		_rechts = Gesicht.new()
		_rechts.leute = wer
		add_child(_rechts)
		# Namen und Felder liegen über den Gesichtern
		_vorn = Control.new()
		_vorn.set_anchors_preset(Control.PRESET_FULL_RECT)
		_vorn.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_vorn.draw.connect(_male_vorn)
		add_child(_vorn)

	func massstab() -> float:
		var s := get_viewport_rect().size
		return minf(s.x / 1920.0, s.y / 1080.0)

	func versatz() -> Vector2:
		return (get_viewport_rect().size - Vector2(1920, 1080) * massstab()) / 2.0

	func _process(_delta: float) -> void:
		queue_redraw()
		_vorn.queue_redraw()

	func _schrift(text: String, ort: Vector2, gross: int, ton: Color, breit: float, seite := HORIZONTAL_ALIGNMENT_CENTER, art := "titel") -> void:
		var s := Flaechen.schrift(art)
		while gross > 20 and s.get_string_size(text, seite, -1, gross).x > breit:
			gross -= 4
		_auf.draw_string_outline(s, ort, text, seite, breit, gross, maxi(gross / 5, 8), TINTE)
		_auf.draw_string(s, ort, text, seite, breit, gross, ton)

	func _draw() -> void:
		var m := massstab()
		var auf := versatz()
		var bild := get_viewport_rect().size
		draw_rect(Rect2(Vector2.ZERO, bild), Color(0.04, 0.01, 0.06, 0.62 * minf(zeit / 0.2, 1.0)))
		var herein := 1.0 - pow(1.0 - clampf(zeit / Matchbanner.HEREIN, 0.0, 1.0), 3.0)
		# Der Aufprall in der Mitte schüttelt alles kurz durch
		var ruck := Vector2(sin(zeit * 90.0), cos(zeit * 77.0)) * 16.0 * exp(-maxf(zeit - Matchbanner.HEREIN, 0.0) * 9.0) if zeit > Matchbanner.HEREIN else Vector2.ZERO
		# Auf breiteren Bildschirmen läuft das Band trotzdem bis an den Rand
		var rand := auf.x / m + 60.0
		draw_set_transform(auf + ruck * m, 0.0, Vector2.ONE * m)
		var weg := (1.0 - herein) * (1100.0 + rand)
		_haelfte(-1.0, -weg, rand)
		_haelfte(1.0, weg, rand)
		draw_set_transform(Vector2.ZERO)
		for g: Gesicht in [_links, _rechts]:
			var s := -1.0 if g == _links else 1.0
			g.size = Vector2(800, 530) * m
			g.position = auf + (Vector2(960.0 + s * 520.0 - 400.0 + s * weg, 236.0 - s * 14.0) + ruck) * m
			g.zeit = zeit
			g.wuetend = ueber == "a"
			g.froh = ueber == "b"

	func _male_vorn() -> void:
		if zeit <= Matchbanner.HEREIN * 0.9:
			return
		var m := massstab()
		var auf := versatz()
		var rand := auf.x / m + 60.0
		_auf = _vorn
		_vorn.draw_set_transform(auf, 0.0, Vector2.ONE * m)
		if zeit > Matchbanner.HEREIN:
			_mitte()
			_felder()
		var blitz := clampf(1.0 - (zeit - Matchbanner.HEREIN) / 0.16, 0.0, 1.0) if zeit > Matchbanner.HEREIN * 0.9 else 0.0
		if blitz > 0.0:
			_vorn.draw_rect(Rect2(-rand, 0, 1920 + 2 * rand, 1080), Color(1, 1, 1, blitz * 0.8))

	## Schräges Band, zur Mitte hin gezackt, mit Strahlen und Rasterpunkten
	func _haelfte(s: float, weg: float, rand: float) -> void:
		var oben := 232.0
		var unten := 770.0
		var aussen := 960.0 + s * (960.0 + rand)
		var schraeg := func(x: float, y: float) -> Vector2: return Vector2(x + weg, y - (x - 960.0) * 0.045)
		var kante := [Vector2(1010, oben), Vector2(940, 330), Vector2(1000, 420), Vector2(915, 520), Vector2(985, 610), Vector2(900, 700), Vector2(925, unten)]
		var p: Array[Vector2] = []
		for k: Vector2 in kante:
			p.append(schraeg.call(k.x, k.y))
		p.append(schraeg.call(aussen, unten))
		p.append(schraeg.call(aussen, oben))
		var hell := ROT if s < 0 else BLAU
		var tief := ROT_TIEF if s < 0 else BLAU_TIEF
		draw_colored_polygon(PackedVector2Array(p), tief)
		# Strahlen hinter dem Gesicht, sie drehen sich langsam
		var mitte: Vector2 = schraeg.call(960.0 + s * 560.0, 500.0)
		for i in 14:
			var w := TAU * i / 14.0 + zeit * 0.25 * s
			var strahl := PackedVector2Array([mitte, mitte + Vector2(cos(w), sin(w)) * 1500.0, mitte + Vector2(cos(w + 0.22), sin(w + 0.22)) * 1500.0])
			for teil in Geometry2D.intersect_polygons(PackedVector2Array(p), strahl):
				draw_colored_polygon(teil, hell)
		for y in 9:
			for x in 20:
				var o: Vector2 = schraeg.call(aussen - s * (30.0 + x * 34.0 + (y % 2) * 17.0), unten - 26.0 - y * 30.0)
				var r := 11.0 - x * 0.35 - y * 0.95
				if r > 1.0:
					draw_circle(o, r, Color(TINTE, 0.32))
		var rahmen := PackedVector2Array(p)
		rahmen.append(p[0])
		draw_polyline(rahmen, TINTE, 22.0, true)
		draw_polyline(rahmen, Flaechen.GELB if s < 0 else Color("#eaf6ff"), 9.0, true)

	func _mitte() -> void:
		var t := zeit - Matchbanner.HEREIN
		var gross := lerpf(2.6, 1.0, clampf(t / 0.16, 0.0, 1.0)) * (1.0 + 0.02 * sin(zeit * 6.0))
		var stern := PackedVector2Array()
		for i in 24:
			var w := TAU * i / 24.0 + 0.1
			stern.append(Vector2(962, 470) + Vector2(cos(w), sin(w) * 0.72) * (178.0 if i % 2 == 0 else 122.0) * gross)
		_vorn.draw_colored_polygon(stern, Flaechen.GELB)
		stern.append(stern[0])
		_vorn.draw_polyline(stern, TINTE, 12.0, true)
		_schrift(Texte.text("match.gegen"), Vector2(812, 496), 78, Color.WHITE, 300)
		var name_ := Texte.text("match.name_" + ("kante_strich" if wer.size() > 1 else wer[0]))
		_schrift(Texte.text("match.name_fistus"), Vector2(60, 748), 128, Color.WHITE, 780)
		_schrift(name_, Vector2(1080, 700), 128, Color.WHITE, 780)
		_schrift(_spruch, Vector2(70, 300), 34, Color("#ffe6b0"), 640, HORIZONTAL_ALIGNMENT_LEFT, "blase")
		_schrift(_von_ihm, Vector2(1130, 244), 34, Color("#d6f0ff"), 720, HORIZONTAL_ALIGNMENT_RIGHT, "blase")

	func _felder() -> void:
		var t := clampf((zeit - Matchbanner.HEREIN - 0.08) / 0.2, 0.0, 1.0)
		var hoch := (1.0 - pow(1.0 - t, 3.0))
		for f: Array in [["a", Matchbanner.FELD_A, Color("#e8283f"), "A", "match.a"], ["b", Matchbanner.FELD_B, Color("#2fa65a"), "B", "match.b"]]:
			var an: bool = ueber == f[0]
			var r: Rect2 = f[1]
			r.position.y += (1.0 - hoch) * 320.0
			if an:
				r = r.grow(12.0 + 4.0 * sin(zeit * 9.0))
			if gewaehlt >= 0.0 and an:
				r = r.grow(26.0 * exp(-gewaehlt * 7.0))
			var schief := 34.0
			var p := PackedVector2Array([r.position + Vector2(schief, 0), Vector2(r.end.x, r.position.y), r.end - Vector2(schief, 0), Vector2(r.position.x, r.end.y)])
			var schatten := PackedVector2Array()
			for v in p:
				schatten.append(v + Vector2(10, 14))
			_vorn.draw_colored_polygon(schatten, Color(0, 0, 0, 0.55))
			_vorn.draw_colored_polygon(p, f[2] if an or ueber.is_empty() else (f[2] as Color).darkened(0.45))
			_vorn.draw_colored_polygon(PackedVector2Array([p[0], p[1], p[1].lerp(p[2], 0.4), p[0].lerp(p[3], 0.4)]), Color(1, 1, 1, 0.16))
			p.append(p[0])
			_vorn.draw_polyline(p, TINTE, 16.0, true)
			_vorn.draw_polyline(p, Flaechen.GELB if an else Color.WHITE, 7.0, true)
			_kappe(r.position + Vector2(62, r.size.y / 2.0 - 48), f[3], an)
			_schrift(Texte.text(f[4]), Vector2(r.position.x + 176, r.position.y + r.size.y / 2.0 + 24), 66, Color.WHITE, r.size.x - 220)

	func _kappe(ort: Vector2, buchstabe: String, an: bool) -> void:
		var d := 7.0 if an and fmod(zeit, 0.7) > 0.45 else 0.0
		_vorn.draw_style_box(Flaechen.kasten(Flaechen.HELL.darkened(0.5), TINTE, 22, 7), Rect2(ort + Vector2(0, 12), Vector2(92, 88)))
		_vorn.draw_style_box(Flaechen.kasten(Flaechen.HELL, TINTE, 22, 7), Rect2(ort + Vector2(0, d), Vector2(92, 88)))
		_vorn.draw_string(Flaechen.schrift("blase"), ort + Vector2(0, 67 + d), buchstabe, HORIZONTAL_ALIGNMENT_CENTER, 92, 64, TINTE)


## Kopf und Schultern in eigener kleiner Welt, mit Licht von der Seite
class Gesicht extends SubViewportContainer:
	var leute: Array[String] = []
	var zeit := 0.0
	var wuetend := false
	var froh := false
	var _figuren: Array[Figur] = []
	var _kamera: Camera3D
	var _haltung := ""
	var _hoch := 1.6

	func _init() -> void:
		stretch = true
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _ready() -> void:
		var v := SubViewport.new()
		v.own_world_3d = true
		v.transparent_bg = true
		v.msaa_3d = Viewport.MSAA_4X
		v.render_target_update_mode = SubViewport.UPDATE_ALWAYS
		add_child(v)
		var w := Node3D.new()
		v.add_child(w)
		var luft := WorldEnvironment.new()
		luft.environment = Environment.new()
		luft.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
		luft.environment.ambient_light_color = Color("#b9a4d8")
		luft.environment.ambient_light_energy = 0.55
		luft.environment.tonemap_mode = Environment.TONE_MAPPER_FILMIC
		w.add_child(luft)
		var ich := leute[0] == "fistus"
		for l: Array in [[Vector3(1.6 if ich else -1.6, 2.6, -2.4), Color("#ffe2bd"), 1.35], [Vector3(-2.2 if ich else 2.2, 1.8, 1.2), Color("#ff4f9a") if ich else Color("#4fc4ff"), 2.2]]:
			var s := DirectionalLight3D.new()
			s.light_color = l[1]
			s.light_energy = l[2]
			w.add_child(s)
			s.look_at_from_position(l[0], Vector3(0, 1.5, 0))
		for i in leute.size():
			var f := Ende.figur() if leute[i] == "fistus" else Figur.spielfigur(Feiernder.WER[leute[i]][1])
			f.process_mode = Node.PROCESS_MODE_ALWAYS
			var g: float = 1.0 if ich else Feiernder.WER[leute[i]][3]
			f.scale = Vector3.ONE * g
			f.position.x = 0.0 if leute.size() == 1 else (-0.34 if i == 0 else 0.42)
			f.position.z = 0.0 if i == 0 else -0.3
			# Beide drehen sich ein Stück zur Mitte, also zueinander
			f.rotation.y = -0.42 if ich else 0.42
			w.add_child(f)
			_figuren.append(f)
			if not ich and Spiel.zone and Spiel.zone.war_schon_dran(leute[i]):
				Aussehen.haenge_an_kopf(f, "verband")
			if i == 0:
				_hoch = 1.52 * g
		_kamera = Camera3D.new()
		_kamera.fov = 30.0
		w.add_child(_kamera)
		_stelle("faeuste_hoch", "wuetend")

	func _stelle(haltung: String, miene: String) -> void:
		if haltung == _haltung:
			return
		_haltung = haltung
		for i in _figuren.size():
			var f := _figuren[i]
			# Türsteher stehen da wie Türsteher, vor allem bleibt das Gesicht frei
			f.grundhaltung = "arme_verschraenkt" if haltung == "faeuste_hoch" and leute[i] in ["broesel", "kante", "strich"] else haltung
			f.mimik.ruhe = miene

	func _process(_delta: float) -> void:
		for f in _figuren:
			f.laufe(0.0)
		if froh:
			_stelle("jubeln", "froh")
		else:
			_stelle("faeuste_hoch", "wuetend")
		var weit := 1.3 if leute.size() == 1 else 1.45
		if leute[0] == "fistus":
			weit = 1.2
		var nah := 1.75 - (0.2 if wuetend else 0.0)
		var s := _figuren[0].skelett
		_hoch = lerpf(_hoch, (s.global_transform * s.get_bone_global_pose(s.find_bone("Head"))).origin.y - 0.02, 0.2)
		var hoch := _hoch
		_kamera.look_at_from_position(Vector3(0, hoch + 0.02, -nah * weit) + Vector3(sin(zeit * 1.1), sin(zeit * 1.6), 0) * 0.02, Vector3(0, hoch - 0.04, 0))
