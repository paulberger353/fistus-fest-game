extends Zone
## Backstage: Flur, VIP-Raum, Ingos Garderobe und Lager. Holger flieht zweimal. Pflichtenheft, Kapitel 14.

const HOEHE := 3.5
const WAND := Color("#666c74")
const LAGERWAND := Color("#5e5848")
const GARDEROBE := Rect2(11, 1.5, 6, 6)
const LAGER := Rect2(24, -4, 10, 8)
const HINTERTUER := Vector3(29, 0, -5.4)
## Bis hierher kommen gerufene Roadies herein, ehe sie angreifen
const HEREIN := Vector3(29, 0, -2.9)

enum Schritt { ANKUNFT, FLUR, TUER, GARDEROBE, LAGER, TREPPE }

var schritt_nr := Schritt.ANKUNFT
var holger: Holger
var vip: Tuer
var garderobe: Tuer
var lager: Tuer
var treppe: Benutzbar
var flur_leute: Array[Roadie] = []
var garderobe_leute: Array[Roadie] = []
var lager_leute: Array[Roadie] = []

var _verstaerkung := -1.0
var _ruft := 0.0
var _zeit := 0.0
var _verlaesst := false


func _baue() -> void:
	nummer = 3
	start = Vector3(1.0, 0.02, 0)
	start_blick = -90.0
	# Bis das Lager offen ist, torkeln Besiegte vorn hinaus
	ausgang = Vector3(0.4, 0, 0)
	foto_platz = Vector3(20.5, 0.02, 0)
	foto_blick = 90.0
	umwelt = bau.umgebung(Color("#0c0a10"), Color("#a4a8b0"), 0.85, 0.01)
	_raeume()
	boden_klang(Rect2(4, -8.5, 8, 7), "schritt_teppich")
	boden_klang(GARDEROBE, "schritt_teppich")
	_flur()
	_vip()
	_garderobe()
	_lager()
	BackstageRaum.baue(self, "backstage_flur", 31, BackstageRaum.flur)
	BackstageRaum.baue(self, "backstage_vip", 32, BackstageRaum.vip)
	BackstageRaum.baue(self, "backstage_garderobe", 33, BackstageRaum.garderobe)
	BackstageRaum.baue(self, "backstage_portraet", 34, BackstageRaum.portraet, false)
	BackstageRaum.baue(self, "backstage_sofa", 35, BackstageRaum.sofa)
	BackstageRaum.baue(self, "backstage_lager", 36, BackstageRaum.lager)
	for t: Tuer in [vip, garderobe]:
		var blatt: Node3D = t.get_child(0)
		BackstageRaum.baue(blatt, "backstage_tuerblatt", 37, BackstageRaum.tuerblatt.bind(1.2, 2.2), false)
	Ton.schleife("umgebung_backstage" if Ton.gibt_es("umgebung_backstage") else "umgebung_club", self)


func _raeume() -> void:
	bau.boden(Vector2(-0.3, -1.5), Vector2(24, 1.5), Color("#4a4a4c"))
	bau.boden(Vector2(4, -8.5), Vector2(12, -1.5), Color("#4a2844"))
	bau.boden(Vector2(11, 1.5), Vector2(17, 7.5), Color("#5a4032"))
	bau.boden(Vector2(24, -4), Vector2(34, 4), Color("#48443e"))
	bau.boden(Vector2(27, -7), Vector2(31, -4), Color("#2a2828"))
	bau.wand(Vector2(-0.3, -1.5), Vector2(24, -1.5), HOEHE, WAND, [[8.0, 1.2, 2.2]])
	bau.wand(Vector2(-0.3, 1.5), Vector2(24, 1.5), HOEHE, WAND, [[14.0, 1.2, 2.2]])
	bau.wand(Vector2(-0.3, -1.5), Vector2(-0.3, 1.5), HOEHE, WAND)
	bau.wand(Vector2(24, -4), Vector2(24, 4), HOEHE, LAGERWAND, [[0.0, 1.6, 2.4]])
	for r: Rect2 in [Rect2(4, -8.5, 8, 7), Rect2(11, 1.5, 6, 6)]:
		var ton := Color("#5a2c46") if r.position.y < 0.0 else Color("#6e4650")
		bau.wand(r.position, Vector2(r.position.x, r.end.y), HOEHE, ton)
		bau.wand(Vector2(r.end.x, r.position.y), r.end, HOEHE, ton)
		var z := r.position.y if r.position.y < 0.0 else r.end.y
		bau.wand(Vector2(r.position.x, z), Vector2(r.end.x, z), HOEHE, ton)
	bau.wand(Vector2(24, -4), Vector2(34, -4), HOEHE, LAGERWAND, [[29.0, 1.4, 2.3]])
	bau.wand(Vector2(24, 4), Vector2(34, 4), HOEHE, LAGERWAND)
	bau.wand(Vector2(34, -4), Vector2(34, 4), HOEHE, LAGERWAND)
	for w: Array in [[Vector2(27, -7), Vector2(31, -7)], [Vector2(27, -7), Vector2(27, -4)], [Vector2(31, -7), Vector2(31, -4)]]:
		bau.wand(w[0], w[1], HOEHE, Color("#1c1a1a"))
	for d: Array in [[Vector3(12, HOEHE, 0), Vector3(24.6, 0.2, 3.3)], [Vector3(8, HOEHE, -5), Vector3(8.3, 0.2, 7)], [Vector3(14, HOEHE, 4.5), Vector3(6.3, 0.2, 6)], [Vector3(29, HOEHE, -1.5), Vector3(10.3, 0.2, 11.3)]]:
		add_child(Bau.klotz(d[0], d[1], Color("#26222a")))
	vip = Tuer.neu(Vector3(8, 0, -1.5), 1.2, 2.2, 0, Color("#54453e"))
	garderobe = Tuer.neu(Vector3(14, 0, 1.5), 1.2, 2.2, 0, Color("#54453e"))
	lager = Tuer.neu(Vector3(24, 0, 0), 1.6, 2.4, 90, Color("#4a5a50"))
	lager.verschlossen = true
	lager.grund = Texte.text("gesperrt.lager")
	for t: Tuer in [vip, garderobe, lager]:
		add_child(t)
	# Durch die Hintertür kommen nur Roadies
	var k := Bau.koerper(Vector3(1.6, 2.4, 0.3))
	k.collision_layer = Kaempfer.EBENE_FIGUREN
	k.position = Vector3(29, 0, -4)
	add_child(k)


func _flur() -> void:
	for d: Array in [["flurkisten_1", Vector3(4, 0, -0.75), Vector3(1.4, 1.7, 1.3)], ["flurkisten_2", Vector3(12, 0, 0.75), Vector3(1.2, 1.7, 1.3)], ["flurkisten_3", Vector3(18, 0, -0.75), Vector3(1.4, 1.7, 1.3)]]:
		BackstageRaum.kleide(bau.stapel(d[0], d[1], d[2]), "backstage_" + d[0], BackstageRaum.flightstapel.bind(d[2]))
	bierkasten(Vector3(1.6, 0, 1.1))
	for x: float in [2.5, 9.5, 16.0, 22.0]:
		var netz := Kulisse.haenge_an(self, Kulisse.hole("backstage_roehre", 1, BackstageRaum.roehre))[0]
		netz.position = Vector3(x, 3.3, 0)
		var licht := bau.licht(Vector3(x, 2.95, 0), Color("#d4f2e0"), 1.9, 6.5)
		if x == 16.0:
			add_child(Flackern.neu(netz, 1.25, 0.35, Vector2(4.0, 9.0), licht))
	bau.schild(Texte.alle("schild.flur")[0], Vector3(4, 2.3, -1.32), 0, 0.14)
	bau.schild(Texte.alle("schild.flur")[1], Vector3(18, 2.3, -1.32), 0, 0.14)
	bau.schild(Texte.alle("schild.flur")[2], Vector3(23.8, 2.8, 0), -90, 0.25, Color("#ffe08a"))


func _vip() -> void:
	bau.sperre(Vector3(8, 0, -7.7), Vector3(2.2, 0.8, 0.9))
	var t := bau.tisch("bjoerntisch", Vector3(8, 0, -5.8), Vector3(1.8, 0.5, 0.9))
	BackstageRaum.kleide(t, "backstage_bjoerntisch", BackstageRaum.vip_tisch)
	t.vorrat = Vorrat.neu("bjoern", Vector3(8, 0.5, -5.8))
	var arten := []
	for a: Array in [["tuetchen", 4], ["pille", 4], ["pilz", 3], ["joint", 2], ["schnaps", 2]]:
		for i in a[1]:
			arten.append(a[0])
	for i in arten.size():
		t.vorrat.platz([arten[i]], Vector3(-0.72 + (i % 5) * 0.36, 0, -0.28 + (i / 5) * 0.28))
	add_child(t.vorrat)
	bau.schild(Texte.alle("schild.vip")[0], Vector3(8, 2.6, -1.32), 0, 0.12, Color("#ffe08a"))
	bau.sperre(Vector3(4.6, 0.8, -5), Vector3(0.08, 1.2, 1.6))
	bau.schild(Texte.alle("schild.vip")[1], Vector3(4.68, 1.4, -5), 90, 0.12, Color("#303040"))
	bau.licht(Vector3(8, 2.7, -4.6), Color("#ff86a4"), 2.6, 7.0)
	bau.licht(Vector3(8, 2.4, -7.6), Color("#ff3fae"), 1.1, 4.0)
	bau.licht(Vector3(11.3, 1.5, -7.7), Color("#ffb060"), 0.9, 3.5)
	bau.licht(Vector3(5.2, 2.4, -3.0), Color("#d870ff"), 2.4, 5.0)


func _garderobe() -> void:
	bau.sperre(Vector3(16.6, 0, 4.5), Vector3(0.5, 0.8, 2.2))
	add_child(Vorrat.neu("garderobe", Vector3(16.5, 0.82, 4.5)).platz(["tuetchen"], Vector3(0, 0, -0.5)).platz(["tuetchen"], Vector3(0, 0, 0)).platz(["schnaps"], Vector3(0, 0, 0.5)))
	bau.schild(Texte.alle("schild.ingo")[0], Vector3(14, 2.45, 1.32), 180, 0.12, Color("#ffe08a"))
	bau.schild(Texte.alle("schild.ingo")[2], Vector3(16.75, 1.7, 4.5), -90, 0.1, Color("#c03050"))
	BackstageRaum.kleide(bau.stapel("shirtkisten", Vector3(11.9, 0, 6.6), Vector3(1.2, 1.4, 1.0)), "backstage_shirtkisten", BackstageRaum.shirtstapel.bind(Vector3(1.2, 1.4, 1.0)))
	bau.schild(Texte.alle("schild.ingo")[1], Vector3(11.9, 0.9, 6.08), 180, 0.07, Color("#302820"))
	bau.licht(Vector3(14, 2.9, 4.2), Color("#ffd2a8"), 1.7, 7.0)
	bau.licht(Vector3(16.1, 1.9, 4.5), Color("#ffdc90"), 0.9, 3.2)
	bau.licht(Vector3(14, 2.8, 6.2), Color("#ff8fd0"), 0.9, 3.5)
	bau.licht(Vector3(12.0, 2.4, 5.2), Color("#b890ff"), 0.6, 3.0)


func _lager() -> void:
	for d: Array in [["lagerkisten_1", Vector3(27, 0, 1.4), Vector3(2.4, 1.6, 0.9)], ["lagerkisten_2", Vector3(30.6, 0, 1.4), Vector3(2.0, 1.6, 0.9)], ["lagerkisten_3", Vector3(27.2, 0, -1.6), Vector3(2.2, 1.6, 0.9)]]:
		BackstageRaum.kleide(bau.stapel(d[0], d[1], d[2]), "backstage_" + d[0], BackstageRaum.lagerstapel.bind(d[2]))
	bierkasten(Vector3(24.7, 0, 3.5), "lager", 3)
	bierkasten(Vector3(33.3, 0, -3.4), "lager", 3)
	add_child(Vorrat.neu("lagerboden", Vector3(29.0, 0.02, -3.4), false).platz(["pizza"], Vector3.ZERO))
	bau.schild(Texte.text("schild.lager"), Vector3(25.6, 2.4, -3.82), 0, 0.16)
	for i in 3:
		bau.sperre(Vector3(33.0 + i * 0.3, 0, 0), Vector3(0.3, 0.25 * (i + 1), 1.8))
	bau.schild(Texte.alle("schild.flur")[2], Vector3(33.75, 3.1, 0), -90, 0.25, Color("#ffe08a"), true)
	treppe = Benutzbar.neu(Texte.text("wort.oeffnen"), Vector3(33.4, 1.2, 0), func() -> void:
		if not _verlaesst:
			_verlaesst = true
			Spiel.betrete(4))
	treppe.aktiv = false
	treppe.grund = Texte.text("gesperrt.treppe")
	add_child(treppe)
	bau.licht(Vector3(26.5, 2.8, 0), Color("#ffe2a0"), 1.9, 7.5)
	bau.licht(Vector3(30.8, 2.8, -1.6), Color("#ffd880"), 1.7, 6.5)
	bau.licht(Vector3(30.8, 2.8, 2.6), Color("#ffe8b0"), 1.2, 5.0)
	bau.licht(Vector3(33.0, 2.2, 0), Color("#c870ff"), 1.6, 4.5)
	bau.licht(Vector3(29, 2.4, -5.8), Color("#60d8a0"), 0.7, 3.5)


func _bevoelkere() -> void:
	holger = Holger.neuer()
	holger.position = Vector3(11.0, 0, -0.4)
	holger.rotation.y = PI / 2.0
	holger.ecken = [Vector3(25, 0, -3.2), Vector3(33, 0, -3.0), Vector3(32.6, 0, 3.2), Vector3(25.6, 0, 3.2)]
	sprecher["Holger"] = holger
	holger.entkommen.connect(_holger_da)
	holger.liegt_endlich.connect(_holger_liegt)
	add_child(holger)
	for z: float in [-0.7, 0.8]:
		flur_leute.append(_roadie(Vector3(9.2, 0, z), 90))
	for p: Vector3 in [Vector3(12.4, 0, 3.2), Vector3(15.4, 0, 5.8)]:
		garderobe_leute.append(_roadie(p, 0))
	for p: Vector3 in [Vector3(29, 0, 0), Vector3(31.6, 0, -2.2), Vector3(28.6, 0, 3.0)]:
		lager_leute.append(_roadie(p, 90))
	Ton.musikfilter(0.0)
	Ton.musik("jazz")
	Ton.durch_die_wand("techno")


## null heißt: Alle, die es gibt, sind schon da oder liegen noch. Dann kommt keiner.
func _roadie(ort: Vector3, dreh: float) -> Roadie:
	var wer := Roadie.freies_aussehen(get_tree())
	if wer.is_empty():
		return null
	var r := Roadie.neu(ort, wer)
	r.wachsam = false
	r.rotation_degrees.y = dreh
	add_child(r)
	return r


## Vor der Lagertür: Holger ist drin, so angeschlagen wie beim ersten Mal, alle anderen sind erledigt
func _ab_zwischenspeicher(_kennung: String) -> void:
	for r in flur_leute + garderobe_leute:
		if r:
			r.queue_free()
	flur_leute.clear()
	garderobe_leute.clear()
	schritt_nr = Schritt.LAGER
	garderobe.oeffne()
	lager.verschlossen = false
	lager.oeffne()
	ausgang = HINTERTUER
	_ruft = Werte.zahl("figuren", "holger.ruft")
	holger.position = Vector3(32, 0, -2.6)
	holger.schon_im_lager(Spiel.stand.merker.speicher_wert)
	anzeige.zeige_leiste(holger)
	stelle_ab(Vector3(21.6, 0, 0), Vector3(30, 0, 0), Vector3(22.9, 0, 1.1))


# --- Ablauf ---------------------------------------------------------------

func _alle_erledigt(leute: Array[Roadie]) -> bool:
	return leute.all(func(r: Variant) -> bool: return not is_instance_valid(r) or not r.im_dienst())


func _hetze(leute: Array[Roadie]) -> void:
	for r: Variant in leute:
		if is_instance_valid(r):
			r.werde_wuetend()


func _ablauf(delta: float) -> void:
	var f := Spiel.fistus
	if f == null or _verlaesst:
		return
	_zeit += delta
	if _zeit >= 2.0 and _zeit - delta < 2.0 and Spiel.stand.dauerhaft.niederlagen.is_empty():
		krawatte.sage(Texte.text("krawatte.zone_3"), 1)
	match schritt_nr:
		Schritt.ANKUNFT:
			if holger.abstand(f) < 9.0 and holger.freie_bahn(f) or holger.leben < holger.leben_max:
				schritt_nr = Schritt.FLUR
				holger.sagt(Texte.text("holger.frage"))
				_hetze(flur_leute)
		Schritt.FLUR:
			if _alle_erledigt(flur_leute) or holger.abstand(f) < Werte.zahl("figuren", "holger.flucht") or holger.leben < holger.leben_max:
				schritt_nr = Schritt.TUER
				krawatte.hinweis("holger")
				garderobe.oeffne()
				holger.fliehe([Vector3(14, 0, 0.6), Vector3(14, 0, 2.4), Vector3(14, 0, 6.2)], "garderobe")
		Schritt.TUER:
			if holger.lage == Holger.Lage.GARDEROBE and _im_raum(GARDEROBE):
				schritt_nr = Schritt.GARDEROBE
				_hetze(garderobe_leute)
				anzeige.zeige_leiste(holger)
				_verstaerkung = Werte.zahl("zonen", "zone3.garderobe_verstaerkung")
		Schritt.GARDEROBE:
			_kampf_garderobe(delta)
		Schritt.LAGER:
			_kampf_lager(delta)


func _im_raum(r: Rect2) -> bool:
	var f := Spiel.fistus
	return r.has_point(Vector2(f.global_position.x, f.global_position.z))


func _kampf_garderobe(delta: float) -> void:
	if _verstaerkung > 0.0:
		_verstaerkung -= delta
		if _verstaerkung <= 0.0:
			for i in 2:
				_dazu(garderobe_leute, _roadie(Vector3(20.5 + i, 0, -0.4), 90))
			_hetze(garderobe_leute)
	var genug := holger.verlust >= Werte.zahl("figuren", "holger.mindestens") or holger.leben <= Werte.zahl("figuren", "holger.mindestens")
	if genug or (_verstaerkung <= 0.0 and _alle_erledigt(garderobe_leute)):
		schritt_nr = Schritt.LAGER
		lager.verschlossen = false
		ausgang = HINTERTUER
		lager.oeffne()
		_ruft = Werte.zahl("figuren", "holger.ruft")
		holger.fliehe([Vector3(14, 0, 2.4), Vector3(14, 0, 0.4), Vector3(23, 0, 0), Vector3(25.2, 0, 0), Vector3(32, 0, -2.6)], "lager")


func _kampf_lager(delta: float) -> void:
	if holger.lage != Holger.Lage.LAGER or not _im_raum(LAGER):
		return
	zwischenspeicher("lager", holger.leben)
	lager_leute = lager_leute.filter(func(r: Variant) -> bool: return is_instance_valid(r))
	_hetze(lager_leute.filter(func(r: Roadie) -> bool: return r.im_dienst() and not r.wuetend))
	_ruft -= delta
	if _ruft > 0.0:
		return
	_ruft = Werte.zahl("figuren", "holger.ruft")
	# Der Zettel ist auch weg, wenn schon alle da sind. So ist nach drei Rufen immer Schluss.
	if not holger.rufe():
		return
	var da := lager_leute.filter(func(r: Roadie) -> bool: return r.im_dienst()).size()
	for i in mini(2, int(Werte.zahl("figuren", "holger.roadies")) - da):
		var daneben := Vector3(i * 0.9 - 0.45, 0, 0)
		var r := _roadie(HINTERTUER + daneben, 180)
		if r:
			r.tritt_ein = HEREIN + daneben * 1.4
			lager_leute.append(r)
			r.werde_wuetend()


func _dazu(leute: Array[Roadie], r: Roadie) -> void:
	if r:
		leute.append(r)


func _holger_da(wohin: String) -> void:
	if wohin == "garderobe" and not _im_raum(GARDEROBE) and not fistus_nah(garderobe.global_position, 1.2):
		garderobe.schliesse()


func _holger_liegt() -> void:
	schritt_nr = Schritt.TREPPE
	Spiel.stand.dauerhaft.niederlagen.erase("holger")
	treppe.aktiv = true
	anzeige.zeige_leiste(null)
	for r: Kaempfer in get_tree().get_nodes_in_group("figuren"):
		if r is Roadie:
			r.mach_feierabend()


# --- Aufgabe und Marke -----------------------------------------------------

func aufgabe() -> String:
	match schritt_nr:
		Schritt.FLUR:
			return Texte.text("aufgabe.holger_flur")
		Schritt.TUER:
			return Texte.text("aufgabe.holger_garderobe")
		Schritt.GARDEROBE:
			return Texte.text("aufgabe.holger_haue")
		Schritt.LAGER:
			if holger.lage != Holger.Lage.LAGER or not _im_raum(LAGER):
				return Texte.text("aufgabe.holger_hinterher")
			return Texte.text("aufgabe.holger_muede") if holger.ausser_puste else Texte.text("aufgabe.holger_lager") % holger.rufe_uebrig()
		Schritt.TREPPE:
			return Texte.text("aufgabe.treppe")
	return super()


## Immer Holger oder die Tür zu ihm, zuletzt die Treppe. Auch mitten in der Prügelei, sonst sucht man danach.
func wegziel() -> Vector3:
	match schritt_nr:
		Schritt.TUER:
			if not _im_raum(GARDEROBE):
				return garderobe.global_position + Vector3.UP * 1.6
		Schritt.LAGER:
			if not _im_raum(LAGER):
				return lager.global_position + Vector3.UP * 1.6
		Schritt.TREPPE:
			return treppe.global_position + Vector3.UP * 0.6
	return holger.kopf() + Vector3.UP * 0.45


# --- Testspieler ----------------------------------------------------------

## Im VIP-Raum nur bei offener Tür, im Lager erst ab dessen Schritt
func erreichbar(n: Node3D) -> bool:
	var o := n.global_position
	return (o.z > -2.0 or o.x > 20.0 or vip.offen) and (o.x < 24.0 or lager.offen)


func naechstes_ziel() -> Dictionary:
	var f := Spiel.fistus
	var naechster: Roadie = null
	for r: Kaempfer in get_tree().get_nodes_in_group("figuren"):
		if r is Roadie and (r.wuetend or r.raucht > 0.0) and not r.liegt and r.abstand(f) < 9.0 and r.freie_bahn(f) and (naechster == null or r.abstand(f) < naechster.abstand(f)):
			naechster = r
	# Im Lager zählt Holger, die Roadies hören ohnehin erst mit ihm auf
	var jagt := schritt_nr == Schritt.LAGER and holger.lage == Holger.Lage.LAGER
	if naechster and (not jagt or naechster.abstand(f) < 1.5 and holger.abstand(f) > 2.0):
		return {"name": "Roadie %d" % Spiel.stand.statistik.get("ko", 0), "tat": "schlagen", "ziel": naechster}
	match schritt_nr:
		Schritt.ANKUNFT, Schritt.FLUR:
			return {"name": "Zu Holger", "tat": "gehen", "ort": Vector3(10, 0, 0.4)}
		Schritt.TUER:
			if holger.lage == Holger.Lage.FLIEHT:
				return {"name": "Holger rennt", "tat": "warten"}
			if not garderobe.offen:
				return {"name": "Garderobe öffnen", "tat": "benutzen", "ziel": garderobe}
			return {"name": "In die Garderobe", "tat": "gehen", "ort": Vector3(14, 0, 4)}
		Schritt.GARDEROBE:
			if holger.lage == Holger.Lage.GARDEROBE:
				return {"name": "Holger %d" % int(holger.leben / 20.0), "tat": "schlagen", "ziel": holger}
		Schritt.LAGER:
			if holger.lage == Holger.Lage.LAGER:
				return {"name": "Holger im Lager %d" % int(holger.leben / 10.0), "tat": "schlagen" if holger.betaeubt_zeit > 0.0 else "treten", "ziel": holger}
			return {"name": "Ins Lager", "tat": "gehen", "ort": Vector3(25.5, 0, 0)}
		Schritt.TREPPE:
			return {"name": "Zur Bühne", "tat": "benutzen", "ziel": treppe}
	return {"name": "Abwarten", "tat": "warten"}


func gegner_name() -> String:
	return "holger" if schritt_nr in [Schritt.GARDEROBE, Schritt.LAGER] else ""
