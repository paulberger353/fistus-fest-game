# Plan

| Nr. | Ergebnis | Anforderungen (L-…) | Status |
|---|---|---|---|
| 0 | Grundgerüst mit Probeszene, Tests und Windows-Build, Version 0.0.1 | – | fertig |
| 1 | Alle vier Zonen von Anfang bis Ende spielbar, Platzhalter-Grafik | ALLG 1, 4 · START 2, 3 · ZONE 1–6, 8–11 · GEGN 4 · KLAU 1–6 · WERT 1–7 · KAMPF 1, 2, 4–9, 12–14 · SUBST 1 · DARST 4 · MENU 5, 7 · TECH 6 | gebaut |
| 2 | Grafikprobe: Fistus, ein Gast, ein Stück Club neben den Vorlagen. **Danach Freigabe der Grafik** | GRAFIK 1–3 | offen |
| 3 | Klauen, Gäste, Schandtaten und Punkte vollständig | STORY 4 · CLUB 9 · GAST 1, 7, 8 · GEGN 1, 5 · KLAU 7 · ASO 1, 2, 4, 5, 7–10, 13 · PUNKT 3 · KAMPF 10, 11 · HUMOR 2, 5, 6 | offen |
| 4 | Rausch, Wahnsinn, Krawatte, Lallen | KRAW 1–4 · ASO 3 · SUBST 2–9 · WAHN 1–7 · BLACK 5, 6 · KAMPF 3 · DARST 2 | offen |
| 5 | Musik, Stimmen, Geräusche | STORY 2, 5 · DARST 3 · MUSIK 1, 2 | offen |
| 6 | Zone 1 fertig, Gästebaukasten | DRAUSSEN 1–5, 7–18 · GAST 2 · ASO 6, 11, 12 · BLACK 1 · HUMOR 1 | offen |
| 7 | Zone 2: Räume, Figuren, Eröffnung | STORY 1 · START 1 · CLUB 1, 3–5, 7, 8, 10, 11, 13, 15 · GAST 3, 4, 9 · BLACK 2 · PUNKT 1 · GRAFIK 4–7 | offen |
| 8 | Zone 2: große Prügelei, Messer-Szene, Brösel | DRAUSSEN 6 · CLUB 6, 12, 14 · BOSS 2–4, 10 · MESSER 1–8 | offen |
| 9 | Zone 3 fertig | BACK 1, 2 · GAST 5, 6 · GEGN 2, 3 · BLACK 3 | offen |
| 10 | Zone 4 fertig: Ingo und der Trip | ZONE 7 · CLUB 2 · BUEHNE 1–4 · BOSS 1, 5–9 · MESSER 9 · BLACK 4 · MENU 6 · GRAFIK 10 · HUMOR 7 | offen |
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

Meilenstein 1 ist gebaut, Version 0.1.2 enthält die ersten Rückmeldungen und wartet auf das nächste Testspiel. Danach kommt Meilenstein 2, die Grafikprobe. Rückmeldungen unter „Offene Punkte" kommen zuerst.

Teile in dieser Reihenfolge, dahinter die Kapitel im Pflichtenheft. Der genaue Umfang steht in Kapitel 25. Fertige Teile bekommen ein Häkchen, der laufende einen Satz zum Rest.

- [ ] 1. Rückmeldungen aus dem Testspiel
- [ ] 2. Fistus endgültig: vier Köpfe, Hände, Hemd, Flecken-Shader (21, 23)
- [ ] 3. Gast im Hawaiihemd, Brösel, `gast` und `chef` mit eigenem Netz für den Kopf (21, 23)
- [ ] 4. Gegenstände, Möbel und Bühnenteile der Titelszene, Menge aus `menge_1` und `menge_4` (21, 23)
- [ ] 5. Titelszene nach Bild 1 mit Licht, Discokugel und Lasern, Messwerte bestehen (21)
- [ ] 6. Menüpunkt „Grafikprobe" mit Anzeige der Bildrate, Programmsymbol (3, 21, 25)
- [ ] 7. Belege, Test zu L-GRAFIK-01, drei ganze Selbstläufe, Abnahme, Testliste, Version 0.2.0 (24, 25)

## Offene Punkte

Rückmeldungen aus dem Testspiel vom 23.12.2026, Version 0.1.0:

- [x] Umsehen mit der Maus ging nicht, der Punkt in der Bildmitte schluckte die Bewegung (0.1.1)
- [x] Beim Herunterschauen den eigenen Körper sehen, jede Handlung ist an der Figur sichtbar: schlagen, treten, pinkeln, trinken, greifen (0.1.2)
- [x] Steuerung im Bild: dauerhaft nur Gehen, Umsehen, Rennen und F1, jede andere Taste erst, wenn sie etwas bewirkt, auch am Holztor (0.1.2)
- [x] Größerer Punkt in der Bildmitte, eigener Mauszeiger als Bierflasche im Menü (0.1.2)
- [x] Weiteres Sichtfeld, etwa 0,74-facher Zoom, Figuren gleiten zwischen den Rechenschritten (0.1.2)
- [x] Leichtes Taumeln beim Gehen, nur Optik (0.1.2)
- [x] Vorplatz größer und mit mehr Einzelheiten: Straße, Park, Lieferhof (0.1.2)
- [ ] Club, Backstage und Bühne größer und mit mehr Einzelheiten, soweit nicht in den Meilensteinen 7 bis 10 geplant

Hierher gehören fehlende Entscheidungen zum Spielinhalt und Rückmeldungen aus Testspielen, je eine Zeile mit Datum.
