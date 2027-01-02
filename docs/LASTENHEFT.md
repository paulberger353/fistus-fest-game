# Lastenheft „Fistus Fest"

Stand: Spielinhalt für Version 1 festgelegt. Hier steht, was das Spiel sein soll und warum. Wie es umgesetzt wird, steht im Pflichtenheft.

**Priorität:** Muss, Soll, Kann
**Herkunft:** Kernidee = von Anfang an dabei, Ergänzung = später dazugekommen

## 1. Vision

Fistus ist der Asoziale auf der Party. Er klaut Alkohol und Drogen, wird immer verrückter und wahnsinniger und prügelt sich bis zum DJ durch. Im Vordergrund stehen Funktionen und ein lustiges Spielerlebnis.

| ID | Anforderung | Priorität | Herkunft |
|---|---|---|---|
| L-ALLG-01 | Reines Einzelspieler-Spiel | Muss | Kernidee |
| L-ALLG-02 | Version 1 dauert etwa 30–60 Minuten | Muss | Kernidee |
| L-ALLG-03 | Alle Figuren im Spiel sind erwachsen | Muss | Ergänzung |
| L-ALLG-04 | Das Spiel speichert automatisch beim Betreten jeder neuen Zone und sofort nach der gewonnenen großen Prügelei, jeweils samt Punkten und Statistik. Dazu kommen Zwischenspeicher direkt vor Holgers Lager, vor der großen Prügelei und vor jedem Boss. Geladen wird immer der letzte gespeicherte Stand, Fistus steht dann am Anfang der Zone oder am Zwischenspeicher. Wahnsinn und gelernte Angriffe werden auch nach einer Niederlage gespeichert. Nach dem Ende wird im freien Spiel laufend gespeichert: Phase des Endes, Zone, Ort, Pegel und Hand. Der Stand bleibt nach dem Abspann erhalten | Muss | Ergänzung |
| L-ALLG-05 | Was in Kapitel 11 steht, gehört ausdrücklich nicht in Version 1 | Muss | Ergänzung |

### Motivation

| ID | Anforderung | Priorität | Herkunft |
|---|---|---|---|
| L-STORY-01 | Fistus will zum DJ, um seinen Musikwunsch durchzusetzen: Er will „Whitegirl Music" hören | Muss | Kernidee |
| L-STORY-02 | Sein Lied ist der Can-Can von Jacques Offenbach (uraufgeführt 1858, gemeinfrei) als alberner Party-Pop: Electropop im Stil der späten 2000er, etwa 120 Schläge pro Minute, Computerspiel-Sound. Vollständig selbst eingespielt, ohne fremde Aufnahme. Es gibt keinen Liedtext, Fistus schreit und grölt nur zufälliges Zeug dazu. Geschützte Songs, Melodien oder Liedtexte kommen nicht vor, auch nicht abgewandelt | Muss | Kernidee |
| L-STORY-03 | Ende: Nach dem Sieg über den DJ legt Fistus sein Lied auf, und der ganze Club feiert. Ablauf siehe Abschnitt „Das Ende" | Muss | Kernidee |
| L-STORY-04 | Fistus kann jeden Gast nach seinem Lied fragen. Fast alle lachen ihn aus und tragen danach ein kleines Lach-Zeichen über dem Kopf. Wer mit diesem Zeichen umgehauen wird, bringt Extra-Punkte. Ganz selten kennt jemand das Lied und feiert kurz mit ihm | Muss | Ergänzung |
| L-STORY-05 | Fistus kennt den Titel seines Lieds nicht. Er kann es nur beschreiben („Mach mal Whitegirl Music an!", „das Lied, wo alle die Beine hochschmeißen"), deshalb versteht ihn fast niemand. Er grölt keine sinnlosen Silben und summt keine Melodie. Dass es der Can-Can ist, hört der Spieler erst auf der Schlussparty | Muss | Ergänzung |

### Einstieg

| ID | Anforderung | Priorität | Herkunft |
|---|---|---|---|
| L-START-01 | Eröffnungsszene: Fistus steht am DJ-Pult und wünscht sich sein Lied. Der DJ lacht ihn über das Mikrofon aus, der ganze Club lacht mit. Der Security-Chef trägt ihn hinaus und wirft ihn in den Müllcontainer vor dem Club. Ab jetzt hat er Hausverbot, deshalb lassen ihn die Türsteher auch nüchtern nicht hinein | Muss | Ergänzung |
| L-START-02 | Das Spiel beginnt im Müllcontainer bei 0 % Pegel, noch ohne Entzug. Fistus klettert heraus und muss ein angebrochenes Bier vom Boden nehmen, das er auf ex trinkt. Vorher geht es nicht weiter. So ist sofort klar, dass Konsum der Kern des Spiels ist | Muss | Kernidee |
| L-START-03 | Bis zu diesem Bier erklären kurze Texttafeln in trockenem Amtsdeutsch die Steuerung (A.18). Alles Weitere erklärt die Krawatte. Direkt nach dem Bier zuckt die Krawatte und spricht zum ersten Mal. Pflicht-Bier und Einführung kommen nur beim ersten Mal, nicht nach einer Niederlage | Muss | Kernidee |

### Die Krawatte

| ID | Anforderung | Priorität | Herkunft |
|---|---|---|---|
| L-KRAW-01 | Die rote Krawatte ist die Stimme von Fistus' Wahnsinn. Nur er hört sie. Sie spricht in eigenen roten Textblasen, lobt Schandtaten, hetzt ihn auf und erklärt nebenbei neue Möglichkeiten | Muss | Ergänzung |
| L-KRAW-02 | Je höher der Wahnsinn, desto frecher und fordernder wird sie | Muss | Ergänzung |
| L-KRAW-03 | Sobald Fistus sein Messer entdeckt hat, ist sie eifersüchtig und stichelt bis zum Spielende gegen das Messer | Muss | Ergänzung |
| L-KRAW-04 | Spricht sie, richtet sie sich in der Ich-Sicht unten im Bild auf wie eine Schlange. Sie bleibt dabei klar als Krawatte erkennbar: Die breite Spitze ist der Kopf, eine Falte der Mund. Mit steigendem Wahnsinn wird sie größer und bekommt Augen | Muss | Ergänzung |

## 2. Spielablauf

| ID | Anforderung | Priorität | Herkunft |
|---|---|---|---|
| L-ZONE-01 | Zone 1, draußen vor dem Club. Boss sind die Türsteher. Man kann sich an ihnen vorbeischmuggeln oder sie besiegen. Vorher tritt ihm auf dem Vorplatz ein Gast in den Weg (L-ZONE-16) | Muss | Kernidee |
| L-ZONE-02 | Zone 2, im Club. Boss ist der Security-Chef. Er muss besiegt werden, um in den Backstage zu kommen. Er stellt sich erst, wenn die beiden Zwischengegner im Club besiegt sind (L-ZONE-16) | Muss | Kernidee |
| L-ZONE-03 | Zone 3, Backstage. Gegner, aber kein Boss | Muss | Kernidee |
| L-ZONE-04 | Zone 4, auf der Bühne. Endboss ist der DJ. Wer ihn besiegt, hat gewonnen | Muss | Kernidee |
| L-ZONE-05 | Kein Mindestpegel für Bosse. Nüchtern sind sie kaum zu schaffen, mit steigendem Pegel und Wahnsinn wird der Kampf leichter | Muss | Kernidee |
| L-ZONE-06 | Bei einer Niederlage startet man am letzten Zwischenspeicher neu, sonst am Anfang der aktuellen Zone. Ein Neustart ist immer schaffbar: genug Leben und Bier in Reichweite. Gegner, Gäste, Beute, Punkte und Statistik sind wieder wie im letzten gespeicherten Stand (L-ALLG-04). Erhalten bleiben nur Wahnsinn, gelernte Angriffe, das Messer und was sich nicht wiederholen soll: ausgelöste Prügelei, schon begangene Arten von Schandtaten, Hinweise der Krawatte und die Zahl der Niederlagen. Wer gegen den Security-Chef verliert, hat die große Prügelei schon gespeichert und kann direkt wieder zu ihm. Fistus hat volles Leben. „Zone neu starten" im Menü wirkt genauso, nur ohne Niederlagen-Szene. Der Pegel bleibt nach jeder Niederlage, wie er war, mindestens 25 % und knapp unter der Überdosis | Muss | Kernidee |
| L-ZONE-07 | Jede Niederlage zeigt eine etwa 5 Sekunden lange Szene, in der Fistus peinlich entsorgt wird, dazu eine Texttafel mit einer Ausrede wie „Der hat angefangen". Der Ort passt zur Zone: draußen der Müllcontainer, im Club kopfüber in der Toilette, im Backstage eine Instrumentenkiste. Auf der Bühne reicht ihn die Menge auf Händen bis zum Ausgang durch und lässt ihn dort einfach fallen. Im freien Spiel nach dem Ende heißt eine Niederlage nur kurz liegen und wieder aufstehen | Muss | Ergänzung |
| L-ZONE-08 | Ist Fistus vor dem Security-Chef noch nicht irre genug, nimmt der ihn nicht ernst: Er lacht ihn aus, gibt ihm einen Klaps und wirft ihn zurück auf die Tanzfläche. Die Krawatte hetzt ihn auf. Das wiederholt sich, bis die große Prügelei mit der Messer-Szene gewonnen ist. Danach verweist er noch auf die Zwischengegner, die im Club ausstehen (L-ZONE-16) | Muss | Ergänzung |
| L-ZONE-09 | Übergänge: In den Club geht es durch die Tür, sobald man geschmuggelt oder die Türsteher besiegt hat. In den Backstage geht es nach dem Sieg über den Security-Chef, auf die Bühne nach dem K. o. des Tourmanagers. Einen Weg zurück gibt es erst im freien Spiel nach der Schlussparty, dann stehen alle Türen in beide Richtungen offen | Muss | Ergänzung |
| L-ZONE-10 | Obergrenze für den Wahnsinn je Zone: draußen Stufe 2, im Club Stufe 3, ab Backstage Stufe 4. So überspringt niemand den Club | Muss | Ergänzung |
| L-ZONE-11 | In Zone 3 und 4 liegt am Eingang immer Bier bereit, auch nach einer Niederlage | Muss | Ergänzung |
| L-ZONE-12 | Alle Szenen lassen sich ab dem zweiten Sehen überspringen, auch nach „Neu anfangen". Kurzfilme zu neuen Angriffen, das Aufwachen im Müll und das neue Ende lassen sich schon beim ersten Mal überspringen: Leertaste halten, die Taste ist im Bild | Muss | Ergänzung |
| L-ZONE-14 | Jede Zone hat einen klaren Hauptweg, mindestens einen Rundweg, ein Wahrzeichen zur Orientierung, mindestens zwei begehbare Höhen, Kampfplätze mit mindestens 8 × 8 m und zwei Ausgängen und mindestens drei Entdeckungen abseits des Hauptwegs. Man hängt in keinem Schritt fest, auch wenn man trödelt, alle umhaut oder verliert | Muss | Ergänzung |
| L-ZONE-15 | Alle vier Zonen haben gleich viel zu entdecken. Je Zone gibt es ein großes Gerät zum Auslösen, scheue Tiere und einen Kater im Karton | Muss | Ergänzung |
| L-ZONE-16 | Drei Zwischenkämpfe: einmal vor dem Club, vor Prüfung und Türstehern, und zweimal im Club, vor und nach der großen Prügelei, tritt Fistus ein zufälliger, schon vorhandener Gast in den Weg und muss besiegt werden. Er löst sich aus der Umgebung, sagt einen Satz, bekommt Namen und einen kleinen Lebensbalken, Umstehende machen Platz und feuern an. Die Leben sind 250, 350 und 650. Jeder kämpft anders. Nie zugleich mit Türstehern, Boss, großer Prügelei, Film, Rausch-Szene, Überdosis oder Zonenwechsel, dazwischen mindestens 60 Sekunden. Verliert Fistus, gibt es keine Szene und keinen Neustart: Er steht nach 3 Sekunden mit halbem Leben und gleichem Pegel auf, der andere wartet und stichelt, bis Fistus näher als 2 m kommt oder ihn schlägt. Besiegte bleiben über Speichern und Laden besiegt | Muss | Ergänzung |
| L-ZONE-13 | Beim Betreten einer Zone steht kurz ihr Titel im Stil des Logos im Bild: DRAUSSEN, DRINNEN, HINTEN, OBEN | Muss | Ergänzung |

### Zone 1: Draußen vor dem Club

| ID | Anforderung | Priorität | Herkunft |
|---|---|---|---|
| L-DRAUSSEN-01 | Schmuggelweg Verkleidung: Fistus haut den Gast im Hawaiihemd um, zieht dessen Hemd über (es bleibt liegen, auch wenn der Gast wieder aufwacht) und stellt sich an. An der Tür muss er kurz nüchtern wirken. Je höher der Pegel, desto schwerer | Muss | Ergänzung |
| L-DRAUSSEN-02 | Ohne Hawaiihemd lassen die Türsteher Fistus nie hinein, auch nicht komplett nüchtern. Sie schubsen ihn nur weg, das zählt nicht als Erwischtwerden | Muss | Kernidee |
| L-DRAUSSEN-03 | Schmuggelweg Schlägerei: Fistus hetzt die Warteschlange gegeneinander auf. Die Türsteher gehen dazwischen, die Tür ist kurz frei | Muss | Ergänzung |
| L-DRAUSSEN-04 | Beim ersten Erwischtwerden fliegt Fistus in den Müllcontainer und darf es neu versuchen. Beim zweiten Mal kommt es zum Kampf. Beide Schmuggelwege zählen zusammen | Muss | Ergänzung |
| L-DRAUSSEN-05 | Die Türsteher sind ein ungleiches Duo: ein großer Kräftiger, langsam und hart, und ein kleiner Dürrer, schnell und nervig. Sie streiten sich ständig und kämpfen gleichzeitig | Muss | Ergänzung |
| L-DRAUSSEN-08 | Kern des Türsteher-Kampfs ist, die beiden gegeneinander auszuspielen: Der Große holt langsam und gewaltig aus. Torkelt Fistus rechtzeitig weg, trifft er den Kleinen. Dann beschimpfen und schubsen sie sich und sind kurz offen für Schläge. Sie teilen sich eine Lebensleiste und gehen gemeinsam zu Boden | Muss | Ergänzung |
| L-DRAUSSEN-16 | Holt der Große aus, hängt sich der Kleine an Fistus' Bein und hält ihn fest. Reißt man sich im letzten Moment los, kracht der Schlag auf den Kleinen. In der übrigen Zeit tritt er gegen Schienbeine und lästert | Muss | Ergänzung |
| L-DRAUSSEN-06 | Hat Fistus sich vorbeigeschmuggelt, stürmen später beide Türsteher in den Club: Der Große trägt den Kleinen huckepack, sie kämpfen als ein Gegner. Der Kampf ist etwas schwerer als draußen. Torkelt Fistus rechtzeitig weg, hält der Kleine dem Großen aus Versehen die Augen zu, und der rennt blind gegen die Einrichtung | Muss | Ergänzung |
| L-DRAUSSEN-07 | Zusatzgegner Öko vor dem Club: auf den ersten Blick als links-grün erkennbar, mit Dutt, Strickpulli, Jutebeutel, Fahrradhelm, selbst gemalten Buttons und Lastenrad. Er hält Vorträge über Plastikbecher und schlägt mit einer Lauchstange | Muss | Ergänzung |
| L-DRAUSSEN-17 | Kampf mit dem Öko: Er haut dreimal zu, erschrickt über sich selbst und hält einen Vortrag über Gewalt. So lange ist er offen für Schläge. Seine Lauchstange wird mit jedem Treffer kürzer | Muss | Ergänzung |
| L-DRAUSSEN-18 | Die Dixi-Klos lassen sich umtreten. In einem sitzt jemand und flucht liegend weiter | Muss | Ergänzung |
| L-DRAUSSEN-09 | Aufbau: ein kompakter, offener Vorplatz bei Nacht, alles in Sichtweite. Hinterhof mit Müllcontainer (Start), Warteschlange mit Absperrband und rotem Teppich, zwei Dixi-Klos, Parkplatz mit Leuten, die am Kofferraum vorglühen, Bushaltestelle mit einem Schlafenden, Lastenrad des Ökos, geschlossener Imbisswagen. Der Asphalt ist nass, in den Pfützen spiegeln sich die Neonfarben. Ziel ist der bunt beleuchtete Eingang. Einzelheiten stehen unter „Bereiche des Vorplatzes". Spielzeit etwa 8–12 Minuten | Muss | Ergänzung |
| L-DRAUSSEN-10 | Prüfung an der Tür: Der Spieler hält Fistus mit der Maus gerade, während er schwankt. Gleichzeitig stellen die Türsteher drei Fragen („Was getrunken?"), der Spieler wählt aus je drei Antworten, zwei davon sind dämlich. Je höher der Pegel, desto stärker das Schwanken und desto verlallter und unlesbarer die Antworten. Fehler sind: dämliche Antwort, Umkippen, Rülpsen, in die Hose machen. Beleidigt er die Türsteher, zählt das ebenfalls als Fehler. Beim ersten Fehler gibt es eine Warnung, beim zweiten ist er erwischt. Kotzen und Blackout kommen während der Prüfung nicht, der Entzug pausiert | Muss | Ergänzung |
| L-DRAUSSEN-11 | Das Hawaiihemd trägt Fistus nur für die Tür. Gleich dahinter wirft er es weg. Fällt er bei der Prüfung durch, behält er es für den zweiten Versuch | Muss | Kernidee |
| L-DRAUSSEN-12 | Petzt ein Ängstlicher draußen bei den Türstehern, sind sie gewarnt und stellen bei der Prüfung eine Zusatzfrage. Man kann ihn vorher abfangen | Muss | Ergänzung |
| L-DRAUSSEN-13 | Aufhetzen der Warteschlange: drei beliebige Provokationen reichen, zum Beispiel eine Flasche an einen Kopf werfen und unschuldig pfeifen, in die Schlange pinkeln, einem den Drink klauen und dem Nächsten in die Hand drücken. Ein genervtes Raunen steigt hörbar an. Nach der dritten Tat prügeln alle, und die Tür ist etwa 15 Sekunden frei. Wer beim Durchlaufen zu spät kommt, gilt als erwischt. Wer gar nicht hingeht, kann es später neu versuchen. Die Schlange füllt sich wieder auf | Muss | Ergänzung |
| L-DRAUSSEN-14 | Man kann die Türsteher jederzeit angreifen, der erste Schlag startet sofort den Bosskampf. Schmuggeln ist also freiwillig | Muss | Ergänzung |
| L-DRAUSSEN-15 | Schandtaten auf dem Vorplatz ignorieren die Türsteher: „Nicht unser Bereich. Wir sind Tür." Nur auf Petzen reagieren sie (L-DRAUSSEN-12). Beleidigt er sie, schimpfen sie zurück | Muss | Ergänzung |

#### Bereiche des Vorplatzes (L-DRAUSSEN-09, Muss, Ergänzung)

| Bereich | Was dort ist | Was man dort tun kann |
|---|---|---|
| Hinterhof (Start) | Müllcontainer, leere Bierkästen, Mülltonnen, ein Notausgang ohne Klinke, aus dem der Bass dröhnt, und ein morsches Holztor zum Vorplatz | herausklettern, Pflicht-Bier trinken, an den Mülltonnen Schläge üben, das Tor eintreten |
| Eingang | schäbiges Neonschild „Spitzer's Schuppen", bei dem das „'s" sichtbar herunterhängt und ein Buchstabe flackert, eine heruntergekommene Fassade, roter Teppich, Jannik und Kai vor der Tür | anstellen, Türprüfung, Türsteher angreifen |
| Warteschlange | Absperrband in Schleifen, etwa zwölf Gäste, ganz hinten der im Hawaiihemd, dazu Mülleimer und Standaschenbecher | klauen, schnorren, aufhetzen, Hemd holen |
| Parkplatz | geparkte Autos, ein alter Kombi mit offenem Kofferraum voller Getränke und scheppernder Anlage, Campingstühle, etwa sechs Leute beim Vorglühen | wichtigster Nachschub: Bier, Schnaps und Joints. Der Kofferraum gilt als Tisch und füllt sich nach |
| Dixi-Klos | zwei Stück, zwei Wartende davor, einer drin | umtreten, anpinkeln, Aufwach-Ort nach einem Filmriss |
| Bushaltestelle | flackernde Laterne, Wartehäuschen mit Udo-Plakat, ein Fahrplan mit einer einzigen Abfahrt („Mo"), der Schlafende im Bananenkostüm | ihn beklauen, das Plakat anpinkeln |
| Lastenrad | Bio-Bernd mit Klapptisch, Unterschriftenliste und Pappschild „DEIN BECHER HASST DICH" | Vorträge anhören, kämpfen, Pilze holen |
| Imbisswagen | „Winge's Würstchen", ein alter, verrosteter Kastenwagen mit schäbigem Schild. Drinnen steht Winge, wendet Würste, trinkt Bier und schwankt, reagiert aber auf nichts. Davor ein überquellender Mülleimer und ein Stehtisch mit Resten | räudiges Essen suchen, Reste trinken |

### Zone 2: Im Club

| ID | Anforderung | Priorität | Herkunft |
|---|---|---|---|
| L-CLUB-01 | Zusatzgegnerin im Club, eine andere Person als der Öko vor dem Club: links-grüne Aktivistin mit blonden Zöpfen, blauer Latzhose, gelbem Oberteil und Megafon. Sie hat sich aus Protest an der Bar festgeklebt und kämpft deshalb nur mit einer Hand und dem Megafon | Muss | Ergänzung |
| L-CLUB-13 | Kampf mit der Aktivistin: Sie ohrfeigt alles in Reichweite und brüllt Fistus mit dem Megafon weg. Trifft man das Megafon, pfeift es, und sie ist kurz betäubt. Sie klebt auch K. o. und auf der Schlussparty noch an der Bar | Muss | Ergänzung |
| L-CLUB-02 | Im Backstage und beim DJ-Kampf kommen keine Ökos vor. Echte Parteilogos und reale Personen gibt es nirgends | Muss | Kernidee |
| L-CLUB-03 | Beide Ökos sind freiwillige Gegner. Wer sie in Ruhe lässt, wird nur weiter vollgequatscht. Wer sie beleidigt oder schlägt, startet den Kampf. Der Sieg lohnt sich: draußen gibt es Pilze aus dem Jutebeutel, im Club selbst gebrauten Bio-Hanfschnaps im Einmachglas. Er wirkt wie Schnaps und Cannabis zugleich | Muss | Ergänzung |
| L-CLUB-04 | Aufbau: Eingang mit Garderobe, in der Mitte die große Tanzfläche mit Discokugel, drumherum Bar mit Bierpong-Tisch und Buffet, Klos, Chill-Ecke mit Sofa und schlafendem Bärtigen, Raucherhof. Einzelheiten stehen unter „Bereiche des Clubs". Die Bühne mit dem DJ ist von der Tanzfläche aus die ganze Zeit zu sehen, aber nicht erreichbar. An der Backstage-Tür daneben steht der Security-Chef. Spielzeit etwa 15–25 Minuten | Muss | Ergänzung |
| L-CLUB-05 | Wunschliste der Krawatte: Sie flüstert Fistus nacheinander Schandtaten zu, die ganze Liste steht in A.15. Erledigte Wünsche bringen extra Wahnsinn und Punkte. Man kann sie ignorieren, alle anderen Schandtaten zählen genauso. Schon Erledigtes zählt nachträglich, Unmögliches wird übersprungen, ignorierte Wünsche wechseln nach einer Weile | Muss | Ergänzung |
| L-CLUB-06 | Auslöser der großen Prügelei mit der Messer-Szene, sobald Fistus Wahnsinn Stufe 3 hat, im Club mindestens fünf verschiedene Schandtaten begangen hat und die Tanzfläche betritt: Hat er sich vorbeigeschmuggelt, krachen die Türsteher huckepack durch die Tür, und die ganze Tanzfläche prügelt mit. Hat er sie draußen schon besiegt, kommt stattdessen die Security mit voller Mannschaft | Muss | Ergänzung |
| L-CLUB-12 | Die große Prügelei ist ein Pflichtkampf. Die Gäste prügeln sich untereinander, Türsteher oder Security gehen auf Fistus. Etwa zur Hälfte kommt die Messer-Szene. Gewonnen ist sie, wenn das Türsteher-Duo oder die Security-Mannschaft am Boden liegt. Wer währenddessen verliert, muss sie wiederholen: Sie startet, sobald Fistus die Tanzfläche wieder betritt, neue Schandtaten sind dafür nicht nötig. Die Messer-Szene entfällt dabei nur, wenn sie schon lief. Das Türsteher-Duo zählt auch hier als besiegter Boss | Muss | Ergänzung |
| L-CLUB-14 | Kommt in der großen Prügelei die Security, dann in drei Wellen, die letzte mit Schlagstöcken. Die Messer-Szene liegt vor der letzten Welle | Muss | Ergänzung |
| L-CLUB-07 | Selbstbedienung: Die Theke ist frei zugänglich. Dahinter nimmt sich Fistus Schnapsflaschen oder zapft Bier direkt vom Hahn. Sieht ihn der Barkeeper dabei, zettelt der eine Schlägerei an und hetzt die Umstehenden auf Fistus. Er selbst wehrt sich mit einem nassen Lappen. Ist er K. o., bleibt die Theke unbewacht | Muss | Kernidee |
| L-CLUB-08 | Die Aktivistin klebt am Rand der Bar, unabhängig von der Theke und dem Barkeeper | Muss | Kernidee |
| L-CLUB-09 | Mülleimer lassen sich auskippen und durchsuchen. Darin sind Reste, räudiges Essen und Flaschen. Einer steht direkt an der Tanzfläche | Muss | Kernidee |
| L-CLUB-10 | Bierpong: Fistus wird zum Mitspielen eingeladen und trinkt einfach alle Becher aus, während die anderen zuschauen. Das gibt viel Pegel auf einmal | Muss | Ergänzung |
| L-CLUB-15 | Kleine Gags: Ein Gast macht im Club auf einem Tisch neben dem Bierfass Kopfstand wie auf Bild 1, die Hände aufgestützt, den Schlauch im Mund. Drei Freunde stehen drumherum, hüpfen, feiern und trinken, alles im eigenen Lichtkegel. Schubst oder schlägt man ihn, stürzt er dramatisch herunter, ohne Filmszene. Wirft man etwas auf die Bühne, bewirkt das nichts, aber Udo kommentiert es per Durchsage (A.13) | Muss | Ergänzung |
| L-CLUB-11 | Klospiegel: Fistus sieht sich selbst. Sein Spiegelbild macht ihm Komplimente („Du siehst fantastisch aus"), obwohl er jedes Mal schlimmer aussieht | Muss | Ergänzung |

#### Bereiche des Clubs (L-CLUB-04, Muss, Ergänzung)

| Bereich | Was dort ist | Was man dort tun kann |
|---|---|---|
| Eingang und Garderobe | Vorhang aus Plastikstreifen, unbesetzte Garderobe mit Schild „Bin gleich wieder da (seit Donnerstag)", Ständer voller Jacken, Pappaufsteller von Udo | in die Garderobe pinkeln, Ständer umwerfen, den Pappaufsteller anquatschen |
| Tanzfläche | leuchtende Bodenplatten, Discokugel, dichte Menge, an den Ecken Boxen, am Rand ein Mülleimer | klauen, schnorren, nach dem Lied fragen, Mülleimer auskippen, große Prügelei |
| Bühne | DJ-Pult, Lautsprechertürme, Neonschild „UDOPIA", davor Absperrgitter | nicht erreichbar, nur bewerfen |
| Backstage-Tür | neben der Bühne in warmem Lichtkegel, davor der Security-Chef, sein Eiweißshake steht auf einem Hocker | sich auslachen lassen, Bosskampf, Shake klauen |
| Bar | lange Theke mit Zapfhähnen und Schnapsregal, dahinter Spitzer, am Ende klebt Greta | sich selbst bedienen, prügeln, Greta ärgern |
| Bierpong und Buffet | Spieltisch voller roter Becher, seit Tagen vergammelndes Buffet, Bierfass mit Kopfstand-Gast | alles austrinken, Buffet umwerfen oder anpinkeln, zapfen, schubsen |
| Chill-Ecke | Sofa mit dem schlafenden Bärtigen, niedriger Tisch mit Bong, Pulver, Pillen und seltenen Pilzen, warme Stehlampe, daneben der Stehtisch des Schnösels | Drogen klauen, Sofa anzünden, Schnösel ausnehmen |
| Klos | drei Pinkelbecken, drei Kabinen, davon eine immer besetzt („BESETZT!"), Waschbecken mit großem Spiegel | in den Spiegel schauen, pinkeln, sich mit Pinkelbecken streiten. Hierhin führt auch der Rauswurf |
| Raucherhof | kleiner Innenhof unter freiem Himmel mit Bierbänken, Heizpilz, Lichterkette und kiffenden Gästen, die Musik ist hier gedämpft | Joints und Kippen holen, kurz durchatmen |
| Podest | kleine Stufe am Rand der Tanzfläche, auf der Vivi mit Ringlicht filmt | ihr das Handy weghauen |

### Zone 3: Backstage

| ID | Anforderung | Priorität | Herkunft |
|---|---|---|---|
| L-BACK-01 | Aufbau: ein enger Flur voller Kisten und Kabel. Davon gehen ab: VIP-Raum mit Sofa und Stoff, Garderobe des DJs mit einem riesigen Porträt von ihm selbst, einem Schminkspiegel, der wie der Klospiegel antwortet (L-CLUB-11), und Kartons voller unverkaufter „UDO"-T-Shirts, Lager der Roadies. Am Ende führt eine Treppe zur Bühne, bewacht vom Tourmanager. Hinter dem Vorhang zur Bühne liegt ein kleiner begehbarer Platz mit Absperrung, von dort sieht man die echte Bühne und Udo beim Auflegen. Spielzeit etwa 6–10 Minuten | Muss | Ergänzung |
| L-BACK-02 | Im Backstage sind nur eine Handvoll Leute mit Bändchen, jeder an seinem festen Platz. Andere Gäste kommen nicht herein. Dafür lassen sich Roadies in ihrer Raucherpause anschnorren und nach dem Lied fragen | Muss | Ergänzung |
| L-BACK-03 | Udo-Double, freiwillig: Ein Zettel im Flur meldet, dass Perücke Nr. 7 fehlt. Trägt Fistus Perücke, UDO-Shirt und Sonnenbrille, halten ihn Roadies und Tourmanager für den DJ und greifen nicht an. Er kann Roadies in die Pause schicken, Stullen holen lassen oder aufeinander hetzen und am Mikrofon eine von drei Durchsagen machen, die der ganze Club hört. Schlagen, Amoklauf, Pinkeln außerhalb des Klos, Kotzen, Filmriss, zu viel Pegel oder ein verlorenes Teil lassen ihn auffliegen, dann rastet der Tourmanager aus. Vor einem Spiegel lässt sich die Perücke wieder richten. Der Tourmanager muss trotzdem besiegt werden und ruft höchstens dreimal. Ohne Verkleidung bleibt alles wie zuvor. Im freien Spiel nach dem Ende wirkt sie weiter, und jeder Boss sagt dazu einen Satz | Muss | Ergänzung |

### Zone 4: Bühne

| ID | Anforderung | Priorität | Herkunft |
|---|---|---|---|
| L-BUEHNE-01 | Der Kampf findet auf der Bühne vor der vollen Tanzfläche statt. Fistus kann nicht herunterfallen, die Menge schubst ihn zurück. Kommt er nach einer Niederlage wieder, steht er am Treppenaufgang. Spielzeit etwa 5–8 Minuten | Muss | Ergänzung |
| L-BUEHNE-02 | Die Drogen des DJs liegen offen auf dem Pult. Wer zuerst zugreift, bekommt die Wirkung | Muss | Ergänzung |
| L-BUEHNE-03 | Nebelmaschine und Pyrotechnik lassen sich umtreten. Das erzeugt dichten Nebel oder eine Feuerfontäne, die jeden verletzt, auch Fistus | Muss | Ergänzung |
| L-BUEHNE-04 | Ein Lautsprecherturm kippt nach mehreren Tritten auf den DJ. Das geht einmal pro Kampf und macht großen Schaden. Danach klingt die Musik kaputt | Muss | Ergänzung |

### Gäste

| ID | Anforderung | Priorität | Herkunft |
|---|---|---|---|
| L-GAST-01 | Fistus wird beim Klauen erwischt, wenn gerade jemand hinschaut. Wer sich wegdreht oder abgelenkt ist, bemerkt nichts. Ein Rülpser lässt alle in der Nähe zu ihm schauen. Schleichen gibt es nicht | Muss | Ergänzung |
| L-GAST-02 | Jeder normale Gast hat eine von drei Arten, erkennbar an Haltung und Gesicht: Meckerer (etwa die Hälfte), Schläger (etwa ein Viertel), Ängstliche (etwa ein Viertel). Danach richtet sich seine Reaktion nach L-KLAU-07 | Muss | Ergänzung |
| L-GAST-03 | Poloshirt-Schnösel im Club: BWL-Student mit hochgestelltem Kragen, prahlt mit Papas Geld, trinkt teuren Gin. Er droht bei jedem Schlag mit seinem Anwalt und rennt heulend weg. Er hat besonders gute Beute: Gin und ein Tütchen Kokain | Muss | Ergänzung |
| L-GAST-04 | Influencerin mit Ringlicht im Club: Sie filmt und kommentiert live alles, was Fistus tut. Ihr Licht blendet. Haut man ihr das Handy weg, läuft der Livestream vom Boden aus weiter, und die eingeblendete Zuschauerzahl steigt. Sie kämpft nie und kommentiert alles fröhlich weiter, auch wenn sie selbst etwas abbekommt | Muss | Ergänzung |
| L-GAST-05 | VIP im Backstage: Er sitzt im weißen Anzug auf dem Sofa, hält sich für wichtig und redet ohne Pause über sein Start-up. Auf seinem Tisch liegt die größte Menge Stoff im Spiel. Dass er beklaut wird, merkt er nicht. Er redet einfach weiter, sogar während Fistus ihn verprügelt | Muss | Ergänzung |
| L-GAST-06 | Knutschendes Pärchen im Backstage: Es klebt in jedem Raum im Weg und lässt sich durch nichts stören, weder durch Prügeleien noch durch Kotze. Es ist immer dasselbe Pärchen. Umhauen lässt es sich, danach steht es auf und knutscht weiter, sterben kann es nicht | Muss | Ergänzung |
| L-GAST-07 | Die Party läuft ungerührt weiter: Für umgehauene und tote Gäste kommen ständig neue durch den Eingang und steigen über die Liegenden. Besondere Figuren kommen nicht wieder | Muss | Ergänzung |
| L-GAST-09 | Zwei Gäste schlafen: der Bärtige auf dem Sofa im Club und ein Mann im Bananenkostüm an der Bushaltestelle. Bis zum Ende wachen sie nie auf, auch nicht auf dem brennenden Sofa, danach ist der Bärtige nur verrußt. Beide lassen sich unbemerkt beklauen. Nach dem Abspann sitzt der Mann im Bananenkostüm wach bei Harry (L-ENDE-03) | Muss | Ergänzung |
| L-GAST-08 | Wer einen Mord direkt sieht, rennt schreiend weg. Das gilt nur für Gäste, nie für Gegner, und nicht mitten in der großen Prügelei oder einem Bosskampf. Im Club kommt dann sofort die Security mit vier Leuten | Muss | Ergänzung |

### Gegner

| ID | Anforderung | Priorität | Herkunft |
|---|---|---|---|
| L-GEGN-01 | Normale Security im Club: Jede Schandtat, die jemand sieht, macht sie wütender. Zuerst kommt einer und meckert, dann zwei zum Rauswerfen, dann vier mit Schlagstöcken. Sind sie besiegt oder abgehängt, beruhigt es sich langsam. Während der großen Prügelei und im Kampf gegen den Security-Chef mischt sich keine weitere Security ein | Muss | Ergänzung |
| L-GEGN-05 | Rauswurf: Erwischen die zwei Security-Leute Fistus, tragen sie ihn aufs Klo und tauchen seinen Kopf in die Schüssel. Unterwegs kann er sich per Tastenhämmern losreißen. Sonst verliert er etwas Leben, etwas Pegel und die Sache in der Hand. Das ist keine Niederlage | Muss | Ergänzung |
| L-GEGN-02 | Roadies im Backstage: Bühnentechniker in schwarzen Shirts mit Bierbauch. Weil Fistus kein Bändchen hat, greifen sie an, sobald sie ihn sehen. Sie werfen Kabeltrommeln, schwingen Mikrofonständer und machen immer wieder mitten im Kampf Raucherpause. Halten sie ihn für Udo (L-BACK-03), greifen sie nicht an. | Muss | Ergänzung |
| L-GEGN-03 | Tourmanager im Backstage: kleiner Mann mit Headset und Klemmbrett. Er kämpft nicht selbst, sondern brüllt „WO IST DEIN BÄNDCHEN?" und schickt höchstens dreimal neue Leute, das sieht man an seinem Klemmbrett. Danach kommt keiner mehr, und er wird langsamer. Kommt Fistus näher, rennt er weg und versteckt sich hinter dem Klemmbrett. Er ist Pflichtgegner und geht nur K. o. Solange er Fistus für Udo hält (L-BACK-03), ruft er niemanden, und im Lager bleibt er stehen. | Muss | Ergänzung |
| L-GEGN-04 | Gleichzeitig greifen höchstens etwa fünf Gegner an, weitere warten oder feuern an. So bleibt der Kampf überschaubar | Muss | Ergänzung |

### Security-Chef und DJ

| ID | Anforderung | Priorität | Herkunft |
|---|---|---|---|
| L-BOSS-01 | Bosse (Türsteher, Security-Chef, DJ) gehen immer nur K. o., auch durch Messer und zersplitterte Flasche. Sie bleiben bis zum Zonenende liegen und stöhnen. Im freien Spiel stehen sie nach einem Kampf auf und feiern weiter | Muss | Ergänzung |
| L-BOSS-02 | Security-Chef, Phase 1: Er greift und wirft Fistus. Seine polierte Glatze spiegelt das Laserlicht und blendet | Muss | Ergänzung |
| L-BOSS-03 | Security-Chef, Phase 2: Er trinkt einen riesigen Eiweißshake und wird schneller. Klaut man ihm den Shake vorher, bleibt er langsam. Fistus kann den Shake selbst trinken, er heilt etwas | Muss | Ergänzung |
| L-BOSS-04 | Security-Chef, Phase 3: Das Tanktop reißt, darunter ist ein Tattoo „Mutti". Er heult und schlägt blind um sich | Muss | Ergänzung |
| L-BOSS-10 | Der Kampf gegen den Security-Chef ist eine reine Prügelei: Er ist jederzeit verwundbar, hält aber sehr viel aus und schlägt hart. Einen besonderen Trick braucht man nicht | Muss | Ergänzung |
| L-BOSS-05 | Der DJ ist ein arroganter Mochtegern-Star: Mitte 40, dicker Bauch, Vokuhila, Sonnenbrille im Dunkeln. Er spricht von sich in der dritten Person, nennt seine Musik „Kunst" und war angeblich mal auf Ibiza | Muss | Kernidee |
| L-BOSS-06 | DJ, Phase 1: Prügelei auf der Bühne. Er kommt mit dem Mikrofonständer vom Pult und wirft Schallplatten. Nach jedem dritten Schlag posiert er eitel fürs Publikum und ist offen. Die Platten lassen sich mit der Faust zurückhauen | Muss | Kernidee |
| L-BOSS-07 | DJ, Phase 2: Er nimmt ständig Drogen vom Pult und bekommt dieselben Effekte wie Fistus. Man sieht ihm jede Droge an: Kokain macht ihn schnell, Schnaps torkelig, auf Pilzen schlägt er in die Luft. Man kann ihm das Zeug vorher wegschnappen und selbst nehmen. Ist das Pult leer oder verbrannt, bleibt er nüchtern und schwächer | Muss | Kernidee |
| L-BOSS-08 | DJ, Phase 3: Gemeinsamer Trip. Udo kippt seinen geheimen Vorrat in die Nebelmaschine, und beide atmen den bunten Nebel ein. Das passiert immer, auch wenn das Pult leer ist. Die Bühne löst sich auf, am Himmel hängt ein riesiger DJ-Kopf, die Menge hat Fistus' Gesicht, Krawatte und Messer reden durcheinander, die Musik ist völlig verzerrt. Drei Udos greifen an. Zwei tun nicht weh und zerplatzen beim Treffer zu Konfetti, Bier und Essen, das sofort heilt. Sie tauchen neu auf, bis Udo keine Kraft mehr hat. Oben steht Udos Leben, es beginnt bei der Hälfte und sinkt. Der dritte hält stand und schlägt hart zurück. Der Riesenkopf ist Kulisse, lästert und spuckt Schallplatten, die nicht wehtun | Muss | Kernidee |
| L-BOSS-09 | Udos Leiste läuft in Phase 3 garantiert leer, der Amoklauf ist der Schlussschlag. Auch wer nur draufhaut, gewinnt mit halbem Leben. Nach der Szene am Anfang bekommt Fistus 10 Leben. Verliert er im Trip, beginnt er direkt davor wieder. Dann folgt ein harter Schnitt in die Wirklichkeit: Der DJ liegt längst besoffen am Boden, und Fistus hat die ganze Zeit auf dessen Pappaufsteller eingeprügelt. Während des Trips gibt es keinen Blackout, kein Kotzen und keinen Entzug | Muss | Ergänzung |

### Das Ende

| ID | Anforderung | Priorität | Herkunft |
|---|---|---|---|
| L-ENDE-05 | Fistus' Lied ist auf einer der Platten, mit denen Udo im Kampf geworfen hat. Fistus hebt zufällig genau diese vom Bühnenboden auf | Muss | Ergänzung |
| L-ENDE-01 | Fistus legt sein Lied auf. Hinter dem Pult liegt der ganze Saal: Halle, Empore, Bar, Technik, Laser, in jeder Ebene feiern Leute. Dann steigt er aufs Pult und springt in die Mitte der Menge. 30 Sekunden tanzt er in Außenansicht, auch von vorn und nah, der Spieler steuert ihn, die Tasten stehen da. Gehen, Trinken, Essen, Rauchen, Pinkeln und Beleidigen gehen weiter, Schläge sind echt, alle lachen, keiner nimmt Schaden. Es gibt keinen Entzug, kein Kotzen, keinen Blackout und keine Punkte. Eine Karaoke-Zeile mit hüpfendem Ball zeigt sein Gegröle. Die Besiegten feiern mit Verband mit, die Toten hängen mit Partyhütchen in der Polonaise. Danach fährt die Kamera ohne Schnitt in seinen Kopf, das freie Spiel beginnt | Muss | Ergänzung |
| L-ENDE-04 | Über der Bühne hängt das ganze Spiel über ein Neonschild „UDOPIA". Nach dem Sieg über den DJ, noch vor dem Lied, kracht das ganze Schild herunter, und Fistus schmiert „Fistus  fest" an die leere Wand, mit Ketchup und Senf vom vergammelten Buffet: bewusst klein geschrieben, mit zwei Leerzeichen, vercrackt und unordentlich. So entsteht der Spieltitel erst am Schluss | Muss | Ergänzung |
| L-ENDE-02 | Nach 90 Sekunden freiem Spiel steht „Weitermachen" da, bis der Spieler die Taste eine Sekunde hält. Dann kommt der Schlussgag: Die Menge will mehr, Fistus kennt nur ein Lied und spielt es immer wieder. Beim fünften Mal stöhnen alle. Der Security-Chef trägt ihn hinaus und wirft ihn in den Müllcontainer. Blackout | Muss | Ergänzung |
| L-ENDE-03 | Im Schwarz laufen Partyfotos, Urkunde, Bon und Abspann, zusammen rund 60 Sekunden, davon Namen und Lizenzen höchstens 12. Dahinter feiert der Club gedämpft weiter. Punkte und Zahlen stehen ab „Weitermachen" fest. Leertaste halten überspringt | Muss | Ergänzung |
| L-ENDE-06 | Danach wacht Fistus in der Chill-Ecke auf. Harry und der Mann im Bananenkostüm sitzen da, rauchen, trinken und reichen ihm etwas, auch wenn sie vorher tot oder K. o. waren. 10 bis 15 Sekunden, überspringbar | Muss | Ergänzung |
| L-ENDE-07 | Danach spielt man ohne Ende weiter: Vorplatz, Club mit Bühne und Backstage, alle Türen offen, in beide Richtungen. Statt Zielen gibt es freiwillige Vorschläge, Einzelkämpfe höchstens alle fünf Minuten | Muss | Ergänzung |
| L-ENDE-08 | Kai, Jannik, Albrecht und Udo feiern mit. Beim dritten Ärger kommt ein Banner „FISTUS gegen …" mit „Aufs Maul" und „Weiter feiern", bedient mit A, B oder einer Faust als Mauszeiger. Der Kampf nutzt die bekannten Phasen, Udo ohne Trip, und ändert am Fortschritt nichts | Muss | Ergänzung |

## 3. Klauen

| ID | Anforderung | Priorität | Herkunft |
|---|---|---|---|
| L-KLAU-01 | Alkohol und Drogen lassen sich von Tischen klauen. Die Tische füllen sich langsam nach, Bier geht nie ganz aus | Muss | Kernidee |
| L-KLAU-02 | Gäste lassen sich schlagen, um ihnen ihre Sachen abzunehmen | Muss | Kernidee |
| L-KLAU-03 | Es gibt kein Inventar. Fistus hält höchstens eine Sache in der Hand und konsumiert sie, wann er will | Muss | Kernidee |
| L-KLAU-04 | Nimmt er sich etwas Neues, lässt er die aktuelle Sache fallen | Muss | Kernidee |
| L-KLAU-05 | Er kann Gästen ihre Sachen direkt aus der Hand reißen oder sie schlagen. Schon ein Treffer lässt die Sache fallen, Fistus fängt sie oder hebt sie auf | Muss | Kernidee |
| L-KLAU-06 | Flaschen, Dosen und Becher lassen sich auch werfen und zum Zuschlagen nutzen. Leere Flaschen bleiben dafür in der Hand. Der Schlag mit der Flasche geht erst nach seiner Freischaltung, vorher schlägt Fistus nur mit der anderen Faust zu. Beim Zuschlagen mit voller Flasche spritzt der Inhalt heraus | Muss | Ergänzung |
| L-KLAU-07 | Erwischte Gäste reagieren je nach Typ: Manche meckern nur, manche schlagen sofort zu, Ängstliche rennen weg oder petzen bei der Security | Muss | Ergänzung |

### Weitere asoziale Aktionen

| ID | Anforderung | Priorität | Herkunft |
|---|---|---|---|
| L-ASO-01 | Pinkeln: Nach viel Bier muss Fistus. Ein bisschen geht immer, bei vollem Drang viel mehr. Er kann überall hinpinkeln, Gäste reagieren entsetzt, Gegner rutschen aus. Comic-Stil, zu sehen ist nur der Strahl | Muss | Ergänzung |
| L-ASO-10 | Ignoriert der Spieler den Pinkeldrang, trippelt Fistus erst mit verschränkten Beinen, dann macht er sich in die Hose. Danach hat er eine Weile eine nasse Hose, seine Schritte quatschen, und Gäste weichen angeekelt aus. Fistus: „Warm. Kurz." Auch das bringt Punkte | Muss | Ergänzung |
| L-ASO-02 | Schnorren: Er quatscht Gäste an, zum Beispiel „Haste mal ne Kippe?". Das klappt selten und nervt immer. Klappt es, bekommt er eine Kippe, einen Schluck oder einen Zug am Joint, nie Geld. Wer ablehnt, wird beleidigt | Muss | Ergänzung |
| L-ASO-11 | Beleidigen: eigene Taste, jederzeit und gegen jeden. Gäste reagieren nach ihrer Art: meckern, zuschlagen oder heulend wegrennen. Das bringt Punkte und zählt als Schandtat. Im Kampf beleidigt Fistus zusätzlich von selbst. Seine Anmachen (L-HUMOR-02) kommen zufällig beim Schnorren | Muss | Ergänzung |
| L-ASO-03 | Reste: Er trinkt fremde Reste und Becher mit Kippen drin. Das gibt Pegel, erhöht aber die Chance auf die Kotz-Szene | Muss | Ergänzung |
| L-ASO-04 | Einrichtung zerstören: Tische umwerfen, Boxen eintreten, Mülleimer umtreten und ein vergammeltes Buffet im Club ruinieren. Das Buffet kann man umwerfen und anpinkeln, aber nicht essen. Zerstörung lenkt Gäste ab | Muss | Ergänzung |
| L-ASO-05 | Wer K. o. oder tot am Boden liegt, lässt sich anpinkeln, ausziehen und beklauen, aber nicht weiter verletzen oder töten | Muss | Kernidee |
| L-ASO-06 | Ausziehen nimmt Bewusstlosen Oberteil, Hose oder Rock und Schuhe, dazu auffällige Teile. Darunter ist immer normale oder peinliche Unterwäsche in mindestens acht Arten, die Brust, Schritt und Po ganz bedeckt: komisch, nie sexuell. Ausgenommen sind Bosse, Blondie, Maria und Udo. Fistus zerrt Stück für Stück, je Kleidungsart anders, die Kleidung bleibt als Haufen liegen. Wer aufwacht, bedeckt sich und rennt weg. Auffällige Teile (L-ASO-12) zieht Fistus selbst an. Sie sind im Spiegel, in Zwischenszenen und am Ende zu sehen, bringen Punkte, aber keine Vorteile im Kampf. Er trägt je Körperstelle höchstens ein Teil. Einzige Ausnahme ist die Verkleidung als Udo (L-BACK-03), sie täuscht Leute im Backstage. | Muss | Ergänzung |
| L-ASO-07 | Feuer legen: Fistus schnippt eine brennende Zigarette oder einen Joint weg oder tritt die Pyrotechnik auf der Bühne um | Muss | Kernidee |
| L-ASO-08 | Zigaretten bekommt er durch Schnorren oder aus Aschenbechern. Zigarette und Joint stecken im Mund und belegen die Hand nicht. Nach Cannabis bleibt der Joint im Mund, bis er ihn wegschnippt. Zigaretten haben sonst keine Wirkung und beenden keinen Entzug. In Zwischenszenen und im Menü hat er immer einen Joint im Mund | Muss | Ergänzung |
| L-ASO-09 | Brennbar sind einzelne Dinge in allen Zonen: Mülleimer, Vorhänge, Sofa, Theke, Kisten, DJ-Pult. Sie brennen etwa 30 Sekunden und verletzen jeden, der hineingerät. Gäste rennen schreiend weg, im Club kommt die Security mit Feuerlöscher. Danach bleibt alles verrußt. Feuer springt nicht über, das Gebäude brennt nicht ab. Wer durch Feuer umfällt, ist nur K. o. | Muss | Ergänzung |
| L-ASO-12 | Fistus kann die Teile aus der Tabelle „Auffällige Kleidung" tragen | Muss | Ergänzung |
| L-ASO-13 | Pinkelt Fistus ausnahmsweise in ein Klo oder Pinkelbecken, steht da nur „+0 Bestimmungsgemäßer Gebrauch" | Muss | Ergänzung |

#### Auffällige Kleidung (L-ASO-12, Muss, Ergänzung)

| Körperstelle | Geklaut | Fundstück nach einem Filmriss (L-BLACK-05) |
|---|---|---|
| Kopf | Hut, Basecap, Fahrradhelm von Bio-Bernd, Headset von Holger, Perücke Nr. 7 | Pylon, Brautschleier |
| Augen | Sonnenbrille | Taucherbrille |
| Hals | Blumenkette, Pulli von Leopold von Schnöselburg | Klobrille |
| Arme | Armbinde „SECURITY", Bändchen von Holger | Schwimmflügel |

### Bewertung

| ID | Anforderung | Priorität | Herkunft |
|---|---|---|---|
| L-PUNKT-01 | Jede Schandtat bringt sofort Asozial-Punkte und blendet einen Text in trockenem Behördendeutsch ein, zum Beispiel „+100 Öffentliches Urinieren" (Liste in A.16) | Muss | Ergänzung |
| L-PUNKT-02 | Am Ende gibt es einen Titel und eine Statistik (A.17). Der Titel besteht aus einem Rang nach Punkten und einem Zusatz nach der Art von Schandtat, die im Vergleich zu einem normalen Durchgang am meisten heraussticht, zum Beispiel „Staatlich geprüfter Vollassi mit Schwerpunkt Wildpinkeln" | Muss | Ergänzung |
| L-PUNKT-03 | Kombi: Wer innerhalb von 8 Sekunden eine andere Schandtat begeht, erhöht den Multiplikator um 1, bis höchstens ×5. Ab der dritten gleichen Tat hintereinander gibt es immer weniger Punkte | Muss | Ergänzung |
| L-PUNKT-04 | Das Spiel macht im Hintergrund automatisch Bilder von Schandtaten. Am Ende laufen etwa acht davon als verwackelte, geblitzte Handyfotos mit fiesen Kommentaren (A.17). So sieht jeder Durchgang anders aus | Muss | Ergänzung |

## 4. Pegel, Wahnsinn und Kampf

| ID | Anforderung | Priorität | Herkunft |
|---|---|---|---|
| L-WERT-01 | Der Pegel steigt und fällt und bestimmt die Stärke. Alkohol hebt ihn stark, jede Droge etwas | Muss | Ergänzung |
| L-WERT-02 | Der Wahnsinn steigt im Spielverlauf nur an. Er schaltet Angriffe dauerhaft frei, löst die Messer-Szene aus und verstärkt Aussehen, Paranoia und Halluzinationen | Muss | Ergänzung |
| L-WERT-03 | Der Wahnsinn steigt durch Taten, Drogen und Alkohol, nicht durch bloßen Spielfortschritt | Muss | Kernidee |
| L-WERT-04 | Fistus hat eine eigene Lebensanzeige, getrennt vom Pegel. Leben kommt nie von allein zurück | Muss | Ergänzung |
| L-WERT-05 | Geheilt wird nur durch Bier und ein paar räudige Essensreste, beides jeweils ein bisschen: angebissene Pizza vom Boden, Döner aus dem Mülleimer, kalte Pommes und Bratwurst mit Schuhabdruck. Dazu liegen in jeder Zone sechs weitere, in Zone 4 drei räudige Gerichte an zufälligen, unmöglichen, aber gut sichtbaren Orten, zum Beispiel eine Gurke in der Socke auf einem Verkehrshütchen. Sie wechseln den Ort. Einzige Ausnahme ist der Shake des Security-Chefs (L-BOSS-03). Normales Essen gibt es nicht zu essen | Muss | Kernidee |
| L-WERT-06 | Ohne Nachschub sinkt der Pegel in etwa 3–4 Minuten von fast voll auf 0 %. In Kämpfen sinkt er schneller, durch Kotzen und Pinkeln auf einen Schlag etwas | Muss | Ergänzung |
| L-WERT-07 | Bei 0 % Pegel beginnt der Entzug. Stufe 1: Zittern, Schweiß, graues Bild, Jammern, schwache Schläge. Stufe 2 nach etwa 20 Sekunden: Krämpfe und langsamer Lebensverlust bis zum Zusammenbruch, der als Niederlage zählt. Alles Konsumierbare leuchtet währenddessen. Jeder Schluck Alkohol und jede Droge beendet den Entzug sofort, Essen nicht | Muss | Kernidee |
| L-KAMPF-01 | Zuschlagen geht von Anfang an, ist nüchtern aber schwach | Muss | Kernidee |
| L-KAMPF-02 | Neue Angriffe kommen stufenweise dazu, zum Beispiel Glasflaschen über den Schädel ziehen | Muss | Kernidee |
| L-KAMPF-03 | Gewalt im Comic-Stil mit etwas Blut, bewusst gezeigt. Man sieht, wie Fistus immer mehr durchdreht | Muss | Kernidee |
| L-KAMPF-04 | Angriffe werden in dieser Reihenfolge dauerhaft freigeschaltet: Start Fäuste und Treten, draußen Flasche über den Schädel, Club Kopfnuss und danach Messer, Backstage Gegner packen, werfen und als Keule benutzen, danach den Amoklauf (L-KAMPF-13). Ein Angriff kommt, sobald seine Zone erreicht **und** der Wahnsinn hoch genug ist. Wer früher irre genug ist, muss auf die Zone warten, wer zu brav ist, bekommt ihn später nach. Benommene Gegner lassen sich an den Orten aus L-KAMPF-17 auch schon vorher einmalig zupacken | Muss | Ergänzung |
| L-KAMPF-05 | Steuerung im Nahkampf: kurzer Klick für den leichten, schnellen Schlag, gedrückt halten zum Ausholen für den schweren Schlag, eigene Taste für den Tritt. Der Schlag nutzt immer, was in der Hand ist: leere Hand gleich Faust, Flasche gleich Schlag über den Schädel. Die Kopfnuss hat eine eigene Taste (Standard B), geht mit und ohne Sache in der Hand und macht den Gegner 2 Sekunden lang verwundbar, danach braucht sie 4 Sekunden Pause | Muss | Ergänzung |
| L-KAMPF-14 | Das Messer steckt in der anderen Hand und hat eine eigene Taste zum Zustechen. Fistus kann also gleichzeitig ein Bier halten und stechen | Muss | Ergänzung |
| L-KAMPF-15 | In jeder Zone liegen Schlagwaffen herum, zehn Arten vom Pylon bis zur E-Gitarre. Jede schlägt sich anders, geht irgendwann kaputt und lässt sich werfen | Muss | Ergänzung |
| L-KAMPF-16 | Konter: Tritt Fistus im letzten Moment des gegnerischen Ausholens, bricht der Schlag ab, der Gegner taumelt offen, und der nächste Treffer wird ein Wuchtschlag mit fliegenden Zähnen. Ein ruhiges, gut sichtbares Zeichen kündigt den Moment an, die Krawatte erklärt ihn beim ersten Mal. Jeder Boss hat mindestens einen so markierten Angriff. Im Rausch bleibt der Moment fair. Kein Kampf verlangt einen Konter | Muss | Ergänzung |
| L-KAMPF-17 | Orte als Waffe: Mit einem gepackten Gegner lassen sich Theke, Klo, Box, Fritteuse, Dixi und weitere Dinge benutzen, in jeder Zone mindestens zwei, im ganzen Spiel mindestens acht Arten. Am Ort erscheint die Taste, ein Druck genügt, es folgt eine kurze, eigene, alberne Aktion mit Zeitlupe. Das Ding bleibt sichtbar ramponiert, und es gibt Punkte. Es geht nie grausam zu, und niemand stirbt daran. Bosse lassen sich so nicht erledigen, höchstens kurz ärgern | Muss | Ergänzung |
| L-KAMPF-06 | Kein Blocken. Fistus weicht aus, indem er zur Seite torkelt | Muss | Ergänzung |
| L-KAMPF-07 | Treffer fühlen sich wuchtig an: kurzer Bildstopp, Kamerawackeln, dumpfer Schlag, Gegner taumeln oder fliegen | Muss | Ergänzung |
| L-KAMPF-08 | Die Waffe entscheidet über Leben und Tod. Fäuste, Tritte, Kopfnuss, die heile Flasche, Geworfenes, Mensch als Keule und Amoklauf hauen nur K. o. Diese Figuren wachen nach einer Weile auf und torkeln davon. Zersplitterte Flasche und Messer töten mit dem letzten Treffer. Tote bleiben regungslos liegen | Muss | Kernidee |
| L-KAMPF-09 | ABSTECHEN: Der erste Schlag bricht die heile Flasche auf dem Kopf des Gegners ab, ab dann ist sie als scharfkantige, zersplitterte Waffe erkennbar. Damit sticht Fistus nach vorn zu. Nach drei Stichen ist sie weg | Muss | Kernidee |
| L-KAMPF-10 | Blut als eckige Spritzer, dazu fliegende Zähne und Flecken am Boden, die nach einer Weile verschwinden. Bei Flasche und Messer deutlich mehr. Auf Hemd und Fäusten sammeln sich Blut, Bier und Kotze dauerhaft an. Keine abgetrennten Körperteile | Muss | Ergänzung |
| L-KAMPF-11 | Bei besonders schlimmen Treffern, zum Beispiel einem Messerstich in den Hals, kommt zufällig eine maßlos übertriebene Animation. Fest eingeplant ist der Rasensprenger: Blut spritzt im Kreis mit dem Geräusch eines Rasensprengers, Umstehende spannen Regenschirme auf. Zweite Animation ist der Luftballon: Der Getroffene zischt wie ein losgelassener Luftballon durch den Raum. Erst danach rennen die Zeugen weg (L-GAST-08). Bei Figuren, die nur K. o. gehen, kommt keine von beiden | Muss | Kernidee |
| L-KAMPF-12 | Lernt Fistus einen neuen Angriff, kommt in der nächsten ruhigen Sekunde ein Kurzfilm von rund 5 Sekunden im Look des Spiels, mit eigenem Musikstoß: Anlauf, Tat und ein Standbild mit „SKILL FREIGESCHALTET", Name (A.14), Taste und einem Satz Erklärung. Er lässt sich ab dem ersten Mal überspringen, danach ist Fistus 1 Sekunde unverwundbar. Nie mitten in einem Bosskampf, Zwischenkampf oder einer anderen Szene. Einzige Ausnahme: Fehlt AMOKLAUF beim Übergang in Udos Trip, kommt sein Film genau dort. Der erste Treffer damit ist extra heftig. Das Messer behält seine lange Szene und bekommt nur das Standbild am Schluss | Muss | Ergänzung |
| L-KAMPF-13 | Amoklauf: Treffer und Konsum füllen eine Wut-Anzeige. Ist sie voll, löst der Spieler ihn aus. Fistus ist 12 Sekunden unverwundbar und voll steuerbar, jeder Treffer gibt eine halbe Sekunde dazu, höchstens 18 Sekunden. Vier Aktionen stehen so lange als Leiste im Bild: Zuschlagen, Schleudern, Stampfen und Brüllen. Danach schnauft er 1 Sekunde. Bosse und Zwischengegner nehmen dabei halben Schaden, nur Udos Trip ist davon ausgenommen | Muss | Ergänzung |

## 5. Das Messer

| ID | Anforderung | Priorität | Herkunft |
|---|---|---|---|
| L-MESSER-01 | Fistus trägt das Messer von Anfang an bei sich, bemerkt es aber erst ab einem gewissen Punkt. Danach kann er es dauerhaft benutzen | Muss | Kernidee |
| L-MESSER-02 | Die Entdeckung ist eine eigene Szene mit Musik und wirkt wie ein wunderschöner, romantischer Moment. Der Gag ist der Gegensatz zum Messer | Muss | Kernidee |
| L-MESSER-03 | Ablauf: Mitten im Kampf wird alles langsam und still. Fistus merkt, dass er etwas in der Tasche hat (L-MESSER-06). Die Kamera zeigt ihn von außen und fährt langsam auf sein verliebtes Gesicht zu, Schnitt auf das alte, fleckige Messer in warmem, trübem Kneipenlicht, wieder näher auf sein Gesicht. Die Menge verschwimmt. Genau wenn das Messer erscheint, setzt der Refrain der Ballade ein. Dann reißt die Musik mit einem Kratzen ab: harter Schnitt zurück ins Chaos | Muss | Kernidee |
| L-MESSER-04 | Vorbild ist die Machart des Memes [„Bruce Wayne Zoom-In"](https://knowyourmeme.com/memes/lego-bruce-wayne-zoom-in): Zoom auf ein schlagartig verliebtes Gesicht zu einer 80er-Powerballade. Das Meme soll klar erkennbar sein. Übernommen wird nur die Idee. Die Ballade ist eine eigene Komposition mit großem Synthesizer, hallendem Schlagzeug und dramatischem Refrain. Keine geschützten Songs, Melodien, Liedtexte, Filmbilder oder Figuren, auch nicht leicht abgewandelt. | Muss | Kernidee |
| L-MESSER-05 | Die Szene kommt im Club, mitten in einer Prügelei auf der vollen Tanzfläche und vor dem Security-Chef. Danach ist das Messer sofort nutzbar, schon im Rest der Prügelei | Muss | Ergänzung |
| L-MESSER-06 | Der Spieler greift in der Szene selbst per Taste in die Tasche. Fistus zieht erst Schrott heraus: Pfandbon, benutztes Taschentuch, abgelaufenes Kondom, halbe Frikadelle. Dabei ist nur leise ein Synthesizer zu hören. Erst beim letzten Griff kommt das Messer, und genau dann setzt der Refrain voll ein. Fistus' Sätze aus A.7 laufen als Textblasen über dem Refrain. Dauer etwa 30 Sekunden | Muss | Ergänzung |
| L-MESSER-07 | Fistus nennt das Messer „Blondie" und behandelt es bis zum Ende wie seine große Liebe. Ist es blutig, kommen selten dezente Anspielungen (A.7) | Muss | Kernidee |
| L-MESSER-08 | Im Refrain spielt nur die Melodie: kein Gesang, kein Gebrabbel, kein Liedtext im Bild. Die Szene ist ein Film im Look des Spiels: dieselben Figuren, Farben und Stoffe mit sichtbaren Facetten, je nach Nähe zwei- bis viermal so fein wie im Spiel, vor allem in Bewegung, Mimik, Blick und Fingern. Fistus sieht darin genau so aus wie gerade im Spiel (Wahnsinnsstufe, Kleidung, Flecken). Keine glatte Haut, keine Poren, kein Filmkorn, kein Glanz über den Werten des Spiels. Hinter ihm steht die Prügelei mitten im Schlag still. Das Messer ist kantig und hat zeitweise Augen und einen Mund, beide bewegen sich, und es schaut Fistus an. Es bleibt dabei stumm. Die Szene lässt sich ab dem ersten Mal durch Halten der Leertaste überspringen | Muss | Ergänzung |
| L-MESSER-09 | Das Messer spricht nur ein einziges Mal, auf dem Trip in Phase 3 des Endkampfs (L-BOSS-08), in rosa Textblasen. Ausgerechnet das Messer ist dabei völlig vernünftig, und die Krawatte rastet darüber aus | Muss | Ergänzung |

## 6. Substanzen und Wahnsinn

| ID | Anforderung | Priorität | Herkunft |
|---|---|---|---|
| L-SUBST-01 | Es gibt Bier, Schnaps, Cannabis, Kokain, Mushrooms und bunte Pillen | Muss | Kernidee |
| L-SUBST-02 | Jede Substanz hat einen eigenen Sichteffekt sowie einen spielerischen Vor- und Nachteil | Muss | Kernidee |
| L-SUBST-03 | Zu viel auf einmal führt zum kurzen Blackout. Fistus wacht an einem absurden Ort auf, der Pegel ist gesunken | Muss | Kernidee |
| L-SUBST-04 | Steigt der Pegel über 100 %, schäumt das Bierglas 12,5 Sekunden über. Ein großer Kasten mit Uhr und Taste zeigt, was jetzt hilft. In dieser Zeit kann sich Fistus per Taste den Finger in den Hals stecken und kotzen, dann ist er gerettet. Das geht auch sonst jederzeit. Sonst kommt der Blackout | Muss | Ergänzung |
| L-SUBST-05 | Blackout im Bosskampf oder in der großen Prügelei: Fistus wacht an einem absurden Ort in der Zone auf und muss zurück. Die Gegner haben sich etwas erholt | Muss | Ergänzung |
| L-SUBST-06 | Effekte mehrerer Substanzen überlagern sich. Dazu gibt es besondere Mischungen mit eigenem Namen und Gag-Effekt. Jede Mischung löst einmal aus und braucht danach etwa eine Minute Pause | Muss | Ergänzung |
| L-SUBST-07 | Kotz-Szene: Ab einem bestimmten Pegelstand in Prozent kommt gelegentlich und zufällig eine Szene, in der man sieht, wie Fistus auf den Boden kotzt und dabei laute Geräusche macht | Muss | Kernidee |
| L-SUBST-08 | Kotz-Szene im Detail: ab 70 % Pegel zufällig, 3–4 Sekunden von außen gezeigt, laut. Der Pegel sinkt etwas, Gäste weichen zurück, Gegner rutschen auf der Pfütze aus. Fistus nimmt dabei keinen Schaden | Muss | Ergänzung |
| L-SUBST-09 | Die Substanzen werden nach und nach härter. Draußen: Bier, Schnaps, Cannabis, Pilze nur vom Öko. Im Club kommen Kokain und bunte Pillen dazu, Pilze sind dort selten. Auf den Tischen liegt nur, was es in der Zone gibt. Im Backstage gibt es alles in Massen, auf der Bühne den Vorrat des DJs | Muss | Ergänzung |
| L-WAHN-01 | Leichte Paranoia und schizophrenieartige Effekte in Bild und Ton, zum Beispiel Stimmen, Halluzinationen und das Gefühl, verfolgt zu werden | Muss | Kernidee |
| L-WAHN-02 | Der Wahnsinn hat vier Stufen (Tabelle unten). Halluzinationen kommen immer nur kurz und zwischendurch, das Spiel bleibt jederzeit spielbar. Eingebildete Gegner können nicht verletzen | Muss | Ergänzung |
| L-WAHN-03 | Halluzination „Gäste mit Fistus' Gesicht": Plötzlich tragen alle Umstehenden sein irres Grinsen und starren ihn an. Nach einem Blinzeln ist alles normal | Muss | Ergänzung |
| L-WAHN-04 | Halluzination „Beleidigte Gegenstände": Pinkelbecken, Mülleimer, Zapfhahn und Ähnliches reden mit ihm und sind beleidigt („Zielen kannst du auch nicht.") | Muss | Ergänzung |
| L-WAHN-05 | Verfolgungswahn: Schritte dicht hinter ihm, die stoppen, wenn er stehen bleibt. Köpfe drehen sich gleichzeitig zu ihm, sobald er wegschaut. Geflüster aus der falschen Richtung. Stimmen sind unverständliches Zischen, der Text steht in einer Textblase | Muss | Ergänzung |
| L-WAHN-06 | Gestalten, die nicht da sind (ab Stufe 3): Ein zweiter Fistus steht in der Menge, winkt fröhlich und prostet ihm zu. Ein Gast ohne Gesicht dreht seinen glatten Kopf immer zu Fistus. Geht er hin, sind sie weg | Muss | Ergänzung |
| L-WAHN-07 | In Stufe 4 kommen alle früheren Erscheinungen häufiger. Dazu greifen eingebildete Gegner an. Sie tun nicht weh und zerplatzen beim ersten Treffer zu Konfetti | Muss | Ergänzung |

### Stufen des Wahnsinns (L-WAHN-02, Muss, Ergänzung)

| Stufe | Was man sieht und hört | Aussehen von Fistus | Angriff ab dieser Stufe |
|---|---|---|---|
| 1 Angetrunken, ab dem ersten Bier | Krawatte spricht, Augen im Hintergrund folgen ihm | wie auf Bild 2, aber mit roter Krawatte: müde Augen, leichte Augenringe, zerknittertes Hemd mit ersten leichten Flecken, alle Zähne | Flasche, nach etwa drei Schandtaten draußen |
| 2 Auffällig | Stimmen tuscheln seinen Namen, Schatten im Augenwinkel, Gegenstände antworten | gerötete Augen, dunklere Augenringe, rote Nase, Stoppeln, erste Zahnlücke, deutliche Flecken auf dem Hemd | Kopfnuss |
| 3 Irre | Gestalten, die nicht da sind, falsche Gesichter, Wände bewegen sich, Musik verzerrt | blutunterlaufene Augen, lila Augenringe, weißes Pulver unter der Nase, mehrere Zahnlücken, zerzauste Haare | Messer, danach Packen, Werfen und Keule, im Backstage der Amoklauf |
| 4 Völlig durch | Echtes und Eingebildetes sind kaum zu unterscheiden | voller Zustand von Bild 1 mit irrem Grinsen und völlig versautem Hemd | kein weiterer |

Die Angriffe kommen nach L-KAMPF-04 zusätzlich erst in ihrer Zone. Stufe 4 wird spätestens durch die Treffer im DJ-Kampf erreicht.

### Blackout (L-SUBST-03 bis 05)

| ID | Anforderung | Priorität | Herkunft |
|---|---|---|---|
| L-BLACK-01 | Aufwach-Orte draußen: im umgekippten Dixi-Klo oder zugedeckt im Lastenrad des Ökos, der ihm gerade etwas über Hafermilch erzählt | Muss | Ergänzung |
| L-BLACK-02 | Aufwach-Orte im Club: an der Discokugel hängend, die sich langsam dreht, oder schlafend im Arm des Bärtigen auf dem Sofa | Muss | Ergänzung |
| L-BLACK-03 | Aufwach-Orte im Backstage: zusammengefaltet im Plattenkoffer des DJs oder mit dem Kopf durch das Riesenporträt des DJs gesteckt | Muss | Ergänzung |
| L-BLACK-04 | Aufwach-Orte auf der Bühne: in der Basstrommel, auf der gerade jemand spielt, oder in den Vorhang eingerollt über der Bühne | Muss | Ergänzung |
| L-BLACK-05 | Fistus trägt nach dem Aufwachen ein zufälliges Fundstück: Pylon als Hut, Brautschleier, Taucherbrille, Klobrille um den Hals oder Schwimmflügel. Es verhält sich wie geklaute Kleidung (L-ASO-12) | Muss | Ergänzung |
| L-BLACK-06 | Eine Texttafel sagt, was er angeblich getan hat, zum Beispiel „Du hast jemandem einen Heiratsantrag gemacht. Er hat Ja gesagt." Die Aufwach-Orte funktionieren auch, wenn die Figur dort schon tot ist | Muss | Ergänzung |

### Wirkung der Substanzen (L-SUBST-02, Muss, Ergänzung)

| Substanz | Dauer | Vorteil | Nachteil | Bild | Ton |
|---|---|---|---|---|---|
| Bier | lang | etwas Pegel, heilt ein wenig | Rülpser verraten Fistus | leichtes Schwanken | Gluckern, Rülpsen |
| Schnaps | mittel | viel Pegel, härtere Schläge | torkelt, zielt schlecht | Doppelbild, starkes Schwanken | dumpf, Husten |
| Cannabis | mittel | steckt mehr ein, Gegner wirken langsamer | läuft und schlägt selbst langsamer | grüner Dunst, träge Farben | tief, hallend, Kichern |
| Kokain | kurz | rennt und schlägt viel schneller | danach Absturz: kurz schwach, mehr Paranoia | grell, scharf, Tunnelblick | Herzrasen, Schniefen |
| Mushrooms | lang | Beute und Schwachstellen leuchten | Schein-Gegner tauchen auf | Wände atmen, Regenbogenfarben | verzerrte Musik |
| Bunte Pillen | kurz | Zufall, siehe unten | Zufall, siehe unten | Neon, Lichtspuren | treibender Bass |

Bunte Pillen wirken jedes Mal rein zufällig: Superkraft, riesige Fäuste, Mondschwerkraft, vertauschte Steuerung oder alle Gäste mit Riesenköpfen.

### Besondere Mischungen (L-SUBST-06, Muss, Ergänzung)

| Name | Mischung | Effekt |
|---|---|---|
| Raketentreibstoff | Schnaps + Kokain | Treffer schleudern Gegner quer durch den Raum, Fistus rutscht dabei selbst weg |
| Rülpsbombe | Bier + Schnaps | Ein gewaltiger Rülpser wirft alle Umstehenden um, auch die Freundlichen |
| Stammtischphilosoph | Cannabis + Mushrooms | Gegner bleiben kurz stehen und hören sich Fistus' Lebensweisheiten an |
| Wackelkontakt | Kokain + Cannabis | Die Zeit springt ständig zwischen Zeitlupe und Zeitraffer |

## 7. Darstellung

| ID | Anforderung | Priorität | Herkunft |
|---|---|---|---|
| L-DARST-01 | First Person. Fistus ist in Spiegeln, Zwischenszenen, im Menü und beim Tanz auf der Schlussparty von außen zu sehen, danach geht es in der Ich-Sicht weiter | Muss | Kernidee |
| L-DARST-02 | Sprache Deutsch, kein Dialekt. Mit steigendem Pegel wird sie verwaschener, ab und zu mit Einwürfen wie \*rülps\* oder \*würg\*. Der Witz bleibt immer verständlich. Nur die Antworten bei der Türprüfung werden bei hohem Pegel fast unlesbar | Muss | Kernidee |
| L-DARST-03 | Sprüche als Textblasen und verständlich gesprochen, jede Figur mit eigener Stimme: Männer natürlich tief, Frauen höher, die Türsteher tief, Spitzer tief, grummelig und rau. Dazu Grunzen, Stöhnen und Rülpsen. Fehlt zu einem Satz die Aufnahme, brabbelt die Figur. Alle Stimmen sind per Programm erzeugt und frei erfunden, jede Datei lässt sich ohne weitere Änderung ersetzen | Muss | Kernidee |
| L-DARST-04 | Steuerung mit Maus und Tastatur | Muss | Ergänzung |
| L-DARST-05 | Anzeigen: unten in der Mitte ein großes, rundes Porträt von Fistus, das blutet, schielt und mit dem Wahnsinn verfällt. Links seine Leber als Lebensanzeige, sie wird immer schwärzer. Rechts ein Bierglas, das sich mit dem Pegel füllt und bei Blackout-Gefahr überschäumt. Der Wahnsinn ist ein Ring um das Porträt mit vier Stufen, der sich füllt, dazu sieht man ihn am Gesicht. Jeder Aufstieg ist ein deutlicher Moment. Dazu kommen eine volle Blase bei Pinkeldrang und Dampf aus den Ohren des Porträts als Wut-Anzeige. Punkte und Kombi stehen oben rechts. Bei Bossen kommt oben in der Mitte eine Lebensleiste mit Namen dazu. Tasten stehen überall als gezeichnete Kappen, Maustasten als Maus | Muss | Ergänzung |
| L-DARST-07 | Übersichtskarte: Fistus zieht auf Tastendruck (Standard M) einen vollgekritzelten Bierdeckel hervor. Darauf stehen Räume, der eigene Standort mit Blickrichtung, das Ziel und Entdecktes, Unbekanntes bleibt leer. Er kann damit gehen, im Kampf steckt er ihn weg | Muss | Ergänzung |
| L-DARST-08 | Konsum in der Ich-Sicht: Die Sache bleibt immer im Bild, und jede Substanz hat ihre eigene Bewegung mit sichtbarem Verbrauch. Bier und Schnaps sind in jedem Moment sofort zu unterscheiden | Muss | Ergänzung |
| L-DARST-06 | Aktionen des Spielers: gehen, rennen, schlagen, treten, Kopfnuss, ausweichen, zustechen, packen, Amoklauf auslösen und darin zuschlagen, schleudern, stampfen und brüllen, nehmen und benutzen (auch klauen, ausziehen, durchsuchen), konsumieren, werfen, pinkeln, beleidigen, schnorren, nach dem Lied fragen, Übersichtskarte ansehen, Zigarette oder Joint wegschnippen, Finger in den Hals, tanzen (nur auf der Schlussparty), als Udo herumkommandieren und Durchsagen machen (Benutzen, dann Antwort 1 bis 3), kontern (Treten im letzten Moment des Ausholens). Springen gibt es nicht, bei Mondschwerkraft werden seine Schritte zu hohen Hüpfern | Muss | Ergänzung |

### Start und Menüs

| ID | Anforderung | Priorität | Herkunft |
|---|---|---|---|
| L-MENU-01 | Warnhinweis beim Start: „Dieses Spiel enthält flackerndes Licht, das epileptische Anfälle auslösen kann, dazu Drogen, Gewalt und Blut. Ab 18." Darunter klein: „Bitte nichts davon nachmachen. Fistus geht es nicht gut." Beim ersten Start muss man ihn bestätigen, danach steht er 3 Sekunden | Muss | Ergänzung |
| L-MENU-02 | Hauptmenü: Fistus liegt völlig weggetreten auf dem Sofa in der Chill-Ecke, regungslos mit aufgerissenen Augen, rundherum alles voller Drogen, dahinter Party und das normale Logo „Fistus Fest". Nur der Joint qualmt. Etwa alle 20 Sekunden zeigt ein Rülpser oder ein zuckendes Auge, dass er lebt, eine Fliege krabbelt über sein Gesicht | Muss | Kernidee |
| L-MENU-03 | Menüpunkte: „Weitersaufen" (nur mit Spielstand), „Neu anfangen" (fragt nach, bevor der Spielstand überschrieben wird), „Einstellungen", „Nach Hause gehen" (Beenden). Es gibt einen Spielstand. Nach dem Ende heißt „Weitersaufen" „Weiterfeiern". Dazu kommt „Lizenzen" mit allen Quellen | Muss | Ergänzung |
| L-MENU-04 | Pausenmenü: „Weitersaufen", „Zone neu starten", „Einstellungen", „Aufgeben" (Hauptmenü) | Muss | Ergänzung |
| L-MENU-05 | Einstellungen: Lautstärke von Musik und Geräuschen, Mausempfindlichkeit, Tastenbelegung, Grafikstufe, Auflösung, Vollbild oder Fenster, auch ein maximiertes Fenster mit sichtbarer Taskleiste. Erreichbar im Haupt- und im Pausenmenü | Muss | Ergänzung |
| L-MENU-06 | Ein Schwierigkeitsgrad für alle. Wer dreimal am selben Boss oder in der großen Prügelei verliert, findet vorher mehr Bier: einen Kasten mit dem Zettel „Aus Mitleid". Die Krawatte macht sich darüber lustig | Muss | Ergänzung |
| L-MENU-07 | Alle Spieltasten lassen sich im Menü ändern. Ein Knopf stellt die Standardbelegung wieder her. Überall im Spiel steht eine Taste als gezeichnete Kappe, Maustasten als kleine Maus, und jede Änderung ist sofort zu sehen. Niemand kann sich dabei aussperren: Doppelte oder fehlende Tasten sind nicht möglich, das Menü bleibt immer bedienbar, und kaputte Einstellungen setzen sich von selbst auf Standard zurück | Muss | Ergänzung |
| L-MENU-08 | Ladebildschirm: Ein Bierglas füllt sich, dazu steht ein zufälliger Spruch | Muss | Ergänzung |
| L-MENU-09 | Wer das Ende gesehen hat, darf sich im Hauptmenü eine Zone aussuchen. Mit einem Stand aus dem freien Spiel ist das ein Sprung an den Ort, dabei geht nichts verloren | Muss | Ergänzung |

### Musik

| ID | Anforderung | Priorität | Herkunft |
|---|---|---|---|
| L-MUSIK-01 | Draußen dröhnt nur dumpfer Bass durch die Wand. Im Club läuft treibender, eintöniger Techno, den Udo per Durchsage als Kunst lobt (verzerrtes Gebrabbel plus Textblase) und der in Kämpfen schneller wird | Muss | Ergänzung |
| L-MUSIK-02 | Im Backstage läuft gedämpfte Clubmusik, dazu billiger Fahrstuhl-Jazz. Auf der Bühne läuft Udos bombastisches Eigenlob-Stück | Muss | Ergänzung |
| L-MUSIK-03 | Der Can-Can am Ende soll dagegen wie eine Erlösung wirken. Er ist vorher nie zu hören, auch nicht als Andeutung. | Muss | Ergänzung |

## 8. Grafikstil

Vorlagen: [Bild 1](referenz/bild1_rot.png) (zugleich Titelbild des Spiels, für den Steam-Shop gilt L-TECH-07) und [Bild 2](referenz/bild2_blau.png) (nur Stilvorlage). Die Spielgrafik kommt beiden so nahe wie möglich. Abweichungen bei Gesichtern und Details sind in Ordnung.

| ID | Anforderung | Priorität | Herkunft |
|---|---|---|---|
| L-GRAFIK-01 | Low-Poly mit sichtbaren Kanten: klare, eckige Flächen, klare Umrisse, ausdrucksstarke Gesichter. Seit 0.3.0 mit rund viermal so viel gestaltetem Detail: Falten, Nähte, Knöpfe, Finger, Zähne, Fugen, Kabel, Schrauben. Mehr Form, nicht dieselbe Form feiner unterteilt, und ohne Texturen auf Haut und Kleidung. Filmszenen sehen genauso aus, nur feiner | Muss | Kernidee |
| L-GRAFIK-02 | Aus Bild 1: der Zustand von Fistus, die rote Krawatte und die dichte Party-Stimmung | Muss | Kernidee |
| L-GRAFIK-03 | Fistus in der Endstufe (Wahnsinn Stufe 4): braune, zerzauste Haare, dicke Augenbrauen, blutunterlaufene Augen mit lila Augenringen, rote Nase, weißes Pulver unter der Nase, Bartstoppeln, Zahnlücken, irres Grinsen, Joint im Mund. Fleckiges weißes Hemd mit hochgekrempelten Ärmeln, lockere rote Krawatte, dunkle Hose, große kantige Fäuste. Er sieht bewusst zerrissen und zugedröhnt aus. Am Anfang ist er nur schmuddelig und verfällt in vier Stufen bis hierhin, siehe Stufen des Wahnsinns | Muss | Kernidee |
| L-GRAFIK-09 | Warum Fistus Hemd und Krawatte trägt, wird im Spiel nie erklärt | Muss | Kernidee |
| L-GRAFIK-04 | Umgebung, in allen Zonen gleich dicht gestaltet: lila und pinkes Licht mit Türkis, warme gelbe Lichtinseln, Discokugel, Laser, Lichterketten, Lautsprechertürme, DJ-Pult, Sofa, Bierfass | Muss | Kernidee |
| L-GRAFIK-05 | Auf den Tischen: rote Becher, Flaschen, Dosen, Bong, Tütchen, Pillen, Pulver, Pilze, Aschenbecher | Muss | Kernidee |
| L-GRAFIK-06 | Figuren: Gast im bunten Hawaiihemd, der umgehauen wird und seinen Becher verliert (im Spiel nur draußen, auf den Bildern im Club), jubelnde Menge, prügelnde Gäste, schlafender bärtiger Gast im Kapuzenpulli, K.-o.-Gegangene am Boden, DJ am Pult | Muss | Kernidee |
| L-GRAFIK-07 | Der Security-Chef ist ein riesiger glatzköpfiger Muskelmann im dunklen Tanktop | Muss | Kernidee |
| L-GRAFIK-08 | Logo: eckige, rissige cremefarbene Buchstaben mit dickem dunkellila Rand, leicht gekippt | Muss | Kernidee |
| L-GRAFIK-10 | Die übrigen Figuren sehen aus wie in der Tabelle „Aussehen der Figuren" | Muss | Ergänzung |

### Aussehen der Figuren (L-GRAFIK-10, Muss, Ergänzung)

| Figur | Aussehen |
|---|---|
| Jannik | über zwei Meter groß, breit, Bürstenschnitt, schwarze Bomberjacke |
| Kai | klein und dürr, Gelfrisur, dieselbe Jacke, aber viel zu groß |
| Albrecht | riesiger Muskelmann mit Glatze, dunkles Tanktop, darunter das Tattoo „Mutti" |
| DJ Udo | Mitte 40, dicker Bauch, Vokuhila, Sonnenbrille, Glitzerhemd offen bis zum Bauch, Goldkette mit „UDO", weiße Hose |
| Gast im Hawaiihemd | buntes Hemd mit Blüten, darunter ein Unterhemd, kurze Khakihose, Turnschuhe |
| Bio-Bernd | Dutt, Strickpulli, Jutebeutel, Fahrradhelm, selbst gemalte Buttons |
| Greta Grün | erwachsen, typisch schwedisch: blonde Zöpfe, blaue Latzhose, gelbes Oberteil, selbst gemalte Buttons, Megafon |
| Leopold von Schnöselburg | rosa Poloshirt mit hochgestelltem Kragen, Pulli über den Schultern, Segelschuhe |
| Vivi Vibes | Ende 20, pinke Haare, silberne Jacke, Handy mit Ringlicht am Stab |
| Spitzer | alter Mann um die 70, weiße Haare mit Geheimratsecken und kahler Stelle am Hinterkopf, kariertes Hemd, Hosenträger, braune Hose, Geschirrtuch über der Schulter |
| Winge | Schnauzbart, rote Nase, Papiermütze, fleckige Schürze über gestreiftem Hemd |
| Maurice | unauffälliges T-Shirt und Jeans, Hut mit Tarnmuster, komischer Blick, sehr komischer Gang |
| Harry, der Dauerraucher | etwa 55, blass, dürr und abgemagert, eingefallenes, faltiges Gesicht, dunkle, fettige Haare, ungepflegter Bart von etwa 5 cm, feuerrote, geschwollene Augen mit dunklen Ringen, fleckiges Unterhemd, zerrissene, dreckige Jeans, nur ein Schuh, der vorn aufgerissen ist, der andere Fuß nackt und dreckig, Joint in der Hand. Bewusst klischeehaft obdachlos |
| Holger | klein, Headset, Klemmbrett, Weste mit vielen Taschen, beide Arme voller Bändchen |
| Till | weißer Anzug, zwei verschiedene Socken, keine Schuhe |
| Knutschendes Pärchen | gleiche T-Shirts mit Pfeilen aufeinander |
| Security | schwarze Kleidung mit „SECURITY", mindestens zwölf verschiedene Leute, unterscheidbar an Gesicht, Haaren, Statur und Kleidung. Nie stehen oder liegen zwei gleiche gleichzeitig in der Zone |
| Roadies | schwarze Shirts, Bierbauch, mindestens acht verschiedene Leute. Nie stehen oder liegen zwei gleiche gleichzeitig in der Zone |
| Schlafender auf dem Sofa | Vollbart, Mütze, Kapuzenpulli |
| Schlafender an der Bushaltestelle | Bananenkostüm |

### Extras ohne Einfluss auf den Fortschritt

Sie geben nur Punkte, zählen nicht als „verschiedene Schandtaten" und werden im Spiel nirgends erklärt:

- **Maurice** taucht ab 60 % Pegel im Club auf und geht mit einem unmöglichen Gang um die Tanzfläche. Sein Name erscheint erst, wenn man ihn ansieht. Der erste Treffer und ein K. o. oder Tod geben Punkte, und die Musik wird kurz lauter.
- **Harry, der Dauerraucher,** steht in der Chill-Ecke neben der Bong und raucht ohne Pause. Er ist schwer drogenabhängig und komplett kaputt, man soll sich fragen, was mit dem los ist. Alle 20 bis 40 Sekunden nickt er im Stehen ein, sackt zusammen, schreckt hoch und redet weiter. Er bleibt an seinem Platz und wehrt sich nur mit Worten. Seinen Joint kann man ihm abnehmen, dann hat er nichts mehr zu ziehen.
- **Das „'s" abwerfen:** Eine Flasche an das lose Stück vom Clubschild, und es scheppert herunter.
- **Stillstehen:** Wer 8 s reglos auf der Tanzfläche steht, den starren alle an.
- **Punktlandung:** Landet der Pegel mit dem letzten Schluck genau auf 100 %, gibt es Konfetti.

## 9. Technischer Rahmen

| ID | Anforderung | Priorität | Herkunft |
|---|---|---|---|
| L-TECH-01 | Plattform Windows, das Projekt ist auch lokal unter Windows bearbeitbar | Muss | Kernidee |
| L-TECH-02 | Ein Steam-Release ist von Anfang an vorgesehen und später einfach möglich | Muss | Kernidee |
| L-TECH-03 | 60 Bilder pro Sekunde in 1080p bei mittleren Einstellungen auf einer Grafikkarte zwischen GTX 1060 und RTX 2060 [geschätzt], Rechenweg im Pflichtenheft Kapitel 3 | Muss | Kernidee |
| L-TECH-04 | Niedrige Grafikstufe für schwächere PCs | Kann | Kernidee |
| L-TECH-05 | Modelle, Texturen, Animationen, Musik und Sounds sind selbst erstellt oder kostenlos mit passender Lizenz geladen. Nichts wird gekauft | Muss | Kernidee |
| L-TECH-06 | Testversionen stehen öffentlich als Release auf GitHub bereit, mit Altershinweis | Muss | Ergänzung |
| L-TECH-07 | Für den Steam-Shop entsteht eine Fassung von Bild 1 ohne Drogen und Blut, weil Steam das Original dort voraussichtlich nicht zulässt | Muss | Ergänzung |

## 10. Humor

| ID | Anforderung | Priorität | Herkunft |
|---|---|---|---|
| L-HUMOR-01 | Fistus beleidigt so asozial wie möglich: harte Schimpfwörter, Fäkalhumor, Sexwitze, Körperwitze wie „Fettsack", dazu Outfit, Tanzstil, Mundgeruch, Bierwahl und Musikgeschmack. Er trifft immer die einzelne Person, Frauen und Männer gleichermaßen | Muss | Ergänzung |
| L-HUMOR-02 | Seine Anmachen sind peinlich und gehen immer nach hinten los. Die Pointe ist Fistus selbst | Muss | Ergänzung |
| L-HUMOR-03 | Herkunft, Religion, Hautfarbe und andere Gruppenmerkmale sind nie die Pointe | Muss | Ergänzung |
| L-HUMOR-04 | Ton: voll auf die Fresse. Kurze Sprüche mit harten Schimpfwörtern, Fäkalwörtern, Jugendsprache und dummen Bildern. Verbindliche Sprüche stehen in Anhang A | Muss | Kernidee |
| L-HUMOR-05 | Running Gag „Ich war das nicht": Fistus streitet alles ab, egal wie eindeutig die Lage ist | Muss | Ergänzung |
| L-HUMOR-06 | Running Gag „Das falsche Bier": Er beschwert sich über jede Sorte und trinkt sie trotzdem immer aus | Muss | Ergänzung |
| L-HUMOR-07 | Figuren und Orte heißen wie in der Tabelle „Namen" | Muss | Ergänzung |
| L-HUMOR-08 | Der Ruf eilt voraus: Fistus' auffälligste Taten sind in der nächsten Zone schon Gerücht. Zu jeder der neun Taten gibt es ein Plakat, teils mit einem Foto aus dem Spiel, zwei bis fünf Sätze von Gästen, Personal oder Udo und eine kleine Folge: ein Geschenk, einen Fan oder einen Rächer. Je Zonenwechsel gelten höchstens drei, im freien Spiel nach dem Ende alle. Rächer sind schwach, kommen einzeln und je einmal, können Fistus nicht besiegen und treten nie zusammen mit Boss, Zwischenkampf, großer Prügelei oder Szene auf. Gerüchte bringen keine Punkte und sind für den Fortschritt nie nötig | Muss | Ergänzung |

### Namen (L-HUMOR-07, Muss, Ergänzung)

| Figur oder Ort | Name |
|---|---|
| Club | Spitzer's Schuppen |
| DJ | DJ Udo |
| Türsteher | Jannik (groß), Kai (klein) |
| Security-Chef | Albrecht, von seiner Mutter „Bärchen" genannt |
| Öko draußen | Bio-Bernd |
| Aktivistin an der Bar | Greta |
| Poloshirt-Schnösel | Leopold von Schnöselburg |
| Influencerin | Vivi Vibes |
| Barkeeper | Spitzer |
| Tourmanager | Holger |
| VIP | Till, Gründer |
| Messer | Blondie |

## 11. Nicht in Version 1 (L-ALLG-05)

- Mehrspieler
- Sprachausgabe in anderen Sprachen als Deutsch
- Dialekt
- Inventar
- Controller-Unterstützung
- Option zum Reduzieren von Flackern, Verzerrung und Kamerawackeln
- Andere Sprachen. Die Texte liegen aber gesammelt in einer Datei
- Steam-Erfolge und Online-Bestenliste
- Mehrere Enden, Endlosmodus, Neues Spiel Plus
- Mehrere Schwierigkeitsgrade
- Zurückgehen in bereits verlassene Zonen während eines Durchgangs, bevor die Schlussparty vorbei ist. Die Zonenauswahl nach dem Ende (L-MENU-09) ist etwas anderes

## Anhang A: Sprüche und Texte

Die Sprüche kommen zufällig, ohne sich direkt zu wiederholen. Weitere im selben Ton sind erlaubt, solange sie L-HUMOR-01 bis 03 einhalten. Mit steigendem Pegel werden Fistus' Sprüche nach L-DARST-02 verwaschener. Fehler wie „wie'n" gehören dazu.

### A.1 Beleidigungen

**Für jeden**
- „Halt die Fresse, du aufgeplatzte Mülltüte!"
- „Was glotzt du so, du Arschgeige?"
- „Verpiss dich, du Vollpfosten!"
- „Du bist so überflüssig wie 'n Sandkasten in der Sahara."
- „Dein Gesicht sieht aus wie'n Knie mit Meinung."
- „Komm her, du Sackgesicht, ich mach dir 'n neues!"
- „Dich haben se doch beim Pfandautomaten nicht zurückgenommen."
- „Du hast das Charisma von 'nem nassen Lappen. Und der Lappen ist beleidigt."
- „Ich hab schon Kotze gesehen, die sympathischer war. Meine."
- „Geh weg, du Kackvogel, du nimmst mir die Luft zum Saufen."
- „Digga, wer hat dich denn ausgeschissen?"
- „Halt dein Maul, bevor ich reinscheiße!"
- „Du wandelnder Dünnschiss!"
- „Minus tausend Aura, du Klobürste!"
- „Fick dich ins Knie, du Arschkrampe!"
- „Alter, du bist der Klumpen, der nach'm Spülen wieder hochkommt."
- „Du bist so lost, dich findet nich mal dein eigener Furz."
- „Ich piss dir in' Schuh, du NPC!"
- „Deine Fresse is so cringe, da scheißt sich der Spiegel ein."
- „Friss Scheiße, Bruder! Aber gib mir vorher dein Bier."

**Kurz, mitten im Kampf**
- „FRESSE!"
- „Da haste, du Wichser!"
- „Kack ab!"
- „Sheesh, der saß!"
- „Zähne sind eh überbewertet!"
- „GG, du Lappen!"
- „Heul leiser, du Pissnelke!"
- „Schlaf gut, Scheißhaufen!"

**Outfit**
- „Dein Hemd sieht aus wie vollgekotzt. Und ich kenn mich aus."
- „Haste das aus'm Altkleidercontainer? Da war ich zuerst!"
- „Schicke Hose. Gab's die auch in deiner Größe?"
- „Digga, hat das Outfit 'n Hund ausgekotzt oder ausgeschissen? Ich frag für'n Kumpel."

**Tanzstil**
- „Du tanzt wie'n Einkaufswagen mit kaputtem Rad."
- „Is das Tanzen oder haste 'ne Wespe im Arsch?"
- „So hab ich mal 'nen Stromschlag gekriegt."
- „Du tanzt, als würdste grad versuchen, nich einzukacken."

**Mundgeruch**
- „Dein Atem riecht, als hättste 'n Dixi-Klo geknutscht."
- „Mach den Mund zu, da verwest was."
- „Boah. Nochmal hauchen, dann spar ich mir den Schnaps."
- „Haste Scheiße gefrühstückt, oder redest du immer so?"

**Bierwahl**
- „Radler? Haste auch Windeln an?"
- „Alkoholfrei?! Dafür gehste in' Knast, du Wichser."
- „Bier mit Strohhalm. Ich ruf die Polizei. Ich! Die Polizei!"
- „Hugo?! Kipp dir doch gleich 'n Klostein ins Glas, du Eumel."

**Musikgeschmack**
- „Zu so was scheißen bei mir die Tauben."
- „Das is kein Lied, das is 'n Druckerfehler."
- „Klingt wie Durchfall auf 'ner Blechtrommel."

**Körper**
- „Fettsack, du verdeckst die Discokugel!"
- „Du Lauch, stell dich quer, dann seh ich dich."
- „Geile Glatze. Kann man da drauf Bier abstellen?"
- „Deine Nase war auch zuerst da, oder?"
- „Fettsack, dein Arsch hat 'ne eigene Postleitzahl!"
- „Du Spargel, wenn du pisst, fällste um."

### A.2 Schnorren und Anmachen

**Schnorren**
- „Haste mal ne Kippe?"
- „Haste mal'n Schluck? Ich trink auch nur alles."
- „Haste mal zwei Euro? Is für'n Kumpel. Ich bin der Kumpel."
- „Trinkste das noch? Trinkste das noch? Trinkste das NOCH?"
- „Bruder, lass mal ziehen. Nur einmal. Pro Lunge."

**Wenn jemand ablehnt**
- „Dann erstick dran, du geiziger Sack!"
- „Hoffentlich is dein Klopapier heut einlagig."
- „Ich merk mir dein Gesicht! ... Welches von den beiden?"
- „Dann schieb's dir quer in' Arsch, du Geizhals!"
- „Ehrenlos, Digga. Komplett ehrenlos."

**Anmachen, bei Frauen und Männern**
- „Ich hab 'n Wasserbett zuhause. Also, seit heute Nacht."
- „Haste mal Feuer? Mir brennt nämlich seit Tagen der Pimmel."
- „Glaubste an Liebe auf den ersten Blick, oder soll ich nochmal reinkotzen? Reinkommen!"
- „Zu mir oder zu dir? Bei mir is halt kein Zuhause."
- „Ich bin 'n guter Liebhaber. Hat meine Hand gesagt."

**Antworten darauf**
- „Dir hängt da Kotze im Bart."
- „Ich bin verheiratet. Ab jetzt."
- „Du redest seit fünf Minuten mit einem Pappaufsteller."
- „Hahahaha. Nein."

### A.3 Das Lied

**Wenn Fistus danach fragt**
- „Kennste das Lied, wo alle die Beine hochschmeißen? Das will ich hören!"
- „Whitegirl Music, Mann! Das Lied mit den Beinen! Das kennt doch jeder!"
- „Ich weiß nich, wie's heißt. Ich weiß nur, dass es geil is."

**Antworten**
- „Brauchst du einen Arzt?"
- „HAHAHA! Leute, kommt mal her, der fragt das ernsthaft!"
- „Das ist kein Musikwunsch, das ist ein Hilferuf."
- selten: „WARTE. Das mit den BEINEN? ALTER! ICH LIEBE DAS!"

### A.4 Running Gags

**Ich war das nicht**
- „Der is so hingefallen. Dreimal."
- „Das Messer? Das gehört dem Rücken da."
- „Ich war das nich. Und wenn, dann war's Notwehr. Und wenn nich, dann war's lustig."
- „Das is nich mein Blut. Also alles gut."
- „Das hat hier schon vorher gebrannt."
- „Das is keine Pisse, das is Kunst."

**Das falsche Bier**
- „Warme Plörre. Nochmal."
- „Schmeckt wie Fußbad. Geil."
- „Boah, is das widerlich. Haste noch eins?"
- „Das hat schon mal einer getrunken."
- „Pfui. *gluck* Pfui. *gluck* Pfui. *rülps*"
- „Da is 'ne Kippe drin. Extra Aroma."

### A.5 Fistus allein

**Entzug**
- „Ich seh alles so klar. Ekelhaft."
- „Meine Hände! Die machen Techno!"
- „Is das ... mein Gewissen? Mach das weg!"
- „Wasser?! Willste mich umbringen?"

**Beim Pinkeln**
- „Aaaah. Besser als Sex. Glaub ich."
- „Achtung, warmer Regen!"
- „Kreuzen? Will wer kreuzen?"
- „Was glotzt du so? Noch nie 'n Künstler gesehen?"

**Nach dem Kotzen**
- „Da war ja Mais drin. Ich hab gar keinen gegessen."
- „So. Jetzt is wieder Platz."
- „Wer hat 'n das hier hingekotzt? Sau."

**Ausreden nach einer Niederlage (Texttafel)**
- „Der hat angefangen."
- „Ich wollt eh grad gehen."
- „Der Boden hat mich angegriffen."
- „Ich hab ihn gewinnen lassen. Aus Mitleid."
- „Meine Schnürsenkel waren besoffen."
- „Das war nur die Generalprobe."
- „Ich musste eh kacken."

**Nach einem Filmriss (Texttafel)**
- „Du hast jemandem einen Heiratsantrag gemacht. Er hat Ja gesagt."
- „Du hast 40 Minuten mit einem Feuerlöscher gestritten. Er hat gewonnen."
- „Du schuldest einem gewissen Ronny jetzt eine Ziege."
- „Du hast eine Rede gehalten. Es gab Tränen. Und Verletzte."
- „Du bist jetzt offiziell der Trauzeuge von irgendwem."
- „Du hast versucht, ein Bier zu adoptieren."
- „Jemand hat dir die Haare gemacht. Niemand weiß, warum."

**Stammtischphilosoph (Cannabis und Pilze)**
- „Wenn man 'n Bier umdreht ... is es leer. Denk mal drüber nach."
- „Eigentlich sind wir alle nur Haut mit Durst."
- „Is 'ne Pfütze nich auch nur 'n See, der aufgegeben hat?"
- „Zeit is relativ. Pfand nich."
- „Der Klügere kippt nach."

### A.6 Krawatte

**Lob und Hetze**
- „Hallo Fistus. Endlich hörst du zu."
- „Wunderschön. Hau nochmal."
- „Der hat dich komisch angeguckt. Nein, nicht der. Alle."
- „Du bist nicht betrunken. Die Welt ist zu nüchtern."
- „Eine Flasche ist nur ein Hammer, der noch nichts erlebt hat."
- „Siehst du? Gewalt ist auch nur Tanzen mit Kontakt."
- „Das war peinlich. Sauf was. Hau wen."
- Stufe 4: „ICH TRAGE JETZT DICH, FISTUS."

**Eifersucht auf das Messer**
- „Ach. Jetzt redest du nur noch mit IHR."
- „Ich hänge seit Jahren an dir. Wörtlich."
- „Die ist doch nur auf eine Sache scharf."
- „Mich hast du nie abgeleckt."
- „Entscheide dich: die oder ich. ... Fistus? FISTUS?"

### A.7 Blondie, das Messer

**Messer-Szene**
- Fistus: „Du warst ... die ganze Zeit da?"
- Fistus: „So glänzend. So spitz. So ... mein Typ."
- Fistus: „Ich nenn dich Blondie."

**Danach**
- „Blondie, zeig dem Herrn mal, was du kannst."
- „Finger weg! Die is vergeben!"

**Auf dem Trip in Phase 3**, das Messer selbst
- „Fistus. Ich bin ein Messer. Trink mal ein Wasser."

**Wenn sie blutig ist, selten.** Die Pointe ist Fistus' hilflose Fürsorge, nicht Blondie
- „Oh. Blondie hat ihre Tage. Will wer 'ne Schokolade spenden?"
- „Alles gut, Blondie. Wir bleiben heut auf'm Sofa. Nach dem Typen da."
- „Hat hier jemand 'ne Wärmflasche? Is für mein Messer."

### A.8 Spiegel und beleidigte Gegenstände

**Spiegelbild, je Stufe**
1. „Na, du Hübscher? Bisschen müde?"
2. „Du siehst fantastisch aus. Der Zahn stand dir eh nicht."
3. „Diese Augen! Rot ist deine Farbe."
4. „PERFEKT. ÄNDERE NICHTS. BLINZEL NIE WIEDER."

**Gegenstände**
- Pinkelbecken: „Zielen kannst du auch nicht."
- Pinkelbecken: „Ich hab Abitur, weißt du."
- Mülleimer: „Du schon wieder. Wir sind doch keine Pension."
- Zapfhahn: „Mit Zunge? Beim ersten Date?"
- Bierflasche: „Ich hatte Pläne für heute Abend."
- Boxen: „Du hörst mir nie zu."

### A.9 Gäste

- **Meckerer:** „Ey, das war meins!", „Hast du sie noch alle?", „Boah, riechst du das?", „Wer hat DEN reingelassen?"
- **Schläger:** „Jetzt gibt's auf die Fresse!", „Halt mal kurz mein Bier. NICHT DU!", „Endlich passiert hier was!"
- **Ängstliche:** „Nicht ins Gesicht, ich hab morgen Passbilder!", „SECURITYYY!", „Nimm alles! Auch die Jacke! Die ist geliehen!"
- **Angepinkelt:** „Ist das ... warm?", „Das war weiß! DAS WAR WEISS!"

### A.10 Besondere Figuren

- **Bio-Bernd (Öko, draußen):** „Weißt du, wie lange so ein Plastikbecher verrottet? Hunderte Jahre! Du schaffst das in einer Nacht." / „Dieser Lauch ist regional!" / „Ich lehne Gewalt ab! *schlägt mit Lauch zu*"
- **Greta (Aktivistin, Bar):** „ICH KLEBE HIER FREIWILLIG!" / „KANN MICH MAL JEMAND AM RÜCKEN KRATZEN?" / „DIESE BAR IST BESETZT! VON MIR! WEIL ICH NICHT WEGKOMME!"
- **Leopold von Schnöselburg (Schnösel):** „Weißt du, wer mein Vater ist?!" / „Das ist ein Zwölf-Euro-Gin!" / „Mein Anwalt hört das! Autsch! Auch das!"
- **Vivi Vibes (Influencerin):** „Leute, der ist komplett echt!" / „Mach das nochmal, da war mein Finger drauf!" / „Fünftausend Zuschauer! Schlag bitte mehr links!"
- **Spitzer (Barkeeper):** immer sauer, auch ohne Anlass. „Hinter der Theke bin nur ich!" / „Der Zapfhahn ist kein Schnuller!" / „Finger weg, oder du trinkst den Aufwischeimer!" / „Noch so ein Ding, und du fliegst! Durchs Fenster!" / „Was willst du? Nein!" / „Glotz nicht so, davon wird das Bier auch nicht voller!" / „Vierzig Jahre Theke, und dann kommst ausgerechnet du!" / „Noch einer mit Durst. Ich könnt kotzen!" / „Trinkgeld nennst du das? Das ist ein Hosenknopf!" / „Musik nennt der das! Mir faulen die Ohren ab!" / „Früher haben die Leute wenigstens woanders hingekotzt!" / „Lehn dich da nicht an! Die Theke hält auch nur aus Trotz!"
- **Winge (Imbiss):** baut in jeden Satz sein „Alleweil!" ein. „Alleweil! Die Wurst ist noch gut. Die war schon immer so." / „Frisch vom Grill, alleweil! Frisch vom Boden, auch alleweil!" / „Alleweil! Erst ein Bier, dann die Wurst, dann noch ein Bier." / „Ich schwanke nicht, der Wagen steht schief. Alleweil!" / „Rost ist auch nur Röstaroma. Alleweil!" / „Alleweil! *hicks* Wer hat den Grill bewegt?" / „Gesundheitsamt? Alleweil! Stellt euch hinten an!" / „Senf? Alleweil! Ketchup? Alleweil! Serviette? Nein."
- **Harry (Chill-Ecke):** von selbst, wenn Fistus in der Nähe ist: „Crack is wie Kaffee. Nur ohne Kaffee. Und ohne Wohnung." / „Heroin nur am Wochenende. Is heute Wochenende? Is immer Wochenende." / „Ich bin seit neun Tagen wach. Oder tot. Einer von uns beiden." / „Mein Arzt gibt mir noch zwei Wochen. Das war 2019." / „Ich hatte mal Zähne. Die liegen beim Dealer. Als Pfand." / „Siehst du den kleinen Mann auch? Gut. Der schuldet mir Geld." / „Leck mal an der Wand. Die war früher besser." / „Das is nich mein Arm. Meiner war länger." Joint weg: „Macht nix. Hab noch einen im Ohr. Wo is mein Ohr?" Getroffen: „Ey! Du hast meine Leber geweckt!"
- **Till, Gründer (VIP):** „Wir sind quasi Carsharing, nur für Socken." / „Ich hab 'ne Vision. Oder das ist das Koks." / „Lass uns das mal bilateral einnehmen."
- **Holger (Tourmanager):** „WO IST DEIN BÄNDCHEN?" / „OHNE BÄNDCHEN KEIN SCHLAGEN!" / „ICH BRAUCHE HIER MEHR LEUTE! MIT BÄNDCHEN!"
- **Roadies:** „Vorsicht, schwer! *wirft Kabeltrommel*" / „Pause. Fünf Minuten. Hau mich nachher weiter." / „Dafür bin ich nicht versichert."

### A.11 Türsteher Jannik und Kai

- Kai: „Der kommt hier nicht rein!" Jannik: „Wer?" Kai: „DER!" Jannik: „Ach, der."
- Jannik trifft Kai: „Ups." Kai: „Ups?! Das war mein Auge!" Jannik: „Du hast doch zwei."
- Kai, huckepack: „LINKS! Nein, dein anderes Links!"
- Beim Rauswurf in den Container: Jannik: „Recycling." Kai: „Restmüll, du Idiot!"

**Fragen an der Tür**, die richtige Antwort steht jeweils zuerst
- „Was getrunken?" – „Nur Wasser." / „Ja, bitte." / „Was haste denn da?"
- „Kennst du den Typen, der hier Hausverbot hat?" – „Nie gesehen." / „Ja, geiler Typ." / „Ich BIN der ... nich."
- „Wie heißt du?" – „Thomas." / „Hawaii." / „Wie heißt DU denn?"
- „Welcher Tag ist heute?" – „Samstag." / „Prost." / „Noch?"
- „Warum schwankst du?" – „Rücken." / „Ihr schwankt!" / „Erdbeben. Nur bei mir."

### A.12 Security-Chef Albrecht

- Zu brav: „Süß. Komm wieder, wenn du groß bist." *Klaps*
- Phase 1: „Ich trag dich raus. Wie letztes Mal. Und das Mal davor."
- Phase 2: „Erst mein Shake. Schoko-Banane."
- Shake geklaut: „Das ... das war der gute!"
- Phase 3: „MUTTI HAT GESAGT, ICH SOLL MICH NICHT ÄRGERN LASSEN!"
- K. o.: „Bärchen ... müde ..."

### A.13 DJ Udo

- Eröffnung: „Leute, der Typ hier will sich ein LIED wünschen! Bei UDO! Sieht Udo aus wie ein Radio? Raus mit dem!"
- Durchsagen im Club: „Udo sieht euch. Udo fühlt euch. Udo verkauft auch T-Shirts." / „Dieser Übergang hat Udo drei Jahre Therapie gekostet."
- Etwas fliegt auf die Bühne: „Udo wurde beworfen. Udo nennt das Konfetti."
- Phase 1: „Das ist Vinyl! Das ist ORIGINAL! *wirft*"
- Phase 2: „Auf Ibiza nannten sie Udo den Staubsauger!"
- Phase 3, riesiger Kopf: „UDO IST ÜBERALL. UDO IST BASS."
- Am Boden: „Udo ... war nie ... auf Ibiza. Udo war ... auf Usedom."

### A.14 Namen der Angriffe („SKILL FREIGESCHALTET")

| Angriff | Name |
|---|---|
| Flasche über den Schädel | ABSTECHEN |
| Kopfnuss | KOPFNUSS |
| Messer | (Messer-Szene, am Schluss das Standbild) |
| Packen, Werfen, Keule | AM KRAGEN PACKEN |
| Amoklauf | AMOKLAUF |

### A.15 Wunschliste der Krawatte im Club

1. „Frag fünf Leute nach unserem Lied."
2. „Trink das ganze Bierpong leer."
3. „Piss in die Garderobe."
4. „Nimm dem Polohemd seinen Gin weg."
5. „Kipp einen Mülleimer mitten auf die Tanzfläche."
6. „Bedien dich selbst an der Bar. Trinkgeld gibst du mit der Faust."
7. „Trink was mit Kippe drin."
8. „Klau jemandem die Hose. Er darf sie nicht freiwillig hergeben."
9. „Hau der mit der Lampe das Handy weg."
10. „Zünd das Sofa an. Nur ein bisschen."

### A.16 Punkte und Einblendungen

| Tat | Einblendung | Punkte |
|---|---|---|
| Sache vom Tisch klauen | Eigentumsumverteilung | 50 |
| Unbemerkt klauen, auch von Liegenden | Diskrete Eigentumsumverteilung | 100 |
| Aus der Hand reißen | Fahrlässige Getränkeübernahme | 100 |
| Reste trinken | Resteverwertung | 75 |
| Schnorren | Bettelei ohne Gewerbeschein | 50 |
| Jemandem in der Schlange ein Getränk zustecken | Falsche Zustellung | 75 |
| Lied wünschen | Ruhestörung | 50 |
| Beleidigen | Unsachliche Kritik | 50 |
| Anmachen | Erfolgloser Annäherungsversuch | 75 |
| Irgendwohin pinkeln | Öffentliches Urinieren | 100 |
| Jemanden anpinkeln | Unerbetene Bewässerung Dritter | 200 |
| In die Hose machen | Selbstversorgung | 300 |
| Ins Klo pinkeln | Bestimmungsgemäßer Gebrauch | 0 |
| Kotzen | Rückgabe ohne Pfand | 150 |
| K.-o.-Schlag | Körperverletzung mit Anlauf | 150 |
| Konter, je Gegner höchstens dreimal | Terminabsage | 75 |
| Gegner an einem Ort unterbringen, zusätzlich zum K. o. | Fachgerechte Unterbringung | 200 |
| Dasselbe an einer neuen Art von Ort | Neu: Fachgerechte Unterbringung | 350 |
| Töten mit Flasche | Unsachgemäße Altglasentsorgung | 300 |
| Töten mit Messer | Unsachgemäßer Gebrauch von Besteck | 300 |
| Rasensprenger-Treffer | Gartenbewässerung | 1.000 |
| Luftballon-Treffer | Unangemeldeter Flugbetrieb | 1.000 |
| Auslacher umhauen (Zuschlag) | Späte Genugtuung | 200 |
| Ausziehen | Entwendung eines Beinkleids | 250 |
| Einrichtung zerstören | Sachbeschädigung | 100 |
| Buffet ruinieren | Verstoß gegen die Lebensmittelhygiene | 300 |
| Dixi-Klo umtreten | Verlegung einer Sanitäreinheit | 200 |
| Handy weghauen | Störung des Sendebetriebs | 200 |
| Warteschlange aufhetzen | Förderung des Kontaktsports | 300 |
| Feuer legen | Unangemeldetes Lagerfeuer | 250 |
| Bierpong austrinken | Sportliche Höchstleistung | 300 |
| Besondere Mischung | Eigenmächtige Laborarbeit | 300 |
| Blackout | Unentschuldigtes Fehlen | 200 |
| Wunsch der Krawatte erfüllt | Weisung des Vorgesetzten ausgeführt | 500 |
| Boss besiegt | Platzverweis erteilt | 1.000 |
| Maurice getroffen, zum ersten Mal | Maurice erwischt | 250 |
| Maurice K. o. oder tot | Maurice liegt | 750 |
| Loses „'s" vom Clubschild geworfen | Sachbeschädigung mit Apostroph | 500 |
| Als Udo verkleidet | Führen einer fremden Frisur | 200 |
| Durchsage als Udo | Amtsanmaßung am Mikrofon | 150 |
| Die Torte in der Catering-Küche ruinieren | Mord an einem Kuchen | 150 |
| Auf den Thron im Backstage setzen | Thronbesteigung ohne Genehmigung | 100 |
| In Tills Karton mit linken Socken pinkeln | Kundenpflege | 60 |
| Hydrant aufdrehen | Eröffnung eines Freibads | 100 |
| Popcornmaschine anwerfen | Verpuffung mit Butter | 100 |
| Windmaschine anwerfen | Sturmwarnung ignoriert | 100 |
| Schaumkanone abfeuern | Schaumparty ohne Antrag | 100 |
| Kater streicheln, je Zone einmal | Kater gestreichelt | 50 |
| Reglos auf der Tanzfläche | Stilles Nichtstun | 300 |
| Pegel genau auf 100 % | Punktlandung | 500 |

### A.17 Endabrechnung

**Rang nach Punkten**, die Schwellen werden beim Testen festgelegt
1. Praktikant der Asozialität
2. Ordnungswidrigkeit auf zwei Beinen
3. Kreismeister im Danebenbenehmen
4. Staatlich geprüfter Vollassi
5. Endgegner der Zivilisation

**Zusatz nach der auffälligsten Art von Schandtat (L-PUNKT-02):** „mit Schwerpunkt", danach Wildpinkeln, Fremdtrinken, Schnorren, Rumschreien, Zuhauen, Textilraub, Brandschutzverstöße, Dauerkotzen, Messerkunde, Rumpöbeln, Langfingerei, Randale, Hobbychemie. Wer kaum etwas angestellt hat, bekommt „mit Schwerpunkt Rumstehen"

**Statistik:** Liter Bier, Schnäpse, andere Substanzen, bepinkelte Gäste, K.-o.-Schläge, Dauerschläfer (Tote), Kotz-Szenen, Filmrisse, geklaute Klamotten, Brände, Auslacher und wie viele davon gerächt wurden, nüchterne Minuten, Spielzeit

**Kommentare unter den Fotos**
- „Wer hat den eingeladen??"
- „Das war mein Bruder 😭"
- „Er hat danach noch gewunken."
- „Ist das Pisse? Leute, IST DAS PISSE?"
- „10/10, würde wieder verprügelt werden"
- „Ich war dabei. Ich wünschte, ich wäre es nicht."
- „Der Typ hat meine Hose an."
- „Bester Abend ever. Hab zwei Zähne weniger."

### A.18 Einführungstafeln

Sie erscheinen im Hinterhof nacheinander und verschwinden, sobald die Aktion einmal ausgeführt ist. Statt der Tasten hier steht immer die eingestellte Belegung.

1. „Umsehen durch Bewegen der Maus. Hinsehen ist freiwillig."
2. „Zur Fortbewegung W, A, S, D betätigen."
3. „Beschleunigte Fortbewegung: Umschalttaste gedrückt halten."
4. „Zuschlagen: linke Maustaste. Längeres Halten erhöht den Sachschaden."
5. „Treten: F. Das Ziel ist vorher nicht zu befragen."
6. „Ausweichen: Leertaste. Blocken ist nicht vorgesehen."
7. „Aufnehmen fremden Eigentums: E."
8. „Verzehr: rechte Maustaste."
