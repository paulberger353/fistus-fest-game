class_name Hawaiigast
extends Gast
## Der letzte in der Schlange. Er geht erst nach Hause, wenn sein Hemd weg ist.

signal hemd_weg

var hat_hemd := true


static func neuer() -> Hawaiigast:
	var h := Hawaiigast.new()
	h.kennung = "hawaii"
	h.leben = Werte.zahl("figuren", "hawaii.leben")
	h.leben_max = h.leben
	h.stimme = "mann_hell"
	h.ton_farbe = Color("#ff6a2c")
	h.sache = Sache.neu("becher")
	h.steht_fest = true
	return h


func hinweis(f: Node3D) -> String:
	if liegt and hat_hemd and not fliegt:
		return Texte.text("wort.hemd")
	return super(f)


func benutze(f: Node3D) -> void:
	if not (liegt and hat_hemd):
		super(f)
		return
	f.haende.greife(Werte.zahl("welt", "klauen.reissen"), func() -> void:
		if not hat_hemd:
			return
		hat_hemd = false
		Ton.spiele("ausziehen", global_position, "koerper")
		for m: MeshInstance3D in figur.skelett.find_children("*", "MeshInstance3D", true, false):
			m.set_instance_shader_parameter("toenung", Color("#f0ece4"))
		f.haende.melde_diebstahl(global_position)
		hemd_weg.emit())


func _aufgestanden() -> void:
	super()
	if hat_hemd:
		tut = Tut.ALLTAG
		leben = leben_max
		durchsucht = false
		Spiel.zone.hawaii_zurueck(self)
