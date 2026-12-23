class_name Ablenkung
## Etwas zieht die Blicke auf sich: Wer nah genug steht, sieht eine Weile dorthin und nicht zu Fistus.
## Ausgewertet wird das in Kaempfer.lenke_ab.


static func melde(ort: Vector3, umkreis: float, dauer: float) -> void:
	if Spiel.laeuft():
		Spiel.get_tree().call_group("figuren", "lenke_ab", ort, umkreis, dauer)
