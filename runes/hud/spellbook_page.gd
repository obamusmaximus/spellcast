class_name SpellbookPage
extends Control
## The spellbook: an input reference page in the style of a fighting game's move list, opened with `spellbook` (Tab)
## over the paused game. A dimmed backdrop, then one panel: the title, the phrase grammar as a row of kind tokens,
## every rune by kind in two balanced columns (each spelled out in key caps, with what it does), and the controls.
## Built from `Spellbook`, so a new rune shows up on its own. Laid out for the 1440p base canvas and scaled down to
## fit whatever window it is in (`FIT_SHARE` of it), so it is never clipped. Full screen in the Center slot.

const FIT_SHARE: float = 0.92
const COLUMN_WIDTH: float = 760.0
const CAP_SIZE: Vector2 = Vector2(34.0, 38.0)

const BACKDROP: Color = Color(0.0, 0.02, 0.03, 0.62)
const PANEL_BACK: Color = Color(0.02, 0.07, 0.08, 0.95)
const INK: Color = Color(0.92, 0.97, 0.97)
const INK_DIM: Color = Color(0.92, 0.97, 0.97, 0.55)

var _panel: PanelContainer
## Each rune row's caps, widened to the widest once built so every description starts at the same place.
var _cap_rows: Array[Control] = []


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false
	var backdrop := ColorRect.new()
	backdrop.color = BACKDROP
	backdrop.mouse_filter = Control.MOUSE_FILTER_IGNORE
	backdrop.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(backdrop)
	var centre := CenterContainer.new()
	centre.set_anchors_preset(Control.PRESET_FULL_RECT)
	centre.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(centre)
	_panel = PanelContainer.new()
	_panel.add_theme_stylebox_override("panel", _panel_box())
	centre.add_child(_panel)
	var margin := MarginContainer.new()
	for side: String in ["left", "right"]:
		margin.add_theme_constant_override("margin_" + side, 44)
	for side: String in ["top", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, 32)
	_panel.add_child(margin)
	var page := VBoxContainer.new()
	page.add_theme_constant_override("separation", 22)
	margin.add_child(page)
	_build(page)
	var widest: float = 0.0
	for caps: Control in _cap_rows:
		widest = maxf(widest, caps.get_combined_minimum_size().x)
	for caps: Control in _cap_rows:
		caps.custom_minimum_size.x = widest


func set_open(open: bool) -> void:
	visible = open
	if open:
		_fit()


func _process(_delta: float) -> void:
	if visible:
		_fit()


## Scales the panel (around its centre) so it fits the window, never above its laid-out size.
func _fit() -> void:
	var drawn: Vector2 = _panel.size * get_global_transform().get_scale()
	var screen: Vector2 = get_viewport_rect().size * FIT_SHARE
	var factor: float = minf(1.0, minf(screen.x / maxf(drawn.x, 1.0), screen.y / maxf(drawn.y, 1.0)))
	_panel.pivot_offset = _panel.size * 0.5
	_panel.scale = Vector2.ONE * factor


func _build(page: VBoxContainer) -> void:
	var head := HBoxContainer.new()
	head.add_child(_label("SPELLBOOK", 40, UiPalette.ACCENT))
	var paused := _label("PAUSED", 18, INK_DIM)
	paused.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	paused.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	paused.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	head.add_child(paused)
	page.add_child(head)
	page.add_child(_grammar())
	page.add_child(_rule())
	page.add_child(_columns())
	page.add_child(_rule())
	page.add_child(_controls())


## Two rows of tokens: [Q E R]? + CRUX or SIGIL + INFUSION ..., and Q E R + FLOURISH (or a flourish alone).
func _grammar() -> VBoxContainer:
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 10)
	box.add_child(_label("A phrase", 20, INK_DIM))
	var spell := _flow([_binds(true), _token("CRUX or SIGIL"), _plus(), _token("INFUSION ..."),
		_note("Without a bind rune it imbues the left mouse attack.")])
	box.add_child(spell)
	var flourish := _flow([_token("FLOURISH"), _note("casts at once,"), _binds(false), _plus(), _token("FLOURISH"),
		_note("binds it to the key.")])
	box.add_child(flourish)
	return box


## Rune kinds in two columns, each page going to the shorter column so far.
func _columns() -> HBoxContainer:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 56)
	var columns: Array[VBoxContainer] = []
	var lengths: Array[int] = [0, 0]
	for i: int in 2:
		var column := VBoxContainer.new()
		column.custom_minimum_size.x = COLUMN_WIDTH
		column.add_theme_constant_override("separation", 14)
		row.add_child(column)
		columns.append(column)
	for page: Dictionary in Spellbook.PAGES:
		var words: PackedStringArray = Spellbook.words_of(page["kind"])
		var side: int = 0 if lengths[0] <= lengths[1] else 1
		var column: VBoxContainer = columns[side]
		if lengths[side] > 0:
			column.add_child(_gap(14.0))
		column.add_child(_section_head(page["title"], page["blurb"]))
		for word: String in words:
			column.add_child(_rune_row(word))
		lengths[side] += words.size() + 2
	return row


func _section_head(title: String, blurb: String) -> VBoxContainer:
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 2)
	box.add_child(_label(title.to_upper(), 24, UiPalette.ACCENT))
	var text := _label(blurb, 17, INK_DIM)
	text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	box.add_child(text)
	return box


func _rune_row(word: String) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 16)
	var caps := HBoxContainer.new()
	caps.add_theme_constant_override("separation", 4)
	_cap_rows.append(caps)
	caps.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	for letter: String in word:
		caps.add_child(_cap(letter.to_upper(), UiPalette.VALID))
	row.add_child(caps)
	var text := _label(Spellbook.describe(word), 19, INK)
	text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	row.add_child(text)
	return row


func _controls() -> HFlowContainer:
	var items: Array[Control] = []
	for pair: Array in [[["Shift", "Return"], "console"], [["Space"], "lock a rune in"], [["Backspace"], "delete"],
			[["Q", "E", "R"], "cast a bound spell"], [["Tab", "Esc"], "close this page"]]:
		var group := HBoxContainer.new()
		group.add_theme_constant_override("separation", 6)
		for key: String in pair[0]:
			group.add_child(_cap(key, UiPalette.ACCENT))
		group.add_child(_label(pair[1], 17, INK_DIM))
		items.append(group)
	var flow := _flow(items)
	flow.add_theme_constant_override("h_separation", 30)
	return flow


## The bind runes as caps, with "?" after them when optional.
func _binds(optional: bool) -> HBoxContainer:
	var box := HBoxContainer.new()
	box.add_theme_constant_override("separation", 4)
	for slot: StringName in Spellbook.SLOTS:
		box.add_child(_cap(String(slot).to_upper(), UiPalette.ACCENT))
	if optional:
		box.add_child(_label("?", 22, INK_DIM))
	return box


func _token(text: String) -> PanelContainer:
	var token := PanelContainer.new()
	var box := StyleBoxFlat.new()
	box.bg_color = Color(UiPalette.ACCENT, 0.14)
	box.border_color = UiPalette.ACCENT_DIM
	box.set_border_width_all(1)
	box.set_corner_radius_all(6)
	box.content_margin_left = 12.0
	box.content_margin_right = 12.0
	box.content_margin_top = 4.0
	box.content_margin_bottom = 4.0
	token.add_theme_stylebox_override("panel", box)
	token.add_child(_label(text, 19, INK))
	token.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	return token


func _plus() -> Label:
	return _label("+", 22, INK_DIM)


func _note(text: String) -> Label:
	var label := _label(text, 17, INK_DIM)
	label.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	return label


func _flow(items: Array) -> HFlowContainer:
	var flow := HFlowContainer.new()
	flow.add_theme_constant_override("h_separation", 12)
	flow.add_theme_constant_override("v_separation", 8)
	for item: Control in items:
		item.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		flow.add_child(item)
	return flow


func _rule() -> ColorRect:
	var rule := ColorRect.new()
	rule.color = Color(UiPalette.ACCENT, 0.25)
	rule.custom_minimum_size.y = 1.0
	rule.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return rule


func _gap(height: float) -> Control:
	var gap := Control.new()
	gap.custom_minimum_size.y = height
	gap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return gap


func _cap(text: String, colour: Color) -> PanelContainer:
	var cap := PanelContainer.new()
	cap.custom_minimum_size = CAP_SIZE
	var box := StyleBoxFlat.new()
	box.bg_color = colour.darkened(0.8)
	box.border_color = colour
	box.set_border_width_all(1)
	box.border_width_bottom = 4
	box.set_corner_radius_all(4)
	# Only a cap with a key name needs side room; a letter fits CAP_SIZE.
	var side: float = 8.0 if text.length() > 1 else 0.0
	box.content_margin_left = side
	box.content_margin_right = side
	box.content_margin_top = 0.0
	box.content_margin_bottom = 0.0
	cap.add_theme_stylebox_override("panel", box)
	var label := _label(text, 19, colour.lerp(Color.WHITE, 0.4))
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	cap.add_child(label)
	cap.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	return cap


func _panel_box() -> StyleBoxFlat:
	var box := StyleBoxFlat.new()
	box.bg_color = PANEL_BACK
	box.border_color = UiPalette.ACCENT_DIM
	box.set_border_width_all(2)
	box.set_corner_radius_all(12)
	box.shadow_color = Color(0.0, 0.0, 0.0, 0.5)
	box.shadow_size = 24
	return box


func _label(text: String, font_size: int, colour: Color) -> Label:
	var label := Label.new()
	label.text = text
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", colour)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return label
