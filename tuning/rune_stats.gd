class_name RuneStats
extends Resource
## Tunable numbers for the rune loadout (runes/): conjuring, the console, and each rune. One .tres per preset
## (tuning/rune_default.tres). `RuneLoadout` holds it and hands it to its parts.

@export_group("Conjuring")
## How far the conjuring camera looks for enemies to frame (m).
@export var conjure_scan_range: float = 80.0
## Share of the camera's view a framed group has to fit in (1 = edge to edge). Lower keeps the group off the edges.
@export_range(0.2, 1.0, 0.01) var conjure_frame_share: float = 0.75
## How quickly the camera turns to the group's centre (per second). Higher snaps harder.
@export var conjure_turn_speed: float = 6.0
## Seconds between scans for the largest group. The camera keeps turning toward the last result in between.
@export var conjure_scan_interval: float = 0.15
## Pace of time while conjuring (1 = no slow). A PvE crutch for conjuring's exposure; may go.
@export_range(0.05, 1.0, 0.01) var conjure_time_scale: float = 0.2
## Real seconds time takes to ease into and out of the conjuring slow.
@export_range(0.0, 1.0, 0.01) var conjure_time_ease: float = 0.15

@export_group("Ray")
## Damage of a plain ray, before infusions.
@export var ray_damage: float = 20.0
## Seconds between rays (shared by every spell built on the ray).
@export var ray_cooldown: float = 1.0
## How far the ray reaches (m).
@export var ray_range: float = 150.0
## Seconds the beam stays visible after a shot.
@export var ray_beam_time: float = 0.18
## Thickness of the drawn beam (m).
@export var ray_beam_radius: float = 0.07

@export_group("Vena")
## Damage of a plain vena lash, before infusions.
@export var vena_damage: float = 10.0
## Seconds between lashes (shared by every spell built on vena).
@export var vena_cooldown: float = 0.5
## How far from the player vena finds a target (m).
@export var vena_range: float = 40.0
## Full width of the cone from the crosshair that vena picks targets in (degrees). Under 180, so nothing behind
## the player is ever picked.
@export_range(10.0, 170.0, 1.0) var vena_cone_angle: float = 90.0
## How much nearness to the crosshair counts when picking the target (the angle off it, as a share of the cone's
## half width).
@export_range(0.0, 4.0, 0.05) var vena_crosshair_weight: float = 2.0
## How much nearness to the player counts when picking the target (the distance, as a share of `vena_range`).
@export_range(0.0, 4.0, 0.05) var vena_distance_weight: float = 1.0
## How far the lash bows out sideways, as a share of its length.
@export_range(0.0, 1.0, 0.01) var vena_lash_bend: float = 0.25
## Seconds the lash stays visible.
@export var vena_lash_time: float = 0.22

@export_group("Foro")
## Share of the crux's damage left with foro (it pierces in exchange).
@export_range(0.0, 2.0, 0.01) var foro_damage_share: float = 0.8

@export_group("Cerci")
## Radius of the area hit around each point the crux hits (m).
@export var cerci_radius: float = 10.0
## Share of the crux's damage left with cerci; every enemy in the area takes it.
@export_range(0.0, 2.0, 0.01) var cerci_damage_share: float = 0.3

@export_group("Arresto")
## Pace a hit enemy is slowed to (0.5 = half speed: movement, charge and cooldown).
@export_range(0.0, 1.0, 0.01) var arresto_slow: float = 0.5
## Seconds the slow lasts.
@export var arresto_duration: float = 5.0

@export_group("Aer")
## Height of the updraft's peak above where it was cast (m).
@export var aer_height: float = 25.0
## Seconds the updraft drives the player up. After that the momentum carries them to the peak.
@export var aer_rise_time: float = 1.0
## Share of gravity from the peak until the player lands on any ground (or starts a wall run).
@export_range(0.0, 1.0, 0.01) var aer_float_gravity: float = 0.15
## Seconds of free flight once the console closes after aer (or once a bound aer's rise ends). Then the float.
@export var aer_flight_time: float = 3.0
## How fast flight speeds toward the walking speed (m/s squared), sideways and up.
@export var aer_flight_acceleration: float = 30.0
## How fast vertical speed settles to a hover while Space isn't held in flight (m/s squared). Lower lets upward
## momentum carry longer.
@export var aer_flight_hover_brake: float = 10.0

@export_group("Sphaera")
## Damage to every enemy in the sphere, uninfused.
@export var sphaera_damage: float = 50.0
## Radius of the sphere around the player (m).
@export var sphaera_radius: float = 25.0
## Damage an infused sphaera loses (once, however many infusions): the price of the infusions' effects.
@export var sphaera_infused_damage_loss: float = 40.0

@export_group("Impero")
## Damage to each captured enemy, uninfused.
@export var impero_damage: float = 10.0
## Seconds between imperos (shared by every spell built on impero).
@export var impero_cooldown: float = 3.0

@export_group("Ampli")
## What ampli multiplies a spell's area radii by (cerci's areas, sphaera's sphere).
@export_range(1.0, 4.0, 0.05) var ampli_radius_scale: float = 2.0
## Share of the spell's damage left with ampli. Effects (slow, capture) keep their full strength and time.
@export_range(0.0, 1.0, 0.01) var ampli_damage_share: float = 0.5
## Radius of a ray's beam with ampli (m): enemies this close to the line are hit.
@export var ampli_beam_radius: float = 1.5
## Share of the ray's damage left with ampli (instead of `ampli_damage_share`).
@export_range(0.0, 1.0, 0.01) var ampli_beam_damage_share: float = 0.25
## Opacity of the wide beam drawn with ampli (it would hide the view otherwise).
@export_range(0.05, 1.0, 0.01) var ampli_beam_opacity: float = 0.3

@export_group("Capio")
## Seconds an enemy stays captured after capio hits it.
@export var capio_duration: float = 10.0

@export_group("Deici")
## Speed a grounded enemy is cast down at (m/s).
@export var deici_fall_speed: float = 40.0
## An enemy less than this high above the ground (m) isn't in the air: deici does nothing to it.
@export var deici_min_height: float = 2.0
## Fall height (m) that does `deici_low_damage`. Shorter falls do no less.
@export var deici_low_height: float = 10.0
## Damage of a fall of `deici_low_height`.
@export var deici_low_damage: float = 10.0
## Fall height (m) that does `deici_high_damage`. Longer falls do no more.
@export var deici_high_height: float = 50.0
## Damage of a fall of `deici_high_height`.
@export var deici_high_damage: float = 40.0

@export_group("Lego")
## What lego multiplies a spell's damage by.
@export_range(1.0, 5.0, 0.05) var lego_damage_scale: float = 2.0
## What lego multiplies a crux's cooldown by.
@export_range(1.0, 6.0, 0.05) var lego_cooldown_scale: float = 3.0
## Seconds a sigil with lego winds up before it goes off.
@export var lego_wind_up_time: float = 3.0
## Share of the player's momentum kept when a lego wind-up starts.
@export_range(0.0, 1.0, 0.01) var lego_momentum_share: float = 0.2
## Share of gravity while a lego sigil winds up.
@export_range(0.0, 1.0, 0.01) var lego_wind_up_gravity: float = 0.05
