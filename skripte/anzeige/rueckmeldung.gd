class_name Rueckmeldung
extends Control
## Sofort sichtbar, was gerade passiert ist: Treffer am Zielpunkt, Genommenes an der linken Hand, Gesperrtes mit kurzem Rütteln.

var _treffer := 0.0
var _schwer := false
var _liegt := 0.0
var _nein := 0.0
var _meldungen: Array[Dictionary] = []
var _hand: Sache


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)


func _ready() -> void:
	_hand = Spiel.hand
	Ereignisse.treffer.connect(func(t: Treffer, z: Node) -> void:
		if t.taeter is Fistus and z != t.taeter:
			_treffer = 1.0
			_schwer = t.schwer or t.wirft_um or t.toetet)
	Ereignisse.liegt.connect(func(_wer: Kaempfer, _tot: bool, durch_fistus: bool) -> void:
		if durch_fistus:
			_liegt = 1.0)
	Ereignisse.konsum.connect(func(was: String) -> void:
		var mehr := Werte.zahl("substanzen", was + ".pegel")
		var heil := Werte.zahl("substanzen", was + ".heilt")
		if mehr > 0.0:
			melde("+%d %% %s" % [roundi(mehr), Texte.text("anzeige.pegel")], Flaechen.GELB)
		if heil > 0.0:
			melde("+%d %s" % [roundi(heil), Texte.text("anzeige.leben")], Wegweiser.TOENE.heilt))
	Ereignisse.entdeckt.connect(func(name_: String, zahl: int, alle: int) -> void:
		melde(Texte.text("anzeige.entdeckt") % [zahl, alle, Texte.text(name_)], Flaechen.GELB)
		Ton.spiele("pappe", null, "koerper"))


## Kurze Zeile über der linken Hand
func melde(text: String, ton := Flaechen.HELL) -> void:
	if text.is_empty():
		return
	for m in _meldungen:
		if m.text == text:
			m.rest = Werte.zahl("welt", "hervorheben.meldung")
			return
	_meldungen.append({"text": text, "ton": ton, "rest": Werte.zahl("welt", "hervorheben.meldung"), "alter": 0.0})
	if _meldungen.size() > 3:
		_meldungen.pop_front()


## Etwas geht gerade nicht: Zielpunkt rüttelt, dazu der Grund
func gesperrt(grund: String) -> void:
	_nein = 1.0
	melde(grund, Color("#ff8a78"))


func zeige(f: Fistus, delta: float) -> void:
	_treffer = maxf(_treffer - delta * 4.5, 0.0)
	_liegt = maxf(_liegt - delta * 2.2, 0.0)
	_nein = maxf(_nein - delta * 3.0, 0.0)
	for m in _meldungen:
		m.rest -= delta
		m.alter += delta
	_meldungen = _meldungen.filter(func(m: Dictionary) -> bool: return m.rest > 0.0)
	if Spiel.hand != _hand:
		_hand = Spiel.hand
		if _hand:
			melde("+ " + Dingname.von_sache(_hand), Flaechen.HELL)
	_pruefe_gesperrt(f)
	queue_redraw()


func _pruefe_gesperrt(f: Fistus) -> void:
	if Spiel.szene != null or not f.kann_steuern() or f.in_pruefung:
		return
	if Input.is_action_just_pressed("benutzen") and f.haende.ziel == null and not f.angriffe.gepackter:
		for n: Node3D in get_tree().get_nodes_in_group("benutzbar"):
			var zu: bool = n is Tuer and n.verschlossen and not n.offen or n is Benutzbar and not n.aktiv and not n.grund.is_empty()
			if zu and n.global_position.distance_to(f.global_position) < 2.6 and f.vorn().dot((n.global_position - f.global_position).normalized()) > 0.6:
				gesperrt(Texte.text("gesperrt.tuer") if n.grund.is_empty() else n.grund)
				return
		gesperrt(Texte.text("gesperrt.nichts"))
	elif Input.is_action_just_pressed("konsumieren"):
		if Spiel.hand == null:
			gesperrt(Texte.text("gesperrt.hand"))
		elif not Spiel.hand.voll():
			gesperrt(Texte.text("gesperrt.leer"))
	elif Input.is_action_just_pressed("werfen") and Spiel.hand == null and not f.angriffe.gepackter:
		gesperrt(Texte.text("gesperrt.hand"))


## Versatz des Zielpunkts beim Rütteln
func ruetteln() -> float:
	return sin(_nein * 30.0) * 11.0 * _nein


func _draw() -> void:
	var m := size / 2.0
	if _treffer > 0.0:
		var ton := Color("#ff5a3a") if _schwer else Color("#fff3d8")
		var a := lerpf(30.0, 17.0, _treffer) * (1.35 if _schwer else 1.0)
		for w: float in [PI / 4.0, 3.0 * PI / 4.0, 5.0 * PI / 4.0, 7.0 * PI / 4.0]:
			var d := Vector2.from_angle(w)
			draw_line(m + d * a, m + d * (a + 17.0), Color(Flaechen.DUNKEL, _treffer), 9.0, true)
			draw_line(m + d * a, m + d * (a + 16.0), Color(ton, _treffer), 5.0, true)
	if _liegt > 0.0:
		var r := lerpf(78.0, 30.0, _liegt)
		for i in 8:
			var d := Vector2.from_angle(TAU * i / 8.0 + 0.2)
			var q := d.orthogonal() * 7.0 * _liegt
			draw_colored_polygon(PackedVector2Array([m + d * r + q, m + d * (r + 26.0), m + d * r - q]), Color(Flaechen.GELB, _liegt))
	if _nein > 0.0:
		var o := m + Vector2(ruetteln(), 0)
		draw_line(o + Vector2(-13, -13), o + Vector2(13, 13), Color("#ff6a5a", _nein), 6.0, true)
		draw_line(o + Vector2(13, -13), o + Vector2(-13, 13), Color("#ff6a5a", _nein), 6.0, true)
	var s := Flaechen.schrift("blase")
	var y := size.y - 330.0
	for i in _meldungen.size():
		var e := _meldungen[_meldungen.size() - 1 - i]
		var da := clampf(e.alter * 8.0, 0.0, 1.0)
		var weg := clampf(e.rest * 3.0, 0.0, 1.0)
		# Lange Zeilen rücken nach links, rechts daneben steht die Krawatte
		var breite := s.get_string_size(e.text, HORIZONTAL_ALIGNMENT_LEFT, -1, 30).x
		var ort := Vector2(maxf(minf(size.x / 2.0 - 560.0, size.x / 2.0 - 295.0 - breite), 24.0) - (1.0 - da) * 40.0, y - i * 40.0)
		draw_string_outline(s, ort, e.text, HORIZONTAL_ALIGNMENT_LEFT, -1, 30, 10, Color(Flaechen.DUNKEL, weg))
		draw_string(s, ort, e.text, HORIZONTAL_ALIGNMENT_LEFT, -1, 30, Color(e.ton, weg))
