class_name Statist
extends Node3D
## Gehört zum Bild wie ein Möbel: steht, sitzt oder liegt an seinem Platz, sagt ab und zu etwas und lässt sich nicht verletzen.
## Kein Kämpfer, darum rennt er auch nie weg und zählt nicht zu den Gästen.

var figur: Figur
var modell := ""
## Abschnitt der Sätze, die er von selbst sagt, leer heißt: keine
var saetze := ""
var stimme := "mann_hell"
var name_text := ""
var hoerweite := 6.0
## Kürzester und längster Abstand der Sätze
var pause := Vector2(9.0, 16.0)
## Leer heißt: E macht hier nichts
var wort := ""
## Wird mit Fistus aufgerufen, wenn er E drückt
var tat := Callable()

var _bis_satz := 3.0


static func neu(modell: String, ort: Vector3, dreh: float, haltung := "stehen", ton := Color.WHITE) -> Statist:
	var s := Statist.new()
	s._richte(modell, ort, dreh, haltung, ton)
	return s


func _richte(modell_: String, ort: Vector3, dreh: float, haltung: String, ton: Color) -> void:
	modell = modell_
	position = ort
	rotation.y = deg_to_rad(dreh)
	figur = Figur.spielfigur(modell, ton)
	figur.grundhaltung = haltung
	if Gast.MODELLE.has(modell):
		figur.scale = Vector3.ONE * Gast.MODELLE[modell][0] / 1.8
		stimme = Gast.MODELLE[modell][1]


func _ready() -> void:
	add_to_group("statisten")
	add_to_group("beschimpfbar")
	add_child(figur)
	figur.laufe(0.0)
	_mach_schlagbar()
	if not wort.is_empty():
		add_to_group("benutzbar")


func _physics_process(delta: float) -> void:
	if Spiel.fistus == null or Spiel.szene != null:
		return
	_bis_satz -= delta
	if _bis_satz <= 0.0 and not saetze.is_empty() and hoert():
		_bis_satz = Spiel.zufall.randf_range(pause.x, pause.y)
		sagt(Texte.zufall(saetze))


func _mach_schlagbar() -> void:
	var sitzt := figur.grundhaltung != "stehen"
	Einstecker.an(self, figur, Einstecker.Art.SITZT if sitzt else Einstecker.Art.STEHT, "statist.geschlagen", 1.4 if sitzt else 1.8)


func hoert() -> bool:
	return Kaempfer.weit(Spiel.fistus.global_position, global_position) < hoerweite and absf(Spiel.fistus.global_position.y - global_position.y) < 2.5


func sagt(text: String) -> void:
	Ereignisse.sprechblase.emit(self, text, 0.0)


func beleidigt() -> void:
	_bis_satz = pause.x
	sagt(Texte.zufall("statist.beleidigt"))


func kopf() -> Vector3:
	return _knochen("Head") + Vector3.UP * 0.25


func _knochen(name_: String) -> Vector3:
	return (figur.skelett.global_transform * figur.skelett.get_bone_global_pose(figur.skelett.find_bone(name_))).origin


func griffpunkt() -> Vector3:
	return _knochen("UpperChest")


func hinweis(_f: Node3D) -> String:
	return wort


func benutze(f: Node3D) -> void:
	if tat.is_valid():
		tat.call(f)
