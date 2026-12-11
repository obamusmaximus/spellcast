# Runes (the first spellcasting loadout: console, phrases, slots)

Read this before working on the rune loadout, the console, conjuring, the phrase grammar, slots or the rune HUD. What each rune does is in `spells.md`. Update it at the end of the task (see `docs/mechanics/README.md`). Name tunables, never their values.

**Scripts:** `runes/rune_loadout.gd` (`RuneLoadout`, the loadout), `runes/spellbook.gd` (`Spellbook`, every rune's word, kind and text), `runes/phrase.gd` (`Phrase`, judging), `runes/rune_typing.gd` (`RuneTyping`, the console's keyboard), `runes/conjure_camera.gd` (`ConjureCamera`), `runes/conjure_time.gd` (`ConjureTime`), `runes/hud/` (`RuneHud` module: `RuneCrosshair`, `RuneConsoleView`, `SpellbookPage`, `SlotKey`, `AerGauge`, `CapturedList`). Body side: `player/body_input.gd`. Tunables: `RuneStats` (Runes tab), "Conjuring" group here, the rest in `spells.md`.
**Related:** the runes themselves in `spells.md`; the loadout seam in `loadouts.md`; the design in `GAME_DESIGN.md` ("Core verb: spellcasting").

## Intent
Spells are typed as invented words (**runes**), so the name is the input and the power feels earned. A spell is a **phrase** of runes. Built as a loadout so the other input ideas (stratagem codes) can be prototyped next to it and swapped in.

## How it works
- **Console:** `conjure` (Shift or Return) opens it and enters **conjuring**. Letters type a rune, Space locks it in, Backspace deletes, Shift or Return closes it (locking in a word still being typed). Typed characters are read, lower-cased and kept to a to z, so words spell the same on every layout. Key events are consumed while open, Escape excepted. `RuneConsoleView` draws a row of chips under the crosshair: green (exists and fits), red (doesn't), a turquoise key cap for a bind rune, the word being typed in white. Typos are never corrected.
- **Conjuring:** the body's keys are locked (`Player.set_body_input_locked`, through `BodyInput`), so WASD and Space type instead of moving; momentum carries the body and Player's own gravity, drag and wall run still run. Casting is off.
  - **Time slow** (`ConjureTime`, a PvE crutch, likely temporary): time runs at `conjure_time_scale` (`Engine.time_scale`), eased in and out over `conjure_time_ease` real seconds. It writes the scale only while slow or easing back; going down it lets go so the rewind sequence starts from that pace and owns it, and game over or leaving the tree resets it to 1. The conjure camera and the console view run on real time.
  - **Framing** (`ConjureCamera`): turns the body's yaw and the head's pitch toward the largest group of enemies that fits in the view at once, centring the group's visual mass (the mean of the directions to its members). Omnidirectional: every enemy within `conjure_scan_range` with a clear line from the camera. A group fits within the smaller half view angle times `conjure_frame_share` of one centre; candidate centres are each enemy and each pair's midpoint; ties go to the one nearest the current look. Rescans every `conjure_scan_interval`, turns at `conjure_turn_speed`. Mouse look is off while it frames a group.
- **Rune kinds** (`Spellbook.Kind`): **crux** (the base of a spell), **infusion** (an effect modifier on the base), **flourish** (evasion, cast the moment it is locked in), **sigil** (long runes channelling ultimates; a base like a crux, spent in one cast), and the **bind** runes `q`, `e`, `r`.
- **Phrase grammar** (`Phrase.try_add`): `[q|e|r] (crux|sigil) infusion*`, or `(q|e|r) flourish`. One base, first. Infusions after a crux or sigil, any number, each once, and only if it fits (`needs` against the base's `tags`). Anything else is red and leaves the phrase as it was. A bind rune anywhere starts a new phrase bound to that key; a phrase without one imbues the primary attack (`cast_primary`, left mouse). A flourish right after a bind rune binds to that key; anywhere else it casts on lock-in.
- **Effect as typed:** a phrase's spell goes to its slot as soon as its base is locked in, and each infusion updates it. A slot keeps its old spell until the new phrase's base arrives. Slots: primary, Q, E, R (`cast_q`, `cast_e`, `cast_r`, physical keys).
- **Sigils are spent:** binding a sigil remembers what the slot held; casting it puts that back. A spent sigil stays spent through a rewind.
- **Unbound sigils go off:** a sigil phrase with no bind rune doesn't touch the primary; it is held and goes off as its phrase ends: when the console closes or a bind rune starts the next phrase (with whatever infusions were added by then). Casting while conjuring is otherwise off; this is the one exception. A sigil with lego winds up first (`spells.md`).
- **Spellbook** (`spellbook`, Tab, console open or not): pauses the game (the loadout sets `paused`; `RuneTyping` runs while paused). While open every key is consumed and Tab or Escape closes it (Escape doesn't reach the pause menu); it won't open while something else has the game paused. `SpellbookPage`: a dimmed backdrop and one panel, the grammar as tokens, every rune by kind in two columns balanced by row count (spelled in key caps, the caps column as wide as the longest rune), and the controls. Built from `Spellbook`; laid out for the 1440p base canvas and scaled down to fit 92% of any window.
- **HUD** (`RuneHud`): the crosshair (white, turquoise once the primary is imbued, a cooldown ring, a wider ring while a lego sigil winds up), the console, the spellbook, the Q, E, R keys in the ability row (faint when empty, opaque when bound, a cooldown sweep and a flash on cast, a small diamond for a sigil; the letter is the layout's label for the physical key), aer's flight gauge after them, and the captured list top left (`spells.md`, capio). Cooldowns come from `RuneLoadout.get_slot_cooldown`.
- **Rewind:** captures each crux's cooldown, aer's state and a sigil wind-up (`spells.md`); the console and spellbook close. Bindings are kept: they are the player's preparation, not world state.

## Settled
- Runes lock in with Space and take effect as typed; Shift or Return opens and closes; Tab shows the spellbook.
- A flourish casts on lock-in, or binds to a key right after a bind rune.
- A sigil binds to a key for one cast; unbound, it goes off as its phrase ends.
- The spellbook pauses the game.

## Tried and passed on
(nothing yet)

## Known issues and open questions
- **Layout conflict:** the bind runes are typed letters but the cast keys are physical keys. On AZERTY the physical Q key prints A, so the HUD key shows "A" while the rune that binds it is still `q`. Open: bind runes by the key's label, or rename them.
- **Space as a conjure key:** asked for alongside Shift and Return, not bound: Space is jump outside the console and the lock-in key inside it, so it can't also open or close it.
- **Conjuring slow:** PvE only, if kept at all (`GAME_DESIGN.md` worries conjure mode becomes a pause menu). No PvE/PvP switch exists yet; `conjure_time_scale` at 1 turns it off. Audio isn't slowed with it.
- No cost on flourishes yet (a bound aer can chain).
- The conjure camera can face a group the player can't stay safe from; whether to keep framing while aer flies is open.
