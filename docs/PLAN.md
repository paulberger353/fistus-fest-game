# Plan

| Nr. | Ergebnis | Anforderungen (L-…) | Status |
|---|---|---|---|
| 0 | Grundgerüst mit Probeszene, Tests und Windows-Build, Version 0.0.1 | – | fertig |
| 1 | Alle vier Zonen von Anfang bis Ende spielbar, Platzhalter-Grafik | ALLG 1, 4 · START 2, 3 · ZONE 1–6, 8–11 · GEGN 4 · KLAU 1–6 · WERT 1–7 · KAMPF 1, 2, 4–9, 12–14 · SUBST 1 · DARST 4 · MENU 5, 7 · TECH 6 | gebaut |
| 2 | Grafikprobe: Fistus, ein Gast, ein Stück Club neben den Vorlagen. **Danach Freigabe der Grafik** | GRAFIK 1–3 | in Arbeit: Fistus, Albrecht, Gäste, Menge und alle Räume sind gebaut, es fehlen die Titelszene nach Bild 1, der Menüpunkt „Grafikprobe" und die Belege |
| 3 | Klauen, Gäste, Schandtaten und Punkte vollständig | STORY 4 · CLUB 9 · GAST 1, 7, 8 · GEGN 1, 5 · KLAU 7 · ASO 1, 2, 4, 5, 7–10, 13 · PUNKT 3 · KAMPF 10, 11 · HUMOR 2, 5, 6 | gebaut |
| 4 | Rausch, Wahnsinn, Krawatte, Lallen | KRAW 1–4 · ASO 3 · SUBST 2–9 · WAHN 1–7 · BLACK 5, 6 · KAMPF 3 · DARST 2 | gebaut |
| 5 | Musik, Stimmen, Geräusche | STORY 2, 5 · DARST 3 · MUSIK 1, 2 | gebaut |
| 6 | Zone 1 fertig, Gästebaukasten | DRAUSSEN 1–5, 7–18 · GAST 2 · ASO 6, 11, 12 · BLACK 1 · HUMOR 1 | offen |
| 7 | Zone 2: Räume, Figuren, Eröffnung | STORY 1 · START 1 · CLUB 1, 3–5, 7, 8, 10, 11, 13, 15 · GAST 3, 4, 9 · BLACK 2 · PUNKT 1 · GRAFIK 4–7 | offen |
| 8 | Zone 2: große Prügelei, Messer-Szene, Albrecht | DRAUSSEN 6 · CLUB 6, 12, 14 · BOSS 2–4, 10 · MESSER 1–8 | offen |
| 9 | Zone 3 fertig | BACK 1, 2 · GAST 5, 6 · GEGN 2, 3 · BLACK 3 | offen |
| 10 | Zone 4 fertig: Detlef und der Trip | ZONE 7 · CLUB 2 · BUEHNE 1–4 · BOSS 1, 5–9 · MESSER 9 · BLACK 4 · MENU 6 · GRAFIK 10 · HUMOR 7 | offen |
| 11 | Schlussparty, Schlussgag, Endabrechnung | STORY 3 · ZONE 12 · ENDE 1–5 · PUNKT 2, 4 · DARST 6 · MUSIK 3 | offen |
| 12 | Menüs, Anzeigen, Logo, Stufe Niedrig | ZONE 13 · DARST 1, 5 · MENU 1–4, 8 · GRAFIK 8 · TECH 4 | offen |
| 13 | Feinschliff: Werte, Leistung, Fehler | ALLG 2, 3, 5 · GRAFIK 9 · TECH 1, 3, 5 · HUMOR 3, 4 | offen |
| 14 | Steam-Fassung | TECH 2, 7 | offen |

- Was je Meilenstein gebaut wird, was noch fehlen darf und welche Kapitel dafür zu lesen sind, steht im [Pflichtenheft](PFLICHTENHEFT.md), Kapitel 25, die Abnahme je Anforderung in Kapitel 24.
- Status: offen, in Arbeit (mit Rest in einem Satz), gebaut (wartet auf das Testspiel), abgenommen.
- `python3 quellen/abnahme.py` prüft, ob [Lastenheft](LASTENHEFT.md), Kapitel 24 und diese Tabelle zusammenpassen.

## Commits

- Ein Commit je fertigem, geprüftem Arbeitspaket, mit Tests, Doku und Plan. Eine Version ist ein Commit.
- Nachbesserungen, Testfixes, Tippfehler und Planstand bekommen keinen eigenen Commit. Gepusht wird erst das fertige Paket.
- Höchstens 50 in 24 Stunden, eher deutlich weniger.

## Nächster Schritt

Version 0.2.0 überarbeitet die Grafik im ganzen Spiel und die Bedienung. Teile der Meilensteine 6 bis 12 sind damit optisch vorgezogen, ihr Status bleibt offen, bis auch der Inhalt steht. Version 0.2.1 behebt die Fehler, die bei der Prüfung von 0.2.0 auffielen, und wartet auf das Testspiel.

Als Nächstes kommt Version 0.2.2: Harry und das Programmsymbol, siehe „Entschieden am 24.12.2026". Rückmeldungen aus dem Testspiel kommen danach.

Teile in dieser Reihenfolge, dahinter die Kapitel im Pflichtenheft. Der genaue Umfang steht in Kapitel 25. Fertige Teile bekommen ein Häkchen, der laufende einen Satz zum Rest.

- [ ] 1. Rückmeldungen aus dem Testspiel
- [x] 2. Fistus endgültig: vier Köpfe, Hände, Hemd, Flecken-Shader (21, 23)
- [ ] 3. Gast im Hawaiihemd, Albrecht, `gast` und `chef` mit eigenem Netz für den Kopf (21, 23). Neu gebaut sind alle drei, das eigene Netz für den Kopf fehlt
- [ ] 4. Gegenstände, Möbel und Bühnenteile der Titelszene, Menge aus `menge_1` und `menge_4` (21, 23). Räume und Menge sind fertig, die Titelszene fehlt
- [ ] 5. Titelszene nach Bild 1 mit Licht, Discokugel und Lasern, Messwerte bestehen (21)
- [ ] 6. Menüpunkt „Grafikprobe" mit Anzeige der Bildrate, Programmsymbol (3, 21, 25)
- [ ] 7. Belege, Test zu L-GRAFIK-01, drei ganze Selbstläufe, Abnahme, Testliste (24, 25). Selbstläufe und Version 0.2.0 sind erledigt

## Offene Punkte

Aus der Grafikrunde vom 24.12.2026, Version 0.2.0:

- [ ] Bildrate auf dem Testrechner neu messen, die Grafik ist deutlich dichter. Übersicht des Vorplatzes: 922.000 Primitive, 591 Zeichenaufrufe
- [ ] Gäste, Kai und Detlef sind besser, aber noch nicht 2- bis 3-mal so detailliert

Rückmeldungen aus dem Testspiel vom 23.12.2026, Version 0.1.0:

- [x] Umsehen mit der Maus ging nicht, der Punkt in der Bildmitte schluckte die Bewegung (0.1.1)
- [x] Beim Herunterschauen den eigenen Körper sehen, jede Handlung ist an der Figur sichtbar: schlagen, treten, pinkeln, trinken, greifen (0.1.3)
- [x] Steuerung im Bild: dauerhaft nur Gehen, Umsehen, Rennen und F1, jede andere Taste erst, wenn sie etwas bewirkt, auch am Holztor (0.1.3)
- [x] Größerer Punkt in der Bildmitte, eigener Mauszeiger als Bierflasche im Menü (0.1.3)
- [x] Weiteres Sichtfeld, etwa 0,74-facher Zoom, Figuren gleiten zwischen den Rechenschritten (0.1.3)
- [x] Leichtes Taumeln beim Gehen, nur Optik (0.1.3)
- [x] Vorplatz größer und mit mehr Einzelheiten: Straße, Park, Lieferhof (0.1.3)
- [x] Club heißt „Spitzer's Schuppen", das „'s" hängt lose am Schild, Schild und Gebäude schäbig, Gebäude 2,2-mal so hoch (0.1.3)
- [x] Imbiss „Winge's Würstchen" als verrosteter Kastenwagen, Winge steht darin und grillt (0.1.3)
- [x] Gäste unterscheiden sich in Haaren, Kleidung und Bauchumfang (0.1.3)
- [x] Neue Namen für die Figuren, neue Optik für Spitzer und Greta Grün (0.1.3)
- [x] Extras: Maurice, „'s" abwerfen, Stillstehen, Punktlandung (0.1.3)
- [x] Winge baut „Alleweil!" in seine Sätze ein, Spitzer ist immer sauer (0.1.3)
- [x] Stimmen als natürliches Gebrabbel, genauere Geräusche, Schritte je nach Boden (0.1.3)
- [x] Schon geplante Teile vorziehen: Meilensteine 3, 4 und 5 (0.1.3)
- [x] Bildrate auch bei vielen Figuren: Bewegungen werden nur gerechnet, wo man sie sieht (0.1.3)
- [x] Bildrate auf dem Testrechner, 1920 × 1080, Stufe Mittel, RTX 4060 Laptop: Vorplatz 272 im Schnitt, schwächste 1 % 154, Club etwa 200 bis 300. Luft für mehr Grafik
- [x] Club, Backstage und Bühne mit viel mehr Einzelheiten (0.2.0). Die Grundrisse blieben gleich

Rückmeldungen aus dem Testspiel vom 23.12.2026, Version 0.1.3, gespielt bis in den Club:

- [x] Plötzlich war der Mauszeiger da und Umsehen ging nicht mehr. Der Auslöser ist nicht sicher bekannt, die Maus wird jetzt in jedem Bild geprüft und wieder gefangen (0.1.4)
- [x] Ausweichen, Schlagen, Treten, Pinkeln und Beleidigen stehen dauerhaft in der Steuerung (0.1.4)
- [x] Im Club kam endlos Security: Schon das K. o. des Letzten rief die nächste Gruppe. Jetzt sind 20 s Atempause (0.1.5)
- [x] Unklar, warum Albrecht nicht kämpft. Die Aufgabe oben links zeigt jetzt den Fortschritt bis zu ihm, eine Niederlage setzt die Schandtaten nicht zurück (0.1.5)
- [x] Bong ließ sich kaum nehmen, der Zielpunkt saß am Fuß. Jetzt zählt die ganze Höhe, auch bei Zapfhahn und Shake (0.1.6)
- [x] Stimmen ersetzen durch erzeugte Sprecherstimmen, jede Figur mit eigener: Männer natürlich tief, Spitzer tief, grummelig und rau, Türsteher tief, Frauen höher (0.1.7)
- [x] Keine schrillen Geräusche mehr (0.1.7)
- [x] Neue Figur im Club: Dauerraucher mit Strickmütze in Rot, Gold und Grün, feuerrote, geschwollene Augen (0.1.7)
- [x] Name für den Dauerraucher: Harry, siehe unten
- [x] Extra auf dem Vorplatz: Maria sitzt in einem weißen Auto. Einsteigen, Schwarzbild, Filmsequenz der Fahrt in Ich- und Außensicht mit Radio, Aufwachen am Container. Einmal je Anlauf, ohne Wirkung auf den Spielstand (0.1.7)
- [x] Fahrt mit Maria beliebig oft, je Fahrt +10 Pegel (0.2.0)
- [x] Messer-Szene 2- bis 3-mal so detailreich, ohne Schriftzug und Gesang, nur die Melodie. Das Messer hat Augen und Mund, die sich bewegen (0.1.7)
- [x] Messer-Szene wirkte zu glänzend: jetzt matt und rustikal, altes fleckiges Messer mit Holzgriff, trübes warmes Licht, Filmkorn (0.1.7)
- [x] Fahrt mit Maria: mehr Drogen, schäbiger Wagen, jedes Mittel verändert das Bild auf eigene Art (0.1.7)
- [x] Rote Blase der Krawatte verdeckt die Tasten neben dem Punkt nicht mehr (0.1.7)
- [ ] Neue Stimmen und Geräusche selbst anhören, jede Figur einmal
- [x] Figuren stecken manchmal ineinander. In 0.2.0 stand im Kampf fast immer ein Paar ineinander, bis zu 58 s lang. Gemessen in 15 Fällen über 40 bis 60 s kommt das in 0.2.1 höchstens 0,3 s vor (0.2.1)
- [ ] Backstage, Bühne und Endabrechnung noch einmal selbst durchspielen

Offene Entscheidungen und Prüfungen, 23.12.2026:

- [x] Bierbank steht vor dem Imbiss (0.1.4)
- [ ] Meilenstein 5: Musik und Töne anhören, Refrain mit dem Vorbild vergleichen, Suche bei Musipedia von Hand (Kapitel 20, `quellen/melodien.txt`)
- [x] Wer nach dem Lied gelacht hat, bleibt stehen, siehe unten

Entschieden am 24.12.2026:

- [x] Figuren halten auch im Kampf, in der Prügelei und in der Garderobe Abstand (0.2.1)
- [x] Gerufene Roadies kommen ganz durch die Hintertür herein (0.2.1)
- [x] Laser blenden dicht vor der Kamera aus (0.2.1)
- [x] Die Preistafel hängt vorn an der Theke, nichts verdeckt sie (0.2.1)
- [x] Wer nach dem Lied gelacht hat, bleibt stehen. Kapitel 21 ist angepasst (0.2.1)
- [ ] Der Dauerraucher heißt Harry, bekommt ein Namensschild, ein neues Aussehen, eigene Sätze, eine neue Stimme und nickt im Stehen ein (0.2.2)
- [ ] Programmsymbol nach Kapitel 23 (0.2.2)
- [ ] Die Titelszene nach Bild 1 kommt mit den Steam-Bildern in Meilenstein 14. Der Menüpunkt „Grafikprobe" und die Platzhalterköpfe entfallen. Die Freigabe der Grafik läuft über das Testspiel. Lastenheft, Pflichtenheft und Meilenstein 2 in dieser Datei anpassen (0.2.2)
- [x] Fahrt mit Maria bleibt wie in 0.2.0, die Räume behalten ihre Größe

Hierher gehören fehlende Entscheidungen zum Spielinhalt und Rückmeldungen aus Testspielen, je eine Zeile mit Datum.
