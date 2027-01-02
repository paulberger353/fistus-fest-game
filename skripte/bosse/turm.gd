class_name Turm
extends Zerstoerbar
## Lautsprecherturm: wackelt nach fünf Tritten, bis Ingo nah genug ist, und kippt dann auf ihn.

signal gefallen

var ingo: Ingo
var wackelt := false
## Nur einer der beiden fällt je Kampf
var gesperrt := false

var _uhr := 0.0


static func neu_turm(kennung_: String) -> Turm:
	var t := Turm.new()
	t.kennung = kennung_
	t.groesse = Vector3(1.1, 4.0, 0.9)
	t.tritte = int(Werte.zahl("welt", "tritte.turm"))
	t.klang = "turm_kracht"
	t.mit(Einrichtung.boxenturm())
	t.mit(RaumFein.dazu("boxenturm", 26.0))
	return t


func _bei_tritt(_anzahl: int) -> void:
	Ton.spiele("turm_knarzt", global_position)


func zerstoere(durch_fistus: bool) -> void:
	if not kaputt and not gesperrt and durch_fistus:
		wackelt = true


func _physics_process(delta: float) -> void:
	if not wackelt or kaputt:
		return
	_uhr += delta
	_modell.rotation.z = sin(_uhr * 9.0) * 0.05
	if gesperrt or ingo.phase > 2 or ingo.liegt:
		wackelt = false
		_modell.rotation.z = 0.0
		return
	if ingo.kampf_laeuft and ingo.wechsel_zeit <= 0.0 and ingo.abstand(self) < Werte.zahl("bosse", "buehne.turm_abstand"):
		_falle()


func _falle() -> void:
	kaputt = true
	wackelt = false
	collision_layer = 0
	var weg := ingo.global_position - global_position
	weg.y = 0
	weg = weg.normalized()
	_modell.rotation = Vector3.ZERO
	var achse := (global_basis.inverse() * Vector3.UP.cross(weg)).normalized()
	var kippt := create_tween()
	kippt.set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD).tween_property(_modell, "quaternion", Quaternion(achse, deg_to_rad(88.0)), 0.45)
	await get_tree().create_timer(0.45, false, true).timeout
	kippt.kill()
	Ton.spiele(klang, ingo.global_position, "einrichtung")
	_zerbrich(weg)
	Ereignisse.wucht.emit(0.1, 0.3)
	Ereignisse.zerstoert.emit(kennung, global_position)
	Ereignisse.schandtat.emit(art, global_position, null)
	var f := Spiel.fistus
	var fuss := global_position
	var spitze := fuss + weg * 4.0
	var nah := Geometry3D.get_closest_point_to_segment(f.global_position, fuss, spitze)
	if Vector2(nah.x - f.global_position.x, nah.z - f.global_position.z).length() < 0.9:
		f.nimm_treffer(Treffer.neu(null, "turm", Werte.zahl("bosse", "buehne.turm_fistus")))
	var t := Treffer.neu(null, "turm", Werte.zahl("bosse", "buehne.turm_schaden"))
	t.taumeln = 1.0
	t.schwer = true
	ingo.offen_zeit = 0.0
	ingo.nimm_treffer(t)
	ingo.sagt(Texte.text("ingo.turm"))
	Ton.blechern(true)
	gefallen.emit()


## Liegend ist er ein Trümmerhaufen: aufgeplatzte Boxen, Lautsprecher am Kabel, Spannholz
func _zerbrich(weg: Vector3) -> void:
	for k in _modell.get_children():
		k.queue_free()
	_modell.quaternion = Quaternion.IDENTITY
	var haufen := Buehnenteile.turm_kaputt()
	haufen.rotation.y = atan2(-weg.x, -weg.z) - global_rotation.y
	_modell.add_child(haufen)
