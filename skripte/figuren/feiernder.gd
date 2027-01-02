class_name Feiernder
extends Gast
## Wer im freien Spiel mitfeiert, obwohl er sonst Gegner war oder eine Aufgabe hatte: Kai, Jannik, Albrecht, Udo, Holger, Harry
## und der Mann im Bananenkostüm. Redet, tanzt, trinkt, lässt sich beklauen und schlagen, geht aber nie nach Hause.
## Wer im Spiel schon einmal am Boden lag, trägt Verband.

## Kennung -> Name, Modell, Stimme, Größe gegenüber 1,8 m, Haltung, was er in der Hand hat, Abschnitt der Sprüche
const WER := {
	"kante": ["Jannik", "kante", "kante", 1.139, "tanzen_1", "becher"],
	"strich": ["Kai", "kai", "strich", 0.889, "tanzen_1", "flasche_gruen"],
	"broesel": ["Albrecht", "albrecht", "broesel", 1.17, "tanzen_1", "flasche_braun"],
	"ingo": ["Udo", "udo", "ingo", 1.0, "tanzen_1", "becher"],
	"holger": ["Holger", "holger", "holger", 1.0, "tanzen_1", "becher"],
	"winge": ["Winge", "winge", "winge", 1.0, "tanzen_1", ""],
	"raucher": ["Harry", "raucher", "raucher", 1.01, "sitzen_reden", "joint"],
	"banane": ["Der Bananenmann", "banane", "mann_hell", 1.0, "sitzen_reden", "flasche_braun"]}
## Diese vier lassen sich nicht alles gefallen
const BOSSE := ["kante", "strich", "broesel", "ingo"]

## Ab dem dritten Mal reicht es ihm
signal hat_genug(wer: Feiernder)

## So oft hat Fistus ihn schon geärgert
var geaergert := 0
## So lange lässt er sich nach dem Anstoßen nichts mehr anmerken
var gnade := 0.0
var _heim := {}
var _letzter_aerger := 0.0


static func neuer(wer: String) -> Feiernder:
	var g := Feiernder.new()
	var w: Array = WER[wer]
	g.art = "meckerer"
	g.kennung = wer
	g.name_text = w[0]
	g.modell = w[1]
	g.stimme = w[2]
	g.groesse = w[3]
	g.haltung = w[4]
	g.leben = Werte.zahl("figuren", "meckerer.leben") * (3.0 if wer in BOSSE else 1.5)
	g.leben_max = g.leben
	g.nur_ko = true
	g.steht_fest = true
	g.kaempft = false
	g.sache_seite = "Left"
	g.redet = "feiert." + wer
	g.sprueche = "feiert.%s_sauer" % wer
	g.redet_von = 9.0
	g.redet_bis = 17.0
	g.hoerweite = 7.0
	if not w[5].is_empty():
		g.sache = Sache.neu(w[5])
	return g


func ist_boss_gast() -> bool:
	return kennung in BOSSE


func _ready() -> void:
	super()
	_heim = platz
	figur.grundhaltung = haltung
	if Spiel.zone.war_schon_dran(kennung):
		verbinde()


func verbinde() -> void:
	if not has_meta("verband") and figur:
		set_meta("verband", true)
		Aussehen.haenge_an_kopf(figur, "verband")


func _physics_process(delta: float) -> void:
	gnade -= delta
	_letzter_aerger += delta
	# Nach einer Weile ist er wieder gut
	if geaergert > 0 and _letzter_aerger > Werte.zahl("bosse", "gast.vergisst"):
		geaergert = 0
	super(delta)
	if tut in [Tut.GEHT, Tut.FLIEHT, Tut.PETZT, Tut.FOLGT]:
		tut = Tut.ALLTAG


func _aufgestanden() -> void:
	super()
	leben = leben_max
	tut = Tut.ALLTAG
	verbinde()
	if platz.is_empty():
		platz = _heim
	figur.grundhaltung = haltung
	sagt(Texte.zufall("feiert.steht_auf"))


func flieh() -> void:
	pass


func _aergere_dich() -> void:
	if not ist_boss_gast() or gnade > 0.0:
		return
	geaergert += 1
	_letzter_aerger = 0.0
	if geaergert >= int(Werte.zahl("bosse", "gast.reicht")):
		hat_genug.emit(self)


func beleidigt() -> void:
	super()
	_aergere_dich()


func _bei_treffer(t: Treffer) -> void:
	super(t)
	if t.taeter == Spiel.fistus:
		_aergere_dich()


func sieht_tat(_wo: Node3D, _weite: float) -> bool:
	return false
