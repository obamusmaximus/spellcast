class_name RuneLoadout
extends Loadout
## The first spellcasting loadout: spells typed as runes. `conjure` (Shift) opens the console and enters conjuring: the
## body's keys are locked (WASD and Space are letters now; momentum carries the body) and the camera frames the
## largest enemy group (`ConjureCamera`). Each rune locked in with Space is judged at once (Spellbook, Phrase) and
## lights green or red. Runes take effect as they are typed: a phrase's spell goes to its slot as soon as its crux is
## in, and each infusion after updates it. A phrase starting with `q`, `e` or `r` binds its spell to that key;
## otherwise it imbues the primary attack (left mouse). A bind rune mid-console starts a new phrase. Flourishes cast
## the moment they are locked in, unless one comes right after a bind rune: then it is bound to that key. A sigil is
## the base of a phrase like a crux, but spent in one cast: the slot goes back to what it held before. A sigil with
## no bind rune goes off on its own as its phrase ends (the console closes or a bind rune starts the next); a sigil
## with `lego` winds up first (`SigilWindUp`) and goes off when it is done. Shift (or
## Return) again closes the console and fight mode spends what was conjured.
## While conjuring, time slows (`ConjureTime`). `spellbook` (Tab) pauses the game behind the spellbook page.
## Bindings are the player's preparation, not world state: a rewind keeps them, a spent sigil stays spent (it
## restores the cooldowns and aer).

## The console opened or closed.
signal conjuring_changed(conjuring: bool)
## The word being typed changed.
signal typing_changed(text: String)
## A rune was locked in and judged. `kind` is its Spellbook kind (NONE for an unknown word).
signal rune_judged(word: String, kind: Spellbook.Kind, valid: bool)
## A slot's spell changed (`words` empty: unbound).
signal slot_changed(slot: StringName, words: PackedStringArray)
## A slot's spell was cast.
signal slot_cast(slot: StringName)
## The spellbook page opened or closed (the game is paused behind it).
signal spellbook_changed(open: bool)

@export var stats: RuneStats
@export var hud_scene: PackedScene

var _body: Player
var _phrase := Phrase.new()
## Slot name to its spell's words.
var _slots: Dictionary = {}
var _active: bool = true

@onready var _typing: RuneTyping = $Typing
@onready var _conjure_camera: ConjureCamera = $ConjureCamera
@onready var _conjure_time: ConjureTime = $ConjureTime
## An unbound sigil phrase waiting to go off when its phrase ends. Empty: none.
var _held_sigil := PackedStringArray()
## Slot name to the spell a sigil bound over, which comes back once the sigil is spent.
var _under_sigil: Dictionary = {}

@onready var _ray: RayCrux = $Ray
@onready var _vena: VenaCrux = $Vena
@onready var _sphaera: SphaeraSigil = $Sphaera
@onready var _impero: ImperoCrux = $Impero
@onready var _wind_up: SigilWindUp = $WindUp
@onready var _aer: AerFlourish = $Aer


func setup(body: Player, camera: ShakeCamera, head: HeadLook, _fov: DynamicFov, gravity: BodyGravity,
		_wall_run: WallRun, _hand: Node3D) -> void:
	_body = body
	_conjure_camera.setup(stats, body, head, camera)
	_conjure_time.setup(stats)
	_ray.setup(stats, body, camera)
	_vena.setup(stats, body, camera)
	_sphaera.setup(stats, body)
	_impero.setup(stats, camera)
	_wind_up.setup(stats, body, gravity)
	_wind_up.released.connect(_cast_sigil)
	_aer.setup(stats, body, gravity)
	_typing.opened.connect(_on_console_opened)
	_typing.closed.connect(_on_console_closed)
	_typing.text_changed.connect(typing_changed.emit)
	_typing.rune_entered.connect(_on_rune_entered)
	_typing.spellbook_changed.connect(_on_spellbook_changed)
	for spell: Node in [_ray, _vena, _sphaera, _impero]:
		spell.fired.connect(func(words: PackedStringArray, hits: int) -> void:
			playtest_event.emit(&"spell_cast", {"spell": " ".join(words), "hits": hits}))


func setup_hud(hud: Hud) -> void:
	var module := hud_scene.instantiate() as RuneHud
	hud.mount(module)
	module.setup(self)


func is_conjuring() -> bool:
	return _typing.is_open()


func get_slot(slot: StringName) -> PackedStringArray:
	return _slots.get(slot, PackedStringArray())


## 1 just after the spell in `slot` was cast, 0 when it can be cast again (no cooldown: always 0).
func get_slot_cooldown(slot: StringName) -> float:
	var words: PackedStringArray = get_slot(slot)
	if words.is_empty():
		return 0.0
	var cooldown: SpellCooldown = _cooldown_of(words[0])
	return cooldown.get_fraction() if cooldown != null else 0.0


## Share of a lego sigil's wind-up done, 0 when none is winding.
func get_wind_up_progress() -> float:
	return _wind_up.get_progress()


## Share of aer's free flight left, 0 when not flying.
func get_flight_fraction() -> float:
	return _aer.get_flight_fraction()


func begin_frame() -> void:
	_aer.begin_frame()
	if not _active or _typing.is_open():
		return
	if Input.is_action_just_pressed(&"cast_primary"):
		_cast(Spellbook.PRIMARY)
	for slot: StringName in Spellbook.SLOTS:
		if Input.is_action_just_pressed(&"cast_" + slot):
			_cast(slot)


func move(delta: float, direction: Vector3) -> bool:
	return _aer.move(delta, direction)


func stop_flight_guidance() -> void:
	_aer.stop_flight_guidance()


func set_active(enabled: bool) -> void:
	_active = enabled
	if not enabled:
		_held_sigil = PackedStringArray()
	_typing.set_enabled(enabled)


## Going down: the rewind takes the time scale from wherever the conjuring slow left it.
func go_down() -> void:
	_held_sigil = PackedStringArray()
	_typing.cancel()
	_conjure_time.let_go()
	_wind_up.cancel()
	_aer.end()


func game_over() -> void:
	go_down()
	_conjure_time.reset()


func rewind_capture() -> Dictionary:
	return {&"ray": _ray.get_cooldown().rewind_capture(), &"vena": _vena.get_cooldown().rewind_capture(),
		&"impero": _impero.get_cooldown().rewind_capture(), &"aer": _aer.rewind_capture(),
		&"wind_up": _wind_up.rewind_capture()}


func rewind_restore(state: Dictionary) -> void:
	_held_sigil = PackedStringArray()
	_typing.cancel()
	_ray.get_cooldown().rewind_restore(state.get(&"ray", {}))
	_vena.get_cooldown().rewind_restore(state.get(&"vena", {}))
	_impero.get_cooldown().rewind_restore(state.get(&"impero", {}))
	_aer.rewind_restore(state.get(&"aer", {}))
	_wind_up.rewind_restore(state.get(&"wind_up", {}))


func add_playtest_fields(snapshot: Dictionary) -> void:
	snapshot["conjuring"] = _typing.is_open()
	snapshot["aer_phase"] = AerFlourish.Phase.keys()[_aer.get_phase()]
	snapshot["winding_up"] = _wind_up.is_winding()


func _cast(slot: StringName) -> void:
	var words: PackedStringArray = get_slot(slot)
	if words.is_empty() or not _cast_words(words):
		return
	slot_cast.emit(slot)
	if Spellbook.kind_of(words[0]) == Spellbook.Kind.SIGIL:
		var under: PackedStringArray = _under_sigil.get(slot, PackedStringArray())
		_under_sigil.erase(slot)
		_set_slot(slot, under)


## Casts the spell `words` (base first). Returns true if it went off.
func _cast_words(words: PackedStringArray) -> bool:
	match words[0]:
		"ray":
			return _ray.fire(words)
		"vena":
			return _vena.fire(words)
		"impero":
			return _impero.fire(words)
	match Spellbook.kind_of(words[0]):
		Spellbook.Kind.SIGIL:
			if words.has("lego"):
				return _wind_up.start(words)
			return _cast_sigil(words)
		Spellbook.Kind.FLOURISH:
			return _cast_flourish(words[0], false)
	return false


## Sets off the sigil spell `words` (after its wind-up, with lego).
func _cast_sigil(words: PackedStringArray) -> bool:
	match words[0]:
		"sphaera":
			return _sphaera.fire(words)
	return false


## The cooldown shared by every spell built on the crux `base`, or null (sigils and flourishes have none).
func _cooldown_of(base: String) -> SpellCooldown:
	match base:
		"ray":
			return _ray.get_cooldown()
		"vena":
			return _vena.get_cooldown()
		"impero":
			return _impero.get_cooldown()
	return null


## The phrase being typed is over: an unbound sigil in it goes off.
func _end_phrase() -> void:
	if _held_sigil.is_empty():
		return
	var words: PackedStringArray = _held_sigil
	_held_sigil = PackedStringArray()
	_cast_words(words)


func _on_console_opened() -> void:
	_phrase = Phrase.new()
	_body.set_body_input_locked(true)
	_conjure_camera.set_active(true)
	_conjure_time.set_slow(true)
	conjuring_changed.emit(true)


func _on_console_closed() -> void:
	_body.set_body_input_locked(false)
	_conjure_camera.set_active(false)
	_conjure_time.set_slow(false)
	_end_phrase()
	_aer.release()
	conjuring_changed.emit(false)


func _on_spellbook_changed(open: bool) -> void:
	get_tree().paused = open
	spellbook_changed.emit(open)


func _on_rune_entered(word: String) -> void:
	var kind: Spellbook.Kind = Spellbook.kind_of(word)
	var valid: bool = false
	match kind:
		Spellbook.Kind.BIND:
			_end_phrase()
			_phrase = Phrase.new(StringName(word))
			valid = true
		Spellbook.Kind.FLOURISH:
			if _phrase.accepts_flourish():
				valid = _phrase.try_add(word)
				_set_slot(_phrase.slot, _phrase.to_words())
			else:
				valid = _cast_flourish(word, true)
		Spellbook.Kind.CRUX, Spellbook.Kind.SIGIL, Spellbook.Kind.INFUSION:
			valid = _phrase.try_add(word)
			if valid:
				_take_phrase()
	rune_judged.emit(word, kind, valid)
	playtest_event.emit(&"rune", {"word": word, "valid": valid})


## The phrase changed: an unbound sigil is held to go off as the phrase ends; anything else goes to its slot.
func _take_phrase() -> void:
	var words: PackedStringArray = _phrase.to_words()
	if _phrase.slot == Spellbook.PRIMARY and Spellbook.kind_of(words[0]) == Spellbook.Kind.SIGIL:
		_held_sigil = words
	else:
		_set_slot(_phrase.slot, words)


func _cast_flourish(word: String, from_console: bool) -> bool:
	match word:
		"aer":
			_aer.cast(from_console)
			return true
	return false


func _set_slot(slot: StringName, words: PackedStringArray) -> void:
	var is_sigil: bool = not words.is_empty() and Spellbook.kind_of(words[0]) == Spellbook.Kind.SIGIL
	var was_sigil: bool = not get_slot(slot).is_empty() and Spellbook.kind_of(get_slot(slot)[0]) == Spellbook.Kind.SIGIL
	if is_sigil and not was_sigil:
		_under_sigil[slot] = get_slot(slot)
	elif not is_sigil:
		_under_sigil.erase(slot)
	_slots[slot] = words
	slot_changed.emit(slot, words)
