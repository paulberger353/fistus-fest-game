extends RefCounted
## L-ZONE-01: Drei Selbstläufe, je Weg durch die Tür einer, kommen in den Club.

var lauf: SceneTree


func test_drei_wege() -> void:
	var ausgaben := {}
	var faeden: Array[Thread] = []
	for weg: String in ["hemd", "aufhetzen", "kampf"]:
		ausgaben[weg] = []
		var f := Thread.new()
		f.start(func() -> int: return OS.execute(OS.get_executable_path(), ["--headless", "--fixed-fps", "60", "--path", ProjectSettings.globalize_path("res://"),
			"--", "--selbstlauf", "--weg=" + weg, "--bis=zone2"], ausgaben[weg], true))
		faeden.append(f)
	for i in 3:
		while faeden[i].is_alive():
			await lauf.process_frame
		var code: int = faeden[i].wait_to_finish()
		var weg: String = ausgaben.keys()[i]
		var text: String = "".join(ausgaben[weg])
		lauf.pruefe(code == 0 and text.contains("DURCHLAUF OK bis Zone 2"), "Weg %s: %s" % [weg, text.right(300)])
		lauf.pruefe(not text.contains("SCRIPT ERROR"), "Weg %s ohne Skriptfehler" % weg)
