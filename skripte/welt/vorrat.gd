class_name Vorrat
extends Node3D
## Ort mit Nachschub: Jedes Stück hat seinen Platz und kommt nach einer Weile ungesehen wieder.

signal genommen(art: String)

## Sekunden, bis ein Stück wiederkommt
var dauer := 45.0
var aktiv := true
## Hier geht das Bier nie aus
var immer_bier := false
## So groß liegt es da, damit man es im Getümmel sieht
var gross := 1.0
## Wer etwas nimmt, klaut. Am Boden liegt nur Abfall.
var klauen := true
## Steht Fistus im Weg, solange es da ist
var sperrig := false
var plaetze: Array[Dictionary] = []
## Name aus welt.cfg, [nachschub]
var wo := ""


static func neu(name_wert: String, ort: Vector3, klauen_ := true) -> Vorrat:
	var v := Vorrat.new()
	v.wo = name_wert
	v.dauer = Werte.zahl("welt", "nachschub." + name_wert)
	v.position = ort
	v.klauen = klauen_
	return v


## Platz für ein Stück. Bei mehreren Arten wird jedes Mal neu gewählt, chance unter 1 lässt ihn öfter leer.
func platz(arten: Array, ort: Vector3, chance := 1.0, dreh := Vector3.ZERO) -> Vorrat:
	plaetze.append({"arten": arten, "ort": ort, "dreh": dreh, "chance": chance, "rest": 0.0, "stueck": null})
	return self


func _ready() -> void:
	if not aktiv:
		return
	for p in plaetze:
		_fuelle(p)


func _fuelle(p: Dictionary) -> void:
	p.rest = 0.0
	if p.chance < 1.0 and Spiel.zufall.randf() >= p.chance:
		p.rest = dauer
		return
	var s := Stueck.new()
	s.sache = Sache.neu(p.arten[Spiel.zufall.randi() % p.arten.size()])
	s.vorrat = self
	s.position = p.ort
	s.rotation_degrees = p.dreh
	s.scale = Vector3.ONE * gross
	p.stueck = s
	add_child(s)
	if sperrig:
		s.add_child(huerde(0.16, 0.9))


## Hält nur Fistus auf
static func huerde(radius: float, hoch: float) -> StaticBody3D:
	var b := StaticBody3D.new()
	b.collision_layer = ClubAnbauten.EBENE_FISTUS_SPERRE
	b.collision_mask = 0
	var form := CollisionShape3D.new()
	var rund := CylinderShape3D.new()
	rund.radius = radius
	rund.height = hoch
	form.shape = rund
	form.position.y = hoch / 2.0
	b.add_child(form)
	return b


func entnimm(s: Stueck) -> void:
	for p in plaetze:
		if p.stueck == s:
			p.stueck = null
			p.rest = dauer
	s.queue_free()
	genommen.emit(s.sache.art)


func stuecke() -> Array:
	return plaetze.filter(func(p: Dictionary) -> bool: return p.stueck != null).map(func(p: Dictionary) -> Stueck: return p.stueck)


func hat_bier() -> bool:
	return stuecke().any(func(s: Stueck) -> bool: return s.sache.substanz() == "bier")


func _process(delta: float) -> void:
	if not aktiv:
		return
	var gesehen := _im_bild()
	# Ohne Bier zittert er, dann füllt sich ein leerer Kasten auch vor seinen Augen
	if immer_bier and gesehen and Spiel.koerper.entzug > 0 and not hat_bier():
		for p in plaetze:
			if Sache.ARTEN[p.arten[0]].substanz == "bier":
				_fuelle(p)
				if p.stueck:
					Ton.spiele("flasche_abgestellt", global_position)
				break
	if immer_bier and not gesehen and not hat_bier():
		for p in plaetze:
			if p.stueck == null and Sache.ARTEN[p.arten[0]].substanz == "bier":
				_fuelle(p)
				break
	for p in plaetze:
		if p.stueck == null:
			p.rest -= delta
			if p.rest <= 0.0 and not gesehen and not (sperrig and Spiel.fistus.global_position.distance_to(to_global(p.ort)) < 1.5):
				_fuelle(p)


func _im_bild() -> bool:
	var f := Spiel.fistus
	return f != null and f.global_position.distance_to(global_position) < 40.0 and f.sieht(self)


## Der Tisch ist umgekippt: Alles darauf ist weg, nichts kommt nach.
func zerstoere() -> void:
	aktiv = false
	for s: Stueck in stuecke():
		s.queue_free()
	for p in plaetze:
		p.stueck = null


class Stueck extends Node3D:
	var sache: Sache
	var vorrat: Vorrat

	func _ready() -> void:
		add_to_group("benutzbar")
		add_child(sache.netz())

	func hinweis(_fistus: Node3D) -> String:
		return Texte.text("wort.klauen" if vorrat.klauen else "wort.nehmen")

	func benutze(f: Node3D) -> void:
		f.haende.greife(Werte.zahl("welt", "klauen.tisch"), func() -> void:
			if not is_instance_valid(self) or is_queued_for_deletion():
				return
			vorrat.entnimm(self)
			f.haende.nimm(sache)
			if vorrat.klauen:
				f.haende.melde_diebstahl(global_position))

	func griffpunkt() -> Vector3:
		return global_transform * Vector3(0, 0.3, 0) if sache.ist_waffe() else global_position + Vector3.UP * 0.08
