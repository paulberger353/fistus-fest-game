class_name Security
extends Gegner
## Security im Club. In diesem Stand ohne Ärger-System: Er kämpft, sobald Fistus einen von ihnen schlägt.

signal geschlagen

var mit_stock := false
var posten := {}
## Gehört zu einer Welle der großen Prügelei und gibt nie auf
var welle := false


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
	figur = Figur.spielfigur("chef", Color("#30303c"))
	figur.scale = Vector3.ONE * 1.03
	figur.grundhaltung = "arme_verschraenkt"
	add_child(figur)
	if mit_stock:
		figur.in_hand(Sache.hole_netz("schlagstock"), "Right")


func _hoehe() -> float:
	return 1.9


func clip_fuer(_name: String) -> String:
	return "hieb" if mit_stock else super(_name)


func _verhalten(delta: float) -> void:
	if wuetend:
		kaempfe(delta)
		return
	if posten.is_empty():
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


func _aufgestanden() -> void:
	super()
	posten = {}
	wuetend = false
