class_name Filmprobe
extends RefCounted
## Was in einer Zwischenszene von der Anzeige noch zu sehen ist. Im Film bleibt nur, was die Szene selbst sagen lässt.


## Namen des Störenden, leer ist gut. erlaubt sind die Figuren, die in der Szene reden dürfen.
static func stoert(z: Zone, erlaubt: Array = []) -> Array[String]:
	var da: Array[String] = []
	var a := z.anzeige
	if a._oben.is_visible_in_tree():
		da.append("Anzeige")
	if a.blasen.is_visible_in_tree():
		if a.blasen._krawatte.visible:
			da.append("Krawatte")
		if a.blasen._eigene.visible and not Spiel.fistus in erlaubt:
			da.append("Fistus")
		for b: Dictionary in a.blasen._fremde:
			if b.rest > 0.0 and not b.wer in erlaubt:
				da.append("Blase: " + str(b.wer))
	for n: Node in z.get_tree().get_nodes_in_group("namen"):
		if n.visible:
			da.append("Name")
	return da
