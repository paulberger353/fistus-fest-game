class_name Hawaiigast
extends Gast
## Der letzte in der Schlange, ohne Kennung der andere, der im Vorspiel an die Tür darf. Er geht erst nach Hause, wenn sein Hemd weg ist.
## Wacht er vorher auf, bleibt es am Boden liegen, und er steht im Unterhemd wieder hinten an.

signal hemd_weg

## Farben von Hemd, Kragen und Blüten im Modell. Darunter trägt er ein Unterhemd.
const HEMD := [Color("#1f8c9a"), Color("#f2b21c"), Color("#f27a1c"), Color("#f2d04a"), Color("#ffe27a")]
const KRAGEN := Color("#1b7c8c")
const HAUT := Color("#d9a07a")
const UNTERHEMD := Color("#c9c2b8")

var hat_hemd := true
## Das Hemd am Boden, solange es keiner genommen hat
var liegendes: Hawaiihemd


static func neuer() -> Hawaiigast:
	var h := Hawaiigast.new()
	h.kennung = "hawaii"
	h.leben = Werte.zahl("figuren", "hawaii.leben")
	h.leben_max = h.leben
	h.stimme = "mann_hell"
	h.sache = Sache.neu("becher")
	h.steht_fest = true
	return h


func hinweis(f: Node3D) -> String:
	if liegt and hat_hemd and not fliegt:
		return Texte.text("wort.hemd")
	return super(f)


## Erst das Hemd, das nimmt E sofort
func hinweis_halten() -> String:
	return "" if hat_hemd else super()


func benutze(f: Node3D) -> void:
	if not (liegt and hat_hemd):
		super(f)
		return
	f.haende.greife(Werte.zahl("welt", "klauen.reissen"), func() -> void:
		if not hat_hemd:
			return
		hat_hemd = false
		_zieh_hemd_aus()
		_genommen(f))


func _genommen(f: Node3D) -> void:
	Ton.spiele("ausziehen", f.global_position, "koerper")
	f.haende.melde_diebstahl(global_position)
	hemd_weg.emit()


## Wo Fistus das Hemd herbekommt: am Mann oder daneben am Boden
func hemd_ort() -> Vector3:
	if is_instance_valid(liegendes):
		return liegendes.global_position + Vector3.UP * 0.9
	return huefte() + Vector3.UP * 0.9 if liegt else kopf() + Vector3.UP * 0.45


## Was der Testspieler dafür anfasst
func hemd_ziel() -> Node3D:
	return liegendes if is_instance_valid(liegendes) else self


## Malt das Hemd im Netz um: Arme und Kragen zeigen Haut, der Rest wird zum Unterhemd.
func _zieh_hemd_aus() -> void:
	for m: MeshInstance3D in figur.skelett.find_children("*", "MeshInstance3D", true, false):
		if m.skin == null:
			continue  # der Becher in seiner Hand
		m.mesh = Netzstufen.kopiere(m.mesh, func(teile: Array) -> void:
			var knochen: PackedInt32Array = teile[Mesh.ARRAY_BONES]
			var je := knochen.size() / (teile[Mesh.ARRAY_VERTEX] as PackedVector3Array).size()
			var farben: PackedColorArray = teile[Mesh.ARRAY_COLOR]
			for i in farben.size():
				var kragen := _gleich(KRAGEN, farben[i])
				if kragen or HEMD.any(_gleich.bind(farben[i])):
					var arm := m.skin.get_bind_name(knochen[i * je]).trim_prefix("Left").trim_prefix("Right") in ["Shoulder", "UpperArm", "LowerArm"]
					farben[i] = (HAUT if kragen or arm else UNTERHEMD).srgb_to_linear()
			teile[Mesh.ARRAY_COLOR] = farben)
		Materialien.anwenden(m)


## Ein Ton aus der Liste gegen eine Farbe aus dem Netz, die gerundet und linear vorliegt
static func _gleich(ton: Color, netz: Color) -> bool:
	var l := ton.srgb_to_linear()
	return absf(l.r - netz.r) + absf(l.g - netz.g) + absf(l.b - netz.b) < 0.03


func _aufgestanden() -> void:
	super()
	if not hat_hemd:
		return
	hat_hemd = false
	_zieh_hemd_aus()
	liegendes = Hawaiihemd.neues(func(f: Node3D) -> void:
		liegendes = null
		_genommen(f)
		if not liegt:
			tut = Tut.GEHT)
	liegendes.position = Vector3(global_position.x, maxf(global_position.y, 0.0), global_position.z)
	liegendes.rotation.y = rotation.y + 0.6
	Spiel.zone.add_child(liegendes)
	if kennung.is_empty():
		return  # Der andere Hemdträger war nicht in der Schlange, er hat genug
	tut = Tut.ALLTAG
	leben = leben_max
	durchsucht = false
	Spiel.zone.hawaii_zurueck(self)
