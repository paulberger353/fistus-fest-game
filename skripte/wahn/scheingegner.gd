class_name Scheingegner
extends CharacterBody3D
## Eingebildeter Angreifer: sieht echt aus, schlägt ohne zu verletzen und zerplatzt beim ersten Treffer.
## Er ist kein Kaempfer: kein Platz im Angriffskreis, keine Punkte, keine Beute, kein Wahnsinn.

const TEMPO := 3.2
const FARBEN: Array[Color] = [Color("#ff3fae"), Color("#f0c24a"), Color("#2fb8b0"), Color("#8fc43a")]

var stimme := "mann_tief"
var figur: Figur
var rest := 0.0
var bunt := false
var zerplatzt := false

var _pause := 0.6
var _schlag := -1.0


static func neu(ort: Vector3, dauer: float, bunt_ := false) -> Scheingegner:
	var s := Scheingegner.new()
	s.position = ort
	s.rest = dauer
	s.bunt = bunt_
	return s


func _ready() -> void:
	add_to_group("scheingegner")
	collision_layer = Kaempfer.EBENE_FIGUREN
	collision_mask = Kaempfer.EBENE_WELT
	var form := CollisionShape3D.new()
	var kapsel := CapsuleShape3D.new()
	kapsel.radius = 0.32
	kapsel.height = 1.8
	form.shape = kapsel
	form.position.y = 0.9
	add_child(form)
	figur = Figur.spielfigur("gast_%02d" % randi_range(1, 24), Color.from_hsv(randf(), 0.45, 0.6))
	add_child(figur)
	if bunt:
		var m := ShaderMaterial.new()
		m.shader = load("res://shader/schimmer.gdshader")
		for n: MeshInstance3D in figur.skelett.find_children("*", "MeshInstance3D", true, false):
			n.material_overlay = m


func mitte() -> Vector3:
	return global_position + Vector3.UP * 1.1


func kopf() -> Vector3:
	return global_position + Vector3.UP * 1.9


## Der Schlag von Fistus geht ins Leere, deshalb zählt er nicht.
func nimm_treffer(_t: Treffer) -> bool:
	platze()
	return false


func platze() -> void:
	if zerplatzt:
		return
	zerplatzt = true
	if is_inside_tree():
		Konfetti.platze(mitte(), FARBEN)
	collision_layer = 0
	queue_free()


func _physics_process(delta: float) -> void:
	var f := Spiel.fistus
	rest -= delta
	if rest <= 0.0:
		platze()
		return
	if f == null:
		return
	var weg := f.global_position - global_position
	weg.y = 0.0
	var weit := weg.length()
	rotation.y = rotate_toward(rotation.y, atan2(-weg.x, -weg.z), delta * 9.0)
	_pause -= delta
	var tempo := Vector3.ZERO
	if _schlag >= 0.0:
		_schlag -= delta
		if _schlag < 0.0:
			_pause = randf_range(0.8, 1.6)
			figur.schlage_durch("schlag_rechts")
			if weit < 1.9 and not f.ausweicht():
				# Es klatscht und wackelt, tut aber nicht weh
				Ton.spiele("schlag_leicht", global_position)
				Ereignisse.wucht.emit(0.0, 0.25)
	elif weit > 1.4:
		tempo = weg.normalized() * TEMPO
	elif _pause <= 0.0:
		_schlag = 0.5
		figur.hole_aus("schlag_rechts", _schlag)
		Ton.stimme(self, "ausholen")
	velocity = Vector3(tempo.x, velocity.y - Kaempfer.SCHWERKRAFT * delta, tempo.z)
	move_and_slide()
	if _schlag < 0.0:
		figur.laufe(tempo.length())
