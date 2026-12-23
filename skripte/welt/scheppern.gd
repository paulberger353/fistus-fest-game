class_name Scheppern
extends Node3D
## Loses Blech am Kombi scheppert auf jedem Schlag des Technos, ab 5 m ist es stumm. Pflichtenheft, Kapitel 20.

var _schlag := -1


func _process(_delta: float) -> void:
	var f := Spiel.fistus
	if f == null or f.global_position.distance_to(global_position) > Werte.zahl("ton", "hoerweite.kombi"):
		return
	var s := Ton.schlag()
	if s != _schlag:
		_schlag = s
		if s >= 0:
			Ton.spiele("kombi_scheppern", global_position, "einrichtung", "Geraeusche", Werte.zahl("ton", "hoerweite.kombi"))
