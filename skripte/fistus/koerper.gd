class_name Koerper
extends RefCounted
## Leben, Pegel, Harndrang, Wahnsinn, Wut und Wirkungen von Fistus. Reine Rechenregeln ohne Szene.

signal ruelpst
signal krampft
signal macht_in_die_hose
signal jammert
signal entzug_wechselt(stufe_: int)
signal leben_leer
signal stufe_steigt(stufe_: int)

var stand: Spielstand
var zone := 1
var leben := 100.0
var pegel := 0.0
var drang := 0.0
var wut := 0.0
## Name -> restliche Sekunden: bier, schnaps, cannabis, kokain, absturz
var wirkungen := {}
var entzug := 0
var entzug_zeit := 0.0
## Türprüfung, Trip, Schlussparty: Pegel und Drang stehen still, kein Entzug
var steht_still := false
var nass := 0.0
var trippelt := 0.0

var _kommt := 0.0
var _kommt_tempo := 0.0
var _naechster_ruelpser := 0.0
var _naechster_krampf := 0.0
var _naechster_spruch := 0.0
var _uhr := 0.0
var _letzte_tat := {}


func _init(stand_: Spielstand) -> void:
	stand = stand_


func _f(name_: String) -> float:
	return Werte.zahl("fistus", name_)


## Werte nach Niederlage, „Zone neu starten" und geladenem Spielstand
func neustart() -> void:
	leben = _f("leben.start")
	pegel = _f("pegel.neustart") if stand.dauerhaft.pflichtbier else 0.0
	drang = 0.0
	wut = 0.0
	nass = 0.0
	trippelt = 0.0
	wirkungen.clear()
	_kommt = 0.0
	_beende_entzug()


func schritt(delta: float, im_kampf := false) -> void:
	_uhr += delta
	nass = maxf(nass - delta, 0.0)
	_wirke(delta)
	if _kommt > 0.0:
		var schluck := minf(_kommt, _kommt_tempo * delta)
		_kommt -= schluck
		if _kommt < 0.001:
			_kommt = 0.0
		pegel = minf(pegel + schluck, _f("pegel.hoechstens"))
	if not steht_still:
		pegel = maxf(pegel - _f("pegel.sinkt") * (_f("pegel.sinkt_kampf") if im_kampf else 1.0) * delta, 0.0)
	_entzugsschritt(delta)
	_drangschritt(delta)
	if pegel < 5.0:
		stand.zaehle("nuechtern", delta / 60.0)


func _wirke(delta: float) -> void:
	for w: String in wirkungen.keys():
		wirkungen[w] -= delta
		if wirkungen[w] <= 0.0:
			wirkungen.erase(w)
			if w == "kokain":
				wirkungen["absturz"] = Werte.zahl("substanzen", "wirkung_absturz.dauer")
	if wirkungen.has("bier"):
		_naechster_ruelpser -= delta
		if _naechster_ruelpser <= 0.0:
			_naechster_ruelpser = Werte.spanne("substanzen", "wirkung_bier.ruelpser")
			ruelpst.emit()


func _entzugsschritt(delta: float) -> void:
	var nuechtern: bool = pegel <= 0.0 and _kommt <= 0.0 and stand.dauerhaft.pflichtbier and not steht_still
	if not nuechtern:
		_beende_entzug()
		return
	if entzug == 0:
		entzug = 1
		entzug_zeit = 0.0
		_naechster_spruch = 0.0
		entzug_wechselt.emit(1)
	entzug_zeit += delta
	_naechster_spruch -= delta
	if _naechster_spruch <= 0.0:
		_naechster_spruch = _f("entzug.spruch_alle")
		jammert.emit()
	if entzug == 1 and entzug_zeit >= _f("entzug.stufe_2"):
		entzug = 2
		_naechster_krampf = _f("entzug.krampf_alle")
		entzug_wechselt.emit(2)
	if entzug == 2:
		nimm_schaden(_f("entzug.schaden") * delta, false)
		_naechster_krampf -= delta
		if _naechster_krampf <= 0.0:
			_naechster_krampf = _f("entzug.krampf_alle")
			krampft.emit()


func _beende_entzug() -> void:
	if entzug > 0:
		entzug = 0
		entzug_wechselt.emit(0)
	entzug_zeit = 0.0


func _drangschritt(delta: float) -> void:
	if drang < 100.0:
		trippelt = 0.0
		return
	trippelt += delta
	if trippelt >= _f("drang.trippeln"):
		drang = 0.0
		trippelt = 0.0
		pegel = maxf(pegel - _f("drang.unglueck_pegel"), 0.0)
		nass = _f("drang.nass")
		macht_in_die_hose.emit()


## Name aus substanzen.cfg. pegel_statt ersetzt den Pegel, etwa für einzelne Züge.
func konsumiere(was: String) -> void:
	var art := Werte.wort("substanzen", was + ".art")
	var mehr := Werte.zahl("substanzen", was + ".pegel")
	if mehr > 0.0:
		_kommt += mehr
		_kommt_tempo = _kommt / _f("pegel.steigt_in")
	leben = minf(leben + Werte.zahl("substanzen", was + ".heilt"), _f("leben.start"))
	drang = minf(drang + Werte.zahl("substanzen", was + ".drang"), 100.0)
	var wirkung := Werte.wort("substanzen", was + ".wirkung")
	if wirkung != "keine":
		if wirkung == "bier" and not wirkungen.has("bier"):
			_naechster_ruelpser = Werte.spanne("substanzen", "wirkung_bier.ruelpser")
		if wirkung == "kokain":
			wirkungen.erase("absturz")
		wirkungen[wirkung] = Werte.zahl("substanzen", "wirkung_%s.dauer" % wirkung)
	if was == "pflichtbier":
		var vorher := stufe()
		stand.dauerhaft.pflichtbier = true
		_pruefe_stufe(vorher)
	if art == "alkohol":
		erhoehe_wahnsinn(_f("wahnsinn.alkohol"))
	elif art == "droge":
		erhoehe_wahnsinn(_f("wahnsinn.droge"))
	erhoehe_wut(_f("wut.konsum"))


func hat(wirkung: String) -> bool:
	return wirkungen.has(wirkung)


func _faktor(name_: String) -> float:
	var f := 1.0
	for w: String in wirkungen:
		f *= Werte.zahl_oder("substanzen", "wirkung_%s.%s" % [w, name_], 1.0)
	return f


## Faktor für allen Schaden, den Fistus austeilt
func staerke() -> float:
	var s := _f("pegel.staerke_grund") + minf(pegel, 100.0) / 100.0
	s *= 1.0 + _f("pegel.staerke_stufe") * stufe()
	s *= clampf(_faktor("staerke"), Werte.zahl("substanzen", "grenzen.staerke_von"), Werte.zahl("substanzen", "grenzen.staerke_bis"))
	return s * (_f("entzug.staerke") if entzug > 0 else 1.0)


## Lauf- und Schlagtempo
func tempo() -> float:
	var t := clampf(_faktor("tempo"), Werte.zahl("substanzen", "grenzen.tempo_von"), Werte.zahl("substanzen", "grenzen.tempo_bis"))
	return t * (_f("entzug.tempo") if entzug > 0 else 1.0)


func gegnertempo() -> float:
	return _faktor("gegner")


## Gibt den Schaden zurück, der wirklich ankam. Figuren zählen mit dem Regler für die Schwierigkeit.
func nimm_schaden(menge: float, durch_figur := true) -> float:
	if durch_figur:
		menge *= _f("leben.erlitten") * _faktor("erlitten")
	var vorher := leben
	leben = maxf(leben - menge, 0.0)
	if leben <= 0.0 and vorher > 0.0:
		leben_leer.emit()
	return vorher - leben


## 0 vor dem ersten Bier, danach 1 bis 4
func stufe() -> int:
	if not stand.dauerhaft.pflichtbier:
		return 0
	var s := 1
	for n in [2, 3, 4]:
		if stand.dauerhaft.wahnsinn >= _f("wahnsinn.stufe_%d" % n):
			s = n
	return s


## Zuwachs über der Obergrenze der Zone verfällt, sinken kann er nie.
func erhoehe_wahnsinn(menge: float) -> void:
	var vorher := stufe()
	var alt: float = stand.dauerhaft.wahnsinn
	stand.dauerhaft.wahnsinn = maxf(alt, minf(alt + maxf(menge, 0.0), _f("wahnsinn.grenze_%d" % zone)))
	_pruefe_stufe(vorher)


func mindestens_wahnsinn(wert: float) -> void:
	erhoehe_wahnsinn(wert - stand.dauerhaft.wahnsinn)


func _pruefe_stufe(vorher: int) -> void:
	if stufe() > vorher:
		stufe_steigt.emit(stufe())


## Wahnsinn für eine Schandtat: neu 3, bekannt 1 und je Art höchstens alle 5 s
func merke_tat(art: String) -> void:
	if Schandtaten.ist_art(art) and stand.merke(stand.dauerhaft.arten, art):
		erhoehe_wahnsinn(_f("wahnsinn.neue_tat"))
	elif Schandtaten.ist_art(art) and _uhr - _letzte_tat.get(art, -999.0) >= _f("wahnsinn.alte_tat_pause"):
		erhoehe_wahnsinn(_f("wahnsinn.alte_tat"))
	else:
		return
	_letzte_tat[art] = _uhr


func erhoehe_wut(menge: float) -> void:
	if "raserei" in stand.dauerhaft.angriffe:
		wut = clampf(wut + menge, 0.0, 100.0)


## Strahl verbraucht Drang. Bei vollem Drang kostet das Pinkeln einmal Pegel.
func beginne_pinkeln() -> void:
	if drang >= 100.0:
		pegel = maxf(pegel - _f("drang.unglueck_pegel"), 0.0)
	trippelt = 0.0


func pinkle(delta: float) -> bool:
	drang = maxf(drang - _f("drang.strahl") * delta, 0.0)
	return drang > 0.0
