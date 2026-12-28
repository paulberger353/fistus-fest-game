extends Node
## Das Spiel läuft nur einmal. Ein zweiter Start klopft beim laufenden Spiel an, das kommt nach vorn, und er beendet sich.
## Beides geht über den Spielordner: Der Ordner „laeuft" gehört dem laufenden Spiel, die Datei „klopf" legt der zweite Start hinein.

const KLOPF := "/klopf"
## So viele Sekunden wartet der zweite Start. Bleibt die Datei liegen, ist das alte Spiel abgestürzt und er startet normal.
const GEDULD := 2.0

## Dieses Spiel ist überzählig und beendet sich
var zweiter := false
## Jemand hat angeklopft
var geklopft := 0
var _ordner := ""
var _ohr := Thread.new()
var _still := false


func _init() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	if DisplayServer.get_name() == "headless" or Aufruf.nimmt_auf() or Aufruf.testlauf() or Aufruf.hat("selbstlauf") or Aufruf.hat("messen"):
		return
	zweiter = not belege("user://laeuft")
	if zweiter:
		(Engine.get_main_loop() as SceneTree).quit()


func _exit_tree() -> void:
	gib_frei()


## Falsch, wenn hier schon ein Spiel läuft. Einen Ordner kann nur einer anlegen, auch wenn zwei im selben Moment starten.
func belege(ordner: String, geduld := GEDULD) -> bool:
	if DirAccess.make_dir_absolute(ordner) != OK and _klopfe(ordner, geduld):
		return false
	_ordner = ordner
	DirAccess.remove_absolute(ordner + KLOPF)
	_ohr.start(_lausche)
	return true


func gib_frei() -> void:
	if not _ohr.is_started():
		return
	_still = true
	_ohr.wait_to_finish()
	DirAccess.remove_absolute(_ordner + KLOPF)
	DirAccess.remove_absolute(_ordner)


## Wahr, wenn das laufende Spiel antwortet, also die Datei wegnimmt
static func _klopfe(ordner: String, geduld: float) -> bool:
	var f := FileAccess.open(ordner + KLOPF, FileAccess.WRITE)
	if f == null:
		return false
	f.close()
	var bis := Time.get_ticks_msec() + int(geduld * 1000.0)
	while Time.get_ticks_msec() < bis:
		OS.delay_msec(20)
		if not FileAccess.file_exists(ordner + KLOPF):
			return true
	return false


## Läuft nebenher, damit das Spiel auch mitten im Laden antwortet
func _lausche() -> void:
	while not _still:
		if FileAccess.file_exists(_ordner + KLOPF) and DirAccess.remove_absolute(_ordner + KLOPF) == OK:
			_komm_nach_vorn.call_deferred()
		OS.delay_msec(100)


## Windows lässt ein Programm im Hintergrund nicht immer nach vorn. Einklappen und wieder aufklappen geht trotzdem.
func _komm_nach_vorn() -> void:
	geklopft += 1
	if DisplayServer.get_name() == "headless":
		return
	if get_window().mode == Window.MODE_MINIMIZED:
		Einstellungen.wende_bild_neu_an()
	get_window().grab_focus()
	DisplayServer.window_move_to_foreground()
	await get_tree().create_timer(0.3, true, false, true).timeout
	if DisplayServer.window_is_focused():
		return
	get_window().mode = Window.MODE_MINIMIZED
	await get_tree().create_timer(0.1, true, false, true).timeout
	Einstellungen.wende_bild_neu_an()
	DisplayServer.window_move_to_foreground()
