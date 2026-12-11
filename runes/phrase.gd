class_name Phrase
extends RefCounted
## A phrase being typed: the slot its spell goes to, its base and its infusions, in order. The base is a crux or a
## sigil, or a flourish when it comes right after a bind rune (bound to that key instead of cast). Judges each rune as
## it is locked in (`try_add`): a second base, an infusion before the base, the same infusion twice, an infusion on a
## flourish, or one that doesn't fit the base is refused (shown red), and the phrase stays as it was.

var slot: StringName = Spellbook.PRIMARY
var base: String = ""
var infusions: PackedStringArray = PackedStringArray()


func _init(bound_to: StringName = Spellbook.PRIMARY) -> void:
	slot = bound_to


## Adds a base or infusion rune if it fits. Returns false (and changes nothing) if it doesn't.
func try_add(word: String) -> bool:
	match Spellbook.kind_of(word):
		Spellbook.Kind.CRUX, Spellbook.Kind.SIGIL:
			if not base.is_empty():
				return false
			base = word
			return true
		Spellbook.Kind.FLOURISH:
			if not accepts_flourish():
				return false
			base = word
			return true
		Spellbook.Kind.INFUSION:
			if base.is_empty() or Spellbook.kind_of(base) == Spellbook.Kind.FLOURISH:
				return false
			if infusions.has(word) or not Spellbook.fits(word, base):
				return false
			infusions.append(word)
			return true
	return false


## True right after a bind rune: a flourish locked in now binds to the key instead of casting.
func accepts_flourish() -> bool:
	return slot != Spellbook.PRIMARY and base.is_empty()


func has_base() -> bool:
	return not base.is_empty()


## The phrase's spell as its words (base first). Empty without a base.
func to_words() -> PackedStringArray:
	if base.is_empty():
		return PackedStringArray()
	var words := PackedStringArray([base])
	words.append_array(infusions)
	return words
