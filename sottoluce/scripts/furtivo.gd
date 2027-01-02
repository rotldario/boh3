extends Node2D
## Il magazzino sorvegliato: arriva al forziere senza farti vedere.

signal closed

const WALLS := [Rect2(130, 70, 24, 200), Rect2(260, 200, 24, 210), Rect2(390, 70, 24, 200), Rect2(500, 200, 24, 210)]
## [inizio, fine, velocità]
const GUARDS := [
	[Vector2(205, 100), Vector2(205, 370), 60.0],
	[Vector2(335, 370), Vector2(335, 100), 72.0],
	[Vector2(460, 100), Vector2(460, 370), 66.0],
	[Vector2(575, 330), Vector2(575, 150), 45.0],
]
const START := Vector2(55, 380)
const GOAL := Vector2(585, 95)
const RANGE := 85.0
const HALF_ANGLE := 0.5

var solved := false
var pos := START
var clock := 0.0
var alert := 0.0
var caught := 0
var armed := false


## Posizione e direzione di una guardia a un dato istante (va e torna).
func guard(i: int, at: float) -> Array:
	var g: Array = GUARDS[i]
	var length: float = g[0].distance_to(g[1])
	var s := fmod(at * g[2], length * 2.0)
	var back := s > length
	var p: Vector2 = g[0].lerp(g[1], (length * 2.0 - s if back else s) / length)
	return [p, g[0].direction_to(g[1]) * (-1.0 if back else 1.0)]


func sees(i: int, at: float, target: Vector2) -> bool:
	var g := guard(i, at)
	var from: Vector2 = g[0]
	var to := target - from
	if to.length() < 16.0:
		return true
	if to.length() > RANGE or absf(Vector2(g[1]).angle_to(to)) > HALF_ANGLE:
		return false
	var steps := int(to.length() / 6.0)
	for k in range(1, steps):
		var q := from + to * (float(k) / steps)
		if WALLS.any(func(w): return w.has_point(q)):
			return false
	return true


func blocked(p: Vector2) -> bool:
	var body := Rect2(p - Vector2(8, 8), Vector2(16, 16))
	return not Rect2(30, 70, 580, 340).encloses(body) or WALLS.any(func(w): return w.intersects(body))


func _process(delta: float) -> void:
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
	clock += delta
	var move := Input.get_vector("sinistra", "destra", "su", "giu") * 115.0 * delta
	if not blocked(pos + Vector2(move.x, 0)):
		pos.x += move.x
	if not blocked(pos + Vector2(0, move.y)):
		pos.y += move.y
	var seen: bool = range(GUARDS.size()).any(func(i): return sees(i, clock, pos))
	alert = clampf(alert + delta * (1.0 if seen else -1.5), 0.0, 0.3)
	if alert >= 0.3:
		alert = 0.0
		pos = START
		caught += 1
		Game.sfx("hurt")
	if pos.distance_to(GOAL) < 18.0:
		solved = true
		Game.sfx("win")


func _draw() -> void:
	draw_rect(Rect2(0, 0, 640, 480), Color("07070f"))
	draw_rect(Rect2(30, 70, 580, 340), Color("23202e"))
	for i in GUARDS.size():
		var g := guard(i, clock)
		var from: Vector2 = g[0]
		var points := PackedVector2Array([from])
		for k in 11:
			var ray := Vector2(g[1]).rotated(lerpf(-HALF_ANGLE, HALF_ANGLE, k / 10.0))
			var reach := 4.0
			while reach < RANGE and not WALLS.any(func(w): return w.has_point(from + ray * reach)):
				reach += 5.0
			points.append(from + ray * reach)
		draw_colored_polygon(points, Color(1, 0.85, 0.3, 0.22))
	for w in WALLS:
		draw_rect(w, Color("6d6488"))
	draw_rect(Rect2(GOAL - Vector2(14, 10), Vector2(28, 20)), Color("8a5a2b"))
	draw_rect(Rect2(GOAL - Vector2(3, 5), Vector2(6, 8)), Color("ffd34d"))
	for i in GUARDS.size():
		var g := guard(i, clock)
		draw_circle(g[0], 11, Color("c0304a"))
		draw_circle(Vector2(g[0]) + Vector2(g[1]) * 6.0, 4, Color.WHITE)
	Game.hero(self, pos + Vector2(0, 10), "Nina", 0.0, 0.7)
	if alert > 0.0:
		Game.text(self, pos + Vector2(-4, -24), "!", Color("ff5566"), 28)
	Game.text(self, Vector2(30, 44), "IL MAGAZZINO SORVEGLIATO", Color("ffd34d"), 22)
	Game.text(self, Vector2(30, 440), "Arriva al forziere evitando i coni di luce.   Scoperto: %d    X: esci" % caught, Color.GRAY, 15)
	if solved:
		Game.box(self, Rect2(150, 200, 340, 70), Color("ffd34d"))
		Game.text(self, Vector2(182, 243), "Forziere aperto!  Premi Z", Color("ffd34d"), 20)
