class_name ChipButton
extends Control

# ==============================================================================
# BOXCARS 0.1 — Handcrafted 3x Pixel-Art Clay Casino Chip Button (BigNum!)
# Optimized: caches font metrics & sleeps _process() completely when settled!
# ==============================================================================

signal chip_clicked(amount_bn: BigNum, global_origin: Vector2, chip_color: Color)

var amount_bn: BigNum = BigNum.from_int(100)
var chip_label: String = "100"
var chip_color: Color = Color("#2FA364")
var stripe_color: Color = Color("#FAF4E6")
var disabled: bool = false

var _chip_tex: Texture2D
var _hovered: bool = false
var _pressed: bool = false
var _lift: float = 0.0
var _scale_val: float = 1.0
var _scale_vel: float = 0.0
var _cached_font: Font = UITheme.PIXEL_FONT
var _cached_fsize: int = 16
var _cached_txt_size: Vector2 = Vector2.ZERO
var _chip_px: float = 72.0


func _ready() -> void:
	custom_minimum_size = Vector2(_chip_px, _chip_px)
	size = Vector2(_chip_px, _chip_px)
	pivot_offset = Vector2(_chip_px * 0.5, _chip_px * 0.5)
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	mouse_entered.connect(_on_enter)
	mouse_exited.connect(_on_exit)
	set_process(false)


func set_chip_pixel_size(px: float) -> void:
	if absf(_chip_px - px) < 0.5:
		return
	_chip_px = px
	custom_minimum_size = Vector2(px, px)
	size = Vector2(px, px)
	pivot_offset = Vector2(px * 0.5, px * 0.5)
	_refresh_font_cache()
	queue_redraw()


func _refresh_font_cache() -> void:
	var use_sm := chip_label.length() > 3 or _chip_px < 60.0
	_cached_font = UITheme.PIXEL_FONT_12 if use_sm else UITheme.PIXEL_FONT
	_cached_fsize = 12 if use_sm else 16
	_cached_txt_size = _cached_font.get_string_size(chip_label, HORIZONTAL_ALIGNMENT_CENTER, -1, _cached_fsize)


func configure(amt: Variant, color_idx: int = 0) -> void:
	amount_bn = amt if (amt is BigNum) else BigNum.from_float(float(amt))
	chip_label = amount_bn.format_chip()
	if amount_bn.is_negative():
		chip_color = UITheme.OXBLOOD
		stripe_color = UITheme.BRASS_HI
	else:
		var palette := [UITheme.JADE, UITheme.TEAL, UITheme.OXBLOOD, UITheme.BRASS]
		chip_color = palette[color_idx % palette.size()]
		stripe_color = UITheme.IVORY_ENAMEL
	_chip_tex = PixelSprites.get_chip_texture(chip_color, stripe_color, true)
	_refresh_font_cache()
	queue_redraw()


func set_disabled(d: bool) -> void:
	if disabled == d:
		return
	disabled = d
	if disabled:
		_hovered = false
		_pressed = false
	mouse_default_cursor_shape = Control.CURSOR_ARROW if d else Control.CURSOR_POINTING_HAND
	queue_redraw()


func _on_enter() -> void:
	if not disabled:
		_hovered = true
		AudioEngine.play_ui_hover()
		set_process(true)


func _on_exit() -> void:
	if _hovered or _pressed:
		_hovered = false
		_pressed = false
		set_process(true)


func _gui_input(event: InputEvent) -> void:
	if disabled: return
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			_pressed = true
			_scale_val = 0.88
			scale = Vector2(_scale_val, _scale_val)
			set_process(true)
		elif _pressed:
			_pressed = false
			_scale_val = 1.14
			scale = Vector2(_scale_val, _scale_val)
			set_process(true)
			MobileUI.haptic(14)
			chip_clicked.emit(amount_bn, global_position + size * 0.5, chip_color)


func _process(delta: float) -> void:
	var dt := minf(delta, 0.05)
	var prev_lift := _lift
	var target_lift := -6.0 if (_hovered and not disabled) else (2.0 if _pressed else 0.0)
	_lift = lerpf(_lift, target_lift, dt * 18.0)

	var target_scale := 1.07 if (_hovered and not disabled and not _pressed) else 1.0
	_scale_vel += (target_scale - _scale_val) * 280.0 * dt
	_scale_vel *= exp(-16.0 * dt)
	_scale_val += _scale_vel * dt
	scale = Vector2(_scale_val, _scale_val)

	if absf(_lift - prev_lift) > 0.02:
		queue_redraw()

	if not _hovered and not _pressed and absf(_lift) < 0.05 and absf(_scale_val - 1.0) < 0.002 and absf(_scale_vel) < 0.01:
		_lift = 0.0
		_scale_val = 1.0
		_scale_vel = 0.0
		scale = Vector2.ONE
		queue_redraw()
		set_process(false)


func _draw() -> void:
	var alpha := 0.35 if disabled else 1.0
	var chip_rect := Rect2(Vector2(0.0, _lift), size)
	draw_circle(size * 0.5 + Vector2(2.0, 5.0), size.x * 0.44, Color(0.04, 0.05, 0.07, 0.52 * alpha))
	if _chip_tex:
		draw_texture_rect(_chip_tex, chip_rect, false, Color(1, 1, 1, alpha))

	var center := size * 0.5 + Vector2(0.0, _lift)
	var txt_pos := Vector2(roundf(center.x - _cached_txt_size.x * 0.5), roundf(center.y + _cached_txt_size.y * 0.28))
	draw_string(_cached_font, txt_pos + Vector2(0, 2), chip_label, HORIZONTAL_ALIGNMENT_LEFT, -1, _cached_fsize, Color(0.05, 0.06, 0.09, 0.85 * alpha))
	var txt_col := UITheme.BRASS_HI if amount_bn.is_negative() else Color("#FAF4E6")
	txt_col.a = alpha
	draw_string(_cached_font, txt_pos, chip_label, HORIZONTAL_ALIGNMENT_LEFT, -1, _cached_fsize, txt_col)
