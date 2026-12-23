class_name Loescher
extends Security
## Kommt mit dem Feuerlöscher. Erst wird gelöscht, dann gibt es Ärger.

var brand: Brennbar
var platz_nr := 0

var _loescht := 0.0
var _schaum: CPUParticles3D


func _init() -> void:
	super()
	name_text = "Security"
	stimme = "mann_tief"
	leben = Werte.zahl("figuren", "security.leben")
	leben_max = leben
	angriffe = ["security_schlag"]
	ruf = "security.schlagstock"


func _ready() -> void:
	super()
	add_to_group("loescher")
	figur.grundhaltung = "stehen"
	figur.in_hand(Sache.hole_netz("feuerloescher"), "Left", 0.36)
	sagt(Texte.zufall("security.loeschen"))


func _verhalten(delta: float) -> void:
	if wuetend or brand == null:
		super(delta)
		return
	if brand.lage != Brennbar.Lage.BRENNT:
		_fertig()
		return
	var ort := brand.feuer.global_position
	var seite := Vector3(1.0 if platz_nr % 2 == 0 else -1.0, 0, 0)
	if abstand_vom(ort) > Werte.zahl("welt", "feuer.umkreis") + 1.6:
		laufe_zu(ort + seite * 0.8, Werte.zahl("figuren", "tempo.gegner"))
		return
	stehe()
	schaue_zu(ort, delta)
	if _loescht <= 0.0:
		figur.halte_oben("loeschen", "oben")
		Ton.spiele("feuerloescher", global_position, "einrichtung")
		_schaeume(true)
	_loescht += delta
	if _loescht >= Werte.zahl("welt", "feuer.security_loescht"):
		brand.loesche()


## Der Nächste brennt vielleicht noch, sonst knöpfen sie sich Fistus vor.
func _fertig() -> void:
	_loescht = 0.0
	_schaeume(false)
	figur.halte_oben("")
	brand = null
	for b: Brennbar in get_tree().get_nodes_in_group("brennbar"):
		if b.lage == Brennbar.Lage.BRENNT:
			brand = b
			return
	figur.in_hand(null, "Left")
	werde_wuetend()


func _schaeume(an: bool) -> void:
	if _schaum == null:
		if not an:
			return
		_schaum = CPUParticles3D.new()
		var k := SphereMesh.new()
		k.radius = 0.09
		k.height = 0.18
		k.radial_segments = 5
		k.rings = 2
		k.material = Bau.farbe(Color("#eef2f4"), 0.25)
		_schaum.mesh = k
		_schaum.amount = 40
		_schaum.lifetime = 0.55
		_schaum.direction = Vector3(0, 0.12, -1)
		_schaum.spread = 11.0
		_schaum.initial_velocity_min = 4.0
		_schaum.initial_velocity_max = 5.5
		_schaum.gravity = Vector3(0, -2.5, 0)
		_schaum.scale_amount_min = 0.4
		_schaum.scale_amount_max = 1.5
		_schaum.position = Vector3(-0.2, 1.15, -0.45)
		add_child(_schaum)
	_schaum.emitting = an


func _abbrechen() -> void:
	super()
	_loescht = 0.0
	_schaeume(false)
	if figur:
		figur.halte_oben("")


## Geschlagen wird zurück, das Feuer kann warten
func werde_wuetend() -> void:
	_schaeume(false)
	if figur:
		figur.halte_oben("")
	super()
