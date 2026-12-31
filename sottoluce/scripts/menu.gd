extends Node2D
## Zaino (oggetti, equipaggiamento, stato, diario) e negozio.

signal closed

const TABS := ["OGGETTI", "EQUIPAGGIA", "STATO", "DIARIO"]
const STOCK := ["Biscotto", "Pane caldo", "Minestra", "Zuppa di stelle", "Tè di luna", "Candela fenice", "Bomba di cera", "Piuma quieta",
	"Spillo d'argento", "Martello da fabbro", "Segnalibro affilato", "Mantello cerato", "Gilet imbottito", "Corazza di rame", "Ciondolo riflettente"]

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
		3: return Game.diary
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
				m.hp = mini(m.hp + info.val, m.max)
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


func _draw() -> void:
	draw_rect(Rect2(0, 0, 640, 480), Color(0, 0, 0, 0.75))
	Game.box(self, Rect2(16, 16, 608, 448))
	if shop:
		Game.text(self, Vector2(36, 52), "BOTTEGA DI ORESTE   (scorri giù: armi e armature)", Color("ffd34d"), 22)
	else:
		for i in TABS.size():
			Game.text(self, Vector2(36 + i * 150, 52), TABS[i], Color("ffd34d") if i == tab else Color.GRAY, 20)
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
		return
	var list := _rows()
	var first := maxi(row - 5, 0)
	for i in range(first, mini(first + 8, list.size())):
		var y := 92 + (i - first) * 28
		var label: String = list[i]
		if shop:
			label = "%-22s %3d" % [list[i], Game.price(list[i])]
		Game.text(self, Vector2(52, y), label, Color("ffe36b") if i == row else Color.WHITE, 17 if tab != 3 else 14)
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
