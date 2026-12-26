class_name Wunschliste
extends Node
## Zehn Wünsche der Krawatte im Club, immer einer zugleich. Was Fistus schon vorher getan hat, zählt, auch vom Vorplatz.
## Darum gibt es sie in jeder Zone, Wünsche äußert sie nur im Club.

signal gewechselt

const ZAHL := 10
## Unter und vor den Jacken am Eingang
const GARDEROBE := Rect2(-15.0, 6.9, 2.6, 4.0)

var zone: Zone
## Nummer des laufenden Wunschs, 0 heißt gerade keiner
var aktiv := 0

var _reihe: Array[int] = []
var _naechster := 0.0
var _seit := 0.0
var _pinkelt := 0.0
var _gefragt := []
var _wort: Label


static func neu(zone_: Zone) -> Wunschliste:
	var w := Wunschliste.new()
	w.zone = zone_
	w.name = "Wunschliste"
	return w


func _ready() -> void:
	Ereignisse.schandtat.connect(_bei_schandtat)
	Ereignisse.treffer.connect(func(t: Treffer, wen: Node) -> void:
		if wen is Ralle and t.taeter == Spiel.fistus:
			merke_teil("wirt"))
	for n: Variant in _stand().get("reihe", range(1, ZAHL + 1)):
		_reihe.append(int(n))
	aktiv = int(_stand().get("aktiv", 0))
	_naechster = Werte.zahl("wahn", "wunschliste.beginn")
	if zone.nummer == 2:
		_baue_zettel()


## Klein und rot unter den Punkten
func _baue_zettel() -> void:
	var schicht := CanvasLayer.new()
	schicht.layer = 5
	add_child(schicht)
	_wort = Flaechen.text("", 22, "maschine", Color("#ff5a4a"))
	_wort.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_wort.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	_wort.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_wort.mouse_filter = Control.MOUSE_FILTER_IGNORE
	Flaechen.setze(_wort, Flaechen.Anker.OBEN_RECHTS, 1300, 96, 580, 76)
	schicht.add_child(_wort)


func _stand() -> Dictionary:
	return Spiel.stand.wuensche


func _hat(liste: String, nr: int) -> bool:
	return _stand()[liste].any(func(n: Variant) -> bool: return int(n) == nr)


func ist_erfuellt(nr: int) -> bool:
	return _hat("erfuellt", nr)


func erfuellte() -> int:
	return _stand().erfuellt.size()


## Der laufende Wunsch als Satz, leer ohne Wunsch. Das Pausenmenü zeigt ihn auch.
func text() -> String:
	return Texte.text("wunsch.%d" % aktiv) if aktiv > 0 else ""


# --- Was Fistus getan hat --------------------------------------------------

func getan(nr: int) -> void:
	if ist_erfuellt(nr):
		return
	if nr == aktiv:
		_erfuelle()
	elif not _hat("vorgemerkt", nr):
		_stand().vorgemerkt.append(nr)


## Wunsch 6 hat zwei Teile: „bar" (bedient) und „wirt" (Spitzer getroffen)
func merke_teil(teil: String) -> void:
	_stand()[teil] = true
	if _stand().get("bar", false) and _stand().get("wirt", false):
		getan(6)


func _bei_schandtat(art: String, _ort: Vector3, opfer: Node) -> void:
	match art:
		"lied":
			if opfer and not opfer.get_instance_id() in _gefragt:
				_gefragt.append(opfer.get_instance_id())
				_stand().nach_lied_gefragt = int(_stand().nach_lied_gefragt) + 1
				if _stand().nach_lied_gefragt >= int(Werte.zahl("wahn", "wunschliste.lieder")):
					getan(1)
		"bierpong": getan(2)
		"reste":
			if Spiel.hand and Spiel.hand.kippe:
				getan(7)
		"ausziehen": getan(8)
		"handy": getan(9)


## Was kein Ereignis meldet, schaut sie selbst nach.
func _schau_nach(delta: float) -> void:
	if Spiel.hand and Spiel.hand.art == "gin":
		getan(4)
	if zone.hat_kennung_zerstoert("muelleimer_tanz"):
		getan(5)
	if zone.hat_kennung_zerstoert(Brennbar.RUSS + "sofa") or get_tree().get_nodes_in_group("brennbar").any(func(b: Brennbar) -> bool: return b.kennung == "sofa" and b.lage == Brennbar.Lage.BRENNT):
		getan(10)
	var u: Unfug = Spiel.fistus.unfug
	if u.strahlt and u.strahl.ort.is_finite() and GARDEROBE.has_point(Vector2(u.strahl.ort.x, u.strahl.ort.z)):
		_pinkelt += delta
		if _pinkelt >= Werte.zahl("wahn", "wunschliste.pinkeln"):
			getan(3)


## Ding oder Figur dafür ist weg
func unmoeglich(nr: int) -> bool:
	match nr:
		2: return zone.hat_kennung_zerstoert("bierpong")
		4:
			var k: Variant = zone.get("konstantin")
			if is_instance_valid(k) and k.sache != null:
				return false
			return not get_tree().get_nodes_in_group("lose_sachen").any(func(l: LoseSache) -> bool: return l.sache.art == "gin" and not l.is_queued_for_deletion())
		6:
			var r: Variant = zone.get("ralle")
			return not _stand().get("wirt", false) and (not is_instance_valid(r) or r.liegt)
		9:
			var v: Variant = zone.get("vivi")
			return not is_instance_valid(v) or v.handy == null or not v.handy.gehalten
	return false


# --- Ablauf ---------------------------------------------------------------

func _process(delta: float) -> void:
	if zone.nummer != 2 or Spiel.fistus == null:
		return
	_zeige()
	if Spiel.szene != null:
		return
	_schau_nach(delta)
	# Im großen Kampf hat er andere Sorgen
	if not zone.gegner_name().is_empty():
		return
	if aktiv == 0:
		_naechster -= delta
		if _naechster <= 0.0:
			_wuensche()
		return
	_seit += delta
	if unmoeglich(aktiv):
		_reihe.erase(aktiv)
		_setze(0)
		_naechster = 1.0
	elif _seit >= Werte.zahl("wahn", "wunschliste.wechsel") and _reihe.size() > 1:
		# Er hört nicht: Der Wunsch kommt ans Ende.
		_reihe.erase(aktiv)
		_reihe.append(aktiv)
		_setze(0)
		_wuensche()


func _wuensche() -> void:
	_reihe = _reihe.filter(func(n: int) -> bool: return not ist_erfuellt(n))
	for n in _reihe.duplicate():
		if unmoeglich(n) and not _hat("vorgemerkt", n):
			_reihe.erase(n)
		else:
			_setze(n)
			if _hat("vorgemerkt", n):
				_erfuelle()
			else:
				zone.krawatte.sage(text(), 1)
			return
	_naechster = INF


func _setze(nr: int) -> void:
	aktiv = nr
	_seit = 0.0
	_stand()["aktiv"] = nr
	_stand()["reihe"] = _reihe.duplicate()
	gewechselt.emit()


func _erfuelle() -> void:
	var nr := aktiv
	_stand().erfuellt.append(nr)
	_reihe.erase(nr)
	_setze(0)
	_naechster = Werte.zahl("wahn", "wunschliste.pause")
	Spiel.koerper.erhoehe_wahnsinn(Werte.zahl("fistus", "wahnsinn.wunsch"))
	Ereignisse.schandtat.emit("wunsch", Spiel.fistus.global_position, null)
	var fertig := _reihe.is_empty()
	zone.krawatte.sage(Texte.text("wunsch.fertig") if fertig else Texte.zufall("wunsch.lob"), 1)


func _zeige() -> void:
	if _wort == null:
		return
	_wort.visible = aktiv > 0 and Spiel.szene == null and not get_tree().paused and zone.anzeige.visible
	var neu_ := Texte.text("wunsch.zettel") % text() if aktiv > 0 else ""
	if _wort.text != neu_:
		_wort.text = neu_
