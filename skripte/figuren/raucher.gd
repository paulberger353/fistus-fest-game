class_name Raucher
extends Gast
## Steht in der Chill-Ecke neben der Bong und raucht ohne Pause. Rote, geschwollene Augen, Mütze in Rot, Gold und Grün.
## Sonst ist er ein Meckerer wie andere auch: Er wehrt sich nur mit Worten.

var _bis_zum_zug := 1.0
var _bis_zum_qualm := -1.0
var _qualm: CPUParticles3D


static func neuer() -> Raucher:
	var r := Raucher.new()
	r.art = "meckerer"
	r.kennung = "raucher"
	r.leben = Werte.zahl("figuren", "meckerer.leben")
	r.leben_max = r.leben
	r.stimme = "raucher"
	r.kaempft = false
	r.steht_fest = true
	r.nimm_platzhalter()
	return r


func _ready() -> void:
	super()
	sache = Sache.neu("joint")
	_qualm = _baue_qualm()
	add_child(_qualm)


func _process(delta: float) -> void:
	super(delta)
	if _bis_zum_qualm > 0.0:
		_bis_zum_qualm -= delta
		if _bis_zum_qualm <= 0.0 and not liegt:
			_qualm.restart()
			_qualm.emitting = true


func _verhalten(delta: float) -> void:
	super(delta)
	if tut != Tut.ALLTAG or wuetend:
		return
	_bis_zum_zug -= delta
	if _bis_zum_zug <= 0.0 and raucht():
		_bis_zum_zug = Werte.spanne("figuren", "raucher.zug")
		_bis_zum_qualm = 1.5
		figur.spiele("rauchen", Werte.zahl("figuren", "raucher.dauer"), "oben")


## Ohne Joint in der Hand gibt es nichts zu ziehen
func raucht() -> bool:
	return sache != null and sache.art == "joint"


func _baue_qualm() -> CPUParticles3D:
	var q := CPUParticles3D.new()
	q.emitting = false
	q.one_shot = true
	q.explosiveness = 0.55
	q.amount = 14
	q.lifetime = 2.6
	q.direction = Vector3(0, 0.45, -1)
	q.spread = 16.0
	q.gravity = Vector3(0, 0.12, 0)
	q.initial_velocity_min = 0.25
	q.initial_velocity_max = 0.6
	q.damping_min = 0.2
	q.damping_max = 0.3
	q.scale_amount_min = 0.9
	q.scale_amount_max = 2.2
	var k := SphereMesh.new()
	k.radius = 0.06
	k.height = 0.12
	k.radial_segments = 6
	k.rings = 3
	var m := StandardMaterial3D.new()
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.albedo_color = Color(0.86, 0.86, 0.84, 0.17)
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	k.material = m
	q.mesh = k
	q.position = Vector3(0, 1.62, -0.18)
	return q
