class_name Gerichte
## Was in den Zonen an den unmöglichsten Stellen herumliegt und trotzdem gegessen wird. Jedes Gericht steht aufrecht:
## unten die Griffstelle, oben die Seite, in die er beißt.

const ARTEN: Array[String] = ["sockengurke", "keule", "trittburger", "fischbroetchen", "mettigel", "kippentorte"]

## hoch: Oberkante, griff und dick: wo und wie dick er zufasst, innen: Farbe unter der Kruste, krume: was beim Beißen fliegt,
## bisse: [Ort, Halbmesser], zeiten: wann er zubeißt, tiefe: so weit rückt es je Bissen vor
const MASSE := {
	"sockengurke": {"hoch": 0.205, "griff": 0.050, "dick": 0.030, "innen": Color("#c8e08a"), "krume": Color("#8ab83a"), "tiefe": 0.028,
		"bisse": [[Vector3(0, 0.206, 0), 0.030], [Vector3(0, 0.174, 0), 0.034], [Vector3(0, 0.142, 0), 0.036]], "zeiten": [0.22, 0.52, 0.80]},
	"keule": {"hoch": 0.200, "griff": 0.040, "dick": 0.014, "innen": Color("#f4d8b8"), "krume": Color("#c87830"), "tiefe": 0.016,
		"bisse": [[Vector3(-0.026, 0.186, 0.01), 0.040], [Vector3(0.030, 0.170, 0.01), 0.040], [Vector3(-0.022, 0.136, 0.01), 0.038], [Vector3(0.024, 0.122, 0.01), 0.036]], "zeiten": [0.20, 0.42, 0.64, 0.84]},
	"trittburger": {"hoch": 0.130, "griff": 0.030, "dick": 0.045, "innen": Color("#a8683a"), "krume": Color("#d8a050"), "tiefe": 0.016,
		"bisse": [[Vector3(-0.034, 0.132, 0.01), 0.042], [Vector3(0.036, 0.126, 0.01), 0.042], [Vector3(-0.020, 0.088, 0.01), 0.044], [Vector3(0.034, 0.078, 0.01), 0.042]], "zeiten": [0.20, 0.42, 0.64, 0.84]},
	"fischbroetchen": {"hoch": 0.190, "griff": 0.045, "dick": 0.032, "innen": Color("#e8d8b0"), "krume": Color("#d8b068"), "tiefe": 0.020,
		"bisse": [[Vector3(-0.016, 0.196, 0), 0.036], [Vector3(0.020, 0.176, 0), 0.040], [Vector3(-0.016, 0.144, 0), 0.042], [Vector3(0.018, 0.116, 0), 0.042]], "zeiten": [0.20, 0.42, 0.64, 0.84]},
	"mettigel": {"hoch": 0.130, "griff": 0.012, "dick": 0.050, "innen": Color("#f09a90"), "krume": Color("#e87870"), "tiefe": 0.016,
		"bisse": [[Vector3(-0.030, 0.128, 0), 0.042], [Vector3(0.034, 0.116, 0), 0.044], [Vector3(-0.030, 0.084, 0), 0.044], [Vector3(0.030, 0.070, 0), 0.044]], "zeiten": [0.20, 0.42, 0.64, 0.84]},
	"kippentorte": {"hoch": 0.150, "griff": 0.014, "dick": 0.040, "innen": Color("#6a3a20"), "krume": Color("#5a3018"), "tiefe": 0.020,
		"bisse": [[Vector3(-0.024, 0.150, 0.02), 0.040], [Vector3(0.028, 0.136, 0.02), 0.042], [Vector3(-0.022, 0.104, 0.02), 0.042], [Vector3(0.024, 0.080, 0.02), 0.042]], "zeiten": [0.20, 0.42, 0.64, 0.84]},
}


static func ist(art: String) -> bool:
	return MASSE.has(art)


## Netz zum Hinlegen und Werfen
static func netz(art: String) -> Mesh:
	return Handsachen.netze("gericht_" + art).matt
