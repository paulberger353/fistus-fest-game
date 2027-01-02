class_name Roadie
extends Gegner
## Roadie im Backstage: Kabeltrommel aus der Ferne, Mikrofonständer aus der Nähe, nach drei Angriffen Pause.

const MODELLE := ["roadie_1", "roadie_2", "roadie_3", "roadie_4", "roadie_5", "roadie_6", "roadie_7", "roadie_8", "roadie_9", "roadie_10", "roadie_11", "roadie_12", "roadie_13", "roadie_14"]

## Ab diesem Höhenunterschied wirft er nicht mehr
const STUFE := 0.3

## Raucht nur noch: besiegt oder Holger liegt
var feierabend := false
## Greift an, sobald er Fistus sieht
var wachsam := true
var raucht := 0.0
## Will nur seine Ruhe, bis ihn jemand reizt
var macht_pause := false
## Auch ohne Befehl: einer von den beiden Friedlichen
var ruht_immer := false
## Lag schon einmal am Boden
var besiegt := false
## Nach dem K. o. auf dem Heimweg
var geht := false
## Kommt erst durch die Tür bis hierher, bevor er angreift. INF heißt: ist schon da
var tritt_ein := Vector3.INF
## Eines aus MODELLE, in einer Zone nie doppelt, siehe freies_aussehen
var aussehen := ""
## Was Udo ihm befohlen hat: "", "pause", "stulle", "bringt", "fort" oder "duell"
var befehl := ""
var duell: Roadieduell

var _befehl_zeit := 0.0
## Nach dem Auffliegen dauert es so lange, bis er wieder kommt
var _rueckkehr := -1.0
var _seit_pause := 0
## Wer zuletzt wann dran war, damit ein Gesicht möglichst spät wiederkommt
static var _zuletzt := {}
static var _nummer := 0


## Ein Aussehen, das gerade niemand in der Zone hat, auch keiner am Boden oder auf dem Heimweg. Leer heißt: Alle sind da.
static func freies_aussehen(baum: SceneTree) -> String:
	var frei := MODELLE.duplicate()
	for k: Node in baum.get_nodes_in_group("figuren"):
		if k is Roadie:
			frei.erase(k.aussehen)
	frei.sort_custom(func(a: String, b: String) -> bool: return _zuletzt.get(a, 0) < _zuletzt.get(b, 0))
	return frei[0] if not frei.is_empty() else ""


static func neu(ort: Vector3, aussehen_ := "") -> Roadie:
	var r := Roadie.new()
	r.aussehen = aussehen_
	r.position = ort
	r.name_text = "Roadie"
	r.stimme = "mann_tief"
	r.leben = Werte.zahl("figuren", "roadie.leben")
	r.leben_max = r.leben
	r.angriffe = ["roadie_staender", "roadie_trommel"]
	r.ruf = "roadie.kampf"
	r.gibt_auf = false
	return r


func _ready() -> void:
	super()
	_nummer += 1
	if aussehen.is_empty():
		aussehen = freies_aussehen(get_tree())
	if aussehen.is_empty():
		aussehen = MODELLE[_nummer % MODELLE.size()]
	_zuletzt[aussehen] = _nummer
	figur = Figur.spielfigur(aussehen)
	figur.scale = Vector3.ONE * Werte.zahl("figuren", "roadie_groesse." + aussehen)
	figur.grundhaltung = "arme_verschraenkt"
	add_child(figur)
	figur.in_hand(Sache.hole_netz("mikrofonstaender"), "Right")


func _hoehe() -> float:
	return 1.85


func _verhalten(delta: float) -> void:
	if geht and Spiel.zone:
		laufe_zu(Spiel.zone.ausgang, 1.0)
		var weg := Spiel.zone.ausgang - global_position
		if Vector2(weg.x, weg.z).length() < 0.9:
			queue_free()
		return
	if _rueckkehr > 0.0:
		_rueckkehr -= delta
		if _rueckkehr <= 0.0:
			_ist_zurueck()
	if not befehl.is_empty():
		_gehorche(delta)
		return
	if raucht > 0.0:
		# Solange Fistus ihn anquatscht, hört er noch zu
		if not (Spiel.fistus and abstand(Spiel.fistus) < 3.0 and Spiel.fistus.handlung.get("name", "") in ["schnorren", "lied"]):
			raucht -= delta
		stehe()
		figur.halte("telefon")
		if raucht <= 0.0:
			figur.in_hand(null, "Left")
			werde_wuetend()
		return
	if feierabend or macht_pause:
		stehe()
		figur.halte("telefon")
		return
	if tritt_ein != Vector3.INF:
		if laufe_zu(tritt_ein, kampftempo()):
			tritt_ein = Vector3.INF
		return
	if wuetend:
		kaempfe(delta)
	elif Tarnung.gilt():
		_sieht_udo(delta)
	elif wachsam and hat_im_blick():
		werde_wuetend()


func werde_wuetend(gehauen := false) -> void:
	# In der Pause bringt ihn nichts aus der Ruhe, und den Chef greift keiner an
	if wuetend or liegt or feierabend or raucht > 0.0 or not befehl.is_empty() or Tarnung.gilt():
		return
	if Tarnung.zustand() == "auf" and not gehauen and _genug_wilde():
		# Kommt dran, sobald einer der fünf liegt
		wachsam = true
		return
	macht_pause = false
	super()
	if Spiel.zufall.randf() < 0.5:
		sagt(Texte.zufall("roadie.kampf"))
	Spiel.zone.krawatte.hinweis("roadie")


## Zwischen Treppe und Laufsteg fliegt jede Trommel ins Geländer. Dort steigt er erst zu Fistus hinauf oder hinunter.
func waehle_angriff(weit: float) -> String:
	if absf(Spiel.fistus.global_position.y - global_position.y) > STUFE or global_position.y > 1.0 and not _wurf_frei():
		return "roadie_staender"
	if weit >= Werte.zahl("figuren", "roadie.trommel_ab") and freie_bahn(Spiel.fistus):
		return "roadie_trommel"
	return "roadie_staender"


## Oben am Geländer entlang: Fliegt die Trommel bis zu ihm?
func _wurf_frei() -> bool:
	var hoch := Vector3.UP * 0.5
	var frage := PhysicsRayQueryParameters3D.create(global_position + hoch, Spiel.fistus.global_position + hoch, EBENE_WELT)
	return get_world_3d().direct_space_state.intersect_ray(frage).is_empty()


func clip_fuer(name_: String) -> String:
	return "werfen" if name_ == "roadie_trommel" else "staender"


func beginne(name_: String, clip := "") -> void:
	super(name_, clip)
	if name_ == "roadie_trommel" and Spiel.zufall.randf() < 0.5:
		sagt(Texte.text("roadie.trommel"))


func triff(name_: String) -> void:
	if name_ == "roadie_trommel":
		_wirf_trommel()
	else:
		Ton.spiele("staender", global_position)
		super(name_)
	_seit_pause += 1
	if _seit_pause >= int(Werte.zahl("figuren", "roadie.pause_nach")):
		_mache_pause()


func _wirf_trommel() -> void:
	var t := baue_treffer("roadie_trommel")
	t.schwer = true
	t.betaeubt = 1.2
	var von := global_position + Vector3.UP * 1.3 - global_basis.z * 0.6
	var weg := Spiel.fistus.global_position + Vector3.UP * 0.6 - von
	var tempo_ := Werte.zahl("figuren", "roadie_trommel.tempo")
	var dauer := Vector2(weg.x, weg.z).length() / tempo_
	var flug := Vector3(weg.x, 0, weg.z).normalized() * tempo_
	flug.y = weg.y / maxf(dauer, 0.1) + 2.0 * dauer
	var g := Geschoss.neu(t, Sache.hole_netz("kabeltrommel"), von, flug)
	g.rollt = true
	g.radius = 0.3
	g.weite = Werte.zahl("figuren", "roadie_trommel.reichweite")
	Spiel.zone.add_child(g)
	Ton.spiele("kabeltrommel_flug", von)
	g.gelandet.connect(func(ort: Vector3) -> void:
		Ton.spiele("kabeltrommel_aufprall", ort)
		Ton.spiele("kabeltrommel_rollt", ort, "einrichtung"))


func _mache_pause() -> void:
	_seit_pause = 0
	raucht = Werte.zahl("figuren", "roadie.pause")
	oeffne(raucht)
	wuetend = false
	_leitung().laesst_ab(self)
	figur.in_hand(Sache.hole_netz("joint"), "Left")
	sagt(Texte.zufall("roadie.pause"))
	Spiel.zone.krawatte.hinweis("pause")


## Hier piept es, also raucht er woanders weiter
func geh_hinaus() -> void:
	vergiss_befehl()
	mach_feierabend()
	figur.in_hand(null, "Left")
	geht = true


## Holger liegt, keiner hat mehr Lust
func mach_feierabend() -> void:
	beruhige_dich()
	feierabend = true


func beruhige_dich() -> void:
	super()
	raucht = 0.0


func _bei_treffer(t: Treffer) -> void:
	if t.taeter == Spiel.fistus:
		werde_wuetend(true)


func _bei_fall(t: Treffer) -> void:
	super(t)
	vergiss_befehl()
	besiegt = true
	feierabend = true
	raucht = 0.0


func _aufgestanden() -> void:
	super()
	wuetend = false
	geht = true
	figur.gangart = "torkeln"


func beleidigt() -> void:
	werde_wuetend()


func angepinkelt() -> void:
	werde_wuetend()


func beklaut(_was: String) -> void:
	werde_wuetend()


## Kämpft noch oder würde es tun
func im_dienst() -> bool:
	return not liegt and not feierabend and not macht_pause and befehl.is_empty()


func soll_ausweichen() -> bool:
	return angriff == "roadie_staender" and super()


# --- Fistus als Udo, siehe Tarnung -------------------------------------------

## Kommt der Chef vorbei, schaut er zu ihm hin und grüßt einmal
func _sieht_udo(delta: float) -> void:
	var f := Spiel.fistus
	stehe()
	if abstand(f) > 6.0 or not hat_im_blick():
		return
	schaue_zu(f.global_position, delta * 0.3)
	if abstand(f) < Tarnung.GRUSS_BIS and not macht_pause and Spiel.zone.tarnung.darf_gruessen(self):
		Spiel.zone.tarnung.sprich(self, Texte.zufall("double.roadie_gruss"))


func nimmt_befehle() -> bool:
	return Tarnung.gilt() and befehl.is_empty() and not (liegt or fliegt or gepackt or geht or wuetend)


func hinweis(f: Node3D) -> String:
	if nimmt_befehle() and abstand(f) < Werte.zahl("zonen", "tarnung.befehl_weit") and not Dreierwahl.offene():
		return Texte.text("wort.double_befehl")
	return super(f)


func benutze(f: Node3D) -> void:
	if nimmt_befehle():
		Spiel.zone.tarnung.kommandiere(self)
	else:
		super(f)


func befolge(neu_: String) -> void:
	raucht = 0.0
	_rueckkehr = -1.0
	if neu_ == "pause":
		macht_pause = true
		figur.in_hand(Sache.hole_netz("joint"), "Left")
		return
	befehl = neu_
	_befehl_zeit = Werte.zahl("zonen", "tarnung.stulle") if neu_ == "stulle" else 0.0
	macht_pause = true


func vergiss_befehl() -> void:
	if befehl in ["fort", "stulle"]:
		_zeige_dich(true)
	if befehl == "bringt" and not liegt:
		figur.in_hand(null, "Left")
	befehl = ""


## Das Essen kommt aus der Küche, vom Lager aus durch die Hintertür
func _wo_stulle() -> Vector3:
	return BackstageDouble.HINTERTUER if BackstagePlan.raum_bei(heimat) == "lager" else BackstageDouble.KUECHE


func _gehorche(delta: float) -> void:
	match befehl:
		"duell":
			duell.treibe(self, delta)
		"stulle":
			_befehl_zeit -= delta
			if laufe_zu(_wo_stulle(), 1.9) or weit(global_position, _wo_stulle()) < 0.8:
				# Verschwindet erst, wenn Fistus nicht hinsieht, sonst kramt er noch herum
				stehe()
				if not _wird_gesehen():
					befehl = "fort"
					_zeige_dich(false)
			elif _befehl_zeit <= 0.0:
				_bringe()
		"fort":
			_befehl_zeit -= delta
			if _befehl_zeit <= 0.0 and not _wird_gesehen():
				_zeige_dich(true)
				_bringe()
		"bringt":
			_befehl_zeit -= delta
			var f := Spiel.fistus
			if not Tarnung.gilt() or _befehl_zeit <= 0.0:
				vergiss_befehl()
			elif abstand(f) > 1.5:
				laufe_zu(f.global_position, 2.2)
			else:
				stehe()
				schaue_zu(f.global_position, delta)
				if Spiel.hand == null and f.ist_frei():
					f.haende.nimm(Sache.neu("flasche_braun"))
					Spiel.zone.tarnung.sprich(self, Texte.text("double.roadie_bier"))
					vergiss_befehl()


func _bringe() -> void:
	befehl = "bringt"
	# So lange hält er dem Chef die Flasche hin
	_befehl_zeit = 60.0
	figur.in_hand(Sache.hole_netz("flasche_braun"), "Left")


func _wird_gesehen() -> bool:
	var f := Spiel.fistus
	return abstand(f) < 14.0 and f.sieht(self) and freie_bahn(f)


func hat_im_blick() -> bool:
	return visible and super()


func _zeige_dich(ja: bool) -> void:
	visible = ja
	unverwundbar = not ja
	# Wer liegt oder getragen wird, bleibt niemandem im Weg
	collision_layer = EBENE_FIGUREN if ja and not (liegt or gepackt) else 0


## Udo ist aufgeflogen: Wer Pause hat oder Stullen holt, kommt gleich wieder. Ein Duell geht zu Ende.
func kehre_zurueck() -> void:
	if befehl == "duell" or liegt or geht:
		return
	var fern := befehl in ["stulle", "fort"]
	if not befehl.is_empty() or macht_pause and not ruht_immer and not feierabend:
		_rueckkehr = Werte.zahl("zonen", "tarnung.zurueck_stulle" if fern else "tarnung.zurueck_pause")
	if befehl == "bringt":
		vergiss_befehl()


func _ist_zurueck() -> void:
	if feierabend or liegt or Tarnung.gilt():
		vergiss_befehl()
		return
	vergiss_befehl()
	macht_pause = ruht_immer
	wachsam = not ruht_immer
	if not ruht_immer:
		figur.in_hand(null, "Left")


## Nach dem Auffliegen sind viele auf einmal wach. Mehr als Holger sonst hätte, greifen trotzdem nie an.
func _genug_wilde() -> bool:
	var wild := get_tree().get_nodes_in_group("figuren").filter(func(k: Node) -> bool: return k is Roadie and k.wuetend).size()
	return wild >= int(Werte.zahl("figuren", "holger.roadies"))
