class_name Klotaufe
extends Node3D
## Niederlage im Club: Zwei Securitys tunken Fistus kopfüber in die Schüssel und spülen, seine Beine zappeln.

## Mitte der Schüssel
const SCHUESSEL := Vector3(0, 0, -0.75)
## So hoch hängt er zu welcher Zeit über der tiefsten Stelle
const HOEHE := [[0.0, 0.18], [0.33, 0.24], [0.5, 0.0], [1.33, 0.0], [1.6, 0.22], [1.77, 0.24], [1.93, 0.0]]
const PLATSCHT := [0.48, 1.91]
const SPUELT := 2.2
## Danach lassen sie los, er bleibt von allein stecken
const LOS := 3.1

var fistus: Figur
var leute: Array[Figur] = []

var _uhr := 0.0
var _wasser: MeshInstance3D
var _spritzer: CPUParticles3D


func _ready() -> void:
	leute[0].spiele("eintunken_links")
	leute[1].spiele("eintunken_rechts")
	var stoff := StandardMaterial3D.new()
	stoff.albedo_color = Color("#9fd4e4")
	stoff.roughness = 0.2
	stoff.emission_enabled = true
	stoff.emission = Color("#3f7f94")
	stoff.emission_energy_multiplier = 0.4
	var scheibe := CylinderMesh.new()
	scheibe.top_radius = 0.22
	scheibe.bottom_radius = 0.22
	scheibe.height = 0.01
	scheibe.radial_segments = 9
	_wasser = MeshInstance3D.new()
	_wasser.mesh = scheibe
	_wasser.material_override = stoff
	add_child(_wasser)
	_spritzer = CPUParticles3D.new()
	var tropfen := BoxMesh.new()
	tropfen.size = Vector3(0.022, 0.05, 0.022)
	tropfen.material = stoff
	_spritzer.mesh = tropfen
	_spritzer.position = SCHUESSEL + Vector3.UP * 0.42
	_spritzer.emitting = false
	_spritzer.one_shot = true
	_spritzer.explosiveness = 0.9
	_spritzer.amount = 46
	_spritzer.lifetime = 0.75
	_spritzer.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	_spritzer.emission_sphere_radius = 0.16
	_spritzer.direction = Vector3.UP
	_spritzer.spread = 48.0
	_spritzer.initial_velocity_min = 1.4
	_spritzer.initial_velocity_max = 3.2
	_spritzer.gravity = Vector3(0, -9.0, 0)
	_spritzer.scale_amount_min = 0.5
	_spritzer.scale_amount_max = 1.3
	add_child(_spritzer)
	setze(0.0)


func _process(delta: float) -> void:
	setze(_uhr + delta)


## Alles auf diesen Zeitpunkt
func setze(zeit: float) -> void:
	for p: float in PLATSCHT:
		if _uhr < p and zeit >= p:
			_spritzer.restart()
			Ton.spiele("platschen")
	if _uhr < SPUELT and zeit >= SPUELT:
		Ton.spiele("klospuelung")
		_spritzer.restart()
	_uhr = zeit
	# Losgelassen kippt er gegen den Spülkasten
	var kippt := smoothstep(LOS, LOS + 0.5, _uhr)
	var kopf := SCHUESSEL + Vector3(0.0, 0.26 + hoehe(_uhr), 0.0)
	var lage := Basis(Vector3.RIGHT, PI - kippt * 0.12) * Basis(Vector3.UP, sin(_uhr * 7.0) * 0.06)
	fistus.transform = Transform3D(lage, kopf - lage * Vector3(0, 1.84, 0))
	# Beim Spülen steigt das Wasser im Kreis bis zum Rand und läuft wieder ab
	var steigt := clampf((_uhr - SPUELT) / 0.6, 0.0, 1.0) * clampf((SPUELT + 2.2 - _uhr) / 0.9, 0.0, 1.0)
	_wasser.position = SCHUESSEL + Vector3(0, 0.31 + 0.095 * steigt, 0)
	_wasser.rotation = Vector3(0.05 * steigt, -_uhr * 9.0 * steigt, 0)
	_wasser.scale = Vector3(1.0 + 0.22 * steigt, 1.0, 1.0 + 0.22 * steigt)


static func hoehe(zeit: float) -> float:
	for i in range(1, HOEHE.size()):
		if zeit < HOEHE[i][0]:
			return lerpf(HOEHE[i - 1][1], HOEHE[i][1], smoothstep(HOEHE[i - 1][0], HOEHE[i][0], zeit))
	return HOEHE[-1][1]
