class_name Bau
extends RefCounted
## Baukasten für Räume aus Kästen, Schildern, Lichtern und Requisiten.
## Festes kommt unter das Wegenetz, damit alle Figuren darum herum laufen.

## Schilder: Punkte je Schriftgröße, Umriss und Zeilenbreite als Vielfaches der Schriftgröße
const PUNKTE := 128
const UMRISS := 0.156
const ZEILE := 14.0625

static var _farben := {}
static var _wuerfel: BoxMesh
static var _schriften := {}

var zone: Node3D
var fest: Node3D


func _init(zone_: Node3D, fest_: Node3D) -> void:
	zone = zone_
	fest = fest_


static func leeren() -> void:
	_farben.clear()
	_wuerfel = null
	_schriften.clear()


static func farbe(ton: Color, leuchten := 0.0, rau := 0.8) -> StandardMaterial3D:
	var name_ := "%s_%.1f_%.1f" % [ton.to_html(), leuchten, rau]
	if not _farben.has(name_):
		var s := StandardMaterial3D.new()
		s.albedo_color = ton
		s.roughness = rau
		if ton.a < 1.0:
			s.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		if leuchten > 0.0:
			s.emission_enabled = true
			s.emission = ton
			s.emission_energy_multiplier = leuchten
		_farben[name_] = s
	return _farben[name_]


## Nur das Aussehen eines Kastens. ort ist die Mitte der Unterseite.
static func klotz(ort: Vector3, groesse: Vector3, ton: Color, leuchten := 0.0, rau := 0.8) -> MeshInstance3D:
	if _wuerfel == null:
		_wuerfel = BoxMesh.new()
	var m := MeshInstance3D.new()
	m.mesh = _wuerfel
	m.scale = groesse
	m.position = ort + Vector3.UP * groesse.y / 2.0
	m.material_override = farbe(ton, leuchten, rau)
	return m


static func koerper(groesse: Vector3) -> StaticBody3D:
	var b := StaticBody3D.new()
	b.collision_layer = Kaempfer.EBENE_WELT
	b.collision_mask = 0
	var f := CollisionShape3D.new()
	var k := BoxShape3D.new()
	k.size = groesse
	f.shape = k
	f.position.y = groesse.y / 2.0
	b.add_child(f)
	return b


## Kasten mit Kollision
func kasten(ort: Vector3, groesse: Vector3, ton: Color, leuchten := 0.0) -> StaticBody3D:
	var b := koerper(groesse)
	b.position = ort
	b.add_child(klotz(Vector3.ZERO, groesse, ton, leuchten))
	fest.add_child(b)
	return b


## Unsichtbare Sperre
func sperre(ort: Vector3, groesse: Vector3) -> StaticBody3D:
	var b := koerper(groesse)
	b.position = ort
	fest.add_child(b)
	return b


func boden(von: Vector2, bis: Vector2, ton: Color, hoehe := 0.0) -> void:
	var g := Vector3(bis.x - von.x, 0.4, bis.y - von.y)
	kasten(Vector3((von.x + bis.x) / 2.0, hoehe - 0.4, (von.y + bis.y) / 2.0), g, ton)


## Nur Farbe auf dem Boden
func flaeche(von: Vector2, bis: Vector2, ton: Color, leuchten := 0.0, hoehe := 0.0) -> MeshInstance3D:
	var m := klotz(Vector3((von.x + bis.x) / 2.0, hoehe, (von.y + bis.y) / 2.0), Vector3(bis.x - von.x, 0.012, bis.y - von.y), ton, leuchten)
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	zone.add_child(m)
	return m


## Gerade Wand zwischen zwei Punkten mit Türöffnungen: [Mitte entlang der Wand, Breite, Höhe]
func wand(von: Vector2, bis: Vector2, hoehe: float, ton: Color, oeffnungen := [], dick := 0.3) -> void:
	var laengs_x := absf(bis.x - von.x) > absf(bis.y - von.y)
	var a := von.x if laengs_x else von.y
	var e := bis.x if laengs_x else bis.y
	var stelle := a
	var liste := oeffnungen.duplicate()
	liste.sort_custom(func(p: Array, q: Array) -> bool: return p[0] < q[0])
	for o: Array in liste:
		_wandstueck(von, laengs_x, stelle, o[0] - o[1] / 2.0, 0.0, hoehe, ton, dick)
		if o[2] < hoehe:
			_wandstueck(von, laengs_x, o[0] - o[1] / 2.0, o[0] + o[1] / 2.0, o[2], hoehe, ton, dick)
		stelle = o[0] + o[1] / 2.0
	_wandstueck(von, laengs_x, stelle, e, 0.0, hoehe, ton, dick)


func _wandstueck(von: Vector2, laengs_x: bool, a: float, e: float, ab: float, bis: float, ton: Color, dick: float) -> void:
	if e - a < 0.01:
		return
	var m := (a + e) / 2.0
	var ort := Vector3(m, ab, von.y) if laengs_x else Vector3(von.x, ab, m)
	kasten(ort, Vector3(e - a, bis - ab, dick) if laengs_x else Vector3(dick, bis - ab, e - a), ton)


## Requisite ohne Kollision
func netz(name_: String, ort: Vector3, dreh := 0.0, gross := 1.0) -> Node3D:
	var n := Sache.hole_netz(name_)
	n.position = ort
	n.rotation_degrees.y = dreh
	n.scale = Vector3.ONE * gross
	zone.add_child(n)
	return n


## Requisite mit Kollision in der Größe des Modells
func moebel(name_: String, ort: Vector3, dreh := 0.0, gross := 1.0) -> StaticBody3D:
	var n: MeshInstance3D = Sache.hole_netz(name_)
	var b := koerper(n.mesh.get_aabb().size * gross)
	b.position = ort
	b.rotation_degrees.y = dreh
	n.scale = Vector3.ONE * gross
	b.add_child(n)
	fest.add_child(b)
	return b


## Viele gleiche Requisiten ohne Kollision in einem Zeichenaufruf: [Ort, Drehung in Grad, Größe]
func reihe(name_: String, liste: Array, schatten := true) -> MultiMeshInstance3D:
	var vorlage: MeshInstance3D = Sache.hole_netz(name_)
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = vorlage.mesh.duplicate()
	for i in mm.mesh.get_surface_count():
		mm.mesh.surface_set_material(i, vorlage.get_surface_override_material(i))
	vorlage.free()
	mm.instance_count = liste.size()
	for i in liste.size():
		var gross: float = liste[i][2] if liste[i].size() > 2 else 1.0
		mm.set_instance_transform(i, Transform3D(Basis(Vector3.UP, deg_to_rad(liste[i][1])).scaled(Vector3.ONE * gross), liste[i][0]))
	var m := MultiMeshInstance3D.new()
	m.multimesh = mm
	if not schatten:
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	zone.add_child(m)
	return m


## Schrift für die Welt als Abstandsfeld: nah in jeder Größe scharf, fern bleibt die Kante weich und ruhig.
## Ohne Mipmaps, denn darin laufen benachbarte Zeichen ineinander und hinterlassen Striche neben dem Text.
static func weltschrift(name_: String) -> FontFile:
	if not _schriften.has(name_):
		var f := FontFile.new()
		f.data = Flaechen.schrift(name_).data
		f.multichannel_signed_distance_field = true
		f.msdf_size = 64
		f.msdf_pixel_range = 16
		_schriften[name_] = f
	return _schriften[name_]


## Text in der Welt. gross ist die Schriftgröße in Metern, umriss ein Anteil davon.
static func beschriftung(text: String, gross: float, ton := Color.WHITE, leuchtet := false, schrift := "titel", umriss := UMRISS) -> Label3D:
	var l := Label3D.new()
	l.text = text
	l.font = weltschrift(schrift)
	l.font_size = PUNKTE
	l.pixel_size = gross / PUNKTE
	l.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	# Dunkle Schrift braucht keinen schwarzen Umriss, er würde die Buchstaben nur zusetzen
	l.outline_size = roundi(umriss * PUNKTE) if ton.get_luminance() > 0.2 else 0
	l.modulate = ton
	l.shaded = not leuchtet
	l.width = ZEILE * PUNKTE
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return l


func schild(text: String, ort: Vector3, dreh := 0.0, gross := 0.3, ton := Color.WHITE, leuchtet := false) -> Label3D:
	var l := beschriftung(text, gross, ton, leuchtet)
	l.position = ort
	l.rotation_degrees.y = dreh
	zone.add_child(l)
	return l


## Schild mit eigener Tafel dahinter. art: blech, pappe oder papier. breite begrenzt die Zeile in Metern.
## Jeder Satz bekommt eine eigene Zeile.
func tafel(text: String, ort: Vector3, dreh: float, gross: float, ton: Color, grund: Color, art := "blech", breite := 0.0) -> Label3D:
	var l := schild(RegEx.create_from_string("(?<=\\D[.:!?]) ").sub(text, "\n", true), ort, dreh, gross, ton)
	l.outline_size = 0
	if breite > 0.0:
		l.width = breite / l.pixel_size
	l.add_child(Schriftzug.tafel(textmass(l), grund, art, hash(text)))
	return l


## Breite und Höhe des umbrochenen Texts in Metern
static func textmass(l: Label3D) -> Vector2:
	return l.font.get_multiline_string_size(l.text, HORIZONTAL_ALIGNMENT_CENTER, l.width, l.font_size) * l.pixel_size


func licht(ort: Vector3, ton: Color, kraft: float, weite: float) -> OmniLight3D:
	var o := OmniLight3D.new()
	o.position = ort
	o.light_color = ton
	o.light_energy = kraft
	o.omni_range = weite
	zone.add_child(o)
	return o


func strahler(von: Vector3, nach: Vector3, ton: Color, kraft: float, winkel: float, weite := 16.0, schatten := false) -> SpotLight3D:
	var s := SpotLight3D.new()
	zone.add_child(s)
	s.look_at_from_position(von, nach, Vector3.FORWARD if absf((nach - von).normalized().y) > 0.98 else Vector3.UP)
	s.light_color = ton
	s.light_energy = kraft
	s.spot_angle = winkel
	s.spot_range = weite
	s.spot_attenuation = 0.7
	s.shadow_enabled = schatten
	return s


func umgebung(himmel: Color, grundlicht: Color, kraft: float, nebel := 0.0) -> Environment:
	var e := Environment.new()
	e.background_mode = Environment.BG_COLOR
	e.background_color = himmel
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = grundlicht
	e.ambient_light_energy = kraft
	e.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	e.tonemap_white = 3.0
	e.glow_enabled = true
	e.glow_intensity = 0.5
	e.glow_bloom = 0.02
	e.glow_hdr_threshold = 1.0
	e.ssao_enabled = true
	if nebel > 0.0:
		e.volumetric_fog_enabled = true
		e.volumetric_fog_density = nebel
		e.volumetric_fog_albedo = grundlicht
	e.adjustment_enabled = true
	e.adjustment_saturation = 1.1
	var w := WorldEnvironment.new()
	w.environment = e
	zone.add_child(w)
	return e


## Einrichtung, die umkippen kann. Das Aussehen kommt von mit() oder als einfacher Kasten.
func ding(kennung: String, ort: Vector3, groesse: Vector3, tritte := 1, klang := "tisch_kippt", art := "zerstoeren") -> Zerstoerbar:
	var z := Zerstoerbar.neu(kennung, groesse, tritte, klang)
	z.art = art
	z.position = ort
	fest.add_child(z)
	return z


## Runder Stehtisch, 1,1 m hoch
func stehtisch(kennung: String, ort: Vector3) -> Zerstoerbar:
	var z := ding(kennung, ort, Vector3(0.7, 1.1, 0.7))
	z.mit(klotz(Vector3(0, 1.05, 0), Vector3(0.7, 0.05, 0.7), Color("#5a3a28")))
	z.mit(klotz(Vector3.ZERO, Vector3(0.1, 1.05, 0.1), Color("#333038")))
	z.mit(klotz(Vector3.ZERO, Vector3(0.5, 0.04, 0.5), Color("#333038")))
	return z


func tisch(kennung: String, ort: Vector3, groesse: Vector3, ton := Color("#6b4630"), tritte := 2) -> Zerstoerbar:
	var z := ding(kennung, ort, groesse, tritte)
	z.mit(klotz(Vector3(0, groesse.y - 0.05, 0), Vector3(groesse.x, 0.05, groesse.z), ton))
	for x: float in [-1, 1]:
		z.mit(klotz(Vector3(x * (groesse.x / 2.0 - 0.06), 0, 0), Vector3(0.06, groesse.y - 0.05, groesse.z * 0.8), ton.darkened(0.3)))
	return z


## Klappbank aus dem Biergarten, 2,2 m lang, mit angeschlagenem Lack
func bierbank(kennung: String, ort: Vector3, dreh := 0.0) -> Zerstoerbar:
	var z := ding(kennung, ort, Vector3(2.2, 0.48, 0.27), int(Werte.zahl("welt", "tritte.tisch")))
	z.rotation_degrees.y = dreh
	var holz := Color("#c9822e")
	z.mit(klotz(Vector3(0, 0.43, 0), Vector3(2.2, 0.05, 0.27), holz))
	for p: Array in [[-0.72, 0.07, 0.24], [0.31, -0.08, 0.31], [0.93, 0.09, 0.13]]:
		z.mit(klotz(Vector3(p[0], 0.478, p[1]), Vector3(p[2], 0.004, 0.07), holz.darkened(0.35)))
	for x: float in [-0.78, 0.78]:
		z.mit(klotz(Vector3(x, 0, 0), Vector3(0.05, 0.43, 0.05), Color("#3f5a46")))
		z.mit(klotz(Vector3(x, 0, 0), Vector3(0.05, 0.03, 0.42), Color("#3f5a46")))
		z.mit(klotz(Vector3(x, 0.38, 0), Vector3(0.05, 0.05, 0.25), Color("#3f5a46")))
		z.mit(klotz(Vector3(x * 0.62, 0.22, 0), Vector3(0.36, 0.03, 0.03), Color("#3f5a46")))
	return z


func stapel(kennung: String, ort: Vector3, groesse: Vector3, ton := Color("#54432f")) -> Zerstoerbar:
	var z := Kistenstapel.neu_stapel(kennung, groesse)
	z.position = ort
	for i in 3:
		var h := groesse.y / 3.0
		z.mit(klotz(Vector3((i % 2) * 0.08 - 0.04, h * i, 0), Vector3(groesse.x - 0.1, h - 0.03, groesse.z - 0.1), ton.lightened(i * 0.06)))
	fest.add_child(z)
	return z
