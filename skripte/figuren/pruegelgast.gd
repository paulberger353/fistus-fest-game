class_name Pruegelgast
extends Gast
## Gast der großen Prügelei: Er sucht sich sein Gegenüber, schlägt und steckt ein, und nach dem Sieg klopft er Fistus auf
## die Schulter. Fistus trifft er nur aus Versehen. Wen Fistus wütend macht, der kämpft wie jeder andere Gast.

enum Was { PRUEGELT, GRATULIERT, FREI }

## Zum Zuschlagen, zum Einstecken und wie lange es bis zum nächsten Schlag dauert
const SCHLAEGE := ["schlag_links", "schlag_rechts", "schwinger", "haken"]
const STECKT_EIN := ["treffer_kopf", "treffer_brust", "rueckstoss"]
const PAUSE_VON := 0.5
const PAUSE_BIS := 1.7
const ARMLAENGE := 1.15
## So weit reicht das Klopfen, und dann sitzt es auf der Schulter
const KLOPFT_AUS := 1.0
const KLOPFT_BEI := [0.37, 0.67, 0.97]

var was := Was.PRUEGELT
var gegenueber: Pruegelgast
## Geht nach der Prügelei nach Hause, sonst feiert er weiter
var geht_heim := false
## So lange läuft er Fistus nach dem Sieg noch nach
var sucht := 0.0

var _bis_schlag := 0.0
var _klopft := -1.0
var _klaps := 0


static func fuer(modell_: String) -> Pruegelgast:
	var g := Pruegelgast.new()
	g.art = "meckerer"
	g.leben = Werte.zahl("figuren", "meckerer.leben")
	g.leben_max = g.leben
	g.nimm_modell(modell_)
	g.ton_farbe = Gast._ziehe_farbe(modell_)
	g.groesse *= Spiel.zufall.randf_range(0.96, 1.05)
	g.haltung = "faeuste_hoch"
	g.gesteuert = true
	g.steht_fest = true
	g._bis_schlag = Spiel.zufall.randf_range(0.0, PAUSE_BIS)
	return g


func _verhalten(delta: float) -> void:
	if was == Was.FREI or wuetend or tut != Tut.ALLTAG or huepft > 0.0:
		super(delta)
	elif was == Was.GRATULIERT:
		_gratuliere(delta)
	else:
		_pruegle(delta)


func kann_einstecken() -> bool:
	return was == Was.PRUEGELT and kann_handeln() and not wuetend


func _pruegle(delta: float) -> void:
	if not is_instance_valid(gegenueber) or not gegenueber.kann_einstecken() or gegenueber.gegenueber != self:
		gegenueber = null
		stehe()
		return
	if abstand(gegenueber) > ARMLAENGE:
		laufe_zu(gegenueber.global_position, 2.5)
		return
	stehe()
	schaue_zu(gegenueber.global_position, delta)
	_bis_schlag -= delta
	if _bis_schlag > 0.0:
		return
	_bis_schlag = Spiel.zufall.randf_range(PAUSE_VON, PAUSE_BIS)
	figur.spiele(SCHLAEGE[Spiel.zufall.randi() % SCHLAEGE.size()], 0.7)
	gegenueber.stecke_ein()
	var f := Spiel.fistus
	if f and abstand(f) < 1.1 and Spiel.zufall.randf() < 0.3:
		f.nimm_treffer(Treffer.neu(self, "versehen", Werte.zahl("zonen", "pruegelei.gast_schaden")).ziele(f))
	elif randf() < 0.4:
		Ton.spiele("schlag_leicht", global_position)


## Der Schlag kommt an, gleich darauf ist er selbst dran.
func stecke_ein() -> void:
	_bis_schlag = maxf(_bis_schlag, 0.55)
	get_tree().create_timer(0.2, false).timeout.connect(func() -> void:
		if kann_einstecken():
			figur.spiele(STECKT_EIN[Spiel.zufall.randi() % STECKT_EIN.size()], 0.5))


# --- Nach dem Sieg ----------------------------------------------------------

func gratuliere(dauer: float) -> void:
	was = Was.GRATULIERT
	sucht = dauer
	figur.grundhaltung = "stehen"


func _gratuliere(delta: float) -> void:
	var f := Spiel.fistus
	if _klopft >= 0.0:
		_klopft += delta
		if _klaps < KLOPFT_BEI.size() and _klopft >= KLOPFT_BEI[_klaps]:
			_klaps += 1
			if abstand(f) < KLOPFT_AUS + 0.5:
				Ton.spiele("klatschen_klaps", global_position)
		if _klopft >= Bewegungen.laenge("schulterklopfen"):
			lass_gut_sein()
		return
	sucht -= delta
	if sucht <= 0.0:
		lass_gut_sein()
		return
	schaue_zu(f.global_position, delta)
	if abstand(f) > KLOPFT_AUS:
		laufe_zu(f.global_position, 3.6)
		return
	stehe()
	_klopft = 0.0
	figur.spiele("schulterklopfen")


## Von jetzt an ist er ein Gast wie jeder andere.
func lass_gut_sein() -> void:
	was = Was.FREI
	gesteuert = false
	steht_fest = false
	figur.grundhaltung = "stehen"
	if tut == Tut.ALLTAG and geht_heim:
		tut = Tut.GEHT
