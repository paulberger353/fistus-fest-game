class_name Waffen
## Schlagwaffen aus der Umgebung: Aussehen, Griff und was sie Besonderes können. Zahlen stehen in kampf.cfg unter ihrem Namen.
## Jedes Netz steht aufrecht, unten ist die Griffstelle, die Schlagseite zeigt nach oben.

## clip: Bewegung von außen, griff: Höhe der Faust, klang: beim Treffer, ende: wenn sie hinüber ist
const ARTEN := {
	"huetchen": {"clip": "hieb_links", "griff": 0.10, "klang": "huetchen_ploppt", "ende": "huetchen_ploppt"},
	"zwerg": {"clip": "hieb_links", "griff": 0.10, "klang": "zwerg_kracht", "ende": "zwerg_bricht"},
	"klappstuhl": {"clip": "schwinger", "griff": 0.12, "klang": "stuhl_scheppert", "ende": "stuhl_bricht"},
	"barhocker": {"clip": "schwinger", "griff": 0.10, "klang": "stuhl_scheppert", "ende": "stuhl_bricht"},
	"loescher": {"clip": "hieb_links", "griff": 0.34, "klang": "loescher_dengelt", "ende": "loescher_dengelt"},
	"fisch": {"clip": "hieb_links", "griff": 0.07, "klang": "fisch_klatscht", "ende": "fisch_klatscht"},
	"pfanne": {"clip": "hieb_links", "griff": 0.10, "klang": "pfanne_gong", "ende": "pfanne_gong"},
	"mopp": {"clip": "schwinger", "griff": 0.30, "klang": "mopp_klatscht", "ende": "stuhl_bricht"},
	"staender": {"clip": "schwinger", "griff": 0.30, "klang": "staender", "ende": "stuhl_bricht"},
	"gitarre": {"clip": "schwinger", "griff": 0.14, "klang": "gitarre_schlag", "ende": "gitarre_bricht"},
}

## Farbe der Trümmer am Ende
const SPLITTER := {"zwerg": Color("#c4262c"), "klappstuhl": Color("#8a929c"), "barhocker": Color("#7a4a2c"), "loescher": Color("#f2f6fa"), "fisch": Color("#d8dcd8"),
	"pfanne": Color("#ffd86a"), "mopp": Color("#b8b09a"), "staender": Color("#c0c6d0"), "gitarre": Color("#d8206a")}


static func ist(art: String) -> bool:
	return ARTEN.has(art)


static func netz(art: String) -> Mesh:
	return Kulisse.hole("waffe_" + art, 83, baue(art)).matt


static func baue(art: String) -> Callable:
	return {"huetchen": _huetchen, "zwerg": _zwerg, "klappstuhl": _klappstuhl, "barhocker": _barhocker, "loescher": _loescher,
		"fisch": _fisch, "pfanne": _pfanne, "mopp": _mopp, "staender": _staender, "gitarre": _gitarre}[art]


# --- Wirkung -----------------------------------------------------------------

## Was nur diese Waffe kann, gleich nach einem Treffer bei einer Figur
static func wirke(art: String, z: Kaempfer, t: Treffer) -> void:
	match art:
		"huetchen":
			if not z.liegt:
				z.blind_zeit = maxf(z.blind_zeit, Werte.zahl("kampf", "huetchen.blind"))
				_setze_auf(z)
		"mopp":
			if not (z.ist_boss or z.liegt or z.fliegt) and Spiel.zufall.randf() < Werte.zahl("kampf", "mopp.rutscht"):
				Ton.spiele("ausrutschen", z.global_position)
				z.kippe_um(Werte.zahl("kampf", "mopp.liegt"))
		"gitarre":
			_funken(z.mitte() + Vector3.UP * 0.3, t.richtung)


## Das Hütchen sitzt über den Augen, bis er es wieder herunterzerrt
static func _setze_auf(z: Kaempfer) -> void:
	if z.figur == null or z.has_meta("huetchen"):
		return
	var m := Sache.hole_netz("huetchen")
	z.figur.am_kopf(m, Vector3(0, 0.105, -0.01))
	z.set_meta("huetchen", true)
	# Zieht man ihn aus, bekommt er einen neuen Körper, und das Hütchen ist mit dem alten weg
	var hut: WeakRef = weakref(m)
	var weg := z.create_tween()
	weg.tween_interval(Werte.zahl("kampf", "huetchen.blind"))
	weg.tween_callback(func() -> void:
		z.remove_meta("huetchen")
		if hut.get_ref():
			LoseSache.wirf_hin(Sache.neu("huetchen"), z.global_position + Vector3.UP * 1.7, Vector3(0, 2.0, 0), 0.6)
			hut.get_ref().queue_free())


static func _funken(ort: Vector3, richtung: Vector3) -> void:
	Blut._wolke(ort, richtung, 12, Color("#ffd86a"), 0.03)


## Löschschaum: Wer vor der Düse steht, sieht nichts mehr, und was brennt, geht aus. Gibt zurück, wie viele es erwischt hat.
static func spruehe(f: Fistus) -> int:
	var weit := Werte.zahl("kampf", "loescher.schaum_weit")
	var getroffen := 0
	for k: Kaempfer in f.get_tree().get_nodes_in_group("figuren"):
		var weg := k.global_position - f.global_position
		if k.liegt or weg.length() > weit or rad_to_deg(f.vorn().angle_to(Vector3(weg.x, 0, weg.z))) > 32.0:
			continue
		if f.angriffe._verdeckt(f.get_world_3d().direct_space_state, k):
			continue
		# Ein Boss wischt sich den Schaum weg
		if not k.ist_boss:
			k.blind_zeit = maxf(k.blind_zeit, Werte.zahl("kampf", "loescher.blind"))
		var t := Treffer.neu(f, "loescher", 1.0)
		t.taumeln = 0.6
		t.rueckstoss = 1.0
		k.nimm_treffer(t.ziele(k))
		getroffen += 1
	for b: Node in f.get_tree().get_nodes_in_group("feuer"):
		var feuer := b as Node3D
		if feuer and feuer.global_position.distance_to(f.global_position) < weit + 1.5:
			var stelle := feuer.get_parent()
			while stelle and not stelle.has_method("loesche"):
				stelle = stelle.get_parent()
			if stelle:
				stelle.loesche()
	return getroffen


# --- Aussehen ----------------------------------------------------------------

## Brett mit beliebigem Umriss, dick in z, die Mitte bei z = mitte
static func _scheibe(k: Kulisse, rand: Array, dick: float, ton: Color, mitte := 0.0) -> void:
	var p := PackedVector2Array(rand)
	if Geometry2D.is_polygon_clockwise(p):
		p.reverse()
	var gespiegelt := PackedVector2Array()
	for e in p:
		gespiegelt.append(Vector2(-e.x, e.y))
	k.vieleck(p, dick / 2.0, ton, Transform3D(Basis(), Vector3(0, 0, mitte)))
	k.vieleck(gespiegelt, dick / 2.0, ton, Transform3D(Basis(Vector3.UP, PI), Vector3(0, 0, mitte)))
	for i in p.size():
		var a := p[i]
		var b := p[(i + 1) % p.size()]
		var v := Vector3(0, 0, mitte + dick / 2.0)
		var h := Vector3(0, 0, mitte - dick / 2.0)
		k.viereck(Vector3(a.x, a.y, 0) + h, Vector3(a.x, a.y, 0) + v, Vector3(b.x, b.y, 0) + v, Vector3(b.x, b.y, 0) + h, ton.darkened(0.2))

static func _huetchen(k: Kulisse) -> void:
	k.belag = Kulisse.LACK
	k.streuung = 0.05
	k.quader(Vector3.ZERO, Vector3(0.36, 0.03, 0.36), Color("#d8501c"), 0.03)
	k.drehteil(Vector3(0, 0.03, 0), [[0.0, 0.135], [0.12, 0.105]], Color("#e8602a"), 12)
	k.drehteil(Vector3(0, 0.15, 0), [[0.0, 0.106], [0.09, 0.080]], Color("#efe8dc"), 12)
	k.drehteil(Vector3(0, 0.24, 0), [[0.0, 0.080], [0.10, 0.052]], Color("#e8602a"), 12)
	k.drehteil(Vector3(0, 0.34, 0), [[0.0, 0.053], [0.05, 0.040]], Color("#efe8dc"), 12)
	k.drehteil(Vector3(0, 0.39, 0), [[0.0, 0.040], [0.06, 0.026], [0.062, 0.016]], Color("#d8501c"), 12)
	k.quader(Vector3(0.07, 0.10, 0.085), Vector3(0.05, 0.05, 0.012), Color("#5a3a2a"), 0.01, 38.0)


static func _zwerg(k: Kulisse) -> void:
	k.belag = Kulisse.LACK
	k.streuung = 0.05
	k.drehteil(Vector3.ZERO, [[0.0, 0.095], [0.025, 0.100], [0.03, 0.085]], Color("#4e7a34"), 10)
	for s: float in [-1.0, 1.0]:
		k.kugel(Vector3(s * 0.042, 0.045, 0.045), 0.034, Color("#4a2c1c"), 7)
		k.rohr(Vector3(s * 0.085, 0.21, 0.0), Vector3(s * 0.072, 0.125, 0.07), 0.020, Color("#2f5fa8"), 7)
		k.kugel(Vector3(s * 0.068, 0.118, 0.080), 0.022, Color("#e8b090"), 7)
		k.kugel(Vector3(s * 0.026, 0.272, 0.062), 0.010, Color("#fbf4e8"), 6)
		k.kugel(Vector3(s * 0.025, 0.272, 0.071), 0.005, Color("#1c1a20"), 5)
		k.kugel(Vector3(s * 0.042, 0.250, 0.055), 0.015, Color("#e87a68"), 6)
	k.drehteil(Vector3(0, 0.03, 0), [[0.0, 0.070], [0.06, 0.086], [0.12, 0.090], [0.19, 0.066], [0.205, 0.040]], Color("#2f5fa8"), 11)
	k.drehteil(Vector3(0, 0.105, 0), [[0.0, 0.092], [0.022, 0.092]], Color("#3a2418"), 11)
	k.quader(Vector3(0, 0.104, 0.090), Vector3(0.034, 0.026, 0.010), Color("#e0b03a"), 0.004)
	k.kugel(Vector3(0, 0.262, 0), 0.070, Color("#e8b090"), 9)
	k.kugel(Vector3(0, 0.254, 0.072), 0.018, Color("#d87a6a"), 7)
	# Bart in Zotteln
	for i in 7:
		var x := (i - 3) * 0.019
		k.drehteil(Vector3(x, 0.232 - absf(x) * 0.1, 0.052), [[0.0, 0.017], [0.05, 0.014], [0.085 - absf(x) * 0.6, 0.003]], Color("#f0ece2"), 6, Basis(Vector3.RIGHT, PI * 0.93))
	k.drehteil(Vector3(0, 0.292, -0.004), [[0.0, 0.076], [0.02, 0.070], [0.08, 0.045], [0.15, 0.018], [0.185, 0.003]], Color("#c4262c"), 11, Basis(Vector3.RIGHT, -0.12))


static func _klappstuhl(k: Kulisse) -> void:
	k.streuung = 0.06
	k.belag = Kulisse.LACK
	var rahmen := Color("#8a929c")
	for s: float in [-1.0, 1.0]:
		k.rohr(Vector3(s * 0.19, 0.0, 0.0), Vector3(s * 0.19, 0.86, 0.0), 0.013, rahmen, 7)
		k.rohr(Vector3(s * 0.165, 0.04, 0.035), Vector3(s * 0.165, 0.62, 0.035), 0.012, rahmen, 7)
		k.kugel(Vector3(s * 0.178, 0.42, 0.018), 0.018, Color("#5a6068"), 6)
		k.walze(Vector3(s * 0.19, -0.012, 0), 0.017, 0.03, Color("#24242a"), 7)
	for h: float in [0.05, 0.86]:
		k.rohr(Vector3(-0.19, h, 0), Vector3(0.19, h, 0), 0.013, rahmen, 7)
	k.belag = Kulisse.STOFF
	k.quader(Vector3(0, 0.62, 0.0), Vector3(0.36, 0.20, 0.022), Color("#2f7a8a"), 0.012)
	k.quader(Vector3(0, 0.20, 0.022), Vector3(0.32, 0.34, 0.026), Color("#2f7a8a"), 0.012)
	for i in 3:
		k.quader(Vector3(-0.10 + i * 0.10, 0.20, 0.0355), Vector3(0.022, 0.34, 0.002), Color("#e0d8c0"))
	k.quader(Vector3(0.09, 0.66, 0.012), Vector3(0.09, 0.06, 0.003), Color("#e8c84a"), 0.004, 12.0)


static func _barhocker(k: Kulisse) -> void:
	k.streuung = 0.06
	k.belag = Kulisse.HOLZ
	var holz := Color("#7a4a2c")
	for i in 4:
		var w := PI / 4.0 + i * PI / 2.0
		var unten := Vector3(cos(w) * 0.17, 0.0, sin(w) * 0.17)
		k.rohr(unten, Vector3(cos(w) * 0.095, 0.60, sin(w) * 0.095), 0.017, holz, 7)
		var naechst := w + PI / 2.0
		k.rohr(Vector3(cos(w) * 0.142, 0.22, sin(w) * 0.142), Vector3(cos(naechst) * 0.142, 0.22, sin(naechst) * 0.142), 0.011, Color("#a8803a"), 6)
	k.belag = Kulisse.STOFF
	k.drehteil(Vector3(0, 0.60, 0), [[0.0, 0.160], [0.02, 0.172], [0.055, 0.168], [0.075, 0.130], [0.080, 0.02]], Color("#a02838"), 14)
	k.belag = Kulisse.LACK
	k.drehteil(Vector3(0, 0.606, 0), [[0.0, 0.174], [0.014, 0.174]], Color("#d8a83a"), 14)
	k.kugel(Vector3(0.07, 0.678, 0.05), 0.016, Color("#e8a0b8"), 6)


static func _loescher(k: Kulisse) -> void:
	k.streuung = 0.04
	k.belag = Kulisse.LACK
	k.drehteil(Vector3.ZERO, [[0.0, 0.066], [0.012, 0.074], [0.30, 0.074], [0.34, 0.058], [0.36, 0.026], [0.385, 0.024]], Color("#c81e22"), 13)
	k.drehteil(Vector3(0, 0.10, 0), [[0.0, 0.0752], [0.14, 0.0752]], Color("#f0e8d8"), 13)
	for i in 3:
		k.quader(Vector3(-0.032 + i * 0.032, 0.15, 0.0755), Vector3(0.02, 0.05, 0.003), [Color("#c81e22"), Color("#e8a02a"), Color("#c81e22")][i])
	k.belag = Kulisse.METALL
	k.quader(Vector3(0, 0.385, 0.0), Vector3(0.045, 0.03, 0.045), Color("#4a4e58"), 0.006)
	k.quader(Vector3(0, 0.415, 0.045), Vector3(0.030, 0.012, 0.13), Color("#2a2c34"), 0.004)
	k.quader(Vector3(0, 0.445, 0.05), Vector3(0.030, 0.012, 0.14), Color("#c81e22"), 0.004)
	k.drehteil(Vector3(-0.034, 0.395, 0), [[0.0, 0.018], [0.008, 0.018]], Color("#e8e4d8"), 9, Basis(Vector3.BACK, PI / 2.0))
	# Schlauch
	var p := [Vector3(0, 0.395, -0.03), Vector3(0.05, 0.40, -0.07), Vector3(0.095, 0.33, -0.05), Vector3(0.098, 0.20, 0.0), Vector3(0.090, 0.12, 0.02)]
	for i in p.size() - 1:
		k.rohr(p[i], p[i + 1], 0.011, Color("#1e1e24"), 7)
	k.drehteil(Vector3(0.090, 0.125, 0.02), [[0.0, 0.012], [0.06, 0.022]], Color("#1e1e24"), 9, Basis(Vector3.RIGHT, PI))


static func _fisch(k: Kulisse) -> void:
	k.streuung = 0.08
	k.belag = Kulisse.LACK
	var haut := Color("#7a96a8")
	# Er hält ihn am Schwanz
	for s: float in [-1.0, 1.0]:
		_scheibe(k, [Vector2(0, 0.075), Vector2(s * 0.085, -0.035), Vector2(s * 0.035, -0.01), Vector2(0, 0.02)], 0.014, haut.darkened(0.25))
	var ringe := [[0.05, 0.016], [0.12, 0.040], [0.22, 0.066], [0.34, 0.078], [0.44, 0.070], [0.53, 0.046], [0.58, 0.018]]
	for i in ringe.size() - 1:
		var a: Array = ringe[i]
		var b: Array = ringe[i + 1]
		var ecken := 12
		for j in ecken:
			var w := TAU * j / ecken
			var v := TAU * (j + 1) / ecken
			var p := func(r: Array, x: float) -> Vector3: return Vector3(cos(x) * r[1], r[0], sin(x) * r[1] * 0.48)
			var hell := cos(w + 0.26) > 0.35
			k.viereck(p.call(a, w), p.call(b, w), p.call(b, v), p.call(a, v), k.schwanke(Color("#d8dcd8") if hell else haut))
	for s: float in [-1.0, 1.0]:
		k.kugel(Vector3(-0.012, 0.525, s * 0.024), 0.014, Color("#f4f0e4"), 7)
		k.kugel(Vector3(-0.012, 0.527, s * 0.035), 0.007, Color("#15151a"), 6)
	_scheibe(k, [Vector2(-0.055, 0.20), Vector2(-0.118, 0.27), Vector2(-0.066, 0.38)], 0.010, haut.darkened(0.3))
	_scheibe(k, [Vector2(0.050, 0.18), Vector2(0.066, 0.27), Vector2(0.105, 0.20)], 0.010, haut.darkened(0.3))
	# Reif, er kommt aus dem Kühlraum
	for i in 16:
		var h := 0.14 + k.zufall.randf() * 0.36
		k.kugel(Vector3(k.zufall.randf_range(-0.04, 0.04), h, (0.032 if i % 2 else -0.032)), 0.007, Color("#eaf6ff"), 5)


static func _pfanne(k: Kulisse) -> void:
	k.streuung = 0.05
	k.belag = Kulisse.HOLZ
	k.drehteil(Vector3.ZERO, [[0.0, 0.012], [0.01, 0.017], [0.15, 0.014], [0.17, 0.010]], Color("#3a2418"), 8)
	k.belag = Kulisse.METALL
	k.quader(Vector3(0, 0.16, 0), Vector3(0.022, 0.11, 0.010), Color("#3c4048"), 0.003)
	var quer := Basis(Vector3.RIGHT, PI / 2.0)
	k.drehteil(Vector3(0, 0.40, -0.022), [[0.0, 0.118], [0.006, 0.126], [0.040, 0.146], [0.044, 0.146]], Color("#2c2f36"), 18, quer)
	k.drehteil(Vector3(0, 0.40, 0.0225), [[0.0, 0.140], [0.0005, 0.02]], Color("#4a4e58"), 18, quer)
	# Rest vom Spiegelei
	k.belag = Kulisse.LACK
	k.drehteil(Vector3(0.03, 0.42, 0.024), [[0.0, 0.050], [0.004, 0.042]], Color("#f4efe0"), 9, quer)
	k.kugel(Vector3(0.034, 0.424, 0.028), 0.016, Color("#f0a82a"), 7)


static func _mopp(k: Kulisse) -> void:
	k.streuung = 0.08
	k.belag = Kulisse.HOLZ
	k.drehteil(Vector3.ZERO, [[0.0, 0.012], [0.01, 0.015], [1.02, 0.015]], Color("#b88a50"), 8)
	k.belag = Kulisse.LACK
	k.drehteil(Vector3(0, 1.0, 0), [[0.0, 0.020], [0.05, 0.036], [0.08, 0.036]], Color("#2f6ab0"), 9)
	k.belag = Kulisse.STOFF
	for i in 26:
		var w := i * 2.4
		var r := 0.022 + 0.016 * (i % 3)
		var ab := Vector3(cos(w) * r, 1.07, sin(w) * r)
		var knick := ab + Vector3(cos(w) * 0.055, 0.09 + k.zufall.randf() * 0.04, sin(w) * 0.055)
		var ende := knick + Vector3(cos(w) * 0.05, -0.05 - k.zufall.randf() * 0.10, sin(w) * 0.05)
		var ton := k.schwanke(Color("#b8b09a") if i % 4 else Color("#7a7058"))
		k.rohr(ab, knick, 0.012, ton, 5)
		k.rohr(knick, ende, 0.011, ton, 5)


static func _staender(k: Kulisse) -> void:
	k.streuung = 0.04
	k.belag = Kulisse.METALL
	k.drehteil(Vector3.ZERO, [[0.0, 0.13], [0.012, 0.13], [0.022, 0.03], [0.03, 0.014]], Color("#24262e"), 14)
	k.drehteil(Vector3(0, 0.03, 0), [[0.0, 0.012], [0.70, 0.012]], Color("#c0c6d0"), 8)
	k.drehteil(Vector3(0, 0.70, 0), [[0.0, 0.018], [0.05, 0.018]], Color("#24262e"), 9)
	k.drehteil(Vector3(0, 0.75, 0), [[0.0, 0.008], [0.42, 0.008]], Color("#c0c6d0"), 8)
	k.drehteil(Vector3(0, 1.15, 0), [[0.0, 0.014], [0.12, 0.020], [0.13, 0.022]], Color("#2a2c34"), 9)
	k.kugel(Vector3(0, 1.305, 0), 0.036, Color("#9aa0ac"), 9)
	k.drehteil(Vector3(0, 1.293, 0), [[0.0, 0.0375], [0.012, 0.0375]], Color("#d8a83a"), 10)


static func _gitarre(k: Kulisse) -> void:
	k.streuung = 0.04
	# Kopf unten, er packt sie am Hals
	k.belag = Kulisse.HOLZ
	k.quader(Vector3(0, -0.02, 0), Vector3(0.062, 0.12, 0.018), Color("#d8a860"), 0.012)
	for i in 6:
		k.kugel(Vector3(0.040 if i % 2 else -0.040, 0.0 + (i / 2) * 0.034, 0), 0.010, Color("#e0e2e8"), 5)
	k.quader(Vector3(0, 0.09, 0), Vector3(0.044, 0.44, 0.022), Color("#5a321c"), 0.006)
	for i in 10:
		k.quader(Vector3(0, 0.12 + i * 0.038, 0.0115), Vector3(0.044, 0.003, 0.002), Color("#d8d4c8"))
	k.belag = Kulisse.LACK
	var korpus := [Vector2(-0.030, 0.47), Vector2(0.030, 0.47), Vector2(0.100, 0.40), Vector2(0.135, 0.44), Vector2(0.120, 0.56), Vector2(0.105, 0.64), Vector2(0.155, 0.76),
		Vector2(0.140, 0.86), Vector2(0.060, 0.90), Vector2(-0.060, 0.90), Vector2(-0.140, 0.86), Vector2(-0.155, 0.76), Vector2(-0.105, 0.64), Vector2(-0.120, 0.56), Vector2(-0.150, 0.40), Vector2(-0.110, 0.38)]
	_scheibe(k, korpus, 0.045, Color("#d8206a"))
	_scheibe(k, [Vector2(-0.075, 0.55), Vector2(0.080, 0.55), Vector2(0.070, 0.66), Vector2(0.100, 0.78), Vector2(-0.060, 0.80), Vector2(-0.085, 0.66)], 0.006, Color("#f4ecdc"), 0.0235)
	k.belag = Kulisse.METALL
	for h: float in [0.60, 0.70]:
		k.quader(Vector3(0, h, 0.029), Vector3(0.066, 0.024, 0.008), Color("#24242c"), 0.003)
	k.quader(Vector3(0, 0.79, 0.027), Vector3(0.07, 0.018, 0.012), Color("#c8ccd4"), 0.003)
	for i in 6:
		k.rohr(Vector3(-0.0165 + i * 0.0066, 0.10, 0.0145), Vector3(-0.0165 + i * 0.0066, 0.80, 0.036), 0.0011, Color("#e8e8f0"), 3)
