class_name TrophyCatalog
extends RefCounted

# ==============================================================================
# BOXCARS 1.0.0b2 — Complete Achievement Registry
# Covers:
#   1. PRESTIGE  — ORION, ORION+, ORION++, Meta Gates, Omnipotence
#   2. MASTERY   — 150 Die x Craps Matrix + 15 Chaos Mode Die Clears
#   3. ZODIAC    — All 90 Zodiacs (81 Base + 9 Secret Exotics)
#   4. TABLET    — 21 Pair Tablets x 6 Milestones
#   5. RUNE      — 24 Elder Futhark Nordic Runes + Shadow Rituals
#   6. BOSS      — 21 Redesigned Major Pass Bosses x 5 Milestones
#   7. PASS      — 10 Passes + 40 Endless + 10 Craps + 10 Venues
#   8. WEALTH    — Bankroll (to e999/NaN), Wager & Payout Tiers
#   9. ROLL      — Wins, Hands, Streaks, Multipliers, Doubles, Pushes & Losses
#  10. SHOP      — Visits, Rerolls, Sprees, 10 Booster Packs, Buy/Sell & Debt
#  11. ENGINE    — 8 Editions (incl. Astral & Shadow), Exotics & Signature Feats
#  12. CHALLENGE — Runs, Pass 10 Wins, Challenges & Discovery Milestones
# ==============================================================================

const TIER_ORDER := [
	"PRESTIGE", "MASTERY", "ZODIAC", "TABLET", "RUNE", "BOSS",
	"PASS", "WEALTH", "ROLL", "SHOP", "ENGINE", "CHALLENGE",
]

const BANKROLL_TIERS := [
	{"id": "cash_20k",   "name": "High Stakes",         "label": "$20K",      "m": 2.0, "e": 4},
	{"id": "cash_50k",   "name": "Velvet Stack",        "label": "$50K",      "m": 5.0, "e": 4},
	{"id": "cash_100k",  "name": "Six Figures",         "label": "$100K",     "m": 1.0, "e": 5},
	{"id": "cash_250k",  "name": "Quarter Million",     "label": "$250K",     "m": 2.5, "e": 5},
	{"id": "cash_500k",  "name": "Half a Million",      "label": "$500K",     "m": 5.0, "e": 5},
	{"id": "cash_1m",    "name": "Millionaire",         "label": "$1M",       "m": 1.0, "e": 6},
	{"id": "cash_5m",    "name": "Penthouse Whale",     "label": "$5M",       "m": 5.0, "e": 6},
	{"id": "cash_10m",   "name": "Eight Figures",       "label": "$10M",      "m": 1.0, "e": 7},
	{"id": "cash_50m",   "name": "Private Jet",         "label": "$50M",      "m": 5.0, "e": 7},
	{"id": "cash_100m",  "name": "Centimillionaire",    "label": "$100M",     "m": 1.0, "e": 8},
	{"id": "cash_500m",  "name": "Casino Magnate",      "label": "$500M",     "m": 5.0, "e": 8},
	{"id": "cash_1b",    "name": "Billionaire",         "label": "$1B",       "m": 1.0, "e": 9},
	{"id": "cash_10b",   "name": "Ten Billion",         "label": "$10B",      "m": 1.0, "e": 10},
	{"id": "cash_100b",  "name": "Sovereign Vault",     "label": "$100B",     "m": 1.0, "e": 11},
	{"id": "cash_1t",    "name": "Trillionaire",        "label": "$1T",       "m": 1.0, "e": 12},
	{"id": "cash_10t",   "name": "World Reserve",       "label": "$10T",      "m": 1.0, "e": 13},
	{"id": "cash_100t",  "name": "Planetary GDP",       "label": "$100T",     "m": 1.0, "e": 14},
	{"id": "cash_1q",    "name": "Quadrillionaire",     "label": "$1Q",       "m": 1.0, "e": 15},
	{"id": "cash_10q",   "name": "Ten Quadrillion",     "label": "$10Q",      "m": 1.0, "e": 16},
	{"id": "cash_100q",  "name": "Golden Horizon",      "label": "$100Q",     "m": 1.0, "e": 17},
	{"id": "cash_sci",   "name": "Scientific",          "label": "$1.00e18",  "m": 1.0, "e": 18},
	{"id": "cash_e21",   "name": "Sextillion Felt",     "label": "$1.00e21",  "m": 1.0, "e": 21},
	{"id": "cash_e24",   "name": "Septillion Felt",     "label": "$1.00e24",  "m": 1.0, "e": 24},
	{"id": "cash_e27",   "name": "Octillion Felt",      "label": "$1.00e27",  "m": 1.0, "e": 27},
	{"id": "cash_e30",   "name": "Nonillion Felt",      "label": "$1.00e30",  "m": 1.0, "e": 30},
	{"id": "cash_e36",   "name": "Undecillion Felt",    "label": "$1.00e36",  "m": 1.0, "e": 36},
	{"id": "cash_e42",   "name": "Cosmic Answer",       "label": "$1.00e42",  "m": 1.0, "e": 42},
	{"id": "cash_e50",   "name": "Half-Googol",         "label": "$1.00e50",  "m": 1.0, "e": 50},
	{"id": "cash_e60",   "name": "Star Cluster Bank",   "label": "$1.00e60",  "m": 1.0, "e": 60},
	{"id": "cash_e75",   "name": "Galactic Reserve",    "label": "$1.00e75",  "m": 1.0, "e": 75},
	{"id": "cash_e90",   "name": "Observable Chips",    "label": "$1.00e90",  "m": 1.0, "e": 90},
	{"id": "cash_e100",  "name": "Googol Bankroll",     "label": "$1.00e100", "m": 1.0, "e": 100},
	{"id": "cash_e125",  "name": "Hyper-Exponential",   "label": "$1.00e125", "m": 1.0, "e": 125},
	{"id": "cash_e150",  "name": "Singularity Stack",   "label": "$1.00e150", "m": 1.0, "e": 150},
	{"id": "cash_e175",  "name": "Event Horizon Cash",  "label": "$1.00e175", "m": 1.0, "e": 175},
	{"id": "cash_e200",  "name": "Double Googol",       "label": "$1.00e200", "m": 1.0, "e": 200},
	{"id": "cash_e250",  "name": "Quarter-Millennium",  "label": "$1.00e250", "m": 1.0, "e": 250},
	{"id": "cash_e300",  "name": "Centillionaire",      "label": "$1.00e300", "m": 1.0, "e": 300},
	{"id": "cash_e350",  "name": "Beyond Double Float", "label": "$1.00e350", "m": 1.0, "e": 350},
	{"id": "cash_e400",  "name": "Quad-Googol",         "label": "$1.00e400", "m": 1.0, "e": 400},
	{"id": "cash_e450",  "name": "Quantum Ledger",      "label": "$1.00e450", "m": 1.0, "e": 450},
	{"id": "cash_e500",  "name": "Halfway to NaN",      "label": "$1.00e500", "m": 1.0, "e": 500},
	{"id": "cash_e550",  "name": "Astral Treasury",     "label": "$1.00e550", "m": 1.0, "e": 550},
	{"id": "cash_e600",  "name": "Sixfold Googol",      "label": "$1.00e600", "m": 1.0, "e": 600},
	{"id": "cash_e650",  "name": "Void Reserve",        "label": "$1.00e650", "m": 1.0, "e": 650},
	{"id": "cash_e700",  "name": "Sevenfold Googol",    "label": "$1.00e700", "m": 1.0, "e": 700},
	{"id": "cash_e750",  "name": "Three-Quarter Cap",   "label": "$1.00e750", "m": 1.0, "e": 750},
	{"id": "cash_e800",  "name": "Eightfold Googol",    "label": "$1.00e800", "m": 1.0, "e": 800},
	{"id": "cash_e850",  "name": "Nebula Vault",        "label": "$1.00e850", "m": 1.0, "e": 850},
	{"id": "cash_e900",  "name": "Ninefold Googol",     "label": "$1.00e900", "m": 1.0, "e": 900},
	{"id": "cash_e950",  "name": "Edge of Infinity",    "label": "$1.00e950", "m": 1.0, "e": 950},
	{"id": "cash_e980",  "name": "Final Countdown",     "label": "$1.00e980", "m": 1.0, "e": 980},
	{"id": "cash_e990",  "name": "Ten Orders Left",     "label": "$1.00e990", "m": 1.0, "e": 990},
	{"id": "cash_e999",  "name": "Ceiling Breaker",     "label": "$1.00e999", "m": 1.0, "e": 999},
	{"id": "cash_nan",   "name": "Beyond Infinity",     "label": "NaN",       "m": 0.0, "e": 1000},
]

const WAGER_TIERS := [
	{"id": "wag_500",  "name": "Ante Up",            "label": "$500",      "m": 5.0, "e": 2},
	{"id": "wag_1k",   "name": "Grand Wager",        "label": "$1,000",    "m": 1.0, "e": 3},
	{"id": "wag_5k",   "name": "Bold Action",        "label": "$5,000",    "m": 5.0, "e": 3},
	{"id": "wag_10k",  "name": "Full Stack Bet",     "label": "$10K",      "m": 1.0, "e": 4},
	{"id": "wag_50k",  "name": "Pit Boss Alert",     "label": "$50K",      "m": 5.0, "e": 4},
	{"id": "wag_100k", "name": "Six-Figure Risk",    "label": "$100K",     "m": 1.0, "e": 5},
	{"id": "wag_500k", "name": "Half-Mil Shove",     "label": "$500K",     "m": 5.0, "e": 5},
	{"id": "tycoon",   "name": "High Roller",        "label": "$1M",       "m": 1.0, "e": 6},
	{"id": "wag_10m",  "name": "Ten-Mil Gambler",    "label": "$10M",      "m": 1.0, "e": 7},
	{"id": "wag_100m", "name": "Hundred-Mil Push",   "label": "$100M",     "m": 1.0, "e": 8},
	{"id": "wag_1b",   "name": "Billion-Dollar Bet", "label": "$1B",       "m": 1.0, "e": 9},
	{"id": "wag_10b",  "name": "Sovereign Shove",    "label": "$10B",      "m": 1.0, "e": 10},
	{"id": "wag_100b", "name": "Mega-Whale Bet",     "label": "$100B",     "m": 1.0, "e": 11},
	{"id": "wag_1t",   "name": "Trillion-Dollar Bet","label": "$1T",       "m": 1.0, "e": 12},
	{"id": "wag_100t", "name": "Global Stake",       "label": "$100T",     "m": 1.0, "e": 14},
	{"id": "wag_1q",   "name": "Quadrillion Shove",  "label": "$1Q",       "m": 1.0, "e": 15},
	{"id": "wag_e18",  "name": "Scientific Wager",   "label": "$1.00e18",  "m": 1.0, "e": 18},
	{"id": "wag_e24",  "name": "Septillion Risk",    "label": "$1.00e24",  "m": 1.0, "e": 24},
	{"id": "wag_e30",  "name": "Nonillion Risk",     "label": "$1.00e30",  "m": 1.0, "e": 30},
	{"id": "wag_e50",  "name": "Stellar Stake",      "label": "$1.00e50",  "m": 1.0, "e": 50},
	{"id": "wag_e100", "name": "Googol Gamble",      "label": "$1.00e100", "m": 1.0, "e": 100},
	{"id": "wag_e250", "name": "Supernova Stake",    "label": "$1.00e250", "m": 1.0, "e": 250},
	{"id": "wag_e500", "name": "Half-Infinite Bet",  "label": "$1.00e500", "m": 1.0, "e": 500},
	{"id": "wag_e900", "name": "Void Horizon Bet",   "label": "$1.00e900", "m": 1.0, "e": 900},
	{"id": "wag_nan",  "name": "Infinite Wager",     "label": "NaN",       "m": 0.0, "e": 1000},
]

const PAYOUT_TIERS := [
	{"id": "pay_1k",   "name": "Nice Hit",           "label": "$1,000",    "m": 1.0, "e": 3},
	{"id": "pay_5k",   "name": "Fat Envelope",       "label": "$5,000",    "m": 5.0, "e": 3},
	{"id": "pay_25k",  "name": "Table Sweep",        "label": "$25K",      "m": 2.5, "e": 4},
	{"id": "pay_100k", "name": "Jackpot Ring",       "label": "$100K",     "m": 1.0, "e": 5},
	{"id": "pay_1m",   "name": "Million-Dollar Hand","label": "$1M",       "m": 1.0, "e": 6},
	{"id": "pay_10m",  "name": "Vault Cracker",      "label": "$10M",      "m": 1.0, "e": 7},
	{"id": "pay_100m", "name": "House Nightmare",    "label": "$100M",     "m": 1.0, "e": 8},
	{"id": "pay_1b",   "name": "Billion-Dollar Roll","label": "$1B",       "m": 1.0, "e": 9},
	{"id": "pay_1t",   "name": "Trillion-Dollar Roll","label": "$1T",      "m": 1.0, "e": 12},
	{"id": "pay_1q",   "name": "Quadrillion Payout", "label": "$1Q",       "m": 1.0, "e": 15},
	{"id": "pay_e18",  "name": "Quintillion Hit",    "label": "$1.00e18",  "m": 1.0, "e": 18},
	{"id": "pay_e25",  "name": "Galactic Payout",    "label": "$1.00e25",  "m": 1.0, "e": 25},
	{"id": "pay_e40",  "name": "Quasar Jackpot",     "label": "$1.00e40",  "m": 1.0, "e": 40},
	{"id": "pay_e60",  "name": "Supercluster Score", "label": "$1.00e60",  "m": 1.0, "e": 60},
	{"id": "pay_e100", "name": "Googol Payout",      "label": "$1.00e100", "m": 1.0, "e": 100},
	{"id": "pay_e200", "name": "Double Googol Hit",  "label": "$1.00e200", "m": 1.0, "e": 200},
	{"id": "pay_e400", "name": "Reality Fracture",   "label": "$1.00e400", "m": 1.0, "e": 400},
	{"id": "pay_e700", "name": "Math Collapse",      "label": "$1.00e700", "m": 1.0, "e": 700},
	{"id": "pay_e999", "name": "Terminal Payout",    "label": "$1.00e999", "m": 1.0, "e": 999},
	{"id": "pay_nan",  "name": "NaN Jackpot",        "label": "NaN",       "m": 0.0, "e": 1000},
]

const ENDLESS_MILESTONES := [
	11, 12, 13, 14, 15, 16, 17, 18, 19, 20,
	21, 22, 23, 24, 25, 26, 27, 28, 29, 30,
	35, 40, 45, 50, 55, 60, 65, 70, 75, 80,
	85, 90, 95, 100, 125, 150, 175, 200, 250, 300,
]

const WIN_MILESTONES := [
	1, 5, 10, 25, 50, 75, 100, 150, 200, 300,
	400, 500, 750, 1000, 1500, 2000, 3000, 4000, 5000, 7500,
	10000, 15000, 25000, 50000, 100000,
]

const HAND_MILESTONES := [
	10, 25, 50, 100, 250, 500, 1000, 2500, 5000, 10000,
	20000, 35000, 50000, 75000, 100000,
]

const STREAK_MILESTONES := [
	2, 3, 4, 5, 6, 7, 8, 9, 10, 12,
	15, 18, 20, 25, 30, 40, 50, 65, 80, 100,
]

const MULT_MILESTONES := [
	{"id": "mult_3x",    "val": 3.0,          "label": "3x",    "name": "Triple Threat"},
	{"id": "mult_4x",    "val": 4.0,          "label": "4x",    "name": "Quadruple Play"},
	{"id": "mult_5x",    "val": 5.0,          "label": "5x",    "name": "Fivefold Strike"},
	{"id": "mult_7x",    "val": 7.0,          "label": "7x",    "name": "Lucky Sevenfold"},
	{"id": "mult_10x",   "val": 10.0,         "label": "10x",   "name": "Tenfold"},
	{"id": "mult_15x",   "val": 15.0,         "label": "15x",   "name": "Fifteenfold Surge"},
	{"id": "mult_20x",   "val": 20.0,         "label": "20x",   "name": "Score Multiplier"},
	{"id": "mult_25x",   "val": 25.0,         "label": "25x",   "name": "House Breaker"},
	{"id": "mult_35x",   "val": 35.0,         "label": "35x",   "name": "Felt Melter"},
	{"id": "mult_50x",   "val": 50.0,         "label": "50x",   "name": "Fiftyfold Fury"},
	{"id": "mult_75x",   "val": 75.0,         "label": "75x",   "name": "Diamond Cascade"},
	{"id": "mult_100x",  "val": 100.0,        "label": "100x",  "name": "Century Multiplier"},
	{"id": "mult_250x",  "val": 250.0,        "label": "250x",  "name": "Overdrive Engine"},
	{"id": "mult_500x",  "val": 500.0,        "label": "500x",  "name": "Half-Thousandfold"},
	{"id": "mult_1kx",   "val": 1000.0,       "label": "1Kx",   "name": "Kilomultiplier"},
	{"id": "mult_5kx",   "val": 5000.0,       "label": "5Kx",   "name": "Supercritical"},
	{"id": "mult_25kx",  "val": 25000.0,      "label": "25Kx",  "name": "Reactor Meltdown"},
	{"id": "mult_100kx", "val": 100000.0,     "label": "100Kx", "name": "Hypernova Mult"},
	{"id": "mult_1mx",   "val": 1000000.0,    "label": "1Mx",   "name": "Megamultiplier"},
	{"id": "mult_1bx",   "val": 1000000000.0, "label": "1Bx",   "name": "Gigamultiplier"},
]

const DOUBLES_MILESTONES := [1, 5, 10, 25, 50, 100, 250, 500, 1000, 2500]
const PUSH_MILESTONES := [1, 10, 50, 250, 1000]
const LOSS_MILESTONES := [1, 25, 100, 500, 2500]

const SHOP_VISIT_MILESTONES := [1, 3, 5, 10, 20, 35, 50, 75, 100, 150, 250, 400, 600, 800, 1000]
const REROLL_MILESTONES := [1, 3, 5, 10, 20, 35, 50, 75, 100, 150, 250, 400, 600, 800, 1000]
const SPREE_MILESTONES := [2, 3, 4, 5, 6, 7, 8, 9, 10, 12, 15, 18, 20, 25, 30]
const PACK_TOTAL_MILESTONES := [1, 3, 5, 10, 20, 35, 50, 75, 100, 150, 250, 400, 600, 800, 1000]
const BUY_MILESTONES := [1, 5, 15, 30, 60, 100, 200, 350, 500, 1000]
const SELL_MILESTONES := [1, 10, 50, 200, 500]

const RUN_MILESTONES := [1, 3, 5, 10, 20, 35, 50, 100, 250, 500]
const PASS10_WIN_MILESTONES := [1, 2, 3, 5, 10, 20, 35, 50, 75, 100]
const ALLIN_MILESTONES := [1, 5, 10, 25, 50, 100]
const RUNE_USE_MILESTONES := [1, 5, 15, 50, 150, 500]
const META_MILESTONES := [50, 100, 250, 500, 750, 1000]


static func build_all(starter_dice: Array, craps_stakes: Array, zodiacs: Array, tablets: Array, bosses: Array, venues: Array, editions: Dictionary, edition_order: Array, packs: Dictionary, nordic_runes: Array = []) -> Array[Dictionary]:
	var out: Array[Dictionary] = []

	# 1. PRESTIGE
	_add(out, "orion_tier", "ORION", "PRESTIGE", "Unlock all 15 Starter Dice.")
	_add(out, "orion_plus", "ORION+", "PRESTIGE", "Unlock all 15 Dice & defeat all 10 Craps with every Die (150/150).")
	_add(out, "orion_pp",   "ORION++", "PRESTIGE", "Unlock all 15 Dice, beat all 10 Craps on every Die, & earn Obsidian stickers on every base Zodiac & Tablet!")
	for m in META_MILESTONES:
		_add(out, "meta_%d" % m, "Trophy Collector %d" % m, "PRESTIGE", "Unlock %d total Boxcars achievements." % m)
	_add(out, "meta_all", "BOXCARS // OMNIPOTENCE", "PRESTIGE", "Unlock every other Boxcars achievement to claim Omnipotence.")

	# 2. MASTERY: DICE x CRAPS (165)
	for d in starter_dice:
		var did: String = str(d["id"])
		var dname: String = str(d["name"]).replace(" DIE", "")
		for c in craps_stakes:
			var cid: String = str(c["id"])
			var cname: String = str(c["name"]).replace(" CRAPS", "")
			_add(out, "dc_%s_%s" % [did, cid], "%s x %s" % [dname, cname], "MASTERY", "Clear Pass 10 with %s on %s." % [str(d["name"]), str(c["name"])])
		_add(out, "die_chaos_%s" % did, "Chaotic %s" % dname, "MASTERY", "Clear Pass 10 with %s while Chaos Mode is ON." % str(d["name"]))

	# 3. ZODIAC MASTERY (All 90 Zodiacs: 81 Base + 9 Secret Exotics!)
	for z in zodiacs:
		var zid: String = str(z["id"])
		var zname: String = str(z["name"])
		var is_ex := (str(z.get("rarity", "")) == "EXOTIC")
		_add(out, "z_own_%s" % zid,     "Stamp: %s" % zname,           "ZODIAC", ("Awaken & acquire Exotic %s." if is_ex else "Acquire the %s Zodiac in any run.") % zname)
		_add(out, "z_trig10_%s" % zid,  "%s Apprentice" % zname,       "ZODIAC", "Trigger %s's ability 10 times across runs." % zname)
		_add(out, "z_trig100_%s" % zid, "%s Virtuoso" % zname,         "ZODIAC", "Trigger %s's ability 100 times across runs." % zname)
		_add(out, "z_win_%s" % zid,     "%s Champion" % zname,         "ZODIAC", "Clear Pass 10 holding %s in your Right Dock." % zname)
		_add(out, "z_obs_%s" % zid,     "%s Obsidian Seal" % zname,    "ZODIAC", "Earn the Obsidian Craps sticker on %s." % zname)

	# 4. TABLET MASTERY (21 x 6 = 126)
	for t in tablets:
		if t.get("is_upgrade_all", false):
			continue
		var tid: String = str(t["id"])
		var tname: String = str(t["name"])
		var pair: Array = t["pair"]
		var pstr := "%d-%d" % [int(pair[0]), int(pair[1])]
		_add(out, "t_own_%s" % tid,    "Slate: %s (%s)" % [tname, pstr], "TABLET", "Acquire the %s Phoenician Tablet (%s)." % [tname, pstr])
		_add(out, "pair_w10_%s" % tid, "%s Pair Adept" % tname,          "TABLET", "Win 10 rolls with natural dice pair %s (%s)." % [pstr, tname])
		_add(out, "pair_w50_%s" % tid, "%s Pair Master" % tname,         "TABLET", "Win 50 rolls with natural dice pair %s (%s)." % [pstr, tname])
		_add(out, "t_lv10_%s" % tid,   "%s Gold Foil" % tname,           "TABLET", "Level %s (%s) up to Lv 10." % [tname, pstr])
		_add(out, "t_lv20_%s" % tid,   "%s Prismatic" % tname,           "TABLET", "Level %s (%s) up to Lv 20." % [tname, pstr])
		_add(out, "t_obs_%s" % tid,    "%s Obsidian Slate" % tname,      "TABLET", "Earn the Obsidian Craps sticker on %s (%s)." % [tname, pstr])

	# 5. NORDIC RUNES (24 Elder Futhark Runes + Consumption Milestones)
	for r in nordic_runes:
		var rid: String = str(r["id"])
		var rname: String = str(r["name"])
		_add(out, "r_own_%s" % rid, "Rune Stone: %s" % rname, "RUNE", "Discover & acquire the %s Nordic Rune." % rname)
		_add(out, "r_use_%s" % rid, "Forged: %s" % rname,     "RUNE", "Inscribe or consume the %s Nordic Rune." % rname)
	for rm in RUNE_USE_MILESTONES:
		_add(out, "runes_used_%d" % rm, "Runesmith %d" % rm, "RUNE", "Consume %d total Nordic Runes across runs." % rm)

	# 6. BOSS SLAYING (21 x 5 = 105)
	for b in bosses:
		var bid: String = str(b["id"])
		var bname: String = str(b["name"])
		_add(out, "boss_1_%s" % bid,   "Slayer: %s" % bname,      "BOSS", "Defeat Major Pass Boss %s for the first time." % bname)
		_add(out, "boss_3_%s" % bid,   "%s Rival" % bname,        "BOSS", "Defeat Major Pass Boss %s 3 times." % bname)
		_add(out, "boss_10_%s" % bid,  "%s Nemesis" % bname,      "BOSS", "Defeat Major Pass Boss %s 10 times." % bname)
		_add(out, "boss_amb_%s" % bid, "%s Amber Trial" % bname,  "BOSS", "Defeat Major Pass Boss %s on Amber Craps or higher." % bname)
		_add(out, "boss_obs_%s" % bid, "%s Obsidian Bane" % bname,"BOSS", "Defeat Major Pass Boss %s on Obsidian Craps." % bname)

	# 7. PASSES, ENDLESS, CRAPS & VENUES (70)
	var pass_titles := [
		"First Gate", "Back Alley Clear", "Virtuous Start", "High Circuit Clear", "Gold Pavilion Clear",
		"Grand Salon Clear", "Sin Eater", "Cardinal Gate", "Sanctum Breached", "Pass Master",
	]
	for p in range(1, 11):
		var desc_p := "Clear Major Pass %d." % p
		if p == 3: desc_p = "Clear Major Pass 3 (Early Game)."
		elif p == 7: desc_p = "Clear Major Pass 7 (Mid Game)."
		elif p == 10: desc_p = "Clear Major Pass 10 and unlock Endless Mode."
		_add(out, "pass_%d" % p, pass_titles[p - 1], "PASS", desc_p)

	for ep in ENDLESS_MILESTONES:
		var ename := "Endless Pass %d" % ep
		var edesc := "Clear Endless Major Pass %d." % ep
		if ep == 15: ename = "Beyond Ten"; edesc = "Clear Endless Pass 15 (Theological Gauntlet)."
		elif ep == 20: ename = "Cosmic Engine"; edesc = "Clear Endless Pass 20."
		elif ep == 21: ename = "Limit Breaker"; edesc = "Clear Endless Pass 21."
		elif ep == 50: ename = "Half-Century Endless"
		elif ep == 100: ename = "Centurion of the Felt"
		elif ep == 300: ename = "Astral Boxcars Legend"
		_add(out, "endless_%d" % ep, ename, "PASS", edesc)

	for c in craps_stakes:
		var cid: String = str(c["id"])
		var short_id: String = cid.replace("_craps", "")
		var cname: String = str(c["name"])
		var tid := "craps_%s" % short_id
		var tname := "%s Escalator" % str(c["short"])
		var tdesc := "Clear Pass 10 on %s." % cname
		if tid == "craps_terracotta": tname = "Clay Escalator"
		elif tid == "craps_amber": tname = "Amber Gate"; tdesc = "Clear Pass 10 on Amber Craps (unlocking Special Die challenges)."
		elif tid == "craps_obsidian": tname = "Obsidian Crown"; tdesc = "Clear Pass 10 on Obsidian Craps (Max Difficulty!)."
		_add(out, tid, tname, "PASS", tdesc)

	for v in venues.slice(0, mini(10, venues.size())):
		var vid: String = str(v["id"])
		var city: String = str(v["city"])
		_add(out, "venue_%s" % vid, "Regular at %s" % city, "PASS", "Win 25 hands in %s (%s)." % [city, str(v["dealer"])])

	# 8. WEALTH, WAGERS & PAYOUTS (100)
	for bt in BANKROLL_TIERS:
		var lbl: String = str(bt["label"])
		var bdesc := "Break e999 and push your bankroll into NaN." if lbl == "NaN" else ("Reach %s bankroll in a single run." % lbl)
		_add(out, str(bt["id"]), str(bt["name"]), "WEALTH", bdesc)
	for wt in WAGER_TIERS:
		var lbl: String = str(wt["label"])
		var wdesc := "Wager NaN on a single roll." if lbl == "NaN" else ("Wager %s or more on a single roll." % lbl)
		_add(out, str(wt["id"]), str(wt["name"]), "WEALTH", wdesc)
	for pt in PAYOUT_TIERS:
		var lbl: String = str(pt["label"])
		var pdesc := "Score a NaN payout on a single roll." if lbl == "NaN" else ("Win %s or more on a single roll." % lbl)
		_add(out, str(pt["id"]), str(pt["name"]), "WEALTH", pdesc)

	# 9. ROLLS, STREAKS & MULTIPLIERS (100)
	for w in WIN_MILESTONES:
		var wid := "first_win" if w == 1 else ("wins_%d" % w)
		var wname := "First Blood" if w == 1 else ("Winner: %s Hands" % _comma_i(w))
		var wdesc := "Win your very first hand of Boxcars." if w == 1 else ("Win %s total hands across all runs." % _comma_i(w))
		_add(out, wid, wname, "ROLL", wdesc)
	for h in HAND_MILESTONES:
		_add(out, "hands_%d" % h, "Roller: %s Hands" % _comma_i(h), "ROLL", "Play %s total hands across all runs." % _comma_i(h))
	for s in STREAK_MILESTONES:
		var sid := "streak_%d" % s
		var sname := "%d-Hand Hot Streak" % s
		if s == 3: sname = "Heating Up"
		elif s == 5: sid = "on_fire"; sname = "On Fire"
		elif s == 10: sname = "Untouchable"
		_add(out, sid, sname, "ROLL", "Reach a %d-hand win streak." % s)
	for mt in MULT_MILESTONES:
		_add(out, str(mt["id"]), str(mt["name"]), "ROLL", "Win a single roll with a %s+ multiplier." % str(mt["label"]))
	for db in DOUBLES_MILESTONES:
		_add(out, "doubles_%d" % db, "Doubles Hunter %s" % _comma_i(db), "ROLL", "Win %s total hands with Doubles." % _comma_i(db))
	for pu in PUSH_MILESTONES:
		_add(out, "pushes_%d" % pu, "Deadlock %s" % _comma_i(pu), "ROLL", "Resolve %s total Push hands." % _comma_i(pu))
	for lo in LOSS_MILESTONES:
		_add(out, "losses_%d" % lo, "House Lesson %s" % _comma_i(lo), "ROLL", "Endure %s total lost hands and keep rolling." % _comma_i(lo))

	# 10. SHOP, PACKS & DEBT
	for sv in SHOP_VISIT_MILESTONES:
		_add(out, "shop_v_%d" % sv, "Back-Room Regular %d" % sv, "SHOP", "Enter the Back-Room Shop %s times." % _comma_i(sv))
	for rr in REROLL_MILESTONES:
		_add(out, "reroll_%d" % rr, "Fresh Stock %d" % rr, "SHOP", "Reroll the Shop %s total times." % _comma_i(rr))
	for sp in SPREE_MILESTONES:
		_add(out, "spree_%d" % sp, "Reroll Frenzy x%d" % sp, "SHOP", "Reroll %d times in a single Shop visit." % sp)
	for pk in PACK_TOTAL_MILESTONES:
		_add(out, "packs_%d" % pk, "Pack Ripper %d" % pk, "SHOP", "Unseal %s total Booster Packs." % _comma_i(pk))
	for pk_id in packs.keys():
		var pname: String = str(packs[pk_id].get("name", str(pk_id).to_upper()))
		for cnt in [1, 10, 50]:
			_add(out, "pk_%s_%d" % [str(pk_id), cnt], "%s x%d" % [pname, cnt], "SHOP", "Unseal %d %s booster pack(s)." % [cnt, pname])
	for bi in BUY_MILESTONES:
		_add(out, "bought_%d" % bi, "Big Spender %d" % bi, "SHOP", "Purchase %s total relics from Shops." % _comma_i(bi))
	for si in SELL_MILESTONES:
		_add(out, "sold_%d" % si, "Liquidator %d" % si, "SHOP", "Sell %s total relics from your docks." % _comma_i(si))
	for lc in [1, 5, 20]:
		_add(out, "lease_%d" % lc, "On Credit x%d" % lc, "SHOP", "Lease %d Zodiac(s) for 20%% down." % lc)
	for ec in [1, 5, 15]:
		_add(out, "extend_%d" % ec, "Tab Extended x%d" % ec, "SHOP", "Pay the 10%% Debt Collector extension fee %d time(s)." % ec)
	_add(out, "debt_buyout", "Paid in Full", "SHOP", "Buy out a leased Zodiac from the Debt Collector at 150%.")
	_add(out, "buyout_5", "Clean Slate x5", "SHOP", "Buy out 5 leased Zodiacs from the Debt Collector.")
	_add(out, "buyout_15", "Debt-Free Mogul", "SHOP", "Buy out 15 leased Zodiacs from the Debt Collector.")
	_add(out, "interest_50", "Compound Banker", "SHOP", "Collect Shop Cycle interest 50 times.")

	# 11. EDITIONS & ENGINE FEATS
	for eid in edition_order:
		var ed: Dictionary = editions[eid]
		var ename: String = str(ed["name"])
		var first_id := "pull_shadow" if eid == "shadow" else ("ed1_%s" % eid)
		var first_nm := "Phantom Slot" if eid == "shadow" else ("%s Misprint" % ename)
		var first_ds := "Acquire a Shadow Edition relic." if eid == "shadow" else ("Acquire a %s Edition relic." % ename)
		_add(out, first_id, first_nm, "ENGINE", first_ds)
		_add(out, "ed5_%s" % eid,  "%s Collector" % ename,  "ENGINE", "Acquire 5 %s Edition relics." % ename)
		_add(out, "ed25_%s" % eid, "%s Connoisseur" % ename,"ENGINE", "Acquire 25 %s Edition relics." % ename)

	_add(out, "pull_edition",    "Rare Misprint",         "ENGINE", "Acquire any Edition Zodiac, Tablet, or Rune.")
	_add(out, "exotic_awaken",   "Secret Awakened",       "ENGINE", "Complete a secret ritual to unlock your first Exotic Zodiac.")
	_add(out, "huanglong_exodia","Huanglong Awakened",    "ENGINE", "Hold all 4 Chinese Four Symbols Exotics at once to unlock the 4th die.")
	_add(out, "shadow_wunjo",    "Shadow Runesmith",      "ENGINE", "Unlock Wunjo by applying both Othala and Thurisaz in a single run.")
	_add(out, "tablet_lv10",     "Foil Slate",            "ENGINE", "Level any Phoenician Tablet to Lv 10 (Gold/Cyan Foil).")
	_add(out, "tablet_lv20",     "Prismatic Slate",       "ENGINE", "Level any Phoenician Tablet to Lv 20 (Polychrome RGB).")
	_add(out, "shani_clone",     "Seeing Double",         "ENGINE", "Sell an active Shani to permanently clone another Zodiac.")
	_add(out, "rahu_full",       "Rahu's Feast",          "ENGINE", "Swallow 3 Rare Zodiacs into Rahu.")
	_add(out, "taurus_feast",    "Bull Market",           "ENGINE", "Feed 5 Zodiacs to Taurus in a single run.")
	_add(out, "mirror_chain",    "Hall of Mirrors",       "ENGINE", "Hold both Surya and Chandra in your Right Dock at once.")
	_add(out, "heavy_load",      "Full House",            "ENGINE", "Fill every Right Dock Zodiac slot simultaneously.")
	_add(out, "capricorn_max",   "Mountain Peak",         "ENGINE", "Push Capricorn to its 15.0x pre-Endless cap.")
	_add(out, "boxcars_hit",     "Boxcars!",              "ENGINE", "Win a roll with natural 6-6 Boxcars.")
	_add(out, "snake_charmer",   "Snake Charmer",         "ENGINE", "Win a roll with Snake Eyes (1-1).")
	_add(out, "beat_faith",      "Leap of Faith",         "ENGINE", "Sacrifice a Zodiac to break Faith's lock and clear the Pass.")
	_add(out, "beat_justice",    "Inverted Scales",       "ENGINE", "Clear a Major Pass against Justice.")
	_add(out, "beat_lucre",      "Double Nothing",        "ENGINE", "Clear a Major Pass against Lucre.")
	_add(out, "chaos_clear",     "Agent of Chaos",        "ENGINE", "Clear Pass 10 with Chaos Mode enabled.")
	_add(out, "taw_used",        "Master Scribe",         "ENGINE", "Use the Taw Tablet to upgrade all equipped Tablets at once.")

	for sv in range(2, 25):
		var snm := "Celestial Sum %d" % sv if sv > 12 else ("Exact Sum %d" % sv)
		var sds := "Win a roll with an extra-die total sum of %d." % sv if sv > 12 else ("Win a roll with a final Player sum of %d." % sv)
		_add(out, "sum_w_%d" % sv, snm, "ENGINE", sds)

	_add(out, "capricorn_100x",   "Uncapped Mountain", "ENGINE", "Push uncapped Capricorn past +100x bonus in Endless.")
	_add(out, "sekhmet_negative", "Below Zero Sting",  "ENGINE", "Push the Dealer's total sum below 0 in Endless.")

	# 12. CAREER & CHALLENGES
	for r in RUN_MILESTONES:
		_add(out, "runs_%d" % r, "Table Veteran %d" % r, "CHALLENGE", "Complete %d total Boxcars run(s)." % r)
	for pw in PASS10_WIN_MILESTONES:
		_add(out, "p10wins_%d" % pw, "Pass Master x%d" % pw, "CHALLENGE", "Win Pass 10 %d total time(s)." % pw)
	for ai in ALLIN_MILESTONES:
		_add(out, "allin_w_%d" % ai, "All-In Nerves x%d" % ai, "CHALLENGE", "Win %d All-In wager(s)." % ai)
	_add(out, "naked_boss",    "Bare Knuckles",    "CHALLENGE", "Clear a Major Pass Boss with 0 Zodiacs equipped.")
	_add(out, "one_shot_boss", "One-Shot Boss",    "CHALLENGE", "Meet a Major Pass Boss quota in a single winning bet.")
	_add(out, "no_sell_p10",   "Hoarder's Crown",  "CHALLENGE", "Clear Pass 10 without selling a single relic all run.")
	_add(out, "no_reroll_p10", "First-Look Legend","CHALLENGE", "Clear Pass 10 without rerolling any Shop all run.")

	for dz in [10, 25, 50, 81, 90]:
		_add(out, "disc_z_%d" % dz, "Star Chart %d/90" % dz, "CHALLENGE", "Discover %d unique Zodiacs in the Catalogue." % dz)
	for dt in [5, 10, 15, 21]:
		_add(out, "disc_t_%d" % dt, "Clay Archive %d/21" % dt, "CHALLENGE", "Discover %d unique Phoenician Tablets in the Catalogue." % dt)
	for dr in [6, 12, 21, 24]:
		_add(out, "disc_r_%d" % dr, "Elder Futhark %d/24" % dr, "CHALLENGE", "Discover %d unique Nordic Runes in the Catalogue." % dr)
	_add(out, "stickers_100", "Sticker Tycoon", "CHALLENGE", "Accumulate 100+ total Craps sticker tiers across Zodiacs & Tablets.")

	return out


static func _add(out: Array[Dictionary], id: String, nm: String, tier: String, desc: String) -> void:
	out.append({
		"num": out.size() + 1,
		"id": id,
		"name": nm,
		"tier": tier,
		"desc": desc,
	})


static func _comma_i(n: int) -> String:
	var s := str(n)
	var res := ""
	var cnt := 0
	for i in range(s.length() - 1, -1, -1):
		if cnt > 0 and cnt % 3 == 0:
			res = "," + res
		res = s[i] + res
		cnt += 1
	return res
