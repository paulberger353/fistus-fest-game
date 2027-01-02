class_name Filmriss
extends Zwischenszene
## Zu viel getrunken: umkippen, Texttafel, Außenansicht am Aufwach-Ort, aufstehen.

var ort := ""
var platz: Aufwachort
var fundstueck := ""

var _kamera: Camera3D
var _von := Transform3D.IDENTITY
var _tafel: Control
var _taste: Tastentext
var _teil := 0
var _befreit := -1.0


func _init() -> void:
	super()
	kennung = "filmriss"


func _spiele() -> void:
	var f := Spiel.fistus
	if ort.is_empty():
		ort = Aufwachort.waehle(Spiel.zone)
	fundstueck = waehle_fundstueck()
	f.brich_ab()
	f.angriffe.lass_los()
	_kamera = Camera3D.new()
	_kamera.process_mode = Node.PROCESS_MODE_ALWAYS
	_kamera.fov = f.kamera.fov
	add_child(_kamera)
	_von = f.kamera.global_transform
	_kamera.global_transform = _von
	_kamera.make_current()
	Ton.spiele("knie_knackt")
	Ton.stimme(f, "seufzen")


## Zufällig eines, das er gerade nicht trägt
static func waehle_fundstueck() -> String:
	var frei := Aussehen.FUNDSTUECKE.filter(func(n: String) -> bool: return not n in Spiel.stand.kleidung)
	if Tarnung.traegt_alles():
		# Ein ganzer Udo behält Perücke und Brille, wenn es noch etwas für Hals oder Arme gibt
		var daneben := frei.filter(func(n: String) -> bool: return not Aussehen.stelle(n) in ["kopf", "augen"])
		frei = daneben if not daneben.is_empty() else frei
	return frei[Spiel.zufall.randi() % frei.size()]


## Zieht ein Fundstück an, was an dieser Stelle saß, ist weg.
static func ziehe_an(name_: String) -> void:
	Aussehen.ziehe_an(name_)


func _schritt(_delta: float) -> void:
	var kippt := Werte.zahl("fistus", "filmriss.umkippen")
	Rauschton.dumpf = clampf(zeit / kippt, 0.0, 1.0) if zeit < Werte.zahl("fistus", "filmriss.tafel") else 0.0
	if zeit < kippt:
		var f := zeit / kippt
		_kamera.global_transform = _von.translated(Vector3.DOWN * 1.25 * f * f).rotated_local(Vector3.BACK, deg_to_rad(62.0) * f * f)
		schwarz(smoothstep(0.55, 1.0, f))
		return
	if _teil == 0:
		_teil = 1
		_zeige_tafel()
	if zeit >= Werte.zahl("fistus", "filmriss.tafel") and _teil == 1:
		_teil = 2
		_wache_auf()
	if zeit >= Werte.zahl("fistus", "filmriss.aussen") and _teil == 2:
		_teil = 3
		_schaue_selbst()
	if _teil == 3:
		if _befreit < 0.0:
			if Input.is_action_just_pressed("benutzen"):
				_befreit = 0.0
				_taste.visible = false
				Ton.stimme(Spiel.fistus, "schnaufen")
		else:
			_befreit += _delta
			var f := clampf(_befreit / Werte.zahl("fistus", "filmriss.aufstehen"), 0.0, 1.0)
			platz.befreie(_kamera, f)
			if f >= 1.0:
				ende()


func _zeige_tafel() -> void:
	schwarz(1.0)
	_tafel = Control.new()
	_tafel.set_anchors_preset(Control.PRESET_FULL_RECT)
	flaeche.add_child(_tafel)
	var gross := Flaechen.text(Texte.text("filmriss.titel"), 110, "titel", Flaechen.GELB)
	Flaechen.setze(gross, Flaechen.Anker.MITTE, 260, 300, 1400, 160)
	_tafel.add_child(gross)
	var satz := Flaechen.text(Texte.zufall("filmriss"), 48, "blase")
	satz.name = "Satz"
	Flaechen.setze(satz, Flaechen.Anker.MITTE, 310, 490, 1300, 240)
	_tafel.add_child(satz)
	Ton.stimme(Spiel.fistus, "schnarchen")
	Ton.spiele("menge_lachen", null, "menge", "Umgebung")


## Von außen: Fistus am fremden Ort mit etwas, das ihm nicht gehört
func _wache_auf() -> void:
	_tafel.queue_free()
	schwarz(0.0)
	ziehe_an(fundstueck)
	platz = Aufwachort.neu(ort, Spiel.zone)
	add_child(platz)
	platz.stelle_auf()
	platz.zeige_von_aussen(_kamera)


func _schaue_selbst() -> void:
	platz.zeige_von_innen(_kamera)
	_taste = Flaechen.text(Texte.text("filmriss.aufstehen"), 40, "blase", Flaechen.GELB)
	_taste.pocht = true
	Flaechen.setze(_taste, Flaechen.Anker.UNTEN_MITTE, 660, 800, 600, 70)
	flaeche.add_child(_taste)


## Gilt auch beim Überspringen
func _ergebnis() -> void:
	Rauschton.dumpf = 0.0
	if _teil < 2:
		ziehe_an(fundstueck)
	if platz == null:
		platz = Aufwachort.neu(ort, Spiel.zone)
		add_child(platz)
		platz.stelle_auf()
	platz.raeume_auf()
	var f := Spiel.fistus
	Spiel.koerper.nach_filmriss()
	Spiel.stand.zaehle("filmrisse")
	Spiel.stand.dauerhaft["filmriss_ort"] = ort
	f.haende.leere()
	f.global_position = platz.freier_boden()
	f.rotation.y = platz.blick
	f.neigung = 0.0
	f.boden_zeit = 0.0
	f.schutz_zeit = Werte.zahl("fistus", "filmriss.schutz")
	f.velocity = Vector3.ZERO
	f.kamera.make_current()
	Aussehen.wende_an(f.figur, -1, Spiel.stand.kleidung, true)
	# Die Security hat ihn inzwischen vergessen
	var aerger: Variant = Spiel.zone.get("aerger")
	if aerger is Node:
		aerger.set("stand", 0.0)
	_erhole_gegner()
	Ereignisse.schandtat.emit("blackout", f.global_position, null)
	f.sagt(Texte.text("fistus.filmriss"))


## Gegner nutzen die Pause, fallen aber nie in eine frühere Phase zurück. Dann warten sie auf ihn.
func _erhole_gegner() -> void:
	for k: Kaempfer in get_tree().get_nodes_in_group("figuren"):
		if not k is Gegner or k.liegt or not (k.wuetend or k is Boss and k.kampf_laeuft):
			continue
		var bis := k.leben_max
		if k is Boss and k.phase >= 2 and k.phase - 2 < k.kerben.size():
			bis = k.kerben[k.phase - 2]
		k.nutze_filmriss(Werte.zahl("fistus", "filmriss.erholung"), bis, Werte.zahl("fistus", "filmriss.schutz"))


func naechstes_ziel() -> Dictionary:
	return {"name": "Filmriss", "taste": "benutzen"} if _teil == 3 and _befreit < 0.0 else {}
