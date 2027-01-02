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
## Schmieren: Tempo der Flasche zu welcher Sekunde. Dazwischen weich, die Einheit ergibt sich aus der Länge der Schrift
const TEMPO := [[1.1, 0.0], [1.9, 0.5], [3.0, 0.7], [4.2, 1.0], [6.4, 1.0], [7.2, 0.6], [7.7, 0.0]]
const NAH_HAND := 1.0
## Von hier bis da zieht die Kamera auf
const ZIEHT := [2.7, 4.3]
const GESICHT := 6.75
const STOLZ := 7.85
## Rollkisten, darauf Udos Gasfeder-Hocker, der mit jedem Strich hoch- und runterzischt
const TURM := 1.5
const TURM_VOR := 0.56
const HOCKER := [0.24, 1.75]
## So weit gleitet der Körper über die Bahn der Hand hinweg, in Sekunden
const TRAEGE := 0.2
## So weit streckt er den Arm, bevor er selbst mitgeht
const REICHT := 0.5
const RUNDEN := 26
const SCHULTER := 1.42
## Lied auflegen: wo er hinter dem Pult steht, der Plattenteller und die Sekunden dazu
const NEBEN := Vector3(-1.05, 0, -0.92)
const TELLER := Vector3(-1.105, 1.645, 0)
## Das Pult ist für Udos Größe gebaut, Fistus steigt auf eine Rollkiste
const KISTE := 0.42
const GREIFT := 0.75
const UEBER_TELLER := 1.7
const LIEGT := 2.8
## Je Feinschritt des Ablaufs, in Sekunden
const TAKT := 1.0 / 120.0
const SCHRIFT_HOCH := 1.35
## Grundlinie über der Bühne
const SCHRIFT_AUF := 3.15
## So weit läuft die Flasche seiner Mitte voraus, je Hand
const ARM_VOR := {"Right": 0.27, "Left": -0.27}
const FLASCHE := 0.215 * 1.35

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
var _hocker: Node3D
## Je TAKT: geschriebene Meter und wo er steht (x, Fußhöhe)
var _meter := PackedFloat32Array()
var _steht := PackedVector2Array()
## Je Buchstabe die Sekunde, in der er fertig war
var _fertig := PackedFloat32Array()
var _dauerton: Array[AudioStreamPlayer3D] = []
var _seite := "Right"
var _platte: Node3D
var _kiste := Node3D.new()


func _init() -> void:
	super()
	kennung = "auflegen"


func darf_ueberspringen() -> bool:
	return true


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
	_lege_auf(zeit - faellt - schmiert)
	if zeit >= faellt + schmiert + lied:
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
		BackstageRaum._case(k, Vector3.ZERO, Vector3(1.15, 1.0, 0.6), true)
		BackstageRaum._case(k, Vector3(0.04, 1.0, 0), Vector3(0.95, TURM - 1.0, 0.56), false, Color("#3a2a4a"), 3.0)
		# Fuß des Hockers, mit Gurt festgezurrt
		k.drehteil(Vector3(0, TURM, 0.06), [[0.0, 0.27], [0.03, 0.27], [0.06, 0.1], [0.1, 0.07], [0.16, 0.06]], Color("#9aa2ac"), 16)
		for x: float in [-0.2, 0.2]:
			k.quader(Vector3(x, TURM - 0.01, 0), Vector3(0.05, 0.05, 0.6), Color("#e08a2a"), 0.006)), true)
	t.position = Vector3(0, BuehnenPlan.BODEN, wand - 0.36 + TURM_VOR)
	t.add_child(_neuer_hocker())
	_stelle_hocker(t.get_node("Hocker"), HOCKER[0])
	return t


static func _neuer_hocker() -> Node3D:
	var h := Node3D.new()
	h.name = "Hocker"
	h.position = Vector3(0, TURM, 0.06)
	for i in 3:
		var rohr := Node3D.new()
		h.add_child(rohr)
		Kulisse.haenge_an(rohr, Kulisse.hole("hocker_rohr_%d" % i, 78 + i, func(k: Kulisse) -> void:
			var r := 0.055 - 0.013 * i
			k.belag = Kulisse.METALL
			k.drehteil(Vector3.ZERO, [[0.0, r], [0.95, r], [0.955, r + 0.008], [1.0, r + 0.008], [1.0, 0.0]], Color("#b8bec8").darkened(0.12 * i), 14)))
	var sitz := Node3D.new()
	sitz.name = "Sitz"
	h.add_child(sitz)
	Kulisse.haenge_an(sitz, Kulisse.hole("hocker_sitz", 81, func(k: Kulisse) -> void:
		k.belag = Kulisse.METALL
		k.drehteil(Vector3(0, -0.13, 0), [[0.0, 0.05], [0.04, 0.2], [0.05, 0.31], [0.07, 0.315], [0.07, 0.29]], Color("#8f97a2"), 20)
		k.belag = Kulisse.LEDER
		k.drehteil(Vector3(0, -0.065, 0), [[0.0, 0.3], [0.015, 0.325], [0.045, 0.33], [0.06, 0.3], [0.065, 0.16], [0.06, 0.0]], Color("#7a1f45"), 20)
		for i in 10:
			var w := TAU * i / 10.0
			k.kugel(Vector3(cos(w) * 0.327, -0.035, sin(w) * 0.327), 0.012, Color("#d8b45a"), 6)
		k.rohr(Vector3(0.12, -0.1, 0.1), Vector3(0.38, -0.14, 0.24), 0.011, Color("#8f97a2"), 6)
		k.kugel(Vector3(0.39, -0.14, 0.245), 0.022, Color("#1c1a22"), 7)), true)
	return h


## Sitzfläche so hoch über den Kisten, die drei Rohre ziehen sich auseinander
static func _stelle_hocker(h: Node3D, hoch: float) -> void:
	var frei := maxf(hoch - 0.12, 0.05)
	for i in 3:
		var r: Node3D = h.get_child(i)
		r.scale.y = frei * (i + 1) / 3.0
	h.get_node("Sitz").position.y = hoch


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
	_hocker = _turm.get_node("Hocker")
	for seite: String in ["Right", "Left"]:
		_arm.kraft[seite] = 0.0
		var name_ := "ketchup" if seite == "Right" else "senf"
		_flaschen[seite] = Sache.hole_netz(name_)
		_flaschen[seite].top_level = true
		_flaschen[seite].scale = Vector3.ONE * 1.35
		_figur.add_child(_flaschen[seite])
	_plane()
	_stelle_hin(0.0)
	_figur.grundhaltung = "schmieren"
	_figur.spiele("flasche_klopfen", 1.2)
	for name_: String in ["schmieren_dauer", "quetschen_dauer"]:
		var s := Ton.dauerton(name_, _figur)
		if s:
			_dauerton.append(s)


## Tempo der Flasche, ohne Einheit
static func tempo(t: float) -> float:
	for i in range(1, TEMPO.size()):
		if t < TEMPO[i][0]:
			return lerpf(TEMPO[i - 1][1], TEMPO[i][1], smoothstep(TEMPO[i - 1][0], TEMPO[i][0], t)) if t > TEMPO[0][0] else 0.0
	return 0.0


## Die ganze Fahrt im Voraus: Meter je Zeitpunkt und dazu ein Körper, der der Hand gedämpft folgt
func _plane() -> void:
	var zahl := int(STOLZ / TAKT) + 2
	var summe := 0.0
	_meter.resize(zahl)
	for i in zahl:
		_meter[i] = summe
		summe += tempo(i * TAKT)
	var roh := PackedVector2Array()
	_fertig.resize(_schrift.buchstaben())
	_fertig.fill(INF)
	for i in zahl:
		_meter[i] *= _schrift.laenge() / summe
		var hier := _schrift.bei(_meter[i])
		for b in _fertig.size():
			if _fertig[b] == INF and (hier.wer > b or hier.wer == b and hier.wann >= 1.0):
				_fertig[b] = i * TAKT
		roh.append(Vector2(hier.ort.x - ARM_VOR[_seite_fuer(hier)], hier.ort.y - SCHULTER))
	# Gleitender Mittelwert in beide Richtungen: kein Ruck und keine Verspätung. Wo der Arm zu kurz wäre, geht der Körper mit
	_steht = _glatt(_glatt(roh, int(TRAEGE / TAKT)), int(TRAEGE / TAKT))
	for runde in RUNDEN:
		var nach := PackedVector2Array()
		for i in zahl:
			var fehlt := roh[i] - _steht[i]
			nach.append(fehlt - fehlt.limit_length(REICHT - (0.05 if runde < RUNDEN - 1 else 0.0)))
		if runde < RUNDEN - 1:
			nach = _glatt(_glatt(nach, int(0.06 / TAKT)), int(0.06 / TAKT))
		for i in zahl:
			_steht[i] += nach[i] * (1.5 if runde < RUNDEN - 1 else 1.0)


static func _glatt(werte: PackedVector2Array, weit: int) -> PackedVector2Array:
	var aus := PackedVector2Array()
	var summe := Vector2.ZERO
	var zahl := werte.size()
	for i in range(-weit, weit + 1):
		summe += werte[clampi(i, 0, zahl - 1)]
	for i in zahl:
		aus.append(summe / (2 * weit + 1))
		summe += werte[clampi(i + weit + 1, 0, zahl - 1)] - werte[clampi(i - weit, 0, zahl - 1)]
	return aus


## Senf schreibt er mit links. Unterwegs zum nächsten Buchstaben ist schon dessen Hand dran.
func _seite_fuer(hier: Dictionary) -> String:
	return "Left" if (int(hier.wer) + (1 if hier.wann > 1.35 else 0)) % 5 == 3 else "Right"


func meter(t: float) -> float:
	var i := clampf(t / TAKT, 0.0, _meter.size() - 1.001)
	return lerpf(_meter[int(i)], _meter[int(i) + 1], i - int(i))


func _stelle_hin(t: float) -> void:
	var i := clampf(t / TAKT, 0.0, _steht.size() - 1.001)
	var o := _steht[int(i)].lerp(_steht[int(i) + 1], i - int(i))
	var hoch := clampf(o.y - BuehnenPlan.BODEN - TURM, HOCKER[0], HOCKER[1])
	_turm.position.x = o.x
	_stelle_hocker(_hocker, hoch)
	_figur.position = _turm.position + Vector3(0, TURM + hoch, 0.06)
	_figur.rotation = Vector3.ZERO


func _schmiere(t: float, delta: float) -> void:
	var m := meter(t)
	var hier := _schrift.bei(m)
	var spitze: Vector3 = hier.ort
	var schnell := (m - meter(t - delta)) / maxf(delta, 0.001)
	_schrift.schreibe(m, _nasse(t))
	if t < STOLZ:
		_stelle_hin(t)
		var jetzt := _seite_fuer(hier) if m > 0.0 else "Right"
		if jetzt != _seite:
			_seite = jetzt
			Ton.spiele("quetschflasche", spitze)
			Ton.spiele("hocker_zischt", spitze)
		for seite: String in _flaschen:
			# Wer als Nächstes dran ist, kommt schon vorher heran
			var bald := t > NAH_HAND - 0.35 if seite == "Right" and m <= 0.0 else _seite_fuer(_schrift.bei(meter(t + 0.3))) == seite
			_arm.kraft[seite] = 1.0 if seite == jetzt and m > 0.0 else move_toward(_arm.kraft[seite], 1.0 if bald else 0.0, delta / 0.28)
			_halte_flasche(seite, spitze)
	elif _arm.kraft.Right > 0.0 or _arm.kraft.Left > 0.0:
		_arm.kraft = {"Right": 0.0, "Left": 0.0}
		_figur.position = Vector3(1.9, BuehnenPlan.BODEN, _wand + 3.6)
		_figur.rotation.y = PI - 0.2
		_figur.grundhaltung = "stolz"
		_figur.mimik.ruhe = "froh"
		_stelle_hocker(_hocker, HOCKER[0])
		Ton.spiele("hocker_zischt", _turm.global_position)
		Ton.stimme(_figur, "schnaufen")
	if t >= STOLZ:
		for seite: String in _flaschen:
			_in_faust(_flaschen[seite], seite)
	_klinge(schnell if t < STOLZ else 0.0, delta)
	_filme_schrift(t, spitze)


## Die Nasen laufen nach der Uhr, nicht nach der Hand
func _nasse(t: float) -> PackedFloat32Array:
	var n := PackedFloat32Array()
	for f in _fertig:
		n.append(clampf((t - f) * 0.42, 0.0, 1.0))
	return n


## Dauerton: je schneller die Hand, desto lauter und höher
func _klinge(schnell: float, delta: float) -> void:
	for s in _dauerton:
		var laut := clampf(schnell / 11.0, 0.0, 1.0)
		s.volume_db = move_toward(s.volume_db, lerpf(-26.0, 0.0, sqrt(laut)) if laut > 0.01 else -60.0, delta * 140.0)
		s.pitch_scale = lerpf(s.pitch_scale, 0.8 + 0.45 * laut, 1.0 - exp(-10.0 * delta))
	if int(zeit * 0.55) != int((zeit - delta) * 0.55) and schnell > 0.4:
		Ton.stimme(_figur, "schnaufen")


## Die Tülle liegt genau auf dem Strich, die Faust hält das andere Ende. Oben zeigt die Flasche hinauf, unten hinunter.
func _halte_flasche(seite: String, spitze: Vector3) -> void:
	var s := 1.0 if seite == "Right" else -1.0
	var ueber := clampf(spitze.y - _figur.position.y - SCHULTER, -0.5, 0.5)
	var neben := clampf(spitze.x - _figur.position.x - ARM_VOR[seite], -0.5, 0.5)
	var hinten := spitze + Vector3(0.1 * s - 0.75 * neben, -0.1 - 0.75 * ueber, 0.24).normalized() * FLASCHE
	_arm.ziele[seite] = hinten + Vector3(0.0, -0.02, 0.05)
	_arm.finger[seite] = Vector3(-0.35 * s, 0.5 + ueber * 0.5, -0.8)
	if _arm.kraft[seite] >= 1.0:
		_richte_flasche(_flaschen[seite], hinten, spitze)
	else:
		_in_faust(_flaschen[seite], seite)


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


## Eine einzige Fahrt: über seiner Schulter beginnt sie, zieht weich auf und begleitet ihn die Wand entlang
func _filme_schrift(t: float, spitze: Vector3) -> void:
	var boden := BuehnenPlan.BODEN
	if t < GESICHT:
		var x := _steht[clampi(int(t / TAKT), 0, _steht.size() - 1)].x
		var weit := smoothstep(ZIEHT[0], ZIEHT[1], t)
		var an := smoothstep(0.0, NAH_HAND + 0.4, t)
		var nah_von := Vector3(x + lerpf(2.3, 1.55, an), lerpf(_figur.position.y + 0.35, boden + 4.25, an), _wand + lerpf(1.8, 1.55, an))
		var nah_nach := Vector3(x + 0.3 * an, lerpf(_figur.position.y + 1.15, boden + 3.8, an), _wand - 0.3 * an)
		var fern_von := Vector3(0.6 + x * 0.25, boden + 2.4, _wand + 8.0)
		var fern_nach := Vector3(x * 0.22, boden + 3.15, _wand)
		_schau(nah_von.lerp(fern_von, weit), nah_nach.lerp(fern_nach, weit), lerpf(50.0, 52.0, weit))
	elif t < STOLZ:
		var kopf := _figur.position + Vector3(0, 1.55, 0)
		# Von links, rechts verdeckt der Arm sein Gesicht
		_schau(kopf + Vector3(-1.1, 0.08, 0.3), kopf + Vector3(-0.1, 0.0, -0.2), 44.0)
	else:
		var s := (t - STOLZ) / 1.4
		_schau(Vector3(1.1, boden + 1.0, _wand + 8.4 + 0.5 * s), Vector3(0.35, boden + 2.45, _wand), 56.0)


func _steige_ab() -> void:
	for f: Node3D in _flaschen.values():
		f.queue_free()
	for s in _dauerton:
		s.queue_free()
	_dauerton.clear()
	_arm.kraft = {"Right": 0.0, "Left": 0.0}
	_figur.grundhaltung = ""
	_figur.mimik.ruhe = "neutral"
	_figur.position = pult + NEBEN
	_figur.rotation.y = PI
	_figur.spiele("aufheben", 1.3)
	_schrift.zeige(_schrift.buchstaben())
	Kulisse.haenge_an(_kiste, Kulisse.hole("auflegekiste", 79, func(k: Kulisse) -> void:
		BackstageRaum._case(k, Vector3.ZERO, Vector3(0.8, KISTE, 0.5), false)), true)
	_kiste.position = pult + Vector3(NEBEN.x - 0.85, 0, NEBEN.z)
	Spiel.zone.add_child(_kiste)
	# Sie liegt noch da, wo Udo sie hingepfeffert hat
	_platte = Node3D.new()
	_platte.add_child(Sache.hole_netz("schallplatte"))
	_platte.process_mode = Node.PROCESS_MODE_ALWAYS
	Spiel.zone.add_child(_platte)
	_platte.global_position = pult + NEBEN + Vector3(0.05, 0.02, 0.42)


## Erst neben ihm am Boden, dann über den Teller: bücken, aufheben, auflegen, Nadel
func _lege_auf(t: float) -> void:
	var teller := pult + TELLER
	if _teil == 2 and t >= GREIFT:
		_teil = 3
		_platte.get_parent().remove_child(_platte)
		# Am Rand gefasst, hochkant
		_platte.get_child(0).transform = Transform3D(Basis(Vector3.RIGHT, PI / 2.0), Vector3(0, 0.13, 0))
		_figur.in_hand(_platte, "Left", 0.0)
	if _teil == 3 and t >= LIEGT:
		_teil = 4
		_platte.get_parent().remove_child(_platte)
		_platte.get_child(0).transform = Transform3D.IDENTITY
		Spiel.zone.add_child(_platte)
		_platte.global_transform = Transform3D(Basis(), teller)
		Ton.spiele("nadel_knistern")
	if _teil == 4:
		_platte.rotate_y(get_process_delta_time() * 3.5)
	_arm.ziele["Left"] = teller + Vector3(0.0, 0.16 * (1.0 - smoothstep(LIEGT - 0.5, LIEGT, t)) + 0.05, -0.14)
	_arm.kraft["Left"] = smoothstep(LIEGT - 1.0, LIEGT - 0.4, t) * (1.0 - smoothstep(LIEGT + 0.35, LIEGT + 0.9, t))
	if t < UEBER_TELLER:
		_schau(pult + Vector3(1.75, 1.75, -0.98), pult + NEBEN + Vector3(0, 0.95, 0.1), 50.0)
	else:
		_figur.position.y = pult.y + KISTE
		_kiste.position = pult + NEBEN
		var s := (t - UEBER_TELLER) / 3.0
		_schau(teller + Vector3(0.85 - 0.1 * s, 0.62, 1.25 - 0.12 * s), teller + Vector3(0.0, 0.2, -0.35), 50.0)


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
	if _platte:
		_platte.queue_free()
	_kiste.queue_free()
	if _figur:
		_figur.queue_free()
	Spiel.zone.beginne_party()
	_kamera.queue_free()
