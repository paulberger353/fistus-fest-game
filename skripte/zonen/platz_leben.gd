class_name PlatzLeben
extends Node
## Wer und was dem Vorplatz seine Geschichten gibt: Schläfer, Uwe, Musiker, Busfahrer, Eisbeutel, dazu der Inhalt der Entdeckungen
## und das Vorspiel an der Tür, das ohne Worte zeigt, wen Jannik und Kai hereinlassen.

const DACH := PlatzEbenen.DACH
const RAMPE := PlatzEbenen.RAMPE
const PAVILLON := PlatzEbenen.PAVILLON
const HEMDTON := Color("#1f8c9a")
## So weit rückt Kai bei Gedränge zur Seite, den Weg zur Tür hält er dabei frei
const VON_DER_TUER := Vector3(0.45, 0, 0.9)

var zone: Zone
var bau: Bau
var _hupt := 0
var _akkord := 1.5
var _musiker: Statist
## 0 wartet, 1 beide gehen vor, 2 das Hemd geht hinein, 3 vorbei
var _vorspiel := 0
## So lange lässt Jannik noch die Knöchel knacken
var _knackt := 0.0
var _uhr := 0.0
var _gedraengel := 9.0
var _stufe := 0
var _winkt := 0.0
var _mit_hemd: Gast
var _ohne_hemd: Gast


static func neu(zone_: Zone) -> PlatzLeben:
	var l := PlatzLeben.new()
	l.zone = zone_
	l.bau = zone_.bau
	return l


func baue() -> void:
	_haltestelle()
	_penthouse()
	_falschlieferung()
	_akkordspieler()
	_beet()
	_baugrube()
	_bus()
	_leergut()
	_tuer()
	_sitzende()
	_fahrer()
	_zettel()
	_lichter()
	var k := Node3D.new()
	k.name = "Leben"
	zone.add_child(k)
	Kulisse.haenge_an(k, Kulisse.hole("platz_leben", 91, _male), true)


## Kleidungsstück, das irgendwo liegt oder jemand trägt: E zieht es sofort an.
func _kleid(teil: String, ort: Vector3, knoten: Node3D, danach := Callable()) -> Benutzbar:
	var b := Benutzbar.neu(Texte.text("wort.klauen"), ort)
	b.netz = knoten
	b.benutzt.connect(func() -> void:
		Spiel.fistus.haende.greife(Werte.zahl("welt", "klauen.tisch"), func() -> void:
			if not b.aktiv:
				return
			b.aktiv = false
			if is_instance_valid(knoten):
				knoten.queue_free()
			var alt := Aussehen.ziehe_an(teil)
			Spiel.stand.zaehle("klamotten")
			if not alt.is_empty() and alt != teil:
				zone.add_child(Hosenflug.teil(alt, Spiel.fistus))
			Aussehen.wende_an(Spiel.fistus.figur, -1, Spiel.stand.kleidung, true)
			Ton.spiele("nehmen", b.global_position)
			Spiel.fistus.haende.melde_diebstahl(b.global_position)
			if danach.is_valid():
				danach.call()))
	zone.add_child(b)
	return b


## Netz eines Kleidungsstücks, das mit der Unterseite auf y = 0 steht
func _teilnetz(teil: String) -> Node3D:
	var n := Sache.hole_netz(teil) as MeshInstance3D
	var k := n.get_aabb()
	n.position = -Vector3(k.get_center().x, k.position.y, k.get_center().z)
	var halter := Node3D.new()
	halter.add_child(n)
	return halter


func _haltestelle() -> void:
	# Im freien Spiel ist der Bananenmann wach und sitzt drinnen bei Harry
	if Spiel.ist_frei():
		return
	var s := Schlaefer.im_schlaf("banane", Vector3(-3.7, 0.47, 13.9), 90.0, Sache.neu("flasche_braun"))
	s.saetze = "banane.schlaeft"
	s.name_text = "Schläfer"
	zone.add_child(s)


func _penthouse() -> void:
	var uwe := Schlaefer.im_schlaf("gast_24", Vector3(-23.05, DACH + 0.31, 0.85), 20.0, null, Color("#d8a03a"))
	uwe.saetze = "uwe.schlaeft"
	uwe.name_text = "Uwe"
	uwe.stimme = "mann_tief"
	zone.add_child(uwe)
	Aussehen.trage(uwe.figur, "sonnenbrille")
	var brille := _kleid("sonnenbrille", uwe.kopf() - Vector3.UP * 0.2, null, func() -> void: Aussehen.nimm_ab(uwe.figur, "sonnenbrille"))
	brille.hoehe = 0.0
	var v := Vorrat.neu("penthouse", Vector3(-24.7, DACH + 0.03, 0.65))
	v.platz(["joint"], Vector3(0, 0, 0)).platz(["joint"], Vector3(0.18, 0, 0.06)).platz(["schnaps"], Vector3(-0.35, 0, 0.05))
	zone.add_child(v)
	# Lager für Wurfgeschosse, gleich an der Mauerlücke
	bau.sperre(Vector3(-20.75, DACH, -0.9), Vector3(0.42, 0.34, 0.9))
	var leer := Vorrat.neu("dachkisten", Vector3(-20.75, DACH + 0.36, -0.9), false)
	for i in 5:
		leer.platz(["flasche_braun", "flasche_gruen"], Vector3(0.06 * (i % 2) - 0.03, 0, -0.32 + i * 0.16))
	zone.add_child(leer)
	bau.licht(Vector3(-23, DACH + 1.9, 0.2), Color("#ffb878"), 1.8, 5.0)
	_nenne(Vector3(-21.3, DACH, -1.9), 0.85, "wort.klingeln", func(_f: Node3D) -> void:
		Ton.spiele("probeton", Vector3(-21.3, DACH + 0.9, -1.9))
		uwe.sagt(Texte.zufall("uwe.klingel")))


## Etwas, das auf E antwortet
func _nenne(ort: Vector3, hoehe: float, wort: String, tat: Callable) -> Benutzbar:
	var b := Benutzbar.neu(Texte.text(wort), ort)
	b.hoehe = hoehe
	b.benutzt.connect(func() -> void: tat.call(Spiel.fistus))
	zone.add_child(b)
	return b


func _falschlieferung() -> void:
	for i in 3:
		var x := -30.7 + i * 0.75
		var kiste := bau.ding("lieferkiste_%d" % (i + 1), Vector3(x, RAMPE, -1.75), Vector3(0.62, 0.9, 0.44), 1, "kisten_rutschen")
		kiste.mit(Einrichtung.hole("alkoholfrei_%d" % i, 20 + i, _male_alkoholfrei))
		kiste.fallrichtung = Vector3.BACK
	_nenne(Vector3(-29.95, RAMPE, -1.75), 0.7, "wort.nehmen", func(f: Node3D) -> void:
		f.haende.greife(Werte.zahl("welt", "klauen.tisch"), func() -> void:
			Ton.spiele("flasche_abgestellt", f.global_position, "trinken")
			f.sagt(Texte.zufall("fistus.alkoholfrei"))))
	# Dahinter steht eine echte
	bau.sperre(Vector3(-27.4, RAMPE, -1.75), Vector3(0.62, 0.3, 0.44))
	var v := Vorrat.neu("lieferwagen", Vector3(-27.4, RAMPE + 0.31, -1.75))
	for i in 6:
		v.platz(["flasche_gruen", "flasche_braun"], Vector3(-0.2 + (i % 3) * 0.2, 0, -0.09 + 0.18 * floorf(i / 3.0)))
	zone.add_child(v)
	bau.licht(Vector3(-29.5, 3.6, -2.6), Color("#cfe4ff"), 2.4, 6.5)


func _male_alkoholfrei(k: Kulisse) -> void:
	for i in 3:
		var y := i * 0.3
		var dreh := k.zufall.randf_range(-5.0, 5.0)
		k.quader(Vector3(0, y, 0), Vector3(0.6, 0.27, 0.42), k.schwanke(Color("#3a6a9a"), 0.12), 0.02, dreh)
		k.quader(Vector3(0, y + 0.06, 0.212), Vector3(0.36, 0.13, 0.012), Color("#e8e4d8"), 0.0, dreh)
		k.quader(Vector3(0, y + 0.1, 0.22), Vector3(0.26, 0.03, 0.01), Color("#3a6a9a"), 0.0, dreh)
	for i in 10:
		k.rohr(Vector3(-0.24 + (i % 5) * 0.12, 0.84, -0.1 + 0.2 * floorf(i / 5.0)), Vector3(-0.24 + (i % 5) * 0.12, 0.95, -0.1 + 0.2 * floorf(i / 5.0)), 0.02, Color("#8a4a20"), 5)


func _akkordspieler() -> void:
	_musiker = Statist.neu("gast_12", Vector3(29.6, PAVILLON, -5.5), 205.0, "gitarre", Color("#6a4a7a"))
	_musiker.saetze = "musiker"
	_musiker.name_text = "Musiker"
	_musiker.pause = Vector2(12.0, 20.0)
	_musiker.add_child(Einrichtung.hole("gitarre", 12, _male_gitarre))
	zone.add_child(_musiker)
	bau.sperre(Vector3(29.6, PAVILLON, -5.5), Vector3(0.5, 1.7, 0.4))
	var hut := _teilnetz("hut")
	hut.position = Vector3(29.1, PAVILLON + 0.21, -4.5)
	hut.rotation = Vector3(PI, 0.4, 0)
	zone.add_child(hut)
	for i in 2:
		var m := Bau.klotz(Vector3(0, 0, 0), Vector3(0.05, 0.008, 0.05), Color("#e8c850"), 0.3)
		m.position = Vector3(29.06 + i * 0.07, PAVILLON + 0.07, -4.5 + 0.04 * i)
		zone.add_child(m)
		hut.tree_exiting.connect(m.queue_free)
	_kleid("hut", Vector3(29.1, PAVILLON + 0.15, -4.5), hut, _zwei_euro)


## Endlich zwei Euro. Kurz darauf rollen sie in den Gully.
func _zwei_euro() -> void:
	Spiel.fistus.sagt(Texte.text("fistus.zwei_euro"))
	_musiker.sagt(Texte.text("musiker.hut"))
	await zone.get_tree().create_timer(2.6, false).timeout
	if not is_instance_valid(zone) or not is_inside_tree() or Spiel.fistus == null:
		return
	Ton.spiele("zahn_faellt", Spiel.fistus.global_position)
	await zone.get_tree().create_timer(0.7, false).timeout
	if is_instance_valid(zone) and is_inside_tree() and Spiel.fistus:
		Spiel.fistus.sagt(Texte.text("fistus.gully"))


## Vor der Brust, Hals nach links oben. Die einzige Saite liegt obenauf.
func _male_gitarre(k: Kulisse) -> void:
	k.lage = Transform3D(Basis(Vector3.FORWARD, deg_to_rad(20.0)), Vector3(0.08, 1.06, -0.23))
	k.belag = Kulisse.HOLZ
	for r: Array in [[Vector3(0.14, 0, 0), 0.19], [Vector3(-0.08, 0, 0), 0.15]]:
		k.rohr(r[0] - Vector3(0, 0, 0.045), r[0] + Vector3(0, 0, 0.045), r[1], Color("#b8743a"), 12)
	k.quader(Vector3(-0.42, -0.025, -0.02), Vector3(0.5, 0.05, 0.035), Color("#5a3820"))
	k.quader(Vector3(-0.72, -0.045, -0.02), Vector3(0.14, 0.09, 0.03), Color("#3a2416"))
	k.belag = -1
	k.rohr(Vector3(0.02, 0, -0.048), Vector3(0.02, 0, -0.052), 0.05, Color("#1c120c"), 10)
	k.quader(Vector3(0.2, -0.05, -0.055), Vector3(0.03, 0.1, 0.02), Color("#2a1a10"))
	k.rohr(Vector3(0.2, 0, -0.07), Vector3(-0.7, 0, -0.05), 0.003, Color("#e8e4d8"), 3)
	# Die anderen fünf hängen gerissen herunter
	for i in 5:
		k.rohr(Vector3(-0.66, -0.03 + i * 0.015, -0.05), Vector3(-0.7 - 0.03 * i, -0.16 - 0.04 * (i % 3), -0.07), 0.002, Color("#c8c4b8"), 3)


func _beet() -> void:
	var v := Vorrat.neu("beet", Vector3(27, 0.32, -13.1))
	for i in 3:
		v.platz(["joint"], Vector3(-0.7 + i * 0.7, 0, 0.1 * (i % 2)))
	zone.add_child(v)


func _baugrube() -> void:
	var p := _teilnetz("pylon")
	p.position = Vector3(9.9, 0, 21.0)
	zone.add_child(p)
	_kleid("pylon", p.position + Vector3.UP * 0.2, p)
	var v := Vorrat.neu("baugrube", Vector3(6.5, 0.05, 22.6))
	v.platz(["flasche_braun"], Vector3.ZERO).platz(["dose"], Vector3(0.22, 0, 0.12))
	zone.add_child(v)
	_radio()


## Im Zelt läuft seit 2019 ein Radio.
func _radio() -> void:
	var r: Node3D = load("res://skripte/figuren/stimme.gd").new()
	r.position = Vector3(6.6, 0.4, 23.2)
	zone.add_child(r)
	var uhr := Timer.new()
	uhr.wait_time = 14.0
	uhr.autostart = true
	uhr.timeout.connect(func() -> void:
		if Spiel.fistus and Spiel.szene == null and zone.fistus_nah(r.global_position, 6.0):
			Ton.spiele("radio_rauschen", r.global_position)
			Ereignisse.sprechblase.emit(r, Texte.zufall("radio.baugrube"), 0.0))
	r.add_child(uhr)


func _bus() -> void:
	var fahrer: Node3D = load("res://skripte/figuren/stimme.gd").new()
	fahrer.stimme = "mann_tief"
	fahrer.position = Vector3(-8.6, 2.0, 18.7)
	zone.add_child(fahrer)
	_nenne(Vector3(-9.2, 0, 18.7), 1.2, "wort.ansprechen", func(_f: Node3D) -> void:
		var saetze := Texte.alle("busfahrer")
		Ereignisse.sprechblase.emit(fahrer, saetze[_hupt % saetze.size()], 0.0)
		_hupt += 1
		if _hupt % 2 == 0:
			hupe())


## Alle in Hörweite drehen sich um, auch die Leute in der Schlange.
func hupe() -> void:
	var ort := Vector3(-9.2, 1.2, 18.7)
	Ton.spiele("bus_hupt", ort, "kampf", "Geraeusche", 40.0)
	Ablenkung.melde(ort, Werte.zahl("welt", "ablenken.hupe"), Werte.zahl("welt", "ablenken.hupe_dauer"))


func _leergut() -> void:
	var a := Leergutautomat.new()
	a.kennung = "leergutautomat"
	a.groesse = Vector3(2.4, 1.6, 1.2)
	a.position = Vector3(-14.5, 0, 14)
	bau.fest.add_child(a)
	a.mit(Platzmoebel.altglas()).modell().rotation.y = PI
	for i in 3:
		var l := LoseSache.wirf_hin(Sache.neu(["flasche_gruen", "flasche_braun", "flasche_braun"][i], false), Vector3(-15.0 + i * 0.4, 0.1, 13.0 - 0.1 * i))
		l.set_meta("leergut", true)


## Sie sitzen auf dem, was nicht umkippt
func _sitzende() -> void:
	for a: Array in [["gast_14", Vector3(-10.4, 0, -1.2), Vector3(-9, 0, -0.5), "Seit wann", "sitzt.tonne", Color("#7a4a2a")], ["gast_21", Vector3(24.0, 0, -7.0), Vector3(26, 0, -7.0), "Seit Dienstag", "sitzt.park", Color("#4a6a5a")]]:
		var weg: Vector3 = a[2] - a[1]
		var s := Statist.neu(a[0], a[1], rad_to_deg(atan2(-weg.x, -weg.z)), "sitzen_reden" if a[4] == "sitzt.tonne" else "sitzen", a[5])
		s.saetze = a[4]
		s.name_text = a[3]
		s.wort = Texte.text("wort.ansprechen")
		s.tat = func(_f: Node3D) -> void: s.sagt(Texte.zufall(a[4]))
		zone.add_child(s)
		bau.sperre(a[1] + Vector3.UP * 0.43, Vector3(0.44, 0.85, 0.44))


## Zwei Fahrer spielen um Pfandflaschen, einer sucht am Kombi seinen Schlüssel
func _fahrer() -> void:
	for a: Array in [["gast_09", Vector3(-28.6, 0, 2.7), Vector3(-27.6, 0, 3.5), "boden_sitzen", "Müllfahrer", "fahrer.spiel", Color("#e07a2a")], ["gast_17", Vector3(-27.5, 0, 3.7), Vector3(-28.4, 0, 2.9), "boden_sitzen", "Lieferfahrer", "fahrer.spiel", Color("#3a6a9a")],
			["gast_16", Vector3(7.35, 0, 8.3), Vector3(9, 0, 8.0), "ducken", "Fahrer", "fahrer.schluessel", Color("#6a4a3a")]]:
		var weg: Vector3 = a[2] - a[1]
		var s := Statist.neu(a[0], a[1], rad_to_deg(atan2(-weg.x, -weg.z)), a[3], a[6])
		s.saetze = a[5]
		s.name_text = a[4]
		s.pause = Vector2(14.0, 24.0)
		s.wort = Texte.text("wort.ansprechen")
		s.tat = func(_f: Node3D) -> void: s.sagt(Texte.zufall(a[5]))
		zone.add_child(s)
		bau.sperre(a[1], Vector3(0.6, 1.0, 0.6))


## Jeder Raum hat sein eigenes Licht
func _lichter() -> void:
	bau.licht(Vector3(-16.7, 2.5, 5.9), Color("#a8ffb0"), 1.5, 4.5)
	zone.add_child(Bau.klotz(Vector3(-16.86, 2.32, 5.9), Vector3(0.05, 0.05, 1.1), Color("#c8ffd0"), 2.2))
	zone.add_child(PlatzBoden.gluehwuermchen(Vector3(30.6, 1.0, 6.0), Vector3(2.6, 0.8, 7.0)))
	zone.add_child(PlatzBoden.gluehwuermchen(Vector3(23.0, 1.0, -9.0), Vector3(1.8, 0.8, 5.0)))
	# Warnblinker am Müllwagen, seit Dienstag
	var warn := bau.licht(Vector3(-32.5, 2.7, 6.2), Color("#ffa020"), 2.6, 7.0)
	var uhr := Timer.new()
	uhr.wait_time = 0.55
	uhr.autostart = true
	uhr.timeout.connect(func() -> void: warn.visible = not warn.visible)
	warn.add_child(uhr)


## Vor der Tür: Eisbeutel, Schild mit Hemd, Strichliste
func _tuer() -> void:
	var o := Vector3(13.3, 0, -13.2)
	var sitz := bau.sperre(o, Vector3(0.62, 0.43, 0.44))
	sitz.rotation_degrees.y = 90.0
	sitz.add_child(Platzmoebel.kistensitz(1))
	var m := Statist.neu("gast_03", o + Vector3(-0.31, 0, 0), 90.0, "sitzen", Color("#4a5a6a"))
	m.saetze = "eisbeutel"
	m.name_text = "Verprügelter"
	m.hoerweite = 5.0
	m.wort = Texte.text("wort.ansprechen")
	m.tat = func(_f: Node3D) -> void: m.sagt(Texte.zufall("eisbeutel"))
	zone.add_child(m)
	m.figur.halte_oben("eisbeutel", "oben")
	m.figur.laufe(0.0)  # Statisten rufen das nur einmal beim Aufstellen
	m.figur.in_hand(Einrichtung.hole("eisbeutel", 3, func(k: Kulisse) -> void:
		k.kugel(Vector3(0, 0.1, 0), 0.085, Color("#8ac4e8"), 8)
		k.rohr(Vector3(0, 0.17, 0), Vector3(0, 0.23, 0), 0.028, Color("#e8f0f4"), 7)), "Right", 0.1)
	_stelle(Einrichtung.hole("hemdschild", 5, _male_hemdschild), Vector3(2.7, 1.05, -15.72))
	bau.tafel(Texte.alle("schild.strichliste")[0], Vector3(9.75, 1.38, -15.8), 0, 0.085, Color("#2a211c"), Color("#d8ccb0"), "papier", 0.8)


## Müllsack durchgestrichen, daneben das Hemd mit Haken
func _male_hemdschild(k: Kulisse) -> void:
	k.quader(Vector3(0, 1.45, 0), Vector3(1.5, 0.95, 0.04), Color("#e8e0c8"), 0.02)
	k.quader(Vector3(0, 1.42, -0.01), Vector3(1.6, 1.01, 0.03), Color("#2a2434"), 0.02)
	# Links der Müllsack
	var x := -0.38
	_feld(k, [Vector3(x - 0.2, 1.55, 0.05), Vector3(x + 0.2, 1.55, 0.05), Vector3(x + 0.23, 1.85, 0.05), Vector3(x + 0.05, 2.08, 0.05), Vector3(x - 0.05, 2.08, 0.05), Vector3(x - 0.23, 1.85, 0.05)], Color("#26262e"))
	_feld(k, [Vector3(x - 0.09, 2.17, 0.052), Vector3(x - 0.03, 2.05, 0.052), Vector3(x + 0.03, 2.05, 0.052), Vector3(x + 0.09, 2.17, 0.052)], Color("#26262e"))
	for s: float in [-1.0, 1.0]:
		_feld(k, [Vector3(x - s * 0.24, 1.54, 0.06), Vector3(x - s * 0.3, 1.58, 0.06), Vector3(x + s * 0.24, 2.24, 0.06), Vector3(x + s * 0.3, 2.2, 0.06)], Color("#d0302a"))
	# Rechts das Hawaiihemd mit Blüten
	x = 0.3
	_feld(k, [Vector3(x - 0.17, 1.58, 0.05), Vector3(x + 0.17, 1.58, 0.05), Vector3(x + 0.17, 2.12, 0.05), Vector3(x - 0.17, 2.12, 0.05)], HEMDTON)
	for s: float in [-1.0, 1.0]:
		var e: Array = [Vector3(x + s * 0.17, 2.12, 0.05), Vector3(x + s * 0.17, 1.92, 0.05), Vector3(x + s * 0.27, 1.84, 0.05), Vector3(x + s * 0.34, 1.98, 0.05)]
		_feld(k, e, HEMDTON.lightened(0.1))
	_feld(k, [Vector3(x - 0.06, 2.12, 0.055), Vector3(x, 1.98, 0.055), Vector3(x + 0.06, 2.12, 0.055)], Color("#d9a07a"))
	for p: Vector2 in [Vector2(-0.1, 1.68), Vector2(0.09, 1.76), Vector2(-0.07, 1.9), Vector2(0.11, 1.98), Vector2(0.03, 1.64)]:
		for i in 5:
			var w := TAU * i / 5.0
			var m := Vector3(x + p.x + cos(w) * 0.028, p.y + sin(w) * 0.028, 0.058)
			_feld(k, [m + Vector3(-0.02, -0.016, 0), m + Vector3(0.02, -0.016, 0), m + Vector3(0.02, 0.016, 0), m + Vector3(-0.02, 0.016, 0)], Color("#f0b030") if p.x > 0 else Color("#f2efe8"))
	_feld(k, [Vector3(0.52, 1.66, 0.06), Vector3(0.58, 1.58, 0.06), Vector3(0.62, 1.66, 0.06), Vector3(0.56, 1.72, 0.06)], Color("#3fae4a"))
	_feld(k, [Vector3(0.57, 1.6, 0.061), Vector3(0.62, 1.58, 0.061), Vector3(0.74, 1.88, 0.061), Vector3(0.68, 1.9, 0.061)], Color("#3fae4a"))


## Gewölbte Fläche nach vorn, egal wie herum die Ecken aufgezählt sind
static func _feld(k: Kulisse, ecken: Array, ton: Color) -> void:
	for i in range(1, ecken.size() - 1):
		var a: Vector3 = ecken[0]
		var b: Vector3 = ecken[i]
		var c: Vector3 = ecken[i + 1]
		if (b - a).cross(c - a).z > 0.0:
			k.dreieck(a, c, b, ton)
		else:
			k.dreieck(a, b, c, ton)


## Kleine Schilder mit Geschichte
func _zettel() -> void:
	for z: Array in [["container", Vector3(-17, 1.05, -10.62), 0.0, 0.075, "papier", 1.2], ["denkmal", Vector3(30.6, 0.62, 3.62), 0.0, 0.07, "blech", 0.9]]:
		bau.tafel(Texte.alle("schild." + z[0])[0], z[1], z[2], z[3], Color("#2a211c"), Color("#d8ccb0"), z[4], z[5])


	# Winges Aufsteller: Das „frisch" hat er selbst durchgestrichen
	zone.add_child(Bau.klotz(Vector3(15.5, 0, -4.5), Vector3(0.05, 0.95, 0.75), Color("#3a2a20")))
	bau.sperre(Vector3(15.5, 0, -4.5), Vector3(0.2, 0.95, 0.75))
	bau.tafel(Texte.alle("schild.heute")[0], Vector3(15.46, 0.72, -4.5), -90, 0.12, Color("#f3efe9"), Color("#20382c"), "blech", 0.6)
	bau.tafel(Texte.alle("schild.heute")[1], Vector3(15.46, 0.34, -4.5), -90, 0.12, Color("#f0c84a"), Color("#20382c"), "blech", 0.6)
	var strich := Bau.klotz(Vector3.ZERO, Vector3(0.012, 0.028, 0.6), Color("#d0302a"))
	strich.position = Vector3(15.43, 0.67, -4.5)
	strich.rotation_degrees.x = 9.0
	zone.add_child(strich)


func _stelle(n: Node3D, ort: Vector3) -> void:
	n.position = ort
	zone.add_child(n)


func _male(k: Kulisse) -> void:
	# Denkmal im Park: ohne Kopf, dafür mit Pylon
	k.stelle(Vector3(30.6, 0, 3.2))
	var stein := Color("#7a7a86")
	k.quader(Vector3.ZERO, Vector3(1.0, 0.16, 1.0), stein.darkened(0.2), 0.03)
	k.quader(Vector3(0, 0.16, 0), Vector3(0.78, 0.75, 0.78), stein, 0.04)
	k.drehteil(Vector3(0, 0.91, 0), [[0.0, 0.2], [0.3, 0.26], [0.75, 0.2], [1.05, 0.3], [1.25, 0.26], [1.34, 0.1]], stein.lightened(0.08), 9)
	k.rohr(Vector3(-0.26, 2.05, 0), Vector3(-0.5, 1.6, -0.12), 0.075, stein, 6)
	k.rohr(Vector3(0.26, 2.05, 0), Vector3(0.62, 2.5, -0.1), 0.075, stein, 6)
	k.drehteil(Vector3(0.02, 2.24, 0), [[0.0, 0.2], [0.03, 0.2], [0.035, 0.14], [0.2, 0.09], [0.42, 0.03]], Color("#e2561f"), 9)
	k.stelle(Vector3.ZERO)
	# Bordstein vor der Haltestelle
	var stein2 := Color("#8a8a92")
	for i in 16:
		k.quader(Vector3(-8.7 + i * 0.5, 0, 12.7), Vector3(0.48, 0.05, 0.16), k.schwanke(stein2, 0.14), 0.01, k.zufall.randf_range(-3.0, 3.0) if i % 3 == 0 else 0.0)
	# Pfandspiel der Fahrer: Kronkorken und Scheine auf einer Kiste
	for i in 9:
		k.drehteil(Vector3(-28.0 + k.zufall.randf_range(-0.4, 0.4), 0.003, 3.2 + k.zufall.randf_range(-0.4, 0.4)), [[0.0, 0.028], [0.012, 0.022]], [Color("#d8a83a"), Color("#b83a30"), Color("#3a7a5a")][i % 3], 7)


# --- Vorspiel an der Tür --------------------------------------------------

## Zwei Leute an der Tür: Das Hemd kommt hinein, der Pulli nicht.
func beginne_vorspiel() -> void:
	if _vorspiel != 0:
		return
	_vorspiel = 1
	_uhr = 0.0
	var h := Hawaiigast.neuer()
	h.kennung = ""
	h.modell = "hawaiigast"
	h.ton_farbe = Color.WHITE
	h.groesse = 1.0
	h.sache = null
	h.steht_fest = false
	h.hemd_weg.connect(zone.hemd_genommen)
	_mit_hemd = _probe(h, Vector3(1.6, 0, -4.4))
	var p := Gast.neu("meckerer")
	p.nimm_modell("gast_08")
	_ohne_hemd = _probe(p, Vector3(0.4, 0, -4.0))


func _probe(g: Gast, ort: Vector3) -> Gast:
	g.kleider.clear()
	g.position = ort
	g._platzwechsel = 1000.0
	zone.add_child(g)
	# Beide haben etwas vor und plaudern unterwegs nicht
	g.treiben = null
	return g


func spielt() -> bool:
	return _vorspiel == 1 or _vorspiel == 2


func brich_ab() -> void:
	# Hat inzwischen jemand anders die Tür aufbekommen, bleibt sie auf
	if _vorspiel == 2 and zone.tuer.offen and zone.lage in [1, 2] and zone.schlange.lage == Schlange.Lage.RUHIG:
		zone.tuer.schliesse()
	for g in [_mit_hemd, _ohne_hemd]:
		if is_instance_valid(g) and g.global_position.z < -15.4:
			g.queue_free()  # Er war schon drin
		elif is_instance_valid(g) and _bereit(g):
			g.verlasse_platz()
			g.tut = Gast.Tut.GEHT
	_vorspiel = 3


## Steht jemand davon gerade noch und spielt mit?
static func _bereit(g: Gast) -> bool:
	return is_instance_valid(g) and not (g.liegt or g.wuetend or g.gepackt or g.fliegt) and g.tut == Gast.Tut.ALLTAG


## Zwei schubsen sich in der Schlange, und beide Türsteher recken den Hals. So sieht man, was die Tür frei macht.
func _lebe_an_der_tuer(delta: float) -> void:
	var f := Spiel.fistus
	if f == null or Spiel.szene != null or zone.lage != 1 or zone.schlange.lage != Schlange.Lage.RUHIG:
		return
	var stufe: int = zone.schlange.provokationen
	if stufe > _stufe:
		_werde_unruhig(stufe)
	_stufe = stufe
	if spielt():
		return
	_gedraengel -= delta
	if _gedraengel <= 0.0 and Kaempfer.weit(f.global_position, zone.schlange.global_position) < 16.0:
		_gedraengel = Spiel.zufall.randf_range(16.0, 26.0)
		draengle()
	_winkt -= delta
	var nah: bool = not zone.hat_hemd() and Kaempfer.weit(f.global_position, zone.kante.global_position) < 6.0
	if _knackt > 0.0:
		_knackt -= delta
		if _knackt <= 0.0 and nah:
			zone.kante.figur.spiele("heranwinken", 0.0, "oben")
	elif _winkt <= 0.0 and nah:
		# Erst knacken die Knöchel, dann lockt der Finger
		_winkt = 14.0
		_knackt = Bewegungen.laenge("knoechel")
		zone.kante.schau_hin(f.global_position, _knackt + Bewegungen.laenge("heranwinken"))
		zone.kante.figur.spiele("knoechel", 0.0, "oben")
		Ton.spiele("knie_knackt", zone.kante.global_position + Vector3.UP * 1.4, "koerper")


## Je Provokation wird es sichtbarer: erst drehen sich Köpfe, dann gehen Fäuste hoch, Kai kommt der Schlange entgegen
func _werde_unruhig(stufe: int) -> void:
	var mitte: Vector3 = zone.schlange.global_position
	for g: Gast in zone.schlange.gaeste():
		if not _bereit(g):
			continue
		g.lenke_ab(mitte, 20.0, 2.0 + stufe)
		if stufe >= 2 and Spiel.zufall.randf() < 0.6:
			g.figur.spiele("rufen" if Spiel.zufall.randf() < 0.5 else "faeuste_hoch", 1.6, "oben")
	zone.kante.schau_hin(mitte, 3.0 + stufe)
	zone.strich.schau_hin(mitte, 3.0 + stufe)
	zone.strich.tritt_weg(VON_DER_TUER, 3.0 + stufe)
	zone.strich.figur.spiele("rufen", 1.4, "oben")


func draengle() -> bool:
	var reihe: Array = zone.schlange.gaeste().filter(func(g: Gast) -> bool: return _bereit(g) and g.sache == null and g.kennung.is_empty())
	for a: Gast in reihe:
		for b: Gast in reihe:
			if a == b or a.global_position.distance_to(b.global_position) > 2.3:
				continue
			a.schaue_zu(b.global_position)
			a.figur.spiele("schieben", 0.9, "oben")
			b.figur.spiele("treffer_brust", 0.6, "oben")
			a.sagt(Texte.zufall("schlange.draengeln"))
			for t: Tuersteher in [zone.kante, zone.strich]:
				t.schau_hin(b.global_position, 3.5)
			zone.strich.tritt_weg(VON_DER_TUER, 3.5)
			return true
	return false


func _physics_process(delta: float) -> void:
	_spiele_akkord(delta)
	_lebe_an_der_tuer(delta)
	if _vorspiel == 0 or _vorspiel == 3:
		return
	_uhr += delta
	if zone.lage != 1 or _uhr > 40.0 or not _bereit(_ohne_hemd) or _vorspiel == 1 and not _bereit(_mit_hemd):
		brich_ab()
		return
	if _vorspiel == 1:
		if _schicke(_mit_hemd, Vector3(5.6, 0, -11.2)) and _schicke(_ohne_hemd, Vector3(6.9, 0, -9.6)):
			_vorspiel = 2
			_uhr = 0.0
			zone.kante.sagt(Texte.text("tuersteher.hemd_rein"))
			zone.tuer.oeffne()
	elif is_instance_valid(_mit_hemd):
		if _uhr > 1.2 and _schicke(_mit_hemd, Vector3(6, 0, -17.2)):
			_mit_hemd.queue_free()
			_mit_hemd = null
			zone.tuer.schliesse()
			_uhr = 0.0
	elif _uhr >= 2.4:
		zone.strich.sagt(Texte.text("tuersteher.pulli_raus"))
		brich_ab()
	else:
		_schicke(_ohne_hemd, Vector3(6, 0, -11.2))


## Dort ist jetzt sein Platz, den Weg geht er selbst. Wahr, wenn er da ist.
func _schicke(g: Gast, ort: Vector3) -> bool:
	if g.platz.get("ort", Vector3.INF) != ort:
		g.nimm_platz(zone.platz(ort.x, ort.z, 6, -15))
	return g.abstand_zu(ort) < 0.6


## Immer derselbe Akkord, solange man ihn hören kann
func _spiele_akkord(delta: float) -> void:
	_akkord -= delta
	if _akkord <= 0.0:
		_akkord = Bewegungen.laenge("gitarre")
		if Spiel.fistus and Kaempfer.weit(Spiel.fistus.global_position, _musiker.global_position) < 18.0:
			Ton.spiele("akkord", _musiker.global_position + Vector3.UP, "umgebung")


## Er kippt nie, jeder Tritt scheppert und lenkt alle in der Nähe ab.
class Leergutautomat extends Zerstoerbar:
	var _still := 0.0

	func _physics_process(delta: float) -> void:
		_still -= delta

	func nimm_treffer(t: Treffer) -> bool:
		if not (t.angriff in ["tritt", "schwer", "kopfnuss", "raserei"] or Waffen.ist(t.angriff)) or _still > 0.0:
			return false
		_still = 0.6
		Ton.spiele("glas_splittert", global_position)
		Ton.spiele("tritt", global_position)
		Ablenkung.melde(global_position, Werte.zahl("welt", "ablenken.leergut"), Werte.zahl("welt", "ablenken.leergut_dauer"))
		var drin: Node3D = get_node_or_null("Drin")
		if drin == null:
			drin = load("res://skripte/figuren/stimme.gd").new()
			drin.name = "Drin"
			drin.position = Vector3(0, 1.4, 0)
			add_child(drin)
		Ereignisse.sprechblase.emit(drin, Texte.zufall("leergut.flucht"), 0.0)
		return true

	func zerstoere(_durch_fistus: bool) -> void:
		pass
