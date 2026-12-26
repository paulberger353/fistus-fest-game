class_name Pruegelei
extends Node
## Die große Prügelei: 20 Gäste, dazu das Duo huckepack oder drei Wellen Security.

signal gewonnen

const FLAECHE := Rect2(-6, -8, 12, 10)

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
var _gaeste: Array[Gast] = []
var _paar := {}
var _still := 0.0
var _faellt := 5.0
var _naechste := -1.0
var _wartet_auf_messer := false
var _zone: Zone


func beginne(zone: Zone) -> void:
	_zone = zone
	laeuft = true
	variante = "duo" if not Spiel.stand.merker.tuersteher_besiegt else "security"
	_still = Werte.zahl("zonen", "pruegelei.stille")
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
	var modelle := _verschiedene(int(Werte.zahl("zonen", "pruegelei.gaeste")))
	for i in modelle.size():
		var g := Gast.neu("meckerer")
		g.nimm_modell(modelle[i])
		g.ton_farbe = Gast._ziehe_farbe(modelle[i])
		g.groesse *= Spiel.zufall.randf_range(0.96, 1.05)
		g.gesteuert = true
		g.steht_fest = true
		g.position = Vector3(-5.2 + (i % 5) * 2.6 + (i % 2) * 0.4, 0, -7.4 + (i / 5) * 2.7)
		zone.add_child(g)
		_gaeste.append(g)
	for i in _gaeste.size():
		_paar[_gaeste[i]] = _gaeste[(i ^ 1) % _gaeste.size()]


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
	if _still > 0.0:
		_still -= delta
		if _still <= 0.0:
			_marsch()
		return
	_haut_sich(delta)
	if variante != "security" or _naechste < 0.0:
		return
	_naechste -= delta
	if _naechste <= 0.0:
		_naechste = -1.0
		_beginne_welle()


func _marsch() -> void:
	Ton.musik("techno_schlaegerei")
	Ton.spiele("menge_pruegelei", null, "stimmen", "Stimmen")
	_zone.krawatte.sage(Texte.text("krawatte.pruegelei"), 2)
	if variante == "duo":
		huckepack = Huckepack.new()
		huckepack.position = _zone.ausgang + Vector3(0, 0, -2.0)
		_zone.add_child(huckepack)
		_duo_da = true
		_zone.sprecher["Jannik"] = huckepack
		_zone.sprecher["Kai"] = huckepack.strich
		huckepack.haelfte.connect(_messer)
		huckepack.besiegt.connect(_gewinne)
		huckepack.sagt(Texte.text("huckepack.einmarsch"))
		Ton.spiele("wand_kracht", huckepack.global_position)
		huckepack.beginne_kampf()
		_zone.krawatte.hinweis("huckepack")
	else:
		welle = 0
		_beginne_welle()
		_gegner[0].sagt(Texte.text("security.einmarsch"))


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
		s.position = _zone.ausgang + Vector3((i % 2) * 1.2 - 0.6, 0, -1.6 + (i / 2) * 1.2)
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
	if _still > 0.0:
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
	for g in _gaeste:
		if is_instance_valid(g) and not g.liegt:
			g.gesteuert = false
			g.steht_fest = false
			g.tut = Gast.Tut.GEHT if _gaeste.find(g) % 3 > 0 else Gast.Tut.ALLTAG
	_zone.menge.weiche([FLAECHE])
	Ton.musik("techno")
	Ton.spiele("menge_jubel", null, "stimmen", "Stimmen")
	gewonnen.emit()


## Paare schlagen aufeinander ein, ab und zu fällt einer um. Fistus treffen sie nur aus Versehen.
func _haut_sich(delta: float) -> void:
	_faellt -= delta
	var steht := _gaeste.filter(func(g: Variant) -> bool: return is_instance_valid(g) and not g.liegt and not g.fliegt)
	if _faellt <= 0.0 and not steht.is_empty():
		_faellt = Werte.spanne("zonen", "pruegelei.umfallen")
		var g: Gast = steht[Spiel.zufall.randi() % steht.size()]
		g.figur.spiele("umfallen_%d" % Spiel.zufall.randi_range(1, 3))
		g.betaeubt_zeit = Werte.zahl("zonen", "pruegelei.liegen")
	for g: Gast in steht:
		if g.wuetend or not g.kann_handeln():
			continue
		var p: Variant = _paar.get(g)
		if not is_instance_valid(p) or p.liegt:
			_paar[g] = steht[Spiel.zufall.randi() % steht.size()]
			continue
		if p == g:
			_paar.erase(g)
			continue
		if g.abstand(p) > 1.2:
			g.laufe_zu(p.global_position, 2.5)
			continue
		g.stehe()
		g.schaue_zu(p.global_position, delta)
		if Spiel.zufall.randf() < delta * 0.6:
			g.figur.spiele(["schlag_links", "schlag_rechts", "treffer_kopf", "schwinger"][Spiel.zufall.randi() % 4], 0.8)
			var f := Spiel.fistus
			if f and g.abstand(f) < 1.1 and Spiel.zufall.randf() < 0.3:
				f.nimm_treffer(Treffer.neu(g, "versehen", Werte.zahl("zonen", "pruegelei.gast_schaden")).ziele(f))
			elif randf() < 0.3:
				Ton.spiele("schlag_leicht", g.global_position)
