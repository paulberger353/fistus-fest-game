# Plan

| Nr. | Ergebnis | Anforderungen (L-…) | Status |
|---|---|---|---|
| 0 | Grundgerüst mit Probeszene, Tests und Windows-Build, Version 0.0.1 | – | fertig |
| 1 | Alle vier Zonen von Anfang bis Ende spielbar, Platzhalter-Grafik | ALLG 1, 4 · START 2, 3 · ZONE 1–6, 8–11 · GEGN 4 · KLAU 1–6 · WERT 1–7 · KAMPF 1, 2, 4–9, 12–14 · SUBST 1 · DARST 4 · MENU 5, 7 · TECH 6 | abgenommen |
| 2 | Grafik der Figuren: Fistus, Gäste, Albrecht, Menge, Programmsymbol. **Freigabe der Grafik im Testspiel** | GRAFIK 1, 3 | abgenommen |
| 3 | Klauen, Gäste, Schandtaten und Punkte vollständig | STORY 4 · CLUB 9 · GAST 1, 7, 8 · GEGN 1, 5 · KLAU 7 · ASO 1, 2, 4, 5, 7–10, 13 · PUNKT 3 · KAMPF 10, 11 · HUMOR 2, 5, 6 | gebaut |
| 4 | Rausch, Wahnsinn, Krawatte, Lallen | KRAW 1–4 · ASO 3 · SUBST 2–9 · WAHN 1–7 · BLACK 5, 6 · KAMPF 3 · DARST 2, 8 | gebaut |
| 5 | Musik, Stimmen, Geräusche | STORY 2, 5 · DARST 3 · MUSIK 1, 2 | gebaut |
| 6 | Zone 1 fertig, Gästebaukasten | DRAUSSEN 1–5, 7–18 · GAST 2 · ASO 6, 11, 12 · BLACK 1 · HUMOR 1 · DARST 7 | gebaut |
| 7 | Zone 2: Räume, Figuren, Eröffnung | STORY 1 · START 1 · CLUB 1, 3–5, 7, 8, 10, 11, 13, 15 · GAST 3, 4, 9 · BLACK 2 · PUNKT 1 · GRAFIK 4–7 | gebaut |
| 8 | Zone 2: große Prügelei, Messer-Szene, Albrecht | DRAUSSEN 6 · CLUB 6, 12, 14 · BOSS 2–4, 10 · MESSER 1–8 | gebaut |
| 9 | Zone 3 fertig | BACK 1–3 · GAST 5, 6 · GEGN 2, 3 · BLACK 3 | gebaut |
| 10 | Zone 4 fertig: Udo und der Trip | ZONE 7, 14 · CLUB 2 · BUEHNE 1–4 · BOSS 1, 5–9 · MESSER 9 · BLACK 4 · MENU 6 · GRAFIK 10 · HUMOR 7, 8 | gebaut |
| 11 | Schlussparty, Schlussgag, Endabrechnung | STORY 3 · ZONE 12 · ENDE 1–8 · PUNKT 2, 4 · DARST 6 · MUSIK 3 | gebaut |
| 12 | Menüs, Anzeigen, Logo, Stufe Niedrig | ZONE 13, 15, 16 · KAMPF 15–17 · DARST 1, 5 · MENU 1–4, 8, 9 · GRAFIK 8 · TECH 4 | gebaut. Ohne Grafikkarte gerechnet bringt Niedrig 41 bis 43 % mehr Bilder als Mittel, auf einer echten ist es noch zu messen |
| 13 | Feinschliff: Werte, Leistung, Fehler | ALLG 2, 3, 5 · GRAFIK 9 · TECH 1, 3, 5 · HUMOR 3, 4 | gebaut. Bildrate auf echter Grafikkarte und Dauer eines ganzen Durchgangs zeigt das Testspiel |
| 14 | Titelszene nach Bild 1, Steam-Fassung | GRAFIK 2 · TECH 2, 7 | offen |

- Was je Meilenstein gebaut wird, was noch fehlen darf und welche Kapitel dafür zu lesen sind, steht im [Pflichtenheft](PFLICHTENHEFT.md), Kapitel 25, die Abnahme je Anforderung in Kapitel 24.
- Status: offen, in Arbeit (mit Rest in einem Satz), gebaut (wartet auf das Testspiel), abgenommen.
- `python3 quellen/abnahme.py` prüft, ob [Lastenheft](LASTENHEFT.md), Kapitel 24 und diese Tabelle zusammenpassen.

## Commits

- Ein Commit je fertigem, geprüftem Arbeitspaket, mit Tests, Doku und Plan. Eine Version ist ein Commit.
- Nachbesserungen, Testfixes, Tippfehler und Planstand bekommen keinen eigenen Commit. Gepusht wird erst das fertige Paket.
- Höchstens 50 in 24 Stunden, eher deutlich weniger.

## Nächster Schritt

Reihe der Versionen, jede ein Commit und ein Release. Die Nummern dürfen tauschen, wenn eine Zone früher fertig ist.

| Version | Inhalt | Stand |
|---|---|---|
| 0.2.3 | Sackgassen und Fehler aus dem Testspiel, Zwischenspeicher, verschiedene Leute, Konsum in der Ich-Sicht, Anzeige, Materialien und Mimik | veröffentlicht 25.12.2026 |
| 0.2.4 | Backstage neu, Meilenstein 9, Übersichtskarte | veröffentlicht 26.12.2026 |
| 0.2.5 | Vorplatz neu, Meilenstein 6 | veröffentlicht 26.12.2026 |
| 0.2.6 | Club neu, Meilenstein 7 | veröffentlicht 26.12.2026 |
| 0.2.7 | Große Prügelei, Messer-Szene, Albrecht, Meilenstein 8 | veröffentlicht 26.12.2026 |
| 0.2.8 | Bühne, Udo und der Trip, Meilenstein 10 | veröffentlicht 26.12.2026 |
| 0.2.9 | Rückmeldungen zu 0.2.8: Fenster, Mauszeiger, Hänger, Essen, Bühne als Spielfeld, Udopia leichter, Gäste leben überall | veröffentlicht 28.12.2026 |
| 0.2.10 | Rückmeldungen zu 0.2.9: Ende von Udopia, Schild und Schrift als Film, freie Schlussparty, Schlussgag, neue Stimmen, alle lassen sich schlagen, Dinge reagieren, Hänger und Mauszeiger, Schlagwaffen, Zonenauswahl, Großgeräte und Tiere, Meilensteine 11 bis 13 | veröffentlicht 29.12.2026 |
| 0.3.0 | Rund viermal so viel Detail, echte Geräusche, Tastenkappen überall, neue Angriffe mit Kurzfilm, Zwischenkämpfe, Konter, Orte als Waffe, Ruf, Udo-Double, neues Ende und freies Spiel | veröffentlicht 02.01.2027 |

Version 0.2.3 im Einzelnen:

- [x] A. Sackgassen: große Prügelei, Raucherpause, Holgers Rufe, Zielmarke, Zieltexte, Hinweise, Gründe an Türen, Bierkästen
- [x] B. Zwischenspeicher vor Holgers Lager, großer Prügelei und jedem Boss
- [x] C. 12 Roadies, 12 Security, keine Doppelgänger nebeneinander
- [x] D. Konsum in der Ich-Sicht, je Substanz vier Momente
- [x] E. Anzeige: großes Porträt mit Wahnsinnsring, Sprechblasen, Pausenmenü, Einstellungen, Ladebildschirm
- [x] F. Materialien mit eigenem Glanz, Mimik für alle, feinere Gäste, Kai und Udo

Version 0.2.4 im Einzelnen:

- [x] Übersichtskarte: vollgekritzelter Bierdeckel auf Taste M, aus den Grundrissdaten
- [x] Backstage neu gebaut: zwei Ebenen, Küche, Technikgang, Lager mit Laufsteg, sieben Entdeckungen
- [x] Meilenstein 9: VIP Till, Pärchen als Deckung, antwortender Schminkspiegel, Fernglas, Posen an den Aufwach-Orten
- [x] Fistus greift nicht mehr durch Wände und Decken
- [x] Trefferreaktionen nach Ort und Stärke, fünf Arten umzufallen, zwei aufzustehen
- [x] Schwall mit Brocken, Pfützen mit Rand und Glanz, Hände mit Innenseite
- [x] Kasten „Aus Mitleid" nach drei Niederlagen (Meilenstein 10)

Version 0.2.5 im Einzelnen:

- [x] Vorplatz neu eingerichtet: Mitte mit Feuertonne, Bierbänken und Müllinsel, Dach über der Pfandgarage, Pavillon im Park, vier Kampfplätze
- [x] Boden mit Rissen, Flicken, Bordsteinen und Pfützen ohne harte Kante
- [x] Meilenstein 6: Kampf mit Bio-Bernd, Schläfer im Bananenkostüm, neun Kleidungsstücke, verlallte Antworten, Drink zustecken, Gästearten an der Haltung erkennbar
- [x] Gäste leben: Haltung wechseln, sitzen, reden, anstoßen, trinken, rauchen, kotzen
- [x] Marias Wagen mit gröberen Netzen in der Ferne
- [x] 400 neue Sätze aufgenommen, Till hat eine Stimme

Version 0.2.6 im Einzelnen:

- [x] Club neu gebaut: begehbare Empore, Kühlraum, Ecke mit Kicker, Automat und Merch, belebter Raucherhof, Abkürzung über die Außentreppe
- [x] Meilenstein 7: Wunschliste der Krawatte, echter Klospiegel, Kampf mit Greta, Kopfstand-Gast, Bärtiger auf dem Sofa, Vivis Handy, Leopold mit eigenem Modell
- [x] Volle Eröffnungsszene mit Schnitten, Udo, Menge und Rauswurf durch Albrecht
- [x] Neue Sätze für Greta, Leopold, Vivi, Spitzer und die Gäste im Club

Version 0.2.7 im Einzelnen:

- [x] Große Prügelei in drei Wellen mit Einmarsch, das Huckepack-Duo kommt nach dem Schmuggeln
- [x] Messer-Szene mitten in der Prügelei, danach sticht die Taste sofort
- [x] Albrecht in drei Phasen: Griff und Wurf, Shake, zerrissenes Tanktop
- [x] Gäste machen im Kampf gegen Albrecht den Ring frei

Version 0.2.8 im Einzelnen:

- [x] Bühne neu gebaut: Hauptbühne, zwei Seitenbühnen, Lichtbrücke und Unterbühne, zwei Rundwege, vier Entdeckungen
- [x] Udo in drei Phasen: Ständer, Platten, Pose nach jedem dritten Schlag, drei Drogen vom Pult
- [x] Turm, Pyro, Nebelmaschine und Pult lassen sich gegen ihn einsetzen
- [x] Der Trip: Riesenkopf, Menge mit Fistus' Gesicht, drei Udos, Blondie spricht, harter Schnitt zum Pappaufsteller
- [x] Fest heißt UDOPIA, der DJ heißt Udo, 30 Sätze neu eingesprochen. Nach dem Sieg kracht das Schild herunter, „Fistus  fest" steht aus Ketchup und Senf an der Wand
- [x] Vier Szenen nach einer Niederlage, neue Aufwach-Orte in Basstrommel und Vorhang

Version 0.2.9 im Einzelnen, alles aus dem Testspiel mit 0.2.8:

- [x] Doppelter Start öffnet kein zweites Spiel, das Fenster flackert beim Start nicht
- [x] Vollbild, maximiertes Fenster mit Taskleiste oder Fenster, F11 wechselt
- [x] Mauszeiger im laufenden Spiel: Fokusverlust öffnet immer das Pausenmenü, danach ist die Maus wieder gefangen
- [x] Keine Hänger beim ersten Aufheben, Trinken, Essen und Kämpfen, alles wird im Ladebildschirm vorgebaut
- [x] Sechs räudige Gerichte an 54 unmöglichen Stellen, in jeder Zone mehrere, der Ort wechselt
- [x] Überschäumen 12,5 statt 5 Sekunden, großer Kasten mit Taste und Zeit
- [x] Kopfstand-Gast auf einem Tisch mit drei Freunden und eigenem Licht, stürzt dramatisch
- [x] Albrecht mit 10 % weniger Leben und Schaden
- [x] Bühneneingang im Backstage: Portal mit Vorhang und Licht, große Trefferfläche, Bewegung beim Hineingehen
- [x] Bühne 16 × 20 statt 16 × 12 m, mit Deckung und Udos Vorrat aus Bier, Essen und Drogen, auch im Trip
- [x] Udopia leichter: Leiste zeigt Udos Leben ab der Hälfte, Schaden 8 statt 12, falsche Udos lassen Bier und Essen fallen, 10 Leben nach der Szene, Zwischenspeicher direkt davor
- [x] Gäste leben jetzt auch in Club und Backstage, auf der Bühne lebt weiter nur die Menge davor. L-BACK-02 schloss Gäste im Backstage aus und ist angepasst: sieben Leute mit Bändchen auf festen Plätzen

Version 0.2.10 im Einzelnen, aus dem Testspiel mit 0.2.9. Hinter jedem Punkt steht, woran er gemessen wird:

- [x] A. Ende von Udopia: Ist die Leiste leer, taucht kein Udo mehr auf, und nach 12 s rastet Fistus von selbst aus (Kapitel 15, `trip.gd`, Test: 20 s ohne Taste, kein neuer Udo, Szene kommt)
- [x] B. Schild als 3D-Film: Halteseile und Stromkabel reißen einzeln mit Funken, das Schild pendelt, stürzt, zerbricht (Kapitel 16, Bilder aus mindestens vier Momenten)
- [x] C. Fistus schmiert „Fistus  fest" sichtbar selbst, mit Flasche in der Hand, die Schrift wächst an seiner Hand (Kapitel 16, Bilder)
- [x] D. Schlussparty 60 s: gehen, trinken, essen, rauchen, schlagen, treten, pinkeln, beleidigen, tanzen. Getroffene stehen lachend wieder auf, niemand wird sauer. L-ENDE-01 ist angepasst: echte Schläge statt Umarmungen
- [x] E. Rest von Meilenstein 11: Besiegte mit Verband, Polonaise, Karaoke-Zeile, Schlussgag mit Albrecht und Container, Partyfotos, Titel, Statistik, Abspann
- [x] F. Das Vorgrölen („DÖÖÖ") entfällt im ganzen Spiel, Fistus sagt stattdessen verständliche Sätze. Udos Satz in der Eröffnung ist neu (L-STORY-05 angepasst)
- [x] G. Alle Figuren lassen sich schlagen, auch das Pärchen, Schläfer, Statisten, Winge, Maria und der Trommler, jeder reagiert auf eigene Art. Dinge reagieren sichtbar auf Schläge
- [x] H. Stimmen: je Figur ein ausformuliertes Profil mit Herkunft und Wesen (Kapitel 20), 27 neue Vorlagen, 1.211 Sätze neu eingesprochen, Klang und Verständlichkeit jedes Satzes gemessen (`test_sprecher.gd`)
- [x] I. Hänger und Bildrate: teure Stellen gemessen und behoben, Vorbau deckt alles ab, was zum ersten Mal erscheint
- [x] J. Mauszeiger: Alt+Tab, Windows-Taste, Fensterwechsel in Spiel, Szene und Ladebildschirm
- [x] K. Zehn Schlagwaffen an zwanzig Plätzen, jede mit eigenem Schwung, eigener Wirkung und Haltbarkeit (L-KAMPF-15, `test_waffen.gd`)
- [x] L. Zonenauswahl im Hauptmenü nach dem ersten gesehenen Ende (L-MENU-09, `test_menue.gd`)
- [x] M. Meilenstein 12: Hauptmenü auf dem Sofa, Titelbild, Zonentitel in den Buchstaben des Logos, Prüfbogen für alle 15 Zustände der Anzeigen (`test_anzeigenbogen.gd`)
- [x] N. Gleich viel Tiefe in allen Zonen: je ein Großgerät, Kleinvieh, ein Kater im Karton (L-ZONE-15, `test_revier.gd`). Udo macht 10 % weniger Schaden, draußen sind die Gegner 10 % stärker
- [x] O. Meilenstein 13: Texte durchgesehen (Alter, Gruppen, Ton), Obergrenzen an 120 Stellen in alle Richtungen nachgemessen (Kapitel 3), Rechenzeit gemessen, ein Zufallsspieler (`tests/zufallsspieler.gd`) hat jede Zone, die Bosskämpfe, den Trip und die Party mehrfach je 6 bis 10 Minuten bespielt. Seine Funde sind behoben: zwei fehlende Geräusche, Waffen im Entzug, Handlungen an Verschwundenem

Version 0.3.0 im Einzelnen, aus dem Testspiel mit 0.2.10. Hinter jedem Punkt steht, woran er gemessen wird:

- [x] A1. Ein Look für alle Filme: feine, facettierte Filmfassung von Fistus aus derselben Quelle wie die Spielfigur (Test: kein Verweis auf den glatten Look, Bilder neben einem Spielbild)
- [x] A2. Rund viermal so viel sichtbares Detail an Figuren und Umgebung (Tabelle in Kapitel 3 und 21, Schnitt mindestens 3,5-fach, Obergrenzen an 30 Stellen je Zone, sechs Bildpaare je Zone)
- [x] A3. Echte Geräusche statt errechneter, mindestens fünf Fassungen der häufigen Laute, Kotzen in drei Teilen (Test: kein errechneter Laut mehr, Länge, Lautheit und Spitze im Rahmen)
- [x] A4. Jede Taste als gezeichnete Kappe, Maustasten als Maus, Umbelegen wirkt sofort (`test_tasten.gd`, Prüfbogen `tasten`)
- [x] B1. Becken und Beinansatz als durchgehende Form (Bilder in sieben Haltungen, vier Stufen)
- [x] B2. Nahaufnahme in der Eröffnung mit der neuen Filmfassung (Bilder)
- [x] B3. Kein Schild schwebt (`test_schilder.gd`: Rückseite höchstens 3 cm vor dem nächsten sichtbaren Netz)
- [x] B4. Der Pegel bleibt nach Rauswurf und verlorener Prügelei, mindestens 25, höchstens 99 % (`test_rauswurf.gd`: 0, 50, 90, 110 %), dazu kurzes Aufwachen im Müll und ein neues Ziel
- [x] B5. Neue Angriffe mit Kurzfilm und Standbild „SKILL FREIGESCHALTET" (acht Einzelbilder je Film, jede Freischaltung genau einmal)
- [x] B6. Kopfnuss mit eigener Taste, macht 2 s verwundbar, 4 s Abklingzeit (Tests)
- [x] B7. Drei Zwischenkämpfe mit zufälligen Gästen (je 100 Zufallsstarts, drei Selbstläufe)
- [x] B8. Amoklauf ab Zone 3, voll steuerbar mit vier Aktionen (Tests, Zone 4 mit altem Spielstand)
- [x] B9. Ausziehen bis auf komische Unterwäsche, mindestens acht Arten (Test in jeder Haltung, Bilder)
- [x] B10. Messer-Szene neu im Look des Spiels, Ablauf und Takt bleiben (Bilder, Takt-Test)
- [x] B11. Niemand steht in einem Möbel (`test_gedraenge.gd`: alle Zonen und Zustände, je 20 Zufallsstarts)
- [x] B12. Klotaufe mit größerer Schüssel (Test: kein Kopfnetz außerhalb der Schüssel)
- [x] B13. Vorhang zur Bühne mit begehbarem Platz und echtem Durchblick (Test, Bilder)
- [x] B14. Eingang zum VIP-Raum mit ganz lesbarer Schrift (Bilder aus 1, 3 und 6 m)
- [x] B15. Schmieren am Pult als durchgehende Bewegung (Test: Hand und Strichende unter 4 cm, kein Sprung im Tempo)
- [x] B16. Neues Ende: Pult, Sprung, 30 s Tanz, freies Feiern, Schlussgag, Abspann, Aufwachen (Selbstlauf `--bis=frei`)
- [x] B17. Freies Spiel ohne Ende durch alle Zonen, Bosse feiern mit, Match-Banner (Türentest, Zufallsspieler, Speichern)
- [x] B18. 20 % mehr Schaden an Fistus (`fistus.cfg`)
- [x] B19. Keine Warnung mehr beim Start
- [x] C. Vier zusätzliche Ideen aus zwei Probespielen
  - [x] Konter: Tritt im letzten Moment des Ausholens, danach ein Wuchtschlag. Stern als Zeichen, eigene Reaktion je Boss (L-KAMPF-16, `test_konter.gd`)
  - [x] Orte als Waffe: Gepackte und benommene Gegner landen in Klo, Theke, Box, Dixi und zehn weiteren Arten von Orten, mit Spuren und Punkten (L-KAMPF-17, `test_abgang.gd`)
  - [x] Udo-Double: Perücke Nr. 7, UDO-Shirt und Sonnenbrille machen Fistus im Backstage zum DJ. Roadies gehorchen, Holger flieht, das Wandmikrofon ruft in den Club (L-BACK-03, `test_double.gd`)
  - [x] Ruf: Neun Taten sprechen sich bis in die nächste Zone herum, mit Plakat, Sätzen und einer kleinen Folge (L-HUMOR-08, `test_ruf.gd`)
- [x] D. Eigene Zugaben, je mit einem Satz:
  - Im Hinterhof steht eine ausrangierte Waschmaschine, aus der offenen Tür hängt eine vergessene Ringelsocke.
  - Über dem Müllcontainer kreisen Fliegen.
  - Nach einem Rauswurf stehen neben dem Container zwei vergessene Bierflaschen, damit das neue Ziel sofort geht.
  - Steht Fistus ein friedlicher Gast im engen Gang im Weg, schiebt er ihn nach einem Moment beiseite.
  - Im Abspann und in den Lizenzen stehen jetzt auch die 285 Aufnahmen von freesound.org.
  - Das Zeichen auf dem Superhelden-Einteiler liegt sauber auf dem Stoff, auch wenn die Figur sich tief bückt.
  - Im freien Spiel finden die Gäste im Club jetzt auch den Weg zu den Klos und in die Spielecke, vorher galten die Türen für sie als zu.
  - Kein Schild hängt mehr hinter einem Klimagerät, in Rohren oder in einer Box, und `test_schilder.gd` prüft das mit.
  - Kippt ein Boxenturm auf Udo, fällt sein Schild mit um, statt in der Luft stehen zu bleiben.
  - Gäste und Gegner bleiben im Club nicht mehr an Bierkästen hängen und stehen nicht mehr in Zierrat.
  - Haut Fistus beim Sticheln nach einem verlorenen Zwischenkampf etwas um, steht er wieder auf, statt neu zu starten.
  - Hinter dem Vorhang scratcht Udo bis zum Auftritt sichtbar an seiner Platte.
  - Im freien Spiel tragen die Türen Schilder, und auf der Bühne bleibt Fistus' Schmierschrift stehen.

## Offene Punkte

Rückmeldungen aus dem Testspiel vom 25.12.2026, Version 0.2.2. Gefallen haben Spielgefühl, Grundstil, Pausenmenü und die Anzeige von Leben und Bier:

- [x] Im Backstage kam ich nicht weiter, egal wie viele ich umhaue (0.2.3)
- [x] Dieselben Leute kommen immer wieder, teils doppelt im Bild, auch bei der Security im Club (0.2.3)
- [x] Trinken, Essen, Rauchen und Bong sieht man kaum oder gar nicht (0.2.3)
- [ ] Neue Map, mehr Oberfläche, Detail und Tiefe, rundes Spielerlebnis (0.2.3 bis 0.2.8)
- [x] Dreiecke: 5.100 für Figuren mit Namen und 1.800 für die dichte Menge sind bestätigt
- [x] Die Räume behalten ihre Größe nicht mehr, Grundrisse dürfen sich ganz ändern
- [x] Meilenstein 1 und 2 sind abgenommen (28.12.2026)

Aus der Grafikrunde vom 24.12.2026, Version 0.2.0:

- [ ] Bildrate auf dem Testrechner neu messen, die Grafik ist deutlich dichter. Ohne Grafikkarte gezählt sind es im Spiel höchstens 1.600.000 Primitive und 870 Zeichenaufrufe (0.3.0)
- [x] Gäste, Kai und Udo sind sichtbar feiner (0.2.3)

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
- [x] Neue Figur im Club: Dauerraucher mit feuerroten, geschwollenen Augen (0.1.7), neues Aussehen in 0.2.2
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
- [x] Der Dauerraucher heißt Harry, bekommt ein Namensschild, ein neues Aussehen, eigene Sätze, eine neue Stimme und nickt im Stehen ein (0.2.2)
- [x] Programmsymbol nach Kapitel 23 (0.2.2)
- [x] Die Titelszene nach Bild 1 kommt mit den Steam-Bildern in Meilenstein 14. Der Menüpunkt „Grafikprobe" und die Platzhalterköpfe entfallen. Die Freigabe der Grafik läuft über das Testspiel. Lastenheft, Pflichtenheft und Meilenstein 2 in dieser Datei sind angepasst (0.2.2)
- [x] Fahrt mit Maria bleibt wie in 0.2.0
- [x] Dreiecke: Figuren mit Namen dürfen jetzt 5.100 statt 4.000 haben, die Menge 1.800 statt 1.500, bestätigt am 25.12.2026

Hierher gehören fehlende Entscheidungen zum Spielinhalt und Rückmeldungen aus Testspielen, je eine Zeile mit Datum.
