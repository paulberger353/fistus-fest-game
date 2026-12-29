class_name Paerchen
extends StaticBody3D
## Das Pärchen knutscht in jedem Raum, den Fistus betritt, und immer steht es schon da. Nichts trennt die beiden:
## Kabeltrommeln prallen ab, also taugen sie als Deckung. Von Fistus' Schlägen drehen sie sich im Kreis, von schweren
## kippen sie um, knutschen im Liegen weiter und rollen wieder hoch. Umgestellt wird nur, wenn er nicht hinsieht.

const ABSTAND := 0.30
const HOCH := 1.8
## So weit vorher denken sie an den nächsten Raum
const NAH := 6.0

## Raum -> [Ort, Drehung in Grad]
var plaetze := {}
var raum_von: Callable
## Raum -> Orte seiner Türen
var tueren := {}
var hier := ""
var umgestellt := 0
var _takt := 0.0
var _pause := 4.0
var _satz := 0.0
var _figuren: Array[Figur] = []
## Beide hängen daran und kippen zusammen
var _halter := Node3D.new()
var _liegt := 0.0
var stimme := "paar"
var _treffer := 0
var _schutz := 0.0
var _dreh: Tween


static func neu(plaetze_: Dictionary, raum_von_: Callable, tueren_: Dictionary) -> Paerchen:
	var p := Paerchen.new()
	p.plaetze = plaetze_
	p.raum_von = raum_von_
	p.tueren = tueren_
	return p


func _ready() -> void:
	name = "Paerchen"
	collision_layer = Kaempfer.EBENE_WELT
	collision_mask = 0
	var form := CollisionShape3D.new()
	var z := CylinderShape3D.new()
	z.radius = 0.36
	z.height = HOCH
	form.shape = z
	form.position.y = HOCH / 2.0
	add_child(form)
	add_child(_halter)
	for i in 2:
		var f := Figur.spielfigur("paar_%d" % (i + 1))
		f.scale = Vector3.ONE * ([1.80, 1.68][i] / 1.8)
		f.position = Vector3(0, 0, ABSTAND * (0.5 - i))
		f.rotation.y = PI * i
		f.grundhaltung = "knutschen_%d" % (i + 1)
		_halter.add_child(f)
		if f.mimik:
			f.mimik.ruhe = "kuss"
		_figuren.append(f)
	Ton.schleife("paar_schmatzen", self, "Stimmen", 8.0)



func kopf() -> Vector3:
	return global_position + Vector3.UP * 1.95


func mitte() -> Vector3:
	return global_position + Vector3.UP


func _process(delta: float) -> void:
	for f in _figuren:
		f.laufe(0.0)
	_satz -= delta
	_pause -= delta
	_schutz -= delta
	if _liegt > 0.0:
		_liegt -= delta
		if _liegt <= 0.0:
			_roll_hoch()
	var f := Spiel.fistus
	if f == null or Spiel.szene != null:
		return
	if f.global_position.distance_to(global_position) < 5.0 and (_satz <= 0.0 or _pause <= 0.0) and sieht_er(global_position):
		if f.rausch.kotzt() and _satz <= 0.0:
			_satz = 12.0
			_pause = 6.0
			Ereignisse.sprechblase.emit(self, Texte.alle("paar")[1], 0.0)
		elif _pause <= 0.0:
			_pause = randf_range(6.0, 10.0)
			Ereignisse.sprechblase.emit(self, Texte.alle("paar")[0], 1.6)
	_takt -= delta
	if _takt <= 0.0:
		_takt = 0.1
		pruefe()


## Der Raum, in dem sie stehen sollen: der hinter der Tür, auf die er zugeht, sonst der, in dem er ist
func _wunsch() -> String:
	var f := Spiel.fistus
	var da: String = raum_von.call(f.global_position)
	var bester := hier
	var weite := INF
	for r: String in tueren:
		if r == da:
			continue
		for t: Vector3 in tueren[r]:
			var weg := t - f.global_position
			if absf(weg.y) > 2.0:
				continue
			weg.y = 0
			var schaut_hin := weg.length() < 0.8 or f.vorn().angle_to(weg) < 0.7
			# Im Raum selbst zählt nur, wo er hinwill
			if plaetze.has(da) and (not schaut_hin or weg.length() > NAH):
				continue
			var w := weg.length() * (1.0 if schaut_hin else 2.5)
			if w < weite:
				weite = w
				bester = r
	return da if plaetze.has(da) and weite == INF else bester


func pruefe() -> void:
	if _liegt > 0.0 or _dreh and _dreh.is_running():
		return
	var w := _wunsch()
	if w == hier or not plaetze.has(w) or sieht_er(global_position) or sieht_er(plaetze[w][0]) or not _frei(plaetze[w][0]):
		return
	stelle_nach(w)


func stelle_nach(raum: String) -> void:
	hier = raum
	umgestellt += 1
	global_position = plaetze[raum][0]
	rotation_degrees.y = plaetze[raum][1]
	reset_physics_interpolation()


## Niemand steht gerade dort, auch er nicht
func _frei(ort: Vector3) -> bool:
	if Spiel.fistus.global_position.distance_to(ort) < 1.6:
		return false
	return get_tree().get_nodes_in_group("figuren").all(func(k: Kaempfer) -> bool: return k.liegt or Kaempfer.weit(k.global_position, ort) > 0.8)


## Sieht Fistus irgendetwas von jemandem, der dort steht? Geprüft wird über die ganze Breite und Höhe.
func sieht_er(ort: Vector3) -> bool:
	var f := Spiel.fistus
	var von := f.augen()
	var quer := (ort - von).cross(Vector3.UP).normalized() * 0.5
	if Kaempfer.weit(von, ort) < 1.2:
		return true
	var frage := PhysicsRayQueryParameters3D.create(von, ort, Kaempfer.EBENE_WELT)
	frage.exclude = [get_rid(), f.get_rid()]
	for h: float in [0.3, 1.0, 1.7]:
		for s: float in [-1.0, 0.0, 1.0]:
			var p := ort + Vector3.UP * h + quer * s
			if rad_to_deg(f.blick().angle_to(p - von)) > 66.0:
				continue
			frage.to = p
			if get_world_3d().direct_space_state.intersect_ray(frage).is_empty():
				return true
	return false


## Geworfenes prallt ab. Fistus' Schläge kommen an, verletzen sie aber nicht, und die Lippen bleiben zusammen.
func nimm_treffer(t: Treffer) -> bool:
	if t.taeter != Spiel.fistus or Spiel.fistus == null:
		Ton.spiele("schlag_leicht", global_position)
		return false
	if _liegt > 0.0 or _schutz > 0.0:
		return false
	_schutz = 0.2
	_treffer += 1
	var schwer := t.schwer or t.toetet
	var wie := "schwer" if schwer else "leicht"
	Ton.spiele("tritt" if t.angriff == "tritt" else "schlag_" + wie, global_position)
	Ereignisse.wucht.emit(Werte.zahl("kampf", "wucht.stopp_" + wie), Werte.zahl("kampf", "wucht.wackeln_" + wie))
	if schwer or _treffer % 4 == 0:
		_kippt_um(t.richtung)
	else:
		_dreht_sich()
	if _satz <= 0.0:
		_satz = 3.0
		Ereignisse.sprechblase.emit(self, Texte.zufall("paar.geschlagen"), 0.0)
	return true


## Ein leichter Schlag, und sie drehen eine Pirouette
func _dreht_sich() -> void:
	if _dreh:
		_dreh.kill()
	# Trifft er sie noch beim Aufstehen, sind sie trotzdem wieder fest
	collision_layer = Kaempfer.EBENE_WELT
	_halter.transform = Transform3D.IDENTITY
	_dreh = create_tween()
	_dreh.tween_property(_halter, "rotation:y", TAU * (1.0 if randf() < 0.5 else -1.0), 0.75).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	_dreh.tween_callback(func() -> void: _halter.rotation = Vector3.ZERO)


## Beide fallen als ein Stück vom Schlag weg und knutschen im Liegen weiter
func liegt() -> bool:
	return _liegt > 0.0


func _kippt_um(richtung: Vector3) -> void:
	_liegt = 4.5
	collision_layer = 0
	if _dreh:
		_dreh.kill()
	_halter.transform = Transform3D.IDENTITY
	var weg := (global_basis.inverse() * richtung).slide(Vector3.UP).normalized()
	var achse := Vector3.UP.cross(weg if weg.length() > 0.5 else Vector3.FORWARD).normalized()
	var lage := func(w: float) -> void:
		_halter.transform = Transform3D(Basis(achse, w), Vector3.UP * 0.2 * sin(minf(w, PI / 2.0)))
	_dreh = create_tween()
	_dreh.tween_method(lage, 0.0, PI / 2.0, 0.6).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
	_dreh.parallel().tween_callback(Ton.spiele.bind("koerper_faellt", global_position)).set_delay(0.22)
	set_meta("lage", lage)


func _roll_hoch() -> void:
	_liegt = 0.0
	_dreh = create_tween()
	_dreh.tween_method(get_meta("lage"), PI / 2.0, 0.0, 0.7).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_dreh.tween_callback(func() -> void:
		_halter.transform = Transform3D.IDENTITY
		collision_layer = Kaempfer.EBENE_WELT)
