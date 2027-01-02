class_name Kante
extends Tuersteher
## 2,05 m, langsam, ein gewaltiger Schwinger. Wer im letzten Moment ausweicht, lässt ihn Strich treffen.

## Dieser Schwinger landet bei Strich
var trick := false
var _versucht := false
var _leuchten: OmniLight3D


func _init() -> void:
	super()
	kennung = "kante"
	name_text = "Jannik"
	stimme = "kante"
	angriffe = ["kante_schwinger"]


func _ready() -> void:
	super()
	_aufbauen("kante", Color.WHITE, 1.139)
	_leuchten = OmniLight3D.new()
	_leuchten.light_color = Color("#ffe08a")
	_leuchten.light_energy = 6.0
	_leuchten.omni_range = 1.6
	_leuchten.visible = false
	add_child(_leuchten)
	Spiel.fistus.ausgewichen.connect(_bei_ausweichen)


func _hoehe() -> float:
	return 2.05


func beginne_kampf() -> void:
	super()
	Ereignisse.boss_beginnt.emit(self)


func _halb() -> bool:
	return leben <= leben_max / 2.0


func kampftempo() -> float:
	return Werte.zahl(DATEI, "tuersteher.kante_tempo_spaet" if _halb() else "tuersteher.kante_tempo")


func clip_fuer(_name: String) -> String:
	return "haken"


func beginne(name_: String, clip := "") -> void:
	super(name_, clip)
	trick = false
	_versucht = false
	if _halb():
		ansage_rest = Werte.zahl(DATEI, "kante_schwinger.ansage_spaet")
		ansage_ganz = ansage_rest
		figur.hole_aus(_clip, ansage_rest)
	if Spiel.zufall.randf() < 0.4:
		sagt(Texte.zufall("tuersteher.kante"))
	(partner as Strich).klammere()


## In diesem Fenster reißt Fistus sich los.
func im_fenster() -> bool:
	return not angriff.is_empty() and ansage_rest <= Werte.zahl(DATEI, "tuersteher.fenster")


## Seine Faust leuchtet schon, und das Fenster ist dasselbe wie beim Ausweichen
func konter_grundfenster() -> float:
	return Werte.zahl(DATEI, "tuersteher.fenster")


func zeigt_stern() -> bool:
	return false


## Der Schwinger reißt ihn einmal um sich selbst. Hing Kai am Bein, purzelt der weg.
func _bei_konter(_name: String) -> void:
	figur.spiele("haken", 0.7, "", 0.5)
	figur.rotation.y = 0.0
	create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT).tween_property(figur, "rotation:y", TAU, 0.7).finished.connect(func() -> void: figur.rotation.y = 0.0)
	sagt(Texte.text("boss.konter_jannik"))


func werde_gekontert() -> void:
	var kai := partner as Strich
	var hing := kai.klammert
	super()
	if hing and not kai.liegt:
		var weg := (kai.global_position - global_position).slide(Vector3.UP).normalized()
		kai.taumle(1.0)
		kai._schub = weg * 1.5 * 5.0
		kai.figur.spiele("rueckstoss", 1.0)


func _bei_ausweichen() -> void:
	if angriff.is_empty() or _versucht or not (partner as Strich).klammert:
		return
	_versucht = true
	if im_fenster():
		trick = true
		(partner as Strich).lass_los()
		Spiel.fistus.befreie()


func _fuehre_aus(delta: float) -> void:
	_leuchten.visible = im_fenster()
	_leuchten.global_position = figur.handort("Right")
	# Weggehen hilft nicht, er geht beim Ausholen mit
	var f := Spiel.fistus
	if (partner as Strich).klammert and abstand(f) > 1.5:
		laufe_zu(f.global_position, kampftempo())
	super(delta)


func _abbrechen() -> void:
	super()
	if _leuchten:
		_leuchten.visible = false
	if partner:
		(partner as Strich).lass_los()


func triff(name_: String) -> void:
	_leuchten.visible = false
	(partner as Strich).lass_los()
	if not trick:
		super(name_)
		return
	trick = false
	var t := Treffer.neu(self, "kante_schwinger", Werte.zahl(DATEI, "tuersteher.trick_schaden"))
	t.schwer = true
	Ton.spiele("schlag_schwer", partner.global_position)
	partner.nimm_treffer(t.ziele(partner))
	if not liegt:
		var dauer := Werte.zahl(DATEI, "tuersteher.trick_offen")
		streite(dauer)
		partner.streite(dauer)
		sagt(Texte.zufall("tuersteher.ups"))


func pause_nach(_name: String) -> float:
	return Werte.spanne(DATEI, "kante_schwinger.pause")


func soll_ausweichen() -> bool:
	return im_fenster()
