class_name Anzeige
extends CanvasLayer
## Alle Anzeigen im Spiel, für den ersten Durchlauf aus Balken und Zahlen. Rechtecke nach Kapitel 19.

var bild: ShaderMaterial
var blasen: Sprechblasen
var trip := 0.0
var _oben: Control
var _balken := {}
var _punkte: Label
var _taten: Array[Dictionary] = []
var _taten_text: Label
var _boss: Kaempfer
var _boss_feld: Control
var _boss_name: Label
var _boss_leiste: Kerbenleiste
var _mitte: Control
var _mitte_oben: Label
var _mitte_gross: Label
var _mitte_unten: Label
var _mitte_liste: Array[Dictionary] = []
var _mitte_rest := 0.0
var _tafel: PanelContainer
var _punkt: ColorRect
var _hinweis: PanelContainer
var _bogen: Bogen
var _raserei: Label
var _fehler: Label
var _verschwommen := 0.0
var _uhr := 0.0


func _init() -> void:
	layer = 5
	process_mode = Node.PROCESS_MODE_ALWAYS


func _ready() -> void:
	var b := CanvasLayer.new()
	b.layer = 1
	add_child(b)
	var ganz := ColorRect.new()
	ganz.set_anchors_preset(Control.PRESET_FULL_RECT)
	ganz.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bild = ShaderMaterial.new()
	bild.shader = load("res://shader/bild.gdshader")
	ganz.material = bild
	b.add_child(ganz)
	blasen = Sprechblasen.new()
	add_child(blasen)
	_oben = Control.new()
	_oben.set_anchors_preset(Control.PRESET_FULL_RECT)
	_oben.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_oben)
	_bogen = Bogen.new()
	_bogen.set_anchors_preset(Control.PRESET_FULL_RECT)
	_oben.add_child(_bogen)
	_baue_balken("leben", 724, 950, 130, 110, Color("#b5524a"))
	_baue_balken("pegel", 1066, 930, 90, 130, Flaechen.GELB)
	_baue_balken("drang", 1172, 960, 90, 100, Color("#e8d23c"))
	_baue_balken("wut", 800, 820, 68, 80, Color("#e8e8f0"))
	_punkte = _setze_text("", 44, "maschine", Flaechen.Anker.OBEN_RECHTS, 1560, 36, 320, 48, HORIZONTAL_ALIGNMENT_RIGHT)
	_taten_text = _setze_text("", 22, "maschine", Flaechen.Anker.OBEN_RECHTS, 1240, 180, 640, 112, HORIZONTAL_ALIGNMENT_RIGHT)
	_taten_text.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	_raserei = _setze_text("", 28, "blase", Flaechen.Anker.UNTEN_MITTE, 1130, 826, 280, 48, HORIZONTAL_ALIGNMENT_LEFT)
	_boss_feld = Control.new()
	_boss_feld.mouse_filter = Control.MOUSE_FILTER_IGNORE
	Flaechen.setze(_boss_feld, Flaechen.Anker.OBEN_MITTE, 610, 24, 700, 64)
	_oben.add_child(_boss_feld)
	_boss_name = Flaechen.text("", 28, "titel")
	_boss_name.size = Vector2(700, 36)
	_boss_feld.add_child(_boss_name)
	_boss_leiste = Kerbenleiste.new()
	_boss_leiste.position = Vector2(0, 38)
	_boss_leiste.size = Vector2(700, 26)
	_boss_feld.add_child(_boss_leiste)
	_boss_feld.visible = false
	_baue_mitte()
	_tafel = Flaechen.blase(28, Color("#efe6cf"), Color("#2a2220"))
	_tafel.get_child(0).add_theme_font_override("font", Flaechen.schrift("maschine"))
	Flaechen.setze(_tafel, Flaechen.Anker.OBEN_MITTE, 460, 40, 1000, 90)
	_tafel.visible = false
	_oben.add_child(_tafel)
	_hinweis = Flaechen.blase(26, Color("#1a1020", 0.85), Flaechen.HELL)
	_hinweis.visible = false
	_oben.add_child(_hinweis)
	_punkt = ColorRect.new()
	_punkt.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_punkt.color = Color(1, 1, 1, 0.85)
	Flaechen.setze(_punkt, Flaechen.Anker.MITTE, 957, 537, 6, 6)
	_oben.add_child(_punkt)
	_fehler = _setze_text("", 20, "maschine", Flaechen.Anker.OBEN_LINKS, 40, 210, 540, 80, HORIZONTAL_ALIGNMENT_LEFT)
	if OS.is_debug_build() and not Werte.fehler.is_empty():
		_fehler.text = "\n".join(Werte.fehler.slice(0, 3))
	Ereignisse.schandtat.connect(_bei_schandtat)
	Ereignisse.boss_beginnt.connect(_bei_boss)
	Ereignisse.boss_endet.connect(func(b_: Kaempfer) -> void:
		if b_ == _boss:
			_boss = null)
	Ereignisse.mittelfeld.connect(zeige_mitte)
	Ereignisse.tafel.connect(func(t: String) -> void:
		_tafel.visible = not t.is_empty()
		_tafel.get_child(0).text = t)
	Ereignisse.einblendung.connect(func(t: String) -> void: _taten.append({"text": t, "rest": 2.5}))
	Ereignisse.treffer.connect(func(t: Treffer, z: Node) -> void:
		if z is Fistus and t.taeter:
			_bogen.zeige(t.taeter.global_position))


func _setze_text(inhalt: String, gross: int, art: String, anker: Flaechen.Anker, x: float, y: float, b: float, h: float, seite: HorizontalAlignment) -> Label:
	var l := Flaechen.text(inhalt, gross, art)
	l.horizontal_alignment = seite
	Flaechen.setze(l, anker, x, y, b, h)
	_oben.add_child(l)
	return l


func _baue_balken(name_: String, x: float, y: float, b: float, h: float, farbe: Color) -> void:
	var f := Fuellbalken.new()
	f.farbe = farbe
	Flaechen.setze(f, Flaechen.Anker.UNTEN_MITTE, x, y, b, h)
	_oben.add_child(f)
	_balken[name_] = f


func _baue_mitte() -> void:
	_mitte = Control.new()
	_mitte.mouse_filter = Control.MOUSE_FILTER_IGNORE
	Flaechen.setze(_mitte, Flaechen.Anker.MITTE, 410, 300, 1100, 160)
	_oben.add_child(_mitte)
	_mitte_oben = Flaechen.text("", 28, "blase")
	_mitte_gross = Flaechen.text("", 64, "titel", Flaechen.GELB)
	_mitte_unten = Flaechen.text("", 28, "blase")
	var y := 0.0
	for p: Array in [[_mitte_oben, 36.0], [_mitte_gross, 84.0], [_mitte_unten, 40.0]]:
		p[0].position = Vector2(0, y)
		p[0].size = Vector2(1100, p[1])
		y += p[1]
		_mitte.add_child(p[0])
	_mitte.visible = false


func zeige_mitte(oben: String, gross: String, unten: String, dauer: float) -> void:
	_mitte_liste.append({"oben": oben, "gross": gross, "unten": unten, "dauer": dauer})


## Nach dem Lappen sieht er kurz alles verschwommen.
func verschwimme(dauer: float) -> void:
	_verschwommen = dauer


func _bei_schandtat(art: String, _ort: Vector3, _opfer: Node) -> void:
	var text := Texte.zufall("schandtat." + art)
	var p := Wertung.punkte(art)
	_taten.append({"text": text + ("  +%d" % p if p > 0 else ""), "rest": 2.5})
	while _taten.size() > 4:
		_taten.pop_front()


func _bei_boss(b: Kaempfer) -> void:
	_boss = b
	_boss_name.text = b.name_text
	_boss_leiste.kerben = []
	if b is Boss:
		for k: float in b.kerben:
			_boss_leiste.kerben.append(k / b.leben_max)


func _process(delta: float) -> void:
	_uhr += delta
	var k := Spiel.koerper
	var f := Spiel.fistus
	var szene := Spiel.szene != null
	_oben.visible = not szene
	_bildeffekte(delta, k, f)
	if szene or f == null:
		return
	_balken.leben.zeige(k.leben / 100.0, "%d" % ceili(k.leben))
	_balken.pegel.zeige(k.pegel / 100.0, "%d %%" % roundi(k.pegel))
	_balken.drang.visible = k.drang >= 50.0
	_balken.drang.farbe = Color("#d8301c") if k.drang >= 100.0 else Color("#e8d23c")
	_balken.drang.zeige(k.drang / 100.0, "%d" % roundi(k.drang))
	var raserei := Spiel.kann("raserei")
	_balken.wut.visible = raserei
	_balken.wut.zeige(k.wut / 100.0, "%d" % roundi(k.wut))
	_raserei.text = Texte.tastenname_fuer("raserei") if raserei and k.wut >= 100.0 else ""
	_punkte.text = str(Spiel.stand.punkte)
	for t in _taten:
		t.rest -= delta
	_taten = _taten.filter(func(t: Dictionary) -> bool: return t.rest > 0.0)
	_taten_text.text = "\n".join(_taten.map(func(t: Dictionary) -> String: return t.text))
	_boss_feld.visible = is_instance_valid(_boss) and _boss != null
	if _boss_feld.visible:
		_boss_leiste.zeige(_boss.anteil() if _boss is Boss else _boss.leben / _boss.leben_max)
	_zeige_mitte(delta)
	_punkt.visible = not f.in_pruefung
	_zeige_hinweis(f)
	if _fehler.text and _uhr > 10.0:
		_fehler.text = ""


func _zeige_mitte(delta: float) -> void:
	_mitte_rest -= delta
	if _mitte_rest > 0.0:
		return
	_mitte.visible = not _mitte_liste.is_empty()
	if _mitte.visible:
		var m: Dictionary = _mitte_liste.pop_front()
		_mitte_oben.text = m.oben
		_mitte_gross.text = m.gross
		_mitte_unten.text = m.unten
		_mitte_rest = m.dauer


func _zeige_hinweis(f: Fistus) -> void:
	var z := f.haende.ziel
	_hinweis.visible = is_instance_valid(z) and z != null and not f.kamera.is_position_behind(z.griffpunkt())
	if not _hinweis.visible:
		return
	var beobachtet := Spiel.zone.zeuge() != null
	var text := Texte.tastenname_fuer("benutzen") + "  " + f.haende.wort
	var gross := Flaechen.fuelle(_hinweis, ("(o)  " if beobachtet else "") + text, 500)
	var ort := f.kamera.unproject_position(z.griffpunkt()) + Vector2(30, -gross.y / 2.0)
	var flaeche := _oben.size
	if ort.x + gross.x > flaeche.x - 20.0:
		ort.x -= gross.x + 60.0
	ort.y = clampf(ort.y, 300.0, flaeche.y - 470.0 if ort.x + gross.x > flaeche.x / 2.0 - 390.0 and ort.x < flaeche.x / 2.0 + 390.0 else flaeche.y - 60.0)
	_hinweis.position = ort


func _bildeffekte(delta: float, k: Koerper, f: Fistus) -> void:
	var grau := 0.0
	if k.entzug > 0 and Spiel.szene == null:
		grau = Werte.zahl("fistus", "entzug.grau_%d" % k.entzug)
	_gleite("grau", grau, delta)
	_gleite("rot", 0.8 if f and f.raserei_zeit > 0.0 else 0.0, delta * 3.0)
	_verschwommen = maxf(_verschwommen - delta, 0.0)
	_gleite("verschwommen", 1.0 if _verschwommen > 0.0 else 0.0, delta * 4.0)
	bild.set_shader_parameter("farbton", fmod(_uhr * TAU / 12.0, TAU) + 0.01 if trip > 0.0 else 0.0)


func _gleite(name_: String, ziel: float, delta: float) -> void:
	var w: Variant = bild.get_shader_parameter(name_)
	bild.set_shader_parameter(name_, move_toward(float(w) if w != null else 0.0, ziel, delta))


## Senkrecht gefüllter Kasten mit Zahl
class Fuellbalken extends Control:
	var farbe := Color.WHITE
	var _wert := -1.0
	var _text := ""

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func zeige(wert: float, text_: String) -> void:
		if is_equal_approx(wert, _wert) and text_ == _text:
			return
		_wert = clampf(wert, 0.0, 1.0)
		_text = text_
		queue_redraw()

	func _draw() -> void:
		draw_rect(Rect2(Vector2.ZERO, size), Color("#1a1020", 0.75))
		var h := size.y * _wert
		draw_rect(Rect2(0, size.y - h, size.x, h), farbe)
		draw_rect(Rect2(Vector2.ZERO, size), Flaechen.DUNKEL, false, 4.0)
		var s := Flaechen.schrift("blase")
		draw_string_outline(s, Vector2(0, size.y / 2.0 + 10.0), _text, HORIZONTAL_ALIGNMENT_CENTER, size.x, 28, 8, Flaechen.DUNKEL)
		draw_string(s, Vector2(0, size.y / 2.0 + 10.0), _text, HORIZONTAL_ALIGNMENT_CENTER, size.x, 28, Flaechen.HELL)


class Kerbenleiste extends Control:
	var kerben: Array = []
	var _wert := 1.0

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func zeige(wert: float) -> void:
		_wert = clampf(wert, 0.0, 1.0)
		queue_redraw()

	func _draw() -> void:
		draw_rect(Rect2(Vector2.ZERO, size), Color("#1a1020", 0.8))
		draw_rect(Rect2(0, 0, size.x * _wert, size.y), Flaechen.ROT)
		for k: float in kerben:
			draw_rect(Rect2(size.x * k - 2.0, 0, 4, size.y), Flaechen.HELL)
		draw_rect(Rect2(Vector2.ZERO, size), Flaechen.DUNKEL, false, 4.0)


## Roter Bogen am Bildrand in Richtung des Angreifers
class Bogen extends Control:
	var _von := Vector3.ZERO
	var _rest := 0.0

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func zeige(von: Vector3) -> void:
		_von = von
		_rest = 0.8

	func _process(delta: float) -> void:
		if _rest > 0.0:
			_rest -= delta
			queue_redraw()

	func _draw() -> void:
		if _rest <= 0.0 or Spiel.fistus == null:
			return
		var weg := Spiel.fistus.to_local(_von)
		var w := atan2(weg.x, -weg.z) - PI / 2.0
		draw_arc(size / 2.0, size.y * 0.42, w - 0.45, w + 0.45, 20, Color(0.85, 0.05, 0.05, minf(_rest * 1.6, 0.9)), 26.0)
