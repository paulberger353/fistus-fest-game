class_name Spiegel
extends Node3D
## Wandspiegel, der Fistus zeigt und ihm antwortet. Eine zweite Kamera rendert den Raum davor (Pflichtenheft, Kapitel 1 und 13).
## Vorn ist +z. Fistus steht darin als Abbild mit Kopf, denn sein eigener Körper hat in der Ich-Sicht keinen.

signal hat_gesprochen(satz: String)

const WEITE := 6.0
const REDET_BIS := 2.5
## Weiter weg zeichnet das Glas keine Schatten mehr, sie sind darin kaum zu sehen und kosten fast so viel wie im Raum
const SCHATTEN_BIS := 3.5
const PAUSE := 20.0
const ZWINKERT := 0.3
## Bild im Verhältnis zur Bildhöhe, je Grafikstufe
const ANTEIL := {"test": 0.25, "niedrig": 0.25, "mittel": 0.5, "hoch": 0.5}

var groesse := Vector2(1.9, 1.1)
var abbild: Figur
var laeuft := false
var _bild: SubViewport
var _kamera: Camera3D
var _glas: MeshInstance3D
var _stoff: ShaderMaterial
var _pause := 0.0
var _zwinkern := -1.0
var _lid: MeshInstance3D
var _stimme: Node3D
var _zustand := ""
var _haende := {}
## Hier rückt Fistus die Perücke zurecht, nachdem er als Udo aufgeflogen ist
var _richten: Benutzbar


static func neu(groesse_: Vector2) -> Spiegel:
	var s := Spiegel.new()
	s.groesse = groesse_
	return s


func _ready() -> void:
	_glas = MeshInstance3D.new()
	var q := QuadMesh.new()
	q.size = groesse
	_glas.mesh = q
	_glas.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_stoff = ShaderMaterial.new()
	_stoff.shader = load("res://shader/spiegel.gdshader")
	_glas.material_override = _stoff
	add_child(_glas)
	_bild = SubViewport.new()
	_bild.use_hdr_2d = true
	_bild.render_target_update_mode = SubViewport.UPDATE_DISABLED
	_bild.positional_shadow_atlas_size = 1024
	# Sonst zeichnet das zweite Bild auch, was hinter den Wänden steht
	_bild.use_occlusion_culling = true
	add_child(_bild)
	_kamera = Camera3D.new()
	_kamera.cull_mask = Aussehen.AUSSEN
	_bild.add_child(_kamera)
	_kamera.current = true
	_stoff.set_shader_parameter("bild", _bild.get_texture())
	_stimme = load("res://skripte/figuren/stimme.gd").new()
	_stimme.stimme = "fistus"
	add_child(_stimme)
	# Die Stimme kommt aus dem Gesicht im Glas, die Blase steht darüber
	_stimme.position = Vector3(0, groesse.y / 2.0 - 2.4, 0)
	_richten = Benutzbar.neu(Texte.text("wort.double_richten"), Vector3(0, 0, 0.1), _beginne_richten)
	_richten.aktiv = false
	add_child(_richten)


func _exit_tree() -> void:
	_schalte(false)


func _process(delta: float) -> void:
	_pause -= delta
	var f := Spiel.fistus
	_richten.aktiv = f != null and is_instance_valid(f) and Tarnung.zustand() == "auf" and Tarnung.traegt_alles() and global_position.distance_to(f.augen()) < REDET_BIS and kann_reden(f)
	_halte_richten(f)
	var soll := f != null and is_instance_valid(f) and _darf(f)
	if soll != laeuft:
		_schalte(soll)
	if not laeuft:
		return
	_stelle_kamera(f)
	_folge(f, delta)
	if _pause <= 0.0 and kann_reden(f):
		_rede()


## Abstand vor dem Glas, dahinter negativ
func _davor(ort: Vector3) -> float:
	return (global_transform.affine_inverse() * ort).z


func _darf(f: Fistus) -> bool:
	return Spiel.szene == null and f.figur.ich_sicht and f.is_inside_tree() and _davor(f.augen()) > 0.05 and global_position.distance_to(f.augen()) <= WEITE and _im_bild(f)


func _im_bild(f: Fistus) -> bool:
	for x: float in [-0.5, 0.0, 0.5]:
		for y: float in [-0.5, 0.5]:
			if f.kamera.is_position_in_frustum(global_transform * Vector3(x * groesse.x, y * groesse.y, 0)):
				return true
	return false


## Er antwortet nur, wenn Fistus hineinschaut und niemand hinter ihm her ist
func kann_reden(f: Fistus) -> bool:
	if global_position.distance_to(f.augen()) >= REDET_BIS or f.blick().angle_to(global_position - f.augen()) > deg_to_rad(40.0) or f.boden_zeit > 0.0:
		return false
	for k: Kaempfer in get_tree().get_nodes_in_group("figuren"):
		if k is Gegner and (k as Gegner).wuetend and not k.liegt and k.global_position.distance_to(global_position) < 14.0:
			return false
	return true


func _rede() -> void:
	_pause = PAUSE
	_zwinkern = 0.7
	var satz := Texte.zufall("spiegel.%d" % clampi(Spiel.koerper.stufe(), 1, 4))
	if Tarnung.gilt() and not Spiel.stand.merker.get("double_spiegel", false):
		Spiel.stand.merker["double_spiegel"] = true
		satz = Texte.text("double.spiegel")
	Ereignisse.sprechblase.emit(_stimme, satz, 0.0)
	hat_gesprochen.emit(satz)


## Halten, sonst rutscht sie gleich wieder
func _beginne_richten() -> void:
	var f := Spiel.fistus
	if not f.ist_frei():
		return
	var dauer := Werte.zahl("zonen", "tarnung.richten")
	f.figur.spiele("benutzen", dauer + 0.1, "arme")
	f.beginne("richten", dauer, 1.0, func() -> void: Spiel.zone.tarnung.richte(), 0.0)


func _halte_richten(f: Fistus) -> void:
	if f and is_instance_valid(f) and f.handlung.get("name", "") == "richten" and not Input.is_action_pressed("benutzen"):
		f.brich_ab()


func zwinkert() -> bool:
	return _zwinkern >= 0.0 and _zwinkern < ZWINKERT


func _schalte(an: bool) -> void:
	laeuft = an
	if _bild:
		_bild.render_target_update_mode = SubViewport.UPDATE_ALWAYS if an else SubViewport.UPDATE_DISABLED
		_stoff.set_shader_parameter("an", 1.0 if an else 0.0)
	var f := Spiel.fistus
	if f and is_instance_valid(f) and f.figur:
		_verstecke(f.figur, an)
	if abbild:
		abbild.visible = an
	if an:
		if _kamera.environment == null and Spiel.zone and Spiel.zone.umwelt:
			var u: Environment = Spiel.zone.umwelt.duplicate()
			u.tonemap_mode = Environment.TONE_MAPPER_LINEAR
			u.tonemap_exposure = 1.0
			u.glow_enabled = false
			u.volumetric_fog_enabled = false
			u.ssao_enabled = false
			u.adjustment_enabled = false
			_kamera.environment = u
		var hoch: float = get_viewport().get_visible_rect().size.y * ANTEIL.get(Einstellungen.werte.grafikstufe, 0.5)
		_bild.size = Vector2i(maxi(32, int(hoch * groesse.x / groesse.y)), maxi(32, int(hoch)))


## Solange der Spiegel läuft, sieht nur Fistus' eigene Kamera seinen kopflosen Körper
func _verstecke(figur: Figur, ja: bool) -> void:
	for m: Node in figur.find_children("*", "GeometryInstance3D", true, false):
		if ja and not m.has_meta("ebene") and not m.layers & Aussehen.EBENE_ICH:
			m.set_meta("ebene", m.layers)
			m.layers = Aussehen.EBENE_ICH if m.layers != Aussehen.EBENE_AUSSEN else 0
		elif not ja and m.has_meta("ebene"):
			m.layers = m.get_meta("ebene")
			m.remove_meta("ebene")


func _stelle_kamera(f: Fistus) -> void:
	var auge := global_transform.affine_inverse() * f.augen()
	var weg := maxf(auge.z, 0.06)
	_kamera.global_transform = global_transform * Transform3D(Basis(Vector3.UP, PI), Vector3(auge.x, auge.y, -weg))
	# Die Kamera schaut aus dem Glas heraus, ihr Rechts ist im Spiegel links
	var grenze := SCHATTEN_BIS + (0.3 if _bild.positional_shadow_atlas_size > 0 else 0.0)
	var schatten := 1024 if auge.length() < grenze else 0
	if _bild.positional_shadow_atlas_size != schatten:
		_bild.positional_shadow_atlas_size = schatten
	_kamera.set_frustum(groesse.y, Vector2(auge.x, -auge.y), weg, 14.0)


func _folge(f: Fistus, delta: float) -> void:
	var z := "%d %s" % [Spiel.koerper.stufe(), Spiel.stand.kleidung]
	if abbild == null:
		abbild = Figur.spielfigur("fistus")
		add_child(abbild)
		abbild.top_level = true
		abbild.process_mode = Node.PROCESS_MODE_DISABLED
	if z != _zustand:
		_zustand = z
		Aussehen.wende_an(abbild)
		_baue_lid()
		_auf_ebene()
	abbild.global_transform = f.figur.global_transform
	Aussehen.kippe_peruecke(abbild.skelett, Tarnung.schraege())
	_spiegle_haende(f)
	var s := f.figur.skelett
	var a := abbild.skelett
	for i in mini(s.get_bone_count(), a.get_bone_count()):
		a.set_bone_pose_position(i, s.get_bone_pose_position(i))
		a.set_bone_pose_rotation(i, s.get_bone_pose_rotation(i))
	# Sein Kopf schaut dorthin, wohin Fistus schaut
	var kopf := a.find_bone("Head")
	a.set_bone_pose_scale(kopf, Vector3.ONE)
	a.set_bone_pose_scale(a.find_bone("Neck"), Vector3.ONE)
	if _zwinkern >= 0.0:
		_zwinkern -= delta
	if _lid:
		_lid.visible = zwinkert()


## Was er in der Hand hält, hält auch das Abbild
func _spiegle_haende(f: Fistus) -> void:
	for seite: String in ["Left", "Right"]:
		var echt := f.figur.sache_in_hand(seite)
		var nr := echt.get_instance_id() if echt else 0
		if _haende.get(seite, 0) == nr:
			continue
		_haende[seite] = nr
		abbild.in_hand(echt.duplicate() if echt else null, seite)
		_auf_ebene()


func _auf_ebene() -> void:
	for m: Node in abbild.find_children("*", "GeometryInstance3D", true, false):
		m.layers = Aussehen.EBENE_AUSSEN


## Ein Augenlid, das nur beim Zwinkern da ist. Die Köpfe haben keins zum Schließen.
func _baue_lid() -> void:
	if _lid:
		_lid.get_parent().queue_free()
	var b := BoneAttachment3D.new()
	b.bone_name = "Head"
	abbild.skelett.add_child(b)
	_lid = MeshInstance3D.new()
	var kugel := SphereMesh.new()
	kugel.radius = 0.045
	kugel.height = 0.09
	kugel.radial_segments = 10
	kugel.rings = 5
	kugel.material = Bau.farbe(Color("#dba487"))
	_lid.mesh = kugel
	_lid.visible = false
	b.add_child(_lid)
	var ruhe := abbild.skelett.get_bone_global_rest(abbild.skelett.find_bone("Head"))
	_lid.transform = ruhe.affine_inverse() * Transform3D(Basis(), Vector3(0.0525, 1.752, 0.104))
