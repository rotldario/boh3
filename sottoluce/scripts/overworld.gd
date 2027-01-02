extends Node2D
## Esplorazione dall'alto: aree, dialoghi, puzzle, forzieri, salvataggio e nemici.

signal encounter(id: String, kinds: Array)
signal challenge_requested(id: String)

const NAMES := ["1. Piazza dei Lumi", "2. Bosco d'Inchiostro", "3. Biblioteca Allagata", "4. Miniera degli Stoppini", "5. Torre Spenta", "6. Giardino dell'Alba", "7. Osservatorio delle Radici", "Borgo dei Lucchetti", "8. Campanile Sospeso", "9. Labirinto delle Radici", "10. Molo delle Maree", "11. Grotta di Sale", "12. Faro Sommerso", "13. Santuario delle Maree"]
const COLORS := [Color("2a2450"), Color("10262b"), Color("14233f"), Color("2e2018"), Color("1d1226"), Color("29463d"), Color("182f3d"), Color("3a2a2e"), Color("27364b"), Color("173a32"), Color("214256"), Color("153b46"), Color("101d38"), Color("123844")]
const Menu := preload("res://scripts/menu.gd")
const Mappa := preload("res://scripts/mappa.gd")
## Punto di arrivo del viaggio rapido, area per area.
const ARRIVALS := [Vector2(270, 365), Vector2(40, 265), Vector2(40, 265), Vector2(40, 265), Vector2(40, 265),
	Vector2(575, 270), Vector2(130, 285), Vector2(110, 290), Vector2(120, 265), Vector2(50, 400),
	Vector2(55, 270), Vector2(135, 265), Vector2(135, 265), Vector2(65, 265)]
const Grimaldello := preload("res://scripts/grimaldello.gd")
const Furtivo := preload("res://scripts/furtivo.gd")
const Lab := preload("res://scripts/laboratorio.gd")
const HOUSES := ["Madama Filanda", "Corvo Postino", "Fornace", "Carillon", "Riflesso"]
const HOUSE_PRIZES := ["Zuppa di stelle", "Candela fenice", "Bomba di cera", "Tè di luna", "Candela fenice"]
const BORGO_SIGN := Vector2(270, 325)
var empty_house := -1
const Enigmi := preload("res://scripts/enigmi.gd")
const Labirinto := preload("res://scripts/labirinto.gd")
const Pesca := preload("res://scripts/pesca.gd")
## Attività: stanza, posizione, scritta.
const ACTIVITIES := {"arena": [0, Vector2(65, 145), "ARENA"], "labirinto": [1, Vector2(165, 255), "LABIRINTO"], "pesca": [10, Vector2(320, 390), "PESCA"]}
const SEA_GLASS_POSITIONS: Array[Vector2] = [Vector2(275, 350), Vector2(360, 335), Vector2(360, 445)]
const WAVES := [["Goccia", "Falena"], ["Tomo", "Ragno"], ["Candelotto", "Pipistrello"], ["Lucciola", "Lanterna Errante"], ["Eco di Vetro", "Lanterna Errante"], ["Spettro di Cera", "Eco di Vetro"], ["Lucciola", "Talpone"], ["Archivista", "Custode"]]
## Una stele per area: posizione, oggetto in premio, lumen.
const STELE := [[Vector2(225, 435), "Pane caldo", 40], [Vector2(455, 430), "Tè di luna", 45], [Vector2(435, 325), "Zuppa di stelle", 50], [Vector2(205, 435), "Bomba di cera", 55], [Vector2(435, 140), "Candela fenice", 60]]
const PORTRAITS := {"Nina": "Nina", "Bruno": "Bruno", "Pix": "Pix", "Ada": "Ada", "Oreste": "Oreste", "Orsolo": "Custode", "Archivista": "Archivista", "Talpone": "Talpone", "Tilde": "Ada", "Ombra di Marea": "Ombra di Marea", "Sirena di Corallo": "Sirena di Corallo"}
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
	"marea_granchio": ["Il Granchio di Sale si ritira tra i cristalli.", "Il Riccio di Corallo difende ancora il sentiero verso il faro."],
	"marea_riccio": ["Il Riccio di Corallo si ritrae nel giardino sommerso.", "Nina: Il passaggio verso il faro ora è libero."],
	"faro_medusa": ["La Medusa di Vetro spegne i suoi tentacoli taglienti.", "Un Nautilo Abissale continua a proteggere la lanterna."],
	"faro_nautilo": ["Il Nautilo Abissale si nasconde tra le pietre.", "Una presenza si desta nel fascio della lanterna: l'Ombra di Marea.", "La luce del faro illumina di nuovo la via verso il Molo."],
	"faro_ombra": ["L'Ombra di Marea si dissolve nel fascio della lanterna.", "La luce del faro ora può raggiungere anche gli abissi più profondi."],
	"santuario_sirena": ["Sirena di Corallo: Il canto non deve più imprigionare nessuno.", "Il Santuario si illumina: ottenete la Corona della Sirena (DIF +12).", "Le correnti ora guidano i ricordi verso casa."],
}

const WALLS := [
	[Rect2(250, 90, 140, 90), Rect2(440, 340, 110, 60), Rect2(448, 128, 16, 96), Rect2(576, 128, 16, 96), Rect2(464, 128, 112, 16), Rect2(464, 208, 50, 16), Rect2(536, 208, 40, 16)],
	[Rect2(150, 90, 70, 120), Rect2(150, 330, 70, 100), Rect2(420, 90, 60, 100)], # Rimosso il muro in basso a destra: bloccava la Lucciola e impediva di raggiungerla.
	[Rect2(120, 90, 40, 120), Rect2(260, 320, 40, 120), Rect2(400, 90, 40, 120)],
	[Rect2(90, 330, 120, 70), Rect2(230, 110, 90, 80), Rect2(430, 340, 90, 80)],
	[Rect2(180, 100, 40, 90), Rect2(180, 320, 40, 90), Rect2(360, 100, 40, 90), Rect2(360, 320, 40, 90)],
	[], # Il Giardino dell'Alba è uno spazio aperto dopo il boss finale.
	[Rect2(165, 105, 90, 58), Rect2(405, 105, 90, 58), Rect2(265, 305, 110, 30)], # Resti dell'osservatorio.
	[Rect2(44, 100, 72, 70), Rect2(164, 100, 72, 70), Rect2(284, 100, 72, 70), Rect2(404, 100, 72, 70), Rect2(524, 100, 72, 70)], # Borgo.
	[Rect2(258, 105, 124, 48), Rect2(125, 290, 88, 34), Rect2(427, 290, 88, 34)], # Campanile Sospeso.
	[Rect2(120, 100, 18, 250), Rect2(250, 190, 18, 250), Rect2(380, 100, 18, 250), Rect2(510, 190, 18, 250)], # Labirinto delle Radici.
	[Rect2(0, 325, 260, 18), Rect2(380, 325, 260, 18), Rect2(250, 325, 12, 115), Rect2(378, 325, 12, 115)], # Molo e scogliera.
	[Rect2(115, 115, 42, 105), Rect2(245, 300, 54, 72), Rect2(485, 115, 52, 118)],
	[Rect2(145, 105, 46, 120), Rect2(290, 300, 60, 45), Rect2(455, 105, 48, 120)],
	[Rect2(125, 120, 42, 112), Rect2(470, 120, 42, 112), Rect2(255, 350, 130, 28)],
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
		{"id": "albero_alba", "kind": "tree", "at": Vector2(110, 385), "lines": ["Un albero dalle foglie dorate cresce al centro del giardino.", "Sulla corteccia sono incisi i nomi di Nina, Bruno e Pix."], "repeat": ["Le foglie brillano come piccole lanterne. A casa, finalmente."]},
		{"id": "fontana_alba", "kind": "fountain", "at": Vector2(320, 300), "lines": ["L'acqua della fontana riflette un cielo che qui non esisteva prima.", "Una moneta sul fondo sembra aspettare un desiderio."], "repeat": ["L'acqua scorre piano. Non c'è più nessuna ombra nel riflesso."]},
		{"id": "fiori_alba", "kind": "flowers", "at": Vector2(525, 385), "lines": ["Piccoli fiori color miele spuntano tra le pietre.", "Una lucciola si posa su un petalo e resta lì, tranquilla."], "repeat": ["I fiori si muovono appena nella brezza del mattino."]},
		{"id": "panchina_alba", "kind": "chair", "at": Vector2(500, 175), "lines": ["Una panchina di legno appena restaurata.", "C'è spazio per tutto il gruppo: nessuno deve più vegliare da solo."], "repeat": ["La panchina è calda al sole. È un buon posto per riposare."]},
	],
	[
		{"id": "colonne_osservatorio", "kind": "crystals", "at": Vector2(115, 370), "lines": ["Le colonne sono avvolte da radici luminose.", "Sulle pietre compaiono costellazioni che non esistono più."], "repeat": ["Le costellazioni cambiano lentamente, come se respirassero."]},
		{"id": "vasca_osservatorio", "kind": "fountain", "at": Vector2(520, 365), "lines": ["Una vasca raccoglie la luce che filtra dalle radici.", "L'acqua riflette una notte piena di stelle."], "repeat": ["Nell'acqua si vede una piccola luce in più."]},
		{"id": "albero_osservatorio", "kind": "tree", "at": Vector2(320, 120), "lines": ["Le radici di questo albero attraversano il pavimento di pietra.", "Forse arrivano fino al cuore della torre."], "repeat": ["Il tronco vibra piano, come una corda musicale."]},
	],
	[], # Il Borgo ha arredi e case disegnati direttamente.
	[
		{"id": "ruota_campanile", "kind": "gear", "at": Vector2(105, 370), "lines": ["Una ruota dentata grande quanto una porta.", "I denti sono consumati, ma il meccanismo può ancora muoversi."], "repeat": ["La ruota gira di un millimetro e si ferma con un clic."]},
		{"id": "corda_campanile", "kind": "rope", "at": Vector2(535, 370), "lines": ["Una corda spessa scende dal soffitto.", "È intrecciata con fili d'argento: deve servire alla campana."], "repeat": ["La corda vibra con un rintocco molto lontano."]},
		{"id": "finestra_campanile", "kind": "window", "at": Vector2(320, 82), "lines": ["Da questa finestra si vedono tutte le luci del borgo.", "Anche la più piccola finestra sembra una stella."], "repeat": ["Il borgo brilla in silenzio, molto più in basso."]},
	],
	[
		{"id": "radici_labirinto", "kind": "tree", "at": Vector2(80, 145), "lines": ["Le radici si intrecciano come mura vive.", "Una lanterna indica la strada solo a chi osserva con calma."], "repeat": ["Le radici si muovono appena, ma il sentiero resta aperto."]},
	],
	[],
	[
		{"id": "cristalli_sale", "kind": "crystals", "at": Vector2(205, 155), "lines": ["Cristalli bianchi crescono dalla roccia salata.", "Al loro interno si muove una luce azzurra."], "repeat": ["Il sale brilla come neve sotto la marea."]},
		{"id": "vasca_sale", "kind": "fountain", "at": Vector2(525, 385), "lines": ["Una pozza lascia intravedere il fondale.", "Qualcuno ha inciso una freccia verso il faro."], "repeat": ["La pozza riflette una luce che viene dal basso."]},
	],
	[
		{"id": "lanterna_faro", "kind": "window", "at": Vector2(320, 125), "lines": ["La lanterna sommersa è avvolta in vetro azzurro.", "Anche spenta, indica ancora la strada di casa."], "repeat": ["Il vetro si illumina per un istante al vostro passaggio."]},
		{"id": "ancora_faro", "kind": "gear", "at": Vector2(520, 385), "lines": ["Una vecchia ancora è incastrata tra le pietre.", "Sul ferro si è formato uno strato di sale scintillante."], "repeat": ["L'ancora non si muove, ma la catena vibra piano."]},
	],
	[
		{"id": "conchiglia_santuario", "kind": "fountain", "at": Vector2(320, 145), "lines": ["Una conchiglia gigantesca custodisce il centro del Santuario.", "Il suo interno pulsa al ritmo delle correnti."], "repeat": ["Un'eco gentile risponde al vostro respiro."]},
		{"id": "colonna_santuario", "kind": "crystals", "at": Vector2(540, 365), "lines": ["Le colonne coralline sembrano cresciute attorno a un'antica melodia.", "Ogni venatura conserva una voce del mare."], "repeat": ["Le venature brillano quando la corrente cambia."]},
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
	5: {
		"title": "Epilogo", "clue_at": Vector2(-1000, -1000),
		"clue": [], "order": [], "reward": "", "lumen": 0, "pieces": []
	},
	6: {
		"title": "Osservatorio delle Radici", "clue_at": Vector2(-1000, -1000),
		"clue": [], "order": [], "reward": "", "lumen": 0, "pieces": []
	},
}
const STORY := [
	["La luce della torre si è spenta stanotte.", "Ogni cosa che nessuno ricorda sta diventando inchiostro.", "Nina: Ieri la torre brillava. Che cosa è successo?", "Bruno: Non lo so. Ma non mi ricordo nemmeno il nome del Custode.", "Bruno: Andiamo a vedere. Prima parliamo con nonna Ada."],
	["Bruno: Gli alberi colano... e quel ronzio?", "Nina sente una voce: «Lasciatemi dormire»."],
	["Migliaia di libri galleggiano senza parole.", "Pix: Le storie si stanno cancellando. L'Archivista ha il primo frammento della Fiamma."],
	["Qui si fabbricavano gli stoppini della torre.", "Bruno: Mio padre lavorava qui. Non mi ricordo più il suo viso...", "Il secondo frammento brilla in fondo, sotto il Talpone."],
	["Una sedia, mille candele consumate, un uomo stanco.", "Orsolo: Ho vegliato cent'anni. Nessuno è mai salito a salutarmi.", "Orsolo: Se il buio si prende i ricordi, non farà più male."],
	["Il Giardino dell'Alba è finalmente in pace.", "Tilde: Papà, questa volta restiamo insieme.", "Orsolo: Non devo più tenere accesa la torre da solo. Grazie, ragazzi."],
	["Un sentiero di radici conduce a un osservatorio dimenticato.", "La torre non custodiva soltanto ricordi: custodiva anche le voci di chi li aveva perduti.", "Una presenza antica vi invita ad ascoltare."],
	["Il Borgo dei Lucchetti vive di piccoli segreti: cinque case, un magazzino e un vecchio orologiaio."],
	["Il Campanile Sospeso domina il borgo da un luogo che non compare su nessuna mappa.", "Tre rintocchi sono rimasti intrappolati negli ingranaggi.", "Quando la campana suonerà di nuovo, il borgo ritroverà il proprio ritmo."],
	["Un passaggio tra le radici conduce a un labirinto che cambia con la luce.", "Una chiave riposa nel cuore del sentiero; oltre il cancello c'è una ricompensa."],
	["Il Molo delle Maree profuma di legno bagnato e alghe.", "Da qui la lenza raggiunge acque più profonde: forse nuotano nuove specie."],
	["La Grotta di Sale custodisce cristalli nati dal mare e una luce che pulsa nel buio.", "Qualcosa si muove tra le rocce: il granchio non sembra voler lasciar passare nessuno."],
	["Sotto le onde, il vecchio faro continua a brillare.", "Una medusa di vetro protegge la lanterna sommersa. Nel suo fascio si muove un'Ombra di Marea."],
	["Oltre il fascio del faro si apre il Santuario delle Maree.", "Le correnti custodiscono una voce antica, intrappolata in un canto di corallo."],
]
const FOES := {
	1: [["e1", ["Goccia"], Vector2(300, 260)], ["e2", ["Goccia", "Falena"], Vector2(540, 260)], ["e9", ["Lucciola"], Vector2(430, 390)]],
	2: [["e3", ["Tomo"], Vector2(210, 260)], ["e4", ["Ragno", "Tomo"], Vector2(350, 240)], ["boss_libri", ["Archivista"], Vector2(540, 265)]],
	3: [["e5", ["Candelotto", "Pipistrello"], Vector2(190, 250)], ["e6", ["Ragno", "Candelotto"], Vector2(380, 270)], ["boss_talpa", ["Talpone"], Vector2(550, 265)], ["boss_cuore", ["Sentinella del Cuore"], Vector2(520, 155)]],
	4: [["e7", ["Pipistrello", "Falena"], Vector2(290, 260)], ["e8", ["Lucciola", "Pipistrello"], Vector2(430, 250)], ["boss", ["Custode"], Vector2(520, 270)]],
	11: [["marea_granchio", ["Granchio di Sale"], Vector2(440, 265)], ["marea_riccio", ["Riccio di Corallo"], Vector2(350, 390)]],
	12: [["faro_medusa", ["Medusa di Vetro"], Vector2(405, 255)], ["faro_nautilo", ["Nautilo Abissale"], Vector2(290, 390)], ["faro_ombra", ["Ombra di Marea"], Vector2(520, 175)]],
	13: [["santuario_sirena", ["Sirena di Corallo"], Vector2(430, 270)]],
}

var lines: Array = []
var focus_thing: Dictionary = {}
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
	if not Game.flags.has(key) and Game.room >= 0 and Game.room < STORY.size():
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
		5:
			list.append({"type": "luce", "at": Vector2(320, 155)})
			list.append({"type": "epilogue_character", "id": "tilde", "name": "Tilde", "at": Vector2(235, 265), "lines": ["Tilde: Non credevo che avrei rivisto la luce della torre.", "Tilde: Ora possiamo inventare ricordi nuovi, tutti insieme.", "Tilde: A est del giardino è apparso un portale che prima non c'era."], "repeat": ["Tilde: Il portale a est conduce a un luogo pieno di voci perdute."]})
			list.append({"type": "epilogue_character", "id": "orsolo", "name": "Orsolo", "at": Vector2(405, 265), "lines": ["Orsolo: Per la prima volta dopo tanti anni, posso guardare l'alba.", "Orsolo: Non so come ringraziarvi. Avete riportato a casa mia figlia."], "repeat": ["Orsolo: La torre continuerà a brillare, ma adesso posso riposare."]})
			if Game.flags.get("epilogo_sbloccato", false):
				list.append({"type": "portale", "at": Vector2(575, 270)})
		6:
			list.append({"type": "luce", "at": Vector2(78, 155)})
			list.append({"type": "radice", "at": Vector2(320, 245)})
			list.append({"type": "portale_ritorno", "at": Vector2(70, 270)})
			var echo_positions: Array[Vector2] = [Vector2(180, 175), Vector2(320, 375), Vector2(500, 175)]
			for i in 3:
				var echo_key := "eco_radici_%d" % (i + 1)
				if not Game.flags.has(echo_key):
					list.append({"type": "eco", "id": echo_key, "at": echo_positions[i]})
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
	if Game.room >= 0 and Game.room < SCENERY.size():
		for prop in SCENERY[Game.room]:
			list.append({"type": "prop", "id": prop.id, "kind": prop.kind, "at": prop.at, "lines": prop.lines, "repeat": prop.repeat})
	var puzzle: Dictionary = PUZZLES.get(Game.room, {})
	if not puzzle.is_empty() and not puzzle.clue.is_empty():
		list.append({"type": "puzzle_clue", "at": puzzle.clue_at})
	if not puzzle.is_empty():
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
	if Game.room == 0:
		list.append({"type": "borgo_via", "at": BORGO_SIGN})
	elif Game.room == 7:
		list.append({"type": "borgo_ritorno", "at": Vector2(50, 265)})
		list.append({"type": "orologiaio", "at": Vector2(320, 235)})
		for i in HOUSES.size():
			list.append({"type": "casa", "id": i, "at": Vector2(80 + i * 120, 190)})
		for e in [["calderone", 100], ["telescopio", 230], ["nido", 380], ["magazzino", 520]]:
			list.append({"type": e[0], "at": Vector2(e[1], 400)})
		if _borgo_complete():
			list.append({"type": "campanile_via", "at": Vector2(320, 345)})
	elif Game.room == 8:
		list.append({"type": "campanile_ritorno", "at": Vector2(50, 265)})
		list.append({"type": "campana", "at": Vector2(320, 205)})
		var chime_positions: Array[Vector2] = [Vector2(165, 175), Vector2(475, 175), Vector2(320, 395)]
		for i in 3:
			var chime_key: String = "rintocco_campanile_%d" % (i + 1)
			if not Game.flags.has(chime_key):
				list.append({"type": "rintocco", "id": i + 1, "at": chime_positions[i]})
	if Game.room == 1:
		list.append({"type": "labirinto_via", "at": Vector2(575, 235)})
	elif Game.room == 2:
		list.append({"type": "molo_via", "at": Vector2(575, 250)})
	elif Game.room == 9:
		list.append({"type": "labirinto_ritorno", "at": Vector2(50, 265)})
		if not Game.flags.has("chiave_labirinto"):
			list.append({"type": "chiave_labirinto", "at": Vector2(320, 145)})
		list.append({"type": "uscita_labirinto", "at": Vector2(575, 125)})
	elif Game.room == 10:
		list.append({"type": "molo_ritorno", "at": Vector2(50, 265)})
		list.append({"type": "grotta_via", "at": Vector2(575, 265)})
		for i in SEA_GLASS_POSITIONS.size():
			var glass_key := "vetro_mare_%d" % (i + 1)
			if not Game.flags.has(glass_key):
				list.append({"type": "vetro_mare", "id": i + 1, "at": SEA_GLASS_POSITIONS[i]})
	elif Game.room == 11:
		list.append({"type": "grotta_ritorno", "at": Vector2(50, 265)})
		list.append({"type": "faro_via", "at": Vector2(575, 265)})
	elif Game.room == 12:
		list.append({"type": "faro_ritorno", "at": Vector2(50, 265)})
		if Game.flags.has("faro_ombra"):
			list.append({"type": "santuario_via", "at": Vector2(575, 265)})
	elif Game.room == 13:
		list.append({"type": "santuario_ritorno", "at": Vector2(50, 265)})
	for key in ACTIVITIES:
		if ACTIVITIES[key][0] == Game.room:
			list.append({"type": key, "at": ACTIVITIES[key][1]})
	if Game.room < STELE.size():
		list.append({"type": "stele", "id": Game.room, "at": STELE[Game.room][0]})
	return list


func _open_stele(kind: int) -> void:
	if Game.flags.has("stele%d" % kind):
		say(["La stele brilla: questo enigma è già risolto."])
		return
	var puzzle := Enigmi.new()
	puzzle.kind = kind
	menu = puzzle
	puzzle.closed.connect(_close_stele.bind(puzzle))
	add_child(puzzle)


func _close_stele(puzzle: Node2D) -> void:
	var kind: int = puzzle.kind
	var done: bool = puzzle.solved
	_close_menu()
	if not done:
		return
	Game.flags["stele%d" % kind] = true
	var prize: String = STELE[kind][1]
	Game.items.append(prize)
	Game.lumen += STELE[kind][2]
	var out: Array = ["La stele si accende!", "Ottenete %s e %d lumen." % [prize, STELE[kind][2]]]
	if range(5).all(func(i): return Game.flags.has("stele%d" % i)):
		Game.gear.append("Diadema degli enigmi")
		out.append("Le cinque steli rispondono insieme: ottenete il Diadema degli enigmi! (DIF +9)")
	say(out)


func _open_activity(screen: Node2D, on_close: Callable) -> void:
	menu = screen
	screen.closed.connect(on_close.bind(screen))
	add_child(screen)


func _close_maze(maze: Node2D) -> void:
	var done: bool = maze.solved
	var bonus: int = maze.found * 5
	_close_menu()
	Game.lumen += bonus
	var out: Array = []
	if bonus > 0:
		out.append("Le scintille raccolte valgono %d lumen." % bonus)
	if done:
		if Game.flags.has("premio_labirinto"):
			Game.lumen += 40
			out.append("Ancora fuori dal labirinto! +40 lumen.")
		else:
			Game.flags["premio_labirinto"] = true
			Game.gear.append("Amuleto del filo")
			out.append("In fondo al labirinto trovate l'Amuleto del filo! (DIF +8)")
	if not out.is_empty():
		say(out)


func _travel(to: int, at: Vector2) -> void:
	Game.room = to
	Game.pos = at
	trail.fill(at)
	fade = 1.0


func _open_map() -> void:
	var map := Mappa.new()
	map.current = Game.room
	map.names = NAMES
	for r in NAMES.size():
		map.info.append(_area_summary(r))
	_open_activity(map, _close_map)


func _area_summary(r: int) -> String:
	var parts: Array = []
	var chests: Array = CHESTS.keys().filter(func(k): return CHESTS[k][0] == r)
	if not chests.is_empty():
		parts.append("Forzieri %d/%d" % [chests.filter(func(k): return Game.flags.has(k)).size(), chests.size()])
	for i in MEMORIES.size():
		if MEMORIES[i][0] == r:
			parts.append("Ricordo " + ("trovato" if Game.flags.has("m%d" % i) else "da trovare"))
	if r < STELE.size():
		parts.append("Enigma " + ("risolto" if Game.flags.has("stele%d" % r) else "da risolvere"))
	return "   ".join(parts) if not parts.is_empty() else "Area esplorata."


func _close_map(map: Node2D) -> void:
	var to: int = map.chosen
	_close_menu()
	if to >= 0:
		cooldown = 1.0
		_travel(to, ARRIVALS[to])


func _knock(i: int) -> void:
	if not Game.flags.has("aperta_%d" % i):
		var lock := Grimaldello.new()
		lock.house = i
		_open_activity(lock, _close_lock)
	elif Game.flags.has("premio_casa_%d" % i) and empty_house != i:
		empty_house = i
		say(["La casa di %s è tranquilla.  (Premi ancora Z per una rivincita.)" % HOUSES[i]])
	else:
		empty_house = -1
		say(["%s vi aspetta dietro la porta!" % HOUSES[i]], _house_fight.bind(i))


func _close_lock(lock: Node2D) -> void:
	var done: bool = lock.solved
	var i: int = lock.house
	_close_menu()
	if done:
		Game.flags["aperta_%d" % i] = true
		say(["La porta cigola... dentro c'è %s!" % HOUSES[i]], _house_fight.bind(i))


func _house_fight(i: int) -> void:
	cooldown = 1.0
	encounter.emit("casa_%d" % i, [HOUSES[i]])


func _after_house(id: String) -> void:
	if id == "casa_persa":
		say(["Vi ritrovate fuori dalla porta, un po' ammaccati.", "La porta resta aperta: riprovate quando volete."])
		return
	var i := int(id.get_slice("_", 1))
	if Game.flags.has("premio_casa_%d" % i):
		say(["Bella rivincita."])
		return
	Game.flags["premio_casa_%d" % i] = true
	Game.items.append(HOUSE_PRIZES[i])
	var out: Array = ["In casa trovate: %s. (E un punto talento in più.)" % HOUSE_PRIZES[i]]
	if range(HOUSES.size()).all(func(k): return Game.flags.has("premio_casa_%d" % k)) and not Game.gear.has("Corona del borgo"):
		Game.gear.append("Corona del borgo")
		out.append("Tutte le porte sono aperte: ottenete la Corona del borgo! (DIF +12)")
	Game.save_game()
	say(out)


func _close_stealth(screen: Node2D) -> void:
	var done: bool = screen.solved
	_close_menu()
	if not done:
		return
	if Game.flags.has("premio_magazzino"):
		Game.lumen += 30
		Game.save_game()
		say(["Di nuovo dentro senza farvi vedere. +30 lumen."])
	else:
		Game.flags["premio_magazzino"] = true
		if not Game.gear.has("Mantello d'ombra"):
			Game.gear.append("Mantello d'ombra")
		Game.save_game()
		say(["Nel forziere c'è il Mantello d'ombra! (DIF +6)"])


func _start_wave() -> void:
	var wave := int(Game.flags.get("arena_onda", 0))
	cooldown = 1.0
	encounter.emit("arena_%d" % wave, WAVES[wave])


func _after_arena(id: String) -> void:
	if id == "arena_persa":
		say(["Fine dell'incontro. Niente paura: nell'arena nessuno si fa male davvero.", "Potete riprovare la stessa ondata quando volete."])
		return
	var wave := int(id.get_slice("_", 1))
	var bonus := 20 * (wave + 1)
	Game.lumen += bonus
	for m in Game.party:
		m.hp = mini(maxi(m.hp, 0) + int(m.max / 2.0), m.max)
	var out: Array = ["Ondata %d superata! Premio: %d lumen e metà dei PV recuperati." % [wave + 1, bonus]]
	if wave + 1 >= WAVES.size():
		Game.flags["arena_onda"] = 0
		if not Game.flags.has("premio_arena"):
			Game.flags["premio_arena"] = true
			Game.gear.append("Cintura del campione")
			out.append("Siete i campioni! Ottenete la Cintura del campione. (DIF +10)")
	else:
		Game.flags["arena_onda"] = wave + 1
	say(out)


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
	if pending.begins_with("casa"):
		_after_house(pending)
		pending = ""
	if pending.begins_with("arena"):
		_after_arena(pending)
		pending = ""
	if pending != "":
		if AFTER.has(pending):
			say(AFTER[pending])
		pending = ""
	if not lines.is_empty():
		_dialog(delta)
		return
	Game.flags["visitata_%d" % Game.room] = true
	if Input.is_action_just_pressed("mappa"):
		_open_map()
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
	focus_thing = nearest_thing
	if Input.is_action_just_pressed("conferma") and not nearest_thing.is_empty():
		_interact(nearest_thing)


func _move(d: Vector2) -> void:
	var next := (Game.pos + d).clamp(Vector2(16, 100), Vector2(624, 440))
	var feet := Rect2(next - Vector2(10, 8), Vector2(20, 10))
	var old_feet := Rect2(Game.pos - Vector2(10, 8), Vector2(20, 10))
	for w in WALLS[Game.room]:
		# Chi si trova già dentro un muro (vecchi salvataggi) può uscirne.
		if feet.intersects(w) and not old_feet.intersects(w):
			return
	Game.pos = next


func _exits() -> void:
	var to := Game.room
	if Game.room in [9, 10, 11, 12, 13]:
		return
	if Game.room == 7:
		if Game.pos.x <= 18:
			_travel(0, BORGO_SIGN + Vector2(0, 40))
		return
	if Game.pos.x >= 622 and Game.room < 4:
		if _blocked():
			Game.pos.x = 590
			say(_blocked_lines())
			return
		to += 1
		Game.pos.x = 30
	elif Game.pos.x >= 622 and Game.room == 4 and Game.flags.get("epilogo_sbloccato", false):
		to = 5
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
		"labirinto_via":
			_travel(9, Vector2(50, 400))
			_tell_story()
			if not Game.save_game():
				lines.append("Salvataggio non riuscito.")
		"labirinto_ritorno":
			_travel(1, Vector2(575, 235))
			say(["Il passaggio tra le radici vi riporta nel Bosco d'Inchiostro."])
			if not Game.save_game():
				lines.append("Salvataggio non riuscito.")
		"chiave_labirinto":
			if not Game.flags.has("chiave_labirinto"):
				Game.flags["chiave_labirinto"] = true
				Game.lumen += 15
				say(["La chiave delle radici brilla tra i rampicanti.", "Ricevete 15 lumen. Il cancello in fondo al labirinto ora può aprirsi."])
				if not Game.save_game():
					lines.append("Salvataggio non riuscito.")
		"vetro_mare":
			var glass_key := "vetro_mare_%d" % int(thing.id)
			if Game.flags.has(glass_key):
				say(["Questo frammento di vetro marino è già nella collezione."])
				return
			Game.flags[glass_key] = true
			Game.lumen += 12
			var glass_count := 0
			for i in SEA_GLASS_POSITIONS.size():
				if Game.flags.has("vetro_mare_%d" % (i + 1)):
					glass_count += 1
			var out: Array = ["Raccogliete un frammento di vetro marino. Collezione: %d/3. +12 lumen." % glass_count]
			if _claim_sea_glass_reward():
				out.append("I tre frammenti si uniscono in un Ciondolo di vetro marino (DIF +7) e brillano: +60 lumen.")
				out.append("Puoi equipaggiarlo dallo zaino con C.")
			if not Game.save_game():
				out.append("Salvataggio non riuscito.")
			say(out)
		"uscita_labirinto":
			if not Game.flags.has("chiave_labirinto"):
				say(["Il cancello è chiuso.", "Cercate la chiave luminosa tra le radici."])
			elif Game.flags.has("premio_labirinto_esplorabile"):
				say(["Il cancello resta aperto: il labirinto ha svelato il suo segreto."])
			else:
				Game.flags["premio_labirinto_esplorabile"] = true
				Game.lumen += 60
				Game.items.append("Minestra")
				say(["La chiave apre il cancello: oltre il labirinto trovate una Minestra e 60 lumen."])
				if not Game.save_game():
					lines.append("Salvataggio non riuscito.")
		"molo_via":
			_travel(10, Vector2(55, 270))
			_tell_story()
			if not Game.save_game():
				lines.append("Salvataggio non riuscito.")
		"molo_ritorno":
			_travel(2, Vector2(575, 250))
			say(["La passerella vi riporta alla Biblioteca Allagata."])
			if not Game.save_game():
				lines.append("Salvataggio non riuscito.")
		"grotta_via":
			_travel(11, Vector2(135, 265))
			_tell_story()
			if not Game.save_game():
				lines.append("Salvataggio non riuscito.")
		"grotta_ritorno":
			_travel(10, Vector2(500, 265))
			say(["La corrente vi riporta al Molo delle Maree."])
			if not Game.save_game():
				lines.append("Salvataggio non riuscito.")
		"faro_via":
			if not Game.flags.has("marea_granchio") or not Game.flags.has("marea_riccio"):
				say(["Il passaggio per il faro è ostruito.", "Prima dovete superare entrambi i guardiani della Grotta di Sale."])
				return
			_travel(12, Vector2(135, 265))
			_tell_story()
			if not Game.save_game():
				lines.append("Salvataggio non riuscito.")
		"faro_ritorno":
			_travel(11, Vector2(500, 265))
			say(["La scaletta del faro vi riporta nella Grotta di Sale."])
			if not Game.save_game():
				lines.append("Salvataggio non riuscito.")
		"santuario_via":
			if not Game.flags.has("faro_ombra"):
				say(["La corrente è troppo scura per avanzare.", "Sconfiggete l'Ombra di Marea nel Faro Sommerso."])
				return
			_travel(13, Vector2(65, 265))
			_tell_story()
			if not Game.save_game():
				lines.append("Salvataggio non riuscito.")
		"santuario_ritorno":
			_travel(12, Vector2(550, 265))
			say(["La corrente vi riporta al Faro Sommerso."])
			if not Game.save_game():
				lines.append("Salvataggio non riuscito.")
		"borgo_via":
			_travel(7, Vector2(110, 290))
			if not Game.flags.has("borgo_visto"):
				Game.flags["borgo_visto"] = true
				Game.flags["storia7"] = true
				Game.save_game()
				say(["Borgo dei Lucchetti: cinque case chiuse, cinque strani inquilini.", "Nina: Ho un grimaldello. Chiediamo scusa dopo."])
		"borgo_ritorno":
			_travel(0, BORGO_SIGN + Vector2(0, 40))
		"orologiaio":
			var houses_done: int = _count_house_prizes()
			if _borgo_complete():
				say(["Orologiaio: Avete liberato tutte e cinque le case e superato il magazzino.", "Il Campanile Sospeso è tornato visibile. La sua campana aspetta tre rintocchi.", "Cercate l'arco luminoso al centro del borgo."])
			else:
				var warehouse_state: String = "completato" if Game.flags.get("premio_magazzino", false) else "da completare"
				say(["Orologiaio: Il campanile si mostra solo a chi aiuta tutto il borgo.", "Case liberate: %d/5." % houses_done, "Magazzino: %s." % warehouse_state, "Completate le cinque case e il magazzino, poi tornate da me."])
		"campanile_via":
			if _borgo_complete():
				_travel(8, Vector2(120, 265))
				Game.save_game()
				_tell_story()
				Game.save_game()
		"campanile_ritorno":
			_travel(7, Vector2(560, 300))
			Game.save_game()
			say(["Il sentiero della campana vi riporta nel Borgo dei Lucchetti."])
		"rintocco":
			var chime_key: String = "rintocco_campanile_%d" % int(thing.id)
			if not Game.flags.has(chime_key):
				Game.flags[chime_key] = true
				Game.lumen += 25
				Game.save_game()
				say(["Un rintocco si libera dall'ingranaggio e sale nel cielo.", "Rintocchi raccolti: %d/3. +25 lumen." % _count_bell_chimes()])
		"campana":
			if _count_bell_chimes() >= 3 and not Game.flags.get("premio_campanile", false):
				Game.flags["premio_campanile"] = true
				if not Game.gear.has("Ciondolo del rintocco"):
					Game.gear.append("Ciondolo del rintocco")
				Game.lumen += 100
				Game.sfx("win")
				Game.save_game()
				say(["La campana suona: il borgo risponde con cinque luci alle finestre.", "La campana vi dona il Ciondolo del rintocco (DIF +14) e 100 lumen.", "Potete equipaggiarlo dallo zaino con C."])
			elif Game.flags.get("premio_campanile", false):
				say(["La campana risuona piano. Il borgo ha ritrovato il suo ritmo."])
			else:
				say(["La campana è ancora muta.", "Mancano %d rintocchi: cercate i tre frammenti luminosi." % (3 - _count_bell_chimes())])
		"casa":
			_knock(thing.id)
		"calderone", "telescopio", "nido":
			var lab := Lab.new()
			lab.page = thing.type
			_open_activity(lab, func(_x): _close_menu())
		"magazzino":
			_open_activity(Furtivo.new(), _close_stealth)
		"labirinto":
			_open_activity(Labirinto.new(), _close_maze)
		"pesca":
			_open_activity(Pesca.new(), func(_x): _close_menu())
		"arena":
			var wave := int(Game.flags.get("arena_onda", 0))
			say(["Arena della torre: cinque ondate di avversari.", "Ondata %d di 5. Preparatevi! (Tornate qui dopo ogni vittoria.)" % (wave + 1)], _start_wave)
		"stele":
			_open_stele(thing.id)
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
		"epilogue_character":
			var person_key := "parlato_epilogo_%s" % thing.id
			if Game.flags.has(person_key):
				say(thing.repeat)
			else:
				Game.flags[person_key] = true
				say(thing.lines)
		"portale":
			if Game.flags.get("epilogo_sbloccato", false):
				Game.room = 6
				Game.pos = Vector2(130, 285)
				trail.fill(Game.pos)
				fade = 1.0
				Game.save_game()
				Game.music("alba")
				_tell_story()
				Game.save_game()
		"portale_ritorno":
			Game.room = 5
			Game.pos = Vector2(575, 270)
			trail.fill(Game.pos)
			fade = 1.0
			Game.save_game()
			say(["Il sentiero di radici vi riporta nel Giardino dell'Alba."])
		"eco":
			var echo_id := str(thing.id)
			if not Game.flags.has(echo_id):
				Game.flags[echo_id] = true
				Game.lumen += 15
				Game.save_game()
				var echo_total := _count_root_echoes()
				say(["Un eco si libera dalla pietra: una voce che non ricordava più il proprio nome.", "Echi raccolti: %d/3. Ricevete 15 lumen." % echo_total])
		"radice":
			var root_total := _count_root_echoes()
			if root_total >= 3 and not Game.flags.get("premio_radici", false):
				Game.flags["premio_radici"] = true
				if not Game.gear.has("Anello delle voci"):
					Game.gear.append("Anello delle voci")
				Game.lumen += 100
				Game.save_game()
				say(["Radice antica: Avete restituito le tre voci al cielo.", "La radice vi dona l'Anello delle voci e 100 lumen.", "Apri lo zaino con C per equipaggiare l'anello."])
			elif Game.flags.get("premio_radici", false):
				say(["Radice antica: Le voci ora riposano. L'osservatorio è di nuovo completo."])
			else:
				say(["Radice antica: Le mie tre voci si sono disperse tra le stelle.", "Cercate gli echi luminosi. Ne avete trovati %d/3." % root_total])
		"puzzle_clue":
			var clue_puzzle: Dictionary = PUZZLES.get(Game.room, {})
			if not clue_puzzle.is_empty():
				say(clue_puzzle.get("clue", []))
		"puzzle_piece":
			_solve_puzzle_piece(str(thing.id))
		"challenge":
			var challenge_key: String = "challenge_%s" % str(thing.id)
			if Game.flags.has(challenge_key):
				say(["Hai già superato questa prova.", "La luce del tabellone conferma il tuo risultato."])
			else:
				challenge_requested.emit(str(thing.id))


func _claim_sea_glass_reward() -> bool:
	if Game.flags.has("premio_vetro_mare"):
		return false
	for i in SEA_GLASS_POSITIONS.size():
		if not Game.flags.has("vetro_mare_%d" % (i + 1)):
			return false
	Game.flags["premio_vetro_mare"] = true
	Game.lumen += 60
	if not Game.gear.has("Ciondolo di vetro marino"):
		Game.gear.append("Ciondolo di vetro marino")
	Game.sfx("win")
	return true


func _count_house_prizes() -> int:
	var count: int = 0
	for i in HOUSES.size():
		if Game.flags.has("premio_casa_%d" % i):
			count += 1
	return count


func _borgo_complete() -> bool:
	return _count_house_prizes() >= HOUSES.size() and bool(Game.flags.get("premio_magazzino", false))


func _count_bell_chimes() -> int:
	var count: int = 0
	for i in 3:
		if Game.flags.has("rintocco_campanile_%d" % (i + 1)):
			count += 1
	return count


func _count_root_echoes() -> int:
	var count := 0
	for i in 3:
		if Game.flags.has("eco_radici_%d" % (i + 1)):
			count += 1
	return count


func _solve_puzzle_piece(piece_id: String) -> void:
	var puzzle: Dictionary = PUZZLES.get(Game.room, {})
	if puzzle.is_empty() or puzzle.get("order", []).is_empty():
		return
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
	if Game.room == 10:
		_draw_pier()
	elif Game.room == 11:
		_draw_salt_cave()
	elif Game.room == 12:
		_draw_submerged_lighthouse()
	elif Game.room == 13:
		_draw_tide_shrine()
	if Game.room in [10, 11, 12, 13]:
		_draw_underwater_motes()
	for w in WALLS[Game.room]:
		if Game.room == 10:
			_draw_pier_rail(w)
		else:
			_draw_wall(w, base)
	if Game.room == 0:
		_draw_shop_house()
	for thing in _things():
		var at: Vector2 = thing.at
		match thing.type:
			"prop": _draw_prop(str(thing.kind), at)
			"borgo_via", "borgo_ritorno":
				draw_rect(Rect2(at + Vector2(-3, -28), Vector2(6, 28)), Color("5c3a28"))
				draw_colored_polygon(PackedVector2Array([at + Vector2(-26, -44), at + Vector2(18, -44), at + Vector2(30, -34), at + Vector2(18, -24), at + Vector2(-26, -24)]), Color("b07a45"))
				Game.text(self, at + Vector2(-23, -30), "BORGO" if thing.type == "borgo_via" else "PIAZZA", Color("1e1030"), 12)
			"orologiaio":
				Game.hero(self, at + Vector2(0, sin(t * 2.0) * 1.5), "Oreste")
				Game.text(self, at + Vector2(-34, -48), "OROLOGIAIO", Color("ffe36b"), 12)
			"campanile_via", "campanile_ritorno":
				var tower_col: Color = Color("9fe8ff") if thing.type == "campanile_via" else Color("ffd98b")
				draw_rect(Rect2(at + Vector2(-28, -58), Vector2(56, 58)), Color("111a2b"))
				draw_rect(Rect2(at + Vector2(-28, -58), Vector2(56, 58)), tower_col, false, 4.0)
				draw_arc(at + Vector2(0, -58), 28, PI, TAU, 24, tower_col, 4.0)
				draw_circle(at + Vector2(0, -29), 8 + sin(t * 4.0) * 2.0, Color(tower_col, 0.45))
				Game.text(self, at + Vector2(-39, 18), "CAMPANILE" if thing.type == "campanile_via" else "BORGO", tower_col, 12)
			"casa":
				var open: bool = Game.flags.has("aperta_%d" % thing.id)
				draw_colored_polygon(PackedVector2Array([at + Vector2(-46, -88), at + Vector2(0, -124), at + Vector2(46, -88)]), Color("8a2533") if thing.id % 2 == 0 else Color("2269b8"))
				draw_rect(Rect2(at + Vector2(-13, -57), Vector2(26, 37)), Color("0b0714") if open else Color("8a5a2b"))
				if not open:
					draw_circle(at + Vector2(6, -37), 4, Color("ffd34d"))
				for x in [-30.0, 18.0]:
					draw_rect(Rect2(at + Vector2(x, -78), Vector2(12, 12)), Color("ffe36b") if not Game.flags.has("premio_casa_%d" % thing.id) else Color("7dff9a"))
			"calderone":
				draw_circle(at + Vector2(0, -16), 18, Color("23233a"))
				draw_rect(Rect2(at + Vector2(-20, -32), Vector2(40, 7)), Color("6d7788"))
				for k in 3:
					draw_circle(at + Vector2(-9 + k * 9, -38 - fmod(t * 20.0 + k * 11.0, 18.0)), 3, Color("7dff9a"))
				Game.text(self, at + Vector2(-32, 18), "CALDERONE", Color("ffe36b"), 12)
			"telescopio":
				draw_line(at + Vector2(-10, 0), at + Vector2(0, -22), Color("8a5a2b"), 4.0)
				draw_line(at + Vector2(10, 0), at + Vector2(0, -22), Color("8a5a2b"), 4.0)
				draw_line(at + Vector2(-14, -16), at + Vector2(18, -44), Color("d9a520"), 9.0)
				Game.text(self, at + Vector2(-28, 18), "TALENTI", Color("ffe36b"), 12)
			"nido":
				draw_arc(at + Vector2(0, -14), 20, 0, PI, 16, Color("9a6a45"), 8.0)
				if not Game.flags.has("famiglio"):
					draw_circle(at + Vector2(0, -18), 10, Color("f0e6c8"))
				Game.text(self, at + Vector2(-14, 18), "NIDO", Color("ffe36b"), 12)
			"magazzino":
				draw_rect(Rect2(at + Vector2(-24, -42), Vector2(48, 42)), Color("4a4458"))
				draw_rect(Rect2(at + Vector2(-10, -26), Vector2(20, 26)), Color("0b0714"))
				draw_circle(at + Vector2(0, -35), 4, Color("ff5566"))
				Game.text(self, at + Vector2(-34, 18), "MAGAZZINO", Color("ffe36b"), 12)
			"arena", "labirinto", "pesca":
				draw_circle(at + Vector2(0, -20), 26 + sin(t * 3.0) * 3.0, Color(1, 0.83, 0.3, 0.14))
				if thing.type == "arena":
					for x in [-18.0, 14.0]:
						draw_rect(Rect2(at + Vector2(x, -38), Vector2(5, 38)), Color("8a5a2b"))
						draw_colored_polygon(PackedVector2Array([at + Vector2(x + 5, -38), at + Vector2(x + 20, -31), at + Vector2(x + 5, -24)]), Color("c0304a"))
				elif thing.type == "labirinto":
					draw_rect(Rect2(at + Vector2(-20, -40), Vector2(40, 40)), Color("1d1830"))
					for k in 3:
						draw_rect(Rect2(at + Vector2(-16 + k * 6, -36 + k * 6), Vector2(32 - k * 12, 32 - k * 12)), Color("a88ae0"), false, 2.0)
				else:
					draw_rect(Rect2(at + Vector2(-26, -10), Vector2(52, 14)), Color("2269b8"))
					draw_line(at + Vector2(-16, -8), at + Vector2(12, -42), Color("b07a45"), 3.0)
					draw_line(at + Vector2(12, -42), at + Vector2(18, -6), Color("dfe8ff"), 1.0)
					draw_circle(at + Vector2(18, -6), 3, Color("ff5555"))
				var label: String = ACTIVITIES[thing.type][2]
				Game.text(self, at + Vector2(-label.length() * 4.0, -48), label, Color("ffe36b"), 12)
			"stele":
				var done: bool = Game.flags.has("stele%d" % thing.id)
				var glow := Color("7dff9a") if done else Color("c8a0ff")
				draw_circle(at + Vector2(0, -22), 24 + sin(t * 3.0) * 3.0, Color(glow, 0.18))
				draw_colored_polygon(PackedVector2Array([at + Vector2(-17, 0), at + Vector2(-15, -37), at + Vector2(0, -54), at + Vector2(15, -37), at + Vector2(17, 0)]), Color("27283e"))
				draw_colored_polygon(PackedVector2Array([at + Vector2(-12, -2), at + Vector2(-10, -35), at + Vector2(0, -47), at + Vector2(10, -35), at + Vector2(12, -2)]), Color("737d91"))
				draw_line(at + Vector2(-8, -8), at + Vector2(-7, -33), Color("aeb8bf"), 2.0)
				draw_colored_polygon(PackedVector2Array([at + Vector2(0, -37), at + Vector2(5, -30), at + Vector2(0, -23), at + Vector2(-5, -30)]), glow)
				draw_line(at + Vector2(-5, -16), at + Vector2(5, -16), Color(glow, 0.8), 2.0)
				Game.text(self, at + Vector2(-21, -54), "ENIGMA", glow, 12)
			"epilogue_character":
				if thing.id == "tilde":
					Game.hero(self, at + Vector2(0, sin(t * 2.5) * 1.5), "Ada")
				else:
					Game.creature(self, at + Vector2(0, sin(t * 2.2) * 1.5), "Custode", t, 1.7)
				Game.text(self, at + Vector2(-24, -48), str(thing.name), Color("fff0c4"), 14)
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
				Game.text(self, at + Vector2(-20, -50), "ORESTE", Color("ffe36b"), 13)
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
				draw_rect(Rect2(at - Vector2(20, 21), Vector2(40, 22)), Color("241b24"))
				draw_rect(Rect2(at - Vector2(18, 19), Vector2(36, 19)), Color("8a5a2b"))
				draw_rect(Rect2(at - Vector2(15, 17), Vector2(30, 4)), Color("b07a45"))
				draw_rect(Rect2(at - Vector2(15, 8), Vector2(30, 3)), Color("6c432e"))
				draw_line(at + Vector2(-9, -17), at + Vector2(-9, -2), Color("b9824d"), 2.0)
				draw_line(at + Vector2(9, -17), at + Vector2(9, -2), Color("b9824d"), 2.0)
				draw_rect(Rect2(at - Vector2(19, 30 + lift), Vector2(38, 10)), Color("3c2828"))
				draw_rect(Rect2(at - Vector2(17, 29 + lift), Vector2(34, 7)), Color("b07a45"))
				draw_rect(Rect2(at - Vector2(17, 29 + lift), Vector2(34, 2)), Color("d7a86a"))
				draw_rect(Rect2(at - Vector2(4, 22), Vector2(8, 9)), Color("d9a520"))
				if not open:
					draw_circle(at + Vector2(0, -17), 3.0 + sin(t * 3.0) * 0.6, Color("fff0a5"))
					draw_rect(Rect2(at + Vector2(-1, -16), Vector2(2, 5)), Color("ffd34d"))
				else:
					draw_colored_polygon(PackedVector2Array([at + Vector2(-5, -19), at + Vector2(0, -27), at + Vector2(5, -19), at + Vector2(0, -14)]), Color("ffe36b"))
				if open and t - opened.get(thing.id, -9.0) < 1.2:
					for i in 8:
						var q: Vector2 = at + Vector2(0, -24) + Vector2.from_angle(TAU * i / 8.0 + t * 3.0) * (t - opened[thing.id]) * 40.0
						draw_rect(Rect2(q, Vector2(4, 4)), Color("ffe36b"))
			"luce":
				draw_circle(at - Vector2(0, 20), 18 + sin(t * 4.0) * 3.0, Color(1, 0.83, 0.3, 0.25))
				draw_circle(at - Vector2(0, 20), 8, Color("ffd34d"))
			"radice":
				_draw_prop("tree", at + Vector2(0, 24))
				Game.text(self, at + Vector2(-53, -96), "RADICE ANTICA", Color("9fe6d2"), 14)
				Game.text(self, at + Vector2(-18, 8), "%d/3" % _count_root_echoes(), Color("fff0ad"), 13)
			"eco":
				var pulse := 1.0 + sin(t * 4.0) * 0.12
				draw_circle(at, 21.0 * pulse, Color(0.35, 0.9, 0.95, 0.15))
				draw_circle(at, 11.0 * pulse, Color("8cf5e8"))
				draw_colored_polygon(PackedVector2Array([at + Vector2(0, -15), at + Vector2(7, 0), at + Vector2(0, 15), at + Vector2(-7, 0)]), Color("e4fff5"))
				Game.text(self, at + Vector2(-18, 32), "ECO", Color("c4fff3"), 12)
			"rintocco":
				var chime_pulse: float = 1.0 + sin(t * 4.5 + float(thing.id)) * 0.14
				draw_circle(at, 22.0 * chime_pulse, Color(1.0, 0.82, 0.35, 0.16))
				draw_circle(at, 10.0 * chime_pulse, Color("ffda78"))
				draw_colored_polygon(PackedVector2Array([at + Vector2(0, -16), at + Vector2(9, -3), at + Vector2(6, 12), at + Vector2(-6, 12), at + Vector2(-9, -3)]), Color("fff0bd"))
				Game.text(self, at + Vector2(-28, 31), "RINTOCCO", Color("ffe7a5"), 12)
			"campana":
				var bell_glow: Color = Color("ffd36d") if _count_bell_chimes() >= 3 else Color("9a8b76")
				draw_circle(at + Vector2(0, -27), 38 + sin(t * 2.5) * 3.0, Color(bell_glow, 0.13))
				draw_colored_polygon(PackedVector2Array([at + Vector2(-25, -36), at + Vector2(25, -36), at + Vector2(18, 2), at + Vector2(10, 10), at + Vector2(-10, 10), at + Vector2(-18, 2)]), Color("b28a52"))
				draw_rect(Rect2(at + Vector2(-29, -39), Vector2(58, 7)), Color("e4bd70"))
				draw_circle(at + Vector2(0, 12), 6, Color("e4bd70"))
				Game.text(self, at + Vector2(-36, 31), "CAMPANA", bell_glow, 13)
			"chiave_labirinto":
				var key_pulse := 1.0 + sin(t * 4.0) * 0.12
				draw_circle(at + Vector2(0, -18), 25 * key_pulse, Color(1.0, 0.85, 0.38, 0.18))
				draw_arc(at + Vector2(-4, -22), 8, 0, TAU, 16, Color("ffe36b"), 3.0)
				draw_line(at + Vector2(4, -22), at + Vector2(20, -22), Color("ffe36b"), 4.0)
				draw_line(at + Vector2(14, -22), at + Vector2(14, -16), Color("ffe36b"), 3.0)
				draw_line(at + Vector2(19, -22), at + Vector2(19, -17), Color("ffe36b"), 3.0)
				Game.text(self, at + Vector2(-21, 14), "CHIAVE", Color("ffe36b"), 12)
			"vetro_mare":
				var glass_pulse := 1.0 + sin(t * 4.0 + float(thing.id)) * 0.12
				draw_circle(at + Vector2(0, -12), 21 * glass_pulse, Color(0.38, 0.9, 1.0, 0.18))
				draw_colored_polygon(PackedVector2Array([at + Vector2(-11, -4), at + Vector2(-7, -25), at + Vector2(4, -32), at + Vector2(12, -16), at + Vector2(7, -3)]), Color("8cf5e8"))
				draw_line(at + Vector2(-5, -23), at + Vector2(5, -8), Color("e4fff5"), 2.0)
				Game.text(self, at + Vector2(-23, 14), "VETRO", Color("c4fff3"), 12)
			"uscita_labirinto":
				var gate_color: Color = Color("7dff9a") if Game.flags.has("chiave_labirinto") else Color("9a8b76")
				draw_rect(Rect2(at + Vector2(-25, -52), Vector2(50, 52)), Color("14231e"))
				draw_rect(Rect2(at + Vector2(-25, -52), Vector2(50, 52)), gate_color, false, 4.0)
				for x in [-12.0, 0.0, 12.0]:
					draw_line(at + Vector2(x, -46), at + Vector2(x, -5), gate_color, 3.0)
				Game.text(self, at + Vector2(-22, 17), "USCITA", gate_color, 12)
			"portale", "portale_ritorno", "labirinto_via", "labirinto_ritorno", "molo_via", "molo_ritorno", "grotta_via", "grotta_ritorno", "faro_via", "faro_ritorno", "santuario_via", "santuario_ritorno":
				var is_forward: bool = thing.type in ["portale", "labirinto_via", "molo_via", "grotta_via", "faro_via", "santuario_via"]
				var portal_col: Color = Color("83f5d6") if is_forward else Color("ffd98b")
				var portal_pulse := 1.0 + sin(t * 3.0) * 0.08
				draw_circle(at + Vector2(0, -29), 38.0 * portal_pulse, Color(portal_col, 0.1))
				draw_rect(Rect2(at + Vector2(-25, -56), Vector2(50, 56)), Color("10212a"))
				draw_rect(Rect2(at + Vector2(-25, -56), Vector2(50, 56)), portal_col, false, 4.0)
				draw_arc(at + Vector2(0, -56), 25, PI, TAU, 24, portal_col, 4.0)
				draw_rect(Rect2(at + Vector2(-14, -43), Vector2(28, 43)), Color(portal_col, 0.18 + absf(sin(t * 2.0)) * 0.12))
				draw_arc(at + Vector2(0, -26), 12.0 + sin(t * 3.0) * 2.0, -PI * 0.8, PI * 0.8, 18, Color("f2ffff", 0.7), 2.0)
				for i in 3:
					var mote := at + Vector2.from_angle(t * 1.5 + TAU * i / 3.0) * 17.0 + Vector2(0, -28)
					draw_rect(Rect2(mote.round(), Vector2(3, 3)), Color("f2ffff", 0.85))
				var portal_label: String = {
					"labirinto_via": "LABIRINTO",
					"labirinto_ritorno": "BOSCO",
					"molo_via": "MOLO",
					"molo_ritorno": "BIBLIOTECA",
					"grotta_via": "GROTTA",
					"grotta_ritorno": "MOLO",
					"faro_via": "FARO",
					"faro_ritorno": "GROTTA",
					"santuario_via": "SANTUARIO",
					"santuario_ritorno": "FARO",
				}.get(str(thing.type), "PORTALE")
				Game.text(self, at + Vector2(-portal_label.length() * 4.0, 18), portal_label, portal_col, 12)
			"nemico": Game.creature(self, at, thing.kinds[0], t, 2.0)
	if menu == null and lines.is_empty() and not focus_thing.is_empty():
		_draw_focus_marker(focus_thing)
	for i in range(Game.party.size() - 1, -1, -1):
		var at: Vector2 = Game.pos if i == 0 else trail[i * 14]
		Game.hero(self, at, Game.party[i].name, step if walking else 0.0)
	if Game.flags.has("famiglio"):
		var pet: Vector2 = trail[trail.size() - 1] + Vector2(-14, -40 + sin(t * 4.0) * 5.0)
		draw_circle(pet, 11, Color(0.6, 0.95, 1, 0.22))
		draw_circle(pet, 5, Color("bff6ff"))
	_draw_shade()
	Game.text(self, Vector2(16, 36), NAMES[Game.room], Color.WHITE, 22)
	if Game.room == 6:
		Game.text(self, Vector2(16, 58), "ECHI: %d/3" % _count_root_echoes(), Color("9fe6d2"), 15)
	elif Game.room == 8:
		Game.text(self, Vector2(16, 58), "RINTOCCHI: %d/3" % _count_bell_chimes(), Color("ffe2a0"), 15)
	Game.text(self, Vector2(455, 36), "C: zaino  M: mappa", Color.GRAY, 15)
	Game.text(self, Vector2(500, 56), "Z: interagisci", Color("d9d4c8"), 13)
	var tracked_mission: Dictionary = Game.tracked_mission()
	if not tracked_mission.is_empty():
		Game.box(self, Rect2(330, 76, 294, 58), Color("8172aa"))
		Game.text(self, Vector2(342, 97), "OBIETTIVO SEGUITO", Color("ffe36b"), 14)
		Game.text(self, Vector2(342, 119), str(tracked_mission.title).substr(0, 23), Color.WHITE, 13)
		Game.text(self, Vector2(342, 132), "%d/%d completati" % [tracked_mission.progress, tracked_mission.total], Color("9fe8ff"), 11)
	if not lines.is_empty() and menu == null:
		_draw_dialog()
	if fade > 0.0:
		draw_rect(Rect2(0, 0, 640, 480), Color(0, 0, 0, fade))


func _puzzle_piece_info(piece_id: String) -> Dictionary:
	for piece in PUZZLES[Game.room].pieces:
		if str(piece.id) == piece_id:
			return piece
	return {}


func _draw_focus_marker(thing: Dictionary) -> void:
	var at: Vector2 = thing.at
	var focus_at := at + Vector2(0, -42 + sin(t * 5.0) * 2.0)
	var focus_color := Color("ffe36b")
	if str(thing.type) in ["santuario_via", "faro_via", "grotta_via", "molo_via", "labirinto_via"]:
		focus_color = Color("83f5d6")
	draw_arc(at + Vector2(0, -3), 24.0 + sin(t * 4.0) * 1.5, 0.15, TAU - 0.15, 24, Color(focus_color, 0.58), 2.0)
	draw_line(focus_at + Vector2(0, 8), at + Vector2(0, -19), Color(focus_color, 0.55), 1.0)
	draw_colored_polygon(PackedVector2Array([focus_at + Vector2(0, 3), focus_at + Vector2(-5, -3), focus_at + Vector2(0, -10), focus_at + Vector2(5, -3)]), focus_color)
	var key_rect := Rect2(focus_at + Vector2(-7, -27), Vector2(14, 14))
	draw_rect(key_rect, Color("10121d"))
	draw_rect(key_rect, focus_color, false, 1.0)
	Game.text(self, focus_at + Vector2(-3, -16), "Z", Color.WHITE, 11)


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
	var leaf_colors: Array[Color] = [Color("4c9b68"), Color("287b67"), Color("4d7894"), Color("b27a4d"), Color("66518e"), Color("64b58b"), Color("398e9a")]
	var leaf: Color = leaf_colors[clampi(Game.room, 0, leaf_colors.size() - 1)]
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
		"gear":
			draw_circle(at + Vector2(0, -20), 22, Color("9a825d"), false, 6.0)
			draw_circle(at + Vector2(0, -20), 8, Color("d0b77d"))
			for i in 8:
				var q: Vector2 = at + Vector2.from_angle(TAU * float(i) / 8.0) * 23.0 + Vector2(0, -20)
				draw_rect(Rect2(q - Vector2(4, 4), Vector2(8, 8)), Color("c5a36d"))
		"rope":
			draw_line(at + Vector2(0, -68), at + Vector2(0, 0), Color("b99968"), 6.0)
			draw_line(at + Vector2(-3, -60), at + Vector2(-3, -5), Color("e0c58f"), 1.5)
			draw_rect(Rect2(at + Vector2(-9, -8), Vector2(18, 8)), Color("6f5037"))
		"sign":
			draw_rect(Rect2(at + Vector2(-4, -27), Vector2(8, 27)), Color("3c2925"))
			draw_rect(Rect2(at + Vector2(-3, -27), Vector2(5, 27)), Color("946444"))
			draw_rect(Rect2(at + Vector2(-25, -44), Vector2(50, 22)), Color("342a2b"))
			draw_rect(Rect2(at + Vector2(-23, -42), Vector2(46, 19)), Color("a67549"))
			draw_rect(Rect2(at + Vector2(-20, -39), Vector2(40, 13)), Color("e6cc91"))
			draw_line(at + Vector2(-14, -34), at + Vector2(12, -34), Color("9b7147"), 2.0)
			draw_line(at + Vector2(-14, -29), at + Vector2(6, -29), Color("b18a5d"), 1.0)
			draw_circle(at + Vector2(-18, -36), 1.5, Color("fff0c4"))
			draw_circle(at + Vector2(18, -36), 1.5, Color("fff0c4"))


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
			5:
				draw_line(p + Vector2(-18, -18), p + Vector2(18, -18), Color("83bd8b"), 3.0)
				draw_circle(p + Vector2(0, -29), 5.0 + sin(t * 2.0 + x) * 1.5, Color("ffe5a0"))
			6:
				draw_line(p + Vector2(-18, -18), p + Vector2(18, -18), Color("5fc9c3"), 3.0)
				draw_circle(p + Vector2(0, -29), 5.0 + sin(t * 2.0 + x) * 1.5, Color("a2ffe4"))
			8:
				draw_arc(p + Vector2(0, -18), 13.0, 0.0, TAU, 20, Color("c4a36a"), 2.0)
				draw_line(p + Vector2(0, -30), p + Vector2(0, -6), Color("d8bd83"), 2.0)
				draw_circle(p + Vector2(0, -31), 3.5 + sin(t * 3.0 + x) * 1.0, Color("ffe5a0"))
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


func _draw_pier() -> void:
	draw_rect(Rect2(0, 343, 640, 137), Color("174d66"))
	for y in range(350, 480, 22):
		var wave := sin(t * 2.0 + y * 0.08) * 12.0
		for x in range(24, 640, 96):
			draw_line(Vector2(x + wave, y), Vector2(x + 24 + wave, y), Color("4a9db0", 0.45), 2.0)
			var glint := sin(t * 3.0 + x * 0.04 + y) * 5.0
			draw_line(Vector2(x + 37 + glint, y + 7), Vector2(x + 45 + glint, y + 7), Color("b0f3e7", 0.3), 1.0)
	draw_line(Vector2(0, 344), Vector2(260, 344), Color("9ee8d7", 0.55), 2.0)
	draw_line(Vector2(380, 344), Vector2(640, 344), Color("9ee8d7", 0.55), 2.0)
	draw_rect(Rect2(260, 312, 120, 168), Color("795536"))
	draw_rect(Rect2(260, 312, 120, 8), Color("bd9560"))
	for y in range(326, 480, 16):
		draw_line(Vector2(262, y), Vector2(378, y), Color("543b2b"), 2.0)
		draw_line(Vector2(267, y + 4), Vector2(371, y + 4), Color("96704a", 0.55), 1.0)
	for x in [270.0, 370.0]:
		draw_rect(Rect2(x, 317, 10, 12), Color("a3774a"))
		draw_circle(Vector2(x + 5, 323), 2.0, Color("e4c185"))


func _draw_salt_cave() -> void:
	draw_rect(Rect2(0, 350, 640, 130), Color("123342"))
	draw_rect(Rect2(0, 350, 640, 7), Color("36828b", 0.55))
	for i in 12:
		var x := 22.0 + i * 54.0
		var y := 104.0 + float(i % 3) * 13.0
		var height := 24.0 + float(i % 4) * 8.0
		var crystal_color: Color = Color("7ed9d2", 0.6) if i % 2 == 0 else Color("588fb3", 0.55)
		draw_colored_polygon(PackedVector2Array([Vector2(x - 9, y), Vector2(x, y - height), Vector2(x + 10, y)]), crystal_color)
		draw_line(Vector2(x, y - height + 5), Vector2(x, y - 2), Color("d5ffef", 0.42), 1.0)
		draw_circle(Vector2(x, y - height + 4), 2.0 + sin(t * 2.0 + i) * 0.6, Color("bafff5", 0.75))
	for i in 6:
		var x := 40.0 + i * 108.0
		var ripple := sin(t * 2.2 + i) * 5.0
		draw_line(Vector2(x + ripple, 380 + i % 2 * 24), Vector2(x + 38 + ripple, 380 + i % 2 * 24), Color("70c6cf", 0.48), 2.0)
	for i in 5:
		var x := 60.0 + i * 128.0
		var y := 445.0 + sin(t * 1.4 + i * 2.0) * 5.0
		draw_colored_polygon(PackedVector2Array([Vector2(x - 7, y), Vector2(x, y - 18), Vector2(x + 8, y)]), Color("72d6c3", 0.42))


func _draw_submerged_lighthouse() -> void:
	var lens := Vector2(320, 160)
	var beam_dir := Vector2(1.0, sin(t * 0.7) * 0.14).normalized()
	draw_colored_polygon(PackedVector2Array([lens, lens + beam_dir.rotated(-0.2) * 245.0, lens + beam_dir * 260.0, lens + beam_dir.rotated(0.2) * 245.0]), Color(0.65, 0.84, 1.0, 0.12 + absf(sin(t * 1.4)) * 0.07))
	draw_rect(Rect2(262, 338, 116, 142), Color("172b49"))
	draw_rect(Rect2(286, 158, 68, 182), Color("52617b"))
	draw_rect(Rect2(291, 180, 8, 148), Color("71859b"))
	draw_rect(Rect2(341, 180, 8, 148), Color("384a68"))
	draw_rect(Rect2(278, 145, 84, 30), Color("c2d9e8"))
	draw_rect(Rect2(290, 151, 60, 16), Color("a9f3f0"))
	draw_circle(lens, 24.0 + sin(t * 3.0) * 2.0, Color("9df8f0", 0.16))
	draw_arc(lens, 44, PI, TAU, 24, Color("d5fbff", 0.76), 3.0)
	draw_line(lens + Vector2(-30, 0), lens + Vector2(30, 0), Color("eaffff", 0.8), 2.0)
	draw_circle(lens, 6.0 + sin(t * 4.0) * 1.0, Color("ffffff"))
	for i in 5:
		var x := 50.0 + i * 132.0
		draw_line(Vector2(x, 440 + sin(t * 2.0 + i) * 4.0), Vector2(x + 34, 440 + sin(t * 2.0 + i) * 4.0), Color("83b9cf", 0.38), 2.0)


func _draw_tide_shrine() -> void:
	var pulse := 0.5 + absf(sin(t * 1.6)) * 0.5
	for i in 5:
		var x := 64.0 + i * 128.0
		draw_colored_polygon(PackedVector2Array([Vector2(x - 24, 246), Vector2(x - 15, 170), Vector2(x, 125), Vector2(x + 15, 170), Vector2(x + 24, 246)]), Color("286a72", 0.5))
		draw_line(Vector2(x, 232), Vector2(x, 142), Color("86e8d9", 0.22 + pulse * 0.25), 3.0)
	draw_circle(Vector2(320, 160), 68.0 + sin(t * 2.0) * 3.0, Color("49d5c9", 0.08))
	draw_arc(Vector2(320, 160), 52.0, t * 0.35, t * 0.35 + TAU * 0.78, 40, Color("a6fff0", 0.72), 3.0)
	draw_arc(Vector2(320, 160), 38.0, -t * 0.5, -t * 0.5 + TAU * 0.62, 32, Color("79d6ef", 0.65), 2.0)
	draw_colored_polygon(PackedVector2Array([Vector2(270, 178), Vector2(282, 143), Vector2(320, 126), Vector2(358, 143), Vector2(370, 178), Vector2(348, 201), Vector2(292, 201)]), Color("28626d"))
	draw_arc(Vector2(320, 164), 27.0 + sin(t * 3.0) * 2.0, 0.0, TAU, 28, Color("c2fff2"), 3.0)
	draw_circle(Vector2(320, 164), 11.0 + sin(t * 3.0) * 2.0, Color("9cf8df", 0.75))
	for i in 8:
		var note := Vector2(320, 164) + Vector2.from_angle(TAU * i / 8.0 + t * 0.4) * 78.0
		draw_circle(note, 2.0 + pulse * 1.2, Color("cafff1", 0.75))


func _draw_shop_house() -> void:
	var pulse := 0.5 + absf(sin(t * 2.0)) * 0.5
	draw_rect(Rect2(450, 218, 142, 12), Color(0, 0, 0, 0.24))
	draw_rect(Rect2(458, 135, 124, 89), Color("171421"))
	draw_rect(Rect2(462, 139, 116, 84), Color("c6a978"))
	draw_rect(Rect2(468, 145, 104, 78), Color("ddc494"))
	draw_rect(Rect2(468, 145, 104, 8), Color("f1ddb2"))
	draw_colored_polygon(PackedVector2Array([Vector2(444, 143), Vector2(520, 92), Vector2(596, 143), Vector2(584, 151), Vector2(520, 108), Vector2(456, 151)]), Color("321f2a"))
	draw_colored_polygon(PackedVector2Array([Vector2(450, 140), Vector2(520, 98), Vector2(590, 140), Vector2(581, 146), Vector2(520, 111), Vector2(459, 146)]), Color("8a3c48"))
	for i in 5:
		var x := 467.0 + i * 22.0
		draw_line(Vector2(x, 134 - i % 2 * 4), Vector2(x + 10, 141 - i % 2 * 4), Color("b75a5d", 0.8), 2.0)
	for x in [480.0, 560.0]:
		draw_rect(Rect2(x - 13, 158, 26, 29), Color("5c3b38"))
		draw_rect(Rect2(x - 10, 161, 20, 23), Color("24475b"))
		draw_rect(Rect2(x - 8, 163, 8, 19), Color(1.0, 0.78, 0.42, 0.32 + pulse * 0.22))
		draw_line(Vector2(x, 161), Vector2(x, 184), Color("e1c38f"), 2.0)
		draw_line(Vector2(x - 10, 172), Vector2(x + 10, 172), Color("e1c38f"), 2.0)
	draw_rect(Rect2(508, 174, 27, 50), Color("4a2d32"))
	draw_rect(Rect2(512, 178, 19, 46), Color("89583f"))
	draw_rect(Rect2(516, 184, 11, 40), Color("694337"))
	draw_circle(Vector2(526, 202), 2.0, Color("ffd36b"))
	draw_rect(Rect2(474, 118, 92, 24), Color("33232b"))
	draw_rect(Rect2(477, 121, 86, 18), Color("a96c46"))
	draw_rect(Rect2(480, 123, 80, 14), Color("4a2d32"))
	Game.text(self, Vector2(489, 134), "BOTTEGA", Color("ffe4a3"), 13)
	draw_rect(Rect2(500, 220, 40, 6), Color("876242"))
	draw_line(Vector2(505, 220), Vector2(505, 225), Color("d2b37d"), 1.0)
	draw_line(Vector2(535, 220), Vector2(535, 225), Color("d2b37d"), 1.0)


func _draw_underwater_motes() -> void:
	var top := 350.0 if Game.room == 10 else 92.0
	var height := 130.0 if Game.room == 10 else 360.0
	for i in 18:
		var speed := 8.0 + float(i % 4) * 3.0
		var x := fposmod(i * 83.0 + sin(t * 0.8 + i) * 17.0, 640.0)
		var y := top + fposmod(i * 67.0 - t * speed, height)
		var radius := 1.5 + float(i % 3) * 0.7
		draw_circle(Vector2(x, y), radius + 2.0, Color("91e9e1", 0.08))
		draw_arc(Vector2(x, y), radius, 0.0, TAU, 12, Color("b8fff5", 0.42), 1.0)
		if i % 3 == 0:
			draw_circle(Vector2(x - 1.0, y - 1.0), 1.0, Color.WHITE)


func _draw_pier_rail(w: Rect2) -> void:
	draw_rect(w.grow(2), Color("3b2b24"))
	draw_rect(w, Color("765034"))
	if w.size.x > w.size.y:
		draw_line(Vector2(w.position.x, w.position.y + 5), Vector2(w.end.x, w.position.y + 5), Color("bd9560"), 3.0)
	else:
		draw_line(Vector2(w.position.x + 4, w.position.y), Vector2(w.position.x + 4, w.end.y), Color("bd9560"), 3.0)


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
	var mote_color: Color = Color("9affef", 0.42) if Game.room in [10, 11, 12, 13] else Color(0.6, 0.55, 1, 0.35)
	for i in 24:
		var p := Vector2(fmod(i * 97.0 + sin(t + i) * 14.0, 640.0), 480.0 - fmod(i * 53.0 + t * 16.0, 440.0))
		var color: Color = Color(1, 0.85, 0.45, 0.45) if Game.room == 0 else mote_color
		draw_rect(Rect2(p.round(), Vector2(3, 3)), color)
