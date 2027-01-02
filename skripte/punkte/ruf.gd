class_name Ruf
extends Node
## Der Ruf eilt voraus (L-HUMOR-08): Zählt auffällige Taten je Zone und macht sie in der nächsten zum Gerücht, mit Plakat,
## Sätzen und einer kleinen Folge. Was genau passiert, steht in RufFolgen. Gerüchte geben keine Punkte und sind nie nötig.
##
## Gezählt wird in merker["ruf"], es fällt also mit dem Stand zurück. Rächer, die schon da waren, stehen in dauerhaft["ruf_erledigt"].

## Die Reihenfolge entscheidet bei gleichem Rang.
## arten: Schandtaten, die zählen. von: Zonen, in denen sie zählen. In der nächsten gilt das Gerücht, im freien Spiel in allen aus frei.
## wo: liebste Wandstelle. stimmen: Gäste mit dieser Sprecherstimme tuscheln darüber
const TATEN := {
	"dixi": {"arten": ["dixi"], "von": [1], "frei": [4], "gewicht": 10, "bild": "bleistift", "wo": "", "stimmen": ["frau_1"]},
	"tuersteher": {"arten": [], "von": [1], "frei": [4], "gewicht": 9, "bild": "umrisse", "wo": "", "stimmen": ["frau_1"]},
	"schlange": {"arten": ["schlange"], "von": [1], "frei": [4], "gewicht": 8, "bild": "foto", "wo": "theke", "stimmen": ["mann_1", "frau_2"]},
	"thomas": {"arten": [], "von": [1], "frei": [4], "gewicht": 7, "bild": "herz", "wo": "eingang", "stimmen": ["frau_4"]},
	"pinkeln": {"arten": ["pinkeln", "anpinkeln", "hose"], "von": [1], "frei": [4], "gewicht": 6, "bild": "laterne", "wo": "theke", "stimmen": ["mann_1"]},
	"bierpong": {"arten": ["bierpong"], "von": [2, 4], "frei": [3], "gewicht": 9, "bild": "foto", "wo": "", "stimmen": ["roadie"]},
	"buffet": {"arten": ["buffet"], "von": [2, 4], "frei": [3], "gewicht": 7, "bild": "pfeil", "wo": "kueche", "stimmen": []},
	"feuer": {"arten": ["feuer"], "von": [1, 2, 3, 4], "frei": [1, 3, 4], "gewicht": 5, "bild": "flamme", "wo": "buehne", "stimmen": ["mann_3", "roadie"]},
	"thron": {"arten": ["thron"], "von": [3], "frei": [4], "gewicht": 8, "bild": "thron", "wo": "", "stimmen": ["mann_1"]},
}
## Wer wegen welcher Tat persönlich vorbeikommt
const RAECHER := ["dixi", "bierpong"]
## Auf der Bühne gibt es keine Wand vor Fistus, dort hängt dieses Gerücht nicht, sondern wird hochgehalten
const HOCHGEHALTEN := "thron"

## In Tests der übrigen Regeln kommt kein Rächer von selbst, er träfe sonst zufällig jedes davon
static var raecher_an := not Aufruf.testlauf() and not Aufruf.hat("messen") and not Aufruf.nimmt_auf()

## Die Gerüchte dieser Zone, das auffälligste zuerst
var aktiv: Array[String] = []
var plakate := {}
var folgen: RufFolgen
var raecher: Raecher
var zone: Zone
var _frei := false
var _uhr := 0.0
var _takt := 0.0
var _pause := 0.0
## Nach dem ersten Tuscheln streitet Fistus einmal je Zone ab
var _streitet := -1.0
var _stritt := false
var _ergaenzt: Node
var _ergaenzt_rest := 0.0
## Erst bauen, wenn er nicht hinsieht: {ort, tut}
var _spaeter: Array[Dictionary] = []
var _hinter_dem_vorhang := true


static func neu(zone_: Zone) -> Ruf:
	var r := Ruf.new()
	r.name = "Ruf"
	r.zone = zone_
	return r


# --- Zählen und auswählen ---------------------------------------------------

## So oft ist das in diesen Zonen vorgekommen. Zwei Taten verraten sich auch in Ständen ohne Zählung.
static func zahl(stand: Spielstand, kennung: String, zonen: Array) -> int:
	var summe := 0
	var gezaehlt: Dictionary = stand.merker.get("ruf", {})
	for z: int in zonen:
		summe += int(gezaehlt.get(str(z), {}).get(kennung, 0))
	if summe == 0 and 1 in zonen:
		if kennung == "tuersteher" and stand.merker.get("tuersteher_besiegt", false) or kennung == "dixi" and "dixi_2" in stand.zerstoert:
			return 1
	return summe


static func schwelle(kennung: String) -> int:
	return int(Werte.zahl("zonen", "ruf.pinkeln_ab")) if kennung == "pinkeln" else 1


## 0 heißt: Darüber redet niemand
static func rang(stand: Spielstand, kennung: String, zonen: Array) -> float:
	var n := zahl(stand, kennung, zonen)
	var ab := schwelle(kennung)
	return float(TATEN[kennung].gewicht) + minf(float(n) / ab - 1.0, 3.0) if n >= ab else 0.0


## Alles, was sich bis hierher herumgesprochen hat, egal wo
static func erreicht(stand: Spielstand) -> Array[String]:
	var alle: Array[String] = []
	for k: String in TATEN:
		if rang(stand, k, TATEN[k].von) > 0.0:
			alle.append(k)
	return alle


## Was in dieser Zone gilt. Ohne Zufall: Derselbe Stand ergibt immer dieselbe Auswahl.
static func auswahl(stand: Spielstand, nummer: int, frei := false) -> Array[String]:
	var alle: Array[String] = []
	var raenge := {}
	for k: String in TATEN:
		var t: Dictionary = TATEN[k]
		if frei and not nummer in t.frei:
			continue
		# Was hier selbst passiert ist, hat ja jeder gesehen
		var zonen: Array = t.von.filter(func(z: int) -> bool: return z != nummer) if frei else t.von.filter(func(z: int) -> bool: return z == nummer - 1)
		raenge[k] = rang(stand, k, zonen)
		if raenge[k] > 0.0:
			alle.append(k)
	var reihe := TATEN.keys()
	alle.sort_custom(func(a: String, b: String) -> bool:
		return raenge[a] > raenge[b] if raenge[a] != raenge[b] else reihe.find(a) < reihe.find(b))
	return alle if frei else alle.slice(0, int(Werte.zahl("zonen", "ruf.hoechstens")))


func melde(kennung: String) -> void:
	if not kennung in TATEN:
		return
	var hier: Dictionary = Spiel.stand.merker.get_or_add("ruf", {}).get_or_add(str(zone.nummer), {})
	hier[kennung] = int(hier.get(kennung, 0)) + 1


func _bei_schandtat(art: String, ort: Vector3, _opfer: Node) -> void:
	for k: String in TATEN:
		if art in TATEN[k].arten and zone.nummer in TATEN[k].von:
			# Im ersten Dixi saß ja niemand
			if k != "dixi" or "dixi_2" in Spiel.stand.zerstoert:
				melde(k)
	folgen.bei_schandtat(art, ort)


## Jeder Satz und jedes Geschenk nur einmal, auch wenn er im freien Spiel durch dieselbe Tür wiederkommt
func schon(was: String) -> bool:
	return _marke(was) in Spiel.stand.merker.get("ruf", {}).get("gesagt", [])


func hake_ab(was: String) -> void:
	if not schon(was):
		Spiel.stand.merker.get_or_add("ruf", {}).get_or_add("gesagt", []).append(_marke(was))


func _marke(was: String) -> String:
	return "frei:" + was if _frei else was


# --- Aufbau -----------------------------------------------------------------

func _ready() -> void:
	folgen = RufFolgen.new(self)
	Ereignisse.schandtat.connect(_bei_schandtat)
	Ereignisse.boss_beginnt.connect(func(_b: Kaempfer) -> void: weiche())
	_frei = zone.freies_spiel != null
	if Aufruf.nimmt_auf() and not Aufruf.wert("ruf").is_empty():
		_fuer_bilder(Aufruf.wert("ruf").split(","))
	_gelte(auswahl(Spiel.stand, zone.nummer, _frei))
	_hinter_dem_vorhang = false


## --ruf=dixi,pinkeln stellt für ein Bild genau diese Gerüchte ein
func _fuer_bilder(kennungen: PackedStringArray) -> void:
	for k in kennungen:
		if k in TATEN:
			var aus: int = zone.nummer - 1 if not _frei and zone.nummer - 1 in TATEN[k].von else TATEN[k].von[0]
			Spiel.stand.merker.get_or_add("ruf", {}).get_or_add(str(aus), {})[k] = schwelle(k)


func _gelte(neue: Array[String]) -> void:
	var stellen: Array[Dictionary] = zone.ruf_stellen().duplicate()
	for p: Aushang in plakate.values():
		stellen = stellen.filter(func(s: Dictionary) -> bool: return s.ort.distance_to(p.get_meta("stelle")) > 0.1)
	var offen := neue.filter(func(k: String) -> bool: return not plakate.has(k) and (k != HOCHGEHALTEN or _frei))
	# Das auffälligste hängt dort, wo er zuerst hinsieht. Danach darf jeder an seine Lieblingsstelle, der Rest nimmt, was frei ist.
	var verteilt := {}
	if not stellen.is_empty() and not offen.is_empty() and plakate.is_empty() and TATEN[offen[0]].wo != "buehne":
		verteilt[offen[0]] = stellen.pop_front()
	for k: String in offen:
		for s: Dictionary in stellen:
			if not verteilt.has(k) and s.get("wo", "") == TATEN[k].wo and not s.get("wo", "").is_empty():
				verteilt[k] = s
		if verteilt.has(k):
			stellen.erase(verteilt[k])
	for k: String in offen:
		if not verteilt.has(k) and not stellen.is_empty():
			verteilt[k] = stellen.pop_front()
	for k: String in neue:
		if k in aktiv:
			continue
		aktiv.append(k)
		if verteilt.has(k):
			var s: Dictionary = verteilt[k]
			baue_ungesehen(s.ort, _haenge.bind(k, s))
		folgen.stelle_auf(k, verteilt.get(k, {}))


func _haenge(kennung: String, s: Dictionary) -> void:
	var a := Aushang.neu(Texte.text("ruf.plakat." + kennung), TATEN[kennung].bild, _foto(kennung))
	a.name = "Plakat_" + kennung
	a.position = s.ort
	a.rotation_degrees = Vector3(0, s.dreh, [-2.2, 1.6, 2.8, -1.3, 2.0][hash(kennung) % 5])
	a.set_meta("stelle", s.ort)
	plakate[kennung] = a
	zone.add_child(a)


## Das jüngste Bild von dieser Tat
static func _foto(kennung: String) -> Dictionary:
	for i in range(Spiel.stand.fotos.size() - 1, -1, -1):
		var f: Dictionary = Spiel.stand.fotos[i]
		if f.art in TATEN[kennung].arten and int(f.zone) in TATEN[kennung].von:
			return f
	return {}


## Hinter dem Ladebildschirm sofort, mitten im Spiel erst, wenn er gerade nicht hinsieht
func baue_ungesehen(ort: Vector3, tut: Callable) -> void:
	if _hinter_dem_vorhang:
		tut.call()
	else:
		_spaeter.append({"ort": ort, "tut": tut})


static func sieht(ort: Vector3) -> bool:
	var f := Spiel.fistus
	return f != null and f.augen().distance_to(ort) < 30.0 and (f.augen().distance_to(ort) < 2.5 or f.blick().angle_to(ort - f.augen()) < deg_to_rad(66.0))


# --- Ablauf -----------------------------------------------------------------

func _physics_process(delta: float) -> void:
	if Spiel.fistus == null or Spiel.zone != zone or Spiel.szene:
		return
	_uhr += delta
	_pause -= delta
	if raecher and (not is_instance_valid(raecher) or raecher.is_queued_for_deletion()):
		raecher = null
	if raecher and (not zone.gegner_name().is_empty() or zone.rauswurf or Spiel.laedt or Spiel.fistus.in_pruefung or zone.zwischen and zone.zwischen.kaempft() or _wache_unterwegs()):
		weiche()
	folgen.schritt(delta)
	_ergaenze(delta)
	_streite_ab(delta)
	_takt -= delta
	if _takt > 0.0:
		return
	_takt = 0.2
	if zone.freies_spiel and not _frei:
		_werde_frei()
	if not _spaeter.is_empty() and not sieht(_spaeter[0].ort):
		_spaeter.pop_front().tut.call()
	if aktiv.is_empty():
		return
	_fluestere()
	if _pause <= 0.0 and ist_ruhig():
		_tuschle()
	if raecher_an and not _frei:
		schicke_raecher()


## Aus der Schlussparty wird ohne Ladepause das freie Spiel: Jetzt gilt alles, was er je angestellt hat
func _werde_frei() -> void:
	if zone.nummer == 4 and not (zone.get("frei") and zone.get("frei").fertig):
		return
	_frei = true
	_gelte(auswahl(Spiel.stand, zone.nummer, true))


func ist_ruhig() -> bool:
	return Spiel.szene == null and not Spiel.laedt and not Spiel.kampf.laeuft() and zone.gegner_name().is_empty() and not Spiel.fistus.in_pruefung and not Spiel.koerper.schaeumt and not (is_instance_valid(raecher) and raecher.stoert())


## Er steht vor einem Plakat und liest
func _fluestere() -> void:
	var f := Spiel.fistus
	for p: Aushang in plakate.values():
		var hin := p.global_position - f.augen()
		if hin.length() < Werte.zahl("zonen", "ruf.sieht_ab") and f.blick().angle_to(hin) < deg_to_rad(24.0):
			zone.krawatte.hinweis("ruf")


func _tuschle() -> void:
	for k in aktiv:
		for stimme: String in TATEN[k].stimmen:
			if k == HOCHGEHALTEN and not _frei or schon(k + "." + stimme) or not Texte.gibt_es("ruf.%s.%s" % [k, stimme]):
				continue
			var wer := folgen.sprecher(k, stimme)
			if wer:
				tuschle(wer, k, stimme)
				return


## Sagt seinen Satz über die Tat, jeder genau einmal
func tuschle(wer: Kaempfer, kennung: String, stimme: String) -> void:
	hake_ab(kennung + "." + stimme)
	if wer is Gast:
		wer.starrt = maxf(wer.starrt, 3.5)
	var satz := Texte.text("ruf.%s.%s" % [kennung, stimme])
	wer.sagt(satz)
	_pause = Werte.zahl("zonen", "ruf.tuscheln_pause")
	if not _stritt:
		_stritt = true
		_streitet = maxf(Ton.satzdauer(wer, satz), Sprechblasen.dauer_fuer(satz)) + 0.4


func _streite_ab(delta: float) -> void:
	if _streitet < 0.0:
		return
	_streitet -= delta
	if _streitet < 0.0 and ist_ruhig() and not Ton.redet(Spiel.fistus):
		var zug: int = Spiel.zufall.state
		Spiel.fistus.sagt(Texte.zufall("fistus.unschuldig"))
		Spiel.zufall.state = zug


# --- Udo --------------------------------------------------------------------

## Im Club ersetzt jedes Gerücht eine Durchsage. Leer heißt: Ihm ist nichts mehr zu Ohren gekommen.
func naechste_durchsage() -> String:
	for k: String in erreicht(Spiel.stand) if _frei else aktiv:
		var abschnitt := "ruf.%s.udo" % k
		if Texte.gibt_es(abschnitt) and not schon(k + ".udo"):
			hake_ab(k + ".udo")
			# Die zweite Zeile zum Thron ist für die Feier danach
			return Texte.alle(abschnitt)[-1]
	return ""


## Auf der Bühne hängt er es an seine Ansage
func ergaenze_ansage(udo: Node) -> void:
	_ergaenzt = udo
	_ergaenzt_rest = 12.0


func _ergaenze(delta: float) -> void:
	if _ergaenzt == null:
		return
	_ergaenzt_rest -= delta
	if not is_instance_valid(_ergaenzt) or _ergaenzt.liegt or _ergaenzt_rest < 0.0:
		_ergaenzt = null
		return
	if Ton.redet(_ergaenzt) or _ergaenzt_rest > 11.0:
		return
	for k: String in ["thron", "feuer"]:
		if k in aktiv and not schon(k + ".udo"):
			hake_ab(k + ".udo")
			_ergaenzt.sagt(Texte.text("ruf.%s.udo" % k))
			break
	_ergaenzt = null


# --- Rächer -----------------------------------------------------------------

static func erledigt(kennung: String) -> bool:
	return kennung in Spiel.stand.dauerhaft.get("ruf_erledigt", [])


## Nur in aller Ruhe: kein Kampf, keine Szene, keine Prüfung, kein Rauswurf, kein Rausch, kein anderer Einzelkampf
func darf_raecher() -> bool:
	var f := Spiel.fistus
	if not ist_ruhig() or is_instance_valid(raecher) or _uhr < Werte.zahl("zonen", "ruf.raecher_fruehestens") or Spiel.koerper.leben < Werte.zahl("zonen", "ruf.raecher_ab_leben"):
		return false
	if zone.rauswurf or not f.ist_frei() or f.krampf_zeit > 0.0 or f.rausch.kotzt() or zone.get("trip") or not Spiel.kampf.buehne_ruht() or not zone.raecher_passt():
		return false
	if zone.zwischen and (zone.zwischen.laeuft() or Zwischenkampf.an and not zone.zwischenkampf_faellig(false).is_empty()):
		return false
	return not _wache_unterwegs()


## Wer an seinem Posten steht, zählt nicht
func _wache_unterwegs() -> bool:
	return get_tree().get_nodes_in_group("figuren").any(func(k: Node) -> bool: return k is Security and not k.liegt and (k.wuetend or k.posten.is_empty() and not k.geht_heim()))


## true: Jetzt ist einer unterwegs. Im freien Spiel fragt der Zufallskampf hier zuerst.
func schicke_raecher() -> bool:
	if not darf_raecher():
		return false
	for k in aktiv:
		if k in RAECHER and not erledigt(k) and not k in Spiel.stand.tot:
			var ort := folgen.auftrittsort(k)
			if ort == Vector3.INF:
				continue
			raecher = Raecher.neuer(k, _frei)
			raecher.position = ort
			if not Spiel.kampf.nimm_buehne(raecher):
				raecher.free()
				raecher = null
				return false
			Spiel.stand.dauerhaft.get_or_add("ruf_erledigt", []).append(k)
			zone.add_child(raecher)
			return true
	return false


## Boss, Prügelei, Szene und Rauswurf gehen vor: Er lässt im selben Bild von ihm ab.
func weiche() -> void:
	if is_instance_valid(raecher) and not raecher.is_queued_for_deletion():
		raecher.zieh_ab()


## Mit seinem Rächer hat er etwas zu klären, das geht weder Wachen noch Zeugen etwas an
func ist_beteiligt(k: Node) -> bool:
	return k is Raecher
