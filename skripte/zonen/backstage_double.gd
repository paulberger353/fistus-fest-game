class_name BackstageDouble
extends RefCounted
## Alles für den Weg als Udo durch den Backstage: Zettel, drei Fundstücke, Rasierspiegel und Wandmikrofon (L-BACK-03).
## Was Fistus nicht trägt, hängt an seinem Platz. Auf der Karte steht davon nichts, sonst hätte Zone 3 mehr Funde als die anderen.

const ZETTEL := Vector3(2.75, 1.74, 1.335)
const BRILLE := Vector3(0.335, 1.0, -8.05)
const PERUECKE := Vector3(29.62, 2.83, -9.42)
const SHIRT := Vector3(11.17, 1.86, 7.5)
const RASIERSPIEGEL := Vector3(10.8, 1.56, 4.65)
const MIKROFON := Vector3(20.84, 1.35, -2.57)
## Hierhin gehen die Roadies für eine Stulle: in die Küche, vom Lager aus zur Hintertür hinaus
const KUECHE := Vector3(3, 0, 5)
const HINTERTUER := Vector3(38, 0, -9.6)
## Aus dieser Nähe liest er den Zettel
const LIEST_BIS := 3.0


static func baue(z: Zone) -> void:
	_zettel(z)
	_fundstuecke(z)
	_rasierspiegel(z)
	_mikrofon(z)


static func _wand(nr: int) -> String:
	return Texte.alle("wand.double")[nr].replace(" / ", "\n")


static func _zettel(z: Zone) -> void:
	BackstageAusstattung.netz(z, "zettel_nr7", ZETTEL, func(k: Kulisse) -> void:
		BackstageRaum.zettel_mit(k, _wand(0), Vector2.ZERO, Vector2(0.62, 0.46), -3, Color("#f4e27a"), Color("#a8262a")), 180)
	var l := Leser.new()
	l.name = "ZettelNr7"
	l.position = ZETTEL
	z.add_child(l)


static func _fundstuecke(z: Zone) -> void:
	# Auf der Sonne des Pappstrands, die Bügel nach hinten
	var brille := Node3D.new()
	var b := Sache.hole_netz("sonnenbrille")
	# Das Modell sitzt auf der Höhe seiner Augen und schaut nach +z
	b.transform = Transform3D(Basis(), Vector3(0, -1.752, -0.12))
	brille.add_child(b)
	brille.scale = Vector3.ONE * 1.5
	_fundstueck(z, "sonnenbrille", "wort.double_brille", BRILLE, brille, 90)
	# Als Kopfkissen neben dem Nest
	var kissen := Node3D.new()
	var p := Sache.hole_netz("peruecke")
	p.transform = Transform3D(Basis(Vector3.RIGHT, deg_to_rad(74)), Vector3(0, 0.15, 0)) * Transform3D(Basis(), Vector3(0, -1.75, -0.05))
	kissen.add_child(p)
	_fundstueck(z, "peruecke", "wort.double_peruecke", PERUECKE, kissen, 65)
	var shirt := Node3D.new()
	BackstageRaum.baue(shirt, "backstage_udoshirt", 7, _male_shirt, true)
	for seite: float in [0.0, 180.0]:
		shirt.add_child(_aufdruck(seite))
	_fundstueck(z, Aussehen.UDOSHIRT, "wort.double_shirt", SHIRT, shirt, 90).hoehe = -0.36


static func _fundstueck(z: Zone, teil: String, wort: String, ort: Vector3, netz: Node3D, dreh: float) -> Fundstueck:
	var f := Fundstueck.new()
	f.teil = teil
	f.wort = Texte.text(wort)
	f.name = "Fund_" + teil
	f.position = ort
	netz.rotation_degrees.y = dreh
	f.netz = netz
	f.add_child(netz)
	z.add_child(f)
	return f


## Auf einem Drahtbügel, der Haken greift in die Oberkante der Durchreiche. Vorn ist +z, beide Seiten sind gleich.
static func _male_shirt(k: Kulisse) -> void:
	var rosa := Color(Aussehen.UDOROSA)
	BackstageRaum._ring(k, Vector3(0, 0.05, 0), 0.03, 0.005, BackstageRaum.STAHL, Vector3.RIGHT, Vector3.UP, 8)
	k.aus(Kulisse.STOFF, func() -> void:
		var form := PackedVector2Array([Vector2(-0.2, -0.66), Vector2(-0.19, -0.24), Vector2(-0.29, -0.33), Vector2(-0.34, -0.2), Vector2(-0.19, -0.05), Vector2(-0.07, 0.0), Vector2(0.0, -0.06),
			Vector2(0.07, 0.0), Vector2(0.19, -0.05), Vector2(0.34, -0.2), Vector2(0.29, -0.33), Vector2(0.19, -0.24), Vector2(0.2, -0.66)])
		var war := k.lage
		for i in 2:
			k.lage = war * Transform3D(Basis(Vector3.UP, PI * i), Vector3.ZERO)
			k.vieleck(form, 0.02, rosa)
			# Falten, Saum und Kragen
			for x: float in [-0.12, 0.03, 0.14]:
				k.feld(Vector2(x, -0.46), Vector2(0.012, 0.34), 0.0215, rosa.darkened(0.16), 2.0)
			k.feld(Vector2(0, -0.645), Vector2(0.39, 0.018), 0.022, rosa.darkened(0.25))
			for s: float in [-1.0, 1.0]:
				k.feld(Vector2(s * 0.037, -0.03), Vector2(0.095, 0.018), 0.0225, rosa.darkened(0.3), s * 40.0)
		k.lage = war
		# Der Rand hält beide Seiten zusammen
		for i in form.size():
			var a := form[i]
			var b := form[(i + 1) % form.size()]
			k.viereck(Vector3(a.x, a.y, 0.02), Vector3(a.x, a.y, -0.02), Vector3(b.x, b.y, -0.02), Vector3(b.x, b.y, 0.02), rosa.darkened(0.2)))


static func _aufdruck(seite: float) -> Node3D:
	var n := Node3D.new()
	n.rotation_degrees.y = seite
	for z: Array in [["UDO", "titel", 64, 0.0019, Vector3(0, -0.28, 0.024), "#ffe08a", 0.0], ["Udo", "schwung", 64, 0.0014, Vector3(0.06, -0.45, 0.024), "#1a1a22", 9.0]]:
		var l := Aussehen.schriftzug(z[0], z[1], z[2], z[3], Color(z[5]))
		l.position = z[4]
		l.rotation_degrees.z = z[6]
		n.add_child(l)
	return n


static func _rasierspiegel(z: Zone) -> void:
	var s := Spiegel.neu(Vector2(0.45, 0.6))
	s.name = "Rasierspiegel"
	s.position = RASIERSPIEGEL
	s.rotation_degrees.y = -90
	z.add_child(s)
	BackstageAusstattung.netz(z, "rasierspiegel", RASIERSPIEGEL + Vector3(0.012, 0, 0), func(k: Kulisse) -> void:
		k.belag = Kulisse.METALL
		for v: float in [-1.0, 1.0]:
			k.kasten(Vector3(v * 0.24, 0, 0.0), Vector3(0.035, 0.67, 0.035), BackstageRaum.STAHL)
			k.kasten(Vector3(0, v * 0.318, 0.0), Vector3(0.445, 0.035, 0.035), BackstageRaum.STAHL)
		k.quader(Vector3(0, -0.4, 0.06), Vector3(0.46, 0.02, 0.13), BackstageRaum.STAHL, 0.005)
		k.belag = -1
		# Rasierschaum, Pinsel und ein Kamm, in dem noch etwas wohnt
		k.dose(Vector3(-0.15, -0.38, 0.06), Color("#3f7ab0"))
		k.walze(Vector3(0.0, -0.38, 0.06), 0.022, 0.05, BackstageRaum.HOLZ, 8)
		k.walze(Vector3(0.0, -0.33, 0.06), 0.016, 0.045, Color("#e8dcc0"), 8, 0.026)
		k.quader(Vector3(0.14, -0.38, 0.07), Vector3(0.13, 0.012, 0.03), BackstageRaum.DUNKEL, 0.0, 12)
		BackstageRaum.zettel_mit(k, _wand(2), Vector2(0, 0.45), Vector2(0.44, 0.13), 2), -90)


static func _mikrofon(z: Zone) -> void:
	BackstageAusstattung.netz(z, "wandmikrofon", MIKROFON, func(k: Kulisse) -> void:
		k.belag = Kulisse.METALL
		k.quader(Vector3(0, -0.13, 0.05), Vector3(0.24, 0.26, 0.1), Color("#8a2a2a"), 0.015)
		k.kasten(Vector3(0, 0.045, 0.102), Vector3(0.17, 0.075, 0.008), BackstageRaum.DUNKEL)
		for i in 5:
			k.kasten(Vector3(0, 0.02 + i * 0.013, 0.108), Vector3(0.15, 0.004, 0.006), BackstageRaum.STAHL)
		k.drehteil(Vector3(-0.06, -0.06, 0.1), [[0.0, 0.022], [0.014, 0.018]], Color("#4ab050"), 10, Basis(Vector3.RIGHT, PI / 2.0))
		k.drehteil(Vector3(0.0, -0.06, 0.1), [[0.0, 0.022], [0.014, 0.018]], BackstageRaum.GELB, 10, Basis(Vector3.RIGHT, PI / 2.0))
		# Schwanenhals mit Korb
		var p := [Vector3(0.07, -0.06, 0.1), Vector3(0.075, -0.05, 0.17), Vector3(0.06, 0.02, 0.22), Vector3(0.03, 0.1, 0.24)]
		for i in 3:
			k.rohr(p[i], p[i + 1], 0.009, BackstageRaum.STAHL, 7)
		k.rohr(p[3], p[3] + Vector3(-0.012, 0.045, 0.006), 0.018, BackstageRaum.DUNKEL, 9)
		k.kugel(p[3] + Vector3(-0.016, 0.07, 0.008), 0.032, BackstageRaum.STAHL, 9)
		k.belag = -1
		k.rohr(Vector3(0, -0.13, 0.03), Vector3(0, -0.56, 0.03), 0.012, BackstageRaum.DUNKEL, 6)
		BackstageRaum.zettel_mit(k, _wand(1), Vector2(0.0, 0.33), Vector2(0.4, 0.26), -2, Color("#f4e27a"), Color("#a8262a")), -90)
	var b := Mikrofon.new()
	b.name = "Wandmikrofon"
	b.wort = Texte.text("wort.double_mikro")
	b.grund = Texte.text("wort.double_mikro_zu")
	b.position = MIKROFON + Vector3(-0.1, 0, 0)
	z.add_child(b)
	# Aus dem Kasten antwortet der echte Udo
	var mund: Node3D = load("res://skripte/figuren/stimme.gd").new()
	mund.stimme = "ingo"
	mund.hoch = 0.75
	mund.position = MIKROFON + Vector3(-0.1, 0, 0)
	mund.set_meta("mikrofon", true)
	z.add_child(mund)
	z.tarnung.lautsprecher = mund


## Liest den Zettel, sobald Fistus aus der Nähe hinschaut. Ab da steht die Nebenaufgabe da.
class Leser extends Node3D:
	func _ready() -> void:
		set_physics_process(not Spiel.stand.merker.get("double_zettel", false))

	func _physics_process(_delta: float) -> void:
		var f := Spiel.fistus
		if f == null or Spiel.szene != null:
			return
		var weg := global_position - f.augen()
		if weg.length() < LIEST_BIS and rad_to_deg(f.blick().angle_to(weg)) < 20.0:
			Spiel.stand.merker["double_zettel"] = true
			Spiel.zone.krawatte.hinweis("peruecke")
			set_physics_process(false)


class Fundstueck extends Benutzbar:
	var teil := ""

	func _physics_process(_delta: float) -> void:
		aktiv = not Tarnung.traegt(teil)
		netz.visible = aktiv

	func benutze(f: Node3D) -> void:
		super(f)
		f.haende.greife(0.7, func() -> void:
			if Tarnung.traegt(teil):
				return
			if Aussehen.stelle(teil).is_empty():
				Spiel.stand.kleidung.append(teil)
				Spiel.stand.merker["double_signiert"] = true
			else:
				Aussehen.ziehe_an(teil)
			Spiel.stand.merker["double_zettel"] = true
			Spiel.stand.zaehle("klamotten")
			Aussehen.wende_an(f.figur, -1, Spiel.stand.kleidung, true)
			Ton.spiele("ausziehen", f.global_position, "koerper")
			if teil == "peruecke":
				Spiel.zone.tarnung.sprich(f, Texte.text("double.peruecke")))


## Ohne Verkleidung sagt es nur, für wen es ist
class Mikrofon extends Benutzbar:
	func _physics_process(_delta: float) -> void:
		aktiv = Tarnung.gilt() and Spiel.zone.tarnung.durchsage_rest <= 0.0
		grund = "" if Tarnung.gilt() else Texte.text("wort.double_mikro_zu")

	func hinweis(f: Node3D) -> String:
		return "" if Dreierwahl.offene() else super(f)

	func benutze(f: Node3D) -> void:
		super(f)
		Spiel.zone.tarnung.waehle_durchsage(self)
