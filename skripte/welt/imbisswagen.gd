class_name Imbisswagen
extends Node3D
## Alter Kastenwagen mit Verkaufsklappe. Schild und Speisekarte kommen aus der Textdatei.
## Verkauft wird nach Westen (-x), das Fahrerhaus steht im Norden (-z).

const SCHILD := Vector2(4.5, 0.62)
const KARTE := Vector2(1.04, 0.86)
const CREME := Color("#d2c4a4")
const SCHRIFTROT := Color("#a52c22")

var roehre: MeshInstance3D
var schriftmasse := {}
var winge: Winge


## Stellt den Wagen samt Kollision auf. ort ist die Mitte des Kastens am Boden.
static func neu(bau: Bau, ort: Vector3) -> Imbisswagen:
	var w := Imbisswagen.new()
	w.position = ort
	w.add_child(Sache.hole_netz("imbisswagen"))
	w.roehre = Sache.hole_netz("imbiss_roehre")
	w.roehre.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	w.add_child(w.roehre)
	w._schild(Texte.alle("schild.imbiss")[0])
	w._karte(Texte.alle("schild.imbiss")[1])
	bau.zone.add_child(w)
	# Kasten, Fahrerhaus, Theke, Gasflasche
	for k: Array in [[Vector3.ZERO, Vector3(2.4, 2.8, 5.0)], [Vector3(0, 0, -3.42), Vector3(2.24, 2.3, 1.84)], [Vector3(-1.44, 0, -0.2), Vector3(0.48, 1.15, 2.84)], [Vector3(-0.92, 0, 2.75), Vector3(0.36, 0.7, 0.5)]]:
		bau.sperre(ort + k[0], k[1])
	# Unter der Klappe, damit Theke, Karte und Gäste davor hell werden
	var l := bau.licht(ort + Vector3(-1.95, 1.95, 0.1), Color("#ffdf90"), 2.2, 8.0)
	var innen := bau.licht(ort + Vector3(0.1, 1.95, 0), Color("#ffe6a8"), 1.6, 3.2)
	w.add_child(Flackern.neu(w.roehre, 1.25, 0.3, Vector2(5.0, 12.0), l))
	innen.light_specular = 0.2
	w.winge = Winge.neu()
	w.winge.position = Vector3(0.0, 0.46, -0.02)
	w.add_child(w.winge)
	return w


## Bemalte Bretter über der Klappe, darauf Buchstaben aus Blech. Einer hängt nur noch an einem Nagel.
func _schild(text: String) -> void:
	var s := Schriftzug.new(hash(text))
	var h := SCHILD / 2.0
	for i in 3:
		var y := -h.y + SCHILD.y * (i + 0.5) / 3.0
		var lang := SCHILD.x + s.zufall.randf_range(-0.06, 0.06)
		var ton := CREME.darkened(s.zufall.randf_range(0.0, 0.12))
		s.kasten(Vector3(s.zufall.randf_range(-0.02, 0.02), y, 0), Vector3(lang, SCHILD.y / 3.0 - 0.008, 0.035), ton, Basis(Vector3.BACK, deg_to_rad(s.zufall.randf_range(-0.35, 0.35))))
		# Farbe blättert an den Enden und entlang der Fugen ab, darunter graues Holz
		for e: float in [-1.0, 1.0]:
			s.rostrand(Vector2(e * (lang / 2.0 - 0.03), y - 0.09), Vector2(e * (lang / 2.0 - 0.03), y + 0.09), Vector2(-e * 0.14, 0), 0.019, Color("#7d6a56"), 0.05)
		for j in 5:
			s.klecks(Vector2(s.zufall.randf_range(-h.x, h.x) * 0.95, y - 0.085), Vector2(s.zufall.randf_range(0.05, 0.2), 0.022), 0.0195, Color("#8a7763"))
	for x: float in [-h.x + 0.35, -0.6, 0.75, h.x - 0.3]:
		s.kasten(Vector3(x, -0.18, -0.035), Vector3(0.05, SCHILD.y + 0.42, 0.04), Color("#5e4a44"))
		s.schraube(Vector2(x, h.y - 0.07), 0.021, 0.016)
		s.schliere(Vector2(x, h.y - 0.08), 0.012, 0.2, 0.0185, Color("#9a6a42"))
		s.schraube(Vector2(x, -h.y + 0.07), 0.021, 0.016)
	var schrift := Flaechen.schrift("blase")
	schriftmasse = Schriftzug.setze(text, schrift, SCHILD.x - 0.42, SCHILD.y - 0.16)
	var stellen: Array = schriftmasse.stellen
	var lose := roundi(stellen.size() * 0.62)
	var grund := Transform3D(Basis.IDENTITY, Vector3(-schriftmasse.mitte.x, -schriftmasse.mitte.y, 0))
	for i in stellen.size():
		var st: Dictionary = stellen[i]
		var platz := grund.translated(Vector3(st.x, 0, 0.03))
		var ton := SCHRIFTROT.lerp(Color("#c06a52"), s.zufall.randf_range(0.0, 0.45))
		if i == lose:
			# Abdruck an der alten Stelle, der Buchstabe hängt am Nagel links oben
			s.buchstabe(st.zeichen, schrift, schriftmasse.em, 0.002, platz.translated(Vector3(0, 0, -0.0065)), Color("#a8946f"), Color("#a8946f"))
			var nagel := Vector3(0.03, schriftmasse.em * 0.45, 0)
			platz = platz * Transform3D(Basis(Vector3.BACK, deg_to_rad(-14.0)), nagel + Vector3(0.01, -0.02, 0.012)) * Transform3D(Basis.IDENTITY, -nagel)
			s.schraube(Vector2(platz.origin.x, platz.origin.y) + Vector2(platz.basis.x.x, platz.basis.x.y) * 0.05 + Vector2(platz.basis.y.x, platz.basis.y.y) * schriftmasse.em * 0.42, 0.055, 0.011)
		s.buchstabe(st.zeichen, schrift, schriftmasse.em, 0.02, platz, Color("#4a211c"), Color("#3a1a18"), 0.5)
		s.buchstabe(st.zeichen, schrift, schriftmasse.em, 0.012, platz.translated(Vector3(0, 0, 0.012)), ton, ton.darkened(0.4))
	# Kleine Abplatzer, zu klein, um einen Buchstaben unlesbar zu machen
	for i in 26:
		var o := Vector2(s.zufall.randf_range(-h.x, h.x) * 0.9, s.zufall.randf_range(-0.6, 0.6) * h.y)
		s.klecks(o, Vector2(0.018, 0.013) * s.zufall.randf_range(0.6, 1.5), 0.0525, Color("#b79c80") if i % 3 else Schriftzug.ROST, 6)
	var k := s.knoten("Farbe", true)
	k.position = Vector3(-1.23, 3.16, 0.05)
	k.rotation_degrees = Vector3(0.9, -90, 0)
	add_child(k)


## Eine Zeile je Gericht: links der Name, rechts der Preis
static func zeilen(text: String) -> Array:
	var aus := []
	for teil in text.trim_suffix(".").split(". ", false):
		var i := 0
		while i < teil.length() and not teil[i].is_valid_int():
			i += 1
		aus.append([teil.left(i).strip_edges(), teil.substr(i).strip_edges()])
	return aus


func _karte(text: String) -> void:
	var ort := Vector3(-1.232, 1.62, 1.86)
	var liste := zeilen(text)
	var s := Schriftzug.new(11)
	var h := KARTE / 2.0
	s.kasten(Vector3.ZERO, Vector3(KARTE.x, KARTE.y, 0.03), Color("#1e2a28"))
	# Verwischte Kreide
	for i in 4:
		s.klecks(Vector2(s.zufall.randf_range(-0.3, 0.3), s.zufall.randf_range(-0.25, 0.25)), Vector2(0.2, 0.06), 0.0155 + i * 0.0004, Color("#2a3835"))
	for e: float in [-1.0, 1.0]:
		s.kasten(Vector3(0, e * h.y, 0.01), Vector3(KARTE.x + 0.09, 0.055, 0.05), Color("#7a5a38"), Basis(Vector3.BACK, deg_to_rad(0.7 * e)))
		s.kasten(Vector3(e * h.x, 0, 0.012), Vector3(0.055, KARTE.y + 0.03, 0.05), Color("#6c4e30"))
		s.schraube(Vector2(e * (h.x - 0.0), h.y - 0.0), 0.039, 0.013)
	s.kasten(Vector3(0.2, -h.y + 0.045, 0.03), Vector3(0.07, 0.016, 0.016), Color("#efe8d8"))
	var k := s.knoten()
	k.position = ort
	k.rotation_degrees = Vector3(0, -90, -1.5)
	add_child(k)
	var schrift := Bau.weltschrift("blase")
	var em := 0.105
	for z: Array in liste:
		var breit := schrift.get_string_size(z[0] + "  " + z[1], HORIZONTAL_ALIGNMENT_LEFT, -1, 100).x / 100.0
		em = minf(em, (KARTE.x - 0.13) / breit)
	var hoch := (KARTE.y - 0.14) / liste.size()
	for i in liste.size():
		for j in 2:
			var l := Bau.beschriftung(liste[i][j], em, [Color("#efe9d8"), Color("#ffd98a")][j], false, "blase", 0.0)
			l.autowrap_mode = TextServer.AUTOWRAP_OFF
			l.horizontal_alignment = [HORIZONTAL_ALIGNMENT_LEFT, HORIZONTAL_ALIGNMENT_RIGHT][j]
			l.position = Vector3([-h.x + 0.055, h.x - 0.055][j], h.y - 0.07 - hoch * (i + 0.5), 0.024)
			k.add_child(l)
