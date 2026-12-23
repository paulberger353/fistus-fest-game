class_name Niederlage
extends Zwischenszene
## Texttafel nach einer Niederlage mit einer Ausrede.


func _spiele() -> void:
	kennung = "niederlage_%d" % Spiel.stand.zone
	Ton.musik("")
	# Zone 1 endet im Container, der Club im Klo, das Backstage in der Kiste
	Ton.spiele(["container_aufprall", "klospuelung", "kiste_klappt", "container_aufprall"][clampi(Spiel.stand.zone - 1, 0, 3)])
	schwarz(1.0)
	var satz := Texte.zufall("niederlage")
	Ton.erzaehle("fistus", satz)
	var l := Flaechen.text(satz, 56, "blase")
	Flaechen.setze(l, Flaechen.Anker.MITTE, 260, 380, 1400, 300)
	flaeche.add_child(l)


func _schritt(_delta: float) -> void:
	if zeit >= Werte.zahl("szenen", "dauer.niederlage"):
		ende()
