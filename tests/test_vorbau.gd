extends RefCounted
## Was der Ladebildschirm vorbaut, damit beim ersten Schluck nichts hängt

var lauf: SceneTree


## Jeder Shader des Spiels steht in der Liste. Die der Filmszenen laden mit ihrer Szene.
func test_alle_shader() -> void:
	var da: Array[String] = []
	for d in DirAccess.get_files_at("res://shader"):
		if d.get_extension() == "gdshader" and not d.begins_with("film"):
			da.append(d.get_basename())
	da.sort()
	var liste := Vorbau.SHADER.duplicate()
	liste.sort()
	lauf.pruefe(da == liste, "Fehlt oder zu viel: %s" % [da.filter(func(n: String) -> bool: return not n in liste) + liste.filter(func(n: String) -> bool: return not n in da)])


## Alles Trinkbare und Essbare wird gebaut, und was es braucht, bleibt danach liegen
func test_baut_alles() -> void:
	for art: String in Sache.ARTEN:
		if art in Waffen.ARTEN:
			# Schlagwaffen isst keiner, sie brauchen nur ihr Netz
			lauf.pruefe(Sache.hole_netz(art) != null, "%s hat ein Netz" % art)
			continue
		var ding := "becher" if art == "rest" else art
		lauf.pruefe(ding in Schauding.ALLE, "%s hat ein Schaustück" % art)
	var a := await Arena.neu(lauf)
	Vorbau.leeren()
	var v := Vorbau.new()
	a.add_child(v)
	v.baue()
	await lauf.process_frame
	v._behalte()
	lauf.pruefe(v.get_child_count() > 80 and Vorbau._stoffe.size() > 60, "%d Teile, %d bleiben" % [v.get_child_count(), Vorbau._stoffe.size()])
	v.queue_free()
	Vorbau.leeren()
	await Arena.weg(a, lauf)
