class_name Niederlage
extends Zwischenszene
## Bild und Satz nach einer Niederlage mit einer Ausrede.


func _spiele() -> void:
	kennung = "niederlage_%d" % Spiel.stand.zone
	Ton.musik("")
	# Zone 1 endet im Container, der Club im Klo, das Backstage in der Kiste
	Ton.spiele(["container_aufprall", "klospuelung", "kiste_klappt", "container_aufprall"][clampi(Spiel.stand.zone - 1, 0, 3)])
	schwarz(1.0)
	zeige_bild(["container", "klo", "kiste", "container"][clampi(Spiel.stand.zone - 1, 0, 3)])
	var satz := Texte.zufall("niederlage")
	Ton.erzaehle("fistus", satz)
	var l := Flaechen.text(satz, 56, "blase")
	Flaechen.setze(l, Flaechen.Anker.MITTE, 260, 740, 1400, 190)
	flaeche.add_child(l)


func _schritt(_delta: float) -> void:
	if zeit >= Werte.zahl("szenen", "dauer.niederlage"):
		ende()
