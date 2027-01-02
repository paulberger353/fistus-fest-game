extends Node
## Spielt Geräusche, Stimmen und Musik und baut die Audiobusse:
## Summe mit Begrenzer, darunter Musik, Geraeusche, Stimmen, Umgebung.

const TAKTE := {"techno": 132.0, "techno_kampf": 144.0, "techno_schlaegerei": 150.0, "jazz": 92.0, "ingo": 140.0,
	"trip": 120.0, "suche": 72.0, "refrain": 72.0, "cancan": 120.0, "cancan_schleife": 120.0}
const EINMALIG := ["refrain", "cancan"]
## Stimmen, die überall gleich laut sind
const UEBERALL := ["fistus", "riesenkopf"]
const WEIT := ["muelleimer", "tisch", "dixi", "buffet", "box", "turm", "holztor", "kisten", "lastenrad", "pyro", "metall", "menge", "feuer"]

var musikstueck := ""
var _fassungen := {}
var _spieler: Array[AudioStreamPlayer] = []
var _aktiv := 0
var _dateien := {}
var _stroeme := {}
var _raum: Array[Node] = []
var _regler := Vector2(0.8, 0.8)
var _leiser := 0.0
var _lauter := 0.0
var _naeher := 0.0
var _stumm := false
## Wer gerade spricht: Knoten -> rest, spieler, letzte, laenge, hoehe, db
var _reden := {}
var _wand: AudioStreamPlayer
## Zuletzt gespielte Fassung je Name
var _zuletzt := {}
## Wer gerade einen Laut macht: Figur -> [Laut, Beginn in s, Länge in s]
var _laute := {}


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
	for n: String in ["Geraeusche", "Umgebung", "Stimmen"]:
		_daempfe_hoehen(n)
	_baue_stimmbus("Mikrofon", 300.0, 3400.0, 0.25)
	_baue_stimmbus("Megafon", 600.0, 2800.0, 0.55)
	_baue_hallbus()
	_verzeichne("res://ton/")
	_verzeichne("res://ton/stimme/")
	eigene_stimmen(OS.get_executable_path().get_base_dir() + "/stimme/")


func _ready() -> void:
	# Vorab im Hintergrund laden, sonst hakt das Bild beim ersten Geräusch
	if not _stumm:
		for n: String in _dateien:
			if _dateien[n].begins_with("res://"):
				ResourceLoader.load_threaded_request(_dateien[n])
	for i in 2:
		var s := AudioStreamPlayer.new()
		s.bus = "Musik"
		add_child(s)
		_spieler.append(s)


## Nimmt schrillen Tönen die Spitze: Höhen leiser, darüber ganz weg
func _daempfe_hoehen(name_: String) -> void:
	var bus := AudioServer.get_bus_index(name_)
	if AudioServer.get_bus_effect_count(bus) > 0:
		return
	var h := AudioEffectHighShelfFilter.new()
	h.cutoff_hz = Werte.zahl("ton", "hoehen.ab_stimme" if name_ == "Stimmen" else "hoehen.ab")
	h.gain = Werte.zahl("ton", "hoehen.staerke")
	AudioServer.add_bus_effect(bus, h)
	var t := AudioEffectLowPassFilter.new()
	t.cutoff_hz = Werte.zahl("ton", "hoehen.ende")
	AudioServer.add_bus_effect(bus, t)


## Ein Bus für verstärkte Stimmen: nur die Mitten, dazu Verzerrung
func _baue_stimmbus(name_: String, von: float, bis: float, verzerrt: float) -> void:
	if AudioServer.get_bus_index(name_) >= 0:
		return
	AudioServer.add_bus()
	var bus := AudioServer.bus_count - 1
	AudioServer.set_bus_name(bus, name_)
	AudioServer.set_bus_send(bus, "Stimmen")
	var tief := AudioEffectHighPassFilter.new()
	tief.cutoff_hz = von
	AudioServer.add_bus_effect(bus, tief)
	var v := AudioEffectDistortion.new()
	v.mode = AudioEffectDistortion.MODE_OVERDRIVE
	v.drive = verzerrt
	AudioServer.add_bus_effect(bus, v)
	var hoch := AudioEffectLowPassFilter.new()
	hoch.cutoff_hz = bis
	AudioServer.add_bus_effect(bus, hoch)


## Riesenkopf und Blondie sind trocken aufgenommen, den Nachhall gibt dieser Bus dazu
func _baue_hallbus() -> void:
	if AudioServer.get_bus_index("Hall") >= 0:
		return
	AudioServer.add_bus()
	var bus := AudioServer.bus_count - 1
	AudioServer.set_bus_name(bus, "Hall")
	AudioServer.set_bus_send(bus, "Stimmen")
	var h := AudioEffectReverb.new()
	h.room_size = Werte.zahl("ton", "hall.raum")
	h.damping = Werte.zahl("ton", "hall.daempfung")
	h.wet = Werte.zahl("ton", "hall.anteil")
	h.dry = 0.85
	h.hipass = 0.15
	AudioServer.add_bus_effect(bus, h)


## Aufnahmen aus dem Ordner „stimme" neben der EXE gelten statt der gleichnamigen Dateien im Spiel
func eigene_stimmen(ordner: String) -> int:
	var zahl := 0
	for d in DirAccess.get_files_at(ordner) if DirAccess.dir_exists_absolute(ordner) else PackedStringArray():
		var name_ := d.get_basename()
		if _dateien.has(name_) and d.get_extension().to_lower() in ["wav", "ogg"]:
			_dateien[name_] = ordner + d
			_stroeme.erase(name_)
			zahl += 1
	return zahl


func _process(delta: float) -> void:
	if not _reden.is_empty():
		_rede_weiter(delta)
	if _leiser > 0.0:
		_leiser -= delta
		if _leiser <= 0.0:
			_wende_regler_an()
	if _lauter > 0.0:
		_lauter -= delta
		if _lauter <= 0.0:
			_wende_regler_an()


func _verzeichne(ordner: String) -> void:
	for d in ResourceLoader.list_directory(ordner):
		if d.ends_with(".wav") or d.ends_with(".ogg"):
			var name_ := d.get_basename()
			_dateien[name_] = ordner + d
			var teile := name_.rsplit("_", true, 1)
			var stamm := teile[0] if teile.size() == 2 and teile[1].is_valid_int() else name_
			_fassungen.get_or_add(stamm, []).append(name_)


## Datei zu einem Namen, einmal geladen
func strom(name_: String) -> AudioStream:
	if not _stroeme.has(name_):
		var pfad: String = _dateien[name_]
		if pfad.begins_with("res://"):
			_stroeme[name_] = ResourceLoader.load_threaded_get(pfad) if not _stumm else load(pfad)
		else:
			_stroeme[name_] = AudioStreamOggVorbis.load_from_file(pfad) if pfad.to_lower().ends_with(".ogg") else AudioStreamWAV.load_from_file(pfad)
	return _stroeme[name_]


func gibt_es(name_: String) -> bool:
	return _fassungen.has(name_) or _dateien.has(name_)


func setze_regler(musik_: float, geraeusche: float) -> void:
	_regler = Vector2(musik_, geraeusche)
	_wende_regler_an()


func _wende_regler_an() -> void:
	var ab := Werte.zahl("ton", "musik.leiser_db") if _leiser > 0.0 else 0.0
	if _lauter > 0.0:
		ab += Werte.zahl("ton", "musik.lauter_db")
	_bus("Musik", _regler.x, Werte.zahl("ton", "gruppen.musik_db") + ab + _naeher)
	_bus("Geraeusche", _regler.y, 0.0)
	_bus("Stimmen", _regler.y, Werte.zahl("ton", "gruppen.stimmen_db"))
	_bus("Umgebung", _regler.y, Werte.zahl("ton", "gruppen.umgebung_db"))


func _bus(name_: String, regler: float, db: float) -> void:
	var i := AudioServer.get_bus_index(name_)
	AudioServer.set_bus_mute(i, regler <= 0.001)
	AudioServer.set_bus_volume_db(i, linear_to_db(maxf(regler, 0.001)) + db)


## Geräusch abspielen. Ohne Ort überall gleich laut, sonst räumlich an der Stelle.
## Mit Nummer am Ende, etwa „menge_raunen_2", spielt genau diese Fassung.
func spiele(name_: String, ort: Variant = null, gruppe := "kampf", bus := "Geraeusche", weite := 0.0) -> void:
	if not _fassungen.has(name_) and not _dateien.has(name_):
		push_warning("Geräusch fehlt: " + name_)
		return
	if _stumm:
		return
	var liste: Array = _fassungen.get(name_, [name_])
	var db := (Werte.zahl("ton", "gruppen.%s_db" % gruppe) if bus == "Geraeusche" else 0.0) + Werte.zahl_oder("ton", "anhebung." + name_, 0.0)
	var abweichung := Werte.zahl("ton", "hoerweite.tonhoehe")
	var s := _spieler_fuer(name_, ort, weite)
	if s == null:
		return
	s.stream = strom(waehle_fassung(name_))
	s.bus = bus
	s.volume_db = db
	s.pitch_scale = 1.0 + randf_range(-abweichung, abweichung)
	s.play()


## Eine Fassung zu einem Namen, nie dieselbe zweimal direkt hintereinander
func waehle_fassung(name_: String) -> String:
	var liste: Array = _fassungen.get(name_, [name_])
	var i := randi() % liste.size()
	if liste.size() > 1 and liste[i] == _zuletzt.get(name_, ""):
		i = (i + 1 + randi() % (liste.size() - 1)) % liste.size()
	_zuletzt[name_] = liste[i]
	return liste[i]


## Laut, den die Figur gerade macht: [was, Anteil von 0 bis 1], leer ohne Laut
func laut(wer: Node) -> Array:
	var l: Array = _laute.get(wer, [])
	if l.is_empty():
		return []
	var anteil: float = (Time.get_ticks_msec() * 0.001 - l[1]) / maxf(l[2], 0.1)
	if anteil >= 1.0:
		_laute.erase(wer)
		return []
	return [l[0], anteil]


## Neuer Spieler am Ort oder überall. Räumlich gibt es nur eine begrenzte Zahl, null heißt: kein Platz.
func _spieler_fuer(name_: String, ort: Variant, weite := 0.0) -> Node:
	var s: Node
	if ort is Vector3:
		_raum = _raum.filter(func(n: Variant) -> bool: return is_instance_valid(n))
		if _raum.size() >= int(Werte.zahl("ton", "hoerweite.gleichzeitig")):
			return null
		s = AudioStreamPlayer3D.new()
		var weit := WEIT.any(func(w: String) -> bool: return name_.begins_with(w))
		s.max_distance = weite if weite > 0.0 else Werte.zahl("ton", "hoerweite.weit" if weit else "hoerweite.normal")
		s.unit_size = 4.0
		_raum.append(s)
	else:
		s = AudioStreamPlayer.new()
	add_child(s)
	if ort is Vector3:
		s.global_position = ort
	s.finished.connect(s.queue_free)
	return s


## Brabbelt diese Figur gerade?
func redet(wer: Node) -> bool:
	return _reden.has(wer)


## Laut einer Figur, etwa „schmerz" oder „ausholen". Hat ihre Stimme den Laut nicht, bleibt sie still.
func stimme(wer: Node, was: String) -> void:
	var name_ := "%s_%s" % [stimme_von(wer), was]
	if not _fassungen.has(name_):
		# Der Dauerraucher hat keine eigenen Laute
		name_ = "mann_tief_" + was
		if stimme_von(wer) != "raucher" or not _fassungen.has(name_):
			return
	# Wer schreit, brabbelt nicht zugleich weiter
	if _reden.has(wer):
		_schweige(wer)
	spiele(name_, _mund(wer), "stimmen", bus_fuer(wer))
	var fassung: String = _zuletzt.get(name_, _fassungen[name_][0])
	_laute[wer] = [was, Time.get_ticks_msec() * 0.001, strom(fassung).get_length()]


func stimme_von(wer: Node) -> String:
	return wer.stimme if wer and "stimme" in wer else "fistus"


## Udo spricht durchs Mikrofon, Greta durchs Megafon, solange sie stehen. Sein Riesenkopf hallt.
func bus_fuer(wer: Node) -> String:
	if stimme_von(wer) == "riesenkopf":
		return "Hall"
	# Am Wandmikrofon im Backstage und aus dessen Lautsprecher
	if wer and wer.has_meta("mikrofon"):
		return "Mikrofon"
	if wer is Kaempfer and not wer.liegt:
		match wer.stimme:
			"ingo": return "Mikrofon"
			"runa": return "Megafon"
	return "Stimmen"


## Woher eine Stimme kommt. Ohne Ort ist sie überall gleich laut.
func _mund(wer: Node) -> Variant:
	if not wer is Node3D or stimme_von(wer) in UEBERALL:
		return null
	return wer.kopf() if wer.has_method("kopf") else wer.global_position + Vector3.UP * 1.6


## Spricht den Satz einer Sprechblase. satz ist der Text ohne Lallen, nach ihm richtet sich die Aufnahme.
## Ohne Aufnahme gibt es Gebrabbel, so lang wie der Satz. Zeichen wie *rülps* lösen das passende Geräusch aus.
func rede(wer: Node, text: String, dauer := 0.0, satz := "") -> void:
	var aufnahme := Sprecher.aufnahme(wer, satz if not satz.is_empty() else text)
	if aufnahme:
		_sprich(wer, aufnahme, text)
		return
	for z: Array in [["*rülps*", "ruelpsen"], ["*hicks*", "hicksen"], ["*würg*", "wuergen"]]:
		if z[0] in text and _fassungen.has("%s_%s" % [stimme_von(wer), z[1]]):
			stimme(wer, z[1])
			return
	if "*schmatz*" in text:
		spiele("paar_schmatzen", _mund(wer), "stimmen", "Stimmen")
		return
	_schweige(wer)
	if wer == null or not _fassungen.has(stimme_von(wer) + "_brabbeln"):
		return
	var gross := text.length() > 3 and text == text.to_upper() and text != text.to_lower()
	var hoehe: float = wer.stimmhoehe if "stimmhoehe" in wer else 1.0
	if gross:
		hoehe *= Werte.zahl("ton", "rede.gross_hoehe")
	elif wer is Fistus and Spiel.koerper and Spiel.koerper.pegel >= Werte.zahl("ton", "rede.lahm_ab"):
		hoehe *= Werte.zahl("ton", "rede.lahm")
	var blase := dauer if dauer > 0.0 else Sprechblasen.dauer_fuer(text)
	var noetig := minf(text.length() / Werte.zahl("ton", "rede.zeichen"), blase)
	_reden[wer] = {"rest": blase, "noetig": noetig, "spieler": null, "letzte": "", "hoehe": hoehe,
		"db": Werte.zahl("ton", "rede.gross_db") if gross else 0.0, "wer": wer}
	_rede_weiter(0.0)


func _sprich(wer: Node, aufnahme: AudioStream, text: String) -> void:
	_schweige(wer)
	var gross := text.length() > 3 and text == text.to_upper() and text != text.to_lower()
	var hoehe := satzhoehe(wer)
	var s: Node = null
	if not _stumm:
		s = _spieler_fuer("rede", _mund(wer))
		if s == null:
			return
		s.stream = aufnahme
		s.bus = bus_fuer(wer)
		s.volume_db = Werte.zahl("ton", "rede.gross_db") if gross else 0.0
		s.pitch_scale = hoehe
		s.play()
	_reden[wer] = {"rest": aufnahme.get_length() / hoehe, "noetig": 0.0, "spieler": s, "letzte": "", "hoehe": hoehe, "db": 0.0, "wer": wer, "satz": true}


## Ein Satz ohne Figur im Raum, etwa in einer Szene. Gibt zurück, ob es die Aufnahme gibt.
func erzaehle(stimme_: String, satz: String, bus := "Stimmen") -> bool:
	var a := Sprecher.hole(stimme_, satz)
	if a and not _stumm:
		var s: AudioStreamPlayer = _spieler_fuer("rede", null)
		s.stream = a
		s.bus = bus
		s.play()
	return a != null


## Länge einer Aufnahme ohne Figur, 0 ohne Aufnahme
func satzlaenge(stimme_: String, satz: String) -> float:
	var a := Sprecher.hole(stimme_, satz)
	return a.get_length() if a else 0.0


## Tempo und Tonhöhe, mit denen eine Figur ihre Aufnahmen spricht
func satzhoehe(wer: Node) -> float:
	var hoehe: float = Sprecher.hoehe(wer) * (wer.stimmhoehe if "stimmhoehe" in wer else 1.0)
	if wer is Fistus and Spiel.koerper and Spiel.koerper.pegel >= Werte.zahl("ton", "rede.lahm_ab"):
		hoehe *= Werte.zahl("ton", "rede.lahm_satz")
	return hoehe


## Länge der Aufnahme in Sekunden, 0 ohne Aufnahme
func satzdauer(wer: Node, satz: String) -> float:
	var a := Sprecher.aufnahme(wer, satz)
	return a.get_length() / satzhoehe(wer) if a else 0.0


## Fassung, deren Länge am besten zu den noch nötigen Sekunden passt, nie zweimal dieselbe hintereinander
func waehle_rede(wer_stimme: String, sekunden: float, letzte := "") -> String:
	var bester := ""
	var abstand := INF
	for n: String in _fassungen.get(wer_stimme + "_brabbeln", []):
		var a := absf(strom(n).get_length() - sekunden) + randf() * 0.35
		if n != letzte and a < abstand:
			abstand = a
			bester = n
	return bester


func _rede_weiter(delta: float) -> void:
	for wer: Variant in _reden.keys():
		var r: Dictionary = _reden[wer]
		r.rest -= delta
		if not is_instance_valid(wer) or wer is Kaempfer and wer.liegt and r.spieler == null:
			_schweige(wer)
			continue
		if is_instance_valid(r.spieler) and r.spieler.playing:
			if r.spieler is AudioStreamPlayer3D:
				r.spieler.global_position = _mund(wer)
			continue
		if r.has("satz") and _stumm and r.rest > 0.0:
			continue
		if r.noetig < 0.3 or r.rest < Werte.zahl("ton", "rede.rest") and not r.letzte.is_empty():
			_reden.erase(wer)
			continue
		if _stumm:
			if r.rest <= 0.0:
				_reden.erase(wer)
			continue
		var name_ := waehle_rede(stimme_von(wer), minf(r.noetig, maxf(r.rest, 0.6)), r.letzte)
		var s := _spieler_fuer(name_, _mund(wer))
		if name_.is_empty() or s == null:
			_reden.erase(wer)
			continue
		s.stream = strom(name_)
		s.bus = bus_fuer(wer)
		s.volume_db = r.db
		s.pitch_scale = r.hoehe
		s.play()
		r.noetig -= s.stream.get_length() / r.hoehe
		r.letzte = name_
		r.spieler = s


## Bewegt er gerade den Mund? Ohne Ton zählt die Länge des Satzes.
func spricht(wer: Node) -> bool:
	return _reden.has(wer)


## Alle Sätze enden sofort, etwa wenn eine Szene beginnt
func schweigt() -> void:
	for wer: Variant in _reden.keys():
		_schweige(wer)


func _schweige(wer: Variant) -> void:
	var r: Dictionary = _reden.get(wer, {})
	if not r.is_empty() and is_instance_valid(r.spieler):
		r.spieler.queue_free()
	_reden.erase(wer)


## Umgebungsgeräusch als Schleife, hängt an einem Knoten und endet mit ihm
## Ein Dauerton, dessen Lautstärke und Höhe der Aufrufer selbst führt. Er endet mit seinem Knoten.
func dauerton(name_: String, an: Node3D, bus := "Geraeusche") -> AudioStreamPlayer3D:
	if _stumm or not _fassungen.has(name_):
		return null
	var s := AudioStreamPlayer3D.new()
	s.stream = strom(_fassungen[name_][0]).duplicate()
	_mache_schleife(s.stream)
	s.bus = bus
	s.volume_db = -60.0
	s.process_mode = Node.PROCESS_MODE_ALWAYS
	an.add_child(s)
	s.play()
	return s


func schleife(name_: String, an: Node, bus := "Umgebung", weite := 0.0, db := 0.0) -> void:
	if _stumm or not _fassungen.has(name_):
		return
	var schleifend: AudioStream = strom(_fassungen[name_][0]).duplicate()
	_mache_schleife(schleifend)
	var s: Node = AudioStreamPlayer3D.new() if an is Node3D and not an is Zone else AudioStreamPlayer.new()
	s.stream = schleifend
	if s is AudioStreamPlayer3D and weite > 0.0:
		s.max_distance = weite
	s.bus = bus
	s.volume_db = db
	an.add_child(s)
	s.play()


static func _mache_schleife(s: AudioStream) -> void:
	if s is AudioStreamOggVorbis:
		s.loop = true
	elif s is AudioStreamWAV:
		s.loop_mode = AudioStreamWAV.LOOP_FORWARD
		s.loop_end = int(s.get_length() * s.mix_rate)


## Wechselt die Musik mit Überblendung. Technofassungen laufen beim selben Takt weiter.
func musik(name_: String, ab_takt := 0) -> void:
	if name_ == musikstueck:
		return
	var alt := musikstueck
	musikstueck = name_
	durch_die_wand("")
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


## Schlag des Technos seit Beginn des Stücks, −1 ohne Musik. Den Takt gibt die Abspielposition vor.
func schlag() -> int:
	if not TAKTE.has(musikstueck) or _spieler.is_empty() or not _spieler[_aktiv].playing:
		return -1
	return int((_spieler[_aktiv].get_playback_position() + AudioServer.get_time_since_last_mix()) * TAKTE[musikstueck] / 60.0)


## Zweites Stück leise durch die Wand, etwa der Techno im Backstage. Leer beendet es.
func durch_die_wand(name_: String) -> void:
	if _wand:
		_wand.queue_free()
		_wand = null
	if name_.is_empty() or _stumm:
		return
	if AudioServer.get_bus_index("Wand") < 0:
		AudioServer.add_bus()
		AudioServer.set_bus_name(AudioServer.bus_count - 1, "Wand")
		AudioServer.set_bus_send(AudioServer.bus_count - 1, "Musik")
		var t := AudioEffectLowPassFilter.new()
		t.cutoff_hz = Werte.zahl("ton", "raum.backstage")
		AudioServer.add_bus_effect(AudioServer.bus_count - 1, t)
	_wand = AudioStreamPlayer.new()
	_wand.stream = load("res://musik/%s.ogg" % name_)
	_mache_schleife(_wand.stream)
	_wand.volume_db = Werte.zahl("ton", "raum.backstage_db")
	_wand.bus = "Wand"
	add_child(_wand)
	_wand.play()


## Hebt die Musik an, etwa den Bass am Notausgang
func musik_naeher(db: float) -> void:
	if not is_equal_approx(db, _naeher):
		_naeher = db
		_wende_regler_an()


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


## Musik für einige Sekunden lauter, etwa wenn es Maurice erwischt. Die Summe hat einen Begrenzer.
func mach_lauter(dauer: float) -> void:
	_lauter = maxf(_lauter, dauer)
	_wende_regler_an()


func ist_lauter() -> bool:
	return _lauter > 0.0


## Musik für einige Sekunden leiser, solange ein Boss spricht
func mach_leiser(dauer: float) -> void:
	_leiser = maxf(_leiser, dauer)
	_wende_regler_an()
