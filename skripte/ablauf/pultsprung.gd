class_name Pultsprung
extends Zwischenszene
## Vor der Schlussparty: Fistus legt auf, vor ihm der ganze Saal. Dann steigt er aufs Pult und springt in die Mitte der Menge.

const DAUER := 10.1

var film: Sprungfilm
var _text: Label
var _teil := 0


func _init() -> void:
	super()
	kennung = "pultsprung"


func darf_ueberspringen() -> bool:
	return true


func _spiele() -> void:
	schwarz(1.0)
	film = Sprungfilm.neu_sprung()
	flaeche.add_child(film)
	flaeche.move_child(film, 1)
	_text = Flaechen.text("", 52)
	Flaechen.setze(_text, Flaechen.Anker.MITTE, 260, 760, 1400, 180)
	flaeche.add_child(_text)


func _ablauf() -> Array:
	var t := Sprungfilm.TEILE
	return [
		[0.0, func() -> void:
			Ton.spiele("nadel_knistern")
			Ton.musik("cancan_schleife")],
		[0.8, func() -> void: Ton.spiele("menge_jubel", null, "stimmen", "Stimmen")],
		[t[1], func() -> void:
			_text.text = Texte.text("szene.pultsprung")
			if not Ton.erzaehle("fistus", _text.text):
				Ton.rede(Spiel.fistus, _text.text)],
		[t[2], func() -> void:
			_text.text = ""
			Ton.spiele("trommelwirbel_hall")],
		[t[3], func() -> void:
			Ton.spiele("wischen")
			Ton.spiele("menge_groelen", null, "stimmen", "Stimmen")],
		[t[4], func() -> void:
			Ton.spiele("koerper_faellt")
			Ton.spiele("menge_jubel", null, "stimmen", "Stimmen")]]


func _schritt(_delta: float) -> void:
	film.stelle(zeit)
	var plan := _ablauf()
	while _teil < plan.size() and zeit >= plan[_teil][0]:
		_teil += 1
		plan[_teil - 1][1].call()
	var hell := clampf(zeit / 0.4, 0.0, 1.0) * clampf((DAUER - zeit) / 0.25, 0.0, 1.0)
	film.modulate = Color(hell, hell, hell)
	if zeit >= DAUER:
		ende()


func _ergebnis() -> void:
	Ton.musik("cancan_schleife")
