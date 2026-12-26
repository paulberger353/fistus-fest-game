class_name Pruefung
extends CanvasLayer
## Türprüfung: Fragen mit drei Antworten, eine Uhr und die Wasserwaage. Zwei Fehler heißen erwischt.

signal fertig(bestanden: bool)

const ANTWORTEN := ["antwort_1", "antwort_2", "antwort_3"]

var waage := Gleichgewicht.new()
var fehler := 0
var fragen: Array[int] = []
## Anzeigeplatz der richtigen Antwort, 0 bis 2, für den Testspieler
var richtig := 0
## Zeit bis zur ersten Frage, so lange redet die Krawatte
var vorlauf := 1.0
## Hat jemand gepetzt, kommt eine Frage dazu
var zusatz := 0

var _nummer := -1
var _zeit := 0.0
var _beantwortet := false
var _vorbei := false
var _nachspiel := 0.0
var _bestanden := false
var _feld: Control
var _frage: Label
var _antworten: Array[Label] = []
var _uhr: ColorRect
var _blase: ColorRect
var _hilfe: Waagenhilfe
var _welle := 0.0


func _init() -> void:
	layer = 6


func _ready() -> void:
	while fragen.size() < int(Werte.zahl("zonen", "pruefung.fragen")) + zusatz:
		var n := Spiel.zufall.randi_range(1, 5)
		if not n in fragen:
			fragen.append(n)
	_feld = Control.new()
	_feld.set_anchors_preset(Control.PRESET_FULL_RECT)
	_feld.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_feld)
	_frage = Flaechen.text("", 40)
	Flaechen.setze(_frage, Flaechen.Anker.MITTE, 460, 440, 1000, 60)
	_feld.add_child(_frage)
	for i in 3:
		var l := Flaechen.text("", 32)
		Flaechen.setze(l, Flaechen.Anker.MITTE, 560, 510 + i * 48, 800, 44)
		_feld.add_child(l)
		_antworten.append(l)
	_uhr = ColorRect.new()
	_uhr.color = Flaechen.GELB
	Flaechen.setze(_uhr, Flaechen.Anker.MITTE, 660, 662, 600, 10)
	_feld.add_child(_uhr)
	var rohr := ColorRect.new()
	rohr.color = Color("#2d3a20")
	Flaechen.setze(rohr, Flaechen.Anker.UNTEN_MITTE, 760, 686, 400, 34)
	_feld.add_child(rohr)
	var mitte := ColorRect.new()
	mitte.color = Color("#f7efe2")
	mitte.position = Vector2(168, 0)
	mitte.size = Vector2(64, 34)
	rohr.add_child(mitte)
	_blase = ColorRect.new()
	_blase.color = Color("#9be23c")
	_blase.size = Vector2(36, 26)
	_blase.position = Vector2(182, 4)
	rohr.add_child(_blase)
	_hilfe = Waagenhilfe.new()
	_hilfe.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hilfe.size = Vector2(400, 34)
	rohr.add_child(_hilfe)
	_frage.visible = false
	_uhr.visible = false


func _physics_process(delta: float) -> void:
	if Spiel.szene != null:
		return
	if _nachspiel > 0.0:
		_nachspiel -= delta
		if _nachspiel <= 0.0:
			fertig.emit(_bestanden)
			queue_free()
		return
	if waage.schritt(delta, Spiel.koerper.pegel):
		Ton.spiele("koerper_faellt")
		zaehle_fehler()
	Spiel.fistus.kippen_extra = waage.neigung
	_blase.position.x = 182.0 - waage.neigung / Werte.zahl("zonen", "pruefung.kippt") * 180.0
	_hilfe.zeige(waage.neigung)
	_lasse_schwimmen(delta)
	if _vorbei:
		return
	_zeit += delta
	if _nummer < 0:
		if _zeit >= vorlauf:
			_stelle(0)
		return
	var frist := Werte.zahl("zonen", "pruefung.frage")
	_uhr.size.x = 600.0 * maxf(1.0 - _zeit / frist, 0.0)
	if not _beantwortet:
		for i in 3:
			if Input.is_action_just_pressed(ANTWORTEN[i]):
				antworte(i)
				break
		if not _beantwortet and not _vorbei and _zeit >= frist:
			_beantwortet = true
			_leere()
			zaehle_fehler()
	if not _vorbei and _beantwortet and _zeit >= Werte.zahl("zonen", "pruefung.mustern"):
		if _nummer + 1 < fragen.size():
			_stelle(_nummer + 1)
		else:
			_beende(true)


## Ab 80 % schwimmen die Antworten und stehen doppelt da
func _lasse_schwimmen(delta: float) -> void:
	_welle += delta
	var stark := 1.0 if Lallen.stufe(Spiel.koerper.pegel) >= 4 else 0.0
	for i in _antworten.size():
		var l := _antworten[i]
		if not l.has_meta("ort"):
			l.set_meta("ort", l.position)
		l.position = l.get_meta("ort") + Vector2(sin(_welle * 1.7 + i * 2.1) * 26.0, sin(_welle * 2.6 + i * 1.3) * 7.0) * stark
		l.modulate.a = 1.0 - 0.25 * stark
		l.add_theme_color_override("font_shadow_color", Color(Flaechen.HELL, 0.45 * stark))
		l.add_theme_constant_override("shadow_offset_x", roundi(9.0 + 5.0 * sin(_welle * 1.1)))
		l.add_theme_constant_override("shadow_offset_y", 5)


func _stelle(nummer: int) -> void:
	_nummer = nummer
	_zeit = 0.0
	_beantwortet = false
	var f := fragen[nummer]
	var wer: Node3D = Spiel.zone.sprecher.get("Jannik" if nummer % 2 == 0 else "Kai")
	Ereignisse.sprechblase.emit(wer, Texte.text("tuer.frage_%d" % f), 4.0)
	_frage.text = Texte.text("tuer.frage_%d" % f)
	_frage.visible = true
	_uhr.visible = true
	var texte := Texte.alle("tuer.antwort_%d" % f)
	var reihe := [0, 1, 2]
	for i in range(2, 0, -1):
		var j := Spiel.zufall.randi_range(0, i)
		var k: int = reihe[i]
		reihe[i] = reihe[j]
		reihe[j] = k
	richtig = reihe.find(0)
	for i in 3:
		_antworten[i].text = "%s  %s" % [Texte.tastenname_fuer(ANTWORTEN[i]), Lallen.antwort(texte[reihe[i]], Spiel.koerper.pegel)]
		_antworten[i].set_meta("satz", texte[reihe[i]])


func _leere() -> void:
	_frage.visible = false
	for l in _antworten:
		l.text = ""


func antworte(i: int) -> void:
	if _beantwortet or _vorbei or _nummer < 0:
		return
	_beantwortet = true
	Spiel.fistus.sagt(_antworten[i].get_meta("satz"))
	_leere()
	if i != richtig:
		zaehle_fehler()


## Falsche oder keine Antwort, Umkippen, Rülpser, nasse Hose, Beleidigen
func zaehle_fehler() -> void:
	if _vorbei:
		return
	fehler += 1
	if fehler >= int(Werte.zahl("zonen", "pruefung.fehler")):
		_beende(false)
	else:
		Ereignisse.sprechblase.emit(Spiel.zone.sprecher.get("Jannik"), Texte.zufall("tuersteher.warnung"), 0.0)


func wartet_auf_antwort() -> bool:
	return _nummer >= 0 and not _beantwortet and not _vorbei


func _beende(bestanden: bool) -> void:
	_vorbei = true
	_bestanden = bestanden
	_nachspiel = 0.8
	_feld.visible = false


func _exit_tree() -> void:
	if Spiel.fistus:
		Spiel.fistus.kippen_extra = 0.0


## Sagt neben der Waage, womit man sie hält: links eine Maus, an beiden Enden Pfeile, rechts der Satz.
## Der Pfeil, in dessen Richtung die Maus jetzt muss, leuchtet.
class Waagenhilfe extends Control:
	const RUHIG := 5.0

	var _neigung := 0.0
	var _uhr := 0.0

	func zeige(neigung: float) -> void:
		_neigung = neigung
		_uhr += get_physics_process_delta_time()
		queue_redraw()

	## -1 links, 1 rechts, 0: steht gerade
	func richtung() -> int:
		return 0 if absf(_neigung) < RUHIG else signi(roundi(_neigung))

	func _draw() -> void:
		var s := Flaechen.schrift("blase")
		var h := size.y / 2.0
		for seite: int in [-1, 1]:
			var an := richtung() == seite
			var x := (-24.0 if seite < 0 else size.x + 24.0) + (seite * 5.0 * absf(sin(_uhr * 9.0)) if an else 0.0)
			var form := PackedVector2Array([Vector2(x + seite * 15.0, h), Vector2(x - seite * 9.0, h - 15.0), Vector2(x - seite * 9.0, h + 15.0)])
			var rand := form.duplicate()
			rand.append(form[0])
			draw_polyline(rand, Color(Flaechen.DUNKEL, 0.9), 7.0, true)
			draw_colored_polygon(form, Flaechen.GELB if an else Color(Flaechen.HELL, 0.45))
		# Eine Computermaus, die hin und her rutscht
		var m := Vector2(-78.0 + sin(_uhr * 4.0) * 6.0, h)
		draw_style_box(Flaechen.kasten(Flaechen.HELL, Flaechen.DUNKEL, 13, 3), Rect2(m - Vector2(14, 21), Vector2(28, 42)))
		draw_line(m + Vector2(0, -19), m + Vector2(0, -4), Flaechen.DUNKEL, 3.0)
		draw_line(m + Vector2(-13, -4), m + Vector2(13, -4), Flaechen.DUNKEL, 3.0)
		var text := Texte.text("pruefung.waage")
		draw_string_outline(s, Vector2(size.x + 58.0, h + 9.0), text, HORIZONTAL_ALIGNMENT_LEFT, -1, 26, 10, Flaechen.DUNKEL)
		draw_string(s, Vector2(size.x + 58.0, h + 9.0), text, HORIZONTAL_ALIGNMENT_LEFT, -1, 26, Flaechen.GELB if richtung() != 0 else Flaechen.HELL)
