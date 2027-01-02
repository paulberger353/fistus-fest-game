class_name Fundessen
extends Vorrat
## Räudiges Essen an Orten, an denen nie jemand etwas essen sollte: aufgespießt auf einem Verkehrshütchen, im Gummistiefel,
## im Pokal, an einer Schnur von der Decke, auf der Klobürste. Von vielen Stellen je Zone sind immer nur ein paar belegt.
## Welche und womit, entscheidet der Zufall. Ist eine leer, taucht das nächste Gericht woanders auf, wo er gerade nicht hinsieht.

const GROSS := 1.7
## Höhe, in der das Gericht steckt, je Halter
const HALTER := {"huetchen": 0.62, "stiefel": 0.36, "pokal": 0.44, "schnur": 1.25, "buerste": 0.50}

## Alle Stellen je Zone, am Rand und abseits der Wege: [Ort am Boden, Halter]
const STELLEN := {
	1: [[Vector3(-16.5, 0, 4.6), "buerste"], [Vector3(-16.6, 0, 8.0), "buerste"], [Vector3(-18.4, 0, -5.0), "stiefel"], [Vector3(-9.8, 0, -1.6), "huetchen"], [Vector3(16.0, 0, -9.0), "pokal"],
		[Vector3(-5.6, 0, 14.2), "stiefel"], [Vector3(-3.4, 0, -0.8), "huetchen"], [Vector3(7.4, 0, 2.2), "huetchen"], [Vector3(1.6, 0, -14.0), "pokal"], [Vector3(-0.2, 0, 10.2), "stiefel"],
		[Vector3(3.4, 0, 20.2), "huetchen"], [Vector3(16.0, 0, 19.0), "pokal"], [Vector3(28.0, 0, -10.0), "huetchen"], [Vector3(11.8, 0, 10.9), "buerste"], [Vector3(-11.2, 0, 12.4), "huetchen"]],
	2: [[Vector3(1.4, 0, 18.6), "schnur"], [Vector3(10.9, 0, 18.9), "stiefel"], [Vector3(4.3, 0, 17.8), "buerste"], [Vector3(15.4, 0, 16.6), "stiefel"], [Vector3(28.4, 0, -5.2), "huetchen"],
		[Vector3(19.2, 0, 9.4), "stiefel"], [Vector3(27.6, 0, 9.6), "pokal"], [Vector3(-7.6, 0, 19.4), "pokal"], [Vector3(-9.4, 0, 16.2), "schnur"], [Vector3(-14.0, 0, 9.2), "schnur"],
		[Vector3(6.4, 0, -10.8), "pokal"], [Vector3(-12.8, 3.7, 2.6), "pokal"], [Vector3(2.4, 3.7, 11.2), "huetchen"], [Vector3(-15.6, 0, 5.4), "stiefel"], [Vector3(14.4, 0, -1.8), "huetchen"]],
	3: [[Vector3(3.0, 0.6, -9.4), "schnur"], [Vector3(2.0, 0, 8.2), "pokal"], [Vector3(9.6, 0, 8.2), "schnur"], [Vector3(11.8, 0, -9.4), "stiefel"], [Vector3(19.2, 0, -9.2), "pokal"],
		[Vector3(0.5, 0, -6.2), "stiefel"], [Vector3(20.0, 0, 13.6), "stiefel"], [Vector3(27.6, 0, 7.4), "pokal"], [Vector3(22.6, 0.12, 5.2), "buerste"], [Vector3(27.3, 0, 5.2), "schnur"],
		[Vector3(31.4, 0, 5.6), "huetchen"], [Vector3(40.0, 0, -4.6), "stiefel"], [Vector3(8.6, 0, -2.2), "schnur"], [Vector3(27.9, 0, 0.9), "huetchen"], [Vector3(19.6, 0, 4.4), "huetchen"], [Vector3(11.8, 0, 4.2), "pokal"]],
	4: [[Vector3(-11.0, 1, -20.0), "stiefel"], [Vector3(-11.0, 1, -13.8), "pokal"], [Vector3(11.0, 1, -20.0), "huetchen"], [Vector3(11.0, 1, -13.8), "buerste"], [Vector3(12.5, 1, -16.4), "stiefel"],
		[Vector3(-3.0, -1.6, -15.4), "huetchen"], [Vector3(3.0, -1.6, -19.2), "pokal"], [Vector3(-5.0, -1.6, -20.2), "buerste"]],
}

## Die Stellen dieser Zone
var stellen: Array = []
## So viele sind gleichzeitig belegt
var zahl := 0

## Belegte Stelle -> Knoten mit Halter und Fliegen
var _da := {}
var _uhr := 0.0


static func verteile(zone: Zone) -> Fundessen:
	var f := Fundessen.new()
	f.name = "Fundessen"
	f.wo = "fundessen"
	f.dauer = Werte.zahl("welt", "nachschub.fundessen")
	f.klauen = false
	f.gross = GROSS
	f.stellen = STELLEN[zone.nummer]
	f.zahl = int(Werte.zahl("welt", "fundessen.zone%d" % zone.nummer))
	zone.add_child(f)
	return f


func _ready() -> void:
	for i in zahl:
		platz(Gerichte.ARTEN, Vector3.ZERO)
	super()


## Sucht erst eine freie Stelle, dann kommt das Gericht darauf
func _fuelle(p: Dictionary) -> void:
	var frei := range(stellen.size()).filter(func(i: int) -> bool: return not _da.has(i) and i != p.get("zuletzt", -1) and (_uhr <= 0.0 or not _sieht(stellen[i][0]) and not _steht_da(stellen[i][0])))
	if frei.is_empty():
		p.rest = 2.0
		return
	if p.has("stelle"):
		_raeume(p.stelle)
	var i: int = frei[Spiel.zufall.randi() % frei.size()]
	p.stelle = i
	p.zuletzt = i
	var ort: Vector3 = stellen[i][0]
	var halter: String = stellen[i][1]
	var n := Node3D.new()
	n.position = ort
	n.rotation.y = Spiel.zufall.randf() * TAU
	add_child(n)
	Kulisse.haenge_an(n, Kulisse.hole("fundessen_" + halter, 83, Callable(Fundessen, "_" + halter)), false, 45.0)
	var fliegen := Node3D.new()
	fliegen.name = "Fliegen"
	fliegen.position.y = HALTER[halter] + 0.2
	n.add_child(fliegen)
	Kulisse.haenge_an(fliegen, Kulisse.hole("fundessen_fliegen", 84, _fliegen), false, 18.0)
	n.add_child(_koerper(halter))
	_da[i] = n
	p.ort = ort + Vector3.UP * HALTER[halter]
	super(p)
	p.stueck.rotation.y = Spiel.zufall.randf() * TAU
	# Nicht zweimal dasselbe nebeneinander
	for q in plaetze:
		if q != p and q.stueck != null and q.stueck.sache.art == p.stueck.sache.art and Spiel.zufall.randf() < 0.7:
			var anderes := Gerichte.ARTEN.filter(func(a: String) -> bool: return a != p.stueck.sache.art)
			p.stueck.sache = Sache.neu(anderes[Spiel.zufall.randi() % anderes.size()])
			for k in p.stueck.get_children():
				p.stueck.remove_child(k)
				k.queue_free()
			p.stueck.add_child(p.stueck.sache.netz())
			break


func _raeume(i: int) -> void:
	if _da.has(i):
		_da[i].queue_free()
		_da.erase(i)


func _process(delta: float) -> void:
	# Im Trip ist alles außer der Bühne weg, da taucht auch nichts Neues auf
	if Spiel.zone and Spiel.zone.get("trip") != null:
		return
	_uhr += delta
	for i: int in _da:
		var f: Node3D = _da[i].get_node("Fliegen")
		f.rotation.y = _uhr * 2.4 + i
		f.position.y = HALTER[stellen[i][1]] + 0.2 + sin(_uhr * 5.0 + i) * 0.03
	for p in plaetze:
		if p.stueck != null:
			if stellen[p.stelle][1] == "schnur":
				p.stueck.rotation.y += delta * 0.8
			continue
		p.rest -= delta
		# Der leere Halter verschwindet, sobald er wegschaut
		if p.has("stelle") and _da.has(p.stelle) and not _sieht(stellen[p.stelle][0]):
			_raeume(p.stelle)
		if p.rest <= 0.0:
			_fuelle(p)


## Hält nur ihn auf, Gäste gehen durch: Für sie steht es in keinem Weg
func _koerper(halter: String) -> StaticBody3D:
	var b := StaticBody3D.new()
	b.collision_layer = ClubAnbauten.EBENE_FISTUS_SPERRE
	b.collision_mask = 0
	var form := CollisionShape3D.new()
	var rund := CylinderShape3D.new()
	rund.radius = 0.16
	var oben: float = HALTER[halter] + 0.1
	var unten := 0.95 if halter == "schnur" else 0.0
	rund.height = oben - unten
	form.shape = rund
	form.position.y = (oben + unten) / 2.0
	b.add_child(form)
	return b


func _steht_da(ort: Vector3) -> bool:
	return Spiel.fistus != null and Spiel.fistus.global_position.distance_to(ort) < 4.0


func _sieht(ort: Vector3) -> bool:
	var f := Spiel.fistus
	if f == null or f.global_position.distance_to(ort) > 45.0:
		return false
	var hin := (ort + Vector3.UP * 0.5 - f.augen()).normalized()
	return f.blick().dot(hin) > 0.45


# --- Netze ------------------------------------------------------------------

static func _huetchen(k: Kulisse) -> void:
	k.belag = Kulisse.GUMMI
	k.quader(Vector3.ZERO, Vector3(0.40, 0.04, 0.40), Color("#c8501a"), 0.01)
	k.drehteil(Vector3(0, 0.04, 0), [[0.0, 0.155], [0.16, 0.118]], Color("#f0641e"), 12)
	k.drehteil(Vector3(0, 0.20, 0), [[0.0, 0.119], [0.12, 0.090]], Color("#f4f0e8"), 12)
	k.drehteil(Vector3(0, 0.32, 0), [[0.0, 0.090], [0.12, 0.062]], Color("#f0641e"), 12)
	k.drehteil(Vector3(0, 0.44, 0), [[0.0, 0.063], [0.08, 0.044]], Color("#f4f0e8"), 12)
	k.drehteil(Vector3(0, 0.52, 0), [[0.0, 0.044], [0.08, 0.026]], Color("#f0641e"), 12)
	k.belag = Kulisse.PUTZ
	k.drehteil(Vector3(0, 0.60, 0), [[0.0, 0.11], [0.012, 0.125]], Color("#f4f0e8"), 10)
	k.lache(Vector3(0.05, 0.006, 0.16), 0.13, Color("#c89030"))


static func _stiefel(k: Kulisse) -> void:
	k.belag = Kulisse.GUMMI
	k.quader(Vector3(0, 0, 0.06), Vector3(0.13, 0.03, 0.34), Color("#2a2a24"), 0.01)
	k.drehteil(Vector3(0, 0.03, 0.12), [[0.0, 0.062], [0.05, 0.066], [0.09, 0.050], [0.10, 0.02]], Color("#d8b81e"), 10, Basis.IDENTITY.scaled(Vector3(1.0, 1.0, 1.6)))
	k.drehteil(Vector3(0, 0.03, -0.02), [[0.0, 0.074], [0.12, 0.076], [0.30, 0.092], [0.34, 0.096], [0.345, 0.080]], Color("#e8c820"), 12)
	k.drehteil(Vector3(0, 0.342, -0.02), [[0.0, 0.098], [0.024, 0.098]], Color("#a88c14"), 12)
	k.belag = Kulisse.STOFF
	for i in 5:
		k.drehteil(Vector3(sin(i * 1.3) * 0.06, 0.35, -0.02 + cos(i * 1.3) * 0.06), [[0.0, 0.03], [0.02, 0.034], [0.04, 0.01]], Color("#f4f0e8"), 6)
	k.lache(Vector3(-0.04, 0.005, 0.05), 0.17, Color("#6a5a30"))


static func _pokal(k: Kulisse) -> void:
	var gold := Color("#e8b030")
	k.belag = Kulisse.HOLZ
	k.quader(Vector3.ZERO, Vector3(0.20, 0.10, 0.20), Color("#3a2418"), 0.01)
	k.belag = Kulisse.METALL
	k.quader(Vector3(0, 0.035, 0.101), Vector3(0.12, 0.035, 0.004), gold)
	k.drehteil(Vector3(0, 0.10, 0), [[0.0, 0.066], [0.02, 0.050], [0.05, 0.018], [0.09, 0.020], [0.12, 0.060], [0.20, 0.105], [0.32, 0.120], [0.34, 0.126]], gold, 12)
	for s: float in [-1.0, 1.0]:
		var vorher := Vector3(s * 0.10, 0.27, 0)
		for i in range(1, 8):
			var w := PI * i / 7.0
			var o := Vector3(s * (0.105 + sin(w) * 0.075), 0.27 + (1.0 - cos(w)) * 0.06, 0)
			k.rohr(vorher, o, 0.011, gold.darkened(0.1), 6)
			vorher = o
	k.belag = Kulisse.PUTZ
	k.drehteil(Vector3(0, 0.425, 0), [[0.0, 0.112], [0.012, 0.114]], Color("#f4f0e8"), 10)


## Hängt an Paketschnur und Klammer
static func _schnur(k: Kulisse) -> void:
	k.belag = Kulisse.STOFF
	k.rohr(Vector3(0, 1.56, 0), Vector3(0, 3.1, 0), 0.007, Color("#d8b878"), 5)
	for s: float in [-1.0, 1.0]:
		k.rohr(Vector3(0, 1.60, 0), Vector3(s * 0.085, 1.42, 0), 0.006, Color("#d8b878"), 5)
		k.rohr(Vector3(s * 0.085, 1.42, 0), Vector3(s * 0.05, 1.235, 0), 0.006, Color("#d8b878"), 5)
	k.kugel(Vector3(0, 1.60, 0), 0.022, Color("#c8a058"), 6)
	k.belag = Kulisse.PUTZ
	k.drehteil(Vector3(0, 1.225, 0), [[0.0, 0.095], [0.018, 0.115]], Color("#f4f0e8"), 10)
	k.quader(Vector3(0.03, 1.09, 0.02), Vector3(0.12, 0.13, 0.006), Color("#ffe05a"), 0.0, 12.0)


## Klobürste, kopfüber im Topf: Das Gericht steckt auf den Borsten
static func _buerste(k: Kulisse) -> void:
	k.belag = Kulisse.LACK
	k.drehteil(Vector3.ZERO, [[0.0, 0.11], [0.02, 0.12], [0.16, 0.085], [0.18, 0.092]], Color("#e8ecf0"), 12)
	k.walze(Vector3(0, 0.16, 0), 0.016, 0.24, Color("#d0d6dc"), 8)
	k.belag = Kulisse.STOFF
	for i in 40:
		var w := i * 2.4
		var h := 0.37 + (i % 5) * 0.026
		k.rohr(Vector3(0, h, 0), Vector3(sin(w) * 0.085, h + 0.018, cos(w) * 0.085), 0.006, Color("#f4f0e0") if i % 3 else Color("#b89858"), 4)
	k.belag = Kulisse.PUTZ
	k.drehteil(Vector3(0, 0.482, 0), [[0.0, 0.10], [0.012, 0.112]], Color("#f4f0e8"), 10)
	k.lache(Vector3(0.05, 0.005, 0.03), 0.18, Color("#7aa8b8"))


## Fünf dicke Fliegen und drei grüne Stinkfahnen
static func _fliegen(k: Kulisse) -> void:
	k.belag = Kulisse.LACK
	for i in 5:
		var w := TAU * i / 5.0
		var o := Vector3(sin(w) * (0.20 + 0.03 * (i % 2)), sin(i * 2.1) * 0.11, cos(w) * (0.20 + 0.03 * (i % 2)))
		k.kugel(o, 0.013, Color("#1c1e22"), 6)
		for s: float in [-1.0, 1.0]:
			k.dreieck(o, o + Vector3(0.022, 0.016, s * 0.022), o + Vector3(-0.010, 0.020, s * 0.026), Color("#c8dce8"))
			k.dreieck(o, o + Vector3(-0.010, 0.020, s * 0.026), o + Vector3(0.022, 0.016, s * 0.022), Color("#c8dce8"))
	k.stoff = "hell"
	for i in 3:
		var w := TAU * i / 3.0 + 0.5
		var vorher := Vector3(sin(w) * 0.12, 0.10, cos(w) * 0.12)
		for j in range(1, 7):
			var o := Vector3(sin(w) * 0.12 + sin(j * 1.5 + i) * 0.028, 0.10 + j * 0.052, cos(w) * 0.12)
			k.rohr(vorher, o, 0.010 - j * 0.0012, Color("#a8d848"), 5)
			vorher = o
	k.stoff = "matt"
