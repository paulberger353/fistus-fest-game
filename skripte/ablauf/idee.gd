class_name Idee
extends Zwischenszene
## Neuer Angriff: Die Zeit steht, über Fistus hängt eine Glühbirne, dazu Name und Taste.

var angriff := ""
var _birne: TextureRect
var _bild: SubViewport
var _uhr := 0.0


static func neu(angriff_: String) -> Idee:
	var i := Idee.new()
	i.angriff = angriff_
	i.kennung = "idee_" + angriff_
	i.balken = false
	i.unterbricht = false
	return i


func _spiele() -> void:
	# Ihr Text steht allein im Bild, wer gerade redet, ist so lange nicht zu lesen
	var blasen: CanvasItem = Spiel.zone.anzeige.blasen if Spiel.zone and Spiel.zone.anzeige else null
	if blasen:
		blasen.visible = false
		tree_exiting.connect(func() -> void:
			if is_instance_valid(blasen):
				blasen.visible = true)
	Ton.spiele("gluehbirne_sirrt")
	_bild = SubViewport.new()
	_bild.size = Vector2i(240, 560)
	_bild.transparent_bg = true
	_bild.own_world_3d = true
	_bild.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(_bild)
	var k := Camera3D.new()
	k.projection = Camera3D.PROJECTION_ORTHOGONAL
	k.size = 0.42
	k.position = Vector3(0, -0.02, 1)
	_bild.add_child(k)
	var b := Sache.hole_netz("gluehbirne")
	b.position.y = -0.12
	_bild.add_child(b)
	var draht := MeshInstance3D.new()
	var z := BoxMesh.new()
	z.size = Vector3(0.006, 0.3, 0.006)
	draht.mesh = z
	draht.position.y = 0.15
	_bild.add_child(draht)
	_birne = TextureRect.new()
	_birne.texture = _bild.get_texture()
	_birne.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	Flaechen.setze(_birne, Flaechen.Anker.OBEN_MITTE, 900, 0, 120, 280)
	flaeche.add_child(_birne)
	for p: Array in [[Texte.text("angriff.idee"), 28, "blase", 300, 36], [Texte.text("angriff." + angriff), 64, "titel", 336, 90],
			[Texte.tastenname_fuer(Freischaltung.TASTE[angriff]), 28, "blase", 430, 40]]:
		var l := Flaechen.text(p[0], p[1], p[2], Flaechen.GELB if p[2] == "titel" else Flaechen.HELL)
		Flaechen.setze(l, Flaechen.Anker.MITTE, 210, p[3], 1500, p[4])
		flaeche.add_child(l)


func _schritt(delta: float) -> void:
	_uhr += delta
	_birne.modulate.a = 0.45 if fmod(_uhr, 0.37) < 0.06 else 1.0
	if zeit >= Werte.zahl("kampf", "freischalten.moment"):
		ende()
