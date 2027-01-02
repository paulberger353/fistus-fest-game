extends RefCounted
## Niemand steht in einem Möbel: weder die dichte Menge noch einzelne Gäste, vorher, in der Prügelei, beim Boss, auf der Party und danach.
## Gemessen wird am sichtbaren Netz: Zwischen Knie und Brust darf mitten in einer stehenden Figur nichts sein.

const STARTS := 20
const UNTEN := 0.42
const OBEN := 1.25

var lauf: SceneTree
var _dreiecke := {}
## Was zuletzt getroffen wurde, für die Meldung
var _worin := ""


func test_vorplatz() -> void:
	var z := await Zonenlauf.neu(lauf, 1)
	await _pruefe(z, "Vorplatz, Anfang")
	z.starte_boss("tuersteher", 1)
	await Arena.warte(lauf, 1.0)
	await _pruefe(z, "Vorplatz, Kampf")
	_besiege([z.kante, z.strich])
	await Arena.warte(lauf, 2.0)
	lauf.pruefe(z.lage == z.Lage.OFFEN, "Die Türsteher sind besiegt")
	await _pruefe(z, "Vorplatz, danach")
	await Zonenlauf.weg(z, lauf)


func test_club() -> void:
	var z := await Zonenlauf.neu(lauf, 2)
	await _pruefe(z, "Club, Anfang")
	await Zonenlauf.pruegelei(z, lauf)
	await Arena.warte(lauf, 3.0)
	await _pruefe(z, "Club, Prügelei")
	await Zonenlauf.weg(z, lauf)


func test_club_boss() -> void:
	var z := await Zonenlauf.neu(lauf, 2)
	z.starte_boss("broesel", 1)
	await Zonenlauf.szene_vorbei(lauf)
	await Arena.warte(lauf, 3.0)
	await _pruefe(z, "Club, Albrecht")
	_besiege([z.broesel])
	await Zonenlauf.szene_vorbei(lauf)
	await Arena.warte(lauf, 2.0)
	lauf.pruefe(z.broesel.liegt, "Albrecht ist besiegt")
	await _pruefe(z, "Club, danach")
	await Zonenlauf.weg(z, lauf)


func test_backstage() -> void:
	var z := await Zonenlauf.neu(lauf, 3)
	await _pruefe(z, "Backstage, Anfang")
	z.schritt_nr = z.Schritt.GARDEROBE
	z._hetze(z.garderobe_leute)
	await Arena.warte(lauf, 1.0)
	await _pruefe(z, "Backstage, Prügelei")
	z.schritt_nr = z.Schritt.LAGER
	z.holger.lage = Holger.Lage.LAGER
	_besiege([z.holger])
	await Arena.warte(lauf, 2.0)
	lauf.pruefe(z.schritt_nr == z.Schritt.TREPPE, "Holger ist besiegt")
	await _pruefe(z, "Backstage, danach")
	await Zonenlauf.weg(z, lauf)


func test_buehne() -> void:
	var z := await Zonenlauf.neu(lauf, 4)
	await _pruefe(z, "Bühne vorher")
	z.starte_boss("ingo", 1)
	await Zonenlauf.szene_vorbei(lauf)
	await Arena.warte(lauf, 2.0)
	await _pruefe(z, "Bühne, Udo")
	await Zonenlauf.weg(z, lauf)


func test_party() -> void:
	var z := await Zonenlauf.neu(lauf, 4)
	z.springe_zu("party")
	await Arena.warte(lauf, 2.0)
	await _pruefe(z, "Party")
	# Ist der Sprung vom Pult vorbei, tanzt die Halle weiter, dann mischen sich alle unter die Leute
	if Spiel.szene:
		Spiel.szene.ende()
	await Arena.warte(lauf, 3.0)
	await _pruefe(z, "Neue Party, Tanz")
	if z.party:
		z.party.ueberspringe()
	await Arena.warte(lauf, 6.0)
	await _pruefe(z, "Neue Party, danach")
	await Zonenlauf.weg(z, lauf)


## Das freie Spiel nach dem Ende, jede Zone
func test_freies_spiel() -> void:
	for n: int in [1, 3, 4]:
		var z := await Zonenlauf.neu(lauf, n, func() -> void:
			Spiel.stand.zone = n
			Spiel.stand.merker.fest = "danach"
			Spiel.stand.merker.tuer = "")
		await Arena.warte(lauf, 4.0)
		await _pruefe(z, "Freies Spiel, Zone %d" % n)
		await Zonenlauf.weg(z, lauf)


## Haut alle um, auch über Kerben und Phasenwechsel hinweg
func _besiege(wen: Array) -> void:
	for b: Kaempfer in wen:
		for i in 30:
			if b.liegt:
				break
			if b is Boss:
				b.wechsel_zeit = 0.0
			b.unverwundbar = false
			b.nimm_treffer(Treffer.neu(Spiel.fistus, "schwer", 9999.0).ziele(b))


## Zwanzig Zufallsstarts im selben Zustand: Menge, Gäste und wer kämpft, alle stehen jedes Mal woanders
func _pruefe(z: Zone, wann: String) -> void:
	var drin := {}
	var zahl := 0
	var versetzt := 0
	for saat in STARTS:
		if saat > 0:
			versetzt += _lose_aus(z, saat)
			await Arena.warte(lauf, 0.3)
		# Was unterwegs kaputtging oder aufging, steht jetzt anders da
		zahl += _zaehle(z, _netze(z), drin)
	lauf.pruefe(zahl > 5 * STARTS and versetzt > 0, "%s: %d Plätze geprüft, %d neu ausgelost" % [wann, zahl, versetzt])
	lauf.pruefe(drin.is_empty(), "%s: %d verschiedene von %d Plätzen stecken in einem Möbel:\n    %s" % [wann, drin.size(), zahl, "\n    ".join(drin.keys().slice(0, 25).map(func(k: String) -> String: return "%s, %d-mal" % [k, drin[k]]))])


## Gibt zurück, wie viele einen neuen Platz haben
func _lose_aus(z: Zone, saat: int) -> int:
	var zufall := RandomNumberGenerator.new()
	zufall.seed = saat * 31
	Spiel.zufall.seed = saat
	seed(saat)
	var neu := 0
	for m: Menge in z.find_children("*", "Menge", true, false):
		m.lose_neu(saat * 31)
		neu += m.anzahl()
	# Wer an einem Stehplatz steht, bekommt irgendeinen anderen der Zone
	var steht := func(p: Dictionary) -> bool: return not p.get("haltung", "") in ["sitzen", "liegen", "schlafen"]
	var leute := lauf.get_nodes_in_group("figuren").filter(func(k: Node) -> bool: return k is Gast and k.platz in z.plaetze and steht.call(k.platz) and not (k.liegt or k.fliegt or k.gepackt))
	var frei := z.plaetze.filter(func(p: Dictionary) -> bool: return steht.call(p) and (not is_instance_valid(p.get("wer")) or p.wer in leute))
	for g: Gast in leute:
		g.verlasse_platz()
	for g: Gast in leute:
		var p: Dictionary = frei.pop_at(zufall.randi() % frei.size())
		g.nimm_platz(p)
		g.global_position = p.ort + Vector3.UP * 0.02
		neu += 1
	var karte := z.get_world_3d().navigation_map
	# Wer frei herumsteht, kann auch ein paar Schritte weiter stehen
	for k: Kaempfer in lauf.get_nodes_in_group("figuren"):
		if not (k is Gast or k is Gegner) or k in leute or k.wuetend or k.liegt or k.fliegt or k.gepackt or k.ist_boss or _sitzt(k) or k is Gast and (k.gesteuert or k.statist or k.steht_fest or not k.platz.is_empty()):
			continue
		var o := NavigationServer3D.map_get_closest_point(karte, k.global_position + Vector3(zufall.randf_range(-2.0, 2.0), 0, zufall.randf_range(-2.0, 2.0)))
		if absf(o.y - k.global_position.y) < 0.5 and _passt(z, k.global_position, o):
			k.global_position = Vector3(o.x, k.global_position.y, o.z)
			# Der alte Weg gilt von hier aus nicht mehr
			k.stehe()
			neu += 1
	# Wer kämpft, kann überall sein, wo ein Weg hinführt
	var mitte := Spiel.fistus.global_position
	for k: Kaempfer in lauf.get_nodes_in_group("figuren"):
		if not k is Gegner or not k.wuetend or k.liegt or k.fliegt or k.gepackt or not k.angriff.is_empty() or k.has_meta("huckepack"):
			continue
		var w := zufall.randf() * TAU
		var o := NavigationServer3D.map_get_closest_point(karte, mitte + Vector3(sin(w), 0, cos(w)) * zufall.randf_range(1.5, 9.0))
		if absf(o.y - mitte.y) < 1.0 and _passt(z, mitte, o):
			k.global_position = o
			k.velocity = Vector3.ZERO
			k.stehe()
			neu += 1
	return neu


## Wohin kein Weg führt oder kein Körper passt, kommt er auch im Spiel nicht, etwa in einen Winkel hinter der Bar oder ein Türblatt
static func _passt(z: Zone, von: Vector3, o: Vector3) -> bool:
	var weg := NavigationServer3D.map_get_path(z.get_world_3d().navigation_map, von, o, true)
	if weg.is_empty() or Kaempfer.weit(weg[-1], o) > 0.3:
		return false
	var frage := PhysicsShapeQueryParameters3D.new()
	var koerper := CylinderShape3D.new()
	koerper.radius = 0.3
	koerper.height = 1.4
	frage.shape = koerper
	frage.transform.origin = o + Vector3.UP * 0.8
	frage.collision_mask = Kaempfer.EBENE_WELT
	return z.get_world_3d().direct_space_state.intersect_shape(frage, 1).is_empty()


func _zaehle(z: Zone, netze: Array, drin: Dictionary) -> int:
	var zahl := 0
	for m: Menge in z.find_children("*", "Menge", true, false):
		if not m.is_visible_in_tree() or m.get_viewport() != z.get_viewport():
			continue
		for i in m.anzahl():
			if m.ist_versteckt(i):
				continue
			zahl += 1
			var p := m.steht_bei(i)
			if im_moebel(m.global_transform * p, netze):
				var wo := "Menge bei %s%s in %s" % [p.snappedf(0.1), ", rauft" if m.rauft(i) else "", _worin]
				drin[wo] = drin.get(wo, 0) + 1
	for k: Kaempfer in lauf.get_nodes_in_group("figuren"):
		if not k.is_visible_in_tree() or k.liegt or k.fliegt or k.gepackt or _sitzt(k):
			continue
		zahl += 1
		if im_moebel(k.global_position, netze):
			var wo := "%s bei %s in %s" % [k.kennung if "kennung" in k and not k.kennung.is_empty() else k.get_script().get_global_name(), k.global_position.snappedf(0.1), _worin]
			drin[wo] = drin.get(wo, 0) + 1
	return zahl


static func _sitzt(k: Kaempfer) -> bool:
	return k is Kopfsteher or k is Gast and (k.treiben != null and k.treiben.sitzt or k.platz.get("haltung", "") in ["sitzen", "liegen", "schlafen"]) or "sitzt" in k and k.sitzt


## Trifft ein Strahl von der Brust zum Knie ein Netz, steht die Figur darin
func im_moebel(p: Vector3, netze: Array) -> bool:
	for v: Vector2 in [Vector2.ZERO, Vector2(0.1, 0), Vector2(-0.1, 0), Vector2(0, 0.1), Vector2(0, -0.1)]:
		var ab := p + Vector3(v.x, OBEN, v.y)
		for n: Array in netze:
			var u: AABB = n[2]
			if ab.x < u.position.x or ab.x > u.end.x or ab.z < u.position.z or ab.z > u.end.z or u.position.y > ab.y or u.end.y < p.y + UNTEN:
				continue
			if not _dreiecke.has(n[3]):
				_dreiecke[n[3]] = n[3].generate_triangle_mesh()
			var t: TriangleMesh = _dreiecke[n[3]]
			if t == null:
				continue
			var hin: Transform3D = n[1].affine_inverse()
			var s := t.intersect_segment(hin * ab, hin * (p + Vector3(v.x, UNTEN, v.y)))
			if not s.is_empty():
				_worin = "%s in %s, Höhe %.2f, Umriss %s" % [n[0].mesh.resource_path.get_file() if n[0] is MeshInstance3D else n[0].name, _herkunft(n[0]), (n[1] * s.position).y - p.y, n[2]]
				return true
	return false


## Der nächste Knoten darüber, der etwas Eigenes ist
static func _herkunft(g: Node) -> String:
	while g and not g is Zone:
		if g.get_script():
			return "%s %s" % [g.get_script().resource_path.get_file(), g.get("kennung") if g.get("kennung") else g.name]
		g = g.get_parent()
	return "Zone"


## Einrichtung, ohne Figuren, Lichtkegel, Teilchen und was jemand trägt
static func _netze(z: Node) -> Array:
	var alle := []
	for g: GeometryInstance3D in z.find_children("*", "GeometryInstance3D", true, false):
		if not g.is_visible_in_tree() or _gehoert_jemandem(g):
			continue
		if g is MeshInstance3D and g.mesh and not _durchsichtig(g):
			alle.append([g, g.global_transform, g.global_transform * g.mesh.get_aabb(), g.mesh])
		elif g is MultiMeshInstance3D and g.multimesh and g.multimesh.mesh:
			for i in g.multimesh.instance_count if g.multimesh.visible_instance_count < 0 else g.multimesh.visible_instance_count:
				var t: Transform3D = g.global_transform * g.multimesh.get_instance_transform(i)
				# Ohne Bild merkt sich die Engine keine Lagen, dann stünde alles im Nullpunkt
				if t == g.global_transform:
					continue
				alle.append([g, t, t * g.multimesh.mesh.get_aabb(), g.multimesh.mesh])
	return alle


static func _gehoert_jemandem(g: Node) -> bool:
	while g:
		# Kulissen eines Films haben ihre eigene Welt
		if g is SubViewport and g.own_world_3d:
			return true
		if g is Menge or g is CharacterBody3D or g is Figur or g is Lichtspiel or g is RigidBody3D:
			return true
		g = g.get_parent()
	return false


static func _durchsichtig(g: MeshInstance3D) -> bool:
	var m := g.get_active_material(0) if g.mesh.get_surface_count() > 0 else null
	return m is BaseMaterial3D and m.transparency != BaseMaterial3D.TRANSPARENCY_DISABLED or m is ShaderMaterial and m.shader and ("blend_add" in m.shader.code or "ALPHA" in m.shader.code)
