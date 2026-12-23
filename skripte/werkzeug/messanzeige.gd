class_name Messanzeige
extends CanvasLayer
## Zeigt in Testversionen Bildrate, Auflösung und Grafikkarte der letzten 20 Sekunden.
## Zeiten kommen von der Uhr, weil Godot delta bei sehr niedriger Bildrate deckelt.

const FENSTER := 20.0

var stufe := ""
var hinweis := ""
## Unter der Aufgabe statt ganz oben, dazu Wahnsinn und Schandtaten, die man sonst nicht sieht
var im_spiel := false
var _schild := Label.new()
var _zeiten: PackedFloat32Array = []
var _letztes := 0
var _start := 0
var _naechste := 0
var _vsync := DisplayServer.VSYNC_ENABLED


func _ready() -> void:
	_vsync = DisplayServer.window_get_vsync_mode()
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	RenderingServer.viewport_set_measure_render_time(get_viewport().get_viewport_rid(), true)
	layer = 100
	process_mode = Node.PROCESS_MODE_ALWAYS
	_schild.position = Vector2(36, 190) if im_spiel else Vector2(24, 16)
	_schild.add_theme_font_size_override("font_size", 20 if im_spiel else 26)
	_schild.add_theme_color_override("font_outline_color", Color.BLACK)
	_schild.add_theme_constant_override("outline_size", 8)
	add_child(_schild)


func _exit_tree() -> void:
	DisplayServer.window_set_vsync_mode(_vsync)
	RenderingServer.viewport_set_measure_render_time(get_viewport().get_viewport_rid(), false)


func _spielstand() -> String:
	if not Spiel.laeuft():
		return ""
	return "Wahnsinn: Stufe %d   verschiedene Schandtaten im Club: %d" % [Spiel.koerper.stufe(), Spiel.stand.dauerhaft.club_arten.size()]


func neu_beginnen() -> void:
	_zeiten.clear()
	_letztes = 0


func _process(_delta: float) -> void:
	var jetzt := Time.get_ticks_usec()
	if _start == 0:
		_start = jetzt
	if _letztes:
		_zeiten.append((jetzt - _letztes) / 1e6)
	_letztes = jetzt
	if _zeiten.is_empty() or jetzt < _naechste:
		return
	_naechste = jetzt + 500_000
	var w := auswerten(_zeiten)
	_zeiten = w.zeiten
	var gross := get_window().size
	if im_spiel:
		stufe = Einstellungen.werte.grafikstufe
		hinweis = "Grafikkarte %.1f ms je Bild   %s" % [RenderingServer.viewport_get_measured_render_time_gpu(get_viewport().get_viewport_rid()), _spielstand()]
	_schild.text = "%.1f Bilder/s im Schnitt, schwächste 1 %%: %.1f   (%d x %d)   Stufe: %s\n%s   %s   %d Zeichenaufrufe\n%s%s" % [
		w.schnitt, w.schwach, gross.x, gross.y, stufe,
		RenderingServer.get_video_adapter_name(), RenderingServer.get_current_rendering_driver_name(),
		RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME), hinweis,
		"\nKeine Grafikkarte gefunden: vereinfachte Testdarstellung" if stufe == "test" else ""]
	if Aufruf.hat("messen") and jetzt - _start > 20_000_000:
		print("MESSUNG %s: erstes Bild nach %.1f s, Schnitt %.1f, schwächste 1 %% %.1f Bilder/s" % [stufe, _start / 1e6, w.schnitt, w.schwach])
		get_tree().quit()


## Behält nur die letzten 20 Sekunden und berechnet Schnitt und schwächste 1 %.
static func auswerten(zeiten: PackedFloat32Array) -> Dictionary:
	var summe := 0.0
	var ab := zeiten.size()
	while ab > 0 and summe < FENSTER:
		ab -= 1
		summe += zeiten[ab]
	var rest := zeiten.slice(ab)
	var sortiert := rest.duplicate()
	sortiert.sort()
	return {zeiten = rest, schnitt = rest.size() / summe, schwach = 1.0 / sortiert[mini(int(sortiert.size() * 0.99), sortiert.size() - 1)]}
