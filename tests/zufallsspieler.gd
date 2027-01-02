extends SceneTree
## Spielt eine Zone mit zufälligen Tasten und meldet Skriptfehler, Hänger und Stürze durch den Boden. Kein Test, sondern eine
## Suche nach Fehlern, an die keiner gedacht hat. Vor jeder Version je Zone mindestens einmal.
## Aufruf: godot --headless --fixed-fps 60 --path . -s tests/zufallsspieler.gd -- ZONE STARTWERT MINUTEN [LAGE]
## LAGE ist eine Methode der Zone (beginne_pruegelei, beginne_party, …), boss:NAME:PHASE oder frei für das
## freie Spiel nach dem Ende. Die Zone darf dann gewechselt werden, die Türen stehen ja offen.

const TREFFER := "res://skripte/figuren/treffer.gd"
## So viele Sekunden darf eine Szene dauern, die Steuerung weg sein und ein Menü offen stehen
const SZENE_HOECHSTENS := 150.0
const STARR_HOECHSTENS := 45.0
const MENUE_HOECHSTENS := 240.0
const SACHEN: Array[String] = ["huetchen", "zwerg", "klappstuhl", "barhocker", "loescher", "fisch", "pfanne", "mopp", "staender", "gitarre", "flasche_gruen", "dose", "becher"]
const GRUPPEN: Array[String] = ["benutzbar", "figuren", "zerstoerbar", "lose_sachen", "einstecker", "waffenplatz", "grossgeraet", "brennbar"]

var horcher := Horcher.new()
var wuerfel := RandomNumberGenerator.new()
var zeit := 0.0
## Ohne Typ: Beim Laden dieses Skripts gibt es die Autoloads noch nicht
var spiel: Node
var tasten: Array
var lage := ""
## Dieser Knopf beendet das Spiel
var nach_hause := ""
var funde := {}
var niederlagen := 0
var _zuletzt: Array[String] = []
var _starr := 0.0
var _szene := ""
var _welt: Node


## Schreibt Fehler mit, auch aus der Engine
class Horcher extends Logger:
	var neu: Array[String] = []
	var riegel := Mutex.new()

	func _log_error(_f: String, datei: String, zeile: int, code: String, grund: String, _e: bool, art: int, spuren: Array[ScriptBacktrace]) -> void:
		riegel.lock()
		var s := "%s %s:%d %s | %s" % ["SKRIPT" if art == ERROR_TYPE_SCRIPT else "ENGINE", datei, zeile, grund, code]
		for spur in spuren:
			for i in mini(spur.get_frame_count(), 6):
				s += "\n      von %s:%d %s" % [spur.get_frame_file(i), spur.get_frame_line(i), spur.get_frame_function(i)]
		neu.append(s)
		riegel.unlock()

	func hole() -> Array[String]:
		riegel.lock()
		var l := neu.duplicate()
		neu.clear()
		riegel.unlock()
		return l


func _initialize() -> void:
	OS.add_logger(horcher)
	_spiele.call_deferred()


func _spiele() -> void:
	var a := OS.get_cmdline_user_args()
	spiel = root.get_node("Spiel")
	tasten = load("res://skripte/kern/belegung.gd").STANDARD.keys()
	nach_hause = root.get_node("Texte").text("menue.beenden")
	wuerfel.seed = a[1].to_int()
	spiel.zufall.seed = wuerfel.seed
	if a.size() > 3 and a[3] == "frei":
		spiel.setze_uebungsstand(a[0].to_int())
		spiel.stand.merker.fest = "danach"
		spiel.speichere()
		spiel.lies_stand()
		spiel.springe_frei(a[0].to_int())
	else:
		spiel.starte_zone(a[0].to_int())
	while spiel.laedt or not spiel.laeuft():
		await process_frame
	root.get_node("Ereignisse").fistus_verliert.connect(func() -> void:
		niederlagen += 1
		_merke("Niederlage"))
	root.get_node("Ereignisse").schandtat.connect(func(art: String, _ort: Vector3, _wer: Node) -> void: _merke("Tat " + art))
	if a.size() > 3:
		lage = a[3]
		await _warte(1.0)
		if lage == "frei":
			pass
		elif lage.begins_with("boss:"):
			spiel.zone.starte_boss(lage.get_slice(":", 1), lage.get_slice(":", 2).to_int())
		else:
			spiel.zone.call(lage)
	while zeit < a[2].to_float() * 60.0:
		if spiel.laedt or not spiel.laeuft():
			if not await _im_menue():
				break
		elif spiel.fistus == null:
			await _warte(0.1)
		else:
			await _in_der_zone()
	while spiel.laedt:
		await process_frame
	_schau_nach_fehlern()
	print("ZUFALLSSPIELER Zone %s, Startwert %s: %.0f s, %d Niederlagen, %d Punkte, %d Funde" % [a[0], a[1], zeit, niederlagen, spiel.stand.punkte, funde.size()])
	quit(1 if funde else 0)


## Endabrechnung, Abspann und Hauptmenü: Knöpfe drücken, nur nicht den zum Beenden
func _im_menue() -> bool:
	_starr += 0.1
	if _starr > MENUE_HOECHSTENS:
		_melde("MENÜ HÄNGT %s" % current_scene)
		return false
	if not spiel.laedt and wuerfel.randf() < 0.12:
		var knoepfe := root.find_children("*", "Button", true, false).filter(func(b: Button) -> bool:
			return b.is_visible_in_tree() and not b.disabled and b.text != nach_hause)
		if knoepfe and wuerfel.randf() < 0.75:
			var b: Button = knoepfe[wuerfel.randi() % knoepfe.size()]
			_merke("Knopf " + b.text)
			b.pressed.emit()
		else:
			var e := InputEventKey.new()
			e.physical_keycode = [KEY_E, KEY_ESCAPE, KEY_SPACE, KEY_ENTER, KEY_DOWN][wuerfel.randi() % 5]
			e.keycode = e.physical_keycode
			e.pressed = true
			_merke("Taste " + OS.get_keycode_string(e.keycode))
			Input.parse_input_event(e)
			await _warte(0.1)
			e = e.duplicate()
			e.pressed = false
			Input.parse_input_event(e)
	await _warte(0.1)
	return true


func _in_der_zone() -> void:
	var f: Node3D = spiel.fistus
	if current_scene != _welt:
		_welt = current_scene
		_starr = 0.0
	if f.global_position.y < -6.0 or not f.global_position.is_finite():
		_melde("GEFALLEN bei %s" % f.global_position)
		f.global_position = Vector3(0, 2, 0)
	_miss_stillstand(f)
	if paused and not spiel.szene and spiel.ist_pause():
		await _warte(0.3)
		if spiel.ist_pause():
			spiel.pause.schliesse()
		await _warte(0.1)
		return
	_laufe()
	_schaue(f)
	await _handle(f)
	# Inzwischen kann die Zone neu geladen sein
	if not is_instance_valid(f) or spiel.fistus != f:
		return
	if not lage.is_empty() and wuerfel.randf() < 0.05:
		_hau_den_boss(f)
	if spiel.szene and wuerfel.randf() < 0.02 and spiel.szene.has_method("ende"):
		_merke("überspringt")
		spiel.szene.ende()
	await _warte(wuerfel.randf_range(0.02, 0.5))


func _miss_stillstand(f: Node3D) -> void:
	if spiel.szene:
		var name_: String = spiel.szene.get_script().get_global_name()
		if name_ != _szene:
			_merke("Szene " + name_)
			_szene = name_
			_starr = 0.0
		_starr += 0.3
		if _starr > SZENE_HOECHSTENS:
			_melde("SZENE HÄNGT " + name_)
			_starr = 0.0
			spiel.szene.ende()
	elif f.kann_steuern() or f.raserei_zeit > 0.0 or paused:
		_starr = 0.0
		_szene = ""
	else:
		_starr += 0.3
		if _starr > STARR_HOECHSTENS:
			_melde("STEUERUNG WEG")
			_starr = 0.0


func _laufe() -> void:
	const RICHTUNGEN: Array[String] = ["vor", "links", "zurueck", "rechts"]
	for t in RICHTUNGEN:
		Input.action_release(t)
	if wuerfel.randf() < 0.8:
		Input.action_press("vor" if wuerfel.randf() < 0.65 else RICHTUNGEN[wuerfel.randi() % 4])


func _schaue(f: Node3D) -> void:
	if wuerfel.randf() < 0.55:
		var nah := get_nodes_in_group(GRUPPEN[wuerfel.randi() % GRUPPEN.size()]).filter(func(n: Node) -> bool:
			return n is Node3D and n.is_inside_tree() and n != f and n.global_position.distance_to(f.global_position) < 6.0)
		if nah:
			var z: Node3D = nah[wuerfel.randi() % nah.size()]
			f.schaue_an(z.global_position + Vector3.UP * wuerfel.randf_range(0.1, 1.2))
			_merke("schaut auf %s" % z.name)
	else:
		f.rotation.y += wuerfel.randf_range(-1.6, 1.6)


func _handle(f: Node3D) -> void:
	var w := wuerfel.randf()
	if w < 0.02:
		_springe(f)
	elif w < 0.05:
		if spiel.hand == null:
			spiel.hand = load("res://skripte/welt/sache.gd").neu(SACHEN[wuerfel.randi() % SACHEN.size()])
			_merke("bekommt " + spiel.hand.art)
	elif w < 0.06:
		_merke("Pause")
		spiel.pausiere()
	elif w < 0.075:
		spiel.koerper.leben = 100.0
	elif w < 0.09:
		spiel.koerper.pegel = wuerfel.randf_range(0.0, 130.0)
		_merke("Pegel %.0f" % spiel.koerper.pegel)
	elif w < 0.1:
		spiel.koerper.wut = 100.0
		_merke("Wut")
	elif w < 0.75:
		var t: String = tasten[wuerfel.randi() % tasten.size()]
		if t == "karte" and wuerfel.randf() < 0.7:
			t = "schlagen"
		_merke("+" + t)
		Input.action_press(t)
		await _warte([0.05, 0.05, 0.3, 1.0, 2.0][wuerfel.randi() % 5])
		Input.action_release(t)


## An eine andere Stelle, neben etwas Benutzbares. Nicht in Szenen, im Griff, auf dem Trip oder der Party
func _springe(f: Node3D) -> void:
	if spiel.szene or f.gehalten or spiel.zone.get("party") != null or spiel.zone.get("trip") != null or not f.kann_steuern():
		return
	var ziele := get_nodes_in_group("benutzbar").filter(func(n: Node) -> bool: return n is Node3D and n.is_inside_tree())
	if ziele.is_empty():
		return
	var ort := NavigationServer3D.map_get_closest_point(f.get_world_3d().navigation_map, ziele[wuerfel.randi() % ziele.size()].global_position)
	if ort != Vector3.ZERO:
		f.global_position = ort + Vector3.UP * 0.1
		_merke("springt nach %s" % ort.snappedf(0.1))


## Zufällige Schläge besiegen keinen Boss, und dahinter liegt noch viel Spiel
func _hau_den_boss(f: Node3D) -> void:
	for k: Node3D in get_nodes_in_group("figuren"):
		if k.ist_boss and not k.liegt and k.global_position.distance_to(f.global_position) < 12.0:
			_merke("harter Treffer auf %s" % k.name)
			k.nimm_treffer(load(TREFFER).neu(f, "schwer", 150.0).ziele(k))
			return


func _warte(sekunden: float) -> void:
	for i in maxi(1, int(sekunden * 60.0)):
		await physics_frame
		zeit += 1.0 / 60.0
	_schau_nach_fehlern()


func _schau_nach_fehlern() -> void:
	for e in horcher.hole():
		_melde(e)


func _merke(t: String) -> void:
	_zuletzt.append("%.1f %s" % [zeit, t])
	if _zuletzt.size() > 14:
		_zuletzt.pop_front()


## Jeder Fund nur einmal, mit dem, was er davor getan hat
func _melde(t: String) -> void:
	var kurz := t.get_slice("\n", 0)
	if funde.has(kurz):
		return
	funde[kurz] = true
	print("FUND Zone %d, %.1f s: %s\n   davor: %s" % [spiel.stand.zone, zeit, t, " / ".join(_zuletzt)])
