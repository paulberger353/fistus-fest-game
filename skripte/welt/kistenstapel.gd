class_name Kistenstapel
extends Zerstoerbar
## Rutscht um und trifft jeden, der im Weg steht.

var _durch_fistus := false


static func neu_stapel(kennung_: String, groesse_: Vector3) -> Kistenstapel:
	var k := Kistenstapel.new()
	k.kennung = kennung_
	k.groesse = groesse_
	k.tritte = int(Werte.zahl("welt", "tritte.tisch"))
	k.klang = "kisten_rutschen"
	k.zerstoert.connect(k._rutsche)
	return k


func zerstoere(durch_fistus: bool) -> void:
	_durch_fistus = durch_fistus
	super(durch_fistus)


## Tritt Fistus dagegen, rutschen die Kisten von ihm weg, und ein K. o. zählt für ihn.
func _rutsche() -> void:
	var t := Treffer.neu(Spiel.fistus if _durch_fistus else self, "kisten", Werte.zahl("welt", "tritte.kisten_schaden"))
	t.taumeln = 0.8
	for k: Kaempfer in get_tree().get_nodes_in_group("figuren"):
		if k.global_position.distance_to(global_position) < 2.2:
			k.nimm_treffer(t.ziele(k))
	var f := Spiel.fistus
	if f and not _durch_fistus and f.global_position.distance_to(global_position) < 2.2:
		f.nimm_treffer(t.ziele(f))
