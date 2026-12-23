class_name Zone
extends Node3D
## Gemeinsames aller Zonen: Aufbau, Wegenetz, Startpunkt, Sollzahl der Gäste.
## Unterklassen bauen in _baue ihre Räume und stellen in _bevoelkere die Figuren hin.

signal fertig_gebaut

var nummer := 1
var start := Vector3.ZERO
## Blickrichtung am Start in Grad
var start_blick := 0.0
var netz: NavigationRegion3D
## Aktuelles Ziel für den Testspieler: Punkt oder Figur, dazu ein Name
var ziel_name := ""
## Geräusch der Schritte
var schritt := "schritt_beton"
var nasser_boden := false
## Name aus den Texten -> Figur, für Gespräche
var sprecher := {}
var krawatte: Krawatte
var anzeige: Anzeige


func _enter_tree() -> void:
	Spiel.zone = self


func _exit_tree() -> void:
	if Spiel.zone == self:
		Spiel.vergiss_zone()


func _ready() -> void:
	netz = NavigationRegion3D.new()
	netz.name = "Netz"
	add_child(netz)
	_baue()
	_backe()
	_stelle_fistus_auf()
	_bevoelkere()
	fertig_gebaut.emit()


func _stelle_fistus_auf() -> void:
	anzeige = Anzeige.new()
	add_child(anzeige)
	krawatte = Krawatte.new()
	add_child(krawatte)
	var f := Fistus.new()
	f.position = start
	f.rotation.y = deg_to_rad(start_blick)
	Spiel.fistus = f
	add_child(f)


func _baue() -> void:
	pass


func _bevoelkere() -> void:
	pass


func _backe() -> void:
	var n := NavigationMesh.new()
	n.geometry_parsed_geometry_type = NavigationMesh.PARSED_GEOMETRY_STATIC_COLLIDERS
	n.geometry_collision_mask = Kaempfer.EBENE_WELT
	n.agent_radius = 0.4
	n.agent_height = 1.8
	n.agent_max_climb = 0.3
	n.cell_size = 0.1
	n.cell_height = 0.1
	netz.navigation_mesh = n
	netz.bake_navigation_mesh(false)


## Was Fistus als Nächstes tun muss. Der Testspieler fragt das ab.
## Felder: name, ort (Vector3), tat (gehen, benutzen, schlagen, trinken, warten), ziel (Node3D, optional)
func naechstes_ziel() -> Dictionary:
	return {}


func hat_kennung_zerstoert(kennung: String) -> bool:
	return kennung in Spiel.stand.zerstoert


## Gegen wen eine Niederlage zählt, leer heißt: gegen niemand Besonderen
func gegner_name() -> String:
	return ""


## Neue Angriffe warten, solange etwas Wichtiges läuft
func darf_lernen() -> bool:
	return not Spiel.fistus.in_pruefung


## Mausbewegung während der Türprüfung
func maus_bewegt(_waagerecht: float) -> void:
	pass


## Nächste Figur, die Fistus gerade sieht
func zeuge() -> Kaempfer:
	var bester: Kaempfer = null
	for k: Kaempfer in get_tree().get_nodes_in_group("figuren"):
		if k.sieht_fistus() and (bester == null or k.abstand(Spiel.fistus) < bester.abstand(Spiel.fistus)):
			bester = k
	return bester
