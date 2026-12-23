class_name Ausloesen
## Startangabe --ausloesen=NAME für Aufnahmen: löst etwas sofort vor Fistus aus. Falsch, wenn der Name nicht hierher gehört.


static func starte(name_: String) -> bool:
	if not name_ in ["zigarette", "feuer", "rasensprenger", "luftballon", "nasse_hose"]:
		return false
	var f := Spiel.fistus
	f.gehalten = false
	match name_:
		"zigarette":
			f.glut.nimm("zigarette")
		"feuer":
			var nah: Brennbar = null
			for b: Brennbar in f.get_tree().get_nodes_in_group("brennbar"):
				if nah == null or b.global_position.distance_to(f.global_position + f.vorn() * 2.0) < nah.global_position.distance_to(f.global_position + f.vorn() * 2.0):
					nah = b
			if nah:
				nah.entzuende(nah.global_position)
		"rasensprenger", "luftballon":
			var g := Gast.neu("meckerer")
			g.position = f.global_position + f.vorn() * 3.2
			Spiel.zone.add_child(g)
			var t := Treffer.neu(f, "messer", 999.0)
			t.toetet = true
			Einlage.beginne(name_, g, t.ziele(g))
		"nasse_hose":
			Spiel.koerper.nass = Werte.zahl("fistus", "drang.nass")
			Spiel.koerper.macht_in_die_hose.emit()
	return true
