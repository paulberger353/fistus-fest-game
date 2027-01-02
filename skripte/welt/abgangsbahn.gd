class_name Abgangsbahn
## Wege, auf denen ein Gegner an seinem Ort landet. Gerechnet wird mit der Körpermitte, sonst schlüge er um seine Füße herum aus.

const MITTE := Vector3(0, 0.95, 0)
## Vom Scheitel bis zu den Sohlen
const LANG := 1.75


## Lage eines gestreckten Körpers: wo der Scheitel ist, wohin die Beine zeigen und wohin der Bauch schaut
static func gestreckt(kopf: Vector3, beine: Vector3, bauch: Vector3) -> Transform3D:
	var y := -beine.normalized()
	var z := -(bauch - y * bauch.dot(y)).normalized()
	return Transform3D(Basis(y.cross(z), y, z), kopf - y * LANG)


## Aufrecht, das Gesicht zu dieser Richtung
static func aufrecht(ort: Vector3, blick: Vector3) -> Transform3D:
	return Transform3D(Basis(Vector3.UP, atan2(-blick.x, -blick.z)), ort)


## Hinein: im Bogen von a nach b, auf halbem Weg liegt er quer in der Luft
static func hinein(a: Transform3D, b: Transform3D, anteil: float, hoch: float, quer: Basis) -> Transform3D:
	var t := clampf(anteil, 0.0, 1.0)
	var von := a * MITTE
	var bis := b * MITTE
	var mitte := von.lerp(bis, t) + Vector3.UP * hoch * 4.0 * t * (1.0 - t)
	var dreh := _zwischen(a.basis, quer, t * 2.0) if t < 0.5 else _zwischen(quer, b.basis, t * 2.0 - 1.0)
	return Transform3D(dreh, mitte - dreh * MITTE)


## Entlang: erst hinauf auf die Kante, dann bäuchlings darüber
static func entlang(a: Transform3D, auf: Transform3D, ab: Transform3D, anteil: float, hoch: float) -> Transform3D:
	const SPRUNG := 0.38
	if anteil < SPRUNG:
		return hinein(a, auf, anteil / SPRUNG, hoch, auf.basis)
	var t := (clampf(anteil, 0.0, 1.0) - SPRUNG) / (1.0 - SPRUNG)
	return auf.interpolate_with(ab, 1.0 - pow(1.0 - t, 1.6))


## Durch: flach und immer schneller geradeaus
static func durch(a: Transform3D, b: Transform3D, anteil: float) -> Transform3D:
	var t := clampf(anteil, 0.0, 1.0)
	return hinein(a, b, t * t * 0.5 + t * 0.5, 0.12, b.basis)


## Rollen: erst hinein, dann fährt das Ding mit ihm davon. Gibt an, wie weit es schon gerollt ist, 0 bis 1
static func gerollt(anteil: float) -> float:
	return smoothstep(0.35, 1.0, anteil)


static func _zwischen(a: Basis, b: Basis, t: float) -> Basis:
	return Basis(a.get_rotation_quaternion().slerp(b.get_rotation_quaternion(), smoothstep(0.0, 1.0, t)))
