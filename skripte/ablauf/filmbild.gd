class_name Filmbild
extends SubViewportContainer
## Kleine 3D-Kulisse hinter den Texttafeln: eigene Welt, eigenes Licht, ohne Kollision und ohne laufende Zone.
## Arten: „lied" und „durchsage" (Eröffnung), „container", „klo", „kiste" und „haende" (Niederlagen), „abrechnung", „fernglas" (Ausguck im Backstage).

const ARTEN := ["lied", "durchsage", "container", "klo", "kiste", "haende", "abrechnung", "fernglas"]

var art := ""
var _buehne: SubViewport
var _welt: Node3D
var _kamera: Camera3D
var _figuren: Array[Figur] = []
var _deckel: Node3D
var _uhr := 0.0
var _von := Vector3.ZERO
var _nach := Vector3.ZERO
var _ziel := Vector3.ZERO
## Weitere Einstellungen: [ab wann, von, nach, Ziel, Sichtfeld], und seit wann die jetzige läuft
var _schnitte := []
var _seit := 0.0


static func neu(art_: String) -> Filmbild:
	var f := Filmbild.new()
	f.art = art_
	f.name = "Filmbild"
	f.stretch = true
	f.set_anchors_preset(Control.PRESET_FULL_RECT)
	f.mouse_filter = Control.MOUSE_FILTER_IGNORE
	f.process_mode = Node.PROCESS_MODE_ALWAYS
	return f


func _ready() -> void:
	# Das Bild deckt alles ab, die Zone dahinter muss niemand malen
	add_to_group("filmbild")
	get_viewport().disable_3d = true
	_buehne = SubViewport.new()
	_buehne.own_world_3d = true
	_buehne.msaa_3d = get_viewport().msaa_3d
	_buehne.handle_input_locally = false
	add_child(_buehne)
	_welt = Node3D.new()
	_buehne.add_child(_welt)
	_kamera = Camera3D.new()
	_welt.add_child(_kamera)
	call("_" + art)
	if _kamera:
		_kamera.make_current()
	_bewege(0.0)


func _exit_tree() -> void:
	remove_from_group("filmbild")
	# Folgt gleich das nächste Bild, bleibt die Zone aus
	if get_tree().get_nodes_in_group("filmbild").all(func(n: Node) -> bool: return n.get_viewport() != get_viewport()):
		get_viewport().disable_3d = false


func _process(delta: float) -> void:
	_bewege(delta)


func _bewege(delta: float) -> void:
	if not _kamera:
		return
	_uhr += delta
	if not _schnitte.is_empty() and _uhr >= _schnitte[0][0]:
		var s: Array = _schnitte.pop_front()
		_seit = _uhr
		_blick(s[1], s[2], s[3], s[4])
	for f in _figuren:
		f.laufe(0.0)
	var t := 1.0 - exp(-(_uhr - _seit) * 0.35)
	var wackel := Vector3(sin(_uhr * 1.3), sin(_uhr * 1.7), 0) * 0.012
	_kamera.look_at_from_position(_von.lerp(_nach, t) + wackel, _ziel)
	if _deckel:
		_packe_ein(delta)
	if art == "haende":
		_reiche_durch(delta)


## Zwei Roadies drücken ihn in die Kiste, bei 2,5 s ist der Deckel zu, bei 3,5 s sitzen sie darauf
func _packe_ein(delta: float) -> void:
	var zu := clampf((_uhr - 2.15) / 0.35, 0.0, 1.0)
	var feder := absf(sin((_uhr - 2.5) * 14.0)) * exp(-(_uhr - 2.5) * 6.0) * 0.12 if _uhr > 2.5 else 0.0
	_deckel.rotation.z = lerpf(1.75, 0.0, zu * zu) + feder
	if _uhr >= 2.5 and _uhr - delta < 2.5:
		Ton.spiele("kiste_klappt")
	for i in 2:
		var r := _figuren[1 + i]
		var weg := clampf((_uhr - 2.85 - i * 0.12) / 0.5, 0.0, 1.0)
		var x: float = [-0.42, 0.44][i]
		r.position = Vector3(x, 0.0, -1.22).lerp(Vector3(x, 0.215, -0.52), smoothstep(0.0, 1.0, weg)) + Vector3.UP * sin(weg * PI) * 0.22
		if weg > 0.35 and r.grundhaltung != "sitzen":
			r.loese()
			r.grundhaltung = "sitzen"
		if i == 0:
			r.position.y += 0.012 * maxf(0.0, sin(_uhr * 9.0)) if _uhr > 3.7 else 0.0
	# Unter den beiden rumpelt es noch einmal
	_figuren[0].visible = _uhr < 2.5


## Die Menge reicht ihn bis zum Ausgang durch, bei 2,45 s ist niemand mehr da, der ihn hält
func _reiche_durch(delta: float) -> void:
	var f := _figuren[0]
	var weg := minf(_uhr, 2.45)
	f.position.x = -3.5 + weg * 2.35
	var tief := clampf((_uhr - 2.45) / 0.32, 0.0, 1.0)
	f.position.y = lerpf(1.42 + 0.05 * sin(_uhr * 7.0), 0.02, tief * tief)
	if _uhr >= 2.77 and _uhr - delta < 2.77:
		Ton.spiele("klatschen_klaps")
		f.grundhaltung = "liegen"
		f.loese()
	# Wer ihn gerade nicht trägt, jubelt
	for i in range(1, _figuren.size()):
		var g := _figuren[i]
		var nah := absf(g.position.x - f.position.x) < 1.0 and tief <= 0.0
		g.grundhaltung = "faeuste_hoch" if nah else "jubeln" if i % 3 else "huepfen"


func _blick(von: Vector3, nach: Vector3, ziel: Vector3, weite: float) -> void:
	_von = von
	_nach = nach
	_ziel = ziel
	_kamera.fov = weite


func _luft(himmel: Color, grund: Color, kraft: float) -> void:
	var u := WorldEnvironment.new()
	var e := Environment.new()
	e.background_mode = Environment.BG_COLOR
	e.background_color = himmel
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = grund
	e.ambient_light_energy = kraft
	e.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	e.tonemap_white = 3.0
	e.glow_enabled = true
	e.glow_intensity = 0.6
	e.glow_hdr_threshold = 1.0
	e.fog_enabled = true
	e.fog_light_color = himmel.lightened(0.08)
	e.fog_density = 0.02
	e.ssao_enabled = Einstellungen.werte.grafikstufe != "niedrig"
	u.environment = e
	_welt.add_child(u)


func _strahl(von: Vector3, nach: Vector3, ton: Color, kraft: float, winkel := 32.0, schatten := false) -> void:
	var s := SpotLight3D.new()
	s.light_color = ton
	s.light_energy = kraft
	s.spot_range = 14.0
	s.spot_angle = winkel
	s.shadow_enabled = schatten
	_welt.add_child(s)
	s.look_at_from_position(von, nach, Vector3.RIGHT if absf(von.x - nach.x) + absf(von.z - nach.z) < 0.01 else Vector3.UP)


func _lampe(ort: Vector3, ton: Color, kraft: float, weite: float) -> void:
	var o := OmniLight3D.new()
	o.position = ort
	o.light_color = ton
	o.light_energy = kraft
	o.omni_range = weite
	_welt.add_child(o)


func _figur(name_: String, ort: Vector3, dreh: float, haltung: String, stufe := 1) -> Figur:
	var f := Figur.spielfigur(name_)
	f.position = ort
	f.rotation.y = dreh
	_welt.add_child(f)
	if name_ == "fistus":
		Aussehen.wende_an(f, stufe, [])
	f.grundhaltung = haltung
	_figuren.append(f)
	return f


func _netz(name_: String, ort: Vector3, dreh := 0.0, gross := 1.0) -> void:
	var n := Sache.hole_netz(name_)
	n.position = ort
	n.rotation_degrees.y = dreh
	n.scale = Vector3.ONE * gross
	_welt.add_child(n)


func _teil(n: Node3D, ort: Vector3, dreh := 0.0) -> void:
	n.position = ort
	n.rotation_degrees.y = dreh
	_welt.add_child(n)


## Die Ecke aus dem Hauptmenü, dort sitzt Fistus nach dem Fest wieder
func _abrechnung() -> void:
	_kamera.queue_free()
	_kamera = null
	_welt.add_child(Titelraum.new())


# --- Eröffnung -------------------------------------------------------------

## Bühne des Clubs mit Pult, Türmen, Leuchtwand und Menge
func _saal() -> void:
	_luft(Color("#140a1c"), Color("#94708c"), 0.5)
	Kulisse.haenge_an(_welt, Kulisse.hole("film_buehne", 21, func(k: Kulisse) -> void:
		k.dielen(Rect2(-7, -4, 14, 5), 0.0, Color("#4a3236"))
		k.quader(Vector3(0, -1.0, 1.05), Vector3(14, 1.0, 0.1), Color("#2a1a26"))
		k.dielen(Rect2(-9, 1.1, 18, 12), -1.0, Color("#5c3a30"))
		k.quader(Vector3(0, -1, -4.3), Vector3(16, 7, 0.2), Color("#2c1c2c"))
		for i in 40:
			var x := -7.0 + i * 0.36
			if absf(x) > 3.6:
				k.rohr(Vector3(x, 0, -3.9 + 0.08 * (i % 2)), Vector3(x, 5, -3.9 + 0.08 * (i % 2)), 0.17, k.schwanke(Color("#7a2438"), 0.12), 6)
		k.stoff = "hell"
		for x in 22:
			var hoch := 2 + int(absf(sin(x * 1.3 + 0.4)) * 8.0)
			for y in 10:
				k.feld(Vector2(-3.4 + x * 0.324, 0.5 + y * 0.27), Vector2(0.28, 0.22), -4.1, Color("#ff5fae").lerp(Color("#ffc060"), y / 9.0) if y < hoch else Color("#2a1430"))
		k.stoff = "matt"
		k.traverse(Vector3(-7, 4.3, 0.4), Vector3(7, 4.3, 0.4), 0.35)
		k.traverse(Vector3(-7, 4.5, -2.6), Vector3(7, 4.5, -2.6), 0.35)
		for i in 7:
			k.scheinwerfer(Vector3(-4.8 + i * 1.6, 4.1, 0.4), Vector3((i - 3) * 0.8, 0, -2), [Color("#ff6ac0"), Color("#6ad0ff"), Color("#ffc060")][i % 3], 1.2)
		k.muell(Rect2(-5, -2, 10, 2.8), 60, 0.005)
		for f: Array in [[-1.0, 0.31], [-0.82, 0.29], [1.05, 0.33]]:
			k.flasche(Vector3(f[0] * 2.2, 0, 0.55), f[1], 0.042, Color("#3a6a34"), Color("#e0d4b0"), 8)))
	for x: float in [-5.2, 5.2]:
		_teil(Einrichtung.boxenturm(), Vector3(x, 0, -1.2))
		_teil(RaumFein.dazu("boxenturm"), Vector3(x, 0, -1.2))
	for x: float in [-2.6, 2.6]:
		_teil(Einrichtung.monitorbox(), Vector3(x, 0, 0.5), 180)
	_teil(Einrichtung.schlagzeug(), Vector3(-3.6, 0, -2.6))
	_teil(RaumFein.dazu("schlagzeug"), Vector3(-3.6, 0, -2.6))
	_netz("djpult", Vector3(0, 0, -1.8), 0, 1.3)
	var pult := ClubFein.dazu("pult")
	pult.scale = Vector3.ONE * 1.3
	_teil(pult, Vector3(0, 0, -1.8))
	var menge := Menge.neu(60, [Rect2(-6.5, 1.8, 13, 7)], Vector3(0, 0, -2))
	menge.position.y = -1.0
	_welt.add_child(menge)
	_lampe(Vector3(-3.5, 3, 0), Color("#ff4fb4"), 3.5, 6.5)
	_lampe(Vector3(3.5, 3, 0), Color("#4fb8ff"), 3.5, 6.5)
	_lampe(Vector3(0, 2.6, 5.5), Color("#ff9a5a"), 3.0, 8.0)


func _lied() -> void:
	_saal()
	_figur("fistus", Vector3(0.1, 0, -0.35), PI + 0.1, "faeuste_hoch")
	_figur("udo", Vector3(2.0, 0, -1.5), PI + 0.7, "arme_verschraenkt")
	_strahl(Vector3(0.6, 4.2, 2.6), Vector3(0.1, 1.0, -0.4), Color("#ffe0b0"), 16.0, 20.0, true)
	_strahl(Vector3(3.4, 4.0, 1.4), Vector3(2.0, 1.2, -1.5), Color("#ffb0e0"), 8.0, 20.0)
	_blick(Vector3(-1.5, 0.55, 3.6), Vector3(-0.9, 0.75, 2.7), Vector3(0.35, 1.25, -0.8), 48.0)


func _durchsage() -> void:
	_saal()
	_figur("udo", Vector3(1.0, 0, -0.5), PI - 0.85, "auslachen")
	_netz("mikrofonstaender", Vector3(1.55, 0, 0.1), 20)
	_figur("fistus", Vector3(-0.75, 0, -0.55), PI - 0.75, "stehen")
	_strahl(Vector3(2.2, 4.2, 2.8), Vector3(1.0, 1.2, -0.5), Color("#ffe0b0"), 17.0, 20.0, true)
	_strahl(Vector3(-2.6, 4.0, 1.8), Vector3(-0.75, 1.0, -0.5), Color("#8ac8ff"), 7.0, 18.0)
	_blick(Vector3(-0.4, 1.7, 3.2), Vector3(0.0, 1.55, 2.3), Vector3(0.2, 1.15, -0.6), 48.0)


# --- Niederlagen -----------------------------------------------------------

func _container() -> void:
	_luft(Color("#17123a"), Color("#6a6a9c"), 0.55)
	Kulisse.haenge_an(_welt, Kulisse.hole("film_hof", 22, func(k: Kulisse) -> void:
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
			k.flasche(Vector3(f[0], 0, f[1]), f[2], 0.042, Color("#3a6a34"), Color("#e0d4b0"), 8)))
	_teil(Strassenmoebel.container(), Vector3(0, 0, -0.9))
	_netz("muellsack", Vector3(1.9, 0, -1.3), 30, 1.2)
	_netz("muellsack", Vector3(2.5, 0, -0.9), 130, 1.0)
	_netz("offener_karton", Vector3(-2.3, 0, -1.4), 20)
	# Nur die Beine schauen noch heraus
	var f := _figur("fistus", Vector3(0.15, 2.68, -1.2), 0.5, "jubeln", 3)
	f.rotation.x = PI - 0.25
	_strahl(Vector3(2.6, 4.6, 2.8), Vector3(0, 0.9, -0.9), Color("#ffc070"), 20.0, 30.0, true)
	_lampe(Vector3(-3.4, 2.6, 0.6), Color("#ff4fb4"), 3.0, 6.0)
	_blick(Vector3(-1.6, 1.3, 4.6), Vector3(-1.0, 1.4, 3.7), Vector3(0, 1.15, -0.9), 44.0)


func _klo() -> void:
	_luft(Color("#0e1420"), Color("#8aa0b0"), 0.5)
	Kulisse.haenge_an(_welt, Kulisse.hole("film_klo", 23, func(k: Kulisse) -> void:
		k.fliesen(Rect2(-3, -1.5, 6, 6), 0.0, Color("#8aa4aa"), 0.36, Color("#4c6470"), 0.04)
		k.quader(Vector3(0, 0, -1.6), Vector3(6, 3.2, 0.15), Color("#54666e"))
		k.stelle(Vector3(0, 0, -1.52))
		k.wandfliesen(Vector2(-3, 0), Vector2(3, 1.7), Color("#c8d4d4"), 0.2, 0.05)
		k.plakat(Vector2(-0.6, 2.15), Vector2(0.5, 0.62), Color("#d8b03a"), Color("#a02848"), 1, 6)
		k.stelle(Vector3.ZERO)
		for x: float in [-1.15, 1.15]:
			k.quader(Vector3(x, 0.15, -0.6), Vector3(0.05, 2.1, 1.8), Color("#3f6f78"), 0.01)
			k.quader(Vector3(x, 0, 0.28), Vector3(0.09, 2.3, 0.09), Color("#2f545c"))
		Klotaufe.baue_schuessel(k)
		k.lache(Vector3(0.35, 0.012, -0.1), 0.6, Color("#5f94a0"), 11)
		k.lache(Vector3(-0.6, 0.014, 0.5), 0.35, Color("#c8a83a"), 9)
		k.drehteil(Vector3(0.75, 0, -1.1), [[0.0, 0.06], [0.11, 0.06], [0.11, 0.02], [0.0, 0.02]], Color("#f0ece0"), 9)
		k.quader(Vector3(0.75, 0.003, -0.7), Vector3(0.11, 0.004, 0.75), Color("#f0ece0"))
		k.muell(Rect2(-1.1, -0.5, 2.2, 2.6), 46, 0.006)
		for f: Array in [[-0.85, -1.0, 0.33], [-0.7, -0.75, 0.3], [0.95, 0.4, 0.31]]:
			k.flasche(Vector3(f[0], 0, f[1]), f[2], 0.042, Color("#6a4a1c"), Color("#e0d4b0"), 8)))
	var taufe := Klotaufe.new()
	taufe.fistus = _figur("fistus", Vector3.ZERO, 0.0, "kopfueber", 3)
	for i in 2:
		taufe.leute.append(_figur(["security_2", "security_6"][i], Vector3([-0.72, 0.72][i], 0, -0.72), [-PI / 2, PI / 2][i], "arme_verschraenkt"))
	_welt.add_child(taufe)
	_strahl(Vector3(0.6, 3.0, 1.0), Vector3(0, 0.4, -0.6), Color("#d8f0ff"), 5.0, 42.0, true)
	_lampe(Vector3(-1.8, 1.8, 1.6), Color("#ffb060"), 1.6, 4.0)
	_lampe(Vector3(1.9, 1.4, 0.6), Color("#ff4fb4"), 1.6, 3.5)
	_blick(Vector3(0.75, 1.75, 2.75), Vector3(0.4, 1.5, 2.3), Vector3(0, 0.98, -0.6), 56.0)
	# Beim Spülen steil von oben in die Schüssel, danach zurück zu den Beinen
	_schnitte = [[Klotaufe.SPUELT - 0.05, Vector3(0.12, 2.15, 0.5), Vector3(0.06, 1.95, 0.32), Vector3(0.0, 0.74, -0.62), 42.0], [Klotaufe.LOS + 0.1, Vector3(-0.7, 1.35, 2.5), Vector3(-0.5, 1.3, 2.3), Vector3(0, 1.05, -0.6), 54.0]]


## Der Hinterausgang des Clubs: Hände bis zur Tür, dahinter nur noch Boden
func _haende() -> void:
	_luft(Color("#140c22"), Color("#7a6a92"), 0.55)
	Kulisse.haenge_an(_welt, Kulisse.hole("film_haende", 27, func(k: Kulisse) -> void:
		k.dielen(Rect2(-6, -3, 12, 8), 0.0, Color("#3a2a34"), 0.5, 2.0)
		k.quader(Vector3(0, 0, -2.4), Vector3(12, 5, 0.2), Color("#3a2534"))
		k.stelle(Vector3(0, 0, -2.29))
		k.mauer(Vector2(-6, 0), Vector2(1.45, 4.4), Color("#5c3444"))
		k.mauer(Vector2(3.15, 0), Vector2(6, 4.4), Color("#5c3444"))
		k.plakat(Vector2(-2.9, 2.75), Vector2(0.85, 1.15), Color("#d8b03a"), Color("#a02848"), 1, 4)
		k.plakat(Vector2(-0.4, 2.85), Vector2(0.8, 1.05), Color("#2f8a94"), Color("#f0c040"), 2, -6)
		k.stelle(Vector3.ZERO)
		# Tür mit Rahmen und Notriegel, halb offen
		k.quader(Vector3(2.3, 0, -2.3), Vector3(1.75, 2.5, 0.1), Color("#1a1420"), 0.01)
		k.quader(Vector3(2.3, 0, -2.25), Vector3(1.4, 2.32, 0.06), Color("#0c0a14"))
		k.quader(Vector3(1.42, 0.02, -1.72), Vector3(0.06, 2.28, 1.05), Color("#4c5a62"), 0.01)
		k.rohr(Vector3(1.48, 1.05, -2.15), Vector3(1.48, 1.05, -1.3), 0.025, Color("#c04a3a"), 6)
		k.stoff = "hell"
		k.quader(Vector3(2.3, 2.62, -2.24), Vector3(1.0, 0.3, 0.05), Color("#3fd07a"), 0.01)
		k.stoff = "matt"
		k.lage = Transform3D(Basis(), Vector3(2.3, 2.77, -2.208))
		BackstageRaum.schreibe(k, Texte.text("schild.hinaus"), Vector2.ZERO, 0.16, Color("#10301c"), 0, "titel", 0.9, 0.05)
		k.lage = Transform3D.IDENTITY
		k.muell(Rect2(-5, -1.8, 10, 6), 90, 0.006)))
	var f := _figur("fistus", Vector3(-3.5, 1.42, -0.55), -PI / 2.0, "auf_haenden", 4)
	Aussehen.joint(f, true)
	for i in 10:
		var vorn := i % 2 == 0
		var g := _figur(Menge.VORBILDER[i % Menge.VORBILDER.size()], Vector3(-3.6 + (i / 2) * 1.05 + (0.4 if vorn else 0.0), 0, -0.15 if vorn else -1.15), PI + (0.5 if i % 4 < 2 else -0.4), "jubeln")
		g.scale = Vector3.ONE * (0.94 + (i % 3) * 0.03)
	_strahl(Vector3(-1.0, 4.8, 3.2), Vector3(0.6, 1.0, -0.6), Color("#ffc896"), 14.0, 42.0, true)
	_lampe(Vector3(-4.2, 2.8, 0.8), Color("#ff4fb4"), 3.4, 7.0)
	_lampe(Vector3(2.6, 2.4, -1.4), Color("#4fe08a"), 2.6, 4.5)
	_blick(Vector3(-0.6, 1.75, 5.4), Vector3(0.6, 1.5, 4.6), Vector3(0.35, 1.15, -0.8), 48.0)


func _kiste() -> void:
	_luft(Color("#141018"), Color("#8c8070"), 0.5)
	var ton := Color("#4a2c22")
	var blech := Color("#a0a4b0")
	Kulisse.haenge_an(_welt, Kulisse.hole("film_kiste", 24, func(k: Kulisse) -> void:
		k.dielen(Rect2(-5, -4, 10, 9), 0.0, Color("#5c4632"), 0.4, 2.2)
		k.quader(Vector3(0, 0, -3.4), Vector3(10, 4, 0.2), Color("#4c4038"))
		k.quader(Vector3(0, 0, -3.28), Vector3(10, 0.14, 0.06), Color("#2e2620"))
		# Die Tür zur Instrumentenkammer und ein Schild
		k.quader(Vector3(1.6, 0, -3.27), Vector3(1.3, 2.25, 0.06), Color("#6a4a30"), 0.01)
		k.quader(Vector3(1.6, 0.05, -3.24), Vector3(1.06, 2.1, 0.05), Color("#3a2a20"), 0.01)
		k.lage = Transform3D(Basis(), Vector3(1.6, 2.5, -3.24))
		k.quader(Vector3(0, -0.17, 0), Vector3(1.5, 0.34, 0.05), Color("#1c1c22"), 0.012)
		BackstageRaum.schreibe(k, Texte.alle("wand.kreuzung")[6], Vector2.ZERO, 0.15, Color("#e8e0d0"), 0, "titel", 1.36, 0.05)
		k.lage = Transform3D.IDENTITY
		# Kontrabasskiste ohne Deckel
		for z: float in [-0.875, -0.125]:
			k.quader(Vector3(0, 0.02, z), Vector3(2.0, 0.53, 0.04), ton, 0.006)
			k.quader(Vector3(0, 0.53, z), Vector3(2.04, 0.04, 0.07), blech, 0.008)
			for x: float in [-0.97, 0.97]:
				k.quader(Vector3(x, 0.0, z), Vector3(0.12, 0.13, 0.12), blech, 0.02)
				k.quader(Vector3(x, 0.44, z), Vector3(0.12, 0.13, 0.12), blech, 0.02)
		for x: float in [-0.98, 0.98]:
			k.quader(Vector3(x, 0.02, -0.5), Vector3(0.04, 0.53, 0.75), ton, 0.006)
			k.quader(Vector3(x, 0.53, -0.5), Vector3(0.07, 0.04, 0.79), blech, 0.008)
		k.quader(Vector3(0, 0.02, -0.5), Vector3(1.94, 0.04, 0.72), Color("#8a2030"))
		for x: float in [-0.55, 0.55]:
			k.quader(Vector3(x, 0.38, -0.095), Vector3(0.14, 0.16, 0.03), blech, 0.01)
		k.lage = Transform3D(Basis(), Vector3(0, 0.34, -0.1))
		BackstageRaum.zettel_mit(k, Texte.alle("wand.instrumente")[1], Vector2.ZERO, Vector2(0.62, 0.22), 2)
		k.lage = Transform3D.IDENTITY
		for s: Array in [[Vector3(-3.0, 0, -2.4), 1.1], [Vector3(3.1, 0, -2.2), 1.3]]:
			for i in 3:
				k.quader(s[0] + Vector3(0.06 * (i % 2), i * 0.62, 0), Vector3(1.3, 0.6, 0.8), k.schwanke(Color("#33303c"), 0.2), 0.02)
				for x: float in [-0.62, 0.62]:
					k.quader(s[0] + Vector3(0.06 * (i % 2) + x, i * 0.62, 0.38), Vector3(0.1, 0.6, 0.08), blech.darkened(0.2), 0.015)
		# Der Bass lehnt daneben, er brauchte die Kiste ohnehin nie
		BackstageZimmer._kontrabass(k, Vector3(-1.75, 0, -1.9), 14, Color("#8a4a24"))
		k.muell(Rect2(-2.5, 0.2, 5, 3), 50, 0.006)))
	_deckel = Node3D.new()
	_deckel.position = Vector3(-1.0, 0.57, -0.5)
	_welt.add_child(_deckel)
	Kulisse.haenge_an(_deckel, Kulisse.hole("film_deckel", 25, func(k: Kulisse) -> void:
		k.quader(Vector3(1.0, 0, 0), Vector3(2.0, 0.09, 0.79), ton.lightened(0.06), 0.02)
		for x: float in [0.02, 1.98]:
			k.quader(Vector3(x, -0.01, 0), Vector3(0.07, 0.11, 0.82), blech, 0.012)
		k.matte(Vector3(1.0, 0.093, 0.1), Vector2(0.5, 0.3), Color("#c2342c"), 8)), true)
	_figur("fistus", Vector3(0, 0.03, -0.52), PI, "wach_plattenkoffer", 3)
	for i in 2:
		var r := _figur(["roadie_2", "roadie_7"][i], Vector3([-0.42, 0.44][i], 0, -1.22), PI, "stehen")
		r.spiele("entsorgen", 0.0, "", 0.06 * i)
	_strahl(Vector3(1.8, 3.6, 2.6), Vector3(0, 0.6, -0.6), Color("#ffe0a8"), 17.0, 36.0, true)
	_lampe(Vector3(-2.6, 2.2, 1.0), Color("#8a6aff"), 2.4, 5.0)
	_lampe(Vector3(0.4, 1.9, 1.7), Color("#ffb070"), 1.8, 3.8)
	_blick(Vector3(-1.5, 1.6, 3.6), Vector3(-0.9, 1.4, 2.7), Vector3(0, 0.72, -0.6), 44.0)


## Blick durchs Fernglas vom Laufsteg: Udo übt seine Einsätze, das Publikum ist noch aus Pappe
func _fernglas() -> void:
	_luft(Color("#1a0c26"), Color("#7a6a8c"), 0.45)
	Kulisse.haenge_an(_welt, Kulisse.hole("film_fernglas", 26, func(k: Kulisse) -> void:
		k.dielen(Rect2(-5, -3.4, 10, 5), 0.0, Color("#3a2c34"), 0.3, 2.4)
		for i in 26:
			k.quader(Vector3(-5.0 + i * 0.4, 0, -3.2 + 0.09 * (i % 2)), Vector3(0.4, 5.0, 0.12), k.schwanke(Color("#7a1c34"), 0.14), 0.04)
		k.lage = Transform3D(Basis(), Vector3(0, 3.0, -3.0))
		BackstageRaum._hell(k, func() -> void: BackstageRaum.schreibe(k, Texte.alle("schild.fernglas")[0], Vector2.ZERO, 0.62, Color("#ff5ab0"), 0, "titel", 5.0))
		k.lage = Transform3D.IDENTITY
		# Pult mit zwei Tellern
		k.quader(Vector3(0, 0, 0.45), Vector3(2.4, 0.95, 0.6), Color("#22222c"), 0.03)
		k.quader(Vector3(0, 0.95, 0.45), Vector3(2.5, 0.05, 0.7), Color("#d8a830"), 0.015)
		for x: float in [-0.75, 0.75]:
			k.walze(Vector3(x, 1.0, 0.45), 0.24, 0.03, Color("#14141a"), 20)
			k.walze(Vector3(x, 1.03, 0.45), 0.07, 0.005, Color("#c4262c"), 12)
		k.quader(Vector3(0, 1.0, 0.45), Vector3(0.4, 0.07, 0.4), Color("#3a3c46"), 0.01)
		for i in 3:
			k.scheinwerfer(Vector3(-2.4 + i * 2.4, 3.9, -1.4), Vector3(0, 1.0, 0), Color("#ffd890"), 1.2)
		# Übungspublikum aus Pappe
		for i in 7:
			var c := k.schwanke([Color("#b08a5a"), Color("#a07c50")][i % 2], 0.1)
			var x := -2.7 + i * 0.9
			k.quader(Vector3(x, 0, 2.1 + 0.2 * (i % 2)), Vector3(0.5, 0.7 + 0.1 * (i % 3), 0.03), c)
			k.walze(Vector3(x, 0.72 + 0.1 * (i % 3), 2.1 + 0.2 * (i % 2)), 0.15, 0.3, c.darkened(0.1), 10)), true)
	var d := _figur("udo", Vector3(0, 0, -0.25), PI, "tanzen_1")
	d.halte_oben("jubeln", "oben")
	_strahl(Vector3(2.4, 4.4, 3.0), Vector3(0, 1.2, -0.2), Color("#ffe0b0"), 16.0, 24.0, true)
	_strahl(Vector3(-3.0, 4.0, 1.0), Vector3(0, 1.0, -0.6), Color("#ff4fb4"), 11.0, 30.0)
	_lampe(Vector3(0, 2.4, -2.2), Color("#a060ff"), 2.6, 5.0)
	_blick(Vector3(1.4, 2.9, 7.0), Vector3(0.9, 2.7, 6.6), Vector3(0, 1.45, -0.2), 26.0)
