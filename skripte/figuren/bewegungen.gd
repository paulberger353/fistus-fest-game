class_name Bewegungen
## Gemeinsame Bibliothek aller Bewegungen. Jeder Clip kann in Teilen laufen: Der eine
## AnimationPlayer bewegt die Beine, der andere Arme oder Oberkörper, sie teilen sich nie einen Knochen.

const DATEIEN := ["bewegung_1", "bewegung_2", "bewegung_3", "bewegung_4", "bewegung_unfug", "bewegung_leute", "bewegung_platz", "bewegung_backstage", "bewegung_schlaegerei", "bewegung_buehne", "bewegung_party"]
const ARME := ["LeftShoulder", "LeftUpperArm", "LeftLowerArm", "LeftHand", "RightShoulder", "RightUpperArm", "RightLowerArm", "RightHand"]
const LINKS := ["LeftShoulder", "LeftUpperArm", "LeftLowerArm", "LeftHand"]
const RUMPF := ["Spine", "Chest", "UpperChest", "Neck", "Head"]

## Was ein schwerer Treffer zusätzlich verbiegt, in Grad
const SCHWER := {
	"treffer_kopf": {"Head": Vector3(-26, 0, 0), "Neck": Vector3(-14, 0, 0), "Chest": Vector3(-20, 0, 0), "Spine": Vector3(-14, 0, 0), "LeftUpperArm": Vector3(-20, 0, -62), "RightUpperArm": Vector3(-20, 0, 62)},
	"treffer_brust": {"Head": Vector3(20, 0, 0), "Chest": Vector3(-16, 0, 0), "Spine": Vector3(-18, 0, 0), "LeftUpperArm": Vector3(-20, 0, -62), "RightUpperArm": Vector3(-20, 0, 62)},
	"treffer_links": {"Head": Vector3(0, -14, -20), "Chest": Vector3(0, -26, -16), "Spine": Vector3(0, -26, -14), "RightUpperArm": Vector3(-20, 0, 62)},
	"treffer_rechts": {"Head": Vector3(0, 14, 20), "Chest": Vector3(0, 26, 16), "Spine": Vector3(0, 26, 14), "LeftUpperArm": Vector3(-20, 0, -62)},
	"treffer_bauch": {"Spine": Vector3(18, 0, 0), "Head": Vector3(22, 0, 0)},
	"treffer_ruecken": {"Head": Vector3(-14, 0, 0), "Chest": Vector3(-14, 0, 0), "LeftUpperArm": Vector3(-20, 0, -62), "RightUpperArm": Vector3(-20, 0, 62)},
}
const WEICHE_KNIE := {"LeftUpperLeg": Vector3(-38, 0, 0), "LeftLowerLeg": Vector3(66, 0, 0), "LeftFoot": Vector3(-28, 0, 0), "RightUpperLeg": Vector3(-26, 0, 0), "RightLowerLeg": Vector3(56, 0, 0), "RightFoot": Vector3(-30, 0, 0)}

static var _roh := {}
static var _bibliothek: AnimationLibrary


static func bibliothek() -> AnimationLibrary:
	if _bibliothek == null:
		_bibliothek = AnimationLibrary.new()
		for d: String in DATEIEN:
			var szene: Node = load("res://modelle/%s.glb" % d).instantiate()
			var spieler: AnimationPlayer = szene.find_children("*", "AnimationPlayer", true, false)[0]
			for n in spieler.get_animation_list():
				_roh[n] = _bereite_vor(n, spieler.get_animation(n).duplicate(true))
			szene.free()
		_leite_ab()
	return _bibliothek


## Aus den vorhandenen Clips entstehen weitere Arten zu fallen und getroffen zu werden
static func _leite_ab() -> void:
	# Beide Quellen enden schräg in der Luft und laufen deshalb in eine Liegehaltung aus
	_roh["umfallen_2"] = _lande("umfallen_2", 1.0, 0.35, "umfallen_1")
	_roh["umfallen_3"] = _lande("umfallen_3", 0.72, 0.22, "liegen")
	_roh["purzeln_ruecken"] = _lande("purzeln", 0.62, 0.3, "umfallen_1")
	_roh["purzeln_seite"] = _lande("purzeln", 0.62, 0.35, "liegen")
	_roh["treffer_links"] = _biege("treffer_kopf", {"Head": Vector3(-8, -58, -24), "Neck": Vector3(0, -24, -8), "Chest": Vector3(0, -30, -6), "Spine": Vector3(0, -14, 0)})
	_roh["treffer_rechts"] = _biege("treffer_kopf", {"Head": Vector3(-8, 58, 24), "Neck": Vector3(0, 24, 8), "Chest": Vector3(0, 30, 6), "Spine": Vector3(0, 14, 0)})
	_roh["treffer_bauch"] = _biege("treffer_brust", {"Spine": Vector3(46, 0, 0), "Chest": Vector3(40, 0, 0), "Head": Vector3(22, 0, 0)})
	_roh["treffer_ruecken"] = _biege("treffer_brust", {"Spine": Vector3(-16, 0, 0), "Chest": Vector3(-16, 0, 0), "Head": Vector3(-24, 0, 0)})
	# Aus Pappe: Udos Pose, eingefroren
	_roh["pose_starr"] = _standbild("pose", 1.0)
	# Schwere Treffer: derselbe Ort, dazu fliegen die Arme und die Knie geben nach
	for n: String in SCHWER:
		var grad: Dictionary = SCHWER[n].duplicate()
		grad.merge(WEICHE_KNIE)
		_roh[n + "_schwer"] = _biege(n, grad, 0.13)


## Ein einziger Augenblick eines Clips als stehendes Bild
static func _standbild(name_: String, zeit: float) -> Animation:
	var neu: Animation = _roh[name_].duplicate(true)
	for i in neu.get_track_count():
		var wert: Variant = null
		match neu.track_get_type(i):
			Animation.TYPE_ROTATION_3D: wert = neu.rotation_track_interpolate(i, zeit)
			Animation.TYPE_POSITION_3D: wert = neu.position_track_interpolate(i, zeit)
			_: continue
		while neu.track_get_key_count(i) > 0:
			neu.track_remove_key(i, 0)
		neu.track_insert_key(i, 0.0, wert)
	neu.length = 1.0
	neu.loop_mode = Animation.LOOP_LINEAR
	return neu


## Kürzt einen Clip auf den Anteil bis und blendet das Ende über dauer in die letzte Haltung von ziel
static func _lande(name_: String, bis: float, dauer: float, ziel: String) -> Animation:
	var von: Animation = _roh[name_]
	var nach: Animation = _roh[ziel]
	var schluss := von.length * bis
	var neu := Animation.new()
	neu.length = schluss
	for i in von.get_track_count():
		var art := von.track_get_type(i)
		var j := nach.find_track(von.track_get_path(i), art)
		if art not in [Animation.TYPE_POSITION_3D, Animation.TYPE_ROTATION_3D]:
			continue
		var spur := neu.add_track(art)
		neu.track_set_path(spur, von.track_get_path(i))
		for b in int(schluss * 30.0) + 2:
			var zeit := minf(b / 30.0, schluss)
			var wie := smoothstep(schluss - dauer, schluss, zeit)
			if art == Animation.TYPE_ROTATION_3D:
				var q := von.rotation_track_interpolate(i, zeit)
				if j >= 0:
					q = q.slerp(nach.rotation_track_interpolate(j, nach.length), wie)
				neu.rotation_track_insert_key(spur, zeit, q)
			else:
				# Am Boden bleibt er, wo er hinfällt, nur die Höhe gleicht sich an
				var o := von.position_track_interpolate(i, zeit)
				if j >= 0:
					o.y = lerpf(o.y, nach.position_track_interpolate(j, nach.length).y, wie)
				neu.position_track_insert_key(spur, zeit, o)
	return neu


## Dreht einzelne Knochen zusätzlich, am stärksten kurz nach dem Aufprall
## und senkt die Hüfte um senke Meter
static func _biege(name_: String, grad: Dictionary, senke := 0.0) -> Animation:
	var neu: Animation = _roh[name_].duplicate(true)
	for i in neu.get_track_count():
		var knochen := String(neu.track_get_path(i).get_subname(0))
		if neu.track_get_type(i) != Animation.TYPE_ROTATION_3D or not grad.has(knochen):
			continue
		var w: Vector3 = grad[knochen] * (PI / 180.0)
		var werte := []
		for b in int(neu.length * 30.0) + 2:
			var zeit := minf(b / 30.0, neu.length)
			var stark := sin(PI * pow(zeit / neu.length, 0.55))
			werte.append([zeit, neu.rotation_track_interpolate(i, zeit) * Quaternion.from_euler(w * stark)])
		while neu.track_get_key_count(i) > 0:
			neu.track_remove_key(i, 0)
		for k: Array in werte:
			neu.rotation_track_insert_key(i, k[0], k[1])
	if senke > 0.0:
		# Diese Clips bewegen die Hüfte nicht, ihre Ruhelage steht am Anfang jedes Sturzes
		var pfad := NodePath("Skeleton3D:Hips")
		var ruhe: Vector3 = _roh["umfallen_1"].position_track_interpolate(_roh["umfallen_1"].find_track(pfad, Animation.TYPE_POSITION_3D), 0.0)
		var spur := neu.add_track(Animation.TYPE_POSITION_3D)
		neu.track_set_path(spur, pfad)
		for b in int(neu.length * 30.0) + 2:
			var zeit := minf(b / 30.0, neu.length)
			neu.position_track_insert_key(spur, zeit, ruhe + Vector3.DOWN * senke * sin(PI * pow(zeit / neu.length, 0.55)))
	return neu


static func _bereite_vor(name_: String, a: Animation) -> Animation:
	for i in a.get_track_count():
		var pfad := a.track_get_path(i)
		a.track_set_path(i, NodePath("Skeleton3D:" + pfad.get_subname(0)))
		# Den Weg macht der Code, nicht die Hüfte
		if name_.begins_with("ausweichen_") and a.track_get_type(i) == Animation.TYPE_POSITION_3D:
			var erster: Vector3 = a.track_get_key_value(i, 0)
			for k in a.track_get_key_count(i):
				var w: Vector3 = a.track_get_key_value(i, k)
				a.track_set_key_value(i, k, Vector3(erster.x, w.y, erster.z))
	return a


static func gibt_es(name_: String) -> bool:
	bibliothek()
	return _roh.has(name_)


static func namen() -> Array:
	bibliothek()
	return _roh.keys()


static func laenge(name_: String) -> float:
	bibliothek()
	return _roh[name_].length


## teil: „" alles, „arme", „links" (nur der linke Arm), „oben", „ohne_arme", „ohne_links", „ohne_oben". Gibt den Namen in der Bibliothek zurück.
static func clip(name_: String, teil := "") -> String:
	var b := bibliothek()
	var ganz := name_ if teil.is_empty() else name_ + "-" + teil
	if b.has_animation(ganz):
		return ganz
	if not _roh.has(name_):
		push_error("Bewegung fehlt: " + name_)
		return clip("stehen", teil)
	var a: Animation = _roh[name_].duplicate(true)
	for i in range(a.get_track_count() - 1, -1, -1):
		var knochen := String(a.track_get_path(i).get_subname(0))
		var arm := knochen in ARME
		var oben := arm or knochen in RUMPF
		var links := knochen in LINKS
		if (teil == "links" and not links) or (teil == "ohne_links" and links) or (teil == "arme" and not arm) or (teil == "oben" and not oben) or (teil == "ohne_arme" and arm) or (teil == "ohne_oben" and oben):
			a.remove_track(i)
	b.add_animation(ganz, a)
	return ganz


static func leeren() -> void:
	_roh.clear()
	_bibliothek = null
