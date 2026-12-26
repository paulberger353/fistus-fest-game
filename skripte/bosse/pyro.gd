class_name Pyro
extends Zerstoerbar
## Pyrotechnik am Bühnenrand. Ein Tritt kippt sie um: Sie zischt, dann schießt eine Feuerfontäne flach über die Bühne.
## Wer hineingerät, verbrennt sich, egal ob Fistus oder Udo. Vorhang und Pult fangen an zu brennen.

enum Lage { STEHT, ZISCHT, BRENNT, AUS }

const ZACKEN := 34
const HOCH := 0.75
## Am Rohr fast weiß, am Ende tiefrot. Dazwischen wechseln helle und dunkle Zacken, sonst wird es ein gelber Klumpen.
const HELL := Color(1.5, 1.45, 1.5)
const MITTE := Color(1.15, 0.72, 0.3)
const ENDE := Color(0.75, 0.2, 0.12)

var lage := Lage.STEHT
var zeit := 0.0
## Dorthin schießt sie, und so weit kommt sie, bis etwas Festes im Weg steht
var richtung := Vector3.ZERO
var weite := 0.0

var _getroffen := []
var _flammen: MultiMesh
var _licht: OmniLight3D
var _strahl: Node3D
var _uhr := 0.0
var _takt := 0.0


static func neu_pyro() -> Pyro:
	var p := Pyro.new()
	p.kennung = "pyro"
	p.groesse = Vector3(0.46, 0.62, 0.46)
	p.klang = "metall_kippt"
	# Wer so etwas umtritt, hat Feuer gelegt
	p.art = "feuer"
	p.mit(Einrichtung.hole("pyro", 5, _aussehen))
	return p


static func _aussehen(k: Kulisse) -> void:
	var rohr := Color("#54484c")
	var gelb := Color("#d8aa34")
	k.walze(Vector3.ZERO, 0.22, 0.05, rohr.darkened(0.3), 10)
	k.walze(Vector3(0, 0.05, 0), 0.125, 0.52, rohr, 10)
	for y: float in [0.14, 0.3, 0.46]:
		k.walze(Vector3(0, y, 0), 0.131, 0.07, gelb, 10)
	k.walze(Vector3(0, 0.57, 0), 0.145, 0.045, rohr.lightened(0.15), 10)
	k.walze(Vector3(0, 0.616, 0), 0.1, 0.004, Color("#141014"), 10)
	for i in 3:
		var w := TAU * i / 3.0
		k.rohr(Vector3(cos(w) * 0.21, 0.02, sin(w) * 0.21), Vector3(cos(w) * 0.12, 0.3, sin(w) * 0.12), 0.012, rohr.lightened(0.2), 5)
	# Zündkabel
	k.rohr(Vector3(0.1, 0.03, 0.12), Vector3(0.24, 0.015, 0.24), 0.009, Color("#c8302c"), 5)


func nimm_treffer(t: Treffer) -> bool:
	return Spiel.zone.nebel_erlaubt() and super(t)


func zerstoere(durch_fistus: bool) -> void:
	if kaputt:
		return
	richtung = Vector3.FORWARD
	if Spiel.fistus:
		var weg := (global_position - Spiel.fistus.global_position).slide(Vector3.UP)
		richtung = weg.normalized() if weg.length() > 0.05 else Spiel.fistus.vorn()
	fallrichtung = richtung
	super(durch_fistus)
	lage = Lage.ZISCHT
	zeit = 0.0
	Ton.spiele("pyro_zischt", global_position, "einrichtung")


func _physics_process(delta: float) -> void:
	if lage == Lage.STEHT or lage == Lage.AUS:
		return
	zeit += delta
	if lage == Lage.ZISCHT:
		if zeit >= Werte.zahl("bosse", "buehne.zischen"):
			_schiesse()
		return
	if zeit >= Werte.zahl("bosse", "buehne.flamme"):
		lage = Lage.AUS
		return
	_verbrenne()
	_takt -= delta
	if _takt <= 0.0:
		_takt = 0.1
		_zuende_an()


func _muendung() -> Vector3:
	return global_position + richtung * 0.55 + Vector3.UP * 0.28


func _schiesse() -> void:
	lage = Lage.BRENNT
	zeit = 0.0
	var ganz := Werte.zahl("bosse", "buehne.flamme_weite")
	var von := _muendung() + Vector3.UP * 0.3
	var frage := PhysicsRayQueryParameters3D.create(von, von + richtung * ganz, Kaempfer.EBENE_WELT)
	frage.exclude = [get_rid()]
	var fest := get_world_3d().direct_space_state.intersect_ray(frage)
	weite = ganz if fest.is_empty() else maxf(von.distance_to(fest.position), 0.6)
	Ton.spiele("pyro_fontaene", global_position, "einrichtung")
	Ereignisse.wucht.emit(0.0, 0.25)
	_baue_strahl()


## Jeden höchstens einmal je Fontäne
func _verbrenne() -> void:
	var leute: Array = [Spiel.fistus] + get_tree().get_nodes_in_group("figuren")
	for k: Variant in leute:
		if k == null or k in _getroffen or not _im_strahl(k.global_position):
			continue
		var t := Treffer.neu(null, "pyro", Werte.zahl("bosse", "buehne.flamme_schaden"))
		t.taumeln = 0.6
		t.schwer = true
		t.richtung = richtung
		if k is Boss:
			k.offen_zeit = 0.0
		if k.nimm_treffer(t):
			_getroffen.append(k)
			if k is Ingo and not k.liegt:
				k.sagt(Texte.text("ingo.pyro"))


func _im_strahl(ort: Vector3) -> bool:
	var weg := ort - global_position
	if absf(weg.y) > 1.2:
		return false
	var laengs := weg.dot(richtung)
	var quer := (weg - richtung * laengs).slide(Vector3.UP).length()
	return laengs > 0.2 and laengs < 0.55 + weite and quer < Werte.zahl("bosse", "buehne.flamme_breite") / 2.0


func _zuende_an() -> void:
	var halb := Werte.zahl("bosse", "buehne.flamme_breite") / 2.0
	for b: Node in get_tree().get_nodes_in_group("brennbar"):
		for i in 17:
			var p := _muendung() + richtung * (weite + 0.35) * i / 16.0 + Vector3.UP * 0.2
			if b.beruehrt(p, halb * 0.6) and b.entzuende(p):
				break


func _baue_strahl() -> void:
	_strahl = Node3D.new()
	add_child(_strahl)
	_strahl.global_transform = Transform3D(Basis.looking_at(richtung, Vector3.UP), _muendung())
	_flammen = MultiMesh.new()
	_flammen.transform_format = MultiMesh.TRANSFORM_3D
	_flammen.use_colors = true
	_flammen.mesh = Feuer._baue_zacke()
	_flammen.instance_count = ZACKEN
	var m := MultiMeshInstance3D.new()
	m.multimesh = _flammen
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_strahl.add_child(m)
	_licht = OmniLight3D.new()
	_licht.light_color = Color("#ff9a3c")
	_licht.omni_range = 7.0
	_licht.position = Vector3(0, 0.6, -weite * 0.45)
	_strahl.add_child(_licht)


func _process(delta: float) -> void:
	if _strahl == null:
		return
	_uhr += delta
	var s := clampf(zeit / 0.2, 0.0, 1.0) * clampf((Werte.zahl("bosse", "buehne.flamme") - zeit) / 0.3, 0.0, 1.0)
	if lage == Lage.AUS:
		_strahl.queue_free()
		_strahl = null
		return
	var breit := Werte.zahl("bosse", "buehne.flamme_breite") / 2.0
	for i in ZACKEN:
		var t := fmod(_uhr * 1.9 + i * 0.618, 1.0)
		var w := i * 2.4
		var quer := breit * (0.12 + 0.88 * t) * (0.35 + 0.65 * fmod(i * 0.37, 1.0))
		var ort := Vector3(cos(w) * quer, absf(sin(w)) * quer * 0.8, -t * weite)
		# Die Spitzen zeigen vom Rohr weg und steigen zum Ende hin auf
		var lang := (0.7 + weite * 0.16 * sin(t * PI)) * s + 0.001
		var dick := (0.13 + 0.27 * t) * (1.0 - smoothstep(0.8, 1.0, t)) * s + 0.001
		var spitze := Basis(Vector3.RIGHT, -PI / 2.0 + 0.5 * t) * Basis(Vector3.UP, w + _uhr * 3.0)
		var ton := HELL.lerp(MITTE, smoothstep(0.0, 0.35, t)).lerp(ENDE, smoothstep(0.35, 1.0, t))
		_flammen.set_instance_color(i, ton * [1.0, 0.72, 1.18][i % 3])
		_flammen.set_instance_transform(i, Transform3D(spitze * Basis.from_scale(Vector3(dick, lang, dick)), ort))
	_licht.light_energy = (5.0 + sin(_uhr * 23.0) + sin(_uhr * 41.0) * 0.7) * s
