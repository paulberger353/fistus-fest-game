class_name Niederlage
extends Zwischenszene
## Bild und Satz nach einer Niederlage mit einer Ausrede.

const SATZ_AB := 2.6

var _satz_ab := INF


func _spiele() -> void:
	kennung = "niederlage_%d" % Spiel.stand.zone
	Ton.musik("")
	# Zone 1 endet im Container, der Club im Klo, das Backstage in der Kiste, von der Bühne trägt ihn die Menge hinaus.
	# Außer im Container passiert es erst im Bild, samt Ton, danach kommt die Ausrede
	var im_bild: bool = Spiel.stand.zone >= 2
	# Die Halle dahinter sieht keiner, also zeichnet sie auch keiner
	get_viewport().disable_3d = true
	if not im_bild:
		Ton.spiele("container_aufprall")
	schwarz(1.0)
	zeige_bild(["container", "klo", "kiste", "haende"][clampi(Spiel.stand.zone - 1, 0, 3)])
	_satz_ab = SATZ_AB if im_bild else 0.0
	if _satz_ab <= 0.0:
		_sage()


func _sage() -> void:
	_satz_ab = INF
	var satz := Texte.zufall("niederlage")
	Ton.erzaehle("fistus", satz)
	var l := Flaechen.text(satz, 56, "blase")
	Flaechen.setze(l, Flaechen.Anker.MITTE, 260, 800 if Spiel.stand.zone >= 2 else 740, 1400, 150 if Spiel.stand.zone >= 2 else 190)
	flaeche.add_child(l)


func _schritt(_delta: float) -> void:
	if zeit >= _satz_ab:
		_sage()
	if zeit >= Werte.zahl("szenen", "dauer.niederlage"):
		ende()


## Auch wenn die Szene mit ihrer Zone verschwindet
func _exit_tree() -> void:
	get_viewport().disable_3d = false
