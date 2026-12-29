class_name LoseSache
extends RigidBody3D
## Eine Sache, die herumliegt oder gerade durch die Luft fliegt. E nimmt oder fängt sie.

var sache: Sache
## Sekunden, die sie noch als fliegend gilt
var flug := 0.0


static func wirf_hin(sache_: Sache, ort: Vector3, stoss := Vector3.ZERO, flug_ := 0.0) -> LoseSache:
	var l := LoseSache.new()
	l.sache = sache_
	l.flug = flug_
	l.position = ort
	l.linear_velocity = stoss
	if Spiel.laeuft():
		Spiel.zone.add_child(l)
	return l


func _ready() -> void:
	add_to_group("benutzbar")
	add_to_group("lose_sachen")
	collision_layer = Kaempfer.EBENE_SACHEN
	collision_mask = Kaempfer.EBENE_WELT
	mass = 0.5
	angular_damp = 3.0
	var form := CollisionShape3D.new()
	var zylinder := CylinderShape3D.new()
	zylinder.radius = 0.05
	zylinder.height = 0.2
	if sache.ist_waffe():
		var g := Waffen.netz(sache.art).get_aabb()
		zylinder.height = g.size.y
		zylinder.radius = minf(g.size.x, g.size.z) / 2.0
		form.position.y = g.get_center().y
	else:
		form.position.y = 0.1
	form.shape = zylinder
	add_child(form)
	add_child(sache.netz())
	if flug > 0.0:
		angular_velocity = Vector3(6, 2, 3)
	_raeume_auf()


## Über der Höchstzahl verschwindet die älteste, die nicht im Bild ist
func _raeume_auf() -> void:
	var alle := get_tree().get_nodes_in_group("lose_sachen")
	if alle.size() <= int(Werte.zahl("welt", "klauen.sachen")):
		return
	for l: LoseSache in alle:
		if l != self and (Spiel.fistus == null or not Spiel.fistus.sieht(l)):
			l.queue_free()
			return
	alle[0].queue_free()


func _physics_process(delta: float) -> void:
	if global_position.y < -10.0:
		queue_free()
	if flug <= 0.0:
		return
	flug -= delta
	if flug <= 0.0:
		match sache.klasse():
			"becher":
				# Aufgeschlagene Becher laufen aus
				if sache.voll():
					sache.portionen = 0
				Ton.spiele("becher_faellt", global_position, "einrichtung")
			"dose": Ton.spiele("dose_faellt", global_position, "einrichtung")
			"flasche": Ton.spiele("flasche_faellt", global_position, "einrichtung")
			"waffe": Ton.spiele(Waffen.ARTEN[sache.art].klang, global_position, "einrichtung")


func hinweis(_fistus: Node3D) -> String:
	return Texte.text("wort.fangen" if flug > 0.0 else "wort.nehmen")


func benutze(f: Node3D) -> void:
	if flug > 0.0:
		_nimm(f)
	else:
		f.haende.greife(Werte.zahl("welt", "klauen.tisch"), _nimm.bind(f))


func _nimm(f: Node3D) -> void:
	if is_queued_for_deletion():
		return
	queue_free()
	f.haende.nimm(sache)


func griffpunkt() -> Vector3:
	return global_transform * Vector3(0, 0.3, 0) if sache.ist_waffe() else global_position + Vector3.UP * 0.1
