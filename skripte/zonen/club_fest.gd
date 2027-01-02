class_name ClubFest
extends Node3D
## Schlussparty: Auch neben der Tanzfläche wird gefeiert, an Bar, Bierpong, Buffet, Chill-Ecke, auf der Empore, auf den
## Klos und im Raucherhof. Wer getroffen wird, fliegt um, steht lachend wieder auf
## und feiert weiter. Schaden nimmt niemand.

## Modelle, die in der dichten Menge nicht vorkommen
const LEUTE := ["gast_02", "gast_04", "gast_07", "gast_10", "gast_11", "gast_12", "gast_13", "gast_14", "gast_18", "gast_20", "gast_21", "gast_24"]
## Zweite, kleinere Menge: Westhalle, Südhalle mit Bar-Ende, Osthalle. Die Rechtecke lassen die Wege an den Wänden frei.
const RAND: Array[Rect2] = [Rect2(-8.4, -8.6, 1.3, 5.4), Rect2(1.4, 6.0, 5.4, 2.4), Rect2(7.6, -8.6, 1.7, 5.0)]
const RANDLEUTE := 30
## Sie klebt noch immer. Ort, Blick und wo die linke Hand festsitzt, wie in Zone 2
const GRETA := [Vector3(-10.16, 0, 1.4), Vector3(-4, 0, 2.6), Vector3(-10.6, 1.13, 1.12)]
## Der Bärtige hat vom Ende nichts mitbekommen
const SCHLAEFER := {"baertiger": Vector3(13.55, 0, 8.85)}
## So nah an Fistus weicht die Menge aus, in Metern
const PLATZ := 0.85
## Weiter weg bewegt sich niemand, das sieht keiner
const SICHT := 20.0
## Ort, Blick, Haltung, was er in der Hand hat. Ein Modellname vorn heißt: genau der.
const GRUPPEN := {
	"bar": [[Vector3(-9.9, 0, -6.6), Vector3(-9.6, 0, -5.6), "plaudern", "becher"], [Vector3(-9.7, 0, -5.5), Vector3(-9.9, 0, -6.6), "jubeln", ""], [Vector3(-9.85, 0, -3.9), Vector3(-11, 0, -3.7), "plaudern", "flasche_gruen"],
		[Vector3(-9.8, 0, 0.5), Vector3(-9.0, 0, 1.4), "groelen", "becher"], [Vector3(-8.9, 0, 1.5), Vector3(-9.8, 0, 0.5), "plaudern", "becher"], ["security_4", Vector3(-12.5, 0, -4.4), Vector3(-10, 0, -4.4), "winken", ""]],
	"bierpong": [[Vector3(-9.35, 0, -3.15), Vector3(-9, 0, 0), "jubeln", ""], [Vector3(-8.4, 0, -0.9), Vector3(-9, 0, -1.4), "tanzen_1", ""]],
	"buffet": [[Vector3(-9.7, 0, 5.75), Vector3(-9.5, 0, 7), "plaudern", "becher"], [Vector3(-8.3, 0, 5.8), Vector3(-9.4, 0, 5.8), "jubeln", "becher"], ["security_9", Vector3(-6.6, 0, 6.2), Vector3(-7.4, 0, 5.2), "tanzen_1", ""], [Vector3(-7.6, 0, 4.9), Vector3(-6.7, 0, 6.0), "tanzen_1", ""]],
	"eingang": [[Vector3(-10.6, 0, 9.2), Vector3(-9.7, 0, 9.9), "plaudern", "flasche_braun"], [Vector3(-9.6, 0, 10.0), Vector3(-10.6, 0, 9.2), "groelen", ""]],
	"tische": [[Vector3(-1.2, 0, 5.4), Vector3(-1.5, 0, 4.4), "jubeln", "becher"], [Vector3(1.0, 0, 5.2), Vector3(1.5, 0, 4.4), "plaudern", "becher"], [Vector3(3.8, 0, 5.2), Vector3(4.5, 0, 4.4), "groelen", "becher"]],
	"chill": [[Vector3(9.8, 0, 6.6), Vector3(9, 0, 6), "plaudern", "becher"], [Vector3(8.3, 0, 5.5), Vector3(9, 0, 6), "jubeln", "becher"], ["security_7", Vector3(10.6, 0, 9.6), Vector3(9.4, 0, 9.4), "tanzen_1", ""], [Vector3(9.3, 0, 9.3), Vector3(10.6, 0, 9.6), "tanzen_1", ""]],
	"ost": [[Vector3(10.6, 0, -7.2), Vector3(11.4, 0, -6.4), "tanzen_1", ""], [Vector3(11.7, 0, -6.3), Vector3(10.6, 0, -7.2), "jubeln", "flasche_gruen"], [Vector3(13.6, 0, 1.7), Vector3(12.6, 0, 1.4), "plaudern", "becher"]],
	"empore": [[Vector3(-12.85, 3.7, 1.0), Vector3(0, 0, -3), "jubeln", ""], [Vector3(-12.85, 3.7, -2.0), Vector3(0, 0, -3), "groelen", "becher"], [Vector3(2.0, 3.7, 9.45), Vector3(0, 0, -3), "jubeln", "becher"], [Vector3(6.6, 3.7, 9.45), Vector3(0, 0, -3), "winken", ""]],
	"spiel": [[Vector3(-5.45, 0, 15.25), Vector3(-5.2, 0, 16), "jubeln", ""], [Vector3(-4.5, 0, 16.75), Vector3(-5, 0, 16), "groelen", ""], [Vector3(-8.4, 0, 16.4), Vector3(-9.4, 0, 17), "tanzen_1", ""]],
	"klos": [[Vector3(6.4, 0, 13.6), Vector3(7.4, 0, 14.2), "plaudern", "becher"], [Vector3(7.5, 0, 14.4), Vector3(6.4, 0, 13.6), "groelen", ""]],
	"hof": [[Vector3(24.55, 0, 0.9), Vector3(23.2, 0, 0.6), "tanzen_1", ""], [Vector3(22.0, 0, 1.4), Vector3(23.2, 0, 0.6), "jubeln", "flasche_gruen"], [Vector3(23.4, 0, -0.9), Vector3(23.2, 0, 0.6), "groelen", "becher"], [Vector3(20.65, 0, 7.2), Vector3(21.4, 0, 7.2), "sitzen_reden", ""],
		[Vector3(22.15, 0, 7.9), Vector3(21.4, 0, 7.9), "sitzen_reden", ""], ["security_2", Vector3(18.0, 0, -0.9), Vector3(20, 0, 0), "tanzen_1", ""], [Vector3(23.9, 0, -5.5), Vector3(24.9, 0, -5.4), "plaudern", "becher"], [Vector3(25.0, 0, -5.4), Vector3(23.9, 0, -5.5), "jubeln", ""]]}

var zone: Zone
var raum: ClubRaum
## Gruppenname -> Figuren
var leute := {}
var rand: Menge
var polonaise: Polonaise
var greta: Figur
var schlaefer: Array[Figur] = []
var _alle: Array[Figur] = []
var _in_hand := {}
## Figur -> ihre treffbare Hülle
var _huellen := {}
var _bis := 1.0
var _z := RandomNumberGenerator.new()


static func neu(zone_: Zone, raum_: ClubRaum) -> ClubFest:
	var f := ClubFest.new()
	f.zone = zone_
	f.raum = raum_
	f._z.seed = 23
	return f


func _ready() -> void:
	raum.oeffne()
	rand = Menge.neu(RANDLEUTE, RAND, Vector3(0, 0, -5), zone.menge)
	rand.verdeckt = ClubAnbauten.hinter_wand
	add_child(rand)
	add_child(Mengenschlag.neu([rand, zone.menge] as Array[Menge]))
	_deckt_tische()
	polonaise = Polonaise.neu()
	add_child(polonaise)
	_stelle_greta()
	_lege_schlafen()
	for g: String in GRUPPEN:
		leute[g] = []
		for p: Array in GRUPPEN[g]:
			var fest: bool = p[0] is String
			var modell: String = p[0] if fest else _wer_passt(p[0])
			var hemd: Color = Color.WHITE if fest else Gast.HEMDEN[(_alle.size() * 5 + _alle.size() / LEUTE.size()) % Gast.HEMDEN.size()]
			leute[g].append(_stelle(modell, hemd, p.slice(1) if fest else p))


## Getränke, Essen und Joints rund um die Tanzfläche. Heute klaut hier keiner, es ist alles umsonst.
func _deckt_tische() -> void:
	for o: Vector3 in [Vector3(-1.9, 0, -4.6), Vector3(-1.9, 0, -1.2), Vector3(-9.0, 0, -7.6)]:
		zone.bierkasten(o, "party", 4)
	var tisch := Vector3(1.8, 0, -4.6)
	zone.bau.stehtisch("partytisch", tisch)
	var v := Vorrat.neu("party", tisch + Vector3.UP * 1.1, false)
	v.platz(["pizza", "doener"], Vector3(-0.17, 0, 0.1)).platz(["joint"], Vector3(0.16, 0, 0.12)).platz(["schnaps"], Vector3(0.12, 0, -0.14)).platz(["bratwurst", "pommes"], Vector3(-0.1, 0, -0.17))
	add_child(v)


func _stelle_greta() -> void:
	greta = Figur.spielfigur("greta")
	var tot: bool = "runa" in Spiel.stand.tot
	var weg: Vector3 = GRETA[1] - GRETA[0]
	greta.position = GRETA[0]
	greta.rotation.y = atan2(-weg.x, -weg.z)
	greta.scale = Vector3.ONE * float(Gast.EIGENE.runa[1]) / 1.8
	greta.grundhaltung = "kleben_haengen" if tot else "kleben_feiern"
	add_child(greta)
	var arm := Klebearm.new()
	arm.ziele["Left"] = GRETA[2]
	arm.finger["Left"] = Vector3(-0.8, -0.15, -0.6)
	greta.skelett.add_child(arm)
	if tot:
		greta.mimik.ruhe = "weg"
		Aussehen.haenge_an_kopf(greta, "partyhut")
	else:
		if "runa" in Spiel.stand.verletzt:
			Aussehen.haenge_an_kopf(greta, "verband")
		greta.in_hand(Greta.baue_megafon())
	# Umfallen kann sie nicht, dafür klebt sie zu gut
	Einstecker.mit_mund(greta, "runa", "", Einstecker.Art.SCHLAFF if tot else Einstecker.Art.SITZT)


func _lege_schlafen() -> void:
	for m: String in SCHLAEFER:
		var f := Figur.spielfigur(m)
		f.position = SCHLAEFER[m]
		f.rotation.y = PI / 2.0
		f.grundhaltung = "sitzen"
		f.mimik.ruhe = "weg"
		add_child(f)
		(f.get_child(0) as Node3D).position += Baertiger.VOR
		Einstecker.mit_mund(f, "mann_hell", "statist.geschlagen_schlaf", Einstecker.Art.SITZT)
		schlaefer.append(f)


## Das Modell, dessen nächster Doppelgänger am weitesten weg steht
func _wer_passt(ort: Vector3) -> String:
	var bester := ""
	var weit := -1.0
	for m: String in LEUTE:
		var nah := 99.0
		for f in _alle:
			if f.get_meta("modell") == m:
				nah = minf(nah, f.position.distance_to(ort))
		if nah > weit:
			weit = nah
			bester = m
	return bester


func _stelle(modell: String, hemd: Color, p: Array) -> Figur:
	var f := Figur.spielfigur(modell, hemd)
	var gross: float = float(Gast.MODELLE[modell][0]) / 1.8 if Gast.MODELLE.has(modell) else Werte.zahl("figuren", "security_groesse." + modell)
	var ort: Vector3 = p[0]
	var weg: Vector3 = p[1] - ort
	f.set_meta("modell", modell)
	f.position = ort
	f.rotation.y = atan2(-weg.x, -weg.z)
	f.scale = Vector3.ONE * gross
	f.grundhaltung = p[2]
	add_child(f)
	if not p[3].is_empty():
		f.in_hand(Sache.hole_netz(p[3]))
		_in_hand[f] = true
	var k := Bau.koerper(Vector3(0.45, 1.8, 0.45))
	k.position = ort
	add_child(k)
	var sitzt := "sitzen" in f.grundhaltung
	var e := Einstecker.mit_mund(f, Gast.MODELLE[modell][1] if Gast.MODELLE.has(modell) else "mann_tief", "party.getroffen", Einstecker.Art.SITZT if sitzt else Einstecker.Art.FEIERT)
	e.fest = k
	_huellen[f] = e
	_alle.append(f)
	return f


func _process(delta: float) -> void:
	var sicht := get_viewport().get_camera_3d()
	if sicht == null:
		return
	var auge := sicht.global_position
	raum.anbauten.blende(auge)
	for f in _alle:
		if f.global_position.distance_to(auge) < SICHT and not _huellen[f].beschaeftigt():
			f.laufe(0.0)
	for f: Figur in schlaefer + ([greta] as Array[Figur]):
		if is_instance_valid(f) and f.global_position.distance_to(auge) < SICHT:
			f.laufe(0.0)
	if Spiel.fistus:
		for m: Menge in [zone.menge, rand]:
			m.mach_platz([Spiel.fistus.global_position], PLATZ)
	_bis -= delta
	if _bis <= 0.0:
		_bis = _z.randf_range(0.4, 1.0)
		_unternimm_etwas(auge)


## Ein echter Gast steht jetzt hier, dafür geht die nächste Kulissenfigur
func nimm_weg(ort: Vector3, weite := 2.6) -> void:
	var bester: Figur
	for f in _alle:
		if f.global_position.distance_to(ort) < weite and (bester == null or f.global_position.distance_to(ort) < bester.global_position.distance_to(ort)):
			bester = f
	if bester:
		_entferne(bester)


func _entferne(f: Figur) -> void:
	var e: Einstecker = _huellen[f]
	_huellen.erase(f)
	_alle.erase(f)
	_in_hand.erase(f)
	if is_instance_valid(e) and is_instance_valid(e.fest):
		e.fest.queue_free()
	f.queue_free()


## Die Getränke bleiben stehen, alles andere geht: Aus der Kulisse ist ein echter Club geworden
func raeume_ab() -> void:
	for f: Figur in _alle.duplicate():
		_entferne(f)
	for f: Figur in schlaefer + ([greta] as Array[Figur]):
		f.queue_free()
	schlaefer.clear()
	for k in get_children():
		if k is Vorrat:
			k.reparent(zone)
	queue_free()


func _unternimm_etwas(auge: Vector3) -> void:
	var nah := _alle.filter(func(f: Figur) -> bool: return f.global_position.distance_to(auge) < SICHT and not "sitzen" in f.grundhaltung and not _huellen[f].beschaeftigt())
	if nah.is_empty():
		return
	var f: Figur = nah[_z.randi() % nah.size()]
	if _in_hand.has(f):
		f.spiele(["trinken", "zuprosten"][_z.randi() % 2], 1.9)
	else:
		f.spiele(["groelen", "auslachen", "jubeln"][_z.randi() % 3], 1.8)
