class_name TripIngo
extends Gegner
## Einer der drei Ingos im Trip. Zwei zerplatzen, der dritte ist der Pappaufsteller und hält alles aus.

signal getroffen(echt: bool)
## Ein falscher zerplatzt, dem echten fällt ab und zu etwas aus der Tasche
signal verliert(anzahl: int)

var echt := false
## So lange ist ein falscher noch Konfetti
var weg := 0.0
## Udo ist am Ende: Falsche kommen nicht wieder, der echte schlägt nicht mehr
var fertig := false
var _uhr := 0.0
var _eingesteckt := 0


static func neu(echt_: bool, ort: Vector3) -> TripIngo:
	var i := TripIngo.new()
	i.echt = echt_
	i.position = ort
	i.name_text = "DJ Udo"
	i.stimme = "ingo"
	i.angriff_datei = "bosse"
	i.angriffe = ["trip_ingo"]
	i.ruf = "ingo.pose"
	i.gibt_auf = false
	i.nicht_packbar = true
	# Zählt nicht zum Platz im Kreis der Angreifer
	i.ist_boss = true
	return i


func _ready() -> void:
	super()
	figur = Figur.spielfigur("udo", Color.WHITE, "DJ Udo")
	figur.scale = Vector3.ONE * 1.04
	add_child(figur)
	if echt:
		# Er ist aus Pappe: immer dieselbe Pose, auch beim Laufen
		figur.grundhaltung = "pose_starr"
		figur.gangart = "pose_starr"
	werde_wuetend()


func clip_fuer(_name: String) -> String:
	return "staender"


func kampftempo() -> float:
	return Werte.zahl("bosse", "ingo.tempo") * (0.9 if echt else 0.7)


func _verhalten(delta: float) -> void:
	if fertig:
		stehe()
		if echt:
			_wanke(delta)
		return
	if weg > 0.0:
		weg -= delta
		if weg <= 0.0:
			_erscheine()
		return
	super(delta)
	if echt:
		_huepfe(delta)


## Seine Kraft ist weg. Wer gerade Konfetti ist, bleibt es.
func gib_auf() -> void:
	fertig = true
	_abbrechen()
	if echt:
		return
	if weg <= 0.0:
		_konfetti()
	weg = INF
	visible = false
	collision_layer = 0


## Nur noch ein Windstoß, und er kippt.
func _wanke(delta: float) -> void:
	_uhr += delta * 2.2
	figur.position.y = 0.0
	figur.rotation.z = sin(_uhr) * 0.2
	figur.rotation.x = sin(_uhr * 0.7) * 0.1


## Pappe hüpft steif, kippelt dabei und zeigt Fistus immer nur die Vorderseite.
func _huepfe(delta: float) -> void:
	_uhr += delta * (8.0 if velocity.length() > 0.2 else 3.0)
	figur.position.y = absf(sin(_uhr)) * 0.12
	figur.rotation.z = sin(_uhr) * 0.06
	var weg := Spiel.fistus.global_position - global_position
	rotation.y = atan2(-weg.x, -weg.z)


func triff(name_: String) -> void:
	if echt:
		super(name_)


func nimm_treffer(t: Treffer) -> bool:
	if weg > 0.0:
		return false
	getroffen.emit(echt)
	Ereignisse.treffer.emit(t, self)
	if echt:
		Ton.spiele("pappe", global_position)
		figur.spiele("treffer_brust", 0.3)
		_eingesteckt += 1
		# Ist Udo am Ende, bleibt nichts mehr auf der Bühne liegen
		if not fertig and _eingesteckt % int(Werte.zahl("bosse", "trip.beute_echt")) == 0:
			verliert.emit(1)
		return true
	weg = Werte.zahl("bosse", "trip.wieder")
	_abbrechen()
	visible = false
	collision_layer = 0
	_konfetti()
	if not fertig:
		verliert.emit(int(Werte.zahl("bosse", "trip.beute")))
	return true


func _konfetti() -> void:
	Konfetti.platze(mitte())


func _erscheine() -> void:
	weg = 0.0
	visible = true
	collision_layer = EBENE_FIGUREN
	pause = 1.0


## Falsche Schläge tun nichts, davor muss niemand weglaufen
func soll_ausweichen() -> bool:
	return echt and super()
