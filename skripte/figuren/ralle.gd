class_name Ralle
extends Gast
## Der Wirt. Alle 8 bis 12 s dreht er sich für 4 s zum Schnapsregal um, dann merkt er nichts.

## Fläche hinter der Theke
var theke := Rect2()
var umgedreht := false
var _wechsel := 5.0
var _erwischt_pause := 0.0


static func neuer() -> Ralle:
	var r := Ralle.new()
	r.kennung = "ralle"
	r.name_text = "Ralle"
	r.leben = Werte.zahl("figuren", "ralle.leben")
	r.leben_max = r.leben
	r.stimme = "mann_tief"
	r.ton_farbe = Color("#c8a070")
	r.steht_fest = true
	r.bleibt_liegen = true
	r.sprueche = "ralle.meckert"
	return r


func _ready() -> void:
	super()
	angriffe = ["ralle_lappen"]
	ruf = "ralle.lappen"


func clip_fuer(_name: String) -> String:
	return "schwinger"


func _verhalten(delta: float) -> void:
	_erwischt_pause -= delta
	if wuetend or tut != Tut.ALLTAG:
		umgedreht = false
		super(delta)
		return
	if not platz.is_empty() and abstand_zu(platz.ort) > 0.5:
		super(delta)
		return
	_wechsel -= delta
	if _wechsel <= 0.0:
		umgedreht = not umgedreht
		_wechsel = Werte.zahl("figuren", "ralle.umgedreht") if umgedreht else Werte.spanne("figuren", "ralle.umdrehen")
	stehe()
	var vorn: Vector3 = platz.blick - global_position
	schaue_zu(global_position + (vorn if not umgedreht else -vorn), delta)
	var f := Spiel.fistus
	if f and theke.has_point(Vector2(f.global_position.x, f.global_position.z)):
		erwische()


## Fistus steht hinter der Theke oder bedient sich
func erwische() -> void:
	if umgedreht or liegt or wuetend or _erwischt_pause > 0.0:
		return
	_erwischt_pause = 15.0
	sagt(Texte.zufall("ralle.erwischt"))
	Ton.stimme(self, "schrei")
	werde_wuetend()
	var nahe: Array = get_tree().get_nodes_in_group("figuren").filter(func(k: Kaempfer) -> bool:
		return k is Gast and k.kennung.is_empty() and not k.liegt and not k.gesteuert and k.tut != Tut.FLIEHT)
	nahe.sort_custom(func(a: Gast, b: Gast) -> bool: return a.abstand(self) < b.abstand(self))
	for i in mini(int(Werte.zahl("figuren", "ralle.hetzt")), nahe.size()):
		nahe[i].werde_wuetend()


func bei_erfolg(_name: String) -> void:
	Spiel.zone.anzeige.verschwimme(Werte.zahl("figuren", "ralle_lappen.verschwommen"))
	Ton.spiele("klatschen_lappen", global_position)


func _bei_fall(t: Treffer) -> void:
	super(t)
	sagt(Texte.text("ralle.boden"))
