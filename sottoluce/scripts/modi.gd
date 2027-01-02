extends RefCounted
## Cinque modi di schivare, ognuno con regole proprie.

const HELP := {
	"filo": "FILO: SU e GIÙ saltano tra i fili, ai lati ci scorri sopra.",
	"volo": "VOLO: Z o SU per battere le ali. Passa tra le colonne.",
	"cannone": "CANNONE: muoviti ai lati e spara con Z. Non far cadere i ceppi!",
	"ritmo": "RITMO: premi la freccia da cui arriva la nota quando tocca il cerchio.",
	"specchio": "SPECCHIO: due luci, una si muove al contrario. Salvale entrambe.",
}
const DIRS := [Vector2.LEFT, Vector2.RIGHT, Vector2.UP, Vector2.DOWN]
const KEYS := ["sinistra", "destra", "su", "giu"]

var b: Node2D
var mode := ""
var objs: Array = []
var shots: Array = []
var wait := 0.5
var cool := 0.0
var line := 1
var vy := 0.0
var hard := 1.0


func _init(battle: Node2D, name: String) -> void:
	b = battle
	mode = name
	hard = 1.0 + minf(b.turn, 6) * 0.04
	var a: Rect2 = b.ARENA
	b.soul = a.get_center()
	if mode == "cannone":
		b.soul.y = a.end.y - 14.0
	elif mode == "volo":
		b.soul.x = a.position.x + 45.0
		wait = 0.9


func _line_y(i: int) -> float:
	return b.ARENA.get_center().y + (i - 1) * 45.0


func update(delta: float) -> void:
	var a: Rect2 = b.ARENA
	wait -= delta
	cool -= delta
	var late: bool = b.timer < 1.4
	var x_axis := Input.get_axis("sinistra", "destra")
	match mode:
		"filo":
			if Input.is_action_just_pressed("su"):
				line = maxi(line - 1, 0)
			if Input.is_action_just_pressed("giu"):
				line = mini(line + 1, 2)
			b.soul.x = clampf(b.soul.x + x_axis * 135.0 * delta, a.position.x + 10, a.end.x - 10)
			b.soul.y = move_toward(b.soul.y, _line_y(line), 520.0 * delta)
			if wait <= 0.0 and not late:
				wait = 0.52 / hard
				var side := -1.0 if randf() < 0.5 else 1.0
				var row := randi() % 3
				objs.append({"p": Vector2(a.get_center().x + side * 115.0, _line_y(row)), "v": -side * randf_range(80.0, 125.0) * hard})
			for o in objs:
				o.p.x += o.v * delta
				if o.p.distance_to(b.soul) < 13.0 and b.invuln <= 0.0:
					b._hurt()
			objs = objs.filter(func(o): return absf(o.p.x - a.get_center().x) < 125.0)
		"volo":
			if Input.is_action_just_pressed("su") or Input.is_action_just_pressed("conferma"):
				vy = -165.0
				Game.sfx("blip")
			vy += 470.0 * delta
			b.soul.y = clampf(b.soul.y + vy * delta, a.position.y + 8, a.end.y - 8)
			if b.soul.y >= a.end.y - 8 or b.soul.y <= a.position.y + 8:
				vy = 0.0
			if wait <= 0.0 and not late:
				wait = 1.55
				objs.append({"x": a.end.x + 8.0, "gap": randf_range(a.position.y + 45, a.end.y - 45), "done": false})
			for o in objs:
				o.x -= 78.0 * hard * delta
				if absf(o.x - b.soul.x) < 14.0 and absf(b.soul.y - o.gap) > 29.0 and b.invuln <= 0.0:
					b._hurt()
				if not o.done and o.x < b.soul.x:
					o.done = true
					b.tp = minf(b.tp + 4.0, 100.0)
			objs = objs.filter(func(o): return o.x > a.position.x - 10)
		"cannone":
			b.soul.x = clampf(b.soul.x + x_axis * 150.0 * delta, a.position.x + 10, a.end.x - 10)
			if Input.is_action_pressed("conferma") and cool <= 0.0:
				cool = 0.24
				shots.append(b.soul + Vector2(0, -10))
				Game.sfx("blip")
			if wait <= 0.0 and not late:
				wait = 0.75 / hard
				var big := randf() < 0.3
				objs.append({"p": Vector2(randf_range(a.position.x + 14, a.end.x - 14), a.position.y + 8), "hp": 3 if big else 1, "v": 30.0 if big else randf_range(45.0, 65.0)})
			for i in shots.size():
				shots[i].y -= 270.0 * delta
			for o in objs:
				o.p.y += o.v * hard * delta
				for i in range(shots.size() - 1, -1, -1):
					if shots[i].distance_to(o.p) < 13.0:
						shots.remove_at(i)
						o.hp -= 1
						if o.hp == 0:
							b.tp = minf(b.tp + 2.0, 100.0)
							Game.sfx("graze")
				if o.hp > 0 and (o.p.distance_to(b.soul) < 14.0 or o.p.y > a.end.y - 6):
					o.hp = 0
					if b.invuln <= 0.0:
						b._hurt()
			objs = objs.filter(func(o): return o.hp > 0)
			shots = shots.filter(func(s): return s.y > a.position.y)
		"ritmo":
			var c := a.get_center()
			b.soul = c
			if wait <= 0.0 and not late:
				wait = 0.62 / hard
				var d := randi() % 4
				objs.append({"dir": d, "dist": 95.0, "dead": false})
			for o in objs:
				o.dist -= 72.0 * hard * delta
			for i in 4:
				if Input.is_action_just_pressed(KEYS[i]):
					for o in objs:
						if o.dir == i and not o.dead and absf(o.dist - 26.0) < 13.0:
							o.dead = true
							b.tp = minf(b.tp + 3.0, 100.0)
							Game.sfx("graze")
							break
			for o in objs:
				if not o.dead and o.dist < 9.0:
					o.dead = true
					b.invuln = 0.0
					b._hurt()
			objs = objs.filter(func(o): return not o.dead)
		"specchio":
			var half := a.size.x / 2.0
			var move := Input.get_vector("sinistra", "destra", "su", "giu")
			b.soul = (b.soul + move * 110.0 * delta).clamp(Vector2(a.position.x + 8, a.position.y + 8), Vector2(a.position.x + half - 8, a.end.y - 8))
			# All'inizio la luce parte dal centro: la riporto nella sua metà.
			var twin := _twin()
			if wait <= 0.0 and not late:
				wait = 0.42 / hard
				var right := randf() < 0.5
				var x := randf_range(8.0, half - 8.0) + (half if right else 0.0)
				objs.append({"p": Vector2(a.position.x + x, a.position.y - 10), "v": randf_range(68.0, 98.0) * hard})
			for o in objs:
				o.p.y += o.v * delta
				if (o.p.distance_to(b.soul) < 11.0 or o.p.distance_to(twin) < 11.0) and b.invuln <= 0.0:
					b._hurt()
			objs = objs.filter(func(o): return o.p.y < a.end.y + 10)


func _twin() -> Vector2:
	return Vector2(2.0 * b.ARENA.get_center().x - b.soul.x, b.soul.y)


func draw() -> void:
	var a: Rect2 = b.ARENA
	var c := a.get_center()
	var flick: bool = b.invuln > 0.0 and fmod(b.t, 0.2) >= 0.1
	match mode:
		"filo":
			for i in 3:
				b.draw_line(Vector2(a.position.x + 6, _line_y(i)), Vector2(a.end.x - 6, _line_y(i)), Color("d05ac0"), 2.0)
			for o in objs:
				# Forbici che scorrono sul filo.
				var open := 4.0 + absf(sin(b.t * 14.0 + o.p.y)) * 4.0
				var d := signf(o.v)
				b.draw_line(o.p + Vector2(-6 * d, -4), o.p + Vector2(11 * d, open - 4), Color("e8eef5"), 3.0)
				b.draw_line(o.p + Vector2(-6 * d, 4), o.p + Vector2(11 * d, 4 - open), Color("e8eef5"), 3.0)
				for y in [-5.0, 5.0]:
					b.draw_arc(o.p + Vector2(-9 * d, y), 4.0, 0, TAU, 10, Color("ff9a2a"), 2.0)
		"volo":
			for o in objs:
				if o.x < a.position.x + 6 or o.x > a.end.x - 6:
					continue
				b.draw_rect(Rect2(o.x - 8, a.position.y + 2, 16, o.gap - 34 - a.position.y), Color("b07a45"))
				b.draw_rect(Rect2(o.x - 8, o.gap + 34, 16, a.end.y - 2 - o.gap - 34), Color("b07a45"))
			if not flick:
				var flap := -7.0 if vy < 0.0 else 3.0
				for d in [-1.0, 1.0]:
					b.draw_line(b.soul, b.soul + Vector2(d * 14, flap), Color.WHITE, 3.0)
		"cannone":
			for o in objs:
				var r := 11.0 if o.hp > 1 else 8.0
				b.draw_rect(Rect2(o.p - Vector2(r, r), Vector2(r, r) * 2.0), Color("9a6a45"))
				b.draw_rect(Rect2(o.p - Vector2(r, r), Vector2(r, r) * 2.0), Color("ffb347"), false, 2.0)
				if o.hp > 1:
					Game.text(b, o.p + Vector2(-3, 5), str(o.hp), Color.WHITE, 13)
			for s in shots:
				b.draw_rect(Rect2(s - Vector2(2, 6), Vector2(4, 10)), Color("ffe36b"))
		"ritmo":
			b.draw_arc(c, 26.0, 0, TAU, 40, Color("8cecff"), 2.0)
			for i in 4:
				b.draw_line(c + DIRS[i] * 34.0, c + DIRS[i] * 76.0, Color(0.5, 0.6, 1, 0.25), 1.0)
			for o in objs:
				var p: Vector2 = c + DIRS[o.dir] * o.dist
				if not a.has_point(p):
					continue
				var f: Vector2 = -DIRS[o.dir]
				var side := f.orthogonal()
				var col := Color("ffe36b") if absf(o.dist - 26.0) < 13.0 else Color("ff66cc")
				b.draw_colored_polygon(PackedVector2Array([p + f * 8.0, p - f * 5.0 + side * 8.0, p - f * 5.0 - side * 8.0]), col)
		"specchio":
			b.draw_line(Vector2(c.x, a.position.y), Vector2(c.x, a.end.y), Color("8cecff"), 3.0)
			for o in objs:
				if a.has_point(o.p):
					b.draw_colored_polygon(PackedVector2Array([o.p + Vector2(-5, -6), o.p + Vector2(5, -6), o.p + Vector2(0, 9)]), Color("cfe8ff"))
			if not flick:
				b._draw_cursor(_twin())
	if not flick:
		b._draw_cursor(b.soul)
