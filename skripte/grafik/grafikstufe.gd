class_name Grafikstufe
## Stellt alle Grafikwerte einer Stufe ein. Werte und Begründung: Pflichtenheft, Kapitel 3.
##
## Gruppe "menge": MultiMesh mit Gästen, wird je Stufe ausgedünnt.
## Gruppe "hauptlicht": behält seinen Schatten auch in der Stufe "niedrig".

const WERTE := {
	# Nur für Funktionstests ohne Grafikkarte, gehört nicht ins Einstellungsmenü.
	"test": {nebel = false, ssao = false, glow = false, schatten = "keine", menge = 0.33, aufloesung = 0.4, msaa = Viewport.MSAA_DISABLED, nebelraster = 64},
	"niedrig": {nebel = false, ssao = false, glow = true, schatten = "haupt", menge = 0.5, aufloesung = 0.75, msaa = Viewport.MSAA_2X, nebelraster = 64},
	"mittel": {nebel = true, ssao = true, glow = true, schatten = "alle", menge = 1.0, aufloesung = 1.0, msaa = Viewport.MSAA_2X, nebelraster = 64},
	"hoch": {nebel = true, ssao = true, glow = true, schatten = "alle", menge = 1.0, aufloesung = 1.0, msaa = Viewport.MSAA_4X, nebelraster = 128},
}


## Stufe beim Start: Vorgabe aus dem Aufruf (-- --stufe=niedrig), sonst passend zum PC.
static func startwert() -> String:
	var vorgabe := Aufruf.wert("stufe")
	if WERTE.has(vorgabe):
		return vorgabe
	if Aufruf.nimmt_auf():
		return "mittel"
	return "test" if ohne_grafikkarte(RenderingServer.get_video_adapter_name(), RenderingServer.get_video_adapter_type()) else "mittel"


## Wahr, wenn der Prozessor die Bilder rechnet, zum Beispiel in einer virtuellen Maschine.
static func ohne_grafikkarte(karte: String, art: RenderingDevice.DeviceType) -> bool:
	for n: String in ["llvmpipe", "basic render", "swiftshader"]:
		if n in karte.to_lower():
			return true
	return art == RenderingDevice.DEVICE_TYPE_CPU


static func anwenden(stufe: String, szene: Node, umwelt: Environment) -> void:
	var w: Dictionary = WERTE[stufe]
	umwelt.volumetric_fog_enabled = w.nebel
	umwelt.ssao_enabled = w.ssao
	umwelt.glow_enabled = w.glow
	RenderingServer.environment_set_volumetric_fog_volume_size(w.nebelraster, 64)
	var bild := szene.get_viewport()
	bild.msaa_3d = w.msaa
	bild.scaling_3d_scale = w.aufloesung
	# FSR rechnet die kleinere Auflösung scharf hoch, gibt es aber nur in Forward+
	var fsr: bool = stufe == "niedrig" and RenderingServer.get_current_rendering_method() == "forward_plus"
	bild.scaling_3d_mode = Viewport.SCALING_3D_MODE_FSR if fsr else Viewport.SCALING_3D_MODE_BILINEAR
	for l: Light3D in szene.find_children("*", "Light3D", true, false):
		if not l.has_meta("schatten"):
			l.set_meta("schatten", l.shadow_enabled)
		l.shadow_enabled = l.get_meta("schatten") and (w.schatten == "alle" or (w.schatten == "haupt" and l.is_in_group("hauptlicht")))
	for m: Menge in szene.find_children("*", "Menge", true, false):
		m.anteil = w.menge
	for m: MultiMeshInstance3D in szene.find_children("*", "MultiMeshInstance3D", true, false):
		if m.is_in_group("menge"):
			m.multimesh.visible_instance_count = ceili(m.multimesh.instance_count * w.menge)
