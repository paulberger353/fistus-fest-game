class_name Aussehen
## Wer welche Teile von Fistus sieht, und wie er je Wahnsinnsstufe aussieht.
## Vorläufige Fassung: eigener Kopf je Stufe, das Hemd wird am vorhandenen Modell verformt und befleckt.

## Nur die Ich-Kamera sieht, was hier liegt: die lange Krawatte vor seinen Augen
const EBENE_ICH := 4
## Sieht jede Kamera außer seiner eigenen, etwa die Klobrille um den Hals
const EBENE_AUSSEN := 2
## Alle Kameras von außen
const AUSSEN := 0xFFFFF & ~EBENE_ICH
## Seine eigene
const INNEN := 0xFFFFF & ~EBENE_AUSSEN

## Kleidungsstück -> Körperstelle, je Stelle trägt er eins
const STELLEN := {"pylon": "kopf", "brautschleier": "kopf", "hut": "kopf", "basecap": "kopf", "fahrradhelm": "kopf", "headset": "kopf",
	"sonnenbrille": "augen", "taucherbrille": "augen", "blumenkette": "hals", "pulli": "hals", "klobrille": "hals",
	"armbinde": "arme", "baendchen": "arme", "schwimmfluegel": "arme"}
const KNOCHEN := {"kopf": "Head", "augen": "Head", "hals": "UpperChest"}
## Höhe des Kopfgelenks an der Figur, für die alles gebaut ist
const KOPFGELENK := 1.57
const FUNDSTUECKE := ["pylon", "brautschleier", "taucherbrille", "klobrille", "schwimmfluegel"]

## Aus dem Merch-Stand im Club: rosa statt Hemd, auf dem Rücken steht der Name
const UDOSHIRT := "udo_shirt"

const HEMD := ["#ddd6cb", "#a8845d", "#b6956f", "#cec7ba"]
const KRAWATTE := "#c21919"
## Je Stufe: Flecken auf dem Hemd, so weit hängt es aus der Hose (links, rechts), Krawatte: Schräge in Grad und gelockert in Metern
const FLECKEN := [3, 12, 28, 45]
const HAENGT := [Vector2(0, 0), Vector2(0.03, 0), Vector2(0.15, 0.02), Vector2(0.19, 0.17)]
const SCHIEF := [0.0, 5.0, 13.0, 24.0]
const LOCKER := [0.0, 0.02, 0.05, 0.10]
const FLECKFARBEN := ["#8f7a35", "#6e4a2c", "#8c2a2a", "#a39a4a"]

static var _netze := {}


static func leeren() -> void:
	_netze.clear()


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
	_baue(koerper, s)
	koerper.set_meta("roh", _netze[0])
	koerper.mesh = _netze[s]
	if UDOSHIRT in kleidung:
		_baue(koerper, s + 10)
		koerper.mesh = _netze[s + 10]
		_haenge_aufdruck(figur)
	figur.set_meta("stufe", s)
	var aussen := EBENE_AUSSEN if eigene else 1
	var krawatte := MeshInstance3D.new()
	krawatte.mesh = _netze[-s]
	krawatte.skin = koerper.skin
	krawatte.layers = aussen
	krawatte.set_meta("aussehen", true)
	figur.skelett.add_child(krawatte)
	krawatte.skeleton = krawatte.get_path_to(figur.skelett)
	Flecken.bereite(figur, true)
	_haenge_an(figur, "kopf_stufe_%d" % s, "Head", 1)
	for teil: String in kleidung:
		trage(figur, teil, aussen if stelle(teil) == "hals" else 1)


## Körpernetz einer Stufe, ab 11 mit Udos Shirt. Die Krawatte liegt unter der negativen Nummer.
static func _baue(koerper: MeshInstance3D, nr: int) -> void:
	if _netze.has(nr):
		return
	if not _netze.has(0):
		# Ohne die Vorbereitung für die Flecken, die kommt am Ende wieder dazu
		_netze[0] = koerper.get_meta("roh", koerper.mesh)
	if nr > 10:
		_baue(koerper, nr - 10)
		_netze[nr] = _faerbe_hemd(_netze[nr - 10])
	else:
		_netze[nr] = _koerpernetz(_netze[0], koerper.skin, nr, false)
		_netze[-nr] = _koerpernetz(_netze[0], koerper.skin, nr, true)


## Rechnet alle Stufen schon im Ladebildschirm aus, eine je Bild. Beim Aufstieg stünde das Spiel sonst eine Viertelsekunde still.
static func baue_vor(figur: Figur) -> void:
	var koerper: MeshInstance3D = figur.skelett.find_children("*", "MeshInstance3D", false, false)[0]
	for nr: int in [1, 2, 3, 4, 11, 12, 13, 14]:
		if not _netze.has(nr):
			_baue(koerper, nr)
			await figur.get_tree().process_frame
		for n: int in [nr, -nr]:
			if _netze.has(n) and Flecken.baue(_netze[n], koerper.skin):
				await figur.get_tree().process_frame


## Hängt ein Kleidungsstück an die Figur, egal an welche. Der Arm läuft bei allem Runden entlang x.
static func trage(figur: Figur, teil: String, ebene := 1) -> void:
	if not STELLEN.has(teil):
		return
	if stelle(teil) != "arme":
		_haenge_an(figur, teil, KNOCHEN[stelle(teil)], ebene).get_parent().set_meta("teil", teil)
		return
	for seite: String in (["Left"] if teil == "armbinde" else ["Left", "Right"]):
		var m := _haenge_an(figur, teil, seite + ("LowerArm" if teil == "baendchen" else "UpperArm"), ebene)
		m.position += Vector3.UP * (0.17 if teil == "baendchen" else 0.12)
		m.get_parent().set_meta("teil", teil)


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
	var b := BoneAttachment3D.new()
	b.bone_name = knochen
	b.set_meta("aussehen", true)
	figur.skelett.add_child(b)
	var m: MeshInstance3D = Sache.hole_netz(teil)
	m.layers = ebene
	b.add_child(m)
	var ruhe := figur.skelett.get_bone_global_rest(figur.skelett.find_bone(knochen))
	# Andere Figuren sind etwas größer oder kleiner gebaut als Fistus
	var mass := figur.skelett.get_bone_global_rest(figur.skelett.find_bone("Head")).origin.y / KOPFGELENK
	m.transform = Transform3D(ruhe.basis.inverse()) if stelle(teil) == "arme" else ruhe.affine_inverse() * Transform3D(Basis.from_scale(Vector3.ONE * mass))
	return m


static func _ist(c: Color, hexwerte: Array) -> bool:
	for h: String in hexwerte:
		var z := Color(h).srgb_to_linear()
		if absf(c.r - z.r) + absf(c.g - z.g) + absf(c.b - z.b) < 0.02:
			return true
	return false


static func _faerbe_hemd(netz: ArrayMesh) -> ArrayMesh:
	var neu := ArrayMesh.new()
	for f in netz.get_surface_count():
		var a := netz.surface_get_arrays(f)
		var farben: PackedColorArray = a[Mesh.ARRAY_COLOR]
		for v in farben.size():
			if _ist(farben[v], HEMD):
				farben[v] = Color("#e84a9a").srgb_to_linear() * (0.75 + 0.35 * farben[v].get_luminance())
		a[Mesh.ARRAY_COLOR] = farben
		neu.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)
		neu.surface_set_material(f, netz.surface_get_material(f))
	return neu


## „UDO" quer über den Rücken
static func _haenge_aufdruck(figur: Figur) -> void:
	var b := BoneAttachment3D.new()
	b.bone_name = "UpperChest"
	b.set_meta("aussehen", true)
	figur.skelett.add_child(b)
	var l := Label3D.new()
	l.text = "UDO"
	l.font = Flaechen.schrift("titel")
	l.font_size = 64
	l.pixel_size = 0.0011
	l.outline_size = 0
	l.modulate = Color("#ffe08a")
	l.double_sided = false
	l.shaded = true
	b.add_child(l)
	var ruhe := figur.skelett.get_bone_global_rest(figur.skelett.find_bone("UpperChest"))
	l.transform = ruhe.affine_inverse() * Transform3D(Basis(Vector3.UP, PI), Vector3(0, 1.36, -0.165))


## Körper ohne Kopf und Krawatte oder nur die Krawatte, je Stufe verformt und befleckt
static func _koerpernetz(vorlage: Mesh, haut: Skin, stufe: int, nur_krawatte: bool) -> ArrayMesh:
	var kopf := -1
	for i in haut.get_bind_count():
		if haut.get_bind_name(i) == &"Head":
			kopf = i
	var neu := ArrayMesh.new()
	for f in vorlage.get_surface_count():
		var a := vorlage.surface_get_arrays(f)
		var orte: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
		var farben: PackedColorArray = a[Mesh.ARRAY_COLOR]
		var knochen: PackedInt32Array = a[Mesh.ARRAY_BONES]
		var gewichte: PackedFloat32Array = a[Mesh.ARRAY_WEIGHTS]
		var je := knochen.size() / orte.size()
		var am_kopf := func(v: int) -> bool:
			for j in je:
				if knochen[v * je + j] == kopf and gewichte[v * je + j] > 0.95:
					return true
			return false
		var reihe := PackedInt32Array()
		var hemd := PackedInt32Array()
		var alt: PackedInt32Array = a[Mesh.ARRAY_INDEX]
		for d in range(0, alt.size(), 3):
			if am_kopf.call(alt[d]) and am_kopf.call(alt[d + 1]) and am_kopf.call(alt[d + 2]):
				continue
			if _ist(farben[alt[d]], [KRAWATTE]) != nur_krawatte:
				continue
			for j in 3:
				reihe.append(alt[d + j])
			if _ist(farben[alt[d]], HEMD) and absf(orte[alt[d]].x) < 0.2:
				hemd.append(d)
		if reihe.is_empty():
			continue
		for v in orte.size():
			if _ist(farben[v], [KRAWATTE]):
				orte[v] = _lockere(orte[v], stufe)
			elif _ist(farben[v], HEMD) and orte[v].y < 1.0 and absf(orte[v].x) < 0.25:
				orte[v] = _haenge_heraus(orte[v], stufe)
		a[Mesh.ARRAY_VERTEX] = orte
		a[Mesh.ARRAY_INDEX] = reihe
		a[Mesh.ARRAY_TANGENT] = null
		if not hemd.is_empty() and not nur_krawatte:
			_beflecke(a, alt, hemd, FLECKEN[stufe - 1])
		neu.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)
		neu.surface_set_material(neu.get_surface_count() - 1, vorlage.surface_get_material(f))
	return neu


static func _lockere(o: Vector3, stufe: int) -> Vector3:
	var knoten := Vector3(0, 1.44, o.z)
	var weg := (o - knoten).rotated(Vector3.BACK, deg_to_rad(SCHIEF[stufe - 1]))
	return knoten + weg + Vector3(0.0, -LOCKER[stufe - 1], 0.004 * stufe)


static func _haenge_heraus(o: Vector3, stufe: int) -> Vector3:
	var weit: Vector2 = HAENGT[stufe - 1]
	var tief := lerpf(weit.x, weit.y, smoothstep(-0.08, 0.08, o.x))
	# Knapp über dem Gürtel bauscht es nur nach außen, damit es über ihn fällt
	return Vector3(o.x * (1.0 + tief), o.y - (tief if o.y < 0.93 else 0.0), o.z * (1.0 + tief * 1.6))


## Kleine Sechsecke knapp über dem Stoff, jeder Fleck bewegt sich mit seiner Stelle.
static func _beflecke(a: Array, alt: PackedInt32Array, hemd: PackedInt32Array, zahl: int) -> void:
	var zufall := RandomNumberGenerator.new()
	zufall.seed = 77
	var orte: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
	var normalen: PackedVector3Array = a[Mesh.ARRAY_NORMAL]
	var farben: PackedColorArray = a[Mesh.ARRAY_COLOR]
	var knochen: PackedInt32Array = a[Mesh.ARRAY_BONES]
	var gewichte: PackedFloat32Array = a[Mesh.ARRAY_WEIGHTS]
	var reihe: PackedInt32Array = a[Mesh.ARRAY_INDEX]
	var licht: PackedVector2Array = a[Mesh.ARRAY_TEX_UV] if a[Mesh.ARRAY_TEX_UV] else PackedVector2Array()
	var mit_licht := not licht.is_empty()
	var je := knochen.size() / orte.size()
	var summe := PackedFloat32Array()
	var gesamt := 0.0
	for d in hemd:
		gesamt += (orte[alt[d + 1]] - orte[alt[d]]).cross(orte[alt[d + 2]] - orte[alt[d]]).length()
		summe.append(gesamt)
	for i in zahl:
		var d := hemd[mini(summe.bsearch(zufall.randf() * gesamt), hemd.size() - 1)]
		var p := [orte[alt[d]], orte[alt[d + 1]], orte[alt[d + 2]]]
		var u := sqrt(zufall.randf())
		var w := zufall.randf()
		var mitte: Vector3 = p[0] * (1.0 - u) + p[1] * (u * (1.0 - w)) + p[2] * (u * w)
		var n := normalen[alt[d]]
		var q := n.cross(Vector3.UP if absf(n.y) < 0.9 else Vector3.RIGHT).normalized()
		var r := n.cross(q)
		var farbe := Color(FLECKFARBEN[zufall.randi() % FLECKFARBEN.size()]).srgb_to_linear()
		var gross := zufall.randf_range(0.010, 0.026)
		var erster := orte.size()
		for e in 6:
			var winkel := e * PI / 3.0
			orte.append(mitte + n * 0.004 + (q * cos(winkel) + r * sin(winkel)) * gross * zufall.randf_range(0.65, 1.2))
			normalen.append(n)
			farben.append(farbe)
			if mit_licht:
				licht.append(licht[alt[d]])
			for j in je:
				knochen.append(knochen[alt[d] * je + j])
				gewichte.append(gewichte[alt[d] * je + j])
		for e in range(1, 5):
			# Beide Seiten, die Laufrichtung hängt von der Fläche ab
			reihe.append_array([erster, erster + e, erster + e + 1, erster, erster + e + 1, erster + e])
	a[Mesh.ARRAY_VERTEX] = orte
	a[Mesh.ARRAY_NORMAL] = normalen
	a[Mesh.ARRAY_COLOR] = farben
	a[Mesh.ARRAY_BONES] = knochen
	a[Mesh.ARRAY_WEIGHTS] = gewichte
	if mit_licht:
		a[Mesh.ARRAY_TEX_UV] = licht
	a[Mesh.ARRAY_INDEX] = reihe
