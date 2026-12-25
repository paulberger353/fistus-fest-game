class_name Hawaiihemd
extends Benutzbar
## Das Hawaiihemd am Boden: Der Gast ist aufgewacht, bevor es jemand genommen hat. Es bleibt, bis Fistus es nimmt.

const GRUND := Color("#1f8c9a")
const BLUETEN: Array[Color] = [Color("#f2b21c"), Color("#f27a1c"), Color("#f2d04a")]


## nimm bekommt Fistus, sobald er das Hemd hat
static func neues(nimm: Callable) -> Hawaiihemd:
	var h := Hawaiihemd.new()
	h.wort = Texte.text("wort.hemd")
	h.hoehe = 0.08
	h.benutzt.connect(func() -> void:
		Spiel.fistus.haende.greife(Werte.zahl("welt", "klauen.tisch"), func() -> void:
			if not h.aktiv:
				return
			h.aktiv = false
			h.queue_free()
			nimm.call(Spiel.fistus)))
	Kulisse.haenge_an(h, Kulisse.hole("hawaiihemd", 7, _netz))
	return h


## Hingeworfen: Rumpf und Ärmel als zerknülltes Tuch, dazu Kragen, Knopfleiste und Blüten
static func _netz(k: Kulisse) -> void:
	# Je Reihe: Tiefe, linker und rechter Rand. Taille leicht verdreht
	var rumpf := [[-0.30, -0.13, 0.12], [-0.27, -0.25, 0.24], [-0.17, -0.24, 0.25], [-0.05, -0.21, 0.25], [0.07, -0.20, 0.27], [0.19, -0.22, 0.29], [0.31, -0.25, 0.27], [0.37, -0.23, 0.22]]
	_tuch(k, rumpf, 8, func(x: float, z: float) -> Vector3: return Vector3(x, _knitter(x, z), z))
	var aermel := [[0.0, -0.10, 0.09], [0.09, -0.11, 0.10], [0.18, -0.12, 0.11], [0.26, -0.13, 0.12]]
	for s: float in [-1.0, 1.0]:
		var dreh := Basis(Vector3.UP, s * (0.95 if s < 0.0 else 1.75))
		_tuch(k, aermel, 5, func(x: float, z: float) -> Vector3:
			var q := dreh * Vector3(x, 0, z) + Vector3(s * 0.19, 0, -0.19)
			return Vector3(q.x, _knitter(q.x, q.z) * 0.8 + 0.006, q.z))
		# Kragen
		var ecken := [Vector3(s * 0.01, 0.08, -0.31), Vector3(s * 0.085, 0.09, -0.33), Vector3(s * 0.10, 0.082, -0.25), Vector3(s * 0.005, 0.075, -0.21)]
		if s < 0.0:
			ecken.reverse()
		k.viereck(ecken[0], ecken[1], ecken[2], ecken[3], GRUND.lightened(0.18))
	for i in 5:
		var z := -0.15 + i * 0.115
		k.matte(Vector3(0.012 * sin(i * 2.0), _knitter(0.0, z) + 0.007, z), Vector2(0.018, 0.018), Color("#f2ead0"), i * 20.0)
	for i in 12:
		var o := Vector2(-0.17 + 0.115 * (i % 4) + 0.03 * sin(i * 2.7), -0.14 + 0.19 * (i / 4) + 0.03 * cos(i * 1.9))
		var y := _knitter(o.x, o.y)
		for b in 5:
			var w := TAU * b / 5.0 + i
			k.matte(Vector3(o.x + cos(w) * 0.019, y + 0.008, o.y + sin(w) * 0.019), Vector2(0.028, 0.018), BLUETEN[i % 3], -rad_to_deg(w))
		k.matte(Vector3(o.x, y + 0.011, o.y), Vector2(0.014, 0.014), Color("#ffe27a"))


static func _knitter(x: float, z: float) -> float:
	return 0.034 + 0.016 * sin(x * 21.0 + z * 9.0) + 0.013 * sin(z * 24.0 - x * 11.0)


## Tuch aus Reihen, ort legt jeden Punkt in den Raum. Der Rand hängt bis auf den Boden
static func _tuch(k: Kulisse, reihen: Array, spalten: int, ort: Callable) -> void:
	var netz := []
	for r: Array in reihen:
		var zeile := []
		for i in spalten + 1:
			zeile.append(ort.call(lerpf(r[1], r[2], float(i) / spalten), r[0]))
		netz.append(zeile)
	for j in netz.size() - 1:
		for i in spalten:
			var hell: float = (netz[j][i].y + netz[j + 1][i + 1].y - 0.07) * 5.0
			var ton := k.schwanke(GRUND.lightened(clampf(hell, 0.0, 0.3)) if hell > 0.0 else GRUND.darkened(clampf(-hell, 0.0, 0.35)), 0.06)
			k.viereck(netz[j][i], netz[j][i + 1], netz[j + 1][i + 1], netz[j + 1][i], ton)
	var rand: Array = netz[0].duplicate()
	for j in range(1, netz.size()):
		rand.append(netz[j][-1])
	for i in range(spalten - 1, -1, -1):
		rand.append(netz[-1][i])
	for j in range(netz.size() - 2, 0, -1):
		rand.append(netz[j][0])
	for i in rand.size():
		var a: Vector3 = rand[i]
		var b: Vector3 = rand[(i + 1) % rand.size()]
		k.viereck(b, a, Vector3(a.x, 0.002, a.z), Vector3(b.x, 0.002, b.z), GRUND.darkened(0.3))
