class_name Anzeige
extends CanvasLayer
## Alle Anzeigen im Spiel, Rechtecke nach Kapitel 19. Leben, Pegel und der Rest um das Porträt: Statusanzeige.

## Bilder der Zonentitel, und so viel höher als das Mittelfeld sind sie
const ZONENTITEL := {1: "draussen", 2: "drinnen", 3: "hinten", 4: "oben"}
const TITEL_HOEHER := 60.0

var bild: ShaderMaterial
var blasen: Sprechblasen
var trip := 0.0
var _oben: Control
var _punkte: Label
var _taten: Array[Dictionary] = []
var _taten_text: Tastentext
var _boss: Kaempfer
var _boss_feld: Control
var _boss_name: Label
var _boss_grund: Panel
var _boss_leiste: Kerbenleiste
var _mitte: Control
var _mitte_oben: Tastentext
var _mitte_gross: Tastentext
var _mitte_unten: Tastentext
var _titel: TextureRect
var _mitte_liste: Array[Dictionary] = []
var _mitte_rest := 0.0
var _tafel: PanelContainer
var hilfen: Hilfen
var rauschbild := Rauschbild.new()
var _bogen: Bogen
var _fehler: Label
var _losreissen: Losreissen
var _schaum: Schaum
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
	_punkte = _setze_text("", 44, "maschine", Flaechen.Anker.OBEN_RECHTS, 1560, 36, 320, 48, HORIZONTAL_ALIGNMENT_RIGHT)
	_taten_text = _setze_text("", 24, "maschine", Flaechen.Anker.OBEN_RECHTS, 1240, 180, 640, 112, HORIZONTAL_ALIGNMENT_RIGHT)
	_taten_text.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	_oben.add_child(Kombianzeige.new())
	_losreissen = Losreissen.new()
	_oben.add_child(_losreissen)
	_boss_feld = Control.new()
	_boss_feld.mouse_filter = Control.MOUSE_FILTER_IGNORE
	Flaechen.setze(_boss_feld, Flaechen.Anker.OBEN_MITTE, 610, 24, 700, 64)
	_oben.add_child(_boss_feld)
	var grund := Panel.new()
	grund.mouse_filter = Control.MOUSE_FILTER_IGNORE
	grund.add_theme_stylebox_override("panel", Flaechen.kasten(Color(Flaechen.DUNKEL, 0.72), Flaechen.DUNKEL, 12))
	grund.position = Vector2(-18, -10)
	grund.size = Vector2(736, 86)
	_boss_feld.add_child(grund)
	_boss_grund = grund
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
	hilfen = Hilfen.new()
	_oben.add_child(hilfen)
	_schaum = Schaum.new()
	_oben.add_child(_schaum)
	_fehler = _setze_text("", 20, "maschine", Flaechen.Anker.OBEN_LINKS, 40, 290, 540, 80, HORIZONTAL_ALIGNMENT_LEFT)
	if OS.is_debug_build() and not Werte.fehler.is_empty():
		_fehler.text = "\n".join(Werte.fehler.slice(0, 3))
	Ereignisse.schandtat.connect(_bei_schandtat)
	Ereignisse.boss_beginnt.connect(_bei_boss)
	Ereignisse.boss_endet.connect(func(b_: Kaempfer) -> void:
		if b_ == _boss:
			_boss = null)
	Ereignisse.mittelfeld.connect(zeige_mitte)
	# Nach einer Niederlage geht es mittendrin weiter, da betritt er nichts
	Ereignisse.zone_betreten.connect(func(nummer: int) -> void:
		if Spiel.stand.merker.speicher.is_empty():
			zeige_zonentitel(nummer))
	Ereignisse.tafel.connect(func(t: String) -> void:
		_tafel.visible = not t.is_empty()
		_tafel.get_child(0).schreibe(t))
	Ereignisse.einblendung.connect(func(t: String) -> void: _taten.append({"text": t, "rest": 2.5}))
	Ereignisse.treffer.connect(func(t: Treffer, z: Node) -> void:
		if z is Fistus and t.taeter:
			_bogen.zeige(t.taeter.global_position))


func _setze_text(inhalt: String, gross: int, art: String, anker: Flaechen.Anker, x: float, y: float, b: float, h: float, seite: HorizontalAlignment) -> Tastentext:
	var l := Flaechen.text(inhalt, gross, art)
	l.horizontal_alignment = seite
	Flaechen.setze(l, anker, x, y, b, h)
	_oben.add_child(l)
	return l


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
		p[0].pocht = true
		_mitte.add_child(p[0])
	# Der Zonentitel braucht oben etwas mehr Platz als die Schrift
	_titel = TextureRect.new()
	_titel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_titel.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_titel.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_titel.position = Vector2(0, -TITEL_HOEHER)
	_titel.size = Vector2(1100, 160 + TITEL_HOEHER)
	_titel.pivot_offset = _titel.size / 2.0
	_mitte.add_child(_titel)
	_mitte.visible = false


## DRAUSSEN, DRINNEN, HINTEN oder OBEN in den Buchstaben des Logos. Kommt vor allem anderen, was noch wartet.
func zeige_zonentitel(nummer: int) -> void:
	if ZONENTITEL.has(nummer):
		_mitte_liste.push_front({"oben": "", "gross": "", "unten": "", "dauer": Werte.zahl("szenen", "dauer.titel"), "bild": ZONENTITEL[nummer]})


## Räumt das Bild im selben Moment frei, in dem eine Szene beginnt
func mach_frei(auch_blasen: bool) -> void:
	_oben.visible = false
	get_tree().set_group("namen", "visible", false)
	if auch_blasen:
		blasen.leere()


func zeige_mitte(oben: String, gross: String, unten: String, dauer: float) -> void:
	_mitte_liste.append({"oben": oben, "gross": gross, "unten": unten, "dauer": dauer})


## Nach dem Lappen sieht er kurz alles verschwommen.
func verschwimme(dauer: float) -> void:
	_verschwommen = dauer


func _bei_schandtat(art: String, _ort: Vector3, _opfer: Node) -> void:
	var text := Texte.zufall("schandtat." + art)
	var p := Spiel.wertung.letzte_punkte
	_taten.append({"text": text + ("  +%d" % p if p > 0 else ""), "rest": 2.5})
	while _taten.size() > 4:
		_taten.pop_front()


## Lebensleiste für jemanden, der kein Boss ist, etwa Holger. null blendet sie aus.
func zeige_leiste(k: Kaempfer) -> void:
	_boss = null
	if k:
		_bei_boss(k)


func _bei_boss(b: Kaempfer) -> void:
	_boss = b
	_boss_name.text = b.name_text
	_boss_leiste.kerben = []
	# Ein Gast im Weg ist kein Boss, sein Balken ist kleiner
	var breit := 460.0 if b is Zwischengegner else 700.0
	Flaechen.setze(_boss_feld, Flaechen.Anker.OBEN_MITTE, 960.0 - breit / 2.0, 24, breit, 64 if breit > 500.0 else 50)
	_boss_grund.size = Vector2(breit + 36.0, _boss_feld.size.y + 22.0)
	_boss_name.size = Vector2(breit, 36)
	_boss_name.add_theme_font_size_override("font_size", 28 if breit > 500.0 else 22)
	_boss_leiste.position = Vector2(0, 38 if breit > 500.0 else 32)
	_boss_leiste.size = Vector2(breit, 26 if breit > 500.0 else 18)
	if b is Boss:
		for k: float in b.kerben:
			_boss_leiste.kerben.append(k / b.leben_max)


## Schlussparty: Es zählt nichts mehr, also bleiben nur Sprechblasen und die Tasten zu dem, was gerade geht.
func feiere() -> void:
	hilfen.nur_noetig = true
	_punkte.visible = false
	_taten_text.visible = false
	_bogen.visible = false
	(get_child(0) as CanvasLayer).visible = false
	_mitte_liste.clear()
	for k: Node in _oben.get_children():
		if k is Kombianzeige:
			k.visible = false


## Nach der Party ist alles wieder da
func feiere_nicht_mehr() -> void:
	hilfen.feiert_nicht_mehr()
	_punkte.visible = true
	_taten_text.visible = true
	_bogen.visible = true
	(get_child(0) as CanvasLayer).visible = true
	for k: Node in _oben.get_children():
		if k is Kombianzeige:
			k.visible = true


func _process(delta: float) -> void:
	_uhr += delta
	var k := Spiel.koerper
	var f := Spiel.fistus
	var szene := Spiel.szene != null
	_oben.visible = not szene
	_bildeffekte(delta, k, f)
	if szene or f == null:
		get_tree().set_group("namen", "visible", false)
		return
	_punkte.text = str(Spiel.stand.punkte)
	for t in _taten:
		t.rest -= delta
	_taten = _taten.filter(func(t: Dictionary) -> bool: return t.rest > 0.0)
	_taten_text.schreibe("\n".join(_taten.map(func(t: Dictionary) -> String: return t.text)))
	_boss_feld.visible = is_instance_valid(_boss) and _boss != null
	if _boss_feld.visible:
		_boss_leiste.zeige(_boss.anteil() if _boss is Boss else _boss.leben / _boss.leben_max)
	_zeige_mitte(delta)
	hilfen.zeige(f, not (_boss_feld.visible or _tafel.visible))
	_halte_frei()
	if _fehler.text and _uhr > 10.0:
		_fehler.text = ""


## Sprechblasen und Marken weichen allem aus, was fest im Bild steht
func _halte_frei() -> void:
	var fest := hilfen.belegt()
	for c: Control in [_boss_feld, _tafel, _losreissen, _mitte]:
		if c.visible:
			fest.append(c.get_rect().grow(12.0) if c != _mitte or _titel.texture == null else c.get_rect().grow_side(SIDE_TOP, TITEL_HOEHER))
	if _schaum.visible:
		fest.append(_schaum._feld.get_rect().grow(12.0))
	fest.append(Rect2(_punkte.position.x - 100.0, 0, 420, 100))
	if not _taten_text.text.is_empty():
		fest.append(_taten_text.get_rect())
	hilfen.halte_frei(fest + blasen.belegt())
	# Der Zielpunkt bleibt frei
	fest.append(Rect2(blasen.size / 2.0 - Vector2(70, 60), Vector2(140, 120)))
	blasen.sperren = fest


func _zeige_mitte(delta: float) -> void:
	_mitte_rest -= delta
	if _mitte_rest > 0.0:
		return
	_mitte.visible = not _mitte_liste.is_empty()
	if _mitte.visible:
		var m: Dictionary = _mitte_liste.pop_front()
		_mitte_oben.schreibe(m.oben)
		_mitte_gross.schreibe(m.gross)
		_mitte_unten.schreibe(m.unten)
		_mitte_rest = m.dauer
		_titel.texture = load("res://bilder/titel_%s.png" % m.bild) if m.has("bild") else null
		if _titel.texture:
			_schlage_ein()


## Der Titel knallt ins Bild, wackelt nach und verschwindet nach oben
func _schlage_ein() -> void:
	_titel.scale = Vector2.ONE * 2.2
	_titel.modulate.a = 0.0
	_titel.position.y = -TITEL_HOEHER
	var t := _titel.create_tween()
	t.tween_property(_titel, "scale", Vector2.ONE * 0.94, 0.16).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
	t.parallel().tween_property(_titel, "modulate:a", 1.0, 0.10)
	t.tween_callback(func() -> void: Ton.spiele("titel_knallt"))
	t.tween_property(_titel, "scale", Vector2.ONE, 0.18).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BACK)
	t.tween_interval(maxf(_mitte_rest - 0.34 - 0.28, 0.1))
	t.tween_property(_titel, "modulate:a", 0.0, 0.26)
	t.parallel().tween_property(_titel, "position:y", -TITEL_HOEHER - 40.0, 0.26).set_ease(Tween.EASE_IN)


func _bildeffekte(delta: float, k: Koerper, f: Fistus) -> void:
	var grau := 0.0
	if k.entzug > 0 and Spiel.szene == null:
		grau = Werte.zahl("fistus", "entzug.grau_%d" % k.entzug)
	_gleite("grau", grau, delta)
	_gleite("rot", 0.8 if f and f.raserei_zeit > 0.0 else 0.0, delta * 3.0)
	rauschbild.schritt(delta, bild)
	_verschwommen = maxf(_verschwommen - delta, 0.0)
	_gleite("verschwommen", 1.0 if _verschwommen > 0.0 else Rauschbild.schaumblick(), delta * 4.0)
	bild.set_shader_parameter("farbton", fmod(_uhr * TAU / 12.0, TAU) + 0.01 if trip > 0.0 else 0.0)


func _gleite(name_: String, ziel: float, delta: float) -> void:
	var w: Variant = bild.get_shader_parameter(name_)
	bild.set_shader_parameter(name_, move_toward(float(w) if w != null else 0.0, ziel, delta))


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
