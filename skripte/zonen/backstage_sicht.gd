class_name BackstageSicht
extends Node
## Zeichnet nur, was man durch offene Türen und Fenster sehen kann: ganze Räume und darin nur die Felder im Blickwinkel.
## Höchstens zwei Lichter werfen Schatten, denn jedes davon zeichnet alles um sich herum noch einmal.

const SCHATTEN_BIS := 11.0
const SCHATTEN_AUS := 3.0
## So viele Lichter werfen gleichzeitig Schatten: das im eigenen Raum und das nächste, dessen Raum man sehen kann
const SCHATTEN_HOECHSTENS := 2
## Hier nur das eigene, weil der Spiegel alles ein zweites Mal zeichnet
const NUR_EIGENES := ["garderobe"]
## In so vielen Sekunden blendet ein Schatten ein oder aus
const SCHATTEN_BLENDE := 0.4
## Erst wenn ein anderes Licht so viele Meter näher ist, gibt eines seinen Schatten ab. Sonst flackert es auf halbem Weg.
const SCHATTEN_BLEIBT := 1.5
## So viel breiter gilt jede Öffnung. Wenig genügt, denn gerechnet wird in jedem Bild nach der Kamera.
const RAND := 0.1
## So viel breiter gilt das Blickfeld auf jeder Seite, in Grad
const BLICKRAND := 10.0
## So lange gilt eine Tür noch als offen, während sie zufällt
const FAELLT_ZU := 1.2
## Gehört zu einem anderen Raum, als sein Name sagt
const TEIL_VON := {"laufsteg": "lager", "portraet": "garderobe", "sofa": "vip"}

var tueren := {}
## Raum -> was darin zu sehen ist
var raeume := {}
## Licht -> sein Raum
var lichter := {}
## In den Grafikstufen ohne Schatten bleiben sie aus
var mit_schatten := true

var _seit := {}
## Raum -> Blickwinkel [links, rechts], durch die man hineinsieht. Vector2.ZERO heißt: alles.
var _winkel := {}
## Raum -> Felder des Raums als [Netz, Fläche von oben, wirft Schatten]
var _felder := {}
var _spiegel: Array[Spiegel] = []
var _auge := Vector3.INF


static func neu(tueren_: Dictionary) -> BackstageSicht:
	var s := BackstageSicht.new()
	s.name = "Sicht"
	s.tueren = tueren_
	# Erst schauen Fistus und der Spiegel, dann wird danach ausgeblendet
	s.process_priority = 100
	# Beim Filmriss steht das Spiel, und eine andere Kamera schaut
	s.process_mode = Node.PROCESS_MODE_ALWAYS
	return s


func _ready() -> void:
	Einstellungen.geaendert.connect(_lies_stufe)
	_lies_stufe()


func _lies_stufe() -> void:
	var stufe: String = Einstellungen.werte.grafikstufe
	if Aufruf.nimmt_auf() or not Aufruf.wert("stufe").is_empty():
		stufe = Grafikstufe.startwert()
	mit_schatten = Grafikstufe.WERTE[stufe].schatten == "alle"


## Knoten, unter den das Netz dieses Raums gehört
func halter(zone: Node3D, teil: String) -> Node3D:
	var n := Node3D.new()
	zone.add_child(n)
	raeume.get_or_add(TEIL_VON.get(teil, teil), []).append(n)
	return n


func merke_lichter(zone: Node) -> void:
	for l: Light3D in zone.find_children("*", "Light3D", true, false):
		if l.shadow_enabled:
			l.distance_fade_enabled = true
			l.distance_fade_begin = 80.0
			l.distance_fade_shadow = SCHATTEN_BIS
			l.distance_fade_length = SCHATTEN_AUS
			l.shadow_opacity = 0.0
			lichter[l] = BackstagePlan.raum_bei(l.position)


func _merke_felder() -> void:
	for r: String in raeume:
		_felder[r] = []
		for n: Node3D in raeume[r]:
			for m: MeshInstance3D in n.find_children("*", "MeshInstance3D", true, false):
				var k := m.global_transform * m.get_aabb()
				_felder[r].append([m, Rect2(k.position.x, k.position.z, k.size.x, k.size.z), m.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_ON])
	_spiegel.assign(get_parent().find_children("*", "Node3D", true, false).filter(func(n: Node) -> bool: return n is Spiegel))


func _process(delta: float) -> void:
	for n: String in tueren:
		_seit[n] = FAELLT_ZU if tueren[n].offen else maxf(_seit.get(n, 0.0) - delta, 0.0)
	var k := get_viewport().get_camera_3d()
	if k == null:
		return
	if _felder.is_empty():
		_merke_felder()
	var auge := k.global_position
	# Nach einem Schnitt steht alles sofort richtig, unterwegs blendet es über
	var sprung := auge.distance_to(_auge) > 3.0
	_auge = auge
	# Schatten hängen nur am Ort. Sonst blendeten sie bei jedem Umdrehen um.
	_blende_schatten(auge, raeume_ab(auge), 1000.0 if sprung else delta)
	_winkel = {}
	var alles := not _sieh(k, BackstagePlan.raum_bei(auge))
	for s in _spiegel:
		if is_instance_valid(s) and s.laeuft:
			# Seine Kamera steht hinter der Wand, sieht aber den Raum davor
			_sieh(s._kamera, BackstagePlan.raum_bei(s.global_position + s.global_basis.z * 0.3))
	_blende_aus(alles)


## Merkt sich, was diese Kamera sieht. Falsch, wenn sie außerhalb steht.
func _sieh(k: Camera3D, raum: String) -> bool:
	if raum.is_empty():
		return false
	var feld := blickfeld(k)
	_schaue(Vector2(k.global_position.x, k.global_position.z), raum, feld[0], feld[1], "", 0)
	# Was im eigenen Raum steht, sortiert die Karte selbst
	_winkel[raum].append([Vector2.ZERO, Vector2.ZERO, Vector2.ZERO])
	return true


func _blende_aus(alles: bool) -> void:
	for r: String in raeume:
		var da := alles or _winkel.has(r) or not BackstagePlan.RAEUME.has(r)
		for n: Node3D in raeume[r]:
			n.visible = da
		if da:
			for f: Array in _felder[r]:
				var sichtbar: bool = alles or not _winkel.has(r) or _winkel[r].any(func(w: Array) -> bool: return liegt_im_winkel(f[1], w[0], w[1], w[2]))
				# Verdeckte Felder werfen weiter Schatten in das, was man sieht
				f[0].visible = sichtbar or f[2]
				if f[2]:
					f[0].cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if sichtbar else GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY


## Höchstens zwei. Ein neues Licht fängt erst an, wenn ein altes ganz ausgeblendet ist.
func _blende_schatten(auge: Vector3, da: Array[String], delta: float) -> void:
	var hier := BackstagePlan.raum_bei(auge)
	var wert := func(l: Light3D) -> float:
		return l.global_position.distance_to(auge) - (100.0 if lichter[l] == hier else 0.0) - (SCHATTEN_BLEIBT if l.shadow_enabled else 0.0)
	var soll: Array = lichter.keys().filter(func(l: Light3D) -> bool:
		return mit_schatten and (da.is_empty() or lichter[l] in da) and l.global_position.distance_to(auge) < SCHATTEN_BIS + SCHATTEN_AUS)
	soll.sort_custom(func(a: Light3D, b: Light3D) -> bool: return wert.call(a) < wert.call(b))
	soll = soll.slice(0, 1 if hier in NUR_EIGENES else SCHATTEN_HOECHSTENS)
	for l: Light3D in lichter:
		if not l in soll:
			l.shadow_opacity = move_toward(l.shadow_opacity, 0.0, delta / SCHATTEN_BLENDE)
			if l.shadow_opacity <= 0.0 or not mit_schatten:
				l.shadow_opacity = 0.0
				l.shadow_enabled = false
	var an: int = lichter.keys().filter(func(l: Light3D) -> bool: return l.shadow_enabled).size()
	for l: Light3D in soll:
		if not l.shadow_enabled:
			if an >= SCHATTEN_HOECHSTENS:
				continue
			an += 1
			l.shadow_enabled = true
		l.shadow_opacity = move_toward(l.shadow_opacity, 1.0, delta / SCHATTEN_BLENDE)


## Linker und rechter Rand des Bildes von oben gesehen, mit etwas Rand. Zweimal Vector2.ZERO heißt: ringsum,
## etwa beim steilen Blick nach unten oder oben.
static func blickfeld(k: Camera3D) -> Array[Vector2]:
	var ringsum: Array[Vector2] = [Vector2.ZERO, Vector2.ZERO]
	var nach := k.get_camera_projection().inverse()
	var vorn := Vector2(-k.global_basis.z.x, -k.global_basis.z.z)
	if vorn.length() < 0.2:
		return ringsum
	var links := 0.0
	var rechts := 0.0
	for x: float in [-1.0, 1.0]:
		for y: float in [-1.0, 1.0]:
			var p := nach * Vector4(x, y, 0.5, 1.0)
			var strahl := Vector3(p.x, p.y, p.z) / p.w
			strahl = k.global_basis * (strahl if strahl.z < 0.0 else -strahl)
			var w := vorn.angle_to(Vector2(strahl.x, strahl.z))
			links = minf(links, w)
			rechts = maxf(rechts, w)
	links -= deg_to_rad(BLICKRAND)
	rechts += deg_to_rad(BLICKRAND)
	if rechts - links > deg_to_rad(170.0):
		return ringsum
	return [vorn.rotated(links), vorn.rotated(rechts)]


## Liegt etwas von der Fläche zwischen links und rechts?
static func liegt_im_winkel(flaeche: Rect2, links: Vector2, rechts: Vector2, von: Vector2) -> bool:
	if links == Vector2.ZERO:
		return true
	var ecken := [flaeche.position, flaeche.end, Vector2(flaeche.position.x, flaeche.end.y), Vector2(flaeche.end.x, flaeche.position.y)]
	return ecken.any(func(e: Vector2) -> bool: return links.cross(e - von) >= 0.0) and ecken.any(func(e: Vector2) -> bool: return rechts.cross(e - von) <= 0.0)


## Alle Räume, von denen man hier etwas sehen kann, gleich wohin man schaut. Leer heißt: außerhalb, dann zählt alles.
func raeume_ab(ort: Vector3) -> Array[String]:
	_winkel = {}
	var raum := BackstagePlan.raum_bei(ort)
	if not raum.is_empty():
		_schaue(Vector2(ort.x, ort.z), raum, Vector2.ZERO, Vector2.ZERO, "", 0)
	var liste: Array[String] = []
	liste.assign(_winkel.keys())
	return liste


## Durch jede Öffnung weiter, solange im Blickwinkel zwischen links und rechts noch etwas von ihr liegt
func _schaue(von: Vector2, raum: String, links: Vector2, rechts: Vector2, her: String, tiefe: int) -> void:
	_winkel.get_or_add(raum, []).append([links, rechts, von])
	if tiefe > 6:
		return
	for t: Dictionary in BackstagePlan.TUEREN + BackstagePlan.FENSTER:
		if not raum in [t.a, t.b]:
			continue
		var weiter: String = t.b if t.a == raum else t.a
		var tuer: String = t.get("name", "")
		if weiter == her or not tuer.is_empty() and not tueren[tuer].offen and _seit.get(tuer, 0.0) <= 0.0:
			continue
		var halb: Vector2 = (Vector2(1, 0) if t.laengs else Vector2(0, 1)) * (t.breite / 2.0 + RAND)
		var a: Vector2 = t.ort - halb - von
		var b: Vector2 = t.ort + halb - von
		# Wer in der Öffnung steht, sieht dahinter alles, was im Bild ist
		if absf(a.cross(b)) < 0.5 * a.distance_to(b) and ((a + b) / 2.0).length() < a.distance_to(b) / 2.0 + 0.5:
			_schaue(von, weiter, links, rechts, raum, tiefe + 1)
			continue
		if a.cross(b) < 0.0:
			var c := a
			a = b
			b = c
		if links != Vector2.ZERO:
			var enger := _schneide(links, rechts, a, b)
			if enger.is_empty():
				continue
			a = enger[0]
			b = enger[1]
		_schaue(von, weiter, a, b, raum, tiefe + 1)


## Der Teil der Öffnung zwischen a und b, der im Blickwinkel liegt. Gerechnet ab der Mitte des Blickwinkels,
## damit auch stimmt, was hinter dem Auge liegt.
static func _schneide(links: Vector2, rechts: Vector2, a: Vector2, b: Vector2) -> Array[Vector2]:
	var halb := links.angle_to(rechts) / 2.0
	var mitte := links.rotated(halb)
	var von := mitte.angle_to(a)
	var weit := a.angle_to(b)
	for w: float in [von, von - TAU]:
		var l := maxf(w, -halb)
		var r := minf(w + weit, halb)
		if l < r:
			return [mitte.rotated(l), mitte.rotated(r)]
	return []
