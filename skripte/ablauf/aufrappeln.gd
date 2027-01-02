class_name Aufrappeln
extends Zwischenszene
## Nach dem Rauswurf: Fistus liegt im Müll, blinzelt in den Himmel und rappelt sich auf.
## Alles aus seinen Augen, am Ende sitzt der Blick genau dort, wo das Spiel weitergeht.

const DAUER := 3.0
## Kopf auf den Säcken im Container, Blick in den Nachthimmel
const LIEGT := Vector3(-16.95, 1.42, -11.5)
const SITZT := Vector3(-17.0, 1.95, -11.15)
## Zeit und wie weit die Lider offen sind
const LIDER := [[0.0, 0.0], [0.25, 0.0], [0.5, 0.45], [0.7, 0.0], [0.95, 0.75], [1.1, 0.0], [1.3, 1.0]]

var _kamera: Camera3D
var _liegt: Transform3D
var _sitzt: Transform3D
var _lider: Array[ColorRect] = []
var _teil := 0
## Wer hier sonst noch kopfüber drinsteckt
var _versteckt: Array[Node3D] = []


func _init() -> void:
	super()
	kennung = "aufrappeln"
	balken = false


## Neue Szenen lassen sich gleich beim ersten Mal überspringen
func darf_ueberspringen() -> bool:
	return true


func _spiele() -> void:
	var f := Spiel.fistus
	_liegt = Transform3D(Basis.from_euler(Vector3(deg_to_rad(52.0), deg_to_rad(205.0), deg_to_rad(38.0))), LIEGT)
	_sitzt = Transform3D(Basis.from_euler(Vector3(deg_to_rad(-22.0), deg_to_rad(190.0), deg_to_rad(-9.0))), SITZT)
	_kamera = Camera3D.new()
	_kamera.fov = f.kamera.fov
	_kamera.near = f.kamera.near
	_kamera.cull_mask = f.kamera.cull_mask
	add_child(_kamera)
	_kamera.global_transform = _liegt
	_kamera.make_current()
	# Sein Körper steht schon draußen, das Bild kommt aber noch aus dem Container
	f.visible = false
	_versteckt = Abgangsort.verstecke(get_tree(), Vector3(LIEGT.x, 0, LIEGT.z))
	_lege_muell()
	for oben: bool in [true, false]:
		var l := ColorRect.new()
		l.color = Color("#0a0508")
		l.mouse_filter = Control.MOUSE_FILTER_IGNORE
		l.anchor_right = 1.0
		l.anchor_top = 0.0 if oben else 0.5
		l.anchor_bottom = 0.5 if oben else 1.0
		flaeche.add_child(l)
		_lider.append(l)
	Ton.stimme(f, "seufzen")


func _schritt(_delta: float) -> void:
	_blinzle(_offen(zeit))
	var auf := smoothstep(1.3, 2.1, zeit)
	var raus := smoothstep(2.05, DAUER, zeit)
	var ziel := Spiel.fistus.kamera.global_transform
	# Der Kopf schwankt, solange er noch liegt
	var t := _liegt.rotated_local(Vector3.BACK, sin(zeit * 2.6) * 0.05).interpolate_with(_sitzt, auf).interpolate_with(ziel, raus)
	# Über den Rand geht es mit einem kleinen Hopser
	t.origin.y += sin(raus * PI) * 0.22
	_kamera.global_transform = t
	if _teil == 0 and zeit >= 1.35:
		_teil = 1
		Ton.spiele("knie_knackt")
	elif _teil == 1 and zeit >= 2.1:
		_teil = 2
		Ton.spiele("container_deckel")
	if zeit >= DAUER:
		ende()


## Säcke, Pappe und Flaschen rund um den Kopf, von unten und von den Seiten ins Bild
func _lege_muell() -> void:
	var k := Kulisse.new(23)
	for s: Array in [[Vector3(-0.62, -0.5, -0.62), 0.27, "#2b2934"], [Vector3(0.66, -0.46, -0.6), 0.29, "#3a4a5a"], [Vector3(0.02, -0.72, -0.74), 0.24, "#33303c"], [Vector3(-0.95, 0.05, -0.75), 0.25, "#33303c"]]:
		Feinbau.muellsack(k, _liegt * (s[0] as Vector3) - Vector3.UP * 0.2, s[1], Color(s[2]))
	Feinbau.karton(k, _liegt * Vector3(0.95, 0.12, -0.9) - Vector3.UP * 0.12, Vector3(0.34, 0.26, 0.3), 25.0)
	Feinbau.flasche(k, _liegt * Vector3(-0.3, -0.42, -0.6), Color("#3f6a34"))
	k.becher(_liegt * Vector3(0.3, -0.36, -0.56), Color("#c4262c"), true, 40.0)
	var haufen := Node3D.new()
	add_child(haufen)
	Kulisse.haenge_an(haufen, k.netze(), false)


static func _offen(t: float) -> float:
	for i in range(1, LIDER.size()):
		if t < LIDER[i][0]:
			return lerpf(LIDER[i - 1][1], LIDER[i][1], smoothstep(LIDER[i - 1][0], LIDER[i][0], t))
	return 1.0


func _blinzle(offen: float) -> void:
	_lider[0].anchor_bottom = 0.5 * (1.0 - offen)
	_lider[1].anchor_top = 0.5 + 0.5 * offen


func _ergebnis() -> void:
	Spiel.fistus.visible = true
	for k: Variant in _versteckt:
		if is_instance_valid(k):
			k.visible = true
	Spiel.fistus.kamera.make_current()
