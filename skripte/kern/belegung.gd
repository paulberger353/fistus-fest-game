class_name Belegung
## Regeln der Tastenbelegung ohne Szene. Ein Code ist die Lage einer Taste, negativ eine Maustaste.

const STANDARD := {
	"vor": KEY_W, "links": KEY_A, "zurueck": KEY_S, "rechts": KEY_D, "rennen": KEY_SHIFT, "ausweichen": KEY_SPACE,
	"schlagen": -MOUSE_BUTTON_LEFT, "konsumieren": -MOUSE_BUTTON_RIGHT, "benutzen": KEY_E, "treten": KEY_F,
	"zustechen": KEY_Q, "kopfnuss": KEY_B, "packen": KEY_R, "werfen": KEY_G, "raserei": KEY_V, "pinkeln": KEY_X, "beleidigen": KEY_C,
	"schnorren": KEY_T, "lied": KEY_Y, "schnippen": KEY_H, "hals": KEY_K, "karte": KEY_M,
	"antwort_1": KEY_1, "antwort_2": KEY_2, "antwort_3": KEY_3,
}
const ERSATZ := [KEY_N, KEY_J, KEY_L, KEY_U, KEY_I, KEY_O, KEY_P]
const VERBOTEN := [KEY_F1, KEY_F3, KEY_F11, KEY_META, KEY_PRINT, KEY_ESCAPE, KEY_TAB, KEY_NONE]
## Diese Aktionen werden gehalten, das Mausrad geht dafür nicht
const HALTEN := ["vor", "links", "zurueck", "rechts", "rennen", "ausweichen", "schlagen", "benutzen", "pinkeln"]
const RAD := [-MOUSE_BUTTON_WHEEL_UP, -MOUSE_BUTTON_WHEEL_DOWN, -MOUSE_BUTTON_WHEEL_LEFT, -MOUSE_BUTTON_WHEEL_RIGHT]


static func erlaubt(aktion: String, code: int) -> bool:
	return not code in VERBOTEN and not (code in RAD and aktion in HALTEN)


## Setzt eine Taste. Gibt „" zurück, den Namen der getauschten Aktion oder „verboten".
static func setze(belegung: Dictionary, aktion: String, code: int) -> String:
	if not erlaubt(aktion, code):
		return "verboten"
	for andere: String in belegung:
		if andere != aktion and belegung[andere] == code:
			if not erlaubt(andere, belegung[aktion]):
				return "verboten"
			belegung[andere] = belegung[aktion]
			belegung[aktion] = code
			return andere
	belegung[aktion] = code
	return ""


## Macht aus gelesenen Daten eine vollständige Belegung ohne doppelte oder fehlende Tasten.
static func repariere(gelesen: Dictionary) -> Dictionary:
	var fertig := {}
	for aktion: String in STANDARD:
		var code: Variant = gelesen.get(aktion)
		if code is int and erlaubt(aktion, code) and not code in fertig.values() and (code < 0 or not OS.get_keycode_string(code).is_empty()) and code > -20:
			fertig[aktion] = code
	for aktion: String in STANDARD:
		if fertig.has(aktion):
			continue
		for code: int in [STANDARD[aktion]] + ERSATZ + STANDARD.values():
			if not code in fertig.values() and erlaubt(aktion, code):
				fertig[aktion] = code
				break
	return fertig


static func als_ereignis(code: int) -> InputEvent:
	if code < 0:
		var m := InputEventMouseButton.new()
		m.button_index = -code as MouseButton
		return m
	var k := InputEventKey.new()
	k.physical_keycode = code as Key
	return k


static func aus_ereignis(e: InputEvent) -> int:
	if e is InputEventMouseButton:
		return -e.button_index
	if e is InputEventKey:
		return e.physical_keycode if e.physical_keycode != KEY_NONE else e.keycode
	return 0
