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
## Das feine Modell der Sache in der linken Hand, null bei Kaputtem
var schauding: Schauding
## Was Halten statt Drücken an diesem Liegenden täte, leer heißt nichts
var wort_halten := ""
var _halten := -1.0
var _haelt_an: Kaempfer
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
	if Input.is_action_just_pressed("benutzen") and fistus.abgang.versuche():
		return
	if Input.is_action_just_pressed("benutzen") and is_instance_valid(ziel) and not fistus.ausweicht():
		# Fangen geht auch mitten in einer Handlung
		if not wort_halten.is_empty() and fistus.handlung.is_empty():
			# Kurz oder lang entscheidet sich erst beim Loslassen
			_halten = 0.0
			_haelt_an = ziel
		elif fistus.handlung.is_empty() or (ziel is LoseSache and ziel.flug > 0.0):
			ziel.benutze(fistus)
	elif Input.is_action_just_pressed("konsumieren") and fistus.ist_frei():
		konsumiere()
	_halte(delta)


## E an einem Liegenden: kurz durchsuchen, lang ausziehen
func _halte(delta: float) -> void:
	if _halten < 0.0:
		return
	_halten += delta
	var ganz := Werte.zahl("welt", "ausziehen.halten")
	var kurz := Werte.zahl("welt", "ausziehen.kurz")
	var zieht: bool = fistus.handlung.get("name", "") == "ausziehen"
	if not is_instance_valid(_haelt_an) or not _haelt_an.liegt or not zieht and not fistus.ist_frei():
		_halten = -1.0
	elif not Input.is_action_pressed("benutzen"):
		_halten = -1.0
		if zieht:
			fistus.brich_ab()
		elif not _haelt_an.hinweis(fistus).is_empty():
			_haelt_an.benutze(fistus)
	elif not zieht and _halten >= kurz:
		griffziel = _haelt_an.huefte()
		fistus.figur.spiele("aufheben_boden", ganz - kurz + 0.1, "arme")
		Ton.stimme(fistus, "grunzen")
		fistus.beginne("ausziehen", ganz - kurz, 1.0, func() -> void:
			_halten = -1.0
			if is_instance_valid(_haelt_an):
				_haelt_an.zieh_aus(), 0.0)


func _suche_ziel() -> void:
	ziel = null
	wort = ""
	wort_halten = ""
	if Spiel.szene != null or not fistus.kann_steuern() or fistus.in_pruefung or fistus.angriffe.gepackter or fistus.koerper.schaeumt:
		return
	var weite := Werte.zahl("welt", "benutzen.reichweite")
	var bester := Werte.zahl("welt", "benutzen.winkel")
	var auge := fistus.augen()
	var blick := fistus.blick()
	for n: Node3D in get_tree().get_nodes_in_group("benutzbar"):
		var punkt: Vector3 = n.blickpunkt(auge, blick) if n is Benutzbar else n.griffpunkt()
		var weg := punkt - auge
		# Gemessen wird auf dem Boden, sonst wäre Liegendes nie nah genug
		if Vector2(weg.x, weg.z).length() > weite or absf(weg.y) > 2.2:
			continue
		var winkel := rad_to_deg(blick.angle_to(weg))
		if winkel >= bester or verdeckt(n, punkt, auge) and verdeckt(n, n.griffpunkt(), auge):
			continue
		var h: String = n.hinweis(fistus)
		var lang: String = n.hinweis_halten() if n is Kaempfer else ""
		if h.is_empty() and lang.is_empty():
			continue
		bester = winkel
		ziel = n
		wort = h
		wort_halten = lang


## Liegt eine Wand, Decke oder ein Laufsteg dazwischen? Geprüft wird vom Ding zum Auge: Was in einem Kasten oder Regal
## steckt, sieht dessen Hülle von innen nicht. Über Möbel, die niedriger sind als seine Augen, greift Fistus hinweg.
func verdeckt(n: Node3D, punkt: Vector3, auge: Vector3) -> bool:
	var frage := PhysicsRayQueryParameters3D.create(punkt, auge, Kaempfer.EBENE_WELT)
	var ohne: Array[RID] = [fistus.get_rid()]
	if n is CollisionObject3D:
		ohne.append(n.get_rid())
	for i in 6:
		frage.exclude = ohne
		var da := fistus.get_world_3d().direct_space_state.intersect_ray(frage)
		if da.is_empty():
			return false
		if n.is_ancestor_of(da.collider) or da.collider.is_ancestor_of(n) or _ist_moebel(da, auge):
			ohne.append(da.rid)
			continue
		return true
	return true


func _ist_moebel(da: Dictionary, auge: Vector3) -> bool:
	var koerper: CollisionObject3D = da.collider
	var form := koerper.shape_owner_get_owner(koerper.shape_find_owner(da.shape)) as CollisionShape3D
	if form == null or not form.shape is BoxShape3D and not form.shape is CylinderShape3D:
		return false
	var hoch: float = form.shape.size.y if form.shape is BoxShape3D else form.shape.height
	var oben := form.global_position.y + hoch / 2.0
	return oben < auge.y and oben > fistus.global_position.y + 0.1


## Greift nach etwas, danach wird tat ausgeführt.
func greife(dauer: float, tat: Callable, clip := "benutzen", tempo := 0.6) -> void:
	if not fistus.ist_frei():
		return
	griffziel = ziel.griffpunkt() if is_instance_valid(ziel) else Vector3.INF
	fistus.figur.spiele(clip, dauer + 0.15, "arme")
	fistus.beginne("greifen", dauer, 1.0, tat, tempo)


## Mit beiden Händen in Taschen oder Müll
func wuehle(dauer: float, tat: Callable, clip: String, tempo := 0.4) -> void:
	greife(dauer, tat, clip, tempo)
	if fistus.handlung.get("name", "") == "greifen":
		fistus.handlung.name = "durchsuchen"
		Ton.stimme(fistus, "grunzen")


## Neues in die Hand, das Alte landet heil vor den Füßen.
func nimm(s: Sache) -> void:
	if s.art == "zigarette":
		# Greift er sie gerade aus dem Aschenbecher, ist die Hand erst danach frei
		fistus.handlung = {}
		fistus.glut.nimm("zigarette")
		return
	lege_ab()
	Spiel.hand = s
	Ton.spiele("nehmen", fistus.global_position, "trinken")
	_zeige()


func lege_ab() -> void:
	if Spiel.hand == null or Spiel.hand.pflicht:
		return
	if Spiel.hand.klasse() == "flasche":
		Ton.spiele("flasche_abgestellt", fistus.global_position, "trinken")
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
	if s.art == "loescher":
		_spruehe(s)
		return
	_oeffne(s)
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
			if s.art == "joint":
				# Der Stummel bleibt im Mund, bis er ihn wegschnippt
				fistus.glut._steck_ein("joint")
		s.pflicht = false)


func _spruehe(s: Sache) -> void:
	if not fistus.ist_frei():
		return
	var dauer := Werte.zahl("kampf", "loescher.schaum_dauer")
	fistus.figur.spiele("werfen_links", dauer, "oben")
	Ton.spiele("loescher_zischt", fistus.global_position)
	fistus.beginne("spruehen", dauer, 0.35, func() -> void:
		if Spiel.hand != s:
			return
		s.portionen -= 1
		var vorn := fistus.blick()
		for i in 3:
			Blut._wolke(fistus.augen() + vorn * (0.6 + i * 0.7) + Vector3.DOWN * 0.25, vorn * 2.0, 22, Color("#f2f6fa"), 0.09)
		if Waffen.spruehe(fistus) > 0:
			fistus.sagt(Texte.zufall("waffe.schaum")), 0.5)


## Beim ersten Schluck zischt, ploppt oder klickt es, je nach Gefäß
func _oeffne(s: Sache) -> void:
	if not fistus.ist_frei() or s.portionen < int(Werte.zahl("substanzen", s.substanz() + ".portionen")):
		return
	var klang := ""
	if s.substanz() == "joint":
		klang = "feuerzeug"
	elif s.klasse() == "dose":
		klang = "dose_zischt"
	elif s.klasse() == "flasche":
		klang = "flasche_ploppt" if s.substanz() in ["schnaps", "hanfschnaps"] else "kronkorken"
	if not klang.is_empty():
		Ton.spiele(klang, fistus.global_position, "trinken")


## Zapfhahn, Bong, Bierpong: ohne die Hand zu benutzen
func trinke_direkt(substanz: String, danach := Callable()) -> void:
	if fistus.ist_frei():
		_schlucke(substanz, danach, Konsum.DING.get(substanz, "flasche_braun"))


func _schlucke(substanz: String, danach: Callable, ding := "") -> void:
	var dauer := Werte.zahl("substanzen", substanz + ".dauer")
	var art := Werte.wort("substanzen", substanz + ".art")
	var clip: String = {"kokain": "schniefen", "pilz": "einwerfen", "pille": "einwerfen", "bong": "bong"}.get(substanz, "essen" if art == "essen" else "trinken")
	fistus.figur.spiele(clip, dauer, "arme" if clip == "trinken" else "" if clip == "bong" else "oben")
	schluckt_art = art
	var klang := "gluckern"
	match substanz:
		"joint", "zug": klang = "joint_ziehen"
		"bong": klang = "bong"
		"kokain": klang = "schniefen"
		"zapfhahn": klang = "zapfhahn"
		"shake": klang = "schluerfen"
		_:
			if art == "essen" or substanz in ["pilz", "pille"]:
				klang = "kauen"
	Ton.spiele(klang, fistus.global_position, "trinken")
	fistus.beginne("konsumieren", dauer, Werte.zahl("substanzen", substanz + ".wirkt") / dauer, func() -> void:
		Spiel.koerper.konsumiere(substanz)
		if art == "alkohol":
			Spiel.stand.flecken.bier = minf(Spiel.stand.flecken.bier + Werte.zahl("kampf", "flecken.bier"), 1.0)
		if danach.is_valid():
			danach.call()
		Ereignisse.konsum.emit(substanz)
		_spruch(substanz, art), 0.5)
	fistus.konsum.beginne(substanz, ding)


func _spruch(substanz: String, art: String) -> void:
	if substanz == "alkoholfrei":
		fistus.sagt(Texte.zufall("beleidigung.bier"))
	elif substanz == "shake":
		fistus.sagt(Texte.zufall("fistus.shake"))
	elif substanz == "bierpong":
		fistus.sagt(Texte.zufall("fistus.bierpong"))
	elif art == "essen" and Spiel.zufall.randf() < 0.5:
		fistus.sagt(Texte.zufall("fistus.essen"))
	elif substanz in ["bier", "zapfhahn", "radler", "hugo"] and Spiel.zufall.randf() < Werte.zahl("fistus", "sprueche.bier"):
		fistus.sagt(Texte.zufall("fistus.bier"))


## Ausweichen, Griff oder Sturz: Die Sache bleibt voll in der Hand.
func abgebrochen() -> void:
	fistus.konsum.ende()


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
		var t := Treffer.neu(fistus, "wurf", Werte.zahl("kampf", "wurf." + ("anderes" if s.ist_waffe() else s.klasse())) * Spiel.koerper.staerke())
		t.taumeln = Werte.zahl("kampf", "wurf.taumeln")
		t.blut = 14 if s.klasse() == "flasche" else 0
		if s.ist_waffe():
			t.schaden = Werte.zahl("kampf", s.art + ".wurf") * Spiel.koerper.staerke()
			t.rueckstoss = 1.5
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
	if s.ist_waffe():
		# Ein Tritt oder das Messer nutzt sie nicht ab
		if angriff == s.art:
			_nutze_ab(s)
		return
	match angriff:
		"flasche", "splitter":
			s.schlaege += 1
			s.portionen = 0
			# Der erste Schlag bricht sie am Schädel, danach reicht sie für drei Stiche
			if s.schlaege > int(Werte.zahl("kampf", "splitter.stiche")):
				Spiel.hand = null
				Ton.spiele("glas_splittert", fistus.global_position)
				Teilchen.wirf("scherbe", fistus.figur.handort("Left"), fistus.vorn() * 1.5 + Vector3.UP * 2.0)
		"dose":
			Spiel.hand = null
			Ton.spiele("dose_zerknuellt", fistus.global_position)
		"becher":
			Spiel.hand = null
			Ton.spiele("becher_klatscht", fistus.global_position)


## Jede Waffe hält nur ein paar Treffer aus, am Ende geht sie mit Getöse kaputt
func _nutze_ab(s: Sache) -> void:
	s.schlaege += 1
	if s.schlaege < int(Werte.zahl("kampf", s.art + ".haelt")):
		if Spiel.zufall.randf() < Werte.zahl("fistus", "sprueche.waffe"):
			fistus.sagt(Texte.zufall("waffe." + s.art))
		return
	Spiel.hand = null
	Ton.spiele(Waffen.ARTEN[s.art].ende, fistus.global_position)
	Ereignisse.waffe_hin.emit(s.art)
	if s.art != "huetchen":
		Blut._wolke(fistus.augen() + fistus.blick() * 0.9, fistus.blick(), 18, Waffen.SPLITTER[s.art], 0.05)
	fistus.sagt(Texte.zufall("waffe.hin" if s.art != "huetchen" else "waffe.huetchen"))


func _zeige() -> void:
	# Während der Vorführung zeigt sie den Füllstand, danach wird neu angesetzt
	if fistus.konsum.laeuft:
		return
	var s := Spiel.hand
	var name_ := s.netzname() + str(s.portionen) if s else ""
	if name_ == _zeigt:
		return
	_zeigt = name_
	schauding = Konsum.schau(s) if s else null
	if schauding:
		fistus.figur.fasse(schauding, "Left", Konsum.griff_an(schauding, "Left"))
		return
	# Kaputte Flaschen hält er am Hals, der Bruch zeigt nach oben
	if s and s.ist_waffe():
		fistus.figur.in_hand(s.netz(), "Left", Waffen.ARTEN[s.art].griff)
		return
	var kaputt := s != null and s.schlaege > 0
	fistus.figur.in_hand(s.netz() if s else null, "Left", 0.21 if kaputt else 0.05, kaputt)
