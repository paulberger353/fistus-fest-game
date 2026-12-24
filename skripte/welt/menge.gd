class_name Menge
extends Node3D
## Dichte Menge aus einfachen, wippenden Figuren ohne Kollision. Sie kann in andere Flächen ausweichen.

## Dieselben gedämpften Hemden wie bei den Gästen, damit der Tausch nicht auffällt
const HEMDEN := Gast.HEMDEN
## menge1.glb bis menge6.glb sehen aus wie diese Gäste
const VORBILDER := ["gast_01", "gast_05", "gast_09", "gast_15", "gast_19", "gast_22"]

var flaechen: Array[Rect2] = []
var hoehe := 0.0
## Dorthin schauen alle
var blick := Vector3.ZERO
var _netze: Array[MultiMesh] = []
## Nummer in der Menge -> Netz und Platz darin
var _art: Array[int] = []
var _nummer: Array[int] = []
var _orte: Array[Vector3] = []
var _ziele: Array[Vector3] = []
var _rest := 0.0
var _blick_alt := Vector3.INF
var _z := RandomNumberGenerator.new()
## Gerade gegen echte Gäste getauscht, und wer vor Fistus zur Seite tritt: Nummer -> Ort
var _weg := {}
var _versatz := {}
var _hemden: Array[int] = []


static func neu(anzahl: int, flaechen_: Array[Rect2], blick_: Vector3) -> Menge:
	var m := Menge.new()
	m.flaechen = flaechen_
	m.blick = blick_
	m._z.seed = 5
	for i in anzahl:
		m._orte.append(m._platz(i, flaechen_))
	m._ziele = m._orte.duplicate()
	return m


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
	var je: Array[int] = []
	je.resize(VORBILDER.size())
	for i in _orte.size():
		_art.append(VORBILDER.find(Mengentausch.modell(i)))
		_nummer.append(je[_art[i]])
		je[_art[i]] += 1
		_hemden.append(_z.randi() % HEMDEN.size())
	for art in VORBILDER.size():
		var vorlage: Node = load("res://modelle/menge%d.glb" % (art + 1)).instantiate()
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_colors = true
		mm.use_custom_data = true
		mm.mesh = vorlage.find_children("*", "MeshInstance3D", true, false)[0].mesh
		vorlage.free()
		mm.instance_count = je[art]
		var mi := MultiMeshInstance3D.new()
		mi.multimesh = mm
		var s := ShaderMaterial.new()
		s.shader = load("res://shader/menge.gdshader")
		mi.material_override = s
		mi.custom_aabb = AABB(Vector3(-20, -1, -25), Vector3(40, 5, 50))
		mi.add_to_group("menge")
		add_child(mi)
		_netze.append(mm)
	for i in _orte.size():
		var h := HEMDEN[_hemden[i]].srgb_to_linear()
		_netze[_art[i]].set_instance_color(_nummer[i], Color.WHITE)
		_netze[_art[i]].set_instance_custom_data(_nummer[i], Color(h.r, h.g, h.b, _z.randf()))
	_stelle(1.0)


func _stelle(anteil: float) -> void:
	for i in _orte.size():
		if not _weg.has(i):
			_setze(i, _orte[i].lerp(_ziele[i], anteil))


func _setze(i: int, p: Vector3) -> void:
	var weg := blick - p
	_netze[_art[i]].set_instance_transform(_nummer[i], Transform3D(Basis(Vector3.UP, atan2(weg.x, weg.z) + dreh(i)), p + Vector3.UP * hoehe))


# --- Für den Tausch gegen echte Gäste -------------------------------------

func anzahl() -> int:
	return _orte.size()


func ort(i: int) -> Vector3:
	return _orte[i]


func dreh(i: int) -> float:
	return sin(i * 2.4) * 0.35


## Nummer der Hemdfarbe in HEMDEN
func hemd(i: int) -> int:
	return _hemden[i]


func laeuft_gerade() -> bool:
	return _rest > 0.0


func verstecke(i: int) -> void:
	_weg[i] = true
	_netze[_art[i]].set_instance_transform(_nummer[i], Transform3D(Basis.from_scale(Vector3.ONE * 0.0001), _orte[i] + Vector3.DOWN * 5.0))


func zeige(i: int) -> void:
	_weg.erase(i)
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


## Alle laufen in andere Flächen
func weiche(neue: Array[Rect2], dauer := 1.5) -> void:
	flaechen = neue
	var alte := _orte
	_orte = []
	var ziele: Array[Vector3] = []
	for i in alte.size():
		var p := _platz(i, neue)
		_orte.append(p)
		ziele.append(p)
	_orte = alte
	_ziele = ziele
	_rest = dauer
	set_meta("dauer", dauer)


func _process(delta: float) -> void:
	if _rest <= 0.0:
		return
	_rest -= delta
	_stelle(clampf(1.0 - _rest / float(get_meta("dauer")), 0.0, 1.0))
	if _rest <= 0.0:
		_orte = _ziele.duplicate()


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
	for r in flaechen:
		if r.has_point(Vector2(ort.x, ort.z)):
			return true
	return false
