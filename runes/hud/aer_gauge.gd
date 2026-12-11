class_name AerGauge
extends Control
## aer's free flight in the ability row: a round icon (three rising chevrons) with a ring that empties as the flight
## time runs out. Shown only while flying; it fades out when the flight ends. Keeps its size so the row doesn't shift.

const SIZE: float = 30.0
const FADE_TIME: float = 0.3

## Returns the share of the flight time left, 0 when not flying.
var _fraction: Callable
var _alpha: float = 0.0
var _shown: float = 0.0


func _init() -> void:
	custom_minimum_size = Vector2(SIZE, SIZE)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func setup(fraction: Callable) -> void:
	_fraction = fraction


func _process(delta: float) -> void:
	var left: float = _fraction.call() if _fraction.is_valid() else 0.0
	if left > 0.0:
		_alpha = 1.0
		_shown = left
	else:
		_alpha = maxf(_alpha - delta / FADE_TIME, 0.0)
	queue_redraw()


func _draw() -> void:
	if _alpha <= 0.0:
		return
	var centre := Vector2(SIZE, SIZE) * 0.5
	var radius: float = SIZE * 0.5 - 2.0
	draw_circle(centre, radius, Color(0.03, 0.12, 0.13, 0.75 * _alpha))
	draw_arc(centre, radius, 0.0, TAU, 32, Color(UiPalette.ACCENT_DIM, UiPalette.ACCENT_DIM.a * _alpha), 2.0, true)
	draw_arc(centre, radius, -PI * 0.5, -PI * 0.5 + TAU * _shown, 32, Color(UiPalette.ACCENT, _alpha), 2.5, true)
	var ink := Color(UiPalette.ACCENT.lerp(Color.WHITE, 0.5), _alpha)
	for i: int in 3:
		var y: float = centre.y + 5.0 - i * 5.0
		draw_polyline(PackedVector2Array([Vector2(centre.x - 5.0, y + 3.0), Vector2(centre.x, y - 1.0),
			Vector2(centre.x + 5.0, y + 3.0)]), ink, 2.0, true)
