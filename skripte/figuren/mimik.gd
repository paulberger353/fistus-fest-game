class_name Mimik
extends RefCounted
## Gesicht einer Figur: Ausdruck, Blinzeln, Mund beim Reden und der Kopf, der dem Blick folgt.
## Die Formen stecken als Verformungen im Modell (quellen/gesicht.py). Modelle ohne sie bewegen nur den Kopf.

const FORMEN: Array[String] = ["lid_zu", "braue_zorn", "braue_hoch", "mund_auf", "mund_zorn", "mund_laecheln"]
const GESICHTER := {
	"neutral": {},
	"wuetend": {"braue_zorn": 1.0, "mund_zorn": 0.85, "lid_zu": 0.12},
	"schmerz": {"braue_hoch": 0.7, "braue_zorn": 0.3, "lid_zu": 0.85, "mund_zorn": 1.0, "mund_auf": 0.45},
	"angst": {"braue_hoch": 1.1, "mund_auf": 0.45, "mund_laecheln": -0.9, "lid_zu": -0.2},
	"betrunken": {"lid_zu": 0.52, "braue_hoch": 0.35, "mund_laecheln": 0.8, "mund_auf": 0.12},
	"heult": {"braue_hoch": 1.0, "lid_zu": 0.5, "mund_auf": 0.7, "mund_laecheln": -1.0},
	"fassungslos": {"braue_hoch": 1.2, "lid_zu": -0.3, "mund_auf": 0.75, "mund_laecheln": -0.4},
	"froh": {"mund_laecheln": 1.0, "braue_hoch": 0.35, "mund_auf": 0.2},
	"kuss": {"lid_zu": 1.0, "braue_hoch": 0.3, "mund_auf": 0.22},
	"weggetreten": {"lid_zu": -0.35, "braue_hoch": 0.5, "mund_auf": 0.4, "mund_laecheln": -0.25},
	"zuckt": {"lid_zu": 0.95, "braue_hoch": 0.2, "mund_auf": 0.3, "mund_laecheln": -0.4},
	"weg": {"lid_zu": 1.0, "mund_auf": 0.35, "mund_laecheln": -0.3},
}
## Weiter weg sieht man kein Gesicht mehr
const SICHTWEITE := 16.0
const UMSCHAUEN := 6.0
## Wie weit der Mund zu einem Laut aufgeht
const LAUT_MUND := {"ruelpsen": 1.0, "ruelpsbombe": 1.0, "kotzen": 1.0, "wuergen": 0.7, "schrei": 1.0, "bruellen": 1.0, "lachen": 0.8, "kichern": 0.5,
	"husten": 0.8, "schmerz": 0.7, "schlag": 0.5, "ausholen": 0.5, "hicksen": 0.45, "luftholen": 0.6, "seufzen": 0.4, "schnarchen": 0.35}
## So stark zucken Bauch und Brust zu einem Laut, in Grad, und wie oft
const LAUT_ZUCKT := {"ruelpsen": [7.0, 1], "ruelpsbombe": [10.0, 1], "hicksen": [6.0, 1], "husten": [8.0, 3], "lachen": [4.0, 5], "kichern": [3.0, 6], "wuergen": [9.0, 2], "kotzen": [12.0, 2]}
## So weit dreht sich der Kopf höchstens zur Seite und nach oben oder unten, in Grad
const DREHT := 62.0
const NICKT := 24.0

## Ausdruck, wenn nichts anderes los ist
var ruhe := "neutral"
var ausdruck := "neutral"
var redet := false
## Laut aus Ton.laut, leer ohne Laut
var laut: Array = []
## Er starrt mit offenen Augen vor sich hin
var starrt := false
## Wohin er schaut, unendlich heißt geradeaus
var ziel := Vector3.INF
var werte := {}

var _figur: Figur
var _netze: Array[MeshInstance3D] = []
var _orte := {}
var _befehl := ""
var _befehl_rest := 0.0
var _blinzelt := -1.0
var _blinzelt_in := 1.0
var _silbe := 0.0
var _silbe_rest := 0.0
var _dreh := Vector2.ZERO
var _kopf := -1
var _hals := -1


func _init(figur: Figur) -> void:
	_figur = figur
	_kopf = figur.skelett.find_bone("Head")
	_hals = figur.skelett.find_bone("Neck")
	_blinzelt_in = randf_range(0.3, 4.0)
	sammle()


## Netze mit Gesicht neu suchen, etwa nachdem ein Kopf angehängt wurde
func sammle() -> void:
	_netze.clear()
	_orte.clear()
	for m: MeshInstance3D in _figur.skelett.find_children("*", "MeshInstance3D", true, false):
		if m.mesh is ArrayMesh and m.find_blend_shape_by_name("lid_zu") >= 0:
			_netze.append(m)
			for f in FORMEN:
				_orte[[m, f]] = m.find_blend_shape_by_name(f)


func hat_gesicht() -> bool:
	return not _netze.is_empty()


## Ausdruck für eine Weile, danach entscheidet wieder die Lage der Figur
func zeige(name_: String, dauer: float) -> void:
	_befehl = name_
	_befehl_rest = dauer


func schritt(delta: float) -> void:
	var k := _figur.get_parent() as Kaempfer
	_befehl_rest -= delta
	ausdruck = _befehl if _befehl_rest > 0.0 else _nach_lage(k)
	redet = k != null and (Ton.spricht(k) or k is Gast and (k as Gast).plaudert)
	laut = Ton.laut(k) if k else []
	if not _netze.is_empty():
		_bewege(delta, ausdruck)
	_schaue(delta, k)


func _nach_lage(k: Kaempfer) -> String:
	if k == null:
		return ruhe
	if k.liegt:
		return "weg" if not k.steht_auf else "schmerz"
	if k.taumel_zeit > 0.0 or k.fliegt:
		return "schmerz"
	if k.betaeubt_zeit > 0.0 or k.blind_zeit > 0.0:
		return "betrunken"
	if k.gepackt:
		return "angst"
	if k is Gast and (k as Gast).tut == Gast.Tut.FLIEHT:
		return "angst"
	if k is Gegner and (k as Gegner).wuetend:
		return "wuetend"
	return ruhe


func _bewege(delta: float, name_: String) -> void:
	var soll: Dictionary = GESICHTER.get(name_, {})
	if not starrt:
		_blinzelt_in -= delta
	if _blinzelt_in <= 0.0:
		_blinzelt = 0.0
		_blinzelt_in = randf_range(1.6, 5.5) if randf() > 0.15 else 0.28
	var lid := 0.0
	if _blinzelt >= 0.0:
		_blinzelt += delta
		lid = 1.0 - absf(_blinzelt - 0.07) / 0.07
		if _blinzelt > 0.14:
			_blinzelt = -1.0
	if redet:
		_silbe_rest -= delta
		if _silbe_rest <= 0.0:
			_silbe_rest = randf_range(0.07, 0.15)
			_silbe = 0.08 if _silbe > 0.4 else randf_range(0.45, 1.0)
	else:
		_silbe = 0.0
	for f in FORMEN:
		var w: float = soll.get(f, 0.0)
		var hin := 9.0
		if f == "mund_auf" and redet:
			w = _silbe
			hin = 26.0
		elif f == "mund_laecheln" and redet:
			w += 0.25 * sin(_silbe * 9.0)
		if f == "mund_auf" and not laut.is_empty() and LAUT_MUND.has(laut[0]):
			w = LAUT_MUND[laut[0]] * sin(PI * minf(laut[1] * 1.2 + 0.1, 1.0))
			hin = 26.0
		var alt: float = werte.get(f, 0.0)
		# Schmerz und Schreck kommen sofort, der Rest gleitet
		werte[f] = lerpf(alt, w, 1.0 - exp(-delta * (22.0 if name_ == "schmerz" else hin)))
	for m in _netze:
		# Nach einem Netztausch, etwa in der Ferne, kann das Gesicht gerade fehlen
		if not is_instance_valid(m) or m.get_blend_shape_count() == 0:
			continue
		for f in FORMEN:
			var w: float = werte[f]
			if f == "lid_zu":
				w = maxf(w, lid)
			var i: int = _orte[[m, f]]
			if i >= 0 and absf(m.get_blend_shape_value(i) - w) > 0.008:
				m.set_blend_shape_value(i, w)


func _schaue(delta: float, k: Kaempfer) -> void:
	var soll := Vector2.ZERO
	var wohin := ziel
	if not wohin.is_finite() and k and not k.liegt and not k.fliegt and not k.gepackt and k.taumel_zeit <= 0.0:
		wohin = _blickziel(k)
	if wohin.is_finite():
		var weg := _figur.global_basis.orthonormalized().inverse() * (wohin - (_figur.global_position + Vector3.UP * 1.62))
		# Figuren schauen nach -z
		var seite := rad_to_deg(atan2(-weg.x, -weg.z))
		if absf(seite) < 100.0:
			soll = Vector2(clampf(seite, -DREHT, DREHT), clampf(rad_to_deg(atan2(weg.y, Vector2(weg.x, weg.z).length())), -NICKT, NICKT))
	_dreh = _dreh.lerp(soll, 1.0 - exp(-delta * 6.0))


func _blickziel(k: Kaempfer) -> Vector3:
	if k.abgelenkt > 0.0:
		return k.abgelenkt_ort + Vector3.UP
	var f := Spiel.fistus
	if f and k != f and Kaempfer.weit(k.global_position, f.global_position) < UMSCHAUEN and (redet or k is Gegner and (k as Gegner).wuetend or fmod(k.get_instance_id() * 0.37 + Time.get_ticks_msec() * 0.001, 11.0) < 4.5):
		return f.global_position + Vector3.UP * 1.65
	return Vector3.INF


## Nach dem Rechnen der Bewegung aufrufen: dreht Kopf und Hals zusätzlich zum Clip
func nach_skelett() -> void:
	var s := _figur.skelett
	if not laut.is_empty() and LAUT_ZUCKT.has(laut[0]):
		_zucke(s, LAUT_ZUCKT[laut[0]][0] * sin(PI * laut[1]) * absf(sin(PI * laut[1] * LAUT_ZUCKT[laut[0]][1])))
	if _dreh.length() < 0.5 or _kopf < 0:
		return
	for teil: Array in [[_hals, 0.4], [_kopf, 0.6]]:
		if teil[0] < 0:
			continue
		var p := s.get_bone_global_pose(teil[0])
		# Das Modell schaut im Skelett nach +z
		var d := Basis(Vector3.UP, deg_to_rad(_dreh.x * teil[1])) * Basis(Vector3.RIGHT, deg_to_rad(-_dreh.y * teil[1]))
		var eltern := s.get_bone_parent(teil[0])
		var oben := s.get_bone_global_pose(eltern).basis.orthonormalized() if eltern >= 0 else Basis.IDENTITY
		s.set_bone_pose_rotation(teil[0], (oben.inverse() * d * p.basis.orthonormalized()).get_rotation_quaternion())


## Bauch zieht sich ein, Brust und Kopf gehen mit
func _zucke(s: Skeleton3D, grad: float) -> void:
	for teil: Array in [["Spine", 0.6], ["Chest", 0.4], ["Head", -0.5]]:
		var i := s.find_bone(teil[0])
		if i >= 0:
			s.set_bone_pose_rotation(i, s.get_bone_pose_rotation(i) * Quaternion(Vector3.RIGHT, deg_to_rad(grad * teil[1])))
