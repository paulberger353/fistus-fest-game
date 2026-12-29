class_name Sitzschlaefer
extends Gast
## Schläft im Sitzen und merkt nichts: kein Schlag, kein Feuer, kein Rülpser weckt ihn.
## Wer wie ein Liegender gilt, dem lässt sich durch Halten von E die Hose ausziehen.

var _schnarcht := 3.0


static func neuer(kennung_: String, modell_: String, liegend := false) -> Sitzschlaefer:
	var s := Sitzschlaefer.new()
	s.richte_ein(kennung_, modell_)
	s.liegt = liegend
	# Die Taschen sind leer, das Interessante liegt auf seinem Bauch
	s.durchsucht = true
	return s


func richte_ein(kennung_: String, modell_: String) -> void:
	art = "meckerer"
	kennung = kennung_
	stimme = "mann_tief"
	steht_fest = true
	kaempft = false
	unverwundbar = true
	nur_ko = true
	nicht_packbar = true
	modell = modell_
	haltung = "sitzen"
	gesteuert = true


func _ready() -> void:
	super()
	figur.grundhaltung = "sitzen"
	figur.mimik.ruhe = "weg"
	Einstecker.an(self, figur, Einstecker.Art.SITZT, "statist.geschlagen_schlaf", 1.3, 0.7)


## Er sitzt tief.
func _hoehe() -> float:
	return 1.3


func braucht_platz() -> bool:
	return false


func _physics_process(delta: float) -> void:
	figur.laufe(0.0)
	_schnarcht -= delta
	if _schnarcht <= 0.0:
		_schnarcht = Spiel.zufall.randf_range(5.0, 8.0)
		if Spiel.zone.fistus_nah(global_position, 6.0):
			Ton.stimme(self, "schnarchen")


## Beim Ausziehen verliert das Netz seine Mimik, darum wird das schlafende Gesicht vorher fest.
func zieh_aus() -> void:
	if ausgezogen:
		return
	for m: MeshInstance3D in figur.skelett.find_children("*", "MeshInstance3D", true, false):
		if m.mesh is ArrayMesh and m.mesh.get_blend_shape_count() > 0:
			m.mesh = m.bake_mesh_from_current_blend_shape_mix()
	super()
	figur.mimik.sammle()


## Nichts davon kommt bei ihm an.
func _reagiere(_spricht := true, _heult := false) -> void:
	pass


func angepinkelt() -> void:
	pass


func beleidigt() -> void:
	pass


func flieh() -> void:
	pass


func erschrickt_vor_feuer(_ort: Vector3) -> void:
	pass


func hoert_ruelpser(_ort: Vector3) -> void:
	pass


func sieht_fistus() -> bool:
	return false


func sieht_tat(_wo: Node3D, _weite: float) -> bool:
	return false


func hat_im_blick() -> bool:
	return false


func sagt(_text: String, _dauer := 0.0) -> void:
	pass


func griffpunkt() -> Vector3:
	return global_position + Vector3.UP * 0.9
