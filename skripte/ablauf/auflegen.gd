class_name Auflegen
extends Zwischenszene
## Nach dem Sieg: Das Neonschild reißt Seil für Seil ab und zerbricht auf der Bühne. Fistus schmiert „Fistus  fest“
## an die leere Wand (L-ENDE-04) und legt dann eine herumliegende Platte auf.

const FUNKEN := {"seil": 1.0, "kabel": 3.0, "ecke": 1.4, "kracht": 2.0, "teil": 0.5}
const KLANG := {"seil": "seil_reisst", "kabel": "kabel_reisst", "ecke": "neonbuchstabe_faellt", "kracht": "schild_kracht", "teil": "neonbuchstabe_faellt"}
const RUCK := {"seil": 0.05, "kabel": 0.06, "ecke": 0.12, "kracht": 0.3, "teil": 0.03}
## Von hier an sieht die Kamera beim Schild etwas anderes
const NAH_KABEL := 2.55
const NAH_SEIL := 4.5
const TOTALE := 5.62
const WRACK := 7.25
## Schmieren: Sekunde und so viele Buchstaben stehen dann schon da
const FORTSCHRITT := [[0.0, 0.0], [1.3, 0.0], [3.3, 2.0], [4.0, 2.4], [6.2, 9.0], [6.35, 9.0], [7.25, 10.0]]
const NAH_HAND := 1.15
const ZEITRAFFER := 3.3
const GESICHT := 6.2
const STOLZ := 7.35
## Rollkisten, auf denen er steht: Höhe über der Bühne, und so weit neben der Wand
const TURM := 2.2
const TURM_VOR := 0.62
const SCHRIFT_HOCH := 1.35
## Grundlinie über der Bühne
const SCHRIFT_AUF := 3.15
## So weit läuft die Flasche seiner Mitte voraus
const ARM_VOR := 0.3

var schild: Neonschild
var pult := Vector3.ZERO
var _kamera: Camera3D
var _figur: Figur
var _teil := 0
var _schrift: Schmierschrift
var _turm: Node3D
var _arm: Klebearm
var _flaschen := {}
var _wand := 0.0
var _ruck := 0.0
var _fertig := 0
var _staub := 0.0


func _init() -> void:
	super()
	kennung = "auflegen"


func _spiele() -> void:
	_kamera = Camera3D.new()
	Spiel.zone.add_child(_kamera)
	_kamera.make_current()
	Ton.spiele("neon_brummt")
	_wand = schild.position.z
	schild.reisst.connect(_reisst)
	schild.zerlege(BuehnenPlan.BODEN)
	_filme_schild(0.0)


func _schritt(delta: float) -> void:
	var faellt := Werte.zahl("szenen", "dauer.schild")
	var schmiert := Werte.zahl("szenen", "dauer.schmieren")
	var lied := Werte.zahl("szenen", "dauer.lied")
	_ruck = move_toward(_ruck, 0.0, delta * 0.45)
	if zeit < faellt:
		schild.stelle(zeit)
		_filme_schild(zeit)
		return
	if _teil == 0:
		_teil = 1
		schild.liegt()
		_steige_auf()
	if _teil == 1:
		if zeit < faellt + schmiert:
			_schmiere(zeit - faellt, delta)
			return
		_teil = 2
		_steige_ab()
	if _teil == 2 and zeit >= faellt + schmiert + 1.8:
		_teil = 3
		_figur.spiele("benutzen", 1.0)
		Ton.spiele("nadel_knistern")
	elif zeit >= faellt + schmiert + lied:
		ende()


# --- Das Schild -----------------------------------------------------------

func _reisst(was: String, ort: Vector3) -> void:
	Ton.spiele(KLANG[was], ort)
	_ruck = maxf(_ruck, RUCK[was])
	Spiel.zone.add_child(Funkenflug.neu(ort, FUNKEN[was], Vector3.UP if was in ["ecke", "kracht", "teil"] else Vector3.DOWN))
	if was == "kabel":
		# Das lose Ende spuckt noch nach
		for warte: float in [0.35, 0.8]:
			get_tree().create_timer(warte).timeout.connect(func() -> void:
				if is_instance_valid(schild) and not beendet:
					Spiel.zone.add_child(Funkenflug.neu(schild.halterung(2) + Vector3.UP * 0.2, 1.2)))
	if was in ["ecke", "kracht"]:
		_staube(ort if was == "ecke" else Vector3(schild.global_position.x, BuehnenPlan.BODEN, ort.z), 1.0 if was == "ecke" else 3.0)


func _staube(ort: Vector3, viel: float) -> void:
	var p := CPUParticles3D.new()
	p.process_mode = Node.PROCESS_MODE_ALWAYS
	p.one_shot = true
	p.explosiveness = 0.95
	p.amount = int(16 * viel)
	p.lifetime = 1.7
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	p.emission_box_extents = Vector3(0.9 * viel, 0.05, 0.4)
	p.direction = Vector3(0, 0.5, 1)
	p.spread = 65.0
	p.initial_velocity_min = 0.8
	p.initial_velocity_max = 2.6
	p.gravity = Vector3(0, 0.35, 0)
	p.damping_min = 1.6
	p.damping_max = 2.6
	p.scale_amount_min = 0.7
	p.scale_amount_max = 1.8
	var kurve := Curve.new()
	kurve.add_point(Vector2(0, 0.3))
	kurve.add_point(Vector2(0.35, 1))
	kurve.add_point(Vector2(1, 1.2))
	p.scale_amount_curve = kurve
	var blass := Gradient.new()
	blass.set_color(0, Color(0.62, 0.54, 0.56, 0.42))
	blass.set_color(1, Color(0.62, 0.54, 0.56, 0.0))
	p.color_ramp = blass
	var k := SphereMesh.new()
	k.radius = 0.26
	k.height = 0.52
	k.radial_segments = 8
	k.rings = 4
	var stoff := StandardMaterial3D.new()
	stoff.vertex_color_use_as_albedo = true
	stoff.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	k.material = stoff
	p.mesh = k
	p.position = ort + Vector3.UP * 0.15
	p.emitting = true
	p.finished.connect(p.queue_free)
	Spiel.zone.add_child(p)


func _schau(von: Vector3, nach: Vector3, feld: float) -> void:
	var w := Vector3(sin(zeit * 61.0), sin(zeit * 47.0 + 1.0), 0) * _ruck
	_kamera.fov = feld
	_kamera.look_at_from_position(von + w + Vector3(sin(zeit * 0.9), sin(zeit * 1.3), 0) * 0.015, nach + w * 0.6)


func _filme_schild(t: float) -> void:
	var o := Vector3(0, 5.6, _wand)
	if t < NAH_KABEL:
		_schau(o + Vector3(1.4, -2.2, lerpf(8.6, 7.6, t / NAH_KABEL)), o + Vector3(0.1, 0.0, 0), 50.0)
	elif t < NAH_SEIL:
		var an := schild.halterung(2)
		_schau(o + Vector3(3.6, 0.2, 3.3), an + Vector3(0.1, 0.55, 0), 52.0)
	elif t < TOTALE:
		_schau(o + Vector3(-4.7, -2.6, 2.6), schild.halterung(0) + Vector3(0.2, 0.35, 0), 48.0)
	elif t < WRACK:
		_schau(o + Vector3(-2.2, -2.9, 8.6), o + Vector3(-0.4, -3.0, 0.6), 56.0)
	else:
		var s := (t - WRACK) / 1.2
		_schau(o + Vector3(1.0 + 0.5 * s, -3.0, 6.4 - 0.5 * s), Vector3(1.0, BuehnenPlan.BODEN + 0.75, _wand + 2.6), 40.0)


# --- Schmieren ------------------------------------------------------------

func _baue_wand() -> void:
	_schrift = _neue_schrift(Spiel.zone, _wand)
	_turm = _neuer_turm(Spiel.zone, _wand)


static func _neue_schrift(zone: Node3D, wand: float) -> Schmierschrift:
	var s := Schmierschrift.neu(Texte.text("schild.ende"), SCHRIFT_HOCH)
	s.position = Vector3(0, BuehnenPlan.BODEN + SCHRIFT_AUF, wand - 0.36)
	zone.add_child(s)
	return s


static func _neuer_turm(zone: Node3D, wand: float) -> Node3D:
	var t := Node3D.new()
	t.name = "Kistenturm"
	zone.add_child(t)
	Kulisse.haenge_an(t, Kulisse.hole("kistenturm", 77, func(k: Kulisse) -> void:
		BackstageRaum._case(k, Vector3.ZERO, Vector3(1.15, 1.15, 0.6), true)
		BackstageRaum._case(k, Vector3(0.04, 1.15, 0), Vector3(0.95, TURM - 1.15, 0.56), false, Color("#3a2a4a"), 3.0)), true)
	t.position = Vector3(0, BuehnenPlan.BODEN, wand - 0.36 + TURM_VOR)
	return t


func _steige_auf() -> void:
	_baue_wand()
	_figur = Figur.spielfigur("fistus")
	Flecken.bereite(_figur)
	_figur.process_mode = Node.PROCESS_MODE_ALWAYS
	Spiel.zone.add_child(_figur)
	Aussehen.wende_an(_figur)
	Aussehen.joint(_figur, true)
	_arm = Klebearm.new()
	_figur.skelett.add_child(_arm)
	_arm.kraft["Right"] = 0.0
	for name_: String in ["ketchup", "senf"]:
		_flaschen[name_] = Sache.hole_netz(name_)
		_flaschen[name_].top_level = true
		_flaschen[name_].scale = Vector3.ONE * 1.35
		_figur.add_child(_flaschen[name_])
	_turm.position.x = _schrift.stift(0.0).x - ARM_VOR
	_stelle_auf_turm(0.0)
	_figur.grundhaltung = "schmieren"
	_figur.spiele("flasche_klopfen", 1.2)


func _stelle_auf_turm(neben: float) -> void:
	_figur.position = _turm.position + Vector3(neben, TURM, 0.06)
	_figur.rotation = Vector3.ZERO


static func geschrieben(t: float) -> float:
	for i in range(1, FORTSCHRITT.size()):
		if t < FORTSCHRITT[i][0]:
			return remap(t, FORTSCHRITT[i - 1][0], FORTSCHRITT[i][0], FORTSCHRITT[i - 1][1], FORTSCHRITT[i][1])
	return FORTSCHRITT[-1][1]


func _schmiere(t: float, delta: float) -> void:
	var g := geschrieben(t)
	var spitze := _schrift.stift(g)
	_schrift.stelle(g + maxf(t - 7.25, 0.0) * 1.2)
	if int(g) > _fertig or g > 0.0 and _fertig == 0 and _staub == 0.0:
		_fertig = int(g)
		_staub = 1.0
		if _fertig < _schrift.buchstaben():
			Ton.spiele("quetschflasche")
	if t < STOLZ:
		# Der Turm rollt mit, er lehnt sich nur ein Stück weiter
		var soll := spitze.x - ARM_VOR
		_turm.position.x = lerpf(_turm.position.x, soll, 1.0 - exp(-9.0 * delta)) if g > 0.0 else soll
		_stelle_auf_turm(clampf(soll - _turm.position.x, -0.28, 0.28))
		_arm.kraft["Right"] = clampf((t - NAH_HAND + 0.35) / 0.3, 0.0, 1.0)
	elif _arm.kraft["Right"] > 0.0:
		_arm.kraft["Right"] = 0.0
		_figur.position = Vector3(1.9, BuehnenPlan.BODEN, _wand + 3.6)
		_figur.rotation.y = PI - 0.2
		_figur.grundhaltung = "stolz"
		_figur.mimik.ruhe = "froh"
	_halte_flaschen(spitze, int(g) % 5 == 3, t)
	_filme_schrift(t, spitze)


## Die Flasche in der rechten Hand zeigt mit der Tülle genau auf den Strich, die andere steckt in der linken
func _halte_flaschen(spitze: Vector3, senf: bool, _t: float) -> void:
	var dran: Node3D = _flaschen["senf" if senf else "ketchup"]
	var andere: Node3D = _flaschen["ketchup" if senf else "senf"]
	var lang := 0.215 * 1.35
	var hinten := spitze + Vector3(0.10, -0.12, 0.24).normalized() * lang
	_arm.ziele["Right"] = hinten + Vector3(0.0, -0.02, 0.05)
	_arm.finger["Right"] = Vector3(-0.35, 0.5, -0.8)
	if _arm.kraft["Right"] > 0.6:
		_richte_flasche(dran, hinten, spitze)
	else:
		_in_faust(dran, "Right")
	_in_faust(andere, "Left")


func _richte_flasche(f: Node3D, von: Vector3, nach: Vector3) -> void:
	var y := (nach - von).normalized()
	var x := y.cross(Vector3.FORWARD).normalized() if absf(y.z) < 0.99 else Vector3.RIGHT
	f.global_transform = Transform3D(Basis(x, y, x.cross(y)).scaled_local(Vector3.ONE * 1.35), von)


func _in_faust(f: Node3D, seite: String) -> void:
	var s := _figur.skelett
	var h := s.global_transform * s.get_bone_global_pose(s.find_bone(seite + "Hand"))
	var y := h.basis.y.normalized()
	var mitte := h.origin + y * 0.09
	var quer := (s.global_basis * Vector3.BACK).normalized()
	var hoch := (quer - y * quer.dot(y)).normalized()
	if seite == "Right":
		# Beim Klopfen zeigt die Tülle nach unten
		hoch = (hoch * 0.4 + y).normalized()
	_richte_flasche(f, mitte - hoch * 0.1, mitte + hoch)


func _filme_schrift(t: float, spitze: Vector3) -> void:
	if t < NAH_HAND:
		_schau(_figur.position + Vector3(2.3, 0.35, 1.5), _figur.position + Vector3(0.0, 1.15, 0), 46.0)
	elif t < ZEITRAFFER:
		# Über seine rechte Schulter auf die Tülle
		var s := (t - NAH_HAND) / (ZEITRAFFER - NAH_HAND)
		_schau(Vector3(_turm.position.x + 1.75 - 0.3 * s, spitze.y * 0.3 + (BuehnenPlan.BODEN + 4.1) * 0.7 + 0.1, _wand + 1.35), Vector3(_turm.position.x + 0.35, BuehnenPlan.BODEN + 3.75, _wand - 0.3), 52.0)
	elif t < GESICHT:
		_schau(Vector3(0.6, BuehnenPlan.BODEN + 2.3, _wand + 8.6), Vector3(0, BuehnenPlan.BODEN + 3.1, _wand), 52.0)
	elif t < STOLZ:
		var kopf := _figur.position + Vector3(0, 1.55, 0)
		# Von links, rechts verdeckt der Arm sein Gesicht
		_schau(kopf + Vector3(-1.1, 0.08, 0.3), kopf + Vector3(-0.1, 0.0, -0.2), 44.0)
	else:
		var s := (t - STOLZ) / 1.9
		_schau(Vector3(1.1, BuehnenPlan.BODEN + 1.0, _wand + 8.4 + 0.5 * s), Vector3(0.35, BuehnenPlan.BODEN + 2.45, _wand), 56.0)


func _steige_ab() -> void:
	_arm.queue_free()
	for f: Node3D in _flaschen.values():
		f.queue_free()
	_figur.grundhaltung = ""
	_figur.mimik.ruhe = "neutral"
	_figur.position = pult + Vector3(0, 0, -1.1)
	_figur.rotation.y = PI
	_figur.spiele("aufheben", 1.6)
	_schrift.zeige(_schrift.buchstaben())
	_kamera.fov = 50.0
	_kamera.look_at_from_position(pult + Vector3(1.6, 2.2, 3.4), pult + Vector3(0, 1.2, -0.6))


## Schild unten, Schrift oben: So sieht die Bühne danach aus
static func endbild(zone: Node3D, tafel: Neonschild) -> void:
	var wand := tafel.position.z
	tafel.liegt()
	_neue_schrift(zone, wand).zeige(99)
	_neuer_turm(zone, wand).position.x = 4.3


func _ergebnis() -> void:
	schild.liegt()
	if _schrift == null:
		_baue_wand()
	# Auch wer mitten im Schmieren überspringt, soll die ganze Schrift sehen
	_turm.position.x = 4.3
	_schrift.zeige(_schrift.buchstaben())
	if _figur:
		_figur.queue_free()
	Spiel.zone.beginne_party()
	_kamera.queue_free()
