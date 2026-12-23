class_name Haende
extends Node
## Die linke Hand: benutzen, nehmen, ablegen, konsumieren, werfen. Was darin steckt, steht in Spiel.hand.

## Nach jedem Diebstahl, zeuge ist null, wenn niemand hinsah
signal geklaut(zeuge: Kaempfer)

var fistus: Fistus
## Das Ding, auf das Fistus gerade schaut
var ziel: Node3D
var wort := ""

## Für die Ich-Sicht: was gerade geschluckt wird und wohin die Hand beim Nehmen geht
var schluckt_art := ""
var beidhaendig := false
var griffziel := Vector3.INF

var _zeigt := "?"
var _such := 0.0


func _physics_process(delta: float) -> void:
	_zeige()
	_such -= delta
	if _such <= 0.0:
		_such = 0.05
		_suche_ziel()
	if Spiel.szene != null or not fistus.kann_steuern() or fistus.in_pruefung:
		return
	if Input.is_action_just_pressed("benutzen") and is_instance_valid(ziel) and not fistus.ausweicht():
		# Fangen geht auch mitten in einer Handlung
		if fistus.handlung.is_empty() or (ziel is LoseSache and ziel.flug > 0.0):
			ziel.benutze(fistus)
	elif Input.is_action_just_pressed("konsumieren") and fistus.ist_frei():
		konsumiere()


func _suche_ziel() -> void:
	ziel = null
	wort = ""
	if Spiel.szene != null or not fistus.kann_steuern() or fistus.in_pruefung or fistus.angriffe.gepackter:
		return
	var weite := Werte.zahl("welt", "benutzen.reichweite")
	var bester := Werte.zahl("welt", "benutzen.winkel")
	var auge := fistus.augen()
	var blick := fistus.blick()
	for n: Node3D in get_tree().get_nodes_in_group("benutzbar"):
		var punkt: Vector3 = n.griffpunkt()
		var weg := punkt - auge
		# Gemessen wird auf dem Boden, sonst wäre Liegendes nie nah genug
		if Vector2(weg.x, weg.z).length() > weite or absf(weg.y) > 2.2:
			continue
		var winkel := rad_to_deg(blick.angle_to(weg))
		if winkel >= bester:
			continue
		var h: String = n.hinweis(fistus)
		if h.is_empty():
			continue
		bester = winkel
		ziel = n
		wort = h


## Greift nach etwas, danach wird tat ausgeführt.
func greife(dauer: float, tat: Callable, clip := "benutzen", tempo := 0.6) -> void:
	if not fistus.ist_frei():
		return
	griffziel = ziel.griffpunkt() if is_instance_valid(ziel) else Vector3.INF
	fistus.figur.spiele(clip, dauer + 0.15, "arme")
	fistus.beginne("greifen", dauer, 1.0, tat, tempo)


## Neues in die Hand, das Alte landet heil vor den Füßen.
func nimm(s: Sache) -> void:
	lege_ab()
	Spiel.hand = s
	Ton.spiele("nehmen", fistus.global_position, "trinken")
	_zeige()


func lege_ab() -> void:
	if Spiel.hand == null or Spiel.hand.pflicht:
		return
	LoseSache.wirf_hin(Spiel.hand, fistus.global_position + fistus.vorn() * 0.5 + Vector3.UP * 0.25)
	Spiel.hand = null
	_zeige()


func leere() -> void:
	Spiel.hand = null
	_zeige()


## Diebstahl zählt, je nachdem ob jemand hinsah
func melde_diebstahl(ort: Vector3) -> void:
	var z := Spiel.zone.zeuge()
	Ereignisse.schandtat.emit("klauen" if z else "klauen_heimlich", ort, null)
	if z:
		z.beklaut("")
	if Spiel.zufall.randf() < 0.3:
		fistus.sagt(Texte.zufall("fistus.klauen"))
	geklaut.emit(z)


func konsumiere() -> void:
	var s := Spiel.hand
	if s == null or not s.voll():
		return
	_schlucke(s.substanz(), func() -> void:
		if Spiel.hand != s:
			return
		s.portionen -= 1
		if s.art == "rest":
			Ereignisse.schandtat.emit("reste", fistus.global_position, null)
			if s.kippe:
				fistus.sagt(Texte.zufall("fistus.kippe"))
		if s.portionen <= 0 and not s.bleibt_leer():
			Spiel.hand = null
		s.pflicht = false)


## Zapfhahn, Bong, Bierpong: ohne die Hand zu benutzen
func trinke_direkt(substanz: String, danach := Callable()) -> void:
	if fistus.ist_frei():
		_schlucke(substanz, danach)


func _schlucke(substanz: String, danach: Callable) -> void:
	var dauer := Werte.zahl("substanzen", substanz + ".dauer")
	fistus.figur.spiele("trinken", dauer, "arme")
	var art := Werte.wort("substanzen", substanz + ".art")
	schluckt_art = art
	var klang := "gluckern"
	match substanz:
		"joint": klang = "joint_ziehen"
		"bong": klang = "bong"
		"kokain": klang = "schniefen"
		"zapfhahn": klang = "zapfhahn"
		"shake": klang = "schluerfen"
		_:
			if art == "essen" or substanz in ["pilz", "pille"]:
				klang = "kauen"
	Ton.spiele(klang, fistus.global_position, "trinken")
	fistus.beginne("konsumieren", dauer, 1.0, func() -> void:
		Spiel.koerper.konsumiere(substanz)
		if art == "alkohol":
			Spiel.stand.flecken.bier = minf(Spiel.stand.flecken.bier + Werte.zahl("kampf", "flecken.bier"), 1.0)
		if danach.is_valid():
			danach.call()
		Ereignisse.konsum.emit(substanz)
		_spruch(substanz, art), 0.5)


func _spruch(substanz: String, art: String) -> void:
	if substanz == "alkoholfrei":
		fistus.sagt(Texte.zufall("beleidigung.bier"))
	elif substanz == "shake":
		fistus.sagt(Texte.zufall("fistus.shake"))
	elif substanz == "bierpong":
		fistus.sagt(Texte.zufall("fistus.bierpong"))
	elif art == "essen" and Spiel.zufall.randf() < 0.5:
		fistus.sagt(Texte.zufall("fistus.essen"))
	elif substanz in ["bier", "zapfhahn", "radler", "hugo"] and Spiel.zufall.randf() < 0.35:
		fistus.sagt(Texte.zufall("fistus.bier"))


## Ausweichen, Griff oder Sturz: Die Sache bleibt voll in der Hand.
func abgebrochen() -> void:
	pass


func wirf() -> void:
	var s := Spiel.hand
	if s == null or s.pflicht:
		return
	var dauer := Werte.zahl("kampf", "wurf.dauer") / Spiel.koerper.tempo()
	fistus.figur.spiele("werfen_links", dauer, "oben")
	fistus.beginne("wurf", dauer, Figur.treffermoment("werfen_links"), func() -> void:
		if Spiel.hand != s:
			return
		Spiel.hand = null
		var t := Treffer.neu(fistus, "wurf", Werte.zahl("kampf", "wurf." + s.klasse()) * Spiel.koerper.staerke())
		t.taumeln = Werte.zahl("kampf", "wurf.taumeln")
		t.blut = 14 if s.klasse() == "flasche" else 0
		var richtung := fistus.blick()
		var g := Geschoss.neu(t, s.netz(), fistus.augen() + richtung * 0.4 + Vector3.DOWN * 0.1, richtung * Werte.zahl("kampf", "wurf.tempo") + Vector3.UP * 1.2)
		g.sache = s
		g.weite = Werte.zahl("kampf", "wurf.weite")
		Spiel.zone.add_child(g), 0.6)


## Nach einem Treffer mit der Sache in der Hand
func hat_getroffen(angriff: String) -> void:
	var s := Spiel.hand
	if s == null:
		return
	match angriff:
		"flasche", "splitter":
			s.schlaege += 1
			s.portionen = 0
			if s.schlaege >= 3:
				Spiel.hand = null
		"dose":
			Spiel.hand = null
			Ton.spiele("dose_zerknuellt", fistus.global_position)
		"becher":
			Spiel.hand = null
			Ton.spiele("becher_klatscht", fistus.global_position)


func _zeige() -> void:
	var name_ := Spiel.hand.netzname() if Spiel.hand else ""
	if name_ == _zeigt:
		return
	_zeigt = name_
	# Kaputte Flaschen hält er am Hals, der Bruch zeigt nach oben
	var kaputt := name_.ends_with("ohne_boden") or name_.ends_with("zacken")
	fistus.figur.in_hand(Spiel.hand.netz() if Spiel.hand else null, "Left", 0.21 if kaputt else 0.05, kaputt)
