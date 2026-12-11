class_name SphaeraSigil
extends Node
## `sphaera`, a sigil: every living enemy within `sphaera_radius` of the player takes `sphaera_damage`, walls or not.
## It takes infusions, but an infused sphaera loses `sphaera_infused_damage_loss` (once, however many): the effects
## are what it pays for. `cerci` widens it to everything within `cerci_radius` of each enemy caught; `arresto` slows
## them all; `ampli` widens the sphere and cerci's areas; `foro` doesn't fit (not hitscan). `lego` doubles the damage
## and the loadout winds it up first (`SigilWindUp`). No cooldown: a sigil is spent in one cast (the loadout empties
## the slot).

## Emitted for each cast, for the playtest log: the spell's words and how many enemies it hit.
signal fired(words: PackedStringArray, hits: int)

var stats: RuneStats

var _body: Player


func setup(rune_stats: RuneStats, body: Player) -> void:
	stats = rune_stats
	_body = body


## Casts the spell `words` (sphaera and its infusions). Always casts.
func fire(words: PackedStringArray) -> bool:
	var centre: Vector3 = _body.global_position + Vector3.UP
	var damage: float = stats.sphaera_damage
	if words.size() > 1:
		damage = maxf(damage - stats.sphaera_infused_damage_loss, 0.0)
	var scale: float = RuneHits.damage_scale(words, stats)
	damage *= scale
	var radius: float = stats.sphaera_radius * RuneHits.radius_scale(words, stats)
	var struck: Array[Enemy] = RuneHits.enemies_near(get_tree(), PackedVector3Array([centre]), radius)
	var points := PackedVector3Array()
	for enemy: Enemy in struck:
		points.append(enemy.get_center())
	struck = RuneHits.widen(get_tree(), words, stats, struck, points)
	RuneHits.strike(struck, damage, words, stats, scale)
	RuneEffects.area(get_tree().current_scene, centre, radius)
	RuneEffects.zap(self)
	fired.emit(words, struck.size())
	return true
