class_name Fotograf
extends Node
## Macht im Hintergrund heimlich Bilder von Schandtaten für die Endabrechnung (L-PUNKT-04). Eine zweite Kamera malt ein
## einzelnes Bild, im Bildstopp nach dem Treffer fällt das nicht auf. Blitz, Verwacklung und Rauschen kommen erst beim Zeigen dazu.

const GROESSE := Vector2i(960, 720)
const SICHTFELD := 60.0
## Davon gibt es auch mehr als ein Bild
const GERN := ["flug", "tot_flasche", "tot_messer", "kotzen", "ausziehen", "feuer", "rasensprenger", "luftballon", "boss"]
const ABSTAND := 6.0
const JE_ZONE := 8
## Wo er steht, von Fistus' Blickrichtung aus in Grad
const STELLEN := [14.0, -18.0, 38.0, -42.0, 66.0, -70.0, 100.0, -105.0]
const PINKELN := ["pinkeln", "anpinkeln", "hose", "thron", "kunde_vier", "peruecken"]
## Wartet höchstens so lange auf freie Sicht oder das Ende einer Szene, in Sekunden
const GEDULD := 4.0
## Das darf nicht zwischen ihm und der Kamera stehen
const SICHT := Kaempfer.EBENE_WELT | Kaempfer.EBENE_FIGUREN

var _seit := 99.0
var _wunsch := ""
var _opfer: Node3D
var _wartet := 0.0
var _knipst := false
var _buehne: SubViewport
var _kamera: Camera3D
## Fistus mit Kopf. Der echte hat in der Ich-Sicht keinen und streckt die Arme vor die Kamera.
var _abbild: Figur
var _zustand := ""
var _haende := {}


static func ordner() -> String:
	return Spiel.ordner + "fotos/"


## Wohin das neue Bild kommt: ans Ende (Anzahl), statt eines alten (dessen Platz) oder gar nicht (-1)
static func platz_fuer(fotos: Array, zone: int, art: String) -> int:
	var hier: Array[int] = []
	var arten := {}
	var neu := true
	for i in fotos.size():
		neu = neu and fotos[i].art != art
		if int(fotos[i].zone) == zone:
			hier.append(i)
			arten[fotos[i].art] = int(arten.get(fotos[i].art, 0)) + 1
	if not neu and not art in GERN:
		return -1
	if hier.size() < JE_ZONE:
		return fotos.size()
	if not neu:
		return -1
	var oft: int = arten.values().max()
	for i in range(hier.size() - 1, -1, -1):
		if arten[fotos[hier[i]].art] == oft:
			return hier[i]
	return -1


## Die Bilder für den Schluss: aus jeder Zone mindestens eins, seltene Arten zuerst, höchstens zwei je Art, der Reihe nach
static func waehle(fotos: Array, zahl := 8) -> Array:
	var wie_oft := {}
	for f: Dictionary in fotos:
		wie_oft[f.art] = int(wie_oft.get(f.art, 0)) + 1
	var reihe := range(fotos.size())
	reihe.sort_custom(func(a: int, b: int) -> bool:
		var x: int = wie_oft[fotos[a].art]
		var y: int = wie_oft[fotos[b].art]
		return x < y if x != y else a < b)
	var drin: Array[int] = []
	var je_art := {}
	for runde in 2:
		var zonen := {}
		for i: int in reihe:
			var f: Dictionary = fotos[i]
			if drin.size() >= zahl or i in drin or int(je_art.get(f.art, 0)) >= 2 or runde == 0 and zonen.has(int(f.zone)):
				continue
			zonen[int(f.zone)] = true
			je_art[f.art] = int(je_art.get(f.art, 0)) + 1
			drin.append(i)
	drin.sort_custom(func(a: int, b: int) -> bool: return float(fotos[a].zeit) < float(fotos[b].zeit))
	return drin.map(func(i: int) -> Dictionary: return fotos[i])


static func lade(foto: Dictionary) -> Image:
	var pfad: String = ordner() + String(foto.datei).get_file()
	return Image.load_from_file(pfad) if FileAccess.file_exists(pfad) else null


## Bilder, die zu keinem Spielstand mehr gehören, etwa nach einer Niederlage. Ohne Angabe alle.
static func raeume_auf(behalte: Array = []) -> void:
	var namen := behalte.map(func(f: Dictionary) -> String: return f.datei)
	if Spiel.schreibt and DirAccess.dir_exists_absolute(ordner()):
		for d in DirAccess.get_files_at(ordner()):
			if d.get_extension() == "jpg" and not d in namen:
				DirAccess.remove_absolute(ordner() + d)


func _ready() -> void:
	name = "Fotograf"
	process_mode = Node.PROCESS_MODE_ALWAYS
	raeume_auf(Spiel.stand.fotos)
	Ereignisse.schandtat.connect(func(art: String, _ort: Vector3, opfer: Node) -> void: _merke(art, opfer))
	Ereignisse.treffer.connect(_bei_treffer)


func _bei_treffer(t: Treffer, ziel: Node) -> void:
	if ziel is Kaempfer and t.taeter == Spiel.fistus and ziel.fliegt:
		_merke("flug", ziel)


func _merke(art: String, opfer: Node) -> void:
	if _knipst or _seit < ABSTAND or not (Schandtaten.ist_art(art) or art in GERN):
		return
	if not _wunsch.is_empty() and not (art in GERN and not _wunsch in GERN):
		return
	if platz_fuer(Spiel.stand.fotos, Spiel.stand.zone, art) < 0:
		return
	_wunsch = art
	_opfer = opfer as Node3D
	_wartet = 0.0


func _process(delta: float) -> void:
	var echt := delta / maxf(Engine.time_scale, 0.05)
	_seit += echt
	if _wunsch.is_empty() or _knipst:
		return
	_wartet += echt
	if _wartet > GEDULD:
		_wunsch = ""
	elif Spiel.szene == null and not Spiel.laedt and Spiel.fistus and not Spiel.wertung.ruht:
		var stelle := _suche()
		if stelle != Transform3D():
			_knipse(stelle)


## Der erste von acht Plätzen, an dem ihn nichts verdeckt
func _suche() -> Transform3D:
	var f := Spiel.fistus
	var raum := f.get_world_3d().direct_space_state
	var brust := f.global_position + Vector3.UP * 1.25
	for grad: float in STELLEN:
		var hin := Vector3.FORWARD.rotated(Vector3.UP, f.global_rotation.y + deg_to_rad(grad))
		for weit: float in [3.3, 2.7, 2.2]:
			var hoch: float = [1.75, 1.2, 2.15, 1.45][int(absf(grad)) % 4]
			var von := f.global_position + hin * weit + Vector3.UP * hoch
			if not _frei(raum, von, f):
				continue
			var blick := brust - Vector3.UP * 0.2
			if is_instance_valid(_opfer) and _opfer.is_inside_tree():
				blick += ((_opfer.global_position + Vector3.UP - blick) * 0.35).limit_length(0.5)
			var lage := Transform3D(Basis(), von).looking_at(blick)
			return lage.rotated_local(Vector3.BACK, deg_to_rad(randf_range(4.0, 12.0) * (1.0 if randf() < 0.5 else -1.0)))
	return Transform3D()


func _frei(raum: PhysicsDirectSpaceState3D, von: Vector3, f: Fistus) -> bool:
	var weg: Array[RID] = [f.get_rid()]
	for hoch: float in [1.72, 1.2, 0.45]:
		var q := PhysicsRayQueryParameters3D.create(von, f.global_position + Vector3.UP * hoch, SICHT, weg)
		q.hit_from_inside = true
		if not raum.intersect_ray(q).is_empty():
			return false
	return true


func _baue() -> void:
	var haupt := get_viewport()
	_buehne = SubViewport.new()
	_buehne.size = GROESSE
	# Wie das Hauptbild, sonst übersetzt die Grafikkarte beim ersten Foto alles neu
	_buehne.msaa_3d = haupt.msaa_3d
	_buehne.screen_space_aa = haupt.screen_space_aa
	_buehne.use_debanding = haupt.use_debanding
	_buehne.use_hdr_2d = haupt.use_hdr_2d
	_buehne.positional_shadow_atlas_size = haupt.positional_shadow_atlas_size
	_buehne.gui_disable_input = true
	_buehne.render_target_update_mode = SubViewport.UPDATE_DISABLED
	add_child(_buehne)
	_kamera = Camera3D.new()
	_kamera.fov = SICHTFELD
	_kamera.cull_mask = Aussehen.AUSSEN
	_kamera.near = 0.1
	_kamera.far = 60.0
	_buehne.add_child(_kamera)


func _knipse(lage: Transform3D) -> void:
	_knipst = true
	var art := _wunsch
	_wunsch = ""
	_seit = 0.0
	var bild: Image = null
	if DisplayServer.get_name() != "headless":
		if _buehne == null:
			_baue()
		_kamera.global_transform = lage
		_kamera.make_current()
		var versteckt := _zeige_abbild()
		_buehne.render_target_update_mode = SubViewport.UPDATE_ONCE
		await RenderingServer.frame_post_draw
		_zeige_wieder(versteckt)
		_abbild.visible = false
		if not is_inside_tree():
			return
		bild = await _hole_bild()
		if not is_inside_tree():
			return
	_hefte_ab(art, bild)
	_knipst = false


## Ohne Typ: Was er in der Hand hatte, kann inzwischen weg sein
func _zeige_wieder(versteckt: Dictionary) -> void:
	for m: Variant in versteckt:
		if is_instance_valid(m):
			m.layers = versteckt[m]


## Lässt sich das Bild nachreichen. Wer sofort danach fragt, hält die Grafikkarte an, bis es fertig ist.
func _hole_bild() -> Image:
	var rd := RenderingServer.get_rendering_device()
	var stoff := RenderingServer.texture_get_rd_texture(_buehne.get_texture().get_rid()) if rd else RID()
	if not stoff.is_valid() or rd.texture_get_format(stoff).format != RenderingDevice.DATA_FORMAT_R8G8B8A8_UNORM:
		return _buehne.get_texture().get_image()
	var da := [PackedByteArray()]
	if rd.texture_get_data_async(stoff, 0, func(d: PackedByteArray) -> void: da[0] = d) != OK:
		return _buehne.get_texture().get_image()
	for i in 20:
		await get_tree().process_frame
		if not da[0].is_empty():
			return Image.create_from_data(GROESSE.x, GROESSE.y, false, Image.FORMAT_RGBA8, da[0])
	return null


## Einmal im Ladebildschirm, sonst hängt das erste Foto
func waerme_auf() -> void:
	if _buehne == null:
		_baue()
	_kamera.global_transform = Spiel.fistus.kamera.global_transform
	_kamera.make_current()
	_baue_abbild()
	_buehne.render_target_update_mode = SubViewport.UPDATE_ONCE


## Stellt das Abbild in Fistus' Haltung hin. Zurück: seine eigenen Netze mit ihrer Ebene, die kurz nur er selbst sieht
func _zeige_abbild() -> Dictionary:
	_baue_abbild()
	var f := Spiel.fistus
	for seite: String in ["Left", "Right"]:
		var echt := f.figur.sache_in_hand(seite)
		var nr := echt.get_instance_id() if echt else 0
		if _haende.get(seite, 0) != nr:
			_haende[seite] = nr
			_abbild.in_hand(echt.duplicate() if echt else null, seite)
	for m: GeometryInstance3D in _abbild.find_children("*", "GeometryInstance3D", true, false):
		m.layers = Aussehen.EBENE_AUSSEN
	_abbild.global_transform = f.figur.global_transform
	var s := f.figur.skelett
	var a := _abbild.skelett
	for i in mini(s.get_bone_count(), a.get_bone_count()):
		a.set_bone_pose_position(i, s.get_bone_pose_position(i))
		a.set_bone_pose_rotation(i, s.get_bone_pose_rotation(i))
	_abbild.visible = true
	var versteckt := {}
	for m: GeometryInstance3D in f.figur.find_children("*", "GeometryInstance3D", true, false):
		if m.layers != Aussehen.EBENE_ICH:
			versteckt[m] = m.layers
			m.layers = 0 if m.layers == Aussehen.EBENE_AUSSEN else Aussehen.EBENE_ICH
	return versteckt


func _baue_abbild() -> void:
	if _abbild == null:
		_abbild = Figur.spielfigur("fistus")
		add_child(_abbild)
		_abbild.process_mode = Node.PROCESS_MODE_DISABLED
		_abbild.visible = false
	var z := "%d %s" % [Spiel.koerper.stufe(), Spiel.stand.kleidung]
	if z != _zustand:
		_zustand = z
		Aussehen.wende_an(_abbild)


func _hefte_ab(art: String, bild: Image) -> void:
	var fotos: Array = Spiel.stand.fotos
	var platz := platz_fuer(fotos, Spiel.stand.zone, art)
	if platz < 0:
		return
	var zeit := float(Spiel.stand.statistik.get("spielzeit", 0.0))
	var datei := "%d_%d.jpg" % [Spiel.stand.zone, Time.get_ticks_usec()]
	if platz < fotos.size():
		fotos.remove_at(platz)
	fotos.append({"datei": datei, "art": art, "zone": Spiel.stand.zone, "zeit": zeit})
	if bild and Spiel.schreibt:
		# Packen und Schreiben dauern, das macht jemand anderes nebenher
		var pfad := ordner() + datei
		WorkerThreadPool.add_task(func() -> void:
			DirAccess.make_dir_recursive_absolute(pfad.get_base_dir())
			bild.convert(Image.FORMAT_RGB8)
			bild.save_jpg(pfad, 0.86))
