extends Zone
## Die Bühne: Ingo in drei Phasen, Pult, Lautsprechertürme, danach Schild, Lied und Schlussparty.

const BODEN := 1.0
const KANTE := -12.75
const MENGE_VORN := Rect2(-7, -11.6, 14, 13.6)

var raum: ClubRaum
var ingo: Ingo
var pult: Pult
var tuerme: Array[Turm] = []
var trip: Trip
var party: Party
## Wer neben der Tanzfläche feiert
var fest: ClubFest

var _zeit := 0.0
var _sperre: StaticBody3D
var _aufsteller: Zerstoerbar
var _geschubst := 0.0
var _trommler: Figur


func _baue() -> void:
	nummer = 4
	start = Vector3(6.4, BODEN + 0.02, -16.2)
	start_blick = 80.0
	ausgang = Vector3(-12, 0, 11)
	foto_platz = Vector3(4.4, BODEN + 0.02, -15.4)
	foto_blick = 90.0
	raum = ClubRaum.new(self)
	raum.baue(false)
	raum.moebel()
	_sperre = bau.sperre(Vector3(0, BODEN, -11.9), Vector3(16, 6.0, 0.25))
	bau.sperre(Vector3(0, BODEN, -17.2), Vector3(4.4, 1.6, 1.0))
	_baue_vorhang()
	pult = Pult.neu(Vector3(0, BODEN + 1.285 * 1.3, -17.2))
	add_child(pult)
	for x: float in [-7, 7]:
		var t := Turm.neu_turm("turm_links" if x < 0.0 else "turm_rechts")
		t.position = Vector3(x, BODEN, -14)
		t.gefallen.connect(_turm_gefallen)
		add_child(t)
		tuerme.append(t)
		bau.schild(Texte.alle("schild.zone4")[2], Vector3(x, BODEN + 2.4, -13.5), 0, 0.12, Color("#ffe08a"))
	_schlagzeug()
	for x: float in [3, -3]:
		bau.sperre(Vector3(x, BODEN, -14.5), Vector3(0.6, 0.35, 0.4))
		var m := Einrichtung.monitorbox()
		m.position = Vector3(x, BODEN, -14.5)
		m.rotation.y = PI
		add_child(m)
	bau.schild(Texte.alle("schild.zone4")[1], Vector3(3, BODEN + 0.55, -14.5), 180, 0.06)
	bau.schild(Texte.alle("schild.zone4")[0], Vector3(0, BODEN + 0.9, -16.45), 0, 0.07)
	_aufsteller = bau.ding("ingo_aufsteller", Vector3(5, BODEN, -19), Vector3(0.6, 1.8, 0.2), 1, "pappe")
	_aufsteller.mit(Einrichtung.aufsteller())
	var ort := Vector3(7.3, BODEN, -17.4)
	bierkasten(ort)
	bau.licht(Vector3(6, BODEN + 3.2, -16), Color("#ff9ae0"), 1.8, 7.0)
	bau.licht(Vector3(-6, BODEN + 3.2, -16), Color("#7ad0ff"), 1.8, 7.0)
	Ton.schleife("umgebung_club", self)


## Schlagzeug mit Trommler, den nichts aus der Ruhe bringt
func _schlagzeug() -> void:
	bau.sperre(Vector3(-5, BODEN, -18), Vector3(1.8, 1.4, 1.4))
	var trommeln := Einrichtung.schlagzeug()
	trommeln.position = Vector3(-5, BODEN, -18)
	add_child(trommeln)
	var f := Figur.spielfigur("roadie_2")
	f.position = Vector3(-5, BODEN, -18.7)
	f.rotation.y = PI
	f.grundhaltung = "sitzen_reden"
	add_child(f)
	_trommler = f


## Goldener Stoff hinter dem Pult, die Falten in einem Zeichenaufruf
func _baue_vorhang() -> void:
	add_child(Bau.klotz(Vector3(0, BODEN, -19.81), Vector3(15.3, 6.2, 0.04), Color("#8a682c")))
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = BoxMesh.new()
	mm.instance_count = 22
	for i in 22:
		mm.set_instance_transform(i, Transform3D(Basis(Vector3.UP, 0.7).scaled_local(Vector3(0.12, 6.1, 0.12)), Vector3(-7.4 + i * 0.705, BODEN + 3.05, -19.78)))
	var falten := MultiMeshInstance3D.new()
	falten.multimesh = mm
	falten.material_override = Bau.farbe(Color("#604820"))
	add_child(falten)


func _bevoelkere() -> void:
	menge = Menge.neu(int(Werte.zahl("zonen", "zone4.menge")), [MENGE_VORN], Vector3(0, 0, -16))
	menge.verdeckt = ClubAnbauten.hinter_wand
	add_child(menge)
	mitleid("ingo", Vector3(6.2, BODEN, -17.4), start)
	ingo = Ingo.new()
	ingo.position = Vector3(-1.5, BODEN, -15)
	ingo.rotation.y = -PI / 2.0
	ingo.pult = pult
	ingo.pult_platz = Vector3(0.6, BODEN, -16.1)
	ingo.publikum = Vector3(0, BODEN, 0)
	sprecher["Detlef"] = ingo
	add_child(ingo)
	for t in tuerme:
		t.ingo = ingo
	Ton.blechern(false)
	Ton.musikfilter(0.0)
	Ton.musik("ingo")


func schritt_bei(ort: Vector3) -> String:
	var oben := ClubAnbauten.klang_oben(ort)
	return super(ort) if oben.is_empty() else oben


func gegner_name() -> String:
	return "ingo" if ingo.kampf_laeuft else ""


## Immer Detlef, bis er liegt. Im Trip gibt es keine Richtung.
func wegziel() -> Vector3:
	return Vector3.INF if ingo.liegt or trip or party else ingo.kopf() + Vector3.UP * 0.45


func _turm_gefallen() -> void:
	for t in tuerme:
		t.gesperrt = true


# --- Ablauf ---------------------------------------------------------------

func _ablauf(delta: float) -> void:
	var f := Spiel.fistus
	if f == null:
		return
	_zeit += delta
	raum.schritt(delta)
	_trommler.laufe(0.0)
	if party:
		return
	var beginn := Werte.zahl("zonen", "zone4.beginn")
	if _zeit >= 0.4 and _zeit - delta < 0.4:
		ingo.sagt(Texte.text("ingo.ansage"))
		Ton.spiele("megafon_pfeifen", ingo.global_position)
	if _zeit >= 2.0 and _zeit - delta < 2.0:
		Ton.spiele("menge_buhen", null, "stimmen", "Stimmen")
	if _zeit >= beginn and not ingo.kampf_laeuft and not ingo.liegt:
		ingo.beginne_kampf()
		if Spiel.stand.dauerhaft.niederlagen.is_empty():
			krawatte.sage(Texte.text("krawatte.zone_4"), 1)
	_schubse(delta)
	if ingo.kampf_laeuft and ingo.phase < 3:
		if f.global_position.distance_to(pult.global_position) < 4.0:
			krawatte.hinweis("pult")
		if fistus_nah(tuerme[0].global_position, 3.0) or fistus_nah(tuerme[1].global_position, 3.0):
			krawatte.hinweis("turm")


## Wer die Vorderkante berührt, wird von den Händen der Menge zurückgeschubst, auch Ingo.
func _schubse(delta: float) -> void:
	_geschubst -= delta
	var stoss := Vector3(0, 0, -5.5 * Werte.zahl("zonen", "zone4.schubsen"))
	if Spiel.fistus.global_position.z > KANTE and _geschubst <= 0.0:
		_geschubst = 0.4
		Spiel.fistus.stosse(stoss)
		Ton.spiele("klatschen_klaps", Spiel.fistus.global_position)
	if not ingo.liegt and ingo.global_position.z > KANTE:
		ingo._schub = stoss
	if trip:
		for i in trip.ingos:
			if i.global_position.z > KANTE:
				i._schub = stoss


func beginne_trip() -> void:
	trip = Trip.neu(ingo)
	ingo.trip = trip
	trip.vorbei.connect(_sieg)
	add_child(trip)
	ingo.kerben = []
	Ereignisse.boss_beginnt.emit(ingo)


## Harter Schnitt: Fistus kniet auf dem Aufsteller, Ingo liegt daneben.
func _sieg() -> void:
	Spiel.stand.dauerhaft.niederlagen.erase("ingo")
	var f := Spiel.fistus
	f.global_position = Vector3(1.5, BODEN + 0.02, -15.0)
	ingo.global_position = Vector3(-1.5, BODEN, -15.0)
	ingo.trip = null
	ingo.visible = true
	ingo.unverwundbar = false
	ingo.wechsel_zeit = 0.0
	if not _aufsteller.kaputt:
		_aufsteller.zerstoere(true)
	_aufsteller.global_position = f.global_position + Vector3(0, 0, -0.4)
	f.schaue_an(ingo.global_position + Vector3.UP * 0.4)
	var t := Treffer.neu(f, "raserei", 99999.0)
	t.rueckstoss = 0.1
	t.richtung = Vector3.LEFT
	ingo.leben = 1.0
	ingo.nimm_treffer(t)
	trip.queue_free()
	trip = null
	_ende.call_deferred()


func _ende() -> void:
	await get_tree().create_timer(5.0, false, true).timeout
	if not is_inside_tree() or not Spiel.laeuft():
		return
	var a := Auflegen.new()
	a.schild = raum.ingo_schild
	a.pult = Vector3(0, BODEN, -17.2)
	await a.starte(self)


## Fistus auf die Tanzfläche, die Menge macht in der Mitte Platz
func beginne_party() -> void:
	_sperre.queue_free()
	var f := Spiel.fistus
	f.global_position = Vector3(0, 0.02, -3)
	f.rotation = Vector3.ZERO
	menge.weiche([Rect2(-7, -10, 14, 4), Rect2(-7, 0.5, 14, 2), Rect2(-7, -6, 4, 6.5), Rect2(3, -6, 4, 6.5)], 1.0)
	fest = ClubFest.neu(self, raum)
	add_child(fest)
	party = Party.new()
	party.vorbei.connect(_abrechnung)
	add_child(party)


func _abrechnung() -> void:
	await Endabrechnung.new().starte(self)
	Spiel.loesche_stand()
	Spiel.ins_menue()


func starte_boss(_name: String, phase: int) -> void:
	_zeit = 3.0
	ingo.beginne_kampf()
	for i in phase - 1:
		ingo.leben = ingo.kerben[i]
		ingo.naechste_phase()


# --- Testspieler ----------------------------------------------------------

func naechstes_ziel() -> Dictionary:
	if party:
		return {"name": "Schlussparty %d" % int(party.rest / 10.0), "tat": "halten", "taste": "ausweichen", "eilig": true}
	if ingo.liegt:
		return {"name": "Detlef liegt", "tat": "warten"}
	if trip:
		match trip.teil:
			Trip.Teil.UEBERGANG, Trip.Teil.VORBEI: return {"name": "Übergang", "tat": "warten", "eilig": true}
			Trip.Teil.WARTET: return {"name": "Ausrasten", "tat": "taste", "taste": "raserei", "eilig": true}
			Trip.Teil.RASTET_AUS: return {"name": "Rastet aus", "tat": "warten", "eilig": true}
		return {"name": "Trip, Wut %d" % int(trip.wut / 10.0), "tat": "schlagen", "ziel": trip.echter(), "boss": true}
	if not ingo.kampf_laeuft:
		return {"name": "Detlef ruft", "tat": "warten"}
	return {"name": "Detlef Phase %d, %d" % [ingo.phase, int(ingo.leben / 200.0)], "tat": "schlagen", "ziel": ingo, "boss": Spiel.koerper.pegel > 25.0 and Spiel.koerper.leben > 35.0}
