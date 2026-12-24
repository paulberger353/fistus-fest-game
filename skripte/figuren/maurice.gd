class_name Maurice
extends Gast
## Osterei: schlurft ab einem gewissen Pegel mit unmöglichem Gang durch den Club und schaut komisch.
## Wer ihn haut, bekommt Punkte, und die Musik wird kurz lauter. Für den Fortschritt ist er egal.

## Runde um die Tanzfläche
const WEG: Array[Vector3] = [Vector3(5.2, 0, 4.6), Vector3(0.5, 0, 4.4), Vector3(-5.4, 0, 4.6), Vector3(-6.8, 0, 0.0), Vector3(-6.6, 0, -6.5), Vector3(-1.0, 0, -5.0), Vector3(4.5, 0, -2.0)]
## So weit neben der Bildmitte zählt noch als angeschaut, in Grad
const ANGESCHAUT := 9.0
const NAME_WEIT := 14.0

var _nummer := 0
var _gafft := 0.0
var _getroffen := false


static func neuer() -> Maurice:
	var m := Maurice.new()
	m.art = "meckerer"
	m.kennung = "maurice"
	m.name_text = "Maurice"
	m.leben = Werte.zahl("zonen", "ostereier.maurice_leben")
	m.leben_max = m.leben
	m.stimme = "mann_hell"
	m.kaempft = false
	m.steht_fest = true
	m.position = WEG[0]
	m.nimm_platzhalter()
	return m


func _ready() -> void:
	super()
	figur.grundhaltung = "stehen"
	figur.skelett.add_child(Watschelgang.neu(self))
	figur.schild.visible = false
	# Bei ihm entscheidet nur angeschaut()
	figur.schild.remove_from_group("namen")


func _verhalten(delta: float) -> void:
	figur.schild.visible = angeschaut()
	if wuetend or tut != Tut.ALLTAG:
		super(delta)
		return
	_gafft -= delta
	if _gafft > 0.0 and Spiel.fistus:
		stehe()
		schaue_zu(Spiel.fistus.global_position, delta)
		return
	if laufe_zu(WEG[_nummer], Werte.zahl("zonen", "ostereier.maurice_tempo")) or abstand_zu(WEG[_nummer]) < 0.5:
		_nummer = (_nummer + 1) % WEG.size()
		if Spiel.fistus and abstand(Spiel.fistus) < 9.0:
			_gafft = 2.5


## Sein Name erscheint erst, wenn Fistus ihn ansieht
func angeschaut() -> bool:
	var f := Spiel.fistus
	if f == null or abstand(f) > NAME_WEIT:
		return false
	var hin := mitte() - f.augen()
	return rad_to_deg(hin.angle_to(-f.kamera.global_basis.z)) < maxf(ANGESCHAUT, rad_to_deg(atan2(0.7, hin.length()))) and freie_bahn(f)


func _bei_treffer(t: Treffer) -> void:
	super(t)
	if t.taeter == Spiel.fistus and not _getroffen:
		_getroffen = true
		_feiere("maurice")


func _bei_fall(t: Treffer) -> void:
	super(t)
	if t.taeter == Spiel.fistus:
		_feiere("maurice_liegt")


func _feiere(tat: String) -> void:
	Ereignisse.schandtat.emit(tat, global_position, self)
	Ton.mach_lauter(Werte.zahl("zonen", "ostereier.maurice_lauter"))
	if tat == "maurice_liegt":
		Konfetti.platze(mitte(), [Color("#5f7a3a"), Color("#8a6a42"), Color("#ffd24a")])
