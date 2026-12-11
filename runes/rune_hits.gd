class_name RuneHits
extends RefCounted
## What every spell shares once it knows what it hit: the infusions' scaling (`damage_scale`, `radius_scale`,
## `cooldown_scale`), `cerci` widening the hit to everything near the hit points, and `strike`, which deals the
## damage and leaves the effects (`arresto` slows, `capio` captures, `deici` grounds). Plain math and calls on the
## enemies; the cruxes and sigils decide the base damage and the points.


## What the infusions multiply the spell's damage by: `lego` raises it, `ampli` lowers it (`beam`: the ray's wide
## beam, which pays more), `capio` takes it all. `deici`'s fall damage is scaled by this too.
static func damage_scale(words: PackedStringArray, stats: RuneStats, beam: bool = false) -> float:
	if words.has("capio"):
		return 0.0
	var scale: float = 1.0
	if words.has("lego"):
		scale *= stats.lego_damage_scale
	if words.has("ampli"):
		scale *= stats.ampli_beam_damage_share if beam else stats.ampli_damage_share
	return scale


## What the infusions multiply the spell's area radii by (`ampli`).
static func radius_scale(words: PackedStringArray, stats: RuneStats) -> float:
	return stats.ampli_radius_scale if words.has("ampli") else 1.0


## What the infusions multiply a crux's cooldown by (`lego`).
static func cooldown_scale(words: PackedStringArray, stats: RuneStats) -> float:
	return stats.lego_cooldown_scale if words.has("lego") else 1.0


## Every living enemy within `radius` of any of `points`, each once.
static func enemies_near(tree: SceneTree, points: PackedVector3Array, radius: float) -> Array[Enemy]:
	var found: Array[Enemy] = []
	for node: Node in tree.get_nodes_in_group(Enemy.GROUP):
		var enemy := node as Enemy
		if enemy == null or enemy.health.is_dead():
			continue
		for point: Vector3 in points:
			if enemy.get_center().distance_to(point) <= radius:
				found.append(enemy)
				break
	return found


## Every living enemy captured now.
static func captured(tree: SceneTree) -> Array[Enemy]:
	var found: Array[Enemy] = []
	for node: Node in tree.get_nodes_in_group(Enemy.GROUP):
		var enemy := node as Enemy
		if enemy != null and not enemy.health.is_dead() and enemy.is_captured():
			found.append(enemy)
	return found


## `struck` plus, with `cerci`, everything within its radius of `points` (each enemy once). Draws the areas.
static func widen(tree: SceneTree, words: PackedStringArray, stats: RuneStats, struck: Array[Enemy],
		points: PackedVector3Array) -> Array[Enemy]:
	if not words.has("cerci") or points.is_empty():
		return struck
	var radius: float = stats.cerci_radius * radius_scale(words, stats)
	var found: Array[Enemy] = enemies_near(tree, points, radius)
	for enemy: Enemy in struck:
		if not found.has(enemy):
			found.append(enemy)
	for point: Vector3 in points:
		RuneEffects.area(tree.current_scene, point, radius)
	return found


## Hits each of `enemies`: `arresto` slows and `capio` captures first, then `damage` (none with `deici`, which
## grounds them instead, its fall damage scaled by `fall_scale`).
static func strike(enemies: Array[Enemy], damage: float, words: PackedStringArray, stats: RuneStats,
		fall_scale: float = 1.0) -> void:
	var grounds: bool = words.has("deici")
	# The fall's damage curve: (low height, its damage, high height, its damage), scaled like the spell's damage.
	var fall := Vector4(stats.deici_low_height, stats.deici_low_damage * fall_scale, stats.deici_high_height,
			stats.deici_high_damage * fall_scale)
	for enemy: Enemy in enemies:
		if words.has("arresto"):
			enemy.slow(stats.arresto_slow, stats.arresto_duration)
		if words.has("capio"):
			enemy.capture(stats.capio_duration)
		if grounds:
			enemy.ground(stats.deici_fall_speed, stats.deici_min_height, fall)
		elif damage > 0.0:
			enemy.health.take_damage(damage)

