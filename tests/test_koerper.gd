extends RefCounted
## Körperwerte von Fistus als reine Rechenregeln, Kapitel 8 und 9.

var lauf: SceneTree


func _neu(pegel := 0.0, bier := true, wahnsinn := 0.0) -> Koerper:
	var s := Spielstand.new()
	s.dauerhaft.pflichtbier = bier
	s.dauerhaft.wahnsinn = wahnsinn
	var k := Koerper.new(s)
	k.pegel = pegel
	return k


func _laufe(k: Koerper, sekunden: float, kampf := false) -> void:
	for i in roundi(sekunden * 60.0):
		k.schritt(1.0 / 60.0, kampf)


func _bis_null(k: Koerper, kampf: bool) -> float:
	var t := 0.0
	while k.pegel > 0.0 and t < 999.0:
		k.schritt(1.0 / 60.0, kampf)
		t += 1.0 / 60.0
	return t


## L-WERT-01, L-SUBST-01
func test_pegel_je_sache() -> void:
	for paar: Array in [["bier", 12], ["radler", 6], ["alkoholfrei", 0], ["schnaps", 25], ["joint", 8], ["bong", 8], ["kokain", 8], ["pilz", 8], ["pille", 8],
			["hanfschnaps", 30], ["reste", 8], ["bierpong", 40]]:
		var k := _neu(20.0)
		k.steht_still = true
		k.konsumiere(paar[0])
		_laufe(k, 1.6)
		lauf.pruefe(absf(k.pegel - 20.0 - paar[1]) < 0.1, "%s hebt den Pegel um %d: %.2f" % [paar[0], paar[1], k.pegel - 20.0])


## L-WERT-01: Tabelle in Kapitel 8
func test_staerke() -> void:
	var tabelle := {0.0: [0.55, 0.60, 0.65, 0.70], 50.0: [1.10, 1.20, 1.30, 1.40], 100.0: [1.65, 1.80, 1.95, 2.10]}
	for p: float in tabelle:
		for s in 4:
			var k := _neu(p, true, [0.0, 20.0, 55.0, 85.0][s])
			lauf.pruefe(absf(k.staerke() - tabelle[p][s]) < 0.001, "Stärke bei %d %% in Stufe %d: %.2f" % [p, s + 1, k.staerke()])


## L-KAMPF-01
func test_faust() -> void:
	var grund := Werte.zahl("kampf", "leicht.schaden")
	lauf.pruefe(absf(grund * _neu(0.0, false).staerke() - 4.0) < 0.05, "Vor dem ersten Bier 4,0")
	var k := _neu(0.0)
	k.schritt(0.01)
	lauf.pruefe(k.entzug == 1 and absf(grund * k.staerke() - 3.1) < 0.05, "Im Entzug 3,1")
	lauf.pruefe(absf(grund * _neu(100.0, true, 85.0).staerke() - 16.8) < 0.05, "Bei 100 % in Stufe 4 16,8")


## L-WERT-02, L-WERT-03
func test_wahnsinn_sinkt_nie() -> void:
	var k := _neu(0.0, false)
	k.zone = 4
	lauf.pruefe(k.stufe() == 0, "Vor dem ersten Bier keine Stufe")
	var stufen := []
	k.stufe_steigt.connect(func(s: int) -> void: stufen.append(s))
	k.konsumiere("pflichtbier")
	lauf.pruefe(k.stufe() == 1, "Stufe 1 beim ersten Bier")
	var vorher: float = k.stand.dauerhaft.wahnsinn
	for w: float in [19.9, 20.0, 54.9, 55.0, 84.9, 85.0]:
		k.mindestens_wahnsinn(w)
		lauf.pruefe(k.stufe() == 1 + int(w >= 20.0) + int(w >= 55.0) + int(w >= 85.0), "Stufe bei %.1f ist %d" % [w, k.stufe()])
	lauf.pruefe(stufen == [1, 2, 3, 4], "Jede Stufe wird einmal gemeldet: %s" % [stufen])
	vorher = k.stand.dauerhaft.wahnsinn
	k.erhoehe_wahnsinn(-50.0)
	k.mindestens_wahnsinn(3.0)
	k.nimm_schaden(20.0)
	k.konsumiere("pizza")
	k.neustart()
	_laufe(k, 600.0)
	lauf.pruefe(k.stand.dauerhaft.wahnsinn == vorher, "Nichts senkt ihn, auch zehn Minuten Herumstehen nicht")
	k.zone = 1
	k.erhoehe_wahnsinn(5.0)
	lauf.pruefe(k.stand.dauerhaft.wahnsinn >= vorher, "Eine niedrigere Obergrenze zieht nichts ab")


## L-ZONE-10
func test_obergrenze_je_zone() -> void:
	for z in 4:
		var k := _neu(50.0)
		k.zone = z + 1
		var w := Wertung.new(k.stand, k)
		for i in 200:
			for art: String in Schandtaten.LISTE:
				w.schandtat(art)
			_laufe(k, 0.1)
		lauf.pruefe(k.stand.dauerhaft.wahnsinn == [35.0, 80.0, 100.0, 100.0][z], "Obergrenze in Zone %d: %.0f" % [z + 1, k.stand.dauerhaft.wahnsinn])


## L-WERT-04
func test_leben_und_pegel_getrennt() -> void:
	var k := _neu(90.0)
	k.steht_still = true
	k.nimm_schaden(40.0, false)
	lauf.pruefe(k.leben == 60.0 and k.pegel == 90.0, "Schaden lässt den Pegel in Ruhe")
	_laufe(k, 300.0)
	lauf.pruefe(k.leben == 60.0, "In fünf Minuten kommt nichts zurück")


## L-WERT-05
func test_heilen() -> void:
	var heilt := {"bier": 8.0, "radler": 8.0, "hugo": 8.0, "zapfhahn": 8.0, "bierpong": 8.0, "pflichtbier": 8.0, "pommes": 10.0, "bratwurst": 12.0, "pizza": 14.0, "doener": 18.0, "shake": 20.0,
		"sockengurke": 12.0, "keule": 15.0, "trittburger": 16.0, "fischbroetchen": 16.0, "mettigel": 18.0, "kippentorte": 20.0}
	for s: String in ["bier", "radler", "alkoholfrei", "hugo", "zapfhahn", "pflichtbier", "schnaps", "gin", "hanfschnaps", "reste", "bierpong",
			"joint", "bong", "kokain", "pilz", "pille", "pommes", "bratwurst", "pizza", "doener", "shake"] + Gerichte.ARTEN:
		var k := _neu(50.0)
		k.leben = 50.0
		k.konsumiere(s)
		lauf.pruefe(k.leben == 50.0 + heilt.get(s, 0.0), "%s heilt %.0f" % [s, k.leben - 50.0])


## L-WERT-06
func test_pegel_sinkt() -> void:
	lauf.pruefe(absf(_bis_null(_neu(95.0), false) - 200.0) < 5.0, "Von 95 auf 0 in 200 s")
	lauf.pruefe(absf(_bis_null(_neu(95.0), true) - 133.0) < 5.0, "Im Kampf in 133 s")
	var k := _neu(50.0)
	k.drang = 100.0
	k.beginne_pinkeln()
	lauf.pruefe(k.pegel == 42.0, "Pinkeln bei vollem Drang kostet 8")
	k.drang = 60.0
	k.beginne_pinkeln()
	lauf.pruefe(k.pegel == 42.0, "Sonst kostet es nichts")


## L-WERT-07
func test_entzug() -> void:
	var k := _neu(0.0)
	k.schritt(1.0 / 60.0)
	lauf.pruefe(k.entzug == 1, "Stufe 1 sofort")
	_laufe(k, 19.8)
	lauf.pruefe(k.entzug == 1 and k.leben == 100.0, "Bis 20 s bleibt es dabei")
	_laufe(k, 0.4)
	lauf.pruefe(k.entzug == 2, "Stufe 2 nach 20 s")
	var t := 0.0
	while k.leben > 0.0 and t < 100.0:
		k.schritt(1.0 / 60.0)
		t += 1.0 / 60.0
	lauf.pruefe(t <= 50.1, "Niederlage nach höchstens 50 s: %.1f" % t)
	for s: String in ["bier", "schnaps", "reste", "joint", "kokain", "pilz", "pille"]:
		k = _neu(0.0)
		_laufe(k, 21.0)
		k.konsumiere(s)
		k.schritt(1.0 / 60.0)
		lauf.pruefe(k.entzug == 0, "%s beendet ihn" % s)
	for s: String in ["pizza", "shake", "alkoholfrei"]:
		k = _neu(0.0)
		_laufe(k, 21.0)
		k.konsumiere(s)
		k.schritt(1.0 / 60.0)
		lauf.pruefe(k.entzug == 2, "%s beendet ihn nicht" % s)


## L-START-02: vor dem Pflicht-Bier gibt es keinen Entzug
func test_kein_entzug_vor_dem_bier() -> void:
	var k := _neu(0.0, false)
	_laufe(k, 60.0)
	lauf.pruefe(k.entzug == 0 and k.leben == 100.0, "Auch nach 60 s Warten nicht")
	k.konsumiere("pflichtbier")
	k.steht_still = true
	_laufe(k, 2.0)
	lauf.pruefe(absf(k.pegel - 40.0) < 0.5, "Danach steht der Pegel bei 40: %.1f" % k.pegel)


func test_hose() -> void:
	var k := _neu(60.0)
	k.drang = 100.0
	var pech := []
	k.macht_in_die_hose.connect(func() -> void: pech.append(1))
	_laufe(k, 29.0)
	lauf.pruefe(pech.is_empty(), "29 s hält er aus")
	_laufe(k, 1.5)
	lauf.pruefe(pech.size() == 1 and k.drang == 0.0 and k.nass > 80.0, "Danach ist die Hose nass")


func test_wirkungen() -> void:
	var k := _neu(50.0)
	k.konsumiere("schnaps")
	k.konsumiere("kokain")
	lauf.pruefe(is_equal_approx(k.tempo(), 1.6), "Kokain macht schnell")
	k.konsumiere("joint")
	lauf.pruefe(is_equal_approx(k.tempo(), 1.2) and is_equal_approx(k.gegnertempo(), 0.7), "Faktoren werden malgenommen")
	_laufe(k, 15.1)
	lauf.pruefe(k.hat("absturz") and not k.hat("kokain"), "Nach Kokain kommt der Absturz")
	_laufe(k, 30.0)
	lauf.pruefe(k.wirkungen.is_empty() or not k.hat("absturz"), "Alles vergeht")
	k = _neu(50.0)
	lauf.pruefe(is_equal_approx(k.nimm_schaden(10.0), 5.0), "Figuren treffen halb so stark")


## L-KAMPF-13: Wut erst mit gelernter Raserei
func test_wut() -> void:
	var k := _neu(50.0)
	k.erhoehe_wut(50.0)
	lauf.pruefe(k.wut == 0.0, "Ohne Raserei keine Wut")
	k.stand.dauerhaft.angriffe.append("raserei")
	k.erhoehe_wut(50.0)
	k.konsumiere("bier")
	lauf.pruefe(k.wut == 55.0, "Konsum bringt 5")


## L-KAMPF-02, L-KAMPF-04
func test_freischaltungen() -> void:
	for zone in range(1, 5):
		for stufe in range(0, 5):
			for arten: int in [0, 2, 3]:
				var s := Spielstand.new()
				s.dauerhaft.pflichtbier = stufe > 0
				s.dauerhaft.arten = ["klauen", "ko", "reste"].slice(0, arten)
				var gelernt := []
				while true:
					var n := Freischaltung.naechster(s, zone, stufe)
					if n.is_empty():
						break
					gelernt.append(n)
					s.dauerhaft.angriffe.append(n)
				var soll := []
				if stufe > 0 and arten == 3:
					soll.append("flasche")
				if zone >= 2 and stufe >= 2:
					soll.append("kopfnuss")
				if zone >= 3 and stufe >= 3:
					soll.append("packen")
				if zone >= 4 and stufe >= 4:
					soll.append("raserei")
				if gelernt != soll:
					lauf.pruefe(false, "Zone %d, Stufe %d, %d Arten: %s statt %s" % [zone, stufe, arten, gelernt, soll])
	lauf.pruefe(true, "Alle Kombinationen aus Zone, Stufe und Arten durchgespielt")


func test_rang_und_schwerpunkt() -> void:
	var raenge := []
	for p: int in [0, 9999, 10000, 25000, 50000, 100000]:
		raenge.append(Wertung.rang(p))
	lauf.pruefe(raenge == [1, 1, 2, 3, 4, 5], "Ränge: %s" % [raenge])
	lauf.pruefe(Wertung.schwerpunkt({}) == "keiner" and Wertung.schwerpunkt({"zuhauen": 20, "wildpinkeln": 4}) == "wildpinkeln", "Schwerpunkt nach Anteil")
