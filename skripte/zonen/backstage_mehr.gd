class_name BackstageMehr
## Zweite Schicht Kleinteile im Backstage: was an den freien Wandstücken hängt, abgehängte Decken, Maserung, Poren und Teppichfasern.
## Was wo hängen darf, steht in FREI: Rechtecke in Wandlage, in denen weder Schild, Plakat noch Möbel liegt.
## Keine Kollision, kein Schatten. Fertig gebacken in modelle/backstage_mehr.res, neu backen mit quellen/raum_netze.gd

const LAGER := "backstage_mehr"
## Ändert sich eine davon, muss neu gebacken werden
const QUELLEN := ["res://skripte/welt/kulisse.gd", "res://skripte/welt/feinbau.gd", "res://skripte/welt/netzlager.gd", "res://skripte/zonen/wandwerk.gd",
	"res://skripte/zonen/moebel_fein.gd", "res://skripte/zonen/backstage_raum.gd", "res://skripte/zonen/backstage_plan.gd", "res://skripte/zonen/backstage_mehr.gd"]
const KACHEL := 4.0
const WEITE := 22.0

## Oberfläche der Wand in Metern, wo sie nicht bei null liegt: Fliesen, Tapete, Täfelung
const TIEFE := {"vip": 0.03, "kueche": 0.0175, "klo": 0.0175, "garderobe": 0.029}
## Was in einem Raum an der Wand hängt
const ARTEN := {
	"flur": ["fotos", "paesse", "platten"], "automat": ["fotos", "paesse"], "windfang": ["platten", "fotos"], "spinde": ["paesse", "fotos", "hauben"],
	"gang_west": ["ventile", "spulen", "putz"], "gang_nord": ["ventile", "spulen", "putz", "paesse"], "gang_treppe": ["spulen", "ventile", "putz", "paesse"], "kabelboden": ["spulen", "ventile", "putz"],
	"vip": ["platten", "fotos", "faecher"], "kreuzung": ["spulen", "paesse", "regal", "ventile", "putz"], "raucher": ["fotos", "putz", "hauben", "platten"], "instrumente": ["gitarren", "spulen", "platten", "paesse"],
	"kueche": ["pfannen", "regal", "kruege", "fotos"], "garderobe": ["fotos", "hauben", "stern", "paesse", "platten"], "kostuem": ["hauben", "fotos", "paesse"], "flur_ost": ["fotos", "platten", "putz", "paesse"],
	"klo": ["rollen", "fotos", "paesse", "rollen"], "lager": ["spulen", "regal", "ventile", "putz", "hauben"], "rampe": ["putz", "spulen"]}
## Decke: loch für Lochplatten, blech für geprägte Kassetten, dazu der Anteil fehlender Platten
const DECKEN := {"flur": ["loch", 0.05], "automat": ["loch", 0.0], "windfang": ["blech", 0.0], "spinde": ["loch", 0.1], "gang_west": ["loch", 0.3], "gang_nord": ["loch", 0.25], "gang_treppe": ["loch", 0.2], "kreuzung": ["loch", 0.08],
	"raucher": ["loch", 0.15], "instrumente": ["loch", 0.03], "kueche": ["loch", 0.05], "garderobe": ["blech", 0.0], "kostuem": ["blech", 0.0], "flur_ost": ["loch", 0.06], "klo": ["loch", 0.1]}
## Freie Rechtecke je Wand, x und y in Wandlage von BackstageRaum.seite
const FREI := {
	"flur": {"n": [Rect2(2.8, 2.35, 2.2, 0.5), Rect2(8.05, 2.35, 2.05, 0.5), Rect2(9.85, 0.2, 0.95, 0.5), Rect2(0.2, 2.35, 0.9, 0.5), Rect2(2.65, 2.0, 0.55, 0.35), Rect2(5.15, 1.7, 0.45, 0.4), Rect2(7.4, 0.45, 0.4, 0.35), Rect2(9.85, 2.0, 0.4, 0.35), Rect2(7.55, 2.05, 0.35, 0.35)], "s": [Rect2(-1.25, 1.2, 1.05, 1.05), Rect2(-10.8, 2.35, 1.75, 0.4), Rect2(-5.55, 2.35, 1.7, 0.4), Rect2(-8.75, 1.95, 1.55, 0.35), Rect2(-7.0, 0.15, 0.85, 0.6), Rect2(-7.55, 2.35, 1.1, 0.4), Rect2(-5.85, 0.15, 0.9, 0.45), Rect2(-10.8, 0.15, 0.55, 0.7), Rect2(-3.05, 1.7, 0.9, 0.4)], "w": [Rect2(0.25, 2.45, 0.65, 0.4)], "o": [Rect2(-0.3, 2.75, 0.65, 0.35)]},
	"automat": {"n": [Rect2(3.2, 1.9, 1.6, 0.45), Rect2(3.2, 0.15, 0.35, 0.85), Rect2(3.2, 1.1, 0.35, 0.8)], "w": [Rect2(1.65, 1.9, 1.15, 0.45), Rect2(1.65, 0.15, 0.4, 0.85), Rect2(1.65, 1.1, 0.4, 0.8)], "o": [Rect2(-2.8, 1.9, 1.15, 0.45), Rect2(-2.05, 0.15, 0.4, 0.85), Rect2(-2.05, 1.1, 0.4, 0.8)]},
	"windfang": {"n": [Rect2(6.05, 0.05, 0.9, 2.15)], "w": [Rect2(1.75, 1.85, 1.05, 0.5)], "o": [Rect2(-2.8, 1.85, 1.05, 0.5)]},
	"spinde": {"w": [Rect2(1.65, 1.1, 0.75, 1.25), Rect2(1.65, 0.3, 0.75, 0.7)], "o": [Rect2(-2.4, 1.6, 0.75, 0.75), Rect2(-2.4, 0.15, 0.4, 0.85), Rect2(-2.0, 0.15, 0.35, 0.4)]},
	"gang_west": {"s": [Rect2(-1.45, 2.35, 0.65, 0.5)], "w": [Rect2(1.75, 1.1, 0.55, 1.5), Rect2(7.25, 2.15, 2.0, 0.4), Rect2(3.8, 1.1, 0.5, 1.5), Rect2(9.45, 1.0, 0.35, 1.6), Rect2(5.05, 0.15, 0.95, 0.4), Rect2(6.25, 2.15, 0.8, 0.35), Rect2(3.95, 0.15, 0.45, 0.6), Rect2(5.65, 2.0, 0.45, 0.6), Rect2(9.45, 0.15, 0.35, 0.7)], "o": [Rect2(-5.9, 1.0, 1.45, 1.5), Rect2(-7.75, 1.0, 1.0, 1.7), Rect2(-4.25, 1.0, 2.0, 0.5), Rect2(-9.85, 1.0, 0.5, 1.7), Rect2(-4.0, 2.05, 0.9, 0.65), Rect2(-2.9, 1.95, 0.65, 0.75), Rect2(-8.65, 2.05, 0.9, 0.4), Rect2(-8.35, 1.0, 0.35, 0.55), Rect2(-2.05, 2.35, 0.35, 0.35)]},
	"gang_nord": {"n": [Rect2(11.1, 1.0, 1.05, 1.5), Rect2(0.2, 1.0, 0.95, 1.6), Rect2(1.35, 1.0, 1.0, 1.4), Rect2(19.15, 1.0, 1.1, 1.1), Rect2(16.75, 1.9, 2.0, 0.6), Rect2(10.15, 1.0, 0.6, 1.5), Rect2(4.0, 0.15, 1.55, 0.55), Rect2(16.75, 1.0, 2.0, 0.4), Rect2(21.15, 1.0, 0.7, 1.1)], "s": [Rect2(-5.6, 1.0, 2.0, 1.5), Rect2(-10.15, 0.05, 1.15, 2.15), Rect2(-15.85, 1.0, 1.25, 1.3), Rect2(-21.85, 1.0, 1.0, 1.55), Rect2(-20.65, 1.0, 1.0, 1.5), Rect2(-17.75, 1.0, 0.95, 1.55), Rect2(-3.4, 1.0, 0.85, 1.1), Rect2(-11.1, 1.45, 0.75, 1.15), Rect2(-19.4, 2.0, 1.65, 0.5)], "w": [Rect2(10.15, 1.0, 1.65, 1.6), Rect2(10.15, 0.35, 1.65, 0.35)]},
	"gang_treppe": {"n": [Rect2(28.05, 2.85, 1.7, 1.65), Rect2(27.75, 1.0, 2.0, 1.4), Rect2(22.5, 1.05, 0.65, 3.4), Rect2(24.1, 2.15, 1.0, 2.05), Rect2(23.35, 1.45, 0.55, 3.05), Rect2(29.95, 2.9, 0.85, 1.6), Rect2(29.95, 1.0, 0.85, 1.4), Rect2(25.55, 0.15, 1.4, 0.7), Rect2(26.15, 1.0, 1.4, 0.7)], "s": [Rect2(-25.6, 2.45, 2.0, 2.5), Rect2(-23.4, 1.2, 1.2, 3.7), Rect2(-30.75, 0.0, 1.75, 2.4), Rect2(-29.15, 2.9, 1.1, 2.05), Rect2(-27.0, 3.2, 1.2, 1.25), Rect2(-29.0, 1.0, 1.0, 1.4), Rect2(-27.8, 1.0, 1.3, 0.9), Rect2(-30.8, 2.45, 2.75, 0.35), Rect2(-27.8, 0.15, 2.0, 0.35)], "w": [Rect2(10.2, 2.95, 1.5, 2.0), Rect2(10.7, 4.95, 0.75, 0.35)], "o": [Rect2(-11.8, 1.0, 1.6, 1.4), Rect2(-11.8, 2.9, 1.6, 0.8), Rect2(-11.8, 2.45, 1.6, 0.35), Rect2(-11.45, 0.4, 1.25, 0.4), Rect2(-11.45, 4.9, 0.75, 0.4)]},
	"kabelboden": {"w": [Rect2(8.25, 1.0, 1.55, 1.5), Rect2(8.25, 0.15, 1.55, 0.35), Rect2(8.5, 0.5, 0.6, 0.35)], "o": [Rect2(-9.75, 2.1, 1.5, 0.4), Rect2(-9.85, 0.5, 1.6, 0.35)]},
	"vip": {"n": [Rect2(9.05, 0.05, 1.0, 2.15), Rect2(8.7, 2.35, 2.1, 0.65), Rect2(5.0, 1.75, 1.05, 1.05), Rect2(7.5, 2.2, 0.45, 0.8), Rect2(10.35, 1.75, 0.45, 0.6), Rect2(6.5, 2.15, 0.55, 0.4), Rect2(7.0, 2.75, 0.4, 0.5), Rect2(8.25, 2.85, 0.4, 0.4)], "s": [Rect2(-5.75, 1.75, 3.55, 1.25), Rect2(-7.05, 0.45, 1.1, 1.75), Rect2(-7.85, 2.35, 2.1, 0.65), Rect2(-9.3, 1.75, 0.45, 1.25), Rect2(-10.8, 1.75, 0.55, 0.9), Rect2(-8.1, 1.75, 0.8, 0.55), Rect2(-8.85, 2.75, 0.85, 0.35), Rect2(-7.05, 0.05, 0.6, 0.4), Rect2(-9.9, 2.9, 0.4, 0.35)], "w": [Rect2(5.8, 1.75, 1.4, 1.35), Rect2(3.2, 2.05, 1.55, 1.05), Rect2(7.2, 1.75, 1.9, 0.35), Rect2(9.25, 2.15, 0.55, 0.8), Rect2(8.2, 2.1, 0.35, 1.15), Rect2(8.55, 2.9, 0.7, 0.35), Rect2(5.3, 1.75, 0.5, 0.45)], "o": [Rect2(-8.7, 1.95, 1.65, 0.9), Rect2(-6.55, 2.6, 1.7, 0.65), Rect2(-4.8, 2.6, 1.1, 0.65), Rect2(-6.35, 1.75, 0.55, 0.85), Rect2(-9.35, 2.9, 1.15, 0.35), Rect2(-7.35, 2.85, 0.7, 0.4), Rect2(-8.1, 2.85, 0.6, 0.4), Rect2(-3.55, 2.75, 0.35, 0.5), Rect2(-9.8, 2.8, 0.35, 0.45)]},
	"kreuzung": {"n": [Rect2(19.45, 1.5, 0.95, 1.4), Rect2(16.05, 1.5, 0.85, 0.65), Rect2(16.35, 0.35, 0.45, 1.0), Rect2(15.0, 0.15, 0.35, 0.95), Rect2(19.8, 0.15, 0.6, 0.5), Rect2(14.25, 0.15, 0.35, 0.85), Rect2(12.3, 0.4, 0.45, 0.6), Rect2(15.5, 1.5, 0.45, 0.6), Rect2(17.35, 2.1, 0.35, 0.7)], "s": [Rect2(-14.6, 1.8, 0.55, 1.1), Rect2(-11.95, 1.5, 0.4, 1.5), Rect2(-20.4, 2.2, 0.65, 0.85), Rect2(-16.5, 2.8, 1.35, 0.4), Rect2(-19.15, 0.15, 0.5, 0.95), Rect2(-12.05, 0.2, 0.45, 0.85), Rect2(-13.5, 1.6, 0.5, 0.65), Rect2(-15.25, 0.15, 0.4, 0.75), Rect2(-12.75, 1.65, 0.45, 0.6)], "w": [Rect2(0.2, 3.05, 1.85, 2.05), Rect2(3.1, 1.5, 0.75, 3.6), Rect2(2.4, 1.5, 0.7, 1.85), Rect2(3.85, 3.15, 0.85, 1.2), Rect2(-4.7, 1.5, 0.75, 1.2), Rect2(1.4, 0.5, 0.9, 0.85), Rect2(-2.25, 1.8, 0.85, 0.85), Rect2(2.05, 4.0, 1.05, 0.6), Rect2(-0.15, 3.05, 0.35, 1.5)], "o": [Rect2(-4.7, 2.1, 2.3, 1.25), Rect2(-1.95, 3.75, 1.75, 1.35), Rect2(0.2, 4.15, 1.5, 0.95), Rect2(-3.65, 4.0, 0.95, 1.1), Rect2(-4.7, 3.35, 0.8, 1.0), Rect2(-2.4, 3.2, 1.45, 0.55), Rect2(2.65, 4.6, 1.55, 0.5), Rect2(1.4, 1.5, 0.9, 0.85), Rect2(-4.7, 0.2, 0.6, 1.15)]},
	"raucher": {"n": [Rect2(11.25, 1.3, 0.45, 1.55), Rect2(12.8, 2.35, 1.25, 0.5), Rect2(14.7, 1.3, 0.75, 0.8), Rect2(11.9, 1.3, 0.6, 0.45), Rect2(11.25, 0.6, 0.6, 0.4), Rect2(12.1, 0.15, 0.45, 0.35), Rect2(11.85, 1.75, 0.35, 0.45), Rect2(15.45, 1.35, 0.35, 0.35)], "s": [Rect2(-15.8, 1.7, 1.3, 0.55), Rect2(-12.05, 1.3, 0.6, 0.9), Rect2(-15.35, 0.15, 0.9, 0.4), Rect2(-11.85, 0.6, 0.65, 0.4), Rect2(-13.45, 2.35, 0.7, 0.35), Rect2(-11.85, 0.15, 0.65, 0.35), Rect2(-12.45, 0.15, 0.45, 0.5), Rect2(-15.0, 1.3, 0.55, 0.4), Rect2(-14.1, 2.35, 0.55, 0.35)], "w": [Rect2(5.7, 1.9, 0.55, 0.95), Rect2(8.5, 2.3, 0.95, 0.55), Rect2(5.2, 1.55, 0.35, 1.15), Rect2(5.65, 0.5, 0.6, 0.65), Rect2(7.7, 1.35, 0.45, 0.85), Rect2(7.35, 0.5, 0.5, 0.65), Rect2(8.6, 0.75, 0.75, 0.4), Rect2(6.6, 0.5, 0.35, 0.65), Rect2(5.2, 0.25, 0.4, 0.4)], "o": [Rect2(-5.75, 1.3, 0.55, 1.35), Rect2(-9.3, 1.5, 1.65, 0.35), Rect2(-6.35, 0.2, 0.7, 0.55), Rect2(-7.25, 1.3, 0.6, 0.5), Rect2(-8.85, 2.4, 0.6, 0.45), Rect2(-8.45, 0.2, 0.7, 0.35), Rect2(-8.3, 0.8, 0.6, 0.35), Rect2(-9.4, 2.4, 0.4, 0.45), Rect2(-9.0, 0.7, 0.45, 0.35)]},
	"instrumente": {"n": [Rect2(17.4, 0.15, 2.7, 0.55), Rect2(16.65, 1.4, 0.7, 0.8), Rect2(19.9, 1.85, 0.85, 0.35), Rect2(18.35, 2.0, 0.35, 0.85), Rect2(16.85, 0.15, 0.45, 0.55), Rect2(20.45, 1.15, 0.35, 0.7), Rect2(19.8, 1.1, 0.45, 0.4), Rect2(16.2, 1.15, 0.35, 0.5), Rect2(16.25, 1.85, 0.4, 0.35)], "s": [Rect2(-17.45, 1.1, 1.25, 1.6), Rect2(-20.7, 1.45, 1.45, 1.25), Rect2(-20.7, 0.45, 1.45, 0.55), Rect2(-19.25, 2.35, 1.6, 0.35), Rect2(-17.25, 0.5, 1.05, 0.5), Rect2(-20.7, 1.1, 1.1, 0.35), Rect2(-17.35, 0.15, 0.5, 0.35), Rect2(-16.6, 0.15, 0.4, 0.35), Rect2(-17.75, 0.3, 0.4, 0.35)], "w": [Rect2(5.5, 2.4, 3.25, 0.45), Rect2(5.65, 0.45, 1.15, 0.55), Rect2(5.2, 1.1, 0.45, 1.3), Rect2(6.55, 1.1, 0.45, 0.8), Rect2(8.5, 1.1, 0.35, 0.8), Rect2(9.15, 2.4, 0.6, 0.45), Rect2(7.2, 1.15, 0.5, 0.5), Rect2(7.8, 1.15, 0.5, 0.5), Rect2(9.0, 1.15, 0.5, 0.5)], "o": [Rect2(-8.1, 1.1, 2.35, 0.4), Rect2(-6.85, 2.0, 1.1, 0.85), Rect2(-9.75, 2.4, 1.65, 0.45), Rect2(-8.05, 1.5, 1.05, 0.4), Rect2(-6.2, 0.15, 0.45, 0.85), Rect2(-9.3, 1.1, 0.35, 0.8), Rect2(-8.7, 1.1, 0.35, 0.8), Rect2(-6.2, 1.5, 0.45, 0.5), Rect2(-8.4, 0.2, 0.4, 0.45)]},
	"kueche": {"n": [Rect2(4.95, 2.0, 4.7, 1.1), Rect2(1.2, 0.05, 1.7, 1.8), Rect2(1.2, 2.35, 3.65, 0.75), Rect2(9.85, 0.05, 0.8, 1.8), Rect2(1.2, 1.95, 2.05, 0.4), Rect2(4.95, 0.05, 0.4, 1.8), Rect2(10.2, 1.95, 0.6, 1.15), Rect2(7.85, 1.1, 0.7, 0.75), Rect2(6.65, 1.1, 0.5, 0.75)], "s": [Rect2(-10.8, 2.0, 3.35, 1.1), Rect2(-5.4, 2.35, 4.2, 0.75), Rect2(-10.1, 0.5, 2.15, 1.35), Rect2(-7.95, 0.95, 0.55, 0.9), Rect2(-7.45, 2.6, 0.85, 0.5), Rect2(-5.15, 1.05, 0.45, 0.8), Rect2(-4.7, 0.95, 0.8, 0.35), Rect2(-5.95, 2.6, 0.55, 0.5), Rect2(-5.1, 1.95, 0.55, 0.4)], "w": [Rect2(-9.05, 1.95, 5.25, 0.9), Rect2(-2.95, 0.05, 1.25, 1.8), Rect2(-8.55, 0.05, 0.95, 1.8), Rect2(-3.4, 1.95, 1.7, 0.9), Rect2(-4.95, 1.2, 2.0, 0.65), Rect2(-7.6, 1.2, 1.95, 0.4), Rect2(-9.3, 0.1, 0.65, 0.75), Rect2(-9.25, 1.2, 0.7, 0.65), Rect2(-3.8, 2.65, 0.4, 0.45)], "o": [Rect2(6.7, 2.05, 2.6, 0.85), Rect2(4.15, 0.05, 1.15, 1.8), Rect2(6.7, 0.05, 1.45, 0.95), Rect2(8.35, 0.05, 0.7, 1.35), Rect2(4.15, 1.95, 1.15, 0.75), Rect2(1.7, 1.95, 0.7, 1.15), Rect2(1.7, 0.05, 0.35, 1.8), Rect2(5.4, 0.35, 1.2, 0.45), Rect2(4.85, 2.7, 1.35, 0.4)]},
	"garderobe": {"n": [Rect2(14.8, 2.35, 3.35, 1.2), Rect2(16.75, 0.95, 4.05, 0.45), Rect2(11.9, 0.95, 3.35, 0.45), Rect2(11.75, 3.2, 3.05, 0.35), Rect2(18.15, 3.1, 2.1, 0.45), Rect2(19.75, 1.4, 1.05, 0.85), Rect2(18.1, 1.4, 0.7, 0.9), Rect2(11.2, 1.4, 1.1, 0.55), Rect2(16.75, 1.4, 0.55, 0.95)], "s": [Rect2(-13.15, 1.25, 1.95, 0.6), Rect2(-20.25, 3.2, 3.05, 0.35), Rect2(-19.2, 1.5, 0.8, 0.9), Rect2(-12.35, 2.75, 1.15, 0.6), Rect2(-20.8, 1.5, 0.8, 0.8), Rect2(-17.6, 1.6, 0.55, 1.0), Rect2(-20.05, 2.7, 1.05, 0.5), Rect2(-13.95, 2.4, 0.9, 0.5), Rect2(-13.15, 1.85, 1.1, 0.4)], "w": [Rect2(-12.7, 2.4, 4.75, 1.1), Rect2(-9.4, 1.15, 1.25, 1.25), Rect2(-12.9, 1.15, 1.2, 1.25), Rect2(-8.15, 0.05, 1.35, 1.0), Rect2(-14.75, 0.95, 1.1, 1.1), Rect2(-7.05, 2.65, 1.1, 0.85), Rect2(-6.0, 1.25, 0.8, 1.15), Rect2(-8.15, 1.9, 1.4, 0.5), Rect2(-6.8, 0.95, 0.8, 0.8)], "o": [Rect2(5.95, 2.35, 2.2, 1.2), Rect2(13.95, 1.45, 0.85, 1.9), Rect2(7.75, 0.95, 1.3, 1.05), Rect2(9.05, 1.75, 3.0, 0.45), Rect2(11.85, 3.0, 2.1, 0.55), Rect2(12.95, 1.1, 1.0, 1.1), Rect2(5.2, 0.95, 1.05, 0.95), Rect2(11.55, 0.95, 1.4, 0.55), Rect2(8.15, 3.0, 1.15, 0.55)]},
	"kostuem": {"n": [Rect2(22.8, 0.35, 1.2, 0.5), Rect2(21.25, 0.15, 0.6, 0.7), Rect2(24.2, 0.2, 0.35, 0.65), Rect2(28.05, 0.25, 0.35, 0.6), Rect2(22.15, 0.45, 0.45, 0.4), Rect2(25.1, 0.15, 0.45, 0.35), Rect2(24.75, 0.3, 0.35, 0.4), Rect2(27.25, 0.15, 0.35, 0.35), Rect2(27.5, 0.5, 0.35, 0.35)], "s": [Rect2(-23.5, 0.15, 1.05, 0.7), Rect2(-26.75, 0.15, 1.2, 0.5), Rect2(-25.3, 0.3, 0.9, 0.55), Rect2(-28.75, 0.15, 0.85, 0.55), Rect2(-24.25, 0.15, 0.45, 0.7), Rect2(-21.95, 0.35, 0.7, 0.4), Rect2(-27.15, 0.45, 0.4, 0.4)]},
	"flur_ost": {"n": [Rect2(21.9, 1.2, 2.8, 0.35), Rect2(25.35, 1.2, 2.75, 0.35), Rect2(25.3, 2.25, 1.55, 0.55), Rect2(23.15, 2.3, 1.2, 0.55), Rect2(25.45, 0.15, 0.9, 0.7), Rect2(23.0, 0.7, 1.55, 0.4), Rect2(23.5, 0.15, 0.95, 0.45), Rect2(21.95, 2.2, 0.9, 0.45), Rect2(22.35, 0.15, 1.0, 0.4)], "s": [Rect2(-22.55, 1.25, 1.35, 1.3), Rect2(-28.75, 2.15, 2.45, 0.6), Rect2(-24.9, 1.45, 0.65, 1.25), Rect2(-24.25, 2.35, 1.6, 0.35), Rect2(-27.9, 1.7, 1.1, 0.45), Rect2(-28.75, 0.15, 1.35, 0.35), Rect2(-22.75, 0.15, 0.7, 0.6), Rect2(-27.05, 0.15, 0.8, 0.45), Rect2(-24.85, 0.4, 0.6, 0.6)], "w": [Rect2(-0.35, 2.75, 0.65, 0.35)], "o": [Rect2(-0.3, 2.55, 0.85, 0.45), Rect2(-0.95, 2.55, 0.45, 0.45)]},
	"klo": {"n": [Rect2(24.45, 0.15, 1.7, 1.3), Rect2(26.25, 0.35, 1.4, 1.1), Rect2(25.55, 2.0, 2.1, 0.5), Rect2(22.2, 1.55, 0.55, 1.0), Rect2(26.55, 1.55, 1.1, 0.45), Rect2(22.4, 0.4, 0.35, 1.05), Rect2(22.2, 0.05, 0.35, 0.35)], "s": [Rect2(-24.85, 0.45, 2.05, 1.0), Rect2(-24.85, 2.15, 2.65, 0.5), Rect2(-25.55, 0.05, 0.6, 1.4), Rect2(-25.55, 1.55, 0.6, 1.0), Rect2(-27.8, 0.4, 0.55, 1.05), Rect2(-27.8, 1.55, 0.55, 1.0), Rect2(-24.85, 1.55, 0.6, 0.6), Rect2(-22.75, 0.15, 0.55, 0.45), Rect2(-22.55, 1.0, 0.35, 0.45)], "w": [Rect2(-5.8, 1.95, 3.8, 0.7), Rect2(-5.55, 0.15, 1.55, 1.3), Rect2(-5.8, 1.55, 1.85, 0.4), Rect2(-3.65, 0.05, 1.0, 0.65), Rect2(-2.15, 0.05, 0.4, 0.95), Rect2(-2.3, 1.55, 0.6, 0.4), Rect2(-3.4, 0.7, 0.5, 0.4), Rect2(-3.35, 1.55, 0.5, 0.4)], "o": [Rect2(3.4, 0.05, 2.4, 1.4), Rect2(3.5, 1.55, 2.25, 1.1)]},
	"lager": {"n": [Rect2(29.45, 0.0, 1.1, 2.55), Rect2(36.0, 2.85, 2.95, 0.65), Rect2(31.1, 2.85, 2.9, 0.65), Rect2(39.2, 1.9, 2.5, 0.65), Rect2(39.2, 3.1, 1.7, 0.95), Rect2(37.9, 3.5, 1.05, 1.15), Rect2(36.45, 1.5, 0.65, 1.05), Rect2(31.1, 3.5, 1.5, 0.45), Rect2(34.2, 2.85, 0.5, 1.35)], "s": [Rect2(-35.15, 1.7, 2.1, 1.9), Rect2(-41.35, 1.8, 2.1, 1.65), Rect2(-31.85, 1.7, 1.1, 2.25), Rect2(-33.95, 4.3, 1.7, 1.2), Rect2(-36.75, 1.7, 1.4, 1.45), Rect2(-29.85, 1.5, 0.6, 2.45), Rect2(-30.85, 0.2, 0.8, 1.15), Rect2(-33.05, 2.8, 0.8, 1.15), Rect2(-41.35, 5.45, 2.0, 0.45)], "w": [Rect2(-2.25, 3.2, 3.4, 2.05), Rect2(1.5, 1.65, 2.65, 1.45), Rect2(-3.75, 2.25, 0.75, 3.65), Rect2(-7.8, 2.35, 1.75, 1.35), Rect2(-1.2, 2.55, 2.35, 0.65), Rect2(6.65, 2.85, 0.75, 1.95), Rect2(5.8, 1.5, 1.6, 0.75), Rect2(1.4, 5.0, 1.8, 0.65), Rect2(-2.7, 0.15, 1.45, 0.8)], "o": [Rect2(4.8, 3.5, 2.6, 1.8), Rect2(-7.05, 2.9, 1.3, 2.75), Rect2(-5.75, 2.55, 1.3, 1.7), Rect2(-1.15, 1.9, 1.8, 1.05), Rect2(3.4, 3.85, 0.9, 2.05), Rect2(-6.75, 0.15, 2.1, 0.85), Rect2(6.4, 1.8, 1.0, 1.7), Rect2(-4.25, 2.85, 2.9, 0.5), Rect2(-4.25, 3.65, 2.9, 0.5)]},
	"rampe": {"s": [Rect2(-39.8, 2.45, 2.75, 0.7), Rect2(-36.95, 1.25, 0.75, 1.9), Rect2(-39.8, 1.45, 0.95, 1.0), Rect2(-39.8, 0.6, 0.95, 0.4), Rect2(-39.8, 1.1, 0.6, 0.35), Rect2(-36.95, 0.65, 0.35, 0.35)], "w": [Rect2(8.2, 1.1, 0.9, 1.8), Rect2(9.7, 1.1, 0.4, 2.05), Rect2(9.15, 0.2, 0.8, 0.8), Rect2(8.45, 0.65, 0.45, 0.35)], "o": [Rect2(-10.1, 1.1, 1.25, 2.3), Rect2(-8.85, 1.1, 0.65, 1.5), Rect2(-10.05, 0.2, 0.5, 0.8), Rect2(-10.75, 2.9, 0.65, 0.5), Rect2(-9.4, 0.6, 0.75, 0.4)]}}


static func fertig() -> Dictionary:
	return Netzlager.hole(LAGER, QUELLEN).get("kacheln", {})


## Hängt die Schicht unter die Knoten der Räume, dann verschwindet sie auch mit ihnen
static func stelle_auf(z: Node3D, sicht: BackstageSicht) -> void:
	var da := fertig()
	for r: String in BackstagePlan.RAEUME:
		var n := sicht.halter(z, r)
		n.name = "Mehr_" + r
		for t: Dictionary in da[r] if da.has(r) else baue(r):
			Kulisse.haenge_an(n, t, false, WEITE)


static func baue(raum: String) -> Array:
	var k := Kulisse.new(hash(raum) % 983)
	_raum(k, raum)
	return Netzlager.kacheln(k.netze(), KACHEL)


static func _raum(k: Kulisse, raum: String) -> void:
	var nr := 0
	var r: Dictionary = BackstagePlan.RAEUME[raum]
	for s: String in FREI[raum]:
		BackstageRaum.seite(k, raum, s)
		for f: Rect2 in FREI[raum][s]:
			var arten: Array = ARTEN[raum]
			var z: float = TIEFE.get(raum, 0.0)
			# Unter Hüfthöhe hängt niemand etwas auf, dort bröckelt der Putz oder es springen Fliesen
			if f.position.y < 1.05:
				var unten := Rect2(f.position, Vector2(f.size.x, minf(f.size.y, 1.05 - f.position.y)))
				if r.klang == "schritt_fliesen":
					Wandwerk.fliesenschaden(k, unten, z)
				elif not raum in ["vip", "windfang", "garderobe", "kostuem", "instrumente"]:
					Wandwerk.fuelle(k, unten, z, ["putz"], nr, 0.55)
				f = Rect2(f.position.x, 1.05, f.size.x, f.end.y - 1.05)
			if f.size.y > 0.3:
				Wandwerk.fuelle(k, f, z, arten, nr, 0.85)
			nr += 1
	var f: Rect2 = r.flaeche.grow(-BackstagePlan.DICK / 2.0)
	var boden := BackstagePlan.boden(raum)
	k.stelle(Vector3.ZERO)
	if DECKEN.has(raum):
		var grund: Color = r.wand.lerp(Color("#b8b0a4"), 0.35)
		if DECKEN[raum][0] == "loch":
			Wandwerk.lochdecke(k, f, boden + r.decke - 0.1, grund, DECKEN[raum][1])
		else:
			Wandwerk.blechdecke(k, f, boden + r.decke - 0.1, r.wand.lightened(0.12), 0.62)
	k.stelle(Vector3.ZERO)
	var ton: Color = r.grund
	match r.klang:
		"schritt_holz": Wandwerk.maserung(k, f, boden + 0.0193, ton, int(f.get_area() * 26.0))
		"schritt_teppich": Wandwerk.teppich(k, f, boden + 0.0157, ton, int(f.get_area() * 190.0))
		"schritt_fliesen": Wandwerk.fugen(k, f, boden + 0.0147, ton, 0.25)
		"schritt_beton", "schritt_asphalt": Wandwerk.beton(k, f, boden + 0.0107, ton, int(f.get_area() * 60.0))
