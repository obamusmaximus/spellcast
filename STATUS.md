# STATUS

Read at the start of every session, after `AGENTS.md`, so keep it short: this is an index. Mechanic detail goes in `docs/mechanics/`, not here.

_Last updated: 2026-12-11_

## Current state
The first-person body and its feel, enemies, rewind, the HUD shell and tuning panel, two test levels, and the first spellcasting loadout (runes typed into a console). The UI accent is turquoise.

| Mechanic | Doc (`docs/mechanics/`) | Where it stands |
|---|---|---|
| Movement | `movement.md` | Player gravity, air turn-rate steering and drag, soft speed limit, double jump with jump cut, wall run and head-on latch, bunnyhop, camera feel (lean, dynamic FOV, shake, walk bob), speedometer dial. |
| Rewind (death, lives) | `rewind.md` | A death spends a life and sets the player (full health), enemies and spawners back `rewind_seconds`; none left is game over. Played, not cut: time slows to a stop, the level plays back under a screen effect, then time eases up. Lives pips on the HUD. |
| Drones (enemy AI) | `drones.md` | Flight over a grid of open air, ring slots around the player, seeking range, attack coordinator, beam attack, recovery back into open air. |
| Runes (spellcasting) | `runes.md` | `RuneLoadout`: Shift/Return console with green/red rune lock-in, conjuring (time slowed, camera framing the largest enemy group), phrase grammar with q/e/r binds (flourishes and one-use sigils bind too), spellbook page (Tab, pauses), Q/E/R slot keys. |
| Spells (the runes) | `spells.md` | Cruxes `ray`, `vena`, `impero` (acts on captured enemies); infusions `foro`, `cerci`, `arresto`, `ampli`, `capio`, `deici`, `lego`; flourish `aer`; sigil `sphaera` (lego winds it up). Captured list top left; status auras violet (captured), yellow (slowed). |
| Combat (enemy side) | `combat.md` | The `Enemy` base: states, thrown and knockback physics, impact damage, slow, status aura, health, damage numbers, effects. Only the rune loadout's spells hurt enemies; nothing grabs or throws one. |
| Loadouts (ability sets) | `loadouts.md` | `Player` calls a swappable `Loadout` at fixed points of its frame; its HUD is a module mounted into the Hud's slots. `player.tscn` runs the rune loadout; no runtime picker yet. |
| Island level (night, water) | `island.md` | The main scene. Island box with the arena's grid lit, a walkable sea, spawners, a flight grid over the water. Night lighting and sky (`NightStats`), faceted water with stepped light, glitter and shore foam (`WaterStats`). Next: the water passes under "Later" in its doc, when wanted. |
| Levels, HUD, menus | `levels_and_hud.md` | The arena: a hand-built testing box, run on its own. HUD in anchor groups bent by a helmet-visor shader: health bar, lives pips, speedometer, damage flash and numbers, death screen. Pause menu and tuning panel in a turquoise theme (Player, Camera, Drone, Level, Water, Runes, Debug). |

## Current goals
1. **Grow the rune loadout** with the user directing it step by step (`runes.md`), and prototype the other input ideas as loadouts beside it.
2. **Make the core feel right:** iron out movement and wall run as the first mechanic lands.
3. **Make it look and sound good.** Textures and sounds are first passes (sounds are synthesized in code).

## Cross-cutting known issues and gotchas
- **Anything with state that changes in play takes part in the rewind** (`rewind.md`): a new enemy type, objective or moving part implements capture and restore. Don't keep state in `await`s or timers.
- Typed `@export var x: Camera3D` loads as null from a `.tscn`. Verify any node export.
- GDScript 4.7: `Array[T]()` doesn't parse (declare a typed local first). A `const` can't hold `PackedVector3Array([...])`. Scalars passed to functions are copies, so return results.
- Input actions: movement, jump, and the rune loadout's `conjure` (Shift, Return), `spellbook`, `cast_primary`, `cast_q/e/r`. Typed runes read characters; cast keys are physical (see the AZERTY conflict in `runes.md`).

## Next up
1. **Runes:** playtest feedback, then more cruxes, sigils and costs (`spells.md`). Second track to prototype as its own loadout: stratagem-style codes (`GAME_DESIGN.md`). Input must play the same on QWERTY, QWERTZ and AZERTY.
2. **Loadout picker** once a second loadout exists (`loadouts.md`).
3. **Enemy variants** as extra `.tres` files.
4. **Core feel:** whatever the user's playtests turn up. Per-mechanic next steps are in each doc.
5. **Polish:** landing camera dip, vignette and grain, wind audio, a main menu and a styled pause menu.
6. **Code:** move sound parameters out of `_ready`. Trim the unused grab, throw and pull paths of `Enemy` if no ability uses them (`combat.md`).

## Layout
- Feature folders: `player/` (the body and its parts), `runes/` (the rune loadout and its HUD module), `enemy/` (enemies, the flight grid, the spawner), `hud/`, `menus/`, `effects/` (shared effects, `effects/water/` the sea shaders), `levels/arena/`, `levels/island/`, `rewind/`, `tuning/`, `debug/` (dev-only tools: `debug/tuning/` builds the tuning panel from the stats resources; `debug/playtest_log/`, see `docs/playtest_log.md`). Each mechanic doc lists its scripts. Running, checking and headless tests: `AGENTS.md`, `docs/testing.md`.
