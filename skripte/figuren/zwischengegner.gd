class_name Zwischengegner
extends Boss
## Ein Gast, der Fistus in den Weg tritt. Er sieht aus wie der, aus dem er wurde, und hat eine von vier Kampfarten.
## Klammerer halten fest, Treter wirbeln, Werfer bleiben auf Abstand, Wegläufer hauen und rennen.
## Wann er kommt, wartet und wieder kämpft, sagt ihm der Zwischenkampf.

const WERTE := "zwischenkampf"
const ARTEN := ["klammerer", "treter", "werfer", "weglaeufer"]

var kampfart := "klammerer"
var modell := ""
## Steht nur da: vor dem Kampf, nach seinem Sieg und solange Fistus anderes zu tun hat
var wartet := true
## Zuletzt so geführte Angriffe, für Tests
var zuletzt := ""
var _stufe := "vorplatz"
var _zaehlt := 0
## So lange hält er Fistus noch fest
var _haelt := 0.0
var _gerissen := 0
## So lange rennt er noch weg, danach winkt er
var _flucht := 0.0
var _winkt := 0.0
## So lange bleibt der Werfer nach dem Schubsen dran, erst dann will er wieder Luft
var _verschnauft := 0.0
var _blick: Kopfblick
var _geh_zu := Vector3.INF
var _geh_tempo := 0.0


## Tritt an die Stelle des Gastes, mit dessen Körper, Kleidung und Haltung.
static func aus(g: Gast, stufe_: String, kampfart_: String) -> Zwischengegner:
	var z := Zwischengegner.new()
	z._stufe = stufe_
	z.kampfart = kampfart_
	z.modell = g.modell
	z.stimme = g.stimme
	z.sache = null
	z.leben_max = Werte.zahl(WERTE, stufe_ + ".leben")
	z.leben = z.leben_max
	z.name_text = Texte.zufall("zwischen.name_%s_%s" % [kampfart_, "frau" if g.stimme == "frau" else "mann"])
	z.angriff_datei = WERTE
	z.kleider = g.kleider.duplicate()
	z.position = g.position
	z.rotation = g.rotation
	z.figur = g.figur
	return z


func _ready() -> void:
	super()
	if figur.get_parent():
		figur.get_parent().remove_child(figur)
	figur.loese()
	figur.in_hand(null, "Left")
	figur.in_hand(null, "Right")
	figur.grundhaltung = "stehen"
	add_child(figur)
	_blick = Kopfblick.an(figur, 70.0)


func _process(delta: float) -> void:
	var f := Spiel.fistus
	_blick.staerke = move_toward(_blick.staerke, 0.9 if f and not liegt and angriff.is_empty() and abstand(f) < 14.0 else 0.0, delta * 3.0)
	if f:
		_blick.ziel = f.augen()


func beruhige_dich() -> void:
	pass


## Er zählt nicht als Boss für Punkte und Ziele, sein Balken verschwindet trotzdem.
func _melde_sieg() -> void:
	Ereignisse.boss_endet.emit(self)
	besiegt.emit()


func _verhalten(delta: float) -> void:
	if wartet or not kampf_laeuft:
		if _geh_tempo > 0.0 and laufe_zu(_geh_zu, _geh_tempo):
			_geh_tempo = 0.0
		return
	super(delta)


## Vor dem Kampf und danach sagt der Zwischenkampf, wohin er geht. INF heißt stehen bleiben.
func geh(ziel: Vector3, tempo_ := 0.0) -> void:
	_geh_zu = ziel
	_geh_tempo = tempo_ if ziel != Vector3.INF else 0.0
	if _geh_tempo <= 0.0:
		stehe()


## Hält ein, ohne sein Leben zu verlieren
func halte_ein() -> void:
	wartet = true
	_abbrechen()
	geh(Vector3.INF)


func kampftempo() -> float:
	return Werte.zahl(WERTE, "weglaeufer.tempo") if _flucht > 0.0 else super() * 0.9


func pause_nach(_name: String) -> float:
	return Werte.spanne(WERTE, "ablauf.pause")


## Jeder dritte Angriff ist der schwere
func waehle_angriff(weit: float) -> String:
	var schwer := _zaehlt % 3 == 2
	match kampfart:
		"klammerer": return "klammern" if schwer else "schlag"
		"treter": return "drehtritt" if schwer else "tritt"
		"werfer": return "schubs" if weit < 2.2 or _stuermt() or _verschnauft > 0.0 else "wurf"
	return "anlauf" if schwer else "huschhieb"


## Nach zwei Würfen kommt der Werfer selbst
func _stuermt() -> bool:
	return _zaehlt % 3 == 2


func beginne(name_: String, clip := "") -> void:
	_zaehlt += 1
	zuletzt = name_
	super(name_, clip)


func clip_fuer(name_: String) -> String:
	match name_:
		"klammern": return "umklammern_ansetzen"
		"tritt": return "tritt"
		"drehtritt": return "drehtritt"
		"wurf": return "peitschenwurf"
		"huschhieb", "anlauf": return "huschhieb"
	return super(name_)


func baue_treffer(name_: String) -> Treffer:
	var schwer := Werte.gibt_es(WERTE, name_ + ".schwer")
	var t := Treffer.neu(self, "zwischen_" + name_, Werte.zahl(WERTE, _stufe + (".schwer" if schwer else ".leicht")))
	t.rueckstoss = Werte.zahl_oder(WERTE, name_ + ".rueckstoss", 0.0)
	t.schwer = schwer
	return t


func _kampfverhalten(delta: float) -> void:
	var f := Spiel.fistus
	if f == null:
		return
	if _haelt > 0.0:
		_halte_fest(delta)
		return
	if _flucht > 0.0:
		_flucht -= delta
		_renne_weg(f)
		# Weit genug: Er lockt, statt durch den halben Club zu rennen
		if _flucht <= 0.0 or abstand(f) > Werte.zahl(WERTE, "weglaeufer.weit"):
			_flucht = 0.0
			_winkt = Werte.zahl(WERTE, "weglaeufer.winkt")
			figur.gangart = ""
			sagt(Texte.zufall("zwischen.lockt"))
		return
	if _winkt > 0.0:
		_winkt -= delta
		stehe()
		schaue_zu(f.global_position, delta)
		figur.halte("heranwinken")
		if abstand(f) > 2.2:
			return
		_winkt = 0.0
	# Der Werfer will Luft zwischen sich und Fistus
	_verschnauft -= delta
	if kampfart == "werfer" and angriff.is_empty() and pause > 0.15 and _verschnauft <= 0.0 and not _stuermt() and abstand(f) < Werte.zahl(WERTE, "wurf.abstand") * 0.7:
		pause -= delta
		_renne_weg(f)
		return
	super(delta)


## Schluss mit Weglaufen und Werfen, jetzt kommt er selbst
func komm() -> void:
	_flucht = 0.0
	_winkt = 0.0
	figur.gangart = ""
	while _zaehlt % 3 != 2:
		_zaehlt += 1


## Ein Stück fort von Fistus, aber nie in eine Ecke ohne Weg
func _renne_weg(f: Fistus) -> void:
	var weg := (global_position - f.global_position).slide(Vector3.UP)
	weg = weg.normalized() if weg.length() > 0.1 else -global_basis.z
	var karte := get_world_3d().navigation_map
	var bester := global_position
	var guete := -1.0
	for w: float in [0.0, 0.7, -0.7, 1.4, -1.4]:
		var ziel := global_position + weg.rotated(Vector3.UP, w) * 3.0
		var frei := NavigationServer3D.map_get_closest_point(karte, ziel)
		var g := Kaempfer.weit(frei, f.global_position) - absf(w) * 0.4
		if g > guete:
			guete = g
			bester = frei
	laufe_zu(bester, kampftempo())


func triff(name_: String) -> void:
	var f := Spiel.fistus
	match name_:
		"klammern":
			if abstand(f) <= reichweite(name_) and winkel_zu(f.global_position) < 60.0 and not f.ist_unverwundbar():
				_haelt = Werte.zahl(WERTE, "klammern.haelt")
				_gerissen = 0
				f.brich_ab()
				f.gehalten = true
				Ton.stimme(self, "lachen")
			return
		"wurf":
			_wirf(f)
			return
	super(name_)
	if name_ == "schubs" and _verschnauft <= 0.0:
		_verschnauft = Werte.zahl(WERTE, "schubs.verschnauft")
	if kampfart == "weglaeufer":
		_flucht = Werte.spanne(WERTE, "weglaeufer.flucht")
		figur.gangart = "rennen"


func _wirf(f: Fistus) -> void:
	var von := kopf() + Vector3.DOWN * 0.15 - global_basis.z * 0.4
	var weg := f.mitte() - von
	var tempo_ := Werte.zahl(WERTE, "wurf.tempo")
	var t := baue_treffer("wurf")
	var g := Geschoss.neu(t, Sache.hole_netz("flasche_braun"), von, weg.normalized() * tempo_ + Vector3.UP * weg.length() / tempo_ * 2.0)
	g.gelandet.connect(func(ort: Vector3) -> void:
		Ton.spiele("glas_splittert", ort)
		Teilchen.wirf("scherbe", ort, Vector3.UP * 2.0))
	# Die Umstehenden feuern an, sie sollen nicht abgeräumt werden
	g._getroffen = get_tree().get_nodes_in_group("figuren")
	Spiel.zone.add_child(g)


## Er drückt zu. Wer schnell genug drückt, kommt frei und bekommt nichts ab.
func _halte_fest(delta: float) -> void:
	var f := Spiel.fistus
	_haelt -= delta
	stehe()
	schaue_zu(f.global_position, delta)
	figur.halte("umklammern")
	f.global_position = f.global_position.lerp(global_position - global_basis.z * 0.85, minf(delta * 10.0, 1.0))
	if Input.is_action_just_pressed("ausweichen"):
		_gerissen += 1
		Ereignisse.wucht.emit(0.0, 0.25)
	if anteil_gerissen() >= 1.0:
		_lass_los()
		f.befreie()
		taumel_zeit = 0.8
		sagt(Texte.zufall("zwischen.entwischt"))
	elif _haelt <= 0.0:
		_lass_los()
		f.nimm_treffer(baue_treffer("klammern").ziele(f))


func haelt_fest() -> bool:
	return _haelt > 0.0


## Wie weit Fistus schon frei ist, 0 bis 1
func anteil_gerissen() -> float:
	return _gerissen / Werte.zahl(WERTE, "klammern.druecken")


func _lass_los() -> void:
	if _haelt != 0.0:
		_haelt = 0.0
		if Spiel.fistus:
			Spiel.fistus.gehalten = false


func _abbrechen() -> void:
	super()
	_lass_los()
	_flucht = 0.0
	_winkt = 0.0
	if figur:
		figur.gangart = ""


func _exit_tree() -> void:
	_lass_los()


func soll_ausweichen() -> bool:
	return _haelt > 0.0 and Engine.get_physics_frames() % 8 == 0 or super()
