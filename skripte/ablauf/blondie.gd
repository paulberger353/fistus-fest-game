class_name Blondie
extends Node3D
## Das Messer als Filmfigur (quellen/film_blondie.py): Klinge nach +y, Schneide nach +z, der Griff liegt um den Ursprung.
## Das Gesicht sitzt auf der flachen Seite, die nach -x zeigt. Lider, Augäpfel, Brauen und Mund bewegen sich einzeln.
## Material und Farben sind die des Spiels.

const AUGE := 0.0094
## Lage im Gesicht: rechts, oben, aus dem Stahl heraus
const AUGENORT := Vector3(0.0116, 0.0158, 0.0030)
const GESICHT := Vector3(-0.0012, 0.1385, 0.0016)

## Ausdruck, jeweils 0 bis 1
var lid := 1.0
var laecheln := 0.0
var mund_auf := 0.0
var mund_rund := 0.0
var brauen := 0.0
## Punkt in der Welt, auf den sie schaut
var blick := Vector3.ZERO

var gesicht := Node3D.new()
var augen: Array[Node3D] = []
var _brauen: Array[Node3D] = []
var _mund: MeshInstance3D
var _klinge: MeshInstance3D
var _spiegel: ShaderMaterial


static func neu() -> Blondie:
	var b := Blondie.new()
	b._baue()
	return b


## Alle Netze einer Modelldatei, Name -> Mesh
static func netze(datei: String) -> Dictionary:
	var aus := {}
	var szene: Node = load("res://modelle/%s.glb" % datei).instantiate()
	for m: MeshInstance3D in szene.find_children("*", "MeshInstance3D", true, false):
		aus[String(m.name)] = m.mesh
	szene.free()
	return aus


func _baue() -> void:
	name = "Blondie"
	var n := netze("film_blondie")
	haenge(n.griff, self)
	_klinge = haenge(n.klinge, self)
	_spiegel = ShaderMaterial.new()
	_spiegel.shader = load("res://shader/klingenbild.gdshader")
	# Im Gesicht zeigt +z aus dem Stahl heraus und +y zur Spitze
	gesicht.transform = Transform3D(Basis(Vector3(0, 0, 1), Vector3(0, 1, 0), Vector3(-1, 0, 0)), GESICHT)
	add_child(gesicht)
	for v: float in [-1.0, 1.0]:
		var a := Node3D.new()
		a.position = AUGENORT * Vector3(v, 1, 1)
		# Flacher als breit, sonst käme das Auge auf der anderen Seite heraus
		a.scale = Vector3(1, 1, 0.55) * AUGE
		gesicht.add_child(a)
		for teil: String in ["augapfel", "lid_oben", "lid_unten", "fassung"]:
			haenge(n[teil], a)
		augen.append(a)
		var b := Node3D.new()
		gesicht.add_child(b)
		haenge(n.braue, b).scale = Vector3(v, 1, 0.8) * AUGE
		_brauen.append(b)
	_mund = haenge(n.mund, gesicht)
	_mund.position = Vector3(0, -0.0068, 0.0004)
	zeige()


static func haenge(netz: Mesh, eltern: Node3D) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	m.mesh = netz
	Materialien.anwenden(m)
	eltern.add_child(m)
	return m


## Lässt auf der Klinge ein Bild erscheinen, ohne Bild ist sie wieder blanker Stahl. steigung: wie steil sie im Bild steht
func spiegle(bild: Texture2D, staerke: float, steigung: float) -> void:
	_klinge.set_surface_override_material(0, _spiegel if bild else Materialien.hole("Farbe"))
	_spiegel.set_shader_parameter("bild", bild)
	_spiegel.set_shader_parameter("staerke", staerke)
	_spiegel.set_shader_parameter("steigung", steigung)


## Wie weit der Mund offen steht, für Prüfungen
func mundform(name_: String) -> float:
	return _mund.get_blend_shape_value(_mund.find_blend_shape_by_name(name_))


## Überträgt Ausdruck und Blick auf die Teile. In jedem Bild aufrufen.
func zeige() -> void:
	var ziel := Vector3(0, 0, 1)
	if is_inside_tree():
		ziel = (gesicht.global_transform.affine_inverse() * blick - Vector3(0, AUGENORT.y, 0)).normalized()
	var quer := clampf(atan2(ziel.x, maxf(ziel.z, 0.05)), -0.62, 0.62)
	var hoch := clampf(asin(clampf(ziel.y, -1.0, 1.0)), -0.45, 0.45)
	for i in 2:
		var v := -1.0 if i == 0 else 1.0
		var a := augen[i]
		(a.get_child(0) as Node3D).rotation = Vector3(-hoch, quer, 0)
		(a.get_child(1) as Node3D).rotation_degrees.x = -lerpf(56.0 + hoch * 18.0 - laecheln * 8.0, -6.0, lid)
		(a.get_child(2) as Node3D).rotation_degrees.x = lerpf(46.0 - hoch * 12.0 - laecheln * 14.0, 4.0, lid)
		_brauen[i].position = Vector3(AUGENORT.x * v, 0.0290 + 0.0026 * brauen - 0.0016 * lid, 0.0022)
		_brauen[i].rotation.z = v * (-0.06 - 0.16 * brauen)
	for f: Array in [["mund_auf", mund_auf], ["froh", laecheln], ["rund", mund_rund]]:
		_mund.set_blend_shape_value(_mund.find_blend_shape_by_name(f[0]), f[1])
