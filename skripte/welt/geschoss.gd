class_name Geschoss
extends Node3D
## Etwas Geworfenes: Flaschen von Fistus, Kabeltrommeln, Schallplatten. Trifft das Erste im Weg.

signal gelandet(ort: Vector3)

var treffer: Treffer
var tempo := Vector3.ZERO
var schwere := 4.0
var radius := 0.25
## Weiter fliegt es nicht
var weite := 12.0
## Wird nach dem Flug zu einer Sache am Boden, null heißt: ist weg
var sache: Sache
## Durchschlägt Getroffene, etwa eine rollende Trommel
var rollt := false
var flugton := ""

var _weg := 0.0
var _getroffen := []


static func neu(t: Treffer, netz: Node3D, von: Vector3, tempo_: Vector3) -> Geschoss:
	var g := Geschoss.new()
	g.treffer = t
	g.position = von
	g.tempo = tempo_
	if netz:
		g.add_child(netz)
	return g


func _physics_process(delta: float) -> void:
	tempo.y -= schwere * delta
	var schritt := tempo * delta
	if get_child_count() > 0:
		get_child(0).rotate_object_local(Vector3.RIGHT, delta * 11.0)
	var raum := get_world_3d().direct_space_state
	var ende := global_position + schritt
	# Erst die Wand: Wer dahinter steht, bekommt nichts ab
	var wand := raum.intersect_ray(PhysicsRayQueryParameters3D.create(global_position, ende, Kaempfer.EBENE_WELT))
	if not wand.is_empty() and not rollt:
		ende = wand.position
	for k: Node3D in _moegliche():
		if k in _getroffen or k == treffer.taeter:
			continue
		var mitte: Vector3 = k.mitte()
		var nah := Geometry3D.get_closest_point_to_segment(mitte, global_position, ende)
		if Vector2(nah.x - mitte.x, nah.z - mitte.z).length() < 0.4 + radius and absf(nah.y - mitte.y) < 1.0 + radius and _frei(raum, nah, mitte):
			_getroffen.append(k)
			treffer.richtung = Vector3(tempo.x, 0, tempo.z).normalized()
			if _triff(k) and not rollt:
				_lande(nah)
				return
	if not wand.is_empty():
		if rollt and wand.normal.y > 0.7:
			tempo.y = 0.0
			schwere = 0.0
			global_position.y = wand.position.y + radius
		else:
			var z: Node = wand.collider
			while z and not z.has_method("nimm_treffer"):
				z = z.get_parent()
			if z and treffer.taeter == Spiel.fistus:
				z.nimm_treffer(treffer)
			_lande(wand.position + wand.normal * 0.05)
			return
	global_position = ende
	_weg += schritt.length()
	if _weg > weite * 1.6 or (rollt and _weg > weite):
		_lande(global_position)


## Steht zwischen dem Geworfenen und ihm eine Wand? Von ihm aus geschaut, denn das Geworfene klebt vielleicht schon daran.
func _frei(raum: PhysicsDirectSpaceState3D, von: Vector3, bis: Vector3) -> bool:
	return raum.intersect_ray(PhysicsRayQueryParameters3D.create(bis, von, Kaempfer.EBENE_WELT)).is_empty()


func _triff(k: Node3D) -> bool:
	if treffer.taeter == Spiel.fistus and k is Kaempfer:
		return Spiel.fistus.angriffe.treffe_mit(k, treffer)
	return k.nimm_treffer(treffer)


func _moegliche() -> Array:
	var alle := get_tree().get_nodes_in_group("figuren").filter(func(k: Kaempfer) -> bool: return not k.liegt and not k.fliegt and not k.gepackt)
	if Spiel.fistus and treffer.taeter != Spiel.fistus:
		alle.append(Spiel.fistus)
	elif treffer.taeter:
		alle.append_array(get_tree().get_nodes_in_group("einstecker"))
	return alle


func _lande(ort: Vector3) -> void:
	if sache:
		if sache.klasse() == "flasche":
			Ton.spiele("glas_splittert", ort)
		else:
			LoseSache.wirf_hin(sache, ort + Vector3.UP * 0.05, Vector3.UP, 0.05)
	if treffer.taeter == Spiel.fistus and Spiel.zone:
		Spiel.zone.wurf_landet(ort)
	gelandet.emit(ort)
	queue_free()
