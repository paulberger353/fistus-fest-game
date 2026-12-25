class_name Tuer
extends StaticBody3D
## Tür, die mit E aufgeht und dann offen bleibt. Verschlossen reagiert sie nicht oder wackelt nur.

signal geoeffnet
## E an der verschlossenen Tür
signal vergeblich

var offen := false
var verschlossen := false
## Auch verschlossen zeigt sie den Hinweis und meldet den Versuch
var laesst_probieren := false
## Warum sie zu ist. Das steht da, wenn Fistus es trotzdem versucht
var grund := ""
var breite := 1.2
var hoehe := 2.2
var _blatt: Node3D


static func neu(ort: Vector3, breite_: float, hoehe_: float, dreh := 0.0, ton := Color("#4a3550")) -> Tuer:
	var t := Tuer.new()
	t.breite = breite_
	t.hoehe = hoehe_
	t.position = ort
	t.rotation_degrees.y = dreh
	t._blatt = Node3D.new()
	t._blatt.position.x = -breite_ / 2.0
	t.add_child(t._blatt)
	t._blatt.add_child(Bau.klotz(Vector3(breite_ / 2.0, 0, 0), Vector3(breite_, hoehe_, 0.12), ton))
	t._blatt.add_child(Bau.klotz(Vector3(breite_ - 0.15, 1.0, 0), Vector3(0.12, 0.05, 0.24), Color("#c9b070")))
	return t


func _ready() -> void:
	add_to_group("benutzbar")
	collision_layer = Kaempfer.EBENE_WELT
	collision_mask = 0
	var f := CollisionShape3D.new()
	var k := BoxShape3D.new()
	k.size = Vector3(breite, hoehe, 0.2)
	f.shape = k
	f.position.y = hoehe / 2.0
	add_child(f)


func hinweis(_f: Node3D) -> String:
	return "" if offen or (verschlossen and not laesst_probieren) else Texte.text("wort.oeffnen")


func benutze(_f: Node3D) -> void:
	if verschlossen:
		vergeblich.emit()
	else:
		oeffne()


func griffpunkt() -> Vector3:
	return global_position + Vector3.UP * 1.1


func oeffne() -> void:
	if offen:
		return
	offen = true
	collision_layer = 0
	Ton.spiele("tuer_auf", global_position, "einrichtung")
	create_tween().tween_property(_blatt, "rotation:y", deg_to_rad(100.0), 0.35)
	geoeffnet.emit()


func schliesse() -> void:
	if not offen:
		return
	offen = false
	collision_layer = Kaempfer.EBENE_WELT
	Ton.spiele("tuer_zu", global_position, "einrichtung")
	create_tween().tween_property(_blatt, "rotation:y", 0.0, 0.35)
