class_name BackstagePlan
extends RefCounted
## Grundriss des Backstage als Zahlen (Pflichtenheft, Kapitel 14): Räume, Türen, Wände, Decken, Treppen.
## Wände entstehen von selbst an jeder Raumkante. Wo zwei Räume sich berühren, steht nur eine.

const DICK := 0.3
const DECKE := Color("#26222a")
const OBEN := 2.8

## flaeche, boden (Höhe), decke (lichte Höhe), wand, grund (Farbe des Bodens), klasse, klang, zeichen
const RAEUME := {
	"flur": {"flaeche": Rect2(0, -1.5, 11, 3), "decke": 3.2, "wand": Color("#666c74"), "grund": Color("#4a4a4c"), "klang": "schritt_beton", "zeichen": "tuer"},
	"automat": {"flaeche": Rect2(3, -3, 2, 1.5), "decke": 2.5, "wand": Color("#4e5a68"), "grund": Color("#4a4a4c"), "klang": "schritt_beton", "zeichen": "flasche"},
	"windfang": {"flaeche": Rect2(5.8, -3, 1.4, 1.5), "decke": 2.5, "wand": Color("#5a2c46"), "grund": Color("#4a2844"), "klang": "schritt_teppich", "zeichen": ""},
	"spinde": {"flaeche": Rect2(8, -3, 2, 1.5), "decke": 2.5, "wand": Color("#4a5048"), "grund": Color("#4a4a4c"), "klang": "schritt_beton", "zeichen": ""},
	"gang_west": {"flaeche": Rect2(0, -10, 2, 8.5), "decke": 3.0, "wand": Color("#3c4450"), "grund": Color("#3a3c42"), "klang": "schritt_gitter", "zeichen": "kabel"},
	"gang_nord": {"flaeche": Rect2(0, -12, 22, 2), "decke": 3.0, "wand": Color("#3c4450"), "grund": Color("#3a3c42"), "klang": "schritt_gitter", "zeichen": "kabel"},
	"gang_treppe": {"flaeche": Rect2(22, -12, 9, 2), "decke": 5.4, "wand": Color("#3c4450"), "grund": Color("#3a3c42"), "klang": "schritt_gitter", "zeichen": ""},
	"kabelboden": {"flaeche": Rect2(29, -10, 2, 2), "boden": OBEN, "decke": 2.6, "wand": Color("#54404a"), "grund": Color("#3a3034"), "klang": "schritt_holz", "zeichen": ""},
	"vip": {"flaeche": Rect2(2, -10, 9, 7), "decke": 3.5, "wand": Color("#5a2c46"), "grund": Color("#4a2844"), "klang": "schritt_teppich", "zeichen": "socke"},
	"kreuzung": {"flaeche": Rect2(11, -5, 10, 10), "decke": 5.2, "wand": Color("#54505c"), "grund": Color("#5a4632"), "klasse": Kulisse.HOLZ, "klang": "schritt_holz", "zeichen": "kopf"},
	"raucher": {"flaeche": Rect2(11, -10, 5, 5), "decke": 3.0, "wand": Color("#5c5648"), "grund": Color("#4a4640"), "klang": "schritt_asphalt", "zeichen": "zigarette"},
	"instrumente": {"flaeche": Rect2(16, -10, 5, 5), "decke": 3.0, "wand": Color("#4c4038"), "grund": Color("#4c3a2a"), "klasse": Kulisse.HOLZ, "klang": "schritt_holz", "zeichen": "note"},
	"kueche": {"flaeche": Rect2(1, 1.5, 10, 8), "decke": 3.2, "wand": Color("#8a8874"), "grund": Color("#8c8878"), "klasse": Kulisse.LACK, "klang": "schritt_fliesen", "zeichen": "essen"},
	"garderobe": {"flaeche": Rect2(11, 5, 10, 10), "decke": 3.8, "wand": Color("#6e4650"), "grund": Color("#5a4032"), "klang": "schritt_teppich", "zeichen": "stern"},
	"kostuem": {"flaeche": Rect2(21, 6, 8, 2), "decke": 2.8, "wand": Color("#4a3240"), "grund": Color("#4a2834"), "klang": "schritt_teppich", "zeichen": ""},
	"flur_ost": {"flaeche": Rect2(21, -1.5, 8, 3), "decke": 3.2, "wand": Color("#6a5450"), "grund": Color("#48444a"), "klang": "schritt_beton", "zeichen": ""},
	"klo": {"flaeche": Rect2(22, 1.5, 6, 4.5), "decke": 2.8, "wand": Color("#7c8c8a"), "grund": Color("#7a8482"), "klasse": Kulisse.LACK, "klang": "schritt_fliesen", "zeichen": "klo"},
	"lager": {"flaeche": Rect2(29, -8, 13, 16), "decke": 6.0, "wand": Color("#5e5848"), "grund": Color("#48443e"), "klang": "schritt_beton", "zeichen": "kiste"},
	"rampe": {"flaeche": Rect2(36, -11, 4, 3), "decke": 3.5, "wand": Color("#2c2a2c"), "grund": Color("#2a2828"), "klang": "schritt_beton", "zeichen": ""},
}

## name, von, nach, ort, breite, hoehe der Öffnung. laengs: liegt in einer Wand, die in x verläuft.
## blatt: "" heißt offener Durchgang. ab: Höhe des Bodens.
const TUEREN := [
	{"name": "gang", "a": "flur", "b": "gang_west", "ort": Vector2(1, -1.5), "breite": 1.2, "hoehe": 2.2, "laengs": true, "blatt": "blech"},
	{"name": "", "a": "flur", "b": "automat", "ort": Vector2(4, -1.5), "breite": 2.0, "hoehe": 2.4, "laengs": true, "blatt": ""},
	{"name": "", "a": "flur", "b": "windfang", "ort": Vector2(6.5, -1.5), "breite": 1.4, "hoehe": 2.4, "laengs": true, "blatt": ""},
	{"name": "vip", "a": "windfang", "b": "vip", "ort": Vector2(6.5, -3), "breite": 1.2, "hoehe": 2.2, "laengs": true, "blatt": "polster"},
	{"name": "", "a": "flur", "b": "spinde", "ort": Vector2(9, -1.5), "breite": 2.0, "hoehe": 2.4, "laengs": true, "blatt": ""},
	{"name": "", "a": "gang_west", "b": "gang_nord", "ort": Vector2(1, -10), "breite": 2.0, "hoehe": 3.0, "laengs": true, "blatt": ""},
	{"name": "", "a": "gang_nord", "b": "gang_treppe", "ort": Vector2(22, -11), "breite": 2.0, "hoehe": 3.0, "laengs": false, "blatt": ""},
	{"name": "vip_hinten", "a": "vip", "b": "gang_nord", "ort": Vector2(9.6, -10), "breite": 1.2, "hoehe": 2.2, "laengs": true, "blatt": "vorhang"},
	{"name": "raucher_hinten", "a": "raucher", "b": "gang_nord", "ort": Vector2(13.5, -10), "breite": 1.2, "hoehe": 2.2, "laengs": true, "blatt": "blech"},
	{"name": "", "a": "gang_treppe", "b": "kabelboden", "ort": Vector2(30, -10), "breite": 2.0, "hoehe": 2.4, "laengs": true, "blatt": "", "ab": OBEN},
	{"name": "steg", "a": "kabelboden", "b": "lager", "ort": Vector2(30, -8), "breite": 1.2, "hoehe": 2.2, "laengs": true, "blatt": "blech", "ab": OBEN},
	{"name": "", "a": "flur", "b": "kreuzung", "ort": Vector2(11, 0), "breite": 2.4, "hoehe": 2.8, "laengs": false, "blatt": ""},
	{"name": "", "a": "kreuzung", "b": "flur_ost", "ort": Vector2(21, 0), "breite": 2.4, "hoehe": 2.8, "laengs": false, "blatt": ""},
	{"name": "raucher", "a": "kreuzung", "b": "raucher", "ort": Vector2(13.5, -5), "breite": 1.2, "hoehe": 2.2, "laengs": true, "blatt": "blech"},
	{"name": "instrumente", "a": "kreuzung", "b": "instrumente", "ort": Vector2(18.5, -5), "breite": 1.2, "hoehe": 2.2, "laengs": true, "blatt": "holz"},
	{"name": "kueche_hinten", "a": "kreuzung", "b": "kueche", "ort": Vector2(11, 3.2), "breite": 1.2, "hoehe": 2.2, "laengs": false, "blatt": "schwing"},
	{"name": "kueche", "a": "flur", "b": "kueche", "ort": Vector2(4, 1.5), "breite": 1.2, "hoehe": 2.2, "laengs": true, "blatt": "schwing"},
	{"name": "garderobe", "a": "kreuzung", "b": "garderobe", "ort": Vector2(16, 5), "breite": 1.2, "hoehe": 2.2, "laengs": true, "blatt": "holz"},
	{"name": "schrank", "a": "garderobe", "b": "kostuem", "ort": Vector2(21, 7), "breite": 1.2, "hoehe": 2.2, "laengs": false, "blatt": "schrank"},
	{"name": "kostuem", "a": "kostuem", "b": "lager", "ort": Vector2(29, 7), "breite": 1.4, "hoehe": 2.2, "laengs": false, "blatt": "blech"},
	{"name": "klo", "a": "flur_ost", "b": "klo", "ort": Vector2(23.5, 1.5), "breite": 1.2, "hoehe": 2.2, "laengs": true, "blatt": "holz"},
	{"name": "klo_hinten", "a": "klo", "b": "kostuem", "ort": Vector2(26.5, 6), "breite": 1.2, "hoehe": 2.2, "laengs": true, "blatt": "holz"},
	{"name": "lager", "a": "flur_ost", "b": "lager", "ort": Vector2(29, 0), "breite": 1.8, "hoehe": 2.4, "laengs": false, "blatt": "blech"},
	{"name": "", "a": "lager", "b": "rampe", "ort": Vector2(38, -8), "breite": 1.4, "hoehe": 2.3, "laengs": true, "blatt": ""},
]
## Durchblicke in einer Wand, durch die niemand passt: ort, breite, ab, hoehe (Oberkante), laengs
const FENSTER := [
	{"a": "kueche", "b": "garderobe", "ort": Vector2(11, 7.5), "breite": 1.4, "ab": 1.05, "hoehe": 1.95, "laengs": false},
	{"a": "instrumente", "b": "gang_nord", "ort": Vector2(18.5, -10), "breite": 1.4, "ab": 1.3, "hoehe": 2.0, "laengs": true},
]
## Öffnung zum Bühneneingang in der Ostwand des Lagers. Dahinter liegt ein kleiner Platz, der noch zum Lager gehört.
const BUEHNE := {"raum": "lager", "ort": Vector2(42, 2.5), "breite": 3.0, "hoehe": 3.55, "laengs": false}
const ANBAU := Rect2(41.8, 1.0, 2.0, 3.0)
const BLATT := {"blech": Color("#4a5a50"), "holz": Color("#54453e"), "polster": Color("#6a2040"), "vorhang": Color("#7a2444"), "schwing": Color("#8a8f98"), "schrank": Color("#7a5a38")}


static func boden(raum: String) -> float:
	return RAEUME[raum].get("boden", 0.0)


static func mitte(tuer: Dictionary) -> Vector3:
	return Vector3(tuer.ort.x, tuer.get("ab", 0.0), tuer.ort.y)


## Böden, Wände, Decken und Türen. Gibt die Türen mit ihrem Namen zurück.
static func baue(zone: Node3D, bau: Bau) -> Dictionary:
	for name_: String in RAEUME:
		var r: Dictionary = RAEUME[name_]
		var f: Rect2 = r.flaeche
		if name_ != "gang_treppe":
			bau.boden(f.position, f.end, r.grund, boden(name_), r.get("klasse", -1))
		zone.add_child(Bau.klotz(Vector3(f.get_center().x, boden(name_) + r.decke, f.get_center().y), Vector3(f.size.x, 0.2, f.size.y), DECKE))
		bau.raum("raum." + name_, f.position, f.end, boden(name_), r.decke, r.zeichen)
	_hoehen(bau)
	for w: Dictionary in waende():
		var oeffnungen := []
		for o: Array in w.oeffnungen:
			oeffnungen.append([o[0], o[1], o[2]])
		var von := Vector2(w.a, w.linie) if w.laengs else Vector2(w.linie, w.a)
		var bis := Vector2(w.e, w.linie) if w.laengs else Vector2(w.linie, w.e)
		bau.wand(von, bis, w.hoch - w.ab, w.ton, oeffnungen, DICK, w.ab)
	for w: Dictionary in FENSTER:
		var g := Vector3(w.breite, w.ab, DICK) if w.laengs else Vector3(DICK, w.ab, w.breite)
		bau.kasten(Vector3(w.ort.x, 0, w.ort.y), g, RAEUME[w.a].wand)
	var tueren := {}
	for t: Dictionary in TUEREN:
		if t.blatt.is_empty():
			continue
		var blatt := Tuer.neu(mitte(t), t.breite, t.hoehe, 0.0 if t.laengs else 90.0, BLATT[t.blatt])
		blatt.name = "Tuer_" + t.name
		zone.add_child(blatt)
		tueren[t.name] = blatt
	return tueren


## Alles, was nicht auf Höhe 0 liegt: Treppen, Podest, Laufsteg
static func _hoehen(bau: Bau) -> void:
	var gitter := Color("#5a5e66")
	bau.boden(Vector2(22, -12), Vector2(28, -10), Color("#3a3c42"))
	bau.treppe(Vector3(23, 0, -11), Vector3(28, OBEN, -11), 1.7, gitter)
	bau.boden(Vector2(28, -12), Vector2(31, -10), gitter, OBEN)
	bau.sperre(Vector3(29.5, 0, -11), Vector3(3, 2.3, 1.7))
	bau.raum("raum.gang_oben", Vector2(28, -12), Vector2(31, -10), OBEN, 2.6)
	# Tills Podest: drei Stufen auf ganzer Breite
	bau.boden(Vector2(2, -10), Vector2(5.4, -3), Color("#3a2034"), 0.6)
	bau.treppe(Vector3(6.4, 0, -6.5), Vector3(5.4, 0.6, -6.5), 6.7, Color("#4a2844"))
	# Laufsteg im Lager mit einer Treppe an jedem Ende. Darunter bleibt es offen.
	bau.kasten(Vector3(35.5, OBEN - 0.2, -7.2), Vector3(13, 0.2, 1.6), gitter)
	bau.raum("raum.laufsteg", Vector2(29, -8), Vector2(42, -6.4), OBEN, 3.2)
	for x: float in [29.88, 41.12]:
		bau.treppe(Vector3(x, 0, -1.6), Vector3(x, OBEN, -6.4), 1.46, gitter)
		for i in 3:
			bau.sperre(Vector3(x, 0, -3.6 - i * 0.9), Vector3(1.4, 0.75 + i * 0.5, 0.9))
	gelaender(bau, Vector3(30.65, OBEN, -6.43), Vector3(40.35, OBEN, -6.43))
	for x: float in [30.65, 40.35]:
		gelaender(bau, Vector3(x, 0.1, -1.75), Vector3(x, OBEN, -6.4))


## Unsichtbare Sperre auf Hüfthöhe von a nach b, auch schräg an einer Treppe entlang
static func gelaender(bau: Bau, a: Vector3, b: Vector3) -> void:
	var weg := b - a
	var s := Bau.koerper(Vector3(0.06, 1.0, weg.length()))
	s.basis = Basis.looking_at(weg.normalized(), Vector3.UP)
	s.position = (a + b) / 2.0
	bau.fest.add_child(s)


## Alle Wände als gerade Stücke gleicher Höhe: laengs (läuft in x), linie, a, e, ab, hoch, ton, oeffnungen [Mitte, Breite, Höhe]
static func waende() -> Array[Dictionary]:
	var linien := {}
	for name_: String in RAEUME:
		var r: Dictionary = RAEUME[name_]
		var f: Rect2 = r.flaeche
		for k: Array in [[true, f.position.y, f.position.x, f.end.x], [true, f.end.y, f.position.x, f.end.x], [false, f.position.x, f.position.y, f.end.y], [false, f.end.x, f.position.y, f.end.y]]:
			var s := [k[0], k[1]]
			if not linien.has(s):
				linien[s] = []
			linien[s].append({"a": k[2], "e": k[3], "ab": boden(name_), "hoch": boden(name_) + r.decke, "ton": r.wand})
	var alle: Array[Dictionary] = []
	for s: Array in linien:
		var schnitte := []
		for k: Dictionary in linien[s]:
			for x: float in [k.a, k.e]:
				if not x in schnitte:
					schnitte.append(x)
		schnitte.sort()
		var letztes := {}
		for i in schnitte.size() - 1:
			var m: float = (schnitte[i] + schnitte[i + 1]) / 2.0
			var hier: Array = linien[s].filter(func(k: Dictionary) -> bool: return k.a < m and k.e > m)
			if hier.is_empty():
				letztes = {}
				continue
			var ab: float = hier.map(func(k: Dictionary) -> float: return k.ab).min()
			var hoch: float = hier.map(func(k: Dictionary) -> float: return k.hoch).max()
			if not letztes.is_empty() and letztes.ab == ab and letztes.hoch == hoch:
				letztes.e = schnitte[i + 1]
				continue
			letztes = {"laengs": s[0], "linie": s[1], "a": schnitte[i], "e": schnitte[i + 1], "ab": ab, "hoch": hoch, "ton": hier[0].ton}
			alle.append(letztes)
	var fertig: Array[Dictionary] = []
	for w in alle:
		var unten := []
		var oben := []
		for t: Dictionary in TUEREN:
			if t.laengs != w.laengs or (t.ort.y if t.laengs else t.ort.x) != w.linie:
				continue
			var m: float = t.ort.x if t.laengs else t.ort.y
			if m > w.a and m < w.e:
				(oben if t.get("ab", 0.0) > w.ab else unten).append([m, t.breite, t.hoehe])
		for t: Dictionary in FENSTER:
			var m: float = t.ort.x if t.laengs else t.ort.y
			if t.laengs == w.laengs and (t.ort.y if t.laengs else t.ort.x) == w.linie and m > w.a and m < w.e:
				unten.append([m, t.breite, t.hoehe])
		if not w.laengs and w.linie == BUEHNE.ort.x and BUEHNE.ort.y > w.a and BUEHNE.ort.y < w.e:
			unten.append([BUEHNE.ort.y, BUEHNE.breite, BUEHNE.hoehe])
		# In den Ecken stoßen die Wände aneinander, sonst fehlt dort ein Würfel
		if not alle.any(func(v: Dictionary) -> bool: return v.laengs == w.laengs and v.linie == w.linie and v.e == w.a):
			w.a -= DICK / 2.0 - 0.01
		if not alle.any(func(v: Dictionary) -> bool: return v.laengs == w.laengs and v.linie == w.linie and v.a == w.e):
			w.e += DICK / 2.0 - 0.01
		if oben.is_empty():
			w.oeffnungen = unten
			fertig.append(w)
			continue
		var u := w.duplicate()
		u.hoch = OBEN
		u.oeffnungen = unten
		w.ab = OBEN
		w.oeffnungen = oben
		fertig.append(u)
		fertig.append(w)
	return fertig


## Raum an dieser Stelle, auf der passenden Höhe. Leer heißt: keiner.
static func raum_bei(ort: Vector3) -> String:
	for name_: String in RAEUME:
		var r: Dictionary = RAEUME[name_]
		if r.flaeche.has_point(Vector2(ort.x, ort.z)) and ort.y > boden(name_) - 0.9 and ort.y < boden(name_) + r.decke:
			return name_
	if ANBAU.has_point(Vector2(ort.x, ort.z)) and ort.y > -0.9 and ort.y < BUEHNE.hoehe:
		return BUEHNE.raum
	return ""
