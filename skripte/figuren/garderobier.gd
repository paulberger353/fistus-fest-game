class_name Garderobier
extends Gast
## Sitzt seit Donnerstag im Kühlraum fest. Wer ihn befreit, bekommt Schnaps und ein Kleidungsstück aus der Garderobe.
## Danach klemmt er sich wieder ein, diesmal freiwillig.

## Wo er klemmt und wohin er kurz herauskommt
var klemmt_bei := Vector3.ZERO
var frei_bei := Vector3.ZERO

var _uhr := -1.0
var _ruft := 4.0


static func neuer(klemmt: Vector3, frei: Vector3) -> Garderobier:
	var g := Garderobier.new()
	g.art = "meckerer"
	g.kennung = "garderobier"
	g.stimme = "mann_hell"
	g.modell = "gast_12"
	g.kaempft = false
	g.nur_ko = true
	g.steht_fest = true
	g.bleibt_liegen = true
	g.klemmt_bei = klemmt
	g.frei_bei = frei
	return g


func befreit() -> bool:
	return Spiel.stand.merker.get("garderobier", false)


func hinweis(f: Node3D) -> String:
	if liegt or befreit() or _uhr >= 0.0:
		return super(f)
	return Texte.text("wort.befreien")


func benutze(f: Node3D) -> void:
	if liegt or befreit() or _uhr >= 0.0:
		super(f)
		return
	f.haende.greife(0.8, func() -> void:
		if befreit():
			return
		Spiel.stand.merker["garderobier"] = true
		_uhr = 0.0
		Ton.spiele("holztor_wackelt", global_position)
		sagt(Texte.text("garderobier.dank"))
		var teil := Filmriss.waehle_fundstueck()
		Filmriss.ziehe_an(teil)
		Aussehen.wende_an(f.figur, -1, Spiel.stand.kleidung, true)
		Ton.spiele("stoff_reisst", f.global_position)
		Ereignisse.einblendung.emit(Texte.text("garderobier.schlagzeile"))
		f.haende.nimm(Sache.neu("schnaps")))


func _alltag(delta: float) -> void:
	stehe()
	if _uhr < 0.0:
		position = position.move_toward(klemmt_bei, delta)
		_ruft -= delta
		if not befreit() and _ruft <= 0.0 and Spiel.zone and Spiel.zone.fistus_nah(global_position, 7.0):
			_ruft = Spiel.zufall.randf_range(9.0, 15.0)
			sagt(Texte.zufall("garderobier.ruft"))
			figur.spiele("rufen", 1.6)
		return
	# Zwei Schritte heraus, kurz strecken, dann holt er noch schnell seine Jacke
	var vorher := _uhr
	_uhr += delta
	var ziel_ := frei_bei if _uhr < 5.0 else klemmt_bei
	if position.distance_to(ziel_) > 0.05:
		position = position.move_toward(ziel_, delta * 0.9)
		var weg := ziel_ - position
		if weg.length() > 0.05:
			rotation.y = lerp_angle(rotation.y, atan2(-weg.x, -weg.z), delta * 8.0)
		figur.laufe(0.9)
	if vorher < 8.0 and _uhr >= 8.0:
		Ton.spiele("holztor_wackelt", global_position)
		sagt(Texte.text("garderobier.wieder"))
		_uhr = -1.0
