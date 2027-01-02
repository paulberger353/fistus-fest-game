class_name Freischaltung
## Welche Angriffe Fistus wann lernt. Das Messer kommt aus seiner Szene, nicht von hier.

const REIHE := ["flasche", "kopfnuss", "packen", "raserei"]
const TASTE := {"flasche": "schlagen", "kopfnuss": "kopfnuss", "packen": "packen", "raserei": "raserei"}


## Der nächste Angriff, dessen Bedingungen erfüllt sind, oder „"
static func naechster(stand: Spielstand, zone: int, stufe: int) -> String:
	for name_: String in REIHE:
		if not name_ in stand.dauerhaft.angriffe and erfuellt(name_, stand, zone, stufe):
			return name_
	return ""


static func erfuellt(name_: String, stand: Spielstand, zone: int, stufe: int) -> bool:
	match name_:
		"flasche":
			return stand.dauerhaft.pflichtbier and stand.dauerhaft.arten.size() >= int(Werte.zahl("kampf", "freischalten.arten"))
		"kopfnuss":
			return zone >= 2 and stufe >= 2
		"packen":
			return zone >= 3 and stufe >= 3
		"raserei":
			return zone >= 3 and stufe >= 3 and "packen" in stand.dauerhaft.angriffe
	return false
