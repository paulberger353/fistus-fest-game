class_name Kopfsteher
extends Gast
## Macht am Bierfass Kopfstand und trinkt dabei aus dem Schlauch. Jeder Treffer und jeder Rempler im Rennen wirft ihn um.
## Nach einer Weile steht er wieder kopf.

## Auf dem Kopf stehend liegt der Scheitel so hoch über dem Boden
const KOPF_AB := 0.03

## Hahn am Fass, von dort läuft der Schlauch zu seinem Mund
var fass := Vector3.ZERO
var steht_kopf := true

var _arm: Klebearm
var _unten_rest := 0.0
var _kippt := 0.0
var _dreht := 1.0
var _schluck := 2.0
var _schlauch: Node3D
var _uhr := 0.0


static func neuer() -> Kopfsteher:
	var k := Kopfsteher.new()
	k.art = "meckerer"
	k.kennung = "kopfstand"
	k.leben = Werte.zahl("figuren", "kopfstand.leben")
	k.leben_max = k.leben
	k.nimm_modell("gast_05")
	k.ton_farbe = Color("#5a5770")
	k.steht_fest = true
	k.kaempft = false
	k.nicht_packbar = true
	k.redet = "kopfstand.redet"
	k.sprueche = "kopfstand.redet"
	k.redet_von = 7.0
	k.redet_bis = 12.0
	k.hoerweite = 5.0
	return k


func _ready() -> void:
	super()
	figur.grundhaltung = "stehen"
	_arm = Klebearm.new()
	figur.skelett.add_child(_arm)
	_schlauch = Einrichtung.hole("kopfstand_schlauch", 2, func(k: Kulisse) -> void:
		var bogen := [Vector3.ZERO, Vector3(0, 0.12, 0.3), Vector3(0, 0.02, 0.62), Vector3(0, -0.25, 0.85), Vector3(0, -0.2, 1.0)]
		for i in bogen.size() - 1:
			k.rohr(bogen[i], bogen[i + 1], 0.012, Color("#d8c070"), 6))
	add_child(_schlauch)
	_stelle_auf()


func _stelle_auf() -> void:
	steht_kopf = true
	_unten_rest = 0.0
	_dreht = 0.0
	figur.liegt = false
	figur.loese()


func _process(delta: float) -> void:
	super(delta)
	_uhr += delta
	_dreht = move_toward(_dreht, 1.0 if steht_kopf else 0.0, delta * (1.6 if steht_kopf else 4.0))
	var t := smoothstep(0.0, 1.0, _dreht)
	# Er schwankt immer ein bisschen, die Beine rudern gegen
	var schwankt := Vector3(sin(_uhr * 1.3) * 0.05, 0, sin(_uhr * 1.9) * 0.06) * t
	figur.basis = Basis.from_euler(Vector3(PI * t, 0, 0) + schwankt).scaled(Vector3.ONE * groesse)
	figur.position.y = (1.8 * groesse + KOPF_AB) * t
	if figur.schild:
		figur.schild.visible = t < 0.5
	for seite: String in ["Left", "Right"]:
		_arm.kraft[seite] = smoothstep(0.6, 1.0, t)
		var x := 0.36 if seite == "Right" else -0.36
		_arm.ziele[seite] = global_position + global_basis * Vector3(-x, 0.09, -0.16)
		_arm.finger[seite] = global_basis * Vector3(-x * 0.3, -0.05, -1.0)
	_schlauch.visible = steht_kopf and _dreht > 0.95 and fass != Vector3.ZERO
	if _schlauch.visible:
		var mund := global_position + global_basis * Vector3(0, 0.22, -0.14)
		var weg := mund - fass
		var lang := weg.length()
		_schlauch.global_transform = Transform3D(Basis.looking_at(weg / lang, Vector3.UP, true) * Basis.from_scale(Vector3(1, lang, lang)), fass)


func _verhalten(delta: float) -> void:
	stehe()
	if not steht_kopf:
		_unten_rest -= delta
		if _unten_rest <= 0.0:
			_stelle_auf()
		return
	_rede(delta)
	_schluck -= delta
	if _schluck <= 0.0:
		_schluck = Spiel.zufall.randf_range(2.5, 5.0)
		if Spiel.zone.fistus_nah(global_position, 7.0):
			Ton.spiele("gluckern", global_position, "trinken")
	if not platz.is_empty():
		schaue_zu(platz.blick, delta)
	var f := Spiel.fistus
	if f and abstand(f) < 0.95 and Vector2(f.velocity.x, f.velocity.z).length() > Werte.zahl("figuren", "kopfstand.rempler"):
		wirf_um()


## Umgestoßen, aber noch da: Er liegt und steht nach einer Weile wieder kopf.
func wirf_um() -> void:
	if not steht_kopf or liegt:
		return
	steht_kopf = false
	_unten_rest = Werte.zahl("figuren", "kopfstand.wieder")
	_dreht = 0.35
	figur.falle(0.5)
	sagt(Texte.text("kopfstand.faellt"))
	Ton.spiele("koerper_faellt", global_position)


func _bei_treffer(_t: Treffer) -> void:
	if leben > 0.0:
		wirf_um()


## Die Beine zucken nur, sonst bräche es das Liegen ab.
func _taumle(t: Treffer) -> void:
	if steht_kopf:
		super(t)
	_schub = Vector3.ZERO


func _bei_fall(t: Treffer) -> void:
	steht_kopf = false
	_dreht = 0.0
	liege_zeit = Werte.zahl("figuren", "kopfstand.wieder")
	super(t)
	sagt(Texte.text("kopfstand.faellt"))


## Anders als die anderen geht er nicht nach Hause.
func _aufgestanden() -> void:
	super()
	leben = leben_max
	tut = Tut.ALLTAG
	_stelle_auf()


func _reagiere(_spricht := true, _heult := false) -> void:
	if steht_kopf and not liegt:
		sagt(Texte.text("kopfstand.redet"))


func _weiche(_ort: Vector3, _weite: float, _delta: float) -> bool:
	return false


func huepfe(_dauer: float) -> void:
	pass


func kopf() -> Vector3:
	return global_position + Vector3.UP * (2.0 if steht_kopf else 0.6 if _unten_rest > 0.0 else _hoehe() + 0.1)
