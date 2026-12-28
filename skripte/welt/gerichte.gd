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
	return Kulisse.hole("gericht_" + art, 81, baue(art)).matt


static func baue(art: String) -> Callable:
	return {"sockengurke": _sockengurke, "keule": _keule, "trittburger": _trittburger, "fischbroetchen": _fischbroetchen, "mettigel": _mettigel, "kippentorte": _kippentorte}[art]


## Gewürzgurke in einer getragenen Tennissocke
static func _sockengurke(k: Kulisse) -> void:
	k.streuung = 0.06
	k.belag = Kulisse.LACK
	k.drehteil(Vector3(0, 0.03, 0), [[0.0, 0.018], [0.05, 0.024], [0.10, 0.026], [0.145, 0.023], [0.166, 0.014], [0.175, 0.004]], Color("#5e8a2a"), 9)
	for i in 22:
		var h := 0.115 + k.zufall.randf() * 0.075
		var r := 0.0245 - maxf(h - 0.165, 0.0) * 0.4
		k.kugel(Vector3.UP * h + Vector3(sin(i * 2.4), 0, cos(i * 2.4)) * r, 0.0042, Color("#86b040"), 5)
	k.belag = Kulisse.STOFF
	k.drehteil(Vector3.ZERO, [[0.0, 0.010], [0.008, 0.024], [0.04, 0.028], [0.085, 0.030], [0.108, 0.033], [0.110, 0.028]], Color("#e8e4d4"), 10)
	for h: float in [0.074, 0.090]:
		k.drehteil(Vector3(0, h, 0), [[0.0, 0.0312], [0.008, 0.0325]], Color("#c4262c") if h < 0.08 else Color("#2a4a9a"), 10)
	# Fußteil hängt vorn herunter, mit Loch und Fleck
	k.drehteil(Vector3(0, 0.016, 0.018), [[0.0, 0.020], [0.030, 0.022], [0.052, 0.016], [0.060, 0.004]], Color("#d8d2bc"), 8, Basis(Vector3.RIGHT, 1.35))
	k.kugel(Vector3(0.0, 0.028, 0.074), 0.010, Color("#e8b090"), 6)
	k.kugel(Vector3(0.018, 0.040, 0.024), 0.010, Color("#b8a468"), 6)


## Keule mit einem Pflaster dran, jemand war schon dabei
static func _keule(k: Kulisse) -> void:
	k.streuung = 0.08
	k.belag = Kulisse.PUTZ
	k.drehteil(Vector3.ZERO, [[0.0, 0.010], [0.01, 0.012], [0.07, 0.008], [0.09, 0.010]], Color("#f2ead8"), 7)
	for s: float in [-1.0, 1.0]:
		k.kugel(Vector3(s * 0.009, 0.004, 0), 0.011, Color("#f2ead8"), 6)
	k.belag = Kulisse.LACK
	k.drehteil(Vector3(0, 0.076, 0), [[0.0, 0.012], [0.02, 0.028], [0.06, 0.046], [0.09, 0.048], [0.112, 0.034], [0.124, 0.010]], Color("#b8641e"), 10)
	for i in 16:
		var w := i * 2.4
		var h := 0.105 + k.zufall.randf() * 0.075
		k.kugel(Vector3(sin(w) * 0.041, h, cos(w) * 0.041), 0.009, [Color("#d88a34"), Color("#8a4212"), Color("#c87426")][i % 3], 5)
	# Angebissen, das helle Fleisch schaut heraus
	k.kugel(Vector3(0.030, 0.150, 0.026), 0.024, Color("#f4dcc0"), 7)
	k.kugel(Vector3(0.036, 0.136, 0.028), 0.016, Color("#e8c4a0"), 6)
	k.quader(Vector3(-0.016, 0.132, 0.046), Vector3(0.036, 0.013, 0.004), Color("#e0b088"), 0.002, 24.0)
	k.quader(Vector3(-0.014, 0.134, 0.0485), Vector3(0.012, 0.010, 0.002), Color("#f4ecdc"), 0.0, 24.0)


## Jemand ist draufgetreten: platt, mit Sohlenabdruck, die Soße quillt heraus
static func _trittburger(k: Kulisse) -> void:
	k.streuung = 0.06
	k.lage = Transform3D(Basis(Vector3.RIGHT, PI / 2.0), Vector3(0, 0.066, -0.026))
	k.belag = Kulisse.PUTZ
	k.drehteil(Vector3.ZERO, [[0.0, 0.050], [0.010, 0.060]], Color("#c88a44"), 12)
	k.belag = Kulisse.LEDER
	k.drehteil(Vector3(0.004, 0.010, 0), [[0.0, 0.064], [0.012, 0.063]], Color("#5a3018"), 12)
	k.belag = Kulisse.LACK
	for i in 9:
		var w := i * 0.70
		k.kugel(Vector3(cos(w) * 0.058, 0.017, sin(w) * 0.058), 0.010 + 0.004 * (i % 3), [Color("#d8302a"), Color("#f2c028"), Color("#6cc04a")][i % 3], 6)
	k.drehteil(Vector3(-0.003, 0.022, 0), [[0.0, 0.066], [0.003, 0.062]], Color("#ffc63a"), 4)
	k.drehteil(Vector3(0, 0.025, 0), [[0.0, 0.058], [0.004, 0.066]], Color("#7ac048"), 9)
	k.belag = Kulisse.PUTZ
	k.drehteil(Vector3(0, 0.029, 0), [[0.0, 0.060], [0.012, 0.058], [0.020, 0.040], [0.022, 0.010]], Color("#d89a4c"), 12)
	k.lage = Transform3D.IDENTITY
	# Abdruck einer Turnschuhsohle
	for i in 6:
		k.quader(Vector3(-0.004 + i * 0.002, 0.028 + i * 0.0135, 0.0262), Vector3(0.050 - absf(i - 2.0) * 0.005, 0.006, 0.003), Color("#3a2c26"), 0.0, -8.0)
	for i in 9:
		k.kugel(Vector3(k.zufall.randf_range(-0.045, 0.045), k.zufall.randf_range(0.03, 0.11), 0.017), 0.003, Color("#f4e8c0"), 4)


## Von gestern: Der Hering schaut oben heraus und hat noch Augen
static func _fischbroetchen(k: Kulisse) -> void:
	k.streuung = 0.06
	k.belag = Kulisse.LACK
	k.drehteil(Vector3(0, 0.020, 0), [[0.0, 0.010], [0.03, 0.024], [0.10, 0.028], [0.145, 0.022], [0.172, 0.006]], Color("#8aa0b0"), 8, Basis.IDENTITY.scaled(Vector3(1.0, 1.0, 0.5)))
	k.drehteil(Vector3(0.012, 0.060, 0), [[0.0, 0.010], [0.05, 0.018], [0.10, 0.006]], Color("#d0dce0"), 7, Basis.IDENTITY.scaled(Vector3(1.0, 1.0, 0.62)))
	for s: float in [-1.0, 1.0]:
		k.kugel(Vector3(-0.004, 0.172, s * 0.008), 0.0068, Color("#f8f4e4"), 7)
		k.kugel(Vector3(-0.004, 0.173, s * 0.0132), 0.0034, Color("#1a1a1e"), 6)
	for s: float in [-1.0, 1.0]:
		k.dreieck(Vector3(0, 0.022, 0), Vector3(s * 0.034, -0.010, 0.004), Vector3(s * 0.006, 0.0, 0.004), Color("#6a8090"))
		k.dreieck(Vector3(0, 0.022, 0), Vector3(s * 0.006, 0.0, 0.004), Vector3(s * 0.034, -0.010, 0.004), Color("#6a8090"))
	k.belag = Kulisse.PUTZ
	for s: float in [-1.0, 1.0]:
		k.drehteil(Vector3(0, 0.024, s * 0.020), [[0.0, 0.010], [0.014, 0.030], [0.060, 0.036], [0.105, 0.032], [0.122, 0.014]], Color("#d8a050") if s > 0.0 else Color("#c08a40"), 9, Basis.IDENTITY.scaled(Vector3(1.0, 1.0, 0.55)))
	k.belag = Kulisse.LACK
	for i in 5:
		k.kugel(Vector3(-0.032 + i * 0.016, 0.142 + 0.006 * (i % 2), 0.012), 0.008, [Color("#f4eef8"), Color("#6aa838")][i % 2], 6)
	# Grüner Pelz am Rand
	k.belag = Kulisse.STOFF
	for p: Vector2 in [Vector2(-0.018, 0.070), Vector2(0.016, 0.100), Vector2(0.022, 0.056)]:
		k.kugel(Vector3(p.x, p.y, 0.036), 0.009, Color("#6a9a78"), 6)


## Igel aus Mett mit Salzstangen und Olivenaugen
static func _mettigel(k: Kulisse) -> void:
	k.streuung = 0.10
	k.belag = Kulisse.PUTZ
	k.drehteil(Vector3.ZERO, [[0.0, 0.052], [0.006, 0.056], [0.010, 0.050]], Color("#e8e2d4"), 12)
	k.belag = Kulisse.LACK
	k.drehteil(Vector3(0, 0.010, 0), [[0.0, 0.046], [0.020, 0.054], [0.055, 0.050], [0.085, 0.034], [0.100, 0.010]], Color("#e0685c"), 11)
	for i in 26:
		var w := i * 2.4
		var h := 0.018 + k.zufall.randf() * 0.078
		var r := 0.052 - maxf(h - 0.050, 0.0) * 0.55
		k.kugel(Vector3(sin(w) * r, h, cos(w) * r), 0.008, [Color("#f08a7c"), Color("#c8483e"), Color("#f4c4b8")][i % 3], 5)
	# Schnauze und Augen nach vorn
	k.drehteil(Vector3(0, 0.040, 0.044), [[0.0, 0.024], [0.022, 0.012], [0.030, 0.004]], Color("#e87a6c"), 8, Basis(Vector3.RIGHT, PI / 2.0))
	k.kugel(Vector3(0, 0.042, 0.076), 0.008, Color("#2a2420"), 6)
	for s: float in [-1.0, 1.0]:
		k.kugel(Vector3(s * 0.020, 0.062, 0.048), 0.0085, Color("#5a7a2a"), 7)
		k.kugel(Vector3(s * 0.021, 0.063, 0.0555), 0.004, Color("#c8302a"), 5)
	k.belag = Kulisse.PUTZ
	for i in 20:
		var w := PI * 0.32 + (i % 7) * PI * 1.36 / 6.0
		var h := 0.045 + (i / 7) * 0.024
		var a := Vector3(sin(w) * 0.040, h, cos(w) * 0.040)
		k.rohr(a, a + (Vector3(sin(w), 0.75, cos(w))).normalized() * 0.046, 0.0026, Color("#9a5a24"), 5)


## Geburtstagstorte, als Kerze steckt eine Kippe drin
static func _kippentorte(k: Kulisse) -> void:
	k.streuung = 0.05
	k.belag = Kulisse.PUTZ
	var keil := func(y: float, h: float, ton: Color) -> void:
		var v := [Vector2(-0.040, -0.040), Vector2(0.040, -0.040), Vector2(0.006, 0.062), Vector2(-0.006, 0.062)]
		for i in 4:
			var a: Vector2 = v[i]
			var b: Vector2 = v[(i + 1) % 4]
			k.viereck(Vector3(b.x, y, b.y), Vector3(a.x, y, a.y), Vector3(a.x, y + h, a.y), Vector3(b.x, y + h, b.y), ton)
		k.viereck(Vector3(v[3].x, y + h, v[3].y), Vector3(v[2].x, y + h, v[2].y), Vector3(v[1].x, y + h, v[1].y), Vector3(v[0].x, y + h, v[0].y), ton.lightened(0.05))
	k.drehteil(Vector3.ZERO, [[0.0, 0.056], [0.005, 0.060]], Color("#e8e2d4"), 12)
	keil.call(0.005, 0.028, Color("#6a3a20"))
	keil.call(0.033, 0.012, Color("#f8b8d0"))
	keil.call(0.045, 0.028, Color("#6a3a20"))
	keil.call(0.073, 0.012, Color("#f8b8d0"))
	keil.call(0.085, 0.016, Color("#fff4e4"))
	k.belag = Kulisse.LACK
	for p: Vector3 in [Vector3(-0.026, 0.104, -0.026), Vector3(0.026, 0.104, -0.026), Vector3(0, 0.104, -0.030)]:
		k.drehteil(p - Vector3.UP * 0.004, [[0.0, 0.015], [0.010, 0.013], [0.020, 0.005], [0.024, 0.001]], Color("#fff4e4"), 7)
	k.kugel(Vector3(0.0, 0.112, 0.010), 0.011, Color("#c81e34"), 7)
	# Die Kippe, schief hineingesteckt, die Asche fällt gleich ab
	var schief := Basis(Vector3.BACK, -0.24)
	k.drehteil(Vector3(-0.012, 0.100, -0.006), [[0.0, 0.0052], [0.016, 0.0052]], Color("#d8903c"), 7, schief)
	k.drehteil(Vector3(-0.012, 0.100, -0.006) + schief.y * 0.016, [[0.0, 0.0050], [0.024, 0.0050]], Color("#f4f0e8"), 7, schief)
	k.drehteil(Vector3(-0.012, 0.100, -0.006) + schief.y * 0.040, [[0.0, 0.0054], [0.004, 0.0050]], Color("#ff6a20"), 7, schief)
	k.drehteil(Vector3(-0.012, 0.100, -0.006) + schief.y * 0.044, [[0.0, 0.0050], [0.010, 0.0030]], Color("#8a8684"), 7, schief)
	for i in 12:
		k.kasten(Vector3(k.zufall.randf_range(-0.024, 0.024), 0.1025, k.zufall.randf_range(-0.030, 0.030)), Vector3(0.007, 0.002, 0.002), [Color("#e83a5a"), Color("#3aa0e8"), Color("#f2c028"), Color("#5ac84a")][i % 4], Basis(Vector3.UP, i * 1.1))
