class_name Wegweiser
extends Control
## Kleine Zeichen im Bild für das, was gerade zählt: Aufgabe gold, wütende Gegner rot, Türen türkis,
## Heilendes grün (nur wenn Leben fehlt) und Waffen gelb (nur im Kampf mit leerer Hand).
## Sie blinken nicht. Liegt die Aufgabe oder ein naher Gegner außerhalb des Bilds, zeigt ein Pfeil am Rand die Richtung.

const TOENE := {"aufgabe": Color("#ffc93d"), "gegner": Color("#ff4b3a"), "tuer": Color("#4fe0d6"), "zu": Color("#a59cb0"), "heilt": Color("#6be892"), "waffe": Color("#ffb83d")}
const TAKT := 0.12

## Schon gezeichnete Pfeile, damit keine zwei aufeinander liegen
var _pfeile: Array[Rect2] = []
## Schon gezeichnete Marken: art und feld
var _marken: Array[Dictionary] = []

## Texte, Blasen und Porträt, dort liegt nie eine Marke
var sperren: Array[Rect2] = []

var _zeichen: Array[Dictionary] = []
var _rest := 0.0


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)


func zeige(f: Fistus, frei: bool, delta: float) -> void:
	_rest -= delta
	if _rest <= 0.0:
		_rest = TAKT
		_zeichen = _suche(f) if frei else ([] as Array[Dictionary])
	queue_redraw()


## Alle Zeichen: art, ort
func _suche(f: Fistus) -> Array[Dictionary]:
	var liste: Array[Dictionary] = []
	var zone := Spiel.zone
	var ich := f.global_position
	var ziel: Vector3 = zone.wegziel() if zone else Vector3.INF
	if ziel.is_finite() and Vector2(ziel.x - ich.x, ziel.z - ich.z).length() > 2.2:
		liste.append({"art": "aufgabe", "ort": ziel})
	for k: Kaempfer in get_tree().get_nodes_in_group("figuren"):
		if k is Gegner and k.wuetend and not k.liegt and k.is_visible_in_tree() and k.global_position.distance_to(ich) < Werte.zahl("welt", "hervorheben.gegner"):
			liste.append({"art": "gegner", "wer": k, "ort": k.kopf() + Vector3.UP * 0.35})
	var weite := Werte.zahl("welt", "hervorheben.zeichen")
	var hungrig := Spiel.koerper.leben < 70.0
	var unbewaffnet := Spiel.kampf.laeuft() and Spiel.hand == null
	var tueren := 0
	var sachen := 0
	for n: Node3D in get_tree().get_nodes_in_group("benutzbar"):
		if n is Kaempfer or n == f.haende.ziel or not n.is_visible_in_tree() or n.global_position.distance_to(ich) > weite:
			continue
		if n is Tuer:
			if not n.offen and tueren < 3 and not (n.verschlossen and n.global_position.distance_to(ich) > 4.5) and _frei(f, n.griffpunkt() + (ich - n.global_position).normalized() * 0.5):
				tueren += 1
				liste.append({"art": "zu" if n.verschlossen else "tuer", "ort": n.global_position + Vector3.UP * (n.hoehe + 0.28)})
		elif sachen < 4 and (hungrig or unbewaffnet) and not n.hinweis(f).is_empty():
			var art := ""
			if hungrig and Hervorhebung.art(n) == "heilt":
				art = "heilt"
			elif unbewaffnet and "sache" in n and n.sache is Sache and (n.sache.ist_getraenk() or n.sache.ist_waffe()):
				art = "waffe"
			if not art.is_empty() and _frei(f, n.global_position + Vector3.UP * 0.3):
				sachen += 1
				liste.append({"art": art, "ort": n.global_position + Vector3.UP * 0.42})
	return liste


## Steht keine Wand dazwischen?
func _frei(f: Fistus, ort: Vector3) -> bool:
	var a := PhysicsRayQueryParameters3D.create(f.augen(), ort, Kaempfer.EBENE_WELT)
	var t := f.get_world_3d().direct_space_state.intersect_ray(a)
	return t.is_empty() or t.position.distance_to(ort) < 0.6


func _draw() -> void:
	_pfeile.clear()
	_marken.clear()
	var k := get_viewport().get_camera_3d()
	if k == null:
		return
	var namen := schilder(k)
	# Die Aufgabe kommt zuletzt, ihre Raute steht über dem roten Zeichen
	for z: Dictionary in _zeichen.filter(func(e: Dictionary) -> bool: return e.art != "aufgabe") + _zeichen.filter(func(e: Dictionary) -> bool: return e.art == "aufgabe"):
		if z.has("wer") and not is_instance_valid(z.wer):
			continue
		var ort: Vector3 = z.wer.kopf() + Vector3.UP * 0.35 if z.has("wer") else z.ort
		var ton: Color = TOENE[z.art]
		var weit := k.global_position.distance_to(ort)
		var p := k.unproject_position(ort)
		var hinten := k.is_position_behind(ort)
		var rand := 90.0
		if hinten or p.x < rand or p.x > size.x - rand or p.y < 0.0 or p.y > size.y - 160.0:
			if z.art == "aufgabe" or (z.art == "gegner" and weit < 7.0):
				_pfeil(k, ort, ton, 1.0 if z.art == "aufgabe" else 0.8, namen)
			continue
		# Nah wird es durchsichtig, dort sieht man das Ding selbst
		ton.a = clampf((weit - 1.0) / 1.5, 0.25, 0.95)
		var g := clampf(9.0 / maxf(weit, 1.0) + 0.55, 0.6, 1.25)
		# Neben allem, was schon dasteht
		var platz := Vector2(20, 22) * g
		var text := "%d m" % roundi(weit)
		var lang := Vector2(_breite(text) + 10.0, 0) if z.art == "aufgabe" else Vector2.ZERO
		var feld := Rect2(p - platz, platz * 2.0 + lang)
		var im_weg := namen.duplicate()
		for m in _marken:
			im_weg.append(m.feld)
		feld = Flaechen.weiche_aus(ueber(feld, im_weg if z.art == "aufgabe" else namen), sperren + (im_weg if z.art == "aufgabe" else namen), Rect2(Vector2.ZERO, size), 6.0)
		_marken.append({"art": z.art, "feld": feld})
		p = feld.position + platz
		match z.art:
			"aufgabe":
				_raute(p, 13.0 * g, ton)
				_schrift(p + Vector2(18.0 * g + 4.0, 7.0), text, ton)
			"gegner":
				_winkel(p, 15.0 * g, ton)
			"tuer": _winkel(p, 11.0 * g, ton)
			"zu": _schloss(p, 9.0 * g, ton)
			"heilt": _kreuz(p, 11.0 * g, ton)
			"waffe": _winkel(p, 10.0 * g, ton)


## Rückt eine Marke nach oben, bis unter ihr kein Name und kein anderes Zeichen mehr liegt
static func ueber(feld: Rect2, im_weg: Array[Rect2]) -> Rect2:
	for i in 12:
		var hoch := feld.position.y
		for r in im_weg:
			if r.intersects(feld):
				hoch = minf(hoch, r.position.y - feld.size.y - 4.0)
		if hoch == feld.position.y:
			break
		feld.position.y = hoch
	return feld


## Wo gerade Namen über Köpfen stehen
func schilder(k: Camera3D) -> Array[Rect2]:
	var liste: Array[Rect2] = []
	for n: Label3D in get_tree().get_nodes_in_group("namen"):
		if not n.is_visible_in_tree() or k.is_position_behind(n.global_position):
			continue
		var p := k.unproject_position(n.global_position)
		var je_meter := p.distance_to(k.unproject_position(n.global_position + k.global_basis.y))
		var g := (n.font.get_string_size(n.text, HORIZONTAL_ALIGNMENT_LEFT, -1, n.font_size) + Vector2.ONE * n.outline_size) * n.pixel_size * n.global_basis.get_scale().y * je_meter
		liste.append(Rect2(p - g / 2.0, g))
	return liste


func _form(punkte: PackedVector2Array, ton: Color) -> void:
	var rand := punkte.duplicate()
	rand.append(punkte[0])
	draw_polyline(rand, Color(Flaechen.DUNKEL, ton.a * 0.85), 7.0, true)
	draw_colored_polygon(punkte, ton)


func _raute(p: Vector2, r: float, ton: Color) -> void:
	_form(PackedVector2Array([p + Vector2(0, -r * 1.25), p + Vector2(r, 0), p + Vector2(0, r * 1.25), p + Vector2(-r, 0)]), ton)
	draw_colored_polygon(PackedVector2Array([p + Vector2(0, -r * 1.25), p + Vector2(r, 0), p + Vector2(0, 0), p + Vector2(-r, 0)]), ton.lightened(0.35))


func _winkel(p: Vector2, r: float, ton: Color) -> void:
	_form(PackedVector2Array([p + Vector2(-r, -r * 0.8), p + Vector2(0, -r * 0.25), p + Vector2(r, -r * 0.8), p + Vector2(0, r * 0.75)]), ton)


func _kreuz(p: Vector2, r: float, ton: Color) -> void:
	var d := r * 0.36
	_form(PackedVector2Array([p + Vector2(-d, -r), p + Vector2(d, -r), p + Vector2(d, -d), p + Vector2(r, -d), p + Vector2(r, d), p + Vector2(d, d), p + Vector2(d, r), p + Vector2(-d, r), p + Vector2(-d, d), p + Vector2(-r, d), p + Vector2(-r, -d), p + Vector2(-d, -d)]), ton)


func _schloss(p: Vector2, r: float, ton: Color) -> void:
	draw_arc(p + Vector2(0, -r * 0.5), r * 0.62, PI, TAU, 12, Color(Flaechen.DUNKEL, ton.a), 8.0, true)
	draw_arc(p + Vector2(0, -r * 0.5), r * 0.62, PI, TAU, 12, ton, 3.5, true)
	_form(PackedVector2Array([p + Vector2(-r, -r * 0.45), p + Vector2(r, -r * 0.45), p + Vector2(r, r), p + Vector2(-r, r)]), ton)
	draw_circle(p + Vector2(0, r * 0.25), r * 0.24, Flaechen.DUNKEL)


func _schrift(p: Vector2, text: String, ton: Color) -> void:
	var s := Flaechen.schrift("blase")
	draw_string_outline(s, p, text, HORIZONTAL_ALIGNMENT_LEFT, -1, 20, 8, Color(Flaechen.DUNKEL, ton.a))
	draw_string(s, p, text, HORIZONTAL_ALIGNMENT_LEFT, -1, 20, ton)


func _breite(text: String) -> float:
	return Flaechen.schrift("blase").get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, 20).x


## Am Rand einer Ellipse um die Bildmitte. Ist die Stelle belegt, rutscht er auf der Ellipse zur nächsten freien.
func _pfeil(k: Camera3D, ort: Vector3, ton: Color, g: float, namen: Array[Rect2]) -> void:
	var r := k.global_basis.inverse() * (ort - k.global_position)
	var w := Vector2(r.x, r.z).normalized() if Vector2(r.x, r.z).length() > 0.01 else Vector2.RIGHT
	var p := Vector2.ZERO
	var halb := Vector2(34, 34) * g
	for i in 37:
		p = size / 2.0 + w.rotated(deg_to_rad(5.0 * ceilf(i / 2.0) * (1.0 if i % 2 else -1.0))) * Vector2(size.x * 0.40, size.y * 0.30)
		var r2 := Rect2(p - halb, halb * 2.0)
		if not (sperren + namen + _pfeile).any(func(s: Rect2) -> bool: return s.intersects(r2)):
			break
	_pfeile.append(Rect2(p - halb, halb * 2.0))
	var q := w.orthogonal()
	ton.a = 0.9
	_form(PackedVector2Array([p + w * 26.0 * g, p + q * 17.0 * g - w * 8.0 * g, p - w * 1.0 * g, p - q * 17.0 * g - w * 8.0 * g]), ton)
