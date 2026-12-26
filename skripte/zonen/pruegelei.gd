class_name Pruegelei
extends Node
## Die große Prügelei: 20 Gäste, dazu das Duo huckepack oder drei Wellen Security.

signal gewonnen

const FLAECHE := Rect2(-6, -8, 12, 10)
## So viele Gäste klopfen ihm nach dem Sieg auf die Schulter
const GRATULANTEN := 4

var laeuft := false
## „duo" oder „security"
var variante := ""
var welle := 0
var huckepack: Huckepack
## Alle der laufenden Welle, auch wer schon erledigt ist
var _gegner: Array[Security] = []
## Wer in dieser Welle einmal lag. Er zählt auch dann noch, wenn er wieder aufsteht und geht.
var _besiegt := {}
var _duo_da := false
var _gaeste: Array[Pruegelgast] = []
var bierregen: Bierregen
## Erst nach dem Einmarsch geht es los
var _tobt := false
var _faellt := 5.0
var _naechste := -1.0
var _wartet_auf_messer := false
var _zone: Zone


func beginne(zone: Zone) -> void:
	_zone = zone
	laeuft = true
	variante = "duo" if not Spiel.stand.merker.tuersteher_besiegt else "security"
	Ton.musik("")
	for k: Kaempfer in get_tree().get_nodes_in_group("figuren"):
		if k is Gegner:
			k.beruhige_dich()
	Spiel.kampf.ruhe = 0.0
	if variante == "security":
		# Platz für alle drei Wellen, damit sich auch zwischen ihnen kein Gesicht wiederholt
		var alle := 0
		for w in 3:
			alle += int(Werte.zahl("zonen", "pruegelei.welle_%d" % (w + 1)))
		Security.schaffe_platz(get_tree(), alle)
	zone.menge.weiche([Rect2(-14, -11.4, 5, 1.6), Rect2(-8.6, -11.4, 16, 1.4), Rect2(9, -5, 5, 2), Rect2(1.6, 9.4, 8, 2.0), Rect2(-6.6, 9.2, 4.6, 0.9), Rect2(8.4, 0.4, 5.6, 4.4)])
	zone.menge.raufe(FLAECHE, int(Werte.zahl("zonen", "pruegelei.menge_paare")))
	var modelle := _verschiedene(int(Werte.zahl("zonen", "pruegelei.gaeste")))
	for i in modelle.size():
		var g := Pruegelgast.fuer(modelle[i])
		g.geht_heim = i % 3 > 0
		g.position = Vector3(-5.2 + (i % 5) * 2.6 + (i % 2) * 0.4, 0, -7.4 + (i / 5) * 2.7)
		zone.add_child(g)
		_gaeste.append(g)
	_zeige_einmarsch.call_deferred()


func _zeige_einmarsch() -> void:
	while is_inside_tree() and Spiel.szene != null:
		await get_tree().process_frame
	if is_inside_tree() and not _zone.is_queued_for_deletion() and laeuft and Spiel.laeuft():
		await Einmarsch.new().starte(_zone)


## Die 20 auf der Tanzfläche
func gaeste() -> Array[Pruegelgast]:
	return _gaeste.filter(func(g: Variant) -> bool: return is_instance_valid(g))


## Lauter verschiedene Modelle, zuerst die, die im Club gerade am seltensten herumstehen
static func _verschiedene(zahl: int) -> Array[String]:
	var alle: Array[String] = []
	alle.assign(Gast.MODELLE.keys())
	var da := {}
	for name_ in alle:
		da[name_] = Gast._mit_modell(name_).size() + Spiel.zufall.randf() * 0.5
	alle = alle.filter(func(n: String) -> bool: return not (n in Gast.EINMALIG and da[n] >= 1.0))
	alle.sort_custom(func(a: String, b: String) -> bool: return da[a] < da[b])
	alle.resize(mini(zahl, alle.size()))
	return alle


func _physics_process(delta: float) -> void:
	if not laeuft:
		return
	Spiel.kampf.ruhe = 0.0
	_pruefe_welle()
	_pruefe_duo()
	if not _tobt:
		return
	_haut_sich(delta)
	if variante != "security" or _naechste < 0.0:
		return
	_naechste -= delta
	if _naechste <= 0.0:
		_naechste = -1.0
		_beginne_welle()


## Duo oder erste Welle krachen durch die Tür. Sie warten noch, bis Fistus wieder selbst sieht.
func stuerme_herein() -> Array[Kaempfer]:
	Ton.spiele("wand_kracht", _zone.ausgang)
	Ton.spiele("menge_pruegelei", null, "stimmen", "Stimmen")
	if variante == "duo":
		huckepack = Huckepack.new()
		huckepack.position = _zone.ausgang + Vector3(0.5, 0, -2.0)
		_zone.add_child(huckepack)
		_duo_da = true
		_zone.sprecher["Jannik"] = huckepack
		_zone.sprecher["Kai"] = huckepack.strich
		huckepack.haelfte.connect(_messer)
		huckepack.besiegt.connect(_gewinne)
		huckepack.sagt(Texte.text("huckepack.einmarsch"))
		return [huckepack]
	welle = 0
	_beginne_welle()
	_gegner[0].sagt(Texte.text("security.einmarsch"))
	var alle: Array[Kaempfer] = []
	alle.assign(_gegner)
	return alle


## Der Einmarsch ist vorbei, ab jetzt gehen alle aufeinander los
func los() -> void:
	_tobt = true
	Ton.musik("techno_schlaegerei")
	bierregen = Bierregen.new()
	_zone.add_child(bierregen)
	_zone.krawatte.sage(Texte.text("krawatte.pruegelei"), 2)
	if huckepack:
		huckepack.beginne_kampf()
		_zone.krawatte.hinweis("huckepack")


func _beginne_welle() -> void:
	if welle == 2 and not Spiel.stand.dauerhaft.messer:
		_messer()
		return
	welle += 1
	_gegner.clear()
	_besiegt.clear()
	var viele := int(Werte.zahl("zonen", "pruegelei.welle_%d" % welle))
	Security.schaffe_platz(get_tree(), viele)
	for i in viele:
		var s := Security.neu(welle == 3)
		s.welle = true
		# Neben der Säule an der Garderobe, nicht in ihr
		s.position = _zone.ausgang + Vector3((i % 2) * 1.1 + 0.15, 0, -1.6 + (i / 2) * 1.2)
		_zone.add_child(s)
		s.werde_wuetend()
		_gegner.append(s)
	if not Ereignisse.liegt.is_connected(_bei_liegt):
		Ereignisse.liegt.connect(_bei_liegt)


## Einmal umgehauen heißt erledigt, egal ob er danach liegen bleibt, wieder aufsteht oder geht.
func _bei_liegt(wer: Kaempfer, _tot: bool, _durch: bool) -> void:
	if laeuft and wer is Security and wer in _gegner:
		wer.erledigt = true
		_besiegt[wer.get_instance_id()] = true
		_pruefe_welle()


## Wer aus der Welt gefallen oder verschwunden ist, hält niemanden auf.
func _pruefe_welle() -> void:
	if _gegner.is_empty() or verbleibend() > 0:
		return
	_gegner.clear()
	if welle >= 3:
		_gewinne()
	else:
		_naechste = Werte.zahl("zonen", "pruegelei.welle_pause")


## Dasselbe fürs Duo: Aus der Welt gefallen, kommt es zurück. Ist es ganz weg, geht es ohne die beiden weiter.
func _pruefe_duo() -> void:
	if not _duo_da or _wartet_auf_messer:
		return
	if is_instance_valid(huckepack) and not huckepack.is_queued_for_deletion():
		if huckepack.global_position.y < -5.0:
			huckepack.velocity = Vector3.ZERO
			huckepack.stehe()
			huckepack.global_position = _zone.ausgang + Vector3(0, 0.05, -2.0)
		return
	if Spiel.stand.dauerhaft.messer:
		_gewinne()
	else:
		_messer()


func _kaempft_noch(s: Variant) -> bool:
	return is_instance_valid(s) and not s.is_queued_for_deletion() and not s.liegt and not _besiegt.has(s.get_instance_id()) and s.global_position.y > -5.0


## So viele der laufenden Welle stehen noch
func verbleibend() -> int:
	return _gegner.filter(_kaempft_noch).size()


## Der nächste Gegner, den Fistus noch umhauen muss, null in den Pausen
func naechster_gegner() -> Kaempfer:
	if is_instance_valid(huckepack) and not huckepack.liegt:
		return huckepack
	var bester: Kaempfer = null
	for s: Variant in _gegner:
		if _kaempft_noch(s) and (bester == null or s.abstand(Spiel.fistus) < bester.abstand(Spiel.fistus)):
			bester = s
	return bester


## Ein Satz für die Anzeige: wer noch steht, oder was gleich kommt
func aufgabe() -> String:
	if not _tobt:
		return Texte.text("aufgabe.pruegelei")
	if variante == "duo":
		return Texte.text("aufgabe.pruegelei_duo")
	var noch := verbleibend()
	if noch == 0:
		return Texte.text("aufgabe.pruegelei_pause") % mini(welle + 1, 3)
	return Texte.text("aufgabe.pruegelei_einer" if noch == 1 else "aufgabe.pruegelei_welle") % ([welle] if noch == 1 else [welle, noch])


## Szene erst starten, wenn der laufende Treffer verrechnet ist
func _messer() -> void:
	if not Spiel.stand.dauerhaft.messer and not _wartet_auf_messer:
		_wartet_auf_messer = true
		_spiele_messer.call_deferred()


func _spiele_messer() -> void:
	while Spiel.szene != null:
		await get_tree().process_frame
	if laeuft and Spiel.laeuft():
		await Messerszene.new().starte(_zone)


func nach_messer() -> void:
	_wartet_auf_messer = false
	Ton.musik("techno_schlaegerei")
	if variante == "security" and laeuft:
		_beginne_welle()


func _gewinne() -> void:
	if not laeuft:
		return
	laeuft = false
	_gegner.clear()
	var froh := _gaeste.filter(func(g: Variant) -> bool: return is_instance_valid(g) and g.kann_einstecken())
	froh.sort_custom(func(a: Pruegelgast, b: Pruegelgast) -> bool: return a.abstand(Spiel.fistus) < b.abstand(Spiel.fistus))
	for g: Variant in _gaeste:
		if not is_instance_valid(g):
			continue
		if froh.find(g) in range(GRATULANTEN):
			g.gratuliere(Werte.zahl("zonen", "pruegelei.gratulieren"))
		else:
			g.lass_gut_sein()
	if is_instance_valid(bierregen):
		bierregen.an = false
	_zone.menge.ende_raufen()
	_zone.menge.weiche([FLAECHE])
	Ton.musik("techno")
	Ton.spiele("menge_jubel", null, "stimmen", "Stimmen")
	gewonnen.emit()


## Wer gerade keinen hat, bekommt den Nächsten, der auch allein dasteht. Ab und zu fällt einer um.
func _haut_sich(delta: float) -> void:
	_faellt -= delta
	var steht := _gaeste.filter(func(g: Variant) -> bool: return is_instance_valid(g) and g.kann_einstecken())
	if _faellt <= 0.0 and not steht.is_empty():
		_faellt = Werte.spanne("zonen", "pruegelei.umfallen")
		var g: Pruegelgast = steht[Spiel.zufall.randi() % steht.size()]
		g.figur.spiele("umfallen_%d" % Spiel.zufall.randi_range(1, 3))
		g.betaeubt_zeit = Werte.zahl("zonen", "pruegelei.liegen")
	var allein := steht.filter(func(g: Pruegelgast) -> bool: return g.gegenueber == null)
	while allein.size() > 1:
		var a: Pruegelgast = allein.pop_back()
		allein.sort_custom(func(b: Pruegelgast, c: Pruegelgast) -> bool: return a.abstand(b) > a.abstand(c))
		var b: Pruegelgast = allein.pop_back()
		a.gegenueber = b
		b.gegenueber = a
