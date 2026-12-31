extends Node2D
## Esplorazione dall'alto: cinque aree, dialoghi, puzzle, forzieri, salvataggio e nemici.

signal encounter(id: String, kinds: Array)
signal challenge_requested(id: String)

const NAMES := ["1. Piazza dei Lumi", "2. Bosco d'Inchiostro", "3. Biblioteca Allagata", "4. Miniera degli Stoppini", "5. Torre Spenta"]
const COLORS := [Color("2a2450"), Color("10262b"), Color("14233f"), Color("2e2018"), Color("1d1226")]
const Menu := preload("res://scripts/menu.gd")
const PORTRAITS := {"Nina": "Nina", "Bruno": "Bruno", "Pix": "Pix", "Ada": "Ada", "Oreste": "Oreste", "Orsolo": "Custode", "Archivista": "Archivista", "Talpone": "Talpone", "Tilde": "Ada"}
## Forzieri: id -> [stanza, posizione, contenuto]
const CHESTS := {
	"forziere": [1, Vector2(320, 110), "Segnalibro affilato"],
	"c0": [0, Vector2(590, 130), "Mantello cerato"],
	"c1": [1, Vector2(580, 420), "Spillo d'argento"],
	"c2": [2, Vector2(340, 420), "Zuppa di stelle"],
	"c3": [3, Vector2(360, 110), "Gilet imbottito"],
	"c4": [4, Vector2(300, 420), "Spada del faro"],
}
## Cinque ricordi nascosti: con tutti si sblocca il finale vero.
const MEMORIES := [
	[0, Vector2(60, 420), "Ricordo: «Orsolo accendeva la torre e Tilde contava le stelle.»"],
	[1, Vector2(270, 420), "Ricordo: «Tilde disegnava falene sui muri del bosco.»"],
	[2, Vector2(590, 120), "Ricordo: «La fiaba preferita di Tilde finiva con un faro.»"],
	[3, Vector2(40, 420), "Ricordo: «Un inverno Tilde partì. La luce restò accesa per lei.»"],
	[4, Vector2(300, 120), "Ricordo: «Lettera: Papà, sto bene. Tornerò quando vedrò la torre.»"],
]
## Scene dopo certe battaglie.
const AFTER := {
	"boss_libri": ["Archivista: ...Silenzio finito. Prendete il primo frammento.", "Pix: Nelle pagine c'è un nome che si cancella: Tilde.", "Archivista: Era la figlia del Custode. Nessuno la ricorda più.", "Ottenete lo Stilo stellare!"],
	"boss_talpa": ["Talpone: Volevo solo una luce tutta mia...", "Bruno: Adesso ricordo mio padre. Cantava mentre intrecciava stoppini.", "Talpone: Lui e Orsolo erano amici. Prendete il frammento.", "Nina: Se riaccendiamo la torre, forse Tilde la vedrà.", "Il frammento apre una porta incisa a forma di cuore.", "Ottenete il Piccone dorato!"],
	"boss_cuore": ["Sentinella: Il cuore della torre non appartiene a nessuno.", "Pix: Non vuole distruggerci. Sta solo proteggendo la luce.", "Bruno: Allora dimostriamole che sappiamo attraversare il buio.", "La Sentinella si ritira e lascia cadere una Piuma quieta."],
}

const WALLS := [
	[Rect2(250, 90, 140, 90), Rect2(440, 340, 110, 60)],
	[Rect2(150, 90, 70, 120), Rect2(150, 330, 70, 100), Rect2(420, 90, 60, 100), Rect2(400, 340, 110, 90)],
	[Rect2(120, 90, 40, 120), Rect2(260, 320, 40, 120), Rect2(400, 90, 40, 120)],
	[Rect2(90, 330, 120, 70), Rect2(230, 110, 90, 80), Rect2(430, 340, 90, 80)],
	[Rect2(180, 100, 40, 90), Rect2(180, 320, 40, 90), Rect2(360, 100, 40, 90), Rect2(360, 320, 40, 90)],
]

## Arredi ambientali: sono decorativi, ma si possono esaminare con Z.
const SCENERY := [
	[
		{"id": "albero_piazza", "kind": "tree", "at": Vector2(570, 385), "lines": ["Un vecchio albero cresce accanto alla piazza.", "Sulla corteccia c'è inciso un piccolo cuore."], "repeat": ["Le foglie tremano anche se non c'è vento."]},
		{"id": "vaso_piazza", "kind": "pot", "at": Vector2(365, 390), "lines": ["Un vaso scheggiato, pieno di terra secca.", "Qualcuno ha lasciato un seme sul fondo."], "repeat": ["Il seme aspetta solo un po' d'acqua."]},
		{"id": "fontana", "kind": "fountain", "at": Vector2(85, 315), "lines": ["La fontana è asciutta. Sul fondo brilla una monetina.", "La lasci lì: forse qualcuno tornerà a cercarla."], "repeat": ["La monetina è ancora sul fondo della fontana."]},
	],
	[
		{"id": "albero_bosco", "kind": "tree", "at": Vector2(85, 365), "lines": ["Questo albero ha una cavità a forma di stella.", "Da dentro arriva un lieve profumo di miele."], "repeat": ["Una piccola lucciola si è posata nella cavità."]},
		{"id": "ceppo_bosco", "kind": "stump", "at": Vector2(570, 385), "lines": ["Un ceppo coperto di muschio morbido.", "Qualcuno ha inciso: «Riposa, viaggiatore»."], "repeat": ["Il muschio è fresco e umido."]},
		{"id": "fiore_bosco", "kind": "flowers", "at": Vector2(350, 390), "lines": ["Tre fiorellini si chiudono appena ti avvicini.", "Una falena si nasconde tra i petali."], "repeat": ["La falena continua a sonnecchiare."]},
	],
	[
		{"id": "scaffale_biblioteca", "kind": "shelf", "at": Vector2(570, 385), "lines": ["Uno scaffale pieno di libri senza titolo.", "Un volume racconta la storia di una balena che cercava casa."], "repeat": ["Le pagine sono ancora bagnate, ma la storia resiste."]},
		{"id": "vaso_biblioteca", "kind": "pot", "at": Vector2(85, 285), "lines": ["Un vaso di porcellana con un disegno a forma di nuvola.", "Dentro c'è una piuma, ormai scolorita."], "repeat": ["La piuma si muove nell'aria immobile."]},
		{"id": "finestra_biblioteca", "kind": "window", "at": Vector2(330, 125), "lines": ["Oltre la finestra non si vede il cielo, ma un mare di stelle.", "Una stella sembra lampeggiare al ritmo del tuo respiro."], "repeat": ["Le stelle oltre il vetro non si spostano mai."]},
	],
	[
		{"id": "carrello_miniera", "kind": "cart", "at": Vector2(80, 285), "lines": ["Un carrello da miniera pieno di sassolini.", "Sul bordo è scritto: «Non correre sui binari»."], "repeat": ["Il carrello cigola, ma non si muove."]},
		{"id": "cristalli_miniera", "kind": "crystals", "at": Vector2(570, 385), "lines": ["Cristalli color ambra spuntano dalla roccia.", "Uno è tiepido al tatto, come una candela appena spenta."], "repeat": ["I cristalli brillano debolmente."]},
		{"id": "barile_miniera", "kind": "barrel", "at": Vector2(350, 395), "lines": ["Un barile vuoto con il marchio della vecchia fabbrica.", "Sembra che qualcuno lo usasse come tamburo."], "repeat": ["Toc toc. Il barile risponde con un suono cavo."]},
	],
	[
		{"id": "sedia_torre", "kind": "chair", "at": Vector2(85, 380), "lines": ["Una sedia a dondolo consumata dal tempo.", "Sul bracciolo è inciso il nome Tilde."], "repeat": ["La sedia oscilla piano, come se qualcuno si fosse appena alzato."]},
		{"id": "ritratto_torre", "kind": "portrait", "at": Vector2(570, 160), "lines": ["Un ritratto impolverato mostra una bambina con una lanterna.", "Il volto è quasi cancellato, ma il sorriso è rimasto."], "repeat": ["La bambina del ritratto sembra guardare la torre."]},
		{"id": "vaso_torre", "kind": "pot", "at": Vector2(550, 395), "lines": ["Un vaso vuoto. Sul bordo è rimasto un filo dorato.", "Forse un tempo conteneva fiori per qualcuno."], "repeat": ["Il filo dorato luccica appena."]},
	],
]

## Puzzle facoltativi: l'indizio si trova vicino agli oggetti da attivare.
## La sequenza corretta è salvata in Game.flags e assegna un piccolo premio.
const PUZZLES := {
	0: {
		"title": "Le tre fioriere", "clue_at": Vector2(130, 315),
		"clue": ["Una targhetta ai piedi della fontana recita:", "«Prima il fiore del sole, poi quello del cielo, infine quello del tramonto»."],
		"order": ["sole", "cielo", "tramonto"], "reward": "Pane caldo", "lumen": 20,
		"pieces": [
			{"id": "sole", "label": "SOLE", "kind": "flower", "color": Color("f6cf54"), "at": Vector2(165, 165)},
			{"id": "cielo", "label": "CIELO", "kind": "flower", "color": Color("72c9ee"), "at": Vector2(320, 215)},
			{"id": "tramonto", "label": "TRAMONTO", "kind": "flower", "color": Color("e97979"), "at": Vector2(505, 165)},
		]
	},
	1: {
		"title": "Il saluto dei funghi", "clue_at": Vector2(570, 420),
		"clue": ["Sul ceppo coperto di muschio è inciso:", "«La luna arriva per prima, la stella la segue; l'ombra resta per ultima»."],
		"order": ["luna", "stella", "ombra"], "reward": "Tè di luna", "lumen": 25,
		"pieces": [
			{"id": "luna", "label": "LUNA", "kind": "mushroom", "color": Color("b9a2ed"), "at": Vector2(265, 150)},
			{"id": "stella", "label": "STELLA", "kind": "mushroom", "color": Color("f4d66d"), "at": Vector2(350, 235)},
			{"id": "ombra", "label": "OMBRA", "kind": "mushroom", "color": Color("527b77"), "at": Vector2(525, 150)},
		]
	},
	2: {
		"title": "I libri fuori posto", "clue_at": Vector2(520, 410),
		"clue": ["Un foglio infilato nello scaffale recita:", "«La storia comincia in rosso, cresce nel verde e finisce nel blu»."],
		"order": ["rosso", "verde", "blu"], "reward": "Piuma quieta", "lumen": 30,
		"pieces": [
			{"id": "rosso", "label": "ROSSO", "kind": "book", "color": Color("d85c68"), "at": Vector2(205, 155)},
			{"id": "verde", "label": "VERDE", "kind": "book", "color": Color("6fc58a"), "at": Vector2(320, 260)},
			{"id": "blu", "label": "BLU", "kind": "book", "color": Color("6c9fe8"), "at": Vector2(520, 155)},
		]
	},
	3: {
		"title": "Le valvole della fornace", "clue_at": Vector2(130, 300),
		"clue": ["Un cartello accanto al carrello dice:", "«Apri la valvola della luna, poi quella della fiamma e infine la stella»."],
		"order": ["luna", "fiamma", "stella"], "reward": "Bomba di cera", "lumen": 35,
		"pieces": [
			{"id": "luna", "label": "LUNA", "kind": "valve", "color": Color("91c8e8"), "at": Vector2(125, 155)},
			{"id": "fiamma", "label": "FIAMMA", "kind": "valve", "color": Color("ef9350"), "at": Vector2(350, 235)},
			{"id": "stella", "label": "STELLA", "kind": "valve", "color": Color("e8d36d"), "at": Vector2(555, 155)},
		]
	},
	4: {
		"title": "Le candele di Tilde", "clue_at": Vector2(500, 410),
		"clue": ["Una vecchia nota fissata alla parete dice:", "«Accendi prima la candela piccola, poi la grande; per ultima quella media»."],
		"order": ["piccola", "grande", "media"], "reward": "Candela fenice", "lumen": 40,
		"pieces": [
			{"id": "piccola", "label": "PICCOLA", "kind": "candle", "color": Color("e5d7a4"), "at": Vector2(110, 235)},
			{"id": "grande", "label": "GRANDE", "kind": "candle", "color": Color("f1c96a"), "at": Vector2(300, 235)},
			{"id": "media", "label": "MEDIA", "kind": "candle", "color": Color("d6c6ef"), "at": Vector2(495, 235)},
		]
	},
}
const STORY := [
	["La luce della torre si è spenta stanotte.", "Ogni cosa che nessuno ricorda sta diventando inchiostro.", "Nina: Ieri la torre brillava. Che cosa è successo?", "Bruno: Non lo so. Ma non mi ricordo nemmeno il nome del Custode.", "Bruno: Andiamo a vedere. Prima parliamo con nonna Ada."],
	["Bruno: Gli alberi colano... e quel ronzio?", "Nina sente una voce: «Lasciatemi dormire»."],
	["Migliaia di libri galleggiano senza parole.", "Pix: Le storie si stanno cancellando. L'Archivista ha il primo frammento della Fiamma."],
	["Qui si fabbricavano gli stoppini della torre.", "Bruno: Mio padre lavorava qui. Non mi ricordo più il suo viso...", "Il secondo frammento brilla in fondo, sotto il Talpone."],
	["Una sedia, mille candele consumate, un uomo stanco.", "Orsolo: Ho vegliato cent'anni. Nessuno è mai salito a salutarmi.", "Orsolo: Se il buio si prende i ricordi, non farà più male."],
]
const FOES := {
	1: [["e1", ["Goccia"], Vector2(300, 260)], ["e2", ["Goccia", "Falena"], Vector2(540, 260)], ["e9", ["Lucciola"], Vector2(430, 390)]],
	2: [["e3", ["Tomo"], Vector2(210, 260)], ["e4", ["Ragno", "Tomo"], Vector2(350, 240)], ["boss_libri", ["Archivista"], Vector2(540, 265)]],
	3: [["e5", ["Candelotto", "Pipistrello"], Vector2(190, 250)], ["e6", ["Ragno", "Candelotto"], Vector2(380, 270)], ["boss_talpa", ["Talpone"], Vector2(550, 265)], ["boss_cuore", ["Sentinella del Cuore"], Vector2(520, 155)]],
	4: [["e7", ["Pipistrello", "Falena"], Vector2(290, 260)], ["e8", ["Lucciola", "Pipistrello"], Vector2(430, 250)], ["boss", ["Custode"], Vector2(520, 270)]],
}

var lines: Array = []
var shown := 0.0
var after := Callable()
var trail: Array[Vector2] = []
var step := 0.0
var t := 0.0
var cooldown := 0.3
var menu: Node2D
var walking := false
var fade := 1.0
var pending := ""
var opened := {}


func _ready() -> void:
	trail.resize(60)
	trail.fill(Game.pos)
	_tell_story()


func _tell_story() -> void:
	var key := "storia%d" % Game.room
	if not Game.flags.has(key):
		Game.flags[key] = true
		say(STORY[Game.room])


func say(new_lines: Array, then := Callable()) -> void:
	lines = new_lines.duplicate()
	shown = 0.0
	after = then


func _things() -> Array:
	var list: Array = []
	match Game.room:
		0:
			list.append({"type": "ada", "at": Vector2(200, 230)})
			list.append({"type": "oreste", "at": Vector2(520, 230)})
			list.append({"type": "luce", "at": Vector2(440, 220)})
		1:
			if not Game.flags.has("pix"):
				list.append({"type": "pix", "at": Vector2(100, 140)})
		2, 3, 4:
			list.append({"type": "luce", "at": Vector2(60, 150)})
	if Game.room == 0:
		list.append({"type": "challenge", "id": "calcetto", "at": Vector2(540, 300)})
	elif Game.room == 1:
		list.append({"type": "challenge", "id": "specchi", "at": Vector2(540, 300)})
	elif Game.room == 2:
		list.append({"type": "challenge", "id": "memory", "at": Vector2(175, 395)})
	elif Game.room == 3:
		list.append({"type": "challenge", "id": "lanterne", "at": Vector2(540, 300)})
	if Game.room in [2, 4]:
		list.append({"type": "oreste", "at": Vector2(100, 420)})
	for prop in SCENERY[Game.room]:
		list.append({"type": "prop", "id": prop.id, "kind": prop.kind, "at": prop.at, "lines": prop.lines, "repeat": prop.repeat})
	var puzzle: Dictionary = PUZZLES[Game.room]
	list.append({"type": "puzzle_clue", "at": puzzle.clue_at})
	for piece in puzzle.pieces:
		list.append({"type": "puzzle_piece", "id": piece.id, "at": piece.at})
	for id in CHESTS:
		if CHESTS[id][0] == Game.room:
			list.append({"type": "forziere", "id": id, "at": CHESTS[id][1]})
	for i in MEMORIES.size():
		if MEMORIES[i][0] == Game.room and not Game.flags.has("m%d" % i):
			list.append({"type": "ricordo", "id": i, "at": MEMORIES[i][1]})
	for f in FOES.get(Game.room, []):
		if f[0] == "boss_cuore" and (not Game.flags.has("e5") or not Game.flags.has("e6") or not Game.flags.has("boss_talpa")):
			continue
		if not Game.flags.has(f[0]):
			list.append({"type": "nemico", "id": f[0], "kinds": f[1], "at": f[2]})
	return list


func _blocked() -> bool:
	if Game.room == 1 and not Game.flags.has("pix"):
		return true
	if Game.room == 1 and not Game.flags.has("challenge_specchi"):
		return true
	if Game.room == 0 and not Game.flags.has("challenge_calcetto"):
		return true
	if Game.room == 2 and not Game.flags.has("challenge_memory"):
		return true
	return FOES.get(Game.room, []).any(func(f): return not Game.flags.has(f[0]))


func _blocked_lines() -> Array:
	if Game.room == 0 and not Game.flags.has("challenge_calcetto"):
		return ["La porta della piazza è chiusa.", "Completa il calcetto al tabellone vicino all'albero: servono tre goal!"]
	if Game.room == 2 and not Game.flags.has("challenge_memory"):
		return ["La porta della biblioteca è sigillata.", "Risolvi il Memory delle Stelle: trova tutte le otto coppie."]
	if Game.room == 1 and not Game.flags.has("pix"):
		return ["L'inchiostro blocca la strada.", "Nel bosco cerca anche il terzo compagno."]
	if Game.room == 1 and not Game.flags.has("challenge_specchi"):
		return ["Una barriera di luce impedisce il passaggio.", "Risolvi il puzzle degli specchi vicino alla lucciola per aprire il sentiero."]
	return ["L'inchiostro blocca la strada.", "Sconfiggi o risparmia tutti i nemici dell'area."]


func _process(delta: float) -> void:
	t += delta
	cooldown -= delta
	fade = maxf(fade - delta * 2.5, 0.0)
	queue_redraw()
	walking = false
	if menu != null:
		return
	if pending != "":
		if AFTER.has(pending):
			say(AFTER[pending])
		pending = ""
	if not lines.is_empty():
		_dialog(delta)
		return
	var dir := Input.get_vector("sinistra", "destra", "su", "giu")
	if Input.is_action_just_pressed("menu"):
		_open_menu(false)
		return
	walking = dir != Vector2.ZERO
	var speed := 230.0 if Input.is_action_pressed("annulla") else 150.0
	if dir != Vector2.ZERO:
		_move(Vector2(dir.x, 0) * speed * delta)
		_move(Vector2(0, dir.y) * speed * delta)
		if Game.pos.distance_to(trail[0]) > 2.0:
			trail.push_front(Game.pos)
			trail.pop_back()
			step += delta * 14.0
	_exits()
	var nearest_thing: Dictionary = {}
	var nearest_distance := 52.0
	for thing in _things():
		if thing.type == "nemico":
			if cooldown <= 0.0 and Game.pos.distance_to(thing.at) < 34.0:
				cooldown = 1.0
				encounter.emit(thing.id, thing.kinds)
				return
		else:
			var distance := Game.pos.distance_to(thing.at)
			if distance < nearest_distance:
				nearest_distance = distance
				nearest_thing = thing
	if Input.is_action_just_pressed("conferma") and not nearest_thing.is_empty():
		_interact(nearest_thing)


func _move(d: Vector2) -> void:
	var next := (Game.pos + d).clamp(Vector2(16, 100), Vector2(624, 440))
	var feet := Rect2(next - Vector2(10, 8), Vector2(20, 10))
	for w in WALLS[Game.room]:
		if feet.intersects(w):
			return
	Game.pos = next


func _exits() -> void:
	var to := Game.room
	if Game.pos.x >= 622 and Game.room < 4:
		if _blocked():
			Game.pos.x = 590
			say(_blocked_lines())
			return
		to += 1
		Game.pos.x = 30
	elif Game.pos.x <= 18 and Game.room > 0:
		to -= 1
		Game.pos.x = 610
	if to != Game.room:
		Game.room = to
		trail.fill(Game.pos)
		fade = 1.0
		_tell_story()


func _interact(thing: Dictionary) -> void:
	Game.sfx("ok")
	match thing.type:
		"ada":
			say(["Ada: La torre dorme, bambini miei.", "Ada: Se qualcuno vi sbarra la strada, non serve sempre picchiare.", "Ada: Riempite la PIETÀ con AGISCI, poi RISPARMIA.", "Ada: ANALIZZA svela quale S-Azione convince ciascuna creatura.", "Ada: E Orsolo, il Custode... salutatelo da parte mia.", "Ada: Aveva una figlia, credo. Com'è che non ricordo il suo nome?", "Ada: Cercate i ricordi che luccicano. Sono cinque.", "Ada: Oreste vende armi e armature. Con C apri lo zaino."])
		"luce":
			Game.heal_all()
			var ok: bool = Game.save_game()
			say(["Una piccola luce vi scalda. PV ripristinati.", "Partita salvata." if ok else "Salvataggio non riuscito."])
		"pix":
			say(["Pix: Finalmente qualcuno! Le mie pagine si stavano bagnando.", "Pix: So curare le ferite, se ho abbastanza TP.", "Pix si unisce al gruppo!"], Game.add_pix)
		"forziere":
			if Game.flags.has(thing.id):
				say(["Il forziere è vuoto."])
				return
			Game.flags[thing.id] = true
			opened[thing.id] = t
			var loot: String = CHESTS[thing.id][2]
			(Game.items if Game.ITEM_INFO.has(loot) else Game.gear).append(loot)
			say(["Nel forziere c'è: %s!" % loot, "(Premi C per aprire lo zaino ed equipaggiare.)"])
		"oreste":
			_open_menu(true)
		"ricordo":
			var m: Array = MEMORIES[thing.id]
			Game.flags["m%d" % thing.id] = true
			Game.diary.append(m[2])
			var out: Array = [m[2], "(Ricordi trovati: %d/5)" % Game.diary.size()]
			if Game.diary.size() == 5:
				Game.gear.append("Veste dei ricordi")
				out.append("I cinque ricordi si intrecciano: ottenete la Veste dei ricordi!")
			say(out)
		"prop":
			var prop_key := "esaminato_%s" % thing.id
			if Game.flags.has(prop_key):
				say(thing.repeat)
			else:
				Game.flags[prop_key] = true
				say(thing.lines)
		"puzzle_clue":
			say(PUZZLES[Game.room].clue)
		"puzzle_piece":
			_solve_puzzle_piece(str(thing.id))
		"challenge":
			var challenge_key: String = "challenge_%s" % str(thing.id)
			if Game.flags.has(challenge_key):
				say(["Hai già superato questa prova.", "La luce del tabellone conferma il tuo risultato."])
			else:
				challenge_requested.emit(str(thing.id))


func _solve_puzzle_piece(piece_id: String) -> void:
	var puzzle: Dictionary = PUZZLES[Game.room]
	var done_key := "puzzle_%d_completato" % Game.room
	if Game.flags.has(done_key):
		say(["La sequenza è completa. I tre oggetti brillano ancora piano."])
		return
	var progress_key := "puzzle_%d_progresso" % Game.room
	var progress := int(Game.flags.get(progress_key, 0))
	var order: Array = puzzle.order
	if piece_id == str(order[progress]):
		progress += 1
		Game.flags[progress_key] = progress
		Game.sfx("ok")
		if progress >= order.size():
			Game.flags[done_key] = true
			Game.flags.erase(progress_key)
			var reward: String = puzzle.reward
			Game.items.append(reward)
			Game.lumen += int(puzzle.lumen)
			Game.sfx("win")
			say(["Un accordo luminoso attraversa la stanza!", "%s: puzzle risolto!" % puzzle.title, "Trovate %s e %d lumen." % [reward, int(puzzle.lumen)]])
		else:
			say(["Un piccolo bagliore conferma la scelta.", "Sequenza corretta: %d/3." % progress])
	else:
		Game.flags[progress_key] = 0
		Game.sfx("hit")
		say(["L'oggetto vibra e si spegne.", "La sequenza ricomincia da capo: controlla l'indizio!"])


func after_challenge(id: String) -> void:
	cooldown = 0.8
	if id == "calcetto":
		say(["Nina: Tre goal! La porta della piazza si è illuminata.", "Ottenete 25 lumen e un Biscotto."])
	elif id == "memory":
		say(["Pix: Tutte le coppie sono tornate al loro posto!", "Ottenete 40 lumen e una Zuppa di stelle."])
	elif id == "specchi":
		say(["La lucciola si posa sullo specchio centrale.", "Il sentiero nel bosco si illumina: ora potete proseguire!", "Ottenete 50 lumen e il Ciondolo riflettente."])
	elif id == "lanterne":
		say(["Le lanterne del Profondo si riaccendono una dopo l'altra.", "Ottenete 45 lumen e un Pane caldo."])


func _open_menu(shop: bool) -> void:
	menu = Menu.new()
	menu.shop = shop
	menu.closed.connect(_close_menu)
	add_child(menu)


func _close_menu() -> void:
	menu.queue_free()
	menu = null
	cooldown = maxf(cooldown, 0.3)


## Chiamata quando si torna da una battaglia vinta.
func after_battle(id: String) -> void:
	cooldown = 1.0
	fade = 1.0
	pending = id


func _dialog(delta: float) -> void:
	var line: String = lines[0]
	var before := int(shown)
	shown = minf(shown + delta * 45.0, line.length())
	if int(shown) > before and int(shown) % 3 == 0:
		Game.sfx("blip")
	if Input.is_action_just_pressed("annulla"):
		shown = line.length()
	elif Input.is_action_just_pressed("conferma"):
		if shown < line.length():
			shown = line.length()
		else:
			lines.pop_front()
			shown = 0.0
			if lines.is_empty() and after.is_valid():
				after.call()
				after = Callable()


func _draw() -> void:
	var base: Color = COLORS[Game.room]
	_draw_floor(base)
	for w in WALLS[Game.room]:
		_draw_wall(w, base)
	for thing in _things():
		var at: Vector2 = thing.at
		match thing.type:
			"prop": _draw_prop(str(thing.kind), at)
			"puzzle_clue":
				_draw_prop("sign", at)
				Game.text(self, at + Vector2(-24, -31), "INDIZIO", Color("ffe8a3"), 12)
			"puzzle_piece":
				var piece := _puzzle_piece_info(str(thing.id))
				_draw_puzzle_piece(piece)
			"challenge":
				_draw_prop("sign", at)
				var label: String = {"calcetto": "CALCETTO", "memory": "MEMORY", "specchi": "SPECCHI", "lanterne": "LANTERNE"}.get(str(thing.id), "PROVA")
				Game.text(self, at + Vector2(-31, -48), label, Color("ffe36b"), 12)
				if Game.flags.has("challenge_%s" % str(thing.id)):
					Game.text(self, at + Vector2(-13, -56), "OK", Color("8ef0a2"), 12)
			"ada": Game.hero(self, at + Vector2(0, sin(t * 2.0) * 1.5), "Ada")
			"oreste":
				draw_rect(Rect2(at - Vector2(26, 10), Vector2(52, 14)), Color("5c3a28"))
				Game.hero(self, at + Vector2(0, -6 + sin(t * 2.5) * 1.5), "Oreste")
				Game.text(self, at + Vector2(-26, -50), "BOTTEGA", Color("ffe36b"), 13)
			"ricordo":
				var p := at + Vector2(0, -18 + sin(t * 3.0) * 4.0)
				var w := 7.0 * absf(cos(t * 2.0)) + 2.0
				draw_circle(p, 16, Color(0.6, 0.85, 1, 0.18))
				draw_rect(Rect2(p - Vector2(w, 9), Vector2(w * 2.0, 18)), Color("dff6ff"))
			"pix": Game.hero(self, at, "Pix", sin(t * 3.0) * 0.3)
			"forziere":
				var open: bool = Game.flags.has(thing.id)
				var lift := 0.0
				if open:
					lift = minf((t - opened.get(thing.id, -9.0)) * 40.0, 12.0)
				draw_rect(Rect2(at - Vector2(18, 20), Vector2(36, 20)), Color("8a5a2b"))
				draw_rect(Rect2(at - Vector2(19, 30 + lift), Vector2(38, 10)), Color("b07a45"))
				draw_rect(Rect2(at - Vector2(4, 22), Vector2(8, 9)), Color("ffd34d"))
				if open and t - opened.get(thing.id, -9.0) < 1.2:
					for i in 8:
						var q: Vector2 = at + Vector2(0, -24) + Vector2.from_angle(TAU * i / 8.0 + t * 3.0) * (t - opened[thing.id]) * 40.0
						draw_rect(Rect2(q, Vector2(4, 4)), Color("ffe36b"))
			"luce":
				draw_circle(at - Vector2(0, 20), 18 + sin(t * 4.0) * 3.0, Color(1, 0.83, 0.3, 0.25))
				draw_circle(at - Vector2(0, 20), 8, Color("ffd34d"))
			"nemico": Game.creature(self, at, thing.kinds[0], t, 2.0)
	for i in range(Game.party.size() - 1, -1, -1):
		var at: Vector2 = Game.pos if i == 0 else trail[i * 14]
		Game.hero(self, at, Game.party[i].name, step if walking else 0.0)
	_draw_shade()
	Game.text(self, Vector2(16, 36), NAMES[Game.room], Color.WHITE, 22)
	Game.text(self, Vector2(500, 36), "C: zaino", Color.GRAY, 15)
	Game.text(self, Vector2(500, 56), "Z: interagisci", Color("d9d4c8"), 13)
	if not lines.is_empty() and menu == null:
		_draw_dialog()
	if fade > 0.0:
		draw_rect(Rect2(0, 0, 640, 480), Color(0, 0, 0, fade))


func _puzzle_piece_info(piece_id: String) -> Dictionary:
	for piece in PUZZLES[Game.room].pieces:
		if str(piece.id) == piece_id:
			return piece
	return {}


func _draw_puzzle_piece(piece: Dictionary) -> void:
	if piece.is_empty():
		return
	var at: Vector2 = piece.at
	var piece_id: String = str(piece.id)
	var puzzle: Dictionary = PUZZLES[Game.room]
	var progress := int(Game.flags.get("puzzle_%d_progresso" % Game.room, 0))
	var active := Game.flags.has("puzzle_%d_completato" % Game.room)
	for i in mini(progress, puzzle.order.size()):
		if str(puzzle.order[i]) == piece_id:
			active = true
	draw_circle(at + Vector2(0, 3), 22, Color(0, 0, 0, 0.3))
	if active:
		draw_circle(at + Vector2(0, -13), 27 + sin(t * 4.0) * 2.0, Color(1.0, 0.85, 0.38, 0.22))
	var tint: Color = piece.color
	match str(piece.kind):
		"flower":
			draw_colored_polygon(PackedVector2Array([at + Vector2(-13, -21), at + Vector2(13, -21), at + Vector2(10, -2), at + Vector2(-10, -2)]), Color("a96a4a"))
			draw_line(at + Vector2(0, -20), at + Vector2(0, -38), Color("6fa85b"), 3.0)
			for i in 5:
				draw_circle(at + Vector2.from_angle(TAU * i / 5.0) * 8.0 + Vector2(0, -40), 5, tint)
			draw_circle(at + Vector2(0, -40), 4, Color("fff0a5"))
		"mushroom":
			draw_rect(Rect2(at + Vector2(-5, -23), Vector2(10, 22)), Color("e8d8b8"))
			draw_colored_polygon(PackedVector2Array([at + Vector2(-18, -23), at + Vector2(-13, -39), at + Vector2(0, -46), at + Vector2(13, -39), at + Vector2(18, -23)]), tint)
			draw_circle(at + Vector2(-7, -33), 3, Color("fff0d4"))
			draw_circle(at + Vector2(7, -36), 3, Color("fff0d4"))
		"book":
			draw_rect(Rect2(at + Vector2(-17, -34), Vector2(34, 30)), tint.darkened(0.25))
			draw_rect(Rect2(at + Vector2(-14, -32), Vector2(28, 25)), tint)
			draw_line(at + Vector2(0, -31), at + Vector2(0, -8), Color("f5e8c8"), 2.0)
			draw_line(at + Vector2(-10, -25), at + Vector2(-3, -25), Color("f5e8c8"), 1.0)
		"valve":
			draw_circle(at + Vector2(0, -23), 19, Color("3b424d"))
			draw_circle(at + Vector2(0, -23), 13, tint)
			draw_line(at + Vector2(0, -42), at + Vector2(0, -4), Color("d5d8d6"), 4.0)
			draw_line(at + Vector2(-18, -23), at + Vector2(18, -23), Color("d5d8d6"), 4.0)
		"candle":
			var tall := 29.0 if piece_id == "grande" else (17.0 if piece_id == "piccola" else 23.0)
			draw_rect(Rect2(at + Vector2(-7, -8 - tall), Vector2(14, tall)), tint)
			draw_line(at + Vector2(0, -8 - tall), at + Vector2(0, -13 - tall), Color("3a2932"), 2.0)
			draw_circle(at + Vector2(0, -18 - tall), 5 + sin(t * 8.0) * 1.0, Color("ffb84d"))
	Game.text(self, at + Vector2(-28, 14), str(piece.label), Color("fff0c4"), 12)


func _draw_prop(kind: String, at: Vector2) -> void:
	var leaf: Color = [Color("4c9b68"), Color("287b67"), Color("4d7894"), Color("b27a4d"), Color("66518e")][Game.room]
	draw_ellipse_placeholder(at)
	match kind:
		"tree":
			draw_rect(Rect2(at + Vector2(-8, -48), Vector2(16, 48)), Color("70482f"))
			draw_line(at + Vector2(0, -32), at + Vector2(-16, -47), Color("70482f"), 5.0)
			draw_line(at + Vector2(2, -36), at + Vector2(18, -52), Color("70482f"), 5.0)
			draw_circle(at + Vector2(-12, -55), 23, leaf.darkened(0.15))
			draw_circle(at + Vector2(12, -61), 25, leaf)
			draw_circle(at + Vector2(0, -76), 22, leaf.lightened(0.12))
			draw_circle(at + Vector2(-3, -60), 4, Color(1, 1, 1, 0.12))
		"pot":
			draw_colored_polygon(PackedVector2Array([at + Vector2(-15, -25), at + Vector2(15, -25), at + Vector2(11, -2), at + Vector2(-11, -2)]), Color("a95f46"))
			draw_rect(Rect2(at + Vector2(-17, -28), Vector2(34, 5)), Color("d18a63"))
			draw_line(at + Vector2(0, -28), at + Vector2(0, -48), Color("689957"), 3.0)
			draw_line(at + Vector2(0, -40), at + Vector2(-9, -49), Color("689957"), 3.0)
			draw_line(at + Vector2(0, -42), at + Vector2(10, -50), Color("689957"), 3.0)
			draw_circle(at + Vector2(-10, -50), 5, Color("e6a4b0"))
			draw_circle(at + Vector2(10, -51), 5, Color("e6a4b0"))
		"fountain":
			draw_circle(at + Vector2(0, -5), 28, Color("777f91"))
			draw_circle(at + Vector2(0, -7), 22, Color("2d6477"))
			draw_circle(at + Vector2(0, -8), 13, Color("59a9b5"))
			draw_rect(Rect2(at + Vector2(-5, -39), Vector2(10, 28)), Color("858da0"))
			draw_circle(at + Vector2(0, -41), 8, Color("aeb8bf"))
		"stump":
			draw_rect(Rect2(at + Vector2(-17, -25), Vector2(34, 24)), Color("765039"))
			draw_ellipse_placeholder(at + Vector2(0, -26))
			draw_circle(at + Vector2(0, -26), 16, Color("b17b50"))
			draw_circle(at + Vector2(0, -26), 10, Color("8a5e3d"))
		"flowers":
			for i in 5:
				var q := at + Vector2(-22 + i * 11, -8 - absf(sin(i * 2.0)) * 16)
				draw_line(q + Vector2(0, 18), q, Color("629b5d"), 2.0)
				draw_circle(q, 5, [Color("e9a1bd"), Color("f3d16f"), Color("b9a5e6")][i % 3])
		"shelf":
			draw_rect(Rect2(at + Vector2(-27, -58), Vector2(54, 58)), Color("593d34"))
			for i in 3:
				draw_rect(Rect2(at + Vector2(-23, -52 + i * 18), Vector2(46, 4)), Color("b17b50"))
				for j in 5:
					draw_rect(Rect2(at + Vector2(-20 + j * 9, -70 + i * 18), Vector2(7, 17)), [Color("8c4e60"), Color("4f7899"), Color("879b65"), Color("b58a54"), Color("75618f")][(i + j) % 5])
		"window":
			draw_rect(Rect2(at + Vector2(-30, -55), Vector2(60, 52)), Color("4a3c66"))
			draw_rect(Rect2(at + Vector2(-25, -50), Vector2(50, 42)), Color("172a53"))
			draw_line(at + Vector2(0, -50), at + Vector2(0, -8), Color("b7a3d8"), 3.0)
			draw_line(at + Vector2(-25, -29), at + Vector2(25, -29), Color("b7a3d8"), 3.0)
			for i in 5:
				draw_circle(at + Vector2(-17 + i * 8, -35 - (i % 2) * 7), 1.5, Color("f6e8a4"))
		"cart":
			draw_rect(Rect2(at + Vector2(-30, -30), Vector2(60, 23)), Color("835538"))
			draw_line(at + Vector2(-30, -30), at + Vector2(-43, -45), Color("b28a5d"), 4.0)
			draw_line(at + Vector2(30, -30), at + Vector2(43, -45), Color("b28a5d"), 4.0)
			draw_circle(at + Vector2(-20, -3), 8, Color("31313c"))
			draw_circle(at + Vector2(20, -3), 8, Color("31313c"))
			for i in 4:
				draw_circle(at + Vector2(-18 + i * 12, -36 - (i % 2) * 5), 5, Color("b4a08a"))
		"crystals":
			for i in 4:
				var x := -20.0 + i * 13.0
				var h := 25.0 + float((i * 7) % 15)
				draw_colored_polygon(PackedVector2Array([at + Vector2(x - 7, -2), at + Vector2(x - 4, -h + 8), at + Vector2(x, -h), at + Vector2(x + 7, -2)]), [Color("e0a45f"), Color("83c5c6"), Color("bd92d8"), Color("e7ce78")][i])
		"barrel":
			draw_rect(Rect2(at + Vector2(-18, -35), Vector2(36, 34)), Color("895b39"))
			draw_rect(Rect2(at + Vector2(-19, -31), Vector2(38, 5)), Color("c09157"))
			draw_rect(Rect2(at + Vector2(-19, -10), Vector2(38, 5)), Color("c09157"))
			draw_line(at + Vector2(-8, -33), at + Vector2(-8, -3), Color("5c382c"), 2.0)
			draw_line(at + Vector2(8, -33), at + Vector2(8, -3), Color("5c382c"), 2.0)
		"chair":
			draw_rect(Rect2(at + Vector2(-17, -40), Vector2(34, 9)), Color("8d5c42"))
			draw_rect(Rect2(at + Vector2(-15, -31), Vector2(30, 8)), Color("b17a50"))
			draw_line(at + Vector2(-12, -23), at + Vector2(-15, 0), Color("70452f"), 4.0)
			draw_line(at + Vector2(12, -23), at + Vector2(15, 0), Color("70452f"), 4.0)
		"portrait":
			draw_rect(Rect2(at + Vector2(-24, -68), Vector2(48, 65)), Color("ad8950"))
			draw_rect(Rect2(at + Vector2(-19, -63), Vector2(38, 55)), Color("31294a"))
			draw_circle(at + Vector2(0, -48), 10, Color("e3b58f"))
			draw_rect(Rect2(at + Vector2(-10, -38), Vector2(20, 25)), Color("8e779f"))
		"sign":
			draw_rect(Rect2(at + Vector2(-3, -27), Vector2(6, 27)), Color("79543a"))
			draw_rect(Rect2(at + Vector2(-23, -42), Vector2(46, 19)), Color("c39a5d"))
			draw_rect(Rect2(at + Vector2(-18, -37), Vector2(36, 9)), Color("ecd49a"))


func draw_ellipse_placeholder(at: Vector2) -> void:
	# Ombra pixelata condivisa per gli arredi.
	draw_rect(Rect2(at + Vector2(-18, -2), Vector2(36, 5)), Color(0, 0, 0, 0.18))


func _draw_dialog() -> void:
	var line: String = lines[0]
	var who := line.get_slice(":", 0)
	Game.box(self, Rect2(30, 340, 580, 120))
	var x := 52.0
	if line.contains(":") and PORTRAITS.has(who):
		var talk := sin(t * 14.0) * 2.0 if shown < line.length() else 0.0
		var tex: Texture2D = Game.Art.sprite(PORTRAITS[who])
		draw_texture_rect(tex, Rect2(Vector2(48, 358 + talk), tex.get_size() * 4.0), false)
		x = 140.0
	Game.paragraph(self, Vector2(x, 376), line.substr(0, int(shown)), 590 - x)
	if shown >= line.length():
		draw_rect(Rect2(580, 438 + sin(t * 6.0) * 3.0, 10, 10), Color("ffd34d"))


func _draw_floor(base: Color) -> void:
	draw_rect(Rect2(0, 0, 640, 480), base.darkened(0.45))
	# Piastrelle con variazioni fisse (niente sfarfallio).
	for x in range(0, 640, 32):
		for y in range(80, 480, 32):
			var n := absi(x * 7 + y * 13 + Game.room * 31) / 32 % 5
			var path: bool = y >= 240 and y < 304
			var col := base.lightened((0.14 if path else 0.02) + n * 0.012)
			draw_rect(Rect2(x + 1, y + 1, 30, 30), col)
			if n == 0:
				draw_rect(Rect2(x + 8, y + 20, 4, 4), col.lightened(0.15))
				draw_rect(Rect2(x + 20, y + 8, 4, 4), col.darkened(0.2))
	# Parete di fondo con decorazioni diverse per area.
	for x in range(0, 640, 48):
		var p := Vector2(x + 24, 78)
		draw_rect(Rect2(x, 52, 46, 28), base.lightened(0.18))
		match Game.room:
			1:
				draw_rect(Rect2(p.x - 4, p.y - 26, 8, 26), Color("2b1d1a"))
				draw_colored_polygon(PackedVector2Array([p + Vector2(-20, -16), p + Vector2(0, -56), p + Vector2(20, -16)]), Color("1f5a55"))
			2:
				for i in 7:
					draw_rect(Rect2(x + 4 + i * 6, 56, 4, 20), [Color("8a2533"), Color("2269b8"), Color("3f6b45")][(i + x / 48) % 3])
			3:
				draw_colored_polygon(PackedVector2Array([p + Vector2(-10, 0), p + Vector2(0, -24 - x % 96 / 6), p + Vector2(10, 0)]), Color("c9823a"))
			_:
				draw_rect(Rect2(p.x - 3, p.y - 22, 6, 18), Color("f0e6c8"))
				draw_circle(p + Vector2(0, -26), 4.0 + sin(t * 8.0 + x) * 1.0, Color("ff8a2a") if Game.room == 0 else Color("7a62c8"))


func _draw_wall(w: Rect2, base: Color) -> void:
	draw_rect(w.grow(3), Color("0b0714"))
	draw_rect(w, base.lightened(0.22))
	for y in range(int(w.position.y) + 18, int(w.end.y), 14):
		draw_line(Vector2(w.position.x, y), Vector2(w.end.x, y), base.darkened(0.2), 2.0)
		for x in range(int(w.position.x) + (10 if y % 28 < 14 else 24), int(w.end.x), 28):
			draw_line(Vector2(x, y), Vector2(x, minf(y + 14, w.end.y)), base.darkened(0.2), 2.0)
	draw_rect(Rect2(w.position, Vector2(w.size.x, 16)), base.lightened(0.45))


func _draw_shade() -> void:
	# Penombra ai bordi e scintille che salgono.
	for i in 6:
		draw_rect(Rect2(i * 8, i * 8, 640 - i * 16, 480 - i * 16), Color(0, 0, 0, 0.09), false, 8.0)
	for i in 24:
		var p := Vector2(fmod(i * 97.0 + sin(t + i) * 14.0, 640.0), 480.0 - fmod(i * 53.0 + t * 16.0, 440.0))
		draw_rect(Rect2(p.round(), Vector2(3, 3)), Color(1, 0.85, 0.45, 0.45) if Game.room == 0 else Color(0.6, 0.55, 1, 0.35))
