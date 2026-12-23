class_name Zerstoerbar
extends StaticBody3D
## Einrichtung, die nach genügend Tritten oder schweren Schlägen umkippt. Danach steht sie nicht mehr im Weg.

signal zerstoert

var kennung := ""
var tritte := 1
var art := "zerstoeren"
var klang := "tisch_kippt"
var kaputt := false
var groesse := Vector3.ONE
## Kipprichtung in Grad um die waagerechte Achse, 0 heißt nur absacken
var kippt := 90.0
## Reagiert auf 0,5 s Pinkelstrahl wie das Buffet
var anpinkelbar := false
var vorrat: Vorrat

var _treffer := 0
var _nass := 0.0
var _modell: Node3D


static func neu(kennung_: String, groesse_: Vector3, tritte_ := 1, klang_ := "tisch_kippt") -> Zerstoerbar:
	var z := Zerstoerbar.new()
	z.kennung = kennung_
	z.groesse = groesse_
	z.tritte = tritte_
	z.klang = klang_
	return z


func _ready() -> void:
	add_to_group("zerstoerbar")
	collision_layer = Kaempfer.EBENE_WELT
	collision_mask = 0
	var form := CollisionShape3D.new()
	var kasten := BoxShape3D.new()
	kasten.size = groesse
	form.shape = kasten
	form.position.y = groesse.y / 2.0
	add_child(form)
	if Spiel.zone and Spiel.zone.hat_kennung_zerstoert(kennung):
		_kippe(true)


## Aussehen anhängen, es kippt mit um
func mit(netz: Node3D) -> Zerstoerbar:
	if _modell == null:
		_modell = Node3D.new()
		add_child(_modell)
	_modell.add_child(netz)
	return self


func mitte() -> Vector3:
	return global_position + Vector3.UP * groesse.y / 2.0


func nimm_treffer(t: Treffer) -> bool:
	if kaputt or not t.angriff in ["tritt", "schwer", "kopfnuss", "raserei", "gepackten_werfen"]:
		return false
	_treffer += 1
	Ereignisse.wucht.emit(Werte.zahl("kampf", "wucht.stopp_leicht"), Werte.zahl("kampf", "wucht.wackeln_schwer"))
	Ton.spiele("tritt", global_position)
	_bei_tritt(_treffer)
	if _treffer >= tritte:
		zerstoere(t.taeter == Spiel.fistus)
	return true


func _bei_tritt(_anzahl: int) -> void:
	pass


## Sturmlauf und Rammen machen sofort Schluss
func zerstoere(durch_fistus: bool) -> void:
	if kaputt:
		return
	_kippe(false)
	Ton.spiele(klang, global_position, "einrichtung")
	Ereignisse.zerstoert.emit(kennung, global_position)
	if durch_fistus:
		Ereignisse.schandtat.emit(art, global_position, null)
		var z := Spiel.zone.zeuge()
		if z:
			z.beklaut("")
	zerstoert.emit()


func pinkel_an(delta: float) -> void:
	if not anpinkelbar or kaputt:
		return
	_nass += delta
	if _nass >= Werte.zahl("fistus", "drang.treffen"):
		zerstoere(true)


func _kippe(sofort: bool) -> void:
	kaputt = true
	collision_layer = 0
	if vorrat:
		vorrat.zerstoere()
	if _modell == null:
		return
	var weg := Vector3.BACK
	if Spiel.fistus and not sofort:
		weg = global_position - Spiel.fistus.global_position
		weg.y = 0
		weg = (global_basis.inverse() * weg).normalized()
	var achse := Vector3.UP.cross(weg).normalized()
	if achse.length() < 0.5:
		achse = Vector3.RIGHT
	var ziel := Quaternion(achse, deg_to_rad(kippt))
	if sofort:
		_modell.quaternion = ziel
	else:
		create_tween().set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT).tween_property(_modell, "quaternion", ziel, 0.5)
