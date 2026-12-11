class_name ImperoCrux
extends Node
## `impero`, a crux: acts on every captured enemy (`capio`), wherever it is, walls or not. Plain, each takes
## `impero_damage`. Its infusions act on each of them as if it had been hit: `cerci` hits everything around each,
## `arresto` slows them, `deici` grounds them, `capio` captures them afresh (no damage), `ampli` and `lego` scale it
## as on every spell (`RuneHits`). Not hitscan, so `foro` doesn't fit. Nothing captured: nothing happens and no
## cooldown is spent. One cooldown (`impero_cooldown`, times `lego`'s) for every spell built on it.

## Emitted for each cast, for the playtest log: the spell's words and how many enemies it hit.
signal fired(words: PackedStringArray, hits: int)

var stats: RuneStats

var _camera: Camera3D
var _cooldown := SpellCooldown.new()


func setup(rune_stats: RuneStats, camera: Camera3D) -> void:
	stats = rune_stats
	_camera = camera


func get_cooldown() -> SpellCooldown:
	return _cooldown


func _physics_process(delta: float) -> void:
	_cooldown.tick(delta)


## Casts the spell `words` (impero and its infusions) if the cooldown allows and anything is captured. Returns true
## if it went off.
func fire(words: PackedStringArray) -> bool:
	if not _cooldown.is_ready():
		return false
	var targets: Array[Enemy] = RuneHits.captured(get_tree())
	if targets.is_empty():
		return false
	_cooldown.start(stats.impero_cooldown * RuneHits.cooldown_scale(words, stats))
	var scale: float = RuneHits.damage_scale(words, stats)
	var damage: float = stats.impero_damage * scale
	if words.has("cerci"):
		damage *= stats.cerci_damage_share
	var points := PackedVector3Array()
	for enemy: Enemy in targets:
		points.append(enemy.get_center())
	var from: Vector3 = _camera.to_global(RayCrux.BEAM_START)
	for point: Vector3 in points:
		RuneEffects.beam(get_tree().current_scene, from, point, stats.ray_beam_radius, stats.vena_lash_time,
				0.95, UiPalette.STATUS_CAPTURED)
	var struck: Array[Enemy] = RuneHits.widen(get_tree(), words, stats, targets, points)
	RuneHits.strike(struck, damage, words, stats, scale)
	RuneEffects.zap(self)
	fired.emit(words, struck.size())
	return true
