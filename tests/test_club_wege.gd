extends RefCounted
## Neuer Grundriss des Clubs: Rundwege, zwei Höhen, Geländer, Karte. Niemand hängt irgendwo fest.

var lauf: SceneTree

const HAUPTWEG := [Vector3(-12, 0, 10.4), Vector3(-6, 0, 5.8), Vector3(0, 0, -3), Vector3(8, 0, -6), Vector3(11, 0, -10.6)]
const WEST := [Vector3(-10, 0, -8.9), Vector3(-15, 0, -9), Vector3(-17, 0, -5), Vector3(-17, 0, -2), Vector3(-17, 0, 3.6), Vector3(-15, 0, 4.6), Vector3(-12, 0, 4.6)]
const OST := [Vector3(4, 0, 10.6), Vector3(4, 0, 13), Vector3(9, 0, 16.8), Vector3(14, 0, 16), Vector3(16.8, 0, 12), Vector3(18.4, 0, 1), Vector3(15, 0, 0), Vector3(12, 0, 0)]
const OBEN := [Vector3(1.6, 0, 8), Vector3(-6.6, 3.7, 8), Vector3(-6.6, 3.7, 10), Vector3(6, 3.7, 10.4), Vector3(14, 3.7, 10), Vector3(16, 3.7, 9.4), Vector3(16, 0, 1.4), Vector3(17, 0, 0)]
const EMPORE_WEST := [Vector3(-6.6, 3.7, 10), Vector3(-13.6, 3.7, 10), Vector3(-13.6, 3.7, -8.2)]


func _laenge(z: Zone, a: Vector3, b: Vector3) -> float:
	var weg := NavigationServer3D.map_get_path(z.get_world_3d().navigation_map, a, b, true)
	if weg.is_empty() or weg[-1].distance_to(b) > 0.9:
		return INF
	var l := 0.0
	for i in weg.size() - 1:
		l += weg[i].distance_to(weg[i + 1])
	return l


## Jeder Raum hängt am Wegenetz, und jeder Rundweg geht in beide Richtungen
func test_wegenetz() -> void:
	var z := await Zonenlauf.neu(lauf, 2)
	await Arena.warte(lauf, 0.2)
	for w: Array in [HAUPTWEG, WEST, OST, OBEN, EMPORE_WEST]:
		for i in w.size() - 1:
			var direkt: float = w[i].distance_to(w[i + 1])
			lauf.pruefe(_laenge(z, w[i], w[i + 1]) < direkt * 1.6 + 1.5, "%s nach %s: %.1f statt %.1f m" % [w[i], w[i + 1], _laenge(z, w[i], w[i + 1]), direkt])
			lauf.pruefe(_laenge(z, w[i + 1], w[i]) < direkt * 1.6 + 1.5, "und zurück")
	var weg := 0.0
	for i in HAUPTWEG.size() - 1:
		weg += _laenge(z, HAUPTWEG[i], HAUPTWEG[i + 1])
	lauf.pruefe(weg < 40.0, "Hauptweg %.0f m" % weg)
	await Zonenlauf.weg(z, lauf)


## Fistus läuft jeden Weg wirklich ab, mit den Beinen, nicht nur auf dem Papier
func test_ablaufen() -> void:
	var z := await Zonenlauf.neu(lauf, 2)
	for w: Array in [WEST, OST, OBEN, EMPORE_WEST]:
		for hin: bool in [true, false]:
			var punkte: Array = w.duplicate()
			if not hin:
				punkte.reverse()
			Spiel.fistus.global_position = punkte[0] + Vector3.UP * 0.05
			for i in range(1, punkte.size()):
				var da := await _gehe(z, punkte[i])
				lauf.pruefe(da, "Fistus kommt von %s nach %s, steht bei %s" % [punkte[i - 1], punkte[i], Spiel.fistus.global_position.snappedf(0.1)])
				if not da:
					Spiel.fistus.global_position = punkte[i] + Vector3.UP * 0.05
	# Auf der Empore ist der Gang vor der Bank schmal: Wer dort zum Reden stünde, versperrte ihn
	Spiel.fistus.global_position = Vector3(0, 0.05, 0)
	for n in 14:
		var ort := Vector3(-13.6, 3.7, -7.0 + n)
		lauf.pruefe(not z.gesellschaft.steht_frei(ort), "Im Gang auf der Empore bleibt keiner stehen: %s" % ort)
	await Zonenlauf.weg(z, lauf)


func _gehe(z: Zone, nach: Vector3) -> bool:
	var f := Spiel.fistus
	f.set_physics_process(false)
	var karte := z.get_world_3d().navigation_map
	for n in 60 * 14:
		await lauf.physics_frame
		var weg := NavigationServer3D.map_get_path(karte, f.global_position, nach, true)
		var ziel := nach
		for p in weg:
			if Vector2(p.x - f.global_position.x, p.z - f.global_position.z).length() > 0.3:
				ziel = p
				break
		var d := ziel - f.global_position
		d.y = 0.0
		f.velocity = d.normalized() * 4.0 + Vector3(0, -0.5 if f.is_on_floor() else f.velocity.y - 0.16, 0)
		f.move_and_slide()
		f.draengle(d.normalized() * 4.0, 1.0 / 60.0)
		if Vector2(nach.x - f.global_position.x, nach.z - f.global_position.z).length() < 0.6 and absf(nach.y - f.global_position.y) < 0.6:
			f.set_physics_process(true)
			return true
	f.set_physics_process(true)
	return false


## Wer wütend ist, kommt Fistus über beide Treppen nach, hinauf und hinunter
func test_verfolger_auf_treppen() -> void:
	var z := await Zonenlauf.neu(lauf, 2)
	for k: Kaempfer in lauf.get_nodes_in_group("figuren"):
		if k is Gast and k.kennung.is_empty():
			k.queue_free()
	z.sollzahl = 0
	z.wachen.clear()
	Spiel.fistus.schutz_zeit = 999.0
	for weg: Array in [[Vector3(2, 0, 7.8), Vector3(-6.8, 3.7, 10.4)], [Vector3(17.6, 0, 1), Vector3(13.8, 3.7, 10)]]:
		for hin: bool in [true, false]:
			var ziel: Vector3 = weg[1 if hin else 0]
			var s := Security.neu(false)
			s.position = weg[0 if hin else 1]
			z.add_child(s)
			Spiel.fistus.global_position = ziel + Vector3.UP * 0.05
			s.werde_wuetend()
			var da := false
			for n in 60 * 12:
				await lauf.physics_frame
				if Kaempfer.weit(s.global_position, Spiel.fistus.global_position) < 2.0:
					da = true
					break
			lauf.pruefe(da, "Security läuft %s nach %s, steht bei %s" % [weg[0 if hin else 1], ziel, s.global_position.snappedf(0.1)])
			s.queue_free()
			await lauf.physics_frame
	await Zonenlauf.weg(z, lauf)


## Über das Geländer kommt Fistus nie, auch nicht mit Schwung. Geworfene schon, und unten stehen sie wieder auf.
func test_gelaender() -> void:
	var z := await Zonenlauf.neu(lauf, 2)
	var f := Spiel.fistus
	for k: Kaempfer in lauf.get_nodes_in_group("figuren"):
		if ClubAnbauten.ist_oben(k.global_position):
			k.queue_free()
	for p: Array in [[Vector3(-13.4, 3.72, -3), Vector3.RIGHT], [Vector3(3, 3.72, 10), Vector3.FORWARD], [Vector3(-6.8, 3.72, 8), Vector3.FORWARD], [Vector3(-13.4, 3.72, -8.8), Vector3.FORWARD], [Vector3(16, 3.72, 9.6), Vector3.BACK]]:
		f.global_position = p[0]
		f.boden_zeit = 0.0
		await lauf.physics_frame
		for i in 5:
			f.stosse(p[1] * 9.0)
			f.velocity.y = 4.0
			await Arena.warte(lauf, 0.4)
		lauf.pruefe(f.global_position.y > 3.5, "Von %s kommt er nicht hinunter: %s" % [p[0], f.global_position.snappedf(0.1)])
	var g := Gast.neu("meckerer")
	g.position = Vector3(3, 3.72, 9.6)
	z.add_child(g)
	f.global_position = Vector3(8, 0.02, 2)
	await Arena.warte(lauf, 0.2)
	var vorher := g.leben
	g.schleudere(Vector3.FORWARD, 5.0)
	await Arena.warte(lauf, 2.5)
	lauf.pruefe(g.global_position.y < 0.5 and g.global_position.z < 8.6, "Er fliegt über das Geländer in die Halle: %s" % g.global_position.snappedf(0.1))
	lauf.pruefe(g.leben == vorher, "Der Sturz kostet nichts")
	await Zonenlauf.weg(z, lauf)


## Unter der Empore ist nicht auf der Empore: Tanzfläche, Theke, Menge und Schritte achten auf die Höhe
func test_hoehe_zaehlt() -> void:
	var z := await Zonenlauf.neu(lauf, 2)
	lauf.pruefe(z.schritt_bei(Vector3(-13.6, 3.7, 0)) == "schritt_metall" and z.schritt_bei(Vector3(-13.6, 0, 0)) != "schritt_metall", "Oben klingt es anders")
	lauf.pruefe(not z.menge.enthaelt(Vector3(0, 3.7, 0)) and z.menge.enthaelt(Vector3(0, 0, 0)), "Die Menge ist nur unten")
	lauf.pruefe(z.bau.riss.raum_bei(Vector3(-13.6, 3.7, 0)) == "raum.empore" and z.bau.riss.raum_bei(Vector3(-13.6, 0, 0)) == "raum.halle", "Die Karte kennt beide Ebenen")
	var r: Ralle = z.ralle
	r.umgedreht = false
	r._wechsel = 99.0
	Spiel.fistus.global_position = Vector3(-13.4, 3.72, -3)
	await Arena.warte(lauf, 1.0)
	lauf.pruefe(not r.wuetend, "Über der Theke ist nicht hinter der Theke")
	await Zonenlauf.weg(z, lauf)


## Mindestens anderthalbmal so viel Fläche, zwei Höhen, sieben Entdeckungen, alles mit Namen
func test_karte() -> void:
	var z := await Zonenlauf.neu(lauf, 2)
	var riss: Grundriss = z.bau.riss
	var flaeche := 0.0
	var hoehen := {}
	for r in riss.raeume:
		if r.name != "raum.buehne":
			flaeche += r.flaeche.get_area()
		hoehen[r.hoehe] = true
		lauf.pruefe(Texte.text(r.name) != r.name, "Name für " + r.name)
	lauf.pruefe(flaeche >= 1.5 * 890.0, "%.0f m² begehbar" % flaeche)
	lauf.pruefe(hoehen.has(3.7) and hoehen.has(0.0) and riss.treppen.size() == 2, "Zwei Ebenen, zwei Treppen")
	lauf.pruefe(riss.entdeckungen.size() >= 7, "%d Entdeckungen" % riss.entdeckungen.size())
	var karte := z.get_world_3d().navigation_map
	await Arena.warte(lauf, 0.2)
	for e in riss.entdeckungen + riss.marken.filter(func(m: Dictionary) -> bool: return m.name != "marke.discokugel"):
		lauf.pruefe(Texte.text(e.name) != e.name, "Name für " + e.name)
		var weg := NavigationServer3D.map_get_path(karte, z.start, e.ort, true)
		var nah: Vector3 = weg[-1] if not weg.is_empty() else Vector3.INF
		lauf.pruefe(Vector2(nah.x - e.ort.x, nah.z - e.ort.z).length() < 1.8 and absf(nah.y - e.ort.y) < 1.0, "%s ist zu Fuß zu erreichen: %s" % [e.name, nah.snappedf(0.1)])
	await Zonenlauf.weg(z, lauf)


## Egal wo Albrecht im Kampf steht: Zwei Bierkästen sind weit genug weg von ihm und doch nah bei Fistus
func test_bier_um_albrecht() -> void:
	var z := await Zonenlauf.neu(lauf, 2, func() -> void: Spiel.stand.merker.pruegelei_gewonnen = true)
	await Arena.warte(lauf, 0.2)
	var kaesten := z.find_children("*", "Vorrat", true, false).filter(func(v: Vorrat) -> bool: return v.immer_bier and v.hat_bier())
	lauf.pruefe(kaesten.size() >= 5, "%d Bierkästen im Club" % kaesten.size())
	for v: Vorrat in kaesten:
		lauf.pruefe(z.erreichbar(v.stuecke()[0]), "Kasten bei %s ist zu erreichen" % v.global_position)
	for x: float in [7.5, 9.5, 12.0, 14.0]:
		for y: float in [-10.0, -7.0, -4.0, -0.5]:
			var er := Vector3(x, 0, y)
			var gut := kaesten.filter(func(v: Vorrat) -> bool: return v.global_position.distance_to(er) > 5.0 and _laenge(z, er, v.global_position) < 18.0)
			lauf.pruefe(gut.size() >= 2, "Albrecht bei %s: %d Kästen mit Abstand" % [er, gut.size()])
	await Zonenlauf.weg(z, lauf)
