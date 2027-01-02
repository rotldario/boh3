extends Node2D
## Tre banchi del borgo: calderone, telescopio dei talenti e nido del famiglio.

signal closed

const INGREDIENTS := ["Cera", "Inchiostro", "Polvere di falena"]
## [nome, quantità di cera, inchiostro, polvere]
const RECIPES := [
	["Pane caldo", [1, 0, 1]], ["Minestra", [1, 1, 1]], ["Tè di luna", [0, 2, 1]],
	["Bomba di cera", [3, 1, 0]], ["Piuma quieta", [0, 0, 3]], ["Zuppa di stelle", [1, 2, 2]], ["Candela fenice", [3, 0, 2]], ["Elisir d'Alba", [1, 1, 2]], ["Ambra Dorata", [2, 0, 2]],
]
## chiave: [nome, descrizione, gradi massimi]
const TALENTS := {
	"vigore": ["Vigore", "+15 PV massimi a tutti", 3], "filo": ["Filo affilato", "+3 ATT a tutti", 3],
	"scorza": ["Scorza", "+2 DIF a tutti", 3], "cuore": ["Cuore acceso", "+15 TP a inizio battaglia", 3],
	"passo": ["Passo leggero", "lo scatto si ricarica prima", 2], "fortuna": ["Fortuna", "+20% lumen dalle battaglie", 2],
}
const TASKS := ["Attacco", "Cura", "Energia"]

var page := "calderone"
var row := 0
var pot := [0, 0, 0]
var stirring := -1.0 # ago del mescolamento
var result := ""
var note := ""
var armed := false
var t := 0.0


static func count(i: int) -> int:
	return int(Game.flags.get("ing_%d" % i, 0))


static func add(i: int, n: int) -> void:
	Game.flags["ing_%d" % i] = count(i) + n


static func points() -> int:
	var houses := range(5).filter(func(i): return Game.flags.has("casa_%d" % i)).size()
	var spent := 0
	for key in TALENTS:
		spent += int(Game.flags.get("tal_" + key, 0))
	return 2 + int(Game.flags.get("vittorie", 0)) / 2 + houses - spent


func _ready() -> void:
	if not Game.flags.has("scorta"):
		Game.flags["scorta"] = true
		for i in 3:
			add(i, 3)
	if page == "nido" and not Game.flags.has("famiglio"):
		Game.flags["famiglio"] = 0
		note = "L'uovo si schiude: ecco Lumino! Vi seguirà."
	if page == "calderone":
		note = "Scegli gli ingredienti, poi MESCOLA."


func _entries() -> Array:
	match page:
		"calderone":
			var out: Array = []
			for i in 3:
				out.append("Aggiungi %s (ne hai %d, nel calderone %d)" % [INGREDIENTS[i], count(i), pot[i]])
			out.append("MESCOLA")
			out.append("Svuota")
			return out
		"telescopio":
			return TALENTS.keys().map(func(k): return "%s  %d/%d  - %s" % [TALENTS[k][0], int(Game.flags.get("tal_" + k, 0)), TALENTS[k][2], TALENTS[k][1]])
		_:
			return ["Compito: %s" % TASKS[int(Game.flags.get("famiglio", 0))], "Dai da mangiare (1 di ogni ingrediente)"]


func _empty() -> void:
	for i in 3:
		add(i, pot[i])
		pot[i] = 0


func _choose() -> void:
	match page:
		"calderone":
			if row < 3:
				if count(row) > 0:
					add(row, -1)
					pot[row] += 1
			elif row == 4:
				_empty()
			else:
				result = ""
				for r in RECIPES:
					if r[1] == pot:
						result = r[0]
				if result == "":
					note = "Nessuna ricetta così. Ingredienti restituiti."
					_empty()
				else:
					stirring = 0.0
					note = "Premi Z quando l'ago è nella zona verde!"
		"telescopio":
			var key: String = TALENTS.keys()[row]
			var rank := int(Game.flags.get("tal_" + key, 0))
			if rank >= TALENTS[key][2]:
				note = "Già al massimo."
			elif points() <= 0:
				note = "Servono punti: vinci battaglie e case."
			else:
				Game.flags["tal_" + key] = rank + 1
				if key == "vigore":
					for m in Game.party:
						m.max += 15
						m.hp += 15
				note = "Una stella si accende."
				Game.sfx("heal")
		_:
			if row == 0:
				Game.flags["famiglio"] = (int(Game.flags.famiglio) + 1) % 3
			elif int(Game.flags.get("famiglio_cibo", 0)) >= 4:
				note = "Lumino è sazio e al livello massimo."
			elif range(3).any(func(i): return count(i) < 1):
				note = "Mancano ingredienti: li trovi vincendo."
			else:
				for i in 3:
					add(i, -1)
				Game.flags["famiglio_cibo"] = int(Game.flags.get("famiglio_cibo", 0)) + 1
				note = "Lumino cresce!"
				Game.sfx("heal")


func _needle() -> float:
	return absf(fmod(stirring, 2.0) - 1.0)


func _process(delta: float) -> void:
	t += delta
	queue_redraw()
	if not armed:
		armed = true
		return
	var ok := Input.is_action_just_pressed("conferma")
	if stirring >= 0.0:
		stirring += delta * 1.7
		if ok:
			var miss := absf(_needle() - 0.5)
			if miss < 0.16:
				var amount := 2 if miss < 0.04 else 1
				for i in amount:
					Game.items.append(result)
				note = "%s x%d!" % [result, amount] + (" Mescolata perfetta!" if amount == 2 else "")
				pot = [0, 0, 0]
				Game.sfx("win")
			else:
				note = "Hai mescolato male. Ingredienti restituiti."
				_empty()
				Game.sfx("hurt")
			stirring = -1.0
		return
	if Input.is_action_just_pressed("annulla"):
		_empty()
		set_process(false)
		closed.emit()
		return
	var dy := int(Input.is_action_just_pressed("giu")) - int(Input.is_action_just_pressed("su"))
	if dy != 0:
		row = posmod(row + dy, _entries().size())
		Game.sfx("move")
	if ok:
		_choose()


func _draw() -> void:
	draw_rect(Rect2(0, 0, 640, 480), Color("0d0b1a"))
	var title: String = {"calderone": "IL CALDERONE", "telescopio": "TELESCOPIO DELLE COSTELLAZIONI", "nido": "IL NIDO DI LUMINO"}[page]
	Game.text(self, Vector2(30, 46), title, Color("ffd34d"), 22)
	var list := _entries()
	for i in list.size():
		var y := 100 + i * 34
		Game.text(self, Vector2(52, y), list[i], Color("ffe36b") if i == row else Color.WHITE, 15)
		if i == row:
			draw_rect(Rect2(34, y - 10, 8, 8), Color("ffd34d"))
	Game.text(self, Vector2(30, 440), note, Color("9fe8ff"), 16)
	Game.text(self, Vector2(540, 466), "X: esci", Color.GRAY, 15)
	match page:
		"calderone":
			Game.text(self, Vector2(30, 300), "Ricette (cera/inchiostro/polvere):", Color.GRAY, 14)
			for i in RECIPES.size():
				var r: Array = RECIPES[i]
				Game.text(self, Vector2(30 + (i / 4) * 300, 324 + (i % 4) * 23), "%s  %d/%d/%d" % [r[0], r[1][0], r[1][1], r[1][2]], Color.WHITE, 13)
			if stirring >= 0.0:
				draw_rect(Rect2(170, 245, 300, 24), Color("23233a"))
				draw_rect(Rect2(170 + 300 * 0.34, 245, 300 * 0.32, 24), Color("2f8a50"))
				draw_rect(Rect2(170 + 300 * 0.46, 245, 300 * 0.08, 24), Color("7dff9a"))
				draw_rect(Rect2(167 + 300 * _needle(), 238, 6, 38), Color.WHITE)
		"telescopio":
			Game.text(self, Vector2(30, 340), "Punti disponibili: %d" % points(), Color("ffe36b"), 18)
		"nido":
			var level := 1 + int(Game.flags.get("famiglio_cibo", 0))
			var p := Vector2(320, 270 + sin(t * 3.0) * 8.0)
			draw_circle(p, 22.0 + level * 4.0, Color(0.6, 0.95, 1, 0.2))
			draw_circle(p, 10.0 + level * 3.0, Color("bff6ff"))
			for x in [-5.0, 5.0]:
				draw_circle(p + Vector2(x, -2), 2.5, Color("1e1030"))
			Game.text(self, Vector2(260, 350), "Lumino liv. %d" % level, Color.WHITE, 18)
			Game.text(self, Vector2(30, 390), "In battaglia aiuta a ogni turno: attacca, cura o dà TP.", Color.GRAY, 14)
