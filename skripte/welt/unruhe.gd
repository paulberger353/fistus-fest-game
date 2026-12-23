class_name Unruhe
extends Node
## Aufsicht je Zone: verteilt, was brennen kann, lenkt bei Krach die Gäste ab und ruft im Club die Security zum Löschen.

const CLUB := 2

var zone: Zone

var _takt := 0.0


static func neu(zone_: Zone) -> Unruhe:
	var u := Unruhe.new()
	u.zone = zone_
	return u


func _ready() -> void:
	Brandstellen.verteile(zone)
	# Erst nach diesem Schritt, sonst hätte Fistus beim Zertreten nie einen Zeugen
	Ereignisse.zerstoert.connect(_bei_zerstoert, CONNECT_DEFERRED)


func _bei_zerstoert(_kennung: String, ort: Vector3) -> void:
	Ablenkung.melde(ort, Werte.zahl("welt", "ablenken.zerstoert"), Werte.zahl("welt", "ablenken.zerstoert_dauer"))


func _physics_process(delta: float) -> void:
	_takt -= delta
	if _takt > 0.0:
		return
	_takt = 0.25
	_weise_hin()
	_schlaegerei()
	for b: Brennbar in get_tree().get_nodes_in_group("brennbar"):
		if b.lage != Brennbar.Lage.BRENNT:
			continue
		Ablenkung.melde(b.feuer.global_position, Werte.zahl("welt", "ablenken.feuer"), 0.5)
		get_tree().call_group("figuren", "erschrickt_vor_feuer", b.feuer.global_position)
		if zone.nummer == CLUB and b.zeit >= Werte.zahl("welt", "feuer.security_nach") and not b.gerufen:
			b.gerufen = true
			_rufe_loescher(b)


## Hinweise der Krawatte auf Müll und auf den ersten, der am Boden liegt
func _weise_hin() -> void:
	var f := Spiel.fistus
	if f == null or Spiel.szene:
		return
	if zone.krawatte.darf("muelleimer"):
		for z: Zerstoerbar in get_tree().get_nodes_in_group("zerstoerbar"):
			if z is Muelleimer and not z.kaputt and zone.fistus_nah(z.global_position, 3.0):
				zone.krawatte.hinweis("muelleimer")
				break
	if zone.krawatte.darf("liegt"):
		for k: Kaempfer in get_tree().get_nodes_in_group("figuren"):
			if k.liegt and not k.hinweis_halten().is_empty():
				zone.krawatte.hinweis("liegt")
				break


## Prügeln sich Gäste untereinander, schauen die anderen zu
func _schlaegerei() -> void:
	var ort := zone.ort_der_schlaegerei()
	if ort.is_finite():
		Ablenkung.melde(ort, Werte.zahl("welt", "ablenken.schlaegerei"), 0.5)


func _rufe_loescher(b: Brennbar) -> void:
	var da := get_tree().get_nodes_in_group("loescher").filter(func(l: Loescher) -> bool: return not l.liegt and l.brand != null)
	if not da.is_empty():
		return
	for i in int(Werte.zahl("welt", "feuer.security_leute")):
		var l := Loescher.new()
		l.brand = b
		l.platz_nr = i
		l.position = zone.ausgang + Vector3(i * 0.9, 0, 0)
		zone.add_child(l)
