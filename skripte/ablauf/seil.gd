class_name Seil
extends MultiMeshInstance3D
## Seil oder Kabel aus Punkten, die an ihren Nachbarn ziehen. Es hängt durch, spannt sich, reißt und peitscht zurück.
## Gerechnet wird in festen kleinen Schritten, deshalb fällt es in jedem Lauf gleich.

const SCHRITT := 1.0 / 120.0
const RUNDEN := 14
const ECKEN := 6

## Enden in der Welt. Wer nicht mehr fest ist, fällt.
var oben := Vector3.ZERO
var unten := Vector3.ZERO
var oben_fest := true
var unten_fest := true
var dick := 0.02
## Tiefer fällt nichts
var boden := -INF
## Zwischen Punkt riss - 1 und riss hält nichts mehr zusammen, 0 heißt ganz
var riss := 0

var _punkte := PackedVector3Array()
var _vorher := PackedVector3Array()
var _glied := 0.1
var _rest := 0.0


static func neu(von: Vector3, nach: Vector3, dicke: float, stoff: Material, glieder := 16, durchhang := 1.0) -> Seil:
	var s := Seil.new()
	s.oben = von
	s.unten = nach
	s.dick = dicke
	s.top_level = true
	s.material_override = stoff
	s.extra_cull_margin = 12.0
	# Ein kurzes Rohr je Glied, etwas länger als nötig, damit in Knicken nichts klafft
	var rohr := CylinderMesh.new()
	rohr.height = 1.0
	rohr.top_radius = dicke
	rohr.bottom_radius = dicke
	rohr.radial_segments = ECKEN
	rohr.rings = 1
	s.multimesh = MultiMesh.new()
	s.multimesh.transform_format = MultiMesh.TRANSFORM_3D
	s.multimesh.mesh = rohr
	s.multimesh.instance_count = glieder
	for i in glieder + 1:
		s._punkte.append(von.lerp(nach, float(i) / glieder))
	s._vorher = s._punkte.duplicate()
	s._glied = von.distance_to(nach) * durchhang / glieder
	return s


## Reißt im Anteil 0 (oben) bis 1 (unten). Beide Enden schnellen auseinander.
func reisse(anteil: float, wucht := 4.0) -> void:
	riss = clampi(roundi(anteil * (_punkte.size() - 1)), 1, _punkte.size() - 1)
	var weg := (_punkte[riss - 1] - _punkte[riss]).normalized()
	for i in _punkte.size():
		var hin := weg if i < riss else -weg
		var nah := 1.0 / (1.0 + absf(i - riss + 0.5))
		# Etwas zur Seite, sonst schnurrt es nur auf der Stelle zusammen
		_vorher[i] -= (hin * wucht + Vector3(0.6, 0, 1.0) * wucht * (1.0 if i < riss else -0.6)) * nah * SCHRITT


## Wo es gerissen ist, für Funken
func rissort() -> Vector3:
	return _punkte[riss - 1] if riss > 0 else _punkte[-1]


func rechne(delta: float) -> void:
	_rest += delta
	while _rest >= SCHRITT:
		_rest -= SCHRITT
		_ein_schritt()
	_zeichne()


func _ein_schritt() -> void:
	var n := _punkte.size()
	for i in n:
		var p := _punkte[i]
		_punkte[i] += (p - _vorher[i]) * 0.992 + Vector3.DOWN * 9.81 * SCHRITT * SCHRITT
		_vorher[i] = p
	for r in RUNDEN:
		if oben_fest:
			_punkte[0] = oben
		if unten_fest:
			_punkte[n - 1] = unten
		for i in range(1, n):
			if i == riss:
				continue
			var weg := _punkte[i] - _punkte[i - 1]
			var lang := weg.length()
			# Nur auf Zug, ein Seil schiebt nicht
			if lang > _glied:
				weg *= (lang - _glied) / lang * 0.5
				_punkte[i - 1] += weg
				_punkte[i] -= weg
	if oben_fest:
		_punkte[0] = oben
	if unten_fest:
		_punkte[n - 1] = unten
	for i in n:
		if _punkte[i].y < boden + dick:
			_punkte[i].y = boden + dick
			_vorher[i] = _punkte[i].lerp(_vorher[i], 0.4)


func _zeichne() -> void:
	for i in _punkte.size() - 1:
		var weg := _punkte[i + 1] - _punkte[i]
		var lang := weg.length()
		var t := Transform3D(Basis().scaled(Vector3.ZERO), _punkte[i])
		# Wo es gerissen ist, fehlt das Glied
		if i + 1 != riss and lang > 0.0001:
			var y := weg / lang
			var x := y.cross(Vector3.BACK if absf(y.z) < 0.8 else Vector3.RIGHT).normalized()
			t = Transform3D(Basis(x, y * (lang + dick), x.cross(y)), _punkte[i] + weg * 0.5)
		multimesh.set_instance_transform(i, t)
