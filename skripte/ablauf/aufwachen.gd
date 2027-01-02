class_name Aufwachen
extends Zwischenszene
## Nach dem Abspann kommt Fistus in der Chill-Ecke zu sich, neben ihm Harry und der Mann im Bananenkostüm. Es gibt Frühstück.
## Die Szene spielt im echten Club mit den echten Gästen, danach geht es ohne Schnitt im freien Spiel weiter.

## Beginn der Einstellungen: liegt, die beiden, von der Seite, trinkt mit, zurück in den Kopf
const SCHNITTE := [0.0, 3.6, 7.6, 10.4, 13.0]
const DAUER := 14.4
## Wann welcher Satz kommt
const SAETZE := [2.7, 5.2, 7.7, 9.2, 11.2]
const SAGT := {"Harry": "raucher", "Bananenmann": "banane", "Fistus": "fistus"}
## Lider: Sekunde und wie weit sie offen sind
const LIDER := [[0.0, 0.0], [0.9, 0.0], [1.2, 0.3], [1.5, 0.02], [1.9, 0.5], [2.15, 0.06], [2.6, 0.85], [2.75, 0.4], [3.0, 1.0]]
## Die Flasche rutscht quer über den Tisch
const RUTSCH_AB := 8.0
const RUTSCH_BIS := 8.7
const VON := Vector3(12.12, 0.52, 8.72)
const NACH := Vector3(11.42, 0.52, 8.34)
const SITZT := Vector3(10.78, 0.02, 8.4)

var _kamera: Camera3D
var _figur: Figur
var _arm: Klebearm
var _flasche: Node3D
var _licht: OmniLight3D
var _lider: Lider
var _text: Label
var _teil := -1
var _satz := 0
var _saetze: Array[String] = []
var _wach: Array[Node] = []
var _getan := {}


func _init() -> void:
	super()
	kennung = "aufwachen"


func darf_ueberspringen() -> bool:
	return true


func _spiele() -> void:
	var z := Spiel.zone
	var f := Spiel.fistus
	f.global_position = SITZT
	f.rotation.y = -PI / 2.0
	f.figur.visible = false
	z.frei.fertig_machen()
	# Das Spiel ruht, aber die Party nicht
	for k in f.get_tree().get_nodes_in_group("figuren"):
		if k is Gast and k.figur:
			_wach.append(k.figur)
	_wach.append(z.menge)
	for n in _wach:
		n.process_mode = Node.PROCESS_MODE_ALWAYS
	_kamera = Camera3D.new()
	_kamera.near = 0.03
	_kamera.cull_mask = Aussehen.AUSSEN
	z.add_child(_kamera)
	_kamera.make_current()
	_figur = Ende.figur()
	z.add_child(_figur)
	_figur.position = SITZT
	_figur.rotation.y = -PI / 2.0
	_figur.grundhaltung = "boden_sitzen"
	_figur.mimik.ruhe = "weggetreten"
	_arm = Klebearm.new()
	_figur.skelett.add_child(_arm)
	_arm.kraft["Right"] = 0.0
	_flasche = Sache.hole_netz("flasche_braun")
	z.add_child(_flasche)
	_flasche.position = VON
	_flasche.visible = false
	_licht = OmniLight3D.new()
	_licht.light_color = Color("#ffb878")
	_licht.light_energy = 1.5
	_licht.omni_range = 4.5
	z.add_child(_licht)
	_licht.position = Vector3(11.9, 2.1, 7.6)
	_lider = Lider.new()
	_lider.set_anchors_preset(Control.PRESET_FULL_RECT)
	_lider.mouse_filter = Control.MOUSE_FILTER_IGNORE
	flaeche.add_child(_lider)
	_text = Flaechen.text("", 46)
	Flaechen.setze(_text, Flaechen.Anker.MITTE, 260, 760, 1400, 180)
	flaeche.add_child(_text)
	_saetze.assign(Texte.alle("szene.aufwachen"))
	if z.war_schon_dran("raucher"):
		_saetze[0] = Texte.text("szene.aufwachen_tot")
	if z.war_schon_dran("banane"):
		_saetze[1] = Texte.text("szene.aufwachen_banane")
	Ton.musik("techno")
	Ton.musikfilter(500.0)
	Ton.stimme(f, "jammern")
	_schritt(0.0)


func _wer(kennung_: String) -> Feiernder:
	return Spiel.zone.frei.feiernde.get(kennung_)


func _einmal(was: String, ab: float) -> bool:
	if zeit < ab or _getan.has(was):
		return false
	_getan[was] = true
	return true


func _sprich() -> void:
	if _satz >= SAETZE.size() or zeit < SAETZE[_satz]:
		return
	var teile := _saetze[_satz].split(": ", true, 1)
	_satz += 1
	_text.text = teile[1]
	var kennung_: String = SAGT[teile[0]]
	var wer: Node = Spiel.fistus if kennung_ == "fistus" else _wer(kennung_)
	if wer == null:
		return
	Ton.rede(wer, teile[1])
	var figur: Figur = _figur if kennung_ == "fistus" else wer.figur
	figur.mimik.zeige("reden", 1.8)


func _schritt(_delta: float) -> void:
	var n := 0
	for i in SCHNITTE.size():
		if zeit >= SCHNITTE[i]:
			n = i
	if n != _teil:
		_teil = n
		_schneide(n)
	_lider.offen = _offen(zeit)
	# Hier reden nur die drei am Tisch
	Spiel.zone.anzeige.blasen.leere()
	_figur.laufe(0.0)
	_sprich()
	_handle()
	match n:
		0: _liegt(zeit)
		1: _die_beiden(zeit - SCHNITTE[1])
		2: _von_der_seite(zeit - SCHNITTE[2])
		3: _trinkt(zeit - SCHNITTE[3])
		4: _in_den_kopf((zeit - SCHNITTE[4]) / (DAUER - SCHNITTE[4]))
	if zeit >= DAUER:
		ende()


static func _offen(t: float) -> float:
	for i in range(1, LIDER.size()):
		if t < LIDER[i][0]:
			return smoothstep(0.0, 1.0, (t - LIDER[i - 1][0]) / (LIDER[i][0] - LIDER[i - 1][0])) * (LIDER[i][1] - LIDER[i - 1][1]) + LIDER[i - 1][1]
	return 1.0


func _schneide(n: int) -> void:
	# Mit seinen Augen sieht er sich selbst nicht
	_figur.visible = n >= 2
	match n:
		1:
			Ton.musikfilter(0.0)
			_lasse("raucher", "rauchen", 2.6)
			_lasse("banane", "trinken", 2.2)
		3:
			_lasse("raucher", "auslachen", 1.8)
			_lasse("banane", "zuprosten", 2.2)


func _lasse(wer: String, was: String, dauer: float) -> void:
	var g := _wer(wer)
	if g and g.figur:
		g.figur.spiele(was, dauer, "oben")


## Harry schiebt ihm eine Flasche über den Tisch, er fängt sie und trinkt mit
func _handle() -> void:
	if _einmal("schiebt", RUTSCH_AB - 0.25):
		_lasse("raucher", "schieben", 0.8)
		_flasche.visible = true
	if _einmal("rutscht", RUTSCH_AB):
		Ton.spiele("flasche_abgestellt", VON)
	var s := clampf((zeit - RUTSCH_AB) / (RUTSCH_BIS - RUTSCH_AB), 0.0, 1.0)
	s = 1.0 - pow(1.0 - s, 2.0)
	if not _getan.has("greift"):
		_flasche.position = VON.lerp(NACH, s)
		_flasche.rotation = Vector3(0, s * 7.0, sin(s * PI) * 0.12)
		_arm.ziele["Left"] = NACH + Vector3(-0.06, 0.13, 0.0)
		_arm.finger["Left"] = Vector3(1, 0.1, 0)
		_arm.kraft["Left"] = smoothstep(RUTSCH_AB, RUTSCH_BIS, zeit)
	if _einmal("greift", RUTSCH_BIS + 0.35):
		_arm.kraft["Left"] = 0.0
		_flasche.visible = false
		_figur.in_hand(Sache.hole_netz("flasche_braun"), "Left")
		_figur.mimik.ruhe = "froh"
		Ton.spiele("nehmen", NACH)
	if _einmal("trinkt", SCHNITTE[3] + 0.15):
		_figur.spiele("trinken", 1.5, "oben")
		Ton.spiele("gluckern")
	if _einmal("ruelpst", SCHNITTE[3] + 1.9):
		Ton.stimme(Spiel.fistus, "ruelpsen")
		_figur.halte_oben("faeuste_hoch")


func _schau(von: Vector3, nach: Vector3, feld: float, roll := 0.0) -> void:
	_kamera.fov = feld
	_kamera.look_at_from_position(von + Vector3(sin(zeit * 0.9), sin(zeit * 1.3), 0) * 0.012, nach)
	_kamera.rotate_object_local(Vector3.BACK, roll)


## Erst die Decke, dann kippt der Kopf nach vorn, bis zwei Gesichter im Bild sind
func _liegt(t: float) -> void:
	var s := smoothstep(1.9, 3.4, t)
	var schwankt := sin(t * 1.7) * 0.12 * (1.0 - s * 0.7)
	_schau(SITZT + Vector3(-0.35, 0.42, 0).lerp(Vector3(0.15, 1.05, 0), s), SITZT + Vector3(1.6, 3.6, -0.5).lerp(Vector3(2.8, 0.85, 0), s), lerpf(66.0, 56.0, s), lerpf(0.55, 0.05, s) + schwankt)


func _die_beiden(t: float) -> void:
	_schau(SITZT + Vector3(0.35, 1.05, 0.0).lerp(Vector3(0.75, 1.1, 0.0), t / 4.0), Vector3(13.4, 0.92, 8.4), 50.0, sin(zeit * 1.1) * 0.03)


func _von_der_seite(t: float) -> void:
	_schau(Vector3(11.7, 1.3, 5.75).lerp(Vector3(11.5, 1.2, 6.05), t / 2.8), Vector3(12.05, 0.68, 8.5), 56.0)


func _trinkt(t: float) -> void:
	_schau(Vector3(12.35, 1.0, 7.75).lerp(Vector3(12.1, 1.02, 7.95), t / 2.6), SITZT + Vector3(0.05, 0.82, 0.05), 48.0)


## Von hinten durch seinen Kopf, dabei steht er auf
func _in_den_kopf(s: float) -> void:
	s = smoothstep(0.0, 1.0, s)
	var auge := Spiel.fistus.kamera.global_position
	_schau((SITZT + Vector3(-1.9, 1.75, 0.55)).lerp(auge, s), auge + Vector3(2.5, lerpf(-0.7, 0.0, s), 0), lerpf(56.0, Spiel.fistus.kamera.fov, s))
	if _kamera.global_position.distance_to(auge) < 0.9:
		_figur.visible = false


func _ergebnis() -> void:
	Ton.musikfilter(0.0)
	Ton.musik("techno")
	for n in _wach:
		if is_instance_valid(n):
			n.process_mode = Node.PROCESS_MODE_INHERIT
	for n: Node in [_figur, _flasche, _licht, _kamera]:
		if is_instance_valid(n):
			n.queue_free()
	var f := Spiel.fistus
	if is_instance_valid(f):
		f.figur.visible = true
		f.kamera.make_current()
		f.neigung = 0.0
		Spiel.koerper.wirke("bier")


## Zwei Lider mit rundem Rand, dazwischen ein verklebter Blick
class Lider extends Control:
	var offen := 0.0:
		set(w):
			if w != offen:
				offen = w
				queue_redraw()

	func _draw() -> void:
		if offen >= 1.0:
			return
		var g := size
		for oben: bool in [true, false]:
			for schicht in 3:
				# Der Rand ist weich: drei Lagen, die äußerste blass
				var weit := offen * (1.0 + (2 - schicht) * 0.0) * 0.62 - (2 - schicht) * 0.02
				var p := PackedVector2Array()
				for i in 25:
					var x := i / 24.0
					var bogen := weit * sin(x * PI) * 1.05 + weit * 0.12
					var y := 0.5 - bogen if oben else 0.5 + bogen * 0.85
					p.append(Vector2(x * g.x, y * g.y))
				p.append(Vector2(g.x, -10 if oben else g.y + 10))
				p.append(Vector2(0, -10 if oben else g.y + 10))
				if Geometry2D.triangulate_polygon(p).is_empty():
					continue
				draw_colored_polygon(p, Color(0.07, 0.015, 0.03, [0.35, 0.6, 1.0][schicht]))
