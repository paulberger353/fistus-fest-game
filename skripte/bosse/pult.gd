class_name Pult
extends Node3D
## Ingos Frühstück: Portionen auf dem DJ-Pult, die er in Phase 2 nimmt. Fistus darf sie ihm wegnehmen.

const ART := {"kokain": "tuetchen", "schnaps": "schnaps", "pilze": "pilz"}

## Portion je Name, Reihenfolge wie auf dem Pult
var portionen: Array[Dictionary] = []


static func neu(ort: Vector3) -> Pult:
	var p := Pult.new()
	p.position = ort
	return p


func _ready() -> void:
	var liste := []
	for name_: String in ART:
		for i in int(Werte.zahl("bosse", "ingo." + name_)):
			liste.append(name_)
	for i in liste.size():
		var b := Benutzbar.neu(Texte.text("wort.nehmen"), Vector3(-1.2 + i * 0.34, 0, 0.36))
		b.konsum = Sache.ARTEN[ART[liste[i]]].substanz
		var p := {"name": liste[i], "knoten": b}
		b.benutzt.connect(func() -> void: _an_fistus(p))
		b.add_child(Sache.hole_netz(ART[liste[i]]))
		add_child(b)
		portionen.append(p)


func rest() -> int:
	return portionen.size()


func _entferne(p: Dictionary) -> bool:
	if not p in portionen:
		return false
	portionen.erase(p)
	p.knoten.queue_free()
	return true


## Das Pult steht in Flammen, alles darauf ist hin.
func verbrenne() -> void:
	for p: Dictionary in portionen.duplicate():
		_entferne(p)


func _an_fistus(p: Dictionary) -> void:
	var substanz: String = Sache.ARTEN[ART[p.name]].substanz
	Spiel.fistus.haende.trinke_direkt(substanz, func() -> void: _entferne(p))


## Ingo greift zu. Leer heißt: nichts mehr da.
func nimm_eine() -> String:
	if portionen.is_empty():
		return ""
	var p: Dictionary = portionen[Spiel.zufall.randi() % portionen.size()]
	_entferne(p)
	return p.name
