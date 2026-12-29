class_name Faellt
extends StaticBody3D
## Etwas Schweres, das locker hängt oder steht: Ein Tritt, und es kracht herunter. Wer darunter steht, fällt um.
## Der Auslöser kann ein anderes Teil sein, etwa die Winde zum hängenden Kopf.

signal gefallen

const DAUER := 0.5

var kennung := ""
var groesse := Vector3.ONE
## Dort schlägt es auf
var unten := Vector3.ZERO
var schaden := 0.0
var umkreis := 1.5
var klang := "kopf_kracht"
var kaputt := false
var heil: Node3D
var truemmer: Node3D


static func neu(kennung_: String, groesse_: Vector3, heil_: Node3D, truemmer_: Node3D, unten_: Vector3) -> Faellt:
	var f := Faellt.new()
	f.kennung = kennung_
	f.groesse = groesse_
	f.heil = heil_
	f.truemmer = truemmer_
	f.unten = unten_
	return f


func _ready() -> void:
	collision_layer = Kaempfer.EBENE_WELT
	collision_mask = 0
	var form := CollisionShape3D.new()
	var kasten := BoxShape3D.new()
	kasten.size = groesse
	form.shape = kasten
	form.position.y = groesse.y / 2.0
	add_child(form)
	add_child(heil)
	truemmer.visible = false
	truemmer.top_level = true
	add_child(truemmer)
	truemmer.global_position = unten
	if Spiel.zone and Spiel.zone.hat_kennung_zerstoert(kennung):
		_liegt_unten()


func mitte() -> Vector3:
	return global_position + Vector3.UP * groesse.y / 2.0


func nimm_treffer(_t: Treffer) -> bool:
	if kaputt:
		return false
	Ton.spiele("tritt", global_position)
	loese()
	return true


func loese() -> void:
	if kaputt:
		return
	kaputt = true
	collision_layer = 0
	Ereignisse.zerstoert.emit(kennung, unten)
	Ereignisse.schandtat.emit("zerstoeren", unten, null)
	var t := create_tween()
	t.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	t.tween_property(heil, "global_position", unten, DAUER)
	t.parallel().tween_property(heil, "rotation", heil.rotation + Vector3(0.35, 0.5, 0.2), DAUER)
	t.tween_callback(_schlage_auf)


func _schlage_auf() -> void:
	_liegt_unten()
	Ton.spiele(klang, unten, "einrichtung")
	Ereignisse.wucht.emit(Werte.zahl("kampf", "wucht.stopp_schwer"), Werte.zahl("kampf", "wucht.wackeln_ko"))
	var f := Spiel.fistus
	if schaden > 0.0:
		for k: Kaempfer in get_tree().get_nodes_in_group("figuren"):
			if k.liegt or k.fliegt or Kaempfer.weit(k.global_position, unten) > umkreis or absf(k.global_position.y - unten.y) > 1.5:
				continue
			k.nimm_treffer(_treffer(k, f))
		if f and Kaempfer.weit(f.global_position, unten) <= umkreis and absf(f.global_position.y - unten.y) < 1.5:
			f.nimm_treffer(_treffer(f, null))
	gefallen.emit()


func _treffer(wen: Node3D, taeter: Node3D) -> Treffer:
	var t := Treffer.neu(taeter, "gepackten_werfen", schaden)
	var weg := wen.global_position - unten
	weg.y = 0
	t.richtung = weg.normalized() if weg.length() > 0.05 else Vector3.RIGHT
	t.rueckstoss = 2.0
	t.taumeln = 1.0
	t.schwer = true
	t.wirft_um = true
	return t


func _liegt_unten() -> void:
	kaputt = true
	collision_layer = 0
	heil.visible = false
	truemmer.visible = true


## Löst etwas anderes aus, wenn man dagegentritt
class Trittziel extends StaticBody3D:
	signal getreten
	var groesse := Vector3.ONE
	var tritte := 1
	var klang := "tritt"
	var art := ["tritt", "schwer", "kopfnuss", "raserei", "gepackten_werfen"]
	var fertig := false
	var _zahl := 0

	func _ready() -> void:
		collision_layer = Kaempfer.EBENE_WELT
		collision_mask = 0
		var form := CollisionShape3D.new()
		var kasten := BoxShape3D.new()
		kasten.size = groesse
		form.shape = kasten
		form.position.y = groesse.y / 2.0
		add_child(form)

	func mitte() -> Vector3:
		return global_position + Vector3.UP * groesse.y / 2.0

	func nimm_treffer(t: Treffer) -> bool:
		if fertig or not (t.angriff in art or Waffen.ist(t.angriff) and "schwer" in art):
			return false
		_zahl += 1
		Ton.spiele(klang, global_position)
		Ereignisse.wucht.emit(Werte.zahl("kampf", "wucht.stopp_leicht"), Werte.zahl("kampf", "wucht.wackeln_schwer"))
		if _zahl >= tritte:
			fertig = true
			getreten.emit()
		return true
