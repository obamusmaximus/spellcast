# Spells (what each rune does)

Read this before working on a crux, infusion, flourish or sigil, or adding one. The console, grammar, slots and HUD are in `runes.md`. Update it at the end of the task (see `docs/mechanics/README.md`). Name tunables, never their values.

**Scripts:** `runes/ray_crux.gd` (`RayCrux`), `runes/vena_crux.gd` (`VenaCrux`), `runes/impero_crux.gd` (`ImperoCrux`), `runes/sphaera_sigil.gd` (`SphaeraSigil`), `runes/sigil_wind_up.gd` (`SigilWindUp`), `runes/aer_flourish.gd` (`AerFlourish`), `runes/spell_cooldown.gd` (`SpellCooldown`), `runes/rune_hits.gd` (`RuneHits`, every infusion's scaling and effects), `runes/rune_effects.gd`, `runes/hud/captured_list.gd`. A new rune also gets an entry in `Spellbook.RUNES` and a case in `RuneLoadout._cast_words`. Enemy side (`combat.md`): `Enemy.slow`, `capture`, `ground`, `StatusAura`. Body side: `Player.is_jump_held`, `BodyGravity.set_scale`. Tunables: `RuneStats` (Runes tab), one group per rune.
**Related:** `runes.md` (how spells are typed and bound); `combat.md` (the enemy side).

## How it works
- **Cooldowns:** one `SpellCooldown` per crux, shared by every spell built on it whichever key; it remembers the length it was started with (lego lengthens it), so the HUD sweep reads true. Sigils have none (spent in one cast).
- **Infusions combine:** order doesn't matter and the shares multiply. `RuneHits` holds the scaling (`damage_scale`, `radius_scale`, `cooldown_scale`) and `strike` (arresto, capio, then damage, or deici instead).

### Cruxes
- **ray** (tags hitscan): hitscan from the camera along the crosshair, out to `ray_range`, stopped by the world. Plain, it hits the first enemy for `ray_damage`. Cooldown `ray_cooldown`. A turquoise beam (`ray_beam_time`, `ray_beam_radius`) from a hand point low right, and a zap.
- **vena** (tags homing): a lash at one enemy. Of the living enemies within `vena_range`, in a clear line from the camera and inside a cone `vena_cone_angle` wide around the crosshair (under 180, so never behind), it picks the lowest `vena_crosshair_weight` × angle off the crosshair / the cone's half width + `vena_distance_weight` × distance / range, and hits it for `vena_damage`. No target: nothing happens, no cooldown spent. Cooldown `vena_cooldown`. A bowed beam (`vena_lash_bend`, `vena_lash_time`).
- **impero** (tags captured): hits every captured enemy (capio), anywhere, through walls, for `impero_damage`; a violet beam to each. Its infusions act on each as if hit (cerci around each, deici grounds them, capio re-captures). Nothing captured: nothing happens, no cooldown spent. Cooldown `impero_cooldown`.

### Sigils
- **sphaera** (tags area): every living enemy within `sphaera_radius` of the player takes `sphaera_damage`, through walls. Infused, it loses `sphaera_infused_damage_loss` once (however many infusions) and gains their effects. A turquoise shell shows the sphere.

### Infusions
- **foro** (needs hitscan, so red on vena, impero, sphaera): the beam goes through every enemy in the line, each takes the hit, at `foro_damage_share`.
- **cerci:** every enemy within `cerci_radius` of each point the spell hits (ray: each enemy and the stopping wall, nothing if it hits nothing; vena: the target; impero: each captured; sphaera: each enemy caught) takes the hit, once, at `cerci_damage_share` (sphaera: its own damage instead). A shell shows each area.
- **arresto:** whatever the spell hits is slowed to `arresto_slow` for `arresto_duration` (`Enemy.slow`) and glows yellow: the enemy's state machine, a drone's movement and the beam's whole cycle run on the slowed delta. Strongest factor and longest time win.
- **ampli:** area radii times `ampli_radius_scale` (cerci's areas, sphaera's sphere); damage times `ampli_damage_share`, effects untouched. On ray the beam goes wide instead: every enemy whose body is within `ampli_beam_radius` of the crosshair line, before the world stops it, counts (nearest first; all with foro), at `ampli_beam_damage_share`, drawn at `ampli_beam_opacity`. Fits every base.
- **capio:** no damage at all; whatever it hits is captured for `capio_duration` (`Enemy.capture`, the longer time wins), glows violet (`UiPalette.STATUS_CAPTURED`) and gets a row in `CapturedList` (top left, in capture order: name from `Enemy.get_display_name`, health bar and number, a violet line for the time left).
- **deici:** no direct damage; whatever it hits that is at least `deici_min_height` above the world is grounded (`Enemy.ground`): cast straight down at `deici_fall_speed`, and on landing takes damage by fall height, `deici_low_damage` at `deici_low_height` up to `deici_high_damage` at `deici_high_height`, flat beyond (scaled by lego, ampli, capio). It thuds (sound, burst, dust ring) and is stunned. A body in the `water` group (the island's sea) destroys it.
- **lego:** damage times `lego_damage_scale`, cooldown times `lego_cooldown_scale`. On a sigil it winds up instead (`SigilWindUp`): `lego_wind_up_time` with a rising charge sound and a ring round the crosshair, the player's momentum cut to `lego_momentum_share` at the start and gravity at `lego_wind_up_gravity` throughout (put back after, unless aer set its own meanwhile); then it goes off. One wind-up at a time: a second lego sigil won't cast (a bound one stays bound).

### Flourishes
- **aer:** for `aer_rise_time` it takes the frame (`Loadout.move`) and drives the body straight up, horizontal momentum kept, coasting on to a peak `aer_height` above the cast point; from the peak gravity is `aer_float_gravity` (the float) until landing or a wall run.
  - **Flight** (`aer_flight_time`): starts when the console closes (cutting the rise short), or as the rise ends from a bound key. No gravity; WASD speeds toward `PlayerStats.move_speed` at `aer_flight_acceleration` (faster momentum is turned, not cut), Space rises, otherwise vertical speed settles at `aer_flight_hover_brake`. On the ground without Space the body walks. Then the float. Casting again restarts it. `AerGauge` (ability row) shows the time left.

### Rewind
The loadout captures each crux's cooldown (left and length), aer's phase, flight time, owed flight and gravity scale, and a wind-up (its spell, time left, the gravity to put back; the charge sound resumes where it was). An enemy's slow, capture and grounding fall are in the enemy's snapshot.

## Settled
- vena never picks an enemy behind the player (a cone from the crosshair).

## Tried and passed on
(nothing yet)

## Known issues and open questions
- **ray "piercing":** the brief called the plain ray piercing and `foro` the infusion that makes it pierce. Built as: plain ray stops at the first enemy, `foro` pierces.
- **Readings to confirm in play:** ampli doubles the radius (not the area) and fits every base (on vena or impero without cerci it only costs damage); capio deici does no fall damage but the sea still kills; lego and ampli scale deici's fall damage; impero capio refreshes captures.
- **Sphaera's infusion cost:** read as a flat loss once, however many infusions (two would otherwise zero it). Open: per infusion instead.
- No view model in the hand; beams start at a fixed point in camera space.
- Next: more cruxes (an area cast drawn on the ground, a beam), more sigils, a cost for bound spells; more enemy names as enemy types arrive.
