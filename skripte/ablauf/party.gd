class_name Party
extends Node
## Schlussparty: Außenkamera hinter Fistus, er kann nur gehen und tanzen. Nichts tut mehr weh.

signal vorbei

const KENNUNG := "party"
const HINTER := 4.0

var rest := 0.0
var tanzt := false
var _kamera: Camera3D
var _dreh := 0.0
var _hoch := 0.35


func _ready() -> void:
	rest = Werte.zahl("szenen", "dauer.party")
	var f := Spiel.fistus
	f.brich_ab()
	f.angriffe.lass_los()
	f.schutz_zeit = 999.0
	for n: Node in [f, f.angriffe, f.haende, f.unfug, Spiel.zone.krawatte]:
		n.set_physics_process(false)
		n.set_process(false)
		n.set_process_unhandled_input(false)
	f.figur.ohne_kopf(false)
	f.figur.halte_oben("")
	f.ich.active = false
	Spiel.koerper.steht_still = true
	Spiel.zone.anzeige.visible = false
	_kamera = Camera3D.new()
	_kamera.fov = 62.0
	_kamera.cull_mask = Aussehen.AUSSEN
	Spiel.zone.add_child(_kamera)
	_kamera.make_current()
	_stelle_kamera()
	Ton.musik("cancan_schleife")


func _unhandled_input(e: InputEvent) -> void:
	if e is InputEventMouseMotion:
		var je := Werte.zahl("fistus", "kamera.maus") * float(Einstellungen.werte.maus)
		_dreh -= e.screen_relative.x * je
		_hoch = clampf(_hoch + e.screen_relative.y * je, 0.05, 1.1)


func _physics_process(delta: float) -> void:
	rest -= delta
	if rest <= 0.0:
		set_physics_process(false)
		Spiel.merke_gesehen(KENNUNG)
		vorbei.emit()
		return
	var f := Spiel.fistus
	tanzt = Input.is_action_pressed("ausweichen")
	var t := Input.get_vector("links", "rechts", "vor", "zurueck")
	var v := Vector3(t.x, 0, t.y).rotated(Vector3.UP, _dreh) * (0.0 if tanzt else Werte.zahl("fistus", "bewegung.gehen"))
	f.velocity = Vector3(v.x, f.velocity.y - Kaempfer.SCHWERKRAFT * delta, v.z)
	f.move_and_slide()
	if v.length() > 0.1:
		f.rotation.y = rotate_toward(f.rotation.y, atan2(-v.x, -v.z), delta * 10.0)
	if tanzt:
		f.figur.halte("tanzen_1")
	f.figur.laufe(v.length())
	# Seine Figur hängt an der Sicht, die Fistus sonst selbst nachführt
	f.sicht.global_transform = f.global_transform
	_stelle_kamera()


func _stelle_kamera() -> void:
	var ziel := Spiel.fistus.global_position + Vector3.UP * 1.3
	var weg := Vector3(0, sin(_hoch), cos(_hoch)).rotated(Vector3.UP, _dreh) * HINTER
	# In den niedrigen Räumen hinge sie sonst zwischen den Deckenplatten
	var hier := Vector2(ziel.x, ziel.z)
	if ziel.y < 3.0 and (ClubAnbauten.KLOS.has_point(hier) or ClubAnbauten.SPIEL.has_point(hier)):
		weg.y = minf(weg.y, 0.7)
	# Auf den Klos ist keine Armlänge Platz: Vor einer Wand rückt die Kamera heran
	var frage := PhysicsRayQueryParameters3D.create(ziel, ziel + weg * 1.08, Kaempfer.EBENE_WELT, [Spiel.fistus.get_rid()])
	var stoss := Spiel.fistus.get_world_3d().direct_space_state.intersect_ray(frage)
	if not stoss.is_empty():
		weg = weg.normalized() * maxf(ziel.distance_to(stoss.position) - 0.3, 0.6)
	_kamera.look_at_from_position(ziel + weg, ziel)
