extends RefCounted
## L-ASO-06: Bewusstlose verlieren alles bis auf die Unterwäsche. Brust, Schritt und Po sind dabei immer bedeckt.

var lauf: SceneTree

## Alle, die außer Gästen, Security und Roadies bewusstlos herumliegen können
const EIGENE := ["raucher", "spitzer", "greta", "maurice", "holger", "malte", "banane", "leopold", "vivi", "baertiger", "hawaiigast", "till"]
const HALTUNGEN := ["stehen", "rennen", "ducken", "sitzen", "boden_sitzen", "knien", "umfallen_1", "umfallen_3", "frieren", "tanzen_1"]


static func modelle() -> Array:
	return Gast.MODELLE.keys() + Security.MODELLE + Roadie.MODELLE + EIGENE


func _figur(name_: String) -> Figur:
	var f := Figur.spielfigur(name_)
	lauf.root.add_child(f)
	return f


func _netze(f: Figur, vorsilbe: String) -> Array:
	return f.skelett.get_children().filter(func(k: Node) -> bool: return k is MeshInstance3D and not k.is_queued_for_deletion() and String(k.name).begins_with(vorsilbe))


## Jede Figur, jede Art kommt vor: keine alte Kleidung mehr, Wäsche da, Kopf und Hände noch dieselben
func test_alle_figuren() -> void:
	var gesehen := {}
	var nr := 0
	for name_: String in modelle():
		var pool := Entkleidung.arten(name_)
		var art: String = pool[nr % pool.size()]
		nr += 1
		gesehen[art] = true
		var f := _figur(name_)
		var kopf := _ecken_am(f, "Head")
		Entkleidung.zieh_aus(f, art)
		lauf.pruefe(_netze(f, "Stueck").is_empty(), name_ + ": Von der Kleidung hängt nichts mehr an ihm")
		lauf.pruefe(_netze(f, "Haut_").size() == 3 and _netze(f, "Waesche_rumpf").size() == 1, name_ + ": Körper und Unterwäsche sind da")
		lauf.pruefe(kopf > 100 and _ecken_am(f, "Head") == kopf, name_ + ": Der Kopf ist unverändert")
		lauf.pruefe(_ecken_am(f, "Hand") > 60, name_ + ": Die Hände sind noch dran")
		f.free()
	lauf.pruefe(gesehen.size() >= 8, "Mindestens acht Arten: %s" % [gesehen.keys()])


## Dreiecke, deren erste Ecke am stärksten an diesem Knochen hängt, nur im Netz der Figur selbst
func _ecken_am(f: Figur, teil: String) -> int:
	var zahl := 0
	for m: MeshInstance3D in f.skelett.find_children("*", "MeshInstance3D", true, false):
		if m.skin == null or m.has_meta("waesche") or not m.get_parent() is Skeleton3D:
			continue
		for s in m.mesh.get_surface_count():
			var t := m.mesh.surface_get_arrays(s)
			var kn: PackedInt32Array = t[Mesh.ARRAY_BONES]
			var gw: PackedFloat32Array = t[Mesh.ARRAY_WEIGHTS]
			var je := kn.size() / (t[Mesh.ARRAY_VERTEX] as PackedVector3Array).size()
			var reihen: PackedInt32Array = t[Mesh.ARRAY_INDEX]
			for i in range(0, reihen.size(), 3):
				var b := reihen[i] * je
				for k in range(b + 1, reihen[i] * je + je):
					if gw[k] > gw[b]:
						b = k
				if String(m.skin.get_bind_name(kn[b])).ends_with(teil):
					zahl += 1
	return zahl


## Für jeden Körperbau und jede Art: Über Brust, Schritt und Po liegt überall Stoff, und er geht in jeder Haltung mit
func test_bedeckt_in_jeder_haltung() -> void:
	var je_bau := {}
	for name_: String in modelle():
		if not je_bau.has(Entkleidung.koerper(name_)):
			je_bau[Entkleidung.koerper(name_)] = name_
	lauf.pruefe(je_bau.size() >= 12, "Zwölf Körper: %s" % [je_bau.keys()])
	for bau: String in je_bau:
		var schlecht := []
		for art: String in Entkleidung.arten(je_bau[bau]):
			var f := _figur(je_bau[bau])
			Entkleidung.zieh_aus(f, art)
			var haut: MeshInstance3D = _netze(f, "Haut_rumpf")[0]
			var h := haut.mesh.surface_get_arrays(0)
			var s: Array = _netze(f, "Waesche_rumpf")[0].mesh.surface_get_arrays(0)
			var paare := _paare(h, s)
			var spitze := h.duplicate()
			var aussen: PackedVector3Array = h[Mesh.ARRAY_VERTEX].duplicate()
			# In einer Falte zeigt die einzelne Fläche zur Seite, außen ist erst das Mittel aller Flächen an der Stelle
			var mittel := {}
			for i in aussen.size():
				var ort := Vector3i((aussen[i] * 4000.0).round())
				mittel[ort] = mittel.get(ort, Vector3.ZERO) + h[Mesh.ARRAY_NORMAL][i]
			for i in aussen.size():
				aussen[i] += (mittel[Vector3i((aussen[i] * 4000.0).round())] as Vector3).normalized() * 0.01
			spitze[Mesh.ARRAY_VERTEX] = aussen
			if paare.is_empty() or paare.has(-1):
				schlecht.append("%s: %d Stellen frei" % [art, paare.get(-1, 999)])
				f.free()
				continue
			for haltung: String in HALTUNGEN:
				f.unten.play(Bewegungen.clip(haltung), 0.0)
				f.unten.seek(Bewegungen.laenge(haltung) * 0.6, true)
				var bild := _knochen(f, haut.skin)
				var drunter := 0
				for i: int in paare:
					var hier := _ort(h, i, bild)
					var weg := _ort(s, paare[i], bild) - hier
					# Nach außen gemessen: Liegt der Stoff unter der Haut, sieht man sie
					drunter += int(weg.dot((_ort(spitze, i, bild) - hier).normalized()) < 0.0005)
					if weg.length() > 0.045:
						schlecht.append("%s %s %.3f m" % [art, haltung, weg.length()])
						break
				if drunter > 0:
					schlecht.append("%s %s: %d von %d Stellen unter der Haut" % [art, haltung, drunter, paare.size()])
			f.free()
		lauf.pruefe(schlecht.is_empty(), "%s ist immer bedeckt %s" % [bau, schlecht.slice(0, 4)])


## Ecken der Haut an Brust, Schritt und Po -> nächste Ecke im Stoff, unter -1 die Zahl der freien Stellen
func _paare(h: Array, s: Array) -> Dictionary:
	var stoff: PackedVector3Array = s[Mesh.ARRAY_VERTEX]
	var felder := {}
	for i in stoff.size():
		(felder.get_or_add(Vector3i((stoff[i] / 0.03).floor()), []) as Array).append(i)
	var aus := {}
	var ecken: PackedVector3Array = h[Mesh.ARRAY_VERTEX]
	for i in range(0, ecken.size(), 3):
		var p := ecken[i]
		var brust := p.y > 1.25 and p.y < 1.36 and p.z > 0.05 and absf(p.x) < 0.11
		var schritt := p.y > 0.815 and p.y < 0.91 and (absf(p.x) < 0.075 or p.z < 0.0 and absf(p.x) < 0.13)
		if not (brust or schritt):
			continue
		var bester := -1
		var weg := 0.032
		var feld := Vector3i((p / 0.03).floor())
		for x in range(-1, 2):
			for y in range(-1, 2):
				for z in range(-1, 2):
					for k: int in felder.get(feld + Vector3i(x, y, z), []):
						if stoff[k].distance_to(p) < weg:
							weg = stoff[k].distance_to(p)
							bester = k
		if bester < 0:
			aus[-1] = aus.get(-1, 0) + 1
		else:
			aus[i] = bester
	return aus


func _knochen(f: Figur, skin: Skin) -> Array:
	return range(skin.get_bind_count()).map(func(i: int) -> Transform3D: return f.skelett.get_bone_global_pose(f.skelett.find_bone(skin.get_bind_name(i))) * skin.get_bind_pose(i))


func _ort(t: Array, i: int, bild: Array) -> Vector3:
	var je: int = t[Mesh.ARRAY_BONES].size() / t[Mesh.ARRAY_VERTEX].size()
	var aus := Vector3.ZERO
	for k in range(i * je, (i + 1) * je):
		aus += (bild[t[Mesh.ARRAY_BONES][k]] * t[Mesh.ARRAY_VERTEX][i]) * t[Mesh.ARRAY_WEIGHTS][k]
	return aus


func _liegender(a: Arena, ort: Vector3, modell: String) -> Gast:
	var g := Gast.neu("meckerer")
	g.modell = modell
	g.gesteuert = true
	g.position = ort
	a.add_child(g)
	await Arena.warte(lauf, 0.1)
	var t := Treffer.neu(Spiel.fistus, "schwer", 999.0)
	t.richtung = Vector3.FORWARD
	g.nimm_treffer(t)
	g.liege_zeit = 999.0
	await Arena.warte(lauf, 2.0)
	g.global_position = ort
	return g


## Der Ablauf dauert 3 bis 4 s, je Kleidung anders, danach liegen Haufen und Schuhe da und Fistus ist wieder frei
func test_ablauf() -> void:
	var arten := {}
	for modell: String in ["gast_02", "gast_05", "gast_14", "gast_18", "gast_09"]:
		var a := await Arena.neu(lauf)
		Spiel.stand.dauerhaft.angriffe = ["flasche", "kopfnuss", "packen", "raserei"]
		var g := await _liegender(a, Vector3(0, 0, -1.2), modell)
		g.zieh_aus()
		var szene: Ausziehen = g.get_node("Ausziehen")
		var dauer := 0.0
		var uhr := 0.0
		var sitzt := false
		while is_instance_valid(szene) and uhr < 8.0:
			dauer = maxf(dauer, szene.zeit)
			if not szene._plan.is_empty():
				arten[szene._garderobe.aermel + "/" + szene._garderobe.unten] = true
			sitzt = sitzt or Spiel.fistus.boden_zeit > 0.0
			await lauf.physics_frame
			uhr += 1.0 / 60.0
		lauf.pruefe(dauer >= 2.95 and dauer <= 4.0, "%s: dauert %.1f s" % [modell, dauer])
		lauf.pruefe(sitzt, modell + ": Fistus setzt sich auf den Hintern")
		await Arena.warte(lauf, 6.0)
		var haufen := a.find_children("*", "", true, false).filter(func(k: Node) -> bool: return k is Kleiderhaufen)
		lauf.pruefe(haufen.size() == 4 and haufen.all(func(h: Kleiderhaufen) -> bool: return h.liegt and absf(h.global_position.y) < 0.05), "%s: Oberteil, Hose und zwei Schuhe bleiben liegen: %d" % [modell, haufen.size()])
		lauf.pruefe(_netze(g.figur, "Waesche_rumpf").size() == 1 and _netze(g.figur, "Stueck").is_empty(), modell + ": Er liegt in Unterwäsche da")
		lauf.pruefe(Spiel.fistus.handlung.is_empty(), modell + ": Fistus ist frei")
		await Arena.weg(a, lauf)
	lauf.pruefe(arten.size() >= 4, "Je Kleidung anders: %s" % [arten.keys()])


## Wird Fistus gestört, liegt niemand halb angezogen da
func test_gestoert() -> void:
	var a := await Arena.neu(lauf)
	var g := await _liegender(a, Vector3(0, 0, -1.2), "gast_05")
	g.zieh_aus()
	var szene: Ausziehen = g.get_node("Ausziehen")
	while szene.zeit < 1.0:
		await lauf.physics_frame
	Spiel.fistus.brich_ab()
	await Arena.warte(lauf, 0.3)
	lauf.pruefe(not is_instance_valid(szene) and _netze(g.figur, "Stueck").is_empty() and _netze(g.figur, "Waesche_rumpf").size() == 1, "Der Rest fällt gleich herunter")
	await Arena.weg(a, lauf)


## Wer aufwacht, hält sich die Arme vor und rennt weg
func test_aufwachen() -> void:
	var a := await Arena.neu(lauf)
	a.ausgang = Vector3(0, 0, -14)
	var g := await _liegender(a, Vector3(0, 0, -1.2), "gast_05")
	g.zieh_aus()
	await Arena.warte(lauf, 6.0)
	g.liege_zeit = 0.1
	var bis := 0.0
	while g.schaemt_sich <= 0.0 and bis < 6.0:
		await lauf.physics_frame
		bis += 1.0 / 60.0
	lauf.pruefe(g.schaemt_sich > 0.0, "Er merkt es beim Aufstehen")
	await Arena.warte(lauf, 0.6)
	lauf.pruefe(String(g.figur.get_meta("oben_clip", "")) == "frieren", "Er bedeckt sich")
	var ab := g.global_position
	await Arena.warte(lauf, 1.8)
	lauf.pruefe(not is_instance_valid(g) or g.global_position.distance_to(ab) > 2.0, "Er rennt")
	await Arena.warte(lauf, 8.0)
	lauf.pruefe(not is_instance_valid(g), "Er ist weg")
	await Arena.weg(a, lauf)


## Bosse, Udo, Maria und Blondie behalten alles an
func test_ausnahmen() -> void:
	for name_: String in ["udo", "albrecht", "kante", "kai"]:
		var f := _figur(name_)
		lauf.pruefe(not Entkleidung.geht(f), name_ + " bleibt angezogen")
		f.free()
	var a := await Arena.neu(lauf)
	var g := await _liegender(a, Vector3(0, 0, -1.2), "gast_05")
	g.ist_boss = true
	g.zieh_aus()
	lauf.pruefe(g.hinweis_halten().is_empty() and not g.ausgezogen, "Kein Boss verliert seine Hose")
	await Arena.weg(a, lauf)
