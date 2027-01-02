class_name Aussehen
## Wer welche Teile von Fistus sieht, und wie er je Wahnsinnsstufe aussieht.
## Körper und Krawatte jeder Stufe liegen fertig in modelle/fistus_stufen.glb, mit Flecken, heraushängendem Hemd und
## nassem Fleck. Hier wird nur ausgewählt, so steht das Spiel beim Aufstieg nicht still. Die Köpfe kommen aus rausch.glb.

## Nur die Ich-Kamera sieht, was hier liegt: die lange Krawatte vor seinen Augen
const EBENE_ICH := 4
## Sieht jede Kamera außer seiner eigenen, etwa die Klobrille um den Hals
const EBENE_AUSSEN := 2
## Alle Kameras von außen
const AUSSEN := 0xFFFFF & ~EBENE_ICH
## Seine eigene
const INNEN := 0xFFFFF & ~EBENE_AUSSEN

## Kleidungsstück -> Körperstelle, je Stelle trägt er eins
const STELLEN := {"pylon": "kopf", "brautschleier": "kopf", "hut": "kopf", "basecap": "kopf", "fahrradhelm": "kopf", "headset": "kopf", "peruecke": "kopf",
	"sonnenbrille": "augen", "taucherbrille": "augen", "blumenkette": "hals", "pulli": "hals", "klobrille": "hals",
	"armbinde": "arme", "baendchen": "arme", "schwimmfluegel": "arme"}
const KNOCHEN := {"kopf": "Head", "augen": "Head", "hals": "UpperChest"}
## Höhe des Kopfgelenks an der Figur, für die alles gebaut ist
const KOPFGELENK := 1.57
const FUNDSTUECKE := ["pylon", "brautschleier", "taucherbrille", "klobrille", "schwimmfluegel"]

## Aus dem Merch-Stand im Club: rosa statt Hemd, auf dem Rücken steht der Name
const UDOSHIRT := "udo_shirt"

const HEMD := "#ddd6cb"
const UDOROSA := "#e84a9a"
## Um diesen Punkt im Kopf rutscht die Perücke
const KOPFMITTE := Vector3(0, 1.78, -0.02)
## Je Stufe: Schräge der Krawatte in Grad und gelockert in Metern, wie in quellen/fistus_koerper.py
const SCHIEF := [0.0, 5.0, 13.0, 24.0]
const LOCKER := [0.0, 0.02, 0.05, 0.10]

## Körper unter 1 bis 4, mit Udos Shirt unter 11 bis 14, Krawatten unter -1 bis -4, in Unterwäsche unter 21 und 22
static var _netze := {}
static var _haut: Skin


static func leeren() -> void:
	_netze.clear()
	_haut = null


static func stelle(teil: String) -> String:
	return STELLEN.get(teil, "")


## Zieht der Figur Kopf, Hemd und Kleidung an. stufe 0 bis 4, unter 0 gilt die aktuelle.
## eigene: Nur bei der Spielfigur sind Krawatte und Klobrille für seine eigene Kamera unsichtbar.
static func wende_an(figur: Figur, stufe := -1, kleidung: Array = Spiel.stand.kleidung, eigene := false) -> void:
	var s := clampi(stufe if stufe >= 0 else Spiel.koerper.stufe(), 1, 4)
	for k: Node in figur.skelett.get_children():
		if k.has_meta("aussehen"):
			k.free()
	var koerper: MeshInstance3D = figur.skelett.find_children("*", "MeshInstance3D", false, false)[0]
	var waesche: bool = figur.get_meta("waesche", false)
	var nr := (21 if s < 3 else 22) if waesche else s + 10 if UDOSHIRT in kleidung else s
	koerper.mesh = _hole(nr)
	koerper.skin = _haut
	Materialien.anwenden(koerper)
	if nr > 10 and nr < 20:
		haenge_aufdruck(figur.skelett)
	figur.set_meta("stufe", s)
	var aussen := EBENE_AUSSEN if eigene else 1
	if not waesche:
		var krawatte := MeshInstance3D.new()
		krawatte.mesh = _hole(-s)
		krawatte.skin = _haut
		krawatte.layers = aussen
		krawatte.set_meta("aussehen", true)
		figur.skelett.add_child(krawatte)
		krawatte.skeleton = krawatte.get_path_to(figur.skelett)
		Materialien.anwenden(krawatte)
	_haenge_an(figur, "kopf_stufe_%d" % s, "Head", 1)
	for teil: String in kleidung:
		trage(figur, teil, aussen if stelle(teil) == "hals" else 1)


## In Unterwäsche oder wieder angezogen: weißes Unterhemd, karierte Boxershorts, Socken und Schuhe, ohne Krawatte.
## Gilt, bis es wieder abgeschaltet wird, auch über einen Stufenwechsel hinweg.
static func unterwaesche(figur: Figur, an: bool, kleidung: Array = Spiel.stand.kleidung, eigene := false) -> void:
	figur.set_meta("waesche", an)
	wende_an(figur, figur.get_meta("stufe", -1), kleidung, eigene)


static func _hole(nr: int) -> ArrayMesh:
	if not _netze.has(nr):
		if nr > 20:
			_lade("fistus_waesche", {"waesche_": 20})
		elif nr > 10:
			_netze[nr] = faerbe_hemd(_hole(nr - 10))
		else:
			_lade("fistus_stufen", {"koerper_": 0, "krawatte_": 0})
	return _netze[nr]


static func _lade(datei: String, namen: Dictionary) -> void:
	var szene: Node = load("res://modelle/%s.glb" % datei).instantiate()
	for m: MeshInstance3D in szene.find_children("*", "MeshInstance3D", true, false):
		for anfang: String in namen:
			if String(m.name).begins_with(anfang):
				var nr := String(m.name).trim_prefix(anfang).to_int() + int(namen[anfang])
				_netze[-nr if anfang == "krawatte_" else nr] = m.mesh
				_haut = m.skin
	szene.free()


## Holt alles schon im Ladebildschirm, Udos Shirt eine Stufe je Bild
static func baue_vor(figur: Figur) -> void:
	for nr: int in [1, 11, 12, 13, 14, 21]:
		if not _netze.has(nr):
			_hole(nr)
			await figur.get_tree().process_frame


## Hängt ein Kleidungsstück an die Figur, egal an welche. Der Arm läuft bei allem Runden entlang x.
static func trage(figur: Figur, teil: String, ebene := 1) -> void:
	trage_an(figur.skelett, teil, ebene)


## Dasselbe für jedes Skelett mit denselben Knochen. Gibt die angehängten Knoten zurück.
static func trage_an(skelett: Skeleton3D, teil: String, ebene := 1) -> Array[Node]:
	var neu: Array[Node] = []
	if not STELLEN.has(teil):
		return neu
	if stelle(teil) != "arme":
		neu.append(haenge_an_skelett(skelett, teil, KNOCHEN[stelle(teil)], ebene).get_parent())
	else:
		for seite: String in (["Left"] if teil == "armbinde" else ["Left", "Right"]):
			var m := haenge_an_skelett(skelett, teil, seite + ("LowerArm" if teil == "baendchen" else "UpperArm"), ebene)
			m.position += Vector3.UP * (0.17 if teil == "baendchen" else 0.12)
			neu.append(m.get_parent())
	for k in neu:
		k.set_meta("teil", teil)
	return neu


## Nimmt einer Figur ein Teil wieder ab
static func nimm_ab(figur: Figur, teil: String) -> void:
	for k: Node in figur.skelett.get_children():
		if k.get_meta("teil", "") == teil:
			k.free()


## Zieht Fistus ein Teil an. Was an dieser Stelle saß, wird zurückgegeben, leer heißt: da war nichts.
static func ziehe_an(teil: String) -> String:
	var alt := ""
	for k: String in Spiel.stand.kleidung.duplicate():
		if stelle(k) == stelle(teil):
			alt = k
			Spiel.stand.kleidung.erase(k)
	Spiel.stand.kleidung.append(teil)
	return alt


## Der Joint im Mundwinkel, in Szenen immer
static func joint(figur: Figur, an: bool) -> void:
	for k: Node in figur.skelett.get_children():
		if k.has_meta("joint"):
			k.free()
	if an:
		_haenge_an(figur, "joint_mund", "Head", 1).get_parent().set_meta("joint", true)


## Partyhütchen oder Verband, passt auf jeden Kopf
static func haenge_an_kopf(figur: Figur, teil: String) -> void:
	_haenge_an(figur, teil, "Head", 1).get_parent().set_meta("teil", teil)


## Tauscht den Kopf einer anderen Figur. Zurück: den Knoten freigeben und figur.kopfgroesse(1.0).
static func setze_kopf(figur: Figur, teil: String) -> Node3D:
	figur.kopfgroesse(0.001)
	return _haenge_an(figur, teil, "Neck", 1).get_parent()


## Die Modelle sind an der stehenden Figur gebaut, der Schwimmflügel um den Ursprung mit dem Arm entlang x.
static func _haenge_an(figur: Figur, teil: String, knochen: String, ebene: int) -> Node3D:
	return haenge_an_skelett(figur.skelett, teil, knochen, ebene)


static func haenge_an_skelett(skelett: Skeleton3D, teil: String, knochen: String, ebene := 1) -> Node3D:
	var b := BoneAttachment3D.new()
	b.bone_name = knochen
	b.set_meta("aussehen", true)
	skelett.add_child(b)
	var m: MeshInstance3D = Sache.hole_netz(teil)
	m.layers = ebene
	b.add_child(m)
	var ruhe := skelett.get_bone_global_rest(skelett.find_bone(knochen))
	# Andere Figuren sind etwas größer oder kleiner gebaut als Fistus
	var mass := skelett.get_bone_global_rest(skelett.find_bone("Head")).origin.y / KOPFGELENK
	m.transform = Transform3D(ruhe.basis.inverse()) if stelle(teil) == "arme" else ruhe.affine_inverse() * Transform3D(Basis.from_scale(Vector3.ONE * mass))
	return m


## Dasselbe Netz mit Udos Rosa statt der Hemdfarbe
static func faerbe_hemd(netz: ArrayMesh) -> ArrayMesh:
	var neu := ArrayMesh.new()
	var hemd := Color(HEMD).srgb_to_linear()
	var rosa := Color(UDOROSA).srgb_to_linear() * (0.75 + 0.35 * hemd.get_luminance())
	for f in netz.get_surface_count():
		var a := netz.surface_get_arrays(f)
		var farben: PackedColorArray = a[Mesh.ARRAY_COLOR]
		for v in farben.size():
			var c := farben[v]
			if absf(c.r - hemd.r) + absf(c.g - hemd.g) + absf(c.b - hemd.b) < 0.02:
				# Im Alpha steht die eingebackene Helligkeit
				farben[v] = Color(rosa, c.a)
		a[Mesh.ARRAY_COLOR] = farben
		neu.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)
		neu.surface_set_material(f, netz.surface_get_material(f))
	return neu


## „UDO" quer über den Rücken
static func haenge_aufdruck(skelett: Skeleton3D) -> Node:
	var b := BoneAttachment3D.new()
	b.bone_name = "UpperChest"
	b.set_meta("aussehen", true)
	skelett.add_child(b)
	var ruhe := skelett.get_bone_global_rest(skelett.find_bone("UpperChest"))
	var l := schriftzug("UDO", "titel", 64, 0.0011, Color("#ffe08a"))
	b.add_child(l)
	l.transform = ruhe.affine_inverse() * Transform3D(Basis(Vector3.UP, PI), Vector3(0, 1.36, -0.165))
	# Das Shirt aus der Durchreiche hat er selbst unterschrieben
	if Spiel.stand and Spiel.stand.merker.get("double_signiert", false):
		var name_ := schriftzug("Udo", "schwung", 64, 0.0009, Color("#1a1a22"))
		b.add_child(name_)
		name_.transform = ruhe.affine_inverse() * Transform3D(Basis(Vector3.UP, PI) * Basis(Vector3.BACK, 0.16), Vector3(-0.03, 1.27, -0.166))
	return b


static func schriftzug(text: String, schrift: String, gross: int, pixel: float, ton: Color) -> Label3D:
	var l := Label3D.new()
	l.text = text
	l.font = Flaechen.schrift(schrift)
	l.font_size = gross
	l.pixel_size = pixel
	l.outline_size = 0
	l.modulate = ton
	l.double_sided = false
	l.shaded = true
	return l


## Kippt die Perücke um so viel Grad zur Seite, dabei rutscht sie übers Ohr
static func kippe_peruecke(skelett: Skeleton3D, grad: float) -> void:
	for k: Node in skelett.get_children():
		if k.get_meta("teil", "") != "peruecke":
			continue
		var m: Node3D = k.get_child(0)
		if not m.has_meta("sitz"):
			m.set_meta("sitz", m.transform)
		var schief := Basis(Vector3.BACK, deg_to_rad(grad))
		m.transform = m.get_meta("sitz") * Transform3D(schief, KOPFMITTE - schief * KOPFMITTE + Vector3(-0.0012, -0.0006, 0) * grad)


## So sitzt ein Punkt der ordentlich gebundenen Krawatte in dieser Stufe
static func _lockere(o: Vector3, stufe: int) -> Vector3:
	var knoten := Vector3(0, 1.44, o.z)
	var weg := (o - knoten).rotated(Vector3.BACK, deg_to_rad(SCHIEF[stufe - 1]))
	return knoten + weg + Vector3(0.0, -LOCKER[stufe - 1], 0.004 * stufe)
