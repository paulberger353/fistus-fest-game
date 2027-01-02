class_name Polonaise
extends Node3D
## Die Schlange auf der Schlussparty (L-ENDE-01): alle Figuren mit Namen aus dem ganzen Spiel und ein paar Gäste.
## Wer einmal am Boden lag, trägt Verband. Zwischen je zwei Lebenden hängt ein Toter mit Partyhütchen.

## Kennung -> Modell, Stimme und Größe gegenüber 1,8 m. Greta, der Bärtige und der Bananenmann feiern woanders.
const NAMEN := {
	"ingo": ["udo", "ingo", 1.0], "kante": ["kante", "kante", 1.139], "strich": ["kai", "strich", 0.889], "malte": ["malte", "malte", 1.02],
	"ralle": ["spitzer", "spitzer", 0.98], "vivi": ["vivi", "vivi", 0.94], "holger": ["holger", "holger", 1.0], "raucher": ["raucher", "raucher", 1.01],
	"konstantin": ["leopold", "mann_hell", 1.01], "winge": ["winge", "winge", 1.0], "bjoern": ["till", "mann_hell", 1.02], "hawaii": ["hawaiigast", "mann_tief", 1.0],
	"maurice": ["maurice", "mann_hell", 1.0], "broesel": ["albrecht", "broesel", 1.17], "garderobier": ["gast_12", "mann_tief", 1.0], "dixi": ["gast_07", "mann_hell", 1.0]}
const GAESTE := ["gast_16", "gast_23", "gast_19", "gast_05", "gast_22", "gast_17", "gast_09", "gast_01", "gast_21", "gast_15"]
const MINDESTENS := 14
const HOECHSTENS := 24
## Namenlose Tote höchstens, mehr passen nicht hinein
const NAMENLOSE := 6
## Runde um die Tanzfläche: halbe Breite und Tiefe, Mitte und Rundung der Ecken
const HALB := Vector2(2.85, 3.0)
const MITTE := Vector3(0, 0, -2.9)
const ECKE := 1.3
## Abstand zweier Glieder. Der Tote hängt näher dran.
const ABSTAND := 0.74
## Meter je Sekunde, ein Schritt je Schlag
const TEMPO := 0.72
## So weit bleibt Fistus Platz, wenn er durch die Schlange läuft
const PLATZ := 0.8

## Je Glied: figur, hülle, tot, kennung, versatz (seitlich ausgewichen)
var glieder: Array[Dictionary] = []

var _weg := Curve3D.new()
var _uhr := 0.0
var _im_takt := false


## Wer mitläuft, der Reihe nach: {kennung, modell, stimme, gross, tot, verband}
static func aufstellung(stand: Spielstand) -> Array[Dictionary]:
	var lebende: Array[Dictionary] = []
	var tote: Array[Dictionary] = []
	for k: String in NAMEN:
		var hin: bool = k in stand.tot
		var wer := {"kennung": k, "modell": NAMEN[k][0], "stimme": NAMEN[k][1], "gross": NAMEN[k][2], "tot": hin, "verband": not hin and k in stand.verletzt}
		(tote if hin else lebende).append(wer)
	var gaeste := GAESTE.duplicate()
	var gast := func(hin: bool) -> Dictionary:
		var m: String = gaeste.pop_front()
		return {"kennung": "", "modell": m, "stimme": Gast.MODELLE[m][1], "gross": float(Gast.MODELLE[m][0]) / 1.8, "tot": hin, "verband": false}
	for i in mini(NAMENLOSE, maxi(int(stand.statistik.get("tot", 0.0)) - tote.size(), 0)):
		tote.append(gast.call(true))
	while tote.size() * 2 + 1 > HOECHSTENS:
		tote.pop_back()
	while not gaeste.is_empty() and (lebende.size() <= tote.size() or lebende.size() + tote.size() < MINDESTENS):
		lebende.append(gast.call(false))
	while lebende.size() + tote.size() > HOECHSTENS and lebende.size() > tote.size() + 1:
		lebende.pop_back()
	# Die Toten gleichmäßig dazwischen, nie zwei nebeneinander und keiner ganz vorn oder hinten
	var reihe: Array[Dictionary] = []
	var gesetzt := 0
	for i in lebende.size():
		reihe.append(lebende[i])
		if i < lebende.size() - 1 and gesetzt < roundi(float(tote.size()) * (i + 1) / (lebende.size() - 1)):
			reihe.append(tote[gesetzt])
			gesetzt += 1
	return reihe


static func neu() -> Polonaise:
	var p := Polonaise.new()
	p.name = "Polonaise"
	return p


func _ready() -> void:
	_baue_weg()
	for wer in aufstellung(Spiel.stand):
		var f := Figur.spielfigur(wer.modell)
		f.scale = Vector3.ONE * float(wer.gross)
		f.set_meta("modell", wer.modell)
		f.grundhaltung = "geschunkelt" if wer.tot else "polonaise"
		add_child(f)
		if wer.tot:
			f.mimik.ruhe = "weg"
			Aussehen.haenge_an_kopf(f, "partyhut")
		elif wer.verband:
			Aussehen.haenge_an_kopf(f, "verband")
		var e := Einstecker.mit_mund(f, wer.stimme, "party.getroffen" if wer.kennung.is_empty() and not wer.tot else "", Einstecker.Art.SCHLAFF if wer.tot else Einstecker.Art.FEIERT)
		e.eile = 2.6
		glieder.append({"figur": f, "huelle": e, "tot": wer.tot, "verband": wer.verband, "kennung": wer.kennung, "versatz": Vector3.ZERO})
	stelle(0.0)
	for g in glieder:
		g.huelle.neuer_platz(g.figur.transform)


func _baue_weg() -> void:
	var ecken := [Vector2(1, -1), Vector2(-1, -1), Vector2(-1, 1), Vector2(1, 1)]
	var griff := ECKE * 0.552
	for i in 4:
		var e: Vector2 = ecken[i]
		var p := Vector3(e.x * HALB.x, 0, e.y * HALB.y)
		# Gegen den Uhrzeigersinn: vor jeder Ecke kommt man auf einer Geraden an, dahinter geht es auf der nächsten weiter
		var an := Vector3(0, 0, e.y) if i % 2 == 0 else Vector3(e.x, 0, 0)
		var ab := Vector3(-e.x, 0, 0) if i % 2 == 0 else Vector3(0, 0, -e.y)
		_weg.add_point(MITTE + p - an * ECKE, Vector3.ZERO, an * griff)
		_weg.add_point(MITTE + p + ab * ECKE, -ab * griff, Vector3.ZERO)
	_weg.add_point(_weg.get_point_position(0))


func laenge() -> float:
	return _weg.get_baked_length()


## Platz des Glieds i nach t Sekunden
func platz(i: int, t: float) -> Transform3D:
	var weit := fposmod(t * TEMPO - i * ABSTAND, laenge())
	var ort := _weg.sample_baked(weit, true)
	var hin := _weg.sample_baked(fposmod(weit + 0.12, laenge()), true) - ort
	return Transform3D(Basis(Vector3.UP, atan2(-hin.x, -hin.z)), ort)


func stelle(delta: float) -> void:
	var fistus := Spiel.fistus.global_position if is_instance_valid(Spiel.fistus) else Vector3.INF
	for i in glieder.size():
		var g := glieder[i]
		var p := platz(i, _uhr)
		# Vor Fistus schlägt die Schlange einen Bogen
		var weg := p.origin - fistus
		weg.y = 0.0
		var aus := Vector3.ZERO
		if weg.length() < PLATZ and absf(fistus.y - p.origin.y) < 1.5:
			aus = (weg.normalized() if weg.length() > 0.05 else p.basis.x) * (PLATZ - weg.length())
		g.versatz = (g.versatz as Vector3).lerp(aus, minf(delta * 6.0, 1.0))
		p.origin += g.versatz
		var f: Figur = g.figur
		var e: Einstecker = g.huelle
		p.basis = p.basis.scaled(f.scale)
		if e.beschaeftigt():
			e.neuer_platz(p)
			continue
		f.transform = p
		f.laufe(0.0)


func _physics_process(delta: float) -> void:
	_uhr += delta
	stelle(delta)
	if not _im_takt:
		_im_takt = true
		for g in glieder:
			(g.figur as Figur).im_takt(_uhr)
