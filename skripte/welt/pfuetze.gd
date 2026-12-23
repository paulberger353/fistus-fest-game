class_name Pfuetze
extends MeshInstance3D
## Gelbe Pfütze. Wer hindurchläuft, rutscht vielleicht aus. Fistus nicht.

var radius := 0.6
var farbe := Color("#d8c24a", 0.6)
var _rest := 0.0
var _drin := []


static func neu(ort: Vector3) -> Pfuetze:
	var p := Pfuetze.new()
	p.radius = Werte.spanne("fistus", "drang.pfuetze")
	p.position = ort + Vector3.UP * 0.008
	return p


func _ready() -> void:
	_rest = Werte.zahl("fistus", "drang.pfuetze_bleibt")
	var z := CylinderMesh.new()
	z.top_radius = radius
	z.bottom_radius = radius
	z.height = 0.006
	z.radial_segments = 9
	var s := StandardMaterial3D.new()
	s.albedo_color = farbe
	s.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	s.roughness = 0.1
	z.material = s
	mesh = z
	# Sie breitet sich aus, statt fertig dazuliegen
	scale = Vector3(0.12, 1, 0.12)
	create_tween().tween_property(self, "scale", Vector3.ONE, 1.1).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)


func _physics_process(delta: float) -> void:
	_rest -= delta
	if _rest <= 0.0:
		queue_free()
		return
	for k: Kaempfer in get_tree().get_nodes_in_group("figuren"):
		var drin := not k.liegt and not k.fliegt and k.global_position.distance_to(global_position) < radius
		if drin and not k in _drin:
			_drin.append(k)
			if k.velocity.length() > 0.5 and Spiel.zufall.randf() < Werte.zahl("fistus", "drang.rutschen"):
				k.rutsche_aus()
		elif not drin:
			_drin.erase(k)
