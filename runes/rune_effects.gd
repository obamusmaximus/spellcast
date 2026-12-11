class_name RuneEffects
extends RefCounted
## Placeholder looks and sounds for spells: a fading beam, an expanding area shell, a zap. Spawned into the scene
## and freed on their own. Visual only, so they stay out of the rewind.

static var _zap_sound: AudioStreamWAV


## A beam from `from` to `to` that thins out over `time` seconds, in the accent (or `tint`).
static func beam(scene: Node, from: Vector3, to: Vector3, radius: float, time: float, opacity: float = 0.95,
		tint: Color = UiPalette.ACCENT) -> void:
	if scene == null or from.is_equal_approx(to):
		return
	var length: float = from.distance_to(to)
	var mesh := CylinderMesh.new()
	mesh.top_radius = radius
	mesh.bottom_radius = radius
	mesh.height = length
	mesh.radial_segments = 8
	mesh.rings = 1
	mesh.material = _glow_material(Color(tint.lerp(Color.WHITE, 0.4), opacity))
	var node := MeshInstance3D.new()
	node.mesh = mesh
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	scene.add_child(node)
	# The cylinder's axis is its Y: point Y along the beam.
	var axis: Vector3 = from.direction_to(to)
	var side: Vector3 = axis.cross(Vector3.UP) if absf(axis.dot(Vector3.UP)) < 0.99 else axis.cross(Vector3.RIGHT)
	side = side.normalized()
	node.global_transform = Transform3D(Basis(side, axis, side.cross(axis)), (from + to) * 0.5)
	var tween: Tween = node.create_tween()
	tween.tween_method(func(share: float) -> void:
		node.scale = Vector3(share, 1.0, share), 1.0, 0.05, maxf(time, 0.01))
	tween.tween_callback(node.queue_free)


## A lash: a beam bowed out by `bend` at its middle (a quadratic curve from `from` to `to`), drawn as short beams.
static func lash(scene: Node, from: Vector3, to: Vector3, bend: Vector3, radius: float, time: float) -> void:
	const SEGMENTS: int = 10
	var control: Vector3 = (from + to) * 0.5 + bend
	var last: Vector3 = from
	for i: int in range(1, SEGMENTS + 1):
		var t: float = float(i) / SEGMENTS
		var point: Vector3 = from.lerp(control, t).lerp(control.lerp(to, t), t)
		beam(scene, last, point, radius, time)
		last = point


## A translucent shell that grows to `radius` and fades, where an area spell hit.
static func area(scene: Node, point: Vector3, radius: float) -> void:
	if scene == null:
		return
	var mesh := SphereMesh.new()
	mesh.radius = 1.0
	mesh.height = 2.0
	mesh.radial_segments = 24
	mesh.rings = 12
	var material: StandardMaterial3D = _glow_material(Color(UiPalette.ACCENT, 0.35))
	mesh.material = material
	var node := MeshInstance3D.new()
	node.mesh = mesh
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	scene.add_child(node)
	node.global_position = point
	node.scale = Vector3.ONE * 0.1
	var tween: Tween = node.create_tween()
	tween.set_parallel(true)
	tween.tween_property(node, "scale", Vector3.ONE * radius, 0.18).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	tween.tween_property(material, "albedo_color:a", 0.0, 0.45)
	tween.chain().tween_callback(node.queue_free)


## A short zap from the player.
static func zap(owner: Node) -> void:
	if _zap_sound == null:
		_zap_sound = Synth.make_sound(0.16, 1800.0, 300.0, 0.25, 0.5, 0.001, 3.0)
	var player := AudioStreamPlayer.new()
	player.stream = _zap_sound
	player.volume_db = -6.0
	player.finished.connect(player.queue_free)
	owner.add_child(player)
	player.play()


static func _glow_material(color: Color) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.cull_mode = BaseMaterial3D.CULL_DISABLED
	material.albedo_color = color
	return material
