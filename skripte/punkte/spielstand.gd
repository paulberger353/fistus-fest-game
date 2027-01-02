class_name Spielstand
extends RefCounted
## Alles, was gespeichert wird. Der Abschnitt „dauerhaft" überlebt Niederlagen und „Zone neu starten".

const VERSION := 1

var zone := 1
var punkte := 0
## Zahlen für die Endabrechnung, etwa liter, schnaps, drogen, bepinkelt, ko, tot, nuechtern, spielzeit
var statistik := {}
## Anzahl der Taten je Schwerpunkt
var schwerpunkte := {}
var wuensche := {"erfuellt": [], "vorgemerkt": [], "nach_lied_gefragt": 0}
var kleidung := []
var flecken := {"blut": 0.0, "bier": 0.0, "kotze": 0.0}
## Kennungen der Figuren mit Namen
var verletzt := []
var tot := []
## Kennungen zerstörter Sachen
var zerstoert := []
## speicher: letzter Zwischenspeicher in dieser Zone, leer heißt Zonenanfang
## fest: wo im Ende er steckt, leer vor der Schlussparty, dann „party", „frei", „abspann" und „danach".
## tuer: Ankunftspunkt im freien Spiel. frei: Ort, Körper, Hand und was sich jede Zone merkt.
## abschluss: Punkte und Zahlen im Moment des Weitermachens, so stehen sie in Urkunde und Bon
var merker := {"geschmuggelt": false, "tuersteher_besiegt": false, "pruegelei_gewonnen": false, "shake_weg": false, "speicher": "", "speicher_wert": 0.0,
	"fest": "", "tuer": "", "frei": {}, "abschluss": {}}
var fotos := []
var dauerhaft := neu_dauerhaft()


## club_arten: verschiedene Arten von Schandtaten, die im Club passiert sind
## konter: so oft hat er schon gekontert
## karte: je Haus die Räume, in denen er schon war. entdeckt: Funde abseits des Wegs
static func neu_dauerhaft() -> Dictionary:
	return {"wahnsinn": 0.0, "angriffe": [], "messer": false, "pflichtbier": false, "pruegelei_ausgeloest": false,
		"arten": [], "club_arten": [], "niederlagen": {}, "hinweise": [], "zeiten": {}, "karte": {}, "entdeckt": [], "konter": 0, "abgaenge": []}


func zaehle(name_: String, menge := 1.0) -> void:
	statistik[name_] = float(statistik.get(name_, 0.0)) + menge


func merke(liste: Array, eintrag: String) -> bool:
	if eintrag.is_empty() or eintrag in liste:
		return false
	liste.append(eintrag)
	return true


func als_daten() -> Dictionary:
	return {"version": VERSION, "zone": zone, "punkte": punkte, "statistik": statistik, "schwerpunkte": schwerpunkte,
		"wuensche": wuensche, "kleidung": kleidung, "flecken": flecken, "verletzt": verletzt,
		"tot": tot, "zerstoert": zerstoert, "merker": merker, "fotos": fotos, "dauerhaft": dauerhaft}.duplicate(true)


## Gibt null zurück, wenn die Daten nicht zu dieser Fassung passen.
static func aus_daten(daten: Variant) -> Spielstand:
	if not daten is Dictionary or not daten.get("version") is float and not daten.get("version") is int:
		return null
	if int(daten.version) != VERSION:
		return null
	var stand := Spielstand.new()
	var muster := stand.als_daten()
	for feld: String in muster:
		if feld == "version":
			continue
		if not daten.has(feld):
			return null
		var wert: Variant = daten[feld]
		if muster[feld] is int:
			if not (wert is float or wert is int):
				return null
			stand.set(feld, int(wert))
		elif typeof(wert) != typeof(muster[feld]):
			return null
		elif wert is Dictionary:
			var ziel: Dictionary = muster[feld]
			for name_: String in wert:
				if ziel.has(name_) and not _gleiche_art(ziel[name_], wert[name_]):
					return null
				ziel[name_] = wert[name_]
			stand.set(feld, ziel.duplicate(true))
		else:
			stand.set(feld, wert.duplicate(true))
	if stand.zone < 1 or stand.zone > 4:
		return null
	return stand


static func _gleiche_art(a: Variant, b: Variant) -> bool:
	if a is int or a is float:
		return b is int or b is float
	return typeof(a) == typeof(b)
