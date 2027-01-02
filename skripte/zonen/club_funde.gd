class_name ClubFunde
extends Node3D
## Die sieben Entdeckungen im Club: was man dort tun kann. Das Aussehen der Räume steht in ClubUmbau.

const OBEN := ClubAnbauten.OBEN
const PULT := Vector3(-12.72, OBEN, -8.6)
const SEIL := Vector3(-12.72, OBEN + 0.72, -4.45)
const MATRATZE := Vector3(-4.7, OBEN, 10.75)
const STUHL := Vector3(16.8, 0, 18.4)
const MERCH := Vector3(-5, 0, 19.2)
## Sekunden für die drei Hebel und bis das Pult wieder reagiert
const STROBO := 6.0
const DUNKEL := 5.0
const SCHLEUDER := 8.0
const PULTPAUSE := 10.0

var zone: Zone
var raum: ClubRaum
var hebel: Array[Benutzbar] = []
var seil: Vorrat
var kissen: Benutzbar
var garderobier: Garderobier
var schlaefer: Sitzschlaefer
var pfanne: Vorrat
var shirts: Benutzbar
## Restzeit, in der das Licht aus ist
var dunkel := 0.0
var schleudert := 0.0

var _pultpause := 0.0
var _kissen_neu := 0.0
var _beworfen_pause := 0.0
var _lichter := {}
var _grundlicht := 0.0


static func neu(zone_: Zone, raum_: ClubRaum) -> ClubFunde:
	var f := ClubFunde.new()
	f.name = "Funde"
	f.zone = zone_
	f.raum = raum_
	return f


func _ready() -> void:
	_lichtpult()
	_seil()
	_wohnung()
	_kuehlraum()
	_automat()
	_merch()
	_klappstuhl()


# --- Lichtpult ----------------------------------------------------------------

func _lichtpult() -> void:
	for i in 3:
		var b := Benutzbar.neu(Texte.text(["wort.strobo", "wort.licht_aus", "wort.schleudergang"][i]), PULT + Vector3(-0.12, 1.0, -0.55 + i * 0.55), _hebel.bind(i))
		b.ragt = 0.18
		b.aktiv = not raum.anbauten.lichtpult.kaputt
		add_child(b)
		hebel.append(b)
	raum.anbauten.lichtpult.zerstoert.connect(func() -> void:
		for b in hebel:
			b.aktiv = false
		raum.lichtspiel.strobo = STROBO
		_menge_groelt()
		_udo("ingo.lichtpult", 1.5))


func _hebel(nr: int) -> void:
	if _pultpause > 0.0:
		return
	_pultpause = PULTPAUSE
	Ton.spiele("griff_ton", hebel[nr].global_position)
	match nr:
		0: raum.lichtspiel.strobo = STROBO
		1: _mach_dunkel(true)
		2: schleudert = SCHLEUDER
	_menge_groelt()
	_udo("ingo.lichtpult", 1.5)


func _menge_groelt() -> void:
	Ton.spiele("menge_groelen", Vector3(0, 1.6, -3), "stimmen", "Stimmen")


## Udo meldet sich über die Anlage, außer es wird gerade gekämpft.
func _udo(schluessel: String, nach: float) -> void:
	await zone.get_tree().create_timer(nach, false).timeout
	if not is_inside_tree() or not zone.gegner_name().is_empty() or not is_instance_valid(zone.sprecher.get("Udo")) or Spiel.szene != null:
		return
	var satz := Texte.zufall(schluessel)
	Ton.spiele("mikro_knackt")
	Ton.mach_leiser(maxf(Sprechblasen.dauer_fuer(satz), Ton.satzdauer(zone.sprecher.Udo, satz) + 0.3))
	Ereignisse.sprechblase.emit(zone.sprecher.Udo, satz, 0.0)


## Fistus hat etwas auf die Bühne geworfen. Ein Hagel Flaschen ist nur einen Satz wert.
func beworfen() -> void:
	if _beworfen_pause > 0.0:
		return
	_beworfen_pause = Werte.zahl("zonen", "zone2.beworfen_pause")
	_udo("ingo.beworfen", 0.5)


## Nur die Halle geht aus, draußen und in den Nebenräumen bleibt es hell.
func _mach_dunkel(an: bool) -> void:
	if an:
		dunkel = DUNKEL
		_lichter.clear()
		for l: Light3D in zone.find_children("*", "Light3D", true, false):
			var o := l.global_position
			if absf(o.x) < 15.0 and o.z < 12.0 and l.visible and not Spiel.fistus.is_ancestor_of(l):
				_lichter[l] = true
				l.visible = false
		_grundlicht = zone.umwelt.ambient_light_energy
		zone.umwelt.ambient_light_energy = _grundlicht * 0.3
		raum.lichtspiel.visible = false
		return
	dunkel = 0.0
	for l: Variant in _lichter:
		if is_instance_valid(l):
			l.visible = true
	_lichter.clear()
	zone.umwelt.ambient_light_energy = _grundlicht
	raum.lichtspiel.visible = true


# --- Empore ---------------------------------------------------------------------

func _seil() -> void:
	seil = Vorrat.neu("seil", SEIL).platz(["flasche_gruen"], Vector3.ZERO)
	add_child(seil)
	add_child(Einrichtung.hole("bier_am_seil", 3, func(k: Kulisse) -> void:
		k.stelle(SEIL - Vector3(0, 0.02, 0))
		k.drehteil(Vector3.ZERO, [[0.0, 0.1], [0.02, 0.11], [0.2, 0.14], [0.21, 0.15], [0.21, 0.13], [0.03, 0.095]], Color("#8a949c"), 10)
		k.rohr(Vector3(0, 0.2, -0.14), Vector3(0, 0.42, 0), 0.006, Color("#c8b48a"), 4)
		k.rohr(Vector3(0, 0.2, 0.14), Vector3(0, 0.42, 0), 0.006, Color("#c8b48a"), 4)
		k.rohr(Vector3(0, 0.42, 0), Vector3(0.27, 1.42, 0.45), 0.012, Color("#c8b48a"), 4)
		k.stelle(SEIL - Vector3(0, 0.72, 0))
		k.quader(Vector3(0, 0, 0), Vector3(0.36, 0.7, 0.36), Color("#6a4630"), 0.02)))
	raum.anbauten.bau.sperre(Vector3(SEIL.x, OBEN, SEIL.z), Vector3(0.36, 0.9, 0.36))


func _wohnung() -> void:
	var b := Brennbar.am_ort("matratze", MATRATZE, Vector3(1.9, 0.3, 0.95))
	add_child(b)
	add_child(Einrichtung.hole("matratze", 5, func(k: Kulisse) -> void:
		k.stelle(MATRATZE)
		k.quader(Vector3(0, 0.02, 0), Vector3(1.9, 0.2, 0.95), Color("#c8bca0"), 0.05)
		for i in 5:
			k.quader(Vector3(-0.76 + i * 0.38, 0.215, 0), Vector3(0.05, 0.008, 0.93), Color("#7a8aa0"))
		k.quader(Vector3(0.35, 0.2, 0.05), Vector3(1.15, 0.07, 0.9), Color("#5a6a8a"), 0.03, 4)
		k.quader(Vector3(-0.68, 0.22, 0), Vector3(0.4, 0.13, 0.62), Color("#ded4c0"), 0.05, -7)
		k.klecks(Vector2(0.1, 0.0), Vector2(0.01, 0.01), 0.0, Color("#8a7a50"), 5)))
	kissen = Benutzbar.neu(Texte.text("wort.kissen"), MATRATZE + Vector3(-0.68, 0.3, 0), func() -> void:
		Spiel.fistus.haende.greife(0.8, func() -> void:
			if not kissen.aktiv:
				return
			kissen.aktiv = false
			_kissen_neu = Werte.zahl("welt", "nachschub.kissen")
			Spiel.fistus.haende.nimm(Sache.neu("joint"))
			Spiel.fistus.haende.melde_diebstahl(kissen.global_position), "aufheben_boden"))
	kissen.konsum = "joint"
	add_child(kissen)


# --- Unten ----------------------------------------------------------------------

func _kuehlraum() -> void:
	garderobier = Garderobier.neuer(Vector3(-20.3, 0, -9.6), Vector3(-18.4, 0, -9.3))
	garderobier.position = garderobier.klemmt_bei
	var p := zone.platz(-20.3, -9.6, -18.0, -7.5)
	garderobier = zone._wenn_da(p, garderobier)


func _automat() -> void:
	var b := Benutzbar.neu("", raum.anbauten.automat.position + Vector3(0.4, 1.1, 0.3))
	b.aktiv = false
	b.grund = Texte.text("gesperrt.automat")
	raum.anbauten.automat.zerstoert.connect(b.queue_free)
	add_child(b)
	if raum.anbauten.automat.kaputt:
		b.queue_free()


func _merch() -> void:
	var stand := raum.anbauten.merch
	shirts = Benutzbar.neu(Texte.text("wort.anziehen"), MERCH + Vector3(0.2, 1.05, -0.2), func() -> void:
		Spiel.fistus.haende.greife(0.9, func() -> void:
			if not shirts.aktiv or Aussehen.UDOSHIRT in Spiel.stand.kleidung:
				return
			shirts.aktiv = false
			Spiel.stand.kleidung.append(Aussehen.UDOSHIRT)
			Aussehen.wende_an(Spiel.fistus.figur, -1, Spiel.stand.kleidung, true)
			Ton.spiele("ausziehen", Spiel.fistus.global_position, "koerper")
			Spiel.fistus.haende.melde_diebstahl(shirts.global_position)
			_udo("ingo.merch_weg", 2.0)))
	shirts.ragt = 0.3
	shirts.aktiv = not stand.kaputt and not Aussehen.UDOSHIRT in Spiel.stand.kleidung
	add_child(shirts)
	stand.zerstoert.connect(func() -> void:
		shirts.aktiv = false
		_udo("ingo.merch_nass" if stand._nass > 0.0 else "ingo.merch_platt", 1.5))


func _klappstuhl() -> void:
	schlaefer = Sitzschlaefer.neuer("schlaefer", "gast_11", true)
	schlaefer.position = STUHL
	schlaefer.rotation.y = deg_to_rad(120.0)
	add_child(schlaefer)
	# Die Pfanne liegt auf seinem Bauch
	var vorn := Vector3(sin(deg_to_rad(-60.0)), 0, cos(deg_to_rad(-60.0)))
	pfanne = Vorrat.neu("pfanne", STUHL + vorn * 0.24 + Vector3(0, 0.72, 0)).platz(["pilz"], Vector3(-0.05, 0.02, 0.03)).platz(["pilz"], Vector3(0.06, 0.02, -0.03))
	pfanne.add_child(Einrichtung.hole("pilzpfanne", 4, func(k: Kulisse) -> void:
		k.drehteil(Vector3.ZERO, [[0.0, 0.12], [0.01, 0.13], [0.045, 0.16], [0.045, 0.15], [0.012, 0.12]], Color("#22222a"), 12)
		k.rohr(Vector3(0.13, 0.035, 0.05), Vector3(0.36, 0.06, 0.16), 0.014, Color("#22222a"), 6)
		for i in 7:
			var w := i * 2.4
			k.drehteil(Vector3(cos(w) * 0.07, 0.012, sin(w) * 0.07), [[0.0, 0.012], [0.02, 0.012], [0.022, 0.03], [0.034, 0.02]], Color("#a87a50") if i % 2 else Color("#8a5a38"), 7)))
	add_child(pfanne)


func _physics_process(_delta: float) -> void:
	for k: Kaempfer in get_tree().get_nodes_in_group("figuren"):
		if (k.fliegt or k.taumel_zeit > 0.0) and not k.unverwundbar and not k.has_meta("tonne") and Kaempfer.weit(k.global_position, ClubUmbau.FEUER) < 0.95:
			_in_die_tonne(k)


## Wer gegen die Feuertonne geschlagen oder geworfen wird, fängt kurz Feuer
func _in_die_tonne(k: Kaempfer) -> void:
	k.set_meta("tonne", true)
	Brennbar.verrusse(k)
	Ton.spiele("feuer_zuendet", k.global_position, "einrichtung")
	Ton.stimme(k, "schmerz")
	var f := Feuer.new()
	f.halb = Vector2(0.18, 0.18)
	f.hoch = 0.9
	k.add_child(f)
	f.position.y = 0.4
	get_tree().create_timer(2.5, false).timeout.connect(f.queue_free)
	if k.liegt or k.fliegt:
		return
	var t := Treffer.neu(null, "feuer", Werte.zahl("welt", "feuer.schaden"))
	t.taeter = Spiel.fistus
	t.richtung = (k.global_position - ClubUmbau.FEUER).slide(Vector3.UP).normalized()
	k.nimm_treffer.call_deferred(t)


func _process(delta: float) -> void:
	var sicht := get_viewport().get_camera_3d()
	if sicht:
		raum.anbauten.blende(sicht.global_position)
	_pultpause -= delta
	_beworfen_pause -= delta
	if dunkel > 0.0:
		dunkel -= delta
		if dunkel <= 0.0:
			_mach_dunkel(false)
	if not kissen.aktiv:
		_kissen_neu -= delta
		kissen.aktiv = _kissen_neu <= 0.0
	if schleudert > 0.0:
		schleudert -= delta
		var kraft := clampf(schleudert, 0.0, 1.0)
		raum.kugel.rotation.y += delta * 14.0 * kraft
		raum.lichtspiel.schleuder = kraft
		if schleudert <= 0.0:
			raum.lichtspiel.schleuder = 0.0
			zone.menge.huepfe(7.0, 0.09)
		elif zone.menge:
			zone.menge.huepfe(13.0, 0.12)
