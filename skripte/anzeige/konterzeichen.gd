class_name Konterzeichen
extends Node3D
## Warmgelber Stern an der Schlaghand: Er wächst beim Ausholen und steht im Konterfenster groß und ruhig da.
## Er fragt seinen Gegner in jedem Schritt selbst, deshalb bleibt nach Abbruch, Tod oder Szene nie einer stehen.

const FARBE := Color("#ffd98a")
## Breite in Metern: am Anfang, kurz vor dem Fenster, im Fenster
const KLEIN := 0.10
const MITTEL := 0.22
const GROSS := 0.34
## So breit ist das Netz von Stern.neu()
const NETZ := 0.84

var gegner: Gegner
var hand := "Right"
var im_fenster := false

var _stern: MeshInstance3D
var _kappe: Kappenschild


static func neu(g: Gegner) -> Konterzeichen:
	var z := Konterzeichen.new()
	z.gegner = g
	z.top_level = true
	z.visible = false
	# In einer Szene steht das Spiel still, auch dann muss der Stern verschwinden
	z.process_mode = Node.PROCESS_MODE_ALWAYS
	z._stern = Stern.neu()
	z._stern.visible = true
	z._stern.material_override.albedo_color = FARBE * 1.3
	z.add_child(z._stern)
	return z


## Ein neues Ausholen beginnt
func beginne(clip: String) -> void:
	hand = "Left" if clip in ["schlag_links", "hieb_links", "werfen_links"] else "Right"
	im_fenster = false


func _physics_process(_delta: float) -> void:
	var f := Spiel.fistus
	var k: Konter = f.angriffe.konter if f else null
	if k == null or not gegner.konterbar() or not k.moeglich() or not k.erreicht(gegner):
		visible = false
		return
	if not visible and Spiel.zone and Spiel.zone.krawatte:
		Spiel.zone.krawatte.hinweis("konter")
	visible = true
	global_position = gegner.figur.handort(hand) if gegner.figur else gegner.mitte()
	_stern.visible = gegner.zeigt_stern()
	var davor := im_fenster
	im_fenster = gegner.im_konterfenster()
	zeige(gegner.konter_anteil(), im_fenster)
	if im_fenster:
		k.leuchte()
		if not davor:
			Ton.spiele("schritt_holz", global_position, "koerper")
	_zeige_kappe(im_fenster and int(Spiel.stand.dauerhaft.konter) < int(Konter.wert("kappe_bis")))


func zeige(anteil: float, gross: bool) -> void:
	_stern.scale = Vector3.ONE * (GROSS if gross else lerpf(KLEIN, MITTEL, anteil)) / NETZ


## Die ersten Male hängt die Taste gleich daneben
func _zeige_kappe(an: bool) -> void:
	if an and _kappe == null:
		_kappe = Kappenschild.neu("{taste:treten}", 0.1)
		_kappe.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		_kappe.no_depth_test = true
		_kappe.position = Vector3(0, 0.26, 0)
		add_child(_kappe)
	if _kappe:
		_kappe.visible = an
