class_name Schlussgag
extends Zwischenszene
## Nach der Schlussparty, 16 s (L-ENDE-02): Zugabe! Fistus kennt aber nur ein Lied und legt es immer schneller wieder auf.
## Beim fünften Mal stöhnen alle, Albrecht trägt ihn hinaus, und das Spiel endet, wo es begonnen hat: im Container.

const SCHWARZ_AB := 0.5

var film: Schlussfilm
var _text: Label
var _teil := 0


func _init() -> void:
	super()
	kennung = "schlussgag"


func darf_ueberspringen() -> bool:
	return true


func _spiele() -> void:
	schwarz(1.0)
	film = Schlussfilm.neu_schluss()
	flaeche.add_child(film)
	flaeche.move_child(film, 1)
	_text = Flaechen.text("", 52)
	Flaechen.setze(_text, Flaechen.Anker.MITTE, 260, 760, 1400, 180)
	flaeche.add_child(_text)


func _sage(satz: String, stimme := "") -> void:
	_text.text = satz
	if not stimme.is_empty():
		Ton.erzaehle(stimme, satz)


## Immer von vorn: die beiden Fassungen wechseln sich ab, sonst liefe das Stück einfach weiter
func _lege_auf(n: int) -> void:
	Ton.spiele("nadel_knistern")
	Ton.musik("cancan" if n % 2 == 0 else "cancan_schleife", 5)


func _ablauf() -> Array:
	var d := Schlussfilm.DURCHGAENGE
	return [
		[0.0, func() -> void:
			_sage(Texte.text("party.zugabe"))
			Ton.spiele("menge_zugabe", null, "stimmen", "Stimmen")],
		[1.2, func() -> void: _lege_auf(0)],
		[2.4, func() -> void:
			_sage("")
			Ton.spiele("menge_jubel", null, "stimmen", "Stimmen")],
		[d[1], func() -> void:
			_lege_auf(1)
			Ton.spiele("menge_jubel_muede", null, "stimmen", "Stimmen")],
		[d[2], func() -> void:
			_lege_auf(2)
			_sage(Texte.alle("party.muede")[0], "mann_2")],
		[d[3], func() -> void: _lege_auf(3)],
		[d[4], func() -> void:
			_lege_auf(4)
			_sage(Texte.alle("party.muede")[1])
			Ton.spiele("menge_stoehnen", null, "stimmen", "Stimmen")],
		[Schlussfilm.TRAGEN, func() -> void:
			Ton.musik("")
			_sage(Texte.text("szene.rauswurf"), "albrecht")],
		[Schlussfilm.HOF_AB, func() -> void: _sage("")],
		[Schlussfilm.im_hof(Eroeffnungsfilm.WURF), func() -> void: Ton.spiele("wischen")],
		[Schlussfilm.im_hof(Eroeffnungsfilm.LANDET), func() -> void: Ton.spiele("container_aufprall")],
		[Schlussfilm.im_hof(Eroeffnungsfilm.DECKEL), func() -> void: Ton.spiele("container_deckel")],
	]


func _schritt(_delta: float) -> void:
	film.stelle(zeit)
	var plan := _ablauf()
	while _teil < plan.size() and zeit >= plan[_teil][0]:
		_teil += 1
		plan[_teil - 1][1].call()
	var ganz := Werte.zahl("szenen", "dauer.schlussgag")
	var hell := clampf(zeit / 0.4, 0.0, 1.0) * clampf((ganz - zeit) / SCHWARZ_AB, 0.0, 1.0)
	film.modulate = Color(hell, hell, hell)
	if zeit >= ganz:
		ende()


func _ergebnis() -> void:
	Ton.musik("")
	Ton.musikfilter(0.0)


func naechstes_ziel() -> Dictionary:
	return {"name": "Schlussgag"}
