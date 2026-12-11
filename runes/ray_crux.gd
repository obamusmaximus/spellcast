class_name RayCrux
extends Node
## `ray`, a crux: a hitscan beam from the camera along the crosshair, out to `ray_range`, stopped by the world.
## Plain, it hits the first enemy in the line for `ray_damage`. Its infusions:
##  - `foro`: the beam passes through every enemy in the line (each takes the hit), at `foro_damage_share`.
##  - `cerci`: every enemy within `cerci_radius` of each point the beam hits (an enemy, or the wall that stops it)
##    takes the hit, at `cerci_damage_share`. An enemy caught by several areas is hit once.
##  - `arresto`: whatever it hits is slowed to `arresto_slow` for `arresto_duration`.
##  - `ampli`: the beam is `ampli_beam_radius` wide (every enemy that close to the line counts, the world still stops
##    it at the crosshair's line), at `ampli_beam_damage_share`; cerci's areas grow too.
##  - `capio`, `deici`, `lego`: see `RuneHits`.
## One cooldown (`ray_cooldown`, times `lego`'s) is shared by every spell built on the ray, whatever key it is bound to.

## Emitted for each shot, for the playtest log: the spell's words and how many enemies it hit.
signal fired(words: PackedStringArray, hits: int)

const WORLD_MASK: int = 1 # Collision layer 1 (World).
const ENEMY_MASK: int = 4 # Collision layer 3 (Enemy).
## Where the drawn beam starts, in the camera's space: low and right, like a hand.
const BEAM_START: Vector3 = Vector3(0.25, -0.22, -0.5)

var stats: RuneStats

var _body: CharacterBody3D
var _camera: Camera3D
var _cooldown := SpellCooldown.new()


func setup(rune_stats: RuneStats, body: CharacterBody3D, camera: Camera3D) -> void:
	stats = rune_stats
	_body = body
	_camera = camera


func is_ready() -> bool:
	return _cooldown.is_ready()


func get_cooldown() -> SpellCooldown:
	return _cooldown


func _physics_process(delta: float) -> void:
	_cooldown.tick(delta)


## Fires the spell `words` (the ray and its infusions) if the cooldown allows. Returns true if it fired.
func fire(words: PackedStringArray) -> bool:
	if not is_ready():
		return false
	_cooldown.start(stats.ray_cooldown * RuneHits.cooldown_scale(words, stats))
	var pierce: bool = words.has("foro")
	var wide: bool = words.has("ampli")
	var damage: float = stats.ray_damage
	if pierce:
		damage *= stats.foro_damage_share
	if words.has("cerci"):
		damage *= stats.cerci_damage_share
	var scale: float = RuneHits.damage_scale(words, stats, true)
	damage *= scale

	var from: Vector3 = _camera.global_position
	var far: Vector3 = from - _camera.global_basis.z * stats.ray_range
	var trace: Dictionary = _trace_wide(from, far, pierce) if wide else _trace(from, far, pierce)
	var struck: Array[Enemy] = []
	struck.assign(trace[&"enemies"])
	var points: PackedVector3Array = trace[&"points"]
	struck = RuneHits.widen(get_tree(), words, stats, struck, points)
	RuneHits.strike(struck, damage, words, stats, scale)

	var radius: float = stats.ampli_beam_radius if wide else stats.ray_beam_radius
	var opacity: float = stats.ampli_beam_opacity if wide else 0.95
	RuneEffects.beam(get_tree().current_scene, _camera.to_global(BEAM_START), trace[&"end"], radius,
			stats.ray_beam_time, opacity)
	RuneEffects.zap(self)
	fired.emit(words, struck.size())
	return true


## Follows the line: the enemies it hits in order (only the first unless `pierce`), every point it hit, and where it
## ends (the first wall, or the first enemy without `pierce`, or full range).
func _trace(from: Vector3, far: Vector3, pierce: bool) -> Dictionary:
	var space: PhysicsDirectSpaceState3D = _body.get_world_3d().direct_space_state
	var exclude: Array[RID] = [_body.get_rid()]
	var enemies: Array[Enemy] = []
	var points := PackedVector3Array()
	var end: Vector3 = far
	for _step: int in 64:
		var query := PhysicsRayQueryParameters3D.create(from, far, WORLD_MASK | ENEMY_MASK, exclude)
		var hit: Dictionary = space.intersect_ray(query)
		if hit.is_empty():
			break
		var point: Vector3 = hit["position"]
		points.append(point)
		var enemy := hit["collider"] as Enemy
		if enemy == null or not pierce:
			if enemy != null:
				enemies.append(enemy)
			end = point
			break
		enemies.append(enemy)
		exclude.append(enemy.get_rid())
	return {&"enemies": enemies, &"points": points, &"end": end}


## The wide beam (ampli): the crosshair's line, stopped by the world, hits every living enemy whose body comes within
## `ampli_beam_radius` of it before the stop (only the nearest along the line without `pierce`). Returns what
## `_trace` does: the enemies in order, the points hit (each enemy's centre, then the wall) and where it ends.
func _trace_wide(from: Vector3, far: Vector3, pierce: bool) -> Dictionary:
	var space: PhysicsDirectSpaceState3D = _body.get_world_3d().direct_space_state
	var wall: Dictionary = space.intersect_ray(PhysicsRayQueryParameters3D.create(from, far, WORLD_MASK,
			[_body.get_rid()]))
	var end: Vector3 = far if wall.is_empty() else wall["position"]
	var along: Vector3 = end - from
	var length: float = along.length()
	var axis: Vector3 = along / maxf(length, 0.001)
	var hits: Array[Dictionary] = []
	for node: Node in get_tree().get_nodes_in_group(Enemy.GROUP):
		var enemy := node as Enemy
		if enemy == null or enemy.health.is_dead():
			continue
		var offset: Vector3 = enemy.get_center() - from
		var depth: float = offset.dot(axis)
		if depth < 0.0 or depth > length:
			continue
		if (offset - axis * depth).length() <= stats.ampli_beam_radius + enemy.stats.body_radius:
			hits.append({&"enemy": enemy, &"depth": depth})
	hits.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a[&"depth"] < b[&"depth"])
	var enemies: Array[Enemy] = []
	var points := PackedVector3Array()
	for hit: Dictionary in hits:
		var enemy: Enemy = hit[&"enemy"]
		enemies.append(enemy)
		points.append(enemy.get_center())
		if not pierce:
			end = from + axis * float(hit[&"depth"])
			return {&"enemies": enemies, &"points": points, &"end": end}
	if not wall.is_empty():
		points.append(end)
	return {&"enemies": enemies, &"points": points, &"end": end}
