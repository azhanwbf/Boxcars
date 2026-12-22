class_name EndScreen
extends Control

# ==============================================================================
# BOXCARS 0.1 — Endgame Overlays (PASS MASTER Victory, Endless Record & BUSTED)
# ==============================================================================

signal play_again_requested(craps_id: String, custom_seed: String, starter_die_id: String, chaos_mode: bool, is_seeded: bool)
signal endless_mode_requested()
signal main_menu_requested()

var _panel: PanelContainer
var _root_v: VBoxContainer
var _badge_lbl: Label
var _title_lbl: Label
var _sub_lbl: Label
var _stats_grid: GridContainer
var _endless_btn: Button
var _last_craps: String = "ivory_craps"
var _last_seed: String = ""
var _last_die: String = "ivory"
var _last_chaos: bool = false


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
	var vp := get_viewport()
	if _panel == null or vp == null:
		return
	var compact := MobileUI.is_touch_mode() or vp.get_visible_rect().size.y < 640.0
	MobileUI.fit_panel_to_viewport(_panel, vp, 680.0, 480.0, 24.0, 14.0)
	if _root_v:
		_root_v.add_theme_constant_override("separation", 8 if compact else 12)
	if _title_lbl:
		var t_spec := UITheme.resolve_pixel_font(32 if compact else 48)
		_title_lbl.add_theme_font_override("font", t_spec[0])
		_title_lbl.add_theme_font_size_override("font_size", t_spec[1])


func _build_ui() -> void:
	var dim := ColorRect.new()
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.color = Color(0.04, 0.06, 0.06, 0.84)
	add_child(dim)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)

	_panel = PanelContainer.new()
	_panel.custom_minimum_size = Vector2(680, 480)
	center.add_child(_panel)

	var scroll := ScrollContainer.new()
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_panel.add_child(scroll)

	_root_v = VBoxContainer.new()
	_root_v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_root_v.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_root_v.alignment = BoxContainer.ALIGNMENT_CENTER
	_root_v.add_theme_constant_override("separation", 12)
	scroll.add_child(_root_v)

	_badge_lbl = UITheme.make_label("PASS 10 CONQUERED", 12, Color("#4FE3FF"), HORIZONTAL_ALIGNMENT_CENTER, 2)
	_root_v.add_child(_badge_lbl)

	_title_lbl = UITheme.make_label("PASS MASTER", 48, UITheme.BRASS_HI, HORIZONTAL_ALIGNMENT_CENTER, 4)
	_root_v.add_child(_title_lbl)

	_sub_lbl = UITheme.make_label("You cleared all 10 Major Passes!", 16, Color("#FAF4E6"), HORIZONTAL_ALIGNMENT_CENTER, 2)
	_sub_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_root_v.add_child(_sub_lbl)

	var stats_well := PanelContainer.new()
	stats_well.add_theme_stylebox_override("panel", UITheme.make_well(UITheme.WELL_DARK, UITheme.WOOD_LIGHT, 16, 10))
	_root_v.add_child(stats_well)

	_stats_grid = GridContainer.new()
	_stats_grid.columns = 2
	_stats_grid.add_theme_constant_override("h_separation", 20)
	_stats_grid.add_theme_constant_override("v_separation", 5)
	var grid_wrap := CenterContainer.new()
	grid_wrap.add_child(_stats_grid)
	stats_well.add_child(grid_wrap)

	_endless_btn = Button.new()
	_endless_btn.text = "ENTER ENDLESS PASSES ▶"
	_endless_btn.visible = false
	UITheme.style_button(_endless_btn, UITheme.PLUM, Color("#C49BFF"), Color("#FAF4E6"), 6, 16, 26, 8)
	_endless_btn.pressed.connect(func() -> void:
		AudioEngine.play_god_slayer()
		visible = false
		endless_mode_requested.emit()
	)
	var end_wrap := CenterContainer.new()
	end_wrap.add_child(_endless_btn)
	_root_v.add_child(end_wrap)

	var btn_row := HBoxContainer.new()
	btn_row.alignment = BoxContainer.ALIGNMENT_CENTER
	btn_row.add_theme_constant_override("separation", 12)
	_root_v.add_child(btn_row)

	var retry_btn := Button.new()
	retry_btn.text = "NEW RUN ▶"
	UITheme.style_button(retry_btn, UITheme.BRASS, UITheme.BRASS_HI, UITheme.INK, 5, 16, 20, 10)
	retry_btn.pressed.connect(func() -> void:
		AudioEngine.play_ui_click()
		visible = false
		play_again_requested.emit(_last_craps, "", _last_die, _last_chaos, false)
	)
	btn_row.add_child(retry_btn)

	var replay_seed_btn := Button.new()
	replay_seed_btn.text = "REPLAY SEED"
	UITheme.style_button(replay_seed_btn, UITheme.TEAL, Color("#6AD7E8"), Color("#FAF4E6"), 5, 16, 18, 10)
	replay_seed_btn.pressed.connect(func() -> void:
		AudioEngine.play_ui_click()
		visible = false
		play_again_requested.emit(_last_craps, _last_seed, _last_die, _last_chaos, true)
	)
	btn_row.add_child(replay_seed_btn)

	var menu_btn := Button.new()
	menu_btn.text = "MAIN MENU"
	UITheme.style_button(menu_btn, UITheme.WOOD_MID, UITheme.BRASS_DARK, Color("#FAF4E6"), 5, 16, 18, 10)
	menu_btn.pressed.connect(func() -> void:
		AudioEngine.play_ui_click()
		visible = false
		main_menu_requested.emit()
	)
	btn_row.add_child(menu_btn)


func show_result(outcome: String, summary: Dictionary) -> void:
	visible = true
	_sync_layout()
	_last_craps = str(summary.get("craps_id", "ivory_craps"))
	_last_seed = str(summary.get("seed", ""))
	_last_die = str(summary.get("starter_die", "ivory"))
	_last_chaos = bool(summary.get("chaos_mode", false))
	var is_nan_win := (outcome == "BEYOND INFINITY (NaN)")
	var is_win := (outcome == "PASS MASTER" or outcome == "GOD SLAYER")
	var is_endless_end := outcome.begins_with("ENDLESS")
	_endless_btn.visible = is_win

	if is_nan_win:
		AudioEngine.play_god_slayer()
		_panel.add_theme_stylebox_override("panel", UITheme.make_panel(Color("#1A1030"), Color("#FAD987"), 8, 4, 28, 20, 8))
		_badge_lbl.text = "EXPONENT CEILING SHATTERED // e999+ BROKEN!"
		_badge_lbl.add_theme_color_override("font_color", Color("#C49BFF"))
		_title_lbl.text = "BEYOND INFINITY"
		_title_lbl.add_theme_color_override("font_color", Color("#FAD987"))
		_sub_lbl.text = "You pushed your bankroll into NaN! Your legendary run has been logged in the Catalogue."
	elif is_win:
		AudioEngine.play_god_slayer()
		_panel.add_theme_stylebox_override("panel", UITheme.make_panel(UITheme.WOOD_DARK, UITheme.BRASS, 8, 4, 28, 20, 8))
		_badge_lbl.text = "ALL 10 MAJOR PASSES CONQUERED!"
		_badge_lbl.add_theme_color_override("font_color", Color("#4FE3FF"))
		_title_lbl.text = "PASS MASTER"
		_title_lbl.add_theme_color_override("font_color", UITheme.BRASS_HI)
		var cdef := GameData.get_craps(_last_craps)
		var unlocked_die := str(cdef.get("unlocks_die", ""))
		if not unlocked_die.is_empty():
			_sub_lbl.text = "Stickers stamped! Unlocked %s + next Craps Escalator tier!" % str(GameData.get_starter_die(unlocked_die)["name"])
		else:
			_sub_lbl.text = "Stickers stamped! Terracotta Craps Escalator unlocked — push into Endless Passes!"
	elif is_endless_end:
		AudioEngine.play_trophy()
		_panel.add_theme_stylebox_override("panel", UITheme.make_panel(Color("#231730"), UITheme.PLUM, 8, 4, 28, 20, 8))
		_badge_lbl.text = "ENDLESS BOXCARS RUN LOGGED"
		_badge_lbl.add_theme_color_override("font_color", Color("#4FE3FF"))
		_title_lbl.text = outcome
		_title_lbl.add_theme_color_override("font_color", UITheme.BRASS_HI)
		_sub_lbl.text = "Your peak Endless Pass run has been recorded in the Catalogue."
	else:
		AudioEngine.play_loss()
		_panel.add_theme_stylebox_override("panel", UITheme.make_panel(Color("#2B1416"), UITheme.OXBLOOD, 8, 4, 28, 20, 8))
		_badge_lbl.text = "MAJOR PASS FAILED // ELIMINATED"
		_badge_lbl.add_theme_color_override("font_color", UITheme.OXBLOOD)
		_title_lbl.text = "BUSTED"
		_title_lbl.add_theme_color_override("font_color", UITheme.OXBLOOD)
		_sub_lbl.text = "Fell short of the Boss Quota. Step back in or replay the seed."

	if bool(summary.get("seeded", false)):
		_sub_lbl.text += "\n[SEEDED RUN — Achievements, Craps unlocks & Stickers disabled]"

	for c in _stats_grid.get_children():
		c.queue_free()

	var die_label := str(GameData.get_starter_die(_last_die).get("name", "IVORY DIE"))
	var craps_label := str(summary.get("craps_name", "IVORY CRAPS")) + (" [CHAOS]" if _last_chaos else "")
	var rows := [
		["STARTER DIE", die_label],
		["CRAPS STAKE", craps_label],
		["RUN SEED", _last_seed if _last_seed != "" else "-"],
		["FINAL CASH", str(summary.get("final_balance", "$0"))],
		["PEAK CASH", str(summary.get("peak_balance", "$0"))],
		["PASS REACHED", "PASS %d • %s" % [int(summary.get("passe", 1)), str(summary.get("venue", "-"))]],
		["RECORD (W/P/L)", "%d / %d / %d" % [int(summary.get("hands_won", 0)), int(summary.get("hands_pushed", 0)), int(summary.get("hands_lost", 0))]],
		["BEST STREAK", "%d WINS" % int(summary.get("max_win_streak", 0))],
	]
	for r in rows:
		var k := UITheme.make_label(r[0], 12, UITheme.TEXT_MUTED, HORIZONTAL_ALIGNMENT_RIGHT, 1)
		k.custom_minimum_size = Vector2(160, 20)
		var val := UITheme.make_label(r[1], 16, Color("#FAF4E6"), HORIZONTAL_ALIGNMENT_LEFT, 2)
		val.custom_minimum_size = Vector2(250, 20)
		_stats_grid.add_child(k)
		_stats_grid.add_child(val)

	modulate = Color(1, 1, 1, 0)
	scale = Vector2(0.92, 0.92)
	pivot_offset = get_viewport_rect().size * 0.5
	var tw := create_tween().set_parallel(true)
	tw.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(self, "modulate:a", 1.0, 0.25)
	tw.tween_property(self, "scale", Vector2.ONE, 0.30)
