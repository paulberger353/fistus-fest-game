class_name Fassfreund
extends Gast
## Drei davon feuern den am Bierfass an: Sie hüpfen, reißen die Arme hoch, tanzen und trinken mit. Fällt er vom Tisch, lachen sie ihn aus.

const FEIERT: Array[String] = ["huepfen", "jubeln", "faeuste_hoch", "tanzen_1"]
const WER: Array[String] = ["gast_08", "gast_13", "gast_19"]
const LACHT := 4.0

var _tut_gerade := "jubeln"
var _wie_lange := 0.0
var _lacht := 0.0


static func neuer(nummer: int) -> Fassfreund:
	var g := Fassfreund.new()
	g.art = "schlaeger"
	g.kennung = "fassfreund_%d" % (nummer + 1)
	g.leben = Werte.zahl("figuren", "schlaeger.leben")
	g.leben_max = g.leben
	g.nimm_modell(WER[nummer])
	g.steht_fest = true
	g.sache = Sache.neu(["becher", "flasche_braun", "dose"][nummer])
	g._wie_lange = nummer * 0.7
	return g


## Der Kumpel ist vom Tisch gefallen
func lache() -> void:
	_lacht = LACHT


func _verhalten(delta: float) -> void:
	if wuetend or tut != Tut.ALLTAG or starrt > 0.0 or abgelenkt > 0.0 or huepft > 0.0 or gesteuert or platz.is_empty() or abstand_zu(platz.ort) > 0.6:
		super(delta)
		return
	stehe()
	schaue_zu(platz.blick, delta)
	_wie_lange -= delta
	if _lacht > 0.0:
		_lacht -= delta
		_wie_lange = 0.0
		figur.halte("auslachen")
		return
	if _wie_lange <= 0.0:
		_wie_lange = Spiel.zufall.randf_range(1.6, 3.4)
		if _tut_gerade != "trinken" and sache and sache.voll() and Spiel.zufall.randf() < 0.4:
			_tut_gerade = "trinken"
			figur.spiele("trinken", 1.6, "arme")
		else:
			_tut_gerade = FEIERT[Spiel.zufall.randi() % FEIERT.size()]
	if _tut_gerade != "trinken":
		figur.halte(_tut_gerade)
