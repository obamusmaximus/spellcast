class_name SlotKey
extends Control
## One bound-spell key (Q, E or R) in the ability row: a key cap, faint while nothing is bound and opaque once a spell
## is. A dark sweep shows the bound crux's cooldown, and a cast flashes it. A bound sigil (spent in one cast) shows a
## small diamond in the corner. The letter is the layout's own label for
## the physical key the slot is cast with.

const SIZE: float = 30.0
const EMPTY_ALPHA: float = 0.3
const FLASH_TIME: float = 0.25

var _slot: StringName = &"q"
var _label: String = "Q"
## Returns the bound spell's cooldown left, 1 to 0.
var _cooldown: Callable
var _bound: bool = false
var _sigil: bool = false
var _flash_left: float = 0.0


func _init() -> void:
	custom_minimum_size = Vector2(SIZE, SIZE)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func setup(slot: StringName, cooldown: Callable) -> void:
	_slot = slot
	_cooldown = cooldown
	_label = _key_label(slot)
	queue_redraw()


func set_spell(words: PackedStringArray) -> void:
	_bound = not words.is_empty()
	_sigil = _bound and Spellbook.kind_of(words[0]) == Spellbook.Kind.SIGIL
	queue_redraw()


func flash() -> void:
	_flash_left = FLASH_TIME


func _process(delta: float) -> void:
	_flash_left = maxf(_flash_left - delta, 0.0)
	if _bound:
		queue_redraw()


func _draw() -> void:
	var alpha: float = 1.0 if _bound else EMPTY_ALPHA
	var rect := Rect2(Vector2.ZERO, Vector2(SIZE, SIZE))
	var back := StyleBoxFlat.new()
	back.bg_color = Color(0.03, 0.12, 0.13, 0.75 * alpha)
	back.border_color = Color(UiPalette.ACCENT, alpha)
	back.set_border_width_all(2)
	back.set_corner_radius_all(5)
	draw_style_box(back, rect)
	if _bound and _cooldown.is_valid():
		var left: float = _cooldown.call()
		if left > 0.0:
			draw_rect(Rect2(2.0, 2.0 + (SIZE - 4.0) * (1.0 - left), SIZE - 4.0, (SIZE - 4.0) * left), Color(0.0, 0.0, 0.0, 0.55))
	if _flash_left > 0.0:
		draw_rect(rect.grow(-2.0), Color(1.0, 1.0, 1.0, 0.6 * _flash_left / FLASH_TIME))
	if _sigil:
		var corner := Vector2(SIZE - 7.0, 7.0)
		draw_colored_polygon(PackedVector2Array([corner + Vector2(0, -4), corner + Vector2(4, 0), corner + Vector2(0, 4),
			corner + Vector2(-4, 0)]), Color.WHITE)
	var font: Font = ThemeDB.fallback_font
	var font_size: int = 18
	var text_colour := Color(UiPalette.ACCENT.lerp(Color.WHITE, 0.5), alpha)
	draw_string(font, Vector2(0.0, SIZE * 0.5 + font_size * 0.35), _label, HORIZONTAL_ALIGNMENT_CENTER, SIZE, font_size, text_colour)


## The printed letter of the physical key `cast_<slot>` is bound to, on the current layout.
static func _key_label(slot: StringName) -> String:
	if DisplayServer.get_name() == "headless":
		return String(slot).to_upper()
	for event: InputEvent in InputMap.action_get_events(&"cast_" + slot):
		var key := event as InputEventKey
		if key != null and key.physical_keycode != KEY_NONE:
			var label: Key = DisplayServer.keyboard_get_label_from_physical(key.physical_keycode)
			if label != KEY_NONE:
				return OS.get_keycode_string(label).to_upper()
	return String(slot).to_upper()
