class_name Gegner
extends Kaempfer
## Figur, die Fistus angreifen kann: Ansage, Treffer, Pause, Platz im Kreis, Aufgeben.
## Ein Angriff ist ein Abschnitt in den Werten mit ansage, schaden, reichweite, optional winkel, rueckstoss, wirft_um.

signal aufgegeben

var wuetend := false
var gibt_auf := true
var heimat := Vector3.ZERO
## Datei und Abschnitt des laufenden Angriffs, leer heißt keiner
var angriff := ""
var angriff_datei := "figuren"
var ansage_rest := 0.0
var pause := 0.0
var angriffe: Array[String] = []
## Abschnitt der Texte für den Ruf bei einem Angriff von hinten
var ruf := "gast.schlaeger"

var _clip := ""
var _weit_weg := 0.0
var _kreis := 0.0


func _ready() -> void:
	super()
	heimat = global_position
	_kreis = Spiel.zufall.randf_range(-PI, PI)


func _verhalten(delta: float) -> void:
	if wuetend:
		kaempfe(delta)


func werde_wuetend() -> void:
	if wuetend or liegt:
		return
	wuetend = true
	pause = maxf(pause, 0.4)
	_weit_weg = 0.0


func beruhige_dich() -> void:
	if not wuetend:
		return
	wuetend = false
	_abbrechen()
	_leitung().laesst_ab(self)
	aufgegeben.emit()


func _leitung() -> Kampfleitung:
	return Spiel.kampf


## Verhalten im Kampf, solange die Figur wütend ist
func kaempfe(delta: float) -> void:
	var f := Spiel.fistus
	if f == null:
		return
	if not angriff.is_empty():
		_fuehre_aus(delta)
		return
	pause = maxf(pause - delta, 0.0)
	var weit := abstand(f)
	if gibt_auf and weit > Werte.zahl("kampf", "gegner.aufgeben_abstand"):
		_weit_weg += delta
		if _weit_weg > Werte.zahl("kampf", "gegner.aufgeben_zeit"):
			beruhige_dich()
			return
	else:
		_weit_weg = 0.0
	if not ist_boss and not _leitung().will_angreifen(self):
		_feuere_an(delta, weit)
		return
	var name_ := waehle_angriff(weit)
	var reicht := reichweite(name_) if not name_.is_empty() else 1.6
	if weit > reicht * 0.85:
		laufe_zu(f.global_position, kampftempo())
	else:
		stehe()
		schaue_zu(f.global_position, delta)
	if not name_.is_empty() and pause <= 0.0 and weit <= reicht and winkel_zu(f.global_position) < 40.0 and f.angreifbar():
		if ist_boss or _leitung().darf_ansagen(self):
			beginne(name_)


func _feuere_an(delta: float, weit: float) -> void:
	var f := Spiel.fistus
	var platz := f.global_position + Vector3(sin(_kreis), 0, cos(_kreis)) * 5.0
	if weit < 3.8 or weit > 6.2:
		laufe_zu(platz, kampftempo() * 0.7)
	else:
		stehe()
		schaue_zu(f.global_position, delta)
		if figur:
			figur.halte("jubeln")
		if randf() < delta / 6.0 and not Ton.redet(self):
			Ton.stimme(self, "jubeln")


func kampftempo() -> float:
	return Werte.zahl("figuren", "tempo.gegner")


## So weit reicht dieser Angriff in Metern
func reichweite(name_: String) -> float:
	return Werte.zahl(angriff_datei, name_ + ".reichweite")


## Name des nächsten Angriffs. Standard: der erste.
func waehle_angriff(_weit: float) -> String:
	return angriffe[0] if not angriffe.is_empty() else ""


func beginne(name_: String, clip := "") -> void:
	angriff = name_
	ansage_rest = Werte.zahl(angriff_datei, name_ + ".ansage")
	stehe()
	if not ist_boss:
		_leitung().ansage_beginnt(self)
	_clip = clip if not clip.is_empty() else clip_fuer(name_)
	if figur and not _clip.is_empty():
		figur.hole_aus(_clip, ansage_rest)
	if Spiel.fistus and not Spiel.fistus.sieht(self):
		sagt(Texte.zufall(ruf))
	Ton.stimme(self, "ausholen")


func clip_fuer(_name: String) -> String:
	return "schlag_rechts" if Spiel.zufall.randf() < 0.5 else "schlag_links"


func _fuehre_aus(delta: float) -> void:
	if Spiel.fistus and ansage_rest > 0.12:
		schaue_zu(zielt_auf(), delta * 0.5)
	ansage_rest -= delta
	if ansage_rest > 0.0:
		return
	var name_ := angriff
	angriff = ""
	if not ist_boss:
		_leitung().ansage_endet(self)
	pause = pause_nach(name_)
	if figur and not _clip.is_empty():
		figur.schlage_durch(_clip)
	Ton.spiele("wischen", global_position)
	triff(name_)


## Wohin er beim Ausholen schaut
func zielt_auf() -> Vector3:
	return Spiel.fistus.global_position


func pause_nach(_name: String) -> float:
	return Werte.spanne("kampf", "gegner.pause")


## Treffermoment: Getroffen wird, wer jetzt noch in Reichweite und Winkel steht.
func triff(name_: String) -> void:
	var weite := reichweite(name_)
	var winkel := Werte.zahl_oder(angriff_datei, name_ + ".winkel", Werte.zahl("kampf", "gegner.winkel")) / 2.0
	var t := baue_treffer(name_)
	var f := Spiel.fistus
	if f and abstand(f) <= weite and winkel_zu(f.global_position) <= winkel:
		if f.nimm_treffer(t.ziele(f)):
			bei_erfolg(name_)


func baue_treffer(name_: String) -> Treffer:
	var t := Treffer.neu(self, name_, Werte.zahl(angriff_datei, name_ + ".schaden"))
	t.rueckstoss = Werte.zahl_oder(angriff_datei, name_ + ".rueckstoss", 0.0)
	t.wirft_um = Werte.gibt_es(angriff_datei, name_ + ".wirft_um") and Werte.ja(angriff_datei, name_ + ".wirft_um")
	return t


func bei_erfolg(_name: String) -> void:
	pass


## Für den Testspieler: Jetzt wäre Ausweichen richtig
func soll_ausweichen() -> bool:
	return not angriff.is_empty() and ansage_rest < 0.16


## Bis zu diesem Abstand trifft der laufende Angriff
func gefahr() -> float:
	return (reichweite(angriff) if Werte.gibt_es(angriff_datei, angriff + ".reichweite") else 1.6) + 0.3


## Filmriss: Die meisten lassen ab, Bosse und die Gegner der großen Prügelei erholen sich und warten.
func nutze_filmriss(anteil: float, bis: float, wartet: float) -> void:
	_abbrechen()
	if gibt_auf and not ist_boss:
		beruhige_dich()
		return
	leben = maxf(leben, minf(leben + leben_max * anteil, bis))
	pause = maxf(pause, wartet)


func _abbrechen() -> void:
	if angriff.is_empty():
		return
	angriff = ""
	ansage_rest = 0.0
	if not ist_boss:
		_leitung().ansage_endet(self)
	pause = maxf(pause, 0.6)


func _bei_fall(_t: Treffer) -> void:
	wuetend = false
	_leitung().laesst_ab(self)
