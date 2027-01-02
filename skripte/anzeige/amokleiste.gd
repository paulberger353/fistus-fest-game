class_name Amokleiste
extends Control
## Bei voller Wut pocht rechts neben dem Glas eine große Taste. Läuft der Amoklauf, stehen oben die ablaufende Zeit
## und die vier Taten mit ihren Tasten, so lange er dauert.

const KNOPF := Rect2(1250, 868, 430, 112)
const LEISTE := Rect2(466, 112, 988, 132)
const FARBEN := {"schlag": Color("#e8432e"), "schleudern": Color("#e88a1e"), "stampfen": Color("#c9a53a"), "bruellen": Color("#d6338a")}

## 0 bis 1, wie weit die Leiste schon da ist
var _da := 0.0
var _bereit := 0.0
var _uhr := 0.0
var _treffer := 0
var _ruck := 0.0
var _oben := false


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)


## oben_frei: Keine Lebensleiste im Weg
func zeige(f: Fistus, oben_frei: bool, delta: float) -> void:
	_uhr += delta
	_oben = oben_frei
	var laeuft := f.raserei_zeit > 0.0
	_da = move_toward(_da, 1.0 if laeuft else 0.0, delta * 6.0)
	_bereit = move_toward(_bereit, 1.0 if ist_bereit(f) else 0.0, delta * 5.0)
	if f.amoklauf.treffer != _treffer:
		_ruck = 1.0 if f.amoklauf.treffer > _treffer else 0.0
		_treffer = f.amoklauf.treffer
	_ruck = maxf(_ruck - delta * 4.0, 0.0)
	visible = _da > 0.0 or _bereit > 0.0
	if visible:
		queue_redraw()


static func ist_bereit(f: Fistus) -> bool:
	return Spiel.kann("raserei") and Spiel.koerper.wut >= 100.0 and f.raserei_zeit <= 0.0 and f.kann_steuern() and not f.in_pruefung


func laeuft() -> bool:
	return _da > 0.0


func leistenfeld() -> Rect2:
	var r := LEISTE
	r.position.x += (size.x - 1920.0) / 2.0
	if _oben:
		r.position.y = 24.0
	return r


func knopffeld() -> Rect2:
	var r := KNOPF
	r.position += Vector2((size.x - 1920.0) / 2.0, size.y - 1080.0)
	return r


func belegt() -> Array[Rect2]:
	var liste: Array[Rect2] = []
	if _da > 0.0:
		liste.append(leistenfeld().grow(10.0))
	if _bereit > 0.0:
		liste.append(knopffeld())
	return liste


func _draw() -> void:
	if _bereit > 0.0:
		_zeichne_knopf()
	if _da > 0.0 and Spiel.fistus:
		_zeichne_leiste(Spiel.fistus.amoklauf)


func _zeichne_knopf() -> void:
	var feld := knopffeld()
	# Zwei Schläge kurz hintereinander wie ein Herz
	var t := fmod(_uhr, 0.8) / 0.8
	var schlag := maxf(1.0 - absf(t - 0.12) * 9.0, 0.0) + 0.7 * maxf(1.0 - absf(t - 0.36) * 9.0, 0.0)
	var a := _bereit
	var gross := 62.0 * (0.7 + 0.3 * _bereit) * (1.0 + 0.16 * schlag)
	var breit := Kappe.breite("raserei", gross)
	var kappe := Rect2(feld.position.x + 62.0 - breit / 2.0 + maxf(breit - 90.0, 0.0) / 2.0, feld.get_center().y - Kappe.hoehe(gross) / 2.0, breit, Kappe.hoehe(gross))
	for i in 3:
		var weit := fmod(t + i / 3.0, 1.0)
		draw_style_box(Flaechen.kasten(Color(0, 0, 0, 0), Color("#ff5a36", (1.0 - weit) * 0.8 * a), 22, 5), kappe.grow(6.0 + weit * 34.0))
	Kappe.zeichne(self, kappe.position, "raserei", gross, Color(Flaechen.HELL.lerp(Color("#ffc9a0"), schlag), a))
	var s := Flaechen.schrift("titel")
	var g := 34
	var ort := Vector2(maxf(kappe.end.x, feld.position.x + 108.0) + 22.0, feld.get_center().y + 12.0)
	draw_string_outline(s, ort, Texte.text("angriff.raserei"), HORIZONTAL_ALIGNMENT_LEFT, -1, g, 14, Color(Flaechen.DUNKEL, a))
	draw_string(s, ort, Texte.text("angriff.raserei"), HORIZONTAL_ALIGNMENT_LEFT, -1, g, Color(Flaechen.GELB.lerp(Color("#ff5a36"), schlag), a))


func _zeichne_leiste(am: Amoklauf) -> void:
	var feld := leistenfeld()
	feld.position += Vector2(sin(_uhr * 71.0), cos(_uhr * 57.0)) * (1.0 + 5.0 * _ruck) - Vector2(0, (1.0 - _da) * 60.0)
	var a := _da
	draw_style_box(Flaechen.kasten(Color("#1a1020", 0.78 * a), Color(Color("#ff5a36").lerp(Flaechen.HELL, _ruck), a), 16, 5), feld)
	# Zeit
	var rest: float = am.fistus.raserei_zeit
	var balken := Rect2(feld.position + Vector2(18, 14), Vector2(feld.size.x - 36.0, 30))
	draw_style_box(Flaechen.kasten(Color("#1a1020", a), Color(Flaechen.DUNKEL, a), 9, 3), balken)
	var voll := am.rest()
	var ton := Color("#ff5a36").lerp(Flaechen.GELB, 0.5 + 0.5 * sin(_uhr * 9.0))
	if rest < 3.0 and fmod(_uhr, 0.3) < 0.15:
		ton = Flaechen.HELL
	if voll > 0.0:
		draw_style_box(Flaechen.kasten(Color(ton.lerp(Flaechen.HELL, _ruck * 0.7), a), Color(0, 0, 0, 0), 7, 0), Rect2(balken.position + Vector2(3, 3), Vector2(maxf((balken.size.x - 6.0) * voll, 12.0), balken.size.y - 6.0)))
	var titel := Flaechen.schrift("titel")
	for p: Array in [[Texte.text("angriff.raserei"), HORIZONTAL_ALIGNMENT_LEFT], [("%.1f s" % rest).replace(".", ","), HORIZONTAL_ALIGNMENT_RIGHT]]:
		var ort := balken.position + Vector2(14, 23)
		draw_string_outline(titel, ort, p[0], p[1], balken.size.x - 28.0, 22, 9, Color(Flaechen.DUNKEL, a))
		draw_string(titel, ort, p[0], p[1], balken.size.x - 28.0, 22, Color(Flaechen.HELL, a))
	# Die vier Taten
	var breit := (feld.size.x - 36.0) / 4.0
	var i := 0
	for aktion: String in Amoklauf.AKTIONEN:
		var tat: String = Amoklauf.AKTIONEN[aktion]
		var zelle := Rect2(feld.position.x + 18.0 + i * breit + 4.0, feld.position.y + 54.0, breit - 8.0, 64.0)
		_zeichne_tat(zelle, aktion, tat, am.bereit(tat), am.frisch if am.zuletzt == tat else 0.0, a)
		i += 1


func _zeichne_tat(zelle: Rect2, aktion: String, tat: String, bereit: float, frisch: float, a: float) -> void:
	var farbe: Color = FARBEN[tat]
	zelle = zelle.grow(5.0 * frisch)
	draw_style_box(Flaechen.kasten(Color(farbe.darkened(0.62), 0.9 * a), Color(farbe.lerp(Flaechen.HELL, frisch), a), 12, 3), zelle)
	if bereit < 1.0 or frisch > 0.0:
		var f := Rect2(zelle.position + Vector2(3, 3), Vector2((zelle.size.x - 6.0) * bereit, zelle.size.y - 6.0))
		if f.size.x > 10.0:
			draw_style_box(Flaechen.kasten(Color(farbe, (0.45 + 0.5 * frisch) * a), Color(0, 0, 0, 0), 9, 0), f)
	else:
		draw_style_box(Flaechen.kasten(Color(farbe, 0.55 * a), Color(0, 0, 0, 0), 9, 0), zelle.grow(-3.0))
	var s := Flaechen.schrift("blase")
	var wort := Texte.text("amok." + tat)
	var kappe := 34.0
	var schrift := 27
	var kb := Kappe.breite(aktion, kappe)
	var wb := s.get_string_size(wort, HORIZONTAL_ALIGNMENT_LEFT, -1, schrift).x
	while kb + wb + 34.0 > zelle.size.x and schrift > 14:
		schrift -= 1
		kappe -= 1.5
		kb = Kappe.breite(aktion, kappe)
		wb = s.get_string_size(wort, HORIZONTAL_ALIGNMENT_LEFT, -1, schrift).x
	var x := zelle.get_center().x - (kb + wb + 12.0) / 2.0
	var hell := lerpf(0.55, 1.0, floorf(bereit)) * a
	Kappe.zeichne(self, Vector2(x, zelle.get_center().y - Kappe.hoehe(kappe) / 2.0), aktion, kappe, Color(Flaechen.HELL, hell))
	var ort := Vector2(x + kb + 12.0, zelle.get_center().y + schrift * 0.35)
	draw_string_outline(s, ort, wort, HORIZONTAL_ALIGNMENT_LEFT, -1, schrift, 9, Color(Flaechen.DUNKEL, a))
	draw_string(s, ort, wort, HORIZONTAL_ALIGNMENT_LEFT, -1, schrift, Color(Flaechen.HELL, hell))
