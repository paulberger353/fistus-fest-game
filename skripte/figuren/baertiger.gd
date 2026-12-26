class_name Baertiger
extends Sitzschlaefer
## Schläft seit Tagen auf dem Sofa in der Chill-Ecke. Nichts weckt ihn, auch kein Feuer: Danach ist er nur schwarz.
## In seiner Jacke steckt ein Joint.

const VOR := Vector3(0, 0.1, -0.32)
const RUSS := Color("#231d1b")

var verrusst := false


static func neuer_baertiger() -> Baertiger:
	var b := Baertiger.new()
	b.richte_ein("baertiger", "baertiger")
	return b


func _ready() -> void:
	super()
	# Er sitzt vorn auf der Kante und höher als auf einem Stuhl, sonst stecken seine Beine im Polster.
	# Verschoben wird das Modell, die Figur selbst rückt jedes Bild auf ihren Kämpfer zurück.
	(figur.get_child(0) as Node3D).position += VOR
	durchsucht = Spiel.stand.merker.get("baertiger_leer", false)


func _physics_process(delta: float) -> void:
	super(delta)
	if not verrusst and Spiel.zone and Spiel.zone.hat_kennung_zerstoert(Brennbar.RUSS + "sofa"):
		schwaerze()


func schwaerze() -> void:
	verrusst = true
	for m: MeshInstance3D in figur.skelett.find_children("*", "MeshInstance3D", true, false):
		var stoff := StandardMaterial3D.new()
		stoff.vertex_color_use_as_albedo = true
		stoff.albedo_color = RUSS.lightened(0.42)
		stoff.roughness = 1.0
		m.material_override = stoff


func hinweis(_f: Node3D) -> String:
	return "" if durchsucht else Texte.text("wort.durchsuchen")


## Er merkt nichts, darum zählt es immer als heimlich.
func benutze(f: Node3D) -> void:
	if durchsucht:
		return
	f.haende.wuehle(Werte.zahl("welt", "klauen.durchsuchen"), func() -> void:
		if durchsucht:
			return
		durchsucht = true
		Spiel.stand.merker["baertiger_leer"] = true
		Ereignisse.schandtat.emit("klauen_heimlich", global_position, null)
		f.haende.nimm(Sache.neu("joint")), "aufheben_boden", 0.0)


func hinweis_halten() -> String:
	return ""
