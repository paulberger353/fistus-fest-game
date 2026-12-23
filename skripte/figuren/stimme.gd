extends Node3D
## Sprecher ohne Körper, etwa der Mann im Dixi.

var stimme := "mann_tief"
var stimmhoehe := 1.0


func kopf() -> Vector3:
	return global_position + Vector3.UP * 2.4
