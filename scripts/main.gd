extends Control

# ==============================================================================
# BOXCARS 1.0.0 — Root Scene Controller
# Orchestrates MainMenu <-> GameTable, OptionsModal, CatalogueModal & Toasts
# ==============================================================================

var _main_menu: MainMenu
var _game_table: GameTable
var _options_modal: OptionsModal
var _catalogue_modal: CatalogueModal
var _hover_tooltip: HoverTooltip
var _toast_layer: TrophyToastLayer


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	MobileUI.apply_viewport_scale(get_tree().root)
	SaveManager.settings_changed.connect(_on_setting_changed)

	_main_menu = MainMenu.new()
	_main_menu.start_game_requested.connect(_on_start_game)
	_main_menu.continue_run_requested.connect(_on_continue_run)
	_main_menu.open_options_requested.connect(_on_open_options)
	_main_menu.open_catalogue_requested.connect(_on_open_catalogue)
	add_child(_main_menu)

	_game_table = GameTable.new()
	_game_table.visible = false
	_game_table.process_mode = Node.PROCESS_MODE_DISABLED
	_game_table.return_to_menu_requested.connect(_on_return_menu)
	_game_table.open_catalogue_requested.connect(_on_open_catalogue)
	_game_table.open_options_requested.connect(_on_open_options)
	add_child(_game_table)

	_options_modal = OptionsModal.new()
	add_child(_options_modal)

	_catalogue_modal = CatalogueModal.new()
	_catalogue_modal.closed.connect(_on_catalogue_closed)
	add_child(_catalogue_modal)

	_hover_tooltip = HoverTooltip.new()
	add_child(_hover_tooltip)

	_toast_layer = TrophyToastLayer.new()
	add_child(_toast_layer)
	_sync_screen_activity(true)


func _sync_screen_activity(menu_active: bool) -> void:
	_main_menu.visible = menu_active
	_main_menu.process_mode = Node.PROCESS_MODE_INHERIT if menu_active else Node.PROCESS_MODE_DISABLED
	_main_menu.sync_backdrop_state()
	_game_table.visible = not menu_active
	_game_table.process_mode = Node.PROCESS_MODE_DISABLED if menu_active else Node.PROCESS_MODE_INHERIT
	_game_table.sync_backdrop_state()
	if menu_active:
		AudioEngine.clear_music_overlays()
		AudioEngine.set_music_state("MENU")


func _on_start_game(craps_id: String, custom_seed: String = "", starter_die_id: String = "ivory", chaos_mode: bool = false, is_seeded: bool = false) -> void:
	_sync_screen_activity(false)
	_game_table.start_run(craps_id, custom_seed, starter_die_id, chaos_mode, is_seeded)


func _on_continue_run() -> void:
	if not SaveManager.has_saved_run():
		return
	_sync_screen_activity(false)
	_game_table.resume_saved_run()


func _on_return_menu() -> void:
	HoverTooltip.hide_tip()
	SaveManager.set_progression_locked(false)
	_sync_screen_activity(true)
	_main_menu.refresh_seed_if_empty()
	_main_menu.show_screen("HOME")


func _on_open_options() -> void:
	_options_modal.open()


func _on_setting_changed(key: String) -> void:
	if key == "touch_mode":
		MobileUI.apply_viewport_scale(get_tree().root)


func _on_open_catalogue() -> void:
	AudioEngine.push_music_overlay("CATALOGUE")
	_catalogue_modal.open("COLLECTION")


func _on_catalogue_closed() -> void:
	AudioEngine.pop_music_overlay("CATALOGUE")
