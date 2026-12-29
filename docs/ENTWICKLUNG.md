# Entwicklung

Engine: Godot 4.8 Standard (nicht .NET). Aufbau, Begründung und Stolperfallen stehen im [Pflichtenheft](PFLICHTENHEFT.md).

**Windows:** [Godot 4.8](https://godotengine.org/download/archive/4.8-stable/) entpacken, starten, `project.godot` importieren, F5 startet das Spiel. Für Exporte einmal Editor → Exportvorlagen verwalten → Herunterladen, dann Projekt → Exportieren → „Windows". Tests: `Godot_v4.8-stable_win64_console.exe --headless --path . -s tests/start.gd`. [Blender 5.2 LTS](https://download.blender.org/release/Blender5.2/) braucht nur, wer Modelle ändert.

**Linux, Ubuntu 24.04 ohne Grafikkarte:** einmalig einrichten, etwa 2 GB Download
```bash
mkdir -p ~/werkzeug/blender ~/.local/share/godot/export_templates/4.8.stable && sudo mkdir -p /etc/apt/keyrings && cd ~/werkzeug
sudo curl -sSLo /etc/apt/keyrings/winehq-archive.key https://dl.winehq.org/wine-builds/winehq.key
sudo curl -sSLo /etc/apt/sources.list.d/winehq.sources https://dl.winehq.org/wine-builds/ubuntu/dists/noble/winehq-noble.sources
sudo apt-get update -qq && sudo apt-get install -yqq --no-install-recommends mesa-vulkan-drivers libvulkan1 xvfb xauth unzip zip ffmpeg wine-stable-amd64
apt-get download wine-stable && sudo dpkg -x wine-stable_*.deb /   # Startprogramm von Wine, ohne 32-Bit-Pakete
G='https://downloads.godotengine.org/?version=4.8&flavor=stable'
curl -sSLZ -o godot.zip "$G&slug=linux.x86_64.zip&platform=linux.64" -o vorlagen.tpz "$G&slug=export_templates.tpz&platform=templates" \
  -o summen.txt https://github.com/godotengine/godot-builds/releases/download/4.8-stable/SHA512-SUMS.txt \
  -o blender.tar.xz https://download.blender.org/release/Blender5.2/blender-5.2.6-linux-x64.tar.xz
for f in godot.zip vorlagen.tpz; do grep -q "$(sha512sum $f | cut -c1-128)" summen.txt && echo "$f in Ordnung"; done
unzip -oq godot.zip && sudo ln -sf ~/werkzeug/Godot_v4.8-stable_linux.x86_64 /usr/local/bin/godot
unzip -ojq vorlagen.tpz templates/version.txt 'templates/windows_*_x86_64.exe' -d ~/.local/share/godot/export_templates/4.8.stable && tar -xJf blender.tar.xz -C blender --strip-components=1
```
Im Projektordner: Import (nach jedem Klonen, nach neuen Dateien und nach jedem neuen `class_name`), Tests (einzelne Dateien mit `-- test_ton` am Ende), Bild, Film (etwa 2 Minuten), Windows-Build
```bash
godot --headless --path . --import && godot --headless --path . -s tests/start.gd
mkdir -p build && touch build/.gdignore; mitbild() { xvfb-run -a -s '-screen 0 1920x1080x24' godot --path . --windowed --audio-driver Dummy "$@"; }
mitbild --resolution 1536x864 -- --foto="$PWD/build/bild.png" --ansicht=titel
mitbild --write-movie build/film.avi --fixed-fps 24 && ffmpeg -v error -y -i build/film.avi -pix_fmt yuv420p build/film.mp4
mitbild --export-release Windows build/FistusFest.exe
```
Mit `--fixed-fps 60` rechnen die Tests viel schneller als in Echtzeit, einzelne Dateien laufen auch nebeneinander, dann braucht jede ihren eigenen Datenordner (`XDG_DATA_HOME`). Die Bilder der Ladebildschirme entstehen aus dem Spiel und gehören nach jeder Änderung an einer Zone neu gemacht: `mitbild --resolution 1600x900 -s quellen/zonenbilder.gd -- 1 2 3 4`, danach importieren.

Skriptfehler während einer Prüfung zählen als Fehler, auch wenn alle Vergleiche stimmen.

Fenster und Vollbild lassen sich nur mit Bildschirm testen: `mitbild --fixed-fps 60 -s tests/start.gd -- test_menue.test_fenster`.

Musik, Töne und Bildvergleich brauchen Python mit NumPy und Pillow (`python3 -c "import numpy, PIL" || python3 -m pip install --break-system-packages numpy pillow`). Vergleich mit einer Vorlage: `python3 quellen/vergleich.py build/bild.png docs/referenz/bild1_rot.png build/vergleich.png titel`. Es endet mit Code 1, solange ein Messwert das Ziel verfehlt. Weitere Angaben hinter `--` stehen im Pflichtenheft, Kapitel 2. Musik neu erzeugen: `python3 quellen/musik.py musik`, nur die Noten prüfen: `python3 quellen/musik.py --pruefen`. Geräusche: `python3 quellen/ton.py ton`, Laute ohne Sprache: `python3 quellen/stimme.py ton/stimme` (eine Minute). Namen dahinter erzeugen nur diese. Gesprochene Sätze: `python3 quellen/sprecher.py MODELLORDNER quellen/stimmen SAETZE.json ton/sprache`, die Satzliste schreibt `godot --headless --path . -s quellen/saetze.gd -- SAETZE.json` (Modell in `docs/ASSETS.md`, eigene Python-Umgebung mit `qwen-tts`). Gesprochenes Gebrabbel: `python3 quellen/sprache.py STIMMENORDNER ton/stimme winge spitzer`, ohne Namen alle, mit `menge` die Menge. Das braucht eine eigene Python-Umgebung mit `piper-tts`, dazu `ffmpeg` mit `rubberband` und die beiden Stimmen aus `docs/ASSETS.md` im STIMMENORDNER. Logo und Zeichen: `python3 quellen/logo.py bilder`.

Windows-Build prüfen und packen. Modelle neu erzeugen: `~/werkzeug/blender/blender -b --python-exit-code 1 -P quellen/figuren.py -- modelle` (Teile davon mit `--fistus`, `--kerle` oder `--kerle=albrecht,security`, `--gaeste=1,5`, `--namen=udo`, `--menge`, `--hawaii`), Gegenstände mit `quellen/requisiten.py -- modelle/requisiten.glb`, Hände mit `quellen/haende.py -- modelle/haende.glb`, Häuser und Autos mit `quellen/strasse.py -- QUELLORDNER modelle/strasse.glb` (Quellen in [ASSETS.md](ASSETS.md)). Mauszeiger: `python3 quellen/zeiger.py bilder`. Programmsymbol: erst `mitbild -- --bogen=fistus --foto="$PWD/build/fistus.png"`, dann `python3 quellen/symbol.py build/fistus_stufe_4.png bilder`. Bewegungen und Dinge der Meilensteine 3 und 4: `quellen/unfug.py -- modelle`, `quellen/leute.py -- modelle`, `quellen/rausch.py -- modelle/rausch.glb`. Feine Modelle der Messer-Szene: `quellen/film_messer.py -- modelle`, einzelne mit angehängtem Namen, etwa `messer kopf`. Marias Wagen und die Figuren darin: `quellen/maria.py -- modelle`. Rechenzeit der Spiellogik je Bild: `godot --headless --fixed-fps 60 --path . -s tests/rechenzeit.gd -- 2 kampf`. Fehlersuche mit zufälligen Tasten, vor jeder Version je Zone: `godot --headless --fixed-fps 60 --path . -s tests/zufallsspieler.gd -- 2 7 10` (Zone, Startwert, Minuten, dazu eine Lage wie `beginne_pruegelei`). Handlungen aus der Ich-Sicht aufnehmen: `--ort=zone1_parkplatz --moment=laufen --neigung=-70`
```bash
(Xvfb :7 -screen 0 1280x720x24 & echo $! > build/xvfb.pid) >/dev/null 2>&1
inwine() { env -i HOME="$HOME" DISPLAY=:7 WINEDEBUG=-all WINEDLLOVERRIDES='mscoree,mshtml=' PATH=/opt/wine-stable/bin:/usr/bin:/bin "$@"; }
inwine timeout 180 wine build/FistusFest.exe --windowed --audio-driver Dummy --resolution 640x360 -- --foto="Z:$PWD/build/wine.png" > build/wine.log 2>&1 < /dev/null
inwine wineserver -k; kill "$(cat build/xvfb.pid)"; ls -l build/wine.png
godot --headless --path . -s quellen/lizenz.gd -- build/LIZENZEN.txt && zip -9j build/FistusFest.zip build/FistusFest.exe build/LIZENZEN.txt quellen/Start_ohne_Grafikkarte.bat && zip -9 build/FistusFest.zip werte/*.cfg texte/deutsch.txt
```
**Testversion veröffentlichen:** In `project.godot` (`config/version`) und `export_presets.cfg` (`file_version`, `product_version`) dieselbe neue Versionsnummer eintragen, dort mit angehängtem `.0`, und auf `main` pushen. GitHub baut daraus die Windows-Version und legt sie mit Altershinweis als Release ab ([Ablauf](../.github/workflows/testversion.yml), [Begleittext](../.github/testversion.md)). Meilenstein 1 ist Version 0.1.0, Korrekturen dazu 0.1.1, 0.1.2 und so weiter. Tags von Hand zu pushen ist nicht nötig, sie entstehen mit dem Release.
```bash
gh api "repos/paulberger353/fistus-fest-game/actions/runs?head_sha=$(git rev-parse HEAD)" --jq '.workflow_runs[0] | .status, .conclusion'
gh api repos/paulberger353/fistus-fest-game/releases/latest --jq '.tag_name, .assets[].name'
```
Ein Bau dauert etwa anderthalb Minuten. Kommt bei der ersten Abfrage nichts, ist er noch nicht gestartet oder `project.godot` wurde nicht geändert. Fertig ist die Version erst, wenn die zweite Abfrage ihre Nummer zeigt. Der Begleittext wird nur beim Anlegen übernommen, die Testliste muss also vorher drinstehen.
Der Link bleibt immer gleich: [FistusFest.zip](https://github.com/paulberger353/fistus-fest-game/releases/latest/download/FistusFest.zip). Die EXE ist nicht signiert, Windows warnt beim ersten Start: „Weitere Informationen" → „Trotzdem ausführen".
