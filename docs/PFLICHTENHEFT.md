# Pflichtenheft „Fistus Fest"

Hier steht, wie das Spiel technisch umgesetzt wird. Was es können soll, steht im [Lastenheft](LASTENHEFT.md), die Einrichtung in [ENTWICKLUNG.md](ENTWICKLUNG.md). Stand der Angaben: 22.12.2026. **[Unbelegt]** markiert Aussagen ohne belastbare Quelle.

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

Export-Vorlage „Windows" in `export_presets.cfg`: `x86_64`, `embed_pck=true` (eine einzige EXE), `shader_baker/enabled=true`, `modify_resources=true`, `include_filter=""`, Ausschluss `quellen/*, tests/*`. In `docs/` und `build/` hält eine leere `.gdignore` Bilder aus der EXE heraus. Shader-Baker heißt: Shader werden schon beim Export übersetzt, das verkürzt den ersten Start.

### Festlegungen aus der Erprobung

- **Figuren und Gegenstände** entstehen per Blender-Skript als GLB mit Vertexfarben (Farbe steckt im Modell, keine Texturen). Fünf Figuren mit Skelett und Animationen brauchen zusammen etwa 4 Sekunden Rechenzeit. Eine neue Figur ist ein Satz Parameter, eine neue Animation 3 bis 6 Posen.
- **Knochennamen** folgen Godots Humanoid-Profil (`Hips`, `Spine`, `LeftUpperArm` …). Damit ließen sich Clips der Universal Animation Library auf eine eigene Figur übertragen; Tanz, Schlag, Treffer und Sitzen sehen richtig aus.
- **Menschenmenge** als MultiMesh, das Hüpfen und die Hemdfarbe macht ein Shader. Echte Skelette bekommen nur Figuren, mit denen Fistus zu tun hat.
- **First Person** nutzt die normale Fistus-Figur, Kopf und Hals werden auf nahezu null skaliert.
- **Massenschlägerei** (L-CLUB-06): Nur etwa 25 Figuren nahe an Fistus prügeln mit echtem Skelett, der Rest läuft als MultiMesh mit vorberechneten Prügel-Bewegungen. Noch nicht erprobt.
- **Spiegel** (L-DARST-01, L-CLUB-11): Godot hat keinen fertigen Spiegel. Eine zweite Kamera rendert nur den kleinen Raum davor in eine Textur, und nur solange der Spiegel sichtbar ist. Noch nicht erprobt.
- **Laser** sind leuchtende Geometrie, keine Lichter. Bewegte Lichter ziehen im volumetrischen Nebel Schlieren.
- **Sichteffekte** zuerst als Bildschirm-Shader, `CompositorEffect` ist noch als experimentell markiert.
- **Zeitlupe:** `Engine.time_scale` ändert den Ton nicht, dafür `AudioServer.playback_speed_scale` mitführen.
- **Geräusche** wie Schläge lassen sich mit wenigen Zeilen Python als WAV erzeugen.

### Noch nicht geprüft

- Bildrate und Treibervergleich auf einem PC mit Grafikkarte
- Ton auf echtem Windows: Bei der nächsten Testversion gezielt danach fragen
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
szenen/       Zonen, Menü, Zwischenszenen (.tscn); bisher nur probe.tscn
skripte/      Spiellogik (.gd), je Thema ein Unterordner
  figuren/    figur.gd lädt Figur, Skelett und Animationen
  grafik/     grafikstufe.gd, materialien.gd
  werkzeug/   aufruf.gd (Startwerte, Foto), messanzeige.gd (Bildrate)
  probe/      probe.gd, die Probeszene
shader/       Figuren, Menge, Leuchten, Sichteffekte
modelle/      erzeugte GLB-Dateien
ton/  musik/  Geräusche und Lieder
schrift/      Schriften mit OFL.txt
quellen/      Skripte für Modelle, Ton, Animationen und Lizenztext, Startdatei für PCs ohne Grafikkarte
tests/        start.gd und test_*.gd
docs/         Dokumente, ASSETS.md listet fremde Dateien
build/        Exporte, nicht in Git
```

- **Probeszene:** `szenen/probe.tscn` ist die vorläufige Startszene. Sie zeigt Raum, Licht, Menge, Figuren, Schlag und Ton als Vorlage für die echten Zonen. Sobald das Spiel ein Menü hat, wird sie ersetzt.
- Regeln: Dateinamen klein, ohne Umlaute und Leerzeichen. Spielwerte wie Schaden, Dauer und Pegel stehen als Ressourcen (`.tres`) und nicht verstreut im Code. Texte liegen gesammelt in einer Datei.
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

### Testen ohne Grafikkarte

Als Test-PC steht nur eine Windows-VM ohne Grafikkarte bereit. Deshalb wird getrennt geprüft:

- **Funktion:** in der VM mit der Stufe Test. Das Spiel wählt sie dort selbst, am schnellsten läuft sie mit OpenGL (`Start_ohne_Grafikkarte.bat`). Sie sieht bewusst einfach aus, zeigt nie die echte Optik und steht nicht im Einstellungsmenü.
- **Optik:** über Bilder und kurze Filme in Stufe Mittel, die unter Linux entstehen (`--foto`, `--write-movie`). Jede Testversion wird mit beidem übergeben.
- **Bildrate und Spielgefühl:** Dafür braucht es vor der Veröffentlichung einen PC mit Grafikkarte. 6 Bilder pro Sekunde reichen nicht, um Kampf und Reaktionszeiten zu beurteilen.

| Messung ohne Grafikkarte, 1680 × 1050 | Bilder pro Sekunde |
|---|---|
| Windows-VM, Mittel | etwa 1 |
| Windows-VM, Test | etwa 6 |
| Linux, Vulkan, Mittel | 1,1 |
| Linux, Vulkan, Test | 8,9 |
| Linux, OpenGL, Test | 11,4 |

Auf der VM dauert es etwa 16 Sekunden bis zum Fenster und 30 Sekunden bis zur fertigen Szene. Das Spiel braucht deshalb früh einen Ladebildschirm, Zonen werden im Hintergrund geladen (`ResourceLoader.load_threaded_request`).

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
