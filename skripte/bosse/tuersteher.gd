class_name Tuersteher
extends Boss
## Kante und Strich teilen sich ein Leben. Beide Klassen unterscheiden sich nur im Muster.

var partner: Tuersteher
var streit_zeit := 0.0
## Solange kein Kampf läuft, schickt die Zone beide hierhin
var posten := Vector3.INF
var schaut := Vector3.INF
## So lange sehen sie Fistus noch streng an
var _mustert := 0.0


func _aufbauen(modell: String, farbe: Color, groesse_: float) -> void:
	figur = Figur.spielfigur(modell, farbe, name_text)
	figur.scale = Vector3.ONE * groesse_
	figur.grundhaltung = "arme_verschraenkt"
	add_child(figur)
	leben_max = Werte.zahl(DATEI, "tuersteher.leben")
	leben = leben_max


func nimm_treffer(t: Treffer) -> bool:
	if not kampf_laeuft:
		if t.taeter != Spiel.fistus or not t.angriff in ["leicht", "schwer", "kopfnuss", "tritt", "messer", "flasche", "splitter", "dose", "becher", "wurf"]:
			return false
		Spiel.zone.beginne_kampf()
	leben = partner.leben
	var zaehlt := super(t)
	partner.leben = leben
	return zaehlt


func _schadensfaktor(t: Treffer) -> float:
	return super(t) if t.taeter != partner else 1.0


func ist_offen() -> bool:
	return streit_zeit > 0.0 or super()


func streite(dauer: float) -> void:
	_abbrechen()
	streit_zeit = dauer
	oeffne(dauer, Werte.zahl(DATEI, "tuersteher.trick_faktor"))


func _verhalten(delta: float) -> void:
	streit_zeit = maxf(streit_zeit - delta, 0.0)
	if streit_zeit > 0.0:
		stehe()
		schaue_zu(partner.global_position, delta)
		figur.halte("schieben" if fmod(streit_zeit, 1.6) > 0.8 else "rufen")
		return
	if not kampf_laeuft:
		if posten != Vector3.INF and not laufe_zu(posten, 3.0):
			return
		_mustert -= delta
		if _mustert > 0.0:
			schaue_zu(Spiel.fistus.global_position, delta)
			return
		schaue_zu(schaut if schaut != Vector3.INF else Spiel.fistus.global_position, delta * 0.4)
		return
	super(delta)


func mustere(dauer: float) -> void:
	_mustert = dauer


func beruhige_dich() -> void:
	pass


func beleidigt() -> void:
	Spiel.zone.tuersteher_beleidigt()


func angepinkelt() -> void:
	beleidigt()


func beklaut(_was: String) -> void:
	sagt(Texte.zufall("tuersteher.schandtat"))


## Nur einer von beiden meldet den Sieg.
func _bei_fall(t: Treffer) -> void:
	wuetend = false
	kampf_laeuft = false
	if partner.liegt:
		return
	partner.leben = 0.0
	partner.falle(t)
	Ereignisse.schandtat.emit("boss", global_position, self)
	Ereignisse.boss_endet.emit(self)
	besiegt.emit()


## Kampf nur mit der gemeinsamen Leiste von Kante
func beginne_kampf() -> void:
	if kampf_laeuft or liegt:
		return
	kampf_laeuft = true
	figur.grundhaltung = "stehen"
	wuetend = true
	pause = 1.0
