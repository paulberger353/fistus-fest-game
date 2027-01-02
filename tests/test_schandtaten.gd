extends RefCounted
## L-PUNKT-01: Jede Zeile aus Lastenheft A.16 blendet bei ihrer Tat genau diesen Text und Grundwert ein.

var lauf: SceneTree

const A16 := {
	"konter": ["Terminabsage", 75],
	"abgang": ["Fachgerechte Unterbringung", 200],
	"abgang_neu": ["Neu: Fachgerechte Unterbringung", 350],
	"klauen": ["Eigentumsumverteilung", 50],
	"klauen_heimlich": ["Diskrete Eigentumsumverteilung", 100],
	"reissen": ["Fahrlässige Getränkeübernahme", 100],
	"reste": ["Resteverwertung", 75],
	"schnorren": ["Bettelei ohne Gewerbeschein", 50],
	"zustecken": ["Falsche Zustellung", 75],
	"lied": ["Ruhestörung", 50],
	"beleidigen": ["Unsachliche Kritik", 50],
	"anmachen": ["Erfolgloser Annäherungsversuch", 75],
	"pinkeln": ["Öffentliches Urinieren", 100],
	"anpinkeln": ["Unerbetene Bewässerung Dritter", 200],
	"hose": ["Selbstversorgung", 300],
	"klo": ["Bestimmungsgemäßer Gebrauch", 0],
	"kotzen": ["Rückgabe ohne Pfand", 150],
	"ko": ["Körperverletzung mit Anlauf", 150],
	"tot_flasche": ["Unsachgemäße Altglasentsorgung", 300],
	"tot_messer": ["Unsachgemäßer Gebrauch von Besteck", 300],
	"rasensprenger": ["Gartenbewässerung", 1000],
	"luftballon": ["Unangemeldeter Flugbetrieb", 1000],
	"auslacher": ["Späte Genugtuung", 200],
	"ausziehen": ["Entwendung eines Beinkleids", 250],
	"zerstoeren": ["Sachbeschädigung", 100],
	"buffet": ["Verstoß gegen die Lebensmittelhygiene", 300],
	"dixi": ["Verlegung einer Sanitäreinheit", 200],
	"handy": ["Störung des Sendebetriebs", 200],
	"schlange": ["Förderung des Kontaktsports", 300],
	"feuer": ["Unangemeldetes Lagerfeuer", 250],
	"bierpong": ["Sportliche Höchstleistung", 300],
	"mischung": ["Eigenmächtige Laborarbeit", 300],
	"blackout": ["Unentschuldigtes Fehlen", 200],
	"wunsch": ["Weisung des Vorgesetzten ausgeführt", 500],
	"boss": ["Platzverweis erteilt", 1000],
	"maurice": ["Maurice erwischt", 250],
	"maurice_liegt": ["Maurice liegt", 750],
	"torte": ["Mord an einem Kuchen", 150],
	"thron": ["Thronbesteigung ohne Genehmigung", 100],
	"kunde_vier": ["Kundenpflege", 60],
	"ei_schild": ["Sachbeschädigung mit Apostroph", 500],
	"ei_stille": ["Stilles Nichtstun", 300],
	"ei_punktlandung": ["Punktlandung", 500],
	"konfetti": ["Zugabe vorgezogen", 100],
	"peruecken": ["Zwölf Perücken entehrt", 60],
	"hydrant": ["Eröffnung eines Freibads", 100],
	"popcorn": ["Verpuffung mit Butter", 100],
	"windmaschine": ["Sturmwarnung ignoriert", 100],
	"schaumkanone": ["Schaumparty ohne Antrag", 100],
	"kater": ["Kater gestreichelt", 50],
	"hochstapelei": ["Führen einer fremden Frisur", 200],
	"durchsage": ["Amtsanmaßung am Mikrofon", 150],
}


func test_a16() -> void:
	var z := await Zonenlauf.neu(lauf, 2)
	lauf.pruefe(Schandtaten.LISTE.size() == A16.size(), "Gleich viele Zeilen: %d" % A16.size())
	for art: String in A16:
		z.anzeige._taten.clear()
		# Ohne Kombi, sonst steht das Vielfache da
		Spiel.wertung.kombi_rest = 0.0
		Spiel.wertung.multiplikator = 1
		Spiel.wertung._hintereinander = 0
		Ereignisse.schandtat.emit(art, Spiel.fistus.global_position, null)
		var text: String = z.anzeige._taten[-1].text if not z.anzeige._taten.is_empty() else ""
		var soll: String = A16[art][0] + ("  +%d" % A16[art][1] if A16[art][1] > 0 else "")
		lauf.pruefe(text == soll, "%s: „%s\", soll „%s\"" % [art, text, soll])
		lauf.pruefe(int(Werte.zahl("punkte", "punkte." + art)) == A16[art][1], "%s: Grundwert %d" % [art, A16[art][1]])
	await Zonenlauf.weg(z, lauf)


## Und jede Tat kommt im Spiel auch vor: Irgendwo im Code wird sie gemeldet.
func test_jede_tat_kommt_vor() -> void:
	var alles := ""
	for d: String in load("res://tests/test_werte.gd").skripte("res://skripte"):
		if not d.ends_with("schandtaten.gd"):
			alles += FileAccess.get_file_as_string(d)
	for art: String in A16:
		lauf.pruefe("\"%s\"" % art in alles, "%s wird gemeldet" % art)
