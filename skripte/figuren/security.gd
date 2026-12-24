class_name Security
extends Gegner
## Security im Club. Was er zu tun hat, sagt ihm Aerger: meckern, hinauswerfen oder zuschlagen.

## Kommen abwechselnd dran
const MODELLE := ["security", "security_2"]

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

var _eigener_stock := false
static var _nummer := 0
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


func _ready() -> void:
	super()
	gibt_auf = not welle
	_nummer += 1
	figur = Figur.spielfigur(MODELLE[_nummer % MODELLE.size()])
	figur.scale = Vector3.ONE * 1.03
	figur.grundhaltung = "arme_verschraenkt"
	add_child(figur)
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


func abstand_vom(ort: Vector3) -> float:
	return Vector2(ort.x - global_position.x, ort.z - global_position.z).length()


func _bei_treffer(t: Treffer) -> void:
	if t.taeter == Spiel.fistus:
		geschlagen.emit()
		werde_wuetend()


func beleidigt() -> void:
	_meckere()


func beklaut(_was: String) -> void:
	_meckere()


func angepinkelt() -> void:
	_meckere()


func _meckere() -> void:
	if not wuetend and not liegt:
		sagt(Texte.zufall("security.meckern"))


func _bei_fall(t: Treffer) -> void:
	super(t)
	auftrag = ""
	lass_los()


func _aufgestanden() -> void:
	super()
	posten = {}
	wuetend = false
