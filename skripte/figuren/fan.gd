class_name Fan
extends Gast
## Gast, der von Fistus gehört hat und ihm sein Getränk schenkt (L-HUMOR-08). Nehmen ist hier kein Diebstahl.
## Danach ist er ein Gast wie jeder andere.

## Gerücht und Stimme, zusammen der Abschnitt seines Satzes
var kennung_ruf := ""
var stimme_ruf := ""
var _gesagt := false


static func neuer(ruf_: String, stimme_: String, art_: String, modell_: String, geschenk: String) -> Fan:
	var g := Fan.new()
	g.kennung_ruf = ruf_
	g.stimme_ruf = stimme_
	g.art = art_
	g.sache_seite = "Left"
	g.leben = Werte.zahl("figuren", art_ + ".leben")
	g.leben_max = g.leben
	g.nimm_modell(modell_)
	g.ton_farbe = HEMDEN[hash(modell_) % HEMDEN.size()]
	if IMMER.has(modell_):
		g.kleider.append(IMMER[modell_])
	g.steht_fest = true
	g.sache = Sache.neu(geschenk)
	g.set_meta("ruf", true)
	return g


func _verhalten(delta: float) -> void:
	if not _gesagt and verschenkt() and Spiel.fistus and abstand(Spiel.fistus) < Werte.zahl("zonen", "ruf.tuscheln_ab") and Spiel.zone.ruf.ist_ruhig() and not Ton.redet(Spiel.fistus):
		_sprich()
	super(delta)


func _sprich() -> void:
	_gesagt = true
	starrt = maxf(starrt, 6.0)
	if not Spiel.zone.ruf.schon(kennung_ruf + "." + stimme_ruf):
		Spiel.zone.ruf.tuschle(self, kennung_ruf, stimme_ruf)
	figur.spiele("zuprosten", 0.0, "oben")


func verschenkt() -> bool:
	return sache != null and not (liegt or fliegt or gepackt or wuetend) and tut == Tut.ALLTAG


func hinweis(f: Node3D) -> String:
	return Texte.text("wort.nehmen") if verschenkt() else super(f)


func benutze(f: Node3D) -> void:
	if not verschenkt():
		super(f)
		return
	f.haende.greife(Werte.zahl("welt", "klauen.reissen"), func() -> void:
		if not verschenkt():
			return
		var s := sache
		sache = null
		f.haende.nimm(s)
		Spiel.zone.ruf.hake_ab("geschenk." + kennung_ruf)
		if not _gesagt:
			_sprich(), "zuprosten")
