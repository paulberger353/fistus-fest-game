class_name Security
extends Gegner
## Security im Club. Was er zu tun hat, sagt ihm Aerger: meckern, hinauswerfen oder zuschlagen.

## security_1.glb bis security_14.glb: jeder ein anderer Mensch, in einer Zone nie zweimal, siehe freies_aussehen
const MODELLE := ["security_1", "security_2", "security_3", "security_4", "security_5", "security_6", "security_7", "security_8", "security_9", "security_10", "security_11", "security_12", "security_13", "security_14"]
const FRAUEN := ["security_3", "security_6", "security_10", "security_13"]

signal geschlagen
## Der Griff sitzt, jetzt könnten zwei ihn tragen
signal gegriffen
signal fertig_gemeckert

var mit_stock := false
var posten := {}
## Gehört zu einer Welle der großen Prügelei und gibt nie auf
var welle := false
## „meckern", „rauswurf", „knueppel" oder leer
var auftrag := ""
## Zu zweit packen sie zu, allein schlägt er nur
var greift_zu := false
## Hält Fistus gerade fest
var traegt := false
## Was er dabei mit den Armen macht
var haltung := "tragen"
## Der andere hält Fistus schon, er läuft nur noch hin
var kommt_dazu := false
## Eines aus MODELLE
var aussehen := ""
## In der großen Prügelei schon einmal umgehauen: Er kämpft nicht mehr mit und geht, wenn er wieder steht.
var erledigt := false

var _eigener_stock := false
static var _nummer := 0
## Wer zuletzt wann dran war, damit ein Gesicht möglichst spät wiederkommt
static var _zuletzt := {}
var _bleibt := 0.0
var _ist_da := false
var _verloren := 0.0


static func neu(stock: bool) -> Security:
	var s := Security.new()
	s.mit_stock = stock
	s.name_text = "Security"
	s.stimme = "mann_tief"
	s.leben = Werte.zahl("figuren", "security.leben_stock" if stock else "security.leben")
	s.leben_max = s.leben
	s.angriffe = ["security_stock" if stock else "security_schlag"]
	s.ruf = "security.schlagstock"
	return s


## Alle, die gerade in der Zone stehen, liegen oder nach Hause gehen
static func _alle(baum: SceneTree) -> Array:
	return baum.get_nodes_in_group("figuren").filter(func(k: Node) -> bool:
		return k is Security and not k.is_queued_for_deletion() and (Spiel.zone == null or Spiel.zone.is_ancestor_of(k)))


## Aussehen, die gerade niemand in der Zone hat, das am längsten nicht gesehene zuerst
static func freie_aussehen(baum: SceneTree) -> Array:
	var vergeben := _alle(baum).map(func(s: Security) -> String: return s.aussehen)
	var frei := MODELLE.filter(func(m: String) -> bool: return not m in vergeben)
	frei.sort_custom(func(a: String, b: String) -> bool: return _zuletzt.get(a, 0) < _zuletzt.get(b, 0))
	return frei


## Sorgt dafür, dass so viele Neue kommen können, ohne dass jemand doppelt da ist.
## Dafür verschwinden Liegende, zuerst die, die Fistus nicht im Blick hat, dann die am weitesten weg.
static func schaffe_platz(baum: SceneTree, viele: int) -> void:
	var fehlen := viele - freie_aussehen(baum).size()
	if fehlen <= 0:
		return
	var f := Spiel.fistus
	# Auch wer gerade ungesehen nach Hause geht, macht Platz
	var liegende := _alle(baum).filter(func(s: Security) -> bool:
		return s.liegt or s.geht_heim() and (f == null or not f.sieht(s)))
	var rang := func(s: Security) -> float:
		if f == null:
			return 0.0
		return s.abstand(f) + (0.0 if f.sieht(s) else 1000.0)
	liegende.sort_custom(func(a: Security, b: Security) -> bool: return rang.call(a) > rang.call(b))
	for i in mini(fehlen, liegende.size()):
		liegende[i].queue_free()


func _ready() -> void:
	_nummer += 1
	if aussehen.is_empty():
		schaffe_platz(get_tree(), 1)
		var frei := freie_aussehen(get_tree())
		aussehen = frei[0] if not frei.is_empty() else MODELLE[_nummer % MODELLE.size()]
	_zuletzt[aussehen] = _nummer
	super()
	if aussehen in FRAUEN:
		stimme = "frau"
	gibt_auf = not welle
	figur = Figur.spielfigur(aussehen)
	figur.scale = Vector3.ONE * Werte.zahl("figuren", "security_groesse." + aussehen)
	figur.grundhaltung = "arme_verschraenkt"
	add_child(figur)
	if Spiel.zufall.randf() < Werte.zahl("figuren", "security.armbinde"):
		kleider = ["armbinde"]
		ziehe_kleidung_an()
	_eigener_stock = mit_stock
	if mit_stock:
		figur.in_hand(Sache.hole_netz("schlagstock"), "Right")


func _hoehe() -> float:
	return 1.9


func clip_fuer(name_: String) -> String:
	if name_ == "security_griff":
		return "griff_und_wurf"
	return "hieb" if mit_stock else super(name_)


func uebernimm(neuer: String) -> void:
	auftrag = neuer
	greift_zu = false
	if neuer == "meckern":
		_bleibt = Werte.zahl("figuren", "aerger.bleibt")
		_ist_da = false
		_verloren = 0.0
		return
	if neuer == "knueppel" or neuer.is_empty() and mit_stock != _eigener_stock:
		_nimm_stock(neuer == "knueppel")
	if neuer.is_empty():
		beruhige_dich()
	else:
		werde_wuetend()


func _nimm_stock(ja: bool) -> void:
	if mit_stock == ja:
		return
	mit_stock = ja
	angriffe = ["security_stock" if ja else "security_schlag"]
	var neues := Werte.zahl("figuren", "security.leben_stock" if ja else "security.leben")
	leben = clampf(leben + neues - leben_max, 1.0, neues)
	leben_max = neues
	figur.in_hand(Sache.hole_netz("schlagstock") if ja else null, "Right")


func waehle_angriff(weit: float) -> String:
	return "security_griff" if auftrag == "rauswurf" and greift_zu else super(weit)


func beginne(name_: String, clip := "") -> void:
	ruf = "security.rauswurf" if name_ == "security_griff" else "security.schlagstock"
	super(name_, clip)
	if name_ == "security_griff" and Spiel.fistus and Spiel.fistus.sieht(self):
		sagt(Texte.zufall(ruf))


func triff(name_: String) -> void:
	if name_ != "security_griff":
		super(name_)
		return
	# Der Clip gehört auch zu Albrecht. Die Security greift nur, geworfen wird nicht
	figur.loese()
	var f := Spiel.fistus
	if f and abstand(f) <= Werte.zahl("figuren", "security_griff.reichweite") and winkel_zu(f.global_position) <= Werte.zahl("kampf", "gegner.winkel") / 2.0 and not f.ist_unverwundbar():
		gegriffen.emit()


func halte_fest() -> void:
	_abbrechen()
	traegt = true
	kommt_dazu = false
	collision_layer = 0


func lass_los() -> void:
	kommt_dazu = false
	if traegt:
		traegt = false
		haltung = "tragen"
		if not liegt:
			collision_layer = EBENE_FIGUREN


## Läuft hin, meckert und bleibt eine Weile neben Fistus stehen
func _meckere_nach(delta: float) -> void:
	var f := Spiel.fistus
	if f == null:
		return
	var weit := abstand(f)
	_verloren = _verloren + delta if weit > Werte.zahl("kampf", "gegner.aufgeben_abstand") else 0.0
	if _verloren > Werte.zahl("kampf", "gegner.aufgeben_zeit"):
		aufgegeben.emit()
		return
	if weit > 1.8:
		laufe_zu(f.global_position, Werte.zahl("figuren", "tempo.gehen" if _ist_da and weit < 4.0 else "tempo.gegner"))
	else:
		stehe()
		schaue_zu(f.global_position, delta)
		if not _ist_da:
			_ist_da = true
			_meckere()
	if _ist_da:
		_bleibt -= delta
		if _bleibt <= 0.0:
			auftrag = ""
			fertig_gemeckert.emit()


func _verhalten(delta: float) -> void:
	if traegt:
		stehe()
		figur.halte(haltung)
		return
	if kommt_dazu:
		laufe_zu(Spiel.fistus.global_position, Werte.zahl("figuren", "tempo.gegner"))
		return
	if auftrag == "meckern":
		_meckere_nach(delta)
		return
	if wuetend:
		kaempfe(delta)
		return
	if abgelenkt > 0.0:
		stehe()
		schaue_zu(abgelenkt_ort, delta)
	elif posten.is_empty():
		laufe_zu(Spiel.zone.ausgang, 1.8)
		if abstand_vom(Spiel.zone.ausgang) < 0.9:
			queue_free()
	elif laufe_zu(posten.ort, 1.8):
		schaue_zu(posten.blick, delta * 0.3)


## Kein Posten, kein Ärger: Er ist auf dem Weg zum Ausgang
func geht_heim() -> bool:
	return posten.is_empty() and not wuetend and not welle and not traegt and auftrag.is_empty() and not kommt_dazu


func abstand_vom(ort: Vector3) -> float:
	return Kaempfer.weit(global_position, ort)


func werde_wuetend() -> void:
	if not erledigt:
		super()


func _bei_treffer(t: Treffer) -> void:
	if t.taeter == Spiel.fistus and not erledigt:
		geschlagen.emit()
		werde_wuetend()


func beleidigt() -> void:
	_meckere()


func beklaut(_was: String) -> void:
	_meckere()


func angepinkelt() -> void:
	_meckere()


func _meckere() -> void:
	if not wuetend and not liegt and not erledigt:
		sagt(Texte.zufall("security.meckern"))


func _bei_fall(t: Treffer) -> void:
	super(t)
	auftrag = ""
	lass_los()


func _aufgestanden() -> void:
	super()
	posten = {}
	wuetend = false
