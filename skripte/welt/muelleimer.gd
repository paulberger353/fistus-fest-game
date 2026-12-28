class_name Muelleimer
extends Zerstoerbar
## Mülleimer: mit E darin wühlen, mit einem Tritt umwerfen. Nach drei Funden ist er eine Weile leer.

const GROESSE := Vector3(0.45, 0.8, 0.45)
const ESSEN := ["pizza", "doener", "pommes", "bratwurst", "sockengurke", "keule", "trittburger", "fischbroetchen"]

var funde := 0

var _leer := 0.0
var _muell: Node3D


static func neuer(kennung_: String, ort: Vector3) -> Muelleimer:
	var m := Muelleimer.new()
	m.kennung = kennung_
	m.groesse = GROESSE
	m.klang = "muelleimer_kippt"
	m.position = ort
	return m


func _ready() -> void:
	super()
	add_to_group("benutzbar")
	mit(Sache.hole_netz("muelleimer"))
	_muell = Sache.hole_netz("muell")
	mit(_muell)
	if kaputt:
		_liege_auf(1.0)
	zerstoert.connect(_kullere)


func _physics_process(delta: float) -> void:
	if _leer <= 0.0 or kaputt:
		return
	_leer -= delta
	if _leer <= 0.0:
		funde = 0
		_muell.visible = true


func ist_leer() -> bool:
	return funde >= int(Werte.zahl("welt", "muell.funde"))


func hinweis(_fistus: Node3D) -> String:
	if kaputt or ist_leer() or (brand and brand.lage != Brennbar.Lage.KALT):
		return ""
	return Texte.text("wort.durchsuchen")


func benutze(f: Node3D) -> void:
	f.haende.wuehle(Werte.zahl("welt", "muell.dauer"), func() -> void:
		if hinweis(f).is_empty():
			return
		funde += 1
		get_tree().call_group("trugbilder", "benutzt", "muelleimer", global_position)
		if Spiel.zone and Spiel.zone.krawatte:
			Spiel.zone.krawatte.erledigt("muelleimer")
		if ist_leer():
			_leer = Werte.zahl("welt", "muell.leer")
			_muell.visible = false
		f.haende.nimm(ziehe()), "aufheben")
	Ton.spiele("nehmen", global_position, "koerper")


func griffpunkt() -> Vector3:
	return global_position + Vector3.UP * GROESSE.y


## Ein Fund nach den Anteilen in welt.cfg
static func ziehe() -> Sache:
	var w := Spiel.zufall.randf() * 100.0
	w -= Werte.zahl("welt", "muell.rest")
	if w < 0.0:
		return Sache.neu("rest")
	w -= Werte.zahl("welt", "muell.essen")
	if w < 0.0:
		return Sache.neu(ESSEN[Spiel.zufall.randi() % ESSEN.size()])
	w -= Werte.zahl("welt", "muell.flasche")
	if w < 0.0:
		return Sache.neu("flasche_braun", false)
	return Sache.neu("dose")


## Umgetreten: Drei Sachen kullern in die Richtung, in die er fällt.
func _kullere() -> void:
	create_tween().tween_method(_liege_auf, 0.0, 1.0, 0.35)
	_muell.visible = false
	if ist_leer():
		return
	var weg := fallrichtung
	if weg == Vector3.INF:
		weg = (global_position - Spiel.fistus.global_position).slide(Vector3.UP).normalized() if Spiel.fistus else Vector3.BACK
	# Steht die Richtung fest, muss der Müll auch dort ankommen
	var kraft := 1.3 if fallrichtung != Vector3.INF else 1.0
	for i in int(Werte.zahl("welt", "muell.kullert")):
		var seite := weg.rotated(Vector3.UP, (i - 1) * (0.25 if fallrichtung != Vector3.INF else 0.5))
		LoseSache.wirf_hin(ziehe(), global_position + weg * 0.45 + seite * 0.25 + Vector3.UP * 0.45, seite * Spiel.zufall.randf_range(1.6, 2.8) * kraft + Vector3.UP * 1.2 * kraft)


## Der liegende Eimer ruht auf seinem Mantel statt halb im Boden
func _liege_auf(anteil: float) -> void:
	_modell.position.y = GROESSE.x / 2.0 * anteil
