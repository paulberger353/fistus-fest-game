class_name Sprechblasen
extends Control
## Blasen über den Köpfen, am Bildrand, links über dem Porträt für Fistus und die rote der Krawatte.

const HOECHSTENS := 3

var _fremde: Array[Dictionary] = []
var _eigene: PanelContainer
var _eigene_rest := 0.0
## Neben dem Zielpunkt stehen Tasten, die Blase der Krawatte weicht nach unten aus
var tasten_da := false

var _krawatte: PanelContainer
var _krawatte_rest := 0.0
## Noch folgende Teile laufender Gespräche: rest, wer, text, dauer
var _spaeter: Array[Dictionary] = []


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_eigene = Flaechen.blase(28, Flaechen.HELL, Flaechen.DUNKEL)
	_krawatte = Flaechen.blase(30, Flaechen.ROT, Color("#ffe9d8"))
	for b: Control in [_eigene, _krawatte]:
		b.visible = false
		add_child(b)
	Ereignisse.sprechblase.connect(_bei_blase)
	Ereignisse.krawatte.connect(_bei_krawatte)


static func dauer_fuer(text: String) -> float:
	return 1.6 + 0.045 * text.length()


## Teile eines Gesprächs kommen nacheinander, jeder bei seinem Sprecher.
func _bei_blase(wer: Node3D, text: String, dauer: float) -> void:
	var wartet := 0.0
	for teil in Texte.dialog(text):
		var sprecher := wer
		if not teil.wer.is_empty() and Spiel.zone:
			sprecher = Spiel.zone.sprecher.get(teil.wer, wer)
			if teil.wer == "Fistus":
				sprecher = Spiel.fistus
		# Die Blase bleibt, bis der Satz zu Ende gesprochen ist
		var gesprochen: float = Ton.satzdauer(sprecher, teil.text)
		var d := maxf(dauer if dauer > 0.0 else dauer_fuer(teil.text), gesprochen + 0.3)
		if wartet <= 0.0:
			_zeige(sprecher, teil.text, d)
		else:
			_spaeter.append({"rest": wartet, "wer": sprecher, "text": teil.text, "dauer": d})
		wartet += maxf(d * 0.85, gesprochen + 0.1)


func _zeige(wer: Node3D, text: String, dauer: float) -> void:
	if not is_instance_valid(wer):
		return
	var satz := text
	if wer is Fistus:
		# Die Antworten bei der Türprüfung haben eine eigene Regel
		if not wer.in_pruefung:
			text = Lallen.lalle(text, Spiel.koerper.pegel)
		Flaechen.fuelle(_eigene, text, 520)
		_eigene_rest = dauer
		Ton.rede(wer, text, dauer, satz)
		return
	for b in _fremde:
		if b.wer == wer:
			b.rest = 0.0
	var rang := _rang(wer)
	var da := _fremde.filter(func(b: Dictionary) -> bool: return b.rest > 0.0)
	if da.size() >= HOECHSTENS:
		da.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.rang < b.rang)
		if da[0].rang > rang:
			return
		da[0].rest = 0.0
	var p := Flaechen.blase(26, Flaechen.HELL, Flaechen.DUNKEL)
	add_child(p)
	Flaechen.fuelle(p, text, 460)
	_fremde.append({"wer": wer, "rest": dauer, "feld": p, "rang": rang})
	Ton.rede(wer, text, dauer)


## Breite der Blase einer Figur in Einheiten der Anzeige, 0 ohne Blase
func breite_bei(wer: Node) -> float:
	for b in _fremde:
		if b.rest > 0.0 and b.wer == wer:
			return b.feld.size.x
	return 0.0


func _rang(wer: Node3D) -> int:
	if wer is Kaempfer:
		if wer.ist_boss:
			return 3
		return 2 if not wer.kennung.is_empty() else 1
	return 1


func _bei_krawatte(text: String, dauer: float) -> void:
	_krawatte_rest = dauer
	_krawatte.visible = not text.is_empty()
	Flaechen.fuelle(_krawatte, text, 760)


func _process(delta: float) -> void:
	if get_tree().paused and Spiel.szene == null:
		return
	for s in _spaeter:
		s.rest -= delta
		if s.rest <= 0.0 and is_instance_valid(s.wer):
			if not (s.wer is Kaempfer and s.wer.liegt):
				_zeige(s.wer, s.text, s.dauer)
	_spaeter = _spaeter.filter(func(s: Dictionary) -> bool: return s.rest > 0.0)
	_eigene_rest -= delta
	_eigene.visible = _eigene_rest > 0.0
	# Über den Balken, sonst verdeckt ein langer Satz die Wut
	_eigene.position = Vector2(size.x / 2.0 - 710.0 + (520.0 - _eigene.size.x), size.y - 225.0 - _eigene.size.y)
	_krawatte_rest -= delta
	_krawatte.visible = _krawatte_rest > 0.0
	var tief := 310.0 if Spiel.kampf.laeuft() or tasten_da else 440.0
	_krawatte.position = Vector2((size.x - _krawatte.size.x) / 2.0, size.y - tief - _krawatte.size.y)
	var rand := [0, 0]
	for b in _fremde:
		b.rest -= delta
		if b.rest <= 0.0 or not is_instance_valid(b.wer):
			b.rest = 0.0
			b.feld.queue_free()
			continue
		_platziere(b, rand)
	_fremde = _fremde.filter(func(b: Dictionary) -> bool: return b.rest > 0.0)


func _platziere(b: Dictionary, rand: Array) -> void:
	var k := get_viewport().get_camera_3d()
	if k == null:
		return
	var kopf: Vector3 = b.wer.kopf() if b.wer.has_method("kopf") else b.wer.global_position + Vector3.UP * 2.0
	var g: Vector2 = b.feld.size
	var ort := k.unproject_position(kopf)
	if not k.is_position_behind(kopf) and ort.x > 20.0 and ort.x < size.x - 20.0 and ort.y > 0.0 and ort.y < size.y:
		b.feld.position = Vector2(clampf(ort.x - g.x / 2.0, 10.0, size.x - g.x - 10.0), clampf(ort.y - g.y - 14.0, 100.0, size.y - 480.0))
		return
	var rechts := k.global_basis.inverse() * (kopf - k.global_position)
	var seite := 1 if rechts.x > 0.0 else 0
	var y: float = 310.0 + 140.0 * mini(rand[seite], 2)
	rand[seite] += 1
	b.feld.position = Vector2(size.x - g.x - 40.0 if seite == 1 else 40.0, y)


func leere() -> void:
	for b in _fremde:
		b.feld.queue_free()
	_fremde.clear()
	_spaeter.clear()
	_eigene_rest = 0.0
	_krawatte_rest = 0.0
