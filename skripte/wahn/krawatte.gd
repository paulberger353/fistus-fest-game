class_name Krawatte
extends Node
## Was die Krawatte wann sagt: Hinweise je einmal im Spiel, Lob, Hetze und Eifersucht.

## Kommt auch nach Niederlagen nicht wieder: der erste Stich, die Taste, die sich verhakt, und die Kopfnuss
const NUR_EINMAL := ["stich", "einrastfunktion", "kopfnuss", "konter", "konter_nochmal", "abgang"]

## Er hat gerade verloren, nach dem Neuladen sagt sie dazu etwas
static var _verloren := false

## Wartende Sätze: Hinweis 0, Wunsch 1, Eifersucht 2, Lob und Hetze 3
var _wartend: Array[Dictionary] = []
var _redet := 0.0
var _pause := 0.0
var _ruhe := 0.0
var _letzter_schwatz := -99.0
var _uhr := 0.0
var _bier_zeit := -1.0
var _rennen := []
## Lob, Hetze und Eifersucht seit der Messer-Szene, jeder vierte ist Eifersucht
var _saetze := 0
var _gaeste := []
var _suche := 0.0


func _ready() -> void:
	Ereignisse.schandtat.connect(_bei_schandtat)
	Ereignisse.stufe_erreicht.connect(func(s: int) -> void:
		if s == 4:
			sage(Texte.alle("krawatte.lob_4")[1], 2))
	Ereignisse.konsum.connect(_bei_konsum)
	Ereignisse.angriff_gelernt.connect(func(n: String) -> void:
		if n == "packen":
			hinweis("packen"))
	Ereignisse.liegt.connect(func(_w: Kaempfer, _t: bool, _f: bool) -> void:
		_ruhe = 0.0
		hinweis("liegt"))
	Ereignisse.treffer.connect(_bei_treffer)
	Ereignisse.fistus_verliert.connect(func() -> void: _verloren = true)
	Spiel.koerper.schaeumt_ueber.connect(func() -> void: hinweis("ueberschaeumen", true))
	if _verloren:
		_verloren = false
		sage(Texte.zufall("krawatte.niederlage"), 1)


## Steht ein Hinweis noch aus? Nach dem Pflicht-Bier redet sie erst.
func darf(name_: String) -> bool:
	return Spiel.stand.dauerhaft.pflichtbier and not name_ in Spiel.stand.dauerhaft.hinweise


func hinweis(name_: String, sofort := false) -> void:
	if not darf(name_):
		return
	for w in _wartend:
		if w.name == name_:
			# Wer sich wiederholt, gehört zu einem Ort oder Zustand und verfällt mit ihm
			w.stetig = 0.6
			return
	_wartend.append({"text": Texte.text("hinweis." + name_), "rang": 0, "name": name_, "rest": 8.0, "sofort": sofort, "stetig": 0.0})


## Die Aktion hat er schon von selbst gefunden, der Hinweis ist überflüssig.
func erledigt(name_: String) -> void:
	Spiel.stand.merke(Spiel.stand.dauerhaft.hinweise, name_)
	_wartend = _wartend.filter(func(w: Dictionary) -> bool: return w.name != name_)


func sage(text: String, rang := 1, sofort := false) -> void:
	_wartend.append({"text": text, "rang": rang, "name": "", "rest": 10.0, "sofort": sofort, "stetig": 0.0})


func _bei_konsum(was: String) -> void:
	if was == "pflichtbier":
		_bier_zeit = _uhr
		sage(Texte.text("krawatte.hallo"), 0)
	elif was == "joint":
		hinweis("glut")


## Beim allerersten Stich ist sie beleidigt
func _bei_treffer(t: Treffer, _wen: Node) -> void:
	if t.angriff == "messer" and t.taeter == Spiel.fistus and not "stich" in Spiel.stand.dauerhaft.hinweise:
		Spiel.stand.merke(Spiel.stand.dauerhaft.hinweise, "stich")
		_letzter_schwatz = _uhr
		sage(Texte.zufall("krawatte.eifersucht"), 2)


func _bei_schandtat(art: String, _ort: Vector3, _opfer: Node) -> void:
	_ruhe = 0.0
	match art:
		"klauen", "klauen_heimlich": erledigt("kofferraum")
		"reissen": erledigt("getraenk")
		"beleidigen": erledigt("beleidigen")
		"pinkeln", "anpinkeln", "klo": erledigt("pinkeln")
		"bierpong": erledigt("bierpong")
		"schnorren": erledigt("schnorren")
		"lied": erledigt("lied")
		"ausziehen": erledigt("liegt")
	if Spiel.zufall.randf() < Werte.zahl("wahn", "krawatte.lob"):
		_schwatze("lob")


func _schwatze(art: String) -> void:
	if not Spiel.stand.dauerhaft.pflichtbier or _uhr - _letzter_schwatz < Werte.zahl("wahn", "krawatte.lob_pause"):
		return
	var abschnitt := "krawatte.%s_%d" % [art, Spiel.zufall.randi_range(1, maxi(Spiel.koerper.stufe(), 1))]
	var rang := 3
	if Spiel.stand.dauerhaft.messer:
		_saetze += 1
		if _saetze % 4 == 0:
			abschnitt = "krawatte.eifersucht"
			rang = 2
	_letzter_schwatz = _uhr
	sage(Texte.zufall(abschnitt), rang)


func _process(delta: float) -> void:
	_uhr += delta
	_redet -= delta
	_ruhe += delta
	_beobachte()
	if _ruhe > Werte.zahl("wahn", "krawatte.hetze_nach") and not Spiel.koerper.steht_still:
		_ruhe = 0.0
		_schwatze("hetze")
	# Über der Karte hängt sie nicht, was sie sagen will, hebt sie auf
	if Spiel.fistus and Spiel.fistus.karte.offen:
		return
	for w in _wartend:
		w.rest -= delta
		if w.stetig > 0.0:
			w.stetig -= delta
			if w.stetig <= 0.0:
				w.rest = 0.0
	_wartend = _wartend.filter(func(w: Dictionary) -> bool: return w.rest > 0.0)
	if _wartend.is_empty() or Spiel.fistus == null or Spiel.szene != null or Spiel.zone.rauswurf != null:
		return
	if Spiel.fistus.in_pruefung:
		# Vor den Türstehern sagt sie nur, wie die Prüfung geht
		var dazu := _wartend.filter(func(w: Dictionary) -> bool: return w.name == "pruefung")
		if not dazu.is_empty():
			_wartend.erase(dazu[0])
			_sprich(dazu[0])
		return
	_wartend.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.sofort and not b.sofort or a.sofort == b.sofort and a.rang < b.rang)
	var w: Dictionary = _wartend[0]
	if _redet > 0.0 and not w.sofort and not (not w.name.is_empty() and Spiel.kampf.laeuft()):
		return
	_wartend.pop_front()
	_sprich(w)


func _sprich(w: Dictionary) -> void:
	if not w.name.is_empty():
		Spiel.stand.merke(Spiel.stand.dauerhaft.hinweise, w.name)
	var lesbar := Texte.mit_tasten(w.text)
	_redet = 2.0 + 0.05 * lesbar.length()
	Ereignisse.krawatte.emit(w.text, _redet)
	Ton.spiele("krawatte_fauchen" if lesbar == lesbar.to_upper() else "krawatte_zischeln", null, "stimmen", "Stimmen")


## Allgemeine Anlässe. Was zu einem Ort gehört, meldet die Zone.
func _beobachte() -> void:
	var f := Spiel.fistus
	if f == null or not Spiel.stand.dauerhaft.pflichtbier:
		return
	var k := Spiel.koerper
	_suche -= get_process_delta_time()
	if _suche <= 0.0:
		_suche = 0.3
		_schau_dich_um(f)
	if k.entzug > 0:
		hinweis("entzug", true)
	if k.drang >= 50.0:
		hinweis("pinkeln")
	# Erst wenn es etwas zu zeigen gibt: drei Räume gesehen und die Karte noch nie gebraucht
	if f.karte.offen:
		erledigt("karte")
	elif Spiel.zone and Karte.besucht(Spiel.zone.nummer).size() >= 3 and not Spiel.kampf.laeuft():
		hinweis("karte")
	if _bier_zeit >= 0.0 and _uhr - _bier_zeit > 60.0:
		hinweis("beleidigen")
	if Spiel.hand and Spiel.hand.ist_getraenk() and not Spiel.hand.voll():
		hinweis("leer")
	if Spiel.kann("raserei") and k.wut >= 100.0:
		hinweis("wut", true)
	if darf("getraenk"):
		for g: Kaempfer in get_tree().get_nodes_in_group("figuren"):
			if g.sache and g.sache.ist_getraenk() and not g.liegt and g.abstand(f) < 3.0:
				hinweis("getraenk")
				break
	if Input.is_action_just_pressed("rennen"):
		_rennen.append(_uhr)
		_rennen = _rennen.filter(func(t: float) -> bool: return _uhr - t < 4.0)
		if _rennen.size() >= 5 and Einstellungen.tasten.rennen == KEY_SHIFT:
			hinweis("einrastfunktion", true)


## Was in der Nähe steht: dritter Gast, Schlafende, Mülleimer, Warteschlange
func _schau_dich_um(f: Fistus) -> void:
	if darf("schnorren") or darf("schlafend"):
		for g: Kaempfer in get_tree().get_nodes_in_group("figuren"):
			if not g is Gast or g.abstand(f) >= 3.0 or g.wuetend:
				continue
			if g.liegt and not g.fliegt:
				hinweis("schlafend")
			elif not g.liegt:
				if not g in _gaeste:
					_gaeste.append(g)
				if _gaeste.size() >= 3:
					hinweis("schnorren")
	if darf("muelleimer"):
		for z: Zerstoerbar in get_tree().get_nodes_in_group("zerstoerbar"):
			if z.kennung.begins_with("muelleimer") and not z.kaputt and z.global_position.distance_to(f.global_position) < 3.0:
				hinweis("muelleimer")
	if darf("lied") and Spiel.zone.get("schlange") is Node3D:
		if f.global_position.distance_to(Spiel.zone.get("schlange").global_position) < 6.0:
			hinweis("lied")
