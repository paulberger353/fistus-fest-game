class_name Benutzbar
extends Node3D
## Etwas in der Welt, das E benutzt. Figuren und Sachen haben dieselben drei Methoden:
## hinweis (leer heißt gerade nicht benutzbar), benutze und griffpunkt.

signal benutzt

var wort := ""
var aktiv := true
## Sagt, ob gerade ein anderer darauf sitzt. Leer heißt: nie
var belegt := Callable()
## Warum es gerade nicht geht. Das steht da, wenn Fistus es trotzdem versucht
var grund := ""
## Höhe des Punkts, auf den man schauen muss
var hoehe := 0.0
## So hoch ragt es von dort auf. Hinschauen zählt auf der ganzen Höhe, sonst gewinnt Kleinkram daneben.
var ragt := 0.0
## Was man hier zu sich nimmt, Name aus substanzen.cfg. Leer heißt: nichts.
var konsum := ""
## Netz, das im Entzug leuchtet, wenn es nicht darunter hängt
var netz: Node3D


static func neu(wort_: String, ort: Vector3, tut: Callable = Callable()) -> Benutzbar:
	var b := Benutzbar.new()
	b.wort = wort_
	b.position = ort
	if tut.is_valid():
		b.benutzt.connect(tut)
	return b


func _ready() -> void:
	add_to_group("benutzbar")


func hinweis(_fistus: Node3D) -> String:
	return wort if aktiv and not (belegt.is_valid() and belegt.call()) else ""


func benutze(_fistus: Node3D) -> void:
	benutzt.emit()


func griffpunkt() -> Vector3:
	return global_position + Vector3.UP * (hoehe + ragt / 2.0)


## Die Stelle, die dem Blick am nächsten ist
func blickpunkt(auge: Vector3, blick: Vector3) -> Vector3:
	var unten := global_position + Vector3.UP * hoehe
	if ragt <= 0.0:
		return unten
	return Geometry3D.get_closest_points_between_segments(auge, auge + blick * 4.0, unten, unten + Vector3.UP * ragt)[1]
