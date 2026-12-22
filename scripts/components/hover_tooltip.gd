class_name HoverTooltip
extends CanvasLayer

# ==============================================================================
# BOXCARS 0.1 — Desktop Hover & Mobile Tap-to-Inspect Floating Ability Card
# - Desktop mouse: smoothly tracks cursor, auto-clamped inside any aspect ratio
# - Mobile / Touch Mode: pins cleanly opposite the tapped card (never under
#   your finger!) with a crisp close hint; tapping anywhere dismisses it!
# ==============================================================================

static var instance: HoverTooltip = null

var _panel: PanelContainer
var _category_lbl: Label
var _title_lbl: Label
var _tag_pill: PanelContainer
var _tag_lbl: Label
var _ability_lbl: Label
var _status_lbl: Label
var _footer_lbl: Label
var _visible_now: bool = false
var _pinned_mode: bool = false
var _pinned_anchor: Rect2 = Rect2()
var _pin_frame: int = 0


func _ready() -> void:
	layer = 95
	instance = self
	_build_ui()
	set_process(false)


func _exit_tree() -> void:
	if instance == self:
		instance = null


func _build_ui() -> void:
	_panel = PanelContainer.new()
	_panel.custom_minimum_size = Vector2(300, 0)
	_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_panel.visible = false
	_panel.add_theme_stylebox_override("panel", UITheme.make_panel(
		Color("#1C1411"), UITheme.BRASS, 6, 3, 14, 10, 5
	))
	add_child(_panel)

	var v := VBoxContainer.new()
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_theme_constant_override("separation", 6)
	_panel.add_child(v)

	var top_h := HBoxContainer.new()
	top_h.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top_h.add_theme_constant_override("separation", 8)
	v.add_child(top_h)

	var left_v := VBoxContainer.new()
	left_v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	left_v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	left_v.add_theme_constant_override("separation", 1)
	top_h.add_child(left_v)

	_category_lbl = UITheme.make_label("WESTERN ZODIAC", 12, Color("#4FE3FF"), HORIZONTAL_ALIGNMENT_LEFT, 1)
	_category_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	left_v.add_child(_category_lbl)

	_title_lbl = UITheme.make_label("GEMINI", 16, UITheme.BRASS_HI, HORIZONTAL_ALIGNMENT_LEFT, 2)
	_title_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	left_v.add_child(_title_lbl)

	_tag_pill = PanelContainer.new()
	_tag_pill.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_tag_pill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_tag_pill.add_theme_stylebox_override("panel", UITheme.make_panel(UITheme.WOOD_MID, UITheme.BRASS_DARK, 4, 2, 8, 3, 2))
	_tag_lbl = UITheme.make_label("MYTHIC", 12, UITheme.BRASS_HI, HORIZONTAL_ALIGNMENT_CENTER, 1)
	_tag_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_tag_pill.add_child(_tag_lbl)
	top_h.add_child(_tag_pill)

	var ab_well := PanelContainer.new()
	ab_well.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ab_well.add_theme_stylebox_override("panel", UITheme.make_well(UITheme.WELL_DARK, UITheme.WOOD_LIGHT, 10, 8))
	v.add_child(ab_well)

	_ability_lbl = UITheme.make_label("", 12, Color("#FAF4E6"), HORIZONTAL_ALIGNMENT_LEFT, 1)
	_ability_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_ability_lbl.custom_minimum_size = Vector2(266, 0)
	_ability_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ab_well.add_child(_ability_lbl)

	_status_lbl = UITheme.make_label("", 12, Color("#6CE6AC"), HORIZONTAL_ALIGNMENT_LEFT, 1)
	_status_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_status_lbl.custom_minimum_size = Vector2(272, 0)
	_status_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_child(_status_lbl)

	_footer_lbl = UITheme.make_label("", 12, UITheme.TEXT_MUTED, HORIZONTAL_ALIGNMENT_LEFT, 1)
	_footer_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_footer_lbl.custom_minimum_size = Vector2(272, 0)
	_footer_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_child(_footer_lbl)


static func show_tip(data: Dictionary) -> void:
	if instance:
		instance._display(data, false, Rect2())


static func show_pinned(data: Dictionary, anchor_rect: Rect2 = Rect2()) -> void:
	if instance:
		instance._display(data, true, anchor_rect)


static func hide_tip() -> void:
	if instance:
		instance._hide()


static func is_pinned_open() -> bool:
	return instance != null and instance._visible_now and instance._pinned_mode


func _display(data: Dictionary, pinned: bool, anchor_rect: Rect2) -> void:
	_pinned_mode = pinned
	_pinned_anchor = anchor_rect
	_pin_frame = Engine.get_process_frames()

	_category_lbl.text = str(data.get("category", "ABILITY"))
	var accent: Color = data.get("accent", UITheme.BRASS_HI)
	_category_lbl.add_theme_color_override("font_color", accent)
	_title_lbl.text = str(data.get("title", ""))

	var badge: String = str(data.get("badge", ""))
	_tag_pill.visible = not badge.is_empty()
	_tag_lbl.text = badge

	_ability_lbl.text = str(data.get("desc", ""))

	var status_txt: String = str(data.get("status", ""))
	_status_lbl.visible = not status_txt.is_empty()
	_status_lbl.text = status_txt

	var foot_txt: String = str(data.get("footer", ""))
	if pinned:
		foot_txt = (foot_txt + "\n" if not foot_txt.is_empty() else "") + "[Tap anywhere else to close]"
	_footer_lbl.visible = not foot_txt.is_empty()
	_footer_lbl.text = foot_txt

	_panel.reset_size()
	_panel.visible = true
	_visible_now = true
	set_process(not pinned)
	call_deferred("_reposition")


func _hide() -> void:
	_visible_now = false
	_pinned_mode = false
	set_process(false)
	if _panel:
		_panel.visible = false


func _input(event: InputEvent) -> void:
	if not _visible_now or not _pinned_mode:
		return
	# Avoid dismissing on the exact same frame the tap opened it
	if Engine.get_process_frames() <= _pin_frame:
		return
	if MobileUI.is_primary_press(event):
		# If user tapped inside the same anchored card (e.g. its SELL/BUY button), let it proceed & close cleanly
		call_deferred("_hide_if_stale", _pin_frame)


func _hide_if_stale(old_frame: int) -> void:
	if _pinned_mode and _pin_frame == old_frame:
		_hide()


func _process(_delta: float) -> void:
	if _visible_now and not _pinned_mode:
		_reposition()


func _reposition() -> void:
	var vp := get_viewport()
	if vp == null:
		return
	var vp_size := vp.get_visible_rect().size
	var ins := MobileUI.get_safe_insets(vp)
	var psize := _panel.size
	if psize.x < 20.0:
		psize = Vector2(304.0, 150.0)

	var min_x := 14.0 + float(ins["left"])
	var max_x := vp_size.x - psize.x - 14.0 - float(ins["right"])
	var min_y := 14.0 + float(ins["top"])
	var max_y := vp_size.y - psize.y - 14.0 - float(ins["bottom"])

	var x: float
	var y: float
	if _pinned_mode and _pinned_anchor.size.x > 1.0:
		var a := _pinned_anchor
		var cx := a.position.x + a.size.x * 0.5
		if cx > vp_size.x * 0.58:
			# Right Dock / right side -> pin cleanly to the LEFT of the card!
			x = a.position.x - psize.x - 16.0
			y = a.position.y + a.size.y * 0.5 - psize.y * 0.5
		elif cx < vp_size.x * 0.42:
			# Left Dock / left side -> pin cleanly to the RIGHT of the card!
			x = a.position.x + a.size.x + 16.0
			y = a.position.y + a.size.y * 0.5 - psize.y * 0.5
		else:
			# Center area (Shop card / Boss plate) -> place cleanly below or above!
			x = cx - psize.x * 0.5
			if a.position.y > vp_size.y * 0.48:
				y = a.position.y - psize.y - 14.0
			else:
				y = a.position.y + a.size.y + 14.0
	else:
		var m := vp.get_mouse_position()
		x = m.x + 20.0
		if x > max_x:
			x = m.x - psize.x - 20.0
		y = m.y - psize.y * 0.35

	_panel.position = Vector2(roundf(clampf(x, min_x, maxf(min_x, max_x))), roundf(clampf(y, min_y, maxf(min_y, max_y))))
