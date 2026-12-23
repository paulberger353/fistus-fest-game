class_name Pruefung
extends CanvasLayer
## Türprüfung: Fragen mit drei Antworten, eine Uhr und die Wasserwaage. Zwei Fehler heißen erwischt.

signal fertig(bestanden: bool)

const ANTWORTEN := ["antwort_1", "antwort_2", "antwort_3"]

var waage := Gleichgewicht.new()
var fehler := 0
var fragen: Array[int] = []
## Anzeigeplatz der richtigen Antwort, 0 bis 2, für den Testspieler
var richtig := 0
## Zeit bis zur ersten Frage, so lange redet die Krawatte
var vorlauf := 1.0
## Hat jemand gepetzt, kommt eine Frage dazu
var zusatz := 0

var _nummer := -1
var _zeit := 0.0
var _beantwortet := false
var _vorbei := false
var _nachspiel := 0.0
var _bestanden := false
var _feld: Control
var _frage: Label
var _antworten: Array[Label] = []
var _uhr: ColorRect
var _blase: ColorRect


func _init() -> void:
	layer = 6


func _ready() -> void:
	while fragen.size() < int(Werte.zahl("zonen", "pruefung.fragen")) + zusatz:
		var n := Spiel.zufall.randi_range(1, 5)
		if not n in fragen:
			fragen.append(n)
	_feld = Control.new()
	_feld.set_anchors_preset(Control.PRESET_FULL_RECT)
	_feld.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_feld)
	_frage = Flaechen.text("", 40)
	Flaechen.setze(_frage, Flaechen.Anker.MITTE, 460, 560, 1000, 60)
	_feld.add_child(_frage)
	for i in 3:
		var l := Flaechen.text("", 32)
		Flaechen.setze(l, Flaechen.Anker.MITTE, 560, 630 + i * 48, 800, 44)
		_feld.add_child(l)
		_antworten.append(l)
	_uhr = ColorRect.new()
	_uhr.color = Flaechen.GELB
	Flaechen.setze(_uhr, Flaechen.Anker.MITTE, 660, 780, 600, 10)
	_feld.add_child(_uhr)
	var rohr := ColorRect.new()
	rohr.color = Color("#2d3a20")
	Flaechen.setze(rohr, Flaechen.Anker.UNTEN_MITTE, 760, 806, 400, 34)
	_feld.add_child(rohr)
	var mitte := ColorRect.new()
	mitte.color = Color("#f7efe2")
	mitte.position = Vector2(168, 0)
	mitte.size = Vector2(64, 34)
	rohr.add_child(mitte)
	_blase = ColorRect.new()
	_blase.color = Color("#9be23c")
	_blase.size = Vector2(36, 26)
	_blase.position = Vector2(182, 4)
	rohr.add_child(_blase)
	_frage.visible = false
	_uhr.visible = false


func _physics_process(delta: float) -> void:
	if Spiel.szene != null:
		return
	if _nachspiel > 0.0:
		_nachspiel -= delta
		if _nachspiel <= 0.0:
			fertig.emit(_bestanden)
			queue_free()
		return
	if waage.schritt(delta, Spiel.koerper.pegel):
		Ton.spiele("koerper_faellt")
		zaehle_fehler()
	Spiel.fistus.kippen_extra = waage.neigung
	_blase.position.x = 182.0 - waage.neigung / Werte.zahl("zonen", "pruefung.kippt") * 180.0
	if _vorbei:
		return
	_zeit += delta
	if _nummer < 0:
		if _zeit >= vorlauf:
			_stelle(0)
		return
	var frist := Werte.zahl("zonen", "pruefung.frage")
	_uhr.size.x = 600.0 * maxf(1.0 - _zeit / frist, 0.0)
	if not _beantwortet:
		for i in 3:
			if Input.is_action_just_pressed(ANTWORTEN[i]):
				antworte(i)
				break
		if not _beantwortet and not _vorbei and _zeit >= frist:
			_beantwortet = true
			_leere()
			zaehle_fehler()
	if not _vorbei and _beantwortet and _zeit >= Werte.zahl("zonen", "pruefung.mustern"):
		if _nummer + 1 < fragen.size():
			_stelle(_nummer + 1)
		else:
			_beende(true)


func _stelle(nummer: int) -> void:
	_nummer = nummer
	_zeit = 0.0
	_beantwortet = false
	var f := fragen[nummer]
	var wer: Node3D = Spiel.zone.sprecher.get("Jannik" if nummer % 2 == 0 else "Kai")
	Ereignisse.sprechblase.emit(wer, Texte.text("tuer.frage_%d" % f), 4.0)
	_frage.text = Texte.text("tuer.frage_%d" % f)
	_frage.visible = true
	_uhr.visible = true
	var texte := Texte.alle("tuer.antwort_%d" % f)
	var reihe := [0, 1, 2]
	for i in range(2, 0, -1):
		var j := Spiel.zufall.randi_range(0, i)
		var k: int = reihe[i]
		reihe[i] = reihe[j]
		reihe[j] = k
	richtig = reihe.find(0)
	for i in 3:
		_antworten[i].text = "%s  %s" % [Texte.tastenname_fuer(ANTWORTEN[i]), texte[reihe[i]]]
		_antworten[i].set_meta("satz", texte[reihe[i]])


func _leere() -> void:
	_frage.visible = false
	for l in _antworten:
		l.text = ""


func antworte(i: int) -> void:
	if _beantwortet or _vorbei or _nummer < 0:
		return
	_beantwortet = true
	Spiel.fistus.sagt(_antworten[i].get_meta("satz"))
	_leere()
	if i != richtig:
		zaehle_fehler()


## Falsche oder keine Antwort, Umkippen, Rülpser, nasse Hose, Beleidigen
func zaehle_fehler() -> void:
	if _vorbei:
		return
	fehler += 1
	if fehler >= int(Werte.zahl("zonen", "pruefung.fehler")):
		_beende(false)
	else:
		Ereignisse.sprechblase.emit(Spiel.zone.sprecher.get("Jannik"), Texte.zufall("tuersteher.warnung"), 0.0)


func wartet_auf_antwort() -> bool:
	return _nummer >= 0 and not _beantwortet and not _vorbei


func _beende(bestanden: bool) -> void:
	_vorbei = true
	_bestanden = bestanden
	_nachspiel = 0.8
	_feld.visible = false


func _exit_tree() -> void:
	if Spiel.fistus:
		Spiel.fistus.kippen_extra = 0.0
