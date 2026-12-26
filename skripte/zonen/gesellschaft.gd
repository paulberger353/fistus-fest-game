class_name Gesellschaft
extends Node
## Bringt die Gäste einer Zone zusammen: Nachbarn reden zu zweit oder dritt, stoßen an, geben den Joint weiter,
## und ab und zu muss einer zur Seite und sich übergeben. Was der Einzelne dabei tut, steht in Gastleben.

## Näher kommen sie sich nicht, das ist auch die Armlänge zum Anstoßen
const NAH := 1.05
## In dieser Hälfte von „zuprosten" klirrt es
const KLIRRT := 0.7

var zone: Zone
## Hier stellt sich niemand hin, nur weil er reden will: Türen, Tore, Treppen
var gassen: Array[Rect2] = []
## Stellen zum Kotzen: [Ort, Blick]
var kotzorte: Array = []
var runden: Array[Dictionary] = []
## Sein nächster Gast, der sich übergibt
var bis_kotzen := 0.0
var kotzer: Gast

var _takt := 0.0
var _satzpause := 6.0


static func neu(zone_: Zone) -> Gesellschaft:
	var g := Gesellschaft.new()
	g.zone = zone_
	return g


func _ready() -> void:
	bis_kotzen = Gastleben._spanne("kotzen") * 0.6


func _physics_process(delta: float) -> void:
	if Spiel.szene != null:
		return
	_satzpause -= delta
	for r in runden.duplicate():
		_fuehre(r, delta)
	_fuehre_kotzer(delta)
	_takt -= delta
	if _takt <= 0.0:
		_takt = 0.4
		_suche()


func _bereite() -> Array:
	return get_tree().get_nodes_in_group("figuren").filter(func(k: Node) -> bool: return k is Gast and k.treiben != null and k.treiben.bereit())


# --- Gespräche ------------------------------------------------------------

## Je Takt höchstens ein neues Gespräch, damit nicht alle zugleich anfangen
func _suche() -> void:
	if runden.size() >= int(Werte.zahl("figuren", "treiben.gespraeche")):
		return
	var da := _bereite()
	if da.size() < 2:
		return
	var ab := Gastleben.wuerfel.randi() % da.size()
	for i in da.size():
		var a: Gast = da[(i + ab) % da.size()]
		var bester: Gast
		var weit := Werte.zahl("figuren", "treiben.gespraech_weite")
		for b: Gast in da:
			if a == b or a.abstand(b) >= weit or not (_kann_ansehen(a, b) and _kann_ansehen(b, a)):
				continue
			weit = a.abstand(b)
			bester = b
		if bester and beginne([a, bester]):
			return


## Im Sitzen dreht sich keiner nach hinten
static func _kann_ansehen(a: Gast, b: Gast) -> bool:
	if not a.treiben.sitzt and not a.figur.grundhaltung in Gastleben.FEST:
		return true
	var vorn: Vector3 = a.platz.blick - a.platz.get("sitz", a.platz.ort)
	var weg := b.global_position - a.global_position
	return absf(rad_to_deg(Vector2(vorn.x, vorn.z).angle_to(Vector2(weg.x, weg.z)))) < Gastleben.SITZDREH + Mimik.DREHT - 5.0


func beginne(wer: Array) -> bool:
	var a: Gast = wer[0]
	var b: Gast = wer[1]
	var stelle := Vector3.INF
	if a.abstand(b) > NAH + 0.3:
		for paar: Array in [[a, b], [b, a]]:
			var geht: Gast = paar[1]
			if not geht.treiben.kann_umziehen():
				continue
			var weg := geht.global_position - (paar[0] as Gast).global_position
			weg.y = 0.0
			var ort: Vector3 = paar[0].global_position + weg.normalized() * NAH
			if steht_frei(ort, wer):
				stelle = ort
				geht.treiben.stelle = ort
				break
	var r := {"wer": wer, "uhr": 0.0, "kommt": stelle.is_finite(), "bis": Gastleben._spanne("gespraech"), "dran": 0, "wechsel": 0.0, "prost": -1.0, "satz": PackedStringArray(), "teil": 0}
	runden.append(r)
	for g: Gast in wer:
		g.treiben.runde = r
	return true


## Platz für einen Stehenden: begehbar, keine Gasse, niemand sonst da
func steht_frei(ort: Vector3, ausser := []) -> bool:
	for g in gassen:
		if g.has_point(Vector2(ort.x, ort.z)):
			return false
	var karte := zone.get_world_3d().navigation_map
	if Kaempfer.weit(NavigationServer3D.map_get_closest_point(karte, ort), ort) > 0.12:
		return false
	for k: Kaempfer in get_tree().get_nodes_in_group("figuren"):
		if not k in ausser and Kaempfer.weit(k.global_position, ort) < 0.8:
			return false
		if k is Gast and not k in ausser and k.platz.has("ort") and Kaempfer.weit(k.platz.ort, ort) < 0.7:
			return false
	return Spiel.fistus == null or Kaempfer.weit(Spiel.fistus.global_position, ort) > 0.8


func _beende(r: Dictionary) -> void:
	runden.erase(r)
	for g: Variant in r.wer:
		if is_instance_valid(g) and is_same(g.treiben.runde, r):
			g.treiben.verlasse_runde()


func _fuehre(r: Dictionary, delta: float) -> void:
	r.uhr += delta
	for g: Variant in r.wer:
		if not is_instance_valid(g) or not is_same(g.treiben.runde, r) or not g.treiben.gespraechig():
			_beende(r)
			return
	var wer: Array = r.wer
	for i in 2:
		wer[i].treiben.blick = _gesicht(wer[1 - i])
	if r.kommt:
		var da: bool = wer.all(func(g: Gast) -> bool: return not g.treiben.stelle.is_finite() or g.abstand_zu(g.treiben.stelle) < 0.5)
		if r.uhr > 6.0:
			_beende(r)
		elif da:
			r.kommt = false
			r.uhr = 0.0
		return
	if r.prost >= 0.0:
		_stosse_an(r, delta)
		return
	if r.uhr >= r.bis and r.teil >= r.satz.size():
		if wer.all(func(g: Gast) -> bool: return g.sache != null and g.sache.ist_getraenk() and g.treiben.tut.is_empty()) and wer[0].abstand(wer[1]) < NAH + 0.5:
			r.prost = 0.0
			for g: Gast in wer:
				g.treiben.spricht = false
				g.treiben.stoesst_an = true
		elif r.uhr > r.bis + 3.0 or not wer.all(func(g: Gast) -> bool: return g.sache != null and g.sache.ist_getraenk()):
			_beende(r)
		return
	r.wechsel -= delta
	if r.wechsel <= 0.0:
		_wechsle(r)


## Der andere ist dran
func _wechsle(r: Dictionary) -> void:
	r.dran = 1 - r.dran
	r.wechsel = Gastleben._spanne("redet")
	var redner: Gast = r.wer[r.dran]
	var hoert: Gast = r.wer[1 - r.dran]
	redner.treiben.spricht = true
	hoert.treiben.spricht = false
	if r.satz.is_empty() and _satzpause <= 0.0 and Spiel.fistus and redner.abstand(Spiel.fistus) < Werte.zahl("figuren", "treiben.hoerweite"):
		_satzpause = Gastleben._spanne("satz")
		r.satz = Texte.zufall("gast.paar").split(" / ")
	if r.teil < r.satz.size():
		redner.sagt(r.satz[r.teil])
		r.wechsel = maxf(r.wechsel, 2.6)
		r.teil += 1
		return
	# Den Joint gibt er weiter, wenn der andere nichts in der Hand hat
	if redner.sache and redner.sache.art == "joint" and hoert.sache == null and redner.treiben.tut.is_empty() and redner.abstand(hoert) < NAH + 0.4 and Gastleben.wuerfel.randf() < 0.6:
		hoert.sache = redner.sache
		redner.sache = null
		redner.figur.spiele("benutzen", 0.9, "links")
		hoert.figur.spiele("benutzen", 0.9, "links")
	elif Gastleben.wuerfel.randf() < 0.3 and hoert.treiben.tut.is_empty() and not hoert.treiben.sitzt and not hoert.figur.grundhaltung in Gastleben.FEST:
		hoert.figur.spiele("auslachen", 1.8, "oben")
		if hoert.figur.mimik:
			hoert.figur.mimik.zeige("froh", 2.4)


## Erst klirrt es, dann trinken beide
func _stosse_an(r: Dictionary, delta: float) -> void:
	var vorher: float = r.prost
	r.prost += delta
	# Kurz Zeit zum Hindrehen
	if vorher < 0.4 and r.prost >= 0.4:
		for g: Gast in r.wer:
			g.figur.spiele("zuprosten", 2.0, "links")
	if vorher < 0.4 + KLIRRT and r.prost >= 0.4 + KLIRRT:
		Ton.spiele("flasche_abgestellt", (r.wer[0].global_position + r.wer[1].global_position) / 2.0 + Vector3.UP * 1.3, "trinken")
		if Spiel.fistus and _satzpause < 6.0 and r.wer[0].abstand(Spiel.fistus) < Werte.zahl("figuren", "treiben.hoerweite"):
			r.wer[r.dran].sagt(Texte.zufall("gast.prost"))
	if vorher < 2.4 and r.prost >= 2.4:
		for g: Gast in r.wer:
			g.treiben.stoesst_an = false
			g.treiben.beginne("trinken")
	if r.prost >= 4.4:
		_beende(r)


static func _gesicht(g: Gast) -> Vector3:
	return g.global_position + Vector3.UP * g.groesse * (1.25 if g.treiben.sitzt else 0.8 if g.figur.grundhaltung == "boden_sitzen" else 1.62)


# --- Kotzen ---------------------------------------------------------------

func _fuehre_kotzer(delta: float) -> void:
	if is_instance_valid(kotzer):
		if kotzer.treiben.tut != "kotzen":
			kotzer = null
		elif kotzer.treiben.hat_gekotzt() and not kotzer.has_meta("gekotzt"):
			kotzer.set_meta("gekotzt", true)
			_ekle(kotzer)
		return
	kotzer = null
	bis_kotzen -= delta
	if bis_kotzen <= 0.0:
		bis_kotzen = Gastleben._spanne("kotzen")
		schicke_kotzen()


## Wer der nächsten Stelle am nächsten steht und trinkt, muss hin
func schicke_kotzen() -> bool:
	var weit := Werte.zahl("figuren", "treiben.kotzen_weg")
	var ziel := []
	for g: Gast in _bereite():
		if g.steht_fest or g.treiben.sitzt or g.sache == null:
			continue
		for k: Array in kotzorte:
			if g.abstand_zu(k[0]) < weit and steht_frei(k[0], [g]):
				weit = g.abstand_zu(k[0])
				ziel = [g, k]
	if ziel.is_empty():
		return false
	kotzer = ziel[0]
	kotzer.remove_meta("gekotzt")
	kotzer.treiben.kotze(ziel[1][0], ziel[1][1])
	return true


## Die Nächsten finden es eklig, einer sagt etwas
func _ekle(wer: Gast) -> void:
	var gesagt := false
	for g: Gast in _bereite():
		if g == wer or g.abstand(wer) > Werte.zahl("figuren", "treiben.ekel_weite"):
			continue
		g.lenke_ab(wer.global_position, INF, 2.5)
		if not g.treiben.sitzt:
			g.figur.spiele("angeekelt", 0.0, "oben")
		if not gesagt:
			gesagt = true
			g.sagt(Texte.zufall("gast.kotzt_nachbar"))
