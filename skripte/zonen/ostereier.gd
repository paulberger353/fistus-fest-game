class_name Ostereier
extends Node
## Kleine Extras im Club: Maurice, das Starren und die Punktlandung.
## Sie geben nur Punkte und ändern nichts am Fortschritt.

const BUNT: Array[Color] = [Color("#ff3fae"), Color("#2fe6d8"), Color("#ffd24a"), Color("#8a5cff")]

var zone: Zone
## Fläche, auf der das Stillstehen zählt
var tanz := Rect2()
var maurice: Maurice
var still := 0.0

var _da := false
var _anker := Vector3.INF
var _gestarrt := false
var _soll := 0.0
var _gelandet := false


static func neu(zone_: Zone, tanz_: Rect2) -> Ostereier:
	var o := Ostereier.new()
	o.zone = zone_
	o.tanz = tanz_
	return o


## ruhig: gerade läuft kein großer Kampf
func schritt(delta: float, ruhig: bool) -> void:
	_punktlandung()
	if not ruhig:
		still = 0.0
		return
	_stelle_maurice()
	_zaehle_stille(delta)


func _stelle_maurice() -> void:
	if _da or Spiel.koerper.pegel < Werte.zahl("zonen", "ostereier.maurice_pegel"):
		return
	_da = true
	if zone.war_schon_dran("maurice"):
		return
	maurice = Maurice.neuer()
	# Nicht direkt vor der Nase auftauchen
	if zone.fistus_nah(maurice.position, 5.0):
		maurice.position = Maurice.WEG[4]
	zone.add_child(maurice)


func _zaehle_stille(delta: float) -> void:
	var f := Spiel.fistus
	var ort := f.global_position
	if _gestarrt or Spiel.szene != null or f.gehalten or not tanz.has_point(Vector2(ort.x, ort.z)):
		still = 0.0
		return
	if not _anker.is_finite() or Vector2(ort.x - _anker.x, ort.z - _anker.z).length() > 0.25:
		_anker = ort
		still = 0.0
	still += delta
	if still < Werte.zahl("zonen", "ostereier.stille"):
		return
	_gestarrt = true
	var dauer := Werte.zahl("zonen", "ostereier.starren")
	for g: Node in zone.get_tree().get_nodes_in_group("figuren"):
		if g is Gast and not g.wuetend and not g.liegt and g.abstand(f) < Werte.zahl("zonen", "ostereier.starren_weit"):
			g.starrt = dauer
	if zone.menge:
		zone.menge.starre(ort, dauer)
	Ton.spiele("plattenkratzer")
	Ton.mach_leiser(dauer)
	Ereignisse.schandtat.emit("ei_stille", ort, null)


## Der letzte Schluck muss genau bis 100 % reichen, zu viel zählt nicht
func _punktlandung() -> void:
	var k := Spiel.koerper
	if k.kommt_noch() > 0.0:
		if k.pegel < 99.0:
			_soll = k.pegel + k.kommt_noch()
		return
	if _soll <= 0.0:
		return
	if not _gelandet and absf(_soll - 100.0) <= Werte.zahl("zonen", "ostereier.punktlandung"):
		_gelandet = true
		Konfetti.platze(Spiel.fistus.global_position + Vector3(0, 2.0, 0) + Spiel.fistus.vorn() * 1.2, BUNT)
		Ereignisse.schandtat.emit("ei_punktlandung", Spiel.fistus.global_position, null)
	_soll = 0.0
