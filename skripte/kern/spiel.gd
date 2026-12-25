extends Node
## Hält das laufende Spiel zusammen: Zufall, Spielstand, Zonenwechsel, Niederlage und Szenen.

signal zone_fertig(nummer: int)

const ZONEN := 4
const SZENEN := {"zone1": "zone1_draussen", "zone2": "zone2_club", "zone3": "zone3_backstage", "zone4": "zone4_buehne"}

var zufall := RandomNumberGenerator.new()
var stand := Spielstand.new()
var koerper := Koerper.new(stand)
var wertung := Wertung.new(stand, koerper)
var kampf := Kampfleitung.new()
var fistus: Fistus
var zone: Zone
## Was Fistus links in der Hand hält, bleibt beim Zonenwechsel
var hand: Sache
## Was in seinem Mund glüht: „zigarette", „joint" oder nichts. Belegt die Hand nicht, bleibt beim Zonenwechsel
var mund := ""
## Angriffe, deren erster Treffer noch aussteht
var frisch := {}
var szene: Zwischenszene
## Tests und Aufnahmen schreiben nichts
var schreibt := true
var ordner := "user://"
var laedt := false
var pause: Pausenmenue

var _gespeichert := {}
var _gesehen := []
var _dauerhaft_hash := 0
var _seit_schreiben := 0.0
var _fokus_weg := false
var _prueft_angriffe := false
var _sieg_bild := -1
var _stopp := 0.0
var _zeitlupe := 0.0
## Tempo der Zeit, solange nichts anderes sie anhält
var zeitlauf := 1.0
## Minuten, die noch keiner Zone zugeschrieben sind
var _zeit_offen := 0.0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	zufall.randomize()
	if DisplayServer.get_name() != "headless":
		Input.set_custom_mouse_cursor(load("res://bilder/zeiger.png"), Input.CURSOR_ARROW, Vector2(4, 4))
		Input.set_custom_mouse_cursor(load("res://bilder/zeiger_schaum.png"), Input.CURSOR_POINTING_HAND, Vector2(4, 4))
	if Aufruf.testlauf():
		ordner = "user://test/"
	elif Aufruf.hat("selbstlauf"):
		ordner = "user://selbstlauf_%s/" % Aufruf.wert("weg")
	var g: Variant = Speicher.lies_json(ordner + "gesehen.json")
	_gesehen = g if g is Array else []
	Ereignisse.schandtat.connect(_bei_schandtat)
	Ereignisse.konsum.connect(func(was: String) -> void: wertung.konsum(was))
	Ereignisse.liegt.connect(_bei_liegt)
	Ereignisse.treffer.connect(func(_t: Treffer, _z: Node) -> void: kampf.ruhe = 0.0)
	Ereignisse.boss_endet.connect(_bei_sieg)
	Ereignisse.zerstoert.connect(func(k: String, _o: Vector3) -> void: stand.merke(stand.zerstoert, k))
	Ereignisse.fistus_verliert.connect(func() -> void: _verliere.call_deferred())
	Ereignisse.wucht.connect(_bei_wucht)
	_verbinde_koerper()


func _exit_tree() -> void:
	Bewegungen.leeren()
	Sache.leeren()
	Aussehen.leeren()
	Materialien.leeren()
	Blut.leeren()
	Feuer.leeren()
	Flecken.leeren()
	Teilchen.leeren()
	Bau.leeren()
	Kulisse.leeren()
	Konsum.Ballen.leeren()
	Kloschuessel.leeren()


func _verbinde_koerper() -> void:
	koerper.stufe_steigt.connect(func(s: int) -> void:
		Ereignisse.stufe_erreicht.emit(s)
		_prueft_angriffe = true)
	koerper.leben_leer.connect(func() -> void: Ereignisse.fistus_verliert.emit())


func _setze_stand(neuer: Spielstand) -> void:
	stand = neuer
	koerper = Koerper.new(stand)
	koerper.zone = stand.zone
	wertung = Wertung.new(stand, koerper)
	hand = null
	mund = ""
	frisch.clear()
	_verbinde_koerper()


# --- Ablauf ---------------------------------------------------------------

func neues_spiel() -> void:
	_setze_stand(Spielstand.new())
	kampf = Kampfleitung.new()
	await Eroeffnung.new().starte(get_tree().root)
	betrete(1)


## Stand, als wäre Fistus bis zu dieser Zone gekommen, für Aufnahmen und den Testspieler
func setze_uebungsstand(nummer: int) -> void:
	_setze_stand(Spielstand.new())
	stand.zone = nummer
	koerper.zone = nummer
	if nummer > 1:
		stand.dauerhaft.pflichtbier = true
		koerper.pegel = 40.0
		for i in mini(nummer - 1, 3):
			stand.dauerhaft.angriffe.append(["flasche", "kopfnuss", "packen"][i])


## Zone zum ersten Mal betreten: speichern, dann laden. Körperwerte und Hand bleiben.
func betrete(nummer: int) -> void:
	stand.dauerhaft.niederlagen.erase("zone%d" % stand.zone)
	stand.merker.speicher = ""
	stand.zone = nummer
	koerper.zone = nummer
	speichere()
	_lade_zone(nummer)


## Weiterspielen im Menü, Niederlage und „Zone neu starten"
func lade_stand() -> bool:
	if _gespeichert.is_empty() and not lies_stand():
		return false
	var daten := _gespeichert.duplicate(true)
	if stand and laeuft():
		daten.dauerhaft = stand.dauerhaft.duplicate(true)
	var neuer := Spielstand.aus_daten(daten)
	if neuer == null:
		return false
	_setze_stand(neuer)
	koerper.neustart()
	_lade_zone(stand.zone)
	return true


func laeuft() -> bool:
	return zone != null and is_instance_valid(zone)


func _lade_zone(nummer: int) -> void:
	lade_szene("zone%d" % nummer)


## Wechselt die Szene hinter dem Ladebildschirm.
func lade_szene(name_: String) -> void:
	if laedt:
		return
	laedt = true
	kampf = Kampfleitung.new()
	get_tree().paused = true
	var schirm := Ladebildschirm.new()
	schirm.zone = name_.trim_prefix("zone").to_int() if name_ in SZENEN else 0
	get_tree().root.add_child.call_deferred(schirm)
	await schirm.lade("res://szenen/%s.tscn" % SZENEN.get(name_, name_))
	get_tree().paused = false
	laedt = false
	fange_maus(true)
	if laeuft():
		_prueft_angriffe = true
		Ereignisse.zone_betreten.emit(zone.nummer)
		zone_fertig.emit(zone.nummer)
	# Beim Laden zu einem anderen Fenster gewechselt: Dann wartet das Spiel, bis er zurück ist
	if _fokus_weg:
		_ohne_fokus()


## Vor dem Szenenwechsel, die alten Knoten sind danach weg
func vergiss_zone() -> void:
	fistus = null
	zone = null
	szene = null
	zeitlauf = 1.0
	Engine.time_scale = 1.0
	_stopp = 0.0
	_zeitlupe = 0.0


## Im Spiel gehört die Maus der Kamera, in Menüs ist sie frei.
## Mit neu wird sie losgelassen und noch einmal gefangen: Nach einem Fensterwechsel oder langem Laden meldet
## Windows sie manchmal noch als gefangen, obwohl sie frei ist.
func fange_maus(neu := false) -> void:
	if DisplayServer.get_name() == "headless" or Aufruf.nimmt_auf():
		return
	if neu and maus_soll() == Input.MOUSE_MODE_CAPTURED:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	Input.mouse_mode = maus_soll()


## Nur das Pausenmenü und die Menüs ohne Zone zeigen den Mauszeiger, sonst kann Fistus sich immer umsehen.
func maus_soll() -> Input.MouseMode:
	return Input.MOUSE_MODE_CAPTURED if laeuft() and pause == null else Input.MOUSE_MODE_VISIBLE


func pausiere() -> void:
	if pause or laedt or not (laeuft() or szene):
		return
	pause = Pausenmenue.new()
	get_tree().root.add_child(pause)
	fange_maus()


func _unhandled_input(e: InputEvent) -> void:
	if e.is_action_pressed("pause"):
		pausiere()


func _notification(was: int) -> void:
	if was == NOTIFICATION_APPLICATION_FOCUS_OUT:
		_fokus_weg = true
		_ohne_fokus()
	elif was == NOTIFICATION_APPLICATION_FOCUS_IN:
		_fokus_weg = false
		if not laedt:
			fange_maus.call_deferred(true)
	elif was == NOTIFICATION_WM_CLOSE_REQUEST:
		_sichere_dauerhaft()


func _ohne_fokus() -> void:
	if not (Aufruf.hat("selbstlauf") or Aufruf.hat("messen") or Aufruf.nimmt_auf() or Aufruf.testlauf()):
		pausiere()


func ins_menue() -> void:
	_sichere_dauerhaft()
	Ton.musik("")
	Ton.blechern(false)
	Ton.musikfilter(0.0)
	lade_szene("menue")


func _bei_sieg(boss: Kaempfer) -> void:
	if boss.liegt:
		_sieg_bild = Engine.get_physics_frames()


## Fallen Fistus und der letzte Gegner im selben Moment, gewinnt Fistus.
func _verliere() -> void:
	if not laeuft() or laedt:
		return
	if _sieg_bild == Engine.get_physics_frames():
		koerper.leben = 1.0
		return
	var gegen := zone.gegner_name()
	if not gegen.is_empty():
		stand.dauerhaft.niederlagen[gegen] = int(stand.dauerhaft.niederlagen.get(gegen, 0)) + 1
	_erklaere_noch_mal()
	await Niederlage.new().starte(get_tree().root)
	lade_stand()


## Nach jeder zweiten Niederlage in einer Zone gibt die Krawatte ihre Hinweise noch einmal
func _erklaere_noch_mal() -> void:
	var hier := "zone%d" % zone.nummer
	var oft := int(stand.dauerhaft.niederlagen.get(hier, 0)) + 1
	stand.dauerhaft.niederlagen[hier] = oft
	if oft % int(Werte.zahl("wahn", "krawatte.noch_mal")) == 0:
		stand.dauerhaft.hinweise = stand.dauerhaft.hinweise.filter(func(h: String) -> bool: return h in Krawatte.NUR_EINMAL)


# --- Speichern ------------------------------------------------------------

func speichere() -> void:
	_gespeichert = stand.als_daten()
	_schreibe()


## Was dauerhaft gilt, geht auch beim Aufgeben und Beenden nicht verloren.
func _sichere_dauerhaft() -> void:
	if laeuft() and not _gespeichert.is_empty():
		_gespeichert.dauerhaft = stand.dauerhaft.duplicate(true)
		_schreibe()


func _schreibe() -> void:
	_dauerhaft_hash = stand.dauerhaft.hash()
	_seit_schreiben = 0.0
	if schreibt:
		Speicher.schreibe(ordner + "spielstand.json", JSON.stringify(_gespeichert, "\t"))


## Liest die Datei, bei kaputtem Inhalt die vorige. false, wenn beide nichts taugen.
func lies_stand() -> bool:
	_gespeichert = {}
	for endung: String in ["", ".alt"]:
		var daten: Variant = Speicher.lies_json(ordner + "spielstand.json" + endung)
		if Spielstand.aus_daten(daten) != null:
			_gespeichert = daten
			return true
	return false


## Eine Datei ist da, passt aber nicht zu dieser Fassung
func stand_veraltet() -> bool:
	return FileAccess.file_exists(ordner + "spielstand.json") and not lies_stand()


## Nach dem Ende bleibt im Menü nur „Neu anfangen"
func loesche_stand() -> void:
	_gespeichert = {}
	for endung: String in ["", ".alt"]:
		if schreibt and FileAccess.file_exists(ordner + "spielstand.json" + endung):
			DirAccess.remove_absolute(ordner + "spielstand.json" + endung)


func gesehen(name_: String) -> bool:
	return name_ in _gesehen


func merke_gesehen(name_: String) -> void:
	if name_.is_empty() or gesehen(name_):
		return
	_gesehen.append(name_)
	if schreibt:
		Speicher.schreibe(ordner + "gesehen.json", JSON.stringify(_gesehen))


# --- Szenen ---------------------------------------------------------------

func szene_beginnt(s: Zwischenszene) -> void:
	szene = s
	Engine.time_scale = 1.0
	_stopp = 0.0
	_zeitlupe = 0.0
	get_tree().paused = true


func szene_endet(s: Zwischenszene) -> void:
	merke_gesehen(s.kennung)
	if szene == s:
		szene = null
		if not laedt:
			get_tree().paused = false


# --- Regeln ---------------------------------------------------------------

func gegnertempo() -> float:
	return koerper.gegnertempo()


## Faktor für die Schwerkraft fliegender Figuren
func flugschwere() -> float:
	return Werte.zahl("substanzen", "pille_mond.schwere") if koerper.hat_pille("mond") else 1.0


func merke_opfer(kennung: String, tot: bool) -> void:
	stand.merke(stand.tot if tot else stand.verletzt, kennung)


func _bei_schandtat(art: String, _ort: Vector3, _opfer: Node) -> void:
	wertung.schandtat(art)
	_prueft_angriffe = true


func _bei_liegt(wer: Kaempfer, tot: bool, durch_fistus: bool) -> void:
	kampf.laesst_ab(wer)
	if not durch_fistus:
		return
	wertung.opfer(tot)
	if not wer.ist_boss:
		var art := "ko"
		if tot:
			art = "tot_messer" if wer.letzter_angriff == "messer" else "tot_flasche"
		Ereignisse.schandtat.emit(art, wer.global_position, wer)


## Lernt fällige Angriffe, nie in einer Szene.
func _lerne() -> void:
	var name_ := Freischaltung.naechster(stand, stand.zone, koerper.stufe())
	if name_.is_empty():
		_prueft_angriffe = false
		return
	stand.dauerhaft.angriffe.append(name_)
	frisch[name_] = true
	Ereignisse.angriff_gelernt.emit(name_)
	await Idee.neu(name_).starte(zone)


func kann(angriff: String) -> bool:
	return angriff in stand.dauerhaft.angriffe


## Kurzer Bildstopp, bei K. o. danach Zeitlupe
func _bei_wucht(bildstopp: float, _wackeln: float) -> void:
	_stopp = maxf(_stopp, bildstopp)
	if bildstopp >= Werte.zahl("kampf", "wucht.stopp_ko"):
		_zeitlupe = Werte.zahl("kampf", "wucht.zeitlupe_dauer")


func _process(delta: float) -> void:
	var echt := delta / maxf(Engine.time_scale, 0.001)
	_seit_schreiben += echt
	# Egal, was sie freigegeben hat: Ohne gefangene Maus könnte er sich nicht mehr umsehen
	if laeuft() and not laedt and not _fokus_weg and Input.mouse_mode != maus_soll():
		fange_maus()
	if not laeuft() or laedt:
		return
	if stand.dauerhaft.hash() != _dauerhaft_hash and _seit_schreiben >= 2.0 and not _gespeichert.is_empty():
		_sichere_dauerhaft()
	if get_tree().paused:
		return
	stand.zaehle("spielzeit", echt / 60.0)
	_zeit_offen += echt / 60.0
	if _zeit_offen > 0.1:
		var z := str(stand.zone)
		stand.dauerhaft.zeiten[z] = float(stand.dauerhaft.zeiten.get(z, 0.0)) + _zeit_offen
		_zeit_offen = 0.0
	kampf.schritt(delta)
	wertung.schritt(delta)
	if _stopp > 0.0:
		_stopp -= echt
		Engine.time_scale = 0.05
	elif _zeitlupe > 0.0:
		_zeitlupe -= echt
		Engine.time_scale = Werte.zahl("kampf", "wucht.zeitlupe")
	elif Engine.time_scale != zeitlauf:
		Engine.time_scale = zeitlauf
	if _prueft_angriffe and szene == null and zone.darf_lernen():
		_lerne()
