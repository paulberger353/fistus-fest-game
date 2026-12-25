class_name Krawattenkette
extends Node3D
## Die Krawatte vor seinen Augen: zwölf Glieder, die sich unten im Bild aufrichten wie eine Kobra.
## Hängt an der Ich-Kamera, nur sie sieht diese Ebene. Der Knoten steht unten, die breite Spitze ist der Kopf.
## Schweigt sie, liegt sie auf seinem Hemd: Dort sieht er sie, wenn er an sich herunterschaut.

const GLIEDER := 12
const TIEFE := -0.42
## Höhe der Spitze im Bild, 0 unten, 1 oben: beim Reden und im Kampf
const HOCH := 0.40
const HOCH_KAMPF := 0.36
## So weit links von der Mitte steht ihr Kopf, in halben Bildhöhen. Bildmitte und Porträt bleiben frei.
const SEITLICH := -0.36
## Je Stufe: Größe und Augen
const GROESSE := [1.0, 1.15, 1.3, 1.5]
const AUGEN := ["", "krawatte_lider", "krawatte_augen", "krawatte_augen_rot"]

## Wo sie auf dem Hemd liegt, vom Knoten zur Spitze: Knochen, Ort an der stehenden Figur, Breite
const RUHE := [["UpperChest", Vector3(0.002, 1.432, 0.134), 0.034], ["UpperChest", Vector3(0.004, 1.40, 0.140), 0.036], ["Chest", Vector3(0.012, 1.25, 0.150), 0.064], ["Spine", Vector3(0.024, 1.10, 0.150), 0.084]]

## 0 liegt auf dem Hemd, 1 ist aufgerichtet
var auf := 0.0
var redet := 0.0

var _glieder: Array[Node3D] = []
var _knoten: Node3D
var _kopf := Node3D.new()
var _oberteil: Node3D
var _kiefer: Node3D
var _augen: Node3D
var _stufe := -1
var _uhr := 0.0
var _silben := 0.0
var _hoch := HOCH


func _ready() -> void:
	for i in GLIEDER:
		_glieder.append(_teil("krawatte_glied", self))
	_knoten = _teil("krawatte_knoten", self)
	add_child(_kopf)
	_oberteil = _teil("krawatte_kopf", _kopf)
	_kiefer = _teil("krawatte_kiefer", _kopf)
	Ereignisse.krawatte.connect(func(text: String, dauer: float) -> void:
		redet = dauer
		_silben = maxf(dauer - 1.0, 0.8) if not text.is_empty() else 0.0)
	visible = false


func _teil(name_: String, eltern: Node3D) -> Node3D:
	var m: MeshInstance3D = Sache.hole_netz(name_)
	m.layers = Aussehen.EBENE_ICH
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	eltern.add_child(m)
	return m


func _setze_stufe(s: int) -> void:
	_stufe = s
	if _augen:
		_augen.queue_free()
		_augen = null
	if not AUGEN[s - 1].is_empty():
		_augen = _teil(AUGEN[s - 1], _oberteil)


func _process(delta: float) -> void:
	_uhr += delta
	redet -= delta
	_silben -= delta
	auf = move_toward(auf, 1.0 if redet > 0.0 else 0.0, delta / Werte.zahl("wahn", "krawatte.aufrichten"))
	var k: Camera3D = get_parent()
	visible = k.current and is_instance_valid(Spiel.fistus)
	if not visible:
		return
	var s := clampi(Spiel.koerper.stufe(), 1, 4)
	if s != _stufe:
		_setze_stufe(s)
	_hoch = move_toward(_hoch, HOCH_KAMPF if Spiel.kampf.laeuft() else HOCH, delta * 0.6)
	stelle(k, smoothstep(0.0, 1.0, auf), GROESSE[s - 1])


## f richtet sie auf, gross ist die Größe je Stufe
func stelle(k: Camera3D, f: float, gross: float) -> void:
	var halb := tan(deg_to_rad(k.fov) / 2.0) * -TIEFE
	var breit := halb * 0.115 * gross
	var kopf_hoch := breit * 1.15
	var fuss := -halb * 1.04
	var hals := halb * (2.0 * _hoch - 1.0) - kopf_hoch * 1.05
	var liegt := _auf_dem_hemd()
	# Ihre Vorderseite zeigt auf dem Hemd nach vorn, aufgerichtet zu ihm
	var hemd := global_basis.inverse() * Spiel.fistus.vorn()
	var vorn := hemd.lerp(Vector3.BACK, f).normalized() if f < 1.0 else Vector3.BACK
	var punkte: Array[Vector3] = []
	var breiten: Array[float] = []
	for i in GLIEDER + 1:
		var a := float(i) / GLIEDER
		var y := lerpf(minf(fuss, hals - breit * 2.0), hals, a)
		var quer := sin(_uhr * 1.9 - a * 2.6) * breit * 0.34 * a - sin(a * PI) * breit * 0.35 + halb * SEITLICH * smoothstep(0.0, 0.75, a)
		var vor := -sin(a * PI) * breit * 0.7 + a * a * breit * 0.6
		var ruhe: Array = liegt[i]
		# Auf dem Weg nach oben holt sie nach vorn aus
		punkte.append((ruhe[0] as Vector3).lerp(Vector3(quer, y, TIEFE + vor), f) + Vector3.FORWARD * sin(f * PI) * 0.09 * a)
		breiten.append(lerpf(ruhe[1], breit * lerpf(0.42, 1.02, smoothstep(0.0, 1.0, a)), f))
	for i in GLIEDER:
		_glieder[i].transform = _zwischen(punkte[i], punkte[i + 1], breiten[i], vorn)
	# Der Knoten sitzt unten im Bild, solange dort Platz ist
	var unten := clampf((-halb * 0.97 - punkte[0].y) / maxf(punkte[-1].y - punkte[0].y, 0.001) * GLIEDER, 0.0, GLIEDER - 2.0) * f
	var j := int(unten)
	var hemd_hoch := global_basis.inverse() * Vector3.UP
	var steht := Basis(hemd_hoch.cross(hemd).normalized(), hemd_hoch, hemd).orthonormalized().get_rotation_quaternion()
	_knoten.transform = Transform3D(Basis(steht.slerp(Quaternion.IDENTITY, f)).scaled(Vector3.ONE * lerpf(0.036, breit * 0.82, f)), punkte[j].lerp(punkte[j + 1], unten - j) + vorn * lerpf(0.004, breit * 0.06, f))
	var neigt := Basis(Vector3.BACK, sin(_uhr * 1.9 - 2.8) * 0.13) * Basis(Vector3.RIGHT, 0.12 + sin(_uhr * 2.7) * 0.05)
	var letztes := _zwischen(punkte[-2], punkte[-1], 1.0, vorn).basis.orthonormalized().get_rotation_quaternion()
	var kopf := letztes.slerp(neigt.get_rotation_quaternion(), f)
	var kopf_breit := lerpf(0.076, breit, f)
	_kopf.transform = Transform3D(Basis(kopf).scaled(Vector3.ONE * kopf_breit), punkte[-1] + Basis(kopf).y * kopf_breit * 0.30 * f)
	var klappt := absf(sin(_uhr * 15.0)) if _silben > 0.0 and redet > 0.0 else 0.0
	_oberteil.rotation.x = -0.62 * klappt
	_oberteil.position.y = 0.13 * klappt
	_kiefer.rotation.x = 0.38 * klappt


## Dreizehn Punkte auf dem Hemd im Raum der Kamera: [Ort, Breite]. Sie geht mit dem Oberkörper mit.
func _auf_dem_hemd() -> Array:
	var sk := Spiel.fistus.figur.skelett
	var zu_mir := global_transform.affine_inverse() * sk.global_transform
	var stellen := []
	for r: Array in RUHE:
		var i := sk.find_bone(r[0])
		stellen.append([zu_mir * sk.get_bone_global_pose(i) * sk.get_bone_global_rest(i).affine_inverse() * Aussehen._lockere(r[1], maxi(_stufe, 1)), r[2]])
	var liste := []
	for i in GLIEDER + 1:
		var a := float(i) / GLIEDER * (stellen.size() - 1)
		var j := mini(int(a), stellen.size() - 2)
		liste.append([(stellen[j][0] as Vector3).lerp(stellen[j + 1][0], a - j), lerpf(stellen[j][1], stellen[j + 1][1], a - j)])
	return liste


static func _zwischen(a: Vector3, b: Vector3, breit: float, vorn: Vector3) -> Transform3D:
	var hoch := b - a
	if hoch.length() < 0.0005:
		hoch = Vector3.UP * 0.0005
	var y := hoch.normalized()
	var x := y.cross(vorn)
	x = x.normalized() if x.length() > 0.01 else Vector3.RIGHT
	return Transform3D(Basis(x * breit, hoch, x.cross(y) * breit), a)
