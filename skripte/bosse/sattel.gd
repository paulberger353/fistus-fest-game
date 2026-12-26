class_name Sattel
extends Node3D
## Trägt Kai auf Janniks Schultern. Direkt unter dem Boss würde ihn das Gleiten der Figuren immer in Janniks Kopf ziehen.

var duo: Huckepack


## Erst nach den Skeletten, sonst hinkt er bei schnellen Schlägen ein Bild hinterher. Läuft auch in Szenen.
func _init() -> void:
	process_priority = 110
	process_mode = Node.PROCESS_MODE_ALWAYS


func _process(_delta: float) -> void:
	if not duo.liegt:
		duo.reite()
