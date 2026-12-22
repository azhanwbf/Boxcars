class_name OptionsModal
extends Control

# ==============================================================================
# BOXCARS 0.1 — Full Options Modal (Audio, Graphics, Credits & Save Reset)
# ==============================================================================

signal closed()

var _panel: PanelContainer
var _master_sl: HSlider
var _master_lbl: Label
var _sfx_sl: HSlider
var _sfx_lbl: Label
var _bgm_sl: HSlider
var _bgm_lbl: Label
var _mute_btn: Button
var _bgm_btn: Button
var _fs_btn: Button
var _shake_btn: Button
var _shader_btn: Button
var _touch_btn: Button
var _haptic_btn: Button
var _reset_btn: Button
var _reset_armed: bool = false


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	visible = false
	_build_ui()
	get_viewport().size_changed.connect(_sync_layout)
	SaveManager.settings_changed.connect(func(k: String) -> void:
		if k == "touch_mode":
			_sync_layout()
	)
	call_deferred("_sync_layout")


func _sync_layout() -> void:
	if _panel and get_viewport():
		MobileUI.fit_panel_to_viewport(_panel, get_viewport(), 780.0, 590.0, 24.0, 16.0)


func _build_ui() -> void:
	var dim := ColorRect.new()
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.color = Color(0.05, 0.04, 0.04, 0.84)
	add_child(dim)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)

	_panel = PanelContainer.new()
	_panel.custom_minimum_size = Vector2(780, 590)
	_panel.add_theme_stylebox_override("panel", UITheme.make_panel(
		UITheme.WOOD_DARK, UITheme.BRASS, 6, 4, 20, 14, 8
	))
	center.add_child(_panel)

	var root_v := VBoxContainer.new()
	root_v.add_theme_constant_override("separation", 10)
	_panel.add_child(root_v)

	# Header
	var head := HBoxContainer.new()
	root_v.add_child(head)
	var title_v := VBoxContainer.new()
	title_v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(title_v)
	title_v.add_child(UITheme.make_label("OPTIONS & SETTINGS", 24, UITheme.BRASS_HI, HORIZONTAL_ALIGNMENT_LEFT, 2))
	title_v.add_child(UITheme.make_label("BOXCARS v%s • AUDIO, GRAPHICS & CREDITS" % GameData.VERSION, 12, Color("#4FE3FF"), HORIZONTAL_ALIGNMENT_LEFT, 1))

	var close_btn := Button.new()
	close_btn.text = "CLOSE ✕"
	UITheme.style_button(close_btn, UITheme.OXBLOOD, Color("#FF8A85"), Color("#FAF4E6"), 5, 16, 16, 8)
	close_btn.pressed.connect(func() -> void:
		AudioEngine.play_ui_click()
		_reset_armed = false
		visible = false
		closed.emit()
	)
	head.add_child(close_btn)

	# Columns: Left = Sound, Right = Graphics & Credits (scrollable on compact heights)
	var body_scroll := ScrollContainer.new()
	body_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	body_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	root_v.add_child(body_scroll)

	var cols := HBoxContainer.new()
	cols.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cols.size_flags_vertical = Control.SIZE_EXPAND_FILL
	cols.add_theme_constant_override("separation", 14)
	body_scroll.add_child(cols)

	# SOUND PANEL
	var snd_well := PanelContainer.new()
	snd_well.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	snd_well.add_theme_stylebox_override("panel", UITheme.make_well(UITheme.WELL_DARK, UITheme.BRASS_DARK, 14, 12))
	cols.add_child(snd_well)

	var sv := VBoxContainer.new()
	sv.add_theme_constant_override("separation", 10)
	snd_well.add_child(sv)
	sv.add_child(UITheme.make_label("AUDIO & SOUND", 16, UITheme.BRASS_HI, HORIZONTAL_ALIGNMENT_LEFT, 2))

	var m_row := _make_slider_row("MASTER VOLUME")
	sv.add_child(m_row["box"])
	_master_sl = m_row["slider"]; _master_lbl = m_row["val_lbl"]
	_master_sl.value_changed.connect(func(v: float) -> void:
		SaveManager.update_setting("master_vol", v / 100.0)
		_master_lbl.text = "%d%%" % int(round(v))
	)

	var s_row := _make_slider_row("SFX VOLUME")
	sv.add_child(s_row["box"])
	_sfx_sl = s_row["slider"]; _sfx_lbl = s_row["val_lbl"]
	_sfx_sl.value_changed.connect(func(v: float) -> void:
		SaveManager.update_setting("sfx_vol", v / 100.0)
		_sfx_lbl.text = "%d%%" % int(round(v))
	)

	var b_row := _make_slider_row("LOUNGE MUSIC")
	sv.add_child(b_row["box"])
	_bgm_sl = b_row["slider"]; _bgm_lbl = b_row["val_lbl"]
	_bgm_sl.value_changed.connect(func(v: float) -> void:
		SaveManager.update_setting("bgm_vol", v / 100.0)
		_bgm_lbl.text = "%d%%" % int(round(v))
	)

	_bgm_btn = Button.new()
	_bgm_btn.pressed.connect(func() -> void:
		SaveManager.update_setting("bgm_enabled", not bool(SaveManager.settings.get("bgm_enabled", true)))
		AudioEngine.play_ui_click()
		_refresh()
	)
	sv.add_child(_bgm_btn)

	_mute_btn = Button.new()
	_mute_btn.pressed.connect(func() -> void:
		AudioEngine.toggle_mute()
		_refresh()
	)
	sv.add_child(_mute_btn)

	# GRAPHICS & CREDITS PANEL
	var right_v := VBoxContainer.new()
	right_v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right_v.add_theme_constant_override("separation", 12)
	cols.add_child(right_v)

	var gfx_well := PanelContainer.new()
	gfx_well.add_theme_stylebox_override("panel", UITheme.make_well(UITheme.WELL_DARK, UITheme.BRASS_DARK, 14, 12))
	right_v.add_child(gfx_well)

	var gv := VBoxContainer.new()
	gv.add_theme_constant_override("separation", 8)
	gfx_well.add_child(gv)
	gv.add_child(UITheme.make_label("GRAPHICS & DISPLAY", 16, Color("#4FE3FF"), HORIZONTAL_ALIGNMENT_LEFT, 2))

	_fs_btn = Button.new()
	_fs_btn.pressed.connect(func() -> void:
		SaveManager.update_setting("fullscreen", not bool(SaveManager.settings.get("fullscreen", false)))
		AudioEngine.play_ui_click()
		_refresh()
	)
	gv.add_child(_fs_btn)

	_shake_btn = Button.new()
	_shake_btn.pressed.connect(func() -> void:
		SaveManager.update_setting("screen_shake", not bool(SaveManager.settings.get("screen_shake", true)))
		AudioEngine.play_ui_click()
		_refresh()
	)
	gv.add_child(_shake_btn)

	_shader_btn = Button.new()
	_shader_btn.pressed.connect(func() -> void:
		SaveManager.update_setting("shader_fx", not bool(SaveManager.settings.get("shader_fx", true)))
		AudioEngine.play_ui_click()
		_refresh()
	)
	gv.add_child(_shader_btn)

	_touch_btn = Button.new()
	_touch_btn.pressed.connect(func() -> void:
		SaveManager.update_setting("touch_mode", not bool(SaveManager.settings.get("touch_mode", false)))
		AudioEngine.play_ui_click()
		_refresh()
	)
	gv.add_child(_touch_btn)

	_haptic_btn = Button.new()
	_haptic_btn.pressed.connect(func() -> void:
		SaveManager.update_setting("haptics", not bool(SaveManager.settings.get("haptics", true)))
		AudioEngine.play_ui_click()
		MobileUI.haptic(20)
		_refresh()
	)
	gv.add_child(_haptic_btn)

	# CREDITS PANEL
	var cred_well := PanelContainer.new()
	cred_well.size_flags_vertical = Control.SIZE_EXPAND_FILL
	cred_well.add_theme_stylebox_override("panel", UITheme.make_well(UITheme.WELL_DARK, UITheme.BRASS_DARK, 14, 10))
	right_v.add_child(cred_well)

	var cv := VBoxContainer.new()
	cv.add_theme_constant_override("separation", 4)
	cred_well.add_child(cv)
	cv.add_child(UITheme.make_label("CREDITS", 16, UITheme.BRASS_HI, HORIZONTAL_ALIGNMENT_LEFT, 2))
	var cr := UITheme.make_label(
		"BOXCARS v%s\nDeveloped by: Azhan Bhatt\nGame Direction & Design: Azhan Bhatt\nProgramming & Systems: Azhan Bhatt\nArt Direction & Pixel Art: Azhan Bhatt\nMusic & Sound Design: Azhan Bhatt\nUI & Visual Effects: Azhan Bhatt\nTesting: Zahraan\nPublished by: Garvock Studios" % GameData.VERSION,
		12, Color("#E3D8C5"), HORIZONTAL_ALIGNMENT_LEFT, 1
	)
	cr.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	cv.add_child(cr)

	# FOOTER: SAVE RESET
	var foot := HBoxContainer.new()
	root_v.add_child(foot)
	var sp := Control.new()
	sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	foot.add_child(sp)

	_reset_btn = Button.new()
	_reset_btn.text = "RESET ALL SAVE DATA"
	UITheme.style_button(_reset_btn, Color("#3B1B1D"), UITheme.OXBLOOD, Color("#FF9A9A"), 4, 12, 14, 7)
	_reset_btn.pressed.connect(_on_reset_clicked)
	foot.add_child(_reset_btn)


func _make_slider_row(label_txt: String) -> Dictionary:
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 4)
	var top := HBoxContainer.new()
	v.add_child(top)
	var l := UITheme.make_label(label_txt, 12, Color("#E3D8C5"), HORIZONTAL_ALIGNMENT_LEFT, 1)
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(l)
	var vl := UITheme.make_label("90%", 12, UITheme.BRASS_HI, HORIZONTAL_ALIGNMENT_RIGHT, 1)
	top.add_child(vl)
	var sl := HSlider.new()
	sl.min_value = 0.0
	sl.max_value = 100.0
	sl.step = 5.0
	sl.custom_minimum_size = Vector2(0, 22)
	v.add_child(sl)
	return {"box": v, "slider": sl, "val_lbl": vl}


func open() -> void:
	_reset_armed = false
	visible = true
	_sync_layout()
	_refresh()


func _refresh() -> void:
	var mv := int(round(float(SaveManager.settings.get("master_vol", 0.9)) * 100.0))
	var sv := int(round(float(SaveManager.settings.get("sfx_vol", 0.9)) * 100.0))
	var bv := int(round(float(SaveManager.settings.get("bgm_vol", 0.65)) * 100.0))
	_master_sl.set_value_no_signal(mv); _master_lbl.text = "%d%%" % mv
	_sfx_sl.set_value_no_signal(sv); _sfx_lbl.text = "%d%%" % sv
	_bgm_sl.set_value_no_signal(bv); _bgm_lbl.text = "%d%%" % bv

	var bgm_on := bool(SaveManager.settings.get("bgm_enabled", true))
	var muted := bool(SaveManager.settings.get("muted", false))
	var fs := bool(SaveManager.settings.get("fullscreen", false))
	var shake := bool(SaveManager.settings.get("screen_shake", true))
	var shdr := bool(SaveManager.settings.get("shader_fx", true))
	var touch := MobileUI.is_touch_mode()
	var hapt := bool(SaveManager.settings.get("haptics", true))

	_bgm_btn.text = "AMBIENT MUSIC: ON" if bgm_on else "AMBIENT MUSIC: OFF"
	UITheme.style_button(_bgm_btn, UITheme.JADE if bgm_on else UITheme.WOOD_MID, UITheme.BRASS_DARK, Color("#FAF4E6"), 4, 12, 10, 7)

	_mute_btn.text = "MUTE ALL AUDIO: ON" if muted else "MUTE ALL AUDIO: OFF"
	UITheme.style_button(_mute_btn, UITheme.OXBLOOD if muted else UITheme.WOOD_MID, UITheme.BRASS_DARK, Color("#FAF4E6"), 4, 12, 10, 7)

	_fs_btn.text = "DISPLAY MODE: FULLSCREEN" if fs else "DISPLAY MODE: WINDOWED"
	UITheme.style_button(_fs_btn, UITheme.TEAL if fs else UITheme.WOOD_MID, UITheme.BRASS_DARK, Color("#FAF4E6"), 4, 12, 10, 7)

	_shake_btn.text = "SCREEN SHAKE: ON" if shake else "SCREEN SHAKE: OFF"
	UITheme.style_button(_shake_btn, UITheme.JADE if shake else UITheme.WOOD_MID, UITheme.BRASS_DARK, Color("#FAF4E6"), 4, 12, 10, 7)

	_shader_btn.text = "TABLE BACKDROP SHADERS: ON" if shdr else "TABLE BACKDROP SHADERS: OFF"
	UITheme.style_button(_shader_btn, UITheme.JADE if shdr else UITheme.WOOD_MID, UITheme.BRASS_DARK, Color("#FAF4E6"), 4, 12, 10, 7)

	_touch_btn.text = "MOBILE TOUCH MODE: ON (AUTO)" if MobileUI.is_mobile_platform() else ("MOBILE TOUCH MODE: ON" if touch else "MOBILE TOUCH MODE: OFF")
	_touch_btn.disabled = MobileUI.is_mobile_platform()
	UITheme.style_button(_touch_btn, UITheme.PLUM if touch else UITheme.WOOD_MID, UITheme.BRASS_DARK, Color("#FAF4E6"), 4, 12, 10, 7)

	_haptic_btn.text = "HAPTIC VIBRATION: ON" if hapt else "HAPTIC VIBRATION: OFF"
	UITheme.style_button(_haptic_btn, UITheme.JADE if hapt else UITheme.WOOD_MID, UITheme.BRASS_DARK, Color("#FAF4E6"), 4, 12, 10, 7)

	_reset_btn.text = "CLICK AGAIN TO CONFIRM WIPE!" if _reset_armed else "RESET ALL SAVE DATA"


func _on_reset_clicked() -> void:
	if not _reset_armed:
		_reset_armed = true
		AudioEngine.play_debt_sting()
		_refresh()
		return
	_reset_armed = false
	SaveManager.reset_all_progress()
	AudioEngine.play_loss()
	_refresh()
