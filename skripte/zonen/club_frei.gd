class_name ClubFrei
extends Node3D
## Zone 4 im freien Spiel: Der ganze Club samt Bühne. Baut, was der Halle am Pult fehlte (Kühlraum, Leergut, Theke mit Zapfhahn,
## Bong, Bierpong, Treppen zur Bühne), und macht aus der Kulisse der Schlussparty echte Gäste.
## Orte und Sitze stehen in zone2.gd, damit sich beide Fassungen des Clubs nie unterscheiden.

const CLUB := preload("res://skripte/zonen/zone2.gd")
## Harry und der Mann im Bananenkostüm haben das Sofa für sich
const SOFA := {"raucher": Vector3(13.5, 0.42, 8.95), "banane": Vector3(13.5, 0.42, 7.85)}
const FEIERNDE := {
	"kante": [Vector3(-8.0, 0, 4.2), Vector3(-7.2, 0, 3.4)], "strich": [Vector3(-7.0, 0, 3.2), Vector3(-8.0, 0, 4.2)],
	"broesel": [Vector3(11.0, 0, -8.6), Vector3(9.6, 0, -6.0)], "ingo": [Vector3(3.4, 1.0, -15.4), Vector3(0, 0, -4)],
	"holger": [Vector3(12.6, 0, -6.2), Vector3(11.0, 0, -7.6)], "winge": [Vector3(6.6, 0, 9.9), Vector3(5.6, 0, 8.6)]}
## Stufen vom Saal auf die Bühne, links und rechts außen
const STUFEN_X := 7.25
## So viele Figuren höchstens je Bild, wenn aus der laufenden Party heraus gewechselt wird
const JE_BILD := 1

var zone: Zone
var raum: ClubRaum
var ralle: Ralle
var kopfsteher: Kopfsteher
var baertiger: Baertiger
var theke: Vorrat
var zapfhahn: Benutzbar
var bong: Benutzbar
var bierpong: Benutzbar
var becher: Array[Node3D] = []
var spieler: Array[Gast] = []
var tausch: Mengentausch
var funde: ClubFunde
var ostereier: Ostereier
## Kennung -> Feiernder
var feiernde := {}
var fertig := false

## Wer mit festem Platz dazugehört und wiederkommt, wenn er weg ist: {neu, platz, wer, pause}
var _stamm: Array[Dictionary] = []
var _rand: Menge
## Solange aus der laufenden Party heraus gewechselt wird
var _fest: ClubFest
## Kennung -> wo derjenige gerade in der Polonaise lief. Von dort geht er an seinen Platz
var _herkunft := {}
var _warteschlange: Array[Callable] = []
var _bierpong_neu := 0.0
var _bong_neu := 0.0
var _durchsage := 25.0
var _wache_neu := 0.0
var _eingeladen := 10.0


static func neu(zone_: Zone, raum_: ClubRaum) -> ClubFrei:
	var c := ClubFrei.new()
	c.name = "ClubFrei"
	c.zone = zone_
	c.raum = raum_
	return c


# --- Räume und Dinge --------------------------------------------------------

## Vor dem Wegenetz: alles, was fest steht
func baue() -> void:
	raum.oeffne(true)
	var bau := zone.bau
	theke = Vorrat.neu("theke", Vector3(-11, 1.15, -4.6))
	for i in 4:
		theke.platz(["schnaps"], Vector3(0, 0, i * 0.35))
	theke.genommen.connect(func(_a: String) -> void: _an_der_theke())
	zone.add_child(theke)
	zapfhahn = Benutzbar.neu(Texte.text("wort.zapfen"), Vector3(-11, 1.15, -1.4), func() -> void:
		Spiel.fistus.haende.trinke_direkt("zapfhahn", _an_der_theke))
	zapfhahn.add_child(Bau.klotz(Vector3.ZERO, Vector3(0.12, 0.45, 0.3), Color("#d8c060")))
	zapfhahn.konsum = "zapfhahn"
	zapfhahn.ragt = 0.45
	zone.add_child(zapfhahn)
	var fass := Benutzbar.neu(Texte.text("wort.zapfen"), ClubRaum.FASS + Vector3(0, 1.0, 0.1), func() -> void:
		Spiel.fistus.haende.greife(Werte.zahl("welt", "klauen.tisch"), func() -> void: Spiel.fistus.haende.nimm(Sache.neu("becher"))))
	fass.konsum = "bier"
	fass.netz = raum.fass
	zone.add_child(fass)
	bong = Benutzbar.neu(Texte.text("wort.nehmen"), Vector3(11.8, 0.55, 9.0), func() -> void:
		Spiel.fistus.haende.trinke_direkt("bong", func() -> void:
			bong.aktiv = false
			_bong_neu = Werte.zahl("welt", "nachschub.bong")))
	bong.add_child(Sache.hole_netz("bong"))
	bong.konsum = "bong"
	bong.ragt = 0.45
	zone.add_child(bong)
	bierpong = Benutzbar.neu(Texte.text("wort.austrinken"), Vector3(-9, 0.85, -1.4), _trinke_bierpong)
	bierpong.konsum = "bierpong"
	zone.add_child(bierpong)
	for i in 20:
		var b := Sache.hole_netz("becher")
		b.position = Vector3(-0.27 + (i % 4) * 0.18, -0.07, (-1.1 + (i % 10) / 4 * 0.18) * (1 if i < 10 else -1))
		b.visibility_range_end = 26.0
		bierpong.add_child(b)
		becher.append(b)
	for o in CLUB.BIERSTELLEN:
		zone.bierkasten(o)
	bau.boden(Vector2(9, -13), Vector2(13, -12), Color("#281c30"))
	# Vom Saal auf die Bühne und zurück
	for s: float in [-1.0, 1.0]:
		var o := Vector3(s * STUFEN_X, 0, 0)
		bau.treppe(o + Vector3(0, 0, -10.45), o + Vector3(0, BuehnenPlan.BODEN, -11.95), 1.3, Color("#3a3036"), true, true)
	Ton.schleife("menge_gemurmel", zone, "Umgebung", 0.0, Werte.zahl("ton", "gemurmel.club_db"))


func _an_der_theke() -> void:
	if is_instance_valid(ralle) and not ralle.liegt:
		ralle.sagt(Texte.zufall("feiert.ralle"))


func _trinke_bierpong() -> void:
	if not Spiel.fistus.ist_frei():
		return
	Spiel.fistus.haende.trinke_direkt("bierpong", _nach_bierpong)
	var dauer := Werte.zahl("substanzen", "bierpong.dauer") + Werte.zahl("zonen", "zone2.bierpong_starren")
	for g: Variant in spieler:
		if is_instance_valid(g) and not g.liegt and not g.wuetend:
			g.starrt = dauer
			g.figur.mimik.zeige("fassungslos", dauer)


func _nach_bierpong() -> void:
	Ereignisse.schandtat.emit("bierpong", bierpong.global_position, null)
	bierpong.aktiv = false
	for b in becher:
		b.visible = false
	_bierpong_neu = Werte.zahl("welt", "bierpong.neu")
	for g: Variant in spieler:
		if is_instance_valid(g) and not g.liegt:
			g.sagt(Texte.zufall("bierpong.danach"))
			break


# --- Leute ------------------------------------------------------------------

## sofort: hinter dem Ladebildschirm. Sonst jedes Bild einer, damit der Wechsel aus der Party nicht ruckelt.
func besiedle(sofort := true) -> void:
	_warteschlange = _reihe()
	if sofort:
		while not _warteschlange.is_empty():
			_warteschlange.pop_front().call()
		_fertig()


## Aus der laufenden Party: Die Polonaise löst sich auf, jeder geht an seinen Platz. Danach tauscht je Bild eine Kulissenfigur mit einem echten Gast.
func uebernimm(fest: ClubFest) -> void:
	_fest = fest
	_rand = fest.rand
	_rand.reparent(self)
	var namenlose: Array[Dictionary] = []
	for g in fest.polonaise.glieder:
		if g.tot:
			continue
		if g.kennung.is_empty():
			namenlose.append({"modell": g.figur.get_meta("modell", ""), "ort": g.figur.global_position})
		else:
			_herkunft[g.kennung] = g.figur.global_position
	fest.polonaise.queue_free()
	_warteschlange = _reihe()
	for i in FEIERNDE.size() + 1:
		_warteschlange.pop_front().call()
	_warteschlange.append(func() -> void:
		for n in namenlose:
			var g := zone.neuer_gast()
			if g:
				g.global_position = n.ort + Vector3.UP * 0.05)


## Für Bilder und Tests: sofort alle da
func fertig_machen() -> void:
	while not _warteschlange.is_empty():
		_warteschlange.pop_front().call()


func _reihe() -> Array[Callable]:
	var r: Array[Callable] = []
	# Zuerst, was vor seiner Nase steht: der Rand der Tanzfläche, dann die Ecken, zuletzt Hof und Klos
	for wer: String in FEIERNDE:
		r.append(_stelle_feiernden.bind(wer))
	r.append(_stelle_sofa)
	r.append(_stelle_personal)
	for i in 4:
		r.append(_stamm_neu.bind(func() -> Gast: return _statist("bierpong_%d" % (i + 1), "meckerer", "becher"),
			zone.platz(-9.4 + (i % 2) * 0.9, -3.1 + (i / 2) * 3.85, -9, -1.4), spieler))
	r.append(func() -> void:
		zone.plaetze.append_array(CLUB.gastplaetze(zone))
		zone.sollzahl = 0)
	for i in CLUB.GASTPLAETZE:
		if not i in CLUB.NOCH_FREI:
			r.append(func() -> void:
				zone.stelle_gast(zone.plaetze[i])
				if ClubAnbauten.in_flaeche(zone.plaetze[i].ort, ClubAnbauten.KLOS):
					zone.plaetze[i].wer.sache = null)
	r.append(func() -> void:
		var sitze := Gesellschaft.sitzplaetze(get_tree(), CLUB.SITZE)
		zone.plaetze.append_array(sitze)
		for i in CLUB.SITZEN_SCHON:
			zone.stelle_gast(sitze[i]))
	for i in 4:
		r.append(_stamm_neu.bind(func() -> Gast: return _statist("kicker_%d" % (i + 1), "meckerer", "", false),
			zone.platz(-5.45 + (i % 2) * 0.9, 15.25 + (i / 2) * 1.5, -5.45 + (i % 2) * 0.9, 16.0)))
		var w: float = [1.25, 1.95, 4.2, 5.1][i]
		var weg := Vector3(sin(w), 0, cos(w))
		var p := {"ort": ClubUmbau.FEUER + weg * (2.15 if i % 2 else 1.35), "blick": ClubUmbau.FEUER}
		if i % 2:
			p.sitz = ClubUmbau.FEUER + weg * 1.5 + Vector3.UP * 0.41
		r.append(_stamm_neu.bind(func() -> Gast: return _statist("feuer_%d" % (i + 1), "aengstlich" if i % 2 else "meckerer", "joint" if i == 0 else "zigarette"), p))
	r.append(_stelle_hofrunden)
	r.append(func() -> void:
		for p in CLUB.posten(zone):
			zone.neue_wache(p, p.ort))
	return r


func _statist(kennung: String, art: String, sache := "", treibt := true) -> Gast:
	var g := Gast.neu(art)
	g.kennung = kennung
	g.statist = treibt
	g.steht_fest = true
	if not sache.is_empty():
		g.sache = Sache.neu(sache)
	return g


func _stelle_hofrunden() -> void:
	var stehen: Array[Dictionary] = [zone.platz(23.9, -5.45, 24.7, -5.6), zone.platz(25.1, -5.4, 24.3, -5.5), zone.platz(22.6, 9.95, 23.2, 10.7),
		zone.platz(23.9, 9.9, 23.2, 10.6, "arme_verschraenkt"), zone.platz(28.55, 3.1, 24, 2.4, "anlehnen")]
	var runden := Gesellschaft.sitzplaetze(get_tree(), CLUB.HOFSITZE) + stehen
	var haben := ["becher", "flasche_braun", "", "", "becher", "zigarette", "flasche_gruen", "becher", "flasche_braun", "", "joint"]
	for i in runden.size():
		_stamm_neu(func() -> Gast: return _statist("hof_%d" % (i + 1), ["meckerer", "meckerer", "aengstlich", "schlaeger"][i % 4], haben[i]), runden[i])


## Gehört dazu und kommt wieder, wenn er nach Hause getorkelt oder weggerannt ist
func _stamm_neu(macht: Callable, p: Dictionary, liste: Array[Gast] = []) -> Gast:
	var g: Gast = macht.call()
	var e := {"neu": macht, "platz": p, "wer": g, "pause": 0.0, "liste": liste}
	_stamm.append(e)
	zone.stelle_gast(p, g)
	_verbinde(g)
	liste.append(g)
	return g


## Verband für alle, die im Spiel schon einmal am Boden lagen
func _verbinde(g: Gast) -> void:
	if g and not g is Feiernder and not g.kennung.is_empty() and zone.war_schon_dran(g.kennung):
		Aussehen.haenge_an_kopf(g.figur, "verband")


func _stelle_feiernden(wer: String) -> void:
	var o: Vector3 = FEIERNDE[wer][0]
	var g := Feiernder.neuer(wer)
	feiernde[wer] = g
	if zone.match_ == null:
		zone.match_ = Bossmatch.neu(zone, feiernde)
		zone.add_child(zone.match_)
	g.hat_genug.connect(zone.match_.fordere)
	zone.stelle_gast({"ort": o, "blick": FEIERNDE[wer][1]}, g)
	if _herkunft.has(wer) and o.y < 0.5:
		g.global_position = _herkunft[wer] + Vector3.UP * 0.05


func _stelle_sofa() -> void:
	for wer: String in SOFA:
		var s: Vector3 = SOFA[wer]
		var g := Feiernder.neuer(wer)
		g.statist = true
		feiernde[wer] = g
		zone.stelle_gast({"ort": Vector3(12.75, 0, s.z), "blick": Vector3(11.0, 0, s.z), "sitz": s}, g)


func _stelle_personal() -> void:
	ralle = _stamm_neu(func() -> Gast:
		var r := Ralle.neuer()
		r.theke = Rect2(-14.6, -8, 3.3, 9.9)
		return r, zone.platz(-12.4, -2.6, -8, -2.6)) as Ralle
	_stamm_neu(func() -> Gast:
		var g := Greta.neuer()
		g.klebt = CLUB.GRETA_HAND
		return g, zone.platz(CLUB.GRETA.x, CLUB.GRETA.z, -4, 2.6))
	var pv := zone.platz(9.2, -2, 0, -2)
	pv.ort.y = 0.45
	_stamm_neu(func() -> Gast: return Vivi.neuer(), pv)
	_stamm_neu(func() -> Gast:
		var k := Konstantin.neuer()
		k.hof = Vector3(26.6, 0, -4.6)
		return k, zone.platz(9.8, 6.6, 9, 6))
	kopfsteher = _stamm_neu(func() -> Gast:
		var k := Kopfsteher.neuer()
		k.fass = ClubRaum.FASS + Vector3(0.25, 0.72, 0.06)
		k.tisch = ClubRaum.TISCHHOCH
		k.fallort = ClubRaum.FASSTISCH + Vector3(0.35, 0, 1.45)
		k.add_collision_exception_with(raum.fasstisch)
		return k, zone.platz(ClubRaum.FASSTISCH.x, ClubRaum.FASSTISCH.z, -8.0, -4)) as Kopfsteher
	for i in 3:
		var o: Vector2 = [Vector2(-10.6, -9.5), Vector2(-8.3, -10.2), Vector2(-8.6, -11.2)][i]
		kopfsteher.freunde.append(_stamm_neu(func() -> Gast: return Fassfreund.neuer(i), zone.platz(o.x, o.y, ClubRaum.FASSTISCH.x, ClubRaum.FASSTISCH.z)))
	# Sein Sofa ist besetzt, er schläft jetzt daneben auf dem Teppich, an die Wand gelehnt
	baertiger = Baertiger.neuer_baertiger()
	zone.stelle_gast(zone.platz(13.0, 11.3, 12.2, 9.4, "boden_sitzen"), baertiger)
	baertiger.figur.grundhaltung = "boden_sitzen"
	(baertiger.figur.get_child(0) as Node3D).position -= Baertiger.VOR
	if _fest:
		_fest.greta.visible = false


func _fertig() -> void:
	fertig = true
	if _fest:
		_fest.raeume_ab()
		_fest = null
	if _rand == null:
		_rand = Menge.neu(ClubFest.RANDLEUTE, ClubFest.RAND, Vector3(0, 0, -5), zone.menge)
		_rand.verdeckt = ClubAnbauten.hinter_wand
		add_child(_rand)
	add_child(Mengentausch.neu(_rand))
	zone.sollzahl = int(Werte.zahl("zonen", "zone2.gaeste"))
	tausch = Mengentausch.neu(zone.menge)
	add_child(tausch)
	ostereier = Ostereier.neu(zone, CLUB.TANZ)
	add_child(ostereier)
	funde = ClubFunde.neu(zone, raum)
	add_child(funde)
	var g := Gesellschaft.neu(zone)
	g.gassen = CLUB.GASSEN
	g.kotzorte = CLUB.KOTZORTE
	g.sicht = Werte.zahl("zonen", "zone2.gespraeche_sicht")
	g.stoffe = {"schniefen": [ClubAnbauten.KLOS, ClubAnbauten.GASSE], "einwerfen": [Rect2(-12, -10, 26, 20), ClubAnbauten.SPIEL]}
	zone.add_child(g)


# --- Ablauf -----------------------------------------------------------------

func _physics_process(delta: float) -> void:
	if not fertig:
		for i in JE_BILD:
			if not _warteschlange.is_empty():
				var vorher := zone.get_child_count()
				_warteschlange.pop_front().call()
				if _fest and zone.get_child_count() > vorher:
					var neu_da := zone.get_child(-1) as Gast
					if neu_da:
						_fest.nimm_weg(neu_da.global_position)
		if _warteschlange.is_empty() and Spiel.ist_frei():
			_fertig()
		return
	if Spiel.fistus == null:
		return
	var ruhig := zone.gegner_name().is_empty()
	for k: Kaempfer in get_tree().get_nodes_in_group("figuren"):
		ClubAnbauten.hebe_ueber(k)
	if _bierpong_neu > 0.0:
		_bierpong_neu -= delta
		if _bierpong_neu <= 0.0:
			bierpong.aktiv = true
			for b in becher:
				b.visible = true
	if _bong_neu > 0.0:
		_bong_neu -= delta
		bong.aktiv = _bong_neu <= 0.0
	_durchsage -= delta
	if _durchsage <= 0.0:
		_durchsage = Werte.spanne("zonen", "zone2.durchsage")
		var udo: Variant = feiernde.get("ingo")
		if ruhig and is_instance_valid(udo) and not udo.liegt:
			var geruecht := zone.ruf.naechste_durchsage()
			udo.sagt(geruecht if not geruecht.is_empty() else Texte.zufall("feiert.ingo_ansage"))
	_eingeladen -= delta
	if bierpong.aktiv and _eingeladen <= 0.0 and zone.fistus_nah(bierpong.global_position, 3.0) and not spieler.is_empty() and is_instance_valid(spieler[0]) and not spieler[0].liegt:
		_eingeladen = 40.0
		spieler[0].sagt(Texte.zufall("bierpong.einladung"))
	ostereier.schritt(delta, ruhig)
	_hole_zurueck(delta)
	_pruefe_wachen(delta)


func _process(_delta: float) -> void:
	var sicht := get_viewport().get_camera_3d()
	if sicht:
		raum.anbauten.blende(sicht.global_position)


## Vom Stamm fehlt keiner lange. Er kommt durch den Eingang, wenn Fistus gerade nicht hinschaut.
func _hole_zurueck(delta: float) -> void:
	for e in _stamm:
		if is_instance_valid(e.wer):
			continue
		if e.pause <= 0.0:
			e.pause = Werte.zahl("zonen", "frei.wiederkommen")
		e.pause -= delta
		if e.pause > 0.0 or zone.fistus_nah(e.platz.ort, 9.0):
			e.pause = maxf(e.pause, 0.1)
			continue
		var g: Gast = e.neu.call()
		e.wer = g
		zone.stelle_gast(e.platz, g)
		_verbinde(g)
		e.liste.append(g)
	spieler = spieler.filter(func(s: Variant) -> bool: return is_instance_valid(s))


func _pruefe_wachen(delta: float) -> void:
	zone.wachen = zone.wachen.filter(func(s: Variant) -> bool: return is_instance_valid(s))
	if not zone.gegner_name().is_empty():
		return
	var am_posten: Array = zone.wachen.filter(func(s: Security) -> bool: return not s.liegt and not s.posten.is_empty())
	if am_posten.size() >= 2:
		_wache_neu = Werte.zahl("figuren", "security.nachschub")
		return
	_wache_neu -= delta
	if _wache_neu <= 0.0:
		_wache_neu = Werte.zahl("figuren", "security.nachschub")
		for p in CLUB.posten(zone):
			if not am_posten.any(func(s: Security) -> bool: return s.posten.ort.distance_to(p.ort) < 0.5):
				zone.neue_wache(p, zone.ausgang)
				return
