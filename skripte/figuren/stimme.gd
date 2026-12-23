extends Node3D
## Sprecher ohne Körper, etwa der Mann im Dixi.

var stimme := "mann_tief"


func kopf() -> Vector3:
	return global_position + Vector3.UP * 2.4
