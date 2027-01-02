class_name BuehnenFunde
extends RefCounted
## Was man rund um die Bühne findet und benutzt. Das Aussehen steht in BuehnenKulisse.

const BAND := Vector3(-3.0, BuehnenPlan.UNTEN, -20.8)
const KANONE := Vector3(0, BuehnenPlan.OBEN, -12.75)
const REGAL := Vector3(-12.1, BuehnenPlan.BODEN, -21.5)
## Der einzige leere Kopf im Regal
const KOPF_7 := Vector3(0.19, 0.88, 0.03)
const STULLE := Vector3(-12.55, BuehnenPlan.OBEN + 0.45, -12.55)


static func stelle_auf(z: Zone) -> void:
	_band(z)
	_kanone(z)
	_regal(z)
	_stulle(z)
	# Udo mit Sonnenbrille, auf Frottee
	var tuch := Buehnenteile.handtuch()
	tuch.position = Vector3(6.1, BuehnenPlan.BODEN + 1.33, -30.69)
	tuch.rotation_degrees.y = -18
	z.get_node("Buehne_haupt").add_child(tuch)
	for e: Array in [["jubelband", BAND], ["konfetti", KANONE], ["peruecken", REGAL], ["stulle", STULLE]]:
		z.bau.entdeckung("entdeckung." + e[0], e[1], 2.2)


static func _netz(z: Zone, name_: String, ort: Vector3, macht: Callable, dreh := 0.0) -> Node3D:
	var n := _bild(name_, macht)
	n.position = ort
	n.rotation_degrees.y = dreh
	z.add_child(n)
	return n


static func _bild(name_: String, macht: Callable) -> Node3D:
	var n := Node3D.new()
	BackstageRaum.baue(n, "buehne_" + name_, hash(name_) % 997, macht, false)
	return n


## Applaus vom Band: Udo verbeugt sich so lange, dass Fistus es nach oben schafft. Klappt einmal je Kampf und erst, wenn er läuft.
static func _band(z: Zone) -> void:
	z.bau.sperre(BAND, Vector3(1.3, 1.2, 0.6))
	_netz(z, "tonband", BAND, BuehnenKulisse.tonband)
	var b := Jubelband.new()
	b.name = "Jubelband"
	b.wort = Texte.text("wort.jubelband")
	b.position = BAND + Vector3(0, 0.8, 0.2)
	b.ragt = 0.4
	b.aktiv = false
	b.grund = Texte.text("gesperrt.jubelband")
	b.benutzt.connect(func() -> void:
		Spiel.fistus.haende.greife(0.5, func() -> void:
			if b.aktiv and z.ingo.verbeuge():
				b.aktiv = false
				Ton.spiele("mikro_knackt")
				Ton.spiele("menge_groelen", null, "stimmen", "Stimmen")))
	z.add_child(b)


static func _kanone(z: Zone) -> void:
	_netz(z, "kanone", KANONE, BuehnenKulisse.kanone)
	var b := Benutzbar.neu(Texte.text("wort.konfetti"), KANONE + Vector3(0, 0.4, 0))
	b.name = "Kanone"
	b.ragt = 0.6
	b.benutzt.connect(func() -> void:
		Spiel.fistus.haende.greife(0.35, func() -> void:
			b.aktiv = false
			Ereignisse.wucht.emit(0.0, Werte.zahl("kampf", "wucht.wackeln_schwer"))
			var bunt: Array[Color] = [Color("#ff3fae"), Color("#ffe08a"), Color("#4ab0c8"), Color("#8affb0")]
			for i in 5:
				Konfetti.platze(Vector3(-5.0 + i * 2.5, 4.2 + (i % 2) * 0.8, -8.5 - (i % 3)), bunt)
			Ton.spiele("menge_groelen", null, "stimmen", "Stimmen")
			Ereignisse.schandtat.emit("konfetti", b.global_position, null)
			if not z.ingo.liegt:
				z.ingo.sagt(Texte.text("ingo.konfetti"))))
	z.add_child(b)


## Umtreten oder anpinkeln, danach trägt keiner mehr eine
static func _regal(z: Zone) -> void:
	var r := Zerstoerbar.new()
	r.name = "Peruecken"
	r.kennung = "peruecken"
	r.art = "peruecken"
	r.klang = "kombi_scheppern"
	r.groesse = Vector3(1.5, 1.85, 0.36)
	r.anpinkelbar = true
	r.fallrichtung = Vector3.BACK
	r.mit(_bild("peruecken", BuehnenKulisse.peruecken))
	r.position = REGAL
	r.zerstoert.connect(func() -> void: Spiel.fistus.sagt(Texte.text("fistus.peruecken")))
	z.bau.fest.add_child(r)
	# Nr. 7 kennt ihren Platz
	var b := Zurueckhaengen.new()
	b.name = "Kopf7"
	b.regal = r
	b.wort = Texte.text("wort.double_zurueck")
	b.position = REGAL + KOPF_7
	z.add_child(b)


static func _stulle(z: Zone) -> void:
	z.bau.sperre(Vector3(-12.65, BuehnenPlan.OBEN, -12.55), Vector3(0.6, 0.45, 0.34))
	var b := Benutzbar.neu(Texte.text("wort.stulle"), STULLE)
	b.name = "Stulle"
	b.netz = _netz(z, "stulle", STULLE, BuehnenKulisse.stulle)
	b.benutzt.connect(func() -> void:
		Spiel.fistus.haende.greife(1.0, func() -> void:
			b.aktiv = false
			b.netz.visible = false
			Spiel.koerper.leben = minf(Spiel.koerper.leben + 10.0, Werte.zahl("fistus", "leben.start"))
			Ton.spiele("kauen", b.global_position)
			Spiel.fistus.sagt(Texte.text("fistus.stulle"))))
	z.add_child(b)
	var v := Vorrat.neu("nest", Vector3(-12.1, BuehnenPlan.OBEN + 0.02, -12.55), false)
	v.platz(["flasche_braun"], Vector3(-0.08, 0, 0)).platz(["flasche_braun"], Vector3(0.1, 0, 0.05))
	z.add_child(v)


## Leere Flaschen hinter beiden Portalen, für alle, die lieber werfen
static func lege_wurfzeug() -> void:
	for s: float in [-1.0, 1.0]:
		for i in 3:
			LoseSache.wirf_hin(Sache.neu(["flasche_braun", "flasche_gruen", "flasche_braun"][i], false), Vector3(s * 8.75 - 0.2 + i * 0.2, BuehnenPlan.BODEN + 0.1, -17.3 + 0.07 * (i % 2)))


## Bis der Kampf läuft, steht nur der Grund da. Sonst wäre der einzige Applaus vorher verbraucht.
class Jubelband extends Benutzbar:
	func _ready() -> void:
		super()
		Ereignisse.boss_beginnt.connect(_kampf_beginnt)

	func _kampf_beginnt(_wer: Kaempfer) -> void:
		if not grund.is_empty():
			aktiv = true
			grund = ""


## Fistus hängt Perücke Nr. 7 auf ihren Kopf zurück, solange das Regal steht. Danach ist er nur noch Fistus.
class Zurueckhaengen extends Benutzbar:
	var regal: Zerstoerbar

	func _physics_process(_delta: float) -> void:
		aktiv = not regal.kaputt and netz == null and Tarnung.traegt("peruecke")
		if netz and regal.kaputt:
			netz.visible = false

	func benutze(f: Node3D) -> void:
		super(f)
		f.haende.greife(0.9, func() -> void:
			if not aktiv:
				return
			Spiel.zone.tarnung.lege_ab()
			Spiel.stand.kleidung.erase("peruecke")
			Aussehen.wende_an(f.figur, -1, Spiel.stand.kleidung, true)
			Ton.spiele("ausziehen", global_position, "koerper")
			netz = Sache.hole_netz("peruecke")
			netz.transform = Transform3D(Basis.from_scale(Vector3(0.74, 0.62, 0.74)), Vector3(0, -1.13, 0.01))
			add_child(netz))
