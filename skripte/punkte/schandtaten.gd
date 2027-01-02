class_name Schandtaten
## Kürzel aller Schandtaten. Punkte stehen in werte/punkte.cfg, Einblendungen in texte/deutsch.txt.

## Kürzel -> Schwerpunkt, leer heißt keiner
const LISTE := {
	"klauen": "langfingerei",
	"klauen_heimlich": "langfingerei",
	"reissen": "langfingerei",
	"reste": "fremdtrinken",
	"schnorren": "schnorren",
	"lied": "rumschreien",
	"beleidigen": "rumpoebeln",
	"anmachen": "schnorren",
	"pinkeln": "wildpinkeln",
	"anpinkeln": "wildpinkeln",
	"hose": "wildpinkeln",
	"klo": "",
	"kotzen": "dauerkotzen",
	"ko": "zuhauen",
	"konter": "zuhauen",
	"tot_flasche": "zuhauen",
	"tot_messer": "messerkunde",
	"rasensprenger": "messerkunde",
	"luftballon": "messerkunde",
	"auslacher": "",
	"ausziehen": "textilraub",
	"zerstoeren": "randale",
	"buffet": "randale",
	"dixi": "randale",
	"torte": "randale",
	"konfetti": "randale",
	"peruecken": "randale",
	"hydrant": "randale",
	"popcorn": "randale",
	"windmaschine": "randale",
	"schaumkanone": "randale",
	"kater": "",
	"thron": "wildpinkeln",
	"kunde_vier": "wildpinkeln",
	"handy": "randale",
	"schlange": "randale",
	"zustecken": "randale",
	"feuer": "brandschutz",
	"bierpong": "fremdtrinken",
	"mischung": "hobbychemie",
	"blackout": "",
	"wunsch": "",
	"boss": "",
	"maurice": "",
	"maurice_liegt": "",
	"ei_schild": "",
	"ei_stille": "",
	"ei_punktlandung": "",
	"hochstapelei": "textilraub",
	"durchsage": "rumschreien",
	"abgang": "",
	"abgang_neu": "",
}

## Zählen nicht als „verschiedene Schandtaten" und ändern keine Kombi
const KEINE_ART := ["konter", "auslacher", "blackout", "wunsch", "boss", "klo", "kater", "maurice", "maurice_liegt", "ei_schild", "ei_stille", "ei_punktlandung", "abgang", "abgang_neu"]


static func ist_art(kuerzel: String) -> bool:
	return LISTE.has(kuerzel) and not kuerzel in KEINE_ART


static func schwerpunkt(kuerzel: String) -> String:
	return LISTE.get(kuerzel, "")
