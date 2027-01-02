class_name Zwischenkampf
extends Node
## Irgendwer im Weg: Ein zufälliger Gast löst sich aus der Umgebung und will es wissen, Umstehende bilden einen Kreis.
## Die Zone sagt mit faellig(), wer als Nächstes dran ist, und fragt mit steht_aus(), ob sie noch warten muss.
## Verliert Fistus, geht es ohne Neustart weiter: Er steht wieder auf, der andere bleibt stehen und stichelt.

signal gewonnen(kennung: String)

enum Lage { RUHE, KOMMT, REDET, KAMPF, LIEGT, STICHELT }

const WERTE := Zwischengegner.WERTE
const HOCH := 1.6

## In Tests der übrigen Regeln und auf Bildern tritt niemand in den Weg, sonst träfe der Zufall jedes davon.
## --zwischen=vorplatz:treter holt für ein Bild sofort jemanden.
static var an := not Aufruf.testlauf() and not Aufruf.hat("messen") and (not Aufruf.nimmt_auf() or not Aufruf.wert("zwischen").is_empty())

var lage := Lage.RUHE
var gegner: Zwischengegner
## Welcher der drei gerade läuft
var kennung := ""
## Wie oft Fistus hier schon am Boden lag, für Tests
var verloren := 0
var _zone: Zone
var _ruhig := 0.0
var _uhr := 0.0
var _takt := 0.0
var _stichelt := 0.0
## Fistus war nach der Niederlage schon einmal weit genug weg
var _war_weg := false
var _warteplatz := Vector3.INF
var _gefordert := false
var _abgewunken := {}
var _kreis: Array[Dictionary] = []
var _mitte := Vector3.ZERO
var _anfeuern := 0.0
var _stoerung := false
## So lange war der Gegner schon nicht mehr in Fistus' Reichweite
var _fort := 0.0


static func neu(zone: Zone) -> Zwischenkampf:
	var z := Zwischenkampf.new()
	z._zone = zone
	return z


static func besiegte() -> Array:
	return Spiel.stand.merker.get_or_add("zwischen", [])


static func war(kennung_: String) -> bool:
	return besiegte().any(func(d: Dictionary) -> bool: return d.kennung == kennung_)


## Ein alter Stand oder ein Sprung mitten hinein: Diese hier sind schon erledigt.
static func gilt_als_besiegt(kennungen: Array) -> void:
	for k: String in kennungen:
		if not war(k):
			besiegte().append({"kennung": k, "modell": "", "art": ""})


# --- Was die Zone wissen will ----------------------------------------------

## Muss hier noch jemand besiegt werden, bevor es weitergeht?
func steht_aus(kennungen: Array) -> bool:
	return an and kennungen.any(func(k: String) -> bool: return not war(k))


## Steht ihm gerade jemand im Weg, ob er kämpft oder nur stichelt?
func laeuft() -> bool:
	return lage != Lage.RUHE


func kaempft() -> bool:
	return lage in [Lage.KOMMT, Lage.REDET, Lage.KAMPF, Lage.LIEGT]


## Solange der andere nur stichelt, ist es ruhig genug für alles andere
func ruht() -> bool:
	return lage == Lage.STICHELT


## Fistus will weiter, aber einer fehlt noch: Der kommt in der nächsten ruhigen Sekunde.
func fordere() -> void:
	_gefordert = true


func ziel() -> Dictionary:
	if not is_instance_valid(gegner) or gegner.liegt or lage == Lage.RUHE:
		return {}
	if lage in [Lage.KOMMT, Lage.REDET]:
		return {"name": "Jemand kommt", "tat": "warten"}
	if lage == Lage.LIEGT:
		return {"name": "Aufstehen", "tat": "warten"}
	return {"name": "%s %d" % [gegner.name_text, int(gegner.leben / 50.0)], "tat": "schlagen", "ziel": gegner, "boss": lage == Lage.KAMPF}


func aufgabe() -> String:
	return Texte.text("aufgabe.zwischenkampf") % gegner.name_text if is_instance_valid(gegner) and laeuft() else ""


# --- Ablauf -----------------------------------------------------------------

func _physics_process(delta: float) -> void:
	if not an or Spiel.fistus == null or Spiel.zone != _zone:
		return
	var f := Spiel.fistus
	if lage == Lage.RUHE:
		_ruhig = _ruhig + delta if _ist_ruhig() else 0.0
		if _ruhig >= Werte.zahl(WERTE, "ablauf.ruhe"):
			var wer := _zone.zwischenkampf_faellig(_gefordert) if Aufruf.wert("zwischen").is_empty() else Aufruf.wert("zwischen").get_slice(":", 0) if besiegte().is_empty() else ""
			if not wer.is_empty() and Spiel.kampf.nimm_buehne(self):
				_beginne(wer)
		return
	if not is_instance_valid(gegner):
		_ende()
		return
	if _zone.gegner_name() != "" and _zone.gegner_name() != "zwischen":
		# Ein Boss oder die Prügelei geht vor
		_brich_ab()
		return
	_uhr += delta
	_halte_kreis(delta)
	match lage:
		Lage.KOMMT: _komme(f)
		Lage.REDET:
			gegner.schaue_zu(f.global_position, delta)
			if _uhr >= Werte.zahl(WERTE, "ablauf.rede") and not _gestoert():
				_kaempfe()
		Lage.KAMPF:
			_achte_auf_stoerung()
			_hole_heran(delta, f)
		Lage.LIEGT:
			gegner.schaue_zu(f.global_position, delta)
			gegner.figur.halte("jubeln")
			if _uhr >= Werte.zahl(WERTE, "ablauf.liegt"):
				_steh_auf(f)
		Lage.STICHELT: _stichle(delta, f)


## Kein Kampf, keine Szene, kein Rausch, keine Überdosis, kein Amoklauf und keine Prüfung
func _ist_ruhig() -> bool:
	return Spiel.szene == null and not Spiel.laedt and not Spiel.kampf.laeuft() and not _gestoert() and _zone.gegner_name().is_empty() and Spiel.fistus.ist_frei() and not Spiel.fistus.in_pruefung


func _gestoert() -> bool:
	var f := Spiel.fistus
	return Spiel.szene != null or Spiel.koerper.schaeumt or f.rausch.kotzt() or f.krampf_zeit > 0.0


func _beginne(wer: String) -> void:
	kennung = wer
	_gefordert = false
	var gast := _suche()
	if gast == null:
		gast = _hole_herein()
	var arten := Zwischengegner.ARTEN.filter(func(a: String) -> bool: return not besiegte().any(func(d: Dictionary) -> bool: return d.art == a))
	var kampfart: String = arten[Spiel.zufall.randi() % arten.size()]
	if ":" in Aufruf.wert("zwischen"):
		kampfart = Aufruf.wert("zwischen").get_slice(":", 1)
	gegner = Zwischengegner.aus(gast, wer, kampfart)
	gast.verlasse_platz()
	_zone.add_child(gegner)
	gast.queue_free()
	gegner.umgefallen.connect(func(_tot: bool) -> void: _besiegt())
	Ereignisse.treffer.connect(_bei_treffer)
	_wechsle(Lage.KOMMT)


## Zufällig, wer in der Nähe steht und gerade nichts zu tun hat. Wer einen Weg zu Fistus hat, versteht sich.
func _suche() -> Gast:
	var alle := get_tree().get_nodes_in_group("figuren").filter(func(k: Node) -> bool: return kommt_infrage(k))
	alle = alle.filter(func(k: Gast) -> bool: return _hat_weg(k.global_position))
	return alle[Spiel.zufall.randi() % alle.size()] if not alle.is_empty() else null


## Nie Leute mit Namen, Aufgabe oder Ruf, nie Schlafende, nie jemand, der schon einmal lag
func kommt_infrage(k: Node) -> bool:
	if not k is Gast or k.get_script() != Gast:
		return false
	var g := k as Gast
	if not g.kennung.is_empty() or g.gesteuert or g.statist or not g.kaempft or g.has_meta("schlange") or g.has_meta("ruf"):
		return false
	if g.liegt or g.fliegt or g.gepackt or g.steht_auf or g.wuetend or g.tut != Gast.Tut.ALLTAG or not g.kann_handeln() or g.ausgezogen or g.leben < g.leben_max:
		return false
	if g.treiben and (g.treiben.tut == "kotzen" or g.treiben.gebunden()):
		return false
	if besiegte().any(func(d: Dictionary) -> bool: return d.modell == g.modell):
		return false
	var weit := g.abstand(Spiel.fistus)
	return weit >= Werte.zahl(WERTE, "ablauf.mindestens") and weit <= Werte.zahl(WERTE, "ablauf.umkreis") and absf(g.global_position.y - Spiel.fistus.global_position.y) < HOCH


func _hat_weg(von: Vector3) -> bool:
	var karte := _zone.get_world_3d().navigation_map
	var bis := Spiel.fistus.global_position
	var weg := NavigationServer3D.map_get_path(karte, von, bis, true)
	return not weg.is_empty() and Kaempfer.weit(weg[-1], bis) < 1.2


## Niemand Passendes da: Einer kommt aus der Nähe herein, von dort, wo Fistus nicht hinsieht.
func _hole_herein() -> Gast:
	var g := Gast.neu("", Spiel.fistus.global_position)
	for i in 8:
		if not besiegte().any(func(d: Dictionary) -> bool: return d.modell == g.modell):
			break
		g.free()
		g = Gast.neu("", Spiel.fistus.global_position)
	g.position = _stelle(5.0, 11.0, true)
	_zone.add_child(g)
	return g


## Eine freie Stelle rund um Fistus, zu der ein Weg führt. versteckt: Er schaut gerade nicht hin.
func _stelle(von: float, bis: float, versteckt: bool, platz := 0.0) -> Vector3:
	var karte := _zone.get_world_3d().navigation_map
	var f := Spiel.fistus.global_position
	var beste := f
	var guete := -INF
	for i in 40:
		var w := Spiel.zufall.randf() * TAU
		var o := NavigationServer3D.map_get_closest_point(karte, f + Vector3(sin(w), 0, cos(w)) * Spiel.zufall.randf_range(von, bis))
		var weit := Kaempfer.weit(o, f)
		if absf(o.y - f.y) > 1.0 or weit < von * 0.8:
			continue
		var g := -absf(weit - (von + bis) / 2.0) * 0.2
		if versteckt and Spiel.fistus.blick().slide(Vector3.UP).normalized().dot((o - f).slide(Vector3.UP).normalized()) > 0.2:
			g -= 5.0
		if platz > 0.0:
			g -= maxf(platz - _naechstes_benutzbare(o), 0.0) * 4.0
		if not _hat_weg(o):
			g -= 50.0
		if g > guete:
			guete = g
			beste = o
	return beste


## Abstand zum nächsten Bier, Essen oder zur nächsten Tür
func _naechstes_benutzbare(o: Vector3) -> float:
	var nah := 99.0
	for n: Node in get_tree().get_nodes_in_group("benutzbar"):
		if n is Node3D and not n is Kaempfer and absf(n.global_position.y - o.y) < 2.5:
			nah = minf(nah, Kaempfer.weit(n.global_position, o))
	return nah


func _komme(f: Fistus) -> void:
	var steht := Werte.zahl(WERTE, "ablauf.steht")
	if gegner.abstand(f) <= steht:
		_rede()
		return
	# Er stellt sich vor ihn, nicht neben oder hinter ihn
	var vor := f.global_position + f.vorn().slide(Vector3.UP).normalized() * steht * 0.8
	gegner.geh(vor if gegner.abstand(f) > 4.0 else f.global_position, Werte.zahl(WERTE, "ablauf.tempo"))
	if _uhr >= Werte.zahl(WERTE, "ablauf.spaetestens"):
		_uhr = 0.0
		gegner.global_position = _stelle(3.0, 6.0, true) + Vector3.UP * 0.05


func _rede() -> void:
	gegner.geh(Vector3.INF)
	gegner.sagt(Texte.zufall("zwischen.%s" % gegner.kampfart))
	gegner.figur.spiele("beleidigen", 0.0, "oben")
	Ton.stimme(gegner, "meckern")
	_stelle_kreis()
	Ereignisse.boss_beginnt.emit(gegner)
	_wechsle(Lage.REDET)


func _kaempfe() -> void:
	if not is_instance_valid(gegner) or gegner.liegt or lage in [Lage.KAMPF, Lage.LIEGT]:
		return
	gegner.wartet = false
	gegner.leben = gegner.leben_max
	if not gegner.kampf_laeuft:
		gegner.beginne_kampf()
	else:
		gegner.wuetend = true
		Ereignisse.boss_beginnt.emit(gegner)
	gegner.pause = 0.6
	if _kreis.is_empty():
		_stelle_kreis()
	Ton.spiele("menge_raunen_2", gegner.global_position, "stimmen", "Stimmen")
	_wechsle(Lage.KAMPF)


## Überdosis, Kotzen, Krampf: Der andere wartet anständig ab.
func _achte_auf_stoerung() -> void:
	var stoert := _gestoert()
	if stoert == _stoerung:
		return
	_stoerung = stoert
	if stoert:
		gegner.halte_ein()
	else:
		gegner.wartet = false
		gegner.pause = maxf(gegner.pause, 1.0)


## Wer zu lange fortbleibt, etwa hinter einer Theke klemmt, kommt wieder. Sieht niemand hin, steht er gleich näher.
func _hole_heran(delta: float, f: Fistus) -> void:
	_fort = _fort + delta if gegner.abstand(f) > 2.6 and not gegner.wartet and not gegner.fliegt else 0.0
	if _fort < Werte.zahl(WERTE, "ablauf.fort"):
		return
	gegner.komm()
	if _fort > Werte.zahl(WERTE, "ablauf.fort") * 2.0:
		_fort = 0.0
		gegner.global_position = _stelle(3.0, 5.0, true) + Vector3.UP * 0.05


func _bei_treffer(t: Treffer, wer: Node3D) -> void:
	if wer != gegner or t.taeter != Spiel.fistus or gegner.liegt or _gestoert():
		return
	if lage in [Lage.KOMMT, Lage.REDET]:
		if lage == Lage.KOMMT:
			_rede()
		_kaempfe.call_deferred()
	elif lage == Lage.STICHELT:
		_kaempfe.call_deferred()


# --- Verlieren ----------------------------------------------------------------

## Kein Neustart, keine Szene: true heißt, die Niederlage gehört hierher. Auch wenn ihn ein anderer umhaut, während der hier nur stichelt.
func faengt_ab() -> bool:
	if not laeuft() or not is_instance_valid(gegner):
		return false
	if lage == Lage.LIEGT:
		return true
	verloren += 1
	_liege.call_deferred()
	return true


func _liege() -> void:
	var f := Spiel.fistus
	gegner.halte_ein()
	gegner.wuetend = false
	Ereignisse.boss_endet.emit(gegner)
	f.stuerze(Werte.zahl(WERTE, "ablauf.liegt"))
	f.schutz_zeit = Werte.zahl(WERTE, "ablauf.liegt") + Werte.zahl(WERTE, "ablauf.schutz")
	Spiel.koerper.leben = 1.0
	gegner.sagt(Texte.zufall("zwischen.sieg"))
	Ton.spiele("menge_jubel", gegner.global_position, "stimmen", "Stimmen")
	_wechsle(Lage.LIEGT)


func _steh_auf(f: Fistus) -> void:
	Spiel.koerper.leben = maxf(Spiel.koerper.leben, Werte.zahl("fistus", "leben.start") * Werte.zahl(WERTE, "ablauf.halb"))
	f.boden_zeit = 0.0
	gegner.leben = gegner.leben_max
	_loese_kreis()
	_warteplatz = _stelle(Werte.zahl(WERTE, "ablauf.wartet_von"), Werte.zahl(WERTE, "ablauf.wartet_bis"), false, Werte.zahl(WERTE, "ablauf.platz"))
	_war_weg = false
	_stichelt = 1.5
	_wechsle(Lage.STICHELT)


func _stichle(delta: float, f: Fistus) -> void:
	var weit := gegner.abstand(f)
	if Kaempfer.weit(gegner.global_position, _warteplatz) > 0.6 and _uhr < 12.0:
		gegner.geh(_warteplatz, 2.4)
	else:
		gegner.geh(Vector3.INF)
		gegner.schaue_zu(f.global_position, delta)
		_war_weg = true
	_war_weg = _war_weg or weit > Werte.zahl(WERTE, "ablauf.nah") + 1.5
	_stichelt -= delta
	if _stichelt <= 0.0 and weit < 16.0:
		_stichelt = Werte.spanne(WERTE, "ablauf.sticheln")
		gegner.sagt(Texte.zufall("zwischen.stichelt"))
		gegner.figur.spiele("beleidigen" if Spiel.zufall.randf() < 0.5 else "heranwinken", 0.0, "oben")
	if _war_weg and weit < Werte.zahl(WERTE, "ablauf.nah") and not _gestoert() and f.angreifbar():
		_kaempfe()


# --- Ende ---------------------------------------------------------------------

func _besiegt() -> void:
	var k := kennung
	besiegte().append({"kennung": k, "modell": gegner.modell, "art": gegner.kampfart})
	gegner.sagt(Texte.zufall("zwischen.besiegt"))
	Ton.spiele("menge_jubel", gegner.global_position, "stimmen", "Stimmen")
	Ereignisse.wucht.emit(0.12, 0.5)
	_ende()
	Spiel.speichere()
	gewonnen.emit(k)


## Boss, Prügelei oder Szene geht vor: Er trollt sich, sein Platz in der Reihe bleibt.
func _brich_ab() -> void:
	Ereignisse.boss_endet.emit(gegner)
	gegner.queue_free()
	_ende()


func _ende() -> void:
	_loese_kreis()
	if Ereignisse.treffer.is_connected(_bei_treffer):
		Ereignisse.treffer.disconnect(_bei_treffer)
	Spiel.kampf.gib_buehne(self)
	kennung = ""
	gegner = null
	_stoerung = false
	_ruhig = 0.0
	_wechsle(Lage.RUHE)


func _exit_tree() -> void:
	if Ereignisse.treffer.is_connected(_bei_treffer):
		Ereignisse.treffer.disconnect(_bei_treffer)
	Spiel.kampf.gib_buehne(self)


func _wechsle(neu_: Lage) -> void:
	lage = neu_
	_uhr = 0.0


# --- Der Kreis -----------------------------------------------------------------

## Umstehende kommen näher und feuern an. Jeder Platz ist frei von Möbeln und hat einen Weg.
func _stelle_kreis() -> void:
	if not _kreis.is_empty():
		return
	_mitte = (gegner.global_position + Spiel.fistus.global_position) / 2.0
	var alle := get_tree().get_nodes_in_group("figuren").filter(func(k: Node) -> bool: return _darf_zusehen(k))
	alle.sort_custom(func(a: Gast, b: Gast) -> bool: return Kaempfer.weit(a.global_position, _mitte) < Kaempfer.weit(b.global_position, _mitte))
	for g: Gast in alle.slice(0, int(Werte.zahl(WERTE, "kreis.leute"))):
		var o := _ringplatz(g.global_position)
		if o == Vector3.INF:
			continue
		var alt := g.platz
		g.nimm_platz({"ort": o, "blick": _mitte, "haltung": "jubeln"})
		if not alt.is_empty():
			alt["wer"] = g
		_kreis.append({"wer": g, "alt": alt, "ort": o})
	_anfeuern = 0.5


func _darf_zusehen(k: Node) -> bool:
	if not k is Gast or k.get_script() != Gast:
		return false
	var g := k as Gast
	return g.kennung.is_empty() and not (g.gesteuert or g.statist or g.steht_fest or g.liegt or g.fliegt or g.gepackt or g.wuetend) and not g.has_meta("schlange") \
		and not g.has_meta("ruf") and g.tut == Gast.Tut.ALLTAG and not g.platz.is_empty() and not (g.treiben and g.treiben.gebunden()) \
		and Kaempfer.weit(g.global_position, _mitte) < Werte.zahl(WERTE, "kreis.umkreis") and absf(g.global_position.y - _mitte.y) < HOCH


## Der nächste freie Platz auf dem Ring, sonst INF
func _ringplatz(von: Vector3) -> Vector3:
	var r := Werte.zahl(WERTE, "kreis.radius")
	var w0 := atan2(von.x - _mitte.x, von.z - _mitte.z)
	for i in 14:
		var w := w0 + ceilf(i / 2.0) * (1 if i % 2 else -1) * 0.42
		for weiter: float in [0.0, 0.7]:
			var o := _mitte + Vector3(sin(w), 0, cos(w)) * (r + weiter)
			if _ist_frei(o) and not _kreis.any(func(d: Dictionary) -> bool: return Kaempfer.weit(d.ort, o) < 1.0):
				return Vector3(o.x, _mitte.y, o.z)
	return Vector3.INF


## Begehbar, kein Möbel, und niemand steht dort schon fest
func _ist_frei(o: Vector3) -> bool:
	var welt := _zone.get_world_3d()
	var nah := NavigationServer3D.map_get_closest_point(welt.navigation_map, o)
	if Kaempfer.weit(nah, o) > 0.1 or absf(nah.y - o.y) > 0.6:
		return false
	var frage := PhysicsShapeQueryParameters3D.new()
	var kapsel := CylinderShape3D.new()
	kapsel.radius = 0.38
	kapsel.height = 1.5
	frage.shape = kapsel
	frage.transform.origin = nah + Vector3.UP * 1.0
	frage.collision_mask = Kaempfer.EBENE_WELT
	return welt.direct_space_state.intersect_shape(frage, 1).is_empty()


func _halte_kreis(delta: float) -> void:
	if lage == Lage.STICHELT or lage == Lage.KOMMT:
		return
	var f := Spiel.fistus
	_takt -= delta
	if _zone.menge:
		_zone.menge.mach_platz([f.global_position, gegner.global_position], Werte.zahl(WERTE, "kreis.menge"))
	if _takt <= 0.0:
		_takt = 0.25
		var weite := Werte.zahl(WERTE, "kreis.abstand")
		for k: Node in get_tree().get_nodes_in_group("figuren"):
			if k is Gast and k.get_script() == Gast and absf(k.global_position.y - _mitte.y) < HOCH:
				var nah := Geometry3D.get_closest_point_to_segment(k.global_position, f.global_position, gegner.global_position)
				if Kaempfer.weit(k.global_position, nah) < weite - 0.6:
					k.mach_platz(nah, weite)
	_anfeuern -= delta
	if _anfeuern <= 0.0 and not _kreis.is_empty():
		_anfeuern = Werte.spanne(WERTE, "kreis.anfeuern")
		var g: Variant = _kreis[Spiel.zufall.randi() % _kreis.size()].wer
		if is_instance_valid(g) and not g.liegt and g.tut == Gast.Tut.ALLTAG:
			g.figur.spiele("jubeln", 1.6)
			if Spiel.zufall.randf() < 0.45:
				g.sagt(Texte.zufall("zwischen.anfeuern"))
			elif not Ton.redet(g):
				Ton.stimme(g, "jubeln")


## Alle gehen dorthin zurück, wo sie vorher waren.
func _loese_kreis() -> void:
	for d in _kreis:
		var g: Variant = d.wer
		if is_instance_valid(g) and not g.liegt and g.platz.get("ort", Vector3.INF) == d.ort:
			g.nimm_platz(d.alt)
	_kreis.clear()
	if _zone.menge:
		_zone.menge.mach_platz([], 1.0)
