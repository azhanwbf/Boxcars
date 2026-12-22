extends Node

# ==============================================================================
# BOXCARS 1.0.0b2 — Core Run Engine
# - BigNum Cash/Pot/Quotas (displays NaN > e999, real internal math to e32767!)
# - 6 Zodiac Color Systems (81 Base + 9 Secret Exotics + Huanglong 4th Die!)
# - 24 Holdable Elder Futhark Nordic Runes (3-Slot Rune Pouch: Zodiac/Tablet/Dice)
# - 8 Redesigned Editions (Bronze..Shadow, Astral replaces Eternal)
# - 10 Shops (6 Zodiac, 1 Rune, 1 Tablet, 2 Variety — Vedic lowest odds!)
# - 15 Redesigned Starter Dice + 10 Redesigned Craps Stakes + 21 Bosses
# ==============================================================================

signal state_changed()
signal venue_changed(tier_data: Dictionary, venue_data: Dictionary, tier_shifted: bool)
signal inventory_changed()
signal run_ended(outcome: String, summary: Dictionary)

const SEED_ALPHABET := "ABCDEFGHJKLMNPQRSTUVWXYZ23456789"

var active_run: bool = false
var run_seed: String = ""
var craps_id: String = "ivory_craps"
var craps_idx: int = 0
var chaos_mode: bool = false
var starter_die_id: String = "ivory"
var is_seeded_run: bool = false

var balance: BigNum = BigNum.from_int(10000)
var pot: BigNum = BigNum.zero()
var last_bet_amount: BigNum = BigNum.zero()
var peak_balance: BigNum = BigNum.from_int(10000)
var round_number: int = 0

var win_streak: int = 0
var max_win_streak: int = 0
var consecutive_losses: int = 0
var leo_streak: int = 0
var capricorn_bonus: float = 0.0
var ophiuchus_bonus: float = 0.0
var libra_bonus: float = 0.0
var cancer_bonus: float = 0.0
var aquarius_bonus: float = 0.0
var gold_compound_bonus: float = 0.0
var next_dealer_roll: Array = []

var hands_won: int = 0
var hands_lost: int = 0
var hands_pushed: int = 0
var run_sold_any: bool = false
var run_rerolled_any: bool = false
var nan_reached_prompted: bool = false
var ever_reached_nan: bool = false

# Pass Loop State
var current_passe: int = 1
var passe_phase: String = "STANDARD" # "STANDARD", "SHOP", "MAJOR"
var endless_mode: bool = false
var standard_bets_target: int = 4
var standard_bets_done: int = 0
var pass_bets_done: int = 0

# Major Pass Boss State (+ Dual Boss on Obsidian Pass 10!)
var active_boss_id: String = ""
var active_boss_id_2: String = ""
var upcoming_boss_id: String = ""
var last_boss_id: String = ""
var major_quota: BigNum = BigNum.from_int(7500)
var major_earned: BigNum = BigNum.zero()
var major_bets_done: int = 0
var faith_unlocked: bool = false
var hope_disabled_idx: int = -1
var hope_disabled_tablet_id: String = ""
var envy_copied_zodiac_id: String = ""
var gluttony_disabled_uids: Array[int] = []
var chastity_pair: Array = []
var chastity_streak: int = 0
var fortitude_streak: int = 0
var lucre_chain_level: int = 0
var lucre_required_wager: BigNum = BigNum.zero()
var prudence_next_dealer: Array = []

# Per-Pass & Zodiac Engine Trackers
var aries_used_this_pass: bool = false
var birch_used_this_pass: bool = false
var birch_uses_this_pass: int = 0
var snake_used_this_pass: bool = false
var snake_uses_this_pass: int = 0
var isis_used_this_pass: bool = false
var isis_uses_this_pass: int = 0
var mut_used_this_pass: bool = false
var mut_uses_this_pass: int = 0
var thoth_uses_this_pass: int = 0
var grahan_free_rerolls_used: int = 0
var thoth_revealed_this_turn: bool = false
var ox_min_p1: int = 1
var horse_pass_bets: int = 0
var set_low_rolls_left: int = 0
var last_played_pair: Array = []
var last_sold_zodiacs: Array = []
var free_zodiacs_next_shop: int = 0
var free_rerolls_next_shop: int = 0
var tortoise_cur_pass_peak: int = 1
var tortoise_locked_val: int = 0
var pass_first_bet_silenced_uid: int = -1
var runes_consumed_this_pass: int = 0
var othala_applied_this_run: bool = false
var thurisaz_applied_this_run: bool = false

# Starter Die Special State
var brass_loss_interest: float = 0.0
var last_shop_interest: BigNum = BigNum.zero()
var amber_frozen_slot: int = -1
var amber_frozen_val: int = 0
var chaos_shop_mult: float = 1.0
var dealer_zodiacs: Array = []

# Obsidian Die Interactive Reroll State
var pending_roll_active: bool = false
var pending_p1: int = 1
var pending_p2: int = 1
var pending_d1: int = 1
var pending_d2: int = 1
var pending_wager: BigNum = BigNum.zero()
var pending_was_all_in: bool = false
var obsidian_reroll_used: bool = false

# Deterministic RNG streams
var _rng_dice: RandomNumberGenerator = RandomNumberGenerator.new()
var _rng_shop: RandomNumberGenerator = RandomNumberGenerator.new()
var _next_uid: int = 1

# Shop, Booster Packs & Loan state
var last_shopkeepers: Array[String] = []
var current_shop_keeper: String = "mr_west"
var current_shop_stock: Array = [] # [{type, id, edition, price: BigNum, lease_price: BigNum, sold, locked}]
var current_shop_packs: Array = [] # [{pack_id, price: BigNum, opened, discounted}]
var shop_reroll_cost: BigNum = BigNum.from_int(1000)
var shop_reroll_count: int = 0
var shop_bankroll_ref: BigNum = BigNum.from_int(10000)
var shop_pending: bool = false
var shop_open: bool = false
var shop_bought_anything: bool = false
var grahan_free_reroll_used: bool = false

var active_pack_id: String = ""
var active_pack_choices: Array = []
var active_pack_picks_left: int = 0
var active_loan: Variant = null

# Inventory (Left Dock Tablets + Left Dock 3-Slot Rune Pouch + Active Dice Runes + Right Dock Zodiacs)
var tablets: Array = []          # [{id, pair, level, edition, rune}]
var global_tablet_levels: Dictionary = {}
var rune_pouch: Array = []       # [{uid, id, aett, edition, shadow}]
var active_dice_runes: Array = [] # [{id, edition, charges, passes_left, boosted}]
var zodiacs: Array = []          # [{uid, id, category, base_price, bought_price, leased, edition, rune, bets_seen, sell_bonus_pct, stored, consumed_count}]


static func generate_random_seed() -> String:
	var rng := RandomNumberGenerator.new()
	rng.randomize()
	var s := ""
	for i in range(8):
		if i == 4: s += "-"
		s += SEED_ALPHABET[rng.randi_range(0, SEED_ALPHABET.length() - 1)]
	return s


static func normalize_seed(raw: String) -> String:
	var cleaned := raw.strip_edges().to_upper()
	return generate_random_seed() if cleaned.is_empty() else cleaned.substr(0, 32)


func get_ritual_seed_config() -> Dictionary:
	return GameData.get_ritual_seed_config(run_seed)


func is_ritual_seed() -> bool:
	return not get_ritual_seed_config().is_empty()


func can_unlock_exotic(zid: String) -> bool:
	if not is_seeded_run:
		return true
	var rcfg := get_ritual_seed_config()
	if rcfg.is_empty():
		return false
	return zid in rcfg.get("exotics", [])


func can_unlock_shadow_rune() -> bool:
	if not is_seeded_run:
		return true
	return str(get_ritual_seed_config().get("group", "")) == "hunab_ku"


func _seed_rngs(seed_str: String) -> void:
	_rng_dice = RandomNumberGenerator.new()
	_rng_dice.seed = hash("BOXCARS02_DICE::" + seed_str)
	_rng_shop = RandomNumberGenerator.new()
	_rng_shop.seed = hash("BOXCARS02_SHOP::" + seed_str)


func _seeded_shuffle(arr: Array, rng: RandomNumberGenerator) -> void:
	for i in range(arr.size() - 1, 0, -1):
		var j := rng.randi_range(0, i)
		var tmp: Variant = arr[i]
		arr[i] = arr[j]
		arr[j] = tmp


func _alloc_uid() -> int:
	var id := _next_uid
	_next_uid += 1
	return id


# ==============================================================================
# RUN LIFECYCLE + AUTO-SAVE / CONTINUE LAST SAVED RUN
# ==============================================================================

func start_new_run(c_id: String = "ivory_craps", custom_seed: String = "", die_id: String = "ivory", is_chaos: bool = false, seeded_flag: bool = false) -> void:
	var cdef := GameData.get_craps(c_id)
	craps_id = str(cdef["id"])
	craps_idx = int(cdef["idx"])
	chaos_mode = is_chaos
	starter_die_id = die_id if not GameData.get_starter_die(die_id).is_empty() else "ivory"
	is_seeded_run = seeded_flag
	SaveManager.set_progression_locked(is_seeded_run)
	SaveManager.record_run_start(starter_die_id)
	run_seed = normalize_seed(custom_seed)
	_seed_rngs(run_seed)
	_next_uid = 1

	active_run = true
	endless_mode = false
	current_passe = 1
	passe_phase = "STANDARD"
	pass_bets_done = 0

	var rcfg := get_ritual_seed_config()
	if str(rcfg.get("group", "")) == "banshee":
		# BANSHEERITUAL: Starts at $5.00e999 so 1 Boxcars win breaks e999 into NaN!
		balance = BigNum.from_sci(5.0, 999)
	elif not rcfg.is_empty():
		balance = BigNum.from_int(50000)
	else:
		var start_cash := 10000 if (starter_die_id == "brass" or craps_idx < 3) else 5000
		balance = BigNum.from_int(start_cash)
	pot = BigNum.zero()
	last_bet_amount = BigNum.zero()
	peak_balance = balance.clone()
	round_number = 0

	win_streak = 0
	max_win_streak = 0
	consecutive_losses = 0
	leo_streak = 0
	capricorn_bonus = 0.0
	ophiuchus_bonus = 0.0
	libra_bonus = 0.0
	cancer_bonus = 0.0
	aquarius_bonus = 0.0
	gold_compound_bonus = 0.0
	next_dealer_roll = []
	hands_won = 0
	hands_lost = 0
	hands_pushed = 0
	run_sold_any = false
	run_rerolled_any = false
	nan_reached_prompted = false
	ever_reached_nan = false

	active_boss_id = ""
	active_boss_id_2 = ""
	upcoming_boss_id = ""
	last_boss_id = ""
	major_quota = GameData.get_passe_quota_bn(1, craps_idx, balance)
	major_earned = BigNum.zero()
	major_bets_done = 0
	shop_bankroll_ref = balance.clone()
	shop_reroll_count = 0
	_reset_boss_trackers()
	_reset_pass_trackers()

	last_played_pair = []
	last_sold_zodiacs.clear()
	free_zodiacs_next_shop = 0
	free_rerolls_next_shop = 0
	tortoise_cur_pass_peak = 1
	tortoise_locked_val = 0
	othala_applied_this_run = false
	thurisaz_applied_this_run = false
	set_low_rolls_left = 0

	brass_loss_interest = 0.0
	last_shop_interest = BigNum.zero()
	amber_frozen_slot = -1
	amber_frozen_val = 0
	chaos_shop_mult = 1.0
	dealer_zodiacs.clear()
	pending_roll_active = false
	obsidian_reroll_used = false

	tablets.clear()
	global_tablet_levels.clear()
	rune_pouch.clear()
	active_dice_runes.clear()
	zodiacs.clear()
	active_loan = null
	last_shopkeepers.clear()
	shop_pending = false
	shop_open = false
	shop_bought_anything = false
	grahan_free_reroll_used = false
	grahan_free_rerolls_used = 0
	_clear_active_pack()

	if starter_die_id == "terracotta":
		var pair_tablets: Array = []
		for t in GameData.TABLETS:
			if not t.get("is_upgrade_all", false):
				pair_tablets.append(t["id"])
		var pick_tid: String = str(pair_tablets[_rng_shop.randi_range(0, pair_tablets.size() - 1)])
		add_or_upgrade_tablet(pick_tid, 3)

	_begin_standard_passe()
	_preroll_next_dealer()
	SaveManager.update_peak_cash(balance)
	_autosave_run()
	state_changed.emit()
	inventory_changed.emit()
	venue_changed.emit(get_current_tier_data(), get_current_venue_data(), true)


func resume_saved_run() -> bool:
	if not SaveManager.has_saved_run():
		return false
	var d: Dictionary = SaveManager.saved_run
	active_run = true
	run_seed = str(d.get("run_seed", "RESUMED"))
	craps_id = str(d.get("craps_id", "ivory_craps"))
	craps_idx = int(GameData.get_craps(craps_id)["idx"])
	chaos_mode = bool(d.get("chaos_mode", false))
	starter_die_id = str(d.get("starter_die_id", "ivory"))
	is_seeded_run = bool(d.get("is_seeded_run", false))
	SaveManager.set_progression_locked(is_seeded_run)

	balance = BigNum.from_dict(d.get("balance")).round_to_10()
	pot = BigNum.from_dict(d.get("pot")).round_to_10()
	last_bet_amount = BigNum.from_dict(d.get("last_bet_amount")).round_to_10()
	peak_balance = BigNum.from_dict(d.get("peak_balance")).round_to_10()
	round_number = int(d.get("round_number", 0))
	win_streak = int(d.get("win_streak", 0))
	max_win_streak = int(d.get("max_win_streak", 0))
	consecutive_losses = int(d.get("consecutive_losses", 0))
	leo_streak = int(d.get("leo_streak", 0))
	capricorn_bonus = float(d.get("capricorn_bonus", 0.0))
	ophiuchus_bonus = float(d.get("ophiuchus_bonus", 0.0))
	libra_bonus = float(d.get("libra_bonus", 0.0))
	cancer_bonus = float(d.get("cancer_bonus", 0.0))
	aquarius_bonus = float(d.get("aquarius_bonus", 0.0))
	gold_compound_bonus = float(d.get("gold_compound_bonus", 0.0))
	next_dealer_roll = d.get("next_dealer_roll", []).duplicate()
	hands_won = int(d.get("hands_won", 0))
	hands_lost = int(d.get("hands_lost", 0))
	hands_pushed = int(d.get("hands_pushed", 0))
	run_sold_any = bool(d.get("run_sold_any", false))
	run_rerolled_any = bool(d.get("run_rerolled_any", false))
	nan_reached_prompted = bool(d.get("nan_reached_prompted", false))
	ever_reached_nan = bool(d.get("ever_reached_nan", balance.is_nan_flag))

	current_passe = maxi(1, int(d.get("current_passe", 1)))
	passe_phase = str(d.get("passe_phase", "STANDARD"))
	endless_mode = bool(d.get("endless_mode", false))
	standard_bets_target = maxi(1, int(d.get("standard_bets_target", 4)))
	standard_bets_done = int(d.get("standard_bets_done", 0))
	pass_bets_done = int(d.get("pass_bets_done", 0))

	active_boss_id = str(d.get("active_boss_id", ""))
	active_boss_id_2 = str(d.get("active_boss_id_2", ""))
	upcoming_boss_id = str(d.get("upcoming_boss_id", ""))
	last_boss_id = str(d.get("last_boss_id", ""))
	major_quota = BigNum.from_dict(d.get("major_quota"))
	major_earned = BigNum.from_dict(d.get("major_earned"))
	major_bets_done = int(d.get("major_bets_done", 0))
	faith_unlocked = bool(d.get("faith_unlocked", false))
	hope_disabled_idx = int(d.get("hope_disabled_idx", -1))
	hope_disabled_tablet_id = str(d.get("hope_disabled_tablet_id", ""))
	envy_copied_zodiac_id = str(d.get("envy_copied_zodiac_id", ""))
	gluttony_disabled_uids.clear()
	for u in d.get("gluttony_disabled_uids", []): gluttony_disabled_uids.append(int(u))
	chastity_pair = d.get("chastity_pair", []).duplicate()
	chastity_streak = int(d.get("chastity_streak", 0))
	fortitude_streak = int(d.get("fortitude_streak", 0))
	lucre_chain_level = int(d.get("lucre_chain_level", 0))
	lucre_required_wager = BigNum.from_dict(d.get("lucre_required_wager"))
	prudence_next_dealer = d.get("prudence_next_dealer", []).duplicate()

	aries_used_this_pass = bool(d.get("aries_used_this_pass", false))
	birch_used_this_pass = bool(d.get("birch_used_this_pass", false))
	birch_uses_this_pass = int(d.get("birch_uses_this_pass", 1 if birch_used_this_pass else 0))
	snake_used_this_pass = bool(d.get("snake_used_this_pass", false))
	snake_uses_this_pass = int(d.get("snake_uses_this_pass", 1 if snake_used_this_pass else 0))
	isis_used_this_pass = bool(d.get("isis_used_this_pass", false))
	isis_uses_this_pass = int(d.get("isis_uses_this_pass", 1 if isis_used_this_pass else 0))
	mut_used_this_pass = bool(d.get("mut_used_this_pass", false))
	mut_uses_this_pass = int(d.get("mut_uses_this_pass", 1 if mut_used_this_pass else 0))
	thoth_uses_this_pass = int(d.get("thoth_uses_this_pass", 0))
	grahan_free_rerolls_used = int(d.get("grahan_free_rerolls_used", 0))
	thoth_revealed_this_turn = false
	ox_min_p1 = maxi(1, int(d.get("ox_min_p1", 1)))
	horse_pass_bets = int(d.get("horse_pass_bets", 0))
	set_low_rolls_left = int(d.get("set_low_rolls_left", 0))
	last_played_pair = d.get("last_played_pair", []).duplicate()
	last_sold_zodiacs = d.get("last_sold_zodiacs", []).duplicate()
	free_zodiacs_next_shop = int(d.get("free_zodiacs_next_shop", 0))
	free_rerolls_next_shop = int(d.get("free_rerolls_next_shop", 0))
	tortoise_cur_pass_peak = maxi(1, int(d.get("tortoise_cur_pass_peak", 1)))
	tortoise_locked_val = int(d.get("tortoise_locked_val", 0))
	pass_first_bet_silenced_uid = int(d.get("pass_first_bet_silenced_uid", -1))
	runes_consumed_this_pass = int(d.get("runes_consumed_this_pass", 0))
	othala_applied_this_run = bool(d.get("othala_applied_this_run", false))
	thurisaz_applied_this_run = bool(d.get("thurisaz_applied_this_run", false))

	brass_loss_interest = float(d.get("brass_loss_interest", 0.0))
	amber_frozen_slot = int(d.get("amber_frozen_slot", -1))
	amber_frozen_val = int(d.get("amber_frozen_val", 0))
	chaos_shop_mult = float(d.get("chaos_shop_mult", 1.0))
	dealer_zodiacs = d.get("dealer_zodiacs", []).duplicate()

	_next_uid = maxi(1, int(d.get("next_uid", 1)))
	_rng_dice = RandomNumberGenerator.new()
	_rng_dice.seed = hash("BOXCARS02_DICE::" + run_seed)
	_rng_dice.state = int(d.get("rng_dice_state", _rng_dice.state))
	_rng_shop = RandomNumberGenerator.new()
	_rng_shop.seed = hash("BOXCARS02_SHOP::" + run_seed)
	_rng_shop.state = int(d.get("rng_shop_state", _rng_shop.state))

	tablets = []
	for t in d.get("tablets", []):
		if not GameData.get_tablet(str(t.get("id", ""))).is_empty():
			tablets.append({
				"id": str(t["id"]), "pair": t["pair"].duplicate(), "level": int(t["level"]),
				"edition": str(t.get("edition", "")), "rune": str(t.get("rune", "")),
			})
	global_tablet_levels = d.get("global_tablet_levels", {}).duplicate(true)

	rune_pouch = []
	for r in d.get("rune_pouch", []):
		if not GameData.get_rune(str(r.get("id", ""))).is_empty():
			rune_pouch.append(r.duplicate(true))

	active_dice_runes = []
	for dr in d.get("active_dice_runes", []):
		if not GameData.get_rune(str(dr.get("id", ""))).is_empty():
			active_dice_runes.append(dr.duplicate(true))

	zodiacs = []
	for z in d.get("zodiacs", []):
		if not GameData.get_zodiac(str(z.get("id", ""))).is_empty():
			var zc: Dictionary = z.duplicate(true)
			if not zc.has("rune"): zc["rune"] = ""
			if not zc.has("stored"): zc["stored"] = []
			if not zc.has("consumed_count"): zc["consumed_count"] = 0
			if not zc.has("sell_bonus_pct"): zc["sell_bonus_pct"] = 0.0
			zodiacs.append(zc)

	if typeof(d.get("active_loan")) == TYPE_DICTIONARY and not (d["active_loan"] as Dictionary).is_empty():
		var al: Dictionary = d["active_loan"]
		active_loan = {
			"zodiac_id": str(al["zodiac_id"]),
			"full_price": BigNum.from_dict(al["full_price"]),
			"extend_fee": BigNum.from_dict(al["extend_fee"]),
			"buyout_price": BigNum.from_dict(al["buyout_price"]),
		}
	else:
		active_loan = null

	last_shopkeepers.clear()
	for sk in d.get("last_shopkeepers", []): last_shopkeepers.append(str(sk))
	shop_pending = bool(d.get("shop_pending", false))
	shop_open = false
	pending_roll_active = false
	_clear_active_pack()
	if passe_phase == "STANDARD" and upcoming_boss_id.is_empty():
		upcoming_boss_id = _roll_boss_for_passe(current_passe)
	if next_dealer_roll.size() != 2:
		_preroll_next_dealer()

	state_changed.emit()
	inventory_changed.emit()
	venue_changed.emit(get_current_tier_data(), get_current_venue_data(), true)
	return true


func _autosave_run() -> void:
	if not active_run:
		return
	var loan_dict := {}
	if active_loan != null:
		loan_dict = {
			"zodiac_id": active_loan["zodiac_id"],
			"full_price": (active_loan["full_price"] as BigNum).to_dict(),
			"extend_fee": (active_loan["extend_fee"] as BigNum).to_dict(),
			"buyout_price": (active_loan["buyout_price"] as BigNum).to_dict(),
		}
	SaveManager.save_active_run({
		"active_run": true, "run_seed": run_seed, "craps_id": craps_id, "chaos_mode": chaos_mode,
		"starter_die_id": starter_die_id, "is_seeded_run": is_seeded_run,
		"balance": balance.to_dict(), "pot": pot.to_dict(),
		"last_bet_amount": last_bet_amount.to_dict(), "peak_balance": peak_balance.to_dict(),
		"round_number": round_number, "win_streak": win_streak, "max_win_streak": max_win_streak,
		"consecutive_losses": consecutive_losses, "leo_streak": leo_streak,
		"capricorn_bonus": capricorn_bonus, "ophiuchus_bonus": ophiuchus_bonus,
		"libra_bonus": libra_bonus, "cancer_bonus": cancer_bonus,
		"aquarius_bonus": aquarius_bonus, "gold_compound_bonus": gold_compound_bonus,
		"next_dealer_roll": next_dealer_roll.duplicate(),
		"hands_won": hands_won, "hands_lost": hands_lost, "hands_pushed": hands_pushed,
		"run_sold_any": run_sold_any, "run_rerolled_any": run_rerolled_any,
		"nan_reached_prompted": nan_reached_prompted, "ever_reached_nan": ever_reached_nan,
		"current_passe": current_passe, "passe_phase": "STANDARD" if passe_phase == "SHOP" else passe_phase,
		"endless_mode": endless_mode, "standard_bets_target": standard_bets_target,
		"standard_bets_done": standard_bets_done, "pass_bets_done": pass_bets_done,
		"active_boss_id": active_boss_id, "active_boss_id_2": active_boss_id_2,
		"upcoming_boss_id": upcoming_boss_id, "last_boss_id": last_boss_id,
		"major_quota": major_quota.to_dict(), "major_earned": major_earned.to_dict(),
		"major_bets_done": major_bets_done, "faith_unlocked": faith_unlocked,
		"hope_disabled_idx": hope_disabled_idx, "hope_disabled_tablet_id": hope_disabled_tablet_id,
		"envy_copied_zodiac_id": envy_copied_zodiac_id, "gluttony_disabled_uids": gluttony_disabled_uids.duplicate(),
		"chastity_pair": chastity_pair.duplicate(), "chastity_streak": chastity_streak,
		"fortitude_streak": fortitude_streak, "lucre_chain_level": lucre_chain_level,
		"lucre_required_wager": lucre_required_wager.to_dict(), "prudence_next_dealer": prudence_next_dealer.duplicate(),
		"aries_used_this_pass": aries_used_this_pass,
		"birch_used_this_pass": birch_used_this_pass, "birch_uses_this_pass": birch_uses_this_pass,
		"snake_used_this_pass": snake_used_this_pass, "snake_uses_this_pass": snake_uses_this_pass,
		"isis_used_this_pass": isis_used_this_pass, "isis_uses_this_pass": isis_uses_this_pass,
		"mut_used_this_pass": mut_used_this_pass, "mut_uses_this_pass": mut_uses_this_pass,
		"thoth_uses_this_pass": thoth_uses_this_pass, "grahan_free_rerolls_used": grahan_free_rerolls_used,
		"ox_min_p1": ox_min_p1, "horse_pass_bets": horse_pass_bets, "set_low_rolls_left": set_low_rolls_left,
		"last_played_pair": last_played_pair.duplicate(), "last_sold_zodiacs": last_sold_zodiacs.duplicate(),
		"free_zodiacs_next_shop": free_zodiacs_next_shop, "free_rerolls_next_shop": free_rerolls_next_shop,
		"tortoise_cur_pass_peak": tortoise_cur_pass_peak, "tortoise_locked_val": tortoise_locked_val,
		"pass_first_bet_silenced_uid": pass_first_bet_silenced_uid,
		"runes_consumed_this_pass": runes_consumed_this_pass,
		"othala_applied_this_run": othala_applied_this_run, "thurisaz_applied_this_run": thurisaz_applied_this_run,
		"brass_loss_interest": brass_loss_interest, "amber_frozen_slot": amber_frozen_slot,
		"amber_frozen_val": amber_frozen_val, "chaos_shop_mult": chaos_shop_mult,
		"dealer_zodiacs": dealer_zodiacs.duplicate(), "next_uid": _next_uid,
		"rng_dice_state": _rng_dice.state, "rng_shop_state": _rng_shop.state,
		"tablets": tablets.duplicate(true), "global_tablet_levels": global_tablet_levels.duplicate(true),
		"rune_pouch": rune_pouch.duplicate(true), "active_dice_runes": active_dice_runes.duplicate(true),
		"zodiacs": zodiacs.duplicate(true),
		"active_loan": loan_dict, "last_shopkeepers": last_shopkeepers.duplicate(),
		"shop_pending": shop_pending or shop_open,
		"summary_label": "PASS %d • %s • %s" % [current_passe, str(GameData.get_starter_die(starter_die_id)["name"]), balance.format_money()],
	})


func enter_endless_mode() -> void:
	active_run = true
	endless_mode = true
	current_passe = GameData.TOTAL_PASSES + 1
	_advance_pass_effects()
	_begin_standard_passe()
	_autosave_run()
	state_changed.emit()
	venue_changed.emit(get_current_tier_data(), get_current_venue_data(), true)


# ==============================================================================
# PASSES & BOSSES
# ==============================================================================

func _reset_boss_trackers() -> void:
	faith_unlocked = false
	hope_disabled_idx = -1
	hope_disabled_tablet_id = ""
	envy_copied_zodiac_id = ""
	gluttony_disabled_uids.clear()
	chastity_pair = []
	chastity_streak = 0
	fortitude_streak = 0
	lucre_chain_level = 0
	lucre_required_wager = BigNum.zero()
	prudence_next_dealer = []


func _reset_pass_trackers() -> void:
	pass_bets_done = 0
	aries_used_this_pass = false
	birch_used_this_pass = false
	birch_uses_this_pass = 0
	snake_used_this_pass = false
	snake_uses_this_pass = 0
	isis_used_this_pass = false
	isis_uses_this_pass = 0
	mut_used_this_pass = false
	mut_uses_this_pass = 0
	thoth_uses_this_pass = 0
	thoth_revealed_this_turn = false
	ox_min_p1 = 1
	horse_pass_bets = 0
	free_zodiacs_next_shop = 0
	free_rerolls_next_shop = 0
	runes_consumed_this_pass = 0
	pass_first_bet_silenced_uid = -1


func _advance_pass_effects() -> void:
	# Vine (+10% sell value to each Zodiac per Pass; stacks with copies & Ivy 3x earner!)
	var vine_mult := 0.10 * get_zodiac_earner_weight("vine")
	if vine_mult > 0.0:
		for z in zodiacs:
			z["sell_bonus_pct"] = float(z.get("sell_bonus_pct", 0.0)) + vine_mult

	# Eb (Every Pass, random +1 tableted pair; copies roll again & Ivy triples levels!)
	var eb_insts := _get_active_zodiac_instances("eb")
	if not eb_insts.is_empty():
		var pair_ids: Array = []
		for t in GameData.TABLETS:
			if not t.get("is_upgrade_all", false):
				pair_ids.append(str(t["id"]))
		if not pair_ids.is_empty():
			for eb_i in eb_insts:
				var pid: String = pair_ids[_rng_shop.randi_range(0, pair_ids.size() - 1)]
				_level_up_tablet_global(pid, maxi(1, int(round(float(eb_i["ivy_mult"])))))

	# Black Tortoise: lock 1 die to previous Pass peak for this Pass (then reset on following Pass!)
	if has_active_zodiac("black_tortoise"):
		if tortoise_locked_val > 0:
			tortoise_locked_val = 0
		else:
			tortoise_locked_val = clampi(tortoise_cur_pass_peak, 1, 6)
	else:
		tortoise_locked_val = 0
	tortoise_cur_pass_peak = 1

	# Tick down active 3rd Aett Dice Runes (passes_left)
	for i in range(active_dice_runes.size() - 1, -1, -1):
		var dr: Dictionary = active_dice_runes[i]
		dr["passes_left"] = int(dr.get("passes_left", 1)) - 1
		if int(dr["passes_left"]) <= 0:
			active_dice_runes.remove_at(i)


func _begin_standard_passe() -> void:
	passe_phase = "STANDARD"
	active_boss_id = ""
	active_boss_id_2 = ""
	_reset_boss_trackers()
	_reset_pass_trackers()
	SaveManager.update_highest_passe(current_passe)
	upcoming_boss_id = _roll_boss_for_passe(current_passe)
	standard_bets_target = 1 if is_ritual_seed() else 4
	standard_bets_done = 0

	# Onyx Craps (idx >= 8): silence 1 random equipped Zodiac on first bet of each Pass!
	if craps_idx >= 8 and not zodiacs.is_empty():
		var pick_z: Dictionary = zodiacs[_rng_dice.randi_range(0, zodiacs.size() - 1)]
		pass_first_bet_silenced_uid = int(pick_z["uid"])

	major_quota = _compute_boss_quota()
	major_earned = BigNum.zero()
	major_bets_done = 0
	var min_s := GameData.get_passe_min_stake_bn(current_passe, craps_idx)
	if not peak_balance.is_nan_flag:
		min_s = BigNum.max_bn(min_s, peak_balance.mul_float(0.03).round_to_10())
	if balance.lt(min_s):
		balance = min_s.clone()


func _compute_boss_quota() -> BigNum:
	var q := GameData.get_passe_quota_bn(current_passe, craps_idx, balance)
	# Bastet (Egyptian, Rare): Boss only requires 25% of its quota!
	if has_active_zodiac("bastet"):
		q = BigNum.max_bn(BigNum.from_int(500), q.mul_float(0.25).round_to_10())
	return q


func _begin_major_passe() -> void:
	passe_phase = "MAJOR"
	_reset_boss_trackers()
	major_quota = _compute_boss_quota()
	major_earned = BigNum.zero()
	major_bets_done = 0
	if not upcoming_boss_id.is_empty() and not GameData.get_boss(upcoming_boss_id).is_empty():
		active_boss_id = upcoming_boss_id
	else:
		active_boss_id = _roll_boss_for_passe(current_passe)
	upcoming_boss_id = ""
	last_boss_id = active_boss_id

	# Obsidian Craps (idx >= 9) Pass 10: triggers 2 Boss blind effects simultaneously!
	active_boss_id_2 = ""
	if craps_idx >= 9 and current_passe == GameData.TOTAL_PASSES:
		var second_id := _roll_boss_for_passe(current_passe, active_boss_id)
		if second_id != active_boss_id:
			active_boss_id_2 = second_id

	if has_active_boss("prudence"):
		_preroll_prudence_dealer()
	if has_active_boss("hope"):
		_roll_hope_disables()
	if has_active_boss("envy") and not zodiacs.is_empty():
		envy_copied_zodiac_id = str(zodiacs[0]["id"])

	_autosave_run()
	venue_changed.emit(get_current_tier_data(), get_current_venue_data(), true)
	state_changed.emit()


func _roll_hope_disables() -> void:
	hope_disabled_idx = _rng_dice.randi_range(0, zodiacs.size() - 1) if not zodiacs.is_empty() else -1
	hope_disabled_tablet_id = str(tablets[_rng_dice.randi_range(0, tablets.size() - 1)]["id"]) if not tablets.is_empty() else ""


func _roll_boss_for_passe(passe_num: int, exclude_id: String = "") -> String:
	var groups: Array = []
	if chaos_mode:
		groups = ["HEAVENLY", "SIN", "CARDINAL", "THEOLOGICAL"]
	elif passe_num <= 3:
		groups = ["HEAVENLY"]
	elif passe_num <= 7:
		groups = ["HEAVENLY", "SIN"]
	elif passe_num <= 10:
		groups = ["CARDINAL", "THEOLOGICAL"]
	else:
		groups = ["THEOLOGICAL"] if (passe_num % 5 == 0) else ["HEAVENLY", "SIN", "CARDINAL"]
	var pool := GameData.get_bosses_by_groups(groups)
	var filtered: Array = []
	for b in pool:
		var bid := str(b["id"])
		if (bid != last_boss_id and bid != exclude_id) or pool.size() == 1:
			filtered.append(b)
	if filtered.is_empty():
		filtered = pool
	var chosen: Dictionary = filtered[_rng_shop.randi_range(0, filtered.size() - 1)]
	return str(chosen["id"])


func is_boss_blind_disabled() -> bool:
	for z in zodiacs:
		if pass_bets_done == 0 and int(z["uid"]) == pass_first_bet_silenced_uid:
			continue
		var zid := str(z["id"])
		if zid == "ra" or zid == "amun_ra":
			return true
	return false


func has_active_boss(boss_id: String) -> bool:
	if not is_major_passe() or is_boss_blind_disabled():
		return false
	return active_boss_id == boss_id or active_boss_id_2 == boss_id


func _preroll_next_dealer() -> void:
	var d1 := _roll_dealer_die()
	var d2 := _roll_dealer_die()
	next_dealer_roll = [mini(d1, d2), maxi(d1, d2)]
	thoth_revealed_this_turn = false
	if has_active_boss("prudence"):
		prudence_next_dealer = next_dealer_roll.duplicate()


func _preroll_prudence_dealer() -> void:
	_preroll_next_dealer()
	prudence_next_dealer = next_dealer_roll.duplicate()


func is_justice_veiled() -> bool:
	return has_active_boss("justice")


func get_horus_forecast() -> Dictionary:
	if is_justice_veiled():
		return {"code": "VEILED", "label": "VEILED (JUSTICE)", "color": Color("#F5B841")}
	if next_dealer_roll.size() != 2:
		_preroll_next_dealer()
	var d1 := int(next_dealer_roll[0])
	var d2 := int(next_dealer_roll[1])
	var s := d1 + d2
	if d1 == d2 or s == 7:
		return {"code": "LUCKY", "label": "LUCKY (7 or Doubles)", "color": Color("#FDE047")}
	if s <= 6:
		return {"code": "LOW", "label": "LOW (2-6)", "color": Color("#6CE6AC")}
	return {"code": "HIGH", "label": "HIGH (8-12)", "color": Color("#FF8A85")}


# Legacy alias kept cleanly so older UI/tests never break
func get_virgo_forecast() -> Dictionary:
	return get_horus_forecast()


func get_thoth_max_uses() -> int:
	return 2 * count_active_zodiac("thoth")


func can_use_thoth_peek() -> bool:
	var max_u := get_thoth_max_uses()
	return active_run and not shop_open and max_u > 0 and thoth_uses_this_pass < max_u and not thoth_revealed_this_turn and not is_justice_veiled()


func use_thoth_peek() -> Array:
	if not can_use_thoth_peek():
		return []
	if next_dealer_roll.size() != 2:
		_preroll_next_dealer()
	thoth_uses_this_pass += 1
	thoth_revealed_this_turn = true
	_autosave_run()
	state_changed.emit()
	return next_dealer_roll.duplicate()


func get_exact_dealer_preview() -> Array:
	if is_justice_veiled():
		return []
	if has_active_zodiac("amun_ra") or thoth_revealed_this_turn:
		if next_dealer_roll.size() != 2:
			_preroll_next_dealer()
		return next_dealer_roll.duplicate()
	if has_active_boss("prudence") and prudence_next_dealer.size() == 2:
		return prudence_next_dealer.duplicate()
	return []


# ==============================================================================
# CRAPS ESCALATOR HELPERS, SLOT CAPS & SYSTEM HELPERS
# ==============================================================================

func get_craps_data() -> Dictionary:
	return GameData.get_craps(craps_id)


func get_dealer_bias_chance() -> float:
	# Redesigned Craps: Jade (idx>=4) 15%, Obsidian (idx>=9) 25%; Kindness Boss 25%!
	var b := 0.0
	if craps_idx >= 9: b = 0.25
	elif craps_idx >= 4: b = 0.15
	if has_active_boss("kindness"):
		b = maxf(b, 0.25)
	if endless_mode:
		b = minf(0.80, b + 0.06 * float(current_passe - GameData.TOTAL_PASSES))
	return b


func get_base_interest_rate() -> float:
	# Brass Craps (idx>=3): 5% start
	return 0.05 if craps_idx >= 3 else GameData.BASE_INTEREST_RATE


func get_max_interest_rate() -> float:
	var cap := 0.25 if craps_idx >= 3 else GameData.MAX_INTEREST_RATE
	if starter_die_id == "pyrite":
		cap += 0.25
	return cap


func is_jokers_uncapped() -> bool:
	return endless_mode or current_passe > GameData.TOTAL_PASSES


func get_money_output_mult() -> float:
	var ash_c := count_active_zodiac("ash")
	return pow(2.0, float(mini(ash_c, 6))) if ash_c > 0 else 1.0


func get_prob_boost(base_prob: float) -> float:
	var ch_c := count_active_zodiac("chuen")
	var mult := pow(2.0, float(mini(ch_c, 4))) if ch_c > 0 else 1.0
	return clampf(base_prob * mult, 0.0, 1.0)


func get_rune_power_mult() -> int:
	var men_c := count_active_zodiac("men")
	return int(pow(2.0, float(mini(men_c, 4)))) if men_c > 0 else 1


func _tablet_upgrade_step(base_amt: int = 1) -> int:
	var kan_c := count_active_zodiac("kan")
	return base_amt * (int(pow(2.0, float(mini(kan_c, 4)))) if kan_c > 0 else 1)


func has_huanglong_exodia() -> bool:
	for zid in GameData.CHINESE_FOUR_SYMBOLS:
		if not has_zodiac(zid):
			return false
	return true


func has_extra_die_p3() -> bool:
	if has_active_zodiac("azure_dragon"):
		return true
	for dr in active_dice_runes:
		if str(dr.get("edition", "")) == "shadow":
			return true
	return false


func get_max_tablet_slots() -> int:
	var slots := GameData.BASE_TABLET_SLOTS
	if craps_idx >= 1: slots -= 1 # Terracotta Craps: -1 Tablet slot (3 base max)
	if starter_die_id == "lead": slots += 1
	slots += count_active_zodiac("manik")
	for t in tablets:
		if str(t.get("edition", "")) == "shadow" or str(t.get("rune", "")) == "thurisaz":
			slots += 1
	return maxi(1, slots)


func get_max_rune_slots() -> int:
	var slots := GameData.BASE_RUNE_SLOTS
	if craps_idx >= 5: slots -= 1 # Quartz Craps: -1 Rune Pouch slot (2 base max)
	if starter_die_id == "chrono": slots -= 1
	elif starter_die_id == "lead": slots += 1
	slots += count_active_zodiac("akbal")
	for r in rune_pouch:
		if bool(r.get("shadow", false)):
			slots += 1
	return maxi(1, slots)


func get_max_zodiac_slots() -> int:
	var slots := GameData.BASE_ZODIAC_SLOTS
	if craps_idx >= 8: slots -= 1 # Onyx Craps: -1 Zodiac slot (4 base max)
	if starter_die_id == "terracotta" or starter_die_id == "brass": slots -= 1
	elif starter_die_id == "onyx": slots -= 2
	elif starter_die_id == "lead": slots += 1
	for z in zodiacs:
		if str(z.get("edition", "")) == "shadow" or str(z.get("rune", "")) == "othala":
			slots += 1
	return maxi(1, slots)


func can_equip_exotic(zodiac_id: String) -> bool:
	if not GameData.is_exotic_zodiac(zodiac_id):
		return true
	var is_four := (zodiac_id in GameData.CHINESE_FOUR_SYMBOLS)
	for z in zodiacs:
		var ez := str(z["id"])
		if GameData.is_exotic_zodiac(ez):
			if not (is_four and (ez in GameData.CHINESE_FOUR_SYMBOLS)):
				return false
	return true


func count_shadow_items() -> int:
	var cnt := 0
	for z in zodiacs:
		if str(z.get("edition", "")) == "shadow" or str(z.get("rune", "")) == "othala":
			cnt += 1
	for t in tablets:
		if str(t.get("edition", "")) == "shadow" or str(t.get("rune", "")) == "thurisaz":
			cnt += 1
	for r in rune_pouch:
		if bool(r.get("shadow", false)) or str(r.get("edition", "")) == "shadow":
			cnt += 1
	return cnt


func get_active_boss() -> Dictionary:
	if passe_phase != "MAJOR" or active_boss_id.is_empty():
		return {}
	var b := GameData.get_boss(active_boss_id).duplicate()
	if not active_boss_id_2.is_empty():
		var b2 := GameData.get_boss(active_boss_id_2)
		if not b2.is_empty():
			b["name"] = "%s + %s" % [str(b["name"]), str(b2["name"])]
			b["rule"] = "%s | %s" % [str(b["rule"]), str(b2["rule"])]
	if is_boss_blind_disabled():
		b["rule"] = "[SILENCED BY %s] %s" % ["AMUN-RA" if has_active_zodiac("amun_ra") else "RA", str(b["rule"])]
	return b


func get_upcoming_boss() -> Dictionary:
	if upcoming_boss_id.is_empty():
		return {}
	return GameData.get_boss(upcoming_boss_id)


func is_major_passe() -> bool: return passe_phase == "MAJOR"
func is_boss_tier() -> bool: return is_major_passe()


func get_current_tier_data() -> Dictionary:
	var phase_tag := "MAJOR BOSS" if is_major_passe() else ("SHOP CYCLE" if shop_open else "STANDARD PASS")
	return {
		"tier": current_passe,
		"name": "%s • %s" % [GameData.get_passe_tier_name(current_passe), phase_tag],
		"craps_name": str(get_craps_data()["short"]) + (" CHAOS" if chaos_mode else ""),
	}


func get_current_venue_data() -> Dictionary:
	if is_major_passe():
		var b := get_active_boss()
		if not b.is_empty():
			return {
				"id": active_boss_id,
				"city": "%s BOSS" % str(b["group"]),
				"dealer": str(b["name"]),
				"quote": str(b["rule"]),
				"shader": int(b["shader"]),
				"base": b["base"],
				"accent": b["accent"],
				"neon": b["neon"],
				"emblem": active_boss_id,
				"is_boss": true,
			}
	var v := GameData.get_standard_venue(current_passe).duplicate()
	v["is_boss"] = false
	return v


func get_dynamic_chips() -> Array:
	var total := balance.add(pot)
	if total.is_true_infinity():
		return [BigNum.from_int(-1)]
	var ref := BigNum.max_bn(BigNum.from_int(500), total)
	var raw := ref.mul_float(0.04)
	var step := _nice_round_bn(raw)
	return [step, step.mul_float(2.0), step.mul_float(5.0), step.mul_float(10.0), BigNum.from_int(-1)]


func _nice_round_bn(raw: BigNum) -> BigNum:
	if raw.is_true_infinity():
		return BigNum.make_nan()
	if raw.lt(BigNum.from_int(50)):
		return BigNum.from_int(50)
	var lead := 1.0
	if raw.m >= 5.0: lead = 5.0
	elif raw.m >= 2.0: lead = 2.0
	return BigNum.from_sci(lead, raw.e)


func get_price_multiplier_float() -> float:
	if has_active_zodiac("banshee"):
		return 0.0
	var mult := 1.0
	# Amber Craps (idx>=6): +25% prices!
	if craps_idx >= 6: mult *= 1.25
	if starter_die_id == "obsidian": mult *= 1.20
	elif starter_die_id == "eclipse": mult *= 2.00
	if starter_die_id == "chaos" or chaos_mode: mult *= chaos_shop_mult
	return mult


func _get_economy_bankroll_ref() -> BigNum:
	if shop_open:
		return shop_bankroll_ref
	if balance.is_true_infinity():
		return BigNum.from_sci(1.0, 998)
	return BigNum.max_bn(BigNum.from_int(5000), balance.clone())


func get_item_scaled_price_bn(base_price: int, item_category: String = "", is_tablet_item: bool = false) -> BigNum:
	if has_active_zodiac("banshee"):
		return BigNum.zero()
	var mult := get_price_multiplier_float()
	if starter_die_id == "jade":
		if item_category == "CHINESE" or item_category == "MAYAN": mult *= 0.50
		elif item_category == "WESTERN" or item_category == "CELTIC": mult *= 1.50
	if is_tablet_item:
		var hz_c := count_active_zodiac("hazel")
		if hz_c > 0:
			mult *= pow(0.50, float(mini(hz_c, 4)))
	var pct := float(base_price) / 10000.0
	var ref_bn := _get_economy_bankroll_ref()
	var dyn_p := ref_bn.mul_float(pct * mult).round_to_10()
	var floor_p := BigNum.from_int(maxi(50, int(floor(float(base_price) * 0.50 * mult / 10.0 + 0.5)) * 10))
	return BigNum.max_bn(floor_p, dyn_p)


func get_scaled_price_bn(base_price: int) -> BigNum:
	return get_item_scaled_price_bn(base_price, "", false)


func get_zodiac_sell_value_bn(zodiac_id: String, z_entry: Dictionary = {}) -> BigNum:
	var zdef := GameData.get_zodiac(zodiac_id)
	if zdef.is_empty(): return BigNum.zero()
	var base_val: BigNum
	if not z_entry.is_empty() and typeof(z_entry.get("bought_price")) == TYPE_DICTIONARY and not (z_entry["bought_price"] as Dictionary).is_empty():
		base_val = BigNum.from_dict(z_entry["bought_price"])
	else:
		base_val = get_scaled_price_bn(int(zdef["base_price"]))
	var rate := 1.0 if has_active_zodiac("elder") else 0.65
	if zodiac_id == "shunya":
		rate = 2.0 # Shunya sells for 2x bought price!
	var vine_b := float(z_entry.get("sell_bonus_pct", 0.0))
	var val := BigNum.max_bn(BigNum.from_int(30), base_val.mul_float(rate + vine_b).round_to_10())
	return val


func get_tablet_sell_value_bn(tablet_id: String, level: int) -> BigNum:
	var tdef := GameData.get_tablet(tablet_id)
	if tdef.is_empty(): return BigNum.zero()
	var sc := 0.50 * (1.0 + float(level - 1) * 0.25)
	return BigNum.max_bn(BigNum.from_int(30), get_scaled_price_bn(int(tdef["base_price"])).mul_float(sc).round_to_10())


func get_rune_sell_value_bn(rune_id: String) -> BigNum:
	var rdef := GameData.get_rune(rune_id)
	if rdef.is_empty(): return BigNum.zero()
	return BigNum.max_bn(BigNum.from_int(30), get_scaled_price_bn(int(rdef["base_price"])).mul_float(0.50).round_to_10())


func get_mirror_target_name(idx: int) -> String:
	if idx < 0 or idx >= zodiacs.size(): return ""
	var z: Dictionary = zodiacs[idx]
	var zid: String = str(z["id"])
	match zid:
		"surya":
			return "NONE" if idx == 0 else str(GameData.get_zodiac(str(zodiacs[0]["id"])).get("name", "?"))
		"chandra":
			var last := zodiacs.size() - 1
			return "NONE" if idx == last else str(GameData.get_zodiac(str(zodiacs[last]["id"])).get("name", "?"))
		"mangala":
			var mi := _find_mangala_target(idx)
			return "NONE" if mi < 0 else str(GameData.get_zodiac(str(zodiacs[mi]["id"])).get("name", "?"))
		"budha":
			if zodiacs.size() < 2: return "DBL: NONE"
			return "DBL: %s+%s" % [str(GameData.get_zodiac(str(zodiacs[0]["id"])).get("name", "?")), str(GameData.get_zodiac(str(zodiacs[-1]["id"])).get("name", "?"))]
		"guru":
			return "NONE" if idx + 1 >= zodiacs.size() else ("DBL 2x: %s" % str(GameData.get_zodiac(str(zodiacs[idx + 1]["id"])).get("name", "?")))
		"rahu":
			var st: Array = z.get("stored", [])
			return "SWALLOWED %d/3" % st.size()
		"ketu":
			return "SOLD %d/3" % last_sold_zodiacs.size()
		"taurus":
			var cc := int(z.get("consumed_count", 0))
			var xm := 1.0 + 0.5 * float(cc)
			if not is_jokers_uncapped(): xm = minf(5.0, xm)
			return "FED %d (x%.1f)" % [cc, xm]
		"chicchan":
			var st: Array = z.get("stored", [])
			return "RUNES %d" % st.size()
		"bhraman":
			return "ALL SLOTS"
		_:
			return ""


func get_rune_apply_chance(rarity: String) -> float:
	var base := 1.0
	match rarity:
		"COMMON": base = 0.25 # 1 in 4
		"RARE":   base = 0.50 # 1 in 2
		"MYTHIC": base = 1.00 # 1 in 1
		"EXOTIC": base = 1.00 # 1 in 1
	return get_prob_boost(base)


func get_rune_odds_label(rarity: String) -> String:
	var ch_c := count_active_zodiac("chuen")
	var num := int(pow(2.0, float(mini(ch_c, 4)))) if ch_c > 0 else 1
	var den := 1
	match rarity:
		"COMMON": den = 4
		"RARE":   den = 2
		_:        den = 1
	var eff_num := mini(num, den)
	var pct := int(round(get_rune_apply_chance(rarity) * 100.0))
	return "%d in %d (%d%%)" % [eff_num, den, pct]


func get_live_status_hint(item_type: String, item_id: String, uid: int = -1) -> String:
	if item_type == "RUNE":
		var rdef := GameData.get_rune(item_id)
		var aett := str(rdef.get("aett", "ZODIAC"))
		var rar := str(rdef.get("rarity", "COMMON"))
		var ed_id := str(rdef.get("edition", ""))
		var ed_def := GameData.get_edition(ed_id)
		var target_s := "Random Zodiac" if aett == "ZODIAC" else ("Random Tablet" if aett == "TABLET" else "Dice Pool (3 rolls / 1 Pass)")
		var eff_s := str(ed_def.get("dice_desc" if aett == "DICE" else "desc", rdef.get("desc", "")))
		return "Odds: %s • %s -> %s (%s)" % [get_rune_odds_label(rar), target_s, str(ed_def.get("name", ed_id.to_upper())), eff_s]
	if item_type == "TABLET":
		var entry := get_tablet_entry(item_id)
		var lvl := int(entry.get("level", global_tablet_levels.get(item_id, 0)))
		var ed_s := ""
		if not entry.is_empty():
			if str(entry.get("edition", "")) != "": ed_s += " [%s]" % str(entry["edition"]).to_upper()
			if str(entry.get("rune", "")) != "": ed_s += " [RUNE: %s]" % str(entry["rune"]).to_upper()
		if lvl <= 0: return "+0.5x payout/Lv & +4%% pair roll weight/Lv." + ed_s
		var wt := mini(100, lvl * 4)
		var nxt := "MAX PRISMATIC!" if lvl >= 20 else ("L20 Prismatic" if lvl >= 10 else "L10 Gold/Cyan")
		return "+%.1fx pair win • +%d%% roll weight • %s%s" % [GameData.TABLET_MULT_PER_LEVEL * float(lvl), wt, nxt, ed_s]

	var z_entry := get_zodiac_by_uid(uid) if uid >= 0 else get_zodiac_entry(item_id)
	var ed_note := ""
	if not z_entry.is_empty():
		if str(z_entry.get("edition", "")) != "":
			var ed := GameData.get_edition(str(z_entry["edition"]))
			ed_note += " [%s: %s]" % [str(ed.get("name", "")), str(ed.get("desc", ""))]
		if str(z_entry.get("rune", "")) != "":
			var rd := GameData.get_rune(str(z_entry["rune"]))
			ed_note += " [RUNE %s]" % str(rd.get("name", ""))
	match item_id:
		"horus":
			return "Next Dealer Roll: %s%s" % [str(get_horus_forecast()["label"]), ed_note]
		"thoth":
			return "Exact Roll Peeks: %d/%d used this Pass%s" % [thoth_uses_this_pass, maxi(2, get_thoth_max_uses()), ed_note]
		"capricorn":
			var cap_s := "UNCAPPED" if is_jokers_uncapped() else "cap 15.0x"
			return "Compounding Streak (%s): +%s%s" % [cap_s, BigNum.format_mult(capricorn_bonus), ed_note]
		"ophiuchus":
			return "Uncapped Streak: +%s%s" % [BigNum.format_mult(ophiuchus_bonus), ed_note]
		"taurus":
			var cc := int(z_entry.get("consumed_count", 0))
			return "Consumed %d Zodiacs (x%.1f)%s" % [cc, minf(5.0, 1.0 + 0.5 * float(cc)) if not is_jokers_uncapped() else (1.0 + 0.5 * float(cc)), ed_note]
		"libra":
			return "Doubles Bonus: +%.2fx%s" % [libra_bonus, ed_note]
		"cancer":
			return "Reroll Bonus: +%.2fx%s" % [cancer_bonus, ed_note]
		"aquarius":
			return "Tablet Lv Bonus: +%.2fx%s" % [aquarius_bonus, ed_note]
		"leo":
			return "10-12 Win Streak: %d (+%.1fx next)%s" % [leo_streak, 0.5 * float(leo_streak + 1), ed_note]
		"ox":
			return "Pass Die 1 Floor: >= %d%s" % [ox_min_p1, ed_note]
		"horse":
			return "Next p2 shift: +%d (wrap 1-6)%s" % [horse_pass_bets + 1, ed_note]
		"shani":
			var seen := int(z_entry.get("bets_seen", 0))
			return ("READY! Sell Shani to clone a random other Zodiac!" if seen >= 3 else "Charging: %d/3 bets" % seen) + ed_note
		"rahu":
			var st: Array = z_entry.get("stored", [])
			var names: Array[String] = []
			for sid in st: names.append(str(GameData.get_zodiac(str(sid)).get("name", sid)))
			return ("Swallowed (%d/3): %s" % [st.size(), ", ".join(names) if not names.is_empty() else "Empty — click FEED"]) + ed_note
		"ketu":
			var names: Array[String] = []
			for sid in last_sold_zodiacs: names.append(str(GameData.get_zodiac(str(sid)).get("name", sid)))
			return ("Last Sold (%d/3): %s" % [last_sold_zodiacs.size(), ", ".join(names) if not names.is_empty() else "None yet"]) + ed_note
		_:
			return ed_note.strip_edges()


# ==============================================================================
# BETTING (BigNum up to e32767!)
# ==============================================================================

func get_min_wager_bn() -> BigNum:
	var total := balance.add(pot)
	if total.is_true_infinity(): return BigNum.from_int(10)
	if not total.is_positive(): return BigNum.zero()
	var min_w := BigNum.from_int(10)
	if has_active_boss("greed"):
		min_w = BigNum.max_bn(min_w, total.mul_float(0.50).ceil_to_10())
	if lucre_required_wager.is_positive():
		min_w = BigNum.max_bn(min_w, BigNum.min_bn(total, lucre_required_wager.round_to_10()))
	return BigNum.min_bn(total, min_w)


func get_max_wager_bn() -> BigNum:
	return balance.add(pot)


func can_bet(chip_amount: Variant = 10) -> bool:
	if not active_run or shop_open or pending_roll_active:
		return false
	if balance.is_true_infinity():
		return not pot.is_true_infinity()
	if not balance.is_positive():
		return false
	return pot.lt(get_max_wager_bn())


func add_bet(chip_amount: Variant) -> BigNum:
	if not can_bet(chip_amount):
		return BigNum.zero()
	var amt_bn: BigNum = chip_amount if (chip_amount is BigNum) else BigNum.from_float(float(chip_amount))
	if balance.is_true_infinity():
		pot = BigNum.make_nan()
		state_changed.emit()
		return pot.clone()
	var max_add := BigNum.min_bn(balance, get_max_wager_bn().sub(pot))
	if not max_add.is_positive():
		return BigNum.zero()
	var added: BigNum
	if amt_bn.is_negative():
		added = max_add.clone()
	else:
		var rounded_amt := BigNum.max_bn(BigNum.from_int(10), amt_bn.round_to_10())
		added = BigNum.min_bn(rounded_amt, max_add)
	if not added.is_positive():
		return BigNum.zero()
	balance = BigNum.max_bn(BigNum.zero(), balance.sub(added).round_to_10())
	pot = pot.add(added).round_to_10()
	state_changed.emit()
	return added


func bet_half() -> BigNum:
	if not active_run or shop_open or pending_roll_active:
		return BigNum.zero()
	if balance.is_true_infinity():
		return add_bet(BigNum.from_int(-1))
	var total := balance.add(pot)
	var target := BigNum.min_bn(total, BigNum.max_bn(BigNum.from_int(10), total.mul_float(0.50).round_to_10()))
	var need := target.sub(pot)
	return add_bet(need) if need.is_positive() else BigNum.zero()


func clear_bet() -> void:
	if (not pot.is_positive() and not pot.is_true_infinity()) or shop_open or pending_roll_active:
		return
	if not balance.is_true_infinity():
		balance = balance.add(pot).round_to_10()
	pot = BigNum.zero()
	state_changed.emit()


func repeat_last_bet() -> BigNum:
	if not last_bet_amount.is_positive() or shop_open or pending_roll_active:
		return BigNum.zero()
	clear_bet()
	return add_bet(BigNum.min_bn(last_bet_amount, get_max_wager_bn()))


func get_roll_block_reason() -> String:
	if not active_run or shop_open or pending_roll_active: return "UNAVAILABLE"
	if not pot.is_positive() and not pot.is_true_infinity(): return "PLACE BET"
	if pot.is_true_infinity(): return ""
	var min_w := get_min_wager_bn()
	if pot.lt(min_w):
		if lucre_required_wager.is_positive():
			return "DOUBLE OR NOTHING: MIN %s" % min_w.format_money()
		return "GREED BOSS: MIN 50%% (%s)" % min_w.format_money()
	return ""


func can_roll() -> bool:
	return get_roll_block_reason().is_empty()


# ==============================================================================
# INVENTORY: ZODIACS, TABLETS, NORDIC RUNE POUCH, SWALLOW/CONSUME & RITUALS
# ==============================================================================

func has_zodiac(zodiac_id: String) -> bool:
	for z in zodiacs:
		if str(z["id"]) == zodiac_id: return true
	return false

func get_zodiac_entry(zodiac_id: String) -> Dictionary:
	for z in zodiacs:
		if str(z["id"]) == zodiac_id: return z
	return {}

func get_zodiac_by_uid(uid: int) -> Dictionary:
	for z in zodiacs:
		if int(z.get("uid", -1)) == uid: return z
	return {}

func get_zodiac_index_by_uid(uid: int) -> int:
	for i in range(zodiacs.size()):
		if int(zodiacs[i].get("uid", -1)) == uid: return i
	return -1

func get_tablet_entry(tablet_id: String) -> Dictionary:
	for t in tablets:
		if str(t["id"]) == tablet_id: return t
	return {}

func move_zodiac(from_idx: int, to_idx: int) -> bool:
	if pending_roll_active: return false
	if from_idx < 0 or from_idx >= zodiacs.size() or to_idx < 0 or to_idx >= zodiacs.size() or from_idx == to_idx:
		return false
	var entry: Dictionary = zodiacs.pop_at(from_idx)
	zodiacs.insert(to_idx, entry)
	_autosave_run()
	inventory_changed.emit()
	state_changed.emit()
	return true


func _on_any_tablet_leveled(levels_added: int) -> void:
	# Aquarius (Western, Rare): +0.2x mult per Tablet level up per copy (caps at 5x before Endless)
	var aq_c := count_active_zodiac("aquarius")
	if aq_c > 0 and levels_added > 0:
		var nxt := aquarius_bonus + 0.20 * float(levels_added * aq_c)
		aquarius_bonus = nxt if is_jokers_uncapped() else minf(GameData.RARE_SCALING_CAP, nxt)


func add_or_upgrade_tablet(tablet_id: String, levels: int = 1, edition: String = "", ignore_cap: bool = false, natural_shop: bool = false) -> bool:
	var tdef := GameData.get_tablet(tablet_id)
	if tdef.is_empty(): return false
	var eff_levels := _tablet_upgrade_step(levels)
	if tdef.get("is_upgrade_all", false):
		if tablets.is_empty(): return false
		SaveManager.on_shop_event("taw")
		for t in tablets:
			t["level"] = int(t["level"]) + eff_levels
			global_tablet_levels[t["id"]] = maxi(int(global_tablet_levels.get(t["id"], 0)), int(t["level"]))
			_check_tablet_level_trophies(str(t["id"]), int(t["level"]))
			_on_any_tablet_leveled(eff_levels)
		_autosave_run()
		inventory_changed.emit()
		return true

	var existing := get_tablet_entry(tablet_id)
	if not existing.is_empty():
		existing["level"] = int(existing["level"]) + eff_levels
		if not edition.is_empty() and str(existing.get("edition", "")).is_empty():
			existing["edition"] = edition
		global_tablet_levels[tablet_id] = maxi(int(global_tablet_levels.get(tablet_id, 0)), int(existing["level"]))
		SaveManager.on_item_acquired("TABLET", tablet_id, edition, int(existing["level"]), natural_shop, can_unlock_shadow_rune())
		_on_any_tablet_leveled(eff_levels)
		_autosave_run()
		inventory_changed.emit()
		return true

	var extra_slot := 1 if (edition == "shadow" or ignore_cap) else 0
	if not ignore_cap and tablets.size() >= get_max_tablet_slots() + extra_slot:
		return false
	var start_lvl := maxi(eff_levels, int(global_tablet_levels.get(tablet_id, 0)) + eff_levels)
	global_tablet_levels[tablet_id] = start_lvl
	tablets.append({
		"id": tablet_id, "pair": tdef["pair"].duplicate(), "level": start_lvl,
		"edition": edition, "rune": "",
	})
	SaveManager.on_item_acquired("TABLET", tablet_id, edition, start_lvl, natural_shop, can_unlock_shadow_rune())
	_on_any_tablet_leveled(eff_levels)
	_autosave_run()
	inventory_changed.emit()
	return true


func _check_tablet_level_trophies(tablet_id: String, lvl: int) -> void:
	SaveManager.on_tablet_level_reached(tablet_id, lvl)


func _level_up_tablet_global(tablet_id: String, amount: int = 1) -> void:
	var eff := _tablet_upgrade_step(amount)
	var cur := int(global_tablet_levels.get(tablet_id, 0)) + eff
	global_tablet_levels[tablet_id] = cur
	_check_tablet_level_trophies(tablet_id, cur)
	_on_any_tablet_leveled(eff)
	var existing := get_tablet_entry(tablet_id)
	if not existing.is_empty():
		existing["level"] = cur
		inventory_changed.emit()


func sell_tablet(tablet_id: String) -> BigNum:
	for i in range(tablets.size()):
		if tablets[i]["id"] == tablet_id:
			var val := get_tablet_sell_value_bn(tablet_id, int(tablets[i]["level"]))
			tablets.remove_at(i)
			run_sold_any = true
			balance = balance.add(val).round_to_10()
			SaveManager.on_shop_event("sell")
			# Cimi (Mayan, Common): Selling a Tablet upgrades a random owned Tablet (per copy, 3x levels w/ Ivy)!
			var cimi_insts := _get_active_zodiac_instances("cimi")
			if not cimi_insts.is_empty() and not tablets.is_empty():
				for ci in cimi_insts:
					var rt: Dictionary = tablets[_rng_dice.randi_range(0, tablets.size() - 1)]
					_level_up_tablet_global(str(rt["id"]), maxi(1, int(round(float(ci["ivy_mult"])))))
			_check_wealth_trophies()
			_autosave_run()
			inventory_changed.emit()
			state_changed.emit()
			return val
	return BigNum.zero()


func add_zodiac(zodiac_id: String, leased: bool = false, edition: String = "", allow_duplicate: bool = false, bought_price: BigNum = null, natural_shop: bool = false) -> bool:
	var zdef := GameData.get_zodiac(zodiac_id)
	if zdef.is_empty(): return false
	if not allow_duplicate and has_zodiac(zodiac_id): return false
	if not can_equip_exotic(zodiac_id): return false
	var eff_ed := "shadow" if (has_active_zodiac("hunab_ku") and edition.is_empty()) else edition
	var extra_slot := 1 if eff_ed == "shadow" else 0
	if zodiacs.size() >= get_max_zodiac_slots() + extra_slot: return false
	SaveManager.on_item_acquired("ZODIAC", zodiac_id, eff_ed, 1, natural_shop, can_unlock_exotic(zodiac_id) or can_unlock_shadow_rune())
	var bp := bought_price.clone() if bought_price != null else get_item_scaled_price_bn(int(zdef["base_price"]), str(zdef["category"]))
	var init_consumed := 0
	if starter_die_id == "quartz":
		# Quartz Die: win-streak & scaling Zodiacs start at 50% of max threshold on buy!
		match zodiac_id:
			"capricorn":
				capricorn_bonus = maxf(capricorn_bonus, GameData.CAPRICORN_MAX_BONUS * 0.5)
				win_streak = maxi(win_streak, 3)
			"libra": libra_bonus = maxf(libra_bonus, GameData.RARE_SCALING_CAP * 0.5)
			"cancer": cancer_bonus = maxf(cancer_bonus, GameData.RARE_SCALING_CAP * 0.5)
			"aquarius": aquarius_bonus = maxf(aquarius_bonus, GameData.RARE_SCALING_CAP * 0.5)
			"taurus": init_consumed = 4 # 1 + 4*0.5 = x3.0 (~50% toward x5!)
			"leo": leo_streak = maxi(leo_streak, 3)
	zodiacs.append({
		"uid": _alloc_uid(), "id": zodiac_id, "category": zdef["category"],
		"base_price": int(zdef["base_price"]), "bought_price": bp.to_dict(),
		"leased": leased, "edition": eff_ed, "rune": "",
		"bets_seen": 0, "sell_bonus_pct": 0.0, "stored": [], "consumed_count": init_consumed,
	})
	if zodiac_id == "horus" and next_dealer_roll.size() != 2:
		_preroll_next_dealer()
	if has_zodiac("surya") and has_zodiac("chandra"):
		SaveManager.unlock_trophy("mirror_chain")
	if zodiacs.size() >= get_max_zodiac_slots():
		SaveManager.unlock_trophy("heavy_load")

	# Secret Ritual #2 (Chinese Four Symbols Exotics): Hold Dragon + Tiger + Rooster + Snake!
	if has_zodiac("dragon") and has_zodiac("tiger") and has_zodiac("rooster") and has_zodiac("snake"):
		for fsid in GameData.CHINESE_FOUR_SYMBOLS:
			if can_unlock_exotic(fsid):
				SaveManager.unlock_exotic(fsid, is_ritual_seed())

	# Huanglong Exodia Check!
	if has_huanglong_exodia():
		SaveManager.unlock_trophy("huanglong_exodia")

	_autosave_run()
	inventory_changed.emit()
	state_changed.emit()
	return true


func can_sell_zodiac_entry(z: Dictionary) -> bool:
	if z.is_empty(): return false
	return not bool(z.get("leased", false))


func sell_zodiac_by_uid(uid: int) -> Dictionary:
	for i in range(zodiacs.size()):
		var z: Dictionary = zodiacs[i]
		if int(z.get("uid", -1)) == uid:
			if not can_sell_zodiac_entry(z):
				return {"ok": false, "cash": BigNum.zero(), "cloned": ""}
			var zid: String = str(z["id"])
			var bets_seen: int = int(z.get("bets_seen", 0))
			var stored_before: Array = z.get("stored", []).duplicate()
			var val := get_zodiac_sell_value_bn(zid, z)
			zodiacs.remove_at(i)
			run_sold_any = true
			balance = balance.add(val).round_to_10()
			SaveManager.on_shop_event("sell")
			_check_wealth_trophies()

			# Secret Ritual #3 (Bhraman Exotic): Hold Rahu (with 3 Rare Vedic inside) + Ketu, then sell Rahu!
			if zid == "rahu" and has_zodiac("ketu"):
				var rare_vedic_cnt := 0
				for sid in stored_before:
					var sd := GameData.get_zodiac(str(sid))
					if str(sd.get("category", "")) == "VEDIC" and str(sd.get("rarity", "")) == "RARE":
						rare_vedic_cnt += 1
				if rare_vedic_cnt >= 3:
					# Ketu breaks its Mythic restriction and copies the 3 stored Vedic abilities + awakens Bhraman!
					for sid in stored_before:
						_push_ketu_sold(str(sid))
					if can_unlock_exotic("bhraman"):
						SaveManager.unlock_exotic("bhraman", is_ritual_seed())
			else:
				var sold_def := GameData.get_zodiac(zid)
				if str(sold_def.get("rarity", "")) in ["COMMON", "RARE"]:
					_push_ketu_sold(zid)

			if has_active_boss("faith"):
				faith_unlocked = true

			var cloned_name := ""
			if zid == "shani" and bets_seen >= 3 and not zodiacs.is_empty():
				var src: Dictionary = zodiacs[_rng_dice.randi_range(0, zodiacs.size() - 1)]
				if add_zodiac(str(src["id"]), false, str(src.get("edition", "")), true):
					cloned_name = str(GameData.get_zodiac(str(src["id"])).get("name", ""))
					SaveManager.unlock_trophy("shani_clone")

			_autosave_run()
			inventory_changed.emit()
			state_changed.emit()
			return {"ok": true, "cash": val, "cloned": cloned_name}
	return {"ok": false, "cash": BigNum.zero(), "cloned": ""}


func _push_ketu_sold(zid: String) -> void:
	if zid.is_empty(): return
	last_sold_zodiacs.push_front(zid)
	if last_sold_zodiacs.size() > 3:
		last_sold_zodiacs.resize(3)


# --- Interactive Consume / Swallow Actions (Taurus & Rahu) ---
func taurus_consume_zodiac(taurus_uid: int, victim_uid: int) -> Dictionary:
	if taurus_uid == victim_uid: return {"ok": false, "reason": "SELF"}
	var t_idx := get_zodiac_index_by_uid(taurus_uid)
	var v_idx := get_zodiac_index_by_uid(victim_uid)
	if t_idx < 0 or v_idx < 0: return {"ok": false, "reason": "INVALID"}
	var tz: Dictionary = zodiacs[t_idx]
	var vz: Dictionary = zodiacs[v_idx]
	if str(tz["id"]) != "taurus" or bool(vz.get("leased", false)):
		return {"ok": false, "reason": "CANNOT CONSUME"}

	var vid := str(vz["id"])
	# Secret Ritual #1 (Ophiuchus Exotic): Hold Scorpio + Sagittarius + 15x-scaled Capricorn, destroy Capricorn via Taurus!
	if can_unlock_exotic("ophiuchus") and vid == "capricorn" and capricorn_bonus >= GameData.CAPRICORN_MAX_BONUS - 0.01:
		if has_zodiac("scorpio") and has_zodiac("sagittarius"):
			SaveManager.unlock_exotic("ophiuchus", is_ritual_seed())

	zodiacs.remove_at(v_idx)
	tz["consumed_count"] = int(tz.get("consumed_count", 0)) + 1
	if int(tz["consumed_count"]) >= 5:
		SaveManager.unlock_trophy("taurus_feast")
	_autosave_run()
	inventory_changed.emit()
	state_changed.emit()
	return {"ok": true, "victim": str(GameData.get_zodiac(vid).get("name", vid))}


func rahu_swallow_zodiac(rahu_uid: int, victim_uid: int) -> Dictionary:
	if rahu_uid == victim_uid: return {"ok": false, "reason": "SELF"}
	var r_idx := get_zodiac_index_by_uid(rahu_uid)
	var v_idx := get_zodiac_index_by_uid(victim_uid)
	if r_idx < 0 or v_idx < 0: return {"ok": false, "reason": "INVALID"}
	var rz: Dictionary = zodiacs[r_idx]
	var vz: Dictionary = zodiacs[v_idx]
	if str(rz["id"]) != "rahu" or bool(vz.get("leased", false)):
		return {"ok": false, "reason": "INVALID"}
	var st: Array = rz.get("stored", [])
	if st.size() >= 3:
		return {"ok": false, "reason": "RAHU FULL (3/3)"}
	var vid := str(vz["id"])
	var vdef := GameData.get_zodiac(vid)
	if not (str(vdef.get("rarity", "")) in ["COMMON", "RARE"]):
		return {"ok": false, "reason": "MAX RARE ONLY"}
	zodiacs.remove_at(v_idx)
	st.append(vid)
	rz["stored"] = st
	if st.size() >= 3:
		SaveManager.unlock_trophy("rahu_full")
	_autosave_run()
	inventory_changed.emit()
	state_changed.emit()
	return {"ok": true, "victim": str(vdef.get("name", vid))}


# ==============================================================================
# NORDIC RUNE POUCH (3 SLOTS BELOW TABLETS IN LEFT DOCK)
# ==============================================================================

func add_rune_to_pouch(rune_id: String, is_shadow: bool = false, ignore_cap: bool = false) -> bool:
	var rdef := GameData.get_rune(rune_id)
	if rdef.is_empty(): return false
	var eff_shadow := is_shadow or has_active_zodiac("hunab_ku")
	if not ignore_cap and not eff_shadow and rune_pouch.size() >= get_max_rune_slots():
		return false
	rune_pouch.append({
		"uid": _alloc_uid(), "id": rune_id, "aett": str(rdef["aett"]),
		"edition": str(rdef["edition"]), "shadow": eff_shadow,
	})
	SaveManager.on_item_acquired("RUNE", rune_id)
	_autosave_run()
	inventory_changed.emit()
	state_changed.emit()
	return true


func _roll_random_rune_id(min_rarity: String = "COMMON", max_rarity: String = "EXOTIC") -> String:
	var allowed_tiers := []
	var order := ["COMMON", "RARE", "MYTHIC", "EXOTIC"]
	var lo := order.find(min_rarity)
	var hi := order.find(max_rarity)
	for i in range(maxi(0, lo), mini(order.size() - 1, hi) + 1):
		allowed_tiers.append(order[i])
	var pool: Array = []
	for r in GameData.NORDIC_RUNES:
		var rid := str(r["id"])
		if not SaveManager.is_rune_unlocked(rid):
			continue
		if str(r["rarity"]) in allowed_tiers:
			pool.append(r)
	if pool.is_empty():
		return "fehu"
	var chosen := _pick_weighted_from_pool(pool, GameData.RARITY_WEIGHTS)
	return str(chosen["id"])


func sell_rune_from_pouch(pouch_idx: int) -> BigNum:
	if pouch_idx < 0 or pouch_idx >= rune_pouch.size():
		return BigNum.zero()
	var r: Dictionary = rune_pouch[pouch_idx]
	var val := get_rune_sell_value_bn(str(r["id"]))
	rune_pouch.remove_at(pouch_idx)
	run_sold_any = true
	balance = balance.add(val).round_to_10()
	SaveManager.on_shop_event("sell")
	_check_wealth_trophies()
	_autosave_run()
	inventory_changed.emit()
	state_changed.emit()
	return val


func use_rune_from_pouch(pouch_idx: int, target_idx: int = -1, force_roll: float = -1.0) -> Dictionary:
	if pouch_idx < 0 or pouch_idx >= rune_pouch.size():
		return {"ok": false, "reason": "INVALID RUNE"}
	var r: Dictionary = rune_pouch[pouch_idx]
	var rid := str(r["id"])
	var aett := str(r["aett"])
	var ed := str(r["edition"])
	var rdef := GameData.get_rune(rid)
	var rar := str(rdef.get("rarity", "COMMON"))
	var ed_def := GameData.get_edition(ed)
	var ed_name := str(ed_def.get("name", ed.to_upper()))
	var chance := get_rune_apply_chance(rar)
	var roll_v := force_roll if force_roll >= 0.0 else _rng_dice.randf()
	var applied := (chance >= 1.0) or (roll_v < chance)
	var chosen_idx := -1
	var target_name := ""

	if aett == "ZODIAC":
		if zodiacs.is_empty(): return {"ok": false, "reason": "NO ZODIAC TO ENHANCE"}
		if applied:
			if target_idx >= 0:
				chosen_idx = clampi(target_idx, 0, zodiacs.size() - 1)
			else:
				var cands: Array[int] = []
				for zi in range(zodiacs.size()):
					if str(zodiacs[zi].get("edition", "")) != ed:
						cands.append(zi)
				chosen_idx = cands[_rng_dice.randi_range(0, cands.size() - 1)] if not cands.is_empty() else _rng_dice.randi_range(0, zodiacs.size() - 1)
			zodiacs[chosen_idx]["edition"] = ed
			zodiacs[chosen_idx]["rune"] = ""
			target_name = str(GameData.get_zodiac(str(zodiacs[chosen_idx]["id"])).get("name", "ZODIAC"))
			if rid == "othala":
				othala_applied_this_run = true
				if thurisaz_applied_this_run and can_unlock_shadow_rune():
					SaveManager.unlock_shadow_rune("wunjo", is_ritual_seed())
	elif aett == "TABLET":
		if tablets.is_empty(): return {"ok": false, "reason": "NO TABLET TO ENHANCE"}
		if applied:
			if target_idx >= 0:
				chosen_idx = clampi(target_idx, 0, tablets.size() - 1)
			else:
				var cands: Array[int] = []
				for ti in range(tablets.size()):
					if str(tablets[ti].get("edition", "")) != ed:
						cands.append(ti)
				chosen_idx = cands[_rng_dice.randi_range(0, cands.size() - 1)] if not cands.is_empty() else _rng_dice.randi_range(0, tablets.size() - 1)
			tablets[chosen_idx]["edition"] = ed
			tablets[chosen_idx]["rune"] = ""
			target_name = str(GameData.get_tablet(str(tablets[chosen_idx]["id"])).get("name", "TABLET"))
			if rid == "thurisaz":
				thurisaz_applied_this_run = true
				if othala_applied_this_run and can_unlock_shadow_rune():
					SaveManager.unlock_shadow_rune("wunjo", is_ritual_seed())
	else:
		# 3rd Aett DICE RUNE: 3 triggers or 1 Pass (Chrono +1 Pass; Men 2x charges; Sloth -2 triggers!)
		if applied:
			var charges := 3 * get_rune_power_mult()
			if has_active_boss("sloth"):
				charges = maxi(1, charges - 2)
			var passes_l := 2 if starter_die_id == "chrono" else 1
			active_dice_runes.append({
				"id": rid, "edition": ed, "charges": charges,
				"passes_left": passes_l, "boosted": has_active_zodiac("men"),
			})

	rune_pouch.remove_at(pouch_idx)
	runes_consumed_this_pass += 1
	SaveManager.on_rune_consumed(rid)

	# Mayan On-Rune-Consumed Generators (copies trigger again, Ivy 3x levels/spawns — fires even on missed roll!)
	var ben_insts := _get_active_zodiac_instances("ben")
	if not ben_insts.is_empty() and not tablets.is_empty():
		for bi in ben_insts:
			var bt: Dictionary = tablets[_rng_dice.randi_range(0, tablets.size() - 1)]
			_level_up_tablet_global(str(bt["id"]), maxi(1, int(round(float(bi["ivy_mult"])))))
	var ahau_w := get_zodiac_earner_weight("ahau")
	if ahau_w > 0.0:
		var ah_lv := maxi(1, int(round(ahau_w)))
		for t in GameData.TABLETS:
			if not t.get("is_upgrade_all", false):
				_level_up_tablet_global(str(t["id"]), ah_lv)
	var ix_insts := _get_active_zodiac_instances("ix")
	for ixi in ix_insts:
		if _rng_dice.randf() < get_prob_boost(0.50):
			for _ixn in range(maxi(1, int(round(float(ixi["ivy_mult"]))))):
				add_rune_to_pouch(_roll_random_rune_id())
	var etz_insts := _get_active_zodiac_instances("etznab")
	for ezi in etz_insts:
		var sp_cnt := 2 * maxi(1, int(round(float(ezi["ivy_mult"]))))
		if rar == "MYTHIC":
			for _en in range(sp_cnt):
				add_rune_to_pouch(_roll_random_rune_id("RARE", "RARE"))
		elif rar == "RARE":
			for _en in range(sp_cnt):
				add_rune_to_pouch(_roll_random_rune_id("COMMON", "COMMON"))

	# Secret Ritual #6 (Hunab Ku Exotic): Hold Ahau + Cauac + 3+ Shadow items + 10+ Runes consumed in 1 Pass!
	if can_unlock_exotic("hunab_ku") and runes_consumed_this_pass >= 10 and has_zodiac("ahau") and has_zodiac("cauac") and count_shadow_items() >= 3:
		SaveManager.unlock_exotic("hunab_ku", is_ritual_seed())

	_autosave_run()
	inventory_changed.emit()
	state_changed.emit()
	return {
		"ok": true, "applied": applied, "chance": chance, "aett": aett,
		"edition": ed, "edition_name": ed_name, "rune_name": str(rdef["name"]),
		"target_idx": chosen_idx, "target_name": target_name,
	}


# Chicchan (Mayan, Rare): absorb held Rune into super Rune, then unleash all at once!
func chicchan_absorb_rune(chicchan_uid: int, pouch_idx: int) -> bool:
	var c_idx := get_zodiac_index_by_uid(chicchan_uid)
	if c_idx < 0 or pouch_idx < 0 or pouch_idx >= rune_pouch.size(): return false
	var cz: Dictionary = zodiacs[c_idx]
	if str(cz["id"]) != "chicchan": return false
	var st: Array = cz.get("stored", [])
	st.append(str(rune_pouch[pouch_idx]["id"]))
	cz["stored"] = st
	rune_pouch.remove_at(pouch_idx)
	_autosave_run()
	inventory_changed.emit()
	state_changed.emit()
	return true


func chicchan_unleash(chicchan_uid: int) -> int:
	var c_idx := get_zodiac_index_by_uid(chicchan_uid)
	if c_idx < 0: return 0
	var cz: Dictionary = zodiacs[c_idx]
	var st: Array = cz.get("stored", [])
	if st.is_empty(): return 0
	var fired_cnt := 0
	for rid in st:
		var rdef := GameData.get_rune(str(rid))
		if rdef.is_empty(): continue
		active_dice_runes.append({
			"id": str(rid), "edition": str(rdef["edition"]),
			"charges": 3 * get_rune_power_mult(), "passes_left": 2 if starter_die_id == "chrono" else 1, "boosted": true,
		})
		runes_consumed_this_pass += 1
		SaveManager.on_rune_consumed(str(rid))
		fired_cnt += 1
	cz["stored"] = []
	_autosave_run()
	inventory_changed.emit()
	state_changed.emit()
	return fired_cnt


# ==============================================================================
# AMBER FREEZE & OBSIDIAN INTERACTIVE REROLL
# ==============================================================================

func toggle_amber_freeze(slot_idx: int, face_val: int) -> bool:
	if starter_die_id != "amber" or shop_open or pending_roll_active: return false
	if has_active_boss("prudence"): return false
	if slot_idx != 0 and slot_idx != 1: return false
	if amber_frozen_slot == slot_idx: return false
	amber_frozen_slot = slot_idx
	amber_frozen_val = clampi(face_val, 1, 6)
	_autosave_run()
	state_changed.emit()
	return true


func start_obsidian_roll() -> Dictionary:
	if not can_roll(): return {}
	pending_wager = pot.clone()
	pending_was_all_in = balance.is_zero()
	last_bet_amount = pending_wager.clone()
	pot = BigNum.zero()
	if pending_wager.gte(BigNum.from_int(1_000_000)): SaveManager.unlock_trophy("tycoon")

	var rolled := _roll_raw_dice()
	pending_p1 = rolled[0]; pending_p2 = rolled[1]; pending_d1 = rolled[2]; pending_d2 = rolled[3]
	pending_roll_active = true
	obsidian_reroll_used = false
	state_changed.emit()
	return {"p1": pending_p1, "p2": pending_p2, "d1": pending_d1, "d2": pending_d2, "wager": pending_wager}


func obsidian_reroll_die(slot_idx: int) -> Dictionary:
	if not pending_roll_active or obsidian_reroll_used: return {}
	if has_active_boss("prudence"): return confirm_pending_roll()
	obsidian_reroll_used = true
	if slot_idx == 0: pending_p1 = _rng_dice.randi_range(1, 6)
	else: pending_p2 = _rng_dice.randi_range(1, 6)
	return confirm_pending_roll()


func confirm_pending_roll() -> Dictionary:
	if not pending_roll_active: return {}
	pending_roll_active = false
	return _resolve_given_roll(pending_p1, pending_p2, pending_d1, pending_d2, pending_wager, pending_was_all_in)


# ==============================================================================
# DICE ROLLING, COPY GRAPH & 4-PHASE RESOLUTION
# ==============================================================================

func _roll_dealer_die() -> int:
	if is_ritual_seed():
		return _rng_dice.randi_range(1, 5)
	if set_low_rolls_left > 0:
		return _rng_dice.randi_range(1, 3)
	var bias := get_dealer_bias_chance()
	var d := _rng_dice.randi_range(1, 6)
	if bias > 0.0 and _rng_dice.randf() < bias:
		d = maxi(d, _rng_dice.randi_range(1, 6))
	return d


func _roll_raw_dice() -> Array:
	var p1 := _rng_dice.randi_range(1, 6)
	var p2 := _rng_dice.randi_range(1, 6)

	# Special Bugged Seed BOXCARSALLEXOTICRITUAL: Every bet is guaranteed Boxcars (6-6)!
	if is_ritual_seed():
		p1 = 6
		p2 = 6
	else:
		var weighted_pool: Array = []
		var total_weight := 0.0
		var ik_boost := 1.0 + 0.10 * float(count_active_zodiac("ik"))
		var lamat_boost := 1.0 + 0.10 * float(count_active_zodiac("lamat"))
		var chuen_cnt := count_active_zodiac("chuen")
		var chuen_boost := pow(2.0, float(mini(chuen_cnt, 4))) if chuen_cnt > 0 else 1.0
		var shukra_cnt := count_active_zodiac("shukra")
		var shukra_mult := pow(2.0, float(mini(shukra_cnt, 4))) if shukra_cnt > 0 else 1.0
		var shukra_top_id := str(tablets[0]["id"]) if (shukra_cnt > 0 and not tablets.is_empty()) else ""

		if starter_die_id == "terracotta":
			for tid in global_tablet_levels.keys():
				if has_active_boss("hope") and str(tid) == hope_disabled_tablet_id: continue
				var lvl := int(global_tablet_levels[tid])
				var tdef := GameData.get_tablet(str(tid))
				if lvl > 0 and not tdef.is_empty() and not tdef.get("is_upgrade_all", false):
					var w := float(lvl) * GameData.TABLET_WEIGHT_PER_LEVEL * ik_boost * lamat_boost * chuen_boost
					if str(tid) == shukra_top_id: w *= shukra_mult
					weighted_pool.append({"pair": tdef["pair"], "w": w})
					total_weight += w
		else:
			for t in tablets:
				if has_active_boss("hope") and str(t["id"]) == hope_disabled_tablet_id: continue
				var w := float(int(t["level"])) * GameData.TABLET_WEIGHT_PER_LEVEL * ik_boost * lamat_boost * chuen_boost
				if str(t["id"]) == shukra_top_id: w *= shukra_mult
				weighted_pool.append({"pair": t["pair"], "w": w})
				total_weight += w

		if total_weight > 0.0 and amber_frozen_slot == -1 and not has_active_boss("prudence"):
			if _rng_dice.randf() < minf(1.0, total_weight):
				var pick_r := _rng_dice.randf() * total_weight
				var acc := 0.0
				for entry in weighted_pool:
					acc += float(entry["w"])
					if pick_r <= acc:
						p1 = int(entry["pair"][0]); p2 = int(entry["pair"][1])
						break

		if starter_die_id == "amber" and amber_frozen_slot >= 0 and not has_active_boss("prudence"):
			if amber_frozen_slot == 0: p1 = amber_frozen_val
			else: p2 = amber_frozen_val

	var d1: int; var d2: int
	if has_active_boss("prudence") and prudence_next_dealer.size() == 2:
		d1 = int(prudence_next_dealer[0]); d2 = int(prudence_next_dealer[1])
	elif next_dealer_roll.size() == 2:
		d1 = int(next_dealer_roll[0]); d2 = int(next_dealer_roll[1])
	else:
		d1 = _roll_dealer_die(); d2 = _roll_dealer_die()
	return [p1, p2, d1, d2]


func _is_slot_disabled(idx: int) -> bool:
	if idx < 0 or idx >= zodiacs.size(): return true
	var z: Dictionary = zodiacs[idx]
	# Onyx Craps: 1 random Zodiac silenced on first bet of each Pass!
	if pass_bets_done == 0 and int(z["uid"]) == pass_first_bet_silenced_uid:
		return true
	if is_major_passe() and not is_boss_blind_disabled():
		if (active_boss_id == "faith" or active_boss_id_2 == "faith") and not faith_unlocked: return true
		if (active_boss_id == "hope" or active_boss_id_2 == "hope") and idx == hope_disabled_idx: return true
		if (active_boss_id == "gluttony" or active_boss_id_2 == "gluttony") and int(z["uid"]) in gluttony_disabled_uids: return true
	return false


func _find_mangala_target(self_idx: int) -> int:
	var best_idx := -1
	var best_tier := -1
	for i in range(zodiacs.size()):
		if i == self_idx or _is_slot_disabled(i): continue
		var zd := GameData.get_zodiac(str(zodiacs[i]["id"]))
		var rar := str(zd.get("rarity", "COMMON"))
		if rar == "MYTHIC" or rar == "EXOTIC": continue
		var tier := GameData.get_rarity_tier(rar)
		if tier > best_tier:
			best_tier = tier
			best_idx = i
	return best_idx


func _get_slot_effective_abilities(idx: int, is_doubles_now: bool, depth: int = 0, visited: Dictionary = {}) -> Array[String]:
	var out: Array[String] = []
	if depth > 6 or idx < 0 or idx >= zodiacs.size() or _is_slot_disabled(idx):
		return out
	if visited.has(idx):
		return out
	var next_vis := visited.duplicate()
	next_vis[idx] = true
	var z: Dictionary = zodiacs[idx]
	var zid: String = str(z["id"])
	match zid:
		"surya":
			if idx != 0:
				return _get_slot_effective_abilities(0, is_doubles_now, depth + 1, next_vis)
			return out
		"chandra":
			var last := zodiacs.size() - 1
			if idx != last:
				return _get_slot_effective_abilities(last, is_doubles_now, depth + 1, next_vis)
			return out
		"mangala":
			var mi := _find_mangala_target(idx)
			if mi >= 0:
				return _get_slot_effective_abilities(mi, is_doubles_now, depth + 1, next_vis)
			return out
		"budha":
			if is_doubles_now and zodiacs.size() >= 2:
				if idx != 0: out.append_array(_get_slot_effective_abilities(0, is_doubles_now, depth + 1, next_vis))
				if idx != zodiacs.size() - 1: out.append_array(_get_slot_effective_abilities(zodiacs.size() - 1, is_doubles_now, depth + 1, next_vis))
			return out
		"guru":
			if is_doubles_now and idx + 1 < zodiacs.size():
				var sub := _get_slot_effective_abilities(idx + 1, is_doubles_now, depth + 1, next_vis)
				out.append_array(sub)
				out.append_array(sub)
			return out
		"rahu":
			for sid in z.get("stored", []):
				out.append(str(sid))
			return out
		"ketu":
			for sid in last_sold_zodiacs:
				out.append(str(sid))
			return out
		"bhraman":
			for j in range(zodiacs.size()):
				if j == idx or str(zodiacs[j]["id"]) == "bhraman": continue
				out.append_array(_get_slot_effective_abilities(j, is_doubles_now, depth + 1, next_vis))
			return out
		_:
			out.append(zid)
			return out


func has_active_zodiac(target_id: String) -> bool:
	for i in range(zodiacs.size()):
		if target_id in _get_slot_effective_abilities(i, false):
			return true
	return false


# True re-trigger count (Onyx / Eclipse / Astral / Uruz) — NOT Ivy!
# Ivy is a 3x EARNER multiplier, not a 3x action re-trigger!
func _get_slot_trigger_count(idx: int) -> int:
	var n := zodiacs.size()
	if idx < 0 or idx >= n or _is_slot_disabled(idx): return 0
	var reps := 1
	if starter_die_id == "onyx" and idx == 0: reps *= 2
	elif starter_die_id == "eclipse" and (idx == 0 or idx == n - 1): reps *= 2
	var z: Dictionary = zodiacs[idx]
	if str(z.get("edition", "")) == "astral" or str(z.get("rune", "")) == "uruz":
		reps *= 2
	return mini(24, reps)


# Ivy (Celtic, Mythic): 3x EARNER multiplier for adjacent Zodiacs (above & below, including copied Ivy!)
func _get_slot_ivy_mult(idx: int, is_doubles_now: bool = false) -> float:
	var n := zodiacs.size()
	if idx < 0 or idx >= n or _is_slot_disabled(idx):
		return 1.0
	var mult := 1.0
	for nb in [idx - 1, idx + 1]:
		if nb >= 0 and nb < n and not _is_slot_disabled(nb):
			var nb_effs := _get_slot_effective_abilities(nb, is_doubles_now)
			for e in nb_effs:
				if e == "ivy":
					mult *= 3.0
	return minf(mult, 81.0)


func count_active_zodiac(target_id: String, is_doubles_now: bool = false) -> int:
	var total := 0
	for i in range(zodiacs.size()):
		var reps := _get_slot_trigger_count(i)
		if reps <= 0: continue
		var effs := _get_slot_effective_abilities(i, is_doubles_now)
		for e in effs:
			if e == target_id:
				total += reps
	return total


func get_zodiac_earner_weight(target_id: String, is_doubles_now: bool = false) -> float:
	var total := 0.0
	for i in range(zodiacs.size()):
		var reps := _get_slot_trigger_count(i)
		if reps <= 0: continue
		var ivy_m := _get_slot_ivy_mult(i, is_doubles_now)
		var effs := _get_slot_effective_abilities(i, is_doubles_now)
		for e in effs:
			if e == target_id:
				total += float(reps) * ivy_m
	return total


func _get_active_zodiac_instances(target_id: String, is_doubles_now: bool = false) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for i in range(zodiacs.size()):
		var reps := _get_slot_trigger_count(i)
		if reps <= 0: continue
		var ivy_m := _get_slot_ivy_mult(i, is_doubles_now)
		var effs := _get_slot_effective_abilities(i, is_doubles_now)
		for _r in range(reps):
			for e in effs:
				if e == target_id:
					out.append({"slot": i, "ivy_mult": ivy_m})
	return out


func _get_taurus_consumed_for_slot(idx: int) -> int:
	if idx >= 0 and idx < zodiacs.size():
		var own_cc := int(zodiacs[idx].get("consumed_count", 0))
		if own_cc > 0:
			return own_cc
	var best := 0
	for z in zodiacs:
		if str(z["id"]) == "taurus":
			best = maxi(best, int(z.get("consumed_count", 0)))
	return best


func resolve_roll(forced_rolls: Array = []) -> Dictionary:
	if not can_roll(): return {}
	var wager := pot.clone()
	var was_all_in := balance.is_zero()
	last_bet_amount = wager.clone()
	pot = BigNum.zero()
	if wager.gte(BigNum.from_int(1_000_000)): SaveManager.unlock_trophy("tycoon")

	var raw: Array
	if forced_rolls.size() == 4:
		raw = [clampi(int(forced_rolls[0]), 1, 6), clampi(int(forced_rolls[1]), 1, 6), clampi(int(forced_rolls[2]), 1, 6), clampi(int(forced_rolls[3]), 1, 6)]
	else:
		raw = _roll_raw_dice()
	return _resolve_given_roll(int(raw[0]), int(raw[1]), int(raw[2]), int(raw[3]), wager, was_all_in)


func _resolve_given_roll(raw_p1: int, raw_p2: int, raw_d1: int, raw_d2: int, wager: BigNum, was_all_in: bool) -> Dictionary:
	round_number += 1
	if is_major_passe(): major_bets_done += 1
	else: standard_bets_done += 1

	var is_first_pass_bet := (pass_bets_done == 0)
	var p1 := mini(raw_p1, raw_p2)
	var p2 := maxi(raw_p1, raw_p2)
	var d1 := mini(raw_d1, raw_d2)
	var d2 := maxi(raw_d1, raw_d2)

	var triggers: Array = []
	var triggered_slots: Dictionary = {}
	var prudence_lock := has_active_boss("prudence")
	var humility_lock := has_active_boss("humility")
	var justice_veil := is_justice_veiled()
	var justice_blocked_noted := false

	# Birch (Celtic, Common): Free All-In per copy per Pass (refund 3x w/ Ivy)!
	var birch_free_allin := false
	var birch_refund_mult := 1.0
	var birch_insts := _get_active_zodiac_instances("birch", raw_p1 == raw_p2)
	if was_all_in and birch_uses_this_pass < birch_insts.size() and (is_first_pass_bet or birch_insts.size() > 1):
		birch_refund_mult = float(birch_insts[birch_uses_this_pass]["ivy_mult"])
		birch_uses_this_pass += 1
		birch_used_this_pass = true
		birch_free_allin = true
		triggers.append({"source": "ZODIAC", "id": "birch", "label": "BIRCH", "detail": "Free All-In!", "color": Color("#99E550")})

	# Black Tortoise Pass Peak Lock!
	if tortoise_locked_val > 0 and not prudence_lock:
		p2 = tortoise_locked_val
		var tp1 := mini(p1, p2); var tp2 := maxi(p1, p2); p1 = tp1; p2 = tp2
		triggers.append({"source": "ZODIAC", "id": "black_tortoise", "label": "TORTOISE", "detail": "Locked die [%d]!" % tortoise_locked_val, "color": Color("#5EEAD4")})

	# PHASE 0: ACTIVE 3RD AETT DICE RUNES (Die mutations before Zodiacs — locked under Prudence!)
	var dice_prism_mult := 1
	var dice_extra_p3 := 0
	var dice_rune_cash_pct := 0.0
	var dice_rune_gold := false
	if not prudence_lock:
		for dr in active_dice_runes:
			var ded := str(dr.get("edition", ""))
			var drid := str(dr.get("id", ""))
			var rmult := 2 if bool(dr.get("boosted", false)) else 1
			match ded:
				"bronze":
					dice_rune_cash_pct += 0.25 * float(rmult)
					triggers.append({"source": "RUNE", "id": drid, "label": "TIWAZ", "detail": "+%d%% wager!" % (25 * rmult), "color": Color("#CD7F32")})
				"silver":
					dice_rune_cash_pct += 0.50 * float(rmult)
					triggers.append({"source": "RUNE", "id": drid, "label": "MANNAZ", "detail": "+%d%% wager!" % (50 * rmult), "color": Color("#D8E2EC")})
				"rune":
					var pool_t := tablets if not tablets.is_empty() else GameData.TABLETS.filter(func(x): return not x.get("is_upgrade_all", false))
					if not pool_t.is_empty():
						var rt: Dictionary = pool_t[_rng_dice.randi_range(0, pool_t.size() - 1)]
						_level_up_tablet_global(str(rt["id"]), rmult)
						triggers.append({"source": "RUNE", "id": drid, "label": "EHWAZ", "detail": "%s +%d LV!" % [str(GameData.get_tablet(str(rt["id"]))["name"]), rmult], "color": Color("#38BDF8")})
				"prismatic":
					dice_prism_mult = 2 * rmult
					triggers.append({"source": "RUNE", "id": drid, "label": "LAGUZ", "detail": "%dx Die Value!" % dice_prism_mult, "color": Color("#4FE3FF")})
				"reverse":
					p1 = 7 - p1; p2 = 7 - p2
					var tp1 := mini(p1, p2); var tp2 := maxi(p1, p2); p1 = tp1; p2 = tp2
					triggers.append({"source": "RUNE", "id": drid, "label": "BERKANO", "detail": "Inverted -> %d-%d!" % [p1, p2], "color": Color("#F472B6")})
				"gold":
					dice_rune_cash_pct += 1.00 * float(rmult)
					dice_rune_gold = true
					triggers.append({"source": "RUNE", "id": drid, "label": "INGWAZ", "detail": "+100% & Compound!", "color": Color("#FDE047")})
				"astral":
					p1 = p2
					triggers.append({"source": "RUNE", "id": drid, "label": "GEBO", "detail": "Copied -> %d-%d!" % [p1, p2], "color": Color("#C084FC")})
				"shadow":
					dice_extra_p3 = _rng_dice.randi_range(1, 6)
					triggers.append({"source": "RUNE", "id": drid, "label": "WUNJO", "detail": "+%d Extra Die!" % dice_extra_p3, "color": Color("#818CF8")})

	# PHASE 1: DIE MUTATIONS (Chinese Zodiacs — locked under Prudence!)
	if not prudence_lock:
		for idx in range(zodiacs.size()):
			var effs := _get_slot_effective_abilities(idx, p1 == p2)
			var reps := _get_slot_trigger_count(idx)
			if effs.is_empty() or reps <= 0: continue
			for _r in range(reps):
				var fired := false
				for eff in effs:
					match eff:
						"rat":
							if (p1 == 1 or p1 == 2) and p1 != p2:
								var ov := p1; p1 = p2; fired = true
								triggers.append({"source": "ZODIAC", "id": zodiacs[idx]["id"], "label": "RAT", "detail": "%d -> %d!" % [ov, p2], "color": Color("#94A3B8")})
						"rabbit":
							p1 = ((p1 + p2 - 1) % 6) + 1; fired = true
							triggers.append({"source": "ZODIAC", "id": zodiacs[idx]["id"], "label": "RABBIT", "detail": "Wrap -> %d-%d" % [p1, p2], "color": Color("#F4EFE6")})
						"rooster":
							var boosted := false
							if p1 % 2 == 1: p1 = mini(6, p1 + 1); boosted = true
							if p2 % 2 == 1: p2 = mini(6, p2 + 1); boosted = true
							if boosted:
								fired = true
								triggers.append({"source": "ZODIAC", "id": zodiacs[idx]["id"], "label": "ROOSTER", "detail": "Odd +1 -> %d-%d" % [p1, p2], "color": Color("#F87171")})
						"ox":
							if p1 < ox_min_p1:
								p1 = ox_min_p1; fired = true
								triggers.append({"source": "ZODIAC", "id": zodiacs[idx]["id"], "label": "OX", "detail": "Floor >= %d!" % ox_min_p1, "color": Color("#FB923C")})
							else:
								ox_min_p1 = maxi(ox_min_p1, p1)
						"dog":
							if (p1 + p2) < 7:
								var nr := _rng_dice.randi_range(1, 6)
								p1 = nr; fired = true
								triggers.append({"source": "ZODIAC", "id": zodiacs[idx]["id"], "label": "DOG", "detail": "Rerolled low -> %d" % nr, "color": Color("#F5B841")})
						"horse":
							horse_pass_bets += 1
							p2 = ((p2 + horse_pass_bets - 1) % 6) + 1; fired = true
							triggers.append({"source": "ZODIAC", "id": zodiacs[idx]["id"], "label": "HORSE", "detail": "p2 +%d -> %d" % [horse_pass_bets, p2], "color": Color("#4FE3FF")})
						"monkey":
							if justice_veil:
								if not justice_blocked_noted:
									justice_blocked_noted = true
									triggers.append({"source": "BOSS", "id": "justice", "label": "JUSTICE", "detail": "Dealer dice veiled!", "color": Color("#F5B841")})
							elif d2 > d1:
								d2 = d1; fired = true
								triggers.append({"source": "ZODIAC", "id": zodiacs[idx]["id"], "label": "MONKEY", "detail": "Dealer -> %d-%d!" % [d1, d2], "color": Color("#FACC15")})
						"dragon":
							if p1 != p2:
								p1 = p2; fired = true
								triggers.append({"source": "ZODIAC", "id": zodiacs[idx]["id"], "label": "DRAGON", "detail": "Matched -> %d-%d!" % [p1, p2], "color": Color("#E64844")})
						"vermilion_bird":
							var flipped := false
							if p1 < 4: p1 += 3; flipped = true
							if p2 < 4: p2 += 3; flipped = true
							if flipped:
								fired = true
								triggers.append({"source": "ZODIAC", "id": zodiacs[idx]["id"], "label": "VERMILION", "detail": "Min 4 -> %d-%d!" % [p1, p2], "color": Color("#F87171")})
						"white_tiger":
							if not justice_veil:
								if d1 > 3: d1 -= 3
								if d2 > 3: d2 -= 3
								fired = true
								triggers.append({"source": "ZODIAC", "id": zodiacs[idx]["id"], "label": "WHITE TIGER", "detail": "Dealer capped <=3!", "color": Color("#E2E8F0")})
				if fired:
					triggered_slots[idx] = int(triggered_slots.get(idx, 0)) + 1
					var tp1 := mini(p1, p2); var tp2 := maxi(p1, p2); p1 = tp1; p2 = tp2
					var td1 := mini(d1, d2); var td2 := maxi(d1, d2); d1 = td1; d2 = td2

	# Pride Boss (Redesigned): High totals (10-12) Inverted (6->1, 5->2, 4->3) before scoring!
	if has_active_boss("pride") and (p1 + p2) >= 10 and (p1 + p2) <= 12:
		p1 = 7 - p1; p2 = 7 - p2
		var tp1 := mini(p1, p2); var tp2 := maxi(p1, p2); p1 = tp1; p2 = tp2
		triggers.append({"source": "BOSS", "id": "pride", "label": "PRIDE BOSS", "detail": "Inverted -> %d-%d!" % [p1, p2], "color": Color("#C084FC")})

	tortoise_cur_pass_peak = maxi(tortoise_cur_pass_peak, p2)
	var is_doubles := (p1 == p2)

	# PHASE 2: SUM MODIFIERS & EXTRA DICE (p3 Azure Dragon / Wunjo, p4 Huanglong Exodia!)
	var p_sum := p1 + p2 * dice_prism_mult
	var d_sum := d1 + d2
	var extra_p3 := dice_extra_p3
	var extra_p4 := 0
	var is_triples := false

	var has_vermilion := has_active_zodiac("vermilion_bird") and not prudence_lock
	if extra_p3 > 0:
		if has_vermilion and extra_p3 < 4:
			extra_p3 += 3
		p_sum += extra_p3
		if p1 == p2 and p2 == extra_p3:
			is_triples = true

	if has_huanglong_exodia():
		extra_p4 = _rng_dice.randi_range(1, 6)
		if has_vermilion and extra_p4 < 4:
			extra_p4 += 3
		p_sum += extra_p4
		triggers.append({"source": "ZODIAC", "id": "azure_dragon", "label": "HUANGLONG", "detail": "+%d 4th Die!" % extra_p4, "color": Color("#FAD987")})

	for idx in range(zodiacs.size()):
		var effs := _get_slot_effective_abilities(idx, is_doubles)
		var reps := _get_slot_trigger_count(idx)
		if effs.is_empty() or reps <= 0: continue
		for _r in range(reps):
			var fired := false
			for eff in effs:
				match eff:
					"azure_dragon":
						if extra_p3 == 0:
							extra_p3 = _rng_dice.randi_range(1, 6)
							if has_vermilion and extra_p3 < 4:
								extra_p3 += 3
							p_sum += extra_p3; fired = true
							if p1 == p2 and p2 == extra_p3: is_triples = true
							triggers.append({"source": "ZODIAC", "id": zodiacs[idx]["id"], "label": "AZURE DRAGON", "detail": "+%d 3rd Die!" % extra_p3, "color": Color("#38BDF8")})
					"goat":
						if justice_veil:
							if not justice_blocked_noted:
								justice_blocked_noted = true
								triggers.append({"source": "BOSS", "id": "justice", "label": "JUSTICE", "detail": "Dealer dice veiled!", "color": Color("#F5B841")})
						else:
							p_sum += d1; fired = true
							triggers.append({"source": "ZODIAC", "id": zodiacs[idx]["id"], "label": "GOAT", "detail": "+%d from Dealer d1!" % d1, "color": Color("#A7F3D0")})
					"black_tortoise":
						if not justice_veil:
							p_sum += d2; fired = true
							triggers.append({"source": "ZODIAC", "id": zodiacs[idx]["id"], "label": "TORTOISE", "detail": "+%d from Dealer d2!" % d2, "color": Color("#5EEAD4")})
					"sekhmet":
						d_sum = (d_sum - 1) if is_jokers_uncapped() else maxi(2, d_sum - 1)
						fired = true
						triggers.append({"source": "ZODIAC", "id": zodiacs[idx]["id"], "label": "SEKHMET", "detail": "Dealer -1 (%d)" % d_sum, "color": Color("#F87171")})
					"amun_ra":
						d_sum = (d_sum - 2) if is_jokers_uncapped() else maxi(2, d_sum - 2)
						fired = true
						triggers.append({"source": "ZODIAC", "id": zodiacs[idx]["id"], "label": "AMUN-RA", "detail": "Dealer -2 (%d)" % d_sum, "color": Color("#FDE047")})
					"white_tiger":
						d_sum = int(floor(float(d_sum) * 0.5)); fired = true
			if fired:
				triggered_slots[idx] = int(triggered_slots.get(idx, 0)) + 1

	# Lead Die Dealer Zodiacs + Envy Boss (Dealer copies Index 0 Zodiac!)
	for dz in dealer_zodiacs:
		match str(dz):
			"pig": if d_sum < 12: d_sum += 1
			"sekhmet": p_sum = maxi(2, p_sum - 1)
			"rooster": if d1 % 2 == 1: d_sum += 1
			"goat": d_sum += 1
	if has_active_boss("envy") and not envy_copied_zodiac_id.is_empty():
		d_sum += 1
		triggers.append({"source": "BOSS", "id": "envy", "label": "ENVY BOSS", "detail": "Mirrored %s (+1)!" % str(GameData.get_zodiac(envy_copied_zodiac_id).get("name", "TOP")), "color": Color("#34D399")})

	# PHASE 3: WIN / PUSH / LOSS & OVERRIDES
	var outcome := "WIN" if p_sum > d_sum else ("LOSS" if p_sum < d_sum else "PUSH")
	# Jade Craps (idx>=4): Dealer wins ties on 7!
	if craps_idx >= 4 and outcome == "PUSH" and p_sum == 7:
		outcome = "LOSS"
		triggers.append({"source": "CRAPS", "id": "jade_craps", "label": "JADE CRAPS", "detail": "Dealer wins tie on 7!", "color": Color("#34D399")})

	var sag_auto_win := false
	var snake_max_uses := count_active_zodiac("snake", is_doubles)
	var mut_max_uses := count_active_zodiac("mut", is_doubles)

	for idx in range(zodiacs.size()):
		var effs := _get_slot_effective_abilities(idx, is_doubles)
		var reps := _get_slot_trigger_count(idx)
		if effs.is_empty() or reps <= 0: continue
		for _r in range(reps):
			var fired := false
			for eff in effs:
				match eff:
					"pig":
						if justice_veil:
							if not justice_blocked_noted:
								justice_blocked_noted = true
								triggers.append({"source": "BOSS", "id": "justice", "label": "JUSTICE", "detail": "Dealer dice veiled!", "color": Color("#F5B841")})
						elif outcome == "LOSS" and not prudence_lock:
							# Conditional copy: each Pig copy rerolls Dealer's highest die ONLY while still losing!
							var old_hi := d2; var new_hi := _roll_dealer_die()
							d_sum = maxi(2, d_sum - old_hi + new_hi)
							d2 = new_hi
							var td1 := mini(d1, d2); var td2 := maxi(d1, d2); d1 = td1; d2 = td2
							outcome = "WIN" if p_sum > d_sum else ("PUSH" if p_sum == d_sum else "LOSS")
							fired = true
							triggers.append({"source": "ZODIAC", "id": zodiacs[idx]["id"], "label": "PIG", "detail": "Dealer %d -> %d!" % [old_hi, new_hi], "color": Color("#F472B6")})
					"tiger":
						if justice_veil:
							if not justice_blocked_noted:
								justice_blocked_noted = true
								triggers.append({"source": "BOSS", "id": "justice", "label": "JUSTICE", "detail": "Dealer dice veiled!", "color": Color("#F5B841")})
						elif outcome != "WIN" and p2 > d2:
							outcome = "WIN"; fired = true
							triggers.append({"source": "ZODIAC", "id": zodiacs[idx]["id"], "label": "TIGER", "detail": "High %d > %d WINS!" % [p2, d2], "color": Color("#F59E0B")})
					"snake":
						if p1 == 1 and p2 == 1 and outcome != "WIN" and snake_uses_this_pass < snake_max_uses:
							snake_uses_this_pass += 1; snake_used_this_pass = true; outcome = "WIN"; fired = true
							triggers.append({"source": "ZODIAC", "id": zodiacs[idx]["id"], "label": "SNAKE", "detail": "SNAKE EYES WIN!", "color": Color("#34D399")})
					"sagittarius":
						if p_sum <= 6 and d1 != d2:
							outcome = "WIN"; sag_auto_win = true; fired = true
							triggers.append({"source": "ZODIAC", "id": zodiacs[idx]["id"], "label": "SAGITTARIUS", "detail": "Sum %d <= 6 -> 6x WIN!" % p_sum, "color": Color("#FF9F1C")})
					"mut":
						if outcome == "LOSS" and mut_uses_this_pass < mut_max_uses:
							mut_uses_this_pass += 1; mut_used_this_pass = true; outcome = "WIN"; fired = true
							triggers.append({"source": "ZODIAC", "id": zodiacs[idx]["id"], "label": "MUT", "detail": "Loss -> WIN!", "color": Color("#CCAE60")})
					"anubis":
						if outcome == "PUSH":
							outcome = "WIN"; fired = true
							triggers.append({"source": "ZODIAC", "id": zodiacs[idx]["id"], "label": "ANUBIS", "detail": "Push -> WIN!", "color": Color("#E2A63B")})
						elif outcome == "LOSS" and consecutive_losses < 2:
							outcome = "PUSH"; fired = true
							triggers.append({"source": "ZODIAC", "id": zodiacs[idx]["id"], "label": "ANUBIS", "detail": "Loss -> Safe Push!", "color": Color("#E2A63B")})
					"amun_ra":
						if outcome == "LOSS":
							outcome = "PUSH"; fired = true
							triggers.append({"source": "ZODIAC", "id": zodiacs[idx]["id"], "label": "AMUN-RA", "detail": "Never Lose -> PUSH!", "color": Color("#FDE047")})
			if fired:
				triggered_slots[idx] = int(triggered_slots.get(idx, 0)) + 1

	if starter_die_id == "bone" and outcome == "PUSH":
		outcome = "WIN"
		triggers.append({"source": "DIE", "id": "bone", "label": "BONE DIE", "detail": "Push -> WIN!", "color": Color("#E64844")})

	# Boss Outcome Overrides (automatically disabled by Ra / Amun-Ra!)
	var total_bank_before := balance.add(wager)
	if has_active_boss("charity") and outcome == "WIN" and wager.gt(total_bank_before.mul_float(0.25)):
		outcome = "PUSH"
		triggers.append({"source": "BOSS", "id": "charity", "label": "CHARITY", "detail": "Bet >25% -> Push!", "color": Color("#5EEAD4")})
	if has_active_boss("temperance") and (p_sum < 6 or p_sum > 8):
		outcome = "PUSH"
		triggers.append({"source": "BOSS", "id": "temperance", "label": "TEMPERANCE", "detail": "Extreme %d -> Push!" % p_sum, "color": Color("#8BD3FF")})
	if has_active_boss("chastity") and outcome == "WIN":
		if chastity_pair.is_empty():
			chastity_pair = [p1, p2]; chastity_streak = 1
			triggers.append({"source": "BOSS", "id": "chastity", "label": "CHASTITY", "detail": "Locked %d-%d!" % [p1, p2], "color": Color("#E0F2FE")})
		elif chastity_pair[0] == p1 and chastity_pair[1] == p2:
			chastity_streak += 1
			triggers.append({"source": "BOSS", "id": "chastity", "label": "CHASTITY", "detail": "Matched (+%.1fx)!" % (0.5 * float(chastity_streak)), "color": Color("#E0F2FE")})
		else:
			chastity_streak = 0; outcome = "PUSH"; chastity_pair = [p1, p2]
			triggers.append({"source": "BOSS", "id": "chastity", "label": "CHASTITY", "detail": "Push! New lock %d-%d" % [p1, p2], "color": Color("#E0F2FE")})
	if has_active_boss("despair") and outcome == "PUSH":
		outcome = "LOSS"
		triggers.append({"source": "BOSS", "id": "despair", "label": "DESPAIR", "detail": "Push -> LOSS!", "color": Color("#C084FC")})

	# PHASE 4: STREAKS, TABLETS, ZODIAC MULT, EDITIONS & PAYOUTS
	var is_sloth := has_active_boss("sloth")
	var isis_saved_loss := false
	var isis_refund_mult := 1.0
	if is_sloth:
		win_streak = 0; leo_streak = 0; capricorn_bonus = 0.0; ophiuchus_bonus = 0.0
	elif outcome == "WIN":
		hands_won += 1; win_streak += 1; consecutive_losses = 0
		max_win_streak = maxi(max_win_streak, win_streak)
		lucre_chain_level = 0; lucre_required_wager = BigNum.zero()
		if has_active_boss("fortitude"): fortitude_streak += 1
	elif outcome == "PUSH":
		hands_pushed += 1
	else:
		hands_lost += 1; consecutive_losses += 1
		# Isis (Egyptian, Common): 1 charge per copy per Pass on loss; restores streak & refunds 100% (3x w/ Ivy!)
		var isis_insts := _get_active_zodiac_instances("isis", is_doubles)
		if isis_uses_this_pass < isis_insts.size():
			isis_refund_mult = float(isis_insts[isis_uses_this_pass]["ivy_mult"])
			isis_uses_this_pass += 1
			isis_used_this_pass = true
			isis_saved_loss = true
			consecutive_losses = maxi(0, consecutive_losses - 1)
			for dr in active_dice_runes:
				dr["charges"] = maxi(int(dr.get("charges", 0)), 3 * get_rune_power_mult())
			triggers.append({"source": "ZODIAC", "id": "isis", "label": "ISIS", "detail": "Streak saved & %d%% refund!" % int(round(100.0 * isis_refund_mult)), "color": Color("#F5B841")})
		else:
			if (starter_die_id != "chrono") or (consecutive_losses >= 3):
				win_streak = 0; leo_streak = 0; capricorn_bonus = 0.0; ophiuchus_bonus = 0.0
			if starter_die_id == "brass":
				brass_loss_interest = minf(get_max_interest_rate() - get_base_interest_rate(), brass_loss_interest + 0.10)
			var set_c := count_active_zodiac("set", is_doubles)
			if set_c > 0:
				var added_low := 3 * set_c
				set_low_rolls_left += added_low
				triggers.append({"source": "ZODIAC", "id": "set", "label": "SET", "detail": "Dealer next %d rolls LOW!" % added_low, "color": Color("#EF4444")})

	# Shani bet counter
	for z in zodiacs:
		if str(z["id"]) == "shani":
			z["bets_seen"] = int(z.get("bets_seen", 0)) + 1

	# Match Phoenician Tablet
	var matched_t := GameData.get_tablet_by_pair(p1, p2)
	var matched_tid := str(matched_t.get("id", ""))
	var tablet_disabled := has_active_boss("hope") and (matched_tid == hope_disabled_tablet_id)
	var matched_t_entry := get_tablet_entry(matched_tid) if not matched_tid.is_empty() else {}
	var matched_t_lvl := 0
	if not matched_tid.is_empty() and not tablet_disabled:
		matched_t_lvl = int(global_tablet_levels.get(matched_tid, 0)) if starter_die_id == "terracotta" else int(matched_t_entry.get("level", 0))
	var is_tableted_pair := (matched_t_lvl > 0)

	# Mayan Pair-Triggered Generators (Imix, Lamat, Muluc, Cauac — copies roll again, Ivy 3x levels/spawns!)
	if is_doubles and not tablets.is_empty():
		var lamat_insts := _get_active_zodiac_instances("lamat", is_doubles)
		for li in lamat_insts:
			var lv_add := maxi(1, int(round(float(li["ivy_mult"]))))
			var lt: Dictionary = tablets[_rng_dice.randi_range(0, tablets.size() - 1)]
			_level_up_tablet_global(str(lt["id"]), lv_add)
			triggers.append({"source": "ZODIAC", "id": "lamat", "label": "LAMAT", "detail": "Double -> %s +%d LV!" % [str(GameData.get_tablet(str(lt["id"]))["name"]), lv_add], "color": Color("#FDE047")})
	if is_doubles:
		var lib_c := count_active_zodiac("libra", is_doubles)
		if lib_c > 0:
			var nlb := libra_bonus + 0.25 * float(lib_c)
			libra_bonus = nlb if is_jokers_uncapped() else minf(GameData.RARE_SCALING_CAP, nlb)
	if last_played_pair.size() == 2 and last_played_pair[0] == p1 and last_played_pair[1] == p2 and not matched_t_entry.is_empty():
		var imix_w := get_zodiac_earner_weight("imix", is_doubles)
		if imix_w > 0.0:
			var im_lv := maxi(1, int(round(imix_w)))
			_level_up_tablet_global(matched_tid, im_lv)
			triggers.append({"source": "ZODIAC", "id": "imix", "label": "IMIX", "detail": "2x Pair -> %s +%d LV!" % [str(matched_t["name"]), im_lv], "color": Color("#5EEAD4")})
	last_played_pair = [p1, p2]
	if is_tableted_pair:
		var muluc_insts := _get_active_zodiac_instances("muluc", is_doubles)
		for mi in muluc_insts:
			if _rng_dice.randf() < get_prob_boost(0.50):
				var sp_n := maxi(1, int(round(float(mi["ivy_mult"]))))
				for _sn in range(sp_n):
					var nr_id := _roll_random_rune_id()
					if add_rune_to_pouch(nr_id):
						triggers.append({"source": "ZODIAC", "id": "muluc", "label": "MULUC", "detail": "Generated %s Rune!" % str(GameData.get_rune(nr_id)["name"]), "color": Color("#38BDF8")})
		if has_active_zodiac("cauac"):
			var filled := 0
			while rune_pouch.size() < get_max_rune_slots():
				var cr_id := _roll_random_rune_id("RARE", "EXOTIC")
				if add_rune_to_pouch(cr_id): filled += 1
				else: break
			if filled > 0:
				triggers.append({"source": "ZODIAC", "id": "cauac", "label": "CAUAC", "detail": "Filled %d Rare+ Rune(s)!" % filled, "color": Color("#818CF8")})

	var total_mult := 0.0
	var xmult := 1.0
	var payout := BigNum.zero()
	var flat_bonus_cash := BigNum.zero()
	var is_crit := false
	var crit_name := ""
	var money_mult := get_money_output_mult()

	if dice_rune_cash_pct > 0.0:
		var dc := wager.mul_float(dice_rune_cash_pct * money_mult).round_to_10()
		flat_bonus_cash = flat_bonus_cash.add(dc)
	if dice_rune_gold:
		gold_compound_bonus += 0.5
		flat_bonus_cash = flat_bonus_cash.add(wager.mul_float(gold_compound_bonus * money_mult).round_to_10())

	if outcome == "WIN":
		var doubles_allowed := is_doubles and starter_die_id != "bone" and not has_active_boss("lust")
		var doubles_base := 2.5 if craps_idx >= 2 else 3.0
		var base_mult := doubles_base if doubles_allowed else 2.0
		if starter_die_id == "quartz" and not doubles_allowed: base_mult = 1.75
		elif starter_die_id == "pyrite" and not doubles_allowed: base_mult = 1.50
		elif starter_die_id == "glass": base_mult += 0.50
		# Terracotta Craps (idx>=1): un-tableted pairs pay -0.25x base mult!
		if craps_idx >= 1 and not is_tableted_pair:
			base_mult = maxf(1.10, base_mult - 0.25)

		if is_doubles or is_triples:
			is_crit = true
			if is_triples: crit_name = "TRIPLES %d-%d-%d!" % [p1, p2, extra_p3]
			elif p1 == 1: crit_name = "SNAKE EYES"
			elif p1 == 6: crit_name = "BOXCARS!"
			else: crit_name = "DOUBLES %d-%d" % [p1, p2]
			if has_active_zodiac("azure_dragon"):
				base_mult *= 2.0

		if has_active_boss("lust") and is_doubles:
			lucre_required_wager = wager.mul_float(2.0).round_to_10()
			triggers.append({"source": "BOSS", "id": "lust", "label": "LUST BOSS", "detail": "Next bet Double-or-Nothing!", "color": Color("#F472B6")})

		total_mult = 2.0 if humility_lock else base_mult
		if humility_lock:
			triggers.append({"source": "BOSS", "id": "humility", "label": "HUMILITY", "detail": "Zodiac mults off (2.0x + Tablets)!", "color": Color("#B8A99A")})

		# Tablet Multiplier + Inscribed 2nd Aett Tablet Rune (Applies even under Humility!)
		if is_tableted_pair:
			var t_reps := 2 if (str(matched_t_entry.get("edition", "")) == "astral" or str(matched_t_entry.get("rune", "")) == "raidho") else 1
			var tb := GameData.TABLET_MULT_PER_LEVEL * float(matched_t_lvl) * float(t_reps)
			if str(matched_t_entry.get("edition", "")) == "prismatic" or str(matched_t_entry.get("rune", "")) == "algiz":
				tb *= 2.0
			total_mult += tb
			triggers.append({"source": "TABLET", "id": matched_tid, "label": "%s LV%d" % [matched_t["name"], matched_t_lvl], "detail": "+%.1fx" % tb, "color": Color("#E2A63B")})
			_apply_item_edition_or_rune(str(matched_t_entry.get("edition", "")), str(matched_t_entry.get("rune", "")), "TABLET", matched_tid, wager, true, 1, triggers, func(c: BigNum): flat_bonus_cash = flat_bonus_cash.add(c), func(m: float): xmult *= m, func(a: float): total_mult += a)

		# Zodiac Multiplier Phase (Top -> Bottom; Ivy is a 3x EARNER multiplier, copies re-execute!)
		if not humility_lock:
			var amun_cnt := count_active_zodiac("amun", is_doubles)
			var amun_mult := minf(pow(3.0, float(mini(amun_cnt, 6))), 729.0) if amun_cnt > 0 else 1.0
			var aries_fired_this_roll := false
			var sag_hits := 0
			for idx in range(zodiacs.size()):
				var effs := _get_slot_effective_abilities(idx, is_doubles)
				var reps := _get_slot_trigger_count(idx)
				var ivy_m := _get_slot_ivy_mult(idx, is_doubles)
				if effs.is_empty() or reps <= 0: continue
				for _r in range(reps):
					var fired := false
					for eff in effs:
						match eff:
							"virgo":
								var vg := 2.0 * ivy_m
								total_mult += vg; fired = true
								triggers.append({"source": "ZODIAC", "id": zodiacs[idx]["id"], "label": "VIRGO", "detail": "+%.1fx" % vg, "color": Color("#8FE3CF")})
							"aries":
								if not aries_used_this_pass:
									aries_fired_this_roll = true
									var a_gain := (maxf(total_mult, 4.0) - total_mult + 2.0) * ivy_m
									total_mult += a_gain; fired = true
									triggers.append({"source": "ZODIAC", "id": zodiacs[idx]["id"], "label": "ARIES", "detail": "1st Pass Win +%.1fx!" % a_gain, "color": Color("#E64844")})
							"pisces":
								if was_all_in:
									var p_gain := (maxf(total_mult, 4.0) - total_mult + 2.0) * ivy_m
									total_mult += p_gain; fired = true
									triggers.append({"source": "ZODIAC", "id": zodiacs[idx]["id"], "label": "PISCES", "detail": "All-In +%.1fx!" % p_gain, "color": Color("#5EEAD4")})
							"leo":
								if p_sum >= 10 and p_sum <= 12 and not is_sloth:
									leo_streak += 1
									var lb := 0.5 * float(leo_streak) * amun_mult * ivy_m
									total_mult += lb; fired = true
									triggers.append({"source": "ZODIAC", "id": zodiacs[idx]["id"], "label": "LEO", "detail": "Streak %d -> +%.1fx!" % [leo_streak, lb], "color": Color("#F5B841")})
								elif p_sum < 10: leo_streak = 0
							"taurus":
								var cc := _get_taurus_consumed_for_slot(idx)
								if cc > 0:
									var tm := 1.0 + 0.5 * float(cc)
									if not is_jokers_uncapped(): tm = minf(GameData.RARE_SCALING_CAP, tm)
									var eff_tm := tm * ivy_m
									xmult *= eff_tm; fired = true
									triggers.append({"source": "ZODIAC", "id": zodiacs[idx]["id"], "label": "TAURUS", "detail": "x%.1f (%d fed)!" % [eff_tm, cc], "color": Color("#7AE582")})
							"libra":
								if libra_bonus > 0.0:
									var lbg := libra_bonus * ivy_m
									total_mult += lbg; fired = true
									triggers.append({"source": "ZODIAC", "id": zodiacs[idx]["id"], "label": "LIBRA", "detail": "+%.2fx" % lbg, "color": Color("#7BC9FF")})
							"cancer":
								if cancer_bonus > 0.0:
									var cbg := cancer_bonus * ivy_m
									total_mult += cbg; fired = true
									triggers.append({"source": "ZODIAC", "id": zodiacs[idx]["id"], "label": "CANCER", "detail": "+%.2fx" % cbg, "color": Color("#4FE3FF")})
							"aquarius":
								if aquarius_bonus > 0.0:
									var abg := aquarius_bonus * ivy_m
									total_mult += abg; fired = true
									triggers.append({"source": "ZODIAC", "id": zodiacs[idx]["id"], "label": "AQUARIUS", "detail": "+%.2fx" % abg, "color": Color("#38BDF8")})
							"gemini":
								if doubles_allowed:
									var gg := 2.0 * ivy_m
									total_mult += gg; is_crit = true; crit_name = "GEMINI 5x!"; fired = true
									triggers.append({"source": "ZODIAC", "id": zodiacs[idx]["id"], "label": "GEMINI", "detail": "Doubles +%.1fx!" % gg, "color": Color("#FDE047")})
							"sagittarius":
								if sag_auto_win or p_sum <= 6:
									if sag_hits == 0:
										total_mult = maxf(total_mult, 6.0 * ivy_m)
									else:
										total_mult += 6.0 * ivy_m
									sag_hits += 1
									is_crit = true; crit_name = "SAGITTARIUS 6x!"; fired = true
							"scorpio":
								if justice_veil:
									if not justice_blocked_noted:
										justice_blocked_noted = true
										triggers.append({"source": "BOSS", "id": "justice", "label": "JUSTICE", "detail": "Dealer dice veiled!", "color": Color("#F5B841")})
								else:
									var ds_raw := d1 + d2
									var sc_add := float(ds_raw) * ivy_m
									total_mult += sc_add; fired = true
									triggers.append({"source": "ZODIAC", "id": zodiacs[idx]["id"], "label": "SCORPIO", "detail": "+%s Dealer Sum!" % BigNum.format_mult(sc_add), "color": Color("#C084FC")})
							"capricorn":
								if not is_sloth:
									# Advances scaling AND pays out per copy; Ivy triples earned output!
									var nxt_c := capricorn_bonus * 1.85 + 1.0
									capricorn_bonus = nxt_c if is_jokers_uncapped() else minf(GameData.CAPRICORN_MAX_BONUS, nxt_c)
									var eff_cap := capricorn_bonus * amun_mult * ivy_m
									total_mult += eff_cap
									xmult *= (1.0 + minf(eff_cap * 0.15, (3.0 * ivy_m) if not is_jokers_uncapped() else eff_cap * 0.15))
									fired = true
									if capricorn_bonus >= GameData.CAPRICORN_MAX_BONUS - 0.01:
										SaveManager.unlock_trophy("capricorn_max")
									triggers.append({"source": "ZODIAC", "id": zodiacs[idx]["id"], "label": "CAPRICORN", "detail": "Compound +%s!" % BigNum.format_mult(eff_cap), "color": Color("#F5B841")})
							"ophiuchus":
								if not is_sloth:
									# Exotic: uncapped +2x previous streak every win/copy; Ivy triples earned output!
									ophiuchus_bonus = 1.0 if ophiuchus_bonus <= 0.0 else (ophiuchus_bonus * 3.0)
									var eff_o := ophiuchus_bonus * amun_mult * ivy_m
									total_mult += eff_o; fired = true
									triggers.append({"source": "ZODIAC", "id": zodiacs[idx]["id"], "label": "OPHIUCHUS", "detail": "Exotic +%s!" % BigNum.format_mult(eff_o), "color": Color("#FF5CF0")})
							"reed":
								var rg := 0.2 * ivy_m
								total_mult += rg; fired = true
								triggers.append({"source": "ZODIAC", "id": zodiacs[idx]["id"], "label": "REED", "detail": "+%.1fx" % rg, "color": Color("#5EE896")})
							"hawthorn":
								if p_sum == 2 or p_sum == 12:
									var h_amt := maxi(1, int(round(ivy_m)))
									free_zodiacs_next_shop += h_amt; fired = true
									triggers.append({"source": "ZODIAC", "id": zodiacs[idx]["id"], "label": "HAWTHORN", "detail": "+%d Free Zodiac next Shop!" % h_amt, "color": Color("#40956A")})
							"willow":
								var w_amt := maxi(1, int(round(ivy_m)))
								if round_number % 2 == 0:
									free_rerolls_next_shop += w_amt; fired = true
									triggers.append({"source": "ZODIAC", "id": zodiacs[idx]["id"], "label": "WILLOW", "detail": "Even -> +%d Free Reroll!" % w_amt, "color": Color("#99E550")})
								else:
									free_zodiacs_next_shop += w_amt; fired = true
									triggers.append({"source": "ZODIAC", "id": zodiacs[idx]["id"], "label": "WILLOW", "detail": "Odd -> +%d Free Zodiac!" % w_amt, "color": Color("#99E550")})
					if fired:
						triggered_slots[idx] = int(triggered_slots.get(idx, 0)) + 1
			if aries_fired_this_roll:
				aries_used_this_pass = true

		# Apply xMult cleanly
		total_mult *= xmult

		# Boss Win Modifiers
		if has_active_boss("charity"): total_mult += 1.5
		if has_active_boss("patience"): total_mult = 1.0 + maxf(0.1, (total_mult - 1.0) * 0.5)
		if has_active_boss("diligence"): total_mult = 1.0 + maxf(0.1, (total_mult - 1.0) * (0.25 * float(major_bets_done)))
		if has_active_boss("temperance"): total_mult = 3.0
		if has_active_boss("chastity") and chastity_streak > 0: total_mult += 0.5 * float(chastity_streak)
		if has_active_boss("fortitude"): total_mult += 0.5 * float(fortitude_streak)

		if starter_die_id == "chaos" or chaos_mode:
			var swing := _rng_dice.randf_range(0.5, 1.5)
			total_mult = maxf(1.1, total_mult * swing)
			triggers.append({"source": "DIE", "id": "chaos", "label": "CHAOS", "detail": "x%.2f swing!" % swing, "color": Color("#EC4899")})

	# ZODIAC EDITIONS (Ivy triples cash & mult earnings on adjacent Zodiacs!)
	for idx in range(zodiacs.size()):
		if _is_slot_disabled(idx): continue
		var z: Dictionary = zodiacs[idx]
		var ed_id := str(z.get("edition", ""))
		var r_id := str(z.get("rune", ""))
		var trig_n := int(triggered_slots.get(idx, 0))
		var ivy_m := _get_slot_ivy_mult(idx, is_doubles)
		if not ed_id.is_empty() or not r_id.is_empty():
			_apply_item_edition_or_rune(ed_id, r_id, "ZODIAC", str(z["id"]), wager, outcome == "WIN" and not humility_lock, trig_n, triggers, func(c: BigNum): flat_bonus_cash = flat_bonus_cash.add(c), func(m: float): total_mult *= m, func(a: float): total_mult += a, ivy_m)

	# APPLY PAYOUTS (BigNum, rounded to nearest 10!)
	if outcome == "WIN":
		var win_mult := total_mult * money_mult
		payout = wager.mul_float(win_mult).round_to_10().add(flat_bonus_cash).round_to_10()
		balance = balance.add(payout).round_to_10()
		if is_major_passe():
			var earned := BigNum.max_bn(BigNum.zero(), payout.sub(wager))
			major_earned = major_earned.add(earned).round_to_10()
		# Secret Ritual #5 (Amun-Ra Exotic): Hold Amun + Ra + Sekhmet + Thoth vs Major Boss & win All-In!
		if can_unlock_exotic("amun_ra") and is_major_passe() and was_all_in and has_zodiac("amun") and has_zodiac("ra") and has_zodiac("sekhmet") and has_zodiac("thoth"):
			SaveManager.unlock_exotic("amun_ra", is_ritual_seed())
	elif outcome == "PUSH":
		# Bone Craps (idx>=2): Pushes cost 10% of wager unless protected (Egyptian / Bone Die / Anubis / Amun-Ra)!
		var push_protected := (starter_die_id == "bone" or has_active_zodiac("anubis") or has_active_zodiac("amun_ra") or has_active_zodiac("isis"))
		var push_ret := wager.mul_float(0.90).round_to_10() if (craps_idx >= 2 and not push_protected) else wager.clone()
		payout = push_ret.add(flat_bonus_cash).round_to_10()
		balance = balance.add(payout).round_to_10()
	else:
		var refund := flat_bonus_cash.clone()
		if birch_free_allin or isis_saved_loss:
			var save_mult := maxf(birch_refund_mult if birch_free_allin else 0.0, isis_refund_mult if isis_saved_loss else 0.0)
			refund = refund.add(wager.mul_float(save_mult * money_mult).round_to_10())
		else:
			var rowan_w := get_zodiac_earner_weight("rowan", is_doubles)
			if rowan_w > 0.0:
				var rr := wager.mul_float(0.50 * rowan_w * money_mult).round_to_10()
				refund = refund.add(rr)
				triggers.append({"source": "ZODIAC", "id": "rowan", "label": "ROWAN", "detail": "+%s back!" % rr.format_money(), "color": Color("#67B560")})
			var reed_w := get_zodiac_earner_weight("reed", is_doubles)
			if reed_w > 0.0:
				var rd := wager.mul_float(0.10 * reed_w * money_mult).round_to_10()
				refund = refund.add(rd)
				triggers.append({"source": "ZODIAC", "id": "reed", "label": "REED", "detail": "+%s back" % rd.format_money(), "color": Color("#5EE896")})
			var oc_w := get_zodiac_earner_weight("oc", is_doubles)
			if is_tableted_pair and oc_w > 0.0:
				var oc_r := wager.mul_float(0.50 * oc_w * money_mult).round_to_10()
				refund = refund.add(oc_r)
				triggers.append({"source": "ZODIAC", "id": "oc", "label": "OC", "detail": "+%s saved!" % oc_r.format_money(), "color": Color("#F472B6")})
			if has_active_boss("kindness") or has_active_boss("patience"):
				var b_ref := wager.mul_float(0.50).round_to_10()
				refund = refund.add(b_ref)
				triggers.append({"source": "BOSS", "id": active_boss_id, "label": active_boss_id.to_upper(), "detail": "50%% saved!", "color": Color("#7BC9FF")})
			if starter_die_id == "chaos" or chaos_mode:
				var cb := wager.mul_float(_rng_dice.randf_range(0.0, 0.5)).round_to_10()
				if cb.is_positive():
					refund = refund.add(cb)
					triggers.append({"source": "DIE", "id": "chaos", "label": "CHAOS", "detail": "+%s back!" % cb.format_money(), "color": Color("#EC4899")})
		if refund.is_positive():
			payout = refund.round_to_10()
			balance = balance.add(payout).round_to_10()

		if has_active_boss("fortitude") and fortitude_streak > 0 and balance.has_finite_internal():
			var drain := BigNum.min_bn(balance, wager.mul_float(0.5 * float(fortitude_streak)).round_to_10())
			balance = BigNum.max_bn(BigNum.zero(), balance.sub(drain).round_to_10())
			triggers.append({"source": "BOSS", "id": "fortitude", "label": "FORTITUDE", "detail": "-%s!" % drain.format_money(), "color": Color("#F59E0B")})

		if has_active_boss("lucre"):
			lucre_chain_level += 1
			lucre_required_wager = BigNum.min_bn(balance, wager.mul_float(2.0).round_to_10())
			triggers.append({"source": "BOSS", "id": "lucre", "label": "LUCRE CHAIN", "detail": "Next >= %s!" % lucre_required_wager.format_money(), "color": Color("#EF4444")})

		if has_active_boss("wrath"):
			var victim := _destroy_random_lowest_rarity_zodiac()
			if not victim.is_empty():
				triggers.append({"source": "BOSS", "id": "wrath", "label": "WRATH", "detail": "Destroyed %s!" % victim, "color": Color("#EF4444")})

		if starter_die_id == "glass" and consecutive_losses > 0 and consecutive_losses % 3 == 0:
			var shattered := _destroy_random_lowest_rarity_zodiac()
			if not shattered.is_empty():
				triggers.append({"source": "DIE", "id": "glass", "label": "GLASS SHATTER", "detail": "Shattered %s!" % shattered, "color": Color("#7DD3FC")})

	# Despair Boss (Updated: 25% drain after EVERY bet!)
	if has_active_boss("despair") and balance.is_positive():
		var d_drain := BigNum.min_bn(balance, BigNum.max_bn(BigNum.from_int(10), balance.mul_float(0.25).round_to_10()))
		balance = BigNum.max_bn(BigNum.zero(), balance.sub(d_drain).round_to_10())
		triggers.append({"source": "BOSS", "id": "despair", "label": "DESPAIR", "detail": "-25%% drain!", "color": Color("#C084FC")})

	# Gluttony Boss (Redesigned: every 3rd roll eats 1 held Nordic Rune, or downgrades 1 Tablet -1 Lv!)
	if has_active_boss("gluttony") and major_bets_done % 3 == 0:
		if not rune_pouch.is_empty():
			var eaten: Dictionary = rune_pouch.pop_back()
			triggers.append({"source": "BOSS", "id": "gluttony", "label": "GLUTTONY", "detail": "Ate %s Rune!" % str(GameData.get_rune(str(eaten["id"])).get("name", "RUNE")), "color": Color("#FB923C")})
			inventory_changed.emit()
		elif not tablets.is_empty():
			var gt: Dictionary = tablets[_rng_dice.randi_range(0, tablets.size() - 1)]
			gt["level"] = maxi(1, int(gt["level"]) - 1)
			triggers.append({"source": "BOSS", "id": "gluttony", "label": "GLUTTONY", "detail": "%s -1 LV!" % str(GameData.get_tablet(str(gt["id"]))["name"]), "color": Color("#FB923C")})
			inventory_changed.emit()

	# Tick down 3rd Aett Dice Rune charges & Set low-roll counter
	for i in range(active_dice_runes.size() - 1, -1, -1):
		var dr: Dictionary = active_dice_runes[i]
		dr["charges"] = int(dr.get("charges", 1)) - 1
		if int(dr["charges"]) <= 0:
			active_dice_runes.remove_at(i)
	if set_low_rolls_left > 0:
		set_low_rolls_left -= 1

	pass_bets_done += 1
	if has_active_boss("hope"):
		_roll_hope_disables()
	_preroll_next_dealer()
	if (starter_die_id == "chaos" or chaos_mode) and zodiacs.size() > 1:
		_seeded_shuffle(zodiacs, _rng_dice)
		inventory_changed.emit()

	if passe_phase == "STANDARD" and balance.is_zero():
		var min_s := GameData.get_passe_min_stake_bn(current_passe, craps_idx)
		balance = min_s.clone()
		triggers.append({"source": "PASSE", "id": "safety", "label": "STANDARD PASS", "detail": "Stake restored (%s)!" % min_s.format_money(), "color": Color("#4FE3FF")})

	# Career trophy counters
	var trig_zids: Array = []
	for tr in triggers:
		if str(tr.get("source", "")) == "ZODIAC":
			trig_zids.append(str(tr.get("id", "")))
	for z_idx in range(zodiacs.size()):
		if _is_slot_disabled(z_idx): continue
		var z_id: String = str(zodiacs[z_idx]["id"])
		if z_id in ["horus", "shani", "bastet", "ra"]:
			trig_zids.append(z_id)
	var std_venue_id := "" if is_major_passe() else str(GameData.get_standard_venue(current_passe).get("id", ""))
	SaveManager.on_roll_resolved({
		"outcome": outcome, "wager": wager, "payout": payout, "total_mult": total_mult,
		"win_streak": win_streak, "p1": p1, "p2": p2, "p_sum": p_sum, "d_sum": d_sum,
		"is_doubles": is_doubles, "was_all_in": was_all_in,
		"capricorn_bonus": capricorn_bonus, "venue_id": std_venue_id,
		"triggered_zodiac_ids": trig_zids,
	})

	_check_wealth_trophies()
	var just_hit_nan := balance.is_nan_flag and not nan_reached_prompted
	if balance.is_nan_flag:
		ever_reached_nan = true
	if just_hit_nan:
		nan_reached_prompted = true

	var game_over_outcome := ""
	var trigger_shop_now := false
	var passe_cleared := false

	if passe_phase == "STANDARD":
		if standard_bets_done >= standard_bets_target:
			shop_pending = true
			trigger_shop_now = true
	elif passe_phase == "MAJOR":
		if major_earned.gte(major_quota) or balance.is_true_infinity():
			passe_cleared = true
			SaveManager.on_boss_defeated(active_boss_id, current_passe, craps_idx, major_bets_done, zodiacs.size(), faith_unlocked)
			# Geb (Egyptian, Common): On Boss defeat, creates or upgrades a Tablet (per copy, 3x levels w/ Ivy)!
			var geb_insts := _get_active_zodiac_instances("geb", is_doubles)
			if not geb_insts.is_empty():
				var tids: Array = []
				for t in GameData.TABLETS:
					if not t.get("is_upgrade_all", false): tids.append(str(t["id"]))
				for gi in geb_insts:
					var g_lv := maxi(1, int(round(float(gi["ivy_mult"]))))
					if not tablets.is_empty() and (tablets.size() >= get_max_tablet_slots() or _rng_dice.randf() < 0.5):
						var rt: Dictionary = tablets[_rng_dice.randi_range(0, tablets.size() - 1)]
						_level_up_tablet_global(str(rt["id"]), g_lv)
					elif not tids.is_empty():
						add_or_upgrade_tablet(str(tids[_rng_dice.randi_range(0, tids.size() - 1)]), g_lv)

			if current_passe == GameData.TOTAL_PASSES and not endless_mode:
				if not is_seeded_run:
					var owned_z: Array = []
					for z in zodiacs: owned_z.append(z["id"])
					var owned_t: Array = []
					for t in tablets: owned_t.append(t["id"])
					SaveManager.record_pass10_victory(starter_die_id, craps_id, chaos_mode, owned_z, owned_t, run_sold_any, run_rerolled_any)
				game_over_outcome = "PASS MASTER"
			else:
				current_passe += 1
				_advance_pass_effects()
				_begin_standard_passe()
				venue_changed.emit(get_current_tier_data(), get_current_venue_data(), true)
		elif balance.is_zero():
			# Osiris (Egyptian, Rare): If you fail a Major Boss, refunds 50% (3x w/ Ivy, 2x w/ Ash) & destroys itself!
			var osiris_idx := -1
			for zi in range(zodiacs.size()):
				if str(zodiacs[zi]["id"]) == "osiris" and not _is_slot_disabled(zi):
					osiris_idx = zi; break
			if osiris_idx >= 0:
				var os_ivy := _get_slot_ivy_mult(osiris_idx, is_doubles)
				zodiacs.remove_at(osiris_idx)
				var os_ref := wager.mul_float(0.50 * os_ivy * money_mult).round_to_10()
				balance = BigNum.max_bn(GameData.get_passe_min_stake_bn(current_passe, craps_idx), os_ref)
				triggers.append({"source": "ZODIAC", "id": "osiris", "label": "OSIRIS REVIVE", "detail": "%d%% saved — Osiris shattered!" % int(round(50.0 * os_ivy * money_mult)), "color": Color("#6CE6AC")})
				inventory_changed.emit()
			else:
				game_over_outcome = ("ENDLESS PASS %d" % current_passe) if endless_mode else "BUSTED"

	if not game_over_outcome.is_empty():
		active_run = false
		SaveManager.clear_saved_run()
		var summary := _build_run_summary(game_over_outcome)
		SaveManager.record_run(
			game_over_outcome, balance.format_money(), peak_balance.format_money(),
			str(get_craps_data()["short"]), round_number, str(get_current_venue_data()["dealer"]),
			run_seed, starter_die_id, current_passe, chaos_mode, is_seeded_run
		)
		SaveManager.set_progression_locked(false)
		state_changed.emit()
		run_ended.emit(game_over_outcome, summary)
	else:
		_autosave_run()
		state_changed.emit()

	return {
		"raw_p1": raw_p1, "raw_p2": raw_p2, "raw_d1": raw_d1, "raw_d2": raw_d2,
		"p1": p1, "p2": p2, "d1": d1, "d2": d2, "orion_die": extra_p3, "extra_p4": extra_p4,
		"p_sum": p_sum, "d_sum": d_sum, "wager": wager, "outcome": outcome,
		"total_mult": total_mult, "payout": payout, "triggers": triggers,
		"is_crit": is_crit, "crit_name": crit_name,
		"open_shop": trigger_shop_now and game_over_outcome.is_empty(),
		"passe_cleared": passe_cleared, "game_over": game_over_outcome,
		"was_all_in": was_all_in, "justice_veiled": justice_veil, "nan_reached": just_hit_nan,
	}


func _apply_item_edition_or_rune(ed_id: String, rune_id: String, src_kind: String, src_id: String, wager: BigNum, can_mult: bool, trig_n: int, triggers: Array, add_cash: Callable, mul_mult: Callable, add_mult: Callable, earner_mult: float = 1.0) -> void:
	var eds: Array[String] = []
	if not ed_id.is_empty(): eds.append(ed_id)
	if not rune_id.is_empty():
		var rdef := GameData.get_rune(rune_id)
		if not rdef.is_empty():
			eds.append(str(rdef["edition"]))
	var mm := get_money_output_mult() * earner_mult
	for e in eds:
		match e:
			"bronze":
				var bc := wager.mul_float(0.25 * mm).round_to_10()
				add_cash.call(bc)
				triggers.append({"source": "EDITION", "id": src_id, "label": "BRONZE", "detail": "+%s" % bc.format_money(), "color": Color("#CD7F32")})
			"silver":
				var sc := wager.mul_float(0.50 * mm).round_to_10()
				add_cash.call(sc)
				triggers.append({"source": "EDITION", "id": src_id, "label": "SILVER", "detail": "+%s" % sc.format_money(), "color": Color("#D8E2EC")})
			"rune":
				if trig_n > 0 or src_kind == "TABLET":
					var pool_t := tablets if not tablets.is_empty() else GameData.TABLETS.filter(func(x): return not x.get("is_upgrade_all", false))
					if not pool_t.is_empty():
						var r_lv := maxi(1, int(round(earner_mult)))
						var rt: Dictionary = pool_t[_rng_dice.randi_range(0, pool_t.size() - 1)]
						_level_up_tablet_global(str(rt["id"]), r_lv)
						triggers.append({"source": "EDITION", "id": src_id, "label": "RUNE", "detail": "%s +%d LV!" % [str(GameData.get_tablet(str(rt["id"]))["name"]), r_lv], "color": Color("#38BDF8")})
			"prismatic":
				if can_mult and (trig_n > 0 or src_kind == "TABLET") and src_kind != "TABLET":
					var pm := 2.0 * earner_mult
					mul_mult.call(pm)
					triggers.append({"source": "EDITION", "id": src_id, "label": "PRISMATIC", "detail": "%dx MULT!" % int(round(pm)), "color": Color("#4FE3FF")})
			"reverse":
				if not can_mult:
					var rc := wager.mul_float(0.50 * mm).round_to_10()
					add_cash.call(rc)
					triggers.append({"source": "EDITION", "id": src_id, "label": "REVERSE", "detail": "+%s!" % rc.format_money(), "color": Color("#F472B6")})
				elif trig_n == 0:
					var rm := 0.5 * earner_mult
					add_mult.call(rm)
					triggers.append({"source": "EDITION", "id": src_id, "label": "REVERSE", "detail": "+%.1fx!" % rm, "color": Color("#F472B6")})
			"gold":
				if trig_n > 0 or src_kind == "TABLET":
					gold_compound_bonus += 0.5
					var gc := wager.mul_float((1.0 + gold_compound_bonus) * mm).round_to_10()
					add_cash.call(gc)
					triggers.append({"source": "EDITION", "id": src_id, "label": "GOLD", "detail": "+%s!" % gc.format_money(), "color": Color("#FDE047")})


func log_nan_victory() -> bool:
	if not active_run or not balance.is_nan_flag:
		return false
	shop_open = false; shop_pending = false; pending_roll_active = false
	if current_passe <= GameData.TOTAL_PASSES and not endless_mode and not is_seeded_run:
		var owned_z: Array = []
		for z in zodiacs: owned_z.append(z["id"])
		var owned_t: Array = []
		for t in tablets: owned_t.append(t["id"])
		SaveManager.record_pass10_victory(starter_die_id, craps_id, chaos_mode, owned_z, owned_t, run_sold_any, run_rerolled_any)
	active_run = false
	SaveManager.clear_saved_run()
	var out_str := "BEYOND INFINITY (NaN)"
	var summary := _build_run_summary(out_str)
	SaveManager.record_run(
		out_str, balance.format_money(), peak_balance.format_money(),
		str(get_craps_data()["short"]), round_number, str(get_current_venue_data()["dealer"]),
		run_seed, starter_die_id, current_passe, chaos_mode, is_seeded_run
	)
	SaveManager.set_progression_locked(false)
	state_changed.emit()
	run_ended.emit(out_str, summary)
	return true


func _check_wealth_trophies() -> void:
	if balance.gt(peak_balance):
		peak_balance = balance.clone()
	if balance.is_nan_flag:
		ever_reached_nan = true
	SaveManager.check_bankroll_trophies(balance)


func _destroy_random_lowest_rarity_zodiac() -> String:
	if zodiacs.is_empty(): return ""
	var min_tier := 99
	for z in zodiacs:
		var t := GameData.get_rarity_tier(str(GameData.get_zodiac(str(z["id"])).get("rarity", "COMMON")))
		if t < min_tier: min_tier = t
	var victims: Array = []
	for i in range(zodiacs.size()):
		var t := GameData.get_rarity_tier(str(GameData.get_zodiac(str(zodiacs[i]["id"])).get("rarity", "COMMON")))
		if t == min_tier: victims.append(i)
	if victims.is_empty(): return ""
	var pick_idx: int = int(victims[_rng_dice.randi_range(0, victims.size() - 1)])
	var zid: String = str(zodiacs[pick_idx]["id"])
	if bool(zodiacs[pick_idx].get("leased", false)) and active_loan != null and str(active_loan["zodiac_id"]) == zid:
		active_loan = null
	zodiacs.remove_at(pick_idx)
	inventory_changed.emit()
	return str(GameData.get_zodiac(zid).get("name", zid.to_upper()))


func _build_run_summary(outcome: String) -> Dictionary:
	return {
		"outcome": outcome, "seed": run_seed, "starter_die": starter_die_id,
		"craps_id": craps_id, "craps_name": str(get_craps_data()["name"]), "chaos_mode": chaos_mode,
		"final_balance": balance.format_money(), "peak_balance": peak_balance.format_money(),
		"rounds": round_number, "hands_won": hands_won, "hands_lost": hands_lost, "hands_pushed": hands_pushed,
		"max_win_streak": max_win_streak, "passe": current_passe, "endless_mode": endless_mode,
		"venue": str(get_current_venue_data()["dealer"]), "seeded": is_seeded_run,
	}


# ==============================================================================
# 10-SHOP ENGINE (6 Zodiac + 1 Nordic Rune + 1 Tablet + 2 Variety; Vedic lowest!)
# ==============================================================================

func _pick_deterministic_shopkeeper() -> String:
	var total_w := 0
	var keys := GameData.SHOPKEEPERS.keys()
	for k in keys:
		total_w += int(GameData.SHOPKEEPERS[k].get("shop_weight", 10))
	var chosen := "ducky"
	for _try in range(4):
		var r := _rng_shop.randi_range(1, maxi(1, total_w))
		var acc := 0
		for k in keys:
			acc += int(GameData.SHOPKEEPERS[k].get("shop_weight", 10))
			if r <= acc:
				chosen = str(k); break
		if last_shopkeepers.size() < 2 or last_shopkeepers[-1] != chosen or last_shopkeepers[-2] != chosen:
			break
	last_shopkeepers.append(chosen)
	if last_shopkeepers.size() > 6: last_shopkeepers.pop_front()
	return chosen


func _pick_weighted_from_pool(pool: Array, tier_weights: Dictionary = GameData.RARITY_WEIGHTS) -> Dictionary:
	var by_tier: Dictionary = {}
	for item in pool:
		var rar := str(item.get("rarity", "COMMON"))
		if not by_tier.has(rar): by_tier[rar] = []
		(by_tier[rar] as Array).append(item)
	var total_w := 0
	var tier_keys: Array = []
	for rar in by_tier.keys():
		var w := int(tier_weights.get(rar, 0))
		if w > 0:
			total_w += w; tier_keys.append(rar)
	if total_w <= 0:
		return pool[_rng_shop.randi_range(0, pool.size() - 1)]
	var r := _rng_shop.randi_range(1, total_w)
	var acc := 0
	var chosen_tier: String = str(tier_keys[-1])
	for rar in tier_keys:
		acc += int(tier_weights.get(rar, 0))
		if r <= acc:
			chosen_tier = str(rar); break
	var bucket: Array = by_tier[chosen_tier]
	return bucket[_rng_shop.randi_range(0, bucket.size() - 1)]


func _pick_weighted_zodiac(pool: Array, tier_weights: Dictionary = GameData.RARITY_WEIGHTS) -> Dictionary:
	# Filter out locked Exotics cleanly!
	var unlocked_pool: Array = []
	for z in pool:
		if SaveManager.is_exotic_unlocked(str(z["id"])):
			unlocked_pool.append(z)
	if unlocked_pool.is_empty():
		unlocked_pool = pool
	return _pick_weighted_from_pool(unlocked_pool, tier_weights)


func _pick_variety_category() -> String:
	var total := 0
	for c in GameData.VARIETY_CATEGORY_WEIGHTS.keys():
		total += int(GameData.VARIETY_CATEGORY_WEIGHTS[c])
	var r := _rng_shop.randi_range(1, maxi(1, total))
	var acc := 0
	for c in GameData.VARIETY_CATEGORY_WEIGHTS.keys():
		acc += int(GameData.VARIETY_CATEGORY_WEIGHTS[c])
		if r <= acc: return str(c)
	return "WESTERN"


func _roll_item_edition(is_tablet: bool = false) -> String:
	# Glass Craps (idx>=7): 20% chance Shop Zodiacs & Tablets spawn Reverse (REV)!
	if craps_idx >= 7 and _rng_shop.randf() < 0.20:
		return "reverse"
	var spawn_c := get_prob_boost(GameData.EDITION_SPAWN_CHANCE)
	if _rng_shop.randf() >= spawn_c:
		return ""
	var total_w := 0
	var weights: Dictionary = {}
	for eid in GameData.EDITION_ORDER:
		var w := int(GameData.EDITIONS[eid]["weight"])
		if starter_die_id == "pyrite" and eid in ["bronze", "silver", "gold"]:
			w *= 2
		weights[eid] = w
		total_w += w
	var r := _rng_shop.randi_range(1, maxi(1, total_w))
	var acc := 0
	for eid in GameData.EDITION_ORDER:
		acc += int(weights[eid])
		if r <= acc: return eid
	return "bronze"


func _apply_shop_cycle_effects() -> Dictionary:
	var base_rate := get_base_interest_rate() + brass_loss_interest
	var oak_bonus := 0.20 * get_zodiac_earner_weight("oak")
	var rate := minf(get_max_interest_rate() + oak_bonus, base_rate + oak_bonus) * get_money_output_mult()
	if (starter_die_id == "amber" and amber_frozen_slot >= 0) or balance.is_true_infinity():
		last_shop_interest = BigNum.zero()
	else:
		last_shop_interest = balance.mul_float(rate).round_to_10()
		balance = balance.add(last_shop_interest).round_to_10()
		_check_wealth_trophies()
	brass_loss_interest = 0.0

	var amber_thawed := (amber_frozen_slot >= 0)
	amber_frozen_slot = -1; amber_frozen_val = 0

	# Mayan shop-cycle generators: Cib (free Rune) & Caban (+1 random Tablet Lv; copies stack & Ivy 3x!)
	var cib_w := int(round(get_zodiac_earner_weight("cib")))
	for _ci in range(cib_w):
		add_rune_to_pouch(_roll_random_rune_id())
	var caban_insts := _get_active_zodiac_instances("caban")
	if not caban_insts.is_empty():
		var tids := tablets if not tablets.is_empty() else GameData.TABLETS.filter(func(x): return not x.get("is_upgrade_all", false))
		if not tids.is_empty():
			for cbi in caban_insts:
				var ct: Dictionary = tids[_rng_shop.randi_range(0, tids.size() - 1)]
				_level_up_tablet_global(str(ct["id"]), maxi(1, int(round(float(cbi["ivy_mult"])))))

	var dealer_gained := ""
	if starter_die_id == "lead":
		var pool := ["sekhmet", "rooster", "goat", "pig"]
		dealer_gained = str(pool[_rng_shop.randi_range(0, pool.size() - 1)])
		dealer_zodiacs.append(dealer_gained)

	chaos_shop_mult = _rng_shop.randf_range(0.50, 1.50) if (starter_die_id == "chaos" or chaos_mode) else 1.0
	return {"interest": last_shop_interest, "amber_thawed": amber_thawed, "dealer_gained": dealer_gained}


func open_shop(forced_keeper: String = "") -> Dictionary:
	shop_open = true
	shop_pending = false
	passe_phase = "SHOP"
	shop_bought_anything = false
	grahan_free_reroll_used = false
	grahan_free_rerolls_used = 0
	_clear_active_pack()

	var cycle_info := _apply_shop_cycle_effects()
	if not forced_keeper.is_empty() and GameData.SHOPKEEPERS.has(forced_keeper):
		current_shop_keeper = forced_keeper
		last_shopkeepers.append(forced_keeper)
	else:
		current_shop_keeper = _pick_deterministic_shopkeeper()

	shop_bankroll_ref = BigNum.from_sci(1.0, 998) if balance.is_true_infinity() else BigNum.max_bn(BigNum.from_int(5000), balance.clone())
	shop_reroll_count = 0
	# Amber Craps (idx>=6): shop reroll starts at 0.15x bankroll (up from 0.10x)!
	var base_rr_rate := 0.15 if craps_idx >= 6 else GameData.SHOP_REROLL_BANKROLL_RATE
	var rr_mult := base_rr_rate * get_price_multiplier_float()
	shop_reroll_cost = BigNum.zero() if has_active_zodiac("banshee") else BigNum.max_bn(BigNum.from_int(300), shop_bankroll_ref.mul_float(rr_mult).round_to_10())

	_generate_shop_stock()
	_generate_shop_packs()
	SaveManager.on_shop_event("visit", {"got_interest": last_shop_interest.is_positive()})
	_autosave_run()
	state_changed.emit()

	var keeper: Dictionary = GameData.SHOPKEEPERS[current_shop_keeper]
	var greet_list: Array = keeper["greetings"]
	return {
		"keeper": keeper, "greeting": str(greet_list[_rng_shop.randi_range(0, greet_list.size() - 1)]),
		"stock": current_shop_stock, "packs": current_shop_packs,
		"debt_intercept": active_loan != null, "loan": active_loan, "cycle_info": cycle_info,
	}


func get_effective_reroll_cost() -> BigNum:
	if is_ritual_seed(): return BigNum.zero()
	if has_active_zodiac("banshee"): return BigNum.zero()
	if free_rerolls_next_shop > 0: return BigNum.zero()
	if grahan_free_rerolls_used < count_active_zodiac("grahan"): return BigNum.zero()
	var alder_c := count_active_zodiac("alder")
	if alder_c > 0:
		if not shop_bought_anything: return BigNum.zero()
		return shop_reroll_cost.mul_float(pow(0.50, float(mini(alder_c, 4)))).round_to_10()
	return shop_reroll_cost


func _generate_shop_stock() -> void:
	current_shop_stock.clear()
	var keeper: Dictionary = GameData.SHOPKEEPERS[current_shop_keeper]
	var stype: String = str(keeper["stock_type"])

	if stype == "TABLET":
		var pool: Array = GameData.TABLETS.duplicate()
		_seeded_shuffle(pool, _rng_shop)
		for t in pool:
			if t.get("is_upgrade_all", false) and tablets.is_empty(): continue
			var ted := "" if t.get("is_upgrade_all", false) else _roll_item_edition(true)
			current_shop_stock.append({
				"type": "TABLET", "id": t["id"], "edition": ted,
				"price": get_item_scaled_price_bn(int(t["base_price"]), "", true),
				"lease_price": BigNum.zero(), "sold": false, "locked": false,
			})
			if current_shop_stock.size() >= 3: break
	elif stype == "RUNE":
		var rpool: Array = []
		for r in GameData.NORDIC_RUNES:
			if SaveManager.is_rune_unlocked(str(r["id"])): rpool.append(r)
		for _i in range(mini(3, rpool.size())):
			var r: Dictionary = _pick_weighted_from_pool(rpool, GameData.RARITY_WEIGHTS)
			rpool.erase(r)
			current_shop_stock.append({
				"type": "RUNE", "id": r["id"], "edition": str(r["edition"]),
				"price": get_item_scaled_price_bn(int(r["base_price"]), "RUNE"),
				"lease_price": BigNum.zero(), "sold": false, "locked": false,
			})
	elif stype == "VARIETY":
		# 2 Zodiacs (Vedic strictly lowest weight!) + 1 Rune or Tablet!
		var picked_zids: Array[String] = []
		for _i in range(2):
			var cat := _pick_variety_category()
			var avail: Array = []
			for z in GameData.get_zodiacs_by_category(cat):
				var zid := str(z["id"])
				if not has_zodiac(zid) and not (zid in picked_zids) and SaveManager.is_exotic_unlocked(zid):
					avail.append(z)
			if avail.is_empty(): continue
			var z: Dictionary = _pick_weighted_zodiac(avail)
			picked_zids.append(str(z["id"]))
			var ed := _roll_item_edition(false)
			var full_p := get_item_scaled_price_bn(int(z["base_price"]), str(z["category"]))
			var lease_p := BigNum.zero() if full_p.is_zero() else BigNum.max_bn(BigNum.from_int(30), full_p.mul_float(GameData.LOAN_UPFRONT_RATE).round_to_10())
			current_shop_stock.append({
				"type": "ZODIAC", "id": z["id"], "edition": ed,
				"price": full_p, "lease_price": lease_p, "sold": false, "locked": false,
			})
		# 3rd slot: 50% Nordic Rune, 50% Tablet!
		if _rng_shop.randf() < 0.50:
			var rid := _roll_random_rune_id()
			var rd := GameData.get_rune(rid)
			current_shop_stock.append({
				"type": "RUNE", "id": rid, "edition": str(rd["edition"]),
				"price": get_item_scaled_price_bn(int(rd["base_price"]), "RUNE"),
				"lease_price": BigNum.zero(), "sold": false, "locked": false,
			})
		else:
			var tpool: Array = GameData.TABLETS.filter(func(x): return not x.get("is_upgrade_all", false))
			var t: Dictionary = tpool[_rng_shop.randi_range(0, tpool.size() - 1)]
			current_shop_stock.append({
				"type": "TABLET", "id": t["id"], "edition": _roll_item_edition(true),
				"price": get_item_scaled_price_bn(int(t["base_price"]), "", true),
				"lease_price": BigNum.zero(), "sold": false, "locked": false,
			})
	else:
		# Dedicated Color Zodiac Shop (WESTERN / CHINESE / VEDIC / CELTIC / EGYPTIAN / MAYAN)
		var pool := GameData.get_zodiacs_by_category(stype)
		var available: Array = []
		for z in pool:
			var zid := str(z["id"])
			if not has_zodiac(zid) and SaveManager.is_exotic_unlocked(zid):
				available.append(z)
		for _i in range(mini(3, available.size())):
			var z: Dictionary = _pick_weighted_zodiac(available)
			available.erase(z)
			var ed := _roll_item_edition(false)
			var full_p := get_item_scaled_price_bn(int(z["base_price"]), str(z["category"]))
			var lease_p := BigNum.zero() if full_p.is_zero() else BigNum.max_bn(BigNum.from_int(30), full_p.mul_float(GameData.LOAN_UPFRONT_RATE).round_to_10())
			current_shop_stock.append({
				"type": "ZODIAC", "id": z["id"], "edition": ed,
				"price": full_p, "lease_price": lease_p, "sold": false, "locked": false,
			})

	# Bespoke "<ZODIACNAME>RITUAL" Seeds: Stock exact ritual pieces (+ newly unlocked target Exotic!)
	if is_ritual_seed():
		_populate_ritual_seed_shop_stock()
		return

	# Glass Craps (idx>=7): 1 shop slot starts locked on first entry (unlocked by rerolling!)
	if craps_idx >= 7 and shop_reroll_count == 0 and current_shop_stock.size() >= 3:
		current_shop_stock[2]["locked"] = true


func _make_ritual_zodiac_item(zid: String, forced_ed: String = "", forced_price: BigNum = null) -> Dictionary:
	var z := GameData.get_zodiac(zid)
	var ed := forced_ed if not forced_ed.is_empty() else _roll_item_edition(false)
	var full_p := forced_price.clone() if forced_price != null else get_item_scaled_price_bn(int(z["base_price"]), str(z["category"]))
	var lease_p := BigNum.zero() if full_p.is_zero() else BigNum.max_bn(BigNum.from_int(30), full_p.mul_float(GameData.LOAN_UPFRONT_RATE).round_to_10())
	return {
		"type": "ZODIAC", "id": zid, "edition": ed,
		"price": full_p, "lease_price": lease_p, "sold": false, "locked": false,
	}


func _populate_ritual_seed_shop_stock() -> void:
	var rcfg := get_ritual_seed_config()
	var grp := str(rcfg.get("group", ""))
	var target_exotics: Array = rcfg.get("exotics", [])
	var pieces: Array = rcfg.get("pieces", [])
	var built: Array = []
	var used_zids: Array[String] = []

	# 1. If any target Exotic of this Ritual Seed is ALREADY unlocked (and not equipped), showcase it FREE!
	for ex_id in target_exotics:
		var sx := str(ex_id)
		if SaveManager.is_exotic_unlocked(sx) and not has_zodiac(sx):
			built.append(_make_ritual_zodiac_item(sx, "", BigNum.zero()))
			used_zids.append(sx)
			if built.size() >= 3:
				break

	# 2. Group-specific curated ritual slots!
	if grp == "hunab_ku":
		# Guarantee Shadow Ahau, Shadow Cauac, and Shadow Shin (6-6) Tablet so every Boxcars roll refills Runes!
		for zid in ["ahau", "cauac"]:
			if built.size() < 3 and not has_zodiac(zid) and not (zid in used_zids):
				built.append(_make_ritual_zodiac_item(zid, "shadow"))
				used_zids.append(zid)
		if built.size() < 3 and get_tablet_entry("shin").is_empty():
			var shin_def := GameData.get_tablet("shin")
			built.append({
				"type": "TABLET", "id": "shin", "edition": "shadow",
				"price": get_item_scaled_price_bn(int(shin_def["base_price"]), "", true),
				"lease_price": BigNum.zero(), "sold": false, "locked": false,
			})
		for zid in ["etznab", "ix", "akbal"]:
			if built.size() < 3 and not has_zodiac(zid) and not (zid in used_zids):
				built.append(_make_ritual_zodiac_item(zid, "shadow"))
				used_zids.append(zid)
		while built.size() < 3:
			var rid := _roll_random_rune_id("RARE", "MYTHIC")
			var rd := GameData.get_rune(rid)
			built.append({
				"type": "RUNE", "id": rid, "edition": str(rd["edition"]),
				"price": get_item_scaled_price_bn(int(rd["base_price"]), "RUNE"),
				"lease_price": BigNum.zero(), "sold": false, "locked": false,
			})
	elif grp == "banshee":
		# Stock Celtic pieces; once NaN is reached and Banshee not yet unlocked, offer exact-balance Buyout!
		for pid in pieces:
			var sp := str(pid)
			if built.size() < 2 and not has_zodiac(sp) and not (sp in used_zids):
				built.append(_make_ritual_zodiac_item(sp))
				used_zids.append(sp)
		if ever_reached_nan and not SaveManager.is_exotic_unlocked("banshee") and balance.is_positive() and balance.has_finite_internal():
			var buyout_id := "birch" if not has_zodiac("birch") else ("rowan" if not has_zodiac("rowan") else "willow")
			built.append(_make_ritual_zodiac_item(buyout_id, "", balance.clone()))
		else:
			for pid in pieces:
				var sp := str(pid)
				if built.size() < 3 and not has_zodiac(sp) and not (sp in used_zids):
					built.append(_make_ritual_zodiac_item(sp))
					used_zids.append(sp)
	else:
		# Ophiuchus, Si Ling (Four Symbols), Bhraman, Amun-Ra: cycle unowned ritual pieces cleanly!
		var unowned_pieces: Array[String] = []
		for pid in pieces:
			var sp := str(pid)
			if not has_zodiac(sp) and not (sp in used_zids):
				unowned_pieces.append(sp)
		# Rotate slightly on rerolls so all 4+ pieces are effortlessly reachable
		var rot := (shop_reroll_count * 2) % maxi(1, unowned_pieces.size())
		for k in range(unowned_pieces.size()):
			if built.size() >= 3: break
			var pick_id := unowned_pieces[(k + rot) % unowned_pieces.size()]
			built.append(_make_ritual_zodiac_item(pick_id))
			used_zids.append(pick_id)

	# Pad any remaining slot with original stock items so shops always show 3 crisp cards
	for orig in current_shop_stock:
		if built.size() >= 3: break
		if str(orig.get("type", "")) == "ZODIAC" and str(orig.get("id", "")) in used_zids:
			continue
		orig["locked"] = false
		built.append(orig)
	current_shop_stock = built


func _generate_shop_packs() -> void:
	current_shop_packs.clear()
	var keeper: Dictionary = GameData.SHOPKEEPERS[current_shop_keeper]
	var pack_ids: Array = keeper.get("packs", ["eclipse_vault"])
	if str(get_ritual_seed_config().get("group", "")) == "hunab_ku":
		pack_ids = ["futhark_pouch", "obsidian_codex_pack"]
	for pid in pack_ids:
		var pdef := GameData.get_pack(str(pid))
		if pdef.is_empty(): continue
		var is_tab_pack := (str(pdef.get("pool", "")) == "TABLET")
		current_shop_packs.append({
			"pack_id": str(pid),
			"price": get_item_scaled_price_bn(int(pdef["base_price"]), "", is_tab_pack),
			"opened": false, "discounted": false,
		})
	# Shama (Vedic, Common): discounts 1 random pack by 10%!
	if has_active_zodiac("shama") and not current_shop_packs.is_empty():
		var di := _rng_shop.randi_range(0, current_shop_packs.size() - 1)
		current_shop_packs[di]["price"] = (current_shop_packs[di]["price"] as BigNum).mul_float(0.90).round_to_10()
		current_shop_packs[di]["discounted"] = true


func _spend_shop_cash(cost: BigNum) -> void:
	if cost.is_zero():
		return
	if balance.has_finite_internal():
		balance = BigNum.max_bn(BigNum.zero(), balance.sub(cost).round_to_10())
	# Holly (Celtic, Common): 20% cashback on every spending (stacks with copies & Ivy 3x earner)!
	var holly_w := get_zodiac_earner_weight("holly")
	if holly_w > 0.0:
		var cb := cost.mul_float(0.20 * holly_w * get_money_output_mult()).round_to_10()
		balance = balance.add(cb).round_to_10()
	# Secret Ritual #4 (Banshee Exotic): Reach NaN (>e999), then go bankrupt ($0) inside a Shop!
	if can_unlock_exotic("banshee") and ever_reached_nan and balance.is_zero():
		SaveManager.unlock_exotic("banshee", is_ritual_seed())


func reroll_shop() -> bool:
	if not shop_open or not active_pack_choices.is_empty(): return false
	var eff_cost := get_effective_reroll_cost()
	if eff_cost.is_positive():
		if balance.has_finite_internal() and not ever_reached_nan and balance.lte(eff_cost):
			return false
		if balance.has_finite_internal() and balance.lt(eff_cost):
			return false
		_spend_shop_cash(eff_cost)
	else:
		if free_rerolls_next_shop > 0:
			free_rerolls_next_shop -= 1
		elif grahan_free_rerolls_used < count_active_zodiac("grahan"):
			grahan_free_rerolls_used += 1
			grahan_free_reroll_used = true

	shop_reroll_count += 1
	run_rerolled_any = true
	if not has_active_zodiac("banshee"):
		shop_reroll_cost = shop_reroll_cost.mul_float(GameData.SHOP_REROLL_COMPOUND).round_to_10()
	# Cancer (Western, Rare): +0.25x mult every shop reroll per copy (5x cap before Endless)!
	var cancer_c := count_active_zodiac("cancer")
	if cancer_c > 0:
		var nc := cancer_bonus + 0.25 * float(cancer_c)
		cancer_bonus = nc if is_jokers_uncapped() else minf(GameData.RARE_SCALING_CAP, nc)

	SaveManager.on_shop_event("reroll", {"shop_rerolls": shop_reroll_count})
	_generate_shop_stock()
	_generate_shop_packs()
	_autosave_run()
	state_changed.emit()
	return true


func get_shop_item_status(stock_idx: int, is_lease: bool = false) -> Dictionary:
	if not shop_open or stock_idx < 0 or stock_idx >= current_shop_stock.size():
		return {"can_buy": false, "reason": "INVALID"}
	var item: Dictionary = current_shop_stock[stock_idx]
	if bool(item.get("locked", false)): return {"can_buy": false, "reason": "LOCKED (GLASS)"}
	if bool(item["sold"]): return {"can_buy": false, "reason": "SOLD"}
	var cost: BigNum = item["lease_price"] if is_lease else item["price"]
	var free_zod: bool = (str(item["type"]) == "ZODIAC" and not is_lease and free_zodiacs_next_shop > 0)
	if free_zod or has_active_zodiac("banshee"):
		cost = BigNum.zero()

	if item["type"] == "TABLET":
		if is_lease: return {"can_buy": false, "reason": "NO LEASE"}
		var tdef := GameData.get_tablet(item["id"])
		if tdef.get("is_upgrade_all", false):
			if tablets.is_empty(): return {"can_buy": false, "reason": "NEED TABLET"}
		elif get_tablet_entry(item["id"]).is_empty() and tablets.size() >= get_max_tablet_slots() + (1 if str(item.get("edition", "")) == "shadow" else 0):
			return {"can_buy": false, "reason": "SLOTS FULL"}
	elif item["type"] == "RUNE":
		if is_lease: return {"can_buy": false, "reason": "NO LEASE"}
		var r_shd := has_active_zodiac("hunab_ku")
		if not r_shd and rune_pouch.size() >= get_max_rune_slots():
			return {"can_buy": false, "reason": "POUCH FULL"}
	else:
		if has_zodiac(item["id"]): return {"can_buy": false, "reason": "OWNED"}
		if not can_equip_exotic(item["id"]): return {"can_buy": false, "reason": "MAX 1 EXOTIC"}
		var extra_slot := 1 if (str(item.get("edition", "")) == "shadow" or has_active_zodiac("hunab_ku")) else 0
		if zodiacs.size() >= get_max_zodiac_slots() + extra_slot: return {"can_buy": false, "reason": "SLOTS FULL"}
		if is_lease and active_loan != null: return {"can_buy": false, "reason": "LOAN ACTIVE"}

	if cost.is_positive() and balance.has_finite_internal():
		if balance.lt(cost): return {"can_buy": false, "reason": "NEED CASH"}
		if not ever_reached_nan and balance.sub(cost).lt(BigNum.from_int(10)): return {"can_buy": false, "reason": "KEEP $10"}
	return {"can_buy": true, "reason": "", "free": free_zod}


func buy_shop_item(stock_idx: int, is_lease: bool = false) -> Dictionary:
	var st := get_shop_item_status(stock_idx, is_lease)
	if not bool(st["can_buy"]): return {"ok": false, "reason": str(st["reason"])}
	var item: Dictionary = current_shop_stock[stock_idx]
	var used_free_zod := bool(st.get("free", false))
	var cost: BigNum = BigNum.zero() if (used_free_zod or has_active_zodiac("banshee")) else (item["lease_price"] if is_lease else item["price"])
	if used_free_zod:
		free_zodiacs_next_shop = maxi(0, free_zodiacs_next_shop - 1)
	_spend_shop_cash(cost)
	shop_bought_anything = true

	if item["type"] == "TABLET":
		var ted := "shadow" if has_active_zodiac("hunab_ku") else str(item.get("edition", ""))
		add_or_upgrade_tablet(item["id"], 1, ted, false, true)
	elif item["type"] == "RUNE":
		add_rune_to_pouch(item["id"], has_active_zodiac("hunab_ku"), false)
	else:
		add_zodiac(item["id"], is_lease, str(item.get("edition", "")), false, item["price"], true)
		if is_lease:
			var full_p: BigNum = item["price"]
			active_loan = {
				"zodiac_id": item["id"], "full_price": full_p.clone(),
				"extend_fee": BigNum.max_bn(BigNum.from_int(30), full_p.mul_float(GameData.LOAN_EXTEND_RATE).round_to_10()),
				"buyout_price": BigNum.max_bn(BigNum.from_int(50), full_p.mul_float(GameData.LOAN_BUYOUT_RATE).round_to_10()),
			}
	item["sold"] = true
	SaveManager.on_shop_event("buy")
	if is_lease:
		SaveManager.on_shop_event("lease")
	_autosave_run()
	state_changed.emit()
	return {"ok": true, "reason": ""}


# ==============================================================================
# SEALED BOOSTER PACKS & PACK OPENER
# ==============================================================================

func get_pack_status(pack_idx: int) -> Dictionary:
	if not shop_open or pack_idx < 0 or pack_idx >= current_shop_packs.size():
		return {"can_buy": false, "reason": "INVALID"}
	var pk: Dictionary = current_shop_packs[pack_idx]
	if bool(pk["opened"]): return {"can_buy": false, "reason": "OPENED"}
	var cost: BigNum = BigNum.zero() if has_active_zodiac("banshee") else pk["price"]
	if cost.is_positive() and balance.has_finite_internal():
		if balance.lt(cost): return {"can_buy": false, "reason": "NEED CASH"}
		if not ever_reached_nan and balance.sub(cost).lt(BigNum.from_int(10)): return {"can_buy": false, "reason": "KEEP $10"}
	return {"can_buy": true, "reason": ""}


func buy_and_open_pack(pack_idx: int) -> Dictionary:
	var st := get_pack_status(pack_idx)
	if not bool(st["can_buy"]): return {"ok": false, "reason": str(st["reason"])}
	var pk: Dictionary = current_shop_packs[pack_idx]
	var pid: String = pk["pack_id"]
	var pdef := GameData.get_pack(pid)
	_spend_shop_cash(BigNum.zero() if has_active_zodiac("banshee") else pk["price"])
	shop_bought_anything = true
	pk["opened"] = true
	active_pack_id = pid
	active_pack_picks_left = int(pdef["pick_count"])
	active_pack_choices = _roll_pack_choices(pdef)
	SaveManager.on_shop_event("pack", {"pack_id": pid})
	_autosave_run()
	state_changed.emit()
	return {"ok": true, "pack_id": pid, "choices": active_pack_choices, "picks_left": active_pack_picks_left}


func _roll_pack_choices(pdef: Dictionary) -> Array:
	var pool_kind: String = str(pdef["pool"])
	var reveal_n: int = int(pdef["reveal_count"])
	var bonus_lvls: int = int(pdef.get("owned_bonus_levels", 1))
	var out: Array = []

	var is_eclipse_vault: bool = (str(pdef.get("id", "")) == "eclipse_vault")
	var base_w: Dictionary = GameData.ECLIPSE_VAULT_RARITY_WEIGHTS.duplicate() if is_eclipse_vault else GameData.RARITY_WEIGHTS.duplicate()
	if has_active_zodiac("chuen"):
		# Chuen boosts pack luck weight toward higher rarities!
		base_w["RARE"] = int(base_w.get("RARE", 300)) * 2
		base_w["MYTHIC"] = int(base_w.get("MYTHIC", 45)) * 2
		base_w["EXOTIC"] = int(base_w.get("EXOTIC", 5)) * 2

	if pool_kind == "TABLET":
		var pool: Array = GameData.TABLETS.duplicate()
		_seeded_shuffle(pool, _rng_shop)
		for t in pool:
			if t.get("is_upgrade_all", false) and tablets.is_empty(): continue
			out.append({"type": "TABLET", "id": t["id"], "edition": "" if t.get("is_upgrade_all", false) else _roll_item_edition(true), "claimed": false, "bonus_levels": bonus_lvls})
			if out.size() >= reveal_n: break
	elif pool_kind == "RUNE":
		var rpool: Array = []
		for r in GameData.NORDIC_RUNES:
			if SaveManager.is_rune_unlocked(str(r["id"])): rpool.append(r)
		for _i in range(mini(reveal_n, rpool.size())):
			var r: Dictionary = _pick_weighted_from_pool(rpool, base_w)
			rpool.erase(r)
			out.append({"type": "RUNE", "id": r["id"], "edition": str(r["edition"]), "claimed": false, "bonus_levels": 1})
	elif pool_kind in GameData.ZODIAC_CATEGORIES:
		var avail: Array = []
		for z in GameData.get_zodiacs_by_category(pool_kind):
			var zid := str(z["id"])
			if not has_zodiac(zid) and SaveManager.is_exotic_unlocked(zid): avail.append(z)
		for _i in range(mini(reveal_n, avail.size())):
			var z: Dictionary = _pick_weighted_zodiac(avail, base_w)
			avail.erase(z)
			out.append({"type": "ZODIAC", "id": z["id"], "edition": _roll_item_edition(false), "claimed": false, "bonus_levels": 1})
	else:
		# MIXED / Eclipse Vault: 2 Zodiacs (Vedic lowest) + 1 Rune + 1 Tablet!
		var picked_z: Array[String] = []
		for _i in range(2):
			var cat := _pick_variety_category()
			var avail: Array = []
			for z in GameData.get_zodiacs_by_category(cat):
				var zid := str(z["id"])
				if not has_zodiac(zid) and not (zid in picked_z) and SaveManager.is_exotic_unlocked(zid): avail.append(z)
			if avail.is_empty(): continue
			var z: Dictionary = _pick_weighted_zodiac(avail, base_w)
			picked_z.append(str(z["id"]))
			out.append({"type": "ZODIAC", "id": z["id"], "edition": _roll_item_edition(false), "claimed": false, "bonus_levels": 1})
		var rid := _roll_random_rune_id()
		out.append({"type": "RUNE", "id": rid, "edition": str(GameData.get_rune(rid).get("edition", "")), "claimed": false, "bonus_levels": 1})
		var tpool: Array = GameData.TABLETS.duplicate()
		_seeded_shuffle(tpool, _rng_shop)
		for t in tpool:
			if t.get("is_upgrade_all", false) and tablets.is_empty(): continue
			out.append({"type": "TABLET", "id": t["id"], "edition": "" if t.get("is_upgrade_all", false) else _roll_item_edition(true), "claimed": false, "bonus_levels": bonus_lvls})
			if out.size() >= reveal_n: break
	return out


func claim_pack_choice(choice_idx: int) -> Dictionary:
	if active_pack_picks_left <= 0 or choice_idx < 0 or choice_idx >= active_pack_choices.size():
		return {"ok": false, "reason": "INVALID CHOICE"}
	var ch: Dictionary = active_pack_choices[choice_idx]
	if bool(ch["claimed"]): return {"ok": false, "reason": "ALREADY CLAIMED"}

	if ch["type"] == "TABLET":
		var tid: String = ch["id"]
		var ted: String = str(ch.get("edition", ""))
		var tdef := GameData.get_tablet(tid)
		if tdef.get("is_upgrade_all", false):
			if tablets.is_empty(): return {"ok": false, "reason": "NEED AT LEAST 1 TABLET"}
			add_or_upgrade_tablet(tid, 1)
		else:
			var owned := not get_tablet_entry(tid).is_empty()
			if not owned and tablets.size() >= get_max_tablet_slots() + (1 if ted == "shadow" else 0):
				return {"ok": false, "reason": "TABLET SLOTS FULL — SELL ONE IN LEFT DOCK!"}
			add_or_upgrade_tablet(tid, int(ch["bonus_levels"]) if owned else 1, ted, false, true)
	elif ch["type"] == "RUNE":
		if not has_active_zodiac("hunab_ku") and rune_pouch.size() >= get_max_rune_slots():
			return {"ok": false, "reason": "RUNE POUCH FULL — USE OR SELL ONE!"}
		add_rune_to_pouch(str(ch["id"]), has_active_zodiac("hunab_ku"), false)
	else:
		var zid: String = ch["id"]
		var ed: String = str(ch.get("edition", ""))
		if has_zodiac(zid): return {"ok": false, "reason": "ALREADY OWNED"}
		if not can_equip_exotic(zid): return {"ok": false, "reason": "MAX 1 EXOTIC EQUIPPED"}
		var extra_slot := 1 if (ed == "shadow" or has_active_zodiac("hunab_ku")) else 0
		if zodiacs.size() >= get_max_zodiac_slots() + extra_slot:
			return {"ok": false, "reason": "ZODIAC SLOTS FULL — SELL ONE IN RIGHT DOCK!"}
		add_zodiac(zid, false, ed, false, null, true)

	ch["claimed"] = true
	active_pack_picks_left -= 1
	var done := (active_pack_picks_left <= 0)
	if done: _clear_active_pack()
	_autosave_run()
	state_changed.emit()
	return {"ok": true, "done": done, "picks_left": active_pack_picks_left}


func skip_pack_choices() -> void:
	_clear_active_pack()
	state_changed.emit()

func _clear_active_pack() -> void:
	active_pack_id = ""; active_pack_choices.clear(); active_pack_picks_left = 0


func close_shop() -> void:
	# Hunab Ku (Mayan Exotic): end of every shop creates Shadow copy of 1 held Rune & 1 owned Tablet per copy (3x w/ Ivy)!
	var hk_copies := int(round(get_zodiac_earner_weight("hunab_ku")))
	if hk_copies > 0:
		var base_runes := rune_pouch.duplicate(true)
		var base_tablets := tablets.duplicate(true)
		for _hi in range(mini(hk_copies, 6)):
			if not base_runes.is_empty():
				var cr: Dictionary = base_runes[_rng_shop.randi_range(0, base_runes.size() - 1)]
				add_rune_to_pouch(str(cr["id"]), true, true)
			if not base_tablets.is_empty():
				var ct: Dictionary = base_tablets[_rng_shop.randi_range(0, base_tablets.size() - 1)]
				tablets.append({
					"id": str(ct["id"]), "pair": (ct["pair"] as Array).duplicate(),
					"level": int(ct["level"]), "edition": "shadow", "rune": "",
				})
				inventory_changed.emit()
	_clear_active_pack()
	shop_open = false
	_begin_major_passe()


# ==============================================================================
# DEBT COLLECTOR ACTIONS
# ==============================================================================

func debt_return() -> bool:
	if active_loan == null: return false
	var zid: String = active_loan["zodiac_id"]
	for i in range(zodiacs.size()):
		if zodiacs[i]["id"] == zid and bool(zodiacs[i].get("leased", false)):
			zodiacs.remove_at(i); break
	active_loan = null
	_autosave_run(); inventory_changed.emit(); state_changed.emit()
	return true

func debt_extend() -> bool:
	if active_loan == null: return false
	var fee: BigNum = BigNum.zero() if has_active_zodiac("banshee") else active_loan["extend_fee"]
	if fee.is_positive() and balance.has_finite_internal() and balance.lte(fee): return false
	_spend_shop_cash(fee)
	SaveManager.on_shop_event("extend")
	_autosave_run(); state_changed.emit()
	return true

func debt_buyout() -> bool:
	if active_loan == null: return false
	var cost: BigNum = BigNum.zero() if has_active_zodiac("banshee") else active_loan["buyout_price"]
	if cost.is_positive() and balance.has_finite_internal() and balance.lte(cost): return false
	var zid: String = active_loan["zodiac_id"]
	_spend_shop_cash(cost)
	for z in zodiacs:
		if z["id"] == zid and bool(z.get("leased", false)): z["leased"] = false; break
	active_loan = null
	SaveManager.on_shop_event("buyout")
	_autosave_run(); inventory_changed.emit(); state_changed.emit()
	return true
