extends Node2D
## Mappa: viaggio rapido nelle aree già visitate, con quello che resta da trovare.

signal closed

var names: Array = []
var info: Array = [] # una riga di dettagli per area
var current := 0
var row := 0
var chosen := -1
var armed := false


static func visited(room: int) -> bool:
	return Game.flags.has("visitata_%d" % room) or Game.flags.has("storia%d" % room)


func _ready() -> void:
	row = current


func _process(_delta: float) -> void:
	queue_redraw()
	if not armed:
		armed = true
		return
	var dy := int(Input.is_action_just_pressed("giu")) - int(Input.is_action_just_pressed("su"))
	var dx := int(Input.is_action_just_pressed("destra")) - int(Input.is_action_just_pressed("sinistra"))
	if dx != 0 or dy != 0:
		row = posmod(row + dy + dx * 7, names.size())
		Game.sfx("move")
	var leave := Input.is_action_just_pressed("annulla") or Input.is_action_just_pressed("mappa")
	if Input.is_action_just_pressed("conferma"):
		if not visited(row):
			Game.sfx("hurt")
			return
		chosen = row if row != current else -1
		leave = true
	if leave:
		set_process(false)
		closed.emit()


func _draw() -> void:
	draw_rect(Rect2(0, 0, 640, 480), Color("0c0a18"))
	Game.text(self, Vector2(30, 44), "MAPPA DI SOTTOLUCE", Color("ffd34d"), 24)
	for i in names.size():
		var at := Vector2(40 + (i / 7) * 305, 90 + (i % 7) * 44)
		var known := visited(i)
		var box := Rect2(at - Vector2(14, 22), Vector2(290, 36))
		draw_rect(box, Color("2a2450") if known else Color("17141f"))
		if i == row:
			draw_rect(box, Color("ffd34d"), false, 3.0)
		var label: String = str(names[i]).get_slice(". ", 1) if str(names[i]).contains(". ") else str(names[i])
		Game.text(self, at, label if known else "???", Color.WHITE if known else Color.GRAY, 16)
		if i == current:
			draw_circle(at + Vector2(262, -5), 6, Color("7dff9a"))
	if visited(row):
		Game.text(self, Vector2(30, 420), info[row], Color("9fe8ff"), 16)
	else:
		Game.text(self, Vector2(30, 420), "Area non ancora esplorata.", Color.GRAY, 16)
	Game.text(self, Vector2(30, 456), "Frecce: scegli    Z: viaggia    X o M: chiudi    Pallino verde: sei qui", Color.GRAY, 14)
