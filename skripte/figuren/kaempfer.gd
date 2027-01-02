class_name Kaempfer
extends CharacterBody3D
## Gemeinsames aller Figuren außer Fistus: Leben, Treffer, Taumeln, Fliegen, Liegen, Laufen.
## Was eine Figur sonst tut, steht in _verhalten.

signal umgefallen(tot_: bool)

## So viele stöhnen höchstens zugleich
## Sekunden: so lange starrt er an sich herunter, und so lange rennt, wer nicht ganz verschwindet
const SCHRECK := 1.1
const RENNT := 5.0
const STOEHNEN := 3
const EBENE_WELT := 1
const EBENE_FISTUS := 2
const EBENE_FIGUREN := 4
const EBENE_SACHEN := 8
const EBENE_AUSLOESER := 16
const SCHWERKRAFT := 9.8

## Bis zu welchem Rechenschritt wer stöhnt
static var _stoehnende: Array = []
## Wer in diesem Rechenschritt steht, nach Feldern von 1 m, siehe _nachbarn
static var _felder := {}
static var _felder_schritt := -1
## Die Werte zum Abstand, einmal je Schritt geholt statt einmal je Figur
static var _abstand := {}

## Nur Figuren mit Namen haben eine Kennung, sie steht im Spielstand
var kennung := ""
var name_text := ""
## Stimme und Sprecher: „kante", „mann_tief" und so weiter
var stimme := ""
## Tonhöhe und Tempo der Stimme, etwa im Rausch
var stimmhoehe := 1.0
var leben := 30.0
var leben_max := 30.0
var figur: Figur
var agent: NavigationAgent3D

var ist_boss := false
var unverwundbar := false
## Geht immer nur K. o., nie tot
var nur_ko := false
## Lässt sich nicht packen
var nicht_packbar := false
## Bleibt bis zum Zonenende liegen
var bleibt_liegen := false

var liegt := false
var tot := false
var durchsucht := false
## Auffällige Teile aus Aussehen.STELLEN, die ihm Fistus abnehmen kann
var kleider: Array[String] = []
var gepackt := false
## Er fliegt gerade in einen Abgangsort, Abgang bewegt ihn
var geht_ab := false
## Darin steckt er fest, bis seine Liegezeit um ist
var steckt_in: Abgangsort
## In der Luft nach einem K. o. oder Wurf
var fliegt := false
var taumel_zeit := 0.0
var betaeubt_zeit := 0.0
var offen_zeit := 0.0
var offen_faktor := 0.0
var blind_zeit := 0.0
## Nach einer Kopfnuss: So lange trifft der nächste Schlag doppelt
var wund_zeit := 0.0
## So lange steht er nach einem Konter offen da, der nächste Nahkampftreffer verbraucht es
var gekontert_zeit := 0.0
## Haltung dabei
var konter_haltung := "torkeln"
var tempo := 1.4
var liege_zeit := 0.0
var _stoehnt_in := -2.0
var steht_auf := false
## Name des letzten Angriffs, der getroffen hat
var letzter_angriff := ""
## Was die Figur in der Hand hält, Beute für Fistus
var sache: Sache
## In dieser Hand hält er sie
var sache_seite := "Right"

## So lange sieht er noch zu etwas anderem hin, und wohin
var abgelenkt := 0.0
var abgelenkt_ort := Vector3.ZERO
var ausgezogen := false
## Aufgewacht ohne Kleidung: so lange hält er sich schon die Arme vor und rennt, 0 heißt gar nicht
var schaemt_sich := 0.0
var _gangart_vorher := ""

var _taumelschutz := 0.0
var _nussschutz := 0.0
var _betaeubungsschutz := 0.0
var _flug := Vector3.ZERO
## Geschwindigkeit ohne Wegsuche für Sturmläufe, gilt nur für diesen Schritt
var direkt := Vector3.ZERO
## Hier hat ihn zuletzt der Boden gehalten
var _stand_bei := Vector3.INF
var _takt := randi() % 6
var _hakt := 0.0
var _hakt_bei := Vector3.ZERO
var _heraus := 0.0
var _heraus_seite := 1.0
var _laufziel := Vector3.INF
var _lauftempo := 0.0
var _schub := Vector3.ZERO
var _wurf: Treffer
var _wurf_opfer := []
## So lange kommt er schon nicht an jemandem vorbei
var _klemmt := 0.0


func _init() -> void:
	collision_layer = EBENE_FIGUREN
	collision_mask = EBENE_WELT


func _ready() -> void:
	add_to_group("figuren")
	add_to_group("benutzbar")
	var form := CollisionShape3D.new()
	var kapsel := CapsuleShape3D.new()
	kapsel.radius = _radius()
	kapsel.height = _hoehe()
	form.shape = kapsel
	form.position.y = kapsel.height / 2.0
	form.name = "Form"
	add_child(form)
	agent = NavigationAgent3D.new()
	agent.path_desired_distance = 0.4
	agent.target_desired_distance = 0.3
	# Das Netz liegt 0,2 m über dem Boden, an Kanten mehr: Sonst gälte ein Punkt dort nie als erreicht und er träte auf der Stelle
	agent.path_height_offset = 0.2
	add_child(agent)


func _radius() -> float:
	return 0.32


func _hoehe() -> float:
	return 1.8


## Mitte des Oberkörpers, Ziel für Schläge und Blicke
func mitte() -> Vector3:
	return global_position + Vector3.UP * _hoehe() * 0.6


func kopf() -> Vector3:
	return global_position + Vector3.UP * (_hoehe() + 0.1)


func ist_offen() -> bool:
	return not liegt and (offen_zeit > 0.0 or betaeubt_zeit > 0.0 or blind_zeit > 0.0)


func kann_handeln() -> bool:
	return not (liegt or fliegt or gepackt or steht_auf) and taumel_zeit <= 0.0 and betaeubt_zeit <= 0.0 and gekontert_zeit <= 0.0


## Steht wehrlos da: nach einem Konter, mit blutiger Nase oder betäubt
func benommen() -> bool:
	return not liegt and (gekontert_zeit > 0.0 or wund_zeit > 0.0 or betaeubt_zeit > 0.0)


func oeffne(dauer: float, faktor := 0.0) -> void:
	offen_zeit = maxf(offen_zeit, dauer)
	offen_faktor = faktor


## Gibt true zurück, wenn der Treffer zählt.
func nimm_treffer(t: Treffer) -> bool:
	if liegt or unverwundbar or fliegt:
		return false
	var schaden := t.schaden * _schadensfaktor(t)
	leben = maxf(leben - schaden, 0.0)
	wund_zeit = 0.0
	if t.wucht:
		gekontert_zeit = 0.0
	letzter_angriff = t.angriff
	Ereignisse.treffer.emit(t, self)
	_bei_treffer(t)
	if liegt:
		return true
	if leben <= 0.0 and _darf_fallen(t):
		falle(t)
		return true
	if t.angriff == "kopfnuss":
		mach_wund(t)
	_taumle(t)
	return true


## Stirn auf Nase: Er taumelt, blutet und steckt den nächsten Treffer doppelt ein.
func mach_wund(_t: Treffer) -> void:
	wund_zeit = Werte.zahl("kampf", "kopfnuss.taumeln")
	Blut.nase(self)


func _schadensfaktor(t: Treffer) -> float:
	var f := 1.0
	if ist_offen():
		f = offen_faktor if offen_faktor > 0.0 and offen_zeit > 0.0 else Werte.zahl("kampf", "gegner.offen_faktor")
	if wund_zeit > 0.0:
		f = maxf(f, Werte.zahl("kampf", "kopfnuss.wund_faktor"))
	if t.wucht:
		f = maxf(f, Werte.zahl("kampf", "konter.faktor"))
	if t.taeter is Kaempfer:
		f *= Werte.zahl("kampf", "gegner.untereinander")
	return f


func _taumle(t: Treffer) -> void:
	if t.rueckstoss > 0.0:
		_schub = t.richtung * t.rueckstoss * 5.0
	# Im Schutz nach dem letzten Taumeln macht ein Treffer nur Schaden
	# Eine einzelne Kopfnuss kommt immer durch, erst die nächste kurz danach prallt ab
	var nuss := t.angriff == "kopfnuss" and _nussschutz <= 0.0
	if nuss:
		_nussschutz = Werte.zahl("kampf", "kopfnuss.pause") - 0.5
	if (_taumelschutz <= 0.0 or nuss) and (t.taumeln > 0.0 or t.betaeubt > 0.0):
		if t.betaeubt > 0.0:
			betaeube(t.betaeubt)
		taumel_zeit = maxf(taumel_zeit, t.taumeln)
		_taumelschutz = maxf(t.taumeln, t.betaeubt) + Werte.zahl("kampf", "gegner.taumelschutz")
		if nuss:
			# Bis zur nächsten Kopfnuss hält er den Rest aus, sonst käme er nie zum Schlagen
			_taumelschutz = maxf(_taumelschutz, Werte.zahl("kampf", "kopfnuss.pause"))
		_abbrechen()
	if figur:
		var wo := t.ort if not t.ort.is_empty() else ["brust", "kopf", "links", "rechts"][randi() % 4] as String
		figur.zucke(t.richtung, wo, maxf(t.taumeln, 0.5 if t.schwer else 0.35), t.schwer)


func betaeube(dauer: float) -> void:
	betaeubt_zeit = maxf(betaeubt_zeit, dauer)
	_abbrechen()


func falle(t: Treffer) -> void:
	if Einlage.faengt_ab(self, t):
		return
	liegt = true
	tot = t.toetet and not nur_ko and not ist_boss
	leben = 0.0
	gekontert_zeit = 0.0
	_abbrechen()
	stehe()
	collision_layer = 0
	fliegt = not geht_ab
	var weite := maxf(t.rueckstoss, Spiel.zufall.randf_range(1.0, 3.0))
	# Wurfbahn: Die Weite ergibt sich aus waagerechtem Tempo mal Flugzeit
	var hoch := clampf(1.2 + weite * 0.45, 1.5, 5.0)
	_flug = t.richtung * weite / (2.0 * hoch / SCHWERKRAFT) * Spiel.flugschwere() + Vector3.UP * hoch
	liege_zeit = Werte.spanne("kampf", "ko.liegezeit")
	if figur and not geht_ab:
		figur.falle(weite, (global_basis.inverse() * t.richtung).z < -0.4)
	var durch_fistus := t.taeter == Spiel.fistus and t.taeter != null
	if not kennung.is_empty():
		Spiel.merke_opfer(kennung, tot)
	Ereignisse.liegt.emit(self, tot, durch_fistus)
	umgefallen.emit(tot)
	_bei_fall(t)


## Läuft einen Schritt weiter auf ein Ziel zu. In jedem Bild neu aufrufen.
func laufe_zu(ziel: Vector3, tempo_: float) -> bool:
	var weg := ziel - global_position
	if absf(weg.y) < STOCKWERK:
		weg.y = 0
	if weg.length() < 0.35:
		stehe()
		return true
	if _laufziel.distance_to(ziel) > 0.5:
		_laufziel = ziel
		agent.target_position = ziel
	_lauftempo = tempo_
	return false


func stehe() -> void:
	_laufziel = Vector3.INF
	_lauftempo = 0.0


func schaue_zu(ziel: Vector3, delta := 1.0) -> void:
	var weg := ziel - global_position
	if Vector2(weg.x, weg.z).length() < 0.05:
		return
	rotation.y = rotate_toward(rotation.y, atan2(-weg.x, -weg.z), delta * 9.0)


## Winkel in Grad zwischen Blickrichtung und Ziel
func winkel_zu(ziel: Vector3) -> float:
	var weg := ziel - global_position
	return absf(rad_to_deg(Vector2(-global_basis.z.x, -global_basis.z.z).angle_to(Vector2(weg.x, weg.z))))


func abstand(zu: Node3D) -> float:
	return weit(global_position, zu.global_position)


## Ab diesem Höhenunterschied steht jemand auf einem anderen Stockwerk. Auf Treppen ist es weniger.
const STOCKWERK := 1.6


## Abstand am Boden. Auf einem anderen Stockwerk ist er immer groß, sonst träfe und griffe man durch Decken.
static func weit(a: Vector3, b: Vector3) -> float:
	var flach := Vector2(b.x - a.x, b.z - a.z).length()
	var hoch := absf(b.y - a.y)
	return flach if hoch < STOCKWERK else flach + hoch * 4.0


func sagt(text: String, dauer := 0.0) -> void:
	Ereignisse.sprechblase.emit(self, text, dauer)


func _physics_process(delta: float) -> void:
	_taumelschutz -= delta
	_nussschutz -= delta
	_betaeubungsschutz -= delta
	abgelenkt = maxf(abgelenkt - delta, 0.0)
	if fliegt:
		_fliege(delta)
		return
	if liegt:
		_liege(delta)
		return
	if gepackt:
		return
	offen_zeit = maxf(offen_zeit - delta, 0.0)
	blind_zeit = maxf(blind_zeit - delta, 0.0)
	wund_zeit = maxf(wund_zeit - delta, 0.0)
	var war_benommen := betaeubt_zeit > 0.0
	betaeubt_zeit = maxf(betaeubt_zeit - delta, 0.0)
	taumel_zeit = maxf(taumel_zeit - delta, 0.0)
	if gekontert_zeit > 0.0:
		gekontert_zeit = maxf(gekontert_zeit - delta, 0.0)
		if figur:
			figur.halte(konter_haltung)
	_lauftempo = 0.0
	direkt = Vector3.ZERO
	if schaemt_sich > 0.0 and kann_handeln():
		_renne_bedeckt(delta)
	elif kann_handeln():
		_verhalten(delta)
	elif war_benommen and figur and taumel_zeit <= 0.0:
		figur.halte("benommen")
	_bewege(delta)


func _bewege(delta: float) -> void:
	var v := Vector3.ZERO
	if _lauftempo > 0.0 and _laufziel != Vector3.INF:
		var naechster := agent.get_next_path_position()
		var weg := naechster - global_position
		weg.y = 0
		if weg.length() < 0.05:
			weg = _laufziel - global_position
			weg.y = 0
		v = weg.normalized() * _lauftempo * tempo_faktor()
		if weg.length() > 0.05:
			schaue_zu(global_position + weg, delta)
	if direkt != Vector3.ZERO:
		v = direkt
	else:
		v = _halte_abstand(_loese_dich(v, delta), delta)
		_merke_klemmen(v, delta)
	velocity = Vector3(v.x + _schub.x, velocity.y - SCHWERKRAFT * delta, v.z + _schub.z)
	_schub = _schub.move_toward(Vector3.ZERO, delta * maxf(_schub.length() * 5.0, 2.0))
	if is_on_floor() and velocity.y < 0.0:
		velocity.y = -0.5
	# Wer einfach dasteht, prüft den Boden nur jedes sechste Mal: Die Hälfte aller Leute steht fast immer
	var ruht := v == Vector3.ZERO and velocity.x == 0.0 and velocity.z == 0.0 and is_on_floor() and global_position == _stand_bei
	if not ruht or (Engine.get_physics_frames() + _takt) % 6 == 0:
		move_and_slide()
		_stand_bei = global_position
	else:
		velocity = Vector3.ZERO
	# Wer nach einem Konter offen dasteht, handelt nicht, braucht aber seine Haltung
	if figur and (kann_handeln() or gekontert_zeit > 0.0):
		figur.laufe(Vector2(v.x, v.z).length())


## Klemmt in einer Ecke, die der Weg zu eng nimmt: kurz schräg heraus, mal links, mal rechts herum.
## Gedreht wird nur, wohin er will. Was ihn von anderen wegdrückt, gilt weiter, sonst liefe er durch sie durch.
func _loese_dich(v: Vector3, delta: float) -> Vector3:
	if _heraus <= 0.0:
		return v
	_heraus -= delta
	return v.rotated(Vector3.UP, _heraus_seite * deg_to_rad(100.0))


func _merke_klemmen(v: Vector3, delta: float) -> void:
	var gelaufen := Vector2(global_position.x - _hakt_bei.x, global_position.z - _hakt_bei.z).length()
	_hakt_bei = global_position
	if v.length() < 0.5 or gelaufen > v.length() * delta * 0.2:
		_hakt = move_toward(_hakt, 0.0, delta)
		return
	_hakt += delta
	if _hakt > 0.3:
		_hakt = 0.0
		_heraus = 0.45
		_heraus_seite *= -1.0


## Steht aufrecht im Raum, andere gehen um ihn herum
func braucht_platz() -> bool:
	return collision_layer & EBENE_FIGUREN != 0 and not (liegt or fliegt or gepackt)


## Weicht nicht von der Stelle, wenn ihm jemand zu nah kommt
func bleibt_stehen() -> bool:
	return ist_boss


## Alle, die in den neun Feldern um ihn herum stehen
func _nachbarn() -> Array:
	var schritt := Engine.get_physics_frames()
	if schritt != _felder_schritt:
		_felder_schritt = schritt
		_felder.clear()
		for n: String in ["weite", "eng", "geduld", "druck", "tempo"]:
			_abstand[n] = Werte.zahl("figuren", "abstand." + n)
		for k: Kaempfer in get_tree().get_nodes_in_group("figuren"):
			var feld := Vector2i(floori(k.global_position.x), floori(k.global_position.z))
			if not _felder.has(feld):
				_felder[feld] = []
			_felder[feld].append(k)
	var alle := []
	var hier := Vector2i(floori(global_position.x), floori(global_position.z))
	for x in range(-1, 2):
		for z in range(-1, 2):
			alle.append_array(_felder.get(hier + Vector2i(x, z), []))
	return alle


## Figuren stehen nicht ineinander: Wer läuft, geht außen herum, wer zu dicht steht, rückt ab.
func _halte_abstand(v: Vector3, delta: float) -> Vector3:
	if not braucht_platz() or bleibt_stehen():
		return v
	var alle := _nachbarn()
	var druck := Vector3.ZERO
	var gebremst := false
	var selbst_da := false
	for k: Variant in alle:
		if not is_instance_valid(k):
			continue
		if k == self:
			selbst_da = true
			continue
		var weg: Vector3 = global_position - k.global_position
		if absf(weg.y) > 1.0 or not k.braucht_platz():
			continue
		weg.y = 0
		var weit := weg.length()
		if weit >= _abstand.weite:
			continue
		# Genau aufeinander: Wer in der Liste vorn steht, geht zur einen Seite, der andere zur anderen
		var richtung := weg / weit if weit > 0.01 else (Vector3.RIGHT if selbst_da else Vector3.LEFT)
		druck += richtung * (_abstand.weite - weit) / _abstand.weite
		var hin := -v.dot(richtung)
		if hin <= 0.0 or weit > _abstand.eng or _klemmt > _abstand.geduld:
			continue
		gebremst = true
		v += richtung * hin
		# Trifft er ihn mittig, geht er rechts vorbei
		if v.length() < hin * 0.5:
			v += richtung.cross(Vector3.UP) * hin * 0.7
	# Kommt er zu lange nicht vorbei, drängelt er sich kurz durch
	if _klemmt > _abstand.geduld:
		_klemmt = _klemmt + delta if _klemmt < _abstand.geduld + 0.5 else 0.0
	else:
		_klemmt = _klemmt + delta if gebremst else maxf(_klemmt - delta, 0.0)
	return v + (druck * _abstand.druck).limit_length(_abstand.tempo)


## Cannabis bremst alle Gegner
func tempo_faktor() -> float:
	return Spiel.gegnertempo()


func _fliege(delta: float) -> void:
	_flug.y -= SCHWERKRAFT * delta * Spiel.flugschwere()
	if _wurf:
		_reisse_um()
	var stoss := move_and_collide(_flug * delta)
	if stoss:
		if stoss.get_normal().y > 0.6:
			fliegt = false
			_gelandet()
		else:
			_flug = Vector3(0, minf(_flug.y, 0.0), 0)
	elif global_position.y < -20.0:
		fliegt = false
		_wurf = null


func _gelandet() -> void:
	Ton.spiele("koerper_faellt", global_position)
	if _wurf:
		var t := _wurf
		_wurf = null
		nimm_treffer(t)


## Fistus hat ihn gepackt: kein eigenes Handeln, keine Kollision
func werde_gepackt() -> void:
	gekontert_zeit = 0.0
	gepackt = true
	collision_layer = 0
	_abbrechen()
	stehe()
	if figur:
		figur.spiele("getragen_werden")
	Ton.stimme(self, "schrei")


func werde_losgelassen(ort: Vector3) -> void:
	gepackt = false
	collision_layer = EBENE_FIGUREN
	global_position = ort
	taumel_zeit = maxf(taumel_zeit, 0.6)


## Fliegt so viele Meter und reißt mit, wer im Weg steht. Der Schaden kommt bei der Landung.
func werde_geworfen(t: Treffer, weite: float) -> void:
	_wurf = t
	_wurf_opfer = []
	fliegt = true
	var hoch := 3.5
	_flug = t.richtung * weite / (2.0 * hoch / SCHWERKRAFT) * Spiel.flugschwere() + Vector3.UP * hoch
	if figur:
		figur.spiele("purzeln", 0.8)


## Fliegt so viele Meter, ohne dass die Landung noch einmal schadet
func schleudere(richtung: Vector3, weite: float) -> void:
	fliegt = true
	_schub = Vector3.ZERO
	var hoch := 3.0
	_flug = richtung * weite / (2.0 * hoch / SCHWERKRAFT) * Spiel.flugschwere() + Vector3.UP * hoch
	if figur:
		figur.spiele("purzeln", 0.8)


## Tritt in diesem Schritt zur Seite, was er sonst auch tut
func weiche(richtung: Vector3, tempo_: float) -> void:
	_schub = richtung * tempo_


## Fällt um und steht von selbst wieder auf. Kein Angriff, niemand wird wütend.
func kippe_um(dauer: float) -> void:
	betaeube(dauer)
	if figur:
		figur.spiele("rueckstoss", 0.8)
		get_tree().create_timer(dauer - 0.9, false).timeout.connect(func() -> void:
			if not (liegt or fliegt or gepackt):
				figur.spiele("aufstehen_1", 0.9))


func taumle(dauer: float) -> void:
	taumel_zeit = maxf(taumel_zeit, dauer)
	_abbrechen()


## Bleibt stehen, hört Fistus zu und ist dabei offen
func hoere_zu(dauer: float) -> void:
	_betaeubungsschutz = 0.0
	taumel_zeit = 0.0
	stehe()
	_abbrechen()
	betaeubt_zeit = maxf(betaeubt_zeit, dauer)
	if Spiel.fistus:
		schaue_zu(Spiel.fistus.global_position)
	if figur:
		figur.spiele("arme_verschraenkt", dauer)


func wache_auf() -> void:
	betaeubt_zeit = 0.0


func _reisse_um() -> void:
	for k: Kaempfer in get_tree().get_nodes_in_group("figuren"):
		if k == self or k.liegt or k in _wurf_opfer or k.global_position.distance_to(global_position) > 1.3:
			continue
		_wurf_opfer.append(k)
		var t := Treffer.neu(_wurf.taeter, _wurf.angriff, _wurf.schaden)
		t.taumeln = _wurf.taumeln
		t.rueckstoss = _wurf.rueckstoss
		t.schwer = true
		t.blut = _wurf.blut
		t.richtung = _wurf.richtung
		k.nimm_treffer(t)


## Auf einer Pfütze ausgerutscht
func rutsche_aus() -> void:
	if liegt or fliegt or gepackt or unverwundbar:
		return
	Ton.spiele("ausrutschen", global_position)
	if ist_boss:
		taumel_zeit = Werte.zahl("fistus", "drang.rutschen_boss")
		_abbrechen()
		return
	betaeube(Werte.zahl("fistus", "drang.rutschen_liegt"))
	if figur:
		figur.spiele("purzeln", Werte.zahl("fistus", "drang.rutschen_liegt"))


## Sieht diese Figur Fistus gerade? Nur wer Augen für ihn hat, überschreibt das.
func sieht_fistus() -> bool:
	return false


## Freie Sicht auf Fistus im Blickfeld, egal ob das jemanden kümmert
func hat_im_blick() -> bool:
	var f := Spiel.fistus
	if f == null or liegt or fliegt or gepackt or blind_zeit > 0.0 or betaeubt_zeit > 0.0 or abgelenkt > 0.0:
		return false
	return abstand(f) <= Werte.zahl("figuren", "sicht.weite") and winkel_zu(f.global_position) <= Werte.zahl("figuren", "sicht.winkel") and freie_bahn(f)


## Hat er gesehen, was dort passiert ist?
func sieht_tat(wo: Node3D, weite: float) -> bool:
	if liegt or fliegt or gepackt or blind_zeit > 0.0 or betaeubt_zeit > 0.0:
		return false
	return abstand(wo) <= weite and winkel_zu(wo.global_position) <= Werte.zahl("figuren", "sicht.winkel") and freie_bahn(wo)


func freie_bahn(zu: Node3D) -> bool:
	var frage := PhysicsRayQueryParameters3D.create(kopf() + Vector3.DOWN * 0.25, zu.global_position + Vector3.UP * 1.4, EBENE_WELT)
	return get_world_3d().direct_space_state.intersect_ray(frage).is_empty()


## Krach, Feuer oder eine Schlägerei in der Nähe, siehe Ablenkung
func lenke_ab(ort: Vector3, umkreis: float, dauer: float) -> void:
	if liegt or ist_boss or weit(global_position, ort) > umkreis:
		return
	abgelenkt = maxf(abgelenkt, dauer)
	abgelenkt_ort = ort


func erschrickt_vor_feuer(_ort: Vector3) -> void:
	pass


func hoert_ruelpser(_ort: Vector3) -> void:
	pass


func _liege(delta: float) -> void:
	if not tot:
		_stoehne(delta)
	if steckt_in:
		liege_zeit -= delta
		if liege_zeit <= 0.0:
			steckt_in.gib_frei()
		return
	if tot or bleibt_liegen:
		return
	liege_zeit -= delta
	if liege_zeit <= 0.0 and not steht_auf:
		steht_auf = true
		if figur:
			figur.stehe_auf()
	if steht_auf and liege_zeit < -Werte.zahl("kampf", "ko.aufstehen"):
		liegt = false
		steht_auf = false
		_aufgestanden()
		if ausgezogen and figur and Entkleidung.geht(figur):
			_schaeme_dich()


## Alle paar Sekunden ein Laut vom Boden, höchstens drei Figuren zugleich. Zufall nur fürs Ohr.
func _stoehne(delta: float) -> void:
	_stoehnt_in -= delta
	if _stoehnt_in > 0.0:
		return
	if _stoehnt_in > -1.0:
		var jetzt := Engine.get_physics_frames()
		_stoehnende = _stoehnende.filter(func(bis: int) -> bool: return bis > jetzt)
		if _stoehnende.size() < STOEHNEN:
			_stoehnende.append(jetzt + 2 * Engine.physics_ticks_per_second)
			Ton.stimme(self, "stoehnen")
	_stoehnt_in = randf_range(6.0, 10.0)


## Eigenes Verhalten in jedem Schritt, nur solange die Figur handeln kann
func _verhalten(_delta: float) -> void:
	pass


## Laufenden Angriff oder Handlung beenden
func _abbrechen() -> void:
	pass


func _bei_treffer(_t: Treffer) -> void:
	pass


func _darf_fallen(_t: Treffer) -> bool:
	return true


func _bei_fall(_t: Treffer) -> void:
	pass


func _aufgestanden() -> void:
	collision_layer = EBENE_FIGUREN
	leben = leben_max * 0.3


## Reaktionen auf Fistus
func beklaut(_was: String) -> void:
	pass


func beleidigt() -> void:
	pass


func angepinkelt() -> void:
	pass


## Benutzen mit E, siehe Benutzbar. Leer heißt: gerade nicht benutzbar. Jeder Liegende lässt sich einmal durchsuchen.
func hinweis(_fistus: Node3D) -> String:
	return Texte.text("wort.durchsuchen") if liegt and not (durchsucht or fliegt or steht_auf or geht_ab or steckt_in or has_node("Ausziehen")) else ""


func benutze(f: Node3D) -> void:
	if liegt:
		f.haende.wuehle(Werte.zahl("welt", "klauen.durchsuchen"), _durchsuche.bind(f), "aufheben_boden", 0.0)


## Angezogen und bewusstlos: Halten zieht ihn aus. Leer heißt, es gibt nichts auszuziehen. Bosse und Entkleidung.NIE behalten alles an.
func hinweis_halten() -> String:
	return Texte.text("wort.ausziehen") if liegt and Entkleidung.geht(figur) and not (ist_boss or ausgezogen or fliegt or steht_auf or geht_ab or steckt_in) else ""


## Fistus zerrt ihm alles bis auf die Unterwäsche vom Leib, der Ablauf steht in ausziehen.gd.
func zieh_aus() -> void:
	if ausgezogen or not liegt or ist_boss or not Entkleidung.geht(figur):
		return
	ausgezogen = true
	Ton.spiele("ausziehen", global_position, "koerper")
	Ereignisse.schandtat.emit("ausziehen", global_position, self)
	_gib_kleidung_her()
	if Spiel.zone and Spiel.zone.krawatte:
		Spiel.zone.krawatte.erledigt("liegt")
	if Spiel.fistus:
		Spiel.fistus.sagt(Texte.zufall("fistus.ausziehen"))
	add_child(Ausziehen.neu(self, Spiel.fistus))


## Er steht auf, sieht an sich herunter und hält sich die Arme vor.
func _schaeme_dich() -> void:
	schaemt_sich = 0.001
	_gangart_vorher = figur.gangart
	figur.gangart = ""
	stehe()
	sagt(Texte.zufall("ausgezogen.wach"))


## Erst der Schreck, dann nichts wie weg. Wer ohnehin heimgeht, rennt bis zum Ausgang, die anderen aus Fistus' Blick.
func _renne_bedeckt(delta: float) -> void:
	schaemt_sich += delta
	figur.halte_oben("frieren", "arme")
	if schaemt_sich < SCHRECK:
		stehe()
		if Spiel.fistus:
			schaue_zu(Spiel.fistus.global_position, delta)
		return
	var tempo_ := Werte.zahl("figuren", "tempo.fliehen")
	if self is Gast and (self as Gast).tut == Gast.Tut.GEHT:
		if laufe_zu(Spiel.zone.ausgang, tempo_) or weit(global_position, Spiel.zone.ausgang) < 0.9:
			(self as Gast)._verschwinde()
		return
	if schaemt_sich < SCHRECK + RENNT and Spiel.fistus:
		var fort := global_position - Spiel.fistus.global_position
		fort.y = 0.0
		laufe_zu(global_position + (fort.normalized() if fort.length() > 0.1 else Vector3.BACK) * 5.0, tempo_)
		return
	schaemt_sich = 0.0
	stehe()
	figur.halte_oben("")
	figur.gangart = _gangart_vorher


## Hängt ihm an, was er trägt
func ziehe_kleidung_an() -> void:
	for teil in kleider:
		Aussehen.trage(figur, teil)


## Auffälliges zieht Fistus gleich selbst an, sein altes Teil fällt herunter.
func _gib_kleidung_her() -> void:
	if kleider.is_empty() or Spiel.fistus == null:
		return
	for teil in kleider:
		Aussehen.nimm_ab(figur, teil)
		var alt := Aussehen.ziehe_an(teil)
		Spiel.stand.zaehle("klamotten")
		if not alt.is_empty() and alt != teil:
			Spiel.zone.add_child(Hosenflug.teil(alt, Spiel.fistus))
	kleider.clear()
	Aussehen.wende_an(Spiel.fistus.figur, -1, Spiel.stand.kleidung, true)


func _durchsuche(f: Node3D) -> void:
	if durchsucht:
		return
	durchsucht = true
	var fund := _fund()
	f.haende.melde_diebstahl(global_position)
	if fund == null:
		f.sagt(Texte.text("fistus.nichts"))
	else:
		f.haende.nimm(fund)


## Was er in der Hand hatte, sonst nach den Anteilen in welt.cfg
func _fund() -> Sache:
	if sache:
		return sache
	var w := Spiel.zufall.randf() * 100.0
	var bier := Werte.zahl("welt", "beute.bier")
	var leer := bier + Werte.zahl("welt", "beute.leer")
	if w < bier:
		return Sache.neu("flasche_gruen")
	if w < leer:
		return Sache.neu("flasche_braun", false)
	if w < leer + Werte.zahl("welt", "beute.droge"):
		return Sache.neu("joint" if Spiel.stand.zone == 1 else ["joint", "tuetchen", "pille", "pilz"][Spiel.zufall.randi() % 4])
	return null


## Wo der Hosenbund liegt
func huefte() -> Vector3:
	if figur == null:
		return griffpunkt()
	return (figur.skelett.global_transform * figur.skelett.get_bone_global_pose(figur.skelett.find_bone("Hips"))).origin


## Punkt, auf den man schauen muss
func griffpunkt() -> Vector3:
	return global_position + Vector3.UP * (0.3 if liegt else 1.2)
