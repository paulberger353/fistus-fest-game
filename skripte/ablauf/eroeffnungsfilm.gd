class_name Eroeffnungsfilm
extends Filmbild
## Bilder der Eröffnung: über die Menge zum Pult, Detlef am Mikrofon, alle lachen, Albrecht trägt Fistus hinaus,
## Container, Blick durch den Spalt. Die Szene gibt die Zeit vor, siehe stelle().

## Beginn der Einstellungen in Sekunden
const SCHNITTE := [0.0, 4.0, 11.0, 13.2, 15.0, 20.0, 24.0]
## Der Hinterhof liegt neben dem Saal in derselben Welt
const HOF := Vector3(60, 0, 0)
const WURF := 20.9
const LANDET := 21.6
const DECKEL := 22.9

var zeit := 0.0
var einstellung := -1

var _saal_teile: Node3D
var _hof: Node3D
var _menge: Menge
var _gasse: Array[Menge] = []
var _detlef: Figur
var _fistus: Figur
var _nah: Filmfistus
var _albrecht: Figur
var _getragen: Figur
var _lacher: Array[Figur] = []
var _muellkasten: Node3D
var _arme: Array[Klebearm] = []
## Von vorn auf Fistus' Hemd, und das Licht nur für den Blick über seine Schulter
var _vorn: Array[SpotLight3D] = []
var _schulter: OmniLight3D


static func neu_film() -> Eroeffnungsfilm:
	var f := Eroeffnungsfilm.new()
	f.art = "eroeffnung"
	f.name = "Eroeffnungsfilm"
	f.stretch = true
	f.set_anchors_preset(Control.PRESET_FULL_RECT)
	f.mouse_filter = Control.MOUSE_FILTER_IGNORE
	f.process_mode = Node.PROCESS_MODE_ALWAYS
	return f


func _eroeffnung() -> void:
	var alles := _welt
	_saal_teile = Node3D.new()
	alles.add_child(_saal_teile)
	_welt = _saal_teile
	_saal()
	_menge = _saal_teile.get_children().filter(func(n: Node) -> bool: return n is Menge)[0]
	_baue_saal()
	_welt = alles
	_hof = Node3D.new()
	_hof.position = HOF
	alles.add_child(_hof)
	_welt = _hof
	_baue_hof()
	_welt = alles
	_albrecht = _figur("chef", Vector3.ZERO, 0.0, "stehen")
	_albrecht.scale = Vector3.ONE * 1.17
	_getragen = _figur("fistus", Vector3.ZERO, 0.0, "getragen_werden")
	var a := Klebearm.new()
	_albrecht.skelett.add_child(a)
	_arme.append(a)
	stelle(0.0)


func _baue_saal() -> void:
	var name_ := Label3D.new()
	name_.text = Texte.text("szene.detlefs_fest")
	name_.font = Flaechen.schrift("titel")
	name_.font_size = 200
	name_.pixel_size = 0.0062
	name_.outline_size = 0
	name_.modulate = Color("#ff4fb4") * 1.7
	name_.position = Vector3(0.7, 3.85, -3.95)
	_welt.add_child(name_)
	Kulisse.haenge_an(_welt, Kulisse.hole("film_saal", 27, func(k: Kulisse) -> void:
		# Seitenwände, hintere Wand und Träger, damit der Raum hinter der Menge weitergeht
		for s: float in [-1.0, 1.0]:
			k.stelle(Vector3(s * 9.0, -1, 5.0), 90.0 if s < 0 else -90.0)
			k.quader(Vector3.ZERO, Vector3(20, 6, 0.2), Color("#3a2028"))
			k.stelle(Vector3(s * 8.85, -1, 5.0), 90.0 if s < 0 else -90.0)
			k.mauer(Vector2(-9, 0), Vector2(9, 5.5), Color("#6a3634"))
		k.stelle(Vector3.ZERO)
		k.quader(Vector3(0, -1, 13.2), Vector3(18, 6, 0.2), Color("#2c1a24"))
		for z: float in [3.0, 6.0, 9.0]:
			k.traverse(Vector3(-8.5, 4.6, z), Vector3(8.5, 4.6, z), 0.3)
			k.lichterkette(Vector3(-8.5, 4.2, z + 0.4), Vector3(8.5, 4.2, z + 0.4), 0.5, [Color("#ffd890"), Color("#ff7ac0"), Color("#7ad0ff")])))
	_detlef = _figur("detlef", Vector3(1.0, 0, -2.6), PI, "arme_verschraenkt")
	_netz("mikrofonstaender", Vector3(1.45, 0, 0.05), 20)
	_fistus = _figur("fistus", Vector3.ZERO, 0.0, "stehen")
	var arm := Klebearm.new()
	_fistus.skelett.add_child(arm)
	_arme.append(arm)
	_nah = Filmfistus.neu(1, [])
	_nah.position = Vector3(-0.3, 0, -0.35)
	_welt.add_child(_nah)
	# Vorderste Reihe mit Skelett, sie zeigt mit dem Finger
	for i in 9:
		var modell := "gast_%02d" % [2, 4, 7, 10, 11, 13, 14, 18, 20][i]
		var ort := Vector3(-3.4 + i * 0.82, -1, 1.75 + 0.35 * (i % 2))
		var weg := Vector3(-0.3, 0, -0.35) - ort
		var f := _figur(modell, ort, atan2(-weg.x, -weg.z), "auslachen")
		f.scale = Vector3.ONE * float(Gast.MODELLE[modell][0]) / 1.8
		_lacher.append(f)
	for s: float in [-1.0, 1.0]:
		var m := Menge.neu(26, [Rect2(-5.4 if s < 0 else 1.15, 0.5, 4.25, 9.5)] as Array[Rect2], Vector3(0, 0, 5), _gasse[0] if not _gasse.is_empty() else null)
		m.position.y = -1.0
		_welt.add_child(m)
		_gasse.append(m)
	# Schräg von der Seite und schwach genug, dass das weiße Hemd seine Falten behält
	_strahl(Vector3(2.4, 4.0, 2.2), Vector3(0.1, 1.0, -1.2), Color("#ffd8a4"), 2.6, 24.0, true)
	_strahl(Vector3(3.2, 4.2, 2.8), Vector3(1.0, 1.2, -0.5), Color("#ffe0b0"), 4.2, 17.0, true)
	_strahl(Vector3(-2.6, 4.0, 1.8), Vector3(-0.3, 1.2, -0.4), Color("#8ac8ff"), 1.4, 18.0)
	for n: Node in _welt.get_children():
		if n is SpotLight3D:
			_vorn.append(n)
	_lampe(Vector3(0.7, 2.5, -1.9), Color("#ffd0a8"), 1.1, 3.2)
	_schulter = _welt.get_child(-1)
	_strahl(Vector3(0, 4.4, 8.5), Vector3(0, -0.4, 4.5), Color("#ffb890"), 9.0, 34.0)


func _baue_hof() -> void:
	Kulisse.haenge_an(_welt, Kulisse.hole("film_hof", 22, _hofkulisse))
	Kulisse.haenge_an(_welt, Kulisse.hole("film_hof_vorn", 28, func(k: Kulisse) -> void:
		# Was man aus dem Container sieht: Hallenwand mit offener Tür, Kisten, Regenrohr
		k.dielen(Rect2(-12, 5.9, 24, 3), 0.0, Color("#33313c"), 1.4, 1.7)
		k.stelle(Vector3(0, 0, 7.6), 180)
		k.mauer(Vector2(-12, 0), Vector2(-0.75, 4.6), Color("#7a4238"))
		k.mauer(Vector2(0.75, 0), Vector2(12, 4.6), Color("#7a4238"))
		k.mauer(Vector2(-0.75, 2.3), Vector2(0.75, 4.6), Color("#7a4238"))
		k.stelle(Vector3.ZERO)
		k.quader(Vector3(0, 0, 7.75), Vector3(26, 5, 0.1), Color("#2a1c26"))
		k.stoff = "hell"
		k.quader(Vector3(0, 0, 7.68), Vector3(1.45, 2.3, 0.02), Color("#c8587a"))
		k.stoff = "matt"
		for s: float in [-1.0, 1.0]:
			k.quader(Vector3(s * 0.8, 0, 7.5), Vector3(0.12, 2.4, 0.14), Color("#4a3a34"))
			k.rohr(Vector3(s * 3.6, 0, 7.45), Vector3(s * 3.6, 4.6, 7.45), 0.06, Color("#6a7078"), 7)
		k.quader(Vector3(0, 2.35, 7.5), Vector3(1.72, 0.12, 0.14), Color("#4a3a34"))
		for i in 3:
			k.quader(Vector3(2.4, i * 0.32, 6.8), Vector3(0.5, 0.31, 0.38), [Color("#b8402e"), Color("#2f6fb0"), Color("#c89a30")][i], 0.01)
		k.scheinwerfer(Vector3(0, 3.2, 7.3), Vector3(0, 0, 5.5), Color("#ffc070"), 0.8)))
	_muellkasten = Strassenmoebel.container()
	_teil(_muellkasten, Vector3(0, 0, -0.9))
	_netz("muellsack", Vector3(1.9, 0, -1.3), 30, 1.2)
	_netz("muellsack", Vector3(2.5, 0, -0.9), 130, 1.0)
	_netz("offener_karton", Vector3(-2.3, 0, -1.4), 20)
	_deckel = Node3D.new()
	_deckel.position = Vector3(0, 1.22, -1.62)
	_welt.add_child(_deckel)
	Kulisse.haenge_an(_deckel, Kulisse.hole("film_containerdeckel", 26, func(k: Kulisse) -> void:
		k.quader(Vector3(0, 0, 0.76), Vector3(2.46, 0.3, 1.54), Color("#35624a"), 0.05)
		for x: float in [-0.8, 0.0, 0.8]:
			k.quader(Vector3(x, 0.29, 0.76), Vector3(0.1, 0.04, 1.4), Color("#3f7550"), 0.01)
		k.rohr(Vector3(-0.5, 0.1, 1.56), Vector3(0.5, 0.1, 1.56), 0.025, Color("#8a8f88"), 6)), true)
	_strahl(Vector3(2.6, 4.6, 2.8) + HOF, Vector3(0, 0.9, -0.9) + HOF, Color("#ffc070"), 20.0, 32.0, true)
	_lampe(Vector3(-3.4, 2.6, 0.6), Color("#ff4fb4"), 3.0, 6.0)
	_lampe(Vector3(0, 2.0, 6.2), Color("#ff8aa0"), 2.4, 5.0)
	_strahl(Vector3(0, 3.2, 7.0) + HOF, Vector3(0, 0, 4.6) + HOF, Color("#ffc070"), 9.0, 38.0)


static func _hofkulisse(k: Kulisse) -> void:
	k.dielen(Rect2(-7, -3, 14, 9), 0.0, Color("#33313c"), 1.4, 1.7)
	k.quader(Vector3(0, 0, -2.35), Vector3(14, 6, 0.2), Color("#3a2a34"))
	k.stelle(Vector3(0, 0, -2.24))
	k.mauer(Vector2(-6, 0), Vector2(6, 4.6), Color("#7a4238"))
	k.stelle(Vector3(0, 0, -2.18))
	k.plakat(Vector2(-2.6, 1.8), Vector2(0.8, 1.15), Color("#d8b03a"), Color("#a02848"), 1, 5)
	k.plakat(Vector2(2.7, 1.7), Vector2(0.75, 1.0), Color("#2f8a94"), Color("#f0c040"), 2, -7)
	k.stelle(Vector3.ZERO)
	k.muell(Rect2(-4, -1.6, 8, 6), 130, 0.006)
	k.lache(Vector3(1.6, 0.012, 1.5), 0.9, Color("#1c2038"), 11)
	for f: Array in [[-2.1, -1.0, 0.33], [-1.75, 0.4, 0.3], [2.0, -0.4, 0.31]]:
		k.flasche(Vector3(f[0], 0, f[1]), f[2], 0.042, Color("#3a6a34"), Color("#e0d4b0"), 8)


## Welche Einstellung zu dieser Sekunde gehört
static func schnitt_bei(t: float) -> int:
	var n := 0
	for i in SCHNITTE.size():
		if t >= SCHNITTE[i]:
			n = i
	return n


func stelle(t: float) -> void:
	zeit = t


func _bewege(delta: float) -> void:
	if _albrecht == null:
		return
	_uhr += delta
	var n := schnitt_bei(zeit)
	if n != einstellung:
		einstellung = n
		_schneide(n)
	var seit: float = zeit - SCHNITTE[n]
	match n:
		0: _zum_pult(seit)
		1: _ansage(seit)
		2: _menge_lacht(seit)
		3: _gesicht(seit, delta)
		4: _durch_die_menge(seit)
		5: _wurf(delta)
		6: _spalt(seit)
	for f in _figuren:
		if f.visible and f.is_visible_in_tree():
			f.laufe(1.15 if f == _albrecht and _geht() else 0.0)


func _geht() -> bool:
	return einstellung == 4 or einstellung == 6 and zeit > SCHNITTE[6] + 0.3


## Was in welcher Einstellung zu sehen ist
func _schneide(n: int) -> void:
	_saal_teile.visible = n < 5
	_hof.visible = n >= 5
	# Beim Blick in sein Gesicht liegt der Saal hinter der Kamera und kostet nur
	_menge.visible = n < 3
	for m in _gasse:
		m.visible = n == 4
	for f in _lacher:
		f.visible = n == 2
	_nah.visible = n == 3
	_fistus.visible = n < 3
	_albrecht.visible = n >= 4
	_getragen.visible = n == 4 or n == 5
	_detlef.visible = n < 3
	_schulter.visible = n == 2
	_vorn[1].visible = n != 3
	for l in _vorn:
		l.shadow_enabled = n < 3 and l != _vorn[2]
	_arme[0].kraft["Right"] = 1.0 if n == 4 else 0.0
	_arme[0].kraft["Left"] = 0.0
	match n:
		0:
			_menge.nimm_haltung("")
			_menge.huepfe(7.0, 0.09)
			# Bauch auf der Pultkante, Kopf bei den Plattenspielern, die Beine baumeln zur Menge
			_lege(_fistus, Basis(Vector3.UP, -0.25) * Basis(Vector3.RIGHT, deg_to_rad(33)), Vector3(0.1, 1.44, -0.58))
			_fistus.grundhaltung = "getragen_werden"
		1:
			# Ohne Musik hüpft keiner mehr
			_menge.huepfe(7.0, 0.0)
			_detlef.position = Vector3(1.0, 0, -0.5)
			_detlef.rotation.y = PI - 0.45
			_detlef.grundhaltung = "rufen"
			_detlef.mimik.zeige("reden", 7.0)
			_fistus.transform = Transform3D(Basis(Vector3.UP, PI - 0.75), Vector3(-0.75, 0, -0.75))
			_fistus.grundhaltung = "stehen"
			_arme[1].kraft["Right"] = 0.0
		2:
			_menge.blick = Vector3(-0.3, 0, -0.35)
			_menge._stelle(1.0)
			_menge.nimm_haltung("lacht", 1.0, 0.1)
			_menge.huepfe(16.0, 0.02)
			_fistus.transform = Transform3D(Basis(Vector3.UP, PI), Vector3(-0.3, 0, -0.35))
			_detlef.grundhaltung = "auslachen"
		4:
			for m in _gasse:
				m.huepfe(7.0, 0.07)
		5:
			_albrecht.grundhaltung = "stehen"
			_albrecht.position = HOF + Vector3(-1.75, 0, 0.75)
			_albrecht.rotation.y = -PI / 2.0 + 0.7 - 0.35
			_albrecht.spiele("griff_und_wurf", 1.8)
		6:
			_muellkasten.visible = false
			_deckel.visible = false
			_albrecht.rotation.y = PI
			_albrecht.position = HOF + Vector3(0.1, 0, 1.6)
			_albrecht.loese()


## 0 bis 4: über die Köpfe hinweg zum Pult, Fistus rudert zu Detlef hinüber
func _zum_pult(t: float) -> void:
	var s := smoothstep(0.0, 1.0, t / 4.0)
	_kamera.fov = lerpf(62.0, 46.0, s)
	var ort := Vector3(-3.4, 2.7, 9.6).lerp(Vector3(-1.5, 1.9, 1.7), s) + Vector3(0, sin(s * PI) * 0.25, 0)
	_kamera.look_at_from_position(ort + _wackel(0.02), Vector3(0.2, 0.7, 2.0).lerp(Vector3(0.35, 1.15, -1.4), s))
	_arme[1].kraft["Right"] = 1.0
	_arme[1].ziele["Right"] = Vector3(0.75 + sin(t * 5.0) * 0.12, 1.35 + cos(t * 5.0) * 0.16, -1.75)


## 4 bis 11: Detlef von unten, über ihm sein Name
func _ansage(t: float) -> void:
	_kamera.fov = 52.0
	var s := t / 7.0
	_kamera.look_at_from_position(Vector3(0.15, 0.35, 1.85).lerp(Vector3(0.45, 0.4, 1.5), s) + _wackel(0.012), Vector3(0.75, 1.75, -0.5))


## 11 bis 13: Fistus von hinten, vor ihm lacht der ganze Saal
func _menge_lacht(t: float) -> void:
	_kamera.fov = 58.0
	_kamera.look_at_from_position(Vector3(-0.75, 2.05, -2.0).lerp(Vector3(-0.55, 1.95, -1.65), t / 2.2) + _wackel(0.015), Vector3(0.15, 0.35, 3.2))


## 13 bis 15: Sein Gesicht wird lang
func _gesicht(t: float, delta: float) -> void:
	_kamera.fov = 30.0
	# Weit genug weg, dass unter dem Kinn die Krawatte hängt
	var auge := Vector3(-0.12, 1.62, 1.18).lerp(Vector3(-0.2, 1.65, 0.92), t / 1.8)
	_kamera.look_at_from_position(auge + _wackel(0.004), Vector3(-0.3, 1.62, -0.3))
	var l := smoothstep(0.1, 1.2, t)
	_nah.froh = 0.8 * (1.0 - l)
	_nah.lang = l
	_nah.kummer = l
	_nah.brauen = 0.3 * l
	_nah.blinzeln = clampf(1.0 - absf(t - 1.25) / 0.09, 0.0, 1.0)
	_nah.kopfhaltung = Vector3(0.10 * l, sin(t * 1.4) * 0.05, 0.06 * l)
	_nah.blick = Vector3(lerpf(0.2, -0.9, smoothstep(0.7, 1.3, t)), 1.4, 3.0)
	_nah.zeige(delta)


## 15 bis 20: Albrecht mit Fistus unter dem Arm, die Menge steht Spalier
func _durch_die_menge(t: float) -> void:
	var z := 1.6 + t * 1.15
	_albrecht.position = Vector3(0, -1, z)
	_albrecht.rotation.y = PI
	_albrecht.grundhaltung = "stehen"
	var haelt := _albrecht.global_transform.orthonormalized()
	_lege(_getragen, haelt.basis * Basis(Vector3.UP, -0.1) * Basis(Vector3.RIGHT, 0.12), haelt * Vector3(0.52, 1.12 + absf(sin(_uhr * 5.5)) * 0.03, 0.1))
	_arme[0].ziele["Right"] = haelt * Vector3(0.6, 0.95, -0.22)
	_kamera.fov = 50.0
	_kamera.look_at_from_position(Vector3(0.75, 0.55, z + 3.0) + _wackel(0.02), Vector3(-0.12, 0.22, z))


## 20 bis 24: Wurf, Aufprall, die Beine schauen heraus, der Deckel fällt
func _wurf(delta: float) -> void:
	if zeit < WURF:
		var haelt := _albrecht.global_transform.orthonormalized()
		_lege(_getragen, haelt.basis * Basis(Vector3.RIGHT, 0.2), haelt * Vector3(0.1, 1.3, -0.5))
	elif zeit < LANDET:
		var s := (zeit - WURF) / (LANDET - WURF)
		# Kopf voran im Bogen in den Container
		var ort := (HOF + Vector3(-1.25, 1.4, 0.3)).lerp(HOF + Vector3(0.15, 1.75, -0.95), s) + Vector3.UP * sin(s * PI) * 1.0
		_lege(_getragen, Basis(Vector3.UP, -PI / 2.0 + 0.7) * Basis(Vector3.RIGHT, lerpf(0.5, -PI / 2.0, s)), ort)
	else:
		if _getragen.grundhaltung != "jubeln":
			_getragen.grundhaltung = "jubeln"
		var sinkt := smoothstep(DECKEL - 0.35, DECKEL, zeit) * 1.6
		var federt := absf(sin((zeit - LANDET) * 11.0)) * exp(-(zeit - LANDET) * 4.0) * 0.2
		_getragen.global_transform = Transform3D(Basis(Vector3.UP, 0.5) * Basis(Vector3.RIGHT, PI - 0.25), HOF + Vector3(0.15, 2.62 + federt - sinkt, -1.05))
	_getragen.visible = zeit < DECKEL + 0.05
	var zu := clampf((zeit - DECKEL + 0.35) / 0.35, 0.0, 1.0)
	var feder := absf(sin((zeit - DECKEL) * 13.0)) * exp(-(zeit - DECKEL) * 5.0) * 0.22 if zeit > DECKEL else 0.0
	_deckel.rotation.x = -lerpf(1.95, 0.0, zu * zu) - feder
	_kamera.fov = 48.0
	var seit: float = zeit - SCHNITTE[5]
	var stoss := exp(-absf(zeit - LANDET) * 6.0) * 0.05 if zeit > LANDET else 0.0
	_kamera.look_at_from_position(HOF + Vector3(-0.4, 1.5, 5.0).lerp(Vector3(0.1, 1.45, 3.9), seit / 4.0) + _wackel(0.012 + stoss), HOF + Vector3(-0.35, 1.2, -0.7).lerp(Vector3(0, 1.15, -0.9), seit / 2.0 if seit < 2.0 else 1.0))


## 24 bis 26: aus dem Container heraus, Albrecht geht zur Tür
func _spalt(t: float) -> void:
	_albrecht.position = HOF + Vector3(0.1, 0, 1.9 + maxf(t - 0.3, 0.0) * 1.15)
	_kamera.fov = 60.0
	_kamera.look_at_from_position(HOF + Vector3(-0.35, 1.16 + sin(t * 3.0) * 0.012, -0.5), HOF + Vector3(0.05, 1.2, 5.0))


## Liegend getragen: In dieser Haltung zeigt der Kopf nach −z, die Hüfte liegt 0,95 m über dem Ursprung.
func _lege(f: Figur, b: Basis, huefte: Vector3) -> void:
	f.global_transform = Transform3D(b.orthonormalized(), huefte - b.orthonormalized() * Vector3(0, 0.95, 0))


func _wackel(kraft: float) -> Vector3:
	return Vector3(sin(_uhr * 1.3), sin(_uhr * 1.7), 0) * kraft
