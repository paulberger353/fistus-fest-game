class_name Abgang
extends Node
## Bringt einen gepackten oder benommenen Gegner an einem Abgangsort unter: ausheben, fliegen, einschlagen, fertig.
## Gerechnet wird in echten Sekunden. setze(zeit) bestimmt alles aus der Zeit, beende() darf jederzeit und mehrfach kommen.

const DATEI := "abgang"

var fistus: Fistus
## Was gerade ginge: ort und opfer, leer heißt nichts. Für Tafel und Leiste.
var angebot := {}
## So oft kam dieselbe Art hintereinander
var _wieder := 0
var _letzte := ""

var _ort: Abgangsort
var _opfer: Kaempfer
var _zeit := -1.0
var _geprallt := false
var _von := Transform3D.IDENTITY
var _oben := Transform3D.IDENTITY
var _danach := Transform3D.IDENTITY
var _blick_von := Vector2.ZERO
var _blick_zu := Vector2.ZERO
var _such := 0.0
## Udo sitzt fest: So lange noch
var _udo: Kaempfer
var _udo_ort: Abgangsort
var _udo_rest := 0.0


static func wert(name_: String) -> float:
	return Werte.zahl(DATEI, "abgang." + name_)


static func dauer() -> float:
	return minf(wert("heben") + wert("flug") + wert("aufprall") + wert("nachhall"), wert("hoechstens"))


func laeuft() -> bool:
	return _zeit >= 0.0


## Solange kann Fistus nichts anderes tun
func sperrt() -> bool:
	return laeuft() and _zeit < wert("heben") + wert("flug") + wert("aufprall")


## Er hält ihn noch in den Händen
func haelt() -> bool:
	return laeuft() and _zeit < wert("heben")


func opfer() -> Kaempfer:
	return _opfer


# --- Was geht -------------------------------------------------------------

func _darf() -> bool:
	return not laeuft() and fistus.is_inside_tree() and fistus.ist_frei() and not _gestoert() and not fistus.umleitung.is_valid()


## Etwas Stärkeres hat Fistus erwischt
func _gestoert() -> bool:
	return Spiel.szene != null or fistus.in_pruefung or fistus.gehalten or fistus.boden_zeit > 0.0 or fistus.krampf_zeit > 0.0 \
		or fistus.raserei_zeit > 0.0 or fistus.wehrlos_zeit > 0.0 or fistus.koerper.leben <= 0.0 or fistus.rausch.kotzt()


## Wen und wohin? Gepackt gewinnt der Ort immer, sonst nur, wenn er näher an der Bildmitte liegt als das, was man sonst benutzen könnte.
func finde() -> Dictionary:
	if not _darf():
		return {}
	var wer := fistus.angriffe.gepackter
	var getragen := is_instance_valid(wer)
	if not getragen:
		wer = _benommener()
	if wer == null:
		return {}
	var bester: Abgangsort = null
	var guete := INF
	for o: Abgangsort in get_tree().get_nodes_in_group("abgangsorte"):
		var w := _winkel_zu(o)
		if w < guete and nimmt(o, wer) and o.sichtbar_von(fistus):
			guete = w
			bester = o
	if bester == null:
		return {}
	var z := fistus.haende.ziel
	if not getragen and is_instance_valid(z) and fistus.blick().angle_to(z.griffpunkt() - fistus.augen()) < fistus.blick().angle_to(bester.blickpunkt(fistus.global_position) - fistus.augen()):
		return {}
	return {"ort": bester, "opfer": wer}


## Winkel zur Bildmitte in Grad, unendlich heißt zu weit weg oder nicht davor
func _winkel_zu(o: Abgangsort) -> float:
	var von := fistus.global_position
	var weg := (o.stelle(von) - von).slide(Vector3.UP)
	if weg.length() > wert("reichweite") + float(Abgangsort.ARTEN[o.art].vorn) * 0.5 or absf(o.global_position.y - von.y) > 1.0 or not o.steht_davor(von):
		return INF
	var w := rad_to_deg(fistus.vorn().angle_to(weg)) if weg.length() > 0.1 else 0.0
	return w if w <= wert("winkel") else INF


func nimmt(o: Abgangsort, wer: Kaempfer) -> bool:
	if not o.frei():
		return false
	if wer is Boss:
		return o.art in ["eiswanne", "trommel"] and o.war_drin != wer
	return true


static func packbar(k: Kaempfer) -> bool:
	return not (k.nicht_packbar or k.unverwundbar or k.fliegt or k.liegt or k.gepackt) and k.is_visible_in_tree()


## Udo nach einem Konter, aber nie mitten in Phasenwechsel oder Trip
static func schubsbar(k: Kaempfer) -> bool:
	var b := k as Ingo
	return b != null and b.gekontert_zeit > 0.0 and b.phase < 3 and b.trip == null and b.wechsel_zeit <= 0.0 and not (b.liegt or b.unverwundbar or b.fliegt or b.gepackt)


func _benommener() -> Kaempfer:
	var bester: Kaempfer = null
	var nah := wert("reichweite_benommen")
	for k: Kaempfer in get_tree().get_nodes_in_group("figuren"):
		var weg := k.global_position - fistus.global_position
		if absf(weg.y) > 1.0 or Vector2(weg.x, weg.z).length() > nah or not k.benommen() or not (packbar(k) or schubsbar(k)):
			continue
		if rad_to_deg(fistus.vorn().angle_to(Vector3(weg.x, 0, weg.z))) <= wert("winkel"):
			nah = Vector2(weg.x, weg.z).length()
			bester = k
	return bester


func _physics_process(delta: float) -> void:
	_such -= delta
	if _such <= 0.0:
		_such = 0.1
		angebot = finde()
		if not angebot.is_empty() and Spiel.zone and Spiel.zone.krawatte:
			Spiel.zone.krawatte.hinweis("abgang")
		_schimmere()


## Freie Orte leuchten, solange er jemanden trägt
func _schimmere() -> void:
	var traegt := fistus.angriffe.gepackter != null and not laeuft()
	for o: Abgangsort in get_tree().get_nodes_in_group("abgangsorte"):
		o.schimmere(traegt and o.frei() and o.global_position.distance_to(fistus.global_position) < wert("schimmer_weite"))


# --- Ablauf ---------------------------------------------------------------

## Benutzen gedrückt. Falsch heißt: Hier passt gerade niemand hinein.
func versuche() -> bool:
	var was := finde()
	if was.is_empty():
		return false
	starte(was.ort, was.opfer)
	return true


func starte(ort: Abgangsort, wer: Kaempfer) -> void:
	_ort = ort
	_opfer = wer
	_geprallt = false
	_zeit = 0.0
	angebot = {}
	if fistus.angriffe.gepackter == wer:
		fistus.angriffe.gib_ab()
	else:
		fistus.haende.lege_ab()
		wer.werde_gepackt()
	wer.geht_ab = true
	Spiel.kampf.laesst_ab(wer)
	_von = wer.global_transform.orthonormalized()
	ort.beginne(wer, fistus.global_position)
	# Quer vor der Brust, der Kopf zeigt zum freien Arm
	var hin := (ort.stelle(fistus.global_position) - fistus.global_position).slide(Vector3.UP)
	hin = hin.normalized() if hin.length() > 0.1 else fistus.vorn()
	var rechts := hin.cross(Vector3.UP)
	# Ist auf einer Seite eine Wand, hält er ihn weiter zur anderen
	var seite := clampf(0.0, minf(0.95 - _platz(-rechts), 0.95), maxf(_platz(rechts) - 0.95, -0.95))
	_oben = Abgangsbahn.gestreckt(fistus.global_position + hin * 0.8 + Vector3.UP * 1.3 + rechts * (0.85 + seite), -rechts, Vector3.DOWN)
	_blick_von = Vector2(fistus.rotation.y, fistus.neigung)
	# Knapp unter seine Mitte am Ziel, sonst verschwände er hinter dem Porträt
	var weg := ort.stelle(fistus.global_position) - fistus.augen()
	weg.y = (ort.am_ziel() * Abgangsbahn.MITTE).y - 0.25 - fistus.augen().y
	_blick_zu = Vector2(_blick_von.x + wrapf(atan2(-hin.x, -hin.z) - _blick_von.x, -PI, PI), atan2(weg.y, Vector2(weg.x, weg.z).length()))
	if wer.figur:
		wer.figur.loese()
		wer.figur.spiele(ort.pose())
	fistus.velocity = Vector3.ZERO
	fistus.figur.spiele("schwinger", wert("heben") + 0.3, "oben")
	Ton.spiele("nehmen", fistus.global_position)
	setze(0.0)


func _platz(hin: Vector3) -> float:
	var von := fistus.global_position + Vector3.UP * 1.2
	var da := fistus.get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(von, von + hin * 1.9, Kaempfer.EBENE_WELT, [fistus.get_rid()]))
	return 1.9 if da.is_empty() else von.distance_to(da.position)


func _process(_delta: float) -> void:
	_halte_udo()
	if not laeuft():
		return
	if not is_instance_valid(_opfer) or not is_instance_valid(_ort) or _opfer.is_queued_for_deletion() or not _geprallt and _gestoert():
		beende()
		return
	setze(_zeit + Spiel.echt)


## Alles zu diesem Zeitpunkt. Schläft das Bild lange, wird nichts übersprungen.
func setze(zeit: float) -> void:
	_zeit = zeit
	var heben := wert("heben")
	var flug := wert("flug")
	if sperrt():
		fistus.schutz_zeit = maxf(fistus.schutz_zeit, 0.1)
		var t := smoothstep(0.0, 1.0, clampf(zeit / heben, 0.0, 1.0))
		if t < 1.0:
			fistus.rotation.y = lerpf(_blick_von.x, _blick_zu.x, t)
		fistus.neigung = lerpf(_blick_von.y, _blick_zu.y, t)
	if zeit < heben:
		_lege(Abgangsbahn.hinein(_von, _oben, zeit / heben, 0.0, _oben.basis))
		return
	if zeit < heben + flug:
		Spiel.verlangsame(heben + flug - zeit, wert("zeitlupe"))
		_lege(_ort.im_flug(_oben, (zeit - heben) / flug))
		_schau_nach((zeit - heben) / flug)
		_erschrick(0.9, _opfer.mitte())
		return
	if not _geprallt:
		# Hängt das Bild, liegt zeit schon hinter dem Bildstopp. Was der Treffer auslöst, soll Fistus trotzdem beschäftigt finden.
		_zeit = heben + flug
		_pralle()
		if not laeuft():
			return
		_zeit = zeit
	var rest := zeit - heben - flug - wert("aufprall")
	if rest < 0.0:
		# Im Bildstopp zittert alles
		var l := _ort.am_ziel()
		_lege(l.translated(Vector3(sin(zeit * 90.0), 0, cos(zeit * 77.0)) * 0.012))
	elif not _bleibt():
		_lege(Abgangsbahn.hinein(_ort.am_ziel(), _danach, rest / wert("nachhall"), 0.12, _danach.basis))
	if zeit >= dauer():
		beende()


## Der Kopf geht ein Stück mit, sonst rutschte das Opfer an der Theke aus dem Bild
func _schau_nach(anteil: float) -> void:
	var hin := _opfer.global_transform * Abgangsbahn.MITTE - fistus.global_position
	var mehr := wrapf(atan2(-hin.x, -hin.z) - _blick_zu.x, -PI, PI)
	fistus.rotation.y = _blick_zu.x + mehr * 0.6 * smoothstep(0.0, 0.5, anteil)


func _lege(l: Transform3D) -> void:
	_opfer.global_transform = l


func _bleibt() -> bool:
	return _ort.steckt() or _opfer is Boss


func _pralle() -> void:
	_geprallt = true
	_lege(_ort.am_ziel())
	_ort.pralle()
	_danach = _ort.liegend()
	Ereignisse.wucht.emit(wert("aufprall"), Werte.zahl("kampf", "wucht.wackeln_schwer"))
	# Die Zeitlupe lag davor, nach dem Einschlag geht es sofort normal weiter
	Spiel.verlangsame(0.0, 1.0)
	fistus.schutz_zeit = maxf(fistus.schutz_zeit, wert("schutz"))
	if _opfer is Boss:
		_triff_udo()
	else:
		_hau_um()
	_erschrick(wert("schreck_weite"), _ort.am_ziel().origin)
	_zaehle()


## Immer K. o., nie tot. Der Treffer löst aus, was ein Schlag auch auslöst, etwa Ärger mit seinen Leuten.
func _hau_um() -> void:
	var t := Treffer.neu(fistus, "abgang", _opfer.leben_max * 10.0)
	t.richtung = fistus.vorn()
	var nur_ko := _opfer.nur_ko
	_opfer.nur_ko = true
	_opfer.nimm_treffer(t)
	if not _opfer.liegt:
		_opfer.falle(t)
	_opfer.nur_ko = nur_ko
	_opfer.gepackt = false


## Er taucht kurz unter, verliert aber nie eine ganze Phase daran
func _triff_udo() -> void:
	var b := _opfer as Boss
	var kerbe: float = b.kerben[b.phase - 1] if b.phase <= b.kerben.size() else 0.0
	var darf := minf(wert("udo_schaden"), b.leben - kerbe - 1.0)
	var t := Treffer.neu(fistus, "abgang", 0.0)
	t.richtung = fistus.vorn()
	t.schaden = maxf(darf, 0.0) / maxf(b._schadensfaktor(t), 0.01)
	b.nimm_treffer(t)
	b.unverwundbar = true
	_ort.war_drin = b
	_udo = b
	_udo_ort = _ort
	_udo_rest = wert("udo_dauer")


func _halte_udo() -> void:
	if _udo == null or laeuft() and not _geprallt:
		return
	_udo_rest -= Spiel.echt
	if _udo_rest <= 0.0 or not is_instance_valid(_udo) or not is_instance_valid(_udo_ort):
		_lass_udo()


func _lass_udo() -> void:
	var b := _udo
	_udo = null
	if not is_instance_valid(b) or not b.is_inside_tree():
		return
	b.unverwundbar = false
	if is_instance_valid(_udo_ort):
		_stelle_hin(b, _udo_ort)
		_udo_ort._vergiss()
	b.sagt(Texte.zufall("ingo.abgang"))


func _zaehle() -> void:
	var art := _ort.art
	_wieder = _wieder + 1 if art == _letzte else 1
	_letzte = art
	if _wieder > 2:
		Spiel.wertung.abwertung = Werte.zahl("punkte", "kombi.gleiche_%d" % mini(_wieder, 5))
	var neu: bool = Spiel.stand.merke(Spiel.stand.dauerhaft.abgaenge, art)
	Ereignisse.schandtat.emit("abgang_neu" if neu else "abgang", _ort.global_position, _opfer)
	Ereignisse.abgang.emit(art, _opfer, _ort.global_position)
	if Spiel.zone and Spiel.zone.krawatte:
		Spiel.zone.krawatte.erledigt("abgang")
	var satz := "fistus.popcorn" if art == "popcorn" else "fistus.abgang_" + art
	if Texte.gibt_es(satz) and (neu or Spiel.zufall.randf() < wert("spruch_chance")):
		fistus.sagt(Texte.zufall(satz))


## Wer daneben steht oder im Weg war, zuckt zusammen. Bosse nicht.
func _erschrick(weite: float, wo: Vector3) -> void:
	for k: Kaempfer in get_tree().get_nodes_in_group("figuren"):
		if k == _opfer or k.ist_boss or k.liegt or k.gepackt or k.taumel_zeit > 0.0 or not k is Gegner:
			continue
		if Kaempfer.weit(k.global_position, wo) < weite and absf(k.global_position.y - fistus.global_position.y) < 1.0 and ((k as Gegner).wuetend or weite < wert("schreck_weite")):
			k.taumle(wert("schreck_dauer"))


## Fertig oder abgebrochen: Vor dem Einschlag ist nichts passiert, danach gilt alles.
func beende() -> void:
	if not laeuft():
		return
	# Beim Zonenwechsel sind Ort und Opfer schon nicht mehr im Baum, dann gibt es nichts mehr hinzustellen
	var o := _ort if is_instance_valid(_ort) and _ort.is_inside_tree() else null
	var k := _opfer if is_instance_valid(_opfer) and _opfer.is_inside_tree() and not _opfer.is_queued_for_deletion() else null
	_zeit = -1.0
	_ort = null
	_opfer = null
	if k:
		k.geht_ab = false
	if not _geprallt:
		Spiel.verlangsame(0.0, 1.0)
		if k and o:
			_stelle_hin(k, o)
		if o:
			o.brich_ab()
		return
	if k == null or o == null:
		if o:
			o.fertig()
		return
	if o.steckt() or k is Boss:
		if k is Boss and _udo == null:
			return
		o.halte_fest()
		return
	k.global_transform = _danach
	if k.figur:
		k.figur.lege_hin()
	Ton.spiele("koerper_faellt", k.global_position, "koerper")
	o.fertig()


func _stelle_hin(k: Kaempfer, o: Abgangsort) -> void:
	var p := o.raus()
	var zu := fistus.global_position - p
	k.global_transform = Abgangsbahn.aufrecht(p, zu if Vector2(zu.x, zu.z).length() > 0.1 else Vector3.BACK)
	if k.figur:
		k.figur.loese()
	k.werde_losgelassen(p)


func _notification(was: int) -> void:
	# Eine Szene hält den Baum an: Dann ist der Abgang vorbei. Im Pausenmenü steht er nur still.
	if was == NOTIFICATION_PAUSED and Spiel.szene != null:
		beende()
		if _udo:
			_lass_udo()
	elif was == NOTIFICATION_EXIT_TREE:
		Spiel.verlangsame(0.0, 1.0)
		beende()
