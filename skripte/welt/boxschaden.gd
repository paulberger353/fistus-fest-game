class_name Boxschaden
extends Node3D
## Eine zertretene Lautsprecherbox: Sie knistert, und in ihrer Nähe verliert die Musik die Höhen.

static var _an := false

var box: Zerstoerbar


## An jede Box der Tanzfläche hängen
static func an(box_: Zerstoerbar) -> void:
	var b := Boxschaden.new()
	b.box = box_
	box_.add_child(b)


func _ready() -> void:
	_an = false
	if box.kaputt:
		_knistere()
	else:
		box.zerstoert.connect(_knistere)


func _knistere() -> void:
	add_to_group("kaputte_boxen")
	Ton.schleife("box_knistert", self)


func _physics_process(_delta: float) -> void:
	if not is_in_group("kaputte_boxen") or get_tree().get_first_node_in_group("kaputte_boxen") != self or Spiel.fistus == null:
		return
	var nah := get_tree().get_nodes_in_group("kaputte_boxen").any(func(b: Node3D) -> bool:
		return b.global_position.distance_to(Spiel.fistus.global_position) < Werte.zahl("welt", "ablenken.box_dumpf"))
	if nah != _an:
		_an = nah
		Ton.musikfilter(Werte.zahl("welt", "ablenken.box_grenze") if nah else 0.0)
