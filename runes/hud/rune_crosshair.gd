class_name RuneCrosshair
extends Control
## The crosshair: a dot, white while the primary attack is empty and turquoise once a spell imbues it, with a ring
## that empties as the imbued crux's cooldown runs out. While a lego sigil winds up, a wider ring fills around it.
## Full screen in the Center slot, drawn at its middle.

const DOT_RADIUS: float = 2.5
const RING_RADIUS: float = 9.0
const WIND_UP_RADIUS: float = 16.0

## Returns the bound spell's cooldown left, 1 to 0.
var _cooldown: Callable
## Returns the share of a sigil's wind-up done, 0 when none.
var _wind_up: Callable
var _imbued: bool = false


func setup(cooldown: Callable, wind_up: Callable) -> void:
	_cooldown = cooldown
	_wind_up = wind_up


func set_spell(words: PackedStringArray) -> void:
	_imbued = not words.is_empty()
	queue_redraw()


func _process(_delta: float) -> void:
	queue_redraw()


func _draw() -> void:
	var centre: Vector2 = size * 0.5
	var colour: Color = UiPalette.ACCENT if _imbued else Color(1.0, 1.0, 1.0, 0.85)
	draw_circle(centre, DOT_RADIUS + 1.0, Color(0.0, 0.0, 0.0, 0.5))
	draw_circle(centre, DOT_RADIUS, colour)
	var wound: float = _wind_up.call() if _wind_up.is_valid() else 0.0
	if wound > 0.0:
		draw_arc(centre, WIND_UP_RADIUS, 0.0, TAU, 40, Color(0.0, 0.0, 0.0, 0.4), 3.5, true)
		draw_arc(centre, WIND_UP_RADIUS, -PI * 0.5, -PI * 0.5 + TAU * wound, 40, UiPalette.ACCENT, 2.5, true)
	if not _imbued or not _cooldown.is_valid():
		return
	var left: float = _cooldown.call()
	draw_arc(centre, RING_RADIUS, 0.0, TAU, 32, UiPalette.ACCENT_DIM, 1.5, true)
	if left > 0.0:
		draw_arc(centre, RING_RADIUS, -PI * 0.5, -PI * 0.5 + TAU * left, 32, Color(1.0, 1.0, 1.0, 0.9), 2.5, true)
