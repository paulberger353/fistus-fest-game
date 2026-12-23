class_name Messerszene
extends Zwischenszene
## Fistus greift fünfmal in die Hosentasche und verliebt sich. Einfache Fassung: Gesicht, Messer, Texte.

const SCHNITTE := [0.0, 2.0, 4.5, 7.83, 11.17, 15.33]

var griffe := 0
var _seit := 0.0
var _refrain := -1.0
var _kamera: Camera3D
var _buehne: SubViewport
var _figur: Figur
var _messer: Node3D
var _teil: MeshInstance3D
var _hinweis_griff: Label
var _schrift: Label
var _satz: Label
var _schnitt := -1
var _hintergrund: ColorRect


func _init() -> void:
	super()
	kennung = "messer"


func _spiele() -> void:
	Ton.musik("suche")
	Ereignisse.einblendung.emit("")
	_hintergrund = ColorRect.new()
	_hintergrund.set_anchors_preset(Control.PRESET_FULL_RECT)
	_hintergrund.color = Color("#1a0f22")
	flaeche.add_child(_hintergrund)
	flaeche.move_child(_hintergrund, 0)
	var halter := SubViewportContainer.new()
	halter.set_anchors_preset(Control.PRESET_FULL_RECT)
	halter.stretch = true
	flaeche.add_child(halter)
	flaeche.move_child(halter, 1)
	_buehne = SubViewport.new()
	_buehne.own_world_3d = true
	_buehne.transparent_bg = true
	halter.add_child(_buehne)
	_figur = Figur.spielfigur("fistus")
	_figur.process_mode = Node.PROCESS_MODE_ALWAYS
	_buehne.add_child(_figur)
	Flecken.bereite(_figur)
	Aussehen.wende_an(_figur)
	Aussehen.joint(_figur, true)
	_figur.halte("stehen")
	var licht := SpotLight3D.new()
	licht.position = Vector3(0.8, 3.2, -2.0)
	licht.light_energy = 6.0
	licht.spot_angle = 40.0
	licht.spot_range = 8.0
	licht.light_color = Color("#ffd9a8")
	licht.name = "Licht"
	_buehne.add_child(licht)
	licht.look_at_from_position(licht.position, Vector3(0, 1.2, 0))
	_messer = Sache.hole_netz("messer")
	_messer.visible = false
	_buehne.add_child(_messer)
	_teil = Bau.klotz(Vector3.ZERO, Vector3(0.1, 0.07, 0.02), Color("#e8dcc0"))
	_teil.visible = false
	_buehne.add_child(_teil)
	_kamera = Camera3D.new()
	_buehne.add_child(_kamera)
	_kamera.current = true
	_stelle(Vector3(0, 1.35, -2.4), Vector3(0, 1.2, 0), 45.0)
	_hinweis_griff = Flaechen.text(Texte.text("szene.tasche"), 34)
	Flaechen.setze(_hinweis_griff, Flaechen.Anker.UNTEN_MITTE, 460, 860, 1000, 60)
	_hinweis_griff.visible = false
	flaeche.add_child(_hinweis_griff)
	_satz = Flaechen.text("", 44)
	Flaechen.setze(_satz, Flaechen.Anker.MITTE, 260, 180, 1400, 80)
	flaeche.add_child(_satz)
	_schrift = Flaechen.text(Texte.text("messer.refrain"), 64, "schwung", Color("#f7a6c8"))
	Flaechen.setze(_schrift, Flaechen.Anker.UNTEN_MITTE, 160, 840, 1600, 100)
	_schrift.visible = false
	flaeche.add_child(_schrift)


func _stelle(von: Vector3, nach: Vector3, winkel: float) -> void:
	_kamera.look_at_from_position(von, nach)
	_kamera.fov = winkel


func _schritt(delta: float) -> void:
	_seit += delta
	if _refrain >= 0.0:
		_verliebe(delta)
		return
	if zeit < 1.5:
		return
	_hinweis_griff.visible = zeit >= 2.0 and griffe < 5
	_teil.visible = griffe > 0 and griffe < 5 and _seit < 1.1
	_teil.position = _figur.handort("Right") + Vector3(0, 0.1, -0.05)
	var mindestens := Werte.zahl("szenen", "messer.griff")
	if zeit >= 3.0 and (_seit >= mindestens or griffe == 0) and (Input.is_action_just_pressed("benutzen") or _seit >= Werte.zahl("szenen", "messer.griff_von_selbst")):
		_greife()


func _greife() -> void:
	griffe += 1
	_seit = 0.0
	Ton.spiele("taschengriff")
	if griffe < 5:
		Ton.spiele("griff_ton")
		_figur.spiele("aufheben", 1.0, "arme")
		_teil.material_override = Bau.farbe([Color("#e8dcc0"), Color("#d8e0d0"), Color("#e0a0b0"), Color("#8a5a30")][griffe - 1])
		_stelle(Vector3(0, 1.4, -2.4 + griffe * 0.18), Vector3(0, 1.25, 0), 45.0)
		return
	_refrain = 0.0
	_hinweis_griff.visible = false
	_teil.visible = false
	Ton.musik("")
	Ton.spiele("trommelwirbel_hall")
	(_buehne.get_node("Licht") as Light3D).light_color = Color("#f7a6c8")


## Gesicht, Messer, Gesicht, Messer, Augen. Die Schnitte liegen auf den Schlägen des Refrains.
func _verliebe(delta: float) -> void:
	_refrain += delta
	var n := 0
	while n + 1 < SCHNITTE.size() and _refrain >= SCHNITTE[n + 1]:
		n += 1
	if n >= SCHNITTE.size() - 1:
		ende()
		return
	var kopf := Vector3(0, 1.62, -0.05)
	if n != _schnitt:
		_schnitt = n
		_satz.text = ["", "", Texte.text("messer.gesicht"), Texte.text("messer.klinge"), Texte.text("messer.augen")][n]
		if not _satz.text.is_empty():
			Ton.stimme(null, "brabbeln")
		if n == 1:
			Ton.musik("refrain")
		_hintergrund.color = Color("#5a2440") if n > 0 else Color("#1a0f22")
		_messer.visible = n in [1, 3]
		_figur.visible = not _messer.visible
		if _messer.visible:
			Ton.spiele("glitzern")
	var t: float = _refrain - SCHNITTE[n]
	match n:
		0: _stelle(kopf + Vector3(0, 0, -1.4), kopf, lerpf(45.0, 30.0, minf(t * 2.0, 1.0)))
		2: _stelle(kopf + Vector3(0.1, 0, -1.2), kopf, lerpf(45.0, 28.0, t / 3.33))
		4: _stelle(kopf + Vector3(0, 0.04, -1.2), kopf + Vector3.UP * 0.04, lerpf(28.0, 14.0, t / 4.16))
		_:
			_messer.position = Vector3(0, 1.0, 0)
			_messer.rotation = Vector3(0.5, _refrain * 0.8, 0.9)
			_stelle(Vector3(0, 1.1, -0.55), Vector3(0, 1.1, 0), 50.0 - t * 2.0)
	_schrift.visible = _refrain >= 6.0 and _refrain <= 13.0


func _ergebnis() -> void:
	Spiel.stand.dauerhaft.messer = true
	Ton.spiele("plattenkratzer")
	if Spiel.fistus:
		Spiel.fistus.schutz_zeit = Werte.zahl("szenen", "messer.schutz")
	Ereignisse.einblendung.emit(Texte.text("szene.zustechen"))
	if Spiel.laeuft():
		Spiel.zone.krawatte.sage(Texte.zufall("krawatte.eifersucht"), 0, true)
		Spiel.zone.nach_messerszene()


func naechstes_ziel() -> Dictionary:
	if griffe < 5 and zeit > 3.0:
		return {"name": "Griff in die Tasche %d" % griffe, "taste": "benutzen"}
	return {}
