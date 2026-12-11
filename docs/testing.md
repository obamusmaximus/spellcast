# Headless testing

Read before writing a headless or `--script` test harness. Add a line here when a harness trips on something new. The everyday commands (play, import, boot a level) are in `AGENTS.md`.

## Whole-project parse check
`--import` doesn't parse every script, and `load()` returning non-null doesn't mean the script compiled, so load everything and read the output. Save this outside the project (so it isn't imported) as `parse_check.gd`:

```gdscript
extends SceneTree
## Loads every script, scene and resource, so a broken one prints its error.

func _init() -> void:
	_load_all("res://")
	quit()


func _load_all(dir: String) -> void:
	for file: String in DirAccess.get_files_at(dir):
		if file.get_extension() in ["gd", "tscn", "tres"]:
			load(dir.path_join(file))
	for sub: String in DirAccess.get_directories_at(dir):
		if not sub.begins_with("."):
			_load_all(dir.path_join(sub))
```

Run `godot --headless --path . --script /path/to/parse_check.gd` and look for `SCRIPT ERROR` and `Parse Error`; the exit code is 0 either way. Then boot both levels (`AGENTS.md`).

## Notes for writing a harness
- New `class_name`s need `godot --headless --import` before headless runs can see them.
- A player death rewinds the level while lives last. The rewind plays out over a few real seconds (`RewindSequence`, pausing the tree in the middle), so wait on `process_frame` until `Rewind._sequence.is_running()` is false before checking the result, and the last one freezes the whole tree. Set a huge `Health` (`health.setup(1.0e9)`) in a test that gets shot.
- `EnemyEffects.death` uses `get_tree().current_scene`, which is null when a script adds the level to `root`. The resulting "add_child on null" error is harmless.
- Run one level load per process when comparing several loads.
- A GDScript lambda captures locals by value: assigning to an outer variable inside one (a signal callback collecting results) changes nothing outside. Mutate a container instead (`got[0] = x`).
- The arena is a small walled box with a pillar in front of the spawn view, so projectiles and homing hit geometry within a few dozen metres. Test open-air flight on the island, with the player lifted well above the ground.
- For a deterministic run (comparing a trace before and after a refactor), pass `--fixed-fps 60`; without it the physics step count follows wall time. Don't use it for anything timed in real seconds (the rewind sequence): those barely advance at that pace.
- The headless display server has no keyboard layout: `DisplayServer.keyboard_get_label_from_physical` errors there, so code that reads key labels checks `DisplayServer.get_name() == "headless"`.
- Simulate typing with `Input.parse_input_event` on `InputEventKey`s (set `keycode`, `physical_keycode` and `unicode`), then `Input.flush_buffered_events()`; they reach `_input` handlers like real keys.
- A body moved by setting `global_position` isn't where physics queries (`intersect_ray`) see it until the next physics frame: `await physics_frame` before casting at it.
