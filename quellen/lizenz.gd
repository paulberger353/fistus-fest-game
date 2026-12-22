extends SceneTree
func _init() -> void:
	var f := FileAccess.open(OS.get_cmdline_user_args()[0], FileAccess.WRITE)
	f.store_string("Dieses Programm nutzt die Godot Engine (https://godotengine.org/license).\n\n" + Engine.get_license_text() + "\n\nBestandteile Dritter in der Engine:\n")
	for t in Engine.get_copyright_info():
		for p in t.parts:
			f.store_string("\n%s\n  %s\n  Lizenz: %s\n" % [t.name, "\n  ".join(p.copyright), p.license])
	var l := Engine.get_license_info()
	for k: String in l:
		f.store_string("\n\n===== %s =====\n%s\n" % [k, l[k]])
	f.close()
	quit()
