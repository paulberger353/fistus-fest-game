class_name Ende
extends Object
## Der Weg vom „Weitermachen" bis zurück ins freie Spiel: Schlussgag, Blackout, Partyfotos, Urkunde, Bon, Abspann, Aufwachen.
## Vor jedem Abschnitt wird gespeichert. Wer mittendrin aufhört, macht genau dort weiter (merker.fest).


## Aus jeder Zone. Punkte und Zahlen stehen ab hier fest, so kommen sie in Urkunde und Bon.
static func mach_weiter(zone: Zone) -> void:
	if Spiel.szene != null or Spiel.laedt:
		return
	var s := Spiel.stand
	s.merker.abschluss = {"punkte": s.punkte, "statistik": s.statistik.duplicate(), "schwerpunkte": s.schwerpunkte.duplicate()}
	Spiel.merke_frei()
	s.merker.frei.erase("ort")
	s.merker.fest = "abspann"
	# Der Rest spielt im Club, auch wenn er die Taste auf der Straße gedrückt hat
	s.zone = 4
	Spiel.koerper.zone = 4
	Spiel.speichere()
	await Schlussgag.new().starte(zone)
	if noch_da(zone):
		await abrechnung(zone)


static func abrechnung(zone: Zone) -> void:
	if Spiel.szene != null:
		return
	await Endabrechnung.new().starte(zone)
	if not noch_da(zone):
		return
	var s := Spiel.stand
	s.zone = 4
	Spiel.koerper.zone = 4
	s.merker.fest = "danach"
	s.merker.tuer = "aufwachen"
	s.merker.frei.erase("ort")
	Spiel.speichere()
	Spiel.lade_szene("zone4", "schwarz")


## Für Bilder und Tests: gleich an die Chill-Ecke
static func springe_ins_aufwachen(zone: Zone) -> void:
	zone.springe_zu("danach")
	await wache_auf(zone)


static func wache_auf(zone: Zone) -> void:
	if not noch_da(zone) or Spiel.szene != null:
		return
	await Aufwachen.new().starte(zone)
	if noch_da(zone):
		Spiel.merke_frei()
		Spiel.speichere()


## Ist er noch da, wo die Szene begann? Nach Aufgeben oder Laden geht es hier nicht weiter.
static func noch_da(zone: Variant) -> bool:
	return is_instance_valid(zone) and zone.is_inside_tree() and not zone.is_queued_for_deletion() and Spiel.zone == zone and not Spiel.laedt


## Fistus für alle Bilder des Endes, so angezogen, wie er gerade aussieht. Nur hier steht, welche Figur ihn spielt.
static func figur() -> Figur:
	var f := Figur.spielfigur("fistus")
	Flecken.bereite(f)
	f.process_mode = Node.PROCESS_MODE_ALWAYS
	f.ready.connect(func() -> void:
		Aussehen.wende_an(f)
		Aussehen.joint(f, true)
		Aussehen.haenge_an_kopf(f, "partyhut"), CONNECT_ONE_SHOT)
	return f
