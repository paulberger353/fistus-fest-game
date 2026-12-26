extends RefCounted
## Im Club sieht niemand aus wie der Nachbar: Security, Gäste der Prügelei, Schaulustige und dichte Menge

var lauf: SceneTree


func _security() -> Array:
	return lauf.get_nodes_in_group("figuren").filter(func(k: Node) -> bool: return k is Security and not k.is_queued_for_deletion())


func _doppelt() -> Array:
	var da := []
	var doppelt := []
	for s: Security in _security():
		if s.aussehen in da:
			doppelt.append(s.aussehen)
		da.append(s.aussehen)
	return doppelt


## Mindestens zwölf verschiedene, auch Frauen, jeder mit eigener Größe und Tonhöhe
func test_auswahl() -> void:
	lauf.pruefe(Security.MODELLE.size() >= 12 and Security.FRAUEN.size() >= 3 and Security.FRAUEN.all(func(m: String) -> bool: return m in Security.MODELLE), "%d verschiedene, %d Frauen" % [Security.MODELLE.size(), Security.FRAUEN.size()])
	var groessen := {}
	var farben := {}
	for m: String in Security.MODELLE:
		groessen[Werte.zahl("figuren", "security_groesse." + m)] = true
		lauf.pruefe(absf(Werte.zahl("figuren", "security_stimme." + m) - 1.0) < 0.2, m + " hat eine Tonhöhe")
		var f := Figur.spielfigur(m)
		var netz: Mesh = null
		for t: MeshInstance3D in f.find_children("*", "MeshInstance3D", true, false):
			if t.visible and not t.get_parent() is BoneAttachment3D and (netz == null or t.mesh.get_faces().size() > netz.get_faces().size()):
				netz = t.mesh
		farben["%d %s" % [netz.get_faces().size(), netz.get_aabb().size]] = true
		f.free()
	lauf.pruefe(groessen.size() >= 8, "%d verschiedene Größen" % groessen.size())
	lauf.pruefe(farben.size() == Security.MODELLE.size(), "Jedes Modell ist ein eigenes")


## In den Wellen, mit Ärger, Löschern und lauter Liegenden: nie zwei Gleiche in der Zone
func test_security_nie_doppelt() -> void:
	var z := await Zonenlauf.neu(lauf, 2, func() -> void:
		Spiel.stand.merker["tuersteher_besiegt"] = true
		Spiel.stand.dauerhaft.messer = true)
	lauf.pruefe(_doppelt().is_empty(), "Am Anfang %d" % _security().size())
	for runde in 3:
		for i in 4:
			z.add_child(Security.neu(i % 2 == 0))
		lauf.pruefe(_doppelt().is_empty(), "Trupp %d, %d da: %s" % [runde, _security().size(), _doppelt()])
		for s: Security in _security():
			if Spiel.zufall.randf() < 0.7 and not s.liegt:
				s.nimm_treffer(Treffer.neu(null, "leicht", 9999.0))
		await Arena.warte(lauf, 0.3)
	# Wer noch sichtbar herumsteht, geht erst. Nur sein Gesicht kann bis dahin fehlen.
	var stehen := _security().filter(func(s: Security) -> bool: return not s.liegt and Spiel.fistus.sieht(s)).size()
	var moeglich := mini(10, Security.MODELLE.size() - stehen)
	z.beginne_pruegelei()
	await Zonenlauf.einmarsch_vorbei(lauf)
	var gesehen := {}
	for w in 3:
		var leute: Array = z.pruegelei._gegner.duplicate()
		lauf.pruefe(leute.size() == [3, 3, 4][w] and _doppelt().is_empty(), "Welle %d, %d in der Zone: %s" % [w + 1, _security().size(), _doppelt()])
		for s: Security in leute:
			gesehen[s.aussehen] = true
			s.nimm_treffer(Treffer.neu(Spiel.fistus, "leicht", 9999.0))
		if w < 2:
			await Arena.warte(lauf, 2.2)
	lauf.pruefe(gesehen.size() >= moeglich, "Zehn Gegner, %d Gesichter möglich: %d" % [moeglich, gesehen.size()])
	var l := Loescher.new()
	l.position = z.ausgang
	z.add_child(l)
	lauf.pruefe(_doppelt().is_empty(), "Auch der mit dem Feuerlöscher")

	await Zonenlauf.weg(z, lauf)


## Wer in der Prügelei erledigt wurde, geht und wird nicht wieder wütend
func test_erledigt() -> void:
	var z := await Zonenlauf.neu(lauf, 2)
	var s := Security.neu(false)
	s.position = Spiel.fistus.global_position + Vector3(2, 0, 0)
	z.add_child(s)
	s.werde_wuetend()
	lauf.pruefe(s.wuetend, "Erst ist er wütend")
	s.beruhige_dich()
	s.erledigt = true
	s.werde_wuetend()
	lauf.pruefe(not s.wuetend, "Danach nicht mehr")
	await Zonenlauf.weg(z, lauf)


## Die 20 Gäste der Prügelei sind 20 verschiedene, und wer sich ähnlich sieht, trägt etwas anderes
func test_pruegelgaeste() -> void:
	var z := await Zonenlauf.neu(lauf, 2)
	z.beginne_pruegelei()
	var modelle := {}
	var groessen := {}
	for g: Gast in z.pruegelei._gaeste:
		modelle[g.modell] = true
		groessen[snappedf(g.groesse, 0.001)] = true
	lauf.pruefe(z.pruegelei._gaeste.size() == 20 and modelle.size() == 20, "%d Gäste, %d Modelle" % [z.pruegelei._gaeste.size(), modelle.size()])
	lauf.pruefe(groessen.size() >= 15, "%d Größen" % groessen.size())
	var mengen: Array = z._schaulustige.filter(func(n: Node) -> bool: return n is Menge)
	# Drei Gruppen versperren die Ausgänge, eine drängt sich oben am Geländer
	lauf.pruefe(mengen.size() == 4, "Drei Gruppen Schaulustige unten, eine oben")
	var oben: Menge = mengen.pop_back()
	lauf.pruefe(oben.anzahl() == 16 and oben.gleiche_nachbarn().is_empty(), "Oben steht keiner neben seinem Doppelgänger")
	var alle := []
	for m: Menge in mengen:
		var hier := {}
		for i in m.anzahl():
			hier[m.modell(i)] = true
			alle.append([m.modell(i), m.hemd(i)])
		lauf.pruefe(hier.size() == m.anzahl(), "In der Gruppe sind alle verschieden")
	lauf.pruefe(alle.all(func(a: Array) -> bool: return alle.count(a) == 1), "Und nebenan stehen nicht dieselben noch einmal")
	await Zonenlauf.weg(z, lauf)
	lauf.pruefe(not lauf.paused and Spiel.szene == null, "Ist die Zone weg, kommt auch kein Einmarsch mehr")


## Dichte Menge: zwölf Modelle, Nachbarn sind verschieden, auch nachdem sie Platz gemacht hat, und beim Tausch bleibt jeder, wie er ist
func test_menge() -> void:
	var z := await Zonenlauf.neu(lauf, 2)
	var m: Menge = z.menge
	var modelle := {}
	var nachbarn := 0
	var gleiche_hemden := 0
	for i in m.anzahl():
		modelle[m.modell(i)] = modelle.get(m.modell(i), 0) + 1
		for j in i:
			if m._orte[i].distance_to(m._orte[j]) < Menge.NACHBAR:
				nachbarn += 1
				gleiche_hemden += int(m.hemd(i) == m.hemd(j))
	lauf.pruefe(modelle.size() == 12 and modelle.values().max() - modelle.values().min() <= 1, "Alle Modelle gleich oft: %s" % modelle)
	lauf.pruefe(m.gleiche_nachbarn().size() <= m.anzahl() / 40, "%d Doppelgänger unter %d Nachbarpaaren" % [m.gleiche_nachbarn().size(), nachbarn])
	lauf.pruefe(gleiche_hemden < nachbarn * 0.12, "%d gleiche Hemden unter %d Nachbarpaaren" % [gleiche_hemden, nachbarn])
	m.weiche([Rect2(-14, -11.4, 5, 1.6), Rect2(-8.6, -11.4, 16, 1.4), Rect2(9, -5, 5, 2), Rect2(-6, 9, 14, 2.4)])
	lauf.pruefe(m.gleiche_nachbarn(m._ziele).size() <= m.anzahl() / 12, "Beim Ausweichen: %d" % m.gleiche_nachbarn(m._ziele).size())
	await Zonenlauf.weg(z, lauf)
