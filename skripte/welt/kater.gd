class_name Kater
extends Benutzbar
## Herr Schnurres hockt in jeder Zone in einem anderen Karton. Streicheln tut gut, beim vierten Mal gibt es etwas dazu.

const KENNUNG := "kater_%d"

var nummer := 1
var _schwanz: Node3D
var _kopf: Node3D
var _uhr := 0.0
var _schnurrt := 0.0
## So lange tut Streicheln nur noch der Seele gut
var _satt := 0.0


static func in_zone(nummer_: int, ort: Vector3, dreh := 0.0) -> Kater:
	var k := Kater.new()
	k.nummer = nummer_
	k.name = "Kater"
	k.wort = Texte.text("wort.streicheln")
	k.position = ort
	k.rotation_degrees.y = dreh
	k.hoehe = 0.15
	k.ragt = 0.4
	return k


func _ready() -> void:
	super()
	Kulisse.haenge_an(self, Kulisse.hole("kater_karton", 9, _male_karton), true)
	add_child(Vorrat.huerde(0.26, 0.6))
	_kopf = Node3D.new()
	_kopf.position = Vector3(0, 0.33, -0.10)
	add_child(_kopf)
	Kulisse.haenge_an(_kopf, Kulisse.hole("kater_kopf", 9, _male_kopf))
	_schwanz = Node3D.new()
	_schwanz.position = Vector3(0.13, 0.24, 0.16)
	add_child(_schwanz)
	Kulisse.haenge_an(_schwanz, Kulisse.hole("kater_schwanz", 9, _male_schwanz))
	benutzt.connect(func() -> void: Spiel.fistus.haende.greife(0.9, _gestreichelt))


func _gestreichelt() -> void:
	Ton.spiele("kater_schnurrt", global_position)
	_schnurrt = 3.0
	if _satt <= 0.0:
		_satt = Werte.zahl("welt", "kater.pause")
		Spiel.koerper.leben = minf(Spiel.koerper.leben + Werte.zahl("welt", "kater.heilt"), Werte.zahl("fistus", "leben.start"))
	var liste: Array = Spiel.stand.dauerhaft.get_or_add("kater", [])
	if liste.any(func(n: Variant) -> bool: return int(n) == nummer):
		Spiel.fistus.sagt(Texte.zufall("fistus.kater"))
		return
	liste.append(nummer)
	Ereignisse.schandtat.emit("kater", global_position, null)
	if liste.size() >= 4:
		Spiel.fistus.sagt(Texte.text("fistus.kater_alle"))
		Konfetti.platze(global_position + Vector3.UP, [Color("#ff9a3a"), Color("#ffe08a")] as Array[Color])
	else:
		Spiel.fistus.sagt(Texte.zufall("fistus.kater"))


func _process(delta: float) -> void:
	_uhr += delta
	_schnurrt = maxf(_schnurrt - delta, 0.0)
	_satt = maxf(_satt - delta, 0.0)
	_schwanz.rotation.z = sin(_uhr * (1.4 if _schnurrt <= 0.0 else 4.0)) * 0.35
	var schaut := 0.0
	var f := Spiel.fistus
	if f and f.global_position.distance_to(global_position) < 5.0:
		var ab := to_local(f.global_position)
		schaut = clampf(atan2(-ab.x, -ab.z), -1.0, 1.0)
	_kopf.rotation = Vector3(-0.25 if _schnurrt > 0.0 else 0.0, lerp_angle(_kopf.rotation.y, schaut, minf(delta * 3.0, 1.0)), sin(_uhr * 9.0) * 0.06 if _schnurrt > 0.0 else 0.0)


static func _male_karton(k: Kulisse) -> void:
	k.streuung = 0.06
	var pappe := Color("#b08a58")
	k.quader(Vector3(0, 0, 0), Vector3(0.48, 0.015, 0.44), pappe.darkened(0.3))
	for s: float in [-1.0, 1.0]:
		k.quader(Vector3(s * 0.235, 0, 0), Vector3(0.014, 0.24, 0.44), pappe)
		k.quader(Vector3(0, 0, s * 0.215), Vector3(0.48, 0.24, 0.014), pappe.darkened(0.06))
		k.quader(Vector3(s * 0.30, 0.215, 0), Vector3(0.14, 0.012, 0.42), pappe.lightened(0.08))
	k.quader(Vector3(0, 0.07, -0.224), Vector3(0.26, 0.09, 0.004), Color("#efe6d0"), 0.0, 0.0)
	# Rücken und Decke
	k.belag = Kulisse.STOFF
	k.quader(Vector3(0, 0.03, 0.0), Vector3(0.42, 0.10, 0.38), Color("#7a3f58"), 0.03)
	k.quader(Vector3(0, 0.10, 0.05), Vector3(0.26, 0.17, 0.26), Color("#d87a2a"), 0.07)
	for i in 3:
		k.quader(Vector3(0, 0.255, -0.01 + i * 0.055), Vector3(0.17, 0.02, 0.022), Color("#8a4216"), 0.006)


static func _male_kopf(k: Kulisse) -> void:
	k.streuung = 0.05
	var fell := Color("#d87a2a")
	k.quader(Vector3(0, -0.07, 0), Vector3(0.155, 0.13, 0.125), fell, 0.035)
	k.quader(Vector3(0, -0.055, -0.066), Vector3(0.075, 0.05, 0.03), Color("#f4e4cc"), 0.014)
	k.kugel(Vector3(0, -0.008, -0.084), 0.009, Color("#d8707a"), 5)
	for s: float in [-1.0, 1.0]:
		k.drehteil(Vector3(s * 0.050, 0.045, 0.0), [[0.0, 0.034], [0.055, 0.002]], fell.darkened(0.12), 4)
		k.kugel(Vector3(s * 0.036, 0.010, -0.058), 0.017, Color("#b8e04a"), 7)
		k.quader(Vector3(s * 0.036, 0.0, -0.075), Vector3(0.006, 0.022, 0.004), Color("#120c10"))
		for i in 2:
			k.rohr(Vector3(s * 0.03, -0.025 - i * 0.012, -0.078), Vector3(s * 0.115, -0.015 - i * 0.028, -0.082), 0.0014, Color("#f4ecdc"), 3)
	for i in 3:
		k.quader(Vector3(-0.032 + i * 0.032, 0.052, -0.03), Vector3(0.012, 0.012, 0.06), Color("#8a4216"), 0.003)
	# Fliege wie der Chef
	k.quader(Vector3(-0.03, -0.095, -0.052), Vector3(0.05, 0.034, 0.014), Color("#c4242a"), 0.008, 0.0)
	k.quader(Vector3(0.03, -0.095, -0.052), Vector3(0.05, 0.034, 0.014), Color("#c4242a"), 0.008, 0.0)


static func _male_schwanz(k: Kulisse) -> void:
	var p := [Vector3.ZERO, Vector3(0.05, 0.08, 0.01), Vector3(0.045, 0.17, 0.0), Vector3(0.0, 0.23, -0.02)]
	for i in 3:
		k.rohr(p[i], p[i + 1], 0.020 - i * 0.003, Color("#d87a2a") if i != 1 else Color("#8a4216"), 6)
