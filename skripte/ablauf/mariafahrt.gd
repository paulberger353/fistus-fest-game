class_name Mariafahrt
extends Zwischenszene
## Fistus steigt bei Maria ein, trinkt, raucht, zieht und wacht am Mülleimer auf. Jede Fahrt hebt den Pegel,
## Leben, Punkte und Kleidung bleiben, wie sie waren. Die Bilder der Fahrt stellt die Fahrtbuehne.

const AUFWACHEN := ["muelleimer_vorplatz", "muelleimer_imbiss"]
## Herzschläge je Sekunde beim Pulver, so schnell wie in filmfahrt.gdshader
const HERZ := 1.6

var platz: Aufwachort

var _halter: SubViewportContainer
var _buehne: Fahrtbuehne
var _kamera: Camera3D
var _toene: Array = []
var _teil := 0
var _bild: Viewport
var _musik := ""
var _klang := []


func _init() -> void:
	super()
	kennung = "maria"


static func _wert(name_: String) -> float:
	return Werte.zahl("szenen", "maria." + name_)


func _spiele() -> void:
	schwarz(1.0)
	var f := Spiel.fistus
	f.brich_ab()
	_musik = Ton.musikstueck
	var bus := AudioServer.get_bus_index("Musik")
	_klang = [AudioServer.is_bus_effect_enabled(bus, 0), (AudioServer.get_bus_effect(bus, 0) as AudioEffectLowPassFilter).cutoff_hz]
	Ton.musik("")
	Ton.spiele("autotuer")
	_halter = SubViewportContainer.new()
	_halter.set_anchors_preset(Control.PRESET_FULL_RECT)
	# Genau zwischen die schwarzen Balken, damit kein Teil des Bilds verdeckt ist
	_halter.anchor_top = 0.12
	_halter.anchor_bottom = 0.88
	_halter.stretch = true
	_halter.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_halter.visible = false
	var sicht := ShaderMaterial.new()
	sicht.shader = load("res://shader/filmfahrt.gdshader")
	_halter.material = sicht
	flaeche.add_child(_halter)
	flaeche.move_child(_halter, 1)
	var film := SubViewport.new()
	film.own_world_3d = true
	_halter.add_child(film)
	_buehne = Fahrtbuehne.new()
	film.add_child(_buehne)
	var stufe: String = Einstellungen.werte.grafikstufe
	if Aufruf.nimmt_auf() or not Aufruf.wert("stufe").is_empty():
		stufe = Grafikstufe.startwert()
	Grafikstufe.anwenden(stufe, _buehne, _buehne.umwelt)
	_buehne.umwelt.volumetric_fog_enabled = false
	# Während der Fahrt braucht niemand das Bild vom Vorplatz
	_bild = f.get_viewport()
	_bild.disable_3d = true
	_plane_toene()


## [Sekunde, was]. Vor dem Radio nur Motor und Reifen.
func _plane_toene() -> void:
	var b := func(e: String) -> float: return _wert("ab_" + e)
	var an: float = b.call("radio") + _wert("radio_an")
	var ge := func(name_: String, gruppe := "trinken") -> Callable: return func() -> void: Ton.spiele(name_, null, gruppe)
	var st := func(name_: String) -> Callable: return func() -> void: Ton.spiele(name_, null, "stimmen", "Stimmen")
	_toene = [
		[0.35, ge.call("motor_start", "kampf")],
		[b.call("strasse") - 0.1, func() -> void: Ton.schleife("motor_innen", _halter, "Umgebung", 0.0, 8.0)],
		[an - 0.45, ge.call("radio_rauschen", "kampf")],
		[an, _radio_an],
		[an + 0.7, st.call("frau_jubeln")],
		[b.call("wippen") + 1.5, st.call("fistus_lachen")],
		[b.call("flasche") + 0.35, ge.call("flasche_ploppt")],
		[b.call("flasche") + 0.95, ge.call("gluckern")],
		[b.call("flasche") + 2.3, st.call("fistus_ruelpsen")],
		[b.call("dose") + 0.42, ge.call("dose_zischt")],
		[b.call("dose") + 1.05, ge.call("gluckern")],
		[b.call("dose") + 1.7, st.call("frau_lachen")],
		[b.call("dose") + 2.2, ge.call("dose_zerknuellt")],
		[b.call("joint") + 0.35, ge.call("feuerzeug")],
		[b.call("joint") + 0.75, ge.call("joint_ziehen")],
		[b.call("joint") + 1.4, func() -> void: Ton.musik_tempo(_wert("zeitlupe"))],
		[b.call("joint") + 2.1, st.call("frau_lachen")],
		[b.call("seite") + 0.3, st.call("fistus_husten")],
		[b.call("seite") + 1.8, ge.call("platschen")],
		[b.call("pillen") + 0.2, ge.call("pillen_klappern")],
		[b.call("pillen") + 1.0, func() -> void: Ton.musik_tempo(1.0)],
		[b.call("pillen") + 2.2, ge.call("kauen")],
		[b.call("linien") + 1.6, ge.call("schniefen")],
		[b.call("nase") + 0.1, ge.call("schniefen")],
		[b.call("nase") + 1.0, st.call("fistus_luftholen")],
		[b.call("pilze") + 0.2, ge.call("tuete_raschelt")],
		[b.call("pilze") + 1.3, ge.call("kauen")],
		[b.call("pilze") + 2.0, st.call("fistus_wuergen")],
		[b.call("trip") + 0.1, func() -> void: Ton.musikfilter(_wert("trip_hoehen"))],
		[b.call("trip") + 0.6, st.call("fistus_kichern")],
		[b.call("trip") + 3.0, st.call("frau_lachen")],
		[b.call("feier"), func() -> void: Ton.musikfilter(_wert("radio_hoehen"))],
		[b.call("feier") + 0.2, func() -> void: Ton.erzaehle("fistus", Texte.text("szene.maria_feier"))],
		[b.call("feier") + 1.4, st.call("frau_lachen")],
		[b.call("kippt") + 0.5, st.call("fistus_seufzen")],
		[b.call("schwarz") + 0.1, _radio_aus],
		[b.call("schwarz") + 0.3, ge.call("autotuer", "kampf")],
		[b.call("schwarz") + 0.7, ge.call("muelleimer_kippt", "kampf")],
	]
	# Das Herz schlägt im selben Takt, in dem sich das Bild verengt
	var schlag := ceilf((b.call("linien") + 2.2) * HERZ)
	while schlag / HERZ < b.call("pilze") + 0.5:
		_toene.append([schlag / HERZ, ge.call("herzschlag")])
		schlag += 1.0
	_toene.sort_custom(func(x: Array, y: Array) -> bool: return x[0] < y[0])


func _radio_an() -> void:
	Ton.musikfilter(_wert("radio_hoehen"))
	Ton.musik("ingo", 9)


func _radio_aus() -> void:
	Ton.musik("")
	for s in _halter.get_children():
		if s is AudioStreamPlayer:
			s.stop()


func _schritt(_delta: float) -> void:
	while not _toene.is_empty() and zeit >= _toene[0][0]:
		(_toene.pop_front()[1] as Callable).call()
	if zeit < _buehne.ende():
		if zeit >= _wert("ab_strasse"):
			_fahre()
	elif zeit < _wert("ab_aufwachen"):
		schwarz(1.0)
		_halter.visible = false
	elif zeit < _wert("ende"):
		_wache_auf()
	else:
		ende()


func _fahre() -> void:
	schwarz(1.0 - smoothstep(0.0, 0.5, zeit - _wert("ab_strasse")))
	_halter.visible = true
	_buehne.stelle(zeit)
	var m: ShaderMaterial = _halter.material
	for w: String in Fahrtbuehne.MITTEL:
		m.set_shader_parameter(w, _buehne.wirkt[w])
	m.set_shader_parameter("lider", _buehne.lider)
	m.set_shader_parameter("uhr", zeit)


## Erst von außen, dann mit seinen Augen, dann steht er
func _wache_auf() -> void:
	if _teil == 0:
		_teil = 1
		_bild.disable_3d = false
		_halter.visible = false
		_stelle_platz()
		_kamera = Camera3D.new()
		_kamera.process_mode = Node.PROCESS_MODE_ALWAYS
		add_child(_kamera)
		_kamera.make_current()
		platz.zeige_von_aussen(_kamera)
		Ton.stimme(Spiel.fistus, "schnarchen")
	if zeit < _wert("ab_aufstehen"):
		schwarz(1.0 - smoothstep(0.0, 0.6, zeit - _wert("ab_aufwachen")))
		return
	if _teil == 1:
		_teil = 2
		platz.zeige_von_innen(_kamera)
		Ton.stimme(Spiel.fistus, "stoehnen" if Ton.gibt_es("fistus_stoehnen") else "jammern")
	platz.befreie(_kamera, clampf((zeit - _wert("ab_aufstehen")) / (_wert("ende") - _wert("ab_aufstehen")), 0.0, 1.0))


## Am Mülleimer auf dem Vorplatz. Brennt es dort, am anderen.
func _stelle_platz() -> void:
	var ort: String = AUFWACHEN[1] if Aufwachort.brennt(Spiel.zone, AUFWACHEN[0]) and not Aufwachort.brennt(Spiel.zone, AUFWACHEN[1]) else AUFWACHEN[0]
	platz = Aufwachort.neu(ort, Spiel.zone)
	add_child(platz)
	platz.stelle_auf()


func _raeume_ton() -> void:
	if _klang.is_empty():
		return
	Ton.musik_tempo(1.0)
	Ton.musikfilter(_klang[1] if _klang[0] else 0.0)
	Ton.musik(_musik)
	_klang = []


## Gilt auch beim Überspringen: Er steht am Mülleimer und hat mehr Pegel, sonst ist alles wie vorher.
func _ergebnis() -> void:
	_bild.disable_3d = false
	_raeume_ton()
	Spiel.koerper.pegel = minf(Spiel.koerper.pegel + _wert("pegel"), Werte.zahl("fistus", "pegel.hoechstens"))
	if platz == null:
		_stelle_platz()
	platz.raeume_auf()
	var f := Spiel.fistus
	f.global_position = platz.freier_boden()
	f.rotation.y = platz.blick
	f.neigung = 0.0
	f.velocity = Vector3.ZERO
	f.kamera.make_current()


## Verlässt jemand das Spiel mitten in der Fahrt, bleibt nichts verstellt.
func _exit_tree() -> void:
	if is_instance_valid(_bild):
		_bild.disable_3d = false
	_raeume_ton()
