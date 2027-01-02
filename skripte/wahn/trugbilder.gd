class_name Trugbilder
extends Node
## Wählt in Abständen eine Erscheinung aus, je nach Wahnsinnsstufe (Pflichtenheft, Kapitel 13).

const NAMEN := ["augen", "tuscheln", "schatten", "schritte", "koepfe", "gegenstand", "gesichter", "zweiter_fistus", "ohne_gesicht", "waende", "musik", "gegner"]

var aktive: Array[Erscheinung] = []
var letzte := ""
## Aus für Tests, die nur eine Erscheinung sehen wollen
var von_selbst := true
## Wie oft ein benutzter Gegenstand etwas sagt
var chance := Werte.zahl("wahn", "gegenstand.chance")

var _rest := 30.0
var _pause := 0.0
var _pilz := 0.0


func _ready() -> void:
	add_to_group("trugbilder")
	_rest = _abstand()
	Ereignisse.schandtat.connect(func(art: String, ort: Vector3, _wen: Node) -> void:
		if art == "klo":
			benutzt("becken", ort + Vector3.UP))
	Ereignisse.zerstoert.connect(func(kennung: String, ort: Vector3) -> void:
		if kennung.begins_with("muelleimer"):
			benutzt("muelleimer", ort)
		elif kennung.begins_with("box") or kennung.begins_with("turm"):
			benutzt("boxen", ort + Vector3.UP))
	Ereignisse.konsum.connect(func(was: String) -> void:
		if was == "zapfhahn":
			benutzt("zapfhahn", Vector3.INF)
		elif was == "bier" and Spiel.hand and Spiel.hand.klasse() == "flasche":
			benutzt("bierflasche", Vector3.INF))
	Ereignisse.stufe_erreicht.connect(func(_s: int) -> void: _rest = minf(_rest, _abstand()))


func _exit_tree() -> void:
	_beende_alle()


## Türprüfung, Trip und Party halten den Pegel an und mit ihm die Erscheinungen.
func darf() -> bool:
	var f := Spiel.fistus
	if f == null or Spiel.szene != null or f.in_pruefung or Spiel.koerper.steht_still or f.raserei_zeit > 0.0 and Spiel.zone.get("trip") != null:
		return false
	return not get_tree().get_nodes_in_group("figuren").any(func(k: Kaempfer) -> bool: return k is Boss and k.ist_im_schweren_angriff())


func _abstand() -> float:
	return Werte.spanne("wahn", "erscheinungen.abstand_%d" % clampi(Spiel.koerper.stufe(), 1, 4))


## Was in dieser Stufe von selbst kommen kann, ohne die letzte
func moeglich(stufe: int) -> Array:
	return NAMEN.filter(func(n: String) -> bool: return n != "gegenstand" and n != letzte and Werte.zahl("wahn", n + ".stufe") <= stufe)


func _physics_process(delta: float) -> void:
	_pause -= delta
	for e: Variant in aktive.duplicate():
		# Räumt die Zone eine Erscheinung mit ab, ist sie hier schon weg
		if not is_instance_valid(e):
			aktive.erase(e)
			continue
		e.zeit += delta
		if e.zeit >= e.dauer:
			e.vorbei = true
		else:
			e.schritt(delta)
		if e.vorbei:
			_beende(e)
	if not von_selbst:
		return
	if not darf():
		if Spiel.szene != null or Spiel.fistus and Spiel.fistus.in_pruefung:
			_beende_alle()
		return
	_pilze(delta)
	_rest -= delta * (Werte.zahl("wahn", "erscheinungen.nachhall") if Spiel.koerper.nachhall > 0.0 else 1.0)
	if _rest > 0.0:
		return
	var stufe := Spiel.koerper.stufe()
	if stufe < 1 or aktive.size() >= (int(Werte.zahl("wahn", "erscheinungen.gleichzeitig_4")) if stufe >= 4 else 1):
		return
	# Geht eine hier gerade nicht, kommt die nächste dran
	var liste := moeglich(stufe)
	while not liste.is_empty():
		var n: String = liste.pop_at(Spiel.zufall.randi() % liste.size())
		if not aktive.any(func(e: Erscheinung) -> bool: return e.kennung == n) and loese_aus(n) != null:
			break
	_rest = _abstand()


## Beginnt sofort, null wenn es hier nicht geht
func loese_aus(name_: String, art := "", ort := Vector3.INF) -> Erscheinung:
	var e := Erscheinung.neu(name_)
	if e is Erscheinung.Gegenstand:
		e.art = art if not art.is_empty() else "becken"
		e.ort = ort
	Spiel.zone.add_child(e)
	if not e.beginne():
		e.ende()
		e.queue_free()
		return null
	aktive.append(e)
	letzte = name_
	return e


## Er benutzt gerade eine Sache, die beleidigt sein kann: becken, muelleimer, zapfhahn, bierflasche, boxen
func benutzt(art: String, ort: Vector3) -> void:
	if _pause > 0.0 or not darf() or Spiel.koerper.stufe() < Werte.zahl("wahn", "gegenstand.stufe"):
		return
	if Spiel.zufall.randf() < chance:
		_pause = Werte.zahl("wahn", "gegenstand.pause")
		loese_aus("gegenstand", art, ort)


## Pilze: alle zehn Sekunden Schein-Gegner in Regenbogenfarben, höchstens drei
func _pilze(delta: float) -> void:
	if not Spiel.koerper.hat("pilze"):
		_pilz = Werte.zahl("substanzen", "wirkung_pilze.schein_alle") / 2.0
		return
	_pilz -= delta
	if _pilz > 0.0:
		return
	_pilz = Werte.zahl("substanzen", "wirkung_pilze.schein_alle")
	var frei := int(Werte.zahl("substanzen", "wirkung_pilze.schein_anzahl")) - get_tree().get_nodes_in_group("scheingegner").size()
	for i in mini(frei, Spiel.zufall.randi_range(1, 3)):
		var o := Erscheinung.freier_ort(3.5, 8.0, 0.0, 70.0)
		if o != Vector3.INF:
			Spiel.zone.add_child(Scheingegner.neu(o, Werte.zahl("wahn", "gegner.dauer"), true))


func _beende(e: Erscheinung) -> void:
	aktive.erase(e)
	e.ende()
	e.queue_free()


func _beende_alle() -> void:
	for e: Variant in aktive.duplicate():
		if is_instance_valid(e):
			_beende(e)
	aktive.clear()
	for s: Node in get_tree().get_nodes_in_group("scheingegner") if is_inside_tree() else []:
		s.queue_free()
