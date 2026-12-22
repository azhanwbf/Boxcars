class_name MainMenu
extends Control

# ==============================================================================
# BOXCARS 0.1 — Clean 3-Option Home Page & Multi-Step New Run Flow
# HOME (3 buttons: PLAY, OPTIONS, CATALOGUE)
#  -> PLAY (PLAY NEW RUN | CONTINUE LAST SAVED RUN)
#     -> SELECT DIE (15 Starter Dice w/ Craps & Amber+ unlock rules)
#        -> SELECT CRAPS (10 Escalator Craps + Chaos Mode + Run Seed)
#           -> START GAME!
# ==============================================================================

signal start_game_requested(craps_id: String, custom_seed: String, starter_die_id: String, chaos_mode: bool, is_seeded: bool)
signal continue_run_requested()
signal open_options_requested()
signal open_catalogue_requested()

const BACKDROP_SHADER: Shader = preload("res://shaders/casino_backdrop.gdshader")

var _bg_mat: ShaderMaterial
var _bg_layer: Dictionary = {}
var _hero_die_l: DiceNode
var _hero_die_r: DiceNode
var _title_lbl: Label
var _t: float = 0.0
var _dirty_refresh: bool = false

# 4 Mutually Exclusive Screens inside MainMenu
var _screen_home: Control
var _screen_play: Control
var _screen_die: Control
var _screen_craps: Control

# Responsive layout refs
var _home_v: VBoxContainer
var _home_title_row: HBoxContainer
var _home_brand_plate: PanelContainer
var _home_btn_panel: PanelContainer
var _home_btn_v: VBoxContainer
var _play_btn: Button
var _opt_btn: Button
var _cat_btn: Button

var _play_panel: PanelContainer
var _play_v: VBoxContainer
var _play_new_card: PanelContainer
var _play_cont_card: PanelContainer

var _die_panel: PanelContainer
var _die_det_well: PanelContainer
var _die_aw: PanelContainer

var _craps_panel: PanelContainer
var _is_compact_layout: bool = false

# Play Choice refs
var _continue_btn: Button
var _continue_sub_lbl: Label

# Die Select refs
var _selected_die_idx: int = 0
var _die_grid: GridContainer
var _die_btn_refs: Array = []
var _die_detail_art: GlyphArt
var _die_detail_name: Label
var _die_detail_upside: Label
var _die_detail_drawback: Label
var _die_detail_unlock: Label
var _die_next_btn: Button

# Craps Select refs
var _selected_craps_idx: int = 0
var _chaos_enabled: bool = false
var _craps_list_box: GridContainer
var _craps_btn_refs: Array = []
var _craps_title_lbl: Label
var _craps_stips_lbl: Label
var _craps_unlock_lbl: Label
var _chaos_btn: Button
var _seed_input: LineEdit
var _seed_status_lbl: Label
var _auto_generated_seed: String = ""
var _start_run_btn: Button


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_build_ui()
	SaveManager.save_updated.connect(_on_save_updated)
	SaveManager.settings_changed.connect(_on_setting_changed)
	get_viewport().size_changed.connect(_apply_responsive_layout)
	show_screen("HOME")
	call_deferred("_apply_responsive_layout")


func _on_setting_changed(key: String) -> void:
	if key == "shader_fx":
		sync_backdrop_state()
	elif key == "touch_mode":
		_apply_responsive_layout()


func _apply_responsive_layout() -> void:
	var vp := get_viewport()
	if vp == null or _home_v == null:
		return
	var vp_size := vp.get_visible_rect().size
	var compact := MobileUI.is_touch_mode() or vp_size.y < 640.0
	_is_compact_layout = compact

	# Screen 0: HOME
	_home_v.add_theme_constant_override("separation", 12 if compact else 26)
	_home_title_row.add_theme_constant_override("separation", 14 if compact else 30)
	_hero_die_l.set_die_pixel_size(76.0 if compact else 112.0)
	_hero_die_r.set_die_pixel_size(76.0 if compact else 112.0)
	_home_brand_plate.add_theme_stylebox_override("panel", UITheme.make_panel(
		UITheme.WOOD_DARK, UITheme.BRASS, 8, 4, 24 if compact else 46, 12 if compact else 20, 8
	))
	var t_spec := UITheme.resolve_pixel_font(48 if compact else 64)
	_title_lbl.add_theme_font_override("font", t_spec[0])
	_title_lbl.add_theme_font_size_override("font_size", t_spec[1])
	_home_btn_panel.custom_minimum_size = Vector2(340, 0) if compact else Vector2(420, 0)
	_home_btn_panel.add_theme_stylebox_override("panel", UITheme.make_panel(
		UITheme.WOOD_DARK, UITheme.BRASS_DARK, 6, 4, 16 if compact else 24, 12 if compact else 20, 7
	))
	_home_btn_v.add_theme_constant_override("separation", 10 if compact else 14)
	_play_btn.custom_minimum_size = Vector2(300, 50) if compact else Vector2(360, 62)
	_opt_btn.custom_minimum_size = Vector2(300, 44) if compact else Vector2(360, 56)
	_cat_btn.custom_minimum_size = Vector2(300, 44) if compact else Vector2(360, 56)

	# Screen 1: PLAY
	if _play_panel:
		MobileUI.fit_panel_to_viewport(_play_panel, vp, 760.0, 420.0, 24.0, 16.0)
		_play_v.add_theme_constant_override("separation", 12 if compact else 18)
		var card_w := roundf(minf(330.0, (_play_panel.custom_minimum_size.x - 84.0) * 0.5))
		var card_h := 178.0 if compact else 210.0
		_play_new_card.custom_minimum_size = Vector2(card_w, card_h)
		_play_cont_card.custom_minimum_size = Vector2(card_w, card_h)

	# Screen 2: DIE SELECT
	if _die_panel:
		MobileUI.fit_panel_to_viewport(_die_panel, vp, 1020.0, 680.0, 24.0, 14.0)
		var dp_w := _die_panel.custom_minimum_size.x
		_die_det_well.custom_minimum_size = Vector2(0, 88 if compact else 120)
		_die_aw.custom_minimum_size = Vector2(64, 64) if compact else Vector2(88, 88)
		_die_detail_art.custom_minimum_size = Vector2(54, 54) if compact else Vector2(76, 76)
		var dn_spec := UITheme.resolve_pixel_font(16 if compact else 24)
		_die_detail_name.add_theme_font_override("font", dn_spec[0])
		_die_detail_name.add_theme_font_size_override("font_size", dn_spec[1])
		if _die_grid:
			var d_cols := 5 if dp_w >= 860.0 else 4
			_die_grid.columns = d_cols
			var btn_w := roundf(minf(174.0, (dp_w - 86.0 - float(d_cols - 1) * 10.0) / float(d_cols)))
			var btn_h := 82.0 if compact else 108.0
			var art_px := 42.0 if compact else 54.0
			for ref in _die_btn_refs:
				(ref["btn"] as Button).custom_minimum_size = Vector2(btn_w, btn_h)
				(ref["art"] as GlyphArt).custom_minimum_size = Vector2(art_px, art_px)

	# Screen 3: CRAPS SELECT
	if _craps_panel:
		MobileUI.fit_panel_to_viewport(_craps_panel, vp, 1020.0, 680.0, 24.0, 14.0)
		var cp_w := _craps_panel.custom_minimum_size.x
		var ct_spec := UITheme.resolve_pixel_font(16 if compact else 24)
		_craps_title_lbl.add_theme_font_override("font", ct_spec[0])
		_craps_title_lbl.add_theme_font_size_override("font_size", ct_spec[1])
		_seed_input.custom_minimum_size = Vector2(210, 32) if compact else Vector2(268, 36)
		if _craps_list_box:
			var c_btn_w := roundf(minf(178.0, (cp_w - 110.0) / 5.0))
			var c_btn_h := 44.0 if compact else 60.0
			for b in _craps_btn_refs:
				(b as Button).custom_minimum_size = Vector2(c_btn_w, c_btn_h)


func sync_backdrop_state() -> void:
	var fx_on := bool(SaveManager.settings.get("shader_fx", true))
	UITheme.set_backdrop_active(_bg_layer, visible, fx_on)
	set_process(visible and _screen_home != null and _screen_home.visible)


func _on_save_updated() -> void:
	if not visible:
		_dirty_refresh = true
		return
	refresh_all()


func refresh_all() -> void:
	_dirty_refresh = false
	_refresh_play_choice()
	if _screen_die and _screen_die.visible:
		_refresh_die_select()
	if _screen_craps and _screen_craps.visible:
		_refresh_craps_select()


func refresh_seed_if_empty() -> void:
	if _seed_input and _seed_input.text.strip_edges().is_empty():
		_assign_fresh_random_seed()


func _assign_fresh_random_seed() -> void:
	_auto_generated_seed = GameState.generate_random_seed()
	if _seed_input:
		_seed_input.text = _auto_generated_seed
	_sync_seed_status()


func _is_custom_seeded() -> bool:
	if _seed_input == null:
		return false
	var cur := _seed_input.text.strip_edges().to_upper()
	return not cur.is_empty() and cur != _auto_generated_seed.to_upper()


func _sync_seed_status() -> void:
	if _seed_status_lbl == null:
		return
	var clean_seed := _seed_input.text.strip_edges().to_upper() if _seed_input else ""
	var rcfg := GameData.get_ritual_seed_config(clean_seed)
	if not rcfg.is_empty():
		_seed_status_lbl.text = "%s SEED — BOXCARS EVERY ROLL • CURATED RITUAL SHOPS • EXOTIC UNLOCK ENABLED!" % str(rcfg["label"])
		_seed_status_lbl.add_theme_color_override("font_color", Color("#FAD987"))
	elif _is_custom_seeded():
		_seed_status_lbl.text = "CUSTOM SEEDED RUN — TROPHIES, CRAPS UNLOCKS & STICKERS DISABLED"
		_seed_status_lbl.add_theme_color_override("font_color", UITheme.OXBLOOD)
	else:
		_seed_status_lbl.text = "RANDOM UNSEEDED RUN — TROPHIES, CRAPS UNLOCKS & STICKERS ENABLED"
		_seed_status_lbl.add_theme_color_override("font_color", Color("#6CE6AC"))


func show_screen(which: String) -> void:
	HoverTooltip.hide_tip()
	_screen_home.visible = (which == "HOME")
	_screen_play.visible = (which == "PLAY")
	_screen_die.visible = (which == "DIE")
	_screen_craps.visible = (which == "CRAPS")
	set_process(visible and which == "HOME")
	if which == "PLAY" or _dirty_refresh:
		_refresh_play_choice()
	if which == "DIE":
		_refresh_die_select()
		_apply_responsive_layout()
	elif which == "CRAPS":
		_assign_fresh_random_seed()
		_refresh_craps_select()
		_apply_responsive_layout()
	elif which == "PLAY" or which == "HOME":
		_apply_responsive_layout()
	_dirty_refresh = false
	if visible:
		AudioEngine.set_music_state("MENU" if which == "HOME" else "MENU_SETUP")


func _process(delta: float) -> void:
	_t += delta
	if _title_lbl:
		_title_lbl.rotation = sin(_t * 1.3) * 0.014


func _build_ui() -> void:
	_bg_mat = ShaderMaterial.new()
	_bg_mat.shader = BACKDROP_SHADER
	_bg_mat.set_shader_parameter("mode_a", GameData.SHADER_CRT)
	_bg_mat.set_shader_parameter("mode_b", GameData.SHADER_STARS)
	_bg_mat.set_shader_parameter("mode_mix", 0.35)
	_bg_mat.set_shader_parameter("base_color", Color("#1C5840"))
	_bg_mat.set_shader_parameter("dark_color", Color("#0D2B1F"))
	_bg_mat.set_shader_parameter("accent_color", UITheme.BRASS)
	_bg_mat.set_shader_parameter("neon_color", Color("#4FE3FF"))
	_bg_layer = UITheme.make_backdrop_layer(_bg_mat, Color("#123626"))
	add_child(_bg_layer["root"])
	sync_backdrop_state()

	_build_home_screen()
	_build_play_choice_screen()
	_build_die_select_screen()
	_build_craps_select_screen()


# ==============================================================================
# SCREEN 0: HOME PAGE — ONLY 3 OPTIONS (PLAY, OPTIONS, CATALOGUE)
# ==============================================================================
func _build_home_screen() -> void:
	_screen_home = CenterContainer.new()
	_screen_home.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(_screen_home)

	_home_v = VBoxContainer.new()
	_home_v.alignment = BoxContainer.ALIGNMENT_CENTER
	_home_v.add_theme_constant_override("separation", 26)
	_screen_home.add_child(_home_v)

	# Iconic Hero Marquee + Clickable Boxcars 6-6 Dice!
	_home_title_row = HBoxContainer.new()
	_home_title_row.alignment = BoxContainer.ALIGNMENT_CENTER
	_home_title_row.add_theme_constant_override("separation", 30)
	_home_v.add_child(_home_title_row)

	_hero_die_l = DiceNode.new()
	_hero_die_l.configure(false, false, "ivory")
	_hero_die_l.set_face(6)
	_hero_die_l.die_clicked.connect(func(_s: int) -> void:
		AudioEngine.play_roll_throw(); _hero_die_l.roll_to(randi_range(1, 6), 0.0, 0.50)
	)
	_home_title_row.add_child(_hero_die_l)

	_home_brand_plate = PanelContainer.new()
	_home_brand_plate.add_theme_stylebox_override("panel", UITheme.make_panel(
		UITheme.WOOD_DARK, UITheme.BRASS, 8, 4, 46, 20, 8
	))
	_home_title_row.add_child(_home_brand_plate)

	var bv := VBoxContainer.new()
	bv.alignment = BoxContainer.ALIGNMENT_CENTER
	bv.add_theme_constant_override("separation", 6)
	_home_brand_plate.add_child(bv)
	bv.add_child(UITheme.make_label("VERSION %s • 10 PASSES • 21 BOSSES • 15 DICE" % GameData.VERSION, 12, Color("#4FE3FF"), HORIZONTAL_ALIGNMENT_CENTER, 2))
	_title_lbl = UITheme.make_label("BOXCARS", 64, UITheme.BRASS_HI, HORIZONTAL_ALIGNMENT_CENTER, 4)
	_title_lbl.resized.connect(func() -> void: _title_lbl.pivot_offset = _title_lbl.size * 0.5)
	bv.add_child(_title_lbl)
	bv.add_child(UITheme.make_label("ROGUELIKE DICE-GAMBLING ENGINE BUILDER", 16, Color("#EFE7D4"), HORIZONTAL_ALIGNMENT_CENTER, 2))

	_hero_die_r = DiceNode.new()
	_hero_die_r.configure(false, false, "eclipse")
	_hero_die_r.set_face(6)
	_hero_die_r.die_clicked.connect(func(_s: int) -> void:
		AudioEngine.play_roll_throw(); _hero_die_r.roll_to(randi_range(1, 6), 0.0, 0.50)
	)
	_home_title_row.add_child(_hero_die_r)

	# ONLY 3 BIG MAIN BUTTONS: PLAY, OPTIONS, CATALOGUE
	var btn_box := CenterContainer.new()
	_home_v.add_child(btn_box)
	_home_btn_panel = PanelContainer.new()
	_home_btn_panel.custom_minimum_size = Vector2(420, 0)
	_home_btn_panel.add_theme_stylebox_override("panel", UITheme.make_panel(
		UITheme.WOOD_DARK, UITheme.BRASS_DARK, 6, 4, 24, 20, 7
	))
	btn_box.add_child(_home_btn_panel)

	_home_btn_v = VBoxContainer.new()
	_home_btn_v.add_theme_constant_override("separation", 14)
	_home_btn_panel.add_child(_home_btn_v)

	_play_btn = Button.new()
	_play_btn.text = "PLAY ▶"
	_play_btn.custom_minimum_size = Vector2(360, 62)
	UITheme.style_button(_play_btn, UITheme.BRASS, UITheme.BRASS_HI, UITheme.INK, 6, 24, 20, 12)
	_play_btn.pressed.connect(func() -> void:
		AudioEngine.play_ui_click()
		show_screen("PLAY")
	)
	_home_btn_v.add_child(_play_btn)

	_opt_btn = Button.new()
	_opt_btn.text = "OPTIONS"
	_opt_btn.custom_minimum_size = Vector2(360, 56)
	UITheme.style_button(_opt_btn, UITheme.TEAL, Color("#6AD7E8"), Color("#FAF4E6"), 5, 24, 20, 10)
	_opt_btn.pressed.connect(func() -> void:
		AudioEngine.play_ui_click()
		open_options_requested.emit()
	)
	_home_btn_v.add_child(_opt_btn)

	_cat_btn = Button.new()
	_cat_btn.text = "CATALOGUE"
	_cat_btn.custom_minimum_size = Vector2(360, 56)
	UITheme.style_button(_cat_btn, UITheme.PLUM, Color("#C49BFF"), Color("#FAF4E6"), 5, 24, 20, 10)
	_cat_btn.pressed.connect(func() -> void:
		AudioEngine.play_ui_click()
		open_catalogue_requested.emit()
	)
	_home_btn_v.add_child(_cat_btn)

	_home_v.add_child(UITheme.make_label("CREATED BY AZHAN BHATT • PUBLISHED BY GARVOCK STUDIOS", 12, Color("#B8A99A"), HORIZONTAL_ALIGNMENT_CENTER, 1))


# ==============================================================================
# SCREEN 1: PLAY — 2 OPTIONS (PLAY NEW RUN | CONTINUE LAST SAVED RUN)
# ==============================================================================
func _build_play_choice_screen() -> void:
	_screen_play = CenterContainer.new()
	_screen_play.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_screen_play.visible = false
	add_child(_screen_play)

	_play_panel = PanelContainer.new()
	_play_panel.custom_minimum_size = Vector2(760, 420)
	_play_panel.add_theme_stylebox_override("panel", UITheme.make_panel(
		UITheme.WOOD_DARK, UITheme.BRASS, 6, 4, 22, 16, 8
	))
	_screen_play.add_child(_play_panel)

	_play_v = VBoxContainer.new()
	_play_v.alignment = BoxContainer.ALIGNMENT_CENTER
	_play_v.add_theme_constant_override("separation", 18)
	_play_panel.add_child(_play_v)

	_play_v.add_child(UITheme.make_label("STEP UP TO THE FELT", 32, UITheme.BRASS_HI, HORIZONTAL_ALIGNMENT_CENTER, 3))
	_play_v.add_child(UITheme.make_label("START A FRESH SEEDED RUN OR RESUME WHERE YOU LEFT OFF", 12, Color("#4FE3FF"), HORIZONTAL_ALIGNMENT_CENTER, 1))

	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 18)
	_play_v.add_child(row)

	# Card 1: PLAY NEW RUN
	_play_new_card = PanelContainer.new()
	_play_new_card.custom_minimum_size = Vector2(330, 210)
	_play_new_card.add_theme_stylebox_override("panel", UITheme.make_card_stock(Color("#1A2D26"), UITheme.BRASS, 16, 14))
	row.add_child(_play_new_card)
	var nv := VBoxContainer.new()
	nv.alignment = BoxContainer.ALIGNMENT_CENTER
	nv.add_theme_constant_override("separation", 10)
	_play_new_card.add_child(nv)
	nv.add_child(UITheme.make_label("PLAY NEW RUN", 24, UITheme.BRASS_HI, HORIZONTAL_ALIGNMENT_CENTER, 2))
	var ndesc := UITheme.make_label("Choose one of 15 Starter Dice and climb the 10-Craps Escalator.", 12, Color("#E3D8C5"), HORIZONTAL_ALIGNMENT_CENTER, 1)
	ndesc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	nv.add_child(ndesc)
	var new_btn := Button.new()
	new_btn.text = "CHOOSE DIE ▶"
	UITheme.style_button(new_btn, UITheme.BRASS, UITheme.BRASS_HI, UITheme.INK, 5, 16, 18, 10)
	new_btn.pressed.connect(func() -> void:
		AudioEngine.play_ui_click()
		show_screen("DIE")
	)
	nv.add_child(new_btn)

	# Card 2: CONTINUE LAST SAVED RUN
	_play_cont_card = PanelContainer.new()
	_play_cont_card.custom_minimum_size = Vector2(330, 210)
	_play_cont_card.add_theme_stylebox_override("panel", UITheme.make_card_stock(Color("#1E2036"), Color("#4FE3FF"), 16, 14))
	row.add_child(_play_cont_card)
	var cv := VBoxContainer.new()
	cv.alignment = BoxContainer.ALIGNMENT_CENTER
	cv.add_theme_constant_override("separation", 10)
	_play_cont_card.add_child(cv)
	cv.add_child(UITheme.make_label("CONTINUE RUN", 24, Color("#4FE3FF"), HORIZONTAL_ALIGNMENT_CENTER, 2))
	_continue_sub_lbl = UITheme.make_label("No active saved run found.", 12, UITheme.TEXT_MUTED, HORIZONTAL_ALIGNMENT_CENTER, 1)
	_continue_sub_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	cv.add_child(_continue_sub_lbl)
	_continue_btn = Button.new()
	_continue_btn.text = "RESUME SAVED RUN ▶"
	UITheme.style_button(_continue_btn, UITheme.TEAL, Color("#6AD7E8"), Color("#FAF4E6"), 5, 16, 18, 10)
	_continue_btn.pressed.connect(func() -> void:
		if not SaveManager.has_saved_run(): return
		AudioEngine.play_ui_click()
		continue_run_requested.emit()
	)
	cv.add_child(_continue_btn)

	var back_wrap := CenterContainer.new()
	_play_v.add_child(back_wrap)
	var back_btn := Button.new()
	back_btn.text = "< BACK TO HOME"
	UITheme.style_button(back_btn, UITheme.WOOD_MID, UITheme.BRASS_DARK, Color("#FAF4E6"), 4, 16, 20, 8)
	back_btn.pressed.connect(func() -> void:
		AudioEngine.play_ui_click()
		show_screen("HOME")
	)
	back_wrap.add_child(back_btn)


func _refresh_play_choice() -> void:
	if _continue_btn == null: return
	var has_save := SaveManager.has_saved_run()
	_continue_btn.disabled = not has_save
	if has_save:
		var sr: Dictionary = SaveManager.saved_run
		var die_nm := str(GameData.get_starter_die(str(sr.get("starter_die_id", "ivory"))).get("name", "IVORY DIE"))
		var craps_nm := str(GameData.get_craps(str(sr.get("craps_id", "ivory_craps"))).get("short", "IVORY"))
		_continue_sub_lbl.text = "%s • %s CRAPS\nPass %d (%s) • %s" % [
			die_nm, craps_nm, int(sr.get("current_passe", 1)),
			str(sr.get("passe_phase", "STANDARD")), str(sr.get("balance_str", "$0"))
		]
		_continue_sub_lbl.add_theme_color_override("font_color", Color("#FAF4E6"))
	else:
		_continue_sub_lbl.text = "No active run saved.\nStart a new run to begin!"
		_continue_sub_lbl.add_theme_color_override("font_color", UITheme.TEXT_MUTED)


# ==============================================================================
# SCREEN 2: SELECT STARTER DIE (15 Dice Grid + Details)
# ==============================================================================
func _build_die_select_screen() -> void:
	_screen_die = CenterContainer.new()
	_screen_die.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_screen_die.visible = false
	add_child(_screen_die)

	_die_panel = PanelContainer.new()
	_die_panel.custom_minimum_size = Vector2(1020, 680)
	_die_panel.add_theme_stylebox_override("panel", UITheme.make_panel(
		UITheme.WOOD_DARK, UITheme.BRASS, 6, 4, 18, 12, 8
	))
	_screen_die.add_child(_die_panel)

	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 8)
	_die_panel.add_child(v)

	v.add_child(UITheme.make_label("STEP 1 OF 2 // SELECT YOUR STARTER DIE", 24, UITheme.BRASS_HI, HORIZONTAL_ALIGNMENT_CENTER, 2))

	var grid_well := PanelContainer.new()
	grid_well.size_flags_vertical = Control.SIZE_EXPAND_FILL
	grid_well.add_theme_stylebox_override("panel", UITheme.make_well(UITheme.WELL_DARK, UITheme.BRASS_DARK, 10, 8))
	v.add_child(grid_well)

	var die_scroll := ScrollContainer.new()
	die_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	die_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	die_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	grid_well.add_child(die_scroll)

	var gc := CenterContainer.new()
	gc.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	gc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	die_scroll.add_child(gc)
	_die_grid = GridContainer.new()
	_die_grid.columns = 5
	_die_grid.add_theme_constant_override("h_separation", 10)
	_die_grid.add_theme_constant_override("v_separation", 8)
	gc.add_child(_die_grid)

	# Selected Die Detail Bar
	_die_det_well = PanelContainer.new()
	_die_det_well.custom_minimum_size = Vector2(0, 120)
	_die_det_well.add_theme_stylebox_override("panel", UITheme.make_card_stock(Color("#241A16"), UITheme.BRASS, 12, 8))
	v.add_child(_die_det_well)

	var dh := HBoxContainer.new()
	dh.add_theme_constant_override("separation", 14)
	_die_det_well.add_child(dh)

	_die_aw = PanelContainer.new()
	_die_aw.custom_minimum_size = Vector2(88, 88)
	_die_aw.add_theme_stylebox_override("panel", UITheme.make_well(UITheme.WELL_DARK, UITheme.BRASS_DARK, 4, 4))
	dh.add_child(_die_aw)
	_die_detail_art = GlyphArt.new()
	_die_detail_art.custom_minimum_size = Vector2(76, 76)
	_die_aw.add_child(_die_detail_art)

	var dv := VBoxContainer.new()
	dv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	dv.alignment = BoxContainer.ALIGNMENT_CENTER
	dv.add_theme_constant_override("separation", 4)
	dh.add_child(dv)
	_die_detail_name = UITheme.make_label("IVORY DIE", 24, UITheme.BRASS_HI, HORIZONTAL_ALIGNMENT_LEFT, 2)
	dv.add_child(_die_detail_name)
	_die_detail_upside = UITheme.make_label("", 12, Color("#6CE6AC"), HORIZONTAL_ALIGNMENT_LEFT, 1)
	_die_detail_upside.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	dv.add_child(_die_detail_upside)
	_die_detail_drawback = UITheme.make_label("", 12, Color("#F5A5A5"), HORIZONTAL_ALIGNMENT_LEFT, 1)
	_die_detail_drawback.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	dv.add_child(_die_detail_drawback)
	_die_detail_unlock = UITheme.make_label("", 12, Color("#4FE3FF"), HORIZONTAL_ALIGNMENT_LEFT, 1)
	dv.add_child(_die_detail_unlock)

	var foot := HBoxContainer.new()
	v.add_child(foot)
	var back_btn := Button.new()
	back_btn.text = "< BACK"
	UITheme.style_button(back_btn, UITheme.WOOD_MID, UITheme.BRASS_DARK, Color("#FAF4E6"), 5, 16, 20, 9)
	back_btn.pressed.connect(func() -> void: AudioEngine.play_ui_click(); show_screen("PLAY"))
	foot.add_child(back_btn)

	var sp := Control.new(); sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL; foot.add_child(sp)

	_die_next_btn = Button.new()
	_die_next_btn.text = "NEXT: SELECT CRAPS ▶"
	UITheme.style_button(_die_next_btn, UITheme.BRASS, UITheme.BRASS_HI, UITheme.INK, 5, 16, 24, 9)
	_die_next_btn.pressed.connect(func() -> void:
		var did := str(GameData.STARTER_DICE[_selected_die_idx]["id"])
		if not SaveManager.is_die_unlocked(did): return
		AudioEngine.play_ui_click()
		show_screen("CRAPS")
	)
	foot.add_child(_die_next_btn)


func _ensure_die_buttons() -> void:
	if not _die_btn_refs.is_empty():
		return
	for i in range(GameData.STARTER_DICE.size()):
		var ddef: Dictionary = GameData.STARTER_DICE[i]
		var did: String = str(ddef["id"])
		var btn := Button.new()
		btn.custom_minimum_size = Vector2(174, 108)
		var cap_idx := i
		btn.pressed.connect(func() -> void:
			AudioEngine.play_chip(2)
			_selected_die_idx = cap_idx
			_refresh_die_select()
		)
		var bv := VBoxContainer.new()
		bv.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		bv.alignment = BoxContainer.ALIGNMENT_CENTER
		bv.add_theme_constant_override("separation", 3)
		bv.mouse_filter = Control.MOUSE_FILTER_IGNORE
		btn.add_child(bv)

		var ac := CenterContainer.new(); ac.mouse_filter = Control.MOUSE_FILTER_IGNORE; bv.add_child(ac)
		var art := GlyphArt.new()
		art.custom_minimum_size = Vector2(54, 54)
		art.setup("starter_die", did)
		ac.add_child(art)

		var name_lbl := UITheme.make_label(str(ddef["name"]).replace(" DIE", ""), 12, ddef["accent"], HORIZONTAL_ALIGNMENT_CENTER, 1)
		bv.add_child(name_lbl)
		var stat_lbl := UITheme.make_label("LOCKED", 12, UITheme.TEXT_MUTED, HORIZONTAL_ALIGNMENT_CENTER, 1)
		bv.add_child(stat_lbl)
		_die_grid.add_child(btn)
		_die_btn_refs.append({"btn": btn, "art": art, "name": name_lbl, "stat": stat_lbl})


func _refresh_die_select() -> void:
	if _die_grid == null: return
	_ensure_die_buttons()

	for i in range(GameData.STARTER_DICE.size()):
		var ddef: Dictionary = GameData.STARTER_DICE[i]
		var did: String = str(ddef["id"])
		var unlocked := SaveManager.is_die_unlocked(did)
		var selected := (i == _selected_die_idx)
		var clears := SaveManager.get_die_craps_clears(did).size()
		var ref: Dictionary = _die_btn_refs[i]
		var btn: Button = ref["btn"]
		var art: GlyphArt = ref["art"]
		var name_lbl: Label = ref["name"]
		var stat_lbl: Label = ref["stat"]

		var bg := Color("#2B231A") if selected else (Color("#1B2126") if unlocked else Color("#161212"))
		var brd: Color = UITheme.BRASS_HI if selected else (ddef["accent"] if unlocked else Color("#3D3028"))
		UITheme.style_button(btn, bg, brd, Color("#FAF4E6"), 4, 12, 6, 6)
		art.modulate = Color.WHITE if unlocked else Color(0.28, 0.28, 0.30, 0.8)
		name_lbl.add_theme_color_override("font_color", ddef["accent"] if unlocked else UITheme.TEXT_MUTED)
		stat_lbl.text = ("%d/10 CRAPS" % clears) if unlocked else "LOCKED"
		stat_lbl.add_theme_color_override("font_color", Color("#6CE6AC") if clears > 0 else UITheme.TEXT_MUTED)

	var sel: Dictionary = GameData.STARTER_DICE[_selected_die_idx]
	var s_id: String = str(sel["id"])
	var s_unlocked := SaveManager.is_die_unlocked(s_id)
	_die_detail_art.setup("starter_die", s_id)
	_die_detail_art.modulate = Color.WHITE if s_unlocked else Color(0.3, 0.3, 0.33, 0.85)
	_die_detail_name.text = "%d/15 • %s%s" % [_selected_die_idx + 1, str(sel["name"]), "" if s_unlocked else " [LOCKED]"]
	_die_detail_name.add_theme_color_override("font_color", sel["accent"] if s_unlocked else UITheme.TEXT_MUTED)
	_die_detail_upside.text = "UPSIDE: " + str(sel["upside"])
	_die_detail_drawback.text = "DRAWBACK: " + str(sel["drawback"])
	if s_unlocked:
		_die_detail_unlock.text = "UNLOCKED • %d/10 Craps Cleared with this Die" % SaveManager.get_die_craps_clears(s_id).size()
		_die_detail_unlock.add_theme_color_override("font_color", Color("#4FE3FF"))
	else:
		_die_detail_unlock.text = SaveManager.get_die_unlock_hint(s_id)
		_die_detail_unlock.add_theme_color_override("font_color", UITheme.OXBLOOD)

	_die_next_btn.disabled = not s_unlocked
	_die_next_btn.text = "NEXT: SELECT CRAPS ▶" if s_unlocked else "DIE LOCKED"


# ==============================================================================
# SCREEN 3: SELECT CRAPS (10 Escalator Stakes + Chaos Mode + Run Seed)
# ==============================================================================
func _build_craps_select_screen() -> void:
	_screen_craps = CenterContainer.new()
	_screen_craps.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_screen_craps.visible = false
	add_child(_screen_craps)

	_craps_panel = PanelContainer.new()
	_craps_panel.custom_minimum_size = Vector2(1020, 680)
	_craps_panel.add_theme_stylebox_override("panel", UITheme.make_panel(
		UITheme.WOOD_DARK, UITheme.BRASS, 6, 4, 18, 12, 8
	))
	_screen_craps.add_child(_craps_panel)

	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 8)
	_craps_panel.add_child(v)

	v.add_child(UITheme.make_label("STEP 2 OF 2 // SELECT CRAPS DIFFICULTY (ESCALATOR)", 24, UITheme.BRASS_HI, HORIZONTAL_ALIGNMENT_CENTER, 2))

	# 10 Escalator Craps Grid (2 rows x 5 cols)
	var list_well := PanelContainer.new()
	list_well.add_theme_stylebox_override("panel", UITheme.make_well(UITheme.WELL_DARK, UITheme.BRASS_DARK, 12, 10))
	v.add_child(list_well)
	var lc := CenterContainer.new()
	list_well.add_child(lc)
	_craps_list_box = GridContainer.new()
	_craps_list_box.columns = 5
	_craps_list_box.add_theme_constant_override("h_separation", 10)
	_craps_list_box.add_theme_constant_override("v_separation", 8)
	lc.add_child(_craps_list_box)

	# Active Cumulative Stipulations Readout
	var stip_well := PanelContainer.new()
	stip_well.size_flags_vertical = Control.SIZE_EXPAND_FILL
	stip_well.add_theme_stylebox_override("panel", UITheme.make_card_stock(Color("#201816"), UITheme.BRASS, 16, 12))
	v.add_child(stip_well)

	var sv := VBoxContainer.new()
	sv.add_theme_constant_override("separation", 6)
	stip_well.add_child(sv)

	_craps_title_lbl = UITheme.make_label("IVORY CRAPS", 24, UITheme.BRASS_HI, HORIZONTAL_ALIGNMENT_LEFT, 2)
	sv.add_child(_craps_title_lbl)

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	sv.add_child(scroll)

	_craps_stips_lbl = UITheme.make_label("", 12, Color("#E3D8C5"), HORIZONTAL_ALIGNMENT_LEFT, 1)
	_craps_stips_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_craps_stips_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(_craps_stips_lbl)

	_craps_unlock_lbl = UITheme.make_label("", 12, Color("#6CE6AC"), HORIZONTAL_ALIGNMENT_LEFT, 1)
	sv.add_child(_craps_unlock_lbl)

	# Seed + Chaos Mode Bar
	var opt_row := HBoxContainer.new()
	opt_row.alignment = BoxContainer.ALIGNMENT_CENTER
	opt_row.add_theme_constant_override("separation", 14)
	v.add_child(opt_row)

	opt_row.add_child(UITheme.make_label("SEED:", 16, UITheme.BRASS_HI, HORIZONTAL_ALIGNMENT_LEFT, 2))
	_seed_input = LineEdit.new()
	_seed_input.custom_minimum_size = Vector2(268, 36)
	_seed_input.max_length = 32
	_auto_generated_seed = GameState.generate_random_seed()
	_seed_input.text = _auto_generated_seed
	_seed_input.alignment = HORIZONTAL_ALIGNMENT_CENTER
	_seed_input.add_theme_font_override("font", UITheme.PIXEL_FONT)
	_seed_input.add_theme_font_size_override("font_size", 16)
	_seed_input.add_theme_color_override("font_color", Color("#FAF4E6"))
	_seed_input.add_theme_stylebox_override("normal", UITheme.make_well(UITheme.WELL_DARK, UITheme.BRASS_DARK, 8, 4))
	_seed_input.text_changed.connect(func(_t: String) -> void: _sync_seed_status())
	opt_row.add_child(_seed_input)

	var rnd_btn := Button.new()
	rnd_btn.text = "NEW SEED"
	UITheme.style_button(rnd_btn, UITheme.TEAL, Color("#6AD7E8"), Color("#FAF4E6"), 4, 12, 12, 8)
	rnd_btn.pressed.connect(func() -> void: AudioEngine.play_chip(2); _assign_fresh_random_seed())
	opt_row.add_child(rnd_btn)

	_chaos_btn = Button.new()
	_chaos_btn.text = "CHAOS MODE: OFF"
	_chaos_btn.pressed.connect(func() -> void:
		AudioEngine.play_chip(3)
		_chaos_enabled = not _chaos_enabled
		_refresh_craps_select()
	)
	opt_row.add_child(_chaos_btn)

	_seed_status_lbl = UITheme.make_label("RANDOM UNSEEDED RUN — TROPHIES, CRAPS UNLOCKS & STICKERS ENABLED", 12, Color("#6CE6AC"), HORIZONTAL_ALIGNMENT_CENTER, 1)
	v.add_child(_seed_status_lbl)

	# Footer
	var foot := HBoxContainer.new()
	v.add_child(foot)
	var back_btn := Button.new()
	back_btn.text = "< CHANGE DIE"
	UITheme.style_button(back_btn, UITheme.WOOD_MID, UITheme.BRASS_DARK, Color("#FAF4E6"), 5, 16, 20, 9)
	back_btn.pressed.connect(func() -> void: AudioEngine.play_ui_click(); show_screen("DIE"))
	foot.add_child(back_btn)

	var sp := Control.new(); sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL; foot.add_child(sp)

	_start_run_btn = Button.new()
	_start_run_btn.text = "START BOXCARS RUN ▶"
	UITheme.style_button(_start_run_btn, UITheme.JADE, Color("#6CE6AC"), Color("#FAF4E6"), 6, 16, 26, 10)
	_start_run_btn.pressed.connect(func() -> void:
		var cid := str(GameData.CRAPS_STAKES[_selected_craps_idx]["id"])
		var did := str(GameData.STARTER_DICE[_selected_die_idx]["id"])
		if not SaveManager.is_craps_unlocked(cid, did): return
		AudioEngine.play_god_slayer()
		start_game_requested.emit(cid, _seed_input.text.strip_edges(), did, _chaos_enabled, _is_custom_seeded())
	)
	foot.add_child(_start_run_btn)


func _ensure_craps_buttons() -> void:
	if not _craps_btn_refs.is_empty():
		return
	for i in range(GameData.CRAPS_STAKES.size()):
		var btn := Button.new()
		btn.custom_minimum_size = Vector2(178, 60)
		var cap_i := i
		btn.pressed.connect(func() -> void:
			AudioEngine.play_chip(2)
			_selected_craps_idx = cap_i
			_refresh_craps_select()
		)
		_craps_list_box.add_child(btn)
		_craps_btn_refs.append(btn)


func _refresh_craps_select() -> void:
	if _craps_list_box == null: return
	_ensure_craps_buttons()
	var did := str(GameData.STARTER_DICE[_selected_die_idx]["id"])

	for i in range(GameData.CRAPS_STAKES.size()):
		var cdef: Dictionary = GameData.CRAPS_STAKES[i]
		var cid: String = str(cdef["id"])
		var unlocked := SaveManager.is_craps_unlocked(cid, did)
		var cleared_this := SaveManager.is_die_cleared_craps(did, cid)
		var selected := (i == _selected_craps_idx)

		var btn: Button = _craps_btn_refs[i]
		var bg := Color("#2B231A") if selected else (Color("#1B2D26") if cleared_this else (Color("#1B1E24") if unlocked else Color("#151212")))
		var brd: Color = UITheme.BRASS_HI if selected else (cdef["accent"] if unlocked else Color("#3D3028"))
		UITheme.style_button(btn, bg, brd, cdef["accent"] if unlocked else UITheme.TEXT_MUTED, 4, 12, 8, 6)
		btn.text = "%d. %s%s" % [i + 1, str(cdef["short"]), " ★" if cleared_this else ("" if unlocked else " [X]")]

	var sel: Dictionary = GameData.CRAPS_STAKES[_selected_craps_idx]
	var s_cid: String = str(sel["id"])
	var s_unlocked := SaveManager.is_craps_unlocked(s_cid, did)
	_craps_title_lbl.text = "%d/10 • %s%s" % [_selected_craps_idx + 1, str(sel["name"]), " + CHAOS MODE" if _chaos_enabled else ""]
	_craps_title_lbl.add_theme_color_override("font_color", sel["accent"] if s_unlocked else UITheme.TEXT_MUTED)

	# Show EVERY cumulative Escalator stipulation stacked from Craps 1 up to selected Craps!
	var lines: Array[String] = []
	for j in range(_selected_craps_idx + 1):
		var step: Dictionary = GameData.CRAPS_STAKES[j]
		lines.append("• [%s] %s" % [str(step["short"]), str(step["stipulation"])])
	if _chaos_enabled:
		lines.append("• [CHAOS] Randomizes Boss pools, shop price swings (-50% to +50%), payout swings (0.5x-1.5x), & shuffles Right Dock each round!")
	_craps_stips_lbl.text = "\n".join(lines)

	if not s_unlocked:
		var prev_c: Dictionary = GameData.CRAPS_STAKES[_selected_craps_idx - 1]
		_craps_unlock_lbl.text = "LOCKED: Clear Pass 10 on %s first to unlock this Escalator tier." % str(prev_c["name"])
		_craps_unlock_lbl.add_theme_color_override("font_color", UITheme.OXBLOOD)
	else:
		var reward_die := str(sel.get("unlocks_die", ""))
		if not reward_die.is_empty():
			var rd := GameData.get_starter_die(reward_die)
			_craps_unlock_lbl.text = "REWARD: Clearing Pass 10 unlocks %s + next Craps!" % str(rd["name"])
		else:
			_craps_unlock_lbl.text = "REWARD: Clearing Pass 10 unlocks the Terracotta Craps Escalator!"
		_craps_unlock_lbl.add_theme_color_override("font_color", Color("#6CE6AC"))

	_chaos_btn.text = "CHAOS MODE: ON!" if _chaos_enabled else "CHAOS MODE: OFF"
	UITheme.style_button(_chaos_btn, Color("#8A1C59") if _chaos_enabled else UITheme.WOOD_MID, Color("#EC4899") if _chaos_enabled else UITheme.BRASS_DARK, Color("#FAF4E6"), 4, 12, 12, 8)

	_start_run_btn.disabled = not s_unlocked
	_start_run_btn.text = "START BOXCARS RUN ▶" if s_unlocked else "CRAPS LOCKED"
