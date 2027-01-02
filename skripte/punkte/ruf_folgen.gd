class_name RufFolgen
extends RefCounted
## Was ein Gerücht in der Zone anrichtet (L-HUMOR-08): Fans, Geschenke, Ralles Eimer, blaue Augen, Löscher und Pappschilder.
## Alles kommt einmal, nichts davon gibt Punkte.

const STIMME := preload("res://skripte/figuren/stimme.gd")
## Die drei Plätze an der Theke, siehe gastplaetze in zone2.gd
const THEKENPLAETZE: Array[Vector3] = [Vector3(-9.9, 0, -4.4), Vector3(-9.9, 0, -5.8), Vector3(-9.6, 0, 0.4)]
## Sprecherstimme -> Art und ein Modell, das mit ihr redet
const MODELLE := {"mann_1": ["meckerer", "gast_08"], "mann_2": ["schlaeger", "gast_15"], "mann_3": ["aengstlich", "gast_22"], "mann_4": ["meckerer", "gast_05"],
	"frau_1": ["meckerer", "gast_06"], "frau_2": ["schlaeger", "gast_17"], "frau_4": ["meckerer", "gast_09"]}
const THEKE_HOCH := 1.15
## Mitte des linken Auges, bei allen Gästen auf 2 mm gleich
const AUGE := Vector2(0.046, 1.668)
## Hier schiebt Ralle den Eimer hin, erst steht er unter der Theke
const EIMER := Vector3(-10.15, 0, -3.1)
const EIMER_VORHER := Vector3(-10.95, 0, -3.1)
## Anrichte in der Küche neben dem Roadie, der seine Ruhe will
const TELLER := Vector3(8.5, 0.925, 2.02)
## Wo die Rächer auftreten, sobald Fistus dort nicht hinsieht
const AUFTRITTE := {"dixi": [Vector3(4.0, 0, 14.2), Vector3(2.2, 0, 16.5), Vector3(-12.0, 0, 11.0), Vector3(-4.6, 0, 13.4)],
	"bierpong": [Vector3(1.0, 0, -4.5), Vector3(1.0, 0, 0.4), Vector3(13.5, 0, -11.0), Vector3(26.5, 0, 0.0), Vector3(38.0, 0, 5.0)]}
## Pappschilder in der ersten Reihe vor der Bühne
const SCHILDER: Array[Vector3] = [Vector3(-2.9, 0, -11.15), Vector3(3.2, 0, -11.15)]
## Das Bier kommt aus der Menge und landet am Bühnenrand
const BIER_VON := Vector3(2.4, 1.9, -10.2)
const BIER_NACH := Vector3(2.0, 1.01, -13.5)

var ruf: Ruf
var zone: Zone
var eimer: Node3D
## Gerücht.Stimme -> wer den Satz sagen soll
var feste := {}
var _eimer_steht := false
var _schilder: Array[Node3D] = []
var _rufer: Node3D
var _seit := 0.0
var _paar := -1.0
var _stand_hoch := 0.0


func _init(ruf_: Ruf) -> void:
	ruf = ruf_
	zone = ruf_.zone


## stelle: wo das Plakat hängt, leer heißt: nirgends
func stelle_auf(kennung: String, stelle: Dictionary) -> void:
	# Seine Zufallszüge verschieben niemandem sonst etwas
	var zug: int = Spiel.zufall.state
	match kennung:
		"tuersteher":
			_stelle_fan(kennung, "mann_2", "flasche_braun", Vector3(4.9, 0, 5.3))
		"thomas":
			_stelle_fan(kennung, "mann_4", "flasche_gruen", Vector3(-5.2, 0, 5.2))
		"schlange": _stelle_zeugen()
		"pinkeln": _stelle_eimer()
		"buffet": _stelle_teller()
		"feuer": _haenge_loescher(stelle)
		"thron":
			if zone.nummer == 4 and zone.freies_spiel == null:
				_stelle_schilder()
	if zone.nummer != 3:
		for stimme: String in Ruf.TATEN[kennung].stimmen:
			_sorge_fuer(kennung, stimme)
	Spiel.zufall.state = zug


func _im_club() -> bool:
	return zone.nummer == 2 or zone.nummer == 4 and zone.freies_spiel != null


func _im_haus(art: Variant) -> Node:
	for k in zone.get_tree().get_nodes_in_group("figuren"):
		if is_instance_of(k, art) and not k.is_queued_for_deletion():
			return k
	return null


# --- Leute ------------------------------------------------------------------

## Ein Gast mit Rolle tritt an die Stelle eines gewöhnlichen, möglichst nah an ort
func _stelle(g: Gast, ort: Vector3) -> void:
	g.set_meta("ruf", true)
	var frei := zone.plaetze.filter(_tauschbar)
	if frei.is_empty():
		g.free()
		return
	frei.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.ort.distance_squared_to(ort) < b.ort.distance_squared_to(ort))
	var p: Dictionary = frei[0]
	ruf.baue_ungesehen(p.ort + Vector3.UP * 1.2, func() -> void:
		# Bis Fistus wegsah, kann dort viel passiert sein
		if not _tauschbar(p):
			_stelle(g, ort)
			return
		var bisher: Variant = p.get("wer")
		if is_instance_valid(bisher):
			bisher.verlasse_platz()
			bisher.queue_free()
		var zug: int = Spiel.zufall.state
		zone.stelle_gast(p, g)
		Spiel.zufall.state = zug)


## Ein Stehplatz, der leer ist oder an dem ein gewöhnlicher Gast gerade nichts Besseres zu tun hat
func _tauschbar(p: Dictionary) -> bool:
	var wer: Variant = p.get("wer")
	return not p.has("sitz") and p.ort.y < 1.0 and (not is_instance_valid(wer) or wer is Gast and wer.get_script() == Gast and wer.kennung.is_empty() and not wer.has_meta("ruf") and wer.tut == Gast.Tut.ALLTAG and not (wer.liegt or wer.gepackt or wer.fliegt or wer.wuetend))


static func _gast(stimme: String) -> Gast:
	var m: Array = MODELLE[stimme]
	var g := Gast.neu(m[0])
	g.nimm_modell(m[1])
	g.kleider.clear()
	return g


func _stelle_fan(kennung: String, stimme: String, geschenk: String, ort: Vector3) -> void:
	if not ruf.schon("geschenk." + kennung):
		_stelle(Fan.neuer(kennung, stimme, MODELLE[stimme][0], MODELLE[stimme][1], geschenk), ort)


## Drei aus der Schlange haben je ein blaues Auge. Einer gibt Fistus dafür einen aus.
func _stelle_zeugen() -> void:
	var i := 0
	for stimme: String in ["mann_1", "frau_2", "mann_2"]:
		var g: Gast
		if stimme == "mann_2" and not ruf.schon("geschenk.schlange"):
			g = Fan.neuer("schlange", stimme, "schlaeger", "gast_14", "schnaps")
		else:
			g = _gast(stimme)
			g.sache = Sache.neu("becher")
		g.steht_fest = true
		g.ready.connect(func() -> void: blaues_auge(g.figur))
		feste["schlange." + stimme] = g
		_stelle(g, THEKENPLAETZE[i])
		i += 1


## Spielt hier niemand mit dieser Stimme mit, kommt einer dazu
func _sorge_fuer(kennung: String, stimme: String) -> void:
	if not MODELLE.has(stimme) or feste.has(kennung + "." + stimme) or ruf.schon(kennung + "." + stimme) or zone.plaetze.is_empty():
		return
	for k in zone.get_tree().get_nodes_in_group("figuren"):
		if k is Gast and k.kennung.is_empty() and not k is Fan and not k.is_queued_for_deletion() and Sprecher.fuer(k) == stimme and k.global_position.y < 2.0:
			return
	var g := _gast(stimme)
	g.gib_etwas()
	_stelle(g, {"frau_1": Vector3(1.9, 0, 5.2), "frau_4": Vector3(-3.8, 0, 5.3), "mann_1": Vector3(-9.6, 0, 0.4), "mann_3": Vector3(6.4, 0, 7.6)}.get(stimme, Vector3.ZERO))


## Wer diesen Satz jetzt sagen könnte: nah genug, ruhig und auf derselben Ebene
func sprecher(kennung: String, stimme: String) -> Kaempfer:
	var fest: Variant = feste.get(kennung + "." + stimme)
	if is_instance_valid(fest) and fest.is_inside_tree() and not fest.liegt and fest.tut == Gast.Tut.ALLTAG and not fest.wuetend:
		return fest if _hoert(fest) else null
	var bester: Kaempfer
	for k in zone.get_tree().get_nodes_in_group("figuren"):
		if k is Fan and k.verschenkt() or not _hoert(k) or Sprecher.fuer(k) != stimme:
			continue
		if k is Gast and k.kennung.is_empty() and k.tut == Gast.Tut.ALLTAG or k is Roadie:
			if bester == null or k.abstand(Spiel.fistus) < bester.abstand(Spiel.fistus):
				bester = k
	return bester


func _hoert(k: Variant) -> bool:
	return k is Gegner and not (k.liegt or k.fliegt or k.gepackt or k.wuetend or k.steht_auf) and not Ton.redet(k) and k.abstand(Spiel.fistus) < Werte.zahl("zonen", "ruf.tuscheln_ab") and k.freie_bahn(Spiel.fistus)


## Verfärbung um das linke Auge. Sie liegt auf dem Gesicht auf, jedes Modell hat andere Wangen.
static func blaues_auge(figur: Figur) -> void:
	var sk := figur.skelett
	var b := BoneAttachment3D.new()
	b.name = "BlauesAuge"
	b.bone_name = "Head"
	sk.add_child(b)
	var ruhe := sk.get_bone_global_rest(sk.find_bone("Head"))
	for m in Kulisse.haenge_an(b, Kulisse.hole("blaues_auge_" + figur.name, 3, func(k: Kulisse) -> void:
			var gesicht := _gesicht(figur)
			k.belag = Kulisse.HAUT
			k.streuung = 0.0
			for ring: Array in [[1.0, 0.8, Color("#7a5a8c")], [0.8, 0.52, Color("#3b3474")]]:
				for i in 12:
					var p := func(schritt: int, r: float) -> Vector3:
						var w := TAU * schritt / 12.0
						return _auf_haut(gesicht, AUGE + Vector2(cos(w) * 0.05, sin(w) * 0.046) * r)
					k.viereck(p.call(i, ring[1]), p.call(i + 1, ring[1]), p.call(i + 1, ring[0]), p.call(i, ring[0]), ring[2]))):
		m.transform = ruhe.affine_inverse()


## Dreiecke rund um das linke Auge, in Ruhehaltung
static func _gesicht(figur: Figur) -> PackedVector3Array:
	var nah := PackedVector3Array()
	var feld := AABB(Vector3(AUGE.x - 0.06, AUGE.y - 0.06, 0.03), Vector3(0.12, 0.12, 0.2))
	for m: MeshInstance3D in figur.skelett.find_children("*", "MeshInstance3D", true, false):
		if m.mesh == null or m.skin == null:
			continue
		var f := m.mesh.get_faces()
		for i in range(0, f.size(), 3):
			if AABB(f[i], Vector3.ZERO).expand(f[i + 1]).expand(f[i + 2]).grow(0.001).intersects(feld):
				nah.append_array([f[i], f[i + 1], f[i + 2]])
	return nah


static func _auf_haut(gesicht: PackedVector3Array, o: Vector2) -> Vector3:
	var vorn := 0.06
	for i in range(0, gesicht.size(), 3):
		var t: Variant = Geometry3D.ray_intersects_triangle(Vector3(o.x, o.y, 0.4), Vector3.FORWARD, gesicht[i], gesicht[i + 1], gesicht[i + 2])
		if t != null:
			vorn = maxf(vorn, t.z)
	return Vector3(o.x, o.y, vorn + 0.0025)


# --- Dinge ------------------------------------------------------------------

## Eine Portion, sie kommt nicht nach und gehört ihm
func _geschenk(kennung: String, art: String, ort: Vector3, dreh := 0.0) -> Vorrat:
	var v := Vorrat.neu("theke", ort, false)
	v.name = "Geschenk_" + kennung
	v.dauer = INF
	v.platz([art], Vector3.ZERO, 1.0, Vector3(0, dreh, 0))
	v.genommen.connect(func(_a: String) -> void: ruf.hake_ab("geschenk." + kennung))
	zone.add_child(v)
	return v


func _stelle_teller() -> void:
	if zone.nummer != 3 or ruf.schon("geschenk.buffet"):
		return
	ruf.baue_ungesehen(TELLER, func() -> void:
		var v := _geschenk("buffet", "bratwurst", TELLER + Vector3.UP * 0.02, 35.0)
		Kulisse.haenge_an(v, Kulisse.hole("ruf_teller", 7, func(k: Kulisse) -> void: k.teller(Vector3(0, -0.02, 0), 0.13))))


func _haenge_loescher(stelle: Dictionary) -> void:
	if stelle.is_empty() or ruf.schon("geschenk.feuer"):
		return
	var ort: Vector3 = stelle.ort + Basis(Vector3.UP, deg_to_rad(stelle.dreh)) * Vector3(0, 0, 0.1)
	ort.y -= 1.05
	ruf.baue_ungesehen(stelle.ort, func() -> void:
		var v := _geschenk("feuer", "loescher", ort, stelle.dreh)
		v.sperrig = true
		v.add_to_group("waffenplatz"))


# --- Ralles Eimer -------------------------------------------------------------

func _stelle_eimer() -> void:
	if not _im_club():
		return
	ruf.baue_ungesehen(EIMER + Vector3.UP * 0.3, func() -> void:
		eimer = Node3D.new()
		eimer.name = "Eimer"
		eimer.position = EIMER_VORHER
		Kulisse.haenge_an(eimer, Kulisse.hole("ruf_eimer", 9, _male_eimer))
		var e := Benutzbar.neu("", Vector3.ZERO)
		e.aktiv = false
		e.grund = Texte.text("wort.eimer")
		e.ragt = 0.34
		eimer.add_child(e)
		zone.add_child(eimer)
		eimer.visible = false
		var ralle := _im_haus(Ralle) as Ralle
		# Kann Ralle nicht mehr schieben, hat er schon vorgesorgt
		if ruf.schon("eimer") or ralle == null or ralle.liegt or ralle.wuetend:
			_eimer_da(true))


static func _male_eimer(k: Kulisse) -> void:
	k.belag = Kulisse.LACK
	var blau := Color("#35688f")
	k.drehteil(Vector3.ZERO, [[0.0, 0.115], [0.02, 0.12], [0.3, 0.155], [0.3, 0.172], [0.325, 0.172], [0.325, 0.15], [0.05, 0.112]], blau, 12)
	k.belag = Kulisse.NASS
	for i in 12:
		var a := Vector3(cos(TAU * i / 12.0), 0, sin(TAU * i / 12.0)) * 0.112
		var b := Vector3(cos(TAU * (i + 1) / 12.0), 0, sin(TAU * (i + 1) / 12.0)) * 0.112
		k.dreieck(Vector3(0, 0.05, 0), a + Vector3.UP * 0.05, b + Vector3.UP * 0.05, Color("#20435e"))
	k.belag = Kulisse.METALL
	# Der Bügel hängt herunter
	var davor := Vector3.ZERO
	for i in 9:
		var w := PI * i / 8.0
		var p := Vector3(cos(w) * 0.168, 0.3 - sin(w) * 0.06, sin(w) * 0.19)
		if i > 0:
			k.rohr(davor, p, 0.005, Color("#a8acb0"), 5)
		davor = p


func _eimer_da(mit_zettel: bool) -> void:
	_eimer_steht = true
	eimer.visible = true
	eimer.position = EIMER
	eimer.add_to_group("klo")
	ruf.hake_ab("eimer")
	if mit_zettel and eimer.get_node_or_null("Zettel") == null:
		var z := Aushang.zettel(Texte.text("ruf.zettel"))
		z.name = "Zettel"
		z.position = Vector3(0.163, 0.2, 0)
		z.rotation_degrees = Vector3(-6, 90, 3)
		eimer.add_child(z)


func _schiebe_eimer() -> void:
	_eimer_steht = true
	eimer.visible = true
	Ton.spiele("kisten_rutschen", EIMER, "einrichtung")
	var t := eimer.create_tween()
	t.tween_property(eimer, "position", EIMER, 0.8).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	t.tween_callback(_eimer_da.bind(false))


func bei_schandtat(art: String, ort: Vector3) -> void:
	if art != "klo" or not is_instance_valid(eimer) or not _eimer_steht or eimer.global_position.distance_to(ort) > 2.6 or ruf.schon("geschenk.pinkeln"):
		return
	ruf.hake_ab("geschenk.pinkeln")
	var ralle := _im_haus(Ralle) as Ralle
	if ralle and not ralle.liegt and not ralle.wuetend:
		ralle.sagt(Texte.text("ruf.pinkeln.spitzer"))
		# Und danach herrscht einen Moment Ruhe
		ralle._grantelt = maxf(ralle._grantelt, 8.0)
	_geschenk("pinkeln", "schnaps", Vector3(-10.85, THEKE_HOCH, -3.3))
	Ton.spiele("flasche_abgestellt", Vector3(-10.85, THEKE_HOCH, -3.3))


# --- Vor der Bühne --------------------------------------------------------------

func _stelle_schilder() -> void:
	var texte := Texte.alle("ruf.schild")
	for i in SCHILDER.size():
		var s := Aushang.pappschild(texte[i])
		s.name = "Pappschild_%d" % (i + 1)
		s.position = SCHILDER[i]
		# Zur Bühne hin
		s.rotation.y = PI + [0.14, -0.1][i]
		zone.add_child(s)
		_schilder.append(s)
	_rufer = STIMME.new()
	_rufer.stimme = "mann_tief"
	_rufer.position = SCHILDER[0]
	zone.add_child(_rufer)


func _schritt_schilder(delta: float) -> void:
	# Im Trip und zur Feier ist die Menge weg und die Schilder mit ihr
	var da: bool = is_instance_valid(zone.menge) and zone.menge.visible and zone.get("trip") == null and not zone.get("party")
	_seit += delta
	for i in _schilder.size():
		if is_instance_valid(_schilder[i]):
			_schilder[i].visible = da
			_schilder[i].position.y = absf(sin(_seit * 3.1 + i * 1.3)) * 0.09 - 0.05
			_schilder[i].rotation.z = sin(_seit * 1.7 + i * 2.0) * 0.06
	if zone.freies_spiel:
		for s in _schilder:
			if is_instance_valid(s):
				s.queue_free()
		_schilder.clear()
		return
	if not da or Spiel.fistus.global_position.y < 0.6:
		return
	var nah := Kaempfer.weit(Spiel.fistus.global_position, BIER_NACH)
	if nah < 9.0 and nah > 1.2 and not ruf.schon("geschenk.thron"):
		ruf.hake_ab("geschenk.thron")
		_wirf_bier()
	if nah < 9.0 and not ruf.schon("thron.mann_1") and _stand_hoch > 5.0 and not Ton.redet(Spiel.fistus):
		ruf.hake_ab("thron.mann_1")
		Ereignisse.sprechblase.emit(_rufer, Texte.text("ruf.thron.mann_1"), 0.0)
	_stand_hoch += delta


## Ein volles Bier im hohen Bogen, es landet aufrecht
func _wirf_bier() -> void:
	var n := Sache.hole_netz("flasche_gruen")
	zone.add_child(n)
	n.position = BIER_VON
	Ton.spiele("wischen", BIER_VON)
	var t := n.create_tween()
	t.tween_method(func(w: float) -> void:
		n.position = BIER_VON.lerp(BIER_NACH, w) + Vector3.UP * sin(w * PI) * 1.5
		n.rotation.x = -TAU * 2.0 * w, 0.0, 1.0, 1.0)
	t.tween_callback(func() -> void:
		n.queue_free()
		Ton.spiele("flasche_abgestellt", BIER_NACH)
		_geschenk("thron", "flasche_gruen", BIER_NACH))


# --- Ablauf -----------------------------------------------------------------

func schritt(delta: float) -> void:
	if not _schilder.is_empty():
		_schritt_schilder(delta)
	if is_instance_valid(eimer) and not _eimer_steht and zone.fistus_nah(EIMER, Werte.zahl("zonen", "ruf.eimer_ab")):
		var ralle := _im_haus(Ralle) as Ralle
		if ralle == null or ralle.liegt or ralle.wuetend:
			_eimer_da(true)
		elif ruf.ist_ruhig() and Kaempfer.weit(Spiel.fistus.global_position, EIMER) > 0.9:
			_schiebe_eimer()
	if "buffet" in ruf.aktiv and zone.nummer == 3 and not ruf.schon("buffet.roadie"):
		_bedankt_sich()
	if "tuersteher" in ruf.aktiv and zone.nummer == 4:
		_tuersteher_reden(delta)


## Der Roadie in der Küche konnte den Lachs noch nie leiden
func _bedankt_sich() -> void:
	if not ruf.ist_ruhig():
		return
	var r := sprecher("buffet", "roadie") as Roadie
	if r and Kaempfer.weit(r.global_position, TELLER) < 4.0:
		var zeilen := Texte.alle("ruf.buffet.roadie")
		ruf.tuschle(r, "buffet", "roadie")
		var warte := maxf(Ton.satzdauer(r, zeilen[0]), Sprechblasen.dauer_fuer(zeilen[0])) + 0.4
		var t := r.create_tween()
		t.tween_interval(warte)
		t.tween_callback(func() -> void:
			if not r.liegt and not r.wuetend:
				r.sagt(zeilen[1]))


## Nach der Feier: Jannik stellt Kai wieder auf
func _tuersteher_reden(delta: float) -> void:
	var frei: Node = zone.get("frei")
	if frei == null or zone.freies_spiel == null:
		return
	var jannik: Variant = frei.feiernde.get("kante")
	var kai: Variant = frei.feiernde.get("strich")
	if not is_instance_valid(jannik) or not is_instance_valid(kai) or jannik.liegt or kai.liegt:
		return
	if _paar >= 0.0:
		_paar -= delta
		if _paar < 0.0:
			kai.sagt(Texte.text("ruf.frei.kai"))
	elif not ruf.schon("frei.kai") and ruf.ist_ruhig() and zone.fistus_nah(jannik.global_position, 4.5) and not Ton.redet(jannik) and not Ton.redet(kai):
		ruf.hake_ab("frei.kai")
		var satz := Texte.text("ruf.frei.jannik")
		jannik.sagt(satz)
		_paar = maxf(Ton.satzdauer(jannik, satz), Sprechblasen.dauer_fuer(satz)) + 0.3


## Ein Ort, den er gerade nicht sieht, nicht zu nah und mit Weg zu ihm. INF heißt: noch nicht.
func auftrittsort(kennung: String) -> Vector3:
	var f := Spiel.fistus
	var karte := zone.get_world_3d().navigation_map
	for ort: Vector3 in AUFTRITTE[kennung]:
		var auf := NavigationServer3D.map_get_closest_point(karte, ort)
		if auf.distance_to(ort) > 1.0 or Kaempfer.weit(auf, f.global_position) < 8.0:
			continue
		var frage := PhysicsRayQueryParameters3D.create(f.augen(), auf + Vector3.UP * 1.3, Kaempfer.EBENE_WELT)
		if Ruf.sieht(auf + Vector3.UP) and zone.get_world_3d().direct_space_state.intersect_ray(frage).is_empty():
			continue
		var weg := NavigationServer3D.map_get_path(karte, auf, f.global_position, true)
		if not weg.is_empty() and Kaempfer.weit(weg[-1], f.global_position) < 1.2:
			return auf + Vector3.UP * 0.03
	return Vector3.INF
