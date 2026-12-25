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


func _ready() -> void:
	super()
	add_to_group("benutzbar")


func hinweis(_fistus: Node3D) -> String:
	return "" if kaputt else Texte.text("wort.eintreten" if Spiel.stand.dauerhaft.pflichtbier else "wort.tor_zu")


## Auch die Benutzen-Taste tritt zu, solange er davorsteht.
func benutze(f: Node3D) -> void:
	if f.ist_frei():
		f.angriffe.schlage("tritt")


## Die ganze Breite des Tors zählt, nicht nur seine Mitte.
func griffpunkt() -> Vector3:
	var f := Spiel.fistus
	if f == null:
		return global_position + Vector3.UP * 1.3
	var weg := f.blick()
	var t := (global_position.x - f.augen().x) / weg.x if absf(weg.x) > 0.01 else 0.0
	var ort := f.augen() + weg * clampf(t, 0.0, 3.0)
	return Vector3(global_position.x, clampf(ort.y, 0.3, 2.3), clampf(ort.z, global_position.z - 0.9, global_position.z + 0.9))


func nimm_treffer(t: Treffer) -> bool:
	if not Spiel.stand.dauerhaft.pflichtbier:
		Ton.spiele("holztor_wackelt", global_position, "einrichtung")
		if t.taeter == Spiel.fistus and Spiel.zone.anzeige:
			Spiel.zone.anzeige.hilfen.rueckmeldung.gesperrt(Texte.text("wort.tor_zu"))
		return false
	return super(t)
