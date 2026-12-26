class_name BioBernd
extends Gast
## Bio-Bernd hält neben seinem Lastenrad Vorträge. Wer ihn ärgert, bekommt den Lauch: drei Schläge, dann erschrickt er
## vor sich selbst und redet über Gewalt. Der Lauch bricht mit jedem Treffer ein Stück ab, bis kaum noch etwas übrig ist.

const GRIFF := 0.16
## Östlich davon liegt auf dem Vorplatz der Park
const PARK_AB := 20.0

## Länge des Lauchs in Metern
var lauch := 1.4

var _folge := 0
var _netz: Node3D
var _vortrag := 0.0
var _gesagt := false
var _beutel_leer := false


static func neuer() -> BioBernd:
	var b := BioBernd.new()
	b.art = "meckerer"
	b.kennung = "malte"
	b.name_text = "Bio-Bernd"
	b.leben = Werte.zahl("figuren", "malte.leben")
	b.leben_max = b.leben
	b.stimme = "malte"
	b.steht_fest = true
	b.sprueche = "malte.kampf"
	b.redet = "malte.vortrag"
	b.redet_von = Werte.zahl("figuren", "malte.vortrag_von")
	b.redet_bis = Werte.zahl("figuren", "malte.vortrag_bis")
	b.hoerweite = Werte.zahl("figuren", "malte.hoerweite")
	b.haltung = "vortrag"
	b.nimm_platzhalter()
	b.trage_eigenes()
	return b


func _ready() -> void:
	super()
	angriffe = ["lauch_schlag"]
	ruf = "malte.schlag"
	lauch = Werte.zahl("figuren", "malte.lauch")
	_zeige_lauch()


## In der Hand ist immer der Lauch, nie ein Getränk.
func _zeige_sache() -> void:
	_angezeigt = sache


func _zeige_lauch() -> void:
	_netz = baue_lauch(lauch)
	figur.in_hand(_netz, "Right", GRIFF)


## Ein Lauch dieser Länge: unten Wurzeln und weiß, oben dunkle Blätter. Was abgebrochen ist, fehlt oben.
static func baue_lauch(laenge: float) -> Node3D:
	return Einrichtung.hole("lauch_%d" % roundi(laenge * 100.0), 4, func(k: Kulisse) -> void:
		var weiss := Color("#e4e2cc")
		var hell := Color("#a8c070")
		var dunkel := Color("#3f7a4a")
		for i in 7:
			var w := TAU * i / 7.0
			k.rohr(Vector3(cos(w) * 0.012, 0.01, sin(w) * 0.012), Vector3(cos(w) * 0.035, -0.05 - 0.012 * (i % 3), sin(w) * 0.035), 0.003, Color("#c8b890"), 3)
		var ringe := [[0.0, 0.030, weiss], [0.05, 0.036, weiss], [0.45, 0.034, weiss], [0.70, 0.036, hell], [0.90, 0.044, dunkel], [1.0, 0.040, dunkel]]
		for i in ringe.size() - 1:
			var a: float = ringe[i][0]
			var b := minf(ringe[i + 1][0], laenge)
			if a >= laenge:
				break
			var dick := lerpf(ringe[i][1], ringe[i + 1][1], (b - a) / (ringe[i + 1][0] - a))
			k.drehteil(Vector3(0, a, 0), [[0.0, ringe[i][1]], [b - a, dick]], ringe[i + 1][2], 8)
		if laenge > 1.0:
			# Blätter fächern auf und knicken an den Spitzen
			for i in 6:
				var w := TAU * i / 6.0 + 0.3
				var nach := Vector3(cos(w), 0, sin(w))
				var hoch := laenge - 0.09 * (i % 3)
				var knick := lerpf(0.95, hoch, 0.65)
				k.rohr(Vector3(0, 0.94, 0) + nach * 0.02, Vector3(0, knick, 0) + nach * 0.07, 0.024, k.schwanke(dunkel, 0.25), 4)
				k.rohr(Vector3(0, knick, 0) + nach * 0.07, Vector3(0, hoch - 0.02 * (i % 2), 0) + nach * 0.15, 0.014, k.schwanke(dunkel, 0.25), 4)
		else:
			# Bruchstelle: ausgefranste Fasern
			for i in 6:
				var w := TAU * i / 6.0
				k.rohr(Vector3(cos(w) * 0.022, laenge - 0.01, sin(w) * 0.022), Vector3(cos(w) * 0.034, laenge + 0.03 + 0.015 * (i % 2), sin(w) * 0.034), 0.005, hell, 3))


## Mit dem Stummel muss er dicht ran.
func reichweite(name_: String) -> float:
	var ganz := Werte.zahl("figuren", "malte.lauch")
	var rest := Werte.zahl("figuren", "malte.lauch_rest")
	return lerpf(Werte.zahl("figuren", "malte.reichweite_rest"), super(name_), clampf(inverse_lerp(rest, ganz, lauch), 0.0, 1.0))


func _verhalten(delta: float) -> void:
	if wuetend and angriff.is_empty():
		if offen_zeit > 0.0:
			stehe()
			if Spiel.fistus:
				schaue_zu(Spiel.fistus.global_position, delta * 0.4)
			return
		if not erreichbar():
			_rede_von_unten(delta)
			return
	super(delta)


## Aufs Dach, auf die Rampe und in den Park geht er nicht mit.
func erreichbar() -> bool:
	return Spiel.fistus == null or Spiel.fistus.global_position.y < Werte.zahl("figuren", "malte.hoehe") and not (Spiel.zone.nummer == 1 and Spiel.fistus.global_position.x > PARK_AB)


func _rede_von_unten(delta: float) -> void:
	stehe()
	figur.halte("vortrag")
	schaue_zu(Spiel.fistus.global_position, delta)
	_vortrag -= delta
	if _vortrag <= 0.0:
		_vortrag = Werte.zahl("figuren", "malte.vortrag_von") * 0.6
		sagt(Texte.zufall("malte.vortrag"))
	_weit_weg += delta
	if _weit_weg > Werte.zahl("kampf", "gegner.aufgeben_zeit") * 2.0:
		beruhige_dich()


func beginne(name_: String, clip := "") -> void:
	if not _gesagt:
		_gesagt = true
		sagt(Texte.text("malte.schlag"))
	super(name_, clip)


func clip_fuer(_name: String) -> String:
	return "rundumschlag" if _folge == int(Werte.zahl("figuren", "malte.folge")) - 1 else "hieb"


## Nach dem dritten Schlag erschrickt er und ist offen, so lange er redet.
func pause_nach(_name: String) -> float:
	_folge += 1
	if _folge < int(Werte.zahl("figuren", "malte.folge")):
		return Werte.zahl("figuren", "malte.abstand")
	_folge = 0
	var dauer := Werte.zahl("figuren", "malte.offen")
	oeffne.call_deferred(dauer)
	_erschrick.call_deferred(dauer)
	return dauer + Werte.zahl("figuren", "malte.abstand")


func _erschrick(dauer: float) -> void:
	if liegt:
		return
	sagt(Texte.zufall("malte.gewalt"))
	figur.spiele("erschrecken", dauer)
	if figur.mimik:
		figur.mimik.zeige("angst", dauer)


func bei_erfolg(_name: String) -> void:
	var neu := maxf(lauch - Werte.zahl("figuren", "malte.lauch_bruch"), Werte.zahl("figuren", "malte.lauch_rest"))
	if neu >= lauch:
		return
	lauch = neu
	var spitze := _netz.global_transform * Vector3(0, lauch, 0) if is_instance_valid(_netz) else griffpunkt()
	_zeige_lauch()
	Ton.spiele("lauch_bricht", global_position)
	Spiel.zone.add_child(Lauchstueck.neu(spitze, -global_basis.orthonormalized().z))


func werde_wuetend() -> void:
	if not wuetend:
		_folge = 0
		_weit_weg = 0.0
	super()


## Sein Rad liegt um, oder er wurde sonst wie geärgert.
func provoziert() -> void:
	if liegt or wuetend or tut == Tut.GEHT:
		return
	sagt(Texte.text("malte.kampf"))
	tut = Tut.ALLTAG
	werde_wuetend()


## Leer heißt: Er hat nur gesehen, wie jemand anderes beklaut wurde.
func beklaut(was: String) -> void:
	if not was.is_empty():
		provoziert()
	elif not (liegt or wuetend) and tut == Tut.ALLTAG:
		sagt(Texte.zufall("malte.vortrag"))
		starrt = maxf(starrt, 3.0)


func _reagiere(_spricht := true, _heult := false) -> void:
	provoziert()


func _bei_fall(t: Treffer) -> void:
	super(t)
	sagt(Texte.text("malte.boden"))
	if _beutel_leer:
		return
	_beutel_leer = true
	for i in int(Werte.zahl("figuren", "malte.pilze")):
		var w := TAU * i / 3.0 + 0.4
		LoseSache.wirf_hin(Sache.neu("pilz"), global_position + Vector3.UP * 0.8, Vector3(cos(w), 2.2, sin(w)), 0.4)


## Ein abgebrochenes Ende: fliegt weg, bleibt kurz liegen
class Lauchstueck extends Node3D:
	var _tempo := Vector3.ZERO
	var _rest := 12.0

	static func neu(ort: Vector3, nach: Vector3) -> Lauchstueck:
		var s := Lauchstueck.new()
		s.position = ort
		s._tempo = nach * 1.6 + Vector3(randf_range(-1.0, 1.0), 2.4, randf_range(-1.0, 1.0))
		s.add_child(Einrichtung.hole("lauchstueck", 5, func(k: Kulisse) -> void:
			k.rohr(Vector3(-0.07, 0.03, 0), Vector3(0.07, 0.03, 0), 0.032, Color("#6a9a55"), 7)
			for i in 4:
				k.rohr(Vector3(0.06, 0.03, 0), Vector3(0.12, 0.02 + 0.02 * i, (i - 1.5) * 0.03), 0.008, Color("#a8c070"), 3)))
		return s

	func _physics_process(delta: float) -> void:
		_rest -= delta
		if _rest <= 0.0:
			queue_free()
		if _tempo == Vector3.ZERO:
			return
		_tempo.y -= Kaempfer.SCHWERKRAFT * delta
		global_position += _tempo * delta
		rotation += Vector3(7.0, 4.0, 5.0) * delta
		if global_position.y <= 0.02 and _tempo.y < 0.0:
			global_position.y = 0.02
			rotation = Vector3(0, rotation.y, 0)
			_tempo = Vector3.ZERO
