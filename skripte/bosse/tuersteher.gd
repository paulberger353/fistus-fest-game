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
var _hin_rest := 0.0
var _hin := Vector3.ZERO
var _weg := Vector3.ZERO
var _weg_rest := 0.0


func _aufbauen(modell: String, farbe: Color, groesse_: float) -> void:
	figur = Figur.spielfigur(modell, farbe, name_text)
	figur.scale = Vector3.ONE * groesse_
	figur.grundhaltung = "arme_verschraenkt"
	add_child(figur)
	leben_max = Werte.zahl(DATEI, "tuersteher.leben")
	leben = leben_max


func nimm_treffer(t: Treffer) -> bool:
	if not kampf_laeuft:
		if t.taeter != Spiel.fistus or not t.angriff in ["leicht", "schwer", "kopfnuss", "tritt", "messer", "flasche", "splitter", "dose", "becher", "wurf"] and not Waffen.ist(t.angriff):
			return false
		Spiel.zone.beginne_kampf()
		# Erst der Gast, der sich gerade in den Weg stellt
		if not kampf_laeuft:
			return false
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
		figur.halte("streiten")
		return
	if not kampf_laeuft:
		_weg_rest -= delta
		var ort := posten + _weg if _weg_rest > 0.0 else posten
		if posten != Vector3.INF and not laufe_zu(ort, 3.0 if Kaempfer.weit(global_position, ort) > 1.5 else 1.4):
			return
		_mustert -= delta
		if _mustert > 0.0:
			schaue_zu(Spiel.fistus.global_position, delta)
			return
		_hin_rest -= delta
		if _hin_rest > 0.0:
			schaue_zu(_hin, delta)
			return
		schaue_zu(schaut if schaut != Vector3.INF else Spiel.fistus.global_position, delta * 0.4)
		return
	super(delta)


## Irgendwo ist etwas los, er verrenkt sich danach
func schau_hin(ort: Vector3, dauer: float) -> void:
	_hin = ort
	_hin_rest = dauer


## Ein Schritt weg vom Posten, danach geht er von selbst zurück
func tritt_weg(weg: Vector3, dauer: float) -> void:
	_weg = weg
	_weg_rest = dauer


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
