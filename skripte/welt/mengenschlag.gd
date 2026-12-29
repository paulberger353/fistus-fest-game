class_name Mengenschlag
extends Node3D
## Schläge in die dichte Menge: Wen die Faust trifft, der wird für ein paar Sekunden zur echten Figur, fliegt um, steht
## lachend wieder auf und verschwindet danach wieder unter den anderen.

## So viele echte Figuren gibt es höchstens zugleich
const HOECHSTENS := 5

var mengen: Array[Menge] = []
var saetze := "party.getroffen"
## Einstecker -> [Menge, Nummer, Sekunden bis zum Rücktausch]
var da := {}


static func neu(mengen_: Array[Menge]) -> Mengenschlag:
	var m := Mengenschlag.new()
	m.mengen = mengen_
	return m


func _ready() -> void:
	add_to_group("mengenschlag")


## Ein Schlag, der sonst niemanden traf. Gibt zurück, ob jemand aus der Menge im Weg stand.
func schlag(t: Treffer, weite: float) -> bool:
	if da.size() >= HOECHSTENS and not _tausche_zurueck(true):
		return false
	var f := Spiel.fistus
	var beste: Menge = null
	var nummer := -1
	# Die Menge weicht ihm aus, darum darf der Arm hier etwas länger sein
	var nah := weite + ClubFest.PLATZ
	for m in mengen:
		if m.laeuft_gerade() or absf(m.hoehe - f.global_position.y) > 1.2:
			continue
		for i in m.anzahl():
			var weg := m.steht_bei(i) - f.global_position
			weg.y = 0.0
			if weg.length() < nah and not m.ist_versteckt(i) and rad_to_deg(f.vorn().angle_to(weg)) < 38.0:
				nah = weg.length()
				beste = m
				nummer = i
	if beste == null:
		return false
	var e := hole(beste, nummer)
	t.richtung = (e.global_position - f.global_position).slide(Vector3.UP).normalized()
	return e.nimm_treffer(t)


func hole(m: Menge, i: int) -> Einstecker:
	var f := Figur.spielfigur(m.modell(i), Gast.HEMDEN[m.hemd(i)])
	f.position = m.steht_bei(i)
	f.scale = Vector3.ONE * float(Gast.MODELLE[m.modell(i)][0]) / 1.8 * m.groesse(i)
	var weg := m.blick - f.position
	f.rotation.y = atan2(-weg.x, -weg.z) + m.dreh(i)
	f.grundhaltung = "tanzen_1"
	add_child(f)
	f.laufe(0.0)
	var e := Einstecker.mit_mund(f, Gast.MODELLE[m.modell(i)][1], saetze)
	da[e] = [m, i, 3.0]
	m.verstecke(i)
	return e


func _physics_process(delta: float) -> void:
	for e: Einstecker in da:
		if not e.beschaeftigt():
			da[e][2] -= delta
			e.figur.laufe(0.0)
	_tausche_zurueck(false)


## eilig: Auch wer erst kurz steht, darf zurück, der Platz wird gebraucht
func _tausche_zurueck(eilig: bool) -> bool:
	for e: Einstecker in da.keys():
		var p: Array = da[e]
		if not e.beschaeftigt() and (p[2] <= 0.0 or eilig):
			p[0].zeige(p[1])
			da.erase(e)
			e.figur.queue_free()
			return true
	return false
