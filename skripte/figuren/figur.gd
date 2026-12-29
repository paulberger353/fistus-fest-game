class_name Figur
extends Node3D
## Lädt eine Figur, setzt die Materialien und spielt Bewegungen ab.
## Zwei AnimationPlayer teilen sich den Körper: „unten" die Beine oder alles, „oben" Arme oder Oberkörper.

signal getroffen

const UEBERGANG := 0.12
## Lauftempo in m/s, für das der Clip gebaut ist (an den Füßen gemessen)
const CLIPTEMPO := {"gehen": 1.0, "stolzieren": 1.0, "laufen": 5.5, "rennen": 5.8, "torkeln": 0.8, "tragen": 0.6, "rammen": 5.0, "blind_rennen": 4.2, "blind_dreschen": 1.8}

## Haltungen der einzeln gebauten Hände von Fistus
const HANDFORMEN := ["faust", "griff", "offen", "locker", "mittelfinger", "glas", "hals", "spitz", "teller"]
## Mitte des Griffs an der rechten Hand, vom Handgelenk aus
const GRIFFMITTE := {"glas": Vector3(0, -0.062, -0.100), "hals": Vector3(0, -0.043, -0.098), "spitz": Vector3(-0.046, -0.098, -0.113), "teller": Vector3(0, -0.034, -0.085)}

## Animationen aus der Modelldatei selbst, nur für die Probeszene. Die Gäste haben keine, dann ist er null.
var spieler: AnimationPlayer
var skelett: Skeleton3D
var liegt := false
var unten: AnimationPlayer
var oben: AnimationPlayer
var grundhaltung := "stehen"
## Gangart statt gehen, laufen und rennen, etwa „stolzieren"
var gangart := ""
var schild: Label3D
var ich_sicht := false
## Zeit, die das Skelett noch nachholen muss, und Abstand zur Kamera. Beides führt der Skelettverteiler.
var offene_zeit := 0.0
var kamera_abstand := 0.0
## Bis hierhin wird das Skelett jedes Bild gerechnet, etwa weil die Figur spricht
var im_blick := 0.0

## Gesicht, nur bei Figuren mit der gemeinsamen Bibliothek
var mimik: Mimik

var _ort_alt := Vector3.INF
var _ort_neu := Vector3.INF
var _halte := ""
var _halte_rest := 0.0
var _sperre := 0.0
var _oben_clip := ""
var _oben_teil := ""
var _oben_rest := 0.0
var _oben_dauer := ""
var _grund_an := ""
var _griff := {}
var _stand := false
var _handnetze := {}


static func neu(name_: String) -> Figur:
	var f := Figur.new()
	f.name = name_
	var modell: Node3D = load("res://modelle/%s.glb" % name_).instantiate()
	f.add_child(modell)
	Materialien.anwenden(modell)
	var eigene := modell.find_children("*", "AnimationPlayer", true, false)
	f.spieler = eigene[0] if not eigene.is_empty() else null
	f.skelett = modell.find_children("*", "Skeleton3D", true, false)[0]
	for a: String in f.spieler.get_animation_list() if f.spieler else []:
		if a in ["ruhe", "drohen", "jubeln"]:
			f.spieler.get_animation(a).loop_mode = Animation.LOOP_LINEAR
	if name_ == "fistus":
		f._baue_haende()
	return f


## Figur mit der gemeinsamen Bibliothek. Das Modell schaut danach nach -z wie alles andere im Spiel.
## tonung färbt bei Gästen (gast_01 bis gast_24) nur das Oberteil, sonst die ganze Figur.
static func spielfigur(name_: String, tonung := Color.WHITE, schildtext := "") -> Figur:
	var f := neu(name_)
	f.get_child(0).rotation.y = PI
	var huefte := f.skelett.get_bone_global_rest(f.skelett.find_bone("Hips")).origin.y
	f.skelett.motion_scale = huefte / 0.95
	for n: String in ["unten", "oben"]:
		var p := AnimationPlayer.new()
		p.name = n
		f.skelett.get_parent().add_child(p)
		p.root_node = NodePath("..")
		p.add_animation_library("", Bewegungen.bibliothek())
		p.playback_default_blend_time = UEBERGANG
		p.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
		f.set(n, p)
	f.mimik = Mimik.new(f)
	if tonung != Color.WHITE:
		for m: MeshInstance3D in f.skelett.find_children("*", "MeshInstance3D", true, false):
			m.set_instance_shader_parameter("hemd" if name_.begins_with("gast_") else "toenung", tonung)
	if not schildtext.is_empty():
		f.schild = Label3D.new()
		f.schild.text = schildtext
		f.schild.font = Flaechen.schrift("blase")
		f.schild.font_size = 48
		f.schild.pixel_size = 0.0035
		f.schild.outline_size = 14
		f.schild.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		f.schild.position.y = 2.12
		# Sichtbar macht ihn Hilfen, wenn Fistus nah genug hinsieht. In Zwischenszenen bleibt er aus
		f.schild.visible = false
		f.schild.add_to_group("namen")
		f.add_child(f.schild)
	return f


## Liegt auf der Seite statt auf dem Rücken
var _auf_seite := false


func _enter_tree() -> void:
	if unten:
		Skelettverteiler.melde(self)


func _exit_tree() -> void:
	if unten:
		Skelettverteiler.melde_ab(self)


func bewegt_sich() -> bool:
	return unten.is_playing() or oben.is_playing()


## Fistus, Bosse, Kämpfende und Sprechende kommen vor allen anderen dran
func ist_wichtig() -> bool:
	if ich_sicht or im_blick > 0.0:
		return true
	var k := get_parent() as Kaempfer
	return k == null or k == Spiel.fistus or k.ist_boss or k.fliegt or (k is Gegner and (k as Gegner).wuetend and not (k as Gegner).angriff.is_empty())


## Steht in einer Szene mit eigener Kamera, etwa beim Griff in die Hosentasche
func in_szene() -> bool:
	return ich_sicht or not get_parent() is Kaempfer


func rechne_skelett() -> void:
	if unten.is_playing():
		unten.advance(offene_zeit)
	if oben.is_playing():
		oben.advance(offene_zeit)
	if mimik and not ich_sicht:
		mimik.schritt(offene_zeit)
		mimik.nach_skelett()
	offene_zeit = 0.0


func treffer() -> void:
	if liegt:
		return
	liegt = true
	if spieler:
		spieler.play("umfallen")
	getroffen.emit()


## Die Regeln rechnen 60-mal je Sekunde. Dazwischen gleitet das Aussehen von Ort zu Ort, sonst ruckeln
## Figuren auf schnelleren Bildschirmen.
func _physics_process(_delta: float) -> void:
	var k := get_parent() as Kaempfer
	if k:
		_ort_alt = _ort_neu
		_ort_neu = k.global_position


func _gleite() -> void:
	var k := get_parent() as Kaempfer
	if k == null or not _ort_alt.is_finite():
		return
	var weg := _ort_alt - _ort_neu
	# Wer steht, muss nicht gleiten
	if weg == Vector3.ZERO and position.x == 0.0 and position.z == 0.0:
		return
	if weg.length() > 0.6 or not k.global_position.is_equal_approx(_ort_neu):
		weg = Vector3.ZERO
	var versatz := k.global_basis.inverse() * (weg * (1.0 - Engine.get_physics_interpolation_fraction()))
	position.x = versatz.x
	position.z = versatz.z


func _process(delta: float) -> void:
	_gleite()
	im_blick = maxf(im_blick - delta, 0.0)
	if unten == null or liegt:
		return
	_sperre -= delta
	_halte_rest -= delta
	if _oben_rest > 0.0:
		_oben_rest -= delta
		if _oben_rest <= 0.0:
			_oben_teil = ""
			_oben_clip = ""
			oben.stop(true)
			_grund_an = ""


## Dauerhafte Haltung für Arme oder Oberkörper, etwa die Deckung. Leer hebt sie auf.
func halte_oben(clip: String, teil := "arme") -> void:
	if _oben_dauer == clip + teil:
		return
	_oben_dauer = "" if clip.is_empty() else clip + teil
	if _oben_rest <= 0.0:
		_grund_an = ""
	set_meta("oben_clip", clip)
	set_meta("oben_teil", teil)


## Haltung für den Moment, in jedem Schritt neu aufrufen
func halte(clip: String) -> void:
	_halte = clip
	_halte_rest = 0.2


## Laufbewegung passend zum Tempo. Rückwärts mit negativem Wert.
func laufe(tempo: float) -> void:
	if unten == null or liegt or _sperre > 0.0:
		return
	var clip := grundhaltung
	var schnell := absf(tempo)
	if schnell > 0.15:
		clip = gangart if not gangart.is_empty() else ("gehen" if schnell <= 1.8 else ("laufen" if schnell <= 4.5 else "rennen"))
	elif _halte_rest > 0.0:
		clip = _halte
	_spiele_grund(clip)
	unten.speed_scale = tempo / (CLIPTEMPO.get(clip, 1.0) * skelett.motion_scale) if schnell > 0.15 else 1.0


## Schleifen laufen ab hier zusammen, zeit in Sekunden seit einem vollen Takt
func im_takt(zeit: float) -> void:
	if unten and unten.is_playing():
		unten.seek(fposmod(zeit, unten.current_animation_length))


func _spiele_grund(clip: String) -> void:
	var teil := ""
	if _oben_rest > 0.0:
		teil = "ohne_" + _oben_teil
	elif not _oben_dauer.is_empty():
		teil = "ohne_" + str(get_meta("oben_teil"))
		var name_ := Bewegungen.clip(get_meta("oben_clip"), get_meta("oben_teil"))
		if oben.current_animation != name_:
			oben.speed_scale = 1.0
			oben.play(name_)
	elif oben.is_playing():
		oben.stop(true)
	var ganz := Bewegungen.clip(clip, teil)
	if _grund_an != ganz or (not unten.is_playing() and unten.get_animation(ganz).loop_mode != Animation.LOOP_NONE):
		_grund_an = ganz
		unten.play(ganz)


## Einmalige Bewegung in der angegebenen Dauer. teil „" bewegt alles, „oben" lässt die Beine laufen.
func spiele(clip: String, dauer := 0.0, teil := "", ab := 0.0) -> void:
	if unten == null or liegt:
		return
	var lang := Bewegungen.laenge(clip)
	if dauer <= 0.0:
		dauer = lang * (1.0 - ab)
	var p := unten if teil.is_empty() else oben
	var name_ := Bewegungen.clip(clip, teil)
	if teil.is_empty():
		_sperre = dauer
		_oben_rest = 0.0
		oben.stop(true)
		_grund_an = name_
	else:
		_oben_teil = teil
		_oben_clip = clip
		_oben_rest = dauer
		_grund_an = ""
	p.speed_scale = 1.0
	p.play(name_, UEBERGANG, lang * (1.0 - ab) / dauer)
	p.seek(lang * ab, true)


## Bis zum Treffermoment eines Clips ausholen, gestreckt auf die Ansage
func hole_aus(clip: String, dauer: float, teil := "") -> void:
	var anteil := treffermoment(clip)
	spiele(clip, dauer / anteil, teil)


## Nach dem Treffer den Rest in normalem Tempo
func schlage_durch(clip: String, teil := "") -> void:
	spiele(clip, 0.0, teil, treffermoment(clip))


static func treffermoment(clip: String) -> float:
	return Werte.zahl_oder("kampf", "treffermoment." + clip, 0.4)


func loese() -> void:
	_sperre = 0.0
	_oben_rest = 0.0
	_oben_teil = ""
	_grund_an = ""


## Umfallen. Weiter als 1,5 m purzelt die Figur, am Ende liegt sie auf dem Rücken oder der Seite.
## nach_vorn: Der Stoß kam von hinten.
func falle(weite: float, nach_vorn := false) -> void:
	if unten == null or liegt:
		return
	loese()
	oben.stop(true)
	liegt = true
	if schild:
		schild.position.y = 0.7
	unten.speed_scale = 1.0
	# Von vorn getroffen fliegt er öfter rücklings, sonst überschlägt er sich
	if weite > 1.5 and (nach_vorn or randf() < 0.45):
		_auf_seite = randf() < 0.5
		unten.play(Bewegungen.clip("purzeln_seite" if _auf_seite else "purzeln_ruecken"), UEBERGANG, 1.2)
		return
	# Nur fürs Auge, deshalb nicht aus dem Zufall der Regeln
	var clip := "umfallen_3" if nach_vorn else ("umfallen_1" if weite <= 1.5 and randf() < 0.5 else "umfallen_2")
	_auf_seite = clip == "umfallen_3"
	unten.play(Bewegungen.clip(clip), UEBERGANG, 1.0 if clip == "umfallen_2" else 2.0)


## Sofort hinlegen, für Figuren, die beim Laden schon am Boden sind
func lege_hin() -> void:
	falle(0.0)
	_auf_seite = randf() < 0.5
	var clip := "umfallen_3" if _auf_seite else "umfallen_1"
	unten.play(Bewegungen.clip(clip), 0.0)
	unten.seek(Bewegungen.laenge(clip), true)


func stehe_auf() -> void:
	liegt = false
	if schild:
		schild.position.y = 2.12
	spiele("aufstehen_2" if _auf_seite else "aufstehen_1", Werte.zahl("kampf", "ko.aufstehen"))


## Zuckt dort zusammen, wo es ihn trifft. stoss: Richtung des Schlags in Weltrichtung.
func zucke(stoss: Vector3, wo: String, dauer: float, schwer := false) -> void:
	var lokal := global_basis.orthonormalized().inverse() * stoss
	var clip := "treffer_kopf"
	if lokal.z < -0.6:
		clip = "treffer_ruecken"
	elif wo == "bauch":
		clip = "treffer_bauch"
	elif wo == "brust":
		clip = "treffer_brust"
	elif wo == "links" or lokal.x < -0.5:
		clip = "treffer_links"
	elif wo == "rechts" or lokal.x > 0.5:
		clip = "treffer_rechts"
	spiele(clip + "_schwer" if schwer else clip, dauer)


## Legt ein Netz aus den Requisiten in eine Hand. Leerer Name räumt sie leer.
## griff: Höhe am Gegenstand, an der die Faust zupackt. kopfueber dreht ihn um, etwa Flaschen ohne Boden.
func in_hand(netz: Node3D, seite := "Left", griff := 0.10, kopfueber := false) -> void:
	_halterung(seite)
	for k: Node in _griff[seite].get_children():
		if not k in _handnetze.get(seite, {}).values():
			k.queue_free()
	if netz:
		_griff[seite].add_child(netz)
		# Aufrecht in der Faust: oben ist die Daumenseite, in der Ruhehaltung also vorn (+z am Skelett)
		var ruhe := skelett.get_bone_global_rest(skelett.find_bone(seite + "Hand")).basis.orthonormalized().inverse()
		var vorn := (ruhe * Vector3.BACK).normalized()
		var hoch := (vorn + Vector3.UP * 0.55).normalized()
		var weg := (Vector3.UP - vorn * 0.55).normalized()
		netz.transform = Transform3D(Basis(hoch.cross(weg), hoch, weg), Vector3(0.0, 0.085, 0.0))
		if seite == "Left" and ich_sicht:
			griff = _griffhoehe(netz, griff, kopfueber)
		if kopfueber:
			netz.rotate_object_local(Vector3.RIGHT, PI)
		netz.translate_object_local(Vector3(0, -griff, 0))


## Hängt etwas an den Kopf. ort: von der Mitte des Kopfknochens aus, wie die Figur in Ruhe steht (vorn ist -z).
func am_kopf(netz: Node3D, ort: Vector3) -> void:
	var b := BoneAttachment3D.new()
	b.bone_name = "Head"
	skelett.add_child(b)
	var ruhe := skelett.get_bone_global_rest(skelett.find_bone("Head"))
	b.add_child(netz)
	# Im Skelett schaut das Gesicht nach +z
	var dreh := Basis(Vector3.UP, PI)
	netz.transform = ruhe.affine_inverse() * Transform3D(dreh, ruhe.origin + dreh * ort)
	netz.tree_exited.connect(b.queue_free)


func _halterung(seite: String) -> BoneAttachment3D:
	if not _griff.has(seite):
		var b := BoneAttachment3D.new()
		b.bone_name = seite + "Hand"
		skelett.add_child(b)
		_griff[seite] = b
	return _griff[seite]


## Lage der Handmodelle in der Grundhaltung mit ausgestreckten Armen, am Skelett gemessen
static func handlage(seite: String) -> Basis:
	return Basis(Vector3(0, 0, -1), Vector3.UP, Vector3.RIGHT) if seite == "Right" else Basis(Vector3(0, 0, 1), Vector3.UP, Vector3.LEFT)


## Lage einer Hand, die etwas hält, gemessen am Ding: ort ist die Griffstelle, finger ihre Richtung, flaeche schaut aus der Handfläche.
static func handgriff(seite: String, form: String, ort: Vector3, finger: Vector3, flaeche: Vector3, dick := 0.0) -> Transform3D:
	var z := -finger.normalized()
	var y := -(flaeche - z * flaeche.dot(z)).normalized()
	var b := Basis(y.cross(z), y, z)
	var mitte: Vector3 = GRIFFMITTE.get(form, Vector3(0, -0.05, -0.1))
	if form in ["glas", "hals"]:
		# Dickes liegt tiefer in der Hand
		mitte.y = -0.026 - dick
	return Transform3D(b, ort - b * (mitte if seite == "Right" else mitte * Vector3(-1, 1, 1)))


## Hängt etwas so in die Hand, dass es zu handgriff() passt. leer räumt vorher aus.
func fasse(ding: Node3D, seite: String, griff: Transform3D, leer := true) -> void:
	if leer:
		in_hand(null, seite)
	var ruhe := skelett.get_bone_global_rest(skelett.find_bone(seite + "Hand")).basis.orthonormalized()
	_halterung(seite).add_child(ding)
	ding.transform = Transform3D(ruhe.inverse() * handlage(seite), Vector3.ZERO) * griff.affine_inverse()


## Fistus hat einzeln gebaute Hände, je Haltung ein Netz (quellen/haende.py)
func _baue_haende() -> void:
	var alle: Node = load("res://modelle/haende.glb").instantiate()
	for seite: String in ["Left", "Right"]:
		_handnetze[seite] = {}
		var ruhe := skelett.get_bone_global_rest(skelett.find_bone(seite + "Hand")).basis.orthonormalized()
		for form: String in HANDFORMEN:
			var m: MeshInstance3D = alle.find_child(form + ("_rechts" if seite == "Right" else "_links"), true, false).duplicate()
			Materialien.anwenden(m)
			m.basis = ruhe.inverse() * handlage(seite) * Basis.from_scale(Vector3.ONE * 1.2)
			m.position = Vector3.ZERO
			m.visible = form == "faust"
			_halterung(seite).add_child(m)
			_handnetze[seite][form] = m
	alle.free()


## faust, griff, offen, locker oder mittelfinger
func handform(seite: String, form: String) -> void:
	for f: String in _handnetze.get(seite, {}):
		_handnetze[seite][f].visible = f == form


func zeigt_handform(seite: String) -> String:
	for f: String in _handnetze.get(seite, {}):
		if _handnetze[seite][f].visible:
			return f
	return ""


## In der Ich-Sicht soll von jeder Sache genug aus der Faust ragen, auch von kleinen wie Becher oder Joint.
static func _griffhoehe(netz: Node3D, griff: float, kopfueber: bool) -> float:
	var teile := netz.find_children("*", "MeshInstance3D", true, false)
	if netz is MeshInstance3D:
		teile.append(netz)
	var tief := INF
	var hoch := -INF
	for m: MeshInstance3D in teile:
		tief = minf(tief, m.get_aabb().position.y)
		hoch = maxf(hoch, m.get_aabb().end.y)
	if teile.is_empty():
		return griff
	return minf(maxf(griff, tief + 0.17), hoch + 0.04) if kopfueber else maxf(minf(griff, hoch - 0.17), tief - 0.04)


## Netz der Sache in dieser Hand, sonst null
func sache_in_hand(seite: String) -> Node3D:
	for k: Node in _griff[seite].get_children() if _griff.has(seite) else []:
		if not k.is_queued_for_deletion() and not k in _handnetze.get(seite, {}).values():
			return k
	return null


func handort(seite := "Left") -> Vector3:
	return (skelett.global_transform * skelett.get_bone_global_pose(skelett.find_bone(seite + "Hand"))).origin


## Riesige Fäuste durch bunte Pillen
func handgroesse(faktor: float) -> void:
	for seite: String in _handnetze:
		for m: MeshInstance3D in _handnetze[seite].values():
			m.scale = Vector3.ONE * 1.2 * faktor


## Riesenköpfe durch bunte Pillen
func kopfgroesse(faktor: float) -> void:
	skelett.set_bone_pose_scale(skelett.find_bone("Head"), Vector3.ONE * faktor)


## In der Ich-Sicht ist der Kopf unsichtbar
func ohne_kopf(ja: bool) -> void:
	ich_sicht = ja
	for n: String in ["Head", "Neck"]:
		skelett.set_bone_pose_scale(skelett.find_bone(n), Vector3.ONE * (0.001 if ja else 1.0))
