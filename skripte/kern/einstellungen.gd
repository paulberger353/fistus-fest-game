extends Node
## Alle Einstellungen aus dem Menü. Änderungen gelten sofort, gespeichert wird beim Verlassen.

signal geaendert

const STANDARD := {"musik": 0.8, "geraeusche": 0.8, "maus": 1.0, "rennen_umschalten": false, "grafikstufe": "mittel",
	"aufloesung": "", "bildmodus": "vollbild", "steuerung_zeigen": false}
const AUFLOESUNGEN: Array[Vector2i] = [Vector2i(3840, 2160), Vector2i(2560, 1440), Vector2i(1920, 1080), Vector2i(1600, 900), Vector2i(1280, 720)]

## Vollbild, großes Fenster mit Taskleiste oder kleines Fenster
const BILDMODI := {"vollbild": Window.MODE_FULLSCREEN, "maximiert": Window.MODE_MAXIMIZED, "fenster": Window.MODE_WINDOWED}
## Liest die Engine vor dem ersten Bild, damit das Fenster gleich richtig aufgeht
const FENSTERDATEI := "user://fenster.cfg"

var werte := STANDARD.duplicate()
var tasten := Belegung.STANDARD.duplicate()
## Zählt hoch, sobald sich eine Taste ändert. Daran merken Kappen im Bild, dass sie neu gezeichnet gehören.
var fassung := 0
var datei := "user://einstellungen.cfg"
var _messung: Messanzeige
## Bildmodus und Auflösung, die das Fenster schon hat
var _bild_jetzt := ""
var _eben_gesetzt := 0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	if Aufruf.testlauf():
		datei = "user://test/einstellungen.cfg"
	lade()
	if Einzeln.zweiter:
		return
	wende_an()
	if _hat_fenster():
		_schreibe_startfenster(Window.MODE_MINIMIZED)
		get_window().size_changed.connect(func() -> void: _folge_fenster.call_deferred())


func _exit_tree() -> void:
	_schreibe_startfenster(BILDMODI[werte.bildmodus])


func lade() -> void:
	werte = STANDARD.duplicate()
	tasten = Belegung.STANDARD.duplicate()
	if not FileAccess.file_exists(datei):
		return
	var c := ConfigFile.new()
	if c.load(datei) != OK or not c.has_section("einstellungen"):
		DirAccess.rename_absolute(datei, datei.get_basename() + ".alt")
		return
	var heil := true
	for n: String in STANDARD:
		var w: Variant = c.get_value("einstellungen", n, STANDARD[n])
		if gueltig(n, w):
			werte[n] = w
		else:
			heil = false
	# Bis 0.2.8 gab es nur Vollbild an oder aus
	if not c.has_section_key("einstellungen", "bildmodus") and c.get_value("einstellungen", "vollbild", true) is bool:
		werte.bildmodus = "vollbild" if c.get_value("einstellungen", "vollbild", true) else "fenster"
	var gelesen := {}
	if c.has_section("tasten"):
		for a in c.get_section_keys("tasten"):
			gelesen[a] = c.get_value("tasten", a)
	tasten = Belegung.repariere(gelesen)
	if not heil:
		DirAccess.copy_absolute(datei, datei.get_basename() + ".alt")


static func gueltig(name_: String, w: Variant) -> bool:
	if typeof(w) != typeof(STANDARD[name_]):
		return false
	match name_:
		"musik", "geraeusche":
			return w >= 0.0 and w <= 1.0
		"maus":
			return w >= 0.2 and w <= 3.0
		"grafikstufe":
			return w in ["niedrig", "mittel", "hoch"]
		"bildmodus":
			return w in BILDMODI
		"aufloesung":
			return w == "" or lies_aufloesung(w) in AUFLOESUNGEN or lies_aufloesung(w).y > 0
	return true


func speichere() -> void:
	var c := ConfigFile.new()
	for n: String in werte:
		c.set_value("einstellungen", n, werte[n])
	for a: String in tasten:
		c.set_value("tasten", a, tasten[a])
	Speicher.schreibe(datei, c.encode_to_text())


## So geht das Fenster beim nächsten Start auf. Solange das Spiel läuft, eingeklappt: Ein zweiter Start blitzt dann nicht auf.
func _schreibe_startfenster(modus: Window.Mode) -> void:
	if _hat_fenster() and not Einzeln.zweiter:
		Speicher.schreibe(FENSTERDATEI, startfenster(modus))


func startfenster(modus: Window.Mode) -> String:
	var g := aufloesung()
	var c := ConfigFile.new()
	c.set_value("display", "window/size/mode", modus)
	if werte.bildmodus == "fenster" and _hat_fenster():
		g = get_window().size
	if werte.bildmodus != "vollbild":
		c.set_value("display", "window/size/window_width_override", g.x)
		c.set_value("display", "window/size/window_height_override", g.y)
	return c.encode_to_text()


func setze(name_: String, wert: Variant) -> void:
	if gueltig(name_, wert):
		werte[name_] = wert
		wende_an()


## Siehe Belegung.setze
func setze_taste(aktion: String, code: int) -> String:
	var ergebnis := Belegung.setze(tasten, aktion, code)
	_wende_tasten_an()
	return ergebnis


func standard_tasten() -> void:
	tasten = Belegung.STANDARD.duplicate()
	_wende_tasten_an()


func wende_an() -> void:
	_wende_tasten_an()
	Ton.setze_regler(werte.musik, werte.geraeusche)
	if _hat_fenster() and _bild_jetzt != _bild_soll():
		_wende_bild_an()
	geaendert.emit()


func _hat_fenster() -> bool:
	return DisplayServer.get_name() != "headless" and not Aufruf.nimmt_auf() and not Aufruf.testlauf()


func _bild_soll() -> String:
	return "%s %s" % [werte.bildmodus, werte.aufloesung]


## Nach dem Einklappen
func wende_bild_neu_an() -> void:
	if _hat_fenster():
		get_window().mode = BILDMODI[werte.bildmodus]


## Wer das Fenster mit der Maus groß oder klein macht, stellt damit den Bildmodus um
func _folge_fenster() -> void:
	if Time.get_ticks_msec() - _eben_gesetzt < 1500:
		return
	var modus := bildmodus_von(get_window().mode)
	if modus.is_empty() or modus == werte.bildmodus or "vollbild" in [modus, werte.bildmodus]:
		return
	werte.bildmodus = modus
	_bild_jetzt = _bild_soll()
	geaendert.emit()
	speichere()


static func bildmodus_von(modus: Window.Mode) -> String:
	var name_: Variant = BILDMODI.find_key(modus)
	return name_ if name_ != null else ""


func naechster_bildmodus() -> void:
	var alle := BILDMODI.keys()
	setze("bildmodus", alle[(alle.find(werte.bildmodus) + 1) % alle.size()])


func _wende_tasten_an() -> void:
	fassung += 1
	for a: String in tasten:
		if InputMap.has_action(a):
			InputMap.action_erase_events(a)
		else:
			InputMap.add_action(a, 0.5)
		InputMap.action_add_event(a, Belegung.als_ereignis(tasten[a]))
	if not InputMap.has_action("pause"):
		InputMap.add_action("pause")
		InputMap.action_add_event("pause", Belegung.als_ereignis(KEY_ESCAPE))


func _wende_bild_an() -> void:
	var fenster := get_window()
	var soll: Window.Mode = BILDMODI[werte.bildmodus]
	_bild_jetzt = _bild_soll()
	_eben_gesetzt = Time.get_ticks_msec()
	if fenster.mode != soll:
		# Vom Vollbild geht es nur über das normale Fenster zum großen, sonst fehlt der Rahmen
		if soll == Window.MODE_MAXIMIZED and fenster.mode == Window.MODE_FULLSCREEN:
			fenster.mode = Window.MODE_WINDOWED
		fenster.mode = soll
	if werte.bildmodus == "fenster":
		# Rahmen und Taskleiste brauchen auch Platz, sonst ragt das Bild rechts und unten aus dem Monitor
		var frei := DisplayServer.screen_get_usable_rect(fenster.current_screen)
		var rahmen := fenster.get_size_with_decorations() - fenster.size
		fenster.size = passe_ins(aufloesung(), frei.size - rahmen)
		fenster.position = frei.position + (frei.size - fenster.size - rahmen) / 2 + Vector2i(rahmen.x / 2, rahmen.y - rahmen.x / 2)
	# Beim Umschalten lässt Windows die Maus los, ohne es zu sagen
	if not Spiel.laedt:
		Spiel.fange_maus.call_deferred(true)


func monitor() -> Vector2i:
	return DisplayServer.screen_get_size(get_window().current_screen) if DisplayServer.get_name() != "headless" else Vector2i(1920, 1080)


## Gewählte Auflösung, nie größer als der Monitor
func aufloesung() -> Vector2i:
	return begrenze(lies_aufloesung(werte.aufloesung), monitor())


## Faktor für das 3D-Bild ohne den Wert der Grafikstufe
func bildfaktor() -> float:
	return skalierung(aufloesung().y, monitor().y, 1.0) if werte.bildmodus != "fenster" else 1.0


static func lies_aufloesung(text: String) -> Vector2i:
	var t := text.split("x")
	return Vector2i(t[0].to_int(), t[1].to_int()) if t.size() == 2 else Vector2i.ZERO


static func begrenze(wahl: Vector2i, monitor_: Vector2i) -> Vector2i:
	return monitor_ if wahl.x <= 0 or wahl.y <= 0 or wahl.x > monitor_.x or wahl.y > monitor_.y else wahl


## Verkleinert eine Fenstergröße im selben Seitenverhältnis, bis sie in den Platz passt
static func passe_ins(groesse: Vector2i, platz: Vector2i) -> Vector2i:
	if platz.x <= 0 or platz.y <= 0:
		return groesse
	var f := minf(1.0, minf(float(platz.x) / groesse.x, float(platz.y) / groesse.y))
	return Vector2i(Vector2(groesse) * f)


static func auswahl(monitor_: Vector2i) -> Array[Vector2i]:
	var liste: Array[Vector2i] = [monitor_]
	for a in AUFLOESUNGEN:
		if a.x <= monitor_.x and a.y <= monitor_.y and a != monitor_:
			liste.append(a)
	return liste


static func skalierung(hoehe: int, monitorhoehe: int, stufe: float) -> float:
	return clampf(float(hoehe) / float(monitorhoehe) * stufe, 0.25, 1.0)


func _input(e: InputEvent) -> void:
	if e is InputEventKey and e.pressed and not e.echo and e.physical_keycode == KEY_F11 and not Aufruf.nimmt_auf():
		naechster_bildmodus()
		speichere()
	elif e is InputEventKey and e.pressed and not e.echo and e.physical_keycode == KEY_F3 and ist_testversion():
		schalte_messung()


static func ist_testversion() -> bool:
	return str(ProjectSettings.get_setting("application/config/version", "0")).begins_with("0.")


## Bildrate oben links ein und aus, nur in Testversionen
func schalte_messung() -> void:
	if is_instance_valid(_messung):
		_messung.queue_free()
		_messung = null
		return
	_messung = Messanzeige.new()
	_messung.im_spiel = true
	add_child(_messung)


## Name der eingestellten Taste, wie er in Texten steht
func taste_text(aktion: String) -> String:
	if aktion == "pause":
		return "Esc"
	return code_text(tasten.get(aktion, 0))


func code_text(code: int) -> String:
	if code < 0:
		return Texte.tastenname("Maus %d" % -code)
	var taste := code as Key
	if DisplayServer.get_name() != "headless":
		var beschriftung := DisplayServer.keyboard_get_label_from_physical(taste)
		if beschriftung != KEY_NONE:
			taste = beschriftung
	elif taste == KEY_Y:
		taste = KEY_Z
	return Texte.tastenname(OS.get_keycode_string(taste))
