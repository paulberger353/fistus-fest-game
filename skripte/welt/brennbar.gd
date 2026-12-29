class_name Brennbar
extends Node3D
## Eine Sache, die Glut anzünden kann: glimmt, brennt eine Weile, bleibt schwarz.

## So hoch ist die Leuchtwand vor dem Bühnenvorhang, vom Bühnenboden aus
const LEUCHTWAND := 2.7

enum Lage { KALT, GLIMMT, BRENNT, VERRUSST }

## Vor den Namen im Spielstand, so weiß der nächste Besuch, was schwarz ist
const RUSS := "verrusst:"
const SCHWARZ := Color("#181412")

signal erloschen

var kennung := ""
var groesse := Vector3.ONE
## Umkippbares, das hier brennt, oder null
var ding: Zerstoerbar
var lage := Lage.KALT
## Sekunden in der jetzigen Lage
var zeit := 0.0
var feuer: Feuer
## Die Security ist schon unterwegs
var gerufen := false

var _glutort := Vector3.INF
var _nass := 0.0
var _takt := 0.0


static func am_ding(z: Zerstoerbar) -> Brennbar:
	var b := Brennbar.new()
	b.ding = z
	b.kennung = z.kennung
	b.groesse = z.groesse
	z.brand = b
	return b


static func am_ort(kennung_: String, ort: Vector3, groesse_: Vector3) -> Brennbar:
	var b := Brennbar.new()
	b.kennung = kennung_
	b.position = ort
	b.groesse = groesse_
	return b


func _ready() -> void:
	add_to_group("brennbar")
	if ding:
		global_transform = ding.global_transform.orthonormalized()
	if Spiel.zone and Spiel.zone.hat_kennung_zerstoert(RUSS + kennung):
		lage = Lage.VERRUSST
		schwaerze()


## Liegt der Punkt am oder im Brennbaren?
func beruehrt(p: Vector3, rand := 0.12) -> bool:
	if ding and ding.kaputt:
		# Umgekippt liegt es flach neben seinem alten Platz
		return Vector2(p.x - global_position.x, p.z - global_position.z).length() < groesse.y * 0.7 and p.y < global_position.y + maxf(groesse.x, groesse.z) + rand
	var l := to_local(p) - Vector3.UP * groesse.y / 2.0
	var h := groesse / 2.0 + Vector3.ONE * rand
	return absf(l.x) < h.x and absf(l.y) < h.y and absf(l.z) < h.z


## Glut bleibt darauf liegen. Nach kurzer Zeit brennt es.
func entzuende(ort: Vector3) -> bool:
	if lage != Lage.KALT:
		return false
	lage = Lage.GLIMMT
	zeit = 0.0
	_glutort = ort
	return true


func _physics_process(delta: float) -> void:
	if lage == Lage.KALT or lage == Lage.VERRUSST:
		return
	zeit += delta
	if lage == Lage.GLIMMT:
		if zeit >= Werte.zahl("welt", "feuer.zuendet"):
			_brenne()
		return
	_verletze(delta)
	if zeit >= Werte.zahl("welt", "feuer.dauer"):
		_erlischt()


func _brenne() -> void:
	lage = Lage.BRENNT
	zeit = 0.0
	feuer = Feuer.new()
	# Lange Sachen brennen dort, wo die Glut liegt. Höchstens 2 m breit, das ist der gefährliche Umkreis.
	var l := to_local(_glutort)
	var halb := Vector2(minf(groesse.x / 2.0, 0.85), minf(groesse.z / 2.0, 0.85))
	if ding and ding.kaputt:
		halb = Vector2(0.4, 0.4)
		l = Vector3.ZERO
	feuer.halb = halb
	feuer.hoch = clampf(groesse.y * 0.9, 0.75, 2.2)
	var weit := Vector2(maxf(groesse.x / 2.0 - halb.x, 0.0), maxf(groesse.z / 2.0 - halb.y, 0.0))
	feuer.position = Vector3(clampf(l.x, -weit.x, weit.x), groesse.y * (0.0 if groesse.y > 0.3 else 1.0), clampf(l.z, -weit.y, weit.y))
	# In und auf festen Sachen brennt es oben heraus, sonst verschwänden die Flammen darin
	if groesse.y > 0.5 and groesse.y < 1.8 and minf(groesse.x, groesse.z) > 0.25 and not (ding and ding.kaputt):
		feuer.oben = groesse.y * 0.82
	if kennung == "buehnenvorhang":
		# Unten steht die Leuchtwand davor, erst darüber sieht man ihn brennen
		feuer.oben = LEUCHTWAND
		# Vor den Falten, dahinter sähe man nur einzelne Zungen
		feuer.position.z += 0.45
	add_child(feuer)
	Ton.spiele("feuer_zuendet", feuer.global_position, "einrichtung")
	schwaerze()
	if kennung == "djpult":
		# Mit allem, was darauf liegt
		for p: Node in get_parent().get_children():
			if p is Pult:
				p.verbrenne()
	Ereignisse.schandtat.emit("feuer", feuer.global_position, null)


func _verletze(delta: float) -> void:
	var schaden := Werte.zahl("welt", "feuer.schaden")
	var f := Spiel.fistus
	# Auf der Schlussparty tut nichts mehr weh
	if f and Spiel.szene == null and f.koerper.leben > 0.0 and Spiel.zone.get("party") == null and im_feuer(f.global_position):
		f.koerper.nimm_schaden(schaden * delta, false)
	_takt -= delta
	if _takt > 0.0:
		return
	_takt = 1.0
	if f and im_feuer(f.global_position):
		Ton.stimme(f, "schmerz")
		Ereignisse.wucht.emit(0.0, 0.12)
	for k: Kaempfer in get_tree().get_nodes_in_group("figuren"):
		if not im_feuer(k.global_position):
			continue
		if k.liegt:
			verrusse(k)
			continue
		var t := Treffer.neu(null, "feuer", schaden)
		t.richtung = (k.global_position - feuer.global_position).slide(Vector3.UP).normalized()
		if k.leben <= schaden * k._schadensfaktor(t):
			# Wer so umfällt, zählt für ihn
			t.taeter = Spiel.fistus
			verrusse(k)
		k.nimm_treffer(t)


func im_feuer(ort: Vector3) -> bool:
	if feuer == null:
		return false
	var l := feuer.to_local(ort)
	var weg := Vector2(maxf(absf(l.x) - feuer.halb.x, 0.0), maxf(absf(l.z) - feuer.halb.y, 0.0))
	return weg.length() < Werte.zahl("welt", "feuer.umkreis") and absf(l.y) < 2.4


## Pinkelstrahl darauf, in Sekunden
func begiesse(delta: float) -> void:
	if lage != Lage.BRENNT and lage != Lage.GLIMMT:
		return
	_nass += delta
	if _nass >= Werte.zahl("welt", "feuer.pinkeln_loescht"):
		loesche()


func loesche() -> void:
	if lage == Lage.GLIMMT:
		lage = Lage.KALT
		_nass = 0.0
		return
	if lage != Lage.BRENNT:
		return
	Ton.spiele("feuer_geloescht", feuer.global_position, "einrichtung")
	_erlischt()


func _erlischt() -> void:
	lage = Lage.VERRUSST
	zeit = 0.0
	if feuer:
		feuer.geh_aus()
		feuer = null
	Spiel.stand.merke(Spiel.stand.zerstoert, RUSS + kennung)
	erloschen.emit()


## Alles, was hier steht, wird schwarz und bleibt es.
func schwaerze() -> void:
	if ding:
		if ding.modell():
			_schwaerze(ding.modell())
		return
	for n: Node in get_parent().find_children("*", "GeometryInstance3D", true, false):
		if n is Label3D or not _gehoert_dazu(n):
			continue
		var kasten: AABB = n.global_transform * n.get_aabb()
		if beruehrt(kasten.get_center(), 0.06) and kasten.get_longest_axis_size() < maxf(groesse.x, maxf(groesse.y, groesse.z)) * 1.35 + 0.3:
			_schwaerze(n)


func _gehoert_dazu(n: Node) -> bool:
	var p := n
	while p and p != get_parent():
		if p is CharacterBody3D or p is Vorrat or p is LoseSache or p is Benutzbar or p is Feuer or p is Pult or p is Zerstoerbar and kennung != "unterschriftenliste":
			return false
		p = p.get_parent()
	return true


static func _schwaerze(wurzel: Node) -> void:
	var netze := wurzel.find_children("*", "GeometryInstance3D", true, false)
	if wurzel is GeometryInstance3D:
		netze.append(wurzel)
	for n: Node in netze:
		if n is Label3D:
			n.modulate = SCHWARZ.lightened(0.12)
		elif n.material_override is StandardMaterial3D or n is MeshInstance3D and n.mesh is BoxMesh and n.material_override != null:
			var alt := Bau.ton_von(n.material_override)
			n.material_override = Bau.farbe(Color(SCHWARZ.lerp(alt, 0.08), alt.a), 0.0, 1.0)
		else:
			n.set_instance_shader_parameter("toenung", Color("#2c2623"))


## Eine Figur mit Ruß überziehen
static func verrusse(k: Kaempfer) -> void:
	if k.figur == null or k.has_meta("russ"):
		return
	k.set_meta("russ", true)
	for m: MeshInstance3D in k.figur.skelett.find_children("*", "MeshInstance3D", true, false):
		m.set_instance_shader_parameter("toenung", Color("#4a413c"))
