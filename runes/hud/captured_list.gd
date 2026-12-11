class_name CapturedList
extends Control
## The captured enemies (`capio`), top left: one row each, in the order they were captured, with the enemy's name,
## its health bar and number, and a thin violet line under it for the capture time left. Reads the enemies each
## frame and keeps none of their state, so it stays out of the rewind. Grows and shrinks with its rows.

const WIDTH: float = 240.0
const ROW_HEIGHT: float = 34.0
const BAR_HEIGHT: float = 8.0
const NUMBER_WIDTH: float = 40.0
const FONT_SIZE: int = 15

const BACK: Color = Color(0.0, 0.0, 0.0, 0.45)
const FILL: Color = Color(1.0, 0.35, 0.3, 0.9)

## The capture time a full timer line stands for (the longest seen per enemy, so a refresh fills it again).
var _full: Dictionary = {}
## Untyped: an enemy in it may have been freed since the last frame.
var _rows: Array = []


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	custom_minimum_size = Vector2(WIDTH, 0.0)


func _process(_delta: float) -> void:
	var kept: Array = []
	for row: Variant in _rows:
		if is_instance_valid(row) and _shows(row as Enemy):
			kept.append(row)
	for node: Node in get_tree().get_nodes_in_group(Enemy.GROUP):
		var enemy := node as Enemy
		if enemy != null and _shows(enemy) and not kept.has(enemy):
			kept.append(enemy)
	_rows = kept
	var full: Dictionary = {}
	for enemy: Enemy in kept:
		full[enemy] = maxf(_full.get(enemy, 0.0), enemy.get_captured_left())
	_full = full
	custom_minimum_size = Vector2(WIDTH, ROW_HEIGHT * _rows.size())
	queue_redraw()


func _draw() -> void:
	var font: Font = ThemeDB.fallback_font
	var bar_width: float = WIDTH - NUMBER_WIDTH
	for i: int in _rows.size():
		if not is_instance_valid(_rows[i]):
			continue
		var enemy: Enemy = _rows[i]
		var top: float = ROW_HEIGHT * i
		draw_rect(Rect2(0.0, top + 3.0, 3.0, 22.0), UiPalette.STATUS_CAPTURED)
		draw_string(font, Vector2(8.0, top + 13.0), enemy.get_display_name(), HORIZONTAL_ALIGNMENT_LEFT, -1.0,
				FONT_SIZE, Color.WHITE)
		var current: float = enemy.health.get_current()
		var share: float = clampf(current / maxf(enemy.health.max_health, 0.001), 0.0, 1.0)
		var bar := Rect2(8.0, top + 17.0, bar_width - 8.0, BAR_HEIGHT)
		draw_rect(bar, BACK)
		draw_rect(Rect2(bar.position, Vector2(bar.size.x * share, bar.size.y)), FILL)
		draw_string(font, Vector2(bar_width + 6.0, top + 25.0), str(ceili(current)), HORIZONTAL_ALIGNMENT_LEFT, -1.0,
				FONT_SIZE, Color.WHITE)
		var time_share: float = clampf(enemy.get_captured_left() / maxf(_full.get(enemy, 1.0), 0.001), 0.0, 1.0)
		draw_rect(Rect2(8.0, top + 27.0, bar.size.x * time_share, 2.0), UiPalette.STATUS_CAPTURED)


func _shows(enemy: Enemy) -> bool:
	return not enemy.health.is_dead() and enemy.is_captured()
