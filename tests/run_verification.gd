extends Node

# ==============================================================================
# BOXCARS 1.0.0 — Comprehensive Headless Verification Suite
# ==============================================================================

var _passed := 0
var _failed := 0


func _check(cond: bool, msg: String) -> void:
	if cond: _passed += 1
	else: _failed += 1; printerr("[FAIL] ", msg)


func _approx(a: float, b: float, eps: float = 0.01) -> bool:
	return absf(a - b) <= eps


func _ready() -> void:
	print("=== BOXCARS 1.0.0 VERIFICATION SUITE ===")
	_test_bignum_and_nan()
	_test_art_and_registries()
	_test_craps_escalator_and_die_unlocks()
	_test_six_systems_and_bosses()
	_test_exotics_locked_and_rituals()
	_test_save_and_continue_run()
	_test_stickers_and_prestige()
	_test_seeded_boss_pause_profile()
	_test_mobile_port()
	_test_adaptive_theme_music()
	_test_full_ui_scene()
	print("=== SUMMARY: %d PASSED, %d FAILED ===" % [_passed, _failed])
	get_tree().quit(0 if _failed == 0 else 1)


func _test_bignum_and_nan() -> void:
	var a := BigNum.from_int(10000)
	_check(a.format_money() == "$10,000", "BigNum formats $10,000")
	var b := BigNum.from_sci(2.5, 42)
	_check(b.format_money() == "$2.50e42", "BigNum formats scientific $2.50e42 (got %s)" % b.format_money())
	var hi := BigNum.from_sci(9.99, 999)
	_check(not hi.is_nan_flag and hi.format_money() == "$9.99e999", "BigNum supports up to $9.99e999")

	# 1.0.0b2 Hidden Internal Exponent up to e32767 while displaying "NaN" above e999!
	var over := hi.mul_float(10.0)
	_check(over.is_nan_flag and over.format_money() == "NaN", "BigNum exceeding e999 displays NaN")
	_check(over.has_finite_internal() and not over.is_true_infinity() and over.e == 1000, "Post-NaN BigNum retains finite hidden exponent e1000 (got e=%d)" % over.e)
	var drained := over.sub(over.clone())
	_check(drained.is_zero() and not drained.is_nan_flag, "Subtracting hidden internal post-NaN value cleanly drops to $0")
	var big_int := BigNum.from_sci(3.5, 15000)
	_check(big_int.is_nan_flag and big_int.has_finite_internal() and big_int.e == 15000, "Hidden internal exponent tracks cleanly up to e15000")
	var true_inf := BigNum.from_sci(2.0, 32768)
	_check(true_inf.is_nan_flag and true_inf.is_true_infinity() and not true_inf.has_finite_internal(), "Beyond e32767 caps cleanly at true infinity")

	var c := BigNum.from_sci(1.5, 500).mul(BigNum.from_sci(2.0, 499))
	_check(not c.is_nan_flag and c.e == 999 and _approx(c.m, 3.0), "BigNum 1.5e500 * 2e499 = 3.00e999")
	var rt := BigNum.from_dict(big_int.to_dict())
	_check(rt.is_nan_flag and rt.e == 15000 and _approx(rt.m, 3.5), "BigNum JSON dict round-trip preserves hidden e15000")
	var mid_lin := BigNum.lerp_bn(BigNum.from_int(10000), BigNum.from_int(20000), 0.5)
	_check(mid_lin.to_int_clamped() == 15000, "BigNum.lerp_bn linear midpoint exact ($15,000)")
	var mid_sci := BigNum.lerp_bn(BigNum.from_sci(1.0, 12), BigNum.from_sci(1.0, 18), 0.5)
	_check(mid_sci.e == 15 and _approx(mid_sci.m, 1.0, 0.05), "BigNum.lerp_bn scientific log-space midpoint e12->e18 = e15")
	_check(BigNum.format_mult(12500.0) == "12.5Kx" and BigNum.format_mult(2.5e12) == "2.50e12x", "BigNum.format_mult handles huge uncapped multipliers")

	# Nearest-10 rounding checks
	_check(BigNum.from_int(264).round_to_10().to_int_clamped() == 260, "round_to_10: 264 -> 260")
	_check(BigNum.from_int(265).round_to_10().to_int_clamped() == 270, "round_to_10: 265 -> 270")
	_check(BigNum.from_int(1234).format_money() == "$1,230" and BigNum.from_int(1235).format_money() == "$1,240", "format_money rounds <100K values to nearest 10")
	_check(BigNum.from_int(99996).format_money() == "$100.0K", "format_money rounds $99,996 cleanly to $100.0K")

	GameState.start_new_run("ivory_craps", "R10-TEST", "ivory")
	GameState.balance = BigNum.from_int(1150)
	var half_b := GameState.bet_half()
	_check(half_b.to_int_clamped() == 580 and GameState.balance.to_int_clamped() == 570, "bet_half on $1,150 rounds to $580 / $570")
	GameState.clear_bet()
	GameState.balance = BigNum.from_int(10000)
	GameState.open_shop("ducky")
	for item in GameState.current_shop_stock:
		var p_i: int = (item["price"] as BigNum).to_int_clamped()
		var lp_i: int = (item["lease_price"] as BigNum).to_int_clamped()
		_check(p_i % 10 == 0 and lp_i % 10 == 0, "Shop price (%d) & lease price (%d) are multiples of 10" % [p_i, lp_i])
	GameState.reroll_shop()
	GameState.reroll_shop()
	_check(GameState.shop_reroll_cost.to_int_clamped() == 2480, "Compounding reroll $1,650 * 1.5 rounds to $2,480 (got %d)" % GameState.shop_reroll_cost.to_int_clamped())
	GameState.close_shop()

	GameState.start_new_run("ivory_craps", "R10-PAY", "ivory")
	GameState.add_or_upgrade_tablet("resh", 1) # Pair 5-6 +0.5x -> 2.5x
	GameState.add_bet(150)
	var r10 := GameState.resolve_roll([5, 6, 1, 2])
	_check((r10["payout"] as BigNum).to_int_clamped() == 380 and GameState.balance.to_int_clamped() % 10 == 0, "Payout $150 * 2.5x = $375 rounds to $380")


func _test_art_and_registries() -> void:
	_check(GameData.VERSION == "1.0.0", "Version is officially 1.0.0 (got %s)" % GameData.VERSION)
	_check(GameData.CRAPS_STAKES.size() == 10, "10 Material Craps defined")
	_check(GameData.STARTER_DICE.size() == 15, "15 Starter Dice defined")
	_check(GameData.BOSSES.size() == 21, "21 Major Pass Bosses defined")
	_check(GameData.STANDARD_VENUES.size() == 49, "49 unique Standard Venues defined")
	_check(GameData.ZODIACS.size() == 90, "EXACTLY 90 Zodiacs defined (81 base + 9 Exotics, got %d)" % GameData.ZODIACS.size())
	_check(GameData.NORDIC_RUNES.size() == 24, "EXACTLY 24 Nordic Runes defined (got %d)" % GameData.NORDIC_RUNES.size())
	_check(GameData.SHOPKEEPERS.size() == 10, "EXACTLY 10 Shopkeepers defined (got %d)" % GameData.SHOPKEEPERS.size())
	_check(GameData.PACKS.size() == 10, "EXACTLY 10 Booster Packs defined (got %d)" % GameData.PACKS.size())
	_check(GameData.EDITIONS.size() == 8 and not GameData.get_edition("astral").is_empty(), "8 Editions defined with Astral replacing Eternal")
	_check(GameData.get_zodiac("orion").is_empty(), "Orion standalone Ultra removed cleanly")

	# Verify exact system counts (12W + 12C + 12V + 13Ce + 12E + 20M = 81 base; + 9 Exotics = 90)
	var ex_cnt := 0
	var base_by_cat := {}
	for z in GameData.ZODIACS:
		if GameData.is_exotic_zodiac(str(z["id"])): ex_cnt += 1
		else:
			var c := str(z["category"])
			base_by_cat[c] = int(base_by_cat.get(c, 0)) + 1
	_check(ex_cnt == 9, "9 Secret Exotics registered (got %d)" % ex_cnt)
	_check(int(base_by_cat.get("WESTERN", 0)) == 12 and int(base_by_cat.get("CHINESE", 0)) == 12 and int(base_by_cat.get("VEDIC", 0)) == 12 and int(base_by_cat.get("CELTIC", 0)) == 13 and int(base_by_cat.get("EGYPTIAN", 0)) == 12 and int(base_by_cat.get("MAYAN", 0)) == 20, "Exact 6-system counts: 12W/12C/12V/13Ce/12E/20M")

	# All 49 Pit Bosses + 10 Shopkeepers + Debt Collector + 21 Bosses + 15 Dice + 90 Stamps + 24 Runes + 10 Packs!
	var all_pit_ok := true
	for v in GameData.STANDARD_VENUES:
		var ptex := PitBossPortraits.get_pit_boss_texture(str(v["emblem"]), v["base"], v["accent"], v["neon"])
		if ptex == null or ptex.get_width() != 28 or ptex.get_height() != 28: all_pit_ok = false
	_check(all_pit_ok, "All 49 Pit Boss 28x28 portraits render cleanly")

	var all_shop_ok := true
	for kid in GameData.SHOPKEEPERS.keys():
		var ktex := PitBossPortraits.get_shopkeeper_texture(str(kid))
		if ktex == null or ktex.get_width() != 28 or ktex.get_height() != 28: all_shop_ok = false
	var dc_tex := PitBossPortraits.get_shopkeeper_texture("debt_collector")
	_check(all_shop_ok and dc_tex != null and dc_tex.get_width() == 28, "All 10 Shopkeepers + Debt Collector 28x28 portraits render cleanly")

	var all_packs_ok := true
	for pid in GameData.PACKS.keys():
		var pt := PixelSprites.get_pack_texture(str(pid))
		if pt == null or pt.get_width() != 24 or pt.get_height() != 24: all_packs_ok = false
	_check(all_packs_ok, "All 10 Booster Pack 24x24 sprites render cleanly")

	var all_boss_ok := true
	for b in GameData.BOSSES:
		var tex := BossPortraits.get_boss_texture(str(b["id"]))
		if tex == null or tex.get_width() != 28 or tex.get_height() != 28: all_boss_ok = false
	_check(all_boss_ok, "All 21 Boss 28x28 portraits render cleanly")

	var all_dice_ok := true
	for d in GameData.STARTER_DICE:
		var dt := StarterDiceArt.get_die_texture(6, str(d["id"]))
		if dt == null or dt.get_width() != 32 or dt.get_height() != 32: all_dice_ok = false
	_check(all_dice_ok, "All 15 Starter Dice 32x32 sprites render cleanly")

	var all_stamps_ok := true
	for z in GameData.ZODIACS:
		var zt := ZodiacStamps.get_stamp_texture(str(z["id"]), "")
		if zt == null or zt.get_width() != 64 or zt.get_height() != 32: all_stamps_ok = false
	_check(all_stamps_ok, "All 90 Zodiac 64x32 pixel stamps (all 6 worlds + Exotics) render cleanly")

	var all_runes_ok := true
	for r in GameData.NORDIC_RUNES:
		var rt := NordicRuneArt.get_rune_texture(str(r["id"]))
		if rt == null or rt.get_width() != 32 or rt.get_height() != 32: all_runes_ok = false
	_check(all_runes_ok, "All 24 Elder Futhark Nordic Rune 32x32 square stone sprites render cleanly")

	var all_tablets_ok := true
	for t in GameData.TABLETS:
		var tt := PixelSprites.get_descriptive_tablet_texture(str(t["id"]), UITheme.BRASS_HI, UITheme.BRASS)
		if tt == null or tt.get_width() != 32 or tt.get_height() != 32: all_tablets_ok = false
	_check(all_tablets_ok, "All 22 Phoenician Tablet 32x32 square stone sprites render cleanly")

	# Trophy integrity check (unique IDs, unique names, valid tiers including RUNE, sequential 1..N)
	var seen_ids := {}; var seen_names := {}; var all_tr_ok := true
	for i in range(GameData.TROPHIES.size()):
		var tr: Dictionary = GameData.TROPHIES[i]
		var tid := str(tr.get("id", "")); var tnm := str(tr.get("name", ""))
		if tid.is_empty() or tnm.is_empty() or not (str(tr.get("tier", "")) in TrophyCatalog.TIER_ORDER) or int(tr.get("num", 0)) != i + 1:
			all_tr_ok = false
		seen_ids[tid] = true; seen_names[tnm] = true
	_check(all_tr_ok and seen_ids.size() == GameData.TROPHIES.size() and seen_names.size() == GameData.TROPHIES.size(), "All %d Trophies have 100%% unique IDs, unique names, valid tiers & sequential numbering" % GameData.TROPHIES.size())


func _test_craps_escalator_and_die_unlocks() -> void:
	SaveManager.reset_all_progress()
	_check(SaveManager.is_die_unlocked("ivory"), "Ivory Die unlocked by default")
	_check(not SaveManager.is_die_unlocked("terracotta"), "Terracotta Die locked initially")
	_check(SaveManager.is_craps_unlocked("ivory_craps") and not SaveManager.is_craps_unlocked("terracotta_craps"), "Ivory Craps unlocked, Terracotta Craps locked initially")

	# 1.0.0b2 Exact Material Chain: Terracotta Die requires beating Terracotta Craps WITH Ivory Die!
	SaveManager.record_pass10_victory("ivory", "ivory_craps", false, ["aries"], ["aleph"])
	_check(SaveManager.is_craps_unlocked("terracotta_craps") and not SaveManager.is_die_unlocked("terracotta"), "Ivory Craps unlocks Terracotta Craps (not Terracotta Die)")
	SaveManager.record_pass10_victory("bone", "terracotta_craps", false, [], [])
	_check(not SaveManager.is_die_unlocked("terracotta"), "Wrong die on Terracotta Craps does NOT unlock Terracotta Die")
	SaveManager.record_pass10_victory("ivory", "terracotta_craps", false, ["aries"], ["aleph"])
	_check(SaveManager.is_die_unlocked("terracotta") and SaveManager.is_craps_unlocked("bone_craps"), "Terracotta Craps with Ivory Die unlocks Terracotta Die + Bone Craps!")
	SaveManager.record_pass10_victory("terracotta", "bone_craps", false, [], [])
	_check(SaveManager.is_die_unlocked("bone"), "Bone Craps with Terracotta Die unlocks Bone Die!")

	# Special Dice 11-15: Chrono unlocks ONLY when Quartz Die clears Amber Craps+ (idx >= 6)
	SaveManager.record_pass10_victory("quartz", "jade_craps", false, [], [])
	_check(not SaveManager.is_die_unlocked("chrono"), "Chrono locked if Quartz only beat Jade Craps")
	SaveManager.record_pass10_victory("quartz", "amber_craps", false, [], [])
	_check(SaveManager.is_die_unlocked("chrono"), "Chrono unlocked after Quartz Die cleared Amber Craps!")

	# Cumulative Redesigned Craps Stakes
	GameState.start_new_run("terracotta_craps", "ESC-1", "ivory")
	_check(GameState.get_max_tablet_slots() == 3, "Terracotta Craps: -1 Tablet slot (3 base)")
	GameState.start_new_run("brass_craps", "ESC-2", "ivory")
	_check(GameState.balance.to_int_clamped() == 5000 and _approx(GameState.get_base_interest_rate(), 0.05) and _approx(GameState.get_max_interest_rate(), 0.25), "Brass Craps: $5K start, 5%-25% interest")
	GameState.start_new_run("jade_craps", "ESC-3", "ivory")
	_check(_approx(GameState.get_dealer_bias_chance(), 0.15), "Jade Craps: 15% Dealer bias")
	GameState.start_new_run("quartz_craps", "ESC-4", "ivory")
	_check(GameState.get_max_rune_slots() == 2, "Quartz Craps: -1 Rune Pouch slot (2 base)")
	GameState.start_new_run("glass_craps", "ESC-5", "ivory")
	GameState.open_shop("ptolemy")
	_check(GameState.current_shop_stock.size() >= 3 and bool(GameState.current_shop_stock[2].get("locked", false)), "Glass Craps: 3rd shop slot starts locked on entry")
	GameState.reroll_shop()
	_check(not bool(GameState.current_shop_stock[2].get("locked", false)), "Glass Craps: rerolling unseals locked slot")
	GameState.close_shop()
	GameState.start_new_run("obsidian_craps", "ESC-6", "ivory")
	_check(GameState.get_max_tablet_slots() == 3 and GameState.get_max_rune_slots() == 2 and GameState.get_max_zodiac_slots() == 4, "Obsidian Craps keeps all cumulative slot limits (3T / 2R / 4Z)")
	_check(_approx(GameState.get_dealer_bias_chance(), 0.25), "Obsidian Craps: 25% Dealer bias")
	GameState.current_passe = 10
	GameState._begin_major_passe()
	_check(not GameState.active_boss_id.is_empty() and not GameState.active_boss_id_2.is_empty() and GameState.active_boss_id != GameState.active_boss_id_2, "Obsidian Pass 10 activates 2 distinct Boss Blinds simultaneously")


func _test_six_systems_and_bosses() -> void:
	# 1. BLUE (WESTERN): Capricorn 15x cap -> uncaps at Pass 21+, Sagittarius sum<=6 auto-beat 6x, Scorpio +Dealer sum, Taurus consume!
	GameState.start_new_run("ivory_craps", "WEST-1", "ivory")
	GameState.add_zodiac("capricorn")
	for _i in range(20):
		GameState.add_bet(100); GameState.resolve_roll([5, 6, 1, 2])
	_check(_approx(GameState.capricorn_bonus, 15.0, 0.01), "Capricorn caps cleanly at +15.0x through Pass 20 (got %.2f)" % GameState.capricorn_bonus)
	GameState.current_passe = 21
	GameState.add_bet(100); GameState.resolve_roll([5, 6, 1, 2])
	_check(GameState.capricorn_bonus > 20.0, "Capricorn uncaps cleanly at Pass 21+ (got %.2f)" % GameState.capricorn_bonus)

	GameState.start_new_run("ivory_craps", "WEST-2", "ivory")
	GameState.add_zodiac("sagittarius")
	GameState.add_bet(100)
	var sr := GameState.resolve_roll([1, 2, 5, 6]) # Player sum 3 <= 6 beats non-Double Dealer 11 & pays 6x!
	_check(sr["outcome"] == "WIN" and _approx(float(sr["total_mult"]), 6.0), "Sagittarius sum<=6 auto-beats non-Double Dealer and pays 6.0x (got %s %.2fx)" % [sr["outcome"], float(sr["total_mult"])])

	GameState.start_new_run("ivory_craps", "WEST-3", "ivory")
	GameState.add_zodiac("scorpio")
	GameState.add_bet(100)
	var scr := GameState.resolve_roll([5, 6, 4, 5]) # Dealer sum 9 added directly to mult -> 2 + 9 = 11x!
	_check(scr["outcome"] == "WIN" and _approx(float(scr["total_mult"]), 11.0), "Scorpio adds Dealer's entire sum (9) to multiplier -> 11.0x (got %.2fx)" % float(scr["total_mult"]))

	GameState.start_new_run("ivory_craps", "WEST-4", "ivory")
	GameState.add_zodiac("taurus")
	GameState.add_zodiac("virgo")
	var t_uid := int(GameState.zodiacs[0]["uid"])
	var v_uid := int(GameState.zodiacs[1]["uid"])
	var tres := GameState.taurus_consume_zodiac(t_uid, v_uid)
	_check(bool(tres["ok"]) and GameState.zodiacs.size() == 1 and int(GameState.zodiacs[0].get("consumed_count", 0)) == 1, "Taurus consumes another Zodiac for +0.5x permanent scaling")

	# 2. RED (CHINESE): Rat copies 1s & 2s, Goat adds d1 without stealing
	GameState.start_new_run("ivory_craps", "CHN-1", "ivory")
	GameState.add_zodiac("rat")
	GameState.add_bet(100)
	var rr := GameState.resolve_roll([2, 5, 1, 2])
	_check(int(rr["p1"]) == 5 and int(rr["p2"]) == 5, "Rat copies other die onto 2 -> 5-5 Doubles")

	GameState.start_new_run("ivory_craps", "CHN-2", "ivory")
	GameState.add_zodiac("goat")
	GameState.add_bet(100)
	var rg := GameState.resolve_roll([2, 3, 4, 5]) # p=5+4=9, d stays 9 -> PUSH!
	_check(int(rg["p_sum"]) == 9 and int(rg["d_sum"]) == 9 and rg["outcome"] == "PUSH", "Goat adds d1 without taking from Dealer")

	# 3. ORANGE (VEDIC): Surya/Chandra/Guru copy graph, Shani sell-clone, Rahu/Ketu & lowest Vedic shop weight
	GameState.start_new_run("ivory_craps", "VED-1", "ivory")
	GameState.add_zodiac("virgo")   # idx 0 (+2x)
	GameState.add_zodiac("surya")   # idx 1 (copies top -> virgo!)
	GameState.add_zodiac("chandra") # idx 2 (copies bottom -> none unless below)
	GameState.add_zodiac("virgo", false, "", true) # idx 3 (+2x) -> now chandra at idx 2 copies bottom VIRGO!
	_check(GameState.get_mirror_target_name(1) == "VIRGO" and GameState.get_mirror_target_name(2) == "VIRGO", "Surya (top) & Chandra (bottom) live mirror badges resolve to VIRGO")
	GameState.add_bet(100)
	var vr := GameState.resolve_roll([5, 6, 1, 2]) # Base 2 + 2 (idx0) + 2 (Surya) + 2 (Chandra) + 2 (idx3) = 10x!
	_check(_approx(float(vr["total_mult"]), 10.0), "Vedic Surya + Chandra copy Virgo cleanly (+8x -> 10.0x, got %.2fx)" % float(vr["total_mult"]))

	# Shani sell-clone after 3 bets
	GameState.start_new_run("ivory_craps", "VED-2", "ivory")
	GameState.add_zodiac("virgo")
	GameState.add_zodiac("shani")
	GameState.zodiacs[1]["bets_seen"] = 3
	var s_res := GameState.sell_zodiac_by_uid(int(GameState.zodiacs[1]["uid"]))
	_check(bool(s_res["ok"]) and str(s_res.get("cloned", "")) == "VIRGO" and GameState.zodiacs.size() == 2, "Shani sells after 3 bets to clone owned VIRGO")

	# Vedic lowest variety drop weight check!
	var v_cnt := 0; var w_cnt := 0
	for _i in range(600):
		var c := GameState._pick_variety_category()
		if c == "VEDIC": v_cnt += 1
		elif c == "WESTERN": w_cnt += 1
	_check(v_cnt < w_cnt, "Vedic strictly has lower Variety appearance weight (%d) than Western (%d)" % [v_cnt, w_cnt])

	# 4. GREEN (CELTIC): Ivy 3x adjacent amplification & Ash 2x money output!
	GameState.start_new_run("ivory_craps", "CEL-1", "ivory")
	GameState.add_zodiac("virgo") # idx 0 (+2x)
	GameState.add_zodiac("ivy")   # idx 1 (triples idx 0 and idx 2!)
	GameState.add_zodiac("virgo", false, "", true) # idx 2 (+2x)
	GameState.add_bet(100)
	var ir := GameState.resolve_roll([5, 6, 1, 2]) # Base 2 + 3*2 + 3*2 = 14x!
	_check(_approx(float(ir["total_mult"]), 14.0), "Ivy triples output of Zodiacs above & below it (2 + 6 + 6 = 14.0x, got %.2fx)" % float(ir["total_mult"]))

	GameState.start_new_run("ivory_craps", "CEL-2", "ivory")
	GameState.add_zodiac("ash")
	_check(_approx(GameState.get_money_output_mult(), 2.0), "Ash doubles all money-generating output (2.0x)")

	# 4b. 6-ARCHETYPE COPIES & IVY 3x EARNER (Actions, Streak, Direct, Passive/Refunds, Generators, Copier Cycles)!
	# Ivy is a 3x EARNER (not a 3x action trigger): Pig + Ivy rerolls ONCE, NOT 3 times!
	GameState.start_new_run("ivory_craps", "COPY-PIG-IVY", "ivory")
	GameState.add_zodiac("pig")
	GameState.add_zodiac("ivy")
	GameState.add_bet(100)
	var piv := GameState.resolve_roll([1, 1, 6, 6])
	var pig_trigs_ivy := 0
	for tr in piv["triggers"]:
		if str(tr.get("label", "")) == "PIG": pig_trigs_ivy += 1
	_check(pig_trigs_ivy == 1, "Ivy does NOT re-trigger Pig action 3x (expected 1 Pig trigger, got %d)" % pig_trigs_ivy)

	# Conditional Action Copy: Pig + Surya rerolls a 2nd time ONLY if still losing!
	GameState.start_new_run("ivory_craps", "COPY-PIG-SURYA", "ivory")
	GameState.add_zodiac("pig")
	GameState.add_zodiac("surya")
	GameState.add_bet(100)
	var psu := GameState.resolve_roll([1, 1, 6, 6]) # sum 2 vs 12 -> even after 1st reroll (min d_sum=7), still losing -> Surya rerolls again!
	var pig_trigs_surya := 0
	for tr in psu["triggers"]:
		if str(tr.get("label", "")) == "PIG": pig_trigs_surya += 1
	_check(pig_trigs_surya == 2, "Surya copying Pig conditionally rerolls a 2nd time while still losing (got %d triggers)" % pig_trigs_surya)

	# Per-copy one-shot charges: Mut + Surya turns 2 separate losses in the same Pass into Wins!
	GameState.start_new_run("ivory_craps", "COPY-MUT", "ivory")
	GameState.add_zodiac("mut")
	GameState.add_zodiac("surya")
	GameState.add_bet(100); var m1 := GameState.resolve_roll([1, 2, 5, 6])
	GameState.add_bet(100); var m2 := GameState.resolve_roll([1, 2, 5, 6])
	GameState.add_bet(100); var m3 := GameState.resolve_roll([1, 2, 5, 6])
	_check(m1["outcome"] == "WIN" and m2["outcome"] == "WIN" and m3["outcome"] == "LOSS", "Mut + Surya gives 2 Pass charges (Loss #1 WIN, Loss #2 WIN, Loss #3 LOSS)")

	# Wager-savers tripled by Ivy (3x earner) & stacked by Surya!
	GameState.start_new_run("ivory_craps", "IVY-ROWAN", "ivory")
	GameState.add_zodiac("rowan") # 50% refund
	GameState.add_zodiac("ivy")   # 3x earner -> 150% refund!
	GameState.add_bet(1000)
	var rir := GameState.resolve_roll([1, 2, 5, 6])
	_check(rir["outcome"] == "LOSS" and (rir["payout"] as BigNum).to_int_clamped() == 1500, "Rowan (50%%) next to Ivy (3x earner) refunds 150%% ($1,500, got %s)" % (rir["payout"] as BigNum).format_money())

	GameState.start_new_run("ivory_craps", "SURYA-ROWAN", "ivory")
	GameState.add_zodiac("rowan")
	GameState.add_zodiac("surya") # 2 copies -> 100% refund!
	GameState.add_bet(1000)
	var rsr := GameState.resolve_roll([1, 2, 5, 6])
	_check(rsr["outcome"] == "LOSS" and (rsr["payout"] as BigNum).to_int_clamped() == 1000, "Rowan + Surya stacks to 100%% refund ($1,000, got %s)" % (rsr["payout"] as BigNum).format_money())

	GameState.start_new_run("ivory_craps", "IVY-ISIS", "ivory")
	GameState.add_zodiac("isis") # 100% refund + streak save (1 charge)
	GameState.add_zodiac("ivy")  # 3x earner -> 300% refund, STILL 1 charge!
	GameState.add_bet(1000)
	var iir1 := GameState.resolve_roll([1, 2, 5, 6])
	GameState.add_bet(1000)
	var iir2 := GameState.resolve_roll([1, 2, 5, 6])
	_check((iir1["payout"] as BigNum).to_int_clamped() == 3000 and (iir2["payout"] as BigNum).to_int_clamped() == 0, "Isis + Ivy refunds 300%% ($3,000) on 1st loss and stays 1 charge (2nd loss = $0)")

	# Streak Earner: Capricorn + Surya advances scaling TWICE & pays twice; Capricorn + Ivy advances ONCE & triples output!
	GameState.start_new_run("ivory_craps", "CAP-SURYA", "ivory")
	GameState.add_zodiac("capricorn")
	GameState.add_zodiac("surya")
	GameState.add_bet(100)
	var cs_r := GameState.resolve_roll([5, 6, 1, 2])
	_check(_approx(GameState.capricorn_bonus, 2.85) and float(cs_r["total_mult"]) > 9.0, "Capricorn + Surya advances scaling twice (0->1.0->2.85, got %.2f) & double-pays (%.2fx)" % [GameState.capricorn_bonus, float(cs_r["total_mult"])])

	GameState.start_new_run("ivory_craps", "CAP-IVY", "ivory")
	GameState.add_zodiac("capricorn")
	GameState.add_zodiac("ivy")
	GameState.add_bet(100)
	var ci_r := GameState.resolve_roll([5, 6, 1, 2])
	_check(_approx(GameState.capricorn_bonus, 1.0) and float(ci_r["total_mult"]) > 7.0, "Capricorn + Ivy advances scaling ONCE (1.0, got %.2f) & triples earned output (%.2fx)" % [GameState.capricorn_bonus, float(ci_r["total_mult"])])

	# Taurus + Surya copies fed consumed_count cleanly!
	GameState.start_new_run("ivory_craps", "TAURUS-SURYA", "ivory")
	GameState.add_zodiac("taurus")
	GameState.zodiacs[0]["consumed_count"] = 2 # x2.0
	GameState.add_zodiac("surya")              # copies Taurus -> x2.0 again => 2 * 4 = 8.0x!
	GameState.add_bet(100)
	var ts_r := GameState.resolve_roll([5, 6, 1, 2])
	_check(_approx(float(ts_r["total_mult"]), 8.0), "Surya copying fed Taurus applies x2.0 twice (2 * 2 * 2 = 8.0x, got %.2fx)" % float(ts_r["total_mult"]))

	# Copier cycle safety: Surya (slot 0) <-> Chandra (slot 1) never infinite-loops!
	GameState.start_new_run("ivory_craps", "CYCLE-SAFE", "ivory")
	GameState.add_zodiac("surya")
	GameState.add_zodiac("chandra")
	_check(GameState._get_slot_effective_abilities(0, false).is_empty() and GameState._get_slot_effective_abilities(1, false).is_empty(), "Surya <-> Chandra copier cycle terminates safely with empty abilities")

	# 5. YELLOW (EGYPTIAN): Horus forecast, Thoth exact peek, Anubis push=win, Bastet 25% quota, Amun 3x streak carry, Ra disables boss!
	GameState.start_new_run("ivory_craps", "EGY-1", "ivory")
	GameState.add_zodiac("horus")
	GameState.next_dealer_roll = [2, 3]
	_check(GameState.get_horus_forecast()["code"] == "LOW", "Horus forecasts 2-3 as LOW")
	GameState.next_dealer_roll = [3, 4]
	_check(GameState.get_horus_forecast()["code"] == "LUCKY", "Horus forecasts sum 7 as LUCKY")
	GameState.add_zodiac("thoth")
	var peek := GameState.use_thoth_peek()
	_check(peek == [3, 4] and GameState.get_exact_dealer_preview() == [3, 4], "Thoth reveals exact next Dealer dice [3, 4]")

	GameState.start_new_run("ivory_craps", "EGY-2", "ivory")
	GameState.add_zodiac("anubis")
	GameState.add_bet(100)
	var ar := GameState.resolve_roll([3, 4, 3, 4]) # Tie -> Anubis turns Push into WIN!
	_check(ar["outcome"] == "WIN", "Anubis converts Pushes into Wins")

	GameState.start_new_run("ivory_craps", "EGY-3", "ivory")
	GameState.add_zodiac("bastet")
	GameState.add_zodiac("ra")
	GameState.upcoming_boss_id = "despair"
	GameState._begin_major_passe()
	_check(GameState.is_boss_blind_disabled() and not GameState.has_active_boss("despair"), "Ra disables active Boss blind effect")
	_check(GameState.major_quota.to_int_clamped() <= 2000, "Bastet reduces Boss quota to 25%% (got %s)" % GameState.major_quota.format_money())

	GameState.start_new_run("ivory_craps", "EGY-4", "ivory")
	GameState.add_zodiac("amun")
	GameState.win_streak = 4
	GameState._reset_pass_trackers()
	_check(GameState.win_streak == 4, "Amun preserves win streak across Passes (only resets on loss)")

	# Nordic Rune Rarity Odds (1/4 Common, 1/2 Rare, 1/1 Mythic & Exotic — doubled by Chuen!)
	GameState.start_new_run("ivory_craps", "MAY-ODDS", "ivory")
	_check(_approx(GameState.get_rune_apply_chance("COMMON"), 0.25) and _approx(GameState.get_rune_apply_chance("RARE"), 0.50) and _approx(GameState.get_rune_apply_chance("MYTHIC"), 1.0) and _approx(GameState.get_rune_apply_chance("EXOTIC"), 1.0), "Rune base odds exact: Common 25%% (1/4), Rare 50%% (1/2), Mythic 100%%, Exotic 100%%")
	GameState.add_zodiac("chuen")
	_check(_approx(GameState.get_rune_apply_chance("COMMON"), 0.50) and _approx(GameState.get_rune_apply_chance("RARE"), 1.0), "Chuen doubles Rune odds: Common 25%%->50%%, Rare 50%%->100%%")

	# Use all 3 Nordic Rune Aettir (random target, direct Edition grant with NO 'rune' clutter, miss still consumes!)
	GameState.start_new_run("ivory_craps", "MAY-1", "ivory")
	GameState.add_zodiac("akbal") # +1 Rune slot -> 4
	GameState.add_zodiac("manik") # +1 Tablet slot -> 5
	GameState.add_zodiac("kan")   # +2 Lv per upgrade
	GameState.add_zodiac("chuen") # 2x probs capped 100%
	GameState.add_zodiac("men")   # 2x Rune charges
	_check(GameState.get_max_rune_slots() == 4 and GameState.get_max_tablet_slots() == 5, "Akbal +1 Rune slot & Manik +1 Tablet slot")
	_check(_approx(GameState.get_prob_boost(0.60), 1.0), "Chuen doubles probabilities and caps cleanly at 100%% (got %.2f)" % GameState.get_prob_boost(0.60))
	GameState.add_or_upgrade_tablet("aleph", 1)
	_check(int(GameState.get_tablet_entry("aleph")["level"]) == 2, "Kan upgrades Tablets twice (+2 Lv)")

	GameState.add_rune_to_pouch("fehu")    # 1st Aett ZODIAC (Bronze, Common -> 50% w/ Chuen)
	GameState.add_rune_to_pouch("hagalaz") # 2nd Aett TABLET (Bronze, Common -> 50% w/ Chuen)
	GameState.add_rune_to_pouch("tiwaz")   # 3rd Aett DICE (Bronze, Common -> 50% w/ Chuen)
	var f_res := GameState.use_rune_from_pouch(0, -1, 0.10) # Guaranteed hit on RANDOM Zodiac!
	var f_tidx := int(f_res.get("target_idx", -1))
	_check(bool(f_res["ok"]) and bool(f_res["applied"]) and f_tidx >= 0 and str(GameState.zodiacs[f_tidx]["edition"]) == "bronze" and str(GameState.zodiacs[f_tidx]["rune"]) == "", "1st Aett Fehu grants Bronze Edition directly onto a random Zodiac with NO 'rune' label clutter")
	var h_res := GameState.use_rune_from_pouch(0, -1, 0.10)
	_check(bool(h_res["ok"]) and bool(h_res["applied"]) and str(GameState.tablets[0]["edition"]) == "bronze" and str(GameState.tablets[0]["rune"]) == "", "2nd Aett Hagalaz grants Bronze Edition directly onto a random Tablet with NO 'rune' label clutter")
	var t_res := GameState.use_rune_from_pouch(0, -1, 0.10)
	_check(bool(t_res["ok"]) and bool(t_res["applied"]) and GameState.active_dice_runes.size() == 1 and int(GameState.active_dice_runes[0]["charges"]) == 6, "3rd Aett Tiwaz applies to Dice Pool with Men doubling 3 -> 6 charges!")

	# Missed Common Rune still consumes & does NOT alter target Edition, while firing Mayan on-consume synergies!
	GameState.start_new_run("ivory_craps", "MAY-MISS", "ivory")
	GameState.add_zodiac("ahau")
	GameState.add_zodiac("ivy") # Triples Ahau's tablet upgrades (+3 Lv!)
	GameState.add_rune_to_pouch("fehu") # Common 25% -> force_roll 0.90 misses!
	var miss_r := GameState.use_rune_from_pouch(0, -1, 0.90)
	_check(bool(miss_r["ok"]) and not bool(miss_r["applied"]) and GameState.rune_pouch.is_empty() and str(GameState.zodiacs[0]["edition"]) == "" and int(GameState.global_tablet_levels.get("aleph", 0)) == 3, "Missed Common Rune consumes cleanly without granting Edition & still triggers Ahau + Ivy (+3 Lv)")

	# Random target distribution check (does NOT always pick slot #0!)
	GameState.start_new_run("ivory_craps", "MAY-RAND", "ivory")
	GameState.add_zodiac("virgo")
	GameState.add_zodiac("aries")
	GameState.add_zodiac("pisces")
	var hit_non_zero := false
	for _ri in range(12):
		GameState.add_rune_to_pouch("sowilo") # Mythic 100% Gold
		var rr_pick := GameState.use_rune_from_pouch(0, -1)
		if int(rr_pick.get("target_idx", 0)) > 0:
			hit_non_zero = true
	_check(hit_non_zero, "Nordic Runes target random Zodiacs instead of always slot #0")

	# Etznab: Rare -> 2 Commons, Common -> does NOT split!
	GameState.start_new_run("ivory_craps", "MAY-2", "ivory")
	GameState.add_zodiac("etznab")
	GameState.add_rune_to_pouch("tiwaz") # COMMON
	GameState.use_rune_from_pouch(0, -1, 0.10)
	_check(GameState.rune_pouch.is_empty(), "Etznab does NOT compound/split on Common Runes")
	GameState.add_rune_to_pouch("mannaz") # RARE
	GameState.use_rune_from_pouch(0, -1, 0.10)
	_check(GameState.rune_pouch.size() == 2, "Etznab splits consumed Rare Rune into 2 Common Runes (got %d)" % GameState.rune_pouch.size())

	# 7. REDESIGNED BOSSES: Despair 25% drain & Push=Loss, Pride inverts 10-12, Justice veils Horus, Chastity lock!
	GameState.start_new_run("ivory_craps", "BOSS-1", "ivory")
	GameState.passe_phase = "MAJOR"; GameState.active_boss_id = "despair"; GameState.major_quota = BigNum.from_int(999999)
	GameState.balance = BigNum.from_int(10000)
	GameState.add_bet(1000)
	var dr := GameState.resolve_roll([3, 4, 3, 4]) # Tie becomes LOSS under Despair, then 25% of $9,000 = $2,250 drained -> $6,750!
	_check(dr["outcome"] == "LOSS" and GameState.balance.to_int_clamped() == 6750, "Despair makes Pushes lose and drains 25%% bankroll ($9,000 -> $6,750, got %d)" % GameState.balance.to_int_clamped())

	GameState.start_new_run("ivory_craps", "BOSS-2", "ivory")
	GameState.passe_phase = "MAJOR"; GameState.active_boss_id = "pride"; GameState.major_quota = BigNum.from_int(999999)
	GameState.add_bet(100)
	var pr := GameState.resolve_roll([5, 6, 3, 4]) # Sum 11 inverted (5->2, 6->1 => sorted 1-2, sum 3 < 7 -> LOSS!)
	_check(int(pr["p1"]) == 1 and int(pr["p2"]) == 2 and pr["outcome"] == "LOSS", "Pride inverts Player totals 10-12 (5-6 -> 1-2)")


func _test_exotics_locked_and_rituals() -> void:
	SaveManager.reset_all_progress()
	# 1. All 9 Exotics & 3 Shadow Runes start LOCKED!
	for ex_id in GameData.EXOTIC_IDS:
		_check(not SaveManager.is_exotic_unlocked(ex_id), "Exotic '%s' starts LOCKED on fresh save" % ex_id)
	for sh_r in ["othala", "thurisaz", "wunjo"]:
		_check(not SaveManager.is_rune_unlocked(sh_r), "Shadow Rune '%s' starts LOCKED on fresh save" % sh_r)

	# Hidden odds & no % exposed in pack descriptions
	_check(int(GameData.RARITY_WEIGHTS["COMMON"]) == 650 and int(GameData.RARITY_WEIGHTS["RARE"]) == 300 and int(GameData.RARITY_WEIGHTS["MYTHIC"]) == 45 and int(GameData.RARITY_WEIGHTS["EXOTIC"]) == 5, "Hidden tier weights exact: 65% / 30% / 4.5% / 0.5%")
	for pid in GameData.PACKS.keys():
		_check(not str(GameData.PACKS[pid]["desc"]).contains("%"), "Pack '%s' hides percentage odds" % pid)

	# 2. Max-1-Exotic Rule + Chinese 4-Symbols Simultaneous Exception + Huanglong 4th Die!
	GameState.start_new_run("ivory_craps", "EX-RULE", "ivory")
	_check(GameState.add_zodiac("ophiuchus"), "Can equip 1st Exotic (Ophiuchus)")
	_check(not GameState.can_equip_exotic("bhraman") and not GameState.add_zodiac("bhraman"), "Max-1-Exotic rule blocks equipping Bhraman alongside Ophiuchus")

	GameState.start_new_run("ivory_craps", "EX-HUANG", "ivory")
	_check(GameState.add_zodiac("azure_dragon") and GameState.add_zodiac("vermilion_bird") and GameState.add_zodiac("white_tiger") and GameState.add_zodiac("black_tortoise"), "All 4 Chinese Four Symbols can be held simultaneously!")
	_check(GameState.has_huanglong_exodia() and GameState.has_extra_die_p3(), "Holding all 4 Chinese Exotics awakens HUANGLONG (4th Player Die!)")
	GameState.add_bet(100)
	var hr := GameState.resolve_roll([2, 3, 5, 6])
	_check(int(hr["orion_die"]) >= 4 and int(hr["extra_p4"]) >= 4 and int(hr["d1"]) <= 3 and int(hr["d2"]) <= 3, "Four Symbols + Huanglong roll p3 & p4 (all >=4 via Vermilion Bird) & flip Dealer <=3 (White Tiger)!")

	# 2b. Live gameplay verification of Ophiuchus, Bhraman, Banshee, Amun-Ra & Hunab Ku!
	# Ophiuchus: +2x compounding win streak on consecutive wins!
	GameState.start_new_run("ivory_craps", "EX-OPH", "ivory")
	GameState.add_zodiac("ophiuchus")
	GameState.add_bet(100); var o1 := GameState.resolve_roll([5, 6, 1, 2])
	GameState.add_bet(100); var o2 := GameState.resolve_roll([5, 6, 1, 2])
	GameState.add_bet(100); var o3 := GameState.resolve_roll([5, 6, 1, 2])
	_check(float(o3["total_mult"]) > float(o2["total_mult"]) and float(o2["total_mult"]) > float(o1["total_mult"]), "Ophiuchus compounds uncapped win streak each consecutive win (%.1fx -> %.1fx -> %.1fx)" % [float(o1["total_mult"]), float(o2["total_mult"]), float(o3["total_mult"])])

	# Bhraman: copies ALL other equipped Zodiacs across every slot simultaneously!
	GameState.start_new_run("ivory_craps", "EX-BRAH", "ivory")
	GameState.add_zodiac("virgo")   # +2x
	GameState.add_zodiac("scorpio") # +d_sum
	GameState.add_zodiac("bhraman") # copies BOTH virgo & scorpio!
	GameState.add_bet(100)
	var br := GameState.resolve_roll([5, 6, 3, 4]) # base 2 + 2*(2 + 7) = 20x!
	_check(_approx(float(br["total_mult"]), 20.0), "Bhraman copies ALL other equipped Zodiacs simultaneously (2 + 2*(2+7) = 20.0x, got %.2fx)" % float(br["total_mult"]))

	# Banshee: everything in Shop is FREE!
	GameState.start_new_run("ivory_craps", "EX-BAN", "ivory")
	GameState.add_zodiac("banshee")
	GameState.open_shop("ptolemy")
	_check(GameState.get_effective_reroll_cost().is_zero(), "Banshee makes Shop rerolls FREE")
	var bal_before := GameState.balance.clone()
	GameState.buy_shop_item(0, false)
	_check(GameState.balance.cmp(bal_before) == 0, "Banshee makes Shop purchases FREE ($0 spent)")
	GameState.close_shop()

	# Amun-Ra: never lose (losses become Pushes without resetting streak), disables Boss, exact Dealer preview, -2 Dealer sum!
	GameState.start_new_run("ivory_craps", "EX-AMRA", "ivory")
	GameState.add_zodiac("amun_ra")
	GameState.win_streak = 5
	GameState.upcoming_boss_id = "despair"
	GameState._begin_major_passe()
	_check(GameState.is_boss_blind_disabled() and GameState.get_exact_dealer_preview().size() == 2, "Amun-Ra disables Boss blinds and reveals exact next Dealer dice")
	GameState.add_bet(100)
	var amr := GameState.resolve_roll([1, 2, 5, 6]) # Player 3 vs Dealer 11-2=9 -> Loss converted to Push, streak stays 5!
	_check(amr["outcome"] == "PUSH" and GameState.win_streak == 5 and int(amr["d_sum"]) == 9, "Amun-Ra turns Loss into Push, keeps streak=5, and subtracts 2 from Dealer sum")

	# Hunab Ku: clones Shadow Rune + Shadow Tablet on shop close, and auto-Shadows bought items!
	GameState.start_new_run("ivory_craps", "EX-HKU", "ivory")
	GameState.add_zodiac("hunab_ku")
	GameState.add_or_upgrade_tablet("aleph", 1)
	GameState.add_rune_to_pouch("fehu")
	GameState.open_shop("ptolemy")
	GameState.close_shop()
	_check(GameState.rune_pouch.size() >= 2 and bool(GameState.rune_pouch[1].get("shadow", false)), "Hunab Ku clones Shadow copy of held Nordic Rune at Shop end")

	# 3. Seeded run blocks Exotic unlocks!
	SaveManager.reset_all_progress()
	GameState.start_new_run("ivory_craps", "SEEDED-EX", "ivory", false, true)
	GameState.add_zodiac("dragon"); GameState.add_zodiac("tiger"); GameState.add_zodiac("rooster"); GameState.add_zodiac("snake")
	_check(not SaveManager.is_exotic_unlocked("azure_dragon"), "Seeded run blocks Four Symbols Exotic unlock!")

	# 4. Unseeded Secret Rituals unlock all 9 Exotics & 3 Shadow Runes!
	SaveManager.reset_all_progress()
	# Ritual 1: Ophiuchus (Scorpio + Sagittarius + 15x Capricorn destroyed via Taurus)
	GameState.start_new_run("ivory_craps", "RIT-1", "ivory")
	GameState.add_zodiac("scorpio"); GameState.add_zodiac("sagittarius"); GameState.add_zodiac("capricorn"); GameState.add_zodiac("taurus")
	GameState.capricorn_bonus = 15.0
	GameState.taurus_consume_zodiac(int(GameState.zodiacs[3]["uid"]), int(GameState.zodiacs[2]["uid"]))
	_check(SaveManager.is_exotic_unlocked("ophiuchus"), "Secret Ritual #1 unlocked Ophiuchus!")

	# Ritual 2: Chinese Four Symbols (Dragon + Tiger + Rooster + Snake)
	GameState.start_new_run("ivory_craps", "RIT-2", "ivory")
	GameState.add_zodiac("dragon"); GameState.add_zodiac("tiger"); GameState.add_zodiac("rooster"); GameState.add_zodiac("snake")
	_check(SaveManager.is_exotic_unlocked("azure_dragon") and SaveManager.is_exotic_unlocked("vermilion_bird") and SaveManager.is_exotic_unlocked("white_tiger") and SaveManager.is_exotic_unlocked("black_tortoise"), "Secret Ritual #2 unlocked all 4 Chinese Exotics!")

	# Ritual 3: Bhraman (Rahu loaded with 3 Rare Vedic + Ketu, sell Rahu)
	GameState.start_new_run("ivory_craps", "RIT-3", "ivory")
	GameState.add_zodiac("rahu"); GameState.add_zodiac("ketu")
	GameState.zodiacs[0]["stored"] = ["mangala", "budha", "shukra"]
	GameState.sell_zodiac_by_uid(int(GameState.zodiacs[0]["uid"]))
	_check(SaveManager.is_exotic_unlocked("bhraman"), "Secret Ritual #3 unlocked Bhraman!")

	# Ritual 4: Banshee (Reach NaN >e999, then bankrupt to $0 inside a Shop!)
	GameState.start_new_run("ivory_craps", "RIT-4", "ivory")
	GameState.balance = BigNum.from_sci(9.99, 999)
	GameState.add_bet(BigNum.from_sci(5.0, 999))
	GameState.resolve_roll([5, 6, 1, 2]) # Breaks e999 -> ever_reached_nan = true!
	_check(GameState.ever_reached_nan and GameState.balance.is_nan_flag, "Reached NaN (>e999) with finite hidden internal count")
	GameState._spend_shop_cash(GameState.balance.clone())
	_check(GameState.balance.is_zero() and SaveManager.is_exotic_unlocked("banshee"), "Secret Ritual #4 unlocked Banshee by bankrupting post-NaN in shop!")

	# Ritual 5: Amun-Ra (Amun + Ra + Sekhmet + Thoth vs Major Boss, win All-In!)
	GameState.start_new_run("ivory_craps", "RIT-5", "ivory")
	GameState.add_zodiac("amun"); GameState.add_zodiac("ra"); GameState.add_zodiac("sekhmet"); GameState.add_zodiac("thoth")
	GameState._begin_major_passe()
	GameState.add_bet(-1) # All-In!
	GameState.resolve_roll([5, 6, 1, 2])
	_check(SaveManager.is_exotic_unlocked("amun_ra"), "Secret Ritual #5 unlocked Amun-Ra!")

	# Ritual 6: Hunab Ku (Ahau + Cauac + 3 Shadow items + 10 Runes consumed in 1 Pass!)
	GameState.start_new_run("ivory_craps", "RIT-6", "ivory")
	GameState.add_zodiac("ahau", false, "shadow")
	GameState.add_zodiac("cauac", false, "shadow")
	GameState.add_or_upgrade_tablet("aleph", 1, "shadow")
	GameState.runes_consumed_this_pass = 9
	GameState.add_rune_to_pouch("tiwaz")
	GameState.use_rune_from_pouch(0, 0)
	_check(SaveManager.is_exotic_unlocked("hunab_ku"), "Secret Ritual #6 unlocked Hunab Ku!")

	# Ritual 7: Shadow Runes (natural Shadow Zodiac -> Othala, natural Shadow Tablet -> Thurisaz, apply both in 1 run -> Wunjo!)
	GameState.start_new_run("ivory_craps", "RIT-7", "ivory")
	GameState.add_zodiac("virgo", false, "shadow", false, null, true)
	GameState.add_or_upgrade_tablet("aleph", 1, "shadow", false, true)
	_check(SaveManager.is_rune_unlocked("othala") and SaveManager.is_rune_unlocked("thurisaz"), "Natural Shadow Zodiac & Tablet unlocked Othala & Thurisaz!")
	GameState.add_rune_to_pouch("othala")
	GameState.add_rune_to_pouch("thurisaz")
	GameState.use_rune_from_pouch(0, 0)
	GameState.use_rune_from_pouch(0, 0)
	_check(SaveManager.is_rune_unlocked("wunjo"), "Applying both Othala & Thurisaz in one run unlocked Wunjo!")

	# 5. Four Si Ling Corner Numbering (1/4, 2/4, 3/4, 4/4) & Bespoke "<ZODIACNAME>RITUAL" Seeds!
	_check(GameData.get_zodiac("azure_dragon")["bl"] == "1" and GameData.get_zodiac("azure_dragon")["tr"] == "4", "Si Ling #1 Azure Dragon numbered 1 / 4")
	_check(GameData.get_zodiac("vermilion_bird")["bl"] == "2" and GameData.get_zodiac("vermilion_bird")["tr"] == "4", "Si Ling #2 Vermilion Bird numbered 2 / 4")
	_check(GameData.get_zodiac("white_tiger")["bl"] == "3" and GameData.get_zodiac("white_tiger")["tr"] == "4", "Si Ling #3 White Tiger numbered 3 / 4")
	_check(GameData.get_zodiac("black_tortoise")["bl"] == "4" and GameData.get_zodiac("black_tortoise")["tr"] == "4", "Si Ling #4 Black Tortoise numbered 4 / 4")

	# 5a. OPHIUCHUSRITUAL
	SaveManager.reset_all_progress()
	GameState.start_new_run("ivory_craps", "OPHIUCHUSRITUAL", "ivory", false, true)
	_check(GameState.is_ritual_seed() and GameState.can_unlock_exotic("ophiuchus") and not GameState.can_unlock_exotic("bhraman"), "OPHIUCHUSRITUAL enables Ophiuchus unlock ONLY (not unrelated Exotics)")
	GameState.add_bet(100)
	var oph_roll := GameState.resolve_roll([])
	_check(int(oph_roll["raw_p1"]) == 6 and int(oph_roll["raw_p2"]) == 6 and bool(oph_roll["open_shop"]), "OPHIUCHUSRITUAL rolls Boxcars (6-6) and opens Shop after 1 bet")
	GameState.open_shop("mr_west")
	_check(GameState.get_effective_reroll_cost().is_zero(), "Ritual seeds have FREE shop rerolls")
	var oph_shop_ids := [str(GameState.current_shop_stock[0]["id"]), str(GameState.current_shop_stock[1]["id"]), str(GameState.current_shop_stock[2]["id"])]
	_check("capricorn" in oph_shop_ids and "scorpio" in oph_shop_ids and "sagittarius" in oph_shop_ids, "OPHIUCHUSRITUAL Shop 1 stocks Capricorn, Scorpio & Sagittarius (got %s)" % str(oph_shop_ids))
	GameState.buy_shop_item(0, false); GameState.buy_shop_item(1, false); GameState.buy_shop_item(2, false)
	GameState.reroll_shop()
	_check(str(GameState.current_shop_stock[0]["id"]) == "taurus", "OPHIUCHUSRITUAL free reroll immediately surfaces Taurus")
	GameState.buy_shop_item(0, false)
	GameState.capricorn_bonus = 15.0
	GameState.taurus_consume_zodiac(int(GameState.get_zodiac_entry("taurus")["uid"]), int(GameState.get_zodiac_entry("capricorn")["uid"]))
	_check(SaveManager.is_exotic_unlocked("ophiuchus"), "OPHIUCHUSRITUAL permanently unlocks Ophiuchus!")
	GameState.reroll_shop()
	_check(str(GameState.current_shop_stock[0]["id"]) == "ophiuchus" and (GameState.current_shop_stock[0]["price"] as BigNum).is_zero(), "After unlocking, OPHIUCHUSRITUAL showcases FREE shiny Ophiuchus in Slot 0!")
	GameState.close_shop()

	# 5b. AZUREDRAGONRITUAL / VERMILIONBIRDRITUAL / WHITETIGERRITUAL / BLACKTORTOISERITUAL
	SaveManager.reset_all_progress()
	for sl_seed in ["AZUREDRAGONRITUAL", "VERMILIONBIRDRITUAL", "WHITETIGERRITUAL", "BLACKTORTOISERITUAL"]:
		_check(not GameData.get_ritual_seed_config(sl_seed).is_empty(), "Si Ling ritual seed '%s' registered" % sl_seed)
	GameState.start_new_run("ivory_craps", "AZUREDRAGONRITUAL", "ivory", false, true)
	GameState.open_shop("mr_west")
	GameState.buy_shop_item(0, false); GameState.buy_shop_item(1, false); GameState.buy_shop_item(2, false)
	GameState.reroll_shop()
	GameState.buy_shop_item(0, false) # 4th piece (Snake) -> unlocks all 4 Si Ling!
	_check(SaveManager.is_exotic_unlocked("azure_dragon") and SaveManager.is_exotic_unlocked("black_tortoise"), "AZUREDRAGONRITUAL stocks Dragon/Tiger/Rooster/Snake and unlocks all 4 Si Ling!")
	GameState.reroll_shop()
	_check(str(GameState.current_shop_stock[0]["id"]) == "azure_dragon", "Unlocked Si Ling Exotics immediately appear in shop!")
	GameState.close_shop()

	# 5c. BHRAMANRITUAL
	SaveManager.reset_all_progress()
	GameState.start_new_run("ivory_craps", "BHRAMANRITUAL", "ivory", false, true)
	GameState.open_shop("mr_west")
	var br_ids := [str(GameState.current_shop_stock[0]["id"]), str(GameState.current_shop_stock[1]["id"]), str(GameState.current_shop_stock[2]["id"])]
	_check("rahu" in br_ids and "mangala" in br_ids and "budha" in br_ids, "BHRAMANRITUAL Shop 1 stocks Rahu + Rare Vedics (got %s)" % str(br_ids))
	GameState.close_shop()

	# 5d. BANSHEERITUAL (Starts at $5e999 -> 1 Boxcars bet breaks e999 -> exact-balance shop buyout hits $0 -> unlocks Banshee!)
	SaveManager.reset_all_progress()
	GameState.start_new_run("ivory_craps", "BANSHEERITUAL", "ivory", false, true)
	_check(GameState.balance.e == 999 and not GameState.balance.is_nan_flag, "BANSHEERITUAL starts at $5.00e999 (1 bet from NaN)")
	GameState.add_bet(GameState.balance.clone())
	var ban_r := GameState.resolve_roll([])
	_check(GameState.ever_reached_nan and GameState.balance.is_nan_flag and bool(ban_r["open_shop"]), "BANSHEERITUAL breaks e999 into NaN on 1st Boxcars roll")
	GameState.open_shop("balor")
	var buy_res := GameState.buy_shop_item(2, false) # Exact-balance buyout!
	_check(bool(buy_res["ok"]) and GameState.balance.is_zero() and SaveManager.is_exotic_unlocked("banshee"), "BANSHEERITUAL exact-balance shop buyout bankrupts to $0 and unlocks Banshee!")
	GameState.reroll_shop()
	_check(str(GameState.current_shop_stock[0]["id"]) == "banshee" and (GameState.current_shop_stock[0]["price"] as BigNum).is_zero(), "BANSHEERITUAL immediately showcases FREE Banshee after unlock!")
	GameState.close_shop()

	# 5e. AMUNRARITUAL & HUNABKURITUAL
	SaveManager.reset_all_progress()
	GameState.start_new_run("ivory_craps", "AMUNRARITUAL", "ivory", false, true)
	GameState.open_shop("mr_west")
	var ar_ids := [str(GameState.current_shop_stock[0]["id"]), str(GameState.current_shop_stock[1]["id"]), str(GameState.current_shop_stock[2]["id"])]
	_check("amun" in ar_ids and "ra" in ar_ids and "sekhmet" in ar_ids, "AMUNRARITUAL Shop 1 stocks Amun, Ra & Sekhmet")
	GameState.close_shop()

	GameState.start_new_run("ivory_craps", "HUNABKURITUAL", "ivory", false, true)
	GameState.open_shop("mr_west")
	var hk0: Dictionary = GameState.current_shop_stock[0]
	var hk1: Dictionary = GameState.current_shop_stock[1]
	var hk2: Dictionary = GameState.current_shop_stock[2]
	_check(str(hk0["id"]) == "ahau" and str(hk0["edition"]) == "shadow" and str(hk1["id"]) == "cauac" and str(hk1["edition"]) == "shadow" and str(hk2["id"]) == "shin" and str(hk2["edition"]) == "shadow", "HUNABKURITUAL Shop 1 stocks Shadow Ahau, Shadow Cauac & Shadow Shin (6-6) Tablet!")
	GameState.close_shop()
	SaveManager.reset_all_progress()


func _test_save_and_continue_run() -> void:
	SaveManager.reset_all_progress()
	GameState.start_new_run("ivory_craps", "RESUME-99", "ivory")
	GameState.balance = BigNum.from_sci(4.2, 35)
	GameState.add_zodiac("aries", false, "gold")
	GameState.add_or_upgrade_tablet("shin", 5, "silver")
	GameState.add_rune_to_pouch("tiwaz")
	GameState._autosave_run()
	_check(SaveManager.has_saved_run(), "Active run saved automatically")

	GameState.balance = BigNum.zero()
	GameState.zodiacs.clear(); GameState.tablets.clear(); GameState.rune_pouch.clear()
	_check(GameState.resume_saved_run(), "resume_saved_run returns true")
	_check(GameState.balance.format_money() == "$4.20e35", "Resumed exact BigNum balance $4.20e35")
	_check(GameState.run_seed == "RESUME-99" and GameState.has_zodiac("aries") and GameState.tablets.size() == 1 and GameState.rune_pouch.size() == 1, "Resumed exact seed, Zodiacs, Tablets & Rune Pouch")


func _test_stickers_and_prestige() -> void:
	SaveManager.reset_all_progress()
	var all_base_z: Array = []
	for z in GameData.ZODIACS:
		if not GameData.is_exotic_zodiac(str(z["id"])): all_base_z.append(z["id"])
	var all_t: Array = []
	for t in GameData.TABLETS:
		if not t.get("is_upgrade_all", false): all_t.append(t["id"])
	for c in GameData.CRAPS_STAKES:
		for d in GameData.STARTER_DICE:
			SaveManager.record_pass10_victory(str(d["id"]), str(c["id"]), false, all_base_z, all_t)
	_check(SaveManager.is_trophy_unlocked("orion_tier"), "ORION prestige trophy unlocked (15/15 dice)")
	_check(SaveManager.is_trophy_unlocked("orion_plus"), "ORION+ prestige trophy unlocked (150/150 die x craps)")
	_check(SaveManager.is_trophy_unlocked("orion_pp"), "ORION++ prestige trophy unlocked (all base Obsidian stickers!)")
	_check(SaveManager.is_trophy_unlocked("z_obs_aries") and SaveManager.is_trophy_unlocked("t_obs_shin"), "Per-Zodiac & Per-Tablet Obsidian sticker trophies unlocked")

	SaveManager.reset_all_progress()
	for tr in GameData.TROPHIES:
		var tid: String = str(tr["id"])
		if tid != "meta_all":
			SaveManager.unlock_trophy(tid)
	_check(SaveManager.is_trophy_unlocked("meta_all") and SaveManager.get_unlocked_count() == GameData.TROPHIES.size(), "Omnipotence (meta_all) auto-unlocks when all other trophies earned (%d/%d)" % [SaveManager.get_unlocked_count(), GameData.TROPHIES.size()])
	SaveManager.reset_all_progress()


func _test_seeded_boss_pause_profile() -> void:
	# 1. Seeded Run Lockout
	SaveManager.reset_all_progress()
	GameState.start_new_run("ivory_craps", "CUSTOM-777", "ivory", false, true)
	_check(GameState.is_seeded_run and SaveManager.progression_locked, "Seeded run locks SaveManager.progression_locked")
	GameState.add_zodiac("capricorn")
	GameState.add_bet(BigNum.from_int(1000))
	GameState.resolve_roll([6, 6, 1, 1])
	_check(SaveManager.get_unlocked_count() == 0 and SaveManager.get_stat("hands_total") == 0 and SaveManager.discovered_zodiacs.is_empty(), "Seeded rolls block trophies, discoveries & career stats")
	GameState.passe_phase = "MAJOR"; GameState.major_quota = BigNum.from_int(999999)
	GameState.balance = BigNum.from_int(100); GameState.add_bet(100)
	GameState.resolve_roll([1, 2, 5, 6]) # Busts seeded run cleanly
	_check(not SaveManager.progression_locked, "Ending seeded run releases progression_locked")

	# 2. Upcoming Boss Preview & Save/Resume
	GameState.start_new_run("ivory_craps", "BOSS-SCOUT", "ivory", false, false)
	var up_id := GameState.upcoming_boss_id
	_check(not up_id.is_empty(), "Standard Pass pre-rolls upcoming Major Boss (%s)" % up_id)
	GameState._autosave_run()
	GameState.upcoming_boss_id = ""
	_check(GameState.resume_saved_run() and GameState.upcoming_boss_id == up_id, "Upcoming Boss persists across save/resume")
	GameState.open_shop(); GameState.close_shop()
	_check(GameState.is_major_passe() and GameState.active_boss_id == up_id, "Entering Major Pass activates exact pre-rolled Boss")

	# 3. Profile & Sell Lock check
	var rc := RelicCard.new(); add_child(rc)
	var sell_hits := [0]
	rc.sell_requested.connect(func(_t: String, _id: String, _u: int) -> void: sell_hits[0] += 1)
	rc.setup_zodiac_dock({"uid": 99, "id": "aries", "edition": "", "rune": "", "leased": false, "bets_seen": 0}, 0, 1)
	rc._on_action_btn_pressed()
	_check(rc.is_sell_armed() and sell_hits[0] == 0, "Sell Lock: 1st tap arms SURE?")
	rc._on_action_btn_pressed()
	_check(not rc.is_sell_armed() and sell_hits[0] == 1, "Sell Lock: 2nd tap confirms sell")
	rc.free()
	SaveManager.reset_all_progress()


func _test_mobile_port() -> void:
	SaveManager.update_setting("touch_mode", false)
	_check(not MobileUI.is_touch_mode(), "Desktop headless defaults to non-touch mode")
	SaveManager.update_setting("touch_mode", true)
	_check(MobileUI.is_touch_mode() and _approx(MobileUI.get_ui_scale(), 1.5), "Touch Mode activates 1.5x scale")
	MobileUI.apply_viewport_scale(get_tree().root)
	_check(_approx(get_tree().root.content_scale_factor, 1.5), "apply_viewport_scale sets 1.5x")
	SaveManager.update_setting("touch_mode", false)
	MobileUI.apply_viewport_scale(get_tree().root)
	_check(_approx(get_tree().root.content_scale_factor, 1.0), "apply_viewport_scale restores 1.0x")


func _test_adaptive_theme_music() -> void:
	var theme_st: AudioStream = AudioEngine._sounds.get("bgm_theme")
	_check(theme_st != null, "Boxcars theme (bgm_theme.wav) loads into AudioEngine")
	for sfx_k in ["chip", "dice_hit", "throw", "trigger", "hover", "click", "crit", "win", "win_big", "push", "loss", "shop", "debt", "trophy", "god_slayer"]:
		_check(AudioEngine._sounds.has(sfx_k), "Original SFX '%s' preserved" % sfx_k)
	AudioEngine.clear_music_overlays(true)
	AudioEngine.set_music_state("TABLE", {"passe": 1, "streak": 0, "chaos": false}, true)
	var p_table := AudioEngine.get_music_pitch()
	AudioEngine.set_music_state("SHOP", {}, true)
	var p_shop := AudioEngine.get_music_pitch()
	AudioEngine.set_music_state("BOSS", {"passe": 2, "boss_group": "DEADLY", "quota_ratio": 0.1}, true)
	var p_boss := AudioEngine.get_music_pitch()
	_check(p_shop < p_table and p_boss > p_table, "Adaptive Boxcars theme modulates Shop (%.3f) < Table (%.3f) < Boss (%.3f)" % [p_shop, p_table, p_boss])
	var env_major := AudioEngine.resolve_tempo_fade(0.841, 1.122, 0.48)
	_check(bool(env_major["use_dip"]) and float(env_major["dip_db"]) >= 30.0, "Fade-out -> tempo switch -> fade-in envelope intact")
	AudioEngine.set_music_state("MENU", {}, true)


func _test_full_ui_scene() -> void:
	var packed: PackedScene = load("res://scenes/main.tscn")
	_check(packed != null, "scenes/main.tscn loads cleanly")
	var icon_tex: Texture2D = load("res://assets/icon_mobile.png")
	_check(icon_tex != null and icon_tex.get_width() == 512 and icon_tex.get_height() == 512, "BOXCARS app icon_mobile.png loads cleanly as 512x512")
	var inst := packed.instantiate()
	add_child(inst)
	_check(inst._main_menu != null and inst._options_modal != null and inst._catalogue_modal != null, "Home, Options & Catalogue instantiated")
	inst._catalogue_modal.open("COLLECTION")
	inst._catalogue_modal.open("RUNS")
	inst._catalogue_modal.open("TROPHIES")
	inst._catalogue_modal.visible = false

	inst._on_start_game("ivory_craps", "UI-TEST", "terracotta", false, true)
	GameState.add_rune_to_pouch("fehu")
	GameState.add_rune_to_pouch("ingwaz") # Mythic 100% Dice Rune (Gold)
	_check(inst._game_table._rune_header_lbl.text == "RUNES 2/3", "Left Dock Rune Pouch displays RUNES 2/3 cleanly (got %s)" % inst._game_table._rune_header_lbl.text)
	_check(inst._game_table._tablet_slots_grid.columns == 2 and inst._game_table._rune_slots_grid.columns == 2, "Left Dock Tablet & Rune Pouches use 2-column square pouch grids")
	var all_pouch_squares := true
	for tc in inst._game_table._tablet_slots_grid.get_children():
		var c_sz: Vector2 = (tc as Control).custom_minimum_size
		if not _approx(c_sz.x, c_sz.y, 0.5): all_pouch_squares = false
	for rc_node in inst._game_table._rune_slots_grid.get_children():
		var r_sz: Vector2 = (rc_node as Control).custom_minimum_size
		if not _approx(r_sz.x, r_sz.y, 0.5): all_pouch_squares = false
	_check(all_pouch_squares, "Every Tablet & Rune card and empty slot in the Left Dock pouch is a 1:1 square")
	inst._game_table._on_use_rune(1) # Use Ingwaz (100%) onto Dice Pool!
	_check(inst._game_table._active_dice_runes_lbl.text.contains("INGWAZ"), "Active Dice Rune strip displays INGWAZ cleanly")

	# Multi-copy Sagittarius + Capricorn + ultra-long trigger strip overflow regression test!
	var gt: GameTable = inst._game_table
	gt._clear_trigger_strip()
	gt._pot_lbl.text = "$9.99e999"
	gt._mult_lbl.text = "9.99e300x"
	var stress_pills := [
		"SAGITTARIUS: Sum 5 <= 6 -> 6x WIN!",
		"SAGITTARIUS: Sum 5 <= 6 -> 6x WIN!",
		"SAGITTARIUS: Sum 4 <= 6 -> 6x WIN!",
		"CAPRICORN: Compound +15.00x!",
		"CAPRICORN: Compound +1.42e18x!",
		"CAPRICORN: Compound +9.99e32x!",
		"BHRAMAN: Copied SAGITTARIUS + CAPRICORN + SURYA + OPHIUCHUS + AMUN!",
		"HAWTHORN: +1 Free Zodiac next Shop!",
		"SAGITTARIUS: Sum 3 <= 6 -> 6x WIN!",
		"CAPRICORN: Compound +4.85e64x!",
	]
	for sp in stress_pills:
		gt._push_trigger_pill(sp, Color("#FF9F1C"))
	var desk_avail := gt._get_trigger_avail_width()
	_check(_approx(gt._trigger_clip.get_combined_minimum_size().x, 0.0, 0.5), "Trigger strip clip-firewall isolates min width to 0px (never widens docks)")
	_check(gt._trigger_row_1.get_child_count() > 0 and gt._trigger_row_2.get_child_count() > 0, "Multi-copy trigger ticker populates both rows cleanly")
	_check(gt._trigger_row_1.get_combined_minimum_size().x <= desk_avail + 1.0 and gt._trigger_row_2.get_combined_minimum_size().x <= desk_avail + 1.0, "Desktop trigger rows stay strictly within available width (r1=%.0f r2=%.0f <= %.0f)" % [gt._trigger_row_1.get_combined_minimum_size().x, gt._trigger_row_2.get_combined_minimum_size().x, desk_avail])
	_check(gt._mid_panel.get_combined_minimum_size().x <= desk_avail + 64.0, "Payout board min width stays bounded under massive trigger + BigNum strings (got %.0f)" % gt._mid_panel.get_combined_minimum_size().x)

	# Minor pass dealer dice wear the Craps stake's die skin (cosmetic only); Major Boss keeps dealer/orion dice!
	var expected_craps_skins := {
		"ivory_craps": "ivory", "terracotta_craps": "terracotta", "bone_craps": "bone",
		"brass_craps": "brass", "jade_craps": "jade", "quartz_craps": "quartz",
		"amber_craps": "amber", "glass_craps": "glass", "onyx_craps": "onyx", "obsidian_craps": "obsidian",
	}
	var all_craps_skins_ok := true
	for cid in expected_craps_skins.keys():
		if GameData.get_craps_die_skin(cid) != expected_craps_skins[cid]:
			all_craps_skins_ok = false
	_check(all_craps_skins_ok, "All 10 Craps stakes map cleanly to their matching material die skin")
	inst._on_start_game("jade_craps", "CRAPS-SKIN", "terracotta", false, true)
	_check(gt._dealer_die_1._theme_key() == "jade" and gt._dealer_die_2._theme_key() == "jade" and gt._player_die_1._theme_key() == "terracotta", "Minor pass dealer dice wear Jade Craps die skin while player keeps Terracotta die")
	GameState.passe_phase = "MAJOR"
	gt._refresh_hud()
	_check(gt._dealer_die_1._theme_key() == "dealer" and gt._dealer_die_2._theme_key() == "dealer", "Major Boss Pass 1-7 keeps classic dark dealer dice")
	GameState.current_passe = 8
	gt._refresh_hud()
	_check(gt._dealer_die_1._theme_key() == "orion" and gt._dealer_die_2._theme_key() == "orion", "Major Boss Pass 8+ keeps Orion cosmic boss dice")
	GameState.passe_phase = "STANDARD"
	GameState.current_passe = 1
	gt._refresh_hud()

	# Open ALL 10 Shops (6 Color Zodiacs, Nordic Runes, Tablets, 2 Variety) cleanly in Touch Mode + verify compact trigger reflow!
	SaveManager.update_setting("touch_mode", true)
	gt._apply_responsive_layout()
	var comp_avail := gt._get_trigger_avail_width()
	_check(gt._trigger_row_1.get_combined_minimum_size().x <= comp_avail + 1.0 and gt._trigger_row_2.get_combined_minimum_size().x <= comp_avail + 1.0, "Compact/Touch trigger reflow stays strictly within width (r1=%.0f r2=%.0f <= %.0f)" % [gt._trigger_row_1.get_combined_minimum_size().x, gt._trigger_row_2.get_combined_minimum_size().x, comp_avail])
	var all_shops_rendered := true
	for kid in GameData.SHOPKEEPERS.keys():
		var sinfo := GameState.open_shop(str(kid))
		inst._game_table._shop_overlay.open_for_current_shop(sinfo)
		if not inst._game_table._shop_overlay.visible or not inst._game_table._shop_overlay._slots_info_lbl.text.contains("R:"):
			all_shops_rendered = false
		inst._game_table._shop_overlay._on_close()
	_check(all_shops_rendered, "All 10 Shopkeepers render cleanly in Touch Mode with Tablet/Rune/Zodiac slot readouts")
	SaveManager.update_setting("touch_mode", false)
	inst.free()
