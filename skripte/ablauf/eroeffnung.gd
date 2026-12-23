class_name Eroeffnung
extends Zwischenszene
## Texttafel vor Zone 1: Fistus grölt sein Lied vor, Ingo macht ihn fertig, dann scheppert der Container.

var _text: Label
var _teil := 0


func _init() -> void:
	super()
	kennung = "eroeffnung"


func _spiele() -> void:
	schwarz(1.0)
	_text = Flaechen.text("", 60)
	Flaechen.setze(_text, Flaechen.Anker.MITTE, 260, 340, 1400, 400)
	flaeche.add_child(_text)
	Ton.musik("techno")


func _schritt(_delta: float) -> void:
	var ganz := Werte.zahl("szenen", "dauer.eroeffnung")
	if _teil == 0 and zeit > ganz * 0.08:
		_teil = 1
		_text.text = Texte.text("szene.doedoe")
		Ton.spiele("fistus_bruellen", null, "stimmen", "Stimmen")
	elif _teil == 1 and zeit > ganz * 0.32:
		_teil = 2
		Ton.musik("")
		Ton.spiele("mikro_knackt")
		_text.text = Texte.text("ingo.eroeffnung")
		if not Ton.erzaehle("detlef", _text.text, "Mikrofon"):
			Ton.spiele("ingo_brabbeln", null, "stimmen", "Stimmen")
	elif _teil == 2 and zeit > ganz * 0.8:
		_teil = 3
		_text.text = ""
		Ton.spiele("container_aufprall")
	elif _teil == 3 and zeit > ganz * 0.88:
		_teil = 4
		Ton.spiele("container_deckel")
	elif zeit > ganz:
		ende()


func _ergebnis() -> void:
	Ton.musik("")
