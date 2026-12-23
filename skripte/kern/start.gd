extends Node
## Startszene: Ohne Angaben kommt das Hauptmenü, mit Angaben genau die gewünschte Stelle.
## Die Angaben stehen im Pflichtenheft, Kapitel 2.

const ZONEN := {"zone1": 1, "zone2": 2, "zone3": 3, "zone4": 4}
const BOSS_ZONE := {"tuersteher": 1, "huckepack": 2, "broesel": 3, "ingo": 4}


func _ready() -> void:
	_los.call_deferred()


func _los() -> void:
	if Aufruf.hat("selbstlauf"):
		var t := Testspieler.new()
		get_tree().root.add_child(t)
		t.beginne()
		return
	var szene := Aufruf.wert("szene")
	var ort := {}
	if not Aufruf.wert("ort").is_empty():
		var c := ConfigFile.new()
		c.load("res://tests/fotos.cfg")
		if not c.has_section(Aufruf.wert("ort")):
			_unbekannt("ort")
			return
		for k in c.get_section_keys(Aufruf.wert("ort")):
			ort[k] = c.get_value(Aufruf.wert("ort"), k)
		szene = ort.szene
	var boss := Aufruf.wert("boss").get_slice(":", 0)
	if not boss.is_empty():
		if not BOSS_ZONE.has(boss):
			_unbekannt("boss")
			return
		szene = "zone%d" % BOSS_ZONE[boss]
	if szene.is_empty() or szene == "menue":
		Spiel.ins_menue()
		if Aufruf.nimmt_auf():
			_fotografiere_menue()
		return
	if szene == "probe":
		get_tree().change_scene_to_file.call_deferred("res://szenen/probe.tscn")
		return
	if not ZONEN.has(szene):
		_unbekannt("szene")
		return
	Spiel.schreibt = false
	Spiel.setze_uebungsstand(ZONEN[szene])
	if Aufruf.nimmt_auf():
		Spiel.zufall.seed = 7
		seed(7)
	var helfer := Vorfuehrung.new()
	helfer.ort = ort
	helfer.boss = Aufruf.wert("boss")
	get_tree().root.add_child(helfer)
	Spiel.lade_szene(szene)


func _unbekannt(was: String) -> void:
	printerr("Unbekannte Angabe: --%s=%s" % [was, Aufruf.wert(was)])
	get_tree().quit(1)


func _fotografiere_menue() -> void:
	var baum := get_tree()
	while Spiel.laedt:
		await baum.process_frame
	for i in 30:
		await baum.process_frame
	Aufruf.fotografieren(baum.current_scene)
