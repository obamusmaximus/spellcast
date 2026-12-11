class_name Enemy
extends CharacterBody3D
## Base for every enemy. It owns the states an enemy goes through when a player ability grabs it (grab, throw,
## knock back), and the physics of a thrown enemy: a thrown enemy flies on a nearly
## straight line, and when it hits a surface it takes damage in proportion to the speed it hit at (the part
## of its velocity into the surface). A subclass supplies its own behaviour in `_ai_step` and reacts to
## state changes in `_on_state_changed`.
## It takes part in a rewind (see `Rewind`): a subclass adds its own parts in `_capture_ai` and `_restore_ai`.
## Signals up: abilities and the HUD listen; nothing here knows about the player.

## Emitted when a thrown enemy hits something. `speed` is the impact speed along the surface normal.
signal impacted(speed: float, point: Vector3)
signal state_changed(new_state: State)
## Emitted when the enemy takes damage. `point` is where (its centre), `killed` is true for the hit that destroys it.
signal damaged(amount: float, point: Vector3, killed: bool)
## Emitted once, just before the enemy is freed.
signal died

## NORMAL: the enemy's own behaviour. GRABBED: held by the throw, not moving. THROWN: flying free.
## STUNNED: survived a throw and is falling, hookable, until `stun_time` runs out.
## GROUNDED: cast down by a spell (`ground`), falling straight at a set speed until it hits something.
enum State { NORMAL, GRABBED, THROWN, STUNNED, GROUNDED }

const GROUP: StringName = &"enemies"
## A level's water bodies join this group: a grounded enemy that hits water is destroyed.
const WATER_GROUP: StringName = &"water"

## Tunable numbers. A subclass narrows the type (DroneStats).
@export var stats: EnemyStats

var state: State = State.NORMAL

var _gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")
var _flight_time: float = 0.0
var _stun_left: float = 0.0
## True while flying from a melee hit (a knockback) rather than a throw.
var _knocked: bool = false
## Distance a knockback may still fly before the enemy regains control (m).
var _knock_left: float = 0.0
## A slow on the enemy's own time (a spell): its moves, timers and attack cycle run at `_slow_factor` of the game's
## pace for `_slow_left` more seconds.
var _slow_factor: float = 1.0
var _slow_left: float = 0.0
## Seconds the enemy stays captured (a spell that acts on captured enemies reaches it). Real time, not slowed.
var _captured_left: float = 0.0
## A grounding fall: its speed, the height it started at, and its damage curve (low height, its damage, high
## height, its damage).
var _fall_speed: float = 0.0
var _fall_from: float = 0.0
var _fall_damage := Vector4.ZERO

@onready var health: Health = $Health


## Joins the group on entering the tree, which is before any node's `_ready`, so the HUD and the level
## find every enemy that is in the scene from the start.
func _enter_tree() -> void:
	add_to_group(GROUP)
	add_to_group(Rewind.GROUP)
	add_to_group(Rewind.RECREATE_GROUP)


func _ready() -> void:
	health.setup(stats.max_health)
	health.died.connect(_die)
	health.damaged.connect(_on_damaged)
	var aura := StatusAura.new()
	add_child(aura)
	aura.setup(self)


func _physics_process(real_delta: float) -> void:
	_tick_slow(real_delta)
	_captured_left = maxf(_captured_left - real_delta, 0.0)
	var delta: float = real_delta * _slow_factor
	match state:
		State.NORMAL:
			_ai_step(delta)
		State.THROWN:
			_fly(delta)
		State.STUNNED:
			_stunned_step(delta)
		State.GROUNDED:
			_fall_step(delta)


## The name the HUD shows for this enemy. Each enemy type gives its own.
func get_display_name() -> String:
	return "Enemy"


## The point abilities aim at.
func get_center() -> Vector3:
	return global_position


## Slows the enemy to `factor` of its pace (its movement, timers, charge and cooldown) for `duration` seconds. A
## new slow replaces a weaker or shorter one: the strongest factor and the longest time left win.
func slow(factor: float, duration: float) -> void:
	if health.is_dead():
		return
	_slow_factor = minf(_slow_factor, clampf(factor, 0.0, 1.0)) if _slow_left > 0.0 else clampf(factor, 0.0, 1.0)
	_slow_left = maxf(_slow_left, duration)


## The share of the game's pace the enemy runs at now (1 unless slowed). Its parts that tick on their own (an
## attack cycle) scale their delta by it.
func get_time_scale() -> float:
	return _slow_factor


func is_slowed() -> bool:
	return _slow_left > 0.0


## Captures the enemy for `duration` seconds (the longer of this and what is left wins).
func capture(duration: float) -> void:
	if health.is_dead():
		return
	_captured_left = maxf(_captured_left, duration)


func is_captured() -> bool:
	return _captured_left > 0.0


func get_captured_left() -> float:
	return _captured_left


## Casts the enemy straight down at `speed` if it is at least `min_height` above the ground. When it hits, a fall of
## h metres does damage along `damage_curve` (low height, its damage, high height, its damage; flat beyond them);
## water destroys it. Returns true if it was grounded.
func ground(speed: float, min_height: float, damage_curve: Vector4) -> bool:
	if health.is_dead() or state == State.GROUNDED or state == State.GRABBED:
		return false
	var below := PhysicsRayQueryParameters3D.create(global_position, global_position + Vector3.DOWN * min_height,
			collision_mask & 1, [get_rid()])
	if not get_world_3d().direct_space_state.intersect_ray(below).is_empty():
		return false
	_fall_speed = speed
	_fall_from = global_position.y
	_fall_damage = damage_curve
	_knocked = false
	velocity = Vector3.DOWN * speed
	_set_state(State.GROUNDED)
	return true


## The colours of the spell effects on the enemy now, for its `StatusAura` (empty: none).
func get_status_colours() -> PackedColorArray:
	var colours := PackedColorArray()
	if is_captured():
		colours.append(UiPalette.STATUS_CAPTURED)
	if is_slowed():
		colours.append(UiPalette.STATUS_SLOWED)
	return colours


## True if an ability can take hold of this enemy: not already held, not dead, and not mid-throw. An enemy
## flying from a melee knockback still counts (it has not regained control), so it can be grabbed, thrown or hit again.
func is_hookable() -> bool:
	if health.is_dead():
		return false
	return state == State.NORMAL or state == State.STUNNED or (state == State.THROWN and _knocked)


## Damage an impact at `speed` (m/s along the surface normal) would do to this enemy.
func damage_for_impact(speed: float) -> float:
	return maxf(speed - stats.impact_threshold, 0.0) * stats.damage_per_speed


## The throw takes hold: the enemy stops and hangs where it is.
func grab() -> void:
	velocity = Vector3.ZERO
	_knocked = false
	_set_state(State.GRABBED)


## The throw lets go without throwing it: it is stunned and falls.
func drop() -> void:
	_stun()


## Releases the enemy into free flight with `launch_velocity`.
func throw(launch_velocity: Vector3) -> void:
	velocity = launch_velocity
	_flight_time = 0.0
	_knocked = false
	_set_state(State.THROWN)


## A melee hit: the enemy flies with `launch_velocity` like a thrown one, and a surface it hits does impact
## damage the same way. If it flies `knockback_max_distance` without hitting anything it regains control at once.
func knock_back(launch_velocity: Vector3) -> void:
	velocity = launch_velocity
	_flight_time = 0.0
	_knocked = true
	_knock_left = stats.knockback_max_distance
	_set_state(State.THROWN)


## A pull on the enemy: `velocity_change` is the player's lost speed, shared out by mass.
func add_pull(velocity_change: Vector3) -> void:
	if state == State.NORMAL or state == State.STUNNED:
		velocity += velocity_change / maxf(stats.mass, 0.01)


## Another thrown enemy hit this one at `speed`. It takes the damage and is knocked along `push`.
func take_collision(speed: float, point: Vector3, push: Vector3) -> void:
	health.take_damage(damage_for_impact(speed))
	if health.is_dead():
		return
	velocity += push
	EnemyEffects.impact(get_tree().current_scene, point, -push.normalized(), speed)


## What a rewind sets on a remade enemy before it enters the tree: a variant placed with other stats stays itself.
func rewind_recipe() -> Dictionary:
	return {&"stats": stats}


func rewind_capture() -> Dictionary:
	return {
		&"transform": global_transform,
		&"velocity": velocity,
		&"state": state,
		&"flight_time": _flight_time,
		&"stun_left": _stun_left,
		&"knocked": _knocked,
		&"knock_left": _knock_left,
		&"health": health.get_current(),
		&"slow_factor": _slow_factor,
		&"slow_left": _slow_left,
		&"captured_left": _captured_left,
		&"fall": [_fall_speed, _fall_from, _fall_damage],
		&"ai": _capture_ai(),
	}


## Held by a throw in the snapshot: the throw isn't rewound (the player comes back with abilities put away), so the
## enemy comes back dropped, as if let go.
func rewind_restore(saved: Dictionary, _rewind: Rewind) -> void:
	global_transform = saved[&"transform"]
	velocity = saved[&"velocity"]
	_flight_time = saved[&"flight_time"]
	_stun_left = saved[&"stun_left"]
	_knocked = saved[&"knocked"]
	_knock_left = saved[&"knock_left"]
	health.restore(saved[&"health"])
	_slow_factor = saved.get(&"slow_factor", 1.0)
	_slow_left = saved.get(&"slow_left", 0.0)
	_captured_left = saved.get(&"captured_left", 0.0)
	var fall: Array = saved.get(&"fall", [0.0, 0.0, Vector4.ZERO])
	_fall_speed = fall[0]
	_fall_from = fall[1]
	_fall_damage = fall[2]
	var restored: State = saved[&"state"]
	if restored == State.GRABBED:
		restored = State.STUNNED
		_stun_left = stats.stun_time
	state = restored
	_on_state_changed()
	state_changed.emit(state)
	_restore_ai(saved[&"ai"])


## Where the playback of a rewind has the enemy between two snapshots.
func rewind_pose(from: Dictionary, to: Dictionary, weight: float, span: float) -> void:
	global_transform = RewindScrub.transform_between(from, to, weight, span)


## The enemy type's own state for a rewind snapshot (plain values only).
func _capture_ai() -> Dictionary:
	return {}


## Puts `_capture_ai`'s state back. Runs after the base state and `_on_state_changed`.
func _restore_ai(_saved: Dictionary) -> void:
	pass


## NORMAL state behaviour, called each physics frame. Overridden by each enemy type.
func _ai_step(_delta: float) -> void:
	pass


## Called whenever the state changes, after `state` is updated. Overridden by each enemy type.
func _on_state_changed() -> void:
	pass


## Called when a stun ends. The enemy type puts itself somewhere it can work from again.
func _on_recovered() -> void:
	pass


func _tick_slow(real_delta: float) -> void:
	if _slow_left <= 0.0:
		return
	_slow_left -= real_delta
	if _slow_left <= 0.0:
		_slow_left = 0.0
		_slow_factor = 1.0


func _set_state(new_state: State) -> void:
	if state == new_state:
		return
	state = new_state
	_on_state_changed()
	state_changed.emit(state)


func _stun() -> void:
	_stun_left = stats.stun_time
	_set_state(State.STUNNED)


func _fly(delta: float) -> void:
	_flight_time += delta
	velocity.y -= _gravity * stats.thrown_gravity_scale * delta
	var start: Vector3 = global_position
	var collision: KinematicCollision3D = move_and_collide(velocity * delta)
	if collision != null:
		_knocked = false
		_on_thrown_hit(collision)
	elif _knocked:
		_knock_left -= global_position.distance_to(start)
		if _knock_left <= 0.0:
			_recover()
	elif _flight_time >= stats.max_flight_time:
		_stun()


func _on_thrown_hit(collision: KinematicCollision3D) -> void:
	var normal: Vector3 = collision.get_normal()
	var point: Vector3 = collision.get_position()
	var speed: float = maxf(-velocity.dot(normal), 0.0)
	impacted.emit(speed, point)
	var other: Enemy = collision.get_collider() as Enemy
	if other != null:
		other.take_collision(speed * stats.collision_damage_scale, point, velocity * 0.5)
	EnemyEffects.impact(get_tree().current_scene, point, normal, speed)
	health.take_damage(damage_for_impact(speed))
	if health.is_dead():
		return
	velocity = velocity.bounce(normal) * stats.bounce
	_stun()


func _stunned_step(delta: float) -> void:
	_stun_left -= delta
	velocity.y -= _gravity * delta
	var collision: KinematicCollision3D = move_and_collide(velocity * delta)
	if collision != null:
		velocity = velocity.slide(collision.get_normal()) * 0.9
	if _stun_left <= 0.0:
		_recover()


## A grounding fall: straight down at its speed until it hits something. Water destroys it; anything else does the
## fall's damage, and it is stunned where it landed.
func _fall_step(delta: float) -> void:
	velocity = Vector3.DOWN * _fall_speed
	var collision: KinematicCollision3D = move_and_collide(velocity * delta)
	if collision == null:
		return
	var collider: Object = collision.get_collider()
	var point: Vector3 = collision.get_position()
	var height: float = maxf(_fall_from - global_position.y, 0.0)
	EnemyEffects.thud(get_tree().current_scene, point, collision.get_normal(), _fall_speed)
	velocity = Vector3.ZERO
	if collider is Node and (collider as Node).is_in_group(WATER_GROUP):
		health.take_damage(health.get_current())
		return
	var share: float = clampf(inverse_lerp(_fall_damage.x, _fall_damage.z, height), 0.0, 1.0)
	health.take_damage(lerpf(_fall_damage.y, _fall_damage.w, share))
	if health.is_dead():
		return
	_stun()


## Back to its own behaviour, from a stun or the end of a knockback.
func _recover() -> void:
	_knocked = false
	velocity = Vector3.ZERO
	_on_recovered()
	_set_state(State.NORMAL)


func _on_damaged(amount: float) -> void:
	damaged.emit(amount, get_center(), health.is_dead())


func _die() -> void:
	died.emit()
	EnemyEffects.death(get_tree().current_scene, global_position)
	queue_free()
