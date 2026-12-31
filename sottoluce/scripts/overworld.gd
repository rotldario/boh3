extends Node2D
## Esplorazione dall'alto: cinque capitoli e un'area epilogo, con dialoghi, puzzle e interazioni.

signal encounter(id: String, kinds: Array)
signal challenge_requested(id: String)

const NAMES := ["1. Piazza dei Lumi", "2. Bosco d'Inchiostro", "3. Biblioteca Allagata", "4. Miniera degli Stoppini", "5. Torre Spenta", "6. Giardino dell'Alba", "7. Osservatorio delle Radici"]
const COLORS := [Color("2a2450"), Color("10262b"), Color("14233f"), Color("2e2018"), Color("1d1226"), Color("496a50"), Color("294957")]
const Menu := preload("res://scripts/menu.gd")
const PORTRAITS := {"Nina": "Nina", "Bruno": "Bruno", "Pix": "Pix", "Ada": "Ada", "Oreste": "Oreste", "Orsolo": "Custode", "Archivista": "Archivista", "Talpone": "Talpone", "Tilde": "Tilde"}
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
## Cinque semi di lucciola: una missione secondaria esplorativa, salvata con le altre bandiere.
const FIREFLY_SEEDS := [
	{"id": "seme_piazza", "name": "Seme del crepuscolo", "at": Vector2(55, 190), "line": "Tra le pietre della piazza pulsa un seme caldo."},
	{"id": "seme_bosco", "name": "Seme del muschio", "at": Vector2(455, 300), "line": "Una lucciola protegge un seme nascosto tra le radici."},
	{"id": "seme_biblioteca", "name": "Seme delle pagine", "at": Vector2(570, 270), "line": "Un seme azzurro è incastrato tra due mattoni bagnati."},
	{"id": "seme_miniera", "name": "Seme della brace", "at": Vector2(300, 285), "line": "Un seme dorato brilla accanto a una vena di quarzo."},
	{"id": "seme_torre", "name": "Seme dell'alba", "at": Vector2(280, 415), "line": "Un seme argentato riposa ai piedi della vecchia torre."},
]
## Piccola missione dell'epilogo: tre petali da riportare a Tilde.
const EPILOGUE_FLOWERS := [
	{"id": "petalo_alba_1", "name": "Petalo del mattino", "at": Vector2(155, 315)},
	{"id": "petalo_alba_2", "name": "Petalo del mezzogiorno", "at": Vector2(320, 365)},
	{"id": "petalo_alba_3", "name": "Petalo del tramonto", "at": Vector2(470, 315)},
]
## Frammenti della missione post-game nell'Osservatorio delle Radici.
const ECHO_FRAGMENTS := [
	{"id": "eco_radice_1", "name": "Eco del primo ricordo", "at": Vector2(135, 340), "line": "Una voce racconta il giorno in cui la torre fu costruita."},
	{"id": "eco_radice_2", "name": "Eco della promessa", "at": Vector2(320, 380), "line": "Un frammento conserva la promessa di Orsolo a sua figlia."},
	{"id": "eco_radice_3", "name": "Eco del ritorno", "at": Vector2(505, 340), "line": "Qui risuona la risata di Tilde quando vide la luce da lontano."},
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
	[Rect2(205, 95, 78, 28), Rect2(355, 95, 78, 28), Rect2(210, 405, 70, 24), Rect2(365, 405, 70, 24)],
	[Rect2(95, 105, 70, 28), Rect2(475, 105, 70, 28), Rect2(95, 405, 70, 28), Rect2(475, 405, 70, 28)],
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
	[
		{"id": "albero_giardino", "kind": "tree", "at": Vector2(85, 175), "lines": ["Un albero giovane, nato dove prima c'era solo pietra.", "Tra le foglie brillano piccole luci dorate."], "repeat": ["Le foglie frusciano come una ninna nanna."]},
		{"id": "laghetto_giardino", "kind": "pond", "at": Vector2(555, 250), "lines": ["Un laghetto limpido riflette la torre e il cielo.", "Per la prima volta, il riflesso non è oscurato dall'inchiostro."], "repeat": ["Una lucciola sfiora l'acqua e disegna un cerchio luminoso."]},
		{"id": "panchina_giardino", "kind": "chair", "at": Vector2(300, 125), "lines": ["Una panchina di legno chiaro, appena riparata.", "Qualcuno ha inciso due nomi: Orsolo e Tilde."], "repeat": ["La panchina è tiepida al sole."]},
		{"id": "aiuola_giardino", "kind": "flowers", "at": Vector2(90, 390), "lines": ["Fiori mai visti prima crescono tra le pietre.", "I petali si aprono quando la luce li tocca."], "repeat": ["I fiori seguono il sole, finalmente libero."]},
		{"id": "stele_giardino", "kind": "sign", "at": Vector2(540, 390), "lines": ["Una stele reca una frase: «La luce è più forte quando viene condivisa»."], "repeat": ["La frase è diventata il motto del giardino."]},
	],
	[
		{"id": "radici_osservatorio", "kind": "tree", "at": Vector2(220, 205), "lines": ["Un albero antico si è intrecciato attorno a un cerchio di pietra.", "Sulla corteccia compaiono parole quando la luce le sfiora."], "repeat": ["Le radici vibrano piano: sembrano ricordare ogni passo."]},
		{"id": "cristalli_osservatorio", "kind": "crystals", "at": Vector2(555, 260), "lines": ["Cristalli trasparenti crescono tra le radici.", "Dentro ciascuno si muove una piccola immagine del passato."], "repeat": ["Le immagini nei cristalli cambiano a ogni sguardo."]},
		{"id": "specchio_osservatorio", "kind": "window", "at": Vector2(85, 260), "lines": ["Una lastra levigata riflette un cielo che non esiste più.", "Per un istante vedi la torre com'era prima che si spegnesse."], "repeat": ["Il riflesso ora mostra il giardino in fiore."]},
		{"id": "fiori_osservatorio", "kind": "flowers", "at": Vector2(320, 430), "lines": ["Piccoli fiori argentati crescono lungo il sentiero.", "Si aprono quando qualcuno pronuncia un ricordo felice."], "repeat": ["I fiori si inclinano verso la luce."]},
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
	["La torre non è più una prigione: la sua luce ha fatto nascere un giardino.", "Tilde: Papà, guarda! Anche le cose dimenticate possono ricominciare a fiorire.", "Nina: Questo posto sarà il nostro nuovo inizio."],
	["Oltre il giardino si apre un sentiero che non compariva sulle vecchie mappe.", "Le radici formano un osservatorio naturale, pieno di voci e ricordi sospesi.", "Una presenza antica sembra aspettare che qualcuno raccolga tre echi."],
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
	if Game.room == 5:
		list.append({"type": "tilde", "at": Vector2(290, 220)})
		list.append({"type": "orsolo", "at": Vector2(390, 220)})
		list.append({"type": "luce", "at": Vector2(70, 150)})
		for flower in EPILOGUE_FLOWERS:
			if not Game.flags.has(str(flower.id)):
				list.append({"type": "epilogue_flower", "id": str(flower.id), "name": str(flower.name), "at": flower.at})
	if Game.room == 6:
		list.append({"type": "radice_antica", "at": Vector2(320, 230)})
		list.append({"type": "luce", "at": Vector2(65, 150)})
		if Game.flags.has("eco_ricerca_avviata"):
			for fragment in ECHO_FRAGMENTS:
				if not Game.flags.has(str(fragment.id)):
					list.append({"type": "eco_fragment", "id": str(fragment.id), "name": str(fragment.name), "line": str(fragment.line), "at": fragment.at})
	for prop in SCENERY[Game.room]:
		list.append({"type": "prop", "id": prop.id, "kind": prop.kind, "at": prop.at, "lines": prop.lines, "repeat": prop.repeat})
	if Game.room < FIREFLY_SEEDS.size():
		var seed: Dictionary = FIREFLY_SEEDS[Game.room]
		if not Game.flags.has(str(seed.id)):
			list.append({"type": "firefly_seed", "id": str(seed.id), "name": str(seed.name), "line": str(seed.line), "at": seed.at})
	if Game.room < 5:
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
	if Game.room == 4 and not Game.flags.has("epilogo_sbloccato"):
		return ["La soglia oltre la torre è ancora chiusa.", "Prima devi affrontare il Custode e assistere al suo ultimo racconto."]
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
	if Game.pos.x >= 622 and Game.room < 5:
		var exit_blocked: bool = _blocked()
		if Game.room == 4 and Game.flags.has("epilogo_sbloccato"):
			exit_blocked = false
		if exit_blocked or (Game.room == 4 and not Game.flags.has("epilogo_sbloccato")):
			Game.pos.x = 590
			say(_blocked_lines())
			return
		to += 1
		Game.pos.x = 30
	elif Game.pos.x >= 622 and Game.room == 5:
		if Game.flags.has("mantello_alba_ottenuto"):
			to = 6
			Game.pos.x = 30
		else:
			Game.pos.x = 590
			say(["Il sentiero è avvolto da radici luminose.", "Tilde pensa che il Mantello dell'Alba possa aprire il passaggio."])
	elif Game.pos.x >= 622 and Game.room == 6:
		Game.pos.x = 590
		say(["Oltre l'Osservatorio non c'è un altro sentiero.", "Le voci ti invitano a tornare al Giardino dell'Alba."])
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
			say(["Ada: La torre dorme, bambini miei.", "Ada: Se qualcuno vi sbarra la strada, non serve sempre picchiare.", "Ada: Riempite la PIETÀ con AGISCI, poi RISPARMIA.", "Ada: ANALIZZA svela quale S-Azione convince ciascuna creatura.", "Ada: E Orsolo, il Custode... salutatelo da parte mia.", "Ada: Aveva una figlia, credo. Com'è che non ricordo il suo nome?", "Ada: Cercate i ricordi che luccicano. Sono cinque.", "Ada: Ho sentito parlare anche di cinque semi di lucciola, uno in ogni luogo. Riuniteli e forse nascerà qualcosa di speciale.", "Ada: Oreste vende armi e armature. Con C apri lo zaino."])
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
		"firefly_seed":
			_collect_firefly_seed(thing)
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
		"tilde":
			_talk_to_tilde()
		"orsolo":
			if Game.flags.has("mantello_alba_ottenuto"):
				say(["Orsolo: Non pensavo che avrei mai rivisto questo giardino.", "Orsolo: Ora posso restare qui senza aspettare qualcuno nel buio.", "Tilde: E non dovrai più aspettare da solo, papà."])
			else:
				say(["Orsolo: La luce ha trovato una strada nuova.", "Orsolo: Aiuta Tilde a raccogliere i tre petali: sono spuntati solo dopo la fine del buio."])
		"epilogue_flower":
			_collect_epilogue_flower(thing)
		"radice_antica":
			_talk_to_ancient_root()
		"eco_fragment":
			_collect_echo_fragment(thing)


func _talk_to_tilde() -> void:
	var count: int = int(Game.flags.get("petali_alba", 0))
	if count >= EPILOGUE_FLOWERS.size() and not Game.flags.has("mantello_alba_ottenuto"):
		Game.flags["mantello_alba_ottenuto"] = true
		Game.gear.append("Mantello dell'alba")
		Game.lumen += 75
		var saved: bool = Game.save_game()
		say(["Tilde: Hai ritrovato tutti e tre i petali!", "Tilde: Vorrei che tenessi questo mantello: è fatto con la prima luce del giardino.", "Ottenete il Mantello dell'alba (DIF +8) e 75 lumen.", "Partita salvata." if saved else "Ricompensa ottenuta; il salvataggio automatico non è riuscito."])
	elif count >= EPILOGUE_FLOWERS.size():
		say(["Tilde: Il giardino è completo. Grazie per avermi aiutata.", "Tilde: Ora possiamo scrivere una storia nuova."])
	else:
		say(["Tilde: Questo giardino è nato dalla luce della torre.", "Tilde: Mi aiuti a trovare i tre petali che sono sbocciati?", "Petali raccolti: %d/3." % count])


func _collect_epilogue_flower(flower: Dictionary) -> void:
	var flower_id: String = str(flower.id)
	if Game.flags.has(flower_id):
		say(["Hai già raccolto questo petalo."])
		return
	Game.flags[flower_id] = true
	var count: int = int(Game.flags.get("petali_alba", 0)) + 1
	Game.flags["petali_alba"] = count
	Game.lumen += 15
	var saved: bool = Game.save_game()
	Game.sfx("win")
	if count >= EPILOGUE_FLOWERS.size():
		say(["Raccogli l'ultimo petalo: il giardino si illumina tutto insieme!", "Hai trovato tutti i petali. Torna da Tilde per mostrarli.", "Petali raccolti: 3/3. +15 lumen.", "Partita salvata." if saved else "Il petalo è stato raccolto, ma il salvataggio non è riuscito."])
	else:
		say(["Raccogli %s." % str(flower.name), "Petali raccolti: %d/3. +15 lumen." % count, "Partita salvata." if saved else "Petalo raccolto; il salvataggio non è riuscito."])


func _talk_to_ancient_root() -> void:
	var count: int = int(Game.flags.get("eco_raccolti", 0))
	if not Game.flags.has("eco_ricerca_avviata"):
		Game.flags["eco_ricerca_avviata"] = true
		var saved_start: bool = Game.save_game()
		say(["Radice antica: Vi aspettavo. Sono la memoria di questo luogo.", "Radice antica: Tre echi si sono dispersi quando la torre è tornata a brillare.", "Radice antica: Raccoglieteli e riportateli qui: vi mostrerò ciò che la luce ha salvato.", "La ricerca degli echi è iniziata.", "Partita salvata." if saved_start else "Ricerca iniziata; il salvataggio non è riuscito."])
	elif count >= ECHO_FRAGMENTS.size() and not Game.flags.has("anello_voci_ottenuto"):
		Game.flags["anello_voci_ottenuto"] = true
		Game.gear.append("Anello delle voci")
		Game.lumen += 100
		Game.sfx("win")
		var saved_reward: bool = Game.save_game()
		say(["Radice antica: Ora le tre voci possono riposare insieme.", "Un filo di luce si avvolge al tuo dito.", "Ottenete l'Anello delle voci (DIF +10) e 100 lumen!", "Partita salvata." if saved_reward else "Ricompensa ottenuta, ma il salvataggio non è riuscito."])
	elif Game.flags.has("anello_voci_ottenuto"):
		say(["Radice antica: I ricordi non sono catene. Sono sentieri che possiamo scegliere di percorrere.", "L'Osservatorio resterà qui, anche quando te ne andrai."])
	else:
		say(["Radice antica: Gli echi sono ancora sparsi tra le radici.", "Echi raccolti: %d/3." % count])


func _collect_echo_fragment(fragment: Dictionary) -> void:
	var fragment_id: String = str(fragment.id)
	if Game.flags.has(fragment_id):
		say(["Questo ricordo è già tornato alla Radice antica."])
		return
	Game.flags[fragment_id] = true
	var count: int = int(Game.flags.get("eco_raccolti", 0)) + 1
	Game.flags["eco_raccolti"] = count
	Game.lumen += 15
	Game.sfx("win")
	var saved_fragment: bool = Game.save_game()
	if count >= ECHO_FRAGMENTS.size():
		say([str(fragment.line), "Il terzo eco si ricongiunge agli altri: una voce completa risuona nell'Osservatorio.", "Echi raccolti: 3/3. +15 lumen.", "Torna alla Radice antica per ricevere la ricompensa.", "Partita salvata." if saved_fragment else "Frammento raccolto, ma il salvataggio non è riuscito."])
	else:
		say([str(fragment.line), "Echi raccolti: %d/3. +15 lumen." % count, "Partita salvata." if saved_fragment else "Frammento raccolto, ma il salvataggio non è riuscito."])


func _collect_firefly_seed(seed: Dictionary) -> void:
	var seed_id: String = str(seed.id)
	if Game.flags.has(seed_id):
		say(["Hai già raccolto questo seme."])
		return
	Game.flags[seed_id] = true
	var count: int = int(Game.flags.get("semi_lucciole", 0)) + 1
	Game.flags["semi_lucciole"] = count
	Game.sfx("win")
	var final_reward: bool = count >= FIREFLY_SEEDS.size() and not Game.flags.has("amuleto_lucciole_ottenuto")
	if final_reward:
		Game.flags["amuleto_lucciole_ottenuto"] = true
		Game.gear.append("Amuleto delle lucciole")
		Game.lumen += 60
	var saved: bool = Game.save_game()
	if final_reward:
		say([
			str(seed.line),
			"I cinque semi si riuniscono: nasce un piccolo giardino di luce!",
			"Ottenete l'Amuleto delle lucciole (DIF +5) e 60 lumen.",
			"Partita salvata." if saved else "Non è stato possibile salvare: usa una luce di riposo.",
		])
	else:
		say([
			str(seed.line),
			"Raccolto: %s (%d/5)." % [str(seed.name), count],
			"Il seme è stato salvato." if saved else "Seme raccolto; il salvataggio automatico non è riuscito.",
		])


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
			say(["Un piccolo bagliore conferma la scelta.", "Sequenza corretta: %d/3." % prog

... [Content truncated]