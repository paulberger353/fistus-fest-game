class_name Tuerblende
extends Ladebildschirm
## Zonenwechsel im freien Spiel: Eine Tür oder ein Vorhang fällt vor der Kamera zu, dahinter wird geladen, dann geht sie auf.
## Kein Ladebild, keine Mindestzeit. Arten: tuer (Stahltür zum Backstage), streifen (Eingang des Clubs), buehne (roter Vorhang), schwarz.

const ZU := 0.28
const AUF := 0.4
## So breit wie hoch gezeichnet, dann auf das Fenster gestreckt
const FELD := Vector2(1920, 1080)

var art := "tuer"
var _flaeche: Control
## 0 offen, 1 zu
var _stand := 0.0
var _uhr := 0.0


static func neu(art_: String) -> Tuerblende:
	var t := Tuerblende.new()
	t.art = art_
	return t


func _ready() -> void:
	_flaeche = Control.new()
	_flaeche.set_anchors_preset(Control.PRESET_FULL_RECT)
	_flaeche.draw.connect(_male)
	add_child(_flaeche)
	Ton.spiele({"streifen": "streifenvorhang", "buehne": "streifenvorhang"}.get(art, "tuer_zu"), null, "einrichtung")


func lade(pfad: String) -> void:
	if art == "schwarz":
		_stand = 1.0
	else:
		await _bewege(1.0, ZU)
	await super(pfad)


func _mindestzeit() -> float:
	return 0.0


## Der Ladebildschirm verschwindet sonst sofort. Die Tür geht erst auf, wenn dahinter alles steht.
func _fertig() -> void:
	# Aufgehen darf sie, während das Spiel schon läuft
	_oeffne()


func _oeffne() -> void:
	if art == "tuer":
		Ton.spiele("tuer_auf", null, "einrichtung")
	await _bewege(0.0, AUF)
	queue_free()


func _bewege(ziel: float, dauer: float) -> void:
	var von := _stand
	var t := 0.0
	while t < 1.0:
		await Spiel.get_tree().process_frame
		if not is_inside_tree():
			return
		# Nach dem Laden ist das erste Bild sehr lang, davon soll sie nicht auf einmal offen sein
		t = minf(t + minf(get_process_delta_time() / maxf(Engine.time_scale, 0.05), 0.05) / dauer, 1.0)
		_stand = lerpf(von, ziel, ease(t, -1.8))
		_flaeche.queue_redraw()


func _process(delta: float) -> void:
	_uhr += delta


func _male() -> void:
	var c := _flaeche
	var g := c.size
	c.draw_set_transform(Vector2.ZERO, 0.0, g / FELD)
	match art:
		"streifen": _male_streifen(c)
		"buehne": _male_vorhang(c)
		"schwarz": c.draw_rect(Rect2(Vector2.ZERO, FELD), Color(0, 0, 0, _stand))
		_: _male_tuer(c)


## Zwei verbeulte Stahlflügel mit Bullauge, Stoßstange und Aufklebern
func _male_tuer(c: Control) -> void:
	for seite: float in [-1.0, 1.0]:
		var x0 := (0.0 if seite < 0.0 else 960.0) + seite * (1.0 - _stand) * 980.0
		var innen := x0 + (960.0 if seite < 0.0 else 0.0)
		c.draw_rect(Rect2(x0, 0, 960, 1080), Color("#4b5561"))
		for i in 12:
			c.draw_rect(Rect2(x0, i * 90.0, 960, 90), Color(0, 0, 0, 0.02 * i))
		# Rahmen, Sicke und Nieten
		c.draw_rect(Rect2(x0 + 40, 40, 880, 1000), Color("#37404b"), false, 14.0)
		c.draw_rect(Rect2(x0 + 52, 52, 880, 1000), Color("#7a8794"), false, 3.0)
		for i in 11:
			for x: float in [x0 + 20, x0 + 940]:
				c.draw_circle(Vector2(x, 45 + i * 99.0), 9.0, Color("#2b323b"))
				c.draw_circle(Vector2(x - 2, 42 + i * 99.0), 5.0, Color("#93a0ac"))
		# Bullauge: Dahinter flackert der Club
		var auge := Vector2(x0 + 480, 330)
		c.draw_circle(auge, 150.0, Color("#262c34"))
		c.draw_circle(auge, 132.0, Color("#8d99a5"))
		c.draw_circle(auge, 116.0, Color.from_hsv(fmod(_uhr * 0.35 + (0.0 if seite < 0.0 else 0.4), 1.0), 0.65, 0.55))
		c.draw_colored_polygon(PackedVector2Array([auge + Vector2(-70, -60), auge + Vector2(-20, -90), auge + Vector2(-60, 60), auge + Vector2(-90, 20)]), Color(1, 1, 1, 0.16))
		# Stoßstange
		c.draw_rect(Rect2(x0 + 110, 610, 740, 60), Color("#20262d"))
		c.draw_rect(Rect2(x0 + 110, 610, 740, 20), Color("#c23a34"))
		# Trittblech mit Schuhspuren
		c.draw_rect(Rect2(x0 + 70, 860, 820, 150), Color("#8b949c"))
		for i in 6:
			c.draw_line(Vector2(x0 + 130 + i * 130, 890 + (i * 37) % 70), Vector2(x0 + 190 + i * 130, 910 + (i * 53) % 70), Color(0.12, 0.1, 0.1, 0.55), 12.0)
		_aufkleber(c, Vector2(x0 + 190 if seite < 0.0 else x0 + 660, 740), Color("#ffd23f") if seite < 0.0 else Color("#ff5fa2"), 0 if seite < 0.0 else 1, seite * -0.12)
		c.draw_rect(Rect2(innen - 10, 0, 20, 1080), Color("#1a1e24"))


func _aufkleber(c: Control, ort: Vector2, ton: Color, nummer: int, dreh: float) -> void:
	var worte := Texte.alle("tuerblende")
	var m := Transform2D(dreh, ort)
	var s := _flaeche.size / FELD
	c.draw_set_transform_matrix(Transform2D(0.0, s, 0.0, Vector2.ZERO) * m)
	var schrift := Flaechen.schrift("titel")
	var wort: String = worte[nummer % worte.size()]
	var b := schrift.get_string_size(wort, HORIZONTAL_ALIGNMENT_LEFT, -1, 44).x
	c.draw_rect(Rect2(-b / 2 - 22, -36, b + 44, 72), Color("#1a1420"))
	c.draw_rect(Rect2(-b / 2 - 16, -30, b + 32, 60), ton)
	c.draw_string(schrift, Vector2(-b / 2, 16), wort, HORIZONTAL_ALIGNMENT_LEFT, -1, 44, Color("#1a1420"))
	c.draw_set_transform(Vector2.ZERO, 0.0, s)


## Der Streifenvorhang am Eingang: trübe Lamellen, die von beiden Seiten hereinschwingen
func _male_streifen(c: Control) -> void:
	c.draw_rect(Rect2(Vector2.ZERO, FELD), Color(0.05, 0.03, 0.07, smoothstep(0.55, 1.0, _stand)))
	for i in 16:
		var ziel := i * 124.0 - 30.0
		var von := -260.0 - i * 40.0 if i < 8 else FELD.x + 120.0 + (15 - i) * 40.0
		var x := lerpf(von, ziel, _stand)
		var weht := sin(_uhr * 3.0 + i * 1.3) * 10.0 + (1.0 - _stand) * (60.0 if i < 8 else -60.0)
		var ton := Color("#c98a4a").lerp(Color("#6a3f5a"), (i * 7 % 10) / 10.0)
		c.draw_colored_polygon(PackedVector2Array([Vector2(x, 0), Vector2(x + 150, 0), Vector2(x + 150 + weht, 1080), Vector2(x + weht, 1080)]), Color(ton, 0.94))
		c.draw_colored_polygon(PackedVector2Array([Vector2(x + 18, 0), Vector2(x + 40, 0), Vector2(x + 40 + weht, 1080), Vector2(x + 18 + weht, 1080)]), Color(1, 0.92, 0.8, 0.22))
		c.draw_line(Vector2(x + 150, 0), Vector2(x + 150 + weht, 1080), Color(0.1, 0.05, 0.08, 0.7), 6.0)


## Schwerer roter Samt mit Goldkante
func _male_vorhang(c: Control) -> void:
	for seite: float in [-1.0, 1.0]:
		var breit := 975.0 * _stand
		var falten := 11
		for i in falten:
			var a := breit * i / falten
			var b := breit * (i + 1) / falten
			var x0 := a if seite < 0.0 else FELD.x - b
			var dunkel := 0.5 + 0.5 * sin(i * 2.2)
			c.draw_rect(Rect2(x0, 0, b - a + 1.0, 1080), Color("#8c1526").lerp(Color("#4a0815"), dunkel))
			c.draw_rect(Rect2(x0 + (b - a) * 0.3, 0, (b - a) * 0.18, 1080), Color(1, 0.5, 0.5, 0.10))
		var kante := breit if seite < 0.0 else FELD.x - breit
		c.draw_rect(Rect2(kante - 9, 0, 18, 1080), Color("#d9a441"))
		c.draw_rect(Rect2((0.0 if seite < 0.0 else kante), 1010, breit, 40), Color("#d9a441"))
