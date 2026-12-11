class_name ConjureCamera
extends Node
## While conjuring, the camera turns itself to frame the largest group of enemies that fits in its view at once, and
## centres the group's visual mass on screen, so the player can type without losing the fight. The scan is
## omnidirectional: every enemy within `conjure_scan_range` with a clear line from the camera counts, behind the
## player too. A group fits if every member is within the view's half angle (times `conjure_frame_share`) of one
## centre; the candidate centres are each enemy and each pair's midpoint. Ties go to the group nearest the current look,
## so the camera doesn't hop between equals. With no enemy in reach, mouse look works as usual.
## Turns the body's yaw and the head's pitch, the same parts mouse look turns.

const WORLD_MASK: int = 1 # Collision layer 1 (World).

var stats: RuneStats

var _body: CharacterBody3D
var _head: HeadLook
var _camera: Camera3D
var _active: bool = false
var _scan_left: float = 0.0
var _group: Array[Enemy] = []


func setup(rune_stats: RuneStats, body: CharacterBody3D, head: HeadLook, camera: Camera3D) -> void:
	stats = rune_stats
	_body = body
	_head = head
	_camera = camera


func set_active(active: bool) -> void:
	_active = active
	_group.clear()
	_scan_left = 0.0
	_head.sensitivity_scale = 1.0


## True while it is turning the camera to a group (the HUD can mark it).
func is_framing() -> bool:
	return _active and not _group.is_empty()


## Real time: the conjuring slow (`ConjureTime`) mustn't slow the framing down with it.
func _physics_process(game_delta: float) -> void:
	if not _active:
		return
	var delta: float = game_delta / maxf(Engine.time_scale, 0.001)
	_scan_left -= delta
	if _scan_left <= 0.0:
		_scan_left = stats.conjure_scan_interval
		_group = _largest_group()
	_group = _group.filter(func(enemy: Enemy) -> bool: return is_instance_valid(enemy) and not enemy.health.is_dead())
	_head.sensitivity_scale = 0.0 if not _group.is_empty() else 1.0
	if _group.is_empty():
		return
	_turn_toward(_centre_of(_group), delta)


func _turn_toward(direction: Vector3, delta: float) -> void:
	var weight: float = 1.0 - exp(-stats.conjure_turn_speed * delta)
	var yaw: float = atan2(-direction.x, -direction.z)
	_body.rotation.y = lerp_angle(_body.rotation.y, yaw, weight)
	var pitch: float = asin(clampf(direction.y, -1.0, 1.0))
	_head.set_pitch(lerpf(_head.get_pitch(), pitch, weight))


## The normalized mean of the directions from the camera to each member: the group's visual centre.
func _centre_of(group: Array[Enemy]) -> Vector3:
	var sum: Vector3 = Vector3.ZERO
	var eye: Vector3 = _camera.global_position
	for enemy: Enemy in group:
		sum += eye.direction_to(enemy.get_center())
	return sum.normalized() if not sum.is_zero_approx() else -_camera.global_basis.z


func _largest_group() -> Array[Enemy]:
	var seen: Array[Enemy] = _visible_enemies()
	var best: Array[Enemy] = []
	if seen.is_empty():
		return best
	var eye: Vector3 = _camera.global_position
	var directions: Array[Vector3] = []
	for enemy: Enemy in seen:
		directions.append(eye.direction_to(enemy.get_center()))
	var centres: Array[Vector3] = directions.duplicate()
	for i: int in directions.size():
		for j: int in range(i + 1, directions.size()):
			var mid: Vector3 = directions[i] + directions[j]
			if not mid.is_zero_approx():
				centres.append(mid.normalized())
	var limit: float = _half_view_angle() * stats.conjure_frame_share
	var look: Vector3 = -_camera.global_basis.z
	var best_turn: float = INF
	for centre: Vector3 in centres:
		var group: Array[Enemy] = []
		for k: int in directions.size():
			if centre.angle_to(directions[k]) <= limit:
				group.append(seen[k])
		var turn: float = look.angle_to(centre)
		if group.size() > best.size() or (group.size() == best.size() and turn < best_turn):
			best = group
			best_turn = turn
	return best


## The smaller of the view's half angles (vertical on a wide screen), in radians.
func _half_view_angle() -> float:
	var vertical: float = deg_to_rad(_camera.fov) * 0.5
	var size: Vector2 = _camera.get_viewport().get_visible_rect().size
	var aspect: float = size.x / maxf(size.y, 1.0)
	var horizontal: float = atan(tan(vertical) * aspect)
	return minf(vertical, horizontal)


func _visible_enemies() -> Array[Enemy]:
	var found: Array[Enemy] = []
	var eye: Vector3 = _camera.global_position
	var space: PhysicsDirectSpaceState3D = _body.get_world_3d().direct_space_state
	for node: Node in get_tree().get_nodes_in_group(Enemy.GROUP):
		var enemy := node as Enemy
		if enemy == null or enemy.health.is_dead():
			continue
		var centre: Vector3 = enemy.get_center()
		if eye.distance_to(centre) > stats.conjure_scan_range:
			continue
		var query := PhysicsRayQueryParameters3D.create(eye, centre, WORLD_MASK)
		if space.intersect_ray(query).is_empty():
			found.append(enemy)
	return found
