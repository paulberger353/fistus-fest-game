extends Node
## Hält das laufende Spiel zusammen: Zufall, Spielstand, Zonenwechsel, Niederlage und Szenen.

signal zone_fertig(nummer: int)

## Millisekunden nach der Rückkehr ins Fenster
const KLICK_SPERRE := 250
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
## Eine Wahl auf dem Schirm hat einen eigenen Mauszeiger (Match-Banner). Der des Systems ist dann unsichtbar, aber nicht gefangen.
var eigener_zeiger := false
## Auch in Tests anhalten, wenn das Fenster den Fokus verliert
var pausiert_im_test := false

var _gespeichert := {}
var _gesehen := []
var _dauerhaft_hash := 0
var _seit_schreiben := 0.0
var _fokus_weg := false
## Sekunden ohne Fokus, von denen das System nichts gemeldet hat. Unter null: Es hatte ihn seit der letzten Meldung noch nie.
var _fokus_fort := -1.0
## Bis dahin (Millisekunden) gehört ein Mausklick dem Fensterwechsel, nicht dem Spiel
var _klick_frei := 0
## So viele Sekunden hat das Fenster den Fokus schon wieder, ohne dass Windows es gemeldet hat
var _fokus_da := 0.0
var _maus_pruefen := 0.0
## So oft stand sie hintereinander weit weg von der Bildmitte
var _maus_fern := 0
var _prueft_angriffe := false
## So lange ist es schon ruhig genug für einen neuen Angriff
var _ruhig_seit := 0.0
## So lange ist der letzte neue Angriff her
var _seit_gelernt := 999.0
var _sieg_bild := -1
var _stopp := 0.0
var _zeitlupe := 0.0
var _zeitlupe_tempo := 1.0
## Echte Sekunden des letzten Bildes, ohne Zeitlupe und Bildstopp
var echt := 0.0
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
	Handsachen.leeren()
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
	Ramponiert.leeren()
	Vorbau.leeren()


func _verbinde_koerper() -> void:
	koerper.stufe_steigt.connect(func(s: int) -> void:
		Ereignisse.stufe_erreicht.emit(s)
		_prueft_angriffe = true)
	koerper.leben_leer.connect(func() -> void:
		# In einem Zwischenkampf geht es ohne Neustart weiter
		if not (laeuft() and zone.zwischen and zone.zwischen.faengt_ab()):
			Ereignisse.fistus_verliert.emit())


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
	var datei := Aufruf.wert("spielstand")
	var fertig: Spielstand = null if datei.is_empty() else Spielstand.aus_daten(Speicher.lies_json(datei))
	if not datei.is_empty() and fertig == null:
		printerr("Unbekannte Angabe: --spielstand=" + datei)
	_setze_stand(fertig if fertig else Spielstand.new())
	stand.zone = nummer
	koerper.zone = nummer
	if nummer > 1:
		stand.dauerhaft.pflichtbier = true
		koerper.pegel = 40.0
		for i in mini(nummer - 1, 3):
			stand.dauerhaft.angriffe.append(["flasche", "kopfnuss", "packen"][i])
		if nummer >= 4:
			stand.dauerhaft.angriffe.append("raserei")


## Aus der Zonenauswahl: mit allem, was Fistus bis dahin gelernt haben kann, und passend irre
func starte_zone(nummer: int) -> void:
	bereite_zone(nummer)
	betrete(nummer)


func bereite_zone(nummer: int) -> void:
	setze_uebungsstand(nummer)
	kampf = Kampfleitung.new()
	stand.dauerhaft.angriffe = ["flasche", "kopfnuss", "packen"] + (["raserei"] if nummer >= 4 else [])
	# Das Messer kommt in der Prügelei im Club zu ihm
	stand.dauerhaft.messer = nummer > 2
	if nummer > 1:
		stand.dauerhaft.wahnsinn = Werte.zahl("fistus", "wahnsinn.stufe_%d" % nummer)


## Wer die Endabrechnung einmal bis zum Schluss gesehen hat, darf jede Zone einzeln spielen
func durchgespielt() -> bool:
	return gesehen("abrechnung")


# --- Freies Spiel -----------------------------------------------------------

## Nach der Schlussparty: alle Türen offen, keine Aufgaben, kein Ende
func ist_frei() -> bool:
	return stand.merker.fest in ["frei", "danach"]


## Durch eine Tür in eine andere Zone, ohne Ladebildschirm. Körper, Hand und Kleidung bleiben.
func wechsle(nummer: int, tuer: String, blende := "tuer") -> void:
	if laedt or not laeuft():
		return
	merke_frei()
	stand.merker.frei.erase("ort")
	stand.merker.tuer = tuer
	stand.zone = nummer
	koerper.zone = nummer
	speichere()
	lade_szene("zone%d" % nummer, blende)


## Aus der Zonenauswahl nach dem Ende: gleicher Stand, anderer Ort. Der Club liegt in Zone 4.
func springe_frei(nummer: int) -> bool:
	if not lies_stand():
		return false
	var m: Dictionary = _gespeichert.merker
	m.frei = m.get("frei", {})
	m.frei.erase("ort")
	m.tuer = {1: "strasse", 2: "vorplatz", 3: "club", 4: "buehne"}[nummer]
	_gespeichert.zone = 4 if nummer == 2 else nummer
	return lade_stand()


## Liegt im Menü ein Stand aus dem freien Spiel?
func stand_ist_frei() -> bool:
	return str(_gespeichert.get("merker", {}).get("fest", "")) in ["frei", "danach"]


## Ort, Körper und Hand, damit „Weiterfeiern" genau hier weitergeht
func merke_frei() -> void:
	if not ist_frei() or not laeuft() or fistus == null:
		return
	var f: Dictionary = stand.merker.frei
	if zone.freies_spiel:
		zone.freies_spiel.merke(f)
	f.pegel = koerper.pegel
	f.leben = maxf(koerper.leben, 1.0)
	f.drang = koerper.drang
	f.hand = {"art": hand.art, "portionen": hand.portionen, "schlaege": hand.schlaege} if hand else {}
	f.mund = mund


func _stelle_frei_her() -> void:
	var f: Dictionary = stand.merker.frei
	koerper.pegel = float(f.get("pegel", koerper.pegel))
	koerper.leben = clampf(float(f.get("leben", koerper.leben)), 1.0, 100.0)
	koerper.drang = float(f.get("drang", 0.0))
	mund = str(f.get("mund", ""))
	var h: Dictionary = f.get("hand", {})
	if Sache.ARTEN.has(h.get("art", "")):
		hand = Sache.neu(h.art)
		hand.portionen = int(h.get("portionen", hand.portionen))
		hand.schlaege = int(h.get("schlaege", hand.schlaege))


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
		# Die Punkte für den Kater sind weg, also zählt er noch einmal
		daten.dauerhaft.kater = _gespeichert.dauerhaft.get("kater", []).duplicate()
	var neuer := Spielstand.aus_daten(daten)
	if neuer == null:
		return false
	# Mitten im Spiel bleibt der Pegel, aus dem Menü beginnt er mit dem Mindestwert
	var bisher := koerper.pegel if stand and laeuft() else 0.0
	_setze_stand(neuer)
	koerper.neustart(bisher)
	# Der Stand merkt sich nicht, wann er den letzten Angriff gelernt hat. Der Amoklauf hält seinen Abstand trotzdem ein.
	_seit_gelernt = 0.0 if Freischaltung.naechster(stand, stand.zone, koerper.stufe()) == "raserei" else 999.0
	if ist_frei():
		_stelle_frei_her()
	_lade_zone(stand.zone)
	return true


func laeuft() -> bool:
	return zone != null and is_instance_valid(zone)


func _lade_zone(nummer: int) -> void:
	lade_szene("zone%d" % nummer)


## Wechselt die Szene hinter dem Ladebildschirm. blende: stattdessen hinter einer Tür oder einem Vorhang, siehe Tuerblende
func lade_szene(name_: String, blende := "") -> void:
	if laedt:
		return
	laedt = true
	kampf = Kampfleitung.new()
	get_tree().paused = true
	var schirm := Ladebildschirm.new() if blende.is_empty() else Tuerblende.neu(blende)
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
	eigener_zeiger = false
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


## Liegt ein anderes Fenster vorn, gehört die Maus dem System, auch auf dem Ladebildschirm.
## Nur das Pausenmenü und die Menüs ohne Zone zeigen den Mauszeiger, sonst kann Fistus sich immer umsehen. Filme zeigen ihn nie.
func maus_soll() -> Input.MouseMode:
	if eigener_zeiger and not ist_pause() and not _fokus_weg:
		return Input.MOUSE_MODE_CONFINED_HIDDEN
	return Input.MOUSE_MODE_CAPTURED if (laeuft() or szene != null) and not ist_pause() and not _fokus_weg else Input.MOUSE_MODE_VISIBLE


## Nur ein Pausenmenü, das man auch sieht, zählt
func ist_pause() -> bool:
	return pause != null and is_instance_valid(pause) and pause.is_inside_tree()


func pausiere() -> void:
	if ist_pause() or laedt or not (laeuft() or szene):
		return
	_verwirf_pause()
	pause = Pausenmenue.new()
	get_tree().root.add_child(pause)
	# Der Baum nimmt gerade nichts an: lieber gar keine Pause als eine, die niemand sieht
	if not pause.is_inside_tree():
		_verwirf_pause()
	fange_maus()


func _verwirf_pause() -> void:
	if pause != null and is_instance_valid(pause) and not pause.is_inside_tree():
		pause.free()
	if not ist_pause():
		pause = null


## Was auch immer schiefging: Ohne sichtbares Pausenmenü läuft das Spiel, und die Maus gehört wieder der Kamera.
func _heile(echt: float) -> void:
	if pause != null and not ist_pause():
		_verwirf_pause()
		if _fokus_weg:
			_ohne_fokus()
	if DisplayServer.get_name() == "headless" or Aufruf.nimmt_auf():
		return
	var da := DisplayServer.window_is_focused()
	_fokus_da = _fokus_da + echt if _fokus_weg and da else 0.0
	if _fokus_da > 0.3:
		_fokus_weg = false
		_fokus_da = 0.0
		_maus_fern = 0
		_klick_frei = Time.get_ticks_msec() + KLICK_SPERRE
		if not laedt:
			fange_maus(true)
	# Und umgekehrt: Ist der Fokus weg, ohne dass es jemand gemeldet hat, gilt das genauso
	if da:
		_fokus_fort = 0.0
	elif not _fokus_weg and _fokus_fort >= 0.0:
		_fokus_fort += echt
		if _fokus_fort > 0.3:
			_verliere_fokus()
	# Gefangen kann sie das Fenster nicht verlassen. Ist sie draußen, hat Windows sie heimlich freigegeben.
	_maus_pruefen -= echt
	if _maus_pruefen <= 0.0 and da and not _fokus_weg and laeuft() and not laedt and not ist_pause() and not eigener_zeiger:
		_maus_pruefen = 0.5
		var fenster := Rect2i(DisplayServer.window_get_position(), DisplayServer.window_get_size())
		var maus := DisplayServer.mouse_get_position()
		if not fenster.grow(2).has_point(maus):
			fange_maus(true)
		# Im Vollbild auf einem Monitor kommt sie nie hinaus. Gefangen stellt das System sie immer wieder in die Mitte.
		# Hilft einmal Fangen nicht, steht sie auf diesem Rechner eben woanders, dann bleibt es dabei.
		elif Vector2(maus - fenster.get_center()).length() > minf(fenster.size.x, fenster.size.y) * 0.25:
			_maus_fern += 1
			if _maus_fern == 2:
				fange_maus(true)
		else:
			_maus_fern = 0


func _unhandled_input(e: InputEvent) -> void:
	if e.is_action_pressed("pause"):
		pausiere()


func _notification(was: int) -> void:
	if was == NOTIFICATION_APPLICATION_FOCUS_OUT:
		_verliere_fokus()
	elif was == NOTIFICATION_APPLICATION_FOCUS_IN:
		_fokus_weg = false
		_klick_frei = Time.get_ticks_msec() + KLICK_SPERRE
		if not laedt:
			fange_maus.call_deferred(true)
	elif was == NOTIFICATION_WM_CLOSE_REQUEST:
		_sichere_dauerhaft()


func _verliere_fokus() -> void:
	_fokus_weg = true
	_fokus_fort = -1.0
	# Sofort loslassen: Beim Laden gibt es kein Pausenmenü, das es täte
	fange_maus()
	_ohne_fokus()


## Der Klick, der das Fenster nach vorn holt, drückt im Menü nichts und schlägt niemanden
func _input(e: InputEvent) -> void:
	if e is InputEventMouseButton and e.pressed and Time.get_ticks_msec() < _klick_frei:
		get_viewport().set_input_as_handled()


## Die Meldung kommt mitten in einem Rundgang durch alle Knoten, solange nimmt der Baum kein neues Kind an.
## Deshalb öffnet das Pausenmenü erst danach.
func _ohne_fokus() -> void:
	if not (Aufruf.hat("selbstlauf") or Aufruf.hat("messen") or Aufruf.nimmt_auf()) and (pausiert_im_test or not Aufruf.testlauf()):
		pausiere.call_deferred()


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
	# Im freien Spiel gibt es kein Verlieren: kurz liegen, aufstehen, weiterfeiern
	if ist_frei() and zone.freies_spiel:
		zone.freies_spiel.liegt_kurz()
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
	if ist_frei() and laeuft():
		merke_frei()
		speichere()
	elif laeuft() and not _gespeichert.is_empty():
		# Ein Kater zählt erst zusammen mit seinen Punkten, also beim nächsten Speicherpunkt
		var kater: Array = _gespeichert.dauerhaft.get("kater", []).duplicate()
		_gespeichert.dauerhaft = stand.dauerhaft.duplicate(true)
		_gespeichert.dauerhaft.kater = kater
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
	Fotograf.raeume_auf()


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
	if laeuft() and zone.ruf:
		zone.ruf.weiche()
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


## Neue Angriffe warten auf die nächste ruhige Sekunde und kommen nie dicht hintereinander.
func _pruefe_angriffe(delta: float) -> void:
	_seit_gelernt += delta
	_ruhig_seit = _ruhig_seit + delta if _ist_ruhig() else 0.0
	if not _prueft_angriffe or _ruhig_seit < Werte.zahl("kampf", "freischalten.ruhe"):
		return
	var name_ := Freischaltung.naechster(stand, stand.zone, koerper.stufe())
	if name_.is_empty():
		_prueft_angriffe = false
	elif _seit_gelernt >= Werte.zahl("kampf", "freischalten.abstand"):
		_lerne(name_)


## Kein Kampf, keine Szene, kein Rausch, der gerade die Hand am Steuer hat
func _ist_ruhig() -> bool:
	return szene == null and not kampf.laeuft() and not (laeuft() and zone.zwischen and zone.zwischen.kaempft()) and fistus != null and fistus.ist_frei() and zone.darf_lernen() \
		and not (_prueft_angriffe and get_tree().get_nodes_in_group("figuren").any(func(k: Node) -> bool: return k is Boss and k.kampf_laeuft))


## Ohne Warten, für den Übergang in den Trip: Fehlt der Angriff dort, ginge es nicht weiter.
func lerne_sofort(name_: String) -> void:
	if not kann(name_) and szene == null:
		_lerne(name_)


## Lernt einen Angriff. Er gilt sofort, der Film zeigt ihn nur.
func _lerne(name_: String) -> void:
	_seit_gelernt = 0.0
	_ruhig_seit = 0.0
	stand.dauerhaft.angriffe.append(name_)
	frisch[name_] = true
	Ereignisse.angriff_gelernt.emit(name_)
	await Idee.neu(name_).starte(zone)
	if fistus:
		fistus.schutz_zeit = maxf(fistus.schutz_zeit, Werte.zahl("kampf", "freischalten.schutz"))


func kann(angriff: String) -> bool:
	return angriff in stand.dauerhaft.angriffe


## Kurzer Bildstopp, bei K. o. danach Zeitlupe
func _bei_wucht(bildstopp: float, _wackeln: float) -> void:
	_stopp = maxf(_stopp, bildstopp)
	if bildstopp >= Werte.zahl("kampf", "wucht.stopp_ko"):
		verlangsame(Werte.zahl("kampf", "wucht.zeitlupe_dauer"), Werte.zahl("kampf", "wucht.zeitlupe"))


## Zeitlupe für so viele echte Sekunden. 0 hebt sie auf.
func verlangsame(dauer: float, tempo: float) -> void:
	_zeitlupe = dauer
	_zeitlupe_tempo = tempo


func _process(delta: float) -> void:
	echt = delta / maxf(Engine.time_scale, 0.001)
	_seit_schreiben += echt
	_heile(echt)
	# Egal, was sie freigegeben hat: Ohne gefangene Maus könnte er sich nicht mehr umsehen
	if (laeuft() or szene != null) and not laedt and not _fokus_weg and Input.mouse_mode != maus_soll():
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
		Engine.time_scale = _zeitlupe_tempo
	elif Engine.time_scale != zeitlauf:
		Engine.time_scale = zeitlauf
	_pruefe_angriffe(delta)
