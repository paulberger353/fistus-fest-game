class_name Gast
extends Gegner
## Partygast in drei Arten: Meckerer, Schläger, Ängstliche. Figuren mit Namen sind Gäste mit Kennung.

enum Tut { ALLTAG, MECKERT, FOLGT, FLIEHT, GEHT, PETZT }

## Farben der Oberteile
const HEMDEN: Array[Color] = [Color("#6b2a5e"), Color("#2a5378"), Color("#7a2f2d"), Color("#2f5f45"), Color("#73521f"), Color("#3f3680"), Color("#5a5770")]
## Die 24 Gäste, Größe in m und Stimme: 01 bis 12 Meckerer, 13 bis 18 Schläger, 19 bis 24 Ängstliche
const MODELLE := {
	"gast_01": [1.68, "frau"], "gast_02": [1.74, "frau"], "gast_03": [1.80, "mann_tief"], "gast_04": [1.66, "frau"],
	"gast_05": [1.78, "mann_hell"], "gast_06": [1.65, "frau"], "gast_07": [1.76, "mann_tief"], "gast_08": [1.90, "mann_hell"],
	"gast_09": [1.72, "frau"], "gast_10": [1.76, "frau"], "gast_11": [1.84, "mann_tief"], "gast_12": [1.73, "mann_hell"],
	"gast_13": [1.83, "mann_tief"], "gast_14": [1.80, "mann_tief"], "gast_15": [1.86, "mann_hell"], "gast_16": [1.74, "frau"],
	"gast_17": [1.70, "frau"], "gast_18": [1.72, "frau"], "gast_19": [1.66, "frau"], "gast_20": [1.70, "frau"],
	"gast_21": [1.69, "frau"], "gast_22": [1.75, "mann_hell"], "gast_23": [1.88, "mann_tief"], "gast_24": [1.72, "mann_hell"],
}
const ARTEN := {"meckerer": [1, 12], "schlaeger": [13, 18], "aengstlich": [19, 24]}
## So weit weg steht der Nächste mit demselben Gesicht, wenn es geht, in Metern. Ein Meter mehr als gewollt: Wer sich setzt, rückt noch.
const ABSTAND_EBENBILD := 13.0
## Tragen immer dasselbe Hemd, darum gibt es sie nur einmal zugleich
const EINMALIG := ["gast_13", "gast_14"]
## Figuren mit Namen: Modell und Größe
const EIGENE := {"malte": ["malte", 1.84], "runa": ["greta", 1.68], "ralle": ["spitzer", 1.76], "maurice": ["maurice", 1.80], "raucher": ["raucher", 1.82], "bjoern": ["till", 1.83], "vivi": ["vivi", 1.70], "konstantin": ["leopold", 1.82]}
## Woran man die Art erkennt, solange er nichts Besonderes tut
const HALTUNGEN := {"meckerer": "arme_verschraenkt", "schlaeger": "breitbeinig", "aengstlich": "aengstlich"}
## Mit diesen Frisuren und Brillen passt ein Teil nicht, der eigene Kram schaut sonst durch
const PASST_NICHT := {
	"hut": ["gast_01", "gast_04", "gast_05", "gast_06", "gast_09", "gast_10", "gast_13", "gast_15", "gast_18", "gast_19", "gast_20", "gast_22"],
	"basecap": ["gast_01", "gast_02", "gast_04", "gast_05", "gast_06", "gast_08", "gast_09", "gast_10", "gast_13", "gast_14", "gast_15", "gast_18", "gast_19", "gast_20", "gast_22"],
	"sonnenbrille": ["gast_02", "gast_22"], "blumenkette": ["gast_06", "gast_20"]}
## Gehört immer zu ihm
const IMMER := {"gast_13": "basecap", "malte": "fahrradhelm", "konstantin": "pulli"}

## Eigener Zufall, damit Kleidung die Reihenfolge der übrigen Züge nicht verschiebt
static var _kleiderzufall := RandomNumberGenerator.new()
static var _karten: Array[String] = []
## Alle Gäste mit einem der 24 Modelle, die es gerade gibt: Nummer des Objekts und schwacher Verweis
static var _da := {}

var art := "meckerer"
var tut := Tut.ALLTAG
## Fester Platz {ort, blick, haltung, wer}, leer heißt: steht, wo er ist
var platz := {}
## Bleibt immer an seinem Platz
var steht_fest := false
## Eigene Sätze statt der seiner Art
var sprueche := ""
## Redet von selbst: Abschnitt, Abstand der Sätze, Hörweite
var redet := ""
var redet_von := 10.0
var redet_bis := 16.0
var hoerweite := 8.0
var modell := "hawaiigast"
var ton_farbe := Color.WHITE
var groesse := 1.0
## Nimmt am Alltag nicht teil, die Zone steuert ihn
var gesteuert := false
## Schlägt zurück, wenn er geschlagen wird
var kaempft := true
var haltung := "stehen"
## So lange starrt er Fistus noch an
var starrt := 0.0
## So lange hüpft er noch, weil er das Lied kennt
var huepft := 0.0
## Bis er beim Schimpfen wieder mit dem Finger sticht
var _schimpft := 0.0
## Was er tut, wenn ihn niemand stört. Figuren mit Namen und Tänzer haben ihr eigenes Leben.
var treiben: Gastleben
## Hat zwar eine Kennung, treibt es aber wie die Namenlosen: Bierpong, Kicker, Runden im Hof
var statist := false
## Er musste seinen Platz aufgeben und braucht einen neuen
var _platzlos := false
## Er redet gerade mit einem anderen Gast, dann geht der Mund
var plaudert := false

var _rest := 0.0
var _umsehen := 0.0
var _blickwinkel := 0.0
var _platzwechsel := 0.0
var _redepause := 0.0
var _angezeigt: Sache
## Abstand, den er mit Namen von einem Feuer hält
var _brandnah := 0.0
var _petzt_bei: Kaempfer


## ort: wohin er gehört, damit dort in der Nähe niemand dasselbe Gesicht hat
static func neu(art_ := "", ort := Vector3.INF) -> Gast:
	var g := Gast.new()
	g.art = art_ if not art_.is_empty() else naechste_art(ort)
	g.sache_seite = "Left"
	g.leben = Werte.zahl("figuren", g.art + ".leben")
	g.leben_max = g.leben
	g.nimm_modell(_ziehe_modell(g.art, ort))
	g.ton_farbe = _ziehe_farbe(g.modell)
	g.kleider = _ziehe_kleidung(g.modell)
	return g


## Auffällige Teile nach ihren Anteilen. Wem etwas nicht passt, dessen Anteil tragen die anderen mit.
static func _ziehe_kleidung(name_: String) -> Array[String]:
	var teile: Array[String] = []
	for teil: String in PASST_NICHT:
		var passt: float = MODELLE.size() - PASST_NICHT[teil].size()
		if name_ in PASST_NICHT[teil] or teil == "basecap" and "hut" in teile:
			continue
		if _kleiderzufall.randf() < Werte.zahl("figuren", "gast." + teil) * MODELLE.size() / passt:
			teile.append(teil)
	if IMMER.has(name_):
		teile.append(IMMER[name_])
	return teile


## Aussehen, Größe und Stimme festlegen, bevor der Gast in die Szene kommt
func nimm_modell(name_: String, meter := 0.0) -> void:
	_da[get_instance_id()] = weakref(self)
	modell = name_
	stimme = MODELLE[name_][1]
	groesse = (meter if meter > 0.0 else MODELLE[name_][0]) / 1.8


## Lebende Gäste mit diesem Modell. Beim Zonenwechsel zählt die alte Zone nicht mehr mit.
static func _mit_modell(name_: String) -> Array:
	return _da.values().map(func(w: WeakRef) -> Gast: return w.get_ref()).filter(func(g: Gast) -> bool:
		return g != null and g.modell == name_ and not g.is_queued_for_deletion() and not (g.get_parent() is Zone and g.get_parent() != Spiel.zone))


## Wie Karten: Ein Modell kommt erst doppelt vor, wenn alle der Art da sind. Eine unbekannte Art nimmt irgendeins.
static func _ziehe_modell(art_: String, ort := Vector3.INF) -> String:
	for id: int in _da.keys():
		if _da[id].get_ref() == null:
			_da.erase(id)
	var alle := _gesichter(art_)
	if ort != Vector3.INF:
		# Doppelt darf er sein, aber nicht im selben Bild. Wer nirgends weit genug weg ist, bekommt das fernste Ebenbild.
		var weg := alle.filter(func(n: String) -> bool: return _naechstes_ebenbild(n, ort) >= ABSTAND_EBENBILD)
		if weg.is_empty():
			var weit := alle.map(func(n: String) -> float: return _naechstes_ebenbild(n, ort))
			return alle[weit.find(weit.max())]
		alle.assign(weg)
	var zahl := alle.map(_wie_viele)
	var wahl := range(alle.size()).filter(func(i: int) -> bool: return zahl[i] == zahl.min())
	return alle[wahl[Spiel.zufall.randi() % wahl.size()]]


## Gesichter dieser Art, die gerade erlaubt sind
static func _gesichter(art_: String) -> Array[String]:
	var grenzen: Array = ARTEN.get(art_, [1, MODELLE.size()])
	var alle: Array[String] = []
	for nr in range(grenzen[0], grenzen[1] + 1):
		var name_ := "gast_%02d" % nr
		if not name_ in EINMALIG or _wie_viele(name_) == 0:
			alle.append(name_)
	return alle


static func _wie_viele(name_: String) -> int:
	return _mit_modell(name_).size() + _statisten(name_)


static func _naechstes_ebenbild(name_: String, ort: Vector3) -> float:
	var weit := INF
	for g: Gast in _mit_modell(name_):
		weit = minf(weit, Kaempfer.weit(g.platz.ort if g.platz.has("ort") else g.position, ort))
	for s: Statist in Engine.get_main_loop().get_nodes_in_group("statisten"):
		if s.modell == name_:
			weit = minf(weit, Kaempfer.weit(s.position, ort))
	return weit


## Wer nur zum Bild gehört, zählt beim Verteilen der Gesichter mit
static func _statisten(name_: String) -> int:
	return Engine.get_main_loop().get_nodes_in_group("statisten").filter(func(s: Statist) -> bool: return s.modell == name_ and not s.is_queued_for_deletion()).size()


## Doppelgänger tragen andere Hemden, solange die Farben reichen.
static func _ziehe_farbe(name_: String) -> Color:
	var vergeben := _mit_modell(name_).map(func(g: Gast) -> Color: return g.ton_farbe)
	var frei := HEMDEN.filter(func(c: Color) -> bool: return not c in vergeben)
	if frei.is_empty():
		frei = HEMDEN
	return frei[Spiel.zufall.randi() % frei.size()]


## Figur aus der dichten Menge, die gerade nah ist. Sie zählt nicht zu den Karten.
static func aus_menge(modell_: String, farbe: Color) -> Gast:
	var g := Gast.new()
	g.art = aus_menge_art(modell_)
	g.leben = Werte.zahl("figuren", g.art + ".leben")
	g.leben_max = g.leben
	g.modell = modell_
	g.stimme = MODELLE[modell_][1]
	g.groesse = MODELLE[modell_][0] / 1.8
	g.ton_farbe = farbe
	g.haltung = "jubeln"
	g.steht_fest = true
	g.set_meta("tanzt", true)
	return g


## Die Art steckt in der Nummer des Modells
static func aus_menge_art(modell_: String) -> String:
	for a: String in ARTEN:
		if int(modell_.trim_prefix("gast_")) <= ARTEN[a][1]:
			return a
	return ""


## Figur mit Namen, reagiert wie ein Meckerer
static func mit_namen(kennung_: String, name_: String, leben_: float, farbe: Color) -> Gast:
	var g := neu("meckerer")
	g.kennung = kennung_
	g.name_text = name_
	g.leben = leben_
	g.leben_max = leben_
	g.ton_farbe = farbe
	g.steht_fest = true
	g.nimm_platzhalter()
	g.trage_eigenes()
	return g


## Figuren mit Namen tragen nur, was zu ihnen gehört.
func trage_eigenes() -> void:
	kleider.clear()
	if IMMER.has(kennung):
		kleider.append(IMMER[kennung])


## Figuren mit Namen leihen sich ein Gastmodell in ihrer Hemdfarbe.
func nimm_platzhalter() -> void:
	if EIGENE.has(kennung):
		_da[get_instance_id()] = weakref(self)
		modell = EIGENE[kennung][0]
		groesse = EIGENE[kennung][1] / 1.8
		ton_farbe = Color.WHITE


## Wie gemischte Karten, damit die Anteile stimmen
## An einem festen Ort kommt die oberste Karte dran, zu der dort noch ein eigenes Gesicht passt.
static func naechste_art(ort := Vector3.INF) -> String:
	if _karten.is_empty():
		for a: String in ["meckerer", "schlaeger", "aengstlich"]:
			for i in roundi(Werte.zahl("figuren", "gast." + a) / 5.0):
				_karten.append(a)
		for i in range(_karten.size() - 1, 0, -1):
			var j := Spiel.zufall.randi_range(0, i)
			var k := _karten[i]
			_karten[i] = _karten[j]
			_karten[j] = k
	if ort != Vector3.INF:
		for i in range(_karten.size() - 1, -1, -1):
			if _gesichter(_karten[i]).any(func(n: String) -> bool: return _naechstes_ebenbild(n, ort) >= ABSTAND_EBENBILD):
				return _karten.pop_at(i)
	return _karten.pop_back()


## Getränk oder Joint in die Hand, je nach Zone
func gib_etwas() -> void:
	if Spiel.zufall.randf() < Werte.zahl("figuren", "gast.joint"):
		sache = Sache.neu("joint")
	elif Spiel.zufall.randf() < Werte.zahl("figuren", "gast.getraenk"):
		if Spiel.zufall.randf() < Werte.zahl("figuren", "gast.anderes"):
			var wahl := Spiel.zufall.randi() % 4
			sache = Sache.neu(["flasche_radler", "flasche_alkoholfrei", "hugo", "becher"][wahl])
			sache.strohhalm = wahl == 3
		elif Spiel.stand.zone == 1:
			sache = Sache.neu(["dose", "flasche_gruen", "flasche_braun"][Spiel.zufall.randi() % 3])
		else:
			sache = Sache.neu("becher")


func _ready() -> void:
	super()
	angriffe = [("schlaeger" if art == "schlaeger" else "meckerer") + "_schlag"]
	ruf = "gast." + art
	figur = Figur.spielfigur(modell, ton_farbe, name_text)
	figur.scale = Vector3.ONE * groesse
	figur.grundhaltung = haltung if haltung != "stehen" or not platz.is_empty() and not kennung.is_empty() else HALTUNGEN[art]
	add_child(figur)
	ziehe_kleidung_an()
	if statist or kennung.is_empty() and not has_meta("tanzt"):
		treiben = Gastleben.new(self)
		if Gastleben.kann_sitzen(platz):
			treiben.setz_dich(true)
	_platzwechsel = Werte.spanne("figuren", "gast.platz")
	_umsehen = Spiel.zufall.randf_range(1.0, 6.0)
	_redepause = Spiel.zufall.randf_range(1.0, redet_bis)
	_zeige_sache()


func _process(_delta: float) -> void:
	if sache != _angezeigt:
		_zeige_sache()


func _zeige_sache() -> void:
	_angezeigt = sache
	figur.in_hand(sache.netz() if sache else null, sache_seite)


# --- Alltag ---------------------------------------------------------------

func _verhalten(delta: float) -> void:
	_rede(delta)
	if treiben and not treiben.ungestoert():
		treiben.brich_ab()
	if huepft > 0.0:
		_huepfe(delta)
		return
	if wuetend:
		kaempfe(delta)
		return
	match tut:
		Tut.ALLTAG:
			if not gesteuert or starrt > 0.0 and not platz.is_empty():
				_alltag(delta)
		Tut.MECKERT:
			_rest -= delta
			stehe()
			if Spiel.fistus:
				schaue_zu(Spiel.fistus.global_position, delta)
			_schimpft -= delta
			if _schimpft <= 0.0:
				_schimpft = Bewegungen.laenge("beleidigen")
				figur.spiele("beleidigen", 0.0, "oben")
				if not Ton.redet(self):
					Ton.stimme(self, "meckern")
			if _rest <= 0.0:
				tut = Tut.FOLGT
				_rest = Werte.zahl("figuren", "meckerer.folgt")
		Tut.FOLGT:
			_rest -= delta
			if Spiel.fistus and abstand(Spiel.fistus) > 1.6:
				laufe_zu(Spiel.fistus.global_position, Werte.zahl("figuren", "tempo.gehen") * 1.6)
			else:
				stehe()
			if _rest <= 0.0:
				tut = Tut.ALLTAG
		Tut.FLIEHT:
			figur.halte_oben("panik", "oben")
			if laufe_zu(Spiel.zone.ausgang, Werte.zahl("figuren", "tempo.fliehen")) or abstand_zu(Spiel.zone.ausgang) < 0.9:
				_verschwinde()
		Tut.PETZT:
			_petze(delta)
		Tut.GEHT:
			figur.gangart = "torkeln"
			if laufe_zu(Spiel.zone.ausgang, 1.0) or abstand_zu(Spiel.zone.ausgang) < 0.9:
				_verschwinde()


## Wer seinen festen Platz hat, bleibt dort. Die anderen gehen um ihn herum.
func bleibt_stehen() -> bool:
	return treiben != null and treiben.sitzt or steht_fest and not gesteuert and not wuetend and tut == Tut.ALLTAG and _lauftempo <= 0.0


func abstand_zu(ort: Vector3) -> float:
	return Kaempfer.weit(global_position, ort)


func _alltag(delta: float) -> void:
	if Spiel.koerper.nass > 0.0 and Spiel.fistus and (kennung.is_empty() or not steht_fest) and _weiche(Spiel.fistus.global_position, Werte.zahl("fistus", "drang.nass_abstand"), delta):
		return
	# Mittendrin hält ihn nichts auf
	if treiben and treiben.tut == "kotzen":
		treiben.schritt(delta)
		return
	if abgelenkt > 0.0:
		if kennung.is_empty() and _brandnah <= 0.0 or not _weiche(abgelenkt_ort, _brandnah, delta):
			stehe()
			schaue_zu(abgelenkt_ort, delta)
		return
	_brandnah = 0.0
	if starrt > 0.0 and Spiel.fistus:
		starrt -= delta
		stehe()
		schaue_zu(Spiel.fistus.global_position, delta)
		return
	if _platzlos and kennung.is_empty() and not steht_fest:
		var frei: Dictionary = Spiel.zone.freier_platz()
		if frei.is_empty():
			tut = Tut.GEHT
			return
		nimm_platz(frei)
	if not platz.is_empty() and abstand_zu(platz.ort) > 0.5 and not (treiben and treiben.unterwegs()):
		laufe_zu(platz.ort, Werte.zahl("figuren", "tempo.gehen"))
		return
	if treiben and treiben.schritt(delta):
		return
	stehe()
	_umsehen -= delta
	if _umsehen <= 0.0:
		_umsehen = Werte.spanne("figuren", "sicht.umsehen")
		_blickwinkel = Spiel.zufall.randf_range(-70.0, 70.0)
	if not platz.is_empty():
		var grund: Vector3 = platz.blick - global_position
		schaue_zu(global_position + grund.rotated(Vector3.UP, deg_to_rad(_blickwinkel)), delta * 0.35)
	if steht_fest:
		if treiben and treiben.unterwegs():
			return
		# Die letzten Zentimeter auf seinen Platz, sonst verengt er den Durchgang daneben
		if not platz.is_empty() and (Spiel.fistus == null or Vector2(Spiel.fistus.global_position.x - platz.ort.x, Spiel.fistus.global_position.z - platz.ort.z).length() > 0.7):
			global_position = global_position.move_toward(Vector3(platz.ort.x, global_position.y, platz.ort.z), delta * 0.5)
		return
	_platzwechsel -= delta
	if _platzwechsel <= 0.0 and not (treiben and treiben.gebunden()):
		# Wer sitzt, steht erst einmal auf
		if treiben and treiben.sitzt:
			treiben.erhebe_dich()
			return
		_platzwechsel = Werte.spanne("figuren", "gast.platz")
		var neuer: Dictionary = Spiel.zone.freier_platz()
		if not neuer.is_empty():
			nimm_platz(neuer)
		elif treiben:
			treiben.genug = false


## Hält Abstand von etwas Ekligem oder Heißem, behält es aber im Auge. false, wenn er weit genug weg ist.
func _weiche(ort: Vector3, weite: float, delta: float) -> bool:
	var weg := global_position - ort
	weg.y = 0
	if weg.length() >= weite:
		# Zurück an den Platz geht er erst, wenn der wieder frei ist
		if weg.length() < weite + 1.0 or not platz.is_empty() and Vector2(platz.ort.x - ort.x, platz.ort.z - ort.z).length() < weite + 0.5 and weg.length() < weite + 3.0:
			stehe()
			schaue_zu(ort, delta)
			return true
		return false
	if weg.length() < 0.1:
		weg = global_basis.z
	# Steht er mit dem Rücken zur Wand, drückt er sich zur Seite weg
	var ziel := global_position + weg.normalized() * 1.5
	var karte := get_world_3d().navigation_map
	var frei := NavigationServer3D.map_get_closest_point(karte, ziel)
	if Vector2(frei.x - ort.x, frei.z - ort.z).length() < weg.length() + 0.2:
		frei = Vector3.INF
		for w: float in [1.2, -1.2, 2.0, -2.0]:
			var q := NavigationServer3D.map_get_closest_point(karte, ort + weg.normalized().rotated(Vector3.UP, w) * (weite + 1.0))
			if Vector2(q.x - ort.x, q.z - ort.z).length() > weite:
				frei = q
				break
	if frei == Vector3.INF:
		# Eingekeilt: Er versperrt sonst nur den Weg
		return false
	laufe_zu(frei, Werte.zahl("figuren", "tempo.gehen") * 1.6)
	return true


## Zwei prügeln sich neben ihm: Er tritt zur Seite, schaut zu und kommt erst wieder, wenn dort Ruhe ist.
func mach_platz(ort: Vector3, weite: float) -> void:
	if liegt or fliegt or gepackt or gesteuert or wuetend or tut != Tut.ALLTAG or huepft > 0.0:
		return
	_brandnah = weite
	abgelenkt = 1.0
	abgelenkt_ort = ort


## Ohne Namen rennt er schreiend weg, mit Namen geht er nur auf Abstand.
func erschrickt_vor_feuer(ort: Vector3) -> void:
	if liegt or fliegt or gepackt or gesteuert or abstand_zu(ort) > Werte.zahl("welt", "feuer.flucht"):
		return
	if not kennung.is_empty():
		_brandnah = Werte.zahl("welt", "feuer.flucht")
	elif tut != Tut.FLIEHT and not wuetend:
		Ton.stimme(self, "schrei")
		flieh()


func nimm_platz(p: Dictionary) -> void:
	verlasse_platz()
	platz = p
	_platzlos = false
	if not p.is_empty():
		p["wer"] = self
		if figur and kennung.is_empty():
			figur.grundhaltung = haltung_am(p)
		elif figur and p.has("haltung"):
			figur.grundhaltung = p.haltung


## Eine Tätigkeit gehört zum Platz. Wo es nichts zu tun gibt, steht jeder da, wie er ist.
func haltung_am(p: Dictionary) -> String:
	return p.haltung if p.get("haltung", "stehen") != "stehen" else HALTUNGEN[art]


func verlasse_platz() -> void:
	if treiben:
		treiben.brich_ab()
		treiben.genug = false
	if platz.get("wer") == self:
		platz.erase("wer")
	_platzlos = _platzlos or not platz.is_empty()
	platz = {}


func _rede(delta: float) -> void:
	if redet.is_empty() or Spiel.fistus == null or wuetend:
		return
	_redepause -= delta
	if _redepause <= 0.0 and abstand(Spiel.fistus) < hoerweite:
		_redepause = Spiel.zufall.randf_range(redet_von, redet_bis)
		sagt(Texte.zufall(redet))


func _verschwinde() -> void:
	verlasse_platz()
	queue_free()


## Im Sitzen bewegt ihn nichts, der Sitz trägt ihn
func _bewege(delta: float) -> void:
	if treiben == null or not (treiben.sitzt or treiben.gleitet()):
		super(delta)
	elif figur and kann_handeln():
		figur.laufe(0.0)


func schaue_zu(ziel: Vector3, delta := 1.0) -> void:
	super(ziel, delta)
	if treiben and treiben.sitzt:
		treiben.begrenze_drehung()


func laufe_zu(ziel: Vector3, tempo_: float) -> bool:
	_steh_auf()
	return super(ziel, tempo_)


## Was ihn umwirft oder wegschiebt, trifft ihn im Stehen: Aus dem Sitz heraus hinge er in der Bank fest
func _steh_auf() -> void:
	if treiben and (treiben.sitzt or treiben.gleitet()):
		treiben.brich_ab()


func nimm_treffer(t: Treffer) -> bool:
	if treiben and not (liegt or unverwundbar or fliegt):
		treiben.brich_ab()
	return super(t)


func werde_gepackt() -> void:
	if treiben:
		treiben.brich_ab()
	super()


func schleudere(richtung: Vector3, weite: float) -> void:
	if treiben:
		treiben.brich_ab()
	super(richtung, weite)


func kippe_um(dauer: float) -> void:
	if treiben:
		treiben.brich_ab()
	super(dauer)


func weiche(richtung: Vector3, tempo_: float) -> void:
	_steh_auf()
	super(richtung, tempo_)


func flieh() -> void:
	if liegt or gepackt or tut == Tut.FLIEHT:
		return
	tut = Tut.FLIEHT
	verlasse_platz()


## Rennt zur nächsten Security oder zu den Türstehern. Ist da keiner, rennt er einfach weg.
func petze() -> void:
	_petzt_bei = Spiel.zone.petzziel(global_position)
	if _petzt_bei == null:
		flieh()
	else:
		tut = Tut.PETZT


func _petze(delta: float) -> void:
	if not is_instance_valid(_petzt_bei) or _petzt_bei.liegt:
		petze()
		return
	if abstand(_petzt_bei) > 1.6:
		laufe_zu(_petzt_bei.global_position, Werte.zahl("figuren", "tempo.fliehen"))
		return
	stehe()
	schaue_zu(_petzt_bei.global_position, delta)
	figur.spiele("petzen", 0.0, "oben")
	tut = Tut.ALLTAG
	Spiel.zone.gepetzt(self, _petzt_bei)


## Er kennt das Lied und hüpft mit
func huepfe(dauer: float) -> void:
	if liegt or wuetend:
		return
	huepft = dauer
	tut = Tut.ALLTAG


func _huepfe(delta: float) -> void:
	huepft -= delta
	stehe()
	if Spiel.fistus:
		schaue_zu(Spiel.fistus.global_position, delta)
	figur.halte("huepfen")


func _hoer_auf_zu_huepfen() -> void:
	huepft = 0.0


# --- Sehen und Reagieren --------------------------------------------------

func sieht_fistus() -> bool:
	return hat_im_blick()


## Schaut eine Weile woanders hin. Wer kämpft, meckert oder rennt, lässt sich nicht stören.
func lenke_ab(ort: Vector3, umkreis: float, dauer: float) -> void:
	if not wuetend and tut == Tut.ALLTAG and huepft <= 0.0:
		super(ort, umkreis, dauer)


## Dreht Fistus den Rücken zu
func wende_dich_ab() -> void:
	lenke_ab(global_position * 2.0 - Spiel.fistus.global_position, INF, Werte.zahl("figuren", "sicht.wegdrehen"))


func hoert_ruelpser(ort: Vector3) -> void:
	if wuetend or liegt or abstand_zu(ort) > Werte.zahl("figuren", "sicht.ruelpser"):
		return
	abgelenkt = 0.0
	starrt = maxf(starrt, Werte.zahl("figuren", "sicht.ruelpser_dauer"))


func _satz() -> String:
	return Texte.zufall(sprueche if not sprueche.is_empty() else "gast." + art)


func beklaut(_was: String) -> void:
	_reagiere()


## Fistus drückt ihm ein Getränk in die Hand
func bekommt(s: Sache) -> void:
	sache = s
	sagt(Texte.zufall("gast.zugesteckt"))
	if tut == Tut.ALLTAG:
		starrt = maxf(starrt, 2.0)


func beleidigt() -> void:
	_reagiere(true, true)


func angepinkelt() -> void:
	if liegt:
		return
	sagt(Texte.zufall("gast.angepinkelt"))
	Ton.stimme(self, "ekel")
	if art != "schlaeger" and not wuetend and figur:
		figur.spiele("angeekelt", 0.0, "oben")
		_schimpft = Bewegungen.laenge("angeekelt")
	_reagiere(false)


## Er sieht Fistus irgendwohin pinkeln: entsetzt, aber noch nicht gemeint
func entsetzt() -> void:
	if wuetend or liegt or tut != Tut.ALLTAG or huepft > 0.0:
		return
	Ton.stimme(self, "ekel")
	starrt = maxf(starrt, 2.0)
	if figur:
		figur.spiele("angeekelt", 0.0, "oben")


func _reagiere(spricht := true, heult := false) -> void:
	if liegt or wuetend or tut == Tut.FLIEHT or gesteuert and platz.is_empty() or tut == Tut.PETZT and not heult:
		return
	_hoer_auf_zu_huepfen()
	abgelenkt = 0.0
	if spricht and Spiel.zufall.randf() < 0.8:
		sagt(_satz())
	match art:
		"schlaeger": werde_wuetend()
		"aengstlich":
			if heult:
				Ton.stimme(self, "heulen")
				flieh()
			elif Spiel.zufall.randf() < Werte.zahl("figuren", "aengstlich.petzt"):
				petze()
			else:
				flieh()
		_:
			tut = Tut.MECKERT
			_rest = Werte.zahl("figuren", "meckerer.meckert")


func wehrt_sich() -> bool:
	return kaempft and art != "aengstlich"


func _bei_treffer(t: Treffer) -> void:
	_hoer_auf_zu_huepfen()
	abgelenkt = 0.0
	if sache and t.taeter == Spiel.fistus:
		lass_fallen(t.richtung)
	if t.taeter != Spiel.fistus or liegt or leben <= 0.0:
		return
	if wehrt_sich():
		tut = Tut.ALLTAG
		if not wuetend:
			sagt(_satz())
		werde_wuetend()
	elif art == "aengstlich":
		if tut != Tut.FLIEHT:
			sagt(_satz())
		flieh()
	else:
		_reagiere()


## Die Sache fliegt im Bogen weg, Fistus kann sie fangen.
func lass_fallen(richtung := Vector3.ZERO) -> void:
	if sache == null:
		return
	var s := sache
	sache = null
	LoseSache.wirf_hin(s, global_position + Vector3.UP * 1.3, richtung * 1.2 + Vector3.UP * 3.4, Werte.zahl("welt", "klauen.flug"))


func _bei_fall(t: Treffer) -> void:
	super(t)
	figur.halte_oben("")
	verlasse_platz()
	lass_fallen(t.richtung)


## Nach einem K. o. torkelt er nach Hause.
func _aufgestanden() -> void:
	super()
	wuetend = false
	tut = Tut.GEHT


# --- Benutzen -------------------------------------------------------------

func hinweis(_f: Node3D) -> String:
	if liegt:
		return super(_f)
	if sache and not (fliegt or gepackt):
		return Texte.text("wort.reissen")
	return Texte.text("wort.zustecken") if kann_nehmen() else ""


## Wer in der Schlange steht und nichts in der Hand hat, dem lässt sich ein Getränk zustecken. Anderswo stünde das Angebot nur im Weg.
func kann_nehmen() -> bool:
	var s: Sache = Spiel.hand
	return s != null and not s.pflicht and s.klasse() in ["flasche", "dose", "becher"] and sache == null and kennung.is_empty() and has_meta("schlange") and not (liegt or fliegt or gepackt or wuetend) and tut in [Tut.ALLTAG, Tut.MECKERT, Tut.FOLGT]


func benutze(f: Node3D) -> void:
	if liegt:
		super(f)
	elif sache == null and kann_nehmen():
		f.haende.greife(Werte.zahl("welt", "klauen.reissen"), func() -> void:
			if not kann_nehmen():
				return
			var s: Sache = Spiel.hand
			f.haende.leere()
			bekommt(s)
			Ton.spiele("nehmen", global_position, "trinken")
			Ereignisse.schandtat.emit("zustecken", global_position, self), "zuprosten")
	elif sache:
		f.haende.greife(Werte.zahl("welt", "klauen.reissen"), func() -> void:
			if sache == null or liegt:
				return
			var s := sache
			sache = null
			f.haende.nimm(s)
			Ereignisse.schandtat.emit("reissen", global_position, self)
			f.sagt(Texte.zufall("fistus.klauen"))
			beklaut(s.art))
