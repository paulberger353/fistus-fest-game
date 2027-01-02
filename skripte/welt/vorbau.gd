class_name Vorbau
extends Node3D
## Hängt im Ladebildschirm alles einmal winzig vor die Kamera, was im Spiel erst später auftaucht: Schaustücke zum Trinken und Essen,
## Schimmern, Qualm, Krümel, Blut und Strahl. Die Grafikkarte baut ihre Programme dann hier und nicht mitten im ersten Schluck.

## Alle Shader aus dem Spiel. Sie bleiben geladen, sonst baut die Grafikkarte sie bei jedem Schluck neu.
const SHADER: Array[String] = ["aushangfoto", "bild", "druckwelle", "entzug", "farbe", "flecken", "gebissen", "gebraucht", "handyfoto", "hervorheben", "klingenbild", "leuchten", "lichtkegel", "menge", "pfuetze",
	"portraet", "qualm", "schaufluessig", "schauglas", "schimmer", "schwaden", "spiegel", "trip_himmel", "trip_kopf", "trip_riese", "umriss", "wabern"]
## So viele Bilder lang hängt alles da
const BILDER := 6
const GROSS := 0.012

static var _bleibt: Array[Resource] = []
## Netze und Stoffe der Schaustücke. Wirft man den letzten Stoff einer Sorte weg, ist auch sein Programm weg.
static var _stoffe: Array[Resource] = []

var _zahl := 0


static func leeren() -> void:
	_bleibt.clear()
	_stoffe.clear()


static func lade_shader() -> void:
	if not _bleibt.is_empty():
		return
	for s in SHADER:
		_bleibt.append(load("res://shader/%s.gdshader" % s))


## Vor der fertig geladenen Zone, noch hinter dem Ladebildschirm
static func zeige() -> void:
	lade_shader()
	if not Spiel.laeuft() or Spiel.fistus == null:
		return
	await Aussehen.baue_vor(Spiel.fistus.figur)
	# Ein einzelnes Bild braucht keinen Vorlauf, ohne Grafikkarte kostet er Minuten
	if DisplayServer.get_name() == "headless" or Aufruf.nimmt_auf() and not Aufruf.film():
		return
	var v := Vorbau.new()
	v.process_mode = Node.PROCESS_MODE_ALWAYS
	Spiel.zone.add_child(v)
	v.global_transform = Spiel.fistus.kamera.global_transform.orthonormalized()
	v.baue()
	var fotograf: Fotograf = Spiel.zone.get_node_or_null("Fotograf")
	if fotograf:
		fotograf.waerme_auf()
	for i in BILDER:
		await v.get_tree().process_frame
	v._behalte()
	v.queue_free()


func baue() -> void:
	var schimmern := Hervorhebung.new()
	for art: String in Schauding.ALLE + Schauding.HILFEN:
		var s := Schauding.neu(art)
		_haenge(s)
		s.beisse(1)
		s.setze_glut(1.0)
		s.setze_trueb(0.5)
		if not Sache.ARTEN.has(art):
			continue
		var ding := Sache.hole_netz(Sache.neu(art).netzname())
		if ding:
			_haenge(ding)
			_beleuchte(ding, schimmern)
	for art: String in Waffen.ARTEN:
		var waffe := Sache.hole_netz(art)
		_haenge(waffe)
		_beleuchte(waffe, schimmern)
	for name_: String in ["zahn", "scherbe", "handy"]:
		_haenge(Sache.hole_netz(name_))
	for faellt: bool in [true, false]:
		var b := Konsum.Ballen.neu(Vector3.ZERO, Vector3.ZERO, GROSS, 60.0, Color(1, 1, 1, 0.5), faellt)
		add_child(b)
		b.global_position = _platz()
	_haenge(Blut.fleck(Vector3.ZERO, 0.3))
	Blut._wolke(_platz(), Vector3.UP, 6, Color.WHITE, 0.01)
	var p := Pfuetze.neu(Vector3.ZERO)
	_haenge(p)
	var q := Raucher.baue_qualm()
	_haenge(q)
	q.emitting = true
	var strahl := Strahl.new()
	add_child(strahl)
	strahl.ziele(_platz(), Vector3.DOWN, 0.6, 0.05)
	var flamme := MeshInstance3D.new()
	flamme.mesh = Feuer._baue_zacke()
	flamme.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_haenge(flamme)
	var zapfstrahl := MeshInstance3D.new()
	zapfstrahl.mesh = CylinderMesh.new()
	zapfstrahl.material_override = Konsum.zapfstoff()
	_haenge(zapfstrahl)
	_haenge(_rauchband())
	_beleuchte_gast(schimmern)
	schimmern.free()


## Wie der Rauch der Kippe im Mund: nur Punkte und Farben, sonst passt das Programm nicht
func _rauchband() -> MeshInstance3D:
	var a := []
	a.resize(Mesh.ARRAY_MAX)
	a[Mesh.ARRAY_VERTEX] = PackedVector3Array([Vector3.ZERO, Vector3.RIGHT, Vector3.UP])
	a[Mesh.ARRAY_COLOR] = PackedColorArray([Color.WHITE, Color.WHITE, Color.WHITE])
	var m := MeshInstance3D.new()
	m.mesh = ArrayMesh.new()
	m.mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLE_STRIP, a)
	m.material_override = Glut.rauchstoff()
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return m


## Ein Gast leuchtet auf, sobald man ihn ansieht. Figuren sind gebogen und brauchen ein eigenes Programm.
func _beleuchte_gast(schimmern: Hervorhebung) -> void:
	for ton: ShaderMaterial in [schimmern.stark("gast"), schimmern.schwach("gast")]:
		var f := Figur.spielfigur("roadie_2")
		_haenge(f)
		for m: MeshInstance3D in f.find_children("*", "MeshInstance3D", true, false):
			m.material_overlay = ton


func _behalte() -> void:
	if not _stoffe.is_empty():
		return
	for m: GeometryInstance3D in find_children("*", "GeometryInstance3D", true, false):
		for r: Resource in [m.get("mesh"), m.material_override, m.material_overlay, m.material_overlay.next_pass if m.material_overlay else null]:
			if r and not r in _stoffe:
				_stoffe.append(r)


## Der Umriss ist eine eigene Zeichnung und braucht jedes Netzformat einmal
func _beleuchte(ding: Node3D, schimmern: Hervorhebung) -> void:
	for m in Hervorhebung.netze(ding):
		var n := m.duplicate() as MeshInstance3D
		n.material_overlay = schimmern.stark("sache")
		_haenge(n)
		var schwach := m.duplicate() as MeshInstance3D
		schwach.material_overlay = schimmern.schwach("sache")
		_haenge(schwach)


func _haenge(n: Node3D) -> void:
	if n.get_parent():
		n.reparent(self, false)
	else:
		add_child(n)
	n.global_position = _platz()
	n.scale = Vector3.ONE * GROSS


## In Reihen dicht vor der Kamera, damit nichts davon weggelassen wird
func _platz() -> Vector3:
	_zahl += 1
	return global_transform * Vector3((_zahl % 12 - 6) * 0.03, (_zahl / 12 % 10 - 5) * 0.02, -0.6)
