class_name Sprecher
## Wer mit welcher Sprecherstimme redet. Aufnahmen liegen in ton/sprache/<Stimme>/<Kennzahl des Satzes>.ogg.
## Fehlt zu einem Satz die Aufnahme, brabbelt die Figur wie zuvor, siehe Ton.rede.

const ORDNER := "res://ton/sprache/"
## Was jede Figur hört, die man anquatscht
const ANGEQUATSCHT := ["gast.anmachen", "gast.schnorren_nein", "gast.schnorren_ja", "gast.lied", "gast.lied_kennt", "gast.angepinkelt"]
const GAST := ["gast.anmachen", "gast.schnorren_nein", "gast.schnorren_ja", "gast.lied", "gast.lied_kennt", "gast.angepinkelt",
	"bierpong.einladung", "bierpong.danach", "schlange.raunen", "schlange.schlaegerei", "schlange.meins", "schlange.draengeln", "gast.zugesteckt",
	"gast.paar", "gast.prost", "gast.kotzt_danach", "gast.kotzt_nachbar", "abgang.steckt"]
## Stimme der Figur (Eigenschaft „stimme") -> Sprecherstimme
const FUER := {"fistus": "fistus", "spitzer": "spitzer", "kante": "jannik", "strich": "kai", "broesel": "albrecht", "winge": "winge",
	"ingo": "udo", "riesenkopf": "udo", "runa": "greta", "malte": "bernd", "vivi": "vivi", "holger": "holger", "raucher": "raucher", "kabine": "mann_3",
	"mann_tief": "mann_1", "mann_hell": "mann_4", "frau": "frau_1", "maria": "maria", "paar": "frau_2"}
## Figuren, die sich ihre Stimme sonst mit anderen teilen: Kennung -> Sprecherstimme
const KENNUNG := {"konstantin": "leopold", "bjoern": "till", "hawaii": "mann_1", "maurice": "mann_4", "kopfstand": "mann_4", "garderobier": "mann_3", "dixi": "mann_3", "pongmann": "mann_1"}
## Sprecherstimmen der Gäste je Art: Männer, Frauen
const GAESTE := {"meckerer": [["mann_1", "mann_4"], ["frau_1", "frau_4"]], "schlaeger": [["mann_2"], ["frau_2"]], "aengstlich": [["mann_3"], ["frau_3"]]}
## Welche Abschnitte aus texte/deutsch.txt eine Sprecherstimme eingesprochen hat
const SAETZE := {
	"fistus": ["beleidigung.jeder", "beleidigung.kampf", "beleidigung.outfit", "beleidigung.tanz", "beleidigung.mund", "beleidigung.bier",
		"beleidigung.musik", "beleidigung.koerper", "fistus.schnorren", "fistus.schnorren_absage", "fistus.anmachen", "fistus.lied", "szene.wunsch", "szene.maria_feier", "karaoke.silben",
		"fistus.unschuldig", "fistus.unschuldig_messer", "fistus.unschuldig_feuer", "fistus.unschuldig_pinkeln", "fistus.bier", "fistus.kippe",
		"fistus.entzug", "automat.zahn", "spiegel.1", "spiegel.2", "spiegel.3", "spiegel.4", "fistus.pinkeln", "fistus.kotzen", "fistus.philosoph", "fistus.container", "fistus.konter", "fistus.abgang_dixi", "fistus.abgang_container", "fistus.abgang_imbiss", "fistus.abgang_theke", "fistus.abgang_klo", "fistus.abgang_box", "fistus.abgang_buffet", "fistus.abgang_fritteuse", "fistus.abgang_thron", "fistus.abgang_eiswanne", "fistus.abgang_trommel", "fistus.klauen", "fistus.nichts",
		"fistus.ausziehen", "fistus.essen", "fistus.shake", "fistus.bierpong", "fistus.filmriss", "fistus.anstellen", "fistus.bestanden",
		"fistus.alkoholfrei", "fistus.zwei_euro", "fistus.gully", "fistus.peruecken", "fistus.stulle", "fistus.blondie", "fistus.blondie_getroffen", "fistus.blondie_blutig",
		"tuer.antwort_1", "tuer.antwort_2", "tuer.antwort_3", "tuer.antwort_4", "tuer.antwort_5",
		"niederlage",
		"fistus.hydrant", "fistus.popcorn", "fistus.windmaschine", "fistus.schaumkanone", "fistus.kater", "fistus.kater_alle",
		"waffe.schaum", "waffe.hin", "waffe.huetchen", "waffe.zwerg", "waffe.klappstuhl", "waffe.barhocker", "waffe.loescher", "waffe.fisch", "waffe.pfanne", "waffe.mopp", "waffe.staender", "waffe.gitarre",
		"double.spiegel", "double.richten", "double.peruecke", "double.befehl_1", "double.befehl_2", "double.befehl_3", "double.durchsage_1", "double.durchsage_2", "double.durchsage_3", "double.ertappt", "double.weg"],
	"spitzer": ["ruf.pinkeln.spitzer", "ralle.meckert", "ralle.grantelt", "ralle.erwischt", "ralle.lappen", "ralle.boden"] + ANGEQUATSCHT,
	"jannik": ["ruf.frei.jannik", "tuer.frage_1", "tuer.frage_3", "tuer.frage_5", "tuer.frage_2", "tuer.frage_4", "tuersteher.schandtat", "tuersteher.petzen", "tuersteher.kante", "boss.konter_jannik", "boss.konter_huckepack", "tuersteher.hemd_rein",
		"double.treffen_jannik"],
	"kai": ["ruf.frei.kai", "tuer.frage_1", "tuer.frage_2", "tuer.frage_3", "tuer.frage_4", "tuer.frage_5", "tuersteher.schandtat", "tuersteher.petzen", "tuersteher.laestern", "huckepack.links", "tuersteher.pulli_raus",
		"double.treffen_kai"],
	"albrecht": ["broesel.brav", "broesel.phase_1", "broesel.phase_2", "broesel.shake_weg", "broesel.phase_3", "broesel.boden", "boss.konter_albrecht", "boss.konter_albrecht_wild", "broesel.shake_vorher", "szene.rauswurf",
		"double.treffen_albrecht"],
	"winge": ["winge", "winge.beleidigt", "winge.geschlagen"],
	"maria": ["maria.geschlagen"],
	"udo": ["ruf.dixi.udo", "ruf.tuersteher.udo", "ruf.schlange.udo", "ruf.thomas.udo", "ruf.pinkeln.udo", "ruf.buffet.udo", "ruf.feuer.udo", "ruf.thron.udo", "ingo.eroeffnung", "ingo.durchsage", "ingo.beworfen", "ingo.platte", "boss.konter_udo", "ingo.abgang", "ingo.phase_2", "ingo.boden", "ingo.ansage", "ingo.pose", "ingo.selbst_getroffen",
		"ingo.lichtpult", "ingo.merch_weg", "ingo.merch_nass", "ingo.merch_platt", "ingo.kokain", "ingo.schnaps", "ingo.pilze", "ingo.pult_leer", "ingo.turm", "ingo.trip", "ingo.nebel", "ingo.pyro", "ingo.pult_brennt", "ingo.vorhang_brennt", "ingo.pilze_redet", "ingo.riesenkopf",
		"ingo.jubelband", "ingo.konfetti", "fernglas.udo", "udo.geschlagen",
		"double.udo_antwort_1", "double.udo_antwort_2", "double.udo_antwort_3", "double.treffen_udo"],
	"blondie": [],
	"greta": ["runa.parole", "runa.boden", "runa.kampf", "runa.megafon"] + ANGEQUATSCHT,
	"bernd": ["malte.vortrag", "malte.lastenrad", "malte.kampf", "malte.schlag", "malte.gewalt", "malte.boden"] + ANGEQUATSCHT,
	"till": ["bjoern.redet", "bjoern.getroffen", "bjoern.boden"] + ANGEQUATSCHT,
	"vivi": ["vivi.filmt", "vivi.boden", "vivi.handy"] + ANGEQUATSCHT,
	"leopold": ["konstantin.prahlt", "konstantin.gin", "konstantin.anwalt"] + ANGEQUATSCHT,
	"holger": ["holger.frage", "holger.ruft", "holger.leer", "holger.flucht", "holger.boden",
		"double.holger_flur", "double.holger_garderobe", "double.holger_lager", "double.holger_ertappt", "double.treffen_holger"],
	"security": ["security.meckern", "security.rauswurf", "security.schlagstock", "security.loeschen", "security.abgehaengt", "security.einmarsch"],
	"security_frau": ["security.meckern", "security.rauswurf", "security.schlagstock", "security.loeschen", "security.abgehaengt", "security.einmarsch"],
	"roadie": ["ruf.bierpong.roadie", "ruf.buffet.roadie", "ruf.feuer.roadie", "roadie.trommel", "roadie.pause", "roadie.kampf", "roadie.piept",
		"double.roadie_gruss", "double.roadie_pause", "double.roadie_stulle", "double.roadie_bier", "double.roadie_duell", "double.roadie_ertappt"],
	"raucher": ["harry", "harry.joint_weg", "harry.getroffen"] + ANGEQUATSCHT,
	"mann_1": ["ruf.schlange.mann_1", "ruf.pinkeln.mann_1", "ruf.thron.mann_1", "ruf.bierpong.raecher", "ruf.bierpong.kampf", "ruf.bierpong.quitt", "gast.meckerer", "party.getroffen", "party.beleidigt", "party.angepinkelt", "gast.filmt", "uwe.schlaeft", "uwe.klingel", "busfahrer", "radio.baugrube", "leergut.flucht", "eisbeutel", "sitzt.tonne", "statist.beleidigt", "statist.geschlagen", "statist.geschlagen_schlaf", "trommler.geschlagen"] + GAST,
	"mann_4": ["ruf.thomas.mann_4", "gast.meckerer", "party.getroffen", "party.beleidigt", "party.angepinkelt", "kopfstand.redet", "kopfstand.faellt", "gast.filmt", "musiker", "musiker.hut", "banane.schlaeft", "statist.beleidigt", "statist.geschlagen", "statist.geschlagen_schlaf"] + GAST,
	"frau_1": ["ruf.dixi.frau_1", "ruf.tuersteher.frau_1", "gast.meckerer", "party.getroffen", "party.beleidigt", "party.angepinkelt", "gast.filmt", "fahrer.spiel", "fahrer.schluessel", "sitzt.park", "statist.beleidigt", "statist.geschlagen"] + GAST,
	"frau_4": ["ruf.thomas.frau_4", "gast.meckerer", "gast.filmt"] + GAST,
	"mann_2": ["ruf.tuersteher.mann_2", "ruf.schlange.mann_2", "gast.schlaeger", "party.muede", "gast.feuert_an"] + GAST,
	"frau_2": ["ruf.schlange.frau_2", "gast.schlaeger", "gast.feuert_an", "paar", "paar.geschlagen"] + GAST,
	"mann_3": ["ruf.feuer.mann_3", "ruf.dixi.raecher", "ruf.dixi.kampf", "ruf.dixi.quitt", "garderobier.ruft", "garderobier.dank", "garderobier.wieder", "gast.aengstlich", "dixi.mann", "dixi.liegt", "gast.rueckt_ab"] + GAST,
	"frau_3": ["gast.aengstlich", "gast.rueckt_ab"] + GAST,
}
## Gespräche: Jeder Teil gehört der Stimme seines Sprechers
const GESPRAECHE := ["tuersteher.streit", "tuersteher.ups", "tuersteher.container", "tuersteher.weg", "tuersteher.schandtat", "tuersteher.anstellen",
	"tuersteher.beleidigt", "tuersteher.warnung", "tuersteher.bestanden", "huckepack.einmarsch",
	"trip.1", "trip.2", "trip.3", "trip.4", "trip.5", "trip.6"]
const IM_GESPRAECH := {"Jannik": "jannik", "Kai": "kai", "Blondie": "blondie"}


## Sprecherstimme einer Figur, leer heißt: Sie hat keine und brabbelt
static func fuer(wer: Node) -> String:
	if wer == null:
		return ""
	if wer is Kaempfer:
		if KENNUNG.has(wer.kennung):
			return KENNUNG[wer.kennung]
		if wer is Security or wer is Loescher:
			return "security_frau" if wer.stimme == "frau" else "security"
		if wer is Roadie:
			return "roadie"
	var s := Ton.stimme_von(wer)
	if wer is Gast and s in ["frau", "mann_tief", "mann_hell"]:
		var wahl: Array = GAESTE[wer.art][1 if s == "frau" else 0]
		return wahl[_nummer(wer) % wahl.size()]
	return FUER.get(s, "")


## Gäste mit derselben Sprecherstimme klingen je Modell etwas höher oder tiefer
static func hoehe(wer: Node) -> float:
	if wer is Gast and Ton.stimme_von(wer) in ["frau", "mann_tief", "mann_hell"]:
		return 0.95 + 0.025 * (_nummer(wer) * 2 % 5)
	if wer is Security:
		return Werte.zahl("figuren", "security_stimme." + wer.aussehen) if not wer.aussehen.is_empty() else 1.0
	# Zwölf Roadies teilen sich eine Stimme
	if wer is Roadie:
		return Werte.zahl("figuren", "roadie_stimme." + wer.aussehen)
	if wer is Statist and (wer as Statist).modell.begins_with("gast_"):
		return 0.95 + 0.025 * (int((wer as Statist).modell.trim_prefix("gast_")) * 2 % 5)
	return 1.0


static func _nummer(g: Gast) -> int:
	return int(g.modell.trim_prefix("gast_"))


## Pfad der Aufnahme eines Satzes, ob es sie gibt oder nicht
static func pfad(stimme: String, satz: String) -> String:
	return "%s%s/%s.ogg" % [ORDNER, stimme, satz.md5_text().left(12)]


static func aufnahme(wer: Node, satz: String) -> AudioStream:
	var s := fuer(wer)
	return hole(s, satz) if not s.is_empty() else null


static func hole(stimme: String, satz: String) -> AudioStream:
	var p := pfad(stimme, satz)
	return load(p) if ResourceLoader.exists(p) else null


## Alles, was eingesprochen sein muss: Stimme -> Sätze
static func alle_saetze() -> Dictionary:
	var alle := {}
	for s: String in SAETZE:
		var liste: Array[String] = []
		for ab: String in SAETZE[s]:
			for z: String in Texte.alle(ab):
				for teil in Texte.dialog(z):
					if teil.wer.is_empty() and not teil.text in liste:
						liste.append(teil.text)
		alle[s] = liste
	for ab: String in GESPRAECHE:
		for z: String in Texte.alle(ab):
			for teil in Texte.dialog(z):
				if IM_GESPRAECH.has(teil.wer) and not teil.text in alle[IM_GESPRAECH[teil.wer]]:
					alle[IM_GESPRAECH[teil.wer]].append(teil.text)
	return alle
