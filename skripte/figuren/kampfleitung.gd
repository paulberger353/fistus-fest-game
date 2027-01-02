class_name Kampfleitung
extends RefCounted
## Verteilt, wer Fistus angreifen darf. Bosse zählen nicht mit.

var _angreifer: Array[Kaempfer] = []
var _ansagen: Array[Kaempfer] = []
var _takt := 0.0
## Sekunden seit dem letzten Treffer von oder gegen Fistus
var ruhe := 999.0
## Wer gerade allein gegen Fistus steht, ohne ein Boss zu sein. null heißt: Der Platz ist frei.
var buehne: Node
## Sekunden, seit der letzte Einzelkampf vorbei ist
var _buehne_frei := 999.0
## Stand dort zuletzt jemand, der für Größeres Platz macht?
var _war_raecher := false


func schritt(delta: float) -> void:
	_takt = maxf(_takt - delta, 0.0)
	ruhe += delta
	if buehne != null and not is_instance_valid(buehne):
		buehne = null
		_buehne_frei = 0.0
	if buehne == null:
		_buehne_frei += delta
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


## Nie zwei Einzelkämpfe zugleich: Zwischenkämpfe und alles Ähnliche fragen hier, bevor sie sich Fistus in den Weg stellen.
func nimm_buehne(wer: Node) -> bool:
	if buehne == wer and wer != null:
		return true
	if buehne != null and is_instance_valid(buehne) or _buehne_frei < Werte.zahl("kampf", "gegner.buehne_abstand"):
		return false
	buehne = wer
	_war_raecher = wer is Raecher
	return true


func gib_buehne(wer: Node) -> void:
	if buehne == wer:
		buehne = null
		_buehne_frei = 0.0


## Boss, Prügelei oder Szene gehen vor. Der Abstand zählt ab jetzt neu.
func raeume_buehne() -> void:
	var wer := buehne
	buehne = null
	_buehne_frei = 0.0
	if is_instance_valid(wer) and wer is Raecher:
		wer.zieh_ab()


## Ist seit dem letzten Einzelkampf genug Zeit vergangen?
func buehne_ruht() -> bool:
	return buehne == null and _buehne_frei >= Werte.zahl("kampf", "gegner.buehne_abstand")


## Ein Rächer hält die große Prügelei nicht auf, auch nicht durch die Pause nach ihm
func frei_fuer_grosses() -> bool:
	return buehne_ruht() or _war_raecher and (buehne == null or buehne is Raecher)


func angreifer() -> int:
	return _angreifer.size()


## Kampf heißt: Ein Gegner greift an, oder in den letzten 5 Sekunden gab es einen Treffer
func laeuft() -> bool:
	return not _angreifer.is_empty() or ruhe < Werte.zahl("kampf", "gegner.kampf_nachlauf")
