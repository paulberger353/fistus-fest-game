extends Node
## Alle Meldungen des Spiels. Wer etwas wissen will, hört hier zu, keiner ruft den anderen direkt auf.

## Fistus hat etwas angestellt. Die Kürzel stehen in Schandtaten.LISTE. Das Opfer darf null sein.
signal schandtat(art: String, ort: Vector3, opfer: Node)
## Fistus hat etwas zu sich genommen, Name wie in werte/substanzen.cfg
signal konsum(sache: String)
## Ein Treffer hat gesessen
signal treffer(t: Treffer, ziel: Node)
## Eine Figur liegt am Boden
signal liegt(wer: Kaempfer, tot: bool, durch_fistus: bool)
## Fistus hat einem Gegner in den Schwung getreten
signal abgang(art: String, opfer: Node, ort: Vector3)
signal gekontert(wer: Node3D, ort: Vector3)
signal stufe_erreicht(stufe: int)
signal zone_betreten(nummer: int)
signal angriff_gelernt(name_: String)
## Boss-Leiste zeigen und wieder wegnehmen
signal boss_beginnt(boss: Kaempfer)
signal boss_endet(boss: Kaempfer)
signal fistus_verliert
## Etwas ging kaputt. Die Kennung steht danach im Spielstand.
signal zerstoert(kennung: String, ort: Vector3)

## Fund abseits des Wegs: Name aus den Texten, wie viele er in dieser Zone hat und wie viele es gibt
## Eine Schlagwaffe ist in seiner Hand kaputtgegangen
signal waffe_hin(art: String)
signal entdeckt(name_: String, zahl: int, alle: int)

## Anzeigen
signal sprechblase(wer: Node3D, text: String, dauer: float)
signal krawatte(text: String, dauer: float)
## Im Trip reden beide durcheinander: Blondie klein in Rosa, die Krawatte riesig in Rot
signal blondie(text: String, dauer: float)
signal krawatte_schreit(text: String, dauer: float)
signal einblendung(text: String)
signal mittelfeld(oben: String, gross: String, unten: String, dauer: float)
signal tafel(text: String)
signal wucht(bildstopp: float, wackeln: float)
