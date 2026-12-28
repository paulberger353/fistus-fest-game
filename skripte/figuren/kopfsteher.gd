class_name Kopfsteher
extends Gast
## Macht auf dem Tisch am Bierfass Handstand mit gestreckten Armen und trinkt dabei aus dem Schlauch. Drei Freunde feuern ihn an.
## Jeder Treffer und jeder Rempler im Rennen wirft ihn vom Tisch: Er überschlägt sich, das Bier spritzt. Nach einer Weile steigt er wieder hinauf.

## So hoch hängt der Scheitel über der Tischplatte, die Arme sind dabei gestreckt
const KOPF_AB := 0.045
## So lange dauern der Sturz und der Weg zurück, in Sekunden
const STURZ := 0.85
const HINAUF := 1.3

## Hahn am Fass, von dort läuft der Schlauch zu seinem Mund
var fass := Vector3.ZERO
var steht_kopf := true
## Höhe der Tischplatte und die Stelle davor, auf die er knallt
var tisch := 0.0
var fallort := Vector3.INF
var freunde: Array[Fassfreund] = []

var _arm: Klebearm
var _unten_rest := 0.0
var _kippt := 0.0
## 0 steht er unten, 1 im Handstand auf dem Tisch
var _dreht := 1.0
var _stuerzt := false
var _rueckwaerts := false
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
	_dreht = 1.0


func _stelle_auf() -> void:
	steht_kopf = true
	_rueckwaerts = false
	_unten_rest = 0.0
	_stuerzt = false
	_dreht = 0.0
	figur.liegt = false
	figur.loese()


func _process(delta: float) -> void:
	super(delta)
	_uhr += delta
	_dreht = move_toward(_dreht, 1.0 if steht_kopf else 0.0, delta / (HINAUF if steht_kopf else STURZ))
	var t := smoothstep(0.0, 1.0, _dreht) if steht_kopf else _dreht
	# Er schwankt immer ein bisschen, die Beine rudern gegen
	var schwankt := Vector3(sin(_uhr * 1.3) * 0.05, 0, sin(_uhr * 1.9) * 0.06) * t
	# Hinauf dreht er sich auf die Hände, hinunter geht es über den Kopf weiter: Das gibt den Überschlag
	var auf := steht_kopf or _rueckwaerts
	var kippt := PI * t if auf else TAU - PI * t
	figur.basis = Basis.from_euler(Vector3(kippt, 0, 0) + schwankt).scaled(Vector3.ONE * groesse)
	var boegen := sin(PI * t) * (0.25 if auf else 0.45)
	figur.position.y = (tisch + 1.8 * groesse + KOPF_AB) * t + boegen if auf else (tisch + 1.8 * groesse + KOPF_AB) * t * t + boegen
	if not platz.is_empty() and fallort.is_finite() and not fliegt and not gepackt:
		var o: Vector3 = fallort.lerp(platz.ort, t)
		global_position = Vector3(o.x, global_position.y, o.z)
	if _stuerzt:
		_sturz(t)
	if figur.schild:
		figur.schild.visible = t < 0.5
	for seite: String in ["Left", "Right"]:
		_arm.kraft[seite] = smoothstep(0.6, 1.0, t)
		var x := 0.21 if seite == "Right" else -0.21
		_arm.ziele[seite] = global_position + global_basis * Vector3(-x, tisch + 0.06, -0.02)
		_arm.finger[seite] = global_basis * Vector3(-x * 0.3, -0.05, -1.0)
	_schlauch.visible = steht_kopf and _dreht > 0.95 and fass != Vector3.ZERO
	if _schlauch.visible:
		var mund := global_position + global_basis * Vector3(0, tisch + KOPF_AB + 0.19, -0.13)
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
	if f and abstand(f) < Werte.zahl("figuren", "kopfstand.nah") and Vector2(f.velocity.x, f.velocity.z).length() > Werte.zahl("figuren", "kopfstand.rempler"):
		wirf_um()


## Umgestoßen, aber noch da: Er liegt und steht nach einer Weile wieder kopf.
func wirf_um() -> void:
	if not steht_kopf or liegt:
		return
	steht_kopf = false
	_unten_rest = Werte.zahl("figuren", "kopfstand.wieder")
	_stuerze()
	sagt(Texte.text("kopfstand.faellt"))


## Der Schlauch reißt ab, das Bier spritzt, und die Freunde lachen
func _stuerze() -> void:
	# Noch halb beim Hinaufklettern fällt er dorthin zurück, wo er herkam, ohne Überschlag
	_rueckwaerts = _dreht < 0.9
	_dreht = smoothstep(0.0, 1.0, _dreht) if _rueckwaerts else 1.0
	_stuerzt = true
	Ton.spiele("tisch_kippt", global_position)
	if is_inside_tree():
		for i in 3:
			Blut._wolke(global_position + Vector3.UP * (tisch + 0.3 + i * 0.35), Vector3(i - 1.0, 1.4, 0.4), 26, [Color("#f2b83a"), Color("#fff2d0"), Color("#e09a20")][i], 0.13)
	for g in freunde:
		if is_instance_valid(g):
			g.lache()


## Kurz vor dem Boden geht er in die Liegehaltung über, dann knallt es
func _sturz(t: float) -> void:
	if t < 0.4 and not figur.liegt:
		figur.falle(0.5)
	if t <= 0.0:
		_stuerzt = false
		Ton.spiele("koerper_faellt", global_position, "koerper")
		Ereignisse.wucht.emit(0.0, 0.25)


func _bei_treffer(_t: Treffer) -> void:
	if leben > 0.0:
		wirf_um()


## Die Beine zucken nur, sonst bräche es das Liegen ab.
func _taumle(t: Treffer) -> void:
	if steht_kopf:
		super(t)
	_schub = Vector3.ZERO


func _bei_fall(t: Treffer) -> void:
	if steht_kopf:
		_stuerze()
	steht_kopf = false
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
