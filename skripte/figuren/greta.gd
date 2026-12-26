class_name Greta
extends Gast
## Greta Grün klebt mit der linken Hand an der Theke und kommt nicht weg. Wer sie ärgert, bekommt Ohrfeigen oder den Schall
## aus dem Megafon. Ein Treffer beim Luftholen lässt es pfeifen. Am Boden hängt sie weiter an der Hand.

const TON := Color("#e0b030")

## Dort klebt die linke Hand
var klebt := Vector3.ZERO

var _arm: Klebearm
var _megafon: Node3D
var _schall := 0.0
var _am_mund := 0.0
var _weg_seit := 0.0


static func neuer() -> Greta:
	var g := Greta.new()
	g.art = "meckerer"
	g.kennung = "runa"
	g.name_text = "Greta Grün"
	g.leben = Werte.zahl("figuren", "runa.leben")
	g.leben_max = g.leben
	g.stimme = "runa"
	g.steht_fest = true
	g.bleibt_liegen = true
	g.nicht_packbar = true
	g.sprueche = "runa.kampf"
	g.redet = "runa.parole"
	g.redet_von = Werte.zahl("figuren", "runa.parole_von")
	g.redet_bis = Werte.zahl("figuren", "runa.parole_bis")
	g.nimm_platzhalter()
	return g


func _ready() -> void:
	super()
	angriffe = ["runa_ohrfeige", "runa_megafon"]
	ruf = "runa.kampf"
	figur.grundhaltung = "stehen"
	_schall = Werte.zahl("figuren", "runa.megafon_pause") * 0.5
	if klebt == Vector3.ZERO:
		klebt = global_position + global_basis * Vector3(-0.3, 1.1, -0.2)
	_arm = Klebearm.new()
	_arm.ziele["Left"] = klebt
	_arm.finger["Left"] = Vector3(-0.8, -0.15, -0.6)
	_arm.kraft["Right"] = 0.0
	figur.skelett.add_child(_arm)
	_megafon = baue_megafon()
	add_child(_megafon)
	_arm.modification_processed.connect(_halte_megafon)


## Trichter nach −z, der Griff sitzt im Ursprung
static func baue_megafon() -> Node3D:
	return Einrichtung.hole("megafon", 3, func(k: Kulisse) -> void:
		var b := Basis(Vector3.RIGHT, -PI / 2.0)
		k.drehteil(Vector3(0, 0.1, 0.12), [[0.0, 0.026], [0.05, 0.034], [0.06, 0.05], [0.15, 0.056], [0.2, 0.05], [0.36, 0.115], [0.375, 0.125]], TON, 10, b)
		k.drehteil(Vector3(0, 0.1, 0.12), [[-0.02, 0.036], [0.01, 0.036]], Color("#2a2830"), 10, b)
		k.drehteil(Vector3(0, 0.1, -0.23), [[0.0, 0.112], [0.027, 0.13], [0.03, 0.112], [0.0, 0.03]], Color("#f0ece0"), 10, b)
		k.quader(Vector3(0, -0.05, 0.0), Vector3(0.034, 0.12, 0.045), Color("#2a2830"), 0.006)
		k.quader(Vector3(0, 0.03, -0.028), Vector3(0.016, 0.03, 0.014), Color("#c23a34"), 0.003)
		# Aufkleber: Blatt und Sonne
		k.quader(Vector3(0.056, 0.075, -0.02), Vector3(0.004, 0.05, 0.07), Color("#3f7d5a"), 0.0, 4)
		k.quader(Vector3(-0.058, 0.085, 0.0), Vector3(0.004, 0.035, 0.035), Color("#d0509a"), 0.0, -4))


## Läuft nach der Bewegung des Skeletts, damit das Megafon nicht hinter der Hand herhinkt
func _halte_megafon() -> void:
	if not is_instance_valid(_megafon) or not _megafon.is_inside_tree():
		return
	var hand := figur.handort("Right")
	var haengt := global_basis * Basis(Vector3.RIGHT, -1.15)
	_megafon.global_transform = Transform3D(haengt.orthonormalized().slerp(global_basis.orthonormalized(), _am_mund), hand)


func _process(delta: float) -> void:
	super(delta)
	var soll := 1.0 if angriff == "runa_megafon" or _nachhall > 0.0 else 0.0
	_nachhall -= delta
	_am_mund = move_toward(_am_mund, soll, delta * 5.0)
	_arm.kraft["Right"] = smoothstep(0.0, 1.0, _am_mund)
	var kopf_ := (figur.skelett.global_transform * figur.skelett.get_bone_global_pose(figur.skelett.find_bone("Head"))).origin
	_arm.ziele["Right"] = kopf_ + global_basis * Vector3(0.03, -0.045, -0.27)


var _nachhall := 0.0


func _verhalten(delta: float) -> void:
	stehe()
	_rede(delta)
	_schall -= delta
	if wuetend:
		kaempfe(delta)
	elif abgelenkt > 0.0:
		_drehe(abgelenkt_ort, delta)
	elif starrt > 0.0 and Spiel.fistus:
		starrt -= delta
		_drehe(Spiel.fistus.global_position, delta)
	elif not platz.is_empty():
		_drehe(platz.blick, delta)


## Weiter als der Arm reicht, dreht sie sich nicht um.
func _drehe(ort: Vector3, delta: float) -> void:
	schaue_zu(ort, delta)
	if platz.is_empty():
		return
	var vorn: Vector3 = platz.blick - platz.ort
	var mitte_ := atan2(-vorn.x, -vorn.z)
	rotation.y = mitte_ + clampf(wrapf(rotation.y - mitte_, -PI, PI), -deg_to_rad(105.0), deg_to_rad(105.0))


## Sie geht nie hin. Sie wartet, bis er in Reichweite ist, und holt zwischendurch Luft fürs Megafon.
func kaempfe(delta: float) -> void:
	var f := Spiel.fistus
	if f == null:
		return
	if not angriff.is_empty():
		_fuehre_aus(delta)
		return
	pause = maxf(pause - delta, 0.0)
	var weit_ := abstand(f)
	_weg_seit = _weg_seit + delta if weit_ > Werte.zahl("kampf", "gegner.aufgeben_abstand") else 0.0
	if _weg_seit > Werte.zahl("kampf", "gegner.aufgeben_zeit"):
		_weg_seit = 0.0
		beruhige_dich()
		return
	_drehe(f.global_position, delta)
	if weit_ > Werte.zahl("figuren", "runa_megafon.reichweite"):
		_leitung().laesst_ab(self)
		return
	if pause > 0.0 or not f.angreifbar() or not _leitung().will_angreifen(self) or not _leitung().darf_ansagen(self):
		return
	if weit_ <= Werte.zahl("figuren", "runa_ohrfeige.reichweite") and _schall > 0.0:
		beginne("runa_ohrfeige", "schlag_rechts")
	elif _schall <= 0.0 and winkel_zu(f.global_position) < Werte.zahl("figuren", "runa_megafon.winkel") / 2.0:
		_schall = Werte.zahl("figuren", "runa.megafon_pause")
		beginne("runa_megafon", "rufen")


func triff(name_: String) -> void:
	if name_ == "runa_megafon":
		_nachhall = 0.6
		add_child(Schallkegel.neu(Vector3(0, 1.55, -0.6), Werte.zahl("figuren", "runa_megafon.reichweite"), Werte.zahl("figuren", "runa_megafon.winkel")))
		Ton.stimme(self, "schrei")
		super(name_)
		return
	# Die Ohrfeige trifft alle, die zu nah stehen, auch ihre eigenen Zuhörer.
	Ton.spiele("klatschen_ohrfeige", global_position)
	super(name_)
	for k: Kaempfer in get_tree().get_nodes_in_group("figuren"):
		if k != self and k.kennung.is_empty() and not k.liegt and abstand(k) <= Werte.zahl("figuren", "runa_ohrfeige.reichweite"):
			var t := baue_treffer(name_).ziele(k)
			t.taumeln = 0.4
			k.nimm_treffer(t)


## Beleidigt, geschlagen, angepinkelt, beklaut: Jetzt wird sie laut.
func provoziert() -> void:
	if liegt or wuetend:
		return
	sagt(Texte.zufall("runa.kampf"))
	werde_wuetend()


func beleidigt() -> void:
	provoziert()


func beklaut(_was: String) -> void:
	provoziert()


func angepinkelt() -> void:
	Ton.stimme(self, "ekel")
	provoziert()


func _reagiere(_spricht := true, _heult := false) -> void:
	provoziert()


func _bei_treffer(t: Treffer) -> void:
	if angriff == "runa_megafon" and t.taeter == Spiel.fistus and leben > 0.0:
		Ton.spiele("megafon_pfeifen", global_position)
		sagt(Texte.text("runa.megafon"))
		betaeube(Werte.zahl("figuren", "runa.megafon_betaeubt"))
		wuetend = true
	elif t.taeter == Spiel.fistus and leben > 0.0:
		provoziert()


## Sie wackelt, aber die Hand hält sie fest.
func _taumle(t: Treffer) -> void:
	super(t)
	_schub = Vector3.ZERO


func weiche(_richtung: Vector3, _tempo: float) -> void:
	pass


func _weiche(_ort: Vector3, _weite: float, _delta: float) -> bool:
	return false


func schleudere(_richtung: Vector3, _weite: float) -> void:
	taumle(0.6)


func rutsche_aus() -> void:
	if not liegt:
		taumle(0.6)


func kippe_um(dauer: float) -> void:
	betaeube(dauer)


func flieh() -> void:
	provoziert()


func bleibt_stehen() -> bool:
	return true


## Kein Flug: Die Knie geben nach, sie hängt an der Hand an der Theke. Daneben steht jetzt das Einmachglas.
func falle(t: Treffer) -> void:
	liegt = true
	tot = t.toetet and not nur_ko
	leben = 0.0
	_abbrechen()
	stehe()
	collision_layer = 0
	_nachhall = 0.0
	var neben := klebt - global_position
	neben.y = 0
	# Sie hängt: Der Hintern kommt nicht ganz bis auf den Boden
	position += neben.limit_length(0.24) + Vector3.UP * 0.08
	figur.loese()
	figur.grundhaltung = "boden_sitzen"
	figur.mimik.ruhe = "weg"
	if figur.schild:
		figur.schild.position.y = 1.35
	Spiel.merke_opfer(kennung, tot)
	Ereignisse.liegt.emit(self, tot, t.taeter == Spiel.fistus and t.taeter != null)
	umgefallen.emit(tot)
	_leitung().laesst_ab(self)
	wuetend = false
	Ton.spiele("koerper_faellt", global_position)
	sagt(Texte.text("runa.boden"))
	LoseSache.wirf_hin(Sache.neu("einmachglas"), global_position + global_basis * Vector3(0.55, 0.35, -0.45))


func _liege(delta: float) -> void:
	super(delta)
	figur.laufe(0.0)


func griffpunkt() -> Vector3:
	return global_position + Vector3.UP * (0.6 if liegt else 1.2)
