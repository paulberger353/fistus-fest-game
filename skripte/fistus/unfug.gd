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
var _teilchen: CPUParticles3D
var _beleidigen_pause := 0.0
var _wie_oft := {}


func _ready() -> void:
	_teilchen = CPUParticles3D.new()
	var k := SphereMesh.new()
	k.radius = 0.02
	k.height = 0.04
	k.radial_segments = 5
	k.rings = 3
	var s := StandardMaterial3D.new()
	s.albedo_color = Color("#f0d84a")
	k.material = s
	_teilchen.mesh = k
	_teilchen.amount = 60
	_teilchen.lifetime = 0.6
	_teilchen.direction = Vector3(0, 0.25, -1)
	_teilchen.spread = 2.0
	_teilchen.initial_velocity_min = 4.0
	_teilchen.initial_velocity_max = 4.4
	_teilchen.position = Vector3(0, 0.85, -0.25)
	_teilchen.emitting = false
	fistus.add_child(_teilchen)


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
	_teilchen.emitting = true
	Ton.spiele("pinkeln_boden", fistus.global_position, "koerper")
	if Spiel.zufall.randf() < 0.6:
		fistus.sagt(Texte.zufall("fistus.pinkeln"))


func _strahle(delta: float) -> void:
	_zeit += delta
	var voll := Spiel.koerper.pinkle(delta)
	if not voll:
		_leer_rest -= delta
	if fistus.handlung.get("name", "") != "pinkeln" or not Input.is_action_pressed("pinkeln") or (not voll and _leer_rest <= 0.0):
		_ende()
		return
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
	for z: Zerstoerbar in get_tree().get_nodes_in_group("zerstoerbar"):
		if z.anpinkelbar and _trifft(z.global_position, weite + 0.8, 40.0):
			z.pinkel_an(delta)
	for n: Node3D in get_tree().get_nodes_in_group("klo"):
		if _trifft(n.global_position, weite):
			_im_klo += delta
			break
	_pfuetze += delta
	if _pfuetze >= 1.0:
		_pfuetze = 0.0
		if _im_klo < _zeit * 0.5:
			var ort := fistus.global_position + fistus.vorn() * 1.5
			Spiel.zone.add_child(Pfuetze.neu(ort))


func _trifft(ort: Vector3, weite: float, winkel := 22.0) -> bool:
	var weg := ort - fistus.global_position
	weg.y = 0
	return weg.length() <= weite and rad_to_deg(fistus.vorn().angle_to(weg)) < winkel


func _ende() -> void:
	strahlt = false
	_teilchen.emitting = false
	_strahl_pause = Werte.zahl("fistus", "drang.strahl_pause")
	if fistus.handlung.get("name", "") == "pinkeln":
		fistus.handlung = {}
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


func beleidige() -> void:
	var z := ansprechbar(Werte.zahl("welt", "beleidigen.reichweite"))
	if z and _wie_oft.get(z, 0) >= int(Werte.zahl("welt", "beleidigen.hoechstens")):
		z = null
	if z:
		_wie_oft[z] = _wie_oft.get(z, 0) + 1
	fistus.sagt(Texte.zufall(passende(z)))
	fistus.figur.spiele("reden" if Bewegungen.gibt_es("reden") else "plaudern", Werte.zahl("welt", "beleidigen.dauer"), "arme")
	_beleidigen_pause = Werte.zahl("welt", "beleidigen.dauer") + Werte.zahl("welt", "beleidigen.pause")
	fistus.beginne("beleidigen", Werte.zahl("welt", "beleidigen.dauer"), 1.0, func() -> void:
		if z == null or not is_instance_valid(z) or z.liegt:
			return
		Ereignisse.schandtat.emit("beleidigen", z.global_position, z)
		z.beleidigt(), 0.8)


## Gruppe nach dem, was man sieht
func passende(z: Kaempfer) -> String:
	var gruppen := ["beleidigung.jeder", "beleidigung.jeder", "beleidigung.outfit"]
	if z:
		if z.abstand(fistus) < 1.5:
			gruppen.append("beleidigung.mund")
		if z.sache and z.sache.substanz() in ["radler", "alkoholfrei", "hugo"]:
			gruppen.append("beleidigung.bier")
		if z.has_meta("tanzt"):
			gruppen.append("beleidigung.tanz")
		if z.stimme == "ingo" or Spiel.stand.zone == 2:
			gruppen.append("beleidigung.musik")
	return gruppen[Spiel.zufall.randi() % gruppen.size()]
