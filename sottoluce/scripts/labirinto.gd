extends Node2D
## Labirinto al buio: tre piani sempre diversi, una chiave, scintille e un'Ombra.

signal closed

const SIZES := [Vector2i(13, 9), Vector2i(17, 11), Vector2i(19, 13)]
const DIRS := [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]
const KEYS := ["sinistra", "destra", "su", "giu"]
const TILE := 30.0

var solved := false
var level := 0
var size := Vector2i.ZERO
var free := {} # caselle percorribili
var seen := {}
var pos := Vector2i.ONE
var key_at := Vector2i.ONE
var exit_at := Vector2i.ONE
var sparks: Array = []
var found := 0
var has_key := false
var shadow := Vector2i.ONE
var shadow_wait := 0.0
var step_wait := 0.0
var held := -1
var note := ""
var armed := false
var t := 0.0


func _ready() -> void:
	_build()


func _build() -> void:
	size = SIZES[level]
	free = {Vector2i.ONE: true}
	# Scavo in profondità: ogni casella è raggiungibile.
	var stack: Array[Vector2i] = [Vector2i.ONE]
	while not stack.is_empty():
		var c: Vector2i = stack.back()
		var next: Array[Vector2i] = []
		for d in DIRS:
			var q: Vector2i = c + d * 2
			if q.x > 0 and q.y > 0 and q.x < size.x - 1 and q.y < size.y - 1 and not free.has(q):
				next.append(q)
		if next.is_empty():
			stack.pop_back()
			continue
		var n: Vector2i = next.pick_random()
		free[(c + n) / 2] = true
		free[n] = true
		stack.append(n)
	# Qualche scorciatoia, per poter aggirare l'Ombra.
	for i in level * 5:
		var c := Vector2i(randi_range(1, size.x - 2), randi_range(1, size.y - 2))
		if (c.x + c.y) % 2 == 1:
			free[c] = true
	exit_at = size - Vector2i(2, 2)
	var rooms: Array = free.keys().filter(func(c): return c.x % 2 == 1 and c.y % 2 == 1 and c != Vector2i.ONE and c != exit_at)
	rooms.shuffle()
	# La chiave sta in una delle caselle più lontane dall'ingresso.
	var dist := _distances(Vector2i.ONE)
	rooms.sort_custom(func(a, b): return dist[a] > dist[b])
	key_at = rooms.pop_front()
	rooms.shuffle()
	sparks = rooms.slice(0, 3)
	has_key = false
	seen = {}
	_restart()
	note = "Piano %d di 3: trova la chiave, poi l'uscita." % (level + 1)


func _restart() -> void:
	pos = Vector2i.ONE
	shadow = exit_at
	shadow_wait = 7.0
	_look()


func _distances(from: Vector2i) -> Dictionary:
	var dist := {from: 0}
	var open: Array[Vector2i] = [from]
	var head := 0
	while head < open.size():
		var c := open[head]
		head += 1
		for d in DIRS:
			var q: Vector2i = c + d
			if free.has(q) and not dist.has(q):
				dist[q] = dist[c] + 1
				open.append(q)
	return dist


func _look() -> void:
	for y in range(-3, 4):
		for x in range(-3, 4):
			if Vector2(x, y).length() <= 3.3:
				seen[pos + Vector2i(x, y)] = true


func _walk(d: Vector2i) -> void:
	if not free.has(pos + d):
		return
	pos += d
	_look()
	if pos == key_at and not has_key:
		has_key = true
		note = "Hai la chiave! Ora cerca la porta."
		Game.sfx("ok")
	if pos in sparks:
		sparks.erase(pos)
		found += 1
		Game.sfx("graze")
	if pos == exit_at:
		if not has_key:
			note = "La porta è chiusa: serve la chiave."
		else:
			Game.sfx("win")
			if level == 2:
				solved = true
			else:
				level += 1
				_build()


func _process(delta: float) -> void:
	t += delta
	queue_redraw()
	if not armed:
		armed = true
		return
	if Input.is_action_just_pressed("annulla") or (solved and Input.is_action_just_pressed("conferma")):
		set_process(false)
		closed.emit()
		return
	if solved:
		return
	# Tenendo premuta una freccia si cammina con passo regolare.
	var now := -1
	for i in 4:
		if Input.is_action_pressed(KEYS[i]):
			now = i
		if Input.is_action_just_pressed(KEYS[i]):
			held = -1
			now = i
			break
	step_wait -= delta
	if now >= 0 and (now != held or step_wait <= 0.0):
		step_wait = 0.22 if now != held else 0.11
		_walk(DIRS[now])
	held = now
	if level > 0:
		shadow_wait -= delta
		if shadow_wait <= 0.0:
			shadow_wait = 0.46 if level == 1 else 0.38
			var dist := _distances(pos)
			for d in DIRS:
				if free.has(shadow + d) and dist[shadow + d] < dist[shadow]:
					shadow += d
					break
		if shadow == pos:
			note = "L'Ombra ti ha preso! Torni all'ingresso."
			Game.sfx("hurt")
			_restart()


func _draw() -> void:
	draw_rect(Rect2(0, 0, 640, 480), Color("05040a"))
	var origin := Vector2(320.0 - size.x * TILE / 2.0, 58.0 + (390.0 - size.y * TILE) / 2.0)
	for y in size.y:
		for x in size.x:
			var c := Vector2i(x, y)
			if not seen.has(c):
				continue
			var near := Vector2(c - pos).length()
			var light := clampf(1.35 - near / 5.0, 0.45, 1.0)
			var col := Color("8a78b0") if free.has(c) else Color("241e3c")
			draw_rect(Rect2(origin + Vector2(c) * TILE, Vector2(TILE, TILE)), col.darkened(1.0 - light))
			if not free.has(c):
				draw_rect(Rect2(origin + Vector2(c) * TILE, Vector2(TILE, 5)), Color("3d3260").darkened(1.0 - light))
	var half := Vector2(TILE, TILE) / 2.0
	if seen.has(key_at) and not has_key:
		var p := origin + Vector2(key_at) * TILE + half
		draw_arc(p - Vector2(5, 0), 5, 0, TAU, 12, Color("ffd34d"), 3.0)
		draw_line(p, p + Vector2(11, 0), Color("ffd34d"), 3.0)
		draw_line(p + Vector2(8, 0), p + Vector2(8, 6), Color("ffd34d"), 3.0)
	if seen.has(exit_at):
		var r := Rect2(origin + Vector2(exit_at) * TILE + Vector2(5, 2), Vector2(20, 26))
		draw_rect(r, Color("7dff9a") if has_key else Color("8a2533"))
		draw_circle(r.get_center() + Vector2(5, 0), 2, Color.BLACK)
	for s in sparks:
		if seen.has(s):
			draw_circle(origin + Vector2(s) * TILE + half, 4.0 + sin(t * 6.0), Color("8cecff"))
	if level > 0 and shadow_wait < 7.0 and Vector2(shadow - pos).length() <= 5.0:
		var p := origin + Vector2(shadow) * TILE + half
		draw_circle(p, 13.0 + sin(t * 8.0), Color("2a0f3f"))
		draw_circle(p + Vector2(-4, -2), 2.5, Color("ff5566"))
		draw_circle(p + Vector2(4, -2), 2.5, Color("ff5566"))
	var me := origin + Vector2(pos) * TILE
	draw_circle(me + half, TILE * 1.4, Color(1, 0.83, 0.3, 0.08))
	Game.hero(self, me + Vector2(TILE / 2.0, TILE - 1.0), "Nina", 0.0, 0.65)
	Game.text(self, Vector2(24, 38), note, Color("ffd34d"), 18)
	Game.text(self, Vector2(24, 466), "Scintille: %d    Chiave: %s    Frecce: muovi    X: esci" % [found, "sì" if has_key else "no"], Color.GRAY, 15)
	if solved:
		Game.box(self, Rect2(140, 200, 360, 70), Color("ffd34d"))
		Game.text(self, Vector2(170, 243), "Labirinto superato!  Premi Z", Color("ffd34d"), 20)
