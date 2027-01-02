class_name BackstageDurchblick
extends Node3D
## Blick aus dem Bühneneingang: die Clubbühne von der Seite, Udo am Pult, davor die Menge und die Halle.
## Alles sind Teile aus dem Club. Hin kommt man nicht, deshalb ist es nur Bild, ohne Kollision.
## Da ist es nur, solange Fistus beim Vorhang steht. Die Netze lädt ein zweiter Faden, damit nichts stockt.
##
## Gebaut wird in Clubkoordinaten: Bühne bei z -20 bis -12 auf 1 m, Halle davor. Der Knoten ist umgedreht und so gelegt,
## dass der rechte Bühnenrand hinter der Absperrung liegt.

## Ort des Clubnullpunkts in Zone 3
const LAGE := Vector3(51.65, -0.25, -13.5)
const DATEI := "backstage_durchblick"
const QUELLEN := ["res://skripte/zonen/backstage_durchblick.gd", "res://skripte/zonen/club_kulisse.gd", "res://skripte/welt/kulisse.gd"]
## Weiter rechts steckt schon das Lager
const RAND_BUEHNE := 7.3
const RAND_HALLE := 8.2
const FELD := 6.0
## Eigene Ebene: Das Licht der Bühne fällt nicht durch die Wand ins Lager
const EBENE := 1 << 10
const PULT := Vector3(0, 1.0, -17.2)
const UDO := Vector3(1.15, 1.0, -18.12)
## Seine rechte Hand auf dem Plattenteller
const TELLER := Vector3(1.0, 2.69, -17.42)
const LEUTE := 84
const VORN := Rect2(-6.8, -11.3, 13.4, 9.6)

var _uhr := 0.0
var _udo_arm: Klebearm
var _lichter: Array[Light3D] = []
var _kraft: Array[float] = []


## Alle Netze, in Felder zerlegt. Fürs Backen und falls die Datei fehlt.
static func baue_netze() -> Array:
	var felder := []
	for t: Array in [["halle", ClubKulisse._halle, RAND_HALLE], ["decke", ClubKulisse._decke, RAND_HALLE], ["theke", ClubKulisse._theke, RAND_HALLE], ["buehne", ClubKulisse._buehne, RAND_BUEHNE], ["huelle", huelle, 99.0]]:
		var k := Kulisse.new(hash(t[0]) % 1000)
		t[1].call(k)
		felder.append_array(Netzlager.kacheln(_beschneide(k.netze(), t[2]), FELD))
	return felder


## Nur Dreiecke links vom Rand
static func _beschneide(netze: Dictionary, rand_: float) -> Dictionary:
	var d := {}
	for s: String in netze:
		var a: Array = netze[s].surface_get_arrays(0)
		var orte: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
		var da := PackedInt32Array()
		for i in range(0, orte.size(), 3):
			if maxf(orte[i].x, maxf(orte[i + 1].x, orte[i + 2].x)) < rand_:
				da.append(i)
		if not da.is_empty():
			d[s] = BackstageRaum._auszug(a, da)
	return d


## Was im Club Wände, Boden und Decke mit Kollision sind, hier als glatte Flächen
static func huelle(k: Kulisse) -> void:
	var dunkel := Color("#2e2233")
	k.matte(Vector3(-3.4, 0.0, 0), Vector2(23.4, 24), dunkel)
	k.quader(Vector3(0, 0, -16), Vector3(15.98, 1.0, 7.98), Color("#2a1a3c"))
	k.stelle(Vector3(0, 0, -19.95))
	for i in 16:
		k.feld(Vector2(-7.5 + i, 4.5), Vector2(1.0, 9.0), 0.0, k.schwanke(Color("#241820"), 0.1))
	k.stelle(Vector3(-7.95, 0, -16), 90)
	k.feld(Vector2(0, 4.5), Vector2(8.0, 9.0), 0.0, Color("#241820"))
	k.stelle(Vector3(-14.9, 0, 0), 90)
	k.feld(Vector2(0, 3.5), Vector2(24.0, 7.0), 0.0, Color("#3a2440"))
	k.stelle(Vector3(0, 0, 11.9), 180)
	k.feld(Vector2(0, 3.5), Vector2(30.0, 7.0), 0.0, Color("#3a2440"))
	k.stelle(Vector3(-11.5, 0, -11.95))
	k.feld(Vector2(0, 3.5), Vector2(7.0, 7.0), 0.0, Color("#3a2440"))
	k.stelle(Vector3.ZERO)
	for i in 6:
		k.quader(Vector3(-3, 6.3, -10 + i * 4), Vector3(23, 0.4, 0.3), Color("#2c1b2c"))
	# Decke über Bühne und Halle, von unten gesehen
	k.viereck(Vector3(-15, 7.0, 12), Vector3(9, 7.0, 12), Vector3(9, 7.0, -12), Vector3(-15, 7.0, -12), Color("#171216"))
	k.viereck(Vector3(-8, 8.0, -12), Vector3(9, 8.0, -12), Vector3(9, 8.0, -20), Vector3(-8, 8.0, -20), Color("#171216"))
	k.viereck(Vector3(-15, 8.0, -12), Vector3(9, 8.0, -12), Vector3(9, 7.0, -12), Vector3(-15, 7.0, -12), Color("#171216"))
	# Bodenplatten der Tanzfläche
	k.stoff = "hell"
	for x in 12:
		for z in 10:
			k.matte(Vector3(-5.5 + x, 0.02, -7.5 + z), Vector2(0.94, 0.94), [Color("#5a1840"), Color("#1a3a5a"), Color("#5a3a14"), Color("#32205a")][(x * 5 + z * 7) % 4])
	k.stoff = "matt"


## Schon im Hintergrund laden, bevor er da ist
static func hole_vor() -> void:
	var pfad := "res://modelle/%s.res" % DATEI
	if ResourceLoader.exists(pfad) and ResourceLoader.load_threaded_get_status(pfad) == ResourceLoader.THREAD_LOAD_INVALID_RESOURCE:
		ResourceLoader.load_threaded_request(pfad)


## Sind die Netze fertig geladen?
static func bereit() -> bool:
	var pfad := "res://modelle/%s.res" % DATEI
	return not ResourceLoader.exists(pfad) or ResourceLoader.load_threaded_get_status(pfad) in [ResourceLoader.THREAD_LOAD_LOADED, ResourceLoader.THREAD_LOAD_INVALID_RESOURCE]


func _ready() -> void:
	name = "Durchblick"
	position = LAGE
	rotation.y = PI
	var kacheln: Array = Netzlager.hole(DATEI, QUELLEN).get("kacheln", {}).get("alles", [])
	if kacheln.is_empty():
		kacheln = baue_netze()
	for t: Dictionary in kacheln:
		Kulisse.haenge_an(self, t)
	var bau := Bau.new(self, self)
	bau.netz("djpult", PULT, 0, 1.3).add_child(ClubFein.dazu("pult", 26.0))
	var schild := Neonschild.neu(Texte.alle("schild.buehne")[0])
	schild.position = Vector3(0, 5.6, -19.3)
	add_child(schild)
	var udo := Figur.spielfigur("udo", Color.WHITE)
	udo.position = UDO
	udo.rotation.y = PI
	udo.grundhaltung = "tanzen_1"
	add_child(udo)
	udo.laufe(0.0)
	_udo_arm = Klebearm.new()
	udo.skelett.add_child(_udo_arm)
	_stelle_menge()
	add_child(Spiel_.new())
	_beleuchte()
	for n: Node in find_children("*", "VisualInstance3D", true, false):
		if n is Light3D:
			n.light_cull_mask = EBENE
		else:
			n.layers = EBENE


func _beleuchte() -> void:
	for l: Array in [
		[Vector3(0, 4.6, -15.6), Color("#ffc67a"), 5.0, 7.5], [Vector3(-5, 4.4, -17.4), Color("#7ad0ff"), 3.4, 7.0], [Vector3(5, 4.2, -17.0), Color("#ff9ae0"), 3.4, 6.5],
		[Vector3(-1, 4.6, -9.0), Color("#ff4fa0"), 4.6, 9.0], [Vector3(4.4, 4.4, -6.0), Color("#b04aff"), 4.0, 9.0], [Vector3(-8.5, 4.2, -4.0), Color("#ffa850"), 3.8, 9.5],
		[Vector3(0, 4.6, 4.0), Color("#4f7aff"), 3.4, 10.0]]:
		var o := OmniLight3D.new()
		o.position = l[0]
		o.light_color = l[1]
		o.light_energy = l[2]
		o.omni_range = l[3]
		add_child(o)
		_lichter.append(o)
		_kraft.append(l[2])


## Ein Netz je Vorbild. Die Vorderen sind genau, wer weiter weg steht, ist gröber.
func _stelle_menge() -> void:
	var z := RandomNumberGenerator.new()
	z.seed = 41
	var gruppen := {}
	var orte: Array[Vector2] = []
	for i in LEUTE:
		var o := Vector2.ZERO
		for v in 20:
			o = Vector2(z.randf_range(VORN.position.x, VORN.end.x), lerpf(VORN.position.y, VORN.end.y, pow(z.randf(), 1.3)))
			if orte.all(func(p: Vector2) -> bool: return p.distance_to(o) > 0.62):
				break
		orte.append(o)
		var nah := o.distance_to(Vector2(8.6, -16)) < 10.5
		var name_ := "menge%d%s" % [i % Menge.VORBILDER.size() + 1, "" if nah else "_fern"]
		var blick := Vector2(z.randf_range(-1.2, 1.2), -17.2) - o
		gruppen.get_or_add(name_, []).append(Transform3D(Basis(Vector3.UP, atan2(blick.x, blick.y) + z.randf_range(-0.25, 0.25)).scaled(Vector3.ONE * z.randf_range(0.94, 1.06)), Vector3(o.x, 0.0, o.y)))
	var stoff := ShaderMaterial.new()
	stoff.shader = load("res://shader/menge.gdshader")
	for name_: String in gruppen:
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_colors = true
		mm.use_custom_data = true
		mm.mesh = Menge._hole_netz(name_)
		mm.instance_count = gruppen[name_].size()
		for i: int in mm.instance_count:
			var h: Color = Menge.HEMDEN[z.randi() % Menge.HEMDEN.size()].srgb_to_linear()
			mm.set_instance_transform(i, gruppen[name_][i])
			mm.set_instance_color(i, Color.WHITE)
			mm.set_instance_custom_data(i, Color(h.r, h.g, h.b, z.randf()))
		var mi := MultiMeshInstance3D.new()
		mi.multimesh = mm
		mi.material_override = stoff
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(mi)


func _process(delta: float) -> void:
	_uhr += delta
	# Er schiebt die Platte vor und zurück, dazwischen lässt er sie laufen
	var schiebt := clampf(sin(_uhr * 0.9) * 3.0, 0.0, 1.0)
	_udo_arm.ziele["Right"] = to_global(TELLER + Vector3(0.11 * sin(_uhr * 9.0) * schiebt, 0.03 + 0.05 * (1.0 - schiebt), -0.02))
	for i in _lichter.size():
		_lichter[i].light_energy = _kraft[i] * (0.78 + 0.32 * absf(sin(_uhr * (1.9 + i * 0.37) + i * 1.7)))


## Das Lichtspiel des Clubs ohne Strahler. Punkte und Laser enden am Rand, sonst flögen sie durchs Lager.
class Spiel_ extends Lichtspiel:
	func _setze_punkte() -> void:
		super()
		for i in PUNKTE:
			if _flecken.get_instance_transform(i).origin.x > RAND_HALLE:
				_flecken.set_instance_transform(i, Transform3D(Basis().scaled(Vector3.ONE * 0.0001), Vector3(0, -1, 0)))

	func _setze_laser() -> void:
		super()
		for i in LASER:
			var t := _laser.get_instance_transform(i)
			var von := t.origin - t.basis.z / 2.0
			if von.x + t.basis.z.x > RAND_HALLE:
				var f := (RAND_HALLE - von.x) / t.basis.z.x
				t.basis.z *= f
				t.origin = von + t.basis.z / 2.0
				_laser.set_instance_transform(i, t)
