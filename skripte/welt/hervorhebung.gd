class_name Hervorhebung
extends Node
## Was man benutzen kann, schimmert in der Nähe dezent. Was man gerade ansieht, bekommt dazu einen Umriss.
## Essen heilt und schimmert grün, Türen türkis, alles andere warm. Im Entzug übernimmt Entzugsleuchten.

const TAKT := 0.15
const TOENE := {"sache": Color("#ffb83d"), "heilt": Color("#5fe08a"), "tuer": Color("#3fd8d0"), "gast": Color("#ffb83d")}
## Mehr Dinge auf einmal schimmern nie, die nächsten zuerst
const HOECHSTENS := 14

## Netz -> Material, solange es schimmert
var an := {}
var ziel: Node3D
var _rest := 0.0
var _nah := {}
var _ziel := {}


func _init() -> void:
	name = "Hervorhebung"
	for art: String in TOENE:
		_nah[art] = _stoff(TOENE[art], 0.05, 0.30, 0.22)
		var stark := _stoff(TOENE[art], 0.13, 0.55, 0.30)
		if art != "gast":
			var u := ShaderMaterial.new()
			u.shader = load("res://shader/umriss.gdshader")
			u.set_shader_parameter("farbe", TOENE[art].lightened(0.15))
			stark.next_pass = u
		_ziel[art] = stark


func stark(art_: String) -> ShaderMaterial:
	return _ziel[art_]


func schwach(art_: String) -> ShaderMaterial:
	return _nah[art_]


static func _stoff(ton: Color, grund: float, saum: float, streifen: float) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = load("res://shader/hervorheben.gdshader")
	m.set_shader_parameter("farbe", ton)
	m.set_shader_parameter("grund", grund)
	m.set_shader_parameter("saum", saum)
	m.set_shader_parameter("streifen", streifen)
	return m


func _process(delta: float) -> void:
	_rest -= delta
	var f := Spiel.fistus
	if f == null or not is_instance_valid(f):
		return
	var neu: Node3D = f.haende.ziel if is_instance_valid(f.haende.ziel) else null
	if _rest > 0.0 and neu == ziel:
		return
	_rest = TAKT
	ziel = neu
	_setze(_suche(f))


func _setze(neu: Dictionary) -> void:
	for m: Variant in an:
		if is_instance_valid(m) and not neu.has(m) and m.material_overlay == an[m]:
			m.material_overlay = null
	var fertig := {}
	for m: MeshInstance3D in neu:
		# Was schon leuchtet, etwa im Entzug, bleibt so
		if m.material_overlay == null or m.material_overlay == an.get(m):
			if m.material_overlay != neu[m]:
				m.material_overlay = neu[m]
				if neu[m].next_pass:
					m.set_instance_shader_parameter("mitte", m.mesh.get_aabb().get_center() if m.mesh else Vector3.ZERO)
			fertig[m] = neu[m]
	an = fertig


func _suche(f: Fistus) -> Dictionary:
	var gefunden := {}
	if Spiel.szene != null or f.in_pruefung:
		return gefunden
	var weite := Werte.zahl("welt", "hervorheben.weite")
	var nahe: Array[Array] = []
	var dinge := get_tree().get_nodes_in_group("benutzbar") if Spiel.koerper.entzug == 0 else ([] as Array[Node])
	for n: Node3D in dinge:
		if n is Kaempfer or n == ziel or n.is_queued_for_deletion() or not n.is_visible_in_tree():
			continue
		var weit := n.global_position.distance_to(f.global_position)
		if weit < weite and not n.hinweis(f).is_empty():
			nahe.append([weit, n])
	nahe.sort_custom(func(a: Array, b: Array) -> bool: return a[0] < b[0])
	for e in nahe.slice(0, HOECHSTENS):
		for m in netze(e[1]):
			gefunden[m] = _nah[art(e[1])]
	if ziel:
		for m in netze(ziel):
			gefunden[m] = _ziel[art(ziel)]
	return gefunden


static func art(n: Node3D) -> String:
	if n is Tuer or n is Holztor:
		return "tuer"
	if n is Kaempfer:
		return "sache" if not n.liegt and n.sache else "gast"
	var was: String = n.konsum if n is Benutzbar else (n.sache.substanz() if "sache" in n and n.sache else "")
	return "heilt" if heilt(was) else "sache"


static func heilt(substanz: String) -> bool:
	return not substanz.is_empty() and Werte.gibt_es("substanzen", substanz + ".heilt") and Werte.zahl("substanzen", substanz + ".heilt") > 10.0


## Die sichtbaren Teile eines Dings. Bei stehenden Gästen nur, was sie in der Hand halten.
static func netze(n: Node3D) -> Array[MeshInstance3D]:
	var wurzel: Node = n
	if n is Benutzbar and n.netz and is_instance_valid(n.netz):
		wurzel = n.netz
	elif n is Kaempfer:
		if n.figur == null:
			return []
		wurzel = n.figur.sache_in_hand(n.sache_seite) if not n.liegt and n.sache else n.figur.skelett
	var liste: Array[MeshInstance3D] = []
	if wurzel == null:
		return liste
	if wurzel is MeshInstance3D:
		liste.append(wurzel)
	for m: MeshInstance3D in wurzel.find_children("*", "MeshInstance3D", true, false):
		if m.visible:
			liste.append(m)
	return liste
