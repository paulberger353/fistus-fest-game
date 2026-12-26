class_name ClubLeben
extends Node
## Was die Gäste im Club zwischendurch treiben: anstoßen, trinken, rauchen, anders dastehen, sich übergeben.
## Den Platzwechsel macht Gast selbst. Hier geht es nur um das, was man im Vorbeigehen sieht.

## Weiter weg sieht es niemand
const SICHT := 18.0
const TISCH := 1.9
const DASTEHEN := ["plaudern", "arme_verschraenkt", "telefon", "anlehnen", "plaudern"]

var zone: Zone
## Was zuletzt geschah, je Art mitgezählt
var gesehen := {}

var _bis := 1.0
var _uebel := 25.0
## Eigener Zufall, damit das Beiwerk die Reihenfolge der übrigen Züge nicht verschiebt
var _z := RandomNumberGenerator.new()


func _init(zone_: Zone) -> void:
	zone = zone_
	_z.seed = 11


func _physics_process(delta: float) -> void:
	if Spiel.fistus == null or Spiel.szene != null or zone.pruegelei.laeuft:
		return
	_bis -= delta
	_uebel -= delta
	if _bis > 0.0:
		return
	_bis = _z.randf_range(0.7, 1.8)
	var leute := freie()
	if leute.is_empty():
		return
	if _uebel <= 0.0 and _uebergibt_sich(leute):
		_uebel = _z.randf_range(50.0, 90.0)
		return
	var g: Gast = leute[_z.randi() % leute.size()]
	var nachbar := _nachbar(g, leute)
	if _hat_getraenk(g) and nachbar and _hat_getraenk(nachbar) and _z.randf() < 0.6:
		_stosse_an(g, nachbar)
	elif g.sache and g.sache.art in ["joint", "zigarette"]:
		g.figur.spiele("rauchen", 2.6)
		_zaehle("rauchen")
	elif _hat_getraenk(g) and _z.randf() < 0.65:
		g.figur.spiele("trinken", 2.2)
		_zaehle("trinken")
	elif (g.kennung.is_empty() or g.kennung.begins_with("hof_")) and not "sitzen" in g.figur.grundhaltung:
		_steh_anders(g, nachbar)


## Wer gerade nichts Besseres vorhat und nah genug ist
func freie() -> Array[Gast]:
	var liste: Array[Gast] = []
	for k: Kaempfer in get_tree().get_nodes_in_group("figuren"):
		if not k is Gast or k.abstand(Spiel.fistus) > SICHT or not k.kann_handeln() or k.gepackt or k.velocity.length() > 0.3:
			continue
		var g := k as Gast
		if g.wuetend or g.gesteuert or g.unverwundbar or g.tut != Gast.Tut.ALLTAG or g.starrt > 0.0 or g.abgelenkt > 0.0 or g.has_meta("menge") or g.figur == null or g.kennung in ["ralle", "runa", "vivi", "konstantin", "raucher", "kopfsteher", "garderobier"]:
			continue
		liste.append(g)
	return liste


func _hat_getraenk(g: Gast) -> bool:
	return g.sache != null and g.sache.klasse() in ["flasche", "dose", "becher", "glas"]


func _nachbar(g: Gast, leute: Array[Gast]) -> Gast:
	var bester: Gast = null
	for a in leute:
		if a != g and a.abstand(g) < TISCH and (bester == null or a.abstand(g) < bester.abstand(g)):
			bester = a
	return bester


func _stosse_an(a: Gast, b: Gast) -> void:
	for p: Array in [[a, b], [b, a]]:
		p[0].schaue_zu(p[1].global_position, 1.0)
		p[0]._umsehen = 2.4
		p[0]._blickwinkel = 0.0
		p[0].figur.spiele("zuprosten", 1.6)
	Ton.spiele("flasche_abgestellt", (a.global_position + b.global_position) / 2.0 + Vector3.UP * 1.3, "trinken")
	_zaehle("anstossen")


## Zu zweit reden sie miteinander, allein steht er irgendwie da.
func _steh_anders(g: Gast, nachbar: Gast) -> void:
	if nachbar:
		g._umsehen = 5.0
		g._blickwinkel = 0.0
		g.figur.grundhaltung = "plaudern"
		_zaehle("reden")
		return
	var neu_: String = DASTEHEN[_z.randi() % DASTEHEN.size()]
	# Anlehnen geht nur mit einer Wand im Rücken
	if neu_ == "anlehnen" and not _wand_dahinter(g):
		neu_ = "telefon"
	g.figur.grundhaltung = neu_
	_zaehle("haltung")


func _wand_dahinter(g: Gast) -> bool:
	var von := g.global_position + Vector3.UP
	var s := PhysicsRayQueryParameters3D.create(von, von + g.global_basis.z * 0.6, Kaempfer.EBENE_WELT)
	return not g.get_world_3d().direct_space_state.intersect_ray(s).is_empty()


## Nur dort, wo man so etwas macht: Klos, Gasse, Hof
func _uebergibt_sich(leute: Array[Gast]) -> bool:
	for g in leute:
		var p := Vector2(g.global_position.x, g.global_position.z)
		if not g.kennung.is_empty() or g.global_position.y > 1.0 or not (ClubAnbauten.KLOS.has_point(p) or ClubAnbauten.GASSE.has_point(p) or ClubAnbauten.HOF.has_point(p)):
			continue
		g.starrt = 0.0
		g._umsehen = 6.0
		g.figur.spiele("kotzen", 3.2)
		Ton.stimme(g, "kotzen")
		_zaehle("kotzen")
		var wo := g.global_position - g.global_basis.z * 0.75
		get_tree().create_timer(1.3, false, true).timeout.connect(func() -> void:
			if is_instance_valid(g) and g.is_inside_tree() and not g.liegt:
				var lache := Pfuetze.neu(Vector3(wo.x, 0.012, wo.z))
				lache.farbe = Color("#a8a050", 0.92)
				lache.brocken = true
				lache.radius = 0.38
				zone.add_child(lache))
		return true
	return false


func _zaehle(was: String) -> void:
	gesehen[was] = gesehen.get(was, 0) + 1
