class_name Karte
extends Node3D
## Der vollgekritzelte Bierdeckel in Fistus' Hand: Mit der Kartentaste hält er ihn sich vors Gesicht und kann dabei gehen.
## Merkt sich nebenbei, wo er schon war und was er abseits des Wegs gefunden hat.

const BREIT := 0.40
## Ruhepunkt vor der Kamera und Versteck unter dem Bild
const VORN := Vector3(0.0, 0.018, -0.43)
const UNTEN := Vector3(0.10, -0.62, -0.38)
## Hand hinter der rechten Kante, der Daumen liegt vorn: [Ort zur Mitte des Deckels, Drehung in Grad]
const GRIFF := [Vector3(0.232, -0.105, 0.045), Vector3(38, 14, -64)]

var fistus: Fistus
var offen := false
## 0 ist weggesteckt, 1 vor dem Gesicht
var anteil := 0.0

var _bild: Kartenbild
var _flaeche: SubViewport
var _uhr := 0.0
var _suche := 0.0


func _ready() -> void:
	visible = false


## Räume und Funde gelten je Haus, die Bühne ist das Haus vom Club.
static func haus(nummer: int) -> String:
	return "2" if nummer == 4 else str(nummer)


static func besucht(nummer: int) -> Array:
	var alle: Dictionary = Spiel.stand.dauerhaft.karte
	if not alle.has(haus(nummer)):
		alle[haus(nummer)] = []
	return alle[haus(nummer)]


func grundriss() -> Grundriss:
	var z := Spiel.zone
	return z.bau.riss if z and z.bau else null


## Nur mit freier rechter Hand, nicht im Kampf und nicht in einer Szene
func darf() -> bool:
	return Spiel.szene == null and fistus.kann_steuern() and not Spiel.kampf.laeuft() and not fistus.in_pruefung and fistus.angriffe.gepackter == null \
		and fistus.raserei_zeit <= 0.0 and fistus.getroffen_zeit <= 0.0 and (fistus.handlung.is_empty() or fistus.handlung.name == "rauchen") and fistus.angriffe.gehalten < 0.0


func schalte() -> void:
	if offen:
		stecke_weg()
	elif Spiel.kampf.laeuft():
		_melde("gesperrt.karte_kampf")
	elif grundriss() == null or grundriss().raeume.is_empty():
		_melde("gesperrt.karte_leer")
	elif darf():
		offen = true
		_baue()
		_zeichne()
		Ton.spiele("pappe", null, "koerper")


func stecke_weg() -> void:
	if offen:
		offen = false
		Ton.spiele("pappe", null, "koerper")


func _melde(name_: String) -> void:
	if Spiel.zone and Spiel.zone.anzeige:
		Spiel.zone.anzeige.hilfen.rueckmeldung.gesperrt(Texte.text(name_))


func _process(delta: float) -> void:
	_uhr += delta
	_suche -= delta
	if _suche <= 0.0:
		_suche = 0.2
		_schau_dich_um()
		if offen:
			_zeichne()
	if Input.is_action_just_pressed("karte") and (offen or fistus.kann_steuern()):
		schalte()
	if offen and not darf():
		stecke_weg()
	anteil = move_toward(anteil, 1.0 if offen else 0.0, delta * (4.0 if offen else 6.0))
	visible = anteil > 0.01
	if visible:
		transform = lage()


## Lage des Deckels vor der Kamera. Beim Gehen wippt er mit, im Rausch schwankt er.
func lage() -> Transform3D:
	var f := smoothstep(0.0, 1.0, anteil)
	var tempo := Vector2(fistus.velocity.x, fistus.velocity.z).length()
	var takt := fistus.weg() * TAU / 1.5
	var wippen := Vector3(sin(takt) * 0.006, -absf(cos(takt)) * 0.009, 0) * clampf(tempo / 3.6, 0.0, 1.2)
	var suff := minf(Spiel.koerper.pegel, 100.0) / 100.0
	wippen += Vector3(sin(_uhr * 0.9), sin(_uhr * 1.3 + 1.0), 0) * (0.002 + 0.010 * suff)
	var dreh := Vector3(-58.0 * (1.0 - f) - 3.0, 12.0 * (1.0 - f), 1.5 + sin(_uhr * 0.7) * (0.6 + 2.5 * suff))
	return Transform3D(Basis.from_euler(dreh * (PI / 180.0)), UNTEN.lerp(VORN, f) + wippen)


## Wo die rechte Hand den Deckel hält, vor der Kamera: [Ort, Drehung in Grad]
func hand() -> Array:
	var t := lage()
	return [t * (GRIFF[0] as Vector3), GRIFF[1]]


func _baue() -> void:
	if _bild:
		_bild.stelle_ein(grundriss())
		return
	_flaeche = SubViewport.new()
	_flaeche.size = Vector2i(Kartenbild.GROESSE)
	_flaeche.transparent_bg = true
	_flaeche.disable_3d = true
	_flaeche.render_target_update_mode = SubViewport.UPDATE_DISABLED
	add_child(_flaeche)
	_bild = Kartenbild.new()
	_bild.stelle_ein(grundriss())
	_flaeche.add_child(_bild)
	var stoff := StandardMaterial3D.new()
	stoff.albedo_texture = _flaeche.get_texture()
	stoff.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
	stoff.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	# Ein Rest Kneipenlicht, sonst leuchtet die Pappe wie ein Bildschirm
	stoff.albedo_color = Color("#d8cbbd")
	stoff.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	var vorn := QuadMesh.new()
	vorn.size = Vector2(BREIT, BREIT * Kartenbild.GROESSE.y / Kartenbild.GROESSE.x)
	_haenge(vorn, stoff, 0.0)
	var pappe := BoxMesh.new()
	pappe.size = Vector3(vorn.size.x * 0.93, vorn.size.y * 0.93, 0.004)
	_haenge(pappe, Bau.stoff(Color("#b08f62")), -0.003)


func _haenge(netz: Mesh, stoff: Material, z: float) -> void:
	var m := MeshInstance3D.new()
	m.mesh = netz
	m.material_override = stoff
	m.position.z = z
	m.layers = Aussehen.EBENE_ICH
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(m)


func _zeichne() -> void:
	var z := Spiel.zone
	if _bild == null or z == null:
		return
	_bild.titel = Texte.text("zone.%d" % z.nummer)
	_bild.besucht = besucht(z.nummer)
	_bild.gefunden = Spiel.stand.dauerhaft.entdeckt
	_bild.ich = fistus.global_position
	_bild.blick = fistus.vorn()
	# Die Marke schwebt über dem Ziel, die Karte braucht seinen Boden
	_bild.ziel = z.wegziel() - Vector3.UP * 1.5
	_bild.queue_redraw()
	_flaeche.render_target_update_mode = SubViewport.UPDATE_ONCE


func _schau_dich_um() -> void:
	var riss := grundriss()
	if riss == null or not fistus.is_inside_tree():
		return
	var ort := fistus.global_position
	var hier := riss.raum_bei(ort)
	if not hier.is_empty():
		Spiel.stand.merke(besucht(Spiel.zone.nummer), hier)
	for e in riss.entdeckungen:
		if ort.distance_to(e.ort) <= e.umkreis and Spiel.stand.merke(Spiel.stand.dauerhaft.entdeckt, e.name):
			var alle := riss.entdeckungen.filter(func(x: Dictionary) -> bool: return x.name in Spiel.stand.dauerhaft.entdeckt).size()
			Ereignisse.entdeckt.emit(e.name, alle, riss.entdeckungen.size())
