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
## Tragen immer dasselbe Hemd, darum gibt es sie nur einmal zugleich
const EINMALIG := ["gast_13", "gast_14"]
## Figuren mit Namen, bis sie eigene Modelle haben: Modell und Größe
const PLATZHALTER := {"malte": ["gast_23", 1.84], "vivi": ["gast_09", 1.70], "konstantin": ["gast_05", 1.82]}
## Diese Figuren haben schon ein eigenes Modell: Modell und Größe
const EIGENE := {"runa": ["greta", 1.68], "ralle": ["spitzer", 1.76], "maurice": ["maurice", 1.80], "raucher": ["raucher", 1.82]}
const ALLTAG := ["stehen", "plaudern", "zuprosten", "telefon", "arme_verschraenkt", "tanzen_1", "anlehnen"]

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
var modell := "gast"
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

var _rest := 0.0
var _umsehen := 0.0
var _blickwinkel := 0.0
var _platzwechsel := 0.0
var _redepause := 0.0
var _angezeigt: Sache
## Abstand, den er mit Namen von einem Feuer hält
var _brandnah := 0.0
var _petzt_bei: Kaempfer


static func neu(art_ := "") -> Gast:
	var g := Gast.new()
	g.art = art_ if not art_.is_empty() else naechste_art()
	g.leben = Werte.zahl("figuren", g.art + ".leben")
	g.leben_max = g.leben
	g.nimm_modell(_ziehe_modell(g.art))
	g.ton_farbe = _ziehe_farbe(g.modell)
	return g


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
static func _ziehe_modell(art_: String) -> String:
	for id: int in _da.keys():
		if _da[id].get_ref() == null:
			_da.erase(id)
	var grenzen: Array = ARTEN.get(art_, [1, MODELLE.size()])
	var wahl: Array[String] = []
	var wenigste := 1000
	for nr in range(grenzen[0], grenzen[1] + 1):
		var name_ := "gast_%02d" % nr
		var zahl := _mit_modell(name_).size()
		if name_ in EINMALIG and zahl > 0 or zahl > wenigste:
			continue
		if zahl < wenigste:
			wenigste = zahl
			wahl.clear()
		wahl.append(name_)
	return wahl[Spiel.zufall.randi() % wahl.size()]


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
	return g


## Figuren mit Namen leihen sich ein Gastmodell in ihrer Hemdfarbe.
func nimm_platzhalter() -> void:
	if EIGENE.has(kennung):
		_da[get_instance_id()] = weakref(self)
		modell = EIGENE[kennung][0]
		groesse = EIGENE[kennung][1] / 1.8
		ton_farbe = Color.WHITE
	elif PLATZHALTER.has(kennung):
		nimm_modell(PLATZHALTER[kennung][0], PLATZHALTER[kennung][1])


## Wie gemischte Karten, damit die Anteile stimmen
static func naechste_art() -> String:
	if _karten.is_empty():
		for a: String in ["meckerer", "schlaeger", "aengstlich"]:
			for i in roundi(Werte.zahl("figuren", "gast." + a) / 5.0):
				_karten.append(a)
		for i in range(_karten.size() - 1, 0, -1):
			var j := Spiel.zufall.randi_range(0, i)
			var k := _karten[i]
			_karten[i] = _karten[j]
			_karten[j] = k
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
	figur.grundhaltung = haltung if haltung != "stehen" or not platz.is_empty() else ALLTAG[Spiel.zufall.randi() % ALLTAG.size()]
	add_child(figur)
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
	return steht_fest and not gesteuert and not wuetend and tut == Tut.ALLTAG and _lauftempo <= 0.0


func abstand_zu(ort: Vector3) -> float:
	return Vector2(ort.x - global_position.x, ort.z - global_position.z).length()


func _alltag(delta: float) -> void:
	if Spiel.koerper.nass > 0.0 and Spiel.fistus and (kennung.is_empty() or not steht_fest) and _weiche(Spiel.fistus.global_position, Werte.zahl("fistus", "drang.nass_abstand"), delta):
		return
	if abgelenkt > 0.0:
		if kennung.is_empty() or not _weiche(abgelenkt_ort, _brandnah, delta):
			stehe()
			schaue_zu(abgelenkt_ort, delta)
		return
	_brandnah = 0.0
	if starrt > 0.0 and Spiel.fistus:
		starrt -= delta
		stehe()
		schaue_zu(Spiel.fistus.global_position, delta)
		return
	if not platz.is_empty() and abstand_zu(platz.ort) > 0.5:
		laufe_zu(platz.ort, Werte.zahl("figuren", "tempo.gehen"))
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
		# Die letzten Zentimeter auf seinen Platz, sonst verengt er den Durchgang daneben
		if not platz.is_empty() and (Spiel.fistus == null or Vector2(Spiel.fistus.global_position.x - platz.ort.x, Spiel.fistus.global_position.z - platz.ort.z).length() > 0.7):
			global_position = global_position.move_toward(Vector3(platz.ort.x, global_position.y, platz.ort.z), delta * 0.5)
		return
	_platzwechsel -= delta
	if _platzwechsel <= 0.0:
		_platzwechsel = Werte.spanne("figuren", "gast.platz")
		var neuer: Dictionary = Spiel.zone.freier_platz()
		if not neuer.is_empty():
			nimm_platz(neuer)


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
	if not p.is_empty():
		p["wer"] = self
		if p.has("haltung") and figur:
			figur.grundhaltung = p.haltung


func verlasse_platz() -> void:
	if platz.get("wer") == self:
		platz.erase("wer")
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
	return Texte.text("wort.reissen") if sache and not (fliegt or gepackt) else ""


func benutze(f: Node3D) -> void:
	if liegt:
		super(f)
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
