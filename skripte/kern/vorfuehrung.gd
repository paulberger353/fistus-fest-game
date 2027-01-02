class_name Vorfuehrung
extends Node
## Stellt nach dem Laden den Zustand aus den Startangaben her, spult vor und macht das Foto.

const HAND := {"flasche": "flasche_gruen", "dose": "dose", "becher": "becher", "wurf": "flasche_gruen"}
## Handlungen ohne Gegner: So sieht Fistus sich selbst dabei
const HANDLUNG := {"pinkeln": "pinkeln", "trinken": "konsumieren", "greifen": "benutzen", "beleidigen": "beleidigen", "ausweichen": "ausweichen", "laufen": "vor", "schnippen": "schnippen", "lied": "lied"}
const ANGRIFF := {"kopfnuss": "kopfnuss", "flasche": "flasche", "dose": "flasche", "becher": "flasche", "schwingen": "packen", "gepackten_werfen": "packen", "raserei": "raserei", "amok_schlag": "raserei", "amok_schleudern": "raserei", "amok_stampfen": "raserei", "amok_bruellen": "raserei"}

var ort := {}
## Weitere Standpunkte derselben Zone: --ort=a,b,c mit --foto=ORDNER/ macht ein Bild je Standpunkt
var weitere: Array[Dictionary] = []
var boss := ""
## Szene von Fistus, etwa kotzen oder filmriss_dixi
var szene := ""


func _init() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS


func _ready() -> void:
	await Spiel.zone_fertig
	var zone := Spiel.zone
	_setze_zustand()
	if not boss.is_empty():
		zone.starte_boss(boss.get_slice(":", 0), int(boss.get_slice(":", 1)) if ":" in boss else 1)
	var moment := Aufruf.wert("moment")
	if not ort.is_empty():
		_stelle_kamera(zone)
	var dauer := float(Aufruf.wert("zeit").get_slice(",", 0)) if not Aufruf.wert("zeit").is_empty() else 0.0
	if Aufruf.nimmt_auf() and not Aufruf.film():
		# Beim Vorspulen wird nichts gezeichnet, das spart ohne Grafikkarte Minuten
		Aufruf.male(false)
	if not Aufruf.wert("substanz").is_empty():
		Ausloeser.gib(Aufruf.wert("substanz"))
	if not Aufruf.wert("ausloesen").is_empty():
		# Erst müssen alle an ihrem Platz stehen
		await _warte(0.3)
	if not Aufruf.wert("ausloesen").is_empty() and not Ausloesen.starte(Aufruf.wert("ausloesen")) and not Ausloeser.loese_aus(Aufruf.wert("ausloesen")):
		printerr("Unbekannte Angabe: --ausloesen=" + Aufruf.wert("ausloesen"))
		get_tree().quit(1)
		return
	if not szene.is_empty():
		await _warte(0.3)
		Ausloeser.starte_szene(szene)
		await _warte(dauer)
	elif moment.begins_with("idee_"):
		await _warte(0.4)
		var name_ := moment.trim_prefix("idee_")
		Spiel.stand.dauerhaft.angriffe.erase(name_)
		Spiel.stand.dauerhaft.angriffe.append(name_)
		Ereignisse.angriff_gelernt.emit(name_)
		Idee.neu(name_).starte(zone)
		await _warte(maxf(dauer, 0.5))
	elif not moment.is_empty():
		if HANDLUNG.has(moment):
			await _handle(moment)
		else:
			await _greife_an(moment)
		await _warte(dauer)
	else:
		await _warte(maxf(dauer, 0.6))
	_sieh_gegner_an(zone)
	Aufruf.male(true)
	if not Aufruf.wert("neigung").is_empty() and is_instance_valid(Spiel.fistus):
		Spiel.fistus.neigung = deg_to_rad(float(Aufruf.wert("neigung")))
		await _warte(0.05)
	if not Aufruf.wert("foto").is_empty():
		get_tree().paused = true
		if "," in Aufruf.wert("zeit"):
			await _reihe(zone)
		elif not weitere.is_empty() or Aufruf.wert("foto").ends_with("/"):
			await _serie(zone)
		else:
			Aufruf.fotografieren(zone)
	queue_free()


## Mehrere Zeitpunkte in einem Lauf: --zeit=1,2.5,4 mit --foto=ORDNER/ macht ein Bild je Zeitpunkt
func _reihe(zone: Zone) -> void:
	var gut := true
	var zeiten := Aufruf.wert("zeit").split(",", false)
	for i in zeiten.size():
		if i > 0:
			get_tree().paused = false
			Aufruf.male(false)
			await _warte(float(zeiten[i]) - float(zeiten[i - 1]))
			_sieh_gegner_an(zone)
			Aufruf.male(true)
			get_tree().paused = true
		gut = await Aufruf.knipse(zone, Aufruf.wert("foto").path_join("%05.2f.png" % float(zeiten[i])), "%s %s" % [szene, zeiten[i]]) and gut
	get_tree().quit(0 if gut else 1)


## Mit --zwischen= dreht sich Fistus für das Bild zu dem, der ihm gerade in den Weg tritt
func _sieh_gegner_an(zone: Zone) -> void:
	if zone == null or zone.zwischen == null or not is_instance_valid(zone.zwischen.gegner) or Aufruf.wert("zwischen").is_empty():
		return
	var weg: Vector3 = zone.zwischen.gegner.global_position - Spiel.fistus.global_position
	Spiel.fistus.rotation.y = atan2(-weg.x, -weg.z)


func _serie(zone: Zone) -> void:
	var gut := true
	weitere.push_front(ort)
	for i in weitere.size():
		ort = weitere[i]
		if i > 0:
			get_tree().paused = false
			Aufruf.male(false)
			_stelle_kamera(zone)
			await _warte(0.6)
			Aufruf.male(true)
			get_tree().paused = true
		gut = await Aufruf.knipse(zone, Aufruf.wert("foto").path_join(ort.name + ".png"), ort.name) and gut
	get_tree().quit(0 if gut else 1)


func _warte(sekunden: float) -> void:
	var bis := sekunden * Engine.physics_ticks_per_second
	var n := 0
	while n < bis:
		await get_tree().physics_frame
		n += 1


func _setze_zustand() -> void:
	var k := Spiel.koerper
	for p: Array in [["leben", "leben"], ["pegel", "pegel"], ["drang", "drang"], ["wut", "wut"]]:
		if not Aufruf.wert(p[0]).is_empty():
			k.set(p[1], float(Aufruf.wert(p[0])))
	if not Aufruf.wert("wut").is_empty() and not Spiel.kann("raserei"):
		Spiel.stand.dauerhaft.angriffe.append("raserei")
	if not Aufruf.wert("wahn").is_empty():
		var stufe := clampi(int(Aufruf.wert("wahn")), 1, 4)
		Spiel.stand.dauerhaft.wahnsinn = 0.0 if stufe == 1 else Werte.zahl("fistus", "wahnsinn.stufe_%d" % stufe)
	var h := Aufruf.wert("hand")
	if h.is_empty():
		h = HAND.get(Aufruf.wert("moment"), Aufruf.wert("moment") if Waffen.ist(Aufruf.wert("moment")) else "")
	if not h.is_empty() and h != "leer":
		var s := Sache.aus_netzname(h)
		if s == null:
			printerr("Unbekannte Angabe: --hand=" + h)
			get_tree().quit(1)
			return
		Spiel.hand = s


func _stelle_kamera(zone: Zone) -> void:
	if ort.get("oben", false):
		var c := Camera3D.new()
		c.fov = ort.get("sichtfeld", 60.0)
		zone.add_child(c)
		c.look_at_from_position(ort.kamera, ort.blick, Vector3.FORWARD if absf(ort.kamera.x - ort.blick.x) + absf(ort.kamera.z - ort.blick.z) < 0.5 else Vector3.UP)
		c.make_current()
		zone.anzeige.visible = false
		return
	zone.anzeige.visible = true
	Spiel.fistus.kamera.make_current()
	Spiel.fistus.global_position = ort.kamera
	Spiel.fistus.schaue_an(ort.blick)


## Stellt einen Gast 1,2 m vor Fistus oder nimmt den Boss und schlägt zu, bis der Treffer sitzt.
func _greife_an(moment: String) -> void:
	var f := Spiel.fistus
	var zone := Spiel.zone
	var name_: String = {"wurf": "leicht", "schwingen": "schwingen", "gepackten_werfen": "gepackten_werfen"}.get(moment, moment)
	if ANGRIFF.has(moment) and not Spiel.kann(ANGRIFF[moment]):
		Spiel.stand.dauerhaft.angriffe.append(ANGRIFF[moment])
	Spiel.frisch.clear()
	f.gehalten = false
	var ziel: Kaempfer
	if not boss.is_empty():
		ziel = zone.sprecher.values().filter(func(k: Node) -> bool: return k is Kaempfer and k.ist_boss)[0]
		f.global_position = ziel.global_position + ziel.global_basis * Vector3(0, 0, -1.2)
	else:
		if ort.is_empty() and zone.foto_platz != Vector3.INF:
			f.global_position = zone.foto_platz
			f.rotation.y = deg_to_rad(zone.foto_blick)
		var g := Gast.neu("meckerer")
		g.leben = 100.0
		g.leben_max = 100.0
		g.gesteuert = true
		g.kaempft = false
		g.haltung = "stehen"
		g.position = f.global_position + f.vorn() * 1.2
		g.rotation.y = f.rotation.y + PI
		zone.add_child(g)
		ziel = g
	await _warte(0.35)
	f.schaue_an(ziel.mitte() + Vector3.UP * 0.3)
	var sitzt := [false]
	var merke := func(_t: Treffer, _z: Node) -> void: sitzt[0] = true
	Ereignisse.treffer.connect(merke)
	match moment:
		"wurf": f.haende.wirf()
		"raserei":
			Spiel.koerper.wut = 100.0
			f.beginne_raserei()
		"amok_schlag", "amok_schleudern", "amok_stampfen", "amok_bruellen":
			Spiel.koerper.wut = 100.0
			f.beginne_raserei()
			for w: float in [-0.6, 0.6, 1.1]:
				var h := Gast.neu()
				h.gesteuert = true
				h.kaempft = false
				h.position = f.global_position + f.vorn().rotated(Vector3.UP, w) * 2.0
				h.rotation.y = f.rotation.y + PI + w
				zone.add_child(h)
			await _warte(0.4)
			f.amoklauf.tue(moment.trim_prefix("amok_"))
			if moment == "amok_schleudern":
				await _warte(0.3)
				sitzt[0] = true
		"schwingen", "gepackten_werfen":
			f.angriffe.packe()
			await _warte(0.8)
			if moment == "schwingen":
				f.angriffe.schlage("schwingen")
				sitzt[0] = true
			else:
				_druecke("werfen")
				sitzt[0] = true
			await _warte(0.4)
		_: f.angriffe.schlage(name_)
	for i in 240:
		if sitzt[0]:
			break
		await get_tree().physics_frame
	Ereignisse.treffer.disconnect(merke)


## Drückt die Taste einer Handlung und hält sie bis zum Foto.
func _handle(moment: String) -> void:
	Spiel.frisch.clear()
	Spiel.fistus.gehalten = false
	if moment == "pinkeln":
		Spiel.koerper.drang = 90.0
	elif moment == "trinken" and Spiel.hand == null:
		Spiel.hand = Sache.aus_netzname("flasche_gruen")
	elif moment == "lied":
		# Einer, der ihn garantiert auslacht
		var g := Gast.neu("meckerer")
		g.gesteuert = true
		g.position = Spiel.fistus.global_position + Spiel.fistus.vorn() * 2.2
		g.rotation.y = Spiel.fistus.rotation.y + PI
		Spiel.zone.add_child(g)
		Spiel.fistus.anquatschen.kenner_da = true
	await _warte(0.3)
	Testspieler.taste(HANDLUNG[moment], true)


func _druecke(aktion: String) -> void:
	Testspieler.taste(aktion, true)
	await _warte(0.05)
	Testspieler.taste(aktion, false)
