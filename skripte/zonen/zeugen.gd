class_name Zeugen
extends Node
## Was die Leute einer Zone mitbekommen: gesehene Schandtaten und Zeugen einer Tötung. Was ablenkt, steht in Unruhe.

## Taten, die ihr Opfer immer bemerkt
const AM_OPFER := ["reissen", "anpinkeln", "beleidigen", "ausziehen"]
## Womit sich Fistus herausredet, sonst mit fistus.unschuldig
const AUSREDEN := {"tot_messer": "fistus.unschuldig_messer", "feuer": "fistus.unschuldig_feuer", "pinkeln": "fistus.unschuldig_pinkeln", "anpinkeln": "fistus.unschuldig_pinkeln"}

var _streitet_ab := ""
var _rest := 0.0


func _ready() -> void:
	Ereignisse.schandtat.connect(_bei_schandtat)
	Ereignisse.liegt.connect(func(wer: Kaempfer, tot: bool, durch_fistus: bool) -> void:
		if tot and durch_fistus:
			bezeuge_toetung(wer))


func _physics_process(delta: float) -> void:
	if not _streitet_ab.is_empty():
		_rest -= delta
		if _rest <= 0.0:
			if Spiel.fistus and Spiel.fistus.angreifbar():
				Spiel.fistus.sagt(Texte.zufall(_streitet_ab))
			_streitet_ab = ""


## Sieht gerade ein Gast oder die Security, was Fistus tut?
func jemand_sieht() -> bool:
	return get_tree().get_nodes_in_group("figuren").any(func(k: Kaempfer) -> bool:
		return k.sieht_fistus() or k is Security and k.hat_im_blick())


func _bei_schandtat(art: String, _ort: Vector3, opfer: Node) -> void:
	if not Schandtaten.ist_art(art) or art == "klauen_heimlich":
		return
	if not (art == "klauen" or art in AM_OPFER and opfer is Kaempfer and not opfer.liegt or jemand_sieht()):
		return
	if Spiel.zone.ruf and Spiel.zone.ruf.ist_beteiligt(opfer):
		return
	Spiel.zone.tat_gesehen(art, opfer)
	if art == "pinkeln":
		for g: Kaempfer in get_tree().get_nodes_in_group("figuren"):
			if g is Gast and g.sieht_fistus():
				g.entsetzt()
	if _streitet_ab.is_empty() and Spiel.zufall.randf() < Werte.zahl("figuren", "sicht.abstreiten"):
		_streitet_ab = AUSREDEN.get(art, "fistus.unschuldig")
		_rest = Werte.zahl("figuren", "sicht.abstreiten_nach")


## Wer die Tötung sieht, rennt schreiend weg. In der großen Prügelei und in Bosskämpfen bleiben alle.
func bezeuge_toetung(opfer: Kaempfer) -> void:
	if not Spiel.zone.gegner_name().is_empty():
		return
	var gesehen := false
	var weite := Werte.zahl("figuren", "sicht.toetung")
	for k: Kaempfer in get_tree().get_nodes_in_group("figuren"):
		if k == opfer or not (k is Gast or k is Security) or not k.sieht_tat(opfer, weite):
			continue
		gesehen = true
		if k is Konstantin:
			Ton.stimme(k, "schrei")
			k.renne_in_den_hof()
		elif k is Gast and k.kennung.is_empty() and not k.wuetend:
			Ton.stimme(k, "schrei")
			k.flieh()
	if gesehen:
		Spiel.zone.toetung_gesehen()
