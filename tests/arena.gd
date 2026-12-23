class_name Arena
extends Zone
## Leerer Boden mit Fistus für Tests der Regeln, dazu ein paar Helfer.


func _baue() -> void:
	nummer = Spiel.stand.zone
	var b := StaticBody3D.new()
	b.collision_layer = Kaempfer.EBENE_WELT
	var f := CollisionShape3D.new()
	var k := BoxShape3D.new()
	k.size = Vector3(80, 1, 80)
	f.shape = k
	f.position.y = -0.5
	b.add_child(f)
	netz.add_child(b)


## Neue Arena mit frischem Spielstand. Der Zufall ist fest.
static func neu(lauf: SceneTree, zone_ := 1, biergetrunken := true) -> Arena:
	Spiel.zufall.seed = 1
	Spiel._setze_stand(Spielstand.new())
	Spiel.stand.zone = zone_
	Spiel.koerper.zone = zone_
	Spiel.stand.dauerhaft.pflichtbier = biergetrunken
	Spiel.kampf = Kampfleitung.new()
	Spiel.koerper.pegel = 50.0
	Spiel._prueft_angriffe = false
	var a := Arena.new()
	lauf.root.add_child(a)
	await lauf.physics_frame
	await lauf.physics_frame
	return a


static func weg(a: Arena, lauf: SceneTree) -> void:
	for aktion: String in Belegung.STANDARD:
		Input.action_release(aktion)
	a.queue_free()
	await lauf.process_frame
	await lauf.process_frame


## Eine einfache Figur, die nur einsteckt
func puppe(ort: Vector3, leben := 30.0) -> Kaempfer:
	var k := Kaempfer.new()
	k.position = ort
	k.leben = leben
	k.leben_max = leben
	add_child(k)
	return k


func gegner(ort: Vector3, leben := 30.0) -> Gegner:
	var k := Gegner.new()
	k.position = ort
	k.leben = leben
	k.leben_max = leben
	k.angriffe = ["schlaeger_schlag"]
	add_child(k)
	return k


static func warte(lauf: SceneTree, sekunden: float) -> void:
	for i in ceili(sekunden * 60.0):
		await lauf.physics_frame


static func tippe(lauf: SceneTree, aktion: String, sekunden := 0.05) -> void:
	Input.action_press(aktion)
	await warte(lauf, sekunden)
	Input.action_release(aktion)
	await lauf.physics_frame
	await lauf.physics_frame
