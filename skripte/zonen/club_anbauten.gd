class_name ClubAnbauten
extends RefCounted
## Alles rund um die Halle: Empore mit zwei Treppen, Kühlraum, Leergutgang, Spielecke, Gasse und Raucherhof.
## Hier stehen nur Böden, Wände, Sperren und Lichter, das Aussehen baut ClubUmbau.

## Boden der Empore
const OBEN := 3.7
const WEST := Rect2(-15, -10, 2.8, 18.8)
const SUED := Rect2(-15, 8.8, 30, 3.2)
## Oberes Ende der Hallentreppe
const ABSATZ := Rect2(-7.6, 7.2, 1.6, 1.6)
const TREPPE := Rect2(-6, 7.2, 6.5, 1.6)
## Oberes Ende der Außentreppe vor der Stahltür
const PODEST := Rect2(15.15, 8.4, 1.85, 2.9)
const AUSSENTREPPE := Rect2(15.15, 2.2, 1.85, 9.1)
## Teppich der Lümmelecke
const PERSER := Rect2(-6.3, 9.55, 4.6, 2.3)
const KUEHL := Rect2(-23, -11, 8, 8)
const LEERGUT := Rect2(-19, -3, 4, 9)
const SPIEL := Rect2(-10, 12, 9, 8)
## Mitte des 6 m breiten Durchgangs zur Spielecke
const SPIEL_TUER := -5.0
const BUEHNE := Rect2(-8, -20, 16, 8)
const KLOS := Rect2(-1, 12, 10, 8)
const GASSE := Rect2(9, 12, 9, 8)
const HOF := Rect2(15, -7, 14, 19)
const KAMPFPLATZ := Rect2(19, -4, 8, 8)
## Kiesbett rund um die Feuertonne
const KIES := Rect2(20.9, -1.7, 4.6, 4.6)
## Wie es unter den Schuhen klingt, jeder Raum anders. Der erste Treffer zählt, Kleines steht deshalb vorn.
const KLAENGE := [[Rect2(-6, -8, 12, 10), "schritt_leuchtboden"], [BUEHNE, "schritt_leuchtboden"], [Rect2(10.4, 6.7, 3.6, 3.6), "schritt_teppich"],
	[Rect2(9.95, -11.8, 2.1, 6.4), "schritt_teppich"], [Rect2(-12.85, 8.1, 1.7, 3.6), "schritt_teppich"], [KLOS, "schritt_nass"], [SPIEL, "schritt_teppich"],
	[KUEHL, "schritt_fliesen"], [LEERGUT, "schritt_beton"], [KIES, "schritt_kies"], [GASSE, "schritt_asphalt"], [HOF, "schritt_asphalt"], [Rect2(-15, -12, 30, 24), "schritt_holz"]]
## Hier darf der Boden frei sein: Tanzfläche, vor der Backstage-Tür, um die Feuertonne
const KAMPFPLAETZE: Array[Rect2] = [Rect2(-6, -8, 12, 10), Rect2(6.82, -11, 8, 8), KAMPFPLATZ]
## Hält nur Fistus auf: Bühnenkante und Geländer. Würfe, Strahl und Geworfene kommen darüber.
const EBENE_FISTUS_SPERRE := 32
const GELAENDER := 1.1

var zone: Zone
var bau: Bau
## Name -> Knoten mit allem, was zu diesem Anbau gehört
var knoten := {}
## Türblätter, die nur in der großen Prügelei zu sind: Körper und Aussehen
var tore: Array[Node3D] = []
var automat: Snackautomat
var kicker: Zerstoerbar
var lichtpult: Zerstoerbar
var merch: Zerstoerbar
var sperrmuell: Zerstoerbar


func _init(zone_: Zone) -> void:
	zone = zone_
	bau = zone_.bau


## Baut in einen eigenen Knoten, damit ein Anbau als Ganzes zu greifen ist
func _in(name_: String, macht: Callable) -> void:
	var wurzel := bau.zone
	var fest := bau.fest
	var k := Node3D.new()
	k.name = "Anbau_" + name_
	fest.add_child(k)
	knoten[name_] = k
	bau.zone = k
	bau.fest = k
	macht.call()
	bau.zone = wurzel
	bau.fest = fest


## alles: Zone 2 mit jedem Raum. Sonst nur die Empore, und jede Tür ist zu.
func baue(alles: bool) -> void:
	_in("empore", _empore)
	if not alles:
		_verschliesse()
		ClubUmbau.stelle_auf(self, false)
		return
	_in("kuehl", _kuehlraum)
	_in("leergut", _leergutgang)
	_in("spiel", _spielecke)
	_in("gasse", _gasse)
	_in("hof", _hof)
	_in("vorplatz", _vorplatz)
	ClubUmbau.stelle_auf(self, true)


## Wände der Halle mit allen Durchgängen
func hallenwaende(ton: Color) -> void:
	bau.wand(Vector2(-15, -12), Vector2(-15, 12), 7.0, ton, [[-9.0, 1.6, 2.2], [4.6, 1.4, 2.2]])
	bau.wand(Vector2(15, -12), Vector2(15, 12), OBEN, ton, [[0.0, 1.8, 2.4]])
	bau.wand(Vector2(15, -12), Vector2(15, 12), 7.0 - OBEN, ton, [[10.0, 1.2, 2.2]], 0.3, OBEN)
	bau.wand(Vector2(-15, 12), Vector2(15, 12), 7.0, ton, [[-12.0, 1.8, 2.4], [-5.0, 6.0, 3.0], [4.0, 1.4, 2.3]])
	bau.wand(Vector2(-15, -12), Vector2(-8, -12), 7.0, ton)
	bau.wand(Vector2(8, -12), Vector2(15, -12), 7.0, ton, [[11.0, 1.6, 2.4]])


## Durchgänge in den Hallenwänden: Achse der Wand, wo sie steht, dann je Öffnung Mitte, Breite, unten, oben
const DURCHSICHT := [["x", 15.0, [[0.0, 1.8, 0.0, 2.4], [10.0, 1.2, OBEN, OBEN + 2.2]]], ["x", -15.0, [[-9.0, 1.6, 0.0, 2.2], [4.6, 1.4, 0.0, 2.2]]],
	["z", 12.0, [[-12.0, 1.8, 0.0, 2.4], [-5.0, 6.0, 0.0, 3.0], [4.0, 1.4, 0.0, 2.3]]]]


## Steht zwischen Auge und Ort eine Hallenwand? Etwas großzügig, damit niemand im Türrahmen auftaucht.
static func hinter_wand(auge: Vector3, ort: Vector3) -> bool:
	for w: Array in DURCHSICHT:
		var a: float = auge[w[0]] - w[1]
		var o: float = ort[w[0]] - w[1]
		if a * o >= 0.0:
			continue
		var p := auge.lerp(ort, a / (a - o))
		var quer: float = p.z if w[0] == "x" else p.x
		# Je näher jemand hinter der Tür steht, desto mehr ragt er in sie hinein
		if not w[2].any(func(t: Array) -> bool: return absf(quer - t[0]) < t[1] / 2.0 + 0.8 and p.y > t[2] - 1.2 and p.y < t[3] + 1.2):
			return true
	return false


## Name -> was die Öffnung zuhält, solange es dahinter nichts gibt
var riegel := {}


func _verschliesse() -> void:
	var stahl := Color("#3f4450")
	riegel = {"kuehl": bau.kasten(Vector3(-15, 0, -9), Vector3(0.16, 2.2, 1.6), stahl), "leergut": bau.kasten(Vector3(-15, 0, 4.6), Vector3(0.16, 2.2, 1.4), stahl),
		"hof": bau.kasten(Vector3(15, 0, 0), Vector3(0.16, 2.4, 1.8), stahl), "stahltuer": bau.kasten(Vector3(15, OBEN, 10), Vector3(0.16, 2.2, 1.2), stahl),
		"klos": bau.kasten(Vector3(4, 0, 12), Vector3(1.4, 2.3, 0.16), Color("#4a3550")), "spiel": bau.kasten(Vector3(-5, 0, 12), Vector3(6.0, 3.0, 0.12), stahl)}


## Zur Schlussparty geht alles auf, wo man feiern kann. Kühlraum und Leergut nur mit alles, für das freie Spiel danach.
func oeffne(alles := false) -> void:
	for t: String in ["hof", "stahltuer", "klos", "spiel"] + (["kuehl", "leergut"] if alles else []):
		if riegel.has(t):
			# Sofort heraus, sonst sperrt er noch das Wegenetz, das im selben Bild entsteht
			riegel[t].get_parent().remove_child(riegel[t])
			riegel[t].queue_free()
			riegel.erase(t)
	var bisher := bau.riss.waende.size()
	if alles:
		_in("kuehl", _kuehlraum)
		_in("leergut", _leergutgang)
	_in("spiel", _spielecke)
	_in("gasse", _gasse)
	_in("hof", _hof)
	_in("vorplatz", _vorplatz)
	ClubUmbau.stelle_raeume(self, ["spiel", "gasse", "hof", "vorplatz"] + (["kuehl", "leergut"] if alles else []))
	if alles:
		zeichne_ein(true, false)
	verdecke(bisher)


# --- Empore ---------------------------------------------------------------

static func in_flaeche(ort: Vector3, r: Rect2) -> bool:
	return r.has_point(Vector2(ort.x, ort.z))


## Steht jemand oben auf Empore oder Absatz?
static func ist_oben(ort: Vector3) -> bool:
	return ort.y > OBEN - 1.6 and (in_flaeche(ort, WEST) or in_flaeche(ort, SUED) or in_flaeche(ort, ABSATZ))


## Empore und Außentreppe sind aus Stahl, auch wenn darunter Holz liegt. Leer heißt: Es zählt der Boden unten.
static func klang_oben(ort: Vector3) -> String:
	if ist_oben(ort):
		return "schritt_teppich" if in_flaeche(ort, PERSER) else "schritt_metall"
	return "schritt_metall" if ort.y > 0.3 and in_flaeche(ort, AUSSENTREPPE) else ""


func _platte(r: Rect2, ton: Color) -> void:
	bau.kasten(Vector3(r.get_center().x, OBEN - 0.2, r.get_center().y), Vector3(r.size.x, 0.2, r.size.y), ton)


## Geländer von a nach b, a und b liegen auf dem Boden. Auch schräg an Treppen.
## Alle prallen bis Hüfthöhe dagegen, nur Fistus auch darüber.
func gelaender(a: Vector3, b: Vector3) -> void:
	_schraege(a, b, GELAENDER, Kaempfer.EBENE_WELT, bau.fest)
	_schraege(a, b, 2.8, EBENE_FISTUS_SPERRE, bau.zone)


func _schraege(a: Vector3, b: Vector3, hoch: float, ebene: int, in_: Node3D) -> void:
	var weg := b - a
	var k := Bau.koerper(Vector3(0.08, hoch, weg.length() + 0.04))
	k.collision_layer = ebene
	k.transform = Transform3D(Basis.looking_at(weg), (a + b) / 2.0)
	k.add_to_group("gelaender")
	in_.add_child(k)


## Wer oben geschleudert wird und aufs Geländer zufliegt, fliegt im Bogen darüber.
static func hebe_ueber(k: Kaempfer) -> void:
	if not k.fliegt or k.has_meta("bogen") or not ist_oben(k.global_position):
		return
	var flach := Vector3(k._flug.x, 0, k._flug.z)
	if flach.length() < 1.0:
		return
	var von := k.global_position + Vector3.UP * 0.6
	var stoss := k.get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(von, von + flach.normalized() * 3.0, Kaempfer.EBENE_WELT))
	if not stoss.is_empty() and stoss.collider.is_in_group("gelaender"):
		k._flug = flach * 0.6 + Vector3.UP * maxf(k._flug.y, 4.2)
		k.add_collision_exception_with(stoss.collider)
		k.set_meta("bogen", true)


## Nordende, Westseite, um den Absatz herum, die Südkante bis zur Ostwand, zuletzt beide Seiten der Treppe
static func kanten_empore() -> Array:
	var y := OBEN
	return [[Vector3(-15, y, -9.95), Vector3(-12.2, y, -9.95)], [Vector3(-12.25, y, -10), Vector3(-12.25, y, 8.8)], [Vector3(-12.2, y, 8.85), Vector3(-7.6, y, 8.85)],
		[Vector3(-7.55, y, 8.8), Vector3(-7.55, y, 7.2)], [Vector3(-7.6, y, 7.25), Vector3(-6.0, y, 7.25)], [Vector3(-6.0, y, 8.85), Vector3(15, y, 8.85)],
		[Vector3(0.5, 0, 7.25), Vector3(-6, y, 7.25)], [Vector3(0.5, 0, 8.75), Vector3(-6, y, 8.75)]]


## Außentreppe und ihr Absatz
static func kanten_hof() -> Array:
	var y := OBEN
	return [[Vector3(16.75, 0, 2.2), Vector3(16.75, y, 8.4)], [Vector3(16.95, y, 8.4), Vector3(16.95, y, 11.3)], [Vector3(17.0, y, 11.25), Vector3(15.15, y, 11.25)]]


func _empore() -> void:
	var holz := Color("#4a2f26")
	_platte(WEST, holz)
	_platte(SUED, holz)
	_platte(ABSATZ, holz)
	var y := OBEN
	for g: Array in kanten_empore():
		gelaender(g[0], g[1])
	bau.treppe(Vector3(0.5, 0, 8), Vector3(-6, y, 8), 1.6, Color("#5a3a2a"), true, false)
	# Lichtpult am Geländer, von dort sieht man die ganze Halle
	lichtpult = bau.ding("lichtpult", Vector3(-12.72, y, -8.6), Vector3(0.62, 1.0, 1.7), 3, "metall_kippt")
	lichtpult.fallrichtung = Vector3.LEFT
	# Unter der Treppe ist Verschlag, dort käme man nur in die Klemme
	for i in 4:
		var x := -0.6 - i * 0.95
		bau.sperre(Vector3(x, 0, 8), Vector3(0.96, maxf((0.02 - x) * y / 6.5 - 0.1, 0.12), 1.5))
	# Stützen an der Kante. Über der Theke tragen Konsolen, sonst liefe Spitzer dagegen
	for o: Vector2 in stuetzen():
		bau.sperre(Vector3(o.x, 0, o.y), Vector3(0.24, y - 0.2, 0.24))
	# Bank und runde Tische im Westen, Galgen, Lampen und Nachttisch der Lümmelecke, Kisten, Stühle
	for m: Array in [[Vector3(-14.6, y, -3.6), Vector3(0.6, 0.95, 4.6)], [Vector3(-14.4, y, 2.4), Vector3(0.7, 0.8, 0.6)], [Vector3(-14.4, y, 5.6), Vector3(0.7, 0.8, 0.6)], [Vector3(-12.45, y, -4), Vector3(0.12, 2.2, 0.12)],
			[Vector3(-6.9, y, 11.6), Vector3(0.3, 1.6, 0.3)], [Vector3(-1.0, y, 11.6), Vector3(0.3, 1.6, 0.3)], [Vector3(-2.2, y, 11.65), Vector3(1.6, 0.45, 0.4)], [Vector3(3.6, y, 11.4), Vector3(1.2, 1.3, 0.7)], [Vector3(11.2, y, 11.5), Vector3(0.45, 1.0, 0.5)]]:
		bau.sperre(m[0], m[1])


static func stuetzen() -> Array[Vector2]:
	return [Vector2(-12.35, -9.85), Vector2(-12.35, 5.7), Vector2(-12.35, 8.95), Vector2(-9.3, 8.95), Vector2(-7.45, 7.35), Vector2(-3.2, 9.05), Vector2(-0.2, 9.05),
		Vector2(2.6, 8.95), Vector2(5.6, 8.95), Vector2(7.8, 8.95), Vector2(10.0, 8.95), Vector2(14.7, 9.95)]


# --- Kühlraum und Leergut ---------------------------------------------------

func _kuehlraum() -> void:
	var blech := Color("#8fa3ad")
	bau.boden(KUEHL.position, KUEHL.end, Color("#5f7078"))
	bau.wand(Vector2(-23, -11), Vector2(-15, -11), 3.0, blech)
	bau.wand(Vector2(-23, -11), Vector2(-23, -3), 3.0, blech)
	bau.wand(Vector2(-23, -3), Vector2(-15, -3), 3.0, blech, [[-17.0, 1.2, 2.2]])
	bau.zone.add_child(Bau.klotz(Vector3(-19, 3, -7), Vector3(8.3, 0.15, 8.3), Color("#6a7a84")))
	# Fassreihe an der Westwand, Regal in der Mitte, Kisten neben der Tür zum Leergut
	bau.sperre(Vector3(-22.45, 0, -6.2), Vector3(0.8, 1.6, 5.2))
	bau.sperre(Vector3(-19.2, 0, -6.6), Vector3(0.8, 2.2, 3.6))
	bau.sperre(Vector3(-15.75, 0, -5.4), Vector3(1.1, 1.5, 3.2))
	bau.sperre(Vector3(-21.4, 0, -10.4), Vector3(2.0, 1.0, 0.8))
	bau.licht(Vector3(-20.8, 2.6, -7), Color("#9adfff"), 2.0, 6.5)
	bau.licht(Vector3(-17.2, 2.6, -8.4), Color("#b8ecff"), 1.6, 5.0)


func _leergutgang() -> void:
	var putz := Color("#5a4a42")
	bau.boden(LEERGUT.position, LEERGUT.end, Color("#4a4a4c"))
	bau.wand(Vector2(-19, -3), Vector2(-19, 6), 3.0, putz)
	bau.wand(Vector2(-19, 6), Vector2(-15, 6), 3.0, putz)
	bau.zone.add_child(Bau.klotz(Vector3(-17, 3, 1.5), Vector3(4.3, 0.15, 9.3), Color("#2c2622")))
	bau.sperre(Vector3(-18.4, 0, 0.2), Vector3(0.9, 2.2, 3.6))
	bau.sperre(Vector3(-15.6, 0, 1.4), Vector3(0.8, 1.6, 2.4))
	bau.sperre(Vector3(-18.2, 0, 4.9), Vector3(1.3, 1.4, 1.6))
	bau.licht(Vector3(-17, 2.3, 1.6), Color("#ffb45a"), 2.0, 5.5)


# --- Spielecke ----------------------------------------------------------------

func _spielecke() -> void:
	var gruen := Color("#2c3a34")
	bau.boden(SPIEL.position, SPIEL.end, Color("#3a2a3a"))
	bau.wand(Vector2(-10, 12), Vector2(-10, 20), 3.5, gruen)
	bau.wand(Vector2(-10, 20), Vector2(-1, 20), 3.5, gruen)
	bau.zone.add_child(Bau.klotz(Vector3(-5.5, 3.5, 16), Vector3(9.3, 0.15, 8.3), Color("#1a1620")))
	kicker = bau.ding("kicker", Vector3(-5, 0, 16), Vector3(1.5, 0.95, 0.8), 3, "tisch_kippt")
	automat = Snackautomat.neuer(Vector3(-9.45, 0, 17))
	bau.fest.add_child(automat)
	merch = bau.ding("merch", Vector3(-5, 0, 19.2), Vector3(3.2, 1.0, 0.6), 3, "pappe")
	merch.anpinkelbar = true
	merch.fallrichtung = Vector3.FORWARD
	bau.sperre(Vector3(-9.2, 0, 13.6), Vector3(1.0, 0.8, 1.9))
	bau.stehtisch("spieltisch", Vector3(-2.2, 0, 17.6))
	bau.licht(Vector3(-5, 2.6, 16), Color("#8aff9a"), 2.2, 5.5)
	bau.licht(Vector3(-8.9, 1.9, 17), Color("#6ab0ff"), 1.8, 4.0)
	bau.licht(Vector3(-4.6, 2.6, 18.6), Color("#ffc070"), 1.5, 4.0)


# --- Gasse und Hof ----------------------------------------------------------------

func _gasse() -> void:
	var ziegel := Color("#4a2e28")
	bau.boden(GASSE.position, GASSE.end, Color("#38383e"))
	bau.wand(Vector2(18, 12), Vector2(18, 20), 3.2, ziegel)
	bau.wand(Vector2(9, 20), Vector2(18, 20), 3.2, ziegel, [[13.0, 2.6, 2.7]])
	bau.wand(Vector2(15, 12), Vector2(15.6, 12), 3.2, ziegel)
	# Das Tor ist mit einer Kette zu
	bau.sperre(Vector3(13, 0, 20), Vector3(2.6, 2.7, 0.2))
	bau.sperre(Vector3(11.4, 0, 13.0), Vector3(2.6, 1.5, 1.4))
	bau.sperre(Vector3(9.55, 0, 18.7), Vector3(0.8, 1.3, 1.2))
	bau.sperre(Vector3(17.4, 0, 15.4), Vector3(0.9, 1.5, 1.8))
	bau.licht(Vector3(14.2, 3.4, 19.2), Color("#ffb04a"), 2.4, 8.0)
	sperrmuell = bau.ding("sperrmuell", Vector3(14.6, 0, 17.6), Vector3(2.6, 0.9, 0.9), 3, "pappe")


## Vorplatz hinter dem Tor: Dixi, Lastenrad, Leute in der Schlange. Nur zum Hinsehen.
func _vorplatz() -> void:
	for r: Array in [[Strassenmoebel.dixi(), Vector3(16.6, 0, 22.4), -100.0], [Strassenmoebel.lastenrad(), Vector3(10.6, 0, 22.8), 60.0]]:
		r[0].position = r[1]
		r[0].rotation.y = deg_to_rad(r[2])
		bau.zone.add_child(r[0])
	for i in 6:
		var m := MeshInstance3D.new()
		m.mesh = Menge._hole_netz("menge%d_fern" % (2 + i * 2) if i % 3 else "menge_lacht%d" % (3 + i))
		m.position = Vector3(11.4 + i * 0.78, 0, 24.6 + (i % 2) * 0.35)
		m.rotation.y = deg_to_rad(80.0 + i * 37.0 if i % 3 else -100.0)
		bau.zone.add_child(m)
	bau.licht(Vector3(12.6, 2.4, 24.6), Color("#ffb878"), 2.2, 6.0)


func _hof() -> void:
	var ziegel := Color("#4a2e28")
	bau.boden(HOF.position, HOF.end, Color("#3a3a42"))
	bau.wand(Vector2(15, -7), Vector2(29, -7), 3.2, ziegel)
	bau.wand(Vector2(29, -7), Vector2(29, 12), 3.2, ziegel)
	bau.wand(Vector2(18, 12), Vector2(29, 12), 3.2, ziegel)
	# Außentreppe mit Absatz vor der Stahltür zur Empore
	var y := OBEN
	bau.treppe(Vector3(16, 0, 2.2), Vector3(16, y, 8.4), 1.6, Color("#5a5f6a"), true, false)
	_platte(PODEST, Color("#5a5f6a"))
	for i in 4:
		var z := 3.3 + i * 0.95
		bau.sperre(Vector3(16, 0, z), Vector3(1.6, maxf((z - 0.5 - 2.2) * y / 6.2 - 0.1, 0.12), 0.96))
	for g: Array in kanten_hof():
		gelaender(g[0], g[1])
	bau.sperre(Vector3(16.9, 0, 11.2), Vector3(0.16, y - 0.2, 0.16))
	bau.sperre(Vector3(16.9, 0, 8.5), Vector3(0.16, y - 0.2, 0.16))
	bau.schild(Texte.text("schild.raucherhof"), Vector3(28.8, 2.2, 0), -90, 0.2)
	# Feuertonne, Heizpilz, Palettenbar, Kisten
	bau.sperre(ClubUmbau.FEUER, Vector3(0.6, 0.9, 0.6))
	bau.sperre(Vector3(19.2, 0, 9.9), Vector3(0.4, 2.2, 0.4))
	bau.sperre(Vector3(24.5, 0, -6.35), Vector3(2.7, 1.0, 0.7))
	bau.sperre(Vector3(16.4, 0, -6.2), Vector3(1.8, 1.2, 1.0))
	bau.sperre(Vector3(27.4, 0, 10.9), Vector3(2.4, 1.3, 1.4))
	for x: float in [-1.6, 1.6]:
		bau.sperre(ClubUmbau.ZELT + Vector3(x, 0, 1.25), Vector3(0.1, 2.3, 0.1))
	for o: Vector3 in ClubUmbau.SCHIRME:
		bau.sperre(o, Vector3(0.4, 2.0, 0.4))
	bau.sperre(ClubUmbau.GRILL, Vector3(0.62, 0.9, 0.62))
	bau.sperre(ClubUmbau.GRILL + Vector3(0.62, 0, 0.1), Vector3(0.4, 0.6, 0.4))
	bau.sperre(ClubUmbau.STEHLAMPE, Vector3(0.34, 1.7, 0.34))
	for i in 2:
		bau.bierbank("hofbank_%d" % (i + 1), Vector3(19.6 + i * 2.6, 0, -6.2))
	for i in 2:
		var x := 21.4 + i * 3.6
		bau.tisch("biertisch_%d" % (i + 1), Vector3(x, 0, 7.6), Vector3(0.7, 0.76, 2.2), Color("#c9822e"), 2)
		for s: float in [-0.75, 0.75]:
			bau.bierbank("biertischbank_%d_%d" % [i + 1, 1 if s < 0.0 else 2], Vector3(x + s, 0, 7.6), 90)
	bau.licht(Vector3(17.6, 2.9, -2.4), Color("#ffd9a0"), 2.0, 7.0)
	bau.licht(Vector3(19.2, 2.0, 9.9), Color("#ff8a3a"), 2.2, 5.5)
	bau.licht(ClubUmbau.FEUER + Vector3.UP * 1.5, Color("#ff7a2a"), 3.0, 8.0)
	bau.licht(Vector3(23.2, 3.0, 7.6), Color("#ffc470"), 2.4, 7.5)
	# Ohne Glanz, sonst steht unter jeder Lampe eine Sonne im nassen Boden
	for l: Array in [[ClubUmbau.STEHLAMPE + Vector3(-0.4, 1.7, 0), Color("#ffcf8a"), 2.0], [ClubUmbau.ZELT + Vector3(0, 2.0, 1.0), Color("#ffb868"), 2.2]]:
		bau.licht(l[0], l[1], l[2], 5.5).light_specular = 0.15


# --- Türen in der Prügelei --------------------------------------------------------

## Kühlraum und Leergut sind zu, solange sich alle prügeln: Spitzer hat sich eingeschlossen.
func schliesse_ein(an: bool) -> void:
	for t in tore:
		t.queue_free()
	tore.clear()
	if not an:
		return
	for t: Array in [[Vector3(-15, 0, -9), 1.6], [Vector3(-15, 0, 4.6), 1.4]]:
		var k := Bau.koerper(Vector3(0.2, 2.2, t[1]))
		k.position = t[0]
		k.add_child(Bau.klotz(Vector3.ZERO, Vector3(0.12, 2.2, t[1]), Color("#9aa8b0")))
		zone.add_child(k)
		tore.append(k)


## Was auf die Übersichtskarte kommt
## halle: nein, wenn die Halle samt Bühne schon eingezeichnet ist
func zeichne_ein(alles: bool, halle := true) -> void:
	if halle:
		bau.raum("raum.halle", Vector2(-15, -12), Vector2(15, 12), 0.0, 7.0, "tanz")
		if alles:
			bau.raum("raum.buehne", Vector2(-8, -20), Vector2(8, -12), 1.0, 7.0, "platte")
		bau.raum("raum.empore", WEST.position, WEST.end, OBEN, 3.2, "auge")
		bau.raum("raum.empore", SUED.position, SUED.end, OBEN, 3.2)
	if not alles:
		return
	bau.raum("raum.klos", KLOS.position, KLOS.end, 0.0, 3.0, "klo")
	bau.raum("raum.kuehlraum", KUEHL.position, KUEHL.end, 0.0, 3.0, "eis")
	bau.raum("raum.leergut", LEERGUT.position, LEERGUT.end, 0.0, 3.0, "flasche")
	bau.raum("raum.spielecke", SPIEL.position, SPIEL.end, 0.0, 3.5, "kicker")
	bau.raum("raum.gasse", GASSE.position, GASSE.end, 0.0, 0.0, "muell")
	bau.raum("raum.raucherhof", HOF.position, HOF.end, 0.0, 0.0, "kippe")
	for m: Array in [["marke.tanzflaeche", Vector3(0, 0, -3), Vector2(12, 10), "flaeche"], ["marke.discokugel", Vector3(0, 5.4, -3), Vector2.ZERO, "wahrzeichen"], ["marke.theke", Vector3(-11, 0, -3), Vector2(0.7, 10), "theke"],
			["marke.backstage", Vector3(11, 0, -12), Vector2(1.6, 0.3), "ziel"], ["marke.club_eingang", Vector3(-12, 0, 12), Vector2(1.8, 0.3), "start"], ["marke.chill", Vector3(12.8, 0, 8.4), Vector2(3.0, 2.4), "ding"],
			["marke.buffet", Vector3(-9, 0, 7), Vector2(3.0, 0.9), "ding"], ["marke.bierpong", Vector3(-9, 0, -1.4), Vector2(0.9, 2.4), "ding"], ["marke.club_garderobe", Vector3(-13.4, 0, 8.8), Vector2(0.5, 3.0), "ding"],
			["marke.podest", Vector3(9.2, 0, -2), Vector2(1.6, 1.6), "ding"], ["marke.feuertonne", ClubUmbau.FEUER, Vector2(0.6, 0.6), "ding"]]:
		bau.marke(m[0], m[1], m[2], m[3])
	for e: Array in [["entdeckung.lichtpult", Vector3(-13.6, OBEN, -9.0)], ["entdeckung.bier_am_seil", Vector3(-12.6, OBEN, -4.0)], ["entdeckung.garderobier", Vector3(-21, 0, -9.5)],
			["entdeckung.automat", Vector3(-8.7, 0, 17)], ["entdeckung.merch", Vector3(-5, 0, 18.6)], ["entdeckung.klappstuhl", Vector3(16.8, 0, 18.2)], ["entdeckung.wohnung", Vector3(-4, OBEN, 10.8)]]:
		bau.entdeckung(e[0], e[1], 2.2)


## Wände verdecken, was dahinter liegt. So kostet die Halle nichts, solange er im Hof steht, und umgekehrt.
func verdecke(ab_wand := 0) -> void:
	for w in bau.riss.waende.slice(ab_wand):
		var laengs_x := absf(w.bis.x - w.von.x) > absf(w.bis.y - w.von.y)
		var fest: float = w.von.y if laengs_x else w.von.x
		var a: float = w.von.x if laengs_x else w.von.y
		var e: float = w.bis.x if laengs_x else w.bis.y
		var tueren := bau.riss.tueren.filter(func(t: Dictionary) -> bool:
			return t.laengs_x == laengs_x and is_equal_approx(t.hoehe, w.ab) and is_equal_approx(t.ort.y if laengs_x else t.ort.x, fest) and (t.ort.x if laengs_x else t.ort.y) > a and (t.ort.x if laengs_x else t.ort.y) < e)
		tueren.sort_custom(func(p: Dictionary, q: Dictionary) -> bool: return (p.ort.x if laengs_x else p.ort.y) < (q.ort.x if laengs_x else q.ort.y))
		var stelle := a
		for t in tueren + [{"ort": Vector2(e, e), "breite": 0.0}]:
			var m: float = t.ort.x if laengs_x else t.ort.y
			_verdecker(stelle, m - t.breite / 2.0, fest, laengs_x, w.ab, w.ab + w.hoch)
			stelle = m + t.breite / 2.0
	if ab_wand > 0:
		return
	for r: Rect2 in [WEST, SUED]:
		var o := OccluderInstance3D.new()
		var k := BoxOccluder3D.new()
		k.size = Vector3(r.size.x - 0.1, 0.1, r.size.y - 0.1)
		o.occluder = k
		o.position = Vector3(r.get_center().x, OBEN - 0.1, r.get_center().y)
		zone.add_child(o)


## Blendet Räume aus, in die er von hier aus nicht sehen kann. Die Verdecker schaffen das nur im Großen.
func blende(ort: Vector3) -> void:
	var p := Vector2(ort.x, ort.z)
	var halle := Rect2(-15, -12, 30, 24).has_point(p)
	var oben := halle and ort.y > OBEN - 0.5
	# Dicht an der Wand schaut er an der Tür zur Spielecke vorbei
	var an_der_suedwand := halle and p.y > 10.6 and absf(p.x - SPIEL_TUER) > 3.3
	# Vom Eingang aus verdeckt das Flaschenregal die Tür zum Kühlraum
	var am_eingang := halle and p.y > 9.0 and p.x < -9.0
	var drueben := HOF.has_point(p) or KLOS.has_point(p) or GASSE.has_point(p)
	for r: Array in [["kuehl", not oben and not drueben and not am_eingang], ["leergut", not oben and not drueben], ["spiel", not oben and not an_der_suedwand and not HOF.has_point(p)], ["gasse", not halle], ["vorplatz", not halle], ["hofhaus", not halle or p.x > 5.0]]:
		if knoten.has(r[0]):
			knoten[r[0]].visible = r[1]


func _verdecker(a: float, e: float, fest: float, laengs_x: bool, ab: float, bis: float) -> void:
	if e - a < 0.8:
		return
	var o := OccluderInstance3D.new()
	var k := BoxOccluder3D.new()
	k.size = Vector3(e - a, bis - ab - 0.05, 0.1) if laengs_x else Vector3(0.1, bis - ab - 0.05, e - a)
	o.occluder = k
	o.position = Vector3((a + e) / 2.0, (ab + bis) / 2.0, fest) if laengs_x else Vector3(fest, (ab + bis) / 2.0, (a + e) / 2.0)
	zone.add_child(o)
