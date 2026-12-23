class_name Leuchtschild
extends Node3D
## Neonschild über der Tür: rostige Tafel, Leuchtbuchstaben in dunklen Kästen, Neonrand mit Defekt.
## Nichts hängt am heutigen Namen, jeder Text wird auf BREITE x HOEHE eingepasst.
## Steht ein 's im Namen, ist genau dieses Stück abgerutscht und baumelt unter der Tafel.

const PINK := Color("#ff3fae")
const TUERKIS := Color("#2fe6d8")
const BLECH := Color("#3b3340")
const KASTEN := Color("#221a28")
## Platz für die Buchstaben in Metern
const BREITE := 12.4
const HOEHE := 1.06
const RAND := Vector2(0.62, 0.36)
const VORN := 0.10

var text := ""
var masse := {}
## Außenmaß der Tafel in Metern
var tafel := Vector2.ZERO
## Stelle des Buchstabens, der fast tot ist: der zweite der beiden mittleren
var defekt := 0
## Das lose 's, sonst null
var lose: Baumelt
var _haengt := 0.0


## haengt ist der Abstand von der Mitte des Schilds nach oben bis zum Vordach, 0 ohne Aufhängung
static func neu(text_: String, haengt := 0.0) -> Leuchtschild:
	var l := Leuchtschild.new()
	l._haengt = haengt
	l.text = text_.strip_edges()
	l._baue()
	return l


func _baue() -> void:
	var schrift := Flaechen.schrift("titel")
	masse = Schriftzug.setze(text, schrift, BREITE, HOEHE)
	tafel = Vector2(maxf(masse.breite, 1.2), HOEHE) + RAND
	var stellen: Array = masse.stellen
	defekt = stellen.size() / 2
	var ab := _loses_stueck(stellen)
	if ab >= 0:
		# Der tote Buchstabe rückt weiter, sonst fehlt an einer Stelle zu viel
		defekt = mini(ab + 6, stellen.size() - 2)
	var dunkel := Schriftzug.new(hash(text))
	var hell := Schriftzug.new(5)
	var tot := Schriftzug.new(6)
	_tafel(dunkel)
	_rand(dunkel, hell, tot)
	var weg := Schriftzug.new(8)
	var weg_hell := Schriftzug.new(9)
	for i in stellen.size():
		var s: Dictionary = stellen[i]
		var ist_lose := ab >= 0 and i in [ab, ab + 1]
		var kipp := deg_to_rad(dunkel.zufall.randf_range(-1.6, 1.6))
		if i == mini(defekt + 2, stellen.size() - 1) and i != defekt:
			kipp = deg_to_rad(-6.0)
		var breit: float = schrift.get_string_size(s.zeichen, HORIZONTAL_ALIGNMENT_LEFT, -1, Schriftzug.EM).x * masse.em / Schriftzug.EM
		# Gedreht wird um die Mitte des Buchstabens
		var mitte := Vector3(s.x + breit / 2.0 - masse.mitte.x, dunkel.zufall.randf_range(-0.012, 0.012), VORN)
		var lage := Transform3D(Basis(Vector3.BACK, kipp), mitte) * Transform3D(Basis.IDENTITY, Vector3(-breit / 2.0, -masse.mitte.y, 0))
		if ist_lose:
			_luecke(dunkel, Vector2(mitte.x, 0), breit, s.zeichen, schrift, lage)
			continue
		dunkel.buchstabe(s.zeichen, schrift, masse.em, 0.12, lage, KASTEN, KASTEN.lerp(Schriftzug.ROST, 0.25 if i % 3 else 0.6), 0.6)
		var ton := PINK.darkened(dunkel.zufall.randf_range(0.0, 0.14))
		(tot if i == defekt else hell).buchstabe(s.zeichen, schrift, masse.em, 0.03, lage.translated(Vector3(0, 0, 0.065)), ton, ton.darkened(0.45))
	add_child(dunkel.knoten("Farbe", true))
	add_child(hell.knoten("Leuchten"))
	var k := tot.knoten("Leuchten")
	add_child(k)
	if ab >= 0:
		_haenge(weg, weg_hell, stellen, ab, schrift)
	add_child(Flackern.neu(k, 0.55, 1.15, Vector2(3.0, 7.0)))


## Stelle des Apostrophs, wenn dahinter ein s steht, sonst -1
static func _loses_stueck(stellen: Array) -> int:
	for i in stellen.size() - 1:
		if stellen[i].zeichen in ["'", "’"] and stellen[i + 1].zeichen in ["s", "S"]:
			return i
	return -1


## Was an der alten Stelle bleibt: heller Abdruck, Löcher und Laschen
func _luecke(s: Schriftzug, ort: Vector2, breit: float, zeichen: String, schrift: Font, lage: Transform3D) -> void:
	s.buchstabe(zeichen, schrift, masse.em, 0.004, lage.translated(Vector3(0, 0, 0.024 - VORN)), Color("#6f6276"), Color("#6f6276"), 0.4)
	for y: float in [-0.28, 0.3]:
		s.klecks(ort + Vector2(breit * 0.1, y * HOEHE), Vector2(0.05, 0.045), 0.03, Color("#120e14"), 7)
	s.schliere(ort + Vector2(0, -0.3 * HOEHE), 0.03, 0.22, 0.029, Schriftzug.ROST)


## Das 's hängt schief an zwei Kabeln unter der Tafel
func _haenge(dunkel: Schriftzug, hell: Schriftzug, stellen: Array, ab: int, schrift: Font) -> void:
	var breit: float = schrift.get_string_size("s" if stellen[ab + 1].zeichen == "s" else "S", HORIZONTAL_ALIGNMENT_LEFT, -1, Schriftzug.EM).x * masse.em / Schriftzug.EM
	var links: float = stellen[ab].x
	var rechts: float = stellen[ab + 1].x + breit
	var mitte := (links + rechts) / 2.0
	var kabel := Schriftzug.new(10)
	var lang := tafel.y / 2.0 + 0.16
	for i in 2:
		var s: Dictionary = stellen[ab + i]
		# Der Apostroph kippt weiter weg als das s, bleibt aber daneben
		var schief := Transform3D(Basis(Vector3.BACK, deg_to_rad([-14.0, 0.0][i])), Vector3([-0.10, 0.0][i], [-0.07, 0.0][i], 0))
		var lage := schief * Transform3D(Basis.IDENTITY, Vector3(s.x - mitte, -masse.mitte.y, 0))
		dunkel.buchstabe(s.zeichen, schrift, masse.em, 0.12, lage, KASTEN, KASTEN.lerp(Schriftzug.ROST, 0.6), 0.6)
		hell.buchstabe(s.zeichen, schrift, masse.em, 0.03, lage.translated(Vector3(0, 0, 0.065)), PINK, PINK.darkened(0.45))
	var teil := Node3D.new()
	teil.add_child(dunkel.knoten("Farbe", true))
	teil.add_child(hell.knoten("Leuchten"))
	teil.position = Vector3(0, -lang - HOEHE / 2.0, 0)
	teil.rotation.z = deg_to_rad(-19.0)
	# Kabel laufen von der alten Stelle über den Rand der Tafel nach unten
	kabel.kabel(Vector3(-0.06, 0.1, 0), Vector3(-0.24, -lang - 0.12, 0), 0.02, Color("#141016"), 0.02)
	kabel.kabel(Vector3(0.12, 0.05, 0), Vector3(0.2, -lang - 0.22, 0), 0.03, Color("#8a2a2a"), 0.016)
	kabel.kabel(Vector3(0.2, -0.05, 0), Vector3(0.62, -lang + 0.1, 0.05), 0.05, Color("#c9a02c"), 0.013)
	lose = Baumelt.neu(teil, kabel.knoten("Farbe"), lang, Vector3(rechts - links + 0.3, HOEHE + 0.2, 0.4))
	lose.position = Vector3(mitte - masse.mitte.x, 0, 0.17)
	add_child(lose)


## Mehrere Bleche nebeneinander, mit Schrauben, Rost und Schlieren
func _tafel(s: Schriftzug) -> void:
	var h := tafel / 2.0
	var n := maxi(2, roundi(tafel.x / 1.4))
	var b := tafel.x / n
	for i in n:
		var x := -h.x + b * (i + 0.5)
		var schief := Basis(Vector3.BACK, deg_to_rad(s.zufall.randf_range(-0.5, 0.5)))
		var ton := BLECH.lerp(Color("#4d4650"), s.zufall.randf())
		s.kasten(Vector3(x, 0, 0), Vector3(b - 0.012, tafel.y, 0.03), ton, schief)
		for e: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]:
			var o := Vector2(x, 0) + e * Vector2(b / 2.0 - 0.07, h.y - 0.05)
			if s.zufall.randf() < 0.75:
				s.schliere(o, 0.02, s.zufall.randf_range(0.12, 0.35) if e.y > 0 else 0.04, 0.018, Schriftzug.TIEFER_ROST)
			s.schraube(o, 0.02)
		# Rost von unten, Wasser von oben
		s.rostrand(Vector2(x - b / 2.0 + 0.01, -h.y + 0.01), Vector2(x + b / 2.0 - 0.01, -h.y + 0.01), Vector2(0, 0.13), 0.0185)
		s.rostrand(Vector2(x - b / 2.0 + 0.01, -h.y + 0.01), Vector2(x + b / 2.0 - 0.01, -h.y + 0.01), Vector2(0, 0.06), 0.0195, Schriftzug.TIEFER_ROST)
		for j in 3:
			s.schliere(Vector2(x + s.zufall.randf_range(-0.45, 0.45) * b, h.y - 0.01), s.zufall.randf_range(0.015, 0.05), s.zufall.randf_range(0.3, 0.95) * tafel.y, 0.0165, ton.lightened(0.14) if j else Color("#6d4a3a"))
		if s.zufall.randf() < 0.6:
			s.rost(Vector2(x + s.zufall.randf_range(-0.4, 0.4) * b, s.zufall.randf_range(-0.3, 0.4) * tafel.y), Vector2(0.11, 0.07), 0.0205)
	# Halterungen zur Wand und nach oben
	for x: float in [-h.x * 0.72, h.x * 0.72]:
		s.kasten(Vector3(x, h.y + 0.05, -0.01), Vector3(0.07, 0.16, 0.05), Color("#4a4450"))
		s.kasten(Vector3(x, -h.y - 0.03, -0.01), Vector3(0.07, 0.12, 0.05), Color("#4a4450"))
	if _haengt > 0.0:
		for x: float in [-1.0, 1.0]:
			var oben := x * minf(h.x * 0.8, 2.2)
			s.kasten(Vector3(oben, h.y + 0.03, 0.05), Vector3(0.12, 0.08, 0.1), Color("#4a4450"))
			s.rohr(Vector3(oben, h.y, 0.08), Vector3(oben + x * 0.05, _haengt, 0.14), 0.016, Schriftzug.TIEFER_ROST.lerp(Color("#57505c"), 0.5))
	# Trafo mit Kabeln zu den Buchstaben
	var t := Vector3(h.x + 0.16, 0.05, 0.03)
	s.kasten(t, Vector3(0.22, 0.34, 0.16), Color("#6a666c"))
	s.kasten(t + Vector3(0, 0.05, 0.082), Vector3(0.12, 0.09, 0.006), Color("#c9a02c"))
	s.kabel(t + Vector3(0, -0.17, 0), Vector3(h.x - 0.5, -h.y - 0.01, 0.03), 0.10, KASTEN, 0.014)
	s.kabel(Vector3(h.x - 0.5, -h.y - 0.01, 0.03), Vector3(h.x * 0.3, -h.y + 0.01, 0.03), 0.07, KASTEN, 0.012)
	s.kabel(Vector3(-h.x * 0.45, -h.y + 0.01, 0.03), Vector3(-h.x + 0.3, -h.y - 0.01, 0.03), 0.09, KASTEN, 0.012)
	s.rohr(Vector3(-h.x + 0.3, -h.y, 0.03), Vector3(-h.x + 0.33, -h.y - 0.28, 0.05), 0.012, KASTEN, 4)
	s.rohr(Vector3(-h.x + 0.33, -h.y - 0.28, 0.05), Vector3(-h.x + 0.33, -h.y - 0.32, 0.05), 0.006, Color("#c4742e"), 4)


## Neonrohr rund um die Tafel in kurzen Stücken. Rechts unten ist es kaputt.
func _rand(dunkel: Schriftzug, hell: Schriftzug, tot: Schriftzug) -> void:
	var h := tafel / 2.0 - Vector2(0.07, 0.07)
	var ecken := [Vector2(-h.x, -h.y), Vector2(h.x, -h.y), Vector2(h.x, h.y), Vector2(-h.x, h.y)]
	for i in 4:
		var a: Vector2 = ecken[i]
		var b: Vector2 = ecken[(i + 1) % 4]
		var weg := (b - a).normalized()
		a += weg * 0.05
		b -= weg * 0.05
		var n := maxi(1, roundi(a.distance_to(b) / 0.8))
		for j in n:
			var p := a.lerp(b, float(j) / n) + weg * 0.018
			var q := a.lerp(b, float(j + 1) / n) - weg * 0.018
			var von := Vector3(p.x, p.y, 0.075)
			var bis := Vector3(q.x, q.y, 0.075)
			dunkel.kasten(von, Vector3(0.05, 0.05, 0.09), Color("#1a161e"))
			if i == 0 and j == n - 2:
				# Bruchstelle: zwei Stummel, das lose Ende hängt herunter
				dunkel.rohr(von, von.lerp(bis, 0.3), 0.017, Color("#56706e"))
				dunkel.rohr(von.lerp(bis, 0.72), bis, 0.017, Color("#56706e"))
				dunkel.rohr(von.lerp(bis, 0.72), von.lerp(bis, 0.6) + Vector3(0, -0.16, 0.02), 0.015, Color("#6d8a87"))
			elif i == 0 and j == n - 1 or i == 1 and j == 0:
				tot.rohr(von, bis, 0.019, TUERKIS)
			else:
				hell.rohr(von, bis, 0.019, TUERKIS.darkened(dunkel.zufall.randf_range(0.0, 0.1)))
