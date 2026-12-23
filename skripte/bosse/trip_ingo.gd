class_name TripIngo
extends Gegner
## Einer der drei Ingos im Trip. Zwei zerplatzen, der dritte ist der Pappaufsteller und hält alles aus.

signal getroffen(echt: bool)

var echt := false
## So lange ist ein falscher noch Konfetti
var weg := 0.0


static func neu(echt_: bool, ort: Vector3) -> TripIngo:
	var i := TripIngo.new()
	i.echt = echt_
	i.position = ort
	i.name_text = "Ingo"
	i.stimme = "ingo"
	i.angriff_datei = "bosse"
	i.angriffe = ["trip_ingo"]
	i.ruf = "ingo.pose"
	i.gibt_auf = false
	i.nicht_packbar = true
	# Zählt nicht zum Platz im Kreis der Angreifer
	i.ist_boss = true
	return i


func _ready() -> void:
	super()
	figur = Figur.spielfigur("gast", Color("#ffe05a"), "DJ Ibiza Ingo")
	figur.scale = Vector3.ONE * 1.04
	add_child(figur)
	werde_wuetend()


func clip_fuer(_name: String) -> String:
	return "staender"


func kampftempo() -> float:
	return Werte.zahl("bosse", "ingo.tempo") * (0.9 if echt else 0.7)


func _verhalten(delta: float) -> void:
	if weg > 0.0:
		weg -= delta
		if weg <= 0.0:
			_erscheine()
		return
	super(delta)
	# Pappe hüpft steif
	if echt:
		figur.position.y = absf(sin(Time.get_ticks_msec() * 0.008)) * 0.12


func triff(name_: String) -> void:
	if echt:
		super(name_)


func nimm_treffer(t: Treffer) -> bool:
	if weg > 0.0:
		return false
	getroffen.emit(echt)
	Ereignisse.treffer.emit(t, self)
	if echt:
		Ton.spiele("pappe", global_position)
		figur.spiele("treffer_brust", 0.3)
		return true
	weg = Werte.zahl("bosse", "trip.wieder")
	_abbrechen()
	visible = false
	collision_layer = 0
	_konfetti()
	return true


func _konfetti() -> void:
	Ton.spiele("konfetti_platzt", global_position)
	var k := CPUParticles3D.new()
	k.position = mitte()
	k.one_shot = true
	k.explosiveness = 1.0
	k.amount = 40
	k.lifetime = 1.4
	k.direction = Vector3.UP
	k.spread = 80.0
	k.initial_velocity_min = 2.0
	k.initial_velocity_max = 5.0
	var m := BoxMesh.new()
	m.size = Vector3(0.07, 0.01, 0.05)
	m.material = Bau.farbe(Color("#ff3fae"), 1.0)
	k.mesh = m
	Spiel.zone.add_child(k)
	k.emitting = true
	k.finished.connect(k.queue_free)


func _erscheine() -> void:
	weg = 0.0
	visible = true
	collision_layer = EBENE_FIGUREN
	pause = 1.0


## Falsche Schläge tun nichts, davor muss niemand weglaufen
func soll_ausweichen() -> bool:
	return echt and super()
