class_name Tripbeute
extends Node3D
## Was von einem falschen Udo übrig bleibt: Bier und Essen hüpfen heraus und schweben. Wer nah genug ist, dem fliegt es in den Mund.
## Es heilt sofort und braucht keine Hand, im Trip isst man nebenbei.

const ARTEN: Array[String] = ["flasche_gruen", "pizza", "dose", "keule", "flasche_braun", "trittburger", "flasche_gruen", "doener", "dose", "mettigel", "flasche_braun", "bratwurst"]
const HOCH := 0.85

static var _naechste := 0

var _tempo := Vector3.ZERO
var _uhr := 0.0
var _essbar := true
var _zieht := false


## Wirft so viele Stücke ringsum aus einem Punkt
static func streue(ort: Vector3, anzahl: int) -> void:
	for i in anzahl:
		var b := Tripbeute.new()
		var art := ARTEN[_naechste % ARTEN.size()]
		_naechste += 1
		b._essbar = not (art.begins_with("flasche") or art == "dose")
		var netz := Sache.hole_netz(art)
		netz.scale *= 2.2
		b.add_child(netz)
		b.add_to_group("tripbeute")
		var w := TAU * i / anzahl + ort.x
		b._tempo = Vector3(cos(w) * 2.2, 3.4, sin(w) * 2.2)
		b.position = ort
		Spiel.zone.add_child(b)


func _physics_process(delta: float) -> void:
	_uhr += delta
	rotation.y += delta * 2.6
	var f := Spiel.fistus
	if f == null or _uhr > Werte.zahl("bosse", "trip.beute_bleibt"):
		queue_free()
		return
	var hin := f.mitte() - global_position
	if _uhr > 0.5 and hin.length() < Werte.zahl("bosse", "trip.beute_weite"):
		_zieht = true
	if _zieht:
		global_position += hin.normalized() * minf(delta * (4.0 + _uhr * 2.0), hin.length())
		if hin.length() < 0.5:
			_iss()
		return
	var boden := BuehnenPlan.BODEN + HOCH + sin(_uhr * 3.0) * 0.08
	_tempo.y -= 9.0 * delta
	position += _tempo * delta
	if position.y < boden:
		position.y = lerpf(position.y, boden, minf(delta * 8.0, 1.0))
		_tempo = Vector3.ZERO
	var h := BuehnenPlan.HAUPT.grow(-0.9)
	position.x = clampf(position.x, h.position.x, h.end.x)
	position.z = clampf(position.z, h.position.y, h.end.y)


func _iss() -> void:
	var k := Spiel.koerper
	k.leben = minf(k.leben + Werte.zahl("bosse", "trip.beute_heilt"), Werte.zahl("fistus", "leben.start"))
	Ton.spiele("kauen" if _essbar else "gluckern", global_position, "trinken")
	queue_free()
