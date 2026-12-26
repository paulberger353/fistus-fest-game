class_name Bierregen
extends Node3D
## In der großen Prügelei fliegen von der Empore volle Becher auf die Tanzfläche. Sie tun nicht weh, machen aber nass:
## Wen es trifft, der hat Bier auf dem Hemd, und auf dem Boden bleibt eine Lache, auf der man ausrutscht.

## Vom Geländer im Süden und im Westen, über die Köpfe der Schaulustigen
const VON := [[Vector3(-5.0, ClubAnbauten.OBEN + 1.5, 9.0), Vector3(11.0, ClubAnbauten.OBEN + 1.5, 9.0)], [Vector3(-12.2, ClubAnbauten.OBEN + 1.5, -7.5), Vector3(-12.2, ClubAnbauten.OBEN + 1.5, 5.0)]]
const FALL := 9.0
## So nah am Aufprall wird Fistus nass, und höchstens so viele Lachen liegen da
const NASS := 0.8
const LACHEN := 8
const BIER := Color("#d8a83a")

var an := true
var geworfen := 0
var _in := 1.5
var _fliegt: Array[Dictionary] = []
var _lachen: Array[Pfuetze] = []


func _physics_process(delta: float) -> void:
	_in -= delta
	if an and _in <= 0.0:
		_in = Werte.spanne("zonen", "pruegelei.bier")
		_wirf()
	for i in range(_fliegt.size() - 1, -1, -1):
		var b := _fliegt[i]
		var n: Node3D = b.netz
		b.tempo.y -= FALL * delta
		n.position += b.tempo * delta
		n.rotate_object_local(Vector3.RIGHT, delta * 7.0)
		if n.position.y <= 0.05:
			_fliegt.remove_at(i)
			_klatsche(Vector3(n.position.x, 0.02, n.position.z))
			n.queue_free()
	if not an and _fliegt.is_empty():
		queue_free()


## Jeder dritte Becher gilt Fistus, die anderen irgendwem.
func _wirf() -> void:
	geworfen += 1
	var seite: Array = VON[Spiel.zufall.randi() % VON.size()]
	var von: Vector3 = seite[0].lerp(seite[1], Spiel.zufall.randf())
	var r := Pruegelei.FLAECHE
	var nach := Vector3(Spiel.zufall.randf_range(r.position.x, r.end.x), 0, Spiel.zufall.randf_range(r.position.y, r.end.y))
	var f := Spiel.fistus
	if geworfen % 3 == 0 and f.global_position.y < 1.0 and _flach(f.global_position, von) < 14.0:
		nach = f.global_position + Vector3(Spiel.zufall.randf_range(-0.6, 0.6), 0, Spiel.zufall.randf_range(-0.6, 0.6))
	var dauer := minf(0.75 + _flach(von, nach) * 0.05, 1.4)
	var tempo := (nach - von) / dauer
	tempo.y = (nach.y - von.y) / dauer + FALL * dauer / 2.0
	var netz := Sache.hole_netz("becher")
	netz.position = von
	add_child(netz)
	var schweif := _tropfen(16, false)
	schweif.lifetime = 0.35
	netz.add_child(schweif)
	schweif.emitting = true
	_fliegt.append({"netz": netz, "tempo": tempo})
	Ton.spiele("becher_faellt", von)


static func _flach(a: Vector3, b: Vector3) -> float:
	return Vector2(a.x - b.x, a.z - b.z).length()


func _klatsche(ort: Vector3) -> void:
	Ton.spiele("becher_klatscht", ort)
	var s := _tropfen(22, true)
	s.position = ort + Vector3.UP * 0.1
	s.finished.connect(s.queue_free)
	add_child(s)
	s.emitting = true
	_lachen = _lachen.filter(func(p: Variant) -> bool: return is_instance_valid(p))
	if _lachen.size() < LACHEN:
		var p := Pfuetze.neu(ort)
		p.farbe = Color(BIER, 0.6)
		p.radius = 0.45
		add_sibling(p)
		_lachen.append(p)
	var f := Spiel.fistus
	if f and f.global_position.distance_to(ort) < NASS:
		Spiel.stand.flecken.bier = minf(Spiel.stand.flecken.bier + 0.25, 1.0)


func _tropfen(zahl: int, platzt: bool) -> CPUParticles3D:
	var s := CPUParticles3D.new()
	s.amount = zahl
	s.emitting = false
	s.local_coords = false
	s.one_shot = platzt
	s.explosiveness = 1.0 if platzt else 0.0
	s.lifetime = 0.5
	s.direction = Vector3.UP
	s.spread = 65.0 if platzt else 20.0
	s.initial_velocity_min = 1.0 if platzt else 0.1
	s.initial_velocity_max = 3.0 if platzt else 0.5
	s.gravity = Vector3(0, -9, 0)
	s.scale_amount_min = 0.5
	var k := BoxMesh.new()
	k.size = Vector3.ONE * 0.05
	k.material = Bau.farbe(BIER, 0.3)
	s.mesh = k
	return s
