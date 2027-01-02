class_name Rausch
extends Node
## Was Substanzen mit Fistus und seiner Umgebung machen: Pillen, Mischungen, Kotzen, Überschäumen.
## Die Regeln und Uhren dazu stehen in Koerper, die Zahlen in substanzen.cfg und fistus.cfg.

var fistus: Fistus
## Läuft die Kotzszene, zählt die Zeit hoch, sonst unter 0
var kotzzeit := -1.0
## Laufende Mischung und ihre restlichen Sekunden
var mischung := ""
var mischrest := 0.0

var _will_kotzen := false
var _schwall: Strahl
var _finger := false
var _erledigt := 0
var _aussen: Camera3D
var _wartend: Array[String] = []
var _zuhoerer := []
var _sprung := 0.0
var _getan := false
var _herz := 0.0
var _laut := 5.0
var _husten := -1.0
var _zittert := false
var _riesig := []
var _kopf_takt := 0.0
var _faeuste := 1.0


func _ready() -> void:
	var k := Spiel.koerper
	k.kotzt.connect(func() -> void: _will_kotzen = true)
	k.schaeumt_ueber.connect(func() -> void: Ton.spiele("schaum_laeuft", null, "trinken"))
	k.filmriss.connect(func() -> void: _reisse_film.call_deferred())
	k.mischt.connect(func(name_: String) -> void: _wartend.append(name_))
	Ereignisse.treffer.connect(_bei_treffer)
	Ereignisse.konsum.connect(func(was: String) -> void:
		if was in ["schnaps", "gin", "hanfschnaps"]:
			_husten = Werte.zahl("ton", "rausch.husten"))
	add_child(Rauschton.new())
	Aussehen.wende_an(fistus.figur, -1, Spiel.stand.kleidung, true)
	Ereignisse.stufe_erreicht.connect(func(_s: int) -> void: Aussehen.wende_an(fistus.figur, -1, Spiel.stand.kleidung, true))


func _exit_tree() -> void:
	Spiel.zeitlauf = 1.0


func _physics_process(delta: float) -> void:
	var k := Spiel.koerper
	k.angehalten = fistus.raserei_zeit > 0.0 or fistus.gehalten or kotzt()
	if kotzt():
		_kotze(delta)
	elif _will_kotzen and _kann_kotzen():
		beginne_kotzen(false)
	if Input.is_action_just_pressed("hals"):
		stecke_finger()
	_mische(delta)
	_laerme(delta)
	_vergroessere(delta)
	var zittert := k.entzug > 0 and fistus.raserei_zeit <= 0.0
	if zittert != _zittert:
		_zittert = zittert
		if fistus.raserei_zeit <= 0.0:
			fistus.figur.halte_oben("zittern" if zittert else "faeuste_hoch")


# --- Kotzen ---------------------------------------------------------------

func kotzt() -> bool:
	return kotzzeit >= 0.0


func _kann_kotzen() -> bool:
	return fistus.kann_steuern() and not fistus.in_pruefung and not Spiel.koerper.steht_still and not fistus.ausweicht() and Spiel.szene == null


## Jederzeit, beim Überschäumen auch mitten in einer anderen Handlung
func stecke_finger() -> void:
	if not _kann_kotzen() or fistus.handlung.get("name", "") == "hals":
		return
	if not fistus.handlung.is_empty():
		if not Spiel.koerper.schaeumt:
			return
		fistus.brich_ab()
	fistus.angriffe.lass_los()
	var dauer := Werte.zahl("fistus", "kotzen.finger_dauer")
	fistus.haende.schluckt_art = "finger"
	fistus.figur.spiele("finger_im_hals", dauer, "oben")
	Ton.stimme(fistus, "wuergen")
	fistus.beginne("hals", dauer, 1.0, beginne_kotzen.bind(true), 0.3)


func beginne_kotzen(finger: bool) -> void:
	_will_kotzen = false
	_finger = finger
	_erledigt = 0
	fistus.brich_ab()
	fistus.angriffe.lass_los()
	kotzzeit = 0.0
	fistus.figur.ohne_kopf(false)
	fistus.ich.active = false
	Aussehen.joint(fistus.figur, true)
	fistus.figur.spiele("kotzen", Werte.zahl("fistus", "kotzen.dauer"))
	# Erstes Drittel: Würgen. Mit dem Finger hat er das schon hinter sich
	if not finger:
		Ton.stimme(fistus, "wuergen")
	_aussen = Camera3D.new()
	_aussen.fov = 55.0
	_aussen.cull_mask = Aussehen.AUSSEN
	Spiel.zone.add_child(_aussen)
	_stelle_kamera()
	_aussen.make_current()


## Schräg vor ihm, dort wo am meisten Platz ist
func _stelle_kamera() -> void:
	var weit := Werte.zahl("fistus", "kotzen.kamera")
	var ziel := fistus.global_position + Vector3.UP * 0.95
	var raum := fistus.get_world_3d().direct_space_state
	var bester := -1.0
	for grad: float in [35.0, -35.0, 70.0, -70.0, 110.0, -110.0, 160.0]:
		var weg := fistus.vorn().rotated(Vector3.UP, deg_to_rad(grad)) * weit + Vector3.UP * 0.45
		var stoss := raum.intersect_ray(PhysicsRayQueryParameters3D.create(ziel, ziel + weg, Kaempfer.EBENE_WELT))
		var frei := weg.length() if stoss.is_empty() else ziel.distance_to(stoss.position) - 0.25
		if frei > bester + 0.2:
			bester = frei
			_aussen.look_at_from_position(ziel + weg.normalized() * maxf(frei, 0.6), ziel + Vector3.DOWN * 0.42)


func _kotze(delta: float) -> void:
	kotzzeit += delta
	var anteil := kotzzeit / Werte.zahl("fistus", "kotzen.dauer")
	_draenge_weg()
	if _erledigt < 1 and anteil > 0.22:
		_erledigt = 1
		Ton.stimme(fistus, "kotzen")
		_schwall = Strahl.new()
		_schwall.schwall = true
		Spiel.zone.add_child(_schwall)
	if _erledigt < 2 and anteil > 0.32:
		_erledigt = 2
		Spiel.koerper.gekotzt(_finger)
		Spiel.stand.zaehle("kotzen")
		Spiel.stand.flecken.kotze = minf(Spiel.stand.flecken.kotze + Werte.zahl("fistus", "kotzen.fleck"), 1.0)
		var p := Pfuetze.neu(_mundort())
		p.radius = Werte.zahl("fistus", "kotzen.pfuetze")
		p.farbe = Color("#a9a34a", 0.95)
		p.brocken = true
		Spiel.zone.add_child(p)
		Ton.spiele("kotze_platscht", p.global_position, "koerper")
		Ereignisse.schandtat.emit("kotzen", fistus.global_position, null)
	_speie(anteil, delta)
	# Zweiter Schub aus _speie: noch einmal Schwall, kurz darauf Aufplatschen
	if anteil > 0.48 and anteil - delta / Werte.zahl("fistus", "kotzen.dauer") <= 0.48:
		Ton.stimme(fistus, "kotzen")
	if anteil > 0.58 and anteil - delta / Werte.zahl("fistus", "kotzen.dauer") <= 0.58:
		Ton.spiele("kotze_platscht", _mundort(), "koerper")
	if _erledigt < 3 and anteil > 0.72:
		_erledigt = 3
		fistus.sagt(Texte.zufall("fistus.kotzen"))
	if anteil >= 1.0:
		_beende_kotzen()


## Zwei Schübe aus dem Mund, dazwischen und danach tropft es nur noch
func _speie(anteil: float, delta: float) -> void:
	if not is_instance_valid(_schwall):
		return
	var druck := maxf(smoothstep(0.22, 0.27, anteil) * smoothstep(0.43, 0.38, anteil), 0.8 * smoothstep(0.48, 0.52, anteil) * smoothstep(0.66, 0.58, anteil))
	if druck < 0.04:
		_schwall.aus()
		return
	var s := fistus.figur.skelett
	var kopf := s.global_transform * s.get_bone_global_pose(s.find_bone("Head"))
	var mund := kopf * Vector3(0.0, 0.075, 0.135)
	_schwall.ziele(mund, (fistus.vorn() + Vector3.DOWN * 0.45).normalized(), druck, delta)


func _beende_kotzen() -> void:
	kotzzeit = -1.0
	if is_instance_valid(_schwall):
		_schwall.queue_free()
	Aussehen.joint(fistus.figur, false)
	fistus.figur.ohne_kopf(true)
	fistus.ich.active = true
	fistus.figur.loese()
	fistus.kamera.make_current()
	fistus.schutz_zeit = maxf(fistus.schutz_zeit, 0.6)
	if is_instance_valid(_aussen):
		_aussen.queue_free()


## Auf dem Boden vor seinen Füßen
func _mundort() -> Vector3:
	return fistus.global_position + fistus.vorn() * 0.75


## Alle treten auf drei Meter zurück, auch wer gerade zuschlagen wollte
func _draenge_weg() -> void:
	var weit := Werte.zahl("fistus", "kotzen.abstand")
	for k: Kaempfer in get_tree().get_nodes_in_group("figuren"):
		if k.ist_boss or k.unverwundbar or not k.kann_handeln() or k.abstand(fistus) >= weit or (k is Gast and k.haltung.begins_with("sitzen")):
			continue
		var weg := k.global_position - fistus.global_position
		weg.y = 0.0
		# Wer angreift, läuft gegen den Schub an
		k.weiche(weg.normalized() if weg.length() > 0.05 else fistus.vorn(), 2.2 + (k.kampftempo() if k is Gegner and k.wuetend else 0.0))


# --- Filmriss -------------------------------------------------------------

func _reisse_film() -> void:
	if Spiel.szene != null or not Spiel.laeuft() or Spiel.laedt:
		return
	if kotzt():
		_beende_kotzen()
	await Filmriss.new().starte(Spiel.zone)


# --- Pillen und Mischungen --------------------------------------------------

## So weit fliegt, wen Fistus trifft, in Metern. 0 heißt: wie sonst
static func flugweite(m: String) -> float:
	if m == "rakete":
		return Werte.zahl("substanzen", "mischung_rakete.flug")
	if Spiel.koerper.hat_pille("superkraft"):
		return Werte.zahl("substanzen", "pille_superkraft.flug")
	return 0.0


## Der Schlag ist gebaut, jetzt kommt die Wucht der Substanzen dazu.
func verstaerke(t: Treffer) -> void:
	t.rueckstoss = maxf(t.rueckstoss, flugweite(mischung))


## Der Schlag ist draußen, ob er trifft oder nicht
func nach_schlag() -> void:
	if mischung == "rakete":
		# Der Stoß klingt mit Faktor 5 je Sekunde ab, daraus ergibt sich der Weg
		fistus.stosse(-fistus.vorn() * Werte.zahl("substanzen", "mischung_rakete.rutschen") * 5.0)


## Wer getroffen wurde und noch steht, fliegt auch.
func schleudere(z: Kaempfer, t: Treffer) -> void:
	var weit := flugweite(mischung)
	if Spiel.koerper.hat_pille("mond"):
		weit = maxf(weit, maxf(t.rueckstoss, 1.5))
	if weit > 0.0 and not (z.ist_boss or z.liegt or z.fliegt or z.gepackt):
		z.schleudere(t.richtung, weit)


func _mische(delta: float) -> void:
	if mischung.is_empty():
		if _wartend.is_empty() or Spiel.szene != null or fistus.in_pruefung or Spiel.koerper.steht_still:
			return
		mischung = _wartend.pop_front()
		mischrest = Werte.zahl("substanzen", "mischung_%s.dauer" % mischung)
		_getan = false
		Ereignisse.mittelfeld.emit("", Texte.text("mischung." + mischung), "", 2.5)
		Ereignisse.schandtat.emit("mischung", fistus.global_position, null)
		match mischung:
			"ruelpsbombe": Ton.stimme(fistus, "luftholen")
			"stammtisch": _beginne_stammtisch()
			"wackelkontakt": _sprung = 0.0
		return
	# Die springende Zeit soll ihre eigene Dauer nicht verändern
	mischrest -= delta / maxf(Engine.time_scale, 0.05) if mischung == "wackelkontakt" else delta
	match mischung:
		"wackelkontakt": _springe(delta / maxf(Engine.time_scale, 0.05))
		"stammtisch":
			if not _getan and mischrest < Werte.zahl("substanzen", "mischung_stammtisch.dauer") / 2.0:
				_getan = true
				fistus.sagt(Texte.zufall("fistus.philosoph"))
	if mischrest <= 0.0:
		var vorbei := mischung
		mischung = ""
		Spiel.zeitlauf = 1.0
		_zuhoerer.clear()
		if vorbei == "ruelpsbombe":
			_zuende_ruelpsbombe()


func _springe(delta: float) -> void:
	_sprung -= delta
	if _sprung <= 0.0:
		_sprung = Werte.spanne("substanzen", "mischung_wackelkontakt.sprung")
		var langsam := Werte.zahl("substanzen", "mischung_wackelkontakt.langsam")
		Spiel.zeitlauf = Werte.zahl("substanzen", "mischung_wackelkontakt.schnell") if Spiel.zeitlauf == langsam else langsam


func _beginne_stammtisch() -> void:
	fistus.sagt(Texte.zufall("fistus.philosoph"))
	for k: Kaempfer in get_tree().get_nodes_in_group("figuren"):
		if k is Gegner and (k.wuetend or k.ist_boss) and not (k.liegt or k.fliegt or k.gepackt or k.unverwundbar) and k.abstand(fistus) <= Werte.zahl("substanzen", "mischung_stammtisch.umkreis"):
			k.hoere_zu(Werte.zahl("substanzen", "mischung_stammtisch.dauer"))
			_zuhoerer.append(k)


func _bei_treffer(_t: Treffer, wen: Node) -> void:
	if wen in _zuhoerer:
		_zuhoerer.erase(wen)
		(wen as Kaempfer).wache_auf()


func _zuende_ruelpsbombe() -> void:
	Ton.stimme(fistus, "ruelpsbombe")
	Ereignisse.wucht.emit(0.0, 1.0)
	var liegt := Werte.zahl("substanzen", "mischung_ruelpsbombe.liegt")
	var meckern := 0
	for k: Kaempfer in get_tree().get_nodes_in_group("figuren"):
		if k.liegt or k.fliegt or k.gepackt or k.unverwundbar or k.abstand(fistus) > Werte.zahl("substanzen", "mischung_ruelpsbombe.umkreis"):
			continue
		# Sie zählt nicht als Angriff und haut deshalb auch niemanden k. o.
		k.leben = maxf(k.leben - Werte.zahl("substanzen", "mischung_ruelpsbombe.schaden"), minf(k.leben, 1.0))
		if k.ist_boss:
			k.taumle(Werte.zahl("substanzen", "mischung_ruelpsbombe.taumeln"))
		else:
			k.kippe_um(liegt)
			if k is Gast and not k.wuetend:
				# Wer nicht kämpft, steht auf und meckert, nicht alle im selben Moment
				# Nur die Nummer merken, bis dahin kann er schon verschwunden sein
				var nummer := k.get_instance_id()
				get_tree().create_timer(liegt + 0.6 + 0.35 * meckern, false).timeout.connect(func() -> void:
					var wer := instance_from_id(nummer) as Kaempfer
					if wer and not wer.liegt and not wer.wuetend:
						wer.sagt(Texte.zufall("gast.meckerer")))
				meckern += 1


# --- Körper und Köpfe -----------------------------------------------------

func _laerme(delta: float) -> void:
	var k := Spiel.koerper
	if k.hat("kokain"):
		_herz -= delta
		if _herz <= 0.0:
			_herz = 60.0 / Werte.zahl("ton", "rausch.herz")
			Ton.spiele("herzschlag", null, "koerper")
	if _husten >= 0.0:
		_husten -= delta
		if _husten < 0.0:
			Ton.stimme(fistus, "husten")
	if k.hat("cannabis"):
		_laut -= delta
		if _laut <= 0.0:
			_laut = Werte.spanne("ton", "rausch.kichern")
			Ton.stimme(fistus, "kichern")
	else:
		_laut = Werte.spanne("ton", "rausch.kichern")


func _vergroessere(delta: float) -> void:
	var k := Spiel.koerper
	var faust := Werte.zahl("substanzen", "pille_faeuste.groesse") if k.hat_pille("faeuste") else 1.0
	if faust != _faeuste:
		_faeuste = faust
		fistus.figur.handgroesse(faust)
	_kopf_takt -= delta
	if _kopf_takt > 0.0:
		return
	_kopf_takt = 0.25
	if k.hat_pille("koepfe"):
		for f: Kaempfer in get_tree().get_nodes_in_group("figuren"):
			if f.figur and not f in _riesig:
				_riesig.append(f)
				f.figur.kopfgroesse(Werte.zahl("substanzen", "pille_koepfe.groesse"))
	elif not _riesig.is_empty():
		for f: Variant in _riesig:
			if is_instance_valid(f):
				f.figur.kopfgroesse(1.0)
		_riesig.clear()
