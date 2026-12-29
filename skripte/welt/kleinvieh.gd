class_name Kleinvieh
extends Node3D
## Ein paar Tauben oder Ratten, die picken und schnüffeln, bis Fistus kommt. Dann ist die Hölle los.
## Tauben fliegen auf und landen später wieder, Ratten flitzen ins Loch und trauen sich nach einer Weile heraus.

const TOENE := {"taube": [Color("#6a7288"), Color("#8a8f9c"), Color("#c8c4bc")], "ratte": [Color("#5a4a48"), Color("#6e5c54"), Color("#8a8480")]}

var art := "taube"
var anzahl := 5
var umkreis := 1.1
## Wohin die Ratten laufen, von hier aus gesehen: ein Loch in der nächsten Wand
var loch := Vector3.INF
var weg := 0.0
var _uhr := 0.0
var _tor: Node3D
var _tiere: Array[Node3D] = []
var _plaetze: Array[Vector3] = []


static func neu(art_: String, ort: Vector3, anzahl_: int) -> Kleinvieh:
	var k := Kleinvieh.new()
	k.art = art_
	k.position = ort
	k.anzahl = anzahl_
	return k


func _ready() -> void:
	add_to_group("kleinvieh")
	for i in anzahl:
		var t := Node3D.new()
		var w := i * 2.4
		_plaetze.append(Vector3(cos(w), 0, sin(w)) * umkreis * sqrt((i + 0.6) / anzahl))
		t.position = _plaetze[i]
		t.rotation.y = i * 1.7
		add_child(t)
		var saat: int = i % 3
		Kulisse.haenge_an(t, Kulisse.hole("%s_%d" % [art, saat], 40 + saat, (_male_taube if art == "taube" else _male_ratte).bind(TOENE[art][saat])))
		_tiere.append(t)


func _physics_process(delta: float) -> void:
	var f := Spiel.fistus
	if f == null:
		return
	var weit := f.global_position.distance_to(global_position)
	if weit > 26.0:
		return
	_uhr += delta
	if art == "ratte" and loch == Vector3.INF:
		_nage_loch()
	if weg <= 0.0:
		if weit < umkreis + (2.2 if f.velocity.length() > 2.5 else 1.3):
			scheuche_auf()
		else:
			_pickt()
		return
	weg += delta
	var ruhe := Werte.zahl("welt", "kleinvieh.weg")
	if weg > ruhe and weit > umkreis + 4.0:
		weg = 0.0
		for i in anzahl:
			_tiere[i].visible = true
			_tiere[i].position = _plaetze[i]
			_tiere[i].rotation = Vector3(0, i * 1.7, 0)
		return
	if weg < 3.2:
		_flieht(delta)


## Alle auf einmal weg. Gibt es auch, wenn etwas dazwischenfliegt.
func scheuche_auf() -> void:
	weg = 0.001
	Ton.spiele("tauben_flattern" if art == "taube" else "ratten_quieken", global_position)
	if art == "taube":
		Blut._wolke(global_position + Vector3.UP * 0.5, Vector3.UP, 10, Color("#d8dce4"), 0.03)


## Die nächste Wand in Bodennähe bekommt ein Mauseloch, nur etwas größer
func _nage_loch() -> void:
	var raum := get_world_3d().direct_space_state
	loch = Vector3(2.5, 0, 0)
	var kurz := 7.0
	for i in 16:
		var hin := Vector3.FORWARD.rotated(Vector3.UP, TAU * i / 16.0)
		var frage := PhysicsRayQueryParameters3D.create(global_position + Vector3.UP * 0.12, global_position + Vector3.UP * 0.12 + hin * kurz, Kaempfer.EBENE_WELT)
		var wand := raum.intersect_ray(frage)
		if wand.is_empty() or absf(wand.normal.y) > 0.1:
			continue
		kurz = global_position.distance_to(wand.position)
		loch = to_local(wand.position) * Vector3(1, 0, 1)
		var n: Vector3 = wand.normal
		if _tor == null:
			_tor = Node3D.new()
			add_child(_tor)
			Kulisse.haenge_an(_tor, Kulisse.hole("rattenloch", 3, _male_loch))
		_tor.position = loch
		_tor.rotation.y = atan2(-n.x, -n.z)


func _pickt() -> void:
	for i in anzahl:
		var t := _tiere[i]
		var takt := fmod(_uhr * 0.9 + i * 0.37, 3.0)
		# Drei kurze Pickser, dann schaut es sich um
		t.rotation.x = -0.5 * absf(sin(takt * PI * 3.0)) if takt < 1.0 else 0.0
		t.rotation.y = i * 1.7 + (sin(floorf(takt * 2.0) * 2.1 + i) * 0.9 if takt >= 1.0 else 0.0)


func _flieht(delta: float) -> void:
	for i in anzahl:
		var t := _tiere[i]
		if art == "taube":
			var w := i * 2.4 + 0.6
			var hin := Vector3(cos(w) * 2.6, 3.2 + 0.5 * (i % 3), sin(w) * 2.6)
			t.position += hin * delta * minf(weg * 3.0 + 0.4, 1.6)
			t.rotation = Vector3(0.5, atan2(-hin.x, -hin.z), sin(weg * 34.0 + i) * 0.5)
			t.visible = weg < 2.6
		else:
			var ab := weg - i * 0.07
			if ab < 0.0:
				continue
			var hin := loch - t.position
			if hin.length() < 0.15:
				t.visible = false
				continue
			var quer := Vector3(-hin.z, 0, hin.x).normalized() * sin(ab * 13.0 + i) * 0.7
			t.position += (hin.normalized() * 4.4 + quer) * delta
			t.rotation = Vector3(0, atan2(-hin.x, -hin.z) + sin(ab * 26.0) * 0.25, 0)


## Vorn ist -z
static func _male_taube(k: Kulisse, ton: Color) -> void:
	k.streuung = 0.08
	k.quader(Vector3(0, 0.065, 0.02), Vector3(0.085, 0.085, 0.16), ton, 0.028)
	k.quader(Vector3(0, 0.075, 0.125), Vector3(0.06, 0.02, 0.10), ton.darkened(0.35), 0.008)
	for s: float in [-1.0, 1.0]:
		k.quader(Vector3(s * 0.045, 0.085, 0.035), Vector3(0.014, 0.055, 0.14), ton.darkened(0.15), 0.006)
		k.quader(Vector3(s * 0.047, 0.10, 0.07), Vector3(0.014, 0.014, 0.05), ton.darkened(0.5))
		k.rohr(Vector3(s * 0.022, 0.0, -0.005), Vector3(s * 0.022, 0.07, 0.01), 0.005, Color("#d86a5a"), 4)
		k.quader(Vector3(s * 0.022, 0, -0.018), Vector3(0.02, 0.006, 0.035), Color("#d86a5a"))
		k.kugel(Vector3(s * 0.021, 0.192, -0.078), 0.006, Color("#f0902a"), 5)
	k.quader(Vector3(0, 0.125, -0.055), Vector3(0.05, 0.05, 0.045), Color("#4a8a72"), 0.014)
	k.quader(Vector3(0, 0.165, -0.068), Vector3(0.045, 0.05, 0.05), ton.darkened(0.2), 0.014)
	k.quader(Vector3(0, 0.178, -0.105), Vector3(0.012, 0.012, 0.03), Color("#3a3430"), 0.003)


static func _male_ratte(k: Kulisse, ton: Color) -> void:
	k.streuung = 0.08
	k.quader(Vector3(0, 0.018, 0.03), Vector3(0.075, 0.072, 0.15), ton, 0.026)
	k.quader(Vector3(0, 0.022, -0.07), Vector3(0.052, 0.050, 0.075), ton.lightened(0.05), 0.018)
	k.quader(Vector3(0, 0.026, -0.115), Vector3(0.028, 0.026, 0.035), ton.lightened(0.1), 0.010)
	k.kugel(Vector3(0, 0.040, -0.136), 0.008, Color("#e88a8a"), 5)
	for s: float in [-1.0, 1.0]:
		k.kugel(Vector3(s * 0.026, 0.078, -0.055), 0.016, Color("#d88a86"), 6)
		k.kugel(Vector3(s * 0.020, 0.055, -0.100), 0.006, Color("#120c10"), 5)
		for z: float in [-0.03, 0.08]:
			k.quader(Vector3(s * 0.034, 0, z), Vector3(0.014, 0.022, 0.03), Color("#d88a86"))
	var p := [Vector3(0, 0.035, 0.10), Vector3(0.02, 0.018, 0.17), Vector3(-0.015, 0.012, 0.23), Vector3(0.02, 0.012, 0.29)]
	for i in 3:
		k.rohr(p[i], p[i + 1], 0.007 - i * 0.0015, Color("#d88a86"), 5)


static func _male_loch(k: Kulisse) -> void:
	k.drehteil(Vector3(0, 0.05, -0.004), [[0.0, 0.10], [0.004, 0.10]], Color("#0a070a"), 12, Basis(Vector3.RIGHT, -PI / 2.0))
	k.quader(Vector3(0, 0, -0.006), Vector3(0.20, 0.05, 0.004), Color("#0a070a"))
	for i in 6:
		k.quader(Vector3(-0.15 + i * 0.055, 0, -0.05 - 0.03 * (i % 3)), Vector3.ONE * (0.012 + 0.006 * (i % 2)), Color("#9a8c80"), 0.0, i * 31.0)
