class_name Platte
extends Geschoss
## Ingos Schallplatte. Ein Schlag im richtigen Moment schickt sie zurück, am Ende liegt sie am Boden.

const HOECHSTENS := 14

var werfer: Kaempfer
var kommt_zurueck := false


static func wirf(von_wem: Kaempfer, t: Treffer, von: Vector3, nach: Vector3) -> Platte:
	var p := Platte.new()
	p.werfer = von_wem
	p.treffer = t
	p.position = von
	p.schwere = 0.0
	p.radius = 0.2
	p.weite = Werte.zahl("bosse", "ingo_platte.reichweite")
	p.tempo = (nach - von).normalized() * Werte.zahl("bosse", "ingo_platte.tempo")
	p.add_child(Sache.hole_netz("schallplatte"))
	return p


func _physics_process(delta: float) -> void:
	var f := Spiel.fistus
	var schlag: String = f.handlung.get("name", "") if f else ""
	if not kommt_zurueck and (schlag in ["leicht", "flasche", "splitter", "dose", "becher"] or Waffen.ist(schlag)):
		var weg := global_position - f.mitte()
		if Vector2(weg.x, weg.z).length() < Werte.zahl("bosse", "ingo_platte.zurueck") and f.vorn().dot(weg.normalized()) > 0.2:
			_haue_zurueck()
	super(delta)
	if get_child_count() > 0:
		# Eine Platte dreht sich flach, nicht wie eine Flasche
		get_child(0).rotation = Vector3(0.0, _weg * 4.0, 0.12)


func _haue_zurueck() -> void:
	kommt_zurueck = true
	var t := Treffer.neu(Spiel.fistus, "platte_zurueck", Werte.zahl("bosse", "ingo_platte.zurueck_schaden"))
	t.taumeln = Werte.zahl("bosse", "ingo_platte.zurueck_taumeln")
	t.schwer = true
	treffer = t
	_getroffen = []
	_weg = 0.0
	tempo = (werfer.mitte() - global_position).normalized() * tempo.length() * 1.4
	Ton.spiele("platte_trifft", global_position)


func _triff(k: Node3D) -> bool:
	var saß := super(k)
	if saß:
		Ton.spiele("platte_trifft", global_position)
		if kommt_zurueck and k == werfer:
			werfer.sagt(Texte.text("ingo.selbst_getroffen"))
	return saß


func _lande(ort: Vector3) -> void:
	var boden := Sache.hole_netz("schallplatte")
	boden.add_to_group("platten")
	boden.position = Vector3(ort.x, Spiel.zone.start.y, ort.z)
	Spiel.zone.add_child(boden)
	var alle := get_tree().get_nodes_in_group("platten")
	if alle.size() > HOECHSTENS:
		alle[0].queue_free()
	gelandet.emit(ort)
	queue_free()
