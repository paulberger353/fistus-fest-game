class_name Zuschauer
extends Node3D
## Gaffer beim Kampf gegen Albrecht: Sie stehen im Halbkreis um ihn, die Tanzfläche schaut herüber, und vor Klos,
## Raucherhof und Stahltür drängen sie sich. Dort kommt nur Fistus nicht durch. Wer den beiden im Weg steht, tritt zur Seite.

## Halbkreis vor der Backstage-Tür, zur Tanzfläche und zur Halle Süd hin
const KREIS: Array[Rect2] = [Rect2(5.2, -9.6, 1.3, 8.2), Rect2(6.6, -1.7, 5.6, 1.2)]
const LEUTE := 18
## So weit rückt die Tanzfläche für den Halbkreis zusammen
const TANZENDE: Array[Rect2] = [Rect2(-6, -8, 10.4, 10)]
## Vor welchen Durchgängen sie sich drängen: Fläche und Höhe
const PFROPFEN := [[Rect2(3.0, 10.2, 2.0, 1.4), 0.0], [Rect2(13.2, -1.0, 1.4, 2.0), 0.0], [Rect2(13.2, 9.2, 1.4, 1.6), ClubAnbauten.OBEN]]
const PLATZ := 1.1
## So weit bleiben die Gäste von den beiden und von der Linie zwischen ihnen weg
const RING := 3.0
const SCHAUT := 0.25
const BREIT := 0.3

var kreis: Menge
var pfropfen: Array[Menge] = []
var _zone: Zone
var _wen: Node3D
var _schaut := 0.0
## Fläche -> Körper. Steht Fistus gerade dort, kommt der Körper erst, wenn er weg ist.
var _sperren := {}


static func neu(zone: Zone, wen: Node3D) -> Zuschauer:
	var z := Zuschauer.new()
	z._zone = zone
	z._wen = wen
	return z


func _ready() -> void:
	kreis = _menge(LEUTE, KREIS, 0.0, _zone.menge)
	for p: Array in PFROPFEN:
		var m := _menge(5, [p[0]] as Array[Rect2], p[1], kreis if pfropfen.is_empty() else pfropfen[-1])
		pfropfen.append(m)
		var mitte: Vector2 = p[0].get_center()
		var g := Benutzbar.neu("", Vector3(mitte.x, p[1] + 1.2, mitte.y))
		g.aktiv = false
		g.grund = Texte.text("gesperrt.schaulustige_albrecht")
		add_child(g)
	_zone.menge.weiche(TANZENDE)
	_sperre()


func _menge(zahl: int, flaechen: Array[Rect2], hoehe: float, andere: Menge) -> Menge:
	var m := Menge.neu(zahl, flaechen, _wen.global_position, andere)
	m.hoehe = hoehe
	m.verdeckt = ClubAnbauten.hinter_wand
	add_child(m)
	return m


func _sperre() -> void:
	for p: Array in PFROPFEN:
		var r: Rect2 = p[0]
		if _sperren.has(r) or r.grow(0.7).has_point(Vector2(Spiel.fistus.global_position.x, Spiel.fistus.global_position.z)):
			continue
		var k := Bau.koerper(Vector3(r.size.x + BREIT, 2.4, r.size.y + BREIT))
		k.collision_layer = ClubAnbauten.EBENE_FISTUS_SPERRE
		k.position = Vector3(r.get_center().x, p[1], r.get_center().y)
		add_child(k)
		_sperren[r] = k


func _physics_process(delta: float) -> void:
	if Spiel.fistus == null or not is_instance_valid(_wen):
		return
	_sperre()
	_schaut -= delta
	if _schaut <= 0.0:
		_schaut = SCHAUT
		for m: Menge in [kreis, _zone.menge] + pfropfen:
			if m.blick.distance_to(_wen.global_position) > 0.7:
				m._schaue(_wen.global_position)
		_raeume_ring()
	for m: Menge in [kreis, _zone.menge]:
		m.mach_platz([Spiel.fistus.global_position, _wen.global_position], PLATZ)


## Auch wer sonst am Stehtisch lehnt, geht aus dem Weg. Wer sitzt, schläft oder kopfsteht, bleibt.
func _raeume_ring() -> void:
	for g: Node in get_tree().get_nodes_in_group("figuren"):
		if not (g is Gast and (g.get_script() == Gast or g is Konstantin)) or absf(g.global_position.y - _wen.global_position.y) > 1.5:
			continue
		var ort: Vector3 = g.global_position
		var mitte := Geometry3D.get_closest_point_to_segment(ort, _wen.global_position, Spiel.fistus.global_position)
		var platz_da: bool = not g.platz.is_empty() and Geometry3D.get_closest_point_to_segment(g.platz.ort, _wen.global_position, Spiel.fistus.global_position).distance_to(g.platz.ort) < RING
		if ort.distance_to(mitte) < RING or platz_da and ort.distance_to(mitte) < RING + 3.0:
			g.mach_platz(mitte, RING)


## Der Kampf ist vorbei: Alle tanzen weiter.
func loese_auf() -> void:
	_zone.menge.mach_platz([], PLATZ)
	_zone.menge.weiche([Pruegelei.FLAECHE] as Array[Rect2])
	_zone.menge.blick = Vector3(0, 0, -16)
	queue_free()
