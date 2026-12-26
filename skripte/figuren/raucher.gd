class_name Raucher
extends Gast
## Harry, der Dauerraucher. Steht in der Chill-Ecke neben der Bong, raucht ohne Pause und nickt alle paar Sätze im Stehen ein.
## Abgemagert, feuerrote Augen, fleckiges Unterhemd, nur ein Schuh. Er wehrt sich nur mit Worten.

## So lange vor dem Einnicken fängt er keinen neuen Satz mehr an
const STILL_DAVOR := 7.0
## Ab diesem Teil der Bewegung ist er wieder wach und redet weiter
const WACH_AB := 0.84
## Hier schreckt er hoch
const SCHRECK_AB := 0.7

var _bis_zum_zug := 1.0
var _bis_zum_qualm := -1.0
var _qualm: CPUParticles3D
var _bis_zum_einnicken := 0.0
var _nickt := 0.0
var _weiter := false
var _stumm := false
var _aua := 0.0


static func neuer() -> Raucher:
	var r := Raucher.new()
	r.art = "meckerer"
	r.kennung = "raucher"
	r.leben = Werte.zahl("figuren", "meckerer.leben")
	r.leben_max = r.leben
	r.stimme = "raucher"
	r.kaempft = false
	r.steht_fest = true
	r.name_text = "Harry"
	r.sache_seite = "Left"
	r.redet = "harry"
	r.sprueche = "harry"
	r.nimm_platzhalter()
	return r


func _ready() -> void:
	super()
	sache = Sache.neu("joint")
	_bis_zum_einnicken = Werte.spanne("figuren", "raucher.einnicken")
	_qualm = baue_qualm()
	add_child(_qualm)


func _process(delta: float) -> void:
	super(delta)
	if _bis_zum_qualm > 0.0:
		_bis_zum_qualm -= delta
		if _bis_zum_qualm <= 0.0 and not liegt:
			_qualm.global_position = _mund()
			_qualm.restart()
			_qualm.emitting = true


func _verhalten(delta: float) -> void:
	_aua -= delta
	_nicke(delta)
	super(delta)
	if tut != Tut.ALLTAG or wuetend or nickt():
		return
	_bis_zum_zug -= delta
	if _bis_zum_zug <= 0.0 and raucht():
		_bis_zum_zug = Werte.spanne("figuren", "raucher.zug")
		_bis_zum_qualm = 1.5
		figur.spiele("rauchen", Werte.zahl("figuren", "raucher.dauer"), "oben")


func nickt() -> bool:
	return _nickt > 0.0


## Sackt im Stehen zusammen, schreckt hoch und redet weiter, als wäre nichts gewesen
func _nicke(delta: float) -> void:
	if tut != Tut.ALLTAG or taumel_zeit > 0.0:
		# Wer ihn im Schlaf anmacht, weckt ihn
		if nickt() and taumel_zeit <= 0.0 and _nickt > Bewegungen.laenge("einnicken") * (1.0 - SCHRECK_AB):
			figur.spiele("einnicken", 0.0, "", SCHRECK_AB)
		_nickt = 0.0
		return
	_bis_zum_einnicken -= delta
	if nickt():
		_nickt -= delta
		if _nickt > Bewegungen.laenge("einnicken") * (1.0 - WACH_AB):
			_redepause = maxf(_redepause, 0.1)
		elif _weiter:
			_weiter = false
			_redepause = 0.0
		return
	if _bis_zum_einnicken < STILL_DAVOR:
		_redepause = maxf(_redepause, 0.1)
	if _bis_zum_einnicken <= 0.0 and huepft <= 0.0:
		_bis_zum_einnicken = Werte.spanne("figuren", "raucher.einnicken")
		_nickt = Bewegungen.laenge("einnicken")
		_weiter = true
		figur.spiele("einnicken")


## Den Joint nimmt ihm jemand ab
func beklaut(was: String) -> void:
	if liegt:
		return
	sagt(Texte.zufall("harry.joint_weg" if was == "joint" else "harry"))
	_reagiere(false)


func _bei_treffer(t: Treffer) -> void:
	_nickt = 0.0
	_stumm = true
	super(t)
	_stumm = false
	if not liegt and leben > 0.0 and _aua <= 0.0:
		_aua = 3.0
		sagt(Texte.zufall("harry.getroffen"))


## Beim Treffer kommt nur sein eigener Satz
func _reagiere(spricht := true, heult := false) -> void:
	super(spricht and not _stumm, heult)


## Knapp vor den Lippen, der Kopf hängt mal so, mal so
func _mund() -> Vector3:
	var s := figur.skelett
	var kopf := s.global_transform * s.get_bone_global_pose(s.find_bone("Head"))
	return kopf.origin + global_basis.orthonormalized() * Vector3(0, 0.02, -0.17)


## Ohne Joint in der Hand gibt es nichts zu ziehen
func raucht() -> bool:
	return sache != null and sache.art == "joint"


## Rauchwolke aus dem Mund, auch für die rauchenden Gäste
static func baue_qualm() -> CPUParticles3D:
	var q := CPUParticles3D.new()
	q.emitting = false
	q.one_shot = true
	# Alle zugleich, wer noch auf seinen Start wartet, stünde als schwarzer Fleck vor dem Gesicht
	q.explosiveness = 1.0
	q.amount = 64
	q.lifetime = 2.6
	q.lifetime_randomness = 0.35
	q.direction = Vector3(0, 0.12, -1)
	q.spread = 11.0
	q.gravity = Vector3(0, 0.13, 0)
	q.initial_velocity_min = 0.12
	q.initial_velocity_max = 1.05
	q.damping_min = 0.3
	q.damping_max = 0.55
	q.angle_min = 0.0
	q.angle_max = 360.0
	q.scale_amount_min = 0.7
	q.scale_amount_max = 1.5
	# Kommt dünn aus dem Mund, geht auf und verweht
	var auf := Curve.new()
	auf.max_value = 4.0
	auf.add_point(Vector2(0.0, 0.35))
	auf.add_point(Vector2(0.35, 1.3))
	auf.add_point(Vector2(1.0, 3.6))
	q.scale_amount_curve = auf
	var weg := Gradient.new()
	weg.offsets = PackedFloat32Array([0.0, 0.12, 0.45, 1.0])
	weg.colors = PackedColorArray([Color(1, 1, 1, 0.0), Color(1, 1, 1, 0.13), Color(1, 1, 1, 0.055), Color(1, 1, 1, 0.0)])
	q.color_ramp = weg
	var k := QuadMesh.new()
	k.size = Vector2(0.075, 0.075)
	var weich := GradientTexture2D.new()
	weich.width = 64
	weich.height = 64
	weich.fill = GradientTexture2D.FILL_RADIAL
	weich.fill_from = Vector2(0.5, 0.5)
	weich.fill_to = Vector2(0.5, 0.0)
	weich.gradient = Gradient.new()
	weich.gradient.offsets = PackedFloat32Array([0.0, 1.0])
	weich.gradient.colors = PackedColorArray([Color.WHITE, Color(1, 1, 1, 0.0)])
	var m := StandardMaterial3D.new()
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.albedo_color = Color(0.86, 0.86, 0.84)
	m.albedo_texture = weich
	m.vertex_color_use_as_albedo = true
	m.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	k.material = m
	q.mesh = k
	return q
