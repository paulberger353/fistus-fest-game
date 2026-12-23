class_name Holztor
extends Zerstoerbar
## Morsches Tor vom Hinterhof zum Vorplatz. Vor dem Pflicht-Bier wackelt es nur.


static func neues() -> Holztor:
	var h := Holztor.new()
	h.kennung = "holztor"
	h.groesse = Vector3(0.16, 2.4, 1.9)
	h.tritte = int(Werte.zahl("welt", "tritte.tisch"))
	h.klang = "holztor_bricht"
	h.kippt = 88.0
	for i in 5:
		h.mit(Bau.klotz(Vector3(0, 0, -0.76 + i * 0.38), Vector3(0.08, 2.3 + (i % 2) * 0.1, 0.34), Color("#7a5a3a").darkened((i % 3) * 0.08)))
	h.mit(Bau.klotz(Vector3(0.06, 1.7, 0), Vector3(0.06, 0.14, 1.8), Color("#5a4028")))
	return h


func nimm_treffer(t: Treffer) -> bool:
	if not Spiel.stand.dauerhaft.pflichtbier:
		Ton.spiele("holztor_wackelt", global_position, "einrichtung")
		return false
	return super(t)
