extends Node

# ==============================================================================
# BOXCARS 0.1 — SaveManager (user://boxcars_save.json)
# - Escalator Craps Unlocks & 15 Starter Die Unlocks
# - Per-Zodiac & Per-Tablet Max Craps Completion Stickers
# - 40+ Trophies including automatic ORION / ORION+ / ORION++ evaluation
# - Full Mid-Run Save & Continue Last Saved Run persistence
# - Audio & Graphics Settings (Master/SFX/BGM, Fullscreen, Shake, Shaders)
# ==============================================================================

signal trophy_unlocked(trophy_data: Dictionary)
signal save_updated()
signal settings_changed(key: String)

const SAVE_PATH := "user://boxcars_save.json"
const MAX_HISTORY := 80

var _save_dirty: bool = false
var _checking_meta: bool = false
var progression_locked: bool = false     # True during Seeded Runs (blocks trophies/unlocks/stickers!)

var unlocked_trophies: Dictionary = {}
var stats: Dictionary = {}               # Lifetime career counters for 1,001 achievements & Profile!
var profile: Dictionary = {
	"username": "HIGH ROLLER",
	"avatar_die": "ivory",
}
var run_history: Array = []

# Escalator progression
var craps_cleared: Array = []          # ["ivory_craps", "terracotta_craps", ...]
var die_craps_clears: Dictionary = {}  # {die_id: ["ivory_craps", ...]}

# Catalogue discovery & max Craps win stickers (-1 = none, 0..9 = Craps idx)
var discovered_zodiacs: Dictionary = {}
var discovered_tablets: Dictionary = {}
var discovered_runes: Dictionary = {}
var zodiac_stickers: Dictionary = {}   # {zodiac_id: int max_craps_idx}
var tablet_stickers: Dictionary = {}   # {tablet_id: int max_craps_idx}

# Secret Exotics & Shadow Runes (ALL start LOCKED until earned via unseeded rituals!)
var unlocked_exotics: Dictionary = {}
var unlocked_shadow_runes: Dictionary = {}

# Mid-run save slot for "Continue Last Saved Run"
var saved_run: Dictionary = {}

# Options / Preferences
var settings: Dictionary = {
	"muted": false,
	"master_vol": 0.90,
	"sfx_vol": 0.90,
	"bgm_vol": 0.65,
	"bgm_enabled": true,
	"fullscreen": false,
	"screen_shake": true,
	"shader_fx": true,
	"touch_mode": false,
	"haptics": true,
}


func _ready() -> void:
	load_save()
	apply_graphics_settings()


func load_save() -> void:
	if not FileAccess.file_exists(SAVE_PATH):
		return
	var f := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if f == null:
		return
	var parsed: Variant = JSON.parse_string(f.get_as_text())
	f.close()
	if typeof(parsed) != TYPE_DICTIONARY:
		return
	var data: Dictionary = parsed
	if typeof(data.get("trophies")) == TYPE_DICTIONARY: unlocked_trophies = data["trophies"]
	if typeof(data.get("stats")) == TYPE_DICTIONARY: stats = data["stats"]
	if typeof(data.get("profile")) == TYPE_DICTIONARY:
		for k in data["profile"].keys():
			profile[k] = data["profile"][k]
	if typeof(data.get("history")) == TYPE_ARRAY: run_history = data["history"]
	if typeof(data.get("craps_cleared")) == TYPE_ARRAY: craps_cleared = data["craps_cleared"]
	if typeof(data.get("die_craps_clears")) == TYPE_DICTIONARY: die_craps_clears = data["die_craps_clears"]
	if typeof(data.get("discovered_zodiacs")) == TYPE_DICTIONARY: discovered_zodiacs = data["discovered_zodiacs"]
	if typeof(data.get("discovered_tablets")) == TYPE_DICTIONARY: discovered_tablets = data["discovered_tablets"]
	if typeof(data.get("discovered_runes")) == TYPE_DICTIONARY: discovered_runes = data["discovered_runes"]
	if typeof(data.get("zodiac_stickers")) == TYPE_DICTIONARY: zodiac_stickers = data["zodiac_stickers"]
	if typeof(data.get("tablet_stickers")) == TYPE_DICTIONARY: tablet_stickers = data["tablet_stickers"]
	if typeof(data.get("unlocked_exotics")) == TYPE_DICTIONARY: unlocked_exotics = data["unlocked_exotics"]
	if typeof(data.get("unlocked_shadow_runes")) == TYPE_DICTIONARY: unlocked_shadow_runes = data["unlocked_shadow_runes"]
	if typeof(data.get("saved_run")) == TYPE_DICTIONARY: saved_run = data["saved_run"]
	if typeof(data.get("settings")) == TYPE_DICTIONARY:
		for k in data["settings"].keys():
			settings[k] = data["settings"][k]


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST or what == NOTIFICATION_APPLICATION_PAUSED or what == NOTIFICATION_APPLICATION_FOCUS_OUT or what == NOTIFICATION_PREDELETE:
		if _save_dirty:
			write_save_now()


func write_save() -> void:
	if not _save_dirty:
		_save_dirty = true
		call_deferred("_flush_save")
	save_updated.emit()


func _flush_save() -> void:
	if not _save_dirty:
		return
	write_save_now()


func write_save_now() -> void:
	_save_dirty = false
	var payload := {
		"version": 6,
		"trophies": unlocked_trophies,
		"stats": stats,
		"profile": profile,
		"history": run_history,
		"craps_cleared": craps_cleared,
		"die_craps_clears": die_craps_clears,
		"discovered_zodiacs": discovered_zodiacs,
		"discovered_tablets": discovered_tablets,
		"discovered_runes": discovered_runes,
		"zodiac_stickers": zodiac_stickers,
		"tablet_stickers": tablet_stickers,
		"unlocked_exotics": unlocked_exotics,
		"unlocked_shadow_runes": unlocked_shadow_runes,
		"saved_run": saved_run,
		"settings": settings,
	}
	var f := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if f == null:
		return
	f.store_string(JSON.stringify(payload))
	f.close()


func reset_all_progress() -> void:
	progression_locked = false
	unlocked_trophies.clear()
	stats.clear()
	profile = {"username": "HIGH ROLLER", "avatar_die": "ivory"}
	run_history.clear()
	craps_cleared.clear()
	die_craps_clears.clear()
	discovered_zodiacs.clear()
	discovered_tablets.clear()
	discovered_runes.clear()
	zodiac_stickers.clear()
	tablet_stickers.clear()
	unlocked_exotics.clear()
	unlocked_shadow_runes.clear()
	saved_run.clear()
	write_save_now()
	save_updated.emit()


# ==============================================================================
# OPTIONS: AUDIO & GRAPHICS
# ==============================================================================

func update_setting(key: String, value: Variant) -> void:
	settings[key] = value
	if key == "fullscreen":
		apply_graphics_settings()
	if key in ["muted", "master_vol", "sfx_vol", "bgm_vol", "bgm_enabled"]:
		AudioEngine.apply_settings()
	settings_changed.emit(key)
	write_save()


func set_muted(m: bool) -> void:
	update_setting("muted", m)


func apply_graphics_settings() -> void:
	if DisplayServer.get_name() == "headless":
		return
	var fs := bool(settings.get("fullscreen", false))
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if fs else DisplayServer.WINDOW_MODE_WINDOWED)


# ==============================================================================
# MID-RUN SAVE & CONTINUE LAST SAVED RUN
# ==============================================================================

func has_saved_run() -> bool:
	return not saved_run.is_empty() and bool(saved_run.get("active_run", false))


func save_active_run(state_dict: Dictionary) -> void:
	saved_run = state_dict
	write_save()


func clear_saved_run() -> void:
	if not saved_run.is_empty():
		saved_run.clear()
		write_save()


# ==============================================================================
# ESCALATOR CRAPS & 15 STARTER DICE UNLOCKS
# - Ivory Die unlocked by default.
# - Ivory Craps unlocked by default; clearing Craps N unlocks Craps N+1.
# - Clearing Craps 2..10 unlocks namesake Material Die (Terracotta..Obsidian).
# - Special Dice 11..15 unlock by clearing Quartz..Obsidian Die on Amber Craps+!
# ==============================================================================

func is_craps_unlocked(craps_id: String, die_id: String = "") -> bool:
	var cdef := GameData.get_craps(craps_id)
	var idx: int = int(cdef.get("idx", 0))
	if idx <= 0:
		return true
	var prev_id: String = str(GameData.CRAPS_STAKES[idx - 1]["id"])
	if not die_id.is_empty():
		# Global escalator OR per-die escalator (global makes progressing fun & responsive!)
		return (prev_id in craps_cleared) or (prev_id in get_die_craps_clears(die_id))
	return prev_id in craps_cleared


func get_die_craps_clears(die_id: String) -> Array:
	if die_craps_clears.has(die_id) and typeof(die_craps_clears[die_id]) == TYPE_ARRAY:
		return die_craps_clears[die_id]
	return []


func is_die_cleared_craps(die_id: String, craps_id: String) -> bool:
	return craps_id in get_die_craps_clears(die_id)


func has_die_cleared_amber_or_higher(die_id: String) -> bool:
	for cid in get_die_craps_clears(die_id):
		var cdef := GameData.get_craps(str(cid))
		if int(cdef.get("idx", 0)) >= 6: # Amber Craps = idx 6!
			return true
	return false


func is_die_unlocked(die_id: String) -> bool:
	var ddef := GameData.get_starter_die(die_id)
	var kind: String = str(ddef.get("unlock_kind", "FREE"))
	var req: String = str(ddef.get("unlock_req", ""))
	var req_die: String = str(ddef.get("unlock_req_die", ""))
	match kind:
		"FREE":
			return true
		"CRAPS_CHAIN":
			return is_die_cleared_craps(req_die, req)
		"CRAPS":
			return req in craps_cleared
		"DIE_AMBER":
			return has_die_cleared_amber_or_higher(req)
		_:
			return false


func get_die_unlock_hint(die_id: String) -> String:
	var ddef := GameData.get_starter_die(die_id)
	var kind: String = str(ddef.get("unlock_kind", "FREE"))
	var req: String = str(ddef.get("unlock_req", ""))
	var req_die: String = str(ddef.get("unlock_req_die", ""))
	if kind == "CRAPS_CHAIN":
		var cdef := GameData.get_craps(req)
		var pdef := GameData.get_starter_die(req_die)
		return "LOCKED: Clear Pass 10 on %s with %s to unlock." % [str(cdef.get("name", req)), str(pdef.get("name", req_die))]
	elif kind == "CRAPS":
		var cdef := GameData.get_craps(req)
		return "LOCKED: Clear Pass 10 on %s to unlock." % str(cdef.get("name", req))
	elif kind == "DIE_AMBER":
		var pdef := GameData.get_starter_die(req)
		return "LOCKED: Clear Pass 10 with %s on AMBER CRAPS or higher." % str(pdef.get("name", req))
	return ""


func is_exotic_unlocked(zid: String) -> bool:
	var zdef := GameData.get_zodiac(zid)
	if not bool(zdef.get("locked_by_default", false)):
		return true
	return unlocked_exotics.has(zid)


func unlock_exotic(zid: String, allow_ritual_override: bool = false) -> bool:
	if (progression_locked and not allow_ritual_override) or zid.is_empty():
		return false
	if unlocked_exotics.has(zid):
		return false
	unlocked_exotics[zid] = true
	if not progression_locked:
		unlock_trophy("exotic_awaken")
	write_save()
	return true


func is_rune_unlocked(rid: String) -> bool:
	var rdef := GameData.get_rune(rid)
	if not bool(rdef.get("locked_by_default", false)):
		return true
	return unlocked_shadow_runes.has(rid)


func unlock_shadow_rune(rid: String, allow_ritual_override: bool = false) -> bool:
	if (progression_locked and not allow_ritual_override) or rid.is_empty():
		return false
	if unlocked_shadow_runes.has(rid):
		return false
	unlocked_shadow_runes[rid] = true
	if rid == "wunjo" and not progression_locked:
		unlock_trophy("shadow_wunjo")
	write_save()
	return true


func mark_rune_discovered(rid: String) -> void:
	if progression_locked or rid.is_empty():
		return
	if not discovered_runes.has(rid):
		discovered_runes[rid] = true
		write_save()
	unlock_trophy("r_own_%s" % rid)
	var cnt := discovered_runes.size()
	for dr in [6, 12, 21, 24]:
		if cnt >= dr:
			unlock_trophy("disc_r_%d" % dr)


func on_rune_consumed(rid: String) -> void:
	if progression_locked or rid.is_empty():
		return
	mark_rune_discovered(rid)
	unlock_trophy("r_use_%s" % rid)
	var used_cnt := inc_stat("runes_used_total", 1)
	for rm in TrophyCatalog.RUNE_USE_MILESTONES:
		if used_cnt >= rm:
			unlock_trophy("runes_used_%d" % rm)
		else:
			break


# ==============================================================================
# DISCOVERY, STICKERS & PRESTIGE TROPHIES (ORION / ORION+ / ORION++)
# ==============================================================================

func set_progression_locked(locked: bool) -> void:
	progression_locked = locked


func update_profile_username(raw_name: String) -> void:
	var clean := raw_name.strip_edges().substr(0, 18)
	if clean.is_empty():
		clean = "HIGH ROLLER"
	profile["username"] = clean
	write_save()


func get_profile_username() -> String:
	return str(profile.get("username", "HIGH ROLLER"))


func get_profile_avatar_die() -> String:
	var did := str(profile.get("avatar_die", "ivory"))
	return did if is_die_unlocked(did) else "ivory"


func cycle_profile_avatar_die() -> String:
	var unlocked_list: Array[String] = []
	for d in GameData.STARTER_DICE:
		var did := str(d["id"])
		if is_die_unlocked(did):
			unlocked_list.append(did)
	if unlocked_list.is_empty():
		return "ivory"
	var cur := get_profile_avatar_die()
	var idx := unlocked_list.find(cur)
	var nxt := unlocked_list[(idx + 1) % unlocked_list.size()]
	profile["avatar_die"] = nxt
	write_save()
	return nxt


func record_run_start(die_id: String) -> void:
	if progression_locked:
		return
	inc_stat("die_runs_%s" % die_id, 1)


func update_peak_cash(bal: BigNum) -> void:
	if progression_locked:
		return
	var cur := get_peak_cash_bn()
	if bal.gt(cur):
		stats["peak_cash_bn"] = bal.to_dict()
		if not _save_dirty:
			_save_dirty = true
			call_deferred("_flush_save")


func get_peak_cash_bn() -> BigNum:
	if stats.has("peak_cash_bn") and typeof(stats["peak_cash_bn"]) == TYPE_DICTIONARY:
		return BigNum.from_dict(stats["peak_cash_bn"])
	return BigNum.zero()


func update_highest_passe(p: int) -> void:
	if progression_locked:
		return
	if p > get_stat("highest_passe"):
		stats["highest_passe"] = p
		if not _save_dirty:
			_save_dirty = true
			call_deferred("_flush_save")


func get_most_used_zodiac() -> Dictionary:
	var best_id := ""
	var best_score := 0
	var best_trigs := 0
	for z in GameData.ZODIACS:
		var zid := str(z["id"])
		var trigs := get_stat("zt_%s" % zid)
		var picks := get_stat("z_pick_%s" % zid)
		var sc := trigs + picks * 5
		if sc > best_score:
			best_score = sc
			best_id = zid
			best_trigs = trigs
	if best_id.is_empty():
		return {}
	return {"id": best_id, "name": str(GameData.get_zodiac(best_id).get("name", "?")), "triggers": best_trigs, "picks": get_stat("z_pick_%s" % best_id)}


func get_most_played_pair() -> Dictionary:
	var best_id := ""
	var best_cnt := 0
	for t in GameData.TABLETS:
		if t.get("is_upgrade_all", false): continue
		var tid := str(t["id"])
		var cnt := get_stat("pair_play_%s" % tid)
		if cnt > best_cnt:
			best_cnt = cnt
			best_id = tid
	if best_id.is_empty():
		return {}
	var tdef := GameData.get_tablet(best_id)
	var pair: Array = tdef.get("pair", [1, 1])
	return {"id": best_id, "name": str(tdef.get("name", "?")), "pair": "%d-%d" % [int(pair[0]), int(pair[1])], "count": best_cnt}


func get_favorite_die() -> Dictionary:
	var best_id := ""
	var best_cnt := 0
	for d in GameData.STARTER_DICE:
		var did := str(d["id"])
		var cnt := get_stat("die_runs_%s" % did)
		if cnt > best_cnt:
			best_cnt = cnt
			best_id = did
	if best_id.is_empty():
		return {"id": "ivory", "name": "IVORY DIE", "runs": 0}
	return {"id": best_id, "name": str(GameData.get_starter_die(best_id).get("name", "IVORY DIE")), "runs": best_cnt}


func get_profile_rank_title() -> String:
	if is_trophy_unlocked("meta_all"): return "BOXCARS OMNIPOTENT"
	if is_trophy_unlocked("orion_pp"): return "ORION++"
	if is_trophy_unlocked("orion_plus"): return "ORION+"
	if is_trophy_unlocked("orion_tier"): return "ORION"
	if is_trophy_unlocked("cash_nan"): return "BEYOND INFINITY"
	if is_trophy_unlocked("craps_obsidian"): return "OBSIDIAN CROWN"
	if is_trophy_unlocked("pass_10"): return "PASS MASTER"
	if get_stat("wins_total") >= 25: return "HIGH ROLLER"
	return "PIT CHALLENGER"


func mark_zodiac_discovered(zid: String) -> void:
	if progression_locked:
		return
	if not discovered_zodiacs.has(zid):
		discovered_zodiacs[zid] = true
		write_save()
	unlock_trophy("z_own_%s" % zid)
	var cnt := discovered_zodiacs.size()
	for dz in [10, 25, 50, 81, 90]:
		if cnt >= dz:
			unlock_trophy("disc_z_%d" % dz)


func mark_tablet_discovered(tid: String) -> void:
	if progression_locked or tid == "taw":
		return
	if not discovered_tablets.has(tid):
		discovered_tablets[tid] = true
		write_save()
	unlock_trophy("t_own_%s" % tid)
	var cnt := discovered_tablets.size()
	for dt in [5, 10, 15, 21]:
		if cnt >= dt:
			unlock_trophy("disc_t_%d" % dt)


func get_zodiac_sticker(zid: String) -> int:
	return int(zodiac_stickers.get(zid, -1))


func get_tablet_sticker(tid: String) -> int:
	return int(tablet_stickers.get(tid, -1))


func record_pass10_victory(die_id: String, craps_id: String, chaos_on: bool, owned_zodiac_ids: Array, owned_tablet_ids: Array, sold_any: bool = true, rerolled_any: bool = true) -> void:
	if progression_locked:
		return
	var cdef := GameData.get_craps(craps_id)
	var c_idx := int(cdef.get("idx", 0))

	if not (craps_id in craps_cleared):
		craps_cleared.append(craps_id)
	var d_clears: Array = get_die_craps_clears(die_id).duplicate()
	if not (craps_id in d_clears):
		d_clears.append(craps_id)
		die_craps_clears[die_id] = d_clears

	# Award Craps Completion Stickers to every held Zodiac & Tablet!
	for zid in owned_zodiac_ids:
		var s := str(zid)
		discovered_zodiacs[s] = true
		if c_idx > get_zodiac_sticker(s):
			zodiac_stickers[s] = c_idx
		unlock_trophy("z_own_%s" % s)
		unlock_trophy("z_win_%s" % s)
		if c_idx >= 9:
			unlock_trophy("z_obs_%s" % s)
	for tid in owned_tablet_ids:
		var s := str(tid)
		if s == "taw": continue
		discovered_tablets[s] = true
		if c_idx > get_tablet_sticker(s):
			tablet_stickers[s] = c_idx
		unlock_trophy("t_own_%s" % s)
		if c_idx >= 9:
			unlock_trophy("t_obs_%s" % s)

	# Pass 10 + Die x Craps Matrix + Escalator Craps + Chaos + Challenges
	unlock_trophy("pass_10")
	unlock_trophy("dc_%s_%s" % [die_id, craps_id])
	unlock_trophy("craps_%s" % craps_id.replace("_craps", ""))
	if c_idx >= 6: unlock_trophy("craps_amber")
	if c_idx >= 9: unlock_trophy("craps_obsidian")
	if chaos_on:
		unlock_trophy("chaos_clear")
		unlock_trophy("die_chaos_%s" % die_id)
	if not sold_any:
		unlock_trophy("no_sell_p10")
	if not rerolled_any:
		unlock_trophy("no_reroll_p10")

	var p10_cnt := inc_stat("p10_wins", 1)
	for pw in TrophyCatalog.PASS10_WIN_MILESTONES:
		if p10_cnt >= pw:
			unlock_trophy("p10wins_%d" % pw)

	# Total Craps sticker milestone (100+ sticker tiers across items!)
	var total_st := 0
	for k in zodiac_stickers.keys():
		total_st += int(zodiac_stickers[k]) + 1
	for k in tablet_stickers.keys():
		total_st += int(tablet_stickers[k]) + 1
	if total_st >= 100:
		unlock_trophy("stickers_100")

	# Discovery counts
	for dz in [10, 25, 50, 81, 90]:
		if discovered_zodiacs.size() >= dz: unlock_trophy("disc_z_%d" % dz)
	for dt in [5, 10, 15, 21]:
		if discovered_tablets.size() >= dt: unlock_trophy("disc_t_%d" % dt)

	check_prestige_trophies()
	write_save()


func check_prestige_trophies() -> void:
	var all_dice_unlocked := true
	var all_dice_all_craps := true
	for d in GameData.STARTER_DICE:
		var did: String = str(d["id"])
		if not is_die_unlocked(did):
			all_dice_unlocked = false
			all_dice_all_craps = false
		elif get_die_craps_clears(did).size() < GameData.CRAPS_STAKES.size():
			all_dice_all_craps = false

	if all_dice_unlocked:
		unlock_trophy("orion_tier")
	if all_dice_unlocked and all_dice_all_craps:
		unlock_trophy("orion_plus")

		var all_max_stickers := true
		for z in GameData.ZODIACS:
			if bool(z.get("locked_by_default", false)):
				continue
			if get_zodiac_sticker(str(z["id"])) < 9:
				all_max_stickers = false
				break
		if all_max_stickers:
			for t in GameData.TABLETS:
				if t.get("is_upgrade_all", false):
					continue
				if get_tablet_sticker(str(t["id"])) < 9:
					all_max_stickers = false
					break
		if all_max_stickers:
			unlock_trophy("orion_pp")


func is_trophy_unlocked(trophy_id: String) -> bool:
	return unlocked_trophies.has(trophy_id)


func unlock_trophy(trophy_id: String) -> bool:
	if progression_locked or unlocked_trophies.has(trophy_id):
		return false
	var def: Dictionary = GameData.get_trophy(trophy_id)
	if def.is_empty():
		return false
	unlocked_trophies[trophy_id] = {"unlocked_at": _timestamp()}
	write_save()
	trophy_unlocked.emit(def)
	if not _checking_meta:
		_checking_meta = true
		_check_meta_trophies()
		_checking_meta = false
	return true


func _check_meta_trophies() -> void:
	var cnt := unlocked_trophies.size()
	for m in TrophyCatalog.META_MILESTONES:
		if cnt >= m and not unlocked_trophies.has("meta_%d" % m):
			unlock_trophy("meta_%d" % m)
			cnt = unlocked_trophies.size()
	if not unlocked_trophies.has("meta_all") and unlocked_trophies.size() >= GameData.TROPHIES.size() - 1:
		unlock_trophy("meta_all")


func inc_stat(key: String, delta: int = 1) -> int:
	if progression_locked:
		return int(stats.get(key, 0))
	var nv := int(stats.get(key, 0)) + delta
	stats[key] = nv
	if not _save_dirty:
		_save_dirty = true
		call_deferred("_flush_save")
	return nv


func get_stat(key: String) -> int:
	return int(stats.get(key, 0))


func _bn_meets_tier(val: BigNum, tier: Dictionary) -> bool:
	var te := int(tier["e"])
	if te >= 1000:
		return val.is_nan_flag
	if val.is_nan_flag:
		return true
	if not val.is_positive():
		return false
	if val.e > te:
		return true
	if val.e < te:
		return false
	return val.m + 1e-9 >= float(tier["m"])


func check_bankroll_trophies(bal: BigNum) -> void:
	if progression_locked:
		return
	update_peak_cash(bal)
	for bt in TrophyCatalog.BANKROLL_TIERS:
		if _bn_meets_tier(bal, bt):
			unlock_trophy(str(bt["id"]))
		else:
			break


func check_wager_trophies(wager: BigNum) -> void:
	for wt in TrophyCatalog.WAGER_TIERS:
		if _bn_meets_tier(wager, wt):
			unlock_trophy(str(wt["id"]))
		else:
			break


func check_payout_trophies(payout: BigNum) -> void:
	for pt in TrophyCatalog.PAYOUT_TIERS:
		if _bn_meets_tier(payout, pt):
			unlock_trophy(str(pt["id"]))
		else:
			break


func on_item_acquired(item_type: String, item_id: String, edition: String = "", level: int = 1, natural_shop: bool = false, allow_ritual_override: bool = false) -> void:
	if progression_locked:
		if allow_ritual_override:
			if item_type == "ZODIAC":
				if GameData.is_exotic_zodiac(item_id) and not discovered_zodiacs.has(item_id):
					discovered_zodiacs[item_id] = true
					write_save()
				if edition == "shadow" and natural_shop:
					unlock_shadow_rune("othala", true)
			elif item_type == "TABLET" and edition == "shadow" and natural_shop:
				unlock_shadow_rune("thurisaz", true)
		return
	if item_type == "ZODIAC":
		inc_stat("z_pick_%s" % item_id, 1)
		mark_zodiac_discovered(item_id)
		if not edition.is_empty():
			unlock_trophy("pull_edition")
			var ed_cnt := inc_stat("ed_%s" % edition, 1)
			unlock_trophy("pull_shadow" if edition == "shadow" else ("ed1_%s" % edition))
			if ed_cnt >= 5: unlock_trophy("ed5_%s" % edition)
			if ed_cnt >= 25: unlock_trophy("ed25_%s" % edition)
			if edition == "shadow" and natural_shop:
				unlock_shadow_rune("othala")
	elif item_type == "TABLET":
		if item_id == "taw":
			unlock_trophy("taw_used")
			return
		mark_tablet_discovered(item_id)
		on_tablet_level_reached(item_id, level)
		if not edition.is_empty():
			unlock_trophy("pull_edition")
			var ed_cnt := inc_stat("ed_%s" % edition, 1)
			unlock_trophy("pull_shadow" if edition == "shadow" else ("ed1_%s" % edition))
			if ed_cnt >= 5: unlock_trophy("ed5_%s" % edition)
			if ed_cnt >= 25: unlock_trophy("ed25_%s" % edition)
			if edition == "shadow" and natural_shop:
				unlock_shadow_rune("thurisaz")
	elif item_type == "RUNE":
		mark_rune_discovered(item_id)


func on_tablet_level_reached(tablet_id: String, lvl: int) -> void:
	if tablet_id == "taw":
		return
	if lvl >= 10:
		unlock_trophy("tablet_lv10")
		unlock_trophy("t_lv10_%s" % tablet_id)
	if lvl >= 20:
		unlock_trophy("tablet_lv20")
		unlock_trophy("t_lv20_%s" % tablet_id)


func on_roll_resolved(info: Dictionary) -> void:
	if progression_locked:
		return
	var h_cnt := inc_stat("hands_total", 1)
	for hm in TrophyCatalog.HAND_MILESTONES:
		if h_cnt >= hm: unlock_trophy("hands_%d" % hm)
		else: break

	var p1_all := int(info.get("p1", 0))
	var p2_all := int(info.get("p2", 0))
	var played_t := GameData.get_tablet_by_pair(p1_all, p2_all)
	if not played_t.is_empty():
		inc_stat("pair_play_%s" % str(played_t["id"]), 1)

	var stk_all := int(info.get("win_streak", 0))
	if stk_all > get_stat("best_streak"):
		stats["best_streak"] = stk_all

	var wager: BigNum = info.get("wager", BigNum.zero())
	check_wager_trophies(wager)

	# Triggered Zodiacs tracking (10 / 100 triggers per Zodiac)
	var trig_ids: Array = info.get("triggered_zodiac_ids", [])
	for zid in trig_ids:
		var s := str(zid)
		if s.is_empty(): continue
		var zc := inc_stat("zt_%s" % s, 1)
		if zc >= 10: unlock_trophy("z_trig10_%s" % s)
		if zc >= 100: unlock_trophy("z_trig100_%s" % s)

	var outcome: String = str(info.get("outcome", "LOSS"))
	if outcome == "WIN":
		var w_cnt := inc_stat("wins_total", 1)
		for wm in TrophyCatalog.WIN_MILESTONES:
			if w_cnt >= wm:
				unlock_trophy("first_win" if wm == 1 else ("wins_%d" % wm))
			else:
				break

		var stk := int(info.get("win_streak", 0))
		for sm in TrophyCatalog.STREAK_MILESTONES:
			if stk >= sm:
				unlock_trophy("on_fire" if sm == 5 else ("streak_%d" % sm))
			else:
				break

		var mult := float(info.get("total_mult", 0.0))
		for mt in TrophyCatalog.MULT_MILESTONES:
			if mult >= float(mt["val"]):
				unlock_trophy(str(mt["id"]))
			else:
				break

		var payout: BigNum = info.get("payout", BigNum.zero())
		check_payout_trophies(payout)

		var p_sum := int(info.get("p_sum", 0))
		if p_sum >= 2 and p_sum <= 24:
			unlock_trophy("sum_w_%d" % p_sum)

		var p1 := int(info.get("p1", 0))
		var p2 := int(info.get("p2", 0))
		var pair_t := GameData.get_tablet_by_pair(p1, p2)
		if not pair_t.is_empty():
			var ptid: String = str(pair_t["id"])
			var pwc := inc_stat("pw_%s" % ptid, 1)
			if pwc >= 10: unlock_trophy("pair_w10_%s" % ptid)
			if pwc >= 50: unlock_trophy("pair_w50_%s" % ptid)

		if bool(info.get("is_doubles", false)):
			var dc := inc_stat("doubles_total", 1)
			for dm in TrophyCatalog.DOUBLES_MILESTONES:
				if dc >= dm: unlock_trophy("doubles_%d" % dm)
				else: break
			if p1 == 1 and p2 == 1: unlock_trophy("snake_charmer")
			if p1 == 6 and p2 == 6: unlock_trophy("boxcars_hit")

		if p1 == 6 and p2 == 6 and int(info.get("orion_die", 0)) == 6:
			unlock_trophy("orion_triple_six")

		if bool(info.get("was_all_in", false)):
			var ac := inc_stat("allin_wins", 1)
			for am in TrophyCatalog.ALLIN_MILESTONES:
				if ac >= am: unlock_trophy("allin_w_%d" % am)
				else: break

		var venue_id: String = str(info.get("venue_id", ""))
		if not venue_id.is_empty():
			var vc := inc_stat("vw_%s" % venue_id, 1)
			if vc >= 25:
				unlock_trophy("venue_%s" % venue_id)
	elif outcome == "PUSH":
		var pc := inc_stat("pushes_total", 1)
		for pm in TrophyCatalog.PUSH_MILESTONES:
			if pc >= pm: unlock_trophy("pushes_%d" % pm)
			else: break
	else:
		var lc := inc_stat("losses_total", 1)
		for lm in TrophyCatalog.LOSS_MILESTONES:
			if lc >= lm: unlock_trophy("losses_%d" % lm)
			else: break

	if float(info.get("capricorn_bonus", 0.0)) >= 100.0:
		unlock_trophy("capricorn_100x")
	if int(info.get("d_sum", 0)) < 0:
		unlock_trophy("sekhmet_negative")


func on_boss_defeated(boss_id: String, passe: int, craps_idx: int, bets_used: int, zodiac_count: int, faith_unlocked: bool) -> void:
	if progression_locked:
		return
	inc_stat("bosses_slain", 1)
	update_highest_passe(passe)
	if passe >= 1 and passe <= 10:
		unlock_trophy("pass_%d" % passe)
	elif passe > 10:
		for ep in TrophyCatalog.ENDLESS_MILESTONES:
			if passe >= ep:
				unlock_trophy("endless_%d" % ep)
			else:
				break

	if not boss_id.is_empty():
		var bk := inc_stat("bk_%s" % boss_id, 1)
		if bk >= 1: unlock_trophy("boss_1_%s" % boss_id)
		if bk >= 3: unlock_trophy("boss_3_%s" % boss_id)
		if bk >= 10: unlock_trophy("boss_10_%s" % boss_id)
		if craps_idx >= 6: unlock_trophy("boss_amb_%s" % boss_id)
		if craps_idx >= 9: unlock_trophy("boss_obs_%s" % boss_id)
		if boss_id == "faith" and faith_unlocked: unlock_trophy("beat_faith")
		elif boss_id == "justice": unlock_trophy("beat_justice")
		elif boss_id == "lucre": unlock_trophy("beat_lucre")

	if zodiac_count == 0:
		unlock_trophy("naked_boss")
	if bets_used == 1:
		unlock_trophy("one_shot_boss")


func on_shop_event(kind: String, extra: Dictionary = {}) -> void:
	if progression_locked:
		return
	match kind:
		"visit":
			var sv := inc_stat("shop_visits", 1)
			for m in TrophyCatalog.SHOP_VISIT_MILESTONES:
				if sv >= m: unlock_trophy("shop_v_%d" % m)
				else: break
			if bool(extra.get("got_interest", false)):
				if inc_stat("interest_collected", 1) >= 50:
					unlock_trophy("interest_50")
		"reroll":
			var rr := inc_stat("rerolls_total", 1)
			for m in TrophyCatalog.REROLL_MILESTONES:
				if rr >= m: unlock_trophy("reroll_%d" % m)
				else: break
			var spree := int(extra.get("shop_rerolls", 0))
			for m in TrophyCatalog.SPREE_MILESTONES:
				if spree >= m: unlock_trophy("spree_%d" % m)
				else: break
		"buy":
			var bi := inc_stat("items_bought", 1)
			for m in TrophyCatalog.BUY_MILESTONES:
				if bi >= m: unlock_trophy("bought_%d" % m)
				else: break
		"sell":
			var si := inc_stat("items_sold", 1)
			for m in TrophyCatalog.SELL_MILESTONES:
				if si >= m: unlock_trophy("sold_%d" % m)
				else: break
		"pack":
			var pk := inc_stat("packs_opened", 1)
			for m in TrophyCatalog.PACK_TOTAL_MILESTONES:
				if pk >= m: unlock_trophy("packs_%d" % m)
				else: break
			var pid := str(extra.get("pack_id", ""))
			if not pid.is_empty():
				var pc := inc_stat("pk_%s" % pid, 1)
				for c in [1, 10, 50]:
					if pc >= c: unlock_trophy("pk_%s_%d" % [pid, c])
		"lease":
			var lc := inc_stat("leases_taken", 1)
			for c in [1, 5, 20]:
				if lc >= c: unlock_trophy("lease_%d" % c)
		"extend":
			var ec := inc_stat("debt_extends", 1)
			for c in [1, 5, 15]:
				if ec >= c: unlock_trophy("extend_%d" % c)
		"buyout":
			var bc := inc_stat("debt_buyouts", 1)
			if bc >= 1: unlock_trophy("debt_buyout")
			if bc >= 5: unlock_trophy("buyout_5")
			if bc >= 15: unlock_trophy("buyout_15")
		"taw":
			unlock_trophy("taw_used")


func get_unlocked_count() -> int:
	return unlocked_trophies.size()


func record_run(outcome: String, final_cash_str: String, peak_cash_str: String, craps_name: String, rounds: int, venue: String, run_seed: String, starter_die: String, passe_reached: int, chaos_on: bool, seeded_run: bool = false) -> void:
	var tags := ""
	if chaos_on: tags += " [CHAOS]"
	if seeded_run: tags += " [SEEDED]"
	var entry := {
		"date": _timestamp(),
		"outcome": outcome,
		"final_cash": final_cash_str,
		"peak_cash": peak_cash_str,
		"craps": craps_name + tags,
		"rounds": rounds,
		"venue": venue,
		"seed": run_seed,
		"starter_die": starter_die,
		"passe": passe_reached,
		"seeded": seeded_run,
	}
	run_history.push_front(entry)
	if run_history.size() > MAX_HISTORY:
		run_history.resize(MAX_HISTORY)
	if not seeded_run and not progression_locked:
		update_highest_passe(passe_reached)
		var rc := inc_stat("runs_completed", 1)
		for rm in TrophyCatalog.RUN_MILESTONES:
			if rc >= rm: unlock_trophy("runs_%d" % rm)
			else: break
	write_save()


func _timestamp() -> String:
	var dt := Time.get_datetime_dict_from_system()
	return "%04d-%02d-%02d %02d:%02d" % [dt["year"], dt["month"], dt["day"], dt["hour"], dt["minute"]]
