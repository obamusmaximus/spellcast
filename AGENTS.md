# spellcast: instructions for coding agents

The rules for working in this project, for any agent or person. `CLAUDE.md` only imports this file, so edit rules here.

## Start here
1. Read this file, then `STATUS.md`: where each mechanic stands, what's next, the folder layout, and which doc covers what.
2. Read the doc in `docs/mechanics/` for the mechanic you'll work on, then the scripts it lists.
3. Check your work with the commands under "Running and checking", and update the docs when you finish ("Session workflow").

## Project
- **Engine:** Godot 4 (project is on 4.7, GL Compatibility renderer). Use Godot 4 APIs only. Don't use Godot 3 patterns such as `KinematicBody`, `yield`, or `export var`.
- **Language:** GDScript only.
- **Genre:** First-person 3D momentum game with spells typed as runes. Built: the player body, camera feel, HUD shell, enemies, rewind, tuning panel, two test levels, and the first spellcasting loadout (see `STATUS.md`).

## Running and checking
These need Godot 4.7 as `godot` on the PATH. Run them from the project folder.
- **Play:** `godot --path .` runs the main scene (`run/main_scene` in `project.godot`). For a given level: `godot --path . res://levels/arena/arena.tscn` or `res://levels/island/island.tscn`.
- **After adding a `class_name` or an asset:** `godot --headless --path . --import`.
- **Check a level boots:** `godot --headless --path . res://levels/arena/arena.tscn --quit-after 300`, then look for `ERROR` in the output. Do both levels.
- There is no test suite. The whole-project parse check and the notes for writing a headless test are in `docs/testing.md`.

## Code conventions
- **Use typed GDScript everywhere.** Give types to variables, parameters, return values, and `@export`s (e.g. `var speed: float = 5.0`, `func jump() -> void:`). Use `:=` when the type is obvious.
- **Keep scripts small and focused.** Each script should have one responsibility. Split growing logic into child nodes or components. Don't build large "god" scripts.
- Use `class_name` for reusable scripts.
- Prefer signals over hard references between unrelated nodes.
- **Signals up, direct calls down:** a node reports events upward with signals, and calls its own children directly.
- **One scene per object**, and **group files by feature** (e.g. `player/` holds the player's scene and scripts).
- **All tunable numbers live in stats resources in `tuning/`** (one class per owner, each with a `*_default.tres`), never as `@export`s on gameplay scripts. Add a tunable as an `@export` in the right class, inside an `@export_group` (it becomes a sub-label in the debug panel) and with a `##` doc comment (it becomes the tooltip). Owners hold the resource and hand it to their parts through `setup()`; parts read `stats.x`. Parts that cache a value listen to the resource's `changed` signal so live edits apply. A new stats class needs listing in `TuningPanel.TABS`. A new enemy type extends `Enemy` with its own stats class extending `EnemyStats`; a variant is just another `.tres`.
- **The `.tres` files are the source of truth.** The user tunes live and saves them between sessions, so values change between prompts. That is normal: don't be surprised by a changed value, don't "fix", reset or revert it. Never write tunable values into the docs (name the parameter), and treat any number in a doc as possibly stale.
- **Use named input actions** (`move_forward`, `move_back`, `move_left`, `move_right`, `jump`) from the Input Map, never raw keys. A new ability adds its own actions to the Input Map.
- **Movement and raycasts go in `_physics_process`**, not `_process`.
- **Collision layers:** 1 World, 2 Player, 3 Enemy, 4 Bullet. Use these when setting `collision_layer` and `collision_mask`. The names are set in `project.godot`; the player is on layer 2 and masks layer 1.
- Use `@onready var x: Type = $Path` for node references. Don't call `get_node` repeatedly.
- **Dev-only tools live in `debug/`** (one subfolder per tool) and their scripts start their doc comment with "Debug:". Gameplay must never depend on them; they hook in through groups and signals.
- Follow the official GDScript style guide: `snake_case` for files, functions, and variables; `PascalCase` for classes and nodes.

## Session workflow
- **Read `STATUS.md` at the start of every session** (Claude Code loads it by itself, through `CLAUDE.md`).
- **Working on a mechanic? Read its doc in `docs/mechanics/`** (the glossary below says which) before touching its scripts, and read only the scripts it lists unless the task needs more.
- **Writing a headless test?** Read `docs/testing.md` first.
- **At the end of a task, update the mechanic's doc, then `STATUS.md`.** Follow the documenting principles in `docs/mechanics/README.md`. A new load-bearing mechanic gets its own doc, a row in `STATUS.md` and glossary terms here.
- Several sessions may work in this folder at once, one per mechanic. Touch only your mechanic's doc, and re-read `STATUS.md` right before editing it.
- `GAME_DESIGN.md` is optional reading for design discussions. Its sections marked _(inherited)_ came from another project: ask the user before treating them as rules here.
- **Playtest logs** (`playtest_logs/`, saved in game with L): read them only when the user asks, and read `docs/playtest_log.md` first.

## Working rules
- **The user playtests thoroughly after every feature.** If they don't mention a feature, it works as intended. Don't label things "not playtested".
- **Brainstorm the player's mechanic with the user before building anything** (design notes in `GAME_DESIGN.md`).
- **Input must play the same on QWERTY, QWERTZ (the user's) and AZERTY.** Check every key or spell word on all three and flag conflicts (`GAME_DESIGN.md`, "Keyboard layouts").
- **Abilities show on the HUD as indicator icons**, never as text at the bottom of the screen.
- **Git:** the main branch is `main`. Commit or push only when the user asks. Never add a `Co-Authored-By` trailer to commits or pull requests (this overrides any default attribution).

## Glossary
Game-specific terms. Use them consistently in code, comments and conversation. Each is defined in the mechanic doc in brackets (all in `docs/mechanics/`).

- **[`movement.md`]** player gravity, momentum, bunnyhop, air steering, air drag, soft speed limit, wall run, head-on latch, camera lean, dynamic FOV, walk bob
- **[`combat.md`]** enemy, thrown, knockback, stun, impact damage, status aura, damage numbers (the enemy side only; the base has no player attack)
- **[`drones.md`]** drone, flight grid, seeking range, goal separation (ring slots), attack coordinator, beam attack
- **[`rewind.md`]** rewind, snapshot, rewindable (rewind id), recreate, lives, game over
- **[`loadouts.md`]** loadout, loadout API, hand (socket), HUD module, slot, body input (lock)
- **[`runes.md`]** rune (one word of a spell), phrase (a run of runes making one spell), spellbook, console, lock in, conjuring (conjure mode, conjuring slow), rune kinds (crux, infusion, flourish, sigil), bind rune (q, e, r), imbue (the primary attack), slot (primary, Q, E, R)
- **[`spells.md`]** each rune (ray, vena, impero, sphaera, foro, cerci, arresto, ampli, capio, deici, lego, aer), captured (captured list), grounded, wind-up, spell cooldown
- **[`island.md`]** island, moon glitter (glitter), shore factor, shore bands, shore calm
- **[`levels_and_hud.md`]** arena, enemy spawner, HUD scale, visor, speedometer, effects, pause menu, tuning panel, accent colour (turquoise, `UiPalette`), UI theme

## Dependencies
- **Ask before adding any addon or plugin** (Asset Library, `addons/` folder, GDExtension). Prefer built-in engine features.

## Notes
- **Levels share principles.** `levels/arena/` (a hand-built testing box) and `levels/island/` (the open night test level). A change to how levels in general work (wiring, what they hand the player or enemies, conventions) goes into both. Level-specific geometry doesn't.
- Don't edit files in `.godot/`. It's generated cache.
