class_name ShopOverlay
extends Control

# ==============================================================================
# BOXCARS 0.1 — Back-Room Shop (BigNum Prices, Rarity Glows, Editions & Packs)
# ==============================================================================

signal shop_closed()

const FOIL_SHADER: Shader = preload("res://shaders/card_foil.gdshader")

var _dimmer: ColorRect
var _shop_layer: CenterContainer
var _pack_layer: CenterContainer
var _debt_layer: CenterContainer

var _shop_card: PanelContainer
var _pack_panel: PanelContainer
var _shop_scroll: ScrollContainer
var _keeper_frame: PanelContainer
var _keeper_art: GlyphArt
var _keeper_name: Label
var _keeper_title: Label
var _keeper_quote: Label
var _balance_lbl: Label
var _tier_scale_lbl: Label
var _slots_info_lbl: Label
var _solo_header_lbl: Label
var _boss_scout_panel: PanelContainer
var _boss_scout_lbl: Label
var _pack_shelf: PanelContainer
var _cards_row: HBoxContainer
var _packs_row: HBoxContainer
var _feedback_lbl: Label
var _reroll_btn: Button
var _exit_btn: Button

var _pack_title_lbl: Label
var _pack_sub_lbl: Label
var _pack_choices_row: HBoxContainer
var _pack_feedback_lbl: Label

var _debt_panel: PanelContainer
var _debt_col_frame: PanelContainer
var _debt_col_art: GlyphArt
var _debt_item_art: GlyphArt
var _debt_item_name: Label
var _debt_item_desc: Label
var _debt_balance_lbl: Label
var _debt_return_btn: Button
var _debt_extend_btn: Button
var _debt_buyout_btn: Button
var _is_compact_layout: bool = false


func _ready() -> void:
	anchor_left = 0.0; anchor_top = 0.0; anchor_right = 1.0; anchor_bottom = 1.0
	visible = false
	_build_ui()
	GameState.state_changed.connect(_on_live_state_changed)
	GameState.inventory_changed.connect(_on_live_state_changed)
	SaveManager.settings_changed.connect(_on_setting_changed)
	get_viewport().size_changed.connect(_sync_safe_offsets)
	call_deferred("_sync_safe_offsets")


func _on_setting_changed(key: String) -> void:
	if key == "touch_mode":
		_sync_safe_offsets()
		if visible:
			_on_live_state_changed()


func _sync_safe_offsets() -> void:
	var vp := get_viewport()
	var ins := MobileUI.get_safe_insets(vp)
	var vp_size := vp.get_visible_rect().size if vp else Vector2(1280.0, 800.0)
	var compact := MobileUI.is_touch_mode() or vp_size.y < 640.0
	_is_compact_layout = compact
	var dock_w := 196.0 if compact else 228.0
	var top_h := 52.0 if compact else 74.0
	offset_left = dock_w + float(ins["left"])
	offset_top = top_h + float(ins["top"])
	offset_right = -(dock_w + float(ins["right"]))
	offset_bottom = -(4.0 + float(ins["bottom"]))

	var avail_w := maxf(340.0, vp_size.x - offset_left + offset_right - 12.0)
	var avail_h := maxf(280.0, vp_size.y - offset_top + offset_bottom - 8.0)

	if _shop_card:
		_shop_card.custom_minimum_size = Vector2(roundf(minf(800.0, avail_w)), roundf(minf(640.0, avail_h)))
		_shop_card.add_theme_stylebox_override("panel", UITheme.make_panel(UITheme.WOOD_DARK, UITheme.BRASS, 6, 4, 10 if compact else 14, 8 if compact else 10, 6))
	if _keeper_frame and _keeper_art:
		_keeper_frame.custom_minimum_size = Vector2(56, 56) if compact else Vector2(78, 78)
		_keeper_art.custom_minimum_size = Vector2(48, 48) if compact else Vector2(70, 70)
	if _keeper_name and _balance_lbl:
		var h_spec := UITheme.resolve_pixel_font(16 if compact else 24)
		_keeper_name.add_theme_font_override("font", h_spec[0]); _keeper_name.add_theme_font_size_override("font_size", h_spec[1])
		_balance_lbl.add_theme_font_override("font", h_spec[0]); _balance_lbl.add_theme_font_size_override("font_size", h_spec[1])
	if _pack_shelf:
		_pack_shelf.custom_minimum_size = Vector2(0, 108 if compact else 124)
	if _pack_panel:
		_pack_panel.custom_minimum_size = Vector2(roundf(minf(780.0, avail_w)), roundf(minf(480.0, avail_h)))
	if _debt_panel:
		_debt_panel.custom_minimum_size = Vector2(roundf(minf(740.0, avail_w)), roundf(minf(480.0, avail_h)))
	if _debt_col_frame and _debt_col_art:
		_debt_col_frame.custom_minimum_size = Vector2(68, 68) if compact else Vector2(96, 96)
		_debt_col_art.custom_minimum_size = Vector2(60, 60) if compact else Vector2(84, 84)
	if _debt_return_btn and _debt_extend_btn and _debt_buyout_btn:
		var bw := roundf(minf(212.0, (minf(740.0, avail_w) - 76.0) / 3.0))
		var bh := 60.0 if compact else 74.0
		_debt_return_btn.custom_minimum_size = Vector2(bw, bh)
		_debt_extend_btn.custom_minimum_size = Vector2(bw, bh)
		_debt_buyout_btn.custom_minimum_size = Vector2(bw, bh)


func _on_live_state_changed() -> void:
	if not visible: return
	if _debt_layer.visible and GameState.active_loan != null: _refresh_debt_buttons()
	elif _pack_layer.visible and not GameState.active_pack_choices.is_empty(): _refresh_pack_opener()
	elif _shop_layer.visible: _refresh_shop_view()


func _build_ui() -> void:
	_dimmer = ColorRect.new()
	_dimmer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_dimmer.color = Color(0.06, 0.04, 0.03, 0.78)
	_dimmer.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_dimmer)

	# LAYER 1: BACK-ROOM SHOP BOOTH
	_shop_layer = CenterContainer.new()
	_shop_layer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_shop_layer.mouse_filter = Control.MOUSE_FILTER_PASS
	add_child(_shop_layer)

	_shop_card = PanelContainer.new()
	_shop_card.custom_minimum_size = Vector2(800, 640)
	_shop_card.add_theme_stylebox_override("panel", UITheme.make_panel(UITheme.WOOD_DARK, UITheme.BRASS, 6, 4, 14, 10, 6))
	_shop_layer.add_child(_shop_card)

	var main_v := VBoxContainer.new()
	main_v.add_theme_constant_override("separation", 6)
	_shop_card.add_child(main_v)

	var head_well := PanelContainer.new()
	head_well.add_theme_stylebox_override("panel", UITheme.make_well(UITheme.WELL_DARK, UITheme.BRASS_DARK, 12, 6))
	main_v.add_child(head_well)

	var head := HBoxContainer.new()
	head.add_theme_constant_override("separation", 12)
	head_well.add_child(head)

	_keeper_frame = PanelContainer.new()
	_keeper_frame.custom_minimum_size = Vector2(78, 78)
	_keeper_frame.add_theme_stylebox_override("panel", UITheme.make_panel(UITheme.WOOD_MID, UITheme.BRASS, 4, 3, 4, 4, 3))
	head.add_child(_keeper_frame)
	_keeper_art = GlyphArt.new(); _keeper_art.custom_minimum_size = Vector2(70, 70); _keeper_frame.add_child(_keeper_art)

	var k_info := VBoxContainer.new()
	k_info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	k_info.alignment = BoxContainer.ALIGNMENT_CENTER
	k_info.add_theme_constant_override("separation", 3)
	head.add_child(k_info)
	_keeper_title = UITheme.make_label("TABLETS", 12, Color("#4FE3FF"), HORIZONTAL_ALIGNMENT_LEFT, 1)
	k_info.add_child(_keeper_title)
	_keeper_name = UITheme.make_label("MR. WEST", 24, UITheme.BRASS_HI, HORIZONTAL_ALIGNMENT_LEFT, 2)
	k_info.add_child(_keeper_name)
	_keeper_quote = UITheme.make_label("", 12, Color("#EFE7D4"), HORIZONTAL_ALIGNMENT_LEFT, 1)
	_keeper_quote.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	k_info.add_child(_keeper_quote)

	var right_info := VBoxContainer.new()
	right_info.alignment = BoxContainer.ALIGNMENT_CENTER
	right_info.add_theme_constant_override("separation", 2)
	head.add_child(right_info)
	right_info.add_child(UITheme.make_label("AVAILABLE CASH", 12, UITheme.TEXT_MUTED, HORIZONTAL_ALIGNMENT_RIGHT, 1))
	_balance_lbl = UITheme.make_label("$10,000", 24, UITheme.BRASS_HI, HORIZONTAL_ALIGNMENT_RIGHT, 2)
	right_info.add_child(_balance_lbl)
	_tier_scale_lbl = UITheme.make_label("PASS 1", 12, Color("#4FE3FF"), HORIZONTAL_ALIGNMENT_RIGHT, 1)
	right_info.add_child(_tier_scale_lbl)
	_slots_info_lbl = UITheme.make_label("T: 0/4 • R: 0/3 • Z: 0/5", 12, UITheme.TEXT_MUTED, HORIZONTAL_ALIGNMENT_RIGHT, 1)
	right_info.add_child(_slots_info_lbl)

	_shop_scroll = ScrollContainer.new()
	_shop_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_shop_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_shop_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	_shop_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	main_v.add_child(_shop_scroll)

	var shelves_v := VBoxContainer.new()
	shelves_v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	shelves_v.size_flags_vertical = Control.SIZE_EXPAND_FILL
	shelves_v.add_theme_constant_override("separation", 6)
	_shop_scroll.add_child(shelves_v)

	_boss_scout_panel = PanelContainer.new()
	_boss_scout_panel.add_theme_stylebox_override("panel", UITheme.make_well(Color("#241216"), Color("#F5B841"), 10, 4))
	shelves_v.add_child(_boss_scout_panel)
	_boss_scout_lbl = UITheme.make_label("", 12, Color("#FAD987"), HORIZONTAL_ALIGNMENT_CENTER, 1)
	_boss_scout_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_boss_scout_panel.add_child(_boss_scout_lbl)

	var solo_shelf := PanelContainer.new()
	solo_shelf.size_flags_vertical = Control.SIZE_EXPAND_FILL
	solo_shelf.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	solo_shelf.add_theme_stylebox_override("panel", UITheme.make_well(Color("#122920"), UITheme.BRASS_DARK, 10, 6))
	shelves_v.add_child(solo_shelf)
	var solo_v := VBoxContainer.new(); solo_v.add_theme_constant_override("separation", 4); solo_shelf.add_child(solo_v)
	_solo_header_lbl = UITheme.make_label("SOLO DISPLAY  (RARITY GLOW • EDITIONS • HOVER TO INSPECT)", 12, UITheme.BRASS, HORIZONTAL_ALIGNMENT_CENTER, 1)
	solo_v.add_child(_solo_header_lbl)
	_cards_row = HBoxContainer.new(); _cards_row.alignment = BoxContainer.ALIGNMENT_CENTER; _cards_row.size_flags_vertical = Control.SIZE_EXPAND_FILL; _cards_row.add_theme_constant_override("separation", 10); solo_v.add_child(_cards_row)

	_pack_shelf = PanelContainer.new()
	_pack_shelf.custom_minimum_size = Vector2(0, 124)
	_pack_shelf.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_pack_shelf.add_theme_stylebox_override("panel", UITheme.make_well(Color("#1A1412"), UITheme.BRASS_DARK, 10, 6))
	shelves_v.add_child(_pack_shelf)
	var pack_v := VBoxContainer.new(); pack_v.add_theme_constant_override("separation", 4); _pack_shelf.add_child(pack_v)
	pack_v.add_child(UITheme.make_label("SEALED BOOSTER PACKS  (PICK FROM REVEALED RELICS)", 12, Color("#4FE3FF"), HORIZONTAL_ALIGNMENT_CENTER, 1))
	_packs_row = HBoxContainer.new(); _packs_row.alignment = BoxContainer.ALIGNMENT_CENTER; _packs_row.size_flags_vertical = Control.SIZE_EXPAND_FILL; _packs_row.add_theme_constant_override("separation", 12); pack_v.add_child(_packs_row)

	_feedback_lbl = UITheme.make_label("Reorder or sell in side docks anytime!", 12, UITheme.TEXT_MUTED, HORIZONTAL_ALIGNMENT_CENTER, 1)
	_feedback_lbl.custom_minimum_size = Vector2(0, 16)
	main_v.add_child(_feedback_lbl)

	var foot := HBoxContainer.new(); foot.add_theme_constant_override("separation", 12); main_v.add_child(foot)
	_reroll_btn = Button.new(); _reroll_btn.text = "REROLL"
	UITheme.style_button(_reroll_btn, UITheme.TEAL, Color("#6AD7E8"), Color("#FAF4E6"), 5, 16, 16, 7)
	_reroll_btn.pressed.connect(_on_reroll); foot.add_child(_reroll_btn)
	var spacer := Control.new(); spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL; foot.add_child(spacer)
	_exit_btn = Button.new(); _exit_btn.text = "ENTER MAJOR PASS ▶"
	UITheme.style_button(_exit_btn, UITheme.BRASS, UITheme.BRASS_HI, UITheme.INK, 5, 16, 22, 7)
	_exit_btn.pressed.connect(_on_close); foot.add_child(_exit_btn)

	# LAYER 2: PACK OPENER
	_pack_layer = CenterContainer.new(); _pack_layer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); _pack_layer.mouse_filter = Control.MOUSE_FILTER_PASS; _pack_layer.visible = false; add_child(_pack_layer)
	_pack_panel = PanelContainer.new(); _pack_panel.custom_minimum_size = Vector2(780, 480)
	_pack_panel.add_theme_stylebox_override("panel", UITheme.make_panel(Color("#1C1618"), UITheme.BRASS_HI, 6, 4, 16, 12, 7))
	_pack_layer.add_child(_pack_panel)
	var pv := VBoxContainer.new(); pv.add_theme_constant_override("separation", 8); _pack_panel.add_child(pv)
	_pack_title_lbl = UITheme.make_label("PACK UNSEALED!", 24, UITheme.BRASS_HI, HORIZONTAL_ALIGNMENT_CENTER, 2); pv.add_child(_pack_title_lbl)
	_pack_sub_lbl = UITheme.make_label("CHOOSE RELIC", 12, Color("#4FE3FF"), HORIZONTAL_ALIGNMENT_CENTER, 1); pv.add_child(_pack_sub_lbl)
	var choices_well := PanelContainer.new(); choices_well.size_flags_vertical = Control.SIZE_EXPAND_FILL
	choices_well.add_theme_stylebox_override("panel", UITheme.make_well(Color("#12261F"), UITheme.BRASS_DARK, 10, 8)); pv.add_child(choices_well)
	var choices_scroll := ScrollContainer.new()
	choices_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	choices_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	choices_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	choices_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	choices_well.add_child(choices_scroll)
	var choices_center := CenterContainer.new()
	choices_center.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	choices_center.size_flags_vertical = Control.SIZE_EXPAND_FILL
	choices_scroll.add_child(choices_center)
	_pack_choices_row = HBoxContainer.new(); _pack_choices_row.alignment = BoxContainer.ALIGNMENT_CENTER; _pack_choices_row.add_theme_constant_override("separation", 10); choices_center.add_child(_pack_choices_row)
	_pack_feedback_lbl = UITheme.make_label("", 12, UITheme.OXBLOOD, HORIZONTAL_ALIGNMENT_CENTER, 1); _pack_feedback_lbl.custom_minimum_size = Vector2(0, 16); pv.add_child(_pack_feedback_lbl)
	var p_foot := HBoxContainer.new(); p_foot.alignment = BoxContainer.ALIGNMENT_CENTER; pv.add_child(p_foot)
	var skip_btn := Button.new(); skip_btn.text = "SKIP REMAINING & RETURN TO SHOP"
	UITheme.style_button(skip_btn, UITheme.WOOD_MID, UITheme.BRASS_DARK, Color("#EFE7D4"), 5, 12, 18, 8); skip_btn.pressed.connect(_on_skip_pack); p_foot.add_child(skip_btn)

	# LAYER 3: DEBT COLLECTOR
	_debt_layer = CenterContainer.new(); _debt_layer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); _debt_layer.mouse_filter = Control.MOUSE_FILTER_PASS; _debt_layer.visible = false; add_child(_debt_layer)
	_debt_panel = PanelContainer.new(); _debt_panel.custom_minimum_size = Vector2(740, 480)
	_debt_panel.add_theme_stylebox_override("panel", UITheme.make_panel(Color("#2E1416"), UITheme.OXBLOOD, 6, 4, 18, 14, 7)); _debt_layer.add_child(_debt_panel)
	var debt_scroll := ScrollContainer.new()
	debt_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	debt_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	debt_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_debt_panel.add_child(debt_scroll)
	var dv := VBoxContainer.new(); dv.size_flags_horizontal = Control.SIZE_EXPAND_FILL; dv.add_theme_constant_override("separation", 10); debt_scroll.add_child(dv)
	var d_head := HBoxContainer.new(); d_head.add_theme_constant_override("separation", 12); dv.add_child(d_head)
	_debt_col_frame = PanelContainer.new(); _debt_col_frame.custom_minimum_size = Vector2(96, 96)
	_debt_col_frame.add_theme_stylebox_override("panel", UITheme.make_well(Color("#1A0A0C"), UITheme.OXBLOOD, 4, 4)); d_head.add_child(_debt_col_frame)
	_debt_col_art = GlyphArt.new(); _debt_col_art.custom_minimum_size = Vector2(84, 84); _debt_col_art.setup("portrait", "debt_collector", UITheme.OXBLOOD, UITheme.BRASS); _debt_col_frame.add_child(_debt_col_art)
	var dh_text := VBoxContainer.new(); dh_text.size_flags_horizontal = Control.SIZE_EXPAND_FILL; dh_text.alignment = BoxContainer.ALIGNMENT_CENTER; dh_text.add_theme_constant_override("separation", 4); d_head.add_child(dh_text)
	dh_text.add_child(UITheme.make_label("LOAN INTERCEPT // EXIT LOCKED", 12, UITheme.OXBLOOD, HORIZONTAL_ALIGNMENT_LEFT, 1))
	dh_text.add_child(UITheme.make_label("THE DEBT COLLECTOR", 24, Color("#FAF4E6"), HORIZONTAL_ALIGNMENT_LEFT, 2))
	var d_quote := UITheme.make_label("\"Pay up or hand it back. Side docks open if you need cash.\"", 12, UITheme.BRASS_HI, HORIZONTAL_ALIGNMENT_LEFT, 1)
	d_quote.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	dh_text.add_child(d_quote)
	_debt_balance_lbl = UITheme.make_label("CASH\n$0", 16, UITheme.BRASS_HI, HORIZONTAL_ALIGNMENT_RIGHT, 2); d_head.add_child(_debt_balance_lbl)

	var item_box := PanelContainer.new(); item_box.add_theme_stylebox_override("panel", UITheme.make_card_stock(Color("#3B1C1E"), UITheme.BRASS, 14, 12)); dv.add_child(item_box)
	var ih := HBoxContainer.new(); ih.add_theme_constant_override("separation", 16); item_box.add_child(ih)
	_debt_item_art = GlyphArt.new(); _debt_item_art.custom_minimum_size = Vector2(128, 64); ih.add_child(_debt_item_art)
	var iv := VBoxContainer.new(); iv.size_flags_horizontal = Control.SIZE_EXPAND_FILL; iv.alignment = BoxContainer.ALIGNMENT_CENTER; iv.add_theme_constant_override("separation", 4); ih.add_child(iv)
	iv.add_child(UITheme.make_label("LEASED COLLATERAL", 12, UITheme.OXBLOOD, HORIZONTAL_ALIGNMENT_LEFT, 1))
	_debt_item_name = UITheme.make_label("GEMINI", 24, Color("#FAF4E6"), HORIZONTAL_ALIGNMENT_LEFT, 2); iv.add_child(_debt_item_name)
	_debt_item_desc = UITheme.make_label("", 12, Color("#E0D5C5"), HORIZONTAL_ALIGNMENT_LEFT, 1); _debt_item_desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; iv.add_child(_debt_item_desc)

	dv.add_child(UITheme.make_label("CHOOSE SETTLEMENT TO UNLOCK THE SHOP:", 12, Color("#FAF4E6"), HORIZONTAL_ALIGNMENT_CENTER, 1))
	var btn_row := HBoxContainer.new(); btn_row.alignment = BoxContainer.ALIGNMENT_CENTER; btn_row.add_theme_constant_override("separation", 12); dv.add_child(btn_row)
	_debt_return_btn = Button.new(); _debt_return_btn.custom_minimum_size = Vector2(212, 74); UITheme.style_button(_debt_return_btn, UITheme.OXBLOOD, Color("#FF8A85"), Color("#FAF4E6"), 5, 12, 10, 10); _debt_return_btn.pressed.connect(_on_debt_return); btn_row.add_child(_debt_return_btn)
	_debt_extend_btn = Button.new(); _debt_extend_btn.custom_minimum_size = Vector2(212, 74); UITheme.style_button(_debt_extend_btn, UITheme.BRASS, UITheme.BRASS_HI, UITheme.INK, 5, 12, 10, 10); _debt_extend_btn.pressed.connect(_on_debt_extend); btn_row.add_child(_debt_extend_btn)
	_debt_buyout_btn = Button.new(); _debt_buyout_btn.custom_minimum_size = Vector2(212, 74); UITheme.style_button(_debt_buyout_btn, UITheme.JADE, Color("#6CE6AC"), Color("#FAF4E6"), 5, 12, 10, 10); _debt_buyout_btn.pressed.connect(_on_debt_buyout); btn_row.add_child(_debt_buyout_btn)


func _set_active_layer(which: String) -> void:
	HoverTooltip.hide_tip()
	_shop_layer.visible = (which == "SHOP")
	_pack_layer.visible = (which == "PACK")
	_debt_layer.visible = (which == "DEBT")
	sync_music_state()


func sync_music_state() -> void:
	if not visible:
		return
	if _debt_layer and _debt_layer.visible:
		AudioEngine.set_music_state("DEBT")
	elif _pack_layer and _pack_layer.visible:
		AudioEngine.set_music_state("PACK")
	else:
		AudioEngine.set_music_state("SHOP")


func open_for_current_shop(shop_info: Dictionary) -> void:
	visible = true
	_sync_safe_offsets()
	if _shop_scroll:
		_shop_scroll.scroll_vertical = 0
		_shop_scroll.scroll_horizontal = 0
	if _solo_header_lbl:
		_solo_header_lbl.text = "SOLO DISPLAY  (RARITY GLOW • EDITIONS • %s)" % ("TAP TO INSPECT" if MobileUI.is_touch_mode() else "HOVER TO INSPECT")
	var cinfo: Dictionary = shop_info.get("cycle_info", {})
	var int_bn: BigNum = cinfo.get("interest", BigNum.zero())
	var notes: Array[String] = []
	if bool(cinfo.get("amber_thawed", false)): notes.append("AMBER THAWED ($0 interest)")
	elif int_bn.is_positive(): notes.append("SHOP INTEREST +%s" % int_bn.format_money())
	if str(cinfo.get("dealer_gained", "")) != "": notes.append("LEAD DIE: DEALER GAINED %s" % str(cinfo["dealer_gained"]).to_upper())
	if notes.is_empty():
		_feedback_lbl.add_theme_color_override("font_color", UITheme.TEXT_MUTED)
		_feedback_lbl.text = "Tap any item to inspect • Use side docks to reorder or sell!" if MobileUI.is_touch_mode() else "Hover any item to inspect • Drag or sell in side docks anytime!"
	else:
		_feedback_lbl.add_theme_color_override("font_color", Color("#6CE6AC"))
		_feedback_lbl.text = " • ".join(notes)

	modulate = Color(1, 1, 1, 0)
	create_tween().tween_property(self, "modulate:a", 1.0, 0.18)

	var keeper: Dictionary = shop_info["keeper"]
	_keeper_art.setup("portrait", keeper["id"], keeper["accent"], Color("#4FE3FF"))
	_keeper_name.text = str(keeper["name"])
	_keeper_name.add_theme_color_override("font_color", keeper["accent"])
	_keeper_title.text = str(keeper["title"])
	_keeper_quote.text = "\"%s\"" % str(shop_info.get("greeting", keeper["greetings"][0]))
	_refresh_shop_view()

	if bool(shop_info.get("debt_intercept", false)) and GameState.active_loan != null:
		_set_active_layer("DEBT"); AudioEngine.play_debt_sting(); _refresh_debt_buttons()
	else:
		_set_active_layer("SHOP"); AudioEngine.play_shop_open()


func _refresh_debt_buttons() -> void:
	if GameState.active_loan == null: return
	var loan: Dictionary = GameState.active_loan
	var zdef := GameData.get_zodiac(loan["zodiac_id"])
	_debt_item_art.setup("zodiac_stamp", loan["zodiac_id"], zdef.get("color", UITheme.BRASS), UITheme.OXBLOOD)
	_debt_item_name.text = str(zdef.get("name", "RELIC"))
	_debt_item_desc.text = str(zdef.get("desc", ""))
	_debt_balance_lbl.text = "CASH\n%s" % GameState.balance.format_money()

	var extend_fee: BigNum = loan["extend_fee"]
	var buyout_cost: BigNum = loan["buyout_price"]
	_debt_return_btn.text = "RETURN RELIC\n(Lose item • FREE)"
	_debt_extend_btn.text = "EXTEND LEASE\n(10%% • %s)" % extend_fee.format_money()
	_debt_buyout_btn.text = "BUY OUT\n(150%% • %s)" % buyout_cost.format_money()
	_debt_extend_btn.disabled = (not GameState.balance.is_nan_flag and GameState.balance.lte(extend_fee))
	_debt_buyout_btn.disabled = (not GameState.balance.is_nan_flag and GameState.balance.lte(buyout_cost))


func _on_debt_return() -> void:
	if GameState.debt_return(): AudioEngine.play_loss(); _finish_debt_intercept("Returned leased relic. Debt cleared!")

func _on_debt_extend() -> void:
	if GameState.debt_extend(): AudioEngine.play_chip(2); _finish_debt_intercept("Lease extended (10% paid). Collector returns next shop.")

func _on_debt_buyout() -> void:
	if GameState.debt_buyout(): AudioEngine.play_win(false); _finish_debt_intercept("Bought out at 150%! Relic is permanently yours.")

func _finish_debt_intercept(msg: String) -> void:
	_set_active_layer("SHOP"); _feedback_lbl.add_theme_color_override("font_color", Color("#4FE3FF")); _feedback_lbl.text = msg; _refresh_shop_view(); AudioEngine.play_shop_open()


func _refresh_shop_view() -> void:
	_balance_lbl.text = GameState.balance.format_money()
	_tier_scale_lbl.text = "PASS %d • %.2fx QUOTA • %s" % [GameState.current_passe, GameData.get_passe_quota_mult(GameState.current_passe), str(GameState.get_craps_data()["short"])]
	_slots_info_lbl.text = "T: %d/%d • R: %d/%d • Z: %d/%d" % [GameState.tablets.size(), GameState.get_max_tablet_slots(), GameState.rune_pouch.size(), GameState.get_max_rune_slots(), GameState.zodiacs.size(), GameState.get_max_zodiac_slots()]
	if _boss_scout_panel and _boss_scout_lbl:
		var ub := GameState.get_upcoming_boss()
		_boss_scout_panel.visible = not ub.is_empty()
		if not ub.is_empty():
			var bcol: Color = ub.get("accent", Color("#F5B841"))
			_boss_scout_panel.add_theme_stylebox_override("panel", UITheme.make_well(Color("#221216"), bcol, 10, 4))
			_boss_scout_lbl.add_theme_color_override("font_color", bcol.lightened(0.28))
			_boss_scout_lbl.text = "NEXT BOSS (PASS %d • %s): %s — %s" % [GameState.current_passe, str(ub.get("group", "BOSS")), str(ub.get("name", "?")), str(ub.get("rule", ""))]
	var eff_rr := GameState.get_effective_reroll_cost()
	_reroll_btn.text = ("REROLL #%d (FREE!)" % [GameState.shop_reroll_count + 1]) if eff_rr.is_zero() else ("REROLL #%d (%s)" % [GameState.shop_reroll_count + 1, eff_rr.format_money()])
	_reroll_btn.disabled = eff_rr.is_positive() and GameState.balance.has_finite_internal() and (GameState.balance.lt(eff_rr) or (not GameState.ever_reached_nan and GameState.balance.lte(eff_rr)))

	for c in _cards_row.get_children(): c.queue_free()
	for c in _packs_row.get_children(): c.queue_free()

	if GameState.current_shop_stock.is_empty():
		_cards_row.add_child(UITheme.make_label("ALL SOLO RELICS OWNED — CRACK A BOOSTER PACK BELOW!", 16, UITheme.BRASS_HI, HORIZONTAL_ALIGNMENT_CENTER, 2))
	else:
		for i in range(GameState.current_shop_stock.size()):
			_cards_row.add_child(_build_shop_item_card(i, GameState.current_shop_stock[i]))
	for j in range(GameState.current_shop_packs.size()):
		_packs_row.add_child(_build_pack_card(j, GameState.current_shop_packs[j]))


func _attach_hover_tip(ctrl: Control, tip_data: Dictionary) -> void:
	ctrl.mouse_filter = Control.MOUSE_FILTER_PASS
	ctrl.mouse_entered.connect(func() -> void:
		if not MobileUI.is_touch_mode():
			AudioEngine.play_ui_hover()
			HoverTooltip.show_tip(tip_data)
	)
	ctrl.mouse_exited.connect(func() -> void:
		if not MobileUI.is_touch_mode() and not ctrl.get_global_rect().grow(-1.0).has_point(ctrl.get_global_mouse_position()):
			HoverTooltip.hide_tip()
	)
	ctrl.gui_input.connect(func(ev: InputEvent) -> void:
		if MobileUI.is_touch_inspect_tap(ev):
			AudioEngine.play_ui_hover()
			MobileUI.haptic(10)
			HoverTooltip.show_pinned(tip_data, ctrl.get_global_rect())
	)


func _build_shop_item_card(idx: int, item: Dictionary) -> Control:
	var item_kind: String = str(item.get("type", "ZODIAC"))
	var is_tablet: bool = (item_kind == "TABLET")
	var is_rune: bool = (item_kind == "RUNE")
	var sold: bool = bool(item["sold"])
	var is_locked: bool = bool(item.get("locked", false))
	var id: String = item["id"]
	var edition: String = str(item.get("edition", ""))
	var ed_def := GameData.get_edition(edition)
	var price: BigNum = item["price"]
	var lease_price: BigNum = item["lease_price"]

	var card := PanelContainer.new()
	var card_sz := Vector2(214, 206) if _is_compact_layout else Vector2(236, 220)
	card.custom_minimum_size = card_sz

	if is_locked and not sold:
		card.add_theme_stylebox_override("panel", UITheme.make_card_stock(Color("#1A1724"), Color("#94A3B8"), 7 if _is_compact_layout else 8, 5 if _is_compact_layout else 6))
		var lv := VBoxContainer.new(); lv.alignment = BoxContainer.ALIGNMENT_CENTER; lv.add_theme_constant_override("separation", 6); card.add_child(lv)
		lv.add_child(UITheme.make_label("MIRRORED HOUSE", 12, Color("#94A3B8"), HORIZONTAL_ALIGNMENT_CENTER, 1))
		lv.add_child(UITheme.make_label("LOCKED SLOT", 18, Color("#E2E8F0"), HORIZONTAL_ALIGNMENT_CENTER, 2))
		var ld := UITheme.make_label("Glass Craps sealed this slot. Reroll the shop to unseal it.", 12, UITheme.TEXT_MUTED, HORIZONTAL_ALIGNMENT_CENTER, 1)
		ld.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; lv.add_child(ld)
		var lbtn := Button.new(); lbtn.text = "LOCKED (GLASS)"; lbtn.disabled = true
		UITheme.style_button(lbtn, Color("#334155"), Color("#64748B"), Color("#CBD5E1"), 4, 12, 8, 5)
		lv.add_child(lbtn)
		return card

	var accent := UITheme.BRASS
	var rarity_tier := 0
	var evo_tier := 0
	var ed_mode := RelicCard.edition_to_shader_mode(edition)
	var title_txt := ""; var subtitle_txt := ""; var desc_txt := ""; var tip_data := {}
	var card_bg := UITheme.TERRACOTTA

	if is_tablet:
		var tdef := GameData.get_tablet(id)
		var existing := GameState.get_tablet_entry(id)
		title_txt = str(tdef["name"]) + ((" [%s]" % str(ed_def["short"])) if not ed_def.is_empty() else "")
		desc_txt = str(tdef["desc"])
		if tdef.get("is_upgrade_all", false):
			subtitle_txt = "ALL TABLETS +1 LV"; accent = Color("#4FE3FF"); evo_tier = 1
		else:
			var p: Array = tdef["pair"]
			var next_lvl := int(existing.get("level", GameState.global_tablet_levels.get(id, 0))) + 1
			subtitle_txt = "PAIR %d-%d • %s" % [p[0], p[1], ("-> LV %d" % next_lvl) if next_lvl > 1 else "NEW"]
			if not ed_def.is_empty(): accent = ed_def.get("color", accent)
			evo_tier = 2 if next_lvl >= 20 else (1 if next_lvl >= 10 else 0)
		var t_stat := GameState.get_live_status_hint("TABLET", id)
		if not ed_def.is_empty(): t_stat = "EDITION (%s): %s" % [str(ed_def["name"]), str(ed_def["desc"])]
		tip_data = {"category": "SOLO PHOENICIAN TABLET", "title": title_txt, "badge": subtitle_txt, "accent": accent, "desc": desc_txt, "status": t_stat, "footer": "Price: %s" % price.format_money()}
		card_bg = UITheme.TERRACOTTA
	elif is_rune:
		var rdef := GameData.get_rune(id)
		var rar := str(rdef.get("rarity", "COMMON"))
		rarity_tier = GameData.get_rarity_tier(rar)
		var rar_col := GameData.get_rarity_color(rar)
		accent = ed_def.get("color", rar_col) if not ed_def.is_empty() else rar_col
		title_txt = str(rdef["name"])
		subtitle_txt = "%s RUNE • %s" % [str(rdef["aett"]), rar]
		desc_txt = str(rdef["desc"])
		if rar == "EXOTIC": evo_tier = 2
		tip_data = {"category": "NORDIC RUNE • %s AETT" % str(rdef["aett"]), "title": title_txt, "badge": str(ed_def.get("name", rar)) if not ed_def.is_empty() else rar, "accent": accent, "desc": desc_txt, "status": "Stored in your Left Dock Rune Pouch until used!", "footer": "Price: %s" % price.format_money()}
		card_bg = Color("#232B3A")
	else:
		var zdef := GameData.get_zodiac(id)
		var rarity: String = str(zdef.get("rarity", "COMMON"))
		var is_exotic := GameData.is_exotic_zodiac(id)
		rarity_tier = GameData.get_rarity_tier(rarity)
		var rar_col := GameData.get_rarity_color(rarity)
		title_txt = str(zdef["name"]) + ((" [%s]" % str(ed_def["short"])) if not ed_def.is_empty() else "")
		accent = ed_def.get("color", rar_col) if not ed_def.is_empty() else rar_col
		subtitle_txt = ("EXOTIC!" if is_exotic else (("%s • %s" % [str(ed_def["name"]), rarity]) if not ed_def.is_empty() else ("%s • %s" % [rarity, str(zdef["tag"])])))
		desc_txt = str(zdef["desc"])
		if is_exotic: evo_tier = 2
		var ed_line := ("EDITION (%s): %s" % [str(ed_def["name"]), str(ed_def["desc"])]) if not ed_def.is_empty() else ("Buy: %s  •  Lease 20%%: %s" % [price.format_money(), lease_price.format_money()])
		tip_data = {"category": "%s ZODIAC • %s" % [zdef["category"], rarity], "title": str(zdef["name"]) + ((" (%s)" % str(ed_def["name"])) if not ed_def.is_empty() else ""), "badge": str(ed_def["name"]) if not ed_def.is_empty() else rarity, "accent": accent, "desc": desc_txt, "status": ed_line, "footer": "Leasing summons the Debt Collector next shop."}
		card_bg = GameData.get_category_card_bg(str(zdef.get("category", "WESTERN")))

	var card_brd: Color = accent if not sold else Color("#4A3E37")
	if sold: card_bg = Color("#1F1916")
	card.add_theme_stylebox_override("panel", UITheme.make_card_stock(card_bg, card_brd, 7 if _is_compact_layout else 8, 5 if _is_compact_layout else 6))

	if not sold and (rarity_tier > 0 or evo_tier > 0 or ed_mode > 0):
		var mat := ShaderMaterial.new()
		mat.shader = FOIL_SHADER
		mat.set_shader_parameter("rarity_tier", rarity_tier)
		mat.set_shader_parameter("evolution_tier", evo_tier)
		mat.set_shader_parameter("edition_mode", ed_mode)
		mat.set_shader_parameter("rect_size", card_sz)
		card.material = mat
	if not sold: _attach_hover_tip(card, tip_data)

	var v := VBoxContainer.new(); v.add_theme_constant_override("separation", 3); card.add_child(v)
	v.add_child(UITheme.make_label(subtitle_txt, 12, accent if not sold else UITheme.TEXT_MUTED, HORIZONTAL_ALIGNMENT_CENTER, 1))

	var art_center := CenterContainer.new(); v.add_child(art_center)
	if is_tablet or is_rune:
		var art_frame := PanelContainer.new(); art_frame.custom_minimum_size = Vector2(62, 62) if _is_compact_layout else Vector2(70, 70)
		art_frame.add_theme_stylebox_override("panel", UITheme.make_well(UITheme.WELL_DARK, accent.darkened(0.3) if is_rune else UITheme.BRASS_DARK, 3, 3)); art_center.add_child(art_frame)
		var art := GlyphArt.new(); art.custom_minimum_size = Vector2(56, 56) if _is_compact_layout else Vector2(64, 64)
		if is_rune:
			art.setup("rune", id, accent, UITheme.BRASS, false, edition)
		else:
			art.setup("phoenician", id, accent, Color("#4FE3FF"), false)
		art_frame.add_child(art)
	else:
		var art := GlyphArt.new(); art.custom_minimum_size = Vector2(112, 56) if _is_compact_layout else Vector2(128, 64); art.setup("zodiac_stamp", id, accent, UITheme.BRASS, false, edition); art_center.add_child(art)

	v.add_child(UITheme.make_label(title_txt, 16, Color("#FAF4E6") if not sold else UITheme.TEXT_MUTED, HORIZONTAL_ALIGNMENT_CENTER, 2))
	var desc_l := UITheme.make_label(desc_txt, 12, Color("#DDD3C2") if not sold else UITheme.TEXT_MUTED, HORIZONTAL_ALIGNMENT_CENTER, 1)
	desc_l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; desc_l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER; desc_l.size_flags_vertical = Control.SIZE_EXPAND_FILL; v.add_child(desc_l)

	if sold:
		v.add_child(UITheme.make_label("SOLD OUT", 16, UITheme.TEXT_MUTED, HORIZONTAL_ALIGNMENT_CENTER, 2))
	else:
		var buy_status := GameState.get_shop_item_status(idx, false)
		var is_free := bool(buy_status.get("free", false)) or price.is_zero() or GameState.has_active_zodiac("banshee")
		var buy_btn := Button.new()
		if bool(buy_status["can_buy"]):
			buy_btn.text = "CLAIM FREE!" if is_free else ("BUY %s" % price.format_money())
		else:
			buy_btn.text = ("%s (%s)" % [str(buy_status["reason"]), price.format_money()]) if str(buy_status["reason"]) in ["NEED CASH", "KEEP $1", "KEEP $10"] else str(buy_status["reason"])
		UITheme.style_button(buy_btn, UITheme.BRASS if is_free else UITheme.JADE, UITheme.BRASS_HI if is_free else Color("#6CE6AC"), UITheme.INK if is_free else Color("#FAF4E6"), 4, 12, 8, 5)
		buy_btn.disabled = not bool(buy_status["can_buy"])
		buy_btn.pressed.connect(func() -> void: _on_buy(idx, false))
		v.add_child(buy_btn)

		if not is_tablet and not is_rune:
			var lease_status := GameState.get_shop_item_status(idx, true)
			var lease_btn := Button.new()
			lease_btn.text = ("LEASE 20%% (%s)" % lease_price.format_money()) if bool(lease_status["can_buy"]) else (str(lease_status["reason"]) if str(lease_status["reason"]) in ["LOAN ACTIVE", "SLOTS FULL", "OWNED", "MAX 1 EXOTIC"] else ("LEASE %s" % lease_price.format_money()))
			UITheme.style_button(lease_btn, UITheme.OXBLOOD, Color("#FF8A85"), Color("#FAF4E6"), 4, 12, 8, 4)
			lease_btn.disabled = not bool(lease_status["can_buy"])
			lease_btn.pressed.connect(func() -> void: _on_buy(idx, true))
			v.add_child(lease_btn)
	return card


func _build_pack_card(pack_idx: int, pk: Dictionary) -> Control:
	var pid: String = pk["pack_id"]; var price: BigNum = pk["price"]; var opened: bool = bool(pk["opened"])
	var pdef := GameData.get_pack(pid); var accent: Color = pdef.get("accent", UITheme.BRASS)
	var card := PanelContainer.new(); card.custom_minimum_size = Vector2(326, 80) if _is_compact_layout else Vector2(360, 88)
	card.add_theme_stylebox_override("panel", UITheme.make_card_stock(Color("#1C1513") if opened else Color("#281F1B"), Color("#4A3E37") if opened else accent, 8 if _is_compact_layout else 10, 5 if _is_compact_layout else 6))
	if not opened:
		_attach_hover_tip(card, {"category": "SEALED BOOSTER PACK", "title": str(pdef["name"]), "badge": "PICK %d OF %d" % [int(pdef["pick_count"]), int(pdef["reveal_count"])], "accent": accent, "desc": str(pdef["desc"]), "status": "Price: %s" % price.format_money(), "footer": "Tap OPEN to unseal." if MobileUI.is_touch_mode() else "Click OPEN to unseal."})
	var h := HBoxContainer.new(); h.add_theme_constant_override("separation", 8 if _is_compact_layout else 10); card.add_child(h)
	var p_well := PanelContainer.new(); p_well.custom_minimum_size = Vector2(58, 58) if _is_compact_layout else Vector2(68, 68); p_well.add_theme_stylebox_override("panel", UITheme.make_well(UITheme.WELL_DARK, UITheme.BRASS_DARK, 3, 3)); h.add_child(p_well)
	var art := GlyphArt.new(); art.custom_minimum_size = Vector2(50, 50) if _is_compact_layout else Vector2(60, 60); art.setup("pack", pid, accent, UITheme.BRASS, false)
	art.modulate = Color(0.45, 0.42, 0.4, 0.7) if opened else Color.WHITE; p_well.add_child(art)
	var v := VBoxContainer.new(); v.size_flags_horizontal = Control.SIZE_EXPAND_FILL; v.alignment = BoxContainer.ALIGNMENT_CENTER; v.add_theme_constant_override("separation", 3); h.add_child(v)
	v.add_child(UITheme.make_label(str(pdef["name"]), 16, accent if not opened else UITheme.TEXT_MUTED, HORIZONTAL_ALIGNMENT_LEFT, 2))
	var pk_sub := "PICK %d OF %d" % [int(pdef["pick_count"]), int(pdef["reveal_count"])]
	if bool(pk.get("discounted", false)): pk_sub += " • -10% SHAMA"
	v.add_child(UITheme.make_label(pk_sub, 12, Color("#6CE6AC") if bool(pk.get("discounted", false)) else (Color("#E3D8C5") if not opened else UITheme.TEXT_MUTED), HORIZONTAL_ALIGNMENT_LEFT, 1))
	if opened:
		v.add_child(UITheme.make_label("UNSEALED", 12, UITheme.TEXT_MUTED, HORIZONTAL_ALIGNMENT_LEFT, 1))
	else:
		var st := GameState.get_pack_status(pack_idx)
		var is_free_pk := GameState.has_active_zodiac("banshee")
		var open_btn := Button.new()
		open_btn.text = ("OPEN FREE!" if is_free_pk else ("OPEN %s" % price.format_money())) if bool(st["can_buy"]) else ("%s (%s)" % [str(st["reason"]), price.format_money()])
		UITheme.style_button(open_btn, UITheme.BRASS, UITheme.BRASS_HI, UITheme.INK, 4, 12, 10, 5)
		open_btn.disabled = not bool(st["can_buy"]); open_btn.pressed.connect(func() -> void: _on_open_pack(pack_idx)); v.add_child(open_btn)
	return card


func _on_open_pack(pack_idx: int) -> void:
	HoverTooltip.hide_tip()
	var res := GameState.buy_and_open_pack(pack_idx)
	if not bool(res["ok"]):
		AudioEngine.play_loss(); _feedback_lbl.add_theme_color_override("font_color", UITheme.OXBLOOD); _feedback_lbl.text = str(res.get("reason", "Cannot open pack")); return
	AudioEngine.play_win(false); _pack_feedback_lbl.text = ""; _set_active_layer("PACK"); _refresh_pack_opener()


func _refresh_pack_opener() -> void:
	var pdef := GameData.get_pack(GameState.active_pack_id)
	_pack_title_lbl.text = "%s UNSEALED!" % str(pdef.get("name", "PACK"))
	_pack_sub_lbl.text = "PICKS REMAINING: %d  •  %s ANY CARD TO INSPECT ABILITY" % [GameState.active_pack_picks_left, "TAP" if MobileUI.is_touch_mode() else "HOVER"]
	for c in _pack_choices_row.get_children(): c.queue_free()
	for i in range(GameState.active_pack_choices.size()):
		_pack_choices_row.add_child(_build_pack_choice_card(i, GameState.active_pack_choices[i]))


func _build_pack_choice_card(choice_idx: int, ch: Dictionary) -> Control:
	var kind: String = str(ch.get("type", "ZODIAC"))
	var is_tablet: bool = (kind == "TABLET")
	var is_rune: bool = (kind == "RUNE")
	var id: String = ch["id"]
	var edition: String = str(ch.get("edition", "")); var ed_def := GameData.get_edition(edition)
	var claimed: bool = bool(ch["claimed"]); var bonus_lvls: int = int(ch.get("bonus_levels", 1))
	var title_txt := ""; var sub_txt := ""; var desc_txt := ""; var accent := UITheme.BRASS
	var rarity_tier := 0; var evo_tier := 0; var ed_mode := RelicCard.edition_to_shader_mode(edition)
	var bg_col := UITheme.TERRACOTTA

	if is_tablet:
		var tdef := GameData.get_tablet(id); var existing := GameState.get_tablet_entry(id)
		title_txt = str(tdef["name"]) + ((" [%s]" % str(ed_def["short"])) if not ed_def.is_empty() else "")
		desc_txt = str(tdef["desc"])
		if tdef.get("is_upgrade_all", false): sub_txt = "ALL TABLETS +1 LV"; accent = Color("#4FE3FF"); evo_tier = 1
		else:
			var p: Array = tdef["pair"]
			sub_txt = ("PAIR %d-%d (+%d LV!)" % [p[0], p[1], bonus_lvls]) if not existing.is_empty() else ("PAIR %d-%d" % [p[0], p[1]])
			if not ed_def.is_empty(): accent = ed_def.get("color", accent)
			var nl := int(existing.get("level", 0)) + bonus_lvls
			evo_tier = 2 if nl >= 20 else (1 if nl >= 10 else 0)
		bg_col = UITheme.TERRACOTTA
	elif is_rune:
		var rdef := GameData.get_rune(id); var rar := str(rdef.get("rarity", "COMMON"))
		rarity_tier = GameData.get_rarity_tier(rar); var rar_col := GameData.get_rarity_color(rar)
		title_txt = str(rdef["name"]); desc_txt = str(rdef["desc"])
		sub_txt = "%s • %s" % [str(rdef["aett"]), rar]
		accent = ed_def.get("color", rar_col) if not ed_def.is_empty() else rar_col
		evo_tier = 2 if rar == "EXOTIC" else 0
		bg_col = Color("#232B3A")
	else:
		var zdef := GameData.get_zodiac(id); var rar := str(zdef.get("rarity", "COMMON"))
		rarity_tier = GameData.get_rarity_tier(rar); var rar_col := GameData.get_rarity_color(rar)
		title_txt = str(zdef["name"]) + ((" [%s]" % str(ed_def["short"])) if not ed_def.is_empty() else "")
		desc_txt = str(zdef["desc"]); sub_txt = str(ed_def["name"]) if not ed_def.is_empty() else rar
		accent = ed_def.get("color", rar_col) if not ed_def.is_empty() else rar_col
		evo_tier = 2 if GameData.is_exotic_zodiac(id) else 0
		bg_col = GameData.get_category_card_bg(str(zdef.get("category", "WESTERN")))

	var card := PanelContainer.new(); var p_sz := Vector2(164, 240) if _is_compact_layout else Vector2(174, 276); card.custom_minimum_size = p_sz
	card.add_theme_stylebox_override("panel", UITheme.make_card_stock(Color("#1E1816") if claimed else bg_col, Color("#4A3E37") if claimed else accent, 8 if _is_compact_layout else 10, 8 if _is_compact_layout else 10))
	if not claimed and (rarity_tier > 0 or evo_tier > 0 or ed_mode > 0):
		var mat := ShaderMaterial.new(); mat.shader = FOIL_SHADER
		mat.set_shader_parameter("rarity_tier", rarity_tier)
		mat.set_shader_parameter("evolution_tier", evo_tier)
		mat.set_shader_parameter("edition_mode", ed_mode)
		mat.set_shader_parameter("rect_size", p_sz); card.material = mat
	if not claimed:
		var hint_s := ("EDITION: %s" % str(ed_def["desc"])) if not ed_def.is_empty() else ("Stored in your Rune Pouch!" if is_rune else GameState.get_live_status_hint("TABLET" if is_tablet else "ZODIAC", id))
		_attach_hover_tip(card, {"category": "PACK PULL • %s" % kind, "title": title_txt, "badge": sub_txt, "accent": accent, "desc": desc_txt, "status": hint_s, "footer": "Free claim from unsealed Booster Pack!"})

	var v := VBoxContainer.new(); v.add_theme_constant_override("separation", 4 if _is_compact_layout else 6); card.add_child(v)
	v.add_child(UITheme.make_label(sub_txt, 12, accent if not claimed else UITheme.TEXT_MUTED, HORIZONTAL_ALIGNMENT_CENTER, 1))
	var ac := CenterContainer.new(); v.add_child(ac)
	if is_tablet or is_rune:
		var af := PanelContainer.new(); af.custom_minimum_size = Vector2(62, 62) if _is_compact_layout else Vector2(70, 70); af.add_theme_stylebox_override("panel", UITheme.make_well(UITheme.WELL_DARK, accent.darkened(0.3) if is_rune else UITheme.BRASS_DARK, 3, 3)); ac.add_child(af)
		var art := GlyphArt.new(); art.custom_minimum_size = Vector2(56, 56) if _is_compact_layout else Vector2(64, 64)
		if is_rune: art.setup("rune", id, accent, UITheme.BRASS, false, edition)
		else: art.setup("phoenician", id, accent, Color("#4FE3FF"), false)
		af.add_child(art)
	else:
		var art := GlyphArt.new(); art.custom_minimum_size = Vector2(112, 56) if _is_compact_layout else Vector2(128, 64); art.setup("zodiac_stamp", id, accent, UITheme.BRASS, false, edition); ac.add_child(art)
	v.add_child(UITheme.make_label(title_txt, 16, Color("#FAF4E6") if not claimed else UITheme.TEXT_MUTED, HORIZONTAL_ALIGNMENT_CENTER, 2))
	var dl := UITheme.make_label(desc_txt, 12, Color("#DDD3C2") if not claimed else UITheme.TEXT_MUTED, HORIZONTAL_ALIGNMENT_CENTER, 1); dl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; dl.size_flags_vertical = Control.SIZE_EXPAND_FILL; v.add_child(dl)
	if claimed:
		v.add_child(UITheme.make_label("CLAIMED!", 12, Color("#6CE6AC"), HORIZONTAL_ALIGNMENT_CENTER, 1))
	else:
		var take_btn := Button.new(); take_btn.text = "TAKE"; UITheme.style_button(take_btn, UITheme.JADE, Color("#6CE6AC"), Color("#FAF4E6"), 4, 12, 10, 7); take_btn.pressed.connect(func() -> void: _on_claim_pack_choice(choice_idx)); v.add_child(take_btn)
	return card


func _on_claim_pack_choice(choice_idx: int) -> void:
	HoverTooltip.hide_tip()
	var res := GameState.claim_pack_choice(choice_idx)
	if not bool(res["ok"]): AudioEngine.play_loss(); _pack_feedback_lbl.text = str(res.get("reason", "Cannot claim")); return
	AudioEngine.play_trigger_tick(4)
	if bool(res["done"]):
		_set_active_layer("SHOP"); _feedback_lbl.add_theme_color_override("font_color", Color("#6CE6AC")); _feedback_lbl.text = "Pack claimed! Added to your active rack."; _refresh_shop_view()
	else: _refresh_pack_opener()

func _on_skip_pack() -> void:
	HoverTooltip.hide_tip(); AudioEngine.play_ui_click(); GameState.skip_pack_choices(); _set_active_layer("SHOP"); _refresh_shop_view()


func _unhandled_input(event: InputEvent) -> void:
	if not visible: return
	if get_viewport() and get_viewport().gui_get_focus_owner() is LineEdit: return
	if event is InputEventKey and event.pressed and not event.echo:
		if _shop_layer.visible:
			if event.keycode == KEY_R:
				_on_reroll()
				get_viewport().set_input_as_handled()
			elif event.keycode == KEY_SPACE or event.keycode == KEY_ENTER:
				_on_close()
				get_viewport().set_input_as_handled()
			elif event.keycode >= KEY_1 and event.keycode <= KEY_3:
				_on_buy(int(event.keycode) - KEY_1, false)
				get_viewport().set_input_as_handled()
		elif _pack_layer.visible:
			if event.keycode >= KEY_1 and event.keycode <= KEY_4:
				var idx: int = int(event.keycode) - KEY_1
				if idx < GameState.active_pack_choices.size():
					_on_claim_pack_choice(idx)
				get_viewport().set_input_as_handled()
			elif event.keycode == KEY_SPACE or event.keycode == KEY_ENTER:
				_on_skip_pack()
				get_viewport().set_input_as_handled()

func _on_buy(idx: int, lease: bool) -> void:
	HoverTooltip.hide_tip()
	var res := GameState.buy_shop_item(idx, lease)
	if bool(res["ok"]):
		if lease: AudioEngine.play_debt_sting(); _feedback_lbl.add_theme_color_override("font_color", UITheme.OXBLOOD); _feedback_lbl.text = "Leased! The Debt Collector awaits at your next Shop Cycle."
		else: AudioEngine.play_win(false); _feedback_lbl.add_theme_color_override("font_color", Color("#6CE6AC")); _feedback_lbl.text = "Purchased! Added to your active rack."
		_refresh_shop_view()
	else:
		AudioEngine.play_loss(); _feedback_lbl.add_theme_color_override("font_color", UITheme.OXBLOOD); _feedback_lbl.text = str(res.get("reason", "Cannot purchase"))

func _on_reroll() -> void:
	HoverTooltip.hide_tip()
	if GameState.reroll_shop(): AudioEngine.play_chip(4); _feedback_lbl.add_theme_color_override("font_color", Color("#4FE3FF")); _feedback_lbl.text = "Fresh stock & packs rolled!"; _refresh_shop_view()

func _on_close() -> void:
	HoverTooltip.hide_tip(); AudioEngine.play_ui_click(); visible = false; _shop_layer.visible = false; _pack_layer.visible = false; _debt_layer.visible = false; GameState.close_shop(); shop_closed.emit()
