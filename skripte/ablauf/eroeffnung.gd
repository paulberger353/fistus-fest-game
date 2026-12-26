class_name Eroeffnung
extends Zwischenszene
## Vor Zone 1, 26 Sekunden: Fistus will sein Lied, Detlef macht ihn fertig, alle lachen, Albrecht wirft ihn in den
## Container. Danach schaut er durch den Spalt hinaus, und das Spiel beginnt genau dort.

const SPALT := 0.16

var film: Eroeffnungsfilm
var _text: Label
var _teil := 0
var _oben: ColorRect
var _unten: ColorRect


func _init() -> void:
	super()
	kennung = "eroeffnung"


func _spiele() -> void:
	schwarz(1.0)
	film = Eroeffnungsfilm.neu_film()
	flaeche.add_child(film)
	flaeche.move_child(film, 1)
	_oben = _balken()
	_unten = _balken()
	_text = Flaechen.text("", 52)
	Flaechen.setze(_text, Flaechen.Anker.MITTE, 260, 760, 1400, 180)
	flaeche.add_child(_text)
	# Takt 49: Da ist das Stück voll da
	Ton.musik("techno", 49)


func _balken() -> ColorRect:
	var r := ColorRect.new()
	r.color = Color(0.012, 0.012, 0.016)
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	r.anchor_right = 1.0
	r.visible = false
	flaeche.add_child(r)
	return r


## Was zu welcher Sekunde passiert, der Reihe nach
func _ablauf() -> Array:
	return [
		[1.0, func() -> void:
			_text.text = Texte.text("szene.doedoe")
			Ton.spiele("fistus_groelen", null, "stimmen", "Stimmen")],
		[4.0, func() -> void:
			Ton.musik("")
			Ton.spiele("mikro_knackt")
			_text.text = Texte.text("ingo.eroeffnung")
			if not Ton.erzaehle("detlef", _text.text, "Mikrofon"):
				Ton.spiele("ingo_brabbeln", null, "stimmen", "Stimmen")],
		[11.0, func() -> void:
			_text.text = ""
			Ton.spiele("menge_lachen", null, "stimmen", "Stimmen")],
		[15.0, func() -> void: Ton.musik("techno", 49)],
		[20.0, func() -> void:
			Ton.durch_die_wand("techno")
			Ton.musikfilter(Werte.zahl("ton", "raum.backstage"))],
		[Eroeffnungsfilm.WURF, func() -> void: Ton.spiele("wischen")],
		[Eroeffnungsfilm.LANDET, func() -> void: Ton.spiele("container_aufprall")],
		[Eroeffnungsfilm.DECKEL, func() -> void: Ton.spiele("container_deckel")],
	]


func _schritt(_delta: float) -> void:
	film.stelle(zeit)
	var plan := _ablauf()
	while _teil < plan.size() and zeit >= plan[_teil][0]:
		_teil += 1
		plan[_teil - 1][1].call()
	# Auf dem Weg nach draußen klingt der Saal immer dumpfer
	if zeit > 15.5 and zeit < 20.0:
		Ton.musikfilter(lerpf(9000.0, 700.0, sqrt((zeit - 15.5) / 4.5)))
	var ganz := Werte.zahl("szenen", "dauer.eroeffnung")
	var blende := 0.0
	if zeit < 0.8:
		blende = 1.0 - zeit / 0.8
	elif zeit > 23.7 and zeit < 24.8:
		blende = clampf((zeit - 23.7) / 0.3, 0.0, 1.0) if zeit < 24.3 else 1.0 - (zeit - 24.3) / 0.5
	film.modulate = Color(1.0 - blende, 1.0 - blende, 1.0 - blende)
	_zeige_spalt()
	if zeit >= ganz:
		ende()


## Der Deckel steht einen Spalt offen und atmet ein wenig.
func _zeige_spalt() -> void:
	var drin: bool = zeit >= Eroeffnungsfilm.SCHNITTE[6]
	_oben.visible = drin
	_unten.visible = drin
	if not drin:
		return
	var weit := SPALT * smoothstep(24.3, 25.2, zeit) + 0.008 * sin(zeit * 3.1)
	_oben.anchor_top = 0.0
	_oben.anchor_bottom = 0.47 - weit
	_unten.anchor_top = 0.47 + weit * 0.7
	_unten.anchor_bottom = 1.0


func _ergebnis() -> void:
	Ton.musik("")
	Ton.durch_die_wand("")
	Ton.musikfilter(0.0)
