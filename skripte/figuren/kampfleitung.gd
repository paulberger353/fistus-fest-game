class_name Kampfleitung
extends RefCounted
## Verteilt, wer Fistus angreifen darf. Bosse zählen nicht mit.

var _angreifer: Array[Kaempfer] = []
var _ansagen: Array[Kaempfer] = []
var _takt := 0.0
## Sekunden seit dem letzten Treffer von oder gegen Fistus
var ruhe := 999.0


func schritt(delta: float) -> void:
	_takt = maxf(_takt - delta, 0.0)
	ruhe += delta
	_angreifer = _angreifer.filter(_gueltig)
	_ansagen = _ansagen.filter(_gueltig)


func _gueltig(k: Variant) -> bool:
	return is_instance_valid(k) and not k.liegt


## Platz im Kreis der höchstens fünf Angreifer. Wer keinen bekommt, feuert an.
func will_angreifen(wer: Kaempfer) -> bool:
	if wer in _angreifer:
		return true
	if _angreifer.size() >= int(Werte.zahl("kampf", "gegner.gleichzeitig")):
		return false
	_angreifer.append(wer)
	return true


func laesst_ab(wer: Kaempfer) -> void:
	_angreifer.erase(wer)
	_ansagen.erase(wer)


func darf_ansagen(wer: Kaempfer) -> bool:
	return wer in _angreifer and _takt <= 0.0 and _ansagen.size() < int(Werte.zahl("kampf", "gegner.ansagen"))


func ansage_beginnt(wer: Kaempfer) -> void:
	_ansagen.append(wer)
	_takt = Werte.zahl("kampf", "gegner.takt")


func ansage_endet(wer: Kaempfer) -> void:
	_ansagen.erase(wer)


func angreifer() -> int:
	return _angreifer.size()


## Kampf heißt: Ein Gegner greift an, oder in den letzten 5 Sekunden gab es einen Treffer
func laeuft() -> bool:
	return not _angreifer.is_empty() or ruhe < Werte.zahl("kampf", "gegner.kampf_nachlauf")
