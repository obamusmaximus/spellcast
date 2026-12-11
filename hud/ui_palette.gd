class_name UiPalette
extends RefCounted
## The game's interface colours in one place: the turquoise accent (interactive and highlighted things: the HUD's
## accents, menu buttons' active states, tuning headers), the rune console's lock-in colours and the enemies'
## status auras. The menu theme (`menus/ui_theme.tres`) repeats the accent in its style boxes, since a theme file can't read a script constant.

## The accent: a readable turquoise.
const ACCENT: Color = Color(0.25, 0.88, 0.82)
## The accent dimmed, for outlines and inactive marks.
const ACCENT_DIM: Color = Color(0.25, 0.88, 0.82, 0.45)
## A rune that exists and fits the phrase.
const VALID: Color = Color(0.35, 0.95, 0.45)
## A rune that doesn't exist or doesn't fit.
const INVALID: Color = Color(1.0, 0.3, 0.25)

## Status auras on enemies (`StatusAura`), one colour per effect a spell leaves on them.
## Slowed (`arresto`).
const STATUS_SLOWED: Color = Color(1.0, 0.82, 0.15)
## Captured (`capio`): violet, apart from the turquoise accent and the yellow slow. Also the captured list's mark.
const STATUS_CAPTURED: Color = Color(0.72, 0.45, 1.0)
