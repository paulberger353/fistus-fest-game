class_name Ladebildschirm
extends CanvasLayer
## Balken mit Fortschritt und ein Spruch, dahinter wird die nächste Szene geladen.

var _balken: ColorRect


func _init() -> void:
	layer = 20
	process_mode = Node.PROCESS_MODE_ALWAYS


func _ready() -> void:
	var r := ColorRect.new()
	r.color = Color("#140a24")
	r.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(r)
	var l := Flaechen.text(Texte.zufall("laden"), 36)
	Flaechen.setze(l, Flaechen.Anker.MITTE, 310, 560, 1300, 120)
	r.add_child(l)
	var rand := ColorRect.new()
	rand.color = Color("#3a2456")
	Flaechen.setze(rand, Flaechen.Anker.MITTE, 660, 480, 600, 40)
	r.add_child(rand)
	_balken = ColorRect.new()
	_balken.color = Flaechen.GELB
	_balken.position = Vector2(4, 4)
	_balken.size = Vector2(0, 32)
	rand.add_child(_balken)


func lade(pfad: String) -> void:
	var baum := Spiel.get_tree()
	ResourceLoader.load_threaded_request(pfad)
	var stand := []
	var zeit := 0.0
	var mindestens := 0.0 if Aufruf.hat("selbstlauf") or Aufruf.testlauf() or Aufruf.nimmt_auf() else Werte.zahl("szenen", "dauer.laden")
	while true:
		await baum.process_frame
		zeit += baum.root.get_process_delta_time()
		var s := ResourceLoader.load_threaded_get_status(pfad, stand)
		if _balken:
			_balken.size.x = 592.0 * minf(stand[0] if not stand.is_empty() else 0.0, zeit / maxf(mindestens, 0.01))
		if s == ResourceLoader.THREAD_LOAD_FAILED or s == ResourceLoader.THREAD_LOAD_INVALID_RESOURCE:
			push_error("Szene lässt sich nicht laden: " + pfad)
			break
		if s == ResourceLoader.THREAD_LOAD_LOADED and zeit >= mindestens:
			break
	Spiel.vergiss_zone()
	var szene: PackedScene = ResourceLoader.load_threaded_get(pfad)
	if szene:
		baum.change_scene_to_packed(szene)
		await baum.scene_changed
		await baum.process_frame
	queue_free()
