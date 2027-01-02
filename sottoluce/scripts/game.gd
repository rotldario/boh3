extends Node
## Stato globale, input, suoni generati e funzioni di disegno condivise.

const Art := preload("res://scripts/art.gd")
const SETTINGS_PATH := "user://impostazioni.cfg"
const QUEST_STEP_LABELS := {
	"challenge_calcetto": "Supera il calcetto",
	"pix": "Recluta Pix",
	"challenge_specchi": "Risolvi gli specchi",
	"e1": "Vinci il primo scontro nel Bosco",
	"e2": "Vinci il secondo scontro nel Bosco",
	"e9": "Vinci lo scontro con la Lucciola",
	"challenge_memory": "Completa il Memory",
	"e3": "Vinci il primo scontro in Biblioteca",
	"e4": "Vinci il secondo scontro in Biblioteca",
	"boss_libri": "Affronta l'Archivista",
	"e5": "Vinci il primo scontro in Miniera",
	"e6": "Vinci il secondo scontro in Miniera",
	"boss_talpa": "Affronta il Talpone",
	"boss_cuore": "Affronta la Sentinella",
	"e7": "Vinci il primo scontro nella Torre",
	"e8": "Vinci il secondo scontro nella Torre",
	"boss": "Affronta il Custode",
	"challenge_lanterne": "Ripeti la sequenza delle lanterne",
	"premio_labirinto": "Trova l'uscita del labirinto",
	"chiave_labirinto": "Trova la chiave delle radici",
	"premio_labirinto_esplorabile": "Apri il cancello del labirinto",
	"premio_magazzino": "Supera la prova del magazzino",
	"premio_campanile": "Suona la campana",
	"premio_radici": "Consegna gli echi alla Radice antica",
	"premio_vetro_mare": "Assembla il ciondolo di vetro marino",
	"marea_granchio": "Supera il guardiano della grotta",
	"marea_riccio": "Supera il riccio di corallo",
	"faro_medusa": "Affronta la custode del faro",
	"faro_nautilo": "Affronta il nautilo abissale",
	"santuario_sirena": "Supera la guardiana del Santuario",
}
const MEMORY_STEP_LABELS := ["Piazza", "Bosco", "Biblioteca", "Miniera", "Torre"]
const PUZZLE_STEP_LABELS := ["Piazza", "Bosco", "Biblioteca", "Miniera", "Torre"]
const HOUSE_STEP_LABELS := ["Madama Filanda", "Corvo Postino", "Fornace", "Carillon", "Riflesso"]
const FISH_STEP_LABELS := ["Alborella d'inchiostro", "Carpa di cera", "Pesce lanterna", "Anguilla scribacchina", "Il Vecchio Luccio", "Sogliola d'argento", "Luccio lunare"]
const SEA_GLASS_STEP_LABELS := ["Primo frammento di vetro marino", "Secondo frammento di vetro marino", "Terzo frammento di vetro marino"]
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
	"Elisir d'Alba": {"tipo": "cura_tp", "val": 45, "tp": 25, "prezzo": 65, "desc": "Cura 45 PV e +25 TP"},
	"Ambra Dorata": {"tipo": "cura", "val": 110, "prezzo": 55, "desc": "Cura 110 PV"},
}
## Armi e armature. "who" vuoto: la può usare chiunque.
const GEAR := {
	"Corona del borgo": {"slot": "armatura", "who": "", "val": 12, "prezzo": 900},
	"Mantello d'ombra": {"slot": "armatura", "who": "", "val": 6, "prezzo": 250},
	"Amuleto del filo": {"slot": "armatura", "who": "", "val": 8, "prezzo": 400},
	"Cappello del pescatore": {"slot": "armatura", "who": "", "val": 6, "prezzo": 250},
	"Cappello delle Maree": {"slot": "armatura", "who": "", "val": 9, "prezzo": 0},
	"Ciondolo di vetro marino": {"slot": "armatura", "who": "", "val": 7, "prezzo": 0},
	"Cintura del campione": {"slot": "armatura", "who": "", "val": 10, "prezzo": 600},
	"Diadema degli enigmi": {"slot": "armatura", "who": "", "val": 9, "prezzo": 500},
	"Bacchetta di ramo": {"slot": "arma", "who": "Nina", "val": 0, "prezzo": 0},
	"Spillo d'argento": {"slot": "arma", "who": "Nina", "val": 5, "prezzo": 90},
	"Spada del faro": {"slot": "arma", "who": "Nina", "val": 11, "prezzo": 220},
	"Lama di Quarzo": {"slot": "arma", "who": "Nina", "val": 8, "prezzo": 150},
	"Martello vecchio": {"slot": "arma", "who": "Bruno", "val": 0, "prezzo": 0},
	"Martello da fabbro": {"slot": "arma", "who": "Bruno", "val": 6, "prezzo": 110},
	"Martello di Luna": {"slot": "arma", "who": "Bruno", "val": 9, "prezzo": 165},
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
	"Ciondolo del rintocco": {"slot": "armatura", "who": "", "val": 14, "prezzo": 0},
	"Spilla della lanterna": {"slot": "armatura", "who": "", "val": 6, "prezzo": 180},
	"Corona della Sirena": {"slot": "armatura", "who": "", "val": 12, "prezzo": 0},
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
var audio_volume := 1.0
## 0 facile, 1 normale, 2 difficile.
var difficulty := 1
const DIFFICULTY_NAMES := ["Facile", "Normale", "Difficile"]
const DAMAGE_SCALE := [0.6, 1.0, 1.35]
## Cicli di Nuova Partita+ completati e sblocco della modalità.
var ngplus := 0
var ngplus_unlocked := false


func _ready() -> void:
	font = load("res://font/VT323-Regular.ttf")
	_load_audio_settings()
	_load_difficulty()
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
	add_child(_music)
	_apply_audio_volume()
	new_game()


func _load_audio_settings() -> void:
	if not FileAccess.file_exists(SETTINGS_PATH):
		return
	var cfg := ConfigFile.new()
	var err := cfg.load(SETTINGS_PATH)
	if err != OK:
		push_warning("Impossibile leggere le impostazioni audio: %s" % error_string(err))
		return
	var saved: Variant = cfg.get_value("audio", "volume", audio_volume)
	if typeof(saved) != TYPE_INT and typeof(saved) != TYPE_FLOAT:
		push_warning("Impostazione del volume non valida; verrà usato il valore predefinito.")
		return
	audio_volume = clampf(float(saved), 0.0, 1.0)


func _load_difficulty() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(SETTINGS_PATH) == OK:
		difficulty = clampi(int(cfg.get_value("gioco", "difficolta", 1)), 0, 2)
		ngplus_unlocked = bool(cfg.get_value("gioco", "ngplus_sbloccato", false))


func set_difficulty(value: int) -> bool:
	difficulty = clampi(value, 0, 2)
	return _save_settings()


## Sblocca (una sola volta) la Nuova Partita+ dopo il finale.
func unlock_ngplus() -> void:
	if ngplus_unlocked:
		return
	ngplus_unlocked = true
	_save_settings()


func _save_settings() -> bool:
	var cfg := ConfigFile.new()
	cfg.set_value("audio", "volume", audio_volume)
	cfg.set_value("gioco", "difficolta", difficulty)
	cfg.set_value("gioco", "ngplus_sbloccato", ngplus_unlocked)
	return cfg.save(SETTINGS_PATH) == OK


func _apply_audio_volume() -> void:
	var volume_db := linear_to_db(audio_volume) if audio_volume > 0.0 else -80.0
	for player in _players:
		player.volume_db = volume_db
	if _music != null:
		_music.volume_db = -14.0 + volume_db


func set_audio_volume(value: float) -> bool:
	audio_volume = clampf(value, 0.0, 1.0)
	_apply_audio_volume()
	return _save_settings()


func new_game(keep := false) -> void:
	# In Nuova Partita+ si conservano equipaggiamento, metà dei lumen e il ciclo.
	var kept_gear: Array = gear if keep else []
	var kept_lumen := int(lumen / 2.0) if keep else 0
	var cycles := ngplus + 1 if keep else 0
	party = [
		_member("Nina", Color("4fd8ff"), 90, 12, ["Parla", "Analizza"]),
		_member("Bruno", Color("ffb347"), 120, 15, ["Sorridi"]),
	]
	items = ["Biscotto", "Biscotto", "Minestra", "Tè di luna"]
	gear = kept_gear
	diary = []
	lumen = 30 + kept_lumen
	flags = {}
	room = 0
	pos = Vector2(120, 260)
	ngplus = cycles


func _member(n: String, c: Color, hp: int, atk: int, acts: Array) -> Dictionary:
	var weapon: String = {"Nina": "Bacchetta di ramo", "Bruno": "Martello vecchio", "Pix": "Penna spuntata"}[n]
	return {"name": n, "color": c, "hp": hp, "max": hp, "atk": atk, "acts": acts, "arma": weapon, "armatura": ""}


func attack(m: Dictionary) -> int:
	return m.atk + (GEAR[m.arma].val if m.arma != "" else 0) + 3 * talent("filo")


func defense(m: Dictionary) -> int:
	var bonus := 2 if equipped_count() >= party.size() * 2 and party.size() > 0 else 0
	return (GEAR[m.armatura].val if m.armatura != "" else 0) + 2 * talent("scorza") + bonus


func talent(key: String) -> int:
	return int(flags.get("tal_" + key, 0))


func price(n: String) -> int:
	return ITEM_INFO[n].prezzo if ITEM_INFO.has(n) else GEAR[n].prezzo


func add_pix() -> void:
	if party.size() < 3:
		party.append(_member("Pix", Color("d68bff"), 75, 10, ["Canticchia"]))
		party.back().max += 15 * talent("vigore")
		party.back().hp = party.back().max
	flags["pix"] = true


func heal_all() -> void:
	for m in party:
		m.hp = m.max


func heal_member(m: Dictionary, amount: int) -> int:
	if m.get("hp", 0) <= 0:
		return 0
	var before := int(m.hp)
	m.hp = mini(int(m.hp) + maxi(0, amount), int(m.max))
	return int(m.hp) - before


func equipped_count() -> int:
	var count := 0
	for m in party:
		if str(m.get("arma", "")) != "":
			count += 1
		if str(m.get("armatura", "")) != "":
			count += 1
	return count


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
	cfg.set_value("s", "ngplus", ngplus)
	return cfg.save(SAVE_PATH) == OK


func load_game() -> bool:
	var cfg := ConfigFile.new()
	if cfg.load(SAVE_PATH) != OK:
		return false
	party = cfg.get_value("s", "party", party)
	items = cfg.get_value("s", "items", items)
	flags = cfg.get_value("s", "flags", {})
	room = clampi(int(cfg.get_value("s", "room", 0)), 0, 13)
	pos = cfg.get_value("s", "pos", Vector2(120, 260))
	gear = cfg.get_value("s", "gear", [])
	diary = cfg.get_value("s", "diary", [])
	lumen = cfg.get_value("s", "lumen", 0)
	ngplus = maxi(int(cfg.get_value("s", "ngplus", 0)), 0)
	return true


func _mission_step_label(key: String) -> String:
	if QUEST_STEP_LABELS.has(key):
		return QUEST_STEP_LABELS[key]
	if key.begins_with("m"):
		return "Recupera il ricordo nella " + MEMORY_STEP_LABELS[int(key.substr(1))]
	if key.begins_with("puzzle_"):
		return "Risolvi il puzzle della " + PUZZLE_STEP_LABELS[int(key.substr(7, 1))]
	if key.begins_with("stele"):
		return "Risolvi la stele della " + PUZZLE_STEP_LABELS[int(key.substr(5, 1))]
	if key.begins_with("pesce_"):
		return "Cattura: " + FISH_STEP_LABELS[int(key.substr(6, 1))]
	if key.begins_with("vetro_mare_"):
		return SEA_GLASS_STEP_LABELS[int(key.get_slice("_", 2)) - 1]
	if key.begins_with("premio_casa_"):
		return "Libera: " + HOUSE_STEP_LABELS[int(key.substr(12, 1))]
	if key.begins_with("rintocco_campanile_"):
		return "Raccogli il rintocco %s" % key.get_slice("_", 2)
	if key.begins_with("eco_radici_"):
		return "Raccogli l'eco %s" % key.get_slice("_", 2)
	return key


func _mission(id: String, title: String, description: String, keys: Array, unlocked := true) -> Dictionary:
	var progress := 0
	var steps: Array = []
	for key in keys:
		var done: bool = flags.has(key)
		if done:
			progress += 1
		steps.append({"label": _mission_step_label(str(key)), "done": done})
	return _mission_progress(id, title, description, progress, keys.size(), unlocked, steps)


func _mission_progress(id: String, title: String, description: String, progress: int, total: int, unlocked := true, steps: Array = []) -> Dictionary:
	return {
		"id": id,
		"title": title,
		"description": description,
		"progress": progress,
		"total": total,
		"done": progress == total,
		"unlocked": unlocked,
		"steps": steps,
	}


func mission_log() -> Array:
	var campaign := [
		_mission("calcetto", "La prova del calcetto", "Segna tre goal al tabellone per aprire la strada.", ["challenge_calcetto"]),
		_mission("bosco", "Il Bosco d'Inchiostro", "Trova Pix, supera gli specchi e libera il sentiero.", ["pix", "challenge_specchi", "e1", "e2", "e9"]),
		_mission("stelle", "Le Stelle della Biblioteca", "Completa il Memory delle Stelle.", ["challenge_memory"]),
		_mission("archivista", "Il frammento dell'Archivista", "Supera gli incontri della biblioteca e affronta l'Archivista.", ["e3", "e4", "boss_libri"]),
		_mission("cuore", "Il cuore della torre", "Supera gli incontri della miniera, il Talpone e la Sentinella.", ["e5", "e6", "boss_talpa", "boss_cuore"]),
		_mission("custode", "La vetta della torre", "Sconfiggi o risparmia i guardiani e affronta il Custode.", ["e7", "e8", "boss"]),
	]
	for i in campaign.size():
		campaign[i]["unlocked"] = i == 0 or bool(campaign[i - 1].done)

	var quests: Array = campaign
	var memory_keys: Array = []
	var puzzle_keys: Array = []
	var stele_keys: Array = []
	var fish_keys: Array = []
	for i in 5:
		memory_keys.append("m%d" % i)
		puzzle_keys.append("puzzle_%d_completato" % i)
		stele_keys.append("stele%d" % i)
	for i in 7:
		fish_keys.append("pesce_%d" % i)
	quests.append(_mission("ricordi", "I ricordi di Tilde", "Trova i cinque ricordi nascosti per sbloccare il finale vero.", memory_keys))
	quests.append(_mission("puzzle", "Enigmi delle cinque aree", "Risolvi i puzzle ambientali nelle prime cinque aree.", puzzle_keys, flags.has("storia0")))
	quests.append(_mission("steli", "Le cinque steli", "Risolvi gli enigmi delle steli e raccogli le ricompense.", stele_keys, flags.has("storia0")))
	quests.append(_mission("lanterne", "Le Lanterne del Profondo", "Ripeti la sequenza delle lanterne nella Miniera.", ["challenge_lanterne"], flags.has("storia3")))
	quests.append(_mission("labirinto", "Il labirinto al buio", "Raggiungi l'uscita e trova il premio nel Bosco.", ["premio_labirinto"], flags.has("storia1")))
	quests.append(_mission("labirinto_radici", "Il sigillo delle radici", "Trova la chiave e apri il cancello nel Labirinto delle Radici.", ["chiave_labirinto", "premio_labirinto_esplorabile"], flags.has("storia9")))
	quests.append(_mission("pesca", "Collezione di pesca", "Cattura almeno una volta ciascuna delle sette specie al Molo delle Maree.", fish_keys, flags.has("storia10")))
	var sea_glass_keys: Array = ["vetro_mare_1", "vetro_mare_2", "vetro_mare_3", "premio_vetro_mare"]
	quests.append(_mission("vetro_mare", "I vetri delle maree", "Raccogli i tre frammenti di vetro marino al Molo delle Maree.", sea_glass_keys, flags.has("storia10")))
	quests.append(_mission("grotta_maree", "I guardiani della grotta", "Raggiungi la Grotta di Sale e supera il Granchio di Sale e il Riccio di Corallo.", ["marea_granchio", "marea_riccio"], flags.has("storia10")))
	quests.append(_mission("faro_sommerso", "La luce sotto le onde", "Raggiungi il Faro Sommerso e affronta la Medusa di Vetro, il Nautilo Abissale e l'Ombra di Marea.", ["faro_medusa", "faro_nautilo", "faro_ombra"], flags.has("marea_granchio") and flags.has("marea_riccio")))
	quests.append(_mission("santuario_maree", "La voce del Santuario", "Attraversa il Santuario delle Maree e libera la Sirena di Corallo dal suo canto.", ["santuario_sirena"], flags.has("faro_ombra")))
	var arena_progress := 8 if flags.has("premio_arena") else clampi(int(flags.get("arena_onda", 0)), 0, 8)
	var arena_steps: Array = []
	for i in 8:
		arena_steps.append({"label": "Supera l'ondata %d" % (i + 1), "done": i < arena_progress})
	quests.append(_mission_progress("arena", "Campioni dell'arena", "Completa tutte le ondate dell'arena in Piazza.", arena_progress, 8, flags.has("storia0"), arena_steps))

	var house_keys: Array = []
	for i in 5:
		house_keys.append("premio_casa_%d" % i)
	house_keys.append("premio_magazzino")
	var borgo_mission := _mission("borgo", "Aiutare il Borgo", "Libera le cinque case e supera la prova del magazzino.", house_keys, flags.has("borgo_visto"))
	quests.append(borgo_mission)

	var bell_keys: Array = ["rintocco_campanile_1", "rintocco_campanile_2", "rintocco_campanile_3", "premio_campanile"]
	quests.append(_mission("campanile", "I rintocchi perduti", "Raccogli tre rintocchi e riattiva la campana.", bell_keys, borgo_mission.done))

	var echo_keys: Array = ["eco_radici_1", "eco_radici_2", "eco_radici_3", "premio_radici"]
	quests.append(_mission("osservatorio", "Le voci dell'Osservatorio", "Raccogli i tre echi e restituiscili alla Radice antica.", echo_keys, flags.get("epilogo_sbloccato", false)))
	return quests


func set_tracked_mission(id: String) -> bool:
	if not id.is_empty():
		var found := false
		for mission in mission_log():
			if mission.id == id:
				if mission.done or not mission.unlocked:
					return false
				found = true
				break
		if not found:
			return false

	var previous := str(flags.get("missione_tracciata", ""))
	if id.is_empty():
		flags.erase("missione_tracciata")
	else:
		flags["missione_tracciata"] = id
	if save_game():
		return true
	if previous.is_empty():
		flags.erase("missione_tracciata")
	else:
		flags["missione_tracciata"] = previous
	return false


func active_main_mission() -> Dictionary:
	var quests := mission_log()
	for i in 6:
		var mission: Dictionary = quests[i]
		if not mission.done:
			return mission
	return {}


func tracked_mission() -> Dictionary:
	var tracked_id := str(flags.get("missione_tracciata", ""))
	if not tracked_id.is_empty():
		for mission in mission_log():
			if mission.id == tracked_id and mission.unlocked and not mission.done:
				return mission
	return active_main_mission()


func _setup_input() -> void:
	InputMap.add_action("mappa")
	var map_key := InputEventKey.new()
	map_key.physical_keycode = KEY_M
	InputMap.action_add_event("mappa", map_key)
	var map_button := InputEventJoypadButton.new()
	map_button.button_index = JOY_BUTTON_BACK
	InputMap.action_add_event("mappa", map_button)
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
