class_name Tarnung
extends Node
## Fistus als Udo: Perücke Nr. 7, Sonnenbrille und UDO-Shirt. Hängt in jeder Zone und ist der einzige Ort, der entscheidet,
## ob man ihn für den DJ hält (L-BACK-03, Pflichtenheft, Kapitel 14). Ohne die drei Teile tut hier nichts etwas.

signal angelegt
signal aufgeflogen(grund: String)

const TEILE := ["peruecke", "sonnenbrille", Aussehen.UDOSHIRT]
## Näher darf kein Wütender sein, wenn er in die Rolle schlüpft, wie beim Spiegel
const RUHE := 14.0
## Nach diesen Gründen hat er anderes zu tun als eine Ausrede
const SPRACHLOS := ["kotzen", "filmriss", "amok"]
const SCHANDTATEN := {"anpinkeln": "pinkeln", "pinkeln": "pinkeln", "kunde_vier": "pinkeln", "hose": "hose", "blackout": "filmriss"}
## So schief hängt sie ihm nach dem Auffliegen über dem Ohr, und so weit rutscht sie vorher, in Grad
const SCHIEF := 34.0
const RUTSCHT := 20.0
## Ruckbild beim Auffliegen in Sekunden
const RUCKT := 1.2
## Im freien Spiel begrüßt ihn jeder von ihnen einmal: Kennung -> Abschnitt
const TREFFEN := {"ingo": "double.treffen_udo", "holger": "double.treffen_holger", "strich": "double.treffen_kai", "kante": "double.treffen_jannik", "broesel": "double.treffen_albrecht"}
const TREFFEN_BIS := 3.0
## So nah spricht ihn ein Roadie an, und so lange schweigen danach die anderen
const GRUSS_BIS := 3.5
const GRUSS_PAUSE := 9.0
## Sekunden von Udos letztem Wort bis zum Club und von dort bis zur Antwort des echten
const CLUB_NACH := 0.4
const UDO_NACH := 3.0
const CLUB := ["menge_jubel", "menge_lachen", "menge_pruegelei"]

## Wo die Lautsprecher der Durchsage hängen, stellt BackstageDouble ein
var lautsprecher: Node3D
var durchsage_rest := 0.0

var _ueber := 0.0
var _gewarnt := false
var _gedraengt := false
var _ruckt := 0.0
var _gruss := 0.0
var _gegruesst := {}
var _blick := 0.0
## Sätze, die auf jemanden warten: {wer, text, nach, dann}
var _reden: Array[Dictionary] = []


static func zustand() -> String:
	return Spiel.stand.merker.get("tarnung", "")


static func traegt(teil: String) -> bool:
	return teil in Spiel.stand.kleidung


static func traegt_alles() -> bool:
	return TEILE.all(traegt)


static func fehlt() -> Array:
	return TEILE.filter(func(t: String) -> bool: return not traegt(t))


## Halten ihn gerade alle für Udo?
static func gilt() -> bool:
	return zustand() == "an" and traegt_alles()


## Steht die Nebenaufgabe unter der Aufgabe?
static func gesucht() -> bool:
	return Spiel.stand.merker.get("double_zettel", false) and not traegt_alles()


## So schief sitzt die Perücke in Grad
static func schraege() -> float:
	if zustand() == "auf":
		return SCHIEF
	var voll := rutscht()
	return voll * (RUTSCHT + sin(Time.get_ticks_msec() * 0.008) * 4.0)


## 0 bis 1: so weit ist sie schon gerutscht
static func rutscht() -> float:
	if Spiel.koerper == null:
		return 0.0
	return clampf(inverse_lerp(_zahl("pegel_warnt"), _zahl("pegel_hoechstens"), Spiel.koerper.pegel), 0.0, 1.0)


static func _zahl(name_: String) -> float:
	return Werte.zahl("zonen", "tarnung." + name_)


func _ready() -> void:
	name = "Tarnung"
	Ereignisse.treffer.connect(_bei_treffer)
	Ereignisse.schandtat.connect(_bei_schandtat)


func _process(_delta: float) -> void:
	var f := Spiel.fistus
	if f and f.figur and traegt("peruecke"):
		Aussehen.kippe_peruecke(f.figur.skelett, schraege())


func _physics_process(delta: float) -> void:
	var f := Spiel.fistus
	if f == null or Spiel.szene != null:
		return
	_ruckle(delta)
	_rede_weiter()
	durchsage_rest = maxf(durchsage_rest - delta, 0.0)
	_gruss = maxf(_gruss - delta, 0.0)
	if not traegt_alles():
		if zustand() == "an":
			fliege_auf("teil")
		return
	match zustand():
		"":
			if niemand_wuetend():
				werde_udo()
			else:
				_setze("auf")
		"an":
			_pruefe(f, delta)
			_begruesse_bosse(f, delta)


## Alles, was sich nicht von selbst meldet
func _pruefe(f: Fistus, delta: float) -> void:
	var k := Spiel.koerper
	if f.raserei_zeit > 0.0:
		fliege_auf("amok")
	elif f.rausch.kotzt():
		fliege_auf("kotzen")
	elif f.angriffe.gepackter != null:
		fliege_auf("packen")
	elif f.unfug.strahlt and f.unfug.daneben():
		fliege_auf("pinkeln")
	else:
		_ueber = _ueber + delta if k.pegel > _zahl("pegel_hoechstens") else 0.0
		if _ueber > _zahl("pegel_frist"):
			fliege_auf("pegel")
	if not gilt():
		return
	if k.pegel >= _zahl("pegel_warnt") and not _gewarnt:
		Spiel.zone.krawatte.sage(Texte.text("krawatte.double_warnt"), 1)
	_gewarnt = k.pegel >= _zahl("pegel_warnt")
	if k.drang > 80.0 and not _gedraengt:
		_gedraengt = true
		sprich(f, Texte.text("double.weg"))
	elif k.drang < 50.0:
		_gedraengt = false


func niemand_wuetend() -> bool:
	for g: Kaempfer in get_tree().get_nodes_in_group("figuren"):
		if g is Gegner and g.wuetend and not g.liegt and g.abstand(Spiel.fistus) < RUHE:
			return false
	return true


func _setze(neu: String) -> void:
	Spiel.stand.merker["tarnung"] = neu
	_ueber = 0.0


## Das dritte Teil sitzt
func werde_udo() -> void:
	_setze("an")
	Ton.spiele("nehmen", Spiel.fistus.global_position, "trinken")
	Spiel.zone.krawatte.sage(Texte.zufall("krawatte.double_an"), 1)
	if not Spiel.stand.merker.get("double_war", false):
		Spiel.stand.merker["double_war"] = true
		Ereignisse.schandtat.emit("hochstapelei", Spiel.fistus.global_position, null)
	_beruhige()
	angelegt.emit()


## Vor dem Spiegel: Sitzt wieder
func richte() -> void:
	if zustand() != "auf" or not traegt_alles():
		return
	_setze("an")
	sprich(Spiel.fistus, Texte.text("double.richten"))
	_beruhige()
	angelegt.emit()


## Er hängt Nr. 7 selbst zurück, da fliegt nichts auf
func lege_ab() -> void:
	_setze("")


func _beruhige() -> void:
	for r: Kaempfer in get_tree().get_nodes_in_group("figuren"):
		if r is Roadie:
			r.beruhige_dich()


func fliege_auf(grund: String) -> void:
	if zustand() != "an":
		return
	_setze("auf")
	_ruckt = RUCKT
	_reden.clear()
	Ton.spiele("plattenkratzer")
	Spiel.zone.krawatte.sage(Texte.zufall("krawatte.double_auf"), 1)
	if not grund in SPRACHLOS:
		sprich(Spiel.fistus, Texte.zufall("double.ertappt"))
	var zeuge: Roadie = null
	for r: Kaempfer in get_tree().get_nodes_in_group("figuren"):
		if not r is Roadie:
			continue
		if not r.liegt and r.hat_im_blick() and (zeuge == null or r.abstand(Spiel.fistus) < zeuge.abstand(Spiel.fistus)):
			zeuge = r
		r.kehre_zurueck()
	if zeuge:
		sprich(zeuge, Texte.zufall("double.roadie_ertappt"), Spiel.fistus)
	aufgeflogen.emit(grund)


func _ruckle(delta: float) -> void:
	if _ruckt <= 0.0:
		return
	var davor := ceili(_ruckt / 0.24)
	_ruckt -= delta
	if ceili(_ruckt / 0.24) != davor:
		Ereignisse.wucht.emit(0.05, 0.5)


func _bei_treffer(t: Treffer, ziel: Node) -> void:
	if gilt() and t.taeter != null and t.taeter == Spiel.fistus and ziel is Kaempfer:
		fliege_auf("treffer")


func _bei_schandtat(art: String, _ort: Vector3, _opfer: Node) -> void:
	if SCHANDTATEN.has(art) and gilt():
		fliege_auf(SCHANDTATEN[art])


# --- Reden ------------------------------------------------------------------

## Sagt es, sobald er selbst und nach ausgeredet haben
func sprich(wer: Node3D, text: String, nach: Node3D = null, dann := Callable()) -> void:
	_reden.append({"wer": wer, "text": text, "nach": nach, "dann": dann})
	_rede_weiter()


func _rede_weiter() -> void:
	var besetzt := []
	for r in _reden.duplicate():
		if not is_instance_valid(r.wer) or r.wer is Kaempfer and r.wer.liegt:
			_reden.erase(r)
			continue
		if r.wer in besetzt or r.nach in besetzt or Ton.redet(r.wer) or is_instance_valid(r.nach) and Ton.redet(r.nach):
			besetzt.append(r.wer)
			continue
		_reden.erase(r)
		besetzt.append(r.wer)
		Ereignisse.sprechblase.emit(r.wer, r.text, 0.0)
		if r.dann.is_valid():
			r.dann.call()


## Hat gerade niemand sonst gegrüßt? Jeder Roadie einmal.
func darf_gruessen(r: Roadie) -> bool:
	if _gruss > 0.0 or _gegruesst.has(r.get_instance_id()) or Dreierwahl.offene():
		return false
	_gruss = GRUSS_PAUSE
	_gegruesst[r.get_instance_id()] = true
	return true


func _begruesse_bosse(f: Fistus, delta: float) -> void:
	_blick -= delta
	if _blick > 0.0 or Spiel.zone.freies_spiel == null or not Spiel.zone.gegner_name().is_empty():
		return
	_blick = 0.25
	for g: Kaempfer in get_tree().get_nodes_in_group("figuren"):
		if TREFFEN.has(g.kennung) and not _gegruesst.has(g.kennung) and not g.liegt and g.abstand(f) < TREFFEN_BIS and g.freie_bahn(f) and f.sieht(g):
			_gegruesst[g.kennung] = true
			sprich(g, Texte.text(TREFFEN[g.kennung]))


# --- Befehle ----------------------------------------------------------------

func kommandiere(r: Roadie) -> void:
	var z := Texte.alle("wahl.befehl")
	var gesperrt := {} if Roadieduell.gegner_fuer(r) else {2: z[4]}
	Dreierwahl.frage(z[0], z.slice(1, 4), gesperrt, r, _befiehl.bind(r))


func _befiehl(nr: int, r: Roadie) -> void:
	if not is_instance_valid(r) or not r.nimmt_befehle():
		return
	var f := Spiel.fistus
	var anderer := Roadieduell.gegner_fuer(r) if nr == 2 else null
	if nr == 2 and anderer == null:
		return
	sprich(f, Texte.text("double.befehl_%d" % (nr + 1)))
	f.figur.spiele("beleidigen", 1.0, "oben")
	match nr:
		0:
			r.befolge("pause")
			sprich(r, Texte.zufall("double.roadie_pause"), f)
		1:
			r.befolge("stulle")
			sprich(r, Texte.zufall("double.roadie_stulle"), f)
		2:
			Roadieduell.beginne(r, anderer)
			sprich(r, Texte.zufall("double.roadie_duell"), f)


# --- Durchsage --------------------------------------------------------------

func waehle_durchsage(mikro: Node3D) -> void:
	if durchsage_rest > 0.0:
		return
	var z := Texte.alle("wahl.durchsage")
	Dreierwahl.frage(z[0], z.slice(1, 4), {}, mikro, sage_durch)


## Erst er, dann der Club durch die Wand, zuletzt der echte Udo
func sage_durch(nr: int) -> void:
	if not gilt() or durchsage_rest > 0.0:
		return
	durchsage_rest = _zahl("durchsage_pause")
	var f := Spiel.fistus
	Ton.spiele("mikro_knackt")
	f.set_meta("mikrofon", true)
	sprich(f, Texte.text("double.durchsage_%d" % (nr + 1)))
	Spiel.stand.merker["durchsage"] = nr + 1
	var gesagt: String = Spiel.stand.merker.get("double_gesagt", "")
	if not str(nr + 1) in gesagt:
		Spiel.stand.merker["double_gesagt"] = gesagt + str(nr + 1)
		Ereignisse.schandtat.emit("durchsage", f.global_position, null)
	await _ausgeredet(f)
	if not is_inside_tree():
		return
	f.remove_meta("mikrofon")
	await get_tree().create_timer(CLUB_NACH, false).timeout
	if not is_inside_tree():
		return
	Ton.spiele(CLUB[nr], null, "menge", "Umgebung")
	_wirke(nr)
	await get_tree().create_timer(UDO_NACH, false).timeout
	if is_inside_tree() and is_instance_valid(lautsprecher):
		sprich(lautsprecher, Texte.text("double.udo_antwort_%d" % (nr + 1)), f)


func _ausgeredet(wer: Node3D) -> void:
	for i in 900:
		await get_tree().physics_frame
		if not is_inside_tree() or not _reden.any(func(r: Dictionary) -> bool: return r.wer == wer) and not Ton.redet(wer):
			return


func _wirke(nr: int) -> void:
	if not gilt():
		return
	var da: Array[Roadie] = []
	for r: Kaempfer in get_tree().get_nodes_in_group("figuren"):
		if r is Roadie and r.nimmt_befehle() and r.abstand(Spiel.fistus) < _zahl("durchsage_weit"):
			da.append(r)
	da.sort_custom(func(a: Roadie, b: Roadie) -> bool: return a.abstand(Spiel.fistus) < b.abstand(Spiel.fistus))
	match nr:
		0:
			for r in da:
				r.befolge("pause")
			if not da.is_empty():
				sprich(da[0], Texte.zufall("double.roadie_pause"))
		1:
			for h: Kaempfer in get_tree().get_nodes_in_group("figuren"):
				if h is Holger:
					h.halte_ohren_zu(_zahl("ohren"))
		2:
			if da.size() > 1:
				Roadieduell.beginne(da[0], da[1])
				sprich(da[0], Texte.zufall("double.roadie_duell"))
