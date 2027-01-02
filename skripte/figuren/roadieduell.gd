class_name Roadieduell
extends Node
## „Hau den da": Zwei Roadies hauen sich auf Udos Befehl. Reine Vorführung ohne Schaden und ohne Tote, die Schläge sind
## die aus der großen Prügelei. Am Ende liegt einer und rappelt sich auf, und beide gehen nach Hause.

## Nach so vielen Sekunden haben sie sich spätestens gefunden
const SUCHT := 8.0

var a: Roadie
var b: Roadie
var _rest := 0.0
var _sucht := SUCHT
var _bis_schlag := 0.0
var _dran := 0


## Der nächste andere, der steht und nichts zu tun hat
static func gegner_fuer(r: Roadie) -> Roadie:
	var naechster: Roadie = null
	for k: Kaempfer in r.get_tree().get_nodes_in_group("figuren"):
		if k != r and k is Roadie and k.nimmt_befehle() and r.abstand(k) <= Werte.zahl("zonen", "tarnung.duell_weit") and absf(k.global_position.y - r.global_position.y) < 1.0 and r.freie_bahn(k) and (naechster == null or r.abstand(k) < r.abstand(naechster)):
			naechster = k
	return naechster


static func beginne(einer: Roadie, anderer: Roadie) -> Roadieduell:
	var d := Roadieduell.new()
	d.a = einer
	d.b = anderer
	d._rest = Werte.zahl("zonen", "tarnung.duell")
	for r in [einer, anderer]:
		r.befolge("duell")
		r.duell = d
		r.figur.in_hand(null, "Left")
		r.figur.grundhaltung = "faeuste_hoch"
	Spiel.zone.add_child(d)
	return d


func _physics_process(delta: float) -> void:
	if Spiel.szene != null:
		return
	if not (_kann(a) and _kann(b)):
		_ende()
		return
	if _zu_weit():
		_sucht -= delta
		return
	_rest -= delta
	_bis_schlag -= delta
	if _rest <= 0.0:
		_ende()
	elif _bis_schlag <= 0.0:
		_bis_schlag = randf_range(0.55, 0.95)
		_schlage([a, b][_dran], [b, a][_dran])
		_dran = 1 - _dran


func _zu_weit() -> bool:
	return a.abstand(b) > Pruegelgast.ARMLAENGE and _sucht > 0.0


## Was einer der beiden gerade mit seinen Beinen macht, ruft der Roadie selbst
func treibe(r: Roadie, delta: float) -> void:
	var er := b if r == a else a
	if not is_instance_valid(er):
		return
	if _zu_weit():
		r.laufe_zu(er.global_position, 2.5)
	else:
		r.stehe()
		r.schaue_zu(er.global_position, delta)


func _kann(r: Roadie) -> bool:
	return is_instance_valid(r) and not (r.liegt or r.gepackt) and r.duell == self and r.befehl == "duell"


func _schlage(wer: Roadie, wen: Roadie) -> void:
	wer.figur.spiele(Pruegelgast.SCHLAEGE[randi() % Pruegelgast.SCHLAEGE.size()], 0.7)
	get_tree().create_timer(0.2, false).timeout.connect(func() -> void:
		if is_instance_valid(wen) and not (wen.liegt or wen.gepackt):
			Ton.spiele("schlag_leicht", wen.global_position)
			Ton.stimme(wen, "schmerz")
			wen.figur.spiele(Pruegelgast.STECKT_EIN[randi() % Pruegelgast.STECKT_EIN.size()], 0.5))


## Der eine geht mit brummendem Schädel, der andere liegt erst noch ein wenig
func _ende() -> void:
	queue_free()
	var beide := _kann(a) and _kann(b)
	for r: Variant in [a, b]:
		if not is_instance_valid(r) or r.duell != self:
			continue
		r.duell = null
		r.figur.grundhaltung = "arme_verschraenkt"
		if r.gepackt:
			# Den hat jetzt Fistus. Kommt er wieder los, macht er erst einmal Pause
			r.vergiss_befehl()
			r.kehre_zurueck()
		elif not r.liegt:
			r.geh_hinaus()
			r.figur.gangart = "torkeln"
	if beide:
		b.besiegt = true
		b.kippe_um(3.0)
		Ton.spiele("koerper_faellt", b.global_position)
