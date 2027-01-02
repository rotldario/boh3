extends Node2D
## Cinque enigmi a griglia: luci, tubi, ghiaccio, casse e tassello mancante.

signal closed

const TITLES := ["Le finestre addormentate", "Il canale di linfa", "La biblioteca ghiacciata", "Le casse di stoppini", "La fiamma spezzata"]
const HELP := [
	"Frecce: scegli   Z: inverte la finestra e le vicine. Accendile tutte.",
	"Frecce: scegli   Z: ruota il tubo. Porta la linfa fino alla lanterna.",
	"Frecce: scivola fino a un ostacolo. Fermati sulla stella.",
	"Frecce: muovi e spingi. Metti le tre casse sui segni.",
	"Frecce: fai scorrere un tassello nel buco. Ordina da 1 a 8.",
]
const ICE := ["##########", "#S  #   ##", "# # #    #", "#  #   # #", "# ##     #", "#       ##", "#     # G#", "##########"]
const SOKO := ["########", "#. #  .#", "#  $   #", "# #$## #", "#   $@ #", "#  .#  #", "########"]
# Lati dei tubi: 1 nord, 2 est, 4 sud, 8 ovest.
const PIPES := [6, 10, 12, 10, 9, 5, 5, 6, 3, 5, 3, 9]

var kind := 0
var solved := false
var cur := Vector2i.ZERO
var cells: Array = []
var pos := Vector2i.ZERO
var crates: Array = []
var moves := 0
var armed := false
var t := 0.0


func _ready() -> void:
	_reset()


func _reset() -> void:
	cur = Vector2i.ZERO
	moves = 0
	match kind:
		0:
			cells = [true, true, true, true, true, true, true, true, true]
			for i in [0, 4, 8, 5]:
				_toggle(Vector2i(i % 3, i / 3))
		1:
			cells = PIPES.duplicate()
			var turns := [1, 2, 1, 3, 1, 1, 2, 3, 1, 1, 2, 1]
			for i in 12:
				for k in turns[i]:
					cells[i] = _rotate(cells[i])
		2:
			pos = _find(ICE, "S")
		3:
			pos = _find(SOKO, "@")
			crates.clear()
			for y in SOKO.size():
				for x in SOKO[y].length():
					if SOKO[y][x] == "$":
						crates.append(Vector2i(x, y))
		4:
			# Mescolata con mosse valide, quindi sempre risolvibile.
			cells = [1, 2, 3, 4, 5, 6, 7, 8, 0]
			var rng := RandomNumberGenerator.new()
			rng.seed = 77
			for i in 60:
				_slide([Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN][rng.randi() % 4])
			moves = 0


func _find(map: Array, ch: String) -> Vector2i:
	for y in map.size():
		var x: int = map[y].find(ch)
		if x >= 0:
			return Vector2i(x, y)
	return Vector2i.ONE


func _toggle(c: Vector2i) -> void:
	for d in [Vector2i.ZERO, Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
		var q: Vector2i = c + d
		if q.x >= 0 and q.x < 3 and q.y >= 0 and q.y < 3:
			var i := q.y * 3 + q.x
			cells[i] = not cells[i]


func _rotate(m: int) -> int:
	return ((m << 1) | (m >> 3)) & 15


## Tubi raggiunti dalla linfa, che entra da ovest nella seconda riga.
func _flow() -> Dictionary:
	var seen := {}
	var open: Array = []
	if cells[4] & 8:
		open.append(4)
	while not open.is_empty():
		var i: int = open.pop_back()
		if seen.has(i):
			continue
		seen[i] = true
		for side in [[1, -4, 4], [2, 1, 8], [4, 4, 1], [8, -1, 2]]:
			var j: int = i + side[1]
			if (cells[i] & side[0]) == 0 or j < 0 or j >= 12:
				continue
			if absi(side[1]) == 1 and j / 4 != i / 4:
				continue
			if cells[j] & side[2]:
				open.append(j)
	return seen


func _slide(d: Vector2i) -> void:
	var hole: int = cells.find(0)
	var from := Vector2i(hole % 3, hole / 3) - d
	if from.x < 0 or from.x > 2 or from.y < 0 or from.y > 2:
		return
	cells[hole] = cells[from.y * 3 + from.x]
	cells[from.y * 3 + from.x] = 0
	moves += 1


func _wall(map: Array, c: Vector2i) -> bool:
	return map[c.y][c.x] == "#"


func _move(d: Vector2i) -> void:
	match kind:
		0:
			cur = Vector2i(posmod(cur.x + d.x, 3), posmod(cur.y + d.y, 3))
		1:
			cur = Vector2i(posmod(cur.x + d.x, 4), posmod(cur.y + d.y, 3))
		2:
			var goal := _find(ICE, "G")
			var start := pos
			while not _wall(ICE, pos + d):
				pos += d
				if pos == goal:
					break
			if pos != start:
				moves += 1
		3:
			var next := pos + d
			if _wall(SOKO, next):
				return
			var i := crates.find(next)
			if i >= 0:
				if _wall(SOKO, next + d) or crates.has(next + d):
					return
				crates[i] = next + d
			pos = next
			moves += 1
		4:
			_slide(d)


func _press() -> void:
	if kind == 0:
		_toggle(cur)
		moves += 1
	elif kind == 1:
		var i := cur.y * 4 + cur.x
		cells[i] = _rotate(cells[i])
		moves += 1


func _is_solved() -> bool:
	match kind:
		0:
			return not cells.has(false)
		1:
			return _flow().has(7) and (cells[7] & 2) != 0
		2:
			return pos == _find(ICE, "G")
		3:
			return crates.all(func(c): return SOKO[c.y][c.x] == ".")
		_:
			return cells == [1, 2, 3, 4, 5, 6, 7, 8, 0]


func _process(delta: float) -> void:
	t += delta
	queue_redraw()
	# Il tasto che ha aperto l'enigma non deve agire anche dentro.
	if not armed:
		armed = true
		return
	var ok := Input.is_action_just_pressed("conferma")
	if Input.is_action_just_pressed("annulla") or (solved and ok):
		closed.emit()
		set_process(false)
		return
	if solved:
		return
	if Input.is_action_just_pressed("menu"):
		_reset()
		Game.sfx("move")
		return
	for dir in [["sinistra", Vector2i.LEFT], ["destra", Vector2i.RIGHT], ["su", Vector2i.UP], ["giu", Vector2i.DOWN]]:
		if Input.is_action_just_pressed(dir[0]):
			_move(dir[1])
			Game.sfx("move")
	if ok:
		_press()
		Game.sfx("blip")
	if _is_solved():
		solved = true
		Game.sfx("win")


func _draw() -> void:
	draw_rect(Rect2(0, 0, 640, 480), Color("0b0918"))
	Game.text(self, Vector2(30, 46), TITLES[kind], Color("ffd34d"), 24)
	Game.text(self, Vector2(30, 76), HELP[kind], Color.WHITE, 15)
	match kind:
		0:
			for i in 9:
				var r := Rect2(200 + (i % 3) * 82, 110 + (i / 3) * 82, 74, 74)
				draw_rect(r, Color("ffd34d") if cells[i] else Color("23233a"))
				draw_line(r.get_center() - Vector2(37, 0), r.get_center() + Vector2(37, 0), Color("0b0918"), 4.0)
				draw_line(r.get_center() - Vector2(0, 37), r.get_center() + Vector2(0, 37), Color("0b0918"), 4.0)
				if i == cur.y * 3 + cur.x:
					draw_rect(r.grow(3), Color.WHITE, false, 3.0)
		1:
			var flow := _flow()
			draw_line(Vector2(130, 233), Vector2(160, 233), Color("4fe0a0"), 14.0)
			for i in 12:
				var r := Rect2(160 + (i % 4) * 80, 113 + (i / 4) * 80, 80, 80)
				draw_rect(r.grow(-2), Color("1c1a30"))
				var c := r.get_center()
				var col := Color("4fe0a0") if flow.has(i) else Color("6d7788")
				for side in [[1, Vector2(0, -40)], [2, Vector2(40, 0)], [4, Vector2(0, 40)], [8, Vector2(-40, 0)]]:
					if cells[i] & side[0]:
						draw_line(c, c + side[1], col, 14.0)
				draw_circle(c, 9, col)
				if i == cur.y * 4 + cur.x:
					draw_rect(r.grow(-1), Color.WHITE, false, 3.0)
			var lit: bool = flow.has(7) and (cells[7] & 2) != 0
			draw_line(Vector2(480, 233), Vector2(505, 233), Color("4fe0a0") if lit else Color("6d7788"), 14.0)
			draw_circle(Vector2(522, 233), 18, Color("ffd34d") if lit else Color("3a3a55"))
		2, 3:
			var map: Array = ICE if kind == 2 else SOKO
			var size := 38.0 if kind == 2 else 42.0
			var origin := Vector2(320 - map[0].length() * size / 2.0, 96)
			for y in map.size():
				for x in map[y].length():
					var r := Rect2(origin + Vector2(x, y) * size, Vector2(size, size))
					var floor_col := Color("bfe6ff") if kind == 2 else Color("3a2a20")
					draw_rect(r.grow(-1), Color("33415e") if map[y][x] == "#" else floor_col)
					if map[y][x] == "G" or map[y][x] == ".":
						draw_circle(r.get_center(), 9, Color("ff9a2a"))
						draw_circle(r.get_center(), 4, Color("ffe36b"))
			if kind == 3:
				for c in crates:
					var r := Rect2(origin + Vector2(c) * size, Vector2(size, size)).grow(-4)
					draw_rect(r, Color("7dff9a") if SOKO[c.y][c.x] == "." else Color("b07a45"))
					draw_line(r.position, r.end, Color("5c3a28"), 3.0)
					draw_rect(r, Color("5c3a28"), false, 3.0)
			Game.hero(self, origin + (Vector2(pos) + Vector2(0.5, 0.95)) * size, "Nina", 0.0, 0.85)
		4:
			for i in 9:
				if cells[i] == 0:
					continue
				var r := Rect2(200 + (i % 3) * 82, 110 + (i / 3) * 82, 78, 78)
				var ok: bool = cells[i] == i + 1
				draw_rect(r, Color("8a3a1a") if ok else Color("4a2a5a"))
				draw_rect(r, Color("ffd34d"), false, 3.0)
				Game.text(self, r.position + Vector2(28, 50), str(cells[i]), Color.WHITE, 30)
	Game.text(self, Vector2(30, 440), "Mosse: %d    C: ricomincia    X: esci" % moves, Color.GRAY, 17)
	if solved:
		Game.box(self, Rect2(150, 200, 340, 70), Color("ffd34d"))
		Game.text(self, Vector2(182, 243), "Enigma risolto!  Premi Z", Color("ffd34d"), 22)
