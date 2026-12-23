class_name Auflegen
extends Zwischenszene
## Nach dem Sieg: Das Schild heißt um, dann legt Fistus eine herumliegende Platte auf.

var schild: Label3D
var pult := Vector3.ZERO
var _kamera: Camera3D
var _figur: Figur
var _teil := 0


func _init() -> void:
	super()
	kennung = "auflegen"


func _spiele() -> void:
	_kamera = Camera3D.new()
	Spiel.zone.add_child(_kamera)
	_kamera.fov = 50.0
	_kamera.look_at_from_position(Vector3(0, 4.2, -10.0), Vector3(0, 4.6, -19.0))
	_kamera.make_current()
	Ton.spiele("neon_brummt")


func _schritt(_delta: float) -> void:
	var bis := Werte.zahl("szenen", "dauer.schild")
	var lied := Werte.zahl("szenen", "dauer.lied")
	if _teil == 0 and zeit >= bis * 0.4:
		_teil = 1
		Ton.spiele("neonbuchstabe_faellt")
		schild.text = Texte.text("schild.ende")
	elif _teil == 1 and zeit >= bis:
		_teil = 2
		_figur = Figur.spielfigur("fistus")
		Flecken.bereite(_figur)
		_figur.process_mode = Node.PROCESS_MODE_ALWAYS
		_figur.position = pult + Vector3(0, 0, -1.1)
		_figur.rotation.y = PI
		Spiel.zone.add_child(_figur)
		Aussehen.wende_an(_figur)
		Aussehen.joint(_figur, true)
		_figur.spiele("aufheben", 1.6)
		_kamera.look_at_from_position(pult + Vector3(1.6, 2.2, 3.4), pult + Vector3(0, 1.2, -0.6))
	elif _teil == 2 and zeit >= bis + 1.8:
		_teil = 3
		_figur.spiele("benutzen", 1.0)
		Ton.spiele("nadel_knistern")
	elif zeit >= bis + lied:
		ende()


func _ergebnis() -> void:
	schild.text = Texte.text("schild.ende")
	if _figur:
		_figur.queue_free()
	Spiel.zone.beginne_party()
	_kamera.queue_free()
