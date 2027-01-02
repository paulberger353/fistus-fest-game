class_name Raecher
extends Gast
## Kommt wegen einer alten Geschichte vorbei (L-HUMOR-08): ruft, kämpft ein bisschen und ist danach quitt.
## Er setzt nie den letzten Schlag und geht jedem Boss, jeder Prügelei und jeder Szene sofort aus dem Weg.

enum Lage { KOMMT, RUFT, KAMPF, QUITT }

## Gerücht -> Kennung, Modell, Art
const WER := {"dixi": ["dixi", "gast_07", "meckerer"], "bierpong": ["pongmann", "gast_12", "meckerer"]}
## So nah kommt er, bevor er ruft
const RUFT_AB := 6.0
const TEMPO := 2.6
## Findet er so lange nicht zu ihm, lässt er es
const SUCHT := 40.0
const FAHNE := 6

var lage := Lage.KOMMT
## Weshalb er da ist
var wegen := ""
var _uhr := 0.0
var _kampfzeit := 0.0
var _fern := 0.0
var _bleibt := false
var _schimpfte := false
var _fahne: Array[MeshInstance3D] = []
var _spur: Array[Vector3] = []


## bleibt: Im freien Spiel feiert er danach mit.
static func neuer(wegen_: String, bleibt := false) -> Raecher:
	var g := Raecher.new()
	var w: Array = WER[wegen_]
	g.wegen = wegen_
	g._bleibt = bleibt
	g.kennung = w[0]
	g.art = w[2]
	g.nimm_modell(w[1])
	g.ton_farbe = HEMDEN[2]
	g.name_text = Texte.text("ruf.name." + wegen_)
	g.leben = Werte.zahl("zonen", "ruf.raecher_leben")
	g.leben_max = g.leben
	g.gibt_auf = false
	g.set_meta("ruf", true)
	return g


func _ready() -> void:
	super()
	ruf = "ruf.%s.kampf" % wegen
	if wegen == "dixi":
		_baue_fahne()


func stoert() -> bool:
	return lage != Lage.QUITT and not liegt


func _verhalten(delta: float) -> void:
	var f := Spiel.fistus
	if f == null or lage == Lage.QUITT:
		_uhr -= delta
		if lage == Lage.QUITT and _uhr > 0.0 and f:
			stehe()
			schaue_zu(f.global_position, delta)
			return
		super(delta)
		return
	_uhr += delta
	match lage:
		Lage.KOMMT:
			if abstand(f) < RUFT_AB and freie_bahn(f):
				_rufe()
			elif _uhr > SUCHT:
				zieh_ab()
			else:
				laufe_zu(f.global_position, TEMPO)
		Lage.RUFT:
			stehe()
			schaue_zu(f.global_position, delta)
			if _uhr > 1.4 and (not Ton.redet(self) or _uhr > 4.5):
				lage = Lage.KAMPF
				_kampfzeit = 0.0
				werde_wuetend()
		Lage.KAMPF: _kaempfe(f, delta)


func _rufe() -> void:
	lage = Lage.RUFT
	_uhr = 0.0
	sagt(Texte.text("ruf.%s.raecher" % wegen))
	figur.spiele("beleidigen", 0.0, "oben")


func _kaempfe(f: Fistus, delta: float) -> void:
	# Wer kotzt, krampft oder schäumt, hat andere Sorgen
	if Spiel.koerper.schaeumt or f.rausch.kotzt() or f.krampf_zeit > 0.0 or f.boden_zeit > 0.0:
		_abbrechen()
		stehe()
		schaue_zu(f.global_position, delta)
		return
	_kampfzeit += delta
	_fern = _fern + delta if abstand(f) > Werte.zahl("zonen", "ruf.raecher_weg") else 0.0
	if _kampfzeit > Werte.zahl("zonen", "ruf.raecher_dauer") or _fern > Werte.zahl("zonen", "ruf.raecher_weg_dauer") or _hat_genug():
		werde_quitt()
		return
	if not _schimpfte and (_kampfzeit > 9.0 or leben < leben_max * 0.5) and not Ton.redet(self):
		_schimpfte = true
		sagt(Texte.text("ruf.%s.kampf" % wegen))
	wuetend = true
	kaempfe(delta)


func _hat_genug() -> bool:
	return Spiel.koerper.leben <= Werte.zahl("zonen", "ruf.raecher_quitt_bei")


func baue_treffer(name_: String) -> Treffer:
	var t := super(name_)
	# Den letzten Schlag überlässt er anderen
	t.schaden = minf(Werte.zahl("zonen", "ruf.raecher_schlag"), maxf(Spiel.koerper.leben - 1.0, 0.0))
	t.wirft_um = false
	return t


func bei_erfolg(_name: String) -> void:
	if _hat_genug():
		werde_quitt()


## Genug gehauen: Jetzt sind sie quitt
func werde_quitt() -> void:
	if lage == Lage.QUITT or liegt:
		return
	_lass_ab()
	var satz := Texte.text("ruf.%s.quitt" % wegen)
	sagt(satz)
	_uhr = maxf(Ton.satzdauer(self, satz), Sprechblasen.dauer_fuer(satz)) + 0.3


## Etwas Größeres geht vor. Er sagt nichts und verzieht sich.
func zieh_ab() -> void:
	if lage != Lage.QUITT and not liegt:
		_lass_ab()
		_uhr = 0.0


func _lass_ab() -> void:
	lage = Lage.QUITT
	beruhige_dich()
	_leitung().laesst_ab(self)
	_leitung().gib_buehne(self)
	gibt_auf = true
	_geh()


func _geh() -> void:
	var p: Dictionary = Spiel.zone.freier_platz() if _bleibt else {}
	if p.is_empty():
		tut = Tut.GEHT
	else:
		# Ab jetzt gehört er zu den Gästen
		tut = Tut.ALLTAG
		steht_fest = true
		nimm_platz(p)


func nutze_filmriss(_anteil: float, _bis: float, _wartet: float) -> void:
	_abbrechen()
	werde_quitt()


## Seine Sätze hat er schon gesagt, einen Wutausbruch wie andere Gäste braucht er nicht
func _bei_treffer(t: Treffer) -> void:
	if lage == Lage.QUITT:
		super(t)
		return
	abgelenkt = 0.0
	if t.taeter == Spiel.fistus and not liegt and leben > 0.0 and lage != Lage.KAMPF:
		if lage == Lage.KOMMT:
			_rufe()
		lage = Lage.KAMPF
		_kampfzeit = 0.0
		werde_wuetend()


func _reagiere(_spricht := true, _heult := false) -> void:
	if lage == Lage.QUITT:
		super(_spricht, _heult)


func _bei_fall(t: Treffer) -> void:
	super(t)
	lage = Lage.QUITT
	_uhr = 0.0
	_leitung().gib_buehne(self)
	if wegen == "dixi" and not tot:
		sagt(Texte.text("dixi.liegt"))


func _aufgestanden() -> void:
	super()
	_geh()


# --- Klopapier am Schuh -------------------------------------------------------

## Sechs Blatt hängen aneinander und laufen dem Schuh hinterher
func _baue_fahne() -> void:
	var blatt := PlaneMesh.new()
	blatt.size = Vector2(0.11, 0.15)
	blatt.subdivide_depth = 1
	for i in FAHNE:
		var m := MeshInstance3D.new()
		m.mesh = blatt
		var s := StandardMaterial3D.new()
		s.albedo_color = Color("#e9e4da").darkened(0.03 * (i % 2))
		s.roughness = 1.0
		s.cull_mode = BaseMaterial3D.CULL_DISABLED
		m.material_override = s
		m.top_level = true
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(m)
		_fahne.append(m)


func _process(delta: float) -> void:
	super(delta)
	if _fahne.is_empty() or figur == null:
		return
	var knochen := figur.skelett.find_bone("RightFoot")
	if knochen < 0:
		return
	var fuss := (figur.skelett.global_transform * figur.skelett.get_bone_global_pose(knochen)).origin
	var boden := global_position.y + 0.012
	if _spur.is_empty():
		for i in FAHNE + 1:
			_spur.append(Vector3(fuss.x, boden, fuss.z) + global_basis.z * 0.15 * i)
	_spur[0] = Vector3(fuss.x, maxf(fuss.y - 0.07, boden), fuss.z)
	for i in range(1, _spur.size()):
		var weg := _spur[i] - _spur[i - 1]
		if weg.length() > 0.15:
			_spur[i] = _spur[i - 1] + weg.normalized() * 0.15
		_spur[i].y = move_toward(_spur[i].y, boden + 0.004 * (i % 2), delta * 0.8)
		var von := _spur[i - 1]
		var bis := _spur[i]
		var laengs := bis - von
		if laengs.length() > 0.02:
			_fahne[i - 1].global_transform = Transform3D(Basis.looking_at(laengs, Vector3.UP if absf(laengs.normalized().y) < 0.95 else Vector3.RIGHT), (von + bis) / 2.0)
