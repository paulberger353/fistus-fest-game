class_name Niederlage
extends Zwischenszene
## Bild und Satz nach einer Niederlage mit einer Ausrede.

const SATZ_AB := 2.6

var _satz_ab := INF


func _spiele() -> void:
	kennung = "niederlage_%d" % Spiel.stand.zone
	Ton.musik("")
	# Zone 1 endet im Container, der Club im Klo, das Backstage in der Kiste
	# Im Backstage klappt der Deckel erst im Bild zu, danach kommt die Ausrede
	if Spiel.stand.zone != 3:
		Ton.spiele(["container_aufprall", "klospuelung", "", "container_aufprall"][clampi(Spiel.stand.zone - 1, 0, 3)])
	schwarz(1.0)
	zeige_bild(["container", "klo", "kiste", "container"][clampi(Spiel.stand.zone - 1, 0, 3)])
	_satz_ab = SATZ_AB if Spiel.stand.zone == 3 else 0.0
	if _satz_ab <= 0.0:
		_sage()


func _sage() -> void:
	_satz_ab = INF
	var satz := Texte.zufall("niederlage")
	Ton.erzaehle("fistus", satz)
	var l := Flaechen.text(satz, 56, "blase")
	Flaechen.setze(l, Flaechen.Anker.MITTE, 260, 800 if Spiel.stand.zone == 3 else 740, 1400, 190 if Spiel.stand.zone != 3 else 150)
	flaeche.add_child(l)


func _schritt(_delta: float) -> void:
	if zeit >= _satz_ab:
		_sage()
	if zeit >= Werte.zahl("szenen", "dauer.niederlage"):
		ende()
