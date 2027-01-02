class_name Aushang
extends Node3D
## Plakat über eine Tat von Fistus (L-HUMOR-08): Papier mit Klebestreifen, oben Foto oder Zeichnung, unten Schrift.
## Ohne Foto zeichnet jemand ein Strichgesicht mit Krawatte. Vorn ist +z, der Ursprung liegt auf der Wand.

const MASS := Vector2(0.62, 0.86)
const BILD := Vector2(0.50, 0.375)
## Mitte des Bilds und der Schrift über der Mitte des Papiers
const BILD_HOCH := 0.22
const SCHRIFT_HOCH := -0.2
const SCHRIFTFELD := Vector2(0.57, 0.42)
## So groß kommt ein Foto auf die Grafikkarte
const FOTO := Vector2i(480, 360)
const PAPIER := Color("#d9d2bd")
const TINTE := Color("#1d1a1c")
const ROT := Color("#a8242a")
## Diese Bildarten zeigen ein Foto aus dem Spiel
const MIT_FOTO := ["foto", "pfeil", "bleistift"]

## foto, pfeil (Foto mit rotem Pfeil), bleistift (Foto als Phantombild), umrisse, herz, laterne, flamme oder thron
var bildart := "foto"
## Eintrag aus dem Spielstand, leer heißt: Es gibt keins
var foto := {}
## Hängt das echte Foto?
var zeigt_foto := false
var schrift: Label3D
var _text := ""
var _warten := -1.0


static func neu(text: String, bildart_: String, foto_ := {}) -> Aushang:
	var a := Aushang.new()
	a._text = text
	a.bildart = bildart_
	a.foto = foto_
	return a


func _ready() -> void:
	schrift = _schrift(_text, SCHRIFTFELD, TINTE)
	schrift.position.y = SCHRIFT_HOCH
	add_child(schrift)
	var bild := _lade()
	_haenge(bild)
	# Fotos schreibt der Fotograf nebenher, beim Betreten der Zone fehlt die Datei vielleicht noch
	if bild == null and not foto.is_empty():
		_warten = Werte.zahl("zonen", "ruf.foto_warten")
	set_process(_warten > 0.0)


func _process(delta: float) -> void:
	_warten -= delta
	if _warten > 0.0:
		return
	set_process(false)
	var bild := _lade()
	if bild:
		_haenge(bild)


func _lade() -> Image:
	if not bildart in MIT_FOTO or foto.is_empty():
		return null
	var b := Fotograf.lade(foto)
	if b == null or b.is_empty():
		return null
	b.resize(FOTO.x, FOTO.y, Image.INTERPOLATE_BILINEAR)
	b.generate_mipmaps()
	return b


## Erst das Foto, zuletzt das Papier: An der Rückseite des letzten Netzes misst der Test, ob das Plakat anliegt.
func _haenge(bild: Image) -> void:
	for k in schrift.get_children():
		k.free()
	zeigt_foto = bild != null
	if bild:
		var q := QuadMesh.new()
		q.size = BILD
		var m := MeshInstance3D.new()
		m.name = "Foto"
		m.mesh = q
		var s := ShaderMaterial.new()
		s.shader = load("res://shader/aushangfoto.gdshader")
		s.set_shader_parameter("bild", ImageTexture.create_from_image(bild))
		s.set_shader_parameter("bleistift", bildart == "bleistift")
		m.material_override = s
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		m.position = Vector3(0, BILD_HOCH - SCHRIFT_HOCH, -0.006)
		schrift.add_child(m)
	var art := bildart
	if art in MIT_FOTO and bild == null:
		art = "gesicht"
	for n in Kulisse.haenge_an(schrift, Kulisse.hole("aushang_" + art, hash(art) % 97, _zeichne.bind(art))):
		n.name = "Papier"
		n.position.y = -SCHRIFT_HOCH


## So groß, wie der Text ins Feld passt, ohne ein Wort zu brechen
static func _schrift(text: String, feld: Vector2, ton: Color) -> Label3D:
	var gross := 0.13
	while gross > 0.04:
		var l := Bau.beschriftung(text, gross, ton)
		l.outline_size = 0
		l.width = feld.x / l.pixel_size
		var breit := 0.0
		for wort in text.split(" "):
			breit = maxf(breit, l.font.get_string_size(wort, HORIZONTAL_ALIGNMENT_LEFT, -1, l.font_size).x * l.pixel_size)
		if breit <= feld.x and Bau.textmass(l).y <= feld.y:
			return l
		l.free()
		gross -= 0.004
	return Bau.beschriftung(text, gross, ton)


# --- Zeichnungen ------------------------------------------------------------

func _zeichne(k: Kulisse, art: String) -> void:
	k.belag = Kulisse.STANDARD
	k.streuung = 0.0
	k.kasten(Vector3(0, 0, -0.014), Vector3(MASS.x, MASS.y, 0.004), PAPIER)
	k.feld(Vector2.ZERO, MASS, -0.0115, PAPIER)
	# Ein Knick und ein Fleck, es hing wohl schon woanders
	k.feld(Vector2(0, -0.01), Vector2(MASS.x, 0.003), -0.0108, PAPIER.darkened(0.12))
	_scheibe(k, Vector2(0.2, -0.36), 0.035, -0.0108, PAPIER.darkened(0.1))
	for e: Array in [[-1, 1, 42.0], [1, 1, -38.0], [-1, -1, -47.0], [1, -1, 40.0]]:
		k.feld(Vector2(e[0] * (MASS.x / 2.0 - 0.012), e[1] * (MASS.y / 2.0 - 0.012)), Vector2(0.15, 0.042), 0.001, Color("#cdbf8c"), e[2])
	var m := Vector2(0, BILD_HOCH)
	match art:
		"foto", "bleistift":
			_rand(k, m)
		"pfeil":
			_rand(k, m)
			_linie(k, [m + Vector2(0.22, 0.16), m + Vector2(0.06, 0.05)], 0.022, ROT, -0.002)
			_linie(k, [m + Vector2(0.125, 0.045), m + Vector2(0.055, 0.045), m + Vector2(0.075, 0.115)], 0.022, ROT, -0.002)
		"gesicht": _gesicht(k, m)
		"umrisse":
			_mann(k, m + Vector2(-0.12, 0), 0.105)
			_mann(k, m + Vector2(0.14, 0), 0.036)
		"herz":
			var p := []
			for i in 25:
				var w := TAU * i / 24.0
				var q := Vector2(16.0 * pow(sin(w), 3.0), 13.0 * cos(w) - 5.0 * cos(2.0 * w) - 2.0 * cos(3.0 * w) - cos(4.0 * w)) * 0.0095
				# Mit links gemalt
				p.append(m + Vector2(q.x * (1.15 if q.x > 0.0 else 0.85), q.y + q.x * 0.22))
			_linie(k, p, 0.02, ROT)
			_linie(k, [m + Vector2(-0.24, -0.09), m + Vector2(0.24, 0.11)], 0.014, ROT)
			_linie(k, [m + Vector2(0.19, 0.125), m + Vector2(0.245, 0.113), m + Vector2(0.215, 0.07)], 0.014, ROT)
		"laterne": _laterne(k, m)
		"flamme":
			_flamme(k, m + Vector2(0, -0.15), 1.0, Color("#b8431f"), -0.0098)
			_flamme(k, m + Vector2(0.005, -0.145), 0.55, Color("#dd9a2c"), -0.0088)
			_linie(k, [m + Vector2(-0.21, 0.13), m + Vector2(-0.07, 0.13)], 0.026, Color("#f2eee2"), -0.0098)
			_linie(k, [m + Vector2(-0.21, 0.13), m + Vector2(-0.17, 0.13)], 0.026, Color("#c98b46"), -0.0088)
			_kreis(k, m + Vector2(-0.14, 0.12), 0.066, 0.012, ROT, -0.0078)
			_linie(k, [m + Vector2(-0.187, 0.073), m + Vector2(-0.093, 0.167)], 0.012, ROT, -0.0078)
		"thron": _klo(k, m)


static func _rand(k: Kulisse, m: Vector2) -> void:
	k.feld(m, BILD + Vector2(0.018, 0.018), -0.0100, TINTE)


static func _scheibe(k: Kulisse, m: Vector2, r: float, z: float, ton: Color) -> void:
	for i in 12:
		var a := Vector2.from_angle(TAU * i / 12.0) * r + m
		var b := Vector2.from_angle(TAU * (i + 1) / 12.0) * r + m
		k.dreieck(Vector3(m.x, m.y, z), Vector3(b.x, b.y, z), Vector3(a.x, a.y, z), ton)


## Dicker Filzstift durch alle Punkte
static func _linie(k: Kulisse, punkte: Array, dick: float, ton := TINTE, z := -0.0098) -> void:
	for i in punkte.size() - 1:
		var weg: Vector2 = punkte[i + 1] - punkte[i]
		k.feld((punkte[i] + punkte[i + 1]) / 2.0, Vector2(weg.length() + dick * 0.7, dick), z, ton, rad_to_deg(weg.angle()))


static func _kreis(k: Kulisse, m: Vector2, r: float, dick: float, ton := TINTE, z := -0.0098) -> void:
	_linie(k, range(13).map(func(i: int) -> Vector2: return m + Vector2.from_angle(TAU * i / 12.0) * r), dick, ton, z)


## Strichgesicht mit Krawatte
static func _gesicht(k: Kulisse, m: Vector2) -> void:
	var o := m + Vector2(0, 0.055)
	_kreis(k, o, 0.11, 0.013)
	for x: float in [-0.085, -0.045, 0.0, 0.05, 0.09]:
		_linie(k, [o + Vector2(x, sqrt(0.0121 - x * x)), o + Vector2(x * 1.5 + 0.01, 0.15)], 0.011)
	_linie(k, [o + Vector2(-0.06, 0.035), o + Vector2(-0.025, 0.02)], 0.012)
	_linie(k, [o + Vector2(0.06, 0.035), o + Vector2(0.025, 0.02)], 0.012)
	_scheibe(k, o + Vector2(-0.04, 0.0), 0.011, -0.0098, TINTE)
	_scheibe(k, o + Vector2(0.04, 0.005), 0.015, -0.0098, TINTE)
	_linie(k, [o + Vector2(-0.05, -0.05), o + Vector2(-0.015, -0.062), o + Vector2(0.02, -0.048), o + Vector2(0.055, -0.06)], 0.011)
	_linie(k, [m + Vector2(-0.2, -0.17), m + Vector2(-0.1, -0.085), m + Vector2(0.1, -0.085), m + Vector2(0.2, -0.17)], 0.013)
	_linie(k, [m + Vector2(-0.018, -0.085), m + Vector2(0.018, -0.085), m + Vector2(0.03, -0.16), m + Vector2(0.0, -0.19), m + Vector2(-0.03, -0.16), m + Vector2(-0.018, -0.085)], 0.011, ROT)
	_linie(k, [m + Vector2(0, -0.1), m + Vector2(0, -0.165)], 0.03, ROT)


## Gestrichelter Umriss, breit ist die halbe Schulter
static func _mann(k: Kulisse, m: Vector2, breit: float) -> void:
	_kreis(k, m + Vector2(0, 0.125), 0.045, 0.01)
	var ecken := [Vector2(-breit, 0.065), Vector2(breit, 0.065), Vector2(breit, -0.17), Vector2(-breit, -0.17), Vector2(-breit, 0.065)]
	for i in 4:
		var weg: Vector2 = ecken[i + 1] - ecken[i]
		var n := maxi(roundi(weg.length() / 0.045), 1)
		for j in n:
			_linie(k, [m + ecken[i] + weg * ((j + 0.12) / n), m + ecken[i] + weg * ((j + 0.72) / n)], 0.01)
	# Hier fehlt jemand
	_linie(k, [m + Vector2(-0.022, 0.015), m + Vector2(0.0, 0.035), m + Vector2(0.022, 0.012), m + Vector2(0.0, -0.02), m + Vector2(0.0, -0.045)], 0.011, ROT)
	_scheibe(k, m + Vector2(0, -0.075), 0.009, -0.0098, ROT)


static func _laterne(k: Kulisse, m: Vector2) -> void:
	k.feld(m + Vector2(0.065, 0.105), Vector2(0.07, 0.085), -0.0098, Color("#e0b43c"))
	_linie(k, [m + Vector2(-0.03, -0.16), m + Vector2(-0.03, 0.12), m + Vector2(-0.01, 0.165), m + Vector2(0.065, 0.17)], 0.018)
	_linie(k, [m + Vector2(0.03, 0.15), m + Vector2(0.1, 0.15), m + Vector2(0.115, 0.06), m + Vector2(0.015, 0.06), m + Vector2(0.03, 0.15)], 0.011, TINTE, -0.0088)
	# Sie guckt nicht glücklich
	_scheibe(k, m + Vector2(0.05, 0.115), 0.008, -0.0078, TINTE)
	_scheibe(k, m + Vector2(0.082, 0.115), 0.008, -0.0078, TINTE)
	_linie(k, [m + Vector2(0.048, 0.08), m + Vector2(0.066, 0.092), m + Vector2(0.084, 0.08)], 0.007, TINTE, -0.0078)
	_linie(k, [m + Vector2(-0.2, -0.165), m + Vector2(0.2, -0.165)], 0.01)
	_linie(k, [m + Vector2(0.17, -0.04), m + Vector2(0.11, -0.03), m + Vector2(0.05, -0.07), m + Vector2(0.01, -0.145)], 0.014, Color("#c9a21f"))
	k.feld(m + Vector2(0.015, -0.155), Vector2(0.15, 0.018), -0.0088, Color("#c9a21f"))
	# Anwalt: ein Paragraf
	_linie(k, [m + Vector2(-0.13, 0.09), m + Vector2(-0.15, 0.108), m + Vector2(-0.175, 0.095), m + Vector2(-0.17, 0.07), m + Vector2(-0.135, 0.045), m + Vector2(-0.14, 0.02), m + Vector2(-0.16, 0.015)], 0.011, ROT)
	_linie(k, [m + Vector2(-0.14, 0.075), m + Vector2(-0.175, 0.045), m + Vector2(-0.17, 0.018), m + Vector2(-0.135, -0.005), m + Vector2(-0.14, -0.03), m + Vector2(-0.165, -0.04), m + Vector2(-0.185, -0.02)], 0.011, ROT)


static func _flamme(k: Kulisse, fuss: Vector2, gross: float, ton: Color, z: float) -> void:
	var rand := [Vector2(-0.06, 0), Vector2(-0.105, 0.07), Vector2(-0.075, 0.15), Vector2(-0.065, 0.12), Vector2(-0.03, 0.22), Vector2(0.0, 0.31), Vector2(0.02, 0.2), Vector2(0.05, 0.16), Vector2(0.06, 0.21), Vector2(0.1, 0.1), Vector2(0.06, 0)]
	var mitte := Vector2(0, 0.08)
	for i in rand.size():
		var a: Vector2 = fuss + rand[i] * gross
		var b: Vector2 = fuss + rand[(i + 1) % rand.size()] * gross
		var c := fuss + mitte * gross
		k.dreieck(Vector3(c.x, c.y, z), Vector3(a.x, a.y, z), Vector3(b.x, b.y, z), ton)


static func _klo(k: Kulisse, m: Vector2) -> void:
	_linie(k, [m + Vector2(-0.13, 0.15), m + Vector2(-0.13, -0.02), m + Vector2(-0.05, -0.02), m + Vector2(-0.05, 0.15), m + Vector2(-0.13, 0.15)], 0.012)
	_linie(k, [m + Vector2(-0.07, -0.02), m + Vector2(0.14, -0.02), m + Vector2(0.11, -0.1), m + Vector2(0.03, -0.12), m + Vector2(0.05, -0.17), m + Vector2(-0.07, -0.17), m + Vector2(-0.07, -0.02)], 0.012)
	# Die Krone sitzt schief
	_linie(k, [m + Vector2(-0.145, 0.165), m + Vector2(-0.16, 0.2), m + Vector2(-0.115, 0.185), m + Vector2(-0.085, 0.215), m + Vector2(-0.06, 0.185), m + Vector2(-0.02, 0.195), m + Vector2(-0.04, 0.16), m + Vector2(-0.145, 0.165)], 0.011, Color("#b8901e"))
	for i in 3:
		_linie(k, [m + Vector2(0.03 + i * 0.045, 0.02), m + Vector2(0.02 + i * 0.045, 0.05), m + Vector2(0.04 + i * 0.045, 0.08), m + Vector2(0.03 + i * 0.045, 0.11)], 0.008, ROT)


# --- Pappschild und Zettel ----------------------------------------------------

## Selbst gemaltes Schild auf einer Latte, der Ursprung liegt am unteren Ende
static func pappschild(text: String, hoch := 2.35) -> Node3D:
	var n := Node3D.new()
	var l := _schrift(text, Vector2(0.84, 0.42), TINTE)
	l.position.y = hoch
	n.add_child(l)
	var latte := Kulisse.haenge_an(l, Kulisse.hole("pappschild_latte", 5, func(k: Kulisse) -> void:
		k.quader(Vector3(0, -2.35, -0.045), Vector3(0.045, 2.5, 0.025), Color("#8a6a42"))))
	latte[0].name = "Latte"
	var t := Schriftzug.tafel(Vector2(0.84, 0.42), Color("#b08a56"), "pappe", hash(text))
	t.name = "Pappe"
	l.add_child(t)
	return n


## Kleiner Zettel, der an etwas klebt
static func zettel(text: String) -> Label3D:
	var l := _schrift(text, Vector2(0.17, 0.09), TINTE)
	l.add_child(Schriftzug.tafel(Vector2(0.17, 0.05), PAPIER, "papier", hash(text)))
	return l
