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
var _gegner: Array[Security] = []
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
	zone.menge.weiche([Rect2(-14, -11.4, 5, 1.6), Rect2(-8.6, -11.4, 16, 1.4), Rect2(9, -5, 5, 2), Rect2(-6, 9, 14, 2.4), Rect2(8.4, 0.4, 5.6, 4.4)])
	for i in int(Werte.zahl("zonen", "pruegelei.gaeste")):
		var g := Gast.neu("meckerer")
		g.gesteuert = true
		g.steht_fest = true
		g.position = Vector3(-5.2 + (i % 5) * 2.6 + (i % 2) * 0.4, 0, -7.4 + (i / 5) * 2.7)
		zone.add_child(g)
		_gaeste.append(g)
	for i in _gaeste.size():
		_paar[_gaeste[i]] = _gaeste[(i ^ 1) % _gaeste.size()]


func _physics_process(delta: float) -> void:
	if not laeuft:
		return
	Spiel.kampf.ruhe = 0.0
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
		_zone.sprecher["Kante"] = huckepack
		_zone.sprecher["Strich"] = huckepack.strich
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
	for i in int(Werte.zahl("zonen", "pruegelei.welle_%d" % welle)):
		var s := Security.neu(welle == 3)
		s.welle = true
		s.position = _zone.ausgang + Vector3((i % 2) * 1.2 - 0.6, 0, -1.6 + (i / 2) * 1.2)
		_zone.add_child(s)
		s.werde_wuetend()
		_gegner.append(s)
	if not Ereignisse.liegt.is_connected(_bei_liegt):
		Ereignisse.liegt.connect(_bei_liegt)


func _bei_liegt(_wer: Kaempfer, _tot: bool, _durch: bool) -> void:
	if not laeuft or _gegner.is_empty() or not _gegner.all(func(s: Security) -> bool: return s.liegt):
		return
	# Wer einmal lag, steht während der Prügelei nicht wieder auf
	for s in _gegner:
		s.bleibt_liegen = true
	_gegner.clear()
	if welle >= 3:
		_gewinne()
	else:
		_naechste = Werte.zahl("zonen", "pruegelei.welle_pause")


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
