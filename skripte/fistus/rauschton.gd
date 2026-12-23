class_name Rauschton
extends Node
## Hörfilter des Rauschs. Musik und Umgebung laufen über einen eigenen Bus „Rausch", dort sitzen die Effekte.

const BUS := "Rausch"
const OFFEN := 20500.0

var _uhr := 0.0
var _musik_verstimmt := false
## Dumpf wie im Filmriss, 0 bis 1
static var dumpf := 0.0


func _init() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS


func _ready() -> void:
	_baue()


func _exit_tree() -> void:
	dumpf = 0.0
	Rauschbild.staerke.clear()
	_stelle(OFFEN, 0.0, 0.0, 0.0)
	if _musik_verstimmt:
		Ton.musik_tempo(1.0)


static func _baue() -> void:
	if AudioServer.get_bus_index(BUS) >= 0:
		return
	# Ein Bus kann nur zu einem weiter links senden, deshalb gleich hinter die Summe
	AudioServer.add_bus(1)
	AudioServer.set_bus_name(1, BUS)
	AudioServer.set_bus_send(1, "Master")
	for n: String in ["Musik", "Umgebung"]:
		AudioServer.set_bus_send(AudioServer.get_bus_index(n), BUS)
	AudioServer.add_bus_effect(1, AudioEffectLowPassFilter.new())
	var hall := AudioEffectReverb.new()
	hall.room_size = 0.7
	hall.dry = 1.0
	hall.wet = 0.0
	AudioServer.add_bus_effect(1, hall)
	var hoch := AudioEffectHighShelfFilter.new()
	hoch.cutoff_hz = 5000.0
	AudioServer.add_bus_effect(1, hoch)
	var tief := AudioEffectLowShelfFilter.new()
	tief.cutoff_hz = 160.0
	AudioServer.add_bus_effect(1, tief)


static func _stelle(grenze: float, hall: float, hoehen_db: float, bass_db: float) -> void:
	var b := AudioServer.get_bus_index(BUS)
	if b < 0:
		return
	AudioServer.set_bus_effect_enabled(b, 0, grenze < OFFEN - 100.0)
	AudioServer.get_bus_effect(b, 0).cutoff_hz = grenze
	AudioServer.set_bus_effect_enabled(b, 1, hall > 0.005)
	AudioServer.get_bus_effect(b, 1).wet = hall
	AudioServer.set_bus_effect_enabled(b, 2, hoehen_db > 0.05)
	AudioServer.get_bus_effect(b, 2).gain = db_to_linear(hoehen_db)
	AudioServer.set_bus_effect_enabled(b, 3, bass_db > 0.05)
	AudioServer.get_bus_effect(b, 3).gain = db_to_linear(bass_db)


func _process(delta: float) -> void:
	_uhr += delta
	var s := Rauschbild.staerke
	# Frequenzen blenden im Logarithmus über, sonst passiert alles am Ende
	var grenze := OFFEN
	for p: Array in [["schnaps", "rausch.tiefpass_schnaps"], ["cannabis", "rausch.tiefpass_cannabis"]]:
		grenze = minf(grenze, OFFEN * pow(Werte.zahl("ton", p[1]) / OFFEN, s.get(p[0], 0.0)))
	grenze = minf(grenze, OFFEN * pow(Werte.zahl("ton", "rausch.tiefpass_filmriss") / OFFEN, dumpf))
	_stelle(grenze, s.get("cannabis", 0.0) * Werte.zahl("ton", "rausch.hall"), s.get("kokain", 0.0) * Werte.zahl("ton", "rausch.hoehen_db"), s.get("pille", 0.0) * Werte.zahl("ton", "rausch.bass_db"))
	var pilze: float = s.get("pilze", 0.0)
	if pilze > 0.0:
		_musik_verstimmt = true
		Ton.musik_tempo(1.0 + sin(_uhr * TAU * 0.3) * Werte.zahl("ton", "rausch.leiern") * pilze)
	elif _musik_verstimmt:
		_musik_verstimmt = false
		Ton.musik_tempo(1.0)
