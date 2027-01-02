class_name Ausziehen
extends Node
## Fistus zieht einen Bewusstlosen aus, 3 bis 4 s lang und Stück für Stück: Die Schuhe fliegen, am langen Ärmel klemmt es,
## das kurze Hemd hängt am Kopf fest, das ärmellose schnalzt wie Gummi. Die Hose geht Bein für Bein, der Rock dreht sich herunter.
## Beim letzten Ruck setzt sich Fistus auf den Hintern. Wird er gestört, fällt der Rest einfach herunter.

signal vorbei

const SCHUH := 0.40
const OBEN := {"lang": 1.25, "kurz": 1.05, "ohne": 0.80}
const UNTEN := {"hose": 1.15, "kurz": 0.90, "rock": 1.05}
const PLUMPS := 0.55
## Länger wartet er nicht auf die Rechnung nebenher
const WARTEN := 0.35
## Kleidung liegt so weit neben ihm, in Metern
const DANEBEN := 0.85

var opfer: Kaempfer
var art := ""
var dauer := 0.0
var zeit := 0.0
var _f: Fistus
var _garderobe: Entkleidung.Garderobe
## [Stück, Bewegung, Beginn, Ende]
var _plan := []
var _nr := -1
var _stueck: MeshInstance3D
var _ruhe: Transform3D
var _gestoert := 0
var _wartet := 0.0
var _hin := Vector3.BACK


static func neu(opfer_: Kaempfer, f: Fistus) -> Ausziehen:
	var a := Ausziehen.new()
	a.name = "Ausziehen"
	a.opfer = opfer_
	a._f = f if f and f.global_position.distance_to(opfer_.global_position) < 3.0 else null
	var auswahl := Entkleidung.arten(Entkleidung.modell(opfer_.figur))
	# Nur fürs Auge, darum nicht aus dem Zufall der Regeln
	a.art = auswahl[randi() % auswahl.size()]
	return a


func _ready() -> void:
	_ruhe = opfer.figur.transform
	_garderobe = Entkleidung.Garderobe.neu(opfer.figur, art)
	if _f:
		_hin = opfer.global_basis.inverse() * (_f.global_position - opfer.global_position)
		_hin.y = 0.0
		_hin = _hin.normalized() if _hin.length() > 0.05 else Vector3.BACK


func _exit_tree() -> void:
	# Die Rechnung nebenher darf ihre Daten nicht überleben
	if _garderobe:
		_garderobe.warte_nur()


func _physics_process(delta: float) -> void:
	if opfer.liege_zeit < 5.0 and not opfer.steht_auf:
		opfer.liege_zeit = 5.0
	if _plan.is_empty():
		_wartet += delta
		if not _garderobe.fertig() and _wartet < WARTEN:
			return
		_garderobe.warte()
		_plane()
	zeit += delta
	if _nr >= 0 and _f and _nr < _plan.size():
		_gestoert = _gestoert + 1 if _f.handlung.get("name", "") != "ausziehen" else 0
		if _gestoert > 4 or not opfer.liegt or opfer.fliegt:
			beende()
			return
	while _nr < _plan.size() and (_nr < 0 or zeit >= _plan[_nr][3]):
		if _nr >= 0:
			_loese(_plan[_nr])
		_nr += 1
		if _nr < _plan.size():
			_fasse(_plan[_nr])
		else:
			_plumps()
	if _nr < _plan.size():
		_zerre(_plan[_nr], inverse_lerp(_plan[_nr][2], _plan[_nr][3], zeit))
	elif zeit >= dauer:
		_schluss()


func _plane() -> void:
	var t := 0.0
	var folge := [[Entkleidung.Teil.SCHUHE, "schuh", SCHUH], [Entkleidung.Teil.SCHUH_RECHTS, "schuh", SCHUH],
		[Entkleidung.Teil.OBEN, _garderobe.aermel, OBEN[_garderobe.aermel]], [Entkleidung.Teil.UNTEN, _garderobe.unten, UNTEN[_garderobe.unten]]]
	for s: Array in folge:
		_plan.append([s[0], s[1], t, t + s[2]])
		t += s[2]
	dauer = t + PLUMPS


## Alles auf einmal: Was noch an ihm hängt, fällt herunter.
func beende() -> void:
	if _plan.is_empty():
		_garderobe.warte()
		_plane()
	_nr = maxi(_nr, 0)
	while _nr < _plan.size():
		if _stueck == null:
			_stueck = _garderobe.nimm(_plan[_nr][0])
		_loese(_plan[_nr])
		_nr += 1
	_schluss()


func _schluss() -> void:
	opfer.figur.transform = _ruhe
	vorbei.emit()
	queue_free()


func _knochen(name_: String) -> Vector3:
	var sk := opfer.figur.skelett
	return sk.get_bone_global_pose(sk.find_bone(name_)).origin


func _fasse(p: Array) -> void:
	_stueck = _garderobe.nimm(p[0])
	if _f == null:
		return
	var wo: String = {Entkleidung.Teil.SCHUHE: "LeftFoot", Entkleidung.Teil.SCHUH_RECHTS: "RightFoot", Entkleidung.Teil.OBEN: "Chest"}.get(p[0], "Hips")
	_f.haende.griffziel = opfer.figur.skelett.global_transform * _knochen(wo) + Vector3.UP * 0.12
	_f.beginne("ausziehen", p[3] - p[2] + 0.03, 1.0, Callable(), 0.0)
	_f.figur.spiele("aufheben_boden", p[3] - p[2], "arme")


## Das Stück rutscht am Körper entlang, der Mann zuckt bei jedem Ruck mit. t läuft von 0 bis 1.
func _zerre(p: Array, t: float) -> void:
	var weg := 0.0
	var dehnung := 0.0
	var dreh := 0.0
	var ruck := 0.0
	match p[1]:
		"schuh":
			weg = 0.10 * smoothstep(0.55, 1.0, t)
			ruck = 0.3 * sin(t * 40.0) * smoothstep(0.2, 0.6, t)
		"lang":
			# Bis zu den Ellbogen geht es, dann klemmt der Ärmel, und auf einmal ist er frei
			weg = 0.26 * smoothstep(0.0, 0.35, t) + 0.55 * smoothstep(0.84, 1.0, t)
			dehnung = 0.55 * smoothstep(0.35, 0.80, t) * (1.0 - smoothstep(0.84, 0.92, t))
			dreh = 0.10 * sin(t * 62.0) * smoothstep(0.35, 0.45, t) * (1.0 - smoothstep(0.80, 0.86, t))
			ruck = smoothstep(0.35, 0.8, t) * (1.0 + 0.25 * sin(t * 62.0)) * (1.0 - smoothstep(0.84, 0.94, t))
		"kurz":
			if p[0] == Entkleidung.Teil.OBEN:
				# Hängt am Kopf fest, zweimal nachgefasst
				weg = 0.30 * smoothstep(0.0, 0.40, t) + 0.05 * sin(t * 30.0) * smoothstep(0.40, 0.5, t) * (1.0 - smoothstep(0.75, 0.85, t)) + 0.55 * smoothstep(0.82, 1.0, t)
				ruck = 0.8 * smoothstep(0.4, 0.75, t) * (1.0 - smoothstep(0.82, 0.95, t))
			else:
				# Die kurze Hose hüpft in drei Rucken herunter
				weg = 0.85 * (floorf(t * 3.0) + smoothstep(0.55, 1.0, fposmod(t * 3.0, 1.0))) / 3.0
				ruck = 0.8 * sin(PI * smoothstep(0.55, 1.0, fposmod(t * 3.0, 1.0)))
		"ohne":
			# Wie Gummi: lang gezogen, dann schnalzt es weg
			dehnung = 0.75 * smoothstep(0.0, 0.7, t) * (1.0 - smoothstep(0.78, 0.85, t))
			weg = 0.10 * smoothstep(0.0, 0.7, t) + 0.80 * smoothstep(0.80, 1.0, t)
			ruck = 0.9 * smoothstep(0.1, 0.7, t) * (1.0 - smoothstep(0.78, 0.9, t))
		"hose":
			# Erst das eine Bein, dann das andere, er rutscht ein Stück mit
			weg = 0.32 * smoothstep(0.0, 0.35, t) + 0.28 * smoothstep(0.42, 0.68, t) + 0.35 * smoothstep(0.78, 1.0, t)
			dreh = 0.16 * sin(smoothstep(0.1, 0.9, t) * TAU)
			ruck = 0.7 * sin(PI * clampf(t / 0.38, 0.0, 1.0)) + 0.9 * sin(PI * clampf((t - 0.40) / 0.32, 0.0, 1.0)) + 0.6 * sin(PI * clampf((t - 0.76) / 0.24, 0.0, 1.0))
		"rock":
			# Dreht sich beim Ziehen um ihn herum
			weg = 0.95 * smoothstep(0.15, 1.0, t)
			dreh = TAU * 1.5 * smoothstep(0.0, 0.9, t)
			ruck = 0.5 * sin(t * 24.0)
	if _stueck:
		_stueck.transform = _lage(p[0], weg, dehnung, dreh)
	var f := opfer.figur
	var seit := _hin.cross(Vector3.UP)
	f.transform = _ruhe
	f.position += _hin * 0.055 * ruck + Vector3.UP * 0.035 * absf(ruck)
	f.basis = Basis(seit.normalized(), -0.07 * ruck) * _ruhe.basis


## Verschiebung im Skelett: Oberteile gehen über den Kopf, Hosen über die Füße, gedehnt wird entlang des Körpers.
func _lage(teil: int, weg: float, dehnung: float, dreh: float) -> Transform3D:
	var huefte := _knochen("Hips")
	var ziel := _knochen("Neck")
	var anker := huefte
	if teil == Entkleidung.Teil.UNTEN:
		ziel = (_knochen("LeftFoot") + _knochen("RightFoot")) / 2.0
	elif teil == Entkleidung.Teil.SCHUHE or teil == Entkleidung.Teil.SCHUH_RECHTS:
		var s := "Left" if teil == Entkleidung.Teil.SCHUHE else "Right"
		ziel = _knochen(s + "Foot")
		anker = ziel
		huefte = _knochen(s + "LowerLeg")
	var achse := (ziel - huefte).normalized()
	if achse.length() < 0.5:
		achse = Vector3.UP
	var quer := achse.cross(Vector3.RIGHT if absf(achse.x) < 0.8 else Vector3.UP).normalized()
	var b := Basis(quer, achse, quer.cross(achse))
	var eng := 1.0 + 0.06 * smoothstep(0.0, 0.2, weg)
	var streck := b * Basis.from_scale(Vector3(eng - dehnung * 0.12, 1.0 + dehnung, eng - dehnung * 0.12)) * b.transposed()
	streck = Basis(achse, dreh) * streck
	return Transform3D(streck, anker - streck * anker + achse * weg)


## Ab ist es: Das Stück fliegt neben ihn, ein Schuh auch einmal über Fistus hinweg.
func _loese(p: Array) -> void:
	if _stueck == null:
		return
	var s := _stueck
	_stueck = null
	if not opfer.is_inside_tree() or Spiel.zone == null:
		s.queue_free()
		return
	var schuh: bool = p[1] == "schuh"
	var hin := opfer.global_basis * _hin
	var quer := hin.cross(Vector3.UP).normalized()
	var ziel := opfer.global_position + quer * DANEBEN + hin * (0.12 if p[0] == Entkleidung.Teil.OBEN else -0.12)
	if schuh:
		ziel = opfer.global_position + hin * (2.6 if p[0] == Entkleidung.Teil.SCHUHE else 0.5) + quer * (0.5 if p[0] == Entkleidung.Teil.SCHUHE else 1.15)
	Spiel.zone.add_child(Kleiderhaufen.wirf(s, ziel, 1.5 if schuh else 0.8, schuh))
	Ton.spiele("ausziehen", opfer.global_position, "koerper")


## Der letzte Ruck war zu viel
func _plumps() -> void:
	opfer.figur.transform = _ruhe
	if _f == null or not is_instance_valid(_f):
		return
	_f.stuerze(PLUMPS)
	_f.stosse(-_f.vorn() * 2.2)
	Ton.stimme(_f, "grunzen")
