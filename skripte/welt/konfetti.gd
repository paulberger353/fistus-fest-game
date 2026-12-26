class_name Konfetti
## Einmal Konfetti mit Geräusch, etwa für falsche Ingos und Ostereier


static func platze(ort: Vector3, farben: Array[Color] = [Color("#ff3fae")]) -> void:
	# Beim Zonenwechsel ist die Zone schon weg
	if Spiel.zone == null:
		return
	Ton.spiele("konfetti_platzt", ort)
	var vorlage := Sache.hole_netz("konfetti")
	for ton in farben:
		var k := CPUParticles3D.new()
		k.one_shot = true
		k.explosiveness = 1.0
		k.amount = maxi(12, 40 / farben.size())
		k.lifetime = 1.4
		k.direction = Vector3.UP
		k.spread = 60.0
		# Papier segelt, mit voller Schwerkraft läge es sofort unten im Bild
		k.gravity = Vector3(0, -3.5, 0)
		k.initial_velocity_min = 2.0
		k.initial_velocity_max = 5.0
		k.mesh = vorlage.mesh
		k.material_override = Bau.farbe(ton, 1.0)
		Spiel.zone.add_child(k)
		k.global_position = ort
		k.finished.connect(k.queue_free)
		k.emitting = true
	vorlage.free()
