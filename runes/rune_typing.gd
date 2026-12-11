class_name RuneTyping
extends Node
## The keyboard side of the console. `conjure` (Shift or Return) opens it; while open, letters type a rune, Space locks it
## in, Backspace deletes, and `conjure` closes it again, locking in a word still being typed. `spellbook` (Tab)
## opens the spellbook page whether the console is open or not (not while the game is paused by something else);
## the loadout pauses the game behind it. While it is open every key is consumed, and Tab or Escape closes it.
## Typed characters are read (not physical keys), lower-cased and kept to a to z, so a word is spelled the same on
## every layout. Key events are consumed while the console is open, except Escape (the pause menu's). Runs while
## paused (for the spellbook). Reports up with signals; the loadout judges the runes.

signal opened
signal closed
signal text_changed(text: String)
signal rune_entered(word: String)
signal spellbook_changed(open: bool)

const MAX_LENGTH: int = 16

var _enabled: bool = true
var _open: bool = false
var _text: String = ""
var _book_open: bool = false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS


func is_open() -> bool:
	return _open


func get_text() -> String:
	return _text


func is_book_open() -> bool:
	return _book_open


## Off while dead and waiting for the rewind: the console closes without locking anything in.
func set_enabled(enabled: bool) -> void:
	_enabled = enabled
	if not enabled:
		cancel()


## Closes the spellbook and the console, without locking in what was being typed.
func cancel() -> void:
	_set_book(false)
	_set_text("")
	if _open:
		_open = false
		closed.emit()


func _input(event: InputEvent) -> void:
	if not _enabled:
		return
	var key := event as InputEventKey
	if _book_open:
		if key != null and key.pressed and not key.echo and (key.is_action_pressed(&"spellbook")
				or key.is_action_pressed(&"ui_cancel")):
			_set_book(false)
		if key != null:
			get_viewport().set_input_as_handled()
		return
	if get_tree().paused or key == null or not key.pressed:
		return
	if key.is_action_pressed(&"spellbook") and not key.echo:
		get_viewport().set_input_as_handled()
		_set_book(true)
		return
	if key.is_action_pressed(&"conjure") and not key.echo:
		get_viewport().set_input_as_handled()
		_toggle()
		return
	if not _open or key.keycode == KEY_ESCAPE:
		return
	get_viewport().set_input_as_handled()
	if key.keycode == KEY_BACKSPACE:
		_set_text(_text.left(-1))
	elif key.keycode == KEY_SPACE:
		if not key.echo:
			_lock_in()
	elif not key.echo and key.unicode != 0 and _text.length() < MAX_LENGTH:
		var letter: String = String.chr(key.unicode).to_lower()
		if letter >= "a" and letter <= "z":
			_set_text(_text + letter)


func _toggle() -> void:
	if not _open:
		_open = true
		_set_text("")
		opened.emit()
		return
	_lock_in()
	_open = false
	closed.emit()


func _lock_in() -> void:
	if _text.is_empty():
		return
	var word: String = _text
	_set_text("")
	rune_entered.emit(word)


func _set_book(open: bool) -> void:
	if open == _book_open:
		return
	_book_open = open
	spellbook_changed.emit(open)


func _set_text(text: String) -> void:
	if text == _text:
		return
	_text = text
	text_changed.emit(_text)
