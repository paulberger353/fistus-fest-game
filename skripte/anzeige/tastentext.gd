class_name Tastentext
extends Label
## Beschriftung, in der jede {taste:…} als gezeichnete Kappe mitten in der Zeile steht. Bricht um wie jeder andere Text.
## {taste:benutzen:halten} und {taste:hals:schnell} bewegen sich so, wie man drücken soll.
## Für jede Kappe stehen feste Leerzeichen in der Zeile, darüber wird sie gezeichnet.

const LUECKE := "\u00a0"
## Unsichtbare Zeichen am Rand: Davor darf die Zeile umbrechen, und die Leerzeichen fallen am Zeilenrand nicht weg
const VORN := "\u200b\u2060"
const HINTEN := "\u2060"

## Der Text mit den Klammern, wie er in der Textdatei steht
var roh := ""
## In Szenen und Minispielen pocht die Kappe leicht
var pocht := false
var _kappen: Array[Dictionary] = []
var _fassung := -1
var _uhr := 0.0


## Setzt den Text. Ohne diesen Aufruf stünden die Klammern im Bild.
func schreibe(neu: String) -> void:
	if neu == roh and _fassung == Einstellungen.fassung and not text.is_empty():
		return
	roh = neu
	_setze_um()


func hat_kappen() -> bool:
	return not _kappen.is_empty()


## Was jemand liest, mit den Namen der Tasten
func lesbar() -> String:
	return Texte.mit_tasten(roh) if not roh.is_empty() else text


func _setze_um() -> void:
	_fassung = Einstellungen.fassung
	var u := wandle(roh, get_theme_font("font"), get_theme_font_size("font_size"))
	_kappen = u.kappen
	text = u.text
	set_process(hat_kappen())
	queue_redraw()


## Zerlegt einen Text: {text = mit Lücken, kappen = [{name, art, ab, bis}]}
static func wandle(ganz: String, schrift: Font, gross: int) -> Dictionary:
	var fertig := ""
	var kappen: Array[Dictionary] = []
	var lauf := 0
	while true:
		var ab := ganz.find("{taste:", lauf)
		var bis := ganz.find("}", ab) if ab >= 0 else -1
		if bis < 0:
			break
		fertig += ganz.substr(lauf, ab - lauf)
		var teile := ganz.substr(ab + 7, bis - ab - 7).split(":")
		var luecke := schrift.get_string_size(LUECKE.repeat(40), HORIZONTAL_ALIGNMENT_LEFT, -1, gross).x / 40.0
		var zahl := maxi(ceili((Kappe.breite(teile[0], gross) + gross * 0.16) / maxf(luecke, 0.5)), 1)
		kappen.append({"name": teile[0], "art": Kappe.ARTEN.get(teile[1] if teile.size() > 1 else "", Kappe.Art.TIPPEN), "ab": fertig.length() + VORN.length(), "bis": fertig.length() + VORN.length() + zahl - 1})
		fertig += VORN + LUECKE.repeat(zahl) + HINTEN
		lauf = bis + 1
	return {"text": fertig + ganz.substr(lauf), "kappen": kappen}


## Höhe und Breite, die der Text mit Kappen bei dieser Zeilenbreite braucht
static func mass(ganz: String, schrift: Font, gross: int, breite := -1.0) -> Vector2:
	return schrift.get_multiline_string_size(wandle(ganz, schrift, gross).text, HORIZONTAL_ALIGNMENT_LEFT, breite, gross)


func _process(delta: float) -> void:
	if not hat_kappen():
		set_process(false)
		return
	_uhr += delta
	if _fassung != Einstellungen.fassung:
		_setze_um()
	elif is_visible_in_tree() and (pocht or _kappen.any(func(k: Dictionary) -> bool: return k.art != Kappe.Art.TIPPEN)):
		queue_redraw()


func _draw() -> void:
	# Jemand hat den Text an schreibe vorbei gesetzt
	if "{taste:" in text:
		roh = text
		_setze_um.call_deferred()
		return
	var gross := float(get_theme_font_size("font_size"))
	var ton := get_theme_color("font_color")
	var hell := Flaechen.HELL if ton.get_luminance() > 0.3 else Color("#fff7e6")
	for k in _kappen:
		var a := get_character_bounds(k.ab)
		var b := get_character_bounds(k.bis)
		if a.size.x <= 0.0:
			continue
		var g := gross * (1.0 + 0.06 * sin(_uhr * 5.0)) if pocht else gross
		var mitte := Vector2((a.position.x + b.end.x) / 2.0, a.get_center().y)
		Kappe.zeichne(self, mitte - Vector2(Kappe.breite(k.name, g), Kappe.hoehe(g)) / 2.0, k.name, g, hell, k.art, _uhr)
