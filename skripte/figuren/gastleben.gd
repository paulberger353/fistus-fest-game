class_name Gastleben
extends RefCounted
## Was ein Gast an seinem Platz treibt, wenn ihn niemand stört: nippen, ziehen, telefonieren, sitzen, reden, kotzen.
## Wer mit wem redet und wer sich übergeben muss, entscheidet Gesellschaft. Jede Störung geht vor, siehe brich_ab.

## So hoch sitzt eine 1,8 m große Figur im Clip „sitzen", so weit hängt ihr Hintern hinter den Füßen
const SITZHOEHE := 0.44
const SITZ_ZURUECK := 0.27
## Weiter dreht sich im Sitzen nur noch der Kopf, in Grad
const SITZDREH := 35.0
## Beim Anstoßen dreht sich jeder so weit, dass sich die linken Hände treffen, in Grad
const PROSTDREH := 20.0
## So weit vor der Wand steht, wer sich anlehnt, in Metern
const ANGELEHNT := 0.32
## Bei diesen Haltungen bleibt der Körper, wie er ist
const FEST: Array[String] = ["haende_waermen", "boden_sitzen"]
## Was er dabei in der Hand hat: Netz, Hand, Drehung in Grad. Zum Telefonieren zeigt der Bildschirm zum Ohr, sonst zum Gesicht.
const IN_DER_HAND := {"telefon": ["handy", "Right", 90.0], "handy": ["handy", "Right", 150.0], "filmen": ["handy", "Right", 150.0], "schniefen": ["tuetchen", "Left", 0.0], "einwerfen": ["pille", "Left", 0.0]}
## Was jeder tut, wenn es in der Nähe kracht
const ROLLEN := {"schlaeger": "anfeuern", "meckerer": "filmen", "aengstlich": "abruecken"}
## Wer das tut, will nicht reden
const ALLEIN: Array[String] = ["telefon", "handy", "zeigen"]

## Eigener Zufall, damit das Treiben die Züge der Regeln nicht verschiebt
static var wuerfel := RandomNumberGenerator.new()

var gast: Gast
var sitzt := false
## Was er gerade tut, leer heißt nichts Besonderes
var tut := ""
var rest := 0.0
var pause := 0.0
## So lange will er nach einem Gespräch seine Ruhe
var ruhe := 0.0
## Läuft ein Gespräch, stehen hier die Beteiligten, sonst leer
var runde := {}
## Er ist im Gespräch dran
var spricht := false
var stoesst_an := false
## Wohin er beim Reden schaut
var blick := Vector3.INF
## Stelle neben dem anderen, INF heißt: Er bleibt an seinem Platz
var stelle := Vector3.INF
## Will aufstehen und weiterziehen
var genug := false

var _gleitet := 0.0
var _von := Transform3D.IDENTITY
var _nach := Transform3D.IDENTITY
var _wand := {}
var _qualm: CPUParticles3D
var _qualm_in := -1.0
var _strahl: Strahl
var _kotzort := Vector3.INF
var _kotzblick := Vector3.INF
var _gekotzt := 0
var _haelt := false
## Wofür er gerade etwas in der Hand hat, leer heißt weggesteckt
var _griff := ""


func _init(gast_: Gast) -> void:
	gast = gast_
	pause = wuerfel.randf_range(0.5, 6.0)
	ruhe = wuerfel.randf_range(0.0, 8.0)


## Niemand stört ihn
func ungestoert() -> bool:
	return gast.tut == Gast.Tut.ALLTAG and not (gast.wuetend or gast.liegt or gast.fliegt or gast.gepackt or gast.gesteuert) and gast.huepft <= 0.0 and gast.kann_handeln()


## Steht oder sitzt an seinem Platz und hat für andere Zeit
func bereit() -> bool:
	return gespraechig() and tut.is_empty() and runde.is_empty() and ruhe <= 0.0 and not genug and (sitzt or not gast.platz.has("sitz")) and not gast.figur.grundhaltung in ALLEIN \
		and (sitzt or gast.abstand_zu(gast.platz.ort) < 0.6)


func gespraechig() -> bool:
	return ungestoert() and gast.abgelenkt <= 0.0 and gast.starrt <= 0.0 and _gleitet <= 0.0 and not gast.platz.is_empty() and gast.process_mode != Node.PROCESS_MODE_DISABLED


## Hier wechselt er den Platz nicht
func gebunden() -> bool:
	return not runde.is_empty() or not tut.is_empty() or _gleitet > 0.0


## Setzt sich gerade oder steht auf
func gleitet() -> bool:
	return _gleitet > 0.0


## Er gehört gerade woanders hin als an seinen Platz
func unterwegs() -> bool:
	return sitzt or _gleitet > 0.0 or stelle.is_finite() or tut == "kotzen"


func kann_umziehen() -> bool:
	return not sitzt and not gast.steht_fest and not gast.figur.grundhaltung in FEST


## Ein Schritt am Platz. Wahr heißt: Er hat zu tun und schaut sich nicht um.
func schritt(delta: float) -> bool:
	_rauche(delta)
	halte_getraenk(tut != "telefon" and gast.sache != null and gast.sache.ist_getraenk() and gast.figur.grundhaltung != "haende_waermen")
	var haltung := gast.figur.grundhaltung if tut.is_empty() else tut
	nimm_in_hand(haltung if IN_DER_HAND.has(haltung) else "")
	if _gleitet > 0.0:
		_gleite(delta)
		return true
	if tut == "kotzen":
		_kotze(delta)
		return true
	if gast.platz.has("sitz") and not sitzt and not genug and kann_sitzen(gast.platz):
		setz_dich()
		return true
	if sitzt and not kann_sitzen(gast.platz, gast):
		brich_ab()
		return true
	if _gafft(delta):
		return true
	_treibe(delta)
	if tut == "anlehnen":
		_lehne_an(delta)
		return true
	if not runde.is_empty():
		_rede_mit(delta)
		return true
	ruhe -= delta
	return false


# --- Nebenbei -------------------------------------------------------------

func _treibe(delta: float) -> void:
	if not tut.is_empty():
		rest -= delta
		if tut in ["frieren", "tanzen_1", "anlehnen"]:
			gast.figur.halte(tut)
		if rest <= 0.0:
			_hoer_auf()
		return
	pause -= delta
	if pause <= 0.0 and not spricht and not stoesst_an:
		beginne(_waehle())


## Was zu dem passt, was er in der Hand hat
func _waehle() -> String:
	var wahl: Array[String] = []
	var alle: Gesellschaft = Spiel.zone.gesellschaft
	if alle and alle.faellig("anlehnen") and runde.is_empty() and not sitzt and not gast.platz.has("haltung"):
		_wand = _wand_dahinter()
		if not _wand.is_empty():
			return "anlehnen"
	if gast.sache and gast.sache.art in ["joint", "zigarette"]:
		return "rauchen"
	if gast.sache == null and runde.is_empty() and alle:
		var stoff := alle.stoff_bei(gast.global_position)
		if not stoff.is_empty() and (alle.faellig(stoff) or wuerfel.randf() < Werte.zahl("figuren", "treiben.anderes")):
			return stoff
	if gast.sache and gast.sache.ist_getraenk():
		wahl.assign(["trinken", "trinken", "trinken", "trinken"])
	elif runde.is_empty():
		wahl.append_array(["handy", "handy", "telefon"])
	if runde.is_empty() and not sitzt and not gast.platz.has("haltung"):
		wahl.append_array(["tanzen_1", "frieren"] if Spiel.stand.zone == 1 else ["tanzen_1", "tanzen_1"])
		_wand = _wand_dahinter()
		if not _wand.is_empty():
			wahl.append_array(["anlehnen", "anlehnen", "anlehnen"])
	return wahl[wuerfel.randi() % wahl.size()] if not wahl.is_empty() else ""


func beginne(was: String) -> void:
	pause = _spanne("pause")
	if was.is_empty():
		return
	tut = was
	if Spiel.zone.gesellschaft:
		Spiel.zone.gesellschaft.merke(was)
	var f := gast.figur
	match was:
		"trinken":
			rest = Bewegungen.laenge("trinken")
			f.spiele("trinken", rest, "links")
			_schau(gast.global_position - gast.global_basis.z.normalized() + Vector3.UP * (1.7 if sitzt else 2.1))
		"rauchen":
			rest = Werte.zahl("figuren", "treiben.zug")
			_qualm_in = rest * 0.72
			f.spiele("rauchen", rest, "links")
		"telefon", "handy":
			rest = _spanne("telefon")
			f.halte_oben(was, "oben")
		"schniefen", "einwerfen":
			rest = Bewegungen.laenge(was) * 1.4
			f.spiele(was, rest, "oben")
			Ton.spiele("schniefen" if was == "schniefen" else "kauen", gast.global_position + Vector3.UP * 1.5, "trinken")
		"anlehnen":
			rest = _spanne("telefon")
		_:
			rest = _spanne("bewegt")


## Prügelei oder Schandtat in der Nähe: Der eine feuert an, der andere filmt, der dritte will nichts damit zu tun haben
func _gafft(delta: float) -> bool:
	# Zwischen zwei Zonen gibt es kurz keine
	var g: Gesellschaft = Spiel.zone.gesellschaft if Spiel.zone else null
	var rolle: String = ROLLEN.get(gast.art, "")
	if g == null or rolle.is_empty() or not g.kracht_bei(gast):
		if tut in ROLLEN.values():
			_hoer_auf()
		return false
	if tut != rolle:
		verlasse_runde()
		halte_getraenk(false)
		if not tut.is_empty():
			_hoer_auf()
		tut = rolle
		if rolle == "anfeuern":
			gast.figur.halte_oben("jubeln", "oben")
		elif rolle == "filmen":
			gast.figur.halte_oben("handy", "oben")
	gast.stehe()
	_schau(g.kracht_ort + Vector3.UP * 1.4)
	if not sitzt:
		gast.schaue_zu(g.kracht_ort, delta)
		if rolle == "abruecken" and not gast.steht_fest:
			gast.mach_platz(g.kracht_ort, Werte.zahl("figuren", "treiben.abruecken"))
	return true


func _hoer_auf() -> void:
	if tut in ["telefon", "handy", "filmen", "anfeuern"]:
		gast.figur.halte_oben("")
	tut = ""
	_schau(Vector3.INF)


## Unterarm vor der Brust, solange er etwas zu trinken hat
func halte_getraenk(ja: bool) -> void:
	if ja != _haelt:
		_haelt = ja
		if ja:
			gast.figur.halte_oben("halten", "links")
		elif gast.figur.get_meta("oben_clip", "") == "halten":
			gast.figur.halte_oben("")  # Telefon und Panik bleiben


func nimm_in_hand(wofuer: String) -> void:
	if wofuer == _griff:
		return
	if not _griff.is_empty():
		gast.figur.in_hand(null, IN_DER_HAND[_griff][1])
	_griff = wofuer
	if wofuer.is_empty():
		return
	var netz := Sache.hole_netz(IN_DER_HAND[wofuer][0])
	gast.figur.in_hand(netz, IN_DER_HAND[wofuer][1], 0.03)
	netz.rotate_object_local(Vector3.UP, deg_to_rad(IN_DER_HAND[wofuer][2]))


## Wand im Rücken seines Platzes: position und normal, sonst leer
func _wand_dahinter() -> Dictionary:
	if not gast.platz.has("ort") or not gast.platz.has("blick"):
		return {}
	var von: Vector3 = gast.platz.ort + Vector3.UP
	var weg: Vector3 = gast.platz.ort - gast.platz.blick
	weg.y = 0.0
	return gast.get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(von, von + weg.normalized() * 0.8, Kaempfer.EBENE_WELT))


## Er dreht sich von der Wand weg und schiebt sich nach hinten, bis er sie berührt
func _lehne_an(delta: float) -> void:
	gast.stehe()
	gast.schaue_zu(gast.global_position + _wand.normal, delta)
	var ort: Vector3 = _wand.position + _wand.normal * ANGELEHNT
	gast.global_position = gast.global_position.move_toward(Vector3(ort.x, gast.global_position.y, ort.z), delta * 0.4)


func _schau(wohin: Vector3) -> void:
	if gast.figur.mimik:
		gast.figur.mimik.ziel = wohin


## Eine Weile nach dem Zug kommt der Rauch aus dem Mund
func _rauche(delta: float) -> void:
	if _qualm_in <= 0.0:
		return
	_qualm_in -= delta
	if _qualm_in > 0.0 or gast.liegt:
		return
	if _qualm == null:
		_qualm = Raucher.baue_qualm()
		_qualm.amount = 26
		gast.add_child(_qualm)
	_qualm.global_position = _mund()
	_qualm.restart()
	_qualm.emitting = true


func _mund() -> Vector3:
	var s := gast.figur.skelett
	return s.global_transform * s.get_bone_global_pose(s.find_bone("Head")) * Vector3(0.0, 0.075, 0.135)


# --- Reden ----------------------------------------------------------------

func _rede_mit(delta: float) -> void:
	if stelle.is_finite() and gast.abstand_zu(stelle) > 0.4:
		gast.laufe_zu(stelle, Werte.zahl("figuren", "tempo.gehen"))
		return
	gast.stehe()
	if tut != "trinken":
		_schau(blick)
	if not gast.figur.grundhaltung in FEST:
		var weg := blick - gast.global_position
		gast.schaue_zu(gast.global_position + (weg.rotated(Vector3.UP, deg_to_rad(-PROSTDREH)) if stoesst_an else weg), delta * 0.5)
	gast.plaudert = spricht
	if spricht and not gast.figur.grundhaltung in FEST:
		gast.figur.halte("sitzen_reden" if sitzt else "plaudern")


func verlasse_runde() -> void:
	if runde.is_empty():
		return
	runde = {}
	spricht = false
	stoesst_an = false
	stelle = Vector3.INF
	blick = Vector3.INF
	ruhe = _spanne("ruhe")
	gast.plaudert = false
	_schau(Vector3.INF)


# --- Sitzen ---------------------------------------------------------------

## Der Sitz steht noch und niemand sonst sitzt darauf
static func kann_sitzen(p: Dictionary, wer: Gast = null) -> bool:
	if not p.has("sitz"):
		return false
	var auf: Variant = p.get("auf")
	if p.has("auf") and (not is_instance_valid(auf) or auf is Zerstoerbar and auf.kaputt):
		return false
	return wer == null or p.get("wer") == wer


func setz_dich(sofort := false) -> void:
	var p := gast.platz
	var vorn: Vector3 = p.blick - p.sitz
	vorn.y = 0.0
	vorn = vorn.normalized()
	var ort: Vector3 = p.sitz + vorn * SITZ_ZURUECK * gast.groesse
	ort.y = p.sitz.y - SITZHOEHE * gast.groesse
	sitzt = true
	gast.figur.grundhaltung = "sitzen"
	gast.stehe()
	gast.velocity = Vector3.ZERO
	_starte_gleiten(Transform3D(Basis(Vector3.UP, atan2(-vorn.x, -vorn.z)), ort), sofort)


## In Ruhe aufstehen. Danach geht er seiner Wege.
func erhebe_dich() -> void:
	genug = true
	if not sitzt:
		return
	verlasse_runde()
	_hoer_auf()
	sitzt = false
	gast.figur.grundhaltung = gast.haltung_am({})
	_starte_gleiten(Transform3D(gast.global_basis.orthonormalized(), _ausstieg()), false)


func _starte_gleiten(nach: Transform3D, sofort: bool) -> void:
	_von = Transform3D(gast.global_basis.orthonormalized(), gast.global_position)
	_nach = nach
	_gleitet = 0.0 if sofort else Werte.zahl("figuren", "treiben.setzen")
	if sofort:
		gast.global_transform = nach
	else:
		gast.figur.unten.playback_default_blend_time = _gleitet


func _gleite(delta: float) -> void:
	_gleitet = maxf(_gleitet - delta, 0.0)
	var wie := smoothstep(0.0, 1.0, 1.0 - _gleitet / Werte.zahl("figuren", "treiben.setzen"))
	gast.global_transform = _von.interpolate_with(_nach, wie)
	gast.velocity = Vector3.ZERO
	if _gleitet <= 0.0:
		gast.figur.unten.playback_default_blend_time = Figur.UEBERGANG


## Wo er wieder auf den Füßen steht, möglichst nicht in Fistus und nicht in jemand anderem
func _ausstieg() -> Vector3:
	var p := gast.platz
	var weg: Vector3 = p.ort if p.has("ort") else gast.global_position
	if _ist_frei(weg):
		return weg
	var karte := gast.get_world_3d().navigation_map
	for weite: float in [1.2, 1.7]:
		for grad: float in [70.0, -70.0, 35.0, -35.0, 180.0]:
			var o := gast.global_position + (weg - gast.global_position).rotated(Vector3.UP, deg_to_rad(grad)) * Vector3(weite, 0, weite)
			var frei := NavigationServer3D.map_get_closest_point(karte, o)
			if Kaempfer.weit(frei, o) < 0.25 and _ist_frei(frei):
				return Vector3(frei.x, weg.y, frei.z)
	return weg


func _ist_frei(ort: Vector3) -> bool:
	if Spiel.fistus and Kaempfer.weit(Spiel.fistus.global_position, ort) < 0.6:
		return false
	for k: Kaempfer in gast.get_tree().get_nodes_in_group("figuren"):
		if k != gast and k.braucht_platz() and Kaempfer.weit(k.global_position, ort) < 0.6:
			return false
	return true


## So weit dreht er sich im Sitzen mit
func begrenze_drehung() -> void:
	var p := gast.platz
	if not p.has("sitz"):
		return
	var vorn: Vector3 = p.blick - p.sitz
	var mitte := atan2(-vorn.x, -vorn.z)
	gast.rotation.y = mitte + clampf(angle_difference(mitte, gast.rotation.y), -deg_to_rad(SITZDREH), deg_to_rad(SITZDREH))


# --- Kotzen ---------------------------------------------------------------

## Er torkelt zur Seite und übergibt sich dort
func kotze(ort: Vector3, wohin: Vector3) -> void:
	verlasse_runde()
	_hoer_auf()
	tut = "kotzen"
	rest = -1.0
	_kotzort = ort
	_kotzblick = wohin
	_gekotzt = 0
	pause = 14.0
	halte_getraenk(false)
	gast.figur.gangart = "torkeln"


func _kotze(delta: float) -> void:
	var dauer := Werte.zahl("figuren", "treiben.kotzen_dauer")
	if rest < 0.0:
		pause -= delta
		if pause <= 0.0:
			_ende_kotzen()
		elif gast.abstand_zu(_kotzort) > 0.45:
			gast.laufe_zu(_kotzort, Werte.zahl("figuren", "tempo.gehen"))
		else:
			gast.stehe()
			gast.schaue_zu(_kotzblick, delta)
			if gast.winkel_zu(_kotzblick) < 12.0:
				rest = 0.0
				gast.figur.gangart = ""
				gast.figur.spiele("kotzen", dauer)
		return
	rest += delta
	gast.stehe()
	var anteil := rest / dauer
	if _gekotzt < 1 and anteil > 0.22:
		_gekotzt = 1
		Ton.stimme(gast, "kotzen")
		_strahl = Strahl.new()
		_strahl.schwall = true
		Spiel.zone.add_child(_strahl)
	if _gekotzt < 2 and anteil > 0.32:
		_gekotzt = 2
		var p := Pfuetze.neu(gast.global_position - gast.global_basis.z.normalized() * 0.72)
		p.radius = Werte.zahl("figuren", "treiben.kotzen_pfuetze")
		p.farbe = Color("#a9a34a", 0.95)
		p.brocken = true
		Spiel.zone.add_child(p)
		Ton.spiele("platschen", p.global_position, "koerper")
	if is_instance_valid(_strahl):
		var druck := maxf(smoothstep(0.22, 0.27, anteil) * smoothstep(0.43, 0.38, anteil), 0.8 * smoothstep(0.48, 0.52, anteil) * smoothstep(0.66, 0.58, anteil))
		if druck < 0.04:
			_strahl.aus()
		else:
			_strahl.ziele(_mund(), (-gast.global_basis.z.normalized() + Vector3.DOWN * 0.45).normalized(), druck, delta)
	if anteil >= 1.0:
		_ende_kotzen()
		gast.sagt(Texte.zufall("gast.kotzt_danach"))


func hat_gekotzt() -> bool:
	return _gekotzt >= 2


func _ende_kotzen() -> void:
	tut = ""
	rest = 0.0
	pause = _spanne("pause")
	gast.figur.gangart = ""
	if is_instance_valid(_strahl):
		_strahl.queue_free()
	_strahl = null


# --- Störung --------------------------------------------------------------

## Alles sofort lassen: Er wird geschlagen, gepackt, wütend oder rennt weg
func brich_ab() -> void:
	verlasse_runde()
	halte_getraenk(false)
	nimm_in_hand("")
	if tut == "kotzen":
		_ende_kotzen()
		gast.figur.loese()
	elif not tut.is_empty():
		_hoer_auf()
	_qualm_in = -1.0
	if _gleitet > 0.0:
		_gleitet = 0.0
		gast.figur.unten.playback_default_blend_time = Figur.UEBERGANG
		if not sitzt:
			gast.global_position = _nach.origin
	if sitzt:
		sitzt = false
		gast.global_position = _ausstieg()
		gast.figur.grundhaltung = gast.haltung_am({})


static func _spanne(name_: String) -> float:
	return wuerfel.randf_range(Werte.zahl("figuren", "treiben.%s_von" % name_), Werte.zahl("figuren", "treiben.%s_bis" % name_))
