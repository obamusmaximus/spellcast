class_name RuneHud
extends LoadoutHud
## The rune loadout's HUD module: the crosshair, the console and the spellbook page at the centre, the Q, E and R
## slot keys and aer's flight gauge in the ability row (bottom left), and the captured enemies (top left, on its own). Listens to the loadout's signals and hands each element what it shows.

@onready var _crosshair: RuneCrosshair = $Center/Crosshair
@onready var _console: RuneConsoleView = $Center/Console
@onready var _spellbook: SpellbookPage = $Center/Spellbook
@onready var _keys: Dictionary = {&"q": $AbilityRow/KeyQ, &"e": $AbilityRow/KeyE, &"r": $AbilityRow/KeyR}
@onready var _aer_gauge: AerGauge = $AbilityRow/AerGauge


func setup(loadout: RuneLoadout) -> void:
	_crosshair.setup(loadout.get_slot_cooldown.bind(Spellbook.PRIMARY), loadout.get_wind_up_progress)
	for slot: StringName in _keys:
		(_keys[slot] as SlotKey).setup(slot, loadout.get_slot_cooldown.bind(slot))
	_aer_gauge.setup(loadout.get_flight_fraction)
	loadout.conjuring_changed.connect(_on_conjuring_changed)
	loadout.typing_changed.connect(_console.set_typing)
	loadout.rune_judged.connect(_console.add_rune)
	loadout.slot_changed.connect(_on_slot_changed)
	loadout.slot_cast.connect(_on_slot_cast)
	loadout.spellbook_changed.connect(_spellbook.set_open)


func _on_conjuring_changed(conjuring: bool) -> void:
	if conjuring:
		_console.open()
	else:
		_console.close()


func _on_slot_changed(slot: StringName, words: PackedStringArray) -> void:
	if slot == Spellbook.PRIMARY:
		_crosshair.set_spell(words)
	elif _keys.has(slot):
		(_keys[slot] as SlotKey).set_spell(words)


func _on_slot_cast(slot: StringName) -> void:
	if _keys.has(slot):
		(_keys[slot] as SlotKey).flash()
