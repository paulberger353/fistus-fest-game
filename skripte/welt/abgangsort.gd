class_name Abgangsort
extends Node3D
## Ein Ort, an dem Fistus einen Gegner unterbringen kann: Klo, Theke, Container und so weiter.
## Der Ursprung liegt am Boden in der Mitte des Dings, +z zeigt zu Fistus. Den Ablauf steuert Abgang.

const DATEI := "abgang"
## vorn: bis hier reicht das Ding nach +z. halb: so weit kann man sich seitlich davor verschieben.
## rundum: geht von zwei Seiten (2) oder von überall (3). kopf, beine, bauch: gestreckter Körper am Ziel. sitz: Hosenboden am Ziel.
## raus: hier kommt er wieder auf die Füße. pose: Bewegung dabei
const ARTEN := {
	"dixi": {"vorn": 0.62, "kopf": Vector3(0, 1.0, -0.3), "beine": Vector3(0, 0.1, 1), "bauch": Vector3.DOWN, "raus": 1.25},
	"container": {"vorn": 0.76, "kopf": Vector3(0, 0.42, 0.18), "beine": Vector3(0, 1, 0.14), "bauch": Vector3.BACK, "raus": 1.35},
	"imbiss": {"vorn": 0.26, "halb": 0.95, "platte": 1.17, "raus": 0.95},
	"einkaufswagen": {"vorn": 0.45, "rundum": 3, "sitz": Vector3(0, 0.62, 0.05), "weit": 4.0, "raus": 1.0},
	"theke": {"vorn": 0.5, "halb": 4.5, "platte": 1.16, "raus": 1.05},
	"klo": {"vorn": 0.33, "kopf": Vector3(0, 0.2, 0.05), "beine": Vector3(0, 1, -0.03), "bauch": Vector3.BACK, "raus": 1.35},
	"box": {"vorn": 0.32, "kopf": Vector3(0, 0.86, -0.1), "beine": Vector3(0, 0.02, 1), "bauch": Vector3.DOWN, "raus": 1.1},
	"buffet": {"vorn": 0.46, "halb": 1.2, "rundum": 2, "platte": 0.9, "raus": 1.1},
	"popcorn": {"vorn": 0.3, "kopf": Vector3(0, 1.08, -0.02), "beine": Vector3(0, -0.62, 0.8), "bauch": Vector3.DOWN, "raus": 1.1},
	"fritteuse": {"vorn": 0.39, "sitz": Vector3(0, 1.17, 0.04), "raus": 0.95},
	"thron": {"vorn": 0.95, "sitz": Vector3(0, 0.38, -0.04), "raus": 1.75},
	"kleiderstange": {"vorn": 0.36, "rundum": 2, "halb": 0.7, "fuesse": Vector3(0, 0.05, 0.08), "weit": 1.4, "raus": 1.1},
	"eiswanne": {"vorn": 0.68, "rundum": 2, "kopf": Vector3(-0.86, 0.62, 0), "beine": Vector3(1, -0.12, 0), "bauch": Vector3.UP, "raus": 1.15},
	"trommel": {"vorn": 0.7, "kopf": Vector3(0, 0.44, 0.1), "beine": Vector3(0, -0.2, 1), "bauch": Vector3.DOWN, "raus": 1.3},
}
## Höhe des Hosenbodens in der Bewegung „sitzen"
const SITZHOEHE := 0.46
## So lange plumpst er heraus, in Sekunden
const FALL := 0.4
## Die nächsten Rufe aus Klo, Container und Trommel
static var _ruf_ab := 0.0

var art := ""
## Name im Spielstand, nur für Festes. Zerstörbares merkt sich selbst.
var kennung := ""
var objekt: Node3D
var ramponiert := false
## Wer hier gerade landet oder steckt
var opfer: Kaempfer
## Udo lässt sich hier je Kampf nur einmal hineinschubsen
var war_drin: Kaempfer

var _schaden: MeshInstance3D
var _schimmer: MeshInstance3D
## Ausrichtung für diesen Abgang: +z zeigt dorthin, wo Fistus steht
var _lage := Transform3D.IDENTITY
var _seit := 0.0
var _bis := 0.0
var _rollt := 0.0
var _objekt_bei := Vector3.ZERO
var _steckt := false
## Lage des Steckenden, gemessen am Ding, wenn es mit ihm umkippt
var _lokal := Transform3D.IDENTITY
var _uhr := 0.0
## Er plumpst gerade heraus: von wo, wohin, seit wann
var _fall_von := Transform3D.IDENTITY
var _fall_zu := Transform3D.IDENTITY
var _fall := -1.0


## dreh in Grad: Bei 0 steht Fistus südlich davon, also bei +z. nummer unterscheidet Gleiches im Spielstand.
static func neu(zone: Node, art_: String, ort: Vector3, dreh := 0.0, objekt_: Node3D = null, nummer := 1, haus := "") -> Abgangsort:
	var o := Abgangsort.new()
	o.art = art_
	o.name = "Abgang_%s_%d" % [art_, nummer]
	o.position = ort
	o.rotation_degrees.y = dreh
	o.objekt = objekt_
	if not objekt_ is Zerstoerbar:
		o.kennung = "ort_%s_%s_%d" % [haus, art_, nummer]
	zone.add_child(o)
	return o


func _ready() -> void:
	add_to_group("abgangsorte")
	_lage = global_transform
	set_process(false)
	ramponiert = not kennung.is_empty() and kennung in Spiel.stand.zerstoert
	if ramponiert or art == "fritteuse":
		_zeige_schaden()


func wert(name_: String) -> String:
	return Werte.wort(DATEI, art + "." + name_) if Werte.gibt_es(DATEI, art + "." + name_) else ""


func bahn() -> String:
	return wert("bahn")


func steckt() -> bool:
	return Werte.ja(DATEI, art + ".steckt")


func wort() -> String:
	return Texte.text("wort.abgang_" + art)


func frei() -> bool:
	if is_instance_valid(opfer) or objekt != null and not is_instance_valid(objekt):
		return false
	if objekt is Zerstoerbar:
		return not objekt.kaputt
	if objekt is Grossgeraet:
		return objekt.laeuft <= 0.0 and objekt.leer <= 0.0
	return true


## Geht er von hier aus? Sonst steht Fistus dahinter oder daneben.
func lage_fuer(von: Vector3) -> Transform3D:
	var rund: int = ARTEN[art].get("rundum", 1)
	var hin := global_transform.affine_inverse() * von
	if rund == 3:
		return Transform3D(Basis(Vector3.UP, atan2(von.x - global_position.x, von.z - global_position.z)), global_position)
	if rund == 2 and hin.z < 0.0:
		return global_transform * Transform3D(Basis(Vector3.UP, PI), Vector3.ZERO)
	return global_transform


## Die Stelle am Ort, die Fistus am nächsten ist
func stelle(von: Vector3) -> Vector3:
	var l := lage_fuer(von)
	return l * Vector3(_quer_bei(l, von), 0, 0)


func _quer_bei(l: Transform3D, von: Vector3) -> float:
	var halb: float = ARTEN[art].get("halb", 0.0)
	return clampf((l.affine_inverse() * von).x, -halb, halb)


func steht_davor(von: Vector3) -> bool:
	var hin := lage_fuer(von).affine_inverse() * von
	return hin.z > float(ARTEN[art].vorn) * 0.5 and absf(hin.y) < 1.0


## Nichts Festes zwischen Fistus und dem Ort. Der Ort selbst zählt nicht.
func sichtbar_von(f: Fistus) -> bool:
	var l := lage_fuer(f.global_position)
	var ziel := l * Vector3(_quer_bei(l, f.global_position), 1.45, float(ARTEN[art].vorn) + 0.12)
	var von := Vector3(f.global_position.x, ziel.y, f.global_position.z)
	if von.distance_to(ziel) < 0.15 or (l.affine_inverse() * von).z < float(ARTEN[art].vorn) + 0.2:
		return true
	var ohne: Array[RID] = [f.get_rid()]
	if objekt is CollisionObject3D:
		ohne.append(objekt.get_rid())
	return get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(von, ziel, Kaempfer.EBENE_WELT, ohne)).is_empty()


## Hier hängt die Tafel, und hierhin schaut er beim Ausholen
func blickpunkt(von: Vector3) -> Vector3:
	return stelle(von) + Vector3.UP * clampf(_hoehe_ziel(), 0.55, 1.3)


func _hoehe_ziel() -> float:
	var a: Dictionary = ARTEN[art]
	if a.has("platte"):
		return a.platte
	return a.sitz.y if a.has("sitz") else a.fuesse.y + 1.1 if a.has("fuesse") else maxf(a.kopf.y, 0.6)


# --- Ablauf ---------------------------------------------------------------

## Ab jetzt gehört der Ort diesem Opfer
func beginne(wer: Kaempfer, von: Vector3) -> void:
	opfer = wer
	_lage = lage_fuer(von)
	var halb: float = ARTEN[art].get("halb", 0.0)
	_seit = _quer_bei(_lage, von)
	_bis = _seit
	if ARTEN[art].has("platte"):
		# Zur längeren Seite hin, höchstens 3 m
		_bis = _seit + (-1.0 if _seit > 0.0 else 1.0) * minf(3.0, halb + absf(_seit))
	_rollt = 0.0
	if ARTEN[art].has("weit"):
		_objekt_bei = objekt.global_position
		_rollt = _platz_dahinter(ARTEN[art].weit)


## So weit kann es nach hinten rollen, ohne in etwas zu fahren
func _platz_dahinter(weit: float) -> float:
	var hoch := Vector3.UP * 0.35
	var raum := get_world_3d().direct_space_state
	var ohne: Array[RID] = [objekt.get_rid()]
	for x: float in [-0.35, 0.0, 0.35]:
		var von := _lage * Vector3(x, 0, 0) + hoch
		var da := raum.intersect_ray(PhysicsRayQueryParameters3D.create(von, von - _lage.basis.z * (weit + 1.0), Kaempfer.EBENE_WELT, ohne))
		if not da.is_empty():
			weit = minf(weit, maxf(von.distance_to(da.position) - 1.0, 0.0))
	return weit


func pose() -> String:
	return "sitzen" if ARTEN[art].has("sitz") else "panik" if ARTEN[art].has("fuesse") else "kopfueber"


## Lage des Opfers im Flug, anteil 0 bis 1. Zum Rollen fährt das Ding gleich mit.
func im_flug(a: Transform3D, anteil: float) -> Transform3D:
	var d: Dictionary = ARTEN[art]
	match bahn():
		"entlang":
			return Abgangsbahn.entlang(a, _auf_platte(_seit), _auf_platte(_bis), anteil, 0.35)
		"durch":
			return Abgangsbahn.durch(a, am_ziel(), anteil)
		"rollen":
			var weg := Abgangsbahn.gerollt(anteil) * _rollt
			objekt.global_position = _objekt_bei - _lage.basis.z * weg
			var drin := _lage * (Transform3D(Basis(Vector3.UP, sin(anteil * 9.0) * 0.5), Vector3.ZERO) if d.has("fuesse") else Transform3D.IDENTITY) * _ziel()
			var l := Abgangsbahn.hinein(a, drin, minf(anteil / 0.35, 1.0), 0.3, drin.basis)
			return l.translated(-_lage.basis.z * weg)
	var ziel := am_ziel()
	# Die Beine schwingen zur Seite, nicht vor die Kamera
	var quer := (_lage * Abgangsbahn.gestreckt(Vector3.ZERO, Vector3(-0.85, 0.5, 0.2), Vector3.DOWN)).basis if not d.has("sitz") else ziel.basis
	return Abgangsbahn.hinein(a, ziel, anteil, 0.45, quer)


func am_ziel() -> Transform3D:
	if bahn() == "entlang":
		return _auf_platte(_bis)
	return _lage.translated(-_lage.basis.z * _rollt) * _ziel()


func _ziel() -> Transform3D:
	var d: Dictionary = ARTEN[art]
	if d.has("sitz"):
		var nach_hinten := -0.3 if art == "thron" else 0.0
		var kipp := Basis(Vector3.RIGHT, nach_hinten) * Basis(Vector3.UP, PI)
		return Transform3D(kipp, d.sitz - kipp * Vector3(0, SITZHOEHE, 0))
	if d.has("fuesse"):
		return Transform3D(Basis(Vector3.UP, PI), d.fuesse + Vector3(_seit, 0, 0))
	return Abgangsbahn.gestreckt(d.kopf, d.beine, d.bauch)


func _auf_platte(x: float) -> Transform3D:
	var hin := signf(_bis - _seit) if _bis != _seit else 1.0
	var hoch: float = ARTEN[art].platte + 0.14
	return _lage * Abgangsbahn.gestreckt(Vector3(x + hin * 0.85, hoch, 0.06), Vector3(-hin, -0.02, 0), Vector3.DOWN)


## Hier steht oder liegt er danach: vor dem Ding, notfalls am nächsten freien Punkt. Immer auf dem Boden.
func raus() -> Vector3:
	var p := _lage.translated(-_lage.basis.z * _rollt) * Vector3(_bis, 0, ARTEN[art].raus)
	var frei_ := NavigationServer3D.map_get_closest_point(get_world_3d().navigation_map, p)
	if absf(frei_.y - p.y) < 0.9 and frei_.distance_to(p) < 2.0:
		p = Vector3(frei_.x, p.y, frei_.z)
	var von := p + Vector3.UP * 0.9
	var da := get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(von, von + Vector3.DOWN * 2.6, Kaempfer.EBENE_WELT))
	return da.position if not da.is_empty() else p


## Am Boden liegt er quer vor dem Ding, auf der Seite mit mehr Platz
func liegend() -> Transform3D:
	var p := raus()
	var bester := _lage.basis.x
	var raum := get_world_3d().direct_space_state
	var weit := -1.0
	for r: Vector3 in [_lage.basis.x, -_lage.basis.x, _lage.basis.z]:
		var von := p + Vector3.UP * 0.25
		var da := raum.intersect_ray(PhysicsRayQueryParameters3D.create(von, von + r * 2.0, Kaempfer.EBENE_WELT))
		var w := von.distance_to(da.position) if not da.is_empty() else 2.0
		if w > weit + 0.2:
			weit = w
			bester = r
	# Er fällt auf den Rücken, also schaut er von dort weg
	return Abgangsbahn.aufrecht(p, -bester)


## Der Aufprall: Klang, Teilchen, Schaden. Ab hier gibt es kein Zurück mehr.
func pralle() -> void:
	var ort := am_ziel() * Vector3(0, Abgangsbahn.LANG, 0) if not ARTEN[art].has("sitz") else am_ziel() * Vector3(0, SITZHOEHE, 0)
	if objekt is Zerstoerbar:
		objekt.fallrichtung = _lage.basis.x if art == "einkaufswagen" else -_lage.basis.z
		objekt.zerstoere(false)
	elif objekt is Grossgeraet:
		objekt.loese_aus(false)
	_ramponiere()
	for k: String in ["klang", "klang_dazu"]:
		if not wert(k).is_empty():
			Ton.spiele(wert(k), ort, "einrichtung")
	if not wert("klang_danach").is_empty():
		get_tree().create_timer(0.3, false).timeout.connect(func() -> void: Ton.spiele(wert("klang_danach"), ort, "einrichtung"))
	if objekt and objekt.is_in_group("kloschuessel"):
		Kloschuessel.spuele(objekt)
	Ramponiert.spritze(wert("teilchen"), ort, _lage.basis.z)
	if opfer and opfer.figur:
		Ramponiert.andenken(art, opfer.figur)


func _ramponiere() -> void:
	if ramponiert or kennung.is_empty():
		return
	ramponiert = true
	Ereignisse.zerstoert.emit(kennung, global_position)
	_zeige_schaden()


func _zeige_schaden() -> void:
	if _schaden == null:
		_schaden = MeshInstance3D.new()
		_schaden.material_override = Materialien.hole("Kulisse")
		_schaden.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_schaden.visibility_range_end = 30.0
		add_child(_schaden)
	_schaden.mesh = Ramponiert.netz(art, ramponiert)
	if ARTEN[art].has("platte") and _bis != _seit:
		_schaden.position.x = (_seit + _bis) / 2.0


## Er bleibt stecken, bis seine Liegezeit um ist
func halte_fest() -> void:
	_steckt = true
	opfer.steckt_in = self
	var ding := _bewegt()
	_lokal = ding.affine_inverse() * am_ziel()
	_uhr = 0.0
	set_process(true)


## Was mit ihm umkippt
func _bewegt() -> Transform3D:
	return objekt.modell().global_transform if objekt is Zerstoerbar and objekt.modell() else global_transform


func _process(delta: float) -> void:
	if not is_instance_valid(opfer):
		_vergiss()
		return
	if _fall >= 0.0:
		_plumpse(delta)
		return
	_uhr += delta
	# Wer nie von selbst aufsteht, bleibt danach wenigstens davor liegen
	if opfer.bleibt_liegen and not opfer.ist_boss and _uhr > opfer.liege_zeit:
		gib_frei()
		return
	# Er zappelt, erst wild, dann nur noch ab und zu
	var wild := exp(-_uhr * 0.5) * 0.09 + 0.02 * maxf(sin(_uhr * 0.9), 0.0)
	var wackelt := Basis(Vector3.FORWARD, sin(_uhr * 9.0) * wild)
	var l := _bewegt() * _lokal
	var kopf := l * Vector3(0, Abgangsbahn.LANG, 0)
	var b := l.basis * wackelt
	opfer.global_transform = Transform3D(b, kopf - b * Vector3(0, Abgangsbahn.LANG, 0))
	if opfer.liegt and Spiel.fistus and _uhr > 2.5 and Spiel.szene == null and art != "thron":
		var jetzt := Time.get_ticks_msec() / 1000.0
		if jetzt > _ruf_ab and opfer.global_position.distance_to(Spiel.fistus.global_position) < Werte.zahl(DATEI, "abgang.ruf_weite"):
			_ruf_ab = jetzt + Werte.zahl(DATEI, "abgang.ruf_abstand")
			opfer.sagt(Texte.zufall("abgang.steckt"))


## Hier braucht jemand sofort den Platz: Er liegt gleich davor
func wirf_raus() -> void:
	gib_frei()
	if _fall >= 0.0:
		_plumpse(FALL)


## Er muss ganz aus der Kabine: Er liegt draußen davor, wo gleich keiner kniet
func raeume() -> void:
	var wer := opfer
	wirf_raus()
	var karte := get_world_3d().navigation_map
	for weit: float in [3.0, 3.6, 4.2]:
		for quer: float in [0.0, -1.2, 1.2]:
			var p := global_transform * Vector3(quer, 0, weit)
			var da := NavigationServer3D.map_get_closest_point(karte, p)
			if Kaempfer.weit(da, p) < 0.15:
				wer.global_position = Vector3(p.x, wer.global_position.y, p.z)
				return


## Wer an dieser Stelle steckt, ist für einen Film kurz nicht da. Gibt zurück, wer danach wieder zu sehen sein muss.
static func verstecke(baum: SceneTree, ort: Vector3) -> Array[Node3D]:
	var weg: Array[Node3D] = []
	for o: Abgangsort in baum.get_nodes_in_group("abgangsorte"):
		if is_instance_valid(o.opfer) and o.opfer.visible and o.global_position.distance_to(ort) < 1.0:
			o.opfer.visible = false
			weg.append(o.opfer)
	return weg


## Steckt an dieser Schüssel schon einer, dann die nächste freie daneben. Sind alle besetzt, fliegt der in dieser hier hinaus.
static func freie_kabine(baum: SceneTree, davor: Vector3) -> Vector3:
	var schuessel := Kloschuessel.bei(davor, baum)
	var beste: Abgangsort = null
	for o: Abgangsort in baum.get_nodes_in_group("abgangsorte"):
		if o.art == "klo" and o.frei() and (beste == null or o.global_position.distance_to(davor) < beste.global_position.distance_to(davor)):
			beste = o
	if beste == null and schuessel:
		for o: Abgangsort in baum.get_nodes_in_group("abgangsorte"):
			if o.art == "klo" and o.objekt == schuessel and is_instance_valid(o.opfer):
				o.raeume()
	return davor + (beste.global_position - schuessel.global_position).slide(Vector3.UP) if beste and schuessel else davor


## Seine Zeit ist um: Er plumpst heraus und liegt dann davor am Boden
func gib_frei() -> void:
	if _fall >= 0.0 or not is_instance_valid(opfer):
		return
	_fall = 0.0
	_fall_von = opfer.global_transform.orthonormalized()
	_fall_zu = liegend()


func _plumpse(delta: float) -> void:
	_fall += delta
	opfer.global_transform = Abgangsbahn.hinein(_fall_von, _fall_zu, _fall / FALL, 0.1, _fall_zu.basis)
	if _fall < FALL:
		return
	var wer := opfer
	_vergiss()
	wer.global_transform = _fall_zu
	wer.liege_zeit = maxf(wer.liege_zeit, 0.3)
	if wer.figur:
		wer.figur.lege_hin()
	Ton.spiele("koerper_faellt", wer.global_position, "koerper")


## Der Ort ist fertig mit ihm, wo auch immer er jetzt liegt
func _vergiss() -> void:
	if is_instance_valid(opfer) and opfer.steckt_in == self:
		opfer.steckt_in = null
	opfer = null
	_steckt = false
	_fall = -1.0
	set_process(false)


## Abgebrochen, bevor etwas passiert ist: alles wie vorher
func brich_ab() -> void:
	if ARTEN[art].has("weit") and is_instance_valid(objekt) and not objekt.kaputt:
		objekt.global_position = _objekt_bei
	_rollt = 0.0
	_bis = _seit
	_vergiss()


func fertig() -> void:
	if not _steckt:
		_vergiss()


# --- Schimmer -------------------------------------------------------------

## Trägt Fistus jemanden, leuchtet der Rand des Orts ruhig und warm
func schimmere(an: bool) -> void:
	if an == (_schimmer != null):
		return
	if not an:
		_schimmer.queue_free()
		_schimmer = null
		return
	_schimmer = MeshInstance3D.new()
	_schimmer.mesh = Ramponiert.rahmen(art)
	_schimmer.material_override = Ramponiert.leuchtstoff()
	_schimmer.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_schimmer)
