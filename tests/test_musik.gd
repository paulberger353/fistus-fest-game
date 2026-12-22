extends RefCounted
## Prüft die erzeugten Musikstücke: vollständig, richtige Länge, nicht stumm.

const LAENGEN := {
	"techno": 116.4, "techno_kampf": 106.7, "techno_schlaegerei": 102.4, "jazz": 83.5, "ingo": 82.3, "trip": 66.4,
	"suche": 13.3, "refrain": 13.3, "cancan": 60.0, "cancan_schleife": 48.0,
	"techno_rueckwaerts": 3.6, "jazz_rueckwaerts": 5.2, "ingo_rueckwaerts": 3.4,
}

var lauf: SceneTree


func test_laengen() -> void:
	for name: String in LAENGEN:
		var s: AudioStreamOggVorbis = load("res://musik/%s.ogg" % name)
		lauf.pruefe(s != null and absf(s.get_length() - LAENGEN[name]) < 0.1, "%s dauert %.1f s" % [name, LAENGEN[name]])


func test_stuecke_klingen() -> void:
	for name: String in LAENGEN:
		var w: AudioStreamPlayback = (load("res://musik/%s.ogg" % name) as AudioStream).instantiate_playback()
		w.start(1.0)
		var laut := 0.0
		for bild in w.mix_audio(1.0, 44100):
			laut = maxf(laut, absf(bild.x) + absf(bild.y))
		lauf.pruefe(laut > 0.05, "%s ist nicht stumm (%.2f)" % [name, laut])
