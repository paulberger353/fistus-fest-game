class_name Zwischenszene
extends Node
## Eine Szene mit schwarzen Balken. Das Spiel steht so lange, Fistus ist unverwundbar.
## Unterklassen schreiben ihren Ablauf in _spiele und ihr Ergebnis in _ergebnis,
## das Ergebnis tritt auch beim Überspringen ein.

signal fertig

const HALTEN := 0.6

var kennung := ""
var zeit := 0.0
var beendet := false
var balken := true
## So hoch ist jeder der beiden, als Anteil am Bild
const BALKEN := 0.12
## Wer beim Beginn noch redet, wird unterbrochen. Im Film steht nur, was die Szene selbst sagen lässt.
var unterbricht := true
## Hier kommen Texte und Bilder der Szene hinein
var flaeche: Control

var _taste_frei := false
var _gehalten := 0.0
var _schwarz: ColorRect
var _kulisse: Filmbild
var _hinweis: Tastentext


func _init() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS


## Hängt die Szene ein, spielt sie und wartet bis zum Ende.
func starte(eltern: Node) -> void:
	eltern.add_child(self)
	Spiel.szene_beginnt(self)
	if unterbricht:
		Ton.schweigt()
	if Spiel.zone and Spiel.zone.anzeige:
		Spiel.zone.anzeige.mach_frei(unterbricht)
	if Spiel.fistus and Spiel.fistus.raserei_zeit > 0.0:
		Spiel.fistus.raserei_zeit = 0.0
		Spiel.koerper.wut = 0.0
		Spiel.fistus.figur.halte_oben("faeuste_hoch")
	_baue_flaeche()
	_spiele()
	if darf_ueberspringen():
		_hinweis = Flaechen.text(Texte.text("szene.ueberspringen"), 26, "blase")
		Flaechen.setze(_hinweis, Flaechen.Anker.UNTEN_RECHTS, 1440, 1000, 440, 50)
		flaeche.add_child(_hinweis)
	if not beendet:
		await fertig
	queue_free()


func _baue_flaeche() -> void:
	var c := CanvasLayer.new()
	c.layer = 8
	add_child(c)
	flaeche = Control.new()
	flaeche.set_anchors_preset(Control.PRESET_FULL_RECT)
	flaeche.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c.add_child(flaeche)
	_schwarz = ColorRect.new()
	_schwarz.set_anchors_preset(Control.PRESET_FULL_RECT)
	_schwarz.color = Color(0, 0, 0, 0)
	flaeche.add_child(_schwarz)
	if balken:
		for oben: bool in [true, false]:
			var r := ColorRect.new()
			r.color = Color.BLACK
			r.anchor_right = 1.0
			r.anchor_top = 0.0 if oben else 1.0 - BALKEN
			r.anchor_bottom = BALKEN if oben else 1.0
			flaeche.add_child(r)


## Stellt eine Kulisse hinter Balken und Text, leer nimmt sie wieder weg
func zeige_bild(art: String) -> void:
	if _kulisse:
		_kulisse.queue_free()
		_kulisse = null
	if not art.is_empty():
		_kulisse = Filmbild.neu(art)
		flaeche.add_child(_kulisse)
		flaeche.move_child(_kulisse, 1)


## 0 zeigt das Spiel, 1 ist ganz schwarz
func schwarz(wert: float) -> void:
	_schwarz.color.a = wert


func darf_ueberspringen() -> bool:
	return Spiel.gesehen(kennung)


func _process(delta: float) -> void:
	if beendet:
		return
	zeit += delta
	if not Input.is_action_pressed("ausweichen"):
		_taste_frei = true
		_gehalten = 0.0
	elif _taste_frei and darf_ueberspringen():
		_gehalten += delta
		if _gehalten >= HALTEN:
			ende()
			return
	_schritt(delta)


func ende() -> void:
	if beendet:
		return
	beendet = true
	_ergebnis()
	Spiel.szene_endet(self)
	fertig.emit()


func _spiele() -> void:
	pass


func _schritt(_delta: float) -> void:
	pass


func _ergebnis() -> void:
	pass


## Für den Testspieler: name und taste, leer heißt abwarten
func naechstes_ziel() -> Dictionary:
	return {}
