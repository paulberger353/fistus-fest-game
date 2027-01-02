class_name BackstageEntdeckungen
extends RefCounted
## Was im Backstage etwas tut, wenn man es anfasst, tritt oder anpinkelt. Tabelle im Pflichtenheft, Kapitel 14.

const OBEN := 2.8


static func stelle_auf(z: Zone) -> void:
	_kopf(z)
	_automat(z)
	_scheinwerfer(z)
	_discokugel(z)
	z.add_child(Torte.neue())
	z.add_child(Leinwand.neue())
	_thron(z)
	_kontrabass(z)
	_socke(z)
	_kabelboden(z)
	_ausguck(z)
	z.add_child(Nassziel.neues("kunde_vier", Vector3(2.62, 0.6, -3.55), Vector3(0.7, 0.5, 0.5)))
	var s := Spiegel.neu(Vector2(1.92, 1.13))
	s.name = "Schminkspiegel"
	s.position = Vector3(11.19, 1.58, 10.5)
	s.rotation_degrees.y = 90
	z.add_child(s)


static func _bild(name_: String, macht: Callable, schatten := false) -> Node3D:
	var n := Node3D.new()
	BackstageRaum.baue(n, "backstage_" + name_, hash(name_) % 997, macht, schatten)
	return n


# --- Was herunterkommt ------------------------------------------------------

static func _kopf(z: Zone) -> void:
	var k := Faellt.neu("backstage_kopf", Vector3(1.9, 2.4, 1.9), _bild("kopf", BackstageFlure.kopf, true), _bild("kopf_kaputt", BackstageFlure.kopf_kaputt), Vector3(16, 0.0, 0))
	k.schaden = 45.0
	k.umkreis = 1.5
	k.position = Vector3(16, 2.6, 0)
	k.rotation_degrees.y = -90
	z.add_child(k)
	BackstageAusstattung.netz(z, "kopfseil", Vector3.ZERO, func(kk: Kulisse) -> void:
		var stahl := Color("#8a8f98")
		kk.belag = Kulisse.METALL
		kk.rohr(Vector3(16, 5.2, -4.8), Vector3(16, 5.15, 0), 0.016, stahl, 5)
		kk.rohr(Vector3(16, 5.2, -4.8), Vector3(16, 1.0, -4.8), 0.016, stahl, 5)
		kk.quader(Vector3(16, 5.05, 0), Vector3(0.24, 0.16, 0.24), Color("#5a5e66"), 0.03)
		kk.quader(Vector3(16, 5.05, -4.8), Vector3(0.24, 0.16, 0.24), Color("#5a5e66"), 0.03)
		kk.belag = -1)
	var w := Faellt.Trittziel.new()
	w.name = "Winde"
	w.groesse = Vector3(0.7, 1.1, 0.5)
	w.position = Vector3(16.0, 0.0, -4.72)
	w.fertig = k.kaputt
	w.getreten.connect(func() -> void:
		Ton.spiele("winde_rasselt", w.global_position)
		k.loese())
	z.add_child(w)
	BackstageAusstattung.netz(z, "winde", Vector3(16.0, 0.42, -4.97), BackstageFlure.winde)


static func _scheinwerfer(z: Zone) -> void:
	for i in 2:
		var x: float = [33.5, 37.5][i]
		var s := Faellt.neu("backstage_strahler_%d" % (i + 1), Vector3(0.45, 1.1, 0.45), _bild("loser_strahler", BackstageLager.strahler), _bild("strahler_kaputt", BackstageLager.strahler_kaputt), Vector3(x, 0.0, -5.0))
		s.schaden = 45.0
		s.umkreis = 1.4
		s.klang = "glas_splittert"
		s.position = Vector3(x, OBEN + 0.02, -6.66)
		z.add_child(s)


## Trifft nur, wer etwas wirft
static func _discokugel(z: Zone) -> void:
	var d := Faellt.neu("backstage_discokugel", Vector3(0.62, 0.62, 0.62), _bild("discokugel", func(k: Kulisse) -> void:
		k.lage = Transform3D(Basis(), Vector3(0, 0.31, 0))
		BackstageZimmer.discokugel(k)), _bild("discokugel_kaputt", BackstageZimmer.discokugel_kaputt), Vector3(16, 0.0, 10))
	d.schaden = 20.0
	d.umkreis = 0.9
	d.klang = "glas_splittert"
	d.position = Vector3(16, 2.79, 10)
	z.add_child(d)


## Zwei Tritte, dann rumpeln vier Radler ins Fach
static func _automat(z: Zone) -> void:
	var a := Faellt.Trittziel.new()
	a.name = "Automat"
	a.groesse = Vector3(1.0, 1.9, 0.75)
	a.position = Vector3(4.1, 0, -2.475)
	a.tritte = 2
	a.klang = "automat_rumpelt"
	z.add_child(a)
	var v := Vorrat.neu("automat", Vector3(4.1, 0.32, -1.98), false)
	z.add_child(v)
	a.getreten.connect(func() -> void:
		for i in 4:
			v.platz(["flasche_radler"], Vector3(-0.27 + i * 0.18, 0, 0))
			v._fuelle(v.plaetze[-1])
		Ereignisse.schandtat.emit("zerstoeren", a.global_position, null))


# --- Was man benutzt --------------------------------------------------------

static func _thron(z: Zone) -> void:
	var b := Benutzbar.neu(Texte.text("wort.thron"), Vector3(27.35, 0.3, 2.5))
	b.ragt = 0.6
	b.benutzt.connect(func() -> void:
		var f := Spiel.fistus
		f.haende.greife(1.6, func() -> void:
			Spiel.koerper.drang = 0.0
			Ereignisse.schandtat.emit("thron", b.global_position, null)
			Ton.spiele("thron_fanfare", b.global_position)
			b.aktiv = false
			z.get_tree().create_timer(30.0, false).timeout.connect(func() -> void:
				if is_instance_valid(b):
					b.aktiv = true)))
	b.belegt = func() -> bool:
		var o := z.get_node_or_null("Abgang_thron_1") as Abgangsort
		return o != null and not o.frei()
	b.name = "Thron"
	b.add_to_group("klo")
	z.add_child(b)


static func _kontrabass(z: Zone) -> void:
	var b := Benutzbar.neu(Texte.text("wort.zupfen"), Vector3(17.0, 0.7, -8.45))
	b.name = "Kontrabass"
	b.ragt = 0.8
	b.set_meta("mal", 0)
	b.benutzt.connect(func() -> void:
		Spiel.fistus.haende.greife(0.35, func() -> void:
			var mal: int = b.get_meta("mal") + 1
			b.set_meta("mal", mal)
			Ton.spiele("kontrabass", b.global_position)
			if mal != 4:
				return
			# In der Kiste daneben wohnt jemand, er ist nur gerade nicht da
			Ton.spiele("kiste_klappt", b.global_position)
			var v := Vorrat.neu("garderobe", Vector3(17.45, 0.05, -8.3), false)
			v.platz(["schnaps"], Vector3(0, 0, -0.14)).platz(["schnaps"], Vector3(0, 0, 0.14))
			v.dauer = 9999.0
			z.add_child(v)
			BackstageAusstattung.netz(z, "besetzt", Vector3(17.23, 0.9, -8.5), func(k: Kulisse) -> void:
				BackstageRaum.zettel_mit(k, Texte.alle("wand.instrumente")[1], Vector2.ZERO, Vector2(0.4, 0.2), 4), 90)))
	z.add_child(b)


static func _socke(z: Zone) -> void:
	var ort := Vector3(14, 3.0, -9)
	var mit := BackstageAusstattung.netz(z, "socke_an", ort, BackstageZimmer.rauchmelder.bind(true))
	var ohne := BackstageAusstattung.netz(z, "socke_ab", ort, BackstageZimmer.rauchmelder.bind(false))
	ohne.visible = false
	var b := Benutzbar.neu(Texte.text("wort.abziehen"), ort + Vector3.DOWN * 0.45)
	b.name = "Socke"
	b.netz = mit
	b.benutzt.connect(func() -> void:
		Spiel.fistus.haende.greife(0.6, func() -> void:
			b.aktiv = false
			mit.visible = false
			ohne.visible = true
			Ton.spiele("rauchmelder", ort)
			for i in 2:
				LoseSache.wirf_hin(Sache.neu("joint"), ort + Vector3(0.1, -0.7, 0), Vector3(0.4 - 0.8 * i, 0.4, 0.3), 0.6)
			for r: Kaempfer in z.get_tree().get_nodes_in_group("figuren"):
				if r is Roadie and not r.liegt and not r.wuetend and BackstagePlan.raum_bei(r.global_position) == "raucher":
					r.sagt(Texte.zufall("roadie.piept"))
					r.geh_hinaus()))
	z.add_child(b)


static func _kabelboden(z: Zone) -> void:
	var v := Vorrat.neu("nest", Vector3(30.3, OBEN + 0.03, -9.35), false)
	v.platz(["flasche_braun"], Vector3(-0.35, 0, 0)).platz(["flasche_braun"], Vector3(-0.2, 0, 0.12)).platz(["tuetchen"], Vector3(0.1, 0.02, 0.1))
	z.add_child(v)


## Durchs Fernglas: Udo übt auf der Bühne seine Einsätze
static func _ausguck(z: Zone) -> void:
	var b := Benutzbar.neu(Texte.text("wort.schauen"), Vector3(41.2, OBEN + 0.9, -7.35))
	b.name = "Fernglas"
	b.benutzt.connect(func() -> void: Fernblick.zeige(z))
	z.add_child(b)


# --- Teile mit eigener Regel ------------------------------------------------

## „NUR FÜR UDO". Essen heilt, alles andere ist eine Schandtat.
class Torte extends Zerstoerbar:
	var teil: Benutzbar

	static func neue() -> Torte:
		var t := Torte.new()
		t.kennung = "torte"
		t.groesse = Vector3(0.6, 0.52, 0.6)
		t.art = "torte"
		t.klang = "platschen"
		t.anpinkelbar = true
		t.kippt = 0.0
		t.position = Vector3(7.55, 0.93, 2.02)
		t.name = "Torte"
		return t

	func _ready() -> void:
		mit(BackstageEntdeckungen._bild("torte", BackstageZimmer.torte))
		super()
		teil = Benutzbar.neu(Texte.text("wort.essen_torte"), Vector3(0, 0.2, 0), _iss)
		teil.ragt = 0.2
		teil.aktiv = not kaputt
		add_child(teil)
		if kaputt:
			_werde_brei()

	func nimm_treffer(t: Treffer) -> bool:
		if kaputt:
			return false
		zerstoere(t.taeter == Spiel.fistus)
		return true

	func zerstoere(durch_fistus: bool) -> void:
		super(durch_fistus)
		_werde_brei()

	func _iss() -> void:
		Spiel.fistus.haende.greife(1.1, func() -> void:
			if kaputt:
				return
			Spiel.koerper.leben = minf(Spiel.koerper.leben + 15.0, Werte.zahl("fistus", "leben.start"))
			Ton.spiele("kauen", global_position)
			kaputt = true
			collision_layer = 0
			Ereignisse.zerstoert.emit(kennung, global_position)
			_werde_brei())

	func _werde_brei() -> void:
		if teil:
			teil.aktiv = false
		for n: Node in _modell.get_children():
			n.queue_free()
		_modell.add_child(BackstageEntdeckungen._bild("torte_kaputt", func(k: Kulisse) -> void:
			k.walze(Vector3.ZERO, 0.3, 0.02, Color("#8a8f98"), 16)
			for i in 22:
				var w := k.zufall.randf() * TAU
				var r := k.zufall.randf_range(0.02, 0.24)
				k.kugel(Vector3(cos(w) * r, 0.05 + k.zufall.randf() * 0.05, sin(w) * r), k.zufall.randf_range(0.03, 0.07), k.schwanke([Color("#f0c8d8"), Color("#fff4e8"), Color("#e0a882"), Color("#e8c45a")][i % 4], 0.1), 5)
			k.quader(Vector3(0.1, 0.1, 0.12), Vector3(0.2, 0.05, 0.03), Color("#22222a"), 0.01, 30)))


## Udos Porträt. Ein Tritt oder Fistus' Kopf reißt ein Loch hinein, das bleibt.
class Leinwand extends Zerstoerbar:
	static func neue() -> Leinwand:
		var l := Leinwand.new()
		l.kennung = "portraet_loch"
		l.name = "Leinwand"
		l.groesse = Vector3(1.9, 2.9, 0.1)
		l.klang = "stoff_reisst"
		l.position = Vector3(16, 0.45, 14.93)
		return l

	func _kippe() -> void:
		kaputt = true
		collision_layer = 0
		if _modell:
			return
		mit(BackstageEntdeckungen._bild("portraet_loch", func(k: Kulisse) -> void:
			k.stelle(Vector3(0, 1.25, -0.2), 180)
			var rand := PackedVector2Array()
			for i in 14:
				rand.append(Vector2.from_angle(TAU * i / 14.0) * (0.25 if i % 2 else 0.19) * Vector2(1.0, 1.15))
			k.vieleck(rand, 0.0, Color("#140a14"))
			# Die Fetzen stehen nach vorn ab, dahinter hängt loses Garn
			for i in 7:
				var w := TAU * (i * 2 + 1) / 14.0
				var u := Vector2.from_angle(w)
				var q := Vector2(-u.y, u.x) * 0.055
				var a := u * 0.24
				var s := u * k.zufall.randf_range(0.3, 0.38)
				var ton := k.schwanke([Color("#e0a882"), Color("#ff8fd0"), Color("#e8c45a")][i % 3], 0.1)
				k.dreieck(Vector3(a.x + q.x, a.y + q.y, 0.004), Vector3(s.x, s.y - 0.03, 0.07), Vector3(a.x - q.x, a.y - q.y, 0.004), ton.darkened(0.1))
				k.dreieck(Vector3(a.x - q.x, a.y - q.y, 0.004), Vector3(s.x, s.y - 0.03, 0.07), Vector3(a.x + q.x, a.y + q.y, 0.004), Color("#d8cdb8"))))

	## Fistus ist mit dem Kopf durch, ohne dass es als Schandtat zählt
	func reiss() -> void:
		if not kaputt:
			_kippe()
			Ereignisse.zerstoert.emit(kennung, global_position)

	func _lege_um(_weg := Vector3.BACK) -> void:
		pass


## Reagiert nur auf den Strahl, einmal
class Nassziel extends Zerstoerbar:
	static func neues(art_: String, ort: Vector3, groesse_: Vector3) -> Nassziel:
		var n := Nassziel.new()
		n.kennung = "nass_" + art_
		n.art = art_
		n.name = art_
		n.position = ort
		n.groesse = groesse_
		n.anpinkelbar = true
		return n

	func nimm_treffer(_t: Treffer) -> bool:
		return false

	func pinkel_an(delta: float) -> void:
		if not anpinkelbar:
			return
		_nass += delta
		if _nass >= Werte.zahl("fistus", "drang.treffen"):
			anpinkelbar = false
			Ereignisse.schandtat.emit(art, global_position, null)
