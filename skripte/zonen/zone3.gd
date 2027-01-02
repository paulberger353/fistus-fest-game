extends Zone
## Backstage: vom Flur über die Kreuzung ins Lager. Holger flieht zweimal. Pflichtenheft, Kapitel 14.
## Wo Räume und Türen liegen, steht in BackstagePlan, was darin steht, in BackstageDinge.

const GARDEROBE := Rect2(11, 5, 10, 10)
## Mit dem Platz hinter dem Bühnenvorhang
const LAGER := Rect2(29, -8, 15, 16)
const HINTERTUER := Vector3(38, 0, -9.6)
## Bis hierher kommen gerufene Roadies herein, ehe sie angreifen
const HEREIN := Vector3(38, 0, -5.4)
## Durch die Flurtür in die Garderobe, dann hinten durch den Kleiderschrank ins Lager
const FLUCHT_1: Array[Vector3] = [Vector3(16, 0, 3.6), Vector3(16, 0, 6.4), Vector3(13, 0, 12.5)]
const FLUCHT_2: Array[Vector3] = [Vector3(19.5, 0, 7), Vector3(28, 0, 7), Vector3(30.2, 0, 7), Vector3(30.2, 0, 3), Vector3(38, 0, -3)]
## Wo das Pärchen je Raum steht und wohin es schaut: neben dem Weg, nie darin
const PAAR := {"spinde": [Vector3(9, 0, -2.2), 90], "vip": [Vector3(9.6, 0, -8.5), 30], "kreuzung": [Vector3(13, 0, 3.4), 20], "kueche": [Vector3(9, 0, 7), 70],
	"garderobe": [Vector3(20.0, 0, 12.8), 150], "kostuem": [Vector3(23.5, 0, 6.5), 90], "lager": [Vector3(33.8, 0, -5.9), 40],
	"raucher": [Vector3(15.1, 0, -8.9), 60], "instrumente": [Vector3(19.0, 0, -9.2), 100], "klo": [Vector3(22.9, 0.12, 5.3), 20], "flur_ost": [Vector3(22.35, 0, -0.98), 90], "gang": [Vector3(0.8, 0, -11.3), 45]}
## Leute mit Bändchen: Ort, Blick, was sie in der Hand haben. Neben den Wegen, und nie dort, wo Holger kämpft.
const LEUTE := [[Vector3(12.45, 0, -8.55), Vector3(11.5, 0, -8.5), "joint"], [Vector3(9.2, 0, -4.1), Vector3(9.2, 0, -5.2), "schnaps"], [Vector3(9.2, 0, -5.2), Vector3(9.2, 0, -4.1), "becher"],
	[Vector3(3.0, 0, 7.0), Vector3(4.0, 0, 7.2), "flasche_gruen"], [Vector3(4.0, 0, 7.2), Vector3(3.0, 0, 7.0), "becher"], [Vector3(25.0, 0, 3.3), Vector3(24.0, 0, 1.8), "flasche_braun"]]
## Auf der Palettenbank der Raucherkammer, siehe Gesellschaft.sitzplaetze
const SITZE := [[Vector3(11.42, 0, -7.5), 90.0, [1.0], 0.0, 0.46, 1.0, ""]]
const KOTZORTE := [[Vector3(25.4, 0, 5.2), Vector3(25.4, 0, 6)]]
const ECKEN: Array[Vector3] = [Vector3(31.8, 0, -4.8), Vector3(38.8, 0, -4.8), Vector3(38.6, 0, 3.2), Vector3(31.8, 0, 3.2)]
## Diese drei Türen gehen erst mit Holgers zweiter Flucht auf
const LAGERTUEREN := ["lager", "kostuem", "steg"]

enum Schritt { ANKUNFT, FLUR, TUER, GARDEROBE, LAGER, TREPPE }

var schritt_nr := Schritt.ANKUNFT
var holger: Holger
## Name aus BackstagePlan -> Tür
var tueren := {}
var vip: Tuer
var garderobe: Tuer
var lager: Tuer
var treppe: Buehneneingang
var till: Till
var paar: Paerchen
var flur_leute: Array[Roadie] = []
var garderobe_leute: Array[Roadie] = []
var lager_leute: Array[Roadie] = []

var _verstaerkung := -1.0
var _ruft := 0.0
var _zeit := 0.0
var _verlaesst := false
var _tuerblick := 0.0
## Als Udo: so lange steht er schon bei Holger, und so lange redet der nur noch, statt zu kämpfen
var _draengt := 0.0
var _lager_still := 0.0
## Nach dem Auffliegen ruft Holger in kürzeren Abständen
var _wild := false


func _baue() -> void:
	nummer = 3
	start = Vector3(1.0, 0.02, 0)
	start_blick = -90.0
	# Bis das Lager offen ist, torkeln Besiegte vorn hinaus
	ausgang = Vector3(0.4, 0, 0)
	foto_platz = Vector3(24, 0.02, 0)
	foto_blick = 90.0
	umwelt = bau.umgebung(Color("#0c0a10"), Color("#a4a8b0"), 0.45, 0.01)
	tueren = BackstagePlan.baue(self, bau)
	vip = tueren.vip
	garderobe = tueren.garderobe
	lager = tueren.lager
	for n: String in LAGERTUEREN:
		tueren[n].verschlossen = true
		tueren[n].grund = Texte.text("gesperrt." + n)
	# Durch die Hintertür kommen nur Roadies
	var k := Bau.koerper(Vector3(1.6, 2.4, 0.3))
	k.collision_layer = Kaempfer.EBENE_FIGUREN
	k.position = Vector3(38, 0, -8)
	add_child(k)
	BackstageDinge.stelle_auf(self)
	BackstageAusstattung.stelle_auf(self, tueren)
	BackstageDouble.baue(self)
	tarnung.aufgeflogen.connect(_aufgeflogen)
	Ton.schleife("umgebung_backstage" if Ton.gibt_es("umgebung_backstage") else "umgebung_club", self)


func _ready() -> void:
	super()
	get_viewport().use_occlusion_culling = true


## Wo das Pärchen auftauchen kann, führt kein Weg der anderen hindurch
func _backe() -> void:
	var halter: Array[Node] = []
	for r: String in PAAR:
		var k := Bau.koerper(Vector3(0.7, 1.8, 0.7))
		k.position = PAAR[r][0]
		netz.add_child(k)
		halter.append(k)
	super()
	for k in halter:
		k.free()


func _exit_tree() -> void:
	super()
	get_viewport().use_occlusion_culling = false


## Am Ende des Bühneneingangs
func gehe_auf_die_buehne() -> void:
	if not _verlaesst:
		_verlaesst = true
		if freies_spiel:
			Spiel.wechsle(4, "buehne", "buehne")
		else:
			Spiel.betrete(4)


func schritt_bei(ort: Vector3) -> String:
	if ort.y > 2.0:
		return "schritt_gitter"
	var r := BackstagePlan.raum_bei(ort)
	return schritt if r.is_empty() else BackstagePlan.RAEUME[r].klang


func _bevoelkere() -> void:
	Fundessen.verteile(self)
	Waffenplatz.stelle_auf(self)
	Revier.stelle_auf(self)
	holger = Holger.neuer()
	holger.position = Vector3(19.0, 0, -0.5)
	holger.rotation.y = PI / 2.0
	holger.ecken = ECKEN.duplicate()
	sprecher["Holger"] = holger
	holger.entkommen.connect(_holger_da)
	holger.liegt_endlich.connect(_holger_liegt)
	add_child(holger)
	for p: Vector3 in [Vector3(15.5, 0, -2.4), Vector3(17.4, 0, 2.2)]:
		flur_leute.append(_roadie(p, 90))
	for p: Vector3 in [Vector3(13.4, 0, 8.6), Vector3(18.6, 0, 11.2)]:
		garderobe_leute.append(_roadie(p, 0))
	for p: Vector3 in [Vector3(34, 0, -0.5), Vector3(37.4, 0, -3.4), Vector3(35.2, 0, 2.6)]:
		lager_leute.append(_roadie(p, 90))
	# Nach einem K. o. setzt er sich wieder hin, nach einem Mord bleibt das Sofa leer
	if not "bjoern" in Spiel.stand.tot:
		till = Till.neuer(Vector3(2.98, 0.62, -6.5), Vector3(4.1, 0.62, -6.5))
		sprecher["Till"] = till
		add_child(till)
	var wege := {}
	for t: Dictionary in BackstagePlan.TUEREN:
		for r: String in [_paarraum(t.a), _paarraum(t.b)]:
			if PAAR.has(r):
				wege.get_or_add(r, []).append(Vector3(t.ort.x, t.get("ab", 0.0), t.ort.y))
	paar = Paerchen.neu(PAAR, func(ort: Vector3) -> String: return _paarraum(BackstagePlan.raum_bei(ort)), wege)
	paar.position = PAAR.spinde[0]
	paar.rotation_degrees.y = PAAR.spinde[1]
	paar.hier = "spinde"
	add_child(paar)
	# Zwei wollen nur ihre Ruhe
	for r: Roadie in [_roadie(Vector3(8.6, 0, 3.0), 0), _roadie(Vector3(12.2, 0, -7.4), -90)]:
		if r:
			r.macht_pause = true
			r.ruht_immer = true
	_stelle_leute()
	Ton.musikfilter(0.0)
	Ton.musik("jazz")
	Ton.durch_die_wand("techno")
	if Spiel.ist_frei():
		_ohne_holger()


## Freies Spiel: Holger feiert vorn im Club, jede Tür ist offen, und die Roadies haben Feierabend
func _ohne_holger() -> void:
	schritt_nr = Schritt.TREPPE
	holger.liegt = true
	holger.visible = false
	holger.collision_layer = 0
	holger.collision_mask = 0
	holger.remove_from_group("figuren")
	holger.process_mode = Node.PROCESS_MODE_DISABLED
	oeffne_lager()
	for t: Tuer in tueren.values():
		t.verschlossen = false
	treppe.aktiv = true
	for r: Kaempfer in get_tree().get_nodes_in_group("figuren"):
		if r is Roadie:
			r.mach_feierabend()


func _stelle_leute() -> void:
	for l: Array in LEUTE:
		var g := Gast.neu("meckerer" if l[2] != "becher" else "aengstlich", l[0])
		# In ihrem Raum bleiben sie. Nur wer am Klo steht, muss auch mal.
		g.steht_fest = l != LEUTE[-1]
		g.sache = Sache.neu(l[2])
		stelle_gast({"ort": l[0], "blick": l[1]}, g)
	var sitzt := Gast.neu("meckerer", SITZE[0][0])
	sitzt.steht_fest = true
	stelle_gast(Gesellschaft.sitzplaetze(get_tree(), SITZE)[0], sitzt)
	var g := Gesellschaft.neu(self)
	for t: Dictionary in BackstagePlan.TUEREN:
		g.gassen.append(Rect2(t.ort - Vector2.ONE * 0.9, Vector2.ONE * 1.8))
	g.kotzorte = KOTZORTE
	g.stoffe = {"einwerfen": [BackstagePlan.RAEUME.vip.flaeche], "schniefen": [BackstagePlan.RAEUME.klo.flaeche]}
	add_child(g)


## Der Technikgang ist für das Pärchen ein einziger Raum
func _paarraum(raum: String) -> String:
	return "gang" if raum.begins_with("gang_") else raum


## null heißt: Alle, die es gibt, sind schon da oder liegen noch. Dann kommt keiner.
func ruf_stellen() -> Array[Dictionary]:
	return [{"ort": Vector3(6.0, 1.65, 1.31), "dreh": 180.0}, {"ort": Vector3(8.6, 1.55, 9.295), "dreh": 180.0, "wo": "kueche"}, {"ort": Vector3(9.3, 1.65, 1.3), "dreh": 180.0}]


## Erst wenn Holger liegt, kehrt hier Ruhe ein
func raecher_passt() -> bool:
	return freies_spiel != null or schritt_nr == Schritt.TREPPE


func _roadie(ort: Vector3, dreh: float) -> Roadie:
	var wer := Roadie.freies_aussehen(get_tree())
	if wer.is_empty():
		return null
	var r := Roadie.neu(ort, wer)
	r.wachsam = false
	r.rotation_degrees.y = dreh
	add_child(r)
	return r


## Vor der Garderobe oder vor dem Lager: Holger ist drin, so angeschlagen wie beim ersten Mal, wer davor kam, ist erledigt
func _ab_zwischenspeicher(kennung: String) -> void:
	var weg := flur_leute.duplicate()
	flur_leute.clear()
	garderobe.oeffne()
	if kennung == "lager":
		weg += garderobe_leute
		garderobe_leute.clear()
		schritt_nr = Schritt.LAGER
		oeffne_lager()
		tueren.schrank.oeffne()
		_ruft = Werte.zahl("figuren", "holger.ruft")
		holger.position = FLUCHT_2[-1]
		anzeige.zeige_leiste(holger)
		stelle_ab(Vector3(27.5, 0, 0), Vector3(32, 0, 0), Vector3(26.5, 0, -1.1))
	else:
		schritt_nr = Schritt.TUER
		holger.position = FLUCHT_1[-1]
		stelle_ab(Vector3(14.8, 0, 3.2), Vector3(16, 0, 5), Vector3(14.95, 0, 4.4), Vector3(13.85, 0, 3.6))
	for r in weg:
		if r:
			r.queue_free()
	holger.schon_da(kennung, Spiel.stand.merker.speicher_wert)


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
	_stosse_tueren_auf(delta)
	if _zeit >= 2.0 and _zeit - delta < 2.0 and Spiel.stand.dauerhaft.niederlagen.is_empty():
		krawatte.sage(Texte.text("krawatte.zone_3"), 1)
	match schritt_nr:
		Schritt.ANKUNFT:
			if holger.abstand(f) < 9.0 and holger.freie_bahn(f) or holger.leben < holger.leben_max:
				schritt_nr = Schritt.FLUR
				_draengt = 0.0
				if Tarnung.gilt():
					tarnung.sprich(holger, Texte.zufall("double.holger_flur"))
				else:
					holger.sagt(Texte.text("holger.frage"))
				_hetze(flur_leute)
		Schritt.FLUR:
			# Dem falschen Udo verspricht er noch etwas, dann läuft er vor ihm weg
			_draengt += delta if Tarnung.gilt() else 0.0
			if Tarnung.gilt() and _draengt < 2.5 and holger.leben >= holger.leben_max:
				return
			if Tarnung.gilt() or _alle_erledigt(flur_leute) or holger.abstand(f) < Werte.zahl("figuren", "holger.flucht") or holger.leben < holger.leben_max:
				schritt_nr = Schritt.TUER
				krawatte.hinweis("holger")
				garderobe.oeffne()
				holger.fliehe(FLUCHT_1, "garderobe")
		Schritt.TUER:
			if holger.lage == Holger.Lage.GARDEROBE and _im_raum(GARDEROBE):
				schritt_nr = Schritt.GARDEROBE
				_hetze(garderobe_leute)
				anzeige.zeige_leiste(holger)
				_draengt = 0.0
				_verstaerkung = Werte.zahl("zonen", "zone3.garderobe_verstaerkung")
		Schritt.GARDEROBE:
			_kampf_garderobe(delta)
		Schritt.LAGER:
			_kampf_lager(delta)


## Wer läuft und an eine geschlossene Tür kommt, stößt sie auf. Abgeschlossen ist nur das Lager.
func _stosse_tueren_auf(delta: float) -> void:
	_tuerblick -= delta
	if _tuerblick > 0.0:
		return
	_tuerblick = 0.1
	var zu: Array = tueren.values().filter(func(t: Tuer) -> bool: return not t.offen and not t.verschlossen)
	if zu.is_empty():
		return
	for k: Kaempfer in get_tree().get_nodes_in_group("figuren"):
		if k._laufziel == Vector3.INF or k.liegt or k.fliegt:
			continue
		for t: Tuer in zu:
			if Kaempfer.weit(k.global_position, t.global_position) < 0.9:
				t.oeffne()


func _im_raum(r: Rect2) -> bool:
	var f := Spiel.fistus
	return f != null and r.has_point(Vector2(f.global_position.x, f.global_position.z))


func _kampf_garderobe(delta: float) -> void:
	# Udo will sein Geld: Rückt er ihm auf die Pelle, rennt Holger auch ohne Prügel los
	var udo := Tarnung.gilt()
	_draengt = _draengt + delta if udo and holger.lage == Holger.Lage.GARDEROBE and holger.abstand(Spiel.fistus) < Werte.zahl("zonen", "tarnung.draengt_weit") else 0.0
	if _verstaerkung > 0.0 and not udo:
		_verstaerkung -= delta
		if _verstaerkung <= 0.0:
			for i in 2:
				_dazu(garderobe_leute, _roadie(_ungesehen([Vector3(26.5 + i, 0, -0.4), Vector3(4.0 + i, 0, -11), Vector3(27.2, 0, 3.0 + i)]), 90))
			_hetze(garderobe_leute)
	var genug := holger.verlust >= Werte.zahl("figuren", "holger.mindestens") or holger.leben <= Werte.zahl("figuren", "holger.mindestens")
	if genug or _draengt >= Werte.zahl("zonen", "tarnung.draengt") or ((_verstaerkung <= 0.0 or udo) and _alle_erledigt(garderobe_leute)):
		schritt_nr = Schritt.LAGER
		oeffne_lager()
		_ruft = Werte.zahl("figuren", "holger.ruft")
		tueren.schrank.oeffne()
		holger.fliehe(FLUCHT_2, "lager")


## Alle drei Wege ins Lager, und Besiegte gehen ab jetzt hinten hinaus
func oeffne_lager() -> void:
	ausgang = HINTERTUER
	for n: String in LAGERTUEREN:
		tueren[n].verschlossen = false
		tueren[n].oeffne()


## Der erste dieser Orte, den Fistus nicht sieht
func _ungesehen(orte: Array) -> Vector3:
	var f := Spiel.fistus
	for o: Vector3 in orte:
		var frage := PhysicsRayQueryParameters3D.create(f.augen(), o + Vector3.UP * 1.4, Kaempfer.EBENE_WELT)
		if f.global_position.distance_to(o) > 3.0 and not get_world_3d().direct_space_state.intersect_ray(frage).is_empty():
			return o
	return orte[0]


func _kampf_lager(delta: float) -> void:
	if holger.lage != Holger.Lage.LAGER or not _im_raum(LAGER):
		return
	zwischenspeicher("lager", holger.leben)
	if Tarnung.gilt():
		_gage_im_lager(delta)
		return
	lager_leute = lager_leute.filter(func(r: Variant) -> bool: return is_instance_valid(r))
	_hetze(lager_leute.filter(func(r: Roadie) -> bool: return r.im_dienst() and not r.wuetend))
	if _ruf_lohnt():
		_ruft -= delta
	if _ruft > 0.0:
		return
	_ruft = Werte.zahl("zonen", "tarnung.ruft_wild") if _wild else Werte.zahl("figuren", "holger.ruft")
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


## Udo ist da: Holger steht still und redet, bis ihn einer haut. Lässt Fistus sich Zeit, drängelt die Krawatte.
func _gage_im_lager(delta: float) -> void:
	if _lager_still == 0.0 and not holger.kennt_ihn():
		tarnung.sprich(holger, Texte.text("double.holger_lager"))
	var mahnt := Werte.zahl("zonen", "tarnung.lager_mahnt")
	var davor := floorf(_lager_still / mahnt)
	_lager_still += delta
	if floorf(_lager_still / mahnt) != davor:
		krawatte.sage(Texte.text("krawatte.double_lager"), 1)


## Alle drei Gruppen werden wieder wach, los geht nur die, bei der Fistus gerade sein soll
func _aufgeflogen(_grund: String) -> void:
	if freies_spiel or schritt_nr == Schritt.TREPPE:
		return
	_wild = true
	_ruft = 0.0
	holger.raste_aus()
	for r: Variant in flur_leute + garderobe_leute + lager_leute:
		if is_instance_valid(r):
			r.wachsam = true
	var dient := func(r: Variant) -> bool: return is_instance_valid(r) and r.im_dienst()
	if schritt_nr in [Schritt.FLUR, Schritt.TUER]:
		_hetze(flur_leute.filter(dient))
	elif schritt_nr == Schritt.GARDEROBE:
		_hetze(garderobe_leute.filter(dient))


## Steht Fistus auf dem Laufsteg, wartet Holger mit dem nächsten Zettel, bis die letzten Roadies oben sind
func _ruf_lohnt() -> bool:
	var hoch := Spiel.fistus.global_position.y
	if absf(holger.global_position.y - hoch) < Kaempfer.STOCKWERK:
		return true
	var da := lager_leute.filter(func(r: Roadie) -> bool: return r.im_dienst())
	return da.is_empty() or da.any(func(r: Roadie) -> bool: return absf(r.global_position.y - hoch) < Roadie.STUFE)


func _dazu(leute: Array[Roadie], r: Roadie) -> void:
	if r:
		leute.append(r)


func _holger_da(wohin: String) -> void:
	if wohin == "garderobe":
		zwischenspeicher("garderobe", holger.leben)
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

## Über offene Türen vom Raum, in dem Fistus steht, bis dorthin
func erreichbar(n: Node3D) -> bool:
	var ziel := BackstagePlan.raum_bei(n.global_position)
	var da := [BackstagePlan.raum_bei(Spiel.fistus.global_position)]
	var i := 0
	while i < da.size():
		for t: Dictionary in BackstagePlan.TUEREN:
			if t.name.is_empty() or tueren[t.name].offen:
				for p: Array in [[t.a, t.b], [t.b, t.a]]:
					if p[0] == da[i] and not p[1] in da:
						da.append(p[1])
		i += 1
	return ziel in da and not ziel in ["rampe", "vip"]


## Abgeschlossene Türen kennt das Wegenetz nicht, deshalb nennt der Weg hierher auch die nächste davon
func _hinter_tuer(tuer: Tuer, danach: Dictionary) -> Dictionary:
	return danach if tuer.offen else {"name": "Tür öffnen", "tat": "benutzen", "ziel": tuer}


func naechstes_ziel() -> Dictionary:
	if freies_spiel:
		return freies_spiel.testziel()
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
			return {"name": "Zu Holger", "tat": "gehen", "ort": Vector3(17, 0, 0)}
		Schritt.TUER:
			if holger.lage == Holger.Lage.FLIEHT:
				return {"name": "Holger rennt", "tat": "warten"}
			return _hinter_tuer(garderobe, {"name": "In die Garderobe", "tat": "gehen", "ort": Vector3(16, 0, 7.5)})
		Schritt.GARDEROBE:
			if holger.lage == Holger.Lage.GARDEROBE:
				return {"name": "Holger %d" % int(holger.leben / 20.0), "tat": "schlagen", "ziel": holger}
		Schritt.LAGER:
			if holger.lage == Holger.Lage.LAGER:
				return {"name": "Holger im Lager %d" % int(holger.leben / 10.0), "tat": "schlagen" if holger.betaeubt_zeit > 0.0 else "treten", "ziel": holger}
			return {"name": "Ins Lager", "tat": "gehen", "ort": Vector3(31, 0, 0)}
		Schritt.TREPPE:
			return {"name": "Zur Bühne", "tat": "benutzen", "ziel": treppe}
	return {"name": "Abwarten", "tat": "warten"}


func gegner_name() -> String:
	return "holger" if schritt_nr in [Schritt.GARDEROBE, Schritt.LAGER] else ""
