class_name Schlussfilm
extends Eroeffnungsfilm
## Bilder des Schlussgags in den Kulissen der Eröffnung: fünfmal dasselbe Lied, die Menge wird jedes Mal müder,
## dann geht es den bekannten Weg unter Albrechts Arm in den Container.

## Beginn der fünf Durchgänge, dann hinaustragen und werfen, in Sekunden
const DURCHGAENGE := [0.0, 4.0, 7.0, 9.0, 10.5]
const TRAGEN := 11.5
const HOF_AB := 13.2
## Im Hof läuft der Film der Eröffnung ab dieser Stelle, etwas schneller
const HOF_VON := 20.35
const HOF_TEMPO := 1.35
## Wie viele nicht mehr jubeln, je Durchgang
const MUEDE := [0.0, 0.3, 0.6, 0.85, 1.0]
## Er steht auf einer Kiste, sonst verschwände er hinter dem Pult
const AM_PULT := Vector3(0.15, 0.55, -2.35)

var _abschnitt := -1
var _wie_muede := -1


static func neu_schluss() -> Schlussfilm:
	var f := Schlussfilm.new()
	f.art = "schluss"
	f.name = "Schlussfilm"
	f.stretch = true
	f.set_anchors_preset(Control.PRESET_FULL_RECT)
	f.mouse_filter = Control.MOUSE_FILTER_IGNORE
	f.process_mode = Node.PROCESS_MODE_ALWAYS
	return f


## Sekunde im Hof, in der er aufschlägt oder der Deckel fällt, in der Zeit dieses Films
static func im_hof(eroeffnung: float) -> float:
	return HOF_AB + (eroeffnung - HOF_VON) / HOF_TEMPO


func _schluss() -> void:
	_eroeffnung()
	for f: Figur in [_fistus, _getragen]:
		Aussehen.wende_an(f)
		Aussehen.joint(f, true)
		Aussehen.haenge_an_kopf(f, "partyhut")
	_nah.free()
	_nah = null
	_udo.visible = false
	for f in _lacher:
		f.rotation.y = atan2(f.position.x - AM_PULT.x, f.position.z - AM_PULT.z)
	stelle(0.0)


func durchgang() -> int:
	var n := 0
	for i in DURCHGAENGE.size():
		if zeit >= DURCHGAENGE[i]:
			n = i
	return n


func _bewege(delta: float) -> void:
	if _albrecht == null or _nah != null:
		return
	_uhr += delta
	var teil := durchgang() if zeit < TRAGEN else 5 if zeit < HOF_AB else 6
	if teil != _abschnitt:
		_abschnitt = teil
		_beginne(teil)
	if teil < 5:
		_spielt(teil, zeit - DURCHGAENGE[teil])
	elif teil == 5:
		_durch_die_menge(0.9 + (zeit - TRAGEN) * 1.2)
	else:
		var echt := zeit
		zeit = minf(HOF_VON + (echt - HOF_AB) * HOF_TEMPO, 23.95)
		_wurf(delta)
		zeit = echt
	for f in _figuren:
		if f.visible and f.is_visible_in_tree():
			f.laufe(1.3 if f == _albrecht and teil == 5 else 0.0)


func _beginne(teil: int) -> void:
	_saal_teile.visible = teil < 6
	_hof.visible = teil == 6
	_menge.visible = teil < 5
	for m in _gasse:
		m.visible = teil == 5
		m.nimm_haltung("muede")
		m.huepfe(3.0, 0.01)
	_fistus.visible = teil < 5
	_albrecht.visible = teil >= 5
	_getragen.visible = teil >= 5
	_schulter.visible = false
	for l in _vorn:
		l.visible = teil < 5
	_arme[0].kraft["Right"] = 1.0 if teil == 5 else 0.0
	_arme[0].kraft["Left"] = 0.0
	_arme[1].kraft["Right"] = 0.0
	if teil < 5:
		_fistus.transform = Transform3D(Basis(Vector3.UP, PI), AM_PULT)
		_fistus.loese()
		# Nadel hoch, Nadel wieder an den Anfang
		_fistus.spiele("benutzen", 0.9 if teil < 2 else 0.5)
		_fistus.grundhaltung = "jubeln"
		_ermuede(teil)
	elif teil == 6:
		einstellung = 5
		_albrecht.grundhaltung = "stehen"
		_albrecht.position = HOF + Vector3(-1.75, 0, 0.75)
		_albrecht.rotation.y = -PI / 2.0 + 0.7 - 0.35
		_albrecht.spiele("griff_und_wurf", 1.8 / HOF_TEMPO)


func _ermuede(teil: int) -> void:
	_wie_muede = teil
	var anteil: float = MUEDE[teil]
	_menge.nimm_haltung("muede", anteil)
	_menge.huepfe(7.0 - teil * 1.1, 0.09 * (1.0 - anteil) + 0.004)
	for i in _lacher.size():
		# Dieselben immer zuerst
		_lacher[i].grundhaltung = "muede" if float((i * 4) % _lacher.size()) / _lacher.size() < anteil else ["jubeln", "faeuste_hoch", "huepfen"][i % 3]
		_lacher[i].mimik.ruhe = "betrunken" if _lacher[i].grundhaltung == "muede" else "froh"


## Schräg hinter ihm und so weit weg, dass sein Partyhut ganz im Bild bleibt. Vor ihm liegt der ganze Saal.
func hinter_ihm(s: float) -> void:
	_kamera.fov = 58.0
	_kamera.look_at_from_position(Vector3(-2.15, 2.75, -3.8).lerp(Vector3(-1.8, 2.6, -3.72), s) + _wackel(0.012), Vector3(0.75, 1.35, 3.2))


## Abwechselnd ihm über die Schulter in den Saal und aus der ersten Reihe auf ihn
func _spielt(teil: int, t: float) -> void:
	if teil % 2 == 0:
		hinter_ihm(t / 4.0)
	else:
		_kamera.fov = 36.0
		_kamera.look_at_from_position(Vector3(1.1, 2.0, 1.7).lerp(Vector3(0.7, 2.05, 1.2), t / 3.0) + _wackel(0.012), Vector3(0.1, 1.95, -2.3))
