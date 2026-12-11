class_name Spellbook
extends RefCounted
## Every rune there is: its word, its kind and what it does. A rune is one word of a spell; a phrase (a run of
## runes) makes a spell. The words are typed as characters, so they spell the same on every keyboard layout.
## Kinds:
##  - CRUX: the base of an attack or a spell (a skill shot, an area cast, a beam). One per phrase, first.
##  - INFUSION: an effect modifier on the phrase's crux or sigil. Any number, each once, after it.
##  - FLOURISH: an evasion rune, cast the moment it is locked in; right after a bind rune it binds to that key instead.
##  - SIGIL: a long rune channelling an ultimate ability. The base of a phrase like a crux, but spent in one cast: the
##    slot goes back to what it held before.
##  - BIND: `q`, `e` or `r` starts a phrase whose spell is bound to that key. A phrase without one imbues the primary
##    attack (left mouse).

enum Kind { NONE, CRUX, INFUSION, FLOURISH, SIGIL, BIND }

## Slot names. The primary attack and the three bound keys.
const PRIMARY: StringName = &"primary"
const SLOTS: Array[StringName] = [&"q", &"e", &"r"]

## Word to its entry. `tags`: what a crux is (an infusion's `needs` must be among them). `text`: the spellbook's line.
const RUNES: Dictionary = {
	"ray": {"kind": Kind.CRUX, "tags": ["hitscan"], "text": "A hitscan beam at the crosshair."},
	"vena": {"kind": Kind.CRUX, "tags": ["homing"], "text": "A lash that homes in on the enemy nearest the crosshair and you."},
	"impero": {"kind": Kind.CRUX, "tags": ["captured"], "text": "Strikes every captured enemy, wherever it is. Its infusions act on each."},
	"foro": {"kind": Kind.INFUSION, "needs": "hitscan", "text": "Pierces every enemy in the line. Less damage. Hitscan cruxes only."},
	"cerci": {"kind": Kind.INFUSION, "text": "Hits everything in an area around each hit. Much less damage."},
	"arresto": {"kind": Kind.INFUSION, "text": "Slows what it hits: movement, charge and reload."},
	"ampli": {"kind": Kind.INFUSION, "text": "Doubles the spell's areas; a ray's beam goes wide. Half the damage (a ray: a quarter)."},
	"capio": {"kind": Kind.INFUSION, "text": "No damage, but captures what it hits for a while. Impero acts on the captured."},
	"deici": {"kind": Kind.INFUSION, "text": "Casts what it hits out of the air. The longer the fall, the harder it lands; water destroys it. No other damage."},
	"lego": {"kind": Kind.INFUSION, "text": "Double damage, triple cooldown. A sigil winds up first, holding you nearly still."},
	"aer": {"kind": Kind.FLOURISH, "text": "An updraft. Leaving the console, a few seconds of free flight (Space rises), then a slow float down."},
	"sphaera": {"kind": Kind.SIGIL, "tags": ["area"], "text": "Hits everything in a great sphere around you. Infused, it trades damage for the effect."},
}

## Order the spellbook lists the kinds in, with their headings.
const PAGES: Array[Dictionary] = [
	{"kind": Kind.CRUX, "title": "Crux", "blurb": "The base of a spell. First in a phrase."},
	{"kind": Kind.INFUSION, "title": "Infusion", "blurb": "Modifies the crux. Stack them after it."},
	{"kind": Kind.FLOURISH, "title": "Flourish", "blurb": "Evasion. Cast the moment it's locked in, or bind it to a key."},
	{"kind": Kind.SIGIL, "title": "Sigil", "blurb": "Ultimates. Take infusions; a bound sigil is spent in one cast."},
]


static func kind_of(word: String) -> Kind:
	if StringName(word) in SLOTS:
		return Kind.BIND
	if not RUNES.has(word):
		return Kind.NONE
	return RUNES[word]["kind"]


## The words of every rune of `kind`, in the order they are listed.
static func words_of(kind: Kind) -> PackedStringArray:
	var words := PackedStringArray()
	for word: String in RUNES:
		if RUNES[word]["kind"] == kind:
			words.append(word)
	return words


static func describe(word: String) -> String:
	return RUNES[word]["text"] if RUNES.has(word) else ""


## True if the infusion `infusion` can go on the base `base` (its `needs`, if any, is one of the base's tags).
static func fits(infusion: String, base: String) -> bool:
	var needs: String = RUNES[infusion].get("needs", "")
	if needs.is_empty():
		return true
	var tags: Array = RUNES[base].get("tags", [])
	return tags.has(needs)
