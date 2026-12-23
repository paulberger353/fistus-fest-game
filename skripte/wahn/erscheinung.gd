class_name Erscheinung
extends Node3D
## Eine der zwölf Erscheinungen aus Kapitel 13. Unterklassen sagen, wie sie beginnt, läuft und endet.
## Nichts davon verletzt, zählt oder steht im Weg, außer den eingebildeten Gegnern.

var kennung := ""
var zeit := 0.0
var dauer := 4.0
var vorbei := false


## Gibt false zurück, wenn es hier gerade nicht geht
func beginne() -> bool:
	return true


func schritt(_delta: float) -> void:
	pass


func ende() -> void:
	pass


static func neu(name_: String) -> Erscheinung:
	var klassen := {"augen": Augen, "tuscheln": Tuscheln, "schatten": Schatten, "schritte": Schritte, "koepfe": Koepfe, "gegenstand": Gegenstand,
		"gesichter": Gesichter, "zweiter_fistus": ZweiterFistus, "ohne_gesicht": OhneGesicht, "waende": Waende, "musik": MusikVerzerrt, "gegner": EingebildeteGegner}
	var e: Erscheinung = klassen[name_].new()
	e.kennung = name_
	e.dauer = Werte.zahl("wahn", name_ + ".dauer")
	return e


# --- Helfer ---------------------------------------------------------------

## Winkel zwischen Blick und Ort in Grad, nur waagerecht
static func winkel(ort: Vector3) -> float:
	var f := Spiel.fistus
	var weg := ort - f.global_position
	return rad_to_deg(f.vorn().angle_to(Vector3(weg.x, 0, weg.z)))


static func strahl(von: Vector3, nach: Vector3) -> Dictionary:
	return Spiel.fistus.get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(von, nach, Kaempfer.EBENE_WELT))


## Freier Platz am Boden, den Fistus sehen kann: Abstand und Winkel zum Blick
static func freier_ort(von: float, bis: float, winkel_von: float, winkel_bis: float) -> Vector3:
	var f := Spiel.fistus
	var karte := f.get_world_3d().navigation_map
	for i in 40:
		var w := deg_to_rad(Spiel.zufall.randf_range(winkel_von, winkel_bis)) * (1.0 if Spiel.zufall.randf() < 0.5 else -1.0)
		var o := f.global_position + f.vorn().rotated(Vector3.UP, w) * Spiel.zufall.randf_range(von, bis)
		if NavigationServer3D.map_get_iteration_id(karte) > 0 and Spiel.zone and Spiel.zone.netz.navigation_mesh and Spiel.zone.netz.navigation_mesh.get_polygon_count() > 0:
			var n := NavigationServer3D.map_get_closest_point(karte, o)
			if Vector2(n.x - o.x, n.z - o.z).length() > 0.5 or absf(n.y - f.global_position.y) > 0.6:
				continue
			o = Vector3(o.x, n.y, o.z)
		if strahl(f.augen(), o + Vector3.UP * 1.5).is_empty() and strahl(f.augen(), o + Vector3.UP * 0.5).is_empty():
			o.y = f.global_position.y
			return o
	return Vector3.INF


static func figuren(weite: float, mit_boss := false) -> Array:
	return Spiel.fistus.get_tree().get_nodes_in_group("figuren").filter(func(k: Kaempfer) -> bool:
		return k.figur != null and k.visible and not k.liegt and (mit_boss or not k.ist_boss) and k.abstand(Spiel.fistus) <= weite)


## Alle Köpfe gehen zurück, auch wenn jemand inzwischen gegangen ist
static func _loese(liste: Array) -> void:
	for k: Variant in liste:
		if is_instance_valid(k):
			k.queue_free()


# --- Stufe 1 --------------------------------------------------------------

class Augen extends Erscheinung:
	var paare: Array[Node3D] = []
	var _blicke: Array[Kopfblick] = []

	func beginne() -> bool:
		var f := Spiel.fistus
		var ab := Werte.zahl("wahn", "augen.ab")
		for k: Kaempfer in figuren(25.0):
			if k.abstand(f) >= ab and _blicke.size() < 10:
				_blicke.append(Kopfblick.an(k.figur, 60.0))
		# Augenpaare vor Wänden und auf Plakaten
		for i in 9:
			var w := deg_to_rad(-70.0 + i * 17.5 + Spiel.zufall.randf_range(-6.0, 6.0))
			var hoch := Vector3.UP * Spiel.zufall.randf_range(-0.2, 0.9)
			var weg := f.vorn().rotated(Vector3.UP, w) * 18.0
			var t := strahl(f.augen(), f.augen() + weg + hoch)
			if not t.is_empty() and t.position.distance_to(f.augen()) > 3.5:
				_setze(t.position + t.normal * 0.25)
		for s: Node in Spiel.zone.find_children("*", "Label3D", true, false):
			if paare.size() >= 9:
				break
			var weit: float = s.global_position.distance_to(f.global_position)
			if weit >= ab and weit < 20.0 and winkel(s.global_position) < 60.0 and strahl(f.augen(), s.global_position + s.global_basis.z * 0.3).is_empty():
				_setze(s.global_position + s.global_basis.z.normalized() * 0.12)
		return not (paare.is_empty() and _blicke.is_empty())

	func _setze(ort: Vector3) -> void:
		var p := Sache.hole_netz("augenpaar")
		p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(p)
		p.scale = Vector3.ONE * 1.5
		p.global_position = ort
		paare.append(p)

	func schritt(_delta: float) -> void:
		var f := Spiel.fistus
		var auf := smoothstep(0.0, 0.5, zeit) * (1.0 - smoothstep(dauer - 0.5, dauer, zeit))
		for b: Variant in _blicke:
			if is_instance_valid(b):
				b.ziel = f.augen()
				b.staerke = auf
		for p in paare:
			var weg := (p.global_position - f.augen()).normalized()
			# Wer direkt hinschaut, sieht nichts
			if f.blick().angle_to(weg) < deg_to_rad(Werte.zahl("wahn", "augen.weg_unter")):
				p.visible = false
			if p.visible:
				p.look_at(f.augen(), Vector3.UP, true)
				p.scale = Vector3(1.5, 1.5 * maxf(auf * (0.1 if fmod(zeit + p.position.x, 1.7) < 0.1 else 1.0), 0.05), 1.5)

	func ende() -> void:
		_loese(_blicke)


# --- Stufe 2 --------------------------------------------------------------

class Tuscheln extends Erscheinung:
	func beginne() -> bool:
		var f := Spiel.fistus
		var seite := 1.0 if Spiel.zufall.randf() < 0.5 else -1.0
		# Die Blase klebt links oder rechts am Rand, gezischt wird auf der anderen Seite.
		var s := Node3D.new()
		add_child(s)
		s.global_position = f.global_position + f.global_basis.x * seite * 4.0 - f.vorn() * 2.0
		Ereignisse.sprechblase.emit(s, Texte.zufall("krawatte.tuscheln"), dauer)
		Ton.spiele("fluestern_zischen", f.augen() - f.global_basis.x * seite * 1.5, "stimmen", "Stimmen")
		return true


class Schatten extends Erscheinung:
	var figur: Figur
	var _weg := -1.0
	var _stoff: StandardMaterial3D

	func beginne() -> bool:
		var ort := freier_ort(4.0, 8.0, 42.0, 52.0)
		if ort == Vector3.INF:
			return false
		figur = Figur.spielfigur("gast_%02d" % randi_range(1, 24))
		add_child(figur)
		figur.global_position = ort
		var zu := Spiel.fistus.global_position - ort
		figur.rotation.y = atan2(-zu.x, -zu.z)
		figur.laufe(0.0)
		_stoff = StandardMaterial3D.new()
		_stoff.albedo_color = Color("#050308")
		_stoff.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		_stoff.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		for m: MeshInstance3D in figur.skelett.find_children("*", "MeshInstance3D", true, false):
			for i in m.mesh.get_surface_count():
				m.set_surface_override_material(i, _stoff)
			m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		return true

	func schritt(delta: float) -> void:
		figur.laufe(0.0)
		if _weg < 0.0 and winkel(figur.global_position) < Werte.zahl("wahn", "schatten.weg_unter"):
			_weg = 0.0
		if _weg >= 0.0:
			_weg += delta / Werte.zahl("wahn", "schatten.verschwinden")
			_stoff.albedo_color.a = maxf(1.0 - _weg, 0.0)
			if _weg >= 1.0:
				vorbei = true


class Schritte extends Erscheinung:
	## Wann zuletzt einer zu hören war, für den Test
	var letzter := -1.0
	var gezaehlt := 0
	var _weg := 0.0
	var _nach := 0.0
	var _tempo := 0.0

	func schritt(delta: float) -> void:
		var f := Spiel.fistus
		var v := Vector2(f.velocity.x, f.velocity.z).length()
		if v > 0.4 and f.is_on_floor():
			_nach = Werte.zahl("wahn", "schritte.nachlauf")
			_tempo = v
		else:
			_nach -= delta
		if _nach <= 0.0:
			_weg = 0.6
			return
		_weg += _tempo * delta
		if _weg >= 1.5:
			_weg -= 1.5
			letzter = zeit
			gezaehlt += 1
			Ton.spiele(Spiel.zone.schritt, f.global_position - f.vorn() * Werte.zahl("wahn", "schritte.abstand"), "koerper")


class Koepfe extends Erscheinung:
	var blicke := {}

	func beginne() -> bool:
		for k: Kaempfer in figuren(Werte.zahl("wahn", "koepfe.umkreis")):
			blicke[k] = Kopfblick.an(k.figur, 130.0)
		return blicke.size() >= 2

	func schritt(delta: float) -> void:
		var f := Spiel.fistus
		for k: Variant in blicke:
			if not is_instance_valid(k) or not is_instance_valid(blicke[k]):
				continue
			var b: Kopfblick = blicke[k]
			var schaut_hin: bool = winkel(k.global_position) < Werte.zahl("wahn", "koepfe.blickfeld")
			b.ziel = f.augen()
			b.staerke = move_toward(b.staerke, 0.0 if schaut_hin or zeit > dauer - 0.3 else 1.0, delta * (4.5 if schaut_hin else 3.0))

	func ende() -> void:
		_loese(blicke.values())


## Wird nicht ausgewürfelt, sondern kommt, wenn er die Sache benutzt (Trugbilder.benutzt)
class Gegenstand extends Erscheinung:
	var art := "becken"
	var ort := Vector3.INF

	func beginne() -> bool:
		var s := Node3D.new()
		s.set_script(load("res://skripte/wahn/gegenstandsstimme.gd"))
		add_child(s)
		s.global_position = ort if ort != Vector3.INF else Spiel.fistus.global_position + Spiel.fistus.vorn() * 1.2 + Vector3.UP
		Ereignisse.sprechblase.emit(s, Texte.zufall("gegenstand." + art), dauer)
		return true


# --- Stufe 3 --------------------------------------------------------------

class Gesichter extends Erscheinung:
	var opfer := []
	var geblinzelt := false
	var _teile := []

	func beginne() -> bool:
		for k: Kaempfer in figuren(Werte.zahl("wahn", "gesichter.umkreis"), true):
			if winkel(k.global_position) < 65.0 and k.figur.skelett.get_bone_pose_scale(k.figur.skelett.find_bone("Head")).x > 0.5:
				opfer.append(k)
				_teile.append(Aussehen.setze_kopf(k.figur, "kopf_stufe_%d" % clampi(Spiel.koerper.stufe(), 1, 4)))
				var b := Kopfblick.an(k.figur, 85.0, "Neck")
				b.staerke = 1.0
				_teile.append(b)
		return not opfer.is_empty()

	func schritt(_delta: float) -> void:
		for t: Variant in _teile:
			if is_instance_valid(t) and t is Kopfblick:
				t.ziel = Spiel.fistus.augen()
		var blinzeln := Werte.zahl("wahn", "gesichter.blinzeln")
		if zeit >= dauer - blinzeln and not geblinzelt:
			geblinzelt = true
			Rauschbild.blinzle(blinzeln)

	func ende() -> void:
		_loese(_teile)
		for k: Variant in opfer:
			if is_instance_valid(k):
				k.figur.kopfgroesse(1.0)


class ZweiterFistus extends Erscheinung:
	var figur: Figur
	var _gesehen := false
	var _takt := 0.5

	func beginne() -> bool:
		var ort := freier_ort(Werte.zahl("wahn", "zweiter_fistus.abstand_von"), Werte.zahl("wahn", "zweiter_fistus.abstand_bis"), 5.0, 38.0)
		if ort == Vector3.INF:
			return false
		figur = Figur.spielfigur("fistus")
		add_child(figur)
		figur.global_position = ort
		Aussehen.wende_an(figur)
		figur.in_hand(Sache.hole_netz("flasche_gruen"), "Left")
		figur.laufe(0.0)
		return true

	func schritt(delta: float) -> void:
		var zu := Spiel.fistus.global_position - figur.global_position
		figur.rotation.y = atan2(-zu.x, -zu.z)
		_takt -= delta
		if _takt <= 0.0:
			_takt = 2.6
			figur.spiele("zuprosten" if fmod(zeit, 5.0) > 2.5 else "winken", 2.4, "oben")
		figur.laufe(0.0)
		var w := winkel(figur.global_position)
		_gesehen = _gesehen or w < 40.0
		if zu.length() < Werte.zahl("wahn", "zweiter_fistus.weg_unter") or (_gesehen and w > 65.0):
			vorbei = true


class OhneGesicht extends Erscheinung:
	## Gäste mit der Hautfarbe des glatten Kopfs
	const HELLHAEUTIG := ["gast_01", "gast_07", "gast_13", "gast_16", "gast_21"]
	var figur: Figur
	var _blick: Kopfblick

	func beginne() -> bool:
		var ort := freier_ort(5.0, 11.0, 8.0, 40.0)
		if ort == Vector3.INF:
			return false
		figur = Figur.spielfigur(HELLHAEUTIG[randi() % HELLHAEUTIG.size()])
		add_child(figur)
		figur.global_position = ort
		figur.rotation.y = Spiel.zufall.randf() * TAU
		figur.laufe(0.0)
		Aussehen.setze_kopf(figur, "kopf_glatt")
		_blick = Kopfblick.an(figur, 180.0, "Neck")
		_blick.staerke = 1.0
		return true

	func schritt(_delta: float) -> void:
		figur.laufe(0.0)
		_blick.ziel = Spiel.fistus.augen()
		if figur.global_position.distance_to(Spiel.fistus.global_position) < Werte.zahl("wahn", "ohne_gesicht.weg_unter"):
			vorbei = true


class Waende extends Erscheinung:
	## Netz -> altes Netz und Material
	var waende := {}
	var weite := 0.0
	var _stoffe: Array[ShaderMaterial] = []

	func beginne() -> bool:
		var f := Spiel.fistus
		var wuerfel := BoxMesh.new()
		wuerfel.subdivide_width = 24
		wuerfel.subdivide_depth = 24
		wuerfel.subdivide_height = 5
		for m: MeshInstance3D in Spiel.zone.find_children("*", "MeshInstance3D", true, false):
			var masse := m.scale
			var stoff := m.material_override as StandardMaterial3D
			if not m.mesh is BoxMesh or stoff == null or masse.y < 2.0 or maxf(masse.x, masse.z) < 2.0 or minf(masse.x, masse.z) > 0.5 or waende.size() >= 24:
				continue
			if not (m.global_transform * m.get_aabb()).grow(14.0).has_point(f.global_position):
				continue
			var s := ShaderMaterial.new()
			s.shader = load("res://shader/wabern.gdshader")
			s.set_shader_parameter("farbe", stoff.albedo_color)
			s.set_shader_parameter("masse", masse)
			_stoffe.append(s)
			waende[m] = [m.mesh, stoff]
			m.mesh = wuerfel
			m.material_override = s
		if not waende.is_empty():
			Ton.spiele("wand_knarzt", f.global_position + f.vorn() * 3.0)
		return not waende.is_empty()

	func schritt(delta: float) -> void:
		weite = Werte.zahl("wahn", "waende.weite") * sin(zeit * TAU * Werte.zahl("wahn", "waende.takt")) * smoothstep(0.0, 0.6, minf(zeit, dauer - zeit))
		for s in _stoffe:
			s.set_shader_parameter("weite", weite)
		if int(zeit / 2.5) != int((zeit - delta) / 2.5):
			Ton.spiele("wand_knarzt", Spiel.fistus.global_position - Spiel.fistus.vorn() * 3.0)

	func ende() -> void:
		for m: Variant in waende:
			if is_instance_valid(m):
				m.mesh = waende[m][0]
				m.material_override = waende[m][1]


class MusikVerzerrt extends Erscheinung:
	var stueck := ""
	## Spielt die Rückwärtsfassung, solange die echte Musik angehalten ist
	var rueckwaerts: AudioStreamPlayer
	var _angehalten: AudioStreamPlayer

	func beginne() -> bool:
		stueck = Ton.musikstueck
		return not stueck.is_empty()

	func schritt(_delta: float) -> void:
		var tief := Werte.zahl("wahn", "musik.leiern") * smoothstep(0.0, 0.4, minf(zeit, dauer - zeit))
		if Ton.musikstueck == stueck:
			Ton.musik_tempo(1.0 - tief)
		var jetzt := zeit >= Werte.zahl("wahn", "musik.rueckwaerts_ab") and zeit < Werte.zahl("wahn", "musik.rueckwaerts_bis") and Ton.musikstueck == stueck
		if jetzt and rueckwaerts == null:
			_drehe_um()
		elif not jetzt:
			_drehe_zurueck()
		if rueckwaerts:
			# Im Kampf läuft das Stück schneller, seine Rückwärtsfassung also auch
			var tempo := {"techno_kampf": Werte.zahl("wahn", "musik.tempo_kampf"), "techno_schlaegerei": Werte.zahl("wahn", "musik.tempo_schlaegerei")}
			rueckwaerts.pitch_scale = tempo.get(stueck, 1.0) * (1.0 - tief)

	func _drehe_um() -> void:
		var datei := "res://musik/%s_rueckwaerts.ogg" % ("techno" if stueck.begins_with("techno") else stueck)
		if not ResourceLoader.exists(datei):
			return
		_angehalten = Ton._spieler[Ton._aktiv]
		_angehalten.stream_paused = true
		rueckwaerts = AudioStreamPlayer.new()
		rueckwaerts.stream = load(datei)
		rueckwaerts.bus = "Musik"
		add_child(rueckwaerts)
		rueckwaerts.play()

	func _drehe_zurueck() -> void:
		if rueckwaerts == null:
			return
		rueckwaerts.queue_free()
		rueckwaerts = null
		_angehalten.stream_paused = false

	func ende() -> void:
		_drehe_zurueck()
		Ton.musik_tempo(1.0)


# --- Stufe 4 --------------------------------------------------------------

class EingebildeteGegner extends Erscheinung:
	var gegner: Array[Scheingegner] = []

	func beginne() -> bool:
		return stelle(Spiel.zufall.randi_range(2, 3), false) >= 2

	func stelle(zahl: int, bunt: bool) -> int:
		for i in zahl:
			var ort := freier_ort(3.5, 7.0, 0.0, 60.0)
			if ort != Vector3.INF:
				var s := Scheingegner.neu(ort, dauer + 0.05 * i, bunt)
				gegner.append(s)
				Spiel.zone.add_child(s)
		return gegner.size()

	func schritt(_delta: float) -> void:
		if gegner.all(func(s: Variant) -> bool: return not is_instance_valid(s) or s.zerplatzt):
			vorbei = true

	func ende() -> void:
		for s: Variant in gegner:
			if is_instance_valid(s):
				s.platze()
