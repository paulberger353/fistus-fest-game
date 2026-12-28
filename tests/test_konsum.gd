extends RefCounted
## Alles, was Fistus sich gibt, ist in der Ich-Sicht zu sehen: Die Sache bleibt im Bild, wird leerer oder kleiner
## und ist nach einem Abbruch wieder wie vorher.

## Sache in der Hand oder "=substanz" für alles, was irgendwo steht
const ALLE := ["flasche_gruen", "flasche_braun", "flasche_radler", "flasche_alkoholfrei", "dose", "becher", "rest", "hugo", "schnaps", "gin", "einmachglas",
	"pommes", "bratwurst", "pizza", "doener", "sockengurke", "keule", "trittburger", "fischbroetchen", "mettigel", "kippentorte", "joint", "tuetchen", "pilz", "pille", "=zapfhahn", "=bierpong", "=bong", "=shake", "=pflichtbier", "=schluck", "=zug", "=zigarette"]
## So lange dauerte es, bevor es etwas zu sehen gab. Mehr als eine Sekunde darf nicht dazukommen.
const FRUEHER := {"bier": 1.6, "radler": 1.6, "alkoholfrei": 1.6, "hugo": 1.6, "zapfhahn": 1.6, "schnaps": 0.9, "gin": 0.9, "hanfschnaps": 1.2, "reste": 0.8, "joint": 1.5, "zug": 1.5,
	"schluck": 0.8, "bong": 2.5, "kokain": 1.2, "pilz": 1.0, "pille": 0.7, "pommes": 2.0, "bratwurst": 2.0, "pizza": 2.0, "doener": 2.0, "shake": 2.5,
	"sockengurke": 2.0, "keule": 2.0, "trittburger": 2.0, "fischbroetchen": 2.0, "mettigel": 2.0, "kippentorte": 2.0}

var lauf: SceneTree


func _ort(p: Vector3) -> Vector2:
	var k := Spiel.fistus.kamera
	var o := k.global_transform.affine_inverse() * p
	if o.z > -0.02:
		return Vector2(9, 9)
	var h := tan(deg_to_rad(k.fov) / 2.0) * -o.z
	return Vector2(o.x / (h * 16.0 / 9.0), o.y / h)


## Hinter dem Porträt sieht man nichts
func _verdeckt(p: Vector2) -> bool:
	var mitte := Vector2(560, 720) + Statusanzeige.MITTE
	return (Vector2((p.x + 1.0) * 960.0, (1.0 - p.y) * 540.0)).distance_to(mitte) < Statusanzeige.PORTRAET / 2.0


func _beginne(art: String, rechts := false) -> Dictionary:
	var f := Spiel.fistus
	f.handlung = {}
	f.konsum.ende()
	Spiel.koerper.pegel = 40.0
	Spiel.koerper.wirkungen.clear()
	Spiel.mund = ""
	Spiel.hand = null
	if not art.begins_with("="):
		Spiel.hand = Sache.neu(art)
	elif rechts:
		Spiel.hand = Sache.neu("flasche_gruen")
	await lauf.process_frame
	await lauf.process_frame
	match art:
		"=zigarette": f.glut.nimm("zigarette")
		_:
			if art.begins_with("="):
				f.haende.trinke_direkt(art.trim_prefix("="))
			else:
				f.haende.konsumiere()
	return f.handlung


func test_dauer() -> void:
	for s: String in FRUEHER:
		var jetzt := Werte.zahl("substanzen", s + ".dauer")
		lauf.pruefe(jetzt <= FRUEHER[s] + 1.001, "%s dauert %.1f s, vorher %.1f s" % [s, jetzt, FRUEHER[s]])
		lauf.pruefe(Werte.zahl("substanzen", s + ".wirkt") <= FRUEHER[s] + 0.001, s + " wirkt so früh wie eh und je")


## Nach dem Schluck nimmt er die Flasche nur noch herunter. Wer jetzt zuschlägt oder ausweicht, muss darauf nicht warten.
func test_absetzen_wartet_nicht() -> void:
	var a := await Arena.neu(lauf)
	var f := Spiel.fistus
	for aktion: String in ["schlagen", "ausweichen"]:
		await _beginne("flasche_gruen")
		while not f.setzt_ab() and f.handlung.get("name", "") == "konsumieren":
			await lauf.physics_frame
		lauf.pruefe(f.setzt_ab(), "Der Schluck wirkt, die Flasche ist noch oben")
		Input.action_press(aktion)
		await lauf.physics_frame
		await lauf.physics_frame
		Input.action_release(aktion)
		lauf.pruefe(f.handlung.get("name", "") != "konsumieren" and not f.konsum.laeuft, aktion + " geht sofort")
		await Arena.warte(lauf, 1.5)
	await Arena.weg(a, lauf)


func test_immer_im_bild() -> void:
	var a := await Arena.neu(lauf)
	var f := Spiel.fistus
	for art: String in ALLE:
		var h := await _beginne(art)
		lauf.pruefe(f.konsum.laeuft, art + ": Die Vorführung läuft")
		if not f.konsum.laeuft:
			continue
		var drin := 0
		var alle := 0
		var schlimm := ""
		while f.handlung == h and not h.is_empty() and f.konsum.laeuft and is_instance_valid(f.konsum.ding):
			var u: float = h.zeit / h.dauer
			var d := f.konsum.ding
			if u > 0.14 and u < 0.86 and d.is_visible_in_tree():
				alle += 1
				var gesehen := false
				for t: float in [0.0, 0.5, 1.0]:
					var p := _ort(d.to_global(Vector3(0, d.hoch * t, 0)))
					gesehen = gesehen or (absf(p.x) < 0.95 and p.y < 0.95 and p.y > -0.9 and not _verdeckt(p))
				if gesehen:
					drin += 1
				elif schlimm.is_empty():
					schlimm = "%.2f bei %s" % [u, _ort(d.to_global(Vector3(0, d.hoch * 0.5, 0)))]
			await lauf.process_frame
		lauf.pruefe(alle > 20 and drin == alle, "%s: in %d von %d Bildern zu sehen, zuerst nicht bei %s" % [art, drin, alle, schlimm])
		await lauf.process_frame
		await lauf.process_frame
		lauf.pruefe(not f.konsum.laeuft and f.konsum.ding == null, art + ": danach ist Schluss")
	await Arena.weg(a, lauf)


## Dort, wo getrunken und abgebissen wird, liegt die Öffnung über dem Porträt.
func test_mund_ist_frei() -> void:
	var a := await Arena.neu(lauf)
	var f := Spiel.fistus
	for art: String in ["flasche_gruen", "schnaps", "dose", "becher", "pizza", "pilz", "pille", "tuetchen", "=bong", "=shake"]:
		var h := await _beginne(art)
		var tief := 9.0
		while f.handlung == h and not h.is_empty() and f.konsum.laeuft and is_instance_valid(f.konsum.ding):
			var u: float = h.zeit / h.dauer
			if u > 0.3 and u < 0.8 and f.konsum.ding.is_visible_in_tree():
				var p := _ort(f.konsum.ding.to_global(Vector3(0, f.konsum.ding.hoch, 0)))
				if absf(p.x) < 0.1:
					tief = minf(tief, p.y)
			await lauf.process_frame
		lauf.pruefe(tief > -0.45, "%s: Öffnung bei %.2f, das Porträt beginnt bei -0,43" % [art, tief])
		await lauf.process_frame
		await lauf.process_frame
	await Arena.weg(a, lauf)


func test_wird_leerer() -> void:
	var a := await Arena.neu(lauf)
	var f := Spiel.fistus
	for art: String in ["flasche_gruen", "dose", "becher", "rest", "hugo", "schnaps", "gin", "einmachglas", "=shake", "=pflichtbier"]:
		var h := await _beginne(art)
		var anfang := f.konsum.ding.fuellung
		var vorher := anfang
		var steigt := false
		while f.handlung == h and h.zeit / h.dauer < 0.9:
			var jetzt := f.konsum.ding.fuellung
			steigt = steigt or jetzt > vorher + 0.001
			vorher = jetzt
			await lauf.process_frame
		lauf.pruefe(anfang > 0.4, "%s ist am Anfang voll: %.2f" % [art, anfang])
		lauf.pruefe(not steigt, art + " wird nie voller")
		if art in ["schnaps", "gin"]:
			lauf.pruefe(absf(vorher / anfang - 0.5) < 0.06, "%s ist nach dem ersten Schluck halb leer: %.2f von %.2f" % [art, vorher, anfang])
		else:
			lauf.pruefe(vorher < 0.12, "%s ist ausgetrunken: %.2f" % [art, vorher])
		await Arena.warte(lauf, 0.5)
	await Arena.weg(a, lauf)


func test_zapfhahn_fuellt_erst() -> void:
	var a := await Arena.neu(lauf)
	var f := Spiel.fistus
	var h := await _beginne("=zapfhahn")
	var hoch := 0.0
	while f.handlung == h and h.zeit / h.dauer < 0.93:
		hoch = maxf(hoch, f.konsum.ding.fuellung)
		if h.zeit / h.dauer < 0.05:
			lauf.pruefe(f.konsum.ding.fuellung < 0.05, "Der Humpen ist erst leer")
		await lauf.process_frame
	lauf.pruefe(hoch > 0.8, "Er läuft voll: %.2f" % hoch)
	lauf.pruefe(f.konsum.ding.fuellung < 0.15, "und dann in Fistus: %.2f" % f.konsum.ding.fuellung)
	await Arena.weg(a, lauf)


## Bier und Schnaps verwechselt keiner: andere Hand, andere Bewegung, andere Form
func test_bier_ist_kein_schnaps() -> void:
	var bier := Schauding.neu("flasche_gruen")
	for art: String in ["schnaps", "gin"]:
		var s := Schauding.neu(art)
		lauf.pruefe(Konsum.griff_zu(s)[0] != Konsum.griff_zu(bier)[0], art + " wird anders gegriffen als Bier")
		lauf.pruefe(Konsum.bahn_zu(art) != Konsum.bahn_zu("flasche_gruen"), art + " wird anders getrunken als Bier")
		lauf.pruefe(absf(s.hoch - bier.hoch) > 0.02, "%s ist %.2f m hoch, Bier %.2f m" % [art, s.hoch, bier.hoch])
		s.free()
	bier.free()


func test_bisse() -> void:
	var a := await Arena.neu(lauf)
	var f := Spiel.fistus
	for art: String in ["bratwurst", "pizza", "doener"] + Gerichte.ARTEN:
		var h := await _beginne(art)
		var bisse := {}
		while f.handlung == h and h.zeit / h.dauer < 0.95:
			bisse[f.konsum._gebissen] = true
			await lauf.process_frame
		lauf.pruefe(bisse.size() >= 4, "%s: mindestens drei Bisse, gesehen %s" % [art, bisse.keys()])
		await Arena.warte(lauf, 0.5)
	await Arena.weg(a, lauf)


## Treffer mitten im Schluck: Nichts ist weg, und in den Händen liegt wieder dasselbe
func test_abbruch() -> void:
	var a := await Arena.neu(lauf)
	var f := Spiel.fistus
	for art: String in ["flasche_gruen", "schnaps", "pizza", "joint", "tuetchen", "=bong", "=zapfhahn", "=shake", "=zigarette"]:
		for u: float in [0.2, 0.5]:
			var h := await _beginne(art)
			while f.handlung == h and h.zeit / h.dauer < u:
				await lauf.process_frame
			f.handlung = {}
			await lauf.process_frame
			await lauf.process_frame
			lauf.pruefe(not f.konsum.laeuft and f.konsum.ding == null, "%s bei %.1f: Die Vorführung ist vorbei" % [art, u])
			lauf.pruefe(f.find_children("Schauding*", "", true, false).size() <= 1, art + ": Es bleibt kein Hilfsding hängen")
			if not art.begins_with("="):
				var s := f.haende.schauding
				lauf.pruefe(is_instance_valid(s) and s.visible and not s.top_level, art + " liegt wieder in der Hand")
				if s and s.hat_saft():
					lauf.pruefe(s.fuellung > 0.9, "%s ist wieder voll: %.2f" % [art, s.fuellung])
				lauf.pruefe(Spiel.hand != null and Spiel.hand.art == art, art + " ist nicht verbraucht")
	await Arena.weg(a, lauf)


## Mit voller linker Hand nimmt er die rechte, und auch die ist im Bild
func test_andere_hand() -> void:
	var a := await Arena.neu(lauf)
	var f := Spiel.fistus
	for art: String in ["=schluck", "=zug", "=shake", "=zapfhahn", "=bierpong"]:
		var h := await _beginne(art, true)
		lauf.pruefe(f.konsum.seite == "Right", art + " kommt in die rechte Hand")
		while f.handlung == h and h.zeit / h.dauer < 0.5:
			await lauf.process_frame
		var d := f.konsum.ding
		var p := _ort(d.to_global(Vector3(0, d.hoch * 0.5, 0)))
		lauf.pruefe(absf(p.x) < 0.9 and absf(p.y) < 0.9, "%s ist rechts zu sehen: %s" % [art, p])
		while f.handlung == h and not h.is_empty():
			await lauf.process_frame
		lauf.pruefe(Spiel.hand != null and Spiel.hand.art == "flasche_gruen", art + ": Das Bier links bleibt")
	await Arena.weg(a, lauf)
