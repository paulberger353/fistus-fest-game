class_name Treffer
extends RefCounted
## Ein einzelner Treffer mit allem, was der Getroffene wissen muss.

var taeter: Node3D
## Name des Angriffs wie in den Wertedateien, etwa „leicht" oder „flasche"
var angriff := ""
var schaden := 0.0
## Waagerechte Richtung, in die der Getroffene fliegt
var richtung := Vector3.ZERO
var rueckstoss := 0.0
var taumeln := 0.0
var betaeubt := 0.0
## Der letzte Treffer mit Messer oder zersplitterter Flasche tötet
var toetet := false
## Bosse taumeln nur bei schweren Treffern
var schwer := false
var blut := 0
## Wo es trifft: „kopf", „links" und „rechts" am Kopf, „brust", „bauch". Leer heißt irgendwo.
var ort := ""
## Fistus liegt danach am Boden
var wirft_um := false
## Wuchtschlag nach einem Konter, siehe Konter.wuchte
var wucht := false
## So viele Zähne fliegen, 0 heißt wie üblich
var zaehne := 0


static func neu(taeter_: Node3D, angriff_: String, schaden_: float) -> Treffer:
	var t := Treffer.new()
	t.taeter = taeter_
	t.angriff = angriff_
	t.schaden = schaden_
	return t


## Richtung vom Täter zum Ziel, ohne Höhe
func ziele(auf: Node3D) -> Treffer:
	if taeter:
		var weg := auf.global_position - taeter.global_position
		weg.y = 0
		richtung = weg.normalized() if weg.length() > 0.01 else -taeter.global_basis.z
	return self
