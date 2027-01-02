extends Node2D
## Zaino (oggetti, equipaggiamento, stato, diario) e negozio.

signal closed

const Battle := preload("res://scripts/battle.gd")
const TABS := ["OGGETTI", "EQUIPAGGIA", "STATO", "MISSIONI", "DIARIO", "BESTIARIO"]
const STOCK := ["Biscotto", "Pane caldo", "Minestra", "Zuppa di stelle", "Tè di luna", "Candela fenice", "Bomba di cera", "Piuma quieta", "Elisir d'Alba", "Ambra Dorata",
	"Spillo d'argento", "Lama di Quarzo", "Martello da fabbro", "Martello di Luna", "Segnalibro affilato", "Mantello cerato", "Gilet imbottito", "Corazza di rame", "Ciondolo riflettente", "Spilla della lanterna"]

var shop := false
var tab := 0
var row := -1 # -1: scelta della scheda
var who := 0
var item := -1
var note := ""


func _ready() -> void:
	if shop:
		row = 0
		note = "Oreste: Guarda pure, ma le mani pulite!"


func _rows() -> Array:
	if shop:
		return STOCK
	match tab:
		0: return Game.items
		1: return Game.gear if item < 0 else []
		3:
			var titles: Array = []
			for mission in Game.mission_log():
				titles.append(mission.title)
			return titles
		4: return Game.diary
		5: return Battle.STATS.keys().filter(func(k): return Game.flags.has("visto_" + k))
	return Game.party


func _process(_delta: float) -> void:
	queue_redraw()
	var dx := int(Input.is_action_just_pressed("destra")) - int(Input.is_action_just_pressed("sinistra"))
	var dy := int(Input.is_action_just_pressed("giu")) - int(Input.is_action_just_pressed("su"))
	var ok := Input.is_action_just_pressed("conferma")
	var back := Input.is_action_just_pressed("annulla") or Input.is_action_just_pressed("menu")
	if dx != 0 or dy != 0:
		Game.sfx("move")
	if row < 0:
		if dx != 0:
			tab = posmod(tab + dx, TABS.size())
			note = ""
		if back:
			closed.emit()
		elif (ok or dy > 0) and not _rows().is_empty():
			row = 0
		return
	var list := _rows()
	if item >= 0:
		# Scelta del personaggio per un oggetto o un equipaggiamento.
		who = posmod(who + dx + dy, Game.party.size())
		if back:
			item = -1
		elif ok:
			_apply()
		return
	if back:
		if shop:
			closed.emit()
		row = -1
		return
	if list.is_empty():
		row = -1
		return
	row = posmod(row + dy, list.size())
	if ok:
		if shop:
			_buy(list[row])
		elif tab < 2:
			item = row
			who = 0
		elif tab == 3:
			var mission: Dictionary = Game.mission_log()[row]
			if mission.done or not mission.unlocked:
				note = "Missione non disponibile."
			else:
				var id: String = str(mission.id)
				var clearing := str(Game.flags.get("missione_tracciata", "")) == id
				if Game.set_tracked_mission("" if clearing else id):
					note = "Tracciamento rimosso." if clearing else "Obiettivo fissato."
					Game.sfx("ok")
				else:
					note = "Salvataggio non riuscito."


func _buy(n: String) -> void:
	var price: int = Game.price(n)
	if Game.lumen < price:
		note = "Oreste: Non bastano i lumen."
		return
	Game.lumen -= price
	if Game.ITEM_INFO.has(n):
		Game.items.append(n)
	else:
		Game.gear.append(n)
	note = "Hai comprato: %s." % n
	Game.sfx("ok")


func _apply() -> void:
	var m: Dictionary = Game.party[who]
	if tab == 0:
		var info: Dictionary = Game.ITEM_INFO[Game.items[item]]
		match info.tipo:
			"cura":
				if m.hp <= 0:
					note = "È a terra: serve la Candela fenice."
					return
				var healed := Game.heal_member(m, int(info.val))
				note = "%s recupera %d PV." % [m.name, healed]
				Game.sfx("heal")
			"gruppo":
				for x in Game.party:
					if x.hp > 0:
						x.hp = mini(x.hp + info.val, x.max)
			"rianima":
				if m.hp > 0:
					note = "Sta già in piedi."
					return
				m.hp = int(m.max / 2.0)
			_:
				note = "Si usa solo in battaglia."
				item = -1
				return
		Game.items.remove_at(item)
	else:
		var n: String = Game.gear[item]
		var info: Dictionary = Game.GEAR[n]
		if info.who != "" and info.who != m.name:
			note = "Solo %s può usarlo." % info.who
			return
		var slot: String = info.slot
		Game.gear.remove_at(item)
		if m[slot] != "":
			Game.gear.append(m[slot])
		m[slot] = n
		note = "%s ora ha: %s." % [m.name, n]
	Game.sfx("heal")
	item = -1
	row = 0 if not _rows().is_empty() else -1


func _desc(n: String) -> String:
	if Game.ITEM_INFO.has(n):
		return Game.ITEM_INFO[n].desc
	var g: Dictionary = Game.GEAR[n]
	var stat := "ATT +%d" % g.val if g.slot == "arma" else "DIF +%d" % g.val
	return stat + (" - solo " + g.who if g.who != "" else " - tutti")


func _draw_bestiary(list: Array) -> void:
	if list.is_empty():
		Game.text(self, Vector2(52, 92), "Nessuna creatura incontrata (si segnano da ora).", Color.GRAY)
		return
	var i := clampi(row, 0, list.size() - 1)
	var first := maxi(i - 9, 0)
	for k in range(first, mini(first + 11, list.size())):
		Game.text(self, Vector2(52, 94 + (k - first) * 28), list[k], Color("ffe36b") if k == row else Color.WHITE, 15)
		if k == row:
			draw_rect(Rect2(34, 84 + (k - first) * 28, 8, 8), Color("ffd34d"))
	var kind: String = list[i]
	var info: Dictionary = Battle.STATS[kind]
	Game.creature(self, Vector2(450, 240), kind, 0.0, 3.0)
	Game.text(self, Vector2(340, 290), kind, Color("ffd34d"), 20)
	Game.text(self, Vector2(340, 320), "PV %d    Attacco %d" % [info.hp, info.atk])
	Game.text(self, Vector2(340, 346), "S-Azione: %s" % info.best, Color("9fe8ff"))
	Game.text(self, Vector2(340, 372), "Schivate: %d" % info.pat.size(), Color.GRAY)
	draw_multiline_string(Game.font, Vector2(340, 400), "«%s»" % info.say, HORIZONTAL_ALIGNMENT_LEFT, 270, 20)


func _draw() -> void:
	draw_rect(Rect2(0, 0, 640, 480), Color(0, 0, 0, 0.75))
	Game.box(self, Rect2(16, 16, 608, 448))
	if shop:
		Game.text(self, Vector2(36, 52), "BOTTEGA DI ORESTE   (scorri giù: armi e armature)", Color("ffd34d"), 22)
	else:
		for i in TABS.size():
			Game.text(self, Vector2(24 + i * 99, 52), TABS[i], Color("ffd34d") if i == tab else Color.GRAY, 17)
	Game.text(self, Vector2(470, 448), "Lumen: %d" % Game.lumen, Color("ffe36b"))
	Game.text(self, Vector2(36, 448), note, Color.WHITE, 16)
	if not shop and tab == 2:
		for i in Game.party.size():
			var m: Dictionary = Game.party[i]
			var y := 100 + i * 100
			Game.hero(self, Vector2(70, y + 40), m.name, 0.0, 1.4)
			Game.text(self, Vector2(120, y), "%s   PV %d/%d" % [m.name, m.hp, m.max], m.color, 20)
			Game.text(self, Vector2(120, y + 28), "ATT %d   DIF %d" % [Game.attack(m), Game.defense(m)])
			Game.text(self, Vector2(120, y + 54), "Arma: %s   Armatura: %s" % [m.arma if m.arma else "-", m.armatura if m.armatura else "-"], Color.GRAY, 15)
		Game.text(self, Vector2(52, 392), "Lumen: %d   Vittorie: %d   Ricordi: %d/5" % [Game.lumen, int(Game.flags.get("vittorie", 0)), Game.diary.size()], Color("ffd34d"), 18)
		if Game.equipped_count() >= Game.party.size() * 2 and Game.party.size() > 0:
			Game.text(self, Vector2(52, 418), "Sinergia Equipaggiamento attiva (+2 DIF a tutti!)", Color("7fae6d"), 16)
		return
	var list := _rows()
	if not shop and tab == 3:
		_draw_missions()
		return
	if not shop and tab == 5:
		_draw_bestiary(list)
		return
	var first := maxi(row - 5, 0)
	for i in range(first, mini(first + 8, list.size())):
		var y := 92 + (i - first) * 28
		var label: String = list[i]
		if shop:
			label = "%-22s %3d" % [list[i], Game.price(list[i])]
		Game.text(self, Vector2(52, y), label, Color("ffe36b") if i == row else Color.WHITE, 17 if tab != 4 else 14)
		if i == row:
			draw_rect(Rect2(34, y - 10, 8, 8), Color("ffd34d"))
	if list.is_empty():
		Game.text(self, Vector2(52, 92), "Vuoto.", Color.GRAY)
	elif row >= 0 and row < list.size() and (shop or tab < 2):
		Game.text(self, Vector2(36, 334), _desc(list[row]), Color("9fe8ff"))
	if shop or tab < 2:
		for i in Game.party.size():
			var m: Dictionary = Game.party[i]
			var x := 36 + i * 196
			Game.text(self, Vector2(x, 372), m.name, Color("ffe36b") if item >= 0 and i == who else m.color)
			Game.text(self, Vector2(x, 396), "PV %d/%d" % [m.hp, m.max], Color.WHITE, 15)
			Game.text(self, Vector2(x, 418), "ATT %d DIF %d" % [Game.attack(m), Game.defense(m)], Color.GRAY, 15)


func _draw_missions() -> void:
	var missions := Game.mission_log()
	var visible_count := 10
	var first := clampi(row - visible_count + 1, 0, maxi(missions.size() - visible_count, 0))
	for i in range(first, mini(first + visible_count, missions.size())):
		var mission: Dictionary = missions[i]
		var y := 94 + (i - first) * 27
		var done: bool = mission.done
		var unlocked: bool = mission.unlocked
		var tracked := str(Game.flags.get("missione_tracciata", "")) == str(mission.id) and not done
		var mark := "[X]" if done else "[*]" if tracked else "[>]" if unlocked else "[-]"
		var color := Color("7dff9a") if done else Color("9fe8ff") if tracked else Color("ffe36b") if unlocked else Color.GRAY
		Game.text(self, Vector2(34, y), mark, color, 15)
		var title: String = str(mission.title)
		Game.text(self, Vector2(69, y), title.substr(0, 23), color, 15)
		if i == row:
			draw_rect(Rect2(27, y - 15, 278, 22), Color("ffd34d"), false, 1.0)

	if row < 0 or row >= missions.size():
		Game.text(self, Vector2(330, 110), "Seleziona una missione", Color.GRAY, 18)
		Game.text(self, Vector2(330, 144), "Mostra obiettivo e avanzamento.", Color.GRAY, 15)
	else:
		var mission: Dictionary = missions[row]
		var done: bool = mission.done
		var unlocked: bool = mission.unlocked
		var tracked := str(Game.flags.get("missione_tracciata", "")) == str(mission.id) and not done
		var state := "COMPLETATA" if done else "SEGUITA" if tracked else "ATTIVA" if unlocked else "BLOCCATA"
		var state_color := Color("7dff9a") if done else Color("9fe8ff") if tracked else Color("ffe36b") if unlocked else Color.GRAY
		Game.text(self, Vector2(330, 96), str(mission.title), Color("ffe36b"), 18)
		Game.text(self, Vector2(330, 126), state, state_color, 18)
		Game.text(self, Vector2(330, 156), "%d / %d obiettivi" % [mission.progress, mission.total], Color("9fe8ff"), 17)
		draw_multiline_string(Game.font, Vector2(330, 197), str(mission.description), HORIZONTAL_ALIGNMENT_LEFT, 265, 22, -1, Color.WHITE)
		if not unlocked and not done:
			Game.text(self, Vector2(330, 269), "Completa prima la missione precedente.", Color.GRAY, 15)
		else:
			_draw_mission_steps(mission)
	Game.text(self, Vector2(34, 375), "%d missioni completate su %d" % [missions.filter(func(m): return m.done).size(), missions.size()], Color("9fe8ff"), 16)
	Game.text(self, Vector2(34, 405), "Su/Giù: scorri   Z: segui/annulla   X: schede", Color.GRAY, 15)


func _draw_mission_steps(mission: Dictionary) -> void:
	var steps: Array = mission.get("steps", [])
	var visible_count := 5
	var first := 0
	for i in steps.size():
		if not steps[i].done:
			first = i
			break
	if first == 0 and mission.done and steps.size() > visible_count:
		first = steps.size() - visible_count
	var end := mini(first + visible_count, steps.size())
	for i in range(first, end):
		var step: Dictionary = steps[i]
		var done: bool = step.done
		var y := 258 + (i - first) * 19
		Game.text(self, Vector2(330, y), "[X]" if done else "[ ]", Color("7dff9a") if done else Color("ffe36b"), 12)
		Game.text(self, Vector2(362, y), str(step.label).substr(0, 25), Color.WHITE if done else Color("ffe6ba"), 13)
	if end < steps.size():
		Game.text(self, Vector2(362, 258 + visible_count * 19), "+%d altri obiettivi" % (steps.size() - end), Color.GRAY, 12)
