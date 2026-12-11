class_name VenaCrux
extends Node
## `vena`, a crux: a lash that homes in on one enemy. Of the living enemies within `vena_range` of the player, in a
## clear line from the camera and inside a cone `vena_cone_angle` wide around the crosshair (never behind the
## player), it picks the one nearest both the crosshair and the player and hits it for `vena_damage`. The pick:
## `vena_crosshair_weight` times the angle off the crosshair as a share of the cone's half width, plus
## `vena_distance_weight` times the distance as a share of the range; lowest wins. No target, no lash (and no
## cooldown spent). Not hitscan, so `foro` doesn't fit; `cerci` hits everything around the target, `arresto` slows what it hits.
## `ampli`, `capio`, `deici`, `lego` scale it as on every spell (`RuneHits`).
## One cooldown (`vena_cooldown`, times `lego`'s) for every spell built on vena, whatever key it is bound to.

## Emitted for each lash, for the playtest log: the spell's words and how many enemies it hit.
signal fired(words: PackedStringArray, hits: int)

const WORLD_MASK: int = 1 # Collision layer 1 (World).

var stats: RuneStats

var _body: CharacterBody3D
var _camera: Camera3D
var _cooldown := SpellCooldown.new()


func setup(rune_stats: RuneStats, body: CharacterBody3D, camera: Camera3D) -> void:
	stats = rune_stats
	_body = body
	_camera = camera


func get_cooldown() -> SpellCooldown:
	return _cooldown


func _physics_process(delta: float) -> void:
	_cooldown.tick(delta)


## Lashes the spell `words` (vena and its infusions) if the cooldown allows and there is a target. Returns true if
## it lashed.
func fire(words: PackedStringArray) -> bool:
	if not _cooldown.is_ready():
		return false
	var target: Enemy = find_target()
	if target == null:
		return false
	_cooldown.start(stats.vena_cooldown * RuneHits.cooldown_scale(words, stats))
	var scale: float = RuneHits.damage_scale(words, stats)
	var damage: float = stats.vena_damage * scale
	if words.has("cerci"):
		damage *= stats.cerci_damage_share
	var point: Vector3 = target.get_center()
	var struck: Array[Enemy] = [target]
	struck = RuneHits.widen(get_tree(), words, stats, struck, PackedVector3Array([point]))
	RuneHits.strike(struck, damage, words, stats, scale)

	var from: Vector3 = _camera.to_global(RayCrux.BEAM_START)
	var bend: Vector3 = (_camera.global_basis.y * 0.7 - _camera.global_basis.x * 0.7) * from.distance_to(point) \
			* stats.vena_lash_bend
	RuneEffects.lash(get_tree().current_scene, from, point, bend, stats.ray_beam_radius, stats.vena_lash_time)
	RuneEffects.zap(self)
	fired.emit(words, struck.size())
	return true


## The enemy vena would lash right now, or null.
func find_target() -> Enemy:
	var space: PhysicsDirectSpaceState3D = _body.get_world_3d().direct_space_state
	var eye: Vector3 = _camera.global_position
	var forward: Vector3 = -_camera.global_basis.z
	var half_cone: float = deg_to_rad(clampf(stats.vena_cone_angle, 1.0, 179.0) * 0.5)
	var best: Enemy = null
	var best_score: float = INF
	for node: Node in get_tree().get_nodes_in_group(Enemy.GROUP):
		var enemy := node as Enemy
		if enemy == null or enemy.health.is_dead():
			continue
		var centre: Vector3 = enemy.get_center()
		var distance: float = _body.global_position.distance_to(centre)
		if distance > stats.vena_range:
			continue
		var angle: float = forward.angle_to(centre - eye)
		if angle > half_cone:
			continue
		var score: float = stats.vena_crosshair_weight * angle / half_cone \
				+ stats.vena_distance_weight * distance / maxf(stats.vena_range, 0.001)
		if score >= best_score:
			continue
		var query := PhysicsRayQueryParameters3D.create(eye, centre, WORLD_MASK, [_body.get_rid()])
		if not space.intersect_ray(query).is_empty():
			continue
		best = enemy
		best_score = score
	return best
