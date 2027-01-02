extends Node
## Startszene: Ohne Angaben kommt das Hauptmenü, mit Angaben genau die gewünschte Stelle.
## Die Angaben stehen im Pflichtenheft, Kapitel 2.

const ZONEN := {"zone1": 1, "zone2": 2, "zone3": 3, "zone4": 4}
const BOSS_ZONE := {"tuersteher": 1, "huckepack": 2, "broesel": 2, "ingo": 4}


func _ready() -> void:
	_los.call_deferred()


func _los() -> void:
	if Einzeln.zweiter:
		return
	if Aufruf.hat("selbstlauf"):
		var t := Testspieler.new()
		get_tree().root.add_child(t)
		t.beginne()
		return
	if not Aufruf.wert("bogen").is_empty():
		if Aufruf.wert("bogen") == "anzeigen" and not Aufruf.wert("foto").is_empty():
			get_tree().root.add_child(Anzeigenbogen.new())
			return
		if not Kontaktbogen.gibt_es(Aufruf.wert("bogen")) or Aufruf.wert("foto").is_empty():
			_unbekannt("bogen")
			return
		var b := Kontaktbogen.new()
		b.name_ = Aufruf.wert("bogen")
		get_tree().root.add_child(b)
		return
	var szene := Aufruf.wert("szene")
	var ort := {}
	var weitere: Array[Dictionary] = []
	if not Aufruf.wert("ort").is_empty():
		var c := ConfigFile.new()
		c.load("res://tests/fotos.cfg")
		for name_ in Aufruf.wert("ort").split(","):
			if not c.has_section(name_):
				_unbekannt("ort")
				return
			var o := {"name": name_}
			for k in c.get_section_keys(name_):
				o[k] = c.get_value(name_, k)
			weitere.append(o)
		ort = weitere.pop_front()
		szene = ort.szene
	var boss := Aufruf.wert("boss").get_slice(":", 0)
	if not boss.is_empty():
		if not BOSS_ZONE.has(boss):
			_unbekannt("boss")
			return
		szene = "zone%d" % BOSS_ZONE[boss]
	if szene.is_empty() or szene == "menue":
		Spiel.ins_menue()
		return
	if szene == "probe":
		get_tree().change_scene_to_file.call_deferred("res://szenen/probe.tscn")
		return
	var besonders := ""
	if Ausloeser.zone_fuer(szene) > 0:
		besonders = szene
		szene = "zone%d" % Ausloeser.zone_fuer(szene)
	if not ZONEN.has(szene):
		_unbekannt("szene")
		return
	Spiel.schreibt = false
	Spiel.setze_uebungsstand(ZONEN[szene])
	# --frei: dieselbe Zone im freien Spiel nach dem Ende, mit --tuer=NAME an einer bestimmten Tür
	if Aufruf.hat("frei") or ort.get("frei", false):
		Spiel.stand.merker.fest = "danach"
		Spiel.stand.merker.tuer = Aufruf.wert("tuer")
	if Aufruf.nimmt_auf():
		Spiel.zufall.seed = 7
		seed(7)
		# Auch beim Laden wird nichts gezeichnet, die Vorführung schaltet es vor dem Bild wieder ein
		Aufruf.male(Aufruf.film())
	var helfer := Vorfuehrung.new()
	helfer.ort = ort
	helfer.weitere = weitere
	helfer.szene = besonders
	helfer.boss = Aufruf.wert("boss")
	get_tree().root.add_child(helfer)
	Spiel.lade_szene(szene)


func _unbekannt(was: String) -> void:
	printerr("Unbekannte Angabe: --%s=%s" % [was, Aufruf.wert(was)])
	get_tree().quit(1)
