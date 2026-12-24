class_name Containerwurf
extends Zwischenszene
## Zum ersten Mal erwischt: Bild vom Container, zwei Sätze, danach steht Fistus am Container.

var _teile: Array[Dictionary] = []
var _text: Label
var _nummer := -1


func _init() -> void:
	super()
	kennung = "container"


func _spiele() -> void:
	schwarz(1.0)
	zeige_bild("container")
	_teile = Texte.dialog(Texte.text("tuersteher.container"))
	_text = Flaechen.text("", 48)
	Flaechen.setze(_text, Flaechen.Anker.MITTE, 360, 740, 1200, 190)
	flaeche.add_child(_text)
	Ton.spiele("container_aufprall")


func _schritt(_delta: float) -> void:
	var dauer := Werte.zahl("szenen", "dauer.container")
	var n := mini(int(zeit / dauer * 2.0), 1)
	if n != _nummer:
		_nummer = n
		_text.text = "%s: %s" % [_teile[n].wer, _teile[n].text]
		Ton.rede(Spiel.zone.sprecher.get(_teile[n].wer), _teile[n].text)
		if n == 1:
			Ton.spiele("container_deckel")
	if zeit >= dauer:
		ende()


func _ergebnis() -> void:
	Spiel.zone.setze_an_container()
