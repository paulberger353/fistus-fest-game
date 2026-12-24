class_name Mengentausch
extends Node
## Tauscht Figuren der dichten Menge gegen echte Gäste, solange Fistus nah ist, und wieder zurück.
## Wer dabei etwas abbekommen hat, bleibt ein normaler Gast. Pflichtenheft, Kapitel 12.

## Wer in der Menge steht (Menge.VORBILDER), abwechselnd aus beiden Listen, dazu der Anteil an der ganzen Menge in Prozent
const MODELLE := [{"gast_05": 17, "gast_15": 25, "gast_22": 12}, {"gast_01": 17, "gast_09": 16, "gast_19": 13}]

var menge: Menge
var aktiv := true
## Nummer in der Menge -> Gast, der dort gerade steht
var da := {}

## Was sie anfangs in der Hand hatten
var _hatte := {}
## Plätze, deren Gast nicht mehr zurückkann: Nummer -> Gast oder null
var _luecken := {}
var _takt := 0.0


static func neu(menge_: Menge) -> Mengentausch:
	var t := Mengentausch.new()
	t.menge = menge_
	return t


func _physics_process(delta: float) -> void:
	var f := Spiel.fistus
	if f == null:
		return
	_takt -= delta
	if _takt <= 0.0:
		_takt = 0.1
		_pruefe(f)
	if f.in_menge:
		_mach_platz(f, delta)
	else:
		menge.schiebe({})


func _abstand(i: int, f: Fistus) -> float:
	var o := menge.ort(i)
	return Vector2(o.x - f.global_position.x, o.z - f.global_position.z).length()


func _pruefe(f: Fistus) -> void:
	var ruht := not aktiv or menge.laeuft_gerade()
	for i: int in da.keys():
		var g: Variant = da[i]
		if not is_instance_valid(g) or not unberuehrt(i):
			_gib_frei(i, f)
		elif ruht or _abstand(i, f) > Werte.zahl("figuren", "menge.zurueck"):
			_zurueck(i)
	if ruht:
		return
	_schliesse_luecken(f)
	var naechste := -1
	var weit := Werte.zahl("figuren", "menge.tausch")
	for i in menge.anzahl():
		var d := _abstand(i, f)
		if d < weit and not da.has(i) and not _luecken.has(i):
			weit = d
			naechste = i
	if naechste < 0:
		return
	if da.size() >= int(Werte.zahl("figuren", "menge.hoechstens")):
		var fernster: int = da.keys()[0]
		for i: int in da:
			if _abstand(i, f) > _abstand(fernster, f):
				fernster = i
		if _abstand(fernster, f) < weit + 0.4:
			return
		_zurueck(fernster)
	_hole(naechste, f)


func _hole(i: int, f: Fistus) -> void:
	var g := Gast.aus_menge(modell(i), Gast.HEMDEN[menge.hemd(i)])
	g.set_meta("menge", true)
	g.position = menge.ort(i)
	g.platz = {"ort": menge.ort(i), "blick": menge.blick, "haltung": g.haltung, "wer": g}
	var weg := menge.blick - g.position
	g.rotation.y = atan2(-weg.x, -weg.z) + menge.dreh(i)
	g.gib_etwas()
	da[i] = g
	_hatte[i] = g.sache
	menge.verstecke(i)
	Spiel.zone.add_child(g)
	# Er weicht aus, statt im Weg zu stehen
	f.add_collision_exception_with(g)


## Wer an diesem Platz steht, ist immer derselbe
static func modell(i: int) -> String:
	var arten: Dictionary = MODELLE[i % 2]
	var ganz := 0
	for a: String in arten:
		ganz += arten[a]
	# Der goldene Schnitt verteilt die Anteile gleichmäßig über die Fläche
	var wahl := fmod((i / 2) * 0.618034, 1.0) * ganz
	for a: String in arten:
		wahl -= arten[a]
		if wahl < 0.0:
			return a
	return arten.keys()[0]


## Hat ihm niemand etwas getan?
func unberuehrt(i: int) -> bool:
	var g: Gast = da[i]
	return not (g.liegt or g.fliegt or g.gepackt or g.wuetend) and g.leben >= g.leben_max and g.tut == Gast.Tut.ALLTAG and g.huepft <= 0.0 and g.sache == _hatte[i] and not Lachzeichen.traegt(g) and not g.has_meta("beruehrt")


func _zurueck(i: int) -> void:
	da[i].queue_free()
	da.erase(i)
	_hatte.erase(i)
	menge.zeige(i)


## Von jetzt an ist er ein Gast wie jeder andere, sein Platz in der Menge bleibt erst einmal leer.
func _gib_frei(i: int, f: Fistus) -> void:
	var g: Variant = da[i]
	da.erase(i)
	_hatte.erase(i)
	_luecken[i] = g if is_instance_valid(g) else null
	if is_instance_valid(g):
		g.remove_meta("menge")
		f.remove_collision_exception_with(g)


## Lücken füllen sich nur, wo Fistus nicht hinsieht.
func _schliesse_luecken(f: Fistus) -> void:
	for i: int in _luecken.keys():
		var g: Variant = _luecken[i]
		if is_instance_valid(g) and g.abstand_zu(menge.ort(i)) < 1.2:
			continue
		var weg := menge.ort(i) + Vector3.UP - f.augen()
		if weg.length() > Werte.zahl("figuren", "menge.tausch") and rad_to_deg(f.blick().angle_to(weg)) > 75.0:
			_luecken.erase(i)
			menge.zeige(i)


## Alle in Reichweite treten zur Seite, echte Gäste wie Figuren der Menge.
func _mach_platz(f: Fistus, delta: float) -> void:
	var weite := Werte.zahl("figuren", "menge.weicht_aus")
	for g: Variant in da.values():
		if is_instance_valid(g) and g.kann_handeln() and g.abstand(f) < weite:
			g.global_position = g.global_position.move_toward(_daneben(g.global_position, f, weite), delta * 6.0)
	var versatz := {}
	for i in menge.anzahl():
		if not da.has(i) and not _luecken.has(i) and _abstand(i, f) < weite:
			versatz[i] = _daneben(menge.ort(i), f, weite)
	menge.schiebe(versatz)


static func _daneben(ort: Vector3, f: Fistus, weite: float) -> Vector3:
	var weg := Vector3(ort.x - f.global_position.x, 0, ort.z - f.global_position.z)
	if weg.length() < 0.02:
		weg = f.global_basis.x
	var ziel := f.global_position + weg.normalized() * weite
	return Vector3(ziel.x, ort.y, ziel.z)
