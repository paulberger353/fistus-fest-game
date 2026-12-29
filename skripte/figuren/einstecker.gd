class_name Einstecker
extends StaticBody3D
## Treffbare Hülle um eine Figur, die nicht kämpft: Statisten, Schlafende, Wirt, Trommler und alle auf der Schlussparty.
## Schläge kommen an, verletzen aber niemanden. Wer umfliegt, steht wieder auf, geht zurück und macht weiter.

signal getroffen(umgehauen: bool)

## STEHT und FEIERT fliegen um, SITZT schwankt nur auf seinem Platz, LIEGT hüpft und schläft weiter.
## SCHLAFF hängt bei den anderen drin, schlackert und sagt nichts mehr.
enum Art { STEHT, SITZT, LIEGT, FEIERT, SCHLAFF }

## Eigene Ebene: Schläge finden sie, im Weg steht sie niemandem
const EBENE := 64

var figur: Figur
var art := Art.STEHT
## Wer spricht
var wer: Node3D
## Abschnitt der Antworten, leer heißt: nur ein Laut
var saetze := ""
## Steht er im Weg, gilt das nicht, solange er liegt
var fest: StaticBody3D
var liegt := false
var zahl := 0
## So schnell geht er zurück, in m/s
var eile := 1.3

var _modell: Node3D
var _ruhe: Transform3D
var _platz: Transform3D
var _schutz := 0.0
var _nachlauf := 0.0
var _redet := 0.0
var _steht_auf_in := 0.0
var _zurueck := 0.0
var _von := Vector3.ZERO
var _kippt: Tween


static func an(wer_: Node3D, figur_: Figur, art_: Art, saetze_ := "", hoch := 1.8, breit := 0.55) -> Einstecker:
	var e := Einstecker.new()
	e.name = "Einstecker"
	e.wer = wer_
	e.figur = figur_
	e.art = art_
	e.saetze = saetze_
	e.collision_layer = EBENE
	e.collision_mask = 0
	var form := CollisionShape3D.new()
	var kasten := BoxShape3D.new()
	kasten.size = Vector3(breit, hoch, breit)
	form.shape = kasten
	form.position.y = hoch / 2.0
	e.add_child(form)
	wer_.add_child(e)
	return e


## Für Figuren ohne eigenen Sprecher: Sie bekommen einen Mund, der mit ihnen umfällt.
static func mit_mund(figur_: Figur, stimme: String, saetze_: String, art_ := Art.FEIERT) -> Einstecker:
	var mund := Node3D.new()
	mund.set_script(load("res://skripte/figuren/stimme.gd"))
	mund.stimme = stimme
	mund.hoch = 1.95
	figur_.add_child(mund)
	return an(mund, figur_, art_, saetze_)


func _ready() -> void:
	add_to_group("einstecker")
	if art == Art.FEIERT:
		add_to_group("beschimpfbar")
	_modell = figur.get_child(0)
	_ruhe = _modell.transform
	_platz = figur.transform


## Ziel für Geworfenes
func mitte() -> Vector3:
	return global_position + Vector3.UP * (0.4 if art == Art.LIEGT else 1.0)


## Wer weiterzieht, während er liegt, gibt seinen neuen Platz an
func neuer_platz(t: Transform3D) -> void:
	_platz = t


## Liegt, rappelt sich auf oder geht zurück. So lange führt ihn nur diese Hülle.
func beschaeftigt() -> bool:
	return liegt or _zurueck > 0.0


func nimm_treffer(t: Treffer) -> bool:
	if beschaeftigt() or _schutz > 0.0 or not figur.is_visible_in_tree():
		return false
	_schutz = 0.15
	_nachlauf = 3.0
	zahl += 1
	var schwer := t.schwer or t.toetet or t.rueckstoss >= 1.0
	if _kippt == null or not _kippt.is_running():
		# Manche rücken ihr Modell erst nach dem Aufstellen zurecht
		_ruhe = _modell.transform
	_klinge(t, schwer)
	var um := false
	match art:
		Art.LIEGT:
			_huepfe()
		Art.SCHLAFF:
			_schwanke(t.richtung, 0.5 if schwer else 0.28)
		Art.SITZT:
			figur.spiele("treffer_kopf_schwer" if schwer else "treffer_brust", 0.55, "oben")
			_schwanke(t.richtung, 0.42 if schwer else 0.2)
		_:
			um = schwer or zahl % 3 == 0
			if um:
				_fliege(t)
			else:
				figur.zucke(t.richtung, t.ort if not t.ort.is_empty() else "brust", 0.45)
	_antworte()
	getroffen.emit(um)
	return true


## Auf der Party ist jede Beleidigung ein Kompliment
func beleidigt() -> void:
	_lache("party.beleidigt")


func angepinkelt() -> void:
	if art == Art.FEIERT:
		_lache("party.angepinkelt")
	elif art in [Art.STEHT, Art.SITZT] and not saetze.ends_with("schlaf"):
		_redet = 2.6
		figur.spiele("angeekelt", 1.2, "oben")
		if saetze == "statist.geschlagen":
			Ereignisse.sprechblase.emit(wer, Texte.zufall("gast.angepinkelt"), 0.0)


func _lache(satz: String) -> void:
	if liegt:
		return
	_redet = 2.6
	figur.spiele("auslachen", 1.8, "oben")
	Ton.stimme(wer, "lachen")
	# Wer keine eigenen Sätze hat, dem reicht das Lachen
	if not saetze.is_empty():
		Ereignisse.sprechblase.emit(wer, Texte.zufall(satz), 0.0)


func _klinge(t: Treffer, schwer: bool) -> void:
	Ton.spiele("tritt" if t.angriff == "tritt" else ("schlag_schwer" if schwer else "schlag_leicht"), global_position)
	if t.taeter == Spiel.fistus and Spiel.fistus:
		var wie := "schwer" if schwer else "leicht"
		Ereignisse.wucht.emit(Werte.zahl("kampf", "wucht.stopp_" + wie), Werte.zahl("kampf", "wucht.wackeln_" + wie))


func _antworte() -> void:
	if _redet > 0.0 or art == Art.SCHLAFF:
		return
	_redet = 2.6
	if art == Art.FEIERT and randf() < 0.4 or saetze.is_empty():
		Ton.stimme(wer, "lachen" if art == Art.FEIERT else "schmerz")
	else:
		Ereignisse.sprechblase.emit(wer, Texte.zufall(saetze), 0.0)


## Das Modell kippt vom Schlag weg und pendelt aus
func _schwanke(richtung: Vector3, stark: float) -> void:
	var weg := (figur.global_basis.orthonormalized().inverse() * richtung).normalized()
	var achse := Vector3.UP.cross(weg)
	if achse.length() < 0.3:
		achse = Vector3.RIGHT
	achse = achse.normalized()
	_neuer_tween()
	_kippt.tween_method(func(w: float) -> void: _modell.transform = Transform3D(Basis(achse, w)) * _ruhe, 0.0, stark, 0.09)
	_kippt.tween_method(func(w: float) -> void: _modell.transform = Transform3D(Basis(achse, w)) * _ruhe, stark, 0.0, 0.9).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)


## Im Liegen: ein Satz in die Luft, plumps, weiterschlafen
func _huepfe() -> void:
	_neuer_tween()
	_kippt.tween_method(func(w: float) -> void:
		_modell.transform = Transform3D(Basis(Vector3.UP, sin(w * PI * 2.0) * 0.12), Vector3.UP * sin(w * PI) * 0.22) * _ruhe, 0.0, 1.0, 0.42)
	_kippt.tween_callback(func() -> void:
		_modell.transform = _ruhe
		Ton.spiele("koerper_faellt", global_position))


func _neuer_tween() -> void:
	if _kippt:
		_kippt.kill()
	_kippt = create_tween()


func _fliege(t: Treffer) -> void:
	liegt = true
	collision_layer = 0
	if fest:
		fest.process_mode = Node.PROCESS_MODE_INHERIT
		fest.set_deferred("collision_layer", 0)
	if art != Art.FEIERT:
		_platz = figur.transform
	var richtung := Vector3(t.richtung.x, 0, t.richtung.z).normalized()
	var weite := _freie_weite(richtung, clampf(maxf(t.rueckstoss, 1.3), 1.3, 3.2))
	figur.falle(weite, (figur.global_basis.inverse() * richtung).z < -0.4)
	var von := figur.global_position
	var nach := von + richtung * weite
	var dauer := 0.35 + weite * 0.12
	_neuer_tween()
	_kippt.tween_method(func(w: float) -> void: figur.global_position = von.lerp(nach, w) + Vector3.UP * sin(w * PI) * (0.12 + weite * 0.16), 0.0, 1.0, dauer)
	_kippt.tween_callback(Ton.spiele.bind("koerper_faellt", nach))
	_steht_auf_in = dauer + (randf_range(0.9, 1.8) if art == Art.FEIERT else randf_range(2.5, 4.0))


## Bis zur nächsten Wand, und nur dorthin, wo noch Boden ist
func _freie_weite(richtung: Vector3, weite: float) -> float:
	var raum := get_world_3d().direct_space_state
	var von := figur.global_position + Vector3.UP * 0.6
	var ohne: Array[RID] = [get_rid()]
	if fest:
		ohne.append(fest.get_rid())
	var stoss := raum.intersect_ray(PhysicsRayQueryParameters3D.create(von, von + richtung * (weite + 0.5), Kaempfer.EBENE_WELT, ohne))
	if not stoss.is_empty():
		weite = maxf(von.distance_to(stoss.position) - 0.5, 0.0)
	while weite > 0.2:
		var hin := von + richtung * weite
		var boden := raum.intersect_ray(PhysicsRayQueryParameters3D.create(hin, hin + Vector3.DOWN * 0.9, Kaempfer.EBENE_WELT, ohne))
		if not boden.is_empty() and absf(boden.position.y - figur.global_position.y) < 0.15:
			return weite
		weite -= 0.3
	return 0.1


func _physics_process(delta: float) -> void:
	_schutz -= delta
	_redet -= delta
	if liegt:
		_steht_auf_in -= delta
		if _steht_auf_in <= 0.0:
			liegt = false
			figur.stehe_auf()
			_zurueck = 99.0
			_von = figur.position
			_nachlauf = Werte.zahl("kampf", "ko.aufstehen") + 0.1
			if art == Art.FEIERT:
				Ton.stimme(wer, "lachen")
		return
	if _zurueck > 0.0:
		_geh_zurueck(delta)
		return
	if _nachlauf > 0.0:
		_nachlauf -= delta
		# Statisten setzen ihre Haltung nur einmal beim Aufstellen
		figur.laufe(0.0)


func _geh_zurueck(delta: float) -> void:
	if _nachlauf > 0.0:
		_nachlauf -= delta
		return
	var weg := _platz.origin - figur.position
	weg.y = 0.0
	if weg.length() > 0.06:
		var tempo := eile
		var welt := (figur.get_parent() as Node3D).global_basis * weg
		figur.global_rotation.y = rotate_toward(figur.global_rotation.y, atan2(-welt.x, -welt.z), delta * 8.0)
		figur.position += weg.normalized() * minf(tempo * delta, weg.length())
		figur.laufe(tempo)
		return
	figur.position = _platz.origin
	var soll := _platz.basis.get_euler().y
	figur.rotation.y = rotate_toward(figur.rotation.y, soll, delta * 6.0)
	figur.laufe(0.0)
	if absf(angle_difference(figur.rotation.y, soll)) > 0.02:
		return
	figur.transform = _platz
	_zurueck = 0.0
	_nachlauf = 1.0
	collision_layer = EBENE
	if fest:
		fest.collision_layer = Kaempfer.EBENE_WELT
