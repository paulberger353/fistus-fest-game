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
var kippt := 90.0:
	set(wert):
		kippt = wert
		if _lag_schon:
			_lege_um()
## Reagiert auf 0,5 s Pinkelstrahl wie das Buffet
var anpinkelbar := false
## Wohin es immer fällt, INF heißt: von Fistus weg
var fallrichtung := Vector3.INF
## Kann es brennen, steht hier seine Brandstelle
var brand: Brennbar
var vorrat: Vorrat:
	set(wert):
		vorrat = wert
		if kaputt and vorrat:
			vorrat.zerstoere()

var _treffer := 0
var _nass := 0.0
var _schwankt: Tween
var _modell: Node3D
## Schon beim Betreten der Zone kaputt, so steht es im Spielstand
var _lag_schon := false
## Kippt über die Kante, statt mit der Mitte der Unterseite im Boden zu versinken
var ueber_kante := false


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
		_lag_schon = true
		_kippe()


## Aussehen anhängen, es kippt mit um
func mit(netz: Node3D) -> Zerstoerbar:
	if _modell == null:
		_modell = Node3D.new()
		add_child(_modell)
		if _lag_schon:
			_lege_um()
	_modell.add_child(netz)
	return self


func modell() -> Node3D:
	return _modell


## Etwas, das schon in der Zone steht, etwa ein Schild, kippt von jetzt an mit um
func nimm_mit(teil: Node3D) -> void:
	var lage := global_transform.affine_inverse() * teil.global_transform
	teil.get_parent().remove_child(teil)
	mit(teil)
	teil.transform = lage


func mitte() -> Vector3:
	return global_position + Vector3.UP * groesse.y / 2.0


func nimm_treffer(t: Treffer) -> bool:
	if kaputt:
		return false
	_wackle(t)
	if not t.angriff in ["tritt", "schwer", "kopfnuss", "raserei", "gepackten_werfen"] and not Waffen.ist(t.angriff):
		Ton.spiele("schlag_leicht", global_position)
		return false
	_treffer += 1
	Ereignisse.wucht.emit(Werte.zahl("kampf", "wucht.stopp_leicht"), Werte.zahl("kampf", "wucht.wackeln_schwer"))
	Ton.spiele("tritt", global_position)
	_bei_tritt(_treffer)
	if _treffer >= tritte:
		zerstoere(t.taeter == Spiel.fistus)
	return true


## Jeder Schlag bringt es ins Wanken, auch wenn es stehen bleibt
func _wackle(t: Treffer) -> void:
	if _modell == null or _schwankt and _schwankt.is_running():
		return
	var weg := (global_basis.orthonormalized().inverse() * t.richtung).slide(Vector3.UP)
	var achse := Vector3.UP.cross(weg.normalized()) if weg.length() > 0.1 else Vector3.RIGHT
	var ruhe := _modell.quaternion
	# Hohes schwankt weniger, sonst stünde es oben im Nachbarn
	var stark := clampf(0.09 / maxf(groesse.y, 0.6), 0.03, 0.14) * (1.7 if t.schwer else 1.0)
	var zeige := func(w: float) -> void:
		if not kaputt:
			_modell.quaternion = Quaternion(achse, w) * ruhe
	_schwankt = create_tween()
	_schwankt.tween_method(zeige, 0.0, stark, 0.05)
	_schwankt.tween_method(zeige, stark, 0.0, 0.6).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)


func _bei_tritt(_anzahl: int) -> void:
	pass


## Sturmlauf und Rammen machen sofort Schluss
func zerstoere(durch_fistus: bool) -> void:
	if kaputt:
		return
	_kippe()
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


func _kippe() -> void:
	kaputt = true
	collision_layer = 0
	if _schwankt:
		_schwankt.kill()
	if vorrat:
		vorrat.zerstoere()
	if _modell == null or _lag_schon:
		return
	var weg := Vector3.BACK
	if fallrichtung != Vector3.INF:
		weg = (global_basis.inverse() * fallrichtung).normalized()
	elif Spiel.fistus:
		weg = global_position - Spiel.fistus.global_position
		weg.y = 0
		weg = (global_basis.inverse() * weg).normalized()
	var achse := Vector3.UP.cross(weg).normalized()
	if achse.length() < 0.5:
		achse = Vector3.RIGHT
	var ziel := Quaternion(achse, deg_to_rad(kippt))
	var fall := create_tween().set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT).set_parallel()
	fall.tween_property(_modell, "quaternion", ziel, 0.5)
	if ueber_kante:
		fall.tween_property(_modell, "position:y", _liegt_hoch(weg), 0.5)


## So hoch kommt die Mitte der Unterseite, wenn das Ding in diese Richtung gefallen ist
func _liegt_hoch(weg: Vector3) -> float:
	return (absf(weg.x) * groesse.x + absf(weg.z) * groesse.z) / 2.0 * sin(deg_to_rad(kippt))


## Ohne Bewegung in die Endlage. weg: wohin es gefallen ist
func _lege_um(weg := Vector3.BACK) -> void:
	if _modell:
		_modell.quaternion = Quaternion(Vector3.UP.cross(weg).normalized(), deg_to_rad(kippt))
		_modell.position.y = _liegt_hoch(weg) if ueber_kante else 0.0
