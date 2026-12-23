class_name Sitzfigur
extends Node3D
## Fein gebaute Figur, die im Wagen sitzt (quellen/maria.py): „fistus" oder „maria".
## Sie kennt keine Clips. Wer sie führt, setzt Haltung, Blick, Miene und Hände in jedem Bild neu und ruft richte_aus auf.
## Alle Orte und Richtungen gelten im Raum des Wagens: Er fährt nach +z, die Fahrerin sitzt bei +x.

const MODELL := "res://modelle/maria_figuren.glb"
## Mitte der Augen gegenüber dem Kopfgelenk
const AUGEN := {"fistus": Vector3(0.045, 0.1638, 0.0774), "maria": Vector3(0.0423, 0.1629, 0.0738)}
const LID_AUF := -40.0
const LID_ZU := 30.0
## Größe der Hände, Fistus hat Pranken
const HAND := {"fistus": 1.10, "maria": 0.92}
## Wo ein Gegenstand in der rechten Hand sitzt, links gespiegelt
const GRIFF := {"griff": Vector3(0, -0.045, 0.075), "lenkrad": Vector3(0, -0.030, 0.080), "spitz": Vector3(0.026, -0.078, 0.092), "offen": Vector3(0, -0.02, 0.10)}

var wer := ""
var skelett: Skeleton3D
var kopf: MeshInstance3D
## Hängt am Kopf: Augen, Lider, Pulver
var am_kopf: Node3D

# Haltung in Grad: x neigt nach vorn, y dreht nach links, z kippt zur eigenen rechten Schulter
var versatz := Vector3.ZERO
var becken := Vector3.ZERO
var ruecken := Vector3.ZERO
var brust := Vector3.ZERO
var hals := Vector3.ZERO
var nicken := Vector3.ZERO
## Blick der Augen in Grad: x hoch, y nach links
var blick := Vector2.ZERO
## 0 offen, 1 zu, unter 0 aufgerissen
var lider := 0.25
## So viel hängt das linke Lid tiefer
var lid_schief := 0.0
var pupille := 0.0
## Größe des Kopfs, ändert sich nur in seiner Einbildung
var kopfgroesse := 1.0

var _haende := {}
var _augen: Array[Node3D] = []
var _lider: Array[Node3D] = []
var _ruhe := {}
var _dreh := {}
var _ort := {}


static func neu(wer_: String) -> Sitzfigur:
	var s := Sitzfigur.new()
	s.wer = wer_
	s.name = wer_.capitalize()
	var alles: Node = load(MODELL).instantiate()
	Materialien.anwenden(alles)
	MariaAuto.mache_stumpf(alles, "Matt")
	s.kopf = alles.find_child(wer_ + "_kopf", true, false)
	s.skelett = s.kopf.get_parent()
	s.skelett.owner = null
	for n: Node in s.skelett.find_children("*", "", true, false):
		n.owner = null
	s.skelett.get_parent().remove_child(s.skelett)
	s.add_child(s.skelett)
	s.am_kopf = Node3D.new()
	s.add_child(s.am_kopf)
	for seite: float in [1.0, -1.0]:
		for teil: String in ["auge", "lid"]:
			var m: MeshInstance3D = alles.find_child("%s_%s" % [wer_, teil], true, false).duplicate()
			m.position = AUGEN[wer_] * Vector3(seite, 1, 1)
			s.am_kopf.add_child(m)
			(s._augen if teil == "auge" else s._lider).append(m)
	for seite: String in ["links", "rechts"]:
		var halter := Node3D.new()
		s.add_child(halter)
		var formen := {}
		for form: String in GRIFF:
			var h := alles.find_child("%s_%s_rechts" % [wer_, form], true, false)
			if h:
				var m: MeshInstance3D = h.duplicate()
				m.position = Vector3.ZERO
				if seite == "links":
					m.scale.x = -1.0
				m.visible = false
				halter.add_child(m)
				formen[form] = m
		s._haende[seite] = {"halter": halter, "formen": formen, "ziel": Transform3D.IDENTITY, "gesetzt": false, "ellbogen": Vector3.ZERO}
	if wer_ == "fistus":
		var pulver: MeshInstance3D = alles.find_child("pulvernase", true, false).duplicate()
		pulver.name = "Pulver"
		pulver.visible = false
		s.am_kopf.add_child(pulver)
	alles.free()
	for i in s.skelett.get_bone_count():
		s._ruhe[s.skelett.get_bone_name(i)] = s.skelett.get_bone_global_rest(i)
	return s


func _ready() -> void:
	richte_aus()


## Formen des Gesichts von 0 bis 1: mund_auf, laecheln, spitz, brauen
func miene(name_: String, wert: float) -> void:
	kopf.set_blend_shape_value(kopf.find_blend_shape_by_name(name_), wert)


## Handgelenk an diesen Ort, die Finger zeigen nach vorn, der Handrücken nach oben. ellbogen drückt ihn in eine Richtung.
func hand(seite: String, form: String, ort: Vector3, finger: Vector3, handruecken: Vector3, ellbogen := Vector3.ZERO) -> void:
	var h: Dictionary = _haende[seite]
	var z := finger.normalized()
	var x := handruecken.cross(z).normalized()
	h.ziel = Transform3D(Basis(x, z.cross(x), z), ort)
	h.gesetzt = true
	h.ellbogen = ellbogen
	for f: String in h.formen:
		h.formen[f].visible = f == form


## Wie hand, aber der gehaltene Gegenstand liegt an diesem Ort
func greife(seite: String, form: String, ort: Vector3, finger: Vector3, handruecken: Vector3, ellbogen := Vector3.ZERO) -> void:
	hand(seite, form, Vector3.ZERO, finger, handruecken, ellbogen)
	var z: Transform3D = _haende[seite].ziel
	hand(seite, form, ort - z.basis * griff(seite, form), finger, handruecken, ellbogen)


func griff(seite: String, form: String) -> Vector3:
	return GRIFF[form] * HAND[wer] * Vector3(1.0 if seite == "rechts" else -1.0, 1, 1)


## Nur für die Ich-Sicht: Kopf weg, Hände bleiben
func ohne_kopf(ja: bool) -> void:
	kopf.visible = not ja
	am_kopf.visible = not ja


func augenort() -> Vector3:
	return am_kopf.transform * Vector3(0, AUGEN[wer].y, AUGEN[wer].z)


## Rechnet Rumpf, Kopf und Arme aus den gesetzten Werten
func richte_aus() -> void:
	_setze("Hips", "", becken, versatz)
	_setze("Spine", "Hips", ruecken)
	_setze("Chest", "Spine", brust)
	_setze("Neck", "Chest", hals)
	_setze("Head", "Neck", nicken)
	if not is_equal_approx(kopfgroesse, 1.0):
		_dreh.Head = _dreh.Head * Basis.from_scale(Vector3.ONE * kopfgroesse)
		_schreibe("Head")
	am_kopf.transform = Transform3D(_dreh.Head, _ort.Head)
	for i in 2:
		_augen[i].basis = Basis.from_euler(Vector3(deg_to_rad(-blick.x), deg_to_rad(blick.y), 0))
		(_augen[i] as MeshInstance3D).set_blend_shape_value(0, pupille)
		var zu := lider + (lid_schief if i == 0 else 0.0)
		_lider[i].basis = Basis(Vector3.RIGHT, deg_to_rad(lerpf(LID_AUF, LID_ZU, zu)))
	for seite: String in _haende:
		if _haende[seite].gesetzt:
			_strecke(seite)


func _setze(knochen: String, von: String, grad: Vector3, weg := Vector3.ZERO) -> void:
	var d := Basis.from_euler(Vector3(deg_to_rad(grad.x), deg_to_rad(grad.y), deg_to_rad(grad.z)))
	if von.is_empty():
		_dreh[knochen] = d
		_ort[knochen] = _ruhe[knochen].origin + weg
	else:
		_dreh[knochen] = _dreh[von] * d
		_ort[knochen] = _ort[von] + _dreh[von] * (_ruhe[knochen].origin - _ruhe[von].origin)
	_schreibe(knochen)


func _schreibe(knochen: String) -> void:
	skelett.set_bone_global_pose(skelett.find_bone(knochen), Transform3D(_dreh[knochen] * _ruhe[knochen].basis, _ort[knochen]))


## Schulter, Ellbogen, Handgelenk als Dreieck
func _strecke(seite: String) -> void:
	var h: Dictionary = _haende[seite]
	var links := seite == "links"
	var o := "LeftUpperArm" if links else "RightUpperArm"
	var u := "LeftLowerArm" if links else "RightLowerArm"
	var schulter: Vector3 = _ort.Chest + _dreh.Chest * (_ruhe[o].origin - _ruhe.Chest.origin)
	var l1: float = _ruhe[o].origin.distance_to(_ruhe[u].origin)
	var l2: float = skelett.get_bone_global_rest(skelett.find_bone(u)).origin.distance_to(_handgelenk(seite))
	var ziel: Vector3 = h.ziel.origin
	var weg := ziel - schulter
	# Zu weit weg: Der ganze Arm streckt sich und die Hand bleibt am Arm
	var weit := minf(weg.length(), l1 + l2 - 0.004)
	var d := weg.normalized()
	ziel = schulter + d * weit
	var pol: Vector3 = h.ellbogen if h.ellbogen != Vector3.ZERO else Vector3(0.55 if links else -0.55, -1.0, -0.15)
	pol = (pol - d * pol.dot(d)).normalized()
	var a := (l1 * l1 - l2 * l2 + weit * weit) / (2.0 * weit)
	var ellbogen := schulter + d * a + pol * sqrt(maxf(l1 * l1 - a * a, 0.0))
	var ruhe1: Vector3 = (_ruhe[u].origin - _ruhe[o].origin).normalized()
	var ruhe2: Vector3 = (_handgelenk(seite) - _ruhe[u].origin).normalized()
	_dreh[o] = _wende(_dreh.Chest, ruhe1, (ellbogen - schulter).normalized())
	_ort[o] = schulter
	_schreibe(o)
	_dreh[u] = _wende(_dreh[o], ruhe2, (ziel - ellbogen).normalized())
	_ort[u] = ellbogen
	_schreibe(u)
	h.halter.transform = Transform3D(h.ziel.basis.scaled(Vector3.ONE * HAND[wer]), ziel)


func _handgelenk(seite: String) -> Vector3:
	var mitte: float = _ruhe.Hips.origin.x
	var v := 1.0 if seite == "links" else -1.0
	return Vector3(mitte + v * 0.165, 0.800, 0.070) if wer == "fistus" else Vector3(mitte + v * 0.165, 0.835, 0.085)


static func _wende(basis_: Basis, ruhe: Vector3, nach: Vector3) -> Basis:
	return Basis(Quaternion((basis_ * ruhe).normalized(), nach)) * basis_
