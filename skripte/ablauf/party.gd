class_name Party
extends Node
## Schlussparty (L-ENDE-01), 30 s: Fistus darf noch alles, nur sieht man ihn dabei von außen, beim Tanzen auch von vorn und nah.
## Gehen, trinken, essen, rauchen, schlagen, treten, werfen, pinkeln, beleidigen, und mit der Ausweichen-Taste tanzt er.
## Danach fährt die Kamera in seinen Kopf, und das freie Spiel beginnt. Was hier anders ist, geht beim Verlassen immer zurück.

signal vorbei

const KENNUNG := "party"
const HINTER := 4.0
## Höhenwinkel der Kamera bei geradem Blick, dazu kommt seine Blickneigung
const HOCH := 0.35
## So schnell schwenkt die Kamera nach dem Tanzen hinter ihn zurück, je Sekunde
const ZURUECK := 1.6
## Damit er immer mal wieder kann, aber nie muss
const DRANG := 60.0
const SCHUTZ := 999.0
## Am Anfang tanzt er von selbst, bis eine Taste kommt, höchstens so lange
const VORTANZ := 6.0
## Beim Tanzen wechselt die Kamera: [Sekunden, Winkel um ihn, Höhenwinkel, Abstand, Blick über den Füßen, Schwenk je Sekunde]
const BLICKE := [[3.2, PI + 0.35, 0.02, 2.5, 1.25, 0.22], [2.6, PI - 0.3, 0.12, 1.35, 1.62, -0.12], [3.0, PI * 0.55, 0.0, 3.0, 1.15, 0.5], [2.4, PI + 0.1, 0.5, 2.3, 1.3, 0.3], [3.0, 0.4, 0.5, 4.4, 1.2, -0.35]]
## Wer die Maus bewegt, sieht so lange selbst hin
const SELBST := 2.5
## Fahrt in seinen Kopf in Sekunden, davon zuerst hinter ihn
const FAHRT := 2.0
const HERUM := 0.8
## Näher dran stört sein eigener Kopf
const IM_KOPF := 0.42

var rest := 0.0
var tanzt := false
var karaoke: Karaoke
## Sekunden seit Beginn der Fahrt in den Kopf, davor −1
var fahrt := -1.0
var _kamera: Camera3D
var _dreh := 0.0
var _hoch := HOCH
var _ruhig := 0.0
var _seit := 0.0
var _von_selbst := true
var _selbst := 0.0
## 0 hinter ihm, 1 im Tanzbild
var _bild := 0.0
var _bild_nr := 0
var _bild_zeit := 0.0
var _von: Transform3D
var _von_fov := 62.0
var _zurueckgesetzt := false
var _kappen: Hilfen.Tastenliste
var _blende: CanvasLayer


func _ready() -> void:
	rest = Werte.zahl("szenen", "dauer.party")
	var f := Spiel.fistus
	f.brich_ab()
	f.angriffe.lass_los()
	# Was vom Kampf übrig ist, lähmt ihn hier nicht mehr
	for n: String in ["boden_zeit", "taumel_zeit", "krampf_zeit", "wehrlos_zeit"]:
		f.set(n, 0.0)
	f.umleitung = _drehe
	f.figur.ohne_kopf(false)
	Aussehen.haenge_an_kopf(f.figur, "partyhut")
	f.ich.active = false
	var krawatte: Node = Spiel.zone.krawatte
	krawatte.set_physics_process(false)
	krawatte.set_process(false)
	Spiel.wertung.ruht = true
	Spiel.zone.anzeige.feiere()
	_lass_es_gut_sein()
	_kamera = Camera3D.new()
	_kamera.fov = 62.0
	_kamera.cull_mask = Aussehen.AUSSEN
	Spiel.zone.add_child(_kamera)
	_kamera.make_current()
	_bild = 1.0
	_stelle_kamera(0.0)
	_blende = CanvasLayer.new()
	_blende.layer = 3
	add_child(_blende)
	karaoke = Karaoke.new()
	_blende.add_child(karaoke)
	karaoke.gegroelt.connect(_groele)
	_kappen = Hilfen.Tastenliste.new()
	_kappen.unterlegt = true
	_kappen.quer = true
	_kappen.gross = 28
	_blende.add_child(_kappen)
	Ton.musik("cancan_schleife")


func _exit_tree() -> void:
	setze_zurueck()


## Alles wieder wie im Spiel. Läuft am Ende der Fahrt und ebenso bei Aufgeben, Laden oder Beenden mittendrin.
func setze_zurueck() -> void:
	if _zurueckgesetzt:
		return
	_zurueckgesetzt = true
	if is_instance_valid(_kamera):
		_kamera.queue_free()
	Spiel.koerper.steht_still = false
	if Spiel.wertung:
		Spiel.wertung.ruht = false
	var f := Spiel.fistus
	if is_instance_valid(f) and f.is_inside_tree():
		f.umleitung = Callable()
		f.gehalten = false
		f.brich_ab()
		f.schutz_zeit = minf(f.schutz_zeit, 2.0)
		f.ausweich_pause = 0.0
		f.neigung = 0.0
		Aussehen.nimm_ab(f.figur, "partyhut")
		f.figur.ohne_kopf(true)
		f.figur.loese()
		f.figur.halte_oben("faeuste_hoch")
		f.ich.active = true
		f.kamera.make_current()
	var z := Spiel.zone
	if is_instance_valid(z) and z.is_inside_tree() and z.anzeige:
		z.anzeige.feiere_nicht_mehr()
		z.krawatte.set_physics_process(true)
		z.krawatte.set_process(true)


## Kein Schaden, kein Entzug, kein Ausraster, kein Zwang
func _lass_es_gut_sein() -> void:
	var k := Spiel.koerper
	k.steht_still = true
	k.wut = 0.0
	k.drang = minf(k.drang, 90.0)
	Spiel.fistus.schutz_zeit = SCHUTZ
	# Die Taste tanzt, sie weicht nicht aus
	Spiel.fistus.ausweich_pause = 1.0


## Beim Tanzen dreht sich nur der Blick um ihn herum, sonst dreht er sich mit
func _drehe(waagerecht: float, senkrecht: float) -> void:
	if fahrt >= 0.0:
		return
	var f := Spiel.fistus
	if absf(waagerecht) + absf(senkrecht) > 0.004:
		_selbst = SELBST
	if tanzt or not f.kann_steuern():
		_dreh += waagerecht
		_ruhig = 0.0
	else:
		f.rotation.y += waagerecht
	_hoch = clampf(_hoch - senkrecht, 0.05, 1.1)
	f.neigung = clampf(HOCH - _hoch, -0.7, 0.3)


func _groele(silbe: String) -> void:
	if fahrt >= 0.0:
		return
	Ton.rede(Spiel.fistus, silbe)
	if karaoke.zahl % 4 == 0:
		Ton.spiele("menge_groelen", null, "stimmen", "Stimmen")


func _will_etwas() -> bool:
	for a: String in ["vor", "zurueck", "links", "rechts", "schlagen", "treten", "benutzen", "konsumieren", "werfen", "pinkeln", "beleidigen", "ausweichen"]:
		if Input.is_action_pressed(a):
			return true
	return false


func _physics_process(delta: float) -> void:
	if fahrt >= 0.0:
		_fahre(delta)
		return
	rest -= delta
	_seit += delta
	if rest <= 0.0:
		_beginne_fahrt()
		return
	var f := Spiel.fistus
	_lass_es_gut_sein()
	if not f.unfug.strahlt:
		Spiel.koerper.drang = minf(Spiel.koerper.drang + delta * 6.0, maxf(DRANG, Spiel.koerper.drang))
	if _von_selbst and (_seit > VORTANZ or _seit > 0.5 and _will_etwas()):
		_von_selbst = false
	_tanze((_von_selbst or Input.is_action_pressed("ausweichen")) and (tanzt or f.kann_steuern()))


func _tanze(ja: bool) -> void:
	var f := Spiel.fistus
	if ja != tanzt:
		tanzt = ja
		f.gehalten = ja
		if ja:
			f.brich_ab()
			f.figur.halte_oben("")
		else:
			f.figur.halte_oben("faeuste_hoch")
	if tanzt:
		f.figur.halte("cancan")


func _process(delta: float) -> void:
	if fahrt >= 0.0 or _zurueckgesetzt:
		return
	_selbst -= delta
	if not tanzt:
		_ruhig += delta
		# Wer nach dem Tanzen losläuft, hat die Kamera wieder hinter sich
		if absf(_dreh) > 0.001 and _ruhig > 0.2:
			_dreh = wrapf(_dreh, -PI, PI) * exp(-delta * ZURUECK * 3.0)
	_stelle_kamera(delta)
	_kappen.zeige([[["ausweichen"], Texte.text("party.tanzen"), Flaechen.GELB], [["vor", "links", "zurueck", "rechts"], Texte.text("steuerung.bewegen"), Flaechen.HELL],
		[["schlagen"], Texte.text("party.hauen"), Flaechen.HELL], [["beleidigen"], Texte.text("party.poebeln"), Flaechen.HELL]] if Spiel.szene == null else [])
	var bild := get_viewport().get_visible_rect().size
	_kappen.position = Vector2((bild.x - _kappen.size.x) / 2.0, bild.y - _kappen.size.y - 36.0).round()


## Beim Tanzen von vorn, von der Seite und ganz nah, sonst hinter ihm. Wer die Maus bewegt, entscheidet selbst.
func _stelle_kamera(delta: float) -> void:
	var soll := 1.0 if tanzt and _selbst <= 0.0 else 0.0
	_bild = move_toward(_bild, soll, delta * 2.2)
	if _bild > 0.0:
		_bild_zeit += delta
		if _bild_zeit > BLICKE[_bild_nr][0]:
			_bild_zeit = 0.0
			_bild_nr = (_bild_nr + 1) % BLICKE.size()
	var fuss: Vector3 = Spiel.fistus.sicht.global_position
	var frei := _ort(fuss + Vector3.UP * 1.3, _dreh, _hoch, HINTER)
	if _bild <= 0.0:
		_kamera.look_at_from_position(frei, fuss + Vector3.UP * 1.3)
		return
	var b: Array = BLICKE[_bild_nr]
	var auf: Vector3 = fuss + Vector3.UP * float(b[4])
	var tanz := _ort(auf, b[1] + b[5] * _bild_zeit, b[2], b[3])
	var s := smoothstep(0.0, 1.0, _bild)
	# Im Bogen um ihn herum, nicht durch ihn hindurch
	var mitte := fuss + Vector3.UP * 1.3
	var von := frei - mitte
	var nach := tanz - mitte
	var weg := von.slerp(nach, s) if von.angle_to(nach) < 3.1 and von.angle_to(nach) > 0.01 else von.lerp(nach, s)
	_kamera.look_at_from_position(mitte + weg, (fuss + Vector3.UP * 1.3).lerp(auf, s))


func _ort(ziel: Vector3, winkel: float, hoch: float, weit: float) -> Vector3:
	var weg := Vector3(0, sin(hoch), cos(hoch)).rotated(Vector3.UP, Spiel.fistus.rotation.y + winkel) * weit
	# In den niedrigen Räumen hinge sie sonst zwischen den Deckenplatten
	var hier := Vector2(ziel.x, ziel.z)
	if ziel.y < 3.0 and (ClubAnbauten.KLOS.has_point(hier) or ClubAnbauten.SPIEL.has_point(hier)):
		weg.y = minf(weg.y, 0.7)
	# Auf den Klos ist keine Armlänge Platz: Vor einer Wand rückt die Kamera heran
	var frage := PhysicsRayQueryParameters3D.create(ziel, ziel + weg * 1.08, Kaempfer.EBENE_WELT, [Spiel.fistus.get_rid()])
	var stoss := Spiel.fistus.get_world_3d().direct_space_state.intersect_ray(frage)
	if not stoss.is_empty():
		weg = weg.normalized() * maxf(ziel.distance_to(stoss.position) - 0.3, 0.6)
	return ziel + weg


# --- In seinen Kopf -------------------------------------------------------

func _beginne_fahrt() -> void:
	var f := Spiel.fistus
	fahrt = 0.0
	_tanze(false)
	f.brich_ab()
	f.gehalten = true
	f.velocity = Vector3.ZERO
	f.neigung = 0.0
	_von = _kamera.global_transform
	_von_fov = _kamera.fov
	Spiel.merke_gesehen(KENNUNG)
	karaoke.queue_free()
	_kappen.queue_free()
	Ton.musikfilter(900.0)


## Erst im Bogen hinter ihn, dann durch den Hinterkopf bis zwischen die Augen
func _fahre(delta: float) -> void:
	fahrt += delta
	_lass_es_gut_sein()
	var f := Spiel.fistus
	var ziel := f.kamera.global_transform.orthonormalized()
	var hinten := ziel.translated_local(Vector3(0, 0.35, 1.9))
	var kopf := ziel.origin
	if fahrt < HERUM:
		var s := smoothstep(0.0, 1.0, fahrt / HERUM)
		var a := _von.origin - kopf
		var b := hinten.origin - kopf
		var winkel := a.signed_angle_to(b, Vector3.UP)
		var weg := (a.rotated(Vector3.UP, winkel * s)).normalized() * lerpf(a.length(), b.length(), s)
		weg.y = lerpf(a.y, b.y, s)
		_kamera.look_at_from_position(kopf + weg, kopf - ziel.basis.z * 0.6 * s)
	else:
		var s := smoothstep(0.0, 1.0, (fahrt - HERUM) / (FAHRT - HERUM))
		_kamera.global_position = hinten.origin.lerp(kopf, s)
		var schaut := kopf - ziel.basis.z * lerpf(0.6, 6.0, s)
		if _kamera.global_position.distance_to(schaut) > 0.1:
			_kamera.look_at(schaut)
		_kamera.fov = lerpf(_von_fov, f.kamera.fov, s)
		if _kamera.global_position.distance_to(kopf) < IM_KOPF:
			f.figur.ohne_kopf(true)
			_kamera.cull_mask = Aussehen.INNEN
			_kamera.near = 0.03
	if fahrt >= FAHRT:
		set_physics_process(false)
		setze_zurueck()
		Ton.musikfilter(0.0)
		vorbei.emit()


## Aus dem Pausenmenü: sofort weiter
func ueberspringe() -> void:
	if fahrt < 0.0:
		rest = 0.0
