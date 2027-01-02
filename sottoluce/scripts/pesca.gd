extends Node2D
## Pesca: lancia, aspetta l'abboccata e tieni la lenza nella zona verde.

signal closed

## [nome, lumen, forza, frequenza]
const FISH := [
	["Alborella d'inchiostro", 8, 0.8, 40],
	["Carpa di cera", 15, 1.0, 28],
	["Pesce lanterna", 25, 1.2, 18],
	["Anguilla scribacchina", 35, 1.4, 10],
	["Il Vecchio Luccio", 80, 1.75, 4],
	["Sogliola d'argento", 55, 1.65, 7],
	["Luccio lunare", 140, 2.0, 2],
]
enum S { PRONTO, ATTESA, ABBOCCA, LOTTA, ESITO }

var state := S.PRONTO
var wait := 0.0
var fish := 0
var tension := 0.5
var progress := 0.0
var note := "Premi Z per lanciare la lenza."
var armed := false
var t := 0.0


func _pick() -> int:
	var total_frequency := 0
	for entry in FISH:
		total_frequency += int(entry[3])
	var roll := randi_range(0, total_frequency - 1)
	for i in FISH.size():
		roll -= int(FISH[i][3])
		if roll < 0:
			return i
	return FISH.size() - 1


func _end(msg: String) -> void:
	state = S.ESITO
	note = msg


func _caught() -> void:
	var f: Array = FISH[fish]
	Game.lumen += f[1]
	Game.sfx("win")
	var msg := "Hai preso: %s! +%d lumen." % [f[0], f[1]]
	Game.flags["pesce_%d" % fish] = int(Game.flags.get("pesce_%d" % fish, 0)) + 1
	if not Game.flags.has("premio_pesca") and range(5).all(func(i): return Game.flags.has("pesce_%d" % i)):
		Game.flags["premio_pesca"] = true
		if not Game.gear.has("Cappello del pescatore"):
			Game.gear.append("Cappello del pescatore")
		msg = "Le prime cinque specie! Ottieni il Cappello del pescatore."
	if not Game.flags.has("premio_pesca_completa") and range(FISH.size()).all(func(i): return Game.flags.has("pesce_%d" % i)):
		Game.flags["premio_pesca_completa"] = true
		Game.lumen += 100
		if not Game.gear.has("Cappello delle Maree"):
			Game.gear.append("Cappello delle Maree")
		msg = "Tutte e sette le specie! +100 lumen e il Cappello delle Maree."
	_end(msg)


func _process(delta: float) -> void:
	t += delta
	queue_redraw()
	if not armed:
		armed = true
		return
	var ok := Input.is_action_just_pressed("conferma")
	if Input.is_action_just_pressed("annulla"):
		set_process(false)
		closed.emit()
		return
	match state:
		S.PRONTO, S.ESITO:
			if ok:
				state = S.ATTESA
				wait = randf_range(1.2, 3.8)
				note = "Aspetta il segnale..."
				Game.sfx("move")
		S.ATTESA:
			wait -= delta
			if ok:
				_end("Troppo presto: il pesce è scappato. Z per riprovare.")
			elif wait <= 0.0:
				state = S.ABBOCCA
				wait = 0.8
				note = "ABBOCCA! Premi Z!"
				Game.sfx("ok")
		S.ABBOCCA:
			wait -= delta
			if ok:
				state = S.LOTTA
				fish = _pick()
				tension = 0.5
				progress = 0.25
				note = "Tieni premuto Z per tirare, lascia per allentare."
			elif wait <= 0.0:
				_end("Ha mangiato l'esca e se n'è andato. Z per riprovare.")
		S.LOTTA:
			var power: float = FISH[fish][2]
			var pull := 0.75 if Input.is_action_pressed("conferma") else -0.65
			# Gli strattoni del pesce.
			pull += sin(t * 3.1 * power) * 0.25 * power + sin(t * 7.3) * 0.12 * power
			tension = maxf(tension + pull * delta, 0.0)
			var good := tension > 0.35 and tension < 0.75
			progress += (0.24 if good else -0.13) * delta
			if tension >= 1.0:
				Game.sfx("hurt")
				_end("La lenza si è spezzata! Z per riprovare.")
			elif progress <= 0.0:
				_end("Il pesce si è liberato. Z per riprovare.")
			elif progress >= 1.0:
				_caught()


func _draw() -> void:
	draw_rect(Rect2(0, 0, 640, 480), Color("0a1430"))
	draw_rect(Rect2(0, 190, 640, 290), Color("10285a"))
	for i in 18:
		var y := 205.0 + i * 15.0
		var x := fmod(i * 113.0 + t * (14.0 + i % 3 * 8.0), 700.0) - 40.0
		draw_line(Vector2(x, y), Vector2(x + 34, y), Color(0.55, 0.75, 1, 0.3), 2.0)
	draw_rect(Rect2(0, 180, 190, 24), Color("5c3a28"))
	Game.hero(self, Vector2(140, 182), "Nina", 0.0, 1.5)
	var tip := Vector2(220, 110)
	draw_line(Vector2(158, 155), tip, Color("b07a45"), 4.0)
	var bob := Vector2(380, 235 + sin(t * 3.0) * 3.0)
	if state == S.ABBOCCA:
		bob.y += 10.0 + sin(t * 40.0) * 5.0
		Game.text(self, bob + Vector2(-6, -30), "!", Color("ffd34d"), 40)
	elif state == S.LOTTA:
		bob.x += sin(t * 5.0) * 50.0
	if state in [S.ATTESA, S.ABBOCCA, S.LOTTA]:
		draw_line(tip, bob, Color("dfe8ff"), 1.0)
		draw_circle(bob, 7, Color("ff5555"))
	if state == S.LOTTA:
		draw_rect(Rect2(170, 330, 300, 22), Color("23233a"))
		draw_rect(Rect2(170 + 300 * 0.35, 330, 300 * 0.4, 22), Color("2f8a50"))
		draw_rect(Rect2(170 + 300 * minf(tension, 1.0) - 3, 324, 6, 34), Color.WHITE)
		Game.text(self, Vector2(90, 347), "Lenza", Color.WHITE, 16)
		draw_rect(Rect2(170, 370, 300, 12), Color("23233a"))
		draw_rect(Rect2(170, 370, 300 * clampf(progress, 0.0, 1.0), 12), Color("ffd34d"))
		Game.text(self, Vector2(90, 381), "Presa", Color.WHITE, 16)
	Game.text(self, Vector2(24, 40), "IL MOLO DELLE MAREE", Color("ffd34d"), 22)
	Game.text(self, Vector2(24, 70), note, Color.WHITE, 17)
	for i in FISH.size():
		var n := int(Game.flags.get("pesce_%d" % i, 0))
		Game.text(self, Vector2(410, 40 + i * 24), "%s x%d" % [FISH[i][0] if n > 0 else "???", n], Color("9fe8ff") if n > 0 else Color.GRAY, 14)
	Game.text(self, Vector2(24, 464), "Z: lancia / tira    X: esci", Color.GRAY, 15)
