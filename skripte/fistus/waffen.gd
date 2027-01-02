class_name Waffen
## Schlagwaffen aus der Umgebung: Aussehen, Griff und was sie Besonderes können. Zahlen stehen in kampf.cfg unter ihrem Namen.
## Jedes Netz steht aufrecht, unten ist die Griffstelle, die Schlagseite zeigt nach oben.

## clip: Bewegung von außen, griff: Höhe der Faust, klang: beim Treffer, ende: wenn sie hinüber ist
const ARTEN := {
	"huetchen": {"clip": "hieb_links", "griff": 0.10, "klang": "huetchen_ploppt", "ende": "huetchen_ploppt"},
	"zwerg": {"clip": "hieb_links", "griff": 0.10, "klang": "zwerg_kracht", "ende": "zwerg_bricht"},
	"klappstuhl": {"clip": "schwinger", "griff": 0.12, "klang": "stuhl_scheppert", "ende": "stuhl_bricht"},
	"barhocker": {"clip": "schwinger", "griff": 0.10, "klang": "stuhl_scheppert", "ende": "stuhl_bricht"},
	"loescher": {"clip": "hieb_links", "griff": 0.34, "klang": "loescher_dengelt", "ende": "loescher_dengelt"},
	"fisch": {"clip": "hieb_links", "griff": 0.07, "klang": "fisch_klatscht", "ende": "fisch_klatscht"},
	"pfanne": {"clip": "hieb_links", "griff": 0.10, "klang": "pfanne_gong", "ende": "pfanne_gong"},
	"mopp": {"clip": "schwinger", "griff": 0.30, "klang": "mopp_klatscht", "ende": "stuhl_bricht"},
	"staender": {"clip": "schwinger", "griff": 0.30, "klang": "staender", "ende": "stuhl_bricht"},
	"gitarre": {"clip": "schwinger", "griff": 0.14, "klang": "gitarre_schlag", "ende": "gitarre_bricht"},
}

## Farbe der Trümmer am Ende
const SPLITTER := {"zwerg": Color("#c4262c"), "klappstuhl": Color("#8a929c"), "barhocker": Color("#7a4a2c"), "loescher": Color("#f2f6fa"), "fisch": Color("#d8dcd8"),
	"pfanne": Color("#ffd86a"), "mopp": Color("#b8b09a"), "staender": Color("#c0c6d0"), "gitarre": Color("#d8206a")}


static func ist(art: String) -> bool:
	return ARTEN.has(art)


static func netz(art: String) -> Mesh:
	return Handsachen.netze("waffe_" + art).matt


# --- Wirkung -----------------------------------------------------------------

## Was nur diese Waffe kann, gleich nach einem Treffer bei einer Figur
static func wirke(art: String, z: Kaempfer, t: Treffer) -> void:
	match art:
		"huetchen":
			if not z.liegt:
				z.blind_zeit = maxf(z.blind_zeit, Werte.zahl("kampf", "huetchen.blind"))
				_setze_auf(z)
		"mopp":
			if not (z.ist_boss or z.liegt or z.fliegt) and Spiel.zufall.randf() < Werte.zahl("kampf", "mopp.rutscht"):
				Ton.spiele("ausrutschen", z.global_position)
				z.kippe_um(Werte.zahl("kampf", "mopp.liegt"))
		"gitarre":
			_funken(z.mitte() + Vector3.UP * 0.3, t.richtung)


## Das Hütchen sitzt über den Augen, bis er es wieder herunterzerrt
static func _setze_auf(z: Kaempfer) -> void:
	if z.figur == null or z.has_meta("huetchen"):
		return
	var m := Sache.hole_netz("huetchen")
	z.figur.am_kopf(m, Vector3(0, 0.105, -0.01))
	z.set_meta("huetchen", true)
	# Zieht man ihn aus, bekommt er einen neuen Körper, und das Hütchen ist mit dem alten weg
	var hut: WeakRef = weakref(m)
	var weg := z.create_tween()
	weg.tween_interval(Werte.zahl("kampf", "huetchen.blind"))
	weg.tween_callback(func() -> void:
		z.remove_meta("huetchen")
		if hut.get_ref():
			LoseSache.wirf_hin(Sache.neu("huetchen"), z.global_position + Vector3.UP * 1.7, Vector3(0, 2.0, 0), 0.6)
			hut.get_ref().queue_free())


static func _funken(ort: Vector3, richtung: Vector3) -> void:
	Blut._wolke(ort, richtung, 12, Color("#ffd86a"), 0.03)


## Löschschaum: Wer vor der Düse steht, sieht nichts mehr, und was brennt, geht aus. Gibt zurück, wie viele es erwischt hat.
static func spruehe(f: Fistus) -> int:
	var weit := Werte.zahl("kampf", "loescher.schaum_weit")
	var getroffen := 0
	for k: Kaempfer in f.get_tree().get_nodes_in_group("figuren"):
		var weg := k.global_position - f.global_position
		if k.liegt or weg.length() > weit or rad_to_deg(f.vorn().angle_to(Vector3(weg.x, 0, weg.z))) > 32.0:
			continue
		if f.angriffe._verdeckt(f.get_world_3d().direct_space_state, k):
			continue
		# Ein Boss wischt sich den Schaum weg
		if not k.ist_boss:
			k.blind_zeit = maxf(k.blind_zeit, Werte.zahl("kampf", "loescher.blind"))
		var t := Treffer.neu(f, "loescher", 1.0)
		t.taumeln = 0.6
		t.rueckstoss = 1.0
		k.nimm_treffer(t.ziele(k))
		getroffen += 1
	for b: Node in f.get_tree().get_nodes_in_group("feuer"):
		var feuer := b as Node3D
		if feuer and feuer.global_position.distance_to(f.global_position) < weit + 1.5:
			var stelle := feuer.get_parent()
			while stelle and not stelle.has_method("loesche"):
				stelle = stelle.get_parent()
			if stelle:
				stelle.loesche()
	return getroffen
