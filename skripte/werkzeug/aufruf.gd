class_name Aufruf
## Startwerte für Tests und Aufnahmen. Sie stehen beim Start hinter einem einzelnen "--".
##   --foto=PFAD      Bild speichern und beenden, Code 1 über der Obergrenze
##   --stufe=NAME     Grafikstufe vorgeben: test, niedrig, mittel, hoch
##   --messen         20 Sekunden messen, Ergebnis ausgeben, beenden

## Obergrenzen je Bild, siehe Pflichtenheft, Kapitel 3
const MAX_ZEICHENAUFRUFE := 1300
const MAX_PRIMITIVE := 3_500_000


static func wert(name_: String) -> String:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--%s=" % name_):
			return a.trim_prefix("--%s=" % name_)
	return ""


static func hat(name_: String) -> bool:
	return "--" + name_ in OS.get_cmdline_user_args()


## Die Tests aus tests/start.gd laufen. Sie benutzen eigene Spielstände und Einstellungen.
static func testlauf() -> bool:
	return "tests/start.gd" in OS.get_cmdline_args() or "res://tests/start.gd" in OS.get_cmdline_args()


static func film() -> bool:
	return OS.has_feature("movie")


## Foto oder Film: Aufnahmen zeigen immer die echte Optik, auch ohne Grafikkarte.
static func nimmt_auf() -> bool:
	return film() or not wert("foto").is_empty()


## Zeichnen an oder aus, für Vorspulen und Laden ohne Grafikkarte. Der Schalter allein reicht nicht: Gehen Daten an die Grafikkarte,
## zeichnet die Engine trotzdem, deshalb ruht auch das Hauptbild.
static func male(an: bool) -> void:
	RenderingServer.render_loop_enabled = an
	RenderingServer.viewport_set_active((Engine.get_main_loop() as SceneTree).root.get_viewport_rid(), an)


## Speichert ein Bild, gibt die Kennzahlen aus und beendet das Spiel.
static func fotografieren(szene: Node) -> void:
	szene.get_tree().quit(0 if await knipse(szene, wert("foto")) else 1)


## Speichert ein Bild und gibt die Kennzahlen aus. Falsch, wenn eine Obergrenze überschritten ist.
static func knipse(szene: Node, pfad: String, name_ := "") -> bool:
	var baum := szene.get_tree()
	for i in 8:
		await baum.process_frame
	await RenderingServer.frame_post_draw
	var fehler := szene.get_viewport().get_texture().get_image().save_png(pfad)
	var aufrufe := RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)
	var primitive := RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME)
	print("%sZeichenaufrufe: %d von %d  Primitive: %d von %d  Treiber: %s auf %s" % [name_ + " " if name_ else "", aufrufe, MAX_ZEICHENAUFRUFE, primitive, MAX_PRIMITIVE,
		RenderingServer.get_current_rendering_driver_name(), RenderingServer.get_video_adapter_name()])
	return fehler == OK and aufrufe <= MAX_ZEICHENAUFRUFE and primitive <= MAX_PRIMITIVE
