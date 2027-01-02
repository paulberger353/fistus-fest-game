extends RefCounted
## Prüft Geräusche und Stimmen: alle Fassungen da, nicht stumm, Schleifen ohne Knacken an der Naht.
## Gelesen wird die WAV-Datei selbst. Nach dem Import sind die Daten gepackt (QOA) und keine Klangwerte mehr.

const STIMMEN := 454
const SCHLEIFEN := {
	"kabeltrommel_rollt": 2.0, "zapfhahn": 2.0, "schaum_laeuft": 2.0, "pinkeln_boden": 2.0, "pinkeln_metall": 2.0,
	"pinkeln_wasser": 2.0, "pinkeln_figur": 2.0, "wut_kessel": 1.0, "box_knistert": 2.0, "feuer_lodert": 3.0,
	"feuerloescher": 2.0, "neon_brummt": 2.0, "motor_innen": 4.0, "umgebung_vorplatz": 20.0, "umgebung_club": 20.0,
	"umgebung_klo": 20.0, "umgebung_backstage": 20.0, "stimme/menge_pruegelei_1": 10.0, "stimme/menge_gemurmel_1": 10.0,
}

var lauf: SceneTree


## Die Tabellen in Kapitel 20 nennen je Geräusch die Zahl der Fassungen in Klammern
func test_geraeusche_vollstaendig() -> void:
	var text := FileAccess.get_file_as_string("res://docs/PFLICHTENHEFT.md")
	var kapitel := text.get_slice("\n### Geräusche\n", 1).get_slice("\n## 21.", 0)
	var suche := RegEx.create_from_string("`([a-z_]+)` \\((\\d+)\\)")
	var namen := 0
	for zeile in kapitel.split("\n"):
		if not zeile.begins_with("| `"):
			continue
		for treffer in suche.search_all(zeile.get_slice("|", 1)):
			namen += 1
			var zahl := treffer.get_string(2).to_int()
			for nr in range(1, zahl + 1):
				var pfad := "res://ton/" + treffer.get_string(1) + ("_%d" % nr if zahl > 1 else "")
				lauf.pruefe(ResourceLoader.exists(pfad + ".wav") or ResourceLoader.exists(pfad + ".ogg"), pfad + " gibt es")
	lauf.pruefe(namen > 100, "%d Geräusche in Kapitel 20 gefunden" % namen)


func test_stimmen_klingen() -> void:
	var zahl := 0
	for d in DirAccess.get_files_at("res://ton/stimme"):
		if d.get_extension() == "wav":
			zahl += 1
			var laut := _spitze(_roh("stimme/" + d.get_basename()))
			if laut < 0.5:
				lauf.pruefe(false, "%s ist zu leise (%.2f)" % [d, laut])
	lauf.pruefe(zahl == STIMMEN, "%d Stimmdateien" % zahl)


func test_zerstoerbares_klingt() -> void:
	for nummer in range(1, 5):
		var z := await Zonenlauf.neu(lauf, nummer)
		for d: Node in lauf.get_nodes_in_group("zerstoerbar"):
			if d is Zerstoerbar:
				lauf.pruefe(Ton._fassungen.has(d.klang) or Ton._dateien.has(d.klang), "Zone %d, %s: Geräusch „%s“ gibt es" % [nummer, d.kennung, d.klang])
		await Zonenlauf.weg(z, lauf)


func test_schleifen() -> void:
	for name: String in SCHLEIFEN:
		var s := _roh(name)
		var d := s.data
		lauf.pruefe(absf(s.get_length() - SCHLEIFEN[name]) < 0.01, "%s dauert %.0f s" % [name, SCHLEIFEN[name]])
		var sprung := absf(_wert(d, 0) - _wert(d, d.size() / 2 - 1))
		var ueblich := 0.0  # größter Schritt zwischen zwei Werten in der ersten Sekunde
		for i in 44099:
			ueblich = maxf(ueblich, absf(_wert(d, i + 1) - _wert(d, i)))
		lauf.pruefe(sprung <= ueblich, "%s knackt nicht an der Naht (%.2f, sonst %.2f)" % [name, sprung, ueblich])


func _roh(name: String) -> AudioStreamWAV:
	return AudioStreamWAV.load_from_file(ProjectSettings.globalize_path("res://ton/%s.wav" % name), {"compress/mode": 0})


func _wert(d: PackedByteArray, i: int) -> float:
	return d.decode_s16(i * 2) / 32768.0


func _spitze(s: AudioStreamWAV) -> float:
	var laut := 0.0
	var d := s.data
	for i in range(0, d.size() / 2, 7):
		laut = maxf(laut, absf(_wert(d, i)))
	return laut
