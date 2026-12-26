class_name Einmarsch
extends Zwischenszene
## Beginn der großen Prügelei, 4 s in der echten Halle: Stille und Fistus von außen, dann stürmt das Duo oder die Security
## durch den Eingang, zum Schluss fährt die Kamera zurück in seine Augen.

const TUER_AB := 1.0
const FAHRT_AB := 3.0
## So schnell rennen sie herein, und so weit draußen fangen sie an
const TEMPO := 4.6
const ANLAUF := 3.4
const AUGE_TUER := Vector3(-10.6, 1.25, 5.0)
## Dorthin schaut sie erst, dann auf die, die kommen
const TUER := Vector3(-12.0, 1.5, 10.6)
## Auf der Rückfahrt über die Köpfe ist die ganze Halle im Bild, da reichen so viele genaue Leute in der Menge
const FEIN_FAHRT := 0
## So viel früher gelten dabei die vereinfachten Netze
const GROB_FAHRT := 5.0

var _zone: Zone
var _dauer := Werte.zahl("szenen", "dauer.pruegelei")
var _kamera: Camera3D
## Figuren, die sich auch jetzt bewegen, während das Spiel steht
var _lebt: Array[Figur] = []
var _kommen: Array[Kaempfer] = []
var _ziele: Array[Vector3] = []
var _mitte := TUER
var _drin := false
var _hieb := 0.0
var _genau := 1.0
## Von hier sieht die Kamera Fistus, und so weit steht sie weg
var _seite := Vector3.BACK
var _abstand := 3.0
## Wer vor der Kamera steht, ist bis zum nächsten Schnitt nicht zu sehen
var _versteckt: Array[Node3D] = []


func _init() -> void:
	super()
	kennung = "pruegelei"


func _spiele() -> void:
	_zone = Spiel.zone
	_genau = get_viewport().mesh_lod_threshold
	var f := Spiel.fistus
	f.brich_ab()
	f.figur.ohne_kopf(false)
	_kamera = Camera3D.new()
	_kamera.cull_mask = Aussehen.AUSSEN
	_kamera.near = 0.08
	_kamera.process_mode = Node.PROCESS_MODE_ALWAYS
	_zone.add_child(_kamera)
	_kamera.make_current()
	_zone.menge.process_mode = Node.PROCESS_MODE_ALWAYS
	_belebe(f.figur)
	for g in _zone.pruegelei.gaeste():
		_belebe(g.figur)
	_waehle_seite()
	_schritt(0.0)


func _belebe(f: Figur) -> void:
	f.process_mode = Node.PROCESS_MODE_ALWAYS
	_lebt.append(f)


func _schritt(delta: float) -> void:
	var f := Spiel.fistus
	f.figur.laufe(0.0)
	if zeit < TUER_AB:
		_stelle_vor_fistus()
	else:
		if not _drin:
			_herein()
		_renne(delta)
		if zeit < FAHRT_AB:
			var weg := (zeit - TUER_AB) / (FAHRT_AB - TUER_AB)
			_kamera.fov = 58.0
			_kamera.look_at_from_position(AUGE_TUER + Vector3(0.15, 0.1, 0.4) * weg, TUER.lerp(_mitte, weg))
			_kamera.rotate_object_local(Vector3.FORWARD, _ruck())
			_mach_frei(_kamera.global_position)
		else:
			_zeige_alle()
			_zone.menge.fein = FEIN_FAHRT
			get_viewport().mesh_lod_threshold = _genau * GROB_FAHRT
			_fahre_zurueck(smoothstep(FAHRT_AB, _dauer, zeit))
	if zeit >= _dauer:
		ende()


## Von schräg vorn auf ihn zu, auf der Seite mit Platz und den wenigsten Leuten dazwischen
func _waehle_seite() -> void:
	var f := Spiel.fistus
	var hin := f.global_position + Vector3.UP * 1.25
	var beste := -INF
	for grad: float in [25.0, -25.0, 50.0, -50.0, 75.0, -75.0, 100.0, -100.0, 180.0]:
		var r := f.vorn().rotated(Vector3.UP, deg_to_rad(grad))
		var frei := _frei(hin, r, 3.4)
		var auge := hin + r * frei
		var dicht: int = _zone.menge.zahl_im_weg(auge, hin) + _leute().filter(func(k: Kaempfer) -> bool: return Menge.im_weg(k.global_position, auge, hin)).size()
		var wert := frei - dicht * 0.4 - absf(grad) * 0.004
		if wert > beste:
			beste = wert
			_seite = r
			_abstand = frei


func _stelle_vor_fistus() -> void:
	var hin := Spiel.fistus.global_position + Vector3.UP * 1.25
	_kamera.fov = 52.0
	_kamera.look_at_from_position(hin + _seite * maxf(_abstand - 0.25 - zeit * 0.35, 1.0) + Vector3.UP * 0.1, hin)
	_mach_frei(hin)


func _frei(von: Vector3, richtung: Vector3, weit: float) -> float:
	var t := Spiel.fistus.get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(von, von + richtung * weit, Kaempfer.EBENE_WELT))
	return weit if t.is_empty() else von.distance_to(t.position)


## Alle außer Fistus und denen, die hereinstürmen
func _leute() -> Array:
	return get_tree().get_nodes_in_group("figuren").filter(func(k: Node) -> bool: return k is Kaempfer and not k is Fistus and not k in _kommen and _zone.is_ancestor_of(k))


## Nimmt aus dem Bild, wer davor steht. Er bleibt weg bis zum Schnitt, sonst blitzt er auf.
func _mach_frei(ziel: Vector3) -> void:
	var auge := _kamera.global_position
	_zone.menge.sicht = PackedVector3Array([auge, ziel])
	for k: Kaempfer in _leute():
		if k.visible and Menge.im_weg(k.global_position, auge, ziel):
			k.visible = false
			_versteckt.append(k)


func _zeige_alle() -> void:
	_zone.menge.sicht = PackedVector3Array()
	for k in _versteckt:
		if is_instance_valid(k):
			k.visible = true
	_versteckt.clear()


func _herein() -> void:
	_drin = true
	_zeige_alle()
	_kommen.assign(_zone.pruegelei.stuerme_herein())
	for k in _kommen:
		_ziele.append(k.global_position)
		# Durch die Tür passen sie nur dicht an dicht, dahinter laufen sie auseinander
		k.global_position = Vector3(lerpf(_zone.ausgang.x, k.global_position.x, 0.3), k.global_position.y, k.global_position.z + ANLAUF)
		k.rotation.y = 0.0
		_belebe(k.figur)
		if k is Huckepack:
			_belebe(k._reiter)
	_mitte = _ziele.reduce(func(a: Vector3, b: Vector3) -> Vector3: return a + b, Vector3.ZERO) / _ziele.size() + Vector3.UP * 1.45


func _renne(delta: float) -> void:
	for i in _kommen.size():
		var k := _kommen[i]
		var geht := k.global_position.distance_to(_ziele[i]) > 0.05
		k.global_position = k.global_position.move_toward(_ziele[i], TEMPO * delta)
		k.figur.laufe(TEMPO if geht else 0.0)
		if k is Huckepack:
			k._reiter.laufe(0.0)
	# Auf der Tanzfläche fliegen schon die ersten Fäuste
	_hieb -= delta
	if _hieb <= 0.0:
		_hieb = 0.12
		var alle: Array = _zone.pruegelei.gaeste()
		if not alle.is_empty():
			alle[randi() % alle.size()].figur.spiele(Pruegelgast.SCHLAEGE[randi() % 4], 0.6)
	for g in _zone.pruegelei.gaeste():
		g.figur.laufe(0.0)


## Beim Aufprall gegen die Tür wackelt das Bild
func _ruck() -> float:
	var seit := zeit - TUER_AB
	return sin(seit * 55.0) * 0.035 * exp(-seit * 5.0)


## Im Bogen über die Köpfe zurück in seine Augen
func _fahre_zurueck(t: float) -> void:
	var ziel := Spiel.fistus.kamera.global_transform
	var von := Transform3D(Basis(), AUGE_TUER + Vector3(0.15, 0.1, 0.4)).looking_at(_mitte)
	var ort := von.origin.lerp(ziel.origin, t) + Vector3.UP * sin(t * PI) * 1.4
	_kamera.global_transform = Transform3D(Basis(von.basis.get_rotation_quaternion().slerp(ziel.basis.get_rotation_quaternion(), t)), ort)
	_kamera.fov = lerpf(58.0, Spiel.fistus.kamera.fov, t)
	if t > 0.8:
		# Aus der Nähe soll er nicht im eigenen Kopf stecken
		Spiel.fistus.figur.visible = false


func _ergebnis() -> void:
	if not _drin and is_instance_valid(_zone):
		_herein()
	for i in _kommen.size():
		_kommen[i].global_position = _ziele[i]
	for f in _lebt:
		if is_instance_valid(f):
			f.process_mode = Node.PROCESS_MODE_INHERIT
	if not is_instance_valid(_zone):
		return
	_zeige_alle()
	_zone.menge.fein = Menge.FEIN
	get_viewport().mesh_lod_threshold = _genau
	_zone.menge.process_mode = Node.PROCESS_MODE_INHERIT
	var f := Spiel.fistus
	f.figur.visible = true
	f.figur.ohne_kopf(true)
	f.kamera.make_current()
	_kamera.queue_free()
	_zone.pruegelei.los()
