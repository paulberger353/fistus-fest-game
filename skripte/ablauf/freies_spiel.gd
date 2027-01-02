class_name FreiesSpiel
extends Node3D
## Nach der Schlussparty geht es ohne Ende und ohne Aufgabe weiter, in jeder Zone zu Fuß erreichbar (L-ENDE-04).
## Türen in beide Richtungen, Vorschläge statt Ziele, die Kappe „Weitermachen" und das Speichern am Ort.
## Der Club samt Bühne ist Zone 4, Zone 2 wird nicht mehr geladen.

## Je Zone: Fläche am Boden (x, z), Höhe von bis, Laufrichtung, wohin, an welche Tür dort, und welche Blende davor fällt.
const TUEREN := {
	1: [{"flaeche": Rect2(4.6, -17.6, 2.8, 2.1), "hoehe": Vector2(-1, 3), "hin": Vector3(0, 0, -1), "nach": 4, "tuer": "vorplatz", "blende": "streifen"}],
	3: [{"flaeche": Rect2(-0.2, -1.1, 1.05, 2.2), "hoehe": Vector2(-1, 3), "hin": Vector3(-1, 0, 0), "nach": 4, "tuer": "backstage", "blende": "tuer"}],
	4: [{"flaeche": Rect2(-13.0, 12.0, 2.0, 3.0), "hoehe": Vector2(-1, 3), "hin": Vector3(0, 0, 1), "nach": 1, "tuer": "club", "blende": "streifen"},
		{"flaeche": Rect2(10.2, -12.6, 1.6, 1.2), "hoehe": Vector2(-1, 0.9), "hin": Vector3(0, 0, -1), "nach": 3, "tuer": "club", "blende": "tuer"},
		{"flaeche": Rect2(9.3, -22.2, 1.6, 1.2), "hoehe": Vector2(0.6, 3), "hin": Vector3(0, 0, -1), "nach": 3, "tuer": "buehne", "blende": "buehne"}]}
## Je Zone und Tür: wo er herauskommt und wohin er schaut, in Grad. Jede Richtung hat ihren eigenen Punkt.
const ANKUNFT := {
	1: {"club": [Vector3(6, 0.02, -13.6), 180.0], "strasse": [Vector3(6, 0.02, -6.4), 0.0]},
	3: {"club": [Vector3(1.7, 0.02, 0), -90.0], "buehne": [Vector3.INF, 90.0]},
	4: {"vorplatz": [Vector3(-12, 0.02, 10.0), -35.0], "backstage": [Vector3(11, 0.02, -10.2), 180.0], "buehne": [Vector3(10.1, 1.02, -20.3), 145.0],
		"party": [Vector3(0, 0.02, -3), 0.0], "aufwachen": [Vector3(10.75, 0.02, 8.4), -90.0]}}
const VORGABE := {1: "strasse", 3: "club", 4: "vorplatz"}
## So lange liegt er nach einer Niederlage, und so lange lassen ihn danach alle in Ruhe
const LIEGT := 3.0
const RUHE := 4.0

var zone: Zone
var kappe: Weiterkappe
## Selbstlauf und Tests öffnen damit keine Tür aus Versehen zweimal
var _geht := false
var _vorschlag := ""
var _wechselt := 0.0
var _speichern := 0.0
var _raufen := 0.0
## Der Letzte, der ihm frech gekommen ist
var _raufbold: Gast
var _steht_auf := -1.0
## Der Testspieler zieht durch alle Zonen: Sekunden in dieser
var _hier := 0.0
var _besuche := 0


static func neu(zone_: Zone) -> FreiesSpiel:
	var f := FreiesSpiel.new()
	f.zone = zone_
	f.name = "FreiesSpiel"
	return f


## Vor dem Aufstellen von Fistus: an die Tür, durch die er kommt, oder dorthin, wo er zuletzt stand
static func setze_start(z: Zone) -> void:
	var m := Spiel.stand.merker
	var ort: Array = m.frei.get("ort", [])
	if ort.size() == 3 and int(m.frei.get("zone", 0)) == z.nummer:
		z.start = Vector3(ort[0], ort[1] + 0.02, ort[2])
		z.start_blick = float(m.frei.get("blick", 0.0))
		return
	var tuer: String = m.tuer if ANKUNFT[z.nummer].has(m.tuer) else VORGABE[z.nummer]
	var a := ankunft(z, tuer)
	z.start = a[0]
	z.start_blick = a[1]


static func ankunft(z: Zone, tuer: String) -> Array:
	var a: Array = ANKUNFT[z.nummer][tuer]
	if (a[0] as Vector3).is_finite():
		return a
	# Vor dem Bühneneingang im Lager, mit dem Rücken zum Vorhang. Wo der steht, weiß nur die Zone
	var t: Node3D = z.get("treppe")
	return [Vector3(t.position.x - 2.4, 0.02, t.position.z), a[1]]


func _ready() -> void:
	_raufen = Werte.zahl("zonen", "frei.einzelkampf")
	_baue_tueren()
	kappe = Weiterkappe.new()
	zone.anzeige.add_child(kappe)
	kappe.gedrueckt.connect(func() -> void: Ende.mach_weiter(zone))


# --- Türen ----------------------------------------------------------------

## Schilder und Türblätter, die es vorher nicht brauchte
func _baue_tueren() -> void:
	var worte := Texte.alle("schild.frei")
	var bau := zone.bau
	match zone.nummer:
		3:
			# Auf die grüne Tafel über der Tür, durch die er gekommen ist
			bau.schild(worte[0], Vector3(0.206, 2.65, 0), 90, 0.13, Color("#f4fff4"))
			bau.licht(Vector3(0.9, 2.6, 0), Color("#ffb070"), 1.6, 3.5)
		4:
			_tuerbild(Vector3(11, 0, -12.12), 0.0, 1.6, 2.4)
			bau.tafel(worte[1], Vector3(11, 2.45, -11.68), 0, 0.17, Color("#2a1c10"), Color("#ffe08a"))
			_tuerbild(Vector3(10.1, BuehnenPlan.BODEN, -21.82), 0.0, 1.5, 2.3)
			bau.schild(worte[1], Vector3(10.1, BuehnenPlan.BODEN + 2.6, -21.72), 0, 0.22, Color("#ffe08a"), true)
			bau.tafel(worte[2], Vector3(-12, 2.45, 11.68), 180, 0.17, Color("#2a1c10"), Color("#ffe08a"))
			bau.licht(Vector3(10.1, BuehnenPlan.BODEN + 2.6, -21.0), Color("#ffb070"), 1.2, 3.0)


## Stahltür mit Rahmen und Stoßstange. Sie geht nicht auf, hinter ihr fällt die Blende.
func _tuerbild(ort: Vector3, dreh: float, breit: float, hoch: float) -> void:
	var n := Node3D.new()
	n.position = ort
	n.rotation_degrees.y = dreh
	add_child(n)
	var stahl := Color("#56616c")
	n.add_child(Bau.klotz(Vector3(0, 0, 0), Vector3(breit + 0.24, hoch + 0.12, 0.08), Color("#23272d")))
	for s: float in [-1.0, 1.0]:
		n.add_child(Bau.klotz(Vector3(s * breit / 4.0, 0.02, 0.05), Vector3(breit / 2.0 - 0.02, hoch, 0.06), stahl))
		n.add_child(Bau.klotz(Vector3(s * breit / 4.0, 1.0, 0.1), Vector3(breit / 2.0 - 0.18, 0.07, 0.06), Color("#c23a34")))
		n.add_child(Bau.klotz(Vector3(s * breit / 4.0, 1.5, 0.085), Vector3(0.26, 0.34, 0.012), Color("#ffb45a"), 1.4))
		n.add_child(Bau.klotz(Vector3(s * breit / 4.0, 0.06, 0.085), Vector3(breit / 2.0 - 0.1, 0.24, 0.012), Color("#98a2aa")))


func _pruefe_tueren(f: Fistus) -> void:
	if _geht or Spiel.laedt or Spiel.szene != null or zone.rauswurf or f.boden_zeit > 0.0 or not zone.gegner_name().is_empty():
		return
	var o := f.global_position
	for t: Dictionary in TUEREN[zone.nummer]:
		if not t.flaeche.has_point(Vector2(o.x, o.z)) or o.y < t.hoehe.x or o.y > t.hoehe.y:
			continue
		# Wer nur daneben steht oder gerade herauskommt, geht nicht gleich wieder hinein
		var laeuft := Vector3(f.velocity.x, 0, f.velocity.z)
		if laeuft.normalized().dot(t.hin) < 0.35 or laeuft.length() < 0.4:
			continue
		geh_durch(t)
		return


func geh_durch(t: Dictionary) -> void:
	_geht = true
	Spiel.wechsle(t.nach, t.tuer, t.blende)


# --- Ablauf ---------------------------------------------------------------

func _physics_process(delta: float) -> void:
	var f := Spiel.fistus
	if f == null or Spiel.laedt or _geht:
		return
	_hier += delta
	if _steht_auf > 0.0:
		_steht_auf -= delta
		if _steht_auf <= 0.0:
			_steh_auf(f)
	_pruefe_tueren(f)
	_wechselt -= delta
	_speichern += delta
	if _speichern > Werte.zahl("zonen", "frei.speichern") and f.is_on_floor() and Spiel.szene == null:
		_speichern = 0.0
		Spiel.merke_frei()
		Spiel.speichere()
	_raufen -= delta
	if _raufen <= 0.0:
		_raufen = 5.0 if not _fordere_heraus(f) else Werte.zahl("zonen", "frei.einzelkampf")
	if Spiel.stand.merker.fest == "frei":
		var z: Dictionary = Spiel.stand.merker.frei
		z.zeit = float(z.get("zeit", 0.0)) + delta
		kappe.da = z.zeit >= Werte.zahl("zonen", "frei.weitermachen")


## Alles, was diese Zone sich merkt
func merke(f: Dictionary) -> void:
	var o := Spiel.fistus.global_position
	if o.y < -9.0:
		return
	f.zone = zone.nummer
	f.ort = [snappedf(o.x, 0.01), snappedf(o.y, 0.01), snappedf(o.z, 0.01)]
	f.blick = snappedf(rad_to_deg(Spiel.fistus.rotation.y), 0.1)
	if zone.has_method("merke_frei"):
		zone.merke_frei(f)


## Niederlage: Er bleibt kurz liegen und steht wieder auf. Kein Neustart, nichts geht verloren.
func liegt_kurz() -> void:
	var f := Spiel.fistus
	if _steht_auf > 0.0:
		return
	_steht_auf = LIEGT
	Spiel.koerper.leben = 1.0
	f.stuerze(LIEGT + 0.4)
	f.schutz_zeit = LIEGT + RUHE
	Ton.stimme(f, "treffer_schwer")
	zone.krawatte.sage(Texte.zufall("krawatte.frei_liegt"), 2)
	for k: Kaempfer in get_tree().get_nodes_in_group("figuren"):
		if k is Gegner and k.wuetend and not k.liegt and not k.ist_boss:
			k.beruhige_dich()


func _steh_auf(f: Fistus) -> void:
	Spiel.koerper.leben = maxf(Spiel.koerper.leben, Werte.zahl("zonen", "frei.leben_danach"))
	f.schutz_zeit = maxf(f.schutz_zeit, RUHE)
	if zone.has_method("nach_niederlage"):
		zone.nach_niederlage()


## Höchstens alle fünf Minuten kommt ihm einer dumm
func _fordere_heraus(f: Fistus) -> bool:
	if not zone.gegner_name().is_empty() or zone.rauswurf or f.gehalten or not f.kann_steuern() or Spiel.kampf.angreifer() > 0 or kappe.haelt > 0.0:
		return false
	if zone.ruf.schicke_raecher():
		return true
	var bester: Gast
	for k: Kaempfer in get_tree().get_nodes_in_group("figuren"):
		if k is Gast and k.kennung.is_empty() and not k.has_meta("ruf") and not k.statist and not k.liegt and k.tut == Gast.Tut.ALLTAG and k.abstand(f) < 9.0 and k.abstand(f) > 2.0 and k.freie_bahn(f) and (bester == null or k.abstand(f) < bester.abstand(f)):
			bester = k
	if bester == null:
		return false
	_raufbold = bester
	bester.werde_wuetend()
	bester.sagt(Texte.zufall("frei.streit"))
	return true


# --- Vorschläge -----------------------------------------------------------

func _wo() -> String:
	if zone.nummer != 4:
		return "zone%d" % zone.nummer
	return "buehne" if Spiel.fistus and Spiel.fistus.global_position.z < ClubAnbauten.BUEHNE.end.y else "club"


## Statt einer Aufgabe: etwas, das man tun könnte
func vorschlag() -> String:
	if _wechselt <= 0.0 or _vorschlag.is_empty():
		_wechselt = Werte.zahl("zonen", "frei.vorschlag")
		_vorschlag = Texte.zufall("frei." + _wo())
	return _vorschlag


# --- Testspieler ----------------------------------------------------------

## Was der Testspieler hier treibt: ein paar Dinge an verschiedenen Stellen, dann durch die nächste Tür
func testziel() -> Dictionary:
	var fest: String = Spiel.stand.merker.fest
	var takt := int(_hier / 7.0)
	var besuch := int(Spiel.stand.statistik.get("frei_wechsel", 0.0))
	if fest == "frei" and kappe.da:
		return {"name": "Weitermachen", "tat": "halten", "taste": "benutzen", "eilig": true}
	if _hier > Werte.zahl("zonen", "frei.testdauer"):
		var tueren: Array = TUEREN[zone.nummer]
		var t: Dictionary = tueren[besuch % tueren.size()]
		var r: Rect2 = t.flaeche
		var o := Vector3(r.get_center().x, maxf(t.hoehe.x + 0.4, 0.0), r.get_center().y)
		if zone.nummer == 4 and t.tuer == "buehne" and Spiel.fistus.global_position.y < 0.7:
			o = Vector3(7.2, 1.0, -13.0)
		return {"name": "Besuch %d: durch die Tür „%s“ in Zone %d" % [besuch, t.tuer, t.nach], "tat": "gehen", "ort": o + t.hin * 0.6, "eilig": true}
	var gast := _naechster(takt)
	if gast == null:
		return {"name": "Besuch %d: umsehen %d" % [besuch, takt], "tat": "umsehen"}
	return {"name": "Besuch %d: feiern %d" % [besuch, takt], "tat": ["beleidigen", "schlagen", "treten"][takt % 3], "ziel": gast}


func _naechster(takt: int) -> Kaempfer:
	var alle := get_tree().get_nodes_in_group("figuren").filter(func(k: Kaempfer) -> bool:
		return k is Gast and not k.liegt and k.is_visible_in_tree() and k.abstand(Spiel.fistus) < 12.0 and absf(k.global_position.y - Spiel.fistus.global_position.y) < 0.8)
	alle.sort_custom(func(a: Kaempfer, b: Kaempfer) -> bool: return a.abstand(Spiel.fistus) < b.abstand(Spiel.fistus))
	return alle[mini(takt % 3, alle.size() - 1)] if not alle.is_empty() else null
