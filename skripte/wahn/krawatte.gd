class_name Krawatte
extends Node
## Was die Krawatte wann sagt: Hinweise je einmal im Spiel, Lob, Hetze und Eifersucht.

## Wartende Sätze, Rang 0 zuerst
var _wartend: Array[Dictionary] = []
var _redet := 0.0
var _pause := 0.0
var _ruhe := 0.0
var _letzter_schwatz := -99.0
var _uhr := 0.0
var _bier_zeit := -1.0
var _rennen := []


func _ready() -> void:
	Ereignisse.schandtat.connect(_bei_schandtat)
	Ereignisse.stufe_erreicht.connect(func(s: int) -> void:
		if s == 4:
			sage("ICH TRAGE JETZT DICH, FISTUS.", 2))
	Ereignisse.konsum.connect(_bei_konsum)
	Ereignisse.angriff_gelernt.connect(func(n: String) -> void:
		if n == "packen":
			hinweis("packen"))
	Ereignisse.liegt.connect(func(_w: Kaempfer, _t: bool, _f: bool) -> void: _ruhe = 0.0)


## Steht ein Hinweis noch aus? Nach dem Pflicht-Bier redet sie erst.
func darf(name_: String) -> bool:
	return Spiel.stand.dauerhaft.pflichtbier and not name_ in Spiel.stand.dauerhaft.hinweise


func hinweis(name_: String, sofort := false) -> void:
	if not darf(name_):
		return
	for w in _wartend:
		if w.name == name_:
			return
	_wartend.append({"text": Texte.text("hinweis." + name_), "rang": 0, "name": name_, "rest": 8.0, "sofort": sofort})


## Die Aktion hat er schon von selbst gefunden, der Hinweis ist überflüssig.
func erledigt(name_: String) -> void:
	Spiel.stand.merke(Spiel.stand.dauerhaft.hinweise, name_)
	_wartend = _wartend.filter(func(w: Dictionary) -> bool: return w.name != name_)


func sage(text: String, rang := 1, sofort := false) -> void:
	_wartend.append({"text": text, "rang": rang, "name": "", "rest": 10.0, "sofort": sofort})


func _bei_konsum(was: String) -> void:
	if was == "pflichtbier":
		_bier_zeit = _uhr
		sage(Texte.text("krawatte.hallo"), 0)


func _bei_schandtat(art: String, _ort: Vector3, _opfer: Node) -> void:
	_ruhe = 0.0
	match art:
		"klauen", "klauen_heimlich": erledigt("kofferraum")
		"reissen": erledigt("getraenk")
		"beleidigen": erledigt("beleidigen")
		"pinkeln", "anpinkeln", "klo": erledigt("pinkeln")
		"bierpong": erledigt("bierpong")
	if Spiel.zufall.randf() < 0.2:
		_schwatze("lob")


func _schwatze(art: String) -> void:
	if not Spiel.stand.dauerhaft.pflichtbier or _uhr - _letzter_schwatz < 12.0:
		return
	var abschnitt := "krawatte.%s_%d" % [art, Spiel.zufall.randi_range(1, maxi(Spiel.koerper.stufe(), 1))]
	if Spiel.stand.dauerhaft.messer and Spiel.zufall.randf() < 0.25:
		abschnitt = "krawatte.eifersucht"
	_letzter_schwatz = _uhr
	sage(Texte.zufall(abschnitt), 3)


func _process(delta: float) -> void:
	_uhr += delta
	_redet -= delta
	_ruhe += delta
	_beobachte()
	if _ruhe > 60.0 and not Spiel.koerper.steht_still:
		_ruhe = 0.0
		_schwatze("hetze")
	for w in _wartend:
		w.rest -= delta
	_wartend = _wartend.filter(func(w: Dictionary) -> bool: return w.rest > 0.0)
	if _wartend.is_empty() or Spiel.fistus == null or Spiel.fistus.in_pruefung or Spiel.szene != null:
		return
	_wartend.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.sofort and not b.sofort or a.sofort == b.sofort and a.rang < b.rang)
	var w: Dictionary = _wartend[0]
	if _redet > 0.0 and not w.sofort:
		return
	_wartend.pop_front()
	if not w.name.is_empty():
		Spiel.stand.merke(Spiel.stand.dauerhaft.hinweise, w.name)
	_redet = 2.0 + 0.05 * w.text.length()
	Ereignisse.krawatte.emit(w.text, _redet)
	Ton.spiele("krawatte_zischeln", null, "stimmen", "Stimmen")


## Allgemeine Anlässe. Was zu einem Ort gehört, meldet die Zone.
func _beobachte() -> void:
	var f := Spiel.fistus
	if f == null or not Spiel.stand.dauerhaft.pflichtbier:
		return
	var k := Spiel.koerper
	if k.entzug > 0:
		hinweis("entzug", true)
	if k.drang >= 50.0:
		hinweis("pinkeln")
	if _bier_zeit >= 0.0 and _uhr - _bier_zeit > 60.0:
		hinweis("beleidigen")
	if Spiel.hand and Spiel.hand.ist_getraenk() and not Spiel.hand.voll():
		hinweis("leer")
	if Spiel.kann("raserei") and k.wut >= 100.0:
		hinweis("wut", true)
	if darf("getraenk"):
		for g: Kaempfer in get_tree().get_nodes_in_group("figuren"):
			if g.sache and not g.liegt and g.abstand(f) < 3.0:
				hinweis("getraenk")
				break
	if Input.is_action_just_pressed("rennen"):
		_rennen.append(_uhr)
		_rennen = _rennen.filter(func(t: float) -> bool: return _uhr - t < 4.0)
		if _rennen.size() >= 5 and Einstellungen.tasten.rennen == KEY_SHIFT:
			hinweis("einrastfunktion", true)
