extends Node2D
## Scasso: trova l'angolo giusto di ogni perno senza spezzare il grimaldello.

signal closed

var solved := false
var house := 0
var angle := 90.0
var sweet := 90.0
var turn := 0.0
var wear := 0.0
var picks := 3
var pin := 0
var note := "SINISTRA/DESTRA: angolo.  Tieni Z: gira la serratura."
var armed := false
var t := 0.0


func _ready() -> void:
	_new_pin()


func _new_pin() -> void:
	sweet = randf_range(15.0, 165.0)
	turn = 0.0


## Quanto può girare la serratura con questo angolo (1 = si apre).
func _limit() -> float:
	var tolerance := 13.0 - house * 1.5
	return clampf(1.0 - (absf(angle - sweet) - tolerance) / 45.0, 0.05, 1.0)


func _process(delta: float) -> void:
	t += delta
	queue_redraw()
	if not armed:
		armed = true
		return
	if Input.is_action_just_pressed("annulla") or ((solved or picks == 0) and Input.is_action_just_pressed("conferma")):
		set_process(false)
		closed.emit()
		return
	if solved or picks == 0:
		return
	if Input.is_action_pressed("conferma"):
		var limit := _limit()
		turn = minf(turn + delta * 1.4, limit)
		if turn >= 1.0:
			pin += 1
			Game.sfx("ok")
			if pin == 3:
				solved = true
				note = "CLAC! La serratura si apre. Premi Z."
			else:
				note = "Un perno è saltato! Ne mancano %d." % (3 - pin)
				_new_pin()
		elif turn >= limit:
			wear += delta * (1.5 - limit)
			if wear >= 1.0:
				wear = 0.0
				turn = 0.0
				picks -= 1
				Game.sfx("hurt")
				note = "Il grimaldello si è spezzato!" if picks > 0 else "Finiti i grimaldelli. Premi Z e riprova."
	else:
		turn = maxf(turn - delta * 3.0, 0.0)
		angle = clampf(angle + Input.get_axis("sinistra", "destra") * 70.0 * delta, 0.0, 180.0)


func _draw() -> void:
	draw_rect(Rect2(0, 0, 640, 480), Color("120c10"))
	var c := Vector2(320, 245)
	var shake := sin(t * 70.0) * 3.0 if turn > 0.05 and turn >= _limit() and turn < 1.0 else 0.0
	c.x += shake
	draw_circle(c, 120, Color("8a6a30"))
	draw_circle(c, 100, Color("d9a520"))
	draw_circle(c, 62, Color("5c4620"))
	var rot := turn * PI / 2.0
	draw_line(c - Vector2.from_angle(rot + PI / 2.0) * 44.0, c + Vector2.from_angle(rot + PI / 2.0) * 44.0, Color("0b0714"), 16.0)
	var dir := Vector2.from_angle(PI + deg_to_rad(angle))
	draw_line(c, c + dir * 165.0, Color("c7ced8"), 5.0)
	draw_circle(c + dir * 165.0, 9, Color("c0304a"))
	Game.text(self, Vector2(30, 44), "SCASSO - casa %d" % (house + 1), Color("ffd34d"), 24)
	Game.text(self, Vector2(30, 76), note, Color.WHITE, 16)
	for i in 3:
		draw_circle(Vector2(280 + i * 40, 410), 12, Color("7dff9a") if i < pin else Color("3a3040"))
	Game.text(self, Vector2(30, 452), "Grimaldelli: %d     Usura:" % picks, Color.WHITE, 16)
	draw_rect(Rect2(300, 440, 140, 12), Color("3a3040"))
	draw_rect(Rect2(300, 440, 140 * wear, 12), Color("ff5566"))
	Game.text(self, Vector2(540, 452), "X: esci", Color.GRAY, 15)
