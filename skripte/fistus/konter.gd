class_name Konter
extends Node
## Tritt im letzten Moment des gegnerischen Ausholens: Der Schlag bricht ab, der Gegner steht offen,
## und der nächste eigene Nahkampftreffer wird ein Wuchtschlag. Es zählt der Tastendruck, nicht der Treffer.

const WERTE := "kampf"

var fistus: Fistus
## Gerade steht ein Gegner im Fenster, die Kappe in der Leiste leuchtet
var leuchtet := false
## Der Tritt dieses Bildes gehört dem Konter, Angriffe macht dann keinen zweiten daraus
var uebernommen := false

## Druck kurz vor dem Fenster: Dieser Gegner wird gekontert, sobald es aufgeht
var _vorgemerkt: Gegner
## Wen der laufende Kontertritt trifft und aus welchem Angriff heraus
var _opfer: Gegner
var _was := ""
var _verpasst := 0
var _spruch_in := 0.0
var _krawatte_in := 0.0
var _leuchtet_noch := 0


static func wert(name_: String) -> float:
	return Werte.zahl(WERTE, "konter." + name_)


func _init() -> void:
	# Vor allen Gegnern, sonst zählte der Druck im letzten Bild des Fensters je nach Reihenfolge im Baum nicht mehr
	process_physics_priority = -10


func _physics_process(delta: float) -> void:
	_spruch_in -= delta
	_krawatte_in -= delta
	_leuchtet_noch -= 1
	leuchtet = _leuchtet_noch > 0
	if _opfer != null and not fistus.handlung.has("konter"):
		_gib_frei()
	uebernommen = Input.is_action_just_pressed("treten") and versuche()
	if _vorgemerkt == null:
		return
	if not is_instance_valid(_vorgemerkt) or not _vorgemerkt.konterbar() or not _darf():
		_vorgemerkt = null
		if fistus.ist_frei() and not fistus.in_pruefung and Spiel.szene == null:
			fistus.angriffe.schlage("tritt")
	elif _vorgemerkt.im_konterfenster():
		var g := _vorgemerkt
		_vorgemerkt = null
		_tritt_zu(g)


## Tritt gedrückt. Falsch heißt: Niemand ist zu kontern, es wird ein normaler Tritt.
func versuche() -> bool:
	if not _darf():
		return false
	if _vorgemerkt != null:
		return true
	var g := ziel()
	if g:
		_tritt_zu(g)
		return true
	_vorgemerkt = ziel(wert("vormerken"))
	return _vorgemerkt != null


## Wer im Fenster steht, höchstens so viele Sekunden davor. Der Nächste an der Blickrichtung zählt, bei Gleichstand der Nähere.
func ziel(davor := 0.0) -> Gegner:
	var bester: Gegner
	var guete := INF
	for k: Node in get_tree().get_nodes_in_group("figuren"):
		var g := k as Gegner
		if g == null or not g.konterbar() or g.ansage_rest > g.konterfenster() + davor or not erreicht(g):
			continue
		var weg := (g.global_position - fistus.global_position).slide(Vector3.UP)
		var winkel := rad_to_deg(fistus.vorn().angle_to(weg)) if weg.length() > 0.1 else 0.0
		var neu := roundf(winkel) * 100.0 + weg.length()
		if winkel <= wert("winkel") and neu < guete:
			guete = neu
			bester = g
	return bester


## Nah genug und ohne Wand dazwischen. Wessen Schlag Fistus trifft, den erreicht auch er, etwa über eine Absperrung hinweg.
func erreicht(g: Gegner) -> bool:
	var weit := g.abstand(fistus)
	return weit <= wert("reichweite") and (weit <= g.reichweite(g.angriff) or g.freie_bahn(fistus))


## Könnte er grundsätzlich kontern? Sonst erscheint auch kein Zeichen.
func moeglich() -> bool:
	return fistus.kann_steuern() and not fistus.in_pruefung and fistus.angriffe.gepackter == null and Spiel.szene == null and not fistus.koerper.schaeumt


## Aus dem Stand oder mitten im eigenen Schlag, sonst wäre der Konter für Draufhauer unerreichbar
func _darf() -> bool:
	if not moeglich() or fistus.ausweicht():
		return false
	var h: String = fistus.handlung.get("name", "")
	return h.is_empty() or h in ["leicht", "schwer", "flasche", "dose", "becher"] or Waffen.ist(h)


func _tritt_zu(g: Gegner) -> void:
	_opfer = g
	_was = g.angriff
	g.eingefroren = Gegner.EINGEFROREN
	fistus.brich_ab()
	fistus.angriffe._hilf(wert("reichweite"))
	var dauer := wert("dauer")
	fistus.schutz_zeit = maxf(fistus.schutz_zeit, dauer + 0.1)
	fistus.figur.spiele("tritt", dauer)
	fistus.beginne("tritt", dauer, wert("treffer") / dauer, _lande, 0.6)
	fistus.handlung.links = false
	fistus.handlung.konter = true
	Ton.spiele("wischen", fistus.global_position)
	Ton.stimme(fistus, "schlag")
	fistus.angriffe.zugeschlagen.emit("tritt")


func _gib_frei() -> void:
	if is_instance_valid(_opfer):
		_opfer.eingefroren = 0.0
	_opfer = null


func _lande() -> void:
	var g := _opfer
	_gib_frei()
	if not is_instance_valid(g) or g.liegt or g.gepackt:
		return
	# Eine neue Phase oder ein anderer Treffer war schneller, dann ist es ein gewöhnlicher Tritt
	if g.angriff != _was:
		fistus.angriffe.treffe(g, "tritt")
		return
	var t := fistus.angriffe.baue_treffer("tritt").ziele(g)
	t.schaden *= wert("schaden") / Werte.zahl(WERTE, "tritt.schaden")
	t.rueckstoss = wert("rueckstoss")
	t.taumeln = 0.0
	if not fistus.angriffe.treffe_mit(g, t) or g.liegt or g.angriff != _was:
		return
	g.werde_gekontert()
	Ton.spiele("schlag_schwer", g.global_position)
	Ereignisse.wucht.emit(wert("bildstopp"), Werte.zahl(WERTE, "wucht.wackeln_ko"))
	_zaehle(g)


func _zaehle(g: Gegner) -> void:
	_verpasst = 0
	Spiel.stand.dauerhaft.konter = int(Spiel.stand.dauerhaft.konter) + 1
	Ereignisse.gekontert.emit(g, g.global_position)
	if g.konter_zahl <= int(wert("punkte_je_gegner")):
		Ereignisse.schandtat.emit("konter", g.global_position, g)
	# Der Boss schimpft selbst, dann hält Fistus den Mund
	if _spruch_in <= 0.0 and not g.ist_boss:
		_spruch_in = wert("spruch_abstand")
		fistus.sagt(Texte.zufall("fistus.konter"))
	var kr: Krawatte = Spiel.zone.krawatte if Spiel.zone else null
	if kr == null:
		return
	kr.erledigt("konter")
	kr.erledigt("konter_nochmal")
	if _krawatte_in <= 0.0:
		_krawatte_in = wert("krawatte_abstand")
		kr.sage(Texte.zufall("krawatte.konter"), 3)


## Das Zeichen steht im Fenster
func leuchte() -> void:
	_leuchtet_noch = 3


## Sein Fenster ging vorbei. Nach dem zweiten Mal erinnert die Krawatte einmal daran.
func verpasse() -> void:
	if int(Spiel.stand.dauerhaft.konter) > 0 or not "konter" in Spiel.stand.dauerhaft.hinweise:
		return
	_verpasst += 1
	if _verpasst >= int(wert("erinnern_nach")) and Spiel.zone and Spiel.zone.krawatte:
		Spiel.zone.krawatte.hinweis("konter_nochmal")


## Der nächste Nahkampftreffer auf einen Gekonterten
static func wuchte(t: Treffer) -> void:
	t.wucht = true
	t.schwer = true
	t.schaden = maxf(t.schaden, wert("wucht_schaden"))
	t.rueckstoss = maxf(t.rueckstoss, wert("wucht_rueckstoss"))
	t.taumeln = maxf(t.taumeln, Werte.zahl(WERTE, "tritt.taumeln"))
	t.zaehne = Spiel.zufall.randi_range(int(wert("zaehne_von")), int(wert("zaehne_bis")))
