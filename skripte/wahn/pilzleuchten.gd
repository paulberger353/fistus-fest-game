class_name Pilzleuchten
extends Entzugsleuchten
## Unter Pilzen leuchten Beute und offene Gegner golden, auch durch Wände.


func _init() -> void:
	_stark.set_shader_parameter("farbe", Color("#ffcf40"))
	_schwach.set_shader_parameter("farbe", Color("#ffcf40"))


func _physics_process(delta: float) -> void:
	_rest -= delta
	# Im Entzug leuchtet ohnehin schon alles
	if not Spiel.koerper.hat("pilze") or Spiel.koerper.entzug > 0:
		if not an.is_empty():
			_setze({})
	elif _rest <= 0.0:
		_rest = TAKT
		_setze(_suche())


func _suche() -> Dictionary:
	var gefunden := {}
	var f := Spiel.fistus
	if f == null:
		return gefunden
	var weite := Werte.zahl("substanzen", "wirkung_pilze.leuchten")
	for n: Node3D in get_tree().get_nodes_in_group("benutzbar"):
		if n.is_queued_for_deletion() or n.global_position.distance_to(f.global_position) > weite:
			continue
		var wurzel: Node = null
		if n is Vorrat.Stueck or n is LoseSache:
			wurzel = n
		elif n is Kaempfer and n.figur:
			if n.ist_offen():
				wurzel = n.figur
			elif n.sache and n.sache.voll() and not (n.liegt and n.durchsucht):
				wurzel = n.figur.sache_in_hand(n.sache_seite)
		if wurzel == null:
			continue
		if wurzel is MeshInstance3D:
			gefunden[wurzel] = true
		for m: MeshInstance3D in wurzel.find_children("*", "MeshInstance3D", true, false):
			gefunden[m] = true
	return gefunden
