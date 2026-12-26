class_name Lallen
## Verwaschene Aussprache von Fistus je Pegel, Kapitel 17. Der Zufall hängt nur vom Text ab:
## Dieselbe Zeile sieht immer gleich aus und wird mit dem Pegel schrittweise schlimmer.

const KURZFORM := {"nicht": "nich", "ist": "is", "jetzt": "jetz", "mal": "ma", "und": "un", "haben": "ham", "sind": "sin", "eine": "'ne", "einen": "'nen", "ein": "'n"}
const BLEIBT := ["ich", "nich", "sich"]
const KLEBT := ["du", "dir", "mir", "er", "es", "wir", "ich", "is"]
const SELBSTLAUTE := "aeiouäöüAEIOUÄÖÜ"


## Pegelstufe 0 bis 4 nach der Tabelle, unter 20 % spricht er klar
static func stufe(pegel: float) -> int:
	return clampi(int(pegel / 20.0), 0, 4)


static func lalle(text: String, pegel: float) -> String:
	return zerlege(text, pegel).text


## Antworten bei der Türprüfung, Tabelle in Kapitel 17: klar, gelallt, vertauscht, durcheinander, dazu Wellen
static func antwort(text: String, pegel: float) -> String:
	match stufe(pegel):
		0:
			return text
		1:
			# Ohne Schluckauf, auf dem Zettel mit den Antworten hickst niemand
			return lalle(text, 50.0).replace(" *hicks*", "").replace(" *rülps*", "")
		2:
			return " ".join(Array(text.split(" ")).map(_vertausche))
	var zufall := RandomNumberGenerator.new()
	zufall.seed = text.hash()
	var aus := ""
	var zahl := 0
	for z in " ".join(Array(text.split(" ")).map(_wirble.bind(zufall))):
		aus += z
		if _ist_buchstabe(z):
			zahl += 1
			if zahl % 4 == 0:
				aus += z
	if stufe(pegel) < 4:
		return aus
	var wellig := ""
	zahl = 0
	for z in aus:
		if _ist_buchstabe(z):
			zahl += 1
			if zahl % 3 == 0:
				z = "~"
		wellig += z
	return wellig


## Orte der Buchstaben eines Worts ohne den ersten und den letzten
static func _innen(wort: String) -> Array:
	var orte := range(wort.length()).filter(func(i: int) -> bool: return _ist_buchstabe(wort[i]))
	return orte.slice(1, -1)


## Zwei Nachbarn in der Mitte tauschen, und zwar zwei verschiedene
static func _vertausche(wort: String) -> String:
	var orte := _innen(wort)
	var m := (orte.size() - 1) / 2
	for k: int in [m, m + 1, m - 1]:
		if k >= 0 and k + 1 < orte.size() and orte[k + 1] == orte[k] + 1 and wort[orte[k]] != wort[orte[k + 1]]:
			var i: int = orte[k]
			return wort.substr(0, i) + wort[i + 1] + wort[i] + wort.substr(i + 2)
	return wort


## Die ganze Mitte durcheinander. Kommt zufällig das Wort selbst heraus, werden Nachbarn getauscht.
static func _wirble(wort: String, zufall: RandomNumberGenerator) -> String:
	var orte := _innen(wort)
	var zeichen := orte.map(func(i: int) -> String: return wort[i])
	for i in range(zeichen.size() - 1, 0, -1):
		var j := zufall.randi_range(0, i)
		var z: String = zeichen[i]
		zeichen[i] = zeichen[j]
		zeichen[j] = z
	var neu := wort
	for i in orte.size():
		neu[orte[i]] = zeichen[i]
	return neu if neu != wort else _vertausche(wort)


## Fertiger Text und dazu, was mit jedem Wort geschah: vor, wort, nach, neu, geaendert, gedehnt, klebt
static func zerlege(text: String, pegel: float) -> Dictionary:
	var ziel := stufe(pegel)
	var teile := _teile(text)
	var worte := teile.filter(func(t: Dictionary) -> bool: return not t.wort.is_empty())
	if ziel == 0 or worte.is_empty():
		return {"text": text, "teile": teile}
	var kampf := text in Texte.alle("beleidigung.kampf")
	var saat := text.hash()
	var reihe := worte.duplicate()
	reihe.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.los < b.los)
	var gedehnt := 0
	# Stufe für Stufe aufbauen, damit nichts wieder verschwindet
	for s in range(1, ziel + 1):
		var name_ := "lallen_%d." % s
		var dehnbar := int(Werte.zahl("sprache", name_ + "gedehnt"))
		var viele := maxi(1, roundi(worte.size() * Werte.zahl("sprache", name_ + "woerter")))
		var anzahl := reihe.reduce(func(n: int, t: Dictionary) -> int: return n + int(t.geaendert), 0) as int
		for t: Dictionary in reihe:
			if anzahl >= viele:
				break
			if t.geaendert:
				continue
			var regeln := _regeln(t, s, kampf, gedehnt < dehnbar)
			if regeln.is_empty():
				continue
			_wende_an(t, regeln[1 if regeln.size() > 1 and t.los % 2 else 0])
			gedehnt += int(t.gedehnt)
			anzahl += 1
		var zweite := roundi(anzahl * Werte.zahl("sprache", name_ + "zweite"))
		zweite -= reihe.reduce(func(n: int, t: Dictionary) -> int: return n + int(t.zweimal), 0) as int
		for t: Dictionary in reihe:
			if zweite <= 0:
				break
			if not t.geaendert or t.zweimal:
				continue
			var regeln := _regeln(t, s, kampf, gedehnt < dehnbar)
			if regeln.is_empty():
				continue
			var vorher: bool = t.gedehnt
			_wende_an(t, regeln[0])
			gedehnt += int(t.gedehnt and not vorher)
			t.zweimal = true
			zweite -= 1
		if not kampf:
			_klebe(teile, int(Werte.zahl("sprache", name_ + "geklebt")))
	for t: Dictionary in worte:
		if t.gedehnt:
			t.neu = _dehne(t.neu, 2 if ziel >= 3 else 1)
	return {"text": _fuege(teile, ziel, saat), "teile": teile}


static func _teile(text: String) -> Array:
	var teile := []
	var worte := text.split(" ", false)
	for i in worte.size():
		var w := worte[i]
		var von := 0
		var bis := w.length()
		while von < bis and not _ist_buchstabe(w[von]):
			von += 1
		while bis > von and not _ist_buchstabe(w[bis - 1]):
			bis -= 1
		var kern := w.substr(von, bis - von)
		# Geräusche in Sternchen, Zahlen und zusammengesetzte Zeichen bleiben, wie sie sind
		if "*" in w or kern.contains("/") or kern.contains("."):
			kern = ""
			von = w.length()
			bis = von
		teile.append({"vor": w.substr(0, von), "wort": kern, "nach": w.substr(bis), "neu": kern, "geaendert": false, "zweimal": false,
			"gedehnt": false, "kurz": false, "klebt": false, "los": ("%s %d %s" % [text, i, w]).hash()})
	for i in teile.size():
		var t: Dictionary = teile[i]
		t.ende = i == teile.size() - 1 or t.nach.contains(".") or t.nach.contains("!") or t.nach.contains("?") or t.nach.contains(":")
	return teile


static func _ist_buchstabe(z: String) -> bool:
	return z.to_lower() != z.to_upper() or z == "ß"


static func _gross(w: String) -> bool:
	return w.length() > 1 and w == w.to_upper()


## Alle Regeln, die auf das Wort noch passen, in der Reihenfolge aus Kapitel 17
static func _regeln(t: Dictionary, s: int, kampf: bool, dehnen: bool) -> Array:
	var w: String = t.neu
	var klein := w.to_lower()
	var da := []
	if klein in BLEIBT:
		return da
	if not (kampf or _gross(w) or (t.ende and s < 4)):
		if not t.kurz:
			if KURZFORM.has(klein) and not t.ende:
				da.append("kurz")
			if _zischlaut(w) >= 0:
				da.append("zischen")
			if _endung(w) != w:
				da.append("endung")
	if dehnen and not t.gedehnt and _selbstlaut(w) >= 0:
		da.append("dehnen")
	return da


static func _wende_an(t: Dictionary, regel: String) -> void:
	var w: String = t.neu
	t.geaendert = true
	match regel:
		"kurz":
			var k: String = KURZFORM[w.to_lower()]
			t.neu = k[0].to_upper() + k.substr(1) if w[0] != w[0].to_lower() else k
			t.kurz = true
		"zischen":
			var i := _zischlaut(w)
			t.neu = w.substr(0, i) + "sch" + w.substr(i + (2 if w.substr(i, 2) == "ss" else 1))
		"endung":
			t.neu = _endung(w)
		"dehnen":
			t.gedehnt = true


## Erstes s, ss oder ß, das zu sch werden darf
static func _zischlaut(w: String) -> int:
	if w.length() < 3 or "sch" in w.to_lower() or KURZFORM.has(w.to_lower()):
		return -1
	for i in range(1, w.length()):
		if not w[i] in ["s", "ß"]:
			continue
		var danach := w.substr(i + (2 if w.substr(i, 2) == "ss" else 1))
		if not (danach.begins_with("ch") or danach.begins_with("p")):
			return i
	return -1


static func _endung(w: String) -> String:
	var n := w.length()
	if n > 3 and w.ends_with("en") and not w[n - 3] in SELBSTLAUTE and _selbstlaut(w) < n - 2:
		return w.left(n - 2) + "n"
	if n > 3 and w[n - 1] in ["t", "d"] and not w[n - 2] in SELBSTLAUTE:
		return w.left(n - 1)
	return w


static func _selbstlaut(w: String) -> int:
	for i in w.length():
		if w[i] in SELBSTLAUTE:
			return i
	return -1


static func _dehne(w: String, mehr: int) -> String:
	var i := _selbstlaut(w)
	if i < 0:
		return w
	# Ein großer Anfangsbuchstabe bleibt einmal groß: Eine wird zu Eeine
	var laut := w[i] if i > 0 or _gross(w) else w[i].to_lower()
	return w.substr(0, i + 1) + laut.repeat(mehr) + w.substr(i + 1)


## Ein kurzes Wort klebt am folgenden „du", „dir", „ich" …
static func _klebe(teile: Array, paare: int) -> void:
	var da := teile.reduce(func(n: int, t: Dictionary) -> int: return n + int(t.klebt), 0) as int
	var moeglich := []
	for i in teile.size() - 1:
		var t: Dictionary = teile[i]
		var n: Dictionary = teile[i + 1]
		if not t.klebt and not n.klebt and (i == 0 or not teile[i - 1].klebt) and t.nach.is_empty() and n.vor.is_empty() and not t.wort.is_empty() \
				and t.wort.length() <= 4 and not _gross(t.wort) and n.wort in KLEBT:
			moeglich.append(t)
	moeglich.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.los < b.los)
	for t: Dictionary in moeglich:
		if da >= paare:
			return
		t.klebt = true
		da += 1


static func _fuege(teile: Array, s: int, saat: int) -> String:
	var einwurf := ""
	if absi(saat) % 1000 < Werte.zahl("sprache", "lallen_%d.einwurf" % s) * 1000.0:
		var art := absi(saat / 1000) % 3
		einwurf = " *würg*" if art == 2 and s >= 4 else (" *hicks*" if art == 0 else " *rülps*")
	# Mittendrin nach einem Satzzeichen, sonst ganz am Ende
	var stellen := range(teile.size() - 1).filter(func(i: int) -> bool: return not teile[i].nach.is_empty() and teile[i].nach[-1] in [",", ".", "!", "?", ":"])
	var stelle: int = stellen[absi(saat / 7) % stellen.size()] if not stellen.is_empty() else teile.size() - 1
	if stellen.is_empty() and (teile[-1].nach.is_empty() or "*" in teile[-1].nach):
		einwurf = ""
	var fertig := ""
	for i in teile.size():
		var t: Dictionary = teile[i]
		fertig += t.vor + t.neu + t.nach + (einwurf if i == stelle else "") + ("" if t.klebt or i == teile.size() - 1 else " ")
	return fertig
