class_name Bewegungen
## Gemeinsame Bibliothek aller Bewegungen. Jeder Clip kann in Teilen laufen: Der eine
## AnimationPlayer bewegt die Beine, der andere Arme oder Oberkörper, sie teilen sich nie einen Knochen.

const DATEIEN := ["bewegung_1", "bewegung_2", "bewegung_3", "bewegung_4", "bewegung_unfug", "bewegung_leute"]
const ARME := ["LeftShoulder", "LeftUpperArm", "LeftLowerArm", "LeftHand", "RightShoulder", "RightUpperArm", "RightLowerArm", "RightHand"]
const RUMPF := ["Spine", "Chest", "UpperChest", "Neck", "Head"]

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
	return _bibliothek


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


## teil: „" alles, „arme", „oben", „ohne_arme", „ohne_oben". Gibt den Namen in der Bibliothek zurück.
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
		if (teil == "arme" and not arm) or (teil == "oben" and not oben) or (teil == "ohne_arme" and arm) or (teil == "ohne_oben" and oben):
			a.remove_track(i)
	b.add_animation(ganz, a)
	return ganz


static func leeren() -> void:
	_roh.clear()
	_bibliothek = null
