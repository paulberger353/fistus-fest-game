class_name Wertung
extends RefCounted
## Rechnet Schandtaten in Punkte, Wahnsinn und Statistik um. Noch ohne Kombi.

var koerper: Koerper
var stand: Spielstand


func _init(stand_: Spielstand, koerper_: Koerper) -> void:
	stand = stand_
	koerper = koerper_


static func punkte(art: String) -> int:
	return int(Werte.zahl("punkte", "punkte." + art))


func schandtat(art: String) -> int:
	if not Schandtaten.LISTE.has(art):
		push_error("Unbekannte Schandtat: " + art)
		return 0
	var mehr := punkte(art)
	stand.punkte += mehr
	var s := Schandtaten.schwerpunkt(art)
	if not s.is_empty():
		stand.schwerpunkte[s] = int(stand.schwerpunkte.get(s, 0)) + 1
	if Schandtaten.ist_art(art):
		koerper.merke_tat(art)
		if koerper.zone == 2:
			stand.merke(stand.club_arten, art)
	match art:
		"anpinkeln":
			stand.zaehle("bepinkelt")
		"boss":
			koerper.erhoehe_wahnsinn(Werte.zahl("fistus", "wahnsinn.boss"))
	return mehr


## K. o. oder Tod durch Fistus, zusätzlich zur Schandtat
func opfer(tot: bool) -> void:
	stand.zaehle("tot" if tot else "ko")
	koerper.erhoehe_wahnsinn(Werte.zahl("fistus", "wahnsinn.tot" if tot else "wahnsinn.ko"))


func konsum(was: String) -> void:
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
