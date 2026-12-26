class_name Grundriss
extends RefCounted
## Grundriss einer Zone, entsteht beim Bauen von selbst: Bau meldet hier jeden Boden, jede Wand, jede Treppe
## und jeden benannten Raum. Daraus zeichnet sich die Übersichtskarte, deshalb stimmt sie immer.

## Räume: name (aus texte, „raum.…"), flaeche (Rect2 in x und z), hoehe (Boden), decke, zeichen (kleines Bild)
var raeume: Array[Dictionary] = []
## Wände mit Höhe: von, bis (Vector2), ab, hoch
var waende: Array[Dictionary] = []
## Öffnungen in Wänden: ort (Vector2), breite, laengs_x, hoehe
var tueren: Array[Dictionary] = []
## Treppen und Rampen: von, bis (Vector3, Mitte der Kanten), breite
var treppen: Array[Dictionary] = []
## Dinge auf der Karte: name, ort, art (theke, buehne, wahrzeichen …), groesse
var marken: Array[Dictionary] = []
## Entdeckungen abseits des Hauptwegs: name, ort, umkreis
var entdeckungen: Array[Dictionary] = []
## Kampfplätze, die mit Absicht frei bleiben (Rect2 in x und z). Alles andere darf nicht leer sein.
var kampfplaetze: Array[Rect2] = []


func raum(name_: String, flaeche: Rect2, hoehe := 0.0, decke := 3.5, zeichen := "") -> void:
	raeume.append({"name": name_, "flaeche": flaeche, "hoehe": hoehe, "decke": decke, "zeichen": zeichen})


## Name des Raums an dieser Stelle, bei mehreren Ebenen der auf passender Höhe. Leer heißt: keiner.
func raum_bei(ort: Vector3) -> String:
	var bester := ""
	var naechste := 1.6
	for r in raeume:
		var ab := absf(ort.y - r.hoehe)
		if r.flaeche.has_point(Vector2(ort.x, ort.z)) and ab < naechste:
			naechste = ab
			bester = r.name
	return bester


## Umriss aller Räume
func ausdehnung() -> Rect2:
	var r := Rect2()
	for i in raeume.size():
		r = raeume[i].flaeche if i == 0 else r.merge(raeume[i].flaeche)
	return r
