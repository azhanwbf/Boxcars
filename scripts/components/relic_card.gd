class_name RelicCard
extends PanelContainer

# ==============================================================================
# BOXCARS 1.0.0b2 — Tablets, Nordic Runes & 6-Color 64x32 Zodiac Stamps
# Features:
# - Crisp Rarity Glows (Common/Rare/Mythic/Exotic) + 8 Edition shaders
# - Live Mirror Badges (Vedic / Copy targets), Inscribed Runes & Special Actions
# - Fluid drag-and-drop + one-click UP/DN Right Dock reordering
# ==============================================================================

signal sell_requested(item_type: String, item_id: String, uid: int)
signal use_rune_requested(pouch_idx: int)
signal special_action_requested(action: String, uid: int)
signal reorder_requested(from_idx: int, to_idx: int)
signal hovered_item(info: Dictionary)
signal unhovered_item()

const FOIL_SHADER: Shader = preload("res://shaders/card_foil.gdshader")

var item_type: String = "ZODIAC"
var item_id: String = ""
var item_uid: int = -1
var dock_index: int = -1
var dock_total: int = 0
var item_level: int = 1
var item_edition: String = ""
var item_rune: String = ""
var rune_pouch_idx: int = -1
var is_leased: bool = false
var is_disabled: bool = false
var rarity_tier: int = 0
var evolution_tier: int = 0
var edition_mode: int = 0
var _zodiac_entry_cache: Dictionary = {}

var _mat: ShaderMaterial
var _hovered: bool = false
var _tilt: Vector2 = Vector2.ZERO
var _tilt_vel: Vector2 = Vector2.ZERO
var _hover_amt: float = 0.0
var _trigger_flash: float = 0.0
var _pop_scale: float = 1.0
var _pop_vel: float = 0.0
var _rot_val: float = 0.0
var _rot_vel: float = 0.0
var _sway_phase: float = 0.0

var _art: GlyphArt
var _title_lbl: Label
var _sub_lbl: Label
var _badge_lbl: Label
var _action_btn: Button
var _up_btn: Button
var _dn_btn: Button
var _sell_armed: bool = false
var _sell_arm_token: int = 0
var _action_default_text: String = "SELL"
var _action_is_shani_clone: bool = false


func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_sync_material_state()
	mouse_filter = Control.MOUSE_FILTER_STOP
	mouse_entered.connect(_on_enter)
	mouse_exited.connect(_on_exit)
	gui_input.connect(_on_card_gui_input)
	resized.connect(_sync_shader_size)
	set_process(false)
	call_deferred("_sync_shader_size")


func _has_static_fx() -> bool:
	return rarity_tier > 0 or evolution_tier > 0 or edition_mode > 0


func _ensure_shader_mat() -> void:
	if _mat == null:
		_mat = ShaderMaterial.new()
		_mat.shader = FOIL_SHADER
	_mat.set_shader_parameter("rarity_tier", rarity_tier)
	_mat.set_shader_parameter("evolution_tier", evolution_tier)
	_mat.set_shader_parameter("edition_mode", edition_mode)
	if size.x > 1.0 and size.y > 1.0:
		_mat.set_shader_parameter("rect_size", size)
	material = _mat


func _sync_material_state() -> void:
	if _has_static_fx() or _hovered or _trigger_flash > 0.001 or _hover_amt > 0.001:
		_ensure_shader_mat()
	else:
		material = null


func _sync_shader_size() -> void:
	pivot_offset = size * 0.5
	if _mat and material == _mat:
		_mat.set_shader_parameter("rect_size", size)


static func edition_to_shader_mode(ed: String) -> int:
	match ed:
		"bronze": return 1
		"silver": return 2
		"prismatic": return 3
		"rune": return 4
		"reverse": return 5
		"gold": return 6
		"astral", "eternal": return 7
		"shadow": return 8
		_: return 0


func setup_tablet_dock(tablet_entry: Dictionary) -> void:
	item_type = "TABLET"
	item_id = tablet_entry["id"]
	item_uid = -1
	dock_index = -1
	rune_pouch_idx = -1
	item_level = int(tablet_entry["level"])
	item_edition = str(tablet_entry.get("edition", ""))
	item_rune = str(tablet_entry.get("rune", ""))
	is_leased = false
	is_disabled = false
	rarity_tier = 0
	edition_mode = edition_to_shader_mode(item_edition)
	evolution_tier = 2 if item_level >= 20 else (1 if item_level >= 10 else 0)

	var tdef := GameData.get_tablet(item_id)
	var ed_def := GameData.get_edition(item_edition)
	var pair: Array = tdef.get("pair", [1, 1])

	var slab_bg := Color("#231814")
	var slab_border := UITheme.BRASS_DARK
	if evolution_tier == 1:
		slab_bg = Color("#1A3338"); slab_border = Color("#4FE3FF")
	elif evolution_tier >= 2:
		slab_bg = Color("#2C1F3D"); slab_border = UITheme.BRASS_HI
	if not ed_def.is_empty():
		slab_border = ed_def.get("color", slab_border)

	var compact := MobileUI.is_touch_mode()
	var sq := 80 if compact else 90
	var art_px := 52 if compact else 64
	add_theme_stylebox_override("panel", UITheme.make_card_stock(slab_bg, slab_border, 2, 2))
	custom_minimum_size = Vector2(sq, sq)
	size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	size_flags_vertical = Control.SIZE_SHRINK_CENTER

	_clear_children()
	var inner := Control.new()
	inner.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	inner.size_flags_vertical = Control.SIZE_EXPAND_FILL
	inner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(inner)

	# Crisp 32x32 square carved Tablet tile centered at exact 2x pixel scale (64x64)!
	var art_center := CenterContainer.new()
	art_center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	art_center.offset_top = 4
	art_center.offset_bottom = -14
	art_center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	inner.add_child(art_center)

	_art = GlyphArt.new()
	_art.custom_minimum_size = Vector2(art_px, art_px)
	_art.setup("phoenician", tdef.get("glyph", "aleph"), Color("#4FE3FF") if evolution_tier >= 1 else UITheme.BRASS_HI, UITheme.BRASS, false)
	art_center.add_child(_art)

	# Top micro-corner badges (edition/pair left, LV right)
	var top_bar := HBoxContainer.new()
	top_bar.anchor_left = 0.0; top_bar.anchor_right = 1.0; top_bar.anchor_top = 0.0; top_bar.anchor_bottom = 0.0
	top_bar.offset_left = 1; top_bar.offset_right = -1; top_bar.offset_top = 0; top_bar.offset_bottom = 14
	top_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	inner.add_child(top_bar)

	var tl_txt := str(ed_def["short"]) if not ed_def.is_empty() else (("%d-%d" % [pair[0], pair[1]]) if pair.size() == 2 else "ALL")
	var tl_col: Color = ed_def.get("color", Color("#E3D8C5")) if not ed_def.is_empty() else Color("#E3D8C5")
	_title_lbl = UITheme.make_label(tl_txt, 10, tl_col, HORIZONTAL_ALIGNMENT_LEFT, 2)
	_title_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top_bar.add_child(_title_lbl)

	var lv_col: Color = Color("#4FE3FF") if evolution_tier >= 1 else UITheme.BRASS_HI
	_badge_lbl = UITheme.make_label("LV%d" % item_level, 10, lv_col, HORIZONTAL_ALIGNMENT_RIGHT, 2)
	top_bar.add_child(_badge_lbl)

	# Bottom status strip (resting bonus or inscribed Rune) — swaps smoothly to SELL on hover / touch!
	var bonus := GameData.TABLET_MULT_PER_LEVEL * float(item_level)
	var sub_txt := "+%.1fx" % bonus
	if item_rune != "":
		var rdef := GameData.get_rune(item_rune)
		sub_txt = "+%s" % str(rdef.get("name", "RUNE")).substr(0, 5)
	_sub_lbl = UITheme.make_label(sub_txt, 10, Color("#7EE8FA") if item_rune != "" else UITheme.BRASS_HI, HORIZONTAL_ALIGNMENT_CENTER, 2)
	_sub_lbl.anchor_left = 0.0; _sub_lbl.anchor_right = 1.0; _sub_lbl.anchor_top = 1.0; _sub_lbl.anchor_bottom = 1.0
	_sub_lbl.offset_top = -15; _sub_lbl.offset_bottom = 0
	_sub_lbl.visible = not compact
	inner.add_child(_sub_lbl)

	_sell_armed = false
	_sell_arm_token += 1
	_action_is_shani_clone = false
	_action_default_text = "SELL"
	_action_btn = Button.new()
	_action_btn.text = _action_default_text
	_action_btn.visible = compact
	_action_btn.anchor_left = 0.0; _action_btn.anchor_right = 1.0; _action_btn.anchor_top = 1.0; _action_btn.anchor_bottom = 1.0
	_action_btn.offset_top = -18; _action_btn.offset_bottom = 0
	UITheme.style_button(_action_btn, UITheme.OXBLOOD, Color("#FF8A85"), Color("#FAF4E6"), 3, 10, 4, 1)
	_action_btn.mouse_entered.connect(_on_enter)
	_action_btn.mouse_exited.connect(_on_exit)
	_action_btn.pressed.connect(_on_action_btn_pressed)
	inner.add_child(_action_btn)

	_sync_material_state()
	call_deferred("_sync_shader_size")


func setup_rune_dock(rune_entry: Dictionary, pouch_idx: int) -> void:
	item_type = "RUNE"
	item_id = str(rune_entry.get("id", "fehu"))
	item_uid = int(rune_entry.get("uid", -1))
	dock_index = -1
	rune_pouch_idx = pouch_idx
	item_level = 1
	item_edition = str(rune_entry.get("edition", ""))
	item_rune = ""
	is_leased = false
	is_disabled = false

	var rdef := GameData.get_rune(item_id)
	var ed_def := GameData.get_edition(item_edition)
	var rar := str(rdef.get("rarity", "COMMON"))
	rarity_tier = GameData.get_rarity_tier(rar)
	evolution_tier = 2 if rar == "EXOTIC" else 0
	edition_mode = edition_to_shader_mode(item_edition)

	var is_shd := bool(rune_entry.get("shadow", false))
	var accent: Color = ed_def.get("color", GameData.get_rarity_color(rar)) if not ed_def.is_empty() else GameData.get_rarity_color(rar)
	var bg_col := Color("#1B1629") if is_shd else Color("#19202D")
	var compact := MobileUI.is_touch_mode()
	var sq := 80 if compact else 90
	var art_px := 52 if compact else 64
	add_theme_stylebox_override("panel", UITheme.make_card_stock(bg_col, accent, 2, 2))
	custom_minimum_size = Vector2(sq, sq)
	size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	size_flags_vertical = Control.SIZE_SHRINK_CENTER

	_clear_children()
	var inner := Control.new()
	inner.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	inner.size_flags_vertical = Control.SIZE_EXPAND_FILL
	inner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(inner)

	# Crisp 32x32 square Elder Futhark Rune stone centered at exact 2x pixel scale (64x64)!
	var art_center := CenterContainer.new()
	art_center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	art_center.offset_top = 4
	art_center.offset_bottom = -16
	art_center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	inner.add_child(art_center)

	_art = GlyphArt.new()
	_art.custom_minimum_size = Vector2(art_px, art_px)
	_art.setup("rune", item_id, accent, UITheme.BRASS, false, item_edition)
	art_center.add_child(_art)

	# Top micro-corner badges (Aett left, Edition/Shadow right)
	var top_bar := HBoxContainer.new()
	top_bar.anchor_left = 0.0; top_bar.anchor_right = 1.0; top_bar.anchor_top = 0.0; top_bar.anchor_bottom = 0.0
	top_bar.offset_left = 1; top_bar.offset_right = -1; top_bar.offset_top = 0; top_bar.offset_bottom = 14
	top_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	inner.add_child(top_bar)

	var aett := str(rdef.get("aett", "ZODIAC"))
	var aett_short := "ZOD" if aett == "ZODIAC" else ("TAB" if aett == "TABLET" else "DIE")
	_title_lbl = UITheme.make_label(aett_short, 10, Color("#FAF4E6"), HORIZONTAL_ALIGNMENT_LEFT, 2)
	_title_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top_bar.add_child(_title_lbl)

	var ed_short := "SHD" if is_shd else (str(ed_def["short"]) if not ed_def.is_empty() else "")
	_badge_lbl = UITheme.make_label(ed_short, 10, accent, HORIZONTAL_ALIGNMENT_RIGHT, 2)
	top_bar.add_child(_badge_lbl)

	# Compact bottom USE + SELL strip anchored flush to bottom of the square tile
	var btn_row := HBoxContainer.new()
	btn_row.anchor_left = 0.0; btn_row.anchor_right = 1.0; btn_row.anchor_top = 1.0; btn_row.anchor_bottom = 1.0
	btn_row.offset_top = -18; btn_row.offset_bottom = 0
	btn_row.add_theme_constant_override("separation", 3)
	inner.add_child(btn_row)

	var use_btn := Button.new()
	use_btn.text = "USE"
	use_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	UITheme.style_button(use_btn, UITheme.JADE, Color("#6CE6AC"), Color("#FAF4E6"), 3, 10, 3, 1)
	use_btn.mouse_entered.connect(_on_enter)
	use_btn.mouse_exited.connect(_on_exit)
	use_btn.pressed.connect(func() -> void:
		AudioEngine.play_ui_click()
		MobileUI.haptic(14)
		use_rune_requested.emit(rune_pouch_idx)
	)
	btn_row.add_child(use_btn)

	_sell_armed = false
	_sell_arm_token += 1
	_action_is_shani_clone = false
	_action_default_text = "$"
	_action_btn = Button.new()
	_action_btn.text = _action_default_text
	_action_btn.custom_minimum_size = Vector2(26, 0)
	UITheme.style_button(_action_btn, UITheme.OXBLOOD, Color("#FF8A85"), Color("#FAF4E6"), 3, 10, 4, 1)
	_action_btn.mouse_entered.connect(_on_enter)
	_action_btn.mouse_exited.connect(_on_exit)
	_action_btn.pressed.connect(_on_action_btn_pressed)
	btn_row.add_child(_action_btn)

	_sync_material_state()
	call_deferred("_sync_shader_size")


func setup_zodiac_dock(zodiac_entry: Dictionary, idx: int = 0, total: int = 1) -> void:
	item_type = "ZODIAC"
	item_id = zodiac_entry["id"]
	item_uid = int(zodiac_entry.get("uid", -1))
	dock_index = idx
	dock_total = total
	rune_pouch_idx = -1
	item_edition = str(zodiac_entry.get("edition", ""))
	item_rune = str(zodiac_entry.get("rune", ""))
	is_leased = bool(zodiac_entry.get("leased", false))
	is_disabled = GameState._is_slot_disabled(idx)
	_zodiac_entry_cache = zodiac_entry
	var zdef := GameData.get_zodiac(item_id)
	var ed_def := GameData.get_edition(item_edition)
	var double_trig := (GameState._get_slot_trigger_count(idx) >= 2)
	var mirror_target := GameState.get_mirror_target_name(idx)
	var is_exotic := GameData.is_exotic_zodiac(item_id)

	rarity_tier = 0 if is_disabled else GameData.get_rarity_tier(str(zdef.get("rarity", "COMMON")))
	evolution_tier = 2 if (is_exotic and not is_disabled) else 0
	edition_mode = 0 if is_disabled else edition_to_shader_mode(item_edition)

	var bg_col := Color("#3B1B1D") if is_leased else GameData.get_category_card_bg(str(zdef.get("category", "WESTERN")))
	var rar_col := GameData.get_rarity_color(str(zdef.get("rarity", "COMMON")))
	var brd_col: Color = UITheme.OXBLOOD if is_leased else (ed_def.get("color", rar_col) if not ed_def.is_empty() else rar_col)
	if is_disabled:
		bg_col = Color("#1B191B")
		brd_col = Color("#5A5054")

	# Check whether we need a compact bottom bar (Mirror, Inscribed Rune, or Special Action)
	var has_special := false
	if not is_disabled:
		if item_id == "taurus" and GameState.zodiacs.size() > 1: has_special = true
		elif item_id == "rahu" and (zodiac_entry.get("stored", []) as Array).size() < 3 and GameState.zodiacs.size() > 1: has_special = true
		elif item_id == "chicchan" and (not GameState.rune_pouch.is_empty() or not (zodiac_entry.get("stored", []) as Array).is_empty()): has_special = true
		elif item_id == "thoth" and GameState.can_use_thoth_peek(): has_special = true

	var extra_rows := (1 if not mirror_target.is_empty() else 0) + (1 if item_rune != "" else 0) + (1 if has_special else 0)
	var touch := MobileUI.is_touch_mode()
	add_theme_stylebox_override("panel", UITheme.make_card_stock(bg_col, brd_col, 4 if touch else 6, 4 if touch else 5))
	custom_minimum_size = Vector2(176, 64 + extra_rows * 16) if touch else Vector2(208, 78 + extra_rows * 18)

	_clear_children()
	var outer_v := VBoxContainer.new()
	outer_v.add_theme_constant_override("separation", 2 if touch else 3)
	outer_v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(outer_v)

	var hbox := HBoxContainer.new()
	hbox.add_theme_constant_override("separation", 4 if touch else 6)
	hbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	outer_v.add_child(hbox)

	_art = GlyphArt.new()
	_art.custom_minimum_size = Vector2(104, 52) if touch else Vector2(128, 64)
	_art.setup("zodiac_stamp", item_id, zdef.get("color", UITheme.BRASS), UITheme.BRASS, false, item_edition)
	if is_disabled:
		_art.modulate = Color(0.45, 0.42, 0.45, 0.72)
	hbox.add_child(_art)

	var ctrl_v := VBoxContainer.new()
	ctrl_v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ctrl_v.alignment = BoxContainer.ALIGNMENT_CENTER
	ctrl_v.add_theme_constant_override("separation", 2 if touch else 3)
	ctrl_v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hbox.add_child(ctrl_v)

	var badge_txt := "#%d" % (idx + 1)
	if is_disabled: badge_txt = "OFF"
	elif double_trig: badge_txt = "#%d 2x" % (idx + 1)
	elif not ed_def.is_empty(): badge_txt = str(ed_def["short"])
	var badge_col: Color = UITheme.OXBLOOD if is_disabled else (Color("#FDE047") if double_trig else (ed_def.get("color", rar_col) if not ed_def.is_empty() else rar_col))
	_badge_lbl = UITheme.make_label(badge_txt, 12, badge_col, HORIZONTAL_ALIGNMENT_CENTER, 1)
	ctrl_v.add_child(_badge_lbl)

	var mv_row := HBoxContainer.new()
	mv_row.alignment = BoxContainer.ALIGNMENT_CENTER
	mv_row.add_theme_constant_override("separation", 2 if touch else 3)
	ctrl_v.add_child(mv_row)

	var btn_sz := Vector2(28, 20)
	_up_btn = Button.new()
	_up_btn.text = "UP"
	_up_btn.custom_minimum_size = btn_sz
	_up_btn.disabled = (idx <= 0)
	UITheme.style_button(_up_btn, UITheme.WOOD_MID, UITheme.BRASS_DARK, Color("#FAF4E6"), 3, 12, 2, 2 if touch else 1)
	_up_btn.mouse_entered.connect(_on_enter)
	_up_btn.mouse_exited.connect(_on_exit)
	_up_btn.pressed.connect(func() -> void:
		AudioEngine.play_chip(1)
		MobileUI.haptic(12)
		reorder_requested.emit(dock_index, dock_index - 1)
	)
	mv_row.add_child(_up_btn)

	_dn_btn = Button.new()
	_dn_btn.text = "DN"
	_dn_btn.custom_minimum_size = btn_sz
	_dn_btn.disabled = (idx >= total - 1)
	UITheme.style_button(_dn_btn, UITheme.WOOD_MID, UITheme.BRASS_DARK, Color("#FAF4E6"), 3, 12, 2, 2 if touch else 1)
	_dn_btn.mouse_entered.connect(_on_enter)
	_dn_btn.mouse_exited.connect(_on_exit)
	_dn_btn.pressed.connect(func() -> void:
		AudioEngine.play_chip(1)
		MobileUI.haptic(12)
		reorder_requested.emit(dock_index, dock_index + 1)
	)
	mv_row.add_child(_dn_btn)

	if is_leased:
		ctrl_v.add_child(UITheme.make_label("IOU", 12, UITheme.OXBLOOD, HORIZONTAL_ALIGNMENT_CENTER, 1))
	else:
		var shani_ready := (item_id == "shani" and int(zodiac_entry.get("bets_seen", 0)) >= 3)
		_sell_armed = false
		_sell_arm_token += 1
		_action_is_shani_clone = shani_ready
		_action_default_text = "CLONE" if shani_ready else "SELL"
		_action_btn = Button.new()
		_action_btn.text = _action_default_text
		UITheme.style_button(_action_btn, UITheme.BRASS if shani_ready else UITheme.OXBLOOD, UITheme.BRASS_HI if shani_ready else Color("#FF8A85"), UITheme.INK if shani_ready else Color("#FAF4E6"), 3, 12, 4, 1)
		_action_btn.mouse_entered.connect(_on_enter)
		_action_btn.mouse_exited.connect(_on_exit)
		_action_btn.pressed.connect(_on_action_btn_pressed)
		ctrl_v.add_child(_action_btn)

	# LIVE MIRROR BADGE FOR VEDIC COPIERS!
	if not mirror_target.is_empty():
		var mcol := Color("#4FE3FF") if mirror_target != "NONE" else UITheme.TEXT_MUTED
		var mlbl := UITheme.make_label("COPY -> %s" % mirror_target, 12, mcol, HORIZONTAL_ALIGNMENT_CENTER, 1)
		outer_v.add_child(mlbl)

	# INSCRIBED NORDIC RUNE BADGE!
	if item_rune != "":
		var rdef := GameData.get_rune(item_rune)
		var red := GameData.get_edition(str(rdef.get("edition", "")))
		var rcol: Color = red.get("color", Color("#7EE8FA")) if not red.is_empty() else Color("#7EE8FA")
		outer_v.add_child(UITheme.make_label("RUNE: %s" % str(rdef.get("name", item_rune.to_upper())), 12, rcol, HORIZONTAL_ALIGNMENT_CENTER, 1))

	# INTERACTIVE ZODIAC SPECIAL ACTIONS (Taurus, Rahu, Chicchan, Thoth)
	if has_special:
		var sp_row := HBoxContainer.new()
		sp_row.alignment = BoxContainer.ALIGNMENT_CENTER
		sp_row.add_theme_constant_override("separation", 4)
		outer_v.add_child(sp_row)
		if item_id == "taurus":
			var fb := Button.new(); fb.text = "FEED NEXT"; fb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			UITheme.style_button(fb, Color("#7C2D12"), Color("#FB923C"), Color("#FAF4E6"), 3, 12, 4, 1)
			fb.pressed.connect(func() -> void: AudioEngine.play_ui_click(); special_action_requested.emit("taurus_feed", item_uid))
			sp_row.add_child(fb)
		elif item_id == "rahu":
			var st_n := (zodiac_entry.get("stored", []) as Array).size()
			var rb := Button.new(); rb.text = "SWALLOW (%d/3)" % st_n; rb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			UITheme.style_button(rb, Color("#4C1D95"), Color("#C084FC"), Color("#FAF4E6"), 3, 12, 4, 1)
			rb.pressed.connect(func() -> void: AudioEngine.play_ui_click(); special_action_requested.emit("rahu_swallow", item_uid))
			sp_row.add_child(rb)
		elif item_id == "chicchan":
			if not GameState.rune_pouch.is_empty():
				var ab := Button.new(); ab.text = "FUSE"; ab.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				UITheme.style_button(ab, Color("#3B1B5A"), Color("#C084FC"), Color("#FAF4E6"), 3, 12, 4, 1)
				ab.pressed.connect(func() -> void: AudioEngine.play_ui_click(); special_action_requested.emit("chicchan_fuse", item_uid))
				sp_row.add_child(ab)
			var cst := (zodiac_entry.get("stored", []) as Array).size()
			if cst > 0:
				var ub := Button.new(); ub.text = "FIRE (%d)" % cst; ub.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				UITheme.style_button(ub, UITheme.BRASS, UITheme.BRASS_HI, UITheme.INK, 3, 12, 4, 1)
				ub.pressed.connect(func() -> void: AudioEngine.play_ui_click(); special_action_requested.emit("chicchan_unleash", item_uid))
				sp_row.add_child(ub)
		elif item_id == "thoth":
			var tb := Button.new(); tb.text = "PEEK ROLL"; tb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			UITheme.style_button(tb, UITheme.TEAL, Color("#7EE8FA"), Color("#FAF4E6"), 3, 12, 4, 1)
			tb.pressed.connect(func() -> void: AudioEngine.play_ui_click(); special_action_requested.emit("thoth_peek", item_uid))
			sp_row.add_child(tb)

	_sync_material_state()
	call_deferred("_sync_shader_size")


func _get_drag_data(_at_position: Vector2) -> Variant:
	if item_type != "ZODIAC" or dock_index < 0 or GameState.pending_roll_active: return null
	HoverTooltip.hide_tip()
	var prev := TextureRect.new()
	prev.texture = ZodiacStamps.get_stamp_texture(item_id, item_edition)
	prev.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	prev.custom_minimum_size = Vector2(128, 64)
	prev.size = Vector2(128, 64)
	prev.modulate = Color(1, 1, 1, 0.90)
	set_drag_preview(prev)
	AudioEngine.play_chip(2)
	return {"kind": "ZODIAC_DOCK", "from_idx": dock_index}


func _can_drop_data(_at_position: Vector2, data: Variant) -> bool:
	if item_type != "ZODIAC" or dock_index < 0: return false
	return typeof(data) == TYPE_DICTIONARY and str(data.get("kind", "")) == "ZODIAC_DOCK" and int(data.get("from_idx", -1)) != dock_index


func _drop_data(_at_position: Vector2, data: Variant) -> void:
	if typeof(data) == TYPE_DICTIONARY and str(data.get("kind", "")) == "ZODIAC_DOCK":
		var from_i := int(data.get("from_idx", -1))
		if from_i >= 0 and from_i != dock_index:
			AudioEngine.play_chip(4)
			reorder_requested.emit(from_i, dock_index)


func trigger_pop() -> void:
	_trigger_flash = 1.0
	_pop_scale = 1.16
	_pop_vel = 0.0
	_rot_vel = 3.8 if randf() > 0.5 else -3.8
	_tilt_vel += Vector2(randf_range(-5.0, 5.0), randf_range(-3.0, 3.0))
	_ensure_shader_mat()
	set_process(true)


func _build_tip_payload() -> Dictionary:
	if item_type == "RUNE":
		var rdef := GameData.get_rune(item_id)
		var ed := GameData.get_edition(item_edition)
		var aett := str(rdef.get("aett", "ZODIAC"))
		var target_hint := "Inscribes permanently onto top Zodiac (#1)" if aett == "ZODIAC" else ("Inscribes permanently onto top Tablet" if aett == "TABLET" else "Applies to Dice Pool (3 triggers / 1 Pass)")
		var sell_str := "Sell 50%%: %s" % GameState.get_rune_sell_value_bn(item_id).format_money()
		return {
			"title": str(rdef.get("name", item_id.to_upper())),
			"desc": str(rdef.get("desc", "")),
			"extra": sell_str,
			"type": item_type,
			"tip": {
				"category": "NORDIC RUNE • %s AETT • %s" % [aett, str(rdef.get("rarity", "COMMON"))],
				"title": str(rdef.get("name", item_id.to_upper())),
				"badge": str(ed.get("name", aett)) if not ed.is_empty() else aett,
				"accent": ed.get("color", GameData.get_rarity_color(str(rdef.get("rarity", "COMMON")))) if not ed.is_empty() else GameData.get_rarity_color(str(rdef.get("rarity", "COMMON"))),
				"desc": str(rdef.get("desc", "")),
				"status": target_hint,
				"footer": "Click USE to consume • " + sell_str,
			},
		}
	if item_type == "TABLET":
		var tdef := GameData.get_tablet(item_id)
		var ed := GameData.get_edition(item_edition)
		var p: Array = tdef.get("pair", [])
		var title := "%s (LV %d)" % [tdef.get("name", ""), item_level] + ((" [%s]" % str(ed["short"])) if not ed.is_empty() else "")
		var desc: String = str(tdef.get("desc", ""))
		if item_rune != "":
			var rdef := GameData.get_rune(item_rune)
			desc += " | RUNE (%s): %s" % [str(rdef.get("name", "")), str(rdef.get("desc", ""))]
		var extra := "Sell 50%%: %s" % GameState.get_tablet_sell_value_bn(item_id, item_level).format_money()
		return {
			"title": title, "desc": desc, "extra": extra, "type": item_type,
			"tip": {
				"category": "PHOENICIAN TABLET • PAIR %d-%d" % [p[0], p[1]] if p.size() == 2 else "PHOENICIAN TABLET",
				"title": title, "badge": "LV %d" % item_level,
				"accent": ed.get("color", Color("#4FE3FF") if item_level >= 10 else UITheme.BRASS_HI) if not ed.is_empty() else (Color("#4FE3FF") if item_level >= 10 else UITheme.BRASS_HI),
				"desc": desc, "status": GameState.get_live_status_hint("TABLET", item_id), "footer": extra,
			},
		}
	var zdef := GameData.get_zodiac(item_id)
	var ed := GameData.get_edition(item_edition)
	var title: String = str(zdef.get("name", "")) + ((" (%s)" % str(ed["name"])) if not ed.is_empty() else "")
	var desc: String = str(zdef.get("desc", ""))
	if item_rune != "":
		var rdef := GameData.get_rune(item_rune)
		desc += " | RUNE (%s): %s" % [str(rdef.get("name", "")), str(rdef.get("desc", ""))]
	var sell_str := "Sell 50%%: %s • Drag or UP/DN to reorder" % GameState.get_zodiac_sell_value_bn(item_id, _zodiac_entry_cache).format_money()
	var extra := "IOU LEASED — Settle at next shop" if is_leased else sell_str
	return {
		"title": title, "desc": desc, "extra": extra, "type": item_type,
		"tip": {
			"category": "#%d • %s • %s" % [dock_index + 1, zdef.get("category", ""), str(zdef.get("rarity", "COMMON"))],
			"title": title,
			"badge": "DISABLED" if is_disabled else (str(ed["name"]) if not ed.is_empty() else str(zdef.get("rarity", "COMMON"))),
			"accent": ed.get("color", GameData.get_rarity_color(str(zdef.get("rarity", "COMMON")))) if not ed.is_empty() else GameData.get_rarity_color(str(zdef.get("rarity", "COMMON"))),
			"desc": desc, "status": GameState.get_live_status_hint("ZODIAC", item_id, item_uid), "footer": extra,
		},
	}


func _on_card_gui_input(ev: InputEvent) -> void:
	if MobileUI.is_touch_inspect_tap(ev):
		AudioEngine.play_ui_hover()
		MobileUI.haptic(10)
		var info := _build_tip_payload()
		HoverTooltip.show_pinned(info["tip"], get_global_rect())
		hovered_item.emit(info)


func _on_enter() -> void:
	if MobileUI.is_touch_mode():
		return
	var was_hovered := _hovered
	_hovered = true
	if not was_hovered: AudioEngine.play_ui_hover()
	if item_type == "TABLET" and _action_btn:
		_action_btn.visible = true
		if _sub_lbl: _sub_lbl.visible = false
	_ensure_shader_mat()
	set_process(true)
	var info := _build_tip_payload()
	HoverTooltip.show_tip(info["tip"])
	hovered_item.emit(info)


func is_sell_armed() -> bool:
	return _sell_armed


func _reset_sell_arm() -> void:
	_sell_armed = false
	_sell_arm_token += 1
	if _action_btn and is_instance_valid(_action_btn):
		_action_btn.text = _action_default_text
		if item_type == "TABLET":
			UITheme.style_button(_action_btn, UITheme.OXBLOOD, Color("#FF8A85"), Color("#FAF4E6"), 3, 10, 4, 1)
		elif item_type == "RUNE":
			UITheme.style_button(_action_btn, UITheme.OXBLOOD, Color("#FF8A85"), Color("#FAF4E6"), 3, 10, 4, 1)
		else:
			UITheme.style_button(_action_btn, UITheme.BRASS if _action_is_shani_clone else UITheme.OXBLOOD, UITheme.BRASS_HI if _action_is_shani_clone else Color("#FF8A85"), UITheme.INK if _action_is_shani_clone else Color("#FAF4E6"), 3, 12, 4, 1)


func _on_action_btn_pressed() -> void:
	if not _sell_armed:
		_sell_armed = true
		_sell_arm_token += 1
		var tok := _sell_arm_token
		AudioEngine.play_chip(1)
		MobileUI.haptic(12)
		if _action_btn:
			_action_btn.text = "CLONE?" if _action_is_shani_clone else ("?" if item_type == "RUNE" else "SURE?")
			UITheme.style_button(_action_btn, Color("#F59E0B"), Color("#FDE047"), UITheme.INK, 3, 10 if item_type != "ZODIAC" else 12, 4, 1)
		if is_inside_tree():
			get_tree().create_timer(2.5).timeout.connect(func() -> void:
				if is_instance_valid(self) and _sell_armed and _sell_arm_token == tok:
					_reset_sell_arm()
			)
		return
	_reset_sell_arm()
	AudioEngine.play_ui_click()
	MobileUI.haptic(18)
	var emit_uid := item_uid if item_type == "ZODIAC" else (rune_pouch_idx if item_type == "RUNE" else -1)
	sell_requested.emit(item_type, item_id, emit_uid)


func _on_exit() -> void:
	if MobileUI.is_touch_mode():
		return
	if get_global_rect().grow(-1.0).has_point(get_global_mouse_position()): return
	_hovered = false
	if _sell_armed: _reset_sell_arm()
	if item_type == "TABLET" and _action_btn:
		_action_btn.visible = false
		if _sub_lbl: _sub_lbl.visible = true
	HoverTooltip.hide_tip()
	unhovered_item.emit()


func _process(delta: float) -> void:
	var dt := minf(delta, 0.05)
	if _hovered and not get_global_rect().grow(2.0).has_point(get_global_mouse_position()):
		_hovered = false
		if item_type == "TABLET" and _action_btn:
			_action_btn.visible = false
			if _sub_lbl: _sub_lbl.visible = true
		HoverTooltip.hide_tip()
		unhovered_item.emit()

	var target_tilt := Vector2.ZERO
	if _hovered and size.x > 1.0 and size.y > 1.0:
		target_tilt = ((get_local_mouse_position() / size) - Vector2(0.5, 0.5)).clamp(Vector2(-0.5, -0.5), Vector2(0.5, 0.5)) * 1.3
	_tilt_vel += (target_tilt - _tilt) * 200.0 * dt
	_tilt_vel *= exp(-15.0 * dt)
	_tilt += _tilt_vel * dt

	_hover_amt = lerpf(_hover_amt, 1.0 if _hovered else 0.0, dt * 14.0)
	if _trigger_flash > 0.0: _trigger_flash = maxf(0.0, _trigger_flash - dt * 2.8)

	var target_s := 1.03 if _hovered else 1.0
	_pop_vel += (target_s - _pop_scale) * 260.0 * dt
	_pop_vel *= exp(-15.0 * dt)
	_pop_scale += _pop_vel * dt
	scale = Vector2(_pop_scale, _pop_scale)

	_rot_vel += (0.0 - _rot_val) * 180.0 * dt
	_rot_vel *= exp(-12.0 * dt)
	_rot_val += _rot_vel * dt
	rotation = _rot_val

	if _mat and material == _mat:
		_mat.set_shader_parameter("hover_tilt", _tilt)
		_mat.set_shader_parameter("hover_amount", _hover_amt)
		_mat.set_shader_parameter("trigger_flash", _trigger_flash)

	# Sleep _process completely once spring animation & flash have settled!
	if not _hovered and _trigger_flash <= 0.001 and _hover_amt <= 0.005 and absf(_pop_scale - 1.0) <= 0.002 and absf(_pop_vel) <= 0.01 and absf(_rot_val) <= 0.002 and absf(_rot_vel) <= 0.01 and _tilt.length_squared() <= 0.0001:
		scale = Vector2.ONE
		rotation = 0.0
		_tilt = Vector2.ZERO
		_tilt_vel = Vector2.ZERO
		_hover_amt = 0.0
		_trigger_flash = 0.0
		if _mat and material == _mat:
			_mat.set_shader_parameter("hover_tilt", Vector2.ZERO)
			_mat.set_shader_parameter("hover_amount", 0.0)
			_mat.set_shader_parameter("trigger_flash", 0.0)
		_sync_material_state()
		set_process(false)


func _clear_children() -> void:
	for c in get_children():
		c.queue_free()
