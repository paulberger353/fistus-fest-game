class_name Dingname
## Wie das Ding heißt, das Fistus gerade ansieht oder in der Hand hält. Namen stehen in texte/deutsch.txt unter [ding.…].


static func von(n: Node3D) -> String:
	if n is Kaempfer:
		if not n.liegt and n.sache:
			return von_sache(n.sache)
		return n.name_text if not n.name_text.is_empty() else _text("gast")
	if n is Tuer:
		return _text("tuer")
	if n is Holztor:
		return _text("tor")
	if n is Muelleimer:
		return _text("muelleimer")
	if n is Benutzbar:
		return von_substanz(n.konsum) if not n.konsum.is_empty() else ""
	if "sache" in n and n.sache is Sache:
		return von_sache(n.sache)
	return ""


static func von_sache(s: Sache) -> String:
	if s.schlaege > 0 and not s.ist_waffe():
		return _text("scherbe")
	if not s.voll() and s.ist_getraenk():
		return _text("leer")
	return _text(s.art)


static func von_substanz(was: String) -> String:
	for art: String in Sache.ARTEN:
		if Sache.ARTEN[art].substanz == was and was != "bier":
			return _text(art)
	return _text(was)


static func _text(name_: String) -> String:
	return Texte.text("ding." + name_) if Texte.gibt_es("ding." + name_) else ""
