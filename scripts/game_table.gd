class_name GameTable
extends Control

# ==============================================================================
# BOXCARS 0.1 — Espresso Walnut, Brass & Celestial Stamp Dice Arena
# - BigNum Bankroll, Pot & Quotas (up to 9.99e999 -> NaN)
# - 21 Non-Human Humanoid Boss Portraits & Crystal-Clear Boss Ability Text
# - Rarity Glows + Live Libra/Dragon Mirror Badges + Fluid Reordering
# - Full Resume Saved Run support + Options/Catalogue access
# ==============================================================================

signal return_to_menu_requested()
signal open_catalogue_requested()
signal open_options_requested()

const BACKDROP_SHADER: Shader = preload("res://shaders/casino_backdrop.gdshader")

var _bg_layer: Dictionary = {}
var _bg_mat: ShaderMaterial
var _arena_root: Control
var _safe_margin: MarginContainer
var _dealer_plate: PanelContainer
var _shake_mag: float = 0.0
var _impact_pulse: float = 0.0
var _current_shader_mode: int = 0
var _shader_tween: Tween
var _venue_tween: Tween
var _run_session_id: int = 0

# Responsive container refs (adapts cleanly for 150% mobile scale!)
var _top_panel: PanelContainer
var _venue_well: PanelContainer
var _left_dock: PanelContainer
var _right_dock: PanelContainer
var _center_margin: MarginContainer
var _arena_v: VBoxContainer
var _d_port_well: PanelContainer
var _d_sum_box: PanelContainer
var _p_sum_box: PanelContainer
var _tip_panel: PanelContainer
var _console_panel: PanelContainer
var _d_dice_row: HBoxContainer
var _p_dice_row: HBoxContainer
var _is_compact_layout: bool = false
var _is_tight_compact: bool = false
var _chip_pixel_size: float = 72.0

# Top Rail HUD
var _tier_pill_lbl: Label
var _venue_lbl: Label
var _balance_lbl: Label
var _tier_bar_bg: ColorRect
var _tier_bar_fill: ColorRect
var _tier_bar_lbl: Label
var _seed_btn: Button
var _last_seed_btn_seeded: int = -1
var _streak_lbl: Label
var _phase_box: PanelContainer
var _phase_cd_lbl: Label
var _last_phase_border_hex: String = ""
var _log_nan_btn: Button
var _pause_btn: Button

# Left & Right Docks
var _tablet_header_lbl: Label
var _terracotta_badge: PanelContainer
var _terracotta_badge_lbl: Label
var _tablet_slots_grid: GridContainer
var _rune_header_lbl: Label
var _active_dice_runes_lbl: Label
var _rune_slots_grid: GridContainer
var _zodiac_header_lbl: Label
var _zodiac_slots_v: VBoxContainer
var _tablet_cards: Dictionary = {}
var _zodiac_cards: Dictionary = {}

# Center Dice Pit
var _dealer_art: GlyphArt
var _dealer_name_lbl: Label
var _dealer_quote_lbl: Label
var _dealer_sum_lbl: Label
var _boss_pill: PanelContainer
var _boss_pill_lbl: Label
var _dealer_die_1: DiceNode
var _dealer_die_2: DiceNode

var _mid_panel: PanelContainer
var _eq_row: HBoxContainer
var _pot_box: PanelContainer
var _mult_box: PanelContainer
var _pot_stack_canvas: Control
var _pot_stack_colors: Array[Color] = []
var _pot_lbl: Label
var _mult_lbl: Label
var _callout_lbl: Label
var _trigger_clip: Control
var _trigger_strip: VBoxContainer
var _trigger_row_1: HBoxContainer
var _trigger_row_2: HBoxContainer
const TRIGGER_ROW_SEP := 6.0
const TRIGGER_MAX_PER_ROW := 5

var _player_die_1: DiceNode
var _player_die_2: DiceNode
var _orion_die_3: DiceNode
var _huanglong_die_4: DiceNode
var _player_sum_lbl: Label
var _hover_title_lbl: Label
var _hover_desc_lbl: Label
var _hover_extra_lbl: Label

# Bottom Console
var _con_h: HBoxContainer
var _chip_rack: HBoxContainer
var _clear_btn: Button
var _half_btn: Button
var _repeat_btn: Button
var _repeat_roll_btn: Button
var _roll_btn: Button
var _roll_btn_style_state: String = ""
var _last_chip_signature: String = ""
var _last_dealer_art_key: String = ""
var _last_balance_str: String = ""
var _last_pot_str: String = ""

var _fx_layer: Control
var _venue_banner: PanelContainer
var _venue_banner_sub: Label
var _venue_banner_title: Label
var _pending_venue_banner: Dictionary = {}

var _shop_overlay: ShopOverlay
var _end_screen: EndScreen
var _nan_prompt_layer: Control
var _pause_layer: Control
var _pause_panel: PanelContainer
var _pause_meta_lbl: Label
var _pause_boss_lbl: Label

var _is_animating: bool = false
var _hit_stop_timer: float = 0.0

# Pitter-patter score roll-up state (tap-tap-tap count-up into new balance & quota!)
var _hold_score_display: bool = false
var _disp_balance: BigNum = BigNum.from_int(10000)
var _disp_quota: BigNum = BigNum.zero()
var _pre_roll_was_major: bool = false
var _pre_roll_quota_goal: BigNum = BigNum.from_int(7500)
var _score_roll_active: bool = false
var _score_bal_from: BigNum = BigNum.zero()
var _score_bal_to: BigNum = BigNum.zero()
var _score_quota_active: bool = false
var _score_quota_from: BigNum = BigNum.zero()
var _score_quota_to: BigNum = BigNum.zero()
var _score_quota_goal: BigNum = BigNum.from_int(7500)
var _score_step: int = 0
var _score_total_steps: int = 14
var _score_tick_accum: float = 0.0
var _score_tick_interval: float = 0.036
var _bal_pop_scale: float = 1.0


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_build_ui()

	GameState.state_changed.connect(_refresh_hud)
	GameState.inventory_changed.connect(_refresh_docks)
	GameState.venue_changed.connect(_on_venue_changed)
	GameState.run_ended.connect(_on_run_ended)
	SaveManager.settings_changed.connect(_on_setting_changed)
	get_viewport().size_changed.connect(_apply_safe_area)
	set_process(false)
	call_deferred("_apply_safe_area")


func _on_setting_changed(key: String) -> void:
	if key == "touch_mode":
		_apply_safe_area()
		_refresh_docks()
		_rebuild_chip_rack()
	elif key == "shader_fx":
		sync_backdrop_state()


func sync_backdrop_state() -> void:
	var fx_on := bool(SaveManager.settings.get("shader_fx", true))
	UITheme.set_backdrop_active(_bg_layer, visible, fx_on)


func _wake_fx_process() -> void:
	set_process(true)


func _apply_safe_area() -> void:
	if _safe_margin and get_viewport():
		var compact := MobileUI.is_touch_mode() or get_viewport().get_visible_rect().size.y < 640.0
		if compact:
			MobileUI.apply_safe_margins(_safe_margin, get_viewport(), 6, 4, 6, 8)
		else:
			MobileUI.apply_safe_margins(_safe_margin, get_viewport(), 0, 0, 0, 0)
	_apply_responsive_layout()


func _apply_responsive_layout() -> void:
	if _top_panel == null:
		return
	var vp := get_viewport()
	var vp_size := vp.get_visible_rect().size if vp else Vector2(1280.0, 800.0)
	var vp_w := vp_size.x
	var vp_h := vp_size.y
	var compact := MobileUI.is_touch_mode() or vp_h < 640.0
	var tight_compact := compact and vp_w < 1040.0
	var tight_changed := (tight_compact != _is_tight_compact)
	_is_compact_layout = compact
	_is_tight_compact = tight_compact

	_top_panel.custom_minimum_size = Vector2(0, 52 if compact else 76)
	_top_panel.add_theme_stylebox_override("panel", UITheme.make_panel(UITheme.WOOD_DARK, UITheme.BRASS_DARK, 0, 0, 6 if tight_compact else (8 if compact else 12), 3 if compact else 7, 3 if compact else 4))
	_venue_well.custom_minimum_size = Vector2(162 if tight_compact else (212 if compact else 270), 0)
	if _tier_bar_bg:
		_tier_bar_bg.custom_minimum_size = Vector2(96 if tight_compact else 160, 7)

	var bal_spec := UITheme.resolve_pixel_font(24 if compact else 32)
	_balance_lbl.add_theme_font_override("font", bal_spec[0])
	_balance_lbl.add_theme_font_size_override("font_size", bal_spec[1])

	var dock_w := 196 if compact else 228
	_left_dock.custom_minimum_size = Vector2(dock_w, 0)
	_right_dock.custom_minimum_size = Vector2(dock_w, 0)
	var dock_pad := 6 if compact else 10
	_left_dock.add_theme_stylebox_override("panel", UITheme.make_panel(UITheme.WOOD_DARK, UITheme.BRASS_DARK, 0, 3, dock_pad, dock_pad, 0))
	_right_dock.add_theme_stylebox_override("panel", UITheme.make_panel(UITheme.WOOD_DARK, UITheme.BRASS_DARK, 0, 3, dock_pad, dock_pad, 0))
	var sq_sep := 4 if compact else 6
	if _tablet_slots_grid:
		_tablet_slots_grid.add_theme_constant_override("h_separation", sq_sep)
		_tablet_slots_grid.add_theme_constant_override("v_separation", sq_sep)
	if _rune_slots_grid:
		_rune_slots_grid.add_theme_constant_override("h_separation", sq_sep)
		_rune_slots_grid.add_theme_constant_override("v_separation", sq_sep)

	_center_margin.add_theme_constant_override("margin_left", 8 if compact else 14)
	_center_margin.add_theme_constant_override("margin_right", 8 if compact else 14)
	_center_margin.add_theme_constant_override("margin_top", 4 if compact else 8)
	_center_margin.add_theme_constant_override("margin_bottom", 4 if compact else 8)
	_arena_v.add_theme_constant_override("separation", 4 if compact else 7)

	_d_port_well.custom_minimum_size = Vector2(40, 40) if compact else Vector2(60, 60)
	_dealer_art.custom_minimum_size = Vector2(36, 36) if compact else Vector2(54, 54)
	_dealer_quote_lbl.custom_minimum_size = Vector2(240, 0) if compact else Vector2(460, 0)
	_dealer_plate.add_theme_stylebox_override("panel", UITheme.make_panel(UITheme.WOOD_DARK, UITheme.BRASS, 5, 3, 10 if compact else 14, 4 if compact else 7, 3 if compact else 4))

	var die_px := 76.0 if compact else 112.0
	_dealer_die_1.set_die_pixel_size(die_px)
	_dealer_die_2.set_die_pixel_size(die_px)
	_player_die_1.set_die_pixel_size(die_px)
	_player_die_2.set_die_pixel_size(die_px)
	_orion_die_3.set_die_pixel_size(die_px)
	_huanglong_die_4.set_die_pixel_size(die_px)
	_d_dice_row.add_theme_constant_override("separation", 14 if compact else 20)
	_p_dice_row.add_theme_constant_override("separation", 14 if compact else 18)
	_d_sum_box.custom_minimum_size = Vector2(114, 38) if compact else Vector2(132, 48)
	_p_sum_box.custom_minimum_size = Vector2(114, 38) if compact else Vector2(132, 48)

	if _eq_row:
		_eq_row.add_theme_constant_override("separation", 8 if compact else 14)
	_pot_box.custom_minimum_size = Vector2(158, 48) if compact else Vector2(218, 64)
	_mult_box.custom_minimum_size = Vector2(138, 48) if compact else Vector2(182, 64)
	_pot_stack_canvas.custom_minimum_size = Vector2(44, 48) if compact else Vector2(68, 64)
	var pm_spec := UITheme.resolve_pixel_font(24 if compact else 32)
	_pot_lbl.add_theme_font_override("font", pm_spec[0]); _pot_lbl.add_theme_font_size_override("font_size", pm_spec[1])
	_mult_lbl.add_theme_font_override("font", pm_spec[0]); _mult_lbl.add_theme_font_size_override("font_size", pm_spec[1])
	var co_spec := UITheme.resolve_pixel_font(16 if compact else 24)
	_callout_lbl.add_theme_font_override("font", co_spec[0]); _callout_lbl.add_theme_font_size_override("font_size", co_spec[1])
	if _trigger_clip:
		_trigger_clip.custom_minimum_size = Vector2(0, 42 if compact else 52)
	_trigger_row_1.custom_minimum_size = Vector2(0, 19 if compact else 24)
	_trigger_row_2.custom_minimum_size = Vector2(0, 19 if compact else 24)
	_reflow_trigger_strip()

	_tip_panel.visible = not compact
	_console_panel.custom_minimum_size = Vector2(0, 66 if compact else 94)
	_console_panel.add_theme_stylebox_override("panel", UITheme.make_panel(UITheme.WOOD_DARK, UITheme.BRASS_DARK, 6, 3, 6 if tight_compact else (10 if compact else 14), 5 if compact else 8, 4 if compact else 6))
	if _con_h:
		_con_h.add_theme_constant_override("separation", 5 if tight_compact else (8 if compact else 10))
	_roll_btn.custom_minimum_size = Vector2(108, 50) if tight_compact else (Vector2(136, 52) if compact else Vector2(180, 70))
	_chip_rack.add_theme_constant_override("separation", 4 if tight_compact else (7 if compact else 10))
	_chip_pixel_size = 46.0 if tight_compact else (54.0 if compact else 72.0)
	for c in _chip_rack.get_children():
		if c is ChipButton:
			(c as ChipButton).set_chip_pixel_size(_chip_pixel_size)
	if _seed_btn and _seed_btn.text != "COPIED!" and not GameState.run_seed.is_empty():
		_seed_btn.text = _format_seed_btn_text()
	if tight_changed and _roll_btn:
		_roll_btn_style_state = ""
		_refresh_hud()
	if _pause_panel and vp:
		MobileUI.fit_panel_to_viewport(_pause_panel, vp, 460.0, 360.0, 20.0, 14.0)


func start_run(craps_id: String, custom_seed: String = "", starter_die_id: String = "ivory", chaos_mode: bool = false, is_seeded: bool = false) -> void:
	_prepare_arena_reset()
	GameState.start_new_run(craps_id, custom_seed, starter_die_id, chaos_mode, is_seeded)
	_sync_after_run_init()


func resume_saved_run() -> void:
	_prepare_arena_reset()
	if not GameState.resume_saved_run():
		return
	_sync_after_run_init()
	if GameState.shop_pending:
		var shop_info := GameState.open_shop()
		_shop_overlay.open_for_current_shop(shop_info)


func _prepare_arena_reset() -> void:
	HoverTooltip.hide_tip()
	AudioEngine.clear_music_overlays()
	_run_session_id += 1
	_is_animating = false
	_hit_stop_timer = 0.0
	_hold_score_display = false
	_score_roll_active = false
	_bal_pop_scale = 1.0
	if _balance_lbl:
		_balance_lbl.scale = Vector2.ONE
		_balance_lbl.add_theme_color_override("font_color", UITheme.BRASS_HI)
	_pot_stack_colors.clear()
	_pot_stack_canvas.queue_redraw()
	_end_screen.visible = false
	_shop_overlay.visible = false
	_clear_trigger_strip()
	_dealer_die_1.set_crit(false); _dealer_die_2.set_crit(false)
	_player_die_1.set_crit(false); _player_die_2.set_crit(false)
	_player_die_1.set_frozen(false); _player_die_2.set_frozen(false)
	_player_die_1.set_clickable_hint(false); _player_die_2.set_clickable_hint(false)
	_dealer_die_1.set_blind(false); _dealer_die_2.set_blind(false)
	_orion_die_3.visible = false
	_huanglong_die_4.visible = false
	if _nan_prompt_layer: _nan_prompt_layer.visible = false
	if _pause_layer: _pause_layer.visible = false


func _sync_after_run_init() -> void:
	_player_die_1.configure(false, false, GameState.starter_die_id)
	_player_die_2.configure(false, false, GameState.starter_die_id)
	_dealer_die_1.set_face(6); _dealer_die_2.set_face(6)
	_player_die_1.set_face(6); _player_die_2.set_face(6)
	_dealer_sum_lbl.text = "DEALER —"; _player_sum_lbl.text = "PLAYER —"
	_callout_lbl.text = "MAJOR PASS — FILL THE QUOTA!" if GameState.is_major_passe() else "STANDARD PASS — PLACE YOUR BET"
	_callout_lbl.add_theme_color_override("font_color", UITheme.BRASS_HI)
	_mult_lbl.text = "2.0x"
	_roll_btn_style_state = ""
	_snap_score_display()
	_refresh_hud()
	_refresh_docks()
	_rebuild_chip_rack()
	sync_table_music()


func sync_table_music() -> void:
	if not visible or not GameState.active_run:
		return
	if _end_screen and _end_screen.visible:
		return
	if _shop_overlay and _shop_overlay.visible:
		_shop_overlay.sync_music_state()
		return
	if (_nan_prompt_layer and _nan_prompt_layer.visible) or GameState.balance.is_nan_flag:
		AudioEngine.set_music_state("NAN")
		return
	if GameState.is_major_passe():
		var b := GameState.get_active_boss()
		var q_ratio := clampf(GameState.major_earned.ratio_to(GameState.major_quota), 0.0, 1.0)
		AudioEngine.set_music_state("BOSS", {
			"passe": GameState.current_passe,
			"boss_group": str(b.get("group", "")),
			"quota_ratio": q_ratio,
			"chaos": GameState.chaos_mode,
		})
	else:
		AudioEngine.set_music_state("TABLE", {
			"passe": GameState.current_passe,
			"streak": GameState.win_streak,
			"chaos": GameState.chaos_mode,
		})


func _build_ui() -> void:
	_bg_mat = ShaderMaterial.new()
	_bg_mat.shader = BACKDROP_SHADER
	_bg_layer = UITheme.make_backdrop_layer(_bg_mat, Color("#123626"))
	add_child(_bg_layer["root"])
	sync_backdrop_state()

	_arena_root = Control.new()
	_arena_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(_arena_root)

	_safe_margin = MarginContainer.new()
	_safe_margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_arena_root.add_child(_safe_margin)

	var main_v := VBoxContainer.new()
	main_v.add_theme_constant_override("separation", 0)
	_safe_margin.add_child(main_v)

	# TOP RAIL
	_top_panel = PanelContainer.new()
	_top_panel.custom_minimum_size = Vector2(0, 76)
	_top_panel.add_theme_stylebox_override("panel", UITheme.make_panel(UITheme.WOOD_DARK, UITheme.BRASS_DARK, 0, 0, 12, 7, 4))
	main_v.add_child(_top_panel)
	var top_h := HBoxContainer.new(); top_h.add_theme_constant_override("separation", 8); _top_panel.add_child(top_h)

	_venue_well = PanelContainer.new(); _venue_well.custom_minimum_size = Vector2(270, 0); _venue_well.clip_contents = true
	_venue_well.add_theme_stylebox_override("panel", UITheme.make_well(UITheme.WELL_DARK, UITheme.BRASS_DARK, 10, 5)); top_h.add_child(_venue_well)
	var venue_v := VBoxContainer.new(); venue_v.alignment = BoxContainer.ALIGNMENT_CENTER; venue_v.add_theme_constant_override("separation", 2); _venue_well.add_child(venue_v)
	_tier_pill_lbl = UITheme.make_label("PASS 1 // STANDARD", 12, UITheme.BRASS, HORIZONTAL_ALIGNMENT_LEFT, 1)
	_tier_pill_lbl.clip_text = true; _tier_pill_lbl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS; venue_v.add_child(_tier_pill_lbl)
	_venue_lbl = UITheme.make_label("HAVANA • THE SMUGGLER", 16, Color("#FAF4E6"), HORIZONTAL_ALIGNMENT_LEFT, 2)
	_venue_lbl.clip_text = true; _venue_lbl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS; venue_v.add_child(_venue_lbl)

	var bank_well := PanelContainer.new(); bank_well.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bank_well.add_theme_stylebox_override("panel", UITheme.make_well(UITheme.WELL_DARK, UITheme.BRASS_DARK, 12, 4)); top_h.add_child(bank_well)
	var bank_v := VBoxContainer.new(); bank_v.alignment = BoxContainer.ALIGNMENT_CENTER; bank_v.add_theme_constant_override("separation", 3); bank_well.add_child(bank_v)
	_balance_lbl = UITheme.make_label("$10,000", 32, UITheme.BRASS_HI, HORIZONTAL_ALIGNMENT_CENTER, 3)
	_balance_lbl.resized.connect(func() -> void: _balance_lbl.pivot_offset = _balance_lbl.size * 0.5)
	bank_v.add_child(_balance_lbl)

	var bar_wrap := HBoxContainer.new(); bar_wrap.alignment = BoxContainer.ALIGNMENT_CENTER; bar_wrap.add_theme_constant_override("separation", 8); bank_v.add_child(bar_wrap)
	_tier_bar_bg = ColorRect.new(); _tier_bar_bg.custom_minimum_size = Vector2(160, 7); _tier_bar_bg.color = Color("#0D0A09"); bar_wrap.add_child(_tier_bar_bg)
	_tier_bar_fill = ColorRect.new(); _tier_bar_fill.size = Vector2(20, 7); _tier_bar_fill.color = UITheme.BRASS; _tier_bar_bg.add_child(_tier_bar_fill)
	_tier_bar_lbl = UITheme.make_label("BETS 0/4", 12, UITheme.TEXT_MUTED, HORIZONTAL_ALIGNMENT_LEFT, 1); bar_wrap.add_child(_tier_bar_lbl)

	var right_h := HBoxContainer.new(); right_h.alignment = BoxContainer.ALIGNMENT_END; right_h.add_theme_constant_override("separation", 5); top_h.add_child(right_h)
	_seed_btn = Button.new(); _seed_btn.text = "SEED"
	UITheme.style_button(_seed_btn, UITheme.WOOD_MID, UITheme.BRASS_DARK, Color("#E3D8C5"), 4, 12, 7, 6); _seed_btn.pressed.connect(_on_copy_seed); right_h.add_child(_seed_btn)

	var streak_box := PanelContainer.new(); streak_box.add_theme_stylebox_override("panel", UITheme.make_panel(Color("#382714"), UITheme.BRASS_DARK, 4, 2, 7, 5, 3))
	_streak_lbl = UITheme.make_label("STK 0", 12, UITheme.BRASS_HI, HORIZONTAL_ALIGNMENT_CENTER, 1); streak_box.add_child(_streak_lbl); right_h.add_child(streak_box)

	_phase_box = PanelContainer.new()
	_phase_box.mouse_filter = Control.MOUSE_FILTER_STOP
	_phase_box.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_phase_box.add_theme_stylebox_override("panel", UITheme.make_panel(Color("#153238"), UITheme.TEAL_DARK, 4, 2, 7, 5, 3))
	_phase_box.mouse_entered.connect(func() -> void:
		if not MobileUI.is_touch_mode(): _on_phase_box_inspect(false)
	)
	_phase_box.mouse_exited.connect(func() -> void:
		if not MobileUI.is_touch_mode(): HoverTooltip.hide_tip()
	)
	_phase_box.gui_input.connect(func(ev: InputEvent) -> void:
		if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT:
			AudioEngine.play_ui_click()
			_on_phase_box_inspect(true)
	)
	_phase_cd_lbl = UITheme.make_label("SHOP: 4", 12, Color("#7EE8FA"), HORIZONTAL_ALIGNMENT_CENTER, 1)
	_phase_cd_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_phase_box.add_child(_phase_cd_lbl)
	right_h.add_child(_phase_box)

	_log_nan_btn = Button.new(); _log_nan_btn.text = "LOG NaN"
	_log_nan_btn.visible = false
	UITheme.style_button(_log_nan_btn, UITheme.PLUM, Color("#FAD987"), Color("#FAD987"), 4, 12, 8, 6)
	_log_nan_btn.pressed.connect(_on_log_nan_pressed); right_h.add_child(_log_nan_btn)

	var cat_btn := Button.new(); cat_btn.text = "CAT"
	UITheme.style_button(cat_btn, UITheme.BRASS, UITheme.BRASS_HI, UITheme.INK, 4, 12, 8, 6)
	cat_btn.pressed.connect(func() -> void: AudioEngine.play_ui_click(); open_catalogue_requested.emit()); right_h.add_child(cat_btn)

	_pause_btn = Button.new(); _pause_btn.text = "PAUSE"
	UITheme.style_button(_pause_btn, UITheme.OXBLOOD, Color("#FF8A85"), Color("#FAF4E6"), 4, 12, 8, 6)
	_pause_btn.pressed.connect(_on_pause_pressed); right_h.add_child(_pause_btn)

	# 3-COLUMN BODY
	var body_h := HBoxContainer.new(); body_h.size_flags_vertical = Control.SIZE_EXPAND_FILL; body_h.add_theme_constant_override("separation", 0); main_v.add_child(body_h)

	# LEFT DOCK (Scrollable so 150% Mobile Scale never clips slots!)
	_left_dock = PanelContainer.new(); _left_dock.custom_minimum_size = Vector2(228, 0)
	_left_dock.add_theme_stylebox_override("panel", UITheme.make_panel(UITheme.WOOD_DARK, UITheme.BRASS_DARK, 0, 3, 10, 10, 0)); body_h.add_child(_left_dock)
	var lv := VBoxContainer.new(); lv.add_theme_constant_override("separation", 6); _left_dock.add_child(lv)
	var l_hdr := PanelContainer.new(); l_hdr.add_theme_stylebox_override("panel", UITheme.make_well(UITheme.WELL_DARK, UITheme.BRASS_DARK, 8, 4)); lv.add_child(l_hdr)
	var lhv := VBoxContainer.new(); lhv.add_theme_constant_override("separation", 1); l_hdr.add_child(lhv)
	_tablet_header_lbl = UITheme.make_label("TABLETS 0/4", 16, UITheme.BRASS_HI, HORIZONTAL_ALIGNMENT_CENTER, 2); lhv.add_child(_tablet_header_lbl)
	lhv.add_child(UITheme.make_label("+0.5x & +4% Weight / Lv", 12, UITheme.TEXT_MUTED, HORIZONTAL_ALIGNMENT_CENTER, 1))
	_terracotta_badge = PanelContainer.new()
	_terracotta_badge.visible = false
	_terracotta_badge.mouse_filter = Control.MOUSE_FILTER_STOP
	_terracotta_badge.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_terracotta_badge.add_theme_stylebox_override("panel", UITheme.make_panel(Color("#462319"), Color("#D97A54"), 4, 2, 6, 3, 2))
	_terracotta_badge.mouse_entered.connect(func() -> void:
		if not MobileUI.is_touch_mode(): _on_terracotta_inspect(false)
	)
	_terracotta_badge.mouse_exited.connect(func() -> void:
		if not MobileUI.is_touch_mode(): HoverTooltip.hide_tip()
	)
	_terracotta_badge.gui_input.connect(func(ev: InputEvent) -> void:
		if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT:
			AudioEngine.play_ui_click()
			_on_terracotta_inspect(true)
	)
	_terracotta_badge_lbl = UITheme.make_label("GLOBAL TABLETS (0)", 12, Color("#F4B89B"), HORIZONTAL_ALIGNMENT_CENTER, 1)
	_terracotta_badge_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_terracotta_badge.add_child(_terracotta_badge_lbl)
	lhv.add_child(_terracotta_badge)
	var t_pouch := PanelContainer.new(); t_pouch.size_flags_vertical = Control.SIZE_EXPAND_FILL; t_pouch.size_flags_stretch_ratio = 1.05
	t_pouch.add_theme_stylebox_override("panel", UITheme.make_well(Color("#150F0D"), Color("#5C4132"), 4, 6)); lv.add_child(t_pouch)
	var l_scroll := ScrollContainer.new(); l_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL; l_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED; t_pouch.add_child(l_scroll)
	var t_center := CenterContainer.new(); t_center.size_flags_horizontal = Control.SIZE_EXPAND_FILL; l_scroll.add_child(t_center)
	_tablet_slots_grid = GridContainer.new(); _tablet_slots_grid.columns = 2
	_tablet_slots_grid.add_theme_constant_override("h_separation", 6); _tablet_slots_grid.add_theme_constant_override("v_separation", 6)
	t_center.add_child(_tablet_slots_grid)

	# NORDIC RUNE POUCH (Square-Accommodating 2-Column Pouch directly below Tablets!)
	var r_pouch_hdr := PanelContainer.new(); r_pouch_hdr.add_theme_stylebox_override("panel", UITheme.make_well(Color("#141923"), Color("#7EE8FA"), 8, 4)); lv.add_child(r_pouch_hdr)
	var rpv := VBoxContainer.new(); rpv.add_theme_constant_override("separation", 1); r_pouch_hdr.add_child(rpv)
	_rune_header_lbl = UITheme.make_label("RUNE POUCH 0/3", 14, Color("#7EE8FA"), HORIZONTAL_ALIGNMENT_CENTER, 2); rpv.add_child(_rune_header_lbl)
	_active_dice_runes_lbl = UITheme.make_label("32×32 Square Rune Stones", 11, UITheme.TEXT_MUTED, HORIZONTAL_ALIGNMENT_CENTER, 1)
	_active_dice_runes_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	rpv.add_child(_active_dice_runes_lbl)
	var r_pouch := PanelContainer.new(); r_pouch.size_flags_vertical = Control.SIZE_EXPAND_FILL; r_pouch.size_flags_stretch_ratio = 1.0
	r_pouch.add_theme_stylebox_override("panel", UITheme.make_well(Color("#11151E"), Color("#3E546E"), 4, 6)); lv.add_child(r_pouch)
	var rune_scroll := ScrollContainer.new(); rune_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL; rune_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED; r_pouch.add_child(rune_scroll)
	var r_center := CenterContainer.new(); r_center.size_flags_horizontal = Control.SIZE_EXPAND_FILL; rune_scroll.add_child(r_center)
	_rune_slots_grid = GridContainer.new(); _rune_slots_grid.columns = 2
	_rune_slots_grid.add_theme_constant_override("h_separation", 6); _rune_slots_grid.add_theme_constant_override("v_separation", 6)
	r_center.add_child(_rune_slots_grid)

	# CENTER BAIZE PIT
	_center_margin = MarginContainer.new(); _center_margin.size_flags_horizontal = Control.SIZE_EXPAND_FILL; _center_margin.clip_contents = true
	_center_margin.add_theme_constant_override("margin_left", 14); _center_margin.add_theme_constant_override("margin_right", 14)
	_center_margin.add_theme_constant_override("margin_top", 8); _center_margin.add_theme_constant_override("margin_bottom", 8)
	body_h.add_child(_center_margin)
	_arena_v = VBoxContainer.new(); _arena_v.add_theme_constant_override("separation", 7); _center_margin.add_child(_arena_v)

	# DEALER / BOSS NAMEPLATE (Wider, Crystal-Clear Ability Text + Tap-to-Inspect!)
	var dealer_wrap := CenterContainer.new(); _arena_v.add_child(dealer_wrap)
	_dealer_plate = PanelContainer.new()
	_dealer_plate.add_theme_stylebox_override("panel", UITheme.make_panel(UITheme.WOOD_DARK, UITheme.BRASS, 5, 3, 14, 7, 4))
	_dealer_plate.mouse_entered.connect(func() -> void:
		if not MobileUI.is_touch_mode(): _on_dealer_hover(false)
	)
	_dealer_plate.mouse_exited.connect(func() -> void:
		if not MobileUI.is_touch_mode(): HoverTooltip.hide_tip()
	)
	_dealer_plate.gui_input.connect(func(ev: InputEvent) -> void:
		if MobileUI.is_touch_inspect_tap(ev):
			MobileUI.haptic(10)
			_on_dealer_hover(true)
	)
	dealer_wrap.add_child(_dealer_plate)
	var dealer_bar := HBoxContainer.new(); dealer_bar.alignment = BoxContainer.ALIGNMENT_CENTER; dealer_bar.add_theme_constant_override("separation", 12); _dealer_plate.add_child(dealer_bar)

	_d_port_well = PanelContainer.new(); _d_port_well.custom_minimum_size = Vector2(60, 60)
	_d_port_well.add_theme_stylebox_override("panel", UITheme.make_well(UITheme.WELL_DARK, UITheme.BRASS_DARK, 2, 2)); dealer_bar.add_child(_d_port_well)
	_dealer_art = GlyphArt.new(); _dealer_art.custom_minimum_size = Vector2(54, 54); _d_port_well.add_child(_dealer_art)

	var d_info := VBoxContainer.new(); d_info.alignment = BoxContainer.ALIGNMENT_CENTER; d_info.add_theme_constant_override("separation", 2); dealer_bar.add_child(d_info)
	_dealer_name_lbl = UITheme.make_label("THE SMUGGLER", 16, UITheme.BRASS_HI, HORIZONTAL_ALIGNMENT_LEFT, 2); d_info.add_child(_dealer_name_lbl)
	_dealer_quote_lbl = UITheme.make_label("", 12, Color("#FAF4E6"), HORIZONTAL_ALIGNMENT_LEFT, 1)
	_dealer_quote_lbl.custom_minimum_size = Vector2(460, 0); _dealer_quote_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; d_info.add_child(_dealer_quote_lbl)

	_boss_pill = PanelContainer.new(); _boss_pill.add_theme_stylebox_override("panel", UITheme.make_panel(UITheme.OXBLOOD, Color("#FF8A85"), 4, 2, 8, 4, 2))
	_boss_pill_lbl = UITheme.make_label("BOSS", 12, Color("#FAF4E6"), HORIZONTAL_ALIGNMENT_CENTER, 1); _boss_pill.add_child(_boss_pill_lbl); _boss_pill.visible = false; dealer_bar.add_child(_boss_pill)

	# DEALER DICE ROW
	_d_dice_row = HBoxContainer.new(); _d_dice_row.alignment = BoxContainer.ALIGNMENT_CENTER; _d_dice_row.add_theme_constant_override("separation", 20); _arena_v.add_child(_d_dice_row)
	_dealer_die_1 = DiceNode.new(); _dealer_die_1.configure(true, false); _d_dice_row.add_child(_dealer_die_1)
	_dealer_die_2 = DiceNode.new(); _dealer_die_2.configure(true, false); _d_dice_row.add_child(_dealer_die_2)
	_d_sum_box = PanelContainer.new(); _d_sum_box.custom_minimum_size = Vector2(132, 48); _d_sum_box.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_d_sum_box.add_theme_stylebox_override("panel", UITheme.make_panel(UITheme.WOOD_DARK, UITheme.OXBLOOD, 5, 3, 8, 4, 4))
	_dealer_sum_lbl = UITheme.make_label("DEALER —", 16, Color("#FAF4E6"), HORIZONTAL_ALIGNMENT_CENTER, 2); _d_sum_box.add_child(_dealer_sum_lbl); _d_dice_row.add_child(_d_sum_box)

	# PAYOUT BOARD (Strictly width-bounded so multi-copy trigger chains NEVER push docks out of margin!)
	_mid_panel = PanelContainer.new(); _mid_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL; _mid_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL; _mid_panel.clip_contents = true
	_mid_panel.add_theme_stylebox_override("panel", UITheme.make_panel(Color(0.11, 0.085, 0.07, 0.92), UITheme.BRASS_DARK, 6, 3, 12, 6, 5)); _arena_v.add_child(_mid_panel)
	var mid_v := VBoxContainer.new(); mid_v.alignment = BoxContainer.ALIGNMENT_CENTER; mid_v.size_flags_horizontal = Control.SIZE_EXPAND_FILL; mid_v.add_theme_constant_override("separation", 6); _mid_panel.add_child(mid_v)
	_eq_row = HBoxContainer.new(); _eq_row.alignment = BoxContainer.ALIGNMENT_CENTER; _eq_row.add_theme_constant_override("separation", 14); mid_v.add_child(_eq_row)

	_pot_stack_canvas = Control.new(); _pot_stack_canvas.custom_minimum_size = Vector2(68, 64); _pot_stack_canvas.draw.connect(_on_draw_pot_stack); _eq_row.add_child(_pot_stack_canvas)

	_pot_box = PanelContainer.new(); _pot_box.custom_minimum_size = Vector2(218, 64)
	_pot_box.add_theme_stylebox_override("panel", UITheme.make_well(Color("#122B21"), UITheme.BRASS, 14, 5)); _eq_row.add_child(_pot_box)
	var pot_v := VBoxContainer.new(); pot_v.alignment = BoxContainer.ALIGNMENT_CENTER; pot_v.add_theme_constant_override("separation", 1); _pot_box.add_child(pot_v)
	pot_v.add_child(UITheme.make_label("POT WAGER", 12, Color("#8CE6B8"), HORIZONTAL_ALIGNMENT_CENTER, 1))
	_pot_lbl = UITheme.make_label("$0", 32, Color("#FAF4E6"), HORIZONTAL_ALIGNMENT_CENTER, 3)
	_pot_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL; _pot_lbl.clip_text = true; _pot_lbl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	pot_v.add_child(_pot_lbl)

	_eq_row.add_child(UITheme.make_label("×", 32, UITheme.BRASS_HI, HORIZONTAL_ALIGNMENT_CENTER, 3))

	_mult_box = PanelContainer.new(); _mult_box.custom_minimum_size = Vector2(182, 64); _mult_box.pivot_offset = Vector2(91, 32)
	_mult_box.add_theme_stylebox_override("panel", UITheme.make_well(Color("#361517"), UITheme.BRASS, 14, 5)); _eq_row.add_child(_mult_box)
	var mult_v := VBoxContainer.new(); mult_v.alignment = BoxContainer.ALIGNMENT_CENTER; mult_v.add_theme_constant_override("separation", 1); _mult_box.add_child(mult_v)
	mult_v.add_child(UITheme.make_label("MULTIPLIER", 12, Color("#FFB3AE"), HORIZONTAL_ALIGNMENT_CENTER, 1))
	_mult_lbl = UITheme.make_label("2.0x", 32, UITheme.BRASS_HI, HORIZONTAL_ALIGNMENT_CENTER, 3); _mult_lbl.pivot_offset = Vector2(68, 18)
	_mult_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL; _mult_lbl.clip_text = true; _mult_lbl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	mult_v.add_child(_mult_lbl)

	_callout_lbl = UITheme.make_label("PLACE YOUR BET", 24, UITheme.BRASS_HI, HORIZONTAL_ALIGNMENT_CENTER, 2)
	_callout_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL; _callout_lbl.clip_text = true; _callout_lbl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	_callout_lbl.pivot_offset = Vector2(360, 14); mid_v.add_child(_callout_lbl)

	# Plain Control clip-firewall: prevents trigger pills from EVER propagating minimum width up to body_h!
	_trigger_clip = Control.new()
	_trigger_clip.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_trigger_clip.custom_minimum_size = Vector2(0, 52)
	_trigger_clip.clip_contents = true
	_trigger_clip.resized.connect(_reflow_trigger_strip)
	mid_v.add_child(_trigger_clip)

	_trigger_strip = VBoxContainer.new()
	_trigger_strip.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_trigger_strip.alignment = BoxContainer.ALIGNMENT_CENTER
	_trigger_strip.add_theme_constant_override("separation", 3)
	_trigger_clip.add_child(_trigger_strip)

	_trigger_row_1 = HBoxContainer.new()
	_trigger_row_1.alignment = BoxContainer.ALIGNMENT_CENTER
	_trigger_row_1.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_trigger_row_1.custom_minimum_size = Vector2(0, 24)
	_trigger_row_1.add_theme_constant_override("separation", int(TRIGGER_ROW_SEP))
	_trigger_strip.add_child(_trigger_row_1)

	_trigger_row_2 = HBoxContainer.new()
	_trigger_row_2.alignment = BoxContainer.ALIGNMENT_CENTER
	_trigger_row_2.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_trigger_row_2.custom_minimum_size = Vector2(0, 24)
	_trigger_row_2.add_theme_constant_override("separation", int(TRIGGER_ROW_SEP))
	_trigger_strip.add_child(_trigger_row_2)

	# PLAYER DICE ROW
	_p_dice_row = HBoxContainer.new(); _p_dice_row.alignment = BoxContainer.ALIGNMENT_CENTER; _p_dice_row.add_theme_constant_override("separation", 18); _arena_v.add_child(_p_dice_row)
	_player_die_1 = DiceNode.new(); _player_die_1.slot_index = 0; _player_die_1.configure(false, false, "ivory"); _player_die_1.die_clicked.connect(_on_player_die_clicked); _p_dice_row.add_child(_player_die_1)
	_player_die_2 = DiceNode.new(); _player_die_2.slot_index = 1; _player_die_2.configure(false, false, "ivory"); _player_die_2.die_clicked.connect(_on_player_die_clicked); _p_dice_row.add_child(_player_die_2)
	_orion_die_3 = DiceNode.new(); _orion_die_3.slot_index = 2; _orion_die_3.configure(false, true, "orion"); _orion_die_3.visible = false; _p_dice_row.add_child(_orion_die_3)
	_huanglong_die_4 = DiceNode.new(); _huanglong_die_4.slot_index = 3; _huanglong_die_4.configure(false, true, "orion"); _huanglong_die_4.visible = false; _p_dice_row.add_child(_huanglong_die_4)
	_p_sum_box = PanelContainer.new(); _p_sum_box.custom_minimum_size = Vector2(132, 48); _p_sum_box.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_p_sum_box.add_theme_stylebox_override("panel", UITheme.make_panel(UITheme.WOOD_DARK, UITheme.BRASS, 5, 3, 8, 4, 4))
	_player_sum_lbl = UITheme.make_label("PLAYER —", 16, UITheme.BRASS_HI, HORIZONTAL_ALIGNMENT_CENTER, 2); _p_sum_box.add_child(_player_sum_lbl); _p_dice_row.add_child(_p_sum_box)

	# INSPECTOR STRIP (Strictly clipped so long Zodiac descriptions NEVER widen the center column or shift docks!)
	_tip_panel = PanelContainer.new(); _tip_panel.custom_minimum_size = Vector2(0, 32); _tip_panel.clip_contents = true
	_tip_panel.add_theme_stylebox_override("panel", UITheme.make_well(UITheme.WELL_DARK, UITheme.BRASS_DARK, 12, 4))
	var hv := HBoxContainer.new(); hv.add_theme_constant_override("separation", 10); _tip_panel.add_child(hv)
	_hover_title_lbl = UITheme.make_label("BOXCARS %s" % GameData.VERSION, 12, UITheme.BRASS_HI, HORIZONTAL_ALIGNMENT_LEFT, 1)
	_hover_title_lbl.custom_minimum_size = Vector2(148, 0); _hover_title_lbl.clip_text = true; _hover_title_lbl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	hv.add_child(_hover_title_lbl)
	_hover_desc_lbl = UITheme.make_label(_default_hint_text(), 12, Color("#E3D8C5"), HORIZONTAL_ALIGNMENT_LEFT, 1)
	_hover_desc_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL; _hover_desc_lbl.custom_minimum_size = Vector2(80, 0)
	_hover_desc_lbl.clip_text = true; _hover_desc_lbl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	hv.add_child(_hover_desc_lbl)
	_hover_extra_lbl = UITheme.make_label("", 12, Color("#4FE3FF"), HORIZONTAL_ALIGNMENT_RIGHT, 1)
	_hover_extra_lbl.custom_minimum_size = Vector2.ZERO; _hover_extra_lbl.visible = false
	_hover_extra_lbl.clip_text = true; _hover_extra_lbl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	hv.add_child(_hover_extra_lbl)
	_arena_v.add_child(_tip_panel)

	# BOTTOM CONSOLE
	_console_panel = PanelContainer.new(); _console_panel.custom_minimum_size = Vector2(0, 94)
	_console_panel.add_theme_stylebox_override("panel", UITheme.make_panel(UITheme.WOOD_DARK, UITheme.BRASS_DARK, 6, 3, 14, 8, 6)); _arena_v.add_child(_console_panel)
	_con_h = HBoxContainer.new(); _con_h.alignment = BoxContainer.ALIGNMENT_CENTER; _con_h.add_theme_constant_override("separation", 10); _console_panel.add_child(_con_h)
	_chip_rack = HBoxContainer.new(); _chip_rack.alignment = BoxContainer.ALIGNMENT_CENTER; _chip_rack.add_theme_constant_override("separation", 10); _con_h.add_child(_chip_rack)
	var util_v := VBoxContainer.new(); util_v.alignment = BoxContainer.ALIGNMENT_CENTER; util_v.add_theme_constant_override("separation", 4); _con_h.add_child(util_v)
	var util_top := HBoxContainer.new(); util_top.add_theme_constant_override("separation", 4); util_v.add_child(util_top)
	_clear_btn = Button.new(); _clear_btn.text = "CLR"; UITheme.style_button(_clear_btn, UITheme.OXBLOOD, Color("#FF8A85"), Color("#FAF4E6"), 4, 12, 8, 4); _clear_btn.pressed.connect(_on_clear_bet); util_top.add_child(_clear_btn)
	_half_btn = Button.new(); _half_btn.text = "50%"; UITheme.style_button(_half_btn, UITheme.WOOD_MID, UITheme.BRASS, UITheme.BRASS_HI, 4, 12, 8, 4); _half_btn.pressed.connect(_on_half_bet); util_top.add_child(_half_btn)
	var util_bot := HBoxContainer.new(); util_bot.add_theme_constant_override("separation", 4); util_v.add_child(util_bot)
	_repeat_btn = Button.new(); _repeat_btn.text = "REPEAT"; UITheme.style_button(_repeat_btn, UITheme.TEAL, Color("#6AD7E8"), Color("#FAF4E6"), 4, 12, 7, 4); _repeat_btn.pressed.connect(_on_repeat_bet); util_bot.add_child(_repeat_btn)
	_repeat_roll_btn = Button.new(); _repeat_roll_btn.text = "REP+ROLL"; UITheme.style_button(_repeat_roll_btn, UITheme.JADE, Color("#6CE6AC"), Color("#FAF4E6"), 4, 12, 7, 4); _repeat_roll_btn.pressed.connect(_on_repeat_and_roll); util_bot.add_child(_repeat_roll_btn)
	_roll_btn = Button.new(); _roll_btn.text = "ROLL DICE"; _roll_btn.custom_minimum_size = Vector2(180, 70)
	UITheme.style_button(_roll_btn, UITheme.BRASS, UITheme.BRASS_HI, UITheme.INK, 6, 24, 14, 8); _roll_btn.pressed.connect(_on_roll_pressed); _con_h.add_child(_roll_btn)

	# RIGHT DOCK (Scrollable so 150% Mobile Scale never clips slots!)
	_right_dock = PanelContainer.new(); _right_dock.custom_minimum_size = Vector2(228, 0)
	_right_dock.add_theme_stylebox_override("panel", UITheme.make_panel(UITheme.WOOD_DARK, UITheme.BRASS_DARK, 0, 3, 10, 10, 0)); body_h.add_child(_right_dock)
	var rv := VBoxContainer.new(); rv.add_theme_constant_override("separation", 6); _right_dock.add_child(rv)
	var r_hdr := PanelContainer.new(); r_hdr.add_theme_stylebox_override("panel", UITheme.make_well(UITheme.WELL_DARK, UITheme.BRASS_DARK, 8, 4)); rv.add_child(r_hdr)
	var rhv := VBoxContainer.new(); rhv.add_theme_constant_override("separation", 1); r_hdr.add_child(rhv)
	_zodiac_header_lbl = UITheme.make_label("ZODIACS 0/5", 16, Color("#4FE3FF"), HORIZONTAL_ALIGNMENT_CENTER, 2); rhv.add_child(_zodiac_header_lbl)
	rhv.add_child(UITheme.make_label("Drag or UP/DN • Top -> Bottom", 12, UITheme.TEXT_MUTED, HORIZONTAL_ALIGNMENT_CENTER, 1))
	var r_scroll := ScrollContainer.new(); r_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL; r_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED; rv.add_child(r_scroll)
	_zodiac_slots_v = VBoxContainer.new(); _zodiac_slots_v.size_flags_horizontal = Control.SIZE_EXPAND_FILL; _zodiac_slots_v.add_theme_constant_override("separation", 5); r_scroll.add_child(_zodiac_slots_v)

	# FX & OVERLAYS
	_fx_layer = Control.new(); _fx_layer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); _fx_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE; add_child(_fx_layer)
	_venue_banner = PanelContainer.new(); _venue_banner.custom_minimum_size = Vector2(560, 80); _venue_banner.position = Vector2(360, -110); _venue_banner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_venue_banner.add_theme_stylebox_override("panel", UITheme.make_card_stock(UITheme.WOOD_DARK, UITheme.BRASS, 22, 10)); _venue_banner.visible = false; _fx_layer.add_child(_venue_banner)
	var bv := VBoxContainer.new(); bv.alignment = BoxContainer.ALIGNMENT_CENTER; bv.mouse_filter = Control.MOUSE_FILTER_IGNORE; _venue_banner.add_child(bv)
	_venue_banner_sub = UITheme.make_label("PASS 1 // STANDARD", 12, Color("#4FE3FF"), HORIZONTAL_ALIGNMENT_CENTER, 1); _venue_banner_sub.mouse_filter = Control.MOUSE_FILTER_IGNORE; bv.add_child(_venue_banner_sub)
	_venue_banner_title = UITheme.make_label("HAVANA — THE SMUGGLER", 24, UITheme.BRASS_HI, HORIZONTAL_ALIGNMENT_CENTER, 2); _venue_banner_title.mouse_filter = Control.MOUSE_FILTER_IGNORE; bv.add_child(_venue_banner_title)

	_shop_overlay = ShopOverlay.new(); _shop_overlay.shop_closed.connect(_on_shop_closed); add_child(_shop_overlay)
	_build_nan_prompt()
	_build_pause_menu()
	_end_screen = EndScreen.new()
	_end_screen.play_again_requested.connect(func(c: String, s: String, d: String, ch: bool, sd: bool) -> void: start_run(c, s, d, ch, sd))
	_end_screen.endless_mode_requested.connect(_on_enter_endless_mode)
	_end_screen.main_menu_requested.connect(func() -> void: return_to_menu_requested.emit())
	add_child(_end_screen)


func _build_nan_prompt() -> void:
	_nan_prompt_layer = Control.new()
	_nan_prompt_layer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_nan_prompt_layer.visible = false
	add_child(_nan_prompt_layer)
	var dim := ColorRect.new()
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.color = Color(0.05, 0.03, 0.08, 0.78)
	_nan_prompt_layer.add_child(dim)
	var cc := CenterContainer.new()
	cc.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_nan_prompt_layer.add_child(cc)
	var p := PanelContainer.new()
	p.custom_minimum_size = Vector2(540, 236)
	p.add_theme_stylebox_override("panel", UITheme.make_panel(Color("#1A1030"), Color("#FAD987"), 8, 4, 24, 18, 8))
	cc.add_child(p)
	var v := VBoxContainer.new()
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_theme_constant_override("separation", 10)
	p.add_child(v)
	v.add_child(UITheme.make_label("EXPONENT CEILING SHATTERED // e999+ BROKEN", 12, Color("#C49BFF"), HORIZONTAL_ALIGNMENT_CENTER, 2))
	v.add_child(UITheme.make_label("NaN REACHED!", 32, Color("#FAD987"), HORIZONTAL_ALIGNMENT_CENTER, 3))
	var d := UITheme.make_label("Log your Beyond Infinity victory into the Catalogue now, or keep rolling Endless (tap LOG NaN in the top bar anytime).", 12, Color("#EFE7D4"), HORIZONTAL_ALIGNMENT_CENTER, 1)
	d.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v.add_child(d)
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 14)
	v.add_child(row)
	var log_b := Button.new()
	log_b.text = "LOG NaN VICTORY ▶"
	UITheme.style_button(log_b, UITheme.BRASS, Color("#FAD987"), UITheme.INK, 5, 16, 20, 10)
	log_b.pressed.connect(func() -> void:
		_nan_prompt_layer.visible = false
		_on_log_nan_pressed()
	)
	row.add_child(log_b)
	var keep_b := Button.new()
	keep_b.text = "KEEP PLAYING"
	UITheme.style_button(keep_b, UITheme.PLUM, Color("#C49BFF"), Color("#FAF4E6"), 5, 16, 18, 10)
	keep_b.pressed.connect(func() -> void:
		AudioEngine.play_ui_click()
		_nan_prompt_layer.visible = false
		sync_table_music()
	)
	row.add_child(keep_b)


func _on_log_nan_pressed() -> void:
	if _is_animating or not GameState.balance.is_nan_flag:
		return
	AudioEngine.play_god_slayer()
	if _shop_overlay.visible:
		_shop_overlay.visible = false
		GameState.shop_open = false
	if _nan_prompt_layer:
		_nan_prompt_layer.visible = false
	if _pause_layer:
		_pause_layer.visible = false
	GameState.log_nan_victory()


func _build_pause_menu() -> void:
	_pause_layer = Control.new()
	_pause_layer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_pause_layer.visible = false
	add_child(_pause_layer)

	var dim := ColorRect.new()
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.color = Color(0.04, 0.03, 0.03, 0.80)
	dim.gui_input.connect(func(ev: InputEvent) -> void:
		if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT:
			close_pause_menu()
	)
	_pause_layer.add_child(dim)

	var cc := CenterContainer.new()
	cc.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	cc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_pause_layer.add_child(cc)

	_pause_panel = PanelContainer.new()
	_pause_panel.custom_minimum_size = Vector2(460, 356)
	_pause_panel.add_theme_stylebox_override("panel", UITheme.make_panel(UITheme.WOOD_DARK, UITheme.BRASS, 8, 4, 24, 18, 8))
	cc.add_child(_pause_panel)

	var v := VBoxContainer.new()
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_theme_constant_override("separation", 10)
	_pause_panel.add_child(v)

	v.add_child(UITheme.make_label("RUN PAUSED", 24, UITheme.BRASS_HI, HORIZONTAL_ALIGNMENT_CENTER, 2))
	_pause_meta_lbl = UITheme.make_label("PASS 1 • IVORY DIE • IVORY CRAPS", 12, Color("#E3D8C5"), HORIZONTAL_ALIGNMENT_CENTER, 1)
	_pause_meta_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v.add_child(_pause_meta_lbl)

	var boss_well := PanelContainer.new()
	boss_well.add_theme_stylebox_override("panel", UITheme.make_well(UITheme.WELL_DARK, UITheme.BRASS_DARK, 10, 6))
	v.add_child(boss_well)
	_pause_boss_lbl = UITheme.make_label("", 12, Color("#7EE8FA"), HORIZONTAL_ALIGNMENT_CENTER, 1)
	_pause_boss_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	boss_well.add_child(_pause_boss_lbl)

	var resume_btn := Button.new()
	resume_btn.text = "RESUME RUN ▶"
	UITheme.style_button(resume_btn, UITheme.JADE, Color("#6CE6AC"), Color("#FAF4E6"), 5, 16, 18, 10)
	resume_btn.pressed.connect(func() -> void: AudioEngine.play_ui_click(); close_pause_menu())
	v.add_child(resume_btn)

	var restart_btn := Button.new()
	restart_btn.text = "QUICK RESTART (FRESH SEED)"
	UITheme.style_button(restart_btn, UITheme.BRASS, UITheme.BRASS_HI, UITheme.INK, 5, 16, 18, 10)
	restart_btn.pressed.connect(func() -> void: AudioEngine.play_ui_click(); quick_restart_run())
	v.add_child(restart_btn)

	var opt_btn := Button.new()
	opt_btn.text = "OPTIONS"
	UITheme.style_button(opt_btn, UITheme.WOOD_MID, UITheme.WOOD_LIGHT, Color("#FAF4E6"), 5, 16, 18, 10)
	opt_btn.pressed.connect(func() -> void: AudioEngine.play_ui_click(); open_options_requested.emit())
	v.add_child(opt_btn)

	var save_menu_btn := Button.new()
	save_menu_btn.text = "SAVE & MAIN MENU"
	UITheme.style_button(save_menu_btn, UITheme.OXBLOOD, Color("#FF8A85"), Color("#FAF4E6"), 5, 16, 18, 10)
	save_menu_btn.pressed.connect(_on_save_and_menu)
	v.add_child(save_menu_btn)


func _on_pause_pressed() -> void:
	if is_pause_open():
		AudioEngine.play_ui_click()
		close_pause_menu()
	else:
		open_pause_menu()


func is_pause_open() -> bool:
	return _pause_layer != null and _pause_layer.visible


func open_pause_menu() -> void:
	if _is_animating or _end_screen.visible or (_nan_prompt_layer and _nan_prompt_layer.visible):
		return
	if _shop_overlay.visible and GameState.active_loan != null and _shop_overlay._debt_layer.visible:
		return
	HoverTooltip.hide_tip()
	AudioEngine.play_ui_click()
	var d_name := str(GameData.get_starter_die(GameState.starter_die_id).get("name", "IVORY DIE"))
	var c_name := str(GameState.get_craps_data().get("short", "IVORY"))
	var tags := ""
	if GameState.chaos_mode: tags += " • CHAOS"
	if GameState.is_seeded_run: tags += " • [SEEDED — UNLOCKS OFF]"
	_pause_meta_lbl.text = "PASS %d • %s • %s CRAPS • SEED %s%s" % [GameState.current_passe, d_name, c_name, GameState.run_seed, tags]
	if GameState.is_major_passe():
		var ab := GameState.get_active_boss()
		_pause_boss_lbl.text = "ACTIVE BOSS: %s (%s) — %s" % [str(ab.get("name", "?")), str(ab.get("group", "BOSS")), str(ab.get("rule", ""))]
		_pause_boss_lbl.add_theme_color_override("font_color", ab.get("accent", Color("#FF8A85")))
	else:
		var ub := GameState.get_upcoming_boss()
		if not ub.is_empty():
			_pause_boss_lbl.text = "UPCOMING BOSS: %s (%s) — %s" % [str(ub.get("name", "?")), str(ub.get("group", "BOSS")), str(ub.get("rule", ""))]
			_pause_boss_lbl.add_theme_color_override("font_color", ub.get("accent", Color("#7EE8FA")))
		else:
			_pause_boss_lbl.text = "STANDARD PASS — PREPARE YOUR DOCKS"
			_pause_boss_lbl.add_theme_color_override("font_color", Color("#7EE8FA"))
	if _pause_panel and get_viewport():
		MobileUI.fit_panel_to_viewport(_pause_panel, get_viewport(), 460.0, 360.0, 20.0, 14.0)
	_pause_layer.visible = true
	AudioEngine.push_music_overlay("PAUSE")


func close_pause_menu() -> void:
	if _pause_layer:
		_pause_layer.visible = false
	AudioEngine.pop_music_overlay("PAUSE")


func quick_restart_run() -> void:
	if _is_animating:
		return
	if _shop_overlay.visible and GameState.active_loan != null and _shop_overlay._debt_layer.visible:
		return
	close_pause_menu()
	var c_id := GameState.craps_id
	var d_id := GameState.starter_die_id
	var ch := GameState.chaos_mode
	start_run(c_id, "", d_id, ch, false)


func _on_save_and_menu() -> void:
	if _is_animating:
		return
	if _shop_overlay.visible and GameState.active_loan != null and _shop_overlay._debt_layer.visible:
		return
	AudioEngine.play_ui_click()
	close_pause_menu()
	if _shop_overlay.visible:
		_shop_overlay.visible = false
		GameState.shop_open = false
		GameState.shop_pending = true
	GameState._autosave_run()
	SaveManager.set_progression_locked(false)
	return_to_menu_requested.emit()


func _on_phase_box_inspect(pinned: bool = false) -> void:
	var tip: Dictionary
	if GameState.is_major_passe():
		var b := GameState.get_active_boss()
		tip = {
			"category": "ACTIVE MAJOR BOSS // PASS %d (%s)" % [GameState.current_passe, str(b.get("group", "BOSS"))],
			"title": str(b.get("name", "MAJOR BOSS")),
			"badge": "MAJOR P%d" % GameState.current_passe,
			"accent": b.get("accent", UITheme.OXBLOOD),
			"desc": str(b.get("rule", "")),
			"status": "QUOTA PROGRESS: %s / %s earned" % [GameState.major_earned.format_money(), GameState.major_quota.format_money()],
			"footer": "Clear the Quota before busting to advance to Pass %d." % (GameState.current_passe + 1),
		}
	else:
		var ub := GameState.get_upcoming_boss()
		var left := maxi(0, GameState.standard_bets_target - GameState.standard_bets_done)
		tip = {
			"category": "UPCOMING MAJOR BOSS // PASS %d (%s)" % [GameState.current_passe, str(ub.get("group", "BOSS"))],
			"title": str(ub.get("name", "MYSTERY BOSS")),
			"badge": "NEXT BOSS",
			"accent": ub.get("accent", Color("#7EE8FA")),
			"desc": str(ub.get("rule", "Prepare for the upcoming Major Pass Boss.")),
			"status": "Arrives after %d Standard bet%s + Shop Cycle. Scout & counter-build!" % [left, "" if left == 1 else "s"],
			"footer": "Tip: This boss is locked for Pass %d — shop for counters before entering!" % GameState.current_passe,
		}
	if pinned and _phase_box:
		HoverTooltip.show_pinned(tip, _phase_box.get_global_rect())
	else:
		HoverTooltip.show_tip(tip)


func _on_terracotta_inspect(pinned: bool = false) -> void:
	if GameState.starter_die_id != "terracotta":
		return
	var entries: Array = []
	for tid in GameState.global_tablet_levels.keys():
		var lvl := int(GameState.global_tablet_levels[tid])
		if lvl <= 0:
			continue
		var tdef := GameData.get_tablet(str(tid))
		if tdef.is_empty() or tdef.get("is_upgrade_all", false):
			continue
		var in_dock := not GameState.get_tablet_entry(str(tid)).is_empty()
		entries.append({
			"name": str(tdef["name"]),
			"pair": "%d-%d" % [int(tdef["pair"][0]), int(tdef["pair"][1])],
			"lvl": lvl,
			"in_dock": in_dock,
		})
	entries.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return int(a["lvl"]) > int(b["lvl"]))
	var lines: Array[String] = []
	var off_dock_cnt := 0
	for e in entries:
		if not bool(e["in_dock"]):
			off_dock_cnt += 1
		var mult_b := GameData.TABLET_MULT_PER_LEVEL * float(e["lvl"])
		var wt_pct := int(round(GameData.TABLET_WEIGHT_PER_LEVEL * float(e["lvl"]) * 100.0))
		lines.append("%s (%s) Lv%d: +%.1fx, +%d%% wt %s" % [e["name"], e["pair"], int(e["lvl"]), mult_b, wt_pct, "[DOCK]" if bool(e["in_dock"]) else "[GLOBAL]"])
	var desc_txt := "\n".join(lines) if not lines.is_empty() else "No Tablets leveled yet. Every Tablet you level stays permanently active even if sold or off-dock!"
	var tip := {
		"category": "TERRACOTTA DIE // PERMANENT GLOBAL PASSIVE",
		"title": "GLOBAL TABLETS (%d ACTIVE)" % entries.size(),
		"badge": "%d OFF-DOCK" % off_dock_cnt,
		"accent": Color("#D97A54"),
		"desc": desc_txt,
		"status": "Every leveled Phoenician Tablet keeps its +0.5x/Lv & +4% weight/Lv forever!",
		"footer": "You can freely sell docked Tablets to cycle slots without losing their power.",
	}
	if pinned and _terracotta_badge:
		HoverTooltip.show_pinned(tip, _terracotta_badge.get_global_rect())
	else:
		HoverTooltip.show_tip(tip)


func _on_enter_endless_mode() -> void:
	_prepare_arena_reset()
	GameState.enter_endless_mode()
	_sync_after_run_init()
	_callout_lbl.text = "ENDLESS PASS 11 — PUSH BEYOND e999!"
	_callout_lbl.add_theme_color_override("font_color", Color("#C49BFF"))


func _on_dealer_hover(pinned: bool = false) -> void:
	var venue := GameState.get_current_venue_data()
	var bias_pct := int(round(GameState.get_dealer_bias_chance() * 100.0))
	var status_str := ("MAJOR PASS QUOTA: %s / %s earned (Uncapped bets!)" % [GameState.major_earned.format_money(), GameState.major_quota.format_money()]) if GameState.is_major_passe() else ("STANDARD PASS: Risk-free bet %d / %d before Shop Cycle!" % [GameState.standard_bets_done, GameState.standard_bets_target])
	if not GameState.is_major_passe():
		var ub := GameState.get_upcoming_boss()
		if not ub.is_empty():
			status_str += "\nUPCOMING BOSS: %s (%s) — %s" % [str(ub["name"]), str(ub["group"]), str(ub["rule"])]
	if not GameState.dealer_zodiacs.is_empty(): status_str += " • Lead Dealer Zodiacs: %d" % GameState.dealer_zodiacs.size()
	var tip := {
		"category": "%s // %s" % [str(venue["city"]), "MAJOR BOSS" if GameState.is_major_passe() else "HOUSE DEALER"],
		"title": str(venue["dealer"]), "badge": "BIAS %d%%" % bias_pct, "accent": venue["accent"],
		"desc": str(venue["quote"]), "status": status_str,
		"footer": "%s • %s" % [str(GameData.get_starter_die(GameState.starter_die_id)["name"]), str(GameState.get_craps_data()["name"])],
	}
	if pinned and _dealer_plate:
		HoverTooltip.show_pinned(tip, _dealer_plate.get_global_rect())
	else:
		HoverTooltip.show_tip(tip)


func _format_seed_btn_text() -> String:
	var s := GameState.run_seed
	if _is_compact_layout and s.length() > 8:
		s = s.substr(0, 7) + ".."
	elif s.length() > 14:
		s = s.substr(0, 12) + ".."
	return ("SEEDED: %s" if GameState.is_seeded_run else "SEED: %s") % s


func _on_copy_seed() -> void:
	if GameState.run_seed != "":
		DisplayServer.clipboard_set(GameState.run_seed); AudioEngine.play_ui_click(); _seed_btn.text = "COPIED!"
		var sid := _run_session_id
		await get_tree().create_timer(1.2).timeout
		if sid == _run_session_id and is_instance_valid(_seed_btn):
			_seed_btn.text = _format_seed_btn_text()


func _unhandled_input(event: InputEvent) -> void:
	if not visible or _end_screen.visible or (_nan_prompt_layer and _nan_prompt_layer.visible): return
	if get_viewport() and get_viewport().gui_get_focus_owner() is LineEdit: return
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_ESCAPE:
			_on_pause_pressed()
			get_viewport().set_input_as_handled()
			return
		if is_pause_open() or _shop_overlay.visible:
			return
		if event.keycode == KEY_SPACE or event.keycode == KEY_ENTER:
			if not _is_animating and (GameState.can_roll() or GameState.pending_roll_active): _on_roll_pressed()
		elif event.keycode == KEY_F and not _is_animating: _on_repeat_and_roll()
		elif event.keycode == KEY_R and not _is_animating: _on_repeat_bet()
		elif event.keycode == KEY_H and not _is_animating: _on_half_bet()
		elif event.keycode == KEY_C and not _is_animating: _on_clear_bet()
		elif event.keycode == KEY_M:
			var now_muted := not bool(SaveManager.settings.get("muted", false))
			SaveManager.set_muted(now_muted)
			_callout_lbl.text = "AUDIO MUTED" if now_muted else "AUDIO UNMUTED"
			_callout_lbl.add_theme_color_override("font_color", Color("#7EE8FA"))
		elif event.keycode == KEY_K or event.keycode == KEY_TAB:
			AudioEngine.play_ui_click(); open_catalogue_requested.emit()
		elif event.keycode == KEY_O:
			AudioEngine.play_ui_click(); open_options_requested.emit()
		elif event.keycode == KEY_B:
			AudioEngine.play_ui_click(); _on_phase_box_inspect(true)
		elif event.keycode == KEY_Q and not _is_animating and GameState.pending_roll_active:
			_on_player_die_clicked(0)
		elif event.keycode == KEY_E and not _is_animating and GameState.pending_roll_active:
			_on_player_die_clicked(1)
		elif event.keycode == KEY_A and not _is_animating:
			_trigger_chip_hotkey(4)
		elif event.keycode >= KEY_1 and event.keycode <= KEY_5 and not _is_animating:
			_trigger_chip_hotkey(event.keycode - KEY_1)


func _trigger_chip_hotkey(slot_idx: int) -> void:
	var chips := _chip_rack.get_children()
	if slot_idx < 0 or slot_idx >= chips.size(): return
	var cb := chips[slot_idx] as ChipButton
	if cb and GameState.can_bet(cb.amount_bn):
		_on_chip_clicked(cb.amount_bn, cb.global_position + cb.size * 0.5, cb.chip_color)


func _snap_score_display() -> void:
	_hold_score_display = false
	_score_roll_active = false
	_score_quota_active = false
	_disp_balance = GameState.balance.clone()
	_disp_quota = GameState.major_earned.clone()
	_bal_pop_scale = 1.0
	if _balance_lbl:
		_balance_lbl.scale = Vector2.ONE
		_balance_lbl.add_theme_color_override("font_color", UITheme.BRASS_HI)
		var bs := _disp_balance.format_money()
		_last_balance_str = bs
		_balance_lbl.text = bs


func _snapshot_pre_roll_score() -> void:
	_score_roll_active = false
	_score_quota_active = false
	_hold_score_display = true
	_disp_balance = GameState.balance.clone()
	_disp_quota = GameState.major_earned.clone()
	_pre_roll_was_major = GameState.is_major_passe()
	_pre_roll_quota_goal = GameState.major_quota.clone()


func _start_score_pitter_patter(bal_from: BigNum, bal_to: BigNum, with_quota: bool = false, q_from: BigNum = null, q_to: BigNum = null, q_goal: BigNum = null, steps: int = 14) -> void:
	_hold_score_display = false
	var bal_changed := (bal_from.cmp(bal_to) != 0)
	var quota_changed := with_quota and q_from != null and q_to != null and (q_from.cmp(q_to) != 0)
	if not bal_changed and not quota_changed:
		_snap_score_display()
		return
	_score_bal_from = bal_from.clone()
	_score_bal_to = bal_to.clone()
	_score_quota_active = quota_changed
	if quota_changed:
		_score_quota_from = q_from.clone()
		_score_quota_to = q_to.clone()
		_score_quota_goal = q_goal.clone() if q_goal != null else GameState.major_quota.clone()
	_score_step = 0
	_score_total_steps = clampi(steps, 6, 20)
	_score_tick_interval = 0.036
	_score_tick_accum = _score_tick_interval # Fire first tap immediately!
	_score_roll_active = true
	if bal_to.gt(bal_from) or bal_to.is_nan_flag:
		_balance_lbl.add_theme_color_override("font_color", Color("#86EFAC"))
	elif bal_to.lt(bal_from):
		_balance_lbl.add_theme_color_override("font_color", Color("#FF8A85"))
	_wake_fx_process()


func _process(delta: float) -> void:
	if _hit_stop_timer > 0.0:
		_hit_stop_timer -= delta
		return
	var dt := minf(delta, 0.05)

	if _score_roll_active:
		_score_tick_accum += dt
		while _score_tick_accum >= _score_tick_interval and _score_roll_active:
			_score_tick_accum -= _score_tick_interval
			_score_step += 1
			var raw_t := clampf(float(_score_step) / float(_score_total_steps), 0.0, 1.0)
			var eased_t := 1.0 - pow(1.0 - raw_t, 2.2)
			_disp_balance = BigNum.lerp_bn(_score_bal_from, _score_bal_to, eased_t)
			var bs := _disp_balance.format_money()
			if bs != _last_balance_str:
				_last_balance_str = bs
				_balance_lbl.text = bs
			if _score_quota_active:
				_disp_quota = BigNum.lerp_bn(_score_quota_from, _score_quota_to, eased_t)
				var q_ratio := clampf(_disp_quota.ratio_to(_score_quota_goal), 0.0, 1.0)
				var bar_w := _tier_bar_bg.custom_minimum_size.x if _tier_bar_bg else 160.0
				_tier_bar_fill.size.x = maxf(6.0, bar_w * q_ratio)
				_tier_bar_fill.color = Color("#6CE6AC") if q_ratio >= 0.8 else UITheme.OXBLOOD
				_tier_bar_lbl.text = "QUOTA: %s / %s" % [_disp_quota.format_money(), _score_quota_goal.format_money()]

			AudioEngine.play_score_tap(_score_step, _score_total_steps)
			if _score_step % 3 == 0:
				MobileUI.haptic(6)
			_balance_lbl.pivot_offset = _balance_lbl.size * 0.5
			_bal_pop_scale = 1.13 if _score_step >= _score_total_steps else 1.065
			_balance_lbl.scale = Vector2(_bal_pop_scale, _bal_pop_scale)

			if _score_step >= _score_total_steps:
				_score_roll_active = false
				_score_quota_active = false
				_disp_balance = _score_bal_to.clone()
				_last_balance_str = _disp_balance.format_money()
				_balance_lbl.text = _last_balance_str
				_balance_lbl.add_theme_color_override("font_color", UITheme.BRASS_HI)

	if _bal_pop_scale > 1.001:
		_bal_pop_scale = lerpf(_bal_pop_scale, 1.0, dt * 18.0)
		if _bal_pop_scale <= 1.003:
			_bal_pop_scale = 1.0
		_balance_lbl.scale = Vector2(_bal_pop_scale, _bal_pop_scale)

	var shake_on := bool(SaveManager.settings.get("screen_shake", true))
	if shake_on and _shake_mag > 0.1:
		_arena_root.position = Vector2(roundf(randf_range(-_shake_mag, _shake_mag)), roundf(randf_range(-_shake_mag, _shake_mag)))
		_shake_mag = lerpf(_shake_mag, 0.0, dt * 14.0)
	elif _arena_root.position != Vector2.ZERO:
		_arena_root.position = Vector2.ZERO
		_shake_mag = 0.0

	if _impact_pulse > 0.001:
		_impact_pulse = maxf(0.0, _impact_pulse - dt * 1.9)
		_bg_mat.set_shader_parameter("impact_pulse", _impact_pulse)

	if not _score_roll_active and _bal_pop_scale <= 1.001 and _hit_stop_timer <= 0.0 and (not shake_on or _shake_mag <= 0.1) and _impact_pulse <= 0.001 and _arena_root.position == Vector2.ZERO:
		_shake_mag = 0.0
		if _impact_pulse > 0.0:
			_impact_pulse = 0.0
			_bg_mat.set_shader_parameter("impact_pulse", 0.0)
		set_process(false)


func _refresh_hud() -> void:
	if not _hold_score_display and not _score_roll_active:
		_disp_balance = GameState.balance.clone()
		var bal_s := _disp_balance.format_money()
		if bal_s != _last_balance_str:
			_last_balance_str = bal_s
			_balance_lbl.text = bal_s
	var pot_s := GameState.pot.format_money()
	if pot_s != _last_pot_str:
		_last_pot_str = pot_s
		_pot_lbl.text = pot_s

	var tier := GameState.get_current_tier_data()
	var venue := GameState.get_current_venue_data()

	_tier_pill_lbl.text = "%s • %s" % [str(tier["name"]), str(tier["craps_name"])]
	_venue_lbl.text = "%s • %s" % [venue["city"], venue["dealer"]]
	_dealer_name_lbl.text = str(venue["dealer"])
	_dealer_quote_lbl.text = str(venue["quote"]) if GameState.is_major_passe() else ("\"%s\"" % str(venue["quote"]))
	var is_boss_v := bool(venue.get("is_boss", false))
	var art_key := ("B:" if is_boss_v else "D:") + str(venue["emblem"])
	if art_key != _last_dealer_art_key:
		_last_dealer_art_key = art_key
		_dealer_art.setup("boss" if is_boss_v else "dealer", venue["emblem"], venue["accent"], venue["neon"], false)

	var is_major := GameState.is_major_passe()
	var dealer_skin := "dealer" if is_major else GameData.get_craps_die_skin(GameState.craps_id)
	_dealer_die_1.configure(true, is_major and GameState.current_passe >= 8, dealer_skin)
	_dealer_die_2.configure(true, is_major and GameState.current_passe >= 8, dealer_skin)
	var j_veil := GameState.is_justice_veiled()
	_dealer_die_1.set_blind(j_veil)
	_dealer_die_2.set_blind(j_veil)
	_player_die_1.configure(false, false, GameState.starter_die_id)
	_player_die_2.configure(false, false, GameState.starter_die_id)
	_player_die_1.set_frozen(GameState.starter_die_id == "amber" and GameState.amber_frozen_slot == 0)
	_player_die_2.set_frozen(GameState.starter_die_id == "amber" and GameState.amber_frozen_slot == 1)
	_orion_die_3.visible = GameState.has_extra_die_p3()
	_huanglong_die_4.visible = GameState.has_huanglong_exodia()

	var seeded_flag := 1 if GameState.is_seeded_run else 0
	if seeded_flag != _last_seed_btn_seeded:
		_last_seed_btn_seeded = seeded_flag
		if GameState.is_seeded_run:
			UITheme.style_button(_seed_btn, Color("#3B2814"), UITheme.BRASS_HI, Color("#FAD987"), 4, 12, 7, 6)
		else:
			UITheme.style_button(_seed_btn, UITheme.WOOD_MID, UITheme.BRASS_DARK, Color("#E3D8C5"), 4, 12, 7, 6)
	if _seed_btn.text != "COPIED!":
		_seed_btn.text = _format_seed_btn_text()
	_seed_btn.tooltip_text = GameState.run_seed
	if _log_nan_btn:
		_log_nan_btn.visible = GameState.active_run and GameState.balance.is_nan_flag
		_log_nan_btn.disabled = _is_animating

	if not _is_animating:
		var exact_prev := GameState.get_exact_dealer_preview()
		if j_veil:
			_dealer_sum_lbl.text = "DEALER ??"
			_dealer_sum_lbl.add_theme_color_override("font_color", Color("#F5B841"))
		elif exact_prev.size() == 2:
			_dealer_die_1.set_face(int(exact_prev[0]))
			_dealer_die_2.set_face(int(exact_prev[1]))
			_dealer_sum_lbl.text = "NEXT: %d" % (int(exact_prev[0]) + int(exact_prev[1]))
			_dealer_sum_lbl.add_theme_color_override("font_color", Color("#7EE8FA"))
		elif GameState.has_active_zodiac("horus"):
			var fc := GameState.get_horus_forecast()
			_dealer_sum_lbl.text = "NEXT: %s" % str(fc["code"])
			_dealer_sum_lbl.add_theme_color_override("font_color", fc["color"])
		else:
			_dealer_sum_lbl.add_theme_color_override("font_color", Color("#FAF4E6"))

	if GameState.is_major_passe():
		var b := GameState.get_active_boss()
		_boss_pill.visible = true; _boss_pill_lbl.text = str(b.get("group", "BOSS"))
	elif GameState.starter_die_id == "amber" and GameState.amber_frozen_slot >= 0:
		_boss_pill.visible = true; _boss_pill_lbl.text = "AMBER LOCK"
	else:
		_boss_pill.visible = false

	if not _hold_score_display and not _score_quota_active:
		var bar_w := _tier_bar_bg.custom_minimum_size.x if _tier_bar_bg else 160.0
		if GameState.is_major_passe():
			var ratio := clampf(GameState.major_earned.ratio_to(GameState.major_quota), 0.0, 1.0)
			_tier_bar_fill.size.x = 0.0 if ratio <= 0.0001 else maxf(6.0, bar_w * ratio)
			_tier_bar_fill.color = Color("#6CE6AC") if ratio >= 0.8 else UITheme.OXBLOOD
			_tier_bar_lbl.text = "QUOTA: %s / %s" % [GameState.major_earned.format_money(), GameState.major_quota.format_money()]
			_phase_cd_lbl.text = "MAJOR P%d" % GameState.current_passe
			_phase_cd_lbl.add_theme_color_override("font_color", Color("#FF9E9B"))
			if _last_phase_border_hex != "MAJOR":
				_last_phase_border_hex = "MAJOR"
				_phase_box.add_theme_stylebox_override("panel", UITheme.make_panel(Color("#381518"), Color("#FF6B6B"), 4, 2, 7, 5, 3))
		else:
			var ratio := clampf(float(GameState.standard_bets_done) / float(maxi(1, GameState.standard_bets_target)), 0.0, 1.0)
			_tier_bar_fill.size.x = 0.0 if ratio <= 0.0001 else maxf(6.0, bar_w * ratio)
			_tier_bar_fill.color = Color("#4FE3FF")
			_tier_bar_lbl.text = "STANDARD BET %d/%d (SAFE)" % [GameState.standard_bets_done, GameState.standard_bets_target]
			var left := maxi(0, GameState.standard_bets_target - GameState.standard_bets_done)
			var ub := GameState.get_upcoming_boss()
			if not ub.is_empty():
				_phase_cd_lbl.text = "SHOP:%d • %s" % [left, str(ub["name"])]
				var ub_col: Color = ub.get("accent", Color("#7EE8FA"))
				_phase_cd_lbl.add_theme_color_override("font_color", ub_col.lightened(0.25))
				var hex_k := ub_col.to_html(false)
				if _last_phase_border_hex != hex_k:
					_last_phase_border_hex = hex_k
					_phase_box.add_theme_stylebox_override("panel", UITheme.make_panel(Color("#153238"), ub_col, 4, 2, 7, 5, 3))
			else:
				_phase_cd_lbl.text = "SHOP: %d" % left
				_phase_cd_lbl.add_theme_color_override("font_color", Color("#7EE8FA"))
				if _last_phase_border_hex != "TEAL":
					_last_phase_border_hex = "TEAL"
					_phase_box.add_theme_stylebox_override("panel", UITheme.make_panel(Color("#153238"), UITheme.TEAL_DARK, 4, 2, 7, 5, 3))

	_streak_lbl.text = "STK %d" % GameState.win_streak
	_clear_btn.disabled = _is_animating or (not GameState.pot.is_positive() and not GameState.pot.is_nan_flag) or GameState.shop_open or GameState.pending_roll_active
	_half_btn.disabled = _is_animating or (not GameState.balance.is_positive() and not GameState.balance.is_nan_flag) or GameState.shop_open or GameState.pending_roll_active
	_repeat_btn.disabled = _is_animating or not GameState.last_bet_amount.is_positive() or GameState.shop_open or GameState.pending_roll_active
	var can_rep_roll := (not _is_animating) and (not GameState.shop_open) and (not GameState.pending_roll_active) and (GameState.can_roll() or GameState.last_bet_amount.is_positive() or GameState.balance.is_nan_flag)
	_repeat_roll_btn.disabled = not can_rep_roll

	var rb_font := 16 if _is_tight_compact else 24
	var rb_pad := 10 if _is_tight_compact else 16
	var rb_suffix := "_T" if _is_tight_compact else ""
	if GameState.pending_roll_active:
		_roll_btn.disabled = _is_animating; _roll_btn.text = "KEEP & RESOLVE"
		if _roll_btn_style_state != "PENDING" + rb_suffix:
			_roll_btn_style_state = "PENDING" + rb_suffix
			UITheme.style_button(_roll_btn, UITheme.PLUM, Color("#C49BFF"), Color("#FAF4E6"), 6, 16, rb_pad, 10)
	else:
		_roll_btn.disabled = _is_animating or not GameState.can_roll()
		if GameState.is_major_passe():
			_roll_btn.text = "ROLL BOSS" if GameState.can_roll() else "ROLL DICE"
			if _roll_btn_style_state != "BOSS" + rb_suffix:
				_roll_btn_style_state = "BOSS" + rb_suffix
				UITheme.style_button(_roll_btn, UITheme.OXBLOOD, Color("#FF8A85"), UITheme.BRASS_HI, 6, rb_font, rb_pad, 10)
		else:
			_roll_btn.text = "ROLL DICE"
			if _roll_btn_style_state != "STANDARD" + rb_suffix:
				_roll_btn_style_state = "STANDARD" + rb_suffix
				UITheme.style_button(_roll_btn, UITheme.BRASS, UITheme.BRASS_HI, UITheme.INK, 6, rb_font, rb_pad, 10)

	var cur_chips := GameState.get_dynamic_chips()
	var sig := ""
	for c in cur_chips: sig += (c as BigNum).format_chip() + "|"
	if sig != _last_chip_signature:
		_rebuild_chip_rack(); return

	for child in _chip_rack.get_children():
		if child is ChipButton:
			(child as ChipButton).set_disabled(_is_animating or not GameState.can_bet((child as ChipButton).amount_bn))


func _rebuild_chip_rack() -> void:
	for c in _chip_rack.get_children(): c.queue_free()
	var chips: Array = GameState.get_dynamic_chips()
	var sig := ""
	for i in range(chips.size()):
		var amt: BigNum = chips[i]
		sig += amt.format_chip() + "|"
		var cb := ChipButton.new()
		cb.set_chip_pixel_size(_chip_pixel_size)
		cb.configure(amt, i)
		cb.chip_clicked.connect(_on_chip_clicked)
		_chip_rack.add_child(cb)
	_last_chip_signature = sig
	_refresh_hud()


func _refresh_docks() -> void:
	if _hover_title_lbl and _hover_title_lbl.text.begins_with("BOXCARS"):
		_hover_title_lbl.text = "BOXCARS %s" % GameData.VERSION
		_hover_desc_lbl.text = _default_hint_text()
	var max_t := GameState.get_max_tablet_slots()
	_tablet_header_lbl.text = "TABLETS %d/%d" % [GameState.tablets.size(), max_t]
	if _terracotta_badge:
		var is_terra := GameState.starter_die_id == "terracotta"
		_terracotta_badge.visible = is_terra
		if is_terra:
			var active_pairs := 0
			var off_dock := 0
			for tid in GameState.global_tablet_levels.keys():
				if int(GameState.global_tablet_levels[tid]) > 0:
					active_pairs += 1
					if GameState.get_tablet_entry(str(tid)).is_empty():
						off_dock += 1
			if off_dock > 0:
				_terracotta_badge_lbl.text = "GLOBAL: %d (%d OFF-DOCK)" % [active_pairs, off_dock]
			else:
				_terracotta_badge_lbl.text = "GLOBAL TABLETS: %d" % active_pairs
	_tablet_cards.clear()
	for c in _tablet_slots_grid.get_children(): c.queue_free()
	for t in GameState.tablets:
		var card := RelicCard.new(); card.setup_tablet_dock(t)
		card.sell_requested.connect(_on_sell_dock_item); card.hovered_item.connect(_on_hover_item); card.unhovered_item.connect(_on_unhover_item)
		_tablet_slots_grid.add_child(card); _tablet_cards[t["id"]] = card
	for _i in range(maxi(0, max_t - GameState.tablets.size())):
		_tablet_slots_grid.add_child(_make_square_pouch_slot("TABLET", Color("#4B352A")))

	# NORDIC RUNE POUCH (Square Pouch Grid!)
	var max_r := GameState.get_max_rune_slots()
	_rune_header_lbl.text = "RUNES %d/%d" % [GameState.rune_pouch.size(), max_r]
	if GameState.active_dice_runes.is_empty():
		_active_dice_runes_lbl.text = "Zodiac • Tablet • Dice Runes"
		_active_dice_runes_lbl.add_theme_color_override("font_color", UITheme.TEXT_MUTED)
	else:
		var r_tags: Array[String] = []
		for dr in GameState.active_dice_runes:
			var rdef := GameData.get_rune(str(dr["id"]))
			r_tags.append("%s(%d)" % [str(rdef.get("name", "?")), int(dr.get("charges", 0))])
		_active_dice_runes_lbl.text = "DICE: " + ", ".join(r_tags)
		_active_dice_runes_lbl.add_theme_color_override("font_color", Color("#6CE6AC"))
	for c in _rune_slots_grid.get_children(): c.queue_free()
	for ridx in range(GameState.rune_pouch.size()):
		var re: Dictionary = GameState.rune_pouch[ridx]
		var rcard := RelicCard.new(); rcard.setup_rune_dock(re, ridx)
		rcard.use_rune_requested.connect(_on_use_rune)
		rcard.sell_requested.connect(_on_sell_dock_item)
		rcard.hovered_item.connect(_on_hover_item)
		rcard.unhovered_item.connect(_on_unhover_item)
		_rune_slots_grid.add_child(rcard)
	for _ri in range(maxi(0, max_r - GameState.rune_pouch.size())):
		_rune_slots_grid.add_child(_make_square_pouch_slot("RUNE", Color("#32445C")))

	var max_z := GameState.get_max_zodiac_slots()
	var loan_tag := " [IOU]" if GameState.active_loan != null else ""
	_zodiac_header_lbl.text = "ZODIACS %d/%d%s" % [GameState.zodiacs.size(), max_z, loan_tag]
	_zodiac_cards.clear()
	for c in _zodiac_slots_v.get_children(): c.queue_free()
	var z_count := GameState.zodiacs.size()
	for idx in range(z_count):
		var z: Dictionary = GameState.zodiacs[idx]
		var card := RelicCard.new(); card.setup_zodiac_dock(z, idx, z_count)
		card.sell_requested.connect(_on_sell_dock_item); card.reorder_requested.connect(_on_reorder_zodiac)
		card.special_action_requested.connect(_on_zodiac_special_action)
		card.hovered_item.connect(_on_hover_item); card.unhovered_item.connect(_on_unhover_item)
		_zodiac_slots_v.add_child(card); _zodiac_cards[int(z["uid"])] = card
	for _j in range(maxi(0, max_z - z_count)):
		_zodiac_slots_v.add_child(_make_empty_slot("ZODIAC SLOT", 78))


func _make_empty_slot(label_txt: String, h: int) -> PanelContainer:
	var compact := MobileUI.is_touch_mode()
	var p := PanelContainer.new(); p.custom_minimum_size = Vector2(174 if compact else 204, 62 if compact else h)
	p.add_theme_stylebox_override("panel", UITheme.make_well(Color("#17110E"), Color("#3B2B23"), 8, 6))
	p.add_child(UITheme.make_label(label_txt, 12, Color("#5E483C"), HORIZONTAL_ALIGNMENT_CENTER, 0))
	return p


func _make_square_pouch_slot(label_txt: String, border_col: Color) -> PanelContainer:
	var compact := MobileUI.is_touch_mode()
	var sq := 80 if compact else 90
	var p := PanelContainer.new()
	p.custom_minimum_size = Vector2(sq, sq)
	p.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	p.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	p.add_theme_stylebox_override("panel", UITheme.make_well(Color("#14100E"), border_col, 4, 4))
	var cc := CenterContainer.new()
	cc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p.add_child(cc)
	cc.add_child(UITheme.make_label(label_txt, 10, border_col.lightened(0.22), HORIZONTAL_ALIGNMENT_CENTER, 0))
	return p


func _on_reorder_zodiac(from_idx: int, to_idx: int) -> void:
	if _is_animating: return
	if GameState.move_zodiac(from_idx, to_idx):
		_callout_lbl.text = "DOCK REORDERED (TOP -> BOTTOM)"
		_callout_lbl.add_theme_color_override("font_color", Color("#4FE3FF"))

func _on_hover_item(info: Dictionary) -> void:
	_hover_title_lbl.text = str(info.get("title", ""))
	_hover_desc_lbl.text = str(info.get("desc", ""))
	var extra_s := str(info.get("extra", ""))
	_hover_extra_lbl.text = extra_s
	_hover_extra_lbl.visible = not extra_s.is_empty()
	_hover_extra_lbl.custom_minimum_size = Vector2(180, 0) if not extra_s.is_empty() else Vector2.ZERO

func _default_hint_text() -> String:
	if MobileUI.is_touch_mode():
		return "Tap any card or Boss plate to inspect • Tap SELL twice to confirm • UP/DN reorders."
	return "SPACE roll • F rep+roll • 1-5 chips • A all-in • R/H/C bet • B boss • K cat • M mute • ESC pause."


func _on_unhover_item() -> void:
	_hover_title_lbl.text = "BOXCARS %s" % GameData.VERSION
	_hover_desc_lbl.text = _default_hint_text()
	_hover_extra_lbl.text = ""
	_hover_extra_lbl.visible = false
	_hover_extra_lbl.custom_minimum_size = Vector2.ZERO

func _on_use_rune(pouch_idx: int) -> void:
	if _is_animating: return
	HoverTooltip.hide_tip()
	var res := GameState.use_rune_from_pouch(pouch_idx, -1)
	if bool(res.get("ok", false)):
		var ed_name := str(res.get("edition_name", "EDITION"))
		var aett := str(res.get("aett", "DICE"))
		if bool(res.get("applied", false)):
			AudioEngine.play_trigger_tick(3)
			if aett == "ZODIAC" or aett == "TABLET":
				var tname := str(res.get("target_name", aett))
				_callout_lbl.text = "%s -> %s EDITION!" % [tname, ed_name]
			else:
				_callout_lbl.text = "DICE POOL -> %s ACTIVE!" % ed_name
			_callout_lbl.add_theme_color_override("font_color", Color("#7EE8FA"))
		else:
			AudioEngine.play_loss()
			var pct := int(round(float(res.get("chance", 0.0)) * 100.0))
			_callout_lbl.text = "NO EFFECT! (%d%% CHANCE)" % pct
			_callout_lbl.add_theme_color_override("font_color", UITheme.TEXT_MUTED)
	else:
		AudioEngine.play_loss()
		_callout_lbl.text = str(res.get("reason", "CANNOT USE RUNE"))
		_callout_lbl.add_theme_color_override("font_color", UITheme.OXBLOOD)


func _on_zodiac_special_action(action: String, uid: int) -> void:
	if _is_animating: return
	HoverTooltip.hide_tip()
	if action == "thoth_peek":
		var roll := GameState.use_thoth_peek()
		if roll.size() == 2:
			AudioEngine.play_trigger_tick(2)
			_callout_lbl.text = "THOTH REVEALED NEXT DEALER ROLL: [%d, %d]" % [int(roll[0]), int(roll[1])]
			_callout_lbl.add_theme_color_override("font_color", Color("#7EE8FA"))
			_refresh_hud()
		return
	if action == "chicchan_fuse":
		if GameState.chicchan_absorb_rune(uid, 0):
			AudioEngine.play_trigger_tick(2)
			_callout_lbl.text = "CHICCHAN ABSORBED RUNE INTO SUPER RUNE!"
			_callout_lbl.add_theme_color_override("font_color", Color("#C084FC"))
		return
	if action == "chicchan_unleash":
		var cnt := GameState.chicchan_unleash(uid)
		if cnt > 0:
			AudioEngine.play_win(false)
			_callout_lbl.text = "CHICCHAN UNLEASHED %d BOOSTED RUNES!" % cnt
			_callout_lbl.add_theme_color_override("font_color", Color("#FAD987"))
		return
	var z_idx := GameState.get_zodiac_index_by_uid(uid)
	if z_idx < 0: return
	if action == "taurus_feed":
		var victim_uid := -1
		for offset in range(1, GameState.zodiacs.size()):
			var cand: Dictionary = GameState.zodiacs[(z_idx + offset) % GameState.zodiacs.size()]
			if not bool(cand.get("leased", false)):
				victim_uid = int(cand["uid"]); break
		if victim_uid >= 0:
			var res := GameState.taurus_consume_zodiac(uid, victim_uid)
			if bool(res.get("ok", false)):
				AudioEngine.play_win(false)
				_callout_lbl.text = "TAURUS CONSUMED %s (+0.5x)!" % str(res.get("victim", "ZODIAC"))
				_callout_lbl.add_theme_color_override("font_color", Color("#FB923C"))
	elif action == "rahu_swallow":
		var victim_uid := -1
		for offset in range(1, GameState.zodiacs.size()):
			var cand: Dictionary = GameState.zodiacs[(z_idx + offset) % GameState.zodiacs.size()]
			var cdef := GameData.get_zodiac(str(cand["id"]))
			if not bool(cand.get("leased", false)) and str(cdef.get("rarity", "")) in ["COMMON", "RARE"]:
				victim_uid = int(cand["uid"]); break
		if victim_uid >= 0:
			var res := GameState.rahu_swallow_zodiac(uid, victim_uid)
			if bool(res.get("ok", false)):
				AudioEngine.play_trigger_tick(4)
				_callout_lbl.text = "RAHU SWALLOWED %s!" % str(res.get("victim", "ZODIAC"))
				_callout_lbl.add_theme_color_override("font_color", Color("#C084FC"))
		else:
			AudioEngine.play_loss()
			_callout_lbl.text = "RAHU REQUIRES A COMMON OR RARE ZODIAC TO SWALLOW"
			_callout_lbl.add_theme_color_override("font_color", UITheme.OXBLOOD)


func _on_sell_dock_item(item_type: String, item_id: String, uid: int) -> void:
	if _is_animating: return
	var prev_bal := _disp_balance.clone()
	if item_type == "RUNE":
		var gained := GameState.sell_rune_from_pouch(uid)
		if gained.is_positive():
			_callout_lbl.text = "SOLD RUNE +%s" % gained.format_money(); _callout_lbl.add_theme_color_override("font_color", Color("#6CE6AC"))
			_start_score_pitter_patter(prev_bal, GameState.balance, false, null, null, null, 10)
	elif item_type == "TABLET":
		var gained := GameState.sell_tablet(item_id)
		if gained.is_positive():
			_callout_lbl.text = "SOLD TABLET +%s" % gained.format_money(); _callout_lbl.add_theme_color_override("font_color", Color("#6CE6AC"))
			_start_score_pitter_patter(prev_bal, GameState.balance, false, null, null, null, 10)
	else:
		var res := GameState.sell_zodiac_by_uid(uid)
		if bool(res["ok"]):
			var c_bn: BigNum = res["cash"]
			var msg := "SOLD +%s" % c_bn.format_money()
			if str(res.get("cloned", "")) != "": msg = "SHANI CLONED %s! (+%s)" % [str(res["cloned"]), c_bn.format_money()]
			elif GameState.has_active_boss("faith"): msg += " • FAITH UNLOCKED!"
			_callout_lbl.text = msg; _callout_lbl.add_theme_color_override("font_color", Color("#6CE6AC"))
			_start_score_pitter_patter(prev_bal, GameState.balance, false, null, null, null, 10)


func _on_player_die_clicked(slot_idx: int) -> void:
	if _is_animating or GameState.shop_open: return
	if GameState.pending_roll_active and GameState.starter_die_id == "obsidian" and not GameState.obsidian_reroll_used:
		AudioEngine.play_roll_throw(); _player_die_1.set_clickable_hint(false); _player_die_2.set_clickable_hint(false)
		_snapshot_pre_roll_score()
		var res := GameState.obsidian_reroll_die(slot_idx)
		if not res.is_empty(): _animate_resolution_after_roll(res, true)
		return
	if GameState.starter_die_id == "amber" and not GameState.pending_roll_active and (slot_idx == 0 or slot_idx == 1):
		var face := _player_die_1.face_value if slot_idx == 0 else _player_die_2.face_value
		if GameState.toggle_amber_freeze(slot_idx, face):
			AudioEngine.play_trigger_tick(3); _callout_lbl.text = "AMBER LOCKED DIE %d AT [%d] ($0 INTEREST)" % [slot_idx + 1, face]; _callout_lbl.add_theme_color_override("font_color", Color("#F59E0B")); _refresh_hud()


func _on_chip_clicked(amount_bn: BigNum, global_origin: Vector2, chip_col: Color) -> void:
	if _is_animating or GameState.shop_open or GameState.pending_roll_active: return
	if _score_roll_active: _snap_score_display()
	var added := GameState.add_bet(amount_bn)
	if not added.is_positive() and not added.is_nan_flag:
		var why := GameState.get_roll_block_reason()
		if not why.is_empty(): _callout_lbl.text = why; _callout_lbl.add_theme_color_override("font_color", UITheme.OXBLOOD)
		return
	AudioEngine.play_chip(_pot_stack_colors.size()); _spawn_flying_chip(global_origin, chip_col); _punch_control(_pot_box, 1.08)
	var why := GameState.get_roll_block_reason()
	_callout_lbl.text = why if not why.is_empty() else ("BASE WIN PAYS %s" % GameState.pot.mul_float(2.0).format_money())
	_callout_lbl.add_theme_color_override("font_color", UITheme.OXBLOOD if not why.is_empty() else UITheme.BRASS_HI)
	_refresh_hud()


func _on_half_bet() -> void:
	if _is_animating or GameState.shop_open or GameState.pending_roll_active: return
	var added := GameState.bet_half()
	if added.is_positive() or added.is_nan_flag:
		AudioEngine.play_chip(_pot_stack_colors.size()); _spawn_flying_chip(_half_btn.global_position + _half_btn.size * 0.5, UITheme.BRASS); _punch_control(_pot_box, 1.08)
		_callout_lbl.text = "50%% IN! BASE WIN PAYS %s" % GameState.pot.mul_float(2.0).format_money(); _callout_lbl.add_theme_color_override("font_color", UITheme.BRASS_HI); _refresh_hud()

func _on_clear_bet() -> void:
	if _is_animating or GameState.shop_open or GameState.pending_roll_active: return
	AudioEngine.play_ui_click(); GameState.clear_bet(); _pot_stack_colors.clear(); _pot_stack_canvas.queue_redraw()
	_callout_lbl.text = "BET CLEARED"; _callout_lbl.add_theme_color_override("font_color", UITheme.TEXT_MUTED)

func _on_repeat_bet() -> void:
	if _is_animating or GameState.shop_open or GameState.pending_roll_active: return
	var added := GameState.repeat_last_bet()
	if added.is_positive() or added.is_nan_flag:
		AudioEngine.play_chip(3); _pot_stack_colors.clear(); _spawn_flying_chip(_repeat_btn.global_position + _repeat_btn.size * 0.5, UITheme.TEAL)
		_callout_lbl.text = "BET REPEATED"; _callout_lbl.add_theme_color_override("font_color", Color("#4FE3FF"))


func _on_repeat_and_roll() -> void:
	if _is_animating or GameState.shop_open or GameState.pending_roll_active: return
	if _score_roll_active: _snap_score_display()
	if not GameState.can_roll():
		if GameState.balance.is_nan_flag:
			GameState.add_bet(BigNum.from_int(-1))
		elif GameState.last_bet_amount.is_positive():
			GameState.repeat_last_bet()
	if GameState.can_roll():
		_on_roll_pressed()
	else:
		var why := GameState.get_roll_block_reason()
		if not why.is_empty():
			_callout_lbl.text = why
			_callout_lbl.add_theme_color_override("font_color", UITheme.OXBLOOD)


func _spawn_flying_chip(start_pos: Vector2, col: Color) -> void:
	var target := _pot_stack_canvas.global_position + Vector2(34.0, 48.0 - float(mini(_pot_stack_colors.size(), 10)) * 4.0)
	var flyer := TextureRect.new(); flyer.texture = PixelSprites.get_chip_texture(col, UITheme.IVORY_ENAMEL, true)
	flyer.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST; flyer.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	flyer.size = Vector2(36, 36); flyer.position = start_pos - Vector2(18, 18); flyer.mouse_filter = Control.MOUSE_FILTER_IGNORE; _fx_layer.add_child(flyer)
	var mid := (start_pos + target) * 0.5 + Vector2(randf_range(-24.0, 24.0), -58.0)
	var tw := create_tween()
	tw.tween_method(func(t: float) -> void: flyer.position = start_pos.lerp(mid, t).lerp(mid.lerp(target, t), t) - Vector2(18, 18), 0.0, 1.0, 0.22).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_callback(func() -> void:
		flyer.queue_free(); _pot_stack_colors.append(col)
		if _pot_stack_colors.size() > 12: _pot_stack_colors.pop_front()
		_pot_stack_canvas.queue_redraw()
	)


func _on_draw_pot_stack() -> void:
	var base := Vector2(34.0, 54.0)
	_pot_stack_canvas.draw_rect(Rect2(base.x - 22.0, base.y - 3.0, 46.0, 12.0), Color(0.04, 0.03, 0.02, 0.48))
	for i in range(_pot_stack_colors.size()):
		var c: Color = _pot_stack_colors[i]; var jx := roundf(sin(float(i) * 2.5) * 2.0); var cy := roundf(base.y - float(i) * 5.0)
		_pot_stack_canvas.draw_rect(Rect2(base.x - 21.0 + jx, cy - 3.0, 42.0, 9.0), UITheme.INK)
		_pot_stack_canvas.draw_rect(Rect2(base.x - 19.0 + jx, cy, 38.0, 4.0), c.darkened(0.32))
		_pot_stack_canvas.draw_rect(Rect2(base.x - 19.0 + jx, cy - 2.0, 38.0, 3.0), c)
		_pot_stack_canvas.draw_rect(Rect2(base.x - 13.0 + jx, cy - 2.0, 6.0, 5.0), UITheme.IVORY_ENAMEL)
		_pot_stack_canvas.draw_rect(Rect2(base.x + 7.0 + jx, cy - 2.0, 6.0, 5.0), UITheme.IVORY_ENAMEL)


func _on_roll_pressed() -> void:
	if _is_animating: return
	HoverTooltip.hide_tip()
	if GameState.pending_roll_active:
		_player_die_1.set_clickable_hint(false); _player_die_2.set_clickable_hint(false)
		_snapshot_pre_roll_score()
		var res := GameState.confirm_pending_roll()
		if not res.is_empty(): _animate_resolution_after_roll(res, false)
		return
	if not GameState.can_roll():
		var why := GameState.get_roll_block_reason()
		if not why.is_empty(): _callout_lbl.text = why; _callout_lbl.add_theme_color_override("font_color", UITheme.OXBLOOD)
		return

	var sid := _run_session_id
	_is_animating = true; _clear_trigger_strip(); _refresh_hud(); AudioEngine.play_roll_throw()

	if GameState.starter_die_id == "obsidian" and not GameState.has_active_boss("prudence"):
		var pre := GameState.start_obsidian_roll()
		_callout_lbl.text = "OBSIDIAN ROLL..."; _callout_lbl.add_theme_color_override("font_color", Color("#E879F9"))
		_player_die_1.roll_to(int(pre["p1"]), 0.0, 0.48); _player_die_2.roll_to(int(pre["p2"]), 0.08, 0.52)
		_dealer_die_1.roll_to(int(pre["d1"]), 0.14, 0.50); _dealer_die_2.roll_to(int(pre["d2"]), 0.20, 0.54)
		await get_tree().create_timer(0.80).timeout
		if sid != _run_session_id: return
		_player_sum_lbl.text = "PLAYER %d" % (int(pre["p1"]) + int(pre["p2"]))
		_dealer_sum_lbl.text = "DEALER ??" if GameState.is_justice_veiled() else ("DEALER %d" % (int(pre["d1"]) + int(pre["d2"])))
		_player_die_1.set_clickable_hint(true, "REROLL?"); _player_die_2.set_clickable_hint(true, "REROLL?")
		_callout_lbl.text = "OBSIDIAN: CLICK 1 DIE TO REROLL OR KEEP!"; _callout_lbl.add_theme_color_override("font_color", Color("#E879F9"))
		_is_animating = false; _refresh_hud(); return

	_snapshot_pre_roll_score()
	var res := GameState.resolve_roll()
	if res.is_empty(): _hold_score_display = false; _is_animating = false; return

	_callout_lbl.text = "ROLLING..."; _callout_lbl.add_theme_color_override("font_color", Color("#FAF4E6"))
	_mult_lbl.text = "2.0x"; _dealer_sum_lbl.text = "DEALER ..."; _player_sum_lbl.text = "PLAYER ..."
	_player_die_1.roll_to(int(res["raw_p1"]), 0.00, 0.50); _player_die_2.roll_to(int(res["raw_p2"]), 0.08, 0.54)
	_dealer_die_1.roll_to(int(res["raw_d1"]), 0.14, 0.52); _dealer_die_2.roll_to(int(res["raw_d2"]), 0.22, 0.56)
	if int(res.get("orion_die", 0)) > 0:
		_orion_die_3.visible = true
		_orion_die_3.roll_to(clampi(int(res["orion_die"]), 1, 6), 0.12, 0.56)
	if int(res.get("extra_p4", 0)) > 0:
		_huanglong_die_4.visible = true
		_huanglong_die_4.roll_to(clampi(int(res["extra_p4"]), 1, 6), 0.16, 0.58)

	await get_tree().create_timer(0.84).timeout
	if sid != _run_session_id: return
	_animate_resolution_after_roll(res, false)


func _animate_resolution_after_roll(res: Dictionary, from_reroll: bool) -> void:
	var sid := _run_session_id
	_is_animating = true; _refresh_hud()

	if from_reroll:
		_player_die_1.set_face(int(res["raw_p1"]), true); _player_die_2.set_face(int(res["raw_p2"]), true)
		await get_tree().create_timer(0.28).timeout
		if sid != _run_session_id: return

	var triggers: Array = res.get("triggers", [])
	var step_idx := 0
	for trig in triggers:
		AudioEngine.play_trigger_tick(step_idx); step_idx += 1
		var src: String = str(trig.get("source", "")); var src_id: String = str(trig.get("id", ""))
		if src == "TABLET" and _tablet_cards.has(src_id): (_tablet_cards[src_id] as RelicCard).trigger_pop()
		elif src == "ZODIAC" or src == "EDITION":
			for uid in _zodiac_cards.keys():
				if (_zodiac_cards[uid] as RelicCard).item_id == src_id: (_zodiac_cards[uid] as RelicCard).trigger_pop(); break
		_push_trigger_pill("%s: %s" % [str(trig.get("label", "")), str(trig.get("detail", ""))], trig.get("color", UITheme.BRASS_HI))
		await get_tree().create_timer(0.22).timeout
		if sid != _run_session_id: return

	var was_veiled := bool(res.get("justice_veiled", false))
	_dealer_die_1.set_blind(was_veiled); _dealer_die_2.set_blind(was_veiled)
	_player_die_1.set_face(int(res["p1"])); _player_die_2.set_face(int(res["p2"]))
	_dealer_die_1.set_face(int(res["d1"])); _dealer_die_2.set_face(int(res["d2"]))
	if int(res.get("orion_die", 0)) > 0:
		_orion_die_3.visible = true; _orion_die_3.set_face(clampi(int(res["orion_die"]), 1, 6), true)
	if int(res.get("extra_p4", 0)) > 0:
		_huanglong_die_4.visible = true; _huanglong_die_4.set_face(clampi(int(res["extra_p4"]), 1, 6), true)
	_player_sum_lbl.text = "PLAYER %d" % int(res["p_sum"])
	_dealer_sum_lbl.text = "DEALER ??" if was_veiled else ("DEALER %d" % int(res["d_sum"]))

	if bool(res.get("is_crit", false)):
		_trigger_hit_stop(0.07, 7.5, UITheme.BRASS_HI); _player_die_1.set_crit(true, UITheme.BRASS_HI); _player_die_2.set_crit(true, UITheme.BRASS_HI)

	var outcome: String = str(res["outcome"]); var mult: float = float(res["total_mult"]); var pay_bn: BigNum = res["payout"]
	if outcome == "WIN":
		var mult_s := BigNum.format_mult(mult)
		_mult_lbl.text = mult_s
		var crit_prefix := ("%s! " % str(res["crit_name"])) if str(res.get("crit_name", "")) != "" else ""
		_callout_lbl.text = "%sWIN +%s (%s)" % [crit_prefix, pay_bn.format_money(), mult_s]
		_callout_lbl.add_theme_color_override("font_color", Color("#6CE6AC"))
		_impact_pulse = 1.0; _shake_mag = maxf(_shake_mag, 7.0 if mult >= 4.0 else 3.5); _wake_fx_process(); AudioEngine.play_win(mult >= 4.0)
	elif outcome == "PUSH":
		_mult_lbl.text = "1.0x"; _callout_lbl.text = "PUSH — POT RETURNED"; _callout_lbl.add_theme_color_override("font_color", Color("#4FE3FF")); AudioEngine.play_push()
	else:
		_mult_lbl.text = "0.0x"
		var back_str := (" (+%s BACK)" % pay_bn.format_money()) if pay_bn.is_positive() else ""
		_callout_lbl.text = "HOUSE WINS%s" % back_str; _callout_lbl.add_theme_color_override("font_color", UITheme.OXBLOOD)
		_shake_mag = maxf(_shake_mag, 5.0); _wake_fx_process(); AudioEngine.play_loss()

	var p_cleared := bool(res.get("passe_cleared", false))
	var tap_steps := 18 if (outcome == "WIN" and mult >= 4.0) else (14 if outcome == "WIN" else 10)
	var target_q_to := _pre_roll_quota_goal if p_cleared else GameState.major_earned
	_start_score_pitter_patter(_disp_balance, GameState.balance, _pre_roll_was_major, _disp_quota, target_q_to, _pre_roll_quota_goal, tap_steps)

	if p_cleared:
		if GameState.current_passe == GameData.UNCAP_PASSE + 1:
			_callout_lbl.text = "PASS 20 CLEARED! ALL JOKER CAPS UNLOCKED (PASS 21+)!"
			_callout_lbl.add_theme_color_override("font_color", Color("#C49BFF"))
		else:
			_callout_lbl.text = "MAJOR PASS CLEARED! ADVANCING TO PASS %d!" % GameState.current_passe
			_callout_lbl.add_theme_color_override("font_color", UITheme.BRASS_HI)
		AudioEngine.play_god_slayer()

	_punch_control(_callout_lbl, 1.14); _pot_stack_colors.clear(); _pot_stack_canvas.queue_redraw(); _refresh_docks(); _refresh_hud()
	if p_cleared:
		# Snap immediately on Pass clear so the player can bet & roll on the next Pass with ZERO input buffer!
		_snap_score_display()
		_is_animating = false
		_refresh_hud()
		if not _pending_venue_banner.is_empty():
			var pvb := _pending_venue_banner
			_pending_venue_banner = {}
			_show_venue_banner(pvb["tier"], pvb["venue"], bool(pvb["shifted"]))
	else:
		var wait_sec := maxf(0.45, float(tap_steps) * _score_tick_interval + 0.10) if _score_roll_active else 0.45
		await get_tree().create_timer(wait_sec).timeout
		if sid != _run_session_id: return
		_snap_score_display()
		_is_animating = false; _refresh_hud()
		if not _pending_venue_banner.is_empty():
			var pvb := _pending_venue_banner
			_pending_venue_banner = {}
			_show_venue_banner(pvb["tier"], pvb["venue"], bool(pvb["shifted"]))

	if bool(res.get("open_shop", false)) and str(res.get("game_over", "")) == "":
		var shop_info := GameState.open_shop(); _shop_overlay.open_for_current_shop(shop_info)
	if bool(res.get("nan_reached", false)) and str(res.get("game_over", "")) == "" and _nan_prompt_layer:
		_nan_prompt_layer.visible = true
	if str(res.get("game_over", "")) == "":
		sync_table_music()


func _trigger_hit_stop(duration: float, shake: float, col: Color) -> void:
	_hit_stop_timer = duration; _shake_mag = maxf(_shake_mag, shake); _impact_pulse = 1.0; _wake_fx_process()
	_bg_mat.set_shader_parameter("accent_color", col); AudioEngine.play_crit_hit(); MobileUI.haptic(35)

func _punch_control(ctrl: Control, peak: float, with_tilt: bool = false) -> void:
	ctrl.pivot_offset = ctrl.size * 0.5; ctrl.scale = Vector2(peak, peak)
	if with_tilt: ctrl.rotation = randf_range(-0.07, 0.07)
	var tw := create_tween().set_parallel(true).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
	tw.tween_property(ctrl, "scale", Vector2.ONE, 0.34)
	if with_tilt: tw.tween_property(ctrl, "rotation", 0.0, 0.32)

func _clear_trigger_strip() -> void:
	for c in _trigger_row_1.get_children():
		_trigger_row_1.remove_child(c)
		c.queue_free()
	for c in _trigger_row_2.get_children():
		_trigger_row_2.remove_child(c)
		c.queue_free()


func _get_trigger_avail_width() -> float:
	if _trigger_clip and _trigger_clip.size.x > 60.0:
		return maxf(200.0, floorf(_trigger_clip.size.x - 6.0))
	var vp_w := get_viewport_rect().size.x if get_viewport() else 1280.0
	var dock_w := 196.0 if _is_compact_layout else 228.0
	var margins := 56.0 if _is_compact_layout else 64.0
	return maxf(200.0, floorf(vp_w - dock_w * 2.0 - margins))


func _get_trigger_max_pill_width(avail_w: float) -> float:
	if avail_w >= 540.0:
		# Desktop/wide boards: allow 2 full wide pills side-by-side per row (4 visible simultaneously)
		return minf(avail_w, maxf(320.0, floorf((avail_w - TRIGGER_ROW_SEP) * 0.5)))
	# Compact / narrow boards: allow 1 full readable pill per row (clamped strictly inside avail_w)
	return maxf(140.0, floorf(avail_w))


func _can_fit_trigger_in_row(row: HBoxContainer, pill_w: float, avail_w: float) -> bool:
	var cnt := 0
	var used := 0.0
	for c in row.get_children():
		if c is Control and not c.is_queued_for_deletion():
			if cnt > 0:
				used += TRIGGER_ROW_SEP
			used += (c as Control).get_combined_minimum_size().x
			cnt += 1
	if cnt == 0:
		return true
	if cnt >= TRIGGER_MAX_PER_ROW:
		return false
	return (used + TRIGGER_ROW_SEP + pill_w) <= avail_w


func _evict_oldest_trigger(row: HBoxContainer) -> void:
	if row.get_child_count() == 0:
		return
	var old := row.get_child(0)
	row.remove_child(old)
	old.queue_free()


func _insert_trigger_pill_node(pill: PanelContainer, avail_w: float) -> void:
	var pill_w := pill.get_combined_minimum_size().x
	if _trigger_row_2.get_child_count() == 0 and _can_fit_trigger_in_row(_trigger_row_1, pill_w, avail_w):
		_trigger_row_1.add_child(pill)
		return
	if _can_fit_trigger_in_row(_trigger_row_2, pill_w, avail_w):
		_trigger_row_2.add_child(pill)
		return
	# Width-aware 2-row ticker scroll: promote oldest Row 2 pills up to Row 1 (evicting oldest Row 1 pills)
	# until the incoming pill fits cleanly inside avail_w on Row 2.
	var guard := 0
	while not _can_fit_trigger_in_row(_trigger_row_2, pill_w, avail_w) and guard < 16:
		guard += 1
		if _trigger_row_2.get_child_count() == 0:
			break
		var promote := _trigger_row_2.get_child(0) as Control
		_trigger_row_2.remove_child(promote)
		var promo_w := promote.get_combined_minimum_size().x
		var r1_guard := 0
		while not _can_fit_trigger_in_row(_trigger_row_1, promo_w, avail_w) and _trigger_row_1.get_child_count() > 0 and r1_guard < 16:
			r1_guard += 1
			_evict_oldest_trigger(_trigger_row_1)
		_trigger_row_1.add_child(promote)
	_trigger_row_2.add_child(pill)


func _reflow_trigger_strip() -> void:
	if _trigger_row_1 == null or _trigger_row_2 == null:
		return
	var live_pills: Array[PanelContainer] = []
	for c in _trigger_row_1.get_children():
		if c is PanelContainer and not c.is_queued_for_deletion():
			live_pills.append(c as PanelContainer)
	for c in _trigger_row_2.get_children():
		if c is PanelContainer and not c.is_queued_for_deletion():
			live_pills.append(c as PanelContainer)
	if live_pills.is_empty():
		return
	for p in live_pills:
		if p.get_parent():
			p.get_parent().remove_child(p)
	var avail_w := _get_trigger_avail_width()
	var max_pill_w := _get_trigger_max_pill_width(avail_w)
	for p in live_pills:
		UITheme.fit_pill_width(p, max_pill_w)
		p.pivot_offset = p.get_combined_minimum_size() * 0.5
		_insert_trigger_pill_node(p, avail_w)


func _push_trigger_pill(text: String, col: Color) -> void:
	var avail_w := _get_trigger_avail_width()
	var max_pill_w := _get_trigger_max_pill_width(avail_w)
	var pill := UITheme.make_pill(text, UITheme.WOOD_MID, col, col.lightened(0.25), 12, max_pill_w)
	pill.pivot_offset = pill.get_combined_minimum_size() * 0.5
	pill.scale = Vector2(0.4, 0.4)
	_insert_trigger_pill_node(pill, avail_w)
	create_tween().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT).tween_property(pill, "scale", Vector2.ONE, 0.20)

func _on_venue_changed(tier_data: Dictionary, venue_data: Dictionary, tier_shifted: bool) -> void:
	var next_mode: int = int(venue_data["shader"])
	if _shader_tween and _shader_tween.is_valid(): _shader_tween.kill()
	_bg_mat.set_shader_parameter("mode_a", _current_shader_mode); _bg_mat.set_shader_parameter("mode_b", next_mode); _bg_mat.set_shader_parameter("mode_mix", 0.0)
	_bg_mat.set_shader_parameter("base_color", venue_data["base"]); _bg_mat.set_shader_parameter("dark_color", (venue_data["base"] as Color).darkened(0.50))
	_bg_mat.set_shader_parameter("accent_color", venue_data["accent"]); _bg_mat.set_shader_parameter("neon_color", venue_data["neon"])
	if _bg_layer.has("fallback"):
		(_bg_layer["fallback"] as ColorRect).color = (venue_data["base"] as Color).darkened(0.28)
	_shader_tween = create_tween()
	_shader_tween.tween_method(func(v: float) -> void: _bg_mat.set_shader_parameter("mode_mix", v), 0.0, 1.0, 0.85).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
	_shader_tween.tween_callback(func() -> void: _current_shader_mode = next_mode; _bg_mat.set_shader_parameter("mode_a", next_mode); _bg_mat.set_shader_parameter("mode_mix", 0.0))
	_rebuild_chip_rack(); _refresh_hud()
	sync_table_music()
	if _is_animating:
		_pending_venue_banner = {"tier": tier_data, "venue": venue_data, "shifted": tier_shifted}
	else:
		_show_venue_banner(tier_data, venue_data, tier_shifted)

func _show_venue_banner(tier_data: Dictionary, venue_data: Dictionary, _tier_shifted: bool) -> void:
	if _venue_tween and _venue_tween.is_valid(): _venue_tween.kill()
	_venue_banner_sub.text = str(tier_data["name"]); _venue_banner_title.text = "%s — %s" % [venue_data["city"], venue_data["dealer"]]
	_venue_banner.visible = true
	var vp_w := get_viewport_rect().size.x
	var bw := maxf(460.0 if _is_compact_layout else 560.0, _venue_banner.size.x)
	_venue_banner.custom_minimum_size = Vector2(460, 68) if _is_compact_layout else Vector2(560, 80)
	var ins := MobileUI.get_safe_insets(get_viewport())
	_venue_banner.position = Vector2(roundf((vp_w - bw) * 0.5), -100.0)
	_venue_tween = create_tween()
	_venue_tween.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT).tween_property(_venue_banner, "position:y", (62.0 if _is_compact_layout else 86.0) + float(ins["top"]), 0.28)
	_venue_tween.tween_interval(1.1)
	_venue_tween.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN).tween_property(_venue_banner, "position:y", -110.0, 0.22)
	_venue_tween.tween_callback(func() -> void: _venue_banner.visible = false)

func _on_shop_closed() -> void:
	var prev := _disp_balance.clone()
	if GameState.balance.gt(prev):
		_start_score_pitter_patter(prev, GameState.balance, false, null, null, null, 10)
	_refresh_docks(); _refresh_hud()
	sync_table_music()

func _on_run_ended(outcome: String, summary: Dictionary) -> void:
	var sid := _run_session_id
	AudioEngine.pop_music_overlay("PAUSE")
	if outcome == "BEYOND INFINITY (NaN)":
		AudioEngine.set_music_state("NAN")
	elif outcome == "PASS MASTER" or outcome == "GOD SLAYER" or outcome.begins_with("ENDLESS"):
		AudioEngine.set_music_state("VICTORY")
	else:
		AudioEngine.set_music_state("BUST")
	await get_tree().create_timer(0.80).timeout
	if sid != _run_session_id: return
	_end_screen.show_result(outcome, summary)
