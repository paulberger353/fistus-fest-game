class_name BackstageDinge
extends RefCounted
## Was im Backstage steht: Einrichtung mit Kollision, Nachschub, Marken und Entdeckungen, Raum für Raum.


static func stelle_auf(z: Zone) -> void:
	_flure(z)
	_kreuzung(z)
	_vip(z)
	_kueche(z)
	_nebenraeume(z)
	_garderobe(z)
	_lager(z)
	BackstageEntdeckungen.stelle_auf(z)


## Unsichtbarer Klotz von (x0, z0) bis (x1, z1). Was man sieht, malt die Kulisse des Raums.
static func _block(z: Zone, r: Rect2, hoch: float, ab := 0.0) -> void:
	z.bau.sperre(Vector3(r.get_center().x, ab, r.get_center().y), Vector3(r.size.x, hoch, r.size.y))


static func _stapel(z: Zone, kennung: String, ort: Vector3, g: Vector3, macht: Callable) -> void:
	BackstageRaum.kleide(z.bau.stapel(kennung, ort, g), "backstage_" + kennung, macht.bind(g))


static func _an(n: Node3D, ort: Vector3) -> Node3D:
	n.position = ort
	return n


static func _bild(name_: String, macht: Callable) -> Node3D:
	var n := Node3D.new()
	BackstageRaum.baue(n, "backstage_" + name_, hash(name_) % 997, macht)
	return n


## Bierkasten, aus dem immer etwas nachkommt
static func kasten(z: Zone, ort: Vector3, wo := "kasten", zahl := 4) -> void:
	z.bau.sperre(ort, Vector3(0.4, 0.3, 0.3))
	z.bau.netz("bierkasten", ort)
	var v := Vorrat.neu(wo, ort + Vector3.UP * 0.12)
	for i in zahl:
		v.platz(["flasche_braun"], Vector3(-0.12 + (i % 2) * 0.24, 0, -0.07 + (i / 2) * 0.14))
	v.immer_bier = true
	z.add_child(v)


static func _flure(z: Zone) -> void:
	kasten(z, Vector3(1.6, 0, 1.1))
	_stapel(z, "flurkisten_1", Vector3(2.45, 0, -0.75), Vector3(1.0, 1.7, 1.2), BackstageRaum.flightstapel)
	_stapel(z, "flurkisten_2", Vector3(7.9, 0, 0.75), Vector3(1.3, 1.7, 1.2), BackstageRaum.flightstapel)
	# Dahinter steht das Pärchen, schon ehe man um die Ecke sieht
	_stapel(z, "flur_ost_cases", Vector3(21.55, 0, -0.85), Vector3(0.7, 1.75, 1.0), BackstageRaum.flightstapel)
	z.bau.marke("marke.eingang", z.start, Vector2.ZERO, "start")


static func _kreuzung(z: Zone) -> void:
	z.bau.ding("trommeln", Vector3(11.5, 0, -3.8), Vector3(0.9, 1.3, 2.4), 2, "kisten_rutschen").mit(_bild("trommeln", BackstageFlure.trommelstapel))
	z.bau.ding("stehpult", Vector3(20.45, 0, -3.3), Vector3(0.8, 1.2, 1.6), 2).mit(_bild("stehpult", BackstageFlure.stehpult))
	_stapel(z, "kreuzung_boxen", Vector3(20.45, 0, 3.5), Vector3(0.8, 2.2, 2.4), BackstageFlure.boxenstapel)
	_stapel(z, "kreuzung_cases", Vector3(13.2, 0, 4.45), Vector3(2.2, 1.5, 0.8), BackstageRaum.flightstapel)
	kasten(z, Vector3(11.5, 0, 1.85), "kreuzungskasten")
	z.bau.marke("marke.kopf", Vector3(16, 0, 0), Vector2(2.5, 2.5), "wahrzeichen")


static func _vip(z: Zone) -> void:
	_block(z, Rect2(9.8, -6, 1.05, 2.4), 1.1)
	var t := z.bau.tisch("bjoerntisch", Vector3(7.7, 0, -6.75), Vector3(1.8, 0.5, 0.9))
	BackstageRaum.kleide(t, "backstage_bjoerntisch", BackstageRaum.vip_tisch)
	# Sein Sofa steht auf dem Podest, das Flipchart daneben
	z.bau.sperre(Vector3(2.85, 0.6, -6.5), Vector3(0.9, 0.8, 2.2))
	z.bau.sperre(Vector3(7.5, 0.0, -9.3), Vector3(1.6, 2.0, 0.12)).rotation_degrees.y = 12
	t.vorrat = Vorrat.neu("bjoern", Vector3(7.7, 0.5, -6.75))
	var arten := []
	for a: Array in [["tuetchen", 4], ["pille", 4], ["pilz", 3], ["joint", 2], ["schnaps", 2]]:
		for i in a[1]:
			arten.append(a[0])
	for i in arten.size():
		t.vorrat.platz([arten[i]], Vector3(-0.72 + (i % 5) * 0.36, 0, -0.28 + (i / 5) * 0.28))
	z.add_child(t.vorrat)
	z.bau.entdeckung("entdeckung.kunde_vier", Vector3(2.6, 0.6, -3.6), 1.2)


static func _kueche(z: Zone) -> void:
	_block(z, Rect2(1.15, 8.6, 6.8, 0.75), 0.92)
	_block(z, Rect2(3.2, 4.2, 5.0, 1.4), 0.92)
	_block(z, Rect2(10.35, 5.3, 0.5, 1.4), 2.0)
	_block(z, Rect2(10.15, 8.15, 0.7, 1.0), 2.0)
	_block(z, Rect2(1.15, 3.0, 0.65, 4.6), 0.92)
	_block(z, Rect2(5.4, 1.65, 4.4, 0.75), 0.92)
	# Müllsäcke in der Ecke neben der Zeile
	_block(z, Rect2(8.0, 8.6, 1.7, 0.75), 0.7)
	var v := Vorrat.neu("kueche", Vector3(6.6, 0.925, 5.2))
	for i in 3:
		v.platz(["flasche_gruen"], Vector3(-0.3 + i * 0.3, 0, 0))
	v.immer_bier = true
	z.add_child(v)
	z.bau.entdeckung("entdeckung.torte", Vector3(7.5, 0, 2.0), 1.5)
	z.bau.marke("marke.essen", Vector3(5.7, 0, 4.9), Vector2(5, 1.4), "theke")


static func _nebenraeume(z: Zone) -> void:
	# Raucherkammer
	_block(z, Rect2(11.15, -9, 0.55, 3), 0.46)
	_block(z, Rect2(14.8, -7.2, 0.8, 0.8), 0.9)
	z.bau.entdeckung("entdeckung.socke", Vector3(14, 0, -9), 1.5)
	# Instrumentenkammer
	_block(z, Rect2(16.15, -9.85, 1.05, 2.85), 1.9)
	_block(z, Rect2(19.6, -9.85, 1.25, 3.85), 1.6)
	z.bau.entdeckung("entdeckung.kontrabass", Vector3(16.6, 0, -8.5), 1.6)
	# Klo
	_block(z, Rect2(26.4, 1.65, 1.45, 1.75), 0.3)
	_block(z, Rect2(22.15, 4.6, 2.45, 1.25), 0.12)
	z.bau.entdeckung("entdeckung.thron", Vector3(27, 0, 2.5), 1.4)
	z.bau.entdeckung("entdeckung.kabelboden", Vector3(30, BackstagePlan.OBEN, -9), 1.3)


static func _garderobe(z: Zone) -> void:
	_block(z, Rect2(11.15, 8.4, 0.6, 4.2), 0.8)
	z.add_child(Vorrat.neu("garderobe", Vector3(11.45, 0.82, 10.5)).platz(["tuetchen"], Vector3(0, 0, -0.9)).platz(["tuetchen"], Vector3(0, 0, 0.3)).platz(["schnaps"], Vector3(0, 0, 0.9)))
	_stapel(z, "shirtkisten", Vector3(19.8, 0, 14.42), Vector3(2.0, 1.4, 0.8), BackstageRaum.shirtstapel)
	z.bau.ding("kleiderstange", Vector3(20.45, 0, 10.3), Vector3(0.7, 1.7, 2.4), 1).mit(_bild("kleiderstange", BackstageZimmer.kleiderstange))
	_block(z, Rect2(11.5, 14.02, 1.0, 0.76), 0.55)
	z.add_child(_an(_bild("plattenkoffer", BackstageZimmer.plattenkoffer), Vector3(12, 0, 14.4)))
	kasten(z, Vector3(11.45, 0, 13.3), "garderobenkasten", 3)
	z.bau.marke("marke.garderobe", Vector3(16, 0, 14.8), Vector2(2, 0.2), "bild")


static func _lager(z: Zone) -> void:
	_stapel(z, "lagerkisten_1", Vector3(33.1, 0, 4.6), Vector3(3.4, 2.0, 1.1), BackstageRaum.lagerstapel)
	_stapel(z, "lagerkisten_2", Vector3(37.7, 0, 4.6), Vector3(3.4, 2.0, 1.1), BackstageRaum.lagerstapel)
	_stapel(z, "lagerkisten_3", Vector3(40.9, 0, 6.6), Vector3(1.9, 1.8, 2.4), BackstageRaum.lagerstapel)
	# Regale unter dem Laufsteg und an der Südwand, dazwischen der Berg aus 47 Kisten
	_block(z, Rect2(31.0, -7.85, 5.4, 0.45), 2.5)
	_block(z, Rect2(31.9, 7.4, 1.1, 0.45), 2.5)
	_block(z, Rect2(36.8, 7.4, 2.4, 0.45), 2.5)
	_block(z, Rect2(33.2, 6.38, 3.4, 1.45), 1.6)
	# Leere Paletten neben der Tür
	_block(z, Rect2(29.15, 3.15, 0.95, 1.2), 0.75)
	kasten(z, Vector3(30.0, 0, 2.0), "lager", 3)
	kasten(z, Vector3(41.4, 0, -1.0), "lager", 3)
	z.add_child(Vorrat.neu("lagerboden", Vector3(35.6, 0.02, 4.0), false).platz(["pizza"], Vector3.ZERO))
	z.bau.stehtisch("lagertisch", Vector3(41.4, 0, 0.1))
	z.treppe = Buehneneingang.neuer(z, Vector3(41.8, 0, 2.5))
	z.treppe.aktiv = false
	z.treppe.grund = Texte.text("gesperrt.treppe")
	z.add_child(z.treppe)
	z.bau.marke("marke.buehne", Vector3(40.9, 0, 2.5), Vector2(1.9, 3.7), "ziel")
	z.bau.entdeckung("entdeckung.ausguck", Vector3(41, BackstagePlan.OBEN, -7.2), 1.4)
