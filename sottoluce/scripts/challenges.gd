extends Node2D
## Minigiochi: calcetto arcade, memory a coppie e puzzle dei riflessi.

signal finished(id: String, won: bool)

const MEMORY_LABELS := ["LUNA", "SOLE", "ROSA", "FOGLIA", "ONDA", "STELLA", "FIAMMA", "NEVE"]
const MEMORY_COLORS := [Color("a99be8"), Color("f1d36b"), Color("ef8799"), Color("78b978"), Color("6cbbd8"), Color("e8e8f4"), Color("ed985d"), Color("b8d5ef")]
const MIRROR_POSITIONS := [Vector2i(1, 2), Vector2i(1, 4), Vector2i(4, 4), Vector2i(4, 0)]
const MIRROR_ORIGIN := Vector2(182, 91)
const MIRROR_CELL_SIZE := 55.0

var challenge_id: String = ""
var mode: String = "result"
var won: bool = false
var t: float = 0.0
var info_message: String = ""

# Calcetto
var player_pos: Vector2 = Vector2(145, 250)
var ball_pos: Vector2 = Vector2(285, 250)
var ball_velocity: Vector2 = Vector2.ZERO
var facing: Vector2 = Vector2.RIGHT
var keeper_pos: Vector2 = Vector2(552, 250)
var goals: int = 0
var kick_cooldown: float = 0.0
var reset_wait: float = 0.0

# Memory
var card_faces: Array[int] = []
var revealed: Array[bool] = []
var matched: Array[bool] = []
var cursor: int = 0
var first_pick: int = -1
var second_pick: int = -1
var reveal_timer: float = 0.0
var matched_pairs: int = 0
var moves: int = 0

# Puzzle degli specchi: 0 = /, 1 = backslash.
var mirror_states: Array[int] = [0, 0, 1, 0]
var mirror_selected: int = 0
var beam_cells: Array[Vector2i] = []


# Lanterne
var lantern_seq: Array = []
var lantern_round := 0
var lantern_step := 0
var lantern_cursor := 0
var lantern_phase := "wait"
var lantern_timer := 0.0
var lantern_flash := -1
var lantern_flash_timer := 0.0


func setup(id: String) -> void:
	challenge_id = id
	if id == "calcetto":
		mode = "soccer"
		player_pos = Vector2(145, 250)
		ball_pos = Vector2(285, 250)
		ball_velocity = Vector2.ZERO
		facing = Vector2.RIGHT
		goals = 0
		kick_cooldown = 0.0
		reset_wait = 0.0
		info_message = "Avvicinati alla palla, punta verso la porta e premi Z."
	elif id == "memory":
		mode = "memory"
		_setup_memory()
	elif id == "specchi":
		mode = "mirrors"
		_setup_mirrors()
	elif id == "lanterne":
		mode = "lanterne"
		_setup_lanterns()
	else:
		mode = "result"
		won = false
		info_message = "Questa prova non è disponibile."


func _setup_memory() -> void:
	card_faces.clear()
	for i in MEMORY_LABELS.size():
		card_faces.append(i)
		card_faces.append(i)
	card_faces.shuffle()
	revealed.resize(16)
	revealed.fill(false)
	matched.resize(16)
	matched.fill(false)
	cursor = 0
	first_pick = -1
	second_pick = -1
	reveal_timer = 0.0
	matched_pairs = 0
	moves = 0
	info_message = "Trova le otto coppie uguali."


func _setup_mirrors() -> void:
	mirror_states = [0, 0, 1, 0]
	mirror_selected = 0
	info_message = "Ruota i quattro specchi e porta il raggio fino alla stella."
	_trace_mirrors()


func _process(delta: float) -> void:
	t += delta
	queue_redraw()
	if mode == "result":
		if Input.is_action_just_pressed("conferma"):
			finished.emit(challenge_id, won)
			set_process(false)
		return
	if Input.is_action_just_pressed("annulla"):
		won = false
		mode = "result"
		info_message = "Prova interrotta. Potrai ritentare."
		return
	if mode == "soccer":
		_process_soccer(delta)
	elif mode == "memory":
		_process_memory(delta)
	elif mode == "mirrors":
		_process_mirrors()
	elif mode == "lanterne":
		_process_lantern(delta)


func _process_soccer(delta: float) -> void:
	kick_cooldown = maxf(kick_cooldown - delta, 0.0)
	keeper_pos = Vector2(552, 250 + sin(t * 2.45) * 55.0)
	if reset_wait > 0.0:
		reset_wait -= delta
		if reset_wait <= 0.0:
			ball_pos = Vector2(285, 250)
			ball_velocity = Vector2.ZERO
		return
	var direction: Vector2 = Input.get_vector("sinistra", "destra", "su", "giu")
	if direction != Vector2.ZERO:
		facing = direction.normalized()
		player_pos = (player_pos + direction * 185.0 * delta).clamp(Vector2(70, 125), Vector2(520, 375))
	if Input.is_action_just_pressed("conferma") and kick_cooldown <= 0.0:
		if player_pos.distance_to(ball_pos) <= 52.0 and ball_velocity.length() < 45.0:
			var aim: Vector2 = facing
			if aim.x < 0.25:
				aim = Vector2.RIGHT
			aim = Vector2(1.0, aim.y * 0.55).normalized()
			ball_velocity = aim * 340.0
			kick_cooldown = 0.45
			info_message = "Tiro! La porta è sulla destra."
			Game.sfx("ok")
		elif player_pos.distance_to(ball_pos) > 52.0:
			info_message = "Avvicinati alla palla per calciare."
	if ball_velocity.length() > 1.0:
		ball_pos += ball_velocity * delta
		ball_velocity = ball_velocity.move_toward(Vector2.ZERO, 72.0 * delta)
	# Il portiere si sposta lungo la porta e respinge i tiri che lo colpiscono.
	if ball_velocity.x > 0.0 and ball_pos.distance_to(keeper_pos) < 22.0:
		ball_velocity = Vector2(-absf(ball_velocity.x) * 0.58, (ball_pos.y - keeper_pos.y) * 2.2)
		Game.sfx("hit")
		info_message = "Parata! Raccogli di nuovo la palla."
	if ball_pos.x >= 592.0:
		if absf(ball_pos.y - 250.0) <= 70.0:
			goals += 1
			Game.sfx("win")
			info_message = "GOAL! %d su 3." % goals
			if goals >= 3:
				won = true
				mode = "result"
			else:
				reset_wait = 0.8
		else:
			info_message = "Fuori! La palla torna al centro."
			reset_wait = 0.8
	elif ball_pos.x < 48.0 or ball_pos.y < 105.0 or ball_pos.y > 395.0:
		ball_velocity = Vector2(-ball_velocity.x * 0.45, -ball_velocity.y * 0.45)
		ball_pos = ball_pos.clamp(Vector2(50, 107), Vector2(590, 393))
	if ball_velocity.length() < 18.0 and ball_pos.distance_to(Vector2(285, 250)) > 45.0:
		reset_wait = 0.65


func _process_memory(delta: float) -> void:
	if reveal_timer > 0.0:
		reveal_timer -= delta
		if reveal_timer <= 0.0 and first_pick >= 0 and second_pick >= 0:
			revealed[first_pick] = false
			revealed[second_pick] = false
			first_pick = -1
			second_pick = -1
		return
	if Input.is_action_just_pressed("sinistra"):
		var row_left: int = int(cursor / 4)
		var col_left: int = cursor % 4
		cursor = row_left * 4 + posmod(col_left - 1, 4)
		Game.sfx("move")
	elif Input.is_action_just_pressed("destra"):
		var row_right: int = int(cursor / 4)
		var col_right: int = cursor % 4
		cursor = row_right * 4 + posmod(col_right + 1, 4)
		Game.sfx("move")
	elif Input.is_action_just_pressed("su"):
		cursor = posmod(cursor - 4, 16)
		Game.sfx("move")
	elif Input.is_action_just_pressed("giu"):
		cursor = posmod(cursor + 4, 16)
		Game.sfx("move")
	elif Input.is_action_just_pressed("conferma"):
		_pick_memory_card()


func _process_mirrors() -> void:
	if Input.is_action_just_pressed("sinistra"):
		mirror_selected = posmod(mirror_selected - 1, MIRROR_POSITIONS.size())
		Game.sfx("move")
	elif Input.is_action_just_pressed("destra"):
		mirror_selected = posmod(mirror_selected + 1, MIRROR_POSITIONS.size())
		Game.sfx("move")
	elif Input.is_action_just_pressed("conferma"):
		mirror_states[mirror_selected] = 1 - mirror_states[mirror_selected]
		Game.sfx("ok")
		if _trace_mirrors():
			won = true
			mode = "result"
			info_message = "Il raggio raggiunge la Stella del Bosco!"
			Game.sfx("win")
		else:
			info_message = "Il raggio si perde nel buio. Prova un'altra rotazione."


func _trace_mirrors() -> bool:
	beam_cells.clear()
	var cell := Vector2i(0, 2)
	var direction := Vector2i(1, 0)
	var visited: Dictionary = {}
	for _step in 40:
		if cell.x < 0 or cell.x >= 5 or cell.y < 0 or cell.y >= 5:
			break
		var state_key: String = "%d:%d:%d:%d" % [cell.x, cell.y, direction.x, direction.y]
		if visited.has(state_key):
			break
		visited[state_key] = true
		beam_cells.append(cell)
		if cell == Vector2i(0, 0):
			return true
		var mirror_index: int = MIRROR_POSITIONS.find(cell)
		if mirror_index >= 0:
			if mirror_states[mirror_index] == 0:
				direction = Vector2i(-direction.y, -direction.x)
			else:
				direction = Vector2i(direction.y, direction.x)
		cell += direction
	return false


func _mirror_center(cell: Vector2i) -> Vector2:
	return MIRROR_ORIGIN + Vector2(float(cell.x) + 0.5, float(cell.y) + 0.5) * MIRROR_CELL_SIZE


func _pick_memory_card() -> void:
	if matched[cursor] or revealed[cursor]:
		return
	revealed[cursor] = true
	Game.sfx("ok")
	if first_pick < 0:
		first_pick = cursor
		return
	second_pick = cursor
	moves += 1
	if card_faces[first_pick] == card_faces[second_pick]:
		matched[first_pick] = true
		matched[second_pick] = true
		matched_pairs += 1
		first_pick = -1
		second_pick = -1
		Game.sfx("win")
		info_message = "Coppia trovata! %d/8." % matched_pairs
		if matched_pairs >= 8:
			won = true
			mode = "result"
	else:
		reveal_timer = 0.85
		info_message = "Non sono uguali: osserva e riprova."


func _draw() -> void:
	if mode == "soccer":
		_draw_soccer()
	elif mode == "memory":
		_draw_memory()
	elif mode == "mirrors":
		_draw_mirrors()
	elif mode == "lanterne":
		_draw_lantern()
	else:
		_draw_result()


func _draw_soccer() -> void:
	draw_rect(Rect2(0, 0, 640, 480), Color("071b18"))
	draw_rect(Rect2(42, 94, 556, 310), Color("1c593b"))
	draw_rect(Rect2(42, 94, 556, 310), Color("d8e9d8"), false, 3.0)
	draw_line(Vector2(320, 96), Vector2(320, 402), Color("d8e9d8"), 2.0)
	draw_arc(Vector2(320, 250), 48.0, 0, TAU, 40, Color("d8e9d8"), 2.0)
	draw_rect(Rect2(480, 170, 118, 160), Color("d8e9d8"), false, 2.0)
	draw_rect(Rect2(584, 207, 16, 86), Color("f0e6c8"), false, 4.0)
	# Portiere e porta.
	draw_rect(Rect2(538, keeper_pos.y - 18, 27, 36), Color("d8dce2"))
	draw_rect(Rect2(542, keeper_pos.y - 14, 19, 28), Color("53657a"))
	draw_circle(player_pos + Vector2(0, 9), 13, Color(0, 0, 0, 0.25))
	Game.hero(self, player_pos, "Nina", t * 9.0, 1.0)
	draw_circle(ball_pos, 9.0, Color("f5f0d8"))
	draw_circle(ball_pos + Vector2(-2, -2), 3.0, Color("31313c"))
	Game.box(self, Rect2(30, 18, 580, 58), Color("bde7c6"))
	Game.text(self, Vector2(48, 47), "CALCETTO DELLA PIAZZA", Color("ffe36b"), 22)
	Game.text(self, Vector2(500, 48), "%d / 3" % goals, Color.WHITE, 22)
	Game.text(self, Vector2(48, 430), info_message, Color.WHITE, 17)
	Game.text(self, Vector2(48, 458), "WASD: muovi   Z: calcia   X: esci", Color("c4c4c4"), 15)


func _draw_memory() -> void:
	draw_rect(Rect2(0, 0, 640, 480), Color("0c101c"))
	for i in 28:
		var p: Vector2 = Vector2(fposmod(i * 83.0, 640.0), fposmod(i * 47.0, 480.0))
		draw_circle(p, 1.5, Color(0.65, 0.78, 1.0, 0.45))
	Game.box(self, Rect2(30, 16, 580, 66), Color("8b81c3"))
	Game.text(self, Vector2(48, 44), "MEMORY DELLE STELLE", Color("ffe36b"), 24)
	Game.text(self, Vector2(48, 67), "Coppie: %d/8     Mosse: %d" % [matched_pairs, moves], Color.WHITE, 15)
	for i in 16:
		var col: int = i % 4
		var row: int = int(i / 4)
		var at: Vector2 = Vector2(96 + col * 112, 112 + row * 68)
		var rect: Rect2 = Rect2(at, Vector2(104, 60))
		var face_up: bool = revealed[i] or matched[i]
		var fill: Color = Color("263047")
		if matched[i]:
			fill = Color("254b42")
		elif face_up:
			fill = Color("e8e4f2")
		draw_rect(rect, fill)
		draw_rect(rect, Color("ffe36b") if i == cursor else Color("77819c"), false, 3.0 if i == cursor else 1.0)
		if face_up:
			var face_id: int = card_faces[i]
			var label: String = MEMORY_LABELS[face_id]
			var tint: Color = MEMORY_COLORS[face_id] if matched[i] else Color("273044")
			Game.text(self, at + Vector2(11, 37), label, tint, 18)
		else:
			Game.text(self, at + Vector2(44, 39), "?", Color("c5c8e8"), 26)
	Game.text(self, Vector2(42, 410), info_message, Color.WHITE, 17)
	Game.text(self, Vector2(42, 448), "Frecce/WASD: scegli   Z: gira la carta   X: esci", Color("b9b9c9"), 15)


func _draw_mirrors() -> void:
	draw_rect(Rect2(0, 0, 640, 480), Color("09131a"))
	for i in 36:
		var star := Vector2(fposmod(i * 83.0, 640.0), fposmod(i * 47.0, 480.0))
		draw_circle(star, 1.5, Color(0.65, 0.86, 0.88, 0.42))
	Game.box(self, Rect2(24, 15, 592, 58), Color("82b6a0"))
	Game.text(self, Vector2(43, 42), "I RIFLESSI DEL BOSCO", Color("ffe36b"), 24)
	Game.text(self, Vector2(43, 62), "Guida la luce dalla lucciola alla stella.", Color.WHITE, 15)
	for row in 5:
		for col in 5:
			var rect := Rect2(MIRROR_ORIGIN + Vector2(col, row) * MIRROR_CELL_SIZE, Vector2.ONE * MIRROR_CELL_SIZE)
			draw_rect(rect, Color("152b31") if (row + col) % 2 == 0 else Color("1b3439"))
			draw_rect(rect, Color("5d7c78"), false, 1.0)
	# Percorso calcolato: un tratto per ogni cella attraversata.
	var source := _mirror_center(Vector2i(0, 2)) - Vector2(MIRROR_CELL_SIZE * 0.72, 0)
	draw_line(source, _mirror_center(Vector2i(0, 2)), Color("ffe36b"), 4.0)
	for i in range(beam_cells.size() - 1):
		draw_line(_mirror_center(beam_cells[i]), _mirror_center(beam_cells[i + 1]), Color("ffe36b"), 4.0)
	draw_circle(source, 11.0 + sin(t * 7.0) * 2.0, Color(0.65, 1.0, 0.6, 0.25))
	draw_circle(source, 5.0, Color("a8ff91"))
	var target := _mirror_center(Vector2i(0, 0))
	for i in 4:
		var angle := TAU * float(i) / 4.0 + PI / 4.0
		draw_line(target, target + Vector2.from_angle(angle) * 17.0, Color("ffe36b"), 3.0)
	draw_circle(target, 7.0, Color("fff2a1"))
	for i in MIRROR_POSITIONS.size():
		var center := _mirror_center(MIRROR_POSITIONS[i])
		var selected := i == mirror_selected
		draw_circle(center, 20.0, Color("ffe36b", 0.17) if selected else Color("000000", 0.3))
		if mirror_states[i] == 0:
			draw_line(center + Vector2(-15, 15), center + Vector2(15, -15), Color("bdefff"), 7.0)
			draw_line(center + Vector2(-15, 15), center + Vector2(15, -15), Color.WHITE, 2.0)
		else:
			draw_line(center + Vector2(-15, -15), center + Vector2(15, 15), Color("bdefff"), 7.0)
			draw_line(center + Vector2(-15, -15), center + Vector2(15, 15), Color.WHITE, 2.0)
		draw_circle(center, 4.0, Color("e8f7ff"))
		if selected:
			draw_rect(Rect2(center - Vector2(25, 25), Vector2(50, 50)), Color("ffe36b"), false, 2.0)
		Game.text(self, center + Vector2(-4, 31), str(i + 1), Color("fff0c4"), 12)
	Game.text(self, Vector2(42, 405), info_message, Color("d8f4e3"), 16)
	Game.text(self, Vector2(42, 441), "←/→: scegli specchio   Z: ruota   X: esci", Color("b9c9c4"), 15)


func _draw_result() -> void:
	draw_rect(Rect2(0, 0, 640, 480), Color("070710"))
	for i in 36:
		var p: Vector2 = Vector2(fposmod(i * 79.0 + t * 3.0, 640.0), fposmod(i * 53.0, 480.0))
		draw_circle(p, 2.0, Color(0.7, 0.8, 1.0, 0.55))
	Game.box(self, Rect2(52, 140, 536, 190), Color("ffe36b") if won else Color("6b6680"))
	Game.text(self, Vector2(100, 196), "PROVA COMPLETATA!" if won else "PROVA NON COMPLETATA", Color("ffe36b") if won else Color("d2cddd"), 30)
	if won:
		Game.text(self, Vector2(100, 242), "La strada si apre. La tua vittoria è stata registrata.", Color.WHITE, 18)
	else:
		Game.text(self, Vector2(100, 242), info_message, Color.WHITE, 18)
	Game.text(self, Vector2(100, 292), "Premi Z per tornare all'esplorazione.", Color("b9b9c9"), 17)


func _setup_lanterns() -> void:
	lantern_seq = []
	lantern_round = 0
	lantern_step = 0
	lantern_cursor = 0
	lantern_phase = "wait"
	lantern_flash = -1
	lantern_flash_timer = 0.0
	lantern_timer = 0.9
	info_message = "Osserva la sequenza di lanterne, poi ripetila."


func _lantern_next_round() -> void:
	lantern_round += 1
	lantern_seq.append(randi() % 5)
	lantern_step = 0
	lantern_phase = "show"
	lantern_flash = -1
	lantern_flash_timer = 0.0
	lantern_timer = 1.2
	info_message = "Round %d di 5: guarda la sequenza." % lantern_round


func _process_lantern(delta: float) -> void:
	if lantern_flash_timer > 0.0:
		lantern_flash_timer -= delta
		if lantern_flash_timer <= 0.0:
			lantern_flash = -1
	if lantern_phase == "wait":
		lantern_timer -= delta
		if lantern_timer <= 0.0:
			if lantern_round >= 5:
				won = true
				mode = "result"
				info_message = "Tutte le lanterne brillano di nuovo!"
				Game.sfx("win")
			else:
				_lantern_next_round()
		return
	if lantern_phase == "show":
		if lantern_flash_timer > 0.0:
			return
		lantern_timer -= delta
		if lantern_timer <= 0.0:
			if lantern_step < lantern_seq.size():
				lantern_flash = int(lantern_seq[lantern_step])
				lantern_flash_timer = 0.45
				lantern_step += 1
				Game.sfx("move")
			else:
				lantern_step = 0
				lantern_phase = "input"
				info_message = "Ora tocca a te: seleziona con sinistra/destra e premi Z."
		return
	if Input.is_action_just_pressed("sinistra"):
		lantern_cursor = posmod(lantern_cursor - 1, 5)
		Game.sfx("move")
	elif Input.is_action_just_pressed("destra"):
		lantern_cursor = posmod(lantern_cursor + 1, 5)
		Game.sfx("move")
	elif Input.is_action_just_pressed("conferma"):
		Game.sfx("ok")
		if lantern_cursor == int(lantern_seq[lantern_step]):
			lantern_flash = lantern_cursor
			lantern_flash_timer = 0.3
			lantern_step += 1
			if lantern_step >= lantern_seq.size():
				lantern_phase = "wait"
				lantern_timer = 1.0
				info_message = "Sequenza completa! Preparati al round successivo..."
			else:
				info_message = "Giusto! Ancora %d." % (lantern_seq.size() - lantern_step)
		else:
			lantern_phase = "show"
			lantern_step = 0
			lantern_timer = 1.2
			info_message = "Lanterna sbagliata: riguarda la sequenza."


func _draw_lantern() -> void:
	draw_rect(Rect2(0, 0, 640, 480), Color("0b0a16"))
	for i in 36:
		var p: Vector2 = Vector2(fposmod(i * 71.0, 640.0), fposmod(i * 43.0, 480.0))
		draw_circle(p, 1.5, Color(0.6, 0.6, 0.9, 0.35))
	Game.box(self, Rect2(24, 15, 592, 58), Color("7d86b8"))
	Game.text(self, Vector2(43, 42), "LE LANTERNE DEL PROFONDO", Color("ffe36b"), 24)
	Game.text(self, Vector2(43, 62), "Memorizza la sequenza e ripetila.", Color.WHITE, 15)
	for i in 5:
		var center := Vector2(140 + i * 90.0, 235)
		var lit := lantern_flash == i or (lantern_phase == "input" and lantern_cursor == i and int(t * 3.0) % 2 == 0)
		draw_circle(center + Vector2(0, 6), 26.0, Color(0, 0, 0, 0.3))
		draw_circle(center, 22.0, Color("ffe36b") if lantern_flash == i else Color("3a3a55"))
		if lit and lantern_flash != i:
			draw_circle(center, 22.0, Color(1.0, 0.9, 0.4, 0.25))
		draw_rect(Rect2(center - Vector2(6, 46), Vector2(12, 24)), Color("5a4a33"))
		draw_line(center + Vector2(0, -46), center + Vector2(0, -70), Color("8d8d9e"), 3.0)
		if lantern_phase == "input" and lantern_cursor == i:
			draw_circle(center + Vector2(0, -84), 6.0 + sin(t * 6.0) * 2.0, Color("ffe36b"))
		Game.text(self, center + Vector2(-4, 40), str(i + 1), Color("fff0c4"), 13)
	Game.text(self, Vector2(42, 405), info_message, Color("e0e0f4"), 16)
	Game.text(self, Vector2(42, 441), "Sinistra/Destra: scegli lanterna   Z: accendi   X: interrompi", Color("9a9ab5"), 14)
