class_name Menge
extends Node3D
## Dichte Menge aus einfachen, wippenden Figuren ohne Kollision. Sie kann in andere Flächen ausweichen.

## Dieselben gedämpften Hemden wie bei den Gästen, damit der Tausch nicht auffällt
const HEMDEN := Gast.HEMDEN
## menge1.glb bis menge12.glb sehen aus wie diese Gäste: sechs Meckerer, drei Schläger, drei Ängstliche
const VORBILDER := ["gast_01", "gast_05", "gast_09", "gast_15", "gast_19", "gast_22", "gast_03", "gast_06", "gast_08", "gast_16", "gast_17", "gast_23"]
## So nah stehen Nachbarn, die nicht dasselbe Modell oder dasselbe Hemd haben sollen
const NACHBAR := 1.7
## Ab so vielen Metern von der Kamera reicht die grobe Fassung der Modelle
const FERN := 7.5
## Näher als FERN stehen auf der Tanzfläche schnell sechzig Leute. Nur die vordersten sind genau, sie verdecken den Rest.
const FEIN := 30
## So viel Abstand hält die Mitte einer Person von jeder Kante
const SCHULTER := 0.24
## Zwischen diesen Höhen darf dort, wo jemand steht, nichts sein, gemessen an diesen Stellen um die Mitte
const KNIE := 0.4
const BRUST := 1.27
const PROBEN: Array[Vector2] = [Vector2.ZERO, Vector2(0.1, 0), Vector2(-0.1, 0), Vector2(0, 0.1), Vector2(0, -0.1), Vector2(0.2, 0), Vector2(-0.2, 0), Vector2(0, 0.2), Vector2(0, -0.2), Vector2(0.13, 0.13), Vector2(-0.13, 0.13), Vector2(0.13, -0.13), Vector2(-0.13, -0.13)]
## So oft sortiert sich die Menge neu nach nah und fern, in Sekunden
const SORTIERT := 0.2
## Dreht sich die Kamera um so viel Grad, wird sofort neu sortiert
const DREHUNG := 5.0
## So weit neben dem Bild wird noch jemand gezeichnet, in Metern
const RAND := 1.4
## Wer sich in der großen Prügelei mitprügelt, je zwei Leute aus VORBILDER. Für sie gibt es die Netze menge_hieb1_… bis
## menge_hieb4_…: ausholen, zuschlagen, Deckung, getroffen. Der Zweite ist immer zwei Haltungen weiter als der Erste.
const SCHLAEGER: Array[Vector2i] = [Vector2i(0, 1), Vector2i(2, 3), Vector2i(6, 7), Vector2i(8, 9)]
## So weit stehen zwei auseinander, die sich prügeln, und so weit ist es zum nächsten Paar
const ARMLAENGE := 0.95
const PAAR_ABSTAND := 1.7
## In Szenen steht niemand so nah vor der Kamera oder in dieser halben Breite zwischen ihr und dem, den sie zeigt
const VOR_DER_KAMERA := 1.3
const GASSE := 0.55

var flaechen: Array[Rect2] = []
var hoehe := 0.0
## Dorthin schauen alle
var blick := Vector3.ZERO
## Je Modell zwei Netze: nah und fern
var _netze: Array[MultiMesh] = []
## Anteil, der auf schwachen Rechnern noch gezeichnet wird
var anteil := 1.0
## So viele zeigt sie höchstens im genauen Modell. Schnelle Kamerafahrten brauchen weniger.
var fein := FEIN
## Nummer in der Menge -> Modell und Lage
var _art: Array[int] = []
var _lagen: Array[Transform3D] = []
var _zufall: Array[float] = []
var _sortiert := 0.0
var _blickrichtung := Vector3.ZERO
## Fragt mit Auge und Ort, ob eine Wand dazwischen steht. Setzt, wer den Raum kennt.
var verdeckt := Callable()
var _veraltet := true
## Nur in Szenen: Kamera und Ziel. Wer dazwischen steht, wird so lange nicht gezeichnet.
var sicht := PackedVector3Array():
	set(neu_):
		_veraltet = _veraltet or neu_ != sicht
		sicht = neu_
var _orte: Array[Vector3] = []
var _ziele: Array[Vector3] = []
var _rest := 0.0
var _blick_alt := Vector3.INF
var _z := RandomNumberGenerator.new()
## Gerade gegen echte Gäste getauscht, und wer vor Fistus zur Seite tritt: Nummer -> Ort
var _weg := {}
var _versatz := {}
var _moebel: Array = []
## [Lage umgekehrt, Umriss in der Welt, Dreiecke]
var _netze_da: Array = []
var _hemden: Array[int] = []
var _groessen: Array[float] = []
var _schon_da: Array[int] = []
## Nummer -> Nummer: Diese beiden prügeln sich.
var _gegenueber := {}
## Modell -> Stelle in _netze, wo die Prügelnden stehen
var _hiebnetz := {}
## Haltung eins bis vier je Schlägerpaar und wie lange sie noch gilt
var _hieb: Array[int] = [0, 1, 2, 3]
var _hieb_in: Array[float] = [0.0, 0.1, 0.05, 0.15]
## [Modell, Haltung] -> Netz, und was davon noch zu laden ist: eins je Bild, damit nichts ruckelt
var _hiebe := {}
var _laedt: Array[Vector2i] = []


## Wer in der anderen Menge schon steht, kommt hier möglichst nicht vor.
static func neu(anzahl: int, flaechen_: Array[Rect2], blick_: Vector3, andere: Menge = null) -> Menge:
	var m := Menge.new()
	var saat := 5
	if andere:
		saat = 40
		m._schon_da = andere._art.duplicate()
	m.flaechen = flaechen_
	m.blick = blick_
	m._z.seed = saat
	for i in anzahl:
		m._orte.append(m._platz(i, flaechen_))
	m._ziele = m._orte.duplicate()
	m._verteile_leute()
	return m


## Wer wo steht: Alle Modelle kommen gleich oft vor, und niemand steht neben seinem Doppelgänger.
func _verteile_leute() -> void:
	var je: Array[int] = []
	je.resize(VORBILDER.size())
	for i in _orte.size():
		var modelle := {}
		var farben := {}
		for j in i:
			var weit := _orte[i].distance_to(_orte[j])
			if weit < NACHBAR:
				modelle[_art[j]] = true
				farben[_hemden[j]] = true
			elif weit < NACHBAR * 2.5:
				# Derselbe Mensch im selben Hemd fällt auch auf vier Meter noch auf
				farben[[_art[j], _hemden[j]]] = true
		var beste := 0
		var wert := INF
		for a in VORBILDER.size():
			var w := je[a] + _z.randf() * 0.9 + (100.0 if modelle.has(a) else 0.0) + 2.0 * _schon_da.count(a)
			if w < wert:
				wert = w
				beste = a
		var hemd_ := 0
		wert = INF
		for h in HEMDEN.size():
			var w := _z.randf() + (2.0 if farben.has(h) else 0.0) + (5.0 if farben.has([beste, h]) else 0.0)
			if w < wert:
				wert = w
				hemd_ = h
		_art.append(beste)
		je[beste] += 1
		_hemden.append(hemd_)
		_groessen.append(_z.randf_range(0.95, 1.06))


## Doppelgänger, die nah beieinander stehen würden: Nummern der Paare
func gleiche_nachbarn(orte: Array[Vector3] = _orte) -> Array[Vector2i]:
	var paare: Array[Vector2i] = []
	for i in orte.size():
		for j in i:
			if _art[i] == _art[j] and orte[i].distance_to(orte[j]) < NACHBAR:
				paare.append(Vector2i(i, j))
	return paare


## Tauscht Ziele, bis keine zwei Gleichen mehr nebeneinander landen.
func _trenne(orte: Array[Vector3]) -> void:
	for runde in 6:
		var paare := gleiche_nachbarn(orte)
		if paare.is_empty():
			return
		for p in paare:
			for versuch in 12:
				var k := _z.randi() % orte.size()
				if k == p.x or _stoert(p.x, orte[k], orte, k) or _stoert(k, orte[p.x], orte, p.x):
					continue
				var o := orte[p.x]
				orte[p.x] = orte[k]
				orte[k] = o
				break


## Stünde Nummer i an diesem Ort neben jemandem mit demselben Modell? Nummer ohne zählt nicht mit.
func _stoert(i: int, hier: Vector3, orte: Array[Vector3], ohne: int) -> bool:
	for j in orte.size():
		if j != i and j != ohne and _art[j] == _art[i] and orte[j].distance_to(hier) < NACHBAR:
			return true
	return false


## Gleichmäßig verteilte Plätze: die Flächen teilen sich die Köpfe nach ihrer Größe
func _platz(_i: int, in_: Array[Rect2]) -> Vector3:
	var ganz := 0.0
	for r in in_:
		ganz += r.get_area()
	var wahl := _z.randf() * ganz
	for r in in_:
		wahl -= r.get_area()
		if wahl <= 0.0:
			var bester := Vector3.ZERO
			var weit := -1.0
			for v in 8:
				var p := Vector3(_z.randf_range(r.position.x, r.end.x), 0, _z.randf_range(r.position.y, r.end.y))
				var nah := 99.0
				for o in _orte:
					nah = minf(nah, o.distance_to(p))
				if nah > weit:
					weit = nah
					bester = p
			return bester
	return Vector3.ZERO


## Alles Feste, in dem niemand stehen kann: [Lage des Kastens umgekehrt, halbe Größe]. Gilt für die Höhe von Knie bis Brust.
func _sammle_moebel() -> void:
	_moebel.clear()
	var wurzel := get_parent()
	while wurzel and not wurzel is Zone and wurzel.get_parent() is Node3D:
		wurzel = wurzel.get_parent()
	if wurzel == null:
		return
	for c: CollisionShape3D in wurzel.find_children("*", "CollisionShape3D", true, false):
		if c.disabled or not c.get_parent() is StaticBody3D or not c.get_parent().collision_layer & 1:
			continue
		var halb := Vector3.ZERO
		if c.shape is BoxShape3D:
			halb = c.shape.size / 2.0
		elif c.shape is CylinderShape3D or c.shape is CapsuleShape3D:
			halb = Vector3(c.shape.radius, c.shape.height / 2.0, c.shape.radius)
		elif c.shape:
			var u: AABB = c.shape.get_debug_mesh().get_aabb()
			halb = u.size / 2.0
		var lage := c.global_transform.orthonormalized()
		var hoch := (lage.basis.y.abs() * halb.y + lage.basis.x.abs() * halb.x + lage.basis.z.abs() * halb.z).y
		if lage.origin.y + hoch > hoehe + KNIE and lage.origin.y - hoch < hoehe + BRUST:
			_moebel.append([lage.affine_inverse(), halb + Vector3(SCHULTER, 0, SCHULTER)])
	# Gitter, Kordeln und Kram ohne Kollision: was zu sehen ist, zählt auch
	_netze_da.clear()
	for g: MeshInstance3D in wurzel.find_children("*", "MeshInstance3D", true, false):
		if g.mesh == null or g.has_meta("beweglich") or _ist_figur(g):
			continue
		var u := g.global_transform * g.mesh.get_aabb()
		if u.end.y > hoehe + KNIE and u.position.y < hoehe + BRUST and u.size.y > 0.1:
			var dreiecke := g.mesh.generate_triangle_mesh()
			if dreiecke:
				_netze_da.append([g.global_transform.affine_inverse(), u, dreiecke])


static func _ist_figur(n: Node) -> bool:
	while n:
		if n is CharacterBody3D or n.is_in_group("menge") or n is Figur or n is Lichtspiel or n is RigidBody3D:
			return true
		n = n.get_parent()
	return false


## Stünde jemand hier in einem Möbel?
func in_moebel(p: Vector3) -> bool:
	for m: Array in _moebel:
		var hier: Vector3 = m[0] * Vector3(p.x, hoehe + 0.85, p.z)
		if absf(hier.x) < m[1].x and absf(hier.z) < m[1].z and absf(hier.y) < m[1].y + 0.42:
			return true
	for v: Vector2 in PROBEN:
		var ab := Vector3(p.x + v.x, hoehe + BRUST, p.z + v.y)
		for n: Array in _netze_da:
			var u: AABB = n[1]
			if ab.x < u.position.x or ab.x > u.end.x or ab.z < u.position.z or ab.z > u.end.z:
				continue
			if not (n[2] as TriangleMesh).intersect_segment(n[0] * ab, n[0] * Vector3(ab.x, hoehe + KNIE, ab.z)).is_empty():
				return true
	return false


## Wer in einem Möbel stünde, bekommt einen anderen Platz in denselben Flächen, möglichst weit weg von den anderen
func _raeume_moebel(orte: Array[Vector3]) -> void:
	for i in orte.size():
		if not in_moebel(orte[i]):
			continue
		var bester := orte[i]
		var weit := -1.0
		for v in 60:
			var r: Rect2 = flaechen[_z.randi() % flaechen.size()]
			var p := Vector3(_z.randf_range(r.position.x, r.end.x), 0, _z.randf_range(r.position.y, r.end.y))
			if in_moebel(p):
				continue
			var nah := 99.0
			for j in orte.size():
				if j != i:
					nah = minf(nah, orte[j].distance_to(p))
			if nah > weit:
				weit = nah
				bester = p
		orte[i] = bester


## Für Tests: alle Plätze neu auslosen
func lose_neu(saat: int) -> void:
	_z.seed = saat
	var anzahl_ := _orte.size()
	_orte = []
	for i in anzahl_:
		_orte.append(_platz(i, flaechen))
	_raeume_moebel(_orte)
	_ziele = _orte.duplicate()
	_versatz.clear()


func _ready() -> void:
	add_to_group("menge")
	_sammle_moebel()
	_raeume_moebel(_orte)
	_ziele = _orte.duplicate()
	for art in VORBILDER.size():
		for fern: String in ["", "_fern"]:
			_neues_netz(art, _hole_netz("menge%d%s" % [art + 1, fern]))
	for i in _orte.size():
		_lagen.append(Transform3D.IDENTITY)
		_zufall.append(_z.randf())
	_stelle(1.0)
	_ordne()


func _neues_netz(art: int, netz: Mesh) -> ShaderMaterial:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.use_custom_data = true
	mm.mesh = netz
	mm.instance_count = _art.count(art)
	mm.visible_instance_count = 0
	var mi := MultiMeshInstance3D.new()
	mi.multimesh = mm
	var s := ShaderMaterial.new()
	s.shader = load("res://shader/menge.gdshader")
	mi.material_override = s
	mi.custom_aabb = _umriss()
	# Im Club wirft nur der Strahler über der Bühne Schatten. Er trifft die Menge nie, würde sie aber noch einmal zeichnen.
	if verdeckt.is_valid():
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)
	_netze.append(mm)
	return s


func _umriss() -> AABB:
	var r := flaechen[0]
	for f in flaechen:
		r = r.merge(f)
	r = r.grow(1.0)
	return AABB(Vector3(r.position.x, hoehe - 1.0, r.position.y), Vector3(r.size.x, 4.5, r.size.y))


## Verteilt alle auf die Netze: wer nah an der Kamera steht, bekommt das genaue Modell.
func _ordne() -> void:
	_sortiert = SORTIERT
	_veraltet = false
	var kamera := get_viewport().get_camera_3d() if is_inside_tree() else null
	var auge := kamera.global_position if kamera else Vector3.INF
	var ebenen: Array[Plane] = []
	if kamera:
		ebenen = kamera.get_frustum()
		_blickrichtung = -kamera.global_basis.z
	var zahl := PackedInt32Array()
	zahl.resize(_netze.size())
	var da: Array[int] = []
	var weit: Array[float] = []
	for i in ceili(_orte.size() * anteil):
		if _weg.has(i) or sicht.size() == 2 and im_weg(_lagen[i].origin, sicht[0], sicht[1]) or kamera and not _zu_sehen(_lagen[i].origin + Vector3.UP, auge, ebenen):
			continue
		da.append(i)
		weit.append(_lagen[i].origin.distance_to(auge))
	var bis := FERN
	if weit.size() > fein:
		var der_reihe_nach := weit.duplicate()
		der_reihe_nach.sort()
		bis = minf(FERN, der_reihe_nach[fein])
	for j in da.size():
		var i := da[j]
		var n := _art[i] * 2 + (0 if weit[j] < bis else 1)
		if _gegenueber.has(i) and _laedt.is_empty() and _rest <= 0.0:
			n = _hiebnetz[_art[i]]
		var mm := _netze[n]
		var h := HEMDEN[_hemden[i]].srgb_to_linear()
		mm.set_instance_transform(zahl[n], _lagen[i])
		mm.set_instance_color(zahl[n], Color.WHITE)
		mm.set_instance_custom_data(zahl[n], Color(h.r, h.g, h.b, _zufall[i]))
		zahl[n] += 1
	for n in _netze.size():
		_netze[n].visible_instance_count = zahl[n]


## Steht hier jemand vor der Kamera oder zwischen ihr und dem, den sie zeigt? Gezählt wird am Boden.
static func im_weg(wo: Vector3, auge: Vector3, ziel: Vector3) -> bool:
	var p := Vector2(wo.x, wo.z)
	var a := Vector2(auge.x, auge.z)
	var z := Vector2(ziel.x, ziel.z)
	if absf(wo.y + 1.0 - auge.y) > 2.0:
		return false
	return p.distance_to(a) < VOR_DER_KAMERA or p.distance_to(Geometry2D.get_closest_point_to_segment(p, a, z)) < GASSE and p.distance_to(a) < z.distance_to(a) - 0.3


## Das Netz ist ein Stück für alle und fällt deshalb nie ganz aus dem Bild. Also fehlt hier, wen man nicht sieht.
func _zu_sehen(ort_: Vector3, auge: Vector3, ebenen: Array[Plane]) -> bool:
	for e in ebenen:
		if e.distance_to(ort_) > RAND:
			return false
	return not verdeckt.is_valid() or not verdeckt.call(auge, ort_)


func _stelle(anteil: float) -> void:
	for i in _orte.size():
		if not _weg.has(i):
			_setze(i, _orte[i].lerp(_ziele[i], anteil))


func _setze(i: int, p: Vector3) -> void:
	var weg := blick - p
	var schief := dreh(i)
	if _gegenueber.has(i):
		weg = _ziele[_gegenueber[i]] - p
		schief = 0.0
	_lagen[i] = Transform3D(Basis(Vector3.UP, atan2(weg.x, weg.z) + schief).scaled(Vector3.ONE * _groessen[i]), p + Vector3.UP * hoehe)
	_veraltet = true


# --- Haltung ---------------------------------------------------------------

## Alle in „lacht" (zeigen auf den, zu dem sie schauen) oder „muede", leer jubeln sie wieder.
## anteil: nur dieser Teil der zwölf Leute, staffel: Sekunden zwischen zwei Leuten
func nimm_haltung(art: String, anteil_ := 1.0, staffel := 0.0) -> void:
	for a in VORBILDER.size():
		var neu_ := art if a < roundi(VORBILDER.size() * anteil_) else ""
		if staffel > 0.0 and is_inside_tree():
			get_tree().create_timer(staffel * a).timeout.connect(_tausche_netz.bind(a, neu_))
		else:
			_tausche_netz(a, neu_)


func _tausche_netz(a: int, art: String) -> void:
	for i in 2:
		_netze[a * 2 + i].mesh = _hole_netz("menge_%s%d" % [art, a + 1] if not art.is_empty() else "menge%d%s" % [a + 1, "_fern" if i else ""])


# --- Prügelei --------------------------------------------------------------

## Vorn an der Fläche prügeln sich so viele Paare mit, der Rest jubelt weiter. Gilt für die Plätze nach weiche().
func raufe(um: Rect2, paare: int) -> void:
	ende_raufen()
	var mitte := um.get_center()
	var nah := range(_ziele.size())
	var weit := func(i: int) -> float:
		var p := Vector2(_ziele[i].x, _ziele[i].z)
		return p.distance_to(p.clamp(um.position, um.end))
	nah.sort_custom(func(a: int, b: int) -> bool: return weit.call(a) < weit.call(b))
	var frei := {}
	for i in _ziele.size():
		if not frei.has(_art[i]):
			frei[_art[i]] = []
		frei[_art[i]].append(i)
	var orte: Array[Vector3] = []
	for stelle: int in nah:
		if orte.size() >= paare:
			break
		var hier := _ziele[stelle]
		if _gegenueber.has(stelle) or orte.any(func(o: Vector3) -> bool: return o.distance_to(hier) < PAAR_ABSTAND):
			continue
		# Reihum, damit alle vier Schlägerpaare gleich oft vorkommen
		var wer := SCHLAEGER[orte.size() % SCHLAEGER.size()]
		if frei.get(wer.x, []).is_empty() or frei.get(wer.y, []).is_empty():
			break
		var a: int = frei[wer.x].pop_back()
		var b: int = frei[wer.y].pop_back()
		_tausche_ziel(a, stelle)
		var daneben := -1
		for i in _ziele.size():
			if i != a and not _gegenueber.has(i) and (daneben < 0 or _ziele[i].distance_to(hier) < _ziele[daneben].distance_to(hier)):
				daneben = i
		_tausche_ziel(b, daneben)
		# Sie stehen quer zur Mitte, so sieht man beide von der Tanzfläche aus.
		var raus := Vector3(hier.x - mitte.x, 0, hier.z - mitte.y).normalized()
		var quer := raus.cross(Vector3.UP) * ARMLAENGE / 2.0
		# Steckte dabei einer in einem Gitter oder Tisch, drehen sie sich, bis beide frei stehen
		for n in 18:
			var seite := quer.rotated(Vector3.UP, [0.0, 0.5, -0.5, 1.0, -1.0, 1.5][n % 6])
			var kern := hier - raus * 0.45 * (n / 6)
			_ziele[a] = kern + seite
			_ziele[b] = kern - seite
			if not in_moebel(_ziele[a]) and not in_moebel(_ziele[b]):
				break
		_gegenueber[a] = b
		_gegenueber[b] = a
		orte.append(hier)
	for paar in SCHLAEGER:
		for art: int in [paar.x, paar.y]:
			for h in 4:
				if not _hiebe.has(Vector2i(art, h)):
					_laedt.append(Vector2i(art, h))
			if not _hiebnetz.has(art):
				_hiebnetz[art] = _netze.size()
				_neues_netz(art, null).set_shader_parameter("hoch", 0.02)


func ende_raufen() -> void:
	_gegenueber.clear()
	_laedt.clear()
	if _rest <= 0.0:
		_stelle(1.0)


func rauft(i: int) -> bool:
	return _gegenueber.has(i)


func _tausche_ziel(a: int, b: int) -> void:
	var o := _ziele[a]
	_ziele[a] = _ziele[b]
	_ziele[b] = o


func _haut_sich(delta: float) -> void:
	if not _laedt.is_empty():
		var w: Vector2i = _laedt.pop_back()
		_hiebe[w] = _hole_netz("menge_hieb%d_%d" % [w.y + 1, w.x + 1])
		if not _laedt.is_empty():
			return
		_hieb_in.fill(0.0)
	for p in SCHLAEGER.size():
		_hieb_in[p] -= delta
		if _hieb_in[p] > 0.0:
			continue
		_hieb_in[p] = randf_range(0.15, 0.25)
		_hieb[p] = (_hieb[p] + 1) % 4
		_netze[_hiebnetz[SCHLAEGER[p].x]].mesh = _hiebe[Vector2i(SCHLAEGER[p].x, _hieb[p])]
		_netze[_hiebnetz[SCHLAEGER[p].y]].mesh = _hiebe[Vector2i(SCHLAEGER[p].y, (_hieb[p] + 2) % 4)]


static func _hole_netz(datei: String) -> Mesh:
	var vorlage: Node = load("res://modelle/%s.glb" % datei).instantiate()
	var netz: Mesh = vorlage.find_children("*", "MeshInstance3D", true, false)[0].mesh
	vorlage.free()
	return netz


## Tempo in Bogenmaß je Sekunde und Höhe in Metern
func huepfe(tempo: float, hoch: float) -> void:
	for mi: MultiMeshInstance3D in find_children("*", "MultiMeshInstance3D", false, false):
		mi.material_override.set_shader_parameter("tempo", tempo)
		mi.material_override.set_shader_parameter("hoch", hoch)


# --- Für den Tausch gegen echte Gäste -------------------------------------

func anzahl() -> int:
	return _orte.size()


func ort(i: int) -> Vector3:
	return _orte[i]


## So viele stehen gerade im Weg, wenn die Kamera hier steht
func zahl_im_weg(auge: Vector3, ziel: Vector3) -> int:
	var zahl := 0
	for i in _lagen.size():
		if not _weg.has(i) and im_weg(_lagen[i].origin, auge, ziel):
			zahl += 1
	return zahl


## Wo er gerade steht, auch wenn er für jemanden zur Seite getreten ist
func steht_bei(i: int) -> Vector3:
	return (_versatz.get(i, _orte[i]) as Vector3) + Vector3.UP * hoehe


func ist_versteckt(i: int) -> bool:
	return _weg.has(i)


func dreh(i: int) -> float:
	return sin(i * 2.4) * 0.35


## Farbe und Hüpftakt, wie der Shader sie liest
func takt(i: int) -> Color:
	var h := HEMDEN[_hemden[i]].srgb_to_linear()
	return Color(h.r, h.g, h.b, _zufall[i])


func modell(i: int) -> String:
	return VORBILDER[_art[i]]


## Etwas größer oder kleiner als das Vorbild
func groesse(i: int) -> float:
	return _groessen[i]


## Nummer der Hemdfarbe in HEMDEN
func hemd(i: int) -> int:
	return _hemden[i]


func laeuft_gerade() -> bool:
	return _rest > 0.0


func verstecke(i: int) -> void:
	_weg[i] = true
	_veraltet = true


func zeige(i: int) -> void:
	_weg.erase(i)
	_veraltet = true
	if not laeuft_gerade():
		_setze(i, _orte[i])


## Nummer -> Ort, alle anderen gehen zurück an ihren Platz
func schiebe(neu_: Dictionary) -> void:
	if laeuft_gerade():
		_versatz.clear()
		return
	for i: int in _versatz:
		if not neu_.has(i) and not _weg.has(i):
			_setze(i, _orte[i])
	for i: int in neu_:
		_setze(i, neu_[i])
	_versatz = neu_


## Wer einem dieser Orte näher ist als platz, tritt zur Seite und kommt danach zurück.
func mach_platz(orte: Array, platz: float) -> void:
	var neu_ := {}
	for wo: Vector3 in orte:
		if absf(wo.y - hoehe) > 1.6:
			continue
		var unten := Vector3(wo.x, 0, wo.z)
		for i in _orte.size():
			var weg := _orte[i] - unten
			if weg.length_squared() < platz * platz and not neu_.has(i):
				var hin := weg.normalized() if weg.length() > 0.05 else Vector3.RIGHT
				# Steht dort ein Möbel, tritt er schräg daran vorbei
				for dreh_: float in [0.0, 0.6, -0.6, 1.2, -1.2, 1.9, -1.9]:
					neu_[i] = unten + hin.rotated(Vector3.UP, dreh_) * platz
					if not in_moebel(neu_[i]):
						break
	if not neu_.is_empty() or not _versatz.is_empty():
		schiebe(neu_)


## Nach dem Umräumen: schaut neu nach, wo jetzt etwas steht, und tritt sofort daraus zurück
func umgeraeumt() -> void:
	_sammle_moebel()
	_raeume_moebel(_orte)
	_ziele = _orte.duplicate()
	_stelle(1.0)


## Alle laufen in andere Flächen
func weiche(neue: Array[Rect2], dauer := 1.5) -> void:
	flaechen = neue
	for mi: MultiMeshInstance3D in find_children("*", "MultiMeshInstance3D", false, false):
		mi.custom_aabb = mi.custom_aabb.merge(_umriss())
	var alte := _orte
	_orte = []
	var ziele: Array[Vector3] = []
	for i in alte.size():
		var p := _platz(i, neue)
		_orte.append(p)
		ziele.append(p)
	_orte = alte
	_raeume_moebel(ziele)
	_trenne(ziele)
	_ziele = ziele
	_rest = dauer
	set_meta("dauer", dauer)


func _process(delta: float) -> void:
	if _rest > 0.0:
		_rest -= delta
		_stelle(clampf(1.0 - _rest / float(get_meta("dauer")), 0.0, 1.0))
		if _rest <= 0.0:
			_orte = _ziele.duplicate()
			_veraltet = true
	if not _gegenueber.is_empty():
		_haut_sich(delta)
	_sortiert -= delta
	var kamera := get_viewport().get_camera_3d()
	if _veraltet or _sortiert <= 0.0 or kamera and rad_to_deg(_blickrichtung.angle_to(-kamera.global_basis.z)) > DREHUNG:
		_ordne()


## Alle drehen sich zu einem Ort um und nach der Dauer wieder zurück
func starre(ort: Vector3, dauer: float) -> void:
	if _blick_alt.is_finite():
		return
	_blick_alt = blick
	var t := create_tween()
	t.tween_method(_schaue, _blick_alt, ort, 0.5)
	t.tween_interval(dauer)
	t.tween_method(_schaue, ort, _blick_alt, 0.5)
	t.tween_callback(func() -> void: _blick_alt = Vector3.INF)


func _schaue(ort: Vector3) -> void:
	blick = ort
	if _rest <= 0.0:
		_stelle(1.0)


func enthaelt(ort: Vector3) -> bool:
	if absf(ort.y - hoehe) > 1.6:
		return false
	for r in flaechen:
		if r.has_point(Vector2(ort.x, ort.z)):
			return true
	return false
