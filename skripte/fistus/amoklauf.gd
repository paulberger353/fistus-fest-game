class_name Amoklauf
extends Node
## Volle Wut: Fistus bleibt voll steuerbar und unverwundbar, vier Tasten bedeuten so lange etwas anderes.
## An der Belegung ändert sich nichts. Solange fistus.raserei_zeit läuft, nimmt niemand außer diesem Knoten die Tasten an,
## danach gelten sie von selbst wieder wie vorher, egal ob er ausschnauft, eine Szene beginnt oder neu geladen wird.

## Aktion der Belegung -> was sie im Amoklauf tut, in der Reihenfolge der Leiste
const AKTIONEN := {"schlagen": "schlag", "konsumieren": "schleudern", "treten": "stampfen", "beleidigen": "bruellen"}

var fistus: Fistus
## So lange geht er schon
var laeuft_seit := 0.0
## Was er zuletzt getan hat und wie frisch das ist, 1 bis 0, für die Leiste
var zuletzt := ""
var frisch := 0.0
## So viele Treffer haben ihn schon verlängert, für das Aufleuchten der Leiste
var treffer := 0

var _an := false
var _hoechstens := 0.0
var _links := false
## Aktion -> Sekunden, bis sie wieder geht
var _pause := {}
## Im Sprung vor dem Stampfen: Sekunden in der Luft, unter 0 heißt nicht
var _luft := -1.0


## Beginnt ihn mit voller Dauer. Der Aufruf leert die Wut.
func beginne() -> void:
	fistus.brich_ab()
	fistus.angriffe.lass_los()
	Spiel.koerper.wut = 0.0
	_an = true
	laeuft_seit = 0.0
	treffer = 0
	zuletzt = ""
	frisch = 0.0
	_luft = -1.0
	_pause.clear()
	_hoechstens = Werte.zahl("kampf", "rasen.hoechstens")
	fistus.raserei_zeit = Werte.zahl("kampf", "rasen.dauer")
	fistus.figur.halte_oben("raserei")
	Ton.stimme(fistus, "bruellen")
	Ton.spiele("titel_knallt")
	Ereignisse.wucht.emit(0.1, 0.7)
	Druckwelle.neu(fistus.global_position, 3.0, Color("#ff5a36"))


## Schlussschlag im Trip: Es bleibt bei genau dieser Zeit, kein Treffer verlängert sie.
func nur_noch(dauer: float) -> void:
	fistus.raserei_zeit = dauer
	_hoechstens = laeuft_seit + dauer


## Anteil der Zeit, die noch bleibt. Voll heißt: so viel wie am Anfang oder mehr.
func rest() -> float:
	return clampf(fistus.raserei_zeit / Werte.zahl("kampf", "rasen.dauer"), 0.0, 1.0)


## Wie weit eine Aktion nach dem Benutzen wieder bereit ist
func bereit(tat: String) -> float:
	return 1.0 - clampf(_pause.get(tat, 0.0) / maxf(Werte.zahl("kampf", "amok_%s.pause" % tat), 0.01), 0.0, 1.0)


func in_der_luft() -> bool:
	return _luft >= 0.0


func _physics_process(delta: float) -> void:
	frisch = maxf(frisch - delta * 3.0, 0.0)
	if not _an:
		return
	if fistus.raserei_zeit <= 0.0:
		# Eine Szene hat ihn beendet
		_raeume_auf()
		return
	# Der Bildstopp bei jedem Treffer soll die Zeit nicht strecken, 18 s sind echte 18 s
	delta /= maxf(Engine.time_scale, 0.01)
	laeuft_seit += delta
	Spiel.koerper.wut = 0.0
	for tat: String in _pause:
		_pause[tat] = maxf(_pause[tat] - delta, 0.0)
	fistus.raserei_zeit = maxf(fistus.raserei_zeit - delta, 0.0)
	if fistus.raserei_zeit <= 0.0 and _luft < 0.0:
		_schnaufe()
		return
	fistus.raserei_zeit = maxf(fistus.raserei_zeit, 0.001)
	if _luft >= 0.0:
		_springe(delta * Engine.time_scale)
	elif Spiel.szene == null and fistus.boden_zeit <= 0.0 and not fistus.gehalten:
		_tasten()


func _tasten() -> void:
	if fistus.ausweicht() or not fistus.handlung.is_empty():
		return
	for aktion: String in AKTIONEN:
		var tat: String = AKTIONEN[aktion]
		# Zuschlagen geht auch mit gehaltener Taste immer weiter
		# Für den Sprung muss die Zeit bis zur Landung noch reichen
		if tat == "stampfen" and _hoechstens - laeuft_seit < 0.8:
			continue
		if (Input.is_action_just_pressed(aktion) or tat == "schlag" and Input.is_action_pressed(aktion)) and _pause.get(tat, 0.0) <= 0.0:
			tue(tat)
			return


## Führt eine der vier Taten aus.
func tue(tat: String) -> void:
	zuletzt = tat
	frisch = 1.0
	_pause[tat] = Werte.zahl("kampf", "amok_%s.pause" % tat)
	match tat:
		"schlag": _schlage()
		"schleudern": _schleudere()
		"stampfen": _stampfe()
		"bruellen": _bruelle()


## Jeder Treffer gibt etwas Zeit dazu, bis zur Obergrenze
func verlaengere() -> void:
	treffer += 1
	fistus.raserei_zeit = clampf(fistus.raserei_zeit + Werte.zahl("kampf", "rasen.je_treffer"), 0.0, maxf(_hoechstens - laeuft_seit, 0.0))


# --- Die vier Taten -------------------------------------------------------

func _schlage() -> void:
	_links = not _links
	var dauer := Werte.zahl("kampf", "amok_schlag.dauer")
	fistus.figur.spiele("schlag_links" if _links else "haken", dauer, "oben")
	fistus.beginne("amok_schlag", dauer, 0.42, func() -> void:
		var wie_viele := _treffe_rings(Werte.zahl("kampf", "amok_schlag.reichweite"), Werte.zahl("kampf", "amok_schlag.winkel"), "schlag")
		if wie_viele > 0:
			Ereignisse.wucht.emit(0.09, 0.6)
			Ton.spiele("kopf_kracht", fistus.global_position), 0.9)
	fistus.handlung.links = _links
	Ton.spiele("wischen", fistus.global_position)
	Ton.stimme(fistus, "schlag")


## Der Nächste ringsum fliegt. Wen er nicht heben kann, den rammt er weg.
func _schleudere() -> void:
	var dauer := Werte.zahl("kampf", "amok_schleudern.dauer")
	var opfer := _naechster(Werte.zahl("kampf", "amok_schleudern.reichweite"))
	if opfer:
		fistus.schaue_waagerecht(opfer.global_position)
		if not (opfer.nicht_packbar or opfer.unverwundbar or opfer.fliegt):
			fistus.angriffe.greife(opfer)
	fistus.figur.spiele("schleudern", dauer, "oben")
	Ton.spiele("nehmen", fistus.global_position)
	fistus.beginne("amok_schleudern", dauer, Figur.treffermoment("schleudern"), func() -> void:
		Ton.spiele("wischen", fistus.global_position)
		Ton.stimme(fistus, "schlag")
		var k := fistus.angriffe.gepackter
		if k == null:
			if is_instance_valid(opfer) and not opfer.liegt:
				_treffe(opfer, "schleudern")
			return
		fistus.angriffe.lass_los()
		var t := _baue(k, "schleudern")
		t.richtung = fistus.vorn()
		t.schaden *= fistus.angriffe.erster_faktor("raserei")
		k.werde_geworfen(t, Werte.zahl("kampf", "amok_schleudern.weite"))
		verlaengere()
		Ereignisse.wucht.emit(0.08, 0.6), 0.7)


## Er springt, und wo er landet, bebt der Boden.
func _stampfe() -> void:
	_luft = 0.0
	fistus.velocity.y = Werte.zahl("kampf", "amok_stampfen.sprung")
	fistus.beginne("amok_stampfen", Werte.zahl("kampf", "amok_stampfen.dauer"), 1.0, func() -> void: pass, 0.9)
	fistus.figur.spiele("stampfen", Werte.zahl("kampf", "amok_stampfen.dauer"))
	Ton.stimme(fistus, "schlag")
	Ton.spiele("wischen", fistus.global_position)


func _springe(delta: float) -> void:
	_luft += delta
	# Hinunter geht es schneller als hinauf, sonst schwebt er
	if fistus.velocity.y < 0.0:
		fistus.velocity.y -= Kaempfer.SCHWERKRAFT * 1.6 * delta
	if _luft < 0.12 or not fistus.is_on_floor() and _luft < 1.4:
		return
	_luft = -1.0
	fistus.handlung = {}
	var ort := fistus.global_position
	var weite := Werte.zahl("kampf", "amok_stampfen.reichweite")
	_treffe_rings(weite, 360.0, "stampfen")
	Druckwelle.neu(ort, weite, Color("#ffd9a0"), true)
	Ereignisse.wucht.emit(0.12, 1.0)
	fistus.sichtfeld_ruck = 1.6
	Ton.spiele("container_aufprall", ort)
	Ton.spiele("basstrommel", ort)
	get_tree().call_group("figuren", "lenke_ab", ort, 14.0, 2.0)


## Wer nah steht, fällt um, alle anderen rennen. Bosse stocken nur kurz.
func _bruelle() -> void:
	var dauer := Werte.zahl("kampf", "amok_bruellen.dauer")
	fistus.figur.spiele("bruellen", dauer)
	fistus.beginne("amok_bruellen", dauer, Figur.treffermoment("bruellen"), func() -> void:
		var weite := Werte.zahl("kampf", "amok_bruellen.reichweite")
		Druckwelle.neu(fistus.global_position + Vector3.UP * 1.3, weite, Color("#ff7a4a"))
		Druckwelle.neu(fistus.global_position + Vector3.UP * 1.7, weite * 0.7, Color("#ffd9a0"))
		Ereignisse.wucht.emit(0.1, 0.9)
		for k: Kaempfer in get_tree().get_nodes_in_group("figuren"):
			if not (k.liegt or k.fliegt or k.gepackt or k.unverwundbar) and k.abstand(fistus) <= weite:
				_erschrecke(k), 0.8)
	Ton.stimme(fistus, "bruellen")


func _erschrecke(k: Kaempfer) -> void:
	if k.ist_boss:
		k.betaeube(Werte.zahl("kampf", "amok_bruellen.boss"))
		return
	var weg := k.global_position - fistus.global_position
	weg.y = 0.0
	k.weiche(weg.normalized(), 4.0)
	# Wer einen Namen hat, wird noch gebraucht und läuft nicht aus dem Haus
	if k is Gast and k.kennung.is_empty() and not k.gesteuert and k.abstand(fistus) > Werte.zahl("kampf", "amok_bruellen.faellt"):
		Ton.stimme(k, "schrei")
		if k.wuetend:
			k.beruhige_dich()
		k.flieh()
	else:
		k.kippe_um(Werte.zahl("kampf", "amok_bruellen.liegt"))


# --- Treffen --------------------------------------------------------------

func _naechster(weite: float) -> Kaempfer:
	var bester: Kaempfer = null
	for z: Node3D in fistus.angriffe.suche(weite, 360.0):
		if z is Kaempfer and not z.fliegt and (bester == null or z.abstand(fistus) < bester.abstand(fistus)):
			bester = z
	return bester


func _treffe_rings(weite: float, winkel: float, tat: String) -> int:
	var zahl := 0
	for z: Node3D in fistus.angriffe.suche(weite, winkel):
		if _treffe(z, tat):
			zahl += 1
	if zahl == 0:
		for m: Mengenschlag in get_tree().get_nodes_in_group("mengenschlag"):
			if m.schlag(_baue(fistus, tat), weite):
				verlaengere()
				return 1
	return zahl


func _baue(z: Node3D, tat: String) -> Treffer:
	var t := fistus.angriffe.baue_treffer("raserei", Werte.zahl("kampf", "amok_%s.faktor" % tat)).ziele(z)
	t.rueckstoss = Werte.zahl("kampf", "amok_%s.rueckstoss" % tat)
	t.schwer = true
	return t


## Ein Mensch, der danach noch steht, geht trotzdem zu Boden. Bosse halten sich.
func _treffe(z: Node3D, tat: String) -> bool:
	var t := _baue(z, tat)
	if not z is Kaempfer:
		var kaputt: bool = z.nimm_treffer(t)
		if kaputt and z is Einstecker:
			verlaengere()
		return kaputt
	if not fistus.angriffe.treffe_mit(z, t):
		return false
	verlaengere()
	if not (z.liegt or z.fliegt or z.ist_boss):
		z.kippe_um(Werte.zahl("kampf", "rasen.umgeworfen"))
	return true


# --- Ende -----------------------------------------------------------------

func _schnaufe() -> void:
	_raeume_auf()
	var dauer := Werte.zahl("kampf", "rasen.wehrlos")
	fistus.wehrlos_zeit = dauer
	fistus.beginne("schnaufen", dauer, 1.0, func() -> void: pass, 0.5)
	fistus.figur.spiele("schnaufen", dauer, "oben")
	Ton.stimme(fistus, "schnaufen")


func _raeume_auf() -> void:
	_an = false
	_luft = -1.0
	_pause.clear()
	fistus.raserei_zeit = 0.0
	Spiel.koerper.wut = 0.0
	fistus.angriffe.lass_los()
	if fistus.handlung.get("name", "").begins_with("amok_"):
		fistus.brich_ab()
	fistus.figur.halte_oben("faeuste_hoch")
