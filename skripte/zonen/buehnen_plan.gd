class_name BuehnenPlan
extends RefCounted
## Grundriss der Bühne für Zone 4 (Pflichtenheft, Kapitel 14): Hauptbühne, zwei Seitenbühnen, Lichtbrücke, Unterbühne.
## Zone 2 zeigt vom Saal aus weiter die schmale Bühne aus ClubRaum. Ost und West sind Spiegelbilder, s ist +1 oder −1.

const BODEN := 1.0
const OBEN := 4.8
const UNTEN := -1.6
const DECKE := 8.0
## Um so viel weiter hinten als in Zone 2 stehen Pult, Vorhang und Neonschild
const TIEFER := 4.0
const HAUPT := Rect2(-8, -24, 16, 12)
const OST := Rect2(8, -22, 5, 10)
const WEST := Rect2(-13, -22, 5, 10)
const BRUECKE := Rect2(-13, -13.6, 26, 1.25)
const KELLER := Rect2(-7, -22, 14, 7)
## Hier steht nichts im Weg
const KAMPF := Rect2(-4, -20.4, 8, 8)
const PORTAL := -19.5
## Treppe zur Brücke: Abstand der Mitte von x = 0, Breite, unteres und oberes Ende
const AUF := 12.175
const AUF_BREIT := 1.35
const AUF_VON := -20.0
const AUF_BIS := -14.4
## Abgang zur Unterbühne: Loch im Boden der Seitenbühne, oben im Süden
const AB := Vector2(10.0, 11.3)
const AB_VON := -14.0
const AB_BIS := -17.8
const GANG := -19.2
## So weit hinter dem Portal kämpft Udo noch mit, und so weit kommt er selbst an den Rand
const NACHSETZEN := 2.5
const UDO_RAND := 7.5
## Feste Möbel: Mitte am Boden, Größe, Drehung in Grad. Die Bilder dazu stehen in BuehnenKulisse.
const MOEBEL := [
	["Kiste hinten Ost", Vector3(6.9, BODEN, -23.2), Vector3(0.95, 1.2, 0.7), 0], ["Kiste hinten West", Vector3(-7.2, BODEN, -23.2), Vector3(0.8, 1.3, 0.7), 0],
	["Kiste neben dem Pult Ost", Vector3(3.6, BODEN, -23.25), Vector3(0.9, 0.8, 0.6), 0], ["Kiste neben dem Pult West", Vector3(-3.2, BODEN, -23.25), Vector3(0.8, 1.0, 0.6), 0],
	["Roter Stoff Ost", Vector3(7.7, BODEN, -15.9), Vector3(0.3, 3.0, 4.0), 0], ["Roter Stoff Ost hinten", Vector3(7.7, BODEN, -22.35), Vector3(0.3, 3.0, 2.5), 0],
	["Roter Stoff West", Vector3(-7.7, BODEN, -15.9), Vector3(0.3, 3.0, 4.0), 0], ["Roter Stoff West hinten", Vector3(-7.7, BODEN, -22.35), Vector3(0.3, 3.0, 2.5), 0],
	["Handtuchständer", Vector3(6.1, BODEN, -22.6), Vector3(0.6, 1.5, 0.36), -18],
	["Inspizientenpult", Vector3(8.45, BODEN, -15.6), Vector3(0.62, 1.7, 1.5), 0], ["Kiste an der Südwand", Vector3(8.62, BODEN, -13.0), Vector3(0.7, 0.9, 0.9), 4],
	["Strandkulisse", Vector3(12.62, BODEN, -14.9), Vector3(0.4, 1.7, 2.1), 0],
	["Schminktisch", Vector3(-8.43, BODEN, -15.4), Vector3(0.52, 1.2, 2.2), 0], ["Hocker", Vector3(-8.5, BODEN, -13.95), Vector3(0.38, 0.51, 0.38), 0],
	["Hemdenstange", Vector3(-12.3, BODEN, -14.6), Vector3(0.6, 1.8, 2.85), 0],
	["Stütze 1", Vector3(-4.6, UNTEN, -20.6), Vector3(0.26, 2.2, 0.26), 0], ["Stütze 2", Vector3(-4.6, UNTEN, -16.4), Vector3(0.26, 2.2, 0.26), 0],
	["Stütze 3", Vector3(4.6, UNTEN, -20.6), Vector3(0.26, 2.2, 0.26), 0], ["Stütze 4", Vector3(4.6, UNTEN, -16.4), Vector3(0.26, 2.2, 0.26), 0],
	["Versenkung", Vector3(3.0, UNTEN, -20.4), Vector3(1.7, 1.2, 1.3), 6], ["Bandregal", Vector3(-2.02, UNTEN, -21.8), Vector3(0.72, 1.55, 0.32), 0],
	["Kiste Ost", Vector3(5.7, UNTEN, -21.2), Vector3(1.0, 1.22, 0.7), -20], ["Kiste West", Vector3(-6.0, UNTEN, -15.6), Vector3(1.1, 1.8, 0.65), 160]]

const HOLZ := Color("#3a2a3c")
const SCHWARZ := Color("#241820")
const BETON := Color("#4a464c")
const GITTER := Color("#5a5e66")


static func baue(raum: ClubRaum) -> void:
	var bau := raum.bau
	var z := raum.zone
	bau.boden(HAUPT.position, HAUPT.end, HOLZ, BODEN)
	# Vorderkante bis auf den Boden des Saals
	bau.kasten(Vector3(0, 0, -12.1), Vector3(16, BODEN - 0.4, 0.2), HOLZ)
	bau.wand(Vector2(-8, -24), Vector2(8, -24), DECKE - BODEN, SCHWARZ, [], 0.3, BODEN)
	z.add_child(Bau.klotz(Vector3(0, DECKE, -18), Vector3(26.6, 0.2, 12.3), Color("#171216")))
	for s: float in [-1.0, 1.0]:
		_seite(raum, s)
	_bruecke(raum)
	_keller(bau)
	bau.raum("raum.buehne", HAUPT.position, HAUPT.end, BODEN, DECKE - BODEN, "platte")
	bau.raum("raum.seite_ost", OST.position, OST.end, BODEN, DECKE - BODEN, "flasche")
	bau.raum("raum.seite_west", WEST.position, WEST.end, BODEN, DECKE - BODEN, "stern")
	bau.raum("raum.lichtbruecke", BRUECKE.position, BRUECKE.end, OBEN, DECKE - OBEN, "auge")
	bau.raum("raum.unterbuehne", KELLER.position, KELLER.end, UNTEN, 2.2, "note")
	for m: Array in MOEBEL:
		bau.sperre(m[1], m[2]).rotation_degrees.y = m[3]
	for r: Array in [[HAUPT, "schritt_leuchtboden"], [OST, "schritt_holz"], [WEST, "schritt_teppich"]]:
		z.boden_klang(r[0], r[1])


## Rechteck von x a bis b (Betrag, gespiegelt mit s) und z von bis, zwischen zwei Höhen
static func _block(bau: Bau, s: float, a: float, b: float, von: float, bis: float, unten: float, oben: float, ton: Color) -> void:
	bau.kasten(Vector3(s * (a + b) / 2.0, unten, (von + bis) / 2.0), Vector3(b - a, oben - unten, bis - von), ton)


static func _seite(raum: ClubRaum, s: float) -> void:
	var bau := raum.bau
	var dielen := Color("#4a3a30") if s > 0.0 else Color("#4a2834")
	# Boden um das Loch des Abgangs herum
	for r: Array in [[8.0, AB.x, -22.0, -12.0], [AB.x, AB.y, -22.0, AB_BIS], [AB.x, AB.y, AB_VON, -12.0], [AB.y, 13.0, -22.0, -12.0]]:
		_block(bau, s, r[0], r[1], r[2], r[3], BODEN - 0.4, BODEN, dielen)
	# Wand zur Hauptbühne: unten das Portal, oben der Durchgang der Brücke
	bau.wand(Vector2(s * 8.0, -24), Vector2(s * 8.0, -12), OBEN - 0.2 - BODEN, SCHWARZ, [[PORTAL, 3.0, 3.0]], 0.3, BODEN)
	bau.wand(Vector2(s * 8.0, -24), Vector2(s * 8.0, -12), DECKE - OBEN + 0.2, SCHWARZ, [[BRUECKE.get_center().y, 1.3, 2.4]], 0.3, OBEN - 0.2)
	bau.wand(Vector2(s * 13.0, -22), Vector2(s * 13.0, -12), DECKE - BODEN, SCHWARZ, [], 0.3, BODEN)
	bau.wand(Vector2(minf(s * 8.0, s * 13.0), -22), Vector2(maxf(s * 8.0, s * 13.0), -22), DECKE - BODEN, SCHWARZ, [], 0.3, BODEN)
	_block(bau, s, 8.0, 13.0, -12.35, -12.15, BODEN, DECKE, SCHWARZ)
	# Hinauf zur Brücke
	bau.treppe(Vector3(s * AUF, BODEN, AUF_VON), Vector3(s * AUF, OBEN, AUF_BIS), AUF_BREIT, GITTER, true, false)
	_block(bau, s, AUF - AUF_BREIT / 2.0, 13.0, AUF_BIS, BRUECKE.position.y, OBEN - 0.2, OBEN, GITTER)
	for i in 3:
		bau.sperre(Vector3(s * AUF, BODEN, AUF_VON + 0.9 + i * 0.9), Vector3(AUF_BREIT - 0.05, 0.15 + i * 0.6, 0.9))
	var innen := s * (AUF - AUF_BREIT / 2.0)
	# Unten steht es gerade: Schräg lehnte es sich in den Weg zur ersten Stufe. So geht auch keiner von der Seite hinauf.
	raum.anbauten.gelaender(Vector3(innen, BODEN, AUF_VON - 0.1), Vector3(innen, BODEN, AUF_VON + 1.3))
	var steil := (OBEN - BODEN) / (AUF_BIS - AUF_VON)
	raum.anbauten.gelaender(Vector3(innen, BODEN + 1.3 * steil, AUF_VON + 1.3), Vector3(innen, OBEN, AUF_BIS))
	raum.anbauten.gelaender(Vector3(innen, OBEN, AUF_BIS), Vector3(innen, OBEN, BRUECKE.position.y))
	# Hinunter zur Unterbühne
	bau.treppe(Vector3(s * (AB.x + AB.y) / 2.0, UNTEN, AB_BIS), Vector3(s * (AB.x + AB.y) / 2.0, BODEN, AB_VON), AB.y - AB.x, BETON, true, false)
	raum.anbauten.gelaender(Vector3(s * AB.x, BODEN, AB_BIS), Vector3(s * AB.x, BODEN, AB_VON))
	raum.anbauten.gelaender(Vector3(s * AB.y, BODEN, AB_BIS), Vector3(s * AB.y, BODEN, AB_VON))
	raum.anbauten.gelaender(Vector3(s * AB.x, BODEN, AB_BIS), Vector3(s * AB.y, BODEN, AB_BIS))
	var oben := BODEN - 0.4
	_block(bau, s, KELLER.end.x - 0.2, AB.y, GANG, AB_BIS, UNTEN - 0.3, UNTEN, BETON)
	_block(bau, s, KELLER.end.x, AB.y + 0.2, GANG - 0.2, GANG, UNTEN, oben, BETON)
	_block(bau, s, KELLER.end.x, AB.x, AB_BIS, AB_BIS + 0.2, UNTEN, oben, BETON)
	_block(bau, s, AB.x - 0.2, AB.x, AB_BIS, AB_VON, UNTEN, oben, BETON)
	_block(bau, s, AB.y, AB.y + 0.2, GANG, AB_VON, UNTEN, oben, BETON)


static func _bruecke(raum: ClubRaum) -> void:
	var b := BRUECKE
	raum.bau.kasten(Vector3(0, OBEN - 0.2, b.get_center().y), Vector3(b.size.x, 0.2, b.size.y), GITTER)
	# Nur Rohre: Fistus hält es auf, Geworfenes fliegt hindurch, in beide Richtungen
	_rohre(raum, Vector3(-13, OBEN, b.end.y - 0.04), Vector3(13, OBEN, b.end.y - 0.04))
	raum.bau.sperre(Vector3(12.6, OBEN, -12.6), Vector3(0.44, 0.42, 0.4))
	var x := AUF - AUF_BREIT / 2.0
	_rohre(raum, Vector3(-x, OBEN, b.position.y + 0.04), Vector3(x, OBEN, b.position.y + 0.04))


static func _rohre(raum: ClubRaum, a: Vector3, b: Vector3) -> void:
	raum.anbauten._schraege(a, b, 3.1, ClubAnbauten.EBENE_FISTUS_SPERRE, raum.zone)


static func _keller(bau: Bau) -> void:
	var k := KELLER
	bau.kasten(Vector3(0, UNTEN - 0.3, k.get_center().y), Vector3(k.size.x, 0.3, k.size.y), BETON)
	for z: float in [k.position.y - 0.1, k.end.y + 0.1]:
		bau.kasten(Vector3(0, UNTEN, z), Vector3(k.size.x + 0.4, BODEN - 0.4 - UNTEN, 0.2), BETON)
	for s: float in [-1.0, 1.0]:
		_block(bau, s, k.end.x, k.end.x + 0.2, k.position.y, GANG, UNTEN, BODEN - 0.4, BETON)
		_block(bau, s, k.end.x, k.end.x + 0.2, AB_BIS, k.end.y, UNTEN, BODEN - 0.4, BETON)


## Steht das auf der Hauptbühne? Dort kämpft Udo, und dort spielt der Trip.
static func auf_der_buehne(ort: Vector3) -> bool:
	return absf(ort.x) < HAUPT.end.x and ort.z > HAUPT.position.y and ort.z < HAUPT.end.y and ort.y > BODEN - 0.5 and ort.y < OBEN - 1.0


## Kämpft Udo dort noch von Mann zu Mann? Knapp hinter einem Portal ist niemand vor ihm sicher.
static func im_ring(ort: Vector3) -> bool:
	return auf_der_buehne(ort) or absf(ort.y - BODEN) < 0.8 and absf(ort.x) < HAUPT.end.x + NACHSETZEN and absf(ort.z - PORTAL) < 2.0
