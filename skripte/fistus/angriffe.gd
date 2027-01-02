class_name Angriffe
extends Node
## Alle Schläge, Würfe und das Packen. Zahlen aus kampf.cfg, Stärke aus Koerper.

signal zugeschlagen(angriff: String)

const CLIPS := {"leicht": "schlag_rechts", "schwer": "haken", "kopfnuss": "kopfnuss_satz", "tritt": "tritt", "flasche": "hieb_links",
	"splitter": "stich_links", "dose": "hieb_links", "becher": "hieb_links", "messer": "stich", "schwingen": "schwinger", "gepackten_werfen": "schwinger"}

var fistus: Fistus
var konter: Konter
var gepackter: Kaempfer
## Sekunden, die die Schlagtaste schon gehalten wird, unter 0 heißt nicht
var gehalten := -1.0
var schwuenge := 0
var messer_zeit := 0.0
## Sekunden, bis die nächste Kopfnuss geht
var kopf_pause := 0.0
## So lange kann er die Kopfnuss schon, ohne sie einmal benutzt zu haben
var _kopf_ungenutzt := 0.0

var _links := false
var _packzeit := 0.0
var _holt_aus := false
var _klinge: Node3D


func _physics_process(delta: float) -> void:
	if fistus == null:
		return
	if messer_zeit > 0.0:
		messer_zeit -= delta
		if messer_zeit <= 0.0:
			fistus.figur.in_hand(null, "Right")
	kopf_pause = maxf(kopf_pause - delta, 0.0)
	_erinnere_an_kopfnuss(delta)
	_halte_gepackten(delta)
	if Spiel.szene != null or not fistus.kann_steuern():
		gehalten = -1.0
		_holt_aus = false
		return
	_schlagtaste(delta)
	if konter.uebernommen or not fistus.ist_frei():
		return
	if Input.is_action_just_pressed("treten"):
		schlage("tritt")
	elif Input.is_action_just_pressed("kopfnuss"):
		kopfnuss()
	elif Input.is_action_just_pressed("zustechen") and Spiel.stand.dauerhaft.messer:
		schlage("messer")
	elif Input.is_action_just_pressed("packen") and Spiel.kann("packen") and not fistus.in_pruefung:
		if gepackter:
			lass_los()
		else:
			packe()
	elif Input.is_action_just_pressed("werfen"):
		if gepackter:
			_wirf_gepackten()
		else:
			fistus.haende.wirf()
	elif Input.is_action_just_pressed("raserei") and Spiel.kann("raserei") and Spiel.koerper.wut >= 100.0:
		fistus.beginne_raserei()


func _schlagtaste(delta: float) -> void:
	if Input.is_action_just_pressed("schlagen"):
		if _nimmt_statt_schlag():
			fistus.haende.ziel.benutze(fistus)
			return
		gehalten = 0.0
	if gehalten < 0.0:
		return
	if Input.is_action_pressed("schlagen"):
		gehalten += delta
		if gehalten > 0.12 and not _holt_aus and fistus.ist_frei() and gepackter == null:
			_holt_aus = true
			var clip := clip_zu(_schwerer()[0])
			var bis := Figur.treffermoment(clip) - Werte.zahl("kampf", "allgemein.vorlauf")
			fistus.figur.spiele(clip, Bewegungen.laenge(clip) * 20.0, "oben", bis)
		return
	var schwer := gehalten >= Werte.zahl("kampf", "schwer.ausholen")
	if not fistus.ist_frei():
		# Taste während eines Schlags: kurz merken, dann folgt der nächste
		if fistus.handlung.is_empty() or fistus.handlung.zeit < fistus.handlung.dauer * 0.5:
			gehalten = -1.0
			_holt_aus = false
		return
	gehalten = -1.0
	_holt_aus = false
	if gepackter:
		schlage("schwingen")
	elif schwer:
		var a := _schwerer()
		schlage(a[0], a[1])
	else:
		schlage(leichter())


## Zeigt der Punkt auf eine Sache und steht niemand davor, greift er mit der Schlagtaste zu.
func _nimmt_statt_schlag() -> bool:
	var z := fistus.haende.ziel
	if not is_instance_valid(z) or z is Kaempfer or z is Holztor or z is Statist or gepackter or fistus.in_pruefung or Spiel.kampf.laeuft() or not fistus.ist_frei():
		return false
	return _figuren(2.4).all(func(k: Kaempfer) -> bool: return rad_to_deg(fistus.vorn().angle_to(k.global_position - fistus.global_position)) > 35.0)


## Hält er die Schlagtaste zum schweren Schlag?
func holt_aus() -> bool:
	return _holt_aus


func schwerer_name() -> String:
	return _schwerer()[0]


func brich_ausholen_ab() -> void:
	gehalten = -1.0
	if _holt_aus:
		_holt_aus = false
		fistus.figur.loese()


## Angriff mit der Sache in der Hand, sonst mit der Faust
func leichter() -> String:
	var s := Spiel.hand
	if s and s.ist_waffe():
		return s.art
	if s == null or not Spiel.kann("flasche") or not s.ist_getraenk():
		return "leicht"
	if s.klasse() == "flasche":
		return "splitter" if s.schlaege > 0 else "flasche"
	return s.klasse()


static func clip_zu(angriff: String) -> String:
	return Waffen.ARTEN[angriff].clip if Waffen.ist(angriff) else CLIPS[angriff]


## Schwerer Angriff und sein Schadensfaktor
func _schwerer() -> Array:
	var a := leichter()
	return ["schwer", 1.0] if a == "leicht" else [a, Werte.zahl("kampf", "allgemein.schwer_faktor")]


## Eigene Taste, eigene Pause: ein Satz nach vorn, Stirn voran. Was in den Händen steckt, stört dabei nicht.
func kopfnuss() -> void:
	if not Spiel.kann("kopfnuss") or gepackter:
		return
	if kopf_pause > 0.0:
		Ton.spiele("wischen", fistus.global_position, "koerper")
		return
	kopf_pause = Werte.zahl("kampf", "kopfnuss.pause")
	Spiel.stand.merke(Spiel.stand.dauerhaft.hinweise, "kopfnuss")
	schlage("kopfnuss")
	if not fistus.in_pruefung:
		fistus.stosse(fistus.vorn() * Werte.zahl("kampf", "kopfnuss.satz") * 5.0)


## Wie voll die Kappe unten in der Zeile ist, 1 heißt: geht
func kopfnuss_bereit() -> float:
	return 1.0 - clampf(kopf_pause / Werte.zahl("kampf", "kopfnuss.pause"), 0.0, 1.0)


## Wer sie nie benutzt, bekommt nach einer Minute einmal gesagt, dass es sie gibt.
func _erinnere_an_kopfnuss(delta: float) -> void:
	if _kopf_ungenutzt < 0.0 or Spiel.szene != null or not Spiel.kann("kopfnuss"):
		return
	_kopf_ungenutzt += delta
	if _kopf_ungenutzt >= Werte.zahl("kampf", "kopfnuss.erinnern"):
		_kopf_ungenutzt = -1.0
		if Spiel.zone and Spiel.zone.krawatte:
			Spiel.zone.krawatte.hinweis("kopfnuss")


func schlage(angriff: String, faktor := 1.0) -> void:
	var clip := clip_zu(angriff)
	if angriff == "leicht" and Spiel.hand == null:
		_links = not _links
		clip = "schlag_links" if _links else "schlag_rechts"
	if angriff == "messer":
		if messer_zeit <= 0.0:
			fistus.figur.in_hand(Sache.hole_netz("messer"), "Right")
			Ton.spiele("messer_ziehen", fistus.global_position)
		messer_zeit = Werte.zahl("kampf", "messer.weg_nach")
	var dauer := Werte.zahl("kampf", angriff + ".dauer") / Spiel.koerper.tempo()
	_hilf(Werte.zahl("kampf", angriff + ".reichweite") + (Werte.zahl("kampf", "kopfnuss.satz") if angriff == "kopfnuss" else 0.0))
	fistus.figur.spiele(clip, dauer, "" if angriff == "tritt" else "oben")
	fistus.beginne(angriff, dauer, Figur.treffermoment(clip), _triff.bind(angriff, faktor), 0.6)
	fistus.handlung.links = clip == "schlag_links"
	if angriff == "splitter" and not fistus.in_pruefung:
		fistus.stosse(fistus.vorn() * Werte.zahl("kampf", "splitter.satz") * 5.0)
	Ton.spiele("wischen", fistus.global_position)
	Ton.stimme(fistus, "schlag")
	zugeschlagen.emit(angriff)


## Dreht Fistus bis zu 15° zum nächsten Ziel
func _hilf(weite: float) -> void:
	var grenze := Werte.zahl("kampf", "allgemein.hilfe")
	var bester := grenze + 15.0
	var dreh := 0.0
	for k: Kaempfer in _figuren(weite + 0.7):
		var weg := k.global_position - fistus.global_position
		var winkel := rad_to_deg(fistus.vorn().signed_angle_to(Vector3(weg.x, 0, weg.z).normalized(), Vector3.UP))
		if absf(winkel) < bester:
			bester = absf(winkel)
			dreh = clampf(winkel, -grenze, grenze)
	if dreh != 0.0:
		create_tween().tween_property(fistus, "rotation:y", fistus.rotation.y + deg_to_rad(dreh), 0.08)


func _figuren(weite: float) -> Array:
	return get_tree().get_nodes_in_group("figuren").filter(func(k: Kaempfer) -> bool:
		return not k.liegt and k != gepackter and k.global_position.distance_to(fistus.global_position) <= weite)


func baue_treffer(angriff: String, faktor := 1.0) -> Treffer:
	var t := Treffer.neu(fistus, angriff, Werte.zahl("kampf", angriff + ".schaden") * Spiel.koerper.staerke() * faktor)
	t.taumeln = Werte.zahl("kampf", angriff + ".taumeln")
	t.rueckstoss = Werte.zahl("kampf", angriff + ".rueckstoss")
	t.betaeubt = Werte.zahl("kampf", angriff + ".betaeubt")
	t.blut = int(Werte.zahl("kampf", angriff + ".blut"))
	t.schwer = angriff in ["schwer", "kopfnuss", "tritt", "flasche", "schwingen", "gepackten_werfen"] or Waffen.ist(angriff)
	t.toetet = angriff in ["messer", "splitter"]
	match angriff:
		"leicht": t.ort = "links" if not _links else "rechts"
		"schwer", "dose": t.ort = "links"
		"kopfnuss", "flasche": t.ort = "kopf"
		"tritt", "messer", "splitter": t.ort = "bauch"
		"schwingen": t.ort = "brust"
		"huetchen", "zwerg", "loescher", "fisch", "pfanne": t.ort = "kopf"
	fistus.rausch.verstaerke(t)
	return t


## Name in den Freischaltungen, zu dem ein Angriff gehört
static func gehoert_zu(angriff: String) -> String:
	match angriff:
		"flasche", "splitter", "dose", "becher": return "flasche"
		"schwingen", "gepackten_werfen": return "packen"
	return angriff


func _triff(angriff: String, faktor: float) -> void:
	var weite := Werte.zahl("kampf", angriff + ".reichweite")
	fistus.rausch.nach_schlag()
	var riesig := Spiel.koerper.hat_pille("faeuste") and angriff in ["leicht", "schwer"]
	if riesig:
		weite += Werte.zahl("substanzen", "pille_faeuste.reichweite")
	var breit := Werte.zahl("kampf", angriff + ".winkel") if Waffen.ist(angriff) else 0.0
	var ziele := suche(weite, 180.0 if angriff == "schwingen" else (120.0 if riesig else breit))
	var hoechstens := 99 if angriff == "schwingen" or riesig or breit > 0.0 else (2 if angriff == "schwer" else 1)
	var getroffen := 0
	for z: Node3D in ziele:
		if getroffen >= hoechstens:
			break
		if treffe(z, angriff, faktor):
			getroffen += 1
	if angriff == "schwingen":
		schwuenge += 1
		if gepackter and schwuenge >= int(Werte.zahl("kampf", "schwingen.schwuenge")):
			var k := gepackter
			lass_los()
			var t := baue_treffer("schwingen")
			t.schaden = 999.0
			k.nimm_treffer(t.ziele(k))
	elif getroffen == 0:
		for m: Mengenschlag in get_tree().get_nodes_in_group("mengenschlag"):
			if m.schlag(baue_treffer(angriff, faktor), weite):
				getroffen = 1
				break
	if getroffen > 0 and angriff != "schwingen":
		fistus.haende.hat_getroffen(angriff)


## Ein Ziel treffen, samt Wut, Wucht und Zuschlag für den ersten Treffer
func treffe(z: Node3D, angriff: String, faktor := 1.0) -> bool:
	var t := baue_treffer(angriff, faktor).ziele(z)
	if z is Kaempfer:
		if z.gekontert_zeit > 0.0:
			Konter.wuchte(t)
		var getroffen := treffe_mit(z, t)
		if getroffen and angriff == "becher" and Spiel.hand and Spiel.hand.voll():
			z.blind_zeit = Werte.zahl("kampf", "becher.blind")
		elif getroffen and Waffen.ist(angriff):
			Waffen.wirke(angriff, z, t)
		return getroffen
	return z.nimm_treffer(t)


## Der erste Treffer mit etwas Neuem zählt doppelt, für Würfe, die erst später landen
func erster_faktor(gruppe: String) -> float:
	return Werte.zahl("kampf", "allgemein.erster_faktor") if Spiel.frisch.erase(gruppe) else 1.0


## Fertigen Treffer bei einer Figur landen, auch aus der Ferne
func treffe_mit(z: Kaempfer, t: Treffer) -> bool:
	var gruppe := gehoert_zu(t.angriff)
	var neu := Spiel.frisch.has(gruppe)
	if neu:
		t.schaden *= Werte.zahl("kampf", "allgemein.erster_faktor")
		t.rueckstoss = Werte.zahl("kampf", "allgemein.erster_flug")
	if not z.nimm_treffer(t):
		return false
	if neu:
		Spiel.frisch.erase(gruppe)
	Spiel.koerper.erhoehe_wut(Werte.zahl("fistus", "wut.treffer"))
	_wucht(t, z)
	fistus.rausch.schleudere(z, t)
	return true


func _wucht(t: Treffer, z: Kaempfer) -> void:
	var art := "leicht"
	if z.liegt:
		art = "ko"
	elif t.toetet:
		art = "klinge"
	elif t.schwer:
		art = "schwer"
	Ereignisse.wucht.emit(Werte.zahl("kampf", "wucht.stopp_" + art), Werte.zahl("kampf", "wucht.wackeln_" + art))
	Blut.spritze(z, t)
	var klang := "schlag_schwer" if t.schwer else "schlag_leicht"
	match t.angriff:
		"kopfnuss": klang = "kopfnuss"
		"tritt": klang = "tritt"
		"flasche": klang = "glas_splittert"
		"splitter", "messer": klang = "stich"
	if Waffen.ist(t.angriff):
		klang = Waffen.ARTEN[t.angriff].klang
	if t.wucht:
		Ton.spiele("schlag_schwer", z.global_position)
		Ton.spiele("zahn_faellt", z.global_position)
	Ton.spiele(klang, z.global_position)


## Alle Treffbaren im Weg des Schlags, nächste zuerst. Mit Winkel statt gerader Linie für Schwung.
func suche(weite: float, winkel := 0.0) -> Array:
	var gefunden := []
	var raum := fistus.get_world_3d().direct_space_state
	var frage := PhysicsShapeQueryParameters3D.new()
	var r := Werte.zahl("kampf", "allgemein.radius") + (0.3 if Spiel.koerper.hat_pille("koepfe") else 0.0)
	frage.collision_mask = Kaempfer.EBENE_FIGUREN | Kaempfer.EBENE_WELT | Einstecker.EBENE
	frage.exclude = [fistus.get_rid()]
	if winkel > 0.0:
		var kugel := SphereShape3D.new()
		kugel.radius = weite
		frage.shape = kugel
		frage.transform = Transform3D(Basis(), fistus.mitte())
	else:
		var richtung := fistus.blick()
		if Spiel.koerper.hat("schnaps"):
			var ab := Werte.zahl("substanzen", "wirkung_schnaps.abweichung")
			richtung = richtung.rotated(Vector3.UP, deg_to_rad(Spiel.zufall.randf_range(-ab, ab)))
		richtung.y = clampf(richtung.y, -0.6, 0.35)
		richtung = richtung.normalized()
		var kapsel := CapsuleShape3D.new()
		kapsel.radius = r
		kapsel.height = weite + 2.0 * r
		frage.shape = kapsel
		var quer := richtung.cross(Vector3.UP).normalized()
		frage.transform = Transform3D(Basis(quer, richtung, quer.cross(richtung)), fistus.global_position + Vector3.UP * 1.35 + richtung * weite / 2.0)
	for treffer in raum.intersect_shape(frage, 32):
		var z: Node = treffer.collider
		while z and not z.has_method("nimm_treffer"):
			z = z.get_parent()
		if z == null or z in gefunden or z == fistus or z == gepackter or (z is Kaempfer and z.liegt):
			continue
		if winkel > 0.0 and winkel < 360.0:
			var weg: Vector3 = z.global_position - fistus.global_position
			if rad_to_deg(fistus.vorn().angle_to(Vector3(weg.x, 0, weg.z))) > winkel / 2.0:
				continue
		if (z is Kaempfer or z is Einstecker) and _verdeckt(raum, z):
			continue
		gefunden.append(z)
	var ort := fistus.global_position
	# Figuren zuerst, sonst fängt der Stehtisch neben dem Gast den Schlag
	gefunden.sort_custom(func(a: Node3D, b: Node3D) -> bool:
		var mensch_a := a is Kaempfer or a is Einstecker or a is Paerchen
		var mensch_b := b is Kaempfer or b is Einstecker or b is Paerchen
		if mensch_a != mensch_b:
			return mensch_a
		return a.global_position.distance_squared_to(ort) < b.global_position.distance_squared_to(ort))
	return gefunden


## Vor Sitzenden und Liegenden zählt nur, was höher ist als der Tisch, an dem sie sitzen
func _verdeckt(raum: PhysicsDirectSpaceState3D, z: Node3D) -> bool:
	if z is Einstecker:
		var oben: Vector3 = z.mitte()
		oben.y = maxf(oben.y, fistus.global_position.y + 1.45)
		var ohne: Array[RID] = [fistus.get_rid()]
		var da := raum.intersect_ray(PhysicsRayQueryParameters3D.create(fistus.global_position + Vector3.UP * 1.45, oben, Kaempfer.EBENE_WELT, ohne))
		return not da.is_empty() and Vector2(da.position.x - oben.x, da.position.z - oben.z).length() > 0.6
	return not raum.intersect_ray(PhysicsRayQueryParameters3D.create(fistus.mitte(), z.mitte(), Kaempfer.EBENE_WELT)).is_empty()


# --- Packen ---------------------------------------------------------------

func packe() -> void:
	var bester: Kaempfer = null
	var weite := Werte.zahl("kampf", "packen.reichweite")
	for k: Kaempfer in _figuren(weite):
		if k.nicht_packbar or k.unverwundbar or k.fliegt:
			continue
		var weg := k.global_position - fistus.global_position
		if rad_to_deg(fistus.vorn().angle_to(Vector3(weg.x, 0, weg.z))) > 45.0:
			continue
		if bester == null or weg.length() < bester.global_position.distance_to(fistus.global_position):
			bester = k
	if bester:
		greife(bester)


## Hebt genau diesen hoch
func greife(bester: Kaempfer) -> void:
	fistus.haende.lege_ab()
	gepackter = bester
	schwuenge = 0
	_packzeit = Werte.zahl("kampf", "packen.haelt")
	bester.werde_gepackt()
	Ton.spiele("nehmen", fistus.global_position)


func _halte_gepackten(delta: float) -> void:
	if gepackter == null:
		return
	if not is_instance_valid(gepackter) or gepackter.liegt:
		gepackter = null
		return
	_packzeit -= delta
	var ort := fistus.global_position + fistus.vorn() * 0.85 + Vector3.UP * 0.25
	if fistus.handlung.get("name", "") == "schwingen":
		var w: float = lerpf(1.6, -1.6, fistus.handlung.zeit / fistus.handlung.dauer)
		ort = fistus.global_position + fistus.vorn().rotated(Vector3.UP, w) * 1.3 + Vector3.UP * 0.3
	gepackter.global_position = ort
	gepackter.rotation.y = fistus.rotation.y
	if _packzeit <= 0.0 and fistus.handlung.is_empty():
		lass_los()


## Gibt ihn aus der Hand, ohne ihn abzustellen
func gib_ab() -> Kaempfer:
	var k := gepackter
	gepackter = null
	return k


func lass_los() -> void:
	if gepackter and is_instance_valid(gepackter):
		var ort := fistus.global_position + fistus.vorn() * 0.9
		if fistus.test_move(fistus.global_transform, fistus.vorn() * 0.7):
			ort = fistus.global_position
		gepackter.werde_losgelassen(ort)
	gepackter = null


func _wirf_gepackten() -> void:
	var dauer := Werte.zahl("kampf", "gepackten_werfen.dauer") / Spiel.koerper.tempo()
	fistus.figur.spiele("schwinger", dauer, "oben")
	fistus.beginne("gepackten_werfen", dauer, Figur.treffermoment("schwinger"), func() -> void:
		if gepackter == null:
			return
		var k := gepackter
		lass_los()
		var t := baue_treffer("gepackten_werfen")
		t.richtung = fistus.vorn()
		t.schaden *= erster_faktor("packen")
		k.werde_geworfen(t, Werte.zahl("kampf", "gepackten_werfen.reichweite")), 0.6)
