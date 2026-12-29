class_name Entzugsleuchten
extends Node
## Im Entzug leuchtet alles Konsumierbare in der Nähe, auch durch Wände. Essen leuchtet deutlich schwächer.

const TAKT := 0.2

## Netz -> true, solange es leuchtet
var an := {}

var _stark := _stoff("entzug.leuchten_stark")
var _schwach := _stoff("entzug.leuchten_essen")
var _rest := 0.0


static func _stoff(wert: String) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = load("res://shader/entzug.gdshader")
	m.set_shader_parameter("staerke", Werte.zahl("fistus", wert))
	return m


func _physics_process(delta: float) -> void:
	_rest -= delta
	if Spiel.koerper.entzug == 0:
		if not an.is_empty():
			_setze({})
	elif _rest <= 0.0:
		_rest = TAKT
		_setze(_suche())


func _setze(neu: Dictionary) -> void:
	for m: Variant in an:
		if is_instance_valid(m) and not neu.has(m):
			m.material_overlay = null
	for m: MeshInstance3D in neu:
		m.material_overlay = _stark if neu[m] else _schwach
	an = neu


## Netz -> true für Alkohol und Drogen, false für alles andere
func _suche() -> Dictionary:
	var gefunden := {}
	var f := Spiel.fistus
	if f == null:
		return gefunden
	var weite := Werte.zahl("fistus", "entzug.leuchten")
	for n: Node3D in get_tree().get_nodes_in_group("benutzbar"):
		if n.is_queued_for_deletion() or n.global_position.distance_to(f.global_position) > weite:
			continue
		var was := ""
		var wurzel: Node = n
		if n is Benutzbar:
			was = n.konsum if n.aktiv and n.visible else ""
			if n.netz:
				wurzel = n.netz
		elif n is Vorrat.Stueck or n is LoseSache:
			was = n.sache.substanz() if n.sache.voll() and not n.sache.ist_waffe() else ""
		elif n is Kaempfer and n.sache and n.figur and n.sache.voll() and not n.sache.ist_waffe() and not (n.liegt and n.durchsucht):
			was = n.sache.substanz()
			wurzel = n.figur.sache_in_hand(n.sache_seite)
		if was.is_empty() or was == "zigarette" or wurzel == null:
			continue
		var stark: bool = Werte.wort("substanzen", was + ".art") in ["alkohol", "droge"]
		if wurzel is MeshInstance3D:
			gefunden[wurzel] = stark
		for m: MeshInstance3D in wurzel.find_children("*", "MeshInstance3D", true, false):
			gefunden[m] = stark
	return gefunden
