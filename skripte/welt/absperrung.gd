class_name Absperrung
extends Node3D
## Eine Reihe Pfosten mit Band vor der Tür. Fällt ein Pfosten, liegt das Band am Boden.
## Nur Fistus stößt daran, die Schlange läuft unter dem Band durch.

const PFOSTEN := 5
const ABSTAND := 2.1

var nummer := 1

var _band: Node3D


static func neu(nummer_: int, ort: Vector3) -> Absperrung:
	var a := Absperrung.new()
	a.nummer = nummer_
	a.position = ort
	return a


func _ready() -> void:
	# Nullpunkt auf Höhe der Pfostenköpfe, damit das Band beim Fallen flach liegt
	_band = Einrichtung.hole("absperrband", 6, func(k: Kulisse) -> void:
		var rot := Color("#c2141c")
		for f in PFOSTEN - 1:
			var von := (f - (PFOSTEN - 1) / 2.0) * ABSTAND
			for i in 8:
				var h := func(t: float) -> float: return -0.11 * sin(PI * t)
				var x0 := von + ABSTAND * i / 8.0
				var x1 := von + ABSTAND * (i + 1) / 8.0
				var y0: float = h.call(i / 8.0)
				var y1: float = h.call((i + 1) / 8.0)
				for s: float in [1.0, -1.0]:
					for t: Array in [[-0.04, 0.04, rot, 0.006], [-0.01, 0.01, Color("#f0c878"), 0.009]]:
						var a := Vector3(x0, y0, s * t[3])
						var b := Vector3(x1, y1, s * t[3])
						var u: Vector3 = Vector3.UP * t[0]
						var o: Vector3 = Vector3.UP * t[1]
						if s > 0.0:
							k.viereck(a + o, b + o, b + u, a + u, t[2])
						else:
							k.viereck(b + o, a + o, a + u, b + u, t[2]))
	_band.position.y = 0.9
	add_child(_band)
	for i in PFOSTEN:
		var z := Zerstoerbar.neu("absperrpfosten_%d_%d" % [nummer, i + 1], Vector3(0.16, 1.0, 0.16), int(Werte.zahl("welt", "tritte.klein")), "metall_kippt")
		z.position = Vector3((i - (PFOSTEN - 1) / 2.0) * ABSTAND, 0, 0)
		add_child(z)
		z.collision_layer = 0 if z.kaputt else Kaempfer.EBENE_FIGUREN
		z.mit(Einrichtung.hole("absperrpfosten", 7, func(k: Kulisse) -> void:
			var messing := Color("#c8a040")
			k.drehteil(Vector3.ZERO, [[0.0, 0.17], [0.03, 0.17], [0.07, 0.06], [0.1, 0.034]], messing.darkened(0.25), 12)
			k.drehteil(Vector3(0, 0.1, 0), [[0.0, 0.034], [0.74, 0.034], [0.745, 0.05], [0.86, 0.05], [0.865, 0.034], [0.88, 0.03]], messing, 9)
			k.drehteil(Vector3(0, 0.83, 0), [[0.0, 0.052], [0.14, 0.052]], Color("#3a2c2a"), 9)
			k.kugel(Vector3(0, 1.02, 0), 0.055, messing.lightened(0.15), 7)))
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
