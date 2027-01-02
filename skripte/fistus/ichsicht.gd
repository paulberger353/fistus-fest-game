class_name IchSicht
extends SkeletonModifier3D
## Führt Arme, Hände und Trittbein von Fistus so, dass jede Handlung in der Ich-Sicht zu sehen ist.
##
## Die Clips aus der Bibliothek sind für den Blick von außen gemacht, aus den eigenen Augen liegen sie neben dem Bild.
## Deshalb stehen hier Bahnen für die Handgelenke, gemessen von der Kamera aus: x rechts, y hoch, z nach hinten, in Metern.
## Drehung in Grad: null heißt Finger nach vorn, Handfläche nach unten. Alles gilt für rechts, links wird gespiegelt.
## In jeder Bahn liegt der Treffer bei 0,4, gestreckt wird auf Dauer und Treffermoment der Handlung.

const TREFFER := 0.4
const DECKUNG := [Vector3(0.21, -0.25, -0.37), Vector3(32, 15, -50)]
const LOCKER := [Vector3(0.27, -0.35, -0.37), Vector3(2, -6, -66)]
## Schaut er an sich herunter, hängen die Arme neben dem Körper
const HAENGT := [Vector3(0.33, -0.72, 0.10), Vector3(-72, 0, -78)]
const HAELT := [Vector3(0.24, -0.29, -0.40), Vector3(8, 12, -80)]
const PACKT := [Vector3(0.17, -0.17, -0.46), Vector3(0, -8, -88)]

## Bahn je Handlung: „hand" schlägt zu, „andere" hält dagegen, „kamera" nickt mit: [Zeit, Drehung in Grad, Versatz].
## Am Schlüssel steht hinten, wie es zu ihm hin beschleunigt: über 1 langsam los und hart ankommen.
const BAHNEN := {
	"schnippen": {
		"hand": [[0.0], [0.18, Vector3(0.07, -0.13, -0.27), Vector3(48, 42, -60)], [0.28, Vector3(0.10, -0.10, -0.28), Vector3(66, 30, -50)], [0.4, Vector3(0.10, -0.08, -0.52), Vector3(6, 4, -30), 2.0], [0.6, Vector3(0.12, -0.10, -0.52), Vector3(-6, 0, -30)], [1.0]],
		"andere": [[0.0], [1.0]],
	},
	"schlag": {
		"hand": [[0.0], [0.2, Vector3(0.29, -0.21, -0.14), Vector3(10, 14, -80)], [0.4, Vector3(0.045, -0.10, -0.52), Vector3(3, 8, -6), 2.4], [0.52, Vector3(0.03, -0.11, -0.52), Vector3(2, 10, -2)], [1.0]],
		"andere": [[0.0], [0.4, Vector3(0.19, -0.20, -0.25), Vector3(40, 18, -55)], [1.0]],
		"kamera": [[0.0], [0.2, Vector3(0.5, -2, 0.5), Vector3(0, 0, 0.02)], [0.4, Vector3(-1.5, 3, -1.5), Vector3(0, 0, -0.06), 2.0], [1.0]],
	},
	"haken": {
		"hand": [[0.0], [0.3, Vector3(0.38, -0.36, -0.10), Vector3(-5, 25, -95)], [0.4, Vector3(0.06, -0.04, -0.46), Vector3(48, 50, -60), 2.4], [0.55, Vector3(-0.15, 0.07, -0.36), Vector3(62, 72, -50)], [1.0]],
		"andere": [[0.0], [0.4, Vector3(0.24, -0.24, -0.20), Vector3(35, 20, -55)], [1.0]],
		"kamera": [[0.0], [0.3, Vector3(-3, -7, 3), Vector3(0.03, -0.03, 0.05)], [0.4, Vector3(2, 6, -4), Vector3(-0.03, 0.02, -0.10), 2.0], [0.55, Vector3(3, 8, -5), Vector3(-0.04, 0.02, -0.08)], [1.0]],
	},
	"hieb": {
		"hand": [[0.0], [0.28, Vector3(0.27, 0.05, -0.18), Vector3(58, 0, -72)], [0.4, Vector3(0.05, -0.07, -0.49), Vector3(-30, 18, -72), 2.4], [0.55, Vector3(-0.06, -0.26, -0.44), Vector3(-62, 25, -70)], [1.0]],
		"andere": [[0.0], [0.4, Vector3(0.26, -0.26, -0.24), Vector3(30, 15, -55)], [1.0]],
		"kamera": [[0.0], [0.28, Vector3(3, -3, 2), Vector3(0, 0.01, 0.03)], [0.4, Vector3(-5, 3, -2), Vector3(0, -0.02, -0.08), 2.0], [1.0]],
	},
	"stich": {
		"hand": [[0.0], [0.28, Vector3(0.28, -0.20, -0.12), Vector3(-66, 14, -85)], [0.4, Vector3(0.05, -0.13, -0.52), Vector3(-74, 6, -85), 2.4], [0.52, Vector3(0.05, -0.15, -0.51), Vector3(-70, 6, -110)], [1.0]],
		"andere": [[0.0], [0.4, Vector3(0.20, -0.20, -0.30), Vector3(35, 15, -55)], [1.0]],
		"kamera": [[0.0], [0.28, Vector3(0, -3, 1), Vector3(0, 0, 0.03)], [0.4, Vector3(-2, 3, -1), Vector3(0, -0.01, -0.09), 2.0], [1.0]],
	},
	"wurf": {
		"hand": [[0.0], [0.26, Vector3(0.30, 0.10, -0.10), Vector3(68, 0, -72)], [0.4, Vector3(0.07, -0.03, -0.48), Vector3(-8, 10, -40), 2.2], [0.58, Vector3(-0.03, -0.24, -0.46), Vector3(-45, 12, -10)], [1.0]],
		"andere": [[0.0], [0.26, Vector3(0.14, -0.10, -0.44), Vector3(30, 5, -20)], [0.4, Vector3(0.28, -0.32, -0.26), Vector3(20, 15, -55)], [1.0]],
		"kamera": [[0.0], [0.26, Vector3(3, -4, 2), Vector3(0, 0, 0.04)], [0.4, Vector3(-4, 4, -2), Vector3(0, 0, -0.07), 2.0], [1.0]],
	},
	# Langes und Sperriges holt weit aus und fegt quer durchs Bild, die andere Hand führt mit
	"schwung": {
		"hand": [[0.0], [0.26, Vector3(0.42, -0.10, -0.20), Vector3(34, 38, -78)], [0.4, Vector3(0.04, -0.16, -0.48), Vector3(-34, 34, -52), 2.4], [0.56, Vector3(-0.20, -0.20, -0.38), Vector3(-46, 86, -40)], [1.0]],
		"andere": [[0.0], [0.26, Vector3(-0.10, -0.22, -0.34), Vector3(20, 30, -60)], [0.4, Vector3(0.10, -0.22, -0.42), Vector3(10, 10, -60), 2.0], [0.56, Vector3(0.24, -0.26, -0.32), Vector3(12, -10, -60)], [1.0]],
		"kamera": [[0.0], [0.26, Vector3(1, 7, 3), Vector3(-0.02, 0, 0.05)], [0.4, Vector3(-2, -5, -3), Vector3(0.03, -0.01, -0.09), 2.0], [0.56, Vector3(-2, -9, -4), Vector3(0.04, -0.02, -0.07)], [1.0]],
	},
	"kopfnuss": {
		"hand": [[0.0], [0.28, Vector3(0.17, -0.20, -0.50), Vector3(8, -12, -88)], [0.4, Vector3(0.18, -0.25, -0.22), Vector3(20, -10, -88), 2.0], [0.55, Vector3(0.18, -0.26, -0.24), Vector3(20, -10, -88)], [1.0]],
		"kamera": [[0.0], [0.28, Vector3(15, 0, 0), Vector3(0, 0.03, 0.11)], [0.4, Vector3(-21, 0, 0), Vector3(0, -0.08, -0.30), 2.6], [0.5, Vector3(-9, 0, 4), Vector3(0, -0.04, -0.12)], [0.62, Vector3(-12, 0, -2), Vector3(0, -0.05, -0.16)], [1.0]],
	},
	# Amoklauf: Beide Fäuste gehören dazu, jede Bahn füllt das Bild
	"schleudern": {
		"hand": [[0.0], [0.22, Vector3(0.16, -0.12, -0.52), Vector3(0, -8, -88), 1.6], [0.32, Vector3(0.24, 0.04, -0.30), Vector3(40, -8, -88)], [0.4, Vector3(0.10, 0.02, -0.56), Vector3(-10, 6, -70), 2.4], [0.56, Vector3(-0.02, -0.20, -0.50), Vector3(-45, 12, -30)], [1.0]],
		"kamera": [[0.0], [0.22, Vector3(-5, 0, 0), Vector3(0, -0.04, -0.06)], [0.32, Vector3(10, 0, 3), Vector3(0, 0.05, 0.10)], [0.4, Vector3(-9, 0, -4), Vector3(0, -0.03, -0.14), 2.4], [1.0]],
	},
	"stampfen": {
		"hand": [[0.0], [0.3, Vector3(0.24, 0.10, -0.34), Vector3(76, 12, -40)], [0.7, Vector3(0.26, 0.12, -0.34), Vector3(80, 12, -40)], [1.0, Vector3(0.22, -0.34, -0.40), Vector3(-30, 10, -60), 2.6]],
		"kamera": [[0.0], [0.3, Vector3(6, 0, 0), Vector3(0, 0.05, 0.03)], [0.7, Vector3(-12, 0, 0), Vector3(0, 0.02, 0)], [1.0, Vector3(-16, 0, 0), Vector3(0, -0.12, -0.04), 2.0]],
	},
	"bruellen": {
		"hand": [[0.0], [0.24, Vector3(0.12, -0.24, -0.30), Vector3(30, 30, -60)], [0.4, Vector3(0.44, -0.08, -0.40), Vector3(58, -24, -40), 2.2], [0.8, Vector3(0.46, -0.05, -0.40), Vector3(64, -26, -40)], [1.0]],
		"kamera": [[0.0], [0.24, Vector3(-9, 0, 0), Vector3(0, -0.05, 0.05)], [0.4, Vector3(7, 0, 0), Vector3(0, 0.02, -0.12), 2.4], [0.8, Vector3(5, 0, 0), Vector3(0, 0.02, -0.10)], [1.0]],
	},
	"schnaufen": {
		"hand": [[0.0], [0.2, Vector3(0.20, -0.50, -0.24), Vector3(-60, 10, -20)], [0.85, Vector3(0.20, -0.50, -0.24), Vector3(-60, 10, -20)], [1.0]],
		"kamera": [[0.0], [0.15, Vector3(-20, 0, 0), Vector3(0, -0.20, -0.06)], [0.35, Vector3(-13, 0, 1), Vector3(0, -0.14, -0.04)], [0.55, Vector3(-19, 0, -1), Vector3(0, -0.20, -0.06)], [0.75, Vector3(-12, 0, 1), Vector3(0, -0.12, -0.04)], [1.0]],
	},
	"tritt": {
		"hand": [[0.0], [0.4, Vector3(0.44, -0.18, -0.28), Vector3(20, -15, -70)], [0.6, Vector3(0.42, -0.2, -0.28), Vector3(20, -15, -70)], [1.0]],
		"kamera": [[0.0], [0.24, Vector3(-9, 0, 1), Vector3(0, 0, 0.02)], [0.4, Vector3(-12, 0, 2.5), Vector3(0, 0, 0.05)], [0.62, Vector3(-11, 0, 2), Vector3(0, 0, 0.04)], [1.0]],
	},
	"beleidigen": {
		"hand": [[0.0], [0.18, Vector3(0.14, -0.20, -0.36), Vector3(80, 0, 172)], [0.3, Vector3(0.12, -0.08, -0.47), Vector3(92, 0, 180), 1.8], [0.42, Vector3(0.12, -0.13, -0.43), Vector3(84, 0, 178)], [0.54, Vector3(0.12, -0.07, -0.48), Vector3(92, 0, 180), 1.8], [0.84, Vector3(0.12, -0.08, -0.47), Vector3(92, 0, 182)], [1.0]],
	},
	"schnorren": {
		"hand": [[0.0], [0.2, Vector3(0.13, -0.17, -0.44), Vector3(8, 0, 180)], [0.38, Vector3(0.11, -0.13, -0.50), Vector3(14, 0, 180)], [0.55, Vector3(0.13, -0.17, -0.44), Vector3(8, 0, 180)], [0.75, Vector3(0.11, -0.13, -0.50), Vector3(14, 0, 180)], [1.0]],
	},
	"lied": {
		"hand": [[0.0], [0.15, Vector3(0.40, -0.02, -0.42), Vector3(40, -30, 150)], [0.35, Vector3(0.42, -0.08, -0.40), Vector3(34, -34, 150)], [0.55, Vector3(0.40, 0.0, -0.42), Vector3(42, -30, 150)], [0.8, Vector3(0.42, -0.07, -0.40), Vector3(34, -34, 150)], [1.0]],
	},
	"drohen": {
		"hand": [[0.0], [0.15, Vector3(0.12, -0.04, -0.40), Vector3(62, 25, -60)], [0.28, Vector3(0.12, -0.14, -0.46), Vector3(35, 20, -55), 1.6], [0.41, Vector3(0.12, -0.03, -0.40), Vector3(62, 25, -60)], [0.54, Vector3(0.12, -0.14, -0.46), Vector3(35, 20, -55), 1.6], [0.7, Vector3(0.12, -0.04, -0.40), Vector3(62, 25, -60)], [1.0]],
	},
}

## Angriff -> Bahn. Fehlt einer, bleibt es bei der Haltung.
const BAHN_ZU := {"leicht": "schlag", "schwer": "haken", "flasche": "hieb", "dose": "hieb", "becher": "hieb", "splitter": "stich", "messer": "stich",
	"wurf": "wurf", "kopfnuss": "kopfnuss", "tritt": "tritt", "schnippen": "schnippen",
	"amok_schlag": "haken", "amok_schleudern": "schleudern", "amok_stampfen": "stampfen", "amok_bruellen": "bruellen", "schnaufen": "schnaufen",
	"huetchen": "hieb", "zwerg": "hieb", "loescher": "hieb", "fisch": "hieb", "pfanne": "hieb", "klappstuhl": "schwung", "barhocker": "schwung", "mopp": "schwung", "staender": "schwung", "gitarre": "schwung"}

var fistus: Fistus
## Zuschlag für die Kamera, holt Fistus in jedem Bild ab
var kamera_drehung := Vector3.ZERO
var kamera_versatz := Vector3.ZERO
## Trägheit der Hände beim Umsehen, von drehe() gefüttert
var schwung := Vector2.ZERO

var _seiten := {}
var _uhr := 0.0
var _an := ""
var _kamera_von := [Vector3.ZERO, Vector3.ZERO]
var _kamera_uhr := 1.0
var _tritt := 0.0
var _kampfhaltung := 0.0
var _beleidigung := 0
## Seitliches Taumeln beim Gehen, rein optisch: 0 bis 1, dazu der Ausschlag von -1 bis 1
var taumel := 0.0
var ausschlag := 0.0


func _ready() -> void:
	for s: String in ["Left", "Right"]:
		_seiten[s] = {"ort": Vector3(0.27 if s == "Right" else -0.27, -0.5, -0.3), "dreh": Quaternion(), "von_ort": Vector3.ZERO, "von_dreh": Quaternion(), "uhr": 1.0, "zustand": "", "form": ""}


func _process_modification_with_delta(delta: float) -> void:
	if fistus == null or not is_instance_valid(fistus) or not fistus.figur.ich_sicht or fistus.kamera == null:
		return
	var sk := get_skeleton()
	_uhr += delta
	schwung = schwung.lerp(Vector2.ZERO, 1.0 - exp(-delta * 9.0))
	_taumle(sk, delta)
	_haenge_koerper(sk)
	var h := fistus.handlung
	var name_: String = h.get("name", "")
	var zeit := _anteil(h)
	var will_kampf := Spiel.kampf.laeuft() or fistus.raserei_zeit > 0.0 or (BAHN_ZU.has(name_) and name_ != "schnippen") or fistus.angriffe.gehalten >= 0.0
	_kampfhaltung = 1.6 if will_kampf else maxf(_kampfhaltung - delta, 0.0)
	var schlagseite := _schlagseite(name_, h)
	for s: String in ["Left", "Right"]:
		var soll := _soll(s, name_, zeit, schlagseite)
		if fistus.konsum.laeuft and fistus.handlung == h and not h.is_empty():
			soll = _fuehrt_vor(s, soll)
		elif s == "Left" and soll[2] == "griff" and is_instance_valid(fistus.haende.schauding):
			soll[2] = Konsum.griff_zu(fistus.haende.schauding)[0]
		_fuehre(sk, s, soll, delta)
	_bewege_kamera(name_, zeit, schlagseite, delta)
	_tritt = move_toward(_tritt, 1.0 if name_ == "tritt" else 0.0, delta * 14.0)
	if _tritt > 0.0:
		_trete(sk, zeit if name_ == "tritt" else 1.0)


## Zeit in der Bahn: 0,4 ist der Treffer. Zwischen zwei Rechenschritten wird weitergezählt, damit es bei jeder Bildrate gleitet.
func _anteil(h: Dictionary) -> float:
	if h.is_empty():
		return 0.0
	var z: float = h.zeit + Engine.get_physics_interpolation_fraction() / Engine.physics_ticks_per_second
	var f := clampf(z / h.dauer, 0.0, 1.0)
	var m: float = h.moment / h.dauer
	if m >= 0.99:
		return f
	return f / m * TREFFER if f < m else TREFFER + (f - m) / (1.0 - m) * (1.0 - TREFFER)


func _schlagseite(name_: String, h: Dictionary) -> String:
	if name_ in ["flasche", "splitter", "dose", "becher", "wurf"] or Waffen.ist(name_):
		return "Left"
	return "Left" if h.get("links", false) else "Right"


## Ruhehaltung: [Ort, Drehung in Grad, Handform, wie weit sie dem Blick nach oben und unten folgt]
func _ruhe(s: String) -> Array:
	var haelt := fistus.figur.sache_in_hand(s) != null
	var weg := fistus.weg()
	var tempo := Vector2(fistus.velocity.x, fistus.velocity.z).length()
	var takt := sin(weg * PI / 0.75 + (0.0 if s == "Right" else PI))
	var schau := fistus.haende.schauding if s == "Left" and is_instance_valid(fistus.haende.schauding) else null
	var haltform: String = Konsum.griff_zu(schau)[0] if schau else "griff"
	var haelt_so: Array = Konsum.ruhe(schau) if schau else HAELT
	var a: Array = haelt_so if haelt else LOCKER
	var form := haltform if haelt else "locker"
	var folgt := 0.35 if haelt else 0.1
	if fistus.angriffe.gepackter or fistus.abgang.haelt():
		a = PACKT
		form = "griff"
		folgt = 0.5
	elif fistus.boden_zeit > 0.0:
		a = [Vector3(0.24, -0.06, -0.38), Vector3(70, 10, -20)]
		form = haltform if haelt else "offen"
		folgt = 1.0
	elif fistus.getroffen_zeit > 0.55 and not haelt:
		a = [Vector3(0.13, -0.12, -0.27), Vector3(66, 25, -40)]
		form = "faust"
		folgt = 0.8
	elif fistus.raserei_zeit > 0.0:
		# Die Fäuste stehen hoch und beben
		var w := _uhr * 23.0 + (0.0 if s == "Right" else PI)
		a = [Vector3(0.20 + sin(w * 1.7) * 0.007, -0.17 + sin(w) * 0.010, -0.38), Vector3(38 + sin(w) * 3.0, 18, -52)]
		form = "faust"
		folgt = 0.8
	elif Spiel.koerper.drang >= 100.0 and s == "Right":
		# Er kneift, die Hand presst gegen die Hose
		a = [Vector3(0.09, -0.72 + sin(_uhr * 15.0) * 0.012, 0.0), Vector3(-50, 40, -40)]
		folgt = 0.0
	elif _kampfhaltung > 0.0:
		a = [haelt_so[0] + Vector3(-0.02, 0.04, 0.02), haelt_so[1]] if haelt else DECKUNG
		form = haltform if haelt else "faust"
		folgt = 0.6
	elif tempo > 4.5:
		a = [Vector3(0.25, -0.27, -0.32), Vector3(30, 14, -78)] if not haelt else haelt_so
		form = form if haelt else "faust"
		folgt = 0.4
	var ort: Vector3 = a[0]
	var dreh: Vector3 = a[1]
	if a == LOCKER:
		var runter := smoothstep(deg_to_rad(18.0), deg_to_rad(48.0), -fistus.neigung)
		ort = ort.lerp(HAENGT[0], runter)
		dreh = dreh.lerp(HAENGT[1], runter)
	var atem := sin(_uhr * 1.9 + (0.0 if s == "Right" else 0.7))
	ort.y += atem * 0.005
	if tempo > 0.3 and fistus.is_on_floor() and fistus.raserei_zeit <= 0.0:
		var stark := remap(clampf(tempo, 0.0, 5.8), 0.0, 5.8, 0.012, 0.085) * (0.35 if haelt else 1.0)
		ort.z -= takt * stark
		ort.y += absf(takt) * stark * 0.25 + maxf(takt, 0.0) * stark * 0.35
		dreh.x += takt * stark * 150.0
	if s == "Right" and fistus.karte.anteil > 0.0:
		var k := fistus.karte.hand()
		var f := smoothstep(0.0, 0.6, fistus.karte.anteil)
		ort = ort.lerp(k[0], f)
		dreh = dreh.lerp(k[1], f)
		form = "griff"
		folgt = lerpf(folgt, 1.0, f)
	if Spiel.koerper.entzug > 0 or fistus.krampf_zeit > 0.0:
		var zittern := 0.012 if fistus.krampf_zeit > 0.0 else 0.0035
		ort += Vector3(sin(_uhr * 71.0), sin(_uhr * 83.0 + 1.0), sin(_uhr * 59.0)) * zittern
	return [ort, dreh, form, folgt]


## Wo Hand s jetzt hin soll, im Körperraum: [Ort, Drehung, Form, Name der Bahn]
func _soll(s: String, name_: String, zeit: float, schlagseite: String) -> Array:
	var ruhe := _ruhe(s)
	var bahn := ""
	var spur := []
	match name_:
		"pinkeln", "abschuetteln":
			return _pinkelt(s, name_)
		"konsumieren", "rauchen":
			pass
		"ausziehen":
			return _zieht(s, zeit, ruhe)
		"durchsuchen":
			if s == "Left" or fistus.angriffe.messer_zeit <= 0.0:
				return _wuehlt(s, zeit, ruhe)
		"hals":
			if s == "Right":
				return _zum_mund(s, zeit, ruhe)
		"greifen":
			if s == "Left":
				return _greift(s, zeit, ruhe)
		"beleidigen":
			bahn = "beleidigen" if _beleidigung % 3 != 2 else "drohen"
			if s == "Right":
				spur = BAHNEN[bahn].hand
		"schnorren", "lied":
			# Zum Schnorren hält er rechts die Hand auf, beim Lied breitet er beide Arme aus
			if s == "Right" or name_ == "lied" and fistus.figur.sache_in_hand(s) == null:
				bahn = name_
				spur = BAHNEN[name_].hand
		_:
			bahn = BAHN_ZU.get(name_, "")
			if not bahn.is_empty():
				spur = BAHNEN[bahn].hand if s == schlagseite else BAHNEN[bahn].get("andere", BAHNEN[bahn].hand)
	# Schlagtaste gehalten: am Ende des Ausholens stehen bleiben und zittern
	if name_.is_empty() and fistus.angriffe.holt_aus():
		var angriff: String = fistus.angriffe.schwerer_name()
		bahn = BAHN_ZU.get(angriff, "")
		schlagseite = _schlagseite(angriff, {})
		if not bahn.is_empty():
			spur = BAHNEN[bahn].hand if s == schlagseite else BAHNEN[bahn].get("andere", BAHNEN[bahn].hand)
			zeit = minf(fistus.angriffe.gehalten, 0.35) / 0.35 * 0.28 if s == schlagseite else 0.1
			bahn += "_ausholen"
	if spur.is_empty():
		return [_gespiegelt(ruhe[0], s, ruhe[3]), _drehung(ruhe[1], s, ruhe[3]), ruhe[2], ruhe[2] + str(ruhe[3])]
	var p := _auf_bahn(spur, zeit, ruhe)
	if bahn.ends_with("_ausholen"):
		p[0] += Vector3(sin(_uhr * 47.0), sin(_uhr * 61.0), 0) * 0.004 * minf(fistus.angriffe.gehalten, 1.0)
	return [_gespiegelt(p[0], s, p[2]), _drehung_q(p[1], s, p[2]), _form(bahn, s, zeit, ruhe[2]), bahn]


func _form(bahn: String, s: String, zeit: float, sonst: String) -> String:
	if bahn == "beleidigen" and zeit > 0.1 and zeit < 0.92:
		return "mittelfinger"
	if bahn in ["schnorren", "lied"] or bahn == "bruellen" and zeit > 0.3:
		return "offen"
	if bahn == "schleudern":
		return "griff" if zeit < TREFFER else "offen"
	if bahn == "schnaufen":
		return "locker"
	if bahn == "kopfnuss" and fistus.figur.sache_in_hand(s) == null:
		return "offen" if zeit < 0.2 else ("griff" if zeit < 0.6 else "faust")
	if bahn == "wurf" and s == "Left":
		return "griff" if zeit < TREFFER else "offen"
	if fistus.figur.sache_in_hand(s) != null:
		return "griff"
	return "faust" if not bahn.is_empty() else sonst


## Ort, Drehung und Blickfolge auf der Bahn. Schlüssel ohne Ort stehen für die Ruhehaltung.
func _auf_bahn(spur: Array, zeit: float, ruhe: Array) -> Array:
	var i := 0
	while i < spur.size() - 2 and zeit > spur[i + 1][0]:
		i += 1
	var a: Array = spur[i]
	var b: Array = spur[i + 1]
	var f := clampf(inverse_lerp(a[0], b[0], zeit), 0.0, 1.0)
	f = pow(f, b[3]) if b.size() > 3 else smoothstep(0.0, 1.0, f)
	var ruh_q := _q(ruhe[1])
	var ao: Vector3 = a[1] if a.size() > 1 else ruhe[0]
	var bo: Vector3 = b[1] if b.size() > 1 else ruhe[0]
	var aq := _q(a[2]) if a.size() > 1 else ruh_q
	var bq := _q(b[2]) if b.size() > 1 else ruh_q
	return [ao.lerp(bo, f), aq.slerp(bq, f), lerpf(1.0 if a.size() > 1 else float(ruhe[3]), 1.0 if b.size() > 1 else float(ruhe[3]), f)]


static func _q(grad: Vector3) -> Quaternion:
	return Quaternion.from_euler(grad * (PI / 180.0))


func _neigung(folgt: float) -> Basis:
	return Basis(Vector3.RIGHT, fistus.neigung * folgt)


func _gespiegelt(ort: Vector3, s: String, folgt: float) -> Vector3:
	return _neigung(folgt) * (ort if s == "Right" else Vector3(-ort.x, ort.y, ort.z))


func _drehung(grad: Vector3, s: String, folgt: float) -> Quaternion:
	return _drehung_q(_q(grad), s, folgt)


func _drehung_q(q: Quaternion, s: String, folgt: float) -> Quaternion:
	return _neigung(folgt).get_rotation_quaternion() * (q if s == "Right" else Quaternion(q.x, -q.y, -q.z, q.w))


## Beim Essen, Trinken und Rauchen folgt die Hand der Sache vor der Kamera (konsum.gd).
func _fuehrt_vor(s: String, sonst: Array) -> Array:
	var a := fistus.konsum.hand(s, fistus.konsum.anteil())
	if a.is_empty():
		return sonst
	var cam := fistus.sicht.global_transform.affine_inverse().basis * fistus.kamera.global_basis.orthonormalized()
	var t: Transform3D = Transform3D(cam, Vector3.ZERO) * (a[0] as Transform3D)
	return [(sonst[0] as Vector3).lerp(t.origin, a[2]), (sonst[1] as Quaternion).slerp(t.basis.get_rotation_quaternion(), a[2]), a[1] if a[2] > 0.25 or s == fistus.konsum.seite else sonst[2], "vor"]


# --- Handlungen mit eigenem Weg -------------------------------------------

## Rechts zielt vor der Hose, links stützt sich in die Seite.
func _pinkelt(s: String, name_: String) -> Array:
	var schuetteln := sin(_uhr * 38.0) * 0.022 if name_ == "abschuetteln" else 0.0
	if s == "Right":
		var wackel := Vector3(sin(_uhr * 2.3) * 0.008, sin(_uhr * 3.1) * 0.006 + schuetteln, 0)
		return [Vector3(0.105, -0.70, -0.07) + wackel, _q(Vector3(-20, 38, -62)), "griff", "pinkeln"]
	if fistus.figur.sache_in_hand(s) != null:
		return [_gespiegelt(HAELT[0], s, 0.3), _drehung(HAELT[1], s, 0.3), "griff", "pinkeln"]
	return [Vector3(-0.29, -0.62, 0.05), _drehung(Vector3(-35, 75, -25), s, 0.0), "locker", "pinkeln"]


## Zwei Finger in den Hals
func _zum_mund(s: String, zeit: float, ruhe: Array) -> Array:
	var am_mund := smoothstep(0.0, 0.2, zeit) * (1.0 - smoothstep(0.84, 1.0, zeit))
	var q := _q(ruhe[1]).slerp(_q(Vector3(38, 40, -62)), am_mund)
	var folgt := lerpf(ruhe[3], 1.0, am_mund)
	var ort := Vector3(0.13, -0.125, -0.25 + sin(zeit * PI) * 0.01)
	return [_gespiegelt((ruhe[0] as Vector3).lerp(ort, am_mund), s, folgt), _drehung_q(q, s, folgt), "griff" if fistus.figur.sache_in_hand(s) else "locker", "mund"]


## Die Hand geht wirklich zu dem Ding, das er nimmt.
func _greift(s: String, zeit: float, ruhe: Array) -> Array:
	var hin := smoothstep(0.0, 0.75, zeit)
	var ziel := fistus.haende.griffziel
	var ort := Vector3(-0.08, -0.22, -0.5)
	if ziel != Vector3.INF:
		ort = _koerperraum().affine_inverse() * ziel
		var schulter := Vector3(-0.19, -0.2, 0.1)
		ort = schulter + (ort - schulter).limit_length(0.72) - (ort - schulter).normalized() * 0.09
	var von := _gespiegelt(ruhe[0], s, ruhe[3])
	var richtung := (ort - von).normalized() if ort.distance_to(von) > 0.05 else Vector3.FORWARD
	var neig := asin(clampf(richtung.y, -0.95, 0.95))
	var q := Quaternion.from_euler(Vector3(neig * 0.8, atan2(-richtung.x, -richtung.z) * 0.5, deg_to_rad(65)))
	var p := von.lerp(ort, hin) + Vector3(0, sin(hin * PI) * 0.04, 0)
	return [p, _drehung(ruhe[1], s, ruhe[3]).slerp(q, minf(hin * 1.5, 1.0)), "offen" if zeit < 0.8 else "griff", "greifen"]


## Beide Hände packen den Bund und reißen ihn zu sich.
func _zieht(s: String, zeit: float, ruhe: Array) -> Array:
	var hin := smoothstep(0.0, 0.3, zeit)
	var ruck := smoothstep(0.42, 0.95, zeit)
	var aussen := 1.0 if s == "Right" else -1.0
	var schulter := Vector3(0, -0.12, 0)
	var bund := schulter + (_koerperraum().affine_inverse() * fistus.haende.griffziel - schulter).limit_length(0.6)
	var ort := bund.lerp(Vector3(0.0, -0.42, -0.36), ruck) + Vector3(aussen * 0.12, sin(_uhr * 34.0) * 0.012 * ruck, 0)
	var von := _gespiegelt(ruhe[0], s, ruhe[3])
	var q := _drehung(Vector3(-42 + ruck * 60.0, 6, -20), s, 0.0)
	return [von.lerp(ort, hin), _drehung(ruhe[1], s, ruhe[3]).slerp(q, hin), "griff" if hin > 0.8 or fistus.figur.sache_in_hand(s) else "offen", "ziehen"]


## Beide Hände fahren hinein und kramen abwechselnd herum.
func _wuehlt(s: String, zeit: float, ruhe: Array) -> Array:
	var drin := smoothstep(0.0, 0.22, zeit) * (1.0 - smoothstep(0.86, 1.0, zeit))
	var aussen := 1.0 if s == "Right" else -1.0
	var mitte := Vector3(0, -0.36, -0.42)
	if fistus.haende.griffziel != Vector3.INF:
		mitte = _koerperraum().affine_inverse() * fistus.haende.griffziel
		mitte = Vector3(0, -0.12, 0) + (mitte - Vector3(0, -0.12, 0)).limit_length(0.62)
	var takt := _uhr * 11.0 + (0.0 if s == "Right" else PI)
	var ort := mitte + Vector3(aussen * 0.085 + sin(takt * 0.5) * 0.035, maxf(sin(takt), -0.3) * 0.055, cos(takt) * 0.04)
	var von := _gespiegelt(ruhe[0], s, ruhe[3])
	var q := _drehung(Vector3(-48 + sin(takt) * 14.0, 10, -25), s, 0.0)
	return [von.lerp(ort, drin), _drehung(ruhe[1], s, ruhe[3]).slerp(q, drin), "griff" if fistus.figur.sache_in_hand(s) else "offen", "wuehlen"]


# --- Skelett --------------------------------------------------------------

## Ursprung in der Kamera, gedreht nur wie der Körper
func _koerperraum() -> Transform3D:
	return Transform3D(fistus.sicht.global_basis, fistus.kamera.global_position)


## Beim Gehen pendelt die Hüfte über das Standbein, der Oberkörper hält dagegen und die Knie geben zur Seite nach.
## Die Füße bleiben, wo der Clip sie hinsetzt. Richtung, Tempo und Ziel ändern sich dadurch nicht.
func _taumle(sk: Skeleton3D, delta: float) -> void:
	var tempo := Vector2(fistus.velocity.x, fistus.velocity.z).length()
	var geht := tempo > 0.4 and fistus.is_on_floor() and fistus.boden_zeit <= 0.0 and not fistus.ausweicht()
	taumel = move_toward(taumel, clampf(tempo / 3.6, 0.35, 1.15) if geht else 0.0, delta * 3.5)
	var p := fistus.weg() * TAU / 1.5
	# Ein zweiter, langsamerer Takt, damit kein Schritt wie der andere aussieht
	ausschlag = (sin(p) * 0.75 + sin(p * 0.31 + 1.3) * 0.45) * taumel * (1.0 + minf(Spiel.koerper.pegel, 100.0) / 160.0)
	if taumel <= 0.001:
		return
	var fuesse := {}
	for s: String in ["Left", "Right"]:
		fuesse[s] = sk.get_bone_global_pose(sk.find_bone(s + "Foot"))
	var huefte := sk.find_bone("Hips")
	var h := sk.get_bone_global_pose(huefte)
	# Am Skelett zeigt x nach links, z nach vorn
	var kipp := Basis(Vector3.BACK, deg_to_rad(7.0) * ausschlag) * Basis(Vector3.UP, deg_to_rad(8.0) * cos(p) * taumel)
	h = Transform3D(kipp * h.basis, h.origin + Vector3(-0.055 * ausschlag, -0.022 * taumel * (1.0 + cos(p * 2.0) * 0.5), 0))
	sk.set_bone_global_pose(huefte, h)
	for paar: Array in [["Spine", -6.0], ["Chest", -5.0]]:
		var b := sk.find_bone(paar[0])
		var g := sk.get_bone_global_pose(b)
		sk.set_bone_global_pose(b, Transform3D(Basis(Vector3.BACK, deg_to_rad(paar[1]) * ausschlag) * g.basis, g.origin))
	for s: String in ["Left", "Right"]:
		var aussen := 1.0 if s == "Left" else -1.0
		var last := maxf(sin(p) * -aussen, 0.0)
		var fuss: Transform3D = fuesse[s]
		_beuge(sk, s + "UpperLeg", s + "LowerLeg", s + "Foot", fuss.origin, Vector3(aussen * (0.12 + 0.55 * last * taumel) - ausschlag * 0.25, 0.0, 1.0), Vector3.FORWARD)
		sk.set_bone_global_pose(sk.find_bone(s + "Foot"), Transform3D(Basis(Vector3.BACK, deg_to_rad(5.0) * ausschlag) * fuss.basis, fuss.origin))


## Der Körper hängt unter dem Kopf, egal wie weit ein Clip ihn vorbeugt. Beim Blick nach unten beugt sich der Kopf vor, dann sind Bauch und Schuhe zu sehen.
func _haenge_koerper(sk: Skeleton3D) -> void:
	var hals := sk.global_transform * sk.get_bone_global_pose(sk.find_bone("Neck")).origin
	var lokal := fistus.sicht.global_transform.affine_inverse() * hals
	var runter := smoothstep(deg_to_rad(12.0), deg_to_rad(55.0), -fistus.neigung)
	var soll := lerpf(0.14, 0.25, runter)
	fistus.figur.position.x -= lokal.x - ausschlag * Werte.zahl("fistus", "kamera.taumeln_weite")
	fistus.figur.position.z += soll - lokal.z


func _fuehre(sk: Skeleton3D, s: String, soll: Array, delta: float) -> void:
	var z: Dictionary = _seiten[s]
	if z.zustand != soll[3]:
		z.zustand = soll[3]
		z.von_ort = z.ort
		z.von_dreh = z.dreh
		z.uhr = 0.0
	z.uhr = minf(z.uhr + delta / (0.07 if BAHNEN.has(soll[3]) else 0.2), 1.0)
	var f := smoothstep(0.0, 1.0, z.uhr)
	z.ort = (z.von_ort as Vector3).lerp(soll[0], f)
	z.dreh = (z.von_dreh as Quaternion).slerp(soll[1], f)
	if z.form != soll[2]:
		z.form = soll[2]
		fistus.figur.handform(s, soll[2])
	var traege := Vector3(schwung.x, schwung.y, 0) * 0.02
	var raum := sk.global_transform.affine_inverse() * _koerperraum()
	var ort: Vector3 = raum * (z.ort + traege)
	var dreh := raum.basis.orthonormalized() * Basis(z.dreh as Quaternion)
	var aussen := 1.0 if s == "Right" else -1.0
	# Über einem Liegenden hängen die Arme gerade herunter, sonst füllen sie das Bild
	var weit := 0.15 if z.zustand in ["ziehen", "wuehlen"] else 0.75
	var ellbogen := raum.basis * Vector3(aussen * weit, -1.0, 0.25)
	_beuge(sk, s + "UpperArm", s + "LowerArm", s + "Hand", ort, ellbogen, Vector3.BACK)
	var hand := sk.find_bone(s + "Hand")
	sk.set_bone_global_pose(hand, Transform3D(dreh * Figur.handlage(s).inverse() * sk.get_bone_global_rest(hand).basis.orthonormalized(), ort))


## Zwei Knochen bis zum Ziel. knick: wohin das Gelenk zeigt, beugt: wohin es sich in der Grundhaltung beugt.
func _beuge(sk: Skeleton3D, oben: String, unten: String, ende: String, ziel: Vector3, knick: Vector3, beugt: Vector3) -> void:
	var o := sk.find_bone(oben)
	var u := sk.find_bone(unten)
	var ro := sk.get_bone_global_rest(o)
	var ru := sk.get_bone_global_rest(u)
	var re := sk.get_bone_global_rest(sk.find_bone(ende))
	var a := ro.origin.distance_to(ru.origin)
	var b := ru.origin.distance_to(re.origin)
	var von := sk.get_bone_global_pose(o).origin
	var weit := von.distance_to(ziel)
	# Schulter und Hüfte gehen ein Stück mit, der Rest streckt den Arm
	var fehlt := clampf(weit - (a + b) * 0.97, 0.0, 0.14)
	von += (ziel - von).normalized() * fehlt
	weit = von.distance_to(ziel)
	var streck := maxf(weit / ((a + b) * 0.995), 1.0)
	a *= streck
	b *= streck
	var d := (ziel - von) / maxf(weit, 0.001)
	var laengs := clampf((a * a - b * b + weit * weit) / (2.0 * maxf(weit, 0.05)), -a, a)
	var quer := (knick - d * knick.dot(d)).normalized()
	var gelenk := von + d * laengs + quer * sqrt(maxf(a * a - laengs * laengs, 0.0))
	var d1 := (gelenk - von).normalized()
	var d2 := (ziel - gelenk).normalized()
	var ruhe := (ru.origin - ro.origin).normalized()
	var achse_ruhe := ruhe.cross(beugt).normalized()
	var achse := (-quer).cross(d).normalized() * -1.0
	_setze(sk, o, von, ruhe, achse_ruhe, d1, achse, streck, ro)
	_setze(sk, u, gelenk, (re.origin - ru.origin).normalized(), achse_ruhe, d2, achse, streck, ru)


func _setze(sk: Skeleton3D, knochen: int, ort: Vector3, d0: Vector3, n0: Vector3, d: Vector3, n: Vector3, streck: float, ruhe: Transform3D) -> void:
	n = (n - d * n.dot(d)).normalized()
	n0 = (n0 - d0 * n0.dot(d0)).normalized()
	var dreh := Basis(d, n, d.cross(n)) * Basis(d0, n0, d0.cross(n0)).transposed()
	sk.set_bone_global_pose(knochen, Transform3D(dreh * ruhe.basis.orthonormalized() * Basis.from_scale(Vector3(1, streck, 1)), ort))


## Das rechte Bein kommt hoch ins Bild: Knie anziehen, Sohle nach vorn stoßen, zurück.
func _trete(sk: Skeleton3D, zeit: float) -> void:
	var fuss := sk.find_bone("RightFoot")
	var clip := sk.get_bone_global_pose(fuss)
	var raum := sk.global_transform.affine_inverse() * _koerperraum()
	var unten := clip.origin
	var knie := raum * Vector3(0.13, -0.80, -0.22)
	var vorn := raum * (_neigung(0.25) * Vector3(0.09, -0.44, -0.80))
	var ort := unten
	var kipp := 0.0
	if zeit < 0.22:
		var f := smoothstep(0.0, 0.22, zeit)
		ort = unten.lerp(knie, f)
		kipp = f * 0.4
	elif zeit < 0.4:
		var f := pow((zeit - 0.22) / 0.18, 1.8)
		ort = knie.lerp(vorn, f)
		kipp = lerpf(0.4, 1.0, f)
	elif zeit < 0.56:
		ort = vorn
		kipp = 1.0
	elif zeit < 0.76:
		var f := smoothstep(0.56, 0.76, zeit)
		ort = vorn.lerp(knie, f)
		kipp = lerpf(1.0, 0.4, f)
	else:
		var f := smoothstep(0.76, 1.0, zeit)
		ort = knie.lerp(unten, f)
		kipp = 0.4 * (1.0 - f)
	ort = clip.origin.lerp(ort, _tritt)
	_beuge(sk, "RightUpperLeg", "RightLowerLeg", "RightFoot", ort, raum.basis * Vector3(0.15, 1.0, -0.6), Vector3.FORWARD)
	var ruhe := sk.get_bone_global_rest(fuss).basis.orthonormalized()
	var gekippt := raum.basis.orthonormalized() * Basis(Vector3.RIGHT, deg_to_rad(72.0) * kipp) * raum.basis.orthonormalized().inverse() * ruhe
	sk.set_bone_global_pose(fuss, Transform3D(clip.basis.orthonormalized().slerp(gekippt, _tritt), ort))


# --- Kamera ---------------------------------------------------------------

func _bewege_kamera(name_: String, zeit: float, schlagseite: String, delta: float) -> void:
	var dreh := Vector3.ZERO
	var ort := Vector3.ZERO
	var bahn: String = BAHN_ZU.get(name_, "")
	if BAHNEN.has(bahn) and BAHNEN[bahn].has("kamera"):
		var spur: Array = BAHNEN[bahn].kamera
		var i := 0
		while i < spur.size() - 2 and zeit > spur[i + 1][0]:
			i += 1
		var a: Array = spur[i]
		var b: Array = spur[i + 1]
		var f := clampf(inverse_lerp(a[0], b[0], zeit), 0.0, 1.0)
		f = pow(f, b[3]) if b.size() > 3 else smoothstep(0.0, 1.0, f)
		dreh = (a[1] if a.size() > 1 else Vector3.ZERO).lerp(b[1] if b.size() > 1 else Vector3.ZERO, f)
		ort = (a[2] if a.size() > 1 else Vector3.ZERO).lerp(b[2] if b.size() > 1 else Vector3.ZERO, f)
		if schlagseite == "Left":
			dreh *= Vector3(1, -1, -1)
			ort.x = -ort.x
	elif fistus.konsum.laeuft:
		var k := fistus.konsum.kopf(fistus.konsum.anteil())
		dreh = k[0]
		ort = k[1]
	elif name_ in ["pinkeln", "abschuetteln"]:
		dreh.x = -14.0 * clampf(1.0 + fistus.neigung / deg_to_rad(45.0), 0.0, 1.0)
	if _an != bahn + name_:
		_an = bahn + name_
		_kamera_von = [kamera_drehung, kamera_versatz]
		_kamera_uhr = 0.0
	_kamera_uhr = minf(_kamera_uhr + delta / (0.06 if not bahn.is_empty() else 0.3), 1.0)
	var g := smoothstep(0.0, 1.0, _kamera_uhr)
	kamera_drehung = (_kamera_von[0] as Vector3).lerp(dreh, g) + fistus.konsum.beben()
	kamera_versatz = (_kamera_von[1] as Vector3).lerp(ort, g)


## Jede dritte Beleidigung droht mit der Faust, sonst zeigt er den Finger.
func neue_beleidigung() -> void:
	_beleidigung += 1
