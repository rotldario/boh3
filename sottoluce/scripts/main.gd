extends Node2D
## Titolo, finale e passaggio tra esplorazione e battaglia.

const Overworld := preload("res://scripts/overworld.gd")
const Lab := preload("res://scripts/laboratorio.gd")
const Battle := preload("res://scripts/battle.gd")
const Challenge := preload("res://scripts/challenges.gd")

var mode := "titolo"
var choice := 0
var world: Node2D
var battle: Node2D
var challenge: Node2D
var t := 0.0
var spared := false
var page := 0
var options_note := ""
var options_row := 0
var retry_choice := 0
## Ultima battaglia e stato del gruppo al suo inizio, per poterla rifare.
var last_battle := {}


func _process(delta: float) -> void:
	t += delta
	if mode == "titolo":
		if Input.is_action_just_pressed("su") or Input.is_action_just_pressed("giu"):
			var direction := int(Input.is_action_just_pressed("giu")) - int(Input.is_action_just_pressed("su"))
			choice = posmod(choice + direction, 4 if Game.ngplus_unlocked else 3)
			Game.sfx("move")
		if Input.is_action_just_pressed("conferma"):
			if choice == (3 if Game.ngplus_unlocked else 2):
				options_note = ""
				options_row = 0
				mode = "opzioni"
			elif Game.ngplus_unlocked and choice == 2:
				Game.sfx("ok")
				Game.new_game(true)
				_start_world()
			else:
				Game.sfx("ok")
				Game.new_game()
				if choice == 1:
					Game.load_game()
				_start_world()
	elif mode == "opzioni":
		var volume_direction := int(Input.is_action_just_pressed("destra")) - int(Input.is_action_just_pressed("sinistra"))
		if Input.is_action_just_pressed("su") or Input.is_action_just_pressed("giu"):
			options_row = 1 - options_row
			Game.sfx("move")
		if volume_direction != 0 and options_row == 1:
			options_note = "" if Game.set_difficulty(Game.difficulty + volume_direction) else "Impossibile salvare le impostazioni."
			Game.sfx("move")
		elif volume_direction != 0:
			var volume := clampf(Game.audio_volume + volume_direction * 0.1, 0.0, 1.0)
			if not is_equal_approx(volume, Game.audio_volume):
				options_note = "" if Game.set_audio_volume(volume) else "Impossibile salvare le impostazioni."
				Game.sfx("move")
		if Input.is_action_just_pressed("conferma") or Input.is_action_just_pressed("annulla"):
			Game.sfx("ok")
			mode = "titolo"
	elif mode == "fine":
		if Input.is_action_just_pressed("conferma"):
			page += 1
			t = 0.0
			if page >= _ending().size():
				_enter_epilogue()
	elif mode == "sconfitta":
		if Input.is_action_just_pressed("su") or Input.is_action_just_pressed("giu"):
			retry_choice = 1 - retry_choice
			Game.sfx("move")
		if Input.is_action_just_pressed("conferma"):
			Game.sfx("ok")
			if retry_choice == 0:
				_retry()
			else:
				world.queue_free()
				mode = "titolo"
	queue_redraw()


func _start_world() -> void:
	mode = "mondo"
	world = Overworld.new()
	world.encounter.connect(_start_battle)
	world.challenge_requested.connect(_start_challenge)
	add_child(world)
	Game.music("alba" if Game.room in [5, 6] else "mondo")


func _enter_epilogue() -> void:
	# La sesta area diventa disponibile solo dopo aver visto il finale.
	Game.flags["epilogo_sbloccato"] = true
	Game.room = 5
	Game.pos = Vector2(72, 260)
	Game.heal_all()
	Game.save_game()
	_start_world()


func _start_challenge(id: String) -> void:
	mode = "minigioco"
	world.process_mode = Node.PROCESS_MODE_DISABLED
	world.hide()
	challenge = Challenge.new()
	challenge.setup(id)
	challenge.finished.connect(_end_challenge)
	add_child(challenge)
	Game.music("lotta")


func _end_challenge(id: String, won: bool) -> void:
	challenge.queue_free()
	challenge = null
	if won:
		Game.flags["challenge_%s" % id] = true
		if id == "calcetto":
			Game.lumen += 25
			Game.items.append("Biscotto")
		elif id == "memory":
			Game.lumen += 40
			Game.items.append("Zuppa di stelle")
		elif id == "specchi":
			Game.lumen += 50
			Game.gear.append("Ciondolo riflettente")
		elif id == "lanterne":
			Game.lumen += 45
			Game.items.append("Pane caldo")
		world.after_challenge(id)
	else:
		world.say(["La prova non è stata completata.", "Puoi riprovare quando vuoi."])
	world.process_mode = Node.PROCESS_MODE_INHERIT
	world.show()
	mode = "mondo"
	Game.music("mondo")


func _start_battle(id: String, kinds: Array) -> void:
	mode = "lotta"
	last_battle = {"id": id, "kinds": kinds.duplicate(), "items": Game.items.duplicate(), "hp": Game.party.map(func(m): return m.hp)}
	for k in kinds:
		Game.flags["visto_" + str(k)] = true
	world.process_mode = Node.PROCESS_MODE_DISABLED
	world.hide()
	battle = Battle.new()
	battle.setup(kinds)
	battle.finished.connect(_end_battle.bind(id))
	add_child(battle)
	Game.music("boss" if id.begins_with("boss") or id == "santuario_sirena" else "lotta")


func _retry() -> void:
	for i in Game.party.size():
		Game.party[i].hp = last_battle.hp[i]
	Game.items = last_battle.items.duplicate()
	_start_battle(last_battle.id, last_battle.kinds)


func _end_battle(won: bool, mercy: bool, id: String) -> void:
	battle.queue_free()
	if not won and (id.begins_with("arena") or id.begins_with("casa")):
		# Nell'arena una sconfitta non chiude la partita.
		for m in Game.party:
			m.hp = maxi(m.hp, int(m.max / 2.0))
		world.process_mode = Node.PROCESS_MODE_INHERIT
		world.after_battle("arena_persa" if id.begins_with("arena") else "casa_persa")
		world.show()
		mode = "mondo"
		Game.music("mondo")
		return
	if not won:
		# Il mondo resta nascosto: serve se si sceglie di riprovare.
		mode = "sconfitta"
		retry_choice = 0
		Game._music.stop()
		return
	for m in Game.party:
		m.hp = maxi(m.hp, int(m.max / 4.0))
	Game.flags[id] = true
	Game.flags["vittorie"] = int(Game.flags.get("vittorie", 0)) + 1
	for i in 2:
		Lab.add(randi() % 3, 1)
	var reward: Dictionary = {"boss_libri": "Stilo stellare", "boss_talpa": "Piccone dorato", "santuario_sirena": "Corona della Sirena"}
	if reward.has(id):
		Game.gear.append(reward[id])
	if id == "boss_cuore":
		Game.items.append("Piuma quieta")
	if id == "boss":
		Game.unlock_ngplus()
		spared = mercy
		page = 0
		t = 0.0
		world.queue_free()
		mode = "fine"
		Game.music("mondo")
		return
	world.process_mode = Node.PROCESS_MODE_INHERIT
	world.after_battle(id)
	world.show()
	mode = "mondo"
	Game.music("mondo")


func _draw() -> void:
	if mode == "titolo":
		draw_rect(Rect2(0, 0, 640, 480), Color("05040c"))
		draw_circle(Vector2(320, 190), 46 + sin(t * 2.0) * 4.0, Color(1, 0.83, 0.3, 0.18))
		draw_circle(Vector2(320, 190), 20, Color("ffd34d"))
		for i in 40:
			var p := Vector2(fmod(i * 83.0, 640.0), 480.0 - fmod(i * 47.0 + t * 22.0, 480.0))
			draw_rect(Rect2(p.round(), Vector2(3, 3)), Color(0.6, 0.55, 1, 0.5))
		for i in 3:
			Game.hero(self, Vector2(250 + i * 70, 262), ["Bruno", "Nina", "Pix"][i], t * 3.0 + i)
		Game.text(self, Vector2(202, 100), "SOTTOLUCE", Color.WHITE, 42)
		var labels: Array = ["Nuova partita", "Continua", "Opzioni"]
		if Game.ngplus_unlocked:
			labels.insert(2, "Nuova partita+ · ciclo %d" % (Game.ngplus + 1))
		for i in labels.size():
			var label: String = labels[i]
			Game.text(self, Vector2(255, 292 + i * 34), label, Color("ffd34d") if i == choice else Color.GRAY, 22)
		Game.text(self, Vector2(100, 440), "Frecce/WASD: muovi   Z/Invio: conferma   X/Shift: annulla", Color.GRAY, 16)
	elif mode == "opzioni":
		_draw_options()
	elif mode == "fine":
		_draw_ending()
	elif mode == "sconfitta":
		draw_rect(Rect2(0, 0, 640, 480), Color.BLACK)
		Game.text(self, Vector2(230, 220), "La luce si spegne...", Color("ff5566"), 24)
		for i in 2:
			var label: String = ["Riprova la battaglia", "Torna al titolo"][i]
			Game.text(self, Vector2(230, 300 + i * 34), ("> " if i == retry_choice else "   ") + label, Color("ffd34d") if i == retry_choice else Color.GRAY, 20)


func _draw_options() -> void:
	draw_rect(Rect2(0, 0, 640, 480), Color("090714"))
	Game.box(self, Rect2(80, 60, 480, 360), Color("8172aa"))
	Game.text(self, Vector2(240, 112), "OPZIONI", Color("ffd34d"), 32)
	var gold := Color("ffd34d")
	Game.text(self, Vector2(140, 170), "Volume generale: %d%%" % roundi(Game.audio_volume * 100.0), gold if options_row == 0 else Color.WHITE, 22)
	draw_rect(Rect2(170, 190, 300, 18), Color("29243a"))
	draw_rect(Rect2(170, 190, 300.0 * Game.audio_volume, 18), Color("ffd34d"))
	Game.text(self, Vector2(140, 260), "Difficoltà: < %s >" % Game.DIFFICULTY_NAMES[Game.difficulty], gold if options_row == 1 else Color.WHITE, 22)
	Game.text(self, Vector2(140, 292), ["Subisci il 40% di danni in meno.", "L'esperienza prevista.", "Subisci il 35% di danni in più."][Game.difficulty], Color("9fe8ff"), 16)
	Game.text(self, Vector2(140, 352), "Su/Giù: scegli   Sinistra/Destra: cambia", Color.GRAY, 15)
	Game.text(self, Vector2(140, 380), "Z o X: torna al titolo", Color.GRAY, 15)
	if not options_note.is_empty():
		Game.text(self, Vector2(140, 406), options_note, Color("ff8a8a"), 14)


func _ending() -> Array:
	var pages: Array = [["Custode", "La torre si riaccende."]]
	if spared:
		pages.append(["Custode", "Orsolo: Non ricordavo perché la tenevo accesa."])
		if Game.diary.size() >= 5:
			pages.append(["Custode", "Nina gli legge i cinque ricordi, uno alla volta."])
			pages.append(["Custode", "Orsolo: Tilde... si chiamava Tilde."])
			pages.append(["Ada", "Tre notti dopo, qualcuno bussa ai piedi della torre."])
			pages.append(["Ada", "Tilde: Ho visto la luce, papà."])
			pages.append(["Nina", "FINALE VERO - Niente va perduto, se qualcuno lo racconta."])
		else:
			pages.append(["Bruno", "Orsolo non veglierà più da solo: faranno i turni."])
			pages.append(["Pix", "Mancano ancora dei ricordi: %d/5 trovati." % Game.diary.size()])
	else:
		pages.append(["Nina", "Orsolo svanisce. La sua sedia resta vuota."])
		pages.append(["Pix", "La luce è tornata, ma nessuno sa per chi brillava."])
	return pages


func _draw_ending() -> void:
	draw_rect(Rect2(0, 0, 640, 480), Color("1b1538"))
	var pages := _ending()
	var p: Array = pages[mini(page, pages.size() - 1)]
	var glow := minf(t, 1.0)
	for i in 16:
		var dir := Vector2.from_angle(TAU * i / 16.0 + t * 0.15)
		draw_line(Vector2(320, 90) + dir * 30.0, Vector2(320, 90) + dir * 400.0, Color(1, 0.83, 0.3, 0.08), 10.0)
	draw_circle(Vector2(320, 90), 24 + sin(t * 2.0) * 3.0, Color("ffd34d"))
	if p[0] == "Custode":
		Game.creature(self, Vector2(320, 300), p[0], t, 3.0)
	else:
		Game.hero(self, Vector2(320, 300), p[0], 0.0, 3.0, Color(1, 1, 1, glow))
	Game.box(self, Rect2(30, 340, 580, 100))
	Game.paragraph(self, Vector2(52, 376), p[1].substr(0, int(t * 40.0)), 540)
	Game.text(self, Vector2(540, 466), "Z >", Color.GRAY)
