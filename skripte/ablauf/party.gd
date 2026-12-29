class_name Party
extends Node
## Schlussparty (L-ENDE-01), 60 s: Fistus darf noch alles, nur sieht man ihn dabei von außen. Gehen, trinken, essen, rauchen,
## schlagen, treten, werfen, pinkeln, beleidigen, und mit der Ausweichen-Taste tanzt er. Nichts tut mehr weh, nichts zählt mehr.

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

var rest := 0.0
var tanzt := false
var karaoke: Karaoke
var _kamera: Camera3D
var _dreh := 0.0
var _hoch := HOCH
var _ruhig := 0.0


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
	_stelle_kamera()
	var c := CanvasLayer.new()
	c.layer = 3
	add_child(c)
	karaoke = Karaoke.new()
	c.add_child(karaoke)
	karaoke.gegroelt.connect(_groele)
	Ton.musik("cancan_schleife")


func _exit_tree() -> void:
	if is_instance_valid(Spiel.fistus):
		Spiel.fistus.umleitung = Callable()
		Spiel.fistus.gehalten = false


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
	var f := Spiel.fistus
	if tanzt or not f.kann_steuern():
		_dreh += waagerecht
		_ruhig = 0.0
	else:
		f.rotation.y += waagerecht
	_hoch = clampf(_hoch - senkrecht, 0.05, 1.1)
	f.neigung = clampf(HOCH - _hoch, -0.7, 0.3)


func _groele(silbe: String) -> void:
	Ton.rede(Spiel.fistus, silbe)
	if karaoke.zahl % 4 == 0:
		Ton.spiele("menge_groelen", null, "stimmen", "Stimmen")


func _physics_process(delta: float) -> void:
	rest -= delta
	if rest <= 0.0:
		set_physics_process(false)
		Spiel.merke_gesehen(KENNUNG)
		vorbei.emit()
		return
	var f := Spiel.fistus
	_lass_es_gut_sein()
	if not f.unfug.strahlt:
		Spiel.koerper.drang = minf(Spiel.koerper.drang + delta * 6.0, maxf(DRANG, Spiel.koerper.drang))
	var vorher := tanzt
	tanzt = Input.is_action_pressed("ausweichen") and (tanzt or f.kann_steuern())
	if tanzt != vorher:
		f.gehalten = tanzt
		if tanzt:
			f.brich_ab()
			f.figur.halte_oben("")
		else:
			f.figur.halte_oben("faeuste_hoch")
	if tanzt:
		f.figur.halte("cancan")


func _process(delta: float) -> void:
	if not tanzt:
		_ruhig += delta
		# Wer nach dem Tanzen losläuft, hat die Kamera wieder hinter sich
		if absf(_dreh) > 0.001 and _ruhig > 0.2:
			_dreh = wrapf(_dreh, -PI, PI) * exp(-delta * ZURUECK * 3.0)
	_stelle_kamera()


func _stelle_kamera() -> void:
	var ziel := Spiel.fistus.sicht.global_position + Vector3.UP * 1.3
	var weg := Vector3(0, sin(_hoch), cos(_hoch)).rotated(Vector3.UP, Spiel.fistus.rotation.y + _dreh) * HINTER
	# In den niedrigen Räumen hinge sie sonst zwischen den Deckenplatten
	var hier := Vector2(ziel.x, ziel.z)
	if ziel.y < 3.0 and (ClubAnbauten.KLOS.has_point(hier) or ClubAnbauten.SPIEL.has_point(hier)):
		weg.y = minf(weg.y, 0.7)
	# Auf den Klos ist keine Armlänge Platz: Vor einer Wand rückt die Kamera heran
	var frage := PhysicsRayQueryParameters3D.create(ziel, ziel + weg * 1.08, Kaempfer.EBENE_WELT, [Spiel.fistus.get_rid()])
	var stoss := Spiel.fistus.get_world_3d().direct_space_state.intersect_ray(frage)
	if not stoss.is_empty():
		weg = weg.normalized() * maxf(ziel.distance_to(stoss.position) - 0.3, 0.6)
	_kamera.look_at_from_position(ziel + weg, ziel)
