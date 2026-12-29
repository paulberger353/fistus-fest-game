extends Node3D
## Sprecher ohne Körper, etwa der Mann im Dixi. An einer Figur aus der Kulisse ist er ihr Mund.

var stimme := "mann_tief"
var stimmhoehe := 1.0
## Hier steht die Sprechblase
var hoch := 2.4


func kopf() -> Vector3:
	return global_position + Vector3.UP * hoch
