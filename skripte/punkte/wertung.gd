class_name Wertung
extends RefCounted
## Rechnet Schandtaten in Punkte, Wahnsinn und Statistik um, samt Kombi.

var koerper: Koerper
var stand: Spielstand
## Kombi: Faktor 1 bis 5 und Sekunden, die sie noch hält
var multiplikator := 1
var kombi_rest := 0.0
## Was die letzte Tat wirklich brachte, für die Einblendung
var letzte_punkte := 0

## Auf der Schlussparty zählt nichts mehr
var ruht := false
## Anteil, den der nächste Zuschlag noch bringt. Abgang senkt ihn, wenn derselbe Ort dauernd drankommt.
var abwertung := 1.0

var _letzte_art := ""
var _hintereinander := 0


func _init(stand_: Spielstand, koerper_: Koerper) -> void:
	stand = stand_
	koerper = koerper_


static func punkte(art: String) -> int:
	return int(Werte.zahl("punkte", "punkte." + art))


func schritt(delta: float) -> void:
	kombi_rest = maxf(kombi_rest - delta, 0.0)
	if kombi_rest <= 0.0:
		multiplikator = 1


## Grundwert mal Kombi mal Abwertung für gleiche Taten. Zuschläge zählen einfach und ändern nichts.
func _mit_kombi(art: String) -> int:
	if not Schandtaten.ist_art(art):
		var ganz := punkte(art) * abwertung
		abwertung = 1.0
		return int(ganz)
	if art != _letzte_art:
		if kombi_rest > 0.0:
			multiplikator = mini(multiplikator + 1, int(Werte.zahl("punkte", "kombi.hoechstens")))
		_letzte_art = art
		_hintereinander = 0
	_hintereinander += 1
	kombi_rest = Werte.zahl("punkte", "kombi.zeit")
	var anteil := Werte.zahl("punkte", "kombi.gleiche_%d" % mini(_hintereinander, 5)) if _hintereinander > 2 else 1.0
	return int(snappedf(punkte(art) * multiplikator * anteil, Werte.zahl("punkte", "kombi.runden")))


func schandtat(art: String) -> int:
	if not Schandtaten.LISTE.has(art):
		push_error("Unbekannte Schandtat: " + art)
		return 0
	if ruht:
		letzte_punkte = 0
		return 0
	var mehr := _mit_kombi(art)
	letzte_punkte = mehr
	stand.punkte += mehr
	var s := Schandtaten.schwerpunkt(art)
	if not s.is_empty():
		stand.schwerpunkte[s] = int(stand.schwerpunkte.get(s, 0)) + 1
	if Schandtaten.ist_art(art):
		koerper.merke_tat(art)
		if koerper.zone == 2:
			stand.merke(stand.dauerhaft.club_arten, art)
	match art:
		"anpinkeln":
			stand.zaehle("bepinkelt")
		"feuer":
			stand.zaehle("braende")
		"ausziehen":
			stand.zaehle("klamotten")
		"boss":
			koerper.erhoehe_wahnsinn(Werte.zahl("fistus", "wahnsinn.boss"))
	return mehr


## K. o. oder Tod durch Fistus, zusätzlich zur Schandtat
func opfer(tot: bool) -> void:
	if ruht:
		return
	stand.zaehle("tot" if tot else "ko")
	koerper.erhoehe_wahnsinn(Werte.zahl("fistus", "wahnsinn.tot" if tot else "wahnsinn.ko"))


func konsum(was: String) -> void:
	if ruht:
		return
	match was:
		"bier", "pflichtbier", "zapfhahn", "radler", "hugo", "alkoholfrei":
			stand.zaehle("liter", 0.33)
		"reste":
			stand.zaehle("liter", 0.2)
		"bierpong":
			stand.zaehle("liter", 1.2)
		"schnaps", "gin", "hanfschnaps":
			stand.zaehle("schnaps")
		_:
			if Werte.wort("substanzen", was + ".art") == "droge":
				stand.zaehle("drogen")


## Rang nach Punkten, 1 bis 5
static func rang(punkte_: int) -> int:
	var r := 1
	for i in range(2, 6):
		if punkte_ >= int(Werte.zahl("punkte", "rang.ab_%d" % i)):
			r = i
	return r


static func schwerpunkt(zahlen: Dictionary) -> String:
	var bester := "keiner"
	var hoechster := 0.5
	for s: String in zahlen:
		var anteil := float(zahlen[s]) / Werte.zahl("punkte", "typisch." + s)
		if anteil > hoechster:
			hoechster = anteil
			bester = s
	return bester
