# Pflichtenheft „Fistus Fest"

Hier steht, wie das Spiel umgesetzt wird. Was es können soll, steht im [Lastenheft](LASTENHEFT.md), die Einrichtung in [ENTWICKLUNG.md](ENTWICKLUNG.md), die Reihenfolge in [PLAN.md](PLAN.md). Stand der Angaben: 22.12.2026. Wo „nicht belegt" steht, fehlt eine belastbare Quelle.

| Kapitel | Inhalt |
|---|---|
| 1–5 | Engine, Projektstruktur, Leistung, Asset-Quellen, Steam |
| 6–13 | Regeln: Werte und Texte, Steuerung, Fistus, Substanzen, Kampf, Klauen und Schandtaten, Figuren, Wahnsinn |
| 14–16 | Zonen, Bosse, Szenen |
| 17–20 | Sprache, Punkte, Anzeigen und Menüs, Musik und Ton |
| 21–23 | Grafik, Inhaltslisten, Asset-Plan |
| 24–25 | Abnahme je Anforderung, Umfang der Meilensteine |

Verweise wie L-ZONE-06 meinen das Lastenheft. Widersprechen sich beide Dokumente, gilt das Lastenheft.

## 1. Engine

**Festgelegt: Godot 4.8 (Standard-Version, nicht .NET), Sprache GDScript, Renderer Forward+.**

### Begründung

- Einrichtung ohne Konto und ohne Kosten. Editor und Windows-Vorlagen lassen sich per Kommandozeile laden, der Windows-Export läuft direkt unter Linux ([Doku](https://docs.godotengine.org/en/4.8/tutorials/export/exporting_for_windows.html)).
- Szenen, Skripte und Einstellungen sind Textdateien und damit in Git lesbar.
- MIT-Lizenz, keine Abgaben, kein Pflicht-Logo. Der Lizenztext muss im Spiel oder daneben liegen ([Doku](https://docs.godotengine.org/en/4.8/about/complying_with_licenses.html)).
- Der Stil braucht nur eingebaute Technik: volumetrischer Nebel, Glow, Lichtprojektion, MultiMesh.
- Die ganze Kette ist bestätigt: Import, Test, Bild und Film ohne Grafikkarte, Windows-EXE. Sie startet auch auf echtem Windows.

| Verworfen | Grund |
|---|---|
| Unity 6.7 LTS | Die kostenlose Lizenz lässt sich nur über den Unity Hub aktivieren, nicht per Kommandozeile ([Doku](https://docs.unity.com/en-us/engine/6000.7/manual/get-started/install-and-upgrade/licenses-and-activation/managing-your-unity-license)) |
| Unreal Engine 5.9 | Cross-Compiling ist nur mit Windows als Ausgangssystem dokumentiert ([Doku](https://dev.epicgames.com/documentation/en-us/unreal-engine/linux-development-requirements-for-unreal-engine)), dazu sehr hohe Hardware-Anforderungen |
| Three.js mit Electron | viel Eigenbau, Steam-Overlay nur über Umwege ([Doku](https://partner.steamgames.com/doc/features/overlay)) |
| Bevy | kein Editor, Schnittstellen ändern sich laufend ([Hinweis](https://bevy.org/learn/quick-start/introduction/)) |

**Version:** 4.8 stammt vom 10.12.2026. Korrekturversionen 4.8.x werden übernommen, sobald Tests und Export damit laufen. Rückfall bei Problemen ist 4.7.2. Ein Wechsel auf 4.9 während der Entwicklung ist nicht vorgesehen.

### Feste Einstellungen

Ein von Hand angelegtes Projekt bekommt sonst die alte Physik, deshalb stehen diese Werte ausdrücklich in `project.godot`:

```
[display]
window/size/viewport_width=1920
window/size/viewport_height=1080
window/stretch/mode="canvas_items"
window/stretch/aspect="expand"

[physics]
3d/physics_engine="Jolt Physics"

[rendering]
renderer/rendering_method="forward_plus"
rendering_device/driver.windows="vulkan"
```

**Anzeige:** Alles ist für 1920 × 1080 gezeichnet und wächst mit dem Fenster. Auf breiteren oder höheren Monitoren kommt Bild dazu, schwarze Balken gibt es nicht (geprüft mit 2:1 und 4:3).

Vulkan statt Direct3D 12, weil sich unter Linux nur Vulkan testen und vorbereiten lässt. Schlägt Vulkan fehl, wechselt Godot von selbst auf Direct3D 12. Das hat auf einer Windows-VM funktioniert. Ein Vergleich beider Treiber auf dem Test-PC steht noch aus (Start mit `--rendering-driver d3d12`).

Export-Vorlage „Windows" in `export_presets.cfg`: `x86_64`, `embed_pck=true` (eine einzige EXE), `shader_baker/enabled=true`, `modify_resources=true`, `include_filter="werte/*.cfg, texte/*.txt"` (sobald es die Ordner gibt), Ausschluss `quellen/*, tests/*`. In `docs/` und `build/` hält eine leere `.gdignore` Bilder aus der EXE heraus. Shader-Baker heißt: Shader werden schon beim Export übersetzt, das verkürzt den ersten Start.

### Festlegungen aus der Erprobung

- **Figuren und Gegenstände** entstehen per Blender-Skript als GLB mit Vertexfarben (Farbe steckt im Modell, keine Texturen). Fünf Figuren mit Skelett und Animationen brauchen zusammen etwa 4 Sekunden Rechenzeit. Eine neue Figur ist ein Satz Parameter, eine neue Animation 3 bis 6 Posen.
- **Knochennamen** folgen Godots Humanoid-Profil (`Hips`, `Spine`, `LeftUpperArm` …). Damit lassen sich Clips aus drei freien Paketen auf eigene Figuren übertragen, auch auf verschieden gebaute (Kapitel 23).
- **Menschenmenge** als MultiMesh, das Hüpfen und die Hemdfarbe macht ein Shader. Echte Skelette bekommen nur Figuren, mit denen Fistus zu tun hat.
- **First Person** nutzt die normale Fistus-Figur. In der Probeszene werden Kopf und Hals auf nahezu null skaliert. Im Spiel ist der Kopf ein eigenes Netz auf Ebene 2, die Ich-Kamera blendet nur diese Ebene aus (`cull_mask`). So sehen Spiegel, Szenen und Fotos immer den ganzen Fistus.
- **Massenschlägerei** (L-CLUB-06): Nur Figuren nahe an Fistus prügeln mit echtem Skelett. Der Rest ist ein MultiMesh, dessen Netz alle 0,15–0,25 s zwischen vier Haltungen wechselt (`MultiMesh.mesh`). Orte und Farben bleiben dabei erhalten (geprüft), die ganze Schlägerei ist noch nicht erprobt.
- **Spiegel** (L-DARST-01, L-CLUB-11): Godot hat keinen fertigen Spiegel. Eine zweite Kamera rendert den Raum davor in ein `SubViewport`. Sie steht an der Stelle der Ich-Kamera, gespiegelt an der Glasfläche, und schaut senkrecht aus dem Spiegel heraus: `set_frustum(Höhe des Spiegels, Versatz der Spiegelmitte zur Kamera, Abstand zum Glas, 12)`. Sie hat eine eigene Umgebung mit linearem Tonemapping, ohne Glow, Nebel und SSAO, sonst verblassen die Farben. Das Bild liegt unbeleuchtet und waagerecht umgedreht (`uv1_scale.x = -1`) auf einem `QuadMesh`. Geprüft: Farben im Spiegel weichen höchstens 3 von 255 Stufen ab, Schrift erscheint seitenverkehrt, der Kopf ist nur im Spiegel zu sehen.
- **Fotos** (L-PUNKT-04): `SubViewport` mit `UPDATE_ONCE`, danach `RenderingServer.frame_post_draw` abwarten und mit `save_jpg` speichern. Es bekommt dieselbe Kantenglättung wie das Hauptbild, sonst übersetzt Godot beim ersten Foto alle Shader neu (ohne Grafikkarte gemessen: 2,3 statt 0,4 s).
- **Laser** sind leuchtende Geometrie, keine Lichter. Unter 1 m Abstand zur Kamera sind sie unsichtbar, ab 3 m ganz da, sonst füllt ein Strahl vor dem Auge das halbe Bild. Bewegte Lichter ziehen im volumetrischen Nebel Schlieren.
- **Sichteffekte** zuerst als Bildschirm-Shader, `CompositorEffect` ist noch als experimentell markiert.
- **Zeitlupe:** `Engine.time_scale` ändert den Ton nicht, dafür `AudioServer.playback_speed_scale` mitführen.
- **Geräusche** wie Schläge lassen sich mit wenigen Zeilen Python als WAV erzeugen.
- **Hemdfarben:** Flächen mit Alpha 0 in der Vertexfarbe gelten im Shader als Hemd und bekommen die Farbe der Figur, malgenommen mit der eigenen Helligkeit. Blender gibt den Alpha-Wert mit aus. Einzelfiguren bekommen die Farbe als `instance uniform`, die Menge über `INSTANCE_CUSTOM`. Beides läuft in Forward+ und OpenGL (geprüft).
- **Schrift in der Welt:** Kurze Aufschriften sind `TextMesh`, also Geometrie, flach etwa 250 Dreiecke je Wort. Lange Texte auf Papier und Tafeln sind `Label3D` mit `shaded = true`.
- **Programmsymbol:** Eine ICO-Datei unter `application/icon` in `export_presets.cfg` landet auch beim Export unter Linux in der EXE (geprüft).

### Noch nicht geprüft

- Bildrate, Treibervergleich und Ton auf einem PC mit Grafikkarte: ab Meilenstein 1 bei jeder Testversion
- Massenschlägerei

### Was nicht klappte, und die Lösung

| Problem | Lösung |
|---|---|
| Test-Frameworks GUT und gdUnit4 haben noch keine Version für 4.8 | Eigener kleiner Testlauf `tests/start.gd`, siehe Kapitel 2 |
| `--headless` erzeugt keine Bilder und kein Shader-Baking | Mit `xvfb-run` starten, das liefert einen unsichtbaren Bildschirm; `mesa-vulkan-drivers` rechnet die Grafik auf dem Prozessor |
| Wine 9 aus Ubuntu stürzt beim Start der EXE ab | Wine 11 von WineHQ, darin liefen Start, Bedienung und Beenden |
| Wine bricht mit „free(): invalid pointer" ab | Mit leerer Umgebung starten: `env -i HOME=… PATH=… DISPLAY=…` |
| Wine-Aufrufe hängen, obwohl das Programm fertig ist | Ausgabe in eine Datei statt in eine Pipe leiten, danach `wineserver -k` |
| Releases von Hand anzulegen ist fehleranfällig | Neue Versionsnummer auf `main` pushen, GitHub baut die Windows-Version und legt das Release selbst an, siehe [ENTWICKLUNG.md](ENTWICKLUNG.md) |
| Bilder aus `build/` und `docs/` werden importiert und landen in der EXE | Leere Datei `.gdignore` im jeweiligen Ordner |
| Farben brennen mit ACES-Tonemapping zu Weiß aus | Filmic verwenden, Lichtstärken niedrig halten |
| Godot entfernt die Endung `_loop` aus Animationsnamen und schaltet dafür die Schleife ein | Clips ohne diese Endung ansprechen (`dance` statt `dance_loop`) |
| Meldungen über Speicherlecks beim Beenden | Nur zum Auslesen instanzierte Szenen mit `free()` freigeben, statische Zwischenspeicher leeren |
| Bildrate unter 7,5 wird falsch gemessen, weil `delta` gedeckelt ist | `Time.get_ticks_usec()` verwenden |
| Flasche sitzt nicht sauber in der Faust | Je Figur einen Greifpunkt am Handknochen und eine Greifpose anlegen |

## 2. Projektstruktur

```
project.godot, export_presets.cfg
werte/        alle Zahlen zum Einstellen, .cfg (Kapitel 6)
texte/        deutsch.txt, alle sichtbaren Texte (Kapitel 6)
szenen/       Zonen, Menü, Startszene (.tscn)
skripte/      Spiellogik (.gd), je Thema ein Unterordner
  kern/       Ablauf, Werte, Texte, Speichern, Einstellungen, Ereignisse
  fistus/     Bewegung, Körperwerte, Hand, Angriffe, Substanzen, Lallen
  figuren/    figur.gd lädt Figur, Skelett und Animationen; Gäste, Security, besondere Figuren
  bosse/      Jannik und Kai, Huckepack, Albrecht, Udo
  welt/       Gegenstände, Tische, Zerstörbares, Feuer, Pfützen, Spiegel, Menge
  zonen/      gemeinsame Zonenlogik und je Zone ein Skript
  ablauf/     Zwischenszenen
  wahn/       Krawatte, Trugbilder
  anzeige/    Anzeigen, Sprechblasen, Menüs, Endabrechnung
  punkte/     Punkte, Statistik, Fotos
  grafik/     grafikstufe.gd, materialien.gd
  werkzeug/   aufruf.gd (Startwerte, Foto), messanzeige.gd (Bildrate), Testspieler
  probe/      probe.gd, die Probeszene
shader/       Figuren, Menge, Leuchten, Sichteffekte
modelle/      erzeugte GLB-Dateien
ton/  musik/  Geräusche und Lieder, Laute in ton/stimme/, gesprochene Sätze in ton/sprache/
bilder/       Logo, Zonentitel, Titelbild, Programmsymbol
schrift/      Schriften mit je einer Lizenzdatei
quellen/      Skripte für Modelle, Bewegungen, Ton, Stimmen, Musik, Logo, Bildvergleich, Abnahmeliste und Lizenztext (Kapitel 23), Startdatei für PCs ohne Grafikkarte
tests/        start.gd, test_*.gd, fotos.cfg (Standpunkte für Bilder), steam.cfg (Ausschnitte für den Shop),
              stand_ende.json (Spielstand für die Schlussparty), film/ (Eingaben für den Film)
docs/         Dokumente, ASSETS.md listet fremde Dateien, steam/ enthält Bilder für den Shop
build/        Exporte, nicht in Git
```

- **Startszene:** `szenen/start.tscn` liest die Angaben beim Start und öffnet das Menü, eine Zone oder den Testspieler. Die Probeszene mit Raum, Licht, Menge und Figuren bleibt als Vorlage und für Messungen: `-- --szene=probe`.
- Regeln: Dateinamen klein, ohne Umlaute und Leerzeichen. Zahlen zum Einstellen stehen in `werte/`, Texte in `texte/`, nichts davon im Code.

### Aufbau des Programms

- **Immer geladen (Autoload):** `Werte`, `Texte`, `Einstellungen`, `Ereignisse`, `Ton` und `Spiel` (Spielstand, Zonenwechsel, Zufall).
- **Regeln getrennt von der Darstellung:** Pegel, Harndrang, Wahnsinn, Wut, Substanzen, Punkte, Freischaltungen, Lallen und Speichern sind reine Rechenklassen (`RefCounted`) ohne Szene. Sie laufen in `--headless`-Tests.
- **Ein Signal für jede Tat:** `Ereignisse.schandtat(art, ort, opfer)`. Punkte, Wahnsinn, Krawatte, Wunschliste, Security, Statistik und Fotos hören zu, keiner ruft den anderen direkt auf. Ebenso `konsum`, `treffer`, `liegt`, `stufe_erreicht`, `zone_betreten`.
- **Zufall:** Alles läuft über `Spiel.zufall` (ein `RandomNumberGenerator`). Tests setzen den Startwert fest.
- **Kollisionsebenen:** 1 Welt, 2 Fistus, 3 Figuren, 4 Gegenstände, 5 Auslöser. Liegende Figuren haben keine Kollision mit Fistus.
- **Wege:** Figuren laufen mit `NavigationAgent3D` auf einem beim Bauen der Zone berechneten Netz. Das große Gedränge weicht aus, statt Wege zu suchen.
- **Testspieler:** `-- --selbstlauf` spielt ohne Bedienung: Er läuft zum nächsten Ziel, trinkt, schlägt und weicht aus, mit verringertem Schaden. Aufruf: `godot --headless --fixed-fps 60 --path . -- --selbstlauf --weg=hemd`. Mit `--fixed-fps 60` rechnet Godot ohne Bild so schnell, wie der Prozessor kann, und jeder Schritt bleibt gleich lang. Deshalb zählt die Spiellogik nur mit `delta`, nie mit der Systemuhr oder der Abspielzeit der Musik. Er meldet „DURCHLAUF OK" oder die Stelle, an der es nicht weitergeht. Er prüft, ob das Spiel durchspielbar ist, nicht ob es Spaß macht.

### Arbeitsregeln

- In Git gehören auch `*.import`- und `*.uid`-Dateien. Ausgeschlossen sind `.godot/` und `build/`.
- GLB- und WAV-Dateien liegen fertig im Repository. Blender braucht nur, wer Modelle ändert.
- **Tests:** `tests/start.gd` führt in jeder `tests/test_*.gd` alle Methoden aus, die mit `test_` beginnen. Es beendet sich mit Code 1, sobald eine Prüfung fehlschlägt, ein Skript nicht lädt oder ein Test nichts prüft. Jede neue Spielregel bekommt einen Test.
- **Sichtprüfung:** `-- --foto=<pfad>` speichert ein Bild und beendet das Spiel. Über den Obergrenzen aus Kapitel 3 endet der Aufruf mit Code 1. Mit `--write-movie` entsteht ein Film mit Ton, der unabhängig von der Rechenzeit flüssig läuft. Weitere Angaben stehen in der Tabelle unten.
- Protokolle unter Windows: `%APPDATA%\Godot\app_userdata\<Projektname>\logs\godot.log`

**Angaben beim Start,** hinter einem einzelnen `--`. Zuständig ist `Aufruf`. Was es noch nicht gibt, baut der Meilenstein, der es zuerst braucht.

| Angabe | Wirkung |
|---|---|
| `--szene=<name>` | lädt direkt `titel`, `menue`, `zone1` bis `zone4`, `party` (Schlussparty) oder eine Szene: `eroeffnung`, `containerwurf`, `messer`, `klotaufe`, `niederlage_container`, `niederlage_kiste`, `niederlage_menge`, `maria`, `kotzen`, `schnitt`, `auflegen`, `schlussgag`, `abrechnung`. Der Filmriss nennt den Aufwach-Ort dazu: `filmriss_dixi`, `filmriss_lastenrad`, `filmriss_discokugel`, `filmriss_sofa`, `filmriss_plattenkoffer`, `filmriss_portraet`, `filmriss_basstrommel`, `filmriss_vorhang`. Ohne Ort ist es einer der beiden in Zone 1 |
| `--ort=<name>` | fester Standpunkt aus `tests/fotos.cfg`: Szene, Kameraort, Blickziel, wahlweise Sichtfeld und eine Figur mit ihrem Satz als Sprechblase. Jede Zone hat eine Übersicht von oben, die vollste Stelle und je Bereich aus Kapitel 14 eine Ansicht in Augenhöhe. Bei Ansichten in Augenhöhe steht Fistus selbst an diesem Punkt, das Bild ist seine Ich-Sicht. Nur Übersichten haben eine freie Kamera, Fistus bleibt dabei am Zonenanfang |
| `--zeit=<sekunden>` | spult die Szene bis dorthin vor, Nachkommastellen mit Punkt. Mehrere mit Komma und `--foto=ORDNER/` ergeben je Zeitpunkt ein Bild in einem Lauf. Zusammen mit `--moment` zählt sie ab dem Treffer |
| `--pegel=<prozent>`, `--wahn=<1 bis 4>`, `--leben=<0 bis 100>`, `--drang=<prozent>`, `--wut=<prozent>` | Zustand von Fistus. `--wut` lernt den Amoklauf gleich mit, sonst gäbe es keine Anzeige |
| `--hand=<name>` | Sache in der linken Hand. Die Namen sind die der Netze aus `requisiten`: `flasche_gruen`, `flasche_braun`, `flasche_radler`, `flasche_alkoholfrei`, `dose`, `becher`, `hugo`, `schnaps`, `gin`, `einmachglas`, `joint`, `tuetchen`, `pilz`, `pille`, `pizza`, `doener`, `pommes`, `bratwurst`, `shake`, dazu `leer` für die leere Hand. Flaschen nach dem ersten und zweiten Treffer heißen `flasche_gruen_ohne_boden` und `flasche_gruen_zacken` |
| `--boss=<name>` | startet den Kampf in der passenden Zone: `tuersteher`, `huckepack`, `broesel`, `ingo`. Eine Phase steht dahinter: `broesel:2`, `ingo:3` |
| `--moment=<angriff>` | Fistus greift den Gast 1,2 m vor ihm oder den Boss aus `--boss` an, das Bild steht im Moment des Treffers. Er kann den Angriff dafür schon und hat die passende Sache in der Hand, wenn `--hand` nichts anderes sagt. Namen: `leicht`, `schwer`, `kopfnuss`, `tritt`, `flasche`, `dose`, `becher`, `messer`, `wurf`, `schwingen`, `gepackten_werfen`, `raserei`. Die Einblendungen neuer Angriffe heißen `idee_flasche`, `idee_kopfnuss`, `idee_packen` und `idee_raserei` |
| `--ausloesen=<name>` | löst sofort aus. Die zwölf Erscheinungen aus Kapitel 13: `augen`, `tuscheln`, `schatten`, `schritte`, `koepfe`, `gegenstand`, `gesichter`, `zweiter_fistus`, `ohne_gesicht`, `waende`, `musik`, `gegner`. Die vier Mischungen: `rakete`, `ruelpsbombe`, `stammtisch`, `wackelkontakt`. Außerdem `rasensprenger`, `luftballon`, `nasse_hose`, `auslachen` |
| `--spielstand=<datei>` | lädt diese Datei wie den Spielstand. Der eigene Spielstand bleibt unberührt, geschrieben wird in diesem Lauf nichts |
| `--eingaben=<datei>` | spielt Eingaben ab. Je Zeile Sekunde, Aktion aus Kapitel 7 und `an` oder `aus`, etwa `1.5 schlagen an`. Die Maus dreht um Grad nach rechts und nach unten, verteilt auf eine Dauer in Sekunden: `2.0 maus 30 -5 0.4`. Zufall und Bildfolge sind dabei fest, derselbe Film entsteht also immer gleich |
| `--steam=<bild>` | Titelszene in der Fassung für den Shop mit dem Ausschnitt aus `tests/steam.cfg` (Kapitel 5) |
| `--ohne_musik` | Geräusche und Stimmen ja, Musik nein, für Filmaufnahmen |
| `--bogen=<name>` | Kontaktbogen mit `--foto=PFAD`, alles nebeneinander in gleichem Licht und beschriftet (`skripte/werkzeug/kontaktbogen.gd`). Gibt es schon: `fistus` (vier Stufen, dazu je Stufe der Kopf ohne Hintergrund als `PFAD_stufe_1.png` bis `_4.png`) und jedes Modell mit seinem Dateinamen, etwa `raucher` (vier Seiten, Kopf, Füße). Mit `--clip=<bewegung>` und `--zeit=<sekunden>` steht es in dieser Haltung. Dazu `anzeigen` mit den 16 Zuständen aus Kapitel 19 als Bogen und einzeln (`skripte/werkzeug/anzeigenbogen.gd`), mit `--nur=voll,boss` nur diese. Später: `krawatte`, `gaeste`, `figuren`, `kleidung`, `schilder` |
| `--ansicht=ego`, `--ansicht=titel` | nur Probeszene, gibt es schon |
| `--stufe=<name>` | Grafikstufe, gibt es schon |
| `--messen` | misst 20 s lang die Bildrate, gibt es schon |
| `--selbstlauf`, `--weg=<name>` | Testspieler, siehe oben und Kapitel 25 |

Alle Angaben lassen sich verbinden, unbekannte Namen beenden das Spiel mit Code 1 und einer Meldung. Beispiele:

| Bild | Angaben |
|---|---|
| Drei Zustände der Flasche (L-KAMPF-09) | `--szene=zone2 --moment=flasche`, dann dasselbe mit `--hand=flasche_gruen_ohne_boden` und `--hand=flasche_gruen_zacken`, je mit `--zeit=0.6`. Zu sehen sind danach: ohne Boden, Zackenrand, zerfallen |
| Blut und Zähne (L-KAMPF-10) | `--szene=zone2 --moment=schwer --zeit=0.2`, ebenso mit `messer` |
| Kurzfilm zu einem neuen Angriff (L-KAMPF-12) | `--szene=zone1 --moment=idee_flasche`, `--szene=zone2 --moment=idee_kopfnuss`, `--szene=zone3 --moment=idee_packen`, `--szene=zone4 --moment=idee_raserei` |
| Freies Spiel (L-ENDE-07, 08) | `--frei` startet die Zone im freien Spiel, `--tuer=NAME` am Ankunftspunkt (`vorplatz`, `backstage`, `buehne`, `club`, `aufwachen`), `--szene=aufwachen`, `--szene=match` mit `--gegen=broesel`, `ingo`, `kante` oder `strich`, Selbstlauf mit `--bis=frei` |
| Schlussparty (L-ENDE-01) | `--szene=party --spielstand=tests/stand_ende.json --zeit=20`, dazu `--ort=party_polonaise`, `party_bar`, `party_schaeden` und `party_fistus` |

**`tests/stand_ende.json`** hat alle Felder aus `spielstand.json` (Kapitel 19) und zeigt den Stand nach dem Sieg über Udo. Ein Test lädt ihn, damit er zu jeder Fassung passt.

| Inhalt | Wert |
|---|---|
| Fistus | Wahnsinn 100, Blut, Bier und Kotze je 0,6, trägt Armbinde und Blumenkette |
| Verletzt | Jannik, Kai, Bio-Bernd, Greta, Vivi Vibes, Albrecht, Holger, Udo |
| Tot | Spitzer, Leopold von Schnöselburg, Till |
| Zerstört | zwei Stehtische, der Mülleimer an der Tanzfläche, Buffet, eine Lautsprecherbox, Vivis Handy weg, Sofa verrußt |
| Merker | Türsteher besiegt, Prügelei gewonnen, Shake weg |
| Übriges | Zone 4, 30.000 Punkte, alle Angriffe und das Messer gelernt, keine Fotos, Statistik 0 |

## 3. Leistungsziele

**Ziel:** 60 Bilder pro Sekunde in 1920 × 1080 bei mittleren Einstellungen auf einer Grafikkarte zwischen GTX 1060 und RTX 2060 [geschätzt] (L-TECH-03). Spielspaß und einfache Entwicklung gehen vor Feinschliff.

**Keine Hänger (L-TECH-03):** Fistus' Körper aller vier Stufen des Wahnsinns, auch mit Udos Shirt, wird im Ladebildschirm ausgerechnet (`Aussehen.baue_vor`). Bis 0.2.9 geschah das beim Aufstieg, und das Spiel stand dabei auf dem Testrechner 0,2 bis 0,3 s still. Alles, was Fistus in die Hand nehmen, werfen, essen oder zerschlagen kann, zeichnet `vorbau.gd` schon im Ladebildschirm einmal und behält die Stoffe. Sonst übersetzt die Grafikkarte sie erst beim ersten Griff, und das Spiel hängt.

**Nur ein Spiel:** Ein zweiter Start holt das laufende Fenster nach vorn und beendet sich (`einzeln.gd`). Das Fenster öffnet gleich so, wie es zuletzt eingestellt war.

Ohne Grafikkarte gelten Ersatzwerte. Es sind geschätzte Richtwerte, die mit Messungen auf dem Test-PC angepasst werden.

| Wert je Bild, Stufe Mittel | Probeszene | Obergrenze |
|---|---|---|
| Draw Calls (Zeichenaufrufe) | 345 | 1.300 |
| Primitive inklusive Schatten | 236.872 | 3.500.000 |
| Dreiecke je Figur | 1.448–3.660 | 20.000 |
| Figuren in der Menge (MultiMesh) | 110 | 300 |
| Figuren mit bewegtem Skelett | 6 | 25 |
| Lichter mit Schatten im Bild | 4 | 6 |

**Gemessen in 0.3.0**, Stufe Mittel, je Zone dieselben 30 festen Stellen in Augenhöhe in sechs Richtungen für beide Fassungen:

| Zone | Primitive im Schnitt 0.2.10 | 0.3.0 | Faktor | Primitive, höchstens | Zeichenaufrufe, höchstens |
|---|---|---|---|---|---|
| 1 | 324.025 | 753.183 | 2,3 | 1.430.538 | 865 |
| 2 | 175.868 | 760.914 | 4,3 | 1.503.276 | 545 |
| 3 | 108.504 | 368.850 | 3,4 | 1.016.653 | 432 |
| 4 | 190.586 | 833.581 | 4,4 | 1.601.852 | 585 |

Im Mittel der vier Zonen ist das 3,6-mal so viel wie in 0.2.10. Der Vorplatz war schon vorher am dichtesten und wächst deshalb nur auf das 2,3-Fache. Dort stehen die meisten Lichter, Leute und freien Blickachsen, noch mehr Kleinteile wären aus der üblichen Entfernung nicht zu sehen und kosteten nur Bildrate. Im Backstage sind die Räume klein und die Blicke kurz, mehr als das 3,4-Fache passt dort nicht, ohne die Gänge zuzustellen.

**Welche Grafikkarte reicht [geschätzt]:** In einer früheren Fassung lief der Vorplatz auf einer RTX 4060 Laptop mit 272 Bildern im Schnitt, der Club mit 200 bis 300 (1920 × 1080, Mittel). Das sind höchstens 5 ms je Bild. Pixel, Licht und Nebel sind seitdem fast gleich geblieben, gewachsen ist die Geometrie. Nimmt man vorsichtig an, dass die Hälfte der Zeit an der Geometrie hängt und mit dem größten Faktor 4,4 wächst, dauert ein Bild 2,5 + 2,5 × 4,4 = 13,5 ms, also rund 74 Bilder. Die RTX 4060 Laptop bleibt damit auf Mittel flüssig. Nach der Liste von PassMark hat sie rund 17.600 Punkte, die GTX 1660 Super 12.700, die GTX 1060 10.100. Bei derselben vorsichtigen Rechnung braucht es für 60 Bilder rund 14.300 Punkte, etwa eine RTX 2060. Hängt nur ein Viertel der Zeit an der Geometrie, sind es 9,3 ms und rund 9.800 Punkte, dann reicht die GTX 1060. Gemessen ist das nicht, der Test-PC entscheidet.

**Schatten verteilen:** Nur im Hauptlicht einer Zone werfen alle Figuren Schatten. In den übrigen Lichtern tun es Fistus, Bosse und Einrichtung: `Light3D.shadow_caster_mask` lässt dort die Ebene der Gäste aus. Mit 46 zusätzlichen Figuren gemessen: 362 statt 522 Zeichenaufrufe und 385.000 statt 841.000 Primitive.

**Skelette verteilen:** Je Bild werden höchstens 25 Skelette neu berechnet, auch wo mehr Figuren stehen. Dafür laufen alle Animationen von Hand (`callback_mode_process = ANIMATION_CALLBACK_MODE_PROCESS_MANUAL`), ein Verteiler ruft `advance()` auf. Jedes Bild dran sind Gegner im Kampf und Figuren mit Sprechblase oder in einer Szene, dann die nächsten. Die übrigen im Bild wechseln sich ab und holen dabei die verstrichene Zeit nach, sie frieren also nicht ein. Außerhalb des Bilds rechnet kein Skelett, die Figuren laufen und denken aber weiter. Zuständig ist `skripte/figuren/skelettverteiler.gd`: Sind mehr als 25 dran, bekommen die nächsten 17 jedes Bild, die übrigen teilen sich acht Plätze.

### Messweg

1. **Unter Linux:** `RenderingServer.get_rendering_info()` nach dem Rendern auslesen, mit `xvfb-run` statt `--headless` (dort sind alle Werte 0). Jede Zone bekommt ein Foto, das prüft auch die Obergrenze.
2. **Auf dem Test-PC:** Testversionen zeigen Bildrate, Durchschnitt, schwächste 1 %, Auflösung und Grafikkarte. VSync ist dort aus. Zuständig ist `Messanzeige`, im Spiel schaltet F3 sie ein und aus. Bis Meilenstein 12 stehen dort auch die Wahnsinnsstufe und die Zahl der verschiedenen Schandtaten im Club, weil man beides sonst noch nicht sieht. Gemessen wird an der vollsten Stelle jeder Zone, mindestens 20 Sekunden. Ist die Karte stärker als eine GTX 1060, steigt das Ziel im selben Verhältnis: G3D Mark der Karte ÷ G3D Mark der GTX 1060 in der [Liste von PassMark](https://www.videocardbenchmark.net/gpu_list.php), höchstens 240 Bilder. Die Zahlen schaut man von Hand nach, die Seite sperrt Skripte. Angezeigt wird auch die reine Rechenzeit der Grafikkarte (`RenderingServer.viewport_get_measured_render_time_gpu`), dann stört kein langsamer Prozessor die Rechnung.
3. Bildraten ohne Grafikkarte sagen nichts über echte Hardware aus. Das gilt für Linux und für virtuelle Maschinen. In der Anzeige steht dort „llvmpipe" oder „Microsoft Basic Render Driver".

### Mindestanforderung

**Eine kleine Grafikkarte ist Voraussetzung**, Richtwert GTX 1050 oder RX 460. Das ist die Klasse, die Godot für Forward+ empfiehlt ([Quelle](https://docs.godotengine.org/en/4.8/about/system_requirements.html)). Eingebaute Grafik wie Intel UHD wird nicht zugesagt. Ob die Stufe Niedrig auf einer GTX 1050 flüssig läuft, ist noch nicht gemessen.

### Grafikstufen

Die Werte stehen in `skripte/grafik/grafikstufe.gd`.

| Stufe | Nebel, SSAO | Glow | Schatten | Menge | Renderauflösung | MSAA | SSR | Wandspiegel |
|---|---|---|---|---|---|---|---|---|
| Niedrig (L-TECH-04) | aus | an | nur Hauptlicht | halb | 75 %, mit FSR scharf gerechnet | 2× | aus | ¼ |
| Mittel | an | an | alle | voll | 100 % | 2× | aus | ½ |
| Hoch | an, feinerer Nebel | an | alle | voll | 100 % | 4× | an | ½ |
| Test, nur ohne Grafikkarte | aus | aus | keine | ein Drittel | 40 % | aus | aus | ¼ |

Ohne Grafikkarte gerechnet (1280 × 720, Zone 1 und 2, je dreimal im Wechsel) dauert ein Bild in Mittel 500 ms und in Niedrig 350 ms. Niedrig bringt damit 41 bis 43 % mehr Bilder. Auf einer echten Karte kann das Verhältnis anders sein.

SSR sind Spiegelungen auf nassem Boden (`ssr_enabled`). Beim Wandspiegel steht seine Auflösung im Verhältnis zum Bild (Kapitel 13). Beide Spalten kommen mit den Dingen, die sie brauchen.

### Wo was geprüft wird

- **Test-PC:** ein Windows-PC mit Grafikkarte. Hier zählen Bildrate, Ton und Spielgefühl. Jede Testversion wird dort ausprobiert, das Modell der Grafikkarte nennt die Messanzeige.
- **Linux ohne Grafikkarte:** automatische Tests, Selbstlauf und Export. Bilder und kurze Filme entstehen in Stufe Mittel (`--foto`, `--write-movie`) und zeigen die echte Optik, nur langsam gerechnet.
- **Stufe Test:** für PCs ohne Grafikkarte. Das Spiel wählt sie dort selbst, am schnellsten läuft sie mit OpenGL (`Start_ohne_Grafikkarte.bat`). Sie sieht bewusst einfach aus, zeigt nie die echte Optik und steht nicht im Einstellungsmenü.

| Messung ohne Grafikkarte, 1680 × 1050 | Bilder pro Sekunde |
|---|---|
| Windows-VM, Mittel | etwa 1 |
| Windows-VM, Test | etwa 6 |
| Linux, Vulkan, Mittel | 1,1 |
| Linux, Vulkan, Test | 8,9 |
| Linux, OpenGL, Test | 11,4 |

Auf der Windows-VM dauert es etwa 16 Sekunden bis zum Fenster und 30 Sekunden bis zur fertigen Szene. Das Spiel braucht deshalb früh einen Ladebildschirm, Zonen werden im Hintergrund geladen (`ResourceLoader.load_threaded_request`).

Im OpenGL-Modus weichen Farben ab, Nebel und Lichtprojektion fehlen. MultiMesh braucht dort `use_colors = true`, sonst wird die Menge schwarz.

Gegen Ruckeln beim ersten Auftreten werden alle Effekte beim Laden einer Zone einmal unsichtbar gezeigt.

## 4. Asset-Quellen

Das Repository ist öffentlich. Erlaubt ist deshalb nur, was **kommerzielle Nutzung und Weitergabe der Originaldateien** gestattet: vor allem CC0, bei Schriften SIL OFL. CC BY nur, wenn es nichts anderes gibt. Jede fremde Datei steht mit Quelle, Stand, Lizenz und Datum in `docs/ASSETS.md`, der Lizenztext liegt daneben.

### Nutzbar

„Ladbar" meint den Abruf per Kommandozeile unter Linux.

| Quelle | Lizenz | Ladbar | Wofür |
|---|---|---|---|
| [Universal Animation Library 1](https://store.godotengine.org/asset/quaternius/universal-animation-library/) (Quaternius) | CC0 | ja | 46 Clips: Schläge, Treffer, Tod, ein Tanz, Sitzen, Gehen. Übertragung getestet |
| [Universal Animation Library 2](https://quaternius.com/packs/universalanimationlibrary2.html) | CC0 | über [Spiegel](https://github.com/Code430Packs/Art-Sources/releases/download/ual2-standard-v1/universal-animation-library-2-standard.zip) | 43 Clips: Haken, Rückstoß, Werfen, Aufstehen, Zombie-Gang als Torkeln. Übertragung getestet |
| [KayKit Adventurers](https://github.com/KayKit-Game-Assets/KayKit-Character-Pack-Adventures-1.0) | CC0 | `git clone` | Tritt, Stich, Jubel, Liegen; nur die Animationen. Übertragung getestet |
| [Kenney](https://kenney.nl/support) | CC0 | nur über Spiegel [Modelle](https://github.com/shorepine/kenney) (3694c68), [Sounds](https://github.com/ETdoFresh/kenney.nl) (45df48c) | Möbel, Flaschen, 130 Schlag- und Aufprallgeräusche |
| [Poly Haven](https://polyhaven.com/license), [ambientCG](https://docs.ambientcg.com/license/) | CC0 | ja | Texturen, falls nötig |
| Loyalty Freak Music: [Roller Disco](https://archive.org/details/LoyaltyFreakMusic-ROLLERDISCODANCEDANCE), [Robot Dance](https://archive.org/details/ROBOTDANCE) | CC0 | ja | Reserve, die Musik ist selbst gemacht |
| [BigSoundBank](https://bigsoundbank.com/licenses.html), [OpenGameArt](https://opengameart.org/content/faq) (nur CC0) | CC0 | nur von Hand im Browser | Reserve für Geräusche |
| Google Fonts: [Lilita One](https://raw.githubusercontent.com/google/fonts/main/ofl/lilitaone/LilitaOne-Regular.ttf), [Bungee](https://raw.githubusercontent.com/google/fonts/main/ofl/bungee/Bungee-Regular.ttf), [Courier Prime Bold](https://raw.githubusercontent.com/google/fonts/main/ofl/courierprime/CourierPrime-Bold.ttf), [Pacifico](https://raw.githubusercontent.com/google/fonts/main/ofl/pacifico/Pacifico-Regular.ttf) | OFL | ja | Verwendung siehe Kapitel 21, der Lizenztext `OFL.txt` liegt jeweils im selben Ordner |

### Ausgeschlossen, weil Weitergabe oder Verkauf verboten ist

Mixamo, Sonniss GDC ([Lizenz](https://sonniss.com/gdc-bundle-license/)), Pixabay ([Lizenz](https://pixabay.com/service/license-summary/)), ZapSplat ([Lizenz](https://www.zapsplat.com/license-type/standard-license/)), BBC Sound Effects ([Lizenz](https://sound-effects.bbcrewind.co.uk/licensing)), ActorCore ([EULA](https://www.reallusion.com/Content/EULA/EULA.htm)), Rokoko.
**Achtung bei Quaternius:** Einzelne Packs stehen seit August 2026 unter einer eigenen Lizenz ohne Weitergabe ([Text](https://quaternius.com/license.html)). Vor jedem Download muss auf der Pack-Seite „License CC0" stehen.

### Selbst bauen

Alle Hauptfiguren und Gegenstände im Stil der Referenzbilder, First-Person-Arme, DJ-Pult, Discokugel, Laser, weitere Tänze, Trinken, Essen, Kotzen und Pinkeln, Gesichtsausdrücke, Fistus' Lied, die Ballade, Lallen und Grunzen.

## 5. Steam-Vorgaben

### Ablauf und Fristen

| Punkt | Vorgabe |
|---|---|
| Gebühr | 100 USD je Spiel, wird ab 1.000 USD Umsatz verrechnet ([Quelle](https://partner.steamgames.com/doc/gettingstarted/appfee)) |
| Identität und Steuer | Prüfung bis zu 30 Tage; danach mindestens 21 Tage zwischen Zahlung und Veröffentlichung ([Quelle](https://partner.steamgames.com/doc/gettingstarted/onboarding)) |
| Ankündigungsseite | mindestens 2 Wochen vor Veröffentlichung online ([Quelle](https://partner.steamgames.com/doc/store/coming_soon)) |
| Prüfung der Shopseite | 3–5 Werktage, mindestens 7 Tage Puffer ([Quelle](https://partner.steamgames.com/doc/store/releasing)) |
| Prüfung des Builds | zuletzt bis 12 Werktage ([Quelle](https://store.steampowered.com/news/group/4145017/view/696528162820984745)) |

### Build

- Upload per `steamcmd`, auch unter Linux ([Quelle](https://partner.steamgames.com/doc/sdk/uploading)). Zugangsdaten und `config.vdf` bleiben außerhalb des Repositorys.
- Das Steamworks SDK gehört nicht ins öffentliche Repository, nur Dateien aus `redistributable_bin` dürfen mit dem Spiel verteilt werden ([Vertrag](https://partner.steamgames.com/documentation/sdk_access_agreement)). `steam_appid.txt` nicht mitliefern ([Quelle](https://partner.steamgames.com/doc/sdk/api)).
- **Version 1 kommt ohne Steam-Schnittstelle aus.** Pflicht ist sie nicht ([Quelle](https://partner.steamgames.com/doc/sdk/api)), das Overlay hängt sich von selbst in jedes über Steam gestartete Spiel ([Quelle](https://partner.steamgames.com/doc/features/overlay)), und Errungenschaften oder Bestenlisten sind nicht geplant. So läuft dieselbe EXE mit und ohne Steam. Kommen später Errungenschaften dazu, ist [GodotSteam](https://godotengine.org/asset-library/asset/2445) (MIT) der erste Kandidat, sein Betrieb mit Godot 4.8 ist nicht belegt.
- Die Prüfung verlangt: kein Absturz beim Start, Beenden über ein Menü, alle beworbenen Funktionen und Sprachen vorhanden, vorher 5 Minuten über Steam gespielt, mindestens ein Trailer mit Spielszenen ([Quelle](https://partner.steamgames.com/doc/store/review_process)).
- Spielstände über Auto-Cloud ohne Programmierung, Werte siehe unten.
- **Upload:** `quellen/steam/app_build.vdf` beschreibt einen Build mit einem Depot für Windows: `ContentRoot` `../../build/steam_inhalt`, `BuildOutput` `../../build/steam_ausgabe`, eine `FileMapping` mit `*` nach `.`, `SetLive` leer ([Vorlage](https://partner.steamgames.com/doc/sdk/uploading)). App-ID und Depot-ID stehen darin, sie sind nicht geheim. Konto, Passwort und `config.vdf` stehen nirgends im Repository. In `build/steam_inhalt/` liegen nur `FistusFest.exe` und `LIZENZEN.txt`, keine Ordner `werte` und `texte` und keine Startdatei für PCs ohne Grafikkarte.

```bash
mkdir -p build/steam_inhalt
mitbild --export-release Windows build/steam_inhalt/FistusFest.exe
godot --headless --path . -s quellen/lizenz.gd -- build/steam_inhalt/LIZENZEN.txt
steamcmd +login <Konto> +run_app_build "$PWD/quellen/steam/app_build.vdf" +quit
```

`mitbild` steht in [ENTWICKLUNG.md](ENTWICKLUNG.md). Der Build liegt danach im Konto bereit, veröffentlicht wird er dort von Hand. Als Startoption wird einmal `FistusFest.exe` eingetragen.

### Steam-Cloud

Einzutragen auf der Seite „Steam Cloud" der App ([Anleitung](https://partner.steamgames.com/doc/features/cloud)), danach speichern und veröffentlichen. Betriebssystem jeweils „Cross-Platform", Unterordner nicht mit einbeziehen.

| Root | Unterordner | Muster |
|---|---|---|
| WinAppDataRoaming | `Godot/app_userdata/Fistus Fest` | `spielstand.*` |
| WinAppDataRoaming | `Godot/app_userdata/Fistus Fest/fotos` | `*.jpg` |

- Speicher je Nutzer 50 MB, höchstens 100 Dateien. Gebraucht werden bis zu 32 Fotos und zwei Dateien für den Spielstand.
- `einstellungen.cfg` und `gesehen.json` bleiben auf dem PC. Das Spiel braucht für die Cloud keinen Code.
- **Probe 1:** Zone 2 erreichen, beenden, den Abgleich durch Steam abwarten und auf einem zweiten PC starten. Gibt es keinen, vorher den Ordner `Fistus Fest` umbenennen. „Weitersaufen" führt an den Anfang von Zone 2, die Einstellungen stehen auf Standard.
- **Probe 2:** Das Spiel bis nach dem Abspann bringen, beenden, neu starten. „Weitersaufen" ist weg. Holt Steam den gelöschten Stand zurück, schreibt das Spiel dort statt zu löschen eine leere `spielstand.json`, sie gilt als kein Spielstand.

### Shop-Bilder

`python3 quellen/shop.py bilder` erzeugt alle Bilder aus der Titelszene (`--steam=<name>`), `fotos` die Screenshots, `film` den Film. `pruefen` vergleicht Maße und Format mit den Tabellen, beim Film auch die Länge, und endet mit Code 1, wenn etwas fehlt oder abweicht. Bilder und Screenshots liegen in `docs/steam/`, sie gehören ins Repository, gelangen aber nicht in die EXE. Der Film liegt in `build/steam/`.

| Bild bei Steam | Datei in `docs/steam/` | Pixel | Name | Ausschnitt x / y / Breite / Höhe | Logo |
|---|---|---|---|---|---|
| Header Capsule, Library Header | `header.png` | 920 × 430 | `header` | 0 / 0 / 99,9 / 83 | links oben, 280 breit bei 98, 6 |
| Small Capsule | `small.png` | 462 × 174 | `small` | 7,5 / 2 / 74,7 / 50 | links, 249 breit bei 9, 7 |
| Main Capsule | `main.png` | 1232 × 706 | `main` | 1 / 0 / 98,2 / 100 | links oben, 382 breit bei 123, 21 |
| Vertical Capsule | `vertical.png` | 748 × 896 | `vertical` | 28,5 / −42 / 62 / 132 | oben Mitte, 430 breit bei y 24 |
| Library Capsule | `library.png` | 600 × 900 | `library` | 32 / −50 / 52,5 / 140 | oben Mitte, 500 breit bei y 24 |
| Library Hero, ohne Text | `hero.png` | 3840 × 1240 | `hero` | eigene Kamera, siehe unten | – |
| Library Logo, transparent | `logo.png` | 1280 breit | – | `bilder/logo.png`, verkleinert | nur das Logo |
| Seitenhintergrund, freiwillig | `hintergrund.png` | 1438 × 810 | `hintergrund` | 0 / 0 / 99,9 / 100 | – |
| Shortcut Icon | `icon_256.png` | 256 × 256 | `icon` | Kopf wie beim Programmsymbol (Kapitel 23), auch ohne Pulver | – |
| App Icon | `icon_184.jpg` | 184 × 184 | `icon` | dasselbe auf Fläche #24082e | – |
| Screenshots | `screenshot_1.png` bis `screenshot_8.png` | 1920 × 1080 | – | siehe unten | – |

Quellen: [Shop](https://partner.steamgames.com/doc/store/assets/standard), [Bibliothek](https://partner.steamgames.com/doc/store/assets/libraryassets), [Icons](https://partner.steamgames.com/doc/store/assets/community).

- **Ausschnitt** in Prozent des normalen Titelbilds im Format 16:9, gemessen von links oben. Über 0 und 100 hinaus zeigt die Szene mehr Decke, dort müssen also Dachbalken und Lichterketten weitergehen. Gerendert wird genau dieser Teil, ohne die Kamera zu bewegen: `Camera3D` mit `PROJECTION_FRUSTUM`. Ist H = 2 × near × tan(29°), dann gilt `size` = H × Höhe ÷ 100, `frustum_offset.x` = H × 16 ÷ 9 × (x + Breite ÷ 2 − 50) ÷ 100 und `frustum_offset.y` = H × (50 − y − Höhe ÷ 2) ÷ 100.
- Stufe Hoch, doppelte Größe, danach mit Pillow (`LANCZOS`) verkleinert. Der Hero entsteht gleich in Endgröße. Der virtuelle Bildschirm dafür ist 3840 × 2160.
- **Hero:** Kamera 3,5 m vor Fistus' Gesicht, auf gleicher Höhe, Sichtfeld 20°. Das Gesicht liegt in der Bildmitte und ist etwa 29 % des Bilds hoch. So bleibt es im sicheren Bereich von 860 × 380 Pixeln. Was außer der Faust zwischen Kamera und Fistus steht, ist ausgeblendet. Das Logo wird bei Steam links unten daraufgesetzt.
- **Hintergrund:** ohne Fistus und den Gast im Hawaiihemd, 12 Pixel weichgezeichnet, 45 % Helligkeit.
- **Lesbarkeit:** Auch in 120 × 45 Pixeln muss das Logo der Small Capsule zu lesen sein.

### Fassung ohne Drogen und Blut (L-TECH-07)

Capsules und Bibliotheksbilder müssen für PG-13 geeignet sein, etwa ab 13 Jahren, und zeigen außer dem Spielnamen keinen Text, der Hero gar keinen ([Regeln](https://partner.steamgames.com/doc/store/assets/rules)). Auch bei Spielen nur für Erwachsene sind Nacktheit, extreme Gewalt, blutrünstige Bilder und andere Inhalte für Erwachsene darauf verboten ([Prüfung](https://partner.steamgames.com/doc/store/review_process)). Eine genauere Liste nennt Steam nicht, deshalb gilt diese für alle Bilder oben:

| In der Titelszene | In der Shop-Fassung |
|---|---|
| Joint in Fistus' Mund, Glut und Rauch | weg, der Mund grinst weiter |
| Pulver unter der Nase | weg |
| Bong, Gras, Pilze, Pillen, Pulver, Tütchen, Karte | weg. An ihren Plätzen liegen Pizza, Döner, kalte Pommes und leere rote Becher |
| Aschenbecher, Zigaretten, Kippen | weg |
| Blut auf Haut, Kleidung und Boden, fliegende Zähne | weg |
| Flecken von Kotze | weg. Das Hemd trägt nur die drei blassen Flecken der Stufe 1, Schnitt und Falten bleiben wie in Stufe 4 |
| Drei Liegende vor Albrecht | weg, die Menge schließt die Lücke |
| Zwei Prügelnde rechts | tanzen mit erhobenen Armen |
| Kopfstand-Gast am Bierfass | steht daneben und jubelt, das Fass bleibt |
| Faust in die Kamera, fliegender Gast im Hawaiihemd | bleiben. Die Faust trifft niemanden, der Gast hat keine Verletzung |
| Bärtiger auf dem Sofa | bleibt, schläft mit leeren Händen |
| Rote Augen, Augenringe, Zahnlücken | bleiben |
| Alkohol: Flasche in der Hand, Becher, Dosen, Flaschen | bleibt, die Regeln nennen ihn nicht. Etiketten sind leer |

`--steam` schaltet alles in dieser Tabelle um, die Titelszene selbst ändert sich nicht. Lehnt die Prüfung ein Bild trotzdem ab, wird zuerst die Flasche in Fistus' Hand zum roten Becher, danach verschwindet der fliegende Gast. Bild 1 selbst hat nur 1536 × 864 Pixel und reicht für die großen Formate nicht. Kommen später Errungenschaften dazu, müssen auch ihre Namen und Icons für alle Altersgruppen taugen ([Quelle](https://partner.steamgames.com/doc/features/achievements)).

### Screenshots

Echte Bilder aus dem Spiel mit allen Anzeigen, in 1920 × 1080 und Stufe Hoch, ohne eingefügten Text ([Vorgabe](https://partner.steamgames.com/doc/store/assets/standard)). Steam verlangt mindestens fünf. Bei Inhalten für Erwachsene sollen mindestens fünf ohne Gewalt, Blut und Anzügliches als „für alle Altersgruppen geeignet" markiert sein ([Prüfung](https://partner.steamgames.com/doc/store/review_process)). Das sind Nr. 1 bis 5. Standpunkte und Sprechblasen stehen als `shop_1` bis `shop_8` in `tests/fotos.cfg`.

| Nr. | Motiv | Sprechblase | Zustand | Alle Altersgruppen |
|---|---|---|---|---|
| 1 | Vorplatz: Schlange, Absperrband, Neonschild „Spitzer's Schuppen", Jannik und Kai, vorn der Gast im Hawaiihemd | Kai: „Der kommt hier nicht rein!" | Pegel 40, Stufe 1 | ja |
| 2 | Türprüfung mit Wasserwaage und drei Antworten | Kai: „Warum schwankst du?" | Pegel 50, Stufe 2, Bild 12° schief | ja |
| 3 | Tanzfläche mit Discokugel, Lasern und Menge, davor die aufgerichtete Krawatte | Krawatte: „Du bist nicht betrunken. Die Welt ist zu nüchtern." | Pegel 60, Stufe 2 | ja |
| 4 | Udo am Pult unter „UDOPIA", von der Tanzfläche aus | Udo: „Udo sieht euch. Udo fühlt euch. Udo verkauft auch T-Shirts." | Pegel 40, Stufe 2 | ja |
| 5 | Greta, an der Bar festgeklebt, mit Megafon, dahinter Spitzer am Zapfhahn | Greta: „ICH KLEBE HIER FREIWILLIG!" | Pegel 40, Stufe 2 | ja |
| 6 | große Prügelei: Jannik und Kai huckepack im Sturmlauf, Flasche in Fistus' Hand | Kai: „LINKS! Nein, dein anderes Links!" | Pegel 80, Stufe 3 | nein |
| 7 | VIP-Raum mit Till, Flipchart und vollem Tisch | Till: „Wir sind quasi Carsharing, nur für Socken." | Pegel 70, Stufe 3 | nein |
| 8 | Bühne: Udo in Phase 1, eine Schallplatte fliegt auf Fistus zu | Udo: „Das ist Vinyl! Das ist ORIGINAL!" | Pegel 90, Stufe 4 | nein |

In Nr. 1 bis 5 sind weder Drogen noch Rauchwaren, Blut oder Liegende im Bild, und niemand schlägt. Gäste mit Joint oder Zigarette und die beiden Prügelnden im Club bleiben dort ausgeblendet. Kein Bild zeigt Trip, Schild, Schlussparty oder Endabrechnung.

### Film

`build/steam/film.mp4`: 60 s, 1920 × 1080, 30 Bilder je Sekunde, H.264 mit 12 Mbit/s, Ton AAC, 48 kHz, stereo ([Vorgaben](https://partner.steamgames.com/doc/store/trailer)). Er zeigt nur Spielszenen in der Ich-Sicht mit Anzeigen und wird bei Steam als „Gameplay" eingetragen, nicht als für alle Altersgruppen geeignet. Er muss auch ohne Ton zu verstehen sein, in jeder Szene außer der letzten ist deshalb mindestens eine Sprechblase zu lesen.

| Zeit | Szene | Musik |
|---|---|---|
| 0–5 s | Hinterhof: Pflicht-Bier, die Krawatte richtet sich zum ersten Mal auf | `techno`, nur Bass |
| 5–11 s | Vorplatz: Bier aus dem Kofferraum klauen, einem Gast den Becher aus der Hand schlagen | `techno`, nur Bass |
| 11–17 s | Türprüfung: Wasserwaage kippt, falsche Antwort, Warnung | `techno`, nur Bass |
| 17–25 s | Club: Bierpong leer trinken, Vivi das Handy weghauen | `techno` |
| 25–33 s | große Prügelei: Flasche, Tritt, Sturmlauf des Huckepack-Duos in die Theke | `techno_schlaegerei` |
| 33–41 s | Albrecht: Glatze blendet, Griff und Wurf auf die Tanzfläche | `techno_schlaegerei` |
| 41–47 s | Backstage: einen Roadie packen und auf den nächsten werfen | `jazz` |
| 47–56 s | Bühne: Udo wirft Platten, eine fliegt zurück, der Lautsprecherturm kippt | `ingo` |
| 56–60 s | Logo auf #24082e | `ingo`, blendet aus |

- **Nicht zu sehen und zu hören:** Messer-Szene, Trip, Schild, Schlussparty, Endabrechnung und der Can-Can.
- **Aufnahme:** je Zeile außer der letzten ein Lauf mit `--eingaben=tests/film/<nr>.txt`, `--ohne_musik`, `--write-movie`, `--fixed-fps 30` und `--quit-after`. Das Skript nimmt vom Ende jedes Laufs die nötigen Sekunden, setzt sie mit ffmpeg zusammen und legt die Musik darunter, bei „nur Bass" mit `lowpass=f=120` (Kapitel 20). Die Logozeile entsteht aus `bilder/logo.png`.

### Altersangaben und Inhalte

- Der Fragebogen zu den Inhalten ist Pflicht. Alles, was im Build steckt, muss angegeben werden ([Quelle](https://partner.steamgames.com/doc/gettingstarted/contentsurvey)).
- **Ausziehen im Fragebogen angeben:** Bewusstlose lassen sich bis auf die Unterwäsche ausziehen. Keine Nacktheit, nichts Sexuelles, alle sichtbar erwachsen, Brust, Schritt und Po immer bedeckt. In Capsules, Shopbildern und Film kommt es nicht vor.
- **Deutschland:** Ohne Einstufung zeigt Steam das Spiel hier nicht an. Steams eigene Einstufung über den Fragebogen genügt, eine USK-Prüfung ist nicht nötig. Der Verkauf ist trotzdem nicht garantiert ([Quelle](https://partner.steamgames.com/doc/gettingstarted/contentsurvey/germany)).
- **Größtes Risiko ist L-SUBST-02:** Drogen machen stärker. Die [USK-Leitkriterien](https://usk.de/wp-content/uploads/2019/06/USK-Leitkriterien-2024-EN.pdf) bewerten Drogen als Leistungssteigerung kritisch. Indiziert werden kann, wer positive Wirkungen herausstellt und Folgen ausblendet ([BzKJ](https://www.bzkj.de/bzkj/indizierung/was-wird-indiziert/weitere-anerkannte-gruende)). Die Nachteile aus dem Lastenheft müssen deshalb deutlich spürbar sein.
- **Australien** verweigert die Freigabe bei illegalen Drogen, die mit Belohnungen verbunden sind ([Richtlinie](https://legislation.gov.au/F2023L01424/asmade/2023-10-27/text/original/pdf)). Vor der Veröffentlichung klären, ob dort verkauft wird.
- **Öffentliche Testversionen:** Wer Spiele online anbietet, muss auf eine Alterseinstufung und die Gründe hinweisen ([§ 5c JMStV](https://www.gesetze-bayern.de/Content/Document/JMStV-5c)). Sobald Testversionen Drogen oder Blut zeigen, gehört der Hinweis in den Begleittext. Ob die Pflicht für ein Hobbyprojekt voll greift, ist nicht belegt.

## 6. Werte und Texte

### Grundregeln

- Alles, was man beim Testen verändern will, steht in `werte/*.cfg`: Schaden, Zeiten, Mengen, Chancen, Reichweiten, Punkte. Im Code steht keine solche Zahl.
- Alle sichtbaren Texte stehen gesammelt in `texte/deutsch.txt`.
- Die Startwerte in den folgenden Kapiteln gelten zum Anlegen der Dateien. Danach zählt die Datei, nicht dieses Dokument.
- Zuerst gilt die eingepackte Datei, danach die gleichnamige im Ordner `werte` oder `texte` neben der EXE. Was dort fehlt, bleibt beim eingepackten Wert. Das ZIP jeder Testversion enthält beide Ordner, damit man Werte mit dem Editor ändern und das Spiel neu starten kann. Den Kopierschritt bekommt der Ablauf in `.github/workflows/testversion.yml`, sobald es die Ordner gibt.

### Format der Wertedateien

```
; Leichter Schlag mit der Faust
[leicht]
; Schaden je Treffer, normale Gäste haben 20 bis 45 Leben
schaden=8
; Reichweite in Metern
reichweite=1,5
betaeubt=nein
```

- Über jedem Wert steht ein kurzer deutscher Kommentar mit Einheit. Namen klein und ohne Umlaute.
- Komma und Punkt sind erlaubt. `ja` und `nein` sind Schalter, alles andere ist Text. ` ;` hinter einem Wert beginnt einen Kommentar.
- **Eigener Einleser** `skripte/kern/werte.gd` statt `ConfigFile`: `ConfigFile` verliert nach einer fehlerhaften Zeile alle folgenden Werte und liest `0,5` ohne Meldung als 0 (geprüft). Der eigene Einleser überspringt nur die fehlerhafte Zeile (als Versuch bestätigt).
- **Prüfung** gegen den eingepackten Wert: gleiche Art, Zahlen zwischen 0 und dem 20-Fachen des eingepackten Werts, bei eingepackter 0 höchstens 100. Ausnahme sind Lautstärken, ihre Namen enden auf `_db`: Sie dürfen immer von −60 bis 12 gehen. Unbekannte Namen werden gemeldet.
- **Fehler** beenden nie das Spiel. Es gilt der eingepackte Wert, die Meldung („kampf.cfg, Zeile 12: ‚abc' ist keine Zahl") steht im Protokoll und in Testversionen 10 Sekunden oben links.
- Zugriff im Code: `Werte.zahl("kampf", "leicht.schaden")`. Ein Test ruft jeden im Code verwendeten Namen ab und schlägt fehl, wenn einer in den Dateien fehlt.

| Datei | Inhalt | Kapitel |
|---|---|---|
| `fistus.cfg` | Bewegung, Leben, Pegel, Entzug, Harndrang, Wahnsinn, Wut | 7, 8 |
| `substanzen.cfg` | Wirkung und Dauer je Substanz, Mischungen, Kotzen, Blackout | 9 |
| `kampf.cfg` | Angriffe, Treffer, Freischaltungen, übertriebene Treffer | 10 |
| `welt.cfg` | Gegenstände, Nachschub, Klauen, Schnorren, Zerstören, Feuer | 11 |
| `figuren.cfg` | Gäste, besondere Figuren, Security, Roadies | 12 |
| `wahn.cfg` | Krawatte, Trugbilder, Häufigkeiten | 13 |
| `zonen.cfg` | Gästezahlen, Türprüfung, Aufhetzen, große Prügelei, Schlussparty | 14 |
| `bosse.cfg` | alle Bosse mit Abschnitten | 15 |
| `szenen.cfg` | Dauer der Szenen und Einstellungen | 16 |
| `sprache.cfg` | Lallen je Pegelstufe | 17 |
| `punkte.cfg` | Punkte, Kombi, Titel, Ränge | 18 |
| `ton.cfg` | Lautstärken der Gruppen, Tempo der Musik | 20 |

### Textdatei

```
[beleidigung.jeder]
Halt die Fresse, du aufgeplatzte Mülltüte!
Was glotzt du so, du Arschgeige?

[tuersteher.streit]
Kai: Der kommt hier nicht rein! / Jannik: Wer? / Kai: DER! / Jannik: Ach, der.

[tafel.treten]
Treten: {taste:treten}. Das Ziel ist vorher nicht zu befragen.
```

- Jede Zeile unter einer Überschrift ist eine Variante. ` / ` trennt die Teile eines Dialogs, ein Name mit Doppelpunkt davor nennt den Sprecher. Als Name gilt nur, was unter `[sprecher]` am Anfang der Datei steht, „Treten:" gehört also zum Text.
- `{taste:…}` zeigt immer die eingestellte Taste, gezeichnet als Kappe, Maustasten als kleine Maus mit roter Taste (`Tastentext`, `Kappe`, im Raum `Kappenschild`). `{taste:benutzen:halten}` füllt darunter einen Balken, `{taste:hals:schnell}` hämmert. `{taste:=F1}` ist eine feste Beschriftung, `{taste:umsehen}` die bewegte Maus. In Szenen und Minispielen pocht die Kappe. Texte liefern die Klammer unverändert, erst die Beschriftung macht die Kappe daraus: Nichts im Spiel setzt einen Tastennamen als Text (`test_tasten`).
- `Texte.zufall(…)` wiederholt die zuletzt benutzte Hälfte der Varianten nicht, bei zwei Varianten wechselt es ab.
- Alle Texte aus Anhang A des Lastenhefts und aus Kapitel 22 stehen wörtlich darin. Ein Test liest beide Quellen und meldet, was fehlt: jeden Text in Anführungszeichen, dazu die Einblendungen aus A.16 und die Ränge aus A.17. Für `{taste:…}` setzt er die Standardtasten ein.

## 7. Steuerung, Kamera und Bewegung

### Tasten

Alle Tasten lassen sich ändern (Kapitel 19), nur Esc ist fest.

| Aktion | Standard | Verhalten |
|---|---|---|
| Gehen | W A S D | |
| Rennen | Umschalt, halten | in den Einstellungen auch als Umschalter |
| Ausweichen | Leertaste | torkelt in Laufrichtung zur Seite. Auf der Schlussparty tanzt Fistus damit (Tanz-Taste aus L-ENDE-01) |
| Schlagen | linke Maustaste | kurz: leichter Schlag. Ab 0,35 s halten: ausholen, Loslassen schlägt schwer zu. Mit einem Gepackten: schwingen |
| Konsumieren | rechte Maustaste | trinkt, raucht, schluckt oder isst, was in der Hand ist |
| Benutzen | E | kurz: nehmen, klauen, durchsuchen, zapfen, sich anstellen. 0,8 s halten bei Liegenden: ausziehen. Hält er etwas und steht vor einem Gast der Warteschlange mit leeren Händen, drückt er es ihm in die Hand |
| Treten | F | |
| Zustechen | Q | erst nach der Messer-Szene |
| Kopfnuss | B | erst nach KOPFNUSS. Kurzer Satz nach vorn, auch mit etwas in der Hand, 4 s Abklingzeit |
| Packen | R | erst nach AM KRAGEN PACKEN. Noch einmal R lässt los |
| Werfen | G | wirft die Sache in der Hand oder den gepackten Gegner |
| Amoklauf | V | nur bei voller Wut-Anzeige. So lange er läuft, sind Schlagen, Konsumieren, Treten und Beleidigen umgedeutet (Kapitel 10) |
| Pinkeln | X, halten | |
| Beleidigen | C | |
| Schnorren | T | |
| Nach dem Lied fragen | Z | |
| Wegschnippen | H | Zigarette oder Joint aus dem Mund |
| Finger in den Hals | K | |
| Karte | M | zieht den Bierdeckel hervor und steckt ihn wieder weg (Kapitel 19) |
| Antwort 1, 2, 3 | 1, 2, 3 | nur bei der Türprüfung und bei Befehlen als Udo |
| Pause | Esc | fest |

**Namen in Texten und im Code:** `vor`, `links`, `zurueck`, `rechts`, `rennen`, `ausweichen`, `schlagen`, `konsumieren`, `benutzen`, `treten`, `zustechen`, `kopfnuss`, `packen`, `werfen`, `raserei`, `pinkeln`, `beleidigen`, `schnorren`, `lied`, `schnippen`, `hals`, `karte`, `antwort_1` bis `antwort_3`, `pause`.

**Deutsche Tastatur:** Gespeichert wird die Lage einer Taste. Das deutsche Z ist deshalb `KEY_Y`. Godot nennt Tasten englisch (Shift, Space), eine Liste unter `[tasten]` in der Textdatei übersetzt sie: Umschalttaste, Leertaste, Strg, Alt, Eingabe, Rücktaste, Entf, Einfg, Pos1, Ende, Bild auf, Bild ab, Feststelltaste, Pfeil hoch, runter, links und rechts, linke, rechte und mittlere Maustaste, Mausrad hoch und runter.

Bei der Türprüfung hält die Maus das Gleichgewicht (Kapitel 14). Beim Rauswurf hämmert man zum Losreißen auf die Ausweichen-Taste.

### Zielen und Benutzen

- Benutzbar ist, was höchstens 2,2 m entfernt und höchstens 20° neben der Bildmitte liegt. Bei Hohem wie Bong, Zapfhahn und Shake zählt die ganze Höhe. Bei mehreren Dingen gewinnt das mit dem kleinsten Winkel. Durch Wände, Decken und Laufstege greift er nicht, über Möbel unter Augenhöhe schon (`verdeckt` in `haende.gd`).
- Es bekommt einen hellen Rand, daneben steht kurz die Taste und was passiert („E Bier klauen"). Schaut gerade jemand hin, steht ein kleines Auge davor.
- In der Bildmitte sitzt nur ein kleiner Punkt.

### Kamera

- Augenhöhe 1,66 m, Sichtfeld 81° senkrecht (rund 113° waagerecht bei 16:9, entspricht 0,74-fachem Zoom gegenüber 65°), Blick 80° nach oben und unten.
- Mausempfindlichkeit 0,0022 rad je Pixel mal Einstellung (0,2 bis 3,0, Standard 1,0).
- Kopfwippen 1,5 cm beim Gehen, 3 cm beim Rennen. Schwanken nach Pegel: Rollwinkel bis ±4° bei 100 %, mit 0,25 Hz.
- **Immer im Bild:** beide Hände mit einzelnen Fingern (`modelle/haende.glb`: Faust, Griff, offen, locker, Mittelfinger), links mit der Sache darin.
- **Ich-Sicht:** `IchSicht` (ein `SkeletonModifier3D`) führt Arme, Hände und Trittbein auf Bahnen im Kameraraum, damit jede Handlung im Bild liegt: Schläge, Tritt, Kopfnuss, Messer, Wurf, Greifen, Trinken, Beleidigen, Pinkeln. Regeln und Treffer hängen nicht davon ab, `Fistus.blick()` kommt aus Drehung und Neigung.
- **Herunterschauen** zeigt den eigenen Körper: Hemd, Krawatte, Gürtel, Beine, Schuhe. Der Strahl beim Pinkeln folgt der Blickneigung.
- **Taumeln:** Nur beim Gehen und Rennen pendelt die Hüfte, die Knie geben seitlich nach, der Oberkörper hält dagegen. Weg, Tempo und Zielrichtung bleiben unverändert (`kamera.taumeln_weite`, `kamera.taumeln_rollen`).
- **Glätten:** Die Regeln rechnen mit 60 Hz, Kamera und Figuren gleiten dazwischen.
- **Linksklick auf eine Sache** im gelben Ring nimmt sie, wenn niemand davorsteht und kein Kampf läuft.
- Wer nach unten schaut, sieht Hemd, Krawatte und Beine. Den Kopf blendet die Ich-Kamera aus (Kapitel 21).

### Bewegung

| Wert | Startwert |
|---|---|
| Gehen / Rennen | 3,6 / 5,8 m/s, seitlich ×0,9, rückwärts ×0,7 |
| Körper | Kapsel, Radius 0,35 m, Höhe 1,8 m, steigt Stufen bis 0,3 m |
| Ausweichen | 2,2 m in 0,35 s, unverwundbar von 0,05 bis 0,35 s, danach 0,8 s Pause, Kamera kippt 8° |
| Ausweichen ohne Laufrichtung | zufällig links oder rechts |
| Torkeln | ab 40 % Pegel seitliche Drift, bis 0,6 m/s bei 100 %, bei Schnaps doppelt |
| Mondschwerkraft | Schwerkraft ×0,17, jeder Schritt wird ein hoher Hüpfer |

Springen gibt es nicht. Zonen sind durch Wände, Zäune und Gedränge begrenzt, nie durch unsichtbare Wände im Freien.

### Zustände von Fistus

Es gilt immer der oberste zutreffende Zustand.

| Zustand | Auslöser | Was noch geht | Ende |
|---|---|---|---|
| Szene | Kapitel 16 | überspringen ab dem zweiten Sehen | Ende der Szene |
| Blackout | Kapitel 9 | nichts | Aufwachen |
| Türprüfung | Kapitel 14 | Gleichgewicht, Antworten, beleidigen, schlagen, treten, zustechen, werfen. Trifft ein Angriff einen der Türsteher, endet die Prüfung und der Kampf beginnt | Prüfung geschafft, erwischt oder Kampf |
| Amoklauf | V | voll steuerbar, unverwundbar | nach 12 bis 18 s, dann schnauft er 1 s |
| Gehalten | Rauswurf, Kai am Bein, Albrechts Griff | Rauswurf: umsehen und hämmern (Kapitel 12). Kai: gehen ×0,3, schlagen, ein Losreißversuch je Ausholen (Kapitel 15). Griff: nichts | losgerissen oder geworfen |
| Am Boden | geworfen, umgerannt | nichts, unverwundbar | nach 1,2 s |
| Kotzen | Kapitel 9 | nichts, unverwundbar | nach 3,5 s |
| Krampf | Entzug Stufe 2 | umsehen | nach 0,8 s |
| Taumeln | Treffer | gehen ×0,5 | nach 0,3 s |
| Überschäumen | Pegel über 100 % | gehen, ausweichen, Finger in den Hals | nach 12,5 s oder Rettung |
| Trippeln | Harndrang 100 % | alles außer rennen, Tempo ×0,7 | pinkeln oder Hose nass |
| Handlung | schlagen, trinken, pinkeln, schnorren | gehen (Schlag ×0,6, Trinken ×0,5, Pinkeln ×0,4) | Ende der Handlung. Ausweichen bricht jede Handlung ab, eine angefangene Flasche bleibt dabei voll |
| Frei | sonst | alles | |

Treffer und Krämpfe brechen keine Handlung ab, trinken geht also mitten im Kampf. Ein Griff oder Sturz bricht sie ab, die Sache bleibt dabei voll in der Hand.

## 8. Körperwerte von Fistus

| Wert | Bereich | Steigt durch | Sinkt durch |
|---|---|---|---|
| Leben | 0–100, Start 100 | Bier, räudiges Essen, Shake | Treffer, Feuer, Entzug Stufe 2. Kommt nie von allein zurück |
| Pegel | 0–130 %, Start 0 | Alkohol, Drogen | Zeit, Kotzen, Pinkeln, Rauswurf, Blackout |
| Harndrang | 0–100 % | Trinken | Pinkeln |
| Wahnsinn | 0–100 | Taten, Drogen, Alkohol | nie |
| Wut | 0–100 | Treffer und Konsum, erst ab gelerntem Amoklauf | Amoklauf setzt auf 0 |

### Leben (L-WERT-04, L-WERT-05)

- Bier heilt 8, kalte Pommes 10, Bratwurst 12, Pizza 14, Döner 18, der Shake 20. Dazu die Fundgerichte: Gurke in der Socke 12, Keule mit Pflaster 15, Burger mit Schuhabdruck und Fischbrötchen vom Vortag 16, Mettigel 18, Torte mit Kippe 20. Alles andere heilt nicht.
- **Fundgerichte (`fundessen.gd`):** In den Zonen 1 bis 3 liegen je sechs, in Zone 4 drei gleichzeitig, verteilt auf 15, 15, 16 und 8 Stellen. Jedes steht auf einem Halter, der nicht dorthin gehört: Hütchen, Gummistiefel, Pokal, Klobürste oder an einer Schnur von der Decke. Fliegen und grüne Stinkfahnen zeigen es von Weitem. Gegessenes taucht nach 35 s an einer anderen Stelle wieder auf, nie im Blickfeld.
- **Schwierigkeit:** Schaden, den Figuren Fistus zufügen, zählt ×0,6 (`erlitten` in `fistus.cfg`). Das ist der eine Regler, um das ganze Spiel leichter oder schwerer zu machen. Die Tabellen nennen den Wert davor. Feuer, Pyrotechnik, der Lautsprecherturm, Entzug und Rauswurf zählen voll.
- Bei 0 folgt die Niederlage (Kapitel 16). Nach jedem Treffer ist Fistus 0,4 s geschützt.

### Pegel und Stärke (L-WERT-01, L-WERT-06)

- Der Pegel sinkt um 0,476 % je Sekunde, also von 100 auf 0 in 3,5 Minuten. Im Kampf sinkt er 1,5-mal so schnell. Kampf heißt: Ein Gegner greift Fistus an, oder in den letzten 5 Sekunden gab es einen Treffer.
- Konsum hebt den Pegel innerhalb von 1,5 s nach dem Schlucken.
- Auf einen Schlag sinkt er durch Kotzen (15), Finger in den Hals (25), Pinkeln bei vollem Drang (8) und den Rauswurf (10).
- **Schaden = Grundwert × Stärke × Zustand des Gegners.**
  Stärke = (0,5 + Pegel ÷ 100) × (1 + 0,1 × Wahnsinnsstufe) × Substanzen. Der Pegel zählt höchstens als 100.

| Pegel | Stufe 1 | Stufe 2 | Stufe 3 | Stufe 4 |
|---|---|---|---|---|
| 0 % | 0,55 | 0,60 | 0,65 | 0,70 |
| 50 % | 1,10 | 1,20 | 1,30 | 1,40 |
| 100 % | 1,65 | 1,80 | 1,95 | 2,10 |

So sind Bosse nüchtern kaum zu schaffen (L-ZONE-05), ohne dass es eine Sperre gibt.

### Entzug (L-WERT-07)

| Stufe | Beginn | Wirkung |
|---|---|---|
| 1 | sofort bei 0 % | Stärke ×0,7, Tempo ×0,85, Bild zu 60 % grau, Hände zittern, Schweiß, alle 8 s ein Jammerspruch |
| 2 | nach 20 s | zusätzlich 2 Leben je Sekunde weg, alle 6 s ein Krampf von 0,8 s, Bild zu 90 % grau. Nach höchstens 50 s folgt die Niederlage |

- Alles Konsumierbare im Umkreis von 25 m leuchtet, auch durch Wände, Essen deutlich schwächer.
- Jeder Schluck Alkohol und jede Droge beendet den Entzug sofort. Essen nicht.
- Keinen Entzug gibt es vor dem Pflicht-Bier, bei der Türprüfung, in Szenen, im Trip und auf der Schlussparty.

### Harndrang (L-ASO-01, L-ASO-10)

- Bier +20, Bierpong +60, Reste +12, Schnaps und Hanfschnaps +6.
- Der Strahl verbraucht 12 % je Sekunde und reicht 2,5 m. Auch bei leerer Blase kommen 1,5 s, danach 10 s Pause.
- Eine Figur gilt nach 0,5 s im Strahl als angepinkelt. Sonst zählt der Strahl am Ende einmal als „Öffentliches Urinieren", in Klo oder Pinkelbecken als „Bestimmungsgemäßer Gebrauch". Gegen ein Dixi-Klo zählt es wie überall.
- Pfützen haben 15 ungleiche Ecken, einen gewölbten dunkleren Rand, nassen Glanz und Spritzer drumherum. Die nach dem Kotzen ist trüb und voller Brocken.
- Je Sekunde entsteht eine Pfütze mit 0,4 bis 0,9 m Radius, sie bleibt 60 s. Wer hindurchläuft, rutscht zu 60 % aus und liegt 1,5 s. Bosse taumeln nur 0,8 s. Fistus rutscht nicht aus.
- Bei 100 % trippelt er 30 s mit verschränkten Beinen. Danach macht er sich in die Hose: Harndrang 0, Pegel −8, 90 s nasse Hose. So lange quatschen die Schritte, Gäste im Umkreis von 3 m weichen aus, Schnorren klappt nie, und an der Hose ist ein dunkler Fleck zu sehen (Kapitel 21). Niederlage, geladener Stand und Blackout beenden das sofort.

### Wahnsinn (L-WERT-02, L-WERT-03, L-WAHN-02, L-ZONE-10)

| Stufe | ab | Zone | Obergrenze in der Zone |
|---|---|---|---|
| 1 | erstem Bier | 1 | 35 (Stufe 2) |
| 2 | 20 | 2 | 80 (Stufe 3) |
| 3 | 55 | 3 | 100 |
| 4 | 85 | 4 | 100 |

| Anlass | Zuwachs |
|---|---|
| Schandtat, die Fistus in diesem Durchgang zum ersten Mal begeht | 3 |
| Schandtat, die er schon kennt | 1, je Art höchstens alle 5 s |
| Alkohol | 0,5 |
| Droge | 2 |
| Gegner oder Gast K. o. | 1,5 |
| Töten | 3 |
| Wunsch der Krawatte erfüllt | 5 |
| Boss besiegt | 5 |
| Treffer gegen Udo, der ihm schadet | 1 |

Ein K. o. oder Mord bringt beides, die Schandtat und die eigene Zeile. Zu Beginn der dritten Phase gegen Udo steigt er auf mindestens 85. Zuwachs über der Obergrenze verfällt.

### Wut (L-KAMPF-13)

Die Anzeige erscheint erst, wenn der Amoklauf gelernt ist. Jeder ausgeteilte oder eingesteckte Treffer +3, Konsum +5, kein Abbau. Sie ist damit im Kampf etwa alle 40 s voll. In Phase 3 gegen Udo gelten eigene Werte (Kapitel 15).

### Start und Neustart

| Anlass | Leben | Pegel | Harndrang | Wirkungen |
|---|---|---|---|---|
| Neues Spiel | 100 | 0 | 0 | keine |
| Neue Zone | bleibt | bleibt | bleibt | bleiben |
| Niederlage oder Rauswurf | 100 | bleibt, mindestens 25, höchstens knapp unter der Überdosis | 0 | keine |
| „Zone neu starten", geladener Spielstand | 100 | wie gespeichert, mindestens 25 | 0 | keine |
| Nach einem Blackout | bleibt | 45 | bleibt | keine |

**Zwischenspeicher** (`Zone.zwischenspeicher`): Kurz steht „Gespeichert" im Bild. Ein Neustart dort ist immer schaffbar: Leben 100, volle Bierkästen in Reichweite. Die nächste Zone löscht ihn.

| Kennung | Auslöser | Neustart |
|---|---|---|
| `tuersteher` | Kampf gegen Jannik und Kai beginnt | vor der Tür, beide in Wartestellung |
| `pruegelei` | alle Bedingungen für die große Prügelei erfüllt | am Rand der Tanzfläche |
| `broesel` | Prügelei gewonnen | vor Albrecht |
| `lager` | Holger flieht in sein Lager | vor der Lagertür, Holger mit dem Leben von vorher |
| keine | Bühne | Zonenanfang, Udo steht sofort da |

Nach jeder zweiten Niederlage in einer Zone gibt die Krawatte ihre Hinweise noch einmal.

Die Sache in der Hand, die Wut und was im Mund steckt, bleiben beim Zonenwechsel. Nach Niederlage und Laden sind sie weg, nach einem Blackout ist nur die Hand leer.

## 9. Substanzen

### Konsumieren (L-SUBST-01, L-ASO-03)

| Sache | Dauer | Pegel | Harndrang | Heilt | Danach |
|---|---|---|---|---|---|
| Bier aus Flasche, Dose oder Becher | 1,6 s | +12, Radler und Hugo +6, alkoholfreies 0 | +20 | 8 | leeres Gefäß bleibt in der Hand |
| Direkt vom Zapfhahn, mit E | 1,6 s je Zug | +12 | +20 | 8 | Hand bleibt, wie sie ist |
| Schnaps, Gin | 0,9 s | +25 | +6 | – | Flasche hat 2 Portionen, dann bleibt sie leer in der Hand |
| Bio-Hanfschnaps | 1,2 s | +30 | +6 | – | eine Portion, Einmachglas zählt wie eine leere Flasche |
| Reste, auch mit Kippe drin | 0,8 s | +8 | +12 | – | leeres Gefäß |
| Bierpong, mit E | 5 s | +40 | +60 | 8 | nach 4 Minuten stehen neue Becher da |
| Joint | 1,5 s | +8 | – | – | Joint bleibt im Mund |
| Bong, mit E am Tisch | 2,5 s | +8 | – | – | nach 60 s wieder gestopft |
| Kokain | 1,2 s | +8 | – | – | weg |
| Pilz | 1,0 s | +8 | – | – | weg |
| Bunte Pille | 0,7 s | +8 | – | – | weg |
| Räudiges Essen | 2,0 s | – | – | Kapitel 8 | weg |
| Shake von Albrecht | 2,5 s | – | – | 20 | weg |

Die Dauer ist die Zeit bis zur Wirkung. Die ganze Bewegung in der Ich-Sicht dauert höchstens 1 s länger.

Die Bewegung dauert länger als früher, die Wirkung kommt trotzdem zur selben Zeit (`wirkt` in `substanzen.cfg`). Danach nimmt er die Sache nur noch herunter. Schlagen, Ausweichen, Werfen, Greifen und der nächste Schluck brechen das Absetzen sofort ab.

**Bewegung je Substanz** (`konsum.gd`, Hilfsdinge in `schauding.gd`), immer ganz im Bild:

| Sache | Bewegung |
|---|---|
| Flasche, Dose, Becher | jeweils eigener Griff, sichtbare Flüssigkeit mit Schaum, der Füllstand sinkt mit jedem Schluck |
| Schnaps, Gin | am Hals gegriffen, kurzer Ruck in den Nacken, danach schüttelt es ihn. Nach dem ersten Schluck halb leer |
| Essen | drei Bisse, jeder nimmt sichtbar etwas weg, dazu Krümel |
| Pille, Pilz, Pulver | Pille aus der offenen Hand, Pilz abbeißen und kauen, Pulver mit dem Schein hochziehen |
| Joint, Zigarette | Flamme, Glut beim Ziehen, Asche, ausgeatmeter Rauch |
| Bong | mit beiden Händen vom Tisch, anzünden, Wasser blubbert, Rauch füllt das Rohr, dicke Wolke mit Husten, zurückstellen |
| Zapfhahn, Bierpong, Shake | Kopf unter den Hahn, Becher für Becher, Humpen mit Schaum |

Pflicht-Bier, Zapfhahn, Reste und Bierpong wirken wie Bier. Alkoholfreies Bier heilt nicht, wirkt nicht und beendet keinen Entzug, Fistus flucht nur darüber („Bierwahl" in A.1). Beim Schnorren gibt ein „Schluck" 6 % Pegel ohne weitere Wirkung, ein „Zug" 4 % und 20 Sekunden Cannabis.

### Wirkung (L-SUBST-02)

| Substanz | Dauer | Vorteil | Nachteil |
|---|---|---|---|
| Bier | 60 s | heilt | alle 8–14 s ein Rülpser, alle Gäste im Umkreis von 6 m schauen 2 s lang her |
| Schnaps | 35 s | Stärke ×1,3 | Torkeln doppelt, Schläge weichen zufällig bis 12° ab |
| Cannabis | 40 s | erlittener Schaden ×0,6, Gegner bewegen sich ×0,7 | eigenes Lauf- und Schlagtempo ×0,75 |
| Kokain | 15 s | Lauf- und Schlagtempo ×1,6 | danach 12 s Absturz: Stärke ×0,7, Tempo ×0,9. Erscheinungen kommen 60 s lang doppelt so oft |
| Pilze | 60 s | Beute im Umkreis von 15 m und offene Gegner leuchten golden | alle 10 s bis zu drei Schein-Gegner (Kapitel 13) |
| Bunte Pillen | 20 s | Zufall | Zufall |

- Dieselbe Substanz noch einmal setzt nur ihre Dauer zurück. Verschiedene laufen gleichzeitig, ihre Faktoren werden multipliziert. Grenzen: Tempo ×0,5 bis ×1,8, Stärke aus Substanzen ×0,5 bis ×2,5.
- Zigaretten haben keine Wirkung. Zigarette und Joint glimmen im Mund, bis Fistus sie wegschnippt. Eine neue ersetzt die alte.

**Pillen**, jede mit derselben Chance, nie zweimal hintereinander gleich:

| Effekt | Wirkung |
|---|---|
| Superkraft | Stärke ×2, Getroffene fliegen 6 m |
| Riesige Fäuste | Fäuste dreimal so groß, Reichweite +1 m, trifft alles vor ihm |
| Mondschwerkraft | jeder Schritt ein hoher Hüpfer (Kapitel 7), auch Getroffene schweben |
| Vertauschte Steuerung | vor und zurück sowie links und rechts sind vertauscht, die Maus nicht |
| Riesenköpfe | Köpfe aller anderen Figuren dreimal so groß und entsprechend leicht zu treffen |

### Bild und Ton

Ein Vollbild-Shader mit einem Regler je Substanz, Überblendung 1 s. Der Ton läuft über Effekte auf einem eigenen Audiobus.

| Substanz | Bild | Ton |
|---|---|---|
| Bier | Rollen ±1,5° mit 0,2 Hz | Gluckern, Rülpser |
| Schnaps | zweites Bild, 2,5 % der Bildbreite versetzt, 35 % Deckkraft, Rollen ±4° | Tiefpass 2.500 Hz, Husten |
| Cannabis | Grünstich 20 %, Sättigung −25 %, Dunst | Tiefpass 1.800 Hz, Hall, Kichern |
| Kokain | Kontrast +35 %, nachgeschärft, dunkler Rand als Tunnelblick | Herzschlag mit 140 je Minute, Schniefen, Höhen +4 dB |
| Pilze | Bild wellt sich um 1,2 % mit 0,3 Hz, Farbton wandert in 12 s einmal rundherum, Deckkraft 35 % | Musik leiert um ±6 % |
| Pillen | Sättigung +50 %, Lichter ziehen Spuren | Bass +6 dB |

### Besondere Mischungen (L-SUBST-06)

Sie lösen aus, sobald beide Substanzen gleichzeitig wirken. Ihr Name steht dann 2,5 s groß im Bild. Danach hat diese Mischung 60 s Pause und löst erst durch neuen Konsum wieder aus. Entstehen zwei zugleich, kommen sie nacheinander. Hanfschnaps zählt als Schnaps und als Cannabis.

| Name | Zutaten | Dauer | Effekt |
|---|---|---|---|
| Raketentreibstoff | Schnaps + Kokain | 15 s | Getroffene fliegen 8 m, Fistus rutscht bei jedem Schlag 1,5 m rückwärts |
| Rülpsbombe | Bier + Schnaps | sofort | nach 1,2 s Luftholen fallen alle im Umkreis von 7 m um und liegen 3 s, 5 Schaden. Bosse taumeln nur. Für niemanden zählt sie als Angriff: Wer nicht schon kämpft, steht auf und meckert, Kämpfe beginnen dadurch nicht, der Ärger steigt wie bei jeder gesehenen Schandtat |
| Stammtischphilosoph | Cannabis + Pilze | 8 s | Gegner im Umkreis von 8 m bleiben stehen, hören zu und sind offen. Dazu kommen zwei Sprüche aus A.5. Wer getroffen wird, wacht auf |
| Wackelkontakt | Kokain + Cannabis | 12 s | die Zeit springt alle 0,8–1,6 s zwischen ×0,4 und ×1,6 |

### Kotzen (L-SUBST-07, L-SUBST-08)

- Ab 70 % Pegel würfelt das Spiel alle 30 s: Chance 15 %, ab 85 % Pegel 30 %. Jeder Rest, den er in den letzten 60 s getrunken hat, erhöht die Chance um 20 Prozentpunkte, höchstens um 60. Nach dem Kotzen ist 90 s Ruhe.
- **Szene, 3,5 s:** Die Kamera springt 2,9 m schräg vor Fistus. Er krümmt sich, kotzt laut auf den Boden, wischt sich den Mund und sagt einen Spruch aus A.5. Das Spiel läuft weiter, er ist unverwundbar, niemand greift an. Gäste weichen auf 3 m zurück.
- **Schwall:** Er kommt in zwei Schüben aus dem Mund, 2 bis 5 cm dick, mit Klumpen und bunten Brocken, die am Boden wegspritzen (`Strahl` mit `schwall`).
- Danach Pegel −15 und eine Pfütze mit 1 m Radius. Sie bleibt 60 s, Gegner rutschen darauf aus wie auf der Pinkelpfütze (Kapitel 8).
- **Finger in den Hals:** jederzeit mit K. Nach 1,2 s folgt dieselbe Szene, Pegel −25.
- Kein Kotzen gibt es bei der Türprüfung, in Szenen, im Amoklauf, wenn Fistus gehalten wird, im Trip und auf der Schlussparty.

### Überschäumen und Blackout (L-SUBST-03 bis 05, L-BLACK-01 bis 06)

- Über 100 % schäumt das Bierglas 12,5 s über, das Bild verschwimmt. In der Mitte unten steht ein großer Kasten mit der Taste für den Finger in den Hals und der ablaufenden Zeit, Sprechblasen weichen ihm aus. Nur Kotzen rettet, dann aber immer: Danach liegt der Pegel bei höchstens 90 %. Bloßes Absinken hilft nicht. Sonst folgt der Blackout. Im Amoklauf und solange Fistus gehalten wird, steht die Uhr.
- Bei Türprüfung, Trip und Schlussparty bleibt der Pegel bei 100 % stehen, es gibt keinen Blackout.

| Zeit | Ablauf |
|---|---|
| 0–1,5 s | Knie geben nach, Bild kippt zur Seite, Ton wird dumpf, Schwarz |
| 1,5–5 s | Texttafel „FILMRISS" mit einem Spruch aus A.5, dazu Schnarchen und fernes Gelächter |
| 5–8 s | Außenansicht: Fistus am Aufwach-Ort mit dem Fundstück |
| ab 8 s | Ich-Sicht, „{taste:benutzen} aufstehen". Er befreit sich in 1,5 s |

- **Danach:** Pegel 45 %, Leben unverändert, alle Substanzen beendet, Security-Ärger 0, Hand leer, 5 s Schutz vor Angriffen.
- **Aufwach-Ort:** zufällig einer von zwei je Zone, nicht zweimal hintereinander derselbe. Brennt der gewählte gerade, gilt der andere.

| Zone | Ort 1 | Ort 2 |
|---|---|---|
| Draußen | im umgekippten Dixi-Klo, das wieder umfällt, falls es stand | zugedeckt im Lastenrad. Bio-Bernd erzählt von Hafermilch. Ist er K. o., tot oder gegangen, schwebt seine Sprechblase trotzdem über dem Rad. Ist das Rad umgekippt, steht es dafür wieder |
| Club | an der Discokugel, die sich langsam dreht. Aufstehen lässt ihn auf die Tanzfläche plumpsen | im Arm des Bärtigen auf dem Sofa, auch auf dem verrußten |
| Backstage | zusammengefaltet im Plattenkoffer in Udos Garderobe | mit dem Kopf durch Udos Porträt gesteckt |
| Bühne | in der Basstrommel, während ein Roadie weiterspielt | in den Vorhang eingerollt über der Bühne |

- **Fundstück:** zufällig eines der fünf aus L-BLACK-05, das er gerade nicht trägt. Es ersetzt, was er an dieser Körperstelle trägt.
- **Im Bosskampf und in der großen Prügelei:** Die Gegner erholen sich um 20 % ihres vollen Lebens, fallen aber nie in eine frühere Phase oder Welle zurück. Sie warten, bis Fistus wieder da ist oder angreift.

## 10. Kampf

### Angriffe von Fistus (L-KAMPF-01, L-KAMPF-05, L-KAMPF-08, L-KAMPF-14)

Die linke Hand hält die Sache, die rechte ist Faust und Messerhand. Der Schaden wird nach Kapitel 8 mit Pegel und Wahnsinn verrechnet.

| Angriff | Schaden | Reichweite | Dauer | Wirkung | Tötet |
|---|---|---|---|---|---|
| Leichter Schlag | 8 | 1,5 m | 0,42 s | Gegner taumelt 0,35 s. Leere Hände schlagen abwechselnd, mit einer Sache in der Hand nur die rechte | nein |
| Schwerer Schlag | 18 | 1,6 m | 0,35 s ausholen, 0,5 s | taumelt 0,8 s, Rückstoß 1,5 m | nein |
| Kopfnuss, eigene Taste (B), auch mit etwas in der Hand | 28 | 1,3 m, mit 1,2 m Satz nach vorn | 0,5 s, danach 4 s Pause | taumelt 2 s mit blutiger Nase, der nächste Treffer zählt doppelt | nein |
| Tritt | 12 | 1,7 m | 0,7 s | Rückstoß 3 m, wirft Einrichtung um | nein |
| Ganze Flasche | 25 | 1,7 m | 0,55 s | betäubt 1 s, bricht auf dem Kopf ab | nein |
| Zersplitterte Flasche | 35, Bosse halb | 1,6 m | 0,5 s | Stich nach vorn, viel Blut, nach drei Stichen weg | ja |
| Dose | 10 | 1,6 m | 0,42 s | Dose ist danach zerknüllt und weg | nein |
| Becher | 5 | 1,6 m | 0,42 s | voll: Inhalt ins Gesicht, Gegner sieht 1,5 s nichts und ist offen. Danach ist er weg | nein |
| Messer | 30, Bosse ×0,8 | 1,5 m | 0,7 s | viel Blut | ja |
| Wurf: Flasche, Dose, Becher, anderes | 20, 8, 4, 2 | 12 m | 0,5 s | Flaschen zerspringen | nein |
| Gepackten schwingen | 22 | 2,2 m, 180° nach vorn | 0,8 s | trifft alle, der Gepackte ist nach drei Schwüngen K. o. | nein |
| Gepackten werfen | 30 für ihn und jeden Getroffenen | 7 m | 0,6 s | | nein |
| Amoklauf | 22 je Schlag, Bosse und Zwischengegner halb | siehe unten | siehe unten | alle fallen um | nein |

**Bewegung und Treffermoment:** Jeder Angriff spielt seinen Clip aus Kapitel 23, gestaucht auf die Dauer in der Tabelle. Getroffen wird in dem Moment, in dem Faust, Fuß oder Klinge am weitesten vorn ist. Er ist an den Clips gemessen und steht als Anteil der Länge in `kampf.cfg`.

| Angriff | Clip | Trifft bei |
|---|---|---|
| Leichter Schlag, links und rechts | `schlag_links`, `schlag_rechts` | 23 %, 29 % |
| Schwerer Schlag | `haken` | 63 % |
| Kopfnuss, Stich mit der Flasche | `kopfnuss_satz`, `stich_links` (selbst gebaut) | 50 % / 44 % |
| Amoklauf | `schleudern`, `stampfen`, `bruellen`, danach `schnaufen` (selbst gebaut) | 58 % / 53 % / 31 % |
| Tritt | `tritt` | 40 % |
| Flasche, Dose, Becher als Schlag | `hieb_links` | 61 % |
| Messer | `stich` | 47 % |
| Wurf mit links | `werfen_links` | 28 % |
| Gepackten schwingen oder werfen | `schwinger` | 42 % |
| Gegner mit Ständer oder Schlagstock / mit Kabeltrommel oder Platte | `staender` / `werfen` | 56 %, 28 % |

- **Ausholen** zum schweren Schlag spielt den Clip in 0,35 s bis 15 Prozentpunkte vor den Treffer und hält dort an. Loslassen spielt den Rest.
- **Gegner:** Der Teil bis zum Treffer wird auf die Länge der Ansage gestreckt, der Rest läuft in normalem Tempo.
- **Schwerer Schlag mit Flasche, Dose oder Becher:** Schaden ×1,4, sonst wie der leichte. Vor ABSTECHEN schlägt Fistus mit einer Sache in der Hand immer nur mit der rechten Faust zu, das gilt auch für Dosen und Becher.
- **Flasche (L-KAMPF-09):** Nur Treffer zählen. Nach dem ersten fehlt der Boden, nach dem zweiten bleibt ein kurzer Zackenrand am Hals, nach dem dritten zerfällt sie. Aus einer vollen Flasche spritzt beim ersten Treffer der Inhalt, er ist dann verloren. Ein Fehlschlag verschüttet nichts.
- **Messer:** ein spiegelblankes Küchenmesser, 30 cm lang, mit hellem Holzgriff, daher der Name Blondie. Q zieht es und sticht sofort zu, 3 s nach dem letzten Stich steckt es wieder im Hosenbund. Die rechte Faust schlägt solange normal weiter und tötet nicht.
- **Treffererkennung:** Kugelabtastung mit 0,35 m Radius entlang der Blickrichtung, trifft den Nächsten. Der schwere Schlag trifft bis zu zwei Figuren, Schwung und Amoklauf alle. Fistus dreht sich beim Schlag bis zu 15° zum nächsten Ziel.
- **Packen:** Reichweite 1,8 m, geht bei allen Figuren außer den Bossen, dem Pärchen, Greta, Vivi, dem Trommler und den Schlafenden. Die Sache in der Hand fällt vorher herunter. Tempo ×0,7, nach 6 s reißt sich der Gepackte los.

### Schlagwaffen (L-KAMPF-15)

Lehnen, hängen und liegen herum, je Zone an fünf Plätzen (`waffenplatz.gd`). 75 s nachdem eine weg ist, steht ungesehen eine neue da. Mit E nehmen, linke Maustaste schlägt zu, G wirft. Nur Treffer nutzen ab. Zahlen in `kampf.cfg`, Wirkung in `waffen.gd`, Aussehen in `quellen/waffen.py`.

| Waffe | Zone | Schaden | Reichweite | Trifft im Bogen | Dauer | Hält | Wurf | Besonderes |
|---|---|---|---|---|---|---|---|---|
| Pylon | 1 | 10 | 1,6 m | nur den Vordersten | 0,5 s | 1 Treffer | 8 | sitzt danach 4 s über den Augen: Er sieht nichts und schlägt daneben |
| Gartenzwerg | 1 | 34 | 1,6 m | nur den Vordersten | 0,6 s | 2 Treffer | 30 | zerspringt |
| Klappstuhl | 1, 2, 4 | 18 | 1,9 m | 110° | 0,7 s | 5 Treffer | 14 | trifft zwei nebeneinander |
| Barhocker | 2, 3 | 24 | 2 m | 130° | 0,85 s | 4 Treffer | 22 | weiter Schwung |
| Feuerlöscher | 2, 3, 4 | 28 | 1,7 m | nur den Vordersten | 0,7 s | 6 Treffer | 26 | Trinken-Taste sprüht Schaum: 4,5 m weit, blendet 3 s und löscht Feuer |
| Fisch | 2 | 12 | 1,7 m | nur den Vordersten | 0,36 s | 8 Treffer | 8 | Ohrfeige mit Nachklatscher |
| Bratpfanne | 3 | 20 | 1,6 m | nur den Vordersten | 0,55 s | 7 Treffer | 16 | betäubt, dazu ein Gong |
| Mopp | 3 | 12 | 2,3 m | 90° | 0,65 s | 6 Treffer | 6 | 40 % rutschen aus und liegen 2,5 s |
| Mikrofonständer | 3, 4 | 20 | 2,6 m | 120° | 0,75 s | 6 Treffer | 16 | die längste Reichweite |
| E-Gitarre | 4 | 32 | 1,9 m | 100° | 0,8 s | 4 Treffer | 24 | kracht mit Funken |

### Konter (L-KAMPF-16)
Nahkampfangriffe mit `konter=ja` in `werte/figuren.cfg`, `werte/bosse.cfg` und `werte/zwischenkampf.cfg` lassen sich in den letzten 0,30 s ihrer Ansage mit dem Tritt abbrechen, bei Bossen und Zwischengegnern in den letzten 0,35 s, bei Janniks Schwinger in 0,45 s. Der Pegel verlängert das Fenster um bis zur Hälfte, höchstens auf 0,45 s und nie über 70 % der Ansage. Läuft das Spiel schneller, wird es so gestreckt, dass es in echter Zeit gleich lang bleibt. Es zählt der Tastendruck, 0,15 s früher wird er vorgemerkt. Auch aus dem eigenen Schlag heraus geht es, nicht beim Trinken, Essen, bei Kopfnuss und Stich.

Der Kontertritt dauert 0,34 s, trifft nach 0,14 s mit 12 Schaden und schützt Fistus so lange, die Ansage des Gegners steht dabei still (höchstens 0,6 s). Danach steht der Gegner 1,8 s offen. Bosse stehen 1,2 s offen und lassen sich dann 10 s lang nicht wieder kontern, in dieser Zeit erscheint kein Zeichen. Der nächste Nahkampftreffer macht mindestens 18 × 2 Schaden mit 5 m Rückstoß (Bosse 0,5 m) und 4 bis 6 Zähnen. Faktoren aus Offenheit, Wunde und Konter werden nicht multipliziert, der höchste gilt. Wechselt der Boss durch den Kontertritt die Phase, verfällt der Konter.

Das Zeichen ist ein warmgelber Stern an der Schlaghand, der beim Ausholen von 0,10 auf 0,22 m wächst und im Fenster auf 0,34 m springt, dazu ein dumpfer Ton und die leuchtende Tritt-Kappe in der Leiste. Bis zum dritten geglückten Konter hängt die belegte Taste daneben. Jannik hat statt des Sterns seine leuchtende Faust. Kein Konter und kein Zeichen im Amoklauf, mit gepacktem Gegner, in der Türprüfung, in Szenen und im Trip. Im Trip verriete der Stern den echten Udo.

| Boss | Markierter Angriff | Beim Konter |
|---|---|---|
| Jannik | `kante_schwinger` | dreht sich einmal um sich selbst, Kai purzelt vom Bein |
| Huckepack-Duo | `huckepack_doppel` | Kai haut Jannik auf den Kopf, beide schwanken, der zweite Schlag fällt aus |
| Albrecht, Phase 1 und 2 | `broesel_griff` | umarmt sich selbst |
| Albrecht, Phase 3 | `broesel_wild` | stolpert über das eigene Fuchteln und sitzt |
| Udo, Phase 1 und 2 | `ingo_staender` | der Ständer federt zurück an den Hut |

Dateien: `skripte/fistus/konter.gd` (Druck, Vormerkung, Kontertritt, Wuchtschlag), `skripte/anzeige/konterzeichen.gd` (Stern und Kappe), Fenster und Offenheit in `gegner.gd`, `kaempfer.gd` und `boss.gd`. `Kaempfer.benommen()` ist wahr nach Konter, Kopfnuss und Betäubung. Werte: `[konter]` in `werte/kampf.cfg`.

### Orte als Waffe (L-KAMPF-17)

Steht Fistus mit gepacktem Gegner höchstens 2,2 m vor einem freien `Abgangsort` und liegt dieser höchstens 70° neben der Blickrichtung, hängt dort die Taste Benutzen. Das geht auch mit einem benommenen Gegner in 1,6 m, ohne dass Packen gelernt ist, aber nur, wenn der Ort näher an der Bildmitte liegt als das, was man sonst benutzen könnte. Packen und Werfen bleiben, wie sie sind. Beim Tragen leuchten freie Orte bis 8 m.

Die Aktion dauert 1,40 s echter Zeit: heben 0,25, Flug 0,55 mit Zeitlupe 0,45, Aufprall 0,15 als Bildstopp, Nachhall 0,45. Ab dem Nachhall ist Fistus frei. Das Opfer ist danach K. o. und nie tot. In Klo, Dixi, Container, Thron und Trommel bleibt es stecken, plumpst nach seiner Liegezeit heraus und steht davor auf; so lange ist der Ort besetzt. Ein Abbruch führt immer genau in den Zustand vor oder nach dem Aufprall.

| Bahn | Arten |
|---|---|
| hinein | Dixi, Container, Klo, Popcornmaschine, Fritteuse mit kaltem Öl, Thron, Eiswanne |
| entlang | Imbisstheke, Theke, Buffet |
| durch | Box, Basstrommel |
| rollen | Einkaufswagen, Kleiderstange |

Dixi, Box, Buffet, Einkaufswagen und Kleiderstange sind danach zerstört. Festes trägt sichtbare Spuren und bleibt benutzbar, beides steht im Spielstand, Club und Halle teilen sich den Schaden. Es gibt 200 Punkte zusätzlich zum K. o., beim ersten Mal je Art 350, ab dem dritten Mal derselben Art hintereinander weniger. Kombi und „verschiedene Schandtaten" ändern sich dadurch nicht. Das Pausenmenü zählt die Arten (`dauerhaft.abgaenge`).

Udo landet nach einem Konter in Phase 1 und 2 je Kampf höchstens einmal in Eiswanne und Basstrommel: bis zu 40 Schaden, nie bis zur nächsten Kerbe, 1,5 s fest und so lange unverwundbar. Andere Bosse nie.

Dateien: `skripte/fistus/abgang.gd`, `skripte/welt/abgangsort.gd`, `skripte/welt/abgangsbahn.gd`, `skripte/welt/ramponiert.gd`, Plätze in `skripte/zonen/abgangsorte.gd`. Werte: `werte/abgang.cfg`, Punkte in `werte/punkte.cfg`.

### Freischaltungen (L-KAMPF-02, L-KAMPF-04, L-KAMPF-12)

| Angriff | Einblendung | Bedingungen, alle nötig |
|---|---|---|
| Fäuste, Tritt | – | von Anfang an |
| Flasche, Dose, Becher als Schlagwaffe | ABSTECHEN | erstes Bier getrunken, drei verschiedene Arten von Schandtaten (Kapitel 18), auch die vor dem Bier. Gezählt wird aus dem Abschnitt „dauerhaft" im Spielstand |
| Kopfnuss | KOPFNUSS | Club erreicht, Stufe 2 |
| Messer | Messer-Szene | Kapitel 16 |
| Packen, werfen, schwingen | AM KRAGEN PACKEN | Backstage erreicht, Stufe 3 |
| Amoklauf | AMOKLAUF | Backstage erreicht, Stufe 3, AM KRAGEN PACKEN seit mindestens 60 s gelernt. Wer in Zone 4 einsteigt, hat ihn |

- Geprüft wird bei jeder Schandtat, beim Betreten einer Zone und wenn die Stufe steigt, nie in einer Szene. Fehlen Bedingungen, kommt der Angriff nach, sobald sie erfüllt sind.
- **Moment:** Er kommt in der nächsten ruhigen Sekunde: keine Szene, kein Kampf, kein Boss, kein Zwischenkampf, keine Überdosis und seit dem letzten neuen Angriff mindestens 60 s. Dann startet `Spiel._lerne` die Szene `Idee`. Sie lässt sich schon beim ersten Mal überspringen. Danach ist Fistus 1 s unverwundbar, der Angriff gilt sofort. Einzige Ausnahme: Fehlt der Amoklauf beim Übergang in den Trip, ruft `trip.gd` `Spiel.lerne_sofort` auf. Die Zahlen stehen in `kampf.cfg` unter `[freischalten]`.
- Der erste Treffer mit dem neuen Angriff macht doppelten Schaden, der Getroffene fliegt 6 m.
- **Kurzfilm:** `Idee` stellt `Kurzfilm` und `KurzfilmTafel` in ihre Fläche. `Kurzfilm` ist ein eigener SubViewport mit eigener Welt, Filmfigur, fünf Gästen, stehender Menge und der Kulisse `messer_club`. Die Zone dahinter wird so lange nicht gemalt. Er dauert 5 s: 1 s Anlauf, 2,5 s Tat, 1,5 s Standbild mit SKILL FREIGESCHALTET, Name, Taste als Kappe und einem Satz (`[angriff.*.satz]`).
- Jeder Ablauf ist eine Funktion der Zeit, `EINSTELLUNGEN` hält die Kamera je Schnitt. **ABSTECHEN:** Die Flasche bricht am Kopf des Ersten, zwei Stiche in die Gruppe, drei gehen verschieden zu Boden. **KOPFNUSS:** Zähne in Zeitlupe, der Getroffene kippt wie ein Brett. **AM KRAGEN PACKEN:** Er wirft einen in seine Freunde. **AMOKLAUF:** Gebrüll, dann Zuschlagen, Schleudern, Stampfen und Brüllen in schnellen Schnitten (`AMOK`).
- Blut, Zähne und Scherben sind im Film einzelne Netze, damit Zeitlupe und Standbild sie anhalten. Sie zählen nicht zu den Flecken des Spiels und haben einen eigenen Zufall. Der Ton `anschwellen` endet genau mit dem Standbild, dann kommen `titel_knallt` und `thron_fanfare`.
- Die Messer-Szene bekommt nach ihrem letzten Schnitt nur das Standbild von 1,5 s mit dem Namen BLONDIE.

### Gegner im Kampf (L-GEGN-04, L-KAMPF-06)

| Regel | Startwert |
|---|---|
| Angreifer gleichzeitig | höchstens 5, davon sind höchstens 2 zugleich zwischen Beginn der Ansage und Treffer. Weitere stehen in 4–6 m Abstand und feuern an |
| Ansage vor dem Schlag | mindestens 0,45 s, bei schweren Schlägen 0,9 s: deutliches Ausholen und ein kurzer Laut |
| Angriff von hinten | immer mit Ruf, die Sprechblase klebt am Bildrand auf der richtigen Seite |
| Pause zwischen zwei Schlägen desselben Gegners | 1,2–2,2 s |
| Takt der Gruppe | zwischen dem Beginn zweier Ansagen liegen mindestens 1,2 s, egal von wem. Bosse zählen nicht mit |
| Reichweite, von Mitte zu Mitte | 1,6 m, Schlagstock 2,0 m, Huckepack und Albrecht 2,2 m, soweit Kapitel 12 und 15 nichts anderes nennen |
| Trefferwinkel | 90° nach vorn. Getroffen wird, wer im Treffermoment noch in Reichweite und Winkel steht |
| Schutz vor Dauertaumeln | nach jedem Taumeln 1,2 s, bei Bossen 4 s. In dieser Zeit machen Treffer Schaden, unterbrechen aber nichts |
| Treffer von Gegnern untereinander | möglich, halber Schaden |
| Aufgeben | alle außer Bossen und den Gegnern der großen Prügelei lassen ab, wenn Fistus 6 s lang mehr als 15 m weg ist oder einen Filmriss hat, und gehen zurück an ihren Platz |

- **Abstand:** Aufrechte Figuren stehen nicht ineinander. Unter 0,7 m von Mitte zu Mitte rücken sie ab, näher als 0,58 m läuft keiner auf einen anderen zu, er geht seitlich vorbei (`[abstand]` in `werte/figuren.cfg`, `Kaempfer._halte_abstand`). Kommt jemand 2,5 s nicht weiter, drängelt er sich kurz durch, damit niemand hängen bleibt. Ausgenommen ist, wer fliegt, liegt, gepackt ist, trägt oder huckepack sitzt. Bosse und Gäste an ihrem festen Platz weichen selbst nicht, die anderen gehen um sie herum. Geprüft in `tests/test_abstand.gd`.
- **Offen** heißt: Ein Gegner wehrt sich kurz nicht. Er ist betäubt, ausgerutscht, streitet, posiert, hält einen Vortrag oder macht Raucherpause. Treffer zählen dann ×1,5. Die Pause zwischen zwei Schlägen zählt nicht als offen.
- **Taumeln** bricht den laufenden Angriff ab. Bosse taumeln nur bei schwerem Schlag, Kopfnuss, Tritt und Flasche, ihre angesagten schweren Angriffe laufen weiter.

### K. o. und Tod (L-KAMPF-08, L-GAST-08, L-BOSS-01)

- Bei 0 Leben entscheidet der letzte Treffer: Messer oder zersplitterte Flasche heißt tot, alles andere K. o. Bosse, Holger, Vivi, Feueropfer und alle auf der Schlussparty gehen immer nur K. o.
- **K. o.:** Die Figur fliegt 1–3 m und bleibt 30–50 s liegen. Dann steht sie in 2 s auf, torkelt zum Ausgang und verschwindet. Das gilt auch für Figuren mit Namen, sie kommen erst zur Schlussparty wieder. Bosse und Gegner aus Bosskämpfen bleiben bis zum Zonenende liegen und stöhnen. In der großen Prügelei darf wieder aufstehen, wer lag, er zählt aber als besiegt und geht nach Hause (Kapitel 14).
- **Tot:** bleibt bis zum Zonenende regungslos liegen, darunter wächst ein Blutfleck auf 1 m.
- Liegende haben keine Kollision. Sie lassen sich anpinkeln, ausziehen und einmal durchsuchen, aber nicht verletzen.
- **Gleichzeitig:** Fallen Fistus und der letzte Gegner im selben Moment, gewinnt Fistus und behält 1 Leben. Wer K. o. ist, erholt sich durch nichts mehr.
- **Keine Ragdolls:** Fliegen ist eine Wurfbahn mit Purzel-Animation, am Ende rastet eine von vier Liegehaltungen ein. Nach 3 s wird die Haltung eingefroren und das Skelett abgeschaltet, das spart Rechenzeit.
- **Zeugen:** Jeder Gast, der eine Tötung aus höchstens 12 m sieht, rennt schreiend zum Ausgang. Im Club kommen sofort vier Security-Leute. Gegner, die gerade kämpfen, fliehen nicht. In der großen Prügelei und in Bosskämpfen flieht vor einer Tötung niemand, auch kein Zuschauer. Figuren mit Namen fliehen auch sonst nicht, nur Leopold von Schnöselburg rennt in den Raucherhof.

### Wucht (L-KAMPF-07, L-KAMPF-10)

| Treffer | Bildstopp | Wackeln | Blut | Dazu |
|---|---|---|---|---|
| leicht | 0,05 s | 0,15 | 6 Spritzer | dumpfer Schlag |
| schwer, Kopfnuss, Tritt | 0,09 s | 0,3 | 14 | 1–2 fliegende Zähne, Sichtfeld kurz −3° |
| Flasche | 0,09 s | 0,3 | 30 | Scherben, Glasklirren |
| Messer, zersplitterte Flasche | 0,09 s | 0,25 | 45 | Fleck an Wand oder Boden |
| K. o. oder Tod | 0,14 s | 0,5 | 20 bis 60 | Zeitlupe ×0,5 für 0,3 s |

Wackeln: Die Kamera schlägt zufällig bis Wert × 4° und Wert × 8 cm aus und beruhigt sich in 0,3 s.

- Blut sind eckige Dreiecke in #a3191e und #7c0203. Flecken am Boden verschwinden nach 45 s, höchstens 120 gleichzeitig.
- **Flecken auf Fistus:** drei Zähler von 0 bis 1 für Blut, Bier und Kotze. Sie stehen im Spielstand und sinken von allein nie. Jeder Treffer mit Blut +0,01, jeder Schluck +0,005, jedes Kotzen +0,15. Der Figuren-Shader blendet damit feste Fleckenmuster auf Hemd, Krawatte und Fäusten ein, auch in der Ich-Sicht. Ein vierter Zähler `nass` gilt nur für die Hose, vergeht nach 90 s und steht nicht im Spielstand (Kapitel 8 und 21).
- Keine abgetrennten Körperteile.
- **Treffer gegen Fistus:** roter Bogen am Bildrand in Richtung des Angreifers, Bild wackelt, das Porträt verzieht das Gesicht.

### Übertriebene Treffer (L-KAMPF-11)

- Auslöser ist ein tödlicher letzter Treffer. Chance je 12 % für Rasensprenger und Luftballon, dazwischen mindestens 60 s Abstand. Spätestens der sechste Tote ohne Einlage bekommt sicher eine, fällt er in den Abstand, der nächste danach.
- **Rasensprenger, 5 s:** Der Getroffene bleibt stehen, dreht sich einmal je Sekunde um sich selbst und spritzt Blut in einem 5 m weiten Bogen, stoßweise und mit dem Geräusch eines Rasensprengers. Bis zu acht Umstehende spannen bunte Regenschirme auf. Danach fällt er um.
- **Luftballon, 4 s:** Der Getroffene zischt mit Pfeifgeräusch auf einer wirren Schleifenbahn durch den Raum, wird dabei etwas schlaffer und klatscht irgendwo hin.
- Erst danach zählt die Tat für Zeugen.

### Amoklauf (L-KAMPF-13)

- Auslösen mit V bei voller Wut, dann steht unten eine große pochende Kappe. Dauer 12 s, jeder Treffer gibt 0,5 s dazu, höchstens 18 s. Fistus ist unverwundbar, läuft, dreht sich und weicht aus wie immer, sein Tempo ist ×1,15. Roter Bildrand, Sichtfeld +10°.
- Oben steht so lange die Leiste mit der Restzeit und den vier Aktionen. Die Tasten sind die belegten Tasten der gleichnamigen Aktionen:

| Aktion | Taste von | Wirkung |
|---|---|---|
| Zuschlagen | `schlagen` | schwerer Schlag, alle vor ihm fallen um, gehalten schlägt er weiter |
| Schleudern | `konsumieren` | packt den Nächsten ringsum und wirft ihn |
| Stampfen | `treten` | Sprung, die Druckwelle wirft ringsum alle um |
| Brüllen | `beleidigen` | wer nah steht, fällt, die anderen fliehen |

- Die Belegung selbst ändert sich nie. `Fistus.kann_steuern()` ist im Amoklauf falsch, deshalb hören Trinken, Treten und Beleidigen nicht hin, und `Amoklauf` liest die Tasten allein. Endet er durch Zeit, Szene, Laden oder Tod, gilt sofort wieder das Alte.
- Danach schnauft er 1 s und kann sich nicht wehren. Die Wut steht auf 0. Bosse und Zwischengegner nehmen halben Schaden, die Udos im Trip vollen.

## 11. Gegenstände, Klauen und Schandtaten

### Die Hand (L-KLAU-03, L-KLAU-04, L-KLAU-06)

- Fistus hält höchstens eine Sache, immer links. Nimmt er etwas Neues, landet das Alte heil vor seinen Füßen und bleibt benutzbar, auch ein voller Becher. Zigarette und Joint stecken im Mund und zählen nicht.
- Lose Sachen sind einfache Physikkörper, höchstens 60 je Zone. Darüber verschwinden die ältesten, sobald sie nicht im Bild sind.

| Sache | Konsumieren | Bemerkung |
|---|---|---|
| Bierflasche, Bierdose, roter Becher | Bier | Fliegt ein Becher aus der Hand und niemand fängt ihn, läuft er aus. Flaschen und Dosen bleiben voll |
| Schnapsflasche | Schnaps | |
| Gin | wie Schnaps | nur von Leopold von Schnöselburg |
| Einmachglas Bio-Hanfschnaps | Kapitel 9 | nur von Greta |
| Reste | Reste | in jedem zweiten Rest schwimmt eine Kippe, man sieht sie |
| Joint, Tütchen Kokain, Pilz, bunte Pille | Kapitel 9 | |
| Angebissene Pizza, Döner, kalte Pommes, Bratwurst mit Schuhabdruck | räudiges Essen | liegt am Boden, im Müll oder auf dem Stehtisch am Imbiss |
| Shake | Kapitel 9 | nur bei Albrecht |
| Leere Flasche, Dose, Becher | – | zum Werfen und Schlagen |
| Zigarette | wandert in den Mund | aus Aschenbechern oder vom Schnorren |

### Nachschub (L-KLAU-01, L-SUBST-09, L-ZONE-11)

| Ort | Bestand | Neu nach |
|---|---|---|
| **Draußen:** Kofferraum | 4 Bier, 1 Schnaps, 1 Joint | 45 s |
| Stehtisch am Imbiss | 2 Reste, 1 kalte Pommes | 60 s |
| Boden neben dem Mülleimer am Imbiss | 1 Bratwurst mit Schuhabdruck, 1 angebissene Pizza | 120 s |
| Standaschenbecher, zwei Stück | je 1 Zigarette | 60 s |
| **Club:** vier Stehtische an der Tanzfläche | je 3 Bier, 1 Rest | 45 s |
| Theke | 4 Schnaps, Zapfhahn ohne Ende | 60 s |
| Bierfass | Becher Bier ohne Ende | – |
| Tisch in der Chill-Ecke | 2 Kokain, 2 Pillen, 1 Joint, Bong, mit 30 % Chance 1 Pilz | 60 s |
| Boden neben dem Buffet | 1 angebissene Pizza | 120 s |
| Tische im Raucherhof | 2 Bier, 2 Joints, Aschenbecher mit 2 Zigaretten | 60 s |
| **Backstage:** Eingang | 4 Bier | 45 s |
| Kreuzung, neben den Cases | 4 Bier | 45 s |
| Catering-Küche | 3 Bier | 45 s |
| Radler-Automat, erst nach Tritten | leer, zwei Tritte je Ladung | 60 s |
| Tills Tisch | 4 Kokain, 4 Pillen, 3 Pilze, 2 Joints, 2 Schnaps | 30 s |
| Nest auf dem Kabelboden | 2 Bier, 1 Kokain | 120 s |
| Udos Garderobe | 2 Kokain, 1 Schnaps, dazu ein Kasten mit 3 Bier (45 s) | 60 s |
| Lager | 6 Bier, am Boden 1 angebissene Pizza | 45 s |
| **Bühne:** Treppenaufgang | 4 Bier | 45 s |
| Udos Pult | 8 Portionen (Kapitel 15) | nie |

- „Neu nach" gilt je Stück. Neues erscheint nur, wenn der Ort gerade nicht im Bild ist. Kofferraum und Kästen haben dann immer mindestens ein Bier. Umgeworfene Tische füllen sich nicht mehr.
- **Bier geht nie aus:** Kofferraum, Zapfhahn, Bierfass und die Kästen an den Eingängen von Zone 3 und 4 sind unzerstörbar.
- **Kasten „Aus Mitleid" (L-MENU-06):** Nach drei Niederlagen am selben Boss oder in der großen Prügelei stehen am Zwischenspeicher neben dem Bierkasten, auf der Bühne am Zonenanfang und vor dem Trip, zusätzlich 6 Bier und 2 Schnaps mit Zettel, einmal je Versuch (`mitleid` in `zone.gd`). „Zone neu starten" zählt nicht mit. Die Krawatte lästert (Kapitel 22). Nach dem Sieg zählt es wieder ab null.

### Klauen (L-KLAU-01, L-KLAU-02, L-KLAU-05, L-GAST-01)

- **Sehen:** Ein Gast sieht Fistus, wenn er höchstens 8 m entfernt ist, Fistus höchstens 55° neben seiner Blickrichtung steht und nichts dazwischen ist. Nur Figuren mit Skelett sehen etwas, Liegende und Schlafende nicht.
- Gäste schauen alle 4–9 s woanders hin: zum Gesprächspartner, zur Bühne, aufs Handy, ins Glas.
- **Ablenkung:** Zerstörung lenkt in 10 m Umkreis 4 s ab, eine Schlägerei 8 m, ein Feuer 15 m, solange es dauert. Abgelenkte sehen dorthin. Rülpser wirken umgekehrt (Kapitel 9).

| Weg | Ablauf | Bemerkt |
|---|---|---|
| Vom Tisch | E, 0,3 s | nur wenn jemand hinsieht. Der nächste Zeuge reagiert nach seiner Art (Kapitel 12) |
| Aus der Hand reißen | E auf den Gast, 0,4 s | vom Beklauten immer |
| Schlagen | ein Treffer, die Sache fliegt 0,9 s im Bogen. E fängt sie, sonst fällt sie hin | immer, zählt nicht als Klauen |
| Von Liegenden | E, 1,2 s, je Person einmal | nur wenn jemand hinsieht |

- **Fund bei Liegenden:** was sie in der Hand hatten, sonst zu 45 % Bier, 20 % leere Flasche, 15 % eine Droge der Zone (draußen ein Joint), 20 % nichts („Nur Quittungen.").
- **Mülleimer (L-CLUB-09):** E durchsucht ihn in 1,2 s und bringt eine Sache: 35 % Reste, 35 % räudiges Essen, 20 % leere Flasche, 10 % volle Dose. Nach 3 Funden ist er 120 s leer. Ein Tritt kippt ihn um, drei Sachen kullern heraus. Der Mülleimer an der Tanzfläche kippt immer auf die Tanzfläche.

### Anquatschen (L-ASO-02, L-ASO-11, L-STORY-04, L-STORY-05)

Ziel ist die nächste Figur in Blickrichtung, beim Beleidigen bis 6 m, sonst bis 2,5 m. Ohne Ziel redet Fistus ins Leere, das bringt nichts. Beim selben Gast geht jede Art höchstens dreimal, dann dreht er sich weg.

| Taste | Dauer | Ergebnis |
|---|---|---|
| Schnorren T | 1,5 s | 20 % Erfolg, davon 50 % Zigarette, 30 % Schluck, 20 % Zug am Joint (nur bei Gästen mit Joint, sonst Schluck). Sonst Absage und Fistus' Spruch dazu. Wer nach zwei Euro fragt, bekommt immer eine Absage. Mit nasser Hose klappt es nie. Sätze für Absage und Zusage stehen in Kapitel 22 |
| Anmache | statt Schnorren | bei jedem vierten Schnorren, klappt nie. Die Antwort kommt aus A.2 |
| Nach dem Lied fragen Z | 2,5 s | 95 % lachen und tragen danach dauerhaft ein kleines Lach-Zeichen über dem Kopf (Kapitel 21). 5 % kennen das Lied und hüpfen 6 s mit ihm, höchstens einmal je Zone |
| Beleidigen C | 1,2 s, Pause 2 s | Gäste reagieren nach ihrer Art, Türsteher schimpfen zurück, bei der Türprüfung ist es ein Fehler, Bio-Bernd und Greta beginnen zu kämpfen. Feste Figuren wie Winge, der Musiker, die Fahrer und die Schläfer antworten nur |

- Lehnt ein Schläger das Schnorren ab, greift er mit 25 % Chance an.
- **Passende Beleidigung:** Die Gruppe richtet sich nach dem, was man sieht. Tanzstil nur bei Tanzenden, Bierwahl nur bei Radler, alkoholfreiem Bier, Strohhalm oder Hugo in der Hand, Mundgeruch nur unter 1,5 m, „Fettsack" nur bei Dicken, „Lauch" und „Spargel" nur bei Dünnen, Glatze und Nase nur, wo sie nach Kapitel 21 auffallen, Musikgeschmack nur im Club und gegen Udo. Outfit und „Für jeden" passen immer.
- Im Kampf ruft Fistus von selbst alle 4–7 s einen kurzen Spruch. Das bringt keine Punkte.
- **Pappaufsteller von Udo:** Er lässt sich anquatschen wie ein Gast und sagt nichts. Der nächste Gast antwortet: „Du redest seit fünf Minuten mit einem Pappaufsteller."

### Zerstören (L-ASO-04, L-DRAUSSEN-18, L-BUEHNE-03, L-BUEHNE-04)

| Sache | Tritte oder schwere Schläge | Danach |
|---|---|---|
| Mülleimer, Mülltonne, Stehtisch, Hocker, Jackenständer, Pappaufsteller, Absperrpfosten, Campingstuhl | 1 | umgekippt |
| Bierpong-Tisch, niedriger Tisch (Chill-Ecke, Till), Klapptisch, Bierbank | 2 | umgekippt, der Vorrat darauf ist weg |
| Holztor im Hinterhof | 2 | fällt nach außen, der Weg ist frei |
| Lastenrad | 2 | umgekippt, Bio-Bernd greift an |
| Buffet | 2 | umgeworfen. Anpinkeln (0,5 s) ruiniert es ebenso |
| Kistenstapel | 2 | rutscht um, trifft jeden im Weg mit 10 Schaden |
| Lautsprecherbox auf der Tanzfläche | 3 | eingetreten, die Musik verliert dort die Höhen |
| Dixi-Klo | 3 | kippt um. Der Mann darin flucht liegend weiter |
| Nebelmaschine, Pyrotechnik | 1 | Kapitel 15 |
| Theke, Sofa, Pult, Autos, Imbisswagen, Podest, Schlagzeug | – | unzerstörbar, Sofa, Theke und Pult brennen aber |
| Lautsprecherturm auf der Bühne | 5 | Kapitel 15 |

Ein Sturmlauf oder Rammen zerstört auf seinem Weg sofort, was in dieser Tabelle eine Zahl hat, außer Dixi-Klos und Lautsprecherturm.

Umgekipptes ist kein Hindernis mehr: Fistus und alle Figuren laufen darüber, das Wegenetz bleibt gültig. Zerstörtes bleibt zerstört und steht im Spielstand, damit der Club am Ende so aussieht, wie Fistus ihn hinterlassen hat.

### Kleidung (L-ASO-05, L-ASO-06, L-ASO-12)

- E 0,8 s halten zieht einem Bewusstlosen beide Schuhe, Oberteil und Hose oder Rock aus, dazu alles Auffällige. Das dauert 3 bis 4 s: Die Schuhe fliegen, am Oberteil klemmt ein Ärmel, die Hose kommt mit einem Ruck und Fistus fällt auf den Hintern. Lange, kurze und fehlende Ärmel, Hose, kurze Hose und Rock laufen verschieden ab. Wird er gestört, fällt der Rest gleich herunter. Das Hawaiihemd nimmt E sofort.
- Darunter ist immer Unterwäsche, die Brust, Schritt und Po ganz bedeckt: Feinripp, lange Unterhose, geflickt, Herzen, Enten, Bananen, Punkte, Ringelbody, Superheld, Strampler oder Blumen. Komisch, nie sexuell: keine Nacktheit, keine Tangas, keine Fetzen, keine Kamerafahrt.
- Bosse, Blondie, Maria und Udo behalten alles an.
- Die Kleidung bleibt als Haufen liegen, höchstens 28 Stück je Zone. Wer aufwacht, erschrickt 1,1 s, hält sich die Arme vor und rennt weg. Gäste laufen zum Ausgang und sind fort.
- Technik: `entkleidung.gd` zerlegt das Netz der Figur beim Ausziehen nach Knochen und Stoff. Darunter kommt der passende von 13 Körpern aus `modelle/waesche_*.glb`, die Wäsche liegt als eigene Schicht 5,5 mm darüber. Gerechnet wird nebenher.
- Auffällige Teile zieht Fistus gleich an. Ein altes Teil an derselben Körperstelle fällt herunter. Hosen wirft er weg, sie zählen nur.
- Normale Gäste tragen zu 10 % Hut, 12 % Basecap, 10 % Sonnenbrille, 6 % Blumenkette, `gast_13` immer seine Basecap. Getauschte Figuren der dichten Menge und der Kopfstand-Gast tragen keine auffälligen Teile (Kapitel 21). Security-Leute tragen zu 50 % die Armbinde. Die übrigen Teile gehören zu ihren Figuren.
- Was er trägt, sieht man in jedem Spiegel, jeder Szene und auf der Schlussparty. Es bringt keine Vorteile.

### Feuer (L-ASO-07 bis 09)

- **Legen:** H schnippt die brennende Zigarette oder den Joint 6 m weit. Trifft die Glut etwas Brennbares, brennt es nach 1,5 s. Dazu kommt die Pyrotechnik auf der Bühne.

| Zone | Brennbar |
|---|---|
| Draußen | Mülleimer, Mülltonnen, Absperrband, Unterschriftenliste, Unterstand der Bushaltestelle |
| Club | Mülleimer, Vorhang am Eingang, Jackenständer, Sofa, Theke, Buffet, Pappaufsteller |
| Backstage | Kisten, Sofa im VIP-Raum, Porträt, T-Shirt-Kartons |
| Bühne | Vorhang, DJ-Pult mit allem, was darauf liegt |

- Ein Feuer brennt 30 s und macht im Umkreis von 1 m 6 Schaden je Sekunde, auch bei Fistus. Es springt nicht über. Danach ist die Sache schwarz und bleibt es.
- Gäste im Umkreis von 6 m rennen schreiend weg. Im Club kommen nach 10 s zwei Security-Leute mit Feuerlöscher. Sie löschen zuerst und werden erst danach auf Fistus wütend. Ein Pinkelstrahl löscht ebenfalls.
- Wer durch Feuer umfällt, ist K. o. Die Schlafenden wachen nicht auf und werden nur schwarz.

## 12. Figuren

### Gästearten (L-GAST-02, L-KLAU-07)

| Art | Anteil | Leben | Erkennbar an | Beklaut, beleidigt, angepinkelt | Geschlagen |
|---|---|---|---|---|---|
| Meckerer | 50 % | 30 | verschränkte Arme, Mundwinkel unten | meckert 3 s, läuft 2 s hinterher | wehrt sich, 5 Schaden |
| Schläger | 25 % | 45 | breitbeinig, Fäuste geballt | greift sofort an | greift an, 7 Schaden |
| Ängstliche | 25 % | 20 | Schultern hochgezogen, große Augen | die Hälfte rennt weg, die Hälfte petzt. Beleidigte rennen immer heulend weg | lässt alles fallen und rennt weg |

- Die Arten werden wie Karten gemischt, damit die Anteile immer stimmen.
- **Petzen:** Der Ängstliche rennt mit 4,5 m/s zur nächsten Security, draußen zu den Türstehern. Ein Treffer hält ihn auf. Kommt er im Club an, steigt der Ärger um 30, draußen gibt es die Zusatzfrage (Kapitel 14).
- **Alltag:** plaudern, trinken, tanzen, rauchen, aufs Handy schauen, anstehen, alle 20–40 s den Platz wechseln. 70 % halten ein Getränk, draußen meist Dose oder Flasche, im Club Becher. 10 % der Getränke sind Radler, alkoholfreies Bier, Hugo oder Bier mit Strohhalm. 8 % der Gäste rauchen einen Joint.
- **Treiben am Platz** (`skripte/figuren/gastleben.gd`, Werte `[treiben]`): Alle 4 bis 11 s nippt, zieht oder telefoniert er, wer die Hände frei hat, wippt oder fröstelt auch. Hat 25 s lang niemand geschnieft, etwas eingeworfen oder sich angelehnt, tut es der Nächste, der dort steht und die Hand frei hat. Getrunken und geraucht wird mit links, das Telefon liegt rechts. Wer seinen Platz durch Flucht oder Wut verloren hat und sich beruhigt, nimmt den nächsten freien, sonst geht er heim. An Plätzen mit Sitz setzt er sich hin und steht zum Platzwechsel wieder auf. Im Sitzen dreht sich der Körper höchstens 35°, der Rest ist der Kopf. Kippt das Möbel um oder trifft ihn etwas, steht er sofort.
- **Gesellschaft** (`skripte/zonen/gesellschaft.gd`): Zwei Nachbarn bis 2,7 m reden 9 bis 20 s, abwechselnd und mit Blick zueinander. Einer kommt dafür bis auf 1,05 m heran, wenn dort Platz ist und keine Gasse liegt. Haben beide ein Getränk, stoßen sie an und trinken. Ein Joint geht an den weiter, der nichts hat. In Hörweite (7 m) fällt höchstens alle 14 bis 26 s ein Wortwechsel aus `gast.paar`. Alle 40 bis 80 s torkelt einer an eine der Kotzstellen, die Nächsten schauen angewidert hin. Danach geht jeder an seinen Platz zurück. Höchstens sieben Gespräche zugleich, Störungen beenden sie sofort.
- **Tempo:** gehen 1,4 m/s, fliehen 4,5 m/s, Gegner 4,2 m/s. Rennend hängt Fistus sie ab.
- **Nachschub (L-GAST-07):** Fehlen Gäste zur Sollzahl der Zone (Kapitel 14), kommt alle 10 s einer durch den Eingang, draußen durch das Törchen im Bauzaun. Liegende zählen nicht zur Sollzahl, die Neuen steigen über sie. Sie nehmen die freien Plätze ein, draußen zuerst in der Schlange. Wer nach einem K. o. geht oder vor Angst wegrennt, verschwindet auf demselben Weg. Figuren mit Namen kommen nicht wieder.
- **Dichte Menge:** Der größte Teil der Tanzfläche besteht aus MultiMesh-Figuren, die im Shader wippen. Kommt Fistus einer näher als 3 m, wird sie gegen den passenden Gast mit Skelett in derselben Hemdfarbe getauscht (Kapitel 21), ab 5 m Abstand zurück. Höchstens acht sind gleichzeitig getauscht, die nächsten zuerst. Zurück geht nur, wer unberührt ist. Wer liegt, beklaut, ausgezogen, getroffen oder ausgelacht hat, bleibt ein normaler Gast mit eigenem Platz, die Lücke in der Menge füllt sich außerhalb des Bilds. In der Menge läuft Fistus ×0,7, sie weicht ihm 0,6 m aus.

### Security im Club (L-GEGN-01, L-GEGN-05)

Leben 70, mit Schlagstock 80. Schaden 8, mit Schlagstock 11. Zwei stehen immer da: am Eingang und neben der Bar. Fällt einer aus, kommt nach 60 s Ersatz.

| Ärger ab | Reaktion |
|---|---|
| 30 | einer kommt, meckert und bleibt 8 s neben Fistus stehen |
| 60 | zwei wollen ihn hinauswerfen, Griff mit 0,6 s Ansage und 1,5 m Reichweite |
| 100 | vier greifen mit Schlagstöcken an |

- Jede Schandtat, die ein Gast oder die Security sieht, bringt 15 Ärger. Harmlose bringen nur 3: Schnorren, Anmachen, Lied, Reste und Bierpong. Petzen 30, Feuer 30, Schlag gegen Security sofort 60, Tötung mit Zeugen sofort 100. Höchstens 100.
- Nach 10 s ohne neue gesehene Tat sinkt der Ärger um 1 je Sekunde. Ist die ganze Gruppe K. o. oder abgehängt (Kapitel 10), sinkt er sofort um 3 je Sekunde. Liegt eine Gruppe am Boden, ist 20 s Atempause: So lange bringt keine Tat Ärger, und niemand Neues kommt. Danach ruft die nächste gesehene Tat eine neue Gruppe, ihre Größe richtet sich nach dem Stand dann.
- In der großen Prügelei und im Kampf gegen Albrecht steht das System still. Die normale Security bleibt weg, danach beginnt es bei 0.
- **Rauswurf:** Beide halten Fistus und tragen ihn in etwa 12 s zu den Klos. Losreißen: Jeder Druck auf die Ausweichen-Taste füllt einen Balken um 8 %, er sinkt um 12 % je Sekunde. Bei 100 % ist Fistus frei, beide taumeln 1 s. Einer allein trägt nicht, er schlägt nur zu. Ist beim Tragen einer K. o., ist Fistus frei. Steigt der Ärger währenddessen auf 100, kommen zwei weitere mit Schlagstock dazu, statt neu anzufangen. Tragen und Kopf im Klo laufen im Spiel weiter, es sind keine Szenen. Gelingt das Losreißen nicht, taucht sein Kopf 3 s in die Schüssel: Leben −10, aber nie unter 5, Pegel −10, Sache aus der Hand weg, Ärger 0.

### Besondere Gäste

| Figur | Ort | Leben | Verhalten |
|---|---|---|---|
| Gast im Hawaiihemd (L-DRAUSSEN-01) | Ende der Schlange | 30 | Meckerer mit rotem Becher. Er verlässt den Vorplatz erst, wenn das Hemd weg ist, und flieht nur bis zum Ende der Schlange. Ist er K. o. oder tot, nimmt E das Hemd. Bis dahin bleibt es neben ihm liegen |
| Mann im Dixi | Dixi 2 | – | nur zu hören, flucht weiter, auch liegend |
| Schläfer im Bananenkostüm (L-GAST-09) | Bushaltestelle | – | wacht nie auf, nicht verletzbar. Einmal durchsuchen bringt ein Bier |
| Schlafender Bärtiger (L-GAST-09) | Sofa | – | wie oben, hat einen Joint. Nach einem Brand schwarz im Gesicht |
| Kopfstand-Gast (L-CLUB-15) | Tisch neben dem Bierfass | 30 | trinkt im Kopfstand aus dem Schlauch, die Hände auf der Platte. Jeder Treffer oder Rempler beim Rennen lässt ihn mit Überschlag vom Tisch stürzen, das Bier spritzt, die Freunde lachen. Nach 20 s klettert er wieder hinauf |
| Seine drei Freunde (`fassfreund.gd`) | um den Tisch | wie Gäste | hüpfen, jubeln, tanzen und trinken |
| Leopold von Schnöselburg (L-GAST-03) | Stehtisch neben der Chill-Ecke | 25 | prahlt, sobald Fistus unter 5 m ist. E nimmt ihm den Gin. Beim ersten Treffer lässt er Gin und Tütchen fallen, droht mit dem Anwalt und rennt heulend in den Raucherhof. Danach droht er bei jedem Treffer wieder |
| Vivi Vibes (L-GAST-04) | Podest | 25 | filmt Fistus, sobald er unter 10 m ist, kommentiert jede Schandtat. Unter 6 m blendet das Ringlicht: Schaut Fistus hin, wird das Bild alle 6 s für 0,8 s zu 60 % weiß. Geht nur K. o. und kommentiert auch im Liegen fröhlich weiter |
| Pärchen (L-GAST-06) | Backstage | – | lässt sich umhauen, steht aber nach ein paar Sekunden wieder auf und knutscht weiter, stirbt nie. Steht in dem Raum im Weg, den Fistus als Nächstes betritt: Alle Raumtüren sind anfangs zu, beim Öffnen mit E steht es schon dahinter. Umgestellt wird nur, wenn er nicht hinsieht, und 1 m Durchgang bleibt immer frei |
| Till (L-GAST-05) | Sofa im VIP-Raum | 60 | redet ohne Pause, bemerkt keinen Diebstahl und wehrt sich nie. Auch K. o. redet er weiter, nur tot ist er still |

**Kennungen:** Im Code, in Wertedateien, Spielständen und Dateinamen behalten die Figuren ihre ersten Kennungen: `kante` Jannik, `strich` Kai, `broesel` Albrecht, `ingo` DJ Udo, `malte` Bio-Bernd, `runa` Greta Grün, `ralle` Spitzer, `konstantin` Leopold von Schnöselburg, `bjoern` Till. Die Anzeigenamen stehen in `texte/deutsch.txt`. Neue Modelle tragen den Anzeigenamen.

**Figuren mit Namen** heißt überall: Jannik, Kai, Albrecht, Udo, Bio-Bernd, Greta, Leopold von Schnöselburg, Vivi, Spitzer, Holger, Till, dazu Gast im Hawaiihemd, Mann im Dixi, beide Schläfer, Kopfstand-Gast, die vier Bierpong-Spieler, das Pärchen und der Trommler. Wo nichts anderes steht, reagieren sie auf Klauen, Beleidigen und Anpinkeln wie Meckerer. Vivi, Till und Holger reden dabei einfach weiter.

**Vivis Handy:** Jeder Treffer, Wurf oder E schlägt es ihr weg. Es liegt dann am Boden und streamt weiter. Die Zuschauerzahl hängt als kleines Schild daran, Start 312. Jede Schandtat im Bild erhöht sie um 15 %, das Weghauen verdoppelt sie sofort, danach steigt sie um 3 % je Sekunde bis 99.999.

### Bio-Bernd (L-DRAUSSEN-07, L-DRAUSSEN-17, L-CLUB-03)

- Leben 90. Solange man ihn in Ruhe lässt, hält er jedem unter 4 m Vorträge, alle 8–14 s einen Satz.
- Der Kampf beginnt, wenn man ihn beleidigt, schlägt, anpinkelt, beklaut oder sein Lastenrad umwirft.
- **Muster:** drei Lauchschläge (je 6 Schaden, Ansage 0,5 s, Abstand 0,6 s), dann erschrickt er und hält 2,5 s einen Vortrag über Gewalt. So lange ist er offen.
- Jeder Schlag, mit dem er etwas trifft, bricht 15 cm vom Lauch ab, von 1,4 m bis höchstens 30 cm. Die Reichweite sinkt von 1,8 auf 0,9 m.
- Liegt er, fallen aus dem Jutebeutel drei Pilze.

### Greta Grün (L-CLUB-01, L-CLUB-13, L-CLUB-03)

- Leben 110. Die linke Hand klebt an der Bar, sie bewegt sich nicht vom Fleck. Unprovoziert brüllt sie alle 10–16 s eine Parole.
- Der Kampf beginnt wie bei Bio-Bernd.
- **Ohrfeige:** 7 Schaden, Reichweite 1,6 m, Ansage 0,45 s, trifft jeden in Reichweite.
- **Megafon:** alle 5 s, 0,8 s Luft holen, dann ein Schallkegel von 5 m und 60°, der Fistus 4 m zurückwirft, 3 Schaden. Trifft in dieser Zeit ein Schlag oder Wurf sie oder das Megafon, pfeift es, und sie ist 3 s betäubt.
- K. o. oder tot hängt sie bis zum Zonenende an der festgeklebten Hand an der Bar. Neben ihr steht dann das Einmachglas mit dem Hanfschnaps.

### Spitzer (L-CLUB-07, L-CLUB-08)

- Leben 80. Er steht hinter der Theke und dreht sich alle 8–12 s für 4 s zum Schnapsregal um. Bedient sich Fistus dann, merkt er nichts.
- Sieht er ihn hinter der Theke, an Flaschen oder am Zapfhahn, brüllt er und hetzt die drei nächsten Gäste auf ihn, egal welcher Art. Er selbst schlägt mit dem nassen Lappen: 6 Schaden, Reichweite 1,8 m, danach sieht Fistus 1 s verschwommen.
- Er ist immer sauer: Steht Fistus unter 8 m, grantelt er alle 9 bis 16 s auch ohne Anlass.
- Ist er K. o. oder tot, ist die Theke unbewacht.

### Winge und die Extras

- **Winge** (`skripte/figuren/winge.gd`) steht im Imbisswagen, 7 s am Grill, 5,5 s an der Klappe mit Bier, schwankt die ganze Zeit. Ist Fistus unter 9 m, ruft er alle 8 bis 15 s einen Satz mit „Alleweil!". Er hat keine Kollision und gehört nicht zur Gruppe `figuren`, also kein Hinweis, kein Treffer, kein Zeuge.
- **Maurice** (`skripte/figuren/maurice.gd`, Gang in `watschelgang.gd`): Leben 30, kommt einmal je Besuch im Club ab 60 % Pegel, nicht während der großen Prügelei oder im Kampf gegen Albrecht. Er geht eine Runde um die Tanzfläche und bleibt ab und zu stehen, um Fistus anzustarren. Er wehrt sich wie ein Meckerer nur mit Worten.
- **Harry, der Dauerraucher** (`skripte/figuren/raucher.gd`, Kennung `raucher`) steht in der Chill-Ecke, zieht alle 4 bis 7 s am Joint in der linken Hand und bläst Rauch aus. Alle 20 bis 40 s nickt er im Stehen ein (`einnicken`): Er sackt zusammen, schreckt nach 3,5 s hoch und redet weiter. Wer ihn dabei beklaut oder beleidigt, weckt ihn. Ist Fistus unter 8 m, sagt er alle 10 bis 16 s einen seiner acht Sätze aus A.10. Je ein eigener Satz kommt, wenn ihm jemand den Joint abnimmt und wenn er getroffen wird (höchstens alle 3 s). Die gemeinsamen Sätze der Gäste sagt er nur als Antwort auf Anmachen, Schnorren, Lied und Anpinkeln. Wehrt sich nur mit Worten, Leben wie ein Meckerer, Namensschild „Harry".
- **Stillstehen und Punktlandung** (`skripte/zonen/ostereier.gd`): je einmal pro Besuch im Club. Die Punktlandung gilt, wenn der letzte Schluck rechnerisch auf 99 bis 101 % führt, wer darüber hinaus trinkt, geht leer aus.
- **Loses „'s"** (`skripte/welt/baumelt.gd`): Kennung `schild_lose`, bleibt im Spielstand abgeworfen.
- Werte in `werte/zonen.cfg`, Abschnitt `ostereier`, Punkte in `werte/punkte.cfg`. Test: `tests/test_ostereier.gd`.

### Backstage: Roadies und Holger (L-GEGN-02, L-GEGN-03, L-BACK-02)

- **Roadies:** Leben 80, greifen an, sobald sie Fistus sehen. Kabeltrommel ab 4 m Abstand: 14 Schaden, Ansage 0,9 s, fliegt mit 9 m/s, rollt danach weiter und wirft jeden um. Mikrofonständer: 10 Schaden, Reichweite 2 m, Ansage 0,6 s.
- **Raucherpause:** nach je drei Angriffen 5 s. Der Roadie steckt sich eine an, sagt seinen Satz und ist offen. In der Pause gehen Schnorren (40 % Erfolg, immer eine Zigarette) und die Frage nach dem Lied.
- Beim ersten Roadie erklärt die Krawatte, dass es ein Bändchen nur mit Prügel gibt.
- **Holger:** Leben 120, kämpft nie. Zweimal entkommt er, erst im Lager bleibt er (Kapitel 14). Unter 5 m Abstand rennt er mit 4,8 m/s zum am weitesten entfernten Punkt des Lagers, in der Ecke duckt er sich 3 s hinter das Klemmbrett (Schaden ×0,5) und rennt dann weiter. Nach einem schweren Treffer liegt er 1,5 s und ist offen.
- Im Lager ruft er höchstens dreimal je zwei neue Roadies durch die Hintertür, frühestens alle 12 s, höchstens fünf sind gleichzeitig da. Jeder Ruf streicht einen Zettel am Klemmbrett durch. Steht Fistus auf dem Laufsteg, wartet er mit dem nächsten Zettel, bis die letzten Roadies oben sind. Nach dem dritten kommt keiner mehr, und er läuft deutlich langsamer. Sie kommen erst ganz herein und greifen dann an, sonst würfen sie aus dem Gang, wohin Fistus nicht kommt. Ist er K. o., kommen keine mehr, die übrigen geben auf und rauchen.

## 13. Krawatte und Wahnsinn

### Die Krawatte (L-KRAW-01 bis 04)

- **Modell:** eigene Kette aus 12 Gliedern, die in der Ich-Sicht an der Kamera hängt. Sie liegt auf Ebene 3, die nur die Ich-Kamera sieht. Spiegel, Fotos und Szenen zeigen stattdessen die Krawatte am Körper (Ebene 2). Beide Ebenen gelten nur für die Spielfigur, der zweite Fistus aus dem Trugbild liegt ganz auf Ebene 1. Spricht sie, richtet sie sich in 0,4 s links unter der Bildmitte auf wie eine Kobra und pendelt. Die breite Spitze ist der Kopf, eine Querfalte klappt als Mund bei jeder Silbe auf. Knoten und Naht bleiben immer sichtbar, damit sie eine Krawatte bleibt.

| Stufe | Größe | Augen | Ton der Texte |
|---|---|---|---|
| 1 | ×1,0 | keine | lockend, fast höflich |
| 2 | ×1,15 | zwei Falten wie geschlossene Lider | drängend |
| 3 | ×1,3 | offene gelbliche Augen | fordernd, beleidigt schnell |
| 4 | ×1,5 | große, blutunterlaufene Augen | größenwahnsinnig |

- **Sprechen:** rote Textblase direkt über ihr, Dauer 2 s plus 0,05 s je Zeichen, dazu ein Zischeln statt einer Stimme. Zwischen zwei Sätzen Lob oder Hetze liegen mindestens 12 s. Alles andere wartet nur, bis die laufende Blase weg ist. „LAUF!" und Hinweise im Kampf ersetzen sie sofort. Im Kampf bleibt sie etwas tiefer.
- **Reihenfolge, wenn mehreres ansteht:** Hinweis, Wunsch, Eifersucht, Lob und Hetze. Ist der Anlass vorbei, verfällt der Satz. Ein Hinweis kommt dann beim nächsten Mal.

| Anlass | Text |
|---|---|
| Nach dem Pflicht-Bier | „Hallo Fistus. Endlich hörst du zu." |
| Eine Möglichkeit taucht zum ersten Mal auf | Hinweis mit Taste, je einmal im Spiel (Liste in Kapitel 22) |
| Schandtat | zu 20 % Lob (Sätze je Stufe in Kapitel 22) |
| 60 s lang nichts angestellt | Hetze (Sätze je Stufe in Kapitel 22) |
| Nach der Messer-Szene | jeder vierte Satz ist Eifersucht, dazu immer einer beim ersten Stich |
| Stufe 4 erreicht | „ICH TRAGE JETZT DICH, FISTUS." |
| Nach Niederlage, zu brav vor Albrecht, Kasten „Aus Mitleid" | eigener Satz |

### Wunschliste im Club (L-CLUB-05)

Sie beginnt 10 s nach Betreten des Clubs und läuft bis zum Backstage. Es ist immer ein Wunsch aktiv, er steht klein und rot unter den Punkten und im Pausenmenü. Reihenfolge wie in A.15.

- **Erfüllt:** Wahnsinn +5, 500 Punkte, Lob. Der nächste kommt nach 15 s.
- **Schon vorher erledigt:** zählt sofort, sobald der Wunsch an der Reihe ist, auch wenn es auf dem Vorplatz war.
- **Ignoriert:** Nach 120 s wechselt sie zum nächsten, der alte kommt ans Ende.
- **Unmöglich:** wird übersprungen, sobald das Ding oder die Figur dafür weg ist.

| Nr. | Erfüllt, wenn | Unmöglich, wenn |
|---|---|---|
| 1 | fünf verschiedene Gäste nach dem Lied gefragt | nie |
| 2 | Bierpong leer getrunken | der Tisch ist kaputt |
| 3 | 0,5 s in die Garderobe gepinkelt | nie |
| 4 | Gin aus der Hand genommen oder nach einem Treffer aufgehoben | Leopold von Schnöselburg und sein Gin sind weg |
| 5 | der Mülleimer an der Tanzfläche ist umgekippt | nie, umgekippt zählt immer |
| 6 | an Theke oder Zapfhahn bedient und Spitzer einmal getroffen | Spitzer ist weg, ohne dass Fistus ihn getroffen hat |
| 7 | Rest mit Kippe getrunken | nie |
| 8 | jemandem die Hose ausgezogen | nie |
| 9 | Vivi das Handy weggeschlagen | Vivi ist weg |
| 10 | das Sofa brennt | nie, verrußt zählt als erledigt |

### Erscheinungen (L-WAHN-01 bis 07)

Ein eigenes Skript wählt in Abständen eine passende Erscheinung aus. Nie in Szenen, bei der Türprüfung, im Trip, auf der Schlussparty oder während ein Boss schwer ausholt, nie zweimal hintereinander dieselbe. Nach Kokain kommen sie 60 s lang doppelt so oft (Kapitel 9).

| Stufe | Abstand | Gleichzeitig |
|---|---|---|
| 1 | 45–75 s | 1 |
| 2 | 30–50 s | 1 |
| 3 | 20–35 s | 1 |
| 4 | 10–18 s | 2 |

| Erscheinung | ab Stufe | Dauer | Ablauf |
|---|---|---|---|
| Augen im Hintergrund | 1 | 4 s | Figuren und Plakate ab 8 m Entfernung folgen Fistus mit den Augen. In dunklen Ecken glimmen Augenpaare, die beim direkten Hinsehen verschwinden |
| Tuscheln | 2 | 3 s | Zischen aus der falschen Richtung, Textblase am Bildrand („Fistuuus ...") |
| Schatten | 2 | bis 5 s | schwarze Gestalt ganz am Bildrand, verschwindet in 0,3 s, sobald man sich hindreht |
| Schritte | 2 | 12 s | Schritte 1,5 m hinter ihm im gleichen Takt. Bleibt er stehen, stoppen sie 0,4 s später |
| Köpfe drehen sich | 2 | bis 6 s | schaut er weg, drehen sich alle Köpfe der Gruppe zu ihm. Schaut er zurück, zucken sie gerade noch weg |
| Beleidigte Gegenstände | 2 | 3 s | Pinkelbecken, Mülleimer, Zapfhahn, Bierflasche oder Box sagen ihren Satz aus A.8, sobald er sie benutzt. Chance 60 %, danach 20 s Pause |
| Gäste mit Fistus' Gesicht | 3 | 1,5 s | alle Gesichter im Bild tragen sein Grinsen und starren. Nach einem Blinzeln (0,12 s Schwarz) ist alles normal |
| Zweiter Fistus | 3 | bis 8 s | steht 8–14 m entfernt in der Menge, winkt und prostet. Unter 4 m oder nach dem Wegschauen ist er weg |
| Gast ohne Gesicht | 3 | bis 12 s | dreht den glatten Kopf immer zu Fistus. Unter 3 m ist er weg |
| Wände bewegen sich | 3 | 6 s | Wände wölben sich um ±12 cm mit 0,2 Hz, die Kollision bleibt |
| Musik verzerrt | 3 | 4 s | Musik leiert um −8 % und läuft kurz rückwärts |
| Eingebildete Gegner | 4 | 8 s | zwei bis drei Angreifer, die aussehen wie echte. Sie schlagen, ohne zu verletzen, und zerplatzen beim ersten Treffer oder nach 8 s zu Konfetti |

- Schein-Gegner durch Pilze sind dieselben Figuren, nur schimmern sie in Regenbogenfarben. Eingebildete zählen nicht zum Angriffskreis, bringen weder Punkte noch Beute und keinen Wahnsinn.
- Stimmen sind nie verständlich, nur Winges „Alleweil!" hört man heraus. Der Text steht in einer Blase.

### Spiegel (L-CLUB-11, L-BACK-01)

- Gespiegelte zweite Kamera in ein eigenes Bild (`SubViewport`, Rezept in Kapitel 1) mit halber Auflösung, in Stufe Niedrig ein Viertel. Sie läuft nur, wenn der Spiegel im Bild und höchstens 6 m entfernt ist.
- Fistus ist darin vollständig zu sehen, mit aktueller Stufe, Flecken und Kleidung. Unter 2,5 m spricht das Spiegelbild den Satz seiner Stufe aus A.8 und zwinkert dabei, obwohl Fistus es nicht tut. Danach 20 s Pause.

## 14. Zonen

Koordinaten in Metern: x nach Osten, z nach Süden, Ursprung in der Mitte. In den Skizzen ist ein Zeichen 1 m breit und eine Zeile 2 m tief. Die Maße sind Startwerte und dürfen sich beim Bauen um bis zu 2 m verschieben, die Anordnung bleibt. Beim Vorplatz zeigt sie den Kern samt Lieferhof, Park und Straße.

**Überall gleich:** Türen 1,2 × 2,2 m, der Club-Eingang und die Backstage-Tür 2,2 × 3,2 m. Theke und Stehtische sind 1,1 m hoch, Tische 0,77 m, Sitze 0,45 m.

| Zone | Szene | Titel | Spielzeit | Figuren |
|---|---|---|---|---|
| 1 Vorplatz | `szenen/zone1_draussen.tscn` | DRAUSSEN | 10–15 min | 38 |
| 2 Club | `szenen/zone2_club.tscn` | DRINNEN | 15–25 min | 28, Udo auf der Bühne und 140 in der dichten Menge |
| 3 Backstage | `szenen/zone3_backstage.tscn` | HINTEN | 6–10 min | 9 Roadies und Verstärkung, Holger, Till, Pärchen |
| 4 Bühne | `szenen/zone4_buehne.tscn`, nutzt den Club-Raum | OBEN | 5–8 min bis zum Ende der Schlussparty, danach freies Spiel | Udo, Trommler, 200 in der dichten Menge |

**Betreten einer Zone (L-ALLG-04, L-ZONE-09, L-ZONE-13):** Abblende 0,5 s, Ladebildschirm mindestens 1,5 s, speichern, Aufblende, Titel für 2,5 s. Der Weg zurück ist zu, erst im freien Spiel gehen alle Türen in beide Richtungen.

### Großgeräte, Kleinvieh und Kater (L-ZONE-15)

Jede Zone bekommt gleich viel davon (`revier.gd`), dazu gleich viele Schlagwaffen (Kapitel 10).

| Zone | Großgerät | Wirkung | Kleinvieh | Kater |
|---|---|---|---|---|
| 1 | Hydrant auf dem Gehweg | 9 s Fontäne, wirft ringsum bis 2,8 m um, löscht Feuer | zweimal Tauben | hinter dem geparkten Wagen |
| 2 | Popcornmaschine im Eingang | 5 s Knallen, wirft bis 2,6 m um, 15 Leben für Fistus | Ratten im Kühlraum und im Raucherhof | auf der Empore |
| 3 | Windmaschine an der Südwand der Kreuzung | 7 s Sturm, bis 9 m in Blasrichtung | Ratten auf beiden Ebenen | im Technikgang |
| 4 | Schaumkanone auf der Hauptbühne | 5 s Schaum, bis 8 m, blendet 3 s, löscht Feuer | Ratten unter der Bühne, Tauben auf der Lichtbrücke | auf der Unterbühne |

- **Auslösen** mit E, einem Tritt, einem schweren Schlag oder einer Schlagwaffe. Danach braucht das Gerät 30 s Pause. Bosse schiebt es nur weg, sie nehmen keinen Schaden und fallen nicht.
- **Tauben** picken, bis Fistus auf etwa 2,5 m heran ist, beim Rennen früher. Dann fliegen alle auf. **Ratten** flitzen in ein Loch in der nächsten Wand. Nach 14 s sind sie wieder da, wenn er weg ist.
- **Herr Schnurres** sitzt in jeder Zone in einem Karton und schaut Fistus nach. Streicheln gibt 5 Leben, danach heilt derselbe Kater 60 s nicht mehr. Beim ersten Mal je Zone 50 Punkte. Wer alle vier findet, bekommt Konfetti und einen Satz. Gemerkt wird das unter `dauerhaft.kater`, nach einer Niederlage gilt wie bei den Punkten der gespeicherte Stand.
- Geräte und Kater stehen als Entdeckungen auf der Karte.

### Zwischenkämpfe (L-ZONE-16)

| Wann | Leben | schwer / leicht | Bedingung |
|---|---|---|---|
| Vorplatz | 250 | 17 / 3,2 | nah an Schlange, Anstellen oder Türstehern, spätestens 25 s nach dem Hinterhof. Prüfung, Aufhetzen und Türsteher warten |
| Club, erster | 350 | 9,7 / 6,2 | ab 2 Minuten auf der Tanzfläche. War die Prügelei früher dran, erst danach |
| Club, zweiter | 650 | 10,4 / 6,8 | nach Prügelei und Messer. Albrecht stellt sich erst danach |

- `Zwischenkampf` (`skripte/zonen/zwischenkampf.gd`) hängt an Zone 1 und 2 und führt den Ablauf: Ruhe, er kommt, er redet, Kampf, Fistus liegt, er stichelt. Die Zone sagt mit `zwischenkampf_faellig()`, wer dran ist.
- `Zwischengegner` (`skripte/figuren/zwischengegner.gd`) übernimmt Körper, Kleidung und Stimme eines Gastes. Nie gewählt werden Leute mit Namen oder Aufgabe, in der Schlange, mit `ruf`, Liegende, Wütende und Gesichter, die schon einmal verloren haben. Passt niemand, kommt einer herein.
- **Kampfarten:** Klammerer halten 1,4 s fest, viermal Ausweichen drücken befreit. Treter treten und wirbeln mit weitem Winkel. Werfer halten 4,5 m Abstand und werfen Flaschen. Wegläufer schlagen zu, rennen höchstens 5,5 m fort und winken. Jeder dritte Angriff ist der schwere.
- **Kreis:** Bis zu sieben Gäste aus 16 m Umkreis stellen sich auf einen Ring von 4,4 m und feuern an. Jeder Platz liegt auf dem Wegenetz und ist frei von Körpern der Einrichtung. Danach gehen alle an ihren alten Platz.
- **Eine Bühne für alle Einzelkämpfe:** `Kampfleitung.nimm_buehne()`, `gib_buehne()` und `raeume_buehne()` sorgen für 60 s Abstand. Bosse und Prügelei räumen sie.
- **Kein Neustart:** Haut ihn im Kampf oder beim Sticheln danach etwas um, liegt er 3 s und steht mit halbem Leben auf (L-ZONE-16).
- Besiegte stehen im Spielstand unter `merker.zwischen`. Alle Zahlen liegen in `werte/zwischenkampf.cfg`.

### Zone 1: Vorplatz (L-DRAUSSEN-01 bis 18)

Der Kern bleibt 40 × 32 m, Clubfassade, Neonschild und Imbisswagen bleiben, wie sie sind. Neu sind die gefüllte Mitte, eine zweite Höhe über der Pfandgarage im Lieferhof, der Pavillon im Park und Leute überall. Begehbar sind rund 2.800 m² samt Straße.

**Übersicht** (ein Zeichen etwa 1 m, eine Zeile 2 m, Norden oben, links der z-Wert. Es gelten die Tabellen)

```
 -16                #####2####################4############################
 -14                #       #       ======= 5 : 6           #   BB 13 BB  #
 -12                #  1    #       =======   :             # o           #
 -10                #       #       =======   :  K1  b      #          o  #
  -8                #    3  #    7                       14 #             #
  -6                #       +                         t     # o   P12     #
  -4  ##############+########                               #     PPP   o #
  -2  #L16sssLDDDDDD# <ssssS               I     bb bb      #             #
   0  #/  WW  DD15DD#          F    9                       +             #
   2  #/  WW        #                                       +             #
   4  #/           C#  8                               A    #           o #
   6  #             #  8                 A       11         #        K4   #
   8  #MM   K2      #         K3                            # o           #
  10  #MM           +                                  A    #             #
  12  #MM           #                            A          #           o #
  14  #           C #    G          10      V               #             #
  16  #######    ############    ######      ####################    ######
  18  #                                                                   #
  20  #X                                                                 X#
  22  #X                  HHHHHH                17                       X#
  24  #X                                                  A              X#
  26  #                                                                   #
  28  #####################################################################
```

| Zeichen | Bedeutung |
|---|---|
| # , + , Lücke | Wand oder Zaun, Tor oder Durchgang, offener Weg zur Straße |
| = , : | Absperrband der Schlange, roter Teppich |
| s, S | Treppe, unteres Ende. `<` ist der Absatz oben |
| L, / | Laderampe 1,2 m hoch, Auffahrt dazu |
| D | begehbares Dach der Pfandgarage, 3,4 m hoch |
| P, B | Pavillon mit 0,6 m hohem Boden, Beete |
| K1 bis K4 | Kampfplätze |
| F, I, b, V, G, t, C | Feuertonne, Müllinsel, Bierbänke, Fahrradleichen, Altglas, Stehtisch, Container |
| W, M, A, H, X, o | Lieferwagen, Müllwagen, Auto, Bus, Straßensperre, Baum |

**Räume und Bereiche**

| Raum | x | z | Boden | Zweck | Licht | Schritte, Hall | Kleine Geschichte |
|---|---|---|---|---|---|---|---|
| Hinterhof | −20 bis −12 | −16 bis −4 | 0 | Start, Pflicht-Bier, Schläge üben | eine gelbe Funzel am Notausgang, das Bier leuchtet warm | Asphalt, Bass durch die Wand | Am Container hängt ein Zettel: „Fistus: Leerung Di und Fr" |
| Eingang | 2 bis 14 | −16 bis −5 | 0 | Prüfung, Türsteherkampf | Neonpink, Lichtkegel über der Tür | Teppich gedämpft, sonst Asphalt | Neben der Tür führen Jannik und Kai eine Strichliste „Heute geflogen", Kai hat sich selbst dreimal eingetragen |
| Schlange | −8 bis 3 | −14 bis −6 | 0 | klauen, aufhetzen, Hemd | Pink von der Fassade, am Ende eine warme Laterne | Asphalt | Zwei streiten seit einer Stunde, wer zuerst da war. Beide waren zuletzt da |
| Platzmitte | −14 bis 14 | −5 bis 3 | 0 | Treffpunkt, Durchgang | Feuerschein im Westen, Lichterkette über den Bänken | Asphalt, Knistern | Auf der Müllinsel steht ein Schild „Hier entsteht ein Brunnen. Baubeginn 1998" |
| Imbiss | 7 bis 20 | −10 bis 0 | 0 | Essen, Reste | warmes Gelb aus dem Wagen | Asphalt, Zischen | Winge hat „Heute frisch" durchgestrichen und „Heute" daruntergeschrieben |
| Parkplatz | 0 bis 20 | 3 bis 16 | 0 | Bier, Schnaps, Joints am Kofferraum | Innenlicht des Kombis, Laterne | Asphalt, scheppernde Anlage | Der Fahrer sucht seit Stunden seinen Schlüssel, er steckt |
| Haltestelle | −9 bis −1 | 11 bis 16 | 0,12 | Schläfer im Bananenkostüm | flackernde Laterne | Platten | Der Fahrplan kennt eine Abfahrt: „Mo" |
| Dixi-Ecke | −20 bis −12 | 2 bis 8 | 0 | umtreten, Aufwach-Ort | grünliche Röhre am Mauerpfosten | nass | Die Wartenden wissen, wer drinsitzt: „Der sitzt da seit Dienstag" |
| Außentreppe | −18,2 bis −12,6 | −4 bis −2,4 | 0 bis 3,4 | Weg aufs Dach | rote Notleuchte am Absatz | Metall | Schild „Fluchtweg. Bitte nur fliehen, wenn nötig" |
| Dach der Pfandgarage | −26 bis −20 | −4 bis 2 | 3,4 | Ausblick, Lager für Wurfgeschosse | Lichterkette, Neonschein über die Mauer | Kies, Wind | Hier wohnt Uwe: Zelt, Planschbecken, Klingelschild „Penthouse" |
| Laderampe | −34 bis −26 | −4 bis −1,2 | 1,2 | Aufgang zum Dach, Beute im Lieferwagen | kaltes Weiß über dem Rolltor | Metall | Lieferung für „Spitzer": 40 Kisten alkoholfrei. Niemand will unterschreiben |
| Lieferhof | −34 bis −20 | −1 bis 16 | 0 | Nachschub, Freiluftprügelei | Natriumlampe, Warnblinker des Müllwagens | Beton, kurzer Hall | Zwei Fahrer spielen um Pfandflaschen, einer schuldet dem anderen inzwischen den Müllwagen |
| Park | 20 bis 34 | −16 bis 16 | 0 | Joints, Ruhe, Versteck | Mondblau, vier alte Laternen, Glühwürmchen | Kies auf den Wegen, sonst Gras | Das Denkmal am Weg hat keinen Kopf mehr, aber einen Pylon |
| Pavillon | 25,5 bis 30,5 | −6,5 bis −1,5 | 0,6 | Bühne im Kleinen | bunte Birnen, eine tot | Holz | Ein Straßenmusiker spielt seit drei Tagen denselben Akkord |
| Straße | −34 bis 34 | 16 bis 28 | 0 | Rundweg, Verfolger abhängen | Laternen, Fenster, Blaulicht hinter der Sperre | Asphalt | Der Busfahrer wartet auf Montag |

**Wichtige Orte**

| Nr. | Ort | x, z |
|---|---|---|
| 1 | Müllcontainer, Start | −17, −11 |
| 2 | Notausgang ohne Klinke | −15, −16 |
| 3 | Pflicht-Bier am Boden | −15, −7 |
| + | Holztor zum Vorplatz | −12, −5 |
| 4 | Eingang mit Neonschild, das Wahrzeichen: von jedem Punkt des Platzes, vom Dach und vom Parkeingang zu sehen | 6, −16 |
| 5, 6 | Jannik, Kai | 4, −13 und 8, −13 |
| 7 | Ende der Schlange mit dem Gast im Hawaiihemd | −7, −7 |
| 8 | Dixi 1 und 2 (besetzt) | −17,5, 4,8 und −17,5, 7 |
| 9 | Lastenrad „Gudrun", Klapptisch, Bio-Bernd | −4, 0,6 |
| 10 | Haltestelle mit dem Schläfer | −4, 14,6 |
| 11 | Kombi mit offenem Kofferraum, Campingstühle | 9, 6,9 |
| A | weitere Autos, Marias Wagen | 15, 5 / 15,6, 10 / 9,4, 12,2 und 1, 5,8 |
| 14, t, b | Imbisswagen, Stehtisch mit Resten, Bierbank | 17,6, −7 / 14, −7 / 12, −9 |
| F | Feuertonne mit Paletten und Kisten zum Sitzen, drei Leute | −9, −0,5 |
| I | Müllinsel: Rondell mit Bordstein, toter Baum, Säcke, umgekippte Roller, Durchmesser 3 m. Nahebei Einkaufswagen und Litfaßsäule | 3, −1,6 / −1,1, 0,4 / −1,9, −1,9 |
| bb | zwei Biertischgarnituren unter der Lichterkette | 9,5, −2 und 12,5, −2 |
| V, G | Fahrradständer voller Leichen, Altglascontainer | 4,5, 13,4 und −14,5, 14 |
| S | Außentreppe: Fuß −12,6, Absatz −18,2 bis −20, dahinter Mauerlücke zum Dach | −12,6 bis −20, −3,2 |
| 15 | Uwes Lager auf dem Dach | −23, −1 |
| 16 | Aufgang von der Laderampe zum Dach, 1,3 m breit | −30 bis −26,2, −3,3 |
| / | Auffahrt auf die Laderampe, 1,8 m breit | −33,1, −1,2 bis 5 |
| W | Lieferwagen, rückwärts an der Rampe, Türen offen | −29,2, 1,4 |
| M | Müllwagen | −32,7, 11 |
| 12 | Musiker auf dem Pavillon, neben dem Durchgang | 29,6, −5,5 |
| 13 | Gemeinschaftsbeet hinter der Hecke | 27, −13,4 |
| 17 | Baugrube mit Zelt und Absperrung | 8, 22,5 |
| – | Kiste mit dem Mann, der den Eisbeutel hält | 13,3, −13,2 |
| – | zwei Fahrer beim Spiel um Pfandflaschen, Fahrer auf Schlüsselsuche | −28,2, 3,1 / 7,4, 8,3 |
| – | Tischtennisplatte aus Beton, das Netz ist ein Brett, darauf Becher | 11,3, 2,1 |
| – | an der Schlange: Bollerwagen mit leerem Fass, Klappleiter mit umgefallenem Farbeimer, Bierbank | −7,8, −4,4 / −8,7, −12,9 / −3,9, −5 |
| – | Straße: Verkehrsinsel mit gefälltem Poller, Einkaufswagen, Poller in der Einfahrt | 2,4, 22 / −2,9, 19,6 / 2,3, 16,2 |
| – | Straße Ost: Wohnzimmer mit Sofa und rauschendem Fernseher, liegender Pizzaroller, offener Schacht | 28,3, 20,6 / 15, 19,7 / 20,9, 20,6 |
| – | Straße West: „Zu verschenken" mit Matratzen und Kühlschrank, Leihroller auf einem Haufen, Telefonzelle voller Pfand | −27, 24 / −20,5, 19,9 / −12,6, 26,7 |
| – | Kugelgrill mit Decke | 28,9, −10,2 |

**Wege**

- **Hauptweg:** Container → Holztor → Ende der Schlange → rund um das Absperrband → roter Teppich → Tür. 34 m, nie durch eine zweite Tür. Beim Verlassen des Tors liegt die Fassade frei im Bild, links beginnt die Außentreppe, geradeaus steht der Gast im Hawaiihemd unter der Laterne.
- **Rundweg West, zwei Höhen:** Platzmitte → Durchgang bei z 10,5 → Lieferhof → Auffahrt → Laderampe → Dach → Außentreppe → Platzmitte. 75 m, in beide Richtungen.
- **Rundweg Ost:** Imbiss → Durchgang bei z 1 → Pavillon → Parkweg → Tor bei x 27 → Straße → Lücke im Bauzaun → Parkplatz.
- **Großer Rundweg:** Lieferhof und Park sind über die Straße verbunden.
- **Höhen:** Platz 0, Bordstein 0,12, Pavillon 0,6, Laderampe 1,2, Dach 3,4 m. Alle Aufgänge sind Schrägen: Außentreppe 31°, Aufgang 16 bei 30°, Auffahrt 11°, Pavillon zwei Stufen als Rampe. Geländer 1,1 m mit Kollision an jeder Kante über 0,6 m, nur an der Ladekante hinter dem Lieferwagen keines, der Sprung hinunter ist harmlos. Umgehauene fliegen über das Geländer und landen ohne Schaden unten. Fistus kommt nicht in den verschlossenen Hinterhof und vom Dach nicht auf die Mauerkrone.
- **Fluchtwege:** Jeder Bereich außer Hinterhof und Dach hat drei Ausgänge, das Dach zwei. Wer die Runde West oder Ost einmal ganz läuft, hängt Verfolger ab. Ängstliche fliehen zum Törchen bei x −16, vom Park aus zur Straße.

**Kampfplätze** (frei von Hindernissen, mindestens zwei Ausgänge)

| Platz | Fläche | Ausgänge | Zum Werfen, Umwerfen, Zerschlagen |
|---|---|---|---|
| K1 Vor der Tür (Jannik und Kai) | 9 × 9 m, x 3 bis 12, z −14 bis −5 | Platzmitte, Imbiss, Schlange | Absperrpfosten, Aschenbecher, Bierbank, Stehtisch, Mülleimer |
| K2 Lieferhof | 8 × 8 m, x −31 bis −23, z 4 bis 12 | Durchgang, Straße, Auffahrt | Kistenstapel, Paletten, Tonne, Leergut vom Dach |
| K3 Westplatz (Bio-Bernd) | 8 × 8 m, x −13 bis −5, z 3 bis 11 | Platzmitte, Straße, Lieferhof | Lastenrad, Klapptisch, Dixis, Feuertonne setzt in Brand |
| K4 Parkwiese | 8 × 8 m, x 22 bis 30, z 3 bis 11, der Weg führt hindurch | Durchgang, Tor, Pavillon | Bänke, Tonne, Fahrrad |

Die Kampfplätze stehen als `kampfplaetze` im Grundriss. Damit auch sie nicht kahl wirken, liegt dort Flaches ohne Kollision: auf K3 Hüpfkästchen bis zur Bierflasche und ein Kreideumriss, auf K2 Ladezone, Reifenkreise und gelbe Fußspuren.

Sonst ist keine Fläche über 5 × 5 m leer, auch nicht auf Straße, Dach und Parkwiese. Ein Test legt ein Raster von 0,25 m über alle Räume. Belegt ist, wo etwas Festes 0,3 bis 1,8 m über dem Boden steht. Jedes leere Quadrat über 5 m außerhalb der Kampfplätze ist ein Fehler.

**Die drei Wege erkennt man ohne Erklärtext**

| Weg | Was man sieht |
|---|---|
| Verkleidung | Sobald Fistus durch das Tor ist, gehen zwei zur Tür: Einer im Hawaiihemd darf hinein, einer im Pulli wird weggeschickt. Auch dem im Hemd kann man es abnehmen, wenn er umfällt. Stellt Fistus sich währenddessen an, geht die Tür sofort zu. Daneben hängt ein Schild mit durchgestrichenem Müllsack und einem Hawaiihemd mit Haken. Am Ende der Schlange leuchtet genau so ein Hemd unter der Laterne |
| Aufhetzen | Zwei in der Schlange schubsen sich ab und zu, Jannik und Kai recken dann die Hälse und Kai macht für 3,5 s einen Schritt von der Tür weg, ohne den Weg zu verstellen. Je Provokation wird das Gedränge sichtbarer: Köpfe drehen sich, Fäuste gehen hoch, beide Türsteher drehen sich zur Mitte der Schlange |
| Kampf | Auf einer Kiste rechts neben der Tür sitzt einer mit Verband und Eisbeutel: „Zu zweit sind die unfair. Einzeln auch." Jannik lässt die Knöchel knacken und winkt Fistus heran, wenn er näher als 6 m kommt, höchstens alle 14 s |

**Entdeckungen** (abseits des Hauptwegs, jede mit Eintrag auf der Karte)

| Name | Ort | Was dort ist | Bringt |
|---|---|---|---|
| Penthouse | Dach, −23, −1 | Uwe schläft im Planschbecken. Zelt, Grill, Klingel, eine Topfpflanze, die keine Tomate ist | zwei Joints, Schnaps, Uwes Sonnenbrille. Vom Absatz der Außentreppe reicht ein Wurf bis zum Ende der Schlange (12 m), und niemand schaut nach oben: beste Stelle zum Aufhetzen |
| Falschlieferung | Lieferwagen, −29,2, 0 | 40 Kisten alkoholfreies Bier, dahinter eine echte. Greift Fistus zum alkoholfreien, stellt er es angewidert zurück | sechs Bier, ein Kistenstapel, der von der Rampe in den Kampfplatz stürzt |
| Der eine Akkord | Pavillon, 29,6, −5,5 | Straßenmusiker mit einer Saite, vor ihm der Hut mit genau zwei Euro | Klauen: „ZWEI EURO!" Fistus hat endlich zwei Euro und verliert sie sofort im Gully. Der Hut zählt als Kleidung |
| Tomaten | Beet, 27, −13,4 | Gemeinschaftsbeet hinter der Hecke mit Schild „Tomaten (Bio-Bernd)". Es sind keine Tomaten | drei Joints. Anpinkeln oder Anzünden macht Bio-Bernd zum Gegner, wo immer er steht |
| Baugrube | Straße, 8, 22,5 | Absperrung, Zelt, Schild „Feierabend seit 2019". Im Zelt läuft ein Radio | Pylon zum Aufsetzen, Bier vom letzten Arbeitstag |
| Fahrplan Mo | Bus, −11, 22 | Der Fahrer wartet mit laufendem Motor auf Montag. E an der Tür nennt den Grund | Anhauen, Beleidigen, Hupen lockt Zuschauer von der Schlange weg |
| Leergutautomat | Altglas, −14,5, 14 | Einwurf „nur ganze Flaschen", drinnen flucht jemand über den Lärm | drei leere Flaschen, je Tritt ein Scheppern, das Gäste in 10 m Umkreis ablenkt |

**Boden**

- Asphalt aus drei Tönen mit Rissen, geteerten Flicken, Gullydeckeln und ausgeblichener Parkmarkierung. Bordsteine an Haltestelle, Müllinsel und Straße. Reifenspuren führen in den Lieferhof.
- Pfützen in drei Stufen: feuchter Rand ohne harte Kante, flaches Wasser, spiegelnde Mitte. Das Neonlicht spiegelt sich in denen vor der Fassade. Sie liegen in Senken und unter der Dachrinne, nie mitten auf ebenem Boden.
- Lieferhof Beton mit Ölflecken, Park Gras und Kies mit ausgetretener Kante, Dach Kies.

**Sichtachsen**

- Vom Holztor: vorn der Treppenfuß, im Spielbereich Feuertonne und Schlange, im Durchblick Neonschild und Imbisslicht.
- Vom Dach: vorn Uwes Lichterkette, durch die Mauerlücke der ganze Platz mit Neonschild, dahinter die Häuser der Straße. Die Lücke ist 5 m breit (z −1,5 bis 1,5 und am Absatz), sonst bleibt die Mauer 5 m hoch.
- Vom Durchgang im Park: vorn Efeu und Torbogen, dann der beleuchtete Pavillon, dahinter dunkle Bäume.
- Vom Lieferhof: hinter dem Durchgang die Dixis und das Pink der Fassade, damit man zurückfindet.
- Vom Parkplatz: über die Autos die Müllinsel, dahinter Teppich und Tür.
- Nirgends Weltende: im Norden Club, Halle und Brandwand, im Süden die Häuserzeile, an beiden Straßenenden Sperre, Blaulicht und Dunst, hinter dem Parkzaun Hecke und Hausgiebel.

**Figuren:** 34 Gäste, 12 in der Schlange und 22 an den Treffpunkten. Dort gibt es mehr Plätze als Leute, damit sie wechseln können. Neue Gäste kommen durch das Törchen im Südwesten, das nur für Gäste aufgeht. Jeder Platz hat drei bis vier Leute, und jeder zweite tut etwas: Hände wärmen, zuprosten, telefonieren, frieren, grölen, auf Uwe zeigen. Dazu neun mit festem Ort, die niemand angreifen kann: Schläfer im Bananenkostüm, Uwe, Musiker, der Mann mit dem Eisbeutel, zwei Sitzende (Feuertonne, Park), zwei Fahrer im Lieferhof, einer am Kombi. Keine zwei gleichen Gesichter stehen am Anfang näher als 12 m.

**Meilenstein 6 im Grundriss**

- **Bio-Bernd:** kämpft auf K3. Er folgt Fistus bis zur Straße und in den Lieferhof, nicht aufs Dach und nicht in den Park, dort hält er Vorträge von unten. Das Lastenrad steht am Rand von K3 und kippt nach Osten, weg vom Kampf.
- **Schläfer im Bananenkostüm:** liegt auf der Bank der Haltestelle, (−4, 13,9), durchsuchbar von vorn.
- **Kleidung (L-ASO-12):** Draußen gibt es Hut (Musiker, Gäste), Basecap, Sonnenbrille (Uwe, Gäste), Blumenkette (Gäste), Fahrradhelm (Bio-Bernd) und Pylon (Baugrube), dazu die Fundstücke nach dem Filmriss.
- **Drink zustecken:** Bier und Reste gibt es am Stehtisch und an den Bierbänken, beide höchstens 12 m vom Rand der Schlange entfernt.
- **Prüfung:** Fistus steht bei (6, −10,6). Hinter ihm sind 4 m frei, damit das Umkippen nichts trifft. Die Antworten sind nach Kapitel 17 verlallt.
- **Gästearten:** Jeder Treffpunkt hat alle drei Arten: Meckerer mit verschränkten Armen, Schläger breitbeinig, Ängstliche mit hochgezogenen Schultern und am Rand.
- **Lebendige Gäste:** Sie wechseln zwischen Schlange, Feuertonne, Bänken, Imbiss, Dixis und Park, wärmen sich die Hände, stoßen an, rauchen, frieren, zeigen einander das Handy. Ein Platz gehört zu einer Tätigkeit, nicht zu einer Figur.
- **Aufwach-Orte:** im umgekippten Dixi 1 bei (−17,5, 4,8), es liegt nach Norden, die Tür ist nach Osten aufgeklappt, davor sind 2,5 m frei. Zugedeckt im Lastenrad bei (−4, 0,6), Blick auf Bio-Bernd bei (−4,6, 2,6). Beide liegen im Umkreis von 3 m frei.

**Bau und Leistung**

- Kern, Lieferhof und Dach, Park, Straße sind vier Knoten. Kleinteile verschwinden ab 45 m, Figuren und Autos haben drei gröbere Netze für die Ferne, Häuser zwei. Obergrenzen je Bild wie in Kapitel 3, gemessen an Dach, Holztor, Straße Süd, Park und Schlange. Stand 0.2.5 in Primitiven und Zeichenaufrufen: Dach 563.729 und 562, Holztor 565.133 und 552, Straße Süd 441.765 und 407, Park 599.183 und 693, Schlange 457.568 und 425. Der teuerste von 15 Blicken ist die Südwestecke mit 630.384 und 691.
- Das Dach ist erst über Rampe oder Außentreppe zu erreichen, beide sind von Anfang an offen. Der Hinterhof bleibt bis zum Pflicht-Bier zu, die Treppe liegt außerhalb.
- **Abgenommen,** wenn ein Lauf beide Rundwege in beide Richtungen geht, jeder Verfolger Treppe und Rampe schafft, Fistus an keiner Stelle vom Geländer fällt, alle Räume und Entdeckungen auf der Karte stehen, das Raster keine leere Fläche meldet und Zone 1 in jeder Reihenfolge schaffbar bleibt.

**Ablauf**

| Schritt | Auslöser | Was passiert |
|---|---|---|
| Hinterhof | Ende der Eröffnungsszene | Fistus klettert aus dem Container (1,5 s). Pegel 0, kein Entzug, Tor verschlossen. Tafeln 1 bis 8 aus A.18 nacheinander, jede mindestens 1,5 s und bis die Aktion einmal gemacht ist. Was er vorher schon gemacht hat, zählt mit |
| Pflicht-Bier | E am Bier, dann trinken | Nehmen geht von Anfang an, dann springen die Tafeln zu 7. Bis es leer ist, gibt er es nicht her: kein Werfen, kein Tauschen. Er trinkt es auf ex in 4 s. Pegel steigt auf 40, Wahnsinn Stufe 1, die Krawatte spricht. Erst jetzt bricht das Tor nach zwei Tritten auf, daneben steht „{taste:treten} Eintreten". Auch E tritt zu. Vorher wackelt es nur und zeigt den Hinweis, dass erst das Bier dran ist |
| Vorplatz | Tor offen | freies Spiel |
| Tür | siehe unten | Zone 2 |

Nach einer Niederlage steigt Fistus aus dem Container, das Tor ist offen, Bier und Tafeln entfallen. Beim Laden und bei „Zone neu starten" ebenso, wenn er das Bier schon getrunken hatte, sonst beginnt der Hinterhof bei 0 % von vorn.

**Weg 1, Verkleidung (L-DRAUSSEN-01, 02, 10, 11, 12)**

1. Dem Gast das Hawaiihemd abnehmen. Fistus zieht es sofort über.
2. E am Ende der Schlange: Anstellen, kurze Abblende, Fistus steht vor den Türstehern. Ohne Hemd schubsen sie ihn 3 m zurück, das zählt nicht als Erwischtwerden und macht keinen Schaden. Mit Hemd an der Schlange vorbei gilt dasselbe. Anstellen geht nicht, solange ihn jemand verfolgt oder die Schlange sich prügelt.
3. **Prüfung:** drei Fragen aus A.11, zufällig, keine doppelt. Hat jemand gepetzt, vier. Je Frage 8 s, Antwort mit 1, 2 oder 3 in zufälliger Reihenfolge. Auch nach einer schnellen Antwort mustern sie ihn, bis 5 s um sind. Die Antworten sind nach Kapitel 17 verlallt.
4. **Gleichgewicht:** In der Bildmitte unten liegt eine kleine Wasserwaage. Der Blick ist fest auf die Türsteher gerichtet, das Bild kippt zur Seite, und nur die waagerechte Mausbewegung zieht es gerade: 0,05° je Pixel mal Mausempfindlichkeit. Die Neigung läuft über alle Fragen weiter. Ein simulierter Spieler (0,25 s Reaktion, höchstens 30° je Sekunde) fällt damit bei 0 bis 50 % Pegel fast nie um, bei 100 % meistens zweimal. Der Schwung wechselt zufällig alle 0,8–2 s und beträgt 4° je Sekunde bei 0 % Pegel, 12° bei 50 %, 24° bei 100 %. Dazu verstärkt sich jede Neigung von selbst um 20 % je Sekunde. Über 30° kippt Fistus um und wird wieder hingestellt.
5. **Fehler:** falsche Antwort, keine Antwort, Umkippen, Rülpser, Hose nass, Beleidigen. Rülpser kommen nur, solange Bier wirkt (Kapitel 9), also wartet man vorher besser eine Minute. Es zählt nur, was während der Prüfung passiert. Nach dem ersten Fehler gibt es eine Warnung, nach dem zweiten ist er erwischt. Petzt in dieser Zeit jemand, gilt das für den nächsten Versuch. Den Hinweis zur Prüfung sagt die Krawatte beim Anstellen, die erste Frage und ihre Uhr starten, wenn die Blase weg ist.
6. Während der Prüfung stehen Pegel und Harndrang still, außer beim Trippeln, das läuft weiter.
7. Geschafft: Die Tür geht auf, dahinter fliegt das Hemd weg.

**Weg 2, Aufhetzen (L-DRAUSSEN-03, 13)**

- Als Provokation zählt jede dieser Taten an einem Gast der Schlange, im Abstand von mindestens 2 s: mit etwas bewerfen, anpinkeln, beklauen, beleidigen, schlagen, ein Getränk zustecken. Fistus pfeift danach von selbst unschuldig, wenn ihn niemand gesehen hat.
- Je Provokation wird das Raunen lauter. Vergehen 60 s ohne neue, sinkt der Zähler um eins.
- Das geht ab vier Gästen in der Schlange. Nach der dritten prügeln sich nach 2 s alle, Jannik und Kai gehen dazwischen. Die Tür ist 15 s frei: Das Neonschild blinkt grün, die Krawatte ruft „LAUF!".
- Wer in dieser Zeit durch die Tür geht, ist drin. Wer beim Ablauf näher als 4 m an der Tür steht, ist erwischt. Danach endet die Schlägerei nach 10 s: Der Gast im Hawaiihemd stellt sich ans Ende, die anderen humpeln davon. Die Schlange füllt sich alle 5 s um einen Gast wieder auf, der Zähler steht auf 0.

**Erwischt (L-DRAUSSEN-04):** Beim ersten Mal werfen ihn beide in den Container, in Ich-Sicht, mit „Recycling." und „Restmüll, du Idiot!". Er verliert kein Leben und behält das Hemd. Beim zweiten Mal beginnt sofort der Kampf (Kapitel 15). Beide Wege zählen zusammen.

**Weg 3, Kampf (L-DRAUSSEN-14):** Der erste Schlag, Tritt, Stich oder Wurf, der einen der beiden trifft, startet ihn, jederzeit. Rülpsbombe, Umgeworfenes und Anpinkeln nicht, das kommentieren sie nur.

**Türsteher sonst (L-DRAUSSEN-15):** Schandtaten auf dem Vorplatz kommentieren sie nur. Auf Petzen sagen sie „Aha." und schauen Fistus streng an.

### Zone 2: Club (L-CLUB-01 bis 15)

Die Halle mit Bühne, Tanzfläche und Theke bleibt, wo sie ist. Neu sind die begehbare Empore, Kühlraum und Leergutgang hinter der Bar, die Spielecke, die Gasse hinter den Klos und ein größerer Raucherhof. Begehbar sind rund 1.480 m² statt 900 m² (Faktor 1,6).

**Erdgeschoss** (Skizze, ein Zeichen etwa 1 m, Norden oben, es gelten die Tabellen)

```
z            #################
-20          #      DJ       #
             #               #
-14          #L             L#
-12  ########=================##+#####
-11 #cc K cc#~~2                 1   #
 -9 #   K   +     .............  h   #
 -7 #c 14  c#T    .............      ###############
 -5 #cc   cc#T    .............      #  bb     bb  #
 -3 ##+######T 5  .....13...... 12   #             #
 -1 #kk  k#  T    .............      +   F     f   #
  1 #  15 #  T    .............      #        11   #
  3 #k   k#==T  m              t     #   H         #
  5 #  k  +  4     t   t   t         #S            #
  6 ########    6             8      #S     w w w  #
  7        #      rSSSSSSs       7   #S            #
  8        #G    ,r,,,,,,,,,,,,,,,,,,#S,  17       #
 10        #G9   ,,,,,,,,,,,,,,,,,,,,#,,        cc #
 12        ##+##      ##+##############  ###########
 13         # #  KK    #p     w#        #
 15         ### # KK 16#p 10    # 18  c#
 17           #A       #        +      c#
 19           #A  M M  # k k k  # cc   ##
 20           ###########################
```

**Empore und Treppen** (Boden 3,7 m)

```
-10  #L19#
 -8  #   |
 -4  # 20|        frei bis zur Tanzfläche
  2  #   |
  6  #   |
  7  #   |rSSSSSSs           |  Außentreppe
  8  #   '-r------------------#S
 10  #      21        22      +'   Tür zum Hof
 12  ##########################
```

| Zeichen | Bedeutung |
|---|---|
| S, s, r | Treppe, unteres Ende, oberer Absatz |
| , | überdacht von der Empore, lichte Höhe 3,5 m |
| T, G, M, A, K, F, H, w, b, c, k | Theke, Garderobe, Merch, Automat, Kicker, Feuertonne, Heizpilz, Biertisch, Bank, Kiste oder Container, Leergut (in den Klos Kabinen) |

**Räume**

| Raum | x | z | Höhe | Zweck | Licht | Schritte, Hall | Kleine Geschichte |
|---|---|---|---|---|---|---|---|
| Halle | −15 bis 15 | −12 bis 12 | 7, unter der Empore 3,5 | Party, alle Schandtaten | warme Inseln, Lila und Pink an der Tanzfläche | Holz, auf den Teppichen (Chill-Ecke, Eingang, vor Albrecht) Teppich, Tanzfläche Leuchtboden, ohne Hall | Zwei Gäste prügeln sich seit Stunden, keiner sieht mehr hin |
| Bühne (nicht erreichbar) | −8 bis 8 | −20 bis −12 | 8, Boden 1 | Udo, Durchsagen | Pink, Strahler, Laser | Leuchtboden | Auf dem Pult steht ein Schild: „Keine Wünsche. Doch: Ruhe." |
| Empore West | −15 bis −12,2 | −10 bis 8,8 | 3,2 | Blick auf Bar, Tanzfläche und Bühne, Lichtpult | Rot, Lichterkette am Geländer | Metall | Die Beleuchterin ist weg, am Pult klebt ihre Kündigung |
| Empore Süd | −15 bis 15 | 8,8 bis 12 | 3,2 | Lümmelecke mit Matratzen, Weg nach draußen | Bernstein, zwei Stehlampen | Metall, auf dem Teppich Teppich | Jemand hat hier eine Woche gewohnt: Zahnbürste, Topfpflanze, Mietvertrag |
| Kühlraum | −23 bis −15 | −11 bis −3 | 3 | Nachschub der Bar | kaltes Blau, eine flackernde Röhre, Dunst am Boden | Fliesen, kurzer blecherner Hall | Der Garderobier („Bin gleich wieder da, seit Donnerstag") sitzt eingewickelt auf einem Fass, weil die Tür von innen klemmt |
| Leergutgang | −19 bis −15 | −3 bis 6 | 3 | Rückweg vom Kühlraum in die Halle | eine nackte Glühbirne | Beton | Türme aus Bierkästen, Strichliste an der Wand: „Pfand: unser Rentenplan" |
| Spielecke | −10 bis −1 | 12 bis 20 | 3,5 | Kicker, Automat, Merch | Grün über dem Kicker, Automat leuchtet blau | Teppich | Der Merch-Stand: 400 UDO-Shirts, verkauft: 0, eines davon an Udo |
| Klos | −1 bis 9 | 12 bis 20 | 3 | Spiegel, Pinkeln, Rauswurf | kaltes Weiß | Nass, langer Hall | Kabine 2 ist seit der Eröffnung besetzt |
| Gasse | 9 bis 18 | 12 bis 20 | offen | Hinterausgang der Klos | eine Natriumlampe, Blaulicht aus der Ferne | Asphalt | Neben dem Container steht der Lüfter der Klos, davor ein Klappstuhl mit Aussicht |
| Raucherhof | 15 bis 29 | −7 bis 12 | offen | Luft holen, Joints, Freiluftschlägerei | Feuerschein, Heizpilz, Lichterketten, Nachthimmel | Asphalt, um die Feuertonne ein Kiesbett, Musik gedämpft | Eine Runde diskutiert seit Mitternacht, wer das Feuer ausmacht |

Die Klänge stehen als Rechtecke in `ClubAnbauten.KLAENGE`, der erste Treffer zählt. Empore und Außentreppe klingen nach Metall (`klang_oben`). `test_club_pruefung` geht jeden Raum ab, in Zone 2 und in Zone 4.

**Wichtige Orte**

| Nr. | Ort | x, z |
|---|---|---|
| DJ, L | Pult, zwei Lautsprechertürme, Neonschild „UDOPIA". Zum Club offen, davor Absperrgitter (=). Die unsichtbare Sperre darüber hält nur Fistus auf, auch von der Empore aus | −8 bis 8, −20 bis −12 |
| . , 13 | Tanzfläche 12 × 10 m mit Leuchtplatten, darüber die Discokugel (Wahrzeichen) in 5,4 m | 0, −3 |
| 1, h | Backstage-Tür (+) mit Albrecht, daneben der Hocker mit dem Shake | 11, −12 und 13, −10,4 |
| 2 | Bierfass, daneben der Tisch mit dem Kopfstand-Gast, drei Freunde, eigener Strahler | −10,85, −10,45 und −9,6, −10,25 |
| T | Theke 10 m, dahinter Spitzer und das Schnapsregal. Offen am Nordende, von dort 2 m bis zur Kühlraumtür | −11, −8 bis 2 |
| 4 | Greta am Südende der Theke, die linke Hand klebt auf der Platte | −10,2, 1,4 |
| 5 | Bierpong mit vier Spielern | −9, −1,4 |
| 6 | Buffet | −9, 7 |
| 7 | Chill-Ecke unter der Empore: Sofa mit dem Bärtigen, Tisch mit Bong und Stoff, Stehlampe | 13,6, 8,4 |
| 8 | Stehtisch von Leopold von Schnöselburg | 9, 6 |
| 9 | Eingang (+) mit Streifenvorhang, Pappaufsteller | −12, 12 |
| G | Garderobe (von der Südwand hierher gezogen): Tresen, Jackenständer dahinter | −14, 7,2 bis 10,4 |
| 10 | Klos: drei Pinkelbecken (p), drei Kabinen (k), Waschbecken mit Spiegel (w). Zweite Tür nach Osten bei z = 16,8 | 4, 16 |
| 11 | Feuertonne mitten im Raucherhof, vier Raucher auf Stammstücken darum. Der Kampfplatz liegt rundherum | 23,2, 0,6 |
| 12 | Podest mit Vivi | 9,2, −2 |
| 14 | Kühlraum: Tür zur Halle bei (−15, −9), zum Leergutgang bei (−17, −3) | −19, −7 |
| 15 | Leergutgang: Tür zur Halle bei (−15, 4,6) | −17, 1,5 |
| 16 | Kicker mit vier Spielern (KK), Automat (A) an der Westwand, Merch (M) an der Südwand. Offener Durchgang zur Halle, 6 m breit | −5, 16 |
| 17 | Außentreppe: Fuß bei (16, 2,2), oben Absatz und Stahltür zur Empore bei (15, 10) | 16, 2,2 bis 8,4 |
| 18 | Gasse: Container, Müllsäcke, Sperrmüll zum Umtreten, Pfütze, Paletten, Klappstuhl. Durch das Gittertor im Süden sieht man den Späti, das Dixi und die Schlange auf dem Vorplatz. Offen zum Hof bei z = 12, x = 15,6 bis 18 | 13, 16 |
| s, r | Hallentreppe 1,6 m breit: Fuß bei (0,5, 8), Absatz bei (−6,8, 8). Steigung 30°, 22 Stufen | −6 bis 0,5, 8 |
| 19 | Lichtpult am Geländer, bedient wird von Westen | −12,7, −8,6 |
| 20 | Geländerplatz mit Seilzug zur Bar | −12,6, −4 |
| 21, 22 | Lümmelecke mit Matratzen, Stehtisch mit Paar | −4, 10,8 und 8, 10,4 |
| m, t | Mülleimer an der Tanzfläche, vier Stehtische | −5,6, 2,9 und z = 4,4 |

**Wege**

- **Hauptweg:** Eingang → unter der Empore hindurch, dann öffnet sich die Halle → an Buffet und Stehtischen vorbei → Tanzfläche → Podest → Backstage-Tür. 32 m, nie durch eine Tür. Von jedem Punkt der Halle aus sind Discokugel und Neonschild zu sehen, die Backstage-Tür steht im warmen Lichtkegel.
- **Rundweg West:** Theke Nordende → Kühlraum → Leergutgang → Buffet → Halle.
- **Rundweg Ost:** Klos → Gasse → Raucherhof → Halle.
- **Rundweg oben:** Hallentreppe → Empore → Stahltür → Außentreppe → Raucherhof → Halle.
- **Höhen:** Boden 0, Podest 0,45, Bühne 1,0, Empore 3,7 m. Beide Treppen sind Schrägen mit Stufen, das Wegenetz der Verfolger läuft darüber. Geländer 1,1 m mit Kollision an allen Kanten. Umgefallene und Geworfene fliegen darüber und landen unten ohne Schaden durch den Sturz, Fistus kommt nie hinüber. Raumabfragen (Tanzfläche, Theke, Chill-Ecke, Klos) prüfen die Höhe mit.
- **Wege:** Das Wegenetz steigt höchstens 0,2 m, über Bierkästen führt kein Weg. `Umwege` (`skripte/zonen/umwege.gd`) trägt alles Sichtbare ohne eigenen Körper in allen Zonen als Hindernis ein: Fundessen, Waffen, Pfosten, Zierrat, Marias Auto, Großgeräte und Boxentürme. Die Flächen stehen dort je Zone als Rechtecke und werden nach einem Umbau der Zone nachgezogen.

**Kampfplätze** (frei, zwei Ausgänge, Dinge zum Werfen und Umwerfen)

| Platz | Fläche | Ausgänge | Zum Werfen, Umwerfen, Zerschlagen |
|---|---|---|---|
| Tanzfläche | 12 × 10 m, die Menge weicht | nach allen Seiten, in der Prügelei zu | Boxen, Mülleimer, Stehtische, Flaschen |
| Vor der Backstage-Tür (Albrecht) | 8 × 8 m, x 6,8 bis 14,8, z −11 bis −3. Podest, Kisten und Boxen stehen daneben | Tanzfläche, Halle Süd | Hocker, Bierkasten, Ringlicht, Boxen |
| Raucherhof | 8 × 8 m, x 19 bis 27, z −4 bis 4, um die Feuertonne | Halle, Gasse, Außentreppe | Feuertonne (setzt in Brand), Stehtische, Heizpilz, Bänke, Biertische |

Sonst ist keine Fläche über 5 × 5 m leer. `test_club_leere` misst das im Raster von 0,25 m über alle Räume, es zählt Festes ab 0,3 m Höhe. In der Halle füllt `ClubHalle` den Boden: der kaputte mechanische Bulle auf Fallmatten (x 11,3, z 2,3), Absperrgitter vor der Bühne, eine Kabeltrommel am Bierfass, ein abgetretener roter Teppich mit Kordelständern zur Backstage-Tür. Im Klo steht der Putzwagen neben seiner Pfütze. Räume, in die man vom Standort nicht sehen kann, blendet `ClubAnbauten.blende` aus. Im Hof stehen vier Stehtische, die Feuertonne, ein liegendes Fahrrad und die Biertische. Unter der Empore stehen alle 3 m Stützen, über der Theke Konsolen, an ihnen hängen Plakate, Aschenbecher und Jacken.

**Entdeckungen** (abseits des Hauptwegs, jede mit Eintrag auf der Karte)

| Name | Ort | Was dort ist | Bringt |
|---|---|---|---|
| Lichtpult | Empore, −12,7, −8,6 | drei Hebel: Strobo, alles aus für 5 s, Discokugel im Schleudergang. Die Menge grölt, Udo schimpft per Durchsage | Schandtat „Zerstören", wenn er es umtritt |
| Bier am Seil | Empore, −12,7, −4,45 | Gäste ziehen Bier in einem Eimer von der Bar hoch, wenn Spitzer wegsieht | jede Minute ein Bier, Klauen |
| Der Garderobier | Kühlraum, −21, −9,5 | sitzt seit Donnerstag hier. Bedankt sich mit Schnaps und einem Kleidungsstück aus der Garderobe, klemmt sich danach wieder ein | Schnaps, Kleidung, Schlagzeile |
| Automat | Spielecke, −9,45, 17 | nimmt kein Geld an. Drei Tritte: Er spuckt eine Tüte Pommes, Bier und einen fremden Zahn aus | Essen, Bier, „Zerstören" |
| Merch | Spielecke, −5, 19 | Stapel UDO-Shirts, Strichliste „verkauft: 0" | anziehen, anpinkeln: Udo erfährt es und kündigt per Durchsage Preissenkung an |
| Klappstuhl mit Aussicht | Gasse, 16,8, 18,6 | Schläfer hinter dem Container, auf seinem Bauch eine Pilzpfanne | Pilze, seltenes Essen, Hose ausziehen ohne Zeugen |
| Wohnung auf der Empore | Empore, −4, 10,8 | Matratze, Zahnbürste, Mietvertrag „400 € kalt" | Joint unter dem Kissen, Matratze brennt |

**Sichtachsen**

- Vom Eingang: vorn dunkle Stützen und Garderobe, dahinter der Spielbereich, im Durchblick Discokugel und Neonschild.
- Von der Hallentreppe: Beim Hochgehen dreht sich der Blick über die ganze Menge, oben steht das Geländer mit Rücken von Gästen im Vordergrund.
- Von der Empore West: über Spitzers Kopf auf Bierpong, Tanzfläche und Albrecht.
- Vom Raucherhof: durch die offene Tür Laser und Menge, darüber das beleuchtete Fenster der Empore und die Häuser der Straße.
- Vom Kühlraum: durch den Türspalt die warme Bar.
- Nirgends Weltende: Der Hof ist von 3,2 m hohen Mauern und Häusern umgeben, die Gasse endet an einem Tor mit Kette. E am Tor nennt den Grund.

**Figuren:** 2 Security (Halle und Hoftür), Spitzer, Greta, Vivi, Leopold von Schnöselburg, Albrecht, Bärtiger, Kopfstand-Gast mit 3 Freunden, 4 Bierpong-Spieler, dazu 25 Gäste ohne Namen an Tischen, Bar, Klos, im Hof und auf der Empore, 15 feste im Raucherhof (4 an der Feuertonne, zwei Runden an den Biertischen, eine an der Palettenbar unter dem Zelt, zwei am Grill, einer an der Mauer), 4 am Kicker, der Garderobier und der Schläfer. Zwei prügeln sich dauerhaft an der Südwand (−5, 10), daran haben sich alle gewöhnt. Auf der Tanzfläche wippt die dichte Menge. Keine zwei Security sehen gleich aus, Nachbarn in der Menge auch nicht.

- Udo legt auf und hält alle 60–90 s eine Durchsage. Fliegt etwas auf die Bühne, auch von der Empore, kommentiert er es über die Anlage, höchstens alle 20 s. Im Kampf schweigt er. Landet dort ein Gegner, holt ihn das Spiel nach 5 s herunter, denn Fistus kommt nicht hinauf.
- **Bierpong (L-CLUB-10):** Kommt Fistus unter 3 m, laden ihn die Spieler ein. E: Er trinkt in 5 s alle Becher. Die vier drehen sich zu ihm und schauen mit offenem Mund zu, bis 2 s danach.
- **Wunschliste:** Alle zehn Wünsche bleiben am Erdgeschoss erfüllbar: Garderobe (−14, 9), Mülleimer (−5,6, 2,9), Theke und Fass, Bierpong, Sofa, Leopold, Vivi. Keiner verlangt den Kühlraum oder die Empore.
- **Klospiegel, Rauswurf:** Waschbecken (8,6, 14,5) und Kabinen bleiben. Der Rauswurf endet wie bisher in Kabine 2 bei (5,2, 18,3), von dort geht es durch die Halle oder über die Gasse zurück. Sind alle drei Kabinen belegt, liegt das Opfer der gewünschten danach davor.
- **Eröffnung:** Kamera vom Eingang in die Halle, unverändert, im Vordergrund jetzt die Kante der Empore.
- **Aufwach-Orte:** Discokugel (0, 5,4, −3), von dort sieht man Empore und Menge. Sofa (13,6, 8,4) unter der Empore, die Kamera bleibt unter 3,4 m.

**Ablauf**

| Schritt | Auslöser | Was passiert |
|---|---|---|
| Ankunft | Tür | freies Spiel, nach 10 s der erste Wunsch der Krawatte |
| Kopfnuss | Stufe 2 | KOPFNUSS |
| Krawall | bis Stufe 3 und fünf Arten | Aufgabe und Marke schlagen immer genau eine Schandtat vor, die er hier noch nicht begangen hat und die gerade geht. Ist sie getan, kommt die nächste. Sind es fünf, sagt die Aufgabe, was den Wahnsinn treibt, die Marke steht an der Chill-Ecke |
| Zu brav | Albrecht ansprechen oder schlagen, bevor die große Prügelei gewonnen ist | er lacht, gibt Fistus einen Klaps und wirft ihn 10 m auf die Tanzfläche. Kein Schaden, 6 s später darf er wieder. Die Krawatte hetzt. Das gilt bis 2,5 m Abstand, von weiter weg lacht er nur. Ansprechen heißt E, C, T oder Z. Klaps und Wurf laufen im Spiel, sie sind keine Szene |
| Große Prügelei | Stufe 3, fünf verschiedene Schandtaten im Club, und Fistus steht frei auf der Tanzfläche, also nicht gehalten, am Boden, auf der Empore oder in einer Szene | siehe unten |
| Albrecht | nach dem Sieg ansprechen, schlagen oder den Shake klauen | Kapitel 15, danach steht die Tür offen |

Das Ziel ist in jedem Schritt markiert, auch wenn ein Wütender danebensteht. Was zu ist, nennt bei E den Grund: Backstage-Tür, Eingang, Tor der Gasse und in der Prügelei die Durchgänge.

**Große Prügelei (L-CLUB-06, 12, 14)**

- Beginn: Alle anderen Kämpfe enden, die Musik setzt aus, es folgt der Einmarsch (Kapitel 16). Hat Fistus sich hineingeschmuggelt, kracht das Türsteher-Duo huckepack durch den Eingang. Hat er es schon besiegt, marschiert die Security ein. Die Musik läuft danach mit höherem Tempo weiter.
- 20 Gäste, 20 verschiedene, lösen sich aus der dichten Menge und prügeln sich auf der Tanzfläche paarweise, alle 6–10 s fällt einer um und steht nach 8 s wieder auf. Der Rest der Menge weicht an die Ränder. Dort prügeln vorne neun Paare mit (`pruegelei.menge_paare`), die hinteren jubeln. Die Empore ist voll, von dort fliegt Bier: Es macht nass, aber keinen Schaden. Schläge von Gästen treffen Fistus nur aus Versehen und machen 2 Schaden.
- **Verstopft bis zum Ende:** Klos, Hoftür und Hallentreppe von Schaulustigen, Kühlraum und Leergutgang von innen abgeschlossen („Spitzer hat sich eingeschlossen"). Die Spielecke bleibt offen und gehört zum Kampf: Sie hat keinen anderen Ausgang, Kugeln und Shirts lassen sich werfen. Wer beim Auslöser auf der Empore, im Hof oder in den Klos steht, löst nichts aus, denn der Auslöser liegt auf der Tanzfläche.

| Variante | Gegner | Messer-Szene |
|---|---|---|
| Duo | Jannik und Kai huckepack (Kapitel 15) | sobald die Hälfte ihres Lebens weg ist |
| Security | drei Wellen: 3 Leute, 3 Leute, 4 mit Schlagstöcken, zehn verschiedene Gesichter, solange beim Beginn höchstens vier andere sichtbar herumstehen. Die nächste kommt 2 s, nachdem der Letzte der vorigen umgehauen ist | vor der dritten Welle |

- **Einmal umgehauen heißt erledigt.** Wer wieder aufsteht, geht nach Hause und zählt weiter als besiegt. Die Aufgabe nennt Welle und verbleibende Gegner, die Marke den nächsten.
- **Gewonnen,** wenn alle Gegner erledigt sind. Es wird sofort gespeichert, die vier nächsten Gäste klopfen Fistus auf die Schulter, die Party geht weiter.
- **Verloren:** Zonenanfang. Sie startet, sobald er die Tanzfläche wieder betritt, ohne neue Schandtaten. Lief die Messer-Szene schon, kommt sie nicht noch einmal, das Messer hat er dann von Anfang an.

**Bau und Leistung**

- `ClubRaum.baue(anbauten)`: Zone 2 baut alles. In Zone 4 sind die Türen zu Kühlraum, Leergut, Klos, Spielecke und Hof zu, bis Udo besiegt ist. Zur Schlussparty gehen Klos, Spielecke, Gasse, Hof und die Stahltür der Empore auf, damit hat er 60 s lang alle drei Rundwege bis auf den Hintereingang der Bar. Überall feiern Leute in Grüppchen (`ClubFest`), dazu 30 in einer zweiten dichten Menge. Sie sind Kulisse, und wer aus der Menge im Weg steht, tritt zur Seite. Von der Bühne aus wirkt der Raum voll, weil auch auf der Empore welche stehen.
- Start (−12, 10,4), Ausgang (−12, 11), Bühne, Pult und Menge vorn (Zone 4) behalten ihre Koordinaten. Titelraum und Messer-Szene haben eigene Kulissen und ändern sich nicht.
- Jeder Anbau ist ein eigener Knoten und nur sichtbar, wenn Fistus darin ist oder durch die offene Tür hineinsehen kann. Obergrenzen je Bild wie in Kapitel 3, gemessen an der Hallentreppe, am Eingang, auf der Empore und im Hof.
- **Abgenommen,** wenn ein Lauf alle drei Rundwege geht, jeder Verfolger beide Treppen schafft, Fistus an keiner Stelle vom Geländer fällt, alle Räume und Entdeckungen auf der Karte stehen und in keinem Schritt ein Raum eingesperrt bleibt.

### Zone 3: Backstage (L-BACK-01 bis 03)

x = 0 ist der Eingang aus dem Club, z = 0 die Mitte des Flurs, y = 0 der Boden. In dieser Skizze ist ein Meter zwei Zeichen breit und eine Zeile hoch, die oberste Zeile ist z = −12. Zusammen etwa 800 m², vorher 244 m². Mit `.` ist massiv.

```
###############################################################......................
#               T                             ///////////=====#.........#########....
#   ##############---#####---##############################   #.........#   V   #....
#   #======           #x        #xx     xx#...............#===#.........#       #....
#   #======           #x  6     #xx  7  xx#...............#+++#############---#######
#   #======   xxxx    #x      xx#xx     xx#...............#=========================#
# t #======   xxxx  xx#x        #       xx#...............#//                     //#
#   #======     4   xx####---#######---####...............#//                     //#
#   #======         xx#xx               xx#...............#//                     //#
#   ########---########xx               xx#...............#//                     //#
#   #.#   #.# #.#   #.#                 xx#...............#//                     //#
#   ###   ##   ##   ##                H    ################           L             #
# S        1                                      3       +                         #
#                               2                         #                     xxxx#
#######---#############                 xx####---##########                     xxxx#
..#x                  |                 xx#.#        xxx#.#                     xxBx#
..#x   xxxxxxxxxx     #xxxxxxx          xx#.#      0    #.#                     xxxx#
..#x   xxxxxxxxxx   xx#########---#########.#xxxxx      #.#    xxxxxxx  xxxxxxx     #
..#x                xx#                   ##########---####                     xxxx#
..#x              5 xx#                   |       9       +                     xxxx#
..#                 xx#                   ###########################################
..#xxxxxxxxxxxxxx   xx#xx               xx#..........................................
..#####################xx       8       xx#..........................................
......................#xx               xx#..........................................
......................#xx                 #..........................................
......................#                   #..........................................
......................#xpxx     k     xxxx#..........................................
......................#####################..........................................
```

`+` Lagertüren, zu bis zu Holgers zweiter Flucht. `-` und `|` andere Türen. `/` Treppe, `=` erhöht, `x` feste Einrichtung.

| Nr. | Ort | x, z | Raum (x / z) | Höhe |
|---|---|---|---|---|
| S | Start, daneben ein Kasten Bier bei 1,6 / 1,1 | 1, 0 | – | – |
| 1 | Flur West mit zwei Nischen (3–5 und 8–10, je 1,5 m tief) | 5,5, 0 | 0–11 / −1,5–1,5 | 3,2 |
| 2 | Kreuzung, H ist Holger am Stehpult (19 / −0,5) | 16, 0 | 11–21 / −5–5 | 5,2 |
| 3 | Flur Ost, am Ende die Lagertür | 25, 0 | 21–29 / −1,5–1,5 | 3,2 |
| 4 | VIP-Raum, Tür bei 6,5 / −3 | 6,5, −6,5 | 2–11 / −10 bis −3 | 3,5 |
| 5 | Catering-Küche | 6, 5,5 | 1–11 / 1,5–9,5 | 3,2 |
| 6 | Raucherkammer | 13,5, −7,5 | 11–16 / −10 bis −5 | 3,0 |
| 7 | Instrumentenkammer | 18,5, −7,5 | 16–21 / −10 bis −5 | 3,0 |
| 8 | Udos Garderobe, k ist das Porträt, p der Plattenkoffer | 16, 10 | 11–21 / 5–15 | 3,8 |
| 9 | Kostümgang | 25, 7 | 21–29 / 6–8 | 2,8 |
| 0 | Künstlerklo | 25, 4 | 22–28 / 1,5–6 | 2,8 |
| L | Lager, B ist der Aufgang zur Bühne | 35, −1 | 29–42 / −8–8 | 6,0 |
| V | Laderampe hinter der Hintertür, nur für Roadies | 38, −9,5 | 36–40 / −11 bis −8 | 3,5 |
| t, T | Technikgang, erst nach Norden, dann nach Osten | 1, −6 / 8, −11 | 0–2 / −10 bis −1,5 und 0–31 / −12 bis −10 | 3,0, ab x = 22 5,4 |

**Wege**

- **Hauptweg:** Flur West, Kreuzung, Flur Ost, Lager, Bühne, immer geradeaus nach Osten. Der Abstecher in die Garderobe gehört durch Holgers Flucht dazu.
- **Rundwege:** Flur – Küche – Kreuzung. Flur – VIP-Raum – Technikgang – Flur. Kreuzung – Garderobe – Kostümgang – Klo – Flur Ost – Kreuzung. Im Lager über den Laufsteg, er hat an beiden Enden eine Treppe.
- **Abkürzung:** Der Technikgang beginnt gleich am Eingang, führt hinter allen Räumen entlang und über eine Treppe (x 23 bis 28) auf den Laufsteg. Seine Tür zum Lager geht mit den anderen beiden auf. Nach einer Niederlage oder einem Filmriss ist man so in 12 s wieder bei Holger, ohne durch den Flur zu müssen.
- **Leitlinien am Boden,** von Hand aufgemalt, verwischt und mehrfach verbessert: rot zur Bühne, gelb zum Essen, blau durch den Technikgang, rosa zu Udo. An der Kreuzung laufen alle durcheinander, eine fünfte in Grün läuft im Kreis und endet an einer Wand mit „ENTSCHULDIGUNG".
- **Wahrzeichen:** Udos Kopf aus Pappmaché, 2,5 m hoch, mit leuchtender Sonnenbrille. Er hängt an einem Kettenzug über der Kreuzung (16 / 0, Unterkante 2,6 m) und ist vom Eingang, aus beiden Fluren und durch die offene Lagertür zu sehen.

**Höhen:** Boden 0. Laufsteg an der Nordwand des Lagers und Kabelboden davor 2,8 m, darunter bleiben 2,6 m frei. Podest mit Tills Sofa 0,6 m, drei Stufen auf ganzer Breite bis x = 6,4. Laufsteg und Lagertreppen sind 1,6 m breit (Treppen bei x 29–30,65 und 40,35–42), darunter stehen Regale. Alle Treppen mit Geländer und Kollision, Steigung höchstens 32°. Roadies und Holger laufen auf dem Navigationsnetz mit hinauf, oben ist man also nicht sicher.

**Kampfplätze** (Mitte frei, Einrichtung nur am Rand)

| Ort | frei | Ausgänge | zum Werfen, Umwerfen, Zerschlagen |
|---|---|---|---|
| Kreuzung | 8 × 8 m | beide Flure, Küche, Garderobe, Raucher- und Instrumentenkammer | vier Kabeltrommeln, Boxenstapel, Case-Stapel, Holgers Stehpult, Flaschen. Winde an der Nordwand: Ein Tritt, und der Kopf kracht herunter (45 Schaden im Umkreis von 1,5 m, einmal) |
| Garderobe | 8 × 8 m | Flurtür, Schranktür zum Kostümgang | Kleiderstange, Kartons, Plattenkoffer. Die Discokugel fällt, wenn etwas sie trifft. Das Porträt bekommt von einem Tritt ein Loch |
| Lager | 8,6 × 9 m | Haupttür, Kostümgang, zwei Treppen zum Laufsteg | Regale, Bierkästen, Kistenberg, Boxen. Oben am Laufsteg zwei lose Scheinwerfer (33,5 und 37,5): Ein Tritt wirft sie nach unten, je 45 Schaden |

**Räume**

| Raum | Zweck | Licht | Bodenklang | Geschichte |
|---|---|---|---|---|
| Flur West | Ankommen, Slalom um zwei Case-Stapel | kaltgrüne Röhren als Inseln bei x = 1,5, 5,5 und 9,5, die mittlere flackert | Beton | Zettel über Zettel: „WER WAR DAS?", darunter elf verschiedene Handschriften mit „UDO" |
| Nischen | Automat (4 Radler, zwei Tritte), Spinde mit Telefon | Automat blau, Spinde dunkel | Beton | Im Automaten hängt seit 2009 ein Schokoriegel fest. Am Spind hängt eine Vermisstenanzeige für ihn |
| Kreuzung | erster Kampf, Knoten aller Wege | ein warmer Kegel in der Mitte, Ränder dunkel, der Kopf leuchtet von selbst | Holz, hohl | Der Kopf war für die Bühne bestellt, passt aber durch keine Tür |
| Küche | Bier und Essen, Umweg | warmes Gelb über der Kochinsel, rote Wärmelampen am Buffet | Fliesen, nass vor der Spüle | Der Koch ist vor drei Tagen gegangen. Der Topf kocht noch. Durchreiche mit Blick in die Garderobe |
| VIP-Raum | Till und der meiste Stoff im Spiel, freiwillig | Rosa und Violett, Lichterkette | Teppich | Flipchart mit Umsatzkurve, die am Ende den Rahmen verlässt. An der Wand die Fotos seiner drei Kunden, alle drei sind er |
| Raucherkammer | friedliche Roadies, Platz der Raucherpause | Glut, eine Funzel, Rauch, Lüfter vor kaltem Mondlicht | Kies aus Kippen | Über dem Rauchmelder steckt eine Socke, daneben „DANKE TILL" |
| Instrumentenkammer | Kontrabasskiste der Niederlage | ein schmaler Streifen aus der Tür, sonst fast dunkel | Holz | Acht Kontrabässe, im ganzen Programm kein einziger |
| Garderobe | zweiter Kampf, beide Aufwach-Orte | Birnen am Schminkspiegel, Discokugel | Teppich | Udo hinter Udo neben Udo |
| Kostümgang | Holgers Fluchtweg | eine rote Notleuchte | Teppich | Bühnenjacken nach Jahren sortiert, sie werden immer weiter |
| Künstlerklo | Harndrang, Verbindung | kalt, über dem Thron ein Strahler | Fliesen | Goldener Sitz hinter einer Absperrkordel, daneben ein Eimer für alle anderen |
| Flur Ost | letzter Anlauf | Rot, unter der Lagertür dringt Licht durch | Beton | Kritzeleien zählen die Meter bis zur Bühne herunter und verrechnen sich |
| Lager | letzter Kampf gegen Holger | oben Neonröhren, Lichtkegel in der Mitte, Violett von der Bühne | Beton, auf dem Laufsteg Gitterrost | Im Kistenberg liegen 47 Kisten „ZUGABE", alle unbenutzt |
| Technikgang | Abkürzung | blaue Punktlichter, durch die Spalten fällt das Licht der Räume | Gitterrost | Strichliste „TAGE OHNE UDO: 0", dazu die Wetten der Roadies auf Holgers Blutdruck |

**Tiefe und Durchblick:** Vom Start durch den Slalom auf den hängenden Kopf und Holger. Aus der Küche durch die Durchreiche (11 / 7,5) in die Garderobe. Aus dem Technikgang durch ein Lüftungsgitter (18,5 / −10) in die Instrumentenkammer und von oben durch die Regale ins Lager. Aus der Lagertür quer durch den Raum auf den Aufgang mit dem Schild BÜHNE, dahinter Nebel und die Schatten der Menge. Kein Raum hat Fenster nach draußen, an der Laderampe steht ein beladener Laster im Tor. Weltende gibt es also keins.

**Entdeckungen** (`bau.entdeckung`, jede mit Text, auf der Karte)

| Kennung | Ort | Was |
|---|---|---|
| `torte` | Küche, Buffet 7,5 / 2 | Torte in Form von Udo, „NUR FÜR UDO". Essen gibt 15 Leben, anpinkeln oder hineinschlagen zählt als Schandtat (150 Punkte) |
| `thron` | Klo 27, 2,5 | Benutzen löst den Harndrang und zählt als Schandtat (100 Punkte), eine kurze Fanfare ertönt |
| `kontrabass` | Instrumentenkammer 16,6 / −8,5 | E zupft einen Ton. Beim vierten geht die Kiste auf: 2 Schnaps und der Zettel „BESETZT" |
| `socke` | Raucherkammer 14, −9 | Socke abziehen: Es piept, die Raucher gehen fluchend hinaus. Darin steckten 2 Joints |
| `kabelboden` | 30, −9, Höhe 2,8 | Nest eines Roadies aus Vorhangstoff: Kissen mit Holgers Gesicht, 2 Bier, 1 Tütchen |
| `ausguck` | Laufsteg 41, −7,2 | Klappstuhl und Fernglas mit Blick auf Udo, der auf der Bühne seine Einsätze übt |
| `kunde_vier` | VIP-Raum, hinter dem Podest 2,6 / −3,6 | Karton mit 400 linken Socken. Anpinkeln macht 60 Punkte, Till merkt nichts |

**Schminkspiegel** (Garderobe 11,2 / 10,5): antwortet wie der Klospiegel, solange kein Kampf läuft.
**Till** sitzt auf dem Podest bei 3,2 / −6,5, der Tisch mit dem Stoff steht bei 7,7 / −6,7, man geht also vor seiner Nase vorbei.
**Pärchen:** Plätze Nische Spinde 9 / −2,2, VIP-Raum 9,6 / −8,5, Kreuzung 13 / 3,4, Küche 9 / 7, Garderobe 20 / 12,8, Kostümgang 23,5 / 6,5, Lager 33,8 / −5,9, Raucherkammer 15,1 / −8,9, Instrumentenkammer 19 / −9,2, Künstlerklo 22,9 / 5,3 (in der Dusche), Flur Ost 22,35 / −1 (hinter einem Case-Stapel), Technikgang 0,8 / −11,3. Überall bleibt mindestens 1 m frei. In Kreuzung und Lager steht es am Rand der Kampffläche und taugt als Deckung: Kabeltrommeln prallen an ihm ab. Es steht in dem Raum, auf dessen Tür Fistus zugeht, und wird nur umgestellt, wenn er weder den alten noch den neuen Platz sieht.
**Aufwach-Orte:** im Plattenkoffer (12 / 14,4) und im Porträt (16 / 14,8, Kopf auf 1,7 m). Im Porträt bleibt danach ein Loch.
**Niederlage:** Kontrabasskiste vor der Instrumentenkammer (18,5 / −6,2).
**Bier:** Eingang 4, Automat 4 Radler, Küche 3, Lager zwei Kästen.

**Figuren:** 9 Roadies am Anfang, alle verschieden: 2 an der Kreuzung, 2 in der Garderobe, 3 im Lager, 1 am Buffet, 1 in der Raucherkammer. Die beiden letzten greifen erst an, wenn man sie reizt. Dazu kommen höchstens 2 in der Garderobe und dreimal 2 durch Holgers Zettel, aber nie mehr als 14 gleichzeitig, denn es gibt vierzehn Gesichter. Außerdem sieben Leute mit Bändchen auf festen Plätzen: je zwei in Raucherkammer, VIP-Bereich und Küche, einer vor dem Klo.

| Schritt | Auslöser | Was passiert |
|---|---|---|
| Ankunft | Tür | Packen und Werfen werden freigeschaltet |
| Flur | Fistus sieht Holger unter 9 m, also am Rand der Kreuzung | „WO IST DEIN BÄNDCHEN?", die beiden Roadies greifen an. Liegen sie, oder kommt Fistus Holger auf 4 m nahe, rennt der in die Garderobe: 16 / 3,6, 16 / 6,4, 13 / 12,5. Die Krawatte sagt, was zu tun ist |
| Garderobe | Holger und Fistus sind beide im Raum | Holger bekommt seine Lebensleiste. Beide Roadies greifen an, nach 6 s kommen zwei weitere durch die Flurtür. Liegen alle vier, oder hat Holger 40 Leben verloren, duckt er sich unter Fistus' Armen durch und flieht durch den Kleiderschrank: 19,5 / 7, 28 / 7, 30,2 / 7, 30,2 / 3, 38 / −3 |
| Lager | Holger kommt an | Alle drei Lagertüren gehen auf. Drei Roadies, dazu höchstens drei Rufe durch die Hintertür (38 / −8). Danach kommt keiner mehr, und Holger ist außer Puste |
| Treppe | Holger K. o. | Bühneneingang (41,8 / 2,5): Portal mit Vorhang, Lauflicht, Pfeilen und Teppich. E auf der ganzen Öffnung oder einfach hineinlaufen, dann teilt sich der Vorhang, und Fistus geht 1,9 s lang ins Licht (`buehneneingang.gd`). Zone 4 |

- Feine Kulissen (PlatzFein, ClubFein, BuehneFein, RaumFein, BackstageFein, BackstageMehr) werden vorab gebacken und kachelweise mit eigener Sichtweite hingestellt, ohne Kollision und Schatten. Fehlt eine Datei oder ist sie älter als ihre Quellen, baut das Spiel die Netze beim Laden selbst.
- Der Durchblick hinter dem Vorhang wird ab 7 m geladen (frei: 13 m) und 2,5 m weiter weg wieder entfernt.
- Der Vorhang führt die Lage seiner Falten in einer eigenen Liste, weil MultiMesh ohne Grafik keine Lagen zurückgibt.
- Hinter dem Vorhang liegen rund 2 m begehbarer Platz. Vor der Freigabe enden sie an Gitter, Kordel und dem Schild „WEITER NUR MIT AUFTRITT", von dort sind Bühne, Saal und Udo zu sehen. Danach steht das Gitter offen, das Portal leuchtet und die Pfeile laufen.
- Über dem Eingang zum VIP-Raum hängt ein Vordach, „WER FRAGT, IST KEINER" steht vorn einzeilig und an den Seiten zweizeilig, ganz lesbar aus 1, 3 und 6 m.

- **Nie festhängen:** Kein Schritt hängt an einer Uhr. Jede Tür geht mit E auf und bleibt offen. Lagertüren und Aufgang nennen vorher bei E ihren Grund. Die goldene Marke zeigt in jedem Schritt auf Holger, seine Tür oder den Aufgang. Stehen Besiegte wieder auf, zählen sie als erledigt.
- **Holgers Ecken im Lager:** 31,8 / −4,8, 38,8 / −4,8, 38,6 / 3,2 und 31,8 / 3,2, alle auf dem Boden der Kampffläche.
- **Besiegte** torkeln vorn hinaus (0,4 / 0), nach der zweiten Flucht zur Laderampe.
- **Zwischenspeicher:** sobald Holger in der Garderobe ist (Start 14,8 / 3,2, Kasten 14,95 / 4,4) und beim Betreten des Lagers (Start 27,5 / 0, Kasten 26,5 / −1,1). Holger behält das Leben, das er beim ersten Mal hatte.
- **Filmriss vor der ersten Flucht:** Die Flurtür der Garderobe steht danach offen, die zwei Roadies darin bleiben friedlich. Der Schritt „Flur" läuft unverändert, sobald Fistus Holger sieht.
- Auf der Flucht rennt Holger 6 m/s und ist unverwundbar. Sein Leben bleibt, wie es ist. **Vor der zweiten Flucht geht er nie K. o.:** Sein Leben sinkt bis dahin nicht unter 40, und packen lässt er sich erst im Lager. Ein Treffer im Flur löst sofort die erste Flucht aus, einer in der Garderobe die zweite, wenn er auf 40 Leben steht.
- **Leistung:** Obergrenzen je Bild wie in Kapitel 3. Gezeichnet werden nur Räume und darin die 4-m-Felder, die man durch offene Türen und Durchblicke im Blickfeld sehen kann, mit 10 Grad Rand je Seite (`BackstageSicht`). Höchstens zwei Lichter werfen zugleich Schatten, in der Garderobe eines, sie blenden in 0,4 s über. Gemessen auf Stufe hoch: bei geschlossenen Türen höchstens 277.561 Primitive, mit allen Türen offen höchstens 320.401 Primitive und 296 Zeichenaufrufe.

**Udo-Double (L-BACK-03).** `Tarnung` hängt in jeder Zone und ist der einzige Ort, der entscheidet, ob Fistus als Udo gilt: Perücke, Sonnenbrille und UDO-Shirt stehen in `kleidung`, und `merker.tarnung` ist „an". Alle Abfragen in Zone 3, Roadie und Holger laufen über `Tarnung.gilt()`, ohne Verkleidung gilt der normale Ablauf. `BackstageDouble` stellt Zettel (Flur Südwand, 2,75/1,34), Brille (Pappstrand, 0,34/−8,05), Perücke (Kabelboden, 29,62/−9,42), Shirt (Durchreiche, 11,17/7,5), Rasierspiegel (Küche, 10,80/4,65) und Wandmikrofon (Kreuzung, 20,84/−2,57) auf. Ein Teil, das Fistus nicht trägt, hängt an seinem Platz. Die Benutzen-Taste an einem Roadie und am Mikrofon öffnet die `Dreierwahl` mit den Antworttasten, das Spiel läuft dabei weiter. Pause und Stullenholen nehmen den Roadie aus dem Dienst, bis die Tarnung auffliegt. Ein Duell nimmt beide dauerhaft heraus und verursacht keinen Schaden. Die Durchsage läuft über den Bus „Mikrofon", der Club antwortet durch die Wand, Udo nach 3 s. Holger flieht vor Udo auf denselben Wegen wie sonst, die Schritte der Zone bleiben gleich. Fliegt Fistus auf, ruft Holger sofort und danach alle 8 s, die Obergrenzen von drei Rufen und fünf Roadies bleiben, wer darüber ist, wartet wachsam. Nach dem ersten Treffer kennt Holger ihn und verrät ihn nach 3 s im Blick. Alle Zahlen stehen in `werte/zonen.cfg` `[tarnung]`. Der Zustand liegt in `merker`, ältere Spielstände laden unverändert.

### Zone 4: Bühne (L-BUEHNE-01 bis 04)

Stand 0.2.9, ersetzt die blanke Bühne von 16 × 8 m. Vorderkante, Menge und Halle bleiben, wo sie sind. Zum großen Auftritt ist der goldene Vorhang 12 m nach hinten gewandert und das DJ-Pult mit, dazwischen liegt das Spielfeld. Dazu kommen zwei Seitenbühnen, die Lichtbrücke darüber und die Unterbühne darunter. Alles steht nur in Zone 4 und beginnt hinter z = −12, Zone 2 zeigt weiter die Bühne aus `ClubRaum`. Fläche: vorher 128, jetzt etwa 560 m². In der Skizze fehlen die 8 m Spielfeld, die Zeilen −24 bis −22 liegen in Wirklichkeit bei −32 bis −30.

Ein Zeichen sind etwa 1 m in x und 1 m in z, Norden oben, unten steht das Publikum.

```
 x  -13   -8              0              8    13
 -24       ┌──────────V V V V V──────────┐
 -23       │  S S      P P P P       A   │         V Vorhang, Neonschild   P Pult
 -22 ┌─────┤  S S      P P P P           ├─────┐   S Schlagzeug            A Pappaufsteller
 -21 │h   w│                             │  m h│   h Fuß der Brückentreppe m „Aus Mitleid"
 -20 │H         · · · · · · · ·               H│   · Kampfplatz 8 × 8 m
 -19 │H         · · · · · · · ·            s  H│   H Treppe zur Brücke, steigt nach Süden   s Start
 -18 │H u  │    · · · · · · · ·          │  u H│   u Abgang zur Unterbühne
 -17 │H u  │Y   · · · · · · · ·       N B│  u H│   Y Pyrotechnik           N Nebelmaschine, B Bier
 -16 │H u  │    · · · · · · · ·          │  u H│
 -15 │H u  │T   · · · · · · · ·         T│  u H│   T Lautsprecherturm
 -14 │= u  │T   · · · · · · · ·         T│  u =│   = Lichtbrücke, 3,8 m über der Bühne
 -13 │= = = = = = = = = = = = = = = = = = = = =│
 -12 └─────┴─────────────────────────────┴─────┘   darunter die Vorderkante, davor die Menge
```

**Räume**

| Raum | x | z | Boden, Höhe | Zweck | Licht | Schritte | Kleine Geschichte |
|---|---|---|---|---|---|---|---|
| Hauptbühne | −8 bis 8 | −32 bis −12 | 1,0 / 7 | Kampf, Trip | warmer Strahler, Pink und Türkis von den Seiten | Leuchtboden | Mit Klebeband markiert: „Udo hier", „Udo auch hier", „Rest egal" |
| Seitenbühne Ost | 8 bis 13 | −22 bis −12 | 1,0 / 7 | Ankunft, Bier, Atempause | Blau, wie hinter jeder Bühne | Holz | Am Inspizientenpult hängt Holgers Ablaufplan, jeder Punkt heißt Udo |
| Seitenbühne West | −13 bis −8 | −22 bis −12 | 1,0 / 7 | Umziehen, zweiter Rückweg | Rotlicht, ein Spiegel mit Birnen | Teppich | Zwölf gleiche Perücken auf zwölf Köpfen, eine fehlt |
| Lichtbrücke | −13 bis 13 | −13,6 bis −12,35 | 4,8 / 3 | Überblick über Menge und Bühne | Rückseiten der Scheinwerfer, Gegenlicht aus dem Saal | Gitterrost | Der Beleuchter hat Stulle und Thermoskanne stehen lassen, die Stulle hat eine Bissspur |
| Unterbühne | −7 bis 7 | −22 bis −15 | −1,6 / 2,2 | Abkürzung, Deckung | eine Glühbirne, Lichtstreifen durch die Bretter | Beton | Hier wohnt der Applaus: ein Tonband „JUBEL, LAUT", daneben „JUBEL, SEHR LAUT" |

**Wichtige Orte**

| Ding | x, z |
|---|---|
| Start, Blick nach Westen durch das Portal; Kasten „Aus Mitleid" | 8,8 / −19,2; 9,2 / −21,5 |
| Bierkasten, auf der Hauptbühne, damit er auch im Trip da ist | 7,35 / −17,3 |
| Portale von den Seitenbühnen, je 3 m breit und 3 m hoch (Kampfausgänge) | ±8, −21 bis −18 |
| DJ-Pult, 3 m breit, mit Udos Drogen | 0, −30 |
| Schlagzeug mit Trommler (Roadie, unbeteiligt, unverwundbar, spielt immer weiter) | −5,2, −30 |
| Lautsprechertürme, 4 m hoch | ±6,8, −14,8 |
| Pyrotechnik, Nebelmaschine | −5,6, −16,8 und 5,6, −16,8 |
| Pappaufsteller von Udo, Udos Handtuch über dem Ständer daneben | 5,2, −30,8 |
| Vorhang, davor das Neonschild auf einer festen Platte: Unterkante 2,2 m über dem Bühnenboden, Buchstaben 0,8 m hoch, 7 m breit | z = −32 |
| Treppen zur Brücke, 34° steil, 1,35 m breit | ±12,2, von −20 (unten) bis −14,4 |
| Treppen zur Unterbühne, 34° steil, 1,3 m breit | ±10,65, von −14 (oben) bis −17,8, unten weiter nach innen |

- **Wege:** Rundweg 1 über die Brücke, Rundweg 2 unter der Bühne durch, beide verbinden Ost und West. **Wahrzeichen:** das Neonschild, man sieht es von der Bühne, der Brücke und durch beide Portale.
- **Spielfeld (`spielfeld.gd`):** Im Endkampf ist die Bühne 16 × 20 m groß, vom Saal der Zone 2 aus sieht man 16 × 12 m. Zwischen Kampfplatz und Pult stehen Eiswanne, zwei Lichtwürfel, Kistenburgen und eine Traverse als Deckung, dazu Udos Vorrat. Darauf und am Boden liegen 29 Biere, Essensreste und Drogen, jedes wächst nach 20 s nach. Im Trip bleibt alles stehen.
- **Kampfplatz:** −4 bis 4 / −20,4 bis −12,4, ohne ein einziges Hindernis. Ausgänge sind die beiden Portale. Zum Umwerfen stehen Türme, Pyrotechnik, Nebelmaschine, Pult und Aufsteller am Rand. Zum Werfen liegen leere Flaschen hinter beiden Portalen.
- **Nicht herunterfallen (L-BUEHNE-01):** Wer die Vorderkante berührt, wird von Händen 2 m zurückgeschubst, auch Udo. Brücke, Treppen und Abgänge haben Geländer von 1,1 m, die Sperre darüber reicht bis zur Decke. Unter keiner Kante ist eine Lücke. Wer trotzdem tiefer als −10 m gerät, steht sofort wieder am Start (gilt in jeder Zone).
- **Wenn Fistus die Bühne verlässt:** Udo bleibt auf der Hauptbühne, sein Leben ändert sich nicht, er nimmt auch nichts vom Pult. Bis 2,5 m hinter einem Portal (gleiche Höhe) kämpft er normal weiter, geht selbst aber höchstens bis x = ±7,5. Reicht der Ständer nicht, wirft er. Weiter weg wirft er Platten, solange er Fistus sieht, sonst posiert er fürs Publikum. Vor Platten, die von außerhalb der Hauptbühne zurückkommen, duckt er sich weg. Ist Fistus unten, stampft er, und Staub rieselt. Die goldene Marke zeigt weiter auf ihn, von unten und oben erst auf die nächste Treppe. Von der Brücke geworfene Dinge treffen ihn normal. Feste Möbel haben Körper (`BuehnenPlan.MOEBEL`). Man kann also trödeln, aber nie gewinnen, ohne zu kämpfen, und nie festhängen.
- **Trip:** Beginnt er, steht Fistus auf der Hauptbühne, egal wo er vorher war. Alles außerhalb von −8 bis 8 / −32 bis −12 fliegt davon, der Rand schubst an allen vier Seiten. Danach ist alles wieder da.
- Der Boden ist um 1 m gegenüber der Tanzfläche erhöht, die Menge reicht bis an die Kante.
- Beim Betreten der Hauptbühne ruft Udo die Menge auf zu buhen, nach 3 s beginnt der Kampf. Steht Fistus nach 20 s immer noch an der Seite, beginnt er trotzdem.

**Entdeckungen** (`bau.entdeckung`, jede mit Text, auf der Karte)

| Kennung | Ort | Was |
|---|---|---|
| `jubelband` | Unterbühne −3 / −20,8 | E startet das Tonband: Jubel aus allen Boxen. Udo hält ihn für echt, verbeugt sich und ist einmal je Kampf 8 s offen, genug für den Weg nach oben |
| `konfetti` | Lichtbrücke 0 / −12,75 | Konfettikanone „NUR FÜR UDOS ZUGABE". E schießt sie in die Menge, 100 Punkte Schandtat |
| `peruecken` | Seitenbühne West −12,1 / −21,5 | Zwölf Perücken. Zerschlagen oder anpinkeln, 60 Punkte Schandtat |
| `stulle` | Lichtbrücke West −12,6 / −12,5 | Stulle des Beleuchters, 10 Leben, daneben 2 Bier |

**Bau und Leistung:** `buehnen_plan.gd` (Böden, Wände, Sperren), `buehnen_kulisse.gd` (Aussehen, Licht) und `buehnen_funde.gd` (Entdeckungen). `ClubRaum.baue(false)` stellt nur noch Halle und Empore, eigene Rückwand und Pult der Bühne lässt es in Zone 4 weg. Jeder Raum ist ein eigener Knoten. Die Unterbühne ist unsichtbar, solange man nicht an einem Abgang steht. Obergrenzen je Bild wie in Kapitel 3, gemessen an Start, Bühnenmitte mit Blick in die Menge, Brücke, Unterbühne und im Trip.

**Abgenommen,** wenn nach 100 Versuchen an jeder Kante niemand gefallen ist, ein Lauf beide Rundwege geht, Trödeln (10 min an jedem Ort), Verlieren und Trip von Brücke und Unterbühne aus in keinem Schritt hängen und der Kampfplatz im Raster von 0,25 m frei ist.

### Der Ruf eilt voraus (L-HUMOR-08)

`Ruf` (skripte/punkte/ruf.gd) zählt je Zone die Schandtaten Dixi (nur das besetzte), Türsteher besiegt, Schlange aufgehetzt, Türprüfung bestanden, Pinkeln (ab 3), Bierpong, Buffet, Feuer und Thron. Beim Betreten der nächsten Zone gelten die höchstens drei mit dem höchsten Rang: Gewicht + min(Anzahl / Schwelle − 1, 3), ohne Zufall. Die Tabelle `Ruf.TATEN` nennt je Tat Zonen, Gewicht, Bild und Stimmen, Zahlen stehen in `werte/zonen.cfg` unter `[ruf]`. Gezählt wird in `merker["ruf"]`, erledigte Rächer stehen in `dauerhaft["ruf_erledigt"]`. Fehlen die Einträge, gilt nichts als geschehen.

Je Gerücht hängt ein Plakat von 0,62 × 0,86 m an einer festen Wandstelle der Zone (`ruf_stellen`), bei Dixi, Schlange, Bierpong und Buffet mit dem Foto der Tat aus dem Fotografen, ohne Foto und bei den übrigen Taten mit einer Zeichnung aus dem Code (`Aushang`). Ist das Foto noch nicht geschrieben, folgt nach 1 s ein zweiter Versuch. Für den Thron stehen statt des Plakats zwei Pappschilder in der Menge vor der Bühne. Gäste mit passender Sprecherstimme sagen ihren Satz einmal, sobald Fistus auf 3,5 m heran ist, mit mindestens 12 s Abstand. Udo ersetzt je Gerücht eine Durchsage, auf der Bühne ergänzt er seine Ansage.

Folgen: Rächer (Dixi, Bierpong), Bier oder Schnaps (Türsteher, Schlange, Thomas, Thron), drei Gäste mit blauem Auge an der Theke (Schlange), Eimer, den Ralle ab 4 m Abstand vor die Theke schiebt (Pinkeln), Teller (Buffet), Feuerlöscher (Feuer). Ein Rächer hat 70 Leben und Schlag 5, kommt frühestens 25 s nach Betreten, 60 s nach einem Zwischenkampf (`kampf.cfg`, `gegner.buehne_abstand`) und nur mit mindestens 50 Leben bei Fistus. Er hört auf bei 20 Leben, nach 45 s oder wenn Fistus 15 s weiter als 12 m weg ist. Die Sperre in `Kampfleitung` lässt immer nur einen Auftritt zu; Boss, Prügelei und Szene räumen sie sofort.

Im freien Spiel gelten alle erreichten Gerüchte, der Club ist dort Zone 4. Rächer zählen zu den zufälligen Einzelkämpfen. Der Bon nennt die Zahl der Gerüchte.

## 15. Bosse

### Gemeinsame Regeln (L-ZONE-05, L-BOSS-01, L-SUBST-05)

- Oben in der Mitte steht die Lebensleiste mit Namen, Phasen sind durch Kerben getrennt.
- **Phasenwechsel:** 1 s unverwundbar, Spruch, dann neues Muster. Überschüssiger Schaden verfällt.
- Betäubungen wirken bei Bossen nur 0,4 s und höchstens alle 5 s, Bier im Gesicht zählt dazu. Dem Stammtischphilosophen hören sie nur 2 s zu. Pfützen lassen sie 0,8 s taumeln. Packen geht nicht. Amoklauf und zersplitterte Flasche machen halben Schaden, das Messer ×0,8. Rückstoß und Wegfliegen sind auf 0,5 m begrenzt, sonst hielte man sie mit Tritten fern. Treffer ×2 nach einem Trick ersetzen die ×1,5 für offene Gegner.
- Ohne Pegel und im Entzug macht Fistus etwa ein Viertel des Schadens eines Kampfs bei 80 %. Eine Sperre gibt es nicht.
- Verliert Fistus, startet die Zone neu. Bei einem Blackout warten sie und erholen sich um 20 % (Kapitel 9).

| Boss | Leben | Tempo | Härtester Treffer |
|---|---|---|---|
| Jannik und Kai | 500 gemeinsam | 1,7 und 5,0 m/s | 30,8 |
| Huckepack | 600 | 3,0 m/s | 27,5 |
| Albrecht | 1.080, Phasen bei 720 und 360 | 2,6 m/s, mit Shake 3,9 | 18 |
| Udo | Phase 1: 900, Phase 2: 1.100, Phase 3: seine Leiste läuft ab 50 % leer | 3,2 m/s | 10,8, im Trip 7,2, Pyrotechnik 25 |

### Jannik und Kai (L-DRAUSSEN-05, 08, 16)

| Aktion | Ansage | Wirkung |
|---|---|---|
| Jannik: Schwinger | 1,2 s, holt weit aus und brummt | 2,2 m Reichweite, 100° breit, 30,8 Schaden, Fistus fliegt 3 m. Danach 2,5–3,5 s Pause |
| Kai: Tritt | 0,45 s | 1,6 m Reichweite, 5,5 Schaden gegen das Schienbein, alle 1,2 s, dazwischen umkreist er Fistus und lästert. Er entfernt sich nie weiter als 5 m von Jannik |
| Kai: Klammern | sobald Jannik ausholt | ist er höchstens 3 m entfernt, springt er Fistus ans Bein. Fistus kommt nur noch ×0,3 voran |

- **Der Trick:** Weicht Fistus in den letzten 0,45 s des Ausholens aus, reißt er sich los, und Jannik trifft Kai. Zu frühes Ausweichen rutscht am festgehaltenen Bein ab. Je Ausholen zählt nur der erste Versuch, Dauerdrücken hilft also nicht. In dieser Zeit leuchtet Janniks Faust kurz auf.
- **Kai am Bein:** Jannik geht beim Ausholen mit, Weggehen rettet Fistus also nicht. Mit dem Schwinger lässt Kai immer los, auch wenn der danebengeht. Rechtzeitiges Ausweichen trifft Kai in jedem Fall, auch wenn Fistus schon außer Reichweite wäre. Schläge gegen ihn machen Schaden, lösen ihn aber nicht.
- **Getroffen:** 50 Leben weg, beide streiten 4 s („Ups." „Ups?! Das war mein Auge!"), schubsen sich und sind offen. Treffer zählen in dieser Zeit ×2.
- **Ab der Hälfte:** Ausholen nur noch 0,9 s, Jannik geht 2,2 m/s.
- Mit Beginn des Kampfs ist die Tür zu, Provokationen der Schlange zählen nicht mehr.
- Bei 0 kippen beide gemeinsam um. Die Tür ist frei, E öffnet sie.

### Huckepack (L-DRAUSSEN-06, L-CLUB-06)

| Aktion | Ansage | Wirkung |
|---|---|---|
| Doppelschlag | 0,5 s | 2,2 m Reichweite, zweimal 13,2 Schaden im Abstand von 0,5 s |
| Kai wirft von oben | 0,5 s | Becher, 4,4 Schaden, alle 4 s |
| Sturmlauf, alle 8–12 s | 0,9 s, Kai brüllt „LINKS!" | 8 m weit mit 8 m/s, 27,5 Schaden, Fistus liegt |

- **Der Trick:** Weicht Fistus aus, wenn sie näher als 2,5 m sind, hält Kai Jannik aus Versehen die Augen zu. Jannik rennt blind weiter, bis er gegen Einrichtung oder Wand kracht (höchstens 2 s): 60 Leben weg, 4 s offen, Treffer ×2. Was im Weg stand, ist kaputt.
- Bei der Hälfte des Lebens kommt die Messer-Szene, falls sie noch nicht lief.

### Security-Chef Albrecht (L-BOSS-02 bis 04, L-BOSS-10)

Jederzeit verwundbar, kein Trick. 18 Gäste bilden einen Halbkreis und schauen zu (`zuschauer.gd`). Die Kampffläche ist offen: Er folgt Fistus durch die ganze Halle, Zuschauer weichen aus, Klos und Raucherhof sind so lange von ihnen verstopft.

| Phase | Aktion | Ansage | Wirkung |
|---|---|---|---|
| alle | Faust, abwechselnd links und rechts, wenn keine andere Aktion fällig ist | 0,5 s | 2,2 m Reichweite, 10,8 Schaden je Schlag, danach 1,8–2,8 s Pause |
| 1, 2 | Griff und Wurf, alle 7–9 s | 0,7 s, beide Arme weit | 2 m Reichweite, hält Fistus 0,6 s und wirft ihn 8 m weit, 16,2 Schaden |
| 1, 2 | Glatze, alle 10–14 s | 0,8 s, sie glitzert | senkt den Kopf in den Laser. Schaut Fistus ihn aus höchstens 10 m an, ist das Bild 1,2 s weiß. Danach versucht er den Griff |
| 2 | Schulterrammen, alle 6–8 s ab 3 m Abstand | 0,8 s | 6 m weit mit 8 m/s, 18 Schaden, Fistus liegt |
| 3 | blindes Umsichschlagen, alle 5–7 s | 0,6 s | dreht sich 3 s mit ausgestreckten Armen durch den Raum, 2,5 m ringsum, 9 Schaden je Berührung. Danach schluchzt er 1,5 s, schlägt nicht und ist offen |

- **Phase 2:** Er geht zum Hocker und trinkt 3 s lang den Shake, danach gilt Tempo ×1,5 bis zum Ende des Kampfs. Beim Trinken ist er offen, Treffer unterbrechen ihn nicht. Fällt er vorher auf 360 Leben, bricht er ab, der Shake ist weg, und er bleibt langsam. Ist der Shake schon vorher weg, sagt er „Das ... das war der gute!" und bleibt langsam.
- **Shake klauen:** mit E, solange er auf dem Hocker steht, auch schon vor dem Kampf. Solange er Fistus nicht ernst nimmt, folgt darauf nur der Klaps. Der Shake bleibt trotzdem weg. Kippt der Hocker um, egal durch wen, läuft der Shake aus und ist ebenfalls weg.
- **Phase 3:** Das Tanktop reißt, das Tattoo „Mutti" ist zu sehen. Er heult Wasserfälle.

### DJ Udo (L-BOSS-05 bis 09)

**Phase 1, 900 Leben**

| Aktion | Ansage | Wirkung |
|---|---|---|
| Mikrofonständer | 0,55 s | 2,4 m Reichweite, 10,8 Schaden |
| Pose | nach jedem dritten Schlag | 2,5 s zum Publikum gedreht, offen |
| Schallplatte, ab 5 m Abstand | 0,5 s | alle 1,6 s eine, 9 m/s, 5,4 Schaden |

Ein leichter Schlag, wenn die Platte näher als 1,8 m ist, haut sie zurück: 25 Schaden, Udo taumelt 1 s. Platten bleiben am Boden liegen. Den Kampf eröffnet er immer mit einer Platte, egal wie nah Fistus steht. So liegt am Ende sicher eine da (L-ENDE-05).

**Phase 2, 1.100 Leben.** Muster wie vorher, dazu geht er alle 15 s zum Pult und nimmt zufällig eine der übrigen 8 Portionen (1,2 s, ein Treffer unterbricht ihn auch im Taumelschutz).

| Portion | Anzahl | Wirkung auf Udo |
|---|---|---|
| Kokain | 3 | 15 s: Tempo ×1,6, zuckt, Pulver im Gesicht |
| Schnaps | 3 | 20 s: torkelt, Schaden ×1,3, jeder dritte Schlag geht daneben |
| Pilze | 2 | 20 s: jeder zweite Schlag trifft die Luft neben Fistus, er redet mit Leuten, die nicht da sind |

- E am Pult nimmt die angeschaute Portion, sie wirkt sofort und mit denselben Folgen wie immer (L-BUEHNE-02), die Hand bleibt, wie sie ist. Das geht ab Phase 1. Ist das Pult in Phase 2 leer oder verbrannt, bleibt Udo nüchtern: Schaden ×0,6, Tempo ×0,8.

**Bühnentechnik in Phase 1 und 2 (L-BUEHNE-03, L-BUEHNE-04)**

| Ding | Tritte | Wirkung |
|---|---|---|
| Nebelmaschine | 1 | 12 s dichter Nebel, nur Umrisse zu sehen. Udo schlägt dorthin, wo er Fistus zuletzt sah |
| Pyrotechnik | 1 | kippt in Trittrichtung um. 1 s Zischen, dann schießt 3 s lang eine Feuerfontäne 8 m weit und 1,5 m breit flach über die Bühne: 25 Schaden für jeden, der hineingerät. Trifft sie Vorhang oder Pult, brennen sie. Zählt immer als „Feuer legen" |
| Lautsprecherturm | 5 | wackelt, bis Udo näher als 4 m ist, und kippt dann auf ihn: 200 Schaden, Fistus bekommt 20, wenn er darunter steht. Einmal je Kampf, danach klingt die Musik blechern |

**Phase 3, der Trip**

1. **Übergang, 6 s:** Udo robbt zur Nebelmaschine und kippt seinen geheimen Vorrat hinein, auch wenn sie umgetreten ist. Bunter Nebel, beide atmen tief ein. Der Wahnsinn steigt auf mindestens 85. Ist der Amoklauf noch nicht gelernt, folgt jetzt ohne Warten sein Moment.
2. **Verwandlung:** Die Bühnenwände fliegen davon, der Boden schwebt in Farbwirbeln, ringsum treiben riesige Joints, Pillen und Tütchen, es regnet Pillen, am Himmel hängt Udos Kopf (12 m hoch), die Menge hat Fistus' Gesicht, die Musik leiert. Die Fläche bleibt gleich groß, ihr Rand schubst zurück wie die Menge.
3. **Drei Udos:** Zwei machen keinen Schaden, zerplatzen beim ersten Treffer zu Konfetti und kommen nach 6 s wieder. Aus jedem hüpfen zwei Stücke Bier oder Essen, die Fistus in der Nähe von selbst zufliegen und sofort heilen (`tripbeute.gd`). Der dritte hält jeden Treffer aus und schlägt mit 0,7 s Ansage und 2 m Reichweite 7,2 Schaden. Wer genau hinsieht, merkt etwas: Er hüpft steif und dreht Fistus immer die Vorderseite zu.
4. **Riesenkopf:** lästert und spuckt alle 5 s eine Platte, die nicht wehtut.
5. **Krawatte und Blondie** reden alle 6–9 s durcheinander (Kapitel 22).
6. **Udos Leben:** Die Leiste oben zeigt, was von ihm übrig ist. Sie beginnt bei 50 % und sinkt mit der Wut, bei voller Wut ist sie leer. Die Wut startet bei 0. Treffer gegen den dritten +8, gegen falsche +4, dazu 1 je Sekunde, zusammen höchstens 2 je Sekunde. Der Trip dauert so 50 bis 100 s, und die Leiste läuft immer leer. Dann blinkt groß die Amoklauf-Taste.
7. **Schlussschlag:** Fistus rastet 4 s aus, das Bild flackert, der Ton schwillt an.
8. **Harter Schnitt:** Stille, normale Bühne. Fistus kniet schnaufend auf dem zerfetzten Pappaufsteller. Udo liegt drei Meter daneben besoffen am Boden: „Udo ... war nie ... auf Ibiza. Udo war ... auf Usedom." Weiter mit dem Ende (Kapitel 16).

Im Trip steht der Pegel still, es gibt keinen Blackout, kein Kotzen und keinen Entzug. Erscheinungen aus Kapitel 13 und Hetze der Krawatte sind aus. Der Bierkasten am Aufgang und das ganze Spielfeld bleiben sichtbar und benutzbar. Nach dem Übergang bekommt Fistus 10 Leben. Verlieren kann man noch, der Zwischenspeicher `trip` liegt direkt vor der Verwandlung.

## 16. Szenen

### Regeln für alle Szenen (L-ZONE-12, L-DARST-01)

- Kamera, Figuren und Texte laufen über einen `AnimationPlayer`, damit sich Zeiten leicht ändern lassen. Oben und unten liegen schwarze Balken (12 % der Höhe). Während einer Szene steht das Spiel, nur beim Kotzen läuft es weiter. Fistus ist immer unverwundbar. Eine laufende Raserei endet mit jeder Szene.
- Fistus zeigt immer seine aktuelle Stufe, Flecken und Kleidung und hat einen Joint im Mund.
- **Überspringen:** Messer-Szene, Kurzfilme zu neuen Angriffen, Matchbanner, Aufwachen im Müll, „Lied auflegen", Sprung vom Pult, Schlussgag, Aufwachen im Club und Endabrechnung lassen sich schon beim ersten Mal überspringen. Für alle übrigen merkt sich eine eigene Datei je Szene „gesehen", unabhängig vom Spielstand. Ab dann steht unten rechts „{taste:ausweichen} halten: überspringen", 0,6 s Halten genügt. Die Taste muss dafür seit Beginn der Szene einmal losgelassen worden sein. Das Ergebnis der Szene tritt trotzdem ein, etwa das Messer in der Hand. Auf der Schlussparty tanzt Fistus mit dieser Taste. Übersprungen wird sie deshalb im Pausenmenü, dort steht ab dem zweiten Sehen der Punkt „Überspringen", im Bild steht kein Hinweis.

| Szene | Name im Code und in `--szene=` | Dauer | Kapitel |
|---|---|---|---|
| Eröffnung | `eroeffnung` | 26 s | hier |
| Niederlage, je Zone eine | `niederlage_1` bis `niederlage_4` | je 5 s | hier |
| Beginn der großen Prügelei | `pruegelei` | 4 s | 14 |
| Messer-Szene | `messer` | etwa 27 s | hier |
| Kotzen, Filmriss | `kotzen`, `filmriss` | 3,5 s, 8 s | 9 |
| Wurf in den Container, wenn die Türsteher Fistus zum ersten Mal erwischen | `container` | 4 s | 14 |
| Übergang in den Trip, harter Schnitt | `trip`, `schnitt` | 6 s, 5 s | 15 |
| Schild, Schmieren, Lied auflegen, Schlussgag | `schild`, `schmieren`, `lied`, `schlussgag` | 8,4 s, 9,2 s, 5 s, 16 s | hier |
| Sprung vom Pult | `pultsprung` | 10,1 s | hier |
| Schlussparty, spielbar | `party` | 30 s | hier |
| Aufwachen in der Chill-Ecke | `aufwachen` | 14,4 s | hier |
| Fahrt mit Maria, nur ein Extra | `maria` | etwa 49 s | hier |
| Endabrechnung und Abspann, von Anfang an mit Tastendruck weiter | `abrechnung` | etwa 60 s | 18 |

**Beginn der großen Prügelei, 4 s** (`einmarsch.gd`, in der echten Halle, das Spiel steht so lange): 0–1 s Stille, Fistus steht von außen gesehen mitten auf der Tanzfläche. 1–3 s Schnitt zum Eingang: Das Duo oder die Security stürmt herein und brüllt den Satz aus Kapitel 22. Vom Duo ist hier nur Kais erster Ruf zu sehen, die zwei Antworten laufen in den ersten Sekunden des Kampfs weiter. 3–4 s Fahrt zurück in die Ich-Sicht, die Musik setzt schneller wieder ein.

### Eröffnung (L-START-01)

| Zeit | Bild | Ton |
|---|---|---|
| 0–4 s | Aufblende auf den vollen Club, Kamera schwebt über die Menge zum Pult. Fistus hängt halb darüber | Techno, dann Fistus: „EY UDO! Mach mal Whitegirl Music an!" |
| 4–11 s | Udo am Mikrofon, von unten gefilmt, dahinter „UDOPIA" | Musik aus. Durchsage aus A.13 |
| 11–15 s | die ganze Menge lacht, Finger zeigen auf Fistus (Haltung `lachen`, Kapitel 21), sein Gesicht wird lang | Gelächter |
| 15–20 s | Albrecht klemmt sich Fistus unter den Arm und trägt ihn durch die Menge | Musik setzt wieder ein, wird dumpfer |
| 20–24 s | Hinterhof: Wurf in den Müllcontainer, der Deckel fällt zu | Scheppern |
| 24–26 s | schwarz, dann Ich-Sicht durch den Spalt | nur Bass durch die Wand |

### Fahrt mit Maria

Auf dem Vorplatz steht ein weißer kompakter Geländewagen ohne Marke und Schriftzug, darin sitzt Maria, etwa 20 Jahre alt. „Einsteigen" geht beliebig oft. Gesperrt ist es im Hinterhof, bei der Türprüfung, im Kampf, bei Verfolgung und während anderer Szenen. Jede Fahrt gibt +10 Pegel (`pegel` im Abschnitt `maria`), auch übersprungen. Leben, Wahnsinn, Punkte, Schandtaten und Fortschritt bleiben gleich.

- **Ablauf:** schwarz mit Tür und Motor, Wagen auf nächtlicher Straße, beide durch die Scheibe, Radio an, Schnaps, Dosenbier auf einen Zug, Joint, Schnaps daneben verschüttet, bunte Pillen aus der Bonbondose, Pulver vom Armaturenbrett, Pilze aus der Papiertüte, Duftbaum und Radioknopf singen ihn an, Feiern mit zwei Flaschen, Augen fallen zu. Danach wacht Fistus am Mülleimer `muelleimer_vorplatz` auf, brennt es dort, an `muelleimer_imbiss`. Acht Einstellungen sind von außen, sieben mit seinen Augen gesehen. Die Zeiten stehen in `werte/szenen.cfg`, Abschnitt `maria`.
- **Maria fährt** und nimmt selbst nichts, sie singt, lacht, wippt mit und schüttelt über ihn den Kopf.
- **Rausch im Bild:** Jedes Mittel hat einen eigenen Regler in `shader/filmfahrt.gdshader`, alle bleiben bis zum Schluss mit im Spiel. Von außen wirken sie nur etwa halb so stark.
  - Alkohol: Doppelbilder, Schwanken, Nachziehen
  - Joint: weiche Ränder, grünlicher Dunst, Straße und Musik werden langsamer
  - Pillen: das Bild atmet, Farben wandern, Lichter ziehen Schweife
  - Pulver: scharf, grell, zittrig, enger Blick im Herzschlag
  - Pilze: Häuser schwanken, Laternen verlaufen, Köpfe wachsen und schrumpfen, Duftbaum und Radioknopf bekommen Gesichter
  - Nichts blitzt, Hell und Dunkel wechseln weich und höchstens dreimal je Sekunde.
- **Zustand des Wagens:** alt und schmuddelig, matter Lack mit Schmutzrand, Kratzern und Rost, innen fleckiger Himmel, rissiges Leder, Klebeband, Krümel, Kippen und Pfandflaschen. Haut und Stoff glänzen nicht (`shader/gebraucht.gdshader`), dazu warmes Licht und leichtes Filmkorn.
- **Ton:** Vor dem Radio nur Motor und Reifen, danach „Udo über Udo" ohne die Höhen, wie aus Autolautsprechern.
- **Technik:** `skripte/ablauf/fahrtbuehne.gd` stellt jedes Bild nur aus der Zeit her, `skripte/figuren/sitzfigur.gd` führt die fein gebauten Figuren ohne Clips. Modelle aus `quellen/maria.py`: je Figur etwa 45.000 bis 55.000 Dreiecke, Innenraum mit Gegenständen 84.000. Der geparkte Wagen kostet höchstens 15 Zeichenaufrufe. Ab 12 m ersetzt ihn mitsamt Maria ein eigenes grobes Netz, ab 23 m ein noch gröberes (`maria_fern.glb`), nah bleibt er unverändert.

### Niederlagen (L-ZONE-07)

Außenansicht, 5 s. Ab 2,5 s steht darüber eine Texttafel mit einer Ausrede aus A.5.

| Zone | Was man sieht |
|---|---|
| Draußen | Jannik und Kai schwingen Fistus an Armen und Beinen und werfen ihn in den Müllcontainer, die Beine ragen heraus |
| Club | zwei Security-Leute stemmen ihn zweimal kopfüber in eine große Schüssel mit Innenraum, der Kopf bleibt bis zum Kinn darin. Bei 2,2 s wird gespült: Das Wasser steigt als Strudel bis zum Rand, schwappt über, seine Haare treiben im Kreis. Ab 3,1 s treten sie zurück, und die Beine zappeln allein weiter. Drei Einstellungen: von vorn, beim Spülen steil von oben, danach von der Seite (`klotaufe.gd`) |
| Backstage | zwei Roadies falten ihn in eine Kontrabasskiste, klappen den Deckel zu und setzen sich darauf |
| Bühne | die Menge reicht ihn auf Händen rückwärts bis zum Ausgang und lässt ihn einfach fallen |

### Messer-Szene (L-MESSER-02 bis 08)

Auslöser siehe Kapitel 14. Zeiten ab dem fünften Griff sind fest an die Musik gebunden: Refrain mit 72 Schlägen je Minute, 4 Takte = 13,3 s.

| Zeit | Bild | Kamera | Licht | Ton |
|---|---|---|---|---|
| 0–1,5 s | alles wird langsam und bleibt stehen, Blutstropfen und Becher hängen in der Luft | gleitet aus Fistus' Augen heraus vor ihn | Farben verblassen um 50 % | Lärm und Musik verstummen in 0,8 s |
| 1,5–3,5 s | Fistus schaut an sich hinunter und tastet seine Hose ab. Einblendung „{taste:benutzen} In die Tasche greifen" | halbnah, Sichtfeld 45° | warmer Lichtkegel nur auf ihm | leise Synthesizerfläche beginnt |
| 3,5–10,5 s | vier Griffe, je Tastendruck einer, jeder dauert mindestens 1,2 s und kommt spätestens nach 2,5 s von selbst: Pfandbon, benutztes Taschentuch, abgelaufenes Kondom, halbe Frikadelle. Er hält jedes Teil hoch, betrachtet es enttäuscht und wirft es weg | rückt je Griff ein kleines Stück näher | unverändert | Fläche läuft weiter, je Griff ein kleiner Ton |
| 10,5–12,5 s | fünfter Griff: Die Hand stockt. Sein Gesicht ist schlagartig verliebt, Augen riesig, Mund offen | schneller Zoom aufs Gesicht, Sichtfeld 45° auf 30° | wird weicher und etwas röter, bleibt trübes Kneipenlicht | Trommelwirbel mit Hall |
| 12,5–15,0 s | Schnitt: das Messer, schräg im Bild, dreht sich langsam, Kratzer und Flecken auf der Klinge, ein Lichtstreif | Nahaufnahme, leichte Fahrt | warmes Gegenlicht #f2b89e, Hintergrund unscharf | **Refrain setzt voll ein** |
| 15,0–18,3 s | Gesicht, Blase „Du warst ... die ganze Zeit da?" | langsamer Zoom, 45° auf 28° | die Menge ist nur noch ein Meer aus Lichtkreisen | Refrain |
| 18,3–21,7 s | Messer, in der Klinge spiegelt sich sein Auge. „So glänzend. So spitz. So ... mein Typ." | Nahaufnahme | matter Stahl, einzelne trübe Reflexe an der Schneide | Refrain |
| 21,7–25,8 s | nur noch die Augen, in den Pupillen spiegelt sich das Messer. „Ich nenn dich Blondie." | Zoom 28° auf 14° | dunkelt am Rand ab | letzter Takt |
| 25,8 s | harter Schnitt in die Ich-Sicht, der Kampf läuft sofort weiter | – | Clublicht | Kratzen einer Schallplatte, dann voller Lärm |

- Ab 12,5 s liegt jeder Schnitt auf einem Schlag der Musik (12,50, 15,00, 18,33, 21,67 und 25,83 s).
- Die Zeiten gelten, wenn die vier Griffe zusammen 7 s dauern. Sind es mehr oder weniger, verschiebt sich alles danach.
- **Nur Melodie:** Im Refrain singt und brabbelt niemand, auch Fistus' Sätze stehen stumm als Schrift im Bild. Ein Liedtext wird nicht eingeblendet.
- **Eigene Bühne:** Die Szene läuft in einem `SubViewport` mit eigener Welt. Fistus schaut nach +z, der Club liegt hinter ihm: Theke mit Flaschenregal, Leuchtröhren und Traverse aus `Kulisse`, sieben Gäste mit Skelett, die mitten im Schlag angehalten sind (`RAUFER`), dahinter eine `Menge` aus 34 Leuten. Für die zwei Aufnahmen des Messers sitzt die Kamera in seinen Augen, Kulisse und Licht drehen sich dafür mit. Sobald der Film das Bild ganz füllt, zeichnet niemand mehr die Zone dahinter.
- **Figur:** `Filmfigur` (`quellen/fistus.py`) mit denselben Farben und Materialien wie die Spielfigur, 2- bis 4-mal so vielen Flächen, einzelnen Fingern, beweglichen Augen und 24 Gesichtsformen. `Filmfigur.neu()` übernimmt Wahnsinnsstufe, Kleidung, Unterwäsche und Flecken aus dem Spiel. Die Szene führt Handgelenke und Finger, dreht Hüfte und Wirbelsäule beim Abklopfen, Greifen und Wegwerfen mit und mischt für „verliebt" mehrere Gesichtsformen (`_schwaerme`).
- **Messer und Kram** (`quellen/film_blondie.py`): Messer rund 4.900 Dreiecke in den Farben des Kampfmessers, dazu Pfandbon, Taschentuch, Kondom und halbe Frikadelle mit 500 bis 3.100 Dreiecken. Der Kram ist im Film 1,45-mal so groß wie echt, damit man ihn in der Hand erkennt.
- **Stoffe:** nur die Materialien des Spiels (`farbe`, `flecken`, `leuchten`, `menge`, `qualm`, `lichtkegel`), keine Textur, kein Filmkorn. Einzige Ausnahme ist `klingenbild.gdshader`: derselbe Stahl, in dem ein zweiter `SubViewport` sein rechtes Auge zeigt, jede Facette spiegelt für sich. Lichtkreise, Staub und Funkeln sind flache Vielecke, der Rauch des Joints steigt in kantigen Ballen. In den Pupillen steht in der letzten Einstellung ein kleines Messer aus vier Flächen. `film_blass` nimmt dem stehenden Spiel die halbe Farbe, `film_rand` dunkelt den Bildrand ab.
- **Überspringen:** ab dem ersten Mal durch Halten der Leertaste (0,6 s). Das Messer hat er danach trotzdem.
- **Gesicht des Messers** (`Blondie`): Es liegt fest auf dem flachen Stahl, die Fassungen aus angelaufenem Messing halten die Augen. Augäpfel, Ober- und Unterlider, Brauen und Mund sind eigene Teile, der Mund hat die Verformungen `mund_auf`, `froh` und `rund`. Zeiten ab dem Einsatz des Refrains:

| Zeit | Messer |
|---|---|
| 0–0,85 s | Augen zu, nur ein trüber Reflex |
| 0,85–2,5 s | schlägt die Augen auf, blinzelt zweimal, schaut sich um, findet Fistus und lächelt |
| 2,5–5,8 s | neben seinem Gesicht: schaut zu ihm auf, blinzelt, der Mund öffnet sich |
| 5,8–9,2 s | schaut ihm in die Augen, blinzelt und formt lautlos etwas, oben auf der Klinge spiegelt sich sein Auge |

- Danach steckt das Messer in der rechten Hand, Einblendung „{taste:zustechen} Zustechen", Fistus ist 1,5 s unverwundbar. Die Krawatte sagt ihren ersten eifersüchtigen Satz.
- Unschärfe über `CameraAttributesPractical` (Schärfentiefe), Lichtkreise als weiche Partikel im Hintergrund, falls die Unschärfe allein nicht reicht.
- Unschärfe über `CameraAttributesPractical` (Schärfentiefe).
### Das Ende (L-ENDE-01 bis 08, L-STORY-03)

**Schild, 8,4 s** (`neonschild.gd`, `seil.gd`, `funkenflug.gd`): Nach Udos Geständnis brummt und flackert das Neonschild. Es ist ein Kasten aus sechs Teilen, gehalten von zwei Stahlseilen und einem Stromkabel.

| Zeit | Was reißt |
|---|---|
| 0–1,2 s | Flackern, rechts knacken die Seile, zwei Buchstaben fallen aus |
| 1,9 s | Das rechte Seil reißt mit Funken. Das Schild schwingt am linken herunter und pendelt aus, die losen Enden peitschen |
| 2,55–4,5 s | Nahaufnahme des Kabels: Es spannt sich, bei 3,6 s reißt es mit einem Lichtblitz, das Licht geht aus, das Ende sprüht noch zweimal nach |
| 4,5–5,6 s | Blick an der letzten Halterung hinauf, bei 5,35 s reißt auch sie |
| 5,6–7,25 s | Totale: Das Schild fällt, bleibt mit einer Ecke hängen, kracht auf die Bühne und zerbricht in sechs Teile mit scharfen Bruchkanten. Staub, Funken, Bildwackeln |
| 7,25–8,4 s | Das Wrack, ein Buchstabe zuckt noch einmal |

Seile und Kabel sind Ketten aus festen Gliedern, die je Bild gerechnet werden. Gezeichnet wird je Seil ein einziges Netz mehrfach, neue Netze in jedem Bild wären hundertmal so teuer.

**Schmieren, 9,2 s** (`auflegen.gd`, `schmierschrift.gd`): Fistus steht vor der leeren Wand auf einem rollenden Turm aus zwei Flightcases und Udos Gasfeder-Hocker, der ihn bei jedem hohen Strich zischend hochfährt, Ketchup rechts, Senf links. Er klopft auf den Flaschenboden und schreibt „Fistus  fest": klein, zwei Leerzeichen, krumm, zehn Buchstaben, acht aus Ketchup, zwei aus Senf mit der linken Hand. Alles ist eine einzige Bahn (`Schmierschrift.bei`): Zwischen den Buchstaben setzt er nicht ab, dort tropft ein dünner Faden. Das Tempo folgt einer weichen Kurve (`TEMPO`), wird vorausberechnet (`_plane`) und springt nie. Sein Körper gleitet der Hand gedämpft hinterher, höchstens so weit, wie der Arm reicht. Die Tülle liegt in jedem Bild auf dem Strichende, Abweichung unter 4 cm. Danach laufen die Nasen nach der Uhr herunter, nicht nach der Hand. Dauerton aus echten Quetsch- und Schmieraufnahmen, Lautstärke und Höhe folgen dem Tempo, dazu schnauft er. Die Kamera beginnt über seiner Schulter, zieht in einer Fahrt weich zur Totale auf und begleitet ihn. Beim letzten Strich ist sein Gesicht zu sehen, dann steht er unten und zeigt stolz auf sein Werk. Übersprungen sieht die Bühne genauso aus.

**Lied auflegen, 5 s:** Erst seitlich hinter dem Pult: Fistus bückt sich und hebt eine von Udos geworfenen Platten auf. Dann von vorn über den Plattenspieler, Gesicht und Platte zugleich im Bild: Er steht auf einer Rollkiste, weil das Pult für Udos Größe gebaut ist, legt die Platte auf den Teller, und sie dreht sich. Nadel, Knistern, eine Sekunde Stille. Dann setzt der Can-Can ein.

**Sprung vom Pult, 10,1 s** (`pultsprung.gd`, `sprungfilm.gd`): 0–3,4 s am Pult von hinten in den Saal, 3,4–5,2 s von vorn, 5,2–6,6 s steigt er aufs Pult, 6,6–8,5 s Flug, 8,5–10,1 s fängt ihn die Menge. `pultkulisse.gd` baut den Saal für Sprung, Schlussgag und Eröffnung.

**Schlussparty, 30 s, spielbar** (`party.gd`)

- Er tanzt zuerst von selbst, bis der Spieler etwas drückt. In den letzten 2 s fährt die Kamera ohne Schnitt in seinen Kopf. `setze_zurueck()` nimmt alle Sonderregeln zurück, auch beim Verlassen mittendrin.
- Beginn in der Mitte der Tanzfläche. Die ganze Halle samt Bar und Chill-Ecke ist offen, Klos und Raucherhof auch. Getränke stehen wie beim ersten Betreten von Zone 2 da, soweit die Tische noch stehen.
- Beim Tanzen wechselt die Außenkamera zwischen vier Blicken, sonst steht sie 4 m hinter Fistus. Wer die Maus bewegt, entscheidet selbst. Er tanzt, solange die Ausweichen-Taste gedrückt ist, mit Can-Can-Beinen im Takt. Gehen, trinken, pinkeln und beleidigen gehen weiter.
- Beim Start fällt alles ab, was vom Kampf noch lähmt.
- Schläge und Tritte sind echt: Getroffene fliegen um, stehen nach 0,9–1,8 s lachend wieder auf und feiern weiter. Niemand nimmt Schaden, niemand wird sauer, alle lachen über alles.
- Aus sind: Schaden, Punkte, Entzug, Kotzen, Blackout, Feuer, Ausziehen, Amoklauf, Harndrang-Zwang, Erscheinungen und die Hetze der Krawatte.
- **Karaoke-Zeile** unten mit hüpfendem Ball im Takt: Jeder Tastendruck, auch einer mit eigener Wirkung, hängt eine zufällige Silbe an („LA LA LA!", „HEY HEY!", „OLÉ, OLÉ!", „AAAH!", „\*rülps\*", Abschnitt `[karaoke.silben]`) und lässt Fistus sie grölen. Gedrückt halten zählt einmal. Die Menge wiederholt jede vierte.
- **Wer dabei ist:** alle Figuren mit Namen aus allen Zonen, der Mann im Dixi mit dem Modell `gast_07`. Wer einmal K. o. war, trägt Verband. Tote schlackern mit Partyhütchen in der Polonaise mit, eingehängt zwischen Vorder- und Hintermann, dazu höchstens sechs namenlose. Greta feiert festgeklebt an der Bar. Ist sie tot, hängt sie dort mit Partyhütchen (`kleben_haengen`) und gehört nicht zur Polonaise. Der Bärtige schläft auf dem Sofa weiter und gehört nicht zur Polonaise. Der Mann im Bananenkostüm fehlt hier, ihn trifft Fistus erst beim Aufwachen.
- Die Polonaise zieht als Schlange um die Tanzfläche: lebende Figuren mit Namen und Gäste, dazwischen je ein Toter. Sie hat mindestens 14 und höchstens 24 Glieder.
- Der Club zeigt alle Schäden aus dem Spielstand: umgekippte Tische, Ruß, fehlendes Handy, eingetretene Boxen. Die Musik klingt sauber.

**Freies Spiel** (`freies_spiel.gd`, `club_frei.gd`): Aus den Kulissenfiguren werden echte Gäste, die Getränke bleiben. Nach 90 s steht „Weitermachen" unten in der Mitte über den Anzeigen, pulst und wird blass, solange etwas Benutzbares in Reichweite ist. Die Taste wirkt nach 1 s Halten.

**Schlussgag, 16 s:** Die Menge ruft nach Zugabe. Fistus legt dasselbe Lied noch einmal auf, immer schneller hintereinander geschnitten (4, 3, 2, 1,5 und 1 s), der Jubel wird jedes Mal müder (Haltung `muede`, Kapitel 21). Beim fünften Mal stöhnen alle und lassen die Arme hängen. Albrecht sagt „So, Kleiner. Einmal frische Luft.", klemmt sich Fistus unter den Arm wie in der Eröffnung, Wurf kopfüber in den Müllcontainer, Deckel zu, Schwarz (`schlussgag.gd`, `schlussfilm.gd`). Dann kommt die Endabrechnung aus Kapitel 18.

**Aufwachen, 14,4 s** (`aufwachen.gd`): Lider blinzeln, Harry und der Bananenmann beugen sich vor, drei Sätze, eine Flasche, ohne Schnitt weiter in der Chill-Ecke.

**Danach ohne Ende (L-ENDE-07):** Zone 4 ist jetzt der Club samt Bühne, Zone 2 wird nicht mehr geladen. Türen: Club ↔ Vorplatz, Club ↔ Backstage, Bühne ↔ Backstage, je Richtung ein eigener Ankunftspunkt. Dahinter steht `tuerblende.gd` (Tür, Flatterband oder Vorhang) statt des Ladebildschirms, ohne Mindestzeit.

**Bosse im freien Spiel (L-ENDE-08):** `feiernder.gd` macht aus Kai, Jannik, Albrecht und Udo Gäste mit eigenen Sprüchen (`[feiert.*]`). Dreimal Ärger in 45 s (`werte/bosse.cfg [gast]`) ruft `bossmatch.gd`. `matchbanner.gd` hält das Spiel an, zeigt beide Gesichter in eigenen kleinen Bildern und nimmt Eingaben erst nach 0,5 s und losgelassenen Tasten an. A: Der echte Boss ersetzt den Gast, Udo mit einer Kerbe und ohne Trip. Danach liegt er 4 s, steht auf, trägt Verband, 60 s Ruhe. B: Er stößt an, 60 s Ruhe. Kai und Jannik kämpfen zu zweit.

## 17. Sprache

### Sprechblasen (L-DARST-03)

- Die Blase schwebt über dem Kopf des Sprechers. Ist er nicht im Bild, klebt sie am Bildrand auf seiner Seite. Fistus' eigene Sätze stehen links über dem Porträt.
- Dauer 1,6 s plus 0,045 s je Zeichen. Höchstens drei fremde Blasen gleichzeitig, dazu Fistus und Krawatte. Vorrang: Boss, Reaktion auf Fistus, Hintergrundgerede. Hintergrundgerede nur bis 8 m.
- Fette Schrift (Kapitel 21), helle Blase mit dunklem Rand. Krawatte rot, Blondie rosa, Riesenkopf gelb, Megafon gezackt, Flüstern gestrichelt.
- Zu jeder Blase läuft der gesprochene Satz in der Stimme der Figur (Kapitel 20), die Blase steht mindestens so lange, wie er dauert. Zeichen wie \*rülps\* lösen das passende Geräusch aus.

### Lallen (L-DARST-02)

Es gilt nur für Fistus. Kein Dialekt: Nur die Aussprache verrutscht, „ich", „nich" und „sich" bleiben immer stehen, ebenso die Anfangsbuchstaben, außer bei den Kurzformen von ein, eine und einen. Der Zufall hängt nur vom Text ab. Dieselbe Zeile sieht deshalb immer gleich aus und wird mit dem Pegel schrittweise schlimmer.

| Pegel | Veränderte Wörter, gerundet, mindestens 1 | Zweite Veränderung am selben Wort | Gedehnte Wörter höchstens | Zusammengeklebte Paare | Chance auf Einwurf |
|---|---|---|---|---|---|
| 0–19 % | 0 | – | 0 | 0 | 0 |
| 20–39 % | 12 % | 0 | 1 | 0 | 10 % |
| 40–59 % | 28 % | 15 % | 1 | 1 | 25 % |
| 60–79 % | 45 % | 40 % | 2 | 1 | 45 % |
| 80–100 % | 65 % | 70 % | 2 | 2 | 65 % |

**Regeln für ein gewähltes Wort,** die erste passende gilt, bei der Hälfte der Wörter die zweite:

1. Kurzform: nicht → nich, ist → is, jetzt → jetz, mal → ma, und → un, haben → ham, sind → sin, eine → 'ne, einen → 'nen, ein → 'n. Nicht am Satzende.
2. s, ss oder ß im Wort oder am Ende wird sch. Nicht am Anfang, nicht vor ch und p, nicht bei Wörtern mit „sch", höchstens einmal je Wort.
3. Endung: „-en" nach Mitlaut wird „-n", das letzte t oder d nach Mitlaut fällt weg.
4. Der erste Selbstlaut wird gedehnt, bis 59 % einfach, darüber doppelt.

- Das letzte Wort eines Satzes trägt meist den Witz: Es wird bis 79 % nur gedehnt.
- Zusammenkleben: ein kurzes Wort mit folgendem „du", „dir", „mir", „er", „es", „wir", „ich" oder „is".
- Einwurf nach einem Satzzeichen: \*hicks\* oder \*rülps\*, ab 80 % auch \*würg\*.
- GROSS geschriebene Wörter und Kampfsprüche werden nur gedehnt.

| Pegel | Beispiel 1 | Beispiel 2 |
|---|---|---|
| 10 % | Komm her, du Sackgesicht, ich mach dir 'n neues! | Boah, is das widerlich. Haste noch eins? |
| 30 % | Komm her, du Sackgeschicht, ich mach dir 'n neues! | Boah, is das wiiderlich. Haste noch eins? |
| 50 % | Komm her, du Sackgeschich, ich maachdir 'n neues! | Boah, is das wiiderlich. Haschte noch eins? |
| 70 % | Kooomm her, du Sackgeschich, ich maaachdir 'n neues! | Boah, is das wiiiderlich. \*rülps\* Haschte noch eeeins? |
| 90 % | Kooomm her, \*hicks\* du Sackgeschich, ich maaachdir 'n neuesch! | Boah, is das wiiiderlich. \*würg\* Haschte noch eeeinsch? |

Die Beispiele zeigen das Ziel, welches Wort es trifft, darf anders ausfallen. Kampfspruch: „FRESSE!" wird zu „FREESSE!" und ab 60 % zu „FREEESSE!".

### Antworten bei der Türprüfung (L-DRAUSSEN-10)

| Pegel | Regel | „Nur Wasser." | „Was haste denn da?" |
|---|---|---|---|
| 0–19 % | klar | Nur Wasser. | Was haste denn da? |
| 20–39 % | wie Lallen bei 50 %, ohne *hicks* und *rülps* | Nuur Wasser. | Waas haste denn da? |
| 40–59 % | je Wort zwei benachbarte Buchstaben in der Mitte vertauscht | Nur Wasesr. | Was hatse dnen da? |
| 60–79 % | Mitte jedes Worts ganz durcheinander, danach jeder vierte Buchstabe der Antwort doppelt | Nur WWasessr. | Was hhtasee dnenn da? |
| 80–100 % | wie davor, dazu wird jeder dritte Buchstabe zu „~", die Zeilen schwimmen und sind unscharf | Nu~ WW~se~sr. | Wa~ hh~as~e d~en~ da? |

### Wann wer redet

| Sprecher und Text | Anlass | Chance |
|---|---|---|
| Fistus, kurz im Kampf | Treffer oder K. o., dazu alle 4–7 s von selbst | 30 % |
| Falsches Bier | nach jedem Bier. „Da is 'ne Kippe drin" nur bei Resten mit Kippe | 35 % |
| Pinkeln, nach dem Kotzen, Entzug | beim Strahl, nach der Szene, alle 8 s | 60 %, 100 %, 100 % |
| Ich war das nicht | nach einer gesehenen Tat, passend zur Tat: Messer, Feuer, Pinkeln, sonst allgemein | 40 % |
| „Warm. Kurz." | Hose nass | immer |
| Blondie, allgemein | erster Stich in einem Kampf. „Finger weg! Die is vergeben!", wenn Fistus getroffen wird, während sie draußen ist (`messerliebe.gd`) | 30 % |
| Blondie, blutig | frühestens nach drei Stichen, höchstens alle 120 s | 20 % |
| Gäste | Tat an ihnen oder vor ihren Augen, nach ihrer Art | 80 % |
| Figuren mit Namen | siehe Kapitel 12 und 15 | – |
| Udo im Club | alle 60–90 s eine Durchsage | – |

Ein Test vergleicht jede Zeile in jeder Stufe: Ab 20 % ist mindestens ein Wort verändert und höchstens so viele wie in der Tabelle, „ich", „nich" und „sich" sind unverändert, auch angeklebt an ein anderes Wort. Zusammengeklebte Paare zählen nicht als veränderte Wörter. Eine höhere Stufe hat nie weniger Veränderungen als die davor.

## 18. Punkte, Fotos und Endabrechnung

### Schandtaten (L-PUNKT-01)

Punkte und Texte stehen in A.16. Hier steht, wann eine Tat zählt und zu welchem Schwerpunkt sie gehört.

| Tat | Zählt, wenn | Schwerpunkt |
|---|---|---|
| Sache vom Tisch klauen | vom Tisch, Kofferraum, Tresen, Fass oder Zapfhahn genommen, und jemand hat es gesehen | Langfingerei |
| Unbemerkt klauen | dasselbe ohne Zeugen, oder Fund bei einem Liegenden oder Schlafenden | Langfingerei |
| Aus der Hand reißen | E auf einen stehenden Gast | Langfingerei |
| Reste trinken, Bierpong austrinken | ausgetrunken | Fremdtrinken |
| Schnorren, Anmachen | Satz zu Ende gesprochen | Schnorren |
| Lied wünschen | zu Ende geredet, mit Zuhörer | Rumschreien |
| Beleidigen | mit C, mit Zuhörer | Rumpöbeln |
| Irgendwohin pinkeln, jemanden anpinkeln, in die Hose machen | je Strahl einmal, je Figur einmal alle 30 s, je Unglück einmal | Wildpinkeln |
| Ins Klo pinkeln | mehr als die Hälfte des Strahls in Klo oder Becken | – (0 Punkte) |
| Kotzen | jede Szene | Dauerkotzen |
| K.-o.-Schlag | jeder K. o. durch Schlag, Wurf, Keule oder Umgeworfenes, nicht durch Feuer oder andere Figuren | Zuhauen |
| Konter | der Kontertritt bricht einen Angriff ab, je Gegner höchstens dreimal | Zuhauen |
| Als Udo verkleidet | Tarnung zum ersten Mal vollständig | Textilraub |
| Durchsage als Udo | je Durchsage einmal | Rumschreien |
| Töten mit Flasche | letzter Treffer mit zersplitterter Flasche | Zuhauen |
| Töten mit Messer, Rasensprenger, Luftballon | letzter Treffer mit Messer, Einlage gezeigt | Messerkunde |
| Ausziehen | Hose oder Rock ist ab | Textilraub |
| Einrichtung zerstören, Buffet, Dixi-Klo, Handy, Warteschlange | je Sache einmal | Randale |
| Feuer legen | Sache brennt | Brandschutzverstöße |
| Besondere Mischung | jede Auslösung | Hobbychemie |
| Hydrant, Popcornmaschine, Windmaschine, Schaumkanone | jede Auslösung | Randale |
| Kater gestreichelt | je Zone einmal, keine eigene Art | – |
| Auslacher umhauen, Blackout, Wunsch | Zuschlag, kein eigener Schwerpunkt | – |
| Boss besiegt | je einmal: Jannik und Kai (draußen oder huckepack), Albrecht, Udo | – |

- Jede Zeile in A.16 ist eine eigene Art. Keine Schandtaten im Sinn von „verschiedene Schandtaten" sind Auslacher-Zuschlag, Blackout, Wunsch, Boss, das Klo und die Extras aus Kapitel 12.
- **Einblendung:** oben rechts unter den Punkten, Schreibmaschinenschrift, 2,5 s, höchstens vier Zeilen.

### Kombi (L-PUNKT-03)

- Eine andere Art innerhalb von 8 s erhöht den Multiplikator um 1, höchstens ×5. Dieselbe Art hält die Zeit nur am Laufen. Nach 8 s ohne Tat gilt wieder ×1.
- Dieselbe Art hintereinander: dritte Tat 50 %, vierte 25 %, ab der fünften 10 %. Eine andere Art setzt das zurück.
- Punkte = Grundwert × Multiplikator × Abwertung, auf 5 gerundet. Zuschläge, Blackout, Wunsch und Boss zählen immer einfach und ändern die Kombi nicht.

### Titel (L-PUNKT-02)

- **Rang:** ab 0, 10.000, 25.000, 50.000 und 100.000 Punkten. Die Schwellen werden nach den ersten Testspielen angepasst.
- **Zusatz:** Anzahl je Schwerpunkt geteilt durch die typische Anzahl, der höchste Wert gewinnt. Liegt keiner über 0,5, heißt es „Rumstehen".

| Schwerpunkt | Typisch | Schwerpunkt | Typisch |
|---|---|---|---|
| Langfingerei | 25 | Textilraub | 5 |
| Fremdtrinken | 5 | Randale | 15 |
| Schnorren | 8 | Brandschutzverstöße | 2 |
| Rumschreien | 6 | Dauerkotzen | 3 |
| Rumpöbeln | 10 | Messerkunde | 5 |
| Wildpinkeln | 6 | Hobbychemie | 4 |
| Zuhauen | 40 | | |

### Statistik (A.17)

| Wert | Zählweise |
|---|---|
| Liter Bier | 0,33 je Bier, 0,2 je Rest, 1,2 je Bierpong |
| Schnäpse, andere Substanzen | je Portion |
| Bepinkelte Gäste, K.-o.-Schläge, Dauerschläfer, Kotz-Szenen, Filmrisse, Brände | je Ereignis |
| Geklaute Klamotten | Hosen, Röcke, Hawaiihemd und auffällige Teile |
| Auslacher und gerächte | je Gast einmal |
| Nüchterne Minuten | Zeit unter 5 % Pegel, auf eine Nachkommastelle |
| Spielzeit | ohne Pausen und Menüs. Bis Meilenstein 13 steht die Zeit je Zone samt Fehlversuchen im Protokoll und auf der Endtafel (L-ALLG-02) |

### Fotos (L-PUNKT-04)

- Eine unsichtbare zweite Kamera rendert auf Anlass ein einzelnes Bild (960 × 720) in ein `SubViewport` (Rezept in Kapitel 1). Sie steht 2–3,5 m vor Fistus, 1,0–2,2 m hoch, bis 12° verkantet, Sichtfeld 60°. Sie probiert acht Standorte und nimmt den ersten mit freier Sicht. Fistus ist vollständig zu sehen, auch der Kopf.
- **Anlässe:** jede Art, von der es im aktuellen Spielstand noch kein Foto gibt, außerdem fliegende Gegner, Töten, Kotzen, Ausziehen, Feuer, Rasensprenger, Luftballon, Boss am Boden. Mindestens 6 s Abstand, höchstens acht Kandidaten je Zone. Ist eine Zone voll, ersetzt eine neue Art das letzte Bild der häufigsten. Das Bild kommt nachgereicht von der Grafikkarte, gepackt und geschrieben wird nebenher, und die Kamera hat im Ladebildschirm schon einmal gemalt: Sonst hinge das Spiel bei jedem Foto (`fotograf.gd`).
- Gespeichert wird das saubere Bild als JPG im Ordner `fotos` neben dem Spielstand. Blitzlicht, leichte Verwacklung, Rauschen und den weißen Handyrahmen legt erst die Endabrechnung darüber (`handyfoto.gdshader`).
- **Auswahl für die acht:** seltenste Arten zuerst, höchstens zwei je Art, mindestens eines je gespielter Zone, zeitlich sortiert.

### Endabrechnung (L-ENDE-03)

| Zeit | Inhalt |
|---|---|
| 28 s | acht Fotos zu je 3,5 s, bei weniger Fotos kürzer, schräg hereingeworfen, jedes mit einem anderen Kommentar aus A.17 und Kapitel 22. „Ist das Pisse?" nur bei Pinkelfotos, „Der Typ hat meine Hose an." nur beim Ausziehen |
| 6 s | Urkunde mit Stempel: Rang „mit Schwerpunkt" Zusatz, darunter die Punkte |
| 14 s | Bon mit der Statistik, die Zahlen zählen hoch |
| 12 s | stehende Tafel (`[abspann.dank]`): „Ein Spiel von Paul", darunter „Das Lied: nach dem Galop infernal von Jacques Offenbach (1858)", dann die Herkunft von Modellen, Geräuschen und Schriften in vier Zeilen und der Hinweis auf „Lizenzen" im Menü. `texte/lizenzen.txt` und `LIZENZEN.txt` schreibt `quellen/lizenz.gd` aus ASSETS.md, `schrift/` und Godot |

Dahinter läuft der Can-Can gedämpft weiter. Punkte und Zahlen stehen ab „Weitermachen" fest (`merker.abschluss`). Leertaste halten überspringt. Danach wacht Fistus auf, der Spielstand bleibt.

## 19. Anzeigen, Menüs und Speichern

### Anzeigen im Spiel (L-DARST-05, L-WERT-04)

Rechtecke für 1920 × 1080 als x, y, Breite × Höhe, gemessen von links oben. Auf größeren Flächen bleiben sie am genannten Rand verankert. Texte bleiben im Rechteck und brechen um. In Szenen (Kapitel 16) ist alles ausgeblendet außer den Sprechblasen, dem Text der Szene und „Überspringen". Auch Fistus' Sätze hängen dort über seinem Kopf. Zahlen hinter einer Schrift sind ihre Größe, Sprechblasen und Hinweise stehen in Lilita One.

| Anzeige | Anker | Rechteck | Verhalten |
|---|---|---|---|
| Porträt | unten Mitte | 834, 770, 252 × 252 | Fistus' 3D-Kopf in einem kleinen eigenen Bild, 15-mal je Sekunde. Zeigt Stufe, Blut, Schielen ab 60 % Pegel, verzieht sich bei Treffern. Steht vor Leber und Bierglas, die daneben ganz lesbar bleiben |
| Wahnsinn | unten Mitte | Ring um das Porträt, 300 breit | vier Bögen, einer je Stufe, von unten im Uhrzeigersinn. Der laufende füllt sich zwischen den Grenzen aus Kapitel 8, leuchtet beim Zuwachs auf und pulst. Zacken markieren erreichte Stufen, in Stufe 4 zittern sie. Beim Aufstieg 2,4 s lang: Das Porträt wächst kurz, drei Ringe platzen nach außen, 16 Strahlen, darüber „ZIEMLICH IRRE", „VÖLLIG IRRE" oder „KOMPLETT WAHNSINNIG". In Szenen wartet der Moment |
| Leber (Leben) | unten Mitte | 672, 916, 146 × 104 | von rosigem #b5524a über Braun zu Schwarz. Unter 25 Leben zittert sie und tropft |
| Bierglas (Pegel) | unten Mitte | 1102, 886, 130 × 136 mit Henkel | füllt sich mit #f3b23c und Schaum, bei 0 % ist es leer und wackelt. Über 100 % quillt Schaum 25 hoch über den Rand, daneben bei 1212, 890, 280 × 48 blinkt die Taste für den Finger in den Hals |
| Blase | unten Mitte | 1232, 938, 90 × 100 | erscheint ab 50 % Harndrang, füllt sich, wird bei 100 % rot |
| Dampf (Wut) | unten Mitte | 800, 820, 68 × 80 und 1052, 820, 68 × 80 | aus den Ohren des Porträts ab 50 %. Bei voller Wut pfeift es, die Taste steht bei den Tasten zur Lage, im Trip stattdessen im Mittelfeld |
| Zielpunkt | Mitte | 19 breit, als Ring 46 | heller Punkt, auf Benutzbarem ein gelber Ring, vor einem Gegner rot. Er liegt vor allen anderen Anzeigen (Kapitel 7), bei der Türprüfung und auf der Schlussparty aus |
| Krawatte | unten Mitte | Kopf bei 770, 660, höchstens 200 breit | richtet sich links unter dem Zielpunkt auf, der Knoten verschwindet hinter dem Porträt. Bildmitte und Porträt bleiben frei. Beim Reden steht der Kopf auf 40 %, im Kampf auf 36 % der Bildhöhe (Kapitel 13) |
| Blase der Krawatte | unten Mitte | rechte Kante bei x 864, untere Kante bei y 630, im Kampf 670, bis 560 breit | Schrift 30, höchstens drei Zeilen, wächst von der Unterkante nach oben, ein Zipfel reicht bis zur Spitze. Im Trip Schrift 40, zwei Zeilen |
| Blase von Blondie | unten Mitte | 1430, 730, 450 × 110 | nur im Trip, neben dem Messer in der rechten Hand, Schrift 26 (Kapitel 22) |
| Fistus' eigene Sätze | unten Mitte | rechte Kante bei x 650, untere Kante bei y 960, bis 520 breit | links neben der Leber, Schrift 28, höchstens vier Zeilen, wächst von der Unterkante nach oben |
| Punkte | oben rechts | 1560, 36, 320 × 48 | rechtsbündig, Courier Prime 44 |
| Multiplikator | oben rechts | 1470, 36, 80 × 58 | ab ×2, Bungee 40, darunter ein 6 hoher Balken mit der restlichen Zeit der Kombi |
| Wunsch der Krawatte | oben rechts | 1360, 104, 520 × 66 | unter den Punkten, nur in Zone 2. Schild in #c2141c, helle Schrift Lilita One 24, höchstens zwei Zeilen |
| Einblendungen der Schandtaten | oben rechts | 1240, 180, 640 × 112 | unter dem Wunsch, auch wenn keiner da ist. Courier Prime 22, rechtsbündig, vier Zeilen zu je 28. Neue kommen unten dazu, die fünfte verdrängt die oberste (Kapitel 18) |
| Boss | oben Mitte | 610, 24, 700 × 64 | oben der Name in Bungee 28, darunter die Lebensleiste, 700 × 26, mit Kerben |
| Udo im Trip | oben Mitte | wie Boss | seine Leiste läuft in Phase 3 von der Hälfte auf null (Kapitel 15) |
| Einführungstafeln | oben Mitte | 460, 40, 1000 × 90 | nur im Hinterhof, Courier Prime 28, höchstens zwei Zeilen (Kapitel 14) |
| Mittelfeld | Mitte | 410, 300, 1100 × 160 | Zonentitel, Mischungen, neue Angriffe, „aufstehen" nach dem Filmriss, „Zustechen" nach der Messer-Szene und die große Amoklauf-Taste im Trip. Immer nur eines, das nächste wartet. Namen in Bungee 64, beim neuen Angriff darüber „SKILL FREIGESCHALTET" und darunter die Taste, beides in 28 |
| Kurzfilm | ganzes Bild | 0, 0, 1920 × 1080 | nur beim neuen Angriff, alle anderen Anzeigen sind so lange aus (Kapitel 10) |
| Türprüfung | unten Mitte | Frage 460, 440, Antworten 560, 510, 800 × 140, Uhr bei y 662, Wasserwaage 760, 686, 400 × 34 | Antworten mit 1 bis 3 und Zeitbalken, die Frage schwebt über dem Türsteher. Die Krawatte schweigt so lange, ihr Hinweis kommt vor der ersten Frage (Kapitel 14) |
| Losreißen | unten Mitte | 780, 640, 360 × 78 | oben Taste und „Losreißen!" in 28, darunter der Balken, 360 × 28 bei y 690. Die Krawatte schweigt so lange (Kapitel 12) |
| Hinweis zum Benutzen | am Ziel | über dem angesehenen Ding | gelbe Taste, Handlung groß, darunter der Name, bei Zeugen das Auge. Das Ding selbst leuchtet dezent auf. Vor einem Gegner steht neben dem Zielpunkt nur Packen, alles andere steht schon unten |
| Tasten zur Lage | unten Mitte | ab 1126, untere Kante bei y 866, wächst nach oben | nur was zu den Grundtasten dazukommt und gerade etwas bewirkt: Trinken und Werfen mit etwas in der Hand, Wegschnippen. Beim Tragen Schwingen, Werfen, Loslassen |
| Grundtasten | unten Mitte | eine Zeile am unteren Rand, F1 klappt sie rechts zur vollen Liste auf | dauerhaft, was fast immer geht: Gehen, Umsehen, Rennen, Ausweichen, Schlagen, Treten, Pinkeln (gelb ab 50 % Harndrang), Beleidigen und F1. Was gerade nicht geht, etwa Pinkeln beim Tragen, fehlt so lange. Keine Taste steht zweimal im Bild. Sind die Tastennamen zu lang für das Bild, wird die Schrift kleiner |
| Wegweiser | in der Welt | über dem Ziel, außerhalb des Bildes ein Pfeil am Rand | Raute mit Metern für die Aufgabe, rote Winkel für Gegner, eigene Zeichen für Türen, Heilung und Waffen. Aus der Nähe fast durchsichtig. Zeichen und Pfeile weichen Anzeigen, Sprechblasen und einander aus |
| Namen | in der Welt | über dem Kopf | nur bis 7 m und wenn Fistus hinsieht, im Kampf und in Szenen aus |
| Aufgabe | oben links | 30, 30, bis 420 breit | was als Nächstes zu tun ist: der erste Satz in 25, alles Weitere in 19 darunter. Ein neues Ziel lässt den Rand kurz aufleuchten, ein Zähler nicht. Im Club mit Zähler: verschiedene Schandtaten und Wahnsinn bis Stufe 3 in Prozent, danach Tanzfläche, große Prügelei, Albrecht, Tür |
| Fremde Sprechblasen | über dem Kopf | höchstens 460 × 130 | Schrift 26, höchstens vier Zeilen (Kapitel 17) |
| Sprechblasen am Bildrand | links oder rechts | bei x 20 oder am rechten Rand, y 330 | nur für Sprecher hinter Fistus. Wer vor ihm steht, behält seine Blase, auch wenn der Kopf über dem Bild liegt |
| Karaoke-Zeile | unten Mitte | 410, 780, 1100 × 60 | nur auf der Schlussparty, ohne die übrigen Anzeigen. Fistus' Sätze hängen dort über seinem Kopf |
| Überspringen | unten rechts | 1440, 1000, 440 × 50 | in Szenen außer der Schlussparty und beim neuen Angriff, ab dem zweiten Sehen (Kapitel 16) |
| Messanzeige, Fehler in Wertedateien | oben links | 40, 40, 400 × 160 und 40, 210, 540 × 80 | nur in Testversionen |

- **Ebenen von hinten nach vorn:** Bildeffekte und roter Bogen, fremde Sprechblasen, Krawatte, feste Anzeigen, Hinweis zum Benutzen, Zielpunkt.
- **Hinweis zum Benutzen** steht rechts vom Gegenstand. Läge er dort auf einer anderen Anzeige, versucht er links, darunter und darüber, sonst steht er bei 700, 240. Er wechselt den Platz nur, wenn der alte verdeckt wird.
- **Sprechblasen, Marken und Pfeile** kennen alle belegten Flächen (`Hilfen.belegt()`, `Sprechblasen.belegt()`) und rücken auf dem kürzesten Weg daneben (`Flaechen.weiche_aus`). Wichtige Sprecher bekommen den Platz zuerst, der Zielpunkt bleibt frei.
- **Schließen sich aus:** Einführungstafeln gibt es nur im Hinterhof, Türprüfung nur in Zone 1, Wunsch und Dampf erst ab dem Amoklauf, Blondies Blase nur im Trip. Alle anderen Anzeigen können gleichzeitig da sein. Außer beim Zielpunkt überdecken sich ihre Rechtecke nicht. `test_anzeige.gd` prüft das mit vier Sprechern in 1920 × 1080, 1280 × 1024, 1920 × 1200, 1024 × 768, 2560 × 1080 und 3840 × 1080, dazu ob alles ganz im Bild liegt.

**Zustände für `--bogen=anzeigen`.** Zusammen zeigen sie jede Anzeige. Der Bogen hat 3840 × 2160 Pixel, vier Bilder je Reihe. Daneben speichert er jeden Zustand einzeln in 1920 × 1080 als `<pfad>_<name>.png`.

| Name | Lage | Zu sehen |
|---|---|---|
| `frisch` | Zone 1, Pegel 40, Leben 100, Stufe 1 | Porträt, rosige Leber, Glas, Punkte, Zielpunkt, Hinweis „Klauen" mit Auge am Kofferraum |
| `voll` | Zone 2, Pegel 110, Leben 60, Harndrang 100, Stufe 3 | Schaum und Taste daneben, rote Blase, schielendes Porträt, ×5, Wunsch, vier Einblendungen |
| `verletzt` | Zone 2, Pegel 45, Leben 15, Harndrang 60, Stufe 2 | zitternde Leber, blutendes Porträt, roter Bogen, eine Blase über dem Kopf, je eine am linken und rechten Rand |
| `boss` | Albrecht in Phase 2, Pegel 80, Leben 50 | Boss-Leiste mit Kerben, Spitze der Krawatte mit Kampfblase, Satz von Fistus |
| `wut` | Udo in Phase 1, Wut 100, Stufe 4 | Dampf, Amoklauf-Taste, Boss-Leiste |
| `krawatte` | Zone 2, Stufe 3, kein Kampf | aufgerichtete Krawatte mit ihrem längsten Hinweis, Wunsch |
| `tuer` | Türprüfung, Neigung 15° | Frage, drei Antworten, Zeitbalken, Wasserwaage |
| `rauswurf` | Rauswurf im Club | Losreißen bei 50 % |
| `tafel` | Hinterhof, Pegel 0 | Einführungstafel 4, leeres Glas |
| `titel` | Betreten von Zone 1 | Zonentitel |
| `mischung` | Zone 3, Stammtischphilosoph | Name im Mittelfeld |
| `idee` | Zone 4, Raserei, zum zweiten Mal gesehen | Kurzfilm, Überschrift, Name, Taste, Satz, Überspringen |
| `trip` | Udo in Phase 3, Wut 100 | Udos Leiste oben fast leer, Dampf, große Amoklauf-Taste, Blasen von Krawatte und Blondie |
| `party` | Schlussparty | Karaoke-Zeile mit Ball, sonst nichts |
| `test` | Zone 1, Testversion, zwei falsche Werte | Messanzeige und Fehlermeldung |

### Start und Hauptmenü (L-MENU-01 bis 03)

- **Warnhinweis:** schwarzer Bildschirm mit dem Text aus L-MENU-01. Beim ersten Start mit „Verstanden", danach 3 s.
- **Titelbild:** Danach steht Bild 1 bildschirmfüllend 1,8 s lang und blendet in 0,5 s ins Menü über, das darunter schon fertig ist.
- **Hauptmenü:** die Chill-Ecke als eigene kleine 3D-Szene. Fistus in Stufe 4 liegt regungslos mit offenen Augen auf dem Sofa, der Joint qualmt, überall liegt Zeug, dahinter die Party mit bunten Lichtern, darüber das Logo. Alle 16–24 s ein Rülpser oder ein zuckendes Auge, eine Fliege krabbelt über sein Gesicht. Die Kamera wiegt sich um 2 cm.
- „Weitersaufen" erscheint nur mit Spielstand, mit einem Stand aus dem freien Spiel heißt es „Weiterfeiern". „Lizenzen" öffnet `lizenzseite.gd` mit `texte/lizenzen.txt`. „Neu anfangen" fragt dann nach: „Dann ist alles weg. Wie gestern." „Nach Hause gehen" beendet das Spiel.
- **Zone aussuchen (L-MENU-09):** erscheint nach dem ersten gesehenen Ende. Vier Bilder mit den Namen der Zonen. Fistus startet dort mit allen Angriffen bis zum Packen, ab Zone 3 mit dem Messer, und in der passenden Stufe. Liegt ein Spielstand da, fragt das Menü vorher nach. Mit einem Stand aus dem freien Spiel ist es nur ein Sprung an den Ort. Esc führt zurück.
- **Bedienung:** Maus, Pfeiltasten, Eingabe und Esc funktionieren in allen Menüs immer, unabhängig von der Belegung.

### Übersichtskarte (L-DARST-07)

- **Bierdeckel** (`skripte/fistus/karte.gd`): Fistus hält ihn mit der rechten Hand vors Gesicht, 0,40 m breit, 0,43 m vor der Kamera. Er wippt beim Gehen und schwankt im Rausch. Gehen, Rennen und Umsehen gehen weiter. Jede Handlung mit der Hand, ein Treffer, ein Kampf, eine Szene und die Türprüfung stecken ihn weg. Im Kampf lässt er sich nicht hervorziehen, dann steht „Erst hauen, dann Karten lesen" da. Solange er offen ist, sind Wegweiser aus.
- **Zeichnung** (`skripte/anzeige/kartenbild.gd`, 1200 × 960, alle 0,2 s neu): kommt ganz aus dem `Grundriss`, den `Bau` beim Aufbau der Zone füllt. Räume, Wände mit Lücken an den Türen, Treppen mit Pfeil nach oben, Marken wie Theke und Wahrzeichen. Norden ist −z.
- **Unbekanntes** bleibt leer. Ein Raum steht auf der Karte, sobald Fistus ihn betreten hat. An Türen zu unbekannten Räumen steht ein rotes Fragezeichen.
- **Stockwerke:** Das eigene ist ausgemalt, andere sind gestrichelt, hinter dem Namen steht ▲ oder ▼. Dasselbe gilt für das Ziel.
- **Zeichen:** roter Pfeil „ICH" mit Blickrichtung, rotes Kreuz im Kreis „DA HIN" am Ziel der Zone, auch wenn der Raum unbekannt ist. Namen weichen einander und den Zeichen aus.
- **Entdeckungen:** Kommt Fistus nah genug, meldet die Anzeige „Entdeckt (2 von 9): …". Auf der Karte steht eine goldene Nummer, die letzten vier Namen stehen darunter.
- **Gespeichert** wird unter `dauerhaft`: `karte` je Haus die Namen der Räume (Bühne und Club sind ein Haus), `entdeckt` die Funde. Beides bleibt nach einer Niederlage. Ein Spielstand ohne diese Felder lädt mit leerer Karte.

### Pausenmenü (L-MENU-04)

Esc hält das Spiel an, auch wenn das Fenster den Fokus verliert, beim Laden gleich danach. Nur dann ist der Mauszeiger zu sehen. Im laufenden Spiel prüft `Spiel` in jedem Bild, ob die Maus gefangen ist, und fängt sie sonst wieder ein. Hat das Fenster den Fokus verloren, wird die Maus sofort frei, auch auf dem Ladebildschirm, und es öffnet sich immer das Pausenmenü, auch mitten in einem Film. Meldet das System den Wechsel nicht, merkt `Spiel` es nach 0,3 s selbst. Der Klick, der das Fenster wieder nach vorn holt, löst nichts aus (250 ms). Lässt das System die Maus los, ohne es zu melden, steht sie nicht mehr in der Fenstermitte: Zweimal hintereinander weit daneben, und sie wird einmal neu gefangen, ebenso nach jedem Wechsel der Bildart. Filme zeigen den Zeiger nie, auch nicht der zur Eröffnung. „Zone neu starten" und „Aufgeben" fragen nach.

Rechts neben der Liste liegt ein Bierdeckel (`Pausenzettel`) mit Zone, Ziel, Punkten, Arten von Unfug, Stufe des Wahnsinns und allen Angriffen samt Taste. Was Fistus noch nicht kann, steht blass mit einem Hinweis darunter, wie er darauf kommt. Der aktuelle Wunsch der Krawatte kommt mit Meilenstein 7 dazu. Hände, Krawatte und Anzeigen sind so lange unsichtbar.

### Einstellungen (L-MENU-05, L-MENU-07)

| Punkt | Bereich | Standard |
|---|---|---|
| Musik, Geräusche | 0–100 %, beim Loslassen ein Probeton | 80 % |
| Mausempfindlichkeit | 0,2–3,0 | 1,0 |
| Rennen | halten oder umschalten | halten |
| Tastenbelegung | alle Aktionen aus Kapitel 7 | siehe dort |
| Grafikstufe | Niedrig, Mittel, Hoch | Mittel |
| Auflösung | die des Monitors und alle kleineren aus 3840 × 2160, 2560 × 1440, 1920 × 1080, 1600 × 900, 1280 × 720 | die des Monitors |
| Bild | Vollbild, maximiertes Fenster mit Taskleiste, Fenster. F11 wechselt zwischen Vollbild und dem zuletzt benutzten Fenster | Vollbild |

Die Punkte stehen in drei Gruppen: Ton, Steuerung, Bild. Änderungen gelten sofort und werden beim Verlassen gespeichert.

**Auflösung:** Im Fenster ist sie die Fenstergröße, höchstens so groß, dass es mit Rahmen neben die Taskleiste passt (`Einstellungen.passe_ins`). Sonst ragt das Bild rechts und unten aus dem Monitor. Im Vollbild stellt Godot den Monitor nie um ([Doku](https://docs.godotengine.org/en/4.8/classes/class_displayserver.html)). Dort wird nur das 3D-Bild kleiner gerechnet, Anzeigen und Texte bleiben scharf: `scaling_3d_scale` = Höhe der Auflösung ÷ Höhe des Monitors × Wert der Grafikstufe. Die Rechnung ist eine reine Funktion und wird ohne Fenster getestet, das Umschalten selbst mit `xvfb-run`.

| Risiko | Lösung |
|---|---|
| Taste ist schon vergeben | Beide Aktionen tauschen, Hinweis „Getauscht mit Treten" |
| Aktion ohne Taste | nicht möglich, es gibt kein Löschen, nur Ändern |
| F11, Windows-Taste, Druck, Alt+Tab gewählt | werden abgelehnt mit „Die gehört nicht dir" |
| Aus Versehen „Taste drücken" gestartet | Esc oder 8 s warten bricht ab |
| Völlig verstellt | „Standardbelegung wiederherstellen" mit Rückfrage, betrifft nur Tasten |
| Andere Tastaturen | gespeichert wird die Lage der Taste, angezeigt die Beschriftung (`DisplayServer.keyboard_get_label_from_physical`). Ohne Fenster (`--headless`) geht das nicht, Tests nehmen dort die Lage |
| Tafeln und Hinweise nennen alte Tasten | Texte lesen immer die aktuelle Belegung (Kapitel 6) |
| Mausrad auf einer Aktion zum Halten | wird für Gehen, Rennen, Ausweichen, Schlagen, Benutzen und Pinkeln abgelehnt |
| Fünfmal Umschalt öffnet unter Windows die Einrastfunktion | „Rennen: umschalten" oder andere Taste, die Krawatte weist einmal darauf hin |
| Neue Version bringt neue Aktionen | fehlende bekommen den Standard. Ist deren Taste belegt, die erste freie aus B, N, M, J, L, U, I, O, P |
| Datei beschädigt oder Unsinn darin | Standard laden, alte Datei in `einstellungen.alt` umbenennen, Spiel startet normal |
| Auflösung passt nicht, Bild bleibt schwarz | kann nicht vorkommen, der Monitor wird nie umgestellt |
| Kleinerer Monitor angeschlossen | Auflösung wird beim Start auf den Monitor begrenzt |
| Lautstärke versehentlich 0 oder zu laut | Regler einzeln, Begrenzer auf der Summe |

### Laden und Speichern (L-ALLG-04, L-ZONE-06, L-MENU-08)

- **Ladebildschirm:** Vor einer Zone steht ihr Bild (`bilder/laden_1.jpg` bis `_4`, aus `quellen/zonenbilder.gd`, nach jeder Änderung am Grundriss neu), darauf ein Bierglas, das sich mit dem Fortschritt füllt, der Name der Zone, ein zufälliger Spruch und ein Tipp zur Zone (Kapitel 22). Ohne Zone nur Glas und Spruch. Geladen wird mit `ResourceLoader.load_threaded_request`.
- Alles liegt in `user://`, also unter `%APPDATA%\Godot\app_userdata\Fistus Fest`.

| Datei | Inhalt | Geschrieben |
|---|---|---|
| `spielstand.json` | Version, Zone, Punkte, Statistik, Anzahl der Taten je Schwerpunkt (Kapitel 18), erfüllte Wünsche und schon erledigte, die noch nicht an der Reihe waren, samt Zahl der nach dem Lied Gefragten, Kleidung, Flecken, verletzte und tote Figuren mit Namen, Zerstörtes, Merker (geschmuggelt oder Türsteher besiegt, Prügelei gewonnen, Shake weg, letzter Zwischenspeicher mit einer Zahl dazu), Liste der Fotos | beim Betreten einer Zone, an jedem Zwischenspeicher und nach der großen Prügelei |
| – Abschnitt „dauerhaft" darin | Wahnsinn, gelernte Angriffe, Messer, Pflicht-Bier getrunken, große Prügelei ausgelöst, schon begangene Arten von Schandtaten, auch die im Club, Niederlagen je Boss und in der großen Prügelei, schon gegebene Hinweise der Krawatte | sofort bei jeder Änderung, höchstens alle 2 s |
| `fotos/` | Kandidaten für die Partyfotos | mit dem Spielstand |
| `einstellungen.cfg` | Kapitel 19 | beim Verlassen des Menüs |
| `gesehen.json` | gesehene Szenen, bestätigter Warnhinweis | sofort |

- Geschrieben wird erst eine neue Datei, dann wird umbenannt. Die vorige bleibt als `.alt` liegen. Ist der Spielstand kaputt, wird `.alt` geladen. Geht auch das nicht, verhält sich das Spiel wie ohne Spielstand.
- Passt der Spielstand nicht mehr zur Version, steht im Menü: „Alter Spielstand passt nicht mehr. Neu anfangen."
- **Niederlage und „Zone neu starten"** laden den letzten Stand, übernehmen aber den Abschnitt „dauerhaft". Startwerte stehen in Kapitel 8. Mit Zwischenspeicher geht es dort weiter. Namenlose Gäste, Beute und Gegner sind frisch. Zerstörtes, Kleidung, Flecken und Figuren mit Namen sind wie im Stand.
- **Freies Spiel:** Der Abschnitt „merker" bekommt `fest` (Phase des Endes), `tuer` und `frei` (Ort, Blick, Pegel, Leben, Drang, Hand, Mund, Zeit), geschrieben alle 6 s und an jeder Tür.
- Spielstand und Fotos dürfen in die Steam-Cloud, Einstellungen nicht (Kapitel 5).

**Ruf (L-HUMOR-08) im Spielstand:**

- `merker.ruf`: je Zone die gezählten Taten (`"1": {"dixi": 1}`), unter `gesagt` die schon gezeigten Sätze und Geschenke. Fällt bei einer Niederlage mit auf den letzten Stand zurück.
- `dauerhaft.ruf_erledigt`: Rächer, die schon dran waren.

## 20. Musik und Ton

### Aufbau

- **Audiobusse:** Summe mit Begrenzer (−1 dB), darunter Musik, Geräusche, Stimmen und Umgebung. Der Regler „Geräusche" steuert die letzten drei. Damit nichts schrill klingt, sinken dort die Höhen ab 3,5 kHz (Stimmen ab 5,5 kHz) auf 45 %, über 9 kHz bleibt fast nichts, und reine Töne liegen unter 2,5 kHz (`werte/ton.cfg`, `[hoehen]`). Substanzen und Wahnsinn wirken als Effekte auf Musik und Umgebung (Tiefpass, Hall, Tonhöhe, Verzerrung).
- Spricht ein Boss oder kommt eine Durchsage, wird die Musik 6 dB leiser.
- Geräusche in der Welt sind räumlich (`AudioStreamPlayer3D`), höchstens 32 gleichzeitig. Häufige Geräusche haben mindestens drei Fassungen und ±6 % Tonhöhe.
- **Hörweite** (`max_distance`): Stimmen und Geräusche 20 m, Zerstörung, Feuer, Pyrotechnik und Menge 40 m, Flüstern 3 m, der Kombi 5 m. Überall gleich laut sind Fistus, die Krawatte, der Riesenkopf, Udos Durchsagen im Club und der Ton der Szenen. Durchsagen werden je Raum wie die Musik gedämpft.
- **Raum:** Draußen und im Raucherhof klingt die Clubmusik nur als Bass (Tiefpass 120 und 400 Hz), auf den Klos und im Backstage gedämpft (800 Hz). Am Notausgang im Hinterhof ist der Bass bis 4 m Abstand 6 dB lauter.
- **Kombi auf dem Parkplatz:** Seine Anlage spielt keine eigene Musik. Auf jedem Schlag des Technos scheppern nur loses Blech und Lautsprechergitter (`kombi_scheppern`), am Kofferraum laut, ab 5 m stumm. Den Takt gibt die Abspielposition der Musik vor.
- **Format der eigenen Dateien:** 44.100 Hz, Musik Stereo als OGG, Geräusche und Stimmen Mono als WAV mit 16 Bit und Spitze −1 dB. Lautheit der Musikdateien −16 LUFS, Suchmusik −26, Refrain und Can-Can −14, gemessen mit dem Filter `ebur128` von ffmpeg.
- **Startwerte der Gruppen in `ton.cfg`:** Kampf und Szenen 0 dB, Einrichtung −3, Stimmen −4, Menge −6, Trinken, Wahnsinn und Menü −8, Körper −10, Umgebung −18. Abgestimmt wird nach Gehör.

### Musikstücke (L-MUSIK-01 bis 03, L-STORY-02, L-MESSER-04)

| Stück | Wo | Tempo | Länge | Aufbau |
|---|---|---|---|---|
| Zappeltechno | Menü (gedämpft), Zone 1 (nur Bass), Zone 2 | 132 | 64 Takte, 116,4 s, Schleife | gerade Bassdrum, ein Basston, alle 16 Takte kommt genau ein Geräusch dazu, absichtlich eintönig |
| Zappeltechno, Kampf | Kämpfe in Zone 2 | 144 | 64 Takte, 106,7 s, Schleife | dieselben Takte, schneller. Überblendung am Taktanfang in 0,5 s |
| Zappeltechno, Schlägerei | große Prügelei, Albrecht | 150 | 64 Takte, 102,4 s, Schleife | zusätzliche Snare, verzerrter Bass |
| Fahrstuhl-Jazz | Zone 3, dazu der Techno durch die Wand | 92 | 32 Takte, 83,5 s, Schleife | billige Orgel, Besen-Schlagzeug, Bass |
| „Udo über Udo" | Zone 4, Phase 1 und 2 | 140 | 48 Takte, 82,3 s, Schleife | Trance mit Fanfaren, Chorflächen und künstlichem Applaus nach jeder Wiederholung |
| Trip | Phase 3 | wechselt 90–150 | 32 Takte, 66,4 s, Schleife | „Udo über Udo" in Stücke geschnitten, rückwärts und verstimmt |
| Suchmusik | Messer-Szene bis zum fünften Griff | 72 | 4 Takte, 13,3 s, Schleife | leise Synthesizerfläche in Es-Dur |
| Refrain | Messer-Szene | 72 | 4 Takte, 13,3 s | siehe unten |
| Can-Can | Schlussparty. Danach als Schleife im Schlussgag, in der Endabrechnung und im Abspann | 120 | 60 s, Schleife 48 s | siehe unten |

Dateien in `musik/` in dieser Reihenfolge: `techno`, `techno_kampf`, `techno_schlaegerei`, `jazz`, `ingo`, `trip`, `suche`, `refrain`, `cancan`, dazu `cancan_schleife` (Sekunde 4 bis 52), alle als `.ogg`. Schleifen schaltet das Spiel beim Laden ein (`AudioStreamOggVorbis.loop`, bei WAV `loop_mode` und `loop_end`).

- **Rückwärts:** Godot spielt OGG nur vorwärts. Für die Erscheinung „Musik verzerrt" (Kapitel 13) gibt es deshalb `techno_rueckwaerts` (Takt 49–50), `jazz_rueckwaerts` (Takt 1–2) und `ingo_rueckwaerts` (Takt 33–34). Sie laufen von Sekunde 2,5 bis 3,5 der Erscheinung, im Kampf mit `pitch_scale` 1,09 (144) oder 1,14 (150).
- **Nahtlose Schleife:** Die Länge wird auf ganze Abtastwerte gerundet, jeder Ton ab Anfang des Stücks gerechnet. Was am Ende noch ausklingt, wird am Anfang dazugemischt.
- **Tempowechsel:** Das neue Stück beginnt beim selben Takt wie das alte (Takt = Abspielposition ÷ 240 × Tempo).
- Nach dem Fall des Lautsprecherturms läuft die Musik durch Verzerrung und einen Mittenfilter, bis die Schlussparty beginnt. Der Can-Can steckt in keinem anderen Stück, auch nicht als Andeutung.

**Schreibweise der Noten in diesem Kapitel:** international (B = deutsches H, Bb = deutsches B), C4 ist das eingestrichene C mit 261,6 Hz. Achtel ohne Zeichen, Viertel mit `-`, Halbe mit `--`, `r` ist eine Pause. Alle Stücke außer dem Can-Can stehen im 4/4-Takt.

### Zappeltechno

A-Moll, 64 Takte nur Am, einziger Basston A1 (55 Hz). Ein Zeichen ist ein Sechzehntel, `X` und `x` klingen, `X` ist betont. Jeder Takt ist gleich, nur der Quietscher wiederholt sich alle vier.

```
Bassdrum       X...X...X...X...
Basston        .xxx.xxx.xxx.xxx
Hi-Hat         ..x...x...x...x.
Klatschen      ....x.......x...
Snare          ....x.......x..x    nur Schlägerei, ab Takt 1

Quietscher, Motiv von 4 Takten, viermal
A4 r A4 r r A4 r r | A4 r A4 r r A4 r r | A4 r A4 r r A4 r r | A4 r A4 r C5 r E5 r |
```

| Takte | Neu dazu | Klang |
|---|---|---|
| 1–16 | Bassdrum und Basston | Bassdrum: Sinus fällt in 60 ms von 160 auf 48 Hz, klingt in 250 ms aus, vorn ein Klick von 5 ms. Bass: Sägezahn, Tiefpass 300 Hz, 90 ms je Ton |
| 17–32 | Hi-Hat | Rauschen über 7 kHz, 50 ms |
| 33–48 | Klatschen | drei Rauschstöße zwischen 1 und 3 kHz im Abstand von 12 ms, zusammen 150 ms |
| 49–64 | Quietscher | wie eine Turnschuhsohle auf Fliesen: Sinus, der in 120 ms um einen Halbton nach oben rutscht, 3 % Verstimmung zwischen links und rechts |

Einmal Dazugekommenes bleibt bis Takt 64. In der Schleife fängt es wieder bei der Bassdrum an. Kein Aufbau, kein Aussetzer, keine Melodie sonst. In der Eröffnung und beim Betreten des Clubs startet das Stück bei Takt 49. In der Schlägerei läuft der Bass durch eine Verzerrung (`tanh`, Pegel ×4), dazu kommt die Snare: Rauschen über 1 kHz und ein Ton mit 190 Hz, 120 ms.

### Fahrstuhl-Jazz

F-Dur, Form A A B A zu je 8 Takten. Achtel mit Swing (lang zu kurz 2 : 1).

```
A, Takt 1–8, 9–16, 25–32
F6  | D7   | Gm7 | C7 | Am7 | D7 | Gm7 C7 | F6 |
B, Takt 17–24
Bb6 | Bbm6 | Am7 | D7 | G7  | G7 | Gm7    | C7 |

Motiv, 4 Takte auf F6 | D7 | Gm7 | C7
A4- r C5 D5- A4- | F#4- r A4 D5-- | Bb4- r D5 F5- D5- | E5- C5 Bb4 G4-- |
```

| Takte | Orgel | Bass | Besen |
|---|---|---|---|
| 1–8 | Takt 1–4 Motiv, 5–8 nur Akkorde | Halbe: Grundton, Quinte | Wischen auf jedem Viertel, Tupfer auf 2 und 4 |
| 9–16 | wie 1–8, Motiv eine Oktave höher | wie oben | wie oben |
| 17–24 | nur gehaltene Akkorde, leiser | Viertel: Grundton, Terz, Quinte, Terz | dazu das Becken auf jedem Viertel |
| 25–32 | wie 1–8 | wie oben | wie oben |

- Akkorde kurz auf 2 und 4, zwischen F3 und D5. Bass zwischen E2 und C4. In Takt 7 und 15 wechselt der Akkord auf dem dritten Schlag.
- **Billig klingt es so:** Orgel aus drei Sinustönen (Grundton, Oktave, Duodezime mit 1 : 0,5 : 0,3), Vibrato 6 Hz mit ±15 Cent, kein Anschlag, alles fast mono und auf 120 bis 5.000 Hz begrenzt wie aus einem Deckenlautsprecher. Bass: Dreieckwelle, klingt in 400 ms aus. Besen: Rauschen von 2 bis 8 kHz, Wischen 200 ms, Tupfer 50 ms. Becken: Rauschen über 6 kHz, 300 ms.

### „Udo über Udo"

Deutsches B-Dur, 48 Takte = sechsmal dieselben 8 Takte.

```
Akkorde   Bb | F | Gm | Eb | Bb | F | Eb | F |

Motiv, Takt 1–4
F5 r D5 F5 Bb5-- | F5 r C5 G5 A5-- | D5 r G5 Eb5 Bb5-- | Eb5- C5- G5--  |
Antwort, Takt 5–8
F5 r D5 F5 Bb5-- | F5 r C5 G5 A5-- | G5 r Eb5 F5 Bb5-- | F5- Bb5- A5--  |
```

| Takte | Aufbau |
|---|---|
| 1–8 | Fanfare: Motiv und Antwort in Blechbläsern über der Chorfläche, Pauke auf der Eins, in Takt 7 und 8 Trommelwirbel |
| 9–16 | Bassdrum auf jedem Viertel, Bass mit dem Grundton auf den Achteln dazwischen, Chor. Keine Melodie |
| 17–24 | dazu Motiv und Antwort im Trance-Lead, Klatschen auf 2 und 4 |
| 25–32 | Pause der Trommeln: Chor allein, eine Oktave höher, Rauschen schwillt über 8 Takte an |
| 33–40 | alles zusammen, Motiv und Antwort in Lead und Blechbläsern in Oktaven, Pauken auf 1 und 3 |
| 41–48 | wie davor, dazu Becken am Anfang jedes Takts. Takt 48 endet auf Schlag 3 mit einem Tusch |

- **Klang:** Blechbläser aus zwei Sägezähnen mit 40 ms Anstieg, Lead aus sieben um bis zu ±12 Cent verstimmten Sägezähnen, Chor auf „a" ohne Wort aus der Formant-Synthese der Stimmen, Hall 3 s.
- **Künstlicher Applaus:** beginnt mit Takt 47, läuft über das Ende der Schleife hinweg und bricht nach 7 s am Anfang von Takt 3 abrupt ab. Es ist hörbar immer dieselbe Sekunde Klatschen, siebenmal aneinandergehängt. Beim ersten Durchlauf klatscht es dadurch schon in den ersten Ton hinein.
- Das Schlagzeug ist der Trommler auf der Bühne, er bekommt keine eigene Datei.

### Trip und Suchmusik

| Trip, Takte | Tempo | Woher | Verändert |
|---|---|---|---|
| 1–8 | 90 | „Udo über Udo", Takt 1–8 | rückwärts, 50 Cent tiefer |
| 9–16 | 150 | Takt 17–24 | 16 halbe Takte in gemischter Reihenfolge, jeder vierte wiederholt den davor |
| 17–24 | 110 | Takt 25–32 | rückwärts, 30 Cent höher, leiert um ±3 % mit 0,4 Hz |
| 25–32 | 130 | Takt 33–40 | vorwärts, linker Kanal 40 Cent tiefer als der rechte, letzter Takt bleibt hängen (ein Achtel, achtmal) |

**Suchmusik:** `Eb | Ab/Eb | Eb | Ab/Eb |` als gehaltene Fläche mit Eb3 als tiefstem Ton, 2 s Anstieg, Tiefpass 900 Hz. Keine Trommeln, keine Melodie, damit der Refrain überrascht.

### Der Can-Can

Hauptthema und Zwischenteil aus dem „Galop infernal", Jacques Offenbach (1819–1880), gemeinfrei. Noten mit [flutetunes.com](https://www.flutetunes.com/tunes.php?id=69) abgeglichen, nur der letzte Takt des Zwischenteils ist vereinfacht. 2/4-Takt.

```
Hauptthema in G, 16 Takte
G4--      | A4 C5 B4 A4 | D5- D5-     | D5 E5 B4 C5 | A4- A4- | A4 C5 B4 A4 | G4 G5 F#5 E5 | D5 C5 B4 A4 |
G4--      | A4 C5 B4 A4 | D5- D5-     | D5 E5 B4 C5 | A4- A4- | A4 C5 B4 A4 | G4 D5 A4 B4  | G4-- |

Zwischenteil in D, 16 Takte
F#6- D6-  | B5- A5- | A5 E5 F#5 G5  | F#5 E5 D5-  | F#6- D6-  | B5- A5- | G#5 A5 B5 C#6 | E6 D6 D6- |
F#6- D6-  | B5- A5- | A5 E5 F#5 G5  | F#5 E5 D5-  | F#6- D6-  | B5- A5- | G#5 A5 B5 C#6 | D6 A5 D6- |

Akkorde je Takt, bei zweien wechselt es auf dem zweiten Schlag (eigener Begleitsatz, gegen die Noten geprüft)
Hauptthema:   G | D7  | G  | G | D7 | D7  | G  | D7 | G | D7  | G  | G | D7 | D7  | G D7 | G |
Zwischenteil: D | G D | A7 | D | D  | G D | A7 | D  | D | G D | A7 | D | D  | G D | A7   | D |
```

| Zeit | Teil | Klang |
|---|---|---|
| 0–4 s | Auftakt, Trommelwirbel | Knistern der Platte geht in volle Breite über |
| 4–20 s | Hauptthema | Computerspiel-Lead (Rechteckwelle), gerade Bassdrum, hüpfender Bass auf den Achteln, Klatschen auf 2 und 4 |
| 20–36 s | Zwischenteil | breite Synthesizerfläche, Lead eine Oktave tiefer |
| 36–52 s | Hauptthema | zwei Leads in Oktaven, grölende Menge, Party-Rufe |
| 52–60 s | Schluss | letzte vier Takte wiederholt, Beckenschlag |

**Fistus' Liedwunsch** vorher ist immer ein verständlicher, eingesprochener Satz. Sinnlose Silben auf schiefen Tönen gibt es seit 0.2.10 nirgends mehr.

### Der Refrain der Ballade

- Eigene Melodie, bewusst in Dur und ohne Bezug zum Lied des Vorbilds: andere Tonart, andere Akkorde, anderer Rhythmus. Kein Gesang.
- Klang: breite Fläche, glockiges E-Piano, Schlagzeug mit abgeschnittenem Hall auf 2 und 4, Lead mit viel Vibrato, tiefe Trommeln beim Einsatz.
- Es-Dur (E♭), 4/4, Dauer in Schlägen: Akkorde E♭ | B♭/D | Cm | A♭6–B♭. Lead: G4 (1½), B♭4 (½), E♭5 (2) | D5 (1½), C5 (½), F5 (2) | C5 (1), E♭5 (1), G5 (2) | F5 (1½), E♭5 (½), D5 (2, wird vom Kratzen abgeschnitten).

### Prüfung der eigenen Melodien (L-MESSER-04, L-MUSIK-03)

1. **Rechnen:** `python3 quellen/musik.py --pruefen` meldet Fehler, wenn ein Takt nicht voll ist, eine Note auf Schlag 1 oder 3 nicht zum Akkord gehört oder ein Motiv fünf aufeinanderfolgende Noten mit denselben Tonschritten wie der Can-Can hat, auch in anderer Tonart.
2. **Suchen:** in zwei frei zugänglichen Suchen nach Tonfolgen, siehe unten. Geprüft werden Refrain, Motiv des Jazz, Motiv und Antwort von „Udo über Udo".
3. **Hören:** das Lied aus dem in L-MESSER-04 verlinkten Meme und gleich danach den Refrain abspielen. In keinem Takt dürfen Tonfolge und Rhythmus zugleich übereinstimmen. Neuere Popmusik fehlt in den Suchen teilweise, dieser Schritt entfällt deshalb nie.

| Suche | So geht es | Bestanden, wenn |
|---|---|---|
| [RISM Online](https://rism.online/search?mode=incipits), rund 2,6 Millionen Notenanfänge, vor allem ältere Musik. Findet die Tonfolge in jeder Tonart, Notenlängen zählen nicht ([Anleitung](https://rism.online/docs/api/incipit-search/)) | jede Folge von acht Noten einzeln, also Note 1–8, 2–9 und so weiter, Pausen weglassen. `https://rism.online/search?mode=incipits&n=<Folge>` mit der Kopfzeile `Accept: application/ld+json` liefert die Trefferzahl als `totalItems`. Vor jeder Note steht `'` für Oktave 4 oder `''` für Oktave 5, dann `x` für ♯, `b` für ♭ und `n` für aufgelöst. Refrain, Note 1–8: `'G'bB''bE''D''C''F''C''bE` | jede Folge 0 Treffer hat. Zur Kontrolle muss `'G'D'G'D'G'D'G'B''D` (Mozart, „Kleine Nachtmusik") Treffer bringen |
| [Musipedia](https://www.musipedia.org) ([Beschreibung](https://en.wikipedia.org/wiki/Musipedia)), findet auch Ähnliches. Von Hand im Browser, für Skripte gesperrt | auf der Klaviatur spielen. Geht sie nicht, das Auf und Ab eingeben (U höher, D tiefer): Refrain `UUDDUDUUDDD`, Jazz `UUDDUUDUUDUDDD`, „Udo über Udo" Takt 1–4 `DUUDDUUDUDUDDU` | keiner der ersten zehn Treffer acht aufeinanderfolgende Noten mit denselben Tonschritten hat |

Jede Suche bekommt eine Zeile in `quellen/melodien.txt`: Datum, Stück, Suche, Eingabe, Ergebnis. Erste Einträge: Am 22.12.2026 hatten bei RISM alle Folgen der drei Stücke 0 Treffer, die Kontrolle 95. Bei einem Treffer ändert sich eine Note der gefundenen Folge innerhalb des Akkords, danach beginnt die Prüfung von vorn. Ist eine Suche nicht mehr erreichbar, tritt eine andere Suche nach Tonfolge an ihre Stelle.

### Stimmen (L-DARST-03)

**Gesprochene Sätze**

- Jeder Satz, der im Spiel vorkommt, ist eingesprochen: `ton/sprache/<Stimme>/<Kennzahl>.ogg`, die Kennzahl sind die ersten zwölf Stellen der MD5-Summe des Satzes aus `texte/deutsch.txt`. Ändert sich ein Satz, fehlt die Aufnahme, und `test_sprecher` meldet es.
- `skripte/kern/sprecher.gd` legt fest, welche Figur welche Stimme hat und welche Abschnitte jede Stimme spricht. Gäste derselben Art teilen sich Stimmen, je Modell bis zu 5 % höher oder tiefer. Abschnitte, die erst in späteren Meilensteinen vorkommen, werden dann eingesprochen.
- `quellen/sprecher.py` spricht neue Sätze mit den Vorlagen aus `quellen/stimmen/` ein. Die Vorlagen sind frei erfunden, keine gehört einer echten Person.
- Fistus lallt nur in der Blase, die Aufnahme bleibt klar und wird ab 60 % Pegel 6 % langsamer. GROSS geschriebene Sätze sind 4 dB lauter.
- Fehlt eine Aufnahme, spielt das Spiel das Gebrabbel aus dem nächsten Abschnitt.

| Stimme | Wer | Herkunft | Wesen | So klingt es |
|---|---|---|---|---|
| `fistus` | Fistus, Ende dreißig | Ruhrgebiet | Schnorrer ohne Scham, hält jeden für seinen besten Kumpel, immer einen Hintergedanken | rau, tief, verraucht, angeschlagen fröhlich, ein dreckiges Kichern unter den Worten, schludrig, aber jedes Wort zu verstehen |
| `spitzer` | Spitzer, um siebzig | süddeutsch, fast wienerisch | grantelt seit vierzig Jahren hinter derselben Theke, darunter ein warmes Herz | heiser und trocken, knurrt, kurzatmig, rollt das R |
| `jannik` | Jannik, zwei Meter | Norddeutschland | gutmütig, langsam im Kopf, macht, was auf der Liste steht | sehr tief, eintönig, träge, lange Pausen |
| `kai` | Kai, Ende zwanzig | Berlin | klein, dürr, riesiges Ego, fühlt sich ständig beleidigt | scharf, nasal, bellt schnell, die Stimme kippt nach oben |
| `albrecht` | Albrecht, vierziger | Rheinland | Muttersöhnchen im Körper eines Schranks, zärtlich und gerade deshalb unheimlich | sehr tief, breit, langsam, singender Tonfall, hörbarer Atem |
| `security`, `security_frau` | Security und Löscher | leichter Akzent aus dem Osten / von hier | dienstlich, ohne Humor / unbeeindruckt wie eine Gefängniswärterin | fest, tief, knappe Sätze / tief, trocken, rauchig, spöttisch |
| `winge` | Winge, Mitte fünfzig | Bayern | gemütlicher Wurstverkäufer, selbst sein bester Kunde | rund, kehlig, leicht angeschickert, gluckst |
| `udo` | DJ Udo, Mitte vierzig | Mallorca-Schlagerbühne | eitel, redet von sich in der dritten Person, schnell gekränkt | salbungsvoller Radiobariton, zieht die Selbstlaute, hörbares Grinsen |
| `holger` | Holger, vierziger | hochdeutsch | Tourmanager vor dem Nervenzusammenbruch | dünn, gepresst, atemlos, sehr schnell, überschlägt sich |
| `roadie` | Roadies | Ruhrgebiet | hat seit acht Jahren Pause verdient, genervt von jedem Kabel | rau, trocken, brummelt, seufzt |
| `raucher` | Harry, Mitte fünfzig | egal, längst vergessen | freundlich verstrahlt, verliert mitten im Satz den Faden | gebrochen, heiser, fast geflüstert, schleppend |
| `leopold` | Leopold von Schnöselburg | Hamburger Elbvororte | Sohn von Beruf, schaut auf alle herab, jammert, sobald es ernst wird | glatt, nasal, gelangweilt gedehnt |
| `bernd` | Bio-Bernd, Ende dreißig | schwäbisch gefärbt | überverständnisvoll wie im Stuhlkreis, passiv-aggressiv | samtig, gehaucht, sehr langsam, der Satz geht hinten hoch |
| `greta` | Greta Grün, Ende zwanzig | Schweden | kämpft für das Klima und gegen jeden Eiswürfel | fest, laut, empört, schwedische Satzmelodie |
| `vivi` | Vivi, Ende zwanzig | Internet | aufgedreht, solange die Kamera läuft, danach eiskalt | hell, hoch, schnell, knarrt am Satzende |
| `till` | Till, Anfang dreißig | Berliner Gründerszene | trägt keine Socken und hält das für eine Vision | samtig, selbstzufrieden, leicht bekifft, Kunstpausen |
| `maria` | Maria, Ende zwanzig | Rheinland | Fistus' chaotische beste Freundin, durch nichts zu erschüttern | warm, leicht rauchig, lacht beim Reden |
| `blondie` | Blondie, das Messer | hochdeutsch | einfühlsam wie eine Lebensberaterin, mit Hang zum Zustechen | tief, warm, ruhig, atmet zwischen den Sätzen |
| `mann_1` | Meckerer, Gast im Hawaiihemd | Hessen | kleinlich, rechnet jedes verschüttete Bier vor | nasal, entrüstet, angeheitert |
| `mann_2` | Schläger | Ruhrgebiet | sucht Streit und findet ihn | tief, laut, knurrt, dreckiges Lachen |
| `mann_3` | Ängstliche, Mann im Dixi, Garderobier | hochdeutsch | entschuldigt sich, bevor etwas passiert | hoch, dünn, zittert, schluckt |
| `mann_4` | Meckerer, Maurice | Sachsen | Besserwisser mit erhobenem Zeigefinger | klar, spitz, belehrend |
| `frau_1` | Meckerinnen | München | schick, schnell genervt | hell, schnippisch, hörbares Augenrollen |
| `frau_2` | Schlägerinnen, das Pärchen | Berlin | Motorradfahrerin, fürchtet nichts | tief, rau, laut, frech |
| `frau_3` | Ängstliche Frauen | hochdeutsch | Anfang zwanzig, den Tränen nah | hoch, weich, zittrig |
| `frau_4` | Meckerinnen | Schwaben | Nachbarschaftswache | fest, durchdringend, leicht schrill |

Grundton, Mittelwert (Median) der fertigen Aufnahmen: `fistus` 135 Hz, `spitzer` 126 Hz, `jannik` 78 Hz, `kai` 102 Hz, `albrecht` 92 Hz, `security` 90 Hz, `security_frau` 234 Hz, `winge` 118 Hz, `udo` 98 Hz, `holger` 181 Hz, `roadie` 104 Hz, `raucher` 80 Hz, `leopold` 106 Hz, `bernd` 88 Hz, `greta` 320 Hz, `vivi` 299 Hz, `till` 104 Hz, `maria` 184 Hz, `blondie` 220 Hz, `mann_1` 95 Hz, `mann_2` 111 Hz, `mann_3` 139 Hz, `mann_4` 122 Hz, `frau_1` 285 Hz, `frau_2` 208 Hz, `frau_3` 253 Hz, `frau_4` 231 Hz.

`quellen/sprecher.py` legt Holger um vier Halbtöne tiefer. Jeden Satz vergleicht es mit allen Vorlagen und spricht ihn bis zu dreimal, bis er am ehesten nach der eigenen Stimme klingt. Danach hat eine Spracherkennung alle Aufnahmen gegen den Text geprüft, undeutliche wurden neu gesprochen.

**Laute und Gebrabbel**

- Kein verständlicher Satz. `quellen/sprache.py` nimmt die Sätze der Figur aus `texte/deutsch.txt`, verdreht Selbstlaute und einen Teil der Mitlaute und lässt das Kauderwelsch von einer Sprachsynthese sprechen (Programm und Stimmen in `docs/ASSETS.md`). Satzmelodie, Betonung und Länge bleiben so natürlich. Einzige Ausnahme ist Winges „Alleweil!", das bleibt verständlich.
- Jede Stimme hat eigene Dateien: `ton/stimme/<wer>_<was>_<nr>.wav`, die Nummer beginnt bei 1. Eine Aufnahme mit gleichem Namen ersetzt sie ohne weitere Änderung. Liegt neben der EXE ein Ordner `stimme` mit gleichnamigen Dateien, gelten diese.
- **Figur daraus machen:** Die Abspielrate ändert die Größe des Kopfes, danach verschiebt `rubberband` nur noch die Tonhöhe auf den Grundton der Tabelle. Dazu kommen Tempo, Gefühl (betrunken, wütend, froh, ruhig, schläfrig, überrascht, angeekelt) und Filter. Vorn und hinten bleibt keine Stille.
- Laute ohne Sprache (rülpsen, husten, schnarchen, würgen, schreien, lachen, zischen) sind echte Aufnahmen unter CC0. `quellen/geraeusche.py` schneidet sie auf den Laut, senkt das Rauschen, legt die Tonhöhe je Figur fest (Fistus ×0,84 mit 4 dB Bass bei 140 Hz, andere Männer 0,88 bis 1,0, Frauen 0,95 bis 1,0), verdichtet (−20 dB, 3:1) und bringt alles auf −18 LUFS. Die Menge sind Aufnahmen von Menschenmengen. Häufige Laute haben mindestens fünf Fassungen, nie zweimal dieselbe hintereinander, Tonhöhe je Abspielen ±4 %. Kotzen besteht aus Würgen, Schwall und Aufplatschen, passend zur Bewegung; Mund, Brust und Kopf gehen zum Laut mit.
- **Zur Blase:** Zu jeder Stimme gibt es acht Fassungen `brabbeln` von einem bis zu elf Wörtern. Gespielt wird die Fassung, deren Länge am besten zum Satz passt (14 Buchstaben je Sekunde), bei langen Sätzen mehrere hintereinander, nie zweimal dieselbe Datei. In den letzten 0,8 s der Blase beginnt keine neue. GROSS geschriebene Sätze klingen 15 % höher und 4 dB lauter. Schreit oder stöhnt jemand, bricht sein Gebrabbel ab.
- Stimmen kommen vom Kopf der Figur und wandern mit ihr. Überall gleich laut sind nur Fistus und der Riesenkopf.

| Stimme | Grundton | Gefühl | Kopf | Merkmal |
|---|---|---|---|---|
| fistus | 108 Hz | betrunken, manchmal wütend | 1,06 | heiser und verzerrt. Ab 60 % Pegel 10 % langsamer |
| mann_tief | 95 Hz | ruhig oder wütend | 1,12 | brummig |
| mann_hell | 145 Hz | froh, überrascht, ruhig | 0,92 | offen und hell |
| frau | 205 Hz | – | 1,00 | klar |
| kante | 74 Hz | ruhig | 1,24 | sehr langsam und tief |
| strich | 175 Hz | wütend | 0,86 | keift schnell und ohne Tiefen |
| broesel | 80 Hz | froh oder betrunken | 1,20 | breit und gemütlich aus der Brust, in Phase 3 kippt sie eine Oktave nach oben |
| ingo | 120 Hz | ruhig oder froh | 1,00 | salbungsvoll |
| holger | 160 Hz | überrascht oder wütend | 0,95 | gehetzt, ein Viertel schneller |
| runa | 190 Hz | – | 0,97 | rau und fest |
| vivi | 245 Hz | – | 0,90 | hell und schnell |
| malte | 135 Hz | ruhig oder schläfrig | 0,97 | weich und langsam |
| paar | 115 Hz | schläfrig | 1,05 | mit geschlossenem Mund, Tiefpass 700 Hz, zwei Stimmen zugleich |
| riesenkopf | 65 Hz | ruhig | 1,30 | Udo eine Oktave tiefer, verzerrt, Hall |
| kabine | 112 Hz | wütend oder angeekelt | 1,05 | dumpf durch eine Tür (Tiefpass 900 Hz) mit kurzem hohlem Nachklang |
| winge | 98 Hz | betrunken oder froh | 1,12 | gemütlich, sein „Alleweil!" ist zu verstehen |
| spitzer | 150 Hz | wütend | 1,00 | schimpft gepresst und verzerrt |

| Wer | Dateien |
|---|---|
| fistus | brabbeln (8), schlag (6), schmerz (4), krampf (2), lachen (2), bruellen (3), jammern (3), seufzen (2), grunzen (4), ruelpsen (5), ruelpsbombe (1), hicksen (3), wuergen (3), kotzen (3), husten (3), kichern (3), schnaufen (2), luftholen (1), schnarchen (1) |
| winge | brabbeln (8) |
| spitzer | brabbeln (8), schmerz (3), lachen (1), schrei (2), meckern (2), ausholen (2), stoehnen (2) |
| mann_tief | brabbeln (8), schmerz (3), lachen (2), schrei (2), meckern (2), ausholen (2), stoehnen (2), heulen (2), ekel (1), jubeln (1), schnarchen (1) |
| mann_hell | brabbeln (8), schmerz (3), lachen (2), schrei (2), meckern (2), ausholen (2), stoehnen (2), heulen (2), ekel (1), jubeln (1), schnarchen (1) |
| frau | brabbeln (8), schmerz (3), lachen (2), schrei (2), meckern (2), ausholen (2), stoehnen (2), heulen (2), ekel (1), jubeln (1) |
| kante | brabbeln (8), schmerz (2), lachen (1), stoehnen (2), ausholen (2) |
| strich | brabbeln (8), schmerz (2), ausholen (2), lachen (1), schrei (2), stoehnen (2) |
| broesel | brabbeln (8), schmerz (2), ausholen (2), lachen (2), heulen (2), stoehnen (2), schluchzen (1) |
| ingo | brabbeln (8), schmerz (2), ausholen (2), lachen (2), stoehnen (2), luftholen (1) |
| holger | brabbeln (8), schmerz (2), lachen (1), schrei (1), stoehnen (1) |
| runa | brabbeln (8), schmerz (2), ausholen (2), lachen (1), stoehnen (1), luftholen (1), megafon (2) |
| vivi | brabbeln (8), schmerz (2), lachen (1) |
| malte | brabbeln (8), schmerz (2), ausholen (2), erschrecken (1), lachen (1), schrei (1), stoehnen (1) |
| paar | brabbeln (2), schmatzen (4) |
| riesenkopf | brabbeln (8), lachen (2), spucken (1) |
| kabine | brabbeln (8), schrei (2) |
| menge | jubel (2), raunen (3), lachen (1), stoehnen (1), pruegelei (1), gemurmel (1), jubel_muede (3), buhen (1), groelen (5), zugabe (1) |
| krawatte | zischeln (4), fauchen (2) |
| fluestern | zischen (4) |

| Was | Wann | Länge |
|---|---|---|
| brabbeln | jede Blase | 1 bis 11 Wörter, 0,3–5,6 s |
| ruelpsen | unter Bier alle 8–14 s, im Hauptmenü, beim Einwurf \*rülps\* | 0,4–1,2 s |
| ausholen | der kurze Laut zur Ansage jedes Schlags (Kapitel 10). Jannik brummt dabei tief und immer lauter, bis der Schlag kommt | 0,3–0,45 s, Jannik 1,2 s |
| schmerz, krampf | Treffer. Bei Fistus auch im Entzug | 0,2–0,5 s, krampf 0,7 s |
| schrei | fliehen, gepackt oder geworfen werden, Kais „LINKS!", Spitzer hetzt Gäste auf | 0,5–0,8 s |
| stoehnen | am Boden nach einem K. o., Bosse bis zum Zonenende: alle 6–10 s, höchstens drei Figuren zugleich | 0,5–2 s |
| heulen, schluchzen | Ängstliche, Beleidigte und Leopold von Schnöselburg auf der Flucht. Albrecht in Phase 3, Schluchzen in seiner Pause danach | 1,6 s, schluchzen 1,5 s |
| lachen | Frage nach dem Lied, Albrecht vor der großen Prügelei, Udo in der Eröffnung, der Riesenkopf nach jedem seiner Sätze | 0,8–2 s, Riesenkopf mit Hall bis 4 s |
| meckern, ekel | Meckerer, dazu Kotze, Pinkelstrahl und nasse Hose in der Nähe | 0,6–0,75 s |
| jubeln | Kenner des Lieds, Wartende im Kampf beim Anfeuern, Schlussparty | 0,8–0,9 s |
| schnarchen | Filmriss, der Bärtige (mann_tief), der Schläfer im Bananenkostüm (mann_hell). Nur bis 5 m zu hören | 3 s |
| schlag, grunzen | jeder eigene Schlag, Tritt, Wurf / klettern, schwere Sachen, Benutzen am Boden | 0,2–0,5 s |
| hicksen, husten, kichern | Einwurf \*hicks\* / 0,5 s nach jedem Schnaps / unter Cannabis alle 8–15 s | 0,3 / 1 / 1–2 s |
| luftholen, ruelpsbombe | vor der Rülpsbombe und beim Einatmen des Nebels zu Beginn des Trips. Greta vor dem Megafon (0,8 s) | 1,2 s, ruelpsbombe 2,5 s |
| bruellen | Beginn des Amoklaufs und Brüllen, Schlussschlag im Trip | 1,2 s |
| jammern, seufzen, wuergen, kotzen | Entzug alle 8 s / Beginn des Pinkelns / Finger in den Hals und \*würg\* / Kotz-Szene | 1,3–2,2 / 0,8 / 1,2 / 3 s |
| schnaufen | sobald der Amoklauf endet, und auf dem Pappaufsteller nach dem Trip | 2 s |
| megafon | Schallstoß, unverständlich, verzerrt | 0,9 s |
| erschrecken | Bio-Bernd nach dem dritten Lauchschlag | 0,3 s |
| groelen, Menge | „AAAH", „WUUU", \*rülps\*, „HEY HEY", die Wiederholung in der Karaoke-Zeile | 0,5–1 s |
| Menge: raunen, buhen, lachen, pruegelei, gemurmel | Warteschlange nach jeder Provokation eine Stufe stärker / Udos Ansage auf der Bühne / Eröffnung, dumpf beim Filmriss / große Prügelei / leise Grundlage draußen und im Club | 2–3 s, lachen 4 s, Schleifen 10 s |
| jubel_muede, zugabe | Schlussgag: Zugabe-Rufe, Lied 1 mit Jubel, 2 bis 4 mit jubel_muede, 5 mit stoehnen | zugabe 2 s, jubel_muede 3, 2 und 1,5 s |
| schmatzen, spucken, zischen | Pärchen ohne Pause, bis 8 m zu hören / Riesenkopf vor jeder Platte / Tuscheln | 1 / 0,4 / 3 s |
| zischeln, fauchen | jede Blase der Krawatte, fauchen bei GROSS geschriebenen Sätzen | 0,8–1,5 s |

- **Wer welche Stimme benutzt:** Security, Roadies und der Trommler mann_tief, Spitzer und Winge ihre eigene. Der Gast im Hawaiihemd, Till, Leopold von Schnöselburg, der Kopfstand-Gast und die Bierpong-Spieler mann_hell. Gäste je nach Modell mann_tief, mann_hell oder frau. Besetzte Klokabine und Mann im Dixi kabine, der im Dixi 10 % tiefer. Pärchen paar.
- **Mit Effekt beim Abspielen:** Udo mit Mikrofonverzerrung, Greta mit Megafon, außer sie liegt am Boden. Blondie nutzt frau, leise mit Hall. Beleidigte Gegenstände nutzen mann_tief verzerrt. Spiegelbild und zweiter Fistus nutzen fistus. Im Rausch von Phase 2 spricht Udo mit Kokain 15 % höher und schneller, mit Schnaps 10 % tiefer und langsamer.

| Zeichen im Text | Datei |
|---|---|
| \*rülps\*, \*würg\*, \*hicks\* | `fistus_ruelpsen`, `fistus_wuergen`, `fistus_hicksen`, die Menge `menge_groelen_4` |
| \*gluck\* | `gluckern` |
| \*schmatz\* | `paar_schmatzen` |
| \*Klaps\* | `klatschen_klaps` |
| \*wirft\*, \*wirft Kabeltrommel\*, \*schlägt mit Lauch zu\* | kein Laut, der Angriff selbst ist zu hören |

### Geräusche

Dateien `ton/<name>_<nr>`. In Klammern steht die Mindestzahl der Fassungen, bei einer Fassung entfällt die Nummer. **K** kommt von Kenney (Kapitel 23), alles andere sind Aufnahmen unter CC0, aufbereitet von `quellen/geraeusche.py`. Alle Dateien mit Herkunft, Einsatz, Länge, Lautheit, Spitze und Prüfsumme stehen in `quellen/geraeusche.csv`.

**Kampf**

| Datei | Klang | Wann |
|---|---|---|
| `schlag_leicht` (4) K, `schlag_schwer` (3) K | dumpfer Faustschlag, schwer mit Tiefton | leichter Treffer / schwerer Schlag, Schulterrammen, Sturmlauf |
| `tritt` (3) K, `kopfnuss` (1) K | dumpf und weich / hohl | Treffer |
| `wischen` (3) | Luftzug, 0,25 s | Ausholen, Fehlschlag, Ausweichen |
| `klatschen_ohrfeige` (3) | hell und trocken, 0,2 s | Greta |
| `klatschen_lappen` (3) | nasser Klatscher mit Tropfen, 0,35 s | Spitzer |
| `klatschen_klaps` (2) | leise und flach, 0,15 s | Albrechts Klaps, Schulterklopfen nach der großen Prügelei |
| `lauch` (3), `lauch_bricht` (1) | hohles Klatschen / knackt faserig, 0,25 s | Bio-Bernd trifft / die Stange wird kürzer |
| `schlagstock` (2) K, `staender` (2) K | kurz und hart / dünnes Metall | Security / Roadies und Udo |
| `megafon_pfeifen` (1) | Rückkopplung, 3 s, wird leiser | Megafon getroffen |
| `kabeltrommel_flug` (1), `kabeltrommel_aufprall` (2) K, `kabeltrommel_rollt` (1) | Kabel schlackern, 0,8 s / Metall und Holz / hohles Rollen, Schleife 2 s | Wurf der Roadies |
| `platte_flug` (2), `platte_trifft` (3) | surrendes Flattern, 0,6 s / trockenes Knacken, dann kurzes Trudeln, 0,4 s. Die Platte bleibt ganz | Udos Platten, auch die des Riesenkopfs / Treffer, Zurückhauen, Landung am Boden |
| `glas_splittert` (4) K | Glasklirren | Flasche trifft |
| `dose_zerknuellt` (1) K, `becher_klatscht` (2) | Blech knautscht / Plastik mit Spritzer, 0,3 s | Schlag oder Wurf |
| `messer_ziehen` (3) K, `stich` (3) K | Klinge / kurzer Schnitt | Q |
| `blut_spritzt` (3), `zahn_faellt` (1) | nasser Spritzer, 0,2 s / feines Klickern, 0,5 s | Kapitel 10 |
| `koerper_faellt` (3) K, `ausrutschen` (2) | schwer und weich / Quietschen mit Rutsch, 0,5 s | Sturz, K. o. / Pfützen |
| `wand_kracht` (2) | Rumms mit fallenden Teilen, 1 s | Jannik rennt blind in Einrichtung oder Wand |
| `glatze_blendet` (1) | hohes Klirren, steigt 0,8 s an | Albrecht senkt den Kopf |
| `stoff_reisst` (2) | langer Riss, 0,6 s | Tanktop, Kopf durchs Porträt |
| `rasensprenger` (1), `regenschirm` (2), `luftballon` (1) | 5 s, eine Umdrehung je Sekunde / Aufspannen, 0,3 s / Zischen mit Pfeifen, 4 s | L-KAMPF-11 |
| `huetchen_ploppt` (2), `zwerg_kracht` (2), `zwerg_bricht` (1) | hohler Plopp / Keramik, zuletzt mit Scherben | Pylon, Gartenzwerg |
| `stuhl_scheppert` (2), `stuhl_bricht` (1) | Blech und Holz / Splittern | Klappstuhl, Barhocker, Ende von Mopp und Ständer |
| `loescher_dengelt` (2), `loescher_zischt` (1) | tiefes Blech / scharfes Zischen | Feuerlöscher trifft / sprüht |
| `fisch_klatscht` (2), `mopp_klatscht` (2) | nass und schwer / nass und breit | Fisch, Mopp |
| `pfanne_gong` (2) | Gong, klingt 1 s nach | Bratpfanne |
| `gitarre_schlag` (3), `gitarre_bricht` (1) | verstimmter Akkord mit Holz / reißende Saiten | E-Gitarre |

**Trinken und Drogen**

| Datei | Klang | Wann |
|---|---|---|
| `gluckern` (3) | 0,5 s | Trinken, wiederholt bis zum Ende, Bierpong, Kopfstand-Gast |
| `schluerfen` (1) | dickflüssig durch den Strohhalm, 3 s | Shake, Albrecht und Fistus |
| `kronkorken` (1), `flasche_ploppt` (1), `dose_zischt` (1) | je 0,3 s | Bier / Schnaps und Hanfschnaps / Dose |
| `zapfhahn` (1), `schaum_laeuft` (1) | Schleife 2 s | Zapfen / Überschäumen |
| `feuerzeug` (1), `joint_ziehen` (1), `bong` (1) | 0,5 / 1,2 / 2 s | Rauchen, Raucherpause |
| `schniefen` (2), `kauen` (2) | 0,6 / 1 s | Kokain, auch Udo / Pilz, Pille, Essen |
| `schnippen` (1) | 0,2 s | Zigarette oder Joint weg |

**Körper**

| Datei | Klang | Wann |
|---|---|---|
| `schritt_asphalt` (4) K, `schritt_beton` (4) K, `schritt_teppich` (4) K, `schritt_leuchtboden` (4) K | je Boden | jeder Schritt von Fistus, bei anderen Figuren nur beim Rennen und in Kämpfen. Vorplatz Asphalt, roter Teppich, VIP-Raum und Udos Garderobe Teppich, Tanzfläche und Bühne Leuchtboden, sonst Beton |
| `schritt_nass` (4), `schritt_quatscht` (3) | Schritt mit Wasser / Schmatzen im Schuh | Pfützen, Klos / nasse Hose |
| `pinkeln_boden`, `pinkeln_metall`, `pinkeln_wasser`, `pinkeln_figur` (je 1) | Schleife 2 s | Strahl nach Ziel, `pinkeln_figur` leise auch für die eigene Hose |
| `platschen` (2), `kopf_unter_wasser` (1) | nasser Aufprall, 0,5 s / Blubbern, 3 s | Kotze trifft den Boden, Buffet / Rauswurf ins Klo |
| `herzschlag` (1), `knie_knackt` (1) | ein Doppelschlag, 0,3 s / 0,3 s | Kokain, 140 je Minute / Filmriss |
| `pfeifen_unschuldig` (1) | drei auf- und abgleitende Töne, 1,5 s, keine Melodie | nach einer Provokation |
| `wut_kessel` (1) | Pfeifkessel, Schleife 1 s | volle Wut |
| `nehmen` (2) K, `ausziehen` (2) K | Griff / Gürtel und Stoff | E, Packen, Taschen und Mülleimer durchsuchen / E halten |

**Einrichtung**

| Datei | Klang | Wann |
|---|---|---|
| `tisch_kippt` (2) K, `muelleimer_kippt` (2) K, `metall_kippt` (2) K | Holz / dünnes Blech / Gestänge | Tische, Hocker, Bierbank / Mülleimer, Mülltonne / Jackenständer, Absperrpfosten, Campingstuhl, Nebelmaschine, Pyrotechnik |
| `pappe` (3) | dumpfes Flappen, 0,3 s | Pappaufsteller |
| `holztor_wackelt` (1), `holztor_bricht` (2) K | 0,5 s / Splittern | Tor im Hinterhof |
| `lastenrad_kippt` (1), `buffet_kippt` (1), `dixi_kippt` (1) | Speichen und Holz, 1 s / Geschirr und Matsch, 1,5 s / Plastik und Schwappen, 1,5 s | Umwerfen |
| `kisten_rutschen` (2) K, `box_tritt` (2) K, `box_knistert` (1) | Holz / Platte / Schleife 2 s | Kistenstapel / Box auf der Tanzfläche |
| `turm_knarzt` (1) K, `turm_kracht` (1) | Knarzen / Einsturz mit Rückkopplung, 3 s | Lautsprecherturm |
| `feuer_zuendet` (1), `feuer_lodert` (1), `feuer_geloescht` (1), `feuerloescher` (1) | 0,6 s / Schleife 3 s / Zischen, 1 s / Schleife 2 s | Feuer |
| `nebelmaschine` (1), `pyro_zischt` (1), `pyro_fontaene` (1) | 2 / 1 / 3 s | Bühnentechnik |
| `autotuer` (2), `motor_start` (1), `motor_innen` (1), `radio_rauschen` (1), `pillen_klappern` (1), `tuete_raschelt` (1) | dumpfer Schlag / 2,2 s / Schleife 4 s, tief / 0,9 s / 1 s / 1,1 s | Fahrt mit Maria, Kapitel 16 |
| `neon_brummt` (1), `kombi_scheppern` (3) | Schleife 2 s / klapperndes Blech, 0,25 s | Schilder / Kombi, siehe „Aufbau" |
| `flasche_abgestellt` (2) K, `flasche_faellt` (2) K, `dose_faellt` (2) K, `becher_faellt` (2) | je 0,3 s | Fallenlassen, Austauschen, leere Gefäße |
| `handy_faellt` (1) K, `klemmbrett` (2) K | dünne Platte | Vivi / Holger |
| `tuer_auf` (2) K, `tuer_zu` (2) K, `streifenvorhang` (1) | Tür / Plastikstreifen, 0,6 s | Zonenwechsel, neue Gäste |

**Wahnsinn**

| Datei | Klang | Wann |
|---|---|---|
| – | Schritte aus „Körper", passend zum Boden, mit Hall | Schritte hinter ihm |
| – | `fluestern_zischen` aus den Stimmen | Tuscheln |
| `wand_knarzt` (2) K, `konfetti_platzt` (2) | Knarzen / Plopp mit Rascheln, 0,5 s | Wände bewegen sich / Eingebildete und falsche Udos |
| `ohrensausen` (1) | hoher Ton, 4 s, klingt aus | nach dem Schallstoß des Megafons |

**Szenen**

| Datei | Klang | Wann |
|---|---|---|
| `container_deckel` (1) K, `container_aufprall` (1) K | schweres Blech | Wurf in den Container |
| `klospuelung` (1), `kiste_klappt` (1) K | 4 s / Holzdeckel | Niederlage im Club / im Backstage |
| `taschengriff` (4) K, `griff_ton` (4) | Stoff / leises E-Piano, 1 s: Eb5, C5, Bb4, G4 | Griff 1 bis 4 der Messer-Szene, beide zusammen |
| `trommelwirbel_hall` (1) | Wirbel auf der kleinen Trommel, schwillt 2,0 s an, dann 0,6 s Hall in den Refrain hinein | startet mit dem fünften Griff, unabhängig von der Uhrzeit der Szene |
| `glitzern` (1), `plattenkratzer` (1) K | Glöckchen, 1,2 s / Kratzen | Messer / harter Schnitt, jede Wiederholung im Schlussgag |
| `gluehbirne_sirrt` (1) | flackerndes Sirren, 2 s | eine Lampe flackert, wenn man ihr Möbelstück schlägt |
| `mikro_knackt` (1) | Ploppen und kurzes Pfeifen, 0,4 s | vor jeder Durchsage |
| `basstrommel` (1) | sehr laut und nah, 0,6 s | Aufwachen in der Basstrommel |
| `anschwellen` (1) | alle Töne gleiten nach oben, 4 s, bricht hart ab | Schlussschlag im Trip |
| `neonbuchstabe_faellt` (3), `quetschflasche` (2) | Glasröhre und Funken, 0,8 s / nasses Quetschen, 0,5 s | Buchstaben schlagen auf / Ketchup und Senf |
| `seil_reisst` (2), `kabel_reisst`, `schild_kracht` | Stahlseil schnalzt / Knall und Brutzeln / schwerer Aufschlag mit Blech und Glas | „UDOPIA" fällt |
| `nadel_knistern` (1) | Aufsetzen, dann Knistern, 3 s | Lied auflegen |
| `kamera_ausloeser` (1), `stempel` (1) | 0,2 / 0,3 s | Fotos / Urkunde |

**Menü und Umgebung**

| Datei | Klang | Wann |
|---|---|---|
| `menue_wahl` (1) K, `menue_ok` (1) K, `menue_zurueck` (1) K | Klicken | Menüs |
| `probeton` (1), `bierglas_fuellt` (1) | Anstoßen zweier Gläser, 0,5 s / Einschenken, Schleife 2 s | Lautstärkeregler, auf dem Bus des Reglers / Ladebildschirm |
| `punkte` (1) | ein Anschlag einer Schreibmaschine, 0,08 s | Einblendung einer Schandtat, zählende Zahlen der Statistik |
| `fliege` (1) | Summen, Schleife 3 s | Hauptmenü, Buffet bis 2 m |
| `titel_knallt` (1) | dumpfer Einschlag | Zonentitel |
| `hydrant_zischt`, `popcorn_knallt`, `wind_heult`, `schaum_blubbert` (je 1) | Druckwasser / Knallerbsen / Sturm / Blubbern | Großgeräte, so lange sie laufen |
| `tauben_flattern` (2), `ratten_quieken` (2), `kater_schnurrt` (1) | Flügel / Fiepen / Schnurren, 4,5 s | Kleinvieh und Kater |
| `umgebung_vorplatz`, `umgebung_club`, `umgebung_klo`, `umgebung_backstage` (je 1) | ferner Verkehr und Wind / Gläser und Füße / Lüftung und Tropfen / Lüftung und Netzbrummen | Schleifen von 20 s auf dem Bus Umgebung, auf der Bühne die des Clubs, im Raucherhof die des Vorplatzes. Dazu `menge_gemurmel` draußen leise, im Club laut |

## 21. Grafik

Maßstab sind die beiden Referenzbilder. Flächen und Klarheit kommen aus Bild 2, Zustand und Stimmung aus Bild 1.

### Regeln für alle Modelle (L-GRAFIK-01, L-GRAFIK-02)

- **Klare, eckige Flächen mit sichtbaren Kanten.** Jede Fläche hat genau eine Farbe, die als Vertexfarbe im Modell steckt. Keine Texturen, keine Verläufe, keine schwarzen Umrisslinien. Kanten sind hart (flache Schattierung).
- **Drei Töne je Material:** Nach oben und vorn zeigende Flächen ×1,12, seitliche ×1,0, nach unten zeigende ×0,72 mit einem Stich ins Lila. Nachbarflächen unterscheiden sich zusätzlich um ±4 %, dadurch wirken auch ebene Stellen facettiert.
- **Eingebackene Schatten** in Achseln, unter Kinn und Kragen, zwischen den Fingern: ×0,75.
- **Klare Umrisse** entstehen durch Randlicht im Shader: links im Bild pink, rechts warm oder türkis. Es hängt nur vom Blickwinkel ab, nicht von Lampen, und lässt waagerechte Flächen aus. Fertig in `shader/farbe.gdshader`.
- **Kleinteile** wie Stoppeln, Äderchen und Schweißperlen gibt es nur an Fistus' Kopf. Alle anderen Gesichter bestehen aus Augen mit Lidern, Brauen, Nase, Mund mit Zähnen und Ohren mit Form.
- **Blut** sind Dreiecke, nie realistische Wunden (L-KAMPF-03).

### Dreiecke je Figur

| Art | Höchstens |
|---|---|
| Fistus, Jannik, Kai, Albrecht, Udo und alle Figuren mit Namen | 20.000, mindestens 12.000 |
| Gäste, Security, Roadies | 14.000, mindestens 8.000, ab mittlerer Entfernung ein vereinfachtes Netz |
| Dichte Menge | nah 6.000, in der Ferne 1.500, wirft keinen Schatten |
| Hände in der Ich-Sicht, Waffen, Trinkbares | drei- bis fünfmal so viel wie in 0.2.10 |
| Becher, Flaschen, Dosen, Scherben in der Zone | 1.200 |
| Was vor der Kamera in der Hand liegt: Trinkbares, Essen, Schlagwaffen | 4.000 |
| Einrichtung, einzeln oder zu wenigen | 4.500, DJ-Pult 10.500, hohe Box 7.400 |
| Kleine Einrichtung | 1.500 |
| Discokugel | 2.500 |

Gezählt wird, was gleichzeitig zu sehen ist: Von vier Köpfen, vier Handformen oder drei Zuständen einer Flasche zählt je eine Fassung. Die Grenzen gelten seit 0.3.0. Das zusätzliche Detail ist Form: Falten, Nähte, Kragen, Knöpfe, Taschen, Schuhsohlen, Finger, Ohren, Haarbüschel, Zähne und Lider, nie dieselbe Form in kleineren Dreiecken. Auch auf „Niedrig" bleibt es voll erhalten, gespart wird dort bei Schatten, Licht, Effekten und Auflösung. Wie viele Skelette rechnen dürfen, steht in Kapitel 3.

**Dreiecke je Figurenart, 0.2.10 und 0.3.0** (ganze Modelldatei, bei Figuren mit mehreren Köpfen samt allen Köpfen):

| Art | 0.2.10 | 0.3.0 | Faktor |
|---|---|---|---|
| Fistus | 4.544 | 20.081 | 4,4 |
| Figuren mit Namen (Udo, Kai, Holger, Greta, Spitzer und andere) | 3.098–5.084 | 12.608–21.631 | 2,6–5,5 |
| Gäste 1 bis 24 | 3.520–4.489 | 12.631–15.694 | 3,4 |
| Roadies | 3.401–3.964 | 10.323–11.950 | 3,1 |
| Security | 3.163–3.784 | 10.522–11.630 | 3,2 |
| Dichte Menge, nah | 1.503–1.767 | 5.943–5.969 | 3,7 |
| Dichte Menge, fern | 466–551 | 1.464–1.484 | 3,0 |
| Hände in der Ich-Sicht, alle Formen | 28.518 | 99.510 | 3,5 |
| Kleidung zum Tragen | 5.396 | 20.192 | 3,7 |
| Requisiten in den Zonen, Mittel der Faktoren | | | 9,8 |
| Handsachen / Schlagwaffen / Fundgerichte, Mittel der Faktoren | | | 4,2 / 5,8 / 3,4 |

### Requisiten und Handsachen (L-GRAFIK-01)
`quellen/requisiten.py` baut, was in den Zonen steht, `quellen/handsachen.py` die feine Fassung für die Hand, alle Schlagwaffen und die Fundgerichte. Beide teilen sich `sachen.py`, `waffen.py` und `gerichte.py`, das Werkzeug dazu ist `kram.py` (Aufdruck um Walzen, Schläuche, Glasbruch, Kondenstropfen). Das Detail ist Gestaltung: Etiketten mit Wappen, Strichcode und loser Ecke, Kronkorken und Bügel, Griffrippen am Becher, Delle und Lasche an der Dose, Nähte, Nieten, Aufkleber, Grillstreifen, Krümel, Salzkörner, Rillen der Schallplatte.
Namen in `handsachen.glb`: `schau_<sache>`, `waffe_<art>`, `gericht_<art>`, dahinter `__matt`, `__glas` oder `__hell`. `Handsachen.netze(name)` liefert sie nach Stoff. Flüssigkeit, Glut und Bisse macht das Spiel (`schauding.gd`). `requisiten.py` bringt jedes Netz auf die Außenmaße in `MASSE`, weil Griff, Kollision und Aufstellung damit rechnen.

### Fistus (L-GRAFIK-03, L-DARST-01)

**Größe:** Scheitel ohne Haarzacken 1,88 m, Haaransatz 1,83 m, Kinn 1,47 m, Schultern 1,43 m. Er ist nur 4,6 Köpfe hoch, der große Kopf ist gewollt. Alles hängt an einem Skelett, von jedem Teil blendet das Spiel die passende Fassung ein:

| Teil | Fassungen |
|---|---|
| Kopf | vier, je Stufe einer. Ebene 2, in der Ich-Sicht unsichtbar |
| Haare | je Kopf ein eigenes Netz, dazu eine flache Fassung unter Kopfbedeckungen. Ebene 2 |
| Hemdsaum | drei: in der Hose, halb heraus, ganz heraus |
| Krawatte am Körper | vier, von locker bis weit offen. Ebene 2, denn in der Ich-Sicht sieht man nur die Kette aus Kapitel 13 |
| Hände | je vier: Faust, Griff, offen, zeigend. Fingerknochen gibt es nicht |

Maße am Kopf in Anteilen der Gesichtsbreite (25 cm), gemessen an den Bildern:

| Teil | Maß | Form |
|---|---|---|
| Gesicht, Kinn bis Haaransatz | 1,45 hoch | langer Kasten, Kiefer kaum schmaler als die Stirn, Kinn breit und unten gerade abgeschnitten (0,65) |
| Augapfel | 0,34 Durchmesser, Abstand der Mitten 0,52 | halb aus dem Gesicht stehende Kugel, darunter ein Keil als Augenring, der das untere Drittel verdeckt |
| Braue | 0,38 breit, 0,11 dick | Balken mit schrägen Enden, innen höher als außen |
| Nase | 0,65 lang, unten 0,32 breit | gerader Rücken, unten Nasenflügel aus je zwei Flächen |
| Mund | 0,64 breit, 0,26 hoch | dunkle Höhle mit einzelnen Zähnen, Zunge, Mundwinkel hochgezogen |
| Ohren | 0,39 hoch, stehen 0,18 ab | zwei Flächen, innen dunkler |
| Haare | Zacken 0,3–0,6 lang, unten 0,2–0,3 breit | Büschel aus dicken Keilen, keine dünnen Strähnen |

| Merkmal | Stufe 1 | Stufe 2 | Stufe 3 | Stufe 4 |
|---|---|---|---|---|
| Augapfel | #f2e9e4, 3 Äderchen | #f0c9c4, 5 | #e99a98, 9 | #e7797e, 14 |
| Oberlid verdeckt | 35 % | 20 % | 5 % | nichts, weit aufgerissen |
| Pupille | klein, Iris oliv #5c3d24 | mittel | groß | fast nur Pupille, links größer als rechts |
| Augenringe | #a44d57, schmal | #8d3947 | #7c3b58, breiter | #7c3b58 und #5c283f, doppelt |
| Nase | #d98a70 | #d96553 | #d96553, Pulver darunter | #d77060, Pulver darunter |
| Zähne | alle, weiß | 1 Lücke, gelblich | 3 Lücken | 5 Lücken, gelb, schief |
| Stoppeln | keine | 60 | 120 | 160 |
| Haare | 16 Zacken, halbwegs geordnet | 20 | 26, zerzaust | 30, in alle Richtungen |
| Schweißperlen | – | – | 4 | 9 |
| Mund | müdes Grinsen | Grinsen | breites Grinsen | irres Grinsen fast bis zu den Ohren |
| Hemd | zerknittert, 3 blasse Flecken | 12 Flecken | 28 Flecken, hängt halb heraus | 45 Flecken, hängt ganz heraus |
| Krawatte | locker | lockerer | schief | weit offen, schief |

- **Kleidung immer:** weißes Hemd mit hochgekrempelten Ärmeln und offenem Kragen, rote Krawatte ohne Streifen, dunkle Hose. Warum, wird nirgends erklärt (L-GRAFIK-09).
- **Hemd** mit sichtbaren Falten: Keile von der Achsel zum Bauch, die Knopfleiste als eigener Streifen, zwei Zipfel unten.
- **Faust, 1,25-fach vergrößert:** vier Finger als Quader nebeneinander, Knöchel als flache Pyramiden, Unterseite als eigene dunkle Fläche, zwischen den Fingern dunkle Fugen, Daumen quer davor.
- **Stoppeln** sind einzelne flache Dreiecke, Äderchen schmale Streifen aus je zwei.
- **Zigarette oder Joint** stecken nur im Mund, wenn er gerade einen hat, in Szenen und Menü immer der Joint. Rauch ist ein eckiges, halb durchsichtiges Band.
- **Gesichter** aller Figuren sind Verformungen (`blend shapes`) am Netz des Kopfs, je von 0 bis 1. Fistus hat an jedem der vier Köpfe `mund_auf`, `auge_zu_l`, `auge_zu_r`, `schmerz`, `lang` und `verliebt`. **Alle anderen Figuren mit Skelett** haben `mund_auf` und `augen_zu`, dazu `blick_l` und `blick_r`: Sie verschieben beide Pupillen bis an den Rand des Auges, damit die Figuren Fistus nachschauen können. Links und rechts sind seine eigenen Seiten, `auge_zu_l` liegt also bei +x. Bei ihm sind die Pupillen eigene Netze, damit er schielen und schauen kann.

| Verformung | Form bei 1, in Gesichtsbreiten |
|---|---|
| `mund_auf`, Fistus | Kinn und untere Zähne 0,16 tiefer, die Mundhöhle ist dann 0,42 statt 0,26 hoch |
| `mund_auf`, alle anderen | Kinn 0,14 und Unterlippe 0,22 tiefer, Oberlippe 0,08 höher, der Mund ist dann 0,40 breit und 0,30 hoch, innen #3a0d12 mit einer Reihe Zähne oben. Bei 0 liegen Höhle und Zähne verdeckt hinter der Mundlinie |
| `auge_zu_l`, `auge_zu_r`, `augen_zu` | Das Oberlid senkt sich bis auf den Augenring, ohne Augenring bis zum unteren Rand des Augapfels. Es ist eine Schale knapp vor Augapfel und Pupille und liegt bei weit offenen Augen (Fistus in Stufe 4) zusammengeschoben unter der Braue |
| `schmerz` | beide Lider zu 60 % zu, Brauen innen 0,06 tiefer, Mundwinkel 0,05 tiefer, Zähne zusammengebissen |
| `lang` | Mundwinkel und Kinn 0,12 tiefer, Mund nur 0,40 breit, Brauen innen 0,08 höher |
| `verliebt` | Augäpfel 1,25-fach, Brauen 0,08 höher, Mund halb offen mit hochgezogenen Winkeln |

| Anlass | Werte |
|---|---|
| Blinzeln, alle | alle 3–6 s beide Augen für 0,12 s zu |
| Sprechen, Grölen | `mund_auf` springt je Silbe der Stimme auf 0,2 bis 0,7 und zurück, auch beim liegenden Till und bei Vivi |
| Trinken, Essen, Rauchen | `mund_auf` 0,3 |
| Lachen / Rülpsen | `mund_auf` 0,6, Augen halb zu / `mund_auf` 0,8 für 0,4 s |
| Schreien, Flucht, Kotzen, Finger in den Hals, Amoklauf | `mund_auf` 1, Augen offen |
| Getroffen, 0,3 s | Fistus `schmerz` 1. Andere `mund_auf` 0,8, `augen_zu` 1 |
| Betäubt | `mund_auf` 0,3, `augen_zu` 0,6 |
| K. o. / tot | `augen_zu` 1, `mund_auf` 0,3 / `augen_zu` 0,5, `mund_auf` 0,6 |
| Schlafende | `augen_zu` 1, `mund_auf` zwischen 0 und 0,25 im Atemtakt von 4 s |
| Albrecht in Phase 3 | `mund_auf` 0,7, `augen_zu` 0,5 |
| Titelszene | Gast im Hawaiihemd `mund_auf` 1, Fistus alles 0 |
| Eröffnung ab 11 s / Messer-Szene ab 10,5 s | `lang` 1 / `verliebt` 1 |
| Spiegelbild zwinkert | nur `auge_zu_l`, 0,3 s |
| Hauptmenü | kein Blinzeln, Augen offen. Das zuckende Auge ist `auge_zu_r`, zweimal kurz bis 0,7 in 0,25 s |
| Udos Riesenkopf im Trip | `mund_auf` je Silbe, beim Spucken einer Platte 1 |

Übergänge dauern 0,08 s. Die dichte Menge und der Kopf ohne Gesicht haben keine Verformungen.

### Andere Figuren (L-GRAFIK-06, L-GRAFIK-07, L-GRAFIK-10)

Merkmale siehe Lastenheft, Kapitel 8. Hier Größe, Bau und Grundfarben im Modell:

| Datei | Größe, Köpfe hoch | Bau | Grundfarben |
|---|---|---|---|
| `kante` | 2,05 m, 6 | breite Schultern, kleiner Kopf | Jacke #1c1c24, Hose #2a2a33, Haare #3a2a1e |
| `strich` | 1,60 m, 5,5 | dürr, Ärmel hängen 10 cm über die Hände | dieselbe Jacke, Haare #1a1418 |
| `broesel` | 2,30 m, 4,5 | Schultern 0,66 der Körperhöhe, mit Armen 0,81, Kopf versinkt dazwischen, Fäuste so breit wie der Kopf (an Bild 2 gemessen) | Tanktop #3a2a3e, Hose #4a3a44, Haut #d9a07c, Tattoo #2a3a5a |
| `ingo` | 1,78 m, 5 | Bauch 1,4-fach, dünne Beine | Hemd #d23b8f mit hellen Glitzerdreiecken, Hose #f2efe8, Haare #c9a45a, Kette #f0c24a, Haut #c47a4a |
| `hawaii` | 1,78 m, 5,5 | leichter Bauch | Hemd #3a7a9a mit Blüten #f0b030 und #e86038, Hose #a07c4e, Haare #6b3d26 |
| `malte` | 1,84 m, 6 | lang und dünn | Pulli #8a7a3c, Hose #5a4632, Helm #3f7d5a, Haare #7a5230 |
| `runa` (Modell `greta`) | 1,68 m, 5,5 | schlank | Latzhose blau, Shirt gelb, Zöpfe blond, Megafon #e8e2d2 und #c4161c |
| `konstantin` | 1,82 m, 6 | schlank, Kinn immer oben | Polo #e89ab0, Pulli #f0ead8, Hose #c9b48a, Haare #c79a55 |
| `vivi` | 1,70 m, 6 | schlank | Haare #ff5fb0, Jacke #c9ced6, Hose #1c1c24, Ringlicht #fff6e8 |
| `ralle` (Modell `spitzer`) | 1,76 m, 5,5 | alt, schmal | Hemd kariert in Rot und Schwarz, Hosenträger, Hose braun, Tuch #e8e2d2, Haare weiß |
| `winge` | 1,80 m, 5,5 | Bauch | Schürze und Mütze hell mit Flecken, Hemd blau gestreift |
| `maurice` | 1,80 m, 5,5 | normal | Shirt grau, Hose blau, Hut in Tarnfarben |
| `raucher` (Harry) | 1,82 m, 5,5 | abgemagert, Buckel | Haut #cbb7a4, Haare #241a15, Bart #2a201a (5 cm), Augäpfel #e8180c, Lider geschwollen, Augenringe lila, Unterhemd #b0a68c mit Flecken und Löchern, Jeans #46566a mit offenen Knien und Dreck, links ein aufgerissener Schuh #4a3a2c mit Klebeband, rechts barfuß |
| `holger` | 1,62 m, 5,5 | schmal | Weste #6b6a45, Hemd #8fa0a8, Headset #1a1a22, Bändchen bunt |
| `bjoern` | 1,83 m, 6 | schlank | Anzug #f2efe8, Hemd #2a2a34, Socken #3f7d5a und #d89c25, Haare #2d2018 |
| `paar_1`, `paar_2` | 1,80 m und 1,68 m, 6 | schlank | Shirts #d34d32 mit weißem Pfeil, Hosen #2f3f5a |
| `security` | 1,90 m, 5,5 | breit | Shirt #17171d, Aufdruck #f2efe8, Hose #2a2a33, Haare #2d2018, kurz |
| `roadie_1` bis `_12` | 1,68–1,95 m, 5,5 | meist Bierbauch, jeder anders | schwarze Shirts mit eigenem Aufdruck, Kopf, Haare, Statur und Kleidung je Figur in `quellen/roadies.py` |
| `baertiger` | 1,80 m, 5,5 | kräftig | Pulli #3a3348, Hose #5a5048, Mütze #2a2730, Bart #3a2218 (wie auf Bild 1) |
| `banane` | 1,75 m, 5 | Kostüm als gebogener Körper | #f2cf3a, Enden #5a3a1c |
| `gast_01` bis `_24` | 1,65–1,90 m, 5,5–6 | dünn, normal oder dick, Frauen und Männer | Haare #2d2018, #573020, #8a5a2e, #c79a55, #4a4a55 |

- **Hauttöne:** #e8b898, #d99a78, #b87a58, #8a5a3c, #5f3d2a, gleichmäßig gemischt über alle Gäste und alle drei Arten: je fünf Gäste, vom letzten vier. In jeder Art kommt jeder Ton vor.
- **Haut der übrigen Figuren,** soweit oben nicht genannt: #e8b898 `strich`, `malte`, `konstantin`, `bjoern`, `roadie_1`. #d99a78 `kante`, `hawaii`, `runa`, `ralle`, `baertiger`, `security`. #b87a58 `vivi`, `holger`, `banane`, `roadie_3`. #8a5a3c `paar_1`, `roadie_2`. #5f3d2a `paar_2`.
- **Gäste** kommen aus einem Baukasten im Blender-Skript: 01 bis 12 Meckerer, 13 bis 18 Schläger, 19 bis 24 Ängstliche, gemischt aus Körper, Frisur, Kleidung und Gesicht nach der Tabelle „Gäste". Die Art sieht man an Haltung und Gesicht. `gast_13` (Basecap, dunkelblaues Shirt, Khakihose) und `gast_14` (Unterhemd, Schnurrbart) sind die Prügelnden aus Bild 1.
- **Eigene Netze zum Ein- und Ausblenden:** Hose oder Rock, Unterhose, auffällige Teile und bei allen Figuren der Kopf. So können die Erscheinungen aus Kapitel 13 Fistus' Gesicht oder einen glatten Kopf aufsetzen.
- **Hemdfarben** für Gäste und Menge, gedämpft (Helligkeit in CIELAB unter 45): #6b2a5e, #2a5378, #7a2f2d, #2f5f45, #73521f, #3f3680, #5a5770. Je weiter weg, desto mehr Lila durch den Nebel, nur Randlicht hebt sie ab. So lösen sich Fistus und seine Gegner vom Hintergrund.

**Gäste**

Zeilen 01 bis 12 sind Meckerer, 13 bis 18 Schläger, 19 bis 24 Ängstliche. Das Oberteil hat Alpha 0 und bekommt seine Farbe im Spiel zufällig aus den Hemdfarben. Fest sind nur das Shirt von 13, das Unterhemd von 14 und bei 12 und 24 das helle Teil darunter.

| Nr. | Wer, Alter | Größe, Bau | Haut | Haare | Oberteil | Hose oder Rock | Merkmal | Stimme |
|---|---|---|---|---|---|---|---|---|
| 01 | Frau, 29 | 1,68 m, normal | #d99a78 | Pferdeschwanz #573020 | Top mit Trägern | Hose #2f3f5a | große Ohrringe #c9a45a | frau |
| 02 | Frau, 44 | 1,74 m, dünn | #e8b898 | kurzer Bob #c79a55 | Bluse, lange Ärmel | Hose #3a3a44 | schmale Brille #1c1c24 | frau |
| 03 | Mann, 52 | 1,80 m, dick | #b87a58 | Seitenscheitel #4a4a55 | Hemd, kurze Ärmel | Hose #5a4632 | Vollbart #4a4a55 | mann_tief |
| 04 | Frau, 36 | 1,66 m, normal | #5f3d2a | kurze Locken #2d2018 | T-Shirt | Hose #4a4030 | große Nase | frau |
| 05 | Mann, 27 | 1,78 m, normal | #e8b898 | kurz, vorn hochstehend #573020 | T-Shirt | Hose #2f3f5a | abstehende Ohren | mann_hell |
| 06 | Frau, 58 | 1,65 m, dick | #8a5a3c | kinnlange Wellen #4a4a55 | weite Bluse | Rock, knielang #3a2a3e | Perlenkette #d8cfc0 | frau |
| 07 | Mann, 41 | 1,76 m, normal | #d99a78 | Glatze | Hemd, Ärmel hochgekrempelt | Hose #3a3a44 | Glatze, Balkenbrauen #2d2018 | mann_tief |
| 08 | Mann, 33 | 1,90 m, dünn | #8a5a3c | Mittelscheitel, ohrlang #8a5a2e | T-Shirt, zu weit | Hose #4a4030 | große Nase, langer Hals | mann_hell |
| 09 | Frau, 24 | 1,72 m, normal | #b87a58 | lang und offen #2d2018 | bauchfreies Top | kurze Hose #3a4560 | Gürtel mit großer Schnalle #c9a45a | frau |
| 10 | Frau, 39 | 1,76 m, dünn | #5f3d2a | geflochtener Zopf #2d2018 | Kapuzenpulli | Rock, kurz #2a2a33 | Stirnband #73521f | frau |
| 11 | Mann, 47 | 1,84 m, dick | #e8b898 | Glatze | Hemd, spannt am Bauch | Hose #5a5048 | Glatze, Doppelkinn | mann_tief |
| 12 | Mann, 61 | 1,73 m, normal | #b87a58 | Halbglatze mit Haarkranz #4a4a55 | Pullunder über hellem Hemd #b8b0a4 | Hose #4a4030 | Halbglatze, große Nase | mann_hell |
| 13 | Mann, 34 | 1,83 m, normal | #d99a78 | kurz #2d2018, immer Basecap | T-Shirt, immer dunkelblau #26324f | lange Khakihose #a07c4e | Basecap, hängender Schnurrbart #2d2018 | mann_tief |
| 14 | Mann, 30 | 1,80 m, normal | #e8b898 | kurz, wellig #573020 | Unterhemd, immer hell #c9c2b8 | Hose #2f3f5a | schmaler Schnurrbart #2d2018 | mann_tief |
| 15 | Mann, 26 | 1,86 m, normal | #8a5a3c | Igelschnitt #2d2018 | Tanktop | Hose #3a3a44 | breiter Nacken, Kinnbart #2d2018 | mann_hell |
| 16 | Frau, 38 | 1,74 m, dick | #d99a78 | kurz, nach hinten gekämmt #8a5a2e | T-Shirt, Ärmel aufgerollt | Hose #2f3f5a | breites Kinn | frau |
| 17 | Frau, 31 | 1,70 m, normal | #5f3d2a | sehr kurz geschoren #2d2018 | Weste ohne Ärmel | Hose #4a4030 | große Nase | frau |
| 18 | Frau, 22 | 1,72 m, dünn | #b87a58 | links lang, rechts kurz #c79a55 | Kapuzenpulli ohne Ärmel | Rock, kurz #2a2a33 | Pflaster quer über der Nase #e0c8a8 | frau |
| 19 | Frau, 26 | 1,66 m, normal | #5f3d2a | schulterlang mit Pony #573020 | T-Shirt | Rock, knielang #2f3f5a | Umhängetasche #73521f | frau |
| 20 | Frau, 49 | 1,70 m, dick | #8a5a3c | kurze Locken #4a4a55 | Strickjacke, zugeknöpft | Hose #4a3a44 | Halstuch #5a7a6a | frau |
| 21 | Frau, 33 | 1,69 m, normal | #d99a78 | tiefer Pferdeschwanz #c79a55 | Bluse mit Kragen | Hose #3a3a44 | große Nase | frau |
| 22 | Mann, 23 | 1,75 m, normal | #b87a58 | Pony bis zu den Brauen #8a5a2e | T-Shirt | Hose #2f3f5a | runde Brille #1c1c24 | mann_hell |
| 23 | Mann, 37 | 1,88 m, dünn | #e8b898 | dünner Seitenscheitel #8a5a2e | Hemd, bis oben zugeknöpft | Hose, zu kurz #5a5048 | große Nase, Adamsapfel | mann_tief |
| 24 | Mann, 56 | 1,72 m, dick | #8a5a3c | Glatze | offene Jacke, darunter helles Shirt #b8b0a4 | Hose #3a3a44 | Glatze, große Ohren | mann_hell |

- **Köpfe hoch:** Dicke 5,5, alle anderen 6. Dick heißt Bauch 1,35-fach und Arme und Beine 1,15-fach, dünn heißt Rumpf 0,85-fach und Arme und Beine 0,8-fach. Eine große Nase ist 1,5-mal so lang und breit wie normal.
- **Gesicht je Art:** Meckerer mit waagerechten Brauen, halb geschlossenen Augen und Mundwinkeln nach unten. Schläger mit Brauen, die innen 20° nach unten zeigen, und 1,1-fach breitem Kiefer. Ängstliche mit 1,25-fachen Augäpfeln, Brauen innen 20° nach oben und kleinem offenem Mund.
- **Schuhe:** ungerade Nummern helle Turnschuhe #cfc8bc, gerade dunkle Schuhe #2b2b33. Die übrigen Figuren tragen dunkle, `hawaii` helle Turnschuhe und unter dem Hemd ein Unterhemd #c9c2b8, `konstantin` Segelschuhe #6b4a2e, `bjoern` keine.
- **Auswahl:** Innerhalb einer Art werden die Modelle wie Karten gezogen. Ein Modell kommt erst doppelt vor, wenn alle der Art vergeben sind, und dann in anderer Hemdfarbe. `gast_13` und `_14` gibt es nie doppelt. Für getauschte Figuren der dichten Menge gilt das nicht.
- **Auffällige Teile** kommen nach Kapitel 11 zufällig dazu. Nur `gast_13` trägt seine Basecap immer, sie lässt sich wie jede andere klauen. Getauschte Figuren der dichten Menge und der Kopfstand-Gast tragen keine. Unter Hut und Basecap sitzt eine flache Fassung der Haare. Ein auffälliges Teil blendet aus, was an derselben Stelle sitzt: Brille (`gast_02`, `_22`), Stirnband (`_10`), Perlenkette (`_06`), Halstuch (`_20`).
- **Feste Plätze im Club:** Die zwei, die sich dauerhaft prügeln, sind `gast_13` und `_14`. Bierpong spielen `gast_08`, `_12`, `_15` und `_22`, kopf steht `gast_05` mit dem Hemd #5a5770.
- **Ziele der Beleidigungen (Kapitel 11):** Bau, Glatze, große Nase und Stimme stehen je Modell in `werte/figuren.cfg`. Als Glatze zählen `gast_07`, `_11`, `_12` und `_24`, solange nichts den Kopf bedeckt. Bei den übrigen Figuren gelten Udo, Spitzer und die Roadies als dick, Kai, Holger und Bio-Bernd als dünn, Albrecht und `roadie_3` als Glatze.

**Unterwäsche** haben alle Figuren, die sich ausziehen lassen, in elf Arten, je Figur zufällig. Schnitte und Farben stehen in `skripte/figuren/entkleidung.gd`.

**Lach-Zeichen (L-STORY-04)**

- `bilder/lachen.png`, 256 × 256 Pixel, durchsichtiger Hintergrund, gezeichnet in `quellen/logo.py` wie das Heul-Emoji: ein Achteck #fdce64 mit 18 Pixel dickem Rand #24082e, die Augen zwei zugekniffene Winkel, der Mund weit offen #5c1a24 mit einer Zahnreihe #f2e9e4, links und rechts eine eckige Träne #84defd.
- Im Spiel ein `Sprite3D`, 25 cm groß (`pixel_size` 0,00098), unbeleuchtet, immer zur Kamera gedreht, von Wänden und Figuren verdeckt. Die Unterkante schwebt 10 cm über Scheitel oder Kopfbedeckung, beim Kopfstand-Gast über den Füßen. Ab 20 m Abstand ist es ausgeblendet.
- Es springt auf, sobald der Gast loslacht: in 0,2 s von 0 auf 30 cm, in weiteren 0,1 s zurück auf 25 cm. Danach wippt es einmal je Sekunde 2 cm auf und ab. Hat der Gast eine Sprechblase, steht es links daneben.
- Wer gelacht hat, geht nicht in die dichte Menge zurück, sondern bleibt mit dem Zeichen stehen (Kapitel 12). Beim Umhauen zerspringt es in sechs gelbe Dreiecke.

**Dichte Menge**

- Sechs Modelle ohne Skelett sind vereinfachte Fassungen fester Gäste, damit der Tausch nicht auffällt: `menge_1` bis `_3` nach `gast_01`, `_05`, `_09`, `menge_4` nach `gast_15`, `menge_5` und `_6` nach `gast_19`, `_22`. Anteile 17, 17, 16, 25, 13 und 12 %, das ergibt die Mischung aus Kapitel 12. Kleidung, Haare und Haut sind dieselben wie beim Gast.
- Jede Datei enthält vier Netze mit höchstens je 1.500 Dreiecken. Zu sehen ist immer nur eines:

| Netz | Haltung | Hüpfen im Shader (Tempo, Höhe) | Wann |
|---|---|---|---|
| `grund` | `menge_1`, `_4` und `_6` jubeln: beide Arme hoch, Fäuste geballt, Mund offen. `menge_2`, `_3` und `_5` tanzen: Arme angewinkelt, Hüfte zur Seite, Knie gebeugt | 7 rad/s, 9 cm | sonst |
| `fistus` | wie `grund` mit Fistus' Kopf | 7 rad/s, 9 cm | Erscheinung „Gäste mit Fistus' Gesicht", Trip |
| `lachen` | Oberkörper 15° nach vorn, Mund weit offen, Augen zugekniffen. Ein Arm zeigt gestreckt mit dem Zeigefinger nach vorn, 5° über der Waagerechten, bei `menge_1`, `_3`, `_4` und `_6` der rechte, sonst der linke. Die andere Hand hält den Bauch | 16 rad/s, 2 cm | Eröffnung, 11 bis 15 s |
| `muede` | Schultern hängen, Kopf 15° schief, Augen halb zu, Mund ein Strich. Ein Arm mit schlaffer Hand nur bis auf Schulterhöhe gehoben, der andere hängt | 2,5 rad/s, 2 cm | Schlussgag |

- **Eröffnung:** Während der Durchsage (4 bis 11 s) ist die Musik aus, die Höhe des Hüpfens steht auf 0. Ab 11 s wechseln die sechs Modelle im Abstand von 0,1 s zu `lachen`. Alle Figuren sind so gedreht, dass der Arm auf Fistus am Pult zeigt. Figuren mit Skelett spielen `auslachen`. Bei 15 s geht es zurück zu `grund`.
- **Schlussgag:** Bei jeder Wiederholung wechseln weitere Modelle zu `muede`: beim zweiten Mal `menge_5` und `_6` (25 %), beim dritten `menge_4` (50 %), beim vierten `menge_3` (66 %), beim fünften alle. Figuren mit Skelett spielen ab dem zweiten Mal `jubeln` mit halbem Tempo, beim fünften `benommen`.
- **Große Prügelei:** Acht der Modelle (`SCHLAEGER` in `menge.gd`) haben vier Haltungen als eigene Netze (`menge_hieb1_…` bis `menge_hieb4_…`): ausholen, zuschlagen, Deckung, getroffen. Die vorderen Reihen stehen sich damit paarweise gegenüber, das Spiel wechselt alle 0,15–0,25 s die Haltung.
- All das tauscht nur `MultiMesh.mesh`, Tempo und Höhe sind Werte im Material. Die Hemdfarbe steckt in `INSTANCE_CUSTOM`, Hemdflächen haben Alpha 0 (Kapitel 1). Der vorhandene Shader `menge.gdshader` erkennt das Hemd noch an Weiß und wird mit den neuen Modellen umgestellt.

### Farben

Gemessen in den Vorlagen, also mit Licht. Die Grundfarben im Modell sind heller und so einzustellen, dass im Bild diese Werte herauskommen.

**Prüfen** an der Titelszene: Median eines Felds von 7 × 7 Pixeln auf einer Fläche, umgerechnet mit `lab()` aus `quellen/vergleich.py`. Für jede geprüfte Fläche sitzt ein `Marker3D` namens `messpunkt_…` mitten auf der hellsten freien Stelle, seine Lage im Bild liefert `Camera3D.unproject_position`. Das Foto schreibt alle Punkte als JSON daneben. Haut, Faust, Haare, Hemd, Krawatte, Hawaiihemd, Tisch, Boden und Clubwand dürfen höchstens ΔE 15 (Abstand in CIELAB) vom nächsten der drei Töne abweichen. Der Rest nach Augenmaß.

| Teil | Hell | Mittel | Dunkel |
|---|---|---|---|
| Haut Fistus, Bild 1 | #cc8d73 | #be8065 | #7b4b3b |
| Haut Fistus, Bild 2 | #dc855f | #c47a5b | #85544a |
| Faust | #f8b597 | #cd8a6a | #6a3924 |
| Haare | #6b3628 | #542f21 | #200d05 |
| Hemd | #edd1d0 | #ab877e | #735147 |
| Hemdflecken | #aa7961 | #a98174 | #7a5343 |
| Krawatte | #8e120c | #810e08 | #590300 |
| Hawaiihemd, Grund / Blüten / Kleckse | – / #d89c25 / – | #315a6f / #ad7d23 / #d34d32 | #272d3e / #603431 / – |
| Gast im Hawaiihemd: Khakihose | #83613d | #6d4e2c | #493219 |
| Gast im Hawaiihemd: Haut | #e1987d | #b67157 | #854d3d |
| Albrecht: Haut | #b87f7f | #8d4e6e | #703f54 |
| Albrecht: Tanktop | #653b4c | #4e324a | #462e44 |
| Bärtiger: Pulli | – | #503331 | #30222e |
| Roter Becher | #cb4546 | #a3191e | #7c0203 |
| Dose, blau | – | #33385b | #141a34 |
| Whiskyflasche | #a76130 | #742b05 | #521802 |
| Bierflasche braun | – | #4b2b24 | #3a1806 |
| Bierflasche grün | – | #574c36 | #1f2c03 |
| Bong | #59660e | #384105 | #1c2401 |
| Gras | #947563 | #604c2f | #322713 |
| Pilz, Hut / Stiel | #c89c74 / #e6b894 | #713c1f / #c59675 | #471d06 / #7f563a |
| Pulver auf dem Tisch | #fae3e3 | #e0bdbd | – |
| Tisch, Holz | #9c5b39 | #734934 | #421f0d |
| Boden im Club | #8f5037 | #6f3b24 | #4d2b0c |
| Clubwand und Decke, lila | #b831cc | #912ca5 | #602183 |
| Clubwand rechts, magenta | – | #8a3665 | #5f2354 |
| Clubwand hinten, blau / türkis | – | #5247c0 / #296f78 | #543152 / #26424d |
| Bierfass | #937577 | #695055 | #32212e |
| Sofa | #78554b | #40281e | #1e110c |
| Lampe | #fdce64 | #fba94f | #f38042 |

- **Pillen:** gelb #fdd668, blau #438ea6, rosa #f9bdb9, orange #ef9136, violett #b799b5, rot #782e1c.
- **Laser:** türkis #84defd, pink #ad41f0. **Lichtkegel:** #feefd0.
- **Logo:** Fläche #fadeb8 und #f0ceaa, Rand #24082e.

**Grundfarben der übrigen Bereiche,** ohne Licht, so wie sie im Modell stehen:

| Bereich | Ding | Farben im Modell |
|---|---|---|
| Vorplatz | Fassade des Clubs | Putz #4c4058, Sockel und Fensterstürze #373044 |
| Vorplatz | Brandmauer, Hauswand im Westen | Backstein #5c4038, Fugenbänder #46302c |
| Vorplatz | Asphalt | Fläche #3e3f4c, Flicken #33343f, Bordstein #6a6972 |
| Vorplatz | Müllcontainer | Wanne #35604c, Deckel #27453a, Rost #7a4a2c |
| Vorplatz | Dixi-Klos | Wände #3b6a78, Rahmen und Dach #b9b4a6, Tür #31555f |
| Vorplatz | Imbisswagen | Blech #85443a, Streifen und Klappe #d2c4a4, Theke innen #8f6a42 |
| Vorplatz | Bushaltestelle | Gestell und Dach #4a525c, Bank #7a5636, Fahrplankasten #c9a23a |
| Vorplatz | Geparkte Autos | erstes #6e3436, zweites #34506a, drittes #65665a |
| Vorplatz | Kombi | Lack #7a6844, andersfarbige Türen #5c5a48, Kofferraum innen #3a343c |
| Vorplatz | Bauzaun | Gitter und Rohre #7c828a, Betonfüße #5e5a56 |
| Vorplatz | Holztor, Zaun im Hinterhof | Bretter #6b4c34, Querlatten #533a29, Beschläge #4a4448 |
| Vorplatz | Kleines am Eingang | roter Teppich #7c2834, Absperrband #d8aa34, Pfosten #8a8f98 |
| Vorplatz | Lastenrad, Klapptisch | Rahmen #5c6a40, Kiste #7a5a38, Tischplatte #8a8272 |
| Vorplatz | Einkaufswagen, Grill, Laterne | Draht #8a8f98, Kessel #33343f, Mast #4a525c |
| Vorplatz | Türen | Club-Eingang #3a3648, Notausgang #3f4a48, Griffe #8a8f98 |
| Vorplatz | Mülleimer, Mülltonnen, Standaschenbecher | Mülleimer #4f5a58 (überall), Tonnen #3c4044, Standaschenbecher #7d838c |
| Vorplatz | Campingstühle, Palmen | Stoff #5f4a6e, Blätter #5a6238, Töpfe #7a4c38 |
| Klos, Raucherhof | Fliesen | Wand oben #66786f, Wand unten #3c5a50, Fugen und fehlende Fliesen #33443e |
| Klos, Raucherhof | Boden der Klos | Fliesen #4a5450, nasse Stellen #363f3d |
| Klos, Raucherhof | Kabinen | Wände und Türen #5a4660, Griffe und Rohre #8c939c |
| Klos, Raucherhof | Becken und Schüsseln | Keramik #cfd2c6, Dreckrand #8a7a4c |
| Klos, Raucherhof | Raucherhof, Mauer | Backstein #5e4440, Holzzaun darauf #4f3b2e |
| Klos, Raucherhof | Raucherhof, Boden | Betonplatten #47454e, Fugen #35333c |
| Klos, Raucherhof | Bierbänke | Holz #86592f, Gestell #3f5a48 |
| Klos, Raucherhof | Heizpilz | Metall #7d838c, Schirm #5c6068 |
| Klos, Raucherhof | Gartenzwerg | Mütze #a3362e, Jacke #3a5480, Bart #d8d0c2 |
| Backstage | Flur | Wand oben #666c74, Wand unten #424d58, Boden #4a4a4c |
| Backstage | Türen und Rohre | Türen #54453e, Rohre an der Decke #7c6a58 |
| Backstage | Kisten | Flightcase #3c3e4c, Kanten und Ecken #9aa1ab, Holzkiste #7a5a38 |
| Backstage | VIP-Raum | Wand #5a2c46, Teppich #4a2844, Sofa #d6cec4, Flecken darauf #a58d62 |
| Backstage | Garderobe | Wand #6e4650, Boden #5a4032, Schminktisch #8a6038 |
| Backstage | Garderobe, Kleines | Bilderrahmen #b98d3c, T-Shirt-Kartons #8c6c48, Plattenkoffer #39485c |
| Backstage | Lager | Wand #5e5848, Boden #48443e, Regale #66503a |
| Backstage | Bierkästen, Sackkarren | Kasten #7a3430, Karre #3f5c6e |
| Bühne | Vorhang | goldener Stoff #8a682c, Falten #604820 |
| Bühne | Bühnenboden | Bretter #4e3a44, Vorderkante #3a2f3d |
| Bühne | DJ-Pult | Front #382c4e, Platte #4a3c60, Geräte #22202c |
| Bühne | Lautsprechertürme, Boxen | Gehäuse #322e44, Membran #46405a, leuchtende Ringe #c23bff |
| Bühne | Schlagzeug | Kessel #6b2f56, Becken #b8944a, Gestell #8c93a0 |
| Bühne | Nebelmaschine | Gehäuse #42464f, Düse #9aa1ab |
| Bühne | Pyrotechnik | Rohr #54484c, Warnstreifen #d8aa34 |
| Bühne | Treppe, Absperrgitter | Stufen #46404c, Gitter #8c93a3 |
| Bühne | Pappaufsteller | Rückseite #8c6c48 |
| Club, Ergänzung | Theke | Front #573a30, Platte #6e4a34, Fußleiste aus Messing #a5823f |
| Club, Ergänzung | Schnapsregal | Holz #46302a, Rückwand #6a4436 |
| Club, Ergänzung | Garderobe am Eingang | Tresen #55463e, Streifenvorhang #6e6a86 |
| Club, Ergänzung | Buffet | Tischdecke #8a8272, Essen #6b6a34, Schimmel #5f8a72 |
| Club, Ergänzung | Leuchtplatten der Tanzfläche | im Wechsel #4a2f66, #5e2c52 und #2a4c5a (Material Leuchten), Fugen #2e2838 |
| Club, Ergänzung | Backstage-Tür | Holz #6a4a34, Rahmen #4e382c |
| Club, Ergänzung | Empore, Decke | Dachbalken #3e2c34, Stoffbahnen #4a2f5c, Geländer #46405a |
| Club, Ergänzung | Stehtische, Bierpong-Tisch, Hocker | Platten #6e4a34, Gestelle #42464f |
| Club, Ergänzung | Jackenständer | Gestell #4a4448, Jacken aus den Hemdfarben der Gäste |
| Club, Ergänzung | Podest von Vivi | Stufe #4a4460, Jannik #8d8aa0 |

- **Große Flächen** (Wände, Böden, Fahrzeuge, Vorhang, Gehäuse der Boxen) liegen in CIELAB bei Helligkeit 20 bis 49 und Buntheit höchstens 40. Fistus' Haut hat 72, die schwarzen Shirts von Security und Roadies haben 8 und 11, beides hebt sich davon ab. Heller, dunkler oder bunter sind nur kleine Dinge und das weiße Sofa im VIP-Raum. Neue Dinge halten sich daran, nachgerechnet mit `lab()`.
- Erreicht ein Bereich seine Messwerte nicht, wird das Licht geändert, nicht die Grundfarbe.
- Kleine Dinge ohne eigene Zeile haben die übliche Farbe ihres Vorbilds.
- Vom selben Ding nebeneinander (Bretter, Kisten, Fliesen) weicht jedes zweite um ±4 % in der Helligkeit ab. Pult und Boxen aus der Probeszene sind dunkler und bekommen die neuen Werte.

**Kleidung**

| Teil | Farben im Modell |
|---|---|
| Hut | Filz #3a2e44, Band #7a2f2d |
| Basecap | vorn #a8a29c, hinten #6b2a3e, Schirm #26263a |
| Fahrradhelm, Headset | #3f7d5a / #1a1a22, wie bei Bio-Bernd und Holger |
| Pylon | #e2561f, zwei Streifen #f2efe8 |
| Brautschleier | #f4f0ea, halb durchsichtig, Haarkranz #d8c8d0 |
| Sonnenbrille | Gestell #1a1a22, Gläser #3a2a55 |
| Taucherbrille | Gummi #2f8fa8, Glas #9fd0d8 |
| Blumenkette | Blüten #d8457a, #f0b030 und #f2efe8 im Wechsel |
| Pulli von Leopold von Schnöselburg | #f0ead8, Ärmel vorn verknotet |
| Klobrille | #ece8de, Scharniere #9aa1ab |
| Armbinde | #e0b030, Schrift #17171d |
| Bändchen | je Arm drei, Reihe aus #ff5fb0, #2fb8b0, #f0c24a und #8fc43a |
| Schwimmflügel | #f29a1e, Ventil #fff0d8 |
| Verband | #efe6da, ein Fleck #a3191e |
| Partyhütchen | #ff3fae mit Punkten #fdce64 |
| Regenschirme | reihum #c4283a, #f0c24a, #2fb8b0 und #ff5fb0 |

Unterhosen und Fundstücke dürfen grell sein, sie sollen auffallen. Muster sind Vielecke im Netz: je Unterhose 8 bis 12 Stück, 5 bis 7 cm groß.

### Licht (L-GRAFIK-04)

**Nahlicht überall:** Ein schwaches warmes Punktlicht (#ffd9b8, Stärke 0,8, Reichweite 2,5 m) hängt an der Ich-Kamera, 0,35 m nach rechts und 0,25 m nach oben versetzt. Fäuste und Gesichter vor Fistus sind dadurch warm, der Hintergrund bleibt kühl, wie auf den Bildern. In der Probeszene ausprobiert, bei Stärke 1,6 überstrahlt das Hemd.

| Zone | Grundlicht | Lichtquellen |
|---|---|---|
| Vorplatz | Nacht, #2a2f5a, Himmel #0d0a1e bis #2a1f4a, schwaches Mondlicht #8fa4d8 | Neonschild pink #ff3fae und türkis #2fe6d8, flackernde Laterne #ffb46a, Scheinwerfer des Kombis #fff0c8, grünes Notausgangslicht #3fe08a im Hinterhof, zuckende Röhre am Imbisswagen |
| Club | dunkles Lila #7a4bb0, wenig | Punktlichter lila, pink und türkis, die alle 8 Takte tauschen. Warme Inseln: Stehlampe, Schnapsregal, Lichtkegel an der Backstage-Tür, Lichterketten. Punkte der Discokugel, Laser |
| Klos / Raucherhof | #cfe8d0, kalt | grünliche Röhren / Nachthimmel, warme Lichterkette, oranger Heizpilz |
| Backstage | #6b7078, kühl | Leuchtstoffröhren, eine flackert. VIP-Raum rot-pink, Garderobe mit warmen Spiegelbirnen, Lager gelblich |
| Bühne | wie Club | Gegenlicht lila von hinten, weißer Verfolger auf Udo, Laser, Stroboskop höchstens 3 Blitze je Sekunde |
| Trip | wechselnd | Farbton wandert in 12 s einmal rundherum |

- Höchstens 6 Lichter mit Schatten im Bild, übrige ohne. Laser und Lichtkegel sind Geometrie. Bewegte Lichter bekommen `light_volumetric_fog_energy = 0`, sonst ziehen sie Schlieren.
- **Randlicht:** Jede Zone stellt am gemeinsamen Material `Farbe` die Werte `links` und `rechts` ein: draußen pink und türkis, im Club und auf der Bühne pink und warm, im Backstage kühlweiß #cfd8e8 und warm. Im Trip wandert der Farbton mit.
- **Himmel und Nebel:** draußen leichter Dunst über dem Asphalt, im Club volumetrischer Nebel wie in der Probeszene.
- **Nasser Asphalt:** Pfützen sind Flächen mit Rauheit 0,05 über Asphalt mit 0,35. Spiegelungen kommen aus einer einmal berechneten `ReflectionProbe` je Bereich, in Stufe Hoch zusätzlich aus `ssr_enabled`.

### Materialien

| Name | Eigenschaften |
|---|---|
| Farbe | Vertexfarbe, zweifarbiges Randlicht mit Stärke 0,45. Rauheit und Glanz kommen aus der Stoffklasse in den UV-Werten: Standard, Metall, Lack, Leder, Stoff, Haut, Holz, Glas, Nässe, Gummi, Haar, Putz (`shader/stoffe.gdshaderinc`). Dazu eckige Flecken, Kratzer und Schmutz aus der Rechnung, ohne Bildtexturen |
| Flecken | wie Farbe, dazu Stufe und drei Zähler für Blut, Bier und Kotze an Hemd, Krawatte und Fäusten von Fistus (Kapitel 10), ein vierter namens `nass` nur an seiner Hose |
| Metall | Rauheit 0,35, metallisch 0,6: Bierfass, Dosen, Geländer |
| Glas | halb durchsichtig, Rauheit 0,08, helles Randlicht. Flüssigkeit als eigenes Netz darin |
| Leuchten | unbeleuchtet, Stärke 1,25: Neon, Birnen, Glut, Laser |
| Spiegel | Discokugel. Echte Spiegel siehe Kapitel 13 |
| Nass | Asphalt, Pfützen |
| Menge | wie Farbe, Hemdfarbe und Bewegung je Figur |
| Ruß | jede Sache kann auf Schwarz überblenden (Feuer) |
| Feuer | acht bis zwölf eckige Zacken im Material Leuchten, unten #fdce64, dann #fba94f, oben #f38042. Sie steigen auf und schrumpfen dabei. Dazu ein flackerndes warmes Licht ohne Schatten und eckige Rauchstücke #24082e. Die Fontäne der Pyrotechnik benutzt dieselben Zacken |

**Nasse Hose (L-ASO-10):** Fistus' Hose hat die Grundfarbe #2e2c36. Der Zähler `nass` von 0 bis 1 blendet darauf einen festen Fleck ein:

- **Form:** im Schritt 22 cm breit, an den Innenseiten beider Beine bis zum Saum, am Knie 12 cm, unten 6 cm breit, mit eckigem Rand. Der Fleck ist ins Netz geschnitten. Jede seiner Flächen trägt in `UV.x` den Wert, ab dem sie nass ist: Schritt 0,05, Knie 0,5, Saum 1. Alle übrigen tragen 2. Randflächen tragen zusätzlich `UV.y` = 1.
- **Farbe:** nasse Flächen #17161b mit Rauheit 0,2, sie glänzen also. Außen läuft ein 1,5 cm breiter Rand in #5a5236, sonst fiele der Fleck auf der dunklen Hose kaum auf.
- **Verlauf:** Macht er sich in die Hose, steigt `nass` in 1,5 s von 0 auf 1, der Fleck läuft nach unten. In den letzten 15 der 90 s sinkt er wieder auf 0, der Fleck trocknet von unten her. Löscht Kapitel 8 alle Wirkungen (Niederlage, geladener Stand, Blackout), steht er sofort auf 0, und die übrigen Folgen enden mit ihm. Im Spielstand steht er nicht.
- Zu sehen ist er in der Ich-Sicht beim Blick nach unten, im Spiegel, in Szenen und auf den Fotos (Kapitel 18).

### Räume füllen (L-GRAFIK-04, L-GRAFIK-05)

- Jede Ansicht hat drei Ebenen: vorn etwas Angeschnittenes (Tisch, Kiste, Pfosten), in der Mitte Figuren, hinten Lichter oder Umrisse.
- Je 9 m² Boden liegen mindestens zwei Kleinteile (Becher, Flasche, Konfetti, Kippe, Pfütze). Unbenutzbares gleicher Art ist je eine MultiMesh, sonst reichen die Zeichenaufrufe aus Kapitel 3 nicht. Keine Wand ist länger als 4 m leer.
- **Club zusätzlich:** Empore mit Geländer und Umrissen tanzender Leute, Dachbalken, Stoffbahnen, Lautsprechertürme mit lila Ringen, Konfetti in der Luft.
- **Tische:** rote Becher, Flaschen, Dosen, Aschenbecher überall. Bong, Tütchen, Pillen, Pulver und Pilze nur dort, wo es sie nach Kapitel 11 gibt.

**Feinschicht der Räume:** `RaumFein` verteilt die Kleinteile der Halle, der Anbauten, der Bühnenseiten und der Möbel, `BackstageMehr` die zweite Schicht im Backstage. Beide haben keine Kollision und keinen Schatten, sind in Kacheln von 4 bis 13 m zerlegt (große Einzelstücke bis 30 m) und verschwinden je nach Stück ab 13 bis 34 m. Sie hängen unter den Knoten ihrer Räume und gehen mit ihnen aus. Was umfallen kann, trägt seine Feinschicht am eigenen Netz (`RaumFein.dazu`).

**Freie Wandflächen** stehen als Rechtecke in `HallenFein.FREI`, `HallenFein.HOF` und `BackstageMehr.FREI`. Nur dort hängt `Wandwerk` Schallplatten, Fotos, Pässe, Kabelrollen, Ventile und Regale auf. Ein neues Schild verlangt, das Rechteck an seiner Stelle zu streichen.

**Backen:** `quellen/raum_netze.gd` schreibt `modelle/raum_fein.res` und `modelle/backstage_mehr.res`.

### Logo und Schriften (L-GRAFIK-08, L-ZONE-13)

- **Logo:** Buchstaben als eigene Vielecke in einem Python-Skript: eckig, leicht unterschiedlich groß, abgeschrägte Ecken, zwei bis vier kurze Risse je Buchstabe. Fläche #fadeb8, unten ein schmaler Schatten #b98f6b, dahinter ein dicker Rand #24082e, der alle Buchstaben verbindet. Die Zeilen sind um 5° gegen den Uhrzeigersinn gedreht. Buchstabenhöhen in Bild 1, bezogen auf den letzten der Zeile: FISTUS 1,33 · 1,08 · 1,12 · 1,05 · 0,97 · 1, FEST 1,27 · 1,13 · 1,11 · 1. Gebraucht werden A B D E F H I N O R S T U, damit gehen auch die Zonentitel.
- **Ausgabe:** transparente PNG: `bilder/logo.png` in 2.048 Pixel Breite für Menü und Steam, `titel_draussen`, `titel_drinnen`, `titel_hinten` und `titel_oben` in 1.024 Pixel Breite, `heulen` und `lachen` in 256 × 256. Alle liegen schon in `bilder/`, ebenso `titelbild.png`.
- **Schrift in der Welt:** Neon, Schilder und Aufdrucke auf Kleidung sind `TextMesh` in Bungee mit Tiefe 0, das kostet 25 bis 35 Dreiecke je Buchstabe. „UDOPIA" besteht am Ende aus sechs Teilen mit eigenen Bruchkanten (`neonschild.gd`). Ein eigenes Netz haben bei „Spitzer's Schuppen" ein P in „Schuppen" und das herunterhängende „'s". Aufdrucke hängen am Brustknochen. Lange Texte auf Papier, Tafeln und Kartons sind `Label3D` in Courier Prime mit `shaded = true`, Kritzeleien in Lilita One.

| Schrift | Wofür |
|---|---|
| Lilita One | Sprechblasen, Menüs, Hinweise. Hat Groß- und Kleinbuchstaben, GROSS Geschriebenes fällt auf |
| Bungee | Neon und Schilder in der Welt, Einblendungen („SKILL FREIGESCHALTET", Mischungen, Bossnamen) |
| Courier Prime Bold | Amtsdeutsch: Punkte, Tafeln, Urkunde |
| Pacifico | nur Albrechts Tattoo „Mutti" |

Alle vier stehen unter der SIL Open Font License und enthalten Umlaute, ß, „ ", × und € (geprüft). Das Heul-Emoji aus A.17 fehlt ihnen, es ist ein eigenes kleines Bild aus `quellen/logo.py`.

**Farben der Oberfläche:** Text #fadeb8 mit Rand #24082e, Auswahl #ff3fae. Sprechblasen #fff8ec, Krawatte #c2141c mit hellem Text, Blondie #f7a6c8, Riesenkopf #fdce64.

### Titelszene (L-GRAFIK-02, L-GRAFIK-06)

`szenen/titel.tscn` stellt Bild 1 nach. An ihr wird gemessen, und aus ihr entstehen die Bilder für Steam (Kapitel 5). Startwerte aus der Probeszene: Kamera mit Sichtfeld 58° von (0 | 1,50 | 3,3) auf (0,06 | 1,33 | 0), Fistus bei (0,78 | −0,04 | 1,72) um −20° gedreht, Gast im Hawaiihemd bei (−1,75 | 0,45 | 0,3) um 62° gedreht.

Fistus in Stufe 4 schlägt in der Pose `titelpose` mit der rechten Faust in die Kamera und hält links die Whiskyflasche hoch. Der Gast fliegt rückwärts, aus seinem Becher schwappt Bier. Maßgeblich ist die Lage im Bild, gemessen an Bild 1 in Prozent von links und von oben, Spielraum ±5:

| Was | Lage |
|---|---|
| Fistus: Gesicht ohne Haare / Faust / Flasche | Mitte 68, 34 / 34–65, 49–87 / Mitte 91, 21 |
| Fistus: Krawatte | 70–81, 55–95 |
| Gast im Hawaiihemd: ganz / Kopf / Becher | 4–39, 37–77 / Mitte 16, 45 / Mitte 30, 40 |
| Albrecht im Lichtkegel, davor drei Liegende | 49, 33 und 48, 42 |
| DJ am Pult / rechts daneben zwei Lautsprechertürme | 42, 22 / 47, 21 und 54, 21 |
| Jubelnde Frau mit zwei roten Bechern über der Menge | 81, 13 |
| Discokugel, Lichterkette | 54, 6 und oben rechts |
| Kopfstand-Gast am Bierfass | 6, 28 |
| Zwei Prügelnde / Bärtiger auf dem Sofa / Stehlampe | 88, 59 / 94, 78 / 98, 46 |
| Tisch vorn links | 0–50, ab 66 nach unten, die hintere Jannik fällt nach rechts ab |
| – Bong, Gras, Pilze, Pillen, Aschenbecher, Pulver | 5, 70 / 12, 77 / 4, 88 / 15, 93 / 21, 83 / 27, 90 |
| – drei rote Becher / drei Flaschen / Dose | 13, 63 und 33, 83 und 37, 92 / 1, 65 und 15, 70 und 24, 75 / 47, 94 |
| Logo, nur im Steam-Bild | 11–41, 2–35 |

Dazwischen steht die dichte Menge. Die Titelszene entsteht in Meilenstein 14 zusammen mit den Bildern für Steam, dann gibt es alle Modelle.

### Vergleich mit den Vorlagen

`python3 quellen/vergleich.py <screenshot> <vorlage> <ziel.png>` legt beide Bilder nebeneinander und gibt Messwerte aus (Helligkeit und Buntheit in CIELAB, Farben als Anteil der Pixel). Mit `titel` oder `ich` als viertem Wert prüft es die Ziele aus der Tabelle und endet mit Code 1, wenn eines verfehlt ist.

| Wert | Bild 1 | Bild 2 | Probeszene | Ziel Titelszene | Ziel Ich-Sicht im Club |
|---|---|---|---|---|---|
| Dunkelste 10 % | 12 | 13 | 15 | 8–17 | 6–17 |
| Mittlere Helligkeit | 31 | 34 | 26 | 27–38 | 20–36 |
| Hellste 10 % | 68 | 71 | 52 | 60–76 | 50–76 |
| Buntheit | 29 | 30 | 40 | 24–36 | 22–38 |
| Lila | 17 % | 20 % | 65 % | höchstens 35 % | höchstens 50 % |
| Warm (Rot, Orange, Gelb) | 55 % | 48 % | 18 % | mindestens 38 % | mindestens 20 % |

**Diese Bilder zählen im Club:** Tanzfläche, Theke und Chill-Ecke aus der Ich-Sicht (`zone2_tanz`, `zone2_theke`, `zone2_chill` in `tests/fotos.cfg`), mit Händen und Anzeige, ohne Blase der Krawatte. Alle drei müssen mit `ich` Code 0 ergeben. Empore und der Platz vor Albrecht liegen dunkler, dort gilt die Regel für die übrigen Orte. Die Halle hat dafür Grundlicht 1,5 und um 40 % stärkere warme Lampen, dazu eine vor der Theke.

Für den übrigen Club, Vorplatz, Klos, Raucherhof, Backstage und Bühne gilt nur: mittlere Helligkeit mindestens 14, hellste 10 % mindestens 40, damit nichts absäuft.

Dazu kommt die Sichtprüfung: Figur, Licht, Menge und Tiefe wirken wie aus derselben Welt wie die Vorlagen. Die Grafik selbst wird im Testspiel freigegeben (Kapitel 25).

**Was der Probeszene noch fehlt:** alles ist zu lila und zu gleichmäßig hell. Fistus' Kopf ist zu klein und zu schmal, Augen und Haarzacken zu klein, die Brauen verschwinden. Der Faust fehlen Knöchel und Fugen, dem Hemd Falten und Fleckenformen. Die Menge ist zu bunt und zu deutlich, der Chef zu schmal, der Raum zu leer.

## 22. Inhaltslisten

### Übersicht

| Liste | Einträge | Regeln in Kapitel |
|---|---|---|
| Gegner | Jannik, Kai, beide huckepack, Bio-Bernd, Greta, Spitzer, Security mit und ohne Schlagstock, Albrecht, Roadies, Holger, Udo, dazu Gäste nach ihrer Art und eingebildete Gegner | 12, 13, 15 |
| Weitere Figuren | Gast im Hawaiihemd, Mann im Dixi, Schläfer im Bananenkostüm, schlafender Bärtiger, Kopfstand-Gast, vier Bierpong-Spieler, Leopold von Schnöselburg, Vivi Vibes, Pärchen, Till, Trommler | 12 |
| Substanzen | Bier, Schnaps, Cannabis, Kokain, Pilze, bunte Pillen, dazu Gin, Bio-Hanfschnaps und Reste | 9 |
| Waffen | Fäuste, Tritt, Flasche, zersplitterte Flasche, Dose, Becher, Geworfenes, Kopfnuss, Messer, gepackter Gegner, Amoklauf | 10 |
| Gegenstände | Kapitel 11, Tabelle „Die Hand" | 11 |
| Kleidung | L-ASO-12 | 11 |
| Orte | vier Zonen mit ihren Bereichen, acht Aufwach-Orte | 14, 9 |
| Musik, Geräusche, Stimmen | neun Stücke und Listen | 20 |
| Sprüche | Anhang A des Lastenhefts und die Listen unten | 13, 17 |

Alle Sprüche und Aufschriften dieses Kapitels außer dem Abschnitt „Shopseite" stehen wie Anhang A wörtlich in `texte/deutsch.txt`. Der Test aus Kapitel 6 prüft beide Quellen: hier jeden Text in Anführungszeichen ab der nächsten Überschrift.

### Hinweise der Krawatte (L-KRAW-01, L-START-03)

Jeder kommt höchstens einmal im Spiel. Wer die Aktion schon von selbst gemacht hat, bekommt den Hinweis nicht mehr.

| Anlass | Satz |
|---|---|
| Kofferraum im Blick, unter 8 m | „Da steht Bier. Es gehört jemandem. Also dir. {taste:benutzen}." |
| Gast mit Getränk unter 3 m | „Der hält dein Bier. Nimm es ihm weg. {taste:benutzen}." |
| Dritter Gast unter 3 m | „Frag ihn nach 'ner Kippe. {taste:schnorren}. Er sagt nein. Das ist der Spaß daran." |
| 60 s nach dem Pflicht-Bier | „Sag ihm, was du denkst. {taste:beleidigen}. Denk vorher bloß nicht nach." |
| Warteschlange unter 6 m | „Vielleicht kennt einer unser Lied. {taste:lied}. Vielleicht lachen sie auch. Dann merk dir die Gesichter." |
| Drei Räume einer Zone betreten, Karte noch nie gezückt | „Verlaufen? Du kritzelst doch alles auf deinen Bierdeckel. {taste:karte}." |
| Harndrang ab 50 % | „Du musst mal. {taste:pinkeln} halten. Wohin, ist Geschmackssache." |
| Leeres Gefäß in der Hand | „Leer? Dann ist sie jetzt ein Argument. {taste:werfen}." |
| Mülleimer unter 3 m | „Da drin liegt Abendessen. {taste:benutzen}." |
| Tür ohne Hawaiihemd unter 6 m | „Die kennen dein Hemd. Also brauchst du ein anderes. Ganz hinten in der Schlange steht eins." |
| Gast im Hawaiihemd unter 5 m | „Blumen. Grässlich. Perfekt. Hau ihn um und nimm es ihm weg." |
| Hawaiihemd angezogen | „Und jetzt stell dich hinten an. Ja, wirklich. Nur dieses eine Mal. {taste:benutzen}." |
| Beginn der Türprüfung | „Grade stehen. Wasser sagen. Nicht rülpsen. Du schaffst nichts davon." |
| Erste Provokation in der Schlange | „Noch zwei Gemeinheiten, und die prügeln sich von allein. Dann ist die Tür frei." |
| Erste Figur am Boden | „Der braucht seine Hose gerade nicht. {taste:benutzen} halten." |
| Schlafender unter 3 m | „Der schläft. Seine Taschen auch. {taste:benutzen}." |
| Erste Zigarette oder erster Joint im Mund | „Glut im Mund, Müll überall. {taste:schnippen}. Nur so ein Gedanke." |
| Erster Entzug | „Fistus? Ich seh alles so scharf. MACH DAS WEG! Trink was. Irgendwas." |
| Erstes Überschäumen | „Zu viel! Finger in den Hals, {taste:hals}! Oder gute Nacht." |
| Kampf mit Jannik und Kai | „Weich aus, wenn seine Faust leuchtet. {taste:ausweichen}. Der Kleine fängt das schon auf." |
| Kampf mit dem Huckepack-Duo | „Lass sie rennen. Geh erst weg, wenn du ihren Atem riechst." |
| Albrechts Glatze hat ihn zum ersten Mal geblendet | „Der poliert die nur für dich. Wenn sie funkelt, guck auf deine Schuhe." |
| Zapfhahn oder Theke unter 3 m | „Der Hahn läuft auch ohne Wirt. {taste:benutzen}. Warte, bis er wegguckt. Oder nicht." |
| Bierpong unter 4 m | „Zwanzig volle Becher, und keiner trinkt. Eine Schande. {taste:benutzen}." |
| Vivi unter 8 m | „Die filmt dich. Winken wäre nett. Weghauen ist netter." |
| Shake unter 5 m | „Ohne den Shake ist er nur ein dicker Mann ohne Shake. {taste:benutzen}." |
| Erster Roadie fragt nach dem Bändchen | „Ein Bändchen? Gibt's hier nur mit Prügel. Fang an." |
| Packen gelernt | „Pack ihn, {taste:packen}. Wirf ihn, {taste:werfen}. Oder benutz ihn. Er hat ja sonst nichts vor." |
| Erste Raucherpause eines Roadies | „Er macht Pause. Du nicht." |
| Udos Pult unter 4 m | „Seine ganze Apotheke. Nimm sie ihm weg, bevor er sie nimmt. {taste:benutzen}." |
| Lautsprecherturm unter 3 m | „Der Turm wackelt schon beim Hinsehen. Tritt ihn. Mehrmals. {taste:treten}." |
| Wut zum ersten Mal voll | „Es ist so weit. {taste:raserei}. Lass alles raus. ALLES." |
| Umschalt fünfmal in 4 s | „Fünfmal Umschalt? Jetzt will Windows was von dir. Stell das Rennen in den Einstellungen um." |

### Krawatte zu besonderen Anlässen

- **Tür frei beim Aufhetzen:** „LAUF!"
- **Zone betreten:** Club „Riechst du das? Schweiß, Nebel und Kündigungen. Wir sind zuhause." / Backstage „Hinter der Bühne. Hier ist alles umsonst. Vor allem die Zähne der anderen." / Bühne „Da steht er. Der Mann ohne Musikgeschmack. Nimm ihm das Pult weg."
- **Nach einer Niederlage:** „Das war Absicht, oder? Sag, dass das Absicht war." / „Du hast ihn mit dem Gesicht geschlagen. Mehrfach." / „Nochmal. Diesmal mit weniger Hinfallen." / „Ich hab schon bessere Krawattenständer gesehen."
- **Zu brav vor Albrecht:** „Er hat dich GETÄTSCHELT. Geh und tu was Unverzeihliches." / „Süß. Er fand dich SÜSS. Ich kotz gleich Seide." / „Du bist ihm nicht irre genug. Das kann man trinken."
- **Kasten „Aus Mitleid":** „Oh. Sogar der Getränkelieferant hat dich aufgegeben." / „Aus Mitleid. Trink es trotzdem. Trink es GERADE deshalb."
- **Beginn der großen Prügelei:** „Hörst du das? Alle hauen alle. Fistus, das ist unser Lied. Fast."

**Lob und Hetze, zusätzlich zu A.6.** Jede Stufe benutzt auch die Sätze der niedrigeren.

| Stufe | Lob nach einer Schandtat | Hetze nach 60 s Ruhe |
|---|---|---|
| 1 | „Wunderschön. Hau nochmal." / „Siehst du? Gewalt ist auch nur Tanzen mit Kontakt." / „Fein gemacht. Keiner hat's gesehen. Schade eigentlich." | „Der hat dich komisch angeguckt. Nein, nicht der. Alle." / „Du bist nicht betrunken. Die Welt ist zu nüchtern." / „Eine Flasche ist nur ein Hammer, der noch nichts erlebt hat." / „Das war peinlich. Sauf was. Hau wen." / „Du wirkst so ruhig. Bist du krank?" / „Weißt du, was hier fehlt? Ärger." |
| 2 | „Eigentum ist, was man anderen noch nicht weggenommen hat." | „Da drüben lacht einer. Über dich. Vielleicht. Bestimmt." / „Schon wieder nüchtern geguckt. Lass das." |
| 3 | „Mehr. MEHR. Das war ja fast Benehmen!" | „Reiß was ab. Egal was. Egal wem." / „Sechzig Sekunden Anstand! Willst du mich umbringen?" |
| 4 | „WIR SIND NICHT IRRE. DIE ANDEREN SIND NUR ZU WENIGE." | „HAU DAS LICHT. ES GUCKT." / „ICH WILL EIN HEMD AUS HEMDEN." |

**Eifersucht, zusätzlich:** „Wer hat dir den Kotzfleck verdeckt? ICH. Nicht SIE." / „Sie ist kalt, Fistus. Fass sie an. Eiskalt." / „Kein Knoten, keine Tiefe. Nur Schneide."

**Tuscheln ab Stufe 2:** „Fistuuus ..." / „Er hat's gehört ..." / „Hinter dir ... nein, andere Seite ..." / „Dein Hosenstall ..."

### Krawatte und Blondie im Trip (L-MESSER-09)

Feste Reihenfolge, alle 6–9 s ein Paar, danach schweigen beide. Blondie klein und ruhig in Rosa, die Krawatte riesig in Rot.

1. Blondie: „Fistus. Ich bin ein Messer. Trink mal ein Wasser." Krawatte: „SIE SPRICHT?! SEIT WANN SPRICHT SIE?!"
2. Blondie: „Das ist eine Nebelmaschine. Mach mal ein Fenster auf." Krawatte: „FENSTER SIND FÜR LEUTE MIT ZUKUNFT!"
3. Blondie: „Hast du heute schon was Richtiges gegessen?" Krawatte: „ER HATTE EINE FRIKADELLE! EINE HALBE!"
4. Blondie: „Da schreit dich eine Krawatte an. Das ist nicht normal." Krawatte: „ICH SCHREIE NICHT! ICH BETONE!"
5. Blondie: „Du könntest auch nach Hause gehen. Ausschlafen. Jemanden anrufen." Krawatte: „HÖR NICHT HIN! SIE WILL DICH GESUND MACHEN!"
6. Blondie: „Und leg mich bitte weg, bevor sich jemand wehtut." Krawatte: „JA! LEG SIE WEG! ... MOMENT. WIR SIND UNS EINIG?!"

**Riesenkopf, zusätzlich zu A.13:** „UDO HAT DICH NICHT AUF DER LISTE. UDO IST DIE LISTE." / „DEIN LIED HAT DREI TÖNE. UDO BRAUCHT NUR EINEN." / „UDO RIECHT DICH BIS HIER OBEN." / „TANZ, DU MÜLLTONNE! TANZ FÜR UDO!"

### Türsteher

- **Ohne Hemd weggeschubst:** Jannik: „Nein." / Kai: „Hausverbot, du Containerkind!" / Jannik: „Du warst heute schon mal drin." Kai: „Und dann schon mal draußen!"
- **Schandtat auf dem Vorplatz:** „Nicht unser Bereich. Wir sind Tür." / Jannik: „Da pinkelt einer." Kai: „An die Tür?" Jannik: „Nein." Kai: „Na also."
- **Mit Hemd an der Schlange vorbei:** Kai: „Hinten anstellen! Auch mit Blumen!"
- **Jemand petzt:** „Aha."
- **Beleidigt:** Kai: „Sag das nochmal!" Jannik: „Bitte nicht." / Kai: „SELBER!" Jannik: „Gut gekontert."
- **Warnung nach dem ersten Fehler:** Jannik: „Moment mal." Kai: „GANZ großer Moment mal!" / Kai: „Noch so 'n Ding, und du fliegst!" Jannik: „Weit."
- **Prüfung bestanden:** Jannik: „Schönen Abend, Thomas." Kai: „Heut heißen aber auch alle Thomas!"
- **Kai lästert im Kampf:** „Schienbein! SCHIENBEIN!" / „Halt still, der Große ist langsam!" / „Dein Hemd hat mehr Flecken als mein Führungszeugnis!" / „Ich bin klein, aber ich bin FIES!"
- **Jannik im Kampf:** „Steh still, bitte." / „Jetzt aber." / „Das war nicht ich. Das war meine Hand."
- **Streit, zusätzlich:** Kai: „Das war MEIN KOPF!" Jannik: „Du standst im Weg." Kai: „Ich HING an seinem BEIN!"
- **Einmarsch huckepack:** Kai: „DA IST ER! HÜH!" Jannik: „Ich bin kein Pferd." Kai: „HÜH, HAB ICH GESAGT!"

### Security und Albrecht

- **Meckern:** „Freundchen. Ich hab dich gesehen." / „Das war die letzte Warnung. Für heute." / „Ich zähl bis drei. Weiter kann ich nicht."
- **Rauswurf:** „So. Einmal Kopf waschen." / „Schön stillhalten, gleich wird's nass."
- **Mit Schlagstock:** „Jetzt wird geklopft!" / „Feierabend, du Flitzpiepe!"
- **Beim Löschen:** „Wer hat HIER GEKOKELT?!"
- **Abgehängt:** „Wo ist der Sack hin?"
- **Einmarsch zur großen Prügelei:** „ALLE MANN! AUCH DIE MIT RÜCKEN!"
- **Albrecht, Shake vor dem Kampf geklaut:** „Süß. Du hast meinen Shake. ... DU HAST MEINEN SHAKE."
- **Albrecht im Schlussgag:** „So. Raus. Wie letztes Mal. Und das Mal davor."

### Gäste und besondere Figuren

| Wer | Zusätzliche Sätze |
|---|---|
| Schnorren, abgelehnt | „Kauf dir selber was." / „Seh ich aus wie 'n Kiosk?" / „Nee. Ich kenn dich nich, und das soll so bleiben." / „Für dich? Nicht mal 'ne Kippe von unten." |
| Schnorren, geklappt | „Boah, nimm und geh weg." / „Da. Aber dann bist du ruhig." |
| Warteschlange | „Hinten drängelt einer!" / „Wer war das?!" / „Hat der grad ...?" / Beginn der Schlägerei: „DU WARST DAS!" „NEIN, DU!" |
| Mann im Dixi | „BESETZT, DU ARSCHGEIGE!" / „Hier ist kein Papier! HAT JEMAND PAPIER?" / liegend: „Oh nein. Nein, nein, nein. ES IST ÜBERALL." / „WER WAR DAS?! ICH HAB 'NE BESCHREIBUNG! ES WAR DUNKEL!" |
| Wartende am Dixi | „Der sitzt da seit Dienstag drin." |
| Bierpong-Spieler | „Ey, Bock auf Bierpong? Regeln sind easy." / „Kannst du werfen?" / danach: „Man wirft da eigentlich den Ball rein." / „Hat der grad den Ball mitgetrunken?" |
| Kopfstand-Gast | „*gluck* Nich schubsen! *gluck*" / im Fallen: „Ich war bei ACHTUNDVIERZIG!" |
| Kabine im Klo | „BESETZT!" / „IMMER NOCH BESETZT!" |
| Pärchen | „*schmatz*" / „Nicht aufhören. Da kotzt nur einer." |
| Trommler | „Ich werd nach Stunden bezahlt." |
| Schlussparty | „ZUGABE!" / beim fünften Mal: „Kennt der nur EIN Lied?!" / „Och nö." |

| Wer | Zusätzliche Sätze |
|---|---|
| Bio-Bernd, Vorträge | „Hafermilch ist gar keine Milch. Das macht sie so ehrlich." / „Mein Lastenrad heißt Gudrun. Gudrun hat mehr CO2 gespart als du Gehirnzellen." / „Unterschreib hier! Gegen Becher! Und gegen dich!" / „Die Buttons sind aus Kork. Der Kork hat zugestimmt." |
| – Kampfbeginn | „Das war jetzt NICHT achtsam!" |
| – Vortrag über Gewalt | „Oh Gott. Ich hab zugeschlagen. Mit einem LEBENSMITTEL." / „Gewalt ist auch nur ein Plastikbecher der Seele!" / „Wir atmen jetzt beide. Ein. Und ... hörst du mir überhaupt zu?" |
| – am Boden | „Der Lauch ... war ... bio ..." |
| – am Lastenrad nach dem Filmriss | „... und DANN, Fistus, hab ich die Hafermilch selbst gepresst. Mit den Füßen." |
| Greta, Parolen | „WIR SIND VIELE! HEUTE BIN ICH ALLEIN, ABER SONST SIND WIR VIELE!" / „DER KLEBER WAR SOGAR VEGAN!" / „KEIN BIER FÜR NIEMAND! AUSSER FÜR MICH, ICH HAB DURST!" |
| – im Kampf | „KOMM HER! ICH KANN HIER NICHT WEG!" / „FINGER WEG! ICH BIN TEIL DER EINRICHTUNG!" |
| – Megafon getroffen, am Boden | „AUTSCH! DAS IST EIN LEIHGERÄT!" / „Ich ... klebe ... weiter ..." |
| Spitzer, erwischt Fistus | „EY! LEUTE, DER ZAPFT SCHWARZ!" / „Haut ihn um, die nächste Runde geht auf mich!" |
| – mit Lappen, am Boden | „Der Lappen ist von gestern! VON GESTERN!" / „Letzte ... Runde ..." |
| Leopold von Schnöselburg | „Papa hat dreihundert Quadratmeter. Nur Garage." / „Das Hemd ist aus Mailand! Ich bin aus Bielefeld, aber das HEMD!" |
| Vivi Vibes | „Schreibt mal: Hose oder keine Hose?" / „Leute, der riecht auch so!" / Handy weg: „Mein Handy! ... Oh, die Zahlen! LASS ES LIEGEN!" / am Boden: „Nicht vergessen ... Glocke ... aktivieren ..." |
| Till | „Emotional sind wir längst Marktführer." / „Socken sind das neue Öl." / getroffen: „Ah! Direktes Feedback. Mag ich." / „Das nehm ich mit ins Meeting." / am Boden: „Von hier unten sieht man ganz andere Zielgruppen." |
| Roadies, zusätzlich | „Kein Bändchen? Dann gibt's Kabel." / „Ey, Fünf-Minuten-Pause, hab ich gesagt!" |
| Holger | auf der Flucht: „DAS KLÄRT MEIN PERSONAL!" / „WO STEHST DU AUF MEINER LISTE?!" / „Nicht ins Klemmbrett! Da ist der Schichtplan drin!" / am Boden: „Ohne ... Bändchen ... ist das ... illegal ..." |

### Udo

- **Durchsagen, zusätzlich:** „Udo spielt jetzt denselben Ton. Aber anders." / „Wer jetzt aufs Klo geht, hasst Kunst." / „Udo hört kein Klatschen. Udo hört nur Neid." / „Udo grüßt Udo."
- **Ansage auf der Bühne:** „Da ist der mit dem Lied. BUHT, LEUTE! UDO SAGT, IHR SOLLT BUHEN!"
- **Pose:** „Udo posiert. Bitte warten." / „Nicht ins Gesicht! Das Gesicht ist das LOGO!"
- **Platte zurückbekommen:** „Udo wurde von sich selbst getroffen!"
- **Kokain, Schnaps, Pilze:** „Udo ist jetzt SCHNELLER als sein eigener Beat!" / „Udo schwankt nicht. Das ist der Rhythmus." / „Mama? Was machst du denn im Lautsprecher?"
- **Pult leer:** „Wo ist Udos Frühstück?!"
- **Turm fällt:** „DIE WAREN GEMIETET!"
- **Übergang in den Trip:** „Dann eben ALLES. Udo teilt nicht. Udo VERNEBELT."

### Fistus, zusätzlich

| Anlass | Sätze |
|---|---|
| Aus dem Container klettern | „Fünf Sterne. Gerne wieder." / „Wer hat mich denn hier weggeschmissen?" |
| Anstellen, Prüfung bestanden | „Ich stell mich an. ICH. Stell mich AN." / „Wasser. Haha. WASSER." |
| Klauen | „Gefunden. In deiner Hand." / „Das trinkst du nich mehr. Ich seh das." |
| Nichts gefunden | „Nur Quittungen." |
| Ausziehen | „Die nehm ich mit. Für später." / „Luftig, ne?" |
| Räudiges Essen | „Da war schon einer dran. Vorkoster. Nobel." / „Schmeckt nach Schuh. Guter Schuh." |
| Shake getrunken | „Schoko-Banane. Ich werd grad gesund. EKELHAFT." |
| Bierpong leer | „Gewonnen." |
| Nach dem Filmriss | „Wo bin ich, und wem gehört das?" |
| Getroffene auf der Schlussparty | „HAHA! Der saß!" / „Nochmal! Nochmal!" (`[party.getroffen]`) |

### Menüs und Hinweise

| Wo | Text |
|---|---|
| Neben der Taste am Gegenstand oder an der Figur | „Nehmen" / „Klauen" / „Aus der Hand reißen" / „Fangen" / „Durchsuchen" / „Zapfen" / „Austrinken" / „Ansprechen" / „Anstellen" / „Zustecken" / „Öffnen" / „Eintreten" / „Halten: Ausziehen" / „Hemd nehmen" |
| Beim Rauswurf | „Losreißen!" |
| Neu anfangen | „Dann ist alles weg. Wie gestern." |
| Zone neu starten | „Alles seit der letzten Tür ist dann nie passiert. Kennst du ja." |
| Aufgeben | „Jetzt schon? Gespeichert ist nur bis zur letzten Tür." |
| Standardbelegung wiederherstellen | „Alle Tasten wieder wie frisch ausgepackt?" |
| Antworten auf diese Fragen | „Weg damit" / „Lieber nicht" |
| Taste ändern | „Taste drücken ..." |

### Kommentare unter den Fotos, zusätzlich zu A.17

- „Hab das ausgedruckt. Hängt jetzt überm Klo."
- „Bitte nicht markieren. Meine Mutter ist hier angemeldet."
- „Der hat mir die Hand geschüttelt. Danach. DANACH."
- „Ich hab ihm meine Nummer gegeben. War ein Versehen."

### Ladebildschirm (L-MENU-08)

- „Wird nachgeschenkt ..."
- „Bitte achten Sie auf Ihre Getränke. Fistus tut es auch."
- „Der Boden klebt aus Sicherheitsgründen."
- „Hygienehinweis: Nein."
- „Ihr Abend ist uns wichtig. Bitte halten Sie Ihr Glas gerade."
- „Das Personal wird gerade beleidigt."
- „Der Veranstalter haftet für nichts. Schon gar nicht für Fistus."
- „Im Notfall: hinlegen, liegen bleiben, vorher Taschen leeren."
- „Der Mann im Dixi-Klo ist Stammgast."
- „Wasser ist aus."

### Schilder und Deko

Erfundene Marken: Bier „Hopfenunglück" und „Alte Plörre", Dose „Blechbüffel", Schnaps „Klarer Fall", Gin „Erbe No. 5". Echte Marken, Logos und Personen kommen auf Schildern, Aufdrucken und Modellen nirgends vor. In Sprüchen sind Alltagswörter wie Dixi-Klo und Windows erlaubt.

| Bereich | Aufschriften | Deko |
|---|---|---|
| Hinterhof | Container: „NUR RESTMÜLL", darunter gesprüht „UND FISTUS". Notausgang: „NUR RAUS. NIE REIN." | dampfender Gully, Ratte, die beim Hinsehen verschwindet, kaputter Einkaufswagen |
| Eingang | „Spitzer's Schuppen", das „'s" hängt lose am Kabel herunter, ein P flackert. Der Name wird immer ausgeschrieben, nie abgekürzt. Aushang: „HAUSREGELN: 1. Keine Flaschen. 2. Keine Waffen. 3. Kein Fistus.", daneben ein Porträt von ihm in Kinderzeichnung | roter Teppich mit Brandloch, zwei halbtote Palmen im Topf |
| Warteschlange | „AB HIER NOCH 2 STUNDEN", am Band: „BITTE DRÄNGELN" | leere Dosen, ein einzelner Stöckelschuh |
| Parkplatz | Aufkleber am Kombi: „MEIN ANDERES AUTO IST AUCH SCHROTT". Schild: „PARKEN NUR FÜR GÄSTE. KOTZEN NUR FÜR MITGLIEDER." | Campingstühle, Grill ohne Kohle, Anlage im Kofferraum |
| Dixi-Klos | „KLO-MOBIL. WIR MACHEN IHR GESCHÄFT." | Papierrolle, die weit über den Platz läuft |
| Bushaltestelle | Fahrplan: „Mo". Plakat: „DJ UDO. EINE NACHT. SEIN LEBEN. EUER GELD." Kritzelei: „Hier wartete Ronny." | zerbrochene Scheibe, Taubenschwarm auf dem Dach |
| Lastenrad | „DEIN BECHER HASST DICH". Unterschriftenliste mit drei Namen: Bio-Bernd, noch mal Bio-Bernd, Gudrun | Kiste Lauch, Wimpelkette |
| Imbisswagen | „Winge's Würstchen" auf einem schäbigen Schild, der Wagen ist ein alter, verrosteter Kastenwagen. Karte: „Currywurst 4,50. Currywurst vom Boden 2,00. Pommes 3,00. Pommes, kalt 3,50. Gabel 1,00 Pfand." | Plastikwurst auf dem Dach, zuckende Röhre |
| Garderobe | „Bin gleich wieder da (seit Donnerstag)". „FÜR GARDEROBE KEINE HAFTUNG. FÜR ALLES ANDERE AUCH NICHT." | eine Jacke mit Bierflasche in jeder Tasche |
| Tanzfläche | – | Konfettikanone, Empore mit Umrissen, ein verlorenes Gebiss |
| Bühne | „UDOPIA". Klebeband an den Boxen: „UDO LINKS", „UDO RECHTS" | goldener Vorhang, Ventilator für Udos Haare |
| Backstage-Tür | „NUR MIT BÄNDCHEN" | Hocker, Shake |
| Bar | Kreidetafel: „Bier 4,–. Gutes Bier: aus. Gin 12,–. Gin mit Haltung 16,–. Wasser nur unter Protest." | Trinkgeldglas mit einem Knopf darin |
| Bierpong, Buffet | „HEUTE TURNIER. GESTERN AUCH." / „NICHT ANFASSEN. ES FASST ZURÜCK." | Fliegen über dem Buffet, ein Schinken mit Sonnenbrille |
| Chill-Ecke | Zettel am Bärtigen: „Bitte nicht wecken. Geht auch gar nicht." | Kissen, Wasserpfeifenschlauch, Aquarium mit Bierdosen |
| Klos | „HÄNDE WASCHEN WÄRE MAL WAS NEUES". Kritzeleien: „Wer das liest, pinkelt daneben.", „Ronny schuldet mir auch was." | nasser Boden, ein Turnschuh im Becken |
| Raucherhof | „RAUCHEN ERLAUBT. ATMEN AUF EIGENE GEFAHR." | Heizpilz, Bierbänke, Gartenzwerg mit Joint |
| Podest | „CONTENT" in Kreide auf dem Boden | Ringlicht, Kabelsalat |
| Flur | Kisten: „UDO. NICHT STAPELN.", gestapelt. „EGAL (KABEL)". Pfeile: „BÜHNE", in beide Richtungen | Gaffa-Rollen, Feuerlöscher |
| VIP-Raum | „WER FRAGT, IST KEINER". Flipchart: „SOCKEN × APP = MILLIARDEN" | weißes Sofa mit Flecken, Schale mit einzelnen Socken |
| Udos Garderobe | Tür: „UDO (EINZELKABINE)". Kartons: „UDO-SHIRTS, 2.000 STÜCK, UNVERKAUFT". Zettel am Spiegel: „Du bist Udo." | Porträt 2 × 3 m, Haarspray, Selbstbräuner |
| Lager | „SCHICHTPLAN: ALLE. IMMER." | Kistenreihen, Sackkarren, kaputte Discokugel |
| Bühne in Zone 4 | Setliste am Boden: „1. Udo 2. Udo (Remix) 3. Udo (lang)". Nebelmaschine: „NUR WASSER EINFÜLLEN!!!" Pyrotechnik: „NICHT TRETEN" | Schlagzeug, Monitorboxen, Handtuch mit Udos Gesicht |

### Shopseite

Fertiger Vorschlag für die Felder auf der Steamworks-Seite. Vor dem Einreichen gegenlesen und freigeben. Diese Texte gehören nicht ins Spiel und stehen nicht in `texte/deutsch.txt`. Links, Preise, Termine und Hinweise auf andere Spiele sind verboten ([Regeln](https://partner.steamgames.com/doc/store/page/description)).

**Kurzbeschreibung**, reiner Text ohne Umbrüche, 260 Zeichen:

> Fistus hat Durst, Hausverbot und einen Musikwunsch. Klau Bier, sauf dich stark und prügel dich vom Müllcontainer bis auf die Bühne zu DJ Udo. Deine Krawatte gibt dabei Befehle. Eine derbe Prügelkomödie in der Ich-Sicht, 30 bis 60 Minuten Vollgas, ab 18.

Als Höchstlänge nennt die englische Seite einige hundert Zeichen, die deutsche nur 100 ([Quelle](https://partner.steamgames.com/doc/store/page/description)). Es gilt der Zähler im Eingabefeld. Nimmt er die lange Fassung nicht an, gilt diese mit 95 Zeichen:

> Klau Bier, hör auf deine Krawatte, prügel dich zum DJ durch. Derbe Komödie in Ich-Sicht, ab 18.

**Ausführliche Beschreibung** mit den Formatzeichen von Steam. Unter die Überschriften kommen der Reihe nach die Screenshots 5, 1, 3, 2 und 4 als `docs/steam/text_1.jpg` bis `text_5.jpg`, 1280 × 720, Qualität 85. `shop.py fotos` legt sie mit an. Erlaubt sind je Bild 5 MB, zusammen 15 MB.

```
Du bist Fistus. Du hast Durst, Hausverbot und einen Musikwunsch.

DJ Udo hat dich vor dem ganzen Club ausgelacht, sein Security-Chef hat dich in den Müllcontainer geworfen. Jetzt willst du zurück: an den Türstehern vorbei, quer durch Spitzer's Schuppen, durch den Backstage und hoch auf die Bühne. Dein Lied soll laufen. Koste es, was es wolle, und zwar die anderen.

[h2]Klauen und saufen[/h2]
[list]
[*]Reiß Gästen das Bier aus der Hand, plündere einen fremden Kofferraum, trink das ganze Bierpong leer.
[*]Nüchtern schlägst du schwach zu, mit Pegel hart. Zu viel davon, und du wachst im umgekippten Dixi-Klo auf und weißt von nichts.
[*]Alles, was du dir reinziehst, hat einen Vorteil und einen Nachteil. Manche Mischungen haben eigene Namen. Gesund ist keine.
[/list]

[h2]Prügeln[/h2]
[list]
[*]Fäuste, Tritte, Kopfnüsse, Flaschen und zur Not der Gast, der gerade neben dir steht.
[*]Jannik und Kai, zwei Türsteher mit einem gemeinsamen Problem: dir. Albrecht, ein Berg von Mann mit Shake. Und Udo, der von sich selbst nur als Udo spricht.
[*]Blut spritzt eckig und comichaft, Körperteile bleiben dran.
[/list]

[h2]Durchdrehen[/h2]
[list]
[*]Deine rote Krawatte redet mit dir. Sie lobt jede Schandtat, will immer mehr davon und wächst mit deinem Wahnsinn.
[*]Je wahnsinniger du bist, desto stärker wirst du und desto weniger stimmt, was du siehst.
[/list]

[h2]Sich danebenbenehmen[/h2]
[list]
[*]Beleidigen, schnorren, irgendwohin pinkeln, Buffets umwerfen, Hosen klauen, Sofas anzünden: Für mehr als 25 Arten von Schandtaten gibt es Punkte, und jede steht in bestem Amtsdeutsch auf dem Bildschirm.
[*]Drei Wege in den Club: verkleidet durch die Türprüfung, durch eine angezettelte Schlägerei oder mitten durch die Türsteher.
[/list]

[h2]Gut zu wissen[/h2]
[list]
[*]Einzelspieler, ein Abend, 30 bis 60 Minuten, vier Orte, ein Schwierigkeitsgrad.
[*]Alle Texte sind auf Deutsch. Gesprochen wird in Sprechblasen, dazu wird gegrunzt und gelallt.
[*]Maus und Tastatur, alle Spieltasten lassen sich ändern. Controller werden nicht unterstützt.
[*]Das Spiel enthält flackerndes Licht, das epileptische Anfälle auslösen kann, dazu starkes Schwanken und Verzerren des Bilds. Abschalten lässt sich das nicht.
[*]Ab 18. Bitte nichts davon nachmachen. Fistus geht es nicht gut.
[/list]
```

**Systemanforderungen**

| Feld | Minimum | Empfohlen |
|---|---|---|
| Betriebssystem | Windows 10, 64 Bit | Windows 10 oder 11, 64 Bit |
| Prozessor | 4 Kerne mit SSE4.2, etwa Intel Core i5-6600K oder AMD Ryzen 5 1600 | 4 Kerne mit SSE4.2, etwa Intel Core i5-6600K oder AMD Ryzen 5 1600 |
| Arbeitsspeicher | 8 GB | 8 GB |
| Grafik | NVIDIA GeForce GTX 1050 oder AMD Radeon RX 460, Vulkan 1.2 | NVIDIA GeForce RTX 2060 oder vergleichbar [geschätzt] |
| Speicherplatz | 1 GB | 1 GB |
| Zusätzliche Hinweise | Grafikstufe Niedrig. In den Prozessor eingebaute Grafik wird nicht unterstützt | Grafikstufe Mittel, 60 Bilder pro Sekunde in 1920 × 1080 |

Die Grafikkarten stammen aus Kapitel 3, der Prozessor aus der Empfehlung für Godot 4.8 ([Quelle](https://docs.godotengine.org/en/4.8/about/system_requirements.html)). Arbeitsspeicher und Speicherplatz sind geschätzt. Vor dem Einreichen wird jeder Wert geprüft:

- **Grafik, Minimum:** Bildrate des Test-PCs in Stufe Niedrig an der vollsten Stelle, mit dem Faktor aus Kapitel 3 auf die GTX 1050 umgerechnet. Unter 30 Bildern je Sekunde wird die GTX 1060 zum Minimum.
- **Arbeitsspeicher:** höchster Verbrauch des Spiels in einem ganzen Durchgang plus 4 GB für Windows. Sind das mehr als 8 GB, stehen dort 16.
- **Speicherplatz:** Größe der EXE, auf volle 500 MB aufgerundet.

**Schlagwörter,** offizielle deutsche Namen ([Liste](https://partner.steamgames.com/doc/store/tags)), die wichtigsten zuerst. Steam wertet höchstens 20 aus: Beat ’em up, Schwarzer Humor, Egoperspektive, Kampf, Humor, Action, Psychedelisch, Surreal, Gewalt, Party, Zerstörung, Böswilliger Protagonist, Satire, Witzig, Action-Abenteuer, Stilisiert, 3D, Kurz, Linear, Einzelspieler.

**Sprachen**

| Sprache | Benutzeroberfläche | Vollständige Sprachausgabe | Untertitel |
|---|---|---|---|
| Deutsch | ja | nein | ja |

Außerhalb der deutschen Fassung zeigt Steam die englischen Felder, sie dürfen nicht leer sein ([Quelle](https://partner.steamgames.com/doc/store/review_process)). Dort steht derselbe deutsche Text, davor die Zeile: This game is available in German only.

**Weitere Felder:** Name Fistus Fest in allen Sprachen, Genre Action, Einzelspieler, keine Unterstützung für Controller und VR, Steam-Cloud ja, keine Errungenschaften.

## 23. Asset-Plan

Fast alles entsteht mit eigenen Skripten in `quellen/`. Geladen werden nur Bewegungen, Geräuschaufnahmen und Schriften (L-TECH-05), gesprochen werden die Sätze aus `ton/sprache/`. Jede Modelldatei aus Blender packt `quellen/schrumpfen.py` beim Schreiben verlustfrei: Farben mit 8 Bit, Normalen und Gewichte mit 16 Bit, gleiche Blöcke nur einmal. Im Spiel kommt dasselbe an, der Ordner `modelle/` bleibt damit unter 350 MB. Jede geladene Datei bekommt beim Einchecken eine Zeile in [ASSETS.md](ASSETS.md), ihr Lizenztext liegt im selben Ordner. Die eigenen Skripte tragen jede Datei, die sie schreiben, in `quellen/erzeugt.txt` ein (Datei, Skript). Ausnahme ist `uebertragen.py`: `bewegung_1` bis `bewegung_3` stammen aus fremden Paketen und stehen nur in ASSETS.md. So kann der Test für ASSETS.md beides trennen.

### Laden

Geprüft am 22.12.2026. Alle Pakete stehen unter CC0, die Schriften unter der SIL Open Font License. Weichen Prüfsumme oder Stand ab, zuerst die Lizenz neu lesen. Ins Repository kommen nur die unten genannten Ergebnisse, nicht die Pakete.

```bash
mkdir -p build/extern && cd build/extern
curl -sSL -o ual1.zip https://store.godotengine.org/asset/quaternius/universal-animation-library/download/44/
curl -sSL -o ual2.zip https://github.com/Code430Packs/Art-Sources/releases/download/ual2-standard-v1/universal-animation-library-2-standard.zip
unzip -oq ual1.zip -d ual1 && unzip -oq ual2.zip -d ual2
git clone -q --depth 1 --filter=blob:none --sparse https://github.com/KayKit-Game-Assets/KayKit-Character-Pack-Adventures-1.0 kaykit
git -C kaykit sparse-checkout set addons/kaykit_character_pack_adventures/Characters/gltf
git clone -q --depth 1 --filter=blob:none --sparse https://github.com/ETdoFresh/kenney.nl kenney
git -C kenney sparse-checkout set kenney_impactsounds kenney_rpgaudio kenney_interfacesounds kenney_uiaudio
sha256sum *.zip | cut -c1-16; git -C kaykit rev-parse --short HEAD; git -C kenney rev-parse --short HEAD
```

| Paket | Prüfsumme oder Stand | Datei im Paket | Ergebnis |
|---|---|---|---|
| Universal Animation Library 1 | 18ff1a7215f4852b | `Animation Library[Standard]/Godot/AnimationLibrary_Godot_Standard.glb` | `modelle/bewegung_1.glb` |
| Universal Animation Library 2 | 73bbe9efb5e72c34 | `UAL2_Standard.glb` | `modelle/bewegung_2.glb` |
| KayKit Adventurers | 672074b | `addons/…/Characters/gltf/Barbarian.glb` | `modelle/bewegung_3.glb` |
| Kenney, vier Geräuschpakete | 45df48c | `*/Audio/*.ogg` | `ton/*.ogg`, umbenannt |
| Vier Schriften | Kapitel 4 | `*.ttf`, `OFL.txt` | `schrift/`, die Lizenz je Schrift als `OFL_<schrift>.txt` |

### Bewegungen

`quellen/uebertragen.py` überträgt Clips aus allen drei Paketen auf das eigene Skelett. Ausprobiert mit allen 52 Clips unten und auf drei verschieden gebauten Figuren.

- **Eine gemeinsame Bibliothek für alle Figuren:** Beim Laden werden die Spurpfade auf `Skeleton3D:<Knochen>` gekürzt. Jede Figur bekommt dafür einen zweiten `AnimationPlayer`, dessen `root_node` der Knoten über dem Skelett ist. `Skeleton3D.motion_scale` gleicht die Beinlänge aus (eigene Hüfthöhe geteilt durch die von Fistus).
- Übergänge blenden in 0,12 s über.
- `ausweichen_links` und `ausweichen_rechts` bringen 1,2 m eigenen Weg mit. Er wird beim Laden aus der Hüfte entfernt, den Weg macht der Code.

Alle Clips auf einmal übertragen, im Projektordner, etwa 15 s. Links steht der Name im Paket, rechts der Name im Spiel. Die Endung `_loop` schaltet beim Import die Schleife ein und fällt dabei weg, im Code heißt der Clip also `stehen`. `+spiegel` vertauscht links und rechts, damit Flasche, Würfe und das Aufheben vom Boden aus der linken Hand kommen. `+boden` senkt die Hüfte je Bild, bis der tiefste Knochen höchstens 6 cm über dem Boden ist. Ohne das schwebt `liegen` 0,45 m zu hoch.

```bash
x() { ~/werkzeug/blender/blender -b --python-exit-code 1 -P quellen/uebertragen.py -- "$1" modelle/fistus.glb "modelle/bewegung_$2.glb" "${@:3}"; }
x "build/extern/ual1/Animation Library[Standard]/Godot/AnimationLibrary_Godot_Standard.glb" 1 \
  Idle_Loop=stehen_loop Walk_Loop=gehen_loop Walk_Formal_Loop=stolzieren_loop Jog_Fwd_Loop=laufen_loop Sprint_Loop=rennen_loop \
  Idle_Talking_Loop=plaudern_loop Dance_Loop=tanzen_1_loop Sitting_Idle_Loop=sitzen_loop Sitting_Talking_Loop=sitzen_reden_loop \
  Punch_Jab=schlag_links Punch_Cross=schlag_rechts Sword_Attack=staender Hit_Chest=treffer_brust Hit_Head=treffer_kopf Death01=umfallen_1 \
  PickUp_Table=aufheben Interact=benutzen Push_Loop=schieben_loop Crouch_Idle_Loop=ducken_loop Fixing_Kneeling=knien Roll=purzeln
x build/extern/ual2/UAL2_Standard.glb 2 \
  Idle_FoldArms_Loop=arme_verschraenkt_loop Idle_TalkingPhone_Loop=telefon_loop Idle_No_Loop=kopfschuetteln_loop Yes=zuprosten \
  Idle_Rail_Loop=anlehnen_loop Idle_Rail_Call=rufen Melee_Hook=haken Hit_Knockback=rueckstoss OverhandThrow=werfen OverhandThrow=werfen_links+spiegel \
  Zombie_Walk_Fwd_Loop=torkeln_loop Zombie_Idle_Loop=benommen_loop Walk_Carry_Loop=tragen_loop LayToIdle=aufstehen_1 ClimbUp_1m=klettern
x build/extern/kaykit/addons/kaykit_character_pack_adventures/Characters/gltf/Barbarian.glb 3 \
  Unarmed_Melee_Attack_Kick=tritt 1H_Melee_Attack_Stab=stich 1H_Melee_Attack_Chop=hieb 1H_Melee_Attack_Chop=hieb_links+spiegel \
  2H_Melee_Attack_Slice=schwinger 2H_Melee_Attack_Spin=rundumschlag Cheer=jubeln_loop Death_A=umfallen_2 Death_B=umfallen_3 \
  Lie_Idle=liegen_loop+boden Lie_StandUp=aufstehen_2+boden PickUp=aufheben_boden+spiegel Dodge_Left=ausweichen_links Dodge_Right=ausweichen_rechts \
  Sit_Floor_Idle=boden_sitzen_loop Lie_Down=hinlegen+boden
```

Die drei Dateien liegen schon in `modelle/`. Neu übertragen wird nur, wenn sich die Körpermaße von Fistus ändern.

**Was welcher Clip zeigt,** soweit es nicht der Name sagt. Die Clips der Angriffe stehen in Kapitel 10.

| Wofür | Clip |
|---|---|
| Grundhaltung Meckerer, Jannik und Kai an der Tür, Zuhörer beim Stammtischphilosophen | `arme_verschraenkt` |
| Prosten (zweiter Fistus), jemandem etwas in die Hand drücken | `zuprosten`, streckt den linken Arm nach vorn |
| Vom Tisch nehmen, Mülleimer durchsuchen / vom Boden nehmen, auch die Platte am Ende | `aufheben` / `aufheben_boden` |
| Aus der Hand reißen, fangen, Tür öffnen, Platte auf den Teller legen | `benutzen` |
| Liegende durchsuchen und ausziehen, Fistus nach dem Trip | `knien`, passender Ausschnitt |
| Gepackten halten, Rauswurf durch zwei Security-Leute | `tragen` |
| Wegschubsen (Türsteher, Menge an der Bühnenkante, Streit), Schlichten in der Schlange | `schieben`, 0,4 s |
| Wehrlos nach dem Amoklauf, betäubt, Bier im Gesicht, Huckepack-Duo nach dem Aufprall (nur Jannik) / Schwanken nach dem K. o., Davonhumpeln, Udo auf Schnaps | `benommen` / `torkeln` |
| Taumeln | nach Ort und Richtung: `treffer_kopf`, `_links`, `_rechts`, `_brust`, `_bauch`, von hinten `_ruecken`. Schwere Treffer nehmen `_schwer`: weiter gebogen, Arme fliegen, Knie geben 13 cm nach |
| K. o. und Tod | von vorn `umfallen_1` oder `_2`, von hinten `umfallen_3`, `_1` und `_3` im doppelten Tempo. Ab 1,5 m Flug auch `purzeln_ruecken` und `purzeln_seite`, von vorn in 45 % der Fälle |
| Ausrutschen, umgerannt oder geworfen werden, Rülpsbombe | `rueckstoss`, danach `aufstehen_1` |
| Gegner ohne freien Platz feuern an, Gäste jubeln | `jubeln` |
| Gäste mit Handy | `handy`, `telefon` |
| Absage beim Schnorren | `kopfschuetteln` |
| Leopold von Schnöselburg und Udo gehen | `stolzieren` |
| An der Theke stehen / von dort rufen, auch Spitzer | `anlehnen` / `rufen` |
| Faustschläge von Gästen, Security und Albrecht / Janniks Schwinger / Kais Tritt | `schlag_links`, `schlag_rechts` / `haken` / `tritt` |
| Spitzers Lappen / Bio-Bernds Lauch | `hieb` / `staender` |
| Till, Leute auf Campingstühlen und Bierbänken, Kiffer im Raucherhof | `sitzen`, `sitzen_reden` |
| Bierpong-Spieler am Zug | `werfen`, nur Arme |
| Fistus steigt aus dem Container oder auf die Monitorbox | `klettern` |
| Holger hinter dem Klemmbrett / unter Fistus' Armen durch | `ducken`, Arme aus `klemmbrett` / `rennen`, zur Hälfte mit `ducken` überblendet |
| Umfallen durch Feuer / Udo am Ende besoffen am Boden | `hinlegen` in 1,2 s / `liegen` |
| Albrecht schlägt blind um sich / trinkt den Shake / lacht | `rundumschlag` / `trinken` / `auslachen` |
| Udo auf Kokain / auf Pilzen, wenn er nicht kämpft | `zittern` / `plaudern` |
| Der dritte Udo im Trip | stehendes Bild aus `pose`, das Hüpfen macht der Code. Er schlägt mit `staender` |
| Dauerhaft Prügelnde, Prügelnde der Titelszene | abwechselnd `schlag_links`, `schlag_rechts`, `treffer_kopf` |
| Schläge des Huckepack-Duos, Kai wirft Becher | `schlag_rechts`, `schlag_links`, `werfen`, nur Arme |

- **Vier Liegehaltungen** (Kapitel 10): letztes Bild von `umfallen_1` (Rücken), `liegen` (Seite), dazu selbst gebaut `liegen_bauch` und `liegen_verdreht`. Vom Rücken steht man mit `aufstehen_1` auf, sonst mit `aufstehen_2`.
- `umfallen_2` und `umfallen_3` enden schräg in der Luft, `purzeln` im Stehen. Beim Laden entstehen daraus in `Bewegungen` Clips, die am Schluss in die Rücken- oder Seitenlage überblenden, die Hüfte behält dabei ihren Platz am Boden. Wer auf der Seite liegt, steht mit `aufstehen_2` auf, sonst mit `aufstehen_1`.
- **Treffer nach Ort:** `Treffer.ort` nennt Kopf, linke oder rechte Wange, Brust oder Bauch. Ein rechter Haken dreht den Kopf zur anderen Seite, ein Tritt klappt den Oberkörper nach vorn, ein Schlag von hinten biegt ihn durch. Die Clips entstehen beim Laden aus `treffer_kopf` und `treffer_brust`.
- `boden_sitzen` ist Reserve, die Füße stecken darin 6 cm im Boden.
- **Füße rutschen nicht:** Bis 1,8 m/s läuft `gehen`, bis 4,5 m/s `laufen`, darüber `rennen`. Abspieltempo ist Lauftempo geteilt durch das Tempo des Clips: `gehen` und `stolzieren` 1,0 m/s, `laufen` 5,5, `rennen` 5,8, `torkeln` 0,8, `tragen` 0,6 (an den Füßen gemessen), bei anderer Beinlänge mal `motion_scale`. Fistus' Gehen mit 3,6 m/s ist also `laufen` mit 0,65-fachem Tempo. Rückwärts läuft der Clip rückwärts.
- **Greta** spielt nur ihre eigenen Clips, damit die linke Hand kleben bleibt. Treffer zeigen bei ihr nur Kopf und rechter Arm.

**Selbst gebaut** in `quellen/figuren.py`, gesammelt in `modelle/bewegung_4.glb`. Was nur das Ende braucht, baut `quellen/party.py` nach `modelle/bewegung_party.glb`. Ruhe, Schlag, Umfallen und Drohen aus der Probeszene entfallen mit ihr.

- **Dauer** in Sekunden, das ist die Länge im normalen Tempo. ↻ ist eine Schleife, in Blender bekommt der Name dafür die Endung `_loop`.
- **Körper:** „Arme" benutzt den Filter aus Kapitel 7. „oben" nimmt Wirbelsäule, Hals und Kopf dazu. Bei beiden laufen die Beine mit Stehen, Gehen oder Rennen weiter. „ganz" bewegt alles. Angriffsclips aus den Paketen gelten im Stand ganz, im Gehen nur oben.
- **M** ist der Meilenstein, der den Clip zuerst braucht. Bis dahin gilt der ähnlichste vorhandene.
- **Hände:** Eine Hand, die etwas hält, zeigt den Griff. Sonst gilt die Faust bei Kampfclips, rechts die zeigende bei `beleidigen`, `finger_im_hals`, `petzen`, `auslachen` und `vortrag`, sonst die offene Hand.
- **Musik:** Tänze, `cancan`, `polonaise`, `geschunkelt`, `kleben_feiern` und `trommeln` laufen im Tempo des Stücks. Die Tänze sind für 132, `trommeln` für 140, die übrigen für 120 Schläge je Minute gebaut, `tanzen_1` aus dem Paket zählt als zwei Schläge.
- **Trinken und Essen** sitzen, wenn die Öffnung des Gefäßes oder das Essen während des Kippens und Abbeißens höchstens 3 cm vor dem Mund ist. Ein Test misst das an `fistus` und einer Gästefigur. Ein anderer prüft, ob jeder Name aus beiden Tabellen und Kapitel 10 geladen ist, bei selbst gebauten ab ihrem Meilenstein.

| Clip | Dauer | Körper | M | Bewegung |
|---|---|---|---|---|
| **Fistus, viele davon auch für andere** | | | | |
| `faeuste_hoch` | 2,0 ↻ | Arme | 1 | Deckung in der Ich-Sicht (Kapitel 7), auch alle Gegner im Kampf |
| `trinken` | 1,6 | oben | 1 | linke Hand: 0,35 s heben, 0,9 s kippen, Kopf 20° im Nacken, 0,35 s absetzen. Kürzere Sachen stauchen den ganzen Clip, längere (Shake, Pflicht-Bier auf ex) halten nur das Kippen länger. Bierpong ist dreimal `trinken` |
| `essen` | 2,0 | oben | 4 | linke Hand zweimal zum Mund, abbeißen, kauen |
| `einwerfen` | 0,7 | oben | 4 | Pille und Pilz: linke Hand wirft es in den Mund, Kopf ruckt zurück |
| `schniefen` | 1,2 | oben | 4 | Kokain: linker Handrücken unter die Nase, Kopf fährt daran entlang und ruckt hoch |
| `rauchen` | 1,5 | oben | 3 | linke Hand führt Joint oder Zigarette zum Mund, Zug, Ausatmen. Danach steckt sie im Mund. Auch Gäste und Roadies |
| `einnicken` | 5,0 | ganz | 3 | Harry im Stehen: Kopf fällt, fängt sich, dann sacken Rumpf und Knie zusammen. Bei 3,55 s schreckt er hoch, Arme zur Seite, schaut sich um und steht wieder |
| `bong` | 2,5 | ganz | 4 | über den Tisch gebeugt, beide Hände am Rohr, danach Husten |
| `zapfen` | 1,6 | ganz | 3 | Kopf schräg unter dem Hahn, rechte Hand am Griff |
| `schnippen` | 0,4 | oben | 3 | rechte Hand nimmt die Glut aus dem Mund und schnippt sie bei 0,25 s nach vorn |
| `finger_im_hals` | 1,2 | oben | 4 | rechter Zeigefinger in den Mund, zweimal würgen. Geht in `kotzen` über |
| `kotzen` | 3,5 | ganz | 4 | krümmen 0,5 s, kotzen 2 s, Mund am Ärmel abwischen 1 s |
| `kopfnuss` | 0,85 | oben | 1 | 0,35 s Kopf in den Nacken, dann Stirn nach vorn, trifft bei 56 % |
| `raserei` | 1,0 ↻ | oben | 1 | drei wilde Schwinger, abwechselnd links und rechts, treffen bei 17, 50 und 83 % |
| `pinkeln` | 2,0 ↻ | oben | 3 | beide Hände vor dem Schritt, Oberkörper leicht zurück, der Hemdsaum verdeckt alles. Im Stand mit den Beinen aus `stehen_schlaeger` |
| `zittern` | 1,0 ↻ | Arme | 4 | Entzug |
| `krampf` | 0,8 | ganz | 4 | krümmt sich ruckartig |
| `trippeln` | 0,8 ↻ | ganz | 3 | Beine verschränkt, Knie zusammen. Auch die Wartenden am Dixi |
| `schnorren` | 1,5 | oben | 3 | rechte Hand aufhalten, Schultern hoch |
| `beleidigen` | 1,2 | oben | 3 | rechter Zeigefinger sticht dreimal nach vorn. Auch schimpfende Gäste, Spitzer, Holger und Türsteher |
| `groelen` | 2,5 | oben | 3 | Arme ausgebreitet, Kopf im Nacken, Oberkörper wippt |
| `schulterzucken` | 0,8 | oben | 11 | beide Handflächen nach oben |
| `getragen_werden` | 1,0 ↻ | ganz | 3 | waagerecht, Bauch nach unten, Arme und Beine strampeln. Rauswurf, unter Albrechts Arm, gepackte Gegner. Beim Losreißen doppelt so schnell |
| `am_bein_gezogen` | 1,3 ↻ | ganz | 6 | humpelt und zieht das linke Bein nach, daran hängt Kai |
| **Szenen mit Fistus** | | | | |
| `titelpose` | eine Pose | ganz | 2 | Kapitel 21 |
| `ueber_pult_haengen` | 3,0 ↻ | ganz | 7 | Eröffnung: Bauch auf der Pultkante, Oberkörper hängt über den Plattenspielern, Beine baumeln, rechter Arm rudert zu Udo |
| `abtasten` | 2,0 | ganz | 8 | schaut an sich hinunter, beide Hände klopfen die Hosentaschen ab |
| `taschengriff_1` bis `_5` | 1,2, der fünfte 2,0 | ganz | 8 | rechte Hand in die Tasche, Fundstück hochhalten, enttäuscht ansehen, über die Schulter werfen. Beim fünften stockt die Hand und zieht das Messer. Wird später gedrückt, hält das letzte Bild |
| `messer_halten` | 3,0 ↻ | ganz | 8 | hält das Messer mit beiden Händen vor das Gesicht, Kopf schief |
| `einatmen` | 1,5 | oben | 10 | Übergang in den Trip, auch Udo: Schultern hoch, Kopf in den Nacken |
| `schmieren` | 1,2 ↻ | ganz | 11 | steht auf dem Kistenturm zur Wand, Gewicht wechselt von Bein zu Bein, den rechten Arm führt der Code an den Strich |
| `flasche_klopfen`, `stolz` | 1,1 und 1,5 ↻ | ganz | 11 | klopft mit links auf den Boden der Flasche / Brust raus, zeigt mit dem Daumen auf sein Werk |
| `cancan` | 2,0 ↻ | ganz | 11 | vier Schläge: Knie hoch, Tritt, Knie hoch, Tritt, die Beine wechseln. Läuft im Takt der Musik |
| `liegen_sofa` | eine Pose | ganz | 12 | Hauptmenü: völlig still auf dem Rücken, ein Arm hängt herunter |
| `sofa_ruelpser` | 0,6 | ganz | 12 | Brust und Kopf rucken einmal hoch, danach wieder `liegen_sofa` |
| `wach_dixi`, `wach_lastenrad` | 3,0 ↻ | ganz | 6 | hängt rücklings aus der aufgeklappten Tür, die Beine klemmen drinnen / zugedeckt auf der Seite, Beine angezogen |
| `wach_discokugel`, `wach_sofa` | 3,0 ↻ | ganz | 7 | umklammert die Kugel mit Armen und Beinen / Kopf an der Schulter des Bärtigen, der spielt dazu `schlafen_arm` |
| `wach_plattenkoffer`, `wach_portraet` | 3,0 ↻ | ganz | 9 | Knie neben den Ohren / steht dahinter, Kopf durch die Leinwand |
| `wach_basstrommel`, `wach_vorhang` | 3,0 ↻ | ganz | 10 | zusammengerollt, zuckt bei jedem Schlag / eingewickelt, nur der Kopf schaut heraus, pendelt |
| `niederlage_1` | 5,0 | ganz | 6 | hängt an Armen und Beinen, schwingt dreimal, fliegt ab 2,0 s, steckt ab 2,6 s kopfüber im Container. Beim ersten Erwischtwerden nur bis 4 s |
| `niederlage_2` | 5,0 | ganz | 3 | kopfüber in der Schüssel, Beine zappeln, beim Spülen bei 2,5 s schneller. Der Rauswurf nimmt davon die ersten 3 s |
| `niederlage_3` | 5,0 | ganz | 9 | wird bis 2,0 s zusammengefaltet und liegt dann in der Kiste |
| `niederlage_4` | 5,0 | ganz | 10 | liegt auf dem Rücken auf den Händen, wird bei 4,0 s fallen gelassen |
| **Gäste und alle anderen** | | | | |
| `stehen_schlaeger` | 2,5 ↻ | ganz | 2 | Grundhaltung der Schläger, von Albrecht und Security: breitbeinig, Fäuste geballt, Arme abgespreizt, Brust raus |
| `stehen_aengstlich` | 2,5 ↻ | ganz | 6 | Grundhaltung der Ängstlichen: Schultern hochgezogen, Hände vor der Brust, Knie eng, Blick wandert |
| `halten` | eine Pose | nur linker Arm | 3 | Unterarm waagerecht, das Getränk steht senkrecht. Liegt über jeder Haltung, solange eine Figur etwas in der Hand hat |
| `handy` | 3,0 ↻ | oben | 6 | rechte Hand mit Handy vor der Brust, Kopf gesenkt |
| `knoechel`, `heranwinken` | 1,9 und 1,6 | oben | 6 | Jannik: Faust in der anderen Hand, zweimal drücken, Nacken nach beiden Seiten / die Hand klappt dreimal zu ihm hin |
| `winken` | 1,2 ↻ | oben | 4 | rechter Arm hoch. Zweiter Fistus, Einladung zum Bierpong, Holger ruft Roadies |
| `klaps` | 0,6 | oben | 7 | flache rechte Hand. Albrecht auf Fistus' Wange, Gäste nach der großen Prügelei auf seine Schulter |
| `panik` | 0,7 ↻ | oben | 3 | Arme über dem Kopf, dazu `rennen` |
| `petzen` | 1,5 | oben | 3 | zieht am Ärmel und zeigt hinter sich |
| `angeekelt` | 1,2 | oben | 3 | Hände abwehrend, Kopf weggedreht |
| `auslachen` | 2,0 ↻ | ganz | 3 | linke Hand am Bauch, rechte zeigt auf Fistus, Oberkörper wippt. Auch die Lacher der Eröffnung |
| `huepfen` | 1,0 ↻ | ganz | 3 | beidbeinig, Fäuste oben |
| `tanzen_2`, `tanzen_3` | 1,8 ↻ | ganz | 6 | Arme pumpen / Schritte zur Seite mit Schulterwackeln, im Takt der Musik |
| `schlafen` | 4,0 ↻ | ganz | 2 | sitzend zurückgelehnt, Kopf zur Seite, Beine ausgestreckt |
| `schlafen_arm` | 4,0 ↻ | ganz | 7 | wie `schlafen`, linker Arm um Fistus |
| `kopfstand` | 2,0 ↻ | ganz | 2 | Hände auf dem Fass, Beine wackeln |
| `kopfstand_fallen` | 1,0 | ganz | 7 | kippt zur Seite auf den Rücken. Rückwärts gespielt steigt er wieder hinauf |
| `titelflug` | eine Pose | ganz | 2 | Gast im Hawaiihemd in der Titelszene: waagerecht nach hinten, Beine und Arme gespreizt, Becher links wie auf Bild 1 |
| `liegen_bauch`, `liegen_verdreht` | eine Pose | ganz | 3 | Liegehaltungen: auf dem Bauch, Arm unter dem Körper / Rücken, Beine über Kreuz, ein Arm über dem Kopf |
| `regenschirm` | 0,5 | oben | 3 | rechte Hand spannt auf und hält ihn über den Kopf |
| `rasensprenger` | 0,5 ↻ | ganz | 3 | steht steif, Arme schlenkern stoßweise. Die Drehung macht der Code |
| `luftballon` | 0,5 ↻ | ganz | 3 | flattert mit allen Gliedern, die Bahn macht der Code |
| `polonaise` | 1,0 ↻ | ganz | 11 | Hände auf den Schultern vorn, wirft abwechselnd die Beine |
| `geschunkelt` | 1,0 ↻ | ganz | 11 | für Tote: Arme über den Schultern der Nachbarn, Kopf hängt, Füße schleifen |
| `loeschen` | 1,0 ↻ | oben | 3 | Feuerlöscher unter dem linken Arm, die rechte Hand schwenkt den Schlauch. Security |
| `entsorgen_1a`, `entsorgen_1b` | 5,0 | ganz | 6 | Jannik an den Armen, Kai an den Beinen: dreimal schwingen, bei 2,0 s loslassen, Hände abklopfen. Auch beim ersten Erwischtwerden |
| `entsorgen_2a`, `entsorgen_2b` | 5,0 | ganz | 3 | zwei Security-Leute halten je ein Bein über der Schüssel, einer spült bei 2,5 s. Auch beim Rauswurf |
| `entsorgen_3a`, `entsorgen_3b` | 5,0 | ganz | 9 | zwei Roadies drücken ihn in die Kiste, Deckel zu bei 2,5 s, setzen sich bei 3,5 s darauf |
| `haende_reichen` | 1,0 ↻ | oben | 10 | beide Arme hoch, reichen nach hinten weiter. Die Reihe unter Fistus sind acht Gäste mit Skelett |
| **Figuren mit Namen** | | | | |
| `erschrecken`, `vortrag` | 0,5 und 2,0 ↻ | oben | 6 | Bio-Bernd: Hände vor den Mund, auch die Bierpong-Spieler / erhobener Zeigefinger, die andere Hand kreist |
| `kleben` | 2,5 ↻ | ganz | 7 | Gretas Grundhaltung. In allen ihren Clips liegt die linke Hand unbewegt flach auf der 1,1 m hohen Theke, das Megafon hängt am Gurt |
| `ohrfeige` | 0,9 | ganz | 7 | Greta: holt rechts 0,45 s aus, schlägt durch |
| `megafon` | 1,6 | ganz | 7 | Greta: hebt es mit rechts zum Mund, 0,8 s Luft holen, 0,8 s brüllen. Auch für ihre Parolen |
| `kleben_betaeubt` | 1,5 ↻ | ganz | 7 | Greta: wankt, rechte Hand am Ohr |
| `kleben_haengen` | 1,0 | ganz | 7 | Greta K. o.: Beine sacken weg, sie hängt an der linken Hand. Das letzte Bild bleibt stehen |
| `muede` | 2,5 ↻ | ganz | 11 | die Menge beim fünften Mal: Schultern und Kopf hängen, Arme baumeln |
| `kleben_feiern` | 1,0 ↻ | ganz | 11 | Greta hüpft, rechter Arm mit Megafon oben |
| `filmen` | 3,0 ↻ | oben | 7 | Vivi hält den Stab rechts, spricht hinein, schwenkt auf Fistus |
| `klemmbrett` | 2,0 ↻ | oben | 9 | Holger hält es mit beiden Händen vor das Gesicht und späht darüber |
| `knutschen_1`, `knutschen_2` | 3,0 ↻ | ganz | 9 | das Pärchen, eng umschlungen, Köpfe wechseln die Seite |
| `trommeln` | 0,86 ↻ | ganz | 10 | `roadie_2` als Trommler, sitzend, zwei Schläge |
| **Bosse** | | | | |
| `bein_klammern` | 1,0 ↻ | ganz | 6 | Kai hängt am Boden an Fistus' linkem Bein |
| `streiten` | 2,0 ↻ | ganz | 6 | fuchtelt, bei 1,2 s ein Stoß gegen den anderen. Kai läuft 1 s versetzt |
| `huckepack_unten` | 1,0 ↻ | Arme | 8 | Jannik hält Kais Beine, darunter `gehen` oder `rennen` |
| `huckepack_oben` | 1,0 ↻ | ganz | 8 | Kai sitzt auf den Schultern |
| `augen_zuhalten` | 1,0 ↻ | Arme | 8 | Kai greift Jannik von oben über die Augen |
| `blind_rennen` | 0,7 ↻ | ganz | 8 | Jannik rennt, Arme tasten vor ihm |
| `griff_und_wurf` | 1,8 | ganz | 3 | 0,7 s Arme weit, greift, hält 0,6 s, wirft. Auch der Griff der Security ohne Wurf und Albrechts Würfe in den Container (Eröffnung, Schlussgag) |
| `unterm_arm_tragen` | 1,2 ↻ | Arme | 7 | Albrecht klemmt Fistus unter den rechten Arm, dazu `gehen` |
| `glatze_blenden` | 2,0 | ganz | 8 | 0,8 s ansetzen, Kopf senken und halten |
| `rammen_ansetzen` | 0,8 | ganz | 8 | Schulterrammen: geht tief, rechte Schulter vor |
| `rammen` | 0,5 ↻ | ganz | 8 | Lauf mit der Schulter voran, bis 6 m erreicht sind |
| `shirt_reissen` | 1,0 | ganz | 8 | greift mit beiden Händen ans Tanktop und reißt es auf |
| `schluchzen` | 1,5 ↻ | ganz | 8 | Hände vor dem Gesicht, Schultern zucken |
| `auflegen` | 2,0 ↻ | oben | 2 | linke Hand hinter dem Ohr, rechte dreht die Platte, wippt. Am Ende auch Fistus |
| `durchsage` | 2,0 ↻ | oben | 7 | Udo: Mikrofon rechts am Mund, linker Arm weit zum Publikum |
| `pose` | 2,5 | ganz | 10 | Udo dreht sich zum Publikum, Hand an der Sonnenbrille, Hüfte raus |
| `pult_nehmen` | 1,2 | oben | 10 | greift eine Portion und wirft sie ein |
| `robben` | 1,2 ↻ | ganz | 10 | Udo zieht sich auf den Unterarmen zur Nebelmaschine, 3 s lang |
| `vorrat_kippen` | 1,5 | ganz | 10 | Udo kniet und leert einen Beutel in die Nebelmaschine |

### Modelle

Alle aus Blender-Skripten, Vorgaben in Kapitel 21.

| Datei in `modelle/` | Inhalt | Skript |
|---|---|---|
| `fistus` | alle Teile aus Kapitel 21, dazu das Hawaiihemd zum Überziehen und `kopf_glatt`: Kopf mit Ohren und kurzen Haaren #2d2018, vorn nur eine glatte Fläche in #d99a78, für den Gast ohne Gesicht (Kapitel 13). Er wird Gästen mit diesem Hautton aufgesetzt | `figuren.py` |
| `kante`, `strich`, `broesel`, `ingo`, `hawaii`, `malte`, `runa`, `konstantin`, `vivi`, `ralle`, `holger`, `bjoern`, `paar_1`, `paar_2`, `security`, `roadie_1` bis `roadie_3`, `baertiger`, `banane` | je eine Figur mit allem, was nur sie trägt. Eigene Netze zum Ausblenden sind Vivis Handy mit Ringlicht am Stab, Gretas Megafon, Holgers Klemmbrett, Bio-Bernds Jutebeutel, Udos Sonnenbrille und das Pulver in seinem Gesicht (Kapitel 15). Bei `broesel` gibt es das Tanktop heil und zerrissen, darunter das Tattoo, dazu zwei Tränenbäche #84defd für Phase 3 | `figuren.py` |
| `gast_01` bis `gast_24` | Gäste aus dem Baukasten nach der Tabelle „Gäste" in Kapitel 21 | `figuren.py` |
| `menge_1` bis `menge_6` | Figuren ohne Skelett für die dichte Menge, je vier Netze: `grund`, `fistus`, `lachen`, `muede` | `figuren.py` |
| `menge_pruegel_1` bis `_3` | Paare ohne Skelett für die große Prügelei, je vier Netze `haltung_1` bis `_4` | `figuren.py` |
| `film_blondie`, `film_kram` | Messer mit Gesicht und der Kram aus der Tasche für die Messer-Szene (Kapitel 16) | `film_blondie.py` |
| `krawatte` | Kette aus 12 Gliedern mit Maul und Augen | `figuren.py` |
| `kleidung` | alle Teile aus L-ASO-12, vier Unterhosen, Hose und Rock zum Hinwerfen, Regenschirm, Partyhütchen, Verband | `requisiten.py` |
| `peruecke` | Perücke Nr. 7 zum Tragen, schief und gerade, 1.481 Dreiecke | `peruecke.py` |
| `requisiten` | alles, was in eine Hand oder auf einen Tisch passt, Liste unten | `requisiten.py` |
| `handsachen` | Trinkbares, Essen und Rauchwaren für die Nähe, zehn Schlagwaffen, sechs Fundgerichte | `handsachen.py` |
| `moebel` | Einrichtung von Club und Backstage, Liste unten | `requisiten.py` |
| `aussen` | alles Bewegliche und Freistehende auf dem Vorplatz, Liste unten | `requisiten.py` |
| `buehne` | Bühnentechnik, Liste unten | `requisiten.py` |
| `zone1` bis `zone3` | Wände, Boden, Türen und feste Einbauten je Zone, Liste unten. Kollision über Godots Namensendung `-col`. Die Bühne gehört zu `zone2` | `zonen.py` |
| `zone4` | Kulisse des Trips: schwebender Bühnenboden, wegfliegende Bühnenwände, Farbwirbel, Udos 12 m hoher Kopf mit der Verformung `mund_auf` | `zonen.py` |

**Netze je Datei.** Ein Name ist ein Netz. Maße sind Breite × Tiefe × Höhe in Metern. Wo keins steht, gelten die Kapitel 10 bis 15, das vorhandene Netz aus `requisiten.py` oder bei Kleinem die übliche Größe.

| Datei | Gruppe | Netze |
|---|---|---|
| `requisiten` | Getränke | `flasche_gruen`, `flasche_braun`, `flasche_radler`, `flasche_alkoholfrei`, `schnaps` (auch die Whiskyflasche der Titelszene), `gin`, `einmachglas`, `dose`, `dose_zerknuellt`, `becher`, `hugo` (Weinglas mit Minze), `strohhalm`, `shake` (Becher mit Deckel, 0,12 × 0,12 × 0,28), `bierkasten` (0,40 × 0,30 × 0,29, sechs Flaschen einzeln, 14 als ein Netz, ohne sie steht er leer im Hinterhof), `trinkgeldglas` (mit Knopf) |
| | Drogen, Rauch | `joint`, `zigarette`, `kippe` (auch im Rest), `aschenbecher`, `bong`, `gras`, `tuetchen`, `pulver`, `pille` (Farbe im Spiel), `pillen`, `pilz`, `pilze` |
| | Essen | `pizza` (angebissen), `doener`, `pommes`, `bratwurst` (mit Schuhabdruck), `schinken` (mit Sonnenbrille), `lauch` (neun Glieder: Griff 30 cm, eines mit 5 cm, sieben mit 15 cm, ausgeblendet wird von der Spitze her) |
| | Waffen, Werkzeug | `messer`, `schlagstock`, `lappen`, `mikrofonstaender`, `mikrofon`, `kabeltrommel` (0,36 Durchmesser), `schallplatte`, `feuerloescher` (mit Schlauch, 0,50 hoch), `handy` |
| | Szenen | `pfandbon`, `taschentuch`, `kondom` (verpackt), `frikadelle` (halb), `ketchup`, `senf`, `beutel` (Udos Vorrat), `pingpongball` |
| | Teilchen | `zahn`, `scherbe`, `konfetti`, `augenpaar` (leuchtend, für dunkle Ecken), `fliege` (1,2 cm, zwei Flügelnetze, die im Wechsel zu sehen sind) |
| | Deko | `gaffa`, `haarspray`, `selbstbraeuner`, `handtuch` (Udos Gesicht aus Flächen), `gebiss`, `stoeckelschuh`, `turnschuh`, `socke`, `schale`, `kissen`, `pfeifenschlauch`, `papierrolle` (mit 12 m Bahn als eigenes Netz), `gartenzwerg` (0,40 hoch, mit Joint), `zettel`, `pappschild`, `unterschriftenliste` (brennbar), `decke` (liegt auf Fistus im Lastenrad), `kabelsalat` |
| `moebel` | Tische, Sitze | `tisch`, `tisch_niedrig` (1,2 × 0,6 × 0,45), `stehtisch` (0,7 Durchmesser), `bierpong_tisch` (2,4 × 0,75, 20 Becher als eigenes Netz), `buffet` (3,0 × 0,9, mit Platten), `hocker` (0,40 Durchmesser, 0,45 hoch), `sofa`, `sofa_weiss`, `bierbank` (2,2 × 0,25 × 0,45), `biertisch` (2,2 × 0,5 × 0,77) |
| | Bar, Garderobe | `theke` (Stücke von 2 m, 0,7 tief), `zapfhahn`, `schnapsregal` (2,0 × 0,35 × 2,0, mit Flaschen), `fass`, `kreidetafel` (0,8 × 1,1), `jackenstaender` (1,8 × 0,5 × 1,7), `jacke` (mit Bierflasche in jeder Tasche), `pappaufsteller` (1,78 hoch) |
| | Licht, Technik | `lampe` (Stehlampe, 1,5 hoch), `lichterkette` (Stücke von 3 m), `discokugel`, `djpult` (3,0 × 0,9 × 1,1, mit zwei Plattenspielern), `box_kurz` (Ecken der Tanzfläche), `konfettikanone` (Rohr auf Dreibein, 0,5 × 0,5 × 0,8), `heizpilz` (0,8 Durchmesser, 2,2 hoch) |
| | Sonstiges | `muelleimer` (0,45 Durchmesser, 0,8 hoch, Müll darin eigenes Netz), `aquarium` (1,0 × 0,4 × 0,5, innen Bierdosen), `flipchart` (0,7 × 1,9 hoch), `kabelstapel` |
| | Backstage | `kiste_1` bis `kiste_3` (0,8, 1,2 und 1,6 breit, 0,7 tief und hoch), `kontrabasskiste` (2,0 × 0,75 × 0,55, liegend, Deckel eigenes Netz), `plattenkoffer` (0,9 × 0,6 × 0,5, Deckel eigenes Netz), `karton` (0,6 × 0,4 × 0,4), `portraet`, `schminktisch` (1,4 × 0,5 × 0,77), `sackkarre` (0,5 × 0,5 × 1,2) |
| `aussen` | Hinterhof | `muellcontainer` (2,0 × 1,3 × 1,4, Deckel eigenes Netz), `muelltonne` (0,58 × 0,74 × 1,07, Deckel eigenes Netz), `holztor` (2,0 breit, 2,2 hoch), `gully` (0,6 Durchmesser), `einkaufswagen` (0,6 × 1,0 × 1,0), `ratte` (0,22 lang, dazu der Schwanz) |
| | Eingang, Schlange | `teppich` (mit Brandloch), `palme` (mit Topf 1,8 hoch), `absperrpfosten` (1,0 hoch), `absperrband`, `schild` (Tafel 0,6 × 0,4 auf 2,2 hohem Pfosten, auch am Parkplatz), `standaschenbecher` (0,25 Durchmesser, 0,95 hoch) |
| | Parkplatz, Dixis | `kombi` (1,8 × 4,6 × 1,5, Klappe und Anlage eigene Netze), `auto` (1,8 × 4,3 × 1,45, drei Farben), `campingstuhl` (0,6 × 0,55 × 0,85), `grill` (0,5 Durchmesser, 0,9 hoch), `dixi` (1,1 × 1,1 × 2,3, Tür eigenes Netz) |
| | Übriges | `haltestelle` (3,0 × 1,5 × 2,4, Unterstand, Bank, zerbrochene Scheibe, Fahrplan), `laterne` (4,5 hoch), `taube` (0,30 lang, sitzend), `lastenrad` (0,85 × 2,3 × 1,2, Kiste vorn 0,8 × 1,1), `klapptisch` (1,2 × 0,6 × 0,77), `lauchkiste`, `wimpelkette`, `imbisswagen` (4,0 × 2,2 × 2,6, mit Plastikwurst) |
| `buehne` | – | `turm` (1,2 × 1,0 × 4,0, ersetzt `box_hoch` aus der Probeszene), `schlagzeug` (2,2 × 1,6 × 1,4, Basstrommel 1,0 Durchmesser), `basstrommel_offen` (Fell herausgenommen, Platz für Fistus), `nebelmaschine` (0,5 × 0,35 × 0,3), `pyrotechnik` (0,3 Durchmesser, 0,5 hoch), `monitorbox` (0,7 × 0,5 × 0,45), `vorhang` (16 × 6 hoch), `vorhang_rolle` (mit Fistus darin über der Bühne), `ventilator` (0,9 Durchmesser auf 1,3 hohem Ständer, Flügel eigenes Netz), `absperrgitter` (Stücke von 2 m, 1,1 hoch), `scheinwerfer`, `schmier_1` bis `schmier_6` (kleckernde Buchstaben F I S T U S, je 0,8 hoch, aus der Schrift des Logos) |
| `zone1` | – | Clubwand mit Tür und Notausgang, Hauswand, Brandmauer, Zaun, Bauzaun mit Törchen, Asphalt mit Pfützen |
| `zone2` | – | Halle mit Dachbalken und Stoffbahnen, Empore mit Geländer und Umrissen, Tanzfläche aus 120 Platten, Bühne mit Treppenaufgang und der Platte hinter dem Neonschild, Podest, Garderobe mit Tresen, `streifenvorhang` (brennbar), Klos mit Pinkelbecken, Kabinen (eine besetzt und zu) und Schüsseln, Waschbecken und Spiegelrahmen, Raucherhof |
| `zone3` | – | Flur, VIP-Raum, Garderobe, Lager mit Regalen, Türen, Rohre an der Decke, Leuchtstoffröhren, Treppe zur Bühne |

- **Flaschen haben drei Zustände,** auch Schnaps, Gin und Einmachglas: heil (`<name>`), ohne Boden (`<name>_ohne_boden`) und Zackenrand am Hals (`<name>_zacken`). Heil kann sie voll oder leer sein, die Flüssigkeit ist ein eigenes Netz `<name>_inhalt`, auch bei Bechern.
- **Tiere** haben kein Skelett. Sie bewegen sich auf Bahnen aus dem Code: Die Ratte huscht beim Hinsehen hinter den Container, die Fliege kreist über dem Buffet und krabbelt im Hauptmenü über Fistus' Gesicht, die Tauben ruckeln nur mit dem Kopf (eigenes Netz).
- **Hände:** Alle Figuren mit Skelett haben dieselben vier Handformen wie Fistus, nur in normaler Größe, Albrecht nach Kapitel 21.
- **Umgekipptes** wird nur gedreht, **Verbranntes** bekommt das Material Ruß. Ein zweites Netz `<name>_kaputt` haben `holztor` (Bretter gebrochen), `buffet` (Platten und Matsch am Boden), `box_kurz` und `turm` (Membranen eingetreten), `portraet` (Loch in der Leinwand), `pappaufsteller` (zerfetzt, Ende des Trips) und `discokugel` (Lager).
- Der Pappaufsteller ist eine flache Platte mit Udos Umriss aus denselben Farben, hinten braune Pappe.
- **Platzhalter bis zur endgültigen Grafik:** Es gibt schon `fistus`, `gast`, `chef`, `kante`, `security`, `security_2`, `roadie_1` bis `roadie_3`, `menge1` bis `menge6` und `requisiten`. Fehlende Figuren sind `gast` oder `chef`, umgefärbt, skaliert und mit einem Namensschild über dem Kopf. Fehlende Dinge sind einfache Körper in der richtigen Größe. Ein Bild nach Kapitel 24 darf Platzhalter zeigen, solange das Kriterium sie nicht nennt. Zonen bestehen aus einfachen Kästen in den Maßen aus Kapitel 14. Die Positionen der Dinge stehen in den Zonenskripten und gelten weiter, wenn später die Modelle kommen.

### Bilder, Musik und Ton

| Was | Woher | Ergebnis |
|---|---|---|
| Logo, vier Zonentitel, Heul-Emoji, Lach-Zeichen | `quellen/logo.py`, Vielecke mit Pillow gezeichnet | `bilder/*.png` |
| Titelbild beim Start | Kopie von `docs/referenz/bild1_rot.png` durch `quellen/logo.py`, liegt schon da. Die Nutzungsrechte an beiden Vorlagen sind geklärt, auch kommerziell | `bilder/titelbild.png` |
| Programmsymbol | `quellen/symbol.py`: Fistus' Kopf in Stufe 4 ohne Joint aus dem Kontaktbogen (`--bogen=fistus`), freigestellt mit dunklem Rand, mit Pillow als ICO in 16, 32, 48, 64, 128 und 256 Pixeln. Steht als `application/icon` in `export_presets.cfg` und als `config/icon` in `project.godot` | `bilder/icon.ico`, `bilder/icon.png` |
| Shop-Bilder, Screenshots, Film | `quellen/shop.py`, siehe Kapitel 5 | `docs/steam/`, Film in `build/steam/` |
| Schilder, Plakate, Aufdrucke | Schrift in der Welt nach Kapitel 21, Plakate dazu aus Vielecken | in den Szenen |
| Symbole der Anzeigen | im Code gezeichnet (`_draw`) | – |
| Neun Musikstücke, dreizehn Dateien | `quellen/musik.py musik` mit NumPy, danach OGG mit ffmpeg (`-c:a libvorbis -q:a 5`) | `musik/*.ogg` |
| Gebrabbel | `quellen/sprache.py` | `ton/stimme/*_brabbeln_*.wav` |
| Geräusche mit **K** in Kapitel 20 | `quellen/kenney.py build/extern/kenney ton` benennt sie nach der Tabelle unten um und trägt sie in ASSETS.md ein | `ton/*.ogg` |
| Laute und alle übrigen Geräusche (bearbeitete Aufnahmen, `docs/ASSETS.md`) | `quellen/geraeusche_laden.py ROH`, dann `quellen/geraeusche.py ROH ton` | `ton/*.wav`, `ton/stimme/*.wav` |

| Datei in Kapitel 20 | Datei bei Kenney |
|---|---|
| `schlag_leicht` | impactPunch_medium |
| `schlag_schwer`, `kopfnuss` | impactPunch_heavy, gleichzeitig mit dem eigenen `schlag.wav` |
| `tritt` | impactSoft_medium |
| `koerper_faellt` | impactSoft_heavy |
| `glas_splittert` | impactGlass_heavy |
| `flasche_abgestellt`, `flasche_faellt` | impactGlass_light |
| `dose_faellt`, `dose_zerknuellt`, `muelleimer_kippt` | impactTin_medium |
| `metall_kippt` | impactMetal_medium |
| `container_deckel`, `container_aufprall` | impactMetal_heavy |
| `staender` | impactMetal_light |
| `kabeltrommel_aufprall` | impactPlate_heavy |
| `box_tritt` | impactPlate_medium |
| `klemmbrett`, `handy_faellt` | impactPlate_light |
| `tisch_kippt`, `holztor_bricht` | impactWood_heavy |
| `kisten_rutschen`, `kiste_klappt` | impactPlank_medium |
| `schlagstock` | impactWood_light |
| `schritt_asphalt`, `schritt_beton` | footstep_concrete, für Beton 10 % höher abgespielt und mit Hall |
| `schritt_teppich` | footstep_carpet |
| `schritt_leuchtboden` | footstep_wood |
| `taschengriff` | cloth |
| `nehmen` | handleSmallLeather |
| `ausziehen` | clothBelt |
| `stich` | knifeSlice, chop |
| `messer_ziehen` | drawKnife |
| `wand_knarzt`, `turm_knarzt` | creak |
| `tuer_auf` | doorOpen |
| `tuer_zu` | doorClose |
| `plattenkratzer` | scratch |
| `menue_wahl`, `menue_ok`, `menue_zurueck` | click, confirmation, back |

Jede Datei bei Kenney wird höchstens für einen Namen gebraucht, nur `schritt_asphalt` und `schritt_beton` teilen sich ihre. Vergeben wird der Reihe nach.

Clubmusik wird nicht geladen, die beiden Alben aus Kapitel 4 sind nur Reserve.

### Wer was braucht

Modelle neu zu bauen braucht Blender, Töne und Musik Python mit NumPy. Wer nur programmiert, braucht beides nicht: Alle Ergebnisse liegen fertig im Repository.

## 24. Abnahme je Anforderung

| Weg | Bedeutung |
|---|---|
| T | Automatischer Test in `tests/`. Über dem Test steht die ID im Kommentar. Zufälliges wird mit festem Startwert und vielen Wiederholungen geprüft |
| B | Bild mit `--foto`, angesehen und mit der genannten Beschreibung oder Vorlage verglichen. Messwerte siehe Kapitel 21 |
| S | Testspiel von Hand auf dem Windows-PC, dafür steht ein Punkt in der Testliste |

- **M** ist der Meilenstein, in dem die Anforderung endgültig abgenommen wird. Vorläufige Fassungen aus früheren Meilensteinen zählen noch nicht.
- Bei T gelten die Startwerte dieses Dokuments. Wird ein Wert später geändert, liest der Test ihn aus der Wertedatei.
- `python3 quellen/abnahme.py 1` listet alle Anforderungen eines Meilensteins und zeigt, für welche noch ein Test fehlt.
- Einmal Abgenommenes muss in jedem späteren Meilenstein bestehen bleiben.

### Allgemeines, Geschichte, Einstieg, Krawatte

| ID | Abgenommen, wenn | Weg | M |
|---|---|---|---|
| L-ALLG-01 | Das Spiel läuft ohne Internet vollständig. Im Code gibt es keine Netzwerkklasse und im Menü keinen Mehrspieler-Punkt | T | 1 |
| L-ALLG-02 | Der erste vollständige Durchgang dauert laut Statistik 30–60 min, davon draußen 8–12, Club 15–25, Backstage 6–10, Bühne 5–8 | S | 13 |
| L-ALLG-03 | Auf dem Kontaktbogen aller Figuren wirkt jede erwachsen, kein Text macht jemanden jünger als 18 | B | 13 |
| L-ALLG-04 | Nach jedem Zonenwechsel und nach der großen Prügelei liegt ein Spielstand mit Zone, Punkten und Statistik vor. Laden stellt Fistus an den Zonenanfang. Nach einer Niederlage ist alles aus dem Abschnitt „dauerhaft" (Kapitel 19) wie zuletzt, alles andere wie gespeichert | T | 1 |
| L-ALLG-05 | Nichts aus Kapitel 11 des Lastenhefts ist im Spiel erreichbar | S | 13 |
| L-STORY-01 | Nach der Eröffnung ist ohne Erklärung klar, dass Fistus sein Lied hören will | S | 7 |
| L-STORY-02 | Noten und Akkorde des Can-Can in `quellen/musik.py` stimmen mit Kapitel 20 überein, 120 Schläge pro Minute, 60 s lang, keine fremde Datei in `musik/`. Es klingt nach albernem Party-Pop | T, S | 5 |
| L-STORY-03 | Der Selbstlauf kommt nach dem Sieg über Udo ohne Eingriff über Schild, Lied und Schlussparty bis zum Hauptmenü | T | 11 |
| L-STORY-04 | Von 1.000 Gefragten lachen 95 % (±2), im Test ohne die Grenze je Zone, und tragen das Zeichen. Wer es trägt, bringt beim Umhauen 200 Punkte extra. Höchstens ein Kenner je Zone. Ein Bild zeigt das Zeichen aus Kapitel 21 | T, B | 3 |
| L-STORY-05 | Kein Text nennt „Can-Can", „Galop" oder „Offenbach", außer der Zeile zum Lied im Abspann. Nirgends steht oder klingt „DÖÖÖ", jeder Liedwunsch ist ein eingesprochener, verständlicher Satz | T | 5 |
| L-START-01 | Die Eröffnung läuft in 26 s (±2) nach Kapitel 16 ab. Bilder bei 2, 8, 13, 18 und 22 s zeigen die beschriebenen Einstellungen | T, B | 7 |
| L-START-02 | Start bei 0 % ohne Entzug, auch nach 60 s Warten. Das Tor geht erst nach dem Pflicht-Bier auf, danach steht der Pegel bei 40 % | T | 1 |
| L-START-03 | Alle acht Tafeln kommen nacheinander mit der eingestellten Taste, nach dem Bier spricht die Krawatte. Nach einer Niederlage kommt beides nicht noch einmal | T | 1 |
| L-KRAW-01 | Auf 100 Schandtaten im Abstand von 15 s folgt zu 20 % (±8) ein Lob, jeder Hinweis aus Kapitel 22 höchstens einmal. Die Blasen sind rot und ohne Stimme | T, S | 4 |
| L-KRAW-02 | Jede Stufe benutzt nur Sätze ihrer Stufe und darunter, in Stufe 4 kommen die Sätze in Großbuchstaben dazu | T | 4 |
| L-KRAW-03 | Vor der Messer-Szene kommt kein Eifersuchtssatz, danach ist es jeder vierte und immer einer beim ersten Stich | T | 4 |
| L-KRAW-04 | Vier Bilder, je Stufe eines: Die Krawatte richtet sich auf, Knoten und breite Spitze sind zu erkennen, sie wird größer, ab Stufe 3 hat sie Augen | B | 4 |

### Spielablauf und Zone 1

| ID | Abgenommen, wenn | Weg | M |
|---|---|---|---|
| L-ZONE-01 | Drei Selbstläufe (Verkleidung, Aufhetzen, Kampf) kommen alle in den Club | T | 1 |
| L-ZONE-02 | Die Backstage-Tür ist zu, bis Albrecht K. o. ist | T | 1 |
| L-ZONE-03 | In Zone 3 greifen Gegner an, es erscheint nie eine Boss-Leiste | T | 1 |
| L-ZONE-04 | Ist Udo besiegt, folgt das Ende | T | 1 |
| L-ZONE-05 | Kampfdauer = Leben ÷ Schaden je Sekunde bei leichten Schlägen, ohne Trick, Turm und Udos dritte Phase. Bei 0 % und Wahnsinn Stufe 1, also im Entzug, dauert jeder Boss mindestens viermal so lang wie bei 80 % in Stufe 2 (draußen) oder 3. Nirgends eine Sperre nach Pegel | T | 1 |
| L-ZONE-06 | Nach einer Niederlage: letzter Zwischenspeicher, sonst Zonenanfang, Leben 100, Pegel wie zuvor, mindestens 25, höchstens 99, Punkte wie gespeichert, der Abschnitt „dauerhaft" (Kapitel 19) wie zuletzt. Nach einer Niederlage gegen Albrecht ist die große Prügelei weiter gewonnen. „Zone neu starten" wirkt gleich, ohne Szene | T | 1 |
| L-ZONE-07 | Jede der vier Szenen dauert 5 s (±0,5), zeigt den richtigen Ort und eine Ausrede aus A.5 | T, B | 10 |
| L-ZONE-08 | Vor der gewonnenen Prügelei endet jedes Ansprechen und jeder Angriff bis 2,5 m mit Klaps und Wurf ohne Schaden, danach hetzt die Krawatte. Nach dem Sieg beginnt der Kampf. In Meilenstein 1 zählen nur die Tasten, die es schon gibt | T | 1 |
| L-ZONE-09 | Jeder Übergang geht nur unter seiner Bedingung auf, kein Weg führt zurück, bis die Schlussparty vorbei ist | T | 1 |
| L-ZONE-10 | Mit beliebig vielen Schandtaten bleibt der Wahnsinn draußen bei höchstens 35, im Club bei höchstens 80 | T | 1 |
| L-ZONE-11 | Beim Betreten von Zone 3 und 4 stehen vier Bier bereit, auch nach einer Niederlage | T | 1 |
| L-ZONE-12 | Für jede Szene aus der Liste in Kapitel 16 außer der Endabrechnung gilt: ab dem zweiten Mal mit 0,6 s Halten überspringbar, die in Kapitel 16 genannten neuen schon beim ersten Mal, die Schlussparty über das Pausenmenü, auch nach „Neu anfangen". Ihr Ergebnis tritt trotzdem ein | T | 11 |
| L-ZONE-13 | Vier Bilder zeigen DRAUSSEN, DRINNEN, HINTEN und OBEN in den Buchstaben des Logos, je 2,5 s | T, B | 12 |
| L-ZONE-15 | In jeder Zone stehen ein Großgerät, zwei Trupps Kleinvieh und ein Kater. Jedes Gerät wirft um, zählt je Auslösung und braucht danach Pause | T, B | 12 |
| L-ZONE-16 | Leben und Schaden nach Tabelle, vier Kampfarten. Verlieren, Speichern und Laden. Je 100 Zufallsstarts für alle drei ohne verbotene Überschneidung, ohne Festhängen und ohne Zuschauer im Möbel. Alle drei Selbstläufe besiegen sie | T | 12 |
| L-ZONE-14 | Je Zone: Weg vom Start zum Ausgang im Wegenetz, Rundweg (zwei getrennte Wege zwischen zwei Räumen), zwei Höhen über 2 m Unterschied, Kampfplätze mit 8 × 8 m freier Fläche und zwei Ausgängen, mindestens drei Entdeckungen im Grundriss. Dazu je Zone ein Test, der trödelt, alle umhaut und verliert und danach trotzdem weiterkommt. Grundriss und Fotos in Augenhöhe je Raum | T, B | 10 |
| L-DRAUSSEN-01 | Der Weg Verkleidung funktioniert. Das Hemd bleibt liegen, wenn der Gast aufsteht, er trägt dann ein Unterhemd. Die Neigung wächst bei 100 % Pegel sechsmal so schnell wie bei 0 % | T, S | 6 |
| L-DRAUSSEN-02 | Ohne Hemd endet jeder Versuch bei jedem Pegel mit einem Schubs, der nicht als erwischt zählt | T | 6 |
| L-DRAUSSEN-03 | Der Weg Aufhetzen funktioniert, Jannik und Kai verlassen dabei die Tür | T, S | 6 |
| L-DRAUSSEN-04 | Einmal erwischt heißt Container ohne Schaden, zweimal heißt Kampf, auch gemischt über beide Wege | T | 6 |
| L-DRAUSSEN-05 | Jannik ist 2,05 m groß und langsam, Kai 1,60 m und schnell. Beide greifen im selben Kampf an und streiten hörbar | T, B | 6 |
| L-DRAUSSEN-06 | Nach dem Schmuggeln kommt das Duo huckepack mit 600 Leben. Ausweichen unter 2,5 m lässt es gegen die Einrichtung rennen, danach ist es 4 s offen | T, S | 8 |
| L-DRAUSSEN-07 | Bio-Bernd hat alle sechs Merkmale, hält unter 4 m Vorträge und schlägt mit dem Lauch | B, S | 6 |
| L-DRAUSSEN-08 | Ausweichen in den letzten 0,45 s lässt Jannik auf Kai schlagen: 50 Leben weg, 4 s offen. Zu früh wirkt nicht. Nach jedem Schwinger ist Fistus' Bein frei. Eine gemeinsame Leiste, beide fallen zusammen | T, S | 6 |
| L-DRAUSSEN-09 | Übersichtsbild und Rundgang zeigen alle acht Bereiche mit allem aus der Tabelle, in den Pfützen spiegelt sich das Neonlicht | B, S | 6 |
| L-DRAUSSEN-10 | Jede Fehlerart wird als Fehler erkannt, nach dem ersten kommt eine Warnung, nach dem zweiten ist Fistus erwischt. Antworten sind je Pegel nach Kapitel 17 verändert. Kein Kotzen, Blackout oder Entzug | T, S | 6 |
| L-DRAUSSEN-11 | Hinter der Tür ist das Hemd weg, nach nicht bestandener Prüfung trägt er es weiter | T | 6 |
| L-DRAUSSEN-12 | Kommt ein Petzer an, stellen sie vier Fragen, wird er abgefangen, drei | T | 6 |
| L-DRAUSSEN-13 | Nach drei beliebigen Provokationen prügeln sich alle, die Tür ist 15 s frei. Zu spät heißt erwischt, nicht hingehen bleibt folgenlos, die Schlange füllt sich wieder | T | 6 |
| L-DRAUSSEN-14 | Der erste Treffer gegen einen der beiden startet den Kampf zu jedem Zeitpunkt | T | 6 |
| L-DRAUSSEN-15 | Keine Schandtat neben den Türstehern löst einen Angriff aus, sie kommentieren nur. Auf Beleidigungen schimpfen sie zurück | T | 6 |
| L-DRAUSSEN-16 | Holt Jannik aus, hängt Kai an Fistus' Bein und bremst ihn auf ×0,3. Sonst tritt er und lästert | T, B | 6 |
| L-DRAUSSEN-17 | Drei Lauchschläge, dann 2,5 s offen. Der Lauch wird je Treffer 15 cm kürzer, bis 30 cm | T | 6 |
| L-DRAUSSEN-18 | Drei Tritte kippen ein Dixi-Klo um, aus dem besetzten kommen danach weiter Flüche | T, B | 6 |

### Zone 2 bis 4

| ID | Abgenommen, wenn | Weg | M |
|---|---|---|---|
| L-CLUB-01 | Greta trägt blonde Zöpfe, Latzhose und Megafon, ihre linke Hand klebt an der Bar, sie verlässt ihren Platz nie | T, B | 7 |
| L-CLUB-02 | In Zone 3 und im Kampf gegen Udo gibt es keine Ökos. Auf dem Bogen aller Schilder und Aufdrucke ist nichts Echtes | T, B | 10 |
| L-CLUB-03 | Ohne Anlass greift keiner der beiden in 3 min an. Der Sieg bringt drei Pilze oder ein Einmachglas, das wie Schnaps und Cannabis wirkt | T | 7 |
| L-CLUB-04 | Übersichtsbild und Rundgang zeigen alle zehn Bereiche mit allem aus der Tabelle. Die Bühne ist von der Tanzfläche aus zu sehen und nicht erreichbar | T, B, S | 7 |
| L-CLUB-05 | Alle zehn Wünsche sind erfüllbar, schon Erledigtes zählt, auch vom Vorplatz und nach dem Laden, Unmögliches wird übersprungen, nach 120 s kommt der nächste | T | 7 |
| L-CLUB-06 | Die Prügelei beginnt nur, wenn alle drei Bedingungen erfüllt sind, und wählt die Variante nach dem Weg durch die Tür | T | 8 |
| L-CLUB-07 | Sieht Spitzer den Diebstahl, greifen drei Gäste an und er selbst mit dem Lappen. Dreht er sich weg, passiert nichts. Liegt er, ist die Theke frei | T, S | 7 |
| L-CLUB-08 | Greta und Spitzer lassen sich unabhängig voneinander bekämpfen, sie steht nicht im Durchgang zur Theke | T | 7 |
| L-CLUB-09 | Durchsuchen und Umtreten von Mülleimern bringt Funde nach Kapitel 11, einer steht an der Tanzfläche | T | 3 |
| L-CLUB-10 | Unter 3 m laden die Spieler ein. Fistus trinkt in 5 s alles aus, Pegel +40 %, alle vier schauen ihn an | T, B | 7 |
| L-CLUB-11 | Spiegelbilder in allen vier Stufen zeigen den richtigen Kopf, Kleidung und Flecken, dazu den Satz der Stufe | T, B | 7 |
| L-CLUB-12 | Gewonnen ist erst, wenn alle Gegner liegen, dann wird gespeichert. Nach einer Niederlage startet sie beim Betreten der Tanzfläche neu, die Messer-Szene kommt nur einmal. Das Duo bringt einmal Boss-Punkte | T | 8 |
| L-CLUB-13 | Das Megafon wirft Fistus 4 m zurück, ein Treffer beim Luftholen betäubt sie 3 s. Auch K. o. hängt sie an der Bar | T, B | 7 |
| L-CLUB-14 | Drei Wellen mit 3, 3 und 4 Leuten, nur die letzte mit Schlagstöcken, davor die Messer-Szene | T | 8 |
| L-CLUB-15 | Der Kopfstand-Gast stützt beide Hände auf den Tisch und hat den Schlauch im Mund, drei Freunde feiern. Beim Rempeln stürzt er vor den Tisch und steht nach 20 s wieder kopf. Ein Wurf auf die Bühne löst Udos Durchsage aus | T, B | 7 |
| L-BACK-01 | Bilder von Flur, VIP-Raum, Garderobe und Lager zeigen alles aus Kapitel 14. Der Schminkspiegel antwortet wie der Klospiegel | T, B | 9 |
| L-BACK-02 | In Zone 3 stehen genau sieben Leute mit Bändchen, jeder auf seinem Platz, sonst keine Gäste. Roadies in der Pause lassen sich anschnorren und nach dem Lied fragen | T | 9 |
| L-BACK-03 | Mit Perücke, UDO-Shirt und Sonnenbrille greift kein Roadie an, jeder Befehl und jede Durchsage wirkt. Jeder Anlass lässt ihn auffliegen, der Spiegel richtet die Perücke. Holger ruft höchstens dreimal und muss besiegt werden. Ohne Verkleidung bleibt der Ablauf gleich | T, B | 9 |
| L-BUEHNE-01 | Nach 100 Versuchen an jeder Kante steht Fistus noch auf der Bühne. Nach einer Niederlage beginnt er am Treppenaufgang. Die Menge füllt den Raum davor | T, B | 10 |
| L-BUEHNE-02 | Nimmt Fistus eine Portion, wirkt sie bei ihm und fehlt Udo, und umgekehrt | T | 10 |
| L-BUEHNE-03 | Nebel hält 12 s, die Feuerfontäne macht 25 Schaden bei Fistus wie bei Udo und setzt Pult und Vorhang in Brand | T, B | 10 |
| L-BUEHNE-04 | Nach fünf Tritten kippt der Turm auf Udo, 200 Schaden, nur einmal je Kampf. Danach klingt die Musik blechern | T, S | 10 |

### Gäste, Gegner, Bosse, Ende

| ID | Abgenommen, wenn | Weg | M |
|---|---|---|---|
| L-GAST-01 | Im Sichtkegel wird Klauen bemerkt, dahinter, verdeckt oder abgelenkt nicht. Nach einem Rülpser schauen alle im Umkreis von 6 m her | T | 3 |
| L-GAST-02 | Von 40 Gästen sind 20 Meckerer, 10 Schläger und 10 Ängstliche. Auf einem Bild sind die drei Arten an Haltung und Gesicht zu unterscheiden | T, B | 6 |
| L-GAST-03 | Beim ersten Treffer fallen Gin und Tütchen Kokain, er droht mit dem Anwalt und rennt weg. Aussehen wie in L-GRAFIK-10 | T, B | 7 |
| L-GAST-04 | Vivi kommentiert Schandtaten im Umkreis von 10 m, ihr Licht blendet unter 6 m. Liegt das Handy, steigt die Zahl weiter. Sie greift nie an und geht nur K. o. | T, B | 7 |
| L-GAST-05 | Till redet beim Beklauen, bei Treffern und K. o. weiter und wehrt sich nie. Sein Tisch hat den größten Vorrat | T, S | 9 |
| L-GAST-06 | Dasselbe Pärchen steht in jedem Raum, den Fistus betritt, steht nach jedem Schlag wieder auf, stirbt nie und wird nur umgestellt, wenn er nicht hinsieht | T, S | 9 |
| L-GAST-07 | Nach zehn umgehauenen Gästen ist die Sollzahl in 100 s wieder erreicht. Figuren mit Namen kommen nicht wieder | T | 3 |
| L-GAST-08 | Zeugen einer Tötung in 12 m Umkreis rennen weg, Gegner nicht. In der großen Prügelei und in Bosskämpfen bleiben alle. Im Club kommen sofort vier Security-Leute | T | 3 |
| L-GAST-09 | Beide Schlafenden reagieren auf keinen Treffer und kein Feuer, lassen sich einmal beklauen, der Bärtige ist danach verrußt | T, B | 7 |
| L-GEGN-01 | Ärger 30, 60 und 100 ruft einen, zwei und vier Leute. Harmlose Taten bringen 3, andere 15. Er sinkt nach 10 s Ruhe. In der großen Prügelei und gegen Albrecht steht er still | T | 3 |
| L-GEGN-02 | Roadies greifen auf Sicht an, werfen Kabeltrommeln, schwingen Mikrofonständer und machen nach drei Angriffen 5 s Pause, in der sie offen sind | T, S | 9 |
| L-GEGN-03 | Holger schlägt nie, entkommt aus Flur und Garderobe, flieht im Lager unter 5 m, ruft dort alle 12 s zwei Roadies, höchstens dreimal. Steht Fistus auf dem Laufsteg, wartet er damit, bis die letzten Roadies oben sind. Danach ist er außer Puste und langsamer. Er geht auch durchs Messer nur K. o. Danach ist die Treppe frei. Das gelingt auch, wenn Fistus vor der ersten Flucht einen Filmriss hat. Würfe, Tritte und Packen in Flur und Garderobe bringen Holger nie K. o. | T | 9 |
| L-GEGN-04 | Bei zehn Gegnern greifen nie mehr als fünf an, nie mehr als zwei sind zugleich zwischen Beginn der Ansage und Treffer, und zwischen zwei Ansagen liegen mindestens 1,2 s | T | 1 |
| L-GEGN-05 | Der Rauswurf endet kopfüber im Klo: Leben −10, nie unter 5, Pegel −10, Sache weg. Losreißen gelingt mit 5 Tastendrücken je Sekunde in etwa 4 s. Kein Neustart der Zone | T, S | 3 |
| L-BOSS-01 | Ein letzter Treffer mit dem Messer schickt Jannik und Kai, das Huckepack-Duo und Albrecht nur K. o., Udo beendet der Amoklauf. Alle liegen bis zum Zonenende und stöhnen | T | 10 |
| L-BOSS-02 | Griff und Wurf befördern Fistus 8 m weit, das Schulterrammen in Phase 2 wirft ihn um. Die Glatze blendet nur, wenn er hinsieht | T, S | 8 |
| L-BOSS-03 | Mit Shake ist Albrecht 1,5-mal so schnell. Er bleibt langsam, wenn der Shake geklaut oder der Hocker umgekippt ist oder er beim Trinken auf 400 Leben fällt. Fistus heilt der Shake um 20 | T | 8 |
| L-BOSS-04 | In Phase 3 ist das Tanktop zerrissen, das Tattoo „Mutti" lesbar, er heult und schlägt blind um sich | T, B | 8 |
| L-BOSS-05 | Udo sieht aus wie in L-GRAFIK-10. Kein Satz von ihm enthält „ich", „mich", „mir" oder „mein" | T, B | 10 |
| L-BOSS-06 | Nach jedem dritten Schlag posiert er 2,5 s offen. Eine zurückgehauene Platte macht 25 Schaden | T, S | 10 |
| L-BOSS-07 | Jede der drei Drogen ändert Tempo, Treffer oder Blick sichtbar. Ist das Pult leer oder verbrannt, macht er nur noch ×0,6 Schaden | T, B | 10 |
| L-BOSS-08 | Der Trip kommt auch bei leerem Pult. Bilder zeigen Riesenkopf, Menge mit Fistus' Gesicht und drei Udos. Zwei zerplatzen zu Bier und Essen und kommen wieder, der dritte hält stand | T, B | 10 |
| L-BOSS-09 | Die Wut ist ohne Treffer nach 100 s voll, mit Dauertreffern frühestens nach 50 s, Udos Leiste läuft dabei von 50 % auf null. Bis dahin laufen mindestens fünf Wortwechsel zwischen Krawatte und Blondie. Nach dem Amoklauf folgt der harte Schnitt mit Pappaufsteller und liegendem Udo. Im Trip kein Blackout, Kotzen oder Entzug | T, B | 10 |
| L-BOSS-10 | Albrecht ist jederzeit verwundbar, außer 1 s beim Phasenwechsel, und hält 1,8-mal so viel aus wie das Huckepack-Duo. Es braucht keinen Trick, nur Ausdauer | T, S | 8 |
| L-ENDE-01 | Sprung vom Pult mit gefülltem Saal, 30 s Tanz, Kamera auch von vorn, dann ohne Schnitt Ich-Sicht. Kein Rest von Unverwundbarkeit, auch nach Abbruch (`tests/ende_abbruch.gd`) | T, B, S | 11 |
| L-ENDE-02 | Fünf immer kürzere Wiederholungen, beim fünften Mal Stöhnen, dann Wurf in den Container | T, B | 11 |
| L-ENDE-03 | Fotos, Urkunde, Bon, Abspann in 60 s ± 6, Namenteil höchstens 12 s, Punkte eingefroren, Stand bleibt | T, S | 11 |
| L-ENDE-04 | „UDOPIA" hängt in Zone 2 und 4. Das Schlussbild der Szene zeigt „Fistus  fest" in Ketchup und Senf an der Wand, das Schild liegt unten | B | 11 |
| L-ENDE-05 | Fistus hebt eine der geworfenen Platten auf, und genau die spielt sein Lied: Sie stammt aus dem Kampf, danach startet der Can-Can | T, B | 11 |
| L-ENDE-06 | Aufwachen neben Harry und Bananenmann, 10 bis 15 s, danach steuerbar am selben Fleck | T, B | 11 |
| L-ENDE-07 | Alle Türen beidseitig, 30 Wechsel ohne Speicherwachstum, Zufallsspieler 10 Min je Zone ohne Fund, Weiterfeiern am selben Ort, Selbstlauf `--bis=frei` | T, S | 11 |
| L-ENDE-08 | Banner nach dem dritten Ärger, beide Antworten, Niederlage und Sieg ändern den Fortschritt nicht | T, B | 11 |

### Klauen, Schandtaten, Punkte

| ID | Abgenommen, wenn | Weg | M |
|---|---|---|---|
| L-KLAU-01 | Jeder Ort der Tabelle „Nachschub" in Kapitel 11 gibt an Getränken, Drogen und Essen her, was dort steht, und füllt sich nur ungesehen nach. Bier ist in jeder Zone immer zu bekommen, auch nach Zerstörung | T | 1 |
| L-KLAU-02 | Nach einem Treffer verliert der Gast seine Sache, Fistus kann sie nehmen | T | 1 |
| L-KLAU-03 | In der Hand ist nie mehr als eine Sache. Konsumieren geht auch mitten im Kampf, Treffer brechen es nicht ab | T | 1 |
| L-KLAU-04 | Beim Nehmen landet die alte Sache vor den Füßen und bleibt benutzbar | T | 1 |
| L-KLAU-05 | E nimmt einem Gast sein Getränk in 0,4 s. Geschlagen fliegt es 0,9 s und lässt sich fangen | T | 1 |
| L-KLAU-06 | Flasche, Dose und Becher lassen sich werfen und mit den Werten aus Kapitel 10 schlagen, vor ABSTECHEN schlägt nur die Faust. Eine volle Flasche ist nach dem ersten Treffer leer | T | 1 |
| L-KLAU-07 | Jede Gästeart reagiert auf Klauen, Beleidigen, Anpinkeln und Schläge wie in Kapitel 12 | T | 3 |
| L-ASO-01 | Bei leerer Blase kommen 1,5 s, bei voller etwa 8 s. Auf der Pfütze rutschen 60 % (±5) aus, Gäste reagieren entsetzt. Zu sehen ist nur der Strahl | T, S | 3 |
| L-ASO-02 | Von 1.000 Schnorrversuchen ohne Anmachen und ohne den Spruch mit den zwei Euro klappen 20 % (±3), nie gibt es Geld, nach jeder Absage beleidigt Fistus | T | 3 |
| L-ASO-03 | Reste geben +8 % Pegel. Jeder Rest hebt die Kotz-Chance 60 s lang um 20 Prozentpunkte | T | 4 |
| L-ASO-04 | Alles aus der Tabelle „Zerstören" außer der Bühnentechnik geht nach der genannten Zahl Tritte kaputt und lenkt Gäste 4 s ab. Das Buffet lässt sich nicht essen | T | 3 |
| L-ASO-05 | Liegende lassen sich anpinkeln, ausziehen und einmal beklauen. Schläge ändern nichts an ihnen | T | 3 |
| L-ASO-06 | Nach dem Ausziehen trägt jede Figur in jeder Haltung Unterwäsche, die Brust, Schritt und Po bedeckt, mindestens acht Arten kommen vor. Fistus trägt je Körperstelle höchstens ein Teil | T, B | 6 |
| L-ASO-07 | Weggeschnippte Glut zündet Brennbares nach 1,5 s an. Die Pyrotechnik prüft L-BUEHNE-03 | T | 3 |
| L-ASO-08 | Zigaretten kommen nur vom Schnorren und aus Aschenbechern, stecken im Mund, lassen die Hand frei und beenden keinen Entzug | T | 3 |
| L-ASO-09 | Alles aus der Tabelle „Feuer" brennt ohne Löschen 30 s, verletzt, springt nicht über und bleibt verrußt. Im Club wird gelöscht. Durch Feuer gibt es nur K. o. | T, B | 3 |
| L-ASO-10 | 30 s nach vollem Drang ist die Hose nass, für 90 s, mit dunklem Fleck, quatschenden Schritten, Abstand der Gäste und 300 Punkten | T, B, S | 3 |
| L-ASO-11 | Beleidigen geht bei jeder Figur, die Gruppe passt zu dem, was man sieht. Jedes vierte Schnorren ist eine Anmache | T | 6 |
| L-ASO-12 | Ein Kontaktbogen zeigt Fistus mit jedem Teil aus der Tabelle | T, B | 6 |
| L-ASO-13 | Klo und Pinkelbecken zeigen genau „+0 Bestimmungsgemäßer Gebrauch" | T | 3 |
| L-PUNKT-01 | Jede Zeile aus A.16 erscheint bei ihrer Tat mit genau diesem Text und Grundwert | T | 7 |
| L-PUNKT-02 | Für jeden der 13 Schwerpunkte und „Rumstehen" ergibt ein Beispiel den richtigen Titel, ebenso für alle fünf Ränge. Nach Speichern und Laden kommt derselbe heraus | T | 11 |
| L-PUNKT-03 | Der Multiplikator steigt nur durch andere Arten innerhalb von 8 s bis ×5. Gleiche Taten bringen 100, 100, 50, 25 und 10 % | T | 3 |
| L-PUNKT-04 | Nach einem Selbstlauf gibt es acht Fotos aus allen gespielten Zonen, auf jedem ist Fistus zu erkennen. Sie wirken wie schlechte Handyfotos | T, B | 11 |

### Werte, Kampf, Messer

| ID | Abgenommen, wenn | Weg | M |
|---|---|---|---|
| L-WERT-01 | Bier +12, Radler +6, alkoholfreies 0, Schnaps +25, Drogen +8. Die Stärke stimmt mit der Tabelle in Kapitel 8 überein | T | 1 |
| L-WERT-02 | Keine Aktion senkt den Wahnsinn. Die Stufe wechselt beim ersten Bier und bei 20, 55 und 85 | T | 1 |
| L-WERT-03 | 10 min Herumstehen und jeder Zonenwechsel lassen ihn unverändert | T | 1 |
| L-WERT-04 | Leben und Pegel ändern sich unabhängig. In 5 min ohne Bier kommt kein Leben zurück | T | 1 |
| L-WERT-05 | Nur Bier, vier Essensreste, sechs Fundgerichte und der Shake heilen, mit den Werten aus Kapitel 8. Was es im Spiel noch nicht zu finden gibt, bekommt Fistus im Test direkt in die Hand. In jeder Zone liegen mehrere Fundgerichte, alle Stellen sind zu erreichen und zu greifen, das nächste liegt woanders | T | 1 |
| L-WERT-06 | Von 95 % auf 0 dauert es 200 s (±5), im Kampf 133 s (±5). Pinkeln bei vollem Drang kostet 8 | T | 1 |
| L-WERT-07 | Stufe 1 sofort bei 0 %, Stufe 2 nach 20 s, Niederlage nach höchstens weiteren 50 s. Schluck oder Droge beendet ihn, Essen nicht. Alles Konsumierbare leuchtet | T, S | 1 |
| L-KAMPF-01 | Die Faust geht von Beginn an. Vor dem ersten Bier macht sie 4,0 Schaden, im Entzug in Stufe 1 nur 3,1, bei 100 % in Stufe 4 dagegen 16,8 | T | 1 |
| L-KAMPF-02 | Die Angriffe kommen in der Reihenfolge aus Kapitel 10 dazu | T | 1 |
| L-KAMPF-03 | Blut ist zu sehen, aber eckig und comichaft, Fistus wirkt mit jeder Stufe wilder | B, S | 4 |
| L-KAMPF-04 | Für jede Kombination aus Zone und Stufe ist genau das frei, was die Tabelle sagt. Fehlendes kommt nach | T | 1 |
| L-KAMPF-05 | Unter 0,35 s ist es der leichte, darüber der schwere Schlag. Die Sache in der Hand bestimmt den Angriff. Die Kopfnuss hat ihre eigene Taste, auch umbelegt, hält ihre 4 s Pause ein und macht 2 s lang verwundbar. Nach 60 s ohne Kopfnuss erinnert die Krawatte einmal | T | 1 |
| L-KAMPF-06 | Es gibt keine Blocktaste. Ausweichen bringt 2,2 m Abstand und schützt von 0,05 bis 0,35 s | T | 1 |
| L-KAMPF-07 | Bildstopp und Wackeln wie in der Tabelle, Gegner taumeln oder fliegen. Dauerndes Klicken hält keinen im Taumeln: Wer Schläge einsteckt, greift trotzdem spätestens nach 4 s an. Es fühlt sich wuchtig an | T, S | 1 |
| L-KAMPF-08 | Als letzter Treffer töten nur Messer und zersplitterte Flasche. K.-o.-Gegangene stehen nach 30–50 s auf, Tote bleiben | T | 1 |
| L-KAMPF-09 | Ein Schlag auf den Kopf, drei Stiche nach vorn, dann ist die Flasche weg. Fehlschläge zählen nicht. Aufrufe für die Bilder in Kapitel 2 | T, B | 1 |
| L-KAMPF-10 | Blutmenge wie in der Tabelle, Zähne fliegen, Bodenflecken verschwinden nach 45 s, Flecken auf Fistus bleiben. Kein Körperteil löst sich. Aufrufe für die Bilder in Kapitel 2 | T, B | 3 |
| L-KAMPF-11 | Beide Einlagen kommen vor, spätestens beim sechsten Toten, nie bei Figuren, die nur K. o. gehen. Zeugen fliehen erst danach | T, B | 3 |
| L-KAMPF-12 | Der Kurzfilm dauert 5 s und zeigt Anlauf, Tat und Standbild. Ein neuer Angriff kommt genau einmal, nur nach einer ruhigen Sekunde, nie im Kampf und frühestens 60 s nach dem letzten. Überspringen geht beim ersten Mal, danach 1 s Schutz. Der erste Treffer macht doppelten Schaden | T, B | 1 |
| L-KAMPF-13 | Nur mit voller Wut auslösbar. Alle vier Aktionen wirken, 12 s ohne Treffer, je Treffer 0,5 s mehr, nach 18 s ist Schluss, danach 1 s wehrlos. Nach Ende, Szene und Laden tun die Tasten wieder, was sie sollen, auch umbelegt | T, S | 1 |
| L-KAMPF-15 | Alle zehn Schlagwaffen treffen, halten so lange wie in der Tabelle, lassen sich werfen und wirken wie beschrieben. Je Zone fünf erreichbare Plätze | T, B | 12 |
| L-KAMPF-16 | Jeder markierte Angriff bricht im ganzen Fenster ab, bei 30, 60 und 144 Hz. Wuchtschlag 36 Schaden, auch mit blutiger Nase. Jeder Boss hat einen markierten Angriff, im Trip keiner. Kein Abbruch lässt jemanden eingefroren stehen. Mit Konter dauert der Kampf gegen Albrecht höchstens ein Fünftel kürzer | T, B | 12 |
| L-KAMPF-17 | Jede Zone hat mindestens zwei Orte, die nie verbraucht sind, im Ganzen 14 Arten. An jedem Ort führt ein Druck zu genau einem K. o. ohne Tod, Fistus ist nach höchstens 1,0 s frei, alles nach 1,5 s vorbei. Abbruch lässt weder Sperre noch Zeitlupe zurück. Spuren überleben Speichern und Laden (`test_abgang.gd`) | T, B | 12 |
| L-KAMPF-14 | Mit einer Flasche in der linken Hand sticht die rechte zu, die Flasche bleibt unverändert | T | 1 |
| L-MESSER-01 | Vor der Szene passiert bei der Taste nichts. Danach ist das Messer immer da, auch nach Niederlage und Laden | T | 8 |
| L-MESSER-02 | Die Szene wirkt romantisch, bis das Messer den Witz auslöst | S | 8 |
| L-MESSER-03 | Bilder zu jeder Zeile des Ablaufplans stimmen mit Kapitel 16 überein. Refrain und Schnitt auf das Messer liegen höchstens 0,05 s auseinander | T, B | 8 |
| L-MESSER-04 | Das Vorbild ist sofort zu erkennen, Musik und Bilder sind eigene. Für den Refrain stehen beide Melodie-Suchen und der Hörvergleich aus Kapitel 20 mit Datum und Ergebnis „bestanden" in `quellen/melodien.txt` | T, S | 8 |
| L-MESSER-05 | Sie kommt mitten in der großen Prügelei, danach sticht die Taste sofort | T | 8 |
| L-MESSER-06 | Vier Fehlgriffe in fester Reihenfolge, je Tastendruck einer oder nach 2,5 s von selbst. Gesamtdauer 23–32 s | T | 8 |
| L-MESSER-07 | Bis zum Ende kommen die Sätze aus A.7 mit den Chancen aus Kapitel 17, zärtlich und nie spöttisch. Anspielungen auf Blut höchstens alle 120 s | T, S | 8 |
| L-MESSER-08 | Kein Liedtext im Bild, kein Gesang und keine Stimme im Refrain. Fistus und Messer sind zwei- bis viermal so fein wie im Spiel, mit sichtbaren Facetten, denselben Farben und seinem Zustand aus dem Spiel, ohne Textur und ohne Glanz über den Werten des Spiels. Augen, Lider und Mund des Messers bewegen sich, sein Blick geht zu Fistus | T, B | 8 |
| L-MESSER-09 | Blondie spricht nur im Trip, in Rosa, mit den Sätzen aus Kapitel 22 | T | 10 |

### Substanzen, Wahnsinn, Blackout

| ID | Abgenommen, wenn | Weg | M |
|---|---|---|---|
| L-SUBST-01 | Alle sechs lassen sich konsumieren und ändern den Pegel | T | 1 |
| L-SUBST-02 | Vorteil, Nachteil und Dauer stimmen mit Kapitel 9 überein. Sechs Bilder derselben Stelle sind klar zu unterscheiden, jede Substanz ist zu hören | T, B, S | 4 |
| L-SUBST-03 | Der Blackout läuft in 8 s ab, danach Pegel 45 % und ein anderer Ort in derselben Zone | T | 4 |
| L-SUBST-04 | Über 100 % bleiben 12,5 s, ein großer Kasten zeigt Taste und Zeit. Der Finger in den Hals rettet, Absinken nicht. Er geht auch sonst jederzeit | T | 4 |
| L-SUBST-05 | Im Bosskampf und in der großen Prügelei erholen sich die Gegner um 20 % und warten, ohne in eine frühere Phase zu fallen | T | 4 |
| L-SUBST-06 | Alle vier Mischungen lösen einmal aus, zeigen ihren Namen und brauchen 60 s Pause. Wirkungen überlagern sich. Die Rülpsbombe macht aus Unbeteiligten keine Gegner | T, B | 4 |
| L-SUBST-07 | Unter 70 % kotzt er nie von selbst, darüber in 10.000 Würfen mit den Chancen aus Kapitel 9 | T | 4 |
| L-SUBST-08 | 3,5 s von außen, laut, Pegel −15, kein Schaden. Auf der Pfütze rutschen Gegner aus | T, B | 4 |
| L-SUBST-09 | An keinem Ort liegt etwas, das es in der Zone nicht gibt | T | 4 |
| L-WAHN-01 | Alle zwölf Erscheinungen aus Kapitel 13 lassen sich einzeln auslösen und wirken unheimlich bis albern | T, S | 4 |
| L-WAHN-02 | Mit jeder Stufe wechseln Kopf und Hemd. Abstände der Erscheinungen wie in der Tabelle, nie in Szenen oder bei der Türprüfung. Eingebildete machen nie Schaden | T | 4 |
| L-WAHN-03 | Ein Bild zeigt alle Umstehenden mit Fistus' Gesicht, nach dem Blinzeln ist alles normal | T, B | 4 |
| L-WAHN-04 | Jeder Gegenstand aus A.8 sagt ab Stufe 2 seinen Satz, wenn Fistus ihn benutzt, im Test mit Chance 100 % und ohne Pause | T | 4 |
| L-WAHN-05 | Die Schritte enden 0,4 s nach ihm, Köpfe drehen sich nur, wenn er wegschaut. Kein Flüstern ist zu verstehen | T, S | 4 |
| L-WAHN-06 | Der zweite Fistus winkt und verschwindet unter 4 m, der Gast ohne Gesicht unter 3 m. Beide erst ab Stufe 3 | T, B | 4 |
| L-WAHN-07 | In Stufe 4 liegen höchstens 18 s zwischen zwei Erscheinungen. Eingebildete Gegner zerplatzen beim ersten Treffer | T | 4 |
| L-BLACK-01 | Bilder zeigen Fistus im umgekippten Dixi-Klo und zugedeckt im Lastenrad | T, B | 6 |
| L-BLACK-02 | Bilder zeigen ihn an der Discokugel und im Arm des Bärtigen | T, B | 7 |
| L-BLACK-03 | Bilder zeigen ihn im Plattenkoffer und im Porträt | T, B | 9 |
| L-BLACK-04 | Bilder zeigen ihn in der Basstrommel und im Vorhang | T, B | 10 |
| L-BLACK-05 | Nach jedem Aufwachen trägt er eines der fünf Fundstücke, das er vorher nicht trug | T | 4 |
| L-BLACK-06 | Jede Tafel stammt aus A.5. Alle Orte gehen auch, wenn Bio-Bernd oder Gäste liegen oder einer der beiden Orte brennt | T | 4 |

### Darstellung, Menüs, Musik

| ID | Abgenommen, wenn | Weg | M |
|---|---|---|---|
| L-DARST-01 | Gespielt wird in Ich-Sicht. Bilder aus Spiegel, Szene, Menü und Schlussparty zeigen den ganzen Fistus | B, S | 12 |
| L-DARST-02 | Der Test aus Kapitel 17 besteht für jede Zeile in jeder Pegelstufe. Bei 90 % bleibt der Witz verständlich | T, S | 4 |
| L-DARST-03 | Zu jedem Satz der Liste in `sprecher.gd` gibt es eine Aufnahme in der Stimme der Figur. Alle Dateien der Tabellen „Stimmen" und „Geräusche" in Kapitel 20 sind mindestens in der genannten Zahl da. Der Grundton von `brabbeln` liegt im Mittel höchstens 15 % neben der Tabelle. Eine gleichnamige Datei im Ordner `stimme` wird stattdessen gespielt | T, S | 5 |
| L-DARST-04 | Der Selbstlauf steuert nur über erzeugte Tasten- und Mausereignisse und kommt durch. Jede Aktion aus Kapitel 7 hat eine Taste | T | 1 |
| L-DARST-05 | `--bogen=anzeigen` zeigt alle 16 Zustände aus Kapitel 19, darin jede Anzeige an ihrem Platz. Ein Test stellt jeden Zustand in 1920 × 1080, 1920 × 1440 und 2560 × 1080 her: Außer beim Zielpunkt überdecken sich keine gleichzeitig sichtbaren Rechtecke, kein Text ragt heraus, in Szenen steht nur, was Kapitel 19 dort erlaubt | T, B | 12 |
| L-DARST-06 | Jede genannte Aktion hat eine Taste und wirkt. Springen gibt es nicht | T | 11 |
| L-DARST-07 | M zeigt und versteckt den Bierdeckel, Gehen geht weiter, ein Kampf steckt ihn weg. Räume, Türen und Treppen kommen aus dem Grundriss der Zone, unbekannte Räume fehlen, Standort und Ziel stimmen auf 0,5 m | T, B | 6 |
| L-DARST-08 | Je Substanz mindestens vier Momente als Bild: Die Sache liegt ganz im Bild, wird sichtbar weniger, Bier und Schnaps sind auf jedem sofort zu unterscheiden. Eine Bewegung dauert höchstens 1 s länger als die Wirkzeit in den Werten von 0.2.2 | T, B | 4 |
| L-MENU-01 | Text wörtlich, beim ersten Start mit Bestätigung, danach 3 s | T, B | 12 |
| L-MENU-02 | Das Bild des Hauptmenüs entspricht der Beschreibung. In einem Film von 60 s regt sich Fistus zwei- bis viermal | B, S | 12 |
| L-MENU-03 | „Weitersaufen" gibt es nur mit Spielstand, nach dem Ende heißt es „Weiterfeiern". „Neu anfangen" fragt nach, wenn einer da ist. „Lizenzen" zeigt alle Quellen | T | 12 |
| L-MENU-04 | Alle vier Punkte wirken, das Spiel steht währenddessen | T | 12 |
| L-MENU-05 | Jeder Punkt aus der Tabelle in Kapitel 19 wirkt sofort und gilt nach einem Neustart weiter | T | 1 |
| L-MENU-06 | Nach der dritten Niederlage am selben Boss oder in der Prügelei steht der Kasten mit Zettel da, die Krawatte lästert. Nach dem Sieg zählt es neu | T | 10 |
| L-MENU-07 | Zu jeder Zeile der Tabelle „Risiko" in Kapitel 19 besteht ein Test | T | 1 |
| L-MENU-09 | Der Punkt fehlt vor dem ersten Ende. Danach startet jede der vier Zonen, ein Spielstand geht nur nach Rückfrage verloren. Mit einem Stand aus dem freien Spiel springt er ohne Rückfrage an den Ort | T, B | 12 |
| L-MENU-08 | Das Glas füllt sich mit dem Ladefortschritt, dazu ein Spruch aus Kapitel 22 | T, B | 12 |
| L-MUSIK-01 | Je 10 s der Summe, aufgenommen mit `AudioEffectRecord`, zu hören sind nur Musik und Kombi: Vor dem Eingang bei (6, −10), 17 m vom Kombi, liegt über 400 Hz mindestens 20 dB weniger als mitten auf der Tanzfläche, beide Male ab Takt 49. Das Scheppern des Kombis ist ab 5 m nicht mehr zu hören. Der Techno läuft mit 132, im Kampf mit 144, in der großen Prügelei und gegen Albrecht mit 150. In Takt 17, 33 und 49 kommt je genau ein Geräusch dazu. Durchsagen alle 60–90 s | T, S | 5 |
| L-MUSIK-02 | In Zone 3 laufen Jazz und gedämpfter Techno, in Zone 4 „Udo über Udo" mit Applaus nach jeder Wiederholung. Längen, Noten und Akkorde aller Stücke stimmen mit Kapitel 20 überein, `quellen/musik.py --pruefen` meldet keinen Fehler | T, S | 5 |
| L-MUSIK-03 | Nur Schlussparty, Schlussgag, Endabrechnung und Abspann spielen den Can-Can. Kein anderes Stück hat in seinem Motiv fünf aufeinanderfolgende Noten mit denselben Tonschritten wie er. Er wirkt wie eine Erlösung | T, S | 11 |

### Grafik, Technik, Humor

| ID | Abgenommen, wenn | Weg | M |
|---|---|---|---|
| L-GRAFIK-01 | Kein Figurenmaterial benutzt eine Textur, Dreiecke bleiben unter den Grenzen aus Kapitel 21. Neben Bild 2 wirken Flächen, Umrisse und Gesichter wie aus derselben Welt | T, B | 2 |
| L-GRAFIK-02 | Die Titelszene erreicht alle Messwerte aus Kapitel 21 und wirkt neben Bild 1 stimmig | B, S | 14 |
| L-GRAFIK-03 | Ein Bogen der vier Stufen zeigt alle Merkmale der Tabelle in Kapitel 21. Stufe 4 entspricht Bild 1. Von Hand freigegeben | B, S | 2 |
| L-GRAFIK-04 | Bilder aus dem Club zeigen alle genannten Dinge und erreichen die Messwerte der Ich-Sicht | B | 7 |
| L-GRAFIK-05 | Nahaufnahmen der Tische zeigen alle neun Dinge | B | 7 |
| L-GRAFIK-06 | Bilder zeigen jede der genannten Figuren in ihrer Lage | B, S | 7 |
| L-GRAFIK-07 | Albrecht ist 2,30 m groß, glatzköpfig, muskelbepackt und wirkt neben den Bildern wie dieselbe Figur | B, S | 7 |
| L-GRAFIK-08 | Das Logo stimmt neben Bild 1 in Form, Farbe, Rissen, Rand und Neigung überein | B, S | 12 |
| L-GRAFIK-09 | Kein Text und keine Szene erklärt Hemd oder Krawatte | S | 13 |
| L-GRAFIK-10 | Ein Kontaktbogen aller Figuren mit Namen zeigt jedes Merkmal der Tabelle | B, S | 10 |
| L-TECH-01 | Nach der Anleitung in ENTWICKLUNG.md läuft das Projekt auf einem Windows-PC im Editor | S | 13 |
| L-TECH-02 | Das Spiel startet mit und ohne Steam. Der Upload aus Kapitel 5 läuft durch, im Repository liegen weder Zugangsdaten noch `config.vdf` oder `steam_appid.txt`. Der Ordner für `user://` und die Dateinamen stimmen mit den beiden Pfaden der Steam-Cloud überein. Beide Proben der Cloud aus Kapitel 5 gelingen | T, S | 14 |
| L-TECH-03 | Die Messanzeige zeigt auf dem Test-PC in 1080p, Stufe Mittel, an der vollsten Stelle jeder Zone im Schnitt mindestens 60 Bilder, bei stärkerer Karte entsprechend mehr (Kapitel 3). Alle Obergrenzen aus Kapitel 3 sind eingehalten | B, S | 13 |
| L-TECH-04 | Stufe Niedrig läuft auf dem Test-PC mindestens ein Drittel schneller als Mittel, alles bleibt erkennbar | S | 12 |
| L-TECH-05 | Jede Datei in `modelle/`, `musik/`, `ton/`, `bilder/` und `schrift/` steht entweder in `quellen/erzeugt.txt` oder in ASSETS.md, keine in beiden. `.import`, `.uid` und Lizenztexte zählen nicht. `texte/lizenzen.txt` ist auf dem Stand von ASSETS.md | T | 13 |
| L-TECH-06 | Zur neuen Versionsnummer gibt es ein Release mit ZIP und Altershinweis, der Link in ENTWICKLUNG.md lädt es. Der Test prüft, dass die Versionsnummern übereinstimmen und der Begleittext mit dem Altershinweis beginnt | T | 1 |
| L-TECH-07 | `python3 quellen/shop.py pruefen` endet mit Code 0: Alle Shop-Bilder, acht Screenshots und der Film liegen in den Maßen aus Kapitel 5 vor. Auf keinem Shop-Bild ist etwas zu sehen, das nach der Tabelle dort verschwindet. Die Screenshots zeigen die acht Motive, Nr. 1 bis 5 ohne Gewalt, Blut und Drogen. Der Film dauert 60 s (±1) und zeigt alle Szenen der Tabelle, nichts vom Ende und keinen Can-Can. Von Hand freigegeben | B, S | 14 |
| L-HUMOR-01 | Auswahl der Sprüche und Chancen hängen nie vom Geschlecht ab, jede Beleidigung gilt dem Angesprochenen | T, S | 6 |
| L-HUMOR-02 | Keine Anmache hat Erfolg, auf jede folgt eine Abfuhr aus A.2 | T | 3 |
| L-HUMOR-03 | Eine Durchsicht aller Texte findet keinen Witz über Herkunft, Religion, Hautfarbe oder andere Gruppen | S | 13 |
| L-HUMOR-04 | Anhang A steht wörtlich in der Textdatei, neue Sprüche treffen denselben Ton | T, S | 13 |
| L-HUMOR-05 | Nach 40 % (±8) der gesehenen Taten streitet Fistus sie passend ab | T | 3 |
| L-HUMOR-06 | Nach 35 % (±8) der Biere meckert er über die Sorte und trinkt trotzdem aus | T | 3 |
| L-HUMOR-07 | Alle Namen der Tabelle stehen genau so in Texten, Schildern und Boss-Leisten | T | 10 |
| L-HUMOR-08 | Jede der neun Taten löst ab ihrer Schwelle Plakat oder Schild, Sätze und Folge in der richtigen Zone aus, nie mehr als drei je Zonenwechsel. 100 Zufallsstarts: kein Rächer zusammen mit Boss, Zwischenkampf, Prügelei oder Szene, kein Tod durch einen Rächer. Alte Stände laden | T | 10 |

## 25. Umfang der Meilensteine

Welche Anforderungen wann abgenommen werden, steht in Kapitel 24 und in [PLAN.md](PLAN.md). Hier steht, was dafür gebaut wird.

- Jeder Meilenstein endet mit Version 0.N.0, dem Windows-Release und einer Testliste mit höchstens zehn Punkten im Begleittext (`.github/testversion.md`). Bei einer Pause ist der Stand lauffähig und gepusht, und PLAN.md nennt den Rest.
- **Fertig** ist er, wenn alle T- und B-Kriterien erfüllt sind, alle Tests bestehen, drei Selbstläufe (je Weg durch die Tür einer) „DURCHLAUF OK" melden und jede S-Anforderung in der Testliste steht. Ein Selbstlauf geht von der Eröffnung bis zur Statistik und zurück ins Hauptmenü. Zusammen enthalten die drei beide Fassungen der großen Prügelei und die Messer-Szene. **Abgenommen** ist er nach dem Testspiel.
- Rückmeldungen aus dem Testspiel kommen in PLAN.md unter „Offene Punkte" und werden als Erstes im nächsten Meilenstein erledigt. Stört ein Fehler das Testen, gibt es vorher eine Korrekturversion 0.N.1.
- Nach Meilenstein 2 braucht die Grafik eine Freigabe. Solange sie fehlt, sind 3 bis 5 möglich, 6 nicht.
- Wichtig für jeden Meilenstein sind Kapitel 1–3, 6, 7, die eigenen Zeilen aus 24 und die hier genannten:

| Nr. | Kapitel |
|---|---|
| 1 | 8–23 |
| 2 | 10, 21, 23 |
| 3 | 8–12, 14, 17 („Wann wer redet"), 18, 20–23 |
| 4 | 8–11, 13, 16, 17, 20–23 |
| 5 | 4, 20, 23 |
| 6 | 9, 11, 12, 14 (Zone 1), 15–17, 21–23 |
| 7 | 9, 11–13, 14 (Zone 2), 16, 21–23 |
| 8 | 10, 12, 14 (Zone 2), 15, 16, 20–23 |
| 9 | 9, 11–13, 14 (Zone 3), 16, 21–23 |
| 10 | 9–11, 14 (Zone 4), 15, 16, 21–23 |
| 11 | 16, 18, 20–23 |
| 12 | 19, 21–23 |
| 13 | alles |
| 14 | 2, 5, 19, 21, 22 |

- **Dazu gehören immer** die selbst gebauten Bewegungen aus Kapitel 23, bei denen in Spalte M diese Nummer steht, und die Töne aus Kapitel 20, die seine eigenen Regeln und Abnahmen brauchen. In Meilenstein 1 ist das `fistus_ruelpsen`. Alle Musikstücke, Geräusche und Stimmen liegen schon in `musik/` und `ton/`. Sie sind nur gemessen und noch nicht nach Gehör abgestimmt, das macht Meilenstein 5.

### 1: Durchlauf mit Platzhaltern

Vom Müllcontainer bis zur Statistik spielbar, zusammen 20–40 Minuten. Es zählt das Spielgefühl: klauen, saufen, prügeln. Gebaut wird in der Reihenfolge aus [PLAN.md](PLAN.md), „Nächster Schritt", danach läuft das Spiel jeweils weiter.

| Teil | In Meilenstein 1 |
|---|---|
| Grundlagen | Aufbau nach Kapitel 2, Wertedateien, Textdatei gleich mit allen Texten, Audiobusse, Sprechblasen, Spielstand, Tastenbelegung und Einstellungen vollständig, Selbstlauf mit `--weg=hemd`, `--weg=aufhetzen`, `--weg=kampf`: Er spielt über erzeugte Tasten- und Mausereignisse, Schaden an Fistus zählt für ihn nur ×0,3, und nach 120 s Spielzeit ohne neues Ziel bricht er mit Fehler ab. Im Testlauf läuft er nur bis in den Club, die drei ganzen Durchläufe sind eigene Aufrufe, denn der Ablauf auf GitHub endet nach 30 Minuten. Den Test für ASSETS.md und `quellen/erzeugt.txt` (L-TECH-05) gibt es schon (`tests/test_dateien.gd`), jedes Skript trägt seine Dateien selbst ein. Dazu `werte/`, `texte/` und die Lizenzliste im Ablauf der Testversion |
| Fistus | Bewegung, Körperwerte, Entzug, Freischaltungen, alle Angriffe und Amoklauf vollständig. Stufen ändern Zahlen, noch nicht das Aussehen. Macht er sich in die Hose, sinken nur Harndrang und Pegel |
| Figuren und Räume | Platzhalter nach Kapitel 23 mit Bewegungen aus den drei Paketen, dazu selbst gebaut `faeuste_hoch`, `trinken`, `kopfnuss` und `raserei`. Zonen als Kästen in den Maßen aus Kapitel 14, alle genannten Orte sind benutzbar. Fehlende Gegenstände (Messer, Flasche in drei Zuständen, Joint, Tütchen, Essen, Shake, Bierkasten, Mikrofonständer, Schallplatte, Glühbirne) als einfache Körper über `quellen/requisiten.py`. Fehlt eine Bewegung, gilt die ähnlichste vorhandene. Alle Figuren mit Namen stehen an ihrem Platz, nur Schläfer, Till, Pärchen und Kopfstand-Gast kommen mit ihrer Zone. Tills Tisch steht schon da. Leben, K. o. und Beute gelten nach Kapitel 12, Bio-Bernd und Greta wehren sich noch nicht |
| Gäste | drei Arten, die Ängstlichen rennen alle weg und petzen noch nicht, Sichtkegel ohne Ablenkung, Reaktion auf Klauen und Schläge, einfacher Nachschub (Kapitel 12), laufen zwischen Punkten. Dichte Menge aus der Probeszene ohne Kollision und ohne Tausch gegen echte Figuren, Fistus läuft darin ×0,7. In der großen Prügelei rückt sie an den Rand |
| Hand und Nachschub | vollständig nach Kapitel 11, ohne Mülleimer, Zigaretten, Ausziehen und den Kasten „Aus Mitleid" |
| Substanzen | Pegel, Vorteile und Nachteile als Zahlen, Rülpser, Schwanken, graues Bild im Entzug. Pilze und Pillen geben nur Pegel und Wahnsinn. Der Pegel endet bei 100 %, kein Kotzen, kein Filmriss, keine Mischungen |
| Schandtaten | klauen, aus der Hand reißen, Reste, Bierpong, beleidigen, pinkeln (einfacher Strahl), alles aus „Zerstören" (Kapitel 11), was schon steht, noch ohne Ablenkung, K. o., töten. Punkte ohne Kombi |
| Zone 1 | alle drei Wege durch die Tür, Prüfung mit Wasserwaage und Fragen (Antworten unverlallt), Kampf gegen Jannik und Kai mit dem Trick |
| Zone 2 | zwei Security-Leute stehen da. Wer einen schlägt, hat beide und zwei weitere aus dem Eingang gegen sich, sonst kein Ärger-System. Spitzer verhält sich vollständig nach Kapitel 12. Große Prügelei in beiden Varianten, mit den 20 prügelnden Gästen aus Kapitel 14 als `gast`, die Ränder der dichten Menge prügeln noch nicht. Vorher wirft Albrecht Fistus nur ohne Schaden zurück, danach Kampf mit drei Phasen und Shake, ohne Blenden |
| Zone 3 | Roadies, Holger mit beiden Fluchten, Tills Tisch |
| Zone 4 | Udo mit drei Phasen, Pult und Lautsprecherturm. Trip nur mit Farbwechsel und drei Udos |
| Szenen | Eröffnung kurz, seit 0.2.0 mit zwei Bildern auf der Bühne (`Filmbild`): „EY UDO! Mach mal Whitegirl Music an!", Udos Durchsage aus A.13, dann Scheppern im Dunkeln. Niederlagen als Bild mit Ausrede: Container, Klo oder Kiste. Erstes Erwischtwerden: Bild vom Container mit „Recycling." und „Restmüll, du Idiot!", danach steht Fistus am Container. Beginn der großen Prügelei: 1 s Stille, dann der Satz des Einmarschs als Sprechblase, ohne Kamerafahrt. Messer-Szene einfach: Gesicht, vier Fehlgriffe per Taste, Messer, Texte. Ende: Fistus legt auf, 30 s Tanzfläche mit der Außenkamera und den Abschaltungen der Schlussparty, nur gehen und tanzen, dann Rang, Punkte und Statistik als Kassenbon mit Stempel |
| Krawatte | rote Textblasen, Sätze aus A.6 und Hinweise zu allem, was es schon gibt |
| Ton | Kenney-Geräusche und alle Musikstücke. Sie liegen schon in `musik/`, hier werden sie nur an ihren Stellen abgespielt, noch ohne Dämpfung je Raum |
| Menü | Liste mit allen Punkten, Pausenmenü. Seit 0.2.0 sitzt Fistus dahinter auf dem Sofa vor dem tanzenden Club (`Titelraum`), der Ladebildschirm füllt ein Bierglas, die Anzeigen sind Porträt, Leber und Bierglas |

Aus späteren Meilensteinen vorgezogen: 24 verschiedene Gäste, die Modelle von Spitzer, Greta, Kai, Udo, Holger, Winge und Maurice, Imbisswagen, Clubhaus und Leuchtschild. Mit 0.2.0 kamen dazu: eigene Modelle für Jannik, Security und Roadies, Albrecht und Fistus neu, sechs Leute in der dichten Menge (`menge1` bis `menge6`), alle Räume voll eingerichtet. Bio-Bernd, Vivi und Leopold tragen noch Gastmodelle. Mit Version 0.1.3 kamen die Meilensteine 3, 4 und 5 dazu, die Tabelle oben beschreibt den Stand davor.

Nicht dabei: Fotos und Titel, bis 0.1.2 auch Schnorren, Lied, Ausziehen, Feuer, Erscheinungen und Lallen.

### 2: Grafik der Figuren

- Fistus endgültig mit vier Köpfen, Händen, Hemd und Flecken-Shader, der Gast im Hawaiihemd, Albrecht, Gäste und dichte Menge in den Grenzen aus Kapitel 21. Dazu das Programmsymbol.
- Belege: Bogen der vier Stufen (`--bogen=fistus`) neben Bild 2 (Stufe 1) und Bild 1 (Stufe 4), dazu eine Ich-Sicht aus dem Club.
- Die Freigabe der Grafik läuft über das Testspiel, einen eigenen Menüpunkt gibt es dafür nicht (Entscheidung vom 24.12.2026).
- **Nicht dabei:** die Titelszene nach Bild 1 mit ihren Messwerten, sie kommt in Meilenstein 14. Eigene Netze für die Köpfe von `gast` und `chef` entfallen.

### 3: Klauen, Gäste, Schandtaten, Punkte

Sehen und Ablenken, Petzen, Zeugen, Nachschub an Gästen, Ärger-System mit Rauswurf, Schnorren, Anmachen, Lied, Lach-Zeichen (`bilder/lachen.png` liegt schon da), passende Beleidigungen, Pinkeln vollständig, nasse Hose mit Fleck, Zerstören, Feuer, Zigaretten, Mülleimer, Ausziehen (Unterhosen noch einfarbig), Blut, Zähne und Flecken, Rasensprenger und Luftballon, Kombi und Einblendungen, tauschende dichte Menge.

**Modelle:** aus `requisiten` die Flaschen in allen Zuständen, `zigarette`, `kippe`, `feuerloescher`, `schlagstock`, `zahn`, `scherbe` und das räudige Essen, aus `kleidung` der Regenschirm, aus `moebel` `muelleimer`, aus `aussen` `standaschenbecher`. Security ist noch `chef`.

**Bleibt für später:** Bio-Bernd und Greta kämpfen erst in den Meilensteinen 6 und 7, die Bewegungen `liegen_bauch`, `liegen_verdreht` und `zapfen` kommen mit ihren Zonen. Die Menge tauscht mit `menge1` bis `menge6`.

### 4: Rausch und Wahnsinn

Bild- und Toneffekte aller Substanzen, Pillen, Mischungen, Kotzen, Überschäumen, Blackout mit allen acht Orten (noch mit Platzhaltern) und Fundstücken, Modell und Verhalten der Krawatte, alle Hinweise, zwölf Erscheinungen, Lallen, Köpfe und Hemd wechseln mit der Stufe.

**Modelle:** `krawatte`, `kopf_glatt`, `konfetti`, `augenpaar`, übrige Drogen aus `requisiten`, aus `kleidung` die fünf Fundstücke (Pylon, Brautschleier, Taucherbrille, Klobrille, Schwimmflügel).

**Bleibt für später:** Wer Fistus ansieht, dreht den Kopf. Eigene Augenbewegungen brauchen die Verformungen der endgültigen Köpfe (Meilenstein 6 und 7). Der Kasten „Aus Mitleid" gehört zu Meilenstein 10, die Haltungen an den Aufwach-Orten kommen mit ihren Zonen.

### 5: Musik, Stimmen, Geräusche

Alle Stücke, Stimmen und Geräusche aus Kapitel 20 an ihren Stellen, angehört und in `quellen/musik.py` und `geraeusche.py` nachgebessert, Audiobusse, Dämpfung je Raum, Tempo im Kampf, Durchsagen, dazu die Prüfung der eigenen Melodien (Kapitel 20) mit Eintrag in `quellen/melodien.txt`. Dieser Meilenstein braucht keine Grafik und keine neuen Modelle.

**Bleibt für später:** Laute und Geräusche, deren Stelle es noch nicht gibt: Lauch (6), Megafon mit Ohrensausen und Ohrfeige (7), blendende Glatze (8), Riesenkopf und Pyrotechnik (10), Zugabe, müder Jubel und Fotos (11).

### 6: Zone 1 fertig

`zone1`, `aussen`, Gästebaukasten mit 24 Gästen (`gast_01` bis `gast_24`), `kante`, `strich`, `malte`, `banane`, der Rest von `kleidung` außer Partyhütchen und Verband. Dazu `lauch`, `bierkasten`, `stehtisch` und die Getränke und Deko des Vorplatzes aus `requisiten` und `moebel`. Schilder und Deko nach Kapitel 22, Licht und nasser Asphalt, Niederlagen-Szene, zwei Aufwach-Orte. Regeln der Zone vollständig.

### 7: Zone 2, Teil 1

`zone2`, `moebel` außer Backstage, `buehne` außer den Teilen aus Meilenstein 10 (man sieht sie von der Tanzfläche aus, L-CLUB-04), der Rest von `requisiten` für den Club, `runa`, `ralle`, `konstantin`, `vivi`, `baertiger`, `security`, `ingo`, `broesel` endgültig, sechs Figuren der dichten Menge. Alle zehn Bereiche, Wunschliste, Spiegel, Durchsagen, Aufwach-Orte, Eröffnungsszene.

### 8: Zone 2, Teil 2

Große Prügelei mit Huckepack-Duo und Security-Wellen, Messer-Szene, Albrecht mit allen Angriffen, Niederlagen-Szene im Club.

**Modelle:** `menge_pruegel_1` bis `_3` (die Menge hat kein Skelett, sie wechselt nur die Netze), Albrechts zerrissenes Tanktop mit Tattoo, `messer` endgültig, die vier Fehlgriffe `pfandbon`, `taschentuch`, `kondom` und `frikadelle`.

### 9: Zone 3 fertig

`zone3`, Gruppe Backstage aus `moebel`, `roadie_1` bis `roadie_3`, `holger`, `bjoern`, `paar_1`, `paar_2`, `portraet_kaputt`, `discokugel_kaputt`, aus `requisiten` `kabeltrommel`, `mikrofonstaender` und die Deko der Räume, Schminkspiegel, Niederlagen-Szene, zwei Aufwach-Orte.

### 10: Zone 4 fertig

`zone4`, `turm_kaputt`, `basstrommel_offen`, `vorhang_rolle`, `pappaufsteller_kaputt`, `schallplatte`, `beutel` und `handtuch` aus `requisiten`, Udo mit allen Angriffen, Bühnentechnik mit ihren Wirkungen, Trip mit Riesenkopf, Krawatte und Blondie, harter Schnitt, Niederlagen-Szene, zwei Aufwach-Orte, Kasten „Aus Mitleid", Kontaktbogen aller Figuren. Die Platzhalter `gast` und `chef` gibt es danach nicht mehr: Albrecht heißt `albrecht`, der Mann im Hawaiihemd `hawaiigast`.

### 11: Das Ende

Schild, Lied, Schlussparty mit Polonaise und Karaoke, Schlussgag, Fotos, Titel, Statistik, Abspann, Überspringen aller Szenen. **Modelle:** `ketchup`, `senf`, aus `kleidung` Partyhütchen und Verband.

### 12: Menüs, Anzeigen, Logo

Hauptmenü auf dem Sofa, Warnhinweis, Titelbild, Zonenauswahl, zehn Schlagwaffen (`waffen.gd`), Großgeräte, Kleinvieh und Kater (`revier.gd`), Anzeigen mit Porträt, Leber und Bierglas, Ladebildschirm, Logo und Zonentitel, Stufe Niedrig. Neue Modelle braucht es nicht, die Fliege gibt es seit Meilenstein 7.

### 13: Feinschliff

Werte nach den Testspielen, Spielzeit, Bildrate, Durchsicht aller Texte und Quellen, alle offenen Punkte. Danach bestehen sämtliche Kriterien aus Kapitel 24 außer den beiden zu Steam.

### 14: Steam-Fassung

Gebaut wird in dieser Reihenfolge, Vorgaben in Kapitel 5 und 22 („Shopseite"):

1. Version 1.0.0 ohne Messanzeige und ohne die Ordner `werte` und `texte` neben der EXE. Ab 1.0 legt der Ablauf auf GitHub das Release nur als Entwurf an, öffentlich sieht es niemand.
2. Die Titelszene `szenen/titel.tscn` nach Bild 1, Lage, Licht, Discokugel und Laser nach Kapitel 21. Sie besteht die Messwerte (`quellen/vergleich.py`, L-GRAFIK-02) und wirkt neben Bild 1 stimmig.
3. `quellen/shop.py`, `tests/steam.cfg` und die Shop-Fassung der Titelszene, daraus alle Bilder und Icons.
4. Acht Screenshots, die Eingaben für den Film und der Film selbst, 60 s.
5. `quellen/steam/app_build.vdf` und eine Probe des Uploads, danach die Probe der Steam-Cloud.
6. Texte der Shopseite an den Stand des Spiels anpassen, Systemanforderungen mit den Messwerten aus Meilenstein 13 vergleichen.

Von Hand auf der Steamworks-Seite: Konto, Gebühr, App-ID, Startoption, Pfade der Cloud, Fragebogen, Eintragen von Bildern und Texten, Freigabe. Ohne Konto geht alles außer den Proben in Schritt 5.
