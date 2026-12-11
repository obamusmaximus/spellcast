class_name StatusAura
extends MeshInstance3D
## A glow around an enemy while a spell's effect is on it, in that effect's colour (`Enemy.get_status_colours`; the
## first, for now `UiPalette.STATUS_SLOWED` while slowed). A rim-lit sphere `status_aura_scale` times the enemy's
## `body_radius`, pulsing a little, fading in and out over `status_aura_fade_time`. Every enemy adds one to itself.
## It shows the enemy's state and keeps none of its own, so it stays out of the rewind.

const SHADER: Shader = preload("res://effects/status_aura.gdshader")
const PULSE_SPEED: float = 5.0
const PULSE_SHARE: float = 0.15

var _enemy: Enemy
var _material: ShaderMaterial
var _opacity: float = 0.0
var _time: float = 0.0


func setup(enemy: Enemy) -> void:
	_enemy = enemy
	var sphere := SphereMesh.new()
	sphere.radial_segments = 24
	sphere.rings = 12
	mesh = sphere
	_material = ShaderMaterial.new()
	_material.shader = SHADER
	material_override = _material
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_enemy.stats.changed.connect(_apply_size)
	_apply_size()
	visible = false


func _process(delta: float) -> void:
	if _enemy == null:
		return
	var colours: PackedColorArray = _enemy.get_status_colours()
	var target: float = 1.0 if not colours.is_empty() else 0.0
	_opacity = move_toward(_opacity, target, delta / maxf(_enemy.stats.status_aura_fade_time, 0.01))
	visible = _opacity > 0.0
	if not visible:
		return
	_time += delta
	if not colours.is_empty():
		_material.set_shader_parameter(&"colour", colours[0])
	var pulse: float = 1.0 - PULSE_SHARE + PULSE_SHARE * sin(_time * PULSE_SPEED)
	_material.set_shader_parameter(&"opacity", _opacity * pulse)
	_material.set_shader_parameter(&"strength", _enemy.stats.status_aura_strength)


func _apply_size() -> void:
	var radius: float = _enemy.stats.body_radius * _enemy.stats.status_aura_scale
	var sphere := mesh as SphereMesh
	sphere.radius = radius
	sphere.height = radius * 2.0
