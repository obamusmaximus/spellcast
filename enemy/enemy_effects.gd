class_name EnemyEffects
extends RefCounted
## Burst and sound effects for enemies being hit and destroyed. Placeholder looks and synthesized sounds,
## spawned into the scene and freed on their own.

const IMPACT_FULL_SPEED: float = 60.0

static var _impact_sound: AudioStreamWAV
static var _death_sound: AudioStreamWAV
static var _thud_sound: AudioStreamWAV


## A spark burst and a crunch where a thrown enemy hit a surface. `strength` is the impact speed in m/s.
static func impact(scene: Node, point: Vector3, normal: Vector3, speed: float) -> void:
	if scene == null or speed < 2.0:
		return
	ImpactBurst.spawn(scene, point, normal)
	if _impact_sound == null:
		_impact_sound = Synth.make_sound(0.3, 220.0, 50.0, 0.6, 0.9, 0.001, 2.5)
	_play_at(scene, point, _impact_sound, lerpf(-12.0, 2.0, clampf(speed / IMPACT_FULL_SPEED, 0.0, 1.0)))


## A bigger burst and a boom where an enemy was destroyed.
static func death(scene: Node, point: Vector3) -> void:
	if scene == null:
		return
	for direction: Vector3 in [Vector3.UP, Vector3.LEFT, Vector3.RIGHT, Vector3.FORWARD, Vector3.BACK]:
		ImpactBurst.spawn(scene, point, direction)
	if _death_sound == null:
		_death_sound = Synth.make_sound(0.7, 160.0, 35.0, 0.7, 1.0, 0.001, 2.0)
	_play_at(scene, point, _death_sound, 4.0)


## A heavy thud, a burst and a dust ring where a grounded enemy hit the ground at `speed` m/s.
static func thud(scene: Node, point: Vector3, normal: Vector3, speed: float) -> void:
	if scene == null:
		return
	ImpactBurst.spawn(scene, point, normal)
	_ring(scene, point, normal)
	if _thud_sound == null:
		_thud_sound = Synth.make_sound(0.45, 90.0, 28.0, 0.45, 1.0, 0.001, 3.0)
	_play_at(scene, point, _thud_sound, lerpf(-4.0, 6.0, clampf(speed / IMPACT_FULL_SPEED, 0.0, 1.0)))


## A flat ring that spreads over the surface and fades.
static func _ring(scene: Node, point: Vector3, normal: Vector3) -> void:
	var mesh := TorusMesh.new()
	mesh.inner_radius = 0.85
	mesh.outer_radius = 1.0
	mesh.rings = 32
	mesh.ring_segments = 6
	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.albedo_color = Color(0.85, 0.82, 0.75, 0.8)
	mesh.material = material
	var ring := MeshInstance3D.new()
	ring.mesh = mesh
	ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	scene.add_child(ring)
	# The torus lies in its XZ plane: turn its Y onto the surface normal.
	var up: Vector3 = normal.normalized() if not normal.is_zero_approx() else Vector3.UP
	var side: Vector3 = up.cross(Vector3.FORWARD if absf(up.dot(Vector3.FORWARD)) < 0.99 else Vector3.RIGHT).normalized()
	ring.global_transform = Transform3D(Basis(side, up, side.cross(up)), point + up * 0.1)
	ring.scale = Vector3(0.5, 1.0, 0.5)
	var tween: Tween = ring.create_tween()
	tween.set_parallel(true)
	tween.tween_property(ring, "scale", Vector3(6.0, 1.0, 6.0), 0.5).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	tween.tween_property(material, "albedo_color:a", 0.0, 0.5)
	tween.chain().tween_callback(ring.queue_free)


static func _play_at(scene: Node, point: Vector3, stream: AudioStreamWAV, volume_db: float) -> void:
	var player := AudioStreamPlayer3D.new()
	player.stream = stream
	player.volume_db = volume_db
	player.max_distance = 300.0
	player.finished.connect(player.queue_free)
	scene.add_child(player)
	player.global_position = point
	player.play()
