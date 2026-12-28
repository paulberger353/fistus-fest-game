class_name Buehneneingang
extends Benutzbar
## Aufgang zur Bühne im Lager: Portal mit Laufteppich, zwei Vorhanghälften und Lauflicht. Ist er frei, geht der Vorhang ein
## Stück auf, dahinter leuchtet es, und Pfeile laufen auf dem Boden darauf zu. Benutzen lässt er sich über die ganze Öffnung,
## oben hineinlaufen reicht auch. Dann steigt Fistus die Stufen hinauf, der Vorhang fliegt auf, und das Licht verschluckt ihn.

const ROT := Color("#a01830")
const DUNKELROT := Color("#5a0e1e")
const GOLDEN := Color("#e0a838")
const RAHMEN := Color("#2a2434")
## Halbe Breite der Öffnung, Höhe des Absatzes und Oberkante, in Metern
const HALB := 1.5
const ABSATZ := 0.75
const OBERKANTE := 3.55
## So tief ragt der Absatz in den Raum, davor liegen zwei Stufen
const TIEF := 1.0
const STUFE := 0.45
## So weit vor der Wand leuchtet es, dahinter steckt ein Pfeiler
const TIEFE_LICHT := 0.34
const DAUER := 1.9
## Wie weit der Vorhang zugezogen ist: gesperrt, frei und beim Eintreten
const ZU := 0.97
const SPALT := 0.62
const AUF := 0.16
const LAUFLICHT := 0.28

var _zone: Zone
var _haelften: Array[Node3D] = []
var _birnen: Array[Node3D] = []
var _pfeile: Array[Node3D] = []
var _licht: OmniLight3D
var _weiss: ColorRect
var _uhr := 0.0
var _zug := ZU
## Sekunden seit dem Eintreten, vorher negativ
var _geht := -1.0
var _von := Vector3.ZERO


## Der Ursprung liegt vorn auf dem Absatz in der Mitte, gebaut wird von der Wand aus in den Raum
static func neuer(z: Zone, wand: Vector3) -> Buehneneingang:
	var b := Buehneneingang.new()
	b.wort = Texte.text("wort.buehne")
	b.position = wand + Vector3(-TIEF, 1.3, 0)
	b._zone = z
	b.benutzt.connect(b.tritt_ein)
	z.bau.sperre(wand + Vector3(-TIEF / 2.0, 0, 0), Vector3(TIEF, ABSATZ, HALB * 2.0 + 0.7))
	for i in 2:
		z.bau.sperre(wand + Vector3(-TIEF - STUFE * (1.5 - i), 0, 0), Vector3(STUFE, 0.25 * (i + 1), HALB * 2.0 + 0.4))
	for s: float in [-1.0, 1.0]:
		z.bau.sperre(wand + Vector3(-TIEF / 2.0, 0, s * (HALB + 0.17)), Vector3(TIEF, OBERKANTE, 0.34))
	return b


func _ready() -> void:
	super()
	var bau := Node3D.new()
	bau.position = Vector3(TIEF, -1.3, 0)
	bau.rotation.y = -PI / 2.0
	add_child(bau)
	Kulisse.haenge_an(bau, Kulisse.hole("buehneneingang", 71, _portal), true)
	for s: float in [-1.0, 1.0]:
		var h := Node3D.new()
		h.position = Vector3(s * (HALB + 0.02), ABSATZ, 0.86)
		h.scale.x = s * -ZU
		bau.add_child(h)
		Kulisse.haenge_an(h, Kulisse.hole("buehneneingang_vorhang", 72, _vorhang))
		_haelften.append(h)
	for i in 2:
		var n := Node3D.new()
		bau.add_child(n)
		Kulisse.haenge_an(n, Kulisse.hole("buehneneingang_birnen_%d" % i, 73, _lichter.bind(i)))
		_birnen.append(n)
	for i in 3:
		var n := Node3D.new()
		n.position = Vector3(0, 0.02, TIEF + STUFE * 2.0 + 1.95 - i * 0.62)
		bau.add_child(n)
		Kulisse.haenge_an(n, Kulisse.hole("buehneneingang_pfeil", 74, _pfeil))
		_pfeile.append(n)
	_licht = OmniLight3D.new()
	_licht.position = Vector3(0, 2.3, 1.5)
	_licht.light_color = Color("#ffb8f0")
	_licht.omni_range = 6.5
	_licht.light_energy = 0.6
	bau.add_child(_licht)
	_zeige()


## Getroffen wird die ganze Öffnung, nicht nur ihre Mitte. Sie zählt schon von der untersten Stufe an
func griffpunkt() -> Vector3:
	return global_position + Vector3(-STUFE * 2.0, 0.2, 0)


func blickpunkt(auge: Vector3, blick: Vector3) -> Vector3:
	var vorn := minf(maxf(auge.x + 0.2, global_position.x - STUFE * 2.0), global_position.x)
	var ort := global_position
	if blick.x > 0.05:
		ort = auge + blick * maxf((vorn - auge.x) / blick.x, 0.0)
	ort.x = vorn
	ort.y = clampf(ort.y, ABSATZ + 0.1, OBERKANTE)
	ort.z = clampf(ort.z, global_position.z - HALB, global_position.z + HALB)
	return ort


func hinweis(fistus: Node3D) -> String:
	return "" if _geht >= 0.0 else super(fistus)


func tritt_ein() -> void:
	if _geht >= 0.0:
		return
	_geht = 0.0
	var f := Spiel.fistus
	f.brich_ab()
	_von = f.global_position
	Ton.spiele("streifenvorhang", global_position)
	Ton.spiele("menge_groelen", global_position + Vector3(1, 0.6, 0), "stimmen", "Stimmen")
	var ebene := CanvasLayer.new()
	ebene.layer = 60
	add_child(ebene)
	_weiss = ColorRect.new()
	_weiss.color = Color(1.0, 0.93, 1.0, 0.0)
	_weiss.set_anchors_preset(Control.PRESET_FULL_RECT)
	_weiss.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ebene.add_child(_weiss)


func _physics_process(delta: float) -> void:
	var f := Spiel.fistus
	if f == null:
		return
	if _geht < 0.0:
		# Wer oben durch den Vorhang läuft, meint es ernst
		var weg := f.global_position - global_position
		if aktiv and f.ist_frei() and weg.x > -0.15 and absf(weg.z) < HALB and weg.y < 0.5:
			tritt_ein()
		return
	_geht += delta
	f.wehrlos_zeit = 1.0
	f.schutz_zeit = 1.0
	f.velocity = Vector3.ZERO
	f.global_position = _weg(_geht / DAUER)
	var ziel := lerp_angle(f.rotation.y, -PI / 2.0, minf(delta * 5.0, 1.0))
	f.rotation.y = ziel
	f.neigung = lerpf(f.neigung, 0.06, minf(delta * 5.0, 1.0))
	if _geht >= DAUER:
		_zone.gehe_auf_die_buehne()


## Erst vor die unterste Stufe, dann Tritt für Tritt hinauf und hinein
func _weg(t: float) -> Vector3:
	var fuss := Vector3(global_position.x - STUFE * 2.0 - 0.25, 0.02, global_position.z)
	var oben := Vector3(global_position.x - 0.1, ABSATZ + 0.02, global_position.z)
	var drin := Vector3(global_position.x + 0.5, ABSATZ + 0.02, global_position.z)
	if _von.y > ABSATZ - 0.2:
		return _von.lerp(drin, smoothstep(0.0, 1.0, t))
	if t < 0.3:
		return _von.lerp(fuss, smoothstep(0.0, 0.3, t))
	if t < 0.75:
		var s := (t - 0.3) / 0.45
		var o := fuss.lerp(oben, s)
		o.y = 0.02 + 0.25 * (floorf(s * 3.0) + smoothstep(0.0, 0.6, fposmod(s * 3.0, 1.0)) if s < 1.0 else 3.0)
		return o
	return oben.lerp(drin, smoothstep(0.75, 1.0, t))


func _process(delta: float) -> void:
	_uhr += delta
	_zug = lerpf(_zug, AUF if _geht >= 0.0 else (SPALT if aktiv else ZU), minf(delta * (4.5 if _geht >= 0.0 else 1.6), 1.0))
	_zeige()


func _zeige() -> void:
	for i in 2:
		# Der Stoff weht ein wenig
		_haelften[i].scale.x = (1.0 if i == 0 else -1.0) * (_zug + sin(_uhr * 1.7 + i * 1.3) * 0.012)
	var takt := int(_uhr / LAUFLICHT)
	for i in 2:
		_birnen[i].visible = not aktiv or takt % 2 == i
	for i in 3:
		_pfeile[i].visible = aktiv and _geht < 0.0 and takt % 4 >= i
	_licht.light_energy = (0.6 if not aktiv else 2.2 + sin(_uhr * 3.0) * 0.4) + maxf(_geht, 0.0) * 4.0
	if _weiss:
		_weiss.color.a = smoothstep(DAUER * 0.62, DAUER * 0.97, _geht)


# --- Netze: Wand bei z 0, x zur Seite, z in den Raum ------------------------

static func _portal(k: Kulisse) -> void:
	var breit := HALB * 2.0
	# Absatz und zwei Stufen mit Warnkante
	k.quader(Vector3(0, 0, TIEF / 2.0), Vector3(breit + 0.7, ABSATZ, TIEF), Color("#4a4450"))
	for i in 2:
		k.quader(Vector3(0, 0, TIEF + STUFE * (1.5 - i)), Vector3(breit + 0.4, 0.25 * (i + 1), STUFE), Color("#57505e"))
	for i in 3:
		for j in 28:
			var x := -1.62 + j * 0.12
			if absf(x) > 0.96:
				k.kasten(Vector3(x, 0.25 * (i + 1) - 0.034, TIEF + STUFE * (2 - i) + 0.004), Vector3(0.11, 0.07, 0.012), GOLDEN if j % 2 else Color("#1c1a20"))
	# Laufteppich mit goldenem Saum, vom Vorhang bis in den Raum
	k.belag = Kulisse.STOFF
	for i in 3:
		var h := 0.25 * (i + 1)
		var vorn := TIEF + STUFE * (2 - i)
		var tiefe := STUFE if i < 2 else TIEF
		k.kasten(Vector3(0, h + 0.008, vorn - tiefe / 2.0), Vector3(1.8, 0.016, tiefe), ROT)
		k.kasten(Vector3(0, h - 0.117, vorn + 0.009), Vector3(1.8, 0.26, 0.016), ROT.darkened(0.16))
		for s: float in [-0.82, 0.82]:
			k.kasten(Vector3(s, h + 0.018, vorn - tiefe / 2.0), Vector3(0.07, 0.006, tiefe), GOLDEN)
			k.kasten(Vector3(s, h - 0.117, vorn + 0.019), Vector3(0.07, 0.26, 0.004), GOLDEN)
	k.kasten(Vector3(0, 0.008, TIEF + STUFE * 2.0 + 1.1), Vector3(1.8, 0.014, 2.2), ROT)
	for s: float in [-0.82, 0.82]:
		k.kasten(Vector3(s, 0.017, TIEF + STUFE * 2.0 + 1.1), Vector3(0.07, 0.004, 2.2), GOLDEN)
	k.belag = -1
	# Pfeiler und Sturz
	for s: float in [-1.0, 1.0]:
		k.quader(Vector3(s * (HALB + 0.17), ABSATZ, TIEF / 2.0), Vector3(0.34, OBERKANTE - ABSATZ, TIEF), RAHMEN, 0.02)
		k.quader(Vector3(s * (HALB + 0.17), 0, TIEF / 2.0 + 0.02), Vector3(0.44, 0.9, TIEF + 0.04), RAHMEN.lightened(0.08), 0.02)
		k.quader(Vector3(s * (HALB + 0.17), OBERKANTE - 0.16, TIEF / 2.0 + 0.02), Vector3(0.44, 0.16, TIEF + 0.06), GOLDEN.darkened(0.25), 0.02)
		# Pfosten vor der untersten Stufe, das Seil daran ist das Geländer
		var unten := Vector3(s * 1.62, 0, TIEF + STUFE * 2.0 + 0.1)
		k.walze(unten, 0.13, 0.03, GOLDEN.darkened(0.2), 10)
		k.walze(unten, 0.022, 0.95, GOLDEN, 7)
		k.kugel(unten + Vector3.UP * 0.97, 0.045, GOLDEN, 7)
		var vorher := unten + Vector3.UP * 0.88
		var oben := Vector3(s * 1.62, 1.75, TIEF + 0.03)
		for i in range(1, 8):
			var t := i / 7.0
			var o := (unten + Vector3.UP * 0.88).lerp(oben, t) + Vector3.DOWN * sin(PI * t) * 0.22
			k.rohr(vorher, o, 0.026, DUNKELROT, 6)
			vorher = o
	k.quader(Vector3(0, OBERKANTE, TIEF / 2.0), Vector3(breit + 0.8, 0.26, TIEF + 0.04), RAHMEN, 0.02)
	# Schabracke mit Fransen
	k.belag = Kulisse.STOFF
	for i in 9:
		var x := -HALB + (i + 0.5) * breit / 9.0
		k.vieleck(PackedVector2Array([Vector2(x - 0.168, OBERKANTE), Vector2(x - 0.168, OBERKANTE - 0.2), Vector2(x, OBERKANTE - 0.4), Vector2(x + 0.168, OBERKANTE - 0.2), Vector2(x + 0.168, OBERKANTE)]), 0.965, k.schwanke(ROT, 0.1))
		k.feld(Vector2(x, OBERKANTE - 0.4), Vector2(0.05, 0.05), 0.967, GOLDEN, 45)
	k.belag = -1
	# Schild
	k.quader(Vector3(0, OBERKANTE + 0.26, TIEF - 0.12), Vector3(3.9, 0.98, 0.2), Color("#3a1030"), 0.03)
	for y: float in [OBERKANTE + 0.24, OBERKANTE + 1.2]:
		k.quader(Vector3(0, y, TIEF - 0.1), Vector3(4.0, 0.06, 0.24), GOLDEN.darkened(0.1), 0.01)
	k.stoff = "hell"
	BackstageRaum.schreibe(k, Texte.alle("schild.flur")[2], Vector2(0, OBERKANTE + 0.75), 0.66, Color("#fff0b8"), 0, "titel", 2.7, TIEF - 0.012)
	for s: float in [-1.0, 1.0]:
		k.vieleck(_stern(Vector2(s * 1.6, OBERKANTE + 0.75), 0.24), TIEF - 0.012, Color("#ff5ac8"))
	# Hinter dem Vorhang: Licht, Strahlen und die Köpfe der Menge
	for i in 9:
		k.feld(Vector2(0, ABSATZ + 0.155 + i * 0.311), Vector2(breit, 0.312), TIEFE_LICHT + i * 0.0002, Color("#3a1460").lerp(Color("#ffd8ff"), pow(i / 8.0, 1.2)))
	for i in 7:
		k.vieleck(PackedVector2Array([Vector2(-1.32 + i * 0.44, OBERKANTE), Vector2(-1.24 + i * 0.36, ABSATZ + 0.5), Vector2(-0.92 + i * 0.36, ABSATZ + 0.5)]), TIEFE_LICHT + 0.008, Color("#fff0ff"))
	k.stoff = "matt"
	for i in 17:
		var x := -1.4 + i * 0.175
		var h := ABSATZ + 0.46 + 0.16 * sin(i * 2.3)
		k.klecks(Vector2(x, h), Vector2(0.1, 0.12), TIEFE_LICHT + 0.014, Color("#0e0716"), 9)
		k.feld(Vector2(x, ABSATZ + 0.19), Vector2(0.24, 0.42), TIEFE_LICHT + 0.0145, Color("#0e0716"))
		if i % 3 == 1:
			k.feld(Vector2(x + 0.1, h + 0.22), Vector2(0.045, 0.42), TIEFE_LICHT + 0.015, Color("#0e0716"), -12)
			k.klecks(Vector2(x + 0.14, h + 0.45), Vector2(0.045, 0.05), TIEFE_LICHT + 0.0155, Color("#0e0716"), 7)


static func _stern(m: Vector2, r: float) -> PackedVector2Array:
	var p := PackedVector2Array()
	for i in 10:
		p.append(m + Vector2.from_angle(PI / 2.0 - TAU * i / 10.0) * (r if i % 2 == 0 else r * 0.45))
	return p


## Eine Hälfte, außen bei x 0, in Falten bis zur Mitte
static func _vorhang(k: Kulisse) -> void:
	k.belag = Kulisse.STOFF
	var n := 9
	for i in n:
		var x := (i + 0.5) * HALB / n
		k.rohr(Vector3(x, 0.03, 0.03 * (i % 2)), Vector3(x, OBERKANTE - ABSATZ - 0.04, 0), HALB / n * 0.62, k.schwanke(ROT if i % 2 else DUNKELROT.lightened(0.12), 0.08), 7)
		k.kasten(Vector3(x, 0.09, 0.05 + 0.03 * (i % 2)), Vector3(HALB / n, 0.07, 0.1), GOLDEN)
	k.belag = -1


## Jede zweite Birne rund um Öffnung und Schild
static func _lichter(k: Kulisse, welche: int) -> void:
	k.stoff = "hell"
	var orte: Array[Vector3] = []
	for s: float in [-1.0, 1.0]:
		for i in 13:
			orte.append(Vector3(s * (HALB + 0.17), ABSATZ + 0.26 + i * 0.19, TIEF + 0.03))
	for y: float in [OBERKANTE + 0.34, OBERKANTE + 1.16]:
		for i in 19:
			orte.append(Vector3(-1.86 + i * 0.2067, y, TIEF + 0.005))
	for i in orte.size():
		if i % 2 == welche:
			k.kugel(orte[i], 0.042, Color("#ffe6a0"), 6)
	k.stoff = "matt"


static func _pfeil(k: Kulisse) -> void:
	k.stoff = "hell"
	for s: float in [-1.0, 1.0]:
		k.kasten(Vector3(s * 0.2, 0.006, 0.12), Vector3(0.6, 0.012, 0.13), Color("#ffe05a"), Basis(Vector3.UP, -s * 0.62))
	k.stoff = "matt"
