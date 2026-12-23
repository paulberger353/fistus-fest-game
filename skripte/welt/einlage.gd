class_name Einlage
extends Node3D
## Übertriebene letzte Treffer: Rasensprenger und Luftballon. Erst danach fällt der Getroffene, und erst dann zählt die Tat.

const ARTEN := ["rasensprenger", "luftballon"]

static var _letzte := -9999.0

var art := ""
var opfer: Kaempfer
var treffer: Treffer

var _zeit := 0.0
var _stoss := 0.0
var _schirme := []
var _winkel := 0.0
var _groesse := Vector3.ONE
var _hoehe := 0.0


## Fängt den tödlichen Treffer ab. true heißt: Die Figur fällt später.
static func faengt_ab(k: Kaempfer, t: Treffer) -> bool:
	if not t.toetet or t.taeter == null or t.taeter != Spiel.fistus or k.nur_ko or k.ist_boss or k.figur == null or k.has_meta("einlage") or not Spiel.laeuft():
		return false
	var name_ := waehle(_jetzt())
	if name_.is_empty():
		return false
	beginne(name_, k, t)
	return true


## Entscheidet für einen Toten, ob und welche Einlage kommt. Die Toten ohne Einlage zählt der Spielstand mit.
static func waehle(jetzt: float) -> String:
	var ohne := int(Spiel.stand.statistik.get("tote_ohne_einlage", 0.0)) + 1
	var name_ := ""
	if jetzt - _letzte >= Werte.zahl("kampf", "einlagen.abstand"):
		var w := Spiel.zufall.randf()
		var erste := Werte.zahl("kampf", "einlagen.rasensprenger")
		if w < erste:
			name_ = ARTEN[0]
		elif w < erste + Werte.zahl("kampf", "einlagen.luftballon"):
			name_ = ARTEN[1]
		elif ohne >= int(Werte.zahl("kampf", "einlagen.spaetestens")):
			name_ = ARTEN[Spiel.zufall.randi() % 2]
	if not name_.is_empty():
		_letzte = jetzt
		ohne = 0
	Spiel.stand.statistik["tote_ohne_einlage"] = float(ohne)
	return name_


static func _jetzt() -> float:
	return Engine.get_physics_frames() / float(Engine.physics_ticks_per_second)


static func beginne(name_: String, k: Kaempfer, t: Treffer) -> Einlage:
	var e := Einlage.new()
	e.art = name_
	e.opfer = k
	e.treffer = t
	Spiel.zone.add_child(e)
	return e


func _ready() -> void:
	opfer.set_meta("einlage", true)
	# In der Luft oder in der Einlage: Niemand trifft, packt oder beklaut ihn
	opfer.fliegt = true
	opfer.unverwundbar = true
	opfer.leben = 0.0
	opfer._abbrechen()
	opfer.stehe()
	opfer.collision_layer = 0
	opfer.set_physics_process(false)
	if opfer is Gast:
		opfer.lass_fallen(treffer.richtung)
	Spiel.kampf.laesst_ab(opfer)
	_groesse = opfer.figur.scale
	_winkel = opfer.rotation.y
	_hoehe = opfer.global_position.y
	opfer.figur.loese()
	opfer.figur.spiele(art, Bewegungen.laenge(art))
	Ton.spiele(art, opfer.global_position)
	Ablenkung.melde(opfer.global_position, 12.0, dauer())
	if art == "rasensprenger":
		_spanne_schirme_auf()


func dauer() -> float:
	return Werte.zahl("kampf", "einlagen." + art + "_dauer")


func _physics_process(delta: float) -> void:
	if not is_instance_valid(opfer):
		queue_free()
		return
	_zeit += delta
	if art == "rasensprenger":
		_sprenge(delta)
	else:
		_sause(delta)
	for s: Array in _schirme:
		_halte_schirm(s[0], s[1])
	if _zeit >= dauer():
		_ende()


# --- Rasensprenger --------------------------------------------------------

## Dreht sich einmal je Sekunde und spritzt stoßweise im hohen Bogen
func _sprenge(delta: float) -> void:
	opfer.rotation.y += TAU * delta
	_stoss -= delta
	if _stoss > 0.0:
		return
	_stoss = 0.1
	var weite := Werte.zahl("kampf", "einlagen.rasensprenger_weite")
	var richtung := -opfer.global_basis.z
	# 45 Grad nach oben, damit der Bogen genau so weit reicht
	var tempo := sqrt((weite - 1.0) * Kaempfer.SCHWERKRAFT)
	_strahl(opfer.kopf() + Vector3.DOWN * 0.25, (richtung + Vector3.UP).normalized(), tempo, 30, 1.7)
	if Engine.get_physics_frames() % 2 == 0:
		Blut.fleck(opfer.global_position + richtung * randf_range(weite * 0.45, weite), randf_range(0.16, 0.34))
	var f := Spiel.fistus
	if f and opfer.abstand(f) < weite and rad_to_deg(richtung.angle_to((f.global_position - opfer.global_position).slide(Vector3.UP))) < 20.0:
		Spiel.stand.flecken.blut = minf(Spiel.stand.flecken.blut + Werte.zahl("kampf", "flecken.blut"), 1.0)


func _strahl(ort: Vector3, richtung: Vector3, tempo: float, anzahl: int, gross := 1.0) -> void:
	var p := CPUParticles3D.new()
	p.mesh = Blut._dreieck()
	p.amount = anzahl
	p.lifetime = 1.15
	p.one_shot = true
	p.explosiveness = 0.75
	p.direction = richtung
	p.spread = 5.0
	p.initial_velocity_min = tempo * 0.82
	p.initial_velocity_max = tempo
	p.scale_amount_min = 0.07 * gross
	p.scale_amount_max = 0.16 * gross
	p.angular_velocity_max = 500.0
	p.color = Blut.FARBEN[randi() % 2]
	p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	Spiel.zone.add_child(p)
	p.global_position = ort
	p.emitting = true
	p.finished.connect(p.queue_free)


## Bis zu acht Umstehende, die nächsten zuerst
func _spanne_schirme_auf() -> void:
	var nah := get_tree().get_nodes_in_group("figuren").filter(func(k: Kaempfer) -> bool:
		return k is Gast and k != opfer and not (k.liegt or k.fliegt or k.gepackt or k.wuetend or k.gesteuert) and k.tut != Gast.Tut.FLIEHT and k.abstand(opfer) <= Werte.zahl("kampf", "einlagen.schirme_umkreis"))
	nah.sort_custom(func(a: Kaempfer, b: Kaempfer) -> bool: return a.abstand(opfer) < b.abstand(opfer))
	for i in mini(nah.size(), int(Werte.zahl("kampf", "einlagen.schirme"))):
		var g: Gast = nah[i]
		var schirm := Sache.hole_netz("regenschirm_%d" % (i % 4 + 1))
		add_child(schirm)
		schirm.scale = Vector3.ONE * 0.01
		create_tween().tween_property(schirm, "scale", Vector3.ONE, 0.35).set_delay(0.12 * i).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		g.figur.spiele("regenschirm", 0.5, "oben")
		g.figur.halte_oben("regenschirm_halten", "oben")
		Ton.spiele("regenschirm", g.global_position)
		_schirme.append([g, schirm])
		_halte_schirm(g, schirm)


func _halte_schirm(wer: Variant, schirm: Node3D) -> void:
	if not is_instance_valid(wer) or wer.liegt:
		schirm.visible = false
		return
	var g: Gast = wer
	# Schräg gegen den Strahl gehalten
	var weg := (opfer.global_position - g.global_position).slide(Vector3.UP).normalized()
	var hoch := (Vector3.UP + weg * 0.75).normalized()
	var gross := schirm.scale
	schirm.global_transform = Transform3D(Basis(Quaternion(Vector3.UP, hoch)), g.figur.handort("Right"))
	schirm.scale = gross


# --- Luftballon -----------------------------------------------------------

## Zischt in wirren Schleifen durch den Raum und wird dabei schlaffer
func _sause(delta: float) -> void:
	var rest := 1.0 - _zeit / dauer()
	_winkel += (sin(_zeit * 5.3) * 5.5 + cos(_zeit * 2.1) * 3.5) * delta
	var tempo := Werte.zahl("kampf", "einlagen.luftballon_tempo") * (0.45 + 0.55 * rest)
	var hoch := _hoehe + 0.5 + rest * (1.0 + sin(_zeit * 4.7) * 0.6)
	var weg := Vector3(-sin(_winkel), 0, -cos(_winkel)) * tempo
	weg.y = clampf((hoch - opfer.global_position.y) * 5.0, -4.0, 4.0)
	var stoss := opfer.move_and_collide(weg * delta)
	if stoss and absf(stoss.get_normal().y) < 0.7:
		var ab := weg.bounce(stoss.get_normal())
		_winkel = atan2(-ab.x, -ab.z)
	opfer.rotation = Vector3(sin(_zeit * 9.0) * 0.9 - 1.1, _winkel, cos(_zeit * 7.0) * 0.7)
	var schlaff := lerpf(0.72, 1.0, rest)
	opfer.figur.scale = Vector3(_groesse.x * schlaff, _groesse.y, _groesse.z * schlaff)
	_stoss -= delta
	if _stoss <= 0.0:
		_stoss = 0.09
		_strahl(opfer.mitte(), -weg.normalized(), 3.0, 9, 1.3)


# --- Ende -----------------------------------------------------------------

func _ende() -> void:
	set_physics_process(false)
	for s: Array in _schirme:
		s[1].queue_free()
		if is_instance_valid(s[0]):
			s[0].figur.halte_oben("")
			s[0]._zeige_sache()
	opfer.rotation = Vector3(0, opfer.rotation.y, 0)
	opfer.figur.scale = _groesse
	opfer.unverwundbar = false
	opfer.set_physics_process(true)
	treffer.rueckstoss = 0.5
	opfer.falle(treffer)
	Blut._lache(opfer)
	Ereignisse.schandtat.emit(art, opfer.global_position, opfer)
	queue_free()
