class_name Schlaefer
extends Statist
## Wacht nie auf, egal was passiert. Lässt sich einmal unbemerkt durchsuchen.

var fund: Sache

var _schnarcht := 1.0


## ort liegt unter dem Becken auf der Liegefläche, dreh zeigt vom Becken weg zu den Füßen.
static func im_schlaf(modell: String, ort: Vector3, dreh: float, fund_: Sache, ton := Color.WHITE) -> Schlaefer:
	var s := Schlaefer.new()
	s._richte(modell, ort, dreh, "stehen", ton)
	s.fund = fund_
	s.hoerweite = 5.0
	return s


func _ready() -> void:
	super()
	add_to_group("benutzbar")
	figur.lege_hin()
	if figur.mimik:
		figur.mimik.ruhe = "weg"
	# Beim Umfallen rutscht das Becken weg, hier soll es genau über dem Platz liegen
	var becken := to_local(_knochen("Hips"))
	figur.position -= Vector3(becken.x, 0, becken.z)


func _mach_schlagbar() -> void:
	Einstecker.an(self, figur, Einstecker.Art.LIEGT, "statist.geschlagen_schlaf", 0.6, 0.9)


func _physics_process(delta: float) -> void:
	super(delta)
	_schnarcht -= delta
	if _schnarcht <= 0.0 and Spiel.fistus and Spiel.szene == null and hoert():
		_schnarcht = 4.2
		if not Ton.redet(self):
			Ton.stimme(self, "schnarchen")


## Auch das weckt ihn nicht, er redet weiter im Schlaf
func beleidigt() -> void:
	_bis_satz = pause.x
	if not saetze.is_empty():
		sagt(Texte.zufall(saetze))


func griffpunkt() -> Vector3:
	return _knochen("Hips")


func hinweis(_f: Node3D) -> String:
	return Texte.text("wort.durchsuchen") if fund != null else ""


func benutze(f: Node3D) -> void:
	if fund == null:
		return
	f.haende.wuehle(Werte.zahl("welt", "klauen.durchsuchen"), func() -> void:
		if fund == null:
			return
		var s := fund
		fund = null
		f.haende.melde_diebstahl(global_position)
		f.haende.nimm(s), "aufheben_boden", 0.0)
