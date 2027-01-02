class_name Aerger
extends Node
## Wie sauer die Security im Club ist, 0 bis 100, und wer deshalb hinter Fistus her ist. Pflichtenheft, Kapitel 12.

const HARMLOS := ["schnorren", "anmachen", "lied", "reste", "bierpong"]

var zone: Zone
var stand := 0.0
## Die Gruppe, die gerade unterwegs ist
var trupp: Array[Security] = []

var _groesse := 0
var _ruhe := 0.0
var _schnell := false
## Sekunden, bis nach einer umgehauenen Gruppe wieder jemand kommt
var _atempause := 0.0


func _physics_process(delta: float) -> void:
	if steht_still():
		if stand > 0.0 or not trupp.is_empty():
			stand = 0.0
			loese_auf()
		return
	_atempause = maxf(_atempause - delta, 0.0)
	_pruefe_trupp()
	_ruhe += delta
	if _schnell:
		stand -= Werte.zahl("figuren", "aerger.sinkt_schnell") * delta
	elif _ruhe > Werte.zahl("figuren", "aerger.ruhe"):
		stand -= Werte.zahl("figuren", "aerger.sinkt") * delta
	if stand <= 0.0:
		stand = 0.0
		if not trupp.is_empty() and zone.rauswurf == null:
			loese_auf()


## In der großen Prügelei und gegen Albrecht
func steht_still() -> bool:
	return not zone.gegner_name().is_empty()


## Ein Gast oder die Security hat zugesehen
func tat(art: String) -> void:
	erhoehe(Werte.zahl("figuren", "aerger.feuer" if art == "feuer" else "aerger.harmlos" if art in HARMLOS else "aerger.tat"))


func erhoehe(um: float) -> void:
	_pruefe_umgehauen()
	if steht_still() or _atempause > 0.0:
		return
	stand = minf(stand + um, Werte.zahl("figuren", "aerger.hoechstens"))
	_ruhe = 0.0
	_schnell = false
	_rufe()


func mindestens(wert: float) -> void:
	erhoehe(maxf(wert - stand, 0.0))


## Eine neue Gruppe oder Verstärkung, wenn der Stand die nächste Schwelle erreicht hat
func _rufe() -> void:
	var viele := 0
	for p: Array in [["einer", 1], ["zwei", 2], ["vier", 4]]:
		if stand >= Werte.zahl("figuren", "aerger." + p[0]):
			viele = p[1]
	_raeume_auf()
	if trupp.is_empty():
		_groesse = 0
	if viele <= _groesse:
		return
	_groesse = viele
	while trupp.size() < viele:
		trupp.append(_hole())
	_verteile()


func _verteile() -> void:
	for s in trupp:
		if not s.traegt:
			s.uebernimm({1: "meckern", 2: "rauswurf", 4: "knueppel"}[_groesse])


## Der Nächste, der frei herumsteht, sonst kommt einer durch den Eingang
func _hole() -> Security:
	var bester: Security = null
	for s: Variant in zone.wachen:
		if is_instance_valid(s) and not s.liegt and not s in trupp and not s.posten.is_empty() and (bester == null or s.abstand(Spiel.fistus) < bester.abstand(Spiel.fistus)):
			bester = s
	if bester == null:
		bester = zone.neue_wache({}, zone.ausgang + Vector3((trupp.size() % 2) - 0.5, 0, (trupp.size() / 2) * -0.9))
	if not bester.aufgegeben.is_connected(_abgehaengt):
		bester.aufgegeben.connect(_abgehaengt.bind(bester))
		bester.fertig_gemeckert.connect(func() -> void: _groesse = 0)
		bester.gegriffen.connect(_beginne_rauswurf.bind(bester))
	return bester


func _raeume_auf() -> void:
	trupp = trupp.filter(func(s: Variant) -> bool: return is_instance_valid(s) and not s.liegt and not s.auftrag.is_empty())


## Liegt der Letzte der Gruppe, ist erst einmal Ruhe. Sonst riefe schon sein K. o. die nächste.
func _pruefe_umgehauen() -> void:
	var lag := trupp.any(func(s: Variant) -> bool: return is_instance_valid(s) and s.liegt)
	_raeume_auf()
	if lag and trupp.is_empty():
		_schnell = true
		_atempause = Werte.zahl("figuren", "aerger.atempause")


func _pruefe_trupp() -> void:
	_pruefe_umgehauen()
	if trupp.is_empty():
		return
	# Einer allein trägt nicht, er schlägt nur zu
	var zu_zweit := trupp.filter(func(s: Security) -> bool: return s.auftrag == "rauswurf" and s.kann_handeln()).size() >= 2
	for s in trupp:
		s.greift_zu = zu_zweit and zone.rauswurf == null


func _abgehaengt(wer: Security) -> void:
	if wer.auftrag.is_empty() or steht_still():
		return
	wer.uebernimm("")
	_raeume_auf()
	if trupp.is_empty():
		wer.sagt(Texte.zufall("security.abgehaengt"))
		_schnell = true


## Alle gehen zurück auf ihren Posten oder nach Hause.
func loese_auf() -> void:
	for s: Variant in trupp:
		if is_instance_valid(s):
			s.uebernimm("")
	trupp.clear()
	_groesse = 0


# --- Rauswurf -------------------------------------------------------------

func _beginne_rauswurf(wer: Security) -> void:
	var zweiter: Security = null
	for s in trupp:
		if s != wer and s.auftrag == "rauswurf" and s.kann_handeln() and (zweiter == null or s.abstand(wer) < zweiter.abstand(wer)):
			zweiter = s
	if zone.rauswurf != null or zweiter == null:
		return
	var r := Rauswurf.new()
	r.traeger = [wer, zweiter]
	r.ziel = Abgangsort.freie_kabine(get_tree(), zone.klo_ziel())
	r.vorbei.connect(func(im_klo: bool) -> void:
		zone.rauswurf = null
		if im_klo:
			stand = 0.0
			loese_auf()
		elif _groesse == 4:
			_verteile())
	zone.rauswurf = r
	zone.add_child(r)
