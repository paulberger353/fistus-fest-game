class_name Gast
extends Gegner
## Partygast in drei Arten: Meckerer, Schläger, Ängstliche. Figuren mit Namen sind Gäste mit Kennung.

enum Tut { ALLTAG, MECKERT, FOLGT, FLIEHT, GEHT }

const TOENE: Array[Color] = [Color("#d86a5a"), Color("#5a8fd8"), Color("#7fc06a"), Color("#d8a84a"), Color("#a06ad0"), Color("#d8d0c0"), Color("#50b0a8"), Color("#e07ab0")]
const ALLTAG := ["stehen", "plaudern", "zuprosten", "telefon", "arme_verschraenkt", "tanzen_1", "anlehnen"]

static var _karten: Array[String] = []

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

var _rest := 0.0
var _umsehen := 0.0
var _blickwinkel := 0.0
var _platzwechsel := 0.0
var _redepause := 0.0
var _angezeigt: Sache


static func neu(art_ := "") -> Gast:
	var g := Gast.new()
	g.art = art_ if not art_.is_empty() else naechste_art()
	g.leben = Werte.zahl("figuren", g.art + ".leben")
	g.leben_max = g.leben
	g.stimme = ["mann_tief", "mann_hell", "frau"][Spiel.zufall.randi() % 3]
	g.ton_farbe = TOENE[Spiel.zufall.randi() % TOENE.size()]
	return g


## Figur mit Namen, reagiert wie ein Meckerer
static func mit_namen(kennung_: String, name_: String, leben_: float, farbe: Color) -> Gast:
	var g := neu("meckerer")
	g.kennung = kennung_
	g.name_text = name_
	g.leben = leben_
	g.leben_max = leben_
	g.ton_farbe = farbe
	g.steht_fest = true
	return g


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
			sache = Sache.neu(["flasche_radler", "flasche_alkoholfrei", "hugo"][Spiel.zufall.randi() % 3])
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


func _hoehe() -> float:
	return 1.8 * groesse


func _process(_delta: float) -> void:
	if sache != _angezeigt:
		_zeige_sache()


func _zeige_sache() -> void:
	_angezeigt = sache
	figur.in_hand(sache.netz() if sache else null, "Right")


# --- Alltag ---------------------------------------------------------------

func _verhalten(delta: float) -> void:
	_rede(delta)
	if wuetend:
		kaempfe(delta)
		return
	match tut:
		Tut.ALLTAG:
			if not gesteuert:
				_alltag(delta)
		Tut.MECKERT:
			_rest -= delta
			stehe()
			if Spiel.fistus:
				schaue_zu(Spiel.fistus.global_position, delta)
			figur.halte("rufen")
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
			if laufe_zu(Spiel.zone.ausgang, Werte.zahl("figuren", "tempo.fliehen")) or abstand_zu(Spiel.zone.ausgang) < 0.9:
				_verschwinde()
		Tut.GEHT:
			figur.gangart = "torkeln"
			if laufe_zu(Spiel.zone.ausgang, 1.0) or abstand_zu(Spiel.zone.ausgang) < 0.9:
				_verschwinde()


func abstand_zu(ort: Vector3) -> float:
	return Vector2(ort.x - global_position.x, ort.z - global_position.z).length()


func _alltag(delta: float) -> void:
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
		return
	_platzwechsel -= delta
	if _platzwechsel <= 0.0:
		_platzwechsel = Werte.spanne("figuren", "gast.platz")
		var neuer: Dictionary = Spiel.zone.freier_platz()
		if not neuer.is_empty():
			nimm_platz(neuer)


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


# --- Sehen und Reagieren --------------------------------------------------

func sieht_fistus() -> bool:
	var f := Spiel.fistus
	if f == null or liegt or fliegt or gepackt or blind_zeit > 0.0 or betaeubt_zeit > 0.0:
		return false
	if abstand(f) > Werte.zahl("figuren", "sicht.weite") or winkel_zu(f.global_position) > Werte.zahl("figuren", "sicht.winkel"):
		return false
	var frage := PhysicsRayQueryParameters3D.create(kopf() + Vector3.DOWN * 0.25, f.global_position + Vector3.UP * 1.4, EBENE_WELT)
	return get_world_3d().direct_space_state.intersect_ray(frage).is_empty()


func _satz() -> String:
	return Texte.zufall(sprueche if not sprueche.is_empty() else "gast." + art)


func beklaut(_was: String) -> void:
	_reagiere()


func beleidigt() -> void:
	_reagiere()


func angepinkelt() -> void:
	if liegt:
		return
	sagt(Texte.zufall("gast.angepinkelt"))
	_reagiere(false)


func _reagiere(spricht := true) -> void:
	if liegt or wuetend or tut == Tut.FLIEHT or gesteuert and platz.is_empty():
		return
	if spricht and Spiel.zufall.randf() < 0.8:
		sagt(_satz())
	match art:
		"schlaeger": werde_wuetend()
		"aengstlich": flieh()
		_:
			tut = Tut.MECKERT
			_rest = Werte.zahl("figuren", "meckerer.meckert")


func wehrt_sich() -> bool:
	return kaempft and art != "aengstlich"


func _bei_treffer(t: Treffer) -> void:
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
	verlasse_platz()
	lass_fallen(t.richtung)


## Nach einem K. o. torkelt er nach Hause.
func _aufgestanden() -> void:
	collision_layer = EBENE_FIGUREN
	leben = leben_max * 0.3
	wuetend = false
	tut = Tut.GEHT


# --- Benutzen -------------------------------------------------------------

func hinweis(_f: Node3D) -> String:
	if fliegt or gepackt:
		return ""
	if liegt:
		return "" if durchsucht else Texte.text("wort.durchsuchen")
	if sache:
		return Texte.text("wort.reissen")
	return ""


func benutze(f: Node3D) -> void:
	if liegt:
		f.haende.greife(Werte.zahl("welt", "klauen.durchsuchen"), _durchsuche.bind(f), "aufheben_boden", 0.0)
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


func _durchsuche(f: Node3D) -> void:
	if durchsucht:
		return
	durchsucht = true
	var fund := _fund()
	f.haende.melde_diebstahl(global_position)
	if fund == null:
		f.sagt(Texte.text("fistus.nichts"))
	else:
		f.haende.nimm(fund)


func _fund() -> Sache:
	if sache:
		return sache
	var w := Spiel.zufall.randf() * 100.0
	var bier := Werte.zahl("welt", "beute.bier")
	var leer := bier + Werte.zahl("welt", "beute.leer")
	if w < bier:
		return Sache.neu("flasche_gruen")
	if w < leer:
		return Sache.neu("flasche_braun", false)
	if w < leer + Werte.zahl("welt", "beute.droge"):
		return Sache.neu("joint" if Spiel.stand.zone == 1 else ["joint", "tuetchen", "pille", "pilz"][Spiel.zufall.randi() % 4])
	return null
