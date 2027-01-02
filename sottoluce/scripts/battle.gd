extends Node2D
## Battaglia a turni: scelta azioni, barra d'attacco e fase di schivata.

signal finished(won: bool, mercy: bool)

enum S { MESSAGE, MENU, SUB, ATTACK, DODGE }

const BUTTONS := ["ATTACCA", "AGISCI", "ABILITÀ", "OGGETTO", "PIETÀ", "DIFENDI"]
const SENTINEL_SHIELD_RADIUS: float = 25.0
const SENTINEL_SHIELD_HALF_ARC: float = 0.62
var ARENA: Rect2 = Rect2(230, 120, 180, 160)
## "best" è la S-Azione che convince subito la creatura.
const STATS := {
	"Goccia": {"hp": 90, "atk": 8, "best": "Pix", "pat": ["pioggia", "pioggia_cura", "salto_pali", "fontana", "rimbalzo", "zigzag"], "say": "Plic... plic..."},
	"Falena": {"hp": 80, "atk": 9, "best": "Bruno", "pat": ["mirati", "serpente", "girandola", "zigzag", "onde", "orbita"], "say": "Cerco la lampada..."},
	"Tomo": {"hp": 110, "atk": 11, "best": "Pix", "pat": ["muri", "bicolore", "salto_alto", "boomerang", "azzurri", "diagonale"], "say": "Nessuno mi legge più."},
	"Ragno": {"hp": 95, "atk": 11, "best": "Bruno", "pat": ["croce", "griglia", "doppia_spirale", "pendolo", "laser", "orbita"], "say": "Tic. Tac. Trappola."},
	"Candelotto": {"hp": 120, "atk": 12, "best": "Tutti", "pat": ["bombe", "meteore", "zone", "geyser", "pioggia", "fontana"], "say": "Sto per scoppiare!"},
	"Pipistrello": {"hp": 85, "atk": 12, "best": "Pix", "pat": ["morsa", "doppia_spirale", "serpente", "onde", "ventaglio", "inseguitori"], "say": "Zitti, si dorme."},
	"Archivista": {"hp": 280, "atk": 15, "best": "Tutti", "pat": ["boomerang", "bicolore", "girandola", "salto_alto", "azzurri", "spirale", "diagonale", "muri", "libro"], "say": "SILENZIO in biblioteca."},
	"Talpone": {"hp": 340, "atk": 16, "best": "Bruno", "pat": ["geyser", "salto_pali", "zone", "meteore", "bombe", "pendolo", "colonne", "rimbalzo", "talpe"], "say": "La mia luce! Mia!"},
	"Custode": {"hp": 560, "atk": 19, "best": "Tutti", "pat": ["spirale", "griglia", "bicolore", "girandola", "salto_alto", "zone", "doppia_spirale", "meteore", "morsa", "laser", "orbita", "anello", "geyser", "azzurri", "ventaglio", "inseguitori", "colonne"], "say": "Lasciatemi al buio."},
	"Sentinella del Cuore": {"hp": 430, "atk": 15, "best": "Tutti", "pat": ["cuore_anello", "cuore_mirato", "cuore_colonne"], "say": "Il cuore non deve spegnersi."},
	"Madama Filanda": {"hp": 190, "atk": 9, "best": "Pix", "pat": ["filo"], "say": "Un punto, due punti... eccovi cuciti."},
	"Corvo Postino": {"hp": 180, "atk": 9, "best": "Bruno", "pat": ["volo"], "say": "Posta aerea! Sapete volare?"},
	"Fornace": {"hp": 200, "atk": 10, "best": "Nina", "pat": ["cannone"], "say": "Ho troppa legna in corpo!"},
	"Carillon": {"hp": 190, "atk": 8, "best": "Tutti", "pat": ["ritmo"], "say": "Andate a tempo, vi prego."},
	"Riflesso": {"hp": 190, "atk": 9, "best": "Nina", "pat": ["specchio"], "say": "Fate come me. Al contrario."},
	"Lucciola": {"hp": 105, "atk": 11, "best": "Nina", "pat": ["onde", "pioggia_cura", "serpente", "mirati", "orbita", "zigzag"], "say": "La mia lampada è spenta..."},
	"Lanterna Errante": {"hp": 135, "atk": 12, "best": "Pix", "pat": ["onde", "orbita", "mirati", "zigzag"], "say": "La fiamma trema nel vento..."},
	"Eco di Vetro": {"hp": 125, "atk": 13, "best": "Bruno", "pat": ["rimbalzo", "diagonale", "griglia", "laser"], "say": "Risuono nel silenzio..."},
	"Spettro di Cera": {"hp": 140, "atk": 14, "best": "Nina", "pat": ["bombe", "meteore", "pioggia", "orbita"], "say": "Mi sciolgo piano... ma brilho ancora."},
	"Granchio di Sale": {"hp": 190, "atk": 14, "best": "Bruno", "pat": ["chele", "risacca", "ventaglio", "rimbalzo"], "say": "Questa grotta non si apre a chiunque."},
	"Medusa di Vetro": {"hp": 230, "atk": 15, "best": "Pix", "pat": ["prisma", "onde", "mirati", "azzurri", "orbita"], "say": "La luce del faro deve restare accesa."},
	"Riccio di Corallo": {"hp": 165, "atk": 14, "best": "Nina", "pat": ["coralli", "risacca", "pioggia", "rimbalzo"], "say": "Non toccate il giardino sommerso!"},
	"Nautilo Abissale": {"hp": 205, "atk": 15, "best": "Bruno", "pat": ["risacca", "prisma", "anello", "ventaglio"], "say": "Il faro appartiene al mare."},
	"Ombra di Marea": {"hp": 185, "atk": 14, "best": "Nina", "pat": ["eclissi", "segue", "orbita"], "say": "La luce non arriverà fin qui.", "debole_luce": true},
	"Sirena di Corallo": {"hp": 310, "atk": 17, "best": "Nina", "pat": ["canto", "risacca", "prisma", "eclissi"], "say": "Ogni onda ricorda il mio canto."},
}
const SKILLS := {
	"Nina": [["Bagliore", 30, "luce su tutti"], ["Scudo di luce", 40, "danni dimezzati"], ["Sintonia", 0, "serve barra SIN piena"]],
	"Bruno": [["Spaccata", 35, "colpo enorme"], ["Urlo", 20, "attira i colpi"]],
	"Pix": [["Cura", 32, "un alleato"], ["Coro di cura", 55, "tutti"], ["Ninna nanna", 45, "+30% pietà a tutti"]],
}

var state := S.MESSAGE
var enemies: Array = []
var queue: Array = []
var actions: Array = []
var who := 0
var button := 0
var sub: Array = []
var sub_i := 0
var sub_kind := ""
var target := 0
var message := ""
var next := Callable()
var tp := 0.0
var bar := 0.0
var attacker := {}
var soul := Vector2.ZERO
var sentinel_shield_angle: float = -PI / 2.0
var bullets: Array = []
var claws: Array = []
var burrowers: Array = []
var timer := 0.0
var spawn := 0.0
var invuln := 0.0
var pattern := 0
var turn := 0
var boss_phase: int = 0
var mercy_used := false
var t := 0.0
var lasers: Array = []
var skill := ""
var cost := 0
var shield := false
var speech := ""
var spiral := 0.0
var hit_power := 10
var moving := false
var foe_kind := "Goccia"
var popups: Array = []
var parts: Array = []
var ghosts: Array = []
var anim := {} # nome -> [tipo, tempo rimasto]
var flash := {} # tipo di nemico -> tempo
var slash := 0.0
var slash_at := Vector2.ZERO
var shake := 0.0
var open := 0.0
var sync := 0.0 # barra Sintonia
var special: RefCounted # modo di schivata speciale
const Modi := preload("res://scripts/modi.gd")
var dash_time := 0.0
var dash_wait := 0.0
var dash_dir := Vector2.RIGHT
var fall := 0.0 # velocità verticale negli attacchi a gravità
var zones: Array = []
var count := 0


func setup(kinds: Array) -> void:
	# In Nuova Partita+ i nemici hanno più PV a ogni ciclo.
	var boost := 1.0 + 0.25 * float(Game.ngplus)
	for k in kinds:
		var hp := int(round(STATS[k].hp * boost))
		enemies.append({"kind": k, "hp": hp, "max": hp, "mercy": 0})
	if kinds.has("Sentinella del Cuore"):
		ARENA = Rect2(254, 145, 132, 132)


func _ready() -> void:
	tp = 15.0 * Game.talent("cuore")
	_show("Il buio si fa avanti!", _new_turn)


func _show(msg: String, then: Callable) -> void:
	message = msg
	next = then
	state = S.MESSAGE


func _alive() -> Array:
	return enemies.filter(func(e): return e.hp > 0 and not e.get("gone", false))


func _new_turn() -> void:
	actions.clear()
	shield = false
	for m in Game.party:
		m["guard"] = false
		m["taunt"] = false
	if turn > 0 and Game.flags.has("famiglio"):
		_pet()
	who = -1
	_next_member()


## Lumino aiuta all'inizio di ogni turno; non dà mai il colpo di grazia.
func _pet() -> void:
	var level := 1 + int(Game.flags.get("famiglio_cibo", 0))
	match int(Game.flags.famiglio):
		0:
			var e: Dictionary = _alive().pick_random()
			var dmg := mini(8 * level, e.hp - 1)
			if dmg > 0:
				_hit(e, dmg)
		1:
			_heal_weakest(6 * level)
		_:
			tp = minf(tp + 5.0 * level, 100.0)
			_pop(Vector2(40, 270), "+%d TP" % (5 * level), Color("8cecff"))


func _next_member() -> void:
	who += 1
	while who < Game.party.size() and (Game.party[who].hp <= 0 or _busy(Game.party[who].name)):
		who += 1
	button = 0
	if who >= Game.party.size():
		queue = actions.duplicate()
		_resolve()
	else:
		state = S.MENU


func _busy(n: String) -> bool:
	return actions.any(func(a): return a.get("partners", []).has(n))


## Compagni liberi e in piedi che possono unirsi a una S-Azione.
func _helpers() -> Array:
	var out: Array = []
	for m in Game.party.slice(1):
		if m.hp > 0:
			out.append(m.name)
	return out


func _names(list: Array) -> Array:
	return list.map(func(m): return "%s  %d/%d" % [m.name, m.hp, m.max])


func _process(delta: float) -> void:
	t += delta
	shake = maxf(shake - delta, 0.0)
	slash = maxf(slash - delta, 0.0)
	for k in anim:
		anim[k][1] = maxf(anim[k][1] - delta, 0.0)
	for k in flash:
		flash[k] = maxf(flash[k] - delta, 0.0)
	for q in parts:
		q.age += delta
		q.p += q.v * delta
	parts = parts.filter(func(q): return q.age < 0.8)
	for gh in ghosts:
		gh.age += delta
	ghosts = ghosts.filter(func(gh): return gh.age < 0.8)
	open = minf(open + delta * 4.0, 1.0) if state == S.DODGE else 0.0
	for pop in popups:
		pop.age += delta
	popups = popups.filter(func(x): return x.age < 0.9)
	queue_redraw()
	var ok := Input.is_action_just_pressed("conferma")
	match state:
		S.MESSAGE:
			if ok:
				next.call()
		S.MENU:
			var d := int(Input.is_action_just_pressed("destra")) - int(Input.is_action_just_pressed("sinistra"))
			if d != 0:
				button = posmod(button + d, BUTTONS.size())
				Game.sfx("move")
			if ok:
				_pick_button()
			elif Input.is_action_just_pressed("annulla") and not actions.is_empty():
				var last: Dictionary = actions.pop_back()
				if last.type == "oggetto":
					Game.items.append(last.item)
				tp = last.tp
				who = Game.party.find(last.member)
				button = 0
		S.SUB:
			var d := int(Input.is_action_just_pressed("giu")) - int(Input.is_action_just_pressed("su"))
			if d != 0:
				sub_i = posmod(sub_i + d, sub.size())
				Game.sfx("move")
			if Input.is_action_just_pressed("annulla"):
				state = S.MENU
			elif ok:
				_pick_sub()
		S.ATTACK:
			bar -= delta * 260.0
			if ok or bar < -40.0:
				_strike()
		S.DODGE:
			_dodge(delta)


func _pick_button() -> void:
	Game.sfx("ok")
	var n: String = Game.party[who].name
	match button:
		0: _open("bersaglio_attacco", _alive().map(func(e): return e.kind))
		1:
			var list: Array = Game.party[who].acts.duplicate()
			if who == 0:
				var h := _helpers()
				for x in h:
					list.append("S-Azione: " + x)
				if h.size() == 2:
					list.append("S-Azione: Tutti")
			_open("agisci", list)
		2: _open("abilita", SKILLS[n].map(func(k): return "%s (%d TP) %s" % [k[0], k[1], k[2]]))
		3:
			if not Game.items.is_empty():
				_open("oggetto", Game.items.map(func(i): return "%s - %s" % [i, Game.ITEM_INFO[i].desc]))
		4: _open("bersaglio_risparmia", _alive().map(func(e): return "%s  %d%%" % [e.kind, e.mercy]))
		5:
			var before := tp
			tp = minf(tp + 16.0, 100.0)
			Game.party[who]["guard"] = true
			_add({"type": "difendi"}, before)


func _open(kind: String, list: Array) -> void:
	sub_kind = kind
	sub = list
	sub_i = 0
	state = S.SUB


func _add(a: Dictionary, tp_before := -1.0) -> void:
	a["member"] = Game.party[who]
	a["tp"] = tp if tp_before < 0.0 else tp_before
	actions.append(a)
	_next_member()


func _pick_sub() -> void:
	Game.sfx("ok")
	match sub_kind:
		"bersaglio_attacco": _add({"type": "attacca", "enemy": _alive()[sub_i]})
		"bersaglio_risparmia": _add({"type": "risparmia", "enemy": _alive()[sub_i]})
		"agisci":
			skill = sub[sub_i]
			_open("bersaglio_agisci", _alive().map(func(e): return e.kind))
		"bersaglio_agisci":
			var partners: Array = []
			if skill.begins_with("S-Azione: "):
				var x := skill.trim_prefix("S-Azione: ")
				partners = _helpers() if x == "Tutti" else [x]
			_add({"type": "agisci", "enemy": _alive()[sub_i], "act": skill, "partners": partners})
		"abilita":
			var k: Array = SKILLS[Game.party[who].name][sub_i]
			if tp < k[1] or (k[0] == "Sintonia" and sync < 100.0):
				Game.sfx("hurt")
				return
			skill = k[0]
			cost = k[1]
			if skill == "Cura":
				_open("cura", _names(Game.party))
			elif skill == "Spaccata":
				_open("bersaglio_abilita", _alive().map(func(e): return e.kind))
			else:
				_use_skill({})
		"bersaglio_abilita": _use_skill({"enemy": _alive()[sub_i]})
		"cura": _use_skill({"target": Game.party[sub_i]})
		"oggetto":
			var item: String = Game.items.pop_at(sub_i)
			if Game.ITEM_INFO[item].tipo in ["cura", "rianima"]:
				_open("usa_su", _names(Game.party))
				attacker = {"item": item}
			else:
				_add({"type": "oggetto", "item": item, "target": Game.party[who]})
		"usa_su":
			_add({"type": "oggetto", "item": attacker.item, "target": Game.party[sub_i]})


func _use_skill(extra: Dictionary) -> void:
	var before := tp
	tp -= cost
	extra.merge({"type": "abilita", "skill": skill})
	_add(extra, before)


func _pop(at: Vector2, s: String, col: Color) -> void:
	# Numeri vicini nello stesso istante vengono impilati.
	var stack := popups.filter(func(x): return x.age < 0.2 and absf(x.p.x - at.x) < 10.0 and absf(x.p.y - at.y) < 60.0).size()
	popups.append({"p": at - Vector2(0, stack * 24), "s": s, "col": col, "age": 0.0})


func _enemy_at(i: int) -> Vector2:
	if enemies.size() == 1 and enemies[0].kind == "Sentinella del Cuore":
		return Vector2(320, 82)
	var living: Array = _alive()
	if i >= 0 and i < living.size() and living[i].kind == "Sentinella del Cuore":
		return Vector2(320, 82)
	return Vector2(520, 165 + i * 115)


func _hit(e: Dictionary, dmg: int) -> void:
	var i := _alive().find(e)
	if i >= 0:
		_pop(_enemy_at(i) + Vector2(-50, -40), str(dmg), Color.WHITE)
	e.hp = maxi(e.hp - dmg, 0)
	flash[e.kind] = 0.3
	if e.hp == 0 and i >= 0:
		ghosts.append({"kind": e.kind, "p": _enemy_at(i), "age": 0.0, "spared": false})
		_burst(_enemy_at(i), Color("6f7bff"))


func _act(a: Dictionary) -> void:
	var m: Dictionary = a.member
	var e: Dictionary = a.enemy
	var boss: bool = STATS[e.kind].hp > 200
	if a.act == "Analizza":
		_show("%s: attacco %d. La convince la S-Azione: %s." % [e.kind, STATS[e.kind].atk, STATS[e.kind].best], _resolve)
		return
	var gain := 25
	var msg := "%s usa %s: %s ascolta." % [m.name, a.act, e.kind]
	if a.act.begins_with("S-Azione"):
		var right: bool = a.act == "S-Azione: " + STATS[e.kind].best
		gain = 100 if right else 35
		var scene: String = {"S-Azione: Bruno": "Bruno racconta una barzelletta pessima.", "S-Azione: Pix": "Pix legge una fiaba ad alta voce.", "S-Azione: Tutti": "Cantate insieme la canzone dei lumi."}[a.act]
		msg = scene + (" %s è commosso!" % e.kind if right else " %s esita." % e.kind)
	if boss:
		gain = int(gain * 0.4)
	e.mercy = mini(e.mercy + gain, 100)
	_show(msg + " (+%d%%)" % gain, _resolve)


func _skill(a: Dictionary) -> void:
	var m: Dictionary = a.member
	var light_effective := false
	Game.sfx("heal")
	match a.skill:
		"Sintonia":
			# La barra si controlla di nuovo quando l'azione parte.
			sync = 0.0
			shake = 0.4
			for e in _alive():
				_burst(_enemy_at(_alive().find(e)), Color("ffe36b"))
				_hit(e, 80 + Game.party.reduce(func(sum, x): return sum + Game.attack(x), 0))
			for x in Game.party:
				if x.hp > 0:
					x.hp = mini(x.hp + 30, x.max)
					_sparkle(_hero_at(Game.party.find(x)), Color("7dff9a"))
		"Bagliore":
			for e in _alive():
				var damage: int = 33 + Game.attack(m)
				if STATS[e.kind].get("debole_luce", false):
					damage *= 2
					light_effective = true
					_burst(_enemy_at(_alive().find(e)), Color("fff3a1"))
				_hit(e, damage)
		"Spaccata":
			_hit(a.enemy, Game.attack(m) * 6)
		"Scudo di luce":
			shield = true
		"Urlo":
			m["taunt"] = true
		"Cura":
			a.target.hp = mini(maxi(a.target.hp, 0) + 60, a.target.max)
		"Coro di cura":
			for x in Game.party:
				x.hp = mini(maxi(x.hp, 0) + 40, x.max)
		"Ninna nanna":
			for e in _alive():
				e.mercy = mini(e.mercy + (15 if STATS[e.kind].hp > 200 else 30), 100)
	anim[m.name] = ["magia", 0.6]
	_sparkle(_hero_at(Game.party.find(m)), m.color)
	var message := "%s usa %s!" % [m.name, a.skill]
	if light_effective:
		message += " La luce ferisce l'Ombra!"
	_show(message, _resolve)


func _input(event: InputEvent) -> void:
	# Annullando la scelta del bersaglio l'oggetto torna nello zaino.
	if state == S.SUB and sub_kind == "usa_su" and event.is_action_pressed("annulla"):
		Game.items.append(attacker.item)


func _resolve() -> void:
	if _alive().is_empty():
		Game.sfx("win")
		var gain := 0
		for e in enemies:
			gain += int(STATS[e.kind].hp / 5.0)
		_show("Avete vinto! Ottenete %d lumen." % gain, func():
			Game.lumen += int(gain * (1.0 + 0.2 * Game.talent("fortuna")))
			finished.emit(true, mercy_used))
		return
	if queue.is_empty():
		_start_dodge()
		return
	var a: Dictionary = queue.pop_front()
	var m: Dictionary = a.member
	if a.has("enemy") and not _alive().has(a.enemy):
		a["enemy"] = _alive()[0]
	match a.type:
		"attacca":
			attacker = a
			bar = 260.0
			state = S.ATTACK
		"agisci": _act(a)
		"abilita": _skill(a)
		"risparmia":
			if a.enemy.mercy >= 100:
				var spot := _enemy_at(_alive().find(a.enemy))
				ghosts.append({"kind": a.enemy.kind, "p": spot, "age": 0.0, "spared": true})
				_sparkle(spot, Color("ffe36b"))
				a.enemy["gone"] = true
				mercy_used = true
				Game.sfx("heal")
				_show("%s risparmia %s!" % [m.name, a.enemy.kind], _resolve)
			else:
				_show("%s non è ancora pronto. Serve AGISCI (%d%%)." % [a.enemy.kind, a.enemy.mercy], _resolve)
		"oggetto":
			_use_item(a)
		_:
			_resolve()


func _use_item(a: Dictionary) -> void:
	var info: Dictionary = Game.ITEM_INFO[a.item]
	var x: Dictionary = a.target
	Game.sfx("heal")
	anim[a.member.name] = ["magia", 0.5]
	var msg := "%s usa %s." % [a.member.name, a.item]
	match info.tipo:
		"tp":
			tp = minf(tp + info.val, 100.0)
		"gruppo":
			for y in Game.party:
				if y.hp > 0:
					y.hp = mini(y.hp + info.val, y.max)
					_sparkle(_hero_at(Game.party.find(y)), Color("7dff9a"))
		"bomba":
			shake = 0.3
			for e in _alive():
				_burst(_enemy_at(_alive().find(e)), Color("ff8a2a"))
				_hit(e, info.val)
		"pieta":
			for e in _alive():
				e.mercy = mini(e.mercy + (15 if STATS[e.kind].hp > 200 else info.val), 100)
				_sparkle(_enemy_at(_alive().find(e)), Color("ffe36b"))
		"cura":
			if x.hp > 0:
				x.hp = mini(x.hp + info.val, x.max)
				_sparkle(_hero_at(Game.party.find(x)), Color("7dff9a"))
			else:
				msg += " Ma %s è a terra." % x.name
		"rianima":
			if x.hp <= 0:
				x.hp = int(x.max / 2.0)
				_sparkle(_hero_at(Game.party.find(x)), Color("ffb347"))
	_show(msg, _resolve)


func _hero_at(i: int) -> Vector2:
	return Vector2(86, 110 + i * 72)


func _sparkle(at: Vector2, col: Color) -> void:
	for i in 14:
		parts.append({"p": at + Vector2(randf_range(-28, 28), randf_range(-40, 0)), "v": Vector2(0, randf_range(-60, -20)), "col": col, "age": 0.0})


func _burst(at: Vector2, col: Color) -> void:
	for i in 24:
		parts.append({"p": at + Vector2(0, -24), "v": Vector2.from_angle(randf() * TAU) * randf_range(40, 170), "col": col, "age": 0.0})


func _strike() -> void:
	# Il centro perfetto è a bar == 0.
	var precision := clampf(1.0 - absf(bar) / 120.0, 0.15, 1.0)
	var dmg := int(Game.attack(attacker.member) * 3.0 * precision)
	if precision >= 0.92:
		dmg = int(dmg * 1.5)
		sync = minf(sync + 25.0, 100.0)
		_pop(_enemy_at(_alive().find(attacker.enemy)) + Vector2(-70, -70), "PERFETTO!", Color("ffe36b"))
	anim[attacker.member.name] = ["attacco", 0.45]
	slash = 0.3
	slash_at = _enemy_at(_alive().find(attacker.enemy)) + Vector2(0, -28)
	_hit(attacker.enemy, dmg)
	tp = minf(tp + precision * 10.0, 100.0)
	Game.sfx("hit")
	var msg := "%s infligge %d danni a %s." % [attacker.member.name, dmg, attacker.enemy.kind]
	if attacker.enemy.hp == 0:
		msg += " È sconfitto!"
	_show(msg, _resolve)


func _start_dodge() -> void:
	turn += 1
	var foe: Dictionary = _alive().pick_random()
	var info: Dictionary = STATS[foe.kind]
	foe_kind = foe.kind
	pattern = turn
	var next_pattern: String = str(info.pat[turn % info.pat.size()])
	if foe.kind == "Sentinella del Cuore":
		var ratio: float = float(foe.hp) / float(foe.max)
		boss_phase = 1 if ratio > 0.66 else (2 if ratio > 0.33 else 3)
		if boss_phase == 1:
			next_pattern = "cuore_anello" if turn % 2 == 1 else "cuore_mirato"
		elif boss_phase == 2:
			next_pattern = "cuore_colonne" if turn % 2 == 0 else "cuore_lame"
		else:
			next_pattern = "cuore_spirale" if turn % 2 == 1 else "cuore_inseguitori"
		_begin(next_pattern)
		hit_power = info.atk + boss_phase * 2 + 4 * Game.ngplus
		speech = "Sentinella · FASE %d: punta lo scudo verso i dardi!" % boss_phase
	else:
		_begin(next_pattern)
		hit_power = info.atk + 4 * Game.ngplus
		speech = "%s: «%s»" % [foe.kind, info.say]


func _begin(p: String) -> void:
	skill = p
	soul = ARENA.get_center()
	special = null
	sentinel_shield_angle = -PI / 2.0
	spiral = 0.0
	bullets.clear()
	claws.clear()
	burrowers.clear()
	lasers.clear()
	zones.clear()
	count = 0
	fall = 0.0
	dash_time = 0.0
	dash_wait = 0.0
	if p.begins_with("salto"):
		soul = Vector2(ARENA.position.x + 45, ARENA.end.y - 8)
	timer = 7.0
	if Modi.HELP.has(p):
		special = Modi.new(self, p)
		timer = 9.0
	spawn = 0.6
	invuln = 0.0
	state = S.DODGE


func _dodge(delta: float) -> void:
	timer -= delta
	spawn -= delta
	invuln -= delta
	if special != null:
		special.update(delta)
		if Game.party.all(func(m): return m.hp <= 0):
			finished.emit(false, false)
			set_process(false)
		elif timer <= 0.0:
			special = null
			_new_turn()
		return
	var sentinel_mode: bool = foe_kind == "Sentinella del Cuore"
	if sentinel_mode:
		# Il cuore resta immobile: si ruota soltanto lo scudo con sinistra/destra.
		soul = ARENA.get_center()
		var rotation_input: float = Input.get_axis("sinistra", "destra")
		sentinel_shield_angle = wrapf(sentinel_shield_angle + rotation_input * delta * 4.2, -PI, PI)
		moving = false
	else:
		var move_dir: Vector2 = Input.get_vector("sinistra", "destra", "su", "giu")
		var speed := 70.0 if Input.is_action_pressed("annulla") else 140.0
		var heavy: bool = skill.begins_with("salto")
		var step := move_dir
		if heavy:
			# Gravità: si cammina ai lati e si salta con SU (tenuto = più in alto).
			step = Vector2(move_dir.x, 0)
			var ground: float = ARENA.end.y - 8.0
			if soul.y >= ground - 0.5 and Input.is_action_pressed("su"):
				fall = -250.0
			if fall < -90.0 and not Input.is_action_pressed("su"):
				fall = -90.0
			fall += 600.0 * delta
			soul.y = minf(soul.y + fall * delta, ground)
			if soul.y >= ground:
				fall = 0.0
		moving = step != Vector2.ZERO or (heavy and fall != 0.0)
		dash_wait -= delta
		dash_time -= delta
		if step != Vector2.ZERO:
			dash_dir = step.normalized()
		if Input.is_action_just_pressed("conferma") and dash_wait <= 0.0:
			dash_time = 0.14
			dash_wait = 1.5 - 0.3 * Game.talent("passo")
			invuln = maxf(invuln, 0.22)
			Game.sfx("move")
		var motion: Vector2 = dash_dir * 430.0 if dash_time > 0.0 else step * speed
		soul = (soul + motion * delta).clamp(ARENA.position + Vector2(8, 8), ARENA.end - Vector2(8, 8))
	if spawn <= 0.0 and timer > 1.2:
		_spawn()
	for claw in claws:
		claw.age += delta
		if claw.age >= 0.82 and not claw.closed:
			if soul.distance_to(claw.target) < 24.0 and invuln <= 0.0:
				_hurt()
			claw.closed = true
	claws = claws.filter(func(claw): return claw.age < 1.25)
	for mole in burrowers:
		mole.age += delta
		mole.p.y = ARENA.end.y + 8.0 - clampf(mole.age / 0.28, 0.0, 1.0) * 22.0
		if mole.age >= 0.42 and not mole.shot:
			mole.shot = true
			var launch_dir: Vector2 = mole.p.direction_to(mole.target)
			for spread in [-0.24, 0.0, 0.24]:
				_bullet(mole.p, launch_dir.rotated(spread) * 115.0, "terra")
	burrowers = burrowers.filter(func(mole): return mole.age < 1.0)
	var born: Array = []
	for b in bullets:
		match b.kind:
			"braccio":
				b.age += delta
				b.p = b.pivot + Vector2.from_angle(b.base + b.age * b.spin) * b.r
			"meteora":
				if b.p.y >= ARENA.end.y - 8.0:
					b.dead = true
					for side in [-1.0, -0.4, 0.4, 1.0]:
						born.append(_make(b.p, Vector2(side * 80.0, -70.0 - 40.0 * (1.0 - absf(side)))))
			"onda":
				b.age += delta
				b.p.y += cos(b.age * 5.0) * 90.0 * delta
			"rimbalzo":
				if b.p.x < ARENA.position.x or b.p.x > ARENA.end.x:
					b.v.x = -b.v.x
				b.age += delta
				if (b.p.y < ARENA.position.y or b.p.y > ARENA.end.y) and b.age < 4.0:
					b.v.y = -b.v.y
			"marea":
				b.age += delta
				b.p.y = b.base_y + sin(b.age * 4.0 + b.phase) * b.amplitude
			"canto":
				b.age += delta
				b.p.y = b.base_y + sin(b.age * 5.0 + b.phase) * b.amplitude
			"rifrazione":
				b.age += delta
				if b.age >= 0.8:
					b.dead = true
					var split_direction: Vector2 = b.v.normalized()
					for angle in [-0.48, 0.48]:
						born.append(_make(b.p, split_direction.rotated(angle) * 92.0, "prisma"))
			"pendolo":
				b.age += delta
				b.p = b.pivot + Vector2.from_angle(b.base + sin(b.age * 2.2) * 0.7) * b.r
			"orbita":
				b.age += delta
				b.base += delta * 1.5
				b.r -= delta * 38.0
				b.p = b.pivot + Vector2.from_angle(b.base) * b.r
				b.dead = b.r < 10.0
			"geyser":
				b.age += delta
				if b.age > 0.7:
					b.v = Vector2(0, -240)
			"fontana":
				b.v.y += 150.0 * delta
			"boomerang":
				b.v.x -= b.pull * delta
			"zigzag":
				b.age += delta
				b.v.x = 110.0 if fmod(b.age, 0.8) < 0.4 else -110.0
			"segue":
				b.age += delta
				if b.age < 2.5:
					b.v = b.v.lerp(b.p.direction_to(soul) * 75.0, delta * 2.0)
			"bomba":
				b.age += delta
				if b.age > 1.1:
					b.dead = true
					for i in 8:
						var piece := _make(b.p, Vector2.from_angle(TAU * i / 8.0) * 85.0)
						piece.who = b.who
						born.append(piece)
		b.p += b.v * delta
		var dist: float = soul.distance_to(b.p)
		if b.kind == "geyser" and b.age < 0.7:
			continue
		if sentinel_mode and dist <= SENTINEL_SHIELD_RADIUS:
			var source_direction: Vector2 = (b.p - soul).normalized()
			var shield_error: float = absf(wrapf(source_direction.angle() - sentinel_shield_angle, -PI, PI))
			if shield_error <= SENTINEL_SHIELD_HALF_ARC:
				# Il proiettile viene respinto dallo scudo e non raggiunge il cuore.
				b["dead"] = true
				_sparkle(b.p, Color("75eaff"))
				tp = minf(tp + 1.5, 100.0)
				Game.sfx("graze")
				continue
		if b.kind == "verde" and dist < 14.0:
			b["dead"] = true
			_heal_weakest(8)
			continue
		var can_hit: bool = sentinel_mode or (b.kind != "verde" and (b.kind != "azzurro" or moving) and (b.kind != "arancio" or not moving))
		if dist < 9.0 and invuln <= 0.0 and can_hit:
			_hurt()
		elif dist < 22.0 and not b.grazed and b.kind != "verde":
			b.grazed = true
			sync = minf(sync + 2.0, 100.0)
			tp = minf(tp + 3.0, 100.0)
			Game.sfx("graze")
	bullets.append_array(born)
	bullets = bullets.filter(func(b): return not b.get("dead", false) and ARENA.grow(120).has_point(b.p))
	for l in lasers:
		l.age += delta
		var d: float = absf((soul.y if l.flat else soul.x) - l.at)
		if l.age > 0.8 and l.age < 1.15 and d < 11.0 and invuln <= 0.0:
			_hurt()
	lasers = lasers.filter(func(l): return l.age < 1.15)
	for z in zones:
		z.age += delta
		if z.get("kind", "") == "libro":
			z.r = lerpf(74.0, 12.0, clampf(z.age / 0.9, 0.0, 1.0))
		if z.age > 0.85 and z.age < 1.1 and soul.distance_to(z.p) < z.r and invuln <= 0.0:
			_hurt()
	zones = zones.filter(func(z): return z.age < 1.1)
	if Game.party.all(func(m): return m.hp <= 0):
		finished.emit(false, false)
		set_process(false)
	elif timer <= 0.0:
		bullets.clear()
		lasers.clear()
		zones.clear()
		_new_turn()


func _heal_weakest(amount: int) -> void:
	var alive: Array = Game.party.filter(func(m): return m.hp > 0 and m.hp < m.max)
	Game.sfx("heal")
	if alive.is_empty():
		tp = minf(tp + 4.0, 100.0)
		return
	alive.sort_custom(func(a, b): return float(a.hp) / a.max < float(b.hp) / b.max)
	var m: Dictionary = alive[0]
	m.hp = mini(m.hp + amount, m.max)
	_pop(Vector2(110, 80 + Game.party.find(m) * 72), "+%d" % amount, Color("7dff9a"))


func _make(p: Vector2, v: Vector2, kind := "normale") -> Dictionary:
	return {"p": p, "v": v, "grazed": false, "kind": kind, "age": 0.0, "who": foe_kind}


func _bullet(p: Vector2, v: Vector2, kind := "normale") -> void:
	bullets.append(_make(p, v, kind))


func _rx() -> float:
	return randf_range(ARENA.position.x + 8, ARENA.end.x - 8)


func _ry() -> float:
	return randf_range(ARENA.position.y + 8, ARENA.end.y - 8)


func _spawn() -> void:
	var c := ARENA.get_center()
	var left := ARENA.position.x - 24
	var right := ARENA.end.x + 24
	match skill:
		"pioggia_cura":
			spawn = 0.18
			count += 1
			var good := count % 7 == 0
			_bullet(Vector2(_rx(), ARENA.position.y - 20), Vector2(0, 75.0 if good else randf_range(95, 135)), "verde" if good else "normale")
		"bicolore":
			spawn = 1.15
			count += 1
			var color := "azzurro" if count % 2 == 0 else "arancio"
			for i in 10:
				_bullet(Vector2(right, ARENA.position.y + 8 + i * 16), Vector2(-95, 0), color)
		"griglia":
			spawn = 1.25
			count += 1
			var flat := count % 2 == 0
			var base: float = soul.y if flat else soul.x
			for k in [-36.0, 0.0, 36.0]:
				if k != 0.0 or count % 3 != 0:
					lasers.append({"flat": flat, "at": base + k, "age": 0.0})
		"doppia_spirale":
			spawn = 0.17
			spiral += 0.36
			for k in 2:
				var dir := Vector2.from_angle(spiral + PI * k)
				_bullet(c + dir * 14.0, dir * 72.0)
		"girandola":
			spawn = 99.0
			var spin := 0.9 if randf() < 0.5 else -0.9
			for arm in 4:
				for i in range(2, 8):
					var b := _make(c, Vector2.ZERO, "braccio")
					b.merge({"pivot": c, "base": TAU * arm / 4.0 + PI / 4.0, "r": i * 13.0, "spin": spin})
					b.p = c + Vector2.from_angle(b.base) * b.r
					bullets.append(b)
			soul = c + Vector2(0, -55)
		"meteore":
			spawn = 0.75
			var x := _rx()
			_bullet(Vector2(x + 50, ARENA.position.y - 30), Vector2(-45, 140), "meteora")
		"serpente":
			# Dieci colpi sulla stessa rotta formano un serpente, poi una pausa.
			count += 1
			spawn = 0.1 if count % 10 != 0 else 0.7
			var y: float = [ARENA.position.y + 40, c.y, ARENA.end.y - 40][(count - 1) / 10 % 3]
			_bullet(Vector2(left, y), Vector2(105, 0), "onda")
		"zone":
			spawn = 0.55
			zones.append({"p": soul, "r": 24.0, "age": 0.0})
			zones.append({"p": Vector2(_rx(), _ry()), "r": 30.0, "age": 0.0})
		"salto_pali":
			spawn = 1.05
			count += 1
			for i in (2 if count % 3 == 0 else 1):
				_bullet(Vector2(right + i * 2, ARENA.end.y - 7 - i * 11), Vector2(-105, 0))
		"salto_alto":
			spawn = 1.0
			count += 1
			if count % 3 == 0:
				# Sbarra alta: restare a terra.
				for i in 7:
					_bullet(Vector2(right, ARENA.position.y + 8 + i * 17), Vector2(-100, 0))
			else:
				for i in 2:
					_bullet(Vector2(right, ARENA.end.y - 7 - i * 11), Vector2(-100, 0))
		"pioggia":
			spawn = 0.2
			_bullet(Vector2(_rx(), ARENA.position.y - 20), Vector2(0, randf_range(90, 140)))
		"mirati":
			spawn = 0.45
			var p := Vector2(left if randf() < 0.5 else right, _ry())
			_bullet(p, p.direction_to(soul) * 120.0)
		"anello":
			spawn = 1.4
			var gap := randi() % 14
			for i in 14:
				if i != gap and i != (gap + 1) % 14:
					var o := Vector2.from_angle(TAU * i / 14.0) * 115.0
					_bullet(c + o, -o.normalized() * 70.0)
		"muri", "azzurri":
			spawn = 1.1
			var hole := randi_range(1, 6)
			for i in 10:
				if skill == "azzurri":
					_bullet(Vector2(right, ARENA.position.y + 8 + i * 16), Vector2(-100, 0), "azzurro")
				elif absi(i - hole) > 1:
					_bullet(Vector2(right, ARENA.position.y + 8 + i * 16), Vector2(-100, 0))
		"colonne":
			spawn = 1.1
			var hole := randi_range(1, 7)
			for i in 11:
				if absi(i - hole) > 1:
					_bullet(Vector2(ARENA.position.x + 10 + i * 16, ARENA.position.y - 20), Vector2(0, 95))
		"onde":
			spawn = 0.35
			_bullet(Vector2(left, _ry()), Vector2(90, 0), "onda")
		"rimbalzo":
			spawn = 0.8
			_bullet(Vector2(_rx(), ARENA.position.y + 4), Vector2([-80.0, 80.0].pick_random(), 90), "rimbalzo")
		"risacca":
			spawn = 1.25
			count += 1
			var direction := 1.0 if count % 2 == 0 else -1.0
			var start_x: float = left if direction > 0.0 else right
			for i in 4:
				var y := ARENA.position.y + 25.0 + i * 36.0
				var wave := _make(Vector2(start_x, y), Vector2(direction * 82.0, 0), "marea")
				wave.merge({"base_y": y, "phase": i * 1.1 + count * 0.25, "amplitude": 16.0})
				bullets.append(wave)
		"canto":
			spawn = 0.48
			count += 1
			var direction := 1.0 if count % 2 == 0 else -1.0
			var y: float = [ARENA.position.y + 28.0, ARENA.get_center().y, ARENA.end.y - 28.0][(count - 1) % 3]
			var start_x: float = left if direction > 0.0 else right
			var note := _make(Vector2(start_x, y), Vector2(direction * 105.0, 0), "canto")
			note.merge({"base_y": y, "phase": count * 0.8, "amplitude": 15.0})
			bullets.append(note)
		"chele":
			spawn = 1.8
			claws.append({"target": soul, "age": 0.0, "closed": false})
		"libro":
			spawn = 2.2
			zones.append({"p": soul, "r": 74.0, "age": 0.0, "kind": "libro"})
		"talpe":
			spawn = 2.0
			for side in [-1.0, 1.0]:
				var x := ARENA.position.x + 22.0 if side < 0.0 else ARENA.end.x - 22.0
				burrowers.append({"p": Vector2(x, ARENA.end.y + 8.0), "target": soul, "age": 0.0, "shot": false})
		"prisma":
			spawn = 1.5
			var crystal := Vector2(_rx(), ARENA.position.y - 16.0)
			var aim := soul + Vector2(randf_range(-18.0, 18.0), randf_range(-12.0, 12.0))
			_bullet(crystal, crystal.direction_to(aim) * 78.0, "rifrazione")
		"coralli":
			spawn = 1.65
			var hole := clampi(roundi((soul.x - ARENA.position.x) / 24.0), 0, 6)
			var y := clampf(soul.y + randf_range(-12.0, 12.0), ARENA.position.y + 18.0, ARENA.end.y - 18.0)
			for i in 7:
				if i != hole:
					var p := Vector2(ARENA.position.x + 14.0 + i * 24.0, y)
					zones.append({"p": p, "r": 15.0, "age": 0.0, "kind": "corallo"})
		"eclissi":
			spawn = 1.45
			for i in 3:
				var shadow_point := soul + Vector2.from_angle(TAU * i / 3.0 + spiral) * 38.0
				shadow_point = shadow_point.clamp(ARENA.position + Vector2(18, 18), ARENA.end - Vector2(18, 18))
				zones.append({"p": shadow_point, "r": 23.0, "age": 0.0, "kind": "ombra"})
			spiral += 0.35
		"inseguitori":
			spawn = 0.9
			_bullet(Vector2(_rx(), ARENA.position.y - 24), Vector2(0, 60), "segue")
		"bombe":
			spawn = 0.9
			_bullet(Vector2(_rx(), _ry()), Vector2.ZERO, "bomba")
		"spirale":
			spawn = 0.11
			spiral += 0.55
			_bullet(c + Vector2(0, -70), Vector2.from_angle(spiral) * 80.0)
		"croce":
			spawn = 0.5
			var sx := 1.0 if randf() < 0.5 else -1.0
			var p := c + Vector2(sx * 110, -100)
			_bullet(p, p.direction_to(soul) * 130.0)
			_bullet(Vector2(p.x, c.y + 100), Vector2(-sx * 90, -80))
		"pendolo":
			spawn = 99.0
			for i in range(2, 9):
				for side in [[Vector2(c.x - 40, ARENA.position.y - 10), PI / 2.0], [Vector2(c.x + 40, ARENA.end.y + 10), -PI / 2.0]]:
					var b := _make(side[0], Vector2.ZERO, "pendolo")
					b.merge({"pivot": side[0], "base": side[1], "r": i * 15.0})
					b.p = b.pivot + Vector2.from_angle(b.base) * b.r
					bullets.append(b)
		"orbita":
			spawn = 1.7
			var gap := randi() % 12
			var center := soul
			for i in 12:
				if posmod(i - gap, 12) > 2:
					var b := _make(center + Vector2.from_angle(TAU * i / 12.0) * 90.0, Vector2.ZERO, "orbita")
					b.merge({"pivot": center, "base": TAU * i / 12.0, "r": 90.0})
					bullets.append(b)
		"ventaglio":
			spawn = 0.9
			var p := Vector2([left, right].pick_random(), ARENA.position.y - 16)
			for i in range(-2, 3):
				_bullet(p, p.direction_to(soul).rotated(i * 0.28) * 105.0)
		"diagonale":
			spawn = 1.0
			var d := 1.0 if randf() < 0.5 else -1.0
			var hole := randi_range(2, 7)
			for i in 11:
				if absi(i - hole) > 1:
					var start := Vector2(c.x - d * 130 + i * 18.0 * d, c.y - 50 - i * 18.0)
					_bullet(start + Vector2(0, 40), Vector2(d, 1) * 70.0)
		"morsa":
			spawn = 1.5
			var hole := randi_range(1, 8)
			for i in 11:
				if absi(i - hole) > 1:
					var x := ARENA.position.x + 10 + i * 16
					_bullet(Vector2(x, ARENA.position.y - 30), Vector2(0, 80))
					_bullet(Vector2(x, ARENA.end.y + 30), Vector2(0, -80))
		"geyser":
			spawn = 0.45
			var x := clampf(soul.x + randf_range(-30, 30), ARENA.position.x + 10, ARENA.end.x - 10)
			_bullet(Vector2(x, ARENA.end.y - 7), Vector2.ZERO, "geyser")
		"fontana":
			spawn = 0.16
			_bullet(Vector2(c.x, ARENA.end.y - 4), Vector2(randf_range(-55, 55), randf_range(-215, -150)), "fontana")
		"boomerang":
			spawn = 0.6
			var d := 1.0 if randf() < 0.5 else -1.0
			var b := _make(Vector2(left if d > 0 else right, _ry()), Vector2(d * 210.0, 0), "boomerang")
			b.merge({"pull": d * 130.0})
			bullets.append(b)
		"zigzag":
			spawn = 0.4
			_bullet(Vector2(_rx(), ARENA.position.y - 20), Vector2(0, 75), "zigzag")
		"laser":
			spawn = 0.7
			var flat := randf() < 0.5
			lasers.append({"flat": flat, "at": soul.y if flat else soul.x, "age": 0.0})
		"cuore_anello":
			# Dardi in sequenza lungo un anello: occorre seguire la direzione con lo scudo.
			spawn = 0.46
			spiral += 0.72
			var ring_dir: Vector2 = Vector2.from_angle(spiral)
			_bullet(c + ring_dir * 112.0, -ring_dir * 104.0)
		"cuore_mirato":
			spawn = 0.62
			var shot_angle: float = [0.0, PI / 2.0, PI, -PI / 2.0].pick_random() + randf_range(-0.22, 0.22)
			var shot_dir: Vector2 = Vector2.from_angle(shot_angle)
			var dart_kind: String = "azzurro" if randf() < 0.35 else "normale"
			_bullet(c + shot_dir * 112.0, -shot_dir * 112.0, dart_kind)
		"cuore_colonne":
			# La direzione cambia ad ogni colpo, invece di una parete impossibile da coprire.
			spawn = 0.52
			var column_angle: float = randf_range(0.0, TAU)
			var column_dir: Vector2 = Vector2.from_angle(column_angle)
			_bullet(c + column_dir * 112.0, -column_dir * 100.0)
		"cuore_lame":
			# Colpi rapidi alternati da quattro lati; lo scudo deve ruotare in tempo.
			spawn = 0.38
			spiral += PI / 2.0
			var blade_dir: Vector2 = Vector2.from_angle(spiral)
			_bullet(c + blade_dir * 112.0, -blade_dir * 124.0, "azzurro")
		"cuore_spirale":
			spawn = 0.19
			spiral += 0.48
			var outward: Vector2 = Vector2.from_angle(spiral)
			_bullet(c + outward * 116.0, -outward * 96.0)
		"cuore_inseguitori":
			spawn = 0.72
			var hunter_angle: float = randf_range(0.0, TAU)
			var hunter_dir: Vector2 = Vector2.from_angle(hunter_angle)
			_bullet(c + hunter_dir * 112.0, -hunter_dir.rotated(randf_range(-0.16, 0.16)) * 88.0, "segue")


func _hurt() -> void:
	var alive: Array = Game.party.filter(func(m): return m.hp > 0)
	if alive.is_empty():
		return
	var m: Dictionary = alive.pick_random()
	for x in alive:
		if x.get("taunt", false):
			m = x
	var dmg := maxi(roundi(hit_power * Game.DAMAGE_SCALE[Game.difficulty]), 1)
	if m.get("guard", false):
		dmg = int(dmg * 0.5)
	if shield:
		dmg = int(dmg * 0.5)
	dmg = maxi(dmg - Game.defense(m), 1)
	m.hp = maxi(m.hp - dmg, 0)
	anim[m.name] = ["colpito", 0.4]
	invuln = 1.0
	shake = 0.25
	_pop(Vector2(110, 80 + Game.party.find(m) * 72), "-%d" % dmg, Color("ff5566"))
	Game.sfx("hurt")


func _draw() -> void:
	var off := Vector2(randf_range(-4, 4), randf_range(-4, 4)) if shake > 0.0 else Vector2.ZERO
	draw_set_transform(off.round())
	_draw_back()
	var intro := 1.0 - pow(1.0 - minf(t * 2.5, 1.0), 3.0)
	for i in Game.party.size():
		var h: Dictionary = Game.party[i]
		var ready := (state == S.MENU or state == S.SUB) and i == who
		var at := Vector2(lerpf(-40.0, 100.0 if ready else 86.0, intro), 110 + i * 72)
		var tint := Color.WHITE if h.hp > 0 else Color(0.35, 0.3, 0.4, 0.8)
		var act: Array = anim.get(h.name, ["", 0.0])
		var step := 0.0
		if act[1] > 0.0:
			match act[0]:
				"attacco":
					at.x += sin((1.0 - act[1] / 0.45) * PI) * 70.0
					step = t * 20.0
				"magia":
					at.y -= sin((1.0 - act[1] / 0.6) * PI) * 16.0
					draw_arc(at + Vector2(0, -28), 40.0 * (1.0 - act[1]), 0, TAU, 24, h.color, 3.0)
				"colpito":
					at.x -= act[1] * 30.0
					tint = Color(1, 0.35, 0.35)
		elif h.hp > 0:
			at.y += sin(t * 3.0 + i * 1.7) * 2.0
		Game.hero(self, at, h.name, step, 1.35, tint)
	var list := _alive()
	for i in list.size():
		var at := _enemy_at(i)
		at.x = lerpf(700.0, at.x, intro)
		var boss: bool = STATS[list[i].kind].hp > 200
		if flash.get(list[i].kind, 0.0) > 0.0:
			at.x += sin(t * 60.0) * 6.0
		Game.creature(self, at, list[i].kind, t + i, 2.0 if boss else 3.0)
		at = _enemy_at(i)
		draw_rect(Rect2(at.x - 51, at.y + 5, 102, 10), Color.BLACK)
		draw_rect(Rect2(at.x - 50, at.y + 6, 100, 5), Color("551122"))
		draw_rect(Rect2(at.x - 50, at.y + 6, 100.0 * list[i].hp / list[i].max, 5), Color("44dd66"))
		draw_rect(Rect2(at.x - 50, at.y + 12, list[i].mercy, 3), Color("ffd34d"))
	for gh in ghosts:
		var tex: Texture2D = Game.Art.sprite(gh.kind)
		var size := tex.get_size() * 3.0
		var rise: float = gh.age * (90.0 if gh.spared else 10.0)
		var col := Color(1, 0.95, 0.6, 1.0 - gh.age / 0.8) if gh.spared else Color(0.5, 0.4, 1, 1.0 - gh.age / 0.8)
		var w: float = size.x * (1.0 if gh.spared else 1.0 + gh.age)
		var high: float = size.y * (1.0 if gh.spared else 1.0 - gh.age)
		draw_texture_rect(tex, Rect2(gh.p.x - w / 2.0, gh.p.y - high - rise, w, high), false, col)
	if slash > 0.0:
		var k := 1.0 - slash / 0.3
		for j in 3:
			var o := Vector2(j * 12 - 12, 0)
			draw_line(slash_at + o + Vector2(30, -30), slash_at + o + Vector2(30, -30).lerp(Vector2(-30, 30), k), Color.WHITE, 4.0)
	for q in parts:
		draw_rect(Rect2(q.p.round(), Vector2(4, 4)), Color(q.col, 1.0 - q.age / 0.8))
	_draw_tp()
	if Game.flags.has("famiglio"):
		var pet := Vector2(46, 280 + sin(t * 3.0) * 6.0)
		draw_circle(pet, 13, Color(0.6, 0.95, 1, 0.22))
		draw_circle(pet, 6, Color("bff6ff"))
	_draw_sync()
	_draw_party()
	_draw_textbox()
	if state == S.DODGE:
		_draw_arena()
	for pop in popups:
		Game.text(self, pop.p + Vector2(0, -pop.age * 30.0), pop.s, pop.col, 28)
	draw_set_transform(Vector2.ZERO)


func _draw_back() -> void:
	draw_rect(Rect2(-8, -8, 656, 496), Color.BLACK)
	# Due griglie che scorrono in direzioni opposte.
	for layer in [[14.0, Color(0.45, 0.16, 0.55, 0.55), 0.0], [-9.0, Color(0.2, 0.12, 0.4, 0.55), 25.0]]:
		var shift := fposmod(t * layer[0] + layer[2], 50.0)
		for i in range(-1, 14):
			draw_line(Vector2(i * 50 + shift, 0), Vector2(i * 50 + shift, 320), layer[1], 2.0)
		for i in range(-1, 7):
			draw_line(Vector2(0, i * 50 + shift), Vector2(640, i * 50 + shift), layer[1], 2.0)


func _draw_tp() -> void:
	Game.text(self, Vector2(8, 46), "TP", Color("ffb347"), 22)
	draw_rect(Rect2(8, 52, 20, 184), Color.WHITE)
	draw_rect(Rect2(11, 55, 14, 178), Color("401018"))
	var h := 178.0 * tp / 100.0
	draw_rect(Rect2(11, 233 - h, 14, h), Color("ffd34d") if tp >= 100.0 else Color("ff8a2a"))
	Game.text(self, Vector2(8, 258), "%d%%" % int(tp), Color.WHITE)


func _draw_sync() -> void:
	draw_rect(Rect2(32, 52, 10, 184), Color.WHITE)
	draw_rect(Rect2(34, 55, 6, 178), Color("10263a"))
	var h := 178.0 * sync / 100.0
	var col := Color("8cecff")
	if sync >= 100.0:
		col = col.lerp(Color.WHITE, 0.5 + 0.5 * sin(t * 8.0))
	draw_rect(Rect2(34, 233 - h, 6, h), col)
	Game.text(self, Vector2(30, 46), "SIN", Color("8cecff"), 13)


func _draw_party() -> void:
	draw_rect(Rect2(0, 324, 640, 156), Color.BLACK)
	draw_line(Vector2(0, 324), Vector2(640, 324), Color("33204c"), 3.0)
	for i in Game.party.size():
		var m: Dictionary = Game.party[i]
		var active: bool = (state == S.MENU or state == S.SUB) and i == who
		var x := 8 + i * 210
		var y := 294.0 if active else 326.0
		var h := 76.0 if active else 44.0
		draw_rect(Rect2(x, y, 204, h), Color.BLACK)
		if active:
			draw_rect(Rect2(x, y, 204, h), m.color, false, 2.0)
		var base := y + h - 44
		draw_texture_rect_region(Game.Art.sprite(m.name), Rect2(x + 6, base + 7, 32, 26), Rect2(1, 1, 16, 13))
		Game.text(self, Vector2(x + 42, base + 27), m.name.to_upper(), Color.WHITE)
		Game.text(self, Vector2(x + 112, base + 20), "PV %d/%d" % [maxi(m.hp, 0), m.max], Color.WHITE if m.hp > m.max / 4 else Color("ffe36b"), 14)
		draw_rect(Rect2(x + 112, base + 27, 84, 9), Color("801020"))
		draw_rect(Rect2(x + 112, base + 27, 84.0 * clampf(float(m.hp) / m.max, 0.0, 1.0), 9), m.color)
		if active and state == S.MENU:
			for j in BUTTONS.size():
				var r := Rect2(x + 5 + j * 33, y + 4, 29, 27)
				var col := Color("ffe36b") if j == button else Color("c86a22")
				draw_rect(r, col, false, 2.0)
				draw_texture_rect(Game.Art.icon(BUTTONS[j]), Rect2(r.position + Vector2(5, 4), Vector2(18, 18)), false, Color.WHITE if j == button else Color(0.75, 0.65, 0.6))


func _draw_cursor(at: Vector2, r := 7.0) -> void:
	if foe_kind == "Sentinella del Cuore":
		var heart: Color = Color("25df62")
		draw_rect(Rect2(at + Vector2(-8, -5), Vector2(7, 7)), heart)
		draw_rect(Rect2(at + Vector2(1, -5), Vector2(7, 7)), heart)
		draw_rect(Rect2(at + Vector2(-9, 0), Vector2(18, 7)), heart)
		draw_rect(Rect2(at + Vector2(-6, 6), Vector2(12, 6)), heart)
		draw_rect(Rect2(at + Vector2(-3, 11), Vector2(6, 4)), heart)
	else:
		draw_colored_polygon(PackedVector2Array([at + Vector2(0, -r - 2), at + Vector2(r, 0), at + Vector2(0, r + 2), at + Vector2(-r, 0)]), Color("ffd34d"))
		draw_rect(Rect2(at - Vector2(2, 2), Vector2(4, 4)), Color.WHITE)


func _draw_textbox() -> void:
	Game.box(self, Rect2(8, 376, 624, 96))
	match state:
		S.MESSAGE:
			Game.paragraph(self, Vector2(28, 408), message, 584)
		S.MENU:
			Game.paragraph(self, Vector2(28, 408), "Cosa fa %s?" % Game.party[who].name, 584)
			Game.text(self, Vector2(50, 450), BUTTONS[button], Color("ffe36b"))
		S.SUB:
			var first := maxi(sub_i - 2, 0)
			for i in range(first, mini(first + 3, sub.size())):
				var y := 404 + (i - first) * 27
				if i == sub_i:
					_draw_cursor(Vector2(32, y - 7), 6.0)
				Game.text(self, Vector2(50, y), sub[i], Color("ffe36b") if i == sub_i else Color.WHITE)
		S.ATTACK:
			var col: Color = attacker.member.color
			Game.text(self, Vector2(28, 402), "%s: premi Z sulla linea!" % attacker.member.name, col)
			draw_rect(Rect2(60, 416, 520, 44), col.darkened(0.6), false, 3.0)
			draw_rect(Rect2(314, 416, 12, 44), Color.WHITE, false, 3.0)
			for k in 3:
				draw_rect(Rect2(317 + bar + k * 12, 420, 7, 36), Color(col, 1.0 - k * 0.38))
		S.DODGE:
			Game.paragraph(self, Vector2(28, 408), speech, 584)
			if foe_kind == "Sentinella del Cuore":
				Game.text(self, Vector2(28, 458), "CUORE FERMO · ← / → oppure A / D: ruota lo scudo", Color("8cecff"), 15)
			else:
				var help := "AZZURRO: fermo  ARANCIO: muoviti  VERDE: cura  Z: scatto  X: piano"
				if skill.begins_with("salto"):
					help = "GRAVITÀ! SU: salta (tieni per saltare alto)   Z: scatto"
				if special != null:
					help = Modi.HELP[skill]
				Game.text(self, Vector2(28, 458), help, Color.GRAY, 14)


func _draw_arena() -> void:
	var c := ARENA.get_center()
	if open < 1.0:
		# Il riquadro si apre ruotando.
		draw_set_transform(c, (1.0 - open) * PI, Vector2(open, open))
		Game.box(self, Rect2(-ARENA.size / 2.0, ARENA.size), Color("00c040"))
		draw_set_transform(Vector2.ZERO)
		return
	Game.box(self, ARENA, Color("00c040"))
	if special != null:
		special.draw()
		return
	for l in lasers:
		_draw_laser(l)
	for z in zones:
		var zone_kind: String = str(z.get("kind", ""))
		if zone_kind == "libro":
			if z.age < 0.85:
				var page_rect := Rect2(z.p - Vector2(z.r, z.r * 0.68), Vector2(z.r * 2.0, z.r * 1.36))
				draw_rect(page_rect, Color("d7c6a0", 0.72), false, 3.0)
				draw_line(Vector2(z.p.x, page_rect.position.y), Vector2(z.p.x, page_rect.end.y), Color("f5e8ca"), 2.0)
				draw_line(page_rect.position + Vector2(5, 6), Vector2(z.p.x - 4, z.p.y), Color("e9ddb9", 0.7), 1.0)
				draw_line(Vector2(z.p.x + 4, z.p.y), page_rect.end - Vector2(5, 6), Color("e9ddb9", 0.7), 1.0)
			else:
				var closed_book := Rect2(z.p - Vector2(15, 10), Vector2(30, 20))
				draw_rect(closed_book, Color("8a2533"))
				draw_rect(closed_book, Color("f5e8ca"), false, 2.0)
				draw_line(Vector2(z.p.x - 9, z.p.y), Vector2(z.p.x + 9, z.p.y), Color("d7c6a0"), 2.0)
		elif zone_kind == "ombra":
			if z.age < 0.85:
				draw_circle(z.p, z.r, Color("7c5ac8", 0.18))
				draw_arc(z.p, z.r, -PI / 2.0, -PI / 2.0 + TAU * z.age / 0.85, 32, Color("c29bff"), 2.0)
			else:
				draw_circle(z.p, z.r, Color("211536", 0.88))
				draw_arc(z.p, z.r, 0.0, TAU, 24, Color("a987ff"), 2.0)
		else:
			var coral_zone: bool = zone_kind == "corallo"
			var warning_color: Color = Color("6cf0d8") if coral_zone else Color("ff5566")
			if z.age < 0.85:
				draw_circle(z.p, z.r, Color(warning_color, 0.16))
				draw_arc(z.p, z.r, -PI / 2.0, -PI / 2.0 + TAU * z.age / 0.85, 32, warning_color, 2.0)
			else:
				draw_circle(z.p, z.r, Color("b4fff0") if coral_zone else Color("ffd34d"))
				if coral_zone:
					for i in 4:
						var spike: Vector2 = Vector2.from_angle(TAU * i / 4.0) * z.r
						draw_line(z.p, z.p + spike, Color("55cbbd"), 3.0)
	for claw in claws:
		_draw_claw_pair(claw)
	for mole in burrowers:
		_draw_burrower(mole)
	if invuln <= 0.0 or fmod(t, 0.2) < 0.1:
		_draw_cursor(soul)
		if skill.begins_with("salto") and foe_kind != "Sentinella del Cuore":
			draw_arc(soul, 11.0, 0, TAU, 16, Color("c870ff"), 2.0)
	if dash_time > 0.0:
		for i in range(1, 4):
			draw_circle(soul - dash_dir * i * 9.0, 6.0 - i, Color(1, 0.83, 0.3, 0.5 - i * 0.12))
	if foe_kind == "Sentinella del Cuore":
		_draw_sentinel_shield()
	for b in bullets:
		if ARENA.grow(40).has_point(b.p):
			if b.kind == "geyser" and b.age < 0.7:
				draw_rect(Rect2(b.p.x - 7, ARENA.position.y + 2, 14, ARENA.size.y - 4), Color(1, 0.2, 0.2, 0.18))
			_draw_bullet(b)


func _draw_sentinel_shield() -> void:
	var forward: Vector2 = Vector2.from_angle(sentinel_shield_angle)
	var start_angle: float = sentinel_shield_angle - SENTINEL_SHIELD_HALF_ARC
	var end_angle: float = sentinel_shield_angle + SENTINEL_SHIELD_HALF_ARC
	# Arco spesso e luminoso: la sua direzione indica il lato che intercetta i dardi.
	draw_arc(soul, 23.0, start_angle, end_angle, 18, Color("246b91"), 11.0)
	draw_arc(soul, 23.0, start_angle, end_angle, 18, Color("8cecff"), 5.0)
	draw_line(soul + forward * 13.0, soul + forward * 30.0, Color("e8fbff"), 3.0)


func _draw_claw_pair(claw: Dictionary) -> void:
	var progress: float = clampf(claw.age / 0.82, 0.0, 1.0)
	var target: Vector2 = claw.target
	var left := Vector2(lerpf(ARENA.position.x + 8.0, target.x - 14.0, progress), target.y)
	var right := Vector2(lerpf(ARENA.end.x - 8.0, target.x + 14.0, progress), target.y)
	var color: Color = Color("ff6c5e") if claw.age >= 0.82 else Color("f0b65e")
	draw_arc(target, 24.0, 0.0, TAU, 24, Color(color, 0.55), 2.0)
	_draw_claw(left, 1.0, color)
	_draw_claw(right, -1.0, color)


func _draw_claw(at: Vector2, facing: float, color: Color) -> void:
	var joint := at + Vector2(facing * 12.0, 0.0)
	draw_line(at, joint, Color("8c4c43"), 10.0)
	draw_line(at + Vector2(0, -4), joint, color, 6.0)
	draw_circle(at, 8.0, Color("c47755"))
	draw_line(joint, joint + Vector2(facing * 10.0, -8.0), color, 4.0)
	draw_line(joint, joint + Vector2(facing * 10.0, 8.0), color, 4.0)


func _draw_burrower(mole: Dictionary) -> void:
	var at: Vector2 = mole.p
	draw_rect(Rect2(at + Vector2(-13, -2), Vector2(26, 4)), Color(0, 0, 0, 0.3))
	draw_circle(at + Vector2(0, -8), 11.0, Color("62432f"))
	draw_circle(at + Vector2(0, -7), 8.0, Color("a8794e"))
	draw_colored_polygon(PackedVector2Array([at + Vector2(5, -12), at + Vector2(15, -8), at + Vector2(5, -4)]), Color("c79a65"))
	draw_circle(at + Vector2(2, -10), 1.5, Color("fff0c4"))
	for i in 3:
		var dirt := at + Vector2(-13 + i * 12, -1 - absf(sin(t * 10.0 + i)) * 3.0)
		draw_circle(dirt, 2.0, Color("b18a61"))


func _draw_laser(l: Dictionary) -> void:
	var from := Vector2(ARENA.position.x, l.at) if l.flat else Vector2(l.at, ARENA.position.y)
	var to := Vector2(ARENA.end.x, l.at) if l.flat else Vector2(l.at, ARENA.end.y)
	var web := foe_kind == "Ragno"
	var col := Color.WHITE if web else Color("ffd34d")
	if l.age < 0.8:
		draw_line(from, to, Color(1, 0.3, 0.3, 0.45), 2.0)
		return
	if not web:
		draw_line(from, to, col, 14.0)
		draw_line(from, to, Color.WHITE, 6.0)
		return
	# Filo di ragnatela: due fili intrecciati con nodi.
	var side := Vector2(0, 6) if l.flat else Vector2(6, 0)
	var prev_a := from
	var prev_b := from
	for i in range(1, 13):
		var q := from.lerp(to, i / 12.0)
		var k := 1.0 if i % 2 == 0 else -1.0
		draw_line(prev_a, q + side * k, col, 2.0)
		draw_line(prev_b, q - side * k, col, 2.0)
		draw_circle(q, 2.0, col)
		prev_a = q + side * k
		prev_b = q - side * k


func _poly(points: Array, col: Color) -> void:
	draw_colored_polygon(PackedVector2Array(points), col)


func _draw_bullet(b: Dictionary) -> void:
	if b.kind == "verde":
		draw_circle(b.p, 8.0, Color(0.3, 1, 0.5, 0.25))
		draw_rect(Rect2(b.p - Vector2(2, 7), Vector2(4, 14)), Color("4dff88"))
		draw_rect(Rect2(b.p - Vector2(7, 2), Vector2(14, 4)), Color("4dff88"))
		return
	if b.kind == "canto":
		draw_circle(b.p, 6.0, Color("9cf8df"))
		draw_circle(b.p + Vector2(-2, -2), 2.0, Color.WHITE)
		draw_line(b.p + Vector2(4, -2), b.p + Vector2(4, -14), Color("cafff1"), 2.0)
		draw_line(b.p + Vector2(4, -14), b.p + Vector2(10, -11), Color("cafff1"), 2.0)
		draw_arc(b.p, 11.0 + sin(t * 6.0 + b.age * 3.0) * 2.0, -0.8, 0.8, 12, Color("79d6ef", 0.8), 1.5)
		return
	if b.kind == "terra":
		draw_colored_polygon(PackedVector2Array([b.p + Vector2(-7, 2), b.p + Vector2(-4, -5), b.p + Vector2(2, -7), b.p + Vector2(7, -1), b.p + Vector2(4, 5), b.p + Vector2(-3, 6)]), Color("9b7045"))
		draw_circle(b.p + Vector2(-2, -2), 1.5, Color("d2aa70"))
		return
	if b.kind == "marea":
		draw_arc(b.p, 8.0, 0.0, TAU, 16, Color("75e8dc"), 2.5)
		draw_line(b.p + Vector2(-9, 0), b.p + Vector2(9, 0), Color("c5fff4"), 2.0)
		return
	if b.kind in ["rifrazione", "prisma"]:
		var size := 9.0 if b.kind == "rifrazione" else 6.0
		draw_colored_polygon(PackedVector2Array([b.p + Vector2(0, -size), b.p + Vector2(size, 0), b.p + Vector2(0, size), b.p + Vector2(-size, 0)]), Color("c89bff"))
		draw_line(b.p + Vector2(-2, -size / 2.0), b.p + Vector2(3, size / 2.0), Color("f5edff"), 1.5)
		return
	if b.kind == "arancio":
		draw_arc(b.p, 9.0, 0, TAU, 16, Color("ff9a1a"), 2.0)
	var blue: bool = b.kind == "azzurro"
	var v: Vector2 = b.v
	var heading := v.angle() if v != Vector2.ZERO else PI / 2.0
	var spin: float = t * 7.0 + b.p.x * 0.05
	var who_: String = b.who
	var angle := 0.0
	match who_:
		"Goccia", "Pipistrello", "Granchio di Sale": angle = heading - PI / 2.0
		"Talpone", "Tomo", "Archivista": angle = spin
		"Ragno", "Custode", "Medusa di Vetro": angle = spin * 0.3
		"Sentinella del Cuore": angle = heading - PI / 2.0
	var pulse := 1.0
	if b.kind == "bomba":
		pulse = 1.0 + 0.25 * absf(sin(b.age * 14.0))
		draw_arc(b.p, 12.0 * pulse, 0, TAU, 20, Color("ff5533"), 1.5)
	elif b.kind == "segue":
		draw_arc(b.p, 11.0, 0, TAU, 20, Color("ff66aa"), 1.5)
	var orange: bool = b.kind == "arancio"
	var tint := func(c: Color) -> Color: return Color("33ccff") if blue else (Color("ff9a1a") if orange else c)
	draw_set_transform(b.p, angle, Vector2(pulse, pulse))
	match who_:
		"Goccia": # goccia d'inchiostro
			draw_circle(Vector2(0, 2), 5, tint.call(Color("6f7bff")))
			_poly([Vector2(-4.5, 0), Vector2(0, -11), Vector2(4.5, 0)], tint.call(Color("6f7bff")))
			draw_circle(Vector2(-2, 1), 1.5, Color.WHITE)
		"Falena": # farfalline di polvere
			var w := 7.0 + sin(t * 20.0 + b.p.y) * 2.0
			for d in [-1.0, 1.0]:
				_poly([Vector2.ZERO, Vector2(d * w, -7), Vector2(d * w * 0.8, 5)], tint.call(Color("d9c58c")))
			draw_line(Vector2(0, -5), Vector2(0, 5), Color("8a7440"), 3.0)
		"Tomo": # pagine strappate
			_poly([Vector2(-6, -7), Vector2(3, -7), Vector2(6, -4), Vector2(6, 7), Vector2(-6, 7)], tint.call(Color("f0e6c8")))
			for y in [-3.0, 0.0, 3.0]:
				draw_line(Vector2(-4, y), Vector2(4, y), Color("4a3b2a"), 1.0)
		"Archivista": # libri volanti
			draw_rect(Rect2(-7, -6, 14, 12), tint.call(Color("c04050")))
			draw_rect(Rect2(-4, -4, 10, 8), Color("f0e6c8"))
			draw_rect(Rect2(-7, -6, 4, 12), tint.call(Color("8a2533")))
		"Ragno": # ragnatele
			var col: Color = tint.call(Color("e8e8ff"))
			for i in 6:
				var a1 := Vector2.from_angle(TAU * i / 6.0)
				var a2 := Vector2.from_angle(TAU * (i + 1) / 6.0)
				draw_line(Vector2.ZERO, a1 * 9.0, col, 1.0)
				draw_line(a1 * 8.0, a2 * 8.0, col, 1.0)
				draw_line(a1 * 4.0, a2 * 4.0, col, 1.0)
		"Candelotto": # fiammelle
			var f := sin(t * 18.0 + b.p.x) * 2.0
			draw_circle(Vector2(0, 2), 6, tint.call(Color("ff6a1a")))
			_poly([Vector2(-5.5, 0), Vector2(f, -13), Vector2(5.5, 0)], tint.call(Color("ff6a1a")))
			draw_circle(Vector2(0, 3), 3, Color("ffe36b"))
		"Pipistrello": # zanne
			draw_rect(Rect2(-7, -8, 14, 4), tint.call(Color("c0304a")))
			for d in [-1.0, 1.0]:
				_poly([Vector2(d * 7, -5), Vector2(d * 1.5, -5), Vector2(d * 3.5, 9)], tint.call(Color.WHITE))
		"Sentinella del Cuore": # dardi a forma di lancia
			_poly([Vector2(0, -13), Vector2(5, -2), Vector2(2, 8), Vector2(-2, 8), Vector2(-5, -2)], tint.call(Color("ff5d68")))
			draw_line(Vector2(0, 4), Vector2(0, 12), Color("e8e8f4"), 2.0)
			draw_line(Vector2(-4, 8), Vector2(4, 8), Color("e8e8f4"), 2.0)
		"Talpone": # pale
			draw_line(Vector2(0, -10), Vector2(0, 2), tint.call(Color("b07a45")), 3.0)
			draw_line(Vector2(-4, -10), Vector2(4, -10), tint.call(Color("b07a45")), 3.0)
			_poly([Vector2(-6, 1), Vector2(6, 1), Vector2(5, 7), Vector2(0, 11), Vector2(-5, 7)], tint.call(Color("c7ced8")))
		"Granchio di Sale":
			_poly([Vector2(-6, -6), Vector2(0, -10), Vector2(6, -6), Vector2(6, 5), Vector2(0, 9), Vector2(-6, 5)], tint.call(Color("72d6c3")))
			for d in [-1.0, 1.0]:
				draw_line(Vector2(d * 5, 3), Vector2(d * 10, 8), tint.call(Color("347e80")), 2.0)
				draw_circle(Vector2(d * 10, -5), 4, tint.call(Color("ffe36b")))
		"Medusa di Vetro":
			_poly([Vector2(0, -11), Vector2(8, -3), Vector2(6, 5), Vector2(0, 9), Vector2(-6, 5), Vector2(-8, -3)], tint.call(Color("c89bff")))
			for d in [-1.0, 0.0, 1.0]:
				draw_line(Vector2(d * 5, 5), Vector2(d * 7, 11 + sin(t * 12.0 + d) * 2.0), tint.call(Color("c89bff")), 1.5)
		_: # Custode: stelle di cera spenta
			var star: Array = []
			for i in 8:
				star.append(Vector2.from_angle(TAU * i / 8.0) * (9.0 if i % 2 == 0 else 3.0))
			_poly(star, tint.call(Color("ffd34d")))
			draw_circle(Vector2.ZERO, 2.5, Color("5a3a8a"))
	draw_set_transform(Vector2.ZERO)
