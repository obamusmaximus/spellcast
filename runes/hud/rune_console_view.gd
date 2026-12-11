class_name RuneConsoleView
extends Control
## The console, a primitive first look: a row of rune chips under the crosshair. Each locked-in rune is a chip lit
## green (it exists and fits) or red (it doesn't); a bind rune (q, e, r) is a turquoise key cap that starts a new
## phrase. The word being typed shows last, white, with a caret. It fades out when the console closes. Full screen in
## the Center slot, laid out from its middle.

const OFFSET_Y: float = 70.0
const FONT_SIZE: int = 18
const PAD_X: float = 8.0
const CHIP_HEIGHT: float = 28.0
const GAP: float = 6.0
const PHRASE_GAP: float = 18.0
const FADE_TIME: float = 0.6
## Oldest chips drop off the left past this many.
const MAX_CHIPS: int = 12

var _entries: Array[Dictionary] = []
var _typing: String = ""
var _open: bool = false
var _alpha: float = 0.0
var _caret_time: float = 0.0


func open() -> void:
	_open = true
	_entries.clear()
	_typing = ""
	_alpha = 1.0
	queue_redraw()


func close() -> void:
	_open = false


func set_typing(text: String) -> void:
	_typing = text
	queue_redraw()


func add_rune(word: String, kind: Spellbook.Kind, valid: bool) -> void:
	_entries.append({"word": word, "kind": kind, "valid": valid})
	while _entries.size() > MAX_CHIPS:
		_entries.pop_front()
	queue_redraw()


func _process(game_delta: float) -> void:
	var delta: float = game_delta / maxf(Engine.time_scale, 0.001) # Real time: conjuring slows time.
	if _open:
		_caret_time += delta
		queue_redraw()
	elif _alpha > 0.0:
		_alpha = maxf(_alpha - delta / FADE_TIME, 0.0)
		queue_redraw()


func _draw() -> void:
	if _alpha <= 0.0:
		return
	var font: Font = ThemeDB.fallback_font
	var chips: Array[Dictionary] = []
	for entry: Dictionary in _entries:
		chips.append(entry)
	if _open:
		chips.append({"word": _typing, "kind": -1, "valid": true})
	var widths: PackedFloat32Array = PackedFloat32Array()
	var total: float = 0.0
	for i: int in chips.size():
		var width: float = font.get_string_size(chips[i]["word"], HORIZONTAL_ALIGNMENT_LEFT, -1, FONT_SIZE).x + PAD_X * 2.0
		width = maxf(width, CHIP_HEIGHT)
		widths.append(width)
		total += width + (_gap_before(chips, i) if i > 0 else 0.0)
	var x: float = size.x * 0.5 - total * 0.5
	var top: float = size.y * 0.5 + OFFSET_Y
	for i: int in chips.size():
		if i > 0:
			x += _gap_before(chips, i)
		_draw_chip(font, Rect2(x, top, widths[i], CHIP_HEIGHT), chips[i])
		x += widths[i]


func _gap_before(chips: Array[Dictionary], index: int) -> float:
	return PHRASE_GAP if chips[index]["kind"] == Spellbook.Kind.BIND else GAP


func _draw_chip(font: Font, rect: Rect2, chip: Dictionary) -> void:
	var kind: int = chip["kind"]
	var colour: Color
	if kind == -1:
		colour = Color.WHITE
	elif kind == Spellbook.Kind.BIND:
		colour = UiPalette.ACCENT
	else:
		colour = UiPalette.VALID if chip["valid"] else UiPalette.INVALID
	var box := StyleBoxFlat.new()
	box.bg_color = Color(colour.darkened(0.75), 0.8 * _alpha)
	box.border_color = Color(colour, _alpha)
	box.set_border_width_all(2)
	box.set_corner_radius_all(4)
	draw_style_box(box, rect)
	var text: String = chip["word"]
	var baseline: float = rect.position.y + rect.size.y * 0.5 + FONT_SIZE * 0.35
	var text_colour := Color(colour.lerp(Color.WHITE, 0.3), _alpha)
	var shown: String = text.to_upper() if kind == Spellbook.Kind.BIND else text
	draw_string(font, Vector2(rect.position.x, baseline), shown, HORIZONTAL_ALIGNMENT_CENTER, rect.size.x, FONT_SIZE, text_colour)
	if kind == -1 and fmod(_caret_time, 1.0) < 0.55:
		var text_width: float = font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, FONT_SIZE).x
		var caret_x: float = rect.position.x + rect.size.x * 0.5 + text_width * 0.5 + 2.0
		draw_line(Vector2(caret_x, rect.position.y + 6.0), Vector2(caret_x, rect.end.y - 6.0), text_colour, 2.0)
