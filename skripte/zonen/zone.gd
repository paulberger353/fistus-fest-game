class_name Zone
extends Node3D
## Gemeinsames aller Zonen: Aufbau, Wegenetz, Startpunkt, Sollzahl der Gäste.
## Unterklassen bauen in _baue ihre Räume und stellen in _bevoelkere die Figuren hin.

signal fertig_gebaut

var nummer := 1
var start := Vector3.ZERO
## Blickrichtung am Start in Grad
var start_blick := 0.0
var netz: NavigationRegion3D
## Aktuelles Ziel für den Testspieler: Punkt oder Figur, dazu ein Name
var ziel_name := ""
## Geräusch der Schritte
var schritt := "schritt_beton"
var nasser_boden := false
## Geräusch am Eingang, wenn ein neuer Gast kommt
var eingang_klang := ""
## Flächen mit eigenem Trittgeräusch: flaeche, klang. Sonst gilt schritt.
var boeden: Array[Dictionary] = []
## Name aus den Texten -> Figur, für Gespräche
var sprecher := {}
## Hier verschwinden Gäste, und hier kommen neue herein
var ausgang := Vector3.ZERO
## Plätze der Gäste: {ort, blick, haltung}
var plaetze: Array[Dictionary] = []
## So viele Gäste ohne Namen sollen da sein, 0 heißt kein Nachschub
var sollzahl := 0
## Gäste, die sich Fistus in den Weg stellen, nur vor und im Club
var zwischen: Zwischenkampf
## Was sich aus früheren Zonen herumgesprochen hat
var ruf: Ruf
var menge: Menge
var bau: Bau
var umwelt: Environment
var krawatte: Krawatte
var wunschliste: Wunschliste
## Freier Platz für Aufnahmen mit einem Gast davor
var foto_platz := Vector3.INF
var foto_blick := 0.0
var anzeige: Anzeige
## Wer was sieht und wovon sich alle ablenken lassen
var zeugen := Zeugen.new()
## Bringt die Gäste zusammen, null in Zonen ohne Gäste
var gesellschaft: Gesellschaft
## Die Security trägt Fistus gerade hinaus
var rauswurf: Rauswurf
## Nach der Schlussparty: Türen, Vorschläge und alles andere, was ohne Aufgabe weitergeht. Sonst null
var freies_spiel: FreiesSpiel
## Hält man Fistus gerade für Udo?
var tarnung := Tarnung.new()
var _nachschub := 5.0


func _enter_tree() -> void:
	Spiel.zone = self


func boden_klang(flaeche: Rect2, klang: String) -> void:
	boeden.append({"flaeche": flaeche, "klang": klang})


## Trittgeräusch an einer Stelle
func schritt_bei(ort: Vector3) -> String:
	for b in boeden:
		if b.flaeche.has_point(Vector2(ort.x, ort.z)):
			return b.klang
	return schritt


## Etwas, das Fistus geworfen hat, kommt hier an
func wurf_landet(_ort: Vector3) -> void:
	pass


func _exit_tree() -> void:
	if Spiel.zone == self:
		Spiel.vergiss_zone()


func _ready() -> void:
	netz = NavigationRegion3D.new()
	netz.name = "Netz"
	add_child(netz)
	bau = Bau.new(self, netz)
	_baue()
	_backe()
	if Spiel.ist_frei():
		FreiesSpiel.setze_start(self)
	_stelle_fistus_auf()
	_bevoelkere()
	var ab: String = Spiel.stand.merker.speicher
	if not ab.is_empty():
		_ab_zwischenspeicher(ab)
	if Spiel.ist_frei():
		beginne_frei()
	add_child(Unruhe.neu(self))
	if nummer <= 2:
		zwischen = Zwischenkampf.neu(self)
		add_child(zwischen)
	add_child(Fotograf.new())
	ruf = Ruf.neu(self)
	add_child(ruf)
	if umwelt:
		wende_grafik_an()
		Einstellungen.geaendert.connect(wende_grafik_an)
	fertig_gebaut.emit()


## Ab hier gibt es nichts mehr zu erledigen, nur noch zu feiern
func beginne_frei() -> void:
	freies_spiel = FreiesSpiel.neu(self)
	add_child(freies_spiel)


## Steht auf dem Aufgabenzettel. Im freien Spiel sind es nur noch Vorschläge
func zettel() -> String:
	return freies_spiel.vorschlag() if freies_spiel else aufgabe()


## Wohin die goldene Marke gerade zeigt. Im freien Spiel nirgendwohin
func marke() -> Vector3:
	return Vector3.INF if freies_spiel else wegziel()


func wende_grafik_an() -> void:
	var stufe: String = Einstellungen.werte.grafikstufe
	if Aufruf.nimmt_auf() or not Aufruf.wert("stufe").is_empty():
		stufe = Grafikstufe.startwert()
	Grafikstufe.anwenden(stufe, self, umwelt)
	if not Aufruf.nimmt_auf():
		get_viewport().scaling_3d_scale *= Einstellungen.bildfaktor()


## Welcher Zwischenkampf jetzt beginnen soll, leer heißt keiner. gefordert: Fistus stößt sich schon daran.
func zwischenkampf_faellig(_gefordert: bool) -> String:
	return ""


func _physics_process(delta: float) -> void:
	if Spiel.fistus:
		Spiel.fistus.in_menge = menge != null and menge.enthaelt(Spiel.fistus.global_position)
	if sollzahl > 0:
		_nachschub -= delta
		if _nachschub <= 0.0:
			_nachschub = Werte.zahl("figuren", "gast.nachschub")
			if zaehle_gaeste() < sollzahl:
				neuer_gast()
	_ablauf(delta)


## Bosskampf sofort beginnen, für Aufnahmen und Tests
func starte_boss(_name: String, _phase: int) -> void:
	pass


## Die Messer-Szene ist vorbei, der Kampf geht weiter
func nach_messerszene() -> void:
	pass


func shake_getrunken() -> void:
	pass


## Eigene Regeln der Zone in jedem Schritt
func _ablauf(_delta: float) -> void:
	pass


## Stehende Gäste ohne Namen
func zaehle_gaeste() -> int:
	return get_tree().get_nodes_in_group("figuren").filter(func(k: Kaempfer) -> bool:
		return k is Gast and k.kennung.is_empty() and not k.has_meta("menge") and not k.liegt and not k.tut in [Gast.Tut.GEHT, Gast.Tut.FLIEHT]).size()


func neuer_gast() -> Gast:
	var p := freier_platz()
	if p.is_empty():
		return null
	var g := Gast.neu("", p.ort)
	g.position = ausgang
	g.gib_etwas()
	add_child(g)
	if not eingang_klang.is_empty():
		Ton.spiele(eingang_klang, ausgang, "einrichtung")
	g.nimm_platz(p)
	return g


## Gast gleich an seinem Platz, für den Anfang
func stelle_gast(p: Dictionary, g: Gast = null) -> Gast:
	if g == null:
		g = Gast.neu("", p.ort)
		g.gib_etwas()
	g.position = p.ort
	g.platz = p
	p["wer"] = g
	if p.has("haltung"):
		g.haltung = p.haltung
	var weg: Vector3 = p.blick - p.ort
	g.rotation.y = atan2(-weg.x, -weg.z)
	if not g.name_text.is_empty():
		sprecher[g.name_text] = g
	add_child(g)
	return g


func freier_platz() -> Dictionary:
	var frei := plaetze.filter(func(p: Dictionary) -> bool: return not is_instance_valid(p.get("wer")))
	return frei[Spiel.zufall.randi() % frei.size()] if not frei.is_empty() else {}


func platz(x: float, z: float, bx: float, bz: float, haltung := "") -> Dictionary:
	var p := {"ort": Vector3(x, 0, z), "blick": Vector3(bx, 0, bz)}
	if not haltung.is_empty():
		p.haltung = haltung
	return p


## Ging diese Figur mit Namen in einer früheren Zone schon zu Boden?
func war_schon_dran(kennung: String) -> bool:
	return kennung in Spiel.stand.verletzt or kennung in Spiel.stand.tot


func fistus_nah(ort: Vector3, weite: float) -> bool:
	var f := Spiel.fistus
	return f != null and Kaempfer.weit(f.global_position, ort) < weite


func _stelle_fistus_auf() -> void:
	anzeige = Anzeige.new()
	add_child(anzeige)
	krawatte = Krawatte.new()
	add_child(krawatte)
	wunschliste = Wunschliste.neu(self)
	add_child(wunschliste)
	add_child(Entzugsleuchten.new())
	add_child(Hervorhebung.new())
	add_child(Pilzleuchten.new())
	add_child(Trugbilder.new())
	var f := Fistus.new()
	f.position = start
	f.rotation.y = deg_to_rad(start_blick)
	Spiel.fistus = f
	add_child(f)
	add_child(zeugen)
	add_child(tarnung)


## Wohin die goldene Marke zeigt, INF ohne Marke. Vorgabe ist das, was auch der Testspieler als Nächstes tut.
func wegziel() -> Vector3:
	var z := naechstes_ziel()
	if z.get("tat", "") in ["warten", "halten", "taste", "pruefung"]:
		return Vector3.INF
	if z.has("ort"):
		return z.ort + Vector3.UP * 1.5
	var n: Node3D = z.get("ziel")
	# Wer gerade kämpft, hat schon sein rotes Zeichen
	if not is_instance_valid(n) or (n is Gegner and n.wuetend) or (n is Boss and n.kampf_laeuft):
		return Vector3.INF
	return n.kopf() + Vector3.UP * 0.62 if n is Kaempfer else n.global_position + Vector3.UP * 1.6


func _baue() -> void:
	pass


# --- Zwischenspeicher ------------------------------------------------------

## Direkt vor einem Boss: Nach einer Niederlage geht es hier weiter statt am Eingang.
## Gespeichert wird je Zone der letzte. wert hebt die Zone auf, was sie dafür braucht, etwa ein Restleben.
func zwischenspeicher(kennung: String, wert := 0.0) -> void:
	var m := Spiel.stand.merker
	if m.speicher == kennung:
		return
	m.speicher = kennung
	m.speicher_wert = wert
	Spiel.speichere()
	anzeige.hilfen.rueckmeldung.melde(Texte.text("anzeige.gespeichert"))


## Stellt die Zone so hin, wie sie an diesem Zwischenspeicher war: Fistus davor, Bier in Reichweite.
func _ab_zwischenspeicher(_kennung: String) -> void:
	pass


## Fistus steht hier und schaut dorthin, neben ihm ein Kasten Bier. daneben: Platz für den Kasten „Aus Mitleid", falls hinter dem ersten keiner ist
func stelle_ab(ort: Vector3, blick: Vector3, kasten: Vector3, daneben := Vector3.INF) -> void:
	var f := Spiel.fistus
	f.position = ort + Vector3.UP * 0.02
	f.rotation.y = atan2(ort.x - blick.x, ort.z - blick.z)
	bierkasten(kasten)
	var laengs := (blick - ort).slide(Vector3.UP).normalized()
	mitleid(Spiel.stand.merker.speicher, kasten - laengs * 0.6 if daneben == Vector3.INF else daneben, ort)


## Wer schon dreimal am selben Gegner verloren hat, findet beim nächsten Versuch einen Kasten mehr
func mitleid(gegner: String, ort: Vector3, zu: Vector3) -> void:
	var name_: String = {"lager": "holger", "garderobe": "holger", "trip": "ingo"}.get(gegner, gegner)
	if int(Spiel.stand.dauerhaft.niederlagen.get(name_, 0)) < int(Werte.zahl("welt", "mitleid.niederlagen")):
		return
	bau.sperre(ort, Vector3(0.62, 0.3, 0.42))
	bau.netz("bierkasten", ort)
	var v := Vorrat.neu("kasten", ort + Vector3.UP * 0.12, false)
	v.name = "Mitleid"
	# Mitleid gibt es nur einmal je Versuch
	v.dauer = INF
	for i in int(Werte.zahl("welt", "mitleid.bier")):
		v.platz(["flasche_braun"], Vector3(-0.14 + (i % 3) * 0.14, 0, -0.07 + (i / 3) * 0.14))
	for i in int(Werte.zahl("welt", "mitleid.schnaps")):
		v.platz(["schnaps"], Vector3(0.27, -0.12, -0.08 + i * 0.16))
	add_child(v)
	var weg := (zu - ort).slide(Vector3.UP).normalized()
	bau.tafel(Texte.text("schild.mitleid"), ort + weg * 0.24 + Vector3.UP * 0.17, rad_to_deg(atan2(weg.x, weg.z)), 0.07, Color("#2a1c18"), Color("#f3e6b8"), "papier", 0.4)
	krawatte.sage(Texte.zufall("krawatte.mitleid"), 1)


## Bierkasten, aus dem immer etwas nachkommt
func bierkasten(ort: Vector3, wo := "kasten", zahl := 4) -> void:
	bau.sperre(ort, Vector3(0.4, 0.3, 0.3))
	bau.netz("bierkasten", ort)
	var v := Vorrat.neu(wo, ort + Vector3.UP * 0.12)
	for i in zahl:
		v.platz(["flasche_braun"], Vector3(-0.12 + (i % 2) * 0.24, 0, -0.07 + (i / 2) * 0.14))
	v.immer_bier = true
	add_child(v)


func _bevoelkere() -> void:
	pass


func _backe() -> void:
	var n := NavigationMesh.new()
	n.geometry_parsed_geometry_type = NavigationMesh.PARSED_GEOMETRY_STATIC_COLLIDERS
	n.geometry_collision_mask = Kaempfer.EBENE_WELT
	n.agent_radius = 0.4
	n.agent_height = 1.8
	# Figuren steigen auf nichts hinauf, schon ein Bierkasten (0,3 m) hält sie auf: Der Weg muss darum herum führen
	n.agent_max_climb = 0.2
	n.cell_size = 0.1
	n.cell_height = 0.1
	Umwege.trage_ein(self)
	netz.navigation_mesh = n
	netz.bake_navigation_mesh(false)


## Ein Satz für den Spieler, oben links
func aufgabe() -> String:
	return Texte.text("aufgabe.zone%d" % nummer) if nummer > 1 else ""


## Was Fistus als Nächstes tun muss. Der Testspieler fragt das ab.
## Felder: name, ort (Vector3), tat (gehen, benutzen, schlagen, trinken, warten), ziel (Node3D, optional)
func naechstes_ziel() -> Dictionary:
	return {}


func hat_kennung_zerstoert(kennung: String) -> bool:
	return kennung in Spiel.stand.zerstoert


## Kommt der Testspieler dort ohne Umweg hin?
func erreichbar(_n: Node3D) -> bool:
	return true


## Gegen wen eine Niederlage zählt, leer heißt: gegen niemand Besonderen
func gegner_name() -> String:
	return ""


## Wandstellen für Plakate über seine Taten: {ort, dreh, wo}. Die erste sieht er zuerst.
func ruf_stellen() -> Array[Dictionary]:
	return []


## Hätte gerade jemand Zeit, mit ihm eine alte Rechnung zu begleichen?
func raecher_passt() -> bool:
	return freies_spiel != null


## Neue Angriffe warten, solange etwas Wichtiges läuft
func darf_lernen() -> bool:
	return not Spiel.fistus.in_pruefung and not (zwischen and zwischen.kaempft()) and not (ruf and is_instance_valid(ruf.raecher) and ruf.raecher.stoert())


## Zu wem ein Ängstlicher rennt, um zu petzen. null heißt: Da ist keiner.
func petzziel(_ort: Vector3) -> Kaempfer:
	return null


## Der Petzer ist angekommen
func gepetzt(_wer: Gast, _bei: Kaempfer) -> void:
	pass


## Ein Gast oder die Security hat eine Schandtat gesehen
func tat_gesehen(_art: String, _opfer: Node) -> void:
	pass


## Wo sich gerade Leute prügeln und alle hinschauen, INF heißt nirgends
func ort_der_schlaegerei() -> Vector3:
	return Vector3.INF


## Jemand hat eine Tötung gesehen
func toetung_gesehen() -> void:
	pass


## Mausbewegung während der Türprüfung
func maus_bewegt(_waagerecht: float) -> void:
	pass


## Nächste Figur, die Fistus gerade sieht
func zeuge() -> Kaempfer:
	var bester: Kaempfer = null
	for k: Kaempfer in get_tree().get_nodes_in_group("figuren"):
		if k.sieht_fistus() and (bester == null or k.abstand(Spiel.fistus) < bester.abstand(Spiel.fistus)):
			bester = k
	return bester
