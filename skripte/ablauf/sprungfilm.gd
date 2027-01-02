class_name Sprungfilm
extends Schlussfilm
## Bilder vor der Schlussparty in der Kulisse der Eröffnung: Fistus legt auf, steigt aufs Pult und springt in die Menge.

## Beginn der Einstellungen in Sekunden
const TEILE := [0.0, 3.4, 5.2, 6.6, 8.5]
const OBENAUF := Vector3(0.1, 1.33, -1.65)
## Hier fangen sie ihn: Höhe der Hände über dem Saalboden
const GEFANGEN := Vector3(0.3, 0.72, 4.3)
const BOGEN := 1.35

var _bild := -1


static func neu_sprung() -> Sprungfilm:
	var f := Sprungfilm.new()
	f.art = "schluss"
	f.name = "Sprungfilm"
	f.stretch = true
	f.set_anchors_preset(Control.PRESET_FULL_RECT)
	f.mouse_filter = Control.MOUSE_FILTER_IGNORE
	f.process_mode = Node.PROCESS_MODE_ALWAYS
	return f


func _bewege(delta: float) -> void:
	if _albrecht == null or _nah != null:
		return
	_uhr += delta
	var n := 0
	for i in TEILE.size():
		if zeit >= TEILE[i]:
			n = i
	if n != _bild:
		_bild = n
		_zeige_bild(n)
	var t: float = zeit - TEILE[n]
	match n:
		0: _legt_auf(t)
		1: _grinst(t)
		2: _steigt(t)
		3: _fliegt(t / (TEILE[4] - TEILE[3]))
		4: _gefangen(t)
	for f in _figuren:
		if f.visible and f.is_visible_in_tree():
			f.laufe(0.0)


func _zeige_bild(n: int) -> void:
	if n == 0:
		_saal_teile.visible = true
		_hof.visible = false
		for m in _gasse:
			m.visible = false
		_albrecht.visible = false
		_getragen.visible = false
		_schulter.visible = false
		_menge.huepfe(7.0, 0.09)
		for i in _lacher.size():
			_lacher[i].grundhaltung = ["jubeln", "faeuste_hoch", "huepfen"][i % 3]
			_lacher[i].mimik.ruhe = "froh"
		for a in _arme:
			a.kraft["Right"] = 0.0
			a.kraft["Left"] = 0.0
		_fistus.transform = Transform3D(Basis(Vector3.UP, PI), AM_PULT)
		_fistus.mimik.ruhe = "froh"
	match n:
		0:
			_fistus.spiele("benutzen", 1.2)
			_fistus.grundhaltung = "jubeln"
		1:
			_fistus.grundhaltung = "stolz"
			_fistus.mimik.zeige("reden", 1.7)
		2:
			_fistus.loese()
			_fistus.grundhaltung = "faeuste_hoch"
		3:
			_fistus.loese()
			_fistus.grundhaltung = "getragen_werden"
			for f in _lacher:
				f.grundhaltung = "jubeln"


## Schräg hinter ihm: der Hut ganz im Bild, vor ihm der ganze Saal
func _legt_auf(t: float) -> void:
	_fistus.position = AM_PULT + Vector3(0, absf(sin(_uhr * 6.6)) * 0.04, 0)
	hinter_ihm(t / 3.4)


func _grinst(t: float) -> void:
	_kamera.fov = 34.0
	_kamera.look_at_from_position(Vector3(1.2, 2.05, 1.9).lerp(Vector3(0.8, 2.15, 1.3), t / 1.8) + _wackel(0.01), Vector3(0.12, 2.3, -2.3))


func _steigt(t: float) -> void:
	var s := smoothstep(0.1, 0.65, t)
	_fistus.position = AM_PULT.lerp(OBENAUF, s) + Vector3(0, sin(s * PI) * 0.4, 0)
	_kamera.fov = 50.0
	_kamera.look_at_from_position(Vector3(-2.3, 0.75, 2.9).lerp(Vector3(-2.0, 0.65, 2.5), t / 1.4) + _wackel(0.015), Vector3(0.1, 2.15, -1.7))


## In der Mitte des Bogens hängt er einen Moment in der Luft
func _fliegt(s: float) -> void:
	s = clampf(s, 0.0, 1.0)
	var weich := lerpf(s, 0.5 + 4.0 * pow(s - 0.5, 3.0), 0.55)
	var ort := (OBENAUF + Vector3.UP * 0.95).lerp(GEFANGEN, weich) + Vector3.UP * (4.0 * BOGEN * weich * (1.0 - weich))
	# Kopf voran, Bauch nach unten
	_lege(_fistus, Basis(Vector3.UP, PI + sin(_uhr * 7.0) * 0.1) * Basis(Vector3.RIGHT, lerpf(0.55, -0.15, weich)), ort)
	_kamera.fov = 56.0
	_kamera.look_at_from_position(ort + Vector3(-2.6, -0.5, 2.6).lerp(Vector3(-2.4, 0.9, 2.5), weich) + _wackel(0.015), ort + Vector3(0, 0.05, 0.1))


func _gefangen(t: float) -> void:
	var federt := -absf(sin(t * 6.0)) * exp(-t * 3.0) * 0.28
	_lege(_fistus, Basis(Vector3.UP, PI + t * 0.7) * Basis(Vector3.RIGHT, 0.02), GEFANGEN + Vector3(0, federt, 0))
	_kamera.fov = 54.0
	_kamera.look_at_from_position(Vector3(-2.2, 2.3, 7.4).lerp(Vector3(-1.5, 2.6, 6.9), t / 1.6) + _wackel(0.012), GEFANGEN + Vector3(0, 0.0, -0.3))
