class_name Figur
extends Node3D
## Lädt eine Figur, setzt die Materialien und spielt Animationen ab.

signal getroffen

var spieler: AnimationPlayer
var skelett: Skeleton3D
var liegt := false


static func neu(name_: String) -> Figur:
	var f := Figur.new()
	f.name = name_
	var modell: Node3D = load("res://modelle/%s.glb" % name_).instantiate()
	f.add_child(modell)
	Materialien.anwenden(modell)
	f.spieler = modell.find_children("*", "AnimationPlayer", true, false)[0]
	f.skelett = modell.find_children("*", "Skeleton3D", true, false)[0]
	for a: String in f.spieler.get_animation_list():
		if a in ["ruhe", "drohen", "jubeln"]:
			f.spieler.get_animation(a).loop_mode = Animation.LOOP_LINEAR
	return f


func treffer() -> void:
	if liegt:
		return
	liegt = true
	spieler.play("umfallen")
	getroffen.emit()
