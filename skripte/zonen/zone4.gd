extends Zone
## Die Bühne: Ingo in drei Phasen, Pult, Lautsprechertürme, danach Schild, Lied und Schlussparty.
## Ab der Schlussparty ist sie der ganze Club samt Bühne (ClubFrei), durch den es im freien Spiel ohne Ende weitergeht.

const BODEN := 1.0
const KANTE := -12.75
const PULT := Vector3(0, BODEN, -30)
const TROMMELN := Vector3(-5.2, BODEN, -30)
const NEBEL := Vector3(5.6, BODEN, -16.8)
const PYRO := Vector3(-5.6, BODEN, -16.8)
const MENGE_VORN := Rect2(-7, -11.6, 14, 13.6)

var raum: ClubRaum
var ingo: Ingo
var pult: Pult
var tuerme: Array[Turm] = []
var nebel: Nebelmaschine
var pyro: Pyro
## Satz, den Udo sagt, sobald es brennt: Kennung der Sache -> Abschnitt
var _brandsatz := {"djpult": "ingo.pult_brennt", "buehnenvorhang": "ingo.vorhang_brennt"}
var trip: Trip
var party: Party
## Wer neben der Tanzfläche feiert
var fest: ClubFest
## Der übrige Club und seine Gäste, ab der Schlussparty
var frei: ClubFrei
var aerger := Aerger.new()
var wachen: Array[Security] = []
## Fistus gegen einen der Vier, die eigentlich nur feiern wollen
var match_: Bossmatch

var _zeit := 0.0
var _gewartet := 0.0
var _sperre: StaticBody3D
var _aufsteller: Zerstoerbar
var _geschubst := 0.0
## Im Trip sind die Portale zu
var _riegel: Array[StaticBody3D] = []
var _trommler: Figur
var _unten: Node3D


func _baue() -> void:
	nummer = 4
	# Dicht am Portal: Udo höchstens 10 m weg, das Bier in Griffweite
	start = Vector3(8.8, BODEN + 0.02, -19.2)
	start_blick = 82.0
	ausgang = Vector3(-12, 0, 11)
	foto_platz = Vector3(4.4, BODEN + 0.02, -17.4)
	foto_blick = 90.0
	raum = ClubRaum.new(self)
	raum.baue(false)
	raum.moebel()
	_sperre = bau.sperre(Vector3(0, BODEN, -11.9), Vector3(16, 7.0, 0.25))
	bau.netz("djpult", PULT, 0, 1.3).add_child(ClubFein.dazu("pult", 26.0))
	bau.sperre(PULT, Vector3(4.4, 1.6, 1.0))
	raum.ingo_schild = Neonschild.neu(Texte.alle("schild.buehne")[0])
	raum.ingo_schild.position = Vector3(0, 5.6, -31.3)
	add_child(raum.ingo_schild)
	# Wie im Club, nur tiefer: Hier hängen die Boxen davor
	for x: float in [-1, 1]:
		ClubFein.standschild(bau, Texte.alle("schild.buehne")[1 if x < 0 else 2], Vector3(x * 6.7, 2.3, -11.62), 0.2, Color("#ffe08a"), Color("#3a1030"), 0.01)
	bau.strahler(Vector3(0, 7.6, -13.9), Vector3(0, 1, -19.4), Color("#ffc67a"), 15.0, 30.0, 16.0, true).add_to_group("hauptlicht")
	_baue_vorhang()
	pult = Pult.neu(PULT + Vector3.UP * 1.285 * 1.3)
	add_child(pult)
	for x: float in [-6.8, 6.8]:
		var t := Turm.neu_turm("turm_links" if x < 0.0 else "turm_rechts")
		t.position = Vector3(x, BODEN, -14.8)
		t.gefallen.connect(_turm_gefallen)
		add_child(t)
		tuerme.append(t)
		# Vor der Membran und fest am Turm, damit es mit ihm kippt
		t.nimm_mit.call_deferred(bau.tafel(Texte.alle("schild.zone4")[3 if x < 0.0 else 4], Vector3(x, BODEN + 2.0, -14.262), 0, 0.1, Color("#ffe08a"), Color("#3a1030")))
	_schlagzeug()
	nebel = Nebelmaschine.neu_maschine(umwelt)
	nebel.position = NEBEL
	nebel.rotation.y = PI
	bau.fest.add_child(nebel)
	pyro = Pyro.neu_pyro()
	pyro.position = PYRO
	bau.fest.add_child(pyro)
	for s: Array in [[1, nebel, NEBEL + Vector3.UP * 0.55], [2, pyro, PYRO + Vector3.UP * 0.8]]:
		# Von beiden Seiten lesbar, der Weg in den Trip zeigt die Maschine von hinten
		for dreh: float in [0.0, 180.0]:
			s[1].nimm_mit.call_deferred(bau.tafel(Texte.alle("schild.zone4")[s[0]], s[2] + Vector3(0, 0, 0.015 if dreh == 0.0 else -0.015), dreh, 0.05, Color("#2a1a24"), Color("#f0e2b8"), "pappe", 0.5))
	_unten = BuehnenKulisse.stelle_auf(self)
	BuehnenFunde.stelle_auf(self)
	bau.schild(Texte.alle("schild.zone4")[0], PULT + Vector3(0, 0.9, 0.635), 0, 0.07)
	Spielfeld.stelle_auf(self)
	if not Spiel.stand.merker.fest.is_empty():
		_mach_alles_auf()
	_aufsteller = bau.ding("ingo_aufsteller", Vector3(5.2, BODEN, -30.8), Vector3(0.6, 1.8, 0.2), 1, "pappe")
	_aufsteller.mit(Einrichtung.aufsteller())
	var ort := Vector3(7.35, BODEN, -17.3)
	bierkasten(ort)
	bau.licht(Vector3(6, BODEN + 3.2, -18), Color("#ff9ae0"), 1.8, 7.0)
	bau.licht(Vector3(-6, BODEN + 3.2, -18), Color("#7ad0ff"), 1.8, 7.0)
	bau.licht(Vector3(5, BODEN + 3.4, -26), Color("#7ad0ff"), 2.2, 8.5)
	bau.licht(Vector3(-5, BODEN + 3.4, -26), Color("#ff9ae0"), 2.2, 8.5)
	Ton.schleife("umgebung_club", self)


## Der ganze Club: nichts hält ihn mehr von der Bühne oder aus einem Raum fern
func _mach_alles_auf() -> void:
	if is_instance_valid(_sperre):
		_sperre.free()
	if frei == null:
		frei = ClubFrei.neu(self, raum)
		frei.baue()
		add_child(frei)
		aerger.zone = self
		eingang_klang = "streifenvorhang"


## Schlagzeug mit Trommler, den nichts aus der Ruhe bringt
func _schlagzeug() -> void:
	bau.sperre(TROMMELN, Vector3(1.8, 1.4, 1.4))
	var trommeln := Einrichtung.schlagzeug()
	trommeln.add_child(RaumFein.dazu("schlagzeug", 22.0))
	trommeln.position = TROMMELN
	add_child(trommeln)
	var f := Figur.spielfigur("roadie_2")
	f.position = TROMMELN + Vector3(0, 0, -0.7)
	f.rotation.y = PI
	f.grundhaltung = "sitzen_reden"
	add_child(f)
	_trommler = f
	var mund := Node3D.new()
	mund.set_script(load("res://skripte/figuren/stimme.gd"))
	mund.stimme = "mann_tief"
	mund.position = f.position
	add_child(mund)
	Einstecker.an(mund, f, Einstecker.Art.SITZT, "trommler.geschlagen", 1.5)


## Goldener Stoff hinter dem Pult, die Falten in einem Zeichenaufruf
func _baue_vorhang() -> void:
	add_child(Bau.klotz(Vector3(0, BODEN, -31.81), Vector3(15.3, 6.2, 0.04), Color("#8a682c")))
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = BoxMesh.new()
	mm.instance_count = 22
	for i in 22:
		mm.set_instance_transform(i, Transform3D(Basis(Vector3.UP, 0.7).scaled_local(Vector3(0.12, 6.1, 0.12)), Vector3(-7.4 + i * 0.705, BODEN + 3.05, -31.78)))
	var falten := MultiMeshInstance3D.new()
	falten.multimesh = mm
	falten.material_override = Bau.farbe(Color("#604820"))
	add_child(falten)


func _bevoelkere() -> void:
	Fundessen.verteile(self)
	Waffenplatz.stelle_auf(self)
	Revier.stelle_auf(self)
	# Die Rohre an der Brücke und das Geländer der Empore halten nur ihn auf
	Spiel.fistus.collision_mask |= ClubAnbauten.EBENE_FISTUS_SPERRE
	menge = Menge.neu(int(Werte.zahl("zonen", "zone4.menge")), [MENGE_VORN], Vector3(0, 0, -16))
	menge.verdeckt = ClubAnbauten.hinter_wand
	add_child(menge)
	BuehnenFunde.lege_wurfzeug()
	mitleid("ingo", Vector3(9.2, BODEN, -21.5), start)
	ingo = Ingo.new()
	ingo.position = Vector3(-1.0, BODEN, -17.5)
	ingo.rotation.y = -PI / 2.0
	ingo.pult = pult
	ingo.pult_platz = PULT + Vector3(0.6, 0, 1.1)
	ingo.publikum = Vector3(0, BODEN, 0)
	sprecher["Udo"] = ingo
	add_child(ingo)
	for t in tuerme:
		t.ingo = ingo
	Ton.blechern(false)
	Ton.musikfilter(0.0)
	if not Spiel.stand.merker.fest.is_empty():
		_geht_weiter()
		return
	Ton.musik("ingo")


## Geladen mitten im Ende: gleich in die Party, in den Abspann oder ins freie Spiel
func _geht_weiter() -> void:
	_leg_udo_weg()
	Auflegen.endbild(self, raum.ingo_schild)
	match Spiel.stand.merker.fest:
		"party", "abspann":
			var dann := beginne_party if Spiel.stand.merker.fest == "party" else Ende.abrechnung.bind(self)
			if Spiel.laedt:
				Spiel.zone_fertig.connect(dann.unbind(1), CONNECT_ONE_SHOT)
			else:
				dann.call_deferred()
		_:
			_mach_platz_fuer_gaeste()
			frei.besiedle()
			add_child(aerger)
			Ton.musik("techno")
			if Spiel.stand.merker.tuer == "aufwachen" and not Spiel.stand.merker.frei.has("ort"):
				if Spiel.laedt:
					Spiel.zone_fertig.connect(Ende.wache_auf.bind(self).unbind(1), CONNECT_ONE_SHOT)
				else:
					Ende.wache_auf.call_deferred(self)


## Udo vom Pult liegt nicht mehr herum. Türme, Kanone und Nebel fragen ihn weiter, deshalb bleibt er unsichtbar da.
func _leg_udo_weg() -> void:
	ingo.liegt = true
	ingo.durchsucht = true
	ingo.ausgezogen = true
	ingo.visible = false
	ingo.collision_layer = 0
	ingo.collision_mask = 0
	ingo.remove_from_group("figuren")
	ingo.process_mode = Node.PROCESS_MODE_DISABLED


## Vor den Stufen zur Bühne und auf dem Weg zum Backstage steht keiner aus der dichten Menge
func _mach_platz_fuer_gaeste() -> void:
	menge.weiche([Rect2(-6.2, -10.2, 12.4, 11.2)], 0.0)


## Der Gang hinter der Bühne, im freien Spiel dazu der ganze Club
func ruf_stellen() -> Array[Dictionary]:
	var stellen: Array[Dictionary] = [{"ort": Vector3(12.83, 2.65, -19.0), "dreh": -90.0, "wo": "buehne"}]
	return ClubRaum.RUF_STELLEN + stellen if freies_spiel else stellen


func raecher_passt() -> bool:
	return freies_spiel != null and not (match_ and match_.laeuft()) and Spiel.fistus.global_position.z > -11.0


func gegner_name() -> String:
	if match_ and match_.laeuft():
		return match_.wer
	return "ingo" if ingo.kampf_laeuft else ""


## Udo, bis er liegt. Von der Brücke und aus der Unterbühne erst einmal die nächste Treppe. Im Trip gibt es keine Richtung.
func wegziel() -> Vector3:
	if ingo.liegt or trip or party:
		return Vector3.INF
	var o := Spiel.fistus.global_position
	var s := 1.0 if o.x > 0.0 else -1.0
	if o.y < BODEN - 0.3:
		return Vector3(s * (BuehnenPlan.AB.x + BuehnenPlan.AB.y) / 2.0, BODEN + 1.2, BuehnenPlan.AB_VON)
	if o.y > BuehnenPlan.OBEN - 0.6 or o.y > BODEN + 0.5 and absf(o.x) > BuehnenPlan.AB.y:
		return Vector3(s * BuehnenPlan.AUF, maxf(o.y - 1.5, BODEN) + 1.2, clampf(o.z - 2.0, BuehnenPlan.AUF_VON, BuehnenPlan.AUF_BIS))
	return ingo.kopf() + Vector3.UP * 0.45


## Brücke und Unterbühne liegen über und unter den anderen Böden und klingen eigen
func schritt_bei(ort: Vector3) -> String:
	if ort.y > BuehnenPlan.OBEN - 0.6:
		return "schritt_gitter"
	if ort.y < -0.4:
		return "schritt_beton"
	var oben := ClubAnbauten.klang_oben(ort)
	return super(ort) if oben.is_empty() else oben


## Im Trip und danach steht die Technik still
func nebel_erlaubt() -> bool:
	return ingo != null and not ingo.liegt and ingo.phase < 3 and trip == null


func _turm_gefallen() -> void:
	for t in tuerme:
		t.gesperrt = true


# --- Ablauf ---------------------------------------------------------------

func _ablauf(delta: float) -> void:
	var f := Spiel.fistus
	if f == null:
		return
	raum.schritt(delta)
	_unten.visible = f.global_position.y < BODEN - 0.3 or absf(f.global_position.x) > BuehnenPlan.HAUPT.end.x and f.global_position.z < BuehnenPlan.HAUPT.end.y
	_trommler.laufe(0.0)
	if party or frei or ingo.process_mode == Node.PROCESS_MODE_DISABLED:
		return
	# Erst wenn er auf die Hauptbühne tritt, geht es los. Wer an der Seite trödelt, wird irgendwann trotzdem angesagt.
	_gewartet += delta
	if _zeit == 0.0 and not BuehnenPlan.auf_der_buehne(f.global_position) and _gewartet < Werte.zahl("zonen", "zone4.spaetestens"):
		return
	_zeit += delta
	var beginn := Werte.zahl("zonen", "zone4.beginn")
	if _zeit >= 0.4 and _zeit - delta < 0.4:
		if Tarnung.gilt():
			tarnung.sprich(ingo, Texte.text("double.treffen_udo"))
		else:
			ingo.sagt(Texte.text("ingo.ansage"))
			ruf.ergaenze_ansage(ingo)
		Ton.spiele("megafon_pfeifen", ingo.global_position)
	if _zeit >= 2.0 and _zeit - delta < 2.0:
		_erinnert_sich()
	if _zeit >= beginn and not ingo.kampf_laeuft and not ingo.liegt:
		ingo.beginne_kampf()
		if Spiel.stand.dauerhaft.niederlagen.is_empty():
			krawatte.sage(Texte.text("krawatte.zone_4"), 1)
	_schubse(delta)
	_bemerkt_feuer()
	if ingo.kampf_laeuft and ingo.phase < 3:
		if f.global_position.distance_to(pult.global_position) < 4.0:
			krawatte.hinweis("pult")
		if fistus_nah(tuerme[0].global_position, 3.0) or fistus_nah(tuerme[1].global_position, 3.0):
			krawatte.hinweis("turm")


## Wer am Wandmikrofon versprochen hat, wovon der Saal noch redet, bekommt einmal etwas anderes als Buhrufe zu hören
func _erinnert_sich() -> void:
	var nr: int = Spiel.stand.merker.get("durchsage", 0)
	Spiel.stand.merker.erase("durchsage")
	Ton.spiele("menge_buhen" if nr == 0 else Tarnung.CLUB[nr - 1], null, "stimmen", "Stimmen")


func _bemerkt_feuer() -> void:
	if not nebel_erlaubt():
		return
	for b: Brennbar in get_tree().get_nodes_in_group("brennbar"):
		if b.lage == Brennbar.Lage.BRENNT and _brandsatz.has(b.kennung):
			ingo.sagt(Texte.text(_brandsatz[b.kennung]))
			_brandsatz.erase(b.kennung)


## Wer die Vorderkante berührt, wird von den Händen der Menge zurückgeschubst, auch Ingo.
func _schubse(delta: float) -> void:
	_geschubst -= delta
	var stoss := Vector3(0, 0, -5.5 * Werte.zahl("zonen", "zone4.schubsen"))
	if Spiel.fistus.global_position.z > KANTE and _geschubst <= 0.0:
		_geschubst = 0.4
		Spiel.fistus.stosse(stoss)
		Ton.spiele("klatschen_klaps", Spiel.fistus.global_position)
	if not ingo.liegt and ingo.global_position.z > KANTE:
		ingo._schub = stoss
	if trip:
		for i in trip.ingos:
			if i.global_position.z > KANTE:
				i._schub = stoss
		_schubse_vom_rand(stoss.length())


## Im Trip gibt es keine Wände mehr zu sehen, trotzdem ist am Rand der Scholle Schluss.
func _schubse_vom_rand(kraft: float) -> void:
	var o := Spiel.fistus.global_position
	var rand := Werte.zahl("bosse", "trip.rand")
	var hinein := Vector3(float(o.x < -8.0 + rand) - float(o.x > 8.0 - rand), 0, float(o.z < BuehnenPlan.HINTEN + 0.2 + rand))
	if hinein != Vector3.ZERO and _geschubst <= 0.0:
		_geschubst = 0.4
		Spiel.fistus.stosse(hinein.normalized() * kraft * 0.6)
		Ton.spiele("konfetti_platzt", o)


func beginne_trip() -> void:
	# Wer im Trip verliert, fängt hier wieder an und nicht bei Udos erster Phase
	zwischenspeicher("trip")
	nebel.lichte()
	# Der Trip spielt nur auf der Hauptbühne, egal wo Fistus gerade steckt
	if not BuehnenPlan.auf_der_buehne(Spiel.fistus.global_position):
		Spiel.fistus.global_position = Vector3(1.5, BODEN + 0.02, -15.5)
	trip = Trip.neu(ingo)
	ingo.trip = trip
	trip.vorbei.connect(_sieg)
	add_child(trip)
	for x: float in [-8.0, 8.0]:
		_riegel.append(bau.sperre(Vector3(x, BODEN, BuehnenPlan.PORTAL), Vector3(0.3, 3.0, 3.0)))
	ingo.kerben = []
	Ereignisse.boss_beginnt.emit(ingo)


func _ab_zwischenspeicher(_kennung: String) -> void:
	stelle_ab(Vector3(0, BODEN, -13.6), Vector3(0, BODEN, -17), Vector3(4.3, BODEN, -13.9))
	# Erst nach dem Ladebildschirm: Sonst liefe das Spiel hinter der Szene weiter, und niemand sähe ihren Anfang
	if Spiel.laedt:
		Spiel.zone_fertig.connect(_ab_trip.unbind(1), CONNECT_ONE_SHOT)
	else:
		_ab_trip.call_deferred()


func _ab_trip() -> void:
	if ingo and not ingo.kampf_laeuft:
		starte_boss("ingo", 3)


## Harter Schnitt: Fistus kniet auf dem Aufsteller, Ingo liegt daneben.
func _sieg() -> void:
	Spiel.stand.dauerhaft.niederlagen.erase("ingo")
	var f := Spiel.fistus
	f.global_position = Schnitt.FISTUS + Vector3.UP * 0.02
	ingo.global_position = Schnitt.UDO
	ingo.trip = null
	ingo.visible = true
	ingo.unverwundbar = false
	ingo.wechsel_zeit = 0.0
	if not _aufsteller.kaputt:
		_aufsteller.zerstoere(true)
	f.schaue_an(ingo.global_position + Vector3.UP * 0.4)
	var t := Treffer.neu(f, "raserei", 99999.0)
	t.rueckstoss = 0.1
	t.richtung = Vector3.LEFT
	ingo.leben = 1.0
	ingo.nimm_treffer(t)
	trip.queue_free()
	trip = null
	for r in _riegel:
		r.queue_free()
	_riegel.clear()
	_ende.call_deferred()


func _ende() -> void:
	if is_queued_for_deletion():
		return
	await Schnitt.neu(ingo, _aufsteller).starte(self)
	if is_queued_for_deletion() or not is_inside_tree() or not Spiel.laeuft():
		return
	_lege_auf()


func _lege_auf() -> void:
	var a := Auflegen.new()
	a.schild = raum.ingo_schild
	a.pult = PULT
	await a.starte(self)


## Für Bilder und Tests: gleich ans Ende
func springe_zu(szene: String) -> void:
	set_physics_process(false)
	ingo.liegt = true
	if not szene in ["schnitt", "auflegen", "match"]:
		Auflegen.endbild(self, raum.ingo_schild)
	match szene:
		"schnitt": _ende()
		"auflegen": _lege_auf()
		"party": beginne_party()
		"aufwachen": Ende.springe_ins_aufwachen(self)
		"match":
			springe_zu("danach")
			frei.fertig_machen()
			match_.fordere(frei.feiernde[Aufruf.wert("gegen") if Aufruf.wert("gegen") in Feiernder.BOSSE else "broesel"])
		"schlussgag": Ende.mach_weiter(self)
		"abrechnung": Ende.abrechnung(self)
		"frei", "danach":
			Spiel.stand.merker.fest = szene
			_mach_alles_auf()
			_mach_platz_fuer_gaeste()
			_leg_udo_weg()
			frei.besiedle()
			add_child(aerger)
			beginne_frei()
			Ton.musik("techno")
	set_physics_process(true)


## Fistus auf die Tanzfläche, die Menge macht in der Mitte Platz
func beginne_party() -> void:
	Spiel.stand.merker.fest = "party"
	Spiel.stand.merker.speicher = ""
	Spiel.speichere()
	_mach_alles_auf()
	_leg_udo_weg()
	netz.bake_navigation_mesh.call_deferred(true)
	var f := Spiel.fistus
	f.global_position = Vector3(0, 0.02, -3)
	f.rotation = Vector3.ZERO
	fest = ClubFest.neu(self, raum)
	add_child(fest)
	menge.umgeraeumt()
	# In der Mitte bleibt Platz für ihn und die Polonaise
	menge.weiche([Rect2(-7, -10, 14, 3.6), Rect2(-7, 0.7, 14, 1.9), Rect2(-7, -6.4, 3.6, 7.1), Rect2(3.4, -6.4, 3.6, 7.1)], 1.0)
	await Pultsprung.new().starte(self)
	if not is_inside_tree() or is_queued_for_deletion() or Spiel.laedt:
		return
	party = Party.new()
	party.vorbei.connect(_ab_hier_frei)
	add_child(party)


## Die Kamera sitzt wieder in seinem Kopf. Aus der Kulisse werden echte Gäste, und alles steht offen.
func _ab_hier_frei() -> void:
	party.queue_free()
	party = null
	Spiel.stand.merker.fest = "frei"
	Spiel.stand.merker.tuer = "party"
	frei.uebernimm(fest)
	fest = null
	menge.weiche([Rect2(-6.2, -10.2, 12.4, 11.2)], 3.0)
	add_child(aerger)
	Ton.musik("techno")
	beginne_frei()
	Spiel.merke_frei()
	Spiel.speichere()


# --- Freies Spiel -----------------------------------------------------------

## Wer schon einmal am Boden lag, ist im freien Spiel trotzdem da
func _wenn_da(p: Dictionary, g: Gast) -> Gast:
	stelle_gast(p, g)
	if war_schon_dran(g.kennung):
		Aussehen.haenge_an_kopf(g.figur, "verband")
	return g


func neue_wache(p: Dictionary, ort: Vector3) -> Security:
	var s := Security.neu(false)
	s.posten = p
	s.position = ort
	s.geschlagen.connect(func() -> void: aerger.mindestens(Werte.zahl("figuren", "aerger.schlag")))
	add_child(s)
	wachen.append(s)
	return s


func klo_ziel() -> Vector3:
	return Vector3(5.2, 0, 18.3)


func tat_gesehen(art: String, _opfer: Node) -> void:
	if freies_spiel:
		aerger.tat(art)


func toetung_gesehen() -> void:
	if freies_spiel:
		aerger.mindestens(Werte.zahl("figuren", "aerger.hoechstens"))


func gepetzt(_wer: Gast, _bei: Kaempfer) -> void:
	if freies_spiel:
		aerger.erhoehe(Werte.zahl("figuren", "aerger.petzen"))


func petzziel(ort: Vector3) -> Kaempfer:
	var bester: Security = null
	for s: Variant in wachen:
		if is_instance_valid(s) and not s.liegt and (bester == null or s.global_position.distance_to(ort) < bester.global_position.distance_to(ort)):
			bester = s
	return bester


## Ist am Lichtpult alles aus, sieht ihn nur, wer direkt daneben steht.
func zeuge() -> Kaempfer:
	var z := super()
	return null if z and frei and frei.funde and frei.funde.dunkel > 0.0 and z.abstand(Spiel.fistus) > 2.5 else z


## Das Glas auf seinem Hocker gibt es im freien Spiel nicht
func shake_getrunken() -> void:
	pass


func nach_niederlage() -> void:
	aerger.stand = 0.0
	aerger.loese_auf()
	if match_:
		match_.brich_ab()


func starte_boss(_name: String, phase: int) -> void:
	_zeit = 3.0
	ingo.beginne_kampf()
	for i in phase - 1:
		ingo.leben = ingo.kerben[i]
		ingo.naechste_phase()


# --- Testspieler ----------------------------------------------------------

func naechstes_ziel() -> Dictionary:
	if freies_spiel:
		return freies_spiel.testziel()
	if party:
		return {"name": "Schlussparty %d" % int(party.rest / 10.0), "tat": "halten", "taste": "ausweichen", "eilig": true}
	if ingo.liegt:
		return {"name": "Udo liegt", "tat": "warten"}
	if trip:
		match trip.teil:
			Trip.Teil.UEBERGANG, Trip.Teil.VORBEI: return {"name": "Übergang", "tat": "warten", "eilig": true}
			Trip.Teil.WARTET: return {"name": "Ausrasten", "tat": "taste", "taste": "raserei", "eilig": true}
			Trip.Teil.RASTET_AUS: return {"name": "Rastet aus", "tat": "warten", "eilig": true}
		return {"name": "Trip, Wut %d" % int(trip.wut / 10.0), "tat": "schlagen", "ziel": trip.echter(), "boss": true}
	if not ingo.kampf_laeuft:
		if _zeit == 0.0:
			return {"name": "Auf die Bühne", "tat": "gehen", "ort": Vector3(5.5, BODEN, -19.5)}
		return {"name": "Udo ruft", "tat": "warten"}
	return {"name": "Udo Phase %d, %d" % [ingo.phase, int(ingo.leben / 200.0)], "tat": "schlagen", "ziel": ingo, "boss": Spiel.koerper.pegel > 25.0 and Spiel.koerper.leben > 35.0}
