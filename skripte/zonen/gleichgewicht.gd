class_name Gleichgewicht
extends RefCounted
## Die Wasserwaage der Türprüfung als reine Rechnung. Alle Winkel in Grad.

var neigung := 0.0
var _schwung := 0.0
var _wechsel := 0.0


## Gibt true zurück, wenn er umkippt. Danach steht er wieder gerade.
func schritt(delta: float, pegel: float) -> bool:
	_wechsel -= delta
	if _wechsel <= 0.0:
		_wechsel = Werte.spanne("zonen", "pruefung.wechsel")
		_schwung = staerke(pegel) * (1.0 if Spiel.zufall.randf() < 0.5 else -1.0)
	neigung += (_schwung + neigung * Werte.zahl("zonen", "pruefung.verstaerkung")) * delta
	if absf(neigung) >= Werte.zahl("zonen", "pruefung.kippt"):
		neigung = 0.0
		_wechsel = 0.0
		return true
	return false


func ziehe(grad: float) -> void:
	neigung += grad


static func staerke(pegel: float) -> float:
	var halb := Werte.zahl("zonen", "pruefung.schwung_halb")
	if pegel <= 50.0:
		return lerpf(Werte.zahl("zonen", "pruefung.schwung_nuechtern"), halb, pegel / 50.0)
	return lerpf(halb, Werte.zahl("zonen", "pruefung.schwung_voll"), minf((pegel - 50.0) / 50.0, 1.0))
