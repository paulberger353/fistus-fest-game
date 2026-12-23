# Plan

| Nr. | Ergebnis | Anforderungen (L-…) | Status |
|---|---|---|---|
| 0 | Grundgerüst mit Probeszene, Tests und Windows-Build, Version 0.0.1 | – | fertig |
| 1 | Alle vier Zonen von Anfang bis Ende spielbar, Platzhalter-Grafik | ALLG 1, 4 · START 2, 3 · ZONE 1–6, 8–11 · GEGN 4 · KLAU 1–6 · WERT 1–7 · KAMPF 1, 2, 4–9, 12–14 · SUBST 1 · DARST 4 · MENU 5, 7 · TECH 6 | in Arbeit, Teile 1 und 3 fertig |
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

## Nächster Schritt

Meilenstein 1. Schon da sind dafür Schriften, Logo mit Zonentiteln, 52 Bewegungen (`modelle/bewegung_1` bis `_3`), alle Musikstücke, Geräusche und Stimmen. Die Töne sind gemessen, aber noch nicht angehört.

Teile in dieser Reihenfolge, dahinter die Kapitel im Pflichtenheft (A = Anhang im Lastenheft). Der genaue Umfang jedes Teils steht in Kapitel 25. Fertige Teile bekommen ein Häkchen, der laufende einen Satz zum Rest.

- [x] 1. Schnittstellen: Autoloads, Signale mit Parametern, Kürzel aller Schandtaten, Basisklassen für Gegner, Bosse, Gegenstände, Zonen und Szenen, Felder des Spielstands (2, 6, 18, A.16)
- [ ] 2. Grundlagen: Werte, Texte, Einstellungen, Speichern, Tasten, Audiobusse, Sprechblasen, Selbstlauf als Gerüst, er wächst mit jeder Zone (2, 6, 7, 17 Sprechblasen, 19 Einstellungen und Speichern, 20 Aufbau, 22, A). Rest: Startszene mit Aufruf-Angaben, Selbstlauf
- [x] 3. Fistus (7, 8, 10, 23 Bewegungen)
- [ ] 4. Figuren und Räume (3, 12, 14, 23 Bewegungen und Modelle)
- [ ] 5. Einfache Anzeigen, Boss-Leiste, Texttafel, Krawattenblase (13 Krawatte, 16, 19 Anzeigen, 22 Hinweise)
- [ ] 6. Gäste (10, 11 Klauen, 12)
- [ ] 7. Hand, Nachschub, Substanzen (9 Konsumieren und Wirkung, 11 Hand und Nachschub)
- [ ] 8. Schandtaten und Punkte (8, 11, 18 Schandtaten und Statistik, A.16)
- [ ] 9. Zone 1 (14, 15 Regeln und Türsteher, 17 Türprüfung, A.11, A.18)
- [ ] 10. Zone 2 mit großer Prügelei und Messer-Szene (12 Security und Ralle, 14, 15, 16)
- [ ] 11. Zone 3 (12 Roadies und Holger, 14)
- [ ] 12. Zone 4 (14, 15 Ingo)
- [ ] 13. Übrige Szenen und Ende (16, 18 Endabrechnung, A.5, A.13)
- [ ] 14. Menü, Ladebildschirm, Musik und Geräusche an ihren Stellen (19, 20 Musikstücke und Geräusche)
- [ ] 15. Drei ganze Selbstläufe, Abnahme, Testliste, Version 0.1.0 (24, 25)

Die Teile 6 bis 8 und die vier Zonen hängen kaum voneinander ab und können gleichzeitig entstehen, sobald die Basisklassen stehen.

## Offene Punkte

Keine. Hierher gehören fehlende Entscheidungen zum Spielinhalt und Rückmeldungen aus Testspielen, je eine Zeile mit Datum.
