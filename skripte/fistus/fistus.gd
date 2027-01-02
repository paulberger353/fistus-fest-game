class_name Fistus
extends CharacterBody3D
## Die Spielfigur in der Ich-Sicht: laufen, umsehen, ausweichen, einstecken, Zustände.
## Schläge stehen in Angriffe, Hand und Benutzen in Haende, Pinkeln und Beleidigen in Unfug.

## Er weicht gerade los, für Tricks gegen Bosse
signal ausgewichen

const STIMME := "fistus"

## Damit fällt das Absetzen nach dem Schluck weg
const UNTERBRECHEN: Array[String] = ["schlagen", "treten", "zustechen", "packen", "werfen", "ausweichen", "raserei", "konsumieren", "benutzen"]

var stimme := STIMME
var koerper: Koerper:
	get: return Spiel.koerper
var figur: Figur
var kamera: Camera3D
var angriffe: Angriffe
var haende: Haende
## Vorführung beim Essen, Trinken und Rauchen
var konsum: Konsum
var unfug: Unfug
var _klemmt := 0.0
var glut: Glut
var rausch: Rausch
var anquatschen: Anquatschen
var amoklauf: Amoklauf
var abgang: Abgang
## Trägt Kamera und Körper. Gleitet zwischen den Rechenschritten, damit das Bild mit jeder Bildrate flüssig läuft.
var sicht: Node3D
var ich: IchSicht
var karte: Karte

## Laufende Handlung: name, dauer, zeit, moment, tat, tempo. Leer heißt keine.
var handlung := {}
## Blick und Laufen von außen sperren, etwa Türprüfung oder Griff
var gehalten := false
## Lauftempo, solange jemand an ihm hängt
var bremse := 1.0
## Türprüfung: gehen gesperrt, schlagen und beleidigen erlaubt
var in_pruefung := false
var in_menge := false
var boden_zeit := 0.0
var taumel_zeit := 0.0
var krampf_zeit := 0.0
var schutz_zeit := 0.0
var raserei_zeit := 0.0
var wehrlos_zeit := 0.0
var ausweich_zeit := 0.0
var ausweich_pause := 0.0
var neigung := 0.0
## Schlussparty: Wer tanzt, dreht mit der Maus nur die Kamera
var umleitung := Callable()
## Türprüfung und Trip kippen die Kamera zusätzlich, in Grad
var kippen_extra := 0.0
## Der Letzte, der ihn getroffen hat, für den roten Bogen
var letzter_treffer_von := Vector3.ZERO
var getroffen_zeit := 0.0
## 1 direkt nach einem schweren Treffer, klingt schnell ab
var sichtfeld_ruck := 0.0
var _sichtfeld := 0.0

var _ausweich_richtung := Vector3.ZERO
var _schub := Vector3.ZERO
var _uhr := 0.0
var _weg := 0.0
var _wackeln := 0.0
var _rollen := 0.0
var _rennt := false
var _boden_kippt := 0.0
var _sprueche := 5.0
var _vorher := Vector3.INF
var _hoehe := 1.66


func _init() -> void:
	collision_layer = Kaempfer.EBENE_FISTUS
	collision_mask = Kaempfer.EBENE_WELT | Kaempfer.EBENE_FIGUREN
	floor_snap_length = 0.35


func _ready() -> void:
	add_to_group("fistus")
	var form := CollisionShape3D.new()
	var kapsel := CapsuleShape3D.new()
	kapsel.radius = 0.35
	kapsel.height = 1.8
	form.shape = kapsel
	form.position.y = 0.9
	add_child(form)
	figur = Figur.spielfigur("fistus")
	figur.position.z = 0.16
	sicht = Node3D.new()
	sicht.top_level = true
	add_child(sicht)
	sicht.global_transform = global_transform
	sicht.add_child(figur)
	figur.ohne_kopf(true)
	figur.halte_oben("faeuste_hoch")
	ich = IchSicht.new()
	ich.fistus = self
	figur.skelett.add_child(ich)
	kamera = Camera3D.new()
	kamera.near = 0.03
	kamera.position.y = Werte.zahl("fistus", "kamera.hoehe")
	kamera.fov = Werte.zahl("fistus", "kamera.sichtfeld")
	sicht.add_child(kamera)
	kamera.cull_mask = Aussehen.INNEN
	kamera.make_current()
	kamera.add_child(Krawattenkette.new())
	karte = Karte.new()
	karte.fistus = self
	kamera.add_child(karte)
	var licht := OmniLight3D.new()
	licht.light_color = Color("#ffd9b8")
	licht.light_energy = 0.8
	licht.omni_range = 2.5
	licht.position = Vector3(0.35, 0.25, 0)
	kamera.add_child(licht)
	angriffe = Angriffe.new()
	haende = Haende.new()
	konsum = Konsum.new()
	unfug = Unfug.new()
	glut = Glut.new()
	rausch = Rausch.new()
	anquatschen = Anquatschen.new()
	amoklauf = Amoklauf.new()
	abgang = Abgang.new()
	angriffe.konter = Konter.new()
	for k: Node in [angriffe, angriffe.konter, konsum, haende, unfug, amoklauf, abgang, glut, Flecken.new(), rausch, anquatschen, Messerliebe.new()]:
		k.set("fistus", self)
		add_child(k)
	koerper.krampft.connect(_krampfe)
	koerper.macht_in_die_hose.connect(func() -> void:
		Ereignisse.schandtat.emit("hose", global_position, null)
		Ton.spiele("platschen", global_position, "koerper"))
	koerper.ruelpst.connect(func() -> void:
		Ton.stimme(self, "ruelpsen")
		get_tree().call_group("figuren", "hoert_ruelpser", global_position))
	koerper.jammert.connect(func() -> void:
		sagt(Texte.zufall("fistus.entzug"))
		Ton.stimme(self, "jammern"))
	Ereignisse.wucht.connect(func(_s: float, w: float) -> void: _wackeln = maxf(_wackeln, w))


func sagt(text: String, dauer := 0.0) -> void:
	Ereignisse.sprechblase.emit(self, text, dauer)


func augen() -> Vector3:
	return kamera.global_position


func blick() -> Vector3:
	return global_basis * Basis(Vector3.RIGHT, neigung) * Vector3.FORWARD


## Waagerechte Blickrichtung
func vorn() -> Vector3:
	return -global_basis.z


func mitte() -> Vector3:
	return global_position + Vector3.UP * 1.1


## Steht der Knoten im Bild?
func sieht(n: Node3D) -> bool:
	var weg := n.global_position + Vector3.UP - augen()
	return weg.length() < 0.1 or rad_to_deg(blick().angle_to(weg)) < 64.0


func angreifbar() -> bool:
	return boden_zeit <= 0.0 and Spiel.szene == null and koerper.leben > 0.0 and not rausch.kotzt()


func ist_unverwundbar() -> bool:
	if boden_zeit > 0.0 or raserei_zeit > 0.0 or schutz_zeit > 0.0 or Spiel.szene != null or koerper.leben <= 0.0 or rausch.kotzt():
		return true
	return ausweicht() and bremse >= 1.0 and Werte.zahl("fistus", "ausweichen.dauer") - ausweich_zeit >= Werte.zahl("fistus", "ausweichen.schutz_ab")


func ausweicht() -> bool:
	return ausweich_zeit > 0.0


## Darf er gerade eine neue Handlung beginnen?
func ist_frei() -> bool:
	return handlung.is_empty() and kann_steuern() and not ausweicht() and not koerper.schaeumt


func kann_steuern() -> bool:
	return not abgang.sperrt() and boden_zeit <= 0.0 and krampf_zeit <= 0.0 and raserei_zeit <= 0.0 and wehrlos_zeit <= 0.0 and not gehalten and koerper.leben > 0.0 and not rausch.kotzt()


## Steht ihm im engen Gang ein friedlicher Gast im Weg, schiebt er ihn nach einem Moment beiseite.
func draengle(wunsch: Vector3, delta: float) -> void:
	wunsch.y = 0.0
	if wunsch.length() < 0.5 or get_real_velocity().dot(wunsch.normalized()) > wunsch.length() * 0.35:
		_klemmt = 0.0
		return
	_klemmt += delta
	if _klemmt < 0.35:
		return
	for i in get_slide_collision_count():
		var g := get_slide_collision(i).get_collider() as Gast
		if g == null or g.wuetend or g.liegt or g.ist_boss:
			continue
		var quer := wunsch.normalized().cross(Vector3.UP)
		# Auf die Seite, auf der er schon steht, und ein Stück voraus, falls daneben ein Geländer ist
		if quer.dot(g.global_position - global_position) < 0.0:
			quer = -quer
		g.weiche((quer + wunsch.normalized() * 0.7).normalized(), 2.4)


## Laufen und Ausweichen geht auch im Amoklauf. Alle anderen Tasten gehören so lange ihm, siehe Amoklauf.
func kann_laufen() -> bool:
	return kann_steuern() or raserei_zeit > 0.0 and boden_zeit <= 0.0 and krampf_zeit <= 0.0 and not gehalten and koerper.leben > 0.0


func nimm_treffer(t: Treffer) -> bool:
	if ist_unverwundbar():
		return false
	var schaden := t.schaden * (0.3 if Aufruf.hat("selbstlauf") else 1.0)
	schutz_zeit = Werte.zahl("fistus", "leben.schutz")
	taumel_zeit = Werte.zahl("fistus", "leben.taumeln")
	getroffen_zeit = 1.0
	if t.taeter:
		letzter_treffer_von = t.taeter.global_position
	_schub = t.richtung * t.rueckstoss * 5.0
	Ereignisse.treffer.emit(t, self)
	Ereignisse.wucht.emit(0.0, Werte.zahl("kampf", "wucht.wackeln_schwer"))
	koerper.erhoehe_wut(Werte.zahl("fistus", "wut.treffer"))
	Ton.stimme(self, "schmerz")
	if t.wirft_um:
		stuerze()
	# Der Regler für die Schwierigkeit gilt nur für Figuren, Umgeworfenes und Feuer zählen voll
	koerper.nimm_schaden(schaden, t.taeter is Kaempfer)
	return true


func stuerze(dauer := 0.0) -> void:
	boden_zeit = dauer if dauer > 0.0 else Werte.zahl("fistus", "leben.boden")
	brich_ab()
	angriffe.lass_los()
	figur.spiele("umfallen_1", 0.45)
	Ton.spiele("koerper_faellt", global_position, "koerper")


## Werfen, Schubsen: Stoß in m/s, klingt schnell ab
func stosse(v: Vector3) -> void:
	_schub = v


func _krampfe() -> void:
	krampf_zeit = Werte.zahl("fistus", "entzug.krampf")
	figur.spiele("krampf", krampf_zeit)
	_wackeln = maxf(_wackeln, 0.3)
	Ton.stimme(self, "krampf")


# --- Handlungen -----------------------------------------------------------

## Beginnt eine Handlung. moment ist der Anteil der Dauer, bei dem tat ausgeführt wird.
func beginne(name_: String, dauer: float, moment: float, tat: Callable, tempo := 1.0) -> void:
	handlung = {"name": name_, "dauer": dauer, "zeit": 0.0, "moment": dauer * moment, "tat": tat, "tempo": tempo, "getan": false}


## Der Schluck wirkt schon, er nimmt die Sache nur noch herunter. Dafür muss im Kampf keiner stehen bleiben.
func setzt_ab() -> bool:
	return handlung.get("name", "") == "konsumieren" and handlung.getan


func brich_ab() -> void:
	if handlung.is_empty():
		angriffe.brich_ausholen_ab()
		return
	handlung = {}
	angriffe.brich_ausholen_ab()
	haende.abgebrochen()
	figur.loese()


func _handle(delta: float) -> void:
	if handlung.is_empty():
		return
	var h := handlung
	h.zeit += delta
	if not h.getan and h.zeit >= h.moment:
		h.getan = true
		# Was er greifen wollte, kann inzwischen weg sein
		if h.tat.is_valid():
			h.tat.call()
	if h.zeit >= h.dauer and handlung == h:
		handlung = {}


# --- Eingabe --------------------------------------------------------------

## Vor den Anzeigen, sonst schluckt ein Bedienelement in der Bildmitte die Mausbewegung.
func _input(e: InputEvent) -> void:
	if e is InputEventMouseMotion and (Input.mouse_mode == Input.MOUSE_MODE_CAPTURED or Aufruf.hat("selbstlauf") or Aufruf.testlauf()):
		var w := Werte.zahl("fistus", "kamera.maus") * float(Einstellungen.werte.maus)
		drehe(-e.screen_relative.x * w, -e.screen_relative.y * w)


## Blick drehen, in rad
func drehe(waagerecht: float, senkrecht: float) -> void:
	if in_pruefung:
		if Spiel.zone:
			Spiel.zone.maus_bewegt(waagerecht)
		return
	if umleitung.is_valid():
		umleitung.call(waagerecht, senkrecht)
		return
	if boden_zeit > 0.0 or Spiel.szene != null or abgang.sperrt():
		return
	rotation.y += waagerecht
	ich.schwung = (ich.schwung + Vector2(waagerecht, -senkrecht) * 6.0).limit_length(2.2)
	var grenze := deg_to_rad(Werte.zahl("fistus", "kamera.blick"))
	neigung = clampf(neigung + senkrecht, -grenze, grenze)


func schaue_an(ort: Vector3) -> void:
	# Die Kamera folgt erst im nächsten Bild, deshalb zählt hier der Körper
	var weg := ort - (global_position + Vector3.UP * _hoehe)
	rotation.y = atan2(-weg.x, -weg.z)
	neigung = atan2(weg.y, Vector2(weg.x, weg.z).length())


## Dreht sich zu etwas um, ohne hinauf- oder hinunterzuschauen
func schaue_waagerecht(ort: Vector3) -> void:
	var weg := ort - global_position
	if Vector2(weg.x, weg.z).length() > 0.1:
		var ziel := rotation.y + wrapf(atan2(-weg.x, -weg.z) - rotation.y, -PI, PI)
		create_tween().tween_property(self, "rotation:y", ziel, 0.12)


## Zurückgelegter Weg, gibt den Takt der Schritte vor
func weg() -> float:
	return _weg


## Bild und Rechnung sind getrennt: gerechnet wird 60-mal je Sekunde, gezeigt wird so oft, wie der Bildschirm es kann.
func _process(delta: float) -> void:
	var f := Engine.get_physics_interpolation_fraction()
	var ort := global_position
	if _vorher.distance_to(ort) < 1.0:
		ort = _vorher.lerp(ort, f)
	sicht.global_transform = Transform3D(global_basis, ort)
	_kamera(delta)


func _physics_process(delta: float) -> void:
	_vorher = global_position
	_uhr += delta
	_zaehle_ab(delta)
	koerper.schritt(delta, Spiel.kampf.laeuft())
	if setzt_ab() and UNTERBRECHEN.any(func(a: String) -> bool: return Input.is_action_just_pressed(a)):
		brich_ab()
	_steuere(delta)
	_handle(delta)
	_kampfspruch(delta)
	getroffen_zeit = maxf(getroffen_zeit - delta, 0.0)


func _zaehle_ab(delta: float) -> void:
	for n: String in ["boden_zeit", "taumel_zeit", "krampf_zeit", "schutz_zeit", "wehrlos_zeit", "ausweich_pause"]:
		set(n, maxf(get(n) - delta, 0.0))
	if ausweich_zeit > 0.0:
		ausweich_zeit = maxf(ausweich_zeit - delta, 0.0)
		if ausweich_zeit <= 0.0:
			ausweich_pause = Werte.zahl("fistus", "ausweichen.pause")


## Laufrichtung aus den Tasten, x rechts, y zurück
func _tasten() -> Vector2:
	var r := Input.get_vector("links", "rechts", "vor", "zurueck")
	return -r if koerper.hat_pille("vertauscht") else r


func _steuere(delta: float) -> void:
	var r := _tasten() if kann_laufen() and not in_pruefung else Vector2.ZERO
	if Einstellungen.werte.rennen_umschalten:
		if Input.is_action_just_pressed("rennen"):
			_rennt = not _rennt
		if r == Vector2.ZERO:
			_rennt = false
	else:
		_rennt = Input.is_action_pressed("rennen")
	if Input.is_action_just_pressed("ausweichen") and kann_laufen() and not amoklauf.in_der_luft() and not in_pruefung and ausweich_pause <= 0.0 and not ausweicht():
		_weiche_aus(r)
	var v := Vector3.ZERO
	if ausweicht():
		v = _ausweich_richtung * Werte.zahl("fistus", "ausweichen.weite") / Werte.zahl("fistus", "ausweichen.dauer") * bremse
	else:
		v = global_basis * Vector3(r.x, 0, r.y) * _lauftempo(r)
		v += _torkle(r)
	_gehe(v, delta)
	if figur:
		var laeuft := Vector2(velocity.x, velocity.z).length()
		if boden_zeit > 0.0:
			figur.halte("umfallen_1")
			laeuft = 0.0
		figur.laufe(-laeuft if r.y > 0.3 else laeuft)


func _lauftempo(r: Vector2) -> float:
	var tobt := raserei_zeit > 0.0
	var trippelt := koerper.drang >= 100.0 and not tobt
	var t := Werte.zahl("fistus", "bewegung.rennen" if (_rennt or tobt) and not trippelt and r.y < 0.3 else "bewegung.gehen")
	if absf(r.x) > absf(r.y):
		t *= Werte.zahl("fistus", "bewegung.seitlich")
	elif r.y > 0.0:
		t *= Werte.zahl("fistus", "bewegung.rueckwaerts")
	if trippelt:
		t *= Werte.zahl("fistus", "bewegung.trippeln")
	if tobt:
		t *= Werte.zahl("kampf", "rasen.tempo")
	if in_menge:
		t *= Werte.zahl("fistus", "bewegung.menge")
	if taumel_zeit > 0.0:
		t *= 0.5
	if not handlung.is_empty():
		t *= handlung.tempo
	if angriffe.gepackter:
		t *= Werte.zahl("kampf", "packen.tempo")
	return t * koerper.tempo() * bremse


## Ab 40 % Pegel driftet er seitlich, langsam hin und her
func _torkle(r: Vector2) -> Vector3:
	var ab := Werte.zahl("fistus", "bewegung.torkeln_ab")
	if koerper.pegel <= ab or r == Vector2.ZERO or koerper.steht_still:
		return Vector3.ZERO
	var stark := (minf(koerper.pegel, 100.0) - ab) / (100.0 - ab) * Werte.zahl("fistus", "bewegung.torkeln")
	if koerper.hat("schnaps"):
		stark *= Werte.zahl("fistus", "bewegung.torkeln_schnaps")
	return global_basis.x * sin(_uhr * 1.7) * stark


func _weiche_aus(r: Vector2) -> void:
	brich_ab()
	if r == Vector2.ZERO:
		r = Vector2(1.0 if Spiel.zufall.randf() < 0.5 else -1.0, 0)
	_ausweich_richtung = (global_basis * Vector3(r.x, 0, r.y)).normalized()
	ausweich_zeit = Werte.zahl("fistus", "ausweichen.dauer")
	_boden_kippt = -signf(r.x) if absf(r.x) > 0.1 else 1.0
	figur.spiele("ausweichen_rechts" if r.x > 0.0 else "ausweichen_links", ausweich_zeit)
	Ton.spiele("wischen", global_position, "koerper")
	ausgewichen.emit()


## Reißt sich los: Der Sprung zählt sofort, nichts hält ihn mehr.
func befreie() -> void:
	bremse = 1.0
	schutz_zeit = maxf(schutz_zeit, Werte.zahl("fistus", "ausweichen.dauer") + 0.2)


func _gehe(v: Vector3, delta: float) -> void:
	velocity = Vector3(v.x + _schub.x, velocity.y - Kaempfer.SCHWERKRAFT * Spiel.flugschwere() * delta, v.z + _schub.z)
	_schub = _schub.move_toward(Vector3.ZERO, delta * maxf(_schub.length() * 5.0, 2.0))
	if is_on_floor() and velocity.y < 0.0:
		velocity.y = -0.5
		if koerper.hat_pille("mond") and v.length() > 0.5:
			velocity.y = Werte.zahl("substanzen", "pille_mond.huepfer")
	_steige(v, delta)
	move_and_slide()
	draengle(v, delta)
	if global_position.y < -10.0 and Spiel.zone:
		global_position = Spiel.zone.start
		velocity = Vector3.ZERO
	var weit := Vector2(velocity.x, velocity.z).length() * delta
	var vorher := _weg
	_weg += weit
	if int(vorher / 1.5) != int(_weg / 1.5) and is_on_floor():
		Ton.spiele("schritt_quatscht" if koerper.nass > 0.0 else "schritt_nass" if Spiel.zone and Spiel.zone.nasser_boden else Spiel.zone.schritt_bei(global_position) if Spiel.zone else "schritt_beton", global_position, "koerper")


## Hebt ihn über niedrige Stufen
func _steige(v: Vector3, delta: float) -> void:
	var weg := Vector3(v.x, 0, v.z) * delta
	if weg.length() < 0.001 or not is_on_floor() or not test_move(global_transform, weg):
		return
	var hoch := Vector3.UP * Werte.zahl("fistus", "bewegung.stufe")
	var oben := global_transform.translated(hoch)
	if test_move(global_transform, hoch) or test_move(oben, weg.normalized() * 0.1):
		return
	var stoss := KinematicCollision3D.new()
	if test_move(oben.translated(weg.normalized() * 0.1), -hoch, stoss) and stoss.get_normal().y > 0.7:
		global_position += Vector3.UP * (hoch.y + stoss.get_travel().y + 0.01)


# --- Amoklauf -------------------------------------------------------------

func beginne_raserei() -> void:
	amoklauf.beginne()


## Im Kampf ruft er von selbst kurze Sprüche
func _kampfspruch(delta: float) -> void:
	if not Spiel.kampf.laeuft() or not angreifbar() or in_pruefung or raserei_zeit > 0.0:
		return
	_sprueche -= delta
	if _sprueche <= 0.0:
		_sprueche = Werte.spanne("kampf", "allgemein.sprueche")
		sagt(Texte.zufall("beleidigung.kampf"))


func verschiebe_spruch(dauer: float) -> void:
	_sprueche = maxf(_sprueche, dauer)


# --- Kamera ---------------------------------------------------------------

func _kamera(delta: float) -> void:
	var laeuft := Vector2(velocity.x, velocity.z).length()
	var wippen := 0.0
	if laeuft > 0.3 and is_on_floor():
		wippen = sin(_weg * PI / 0.75) * Werte.zahl("fistus", "kamera.wippen_rennen" if laeuft > 4.5 else "kamera.wippen_gehen")
	var hoehe := Werte.zahl("fistus", "kamera.hoehe") + wippen
	if handlung.get("name", "") in ["durchsuchen", "ausziehen"] and haende.griffziel.y < global_position.y + 0.6:
		# Er kniet sich hin
		hoehe -= Werte.zahl("fistus", "kamera.knien")
	if boden_zeit > 0.0:
		hoehe = 0.35
	_hoehe = lerpf(_hoehe, hoehe, minf(delta * 12.0, 1.0))
	var rollen := sin(_uhr * TAU * Werte.zahl("fistus", "kamera.schwanken_takt")) * Werte.zahl("fistus", "kamera.schwanken") * minf(koerper.pegel, 100.0) / 100.0 + Rauschbild.rollen(_uhr)
	var kippt := Werte.zahl("fistus", "ausweichen.kippen") * _boden_kippt if ausweicht() else (25.0 if boden_zeit > 0.0 else 0.0)
	_rollen = lerp_angle(_rollen, deg_to_rad(rollen + kippt + kippen_extra), minf(delta * 14.0, 1.0))
	var zusatz := ich.kamera_drehung * (PI / 180.0)
	# Der Kopf geht beim Taumeln ein Stück mit, das Ziel bleibt in der Bildmitte
	zusatz.z -= deg_to_rad(Werte.zahl("fistus", "kamera.taumeln_rollen")) * ich.ausschlag
	kamera.position = Vector3(ich.ausschlag * Werte.zahl("fistus", "kamera.taumeln_weite"), _hoehe, 0) + Basis(Vector3.RIGHT, neigung) * ich.kamera_versatz
	kamera.rotation = Vector3(maxf(neigung + zusatz.x, deg_to_rad(-88.0)), zusatz.y, _rollen + zusatz.z)
	kamera.h_offset = 0.0
	kamera.v_offset = 0.0
	if _wackeln > 0.0:
		kamera.rotation += Vector3(randf_range(-1, 1), randf_range(-1, 1), randf_range(-1, 1)) * deg_to_rad(4.0) * _wackeln
		kamera.h_offset = randf_range(-0.08, 0.08) * _wackeln
		kamera.v_offset = randf_range(-0.08, 0.08) * _wackeln
		_wackeln = maxf(_wackeln - delta / 0.3 * maxf(_wackeln, 0.1), 0.0)
		if _wackeln < 0.01:
			_wackeln = 0.0
	var weit := Werte.zahl("fistus", "kamera.sichtfeld") + (Werte.zahl("kampf", "rasen.sichtfeld") if raserei_zeit > 0.0 else 0.0)
	_sichtfeld = lerpf(_sichtfeld if _sichtfeld > 0.0 else weit, weit, minf(delta * 8.0, 1.0))
	# Schwere Treffer reißen das Bild kurz heran
	sichtfeld_ruck = move_toward(sichtfeld_ruck, 0.0, delta * 6.0)
	kamera.fov = _sichtfeld - Werte.zahl("kampf", "wucht.sichtfeld_schwer") * sichtfeld_ruck
