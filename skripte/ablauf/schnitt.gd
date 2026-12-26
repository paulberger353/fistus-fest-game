class_name Schnitt
extends Zwischenszene
## Harter Schnitt nach dem Trip, 5 s: Stille, die normale Bühne. Fistus kniet schnaufend auf dem zerfetzten Pappaufsteller,
## Udo liegt drei Meter daneben und war auf Usedom.

const FISTUS := Vector3(1.5, 1.0, -15.0)
const UDO := Vector3(-1.5, 1.0, -15.0)
const SPRICHT_AB := 1.1

var _udo: Kaempfer
var _aufsteller: Zerstoerbar
var _kamera: Camera3D
var _figur: Figur
var _gesagt := false


static func neu(udo: Kaempfer, aufsteller: Zerstoerbar) -> Schnitt:
	var s := Schnitt.new()
	s.kennung = "schnitt"
	s._udo = udo
	s._aufsteller = aufsteller
	return s


## Der Aufsteller steht nicht mehr hinter dem Pult, er liegt in Fetzen unter Fistus. Gilt auch, wenn die Szene übersprungen wird.
static func zerfetze(aufsteller: Zerstoerbar) -> void:
	aufsteller.visible = false
	if Spiel.zone.has_node("Fetzen"):
		return
	var fetzen := Buehnenteile.aufsteller_kaputt()
	fetzen.name = "Fetzen"
	fetzen.position = FISTUS + Vector3(0, 0.004, 0.1)
	fetzen.rotation.y = -0.35
	Spiel.zone.add_child(fetzen)


func _spiele() -> void:
	Ton.musik("")
	Ton.musikfilter(0.0)
	zerfetze(_aufsteller)
	Spiel.fistus.sicht.visible = false
	_figur = Figur.spielfigur("fistus")
	_figur.process_mode = Node.PROCESS_MODE_ALWAYS
	_figur.position = FISTUS + Vector3.UP * 0.02
	_figur.rotation.y = PI * 0.86
	Spiel.zone.add_child(_figur)
	Aussehen.wende_an(_figur)
	Aussehen.joint(_figur, true)
	_figur.grundhaltung = "schnaufen"
	_udo.figur.process_mode = Node.PROCESS_MODE_ALWAYS
	_kamera = Camera3D.new()
	_kamera.fov = 48.0
	Spiel.zone.add_child(_kamera)
	_kamera.make_current()
	_schritt(0.0)


func _schritt(delta: float) -> void:
	_figur.laufe(0.0)
	var t := zeit / _dauer()
	_kamera.look_at_from_position(Vector3(0.35, 2.05 - t * 0.25, -10.9 - t * 0.55), Vector3(0.0, 1.42, -15.1))
	if fmod(zeit, 1.2) < delta:
		Ton.stimme(null, "schnaufen")
	if not _gesagt and zeit >= SPRICHT_AB:
		_gesagt = true
		Ereignisse.sprechblase.emit(_udo, Texte.text("ingo.boden"), _dauer() - SPRICHT_AB)
	if zeit >= _dauer():
		ende()


func _dauer() -> float:
	return Werte.zahl("szenen", "dauer.schnitt")


func _ergebnis() -> void:
	zerfetze(_aufsteller)
	Spiel.fistus.sicht.visible = true
	_udo.figur.process_mode = Node.PROCESS_MODE_INHERIT
	_figur.queue_free()
	_kamera.queue_free()


func naechstes_ziel() -> Dictionary:
	return {"name": "Harter Schnitt"}
