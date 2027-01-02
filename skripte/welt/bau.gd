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
## Meldet sich beim Bauen selbst, Grundlage der Übersichtskarte
var riss := Grundriss.new()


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


## Fester Farbton mit Glanz, Schmutz und Kratzern je Stoffklasse (Kulisse.HOLZ, Kulisse.METALL …), -1 rät aus der Farbe
static func stoff(ton: Color, klasse := -1) -> ShaderMaterial:
	if klasse < 0:
		klasse = Kulisse.rate(ton)
	var name_ := "%s/%d" % [ton.to_html(false), klasse]
	if not _farben.has(name_):
		var s: ShaderMaterial = Materialien.hole("Kulisse").duplicate()
		s.set_shader_parameter("grundton", ton)
		s.set_shader_parameter("grundklasse", klasse)
		s.set_shader_parameter("kante", 0.03)
		s.set_shader_parameter("saum", 0.03)
		_farben[name_] = s
	return _farben[name_]


## Farbton eines Klotzes, egal welches Material er trägt
static func ton_von(m: Material) -> Color:
	if m is StandardMaterial3D:
		return m.albedo_color
	var ton: Variant = (m as ShaderMaterial).get_shader_parameter("grundton") if m is ShaderMaterial else null
	return ton if ton is Color else Color.WHITE


## Nur das Aussehen eines Kastens. ort ist die Mitte der Unterseite. klasse: Stoffklasse, -1 rät aus der Farbe.
static func klotz(ort: Vector3, groesse: Vector3, ton: Color, leuchten := 0.0, rau := 0.8, klasse := -1) -> MeshInstance3D:
	if _wuerfel == null:
		_wuerfel = BoxMesh.new()
	var m := MeshInstance3D.new()
	m.mesh = _wuerfel
	m.scale = groesse
	m.position = ort + Vector3.UP * groesse.y / 2.0
	m.material_override = farbe(ton, leuchten, rau) if leuchten > 0.0 or ton.a < 1.0 or rau != 0.8 else stoff(ton, klasse)
	return m


## b: eigener Körper statt eines namenlosen, etwa ein Möbelstück
static func koerper(groesse: Vector3, b: StaticBody3D = null) -> StaticBody3D:
	if b == null:
		b = StaticBody3D.new()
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
func kasten(ort: Vector3, groesse: Vector3, ton: Color, leuchten := 0.0, klasse := -1) -> StaticBody3D:
	var b := koerper(groesse)
	b.position = ort
	b.add_child(klotz(Vector3.ZERO, groesse, ton, leuchten, 0.8, klasse))
	fest.add_child(b)
	return b


## Unsichtbare Sperre
func sperre(ort: Vector3, groesse: Vector3) -> StaticBody3D:
	var b := koerper(groesse)
	b.position = ort
	fest.add_child(b)
	return b


func boden(von: Vector2, bis: Vector2, ton: Color, hoehe := 0.0, klasse := -1) -> void:
	var g := Vector3(bis.x - von.x, 0.4, bis.y - von.y)
	kasten(Vector3((von.x + bis.x) / 2.0, hoehe - 0.4, (von.y + bis.y) / 2.0), g, ton, 0.0, klasse)


## Nur Farbe auf dem Boden
func flaeche(von: Vector2, bis: Vector2, ton: Color, leuchten := 0.0, hoehe := 0.0) -> MeshInstance3D:
	var m := klotz(Vector3((von.x + bis.x) / 2.0, hoehe, (von.y + bis.y) / 2.0), Vector3(bis.x - von.x, 0.012, bis.y - von.y), ton, leuchten)
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	zone.add_child(m)
	return m


## Gerade Wand zwischen zwei Punkten mit Türöffnungen: [Mitte entlang der Wand, Breite, Höhe]
## ab: Höhe des Bodens, auf dem sie steht. hoehe zählt von dort.
func wand(von: Vector2, bis: Vector2, hoehe: float, ton: Color, oeffnungen := [], dick := 0.3, ab := 0.0) -> void:
	var laengs_x := absf(bis.x - von.x) > absf(bis.y - von.y)
	riss.waende.append({"von": von, "bis": bis, "ab": ab, "hoch": hoehe})
	for o: Array in oeffnungen:
		riss.tueren.append({"ort": Vector2(o[0], von.y) if laengs_x else Vector2(von.x, o[0]), "breite": o[1], "laengs_x": laengs_x, "hoehe": ab})
	var a := von.x if laengs_x else von.y
	var e := bis.x if laengs_x else bis.y
	var stelle := a
	var liste := oeffnungen.duplicate()
	liste.sort_custom(func(p: Array, q: Array) -> bool: return p[0] < q[0])
	for o: Array in liste:
		_wandstueck(von, laengs_x, stelle, o[0] - o[1] / 2.0, ab, ab + hoehe, ton, dick)
		if o[2] < hoehe:
			_wandstueck(von, laengs_x, o[0] - o[1] / 2.0, o[0] + o[1] / 2.0, ab + o[2], ab + hoehe, ton, dick)
		stelle = o[0] + o[1] / 2.0
	_wandstueck(von, laengs_x, stelle, e, ab, ab + hoehe, ton, dick)


func _wandstueck(von: Vector2, laengs_x: bool, a: float, e: float, ab: float, bis: float, ton: Color, dick: float) -> void:
	if e - a < 0.01:
		return
	var m := (a + e) / 2.0
	var ort := Vector3(m, ab, von.y) if laengs_x else Vector3(von.x, ab, m)
	kasten(ort, Vector3(e - a, bis - ab, dick) if laengs_x else Vector3(dick, bis - ab, e - a), ton)


## Treppe oder Rampe von der Mitte der unteren zur Mitte der oberen Kante, höchstens 38° steil.
## Zu gehen ist eine glatte Schräge, sichtbar sind Stufen. sichtbar = false lässt das Aussehen der Zone.
func treppe(unten: Vector3, oben: Vector3, breite: float, ton: Color, stufen := true, sichtbar := true) -> void:
	riss.treppen.append({"von": unten, "bis": oben, "breite": breite})
	var weg := oben - unten
	var flach := Vector3(weg.x, 0, weg.z)
	var richtung := flach.normalized()
	var schraeg := weg.normalized()
	var quer := Vector3.UP.cross(richtung)
	var dick := 0.3
	var b := StaticBody3D.new()
	b.collision_layer = Kaempfer.EBENE_WELT
	b.collision_mask = 0
	var form := CollisionShape3D.new()
	var k := BoxShape3D.new()
	k.size = Vector3(breite, dick, weg.length())
	form.shape = k
	b.add_child(form)
	var hoch := schraeg.cross(quer).normalized()
	b.transform = Transform3D(Basis(quer, hoch, schraeg), (unten + oben) / 2.0 - hoch * dick / 2.0)
	fest.add_child(b)
	if not sichtbar:
		return
	var dreh := rad_to_deg(atan2(richtung.x, richtung.z))
	var n := maxi(1, roundi(weg.y / 0.18)) if stufen else 1
	if not stufen:
		var platte := klotz(Vector3.ZERO, Vector3(breite, 0.12, weg.length()), ton)
		platte.transform = Transform3D(b.basis * Basis.from_scale(platte.scale), (unten + oben) / 2.0 - hoch * 0.06)
		zone.add_child(platte)
		return
	for i in n:
		var hoehe := weg.y * (i + 1.0) / n
		var m := klotz(unten + flach * (i + 0.5) / n + Vector3.UP * (hoehe - weg.y / n - 0.02), Vector3(breite, weg.y / n + 0.02, flach.length() / n + 0.03), ton.lightened(0.04 * (i % 2)))
		m.rotation_degrees.y = dreh
		zone.add_child(m)


## Raum mit Namen für Übersichtskarte und Ortsangaben. name_ ist ein Eintrag aus den Texten („raum.…").
func raum(name_: String, von: Vector2, bis: Vector2, hoehe := 0.0, decke := 3.5, zeichen := "") -> void:
	riss.raum(name_, Rect2(von, bis - von), hoehe, decke, zeichen)


## Ding, das auf der Karte eingezeichnet ist: Theke, Bühne, Wahrzeichen
func marke(name_: String, ort: Vector3, groesse := Vector2.ZERO, art := "ding") -> void:
	riss.marken.append({"name": name_, "ort": ort, "groesse": groesse, "art": art})


## Etwas abseits des Hauptwegs. Kommt Fistus näher als umkreis, steht es auf der Karte und zählt als entdeckt.
func entdeckung(name_: String, ort: Vector3, umkreis := 2.0) -> void:
	riss.entdeckungen.append({"name": name_, "ort": ort, "umkreis": umkreis})


## Requisite ohne Kollision
func netz(name_: String, ort: Vector3, dreh := 0.0, gross := 1.0) -> Node3D:
	var n := Sache.hole_netz(name_)
	n.position = ort
	n.rotation_degrees.y = dreh
	n.scale = Vector3.ONE * gross
	zone.add_child(n)
	return n


## Requisite mit Kollision in der Größe des Modells
func moebel(name_: String, ort: Vector3, dreh := 0.0, gross := 1.0) -> Moebelstueck:
	var n: MeshInstance3D = Sache.hole_netz(name_)
	var b := Moebelstueck.new()
	koerper(n.mesh.get_aabb().size * gross, b)
	b.art = name_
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
	spiegele(grundlicht, himmel)
	return e


## Farben, die sich in Metall, Lack, Glas und Nässe spiegeln. licht ist das schmale helle Band.
static func spiegele(oben: Color, unten: Color, licht_ := Color("#e8b8c4")) -> void:
	RenderingServer.global_shader_parameter_set("spiegel_oben", oben.lerp(Color("#3a2c4a"), 0.4))
	RenderingServer.global_shader_parameter_set("spiegel_unten", unten.lerp(Color("#0c0810"), 0.5))
	RenderingServer.global_shader_parameter_set("spiegel_licht", licht_)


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
	z.mit(Einrichtung.stehtisch(hash(kennung) % 97))
	z.mit(RaumFein.dazu("stehtisch_%d" % (hash(kennung) % 97 % 4)))
	return z


func tisch(kennung: String, ort: Vector3, groesse: Vector3, ton := Color("#6b4630"), tritte := 2) -> Zerstoerbar:
	var z := ding(kennung, ort, groesse, tritte)
	z.mit(Einrichtung.tisch(groesse, ton))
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
	z.mit(Einrichtung.stapel(groesse, ton, hash(kennung) % 97))
	fest.add_child(z)
	return z
