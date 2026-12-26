extends RefCounted
## Gesichter: Jede Figur hat alle Formen, der Ausdruck folgt der Lage, sie blinzelt, redet und schaut her.

var lauf: SceneTree


func _figur(name_: String) -> Figur:
	var f := Figur.spielfigur(name_)
	lauf.root.add_child(f)
	f.laufe(0.0)
	return f


func _schritte(f: Figur, zahl: int) -> void:
	for i in zahl:
		f.offene_zeit = 0.03
		f.rechne_skelett()


func test_alle_haben_gesicht() -> void:
	var ohne := []
	for datei in DirAccess.get_files_at("res://modelle"):
		var name_ := datei.trim_suffix(".import").trim_suffix(".glb")
		if not datei.ends_with(".glb.import") or not (name_.begins_with("gast") or name_ == "hawaiigast" or name_.begins_with("security") or name_.begins_with("roadie") or name_ in ["albrecht", "albrecht_riss", "udo", "greta", "holger", "malte", "banane", "kai", "kante", "maurice", "raucher", "spitzer", "winge"]):
			continue
		var f := _figur(name_)
		for form in Mimik.FORMEN:
			if not f.mimik.hat_gesicht() or f.mimik._netze[0].find_blend_shape_by_name(form) < 0:
				ohne.append(name_ + "/" + form)
		f.free()
	lauf.pruefe(ohne.is_empty(), "Allen Figuren fehlt keine Gesichtsform: %s" % [ohne.slice(0, 5)])


func test_ausdruck() -> void:
	var f := _figur("security_1")
	f.mimik.zeige("wuetend", 5.0)
	_schritte(f, 30)
	lauf.pruefe(f.mimik.werte.braue_zorn > 0.9 and f.mimik.werte.mund_zorn > 0.7, "Wütend zieht er die Brauen tief und fletscht die Zähne")
	var m: MeshInstance3D = f.mimik._netze[0]
	lauf.pruefe(m.get_blend_shape_value(m.find_blend_shape_by_name("braue_zorn")) > 0.9, "Das kommt im Modell an")
	f.mimik.zeige("angst", 5.0)
	_schritte(f, 30)
	lauf.pruefe(f.mimik.werte.braue_hoch > 0.9 and f.mimik.werte.braue_zorn < 0.1, "Bei Angst gehen die Brauen hoch")
	f.free()


func test_blinzeln_und_blick() -> void:
	var f := _figur("gast_01")
	var m: MeshInstance3D = f.mimik._netze[0]
	var i := m.find_blend_shape_by_name("lid_zu")
	var zu := 0
	var war := false
	for s in 400:
		_schritte(f, 1)
		var jetzt := m.get_blend_shape_value(i) > 0.6
		zu += int(jetzt and not war)
		war = jetzt
	lauf.pruefe(zu >= 1 and zu <= 12, "In 12 Sekunden blinzelt sie ein paar Mal: %d" % zu)
	var kopf := f.skelett.find_bone("Head")
	_schritte(f, 1)
	var vorher := f.skelett.get_bone_global_pose(kopf).basis.z
	f.mimik.ziel = f.global_position + Vector3(-3, 1.6, -3)
	_schritte(f, 40)
	var d := rad_to_deg(vorher.signed_angle_to(f.skelett.get_bone_global_pose(kopf).basis.z, Vector3.UP))
	lauf.pruefe(d > 25.0 and d < 65.0, "Der Kopf dreht sich zu seinem Ziel: %.0f Grad" % d)
	f.mimik.ziel = f.global_position + Vector3(0, 1.6, 5)
	_schritte(f, 60)
	d = rad_to_deg(vorher.signed_angle_to(f.skelett.get_bone_global_pose(kopf).basis.z, Vector3.UP))
	lauf.pruefe(absf(d) < 15.0, "Nach hinten verrenkt sie sich nicht: %.0f Grad" % d)
	f.free()
