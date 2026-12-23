class_name Glut
extends Node
## Was Fistus im Mund glüht: Zigarette oder Joint. Die Hand bleibt frei, wirken tut es nicht.
## Zigaretten kommen nur aus Aschenbechern und vom Schnorren, siehe nimm(). H schnippt sie weg.

## Lage vor der Kamera: Mundwinkel, die Glut zeigt schräg nach vorn oben
const IM_MUND := Transform3D(Basis(Vector3(0.0, 0.0, -1.0), Vector3(0.0, 1.0, 0.0), Vector3(1.0, 0.0, 0.0)), Vector3(0.022, -0.095, -0.125))
const BAND := 9

var fistus: Fistus
## Hand, die sie gerade führt: „Left" oder „Right", leer heißt im Mund
var seite := ""

var _netz: Node3D
var _zeigt := ""
var _rauch: MeshInstance3D
var _flamme: Node3D
var _uhr := 0.0


func _ready() -> void:
	_rauch = MeshInstance3D.new()
	_rauch.mesh = ArrayMesh.new()
	_rauch.top_level = true
	_rauch.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var s := StandardMaterial3D.new()
	s.vertex_color_use_as_albedo = true
	s.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	s.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	s.cull_mode = BaseMaterial3D.CULL_DISABLED
	_rauch.material_override = s
	fistus.add_child(_rauch)
	_flamme = Node3D.new()
	_flamme.top_level = true
	var z := MeshInstance3D.new()
	z.mesh = Feuer._baue_zacke()
	z.scale = Vector3(0.011, 0.036, 0.011)
	z.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_flamme.add_child(z)
	_flamme.visible = false
	fistus.add_child(_flamme)


## Neues ersetzt das Alte. art: „zigarette" oder „joint". Auch fürs Schnorren gedacht.
func nimm(art: String) -> void:
	if not fistus.ist_frei():
		_steck_ein(art)
		return
	seite = "Right" if Spiel.hand else "Left"
	Spiel.mund = ""
	var dauer := Werte.zahl("welt", "feuer.rauchen")
	fistus.figur.in_hand(Sache.hole_netz(art), seite)
	fistus.figur.spiele("rauchen", dauer, "arme")
	fistus.haende.schluckt_art = "rauchen"
	Ton.spiele("feuerzeug", fistus.global_position, "trinken")
	fistus.beginne("rauchen", dauer, 0.72, func() -> void:
		_leere_hand()
		_steck_ein(art), 0.7)
	fistus.handlung.art = art


func _steck_ein(art: String) -> void:
	Spiel.mund = art
	Ton.spiele("joint_ziehen", fistus.global_position, "trinken")
	if Spiel.zone and Spiel.zone.krawatte:
		Spiel.zone.krawatte.hinweis("glut")


func _leere_hand() -> void:
	if seite.is_empty():
		return
	if seite == "Right" or Spiel.hand == null:
		fistus.figur.in_hand(null, seite)
	seite = ""


func kann_schnippen() -> bool:
	return not Spiel.mund.is_empty() and fistus.ist_frei() and not fistus.in_pruefung and Spiel.szene == null and fistus.angriffe.gepackter == null


func schnippe() -> void:
	var art := Spiel.mund
	Spiel.mund = ""
	seite = "Right"
	fistus.angriffe.messer_zeit = 0.0
	fistus.figur.in_hand(Sache.hole_netz(art), "Right")
	var dauer := Werte.zahl("welt", "feuer.schnippen")
	fistus.figur.spiele("schnippen", dauer, "oben")
	fistus.beginne("schnippen", dauer, Werte.zahl("welt", "feuer.schnippen_ab") / dauer, func() -> void:
		var blick := fistus.blick()
		_leere_hand()
		Ton.spiele("schnippen", fistus.global_position, "koerper")
		if Spiel.zone:
			if Spiel.zone.krawatte:
				Spiel.zone.krawatte.erledigt("glut")
			Spiel.zone.add_child(Glutflug.neu(art, fistus.augen() + blick * 0.35 + fistus.global_basis.x * 0.1 + Vector3.DOWN * 0.05, blick)), 0.7)


func _physics_process(_delta: float) -> void:
	var name_: String = fistus.handlung.get("name", "")
	# Unterbrochen: Die Zigarette landet trotzdem im Mund, eine halb geschnippte ist weg
	if not seite.is_empty() and not name_ in ["rauchen", "schnippen"]:
		_leere_hand()
	if Input.is_action_just_pressed("schnippen") and kann_schnippen():
		schnippe()


func _process(delta: float) -> void:
	_uhr += delta
	# Beim Anzünden sitzt sie schon zwischen den Lippen, davor ist die Hand mit dem Feuerzeug
	var soll := Spiel.mund
	var zuendet: bool = fistus.handlung.get("name", "") == "rauchen" and not seite.is_empty()
	if zuendet:
		soll = fistus.handlung.art if fistus.handlung.zeit > fistus.handlung.dauer * 0.2 else ""
		var inhand := fistus.figur.sache_in_hand(seite)
		if inhand:
			inhand.visible = soll.is_empty()
	_flamme.visible = zuendet and not soll.is_empty() and fistus.handlung.zeit < fistus.handlung.dauer * 0.66
	if _zeigt != soll:
		_zeigt = soll
		if _netz:
			_netz.queue_free()
			_netz = null
		if not _zeigt.is_empty():
			_netz = Sache.hole_netz(_zeigt)
			fistus.kamera.add_child(_netz)
	var sichtbar := _netz != null and Spiel.szene == null and fistus.boden_zeit <= 0.0
	if _netz:
		_netz.visible = sichtbar
		# Sie wippt beim Atmen und Gehen mit den Lippen
		var wippt := sin(_uhr * 1.9) * 1.5 + sin(fistus.weg() * TAU / 1.5) * 2.0
		var dreh := Basis.from_euler(Vector3(deg_to_rad(-76.0 + wippt), deg_to_rad(-13.0), 0))
		_netz.transform = Transform3D(dreh.scaled(Vector3.ONE * (1.15 if _zeigt == "zigarette" else 0.75)), IM_MUND.origin)
	_rauch.visible = sichtbar and not _flamme.visible
	if _flamme.visible and _netz:
		_flamme.global_transform = Transform3D(Basis.from_scale(Vector3(1, 1.0 + sin(_uhr * 31.0) * 0.18, 1)), glutort() + Vector3.DOWN * 0.012)
	if _rauch.visible:
		_baue_rauch()


## Ein kantiges, halb durchsichtiges Band, das von der Glut aufsteigt
func _baue_rauch() -> void:
	var netz: ArrayMesh = _rauch.mesh
	netz.clear_surfaces()
	_rauch.global_transform = Transform3D.IDENTITY
	var von := glutort()
	var quer := fistus.kamera.global_basis.x
	var ecken := PackedVector3Array()
	var farben := PackedColorArray()
	for i in BAND:
		var t := float(i) / (BAND - 1)
		var weg := Vector3.UP * t * 0.32 + quer * (sin(_uhr * 2.3 - i * 1.1) * 0.022 + sin(_uhr * 3.7 - i * 2.0) * 0.010) * t * 1.6 + fistus.vorn() * t * 0.06
		var breit := 0.0025 + t * 0.013 * (1.0 + 0.35 * (1 if i % 2 else -1))
		var c := Color(0.82, 0.80, 0.88, 0.34 * (1.0 - t))
		ecken.append_array([von + weg - quer * breit, von + weg + quer * breit])
		farben.append_array([c, c])
	var a := []
	a.resize(Mesh.ARRAY_MAX)
	a[Mesh.ARRAY_VERTEX] = ecken
	a[Mesh.ARRAY_COLOR] = farben
	netz.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLE_STRIP, a)


func glutort() -> Vector3:
	return _netz.global_transform * Vector3(0, _netz.get_aabb().end.y, 0) if _netz else fistus.augen()


## Die Glut auf ihrem Weg, höchstens 6 m weit
class Glutflug extends Node3D:
	var _tempo := Vector3.ZERO
	var _weit := 0.0

	static func neu(art: String, ort: Vector3, richtung: Vector3) -> Glutflug:
		var g := Glutflug.new()
		g.position = ort
		g._tempo = richtung * Werte.zahl("welt", "feuer.tempo") + Vector3.UP * 0.9
		var n := Sache.hole_netz(art)
		n.scale = Vector3.ONE * 1.6
		g.add_child(n)
		var punkt := Bau.klotz(Vector3.ZERO, Vector3.ONE * 0.022, Color("#ff7a1a"), 3.0)
		g.add_child(punkt)
		return g

	func _physics_process(delta: float) -> void:
		_tempo.y -= 4.0 * delta
		var weg := _tempo * delta
		var stoss := get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(global_position, global_position + weg, Kaempfer.EBENE_WELT))
		if not stoss.is_empty():
			weg = stoss.position - global_position
		# In kleinen Schritten, sonst flöge sie durch Dünnes wie Absperrband oder Vorhang
		for i in 5:
			var p := global_position + weg * (i + 1) / 5.0
			for b: Brennbar in get_tree().get_nodes_in_group("brennbar"):
				if b.beruehrt(p):
					b.entzuende(p)
					_lande(p)
					return
		global_position += weg
		rotation.x += delta * 14.0
		_weit += weg.length()
		if not stoss.is_empty():
			_lande(global_position)
		elif _weit >= Werte.zahl("welt", "feuer.weite"):
			_tempo = Vector3(0, minf(_tempo.y, 0.0) - delta * 9.8, 0)
		if global_position.y < -10.0:
			queue_free()

	## Bleibt kurz liegen und verglimmt
	func _lande(ort: Vector3) -> void:
		global_position = ort + Vector3.UP * 0.01
		set_physics_process(false)
		create_tween().tween_callback(queue_free).set_delay(4.0)
