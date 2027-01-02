class_name Unfug
extends Node
## Pinkeln und Beleidigen.

var fistus: Fistus
var strahlt := false

var _leer_rest := 0.0
var _strahl_pause := 0.0
var _zeit := 0.0
var _im_klo := 0.0
var _figur_getroffen := false
var _auf_figur := {}
var _figur_pause := {}
var _pfuetze := 0.0
var _klang_rest := 0.0
var strahl: Strahl
var _beleidigen_pause := 0.0


func _ready() -> void:
	strahl = Strahl.new()
	fistus.add_child(strahl)


func _physics_process(delta: float) -> void:
	_strahl_pause = maxf(_strahl_pause - delta, 0.0)
	_beleidigen_pause = maxf(_beleidigen_pause - delta, 0.0)
	for k: Variant in _figur_pause.keys():
		_figur_pause[k] -= delta
		if _figur_pause[k] <= 0.0:
			_figur_pause.erase(k)
	if strahlt:
		_strahle(delta)
		return
	if Spiel.szene != null or not fistus.ist_frei():
		return
	if Input.is_action_pressed("pinkeln") and not fistus.in_pruefung and fistus.angriffe.gepackter == null and (Spiel.koerper.drang > 1.0 or _strahl_pause <= 0.0):
		_beginne_strahl()
	elif Input.is_action_just_pressed("beleidigen") and _beleidigen_pause <= 0.0:
		beleidige()


# --- Pinkeln --------------------------------------------------------------

func _beginne_strahl() -> void:
	strahlt = true
	_zeit = 0.0
	_im_klo = 0.0
	_pfuetze = 0.0
	_figur_getroffen = false
	_auf_figur.clear()
	_leer_rest = Werte.zahl("fistus", "drang.strahl_leer") if Spiel.koerper.drang <= 1.0 else 0.0
	Spiel.koerper.beginne_pinkeln()
	fistus.beginne("pinkeln", 999.0, 1.0, func() -> void: pass, 0.4)
	_klang_rest = 0.0
	if Spiel.zufall.randf() < 0.6:
		fistus.sagt(Texte.zufall("fistus.pinkeln"))
	else:
		Ton.stimme(fistus, "seufzen")


func _strahle(delta: float) -> void:
	_zeit += delta
	var voll := Spiel.koerper.pinkle(delta)
	if not voll:
		_leer_rest -= delta
	if fistus.handlung.get("name", "") != "pinkeln" or not Input.is_action_pressed("pinkeln") or (not voll and _leer_rest <= 0.0):
		_ende()
		return
	# Wohin er schaut, dahin geht der Bogen
	var hoch := clampf(fistus.neigung + deg_to_rad(28.0), deg_to_rad(-55.0), deg_to_rad(38.0))
	var hose := fistus.global_transform * Vector3(0.0, 0.90, -0.17)
	strahl.ziele(hose, fistus.global_basis * Basis(Vector3.RIGHT, hoch) * Vector3.FORWARD, clampf(Spiel.koerper.drang / 25.0, 0.35, 1.0), delta)
	var weite := Werte.zahl("fistus", "drang.strahl_weite")
	for k: Kaempfer in get_tree().get_nodes_in_group("figuren"):
		if _trifft(k.global_position, weite) and not _figur_pause.has(k):
			_auf_figur[k] = _auf_figur.get(k, 0.0) + delta
			if _auf_figur[k] >= Werte.zahl("fistus", "drang.treffen"):
				_figur_getroffen = true
				_figur_pause[k] = Werte.zahl("fistus", "drang.figur_pause")
				_auf_figur.erase(k)
				Ereignisse.schandtat.emit("anpinkeln", k.global_position, k)
				Ton.spiele("pinkeln_figur", k.global_position, "koerper")
				k.angepinkelt()
	for e: Einstecker in get_tree().get_nodes_in_group("einstecker"):
		# Schlafende Kämpfer waren oben schon dran
		if not (e.liegt or e.wer is Kaempfer) and _trifft(e.global_position, weite) and absf(e.global_position.y - fistus.global_position.y) < 1.5 and not _figur_pause.has(e):
			_auf_figur[e] = _auf_figur.get(e, 0.0) + delta
			if _auf_figur[e] >= Werte.zahl("fistus", "drang.treffen"):
				_figur_getroffen = true
				_figur_pause[e] = Werte.zahl("fistus", "drang.figur_pause")
				_auf_figur.erase(e)
				Ereignisse.schandtat.emit("anpinkeln", e.global_position, e)
				Ton.spiele("pinkeln_figur", e.global_position, "koerper")
				e.angepinkelt()
	for z: Zerstoerbar in get_tree().get_nodes_in_group("zerstoerbar"):
		if z.anpinkelbar and _trifft(z.global_position, weite + 0.8, 40.0):
			z.pinkel_an(delta)
	for n: Node3D in get_tree().get_nodes_in_group("klo"):
		if _trifft(n.global_position, weite):
			_im_klo += delta
			break
	for b: Brennbar in get_tree().get_nodes_in_group("brennbar"):
		if b.feuer and _trifft(b.feuer.global_position, weite + 0.4, 30.0):
			b.begiesse(delta)
	_klang_rest -= delta
	if _klang_rest <= 0.0:
		_klang_rest = 2.0
		Ton.spiele(_klang(), fistus.global_position, "koerper")
	_pfuetze += delta
	if _pfuetze >= 1.0:
		_pfuetze = 0.0
		if _im_klo < _zeit * 0.5:
			var ort := strahl.ort if strahl.ort != Vector3.INF and strahl.liegt_flach else fistus.global_position + fistus.vorn() * 1.5
			Spiel.zone.add_child(Pfuetze.neu(ort))


## Es plätschert je nachdem, worauf er zielt
func _klang() -> String:
	if _im_klo > _zeit * 0.5:
		return "pinkeln_wasser"
	for k: Kaempfer in get_tree().get_nodes_in_group("figuren"):
		if _trifft(k.global_position, Werte.zahl("fistus", "drang.strahl_weite")):
			return "pinkeln_figur"
	for z: Zerstoerbar in get_tree().get_nodes_in_group("zerstoerbar"):
		if z.klang in ["muelleimer_kippt", "metall_kippt"] and _trifft(z.global_position, Werte.zahl("fistus", "drang.strahl_weite")):
			return "pinkeln_metall"
	return "pinkeln_boden"


func _trifft(ort: Vector3, weite: float, winkel := 22.0) -> bool:
	var weg := ort - fistus.global_position
	weg.y = 0
	return weg.length() <= weite and rad_to_deg(fistus.vorn().angle_to(weg)) < winkel


## Strahlt er schon länger als einen Spritzer und nicht ins Klo?
func daneben() -> bool:
	return _zeit > 0.6 and _im_klo < _zeit * 0.5


func _ende() -> void:
	strahlt = false
	strahl.aus()
	_strahl_pause = Werte.zahl("fistus", "drang.strahl_pause")
	if fistus.handlung.get("name", "") == "pinkeln":
		# Abschütteln gehört dazu
		fistus.beginne("abschuetteln", 0.45, 1.0, func() -> void: pass, 0.7)
	if _im_klo > _zeit * 0.5:
		Ereignisse.schandtat.emit("klo", fistus.global_position, null)
	elif not _figur_getroffen:
		Ereignisse.schandtat.emit("pinkeln", fistus.global_position, null)


# --- Beleidigen -----------------------------------------------------------

## Die nächste Figur in Blickrichtung
func ansprechbar(weite: float) -> Kaempfer:
	var bester: Kaempfer = null
	for k: Kaempfer in get_tree().get_nodes_in_group("figuren"):
		var weg := k.global_position - fistus.global_position
		weg.y = 0
		if k.liegt or weg.length() > weite or rad_to_deg(fistus.vorn().angle_to(weg)) > 30.0:
			continue
		if bester == null or weg.length() < bester.abstand(fistus):
			bester = k
	return bester


## Feste Figuren wie Winge, der Musiker oder die Fahrer kämpfen nicht, eine Beleidigung hören sie trotzdem.
func _feste_figur(weite: float) -> Node3D:
	var beste: Node3D = null
	for s: Node3D in get_tree().get_nodes_in_group("beschimpfbar"):
		var weg := s.global_position - fistus.global_position
		if absf(weg.y) > 2.5:
			continue
		weg.y = 0
		if weg.length() < weite and rad_to_deg(fistus.vorn().angle_to(weg)) < 30.0:
			weite = weg.length()
			beste = s
	return beste


func beleidige() -> void:
	var z: Node3D = ansprechbar(Werte.zahl("welt", "beleidigen.reichweite"))
	var fest := _feste_figur(z.abstand(fistus) if z else Werte.zahl("welt", "beleidigen.reichweite"))
	if fest:
		z = fest
	if fistus.anquatschen.beschimpft_pappe(Werte.zahl("welt", "beleidigen.reichweite")) or z and fistus.anquatschen.versuch(z, "beleidigen") == 0:
		z = null
	fistus.ich.neue_beleidigung()
	fistus.sagt(fistus.anquatschen.beleidigung(z))
	fistus.figur.spiele("beleidigen", Werte.zahl("welt", "beleidigen.dauer"), "oben")
	_beleidigen_pause = Werte.zahl("welt", "beleidigen.dauer") + Werte.zahl("welt", "beleidigen.pause")
	var wen: WeakRef = weakref(z)
	fistus.beginne("beleidigen", Werte.zahl("welt", "beleidigen.dauer"), 1.0, func() -> void:
		var er: Node3D = wen.get_ref()
		if er == null or er is Kaempfer and er.liegt:
			return
		Ereignisse.schandtat.emit("beleidigen", er.global_position, er)
		er.beleidigt(), 0.8)
