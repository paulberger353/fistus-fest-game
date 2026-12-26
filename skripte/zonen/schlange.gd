class_name Schlange
extends Node3D
## Die Warteschlange vor der Tür. Nach drei Provokationen prügeln sich alle.

signal schlaegerei
signal vorbei

enum Lage { RUHIG, GLEICH, PRUEGELT, NACHLAUF }

var plaetze: Array[Dictionary] = []
var provokationen := 0
var lage := Lage.RUHIG
var hawaii: Gast
var rest := 0.0
var gesperrt := false

var _seit := 999.0
var _auffuellen := 0.0
var _raunen := 0.0
## Wem Fistus zuletzt etwas aus der Hand gerissen hat
var _beklaut: Gast


func _ready() -> void:
	Ereignisse.schandtat.connect(_bei_schandtat)
	Ereignisse.treffer.connect(func(t: Treffer, z: Node) -> void:
		if t.taeter == Spiel.fistus and gehoert_dazu(z):
			provoziere(z))


func gehoert_dazu(z: Variant) -> bool:
	return z is Gast and is_instance_valid(z) and z.has_meta("schlange")


func gaeste() -> Array:
	return plaetze.map(func(p: Dictionary) -> Variant: return p.get("wer")).filter(func(g: Variant) -> bool:
		return is_instance_valid(g) and not g.liegt and g.tut in [Gast.Tut.ALLTAG, Gast.Tut.MECKERT, Gast.Tut.FOLGT, Gast.Tut.PETZT])


## Neuer Gast an den vordersten freien Platz, der letzte gehört dem Gast im Hawaiihemd.
func stelle_an(g: Gast, sofort: bool) -> bool:
	for i in plaetze.size() - 1:
		if not is_instance_valid(plaetze[i].get("wer")):
			_nimm_auf(g, plaetze[i], sofort)
			return true
	return false


func _nimm_auf(g: Gast, p: Dictionary, sofort: bool) -> void:
	g.set_meta("schlange", true)
	g.steht_fest = true
	if sofort:
		Spiel.zone.stelle_gast(p, g)
	else:
		if not g.is_inside_tree():
			g.position = Spiel.zone.ausgang
			Spiel.zone.add_child(g)
		g.nimm_platz(p)


func _bei_schandtat(art: String, _ort: Vector3, opfer: Node) -> void:
	if not gehoert_dazu(opfer) or not art in ["anpinkeln", "beleidigen", "reissen", "zustecken"]:
		return
	if art == "reissen":
		_beklaut = opfer
	elif art == "zustecken" and is_instance_valid(_beklaut) and _beklaut != opfer and not _beklaut.liegt:
		# Der Bestohlene sieht sein Getränk in der falschen Hand
		_beklaut.sagt(Texte.zufall("schlange.meins"))
		_beklaut.lenke_ab(opfer.global_position, INF, 4.0)
		_beklaut = null
	provoziere(opfer)


## Zu wenige prügeln sich nicht
func genug_da() -> bool:
	return gaeste().size() >= int(Werte.zahl("zonen", "aufhetzen.gaeste"))


func provoziere(_g: Gast) -> void:
	if lage != Lage.RUHIG or gesperrt or _seit < Werte.zahl("zonen", "aufhetzen.abstand") or not genug_da():
		return
	_seit = 0.0
	provokationen += 1
	if provokationen == 1:
		Spiel.zone.krawatte.hinweis("provokation", true)
	# Nach jeder Provokation eine Stufe stärker
	Ton.spiele("menge_raunen_%d" % clampi(provokationen, 1, 3), global_position, "stimmen", "Stimmen")
	for g: Gast in gaeste():
		if g != _g and Spiel.zufall.randf() < 0.15 * provokationen:
			g.sagt(Texte.zufall("schlange.raunen"))
			break
	if Spiel.zone.zeuge() == null:
		Ton.spiele("pfeifen_unschuldig", null, "koerper")
	if provokationen >= int(Werte.zahl("zonen", "aufhetzen.provokationen")):
		lage = Lage.GLEICH
		rest = Werte.zahl("zonen", "aufhetzen.beginn")


func _physics_process(delta: float) -> void:
	_seit += delta
	rest -= delta
	match lage:
		Lage.RUHIG:
			if provokationen > 0 and _seit >= Werte.zahl("zonen", "aufhetzen.vergessen"):
				provokationen -= 1
				_seit = 0.0
			_fuelle_auf(delta)
		Lage.GLEICH:
			if rest <= 0.0:
				_beginne()
		Lage.PRUEGELT:
			_pruegle(delta)
			if rest <= 0.0:
				lage = Lage.NACHLAUF
				rest = Werte.zahl("zonen", "aufhetzen.nachlauf")
				vorbei.emit()
		Lage.NACHLAUF:
			_pruegle(delta)
			if rest <= 0.0:
				_beende()


func _beginne() -> void:
	lage = Lage.PRUEGELT
	rest = Werte.zahl("zonen", "aufhetzen.frei")
	Ereignisse.schandtat.emit("schlange", global_position, null)
	Ton.spiele("menge_pruegelei", global_position, "stimmen", "Stimmen")
	var g := gaeste()
	if not g.is_empty():
		g[0].sagt(Texte.zufall("schlange.schlaegerei"))
	for k: Gast in g:
		k.beruhige_dich()
		k.gesteuert = true
		k.tut = Gast.Tut.ALLTAG
	schlaegerei.emit()


## Paarweise aufeinander los, nur zum Ansehen
func _pruegle(delta: float) -> void:
	var g := gaeste()
	for i in g.size():
		var gegner: Gast = g[i ^ 1] if (i ^ 1) < g.size() else g[0]
		var k: Gast = g[i]
		if gegner == k or k.wuetend:
			continue
		if k.abstand(gegner) > 1.3:
			k.laufe_zu(gegner.global_position, 2.5)
			continue
		k.stehe()
		k.schaue_zu(gegner.global_position, delta)
		if Spiel.zufall.randf() < delta * 0.7:
			k.figur.spiele(["schlag_links", "schlag_rechts", "treffer_kopf", "schwinger"][Spiel.zufall.randi() % 4], 0.8)
			Ton.spiele("schlag_leicht", k.global_position)


func _beende() -> void:
	lage = Lage.RUHIG
	provokationen = 0
	_auffuellen = 0.0
	for g: Gast in gaeste():
		g.gesteuert = false
		if g != hawaii:
			g.remove_meta("schlange")
			g.verlasse_platz()
			g.tut = Gast.Tut.GEHT


func _fuelle_auf(delta: float) -> void:
	_auffuellen -= delta
	if _auffuellen > 0.0:
		return
	_auffuellen = Werte.zahl("zonen", "aufhetzen.auffuellen")
	if gesperrt or gaeste().size() >= plaetze.size():
		return
	# Einer, der noch auf dem Weg nach Hause ist, zählt nicht mit
	var g := Gast.neu("", global_position)
	g.gib_etwas()
	if not stelle_an(g, false):
		g.free()
