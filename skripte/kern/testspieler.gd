class_name Testspieler
extends Node
## Spielt ohne Bedienung durch, nur mit erzeugten Tasten- und Mausereignissen.
## Die Zone nennt das nächste Ziel: name, tat und ort, ziel oder taste.
## Er prüft, ob das Spiel durchspielbar ist, nicht ob es Spaß macht.

const OHNE_ZIEL := 120.0
const HOECHSTENS := 5400.0
const NIEDERLAGEN := 6
## So lange versucht er, an Wütenden vorbeizukommen, dann haut er sie um
const VORBEI := 8.0

var _seit := 0.0
var _ganz := 0.0
var _gekannt := {}
var _name := ""
var _gedrueckt := {}
var _tipp := {}
var _pfad := PackedVector3Array()
var _pfad_zeit := 0.0
var _pfad_ziel := Vector3.INF
var _steht := 0.0
## So oft kam er hintereinander nicht von der Stelle
var _fest := 0
var _seitwaerts := 0.0
var _seite := 1.0
var _alt := Vector3.ZERO
var _tipp_pause := 0.0
var _niederlagen := 0
var _zone_nr := 0
## Mit --bis=frei: wann er nach dem Abspann aufgewacht ist, und wie lange er danach noch durchhalten muss
var _wach_seit := -1.0
const WACH := 300.0
var _fertig := false
var _ausweich := 0.0
## So lange sitzt ihm schon ein Wütender auf der Pelle, während er woanders hin will
var _bedraengt := 0.0
## Wird er beim Trinken dauernd gestört, kämpft er erst einmal weiter
var _schlucke := 0
var _durst_ort := Vector3.INF
var _durst_zeit := 0.0
var _durst_lang := 0.0
var _durst_pause := 0.0
## Wonach er gerade greift, nur für die Meldung beim Hängen
var _greift: Node3D


func _init() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS


func beginne() -> void:
	Spiel.zufall.seed = int(Aufruf.wert("saat")) if not Aufruf.wert("saat").is_empty() else 11
	seed(11)
	Ereignisse.fistus_verliert.connect(func() -> void: _niederlagen += 1)
	Spiel.zone_fertig.connect(func(n: int) -> void:
		_melde("Zone %d" % n)
		_gekannt.clear()
		_seit = 0.0
		_zone_nr = n
		if Spiel.stand.merker.fest == "danach" and _wach_seit < 0.0:
			_wach_seit = _ganz
			_melde("Aufgewacht, ab hier fünf Minuten freies Spiel")
		if Spiel.ist_frei():
			Spiel.stand.zaehle("frei_wechsel")
		if Aufruf.wert("bis") == "zone%d" % n:
			_ende("DURCHLAUF OK bis Zone %d (Weg %s, %d s)" % [n, Aufruf.wert("weg"), _ganz], 0))
	if Aufruf.hat("laut"):
		Ereignisse.sprechblase.connect(func(wer: Node, text: String, _d: float) -> void: _melde("    %s: %s" % [wer.name_text if wer is Kaempfer else "Fistus" if wer is Fistus else "?", text]))
	var ab := Aufruf.wert("szene")
	if ab.begins_with("zone"):
		Spiel.setze_uebungsstand(int(ab.trim_prefix("zone")))
		Spiel.speichere()
		Spiel.lade_szene(ab)
	else:
		Spiel.neues_spiel()


static func taste(aktion: String, an: bool) -> void:
	for vorlage in InputMap.action_get_events(aktion):
		var e: InputEvent = vorlage.duplicate()
		e.set("pressed", an)
		Input.parse_input_event(e)
		return


static func maus(pixel: Vector2) -> void:
	var e := InputEventMouseMotion.new()
	e.relative = pixel
	e.screen_relative = pixel
	Input.parse_input_event(e)


func _melde(text: String) -> void:
	print("[%6.1f s] %s" % [_ganz, text])


func _halte(aktion: String, an: bool) -> void:
	if _gedrueckt.get(aktion, false) != an:
		_gedrueckt[aktion] = an
		taste(aktion, an)


func _tippe(aktion: String, dauer := 0.06) -> void:
	if _tipp.has(aktion) or _tipp_pause > 0.0:
		return
	_tipp[aktion] = dauer
	_tipp_pause = dauer + 0.06
	taste(aktion, true)


func _lasse_los() -> void:
	for a: String in _gedrueckt:
		_halte(a, false)


func _physics_process(delta: float) -> void:
	if _fertig:
		return
	if not Spiel.laedt:
		_ganz += delta
		_seit += delta
	_tipp_pause -= delta
	_ausweich -= delta
	_durst_pause -= delta
	for a: String in _tipp.keys():
		_tipp[a] -= delta
		if _tipp[a] <= 0.0:
			_tipp.erase(a)
			taste(a, false)
	if Spiel.laedt:
		_lasse_los()
		return
	if _wach_seit >= 0.0 and _ganz - _wach_seit > WACH:
		_ende("DURCHLAUF OK bis ins freie Spiel (Weg %s, %d s Spielzeit, %d Niederlagen, %d Punkte)" % [Aufruf.wert("weg"), _ganz, _niederlagen, Spiel.stand.punkte], 0)
		return
	if _seit > OHNE_ZIEL:
		_ende("HÄNGT in Zone %d bei „%s“, Fistus steht bei %s" % [_zone_nr, _name, Spiel.fistus.global_position if Spiel.fistus else Vector3.ZERO] + _lage(), 1)
		return
	if _ganz > HOECHSTENS or _niederlagen >= NIEDERLAGEN:
		_ende("ABGEBROCHEN nach %d s und %d Niederlagen" % [_ganz, _niederlagen], 1)
		return
	if Spiel.szene:
		_lasse_los()
		var z: Dictionary = Spiel.szene.naechstes_ziel()
		if not z.is_empty():
			_merke(z.name)
			if z.has("taste"):
				_tippe(z.taste)
		return
	if not Spiel.laeuft():
		_lasse_los()
		return
	if get_tree().paused:
		return
	_spiele(delta)


func _lage() -> String:
	var f := Spiel.fistus
	if f == null or not is_instance_valid(_greift):
		return ""
	var nah := []
	for k: Kaempfer in get_tree().get_nodes_in_group("figuren"):
		if k.abstand(f) < 2.5:
			nah.append("%s %s%s" % [k.kennung if not k.kennung.is_empty() else k.get_script().get_global_name(), k.global_position.snapped(Vector3.ONE * 0.1), " wütend" if k is Gegner and k.wuetend else ""])
	var gegner: Variant = Spiel.zone.naechstes_ziel().get("ziel")
	nah.append("Ziel bei %s" % gegner.global_position.snapped(Vector3.ONE * 0.1) if gegner is Node3D else "ohne Ziel")
	return ", greift nach %s bei %s, im Blick %s, Handlung %s, Boden %.1f, neben ihm %s" % [_greift.sache.art if _greift is Vorrat.Stueck else str(_greift), _greift.global_position, f.haende.ziel, f.handlung.get("name", "-"), f.boden_zeit, nah]


func _ende(text: String, code: int) -> void:
	_fertig = true
	_lasse_los()
	print(text)
	get_tree().quit(code)


func _merke(name_: String) -> void:
	_name = name_
	if not _gekannt.has(name_):
		_gekannt[name_] = true
		_seit = 0.0
		_melde(name_ + ("" if Spiel.fistus == null else "  (Leben %d, Pegel %d, Hand %s)" % [Spiel.koerper.leben, Spiel.koerper.pegel, Spiel.hand.art if Spiel.hand else "-"]))


func _spiele(delta: float) -> void:
	var f := Spiel.fistus
	if Spiel.zone.rauswurf:
		_lasse_los()
		_tippe("ausweichen")
		return
	var ziel := Spiel.zone.naechstes_ziel()
	if ziel.is_empty() or f == null or f.boden_zeit > 0.0:
		_lasse_los()
		return
	_merke(ziel.name)
	if ziel.tat == "pruefung":
		_lasse_los()
		_pruefung(ziel.pruefung)
		return
	if ziel.tat == "frei":
		_lasse_los()
		return
	# Schaumalarm: Finger in den Hals, sonst reißt der Film
	if Spiel.koerper.schaeumt:
		_lasse_los()
		_tippe("hals")
		return
	if _weiche_aus():
		return
	# Eingekesselt kommt er weder zur Tür noch zum Bier noch zu seinem Gegner, also erst Platz schaffen
	var kommt_nicht_hin: bool = ziel.tat in ["benutzen", "gehen"] or ziel.tat == "schlagen" and is_instance_valid(ziel.ziel) and f.global_position.distance_to(ziel.ziel.global_position) > 3.0
	var stoerer := _stoerer() if kommt_nicht_hin and not ziel.get("eilig", false) else null
	_bedraengt = _bedraengt + delta if stoerer else maxf(_bedraengt - delta * 2.0, 0.0)
	if stoerer and _bedraengt > VORBEI:
		_merke("Platz schaffen %d" % Spiel.stand.statistik.get("ko", 0))
		_kaempfe({"ziel": stoerer}, "schlagen", delta)
		return
	if not ziel.get("eilig", false):
		var trinken := _trinken(ziel)
		if trinken == "wartet":
			return
	match ziel.tat:
		"umsehen": maus(Vector2(30, 0))
		"warten": _lasse_los()
		"taste": _tippe(ziel.taste)
		"halten":
			if ziel.has("ort") and not _gehe(ziel.ort, 0.8, delta):
				return
			_lasse_los()
			# Liegt etwas in Reichweite, gehört die Taste dem Ding: erst wegschauen, zur Decke und im Kreis
			if is_instance_valid(Spiel.fistus.haende.ziel):
				maus(Vector2(25, -40))
			else:
				_halte(ziel.taste, true)
		"gehen":
			if _gehe(ziel.ort, 0.5, delta):
				_lasse_los()
		"benutzen": _benutze(ziel.ziel, delta)
		"schlagen": _kaempfe(ziel, "schlagen", delta)
		"treten": _kaempfe(ziel, "treten", delta)
		"beleidigen":
			var n: Node3D = ziel.ziel
			if _gehe(n.global_position, 3.0, delta):
				_lasse_los()
				if _schaue(_punkt(n)):
					_tippe("beleidigen")


## Der nächste Wütende, der ihm auf der Pelle sitzt
func _stoerer() -> Gegner:
	var bester: Gegner
	for k: Kaempfer in get_tree().get_nodes_in_group("figuren"):
		if k is Gegner and k.wuetend and not k.liegt and k.abstand(Spiel.fistus) < 2.2 and (bester == null or k.abstand(Spiel.fistus) < bester.abstand(Spiel.fistus)):
			bester = k
	return bester


## Weicht jedem aus, der gleich trifft
func _weiche_aus() -> bool:
	if _ausweich > 0.0:
		return false
	var f := Spiel.fistus
	for k: Kaempfer in get_tree().get_nodes_in_group("figuren"):
		if k is Gegner and k.soll_ausweichen() and k.abstand(f) < k.gefahr():
			_ausweich = 0.45
			_halte("vor", false)
			_halte("rennen", false)
			_halte("rechts", true)
			_tipp_pause = 0.0
			_tippe("ausweichen")
			return true
	return false


## Volles Getränk in der Hand und Zeit dafür? Dann weg damit. Sonst Nachschub holen, wenn der Pegel fällt.
func _trinken(ziel: Dictionary) -> String:
	var f := Spiel.fistus
	var k := Spiel.koerper
	if f.handlung.get("name", "") == "konsumieren" and not f.setzt_ab():
		return "wartet"
	if _durst_pause > 0.0:
		return ""
	if Spiel.hand == null or not Spiel.hand.voll():
		_schlucke = 0
	else:
		_durst_lang = 0.0
	if Spiel.hand and Spiel.hand.voll() and f.ist_frei() and (k.leben < 75.0 or k.pegel < 60.0 or Spiel.hand.pflicht):
		_lasse_los()
		if _tipp_pause <= 0.0:
			_schlucke += 1
			if _schlucke > 3:
				_schlucke = 0
				_durst_pause = 5.0
				return ""
			_tippe("konsumieren")
		return "wartet"
	# Steht der Gegner schon vor ihm, kommt er an kein Getränk vorbei
	if ziel.tat == "schlagen" and k.leben >= 30.0 and k.pegel >= 8.0 and f.global_position.distance_to(ziel.ziel.global_position) < 2.5:
		return ""
	var not_ := k.pegel < 20.0 or k.leben < 30.0
	if (not_ or Spiel.kampf.angreifer() == 0 and not ziel.get("boss", false)) and (k.pegel < 35.0 or k.leben < 45.0) and Spiel.zone.nummer >= 1 and Spiel.stand.dauerhaft.pflichtbier:
		var v := _naechstes_getraenk()
		if v:
			# Verstellt ihm einer den Weg zum Bier, haut er erst mal den um
			if f.global_position.distance_to(_durst_ort) > 1.2:
				_durst_ort = f.global_position
				_durst_zeit = 0.0
			_durst_zeit += get_physics_process_delta_time()
			# Kreist er nur darum herum, gibt er nach einer Weile ebenfalls auf
			_durst_lang += get_physics_process_delta_time()
			if _durst_zeit > 3.0 or _durst_lang > 12.0:
				_durst_zeit = 0.0
				_durst_lang = 0.0
				_durst_pause = 8.0
				return ""
			_benutze(v, get_physics_process_delta_time())
			return "wartet"
	return ""


func _naechstes_getraenk() -> Node3D:
	var f := Spiel.fistus
	var bester: Node3D
	var weit := 25.0
	for n: Node3D in get_tree().get_nodes_in_group("benutzbar"):
		if n is Vorrat.Stueck and n.sache.ist_getraenk() and n.sache.voll() and Spiel.zone.erreichbar(n):
			var d := n.global_position.distance_to(f.global_position)
			if d < weit:
				weit = d
				bester = n
		elif n is Benutzbar and n.aktiv and n.wort == Texte.text("wort.zapfen"):
			# Der Weg zum Zapfhahn lohnt sich nur, wenn sonst nichts dasteht
			var d := n.global_position.distance_to(f.global_position) + 6.0
			if d < weit:
				weit = d
				bester = n
	return bester


func _punkt(n: Node3D) -> Vector3:
	if n is Kaempfer:
		return n.mitte()
	return n.griffpunkt() if n.has_method("griffpunkt") else n.global_position + Vector3.UP * 0.8


## Dreht den Blick mit der Maus. true, sobald er fast darauf zeigt.
func _schaue(ort: Vector3, nur_waagerecht := false) -> bool:
	var f := Spiel.fistus
	var weg := ort - f.augen()
	var links := angle_difference(f.rotation.y, atan2(-weg.x, -weg.z))
	var hoch := 0.0 if nur_waagerecht else atan2(weg.y, Vector2(weg.x, weg.z).length()) - f.neigung
	var je := Werte.zahl("fistus", "kamera.maus") * float(Einstellungen.werte.maus)
	var grenze := deg_to_rad(12.0)
	maus(Vector2(-clampf(links, -grenze, grenze) / je, -clampf(hoch, -grenze, grenze) / je))
	return absf(links) < 0.12 and absf(hoch) < 0.16


## Läuft über das Wegenetz. true, sobald er nah genug ist.
func _gehe(ort: Vector3, nah: float, delta: float) -> bool:
	var f := Spiel.fistus
	var hier := f.global_position
	if Vector2(ort.x - hier.x, ort.z - hier.z).length() <= nah and absf(ort.y - hier.y) < 1.8:
		return true
	# Eingekeilt zwischen Kisten und Leuten: Der Nächste muss weg
	if _fest > 5:
		for k: Kaempfer in get_tree().get_nodes_in_group("figuren"):
			if not k.liegt and k.abstand(f) < 1.2:
				_lasse_los()
				if _schaue(_punkt(k)) and f.ist_frei():
					_tippe("schlagen")
				return false
		_fest = 0
	_pfad_zeit -= delta
	if _pfad_zeit <= 0.0 or _pfad_ziel.distance_to(ort) > 0.7:
		_pfad_zeit = 0.5
		_pfad_ziel = ort
		_pfad = NavigationServer3D.map_get_path(f.get_world_3d().navigation_map, hier, ort, true)
	while _pfad.size() > 0 and Vector2(_pfad[0].x - hier.x, _pfad[0].z - hier.z).length() < 0.4:
		_pfad.remove_at(0)
	var naechster := _pfad[0] if _pfad.size() > 0 else ort
	var gerade := _schaue(Vector3(naechster.x, f.augen().y, naechster.z))
	_halte("vor", gerade or absf(angle_difference(f.rotation.y, atan2(hier.x - naechster.x, hier.z - naechster.z))) < 0.7)
	_halte("rennen", hier.distance_to(ort) > 3.5)
	# Steht jemand im Weg, geht er zur Seite
	_steht = _steht + delta if hier.distance_to(_alt) < 0.012 else maxf(_steht - delta * 2.0, 0.0)
	if hier.distance_to(_alt) > 0.012:
		_fest = 0 if _steht <= 0.0 else _fest
	_alt = hier
	if _steht > 0.5:
		_steht = 0.0
		_fest += 1
		_seitwaerts = 0.6
		_seite = -_seite
	_seitwaerts -= delta
	_halte("rechts", _seitwaerts > 0.0 and _seite > 0.0)
	_halte("links", _seitwaerts > 0.0 and _seite < 0.0)
	return false


func _benutze(n: Node3D, delta: float) -> void:
	_greift = n
	var f := Spiel.fistus
	var punkt := _punkt(n)
	if not _gehe(Vector3(punkt.x, n.global_position.y, punkt.z), Werte.zahl("welt", "benutzen.reichweite") * 0.8, delta):
		return
	_lasse_los()
	if _schaue(punkt) and f.haende.ziel == n and f.ist_frei():
		_tippe("benutzen")
	elif f.haende.ziel != n:
		# Aus zu großer Nähe oder schräg ist manches nicht zu greifen
		_steht += delta
		if _steht > 1.0:
			_steht = 0.0
			_tippe(["vor", "rechts", "links", "zurueck"][randi() % 4], 0.15)


func _kaempfe(ziel: Dictionary, taste_: String, delta: float) -> void:
	var n: Node3D = ziel.ziel
	var weite: float = ziel.get("weite", 1.25)
	if not _gehe(n.global_position, weite, delta):
		return
	_lasse_los()
	if _schaue(_punkt(n)) and (Spiel.fistus.ist_frei() or Spiel.fistus.setzt_ab()):
		_tippe(taste_)


## Hält die Wasserwaage in der Mitte und antwortet richtig
func _pruefung(p: Pruefung) -> void:
	if not is_instance_valid(p):
		return
	var n := p.waage.neigung
	if absf(n) > 0.4:
		# maus nach rechts gibt negative Drehung
		maus(Vector2(clampf(n / Werte.zahl("zonen", "pruefung.maus") * 0.25, -40.0, 40.0), 0))
	if p.wartet_auf_antwort() and p._zeit > 1.0:
		_tippe("antwort_%d" % (p.richtig + 1))
