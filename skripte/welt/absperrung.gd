class_name Absperrung
extends Node3D
## Eine Reihe Pfosten mit Band vor der Tür. Fällt ein Pfosten, liegt das Band am Boden.
## Nur Fistus stößt daran, die Schlange läuft unter dem Band durch.

const PFOSTEN := 5
const ABSTAND := 2.1

var nummer := 1

var _band: MeshInstance3D


static func neu(nummer_: int, ort: Vector3) -> Absperrung:
	var a := Absperrung.new()
	a.nummer = nummer_
	a.position = ort
	return a


func _ready() -> void:
	_band = Bau.klotz(Vector3(0, 0.9, 0), Vector3(ABSTAND * (PFOSTEN - 1), 0.06, 0.02), Color("#c2141c"))
	add_child(_band)
	for i in PFOSTEN:
		var z := Zerstoerbar.neu("absperrpfosten_%d_%d" % [nummer, i + 1], Vector3(0.16, 1.0, 0.16), int(Werte.zahl("welt", "tritte.klein")), "metall_kippt")
		z.position = Vector3((i - (PFOSTEN - 1) / 2.0) * ABSTAND, 0, 0)
		add_child(z)
		z.collision_layer = 0 if z.kaputt else Kaempfer.EBENE_FIGUREN
		z.mit(Bau.klotz(Vector3.ZERO, Vector3(0.07, 1.0, 0.07), Color("#c8a040")))
		z.zerstoert.connect(_band_faellt.bind(0.3))
		if z.kaputt:
			_band_faellt(0.0)


func _band_faellt(dauer: float) -> void:
	if dauer <= 0.0:
		_band.position.y = 0.03
		return
	var t := create_tween().set_parallel()
	t.tween_property(_band, "position:y", 0.03, dauer).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
	t.tween_property(_band, "rotation:x", 1.3, dauer)
