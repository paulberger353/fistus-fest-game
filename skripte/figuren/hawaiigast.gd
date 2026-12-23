class_name Hawaiigast
extends Gast
## Der letzte in der Schlange. Er geht erst nach Hause, wenn sein Hemd weg ist.

signal hemd_weg

## Farben von Hemd, Kragen und Blüten im Modell. Darunter trägt er ein Unterhemd.
const HEMD := [Color("#1f8c9a"), Color("#f2b21c"), Color("#f27a1c"), Color("#f2d04a"), Color("#ffe27a")]
const KRAGEN := Color("#1b7c8c")
const HAUT := Color("#d9a07a")
const UNTERHEMD := Color("#c9c2b8")

var hat_hemd := true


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
		Ton.spiele("ausziehen", global_position, "koerper")
		_zieh_hemd_aus()
		f.haende.melde_diebstahl(global_position)
		hemd_weg.emit())


## Malt das Hemd im Netz um: Arme und Kragen zeigen Haut, der Rest wird zum Unterhemd.
func _zieh_hemd_aus() -> void:
	for m: MeshInstance3D in figur.skelett.find_children("*", "MeshInstance3D", true, false):
		if m.skin == null:
			continue  # der Becher in seiner Hand
		var neu_ := ArrayMesh.new()
		for s in m.mesh.get_surface_count():
			var teile := m.mesh.surface_get_arrays(s)
			var knochen: PackedInt32Array = teile[Mesh.ARRAY_BONES]
			var je := knochen.size() / (teile[Mesh.ARRAY_VERTEX] as PackedVector3Array).size()
			var farben: PackedColorArray = teile[Mesh.ARRAY_COLOR]
			for i in farben.size():
				var kragen := _gleich(KRAGEN, farben[i])
				if kragen or HEMD.any(_gleich.bind(farben[i])):
					var arm := m.skin.get_bind_name(knochen[i * je]).trim_prefix("Left").trim_prefix("Right") in ["Shoulder", "UpperArm", "LowerArm"]
					farben[i] = (HAUT if kragen or arm else UNTERHEMD).srgb_to_linear()
			teile[Mesh.ARRAY_COLOR] = farben
			neu_.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, teile)
		m.mesh = neu_
		Materialien.anwenden(m)


## Ein Ton aus der Liste gegen eine Farbe aus dem Netz, die gerundet und linear vorliegt
static func _gleich(ton: Color, netz: Color) -> bool:
	var l := ton.srgb_to_linear()
	return absf(l.r - netz.r) + absf(l.g - netz.g) + absf(l.b - netz.b) < 0.03


func _aufgestanden() -> void:
	super()
	if hat_hemd:
		tut = Tut.ALLTAG
		leben = leben_max
		durchsucht = false
		Spiel.zone.hawaii_zurueck(self)
