class_name Konstantin
extends Gast
## Prahlt am Stehtisch. Beim ersten Treffer lässt er alles fallen und rennt heulend in den Raucherhof.

var hof := Vector3.ZERO
var _heult := false
var _flieht := false


static func neuer() -> Konstantin:
	var k := Konstantin.new()
	k.kennung = "konstantin"
	k.name_text = "Leopold von Schnöselburg"
	k.leben = Werte.zahl("figuren", "konstantin.leben")
	k.leben_max = k.leben
	k.stimme = "mann_hell"
	k.ton_farbe = Color("#e89ab0")
	k.nimm_platzhalter()
	k.trage_eigenes()
	k.sache = Sache.neu("gin")
	k.steht_fest = true
	k.kaempft = false
	k.redet = "konstantin.prahlt"
	k.redet_von = 6.0
	k.redet_bis = 10.0
	k.hoerweite = Werte.zahl("figuren", "konstantin.prahlt")
	k.sprueche = "konstantin.gin"
	return k


func _bei_treffer(t: Treffer) -> void:
	if t.taeter == Spiel.fistus and not liegt and leben > 0.0:
		sagt(Texte.text("konstantin.anwalt"))
		if not _heult:
			_heult = true
			redet = ""
			lass_fallen(t.richtung)
			LoseSache.wirf_hin(Sache.neu("tuetchen"), global_position + Vector3.UP, Vector3(0.6, 2.0, 0.4), 0.6)
			Ton.stimme(self, "heulen")
			renne_in_den_hof()


func renne_in_den_hof() -> void:
	platz = {"ort": hof, "blick": hof + Vector3.BACK}
	_flieht = true


func _verhalten(delta: float) -> void:
	if _flieht:
		if laufe_zu(hof, Werte.zahl("figuren", "tempo.fliehen")):
			_flieht = false
		return
	super(delta)
