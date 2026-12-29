class_name Winge
extends Node3D
## Der Wirt im Imbisswagen, nur fürs Auge: wendet Würste, trinkt Bier und schwankt dabei.
## Er ruft von selbst und lässt sich beleidigen. Wer ihn über die Theke trifft, bringt ihn nur ins Schwanken.

## Sekunden am Grill und an der Klappe
const GRILLT := 7.0
const SCHAUT := 5.5
const TRINKT_NACH := 1.2
const TRINKDAUER := 2.8

var figur: Figur
var stimme := "winge"
var am_grill := true
var _zeit := 0.0
var _uhr := 0.0
var _wende := 0.0
var _getrunken := false
var _ruft := 3.0
var _wuerste: Array[Node3D] = []


static func neu() -> Winge:
	return Winge.new()


func _ready() -> void:
	add_to_group("beschimpfbar")
	figur = Figur.spielfigur("winge")
	figur.rotation.y = _ziel()
	add_child(figur)
	Einstecker.an(self, figur, Einstecker.Art.SITZT, "winge.geschlagen")
	figur.in_hand(Sache.hole_netz("flasche_braun"), "Left", 0.08)
	# Eigene Würste auf dem Rost, damit sich beim Wenden etwas bewegt
	for i in 3:
		var w := Bau.klotz(Vector3.ZERO, Vector3(0.18, 0.045, 0.045), [Color("#a5552e"), Color("#8a4326"), Color("#c0693a")][i])
		w.position = _platz(i)
		add_child(w)
		_wuerste.append(w)
	add_child(_rauch())


func kopf() -> Vector3:
	return global_position + Vector3.UP * 1.75


func beleidigt() -> void:
	_ruft = Werte.spanne("figuren", "winge.ruft")
	Ereignisse.sprechblase.emit(self, Texte.zufall("winge.beleidigt"), 0.0)


func _rufe(delta: float) -> void:
	_ruft -= delta
	if _ruft > 0.0 or Spiel.fistus == null or Spiel.szene != null or not Spiel.fistus.global_position.distance_to(global_position) < Werte.zahl("figuren", "winge.weit"):
		return
	_ruft = Werte.spanne("figuren", "winge.ruft")
	Ereignisse.sprechblase.emit(self, Texte.zufall("winge"), 0.0)


func _process(delta: float) -> void:
	_rufe(delta)
	_uhr += delta
	_zeit += delta
	figur.laufe(0.0)
	# Schwankt aus den Füßen heraus, die Hüfte gleicht nie ganz aus
	figur.rotation.z = 0.055 * sin(_uhr * 1.05) + 0.025 * sin(_uhr * 2.3)
	figur.rotation.x = 0.035 * sin(_uhr * 0.8 + 1.0)
	figur.position.x = 0.05 * sin(_uhr * 1.05)
	figur.rotation.y = lerp_angle(figur.rotation.y, _ziel(), minf(delta * 4.0, 1.0))
	if am_grill:
		_wende -= delta
		if _wende <= 0.0 and _zeit > 0.8:
			_wende = 1.7
			figur.spiele("benutzen", 1.3, "oben")
			_wirf_wurst(_wuerste[randi() % _wuerste.size()])
		if _zeit > GRILLT:
			_wechsle()
	else:
		if not _getrunken and _zeit > TRINKT_NACH:
			_getrunken = true
			figur.spiele("trinken", TRINKDAUER, "oben")
		if _zeit > SCHAUT:
			_wechsle()


func _wechsle() -> void:
	am_grill = not am_grill
	_zeit = 0.0
	_getrunken = false


## Grill an der Rückwand, Klappe zur Straße hin
func _ziel() -> float:
	return deg_to_rad(-48.0) if am_grill else deg_to_rad(80.0)


func _platz(i: int) -> Vector3:
	return Vector3(0.56 + 0.05 * i, 1.29 - position.y, -0.42 - 0.17 * i)


func _wirf_wurst(w: Node3D) -> void:
	var y := 1.29 - position.y
	var t := create_tween()
	t.tween_interval(0.45)
	t.tween_property(w, "position:y", y + 0.22, 0.22).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
	t.parallel().tween_property(w, "rotation:x", w.rotation.x + PI, 0.44)
	t.tween_property(w, "position:y", y, 0.22).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)


func _rauch() -> CPUParticles3D:
	var r := CPUParticles3D.new()
	r.amount = 10
	r.lifetime = 1.8
	r.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	r.emission_box_extents = Vector3(0.18, 0.02, 0.35)
	r.direction = Vector3.UP
	r.spread = 12.0
	r.gravity = Vector3.ZERO
	r.initial_velocity_min = 0.25
	r.initial_velocity_max = 0.4
	r.scale_amount_min = 0.5
	r.scale_amount_max = 1.2
	var k := SphereMesh.new()
	k.radius = 0.05
	k.height = 0.1
	k.radial_segments = 6
	k.rings = 3
	var m := StandardMaterial3D.new()
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.albedo_color = Color(0.85, 0.82, 0.8, 0.16)
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	k.material = m
	r.mesh = k
	r.position = Vector3(0.65, 1.34 - position.y, -0.62 - position.z)
	return r
