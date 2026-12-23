extends Node3D
## Ein Gegenstand spricht. Zu hören ist nichts Verständliches, der Satz steht in der Blase.

var stimme := "fluestern"


func kopf() -> Vector3:
	return global_position + Vector3.UP * 0.5
