class_name Entkleidung
## Trennt Kleidung und Mensch. Kopf und Hände der Figur bleiben, wie sie sind. Oberteil, Hose oder Rock und Schuhe werden
## eigene Netze an denselben Knochen, darunter kommt ein geschlossener Körper im passenden Körperbau zum Vorschein
## (modelle/waesche_*.glb). Die Unterwäsche liegt als enge zweite Schicht darauf und biegt sich genau wie die Haut darunter.
## Brust, Schritt und Po sind bei jeder Art ganz bedeckt.

const HAUT := Color("#d9a07a")
## Stoffklassen aus quellen/fein.py
const K_METALL := 1
const K_LEDER := 3
const K_STOFF := 4
const K_HAUT := 5
const K_GUMMI := 9
## Welcher Körper unter welcher Figur steckt
const KOERPER := {
	"gast_01": "f_normal", "gast_02": "f_duenn", "gast_03": "m_dick", "gast_04": "f_normal", "gast_05": "m_normal", "gast_06": "f_dick",
	"gast_07": "m_bauch", "gast_08": "m_duenn", "gast_09": "f_normal", "gast_10": "f_duenn", "gast_11": "m_dick", "gast_12": "m_bauch",
	"gast_13": "m_bauch", "gast_14": "m_normal", "gast_15": "m_normal", "gast_16": "f_dick", "gast_17": "f_normal", "gast_18": "f_duenn",
	"gast_19": "f_normal", "gast_20": "f_dick", "gast_21": "f_normal", "gast_22": "m_normal", "gast_23": "m_duenn", "gast_24": "m_dick",
	"security_1": "k_breit", "security_2": "k_breit", "security_3": "k_frau", "security_4": "k_fass", "security_5": "k_lang",
	"security_6": "k_frau", "security_7": "k_berg", "security_8": "k_breit", "security_9": "k_breit", "security_10": "k_frau",
	"security_11": "k_breit", "security_12": "k_breit", "security_13": "k_frau", "security_14": "k_lang", "kante": "k_breit", "albrecht": "k_berg",
	"raucher": "m_buckel", "spitzer": "m_normal", "greta": "f_normal", "maurice": "m_normal", "winge": "m_dick", "kai": "m_duenn", "udo": "m_dick",
	"holger": "m_duenn", "malte": "m_duenn", "banane": "m_normal", "leopold": "m_duenn", "vivi": "f_duenn", "baertiger": "m_bauch",
	"hawaiigast": "m_normal", "till": "k_lang", "paar_1": "k_lang", "paar_2": "f_normal"}
## Diese hier behalten alles an, auch am Boden. Bosse ohnehin.
const NIE := ["udo", "albrecht", "albrecht_riss", "kante", "kai", "winge", "fistus", "blondie", "maria"]
const ROCK := ["gast_06", "gast_10", "gast_18", "gast_19"]
const SCHICHT := 0.0055

## Die Wäsche. Jede Schicht: Netz, Schnitt (siehe _deckt), Farbe, dazu Muster. wer "f": nur bei Frauen.
## Oben und unten gehören immer zusammen, damit nie etwas frei bleibt.
const ARTEN := {
	"feinripp": {"schichten": [["rumpf", "hemd", "#eee9dc", {"saum": 0.945, "rippen": true}], ["rumpf", "slip", "#e6e0d0", {"bund": 0.985, "rippen": true, "streif": "#8a94a8"}], ["fuesse", "alles", "#3a3a44", {}], ["rumpf", "socke", "#3a3a44", {"hoch": 0.27, "streif": "#5a5a68"}]]},
	"lange_unterhose": {"schichten": [["rumpf", "hemd", "#ddd6c6", {"saum": 0.945}], ["rumpf", "bein", "#c9cdd0", {"bund": 1.00, "ende": 0.125, "streif": "#8f979c"}]], "zier": [["knopf", "#6a5a4a", 1, 0.0, 0.93], ["knopf", "#6a5a4a", 1, 0.0, 0.90], ["flicken", "#a8553a", 1, 0.115, 0.50], ["flicken", "#5f7f5a", -1, -0.10, 0.86]]},
	"flicken": {"schichten": [["rumpf", "hemd", "#e2d8c0", {"saum": 0.94}], ["rumpf", "slip", "#93bfb0", {"bund": 1.03, "tief": 0.03, "streif": "#5f9080"}], ["fuesse", "alles", "#8a6a4a", {}], ["rumpf", "socke", "#8a6a4a", {"hoch": 0.17, "streif": "#6a4e34"}]], "zier": [["flicken", "#5f86a8", 1, 0.075, 0.935], ["flicken", "#d6a552", -1, 0.085, 0.90], ["flicken", "#7f9a5a", -1, -0.07, 0.955], ["flicken", "#c46a4a", 1, -0.06, 1.20]]},
	"herzen": {"schichten": [["rumpf", "hemd", "#f2eee6", {"saum": 1.055}], ["rumpf", "bein", "#f2c4d0", {"bund": 0.985, "ende": 0.655, "weit": 0.004, "streif": "#c4283a"}]], "muster": ["herz", 0.67, 0.96]},
	"enten": {"schichten": [["rumpf", "hemd", "#e8dfb8", {"saum": 0.945}], ["rumpf", "bein", "#8fc4d8", {"bund": 0.985, "ende": 0.655, "weit": 0.004, "streif": "#4f8aa4"}], ["fuesse", "alles", "#f2c83a", {}], ["rumpf", "socke", "#f2c83a", {"hoch": 0.20, "streif": "#d89c25"}]], "muster": ["ente", 0.67, 0.96]},
	"bananen": {"schichten": [["rumpf", "shirt", "#cfd4c4", {"saum": 0.95, "hals": "#8a937a"}], ["arme", "aermel", "#cfd4c4", {"lang": 0.12, "streif": "#8a937a"}], ["rumpf", "bein", "#78b088", {"bund": 0.985, "ende": 0.62, "weit": 0.004, "streif": "#4f7f5e"}]], "muster": ["banane", 0.64, 0.96]},
	"bh": {"wer": "f", "schichten": [["rumpf", "bh", "#3f7f88", {"streif": "#2c5c64"}], ["rumpf", "slip", "#3f7f88", {"bund": 1.045, "tief": 0.035, "streif": "#2c5c64"}]], "muster": ["punkt", 0.86, 1.02]},
	"ringelbody": {"schichten": [["rumpf", "einteiler", "#f0ead8", {"ende": 0.60, "ringel": "#c4342e"}], ["arme", "aermel", "#f0ead8", {"lang": 0.12, "ringel": "#c4342e"}]]},
	"superheld": {"schichten": [["rumpf", "einteiler", "#3a62b0", {"ende": 0.10}], ["arme", "aermel", "#3a62b0", {"lang": 0.44, "streif": "#c4283a"}], ["rumpf", "slip", "#c4283a", {"bund": 0.965, "drauf": true, "streif": "#f2c83a"}], ["fuesse", "alles", "#c4283a", {}], ["rumpf", "socke", "#c4283a", {"hoch": 0.32, "drauf": true, "streif": "#f2c83a"}]], "zier": [["emblem", "#f2c83a", 1, 0.0, 1.27]]},
	"strampler": {"schichten": [["rumpf", "einteiler", "#b8453c", {"ende": 0.12, "streif": "#8a2f2a"}], ["arme", "aermel", "#b8453c", {"lang": 0.45, "streif": "#8a2f2a"}]], "zier": [["klappe", "#6e231e", -1, 0.0, 0.93], ["knopf", "#f0e6d0", -1, 0.085, 0.985], ["knopf", "#f0e6d0", -1, -0.085, 0.985], ["knopf", "#f0e6d0", 1, 0.0, 1.38], ["knopf", "#f0e6d0", 1, 0.0, 1.30], ["knopf", "#f0e6d0", 1, 0.0, 1.22], ["knopf", "#f0e6d0", 1, 0.0, 1.14], ["knopf", "#f0e6d0", 1, 0.0, 1.06], ["knopf", "#f0e6d0", 1, 0.0, 0.98]]},
	"blumen": {"schichten": [["rumpf", "shirt", "#cdbfe0", {"saum": 0.95, "hals": "#f2eee6"}], ["rumpf", "bein", "#cdbfe0", {"bund": 1.04, "ende": 0.44, "weit": 0.007, "streif": "#f2eee6"}]], "muster": ["blume", 0.47, 1.40]},
}
## Vielecke der Muster (x nach links, y nach oben), 1 ist ein halbes Muster hoch
const MUSTER := {
	"herz": [["#c4283a", [Vector2(0, -1), Vector2(0.95, 0.15), Vector2(0.85, 0.75), Vector2(0.4, 0.95), Vector2(0, 0.55), Vector2(-0.4, 0.95), Vector2(-0.85, 0.75), Vector2(-0.95, 0.15)]]],
	"ente": [["#f2c83a", [Vector2(-0.9, 0.1), Vector2(-0.6, -0.55), Vector2(0.4, -0.6), Vector2(0.75, -0.1), Vector2(0.2, 0.15)]],
		["#f2c83a", [Vector2(0.15, 0.1), Vector2(0.65, 0.05), Vector2(0.8, 0.55), Vector2(0.45, 0.85), Vector2(0.1, 0.55)]], ["#e87a28", [Vector2(0.72, 0.3), Vector2(1.15, 0.36), Vector2(0.75, 0.55)]]],
	"banane": [["#f2cf3a", [Vector2(-0.95, 0.45), Vector2(-0.55, -0.35), Vector2(0.1, -0.65), Vector2(0.9, -0.4), Vector2(0.2, -0.15), Vector2(-0.35, 0.2)]], ["#5a3a1c", [Vector2(-1.05, 0.75), Vector2(-0.95, 0.4), Vector2(-0.75, 0.5)]]],
	"punkt": [["#f6ece0", [Vector2(0.45, 0), Vector2(0.32, 0.32), Vector2(0, 0.45), Vector2(-0.32, 0.32), Vector2(-0.45, 0), Vector2(-0.32, -0.32), Vector2(0, -0.45), Vector2(0.32, -0.32)]]],
	"blume": [["#f2eee6", [Vector2(0, 0.8), Vector2(-0.25, 0.25), Vector2(-0.8, 0.2), Vector2(-0.35, -0.15), Vector2(-0.5, -0.7), Vector2(0, -0.4), Vector2(0.5, -0.7), Vector2(0.35, -0.15), Vector2(0.8, 0.2), Vector2(0.25, 0.25)]], ["#e8b03a", [Vector2(0.2, 0), Vector2(0, 0.2), Vector2(-0.2, 0), Vector2(0, -0.2)]]],
	"knopf": [["", [Vector2(0.4, 0), Vector2(0.28, 0.28), Vector2(0, 0.4), Vector2(-0.28, 0.28), Vector2(-0.4, 0), Vector2(-0.28, -0.28), Vector2(0, -0.4), Vector2(0.28, -0.28)]]],
	"flicken": [["", [Vector2(1.05, 0.9), Vector2(-0.95, 1.0), Vector2(-1.05, -0.85), Vector2(0.9, -1.0)]], ["#f0e6d0", [Vector2(0.75, 0.72), Vector2(0.75, 0.62), Vector2(-0.7, 0.70), Vector2(-0.7, 0.80)]], ["#f0e6d0", [Vector2(0.7, -0.78), Vector2(0.7, -0.68), Vector2(-0.75, -0.60), Vector2(-0.75, -0.70)]]],
	"emblem": [["", [Vector2(2.0, 1.3), Vector2(0, 1.6), Vector2(-2.0, 1.3), Vector2(-1.7, -0.3), Vector2(0, -2.0), Vector2(1.7, -0.3)]], ["#c4283a", [Vector2(0.7, 1.2), Vector2(-0.5, 1.2), Vector2(-0.8, -0.2), Vector2(-0.1, -0.2), Vector2(-0.4, -1.5), Vector2(0.8, 0.3), Vector2(0.15, 0.3)]]],
	"klappe": [["", [Vector2(3.4, 1.9), Vector2(-3.4, 1.9), Vector2(-3.4, 1.65), Vector2(3.4, 1.65)]], ["", [Vector2(3.4, 1.9), Vector2(3.15, 1.9), Vector2(3.0, -2.4), Vector2(3.25, -2.4)]], ["", [Vector2(-3.4, 1.9), Vector2(-3.15, 1.9), Vector2(-3.0, -2.4), Vector2(-3.25, -2.4)]]],
}
const MUSTER_GROSS := 0.030
## Längste Kante eines Zeichens, bevor es geteilt wird
const STUECK := 0.022

## WEG: nackte Haut der alten Figur, die verschwindet, sobald der Körper darunter zu sehen ist
enum Teil { BLEIBT, OBEN, UNTEN, SCHUHE, WEG_OBEN, WEG_UNTEN, WEG_SCHUHE, SCHUH_RECHTS }

static var _netze := {}
static var _riegel := Mutex.new()


## Die Modelldatei, aus der eine Figur stammt
static func modell(figur: Figur) -> String:
	return figur.get_child(0).scene_file_path.get_file().get_basename()


static func geht(figur: Figur) -> bool:
	return figur != null and not modell(figur) in NIE


static func ist_frau(modell_: String) -> bool:
	return koerper(modell_).begins_with("f_") or koerper(modell_) == "k_frau"


static func koerper(modell_: String) -> String:
	return KOERPER.get(modell_, "k_fass" if modell_.begins_with("roadie") else "m_normal")


## Alle Arten, die dieser Figur passen
static func arten(modell_: String) -> Array:
	return ARTEN.keys().filter(func(a: String) -> bool: return not ARTEN[a].has("wer") or ist_frau(modell_))


## Zieht die Figur auf der Stelle ganz aus.
static func zieh_aus(figur: Figur, art: String) -> void:
	var g := Garderobe.neu(figur, art)
	g.warte()
	for t: int in [Teil.SCHUHE, Teil.SCHUH_RECHTS, Teil.OBEN, Teil.UNTEN]:
		var stueck := g.nimm(t)
		if stueck:
			stueck.queue_free()


## Was eine Figur trägt, in Stücke zerlegt. Gerechnet wird nebenher, warte() holt das Ergebnis ab.
class Garderobe:
	var figur: Figur
	var art := ""
	var bau := ""
	var frau := false
	## Stück -> MeshInstance3D, solange es noch an ihm ist
	var stuecke := {}
	var haut := HAUT
	var farbe_unten := Color("#3a3f55")
	## Woran die Bewegung hängt: „lang", „kurz" oder „ohne" für die Ärmel, „hose", „kurz" oder „rock" für unten
	var aermel := "lang"
	var unten := "hose"
	var _auftrag := -1
	var _roh := []
	var _teile := []
	var _schichten := {}
	var _koerper := {}
	var _haut_da := {}
	var _fertig := false

	static func neu(figur_: Figur, art_: String) -> Garderobe:
		var g := Garderobe.new()
		g.figur = figur_
		g.art = art_
		var name_ := Entkleidung.modell(figur_)
		g.bau = Entkleidung.koerper(name_)
		g.frau = Entkleidung.ist_frau(name_)
		g.unten = "rock" if name_ in ROCK else "hose"
		# Netze holt nur der Hauptfaden, gerechnet wird nebenher
		for m: MeshInstance3D in figur_.skelett.find_children("*", "MeshInstance3D", true, false):
			if m.skin == null or not m.get_parent() is Skeleton3D:
				continue
			var namen := {}
			for i in m.skin.get_bind_count():
				var n := String(m.skin.get_bind_name(i))
				namen[i] = n if not n.is_empty() else figur_.skelett.get_bone_name(m.skin.get_bind_bone(i))
			for s in m.mesh.get_surface_count():
				g._roh.append([m, s, m.mesh.surface_get_arrays(s), namen])
		var szene: Node = load("res://modelle/waesche_%s.glb" % g.bau).instantiate()
		var sk: Skeleton3D = szene.find_children("*", "Skeleton3D", true, false)[0]
		for m: MeshInstance3D in sk.find_children("*", "MeshInstance3D", true, false):
			g._koerper[String(m.name).get_slice("_", 0)] = {"netz": m.mesh, "skin": m.skin, "felder": m.mesh.surface_get_arrays(0), "schulter": sk.get_bone_global_rest(sk.find_bone("LeftUpperArm")).origin.x}
		szene.free()
		g._haende = [figur_.skelett.get_bone_global_rest(figur_.skelett.find_bone("LeftHand")).origin.x]
		g._auftrag = WorkerThreadPool.add_task(g._rechne)
		return g

	var _haende := []

	func fertig() -> bool:
		return _fertig or WorkerThreadPool.is_task_completed(_auftrag)

	## Nur das Ende der Rechnung abwarten, ohne etwas umzuhängen
	func warte_nur() -> void:
		if not _fertig:
			WorkerThreadPool.wait_for_task_completion(_auftrag)
			_fertig = true

	## Setzt die Stücke als eigene Netze an die Figur. Zu sehen ist danach dasselbe wie vorher.
	func warte() -> void:
		if _fertig:
			return
		WorkerThreadPool.wait_for_task_completion(_auftrag)
		_fertig = true
		var je_netz := {}
		for i in _roh.size():
			var m: MeshInstance3D = _roh[i][0]
			if not je_netz.has(m):
				je_netz[m] = {}
			je_netz[m][_roh[i][1]] = i
		for m: MeshInstance3D in je_netz:
			var alt := m.mesh as ArrayMesh
			var rest := ArrayMesh.new()
			rest.blend_shape_mode = alt.blend_shape_mode
			for i in alt.get_blend_shape_count():
				rest.add_blend_shape(alt.get_blend_shape_name(i))
			for s: int in je_netz[m]:
				var t: Dictionary = _teile[je_netz[m][s]]
				var stoff := alt.surface_get_material(s)
				if not (t[Teil.BLEIBT] as PackedInt32Array).is_empty():
					var felder: Array = (_roh[je_netz[m][s]][2] as Array).duplicate()
					felder[Mesh.ARRAY_INDEX] = t[Teil.BLEIBT]
					rest.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, felder, alt.surface_get_blend_shape_arrays(s))
					rest.surface_set_material(rest.get_surface_count() - 1, stoff)
				for teil: int in t:
					if teil == Teil.BLEIBT or (t[teil] is Array and t[teil].is_empty()) or t[teil] is PackedInt32Array:
						continue
					var netz: MeshInstance3D = stuecke.get(teil)
					if netz == null:
						netz = MeshInstance3D.new()
						netz.name = "Stueck%d" % teil
						netz.mesh = ArrayMesh.new()
						netz.skin = m.skin
						netz.layers = m.layers
						netz.cast_shadow = m.cast_shadow
						stuecke[teil] = netz
						_uebernimm(m, netz)
					var am := netz.mesh as ArrayMesh
					am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, t[teil])
					am.surface_set_material(am.get_surface_count() - 1, stoff)
			_haengen_um(m, rest)
		for teil: int in stuecke:
			var netz: MeshInstance3D = stuecke[teil]
			figur.skelett.add_child(netz)
			netz.skeleton = NodePath("..")
			Materialien.anwenden(netz)

	## Der Rest behält Formen und Farben, die Mimik setzt ihre Werte in jedem Bild neu
	func _haengen_um(m: MeshInstance3D, rest: ArrayMesh) -> void:
		var toenung: Variant = m.get_instance_shader_parameter("toenung")
		var hemd: Variant = m.get_instance_shader_parameter("hemd")
		m.mesh = rest
		Materialien.anwenden(m)
		if toenung != null:
			m.set_instance_shader_parameter("toenung", toenung)
		if hemd != null:
			m.set_instance_shader_parameter("hemd", hemd)

	func _uebernimm(von: MeshInstance3D, zu: MeshInstance3D) -> void:
		for n: String in ["toenung", "hemd"]:
			var wert: Variant = von.get_instance_shader_parameter(n)
			if wert != null:
				zu.set_instance_shader_parameter(n, wert)

	## Nimmt ein Stück ab und zeigt, was darunter ist. Das Stück selbst gehört danach dem Aufrufer, null heißt: trug er nicht.
	func nimm(teil: int) -> MeshInstance3D:
		warte()
		match teil:
			Teil.SCHUHE:
				_zeige("fuesse")
			Teil.OBEN:
				_zeige("rumpf")
				_zeige("arme")
			Teil.UNTEN:
				_zeige("rumpf")
		var nackt: int = {Teil.OBEN: Teil.WEG_OBEN, Teil.UNTEN: Teil.WEG_UNTEN}.get(teil, Teil.WEG_SCHUHE)
		if stuecke.has(nackt):
			stuecke[nackt].queue_free()
			stuecke.erase(nackt)
		var s: MeshInstance3D = stuecke.get(teil)
		stuecke.erase(teil)
		return s

	func _zeige(netz: String) -> void:
		if _haut_da.has(netz):
			return
		_haut_da[netz] = true
		var k: Dictionary = _koerper[netz]
		var h := _haenge(k.netz, k.skin, "Haut_" + netz)
		h.set_instance_shader_parameter("toenung", haut.linear_to_srgb())
		if _schichten.has(netz):
			var stoff := ArrayMesh.new()
			stoff.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, _schichten[netz])
			_haenge(stoff, k.skin, "Waesche_" + netz)

	func _haenge(netz: Mesh, skin: Skin, name_: String) -> MeshInstance3D:
		var m := MeshInstance3D.new()
		m.name = name_
		m.mesh = netz
		m.skin = skin
		m.set_meta("waesche", art)
		figur.skelett.add_child(m)
		m.skeleton = NodePath("..")
		Materialien.anwenden(m)
		return m

	# --- Nebenher -------------------------------------------------------------

	func _rechne() -> void:
		for r: Array in _roh:
			_teile.append(_zerlege(r[2], r[3]))
		var kennung := bau + "/" + art
		Entkleidung._riegel.lock()
		var da: Dictionary = Entkleidung._netze.get(kennung, {})
		Entkleidung._riegel.unlock()
		if da.is_empty():
			da = Schneiderei.new(_koerper, frau).naehe(art)
			Entkleidung._riegel.lock()
			Entkleidung._netze[kennung] = da
			Entkleidung._riegel.unlock()
		_schichten = da

	## Verteilt die Dreiecke eines Netzes auf Kopf und Hände, Oberteil, Hose oder Rock und Schuhe
	func _zerlege(f: Array, namen: Dictionary) -> Dictionary:
		var ecken: PackedVector3Array = f[Mesh.ARRAY_VERTEX]
		var farben: PackedColorArray = f[Mesh.ARRAY_COLOR] if f[Mesh.ARRAY_COLOR] else PackedColorArray()
		var uv: PackedVector2Array = f[Mesh.ARRAY_TEX_UV] if f[Mesh.ARRAY_TEX_UV] else PackedVector2Array()
		var knochen: PackedInt32Array = f[Mesh.ARRAY_BONES]
		var gewichte: PackedFloat32Array = f[Mesh.ARRAY_WEIGHTS]
		var je := knochen.size() / ecken.size()
		var reihen: PackedInt32Array = f[Mesh.ARRAY_INDEX] if f[Mesh.ARRAY_INDEX] else PackedInt32Array(range(ecken.size()))
		var kurz := {}
		for k: int in namen:
			kurz[k] = (namen[k] as String).trim_prefix("Left").trim_prefix("Right")
		var ort: Array[String] = []
		ort.resize(ecken.size())
		for i in ecken.size():
			var b := i * je
			for k in range(b + 1, b + je):
				if gewichte[k] > gewichte[b]:
					b = k
			ort[i] = kurz[knochen[b]]
		var brust := {}
		var bein := {}
		var kopf := {}
		var hand := {}
		# Stoff und Haut am Ober- und Unterarm
		var arm := [0.0, 0.0, 0.0, 0.0]
		for i in range(0, reihen.size(), 3):
			var e := reihen[i]
			var gross := (ecken[reihen[i + 1]] - ecken[e]).cross(ecken[reihen[i + 2]] - ecken[e]).length()
			var w: Color = farben[e] if e < farben.size() else Color.WHITE
			var klasse := int(uv[e].y - 2.5) if e < uv.size() and uv[e].y > 2.5 else 0
			match ort[e]:
				"Chest", "UpperChest", "Spine":
					brust[w] = brust.get(w, 0.0) + gross
				"UpperLeg", "LowerLeg":
					if klasse != K_HAUT and klasse != K_LEDER and klasse != K_GUMMI:
						bein[w] = bein.get(w, 0.0) + gross
				"Hand":
					if klasse == K_HAUT:
						hand[w] = hand.get(w, 0.0) + gross
				"Head":
					if klasse == K_HAUT:
						kopf[w] = kopf.get(w, 0.0) + gross
				"UpperArm", "LowerArm":
					arm[(0 if ort[e] == "UpperArm" else 2) + int(klasse == K_HAUT)] += gross
		var hose := Color(-1, 0, 0)
		if not bein.is_empty():
			hose = _haeufigste(bein)
			farbe_unten = hose
		# Die Hände verraten die Hautfarbe, am Kopf mischen Bart und rote Nasen mit. Unter Handschuhen bleibt nur der Kopf
		if _roh[0][2] == f and not (hand.is_empty() and kopf.is_empty()):
			haut = _haeufigste(kopf if hand.is_empty() else hand)
		if _roh[0][2] == f:
			aermel = "lang" if arm[2] > arm[3] * 0.7 else "kurz" if arm[0] > arm[1] * 0.35 else "ohne"
		var wohin := PackedByteArray()
		var tiefste := 9.0
		for i in range(0, reihen.size(), 3):
			var e := reihen[i]
			var m := (ecken[e] + ecken[reihen[i + 1]] + ecken[reihen[i + 2]]) / 3.0
			var w: Color = farben[e] if e < farben.size() else Color.WHITE
			var klasse := int(uv[e].y - 2.5) if e < uv.size() and uv[e].y > 2.5 else 0
			var t := Teil.OBEN
			match ort[e]:
				"Head":
					t = Teil.BLEIBT
				"Hand":
					t = Teil.BLEIBT if absf(m.x) > _haende[0] + (0.035 if klasse == K_STOFF else -0.012) else Teil.OBEN
				"Neck":
					t = Teil.WEG_OBEN if klasse == K_HAUT else Teil.OBEN
				"Foot", "Toes":
					t = Teil.WEG_SCHUHE if klasse == K_HAUT else Teil.SCHUHE
				"UpperLeg", "LowerLeg":
					t = Teil.WEG_UNTEN if klasse == K_HAUT else Teil.SCHUHE if ort[e] == "LowerLeg" and m.y < 0.36 and klasse in [K_LEDER, K_GUMMI] else Teil.UNTEN
					if t == Teil.UNTEN and not _gleich(w, hose):
						if m.y < 0.36:
							t = Teil.SCHUHE  # Socken gehen mit den Schuhen
						elif w.a < 0.5 or brust.has(w):
							t = Teil.OBEN
					if t == Teil.UNTEN:
						tiefste = minf(tiefste, m.y)
				"Hips":
					if klasse == K_HAUT:
						t = Teil.WEG_OBEN if m.y > 0.94 else Teil.WEG_UNTEN
					elif _gleich(w, hose) or w.a > 0.5 and not brust.has(w):
						t = Teil.UNTEN
				_:
					if klasse == K_HAUT:
						t = Teil.WEG_OBEN
			if t == Teil.SCHUHE and m.x < 0.0:
				t = Teil.SCHUH_RECHTS
			wohin.append(t)
		if unten == "hose" and _roh[0][2] == f and tiefste > 0.30:
			unten = "kurz"
		var aus := {}
		for t in Teil.size():
			var liste := PackedInt32Array()
			for i in wohin.size():
				if wohin[i] == t:
					liste.append(reihen[i * 3])
					liste.append(reihen[i * 3 + 1])
					liste.append(reihen[i * 3 + 2])
			aus[t] = liste if t == Teil.BLEIBT or liste.is_empty() else _eng(f, liste, je)
		return aus

	static func _gleich(a: Color, b: Color) -> bool:
		return absf(a.r - b.r) + absf(a.g - b.g) + absf(a.b - b.b) < 0.006 and absf(a.a - b.a) < 0.1

	static func _haeufigste(zahl: Dictionary) -> Color:
		var bester: Variant = null
		for k: Color in zahl:
			if bester == null or zahl[k] > zahl[bester]:
				bester = k
		return bester

	## Nur die Ecken, die ein Stück braucht
	static func _eng(f: Array, reihen: PackedInt32Array, je: int) -> Array:
		var neu := {}
		var orte := PackedInt32Array()
		var nr := PackedInt32Array()
		nr.resize(reihen.size())
		for i in reihen.size():
			var e := reihen[i]
			var n: int = neu.get(e, -1)
			if n < 0:
				n = orte.size()
				neu[e] = n
				orte.append(e)
			nr[i] = n
		var aus := []
		aus.resize(Mesh.ARRAY_MAX)
		aus[Mesh.ARRAY_INDEX] = nr
		for feld: int in [Mesh.ARRAY_VERTEX, Mesh.ARRAY_NORMAL, Mesh.ARRAY_COLOR, Mesh.ARRAY_TEX_UV]:
			if not f[feld]:
				continue
			var ziel: Variant = f[feld].duplicate()
			ziel.resize(orte.size())
			for i in orte.size():
				ziel[i] = f[feld][orte[i]]
			aus[feld] = ziel
		var kn := PackedInt32Array()
		var gw := PackedFloat32Array()
		kn.resize(orte.size() * je)
		gw.resize(orte.size() * je)
		for i in orte.size():
			for k in je:
				kn[i * je + k] = f[Mesh.ARRAY_BONES][orte[i] * je + k]
				gw[i * je + k] = f[Mesh.ARRAY_WEIGHTS][orte[i] * je + k]
		aus[Mesh.ARRAY_BONES] = kn
		aus[Mesh.ARRAY_WEIGHTS] = gw
		return aus


## Näht die Unterwäsche für einen Körperbau: schneidet aus der Haut heraus, was der Stoff bedeckt, und hebt es ein paar Millimeter an.
class Schneiderei:
	const FELD := 0.03
	var _koerper: Dictionary
	var _frau := false
	var _breit := 1.0
	var _tief := 0.0
	var _normalen := {}
	var _aus := {}
	## Stoff am Rumpf nach Feldern (x, y, vorn oder hinten), darauf landen Muster und Knöpfe
	var _lage := {}

	func _init(koerper_: Dictionary, frau_: bool) -> void:
		_koerper = koerper_
		_frau = frau_
		var ecken: PackedVector3Array = koerper_.rumpf.felder[Mesh.ARRAY_VERTEX]
		var weit := 0.0
		for p in ecken:
			if p.y > 1.38 and p.y < 1.42:
				weit = maxf(weit, absf(p.x))
		_breit = weit / 0.188
		# Runde Bäuche hängen vor dem Bund
		var bauch := 0.0
		for p in ecken:
			if p.y > 1.0 and p.y < 1.1:
				bauch = maxf(bauch, p.z)
		_tief = 0.03 if bauch > 0.2 else 0.0

	func naehe(art: String) -> Dictionary:
		var a: Dictionary = ARTEN[art]
		var nr := 0
		for s: Array in a.schichten:
			nr += 1
			_schicht(s[0], s[1], Color(s[2]).srgb_to_linear(), s[3], nr)
		if a.has("muster"):
			_bemustere(a.muster[0], a.muster[1], a.muster[2])
		for z: Array in a.get("zier", []):
			_setze(z[0], z[1], z[2], z[3] * lerpf(1.0, _breit, 0.5), z[4], 1.0, 0.0)
		var fertig := {}
		for netz: String in _aus:
			var n: Dictionary = _aus[netz]
			var f := []
			f.resize(Mesh.ARRAY_MAX)
			f[Mesh.ARRAY_VERTEX] = n.v
			f[Mesh.ARRAY_NORMAL] = n.n
			f[Mesh.ARRAY_COLOR] = n.c
			f[Mesh.ARRAY_TEX_UV] = n.uv
			f[Mesh.ARRAY_BONES] = n.b
			f[Mesh.ARRAY_WEIGHTS] = n.w
			fertig[netz] = f
		return fertig

	## Wie weit ein Punkt der Haut im Stoff liegt, in Metern. Über 0 heißt bedeckt.
	func _deckt(form: String, p: Vector3, opt: Dictionary) -> float:
		var x := absf(p.x)
		var vorn := smoothstep(-0.03, 0.03, p.z)
		match form:
			"alles":
				return 1.0
			"socke":
				return opt.hoch - p.y
			"aermel":
				return opt.lang - (x - _koerper.arme.schulter)
			"slip":
				var hoch := smoothstep(0.075, 0.175, x / lerpf(1.0, _breit, 0.5))
				var kante := lerpf(0.785 + 0.040 * hoch, 0.795 + 0.062 * hoch, vorn) - float(opt.get("tief", 0.0))
				return minf(opt.bund - _tief - p.y, p.y - kante)
			"bein":
				return minf(opt.bund - _tief - p.y, p.y - opt.ende)
			"hemd":
				return minf(p.y - opt.saum + _tief, _traeger(x / _breit, p.y, vorn))
			"shirt":
				return minf(p.y - opt.saum + _tief, _halsrand(p, vorn))
			"einteiler":
				return minf(p.y - opt.ende, _halsrand(p, vorn))
			"bh":
				var q := x / _breit
				var band := minf(p.y - 1.225, 1.288 - p.y)
				var korb := minf(p.y - 1.225, 1.392 - 0.9 * maxf(q - 0.105, 0.0) - 0.028 * smoothstep(0.045, 0.0, q) - p.y) if vorn > 0.5 else -1.0
				var band_oben := minf(0.0135 - absf(q - 0.088), p.y - 1.26)
				return maxf(maxf(band, korb), band_oben)
		return -1.0

	## Unterhemd: breite Träger, vorn und hinten bis über die Brust geschlossen
	func _traeger(x: float, y: float, vorn: float) -> float:
		var hals := maxf(x - 0.062, lerpf(1.432, 1.405, vorn) + 0.35 * maxf(x - 0.03, 0.0) - y)
		var arm := 0.121 - x + 1.6 * maxf(1.365 - y, 0.0)
		return minf(hals, arm)

	func _halsrand(p: Vector3, vorn: float) -> float:
		return lerpf(1.497, 1.478, vorn) - p.y

	func _glatte_normalen(netz: String) -> Dictionary:
		if _normalen.has(netz):
			return _normalen[netz]
		var f: Array = _koerper[netz].felder
		var summe := {}
		var ecken: PackedVector3Array = f[Mesh.ARRAY_VERTEX]
		var reihen: PackedInt32Array = f[Mesh.ARRAY_INDEX]
		for i in range(0, reihen.size(), 3):
			var a := ecken[reihen[i]]
			var b := ecken[reihen[i + 1]]
			var c := ecken[reihen[i + 2]]
			var n := (c - a).cross(b - a)
			for p: Vector3 in [a, b, c]:
				var k := Vector3i((p * 4000.0).round())
				summe[k] = summe.get(k, Vector3.ZERO) + n
		for k: Vector3i in summe:
			summe[k] = (summe[k] as Vector3).normalized()
		_normalen[netz] = summe
		return summe

	func _schicht(netz: String, form: String, farbe: Color, opt: Dictionary, nr: int) -> void:
		var f: Array = _koerper[netz].felder
		var normalen := _glatte_normalen(netz)
		var ecken: PackedVector3Array = f[Mesh.ARRAY_VERTEX]
		var reihen: PackedInt32Array = f[Mesh.ARRAY_INDEX]
		var uv: PackedVector2Array = f[Mesh.ARRAY_TEX_UV]
		var knochen: PackedInt32Array = f[Mesh.ARRAY_BONES]
		var gewichte: PackedFloat32Array = f[Mesh.ARRAY_WEIGHTS]
		var je := knochen.size() / ecken.size()
		# Weiter außen liegt, was darüber getragen wird
		var hoch: float = SCHICHT + (0.0035 if form in ["slip", "bein"] or opt.get("drauf", false) else 0.0) + (0.003 if form == "socke" else 0.0)
		var rand := Color(opt.streif).srgb_to_linear() if opt.has("streif") else Color(opt.hals).srgb_to_linear() if opt.has("hals") else farbe * 0.82
		rand.a = 1.0
		var saumbreit := 0.022 if opt.has("streif") else 0.011
		for i in range(0, reihen.size(), 3):
			var v := []
			var hoechster := -9.0
			for k in 3:
				var e := reihen[i + k]
				var d := _deckt(form, ecken[e], opt)
				hoechster = maxf(hoechster, d)
				v.append({"p": ecken[e], "d": d, "n": normalen[Vector3i((ecken[e] * 4000.0).round())], "b": knochen.slice(e * je, (e + 1) * je), "w": gewichte.slice(e * je, (e + 1) * je)})
			if hoechster <= 0.0:
				continue
			var ton: float = uv[reihen[i]].x
			if opt.get("rippen", false):
				ton *= 1.05 if posmod(roundi(atan2(v[0].p.x + v[1].p.x + v[2].p.x, v[0].p.z + v[1].p.z + v[2].p.z) * 9.0), 2) == 0 else 0.93
			var ganz := _schneide(v, 0.0, true)
			_rand(netz, v, hoch, rand, opt)
			_flaeche(netz, _schneide(ganz, saumbreit, false), hoch + opt.get("weit", 0.0) * 0.4 + 0.0008, rand, 0.96)
			var mitte := _schneide(ganz, saumbreit, true)
			if mitte.is_empty():
				continue
			if opt.has("ringel"):
				_ringel(netz, mitte, hoch, farbe, Color(opt.ringel).srgb_to_linear(), ton, netz == "arme")
			else:
				_flaeche(netz, mitte, hoch + opt.get("weit", 0.0) * 0.4, farbe, ton)

	## Streifen quer zum Glied, sauber an der Kante getrennt
	func _ringel(netz: String, v: Array, hoch: float, a: Color, b: Color, ton: float, am_arm: bool) -> void:
		const BREIT := 0.046
		var wert := func(q: Dictionary) -> float: return (absf(q.p.x) if am_arm else q.p.y) / BREIT
		var von := 1e9
		var bis := -1e9
		for q: Dictionary in v:
			von = minf(von, wert.call(q))
			bis = maxf(bis, wert.call(q))
		for k in range(floori(von), floori(bis) + 1):
			var stueck := []
			for q: Dictionary in v:
				var w := q.duplicate()
				w.d = wert.call(q)
				stueck.append(w)
			stueck = _schneide(stueck, k, true)
			stueck = _schneide(stueck, k + 1.0, false)
			_flaeche(netz, stueck, hoch, a if posmod(k, 2) == 0 else b, ton)

	## Der Teil eines Vielecks, in dem d über der Grenze liegt (oder darunter)
	func _schneide(v: Array, grenze: float, drueber: bool) -> Array:
		var aus := []
		for i in v.size():
			var a: Dictionary = v[i]
			var b: Dictionary = v[(i + 1) % v.size()]
			var ia: bool = (a.d >= grenze) == drueber
			var ib: bool = (b.d >= grenze) == drueber
			if ia:
				aus.append(a)
			if ia != ib:
				# Beide Nachbarn rechnen dieselbe Kante gleich herum, sonst klafft eine Naht
				var tausch: bool = a.p > b.p
				var c := _zwischen(b, a, grenze) if tausch else _zwischen(a, b, grenze)
				aus.append(c)
		return aus if aus.size() >= 3 else []

	func _zwischen(a: Dictionary, b: Dictionary, grenze: float) -> Dictionary:
		var t: float = clampf((grenze - a.d) / (b.d - a.d), 0.0, 1.0)
		var anteile := {}
		for k in a.b.size():
			anteile[a.b[k]] = anteile.get(a.b[k], 0.0) + a.w[k] * (1.0 - t)
			anteile[b.b[k]] = anteile.get(b.b[k], 0.0) + b.w[k] * t
		var folge := anteile.keys()
		folge.sort_custom(func(x: int, y: int) -> bool: return anteile[x] > anteile[y])
		var bn := PackedInt32Array()
		var wn := PackedFloat32Array()
		var summe := 0.0
		for k in a.b.size():
			bn.append(folge[k] if k < folge.size() else 0)
			wn.append(anteile[folge[k]] if k < folge.size() else 0.0)
			summe += wn[-1]
		for k in wn.size():
			wn[k] /= summe
		return {"p": a.p.lerp(b.p, t), "d": grenze, "n": (a.n as Vector3).lerp(b.n, t).normalized(), "b": bn, "w": wn}

	## Schließt die Stoffkante zur Haut hin
	func _rand(netz: String, v: Array, hoch: float, farbe: Color, opt: Dictionary) -> void:
		var kante := []
		for i in 3:
			var a: Dictionary = v[i]
			var b: Dictionary = v[(i + 1) % 3]
			if (a.d >= 0.0) != (b.d >= 0.0):
				kante.append(_zwischen(b, a, 0.0) if a.p > b.p else _zwischen(a, b, 0.0))
		if kante.size() < 2:
			return
		hoch += opt.get("weit", 0.0) * 0.4 + 0.0008
		var innen := Vector3.ZERO
		for q: Dictionary in v:
			if q.d >= 0.0:
				innen = q.p
		var o := [_punkt(kante[0], hoch), _punkt(kante[1], hoch), _punkt(kante[1], -0.002), _punkt(kante[0], -0.002)]
		var n: Vector3 = (o[1].v - o[0].v).cross(o[2].v - o[0].v)
		if n.dot(innen - kante[0].p) < 0.0:
			o = [o[1], o[0], o[3], o[2]]
		_dreieck(netz, o[0], o[1], o[2], farbe, 0.8)
		_dreieck(netz, o[0], o[2], o[3], farbe, 0.8)

	func _punkt(q: Dictionary, hoch: float) -> Dictionary:
		return {"v": q.p + q.n * hoch, "b": q.b, "w": q.w}

	func _flaeche(netz: String, v: Array, hoch: float, farbe: Color, ton: float) -> void:
		if v.size() < 3:
			return
		var p := v.map(func(q: Dictionary) -> Dictionary: return _punkt(q, hoch))
		for k in range(1, p.size() - 1):
			_dreieck(netz, p[0], p[k], p[k + 1], farbe, ton)
			if netz == "rumpf":
				_merke([p[0], p[k], p[k + 1]])

	func _merke(d: Array) -> void:
		var a: Vector3 = d[0].v
		var b: Vector3 = d[1].v
		var c: Vector3 = d[2].v
		var seite := 1 if (c - a).cross(b - a).z > 0.0 else -1
		for x in range(floori(minf(a.x, minf(b.x, c.x)) / FELD), floori(maxf(a.x, maxf(b.x, c.x)) / FELD) + 1):
			for y in range(floori(minf(a.y, minf(b.y, c.y)) / FELD), floori(maxf(a.y, maxf(b.y, c.y)) / FELD) + 1):
				(_lage.get_or_add(Vector3i(x, y, seite), []) as Array).append(d)

	func _dreieck(netz: String, a: Dictionary, b: Dictionary, c: Dictionary, farbe: Color, ton: float) -> void:
		var n: Vector3 = (c.v - a.v).cross(b.v - a.v)
		if n.length_squared() < 1e-14:
			return
		n = n.normalized()
		if not _aus.has(netz):
			_aus[netz] = {"v": PackedVector3Array(), "n": PackedVector3Array(), "c": PackedColorArray(), "uv": PackedVector2Array(), "b": PackedInt32Array(), "w": PackedFloat32Array()}
		var z: Dictionary = _aus[netz]
		for q: Dictionary in [a, b, c]:
			z.v.append(q.v)
			z.n.append(n)
			z.c.append(farbe)
			z.uv.append(Vector2(ton, 3.0 + K_STOFF))
			z.b.append_array(q.b)
			z.w.append_array(q.w)

	## Versetzte Reihen vorn und hinten
	func _bemustere(name_: String, von: float, bis: float) -> void:
		var reihe := 0
		var y := von + 0.02
		while y < bis:
			for seite: int in [1, -1]:
				for i in range(-3, 4):
					var x := (i + (0.5 if reihe % 2 else 0.0)) * 0.076
					_setze(name_, "", seite, x, y, 0.75, 0.5 * sin(i * 2.3 + reihe * 1.7 + seite), true)
			y += 0.062
			reihe += 1

	## Legt ein Muster vorn (1) oder hinten (-1) auf den Stoff. nur_flach: nicht dort, wo sich der Stoff wegdreht
	func _setze(name_: String, farbe: String, seite: int, x: float, y: float, gross: float, dreh: float, nur_flach := false) -> void:
		if y < 1.1 and name_ != "punkt":
			y -= _tief * 0.5
		if nur_flach:
			var m := _treffer(x, y, seite)
			if m.is_empty() or (m.n as Vector3).z * seite < 0.45:
				return
		var lage := 0
		for form: Array in MUSTER[name_]:
			lage += 1
			var punkte := []
			for p: Vector2 in form[1]:
				var q := p.rotated(dreh) * MUSTER_GROSS * gross
				var t := _treffer(x + q.x, y + q.y, seite)
				if t.is_empty():
					return
				punkte.append({"v": t.v + t.n * (0.0022 + 0.0010 * lage), "b": t.b, "w": t.w})
			var ton := Color(form[0] if not form[0].is_empty() else farbe).srgb_to_linear()
			var netz2 := PackedVector2Array(form[1])
			var ecken := Geometry2D.triangulate_polygon(netz2)
			for k in range(0, ecken.size(), 3):
				var a := ecken[k]
				var b := ecken[k + 1]
				var c := ecken[k + 2]
				_teile([punkte[a], punkte[b], punkte[c]], [netz2[a], netz2[b], netz2[c]], func(q: Vector2) -> Dictionary:
					q = q.rotated(dreh) * MUSTER_GROSS * gross
					var t := _treffer(x + q.x, y + q.y, seite)
					return {} if t.is_empty() else {"v": t.v + t.n * (0.0022 + 0.0010 * lage), "b": t.b, "w": t.w}, ton, seite)

	## Große Zeichen in kleine Stücke zerlegt, die jedes für sich auf dem Stoff liegen. Sonst taucht beim Bücken der Bauch durch.
	func _teile(e: Array, q: Array, lot: Callable, ton: Color, seite: int) -> void:
		for i in 3:
			var j := (i + 1) % 3
			if (e[i].v as Vector3).distance_to(e[j].v) > STUECK and (q[i] as Vector2).distance_to(q[j]) >= maxf((q[j] as Vector2).distance_to(q[(i + 2) % 3]), (q[(i + 2) % 3] as Vector2).distance_to(q[i])):
				var m: Vector2 = (q[i] + q[j]) * 0.5
				var p: Dictionary = lot.call(m)
				if p.is_empty():
					break
				var k := (i + 2) % 3
				_teile([e[i], p, e[k]], [q[i], m, q[k]], lot, ton, seite)
				_teile([p, e[j], e[k]], [m, q[j], q[k]], lot, ton, seite)
				return
		_fein(e[0], e[1], e[2], ton, seite)

	func _fein(a: Dictionary, b: Dictionary, c: Dictionary, ton: Color, seite: int) -> void:
		if ((c.v - a.v).cross(b.v - a.v) as Vector3).z * seite < 0.0:
			var h := b
			b = c
			c = h
		_dreieck("rumpf", a, b, c, ton, 1.0)

	## Der äußerste Punkt des Stoffs an dieser Stelle, von vorn oder hinten gesehen
	func _treffer(x: float, y: float, seite: int) -> Dictionary:
		var p := Vector2(x, y)
		var bester := {}
		for d: Array in _lage.get(Vector3i(floori(x / FELD), floori(y / FELD), seite), []):
			var a: Vector3 = d[0].v
			var b: Vector3 = d[1].v
			var c: Vector3 = d[2].v
			if minf(a.y, minf(b.y, c.y)) > y or maxf(a.y, maxf(b.y, c.y)) < y or minf(a.x, minf(b.x, c.x)) > x or maxf(a.x, maxf(b.x, c.x)) < x:
				continue
			var n := (c - a).cross(b - a)
			if n.z * seite <= 0.0:
				continue
			var u := Vector2(b.x - a.x, b.y - a.y)
			var v := Vector2(c.x - a.x, c.y - a.y)
			var q := p - Vector2(a.x, a.y)
			var f := u.cross(v)
			if absf(f) < 1e-12:
				continue
			var s := q.cross(v) / f
			var t := u.cross(q) / f
			if s < -0.001 or t < -0.001 or s + t > 1.001:
				continue
			var ort := a + (b - a) * s + (c - a) * t
			if bester.is_empty() or ort.z * seite > bester.v.z * seite:
				var naeher: Dictionary = d[0] if s + t < 0.5 else d[1] if s > t else d[2]
				bester = {"v": ort, "n": n.normalized(), "b": naeher.b, "w": naeher.w}
		return bester
