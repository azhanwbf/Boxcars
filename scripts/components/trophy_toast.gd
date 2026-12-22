class_name TrophyToastLayer
extends CanvasLayer

# ==============================================================================
# BOXCARS 0.1 — Responsive Slide-In Trophy Unlock Banner (Desktop + Ultrawide Mobile)
# ==============================================================================

var _queue: Array[Dictionary] = []
var _showing: bool = false
var _toast_panel: PanelContainer
var _art: GlyphArt
var _header_lbl: Label
var _title_lbl: Label
var _desc_lbl: Label


func _ready() -> void:
	layer = 100
	_build_toast()
	SaveManager.trophy_unlocked.connect(_on_trophy_unlocked)


func _build_toast() -> void:
	_toast_panel = PanelContainer.new()
	_toast_panel.add_theme_stylebox_override("panel", UITheme.make_card_stock(
		UITheme.WOOD_DARK, UITheme.BRASS, 14, 10
	))
	_toast_panel.custom_minimum_size = Vector2(340, 78)
	_toast_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_toast_panel.visible = false
	add_child(_toast_panel)

	var hbox := HBoxContainer.new()
	hbox.add_theme_constant_override("separation", 12)
	hbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_toast_panel.add_child(hbox)

	var well := PanelContainer.new()
	well.custom_minimum_size = Vector2(52, 52)
	well.mouse_filter = Control.MOUSE_FILTER_IGNORE
	well.add_theme_stylebox_override("panel", UITheme.make_well(UITheme.WELL_DARK, UITheme.BRASS_DARK, 3, 3))
	hbox.add_child(well)

	_art = GlyphArt.new()
	_art.custom_minimum_size = Vector2(42, 42)
	_art.setup("trophy", "trophy", UITheme.BRASS_HI, Color("#4FE3FF"))
	well.add_child(_art)

	var vbox := VBoxContainer.new()
	vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	vbox.add_theme_constant_override("separation", 2)
	vbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hbox.add_child(vbox)

	_header_lbl = UITheme.make_label("TROPHY UNLOCKED!", 12, Color("#4FE3FF"), HORIZONTAL_ALIGNMENT_LEFT, 1)
	vbox.add_child(_header_lbl)
	_title_lbl = UITheme.make_label("First Blood", 16, UITheme.BRASS_HI, HORIZONTAL_ALIGNMENT_LEFT, 2)
	vbox.add_child(_title_lbl)
	_desc_lbl = UITheme.make_label("", 12, Color("#E3D8C5"), HORIZONTAL_ALIGNMENT_LEFT, 1)
	vbox.add_child(_desc_lbl)


func _on_trophy_unlocked(trophy_data: Dictionary) -> void:
	_queue.append(trophy_data)
	if not _showing:
		_show_next()


func _show_next() -> void:
	if _queue.is_empty():
		_showing = false
		_toast_panel.visible = false
		return
	_showing = true
	var data: Dictionary
	var extra_cnt := 0
	if _queue.size() >= 3:
		# Collapse large milestone bursts into the headline trophy + (+N MORE!) so HUD stays crisp!
		var best_idx := _queue.size() - 1
		for i in range(_queue.size()):
			if str(_queue[i].get("tier", "")) == "PRESTIGE":
				best_idx = i
		data = _queue[best_idx]
		extra_cnt = _queue.size() - 1
		_queue.clear()
	else:
		data = _queue.pop_front()
	_header_lbl.text = ("TROPHY UNLOCKED! (+%d MORE!)" % extra_cnt) if extra_cnt > 0 else "TROPHY UNLOCKED!"
	_title_lbl.text = str(data.get("name", "Trophy"))
	_desc_lbl.text = str(data.get("desc", ""))
	_toast_panel.reset_size()
	_toast_panel.visible = true

	var vp := get_viewport()
	var vp_w := vp.get_visible_rect().size.x if vp else 1280.0
	var ins := MobileUI.get_safe_insets(vp)
	var pw := maxf(340.0, _toast_panel.size.x)
	var off_x := vp_w + 30.0
	var on_x := vp_w - pw - 18.0 - float(ins["right"])
	var top_y := 18.0 + float(ins["top"])

	_toast_panel.position = Vector2(off_x, top_y)
	AudioEngine.play_trophy()
	MobileUI.haptic(28)

	var tw := create_tween()
	tw.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(_toast_panel, "position:x", on_x, 0.38)
	tw.tween_interval(3.2)
	tw.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	tw.tween_property(_toast_panel, "position:x", off_x, 0.32)
	tw.tween_callback(_show_next)
