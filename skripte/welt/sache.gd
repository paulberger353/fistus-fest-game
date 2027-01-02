class_name Sache
extends RefCounted
## Was Fistus oder ein Gast in der Hand hält oder was irgendwo herumliegt.

## Klasse bestimmt Schlag und Wurf, substanz steht in werte/substanzen.cfg
const ARTEN := {
	"flasche_gruen": {"klasse": "flasche", "substanz": "bier"},
	"flasche_braun": {"klasse": "flasche", "substanz": "bier"},
	"flasche_radler": {"klasse": "flasche", "substanz": "radler"},
	"flasche_alkoholfrei": {"klasse": "flasche", "substanz": "alkoholfrei"},
	"schnaps": {"klasse": "flasche", "substanz": "schnaps"},
	"gin": {"klasse": "flasche", "substanz": "gin"},
	"einmachglas": {"klasse": "flasche", "substanz": "hanfschnaps"},
	"dose": {"klasse": "dose", "substanz": "bier"},
	"becher": {"klasse": "becher", "substanz": "bier"},
	"hugo": {"klasse": "becher", "substanz": "hugo"},
	"rest": {"klasse": "becher", "substanz": "reste"},
	"joint": {"klasse": "anderes", "substanz": "joint"},
	"tuetchen": {"klasse": "anderes", "substanz": "kokain"},
	"pilz": {"klasse": "anderes", "substanz": "pilz"},
	"pille": {"klasse": "anderes", "substanz": "pille"},
	"pizza": {"klasse": "anderes", "substanz": "pizza"},
	"doener": {"klasse": "anderes", "substanz": "doener"},
	"pommes": {"klasse": "anderes", "substanz": "pommes"},
	"bratwurst": {"klasse": "anderes", "substanz": "bratwurst"},
	"sockengurke": {"klasse": "anderes", "substanz": "sockengurke"},
	"keule": {"klasse": "anderes", "substanz": "keule"},
	"trittburger": {"klasse": "anderes", "substanz": "trittburger"},
	"fischbroetchen": {"klasse": "anderes", "substanz": "fischbroetchen"},
	"mettigel": {"klasse": "anderes", "substanz": "mettigel"},
	"kippentorte": {"klasse": "anderes", "substanz": "kippentorte"},
	"shake": {"klasse": "anderes", "substanz": "shake"},
	"zigarette": {"klasse": "anderes", "substanz": "zigarette"},
	"huetchen": {"klasse": "waffe", "substanz": "waffe"},
	"zwerg": {"klasse": "waffe", "substanz": "waffe"},
	"klappstuhl": {"klasse": "waffe", "substanz": "waffe"},
	"barhocker": {"klasse": "waffe", "substanz": "waffe"},
	"loescher": {"klasse": "waffe", "substanz": "waffe"},
	"fisch": {"klasse": "waffe", "substanz": "waffe"},
	"pfanne": {"klasse": "waffe", "substanz": "waffe"},
	"mopp": {"klasse": "waffe", "substanz": "waffe"},
	"staender": {"klasse": "waffe", "substanz": "waffe"},
	"gitarre": {"klasse": "waffe", "substanz": "waffe"},
}

static var _netze := {}

var art := ""
var portionen := 1
## Treffer mit der Flasche: 1 ohne Boden, 2 Zackenrand, 3 zerfallen
var schlaege := 0
var kippe := false
## Bier mit Strohhalm
var strohhalm := false
## Das Pflicht-Bier im Hinterhof gibt Fistus nicht her
var pflicht := false


static func neu(art_: String, voll := true) -> Sache:
	var s := Sache.new()
	s.art = art_
	if not ARTEN.has(art_):
		push_error("Unbekannte Sache: " + art_)
		s.art = "flasche_gruen"
	# Die Zigarette wandert in den Mund und wirkt nicht. Beim Feuerlöscher sind es die Stöße Schaum.
	if s.klasse() == "waffe":
		s.portionen = int(Werte.zahl("kampf", "loescher.schaum")) if art_ == "loescher" else 0
		return s
	s.portionen = int(Werte.zahl("substanzen", s.substanz() + ".portionen")) if voll and art_ != "zigarette" else 0
	if art_ == "rest":
		s.kippe = Spiel.zufall.randf() < 0.5
	return s


## Aus dem Namen des Netzes, etwa flasche_gruen_zacken. null, wenn es das nicht gibt.
static func aus_netzname(name_: String) -> Sache:
	var schlaege_ := 1 if name_.ends_with("_ohne_boden") else (2 if name_.ends_with("_zacken") else 0)
	var art_ := name_.trim_suffix("_ohne_boden").trim_suffix("_zacken")
	if not ARTEN.has(art_):
		return null
	var s := neu(art_, schlaege_ == 0)
	s.schlaege = schlaege_
	return s


func klasse() -> String:
	return ARTEN[art].klasse


## Name in substanzen.cfg, auch wenn schon leer
func substanz() -> String:
	return "pflichtbier" if pflicht else ARTEN[art].substanz


func voll() -> bool:
	return portionen > 0 and (schlaege == 0 or ist_waffe())


func ist_waffe() -> bool:
	return klasse() == "waffe"


func ist_getraenk() -> bool:
	return klasse() in ["flasche", "dose", "becher"]


## Nach dem letzten Schluck: Gefäße bleiben, alles andere ist weg
func bleibt_leer() -> bool:
	return ist_getraenk()


func netzname() -> String:
	var n := "becher" if art == "rest" else art
	if klasse() == "flasche" and schlaege > 0:
		return n + ("_ohne_boden" if schlaege == 1 else "_zacken")
	return n


func netz() -> Node3D:
	var n := hole_netz(netzname())
	if kippe:
		# Man sieht sie schwimmen
		var k := hole_netz("kippe")
		k.position = Vector3(-0.008, 0.092, 0.012)
		k.rotation_degrees = Vector3(74, 40, 0)
		k.scale = Vector3.ONE * 1.35
		n.add_child(k)
	if strohhalm:
		var h := Bau.klotz(Vector3(0.02, 0.05, 0), Vector3(0.008, 0.17, 0.008), Color("#d8301c"))
		h.rotation_degrees.z = -12.0
		n.add_child(h)
	return n


## Kopie eines Netzes aus requisiten.glb, strasse.glb, imbiss.glb oder unfug.glb in modelle/
static func hole_netz(name_: String) -> Node3D:
	if _netze.is_empty():
		for datei: String in ["requisiten", "strasse", "imbiss", "unfug", "rausch", "kleidung", "peruecke"]:
			var szene: Node = load("res://modelle/%s.glb" % datei).instantiate()
			for k: Node in szene.get_children():
				if k is MeshInstance3D:
					_netze[String(k.name)] = k.mesh
			szene.free()
	var m := MeshInstance3D.new()
	if Gerichte.ist(name_) or Waffen.ist(name_):
		m.mesh = Gerichte.netz(name_) if Gerichte.ist(name_) else Waffen.netz(name_)
		m.material_override = Materialien.hole("Kulisse")
		return m
	if not _netze.has(name_):
		push_error("Requisite fehlt: " + name_)
		return m
	m.mesh = _netze[name_]
	Materialien.anwenden(m)
	return m


static func leeren() -> void:
	_netze.clear()
