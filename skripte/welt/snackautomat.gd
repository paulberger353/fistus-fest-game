class_name Snackautomat
extends Zerstoerbar
## Nimmt kein Geld an, nur Tritte. Jeder Tritt bringt etwas: Pommes, Bier und zuletzt einen fremden Zahn.

const BEUTE := ["pommes", "dose"]

var zahn: Benutzbar


static func neuer(ort: Vector3) -> Snackautomat:
	var a := Snackautomat.new()
	a.kennung = "automat"
	a.groesse = Vector3(0.75, 1.9, 0.95)
	a.tritte = 3
	a.klang = "metall_kippt"
	a.position = ort
	return a


func _bei_tritt(anzahl: int) -> void:
	Ton.spiele("box_tritt", global_position)
	if anzahl <= BEUTE.size():
		LoseSache.wirf_hin(Sache.neu(BEUTE[anzahl - 1]), global_position + Vector3(0.7, 0.5, 0.0), Vector3(1.4, 1.2, 0.3 * (anzahl - 1)), 0.0)
		return
	Ton.spiele("zahn_faellt", global_position)
	zahn = Benutzbar.neu(Texte.text("wort.nehmen"), global_position + Vector3(1.5, 0.02, 0.5), func() -> void:
		Spiel.fistus.haende.greife(0.5, func() -> void:
			if is_instance_valid(zahn):
				zahn.queue_free()
				Spiel.fistus.sagt(Texte.text("automat.zahn"))))
	zahn.ragt = 0.1
	zahn.add_child(Einrichtung.hole("fremder_zahn", 2, func(k: Kulisse) -> void:
		k.quader(Vector3(0, 0.0, 0), Vector3(0.05, 0.045, 0.045), Color("#f2e6b8"), 0.012)
		k.quader(Vector3(0, 0.045, 0), Vector3(0.052, 0.012, 0.047), Color("#e0b040"), 0.004)
		for s: float in [-1.0, 1.0]:
			k.quader(Vector3(s * 0.014, -0.01, 0), Vector3(0.014, 0.02, 0.03), Color("#d8c08a"), 0.004)))
	get_parent().add_child(zahn)
