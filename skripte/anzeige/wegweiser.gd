class_name Wegweiser
extends Control
## Kleine Zeichen im Bild für das, was gerade zählt: Aufgabe gold, wütende Gegner rot, Türen türkis,
## Heilendes grün (nur wenn Leben fehlt) und Waffen gelb (nur im Kampf mit leerer Hand).
## Sie blinken nicht. Liegt die Aufgabe oder ein naher Gegner außerhalb des Bilds, zeigt ein Pfeil am Rand die Richtung.

const TOENE := {"aufgabe": Color("#ffc93d"), "gegner": Color("#ff4b3a"), "tuer": Color("#4fe0d6"), "zu": Color("#a59cb0"), "heilt": Color("#6be892"), "waffe": Color("#ffb83d")}
const TAKT := 0.12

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
		if k is Gegner and k.wuetend and not k.liegt and k.global_position.distance_to(ich) < Werte.zahl("welt", "hervorheben.gegner"):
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
			elif unbewaffnet and "sache" in n and n.sache is Sache and n.sache.ist_getraenk():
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
	var k := get_viewport().get_camera_3d()
	if k == null:
		return
	for z in _zeichen:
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
				_pfeil(k, ort, ton, 1.0 if z.art == "aufgabe" else 0.8)
			continue
		# Nah wird es durchsichtig, dort sieht man das Ding selbst
		ton.a = clampf((weit - 1.0) / 1.5, 0.25, 0.95)
		var g := clampf(9.0 / maxf(weit, 1.0) + 0.55, 0.6, 1.25)
		match z.art:
			"aufgabe":
				p.y = maxf(p.y, 190.0)
				_raute(p, 13.0 * g, ton)
				_schrift(p + Vector2(0, 34.0 * g), "%d m" % roundi(weit), ton)
			"gegner":
				# Nicht über Namen und Leiste des Bosses
				p.y = maxf(p.y, 124.0)
				_winkel(p, 15.0 * g, ton)
			"tuer": _winkel(p, 11.0 * g, ton)
			"zu": _schloss(p, 9.0 * g, ton)
			"heilt": _kreuz(p, 11.0 * g, ton)
			"waffe": _winkel(p, 10.0 * g, ton)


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
	var b := s.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, 20).x
	draw_string_outline(s, p - Vector2(b / 2.0, 0), text, HORIZONTAL_ALIGNMENT_LEFT, -1, 20, 8, Color(Flaechen.DUNKEL, ton.a))
	draw_string(s, p - Vector2(b / 2.0, 0), text, HORIZONTAL_ALIGNMENT_LEFT, -1, 20, ton)


## Am Rand einer Ellipse um die Bildmitte
func _pfeil(k: Camera3D, ort: Vector3, ton: Color, g: float) -> void:
	var r := k.global_basis.inverse() * (ort - k.global_position)
	var w := Vector2(r.x, r.z).normalized() if Vector2(r.x, r.z).length() > 0.01 else Vector2.RIGHT
	var p := size / 2.0 + w * Vector2(size.x * 0.40, size.y * 0.30)
	var q := w.orthogonal()
	ton.a = 0.9
	_form(PackedVector2Array([p + w * 26.0 * g, p + q * 17.0 * g - w * 8.0 * g, p - w * 1.0 * g, p - q * 17.0 * g - w * 8.0 * g]), ton)
