class_name Vivi
extends Gast
## Vivi Vibes filmt Fistus vom Podest aus und kommentiert jede Schandtat. Ihr Ringlicht blendet, wer ihr zu nah kommt
## und hinschaut. Der erste Treffer kostet sie das Handy, das liegt dann am Boden und streamt weiter.

var handy: Livehandy

var _arm: Klebearm
var _hebt := 0.0
var _satzpause := 0.0
var _blendet_in := 2.0
var _weiss: ColorRect


static func neuer() -> Vivi:
	var v := Vivi.new()
	v.art = "meckerer"
	v.kennung = "vivi"
	v.name_text = "Vivi Vibes"
	v.leben = Werte.zahl("figuren", "vivi.leben")
	v.leben_max = v.leben
	v.stimme = "vivi"
	v.kaempft = false
	v.nur_ko = true
	v.bleibt_liegen = true
	v.steht_fest = true
	v.sprueche = "vivi.filmt"
	v.redet = "vivi.filmt"
	v.hoerweite = Werte.zahl("figuren", "vivi.filmt")
	v.nimm_platzhalter()
	return v


func _ready() -> void:
	super()
	figur.grundhaltung = "stehen"
	handy = Livehandy.new()
	add_child(handy)
	_arm = Klebearm.new()
	_arm.kraft["Right"] = 0.0
	figur.skelett.add_child(_arm)
	_arm.modification_processed.connect(_halte_handy)
	var schicht := CanvasLayer.new()
	schicht.layer = 4
	add_child(schicht)
	_weiss = ColorRect.new()
	_weiss.color = Color(1.0, 0.98, 0.94, 0.0)
	_weiss.set_anchors_preset(Control.PRESET_FULL_RECT)
	_weiss.mouse_filter = Control.MOUSE_FILTER_IGNORE
	schicht.add_child(_weiss)
	Ereignisse.schandtat.connect(_bei_schandtat)


func _halte_handy() -> void:
	if handy == null or not handy.gehalten or not is_inside_tree():
		return
	handy.global_transform = Transform3D(global_basis.orthonormalized() * Basis(Vector3.RIGHT, lerpf(-1.2, -0.12, _hebt)), figur.handort("Right"))


func _process(delta: float) -> void:
	super(delta)
	_satzpause -= delta
	_blende(delta)
	var filmt := not liegt and handy != null and handy.gehalten and _in_sicht(Werte.zahl("figuren", "vivi.filmt"))
	_hebt = move_toward(_hebt, 1.0 if filmt else 0.35 if not liegt and handy != null and handy.gehalten else 0.0, delta * 3.0)
	_arm.kraft["Right"] = smoothstep(0.0, 1.0, _hebt)
	_arm.ziele["Right"] = global_position + global_basis * Vector3(0.20, 1.42, -0.42)
	# Die Finger liegen quer um den Stab
	_arm.finger["Right"] = global_basis * Vector3(-0.75, 0.1, -0.65)


func _in_sicht(weite: float) -> bool:
	return Spiel.fistus != null and abstand(Spiel.fistus) < weite


## Sie dreht sich immer mit, wenn er nah genug zum Filmen ist.
func _alltag(delta: float) -> void:
	if handy and handy.gehalten and _in_sicht(Werte.zahl("figuren", "vivi.filmt")) and (platz.is_empty() or abstand_zu(platz.ort) < 0.5):
		stehe()
		schaue_zu(Spiel.fistus.global_position, delta)
		return
	super(delta)


## Unter 6 m und mit dem Blick ins Ringlicht wird das Bild alle paar Sekunden weiß.
func _blende(delta: float) -> void:
	_blendet_in -= delta
	var dauer := Werte.zahl("figuren", "vivi.blendet_dauer")
	if _blendet_in <= 0.0 and blendet_gerade():
		_blendet_in = Werte.zahl("figuren", "vivi.blendet_alle")
	var seit := Werte.zahl("figuren", "vivi.blendet_alle") - _blendet_in
	var an := seit < dauer and _blendet_in > 0.0 and not liegt and handy.gehalten and Spiel.szene == null
	var staerke := Werte.zahl("figuren", "vivi.blendet_weiss")
	_weiss.color.a = staerke * clampf(minf(seit / 0.08, (dauer - seit) / 0.25), 0.0, 1.0) if an else 0.0


func blendet_gerade() -> bool:
	var f := Spiel.fistus
	if f == null or liegt or not handy.gehalten or Spiel.szene != null or not _in_sicht(Werte.zahl("figuren", "vivi.blendet")):
		return false
	return rad_to_deg(f.blick().angle_to(kopf() + Vector3.DOWN * 0.3 - f.augen())) < Werte.zahl("figuren", "vivi.blendet_winkel") and freie_bahn(f)


## Wie weiß das Bild gerade ist, 0 bis 1
func weiss() -> float:
	return _weiss.color.a


func _bei_schandtat(art_: String, ort: Vector3, _opfer: Node) -> void:
	if handy == null or art_ == "handy" or Kaempfer.weit(handy.global_position, ort) > Werte.zahl("figuren", "vivi.filmt"):
		return
	handy.zaehle(Werte.zahl("figuren", "vivi.zuschauer_tat"))
	if _satzpause <= 0.0 and not Ton.redet(self) and Schandtaten.ist_art(art_):
		_satzpause = 2.5
		_redepause = Spiel.zufall.randf_range(redet_von, redet_bis)
		sagt(Texte.zufall("vivi.filmt"))


## Schlag, Wurf oder E: Das Handy fliegt weg, und die Zahlen steigen.
func verliere_handy(richtung: Vector3) -> void:
	if handy == null or not handy.gehalten:
		return
	handy.fliege(Spiel.zone, richtung)
	handy.zaehle(1.0)
	_satzpause = 3.0
	sagt(Texte.text("vivi.handy"))
	Ereignisse.schandtat.emit("handy", global_position, self)


func hinweis(f: Node3D) -> String:
	if liegt:
		return super(f)
	return Texte.text("wort.reissen") if handy and handy.gehalten and not (fliegt or gepackt) else ""


func benutze(f: Node3D) -> void:
	if liegt:
		super(f)
	elif handy and handy.gehalten:
		f.haende.greife(Werte.zahl("welt", "klauen.reissen"), func() -> void:
			if not liegt:
				verliere_handy((global_position - f.global_position).normalized()))


func _bei_treffer(t: Treffer) -> void:
	if t.taeter == Spiel.fistus:
		verliere_handy(t.richtung)


## Ob geschlagen, beleidigt oder nass: Hauptsache, es gibt Klicks.
func _reagiere(_spricht := true, _heult := false) -> void:
	if not liegt and _satzpause <= 0.0:
		_satzpause = 2.5
		sagt(Texte.zufall("vivi.filmt"))


func _bei_fall(t: Treffer) -> void:
	verliere_handy(t.richtung)
	super(t)
	_weiss.color.a = 0.0
	sagt(Texte.text("vivi.boden"))


## Auch am Boden kommentiert sie weiter.
func _liege(delta: float) -> void:
	super(delta)
	_redepause -= delta
	if _redepause <= 0.0 and Spiel.fistus and abstand(Spiel.fistus) < hoerweite:
		_redepause = Spiel.zufall.randf_range(redet_von, redet_bis)
		sagt(Texte.zufall("vivi.filmt" if Spiel.zufall.randf() < 0.6 else "vivi.boden"))
