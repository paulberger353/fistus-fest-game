extends Node
## Spielt Geräusche, Stimmen und Musik und baut die Audiobusse:
## Summe mit Begrenzer, darunter Musik, Geraeusche, Stimmen, Umgebung.

const TAKTE := {"techno": 132.0, "techno_kampf": 144.0, "techno_schlaegerei": 150.0, "jazz": 92.0, "ingo": 140.0,
	"trip": 120.0, "suche": 72.0, "refrain": 72.0, "cancan": 120.0, "cancan_schleife": 120.0}
const EINMALIG := ["refrain", "cancan"]
const WEIT := ["muelleimer", "tisch", "dixi", "buffet", "box", "turm", "holztor", "kisten", "lastenrad", "pyro", "metall", "menge", "feuer"]

var musikstueck := ""
var _fassungen := {}
var _spieler: Array[AudioStreamPlayer] = []
var _aktiv := 0
var _dateien := {}
var _raum: Array[Node] = []
var _regler := Vector2(0.8, 0.8)
var _leiser := 0.0
var _stumm := false


func _enter_tree() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	# Der Testlauf hört nichts, das Laden der Töne kostet dort nur Zeit
	_stumm = DisplayServer.get_name() == "headless"
	for n: String in ["Musik", "Geraeusche", "Stimmen", "Umgebung"]:
		if AudioServer.get_bus_index(n) < 0:
			AudioServer.add_bus()
			AudioServer.set_bus_name(AudioServer.bus_count - 1, n)
			AudioServer.set_bus_send(AudioServer.bus_count - 1, "Master")
	if AudioServer.get_bus_effect_count(0) == 0:
		var g := AudioEffectHardLimiter.new()
		g.ceiling_db = -1.0
		AudioServer.add_bus_effect(0, g)
	var bus := AudioServer.get_bus_index("Musik")
	if AudioServer.get_bus_effect_count(bus) == 0:
		AudioServer.add_bus_effect(bus, AudioEffectLowPassFilter.new())
		var v := AudioEffectDistortion.new()
		v.mode = AudioEffectDistortion.MODE_OVERDRIVE
		v.drive = 0.35
		AudioServer.add_bus_effect(bus, v)
	musikfilter(0.0)
	blechern(false)
	_verzeichne("res://ton/")
	_verzeichne("res://ton/stimme/")


func _ready() -> void:
	for i in 2:
		var s := AudioStreamPlayer.new()
		s.bus = "Musik"
		add_child(s)
		_spieler.append(s)


func _process(delta: float) -> void:
	if _leiser > 0.0:
		_leiser -= delta
		if _leiser <= 0.0:
			_wende_regler_an()


func _verzeichne(ordner: String) -> void:
	for d in ResourceLoader.list_directory(ordner):
		if d.ends_with(".wav") or d.ends_with(".ogg"):
			var name_ := d.get_basename()
			_dateien[name_] = ordner + d
			var teile := name_.rsplit("_", true, 1)
			var stamm := teile[0] if teile.size() == 2 and teile[1].is_valid_int() else name_
			_fassungen.get_or_add(stamm, []).append(name_)


func gibt_es(name_: String) -> bool:
	return _fassungen.has(name_)


func setze_regler(musik_: float, geraeusche: float) -> void:
	_regler = Vector2(musik_, geraeusche)
	_wende_regler_an()


func _wende_regler_an() -> void:
	var ab := Werte.zahl("ton", "musik.leiser_db") if _leiser > 0.0 else 0.0
	_bus("Musik", _regler.x, Werte.zahl("ton", "gruppen.musik_db") + ab)
	_bus("Geraeusche", _regler.y, 0.0)
	_bus("Stimmen", _regler.y, Werte.zahl("ton", "gruppen.stimmen_db"))
	_bus("Umgebung", _regler.y, Werte.zahl("ton", "gruppen.umgebung_db"))


func _bus(name_: String, regler: float, db: float) -> void:
	var i := AudioServer.get_bus_index(name_)
	AudioServer.set_bus_mute(i, regler <= 0.001)
	AudioServer.set_bus_volume_db(i, linear_to_db(maxf(regler, 0.001)) + db)


## Geräusch abspielen. Ohne Ort überall gleich laut, sonst räumlich an der Stelle.
func spiele(name_: String, ort: Variant = null, gruppe := "kampf", bus := "Geraeusche") -> void:
	if not _fassungen.has(name_):
		push_warning("Geräusch fehlt: " + name_)
		return
	if _stumm:
		return
	var liste: Array = _fassungen[name_]
	var strom: AudioStream = load(_dateien[liste[randi() % liste.size()]])
	var db := Werte.zahl("ton", "gruppen.%s_db" % gruppe) if bus == "Geraeusche" else 0.0
	var abweichung := Werte.zahl("ton", "hoerweite.tonhoehe")
	var s: Node
	if ort is Vector3:
		_raum = _raum.filter(func(n: Variant) -> bool: return is_instance_valid(n))
		if _raum.size() >= int(Werte.zahl("ton", "hoerweite.gleichzeitig")):
			return
		s = AudioStreamPlayer3D.new()
		var weit := WEIT.any(func(w: String) -> bool: return name_.begins_with(w))
		s.max_distance = Werte.zahl("ton", "hoerweite.weit" if weit else "hoerweite.normal")
		s.unit_size = 4.0
		_raum.append(s)
	else:
		s = AudioStreamPlayer.new()
	s.stream = strom
	s.bus = bus
	s.volume_db = db
	s.pitch_scale = 1.0 + randf_range(-abweichung, abweichung)
	add_child(s)
	if ort is Vector3:
		s.global_position = ort
	s.finished.connect(s.queue_free)
	s.play()


## Laut einer Figur, etwa „schmerz" oder „ausholen". Hat ihre Stimme den Laut nicht, bleibt sie still.
func stimme(wer: Node, was: String) -> void:
	var name_ := "%s_%s" % [wer.stimme if wer and "stimme" in wer else "fistus", was]
	if _fassungen.has(name_):
		spiele(name_, wer.global_position if wer is Kaempfer else null, "stimmen", "Stimmen")


## Gebrabbel zu einer Sprechblase, Zeichen wie *rülps* lösen das passende Geräusch aus
func rede(wer: Node, text: String) -> void:
	for z: Array in [["*rülps*", "ruelpsen"], ["*hicks*", "hicksen"], ["*würg*", "wuergen"], ["*schmatz*", "schmatzen"]]:
		if z[0] in text:
			stimme(wer, z[1])
			return
	stimme(wer, "brabbeln")


## Umgebungsgeräusch als Schleife, hängt an einem Knoten und endet mit ihm
func schleife(name_: String, an: Node, bus := "Umgebung") -> void:
	if _stumm or not _fassungen.has(name_):
		return
	var strom: AudioStream = load(_dateien[_fassungen[name_][0]]).duplicate()
	_mache_schleife(strom)
	var s: Node = AudioStreamPlayer3D.new() if an is Node3D and not an is Zone else AudioStreamPlayer.new()
	s.stream = strom
	s.bus = bus
	an.add_child(s)
	s.play()


static func _mache_schleife(strom: AudioStream) -> void:
	if strom is AudioStreamOggVorbis:
		strom.loop = true
	elif strom is AudioStreamWAV:
		strom.loop_mode = AudioStreamWAV.LOOP_FORWARD
		strom.loop_end = int(strom.get_length() * strom.mix_rate)


## Wechselt die Musik mit Überblendung. Technofassungen laufen beim selben Takt weiter.
func musik(name_: String, ab_takt := 0) -> void:
	if name_ == musikstueck:
		return
	var alt := musikstueck
	musikstueck = name_
	if _stumm:
		return
	var blende := Werte.zahl("ton", "musik.blende")
	var weg := _spieler[_aktiv]
	var stelle := 0.0
	if alt.begins_with("techno") and name_.begins_with("techno") and weg.playing:
		stelle = weg.get_playback_position() * TAKTE[alt] / TAKTE[name_]
	elif ab_takt > 1:
		stelle = (ab_takt - 1) * 240.0 / TAKTE[name_]
	if weg.playing:
		var t := create_tween()
		t.tween_property(weg, "volume_db", -60.0, blende)
		t.tween_callback(weg.stop)
	if name_.is_empty():
		return
	_aktiv = 1 - _aktiv
	var neu := _spieler[_aktiv]
	neu.stream = load("res://musik/%s.ogg" % name_)
	if not name_ in EINMALIG:
		_mache_schleife(neu.stream)
	neu.volume_db = 0.0
	neu.pitch_scale = 1.0
	neu.play(stelle)


func musik_tempo(faktor: float) -> void:
	_spieler[_aktiv].pitch_scale = faktor


## Dämpft die Musik hinter Wänden, 0 heißt offen
func musikfilter(grenze: float) -> void:
	var bus := AudioServer.get_bus_index("Musik")
	AudioServer.set_bus_effect_enabled(bus, 0, grenze > 0.0)
	if grenze > 0.0:
		AudioServer.get_bus_effect(bus, 0).cutoff_hz = grenze


## Nach dem Fall des Lautsprecherturms klingt die Musik verzerrt
func blechern(an: bool) -> void:
	AudioServer.set_bus_effect_enabled(AudioServer.get_bus_index("Musik"), 1, an)


## Musik für einige Sekunden leiser, solange ein Boss spricht
func mach_leiser(dauer: float) -> void:
	_leiser = maxf(_leiser, dauer)
	_wende_regler_an()
