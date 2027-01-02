class_name Buehneneingang
extends Benutzbar
## Aufgang zur Bühne im Lager: Portal mit Laufteppich, Vorhang und Lauflicht, dahinter ein kleiner Platz.
## Durch den Vorhang kommt man immer. Seine Falten weichen jedem aus, der hindurchgeht, und fallen weich zurück.
## Vor der Freigabe endet der Weg an einem Gitter mit Kordel, von dort sieht man auf die Bühne (backstage_durchblick.gd).
## Danach leuchtet das Portal, Pfeile laufen darauf zu, das Gitter steht offen. Benutzen lässt er sich über die ganze Öffnung,
## bis ans Gitter laufen reicht auch. Dann geht Fistus hinaus, und das Licht verschluckt ihn.

const ROT := Color("#a01830")
const DUNKELROT := Color("#5a0e1e")
const GOLDEN := Color("#e0a838")
const RAHMEN := Color("#2a2434")
## Halbe Breite der Öffnung, Höhe des Absatzes und Oberkante, in Metern
const HALB := 1.5
const ABSATZ := 0.75
const OBERKANTE := 3.55
## So tief ragt der Absatz in den Raum, davor liegen zwei Stufen
const TIEF := 1.0
const STUFE := 0.45
## Der Platz dahinter: So weit reicht er hinter die Wand, dort steht das Gitter, und hier hängt der Stoff (gebaut, z)
const PLATZ := 1.9
const GITTER := -1.14
const STOFF := 0.86
const DAUER := 2.3
## Wie weit der Vorhang zugezogen ist: gesperrt, frei und beim Eintreten
const ZU := 1.0
const SPALT := 0.62
const AUF := 0.16
const FALTEN := 22
## So viel Platz schafft sich, wer hindurchgeht, nach jeder Seite, und so nah muss er dafür sein
const LUECKE := 0.46
const NAH := 1.0
## In diesem Umkreis wird der Durchblick geladen, etwas weiter weg wieder entfernt
const LADEN := 7.0
const LADEN_FREI := 13.0
## Ab hier geht es nach der Freigabe hinaus, gemessen ab dem Ursprung
const HINAUS := 1.35
const LAUFLICHT := 0.28

var _zone: Zone
var _falten: Array[MultiMesh] = []
## Wo jede Falte gerade hängt, quer zur Öffnung
var _faltenorte := PackedFloat32Array()
## Pendel je Falte: Ausschlag und Tempo
var _winkel := PackedFloat32Array()
var _tempo := PackedFloat32Array()
## Wer den Stoff gerade beiseite schiebt: Platz 0 ist Fistus, 1 der Nächste. seite, schub, tempo
var _schieber := [{"seite": 0.0, "schub": 0.0}, {"seite": 0.0, "schub": 0.0}]
var _vorher := {}
var _fluegel: Array[Node3D] = []
var _kordel: Node3D
var _sperre: StaticBody3D
var _schrift: Node3D
var _durchblick: BackstageDurchblick
var _schwall: OmniLight3D
## 0 vor dem Vorhang, 1 dahinter: So weit sind Licht und Musik zu ihm geschwappt
var _drin := 0.0
var _seite := -1.0
var _war_drin := false
var _birnen: Array[Node3D] = []
var _pfeile: Array[Node3D] = []
var _licht: OmniLight3D
var _weiss: ColorRect
var _uhr := 0.0
var _zug := ZU
## Sekunden seit dem Eintreten, vorher negativ
var _geht := -1.0
var _von := Vector3.ZERO


## Der Ursprung liegt vorn auf dem Absatz in der Mitte, gebaut wird von der Wand aus in den Raum
static func neuer(z: Zone, wand: Vector3) -> Buehneneingang:
	var b := Buehneneingang.new()
	b.wort = Texte.text("wort.buehne")
	b.position = wand + Vector3(-TIEF, 1.3, 0)
	b._zone = z
	b.benutzt.connect(b.tritt_ein)
	z.bau.sperre(wand + Vector3(-TIEF / 2.0, 0, 0), Vector3(TIEF, ABSATZ, HALB * 2.0 + 0.7))
	for i in 2:
		z.bau.sperre(wand + Vector3(-TIEF - STUFE * (1.5 - i), 0, 0), Vector3(STUFE, 0.25 * (i + 1), HALB * 2.0 + 0.4))
	for s: float in [-1.0, 1.0]:
		z.bau.sperre(wand + Vector3((PLATZ - TIEF) / 2.0, 0, s * (HALB + 0.17)), Vector3(TIEF + PLATZ, OBERKANTE, 0.34))
	z.bau.sperre(wand + Vector3(PLATZ / 2.0, 0, 0), Vector3(PLATZ, ABSATZ, HALB * 2.0 + 0.6))
	# Auch wer springt, bleibt davor
	b._sperre = z.bau.sperre(wand + Vector3(-GITTER, ABSATZ, 0), Vector3(0.14, OBERKANTE - ABSATZ, HALB * 2.0 + 0.6))
	return b


func _ready() -> void:
	super()
	var bau := Node3D.new()
	bau.position = Vector3(TIEF, -1.3, 0)
	bau.rotation.y = -PI / 2.0
	add_child(bau)
	BackstageRaum.baue(bau, "buehneneingang", 71, _portal)
	BackstageRaum.baue(bau, "buehneneingang_platz", 75, _platz, false)
	_schrift = Node3D.new()
	bau.add_child(_schrift)
	Kulisse.haenge_an(_schrift, Kulisse.hole("buehneneingang_schrift", 76, _leuchtschrift))
	for i in 2:
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = Kulisse.hole("buehneneingang_falte_%d" % i, 72 + i * 11, _falte.bind(ROT if i else DUNKELROT.lightened(0.1))).matt
		mm.instance_count = FALTEN / 2
		var mi := MultiMeshInstance3D.new()
		mi.multimesh = mm
		mi.material_override = Materialien.hole("Kulisse")
		mi.custom_aabb = AABB(Vector3(-HALB - 0.1, ABSATZ, STOFF - 0.6), Vector3(HALB * 2.0 + 0.2, OBERKANTE - ABSATZ, 1.2))
		bau.add_child(mi)
		_falten.append(mm)
	_winkel.resize(FALTEN)
	_faltenorte.resize(FALTEN)
	_tempo.resize(FALTEN)
	for s: float in [-1.0, 1.0]:
		var n := Node3D.new()
		n.position = Vector3(s * 0.86, ABSATZ, GITTER)
		bau.add_child(n)
		n.scale.x = -s
		Kulisse.haenge_an(n, Kulisse.hole("buehneneingang_gitter", 77, _gitter))
		_fluegel.append(n)
	_kordel = Node3D.new()
	bau.add_child(_kordel)
	Kulisse.haenge_an(_kordel, Kulisse.hole("buehneneingang_kordel", 78, _kordel_und_schild))
	_haenge_schild()
	_schwall = OmniLight3D.new()
	_schwall.position = Vector3(0, 2.5, -1.5)
	_schwall.omni_range = 5.5
	_schwall.omni_attenuation = 1.4
	_schwall.light_specular = 0.2
	bau.add_child(_schwall)
	for i in 2:
		var n := Node3D.new()
		bau.add_child(n)
		Kulisse.haenge_an(n, Kulisse.hole("buehneneingang_birnen_%d" % i, 73, _lichter.bind(i)))
		_birnen.append(n)
	for i in 3:
		var n := Node3D.new()
		n.position = Vector3(0, 0.02, TIEF + STUFE * 2.0 + 1.95 - i * 0.62)
		bau.add_child(n)
		Kulisse.haenge_an(n, Kulisse.hole("buehneneingang_pfeil", 74, _pfeil))
		_pfeile.append(n)
	_licht = OmniLight3D.new()
	_licht.position = Vector3(0, 2.3, 1.5)
	_licht.light_color = Color("#ffb8f0")
	_licht.omni_range = 6.5
	_licht.light_energy = 0.6
	bau.add_child(_licht)
	_zeige()


## Getroffen wird die ganze Öffnung, nicht nur ihre Mitte. Sie zählt schon von der untersten Stufe an
func griffpunkt() -> Vector3:
	return global_position + Vector3(-STUFE * 2.0, 0.2, 0)


func blickpunkt(auge: Vector3, blick: Vector3) -> Vector3:
	var vorn := minf(maxf(auge.x + 0.2, global_position.x - STUFE * 2.0), global_position.x)
	var ort := global_position
	if blick.x > 0.05:
		ort = auge + blick * maxf((vorn - auge.x) / blick.x, 0.0)
	ort.x = vorn
	ort.y = clampf(ort.y, ABSATZ + 0.1, OBERKANTE)
	ort.z = clampf(ort.z, global_position.z - HALB, global_position.z + HALB)
	return ort


func hinweis(fistus: Node3D) -> String:
	return "" if _geht >= 0.0 else super(fistus)


func tritt_ein() -> void:
	if _geht >= 0.0:
		return
	_geht = 0.0
	var f := Spiel.fistus
	f.brich_ab()
	_von = f.global_position
	Ton.spiele("streifenvorhang", global_position)
	Ton.spiele("menge_groelen", global_position + Vector3(1, 0.6, 0), "stimmen", "Stimmen")
	var ebene := CanvasLayer.new()
	ebene.layer = 60
	add_child(ebene)
	_weiss = ColorRect.new()
	_weiss.color = Color(1.0, 0.93, 1.0, 0.0)
	_weiss.set_anchors_preset(Control.PRESET_FULL_RECT)
	_weiss.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ebene.add_child(_weiss)


func _physics_process(delta: float) -> void:
	var f := Spiel.fistus
	if f == null:
		return
	if _geht < 0.0:
		# Wer hinter dem Vorhang auf die offene Absperrung zuläuft, meint es ernst
		var weg := f.global_position - global_position
		if aktiv and f.ist_frei() and weg.x > HINAUS and absf(weg.z) < HALB and weg.y < 0.5:
			tritt_ein()
		return
	_geht += delta
	f.wehrlos_zeit = 1.0
	f.schutz_zeit = 1.0
	f.velocity = Vector3.ZERO
	f.global_position = _weg(_geht / DAUER)
	var ziel := lerp_angle(f.rotation.y, -PI / 2.0, minf(delta * 5.0, 1.0))
	f.rotation.y = ziel
	f.neigung = lerpf(f.neigung, 0.06, minf(delta * 5.0, 1.0))
	if _geht >= DAUER:
		_zone.gehe_auf_die_buehne()


## Erst vor die unterste Stufe, dann Tritt für Tritt hinauf und hinein
func _weg(t: float) -> Vector3:
	var fuss := Vector3(global_position.x - STUFE * 2.0 - 0.25, 0.02, global_position.z)
	var oben := Vector3(global_position.x - 0.1, ABSATZ + 0.02, global_position.z)
	var drin := Vector3(global_position.x + TIEF - GITTER + 0.1, ABSATZ + 0.02, global_position.z)
	if _von.y > ABSATZ - 0.2:
		return _von.lerp(drin, smoothstep(0.0, 1.0, t))
	if t < 0.22:
		return _von.lerp(fuss, smoothstep(0.0, 0.22, t))
	if t < 0.55:
		var s := (t - 0.22) / 0.33
		var o := fuss.lerp(oben, s)
		o.y = 0.02 + 0.25 * (floorf(s * 3.0) + smoothstep(0.0, 0.6, fposmod(s * 3.0, 1.0)) if s < 1.0 else 3.0)
		return o
	return oben.lerp(drin, (t - 0.55) / 0.45)


func _process(delta: float) -> void:
	_uhr += delta
	_zug = lerpf(_zug, AUF if _geht >= 0.0 else (SPALT if aktiv else ZU), minf(delta * (4.5 if _geht >= 0.0 else 1.6), 1.0))
	if is_instance_valid(_sperre) and aktiv:
		_sperre.queue_free()
	_lade()
	_schiebe(delta)
	_schwappe(delta)
	_zeige()


## Den Durchblick gibt es nur in der Nähe
func _lade() -> void:
	var f := Spiel.fistus
	if f == null:
		return
	var weit := f.global_position.distance_to(global_position)
	var ab := LADEN_FREI if aktiv else LADEN
	if weit < ab + 4.0:
		BackstageDurchblick.hole_vor()
	if weit < ab and _durchblick == null and BackstageDurchblick.bereit() and BackstagePlan.raum_bei(f.global_position) == "lager":
		_durchblick = BackstageDurchblick.new()
		_zone.add_child(_durchblick)
	elif weit > ab + 2.5 and _durchblick:
		_durchblick.queue_free()
		_durchblick = null


## Lage in Baukoordinaten: x zur Seite, z in den Raum, der Stoff hängt bei STOFF
func _lokal(ort: Vector3) -> Vector3:
	return Vector3(ort.z - global_position.z, ort.y - global_position.y + 1.3, global_position.x + TIEF - ort.x)


## Wer nah am Stoff ist, drückt die Falten auseinander, und sie schwingen ihm nach
func _schiebe(delta: float) -> void:
	var leute := [Spiel.fistus, null]
	var nah := NAH
	for k: Node3D in get_tree().get_nodes_in_group("figuren"):
		var o := _lokal(k.global_position)
		if k != Spiel.fistus and absf(o.z - STOFF) < nah and absf(o.x) < HALB and o.y > 0.3:
			nah = absf(o.z - STOFF)
			leute[1] = k
	for i in 2:
		var s: Dictionary = _schieber[i]
		var soll := 0.0
		if leute[i] != null and is_instance_valid(leute[i]):
			var o := _lokal(leute[i].global_position)
			var id: int = leute[i].get_instance_id()
			var zieht: float = clampf((o.z - _vorher.get(id, o).z) / maxf(delta, 0.001), -4.0, 4.0)
			_vorher[id] = o
			if absf(o.x) < HALB + 0.1 and o.y > 0.3:
				soll = smoothstep(NAH, 0.55, absf(o.z - STOFF))
				if soll > 0.0:
					s.seite = clampf(o.x, -HALB + 0.35, HALB - 0.35) if s.schub < 0.05 else lerpf(s.seite, clampf(o.x, -HALB + 0.35, HALB - 0.35), minf(delta * 12.0, 1.0))
				for j in FALTEN:
					var d := absf(_ruhelage(j) - o.x)
					_tempo[j] += zieht * soll * exp(-d * d * 5.0) * delta * 9.0
			if i == 0:
				_fistus_im_stoff(o)
		s.schub = move_toward(s.schub, soll, delta * (8.0 if soll > s.schub else 1.5))
	for j in FALTEN:
		_tempo[j] += (-_winkel[j] * 26.0 - _tempo[j] * 2.6) * delta
		_winkel[j] = clampf(_winkel[j] + _tempo[j] * delta, -0.34, 0.34)


## Beide Hände teilen den Stoff, sobald er davorsteht
func _fistus_im_stoff(o: Vector3) -> void:
	var seite := signf(o.z - STOFF)
	if _geht < 0.0 and absf(o.x) < HALB and o.y > 0.3 and absf(o.z - STOFF) < 0.8 and seite != 0.0:
		var f := Spiel.fistus
		var weg := Vector3(-f.velocity.x, 0, 0).x
		if weg * seite < -0.4 and f.ist_frei() and _schieber[0].schub < 0.5:
			f.figur.spiele("benutzen", 0.95, "arme")
			f.beginne("lied", 0.8, 1.0, Callable(), 0.8)
			Ton.spiele("streifenvorhang", f.global_position)
	if absf(o.x) < HALB and o.y > 0.3 and seite != _seite and seite != 0.0:
		_seite = seite
		if seite < 0.0 and not _war_drin:
			_war_drin = true
			Ton.spiele("menge_groelen", global_position + Vector3(4, 0.6, -3), "stimmen", "Stimmen")


## Licht und Techno kommen durch den Spalt und füllen den Platz
func _schwappe(delta: float) -> void:
	var f := Spiel.fistus
	if f == null:
		return
	var o := _lokal(f.global_position)
	var offen: float = _schieber[0].schub if absf(o.x) < HALB and o.y > 0.3 else 0.0
	var soll := 1.0 if absf(o.x) < HALB + 0.2 and o.y > 0.3 and o.z < STOFF - 0.1 else offen * 0.55
	if _geht >= 0.0:
		soll = 1.0
	_drin = move_toward(_drin, soll, delta * 1.9)
	_setze_wand(_drin)
	var takt := 0.75 + 0.25 * absf(sin(_uhr * 6.6))
	_schwall.light_color = Color("#ff9ae0").lerp(Color("#8a9aff"), 0.5 + 0.5 * sin(_uhr * 1.3))
	_schwall.light_energy = ((1.0 if _durchblick else 0.0) * maxf(maxf(_drin, _schieber[1].schub * 0.6), 0.35 if aktiv else 0.0)) * 2.6 * takt


## Der dumpfe Techno hinter der Wand wird offener und lauter
func _setze_wand(anteil: float) -> void:
	var bus := AudioServer.get_bus_index("Wand")
	if bus < 0:
		return
	var zu := Werte.zahl("ton", "raum.backstage")
	AudioServer.get_bus_effect(bus, 0).cutoff_hz = exp(lerpf(log(zu), log(6500.0), smoothstep(0.0, 1.0, anteil)))
	AudioServer.set_bus_volume_db(bus, 7.0 * anteil)


func _exit_tree() -> void:
	_setze_wand(0.0)


func _ruhelage(j: int) -> float:
	var x := -HALB + (j + 0.5) * HALB * 2.0 / FALTEN
	return signf(x) * (HALB - (HALB - absf(x)) * _zug)


## Falten stehen in ihrer Ruhelage, jeder Schieber drückt sie von sich weg und zum Rand hin zusammen
func _setze_falten() -> void:
	var orte := PackedFloat32Array()
	for j in FALTEN + 1:
		# Ränder der Falten, damit ihre Breite folgt
		var x := -HALB + j * HALB * 2.0 / FALTEN
		x = signf(x) * (HALB - (HALB - absf(x)) * _zug) if j != FALTEN / 2 else 0.0
		orte.append(x)
	for j in FALTEN:
		var links := orte[j]
		var rechts := orte[j + 1]
		# Die beiden mittleren Falten enden am Spalt
		if j == FALTEN / 2 - 1:
			rechts = -HALB + HALB * _zug
		elif j == FALTEN / 2:
			links = HALB - HALB * _zug
		var m := (links + rechts) / 2.0
		var breit := rechts - links
		for s: Dictionary in _schieber:
			if s.schub <= 0.001:
				continue
			var d := 1.0 if m >= s.seite else -1.0
			var rand_: float = maxf(HALB - s.seite * d, 0.1)
			var w := minf(LUECKE * s.schub, rand_ - 0.12)
			var f := (rand_ - w) / rand_
			m = s.seite + d * (w + absf(m - s.seite) * f)
			breit *= f
		var eng := clampf(breit / (HALB * 2.0 / FALTEN), 0.12, 1.0)
		var schwung := _winkel[j] + sin(_uhr * 1.5 + j * 0.7) * 0.008 + sin(_uhr * 0.6 + j * 0.23) * 0.006
		var b := Basis(Vector3.RIGHT, -schwung) * Basis(Vector3.UP, sin(j * 2.7) * 0.12 * (1.0 - eng)).scaled(Vector3(eng, 1.0, minf(1.0 / sqrt(eng), 2.0)))
		_faltenorte[j] = m
		_falten[j % 2].set_instance_transform(j / 2, Transform3D(b, Vector3(m, OBERKANTE - 0.05, STOFF)))


func _zeige() -> void:
	_setze_falten()
	var takt := int(_uhr / LAUFLICHT)
	for i in 2:
		_birnen[i].visible = aktiv and takt % 2 == i
	for i in 3:
		_pfeile[i].visible = aktiv and _geht < 0.0 and takt % 4 >= i
	_schrift.visible = aktiv
	_kordel.visible = not aktiv
	for i in 2:
		var s := 1.0 if i == 0 else -1.0
		_fluegel[i].rotation.y = lerp_angle(_fluegel[i].rotation.y, s * deg_to_rad(82.0) if aktiv else 0.0, 0.08)
	_licht.light_energy = (0.22 if not aktiv else 2.2 + sin(_uhr * 3.0) * 0.4) + maxf(_geht, 0.0) * 4.0
	if _weiss:
		_weiss.color.a = smoothstep(DAUER * 0.6, DAUER * 0.97, _geht)


# --- Netze: Wand bei z 0, x zur Seite, z in den Raum ------------------------

static func _portal(k: Kulisse) -> void:
	var breit := HALB * 2.0
	# Absatz und zwei Stufen mit Warnkante
	k.quader(Vector3(0, 0, TIEF / 2.0), Vector3(breit + 0.7, ABSATZ, TIEF), Color("#4a4450"))
	for i in 2:
		k.quader(Vector3(0, 0, TIEF + STUFE * (1.5 - i)), Vector3(breit + 0.4, 0.25 * (i + 1), STUFE), Color("#57505e"))
	for i in 3:
		for j in 28:
			var x := -1.62 + j * 0.12
			if absf(x) > 0.96:
				k.kasten(Vector3(x, 0.25 * (i + 1) - 0.034, TIEF + STUFE * (2 - i) + 0.004), Vector3(0.11, 0.07, 0.012), GOLDEN if j % 2 else Color("#1c1a20"))
	# Laufteppich mit goldenem Saum, vom Vorhang bis in den Raum
	k.belag = Kulisse.STOFF
	for i in 3:
		var h := 0.25 * (i + 1)
		var vorn := TIEF + STUFE * (2 - i)
		var tiefe := STUFE if i < 2 else TIEF
		k.kasten(Vector3(0, h + 0.008, vorn - tiefe / 2.0), Vector3(1.8, 0.016, tiefe), ROT)
		k.kasten(Vector3(0, h - 0.117, vorn + 0.009), Vector3(1.8, 0.26, 0.016), ROT.darkened(0.16))
		for s: float in [-0.82, 0.82]:
			k.kasten(Vector3(s, h + 0.018, vorn - tiefe / 2.0), Vector3(0.07, 0.006, tiefe), GOLDEN)
			k.kasten(Vector3(s, h - 0.117, vorn + 0.019), Vector3(0.07, 0.26, 0.004), GOLDEN)
	k.kasten(Vector3(0, 0.008, TIEF + STUFE * 2.0 + 1.1), Vector3(1.8, 0.014, 2.2), ROT)
	for s: float in [-0.82, 0.82]:
		k.kasten(Vector3(s, 0.017, TIEF + STUFE * 2.0 + 1.1), Vector3(0.07, 0.004, 2.2), GOLDEN)
	k.belag = -1
	# Pfeiler und Sturz
	for s: float in [-1.0, 1.0]:
		k.quader(Vector3(s * (HALB + 0.17), ABSATZ, TIEF / 2.0), Vector3(0.34, OBERKANTE - ABSATZ, TIEF), RAHMEN, 0.02)
		k.quader(Vector3(s * (HALB + 0.17), 0, TIEF / 2.0 + 0.02), Vector3(0.44, 0.9, TIEF + 0.04), RAHMEN.lightened(0.08), 0.02)
		k.quader(Vector3(s * (HALB + 0.17), OBERKANTE - 0.16, TIEF / 2.0 + 0.02), Vector3(0.44, 0.16, TIEF + 0.06), GOLDEN.darkened(0.25), 0.02)
		# Pfosten vor der untersten Stufe, das Seil daran ist das Geländer
		var unten := Vector3(s * 1.62, 0, TIEF + STUFE * 2.0 + 0.1)
		k.walze(unten, 0.13, 0.03, GOLDEN.darkened(0.2), 10)
		k.walze(unten, 0.022, 0.95, GOLDEN, 7)
		k.kugel(unten + Vector3.UP * 0.97, 0.045, GOLDEN, 7)
		var vorher := unten + Vector3.UP * 0.88
		var oben := Vector3(s * 1.62, 1.75, TIEF + 0.03)
		for i in range(1, 8):
			var t := i / 7.0
			var o := (unten + Vector3.UP * 0.88).lerp(oben, t) + Vector3.DOWN * sin(PI * t) * 0.22
			k.rohr(vorher, o, 0.026, DUNKELROT, 6)
			vorher = o
	k.quader(Vector3(0, OBERKANTE, TIEF / 2.0), Vector3(breit + 0.8, 0.26, TIEF + 0.04), RAHMEN, 0.02)
	# Schabracke mit Fransen
	k.belag = Kulisse.STOFF
	for i in 9:
		var x := -HALB + (i + 0.5) * breit / 9.0
		k.vieleck(PackedVector2Array([Vector2(x - 0.168, OBERKANTE), Vector2(x - 0.168, OBERKANTE - 0.2), Vector2(x, OBERKANTE - 0.4), Vector2(x + 0.168, OBERKANTE - 0.2), Vector2(x + 0.168, OBERKANTE)]), 0.965, k.schwanke(ROT, 0.1))
		k.feld(Vector2(x, OBERKANTE - 0.4), Vector2(0.05, 0.05), 0.967, GOLDEN, 45)
	k.belag = -1
	# Schild
	k.quader(Vector3(0, OBERKANTE + 0.26, TIEF - 0.12), Vector3(3.9, 0.98, 0.2), Color("#3a1030"), 0.03)
	for y: float in [OBERKANTE + 0.24, OBERKANTE + 1.2]:
		k.quader(Vector3(0, y, TIEF - 0.1), Vector3(4.0, 0.06, 0.24), GOLDEN.darkened(0.1), 0.01)
	# Ohne Strom: matte Buchstaben und tote Birnen. Das Leuchten kommt bei der Freigabe darüber
	_schriftzug(k, Color("#8a7c62"), Color("#7a3a66"), 0.0)
	for o in _birnenorte():
		k.walze(o + Vector3(0, -0.035, -0.018), 0.05, 0.07, RAHMEN.lightened(0.16), 8)
		k.kugel(o, 0.036, Color("#8a8068"), 7)


static func _schriftzug(k: Kulisse, ton: Color, stern: Color, davor: float) -> void:
	BackstageRaum.schreibe(k, Texte.alle("schild.flur")[2], Vector2(0, OBERKANTE + 0.75), 0.66, ton, 0, "titel", 2.7, TIEF - 0.012 + davor)
	for s: float in [-1.0, 1.0]:
		k.vieleck(_stern(Vector2(s * 1.6, OBERKANTE + 0.75), 0.24), TIEF - 0.012 + davor, stern)


static func _leuchtschrift(k: Kulisse) -> void:
	k.stoff = "hell"
	_schriftzug(k, Color("#fff0b8"), Color("#ff5ac8"), 0.006)
	k.stoff = "matt"


static func _stern(m: Vector2, r: float) -> PackedVector2Array:
	var p := PackedVector2Array()
	for i in 10:
		p.append(m + Vector2.from_angle(PI / 2.0 - TAU * i / 10.0) * (r if i % 2 == 0 else r * 0.45))
	return p


## Eine Falte, oben am Ursprung aufgehängt: gewölbter Stoff mit Knick, unten Goldborte und Fransen
static func _falte(k: Kulisse, ton: Color) -> void:
	k.belag = Kulisse.STOFF
	var breit := HALB * 2.0 / FALTEN * 1.35
	var hoch := OBERKANTE - ABSATZ - 0.09
	var quer := 8
	var hoehen := [0.0, 0.05, 0.3, 0.8, 1.4, 2.0, hoch - 0.14, hoch - 0.12, hoch - 0.04]
	var punkt := func(i: int, j: int) -> Vector3:
		var t := i / float(quer)
		var y: float = hoehen[j]
		var bauch := sin(t * PI)
		# Oben eng gerafft, nach unten breiter und tiefer
		var b := breit * lerpf(0.86, 1.0, y / hoch)
		return Vector3((t - 0.5) * b + sin(y * 2.1) * 0.008, -y, bauch * lerpf(0.05, 0.09, y / hoch) + sin(t * TAU * 1.5 + y) * 0.008)
	for j in hoehen.size() - 1:
		for i in quer:
			var t := (i + 0.5) / quer
			# In der Kehle liegt Schatten, auf dem Rücken Licht
			var f := ton.darkened(0.42 * pow(absf(t - 0.5) * 2.0, 1.6)).lightened(0.05 * sin(t * PI))
			if j == 6:
				f = GOLDEN.darkened(0.45)
			elif j == 7:
				f = GOLDEN.darkened(0.25 * absf(t - 0.5) * 2.0)
			f = k.schwanke(f, 0.05)
			var a: Vector3 = punkt.call(i, j)
			var b: Vector3 = punkt.call(i + 1, j)
			var c: Vector3 = punkt.call(i + 1, j + 1)
			var d: Vector3 = punkt.call(i, j + 1)
			k.viereck(d, c, b, a, f)
			# Futter auf der Rückseite
			var z := Vector3(0, 0, -0.006)
			k.viereck(a + z, b + z, c + z, d + z, f.darkened(0.35))
	for i in 9:
		var t := (i + 0.5) / 9.0
		k.rohr(Vector3((t - 0.5) * breit, -hoch + 0.045, sin(t * PI) * 0.09), Vector3((t - 0.5) * breit + 0.002, -hoch - 0.02, sin(t * PI) * 0.09), 0.006, k.schwanke(GOLDEN, 0.14), 3)
	# Ring an der Stange
	k.belag = -1
	k.quader(Vector3(0, 0.0, 0.03), Vector3(0.02, 0.05, 0.03), GOLDEN.darkened(0.3))


## Der Platz hinter dem Vorhang: schwarzer Molton, Bohlen, Kabel und links und rechts gestapelte Kisten
static func _platz(k: Kulisse) -> void:
	var ende := -PLATZ - 0.1
	# Bohlen, einzeln verschraubt
	for i in 14:
		var x := -HALB + (i + 0.5) * HALB * 2.0 / 14.0
		k.quader(Vector3(x, ABSATZ - 0.05, (TIEF + ende) / 2.0 - 0.1), Vector3(0.205, 0.056, TIEF - ende - 0.24), k.schwanke(Color("#4a3a30"), 0.12), 0.008)
		for z: float in [0.6, -0.4, -1.3, -1.9]:
			for d: float in [-0.06, 0.06]:
				k.walze(Vector3(x + d, ABSATZ + 0.006, z), 0.008, 0.003, Color("#8a8f98"), 6)
	# Leibung der Wand und Decke
	for s: float in [-1.0, 1.0]:
		k.stelle(Vector3(s * HALB, 0, 0), -s * 90.0)
		k.belag = Kulisse.STOFF
		for i in 17:
			# Molton in Falten vor der Seitenwand
			var x := -s * i * 0.12
			k.quader(Vector3(x, ABSATZ, 0.03 + 0.018 * (i % 2)), Vector3(0.125, OBERKANTE - ABSATZ + 0.1, 0.05), k.schwanke(Color("#211c28"), 0.2), 0.02)
		k.belag = -1
	k.stelle(Vector3.ZERO)
	k.quader(Vector3(0, OBERKANTE + 0.02, ende / 2.0), Vector3(HALB * 2.0 + 0.3, 0.1, -ende), Color("#1c1822"))
	for z: float in [-0.35, -1.2, -1.95]:
		k.quader(Vector3(0, OBERKANTE - 0.1, z), Vector3(HALB * 2.0, 0.12, 0.09), Color("#3a3038"), 0.01)
	# Vorhangstange mit Ringen und Seilzug
	k.rohr(Vector3(-HALB, OBERKANTE - 0.03, STOFF + 0.03), Vector3(HALB, OBERKANTE - 0.03, STOFF + 0.03), 0.022, GOLDEN.darkened(0.3), 8)
	k.rohr(Vector3(HALB - 0.06, ABSATZ + 0.9, STOFF - 0.16), Vector3(HALB - 0.06, OBERKANTE - 0.04, STOFF - 0.1), 0.01, Color("#c8b48a"), 5)
	k.kugel(Vector3(HALB - 0.06, ABSATZ + 0.88, STOFF - 0.16), 0.035, GOLDEN, 7)
	# Grüne Arbeitsleuchte und Kabel an der Decke
	for i in 3:
		k.kabel(Vector3(-1.3 + i * 0.09, OBERKANTE - 0.02, 0.4), Vector3(-1.2 + i * 0.5, OBERKANTE - 0.1, -1.95), 0.1, [Color("#17131a"), Color("#8a3a2a"), Color("#24406a")][i], 0.014)
	k.quader(Vector3(0.9, OBERKANTE - 0.2, -0.35), Vector3(0.3, 0.07, 0.09), Color("#3a3c42"), 0.01)
	k.stoff = "hell"
	k.quader(Vector3(0.9, OBERKANTE - 0.225, -0.35), Vector3(0.26, 0.026, 0.06), Color("#5fb8ff"))
	k.stoff = "matt"
	# Klebeband: Weg, Kante, Pfeil
	for i in 9:
		k.kasten(Vector3(-1.3 + i * 0.325, ABSATZ + 0.009, GITTER + 0.42), Vector3(0.24, 0.003, 0.07), GOLDEN if i % 2 else Color("#ddd6c4"))
	for s: float in [-1.0, 1.0]:
		# Kisten neben dem Gitter, gestapelt bis auf Augenhöhe
		var o := Vector3(s * 1.2, ABSATZ + 0.006, GITTER - 0.12)
		BackstageRaum._case(k, o, Vector3(0.62, 0.62, 0.56))
		k.stelle(Vector3.ZERO)
		if s < 0.0:
			BackstageRaum._holzkiste(k, o + Vector3(0.02, 0.63, 0), Vector3(0.5, 0.36, 0.42), 7)
		else:
			k.box(o + Vector3(-0.02, 0.63, 0.0), Vector3(0.52, 0.62, 0.42), Color("#1d1820"), Color("#8a6a2a"), 1)
		k.stelle(Vector3.ZERO)
	# Was die Technik stehen lässt
	k.flasche(Vector3(-1.33, ABSATZ + 0.01, -0.62), 0.25, 0.034, Color("#3f5a2a"))
	k.flasche(Vector3(-1.24, ABSATZ + 0.01, -0.7), 0.25, 0.034, Color("#5a3018"))
	k.muell(Rect2(-1.4, -0.95, 2.8, 1.4), 16, ABSATZ + 0.012)
	k.kabel(Vector3(-1.4, ABSATZ + 0.03, 0.3), Vector3(-0.95, ABSATZ + 0.03, -1.9), 0.0, Color("#17131a"), 0.016)
	k.kabel(Vector3(1.35, ABSATZ + 0.03, 0.2), Vector3(0.95, ABSATZ + 0.03, -1.9), 0.0, Color("#c8601c"), 0.013)


## Ein Flügel des Absperrgitters, Angel bei x 0, reicht 0,85 m nach +x
static func _gitter(k: Kulisse) -> void:
	k.belag = Kulisse.METALL
	var stahl := Color("#9aa1ab")
	var b := 0.83
	for y: float in [0.16, 1.08]:
		k.rohr(Vector3(0.02, y, 0), Vector3(b, y, 0), 0.022, stahl, 8)
	for x: float in [0.02, b]:
		k.rohr(Vector3(x, 0.02, 0), Vector3(x, 1.08, 0), 0.022, stahl, 8)
		k.kugel(Vector3(x, 1.08, 0), 0.023, stahl, 7)
	for i in range(1, 7):
		var x := 0.02 + i * (b - 0.02) / 7.0
		k.rohr(Vector3(x, 0.16, 0), Vector3(x, 1.08, 0), 0.009, stahl.darkened(0.1), 6)
	for y: float in [0.3, 0.85]:
		k.walze(Vector3(0.0, y, 0), 0.03, 0.07, stahl.darkened(0.3), 8)
	k.kasten(Vector3(0.12, 0.03, 0), Vector3(0.06, 0.05, 0.4), stahl.darkened(0.2))
	# Rot-weißes Band um die Oberkante
	for i in 6:
		k.kasten(Vector3(0.1 + i * 0.13, 1.08, 0), Vector3(0.065, 0.05, 0.05), Color("#c4262c") if i % 2 else Color("#ddd6c4"), Basis(Vector3.BACK, 0.35))
	k.belag = -1


## Zwei Kordelständer vor dem Gitter, dazwischen die Kordel, daran das Schild
static func _kordel_und_schild(k: Kulisse) -> void:
	var z := GITTER + 0.2
	for s: float in [-1.0, 1.0]:
		var o := Vector3(s * 0.8, ABSATZ + 0.005, z)
		k.drehteil(o, [[0.0, 0.13], [0.025, 0.13], [0.045, 0.05], [0.07, 0.022], [0.86, 0.022], [0.88, 0.04], [0.92, 0.045], [0.96, 0.02]], GOLDEN, 12)
	var vorher := Vector3(-0.8, ABSATZ + 0.84, z)
	k.belag = Kulisse.STOFF
	for i in range(1, 15):
		var t := i / 14.0
		var o := Vector3(lerpf(-0.8, 0.8, t), ABSATZ + 0.84 - sin(PI * t) * 0.16, z)
		k.rohr(vorher, o, 0.026, k.schwanke(DUNKELROT.lightened(0.08), 0.1), 8)
		vorher = o
	k.belag = -1
	# Bügel, mit denen das Schild an der oberen Stange hängt
	for x: float in [-0.3, 0.3]:
		k.quader(Vector3(x, ABSATZ + 0.98, GITTER + 0.027), Vector3(0.03, 0.2, 0.01), Color("#17131a"), 0.002)
		k.kasten(Vector3(x, ABSATZ + 1.1, GITTER), Vector3(0.03, 0.01, 0.06), Color("#17131a"))


## Das Schild an der Absperrung sitzt über der Kordel, beide Zeilen sind frei
func _haenge_schild() -> void:
	var l := _zone.bau.tafel(Texte.text("schild.absperrung").replace(" / ", "\n"), Vector3.ZERO, 0.0, 0.13, Color("#fff0c8"), Color("#a01830"))
	l.reparent(_kordel, false)
	l.position = Vector3(0, ABSATZ + 1.02, GITTER + 0.056)


## Rund um Öffnung und Schild
static func _birnenorte() -> Array[Vector3]:
	var orte: Array[Vector3] = []
	for s: float in [-1.0, 1.0]:
		for i in 13:
			orte.append(Vector3(s * (HALB + 0.17), ABSATZ + 0.26 + i * 0.19, TIEF + 0.03))
	for y: float in [OBERKANTE + 0.34, OBERKANTE + 1.16]:
		for i in 19:
			orte.append(Vector3(-1.86 + i * 0.2067, y, TIEF + 0.005))
	return orte


## Jede zweite Birne leuchtet
static func _lichter(k: Kulisse, welche: int) -> void:
	k.stoff = "hell"
	var orte := _birnenorte()
	for i in orte.size():
		if i % 2 == welche:
			k.kugel(orte[i], 0.044, Color("#ffe6a0"), 7)
	k.stoff = "matt"


static func _pfeil(k: Kulisse) -> void:
	k.stoff = "hell"
	for s: float in [-1.0, 1.0]:
		k.kasten(Vector3(s * 0.2, 0.006, 0.12), Vector3(0.6, 0.012, 0.13), Color("#ffe05a"), Basis(Vector3.UP, -s * 0.62))
	k.stoff = "matt"
