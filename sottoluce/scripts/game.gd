extends Node
## Stato globale, input, suoni generati e funzioni di disegno condivise.

const Art := preload("res://scripts/art.gd")
var font: Font
const SAVE_PATH := "user://salvataggio3.cfg"
const ITEM_INFO := {
	"Biscotto": {"tipo": "cura", "val": 40, "prezzo": 15, "desc": "Cura 40 PV"},
	"Pane caldo": {"tipo": "cura", "val": 65, "prezzo": 28, "desc": "Cura 65 PV"},
	"Minestra": {"tipo": "cura", "val": 90, "prezzo": 40, "desc": "Cura 90 PV"},
	"Zuppa di stelle": {"tipo": "gruppo", "val": 55, "prezzo": 75, "desc": "Cura 55 PV a tutti"},
	"Tè di luna": {"tipo": "tp", "val": 50, "prezzo": 35, "desc": "+50 TP"},
	"Candela fenice": {"tipo": "rianima", "val": 0, "prezzo": 90, "desc": "Rialza un alleato"},
	"Bomba di cera": {"tipo": "bomba", "val": 70, "prezzo": 60, "desc": "70 danni a tutti i nemici"},
	"Piuma quieta": {"tipo": "pieta", "val": 30, "prezzo": 55, "desc": "+30% pietà a tutti"},
}
## Armi e armature. "who" vuoto: la può usare chiunque.
const GEAR := {
	"Bacchetta di ramo": {"slot": "arma", "who": "Nina", "val": 0, "prezzo": 0},
	"Spillo d'argento": {"slot": "arma", "who": "Nina", "val": 5, "prezzo": 90},
	"Spada del faro": {"slot": "arma", "who": "Nina", "val": 11, "prezzo": 220},
	"Martello vecchio": {"slot": "arma", "who": "Bruno", "val": 0, "prezzo": 0},
	"Martello da fabbro": {"slot": "arma", "who": "Bruno", "val": 6, "prezzo": 110},
	"Piccone dorato": {"slot": "arma", "who": "Bruno", "val": 12, "prezzo": 240},
	"Penna spuntata": {"slot": "arma", "who": "Pix", "val": 0, "prezzo": 0},
	"Segnalibro affilato": {"slot": "arma", "who": "Pix", "val": 5, "prezzo": 80},
	"Stilo stellare": {"slot": "arma", "who": "Pix", "val": 10, "prezzo": 200},
	"Mantello cerato": {"slot": "armatura", "who": "", "val": 2, "prezzo": 60},
	"Gilet imbottito": {"slot": "armatura", "who": "", "val": 4, "prezzo": 120},
	"Corazza di rame": {"slot": "armatura", "who": "Bruno", "val": 7, "prezzo": 190},
	"Veste dei ricordi": {"slot": "armatura", "who": "", "val": 7, "prezzo": 300},
	"Ciondolo riflettente": {"slot": "armatura", "who": "", "val": 3, "prezzo": 145},
	"Amuleto delle lucciole": {"slot": "armatura", "who": "", "val": 5, "prezzo": 0},
	"Mantello dell'alba": {"slot": "armatura", "who": "", "val": 8, "prezzo": 0},
	"Anello delle voci": {"slot": "armatura", "who": "", "val": 10, "prezzo": 0},
}

var party: Array = []
var items: Array = []
var gear: Array = []
var diary: Array = []
var lumen := 0
var flags: Dictionary = {}
var room := 0
var pos := Vector2(120, 260)
var _sounds := {}
var _players: Array[AudioStreamPlayer] = []
var _music: AudioStreamPlayer


func _ready() -> void:
	font = load("res://font/VT323-Regular.ttf")
	_setup_input()
	for i in 6:
		var p := AudioStreamPlayer.new()
		add_child(p)
		_players.append(p)
	_sounds = {
		"blip": _tone([660.0], 0.03), "move": _tone([440.0], 0.04),
		"ok": _tone([523.0, 784.0], 0.06), "hit": _tone([160.0, 90.0], 0.08),
		"hurt": _tone([220.0, 110.0], 0.1), "heal": _tone([523.0, 659.0, 784.0], 0.08),
		"graze": _tone([1200.0], 0.025), "win": _tone([523.0, 659.0, 784.0, 1046.0], 0.13),
	}
	_music = AudioStreamPlayer.new()
	_music.volume_db = -14.0
	add_child(_music)
	new_game()


func new_game() -> void:
	party = [
		_member("Nina", Color("4fd8ff"), 90, 12, ["Parla", "Analizza"]),
		_member("Bruno", Color("ffb347"), 120, 15, ["Sorridi"]),
	]
	items = ["Biscotto", "Biscotto", "Minestra", "Tè di luna"]
	gear = []
	diary = []
	lumen = 30
	flags = {}
	room = 0
	pos = Vector2(120, 260)


func _member(n: String, c: Color, hp: int, atk: int, acts: Array) -> Dictionary:
	var weapon: String = {"Nina": "Bacchetta di ramo", "Bruno": "Martello vecchio", "Pix": "Penna spuntata"}[n]
	return {"name": n, "color": c, "hp": hp, "max": hp, "atk": atk, "acts": acts, "arma": weapon, "armatura": ""}


func attack(m: Dictionary) -> int:
	return m.atk + (GEAR[m.arma].val if m.arma != "" else 0)


func defense(m: Dictionary) -> int:
	return GEAR[m.armatura].val if m.armatura != "" else 0


func price(n: String) -> int:
	return ITEM_INFO[n].prezzo if ITEM_INFO.has(n) else GEAR[n].prezzo


func add_pix() -> void:
	if party.size() < 3:
		party.append(_member("Pix", Color("d68bff"), 75, 10, ["Canticchia"]))
	flags["pix"] = true


func heal_all() -> void:
	for m in party:
		m.hp = m.max


func save_game() -> bool:
	var cfg := ConfigFile.new()
	cfg.set_value("s", "party", party)
	cfg.set_value("s", "items", items)
	cfg.set_value("s", "flags", flags)
	cfg.set_value("s", "room", room)
	cfg.set_value("s", "pos", pos)
	cfg.set_value("s", "gear", gear)
	cfg.set_value("s", "diary", diary)
	cfg.set_value("s", "lumen", lumen)
	return cfg.save(SAVE_PATH) == OK


func load_game() -> bool:
	var cfg := ConfigFile.new()
	if cfg.load(SAVE_PATH) != OK:
		return false
	party = cfg.get_value("s", "party", party)
	items = cfg.get_value("s", "items", items)
	flags = cfg.get_value("s", "flags", {})
	room = cfg.get_value("s", "room", 0)
	pos = cfg.get_value("s", "pos", Vector2(120, 260))
	gear = cfg.get_value("s", "gear", [])
	diary = cfg.get_value("s", "diary", [])
	lumen = cfg.get_value("s", "lumen", 0)
	return true


func _setup_input() -> void:
	var map := {
		"su": [[KEY_UP, KEY_W], JOY_BUTTON_DPAD_UP],
		"giu": [[KEY_DOWN, KEY_S], JOY_BUTTON_DPAD_DOWN],
		"sinistra": [[KEY_LEFT, KEY_A], JOY_BUTTON_DPAD_LEFT],
		"destra": [[KEY_RIGHT, KEY_D], JOY_BUTTON_DPAD_RIGHT],
		"conferma": [[KEY_Z, KEY_ENTER, KEY_SPACE], JOY_BUTTON_A],
		"annulla": [[KEY_X, KEY_SHIFT, KEY_ESCAPE], JOY_BUTTON_B],
		"menu": [[KEY_C, KEY_TAB], JOY_BUTTON_Y],
	}
	for action in map:
		InputMap.add_action(action)
		for k in map[action][0]:
			var ev := InputEventKey.new()
			ev.physical_keycode = k
			InputMap.action_add_event(action, ev)
		var joy := InputEventJoypadButton.new()
		joy.button_index = map[action][1]
		InputMap.action_add_event(action, joy)
	var axes := {"sinistra": [JOY_AXIS_LEFT_X, -1.0], "destra": [JOY_AXIS_LEFT_X, 1.0],
		"su": [JOY_AXIS_LEFT_Y, -1.0], "giu": [JOY_AXIS_LEFT_Y, 1.0]}
	for action in axes:
		var m := InputEventJoypadMotion.new()
		m.axis = axes[action][0]
		m.axis_value = axes[action][1]
		InputMap.action_add_event(action, m)


func _wave(data: PackedByteArray, freq: float, dur: float, vol: float) -> void:
	var rate := 22050
	var n := int(rate * dur)
	for i in n:
		var v := 0.0
		if freq > 0.0:
			v = (1.0 if fmod(i * freq / rate, 1.0) < 0.5 else -1.0) * vol * (1.0 - float(i) / n)
		data.append(int(v * 127.0) & 0xFF)


func _stream(data: PackedByteArray, loop: bool) -> AudioStreamWAV:
	var s := AudioStreamWAV.new()
	s.format = AudioStreamWAV.FORMAT_8_BITS
	s.mix_rate = 22050
	s.data = data
	if loop:
		s.loop_mode = AudioStreamWAV.LOOP_FORWARD
		s.loop_end = data.size()
	return s


func _tone(freqs: Array, dur: float) -> AudioStreamWAV:
	var d := PackedByteArray()
	for f in freqs:
		_wave(d, f, dur, 0.3)
	return _stream(d, false)


func sfx(n: String) -> void:
	for p in _players:
		if not p.playing:
			p.stream = _sounds[n]
			p.play()
			return


func music(kind: String) -> void:
	var tunes := {
		"mondo": [[0, 4, 7, 12, 7, 4, 2, 5, 9, 14, 9, 5, -3, 0, 4, 9, 4, 0], 0.24],
		"lotta": [[0, 0, 12, 0, 7, 0, 10, 8, -2, -2, 10, -2, 5, -2, 8, 7], 0.13],
		"boss": [[0, 1, 0, 7, 0, 1, 0, 8, -4, -3, -4, 3, -5, -4, -5, 2], 0.11],
		"alba": [[0, 4, 7, 11, 7, 4, 2, 6, 9, 14, 9, 6, 0, 3, 7, 12, 7, 3], 0.26],
	}
	var d := PackedByteArray()
	for note in tunes[kind][0]:
		_wave(d, 220.0 * pow(2.0, note / 12.0), tunes[kind][1], 0.22)
	_music.stream = _stream(d, true)
	_music.play()


func text(ci: CanvasItem, at: Vector2, s: String, col := Color.WHITE, size := 18) -> void:
	ci.draw_string(font, at.round(), s, HORIZONTAL_ALIGNMENT_LEFT, -1, int(size * 1.3), col)


func box(ci: CanvasItem, r: Rect2, border := Color.WHITE) -> void:
	ci.draw_rect(r, Color(0.02, 0.02, 0.05))
	ci.draw_rect(r, border, false, 4.0)


func paragraph(ci: CanvasItem, at: Vector2, s: String, width: float) -> void:
	text(ci, at, "*", Color.WHITE)
	ci.draw_multiline_string(font, at + Vector2(22, 0), s, HORIZONTAL_ALIGNMENT_LEFT, width - 22, 24)


func _blit(ci: CanvasItem, tex: Texture2D, feet: Vector2, sc: float, tint := Color.WHITE) -> void:
	var size := tex.get_size() * sc
	ci.draw_texture_rect(tex, Rect2((feet - Vector2(size.x / 2.0, size.y)).round(), size), false, tint)


## Personaggio: i piedi stanno in "at".
func hero(ci: CanvasItem, at: Vector2, who: String, step := 0.0, sc := 1.0, tint := Color.WHITE) -> void:
	ci.draw_rect(Rect2(at + Vector2(-9, -3) * sc * 1.5, Vector2(18, 4) * sc * 1.5), Color(0, 0, 0, 0.35))
	var frame := 0 if step == 0.0 else 1 + int(floor(step / PI)) % 2
	var bob := -absf(sin(step)) * 2.0
	_blit(ci, Art.sprite(who, frame), at + Vector2(0, bob), 2.0 * sc, tint)


func creature(ci: CanvasItem, at: Vector2, kind: String, t: float, sc := 3.0) -> void:
	if kind in ["Archivista", "Talpone", "Custode", "Sentinella del Cuore"]:
		sc *= 1.6
	_blit(ci, Art.sprite(kind), at + Vector2(0, sin(t * 3.0) * 3.0), sc)
