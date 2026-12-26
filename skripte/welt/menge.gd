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
## So oft sortiert sich die Menge neu nach nah und fern, in Sekunden
const SORTIERT := 0.2
## Dreht sich die Kamera um so viel Grad, wird sofort neu sortiert
const DREHUNG := 5.0
## So weit neben dem Bild wird noch jemand gezeichnet, in Metern
const RAND := 1.4

var flaechen: Array[Rect2] = []
var hoehe := 0.0
## Dorthin schauen alle
var blick := Vector3.ZERO
## Je Modell zwei Netze: nah und fern
var _netze: Array[MultiMesh] = []
## Anteil, der auf schwachen Rechnern noch gezeichnet wird
var anteil := 1.0
## Nummer in der Menge -> Modell und Lage
var _art: Array[int] = []
var _lagen: Array[Transform3D] = []
var _zufall: Array[float] = []
var _sortiert := 0.0
var _blickrichtung := Vector3.ZERO
## Fragt mit Auge und Ort, ob eine Wand dazwischen steht. Setzt, wer den Raum kennt.
var verdeckt := Callable()
var _veraltet := true
var _orte: Array[Vector3] = []
var _ziele: Array[Vector3] = []
var _rest := 0.0
var _blick_alt := Vector3.INF
var _z := RandomNumberGenerator.new()
## Gerade gegen echte Gäste getauscht, und wer vor Fistus zur Seite tritt: Nummer -> Ort
var _weg := {}
var _versatz := {}
var _hemden: Array[int] = []
var _groessen: Array[float] = []
var _schon_da: Array[int] = []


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


func _ready() -> void:
	add_to_group("menge")
	for art in VORBILDER.size():
		for fern: String in ["", "_fern"]:
			var mm := MultiMesh.new()
			mm.transform_format = MultiMesh.TRANSFORM_3D
			mm.use_colors = true
			mm.use_custom_data = true
			mm.mesh = _hole_netz("menge%d%s" % [art + 1, fern])
			mm.instance_count = _art.count(art)
			mm.visible_instance_count = 0
			var mi := MultiMeshInstance3D.new()
			mi.multimesh = mm
			var s := ShaderMaterial.new()
			s.shader = load("res://shader/menge.gdshader")
			mi.material_override = s
			mi.custom_aabb = _umriss()
			add_child(mi)
			_netze.append(mm)
	for i in _orte.size():
		_lagen.append(Transform3D.IDENTITY)
		_zufall.append(_z.randf())
	_stelle(1.0)
	_ordne()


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
	for i in ceili(_orte.size() * anteil):
		if _weg.has(i) or kamera and not _zu_sehen(_lagen[i].origin + Vector3.UP, auge, ebenen):
			continue
		var n := _art[i] * 2 + (1 if _lagen[i].origin.distance_to(auge) > FERN else 0)
		var mm := _netze[n]
		var h := HEMDEN[_hemden[i]].srgb_to_linear()
		mm.set_instance_transform(zahl[n], _lagen[i])
		mm.set_instance_color(zahl[n], Color.WHITE)
		mm.set_instance_custom_data(zahl[n], Color(h.r, h.g, h.b, _zufall[i]))
		zahl[n] += 1
	for n in _netze.size():
		_netze[n].visible_instance_count = zahl[n]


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
	_lagen[i] = Transform3D(Basis(Vector3.UP, atan2(weg.x, weg.z) + dreh(i)).scaled(Vector3.ONE * _groessen[i]), p + Vector3.UP * hoehe)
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


func dreh(i: int) -> float:
	return sin(i * 2.4) * 0.35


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
				neu_[i] = unten + (weg.normalized() if weg.length() > 0.05 else Vector3.RIGHT) * platz
	if not neu_.is_empty() or not _versatz.is_empty():
		schiebe(neu_)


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
