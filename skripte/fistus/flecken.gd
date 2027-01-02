class_name Flecken
extends Node
## Blut, Bier, Kotze und die nasse Hose auf Fistus. Die Zähler stehen im Spielstand, gemalt wird im Shader.

const HOSE := Color("#2e2c36")
const KRAWATTE := Color("#c2141c")
## Größte eingebackene Helligkeit, ebenso in flecken.gdshader
const HELL := 1.5
const RUMPF := ["Spine", "Chest", "UpperChest", "LeftShoulder", "RightShoulder", "LeftUpperArm", "RightUpperArm"]

static var _netze := {}

var fistus: Fistus


static func leeren() -> void:
	_netze.clear()


func _ready() -> void:
	bereite(fistus.figur)


func _process(_delta: float) -> void:
	var m: ShaderMaterial = Materialien.hole("Flecken")
	for name_: String in ["blut", "bier", "kotze"]:
		m.set_shader_parameter(name_, Spiel.stand.flecken[name_])
	m.set_shader_parameter("nass", nass(Spiel.koerper.nass))


## 0 bis 1: Der Fleck läuft nach unten, bleibt und trocknet am Ende von unten her.
static func nass(rest: float) -> float:
	if rest <= 0.0:
		return 0.0
	var ganz := Werte.zahl("fistus", "drang.nass")
	return minf(minf((ganz - rest) / Werte.zahl("fistus", "drang.nass_laeuft"), 1.0), rest / Werte.zahl("fistus", "drang.nass_trocknet"))


## Gibt allen matten Flächen der Figur den Shader mit den Flecken und die Orte, an denen er malt.
## Nach einem Wechsel des Aussehens sind nur Körper und Krawatte dran, sonst färbt sich auch, was er hält.
static func bereite(figur: Figur, nur_koerper := false) -> void:
	for m: MeshInstance3D in figur.skelett.find_children("*", "MeshInstance3D", true, false):
		var hand := m.skin == null
		if hand and nur_koerper:
			continue
		# Körper, Krawatte und Hände sind schon im Modell vorbereitet. Köpfe behalten ihre Mimik
		if ist_fertig(m.mesh):
			Materialien.anwenden(m)
			continue
		if m.mesh is ArrayMesh and (m.mesh as ArrayMesh).get_blend_shape_count() > 0:
			continue
		if not hand and not m.has_meta("roh"):
			m.set_meta("roh", m.mesh)
		baue(m.mesh, m.skin)
		m.mesh = _netze[m.mesh]
		Materialien.anwenden(m)


static func ist_fertig(netz: Mesh) -> bool:
	var stoff := netz.surface_get_material(0) if netz != null and netz.get_surface_count() > 0 else null
	return stoff != null and stoff.resource_name == "Flecken"


## Wahr, wenn es noch nicht da war
static func baue(netz: Mesh, haut: Skin) -> bool:
	if _netze.has(netz):
		return false
	_netze[netz] = _mit_orten(netz, haut, haut == null)
	return true


static func _mit_orten(netz: Mesh, haut: Skin, hand: bool) -> ArrayMesh:
	var neu := ArrayMesh.new()
	for s in netz.get_surface_count():
		var stoff := netz.surface_get_material(s)
		var teile := netz.surface_get_arrays(s)
		if stoff == null or stoff.resource_name != "Flecken":
			_helligkeit(teile)
		if not hand:
			teile = Hosenfleck.schneide(teile, haut)
		var ecken: PackedVector3Array = teile[Mesh.ARRAY_VERTEX]
		var farben: PackedColorArray = teile[Mesh.ARRAY_COLOR]
		var knochen: PackedInt32Array = teile[Mesh.ARRAY_BONES] if teile[Mesh.ARRAY_BONES] else PackedInt32Array()
		var je := knochen.size() / ecken.size()
		var alt: PackedVector2Array = teile[Mesh.ARRAY_TEX_UV] if teile[Mesh.ARRAY_TEX_UV] else PackedVector2Array()
		var uv := PackedVector2Array()
		var uv2 := PackedVector2Array()
		for i in ecken.size():
			var teil := 4.0 if hand else 0.0
			# Ein Dreieck gehört ganz zu einem Teil, sonst mischt der Shader die Nummern
			var erste := i - i % 3
			if not hand and i < farben.size():
				if gleich(HOSE, farben[erste]):
					teil = 1.0
				elif gleich(KRAWATTE, farben[erste]):
					teil = 3.0
				elif je > 0 and haut.get_bind_name(knochen[erste * je]) in RUMPF:
					teil = 2.0
			if teil == 0.0:
				teil = 10.0 + clampf(alt[erste].y - 3.0, 0.0, 11.0) if erste < alt.size() and alt[erste].y > 2.5 else 10.0
			uv.append(Vector2(ecken[i].x, ecken[i].y) if teil != 1.0 else (teile[Mesh.ARRAY_TEX_UV] as PackedVector2Array)[i])
			uv2.append(Vector2(ecken[i].z, teil))
		teile[Mesh.ARRAY_TEX_UV] = uv
		teile[Mesh.ARRAY_TEX_UV2] = uv2
		neu.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, teile)
		if stoff == null or stoff.resource_name in ["", "Farbe"]:
			stoff = StandardMaterial3D.new()
			stoff.resource_name = "Flecken"
		neu.surface_set_material(s, stoff)
	return neu


## Die eingebackene Helligkeit wandert aus der Texturkoordinate ins Alpha, denn dort stehen gleich die Orte.
static func _helligkeit(teile: Array) -> void:
	if teile[Mesh.ARRAY_COLOR] == null:
		return
	var farben: PackedColorArray = teile[Mesh.ARRAY_COLOR]
	var licht: PackedVector2Array = teile[Mesh.ARRAY_TEX_UV] if teile[Mesh.ARRAY_TEX_UV] else PackedVector2Array()
	for i in farben.size():
		farben[i].a = (licht[i].x if i < licht.size() and licht[i].y > 2.5 else 1.0) / HELL
	teile[Mesh.ARRAY_COLOR] = farben


static func gleich(ton: Color, netz: Color) -> bool:
	var l := ton.srgb_to_linear()
	return absf(l.r - netz.r) + absf(l.g - netz.g) + absf(l.b - netz.b) < 0.02
