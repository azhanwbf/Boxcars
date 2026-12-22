class_name CatalogueModal
extends Control

# ==============================================================================
# BOXCARS 1.0.0b2 — 3-Tab Catalogue Modal
# Tab 1: COLLECTION (90 Zodiacs across 6 Systems + Exotics, 24 Nordic Runes, 21 Tablets)
# Tab 2: PROFILE & RUNS (Social Player Profile Card + Career Stats + Run History)
# Tab 3: TROPHIES (Dynamic Milestone Browser — ORION, ORION+, ORION++ & Omnipotence!)
# ==============================================================================

signal closed()

const TROPHIES_PER_PAGE := 30
const FOIL_SHADER: Shader = preload("res://shaders/card_foil.gdshader")

var _panel: PanelContainer
var _scroll: ScrollContainer
var _tab_btns: Dictionary = {}
var _content_box: VBoxContainer
var _subtitle_lbl: Label
var _active_tab: String = "COLLECTION"

# Fast filterable / paginated Trophy Browser state (1,001 achievements @ 120fps!)
var _trophy_filter: String = "ALL"
var _trophy_query: String = ""
var _trophy_page: int = 0
var _trophy_filter_btns: Dictionary = {}
var _trophy_page_lbl_top: Label
var _trophy_page_lbl_bot: Label
var _trophy_prev_top: Button
var _trophy_next_top: Button
var _trophy_prev_bot: Button
var _trophy_next_bot: Button
var _trophy_grid: GridContainer
var _trophy_empty_lbl: Label


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	visible = false
	_build_ui()
	get_viewport().size_changed.connect(_sync_layout)
	SaveManager.settings_changed.connect(func(k: String) -> void:
		if k == "touch_mode":
			_sync_layout()
			if visible:
				_refresh()
	)
	call_deferred("_sync_layout")


func _sync_layout() -> void:
	if _panel and get_viewport():
		MobileUI.fit_panel_to_viewport(_panel, get_viewport(), 1060.0, 680.0, 20.0, 14.0)


func _build_ui() -> void:
	var dim := ColorRect.new()
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.color = Color(0.05, 0.04, 0.04, 0.86)
	add_child(dim)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)

	_panel = PanelContainer.new()
	_panel.custom_minimum_size = Vector2(1060, 680)
	_panel.add_theme_stylebox_override("panel", UITheme.make_panel(
		UITheme.WOOD_DARK, UITheme.BRASS, 6, 4, 16, 12, 8
	))
	center.add_child(_panel)

	var root_v := VBoxContainer.new()
	root_v.add_theme_constant_override("separation", 10)
	_panel.add_child(root_v)

	# Header
	var head := HBoxContainer.new()
	head.add_theme_constant_override("separation", 10)
	root_v.add_child(head)

	var title_v := VBoxContainer.new()
	title_v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(title_v)
	title_v.add_child(UITheme.make_label("BOXCARS CATALOGUE", 24, UITheme.BRASS_HI, HORIZONTAL_ALIGNMENT_LEFT, 2))
	_subtitle_lbl = UITheme.make_label("ZODIACS • TABLETS • RUNS • TROPHIES", 12, Color("#4FE3FF"), HORIZONTAL_ALIGNMENT_LEFT, 1)
	title_v.add_child(_subtitle_lbl)

	for spec in [
		["COLLECTION", "COLLECTION"],
		["RUNS", "PROFILE & RUNS"],
		["TROPHIES", "TROPHIES"],
	]:
		var b := Button.new()
		b.text = spec[1]
		var tab_key: String = spec[0]
		b.pressed.connect(func() -> void:
			AudioEngine.play_ui_click()
			HoverTooltip.hide_tip()
			_active_tab = tab_key
			_refresh()
		)
		head.add_child(b)
		_tab_btns[tab_key] = b

	var close_btn := Button.new()
	close_btn.text = "CLOSE ✕"
	UITheme.style_button(close_btn, UITheme.OXBLOOD, Color("#FF8A85"), Color("#FAF4E6"), 5, 16, 14, 8)
	close_btn.pressed.connect(func() -> void:
		AudioEngine.play_ui_click()
		HoverTooltip.hide_tip()
		visible = false
		closed.emit()
	)
	head.add_child(close_btn)

	# Scrollable Content Well
	var scroll_well := PanelContainer.new()
	scroll_well.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll_well.add_theme_stylebox_override("panel", UITheme.make_well(UITheme.WELL_DARK, UITheme.BRASS_DARK, 12, 12))
	root_v.add_child(scroll_well)

	_scroll = ScrollContainer.new()
	_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	scroll_well.add_child(_scroll)

	_content_box = VBoxContainer.new()
	_content_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_content_box.add_theme_constant_override("separation", 12)
	_scroll.add_child(_content_box)


func open(tab: String = "COLLECTION") -> void:
	_active_tab = tab
	visible = true
	_sync_layout()
	_refresh()


func _refresh() -> void:
	_subtitle_lbl.text = "%d/%d ZODIACS • %d/%d RUNES • %d/21 TABLETS • %d RUNS • %d/%d TROPHIES" % [
		SaveManager.discovered_zodiacs.size(), GameData.ZODIACS.size(),
		SaveManager.discovered_runes.size(), GameData.NORDIC_RUNES.size(),
		SaveManager.discovered_tablets.size(),
		SaveManager.run_history.size(), SaveManager.get_unlocked_count(), GameData.TROPHIES.size()
	]

	for k in _tab_btns.keys():
		var active: bool = (str(k) == _active_tab)
		UITheme.style_button(
			_tab_btns[k],
			UITheme.BRASS if active else UITheme.WOOD_MID,
			UITheme.BRASS_HI if active else UITheme.BRASS_DARK,
			UITheme.INK if active else Color("#FAF4E6"),
			5, 12, 12, 8
		)

	for c in _content_box.get_children():
		c.queue_free()

	match _active_tab:
		"COLLECTION": _render_collection()
		"RUNS": _render_runs()
		"TROPHIES": _render_trophies()


func _render_collection() -> void:
	var panel_w := _panel.custom_minimum_size.x if _panel else 1060.0
	var inner_w := maxf(360.0, panel_w - 72.0)
	var z_cols := clampi(int(floor((inner_w + 8.0) / 198.0)), 2, 5)

	# 1. ZODIACS SECTION (90 Total — Grouped by 6 Color Systems + Secret Exotics!)
	_content_box.add_child(UITheme.make_label(
		"ZODIACS (%d/%d DISCOVERED) — STICKER SHOWS HIGHEST CRAPS BEATEN" % [SaveManager.discovered_zodiacs.size(), GameData.ZODIACS.size()],
		16, UITheme.BRASS_HI, HORIZONTAL_ALIGNMENT_LEFT, 2
	))

	var cat_sections := [
		["WESTERN",  "BLUE — WESTERN ZODIACS (MULT & SCALING)"],
		["CHINESE",  "RED — CHINESE ZODIACS (DICE MANIPULATION)"],
		["VEDIC",    "ORANGE — VEDIC ZODIACS (COPYING & RETRIGGERS)"],
		["CELTIC",   "GREEN — CELTIC ZODIACS (DIRECT ECONOMY)"],
		["EGYPTIAN", "YELLOW — EGYPTIAN ZODIACS (PROTECTION & STREAKS)"],
		["MAYAN",    "PURPLE — MAYAN ZODIACS (TABLETS & NORDIC RUNES)"],
		["EXOTIC",   "SECRET EXOTIC CAPSTONES (UNLOCK VIA UNSEEDED RITUALS)"],
	]

	for sec in cat_sections:
		var cat_key: String = sec[0]
		var sec_title: String = sec[1]
		var list: Array = []
		for z in GameData.ZODIACS:
			var is_ex := GameData.is_exotic_zodiac(str(z["id"]))
			if cat_key == "EXOTIC":
				if is_ex: list.append(z)
			else:
				if not is_ex and str(z["category"]) == cat_key: list.append(z)
		if list.is_empty(): continue

		var hdr_col := Color("#F472B6") if cat_key == "EXOTIC" else GameData.get_category_color(cat_key)
		_content_box.add_child(UITheme.make_label(sec_title, 13, hdr_col, HORIZONTAL_ALIGNMENT_LEFT, 1))

		var zgrid := GridContainer.new()
		zgrid.columns = z_cols
		zgrid.add_theme_constant_override("h_separation", 8)
		zgrid.add_theme_constant_override("v_separation", 8)
		_content_box.add_child(zgrid)

		for z in list:
			var zid: String = str(z["id"])
			var is_ex := GameData.is_exotic_zodiac(zid)
			var ex_unlocked := SaveManager.is_exotic_unlocked(zid)
			var found := SaveManager.discovered_zodiacs.has(zid) and ex_unlocked
			var st_idx := SaveManager.get_zodiac_sticker(zid)
			var rar_col := GameData.get_rarity_color(str(z["rarity"]))
			var card := PanelContainer.new()
			card.custom_minimum_size = Vector2(190, 114)
			card.add_theme_stylebox_override("panel", UITheme.make_card_stock(
				GameData.get_category_card_bg(str(z["category"])) if found else Color("#181312"),
				rar_col if found else (Color("#582848") if is_ex else Color("#3D3028")), 8, 6
			))
			if found and is_ex:
				var fmat := ShaderMaterial.new()
				fmat.shader = FOIL_SHADER
				fmat.set_shader_parameter("rarity_tier", 3)
				fmat.set_shader_parameter("evolution_tier", 2)
				fmat.set_shader_parameter("edition_mode", 0)
				fmat.set_shader_parameter("rect_size", Vector2(190, 114))
				card.material = fmat

			var v := VBoxContainer.new()
			v.alignment = BoxContainer.ALIGNMENT_CENTER
			v.add_theme_constant_override("separation", 4)
			card.add_child(v)

			var top_r := HBoxContainer.new()
			v.add_child(top_r)
			var nm := UITheme.make_label(str(z["name"]) if found else "???", 12, Color("#FAF4E6") if found else UITheme.TEXT_MUTED, HORIZONTAL_ALIGNMENT_LEFT, 1)
			nm.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			top_r.add_child(nm)

			if st_idx >= 0:
				var cdef := GameData.get_craps_by_idx(st_idx)
				var st_col: Color = cdef["accent"]
				top_r.add_child(UITheme.make_pill(str(cdef["short"]), st_col.darkened(0.35), st_col, Color("#FAF4E6"), 12))
			else:
				var tag_s := str(z["rarity"]).substr(0, 3) if found else ("SEALED" if (is_ex and not ex_unlocked) else "LOCK")
				top_r.add_child(UITheme.make_label(tag_s, 12, rar_col if found else (Color("#F472B6") if is_ex else Color("#594940")), HORIZONTAL_ALIGNMENT_RIGHT, 1))

			var ac := CenterContainer.new()
			v.add_child(ac)
			var art := GlyphArt.new()
			art.custom_minimum_size = Vector2(128, 64)
			art.setup("zodiac_stamp", zid, z["color"], UITheme.BRASS, false, "")
			if not found:
				art.modulate = Color(0.14, 0.12, 0.18, 0.55)
			ac.add_child(art)

			var tip_d: Dictionary = {}
			if found:
				var sticker_txt := ("Max Sticker: %s" % str(GameData.get_craps_by_idx(st_idx)["name"])) if st_idx >= 0 else "No Craps win sticker yet (clear Pass 10 holding this Zodiac!)"
				tip_d = {
					"category": "%s ZODIAC • %s" % [str(z["category"]), str(z["rarity"])],
					"title": str(z["name"]), "badge": str(z["tag"]), "accent": rar_col,
					"desc": str(z["desc"]), "status": sticker_txt, "footer": "Base Price: $%d" % int(z["base_price"]),
				}
			elif is_ex and not ex_unlocked:
				tip_d = {
					"category": "%s SECRET EXOTIC" % str(z["category"]),
					"title": "??? [SEALED EXOTIC]", "badge": "LOCKED", "accent": Color("#F472B6"),
					"desc": "Awakened only by completing its secret ritual during an unseeded run.",
					"status": "Remains locked out of shops & packs until awakened.", "footer": "Unseeded Runs Only",
				}
			if not tip_d.is_empty():
				card.mouse_filter = Control.MOUSE_FILTER_PASS
				card.mouse_entered.connect(func() -> void:
					if not MobileUI.is_touch_mode(): HoverTooltip.show_tip(tip_d)
				)
				card.mouse_exited.connect(func() -> void:
					if not MobileUI.is_touch_mode(): HoverTooltip.hide_tip()
				)
				card.gui_input.connect(func(ev: InputEvent) -> void:
					if MobileUI.is_touch_inspect_tap(ev):
						MobileUI.haptic(10)
						HoverTooltip.show_pinned(tip_d, card.get_global_rect())
				)

			zgrid.add_child(card)

	# 2. NORDIC RUNES SECTION (24 Elder Futhark Runes — 3 Aettir)
	_content_box.add_child(UITheme.make_label(
		"NORDIC RUNES (%d/%d DISCOVERED) — ZODIAC • TABLET • DICE AETTIR" % [SaveManager.discovered_runes.size(), GameData.NORDIC_RUNES.size()],
		16, Color("#7EE8FA"), HORIZONTAL_ALIGNMENT_LEFT, 2
	))

	var rgrid := GridContainer.new()
	rgrid.columns = clampi(int(floor((inner_w + 8.0) / 124.0)), 3, 8)
	rgrid.add_theme_constant_override("h_separation", 8)
	rgrid.add_theme_constant_override("v_separation", 8)
	_content_box.add_child(rgrid)

	for r in GameData.NORDIC_RUNES:
		var rid: String = str(r["id"])
		var r_unlocked := SaveManager.is_rune_unlocked(rid)
		var found := SaveManager.discovered_runes.has(rid) and r_unlocked
		var ed := GameData.get_edition(str(r["edition"]))
		var rcol: Color = ed.get("color", GameData.get_rarity_color(str(r["rarity"]))) if not ed.is_empty() else GameData.get_rarity_color(str(r["rarity"]))
		var rcard := PanelContainer.new()
		rcard.custom_minimum_size = Vector2(116, 116)
		rcard.add_theme_stylebox_override("panel", UITheme.make_card_stock(
			Color("#232B3A") if found else Color("#181312"),
			rcol if found else Color("#3D3028"), 5, 5
		))
		var rv := VBoxContainer.new()
		rv.alignment = BoxContainer.ALIGNMENT_CENTER
		rv.add_theme_constant_override("separation", 3)
		rcard.add_child(rv)
		rv.add_child(UITheme.make_label(str(r["name"]) if found else "???", 11, Color("#FAF4E6") if found else UITheme.TEXT_MUTED, HORIZONTAL_ALIGNMENT_CENTER, 1))
		var rac := CenterContainer.new(); rv.add_child(rac)
		var rart := GlyphArt.new(); rart.custom_minimum_size = Vector2(64, 64)
		rart.setup("rune", rid, rcol, UITheme.BRASS, false, str(r["edition"]))
		if not found: rart.modulate = Color(0.20, 0.20, 0.24, 0.60)
		rac.add_child(rart)
		rv.add_child(UITheme.make_label(str(r["aett"]) if found else ("SEALED" if not r_unlocked else "LOCK"), 10, rcol if found else UITheme.TEXT_MUTED, HORIZONTAL_ALIGNMENT_CENTER, 1))

		if found:
			var tip_r := {
				"category": "NORDIC RUNE • %s AETT • %s" % [str(r["aett"]), str(r["rarity"])],
				"title": str(r["name"]), "badge": str(ed.get("name", "")) if not ed.is_empty() else str(r["rarity"]),
				"accent": rcol, "desc": str(r["desc"]),
				"status": "Applies to %s" % str(r["aett"]), "footer": "Base Price: $%d" % int(r["base_price"]),
			}
			rcard.mouse_filter = Control.MOUSE_FILTER_PASS
			rcard.mouse_entered.connect(func() -> void:
				if not MobileUI.is_touch_mode(): HoverTooltip.show_tip(tip_r)
			)
			rcard.mouse_exited.connect(func() -> void:
				if not MobileUI.is_touch_mode(): HoverTooltip.hide_tip()
			)
			rcard.gui_input.connect(func(ev: InputEvent) -> void:
				if MobileUI.is_touch_inspect_tap(ev):
					MobileUI.haptic(10)
					HoverTooltip.show_pinned(tip_r, rcard.get_global_rect())
			)
		rgrid.add_child(rcard)

	# 3. PHOENICIAN TABLETS SECTION (with Craps Completion Stickers!)
	_content_box.add_child(UITheme.make_label(
		"PHOENICIAN TABLETS (%d/21 DISCOVERED) — STICKER SHOWS HIGHEST CRAPS BEATEN" % SaveManager.discovered_tablets.size(),
		16, Color("#4FE3FF"), HORIZONTAL_ALIGNMENT_LEFT, 2
	))

	var tgrid := GridContainer.new()
	tgrid.columns = clampi(int(floor((inner_w + 8.0) / 124.0)), 3, 8)
	tgrid.add_theme_constant_override("h_separation", 8)
	tgrid.add_theme_constant_override("v_separation", 8)
	_content_box.add_child(tgrid)

	for t in GameData.TABLETS:
		if t.get("is_upgrade_all", false): continue
		var tid: String = str(t["id"])
		var found := SaveManager.discovered_tablets.has(tid)
		var st_idx := SaveManager.get_tablet_sticker(tid)
		var card := PanelContainer.new()
		card.custom_minimum_size = Vector2(116, 116)
		card.add_theme_stylebox_override("panel", UITheme.make_card_stock(
			UITheme.TERRACOTTA if found else Color("#181312"),
			UITheme.BRASS if found else Color("#3D3028"), 5, 5
		))
		var v := VBoxContainer.new()
		v.alignment = BoxContainer.ALIGNMENT_CENTER
		v.add_theme_constant_override("separation", 3)
		card.add_child(v)

		var pair: Array = t["pair"]
		v.add_child(UITheme.make_label("%s %d-%d" % [t["name"], pair[0], pair[1]] if found else "??? %d-%d" % [pair[0], pair[1]], 11, Color("#FAF4E6") if found else UITheme.TEXT_MUTED, HORIZONTAL_ALIGNMENT_CENTER, 1))

		var ac := CenterContainer.new()
		v.add_child(ac)
		var art := GlyphArt.new()
		art.custom_minimum_size = Vector2(64, 64)
		art.setup("phoenician", tid, UITheme.BRASS_HI, Color("#4FE3FF"), false)
		if not found: art.modulate = Color(0.22, 0.20, 0.20, 0.65)
		ac.add_child(art)

		if st_idx >= 0:
			var cdef := GameData.get_craps_by_idx(st_idx)
			v.add_child(UITheme.make_label(str(cdef["short"]), 10, cdef["accent"], HORIZONTAL_ALIGNMENT_CENTER, 1))
		else:
			v.add_child(UITheme.make_label("--" if found else "LOCK", 10, UITheme.TEXT_MUTED, HORIZONTAL_ALIGNMENT_CENTER, 1))

		if found:
			var st_txt := ("Max Sticker: %s" % str(GameData.get_craps_by_idx(st_idx)["name"])) if st_idx >= 0 else "No Craps win sticker yet."
			var tip_t := {
				"category": "PHOENICIAN TABLET • PAIR %d-%d" % [pair[0], pair[1]],
				"title": str(t["name"]), "badge": "PAIR %d-%d" % [pair[0], pair[1]], "accent": UITheme.BRASS_HI,
				"desc": str(t["desc"]), "status": st_txt, "footer": "Base Price: $%d" % int(t["base_price"]),
			}
			card.mouse_filter = Control.MOUSE_FILTER_PASS
			card.mouse_entered.connect(func() -> void:
				if not MobileUI.is_touch_mode(): HoverTooltip.show_tip(tip_t)
			)
			card.mouse_exited.connect(func() -> void:
				if not MobileUI.is_touch_mode(): HoverTooltip.hide_tip()
			)
			card.gui_input.connect(func(ev: InputEvent) -> void:
				if MobileUI.is_touch_inspect_tap(ev):
					MobileUI.haptic(10)
					HoverTooltip.show_pinned(tip_t, card.get_global_rect())
			)

		tgrid.add_child(card)


func _render_runs() -> void:
	_render_profile_card()

	_content_box.add_child(UITheme.make_label(
		"RUN HISTORY (%d LOGGED)" % SaveManager.run_history.size(),
		16, UITheme.BRASS_HI, HORIZONTAL_ALIGNMENT_LEFT, 2
	))

	if SaveManager.run_history.is_empty():
		var el := UITheme.make_label("No completed runs yet. Step up to the felt!", 16, UITheme.TEXT_MUTED, HORIZONTAL_ALIGNMENT_CENTER, 2)
		el.custom_minimum_size = Vector2(0, 96)
		_content_box.add_child(el)
		return

	var hdr := HBoxContainer.new()
	hdr.add_theme_constant_override("separation", 8)
	for spec in [["DATE", 122], ["OUTCOME", 132], ["DIE", 94], ["CRAPS", 124], ["PASS", 50], ["FINAL", 102], ["PEAK", 102], ["SEED", 98]]:
		var l := UITheme.make_label(spec[0], 12, UITheme.TEXT_MUTED, HORIZONTAL_ALIGNMENT_LEFT, 1)
		l.custom_minimum_size = Vector2(spec[1], 20)
		hdr.add_child(l)
	_content_box.add_child(hdr)

	for entry in SaveManager.run_history:
		var is_win: bool = (str(entry.get("outcome", "")) in ["PASS MASTER", "GOD SLAYER", "BEYOND INFINITY (NaN)"])
		var is_seeded: bool = bool(entry.get("seeded", false)) or str(entry.get("craps", "")).contains("[SEEDED]")
		var row_bg := Color("#2B2318") if is_seeded else (Color("#1B3328") if is_win else Color("#331B1E"))
		var row_bd := UITheme.BRASS_DARK if is_seeded else (UITheme.BRASS if is_win else UITheme.OXBLOOD)
		var row_p := PanelContainer.new()
		row_p.add_theme_stylebox_override("panel", UITheme.make_panel(row_bg, row_bd, 5, 2, 10, 6, 2))
		var rh := HBoxContainer.new()
		rh.add_theme_constant_override("separation", 8)
		row_p.add_child(rh)

		var die_name := str(GameData.get_starter_die(str(entry.get("starter_die", "ivory"))).get("name", "IVORY")).replace(" DIE", "")
		var vals := [
			[str(entry.get("date", "-")), 122, Color("#D9CBB8")],
			[str(entry.get("outcome", "BUSTED")), 132, UITheme.BRASS_HI if is_win else UITheme.OXBLOOD],
			[die_name, 94, Color("#FAF4E6")],
			[str(entry.get("craps", entry.get("difficulty", "IVORY"))), 124, Color("#FAD987") if is_seeded else Color("#4FE3FF")],
			["P%d" % int(entry.get("passe", 1)), 50, UITheme.BRASS_HI],
			[str(entry.get("final_cash", GameData.format_money(entry.get("final_balance", 0)))), 102, Color("#6CE6AC") if is_win else Color("#FAF4E6")],
			[str(entry.get("peak_cash", GameData.format_money(entry.get("peak_balance", 0)))), 102, Color("#4FE3FF")],
			[str(entry.get("seed", "-")), 98, UITheme.BRASS],
		]
		for item in vals:
			var l := UITheme.make_label(item[0], 12, item[2], HORIZONTAL_ALIGNMENT_LEFT, 1)
			l.custom_minimum_size = Vector2(item[1], 22)
			l.clip_text = true
			l.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
			rh.add_child(l)
		_content_box.add_child(row_p)


func _render_profile_card() -> void:
	var panel_w := _panel.custom_minimum_size.x if _panel else 1060.0
	var inner_w := maxf(360.0, panel_w - 72.0)

	var card := PanelContainer.new()
	card.add_theme_stylebox_override("panel", UITheme.make_card_stock(Color("#1A1524"), UITheme.BRASS, 14, 12))
	_content_box.add_child(card)

	var root_v := VBoxContainer.new()
	root_v.add_theme_constant_override("separation", 10)
	card.add_child(root_v)

	# 1. PROFILE HEADER (Avatar Die Switcher + Editable Username + Rank Badge)
	var hdr := HBoxContainer.new()
	hdr.add_theme_constant_override("separation", 14)
	root_v.add_child(hdr)

	var av_box := VBoxContainer.new()
	av_box.alignment = BoxContainer.ALIGNMENT_CENTER
	av_box.add_theme_constant_override("separation", 3)
	hdr.add_child(av_box)

	var av_frame := PanelContainer.new()
	av_frame.custom_minimum_size = Vector2(68, 68)
	av_frame.mouse_filter = Control.MOUSE_FILTER_STOP
	av_frame.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	av_frame.add_theme_stylebox_override("panel", UITheme.make_panel(Color("#261D36"), UITheme.BRASS_HI, 8, 3, 6, 6, 3))
	av_box.add_child(av_frame)

	var av_art := GlyphArt.new()
	av_art.custom_minimum_size = Vector2(52, 52)
	av_art.mouse_filter = Control.MOUSE_FILTER_IGNORE
	av_art.setup("starter_die", SaveManager.get_profile_avatar_die())
	av_frame.add_child(av_art)

	var av_hint := UITheme.make_label("TAP DIE", 10, Color("#C49BFF"), HORIZONTAL_ALIGNMENT_CENTER, 1)
	av_box.add_child(av_hint)

	av_frame.gui_input.connect(func(ev: InputEvent) -> void:
		if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT:
			AudioEngine.play_ui_click()
			var nxt_die := SaveManager.cycle_profile_avatar_die()
			av_art.setup("starter_die", nxt_die)
			av_hint.text = str(GameData.get_starter_die(nxt_die).get("name", "DIE")).replace(" DIE", "")
	)

	var id_v := VBoxContainer.new()
	id_v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	id_v.alignment = BoxContainer.ALIGNMENT_CENTER
	id_v.add_theme_constant_override("separation", 5)
	hdr.add_child(id_v)

	var name_row := HBoxContainer.new()
	name_row.add_theme_constant_override("separation", 8)
	id_v.add_child(name_row)

	var name_edit := LineEdit.new()
	name_edit.text = SaveManager.get_profile_username()
	name_edit.placeholder_text = "HIGH ROLLER"
	name_edit.max_length = 18
	name_edit.custom_minimum_size = Vector2(220, 34)
	name_edit.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var ne_spec := UITheme.resolve_pixel_font(16)
	name_edit.add_theme_font_override("font", ne_spec[0])
	name_edit.add_theme_font_size_override("font_size", ne_spec[1])
	name_edit.add_theme_color_override("font_color", Color("#FAF4E6"))
	name_edit.add_theme_stylebox_override("normal", UITheme.make_well(Color("#120E19"), UITheme.BRASS_DARK, 10, 4))
	name_edit.add_theme_stylebox_override("focus", UITheme.make_well(Color("#191326"), UITheme.BRASS_HI, 10, 4))
	name_row.add_child(name_edit)

	var rank_str := SaveManager.get_profile_rank_title()
	var rank_col := Color("#FAD987") if ("ORION" in rank_str or "1001" in rank_str or "INFINITY" in rank_str) else Color("#4FE3FF")
	name_row.add_child(UITheme.make_pill(rank_str, Color("#2E1D4A"), rank_col, rank_col, 12))

	var dice_u := 0
	for d in GameData.STARTER_DICE:
		if SaveManager.is_die_unlocked(str(d["id"])): dice_u += 1
	var max_stickers := 0
	var sticker_total := 0
	for z in GameData.ZODIACS:
		if GameData.is_exotic_zodiac(str(z["id"])): continue
		sticker_total += 1
		if SaveManager.get_zodiac_sticker(str(z["id"])) >= 9: max_stickers += 1
	for t in GameData.TABLETS:
		if not t.get("is_upgrade_all", false):
			sticker_total += 1
			if SaveManager.get_tablet_sticker(str(t["id"])) >= 9: max_stickers += 1
	var earned_n := SaveManager.get_unlocked_count()
	var total_n := maxi(1, GameData.TROPHIES.size())
	var handle_lbl := UITheme.make_label("", 12, Color("#C4B5A0"), HORIZONTAL_ALIGNMENT_LEFT, 1)
	handle_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	id_v.add_child(handle_lbl)

	var sync_handle := func(uname: String) -> void:
		var slug := uname.strip_edges().to_lower().replace(" ", "_")
		if slug.is_empty(): slug = "high_roller"
		handle_lbl.text = "@%s  •  %d/%d TROPHIES (%.1f%%)  •  %d/15 DICE  •  %d/10 CRAPS  •  %d/%d OBSIDIAN STICKERS" % [
			slug, earned_n, total_n, (float(earned_n) / float(total_n)) * 100.0, dice_u, SaveManager.craps_cleared.size(), max_stickers, sticker_total
		]
	sync_handle.call(SaveManager.get_profile_username())

	name_edit.text_submitted.connect(func(new_txt: String) -> void:
		SaveManager.update_profile_username(new_txt)
		name_edit.text = SaveManager.get_profile_username()
		sync_handle.call(name_edit.text)
		name_edit.release_focus()
	)
	name_edit.focus_exited.connect(func() -> void:
		SaveManager.update_profile_username(name_edit.text)
		name_edit.text = SaveManager.get_profile_username()
		sync_handle.call(name_edit.text)
	)

	# 2. SIGNATURE SHOWCASE ROW (Most-Used Zodiac • Most-Played Hand • Favorite Starter Die)
	var show_grid := GridContainer.new()
	show_grid.columns = 3 if inner_w >= 640.0 else 1
	show_grid.add_theme_constant_override("h_separation", 10)
	show_grid.add_theme_constant_override("v_separation", 8)
	root_v.add_child(show_grid)

	# Showcase A: Most-Used Zodiac
	var mz := SaveManager.get_most_used_zodiac()
	var z_box := PanelContainer.new()
	z_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var z_accent := GameData.get_rarity_color(str(GameData.get_zodiac(str(mz.get("id", ""))).get("rarity", "COMMON"))) if not mz.is_empty() else UITheme.BRASS_DARK
	z_box.add_theme_stylebox_override("panel", UITheme.make_well(Color("#151829"), z_accent, 10, 8))
	show_grid.add_child(z_box)
	var zh := HBoxContainer.new(); zh.add_theme_constant_override("separation", 10); z_box.add_child(zh)
	var z_art := GlyphArt.new(); z_art.custom_minimum_size = Vector2(72, 36)
	if not mz.is_empty():
		var zdef := GameData.get_zodiac(str(mz["id"]))
		z_art.setup("zodiac_stamp", str(mz["id"]), zdef.get("color", UITheme.BRASS), UITheme.BRASS, false, "")
	else:
		z_art.setup("zodiac_stamp", "aries", Color("#4A3F3A"), UITheme.BRASS_DARK, false, "")
		z_art.modulate = Color(0.35, 0.32, 0.35, 0.55)
	zh.add_child(z_art)
	var zv := VBoxContainer.new(); zv.size_flags_horizontal = Control.SIZE_EXPAND_FILL; zv.alignment = BoxContainer.ALIGNMENT_CENTER; zh.add_child(zv)
	zv.add_child(UITheme.make_label("MOST USED ZODIAC", 10, UITheme.TEXT_MUTED, HORIZONTAL_ALIGNMENT_LEFT, 1))
	zv.add_child(UITheme.make_label(str(mz.get("name", "NONE YET")), 16, z_accent if not mz.is_empty() else UITheme.TEXT_MUTED, HORIZONTAL_ALIGNMENT_LEFT, 2))
	zv.add_child(UITheme.make_label(("%d triggers • %d picks" % [int(mz.get("triggers", 0)), int(mz.get("picks", 0))]) if not mz.is_empty() else "Play ranked runs to track", 11, Color("#D9CBB8"), HORIZONTAL_ALIGNMENT_LEFT, 1))

	# Showcase B: Most-Played Hand
	var mp := SaveManager.get_most_played_pair()
	var p_box := PanelContainer.new()
	p_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	p_box.add_theme_stylebox_override("panel", UITheme.make_well(Color("#241916"), UITheme.BRASS if not mp.is_empty() else UITheme.BRASS_DARK, 10, 8))
	show_grid.add_child(p_box)
	var ph := HBoxContainer.new(); ph.add_theme_constant_override("separation", 10); p_box.add_child(ph)
	var p_art := GlyphArt.new(); p_art.custom_minimum_size = Vector2(40, 40)
	if not mp.is_empty():
		p_art.setup("phoenician", str(mp["id"]), UITheme.BRASS_HI, Color("#4FE3FF"), false)
	else:
		p_art.setup("phoenician", "shin", Color("#5A4940"), UITheme.BRASS_DARK, false)
		p_art.modulate = Color(0.35, 0.32, 0.32, 0.55)
	ph.add_child(p_art)
	var pv := VBoxContainer.new(); pv.size_flags_horizontal = Control.SIZE_EXPAND_FILL; pv.alignment = BoxContainer.ALIGNMENT_CENTER; ph.add_child(pv)
	pv.add_child(UITheme.make_label("MOST PLAYED HAND", 10, UITheme.TEXT_MUTED, HORIZONTAL_ALIGNMENT_LEFT, 1))
	pv.add_child(UITheme.make_label(("%s (%s)" % [str(mp["name"]), str(mp["pair"])]) if not mp.is_empty() else "NONE YET", 16, UITheme.BRASS_HI if not mp.is_empty() else UITheme.TEXT_MUTED, HORIZONTAL_ALIGNMENT_LEFT, 2))
	pv.add_child(UITheme.make_label(("%d rolls landed" % int(mp.get("count", 0))) if not mp.is_empty() else "Roll dice to record signature pair", 11, Color("#D9CBB8"), HORIZONTAL_ALIGNMENT_LEFT, 1))

	# Showcase C: Favorite Starter Die
	var fd := SaveManager.get_favorite_die()
	var d_box := PanelContainer.new()
	d_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	d_box.add_theme_stylebox_override("panel", UITheme.make_well(Color("#142422"), Color("#4FE3FF"), 10, 8))
	show_grid.add_child(d_box)
	var dh := HBoxContainer.new(); dh.add_theme_constant_override("separation", 10); d_box.add_child(dh)
	var d_art := GlyphArt.new(); d_art.custom_minimum_size = Vector2(40, 40)
	d_art.setup("starter_die", str(fd["id"]))
	dh.add_child(d_art)
	var dv := VBoxContainer.new(); dv.size_flags_horizontal = Control.SIZE_EXPAND_FILL; dv.alignment = BoxContainer.ALIGNMENT_CENTER; dh.add_child(dv)
	dv.add_child(UITheme.make_label("FAVORITE STARTER DIE", 10, UITheme.TEXT_MUTED, HORIZONTAL_ALIGNMENT_LEFT, 1))
	dv.add_child(UITheme.make_label(str(fd["name"]), 16, Color("#7EE8FA"), HORIZONTAL_ALIGNMENT_LEFT, 2))
	var d_clears := SaveManager.get_die_craps_clears(str(fd["id"])).size()
	dv.add_child(UITheme.make_label("%d runs • %d/10 Craps cleared" % [int(fd.get("runs", 0)), d_clears], 11, Color("#D9CBB8"), HORIZONTAL_ALIGNMENT_LEFT, 1))

	# 3. CAREER STATS GRID (8 Lifetime Metrics)
	var stat_grid := GridContainer.new()
	stat_grid.columns = 4 if inner_w >= 640.0 else 2
	stat_grid.add_theme_constant_override("h_separation", 8)
	stat_grid.add_theme_constant_override("v_separation", 8)
	root_v.add_child(stat_grid)

	var w_tot := SaveManager.get_stat("wins_total")
	var p_tot := SaveManager.get_stat("pushes_total")
	var l_tot := SaveManager.get_stat("losses_total")
	var dec_tot := w_tot + l_tot
	var wr_str := ("%.1f%% (%dW/%dP/%dL)" % [(float(w_tot) / float(dec_tot)) * 100.0, w_tot, p_tot, l_tot]) if dec_tot > 0 else "0% (0W/0P/0L)"
	var peak_bn := SaveManager.get_peak_cash_bn()
	var peak_str := peak_bn.format_money() if (peak_bn.is_positive() or peak_bn.is_nan_flag) else "$0"
	var hi_pass := SaveManager.get_stat("highest_passe")

	var metrics := [
		["PEAK BANKROLL", peak_str, Color("#FAD987")],
		["HIGHEST PASS", ("PASS %d" % hi_pass) if hi_pass > 0 else "--", Color("#4FE3FF")],
		["BEST STREAK", "%d WINS" % SaveManager.get_stat("best_streak"), Color("#6CE6AC")],
		["WIN RATE", wr_str, Color("#EFE7D4")],
		["BOSSES SLAIN", "%d" % SaveManager.get_stat("bosses_slain"), Color("#FF8A85")],
		["PACKS OPENED", "%d" % SaveManager.get_stat("packs_opened"), Color("#C49BFF")],
		["TOTAL ROLLS", "%d" % SaveManager.get_stat("hands_total"), Color("#E3D8C5")],
		["PASS 10 WINS", "%d" % SaveManager.get_stat("p10_wins"), UITheme.BRASS_HI],
	]
	for m in metrics:
		var tile := PanelContainer.new()
		tile.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		tile.add_theme_stylebox_override("panel", UITheme.make_well(Color("#120E14"), Color("#3C2E3D"), 8, 6))
		var tv := VBoxContainer.new()
		tv.alignment = BoxContainer.ALIGNMENT_CENTER
		tv.add_theme_constant_override("separation", 2)
		tile.add_child(tv)
		tv.add_child(UITheme.make_label(m[0], 10, UITheme.TEXT_MUTED, HORIZONTAL_ALIGNMENT_CENTER, 1))
		var vl := UITheme.make_label(m[1], 14, m[2], HORIZONTAL_ALIGNMENT_CENTER, 2)
		vl.clip_text = true
		vl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		tv.add_child(vl)
		stat_grid.add_child(tile)


func _render_trophies() -> void:
	_trophy_filter_btns.clear()

	# Prestige & 1,001 Completion Summary Banner
	var dice_u := 0
	var die_craps_total := 0
	for d in GameData.STARTER_DICE:
		if SaveManager.is_die_unlocked(str(d["id"])): dice_u += 1
		die_craps_total += SaveManager.get_die_craps_clears(str(d["id"])).size()
	var max_stickers := 0
	var sticker_total := 0
	for z in GameData.ZODIACS:
		if GameData.is_exotic_zodiac(str(z["id"])): continue
		sticker_total += 1
		if SaveManager.get_zodiac_sticker(str(z["id"])) >= 9: max_stickers += 1
	for t in GameData.TABLETS:
		if not t.get("is_upgrade_all", false):
			sticker_total += 1
			if SaveManager.get_tablet_sticker(str(t["id"])) >= 9: max_stickers += 1

	var earned_n := SaveManager.get_unlocked_count()
	var total_n := GameData.TROPHIES.size()
	var pct := (float(earned_n) / float(maxi(1, total_n))) * 100.0

	var p_banner := PanelContainer.new()
	p_banner.add_theme_stylebox_override("panel", UITheme.make_card_stock(Color("#22183A"), Color("#C084FC"), 14, 10))
	_content_box.add_child(p_banner)
	var pb_v := VBoxContainer.new()
	pb_v.add_theme_constant_override("separation", 4)
	p_banner.add_child(pb_v)
	pb_v.add_child(UITheme.make_label(
		"%d TROPHIES  •  %d / %d EARNED (%.1f%%)" % [total_n, earned_n, total_n, pct],
		16, Color("#FAD987"), HORIZONTAL_ALIGNMENT_CENTER, 2
	))
	pb_v.add_child(UITheme.make_label(
		"ORION: %d/15 DICE  •  ORION+: %d/150 DIE×CRAPS  •  ORION++: %d/%d OBSIDIAN STICKERS" % [dice_u, die_craps_total, max_stickers, sticker_total],
		12, Color("#4FE3FF"), HORIZONTAL_ALIGNMENT_CENTER, 1
	))

	# Filter Pills + Instant Search Bar
	var ctrl_panel := PanelContainer.new()
	ctrl_panel.add_theme_stylebox_override("panel", UITheme.make_well(Color("#16110F"), UITheme.BRASS_DARK, 10, 8))
	_content_box.add_child(ctrl_panel)
	var ctrl_v := VBoxContainer.new()
	ctrl_v.add_theme_constant_override("separation", 8)
	ctrl_panel.add_child(ctrl_v)

	var filter_flow := HFlowContainer.new()
	filter_flow.add_theme_constant_override("h_separation", 6)
	filter_flow.add_theme_constant_override("v_separation", 6)
	ctrl_v.add_child(filter_flow)

	var filters: Array[String] = ["ALL", "EARNED", "LOCKED"]
	for t_name in TrophyCatalog.TIER_ORDER:
		filters.append(str(t_name))

	for fkey in filters:
		var fb := Button.new()
		var cnt_tag := ""
		if fkey == "ALL": cnt_tag = " (%d)" % total_n
		elif fkey == "EARNED": cnt_tag = " (%d)" % earned_n
		elif fkey == "LOCKED": cnt_tag = " (%d)" % maxi(0, total_n - earned_n)
		else: cnt_tag = " (%d)" % GameData.get_trophies_by_tier(fkey).size()
		fb.text = fkey + cnt_tag
		var cap_k: String = fkey
		fb.pressed.connect(func() -> void:
			AudioEngine.play_ui_click()
			_trophy_filter = cap_k
			_trophy_page = 0
			_refresh_trophy_page()
		)
		filter_flow.add_child(fb)
		_trophy_filter_btns[fkey] = fb

	var search_row := HBoxContainer.new()
	search_row.add_theme_constant_override("separation", 8)
	ctrl_v.add_child(search_row)

	var search_edit := LineEdit.new()
	search_edit.placeholder_text = "Search trophies (e.g. EXOTIC, RUNE, SCORPIO, GOOGOL, OBSIDIAN)..."
	search_edit.text = _trophy_query
	search_edit.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	search_edit.custom_minimum_size = Vector2(220, 32)
	search_edit.add_theme_font_override("font", UITheme.PIXEL_FONT_12)
	search_edit.add_theme_font_size_override("font_size", 12)
	search_edit.add_theme_color_override("font_color", Color("#FAF4E6"))
	search_edit.add_theme_stylebox_override("normal", UITheme.make_well(UITheme.WELL_DARK, UITheme.BRASS_DARK, 8, 4))
	search_edit.text_changed.connect(func(new_txt: String) -> void:
		_trophy_query = new_txt
		_trophy_page = 0
		_refresh_trophy_page()
	)
	search_row.add_child(search_edit)

	var clr_btn := Button.new()
	clr_btn.text = "CLEAR"
	UITheme.style_button(clr_btn, UITheme.WOOD_MID, UITheme.BRASS_DARK, Color("#FAF4E6"), 4, 12, 10, 5)
	clr_btn.pressed.connect(func() -> void:
		AudioEngine.play_ui_click()
		_trophy_query = ""
		search_edit.text = ""
		_trophy_page = 0
		_refresh_trophy_page()
	)
	search_row.add_child(clr_btn)

	# Top Pagination Bar
	var top_nav := _make_trophy_nav_bar(true)
	_content_box.add_child(top_nav)

	_trophy_empty_lbl = UITheme.make_label("No trophies match your current filter.", 16, UITheme.TEXT_MUTED, HORIZONTAL_ALIGNMENT_CENTER, 2)
	_trophy_empty_lbl.custom_minimum_size = Vector2(0, 80)
	_trophy_empty_lbl.visible = false
	_content_box.add_child(_trophy_empty_lbl)

	_trophy_grid = GridContainer.new()
	_trophy_grid.columns = 2
	_trophy_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_trophy_grid.add_theme_constant_override("h_separation", 10)
	_trophy_grid.add_theme_constant_override("v_separation", 8)
	_content_box.add_child(_trophy_grid)

	# Bottom Pagination Bar
	var bot_nav := _make_trophy_nav_bar(false)
	_content_box.add_child(bot_nav)

	_refresh_trophy_page()


func _make_trophy_nav_bar(is_top: bool) -> HBoxContainer:
	var nav := HBoxContainer.new()
	nav.alignment = BoxContainer.ALIGNMENT_CENTER
	nav.add_theme_constant_override("separation", 12)

	var prev_b := Button.new()
	prev_b.text = "< PREV"
	UITheme.style_button(prev_b, UITheme.WOOD_MID, UITheme.BRASS_DARK, Color("#FAF4E6"), 4, 12, 14, 6)
	prev_b.pressed.connect(func() -> void:
		if _trophy_page > 0:
			AudioEngine.play_ui_click()
			_trophy_page -= 1
			_refresh_trophy_page()
			if _scroll: _scroll.scroll_vertical = 0
	)
	nav.add_child(prev_b)

	var lbl := UITheme.make_label("PAGE 1 / 1", 12, UITheme.BRASS_HI, HORIZONTAL_ALIGNMENT_CENTER, 1)
	lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	nav.add_child(lbl)

	var next_b := Button.new()
	next_b.text = "NEXT >"
	UITheme.style_button(next_b, UITheme.WOOD_MID, UITheme.BRASS_DARK, Color("#FAF4E6"), 4, 12, 14, 6)
	next_b.pressed.connect(func() -> void:
		AudioEngine.play_ui_click()
		_trophy_page += 1
		_refresh_trophy_page()
		if _scroll: _scroll.scroll_vertical = 0
	)
	nav.add_child(next_b)

	if is_top:
		_trophy_prev_top = prev_b; _trophy_page_lbl_top = lbl; _trophy_next_top = next_b
	else:
		_trophy_prev_bot = prev_b; _trophy_page_lbl_bot = lbl; _trophy_next_bot = next_b
	return nav


func _get_filtered_trophies() -> Array:
	var src: Array
	if _trophy_filter in ["ALL", "EARNED", "LOCKED"]:
		src = GameData.TROPHIES
	else:
		src = GameData.get_trophies_by_tier(_trophy_filter)

	var q := _trophy_query.strip_edges().to_lower()
	if _trophy_filter == "ALL" and q.is_empty():
		return src

	var out: Array = []
	for tr in src:
		if _trophy_filter == "EARNED" and not SaveManager.is_trophy_unlocked(str(tr["id"])):
			continue
		if _trophy_filter == "LOCKED" and SaveManager.is_trophy_unlocked(str(tr["id"])):
			continue
		if not q.is_empty():
			var hay := (str(tr["name"]) + " " + str(tr["desc"]) + " " + str(tr.get("tier", "")) + " #" + str(tr.get("num", ""))).to_lower()
			if not hay.contains(q):
				continue
		out.append(tr)
	return out


func _refresh_trophy_page() -> void:
	if _trophy_grid == null:
		return

	# Style active filter pill
	for fkey in _trophy_filter_btns.keys():
		var active: bool = (str(fkey) == _trophy_filter)
		UITheme.style_button(
			_trophy_filter_btns[fkey],
			UITheme.BRASS if active else UITheme.WOOD_MID,
			UITheme.BRASS_HI if active else UITheme.BRASS_DARK,
			UITheme.INK if active else Color("#FAF4E6"),
			4, 12, 8, 4
		)

	var list := _get_filtered_trophies()
	var total := list.size()
	var pages := maxi(1, int(ceil(float(total) / float(TROPHIES_PER_PAGE))))
	_trophy_page = clampi(_trophy_page, 0, pages - 1)

	var start_idx := _trophy_page * TROPHIES_PER_PAGE
	var end_idx := mini(total, start_idx + TROPHIES_PER_PAGE)
	var nav_txt := ("SHOWING %d-%d OF %d  •  PAGE %d / %d" % [start_idx + 1, end_idx, total, _trophy_page + 1, pages]) if total > 0 else "0 MATCHING TROPHIES"
	_trophy_page_lbl_top.text = nav_txt
	_trophy_page_lbl_bot.text = nav_txt
	_trophy_prev_top.disabled = (_trophy_page <= 0)
	_trophy_prev_bot.disabled = (_trophy_page <= 0)
	_trophy_next_top.disabled = (_trophy_page >= pages - 1)
	_trophy_next_bot.disabled = (_trophy_page >= pages - 1)

	var panel_w := _panel.custom_minimum_size.x if _panel else 1060.0
	_trophy_grid.columns = 2 if panel_w >= 720.0 else 1

	for c in _trophy_grid.get_children():
		c.queue_free()

	_trophy_empty_lbl.visible = (total == 0)
	for i in range(start_idx, end_idx):
		var tr: Dictionary = list[i]
		var unlocked := SaveManager.is_trophy_unlocked(str(tr["id"]))
		var is_prestige := (str(tr.get("tier", "")) == "PRESTIGE")
		var card := PanelContainer.new()
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var bg := Color("#2B231A") if unlocked else (Color("#211730") if is_prestige else Color("#1D1613"))
		var brd := Color("#C084FC") if (is_prestige and unlocked) else (UITheme.BRASS if unlocked else Color("#3B2C24"))
		card.add_theme_stylebox_override("panel", UITheme.make_card_stock(bg, brd, 10, 7))

		var h := HBoxContainer.new()
		h.add_theme_constant_override("separation", 10)
		card.add_child(h)

		var iw := PanelContainer.new()
		iw.custom_minimum_size = Vector2(44, 44)
		iw.add_theme_stylebox_override("panel", UITheme.make_well(UITheme.WELL_DARK, brd, 3, 3))
		h.add_child(iw)
		var art := GlyphArt.new()
		art.custom_minimum_size = Vector2(34, 34)
		art.setup("trophy", str(tr["id"]), UITheme.BRASS_HI if unlocked else Color("#5C4B42"))
		art.modulate = Color.WHITE if unlocked else Color(0.45, 0.42, 0.40, 0.7)
		iw.add_child(art)

		var v := VBoxContainer.new()
		v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		v.alignment = BoxContainer.ALIGNMENT_CENTER
		v.add_theme_constant_override("separation", 2)
		h.add_child(v)

		var top := HBoxContainer.new()
		top.add_theme_constant_override("separation", 6)
		v.add_child(top)
		var num_str := "#%04d " % int(tr.get("num", i + 1))
		var nm := UITheme.make_label(num_str + str(tr["name"]), 16, Color("#FAD987") if (is_prestige and unlocked) else (UITheme.BRASS_HI if unlocked else Color("#8C7A70")), HORIZONTAL_ALIGNMENT_LEFT, 2)
		nm.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		nm.clip_text = true
		nm.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		top.add_child(nm)
		top.add_child(UITheme.make_label("EARNED ★" if unlocked else str(tr.get("tier", "LOCKED")), 12, Color("#6CE6AC") if unlocked else (Color("#C084FC") if is_prestige else Color("#6B5A52")), HORIZONTAL_ALIGNMENT_RIGHT, 1))

		var dl := UITheme.make_label(str(tr["desc"]), 12, Color("#E3D8C5") if unlocked else Color("#7A685E"), HORIZONTAL_ALIGNMENT_LEFT, 1)
		dl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		v.add_child(dl)
		_trophy_grid.add_child(card)
