class_name Ausloeser
## Löst für Bilder und Tests sofort aus, was sonst der Zufall bringt. Angaben im Pflichtenheft, Kapitel 2.

## Alles nach dem Sieg über Udo, jeweils ab dort bis zum Schluss
const ENDE := ["schnitt", "auflegen", "party", "schlussgag", "abrechnung", "aufwachen", "match"]
const MISCHUNGEN := ["rakete", "ruelpsbombe", "stammtisch", "wackelkontakt"]


## Ganze Filme und die Zone, in der sie sonst laufen. Niederlagen heißen nach dem, was gezeigt wird
const FILME := {"eroeffnung": 1, "containerwurf": 1, "aufrappeln": 1, "messer": 2, "niederlage_container": 1, "klotaufe": 2, "niederlage_kiste": 3, "niederlage_menge": 4}


## Zone, in der eine Szene von Fistus spielt, 0 für unbekannte Namen
static func zone_fuer(szene: String) -> int:
	if szene in ["kotzen", "filmriss", "maria"]:
		return 1
	if FILME.has(szene):
		return FILME[szene]
	if szene in ENDE:
		return 4
	for z: int in Aufwachort.ORTE:
		if szene.trim_prefix("filmriss_") in Aufwachort.ORTE[z]:
			return z
	return 0


static func starte_szene(szene: String) -> void:
	Spiel.fistus.gehalten = false
	if szene == "kotzen":
		Spiel.fistus.rausch.beginne_kotzen(false)
	elif szene == "maria":
		Mariafahrt.new().starte(Spiel.zone)
	elif szene == "eroeffnung":
		Eroeffnung.new().starte(Spiel.get_tree().root)
	elif szene == "containerwurf":
		Containerwurf.new().starte(Spiel.zone)
	elif szene == "aufrappeln":
		Spiel.zone.setze_an_container()
		Aufrappeln.new().starte(Spiel.zone)
	elif szene == "messer":
		Messerszene.new().starte(Spiel.zone)
	elif FILME.has(szene):
		Niederlage.new().starte(Spiel.get_tree().root)
	elif szene in ENDE:
		Spiel.zone.springe_zu(szene)
	elif szene.begins_with("filmriss"):
		var f := Filmriss.new()
		f.ort = szene.trim_prefix("filmriss").trim_prefix("_")
		f.starte(Spiel.zone)


## substanzen: Namen der Wirkungen mit Komma, eine Pille auch als pille:mond
static func gib(substanzen: String) -> void:
	for s in substanzen.split(",", false):
		Spiel.koerper.wirke(s.get_slice(":", 0))
		if ":" in s:
			Spiel.koerper.pille = s.get_slice(":", 1)


static func loese_aus(name_: String) -> bool:
	if name_ in MISCHUNGEN:
		Spiel.koerper.mischt.emit(name_)
		return true
	if name_ == "krawatte":
		Spiel.kampf.ruhe = 99.0
		Ereignisse.krawatte.emit(Texte.zufall("krawatte.lob_%d" % clampi(Spiel.koerper.stufe(), 1, 4)), 60.0)
		return true
	if name_ in ["stufen", "fundstuecke"]:
		_reihe(name_ == "stufen")
		return true
	if name_ in Trugbilder.NAMEN:
		var t: Trugbilder = Spiel.fistus.get_tree().get_first_node_in_group("trugbilder")
		t.von_selbst = false
		var e := t.loese_aus(name_, Aufruf.wert("art"))
		if e == null:
			printerr("Hier geht das nicht: " + name_)
		return true
	return false


## Fistus mehrmals nebeneinander: die vier Stufen oder die fünf Fundstücke
static func _reihe(stufen: bool) -> void:
	var f := Spiel.fistus
	for i in 4 if stufen else 5:
		var p := Figur.spielfigur("fistus")
		Spiel.zone.add_child(p)
		p.global_position = f.global_position + f.vorn() * 2.5 + f.global_basis.x * (i - (1.5 if stufen else 2.0)) * (0.95 if stufen else 0.85)
		p.rotation.y = f.rotation.y + PI
		Aussehen.wende_an(p, i + 1 if stufen else 2, [] if stufen else [Aussehen.FUNDSTUECKE[i]])
		p.halte_oben("")
		p.laufe(0.0)
