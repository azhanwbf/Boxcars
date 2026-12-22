class_name UITheme
extends RefCounted

# ==============================================================================
# HOUSE ODDS — Original Espresso Walnut, Antique Brass & Ivory Enamel Pixel Theme
# Tactile analog dice-lounge hardware with exact-integer pixel bitmap fonts!
# ==============================================================================

const PIXEL_FONT: Font = preload("res://assets/fonts/pixel_font.fnt")
const PIXEL_FONT_12: Font = preload("res://assets/fonts/pixel_font_12.fnt")

# Original HOUSE ODDS Material Palette (Warm Walnut, Brass, Velvet & Enamel)
const INK := Color("#140F0D")
const WOOD_DARK := Color("#231915")
const WOOD_MID := Color("#36251E")
const WOOD_LIGHT := Color("#573D31")
const WELL_DARK := Color("#16110F")

const BRASS := Color("#E2A63B")
const BRASS_DARK := Color("#8F6118")
const BRASS_HI := Color("#FAD987")

const IVORY_ENAMEL := Color("#EFE7D4")
const IVORY_LIP := Color("#BCAE91")
const TERRACOTTA := Color("#4A3A33")
const TERRACOTTA_LIP := Color("#261D19")
const PLAQUE_DARK := Color("#1D2A27")
const PLAQUE_LIP := Color("#101816")

const JADE := Color("#289965")
const JADE_DARK := Color("#165E3D")
const OXBLOOD := Color("#C93A3A")
const OXBLOOD_DARK := Color("#7D1F1F")
const TEAL := Color("#257E91")
const TEAL_DARK := Color("#144D59")
const PLUM := Color("#7C4DCD")
const TEXT_MUTED := Color("#B8A99A")

# Compatibility aliases so every component cleanly uses the unified Walnut/Brass palette
const HOUSING_DARK := WOOD_DARK
const HOUSING_MID := WOOD_MID
const HOUSING_LIGHT := WOOD_LIGHT
const CREAM_CARD := IVORY_ENAMEL
const CREAM_LIP := IVORY_LIP
const BALATRO_RED := OXBLOOD
const BALATRO_RED_DARK := OXBLOOD_DARK
const BALATRO_BLUE := TEAL
const BALATRO_BLUE_DARK := TEAL_DARK
const BALATRO_GOLD := BRASS
const BALATRO_GOLD_DARK := BRASS_DARK
const BALATRO_GREEN := JADE
const BALATRO_GREEN_DARK := JADE_DARK
const BALATRO_PURPLE := PLUM
const BALATRO_TEXT_MUTED := TEXT_MUTED

static var _sb_cache: Dictionary = {}
static var _btn_cache: Dictionary = {}


# Exact integer pixel font routing so nearest-neighbor glyphs NEVER drop rows!
static func resolve_pixel_font(requested_size: int) -> Array:
	if requested_size <= 14:
		return [PIXEL_FONT_12, 12]
	if requested_size <= 20:
		return [PIXEL_FONT, 16]
	if requested_size <= 27:
		return [PIXEL_FONT_12, 24]
	if requested_size <= 40:
		return [PIXEL_FONT, 32]
	if requested_size <= 56:
		return [PIXEL_FONT, 48]
	return [PIXEL_FONT, 64]


# Warm Walnut & Brass Beveled Housing Panel (Cached immutable StyleBoxFlat!)
static func _build_panel_uncached(
	bg: Color,
	border: Color,
	radius: int,
	border_width: int,
	pad_h: int,
	pad_v: int,
	lip_depth: int
) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.border_width_left = border_width
	sb.border_width_right = border_width
	sb.border_width_top = border_width
	sb.border_width_bottom = border_width + maxi(0, lip_depth)
	sb.set_corner_radius_all(mini(radius, 6))
	sb.corner_detail = 1
	sb.anti_aliasing = false
	sb.content_margin_left = pad_h
	sb.content_margin_right = pad_h
	sb.content_margin_top = pad_v
	sb.content_margin_bottom = pad_v
	if lip_depth > 0:
		sb.shadow_color = Color(0.04, 0.025, 0.02, 0.58)
		sb.shadow_size = 0
		sb.shadow_offset = Vector2(0, 4)
	return sb


static func make_panel(
	bg: Color = WOOD_DARK,
	border: Color = BRASS_DARK,
	radius: int = 4,
	border_width: int = 3,
	pad_h: int = 14,
	pad_v: int = 10,
	lip_depth: int = 4
) -> StyleBoxFlat:
	var key := "p|%x|%x|%d|%d|%d|%d|%d" % [bg.to_rgba32(), border.to_rgba32(), radius, border_width, pad_h, pad_v, lip_depth]
	if _sb_cache.has(key):
		return _sb_cache[key]
	var sb := _build_panel_uncached(bg, border, radius, border_width, pad_h, pad_v, lip_depth)
	_sb_cache[key] = sb
	return sb


# Recessed dark walnut/felt mechanical meter well (Cached!)
static func make_well(bg: Color = WELL_DARK, border: Color = WOOD_LIGHT, pad_h: int = 12, pad_v: int = 8) -> StyleBoxFlat:
	var key := "w|%x|%x|%d|%d" % [bg.to_rgba32(), border.to_rgba32(), pad_h, pad_v]
	if _sb_cache.has(key):
		return _sb_cache[key]
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.border_width_left = 2
	sb.border_width_right = 2
	sb.border_width_top = 4
	sb.border_width_bottom = 2
	sb.set_corner_radius_all(4)
	sb.corner_detail = 1
	sb.anti_aliasing = false
	sb.content_margin_left = pad_h
	sb.content_margin_right = pad_h
	sb.content_margin_top = pad_v
	sb.content_margin_bottom = pad_v
	_sb_cache[key] = sb
	return sb


# Brass-framed collector plaque or terracotta slab (Cached!)
static func make_card_stock(
	bg: Color = PLAQUE_DARK,
	border_col: Color = BRASS,
	pad_h: int = 10,
	pad_v: int = 8
) -> StyleBoxFlat:
	var key := "c|%x|%x|%d|%d" % [bg.to_rgba32(), border_col.to_rgba32(), pad_h, pad_v]
	if _sb_cache.has(key):
		return _sb_cache[key]
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border_col
	sb.border_width_left = 3
	sb.border_width_right = 3
	sb.border_width_top = 3
	sb.border_width_bottom = 6
	sb.set_corner_radius_all(4)
	sb.corner_detail = 1
	sb.anti_aliasing = false
	sb.content_margin_left = pad_h
	sb.content_margin_right = pad_h
	sb.content_margin_top = pad_v
	sb.content_margin_bottom = pad_v
	sb.shadow_color = Color(0.04, 0.025, 0.02, 0.60)
	sb.shadow_size = 0
	sb.shadow_offset = Vector2(3, 5)
	_sb_cache[key] = sb
	return sb


# Physical analog hardware push-button (Cached 4-state StyleBox tuple!)
static func style_button(
	btn: Button,
	bg: Color,
	border: Color,
	text_col: Color = Color("#FAF4E6"),
	radius: int = 4,
	font_size: int = 16,
	pad_h: int = 16,
	pad_v: int = 10
) -> void:
	var bkey := "%x|%x|%d|%d|%d" % [bg.to_rgba32(), border.to_rgba32(), radius, pad_h, pad_v]
	var boxes: Array
	if _btn_cache.has(bkey):
		boxes = _btn_cache[bkey]
	else:
		var lip := bg.darkened(0.38)
		var normal := _build_panel_uncached(bg, lip, radius, 3, pad_h, pad_v, 4)
		normal.border_width_top = 2
		normal.shadow_color = Color(0.04, 0.025, 0.02, 0.65)
		normal.shadow_size = 0
		normal.shadow_offset = Vector2(0, 4)

		var hover := _build_panel_uncached(bg.lightened(0.11), border, radius, 3, pad_h, pad_v, 5)
		hover.shadow_color = Color(0.04, 0.025, 0.02, 0.72)
		hover.shadow_size = 0
		hover.shadow_offset = Vector2(0, 5)

		var pressed := _build_panel_uncached(bg.darkened(0.14), lip, radius, 3, pad_h, pad_v + 2, 1)
		pressed.content_margin_bottom = maxi(2, pad_v - 2)
		pressed.shadow_size = 0
		pressed.shadow_offset = Vector2(0, 1)

		var disabled := _build_panel_uncached(Color("#2D2420"), Color("#1A1411"), radius, 2, pad_h, pad_v, 2)
		disabled.shadow_offset = Vector2(0, 2)

		boxes = [normal, hover, pressed, disabled]
		_btn_cache[bkey] = boxes

	btn.add_theme_stylebox_override("normal", boxes[0])
	btn.add_theme_stylebox_override("hover", boxes[1])
	btn.add_theme_stylebox_override("pressed", boxes[2])
	btn.add_theme_stylebox_override("disabled", boxes[3])
	btn.add_theme_stylebox_override("focus", boxes[1])

	var font_spec := resolve_pixel_font(font_size)
	btn.add_theme_font_override("font", font_spec[0])
	btn.add_theme_font_size_override("font_size", font_spec[1])
	btn.add_theme_color_override("font_color", text_col)
	btn.add_theme_color_override("font_hover_color", Color("#FFFFFF") if text_col.get_luminance() > 0.35 else INK)
	btn.add_theme_color_override("font_pressed_color", text_col)
	btn.add_theme_color_override("font_disabled_color", Color("#6B5A50"))
	btn.add_theme_color_override("font_outline_color", INK)
	btn.add_theme_constant_override("outline_size", 0)
	btn.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND


static func make_label(
	text: String,
	size: int = 16,
	color: Color = Color("#FAF4E6"),
	align: HorizontalAlignment = HORIZONTAL_ALIGNMENT_LEFT,
	shadow_px: int = 2
) -> Label:
	var lbl := Label.new()
	var font_spec := resolve_pixel_font(size)
	lbl.text = text
	lbl.horizontal_alignment = align
	lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	lbl.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	lbl.add_theme_font_override("font", font_spec[0])
	lbl.add_theme_font_size_override("font_size", font_spec[1])
	lbl.add_theme_color_override("font_color", color)
	if shadow_px > 0 and color.get_luminance() >= 0.30:
		lbl.add_theme_color_override("font_shadow_color", Color(0.06, 0.04, 0.03, 0.88))
		lbl.add_theme_constant_override("shadow_offset_x", 0)
		lbl.add_theme_constant_override("shadow_offset_y", mini(shadow_px, 4))
		lbl.add_theme_constant_override("shadow_outline_size", 0)
	return lbl


static func make_pill(text: String, bg: Color, border: Color, text_col: Color, font_size: int = 12, max_width: float = 0.0) -> PanelContainer:
	var pc := PanelContainer.new()
	var sb := make_panel(bg, border, 4, 2, 10, 4, 2)
	pc.add_theme_stylebox_override("panel", sb)
	pc.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var sh := 0 if text_col.get_luminance() < 0.30 else 2
	var lbl := make_label(text, font_size, text_col, HORIZONTAL_ALIGNMENT_CENTER, sh)
	pc.add_child(lbl)
	if max_width > 0.0:
		fit_pill_width(pc, max_width)
	return pc


static func fit_pill_width(pc: PanelContainer, max_width: float) -> void:
	if pc == null or pc.get_child_count() == 0:
		return
	var lbl := pc.get_child(0) as Label
	if lbl == null:
		return
	var sb := pc.get_theme_stylebox("panel")
	var chrome_w := sb.get_minimum_size().x if sb else 24.0
	lbl.clip_text = false
	lbl.text_overrun_behavior = TextServer.OVERRUN_NO_TRIMMING
	lbl.custom_minimum_size.x = 0.0
	pc.custom_minimum_size.x = 0.0
	if max_width <= 0.0:
		return
	var nat_w := lbl.get_combined_minimum_size().x + chrome_w
	if nat_w > max_width:
		lbl.clip_text = true
		lbl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		lbl.custom_minimum_size.x = maxf(24.0, floorf(max_width - chrome_w))
		pc.custom_minimum_size.x = floorf(max_width)


# Renders the 320x200 pixel-art backdrop shader into a tiny 320x200 SubViewport
# (up to 64x fewer GPU fragments on Retina / HiDPI displays!) and displays it
# full-screen with crisp nearest-neighbor scaling.
static func make_backdrop_layer(shader_mat: ShaderMaterial, fallback_color: Color = Color("#133727")) -> Dictionary:
	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE

	var sub_vp := SubViewport.new()
	sub_vp.size = Vector2i(320, 200)
	sub_vp.disable_3d = true
	sub_vp.gui_disable_input = true
	sub_vp.handle_input_locally = false
	sub_vp.transparent_bg = false
	sub_vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(sub_vp)

	var bg_rect := ColorRect.new()
	bg_rect.position = Vector2.ZERO
	bg_rect.size = Vector2(320.0, 200.0)
	bg_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bg_rect.material = shader_mat
	sub_vp.add_child(bg_rect)

	var display := TextureRect.new()
	display.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	display.mouse_filter = Control.MOUSE_FILTER_IGNORE
	display.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	display.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	display.stretch_mode = TextureRect.STRETCH_SCALE
	display.texture = sub_vp.get_texture()
	root.add_child(display)

	var fallback := ColorRect.new()
	fallback.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	fallback.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fallback.color = fallback_color
	fallback.visible = false
	root.add_child(fallback)

	return {
		"root": root,
		"viewport": sub_vp,
		"rect": bg_rect,
		"display": display,
		"fallback": fallback,
	}


static func set_backdrop_active(bg: Dictionary, active: bool, show_shader: bool = true) -> void:
	if bg.is_empty():
		return
	var sub_vp: SubViewport = bg["viewport"]
	var display: TextureRect = bg["display"]
	var fallback: ColorRect = bg["fallback"]
	var run_shader := active and show_shader
	sub_vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS if run_shader else SubViewport.UPDATE_DISABLED
	display.visible = show_shader
	fallback.visible = not show_shader
