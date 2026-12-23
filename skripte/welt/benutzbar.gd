class_name Benutzbar
extends Node3D
## Etwas in der Welt, das E benutzt. Figuren und Sachen haben dieselben drei Methoden:
## hinweis (leer heißt gerade nicht benutzbar), benutze und griffpunkt.

signal benutzt

var wort := ""
var aktiv := true
## Höhe des Punkts, auf den man schauen muss
var hoehe := 0.0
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
	return wort if aktiv else ""


func benutze(_fistus: Node3D) -> void:
	benutzt.emit()


func griffpunkt() -> Vector3:
	return global_position + Vector3.UP * hoehe
