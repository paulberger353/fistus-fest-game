class_name Hoerraum
extends Node
## Dämpft die Musik je nach Raum, in dem Fistus steht. Pflichtenheft, Kapitel 20, „Aufbau".

## Grenze des Tiefpasses in Hz, wenn kein Raum passt. 0 heißt offen.
var sonst := 0.0
## Räume: Fläche in x und z, Grenze in Hz
var raeume: Array[Dictionary] = []
## Hier dröhnt der Bass lauter durch die Tür
var notausgang := Vector3.INF
var _jetzt := 0.0


static func neu(sonst_: float) -> Hoerraum:
	var h := Hoerraum.new()
	h.sonst = sonst_
	return h


func raum(flaeche: Rect2, wert: String) -> Hoerraum:
	raeume.append({"flaeche": flaeche, "grenze": Werte.zahl("ton", "raum." + wert)})
	return self


func grenze_bei(ort: Vector3) -> float:
	for r in raeume:
		if r.flaeche.has_point(Vector2(ort.x, ort.z)):
			return r.grenze
	return sonst


func _ready() -> void:
	_jetzt = _offen(sonst)
	Ton.musikfilter(sonst)


## Offen ist für das Ohr dasselbe wie eine Grenze ganz oben, so gleitet der Übergang
static func _offen(grenze: float) -> float:
	return grenze if grenze > 0.0 else 16000.0


func _exit_tree() -> void:
	Ton.musik_naeher(0.0)


func _process(delta: float) -> void:
	if Spiel.fistus == null or Spiel.szene:
		return
	Ton.musik_naeher(Werte.zahl("ton", "musik.notausgang_db") if Spiel.fistus.global_position.distance_to(notausgang) < Werte.zahl("ton", "musik.notausgang_weit") else 0.0)
	var ziel := _offen(grenze_bei(Spiel.fistus.global_position))
	if is_equal_approx(_jetzt, ziel):
		return
	_jetzt = exp(move_toward(log(_jetzt), log(ziel), delta * 8.0))
	Ton.musikfilter(0.0 if _jetzt > 15000.0 else _jetzt)
