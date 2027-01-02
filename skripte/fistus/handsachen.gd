class_name Handsachen
## Netze aus modelle/handsachen.glb: was Fistus vor der Kamera in der Hand hält, Schlagwaffen und Fundgerichte.
## Die Datei baut quellen/handsachen.py. Ein Netz heißt schau_<sache>, waffe_<art> oder gericht_<art>, dahinter __matt, __glas oder __hell.

const DATEI := "res://modelle/handsachen.glb"

static var _netze := {}


static func leeren() -> void:
	_netze.clear()


## Die Teile einer Sache nach Stoff: matt, glas, hell
static func netze(name_: String) -> Dictionary:
	if _netze.is_empty():
		var szene: Node = load(DATEI).instantiate()
		for k: Node in szene.get_children():
			if k is MeshInstance3D:
				var t := String(k.name).rsplit("__", true, 1)
				_netze.get_or_add(t[0], {})[t[1]] = k.mesh
		szene.free()
	if not _netze.has(name_):
		push_error("Netz fehlt: " + name_)
		return {}
	return _netze[name_]
