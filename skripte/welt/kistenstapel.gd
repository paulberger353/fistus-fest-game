class_name Kistenstapel
extends Zerstoerbar
## Rutscht um und trifft jeden, der daneben steht.


static func neu_stapel(kennung_: String, groesse_: Vector3) -> Kistenstapel:
	var k := Kistenstapel.new()
	k.kennung = kennung_
	k.groesse = groesse_
	k.tritte = int(Werte.zahl("welt", "tritte.tisch"))
	k.klang = "kisten_rutschen"
	k.zerstoert.connect(k._rutsche)
	return k


func _rutsche() -> void:
	var t := Treffer.neu(self, "kisten", Werte.zahl("welt", "tritte.kisten_schaden"))
	t.taumeln = 0.8
	for k: Kaempfer in get_tree().get_nodes_in_group("figuren"):
		if k.global_position.distance_to(global_position) < 2.2:
			k.nimm_treffer(t.ziele(k))
