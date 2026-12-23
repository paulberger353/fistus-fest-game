class_name Skelettverteiler
extends Node
## Rechnet je Bild höchstens GRENZE Skelette neu, egal wie viele Figuren da sind. Pflichtenheft, Kapitel 3.
##
## Jedes Bild dran: Fistus, Kämpfende, Sprechende und Figuren in einer Szene, danach die nächsten.
## Der Rest im Bild wechselt sich ab und holt die verstrichene Zeit nach. Außerhalb des Bilds ruhen die Skelette.

const GRENZE := 25
## So viele Plätze bleiben für die Figuren, die sich abwechseln
const WECHSEL := 8
## Umkreis einer Figur, auch mit ausgestreckten Armen oder im Liegen
const RADIUS := 2.2

static var _einer: Skelettverteiler

## Zuletzt gerechnete Skelette, für Messanzeige und Tests
var gerechnet := 0
var _figuren: Array[Figur] = []


static func melde(f: Figur) -> void:
	if not is_instance_valid(_einer):
		_einer = Skelettverteiler.new()
		_einer.name = "Skelettverteiler"
		# Nach allen Figuren, damit neue Bewegungen noch im selben Bild zu sehen sind
		_einer.process_priority = 100
		_einer.process_mode = Node.PROCESS_MODE_ALWAYS
		f.get_tree().root.add_child.call_deferred(_einer)
	if not f in _einer._figuren:
		_einer._figuren.append(f)


static func melde_ab(f: Figur) -> void:
	if is_instance_valid(_einer):
		_einer._figuren.erase(f)


static func einer() -> Skelettverteiler:
	return _einer if is_instance_valid(_einer) else null


func _ready() -> void:
	Ereignisse.sprechblase.connect(_bei_sprechblase)


func _bei_sprechblase(wer: Node3D, _text: String, dauer: float) -> void:
	var k := wer as Kaempfer
	if k and k.figur:
		k.figur.im_blick = maxf(k.figur.im_blick, maxf(dauer, 3.0))


func _process(delta: float) -> void:
	var kamera := get_viewport().get_camera_3d()
	var ebenen: Array[Plane] = []
	var auge := Vector3.ZERO
	if kamera:
		ebenen = kamera.get_frustum()
		auge = kamera.global_position
	gerechnet = 0
	var rest: Array[Figur] = []
	for f in _figuren:
		if not f.can_process():
			continue
		f.offene_zeit += delta
		if not f.bewegt_sich():
			f.offene_zeit = 0.0
		elif f.is_visible_in_tree() and (f.in_szene() or _im_bild(ebenen, f.global_position)):
			if f.ist_wichtig():
				_rechne(f)
			else:
				f.kamera_abstand = auge.distance_squared_to(f.global_position)
				rest.append(f)
	var frei := maxi(GRENZE - gerechnet, 0)
	if rest.size() <= frei:
		for f in rest:
			_rechne(f)
		return
	rest.sort_custom(func(a: Figur, b: Figur) -> bool: return a.kamera_abstand < b.kamera_abstand)
	var feste := maxi(frei - WECHSEL, 0)
	for i in feste:
		_rechne(rest[i])
	var uebrige := rest.slice(feste)
	uebrige.sort_custom(func(a: Figur, b: Figur) -> bool: return a.offene_zeit > b.offene_zeit)
	for i in mini(frei - feste, uebrige.size()):
		_rechne(uebrige[i])


func _rechne(f: Figur) -> void:
	f.rechne_skelett()
	gerechnet += 1


## Die Ebenen des Sichtkegels zeigen nach außen
static func _im_bild(ebenen: Array[Plane], ort: Vector3) -> bool:
	for e in ebenen:
		if e.distance_to(ort + Vector3.UP) > RADIUS:
			return false
	return true
