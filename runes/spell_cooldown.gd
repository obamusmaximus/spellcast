class_name SpellCooldown
extends RefCounted
## One crux's cooldown, shared by every spell built on it whatever key it is bound to. A cast starts it for the
## spell's own length (`lego` lengthens it), so the HUD's sweep reads against what was started, not the base time.
## Ticked by its crux in `_physics_process`; captured and restored with the loadout for a rewind.

var _left: float = 0.0
var _total: float = 0.0


func start(seconds: float) -> void:
	_total = maxf(seconds, 0.0)
	_left = _total


func tick(delta: float) -> void:
	_left = maxf(_left - delta, 0.0)


func is_ready() -> bool:
	return _left <= 0.0


## 1 just after a cast, 0 when it can be cast again.
func get_fraction() -> float:
	if _left <= 0.0:
		return 0.0
	return clampf(_left / maxf(_total, 0.001), 0.0, 1.0)


func rewind_capture() -> Dictionary:
	return {&"left": _left, &"total": _total}


func rewind_restore(saved: Dictionary) -> void:
	_left = maxf(saved.get(&"left", 0.0), 0.0)
	_total = maxf(saved.get(&"total", _left), _left)
