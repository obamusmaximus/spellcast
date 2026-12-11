class_name PlayerStats
extends Resource
## Tunable numbers for the player's body: movement, gravity, air steering, wall run, edge detection, footstep audio and health.
## One .tres per preset (tuning/player_default.tres). The Player scene holds it in `stats` and hands it to its components.
## The debug tuning panel (pause menu) edits these live and can save them back to the .tres.

@export_group("Movement")
## Ground speed (m/s).
@export var move_speed: float = 15.0
## Air control: WASD pushes the horizontal speed toward this value in the input direction (m/s).
@export var air_speed: float = 10.0
## How fast air control adds speed toward air_speed (m/s per second).
@export var air_acceleration: float = 30.0
## Jump velocity (m/s). Jump height is jump_speed squared / (2 * gravity).
@export var jump_speed: float = 10.5
## Double jump velocity as a multiple of jump_speed.
@export var double_jump_factor: float = 1.0
## Releasing jump while still rising from a jump keeps only this share of the upward speed (a tap is a hop,
## a hold is the full jump). 1 = no cut. Wall jumps and launches aren't cut.
@export_range(0.0, 1.0, 0.01) var jump_release_cut: float = 0.5
## Sideways speed (m/s) a double jump adds while A or D is held.
@export var double_jump_sideways: float = 3.0

@export_group("Gravity")
## The player's gravity (m/s squared). Only the player: enemies and thrown things keep the project's 9.8.
## Higher makes jumps shorter and falls quicker, so the player stays down among the buildings.
@export var gravity: float = 25.0
## Gravity multiplier while falling (vertical speed below zero). Above 1 gives a quick drop after the apex.
@export_range(1.0, 3.0, 0.05) var fall_gravity_scale: float = 1.3
## Share of gravity for launch_gravity_time after a launch, so a launch still reaches its aim point.
@export_range(0.0, 2.0, 0.01) var launch_gravity_scale: float = 0.4
## Seconds of launch_gravity_scale after a launch, then full gravity (ends early on landing or a wall run).
@export var launch_gravity_time: float = 1.0

@export_group("Edge detection")
## How far past the body's surface the wall checks reach (m).
@export var edge_reach: float = 0.6
## Lowest ledge that can be climbed (m).
@export var ledge_min_height: float = 0.3
## Highest ledge that can be climbed (m).
@export var ledge_max_height: float = 1.3
## Body radius used by the edge probes (m).
@export var edge_body_radius: float = 0.4
## Below this horizontal speed (m/s) the body is not moving, so no ledge check.
@export var min_ledge_speed: float = 0.5

@export_group("Audio")
## Footstep volume (dB).
@export var footsteps_volume_db: float = -10.0
## Steps per second while walking (1.75x the old 1 / 0.45 s). Walk bob and footsteps share it.
@export var steps_per_second: float = 1.75 / 0.45

@export_group("Health")
## Player hit points. Read once at startup (needs a restart).
@export var max_health: float = 100.0
## Rewinds the player has. Each death spends one and rewinds the level (`RewindStats`); a death with none left is
## game over, so the player dies `lives + 1` times in all. Read once at startup (needs a restart).
@export_range(0, 9) var lives: int = 3

@export_group("Air steering")
## Steer in the air by turning the velocity toward the input at a maximum turn rate, so steering feels the same
## at any speed and never adds energy. Off: the older way, adding sideways speed with a fixed acceleration.
@export var air_turn_rate_enabled: bool = true
## Maximum turn rate in the air (degrees per second).
@export var air_turn_rate_degrees: float = 120.0
## Below this horizontal speed (m/s) the older acceleration is used, so a standing start can still move.
@export var air_turn_min_speed: float = 6.0

@export_group("Air drag")
## Fraction of speed lost per second while airborne, on at any speed (below the soft limit too). 0 = off. Keeps flight from feeling static.
@export_range(0.0, 0.5, 0.005) var air_drag: float = 0.05

@export_group("Bunnyhop")
## Landing with more than walking speed opens a grace window: speed is kept instead of being set to move_speed,
## and a jump inside it leaves the ground with that speed. Off: every landing sets walking speed.
@export var bunnyhop_enabled: bool = true
## Seconds of grace after landing in which a jump keeps the speed. Then the landing sets walking speed.
@export var bunnyhop_window: float = 0.15
## A jump pressed this many seconds before landing still counts as a hop.
@export var bunnyhop_buffer_time: float = 0.12
## Share of the speed above move_speed kept by a hop. 1 keeps it all; less bleeds speed on every hop.
@export_range(0.0, 1.0, 0.01) var bunnyhop_speed_keep: float = 0.95

@export_group("Wall run")
## Horizontal speed (m/s) needed to latch onto a wall.
@export var wall_run_min_speed: float = 12.0
## The run ends when the speed drops below this (m/s).
@export var wall_run_end_speed: float = 6.0
## The compressor brings the run's horizontal speed down to this (m/s), starting wall_run_compress_delay into the run. A head-on latch also keeps at most this.
@export var wall_run_max_speed: float = 50.0
## Seconds into a run before the compressor starts slowing a run that is faster than wall_run_max_speed.
@export var wall_run_compress_delay: float = 0.75
## How fast (m/s per second) the compressor slows a run that is above wall_run_max_speed.
@export var wall_run_compress_rate: float = 5.0
## Acceleration (m/s per second) along the wall while the run is slower than wall_run_accel_max_speed.
@export var wall_run_accel: float = 8.0
## The run accelerates only up to this speed (m/s). A run that starts faster keeps its momentum, with no extra speed.
@export var wall_run_accel_max_speed: float = 42.0
## Largest angle (degrees) between the travel direction and the wall for a hit to count as a graze. Steeper hits are head-on and just slide.
@export_range(5.0, 89.0, 1.0) var wall_run_max_approach_degrees: float = 50.0
## Share of gravity that still applies while wall running.
@export_range(0.0, 1.0, 0.01) var wall_run_gravity_scale: float = 0.04
## Speed pressed into the wall to keep touching it (m/s).
@export var wall_run_stick_speed: float = 3.0
## A wall isn't latched while rising faster than this (m/s). A wall run never runs up the wall: it starts with no upward speed, so a fast climb (a launch) just slides past instead.
@export var wall_run_max_rise_speed: float = 12.0
## Seconds without touching the wall before the run ends.
@export var wall_run_lose_grace: float = 0.12
## Upward speed of a jump off the wall (m/s).
@export var wall_run_jump_speed: float = 11.0
## Speed away from the wall of a jump off it (m/s).
@export var wall_run_jump_away_speed: float = 8.0
## Seconds after a run ends before another can start.
@export var wall_run_cooldown: float = 0.35
## Head-on hits latch onto the wall: the player slides slowly down it, and turning the camera along the wall
## within wall_run_head_on_time starts a wall run that way. Otherwise they let go and fall, and can't latch
## onto a wall again until they land.
@export var wall_run_head_on_enabled: bool = true
## Seconds the head-on latch lasts before the player lets go.
@export var wall_run_head_on_time: float = 1.0
## Speed (m/s) straight back off the wall when jumping from a head-on latch. The player faces the wall, so this is directly backward. The upward speed is jump_speed, as on the ground.
@export var wall_run_head_on_jump_speed: float = 14.0
## Share of gravity while latched head-on (a slow slide down the wall).
@export_range(0.0, 1.0, 0.01) var wall_run_head_on_gravity_scale: float = 0.08
## Turning the look this close to parallel with the wall (degrees) starts the run.
@export_range(0.0, 89.0, 1.0) var wall_run_head_on_turn_degrees: float = 35.0
## A run needs W held unless the travel direction is more than this many degrees from the look (90 = sideways counts as forward, 180 = only exactly backwards is exempt).
@export_range(90.0, 180.0, 1.0) var wall_run_no_key_degrees: float = 120.0
## How far (degrees) the view turns away from the wall when a run starts, so the crosshair isn't left on the wall's edge.
@export_range(0.0, 60.0, 1.0) var wall_run_look_nudge_degrees: float = 20.0
## Seconds that turn takes.
@export var wall_run_look_nudge_time: float = 0.15

@export_group("Speed limit")
## Soft speed limit: above the limit a drag grows quickly with speed, so speed levels off near it instead of stopping dead. Off: no limit.
@export var soft_speed_limit_enabled: bool = true
## The speed (m/s) the drag levels the player off near. It is approximate: the drag does nothing below it, and
## strong forces (a long fall, a reel) can push a little past it.
@export_range(20.0, 200.0, 1.0) var soft_speed_limit: float = 60.0
## How hard the drag pulls back (m/s per second at 1.25x the limit is about this value). Higher holds the limit tighter.
@export var soft_speed_limit_strength: float = 40.0
