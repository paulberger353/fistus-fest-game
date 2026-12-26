class_name Till
extends Gast
## Till, der Socken-Gründer auf dem Podest im VIP-Raum. Er redet ohne Pause und merkt nichts: keinen Diebstahl, keine Schläge.
## Auch am Boden redet er weiter, nur tot ist er still. Er wehrt sich nie.

## Vor dem Sofa, von hier setzt er sich wieder hin
var davor := Vector3.ZERO
var sitz := Vector3.ZERO
var sitzt := true
var _aua := 0.0
var _bodensatz := false


static func neuer(sitz_: Vector3, davor_: Vector3) -> Till:
	var t := Till.new()
	t.art = "meckerer"
	t.kennung = "bjoern"
	t.name_text = "Till"
	t.leben = Werte.zahl("figuren", "bjoern.leben")
	t.leben_max = t.leben
	t.stimme = "mann_hell"
	t.kaempft = false
	t.steht_fest = true
	t.haltung = "sitzen_wichtig"
	t.redet = "bjoern.redet"
	t.sprueche = "bjoern.redet"
	t.redet_von = 0.8
	t.redet_bis = 1.6
	t.hoerweite = 9.0
	t.sitz = sitz_
	t.davor = davor_
	t.position = sitz_
	t.rotation.y = -PI / 2.0
	t.nimm_platzhalter()
	return t


func _ready() -> void:
	super()
	figur.grundhaltung = haltung
	_redepause = 1.0


func _process(delta: float) -> void:
	super(delta)
	_aua -= delta
	if not liegt:
		_bodensatz = false
	elif not tot and not fliegt:
		_rede(delta)


## Der nächste Satz kommt, sobald der vorige zu Ende ist
func _rede(delta: float) -> void:
	if tot or Spiel.fistus == null:
		return
	_redepause -= delta
	if _redepause > 0.0 or abstand(Spiel.fistus) > hoerweite or not freie_bahn(Spiel.fistus):
		return
	var text := Texte.zufall(redet)
	if liegt and not _bodensatz:
		_bodensatz = true
		text = Texte.zufall("bjoern.boden")
	_redepause = Spiel.zufall.randf_range(redet_von, redet_bis) + maxf(1.6 + 0.045 * text.length(), Ton.satzdauer(self, text))
	sagt(text)


func _verhalten(delta: float) -> void:
	_rede(delta)
	if sitzt:
		stehe()
		return
	if laufe_zu(davor, Werte.zahl("figuren", "tempo.gehen")) or abstand_zu(davor) < 0.5:
		_setz_dich()


func _setz_dich() -> void:
	sitzt = true
	stehe()
	figur.grundhaltung = haltung
	velocity = Vector3.ZERO
	global_position = sitz
	rotation.y = -PI / 2.0


## Im Sitzen steckt er halb im Sofa, die Physik schöbe ihn sonst hinaus
func _bewege(delta: float) -> void:
	if not sitzt:
		super(delta)
	elif figur:
		figur.laufe(0.0)


func bleibt_stehen() -> bool:
	return sitzt


func werde_gepackt() -> void:
	_steh_auf()
	super()


func _steh_auf() -> void:
	if not sitzt:
		return
	sitzt = false
	figur.grundhaltung = "stehen"


func schleudere(richtung: Vector3, weite: float) -> void:
	_steh_auf()
	super(richtung, weite)


func falle(t: Treffer) -> void:
	_steh_auf()
	super(t)


func _bei_treffer(_t: Treffer) -> void:
	if liegt or leben <= 0.0 or _aua > 0.0:
		return
	_aua = 3.0
	sagt(Texte.zufall("bjoern.getroffen"))
	_redepause = 3.0


func _aufgestanden() -> void:
	collision_layer = Kaempfer.EBENE_FIGUREN
	leben = leben_max
	tut = Tut.ALLTAG


## Er redet auch am Boden, da ist zum Stöhnen keine Zeit
func _stoehne(_delta: float) -> void:
	pass


# --- Er merkt nichts --------------------------------------------------------

func _reagiere(_spricht := true, _heult := false) -> void:
	pass


func beklaut(_was: String) -> void:
	pass


func angepinkelt() -> void:
	pass


func entsetzt() -> void:
	pass


func flieh() -> void:
	pass


func petze() -> void:
	pass


func werde_wuetend() -> void:
	pass


func huepfe(_dauer: float) -> void:
	pass


func erschrickt_vor_feuer(_ort: Vector3) -> void:
	pass


func hoert_ruelpser(_ort: Vector3) -> void:
	pass


func lenke_ab(_ort: Vector3, _umkreis: float, _dauer: float) -> void:
	pass


func wehrt_sich() -> bool:
	return false
