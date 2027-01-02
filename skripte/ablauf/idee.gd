class_name Idee
extends Zwischenszene
## Neuer Angriff: Die Zeit steht, ein kurzer Film zeigt, was Fistus jetzt kann, am Ende steht der Name mit seiner Taste.

var angriff := ""
var film: Kurzfilm
var tafel: KurzfilmTafel


static func neu(angriff_: String) -> Idee:
	var i := Idee.new()
	i.angriff = angriff_
	i.kennung = "idee_" + angriff_
	i.balken = false
	i.unterbricht = false
	return i


## Neue Szenen lassen sich gleich beim ersten Mal überspringen
func darf_ueberspringen() -> bool:
	return true


func _spiele() -> void:
	# Im Film steht nur sein eigener Text, wer gerade redet, ist so lange nicht zu lesen
	var blasen: CanvasItem = Spiel.zone.anzeige.blasen if Spiel.zone and Spiel.zone.anzeige else null
	if blasen:
		blasen.visible = false
		tree_exiting.connect(func() -> void:
			if is_instance_valid(blasen):
				blasen.visible = true)
	# Der Stoß schwillt genau bis zum Standbild an
	Ton.mach_leiser(Werte.zahl("kampf", "freischalten.moment"))
	Ton.spiele("anschwellen")
	film = Kurzfilm.neu(angriff)
	tafel = KurzfilmTafel.neu(angriff)
	film.tafel = tafel
	flaeche.add_child(film)
	flaeche.add_child(tafel)


func _schritt(delta: float) -> void:
	film.schritt(delta)
	if zeit >= Werte.zahl("kampf", "freischalten.moment"):
		ende()
