# GAME DESIGN (working outline)

**Optional reading.** Not needed at the start of a session; `AGENTS.md` and `STATUS.md` are enough for coding work. Open this when discussing game design, level structure or progression. It records where a design discussion got to, so it holds decisions, leanings and open questions. Nothing here is final unless marked **Decided**. No tunable values belong here (name the parameter, the value lives in `tuning/`).

**Inherited content.** This base was copied from another of the user's projects, so some sections below are that project's design, not this game's. Sections marked _(inherited)_ haven't been reviewed for this game yet. Confirm with the user before relying on them.

_Last updated: 2026-11-20_

## Vision
A first-person game where **combat is the hook**, with the player **casting spells by keyboard input** instead of point-and-shoot (see "Core verb: spellcasting"). The body is the inherited momentum feel: heavy and quick on foot, long fast flight in the air, wall running. Format is open: arena, PvE one-man army, or PvP duels. Visual target is a stylized look. The arena and the island are tuning sandboxes, not levels.

## Decided
- **Arena and smaller-scale formats are allowed.** The inherited "not an arena shooter, large sprawling levels" rule was a leftover and is dropped (2026-11-20).
- **No "no plain guns" rule.** Also a leftover, dropped (2026-11-20).
- **Spell combinations are systemic** (see below).
- **Area casts are drawn by the crosshair tracing the ground**, like a brush.
- **Keyboard layout never changes gameplay.** QWERTY, QWERTZ (the user's) and AZERTY must all play the same. Flag every input idea that breaks this.
- _(inherited, unconfirmed)_ Levels are authored, not generated. Stylized visuals, not photoreal. Open-order objectives.

## Core verb: spellcasting (leading candidate, brainstorm)
**Pitch (user's):** the player casts spells by entering them on the keyboard (typing a short word, or a key sequence), with a simple role for mouse gestures. Spells range from shields and evasion to area damage, and combining them makes new effects. Stronger spells are harder to enter. The player is limited by memory, creativity and finger skill, not by cooldowns or levels, so the power feels earned (like learning Mortal Kombat inputs).

**Combinations: Decided.** Systemic: a small set of rules the player can work out logically (spells leave things in the world, such as a wall, a slick or a field, and other spells react to them, as in *Magicka* and *Noita*), not a recipe table.

**First build: Decided (2026-11-20), built as the rune loadout (`docs/mechanics/runes.md`).** Spell words are **runes**; a run of them is a **phrase**. Shift opens a console (conjure mode), Space locks each rune in and it lights green or red, Shift closes it, Tab shows a move-list style spellbook. Rune kinds: **crux** (the base: skill shot, area cast, beam), **infusion** (effect modifiers, several per crux), **flourish** (evasion, cast at once while conjuring), **sigil** (long runes channelling ultimates). A phrase starting with `q`, `e` or `r` binds its spell to that key (shown as Q, E, R keys on the HUD); otherwise it imbues the primary attack. Conjure mode turns the camera to frame the largest group of enemies it can fit in view, scanning all around. First runes: `ray`, `foro`, `cerci`, `arresto`, `aer`.

**Shape (user's, leaning):**
- **Words.** Spells are short invented words that make sense and stick, often Latin-flavoured: `aer` (hover), `foro` (piercing shot). Stronger spells are longer words or combinations: `sphaera siste` slows time for everything within a radius of the player. The name is the input, so a spell teaches itself.
- **Two modes.** In **conjure mode** the player types a sentence that **imbues** their next attacks: form (area cast, close-range burst, skill shot), then modifier (lingering, fiery, shield-piercing), maybe more on top. Movement is limited, so the player is vulnerable. **Fight mode** is WASD play that spends what was conjured.
- **Covering conjure mode's vulnerability.** PvE: a time slow. PvP duel: open. Idea: short defensive spells entered in between (updraft, shield, a random teleport into the air).
- **Left-hand mid-fight spells (user liked, 2026-11-20).** A word made only of left-hand letters (`aer`) can be typed with the right hand still on the mouse, so it can be cast mid-fight. A word that needs the right hand (`foro`, `siste`) means leaving the mouse, so it belongs to conjure mode. Letter choice sets a spell's tier as well as its length.
- **Mouse gestures, simple only:** a whip of the mouse turns the attack into a slash. Drawing an area (crosshair on the ground) casts over it, with less damage the bigger the area.
- **Bound spells:** some spells don't imbue the attack. They are typed once and bound to ability keys, and can be rebound.
- **Simplified fallback:** spells picked before a fight and put on fixed ability keys. The user notes this is close to existing ability shooters, so typing is what sets the game apart.

**Keyboard layouts (flagged conflicts):**
- **Left-hand letters that hold on all three layouts:** Q W E R T A S D F G X C V B. AZERTY only swaps letters within the left hand (A↔Q, Z↔W), so it matches QWERTY. QWERTZ swaps Z and Y across hands. **Mid-fight words therefore avoid Z and Y.**
- **Conflict: that set has only two vowels, A and E.** Mid-fight words get short and consonant-heavy (`aer`, `fax`, `vas`, `cera`). This limits the vocabulary, but it may also make those words recognisable as a family.
- **Read typed characters, not physical keys,** so a word is spelled the same everywhere. Movement already uses physical keys (`project.godot`), which keeps WASD in the same place on every layout.
- **Conflict: mid-fight typing overlaps movement keys.** A, S, D and W are both letters and movement (on AZERTY, Z, Q, S and D are). Typing `aer` in fight mode would also strafe. A typing state needs a way in that keeps the right hand on the mouse, such as holding a mouse thumb button. Momentum carries the player while they type (the console locks the body's keys, `runes.md`).
- **Conflict (bind runes):** `q`, `e`, `r` are typed letters, but their cast keys are physical keys (like WASD). On AZERTY the physical Q key prints A, so the rune `q` binds the key labelled A. Open.
- Avoid accented letters (QWERTZ and AZERTY use dead keys for them). Dvorak and Colemak are out of scope for now.

**Notes to weigh (Claude's, not discussed in depth):**
- The sentence grammar is the rule set: a few forms, elements and modifiers give many spells from few words.
- Conjure mode needs pressure or it becomes a pause menu: time slows but doesn't stop, or it runs on a meter, or it only slows while airborne.
- PvP: make conjuring visible to the opponent (a tell, giving bait and punish), and maybe allow preparing imbues before the fight.
- Bound spells need a cost (charges, few slots, or weaker), or typing becomes a pre-fight menu.
- Another input option, not yet discussed: rune keys around WASD (Q, E, R, F, X, C) pressed as chords, Invoker style.
- A typo fails cleanly and quickly, never auto-corrected. Typed letters show in the world (runes at the hand). The icons-not-text rule covers ability indicators, not this.

**Risks to test early:** whether entering input under fire feels skilful or clumsy; how spells are taught; the spread between fast and slow typists; keyboard rollover on chords; how enemies pressure a player who is typing.

**Prior art:**
- *Magicka*: element keys combined into spells. The closest match, but it's top-down and moves with the mouse.
- *Helldivers 2*: stratagem codes (next section).
- *Dota 2* Invoker: three orbs give ten spells.
- *Arx Fatalis*, *Black & White*: drawn spells.
- *Typing of the Dead*, *Epistory*, *The Textorcist*: typing as combat, without aiming at the same time.
- *In Verbis Virtus*, *Mage Arena*: spells cast by voice.
- Not found: a fast first-person game where keyboard entry is the whole combat.

### Second track: stratagem-style codes (to build and compare)
*Helldivers 2* style: hold a cast key, and WASD becomes arrows for a code of roughly 3 to 8 presses. The HUD lists the known spells with their codes and filters them as you type. A wrong key resets the code. The finished spell is then delivered (aimed, thrown or cast). Codes are always visible, so they turn into muscle memory without study. Longer codes mean stronger spells, and fumbling under pressure is part of the fun. This track uses physical keys, so it is layout-proof. It may end up as a tier of the word system rather than a rival.

### Loadout notes
- The code swaps whole ability sets (`docs/mechanics/loadouts.md`); a spell system goes in as a loadout.
- Ability indicators on the HUD are icons, never text at the bottom of the screen.
- Brainstorm with the user before building any of this.

## Death and respawn: rewind (leaning yes)
**Built (basic):** a fixed `rewind_seconds` window and `lives`, with no checkpoints or calm snapshot yet. How it works is in `docs/mechanics/rewind.md`; this section stays the design.

**Idea:** dying sets the player back about a minute, reverting progress in that window and respawning killed enemies. Game over after 3 deaths. Checkpoints restore lives. It fits cheap failure and lets the player change approach. Precedent: *Prince of Persia: The Sands of Time*, *Hitman*.

**Problems to solve:** a fixed "one minute ago" can be a doomed moment, so prefer the latest calm snapshot. A completed objective should set a hard anchor the rewind can't cross. Rewinding restores old health, so the health model sets how forgiving it is. Dying on purpose as an exploit is bounded by lives. Everything with state must be capturable, **spell effects left in the world included**. Lives vs checkpoints is open.

## Scale _(inherited)_
Derive map size from a target traversal time at full speed; the speed-limit parameters in `PlayerStats` are level-design constraints. Tall landmarks let the player read their speed. Written for sprawling levels; revisit once the format (arena, PvE, duel) is picked.

## Level structure _(inherited, written for sprawling open-order levels)_
Skipping allowed but costly: each objective changes the map. Objective types are threat removal, route unlock, intel, safety net, and power (a loadout option). Skeleton: a main objective that is always reachable but brutal; 4 to 6 levers; 2 or 3 insertion points (Hitman-style); a briefing. Against omnipotence: enemies that tax movement, an alert or reinforcement clock, objectives that demand build-up. May not apply if the format is arena-based.

## Design principles _(inherited)_
Three viable approaches at each decision point. Guidance without waypoints. Cheap failure. Systems, not scripts. One core verb, with new tools as sidegrades, not stat boosts.

## Aesthetic plan _(inherited, summary)_
Direction first (palette, an accent colour reserved for interactive things, shape language), then rendering foundation (decide Forward+ vs Compatibility early), then modular level art, then VFX and polish. Assets come last. Check every look in motion at speed.

## Open questions
- **Format:** arena, PvE one-man army, PvP duel, or a mix.
- **Words vs codes:** which track leads, or how they tier together.
- **Typing state:** how the player enters and leaves it in fight mode (see the layout conflicts above).
- **Conjure mode in PvP.**
- **Health economy:** what restores health. **Lives and checkpoints.** **Hard fail state.** **Mission vs sandbox** (replayed for mastery, or a persistent world).
