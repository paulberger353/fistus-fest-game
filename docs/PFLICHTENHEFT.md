# Pflichtenheft „Fistus Fest"

Hier steht, wie das Spiel umgesetzt wird. Was es können soll, steht im [Lastenheft](LASTENHEFT.md), die Einrichtung in [ENTWICKLUNG.md](ENTWICKLUNG.md), die Reihenfolge in [PLAN.md](PLAN.md). Stand der Angaben: 22.12.2026. **[Unbelegt]** markiert Aussagen ohne belastbare Quelle.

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
[physics]
3d/physics_engine="Jolt Physics"

[rendering]
renderer/rendering_method="forward_plus"
rendering_device/driver.windows="vulkan"
```

Vulkan statt Direct3D 12, weil sich unter Linux nur Vulkan testen und vorbereiten lässt. Schlägt Vulkan fehl, wechselt Godot von selbst auf Direct3D 12. Das hat auf einer Windows-VM funktioniert. Ein Vergleich beider Treiber auf dem Test-PC steht noch aus (Start mit `--rendering-driver d3d12`).

Export-Vorlage „Windows" in `export_presets.cfg`: `x86_64`, `embed_pck=true` (eine einzige EXE), `shader_baker/enabled=true`, `modify_resources=true`, `include_filter="werte/*.cfg, texte/*.txt"` (sobald es die Ordner gibt), Ausschluss `quellen/*, tests/*`. In `docs/` und `build/` hält eine leere `.gdignore` Bilder aus der EXE heraus. Shader-Baker heißt: Shader werden schon beim Export übersetzt, das verkürzt den ersten Start.

### Festlegungen aus der Erprobung

- **Figuren und Gegenstände** entstehen per Blender-Skript als GLB mit Vertexfarben (Farbe steckt im Modell, keine Texturen). Fünf Figuren mit Skelett und Animationen brauchen zusammen etwa 4 Sekunden Rechenzeit. Eine neue Figur ist ein Satz Parameter, eine neue Animation 3 bis 6 Posen.
- **Knochennamen** folgen Godots Humanoid-Profil (`Hips`, `Spine`, `LeftUpperArm` …). Damit ließen sich Clips der Universal Animation Library auf eine eigene Figur übertragen; Tanz, Schlag, Treffer und Sitzen sehen richtig aus.
- **Menschenmenge** als MultiMesh, das Hüpfen und die Hemdfarbe macht ein Shader. Echte Skelette bekommen nur Figuren, mit denen Fistus zu tun hat.
- **First Person** nutzt die normale Fistus-Figur. In der Probeszene werden Kopf und Hals auf nahezu null skaliert. Im Spiel ist der Kopf ein eigenes Netz auf Ebene 2, die Ich-Kamera blendet nur diese Ebene aus (`cull_mask`). So sehen Spiegel, Szenen und Fotos immer den ganzen Fistus.
- **Massenschlägerei** (L-CLUB-06): Nur etwa 25 Figuren nahe an Fistus prügeln mit echtem Skelett, der Rest läuft als MultiMesh mit vorberechneten Prügel-Bewegungen. Noch nicht erprobt.
- **Spiegel** (L-DARST-01, L-CLUB-11): Godot hat keinen fertigen Spiegel. Eine zweite Kamera rendert nur den kleinen Raum davor in eine Textur, und nur solange der Spiegel sichtbar ist. Noch nicht erprobt.
- **Laser** sind leuchtende Geometrie, keine Lichter. Bewegte Lichter ziehen im volumetrischen Nebel Schlieren.
- **Sichteffekte** zuerst als Bildschirm-Shader, `CompositorEffect` ist noch als experimentell markiert.
- **Zeitlupe:** `Engine.time_scale` ändert den Ton nicht, dafür `AudioServer.playback_speed_scale` mitführen.
- **Geräusche** wie Schläge lassen sich mit wenigen Zeilen Python als WAV erzeugen.

### Noch nicht geprüft

- Bildrate, Treibervergleich und Ton auf einem PC mit Grafikkarte: ab Meilenstein 1 bei jeder Testversion
- GodotSteam mit Godot 4.8, Spiegel, Massenschlägerei

### Was nicht klappte, und die Lösung

| Problem | Lösung |
|---|---|
| Test-Frameworks GUT und gdUnit4 haben noch keine Version für 4.8 | Eigener kleiner Testlauf `tests/start.gd`, siehe Kapitel 2 |
| `--headless` erzeugt keine Bilder und kein Shader-Baking | Mit `xvfb-run` starten, das liefert einen unsichtbaren Bildschirm; `mesa-vulkan-drivers` rechnet die Grafik auf dem Prozessor |
| Wine 9 aus Ubuntu stürzt beim Start der EXE ab | Wine 11 von WineHQ, darin liefen Start, Bedienung und Beenden |
| Wine bricht mit „free(): invalid pointer" ab | Mit leerer Umgebung starten: `env -i HOME=… PATH=… DISPLAY=…` |
| Wine-Aufrufe hängen, obwohl das Programm fertig ist | Ausgabe in eine Datei statt in eine Pipe leiten, danach `wineserver -k` |
| Releases lassen sich aus der Linux-Umgebung nicht direkt anlegen (403) | Neue Versionsnummer auf `main` pushen, GitHub baut die Windows-Version und legt das Release selbst an, siehe [ENTWICKLUNG.md](ENTWICKLUNG.md) |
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
szenen/       Zonen, Menü, Zwischenszenen (.tscn); bisher nur probe.tscn
skripte/      Spiellogik (.gd), je Thema ein Unterordner
  kern/       Ablauf, Werte, Texte, Speichern, Einstellungen, Ereignisse
  fistus/     Bewegung, Körperwerte, Hand, Angriffe, Substanzen, Lallen
  figuren/    figur.gd lädt Figur, Skelett und Animationen; Gäste, Security, besondere Figuren
  bosse/      Türsteher, Huckepack, Brösel, Ingo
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
ton/  musik/  Geräusche und Lieder, Stimmen in ton/stimme/
schrift/      Schriften mit OFL.txt
quellen/      Skripte für Modelle, Ton, Musik, Animationen und Lizenztext, Startdatei für PCs ohne Grafikkarte
tests/        start.gd und test_*.gd
docs/         Dokumente, ASSETS.md listet fremde Dateien
build/        Exporte, nicht in Git
```

- **Probeszene:** `szenen/probe.tscn` ist die vorläufige Startszene. Sie zeigt Raum, Licht, Menge, Figuren, Schlag und Ton als Vorlage für die echten Zonen. Sobald das Spiel ein Menü hat, wird sie ersetzt.
- Regeln: Dateinamen klein, ohne Umlaute und Leerzeichen. Zahlen zum Einstellen stehen in `werte/`, Texte in `texte/`, nichts davon im Code.

### Aufbau des Programms

- **Immer geladen (Autoload):** `Werte`, `Texte`, `Einstellungen`, `Ereignisse`, `Ton` und `Spiel` (Spielstand, Zonenwechsel, Zufall).
- **Regeln getrennt von der Darstellung:** Pegel, Harndrang, Wahnsinn, Wut, Substanzen, Punkte, Freischaltungen, Lallen und Speichern sind reine Rechenklassen (`RefCounted`) ohne Szene. Sie laufen in `--headless`-Tests.
- **Ein Signal für jede Tat:** `Ereignisse.schandtat(art, ort, opfer)`. Punkte, Wahnsinn, Krawatte, Wunschliste, Security, Statistik und Fotos hören zu, keiner ruft den anderen direkt auf. Ebenso `konsum`, `treffer`, `liegt`, `stufe_erreicht`, `zone_betreten`.
- **Zufall:** Alles läuft über `Spiel.zufall` (ein `RandomNumberGenerator`). Tests setzen den Startwert fest.
- **Kollisionsebenen:** 1 Welt, 2 Fistus, 3 Figuren, 4 Gegenstände, 5 Auslöser. Liegende Figuren haben keine Kollision mit Fistus.
- **Wege:** Figuren laufen mit `NavigationAgent3D` auf einem beim Bauen der Zone berechneten Netz. Das große Gedränge weicht aus, statt Wege zu suchen.
- **Testspieler:** `-- --selbstlauf` spielt ohne Bedienung: Er läuft zum nächsten Ziel, trinkt, schlägt und weicht aus, mit vierfacher Zeit und verringertem Schaden. Er meldet „DURCHLAUF OK" oder die Stelle, an der es nicht weitergeht. Er prüft, ob das Spiel durchspielbar ist, nicht ob es Spaß macht.

### Arbeitsregeln

- In Git gehören auch `*.import`- und `*.uid`-Dateien. Ausgeschlossen sind `.godot/` und `build/`.
- GLB- und WAV-Dateien liegen fertig im Repository. Blender braucht nur, wer Modelle ändert.
- **Tests:** `tests/start.gd` führt in jeder `tests/test_*.gd` alle Methoden aus, die mit `test_` beginnen. Es beendet sich mit Code 1, sobald eine Prüfung fehlschlägt, ein Skript nicht lädt oder ein Test nichts prüft. Jede neue Spielregel bekommt einen Test.
- **Sichtprüfung:** Szenen nehmen `-- --foto=<pfad>` an, speichern ein Bild und beenden sich. Über den Obergrenzen aus Kapitel 3 endet der Aufruf mit Code 1. Mit `--write-movie` entsteht ein Film mit Ton, der unabhängig von der Rechenzeit flüssig läuft.
- Protokolle unter Windows: `%APPDATA%\Godot\app_userdata\<Projektname>\logs\godot.log`

## 3. Leistungsziele

**Ziel:** 60 Bilder pro Sekunde in 1920 × 1080 bei mittleren Einstellungen auf einer GTX 1060 (L-TECH-03). Spielspaß und einfache Entwicklung gehen vor Feinschliff.

Ohne Grafikkarte gelten Ersatzwerte. Es sind Richtwerte **[Unbelegt]**, die mit Messungen auf dem Test-PC angepasst werden.

| Wert je Bild, Stufe Mittel | Probeszene | Obergrenze |
|---|---|---|
| Draw Calls (Zeichenaufrufe) | 345 | 1.000 |
| Primitive inklusive Schatten | 236.872 | 1.000.000 |
| Dreiecke je Figur | 1.448–3.660 | 6.000 |
| Figuren in der Menge (MultiMesh) | 110 | 300 |
| Figuren mit eigenem Skelett | 6 | 25 |
| Lichter mit Schatten im Bild | 4 | 6 |

### Messweg

1. **Unter Linux:** `RenderingServer.get_rendering_info()` nach dem Rendern auslesen, mit `xvfb-run` statt `--headless` (dort sind alle Werte 0). Jede Zone bekommt ein Foto, das prüft auch die Obergrenze.
2. **Auf dem Test-PC:** Testversionen zeigen Bildrate, Durchschnitt, schwächste 1 %, Auflösung und Grafikkarte. VSync ist dort aus. Zuständig ist `Messanzeige`. Gemessen wird an der vollsten Stelle jeder Zone, mindestens 20 Sekunden.
3. Bildraten ohne Grafikkarte sagen nichts über echte Hardware aus. Das gilt für Linux und für virtuelle Maschinen. In der Anzeige steht dort „llvmpipe" oder „Microsoft Basic Render Driver".

### Mindestanforderung

**Eine kleine Grafikkarte ist Voraussetzung**, Richtwert GTX 1050 oder RX 460. Das ist die Klasse, die Godot für Forward+ empfiehlt ([Quelle](https://docs.godotengine.org/en/4.8/about/system_requirements.html)). Eingebaute Grafik wie Intel UHD wird nicht zugesagt. Ob die Stufe Niedrig auf einer GTX 1050 flüssig läuft, ist noch nicht gemessen **[Unbelegt]**.

### Grafikstufen

Die Werte stehen in `skripte/grafik/grafikstufe.gd`.

| Stufe | Nebel, SSAO | Glow | Schatten | Menge | Renderauflösung | MSAA |
|---|---|---|---|---|---|---|
| Niedrig (L-TECH-04) | aus | an | nur Hauptlicht | halb | 75 %, mit FSR scharf gerechnet | 2× |
| Mittel | an | an | alle | voll | 100 % | 2× |
| Hoch | an, feinerer Nebel | an | alle | voll | 100 % | 4× |
| Test, nur ohne Grafikkarte | aus | aus | keine | ein Drittel | 40 % | aus |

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
| [Universal Animation Library 2](https://quaternius.com/packs/universalanimationlibrary2.html) | CC0 | über [Spiegel](https://github.com/Code430Packs/Art-Sources/releases/download/ual2-standard-v1/universal-animation-library-2-standard.zip) | 43 Clips: Haken, Rückstoß, Werfen, Trinken, Zombie-Gang als Torkeln. Andere Knochennamen |
| [KayKit Adventurers](https://github.com/KayKit-Game-Assets/KayKit-Character-Pack-Adventures-1.0) | CC0 | `git clone` | Tritt, Jubel, Liegen; nur die Animationen |
| [Kenney](https://kenney.nl/support) | CC0 | nur über Spiegel [Modelle](https://github.com/shorepine/kenney) (3694c68), [Sounds](https://github.com/ETdoFresh/kenney.nl) (45df48c) | Möbel, Flaschen, 130 Schlag- und Aufprallgeräusche |
| [Poly Haven](https://polyhaven.com/license), [ambientCG](https://docs.ambientcg.com/license/) | CC0 | ja | Texturen, falls nötig |
| Loyalty Freak Music: [Roller Disco](https://archive.org/details/LoyaltyFreakMusic-ROLLERDISCODANCEDANCE), [Robot Dance](https://archive.org/details/ROBOTDANCE) | CC0 | ja | Clubmusik im Hintergrund |
| [BigSoundBank](https://bigsoundbank.com/licenses.html), [OpenGameArt](https://opengameart.org/content/faq) (nur CC0) | CC0 | nur von Hand im Browser | Glasbruch, Rülpser, Applaus |
| Google Fonts: [Bungee](https://raw.githubusercontent.com/google/fonts/main/ofl/bungee/Bungee-Regular.ttf), Black Ops One, Bangers | OFL | ja | eckige Schrift, alle Umlaute und ß vorhanden |

### Ausgeschlossen, weil Weitergabe oder Verkauf verboten ist

Mixamo, Sonniss GDC ([Lizenz](https://sonniss.com/gdc-bundle-license/)), Pixabay ([Lizenz](https://pixabay.com/service/license-summary/)), ZapSplat ([Lizenz](https://www.zapsplat.com/license-type/standard-license/)), BBC Sound Effects ([Lizenz](https://sound-effects.bbcrewind.co.uk/licensing)), ActorCore ([EULA](https://www.reallusion.com/Content/EULA/EULA.htm)), Rokoko.
**Achtung bei Quaternius:** Einzelne Packs stehen seit August 2026 unter einer eigenen Lizenz ohne Weitergabe ([Text](https://quaternius.com/license.html)). Vor jedem Download muss auf der Pack-Seite „License CC0" stehen.

### Selbst bauen

Alle Hauptfiguren und Gegenstände im Stil der Referenzbilder, First-Person-Arme, DJ-Pult, Discokugel, Laser, weitere Tänze, Torkeln, Kotzen und Pinkeln, Gesichtsausdrücke, Fistus' Lied, die Ballade, Lallen und Grunzen.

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
- Anbindung über [GodotSteam](https://godotengine.org/asset-library/asset/2445) (MIT). Der Anbieter Codeberg sperrt den Abruf aus der Linux-Umgebung, daher unter Windows laden. Betrieb mit Godot 4.8: [Unbelegt]. Alle Steam-Aufrufe laufen über ein eigenes Skript, damit das Spiel ohne Steam startet.
- Die Prüfung verlangt: kein Absturz beim Start, Beenden über ein Menü, alle beworbenen Funktionen und Sprachen vorhanden, vorher 5 Minuten über Steam gespielt, mindestens ein Trailer mit Spielszenen ([Quelle](https://partner.steamgames.com/doc/store/review_process)).
- Spielstände über Auto-Cloud ohne Programmierung ([Quelle](https://partner.steamgames.com/doc/features/cloud)). Grafikeinstellungen deshalb in einer eigenen Datei speichern.

### Shop-Bilder

| Bild | Pixel |
|---|---|
| Header Capsule, Library Header | 920 × 430 |
| Small Capsule | 462 × 174 |
| Main Capsule | 1232 × 706 |
| Vertical Capsule | 748 × 896 |
| Library Capsule | 600 × 900 |
| Library Hero, ohne Text | 3840 × 1240 |
| Library Logo, transparent | 1280 breit oder 720 hoch |
| Seitenhintergrund, freiwillig | 1438 × 810 |
| Screenshots, mindestens 5 | 1920 × 1080 |

Quellen: [Shop](https://partner.steamgames.com/doc/store/assets/standard), [Bibliothek](https://partner.steamgames.com/doc/store/assets/libraryassets). Dazu kommen Icons mit 184 × 184 (JPG) und 256 × 256 (ICO oder PNG).

Capsules müssen für PG-13 geeignet sein, etwa ab 13 Jahren, und zeigen außer dem Spielnamen keinen Text ([Regeln](https://partner.steamgames.com/doc/store/assets/rules)). Bild 1 mit Bong, Pulver und Pillen eignet sich so voraussichtlich nicht. Dafür ist eine zweite Fassung ohne Drogen und Blut nötig. Auch Namen und Icons der Errungenschaften müssen für alle Altersgruppen taugen ([Quelle](https://partner.steamgames.com/doc/features/achievements)).

### Altersangaben und Inhalte

- Der Fragebogen zu den Inhalten ist Pflicht. Alles, was im Build steckt, muss angegeben werden ([Quelle](https://partner.steamgames.com/doc/gettingstarted/contentsurvey)).
- **Deutschland:** Ohne Einstufung zeigt Steam das Spiel hier nicht an. Steams eigene Einstufung über den Fragebogen genügt, eine USK-Prüfung ist nicht nötig. Der Verkauf ist trotzdem nicht garantiert ([Quelle](https://partner.steamgames.com/doc/gettingstarted/contentsurvey/germany)).
- **Größtes Risiko ist L-SUBST-02:** Drogen machen stärker. Die [USK-Leitkriterien](https://usk.de/wp-content/uploads/2019/06/USK-Leitkriterien-2024-EN.pdf) bewerten Drogen als Leistungssteigerung kritisch. Indiziert werden kann, wer positive Wirkungen herausstellt und Folgen ausblendet ([BzKJ](https://www.bzkj.de/bzkj/indizierung/was-wird-indiziert/weitere-anerkannte-gruende)). Die Nachteile aus dem Lastenheft müssen deshalb deutlich spürbar sein.
- **Australien** verweigert die Freigabe bei illegalen Drogen, die mit Belohnungen verbunden sind ([Richtlinie](https://legislation.gov.au/F2023L01424/asmade/2023-10-27/text/original/pdf)). Vor der Veröffentlichung klären, ob dort verkauft wird.
- **Öffentliche Testversionen:** Wer Spiele online anbietet, muss auf eine Alterseinstufung und die Gründe hinweisen ([§ 5c JMStV](https://www.gesetze-bayern.de/Content/Document/JMStV-5c)). Sobald Testversionen Drogen oder Blut zeigen, gehört der Hinweis in den Begleittext. Ob die Pflicht für ein Hobbyprojekt voll greift: [Unbelegt].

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
- **Prüfung** gegen den eingepackten Wert: gleiche Art, Zahlen zwischen 0 und dem 20-Fachen des eingepackten Werts, bei eingepackter 0 höchstens 100. Unbekannte Namen werden gemeldet.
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
Strich: Der kommt hier nicht rein! / Kante: Wer? / Strich: DER! / Kante: Ach, der.

[tafel.treten]
Treten: {taste:treten}. Das Ziel ist vorher nicht zu befragen.
```

- Jede Zeile unter einer Überschrift ist eine Variante. ` / ` trennt die Teile eines Dialogs, ein Name mit Doppelpunkt davor nennt den Sprecher.
- `{taste:…}` zeigt immer die eingestellte Taste.
- `Texte.zufall(…)` wiederholt die zuletzt benutzte Hälfte der Varianten nicht, bei zwei Varianten wechselt es ab.
- Alle Texte aus Anhang A des Lastenhefts stehen wörtlich darin. Ein Test liest den Anhang und meldet jede fehlende Zeile. Zusätzliche Sprüche stehen in Kapitel 22.

## 7. Steuerung, Kamera und Bewegung

### Tasten

Alle Tasten lassen sich ändern (Kapitel 19), nur Esc ist fest.

| Aktion | Standard | Verhalten |
|---|---|---|
| Gehen | W A S D | |
| Rennen | Umschalt, halten | in den Einstellungen auch als Umschalter |
| Ausweichen | Leertaste | torkelt in Laufrichtung zur Seite. Auf der Schlussparty tanzt Fistus damit (Tanz-Taste aus L-ENDE-01) |
| Schlagen | linke Maustaste | kurz: leichter Schlag. Ab 0,35 s halten: ausholen, Loslassen schlägt schwer zu |
| Konsumieren | rechte Maustaste | trinkt, raucht, schluckt oder isst, was in der Hand ist |
| Benutzen | E | kurz: nehmen, klauen, durchsuchen, zapfen, sich anstellen. 0,8 s halten bei Liegenden: ausziehen. Steht er mit einer Sache in der Hand vor einem Gast der Warteschlange, drückt er sie ihm in die Hand |
| Treten | F | |
| Zustechen | Q | erst nach der Messer-Szene |
| Packen | R | erst nach NÄCHSTENHIEBE. Noch einmal R lässt los |
| Werfen | G | wirft die Sache in der Hand oder den gepackten Gegner |
| Raserei | V | nur bei voller Wut-Anzeige |
| Pinkeln | X, halten | |
| Beleidigen | C | |
| Schnorren | T | |
| Nach dem Lied fragen | Z | |
| Wegschnippen | H | Zigarette oder Joint aus dem Mund |
| Finger in den Hals | K | |
| Pause | Esc | fest |

Bei der Türprüfung wählen 1, 2 und 3 die Antwort, die Maus hält das Gleichgewicht. Zum Losreißen hämmert man auf die Ausweichen-Taste.

### Zielen und Benutzen

- Benutzbar ist, was höchstens 2,2 m entfernt und höchstens 20° neben der Bildmitte liegt. Bei mehreren Dingen gewinnt das mit dem kleinsten Winkel.
- Es bekommt einen hellen Rand, daneben steht kurz die Taste und was passiert („E Bier klauen"). Schaut gerade jemand hin, steht ein kleines Auge davor.
- In der Bildmitte sitzt nur ein kleiner Punkt.

### Kamera

- Augenhöhe 1,66 m, Sichtfeld 65° senkrecht (rund 97° waagerecht bei 16:9), Blick 80° nach oben und unten.
- Mausempfindlichkeit 0,0022 rad je Pixel mal Einstellung (0,2 bis 3,0, Standard 1,0).
- Kopfwippen 1,5 cm beim Gehen, 3 cm beim Rennen. Schwanken nach Pegel: Rollwinkel bis ±4° bei 100 %, mit 0,25 Hz.
- Fistus' Arme, Krawattenspitze und Beine sind zu sehen, wenn man nach unten schaut.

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
| Raserei | V | nur grob lenken, unverwundbar | nach 8 s, dann 2 s wehrlos |
| Gehalten | Griff, Rauswurf, Strich am Bein | umsehen, losreißen | Losreißen oder Wurf |
| Am Boden | geworfen, umgerannt | nichts, unverwundbar | nach 1,2 s |
| Kotzen | Kapitel 9 | nichts, unverwundbar | nach 3,5 s |
| Taumeln | Treffer | gehen ×0,5 | nach 0,3 s |
| Überschäumen | Pegel über 100 % | gehen, Finger in den Hals | nach 5 s oder Rettung |
| Trippeln | Harndrang 100 % | alles außer rennen, Tempo ×0,7 | pinkeln oder Hose nass |
| Handlung | schlagen, trinken, pinkeln, schnorren | gehen (Schlag ×0,6, Trinken ×0,5, Pinkeln ×0,4) | Ende der Handlung. Ausweichen bricht jede Handlung ab, eine angefangene Flasche bleibt dabei voll |
| Frei | sonst | alles | |

## 8. Körperwerte von Fistus

| Wert | Bereich | Steigt durch | Sinkt durch |
|---|---|---|---|
| Leben | 0–100, Start 100 | Bier, räudiges Essen, Shake | Treffer, Feuer, Entzug Stufe 2. Kommt nie von allein zurück |
| Pegel | 0–130 %, Start 0 | Alkohol, Drogen | Zeit, Kotzen, Pinkeln, Rauswurf, Blackout |
| Harndrang | 0–100 % | Trinken | Pinkeln |
| Wahnsinn | 0–100 | Taten, Drogen, Alkohol | nie |
| Wut | 0–100 | Treffer und Konsum, erst ab gelernter Raserei | Raserei setzt auf 0 |

### Leben (L-WERT-04, L-WERT-05)

- Bier heilt 5, kalte Pommes 8, Bratwurst 10, Pizza 12, Döner 18, der Shake 20. Alles andere heilt nicht.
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

- Alkohol und Drogen im Umkreis von 25 m leuchten, auch durch Wände.
- Jeder Schluck Alkohol und jede Droge beendet den Entzug sofort. Essen nicht.
- Kein Entzug gibt es vor dem Pflicht-Bier, bei der Türprüfung, in Szenen, im Trip und auf der Schlussparty.

### Harndrang (L-ASO-01, L-ASO-10)

- Bier +20, Bierpong +60, Reste +12, Schnaps und Hanfschnaps +6.
- Der Strahl verbraucht 12 % je Sekunde und reicht 2,5 m. Auch bei leerer Blase kommen 1,5 s, danach 10 s Pause.
- Eine Figur gilt nach 0,5 s im Strahl als angepinkelt. Sonst zählt der Strahl am Ende einmal als „Öffentliches Urinieren", in Klo, Pinkelbecken oder Dixi als „Bestimmungsgemäßer Gebrauch".
- Je Sekunde entsteht eine Pfütze mit 0,4 bis 0,9 m Radius, sie bleibt 60 s. Wer hindurchläuft, rutscht zu 60 % aus und liegt 1,5 s. Bosse taumeln nur 0,8 s. Fistus rutscht nicht aus.
- Bei 100 % trippelt er 30 s mit verschränkten Beinen. Danach macht er sich in die Hose: Harndrang 0, Pegel −8, 90 s nasse Hose. So lange quatschen die Schritte, Gäste im Umkreis von 3 m weichen aus, und Schnorren klappt nie.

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
| Treffer gegen Ingo, der ihm schadet | 1 |

Zu Beginn der dritten Phase gegen Ingo steigt er auf mindestens 85. Zuwachs über der Obergrenze verfällt.

### Wut (L-KAMPF-13)

Die Anzeige erscheint erst, wenn die Raserei gelernt ist. Treffer +6, Konsum +10, kein Abbau. In Phase 3 gegen Ingo gelten eigene Werte (Kapitel 15).

### Start und Neustart

| Anlass | Leben | Pegel | Harndrang | Wirkungen |
|---|---|---|---|---|
| Neues Spiel | 100 | 0 | 0 | keine |
| Neue Zone | bleibt, mindestens 60 | bleibt, mindestens 25 | bleibt | bleiben |
| Niederlage, „Zone neu starten", geladener Spielstand | 100 | 25 | 0 | keine |
| Nach einem Blackout | bleibt | 45 | bleibt | keine |

## 9. Substanzen

### Konsumieren (L-SUBST-01, L-ASO-03)

| Sache | Dauer | Pegel | Harndrang | Heilt | Danach |
|---|---|---|---|---|---|
| Bier aus Flasche, Dose oder Becher | 1,6 s | +12 | +20 | 5 | leeres Gefäß bleibt in der Hand |
| Direkt vom Zapfhahn, mit E | 1,6 s je Zug | +12 | +20 | 5 | Hand bleibt, wie sie ist |
| Schnaps, Gin | 0,9 s | +25 | +6 | – | Flasche hat 2 Portionen, dann bleibt sie leer in der Hand |
| Bio-Hanfschnaps | 1,2 s | +30 | +6 | – | eine Portion, Einmachglas zählt wie eine leere Flasche |
| Reste, auch mit Kippe drin | 0,8 s | +8 | +12 | – | leeres Gefäß |
| Bierpong, mit E | 5 s | +40 | +60 | 5 | nach 4 Minuten stehen neue Becher da |
| Joint | 1,5 s | +8 | – | – | Joint bleibt im Mund |
| Bong, mit E am Tisch | 2,5 s | +8 | – | – | nach 60 s wieder gestopft |
| Kokain | 1,2 s | +8 | – | – | weg |
| Pilz | 1,0 s | +8 | – | – | weg |
| Bunte Pille | 0,7 s | +8 | – | – | weg |
| Räudiges Essen | 2,0 s | – | – | Kapitel 8 | weg |
| Shake von Brösel | 2,5 s | – | – | 20 | weg |

Beim Schnorren gibt ein „Schluck" 6 % Pegel ohne weitere Wirkung, ein „Zug" 20 Sekunden Cannabis.

### Wirkung (L-SUBST-02)

| Substanz | Dauer | Vorteil | Nachteil |
|---|---|---|---|
| Bier | 60 s | heilt | alle 8–14 s ein Rülpser, alle Gäste im Umkreis von 6 m schauen 2 s lang her |
| Schnaps | 35 s | Stärke ×1,3 | Torkeln doppelt, Schläge weichen zufällig bis 12° ab |
| Cannabis | 40 s | erlittener Schaden ×0,6, Gegner bewegen sich ×0,7 | eigenes Lauf- und Schlagtempo ×0,75 |
| Kokain | 15 s | Lauf- und Schlagtempo ×1,6 | danach 12 s Absturz: Stärke ×0,7, Tempo ×0,9, Paranoia doppelt so oft |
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

Sie lösen aus, sobald beide Substanzen gleichzeitig wirken. Ihr Name steht dann 2,5 s groß im Bild. Danach hat diese Mischung 60 s Pause. Hanfschnaps zählt als Schnaps und als Cannabis.

| Name | Zutaten | Dauer | Effekt |
|---|---|---|---|
| Raketentreibstoff | Schnaps + Kokain | 15 s | Getroffene fliegen 8 m, Fistus rutscht bei jedem Schlag 1,5 m rückwärts |
| Rülpsbombe | Bier + Schnaps | sofort | nach 1,2 s Luftholen fallen alle im Umkreis von 7 m um und liegen 3 s, 5 Schaden. Bosse taumeln nur |
| Stammtischphilosoph | Cannabis + Pilze | 8 s | Gegner im Umkreis von 8 m bleiben stehen, hören zu und sind offen. Dazu kommen zwei Sprüche aus A.5. Wer getroffen wird, wacht auf |
| Wackelkontakt | Kokain + Cannabis | 12 s | die Zeit springt alle 0,8–1,6 s zwischen ×0,4 und ×1,6 |

### Kotzen (L-SUBST-07, L-SUBST-08)

- Ab 70 % Pegel würfelt das Spiel alle 30 s: Chance 15 %, ab 85 % Pegel 30 %. Jeder Rest, den er in den letzten 60 s getrunken hat, erhöht die Chance um 20 Prozentpunkte, höchstens um 60. Nach dem Kotzen ist 90 s Ruhe.
- **Szene, 3,5 s:** Die Kamera springt 2,5 m schräg vor Fistus. Er krümmt sich, kotzt laut auf den Boden, wischt sich den Mund und sagt einen Spruch aus A.5. Das Spiel läuft weiter, er ist unverwundbar, niemand greift an. Gäste weichen auf 3 m zurück.
- Danach Pegel −15 und eine Pfütze mit 1 m Radius. Sie bleibt 60 s, Gegner rutschen darauf aus wie auf der Pinkelpfütze (Kapitel 8).
- **Finger in den Hals:** jederzeit mit K. Nach 1,2 s folgt dieselbe Szene, Pegel −25.
- Kein Kotzen gibt es bei der Türprüfung, in Szenen, während der Raserei, wenn Fistus gehalten wird, im Trip und auf der Schlussparty.

### Überschäumen und Blackout (L-SUBST-03 bis 05, L-BLACK-01 bis 06)

- Über 100 % schäumt das Bierglas 5 s über, das Bild verschwimmt, daneben steht die Taste für den Finger in den Hals. Nur Kotzen rettet, bloßes Absinken des Pegels nicht. Sonst folgt der Blackout.
- Bei Türprüfung, Trip und Schlussparty bleibt der Pegel bei 100 % stehen, es gibt keinen Blackout.

| Zeit | Ablauf |
|---|---|
| 0–1,5 s | Knie geben nach, Bild kippt zur Seite, Ton wird dumpf, Schwarz |
| 1,5–5 s | Texttafel „FILMRISS" mit einem Spruch aus A.5, dazu Schnarchen und fernes Gelächter |
| 5–8 s | Außenansicht: Fistus am Aufwach-Ort mit dem Fundstück |
| ab 8 s | Ich-Sicht, „{taste:benutzen} aufstehen". Er befreit sich in 1,5 s |

- **Danach:** Pegel 45 %, Leben unverändert, alle Substanzen beendet, Security-Ärger 0, Hand leer, 5 s Schutz vor Angriffen.
- **Aufwach-Ort:** zufällig einer von zwei je Zone, nicht zweimal hintereinander derselbe.

| Zone | Ort 1 | Ort 2 |
|---|---|---|
| Draußen | im umgekippten Dixi-Klo, das wieder umfällt, falls es stand | zugedeckt im Lastenrad. Malte-Torben erzählt von Hafermilch. Ist er K. o. oder tot, erzählt es seine Sprechblase vom Boden aus |
| Club | an der Discokugel, die sich langsam dreht. Aufstehen lässt ihn auf die Tanzfläche plumpsen | im Arm des Bärtigen auf dem Sofa, auch auf dem verrußten |
| Backstage | zusammengefaltet im Plattenkoffer in Ingos Garderobe | mit dem Kopf durch Ingos Porträt gesteckt |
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
| Kopfnuss, ersetzt den schweren Schlag mit leerer Hand | 28 | 1,3 m | 0,35 s ausholen, 0,5 s | betäubt 1,5 s | nein |
| Tritt | 12 | 1,7 m | 0,7 s | Rückstoß 3 m, wirft Einrichtung um | nein |
| Ganze Flasche | 25 | 1,7 m | 0,55 s | betäubt 1 s, Flasche splittert | nein |
| Zersplitterte Flasche | 35 | 1,6 m | 0,5 s | viel Blut | ja |
| Dose | 10 | 1,6 m | 0,42 s | Dose ist danach zerknüllt und weg | nein |
| Becher | 5 | 1,6 m | 0,42 s | Inhalt ins Gesicht, Gegner sieht 1,5 s nichts | nein |
| Messer | 30, Bosse halb | 1,5 m | 0,7 s | viel Blut | ja |
| Wurf: Flasche, Dose, Becher, anderes | 20, 8, 4, 2 | 12 m | 0,5 s | Flaschen zerspringen | nein |
| Gepackten schwingen | 22 | 2,2 m ringsum vorn | 0,8 s | trifft alle, der Gepackte ist nach drei Schwüngen K. o. | nein |
| Gepackten werfen | 30 für ihn und jeden Getroffenen | 7 m | 0,6 s | | nein |
| Raserei | 14, Bosse halb | 2,2 m ringsum | 3 Treffer je Sekunde | siehe unten | nein |

- **Schwerer Schlag mit Flasche:** Schaden ×1,4, sonst wie der leichte. Vor FLASCHENPOST schlägt Fistus mit einer Sache in der Hand immer nur mit der rechten Faust zu, das gilt auch für Dosen und Becher.
- **Flasche (L-KAMPF-09):** Nur Treffer zählen. Nach dem ersten fehlt der Boden, nach dem zweiten bleibt ein kurzer Zackenrand am Hals, nach dem dritten zerfällt sie. Aus einer vollen Flasche spritzt beim ersten Schlag der Inhalt, er ist dann verloren.
- **Treffererkennung:** Kugelabtastung mit 0,35 m Radius entlang der Blickrichtung, trifft den Nächsten. Der schwere Schlag trifft bis zu zwei Figuren, Schwung und Raserei alle. Fistus dreht sich beim Schlag bis zu 15° zum nächsten Ziel.
- **Packen:** Reichweite 1,8 m, geht bei allen Figuren außer den Bossen, dem Pärchen, Runa, Vivi und den Schlafenden. Die Sache in der Hand fällt vorher herunter. Tempo ×0,7, nach 6 s reißt sich der Gepackte los.

### Freischaltungen (L-KAMPF-02, L-KAMPF-04, L-KAMPF-12)

| Angriff | Einblendung | Bedingungen, alle nötig |
|---|---|---|
| Fäuste, Tritt | – | von Anfang an |
| Flasche, Dose, Becher als Schlagwaffe | FLASCHENPOST | erstes Bier getrunken, drei Schandtaten |
| Kopfnuss | DENKANSTOSS | Club erreicht, Stufe 2 |
| Messer | Messer-Szene | Kapitel 16 |
| Packen, werfen, schwingen | NÄCHSTENHIEBE | Backstage erreicht, Stufe 3 |
| Raserei | VÖLLIG NORMALES VERHALTEN | Bühne erreicht, Stufe 4 |

- Geprüft wird bei jeder Schandtat und beim Betreten einer Zone, nie in einer Szene. Fehlen Bedingungen, kommt der Angriff nach, sobald sie erfüllt sind.
- **Moment:** Die Zeit steht 2 s still. Über Fistus' Kopf, also am oberen Bildrand, hängt eine flackernde Glühbirne ins Bild. Dazu „FISTUS HATTE EINE IDEE", der Name und die Taste. Er lässt sich nicht überspringen.
- Der erste Treffer mit dem neuen Angriff macht doppelten Schaden, der Getroffene fliegt 6 m.

### Gegner im Kampf (L-GEGN-04, L-KAMPF-06)

| Regel | Startwert |
|---|---|
| Angreifer gleichzeitig | höchstens 5, davon schlagen höchstens 2 im selben Moment zu. Weitere stehen in 4–6 m Abstand und feuern an |
| Ansage vor dem Schlag | mindestens 0,45 s, bei schweren Schlägen 0,9 s: deutliches Ausholen und ein kurzer Laut |
| Angriff von hinten | immer mit Ruf, die Sprechblase klebt am Bildrand auf der richtigen Seite |
| Pause zwischen zwei Schlägen desselben Gegners | 1,2–2,2 s |
| Treffer von Gegnern untereinander | möglich, halber Schaden |
| Aufgeben | normale Gäste und Security lassen ab, wenn Fistus 6 s lang mehr als 15 m weg ist |

- **Offen** heißt: Ein Gegner wehrt sich kurz nicht. Er ist betäubt, ausgerutscht, streitet, posiert, hält einen Vortrag oder macht Pause. Treffer zählen dann ×1,5.
- **Taumeln** bricht den laufenden Angriff ab. Bosse taumeln nur bei schwerem Schlag, Kopfnuss, Tritt und Flasche, ihre angesagten schweren Angriffe laufen weiter.

### K. o. und Tod (L-KAMPF-08, L-GAST-08, L-BOSS-01)

- Bei 0 Leben entscheidet der letzte Treffer: Messer oder zersplitterte Flasche heißt tot, alles andere K. o. Bosse, Holger, Feueropfer und alle auf der Schlussparty gehen immer nur K. o.
- **K. o.:** Die Figur fliegt 1–3 m und bleibt 30–50 s liegen. Dann steht sie in 2 s auf, torkelt zum Ausgang und verschwindet. Gegner aus Bosskämpfen und aus der großen Prügelei bleiben bis zum Zonenende liegen und stöhnen.
- **Tot:** bleibt bis zum Zonenende regungslos liegen, darunter wächst ein Blutfleck auf 1 m.
- Liegende haben keine Kollision. Sie lassen sich anpinkeln, ausziehen und einmal durchsuchen, aber nicht verletzen.
- **Keine Ragdolls:** Fliegen ist eine Wurfbahn mit Purzel-Animation, am Ende rastet eine von vier Liegehaltungen ein. Nach 3 s wird die Haltung eingefroren und das Skelett abgeschaltet, das spart Rechenzeit.
- **Zeugen:** Jeder Gast, der eine Tötung aus höchstens 12 m sieht, rennt schreiend zum Ausgang. Im Club kommen sofort vier Security-Leute. Gegner, die gerade kämpfen, fliehen nicht.

### Wucht (L-KAMPF-07, L-KAMPF-10)

| Treffer | Bildstopp | Wackeln | Blut | Dazu |
|---|---|---|---|---|
| leicht | 0,05 s | 0,15 | 6 Spritzer | dumpfer Schlag |
| schwer, Kopfnuss, Tritt | 0,09 s | 0,3 | 14 | 1–2 fliegende Zähne, Sichtfeld kurz −3° |
| Flasche | 0,09 s | 0,3 | 30 | Scherben, Glasklirren |
| Messer, zersplitterte Flasche | 0,09 s | 0,25 | 45 | Fleck an Wand oder Boden |
| K. o. oder Tod | 0,14 s | 0,5 | 20 bis 60 | Zeitlupe ×0,5 für 0,3 s |

- Blut sind eckige Dreiecke in #a3191e und #7c0203. Flecken am Boden verschwinden nach 45 s, höchstens 120 gleichzeitig.
- **Flecken auf Fistus:** drei Zähler von 0 bis 1 für Blut, Bier und Kotze, sie sinken nie. Jeder Treffer mit Blut +0,01, jeder Schluck +0,005, jedes Kotzen +0,15. Der Figuren-Shader blendet damit feste Fleckenmuster auf Hemd, Krawatte und Fäusten ein, auch in der Ich-Sicht.
- Keine abgetrennten Körperteile.
- **Treffer gegen Fistus:** roter Bogen am Bildrand in Richtung des Angreifers, Bild wackelt, das Porträt verzieht das Gesicht.

### Übertriebene Treffer (L-KAMPF-11)

- Auslöser ist ein tödlicher letzter Treffer. Chance je 12 % für Rasensprenger und Luftballon, dazwischen mindestens 60 s Abstand. Spätestens der sechste Tote ohne Einlage bekommt sicher eine.
- **Rasensprenger, 5 s:** Der Getroffene bleibt stehen, dreht sich einmal je Sekunde um sich selbst und spritzt Blut in einem 5 m weiten Bogen, stoßweise und mit dem Geräusch eines Rasensprengers. Bis zu acht Umstehende spannen bunte Regenschirme auf. Danach fällt er um.
- **Luftballon, 4 s:** Der Getroffene zischt mit Pfeifgeräusch auf einer wirren Schleifenbahn durch den Raum, wird dabei etwas schlaffer und klatscht irgendwo hin.
- Erst danach zählt die Tat für Zeugen.

### Raserei (L-KAMPF-13)

- Auslösen mit V bei voller Wut. Dauer 8 s: Fistus rennt mit Tempo ×1,2 von selbst nach vorn, der Spieler lenkt höchstens 90° je Sekunde. Er schlägt mit beiden Armen um sich, brüllt und ist unverwundbar. Roter Bildrand, Sichtfeld +10°.
- Danach schnauft er 2 s und kann sich nicht wehren. Die Wut steht auf 0.
