class_name Grossgeraet
extends StaticBody3D
## Ein großes Ding je Zone, das auf einen Tritt oder E loslegt und alle in der Nähe umhaut:
## Hydrant (draußen), Popcornmaschine (Club), Windmaschine (Backstage), Schaumkanone (Bühne).

const ARTEN := {
	"hydrant": {"groesse": Vector3(0.42, 0.86, 0.42), "klang": "hydrant_zischt", "wort": "wort.aufdrehen"},
	"popcorn": {"groesse": Vector3(0.8, 1.75, 0.6), "klang": "popcorn_knallt", "wort": "wort.anwerfen"},
	"windmaschine": {"groesse": Vector3(1.0, 1.5, 0.6), "klang": "wind_heult", "wort": "wort.anwerfen"},
	"schaumkanone": {"groesse": Vector3(0.7, 1.15, 0.9), "klang": "schaum_blubbert", "wort": "wort.abfeuern"},
}

var art := "hydrant"
## Läuft noch so lange
var laeuft := 0.0
## So lange kommt danach nichts mehr
var leer := 0.0
var _takt := 0.0
var _stoss := 0
var _uhr := 0.0
var _griff: Benutzbar
var _dreht: Node3D
var _strahl: CPUParticles3D


static func neu(art_: String, ort: Vector3, dreh := 0.0) -> Grossgeraet:
	var g := Grossgeraet.new()
	g.art = art_
	g.name = "Grossgeraet"
	g.position = ort
	g.rotation_degrees.y = dreh
	return g


func _ready() -> void:
	add_to_group("grossgeraet")
	collision_layer = Kaempfer.EBENE_WELT
	collision_mask = 0
	var gross: Vector3 = ARTEN[art].groesse
	var form := CollisionShape3D.new()
	var kasten := BoxShape3D.new()
	kasten.size = gross
	form.shape = kasten
	form.position.y = gross.y / 2.0
	add_child(form)
	Kulisse.haenge_an(self, Kulisse.hole("geraet_" + art, 17, {"hydrant": _male_hydrant, "popcorn": _male_popcorn, "windmaschine": _male_wind, "schaumkanone": _male_schaum}[art]), true)
	if art == "windmaschine":
		_dreht = Node3D.new()
		_dreht.position = Vector3(0, 0.92, -0.05)
		add_child(_dreht)
		Kulisse.haenge_an(_dreht, Kulisse.hole("geraet_fluegel", 5, _male_fluegel))
	_griff = Benutzbar.neu(Texte.text(ARTEN[art].wort), Vector3(0, 0.5, -gross.z / 2.0 - 0.05))
	_griff.ragt = gross.y * 0.5
	_griff.grund = Texte.text("gesperrt.geraet")
	_griff.benutzt.connect(func() -> void: Spiel.fistus.haende.greife(0.3, loese_aus))
	add_child(_griff)


func mitte() -> Vector3:
	return global_position + Vector3.UP * ARTEN[art].groesse.y / 2.0


func vorn() -> Vector3:
	return -global_basis.z.normalized()


func nimm_treffer(t: Treffer) -> bool:
	Ton.spiele("tritt", global_position)
	if not (t.angriff in ["tritt", "schwer", "kopfnuss", "raserei"] or Waffen.ist(t.angriff)):
		return false
	Ereignisse.wucht.emit(Werte.zahl("kampf", "wucht.stopp_leicht"), Werte.zahl("kampf", "wucht.wackeln_schwer"))
	loese_aus()
	return true


## gezaehlt: Er hat den Hebel selbst umgelegt, sonst zählt und redet, wer es ausgelöst hat
func loese_aus(gezaehlt := true) -> void:
	if laeuft > 0.0 or leer > 0.0:
		return
	laeuft = Werte.zahl("welt", "geraete.%s" % art)
	_takt = 0.0
	_stoss = 0
	_griff.aktiv = false
	Ton.spiele(ARTEN[art].klang, global_position)
	Ereignisse.wucht.emit(0.0, Werte.zahl("kampf", "wucht.wackeln_schwer"))
	if gezaehlt:
		Ereignisse.schandtat.emit(art, global_position, null)
		Spiel.fistus.sagt(Texte.zufall("fistus." + art))
	_strahl = _baue_strahl()
	if art == "popcorn":
		Spiel.koerper.leben = minf(Spiel.koerper.leben + Werte.zahl("welt", "geraete.popcorn_heilt"), Werte.zahl("fistus", "leben.start"))


func _physics_process(delta: float) -> void:
	if leer > 0.0:
		leer -= delta
		if leer <= 0.0:
			_griff.aktiv = true
	if laeuft <= 0.0:
		return
	_uhr += delta
	laeuft -= delta
	if _dreht:
		_dreht.rotate_object_local(Vector3.BACK, delta * 26.0)
	_takt -= delta
	if _takt <= 0.0:
		_takt = Werte.zahl("welt", "geraete.takt")
		_wirke()
	if laeuft <= 0.0:
		leer = Werte.zahl("welt", "geraete.neu")
		if is_instance_valid(_strahl):
			_strahl.emitting = false
			_strahl.finished.connect(_strahl.queue_free)


## Steht eine Wand dazwischen? Vom Gast aus gemessen, das Gerät selbst zählt nicht.
func _verdeckt(k: Kaempfer) -> bool:
	var frage := PhysicsRayQueryParameters3D.create(k.global_position + Vector3.UP * 1.4, global_position + Vector3.UP * 1.4, Kaempfer.EBENE_WELT, [get_rid()])
	return not get_world_3d().direct_space_state.intersect_ray(frage).is_empty()


## Wer drinsteht, fliegt. Rundherum bei Hydrant und Popcorn, sonst nur vor der Düse.
func _wirke() -> void:
	_stoss += 1
	var weit := Werte.zahl("welt", "geraete.%s_weit" % art)
	var rund := art in ["hydrant", "popcorn"]
	for k: Kaempfer in get_tree().get_nodes_in_group("figuren"):
		var ab := k.global_position - global_position
		if k == Spiel.fistus or k.liegt or k.fliegt or absf(ab.y) > 1.6 or ab.length() > weit:
			continue
		if _verdeckt(k):
			continue
		ab.y = 0.0
		if not rund and rad_to_deg(vorn().angle_to(ab)) > 26.0:
			continue
		var t := Treffer.neu(Spiel.fistus, art, Werte.zahl("welt", "geraete.schaden") if not k.ist_boss else 0.0)
		t.richtung = ab.normalized() if rund else vorn()
		t.rueckstoss = Werte.zahl("welt", "geraete.%s_stoss" % art)
		t.taumeln = 0.7
		k.nimm_treffer(t)
		if k.ist_boss or k.liegt:
			continue
		if art == "schaumkanone":
			k.blind_zeit = maxf(k.blind_zeit, 3.0)
		if _stoss % 3 == 1 and k.betaeubt_zeit <= 0.0:
			k.kippe_um(2.0)
	if art in ["hydrant", "schaumkanone"]:
		for b: Brennbar in get_tree().get_nodes_in_group("brennbar"):
			if b.global_position.distance_to(global_position) < weit + 1.0:
				b.loesche()


func _baue_strahl() -> CPUParticles3D:
	var p := CPUParticles3D.new()
	var n := BoxMesh.new()
	var s := StandardMaterial3D.new()
	s.vertex_color_use_as_albedo = true
	p.mesh = n
	p.one_shot = false
	p.local_coords = false
	p.particle_flag_rotate_y = true
	match art:
		"hydrant":
			n.size = Vector3(0.045, 0.11, 0.045)
			s.emission_enabled = true
			s.emission = Color("#2a5a7a")
			_stelle(p, 150, 1.5, Vector3(0, 0.88, 0), Vector3.UP, 13.0, Vector2(6.5, 8.5), Vector3(0, -9.8, 0), Color("#b8e4ff"))
		"popcorn":
			n.size = Vector3(0.045, 0.04, 0.05)
			_stelle(p, 160, 1.7, Vector3(0, 1.35, -0.1), Vector3(0, 1, -0.25), 50.0, Vector2(2.5, 5.5), Vector3(0, -7, 0), Color("#fff2c8"))
			p.angular_velocity_max = 400.0
		"windmaschine":
			n.size = Vector3(0.10, 0.004, 0.14)
			_stelle(p, 70, 1.1, Vector3(0, 0.95, -0.5), Vector3(0, 0.06, -1), 14.0, Vector2(8, 11), Vector3(0, -0.5, 0), Color("#f4ecd8"))
			p.angular_velocity_max = 700.0
			p.emission_box_extents = Vector3(0.45, 0.45, 0.1)
			p.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
		"schaumkanone":
			n.size = Vector3(0.17, 0.15, 0.17)
			_stelle(p, 150, 1.5, Vector3(0, 0.98, -0.62), Vector3(0, 0.35, -1), 15.0, Vector2(6, 8.5), Vector3(0, -6, 0), Color("#f6f8ff"))
	p.material_override = s
	add_child(p)
	p.emitting = true
	return p


func _stelle(p: CPUParticles3D, zahl: int, lebt: float, ort: Vector3, richtung: Vector3, streut: float, tempo: Vector2, zieht: Vector3, ton: Color) -> void:
	p.amount = zahl
	p.lifetime = lebt
	p.position = ort
	p.direction = richtung
	p.spread = streut
	p.initial_velocity_min = tempo.x
	p.initial_velocity_max = tempo.y
	p.gravity = zieht
	p.color = ton
	p.scale_amount_min = 0.6
	p.scale_amount_max = 1.5


# --- Aussehen, vorn ist -z ---------------------------------------------------

static func _male_hydrant(k: Kulisse) -> void:
	k.belag = Kulisse.LACK
	k.streuung = 0.07
	k.drehteil(Vector3.ZERO, [[0.0, 0.19], [0.05, 0.19], [0.055, 0.13]], Color("#8a1a1c"), 10)
	k.drehteil(Vector3(0, 0.05, 0), [[0.0, 0.125], [0.50, 0.120], [0.52, 0.155], [0.56, 0.155]], Color("#c8282a"), 10)
	k.drehteil(Vector3(0, 0.61, 0), [[0.0, 0.150], [0.10, 0.125], [0.16, 0.060], [0.17, 0.035], [0.22, 0.035]], Color("#d8a83a"), 10)
	for s: float in [-1.0, 1.0]:
		k.drehteil(Vector3(s * 0.11, 0.42, 0), [[0.0, 0.062], [0.07, 0.062], [0.075, 0.072], [0.10, 0.072]], Color("#d8a83a"), 8, Basis(Vector3.BACK, -s * PI / 2.0))
	k.drehteil(Vector3(0, 0.40, -0.11), [[0.0, 0.078], [0.07, 0.078], [0.075, 0.088], [0.10, 0.088]], Color("#d8a83a"), 8, Basis(Vector3.RIGHT, -PI / 2.0))
	k.quader(Vector3(0.0, 0.24, -0.125), Vector3(0.13, 0.09, 0.008), Color("#efe8d8"), 0.004, 4.0)
	k.lache(Vector3(0.12, 0.004, -0.22), 0.34, Color("#3a4a5a"))


static func _male_popcorn(k: Kulisse) -> void:
	k.streuung = 0.05
	k.belag = Kulisse.LACK
	k.quader(Vector3(0, 0.08, 0), Vector3(0.74, 0.62, 0.52), Color("#c4242a"), 0.012)
	for i in 5:
		k.quader(Vector3(-0.28 + i * 0.14, 0.12, -0.262), Vector3(0.06, 0.54, 0.006), Color("#f4ead4"))
	for s: float in [-1.0, 1.0]:
		k.drehteil(Vector3(s * 0.36, 0.17, 0.14), [[0.0, 0.17], [0.03, 0.17]], Color("#2a2228"), 12, Basis(Vector3.BACK, -s * PI / 2.0))
		k.drehteil(Vector3(s * 0.39, 0.17, 0.14), [[0.0, 0.05], [0.015, 0.05]], Color("#d8a83a"), 8, Basis(Vector3.BACK, -s * PI / 2.0))
		for z: float in [-0.24, 0.24]:
			k.rohr(Vector3(s * 0.35, 0.70, z), Vector3(s * 0.35, 1.42, z), 0.016, Color("#d8a83a"), 6)
	k.quader(Vector3(0, 0.70, 0), Vector3(0.78, 0.04, 0.56), Color("#d8a83a"), 0.008)
	k.quader(Vector3(0, 1.42, 0), Vector3(0.80, 0.10, 0.58), Color("#c4242a"), 0.02)
	k.quader(Vector3(0, 1.52, 0), Vector3(0.62, 0.08, 0.44), Color("#f4ead4"), 0.02)
	k.quader(Vector3(0, 1.60, 0), Vector3(0.40, 0.08, 0.28), Color("#c4242a"), 0.02)
	k.drehteil(Vector3(0, 1.14, 0), [[0.0, 0.07], [0.02, 0.12], [0.14, 0.13]], Color("#9aa0ac"), 10)
	k.rohr(Vector3(0, 1.26, 0), Vector3(0, 1.42, 0), 0.012, Color("#5a5e68"), 5)
	for i in 70:
		var x := k.zufall.randf_range(-0.32, 0.32)
		var z := k.zufall.randf_range(-0.21, 0.21)
		k.quader(Vector3(x, 0.74 + maxf(0.17 - absf(x) * 0.35 - absf(z) * 0.3, 0.0) * k.zufall.randf_range(0.6, 1.0), z), Vector3.ONE * k.zufall.randf_range(0.045, 0.07), Color("#fff0c0") if i % 5 else Color("#f0c860"), 0.015, k.zufall.randf() * 90.0)
	k.stoff = "hell"
	k.quader(Vector3(0, 1.445, -0.293), Vector3(0.5, 0.05, 0.006), Color("#ffe08a"))
	k.stoff = "matt"


static func _male_wind(k: Kulisse) -> void:
	k.streuung = 0.05
	k.belag = Kulisse.METALL
	for s: float in [-1.0, 1.0]:
		k.rohr(Vector3(s * 0.42, 0.05, 0.22), Vector3(s * 0.42, 0.90, 0.0), 0.026, Color("#d8a02a"), 7)
		k.rohr(Vector3(s * 0.42, 0.05, -0.22), Vector3(s * 0.42, 0.90, 0.0), 0.026, Color("#d8a02a"), 7)
		k.rohr(Vector3(s * 0.42, 0.05, -0.24), Vector3(s * 0.42, 0.05, 0.24), 0.026, Color("#d8a02a"), 7)
	k.rohr(Vector3(-0.42, 0.06, 0.2), Vector3(0.42, 0.06, 0.2), 0.024, Color("#d8a02a"), 7)
	var quer := Basis(Vector3.RIGHT, PI / 2.0)
	k.drehteil(Vector3(0, 0.92, -0.17), [[0.0, 0.50], [0.05, 0.53], [0.30, 0.53], [0.34, 0.50]], Color("#3a4252"), 18, quer)
	k.drehteil(Vector3(0, 0.92, 0.10), [[0.0, 0.17], [0.22, 0.15], [0.24, 0.08]], Color("#d8a02a"), 10, quer)
	for r: float in [0.18, 0.34, 0.49]:
		for i in 18:
			var a := TAU * i / 18.0
			var b := TAU * (i + 1) / 18.0
			k.rohr(Vector3(cos(a) * r, 0.92 + sin(a) * r, -0.20), Vector3(cos(b) * r, 0.92 + sin(b) * r, -0.20), 0.007, Color("#c8ccd4"), 4)
	for i in 8:
		var a := TAU * i / 8.0
		k.rohr(Vector3(0, 0.92, -0.21), Vector3(cos(a) * 0.50, 0.92 + sin(a) * 0.50, -0.20), 0.007, Color("#c8ccd4"), 4)
	k.quader(Vector3(0.36, 0.28, -0.20), Vector3(0.14, 0.18, 0.08), Color("#c4242a"), 0.01)
	k.quader(Vector3(0.36, 0.36, -0.245), Vector3(0.05, 0.05, 0.02), Color("#5fe08a"), 0.006)


static func _male_fluegel(k: Kulisse) -> void:
	k.belag = Kulisse.METALL
	k.kugel(Vector3.ZERO, 0.08, Color("#c4242a"), 8)
	for i in 4:
		var b := Basis(Vector3.BACK, i * PI / 2.0) * Basis(Vector3.UP, 0.5)
		k.viereck(b * Vector3(-0.10, 0.06, 0), b * Vector3(-0.15, 0.46, 0), b * Vector3(0.12, 0.46, 0), b * Vector3(0.08, 0.06, 0), Color("#d8dce4"))
		k.viereck(b * Vector3(0.08, 0.06, 0), b * Vector3(0.12, 0.46, 0), b * Vector3(-0.15, 0.46, 0), b * Vector3(-0.10, 0.06, 0), Color("#b8bcc8"))


static func _male_schaum(k: Kulisse) -> void:
	k.streuung = 0.05
	k.belag = Kulisse.LACK
	for s: float in [-1.0, 1.0]:
		k.drehteil(Vector3(s * 0.30, 0.20, 0.12), [[0.0, 0.20], [0.05, 0.20]], Color("#2a2430"), 12, Basis(Vector3.BACK, -s * PI / 2.0))
		k.quader(Vector3(s * 0.24, 0.20, 0.05), Vector3(0.05, 0.62, 0.40), Color("#5a2f8a"), 0.01)
	k.quader(Vector3(0, 0.18, 0.28), Vector3(0.44, 0.42, 0.30), Color("#7a3fb0"), 0.03)
	k.quader(Vector3(0, 0.28, 0.435), Vector3(0.30, 0.16, 0.006), Color("#ffe05a"), 0.004)
	var rohr_ := Basis(Vector3.RIGHT, -PI / 2.0 + 0.30)
	k.drehteil(Vector3(0, 0.74, 0.26), [[0.0, 0.10], [0.02, 0.17], [0.50, 0.15], [0.72, 0.19], [0.80, 0.23], [0.80, 0.17], [0.60, 0.12]], Color("#ff5fae"), 14, rohr_)
	k.drehteil(Vector3(0, 0.74, 0.26) + rohr_ * Vector3(0, 0.26, 0), [[0.0, 0.172], [0.06, 0.170]], Color("#ffe05a"), 14, rohr_)
	for i in 9:
		var w := i * 0.8
		k.kugel(Vector3(cos(w) * 0.13, 0.98 + sin(w) * 0.12, -0.50 - 0.03 * (i % 3)), 0.05 + 0.02 * (i % 3), Color("#f6f8ff"), 7)
