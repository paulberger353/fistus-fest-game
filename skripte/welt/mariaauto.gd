class_name MariaAuto
extends Node3D
## Marias weißer Wagen auf dem Vorplatz. Maria ist etwa 20. Wer einsteigt, fährt mit (skripte/ablauf/mariafahrt.gd),
## so oft er will. Jede Fahrt gibt Pegel. Der Wagen zeigt nach +z, die Fahrerin sitzt bei +x.

const RAEDER := [Vector3(0.79, 0.345, 1.33), Vector3(-0.79, 0.345, 1.33), Vector3(0.79, 0.345, -1.34), Vector3(-0.79, 0.345, -1.34)]
const LENKRAD := Vector3(0.37, 0.84, 0.16)
## Teile ohne Flecken und Kratzer
const SAUBER := ["linie", "haeufchen", "pillen", "bonbondose", "gesichtchen", "schaum", "tropfen", "duftbaum"]
## Neigung des Lenkrads in Grad, unten näher an der Fahrerin
const LENKRAD_NEIGUNG := 25.0

static var _netze := {}

var zone: Zone
var maria: Sitzfigur
var tuer: Benutzbar

var _lenkrad: Basis
var _uhr := 0.0
var _hin := 0.0
var _naechstes_blinzeln := 2.0
## So lange starrt sie noch auf den, der gegen ihren Wagen haut
var _schreck := 0.0
var stimme := "maria"
var _stoss: Tween


static func neu(zone_: Zone, ort: Vector3, dreh: float) -> MariaAuto:
	var a := MariaAuto.new()
	a.zone = zone_
	a.position = ort
	a.rotation_degrees.y = dreh
	return a


## Ein Teil aus den Modellen von quellen/maria.py mit den Materialien des Spiels
static func teil(datei: String, name_: String) -> MeshInstance3D:
	var alles: Node = load("res://modelle/maria_%s.glb" % datei).instantiate()
	var m: MeshInstance3D = alles.find_child(name_, true, false)
	m.owner = null
	m.get_parent().remove_child(m)
	alles.free()
	Materialien.anwenden(m)
	mache_stumpf(m, "Matt" if name_ in SAUBER else ("Lack" if datei == "wagen" else "Gebraucht"))
	return m


## Tauscht das glatte Material des Spiels gegen ein stumpfes
static func mache_stumpf(wurzel: Node, stoff: String) -> void:
	for n: MeshInstance3D in wurzel.find_children("*", "MeshInstance3D", true, false) + ([wurzel] if wurzel is MeshInstance3D else []):
		for i in n.mesh.get_surface_count():
			if n.get_surface_override_material(i) == Materialien.hole("Farbe"):
				n.set_surface_override_material(i, Materialien.hole(stoff))


static func lenkrad_lage(einschlag := 0.0) -> Transform3D:
	return Transform3D(Basis(Vector3.RIGHT, deg_to_rad(LENKRAD_NEIGUNG)) * Basis(Vector3.BACK, einschlag), LENKRAD)


## Hände der Fahrerin am Kranz, winkel in Grad ab der Mitte oben, links positiv
static func halte_lenkrad(wer: Sitzfigur, seite: String, winkel: float, einschlag := 0.0) -> void:
	var lage := lenkrad_lage(einschlag)
	var w := deg_to_rad(winkel)
	var kranz := Vector3(sin(w), cos(w), 0)
	var entlang := Vector3(cos(w), -sin(w), 0)
	# Die Finger fassen von außen um den Kranz, der Handrücken zeigt zur Fahrerin
	var finger := lage.basis * (Vector3(0, 0, 0.92) - kranz * 0.18)
	var daumen := lage.basis * (-entlang if seite == "links" else entlang)
	daumen = daumen if daumen.y > 0.0 or absf(daumen.y) < 0.2 else -daumen
	wer.greife(seite, "lenkrad", lage * (kranz * 0.183), finger, finger.cross(daumen) * (-1.0 if seite == "links" else 1.0))


func _ready() -> void:
	_baue_wagen()
	maria = Sitzfigur.neu("maria")
	add_child(maria)
	for m: GeometryInstance3D in maria.find_children("*", "GeometryInstance3D", true, false):
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		m.visibility_range_end = Werte.zahl("szenen", "maria.fein_bis")
	var schild := Label3D.new()
	schild.name = "Schild"
	schild.text = Texte.text("maria.name")
	schild.font = Flaechen.schrift("blase")
	schild.font_size = 48
	schild.pixel_size = 0.0035
	schild.outline_size = 14
	schild.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	schild.position = Vector3(0.45, 1.86, -0.2)
	add_child(schild)
	var licht := OmniLight3D.new()
	licht.position = Vector3(0.12, 1.36, 0.10)
	licht.light_color = Color("#ffdca8")
	licht.light_energy = 0.9
	licht.omni_range = 1.5
	add_child(licht)
	var fest := Blech.new()
	fest.auto = self
	var form := CollisionShape3D.new()
	var kasten := BoxShape3D.new()
	kasten.size = Vector3(1.86, 1.55, 4.36)
	form.shape = kasten
	form.position.y = 0.775
	fest.collision_layer = Kaempfer.EBENE_WELT
	fest.add_child(form)
	add_child(fest)
	tuer = Tuergriff.new()
	tuer.auto = self
	tuer.wort = Texte.text("wort.einsteigen")
	# An der Fahrerseite, neben Maria
	tuer.position = Vector3(0.98, 0.75, 0.0)
	tuer.ragt = 0.6
	tuer.benutzt.connect(_steige_ein)
	add_child(tuer)
	_bewege(0.0)


## Alles Starre wird zwei Netze mit je drei Materialien. Hier zählt alles Stumpfe als Lack, das spart Zeichenaufrufe.
## Weiter weg ersetzen ihn, den Innenraum und Maria zwei eigene grobe Netze. Von selbst vereinfacht fehlen auf zehn Meter die Räder.
func _baue_wagen() -> void:
	if _netze.is_empty():
		var aussen: Array = [[teil("wagen", "wagen"), Transform3D.IDENTITY]]
		for r: Vector3 in RAEDER:
			aussen.append([teil("wagen", "rad"), Transform3D(Basis(Vector3.UP, 0.0 if r.x > 0.0 else PI), r)])
		_netze["Wagen"] = _verschmelze(aussen)
		_netze["Innen"] = Netzstufen.rechne(_verschmelze([[teil("innen", "innen"), Transform3D.IDENTITY], [teil("innen", "kram"), Transform3D.IDENTITY], [teil("innen", "lenkrad"), lenkrad_lage()],
			[teil("innen", "knopf"), Transform3D(Basis.IDENTITY, Fahrtbuehne.KNOPF)], [teil("innen", "duftbaum"), Transform3D(Basis.IDENTITY, Fahrtbuehne.SPIEGEL)]]), [7.0], [0.45])
		for fern: String in ["fern", "weit"]:
			_netze[fern.capitalize()] = _verschmelze([[teil("fern", fern), Transform3D.IDENTITY]])
	var fein_bis := Werte.zahl("szenen", "maria.fein_bis")
	var fern_bis := Werte.zahl("szenen", "maria.fern_bis")
	var weiten := {"Wagen": [0.0, fein_bis], "Innen": [0.0, fein_bis], "Fern": [fein_bis, fern_bis], "Weit": [fern_bis, 0.0]}
	for name_: String in _netze:
		var m := MeshInstance3D.new()
		m.name = name_
		m.mesh = _netze[name_]
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		m.visibility_range_begin = weiten[name_][0]
		m.visibility_range_end = weiten[name_][1]
		add_child(m)
	var schatten := MeshInstance3D.new()
	var klotz := BoxMesh.new()
	klotz.size = Vector3(1.7, 1.0, 4.1)
	schatten.mesh = klotz
	schatten.position.y = 0.72
	schatten.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
	add_child(schatten)


static func _verschmelze(teile: Array) -> ArrayMesh:
	var sammler := {}
	for t: Array in teile:
		var m: MeshInstance3D = t[0]
		for i in m.mesh.get_surface_count():
			var stoff := m.get_surface_override_material(i)
			if stoff in [Materialien.hole("Spiegel"), Materialien.hole("Gebraucht"), Materialien.hole("Matt")]:
				stoff = Materialien.hole("Lack")
			if not sammler.has(stoff):
				sammler[stoff] = SurfaceTool.new()
			sammler[stoff].append_from(m.mesh, i, t[1])
		m.free()
	var netz := ArrayMesh.new()
	for stoff: Material in sammler:
		sammler[stoff].commit(netz)
		netz.surface_set_material(netz.get_surface_count() - 1, stoff)
	return netz


func _process(delta: float) -> void:
	_uhr += delta
	_bewege(delta)


## Sie wippt zur Musik aus dem Club, trommelt auf dem Lenkrad und schaut zu Fistus, wenn er kommt
func _bewege(delta: float) -> void:
	if maria == null:
		return
	var f := Spiel.fistus
	var ziel := 0.0
	if f and f.global_position.distance_to(global_position) < Werte.zahl("szenen", "maria.blickweite"):
		var zu := to_local(f.kopf() if f.has_method("kopf") else f.global_position + Vector3.UP * 1.6) - maria.augenort()
		ziel = clampf(rad_to_deg(atan2(zu.x, zu.z)), -75.0, 80.0)
	_hin = lerpf(_hin, ziel, 1.0 - exp(-4.0 * delta))
	var takt := _uhr * TAU * 1.1
	maria.brust = Vector3(1.5 * sin(takt), _hin * 0.12, 1.6 * sin(takt * 0.5))
	maria.hals = Vector3(2.0 * sin(takt + 0.4), _hin * 0.22, 0)
	maria.nicken = Vector3(3.0 * sin(takt + 0.8), _hin * 0.34, 4.0 * sin(takt * 0.5))
	maria.blick = Vector2(0, clampf(_hin * 0.30, -26.0, 26.0))
	_naechstes_blinzeln -= delta
	maria.lider = 1.0 if _naechstes_blinzeln < 0.12 else 0.12
	if _naechstes_blinzeln <= 0.0:
		_naechstes_blinzeln = 2.4 + 1.8 * absf(sin(_uhr * 3.1))
	_schreck = maxf(_schreck - delta, 0.0)
	if _schreck > 0.0:
		maria.lider = -0.5
		maria.nicken.z += 9.0 * sin(_schreck * 26.0) * minf(_schreck, 0.6)
		maria.brust.x -= 7.0 * minf(_schreck, 1.0)
	maria.miene("laecheln", 0.0 if _schreck > 0.0 else 0.45 + 0.4 * clampf(absf(_hin) / 50.0, 0.0, 1.0))
	halte_lenkrad(maria, "rechts", -52.0)
	halte_lenkrad(maria, "links", 58.0)
	maria.richte_aus()


func kopf() -> Vector3:
	return to_global(maria.augenort()) + Vector3.UP * 0.35


## Der Wagen federt, Maria fährt zusammen, hupt und schimpft
func haut_drauf(t: Treffer) -> void:
	var seite := signf(to_local(t.taeter.global_position).x) if t.taeter else 1.0
	Ton.spiele("autotuer", global_position)
	Ereignisse.wucht.emit(0.0, Werte.zahl("kampf", "wucht.wackeln_leicht"))
	if _stoss:
		_stoss.kill()
	_stoss = create_tween()
	_stoss.tween_property(self, "rotation:z", 0.05 * seite, 0.07)
	_stoss.tween_property(self, "rotation:z", 0.0, 1.0).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
	if _schreck > 0.4:
		return
	_schreck = 2.2
	Ton.spiele("bus_hupt", global_position, "einrichtung")
	Ereignisse.sprechblase.emit(self, Texte.zufall("maria.geschlagen"), 0.0)


## Beliebig oft, nicht in Prüfung, Kampf oder einer anderen Szene
func darf_einsteigen() -> bool:
	var f := Spiel.fistus
	if f == null or Spiel.szene != null or zone == null:
		return false
	return zone.lage in [zone.Lage.VORPLATZ, zone.Lage.FREI, zone.Lage.OFFEN] and not zone._verfolgt() and f.ist_frei() and not f.in_pruefung and f.angriffe.gepackter == null


func _steige_ein() -> void:
	if not darf_einsteigen():
		return
	Mariafahrt.new().starte(zone)


## Karosserie: Schläge gehen an Maria weiter
class Blech extends StaticBody3D:
	var auto: MariaAuto
	var _pause := 0.0

	func _physics_process(delta: float) -> void:
		_pause -= delta

	func nimm_treffer(t: Treffer) -> bool:
		if _pause > 0.0 or t.taeter != Spiel.fistus:
			return false
		_pause = 0.3
		auto.haut_drauf(t)
		# Zählt nicht als Treffer, sonst ginge die Flasche in der Hand kaputt
		return false


class Tuergriff extends Benutzbar:
	var auto: MariaAuto

	func hinweis(_fistus: Node3D) -> String:
		return wort if auto.darf_einsteigen() else ""
