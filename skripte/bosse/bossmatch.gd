class_name Bossmatch
extends Node3D
## Freies Spiel: Kai, Jannik, Albrecht oder Udo haben genug von Fistus. Das Match-Banner fragt, dann wird gekämpft oder angestoßen.
## Gekämpft wird mit denselben Bossen und Phasen wie im Spiel, nur ohne Folgen: Danach liegt er kurz, steht auf und feiert weiter.

## So lange liegt er, und so lange braucht er zum Aufstehen
const LIEGT := 4.0
const AUFSTEHEN := 1.4

var zone: Zone
var feiernde: Dictionary
## Kennung dessen, gegen den gerade gekämpft wird
var wer := ""
var _laeuft := false
var _fragt := false
## Kennung -> Boss, der für den Feiernden im Ring steht
var _bosse := {}
var _alter_ingo: Ingo


static func neu(zone_: Zone, feiernde_: Dictionary) -> Bossmatch:
	var m := Bossmatch.new()
	m.zone = zone_
	m.feiernde = feiernde_
	return m


func laeuft() -> bool:
	return _laeuft


func bosse() -> Array:
	return _bosse.values()


## Kai und Jannik gibt es nur zusammen
func _dazu(kennung: String) -> Array[String]:
	var r: Array[String] = [kennung]
	if kennung in ["kante", "strich"]:
		r = ["kante", "strich"] as Array[String]
	return r.filter(func(k: String) -> bool: return is_instance_valid(feiernde.get(k)))


func fordere(g: Feiernder) -> void:
	var f := Spiel.fistus
	if _fragt or _laeuft or not f.kann_steuern() or Spiel.szene != null or Spiel.laedt or zone.rauswurf or not zone.gegner_name().is_empty():
		# Beim nächsten Mal wieder
		g.geaergert = 2
		return
	_fragt = true
	var leute := _dazu(g.kennung)
	var b := Matchbanner.neu(leute)
	await b.starte(zone)
	_fragt = false
	if not is_inside_tree() or zone.is_queued_for_deletion():
		return
	for k in leute:
		feiernde[k].geaergert = 0
	if b.wahl == "a":
		_beginne(leute)
	else:
		_stosse_an(g, leute)


# --- Weiter feiern --------------------------------------------------------

func _stosse_an(g: Feiernder, leute: Array[String]) -> void:
	for k in leute:
		feiernde[k].gnade = Werte.zahl("bosse", "gast.gnade")
	var f := Spiel.fistus
	f.schutz_zeit = maxf(f.schutz_zeit, 1.0)
	if not g.liegt:
		var weg := f.global_position - g.global_position
		g.rotation.y = atan2(-weg.x, -weg.z)
		g.figur.spiele("zuprosten", 2.0)
	g.sagt(Texte.zufall("feiert.prost"))
	Ton.spiele("flasche_abgestellt", g.global_position)
	Spiel.koerper.wirke("bier")


# --- Aufs Maul ------------------------------------------------------------

func _beginne(leute: Array[String]) -> void:
	_laeuft = true
	wer = leute[0]
	var f := Spiel.fistus
	for k in leute:
		var g: Feiernder = feiernde[k]
		if f.angriffe.gepackter == g:
			f.angriffe.lass_los()
		if g.steckt_in:
			g.steckt_in.wirf_raus()
		_blende_aus(g, true)
		var b: Boss = _neuer_boss(k)
		_bosse[k] = b
		b.position = g.global_position
		var weg := f.global_position - g.global_position
		b.rotation.y = atan2(-weg.x, -weg.z)
	if _bosse.has("kante") and _bosse.has("strich"):
		_bosse.kante.partner = _bosse.strich
		_bosse.strich.partner = _bosse.kante
	if _bosse.has("broesel"):
		_bosse.broesel.shake_da = false
	if _bosse.has("ingo"):
		_ruehre_udo_ein(_bosse.ingo)
	for k in leute:
		add_child(_bosse[k])
		_bosse[k].besiegt.connect(_besiegt.bind(k))
	if _bosse.has("ingo"):
		# Phase 3 wäre der Trip, den gibt es nur einmal
		_bosse.ingo.kerben = [Werte.zahl("bosse", "ingo.phase_2")] as Array[float]
	f.schutz_zeit = maxf(f.schutz_zeit, 1.0)
	Ton.musik("ingo" if _bosse.has("ingo") else "techno_kampf")
	for k in leute:
		_bosse[k].beginne_kampf()


## Steht statt des Feiernden im Ring
static func _neuer_boss(kennung: String) -> Boss:
	match kennung:
		"kante": return Kante.new()
		"strich": return Strich.new()
		"broesel": return Broesel.new()
	return Ingo.new()


## Udo braucht sein Pult und seine Bühne, und alles dort fragt nach ihm
func _ruehre_udo_ein(b: Ingo) -> void:
	b.pult = zone.pult
	b.pult_platz = zone.PULT + Vector3(0.6, 0, 1.1)
	b.publikum = Vector3(0, BuehnenPlan.BODEN, 0)
	if not BuehnenPlan.im_ring(b.position):
		b.position = Ingo.MITTE
	if zone.pult.rest() == 0:
		zone.pult._ready()
	_alter_ingo = zone.ingo
	zone.ingo = b
	for t: Turm in zone.tuerme:
		if is_instance_valid(t):
			t.ingo = b


func _besiegt(k: String) -> void:
	# Kai und Jannik teilen sich ein Leben, also liegen beide
	if not _laeuft:
		return
	_laeuft = false
	for name_: String in _bosse:
		var b: Boss = _bosse[name_]
		if name_ != k and not b.liegt:
			b.kampf_laeuft = false
			b.leben = 0.0
			b.figur.spiele("umfallen_1", 0.8)
			b.figur.grundhaltung = "liegen"
			b.process_mode = Node.PROCESS_MODE_DISABLED
			b.figur.process_mode = Node.PROCESS_MODE_ALWAYS
			Ereignisse.boss_endet.emit(b)
	Ton.musik("techno")
	Ton.spiele("menge_jubel", null, "stimmen", "Stimmen")
	get_tree().create_timer(LIEGT, false).timeout.connect(_stehen_auf.bind(true))


## Er gibt auf, weil Fistus schon am Boden liegt
func brich_ab() -> void:
	if not _laeuft:
		return
	_laeuft = false
	for b: Boss in _bosse.values():
		b.kampf_laeuft = false
		Ereignisse.boss_endet.emit(b)
	Ton.musik("techno")
	_stehen_auf(false)


func _stehen_auf(lag: bool) -> void:
	if not is_inside_tree() or _bosse.is_empty():
		return
	if lag:
		for b: Boss in _bosse.values():
			b.process_mode = Node.PROCESS_MODE_DISABLED
			b.figur.process_mode = Node.PROCESS_MODE_PAUSABLE
			b.figur.grundhaltung = "stehen"
			b.figur.spiele("aufstehen_1", AUFSTEHEN)
		await get_tree().create_timer(AUFSTEHEN, false).timeout
		if not is_inside_tree():
			return
	for k: String in _bosse:
		var b: Boss = _bosse[k]
		var g: Feiernder = feiernde.get(k)
		if is_instance_valid(g):
			g.global_position = b.global_position
			g.rotation.y = b.rotation.y
			_blende_aus(g, false)
			g.leben = g.leben_max
			g.gnade = Werte.zahl("bosse", "gast.gnade")
			g.geaergert = 0
			if lag:
				g.verbinde()
			g.sagt(Texte.zufall("feiert.steht_auf" if lag else "feiert.gewonnen"))
		b.queue_free()
	_bosse.clear()
	wer = ""
	if _alter_ingo:
		zone.ingo = _alter_ingo
		for t: Turm in zone.tuerme:
			if is_instance_valid(t):
				t.ingo = _alter_ingo
		_alter_ingo = null


func _blende_aus(g: Feiernder, weg: bool) -> void:
	g.visible = not weg
	g.process_mode = Node.PROCESS_MODE_DISABLED if weg else Node.PROCESS_MODE_INHERIT
	if weg:
		g.set_meta("lagen", [g.collision_layer, g.collision_mask])
		g.collision_layer = 0
		g.collision_mask = 0
		g.remove_from_group("figuren")
	else:
		var l: Array = g.get_meta("lagen", [g.collision_layer, g.collision_mask])
		g.collision_layer = l[0]
		g.collision_mask = l[1]
		g.add_to_group("figuren")
