class_name Rauswurf
extends Node
## Zwei von der Security tragen Fistus zu den Klos. Wer schnell genug auf Ausweichen drückt, reißt sich los.
## Alles läuft im Spiel weiter, es ist keine Szene.

signal vorbei(im_klo: bool)

const SEITE := 0.7
## So hoch hängt der Körper, damit der Hals unter der Kamera liegt
const HOCH := 0.55
const HOCH_KOPFUEBER := 0.95
## Fistus' Füße, die Augen sind dann dicht über der Schüssel
const UEBER_DER_SCHUESSEL := Vector3(0, -0.75, 0.55)

var traeger: Array[Security] = []
var ziel := Vector3.ZERO
## Losreißen in Prozent
var balken := 0.0

var _weg := PackedVector3Array()
var _laenge := 0.0
var _zeit := 0.0
var _zu_zweit := false
var _im_klo := -1.0
var _gespuelt := false
var _fertig := false


func _ready() -> void:
	var f := Spiel.fistus
	f.brich_ab()
	f.angriffe.lass_los()
	f.gehalten = true
	traeger[0].halte_fest()
	Ton.spiele("taschengriff", f.global_position)


func _exit_tree() -> void:
	if not _fertig and is_instance_valid(Spiel.fistus):
		Spiel.fistus.gehalten = false
		_stelle_ihn_hin()


func _haenge_ihn(clip: String, hoch: float, tempo: float) -> void:
	var g := Spiel.fistus.figur
	if g:
		g.halte(clip)
		g.position.y = hoch
		g.unten.speed_scale = tempo


func _stelle_ihn_hin() -> void:
	if Spiel.fistus.figur:
		Spiel.fistus.figur.position.y = 0.0


func _physics_process(delta: float) -> void:
	var f := Spiel.fistus
	if _fertig or f == null or Spiel.szene != null:
		return
	if _im_klo >= 0.0:
		_tauche(delta)
		return
	if traeger.any(func(s: Variant) -> bool: return not is_instance_valid(s) or s.liegt or s.fliegt or s.gepackt):
		_lass_los(false)
		return
	if Input.is_action_just_pressed("ausweichen"):
		balken += Werte.zahl("figuren", "rauswurf.druck")
	if balken >= 100.0:
		_lass_los(true)
		return
	balken = maxf(balken - Werte.zahl("figuren", "rauswurf.sinkt") * delta, 0.0)
	f.velocity = Vector3.ZERO
	if _zu_zweit:
		_haenge_ihn("getragen_werden", HOCH, 2.0 if balken > 0.0 else 1.0)
	if not _zu_zweit:
		_warte_auf_den_zweiten(delta)
	else:
		_trage(delta)


## Der Erste hält ihn schon, der Zweite kommt dazu.
func _warte_auf_den_zweiten(delta: float) -> void:
	var f := Spiel.fistus
	var z := traeger[1]
	_zeit += delta
	if z.abstand(f) > 1.4 and _zeit < 4.0:
		z.kommt_dazu = true
		return
	z.halte_fest()
	_zu_zweit = true
	_zeit = 0.0
	_weg = NavigationServer3D.map_get_path(f.get_world_3d().navigation_map, f.global_position, ziel, true)
	if _weg.size() < 2:
		_weg = PackedVector3Array([f.global_position, ziel])
	for i in _weg.size() - 1:
		_laenge += _weg[i].distance_to(_weg[i + 1])


func _trage(delta: float) -> void:
	_zeit += delta
	var rest := _laenge * minf(_zeit / Werte.zahl("figuren", "rauswurf.dauer"), 1.0)
	var i := 0
	while i < _weg.size() - 2 and rest > _weg[i].distance_to(_weg[i + 1]):
		rest -= _weg[i].distance_to(_weg[i + 1])
		i += 1
	var ort := _weg[i].move_toward(_weg[i + 1], rest)
	var vorn := (_weg[i + 1] - _weg[i]).normalized()
	Spiel.fistus.global_position = Vector3(ort.x, 0.25, ort.z)
	_stelle_traeger(Vector3(ort.x, 0.02, ort.z), Vector3(vorn.x, 0, vorn.z).normalized(), delta)
	if _zeit >= Werte.zahl("figuren", "rauswurf.dauer"):
		_ins_klo()


func _stelle_traeger(ort: Vector3, vorn: Vector3, delta: float) -> void:
	for n in 2:
		var s := traeger[n]
		s.global_position = s.global_position.move_toward(ort + vorn.cross(Vector3.UP) * SEITE * (1.0 if n == 0 else -1.0), delta * 6.0)
		s.schaue_zu(s.global_position + vorn, delta)


func _ins_klo() -> void:
	var f := Spiel.fistus
	_im_klo = Werte.zahl("figuren", "rauswurf.klo")
	f.schaue_an(ziel + Vector3(0, 0.45, 1.0))
	f.schutz_zeit = maxf(f.schutz_zeit, _im_klo)
	traeger[0].haltung = "entsorgen_2a"
	traeger[1].haltung = "entsorgen_2b"
	Ton.spiele("kopf_unter_wasser", f.global_position, "koerper")


func _tauche(delta: float) -> void:
	var f := Spiel.fistus
	_im_klo -= delta
	f.velocity = Vector3.ZERO
	f.global_position = ziel + UEBER_DER_SCHUESSEL
	f.neigung = move_toward(f.neigung, deg_to_rad(-50.0), delta * 6.0)
	_haenge_ihn("niederlage_2", HOCH_KOPFUEBER, 1.0)
	for n in 2:
		var s := traeger[n]
		if is_instance_valid(s):
			s.global_position = s.global_position.move_toward(ziel + Vector3(0.6 if n == 0 else -0.6, 0.02, -0.15), delta * 6.0)
			s.schaue_zu(ziel + Vector3(0, 0, 0.9), delta)
	if not _gespuelt and _im_klo < 1.2:
		_gespuelt = true
		Ton.spiele("klospuelung", f.global_position)
		var schuessel := Kloschuessel.bei(ziel, get_tree())
		if schuessel:
			Kloschuessel.spuele(schuessel)
	if _im_klo > 0.0:
		return
	var k := Spiel.koerper
	k.leben = maxf(k.leben - Werte.zahl("figuren", "rauswurf.leben"), minf(k.leben, Werte.zahl("figuren", "rauswurf.leben_rest")))
	k.pegel = maxf(k.pegel - Werte.zahl("figuren", "rauswurf.pegel"), 0.0)
	f.haende.leere()
	f.neigung = 0.0
	f.global_position = ziel + Vector3.UP * 0.02
	_beende(true)


func _lass_los(selbst: bool) -> void:
	for s: Variant in traeger:
		if selbst and is_instance_valid(s):
			s.taumel_zeit = maxf(s.taumel_zeit, Werte.zahl("figuren", "rauswurf.taumeln"))
	Spiel.fistus.befreie()
	Ton.stimme(Spiel.fistus, "bruellen")
	_beende(false)


func _beende(im_klo: bool) -> void:
	_fertig = true
	Spiel.fistus.gehalten = false
	_stelle_ihn_hin()
	for s: Variant in traeger:
		if is_instance_valid(s):
			s.lass_los()
	vorbei.emit(im_klo)
	queue_free()
