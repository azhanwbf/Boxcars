class_name MobileUI
extends RefCounted

# ==============================================================================
# BOXCARS 0.1 — Mobile Touch, Safe-Area Cutout & Haptic Feedback Core
# - Auto-activates on Android / iOS / touchscreens (or manual Touch Mode in Options)
# - Computes exact logical viewport safe-area insets for notches & Dynamic Island
# - Provides crisp handheld haptic pulses on dice throws, chips, & crits
# ==============================================================================


const MOBILE_UI_SCALE := 1.5


static func is_mobile_platform() -> bool:
	return OS.has_feature("android") or OS.has_feature("ios") or OS.has_feature("web_android") or OS.has_feature("web_ios") or DisplayServer.is_touchscreen_available()


static func is_touch_mode() -> bool:
	if is_mobile_platform():
		return true
	if SaveManager and typeof(SaveManager.settings) == TYPE_DICTIONARY:
		return bool(SaveManager.settings.get("touch_mode", false))
	return false


static func get_ui_scale() -> float:
	return MOBILE_UI_SCALE if is_touch_mode() else 1.0


static func apply_viewport_scale(win: Window) -> void:
	if win == null:
		return
	var target := get_ui_scale()
	if absf(win.content_scale_factor - target) > 0.001:
		win.content_scale_factor = target


static func fit_panel_to_viewport(panel: Control, vp: Viewport, max_w: float, max_h: float, margin_x: float = 20.0, margin_y: float = 16.0) -> void:
	if panel == null or vp == null:
		return
	var vp_size := vp.get_visible_rect().size
	var ins := get_safe_insets(vp)
	var avail_w := maxf(320.0, vp_size.x - float(ins["left"]) - float(ins["right"]) - margin_x)
	var avail_h := maxf(260.0, vp_size.y - float(ins["top"]) - float(ins["bottom"]) - margin_y)
	panel.custom_minimum_size = Vector2(roundf(minf(max_w, avail_w)), roundf(minf(max_h, avail_h)))


static func is_primary_press(ev: InputEvent) -> bool:
	if ev is InputEventScreenTouch:
		return (ev as InputEventScreenTouch).pressed
	if ev is InputEventMouseButton:
		var mb := ev as InputEventMouseButton
		return mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT and mb.device != InputEvent.DEVICE_ID_EMULATION
	return false


static func is_touch_inspect_tap(ev: InputEvent) -> bool:
	if ev is InputEventScreenTouch:
		return (ev as InputEventScreenTouch).pressed
	if ev is InputEventMouseButton:
		var mb := ev as InputEventMouseButton
		return mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT and mb.device != InputEvent.DEVICE_ID_EMULATION and is_touch_mode()
	return false


static func haptic(duration_ms: int = 16) -> void:
	if not is_mobile_platform():
		return
	if SaveManager and not bool(SaveManager.settings.get("haptics", true)):
		return
	Input.vibrate_handheld(duration_ms)


static func get_safe_insets(viewport: Viewport) -> Dictionary:
	# Converts physical DisplayServer.get_display_safe_area() into logical canvas_items margins!
	# Only active on Android / iOS so desktop OS menu bars never add unwanted window margins.
	var zero := {"left": 0.0, "top": 0.0, "right": 0.0, "bottom": 0.0}
	if viewport == null or DisplayServer.get_name() == "headless":
		return zero
	if not (OS.has_feature("android") or OS.has_feature("ios")):
		return zero
	var win_size := Vector2(DisplayServer.window_get_size())
	if win_size.x <= 1.0 or win_size.y <= 1.0:
		return zero
	var safe := DisplayServer.get_display_safe_area()
	if safe.size.x <= 0 or safe.size.y <= 0:
		return zero
	var vp_size := viewport.get_visible_rect().size
	if vp_size.x <= 1.0 or vp_size.y <= 1.0:
		return zero

	# Subtract window position because safe_area is in screen coordinates while window may already be offset!
	var win_pos := Vector2(DisplayServer.window_get_position())
	var sx := vp_size.x / win_size.x
	var sy := vp_size.y / win_size.y
	var left_px := clampf(float(safe.position.x) - win_pos.x, 0.0, win_size.x * 0.12)
	var top_px := clampf(float(safe.position.y) - win_pos.y, 0.0, win_size.y * 0.12)
	var right_px := clampf((win_pos.x + win_size.x) - float(safe.position.x + safe.size.x), 0.0, win_size.x * 0.12)
	var bottom_px := clampf((win_pos.y + win_size.y) - float(safe.position.y + safe.size.y), 0.0, win_size.y * 0.12)

	return {
		"left": roundf(left_px * sx),
		"top": roundf(top_px * sy),
		"right": roundf(right_px * sx),
		"bottom": roundf(bottom_px * sy),
	}


static func apply_safe_margins(margin_ctrl: MarginContainer, viewport: Viewport, base_l: int = 0, base_t: int = 0, base_r: int = 0, base_b: int = 0) -> void:
	var ins := get_safe_insets(viewport)
	margin_ctrl.add_theme_constant_override("margin_left", base_l + int(ins["left"]))
	margin_ctrl.add_theme_constant_override("margin_top", base_t + int(ins["top"]))
	margin_ctrl.add_theme_constant_override("margin_right", base_r + int(ins["right"]))
	margin_ctrl.add_theme_constant_override("margin_bottom", base_b + int(ins["bottom"]))
