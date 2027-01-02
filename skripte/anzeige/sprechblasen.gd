class_name Sprechblasen
extends Control
## Blasen über den Köpfen, am Bildrand, links über dem Porträt für Fistus und die rote der Krawatte.

const HOECHSTENS := 3

var _fremde: Array[Dictionary] = []
var _eigene: PanelContainer
var _eigene_rest := 0.0
## Was schon im Bild steht: Porträt, Aufgabe, Tasten. Dort liegt nie eine Blase.
var sperren: Array[Rect2] = []

## Blondie und die brüllende Krawatte, nur im Trip
var im_trip := Tripblasen.new()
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
	add_child(im_trip)
	Ereignisse.sprechblase.connect(_bei_blase)
	Ereignisse.krawatte.connect(_bei_krawatte)


static func dauer_fuer(text: String) -> float:
	return 1.6 + 0.045 * Texte.mit_tasten(text).length()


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
	# Der Riesenkopf spricht in Gelb und größer
	var ton: Color = wer.get("blasenfarbe") if "blasenfarbe" in wer else Flaechen.HELL
	var p := Flaechen.blase(26 if ton == Flaechen.HELL else 34, ton, Flaechen.DUNKEL)
	add_child(p)
	Flaechen.fuelle(p, text, 460 if ton == Flaechen.HELL else 620)
	_fremde.append({"wer": wer, "rest": dauer, "feld": p, "rang": rang, "ton": ton})
	Ton.rede(wer, text, dauer)


## Breite der Blase einer Figur in Einheiten der Anzeige, 0 ohne Blase
func breite_bei(wer: Node) -> float:
	for b in _fremde:
		if b.rest > 0.0 and b.wer == wer:
			return b.feld.size.x
	return 0.0


func _rang(wer: Node3D) -> int:
	if "blasenfarbe" in wer:
		return 4
	if wer is Kaempfer:
		if wer.ist_boss:
			return 3
		return 2 if not wer.kennung.is_empty() else 1
	return 1


func _bei_krawatte(text: String, dauer: float) -> void:
	# Im Trip schreit sie nebenan schon Blondie an, zweimal zugleich redet sie nicht.
	# In einer Szene schweigt sie, auch wenn jemand anderes sie reden lassen will.
	if im_trip.krawatte.visible or Spiel.szene != null:
		return
	_krawatte_rest = dauer
	_krawatte.visible = not text.is_empty()
	Flaechen.fuelle(_krawatte, text, 560)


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
	# Links neben Leber und Porträt
	_eigene.position = Vector2(size.x / 2.0 - 310.0 - _eigene.size.x, minf(size.y - 120.0, bildfeld().end.y) - _eigene.size.y)
	_krawatte_rest -= delta
	_krawatte.visible = _krawatte_rest > 0.0
	if im_trip.krawatte.visible:
		_krawatte_rest = 0.0
		_krawatte.visible = false
	# Links unter dem Zielpunkt, wo sie sich aufrichtet. Die Bildmitte bleibt frei.
	_krawatte.position = Vector2(size.x / 2.0 - 96.0 - _krawatte.size.x, size.y - (410.0 if Spiel.kampf.laeuft() else 450.0) - _krawatte.size.y)
	# Bei der Überdosis steht dort der große Kasten, dann rückt sie daneben
	if Spiel.koerper.schaeumt:
		_krawatte.position.x = minf(_krawatte.position.x, size.x / 2.0 - Schaum.FELD.size.x / 2.0 - 16.0 - _krawatte.size.x)
	var belegt := sperren.duplicate()
	for b: Control in [_eigene, _krawatte]:
		if b.visible:
			belegt.append(b.get_rect())
	belegt.append_array(im_trip.belegt())
	# Wichtige zuerst, sie bekommen den besten Platz
	_fremde.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.rang > b.rang)
	for b in _fremde:
		b.rest -= delta
		if b.rest <= 0.0 or not is_instance_valid(b.wer):
			b.rest = 0.0
			b.feld.queue_free()
			continue
		_platziere(b, belegt, delta)
		belegt.append(b.feld.get_rect())
	_fremde = _fremde.filter(func(b: Dictionary) -> bool: return b.rest > 0.0)
	queue_redraw()


## Wo Blasen liegen dürfen. In einer Zwischenszene endet das an den schwarzen Balken, sie würden den Text abschneiden.
func bildfeld() -> Rect2:
	var s := Spiel.szene as Zwischenszene
	var rand := size.y * Zwischenszene.BALKEN if s and s.balken else 0.0
	return Rect2(20, 20.0 + rand, size.x - 40.0, size.y - 60.0 - rand * 2.0)


## Über dem Kopf. Steht er am oder über dem Bildrand, bleibt die Blase im Bild auf seiner Höhe.
## Nur wer hinter Fistus steht, spricht vom linken oder rechten Rand.
func _platziere(b: Dictionary, belegt: Array[Rect2], delta: float) -> void:
	var k := get_viewport().get_camera_3d()
	if k == null:
		return
	var kopf: Vector3 = b.wer.kopf() if b.wer.has_method("kopf") else b.wer.global_position + Vector3.UP * 2.0
	var g: Vector2 = b.feld.size
	var bild := bildfeld()
	var im_raum := k.global_basis.inverse() * (kopf - k.global_position)
	var soll := Vector2.ZERO
	# Knapp hinter der Kamera springt nichts hin und her
	b.vorn = im_raum.z < (0.35 if b.get("vorn", false) else -0.15)
	if b.vorn:
		im_raum.z = minf(im_raum.z, -0.15)
		var ort := k.unproject_position(k.global_transform * im_raum)
		# Steht er so dicht davor, dass der Kopf über dem Bild liegt, zählt die Richtung dorthin
		if ort.y < 0.0:
			ort = size / 2.0 + (ort - size / 2.0) * (size.y / 2.0) / (size.y / 2.0 - ort.y)
		soll = Vector2(ort.x - g.x / 2.0, minf(ort.y - g.y - 22.0, size.y - 480.0))
		if b.wer is Huckepack:
			# Über Janniks Kopf sitzt Kai, also steht sein Satz daneben
			soll = Vector2(k.unproject_position(kopf + k.global_basis.x * 0.6).x, ort.y - g.y / 2.0)
	else:
		b.seite = signf(im_raum.x) if absf(im_raum.x) > 0.4 or not b.has("seite") else b.seite
		soll = Vector2(bild.position.x if b.seite < 0.0 else bild.end.x - g.x, 330.0)
	soll = soll.clamp(bild.position, bild.end - g)
	if b.has("ort"):
		soll = (b.ort as Vector2).lerp(soll, 1.0 - exp(-delta * 16.0))
	b.ort = Flaechen.weiche_aus(Rect2(soll, g), belegt, bild).position
	b.feld.position = (b.ort as Vector2).round()


## Kleiner Zipfel von jeder Blase zu dem, der spricht
func _draw() -> void:
	var k := get_viewport().get_camera_3d()
	if k == null:
		return
	for b in _fremde:
		if b.rest <= 0.0 or not is_instance_valid(b.wer) or not is_instance_valid(b.feld):
			continue
		var r: Rect2 = b.feld.get_rect()
		var kopf: Vector3 = b.wer.kopf() if b.wer.has_method("kopf") else b.wer.global_position + Vector3.UP * 2.0
		var im_raum := k.global_basis.inverse() * (kopf - k.global_position)
		var ziel := Vector2(-400.0 if im_raum.x < 0.0 else size.x + 400.0, r.get_center().y)
		if im_raum.z < -0.15:
			ziel = k.unproject_position(kopf)
		_zipfel(r, ziel, b.ton)
	if _krawatte.visible:
		_zipfel(_krawatte.get_rect(), Vector2(size.x / 2.0 - 190.0, size.y - 360.0), Flaechen.ROT)
	if _eigene.visible:
		_zipfel(_eigene.get_rect(), Vector2(size.x / 2.0 - 160.0, size.y - 130.0), Flaechen.HELL)


func _zipfel(r: Rect2, ziel: Vector2, ton: Color) -> void:
	zipfel_auf(self, r, ziel, ton)


static func zipfel_auf(bild: Control, r: Rect2, ziel: Vector2, ton: Color) -> void:
	var z := zipfel(r, ziel)
	if z.is_empty():
		return
	var an: Vector2 = z[0]
	var weg: Vector2 = z[1]
	var q: Vector2 = z[2]
	var zurueck := weg.normalized() * 6.0
	bild.draw_colored_polygon(PackedVector2Array([an - q * 1.45 - zurueck, an + weg * 1.3, an + q * 1.45 - zurueck]), Flaechen.DUNKEL)
	bild.draw_colored_polygon(PackedVector2Array([an - q * 0.9 - zurueck, an + weg, an + q * 0.9 - zurueck]), ton)


## Ansatz am Rand der Blase, Weg zur Spitze und halbe Breite. Leer heißt: Dafür ist kein Platz.
static func zipfel(r: Rect2, ziel: Vector2) -> Array[Vector2]:
	if r.has_point(ziel):
		return []
	var an := ziel.clamp(r.position + Vector2(30, 0), r.end - Vector2(30, 0))
	# Auch wer weit seitlich knapp über der Kante steht, bekommt ihn an die Seite: Oben würde er zu einem Strich
	var waagerecht := ziel.y >= r.position.y and ziel.y <= r.end.y or (ziel.x < r.position.x or ziel.x > r.end.x) and absf(ziel.x - an.x) > 3.0 * absf(ziel.y - an.y)
	if waagerecht:
		an = Vector2(r.position.x if ziel.x < r.position.x else r.end.x, clampf(ziel.y, r.position.y + 16.0, r.end.y - 16.0))
	var weg := (ziel - an).limit_length(24.0)
	var q := Vector2(0, 11) if waagerecht else Vector2(13, 0)
	if weg.length() < 6.0 or absf(q.normalized().cross(weg.normalized())) < 0.25:
		return []
	return [an, weg, q]


## Alle sichtbaren Blasen, damit keine Marke darauf liegt
func belegt() -> Array[Rect2]:
	var liste: Array[Rect2] = im_trip.belegt()
	for b: Control in [_eigene, _krawatte]:
		if b.visible:
			liste.append(b.get_rect())
	for b in _fremde:
		if b.rest > 0.0 and is_instance_valid(b.feld):
			liste.append(b.feld.get_rect())
	return liste


func leere() -> void:
	for b in _fremde:
		b.feld.hide()
		b.feld.queue_free()
	_fremde.clear()
	_spaeter.clear()
	_eigene_rest = 0.0
	_krawatte_rest = 0.0
	im_trip.leere()
	_eigene.visible = false
	_krawatte.visible = false
	queue_redraw()
