class_name Anquatschen
extends Node
## Leute anquatschen: schnorren, anmachen, nach dem Lied fragen und die passende Beleidigung aussuchen.

## Beim Schnorren gab es „zigarette", „schluck", „zug" oder nichts
signal geschnorrt(von: Kaempfer, was: String)

## Der Satz mit den zwei Euro in fistus.schnorren und der mit dem Pappaufsteller in gast.anmachen
const ZWEI_EURO := 2
const PAPPE := 2
const AUFSTELLER := ["aufsteller", "ingo_aufsteller"]
## Welche Zeile in beleidigung.bier zu welchem Getränk gehört
const BIERWAHL := {"radler": 0, "alkoholfrei": 1, "hugo": 3}
const STROHHALM := 2
## Zeilen in beleidigung.koerper, die erste geht nur bei der Discokugel
const KOERPER := {"dick": [0, 4], "duenn": [1, 5], "glatze": [2], "nase": [3]}

var fistus: Fistus
## Es gibt höchstens einen Kenner je Zone
var kenner_da := false
var _schnorrt := 0
var _pause := 0.0
var _wie_oft := {}
## Der letzte Zuhörer war ein Pappaufsteller
var _bei_pappe := false
## Sätze, die gleich noch kommen: [Sekunden, Callable]
var _gleich := []
var _nah := {}
var _hinweis := 0.0


func _physics_process(delta: float) -> void:
	_pause = maxf(_pause - delta, 0.0)
	for g: Array in _gleich.duplicate():
		g[0] -= delta
		if g[0] <= 0.0:
			_gleich.erase(g)
			g[1].call()
	_hinweis -= delta
	if _hinweis <= 0.0:
		_hinweis = 0.5
		_gib_hinweise()
	if Spiel.szene != null or _pause > 0.0 or fistus.in_pruefung or not fistus.ist_frei():
		return
	if Input.is_action_just_pressed("schnorren"):
		schnorre()
	elif Input.is_action_just_pressed("lied"):
		frage_nach_lied()


func _gib_hinweise() -> void:
	var k: Krawatte = Spiel.zone.krawatte if Spiel.zone else null
	if k == null or Spiel.szene != null:
		return
	if k.darf("schnorren"):
		for g: Kaempfer in get_tree().get_nodes_in_group("figuren"):
			if g is Gast and g.kennung.is_empty() and not g.liegt and g.abstand(fistus) < 3.0:
				_nah[g.get_instance_id()] = true
		if _nah.size() >= 3:
			k.hinweis("schnorren")
	if k.darf("lied") and Spiel.zone.get("schlange") and Spiel.zone.fistus_nah(Spiel.zone.schlange.global_position, 6.0):
		k.hinweis("lied")


## Der wievielte Versuch dieser Art ist das bei ihm? 0 heißt: Er hat genug und dreht sich weg.
func versuch(z: Node, art: String) -> int:
	var name_ := "%d %s" % [z.get_instance_id(), art]
	if _wie_oft.get(name_, 0) >= int(Werte.zahl("welt", "anquatschen.hoechstens")):
		if z is Gast:
			z.wende_dich_ab()
		return 0
	_wie_oft[name_] = _wie_oft.get(name_, 0) + 1
	return _wie_oft[name_]


## Die nächste Figur vor ihm, die zuhört, oder der Pappaufsteller, wenn er näher steht
func _zuhoerer(weite: float) -> Node3D:
	var z: Node3D = fistus.unfug.ansprechbar(weite)
	if z is Gegner and z.wuetend:
		z = null
	for p: Zerstoerbar in get_tree().get_nodes_in_group("zerstoerbar"):
		var weg := p.global_position - fistus.global_position
		weg.y = 0
		if p.kennung in AUFSTELLER and not p.kaputt and weg.length() < minf(weite, z.abstand(fistus) if z else weite) and rad_to_deg(fistus.vorn().angle_to(weg)) < 30.0:
			return p
	return z


func _hoert_zu(z: Variant) -> bool:
	return is_instance_valid(z) and (z is Zerstoerbar and not z.kaputt or z is Kaempfer and not (z.liegt or z.fliegt or z is Gegner and z.wuetend))


func _rede(name_: String, satz: String, danach: Callable) -> void:
	var dauer := Werte.zahl("welt", name_ + ".dauer")
	_pause = dauer + 0.3
	fistus.sagt(satz, dauer + 0.5)
	fistus.figur.spiele("groelen" if name_ == "lied" else "schnorren", dauer, "oben")
	fistus.beginne(name_, dauer, 1.0, danach, 0.8)


# --- Schnorren und Anmachen -----------------------------------------------

func schnorre() -> void:
	_krawatte_weiss("schnorren")
	_schnorrt += 1
	var anmache := _schnorrt % int(Werte.zahl("welt", "schnorren.anmachen_jede")) == 0
	var satz := Texte.zufall("fistus.anmachen" if anmache else "fistus.schnorren")
	var z := _zuhoerer(Werte.zahl("welt", "anquatschen.reichweite"))
	if z and versuch(z, "schnorren") == 0:
		z = null
	var wen: WeakRef = weakref(z)
	_rede("schnorren", satz, func() -> void:
		var er: Node3D = wen.get_ref()
		if not _hoert_zu(er):
			return
		if anmache:
			mache_an(er)
		else:
			bettle(er, satz))


## Klappt nie
func mache_an(z: Node3D) -> void:
	Ereignisse.schandtat.emit("anmachen", z.global_position, z)
	if _antwortet_pappe(z):
		return
	var saetze := Texte.alle("gast.anmachen")
	saetze.remove_at(PAPPE)
	z.sagt(saetze[Spiel.zufall.randi() % saetze.size()])


## Gibt zurück, was es gab, leer heißt Absage
func bettle(z: Node3D, satz: String) -> String:
	Ereignisse.schandtat.emit("schnorren", z.global_position, z)
	if _antwortet_pappe(z):
		return ""
	var pause: bool = z is Roadie and (z.raucht > 0.0 or z.macht_pause)
	var chance := Werte.zahl("welt", "schnorren.roadie" if pause else "schnorren.klappt")
	if Spiel.koerper.nass > 0.0 or satz == Texte.alle("fistus.schnorren")[ZWEI_EURO] or Spiel.zufall.randf() >= chance:
		_lehne_ab(z)
		return ""
	z.sagt(Texte.zufall("gast.schnorren_ja"))
	var was := "zigarette"
	var w := Spiel.zufall.randf()
	if not pause and w >= Werte.zahl("welt", "schnorren.zigarette"):
		var hat_joint: bool = z.sache != null and z.sache.art == "joint"
		was = "zug" if hat_joint and w >= Werte.zahl("welt", "schnorren.zigarette") + Werte.zahl("welt", "schnorren.schluck") else "schluck"
	if was == "zigarette":
		# Was glüht, steckt im Mund und belegt keine Hand
		fistus.handlung = {}
		fistus.glut.nimm("zigarette")
	else:
		fistus.handlung = {}
		fistus.haende.trinke_direkt(was, func() -> void:
			if was == "zug":
				Spiel.koerper.wirkungen["cannabis"] = maxf(Spiel.koerper.wirkungen.get("cannabis", 0.0), Werte.zahl("welt", "schnorren.zug_wirkt")))
	geschnorrt.emit(z, was)
	return was


func _lehne_ab(z: Kaempfer) -> void:
	z.sagt(Texte.zufall("gast.schnorren_nein"))
	_gleich.append([Werte.zahl("welt", "schnorren.absage_nach"), func() -> void:
		if fistus.angreifbar():
			fistus.sagt(Texte.zufall("fistus.schnorren_absage"))])
	if z is Gast and z.art == "schlaeger" and z.kennung.is_empty() and Spiel.zufall.randf() < Werte.zahl("welt", "schnorren.schlaeger_greift_an"):
		z.werde_wuetend()
	geschnorrt.emit(z, "")


## Der Aufsteller sagt nichts. Der nächste, mit dem Fistus redet, klärt ihn auf.
func _antwortet_pappe(z: Node3D) -> bool:
	if z is Zerstoerbar:
		_bei_pappe = true
		return true
	if not _bei_pappe:
		return false
	_bei_pappe = false
	z.sagt(Texte.alle("gast.anmachen")[PAPPE])
	return true


# --- Das Lied -------------------------------------------------------------

func frage_nach_lied() -> void:
	_krawatte_weiss("lied")
	var z := _zuhoerer(Werte.zahl("welt", "anquatschen.reichweite"))
	if z and versuch(z, "lied") == 0:
		z = null
	var wen: WeakRef = weakref(z)
	_rede("lied", Texte.zufall("fistus.lied"), func() -> void:
		var er: Node3D = wen.get_ref()
		if _hoert_zu(er):
			spiele_vor(er))


## Gibt zurück, ob er lacht. Fast alle lachen, höchstens einer je Zone kennt es.
func spiele_vor(z: Node3D) -> bool:
	Ereignisse.schandtat.emit("lied", z.global_position, z)
	if _antwortet_pappe(z):
		return false
	if not kenner_da and z is Gast and Spiel.zufall.randf() < Werte.zahl("welt", "lied.kennt"):
		kenner_da = true
		z.sagt(Texte.zufall("gast.lied_kennt"))
		Ton.stimme(z, "jubeln")
		z.huepfe(Werte.zahl("welt", "lied.huepfen"))
		fistus.figur.spiele("huepfen", 0.0, "arme")
		return false
	z.sagt(Texte.zufall("gast.lied"))
	Ton.stimme(z, "lachen")
	if z.figur:
		z.figur.spiele("auslachen")
	Lachzeichen.gib(z)
	return true


# --- Beleidigen -----------------------------------------------------------

## Ein Satz, der zu dem passt, was man sieht. Ohne Gegenüber einer für jeden.
func beleidigung(z: Node3D) -> String:
	var gruppen := ["beleidigung.jeder", "beleidigung.jeder", "beleidigung.outfit"]
	var genau := {}
	if z is Kaempfer:
		if z.abstand(fistus) < Werte.zahl("welt", "beleidigen.mund"):
			gruppen.append("beleidigung.mund")
		if z.sache and z.sache.strohhalm:
			genau["beleidigung.bier"] = [STROHHALM]
		elif z.sache and z.sache.substanz() in BIERWAHL:
			genau["beleidigung.bier"] = [BIERWAHL[z.sache.substanz()]]
		if z.has_meta("tanzt") or z.figur and z.figur.grundhaltung.begins_with("tanzen"):
			gruppen.append("beleidigung.tanz")
		if z.stimme == "ingo" or Spiel.stand.zone == 2:
			gruppen.append("beleidigung.musik")
		var koerper := koerpersaetze(z)
		if not koerper.is_empty():
			genau["beleidigung.koerper"] = koerper
	gruppen.append_array(genau.keys())
	var gruppe: String = gruppen[Spiel.zufall.randi() % gruppen.size()]
	if not genau.has(gruppe):
		return Texte.zufall(gruppe)
	return Texte.alle(gruppe)[genau[gruppe][Spiel.zufall.randi() % genau[gruppe].size()]]


## Zeilen aus beleidigung.koerper, die auf ihn zutreffen
static func koerpersaetze(z: Kaempfer) -> Array[int]:
	var namen := [z.modell if z is Gast else "", z.kennung, "roadie" if z is Roadie else "", z.aussehen if z is Roadie else "", z.stimme if z.ist_boss else ""]
	var zeilen: Array[int] = []
	for m: String in KOERPER:
		var liste := Werte.wort("figuren", "aussehen." + m).split(" ")
		if namen.any(func(n: String) -> bool: return not n.is_empty() and n in liste):
			zeilen.append_array(KOERPER[m])
	if Spiel.stand.zone != 2:
		zeilen.erase(0)
	return zeilen


## Auch beschimpft sagt der Pappaufsteller nichts
func beschimpft_pappe(weite: float) -> bool:
	return _zuhoerer(weite) is Zerstoerbar and _antwortet_pappe(_zuhoerer(weite))


func _krawatte_weiss(name_: String) -> void:
	if Spiel.zone and Spiel.zone.krawatte:
		Spiel.zone.krawatte.erledigt(name_)
