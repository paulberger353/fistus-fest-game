class_name Moebelstueck
extends StaticBody3D
## Feste Requisite, die stehen bleibt, aber auf Schläge antwortet: Autos hupen und blinken, der Hydrant spritzt,
## die Laterne geht aus, Sofa und Blumenkasten stauben. Schaden nimmt nichts davon.

const AUTOS := ["auto_taxi", "auto_silber", "auto_rot", "auto_flach", "bus", "lieferwagen", "muellwagen"]
## Klang je Ding, alles andere klopft dumpf
const KLANG := {"hydrant": "metall_kippt", "laterne": "schlagstock", "halteverbot": "schlagstock", "container": "container_deckel", "standaschenbecher": "metall_kippt", "bierkasten": "flasche_abgestellt", "fass": "metall_kippt"}
## Staub und Krümel: Farbe je Ding
const STAUB := {"sofa": Color("#b8a890"), "blumenkasten": Color("#6a8a3a"), "standaschenbecher": Color("#a8a49c"), "bank": Color("#8a6a48")}

var art := ""
var schlaege := 0

var _wackler: Node3D
var _tween: Tween
var _pause := 0.0
var _alarm := 0.0
var _blinker: Array[OmniLight3D] = []


func _physics_process(delta: float) -> void:
	_pause -= delta
	if _alarm <= 0.0:
		return
	_alarm -= delta
	var an := _alarm > 0.0 and fmod(_alarm, 0.7) > 0.35
	for l in _blinker:
		l.visible = an


func nimm_treffer(t: Treffer) -> bool:
	if _pause > 0.0:
		return false
	_pause = 0.25
	schlaege += 1
	var stark := t.schwer or t.angriff == "raserei"
	var ort := t.taeter.global_position if t.taeter else global_position
	Ton.spiele(KLANG.get(art, "box_tritt" if art in AUTOS else "tritt"), global_position)
	Ereignisse.wucht.emit(0.0, Werte.zahl("kampf", "wucht.wackeln_leicht"))
	_schuettle(ort, stark)
	if STAUB.has(art):
		add_child(_puff(STAUB[art], 14, 0.9, Vector3(0, 0.7, 0), 1.0))
	if art in AUTOS and stark and _alarm <= 0.0:
		_loese_alarm_aus()
	elif art == "hydrant" and stark:
		_spritze(ort)
	elif art == "laterne":
		_flackere()
	# Es zählt nicht als Treffer, sonst ginge die Flasche in der Hand kaputt
	return false


## Alles Sichtbare hängt an einem Knoten, der Körper selbst bleibt stehen
func _sammle() -> void:
	if _wackler:
		return
	_wackler = Node3D.new()
	add_child(_wackler)
	for k in get_children():
		if k != _wackler and k is Node3D and not k is CollisionShape3D:
			k.reparent(_wackler)


func _schuettle(von: Vector3, stark: bool) -> void:
	_sammle()
	var weg := global_basis.orthonormalized().inverse() * (global_position - von).slide(Vector3.UP)
	var achse := Vector3.UP.cross(weg.normalized())
	if achse.length() < 0.3:
		achse = Vector3.RIGHT
	achse = achse.normalized()
	var gross := 0.02 if art in ["bus", "lieferwagen", "muellwagen", "container", "betonsperre"] else (0.045 if art in AUTOS else 0.11)
	if stark:
		gross *= 1.8
	if _tween:
		_tween.kill()
	_tween = create_tween()
	_tween.tween_method(func(w: float) -> void: _wackler.basis = Basis(achse, w), 0.0, gross, 0.06)
	_tween.tween_method(func(w: float) -> void: _wackler.basis = Basis(achse, w), gross, 0.0, 0.9).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)


func _loese_alarm_aus() -> void:
	_alarm = 4.2
	if _blinker.is_empty():
		var form: CollisionShape3D = find_children("*", "CollisionShape3D", false, false)[0]
		var g: Vector3 = (form.shape as BoxShape3D).size
		for ende: float in [-1.0, 1.0]:
			var l := OmniLight3D.new()
			l.light_color = Color("#ff9a20")
			l.light_energy = 2.2
			l.omni_range = 4.0
			l.position = Vector3(0, 0.7, ende * (g.z / 2.0 + 0.2)) if g.z > g.x else Vector3(ende * (g.x / 2.0 + 0.2), 0.7, 0)
			add_child(l)
			_blinker.append(l)
	Ton.spiele("bus_hupt", global_position, "einrichtung")
	for i in 2:
		get_tree().create_timer(1.4 * (i + 1), false).timeout.connect(func() -> void:
			if is_inside_tree():
				Ton.spiele("bus_hupt", global_position, "einrichtung"))
	Ablenkung.melde(global_position, Werte.zahl("welt", "ablenken.leergut"), Werte.zahl("welt", "ablenken.leergut_dauer"))


## Der Strahl schießt dorthin, wo Fistus steht
func _spritze(von: Vector3) -> void:
	var p := _puff(Color("#a8d8f0"), 90, 3.2, Vector3(0, 0.55, 0), 5.5)
	var hin := global_basis.orthonormalized().inverse() * (von - global_position).slide(Vector3.UP).normalized()
	p.direction = (hin + Vector3.UP * 0.55).normalized()
	p.explosiveness = 0.0
	p.spread = 9.0
	add_child(p)
	Ton.spiele("rasensprenger", global_position, "einrichtung")
	if Spiel.fistus and Spiel.fistus.global_position.distance_to(global_position) < 3.0:
		Spiel.koerper.nass = maxf(Spiel.koerper.nass, 6.0)


## Die Birne verschluckt sich
func _flackere() -> void:
	var nah: Array[Light3D] = []
	for l: Light3D in Spiel.zone.find_children("*", "Light3D", true, false) if Spiel.zone else []:
		if l.visible and Vector2(l.global_position.x - global_position.x, l.global_position.z - global_position.z).length() < 2.2 and l.global_position.y > 1.5:
			nah.append(l)
	Ton.spiele("gluehbirne_sirrt", global_position + Vector3.UP * 3.0, "einrichtung")
	for l in nah:
		var voll := l.light_energy
		if l.has_meta("voll"):
			voll = l.get_meta("voll")
		l.set_meta("voll", voll)
		var w := l.create_tween()
		for anteil: float in [0.0, 1.2, 0.1, 0.0, 0.9, 0.2, 1.0]:
			w.tween_property(l, "light_energy", voll * anteil, 0.05)
			w.tween_interval(randf_range(0.03, 0.16))


func _puff(ton: Color, zahl: int, lebt: float, ort: Vector3, tempo: float) -> CPUParticles3D:
	var p := CPUParticles3D.new()
	p.one_shot = true
	p.amount = zahl
	p.lifetime = lebt * 0.5
	p.explosiveness = 0.9
	p.position = ort
	p.direction = Vector3.UP
	p.spread = 70.0
	p.initial_velocity_min = tempo * 0.5
	p.initial_velocity_max = tempo
	p.gravity = Vector3(0, -5.0, 0)
	p.scale_amount_min = 0.5
	var k := SphereMesh.new()
	k.radius = 0.028
	k.height = 0.056
	k.radial_segments = 5
	k.rings = 2
	k.material = Bau.farbe(ton)
	p.mesh = k
	p.emitting = true
	p.finished.connect(p.queue_free)
	return p
