extends Node

# ==============================================================================
# BOXCARS 1.0.0b2 — Complete Static Game Data
# - 6 Zodiac Color Systems (81 Base + 9 Secret Exotics + Huanglong Exodia)
# - 24 Holdable Elder Futhark Nordic Runes (8 Editions x 3 Target Aettir)
# - 8 Redesigned Editions (Zodiacs, Tablets & Dice; Astral replaces Eternal)
# - 10 Shops (6 Zodiac, 1 Nordic Rune, 1 Tablet, 2 Variety)
# - 15 Redesigned Starter Dice + 10 Redesigned Craps Stakes + 21 Bosses
# ==============================================================================

const VERSION := "1.0.0"

# Bespoke Exotic Ritual Seeds ("<ZODIACNAME>RITUAL") — each tailored to awaken & showcase its Exotic!
const RITUAL_SEEDS := {
	"OPHIUCHUSRITUAL": {
		"group": "ophiuchus",
		"exotics": ["ophiuchus"],
		"label": "OPHIUCHUS RITUAL",
		"pieces": ["capricorn", "scorpio", "sagittarius", "taurus"],
	},
	"AZUREDRAGONRITUAL": {
		"group": "si_ling",
		"exotics": ["azure_dragon", "vermilion_bird", "white_tiger", "black_tortoise"],
		"label": "SI LING (FOUR SYMBOLS) RITUAL",
		"pieces": ["dragon", "tiger", "rooster", "snake"],
	},
	"VERMILIONBIRDRITUAL": {
		"group": "si_ling",
		"exotics": ["azure_dragon", "vermilion_bird", "white_tiger", "black_tortoise"],
		"label": "SI LING (FOUR SYMBOLS) RITUAL",
		"pieces": ["dragon", "tiger", "rooster", "snake"],
	},
	"WHITETIGERRITUAL": {
		"group": "si_ling",
		"exotics": ["azure_dragon", "vermilion_bird", "white_tiger", "black_tortoise"],
		"label": "SI LING (FOUR SYMBOLS) RITUAL",
		"pieces": ["dragon", "tiger", "rooster", "snake"],
	},
	"BLACKTORTOISERITUAL": {
		"group": "si_ling",
		"exotics": ["azure_dragon", "vermilion_bird", "white_tiger", "black_tortoise"],
		"label": "SI LING (FOUR SYMBOLS) RITUAL",
		"pieces": ["dragon", "tiger", "rooster", "snake"],
	},
	"SILINGRITUAL": {
		"group": "si_ling",
		"exotics": ["azure_dragon", "vermilion_bird", "white_tiger", "black_tortoise"],
		"label": "SI LING (FOUR SYMBOLS) RITUAL",
		"pieces": ["dragon", "tiger", "rooster", "snake"],
	},
	"HUANGLONGRITUAL": {
		"group": "si_ling",
		"exotics": ["azure_dragon", "vermilion_bird", "white_tiger", "black_tortoise"],
		"label": "SI LING (FOUR SYMBOLS) RITUAL",
		"pieces": ["dragon", "tiger", "rooster", "snake"],
	},
	"BHRAMANRITUAL": {
		"group": "bhraman",
		"exotics": ["bhraman"],
		"label": "BHRAMAN RITUAL",
		"pieces": ["rahu", "mangala", "budha", "shukra", "ketu", "shani", "guru"],
	},
	"BANSHEERITUAL": {
		"group": "banshee",
		"exotics": ["banshee"],
		"label": "BANSHEE RITUAL",
		"pieces": ["ivy", "ash", "oak", "alder"],
	},
	"AMUNRARITUAL": {
		"group": "amun_ra",
		"exotics": ["amun_ra"],
		"label": "AMUN-RA RITUAL",
		"pieces": ["amun", "ra", "sekhmet", "thoth"],
	},
	"AMUN-RARITUAL": {
		"group": "amun_ra",
		"exotics": ["amun_ra"],
		"label": "AMUN-RA RITUAL",
		"pieces": ["amun", "ra", "sekhmet", "thoth"],
	},
	"HUNABKURITUAL": {
		"group": "hunab_ku",
		"exotics": ["hunab_ku"],
		"label": "HUNAB KU RITUAL",
		"pieces": ["ahau", "cauac", "etznab", "ix", "akbal"],
	},
}


static func get_ritual_seed_config(seed_str: String) -> Dictionary:
	return RITUAL_SEEDS.get(seed_str.strip_edges().to_upper(), {})

const COL_FELT := Color("#1C5840")
const COL_OBSIDIAN := Color("#140F0D")
const COL_SURFACE := Color("#231915")
const COL_SURFACE_ALT := Color("#36251E")
const COL_IVORY := Color("#EFE7D4")
const COL_GOLD := Color("#E2A63B")
const COL_CRIMSON := Color("#C93A3A")
const COL_CYAN := Color("#4FE3FF")
const COL_MUTED := Color("#B8A99A")
const COL_EMERALD_BRIGHT := Color("#289965")

const SHADER_CRT := 0
const SHADER_RAIN := 1
const SHADER_COINS := 2
const SHADER_GLITCH := 3
const SHADER_SNOW := 4
const SHADER_MATRIX := 5
const SHADER_STARS := 6
const SHADER_SINGULARITY := 7

const BASE_TABLET_SLOTS := 4
const BASE_ZODIAC_SLOTS := 5
const BASE_RUNE_SLOTS := 3
const MAX_TABLET_SLOTS := 4
const MAX_ZODIAC_SLOTS := 5

const TOTAL_PASSES := 10
const UNCAP_PASSE := 20
const BASE_INTEREST_RATE := 0.10
const MAX_INTEREST_RATE := 0.50

const TABLET_MULT_PER_LEVEL := 0.5
const TABLET_WEIGHT_PER_LEVEL := 0.04
const CAPRICORN_MAX_BONUS := 15.0
const RARE_SCALING_CAP := 5.0

# Hidden rarity tier weights (scaled x10 for exact 65% / 30% / 4.5% / 0.5% — NEVER shown in UI!)
const RARITY_WEIGHTS := {
	"COMMON": 650,
	"RARE": 300,
	"MYTHIC": 45,
	"EXOTIC": 5,
}
const ECLIPSE_VAULT_RARITY_WEIGHTS := {
	"COMMON": 550,
	"RARE": 345,
	"MYTHIC": 95,
	"EXOTIC": 10,
}

# Hidden Zodiac category weights in Variety shops (Vedic strictly lowest!)
const VARIETY_CATEGORY_WEIGHTS := {
	"WESTERN": 19,
	"CHINESE": 19,
	"CELTIC": 19,
	"EGYPTIAN": 19,
	"MAYAN": 18,
	"VEDIC": 6,
}

const ZODIAC_CATEGORIES := ["WESTERN", "CHINESE", "VEDIC", "CELTIC", "EGYPTIAN", "MAYAN"]
const CHINESE_FOUR_SYMBOLS := ["azure_dragon", "vermilion_bird", "white_tiger", "black_tortoise"]
const EXOTIC_IDS := [
	"ophiuchus",
	"azure_dragon", "vermilion_bird", "white_tiger", "black_tortoise",
	"bhraman", "banshee", "amun_ra", "hunab_ku",
]
const SHADOW_RUNE_IDS := ["othala", "thurisaz", "wunjo"]

const EDITION_SPAWN_CHANCE := 0.06
const SHOP_REROLL_BANKROLL_RATE := 0.10
const SHOP_REROLL_COMPOUND := 1.50
const LOAN_UPFRONT_RATE := 0.20
const LOAN_EXTEND_RATE := 0.10
const LOAN_BUYOUT_RATE := 1.50

# ==============================================================================
# 10 REDESIGNED ESCALATOR CRAPS STAKES (Cumulative!)
# ==============================================================================
const CRAPS_STAKES := [
	{
		"id": "ivory_craps", "idx": 0, "name": "IVORY CRAPS", "short": "IVORY",
		"accent": Color("#EFE7D4"), "unlocks_die": "",
		"stipulation": "Clean baseline: $10K start, 0% Dealer bias, 10%->50% interest, 3 Rune Pouch slots, standard quotas.",
	},
	{
		"id": "terracotta_craps", "idx": 1, "name": "TERRACOTTA CRAPS", "short": "TERRA",
		"accent": Color("#D97757"), "unlocks_die": "terracotta",
		"stipulation": "Tablet Pressure: -1 Left Dock Tablet slot (3 base max); un-tableted pairs pay -0.25x base mult.",
	},
	{
		"id": "bone_craps", "idx": 2, "name": "BONE CRAPS", "short": "BONE",
		"accent": Color("#E64844"), "unlocks_die": "bone",
		"stipulation": "Table Vig: Doubles pay 2.5x (down from 3x); Pushes cost 10% of wager unless protected.",
	},
	{
		"id": "brass_craps", "idx": 3, "name": "BRASS CRAPS", "short": "BRASS",
		"accent": Color("#F5B841"), "unlocks_die": "brass",
		"stipulation": "Tighter Vault: Starting bankroll drops to $5,000; shop interest starts at 5% (caps at 25%).",
	},
	{
		"id": "jade_craps", "idx": 4, "name": "JADE CRAPS", "short": "JADE",
		"accent": Color("#34D399"), "unlocks_die": "jade",
		"stipulation": "Loaded House: Dealer gains 15% best-of-2 bias; Dealer wins ties on 7.",
	},
	{
		"id": "quartz_craps", "idx": 5, "name": "QUARTZ CRAPS", "short": "QUARTZ",
		"accent": Color("#F472B6"), "unlocks_die": "quartz",
		"stipulation": "Quota Surge: Major Boss Quotas scale +40% steeper across Passes 1-10; -1 Rune Pouch slot (2 base max).",
	},
	{
		"id": "amber_craps", "idx": 6, "name": "AMBER CRAPS", "short": "AMBER",
		"accent": Color("#F59E0B"), "unlocks_die": "amber",
		"stipulation": "Price Inflation: All Shop, Rune & Pack prices +25%; shop rerolls start at 0.15x bankroll.",
	},
	{
		"id": "glass_craps", "idx": 7, "name": "GLASS CRAPS", "short": "GLASS",
		"accent": Color("#7DD3FC"), "unlocks_die": "glass",
		"stipulation": "Mirrored House: 20% chance Shop Zodiacs & Tablets spawn Reverse (REV); 1 shop slot starts locked per shop.",
	},
	{
		"id": "onyx_craps", "idx": 8, "name": "ONYX CRAPS", "short": "ONYX",
		"accent": Color("#CBD5E1"), "unlocks_die": "onyx",
		"stipulation": "Tighter Dock: -1 Right Dock Zodiac slot (4 base max); 1 random Zodiac silenced on the first bet of each Pass.",
	},
	{
		"id": "obsidian_craps", "idx": 9, "name": "OBSIDIAN CRAPS", "short": "OBSID",
		"accent": Color("#A855F7"), "unlocks_die": "obsidian",
		"stipulation": "High Roller Gauntlet: Dealer bias rises to 25%, Boss Quotas +65% steeper, & Pass 10 Boss triggers 2 Boss blind effects.",
	},
]

# ==============================================================================
# 15 REDESIGNED STARTER DICE
# 0..9   = 10 Material Dice (Ivory free; 1..9 unlock in chain: Craps N w/ Die N-1!)
# 10..14 = 5 Special Dice (clear Quartz..Obsidian Die on Amber Craps+)
# ==============================================================================
const STARTER_DICE := [
	{
		"id": "ivory", "idx": 0, "name": "IVORY DIE", "unlock_kind": "FREE", "unlock_req": "", "unlock_req_die": "",
		"upside": "Standard baseline run with clean casino dice.",
		"drawback": "None", "accent": Color("#EFE7D4"),
	},
	{
		"id": "terracotta", "idx": 1, "name": "TERRACOTTA DIE", "unlock_kind": "CRAPS_CHAIN", "unlock_req": "terracotta_craps", "unlock_req_die": "ivory",
		"upside": "Start with 1 random Lv 3 Tablet; upgraded Tablets apply globally off-dock.",
		"drawback": "-1 Right Dock Zodiac slot", "accent": Color("#D97757"),
	},
	{
		"id": "bone", "idx": 2, "name": "BONE DIE", "unlock_kind": "CRAPS_CHAIN", "unlock_req": "bone_craps", "unlock_req_die": "terracotta",
		"upside": "All Pushes automatically count as Wins.",
		"drawback": "Doubles pay 2x instead of 3x", "accent": Color("#E64844"),
	},
	{
		"id": "brass", "idx": 3, "name": "BRASS DIE", "unlock_kind": "CRAPS_CHAIN", "unlock_req": "brass_craps", "unlock_req_die": "bone",
		"upside": "Start with $10,000; +10% shop interest added on every loss (up to cap).",
		"drawback": "-1 Right Dock Zodiac slot", "accent": Color("#F5B841"),
	},
	{
		"id": "jade", "idx": 4, "name": "JADE DIE", "unlock_kind": "CRAPS_CHAIN", "unlock_req": "jade_craps", "unlock_req_die": "brass",
		"upside": "Chinese & Mayan Zodiacs cost -50% in shops.",
		"drawback": "Western & Celtic Zodiacs cost +50%", "accent": Color("#34D399"),
	},
	{
		"id": "quartz", "idx": 5, "name": "QUARTZ DIE", "unlock_kind": "CRAPS_CHAIN", "unlock_req": "quartz_craps", "unlock_req_die": "jade",
		"upside": "Win-streak & scaling Zodiacs start at 50% of max threshold on buy.",
		"drawback": "Base win multiplier is 1.75x (down from 2.0x)", "accent": Color("#F472B6"),
	},
	{
		"id": "amber", "idx": 6, "name": "AMBER DIE", "unlock_kind": "CRAPS_CHAIN", "unlock_req": "amber_craps", "unlock_req_die": "quartz",
		"upside": "Click 1 rolled Player die to freeze its face until the next Shop Cycle.",
		"drawback": "Earn $0 shop interest while a die is encased", "accent": Color("#F59E0B"),
	},
	{
		"id": "glass", "idx": 7, "name": "GLASS DIE", "unlock_kind": "CRAPS_CHAIN", "unlock_req": "glass_craps", "unlock_req_die": "amber",
		"upside": "All Wins pay +0.5x base multiplier.",
		"drawback": "Every 3 consecutive losses shatters 1 random lowest-rarity Zodiac", "accent": Color("#7DD3FC"),
	},
	{
		"id": "onyx", "idx": 8, "name": "ONYX DIE", "unlock_kind": "CRAPS_CHAIN", "unlock_req": "onyx_craps", "unlock_req_die": "glass",
		"upside": "Top Right Dock Zodiac (Index 0) triggers twice per roll.",
		"drawback": "-2 Right Dock Zodiac slots", "accent": Color("#CBD5E1"),
	},
	{
		"id": "obsidian", "idx": 9, "name": "OBSIDIAN DIE", "unlock_kind": "CRAPS_CHAIN", "unlock_req": "obsidian_craps", "unlock_req_die": "onyx",
		"upside": "Click 1 rolled Player die to reroll it once per turn.",
		"drawback": "Shop prices +20%", "accent": Color("#A855F7"),
	},
	# --- 5 SPECIAL DICE (Clear Quartz..Obsidian Die on Amber Craps+) ---
	{
		"id": "chrono", "idx": 10, "name": "CHRONO DIE", "unlock_kind": "DIE_AMBER", "unlock_req": "quartz", "unlock_req_die": "quartz",
		"upside": "Win streaks only reset after 3 consecutive losses; 3rd Aett Dice Runes last +1 extra Pass.",
		"drawback": "-1 Nordic Rune Pouch slot", "accent": Color("#CD853F"),
	},
	{
		"id": "pyrite", "idx": 11, "name": "PYRITE DIE", "unlock_kind": "DIE_AMBER", "unlock_req": "amber", "unlock_req_die": "amber",
		"upside": "Shop interest cap +25%; Bronze/Silver/Gold editions appear 2x more often.",
		"drawback": "Base win multiplier is 1.5x (scale via economy/editions)", "accent": Color("#FACC15"),
	},
	{
		"id": "lead", "idx": 12, "name": "LEAD DIE", "unlock_kind": "DIE_AMBER", "unlock_req": "glass", "unlock_req_die": "glass",
		"upside": "+1 Zodiac slot, +1 Tablet slot, & +1 Nordic Rune Pouch slot.",
		"drawback": "Dealer gains 1 random Zodiac every Shop Cycle", "accent": Color("#94A3B8"),
	},
	{
		"id": "chaos", "idx": 13, "name": "CHAOS DIE", "unlock_kind": "DIE_AMBER", "unlock_req": "onyx", "unlock_req_die": "onyx",
		"upside": "Wins swing 0.5x-1.5x; losses refund 0-50%; shop prices swing -50% to +50%.",
		"drawback": "Right Dock Zodiac order shuffles every round", "accent": Color("#EC4899"),
	},
	{
		"id": "eclipse", "idx": 14, "name": "ECLIPSE DIE", "unlock_kind": "DIE_AMBER", "unlock_req": "obsidian", "unlock_req_die": "obsidian",
		"upside": "Both top (Index 0) and bottom (Last) Right Dock Zodiacs trigger twice.",
		"drawback": "Shop prices +100% (doubled)", "accent": Color("#FDE047"),
	},
]

# ==============================================================================
# 8 REDESIGNED EDITIONS (Attachable to Zodiacs, Tablets & Dice via Nordic Runes!)
# Astral (AST) replaces Eternal (ETR); Shadow (SHD) grants +1 slot / +1 die!
# ==============================================================================
const EDITIONS := {
	"bronze":    {"id": "bronze",    "name": "BRONZE",    "rarity": "COMMON", "weight": 30, "color": Color("#CD7F32"), "short": "BRZ", "desc": "Pays +25% of wager on trigger/roll.", "dice_desc": "Pays +25% of wager on roll."},
	"silver":    {"id": "silver",    "name": "SILVER",    "rarity": "RARE",   "weight": 20, "color": Color("#D8E2EC"), "short": "SLV", "desc": "Pays +50% of wager on trigger/roll.", "dice_desc": "Pays +50% of wager on roll."},
	"rune":      {"id": "rune",      "name": "RUNE",      "rarity": "RARE",   "weight": 14, "color": Color("#38BDF8"), "short": "RUN", "desc": "Upgrades 1 random tableted pair (+1 Lv) on trigger.", "dice_desc": "Upgrades 1 random tableted pair (+1 Lv) on roll."},
	"prismatic": {"id": "prismatic", "name": "PRISMATIC", "rarity": "RARE",   "weight": 12, "color": Color("#4FE3FF"), "short": "PRM", "desc": "2x multiplier on trigger (Zodiac/Tablet).", "dice_desc": "2x die value on roll."},
	"reverse":   {"id": "reverse",   "name": "REVERSE",   "rarity": "RARE",   "weight": 10, "color": Color("#F472B6"), "short": "REV", "desc": "Reverses trigger polarity (+0.5x on off-trigger / 50% save on loss).", "dice_desc": "Inverts die face (1<->6, 2<->5, 3<->4)."},
	"gold":      {"id": "gold",      "name": "GOLD",      "rarity": "MYTHIC", "weight": 7,  "color": Color("#FDE047"), "short": "GLD", "desc": "Pays +100% of wager + 0.5x compounding wager returns.", "dice_desc": "Pays +100% of wager + 0.5x compounding returns."},
	"astral":    {"id": "astral",    "name": "ASTRAL",    "rarity": "MYTHIC", "weight": 5,  "color": Color("#C084FC"), "short": "AST", "desc": "Double trigger (2x) on Zodiac/Tablet.", "dice_desc": "Copies other die face (making Doubles!)."},
	"shadow":    {"id": "shadow",    "name": "SHADOW",    "rarity": "EXOTIC", "weight": 2,  "color": Color("#818CF8"), "short": "SHD", "desc": "+1 Zodiac slot / +1 Tablet slot while held.", "dice_desc": "+1 extra Player die (p3) while inscribed."},
}

const EDITION_ORDER := ["bronze", "silver", "rune", "prismatic", "reverse", "gold", "astral", "shadow"]

# ==============================================================================
# 24 HOLDABLE ELDER FUTHARK NORDIC RUNES (8 Editions x 3 Aettir)
# 1st Aett: Zodiac Runes (Permanent on Zodiac)
# 2nd Aett: Tablet Runes (Permanent on Tablet)
# 3rd Aett: Dice Runes (3 Triggers / 1 Pass on Player Dice Pool)
# ==============================================================================
const NORDIC_RUNES := [
	# --- 1st AETT: ZODIAC RUNES (Grants Edition directly onto a random Zodiac!) ---
	{"id": "fehu",     "name": "FEHU",     "aett": "ZODIAC", "edition": "bronze",    "rarity": "COMMON", "base_price": 800,  "desc": "1 in 4 chance to grant Bronze (BRZ) onto a random Zodiac: +25% wager on trigger."},
	{"id": "ansuz",    "name": "ANSUZ",    "aett": "ZODIAC", "edition": "silver",    "rarity": "RARE",   "base_price": 1200, "desc": "1 in 2 chance to grant Silver (SLV) onto a random Zodiac: +50% wager on trigger."},
	{"id": "kenaz",    "name": "KENAZ",    "aett": "ZODIAC", "edition": "rune",      "rarity": "RARE",   "base_price": 1200, "desc": "1 in 2 chance to grant Rune (RUN) onto a random Zodiac: +1 Lv to a random Tablet on trigger."},
	{"id": "dagaz",    "name": "DAGAZ",    "aett": "ZODIAC", "edition": "prismatic", "rarity": "RARE",   "base_price": 1400, "desc": "1 in 2 chance to grant Prismatic (PRM) onto a random Zodiac: 2x multiplier on trigger."},
	{"id": "perthro",  "name": "PERTHRO",  "aett": "ZODIAC", "edition": "reverse",   "rarity": "RARE",   "base_price": 1200, "desc": "1 in 2 chance to grant Reverse (REV) onto a random Zodiac: reverses polarity (+0.5x / 50% save)."},
	{"id": "sowilo",   "name": "SOWILO",   "aett": "ZODIAC", "edition": "gold",      "rarity": "MYTHIC", "base_price": 1800, "desc": "1 in 1 (guaranteed) to grant Gold (GLD) onto a random Zodiac: +100% wager + 0.5x compounding returns."},
	{"id": "uruz",     "name": "URUZ",     "aett": "ZODIAC", "edition": "astral",    "rarity": "MYTHIC", "base_price": 1800, "desc": "1 in 1 (guaranteed) to grant Astral (AST) onto a random Zodiac: double trigger (2x) every roll."},
	{"id": "othala",   "name": "OTHALA",   "aett": "ZODIAC", "edition": "shadow",    "rarity": "EXOTIC", "base_price": 2600, "locked_by_default": true, "unlock_hint": "Acquire a natural Shadow Zodiac in a Shop (unseeded).", "desc": "1 in 1 (guaranteed) to grant Shadow (SHD) onto a random Zodiac: +1 Right Dock Zodiac slot."},

	# --- 2nd AETT: TABLET RUNES (Grants Edition directly onto a random Tablet!) ---
	{"id": "hagalaz",  "name": "HAGALAZ",  "aett": "TABLET", "edition": "bronze",    "rarity": "COMMON", "base_price": 800,  "desc": "1 in 4 chance to grant Bronze (BRZ) onto a random Tablet: +25% wager when pair rolls."},
	{"id": "jera",     "name": "JERA",     "aett": "TABLET", "edition": "silver",    "rarity": "RARE",   "base_price": 1200, "desc": "1 in 2 chance to grant Silver (SLV) onto a random Tablet: +50% wager when pair rolls."},
	{"id": "isa",      "name": "ISA",      "aett": "TABLET", "edition": "rune",      "rarity": "RARE",   "base_price": 1200, "desc": "1 in 2 chance to grant Rune (RUN) onto a random Tablet: +1 Lv to a random Tablet when pair rolls."},
	{"id": "algiz",    "name": "ALGIZ",    "aett": "TABLET", "edition": "prismatic", "rarity": "RARE",   "base_price": 1400, "desc": "1 in 2 chance to grant Prismatic (PRM) onto a random Tablet: 2x Tablet multiplier when pair rolls."},
	{"id": "nauthiz",  "name": "NAUTHIZ",  "aett": "TABLET", "edition": "reverse",   "rarity": "RARE",   "base_price": 1200, "desc": "1 in 2 chance to grant Reverse (REV) onto a random Tablet: reverses polarity when pair rolls."},
	{"id": "eihwaz",   "name": "EIHWAZ",   "aett": "TABLET", "edition": "gold",      "rarity": "MYTHIC", "base_price": 1800, "desc": "1 in 1 (guaranteed) to grant Gold (GLD) onto a random Tablet: +100% wager + 0.5x compounding returns."},
	{"id": "raidho",   "name": "RAIDHO",   "aett": "TABLET", "edition": "astral",    "rarity": "MYTHIC", "base_price": 1800, "desc": "1 in 1 (guaranteed) to grant Astral (AST) onto a random Tablet: Tablet triggers twice (2x) when pair rolls."},
	{"id": "thurisaz", "name": "THURISAZ", "aett": "TABLET", "edition": "shadow",    "rarity": "EXOTIC", "base_price": 2600, "locked_by_default": true, "unlock_hint": "Acquire a natural Shadow Tablet in a Shop (unseeded).", "desc": "1 in 1 (guaranteed) to grant Shadow (SHD) onto a random Tablet: +1 Left Dock Tablet slot."},

	# --- 3rd AETT: DICE RUNES (Temporary: 3 Triggers or 1 Pass on Dice Pool) ---
	{"id": "tiwaz",    "name": "TIWAZ",    "aett": "DICE",   "edition": "bronze",    "rarity": "COMMON", "base_price": 700,  "desc": "1 in 4 chance on Dice Pool (3 rolls / 1 Pass): pays +25% of wager on every roll."},
	{"id": "mannaz",   "name": "MANNAZ",   "aett": "DICE",   "edition": "silver",    "rarity": "RARE",   "base_price": 1100, "desc": "1 in 2 chance on Dice Pool (3 rolls / 1 Pass): pays +50% of wager on every roll."},
	{"id": "ehwaz",    "name": "EHWAZ",    "aett": "DICE",   "edition": "rune",      "rarity": "RARE",   "base_price": 1100, "desc": "1 in 2 chance on Dice Pool (3 rolls / 1 Pass): upgrades 1 random tableted pair (+1 Lv) each roll."},
	{"id": "laguz",    "name": "LAGUZ",    "aett": "DICE",   "edition": "prismatic", "rarity": "RARE",   "base_price": 1300, "desc": "1 in 2 chance on Dice Pool (3 rolls / 1 Pass): 2x value on your highest die."},
	{"id": "berkano",  "name": "BERKANO",  "aett": "DICE",   "edition": "reverse",   "rarity": "RARE",   "base_price": 1100, "desc": "1 in 2 chance on Dice Pool (3 rolls / 1 Pass): inverts your dice faces (1<->6, 2<->5, 3<->4)."},
	{"id": "ingwaz",   "name": "INGWAZ",   "aett": "DICE",   "edition": "gold",      "rarity": "MYTHIC", "base_price": 1700, "desc": "1 in 1 (guaranteed) on Dice Pool (3 rolls / 1 Pass): +100% wager + 0.5x compounding returns."},
	{"id": "gebo",     "name": "GEBO",     "aett": "DICE",   "edition": "astral",    "rarity": "MYTHIC", "base_price": 1700, "desc": "1 in 1 (guaranteed) on Dice Pool (3 rolls / 1 Pass): copies your other die (instant Doubles!)."},
	{"id": "wunjo",    "name": "WUNJO",    "aett": "DICE",   "edition": "shadow",    "rarity": "EXOTIC", "base_price": 2600, "locked_by_default": true, "unlock_hint": "Apply both Othala and Thurisaz in a single unseeded run.", "desc": "1 in 1 (guaranteed) on Dice Pool (3 rolls / 1 Pass): adds an extra 3rd Player die (p3) to your roll!"},
]

# ==============================================================================
# BANKROLL-RELATIVE 10-PASS + ENDLESS ECONOMY
# ==============================================================================
const PASSE_CONFIG := [
	{"passe": 1,  "quota_floor": 7500.0,         "quota_mult": 0.75, "min_stake": 1000.0,     "stage": "EARLY", "tier_name": "PASS 1 // UNDERGROUND"},
	{"passe": 2,  "quota_floor": 20000.0,        "quota_mult": 1.00, "min_stake": 2500.0,     "stage": "EARLY", "tier_name": "PASS 2 // BACK ALLEY"},
	{"passe": 3,  "quota_floor": 60000.0,        "quota_mult": 1.25, "min_stake": 6000.0,     "stage": "EARLY", "tier_name": "PASS 3 // VELVET ROOM"},
	{"passe": 4,  "quota_floor": 250000.0,       "quota_mult": 1.50, "min_stake": 20000.0,    "stage": "MID",   "tier_name": "PASS 4 // HIGH CIRCUIT"},
	{"passe": 5,  "quota_floor": 1000000.0,      "quota_mult": 1.85, "min_stake": 75000.0,    "stage": "MID",   "tier_name": "PASS 5 // GOLD PAVILION"},
	{"passe": 6,  "quota_floor": 5000000.0,      "quota_mult": 2.25, "min_stake": 300000.0,   "stage": "MID",   "tier_name": "PASS 6 // GRAND SALON"},
	{"passe": 7,  "quota_floor": 25000000.0,     "quota_mult": 2.75, "min_stake": 1200000.0,  "stage": "MID",   "tier_name": "PASS 7 // SYNDICATE PIT"},
	{"passe": 8,  "quota_floor": 150000000.0,    "quota_mult": 3.25, "min_stake": 5000000.0,  "stage": "LATE",  "tier_name": "PASS 8 // CARDINAL HALL"},
	{"passe": 9,  "quota_floor": 1000000000.0,   "quota_mult": 3.75, "min_stake": 25000000.0, "stage": "LATE",  "tier_name": "PASS 9 // SANCTUM VAULT"},
	{"passe": 10, "quota_floor": 10000000000.0,  "quota_mult": 4.50, "min_stake": 150000000.0,"stage": "LATE",  "tier_name": "PASS 10 // FINAL JUDGMENT"},
]

# ==============================================================================
# 21 REDESIGNED MAJOR PASS BOSSES (1.0.0b2)
# ==============================================================================
const BOSSES := [
	# --- 7 HEAVENLY VIRTUES ---
	{"id": "charity",    "group": "HEAVENLY",    "name": "CHARITY",    "shader": SHADER_COINS, "base": Color("#1D524A"), "accent": Color("#5EEAD4"), "neon": Color("#F5B841"), "rule": "RULE: Wins gain +1.5x mult, BUT wagers above 25% of bankroll pay 0x (Push)."},
	{"id": "kindness",   "group": "HEAVENLY",    "name": "KINDNESS",   "shader": SHADER_RAIN,  "base": Color("#1A4E63"), "accent": Color("#7BC9FF"), "neon": Color("#4FE3FF"), "rule": "RULE: Losses refund 50% of wager, BUT Dealer rolls with 25% best-of-2 bias."},
	{"id": "patience",   "group": "HEAVENLY",    "name": "PATIENCE",   "shader": SHADER_CRT,   "base": Color("#233E4A"), "accent": Color("#E2A63B"), "neon": Color("#4FE3FF"), "rule": "RULE: Win profits are halved (0.5x scale); losses refund 50% of wager."},
	{"id": "diligence",  "group": "HEAVENLY",    "name": "DILIGENCE",  "shader": SHADER_COINS, "base": Color("#4D3E1C"), "accent": Color("#F5B841"), "neon": Color("#FF9F1C"), "rule": "RULE: Bet 1 profit scales at 0.25x; each extra bet this Boss adds +0.25x."},
	{"id": "temperance", "group": "HEAVENLY",    "name": "TEMPERANCE", "shader": SHADER_SNOW,  "base": Color("#22344D"), "accent": Color("#8BD3FF"), "neon": Color("#E2A63B"), "rule": "RULE: Balanced sums (6-8) pay 3x; extreme sums (2-5 or 9-12) become Pushes."},
	{"id": "humility",   "group": "HEAVENLY",    "name": "HUMILITY",   "shader": SHADER_CRT,   "base": Color("#29362C"), "accent": Color("#B8A99A"), "neon": Color("#E2A63B"), "rule": "RULE: All Zodiac multipliers disabled; wins pay flat 2.0x (Tablets & Dice Editions still apply)."},
	{"id": "chastity",   "group": "HEAVENLY",    "name": "CHASTITY",   "shader": SHADER_STARS, "base": Color("#1D2E4F"), "accent": Color("#E0F2FE"), "neon": Color("#4FE3FF"), "rule": "RULE: First winning pair locks (+0.5x streak on repeats); winning with a different pair Pushes & becomes the new lock."},

	# --- 7 SINS ---
	{"id": "greed",      "group": "SIN",         "name": "GREED",      "shader": SHADER_COINS, "base": Color("#57431D"), "accent": Color("#FDE047"), "neon": Color("#E64844"), "rule": "RULE: You MUST wager at least 50% of your bankroll on every roll."},
	{"id": "envy",       "group": "SIN",         "name": "ENVY",       "shader": SHADER_MATRIX,"base": Color("#184A38"), "accent": Color("#34D399"), "neon": Color("#E64844"), "rule": "RULE: Dealer copies your Index 0 (top-most) Zodiac ability for the entire Boss fight."},
	{"id": "wrath",      "group": "SIN",         "name": "WRATH",      "shader": SHADER_GLITCH,"base": Color("#591C22"), "accent": Color("#EF4444"), "neon": Color("#FF9F1C"), "rule": "RULE: Every lost roll permanently destroys 1 random lowest-rarity equipped Zodiac."},
	{"id": "sloth",      "group": "SIN",         "name": "SLOTH",      "shader": SHADER_RAIN,  "base": Color("#2A2C3B"), "accent": Color("#94A3B8"), "neon": Color("#64748B"), "rule": "RULE: All win streaks (including Capricorn, Leo & Amun) frozen at 0; Dice Runes lose 2 triggers on play."},
	{"id": "pride",      "group": "SIN",         "name": "PRIDE",      "shader": SHADER_COINS, "base": Color("#4A2044"), "accent": Color("#F5B841"), "neon": Color("#C084FC"), "rule": "RULE: High Player totals (10, 11, or 12) are Inverted (6->1, 5->2, 4->3) before scoring."},
	{"id": "gluttony",   "group": "SIN",         "name": "GLUTTONY",   "shader": SHADER_GLITCH,"base": Color("#4D231A"), "accent": Color("#FB923C"), "neon": Color("#E64844"), "rule": "RULE: Every 3rd roll eats 1 held Nordic Rune (or downgrades 1 Tablet -1 Lv if Pouch is empty)."},
	{"id": "lust",       "group": "SIN",         "name": "LUST",       "shader": SHADER_COINS, "base": Color("#5E1B3A"), "accent": Color("#F472B6"), "neon": Color("#E64844"), "rule": "RULE: Doubles lose bonus mult and force a 2x Double-or-Nothing next bet."},

	# --- 3 CARDINAL VIRTUES ---
	{"id": "prudence",   "group": "CARDINAL",    "name": "PRUDENCE",   "shader": SHADER_MATRIX,"base": Color("#1A3959"), "accent": Color("#38BDF8"), "neon": Color("#F5B841"), "rule": "RULE: Dealer's next roll is revealed upfront, BUT Chinese Zodiacs & Dice Runes are locked (no rerolls/mutations)."},
	{"id": "justice",    "group": "CARDINAL",    "name": "JUSTICE",    "shader": SHADER_STARS, "base": Color("#2B224C"), "accent": Color("#F5B841"), "neon": Color("#4FE3FF"), "rule": "RULE: Dealer's dice are veiled — cannot see or target either Dealer die (blocks Scorpio, Monkey, Goat, Tiger)."},
	{"id": "fortitude",  "group": "CARDINAL",    "name": "FORTITUDE",  "shader": SHADER_SNOW,  "base": Color("#2B3B4E"), "accent": Color("#F59E0B"), "neon": Color("#E64844"), "rule": "RULE: Wins add +0.5x to BOTH your streak & Dealer's streak (losses drain extra bankroll)."},

	# --- 4 THEOLOGICAL ---
	{"id": "faith",      "group": "THEOLOGICAL", "name": "FAITH",      "shader": SHADER_SINGULARITY, "base": Color("#1E1238"), "accent": Color("#FAD987"), "neon": Color("#4FE3FF"), "rule": "RULE: ALL Zodiacs are disabled until you sacrifice (sell) 1 Zodiac during the Boss fight."},
	{"id": "hope",       "group": "THEOLOGICAL", "name": "HOPE",       "shader": SHADER_STARS,       "base": Color("#122645"), "accent": Color("#4FE3FF"), "neon": Color("#F5B841"), "rule": "RULE: 1 random Right Dock Zodiac and 1 random Left Dock Tablet are disabled on every bet."},
	{"id": "lucre",      "group": "THEOLOGICAL", "name": "LUCRE",      "shader": SHADER_GLITCH,      "base": Color("#3D151B"), "accent": Color("#F5B841"), "neon": Color("#EF4444"), "rule": "RULE: Every loss locks next bet into Double-or-Nothing (2x -> 4x -> 8x until win!)."},
	{"id": "despair",    "group": "THEOLOGICAL", "name": "DESPAIR",    "shader": SHADER_SINGULARITY, "base": Color("#0B0718"), "accent": Color("#C084FC"), "neon": Color("#E64844"), "rule": "RULE: Bankroll drains 25% after EVERY bet; all Pushes count as Losses."},
]

const STANDARD_VENUES := [
	{"id": "havana",       "city": "HAVANA",       "dealer": "THE SMUGGLER",    "quote": "Warm up the dice. Build your stack.",       "shader": SHADER_CRT,         "base": Color("#1E6146"), "accent": Color("#E2A63B"), "neon": Color("#4FE3FF"), "emblem": "smuggler"},
	{"id": "mumbai",       "city": "MUMBAI",       "dealer": "THE AUNT",        "quote": "Monsoon outside, brass tables inside.",     "shader": SHADER_RAIN,        "base": Color("#1A4E63"), "accent": Color("#E2A63B"), "neon": Color("#4FE3FF"), "emblem": "aunt"},
	{"id": "macau",        "city": "MACAU",        "dealer": "THE LORD",        "quote": "Fortune favors the calmest hand.",          "shader": SHADER_COINS,       "base": Color("#57242A"), "accent": Color("#E2A63B"), "neon": Color("#E64844"), "emblem": "lord"},
	{"id": "london",       "city": "LONDON",       "dealer": "THE BANKER",      "quote": "Rain on the Thames. Interest on the felt.", "shader": SHADER_RAIN,        "base": Color("#22344D"), "accent": Color("#E2A63B"), "neon": Color("#4FE3FF"), "emblem": "banker"},
	{"id": "dubai",        "city": "DUBAI",        "dealer": "THE SHEIKH",      "quote": "Gold towers touch the sky.",                "shader": SHADER_COINS,       "base": Color("#57431D"), "accent": Color("#F5B841"), "neon": Color("#4FE3FF"), "emblem": "sheikh"},
	{"id": "neo_tokyo",    "city": "NEO-TOKYO",    "dealer": "THE HACKER",      "quote": "Stack your dock. Break the odds.",          "shader": SHADER_GLITCH,      "base": Color("#2E2154"), "accent": Color("#4FE3FF"), "neon": Color("#E64844"), "emblem": "hacker"},
	{"id": "moscow",       "city": "MOSCOW",       "dealer": "THE GENERAL",     "quote": "Cold hands, sharper instincts.",            "shader": SHADER_SNOW,        "base": Color("#23364D"), "accent": Color("#8BD3FF"), "neon": Color("#E64844"), "emblem": "general"},
	{"id": "singapore",    "city": "SINGAPORE",    "dealer": "THE ARCHITECT",   "quote": "Every probability has a blueprint.",        "shader": SHADER_MATRIX,      "base": Color("#1A4852"), "accent": Color("#4FE3FF"), "neon": Color("#E2A63B"), "emblem": "architect"},
	{"id": "low_orbit",    "city": "LOW ORBIT",    "dealer": "THE AI",          "quote": "Zero gravity. Infinite leverage.",          "shader": SHADER_STARS,       "base": Color("#1F234A"), "accent": Color("#4FE3FF"), "neon": Color("#E64844"), "emblem": "ai"},
	{"id": "sanctum",      "city": "THE SANCTUM",  "dealer": "THE ARBITER",     "quote": "Final Pass approaches. Sharpen your build.","shader": SHADER_SINGULARITY, "base": Color("#140D26"), "accent": Color("#E2A63B"), "neon": Color("#4FE3FF"), "emblem": "arbiter"},
	{"id": "las_vegas",    "city": "LAS VEGAS",    "dealer": "THE PIT BOSS",    "quote": "Neon never blinks. Neither do I.",          "shader": SHADER_COINS,       "base": Color("#4D202A"), "accent": Color("#F5B841"), "neon": Color("#4FE3FF"), "emblem": "pit_boss"},
	{"id": "monte_carlo",  "city": "MONTE CARLO",  "dealer": "THE COUNT",       "quote": "Silk gloves and sharper odds.",             "shader": SHADER_STARS,       "base": Color("#1C3B4D"), "accent": Color("#E2A63B"), "neon": Color("#5EEAD4"), "emblem": "count"},
	{"id": "cairo",        "city": "CAIRO",        "dealer": "THE SCRIBE",      "quote": "Old stone remembers every double.",         "shader": SHADER_COINS,       "base": Color("#4A361B"), "accent": Color("#FACC15"), "neon": Color("#4FE3FF"), "emblem": "scribe"},
	{"id": "marrakech",    "city": "MARRAKECH",    "dealer": "THE ALCHEMIST",   "quote": "Copper turns to brass on a hot streak.",    "shader": SHADER_CRT,         "base": Color("#4E261C"), "accent": Color("#F59E0B"), "neon": Color("#6CE6AC"), "emblem": "alchemist"},
	{"id": "paris",        "city": "PARIS",        "dealer": "THE VELVET",      "quote": "Midnight salons run on quiet nerve.",       "shader": SHADER_RAIN,        "base": Color("#2E1D3D"), "accent": Color("#F472B6"), "neon": Color("#4FE3FF"), "emblem": "velvet"},
	{"id": "rome",         "city": "ROME",         "dealer": "THE CONSUL",      "quote": "The Senate always takes its cut.",          "shader": SHADER_COINS,       "base": Color("#4A1E24"), "accent": Color("#E2A63B"), "neon": Color("#FAF4E6"), "emblem": "consul"},
	{"id": "venice",       "city": "VENICE",       "dealer": "THE MASK",        "quote": "Behind porcelain, every tell disappears.",  "shader": SHADER_RAIN,        "base": Color("#1B364A"), "accent": Color("#FDE047"), "neon": Color("#4FE3FF"), "emblem": "mask"},
	{"id": "istanbul",     "city": "ISTANBUL",     "dealer": "THE FERRYMAN",    "quote": "Two continents, one crooked table.",        "shader": SHADER_CRT,         "base": Color("#1E423E"), "accent": Color("#F5B841"), "neon": Color("#E64844"), "emblem": "ferryman"},
	{"id": "seoul",        "city": "SEOUL",        "dealer": "THE VIPER",       "quote": "Fast hands, faster multipliers.",           "shader": SHADER_GLITCH,      "base": Color("#231D42"), "accent": Color("#34D399"), "neon": Color("#F472B6"), "emblem": "viper"},
	{"id": "hong_kong",    "city": "HONG KONG",    "dealer": "THE DRAGON",      "quote": "Jade dice favor the fearless.",             "shader": SHADER_MATRIX,      "base": Color("#164234"), "accent": Color("#5EE896"), "neon": Color("#F5B841"), "emblem": "jade_dragon"},
	{"id": "shanghai",     "city": "SHANGHAI",     "dealer": "THE TYCOON",      "quote": "Skyline high, bankroll higher.",            "shader": SHADER_COINS,       "base": Color("#3D251C"), "accent": Color("#FDE047"), "neon": Color("#4FE3FF"), "emblem": "tycoon"},
	{"id": "bangkok",      "city": "BANGKOK",      "dealer": "THE MONK",        "quote": "Still mind, lethal roll.",                  "shader": SHADER_RAIN,        "base": Color("#1B4736"), "accent": Color("#F5B841"), "neon": Color("#5EEAD4"), "emblem": "monk"},
	{"id": "sydney",       "city": "SYDNEY",       "dealer": "THE CORSAIR",     "quote": "Harbor winds bring wild swings.",           "shader": SHADER_CRT,         "base": Color("#193D4D"), "accent": Color("#4FE3FF"), "neon": Color("#F5B841"), "emblem": "corsair"},
	{"id": "rio",          "city": "RIO",          "dealer": "THE CARNIVAL",    "quote": "Dance with variance or bust.",              "shader": SHADER_COINS,       "base": Color("#1E4D36"), "accent": Color("#FACC15"), "neon": Color("#F472B6"), "emblem": "carnival"},
	{"id": "mexico_city",  "city": "MEXICO CITY",  "dealer": "THE CATRINA",     "quote": "Bone dice rattle loudest after midnight.",  "shader": SHADER_STARS,       "base": Color("#381B36"), "accent": Color("#F472B6"), "neon": Color("#FDE047"), "emblem": "catrina"},
	{"id": "new_orleans",  "city": "NEW ORLEANS",  "dealer": "THE VOODOO",      "quote": "Seven's a charm, snake eyes a curse.",      "shader": SHADER_RAIN,        "base": Color("#26193B"), "accent": Color("#C084FC"), "neon": Color("#34D399"), "emblem": "voodoo"},
	{"id": "chicago",      "city": "CHICAGO",      "dealer": "THE SYNDICATE",   "quote": "Back-alley brass, no IOUs.",                "shader": SHADER_CRT,         "base": Color("#2D2622"), "accent": Color("#E2A63B"), "neon": Color("#E64844"), "emblem": "syndicate"},
	{"id": "new_york",     "city": "NEW YORK",     "dealer": "THE BROKER",      "quote": "Bull or bear, the house collects.",         "shader": SHADER_MATRIX,      "base": Color("#1C2C3D"), "accent": Color("#4FE3FF"), "neon": Color("#6CE6AC"), "emblem": "broker"},
	{"id": "reykjavik",    "city": "REYKJAVIK",    "dealer": "THE FROST",       "quote": "Ice-cold odds under aurora skies.",         "shader": SHADER_SNOW,        "base": Color("#16324A"), "accent": Color("#7DD3FC"), "neon": Color("#5EEAD4"), "emblem": "frost"},
	{"id": "prague",       "city": "PRAGUE",       "dealer": "THE CLOCKWORK",   "quote": "Every pip clicks on the hour.",             "shader": SHADER_CRT,         "base": Color("#33281E"), "accent": Color("#F5B841"), "neon": Color("#38BDF8"), "emblem": "clockwork"},
	{"id": "vienna",       "city": "VIENNA",       "dealer": "THE MAESTRO",     "quote": "A symphony of ivory and brass.",            "shader": SHADER_STARS,       "base": Color("#2D1D2B"), "accent": Color("#FAD987"), "neon": Color("#4FE3FF"), "emblem": "maestro"},
	{"id": "berlin",       "city": "BERLIN",       "dealer": "THE BUNKER",      "quote": "Concrete walls, underground stakes.",        "shader": SHADER_GLITCH,      "base": Color("#22262B"), "accent": Color("#94A3B8"), "neon": Color("#EC4899"), "emblem": "bunker"},
	{"id": "amsterdam",    "city": "AMSTERDAM",    "dealer": "THE MERCHANT",    "quote": "Spice, velvet, and double-or-nothing.",     "shader": SHADER_RAIN,        "base": Color("#1F3E3A"), "accent": Color("#FB923C"), "neon": Color("#4FE3FF"), "emblem": "merchant"},
	{"id": "madrid",       "city": "MADRID",       "dealer": "THE MATADOR",     "quote": "Red felt, sharp horns, bold wagers.",       "shader": SHADER_COINS,       "base": Color("#4F1922"), "accent": Color("#F5B841"), "neon": Color("#EF4444"), "emblem": "matador"},
	{"id": "casablanca",   "city": "CASABLANCA",   "dealer": "THE PHANTOM",     "quote": "Smoke curls over the last bet.",            "shader": SHADER_CRT,         "base": Color("#2A2D38"), "accent": Color("#E2A63B"), "neon": Color("#7BC9FF"), "emblem": "phantom"},
	{"id": "nairobi",      "city": "NAIROBI",      "dealer": "THE LION",        "quote": "Savanna gold meets high-roller grit.",      "shader": SHADER_COINS,       "base": Color("#473518"), "accent": Color("#F59E0B"), "neon": Color("#6CE6AC"), "emblem": "lion"},
	{"id": "cape_town",    "city": "CAPE TOWN",    "dealer": "THE NAVIGATOR",   "quote": "Two oceans crash on Boxcars.",              "shader": SHADER_RAIN,        "base": Color("#173D47"), "accent": Color("#38BDF8"), "neon": Color("#F5B841"), "emblem": "navigator"},
	{"id": "kathmandu",    "city": "KATHMANDU",    "dealer": "THE YETI",        "quote": "Thin air, towering multipliers.",           "shader": SHADER_SNOW,        "base": Color("#1E2F42"), "accent": Color("#E0F2FE"), "neon": Color("#4FE3FF"), "emblem": "yeti"},
	{"id": "kyoto",        "city": "KYOTO",        "dealer": "THE KITSUNE",     "quote": "Nine tails, nine ways to rig a 7.",         "shader": SHADER_STARS,       "base": Color("#3B1B2E"), "accent": Color("#F472B6"), "neon": Color("#FDE047"), "emblem": "kitsune"},
	{"id": "osaka",        "city": "OSAKA",        "dealer": "THE RONIN",       "quote": "No master, only the roll.",                 "shader": SHADER_GLITCH,      "base": Color("#2A2233"), "accent": Color("#E64844"), "neon": Color("#4FE3FF"), "emblem": "ronin"},
	{"id": "baghdad",      "city": "BAGHDAD",      "dealer": "THE DJINN",       "quote": "Three wishes, all spent on 6-6.",           "shader": SHADER_STARS,       "base": Color("#1E284D"), "accent": Color("#4FE3FF"), "neon": Color("#F5B841"), "emblem": "djinn"},
	{"id": "petra",        "city": "PETRA",        "dealer": "THE CARVER",      "quote": "Carved in sandstone, paid in gold.",        "shader": SHADER_COINS,       "base": Color("#4F2B1D"), "accent": Color("#D97757"), "neon": Color("#FDE047"), "emblem": "carver"},
	{"id": "antarctica",   "city": "ANTARCTICA",   "dealer": "THE WATCHER",     "quote": "Zero degrees, infinite variance.",          "shader": SHADER_SNOW,        "base": Color("#14283B"), "accent": Color("#7DD3FC"), "neon": Color("#FFFFFF"), "emblem": "watcher"},
	{"id": "atlantis",     "city": "ATLANTIS",     "dealer": "THE LEVIATHAN",   "quote": "Sunken vaults hold ancient tablets.",       "shader": SHADER_RAIN,        "base": Color("#113840"), "accent": Color("#5EEAD4"), "neon": Color("#4FE3FF"), "emblem": "leviathan"},
	{"id": "luna",         "city": "LUNA BASE",    "dealer": "THE ASTRONAUT",   "quote": "Lunar dust settles on silver dice.",        "shader": SHADER_STARS,       "base": Color("#1E2233"), "accent": Color("#CBD5E1"), "neon": Color("#4FE3FF"), "emblem": "astronaut"},
	{"id": "mars",         "city": "OLYMPUS MARS", "dealer": "THE COLONIST",    "quote": "Red dust, iron stakes.",                    "shader": SHADER_CRT,         "base": Color("#4A1E1B"), "accent": Color("#FB923C"), "neon": Color("#4FE3FF"), "emblem": "colonist"},
	{"id": "titan",        "city": "TITAN RING",   "dealer": "THE CRYPTARCH",   "quote": "Methane skies, Saturnian odds.",            "shader": SHADER_MATRIX,      "base": Color("#2E2318"), "accent": Color("#FACC15"), "neon": Color("#C084FC"), "emblem": "cryptarch"},
	{"id": "void_station", "city": "THE VOID",     "dealer": "THE HARBINGER",   "quote": "Where exponents outgrow the stars.",        "shader": SHADER_SINGULARITY, "base": Color("#150E26"), "accent": Color("#C084FC"), "neon": Color("#4FE3FF"), "emblem": "harbinger"},
	{"id": "omega_point",  "city": "OMEGA POINT",  "dealer": "THE SINGULARITY", "quote": "All dice converge to NaN.",                 "shader": SHADER_SINGULARITY, "base": Color("#0B0617"), "accent": Color("#FAD987"), "neon": Color("#EC4899"), "emblem": "singularity"},
]

const TABLETS := [
	{"id": "aleph",  "name": "ALEPH",  "pair": [1, 1], "base_price": 1200, "glyph": "aleph",  "desc": "Pair 1-1 wins add +0.5x/Lv and +4% roll weight/Lv (up to 100%)."},
	{"id": "beth",   "name": "BETH",   "pair": [1, 2], "base_price": 1000, "glyph": "beth",   "desc": "Pair 1-2 wins add +0.5x/Lv and +4% roll weight/Lv (up to 100%)."},
	{"id": "gimel",  "name": "GIMEL",  "pair": [1, 3], "base_price": 1000, "glyph": "gimel",  "desc": "Pair 1-3 wins add +0.5x/Lv and +4% roll weight/Lv (up to 100%)."},
	{"id": "daleth", "name": "DALETH", "pair": [1, 4], "base_price": 1000, "glyph": "daleth", "desc": "Pair 1-4 wins add +0.5x/Lv and +4% roll weight/Lv (up to 100%)."},
	{"id": "he",     "name": "HE",     "pair": [1, 5], "base_price": 1000, "glyph": "he",     "desc": "Pair 1-5 wins add +0.5x/Lv and +4% roll weight/Lv (up to 100%)."},
	{"id": "waw",    "name": "WAW",    "pair": [1, 6], "base_price": 1000, "glyph": "waw",    "desc": "Pair 1-6 wins add +0.5x/Lv and +4% roll weight/Lv (up to 100%)."},
	{"id": "zayin",  "name": "ZAYIN",  "pair": [2, 2], "base_price": 1200, "glyph": "zayin",  "desc": "Pair 2-2 wins add +0.5x/Lv and +4% roll weight/Lv (up to 100%)."},
	{"id": "heth",   "name": "HETH",   "pair": [2, 3], "base_price": 1000, "glyph": "heth",   "desc": "Pair 2-3 wins add +0.5x/Lv and +4% roll weight/Lv (up to 100%)."},
	{"id": "teth",   "name": "TETH",   "pair": [2, 4], "base_price": 1000, "glyph": "teth",   "desc": "Pair 2-4 wins add +0.5x/Lv and +4% roll weight/Lv (up to 100%)."},
	{"id": "yodh",   "name": "YODH",   "pair": [2, 5], "base_price": 1000, "glyph": "yodh",   "desc": "Pair 2-5 wins add +0.5x/Lv and +4% roll weight/Lv (up to 100%)."},
	{"id": "kaph",   "name": "KAPH",   "pair": [2, 6], "base_price": 1000, "glyph": "kaph",   "desc": "Pair 2-6 wins add +0.5x/Lv and +4% roll weight/Lv (up to 100%)."},
	{"id": "lamedh", "name": "LAMEDH", "pair": [3, 3], "base_price": 1200, "glyph": "lamedh", "desc": "Pair 3-3 wins add +0.5x/Lv and +4% roll weight/Lv (up to 100%)."},
	{"id": "mem",    "name": "MEM",    "pair": [3, 4], "base_price": 1000, "glyph": "mem",    "desc": "Pair 3-4 wins add +0.5x/Lv and +4% roll weight/Lv (up to 100%)."},
	{"id": "nun",    "name": "NUN",    "pair": [3, 5], "base_price": 1000, "glyph": "nun",    "desc": "Pair 3-5 wins add +0.5x/Lv and +4% roll weight/Lv (up to 100%)."},
	{"id": "samekh", "name": "SAMEKH", "pair": [3, 6], "base_price": 1000, "glyph": "samekh", "desc": "Pair 3-6 wins add +0.5x/Lv and +4% roll weight/Lv (up to 100%)."},
	{"id": "ayin",   "name": "AYIN",   "pair": [4, 4], "base_price": 1200, "glyph": "ayin",   "desc": "Pair 4-4 wins add +0.5x/Lv and +4% roll weight/Lv (up to 100%)."},
	{"id": "pe",     "name": "PE",     "pair": [4, 5], "base_price": 1000, "glyph": "pe",     "desc": "Pair 4-5 wins add +0.5x/Lv and +4% roll weight/Lv (up to 100%)."},
	{"id": "tsade",  "name": "TSADE",  "pair": [4, 6], "base_price": 1000, "glyph": "tsade",  "desc": "Pair 4-6 wins add +0.5x/Lv and +4% roll weight/Lv (up to 100%)."},
	{"id": "qoph",   "name": "QOPH",   "pair": [5, 5], "base_price": 1200, "glyph": "qoph",   "desc": "Pair 5-5 wins add +0.5x/Lv and +4% roll weight/Lv (up to 100%)."},
	{"id": "resh",   "name": "RESH",   "pair": [5, 6], "base_price": 1000, "glyph": "resh",   "desc": "Pair 5-6 wins add +0.5x/Lv and +4% roll weight/Lv (up to 100%)."},
	{"id": "shin",   "name": "SHIN",   "pair": [6, 6], "base_price": 1200, "glyph": "shin",   "desc": "Pair 6-6 wins add +0.5x/Lv and +4% roll weight/Lv (up to 100%)."},
	{"id": "taw",    "name": "TAW",    "pair": [],     "base_price": 2000, "glyph": "taw",    "is_upgrade_all": true, "desc": "Instantly levels up ALL currently owned Phoenician Tablets (+1 Level each)."},
]

# ==============================================================================
# 90 ZODIACS: 81 BASE ACROSS 6 COLOR SYSTEMS + 9 SECRET EXOTIC CAPSTONES
# ==============================================================================
const ZODIACS := [
	# --- 1. BLUE — WESTERN (12 Base: Mult & xMult Scaling) ---
	{"id": "virgo",       "name": "VIRGO",       "category": "WESTERN",  "rarity": "COMMON", "base_price": 1200, "tag": "FLAT +2x",        "tl": "23/8",  "br": "22/9",  "color": Color("#8FE3CF"), "desc": "Standard flat +2.0x multiplier on every win. No conditions, no compounding."},
	{"id": "aries",       "name": "ARIES",       "category": "WESTERN",  "rarity": "COMMON", "base_price": 1200, "tag": "1ST WIN 4x",      "tl": "20/3",  "br": "20/4",  "color": Color("#E64844"), "desc": "Your first win of each Pass pays 4.0x (carries over until your first win)."},
	{"id": "pisces",      "name": "PISCES",      "category": "WESTERN",  "rarity": "COMMON", "base_price": 1200, "tag": "ALL-IN 4x",       "tl": "19/2",  "br": "20/3",  "color": Color("#5EEAD4"), "desc": "Winning on an All-In wager pays 4.0x."},
	{"id": "leo",         "name": "LEO",         "category": "WESTERN",  "rarity": "COMMON", "base_price": 1200, "tag": "10-12 +0.5x/STK", "tl": "23/7",  "br": "22/8",  "color": Color("#F5B841"), "desc": "Winning with sum 10-12 adds +0.5x per consecutive 10-12 win streak (resets on loss or win < 10)."},
	{"id": "taurus",      "name": "TAURUS",      "category": "WESTERN",  "rarity": "RARE",   "base_price": 1800, "tag": "FEED +x0.5",      "tl": "20/4",  "br": "20/5",  "color": Color("#7AE582"), "desc": "Consumes Zodiacs for +x0.5 multiplicative mult each (caps at x5 before Endless; uncapped in Endless)."},
	{"id": "libra",       "name": "LIBRA",       "category": "WESTERN",  "rarity": "RARE",   "base_price": 1800, "tag": "DBL +0.25x",      "tl": "23/9",  "br": "22/10", "color": Color("#7BC9FF"), "desc": "Every Double permanently adds +0.25x mult (caps at +5.0x before Endless; uncapped in Endless)."},
	{"id": "cancer",      "name": "CANCER",      "category": "WESTERN",  "rarity": "RARE",   "base_price": 1800, "tag": "REROLL +0.25x",   "tl": "21/6",  "br": "22/7",  "color": Color("#4FE3FF"), "desc": "Every Shop reroll permanently adds +0.25x mult (caps at +5.0x before Endless; uncapped in Endless)."},
	{"id": "aquarius",    "name": "AQUARIUS",    "category": "WESTERN",  "rarity": "RARE",   "base_price": 1800, "tag": "TAB LV +0.2x",    "tl": "20/1",  "br": "18/2",  "color": Color("#38BDF8"), "desc": "Every Tablet level up permanently adds +0.2x mult (caps at +5.0x before Endless; uncapped in Endless)."},
	{"id": "gemini",      "name": "GEMINI",      "category": "WESTERN",  "rarity": "RARE",   "base_price": 1800, "tag": "DOUBLES 5x",      "tl": "21/5",  "br": "20/6",  "color": Color("#FDE047"), "desc": "Winning with matching Doubles pays 5.0x instead of the standard 3.0x."},
	{"id": "sagittarius", "name": "SAGITTARIUS", "category": "WESTERN",  "rarity": "MYTHIC", "base_price": 2400, "tag": "SUM<=6 WIN 6x",   "tl": "22/11", "br": "21/12", "color": Color("#FF9F1C"), "desc": "Sum <= 6 rolls automatically beat any non-Double Dealer roll and pay 6.0x."},
	{"id": "scorpio",     "name": "SCORPIO",     "category": "WESTERN",  "rarity": "MYTHIC", "base_price": 2400, "tag": "+DEALER SUM x",   "tl": "23/10", "br": "21/11", "color": Color("#C084FC"), "desc": "Dealer's entire sum (d1 + d2) is added directly to your multiplier on every win."},
	{"id": "capricorn",   "name": "CAPRICORN",   "category": "WESTERN",  "rarity": "MYTHIC", "base_price": 2400, "tag": "COMPOUND <=15x",  "tl": "22/12", "br": "19/1",  "color": Color("#F5B841"), "desc": "Fast compounding +mult & xmult win streak (caps at 15.0x before Endless; uncapped in Endless!)."},

	# --- 2. RED — CHINESE (12 Base: Dice Manipulation) ---
	{"id": "rat",         "name": "RAT",         "category": "CHINESE",  "rarity": "COMMON", "base_price": 1200, "tag": "1,2 -> PAIR",     "bl": "1", "tr": "1", "color": Color("#94A3B8"), "desc": "Copies your other die onto any rolled 1s and 2s (making Doubles!)."},
	{"id": "rabbit",      "name": "RABBIT",      "category": "CHINESE",  "rarity": "COMMON", "base_price": 1200, "tag": "p1 = p1+p2 WRAP", "bl": "4", "tr": "1", "color": Color("#F4EFE6"), "desc": "Sets your lowest die p1 = p1 + p2 (wrapping around 1-6 if > 6)."},
	{"id": "pig",         "name": "PIG",         "category": "CHINESE",  "rarity": "COMMON", "base_price": 1200, "tag": "REROLL DEALER",   "bl": "2", "tr": "2", "color": Color("#F472B6"), "desc": "If losing, forces the Dealer to reroll their highest die (copies reroll again if still losing)."},
	{"id": "snake",       "name": "SNAKE",       "category": "CHINESE",  "rarity": "COMMON", "base_price": 1200, "tag": "1-1 WIN (1/PASS)","bl": "6", "tr": "1", "color": Color("#34D399"), "desc": "Rolling Snake Eyes (1-1) triggers an instant win (1 use per Pass)."},
	{"id": "rooster",     "name": "ROOSTER",     "category": "CHINESE",  "rarity": "RARE",   "base_price": 1800, "tag": "ODD DICE +1",     "bl": "0", "tr": "2", "color": Color("#F87171"), "desc": "Every odd Player die (1, 3, or 5) automatically gains +1."},
	{"id": "monkey",      "name": "MONKEY",      "category": "CHINESE",  "rarity": "RARE",   "base_price": 1800, "tag": "DEALER LOW DBL",  "bl": "9", "tr": "2", "color": Color("#FACC15"), "desc": "Drops the Dealer's higher die down to match their lower die."},
	{"id": "ox",          "name": "OX",          "category": "CHINESE",  "rarity": "RARE",   "base_price": 1800, "tag": "DIE 1 FLOOR",     "bl": "2", "tr": "1", "color": Color("#FB923C"), "desc": "Your lowest die (p1) can never roll lower than a previous p1 (resets each Pass)."},
	{"id": "dog",         "name": "DOG",         "category": "CHINESE",  "rarity": "RARE",   "base_price": 1800, "tag": "SUM<7 REROLL LO", "bl": "1", "tr": "2", "color": Color("#F5B841"), "desc": "Automatically rerolls your lowest die once if your sum is < 7."},
	{"id": "horse",       "name": "HORSE",       "category": "CHINESE",  "rarity": "RARE",   "base_price": 1800, "tag": "p2 +1,+2,+3...",  "bl": "7", "tr": "1", "color": Color("#4FE3FF"), "desc": "Your highest die (p2) gains +1, then +2, then +3... each bet (wraps 1-6; resets per Pass)."},
	{"id": "goat",        "name": "GOAT",        "category": "CHINESE",  "rarity": "MYTHIC", "base_price": 2400, "tag": "+DEALER LOW DIE", "bl": "7", "tr": "2", "color": Color("#A7F3D0"), "desc": "Adds Dealer's lowest die (d1) directly to your sum without taking it from Dealer."},
	{"id": "tiger",       "name": "TIGER",       "category": "CHINESE",  "rarity": "MYTHIC", "base_price": 2400, "tag": "p2 > d2 WINS",    "bl": "3", "tr": "1", "color": Color("#F59E0B"), "desc": "Win automatically if your highest die (p2) beats Dealer's highest die (d2)."},
	{"id": "dragon",      "name": "DRAGON",      "category": "CHINESE",  "rarity": "MYTHIC", "base_price": 2400, "tag": "FORCE DOUBLES",   "bl": "5", "tr": "1", "color": Color("#E64844"), "desc": "Forces your dice (p1, p2) to match into Doubles every roll."},

	# --- 3. ORANGE — VEDIC (12 Base: Copying & Retriggers; Lowest Shop Odds!) ---
	{"id": "shunya",      "name": "SHUNYA",      "category": "VEDIC",    "rarity": "COMMON", "base_price": 1200, "tag": "2x SELL VALUE",   "planet": 8, "color": Color("#E98A45"), "desc": "Sells for 2x its bought price."},
	{"id": "grahan",      "name": "GRAHAN",      "category": "VEDIC",    "rarity": "COMMON", "base_price": 1200, "tag": "1 FREE REROLL",   "planet": 7, "color": Color("#E98A45"), "desc": "Grants 1 free reroll every Shop visit."},
	{"id": "shama",       "name": "SHAMA",       "category": "VEDIC",    "rarity": "COMMON", "base_price": 1200, "tag": "-10% PACK",       "planet": 6, "color": Color("#E98A45"), "desc": "Discounts 1 random Booster Pack by 10% in every Shop."},
	{"id": "surya",       "name": "SURYA",       "category": "VEDIC",    "rarity": "RARE",   "base_price": 1800, "tag": "COPY TOP SLOT",   "planet": 0, "color": Color("#F4B60D"), "desc": "Copies the ability of the top-most Zodiac (Index 0) in your Right Dock."},
	{"id": "chandra",     "name": "CHANDRA",     "category": "VEDIC",    "rarity": "RARE",   "base_price": 1800, "tag": "COPY BOT SLOT",   "planet": 3, "color": Color("#CBD5E1"), "desc": "Copies the ability of the bottom-most Zodiac (last slot) in your Right Dock."},
	{"id": "mangala",     "name": "MANGALA",     "category": "VEDIC",    "rarity": "RARE",   "base_price": 1800, "tag": "COPY HI NON-MYT", "planet": 4, "color": Color("#EF4444"), "desc": "Copies your highest non-Mythic rarity Zodiac (top-most on ties)."},
	{"id": "budha",       "name": "BUDHA",       "category": "VEDIC",    "rarity": "RARE",   "base_price": 1800, "tag": "DBL COPY T+B",    "planet": 1, "color": Color("#5EEAD4"), "desc": "On Doubles, copies BOTH the top and bottom Zodiacs in your lineup."},
	{"id": "guru",        "name": "GURU",        "category": "VEDIC",    "rarity": "RARE",   "base_price": 1800, "tag": "DBL COPY DN x2",  "planet": 5, "color": Color("#F5B841"), "desc": "On Doubles, copies the Zodiac directly below it twice."},
	{"id": "shukra",      "name": "SHUKRA",      "category": "VEDIC",    "rarity": "RARE",   "base_price": 1800, "tag": "TOP TAB 2x WT",   "planet": 2, "color": Color("#F472B6"), "desc": "Your top-most Phoenician Tablet has 2x probability roll weight."},
	{"id": "shani",       "name": "SHANI",       "category": "VEDIC",    "rarity": "RARE",   "base_price": 1800, "tag": "3 BETS -> CLONE", "planet": 6, "color": Color("#94A3B8"), "desc": "Activates after 3 bets; sell Shani to create a permanent copy of a random other Zodiac."},
	{"id": "rahu",        "name": "RAHU",        "category": "VEDIC",    "rarity": "MYTHIC", "base_price": 2400, "tag": "SWALLOW 3 RARE",  "planet": -1, "color": Color("#C084FC"), "desc": "Swallows up to 3 Zodiacs (max Rare) and keeps all 3 of their abilities permanently inside."},
	{"id": "ketu",        "name": "KETU",        "category": "VEDIC",    "rarity": "MYTHIC", "base_price": 2400, "tag": "LAST 3 SOLD",     "planet": -2, "color": Color("#76428A"), "desc": "Copies the abilities of the last 3 sold Zodiacs (rotates automatically as you sell)."},

	# --- 4. GREEN — CELTIC (13 Base: Direct Economy & Money) ---
	{"id": "birch",       "name": "BIRCH",       "category": "CELTIC",   "rarity": "COMMON", "base_price": 1200, "tag": "FREE 1ST ALL-IN", "ogham": 1,  "color": Color("#99E550"), "desc": "Free All-In on the first bet of each Pass (no bankroll loss if you lose)."},
	{"id": "rowan",       "name": "ROWAN",       "category": "CELTIC",   "rarity": "COMMON", "base_price": 1200, "tag": "50% LOSS REFUND", "ogham": 2,  "color": Color("#67B560"), "desc": "Refunds 50% of your wager on every loss."},
	{"id": "hawthorn",    "name": "HAWTHORN",    "category": "CELTIC",   "rarity": "COMMON", "base_price": 1200, "tag": "2/12 FREE ZOD",   "ogham": 3,  "color": Color("#40956A"), "desc": "Winning on extremes (sum 2 or 12) grants 1 free Zodiac in the next Shop (resets per Pass)."},
	{"id": "oak",         "name": "OAK",         "category": "CELTIC",   "rarity": "COMMON", "base_price": 1200, "tag": "+20% INTEREST",   "ogham": 4,  "color": Color("#559462"), "desc": "Adds +20% bonus interest each Shop Cycle."},
	{"id": "holly",       "name": "HOLLY",       "category": "CELTIC",   "rarity": "COMMON", "base_price": 1200, "tag": "20% CASHBACK",    "ogham": 5,  "color": Color("#34D399"), "desc": "Grants 20% cashback on every shop purchase, pack, or reroll."},
	{"id": "hazel",       "name": "HAZEL",       "category": "CELTIC",   "rarity": "COMMON", "base_price": 1200, "tag": "-50% TABLETS",    "ogham": 6,  "color": Color("#6CE6AC"), "desc": "50% off all Tablet-related items & Tablet Booster Packs."},
	{"id": "vine",        "name": "VINE",        "category": "CELTIC",   "rarity": "COMMON", "base_price": 1200, "tag": "+10% SELL/PASS",  "ogham": 7,  "color": Color("#7AE582"), "desc": "Adds +10% sell value to every held Zodiac at the end of each Pass."},
	{"id": "reed",        "name": "REED",        "category": "CELTIC",   "rarity": "COMMON", "base_price": 1200, "tag": "+0.2x / 10% BACK","ogham": 8,  "color": Color("#5EE896"), "desc": "Adds +0.2x to every win and refunds 10% of your wager on every loss."},
	{"id": "alder",       "name": "ALDER",       "category": "CELTIC",   "rarity": "RARE",   "base_price": 1800, "tag": "50%/FREE REROLL", "ogham": 9,  "color": Color("#40956A"), "desc": "50% off shop rerolls (FREE if you haven't bought anything in the shop yet)."},
	{"id": "willow",      "name": "WILLOW",      "category": "CELTIC",   "rarity": "RARE",   "base_price": 1800, "tag": "EVEN RR / ODD Z", "ogham": 10, "color": Color("#99E550"), "desc": "Winning on even bets grants 1 free reroll; odd bets grant 1 free Zodiac in next Shop (resets per Pass)."},
	{"id": "elder",       "name": "ELDER",       "category": "CELTIC",   "rarity": "RARE",   "base_price": 1800, "tag": "100% SELL VAL",   "ogham": 11, "color": Color("#289965"), "desc": "Gain 100% full sell value on sold Zodiacs instead of the standard 65%."},
	{"id": "ivy",         "name": "IVY",         "category": "CELTIC",   "rarity": "MYTHIC", "base_price": 2400, "tag": "3x ADJ EARNER",   "ogham": 12, "color": Color("#99E550"), "desc": "Triples (3x) all earnings (mult, cash, wager refunds & generated levels) of Zodiacs directly above & below it."},
	{"id": "ash",         "name": "ASH",         "category": "CELTIC",   "rarity": "MYTHIC", "base_price": 2400, "tag": "2x ALL MONEY",    "ogham": 13, "color": Color("#FDE047"), "desc": "Doubles (2x) the output of every money-earning ability across all systems."},

	# --- 5. YELLOW — EGYPTIAN (12 Base: Boss Countering, Streaks & Protection) ---
	{"id": "horus",       "name": "HORUS",       "category": "EGYPTIAN", "rarity": "COMMON", "base_price": 1200, "tag": "NEXT FORECAST",   "egypt": "eye",      "color": Color("#D1B464"), "desc": "Before you bet, predicts whether Dealer's next roll is LOW (2-6), HIGH (8-12), or LUCKY (7 or Doubles)."},
	{"id": "isis",        "name": "ISIS",        "category": "EGYPTIAN", "rarity": "COMMON", "base_price": 1200, "tag": "1/PASS RESTORE",  "egypt": "knot",     "color": Color("#F5B841"), "desc": "Once per Pass, on a loss, restores your active win streak & refunds 100% of your wager (and recharges 1-Pass Dice Runes)."},
	{"id": "mut",         "name": "MUT",         "category": "EGYPTIAN", "rarity": "COMMON", "base_price": 1200, "tag": "1ST LOSS -> WIN", "egypt": "crown",    "color": Color("#CCAE60"), "desc": "Your first loss each Pass automatically converts into a Win instead."},
	{"id": "geb",         "name": "GEB",         "category": "EGYPTIAN", "rarity": "COMMON", "base_price": 1200, "tag": "BOSS -> TABLET",  "egypt": "mountain", "color": Color("#D97757"), "desc": "On Boss defeat, creates a new Phoenician Tablet or upgrades an existing one (+1 Lv)."},
	{"id": "anubis",      "name": "ANUBIS",      "category": "EGYPTIAN", "rarity": "RARE",   "base_price": 1800, "tag": "PUSH=W / 2 SAVE", "egypt": "jackal",   "color": Color("#E2A63B"), "desc": "Pushes count as Wins; losses convert to Pushes until your 3rd consecutive loss."},
	{"id": "osiris",      "name": "OSIRIS",      "category": "EGYPTIAN", "rarity": "RARE",   "base_price": 1800, "tag": "BOSS REVIVE 50%", "egypt": "crook",    "color": Color("#6CE6AC"), "desc": "If you fail a Major Boss, refunds 50% bankroll to keep rolling and destroys itself."},
	{"id": "thoth",       "name": "THOTH",       "category": "EGYPTIAN", "rarity": "RARE",   "base_price": 1800, "tag": "EXACT ROLL x2",   "egypt": "moon",     "color": Color("#7BC9FF"), "desc": "Reveals the exact next Dealer dice roll (2 uses per Pass)."},
	{"id": "sekhmet",     "name": "SEKHMET",     "category": "EGYPTIAN", "rarity": "RARE",   "base_price": 1800, "tag": "DEALER -1",       "egypt": "lioness",  "color": Color("#F87171"), "desc": "Permanently reduces Dealer's total sum by -1 every roll (min 2; uncaps in Endless!)."},
	{"id": "bastet",      "name": "BASTET",      "category": "EGYPTIAN", "rarity": "RARE",   "base_price": 1800, "tag": "25% BOSS QUOTA",  "egypt": "cat",      "color": Color("#FACC15"), "desc": "Major Pass Bosses only require 25% of their quota to clear."},
	{"id": "set",         "name": "SET",         "category": "EGYPTIAN", "rarity": "RARE",   "base_price": 1800, "tag": "LOSS -> 3 LOW",   "egypt": "bolt",     "color": Color("#EF4444"), "desc": "Whenever you lose a bet, the Dealer's next 3 rolls are forced to be low rolls."},
	{"id": "amun",        "name": "AMUN",        "category": "EGYPTIAN", "rarity": "MYTHIC", "base_price": 2400, "tag": "3x STK + KEEP",   "egypt": "feathers", "color": Color("#FDE047"), "desc": "Every win streak is enhanced by a 3x multiplier, and streaks carry over across Passes (only reset on loss)."},
	{"id": "ra",          "name": "RA",          "category": "EGYPTIAN", "rarity": "MYTHIC", "base_price": 2400, "tag": "DISABLE BOSS",    "egypt": "sun",      "color": Color("#FF9F1C"), "desc": "Disables the active Major Boss blind effect completely."},

	# --- 6. PURPLE — MAYAN (20 Base: Tablets & Nordic Runes) ---
	{"id": "ik",          "name": "IK",          "category": "MAYAN",    "rarity": "COMMON", "base_price": 1200, "tag": "+10% TAB WEIGHT", "mayan": "t_wind",    "color": Color("#C084FC"), "desc": "Boosts Phoenician Tablet roll-weight scaling by +10%."},
	{"id": "akbal",       "name": "AKBAL",       "category": "MAYAN",    "rarity": "COMMON", "base_price": 1200, "tag": "+1 RUNE SLOT",    "mayan": "crescent",  "color": Color("#A855F7"), "desc": "Grants +1 Nordic Rune Pouch slot while held."},
	{"id": "manik",       "name": "MANIK",       "category": "MAYAN",    "rarity": "COMMON", "base_price": 1200, "tag": "+1 TABLET SLOT",  "mayan": "antler",    "color": Color("#9333EA"), "desc": "Grants +1 Left Dock Tablet slot while held."},
	{"id": "muluc",       "name": "MULUC",       "category": "MAYAN",    "rarity": "COMMON", "base_price": 1200, "tag": "1/2 PAIR -> RUNE","mayan": "drop",      "color": Color("#38BDF8"), "desc": "Rolling a tableted pair has a 1-in-2 chance to generate a random Nordic Rune."},
	{"id": "ben",         "name": "BEN",         "category": "MAYAN",    "rarity": "COMMON", "base_price": 1200, "tag": "RUNE -> +1 TAB",  "mayan": "reeds",     "color": Color("#86EFAC"), "desc": "Every consumed Nordic Rune randomly upgrades 1 held Tablet (+1 Lv)."},
	{"id": "cimi",        "name": "CIMI",        "category": "MAYAN",    "rarity": "COMMON", "base_price": 1200, "tag": "SELL TAB -> +1",  "mayan": "skull",     "color": Color("#CBD5E1"), "desc": "Selling a Tablet upgrades 1 random remaining owned Tablet (+1 Lv)."},
	{"id": "oc",          "name": "OC",          "category": "MAYAN",    "rarity": "COMMON", "base_price": 1200, "tag": "PAIR 50% SAVE",   "mayan": "paw",       "color": Color("#F472B6"), "desc": "On a tableted pair loss, 50% of your wager is saved."},
	{"id": "men",         "name": "MEN",         "category": "MAYAN",    "rarity": "COMMON", "base_price": 1200, "tag": "2x RUNE POWER",   "mayan": "wing",      "color": Color("#F5B841"), "desc": "Boosts Nordic Runes 2x for variable chance, charges, or effect."},
	{"id": "cib",         "name": "CIB",         "category": "MAYAN",    "rarity": "COMMON", "base_price": 1200, "tag": "FREE RUNE/SHOP",  "mayan": "flame",     "color": Color("#FB923C"), "desc": "Every Shop Cycle, grants 1 free random Nordic Rune into your Pouch."},
	{"id": "caban",       "name": "CABAN",       "category": "MAYAN",    "rarity": "COMMON", "base_price": 1200, "tag": "+1 TAB LV/SHOP",  "mayan": "peak",      "color": Color("#D97757"), "desc": "Upgrades 1 random Tablet (+1 Lv) every Shop Cycle."},
	{"id": "eb",          "name": "EB",          "category": "MAYAN",    "rarity": "COMMON", "base_price": 1200, "tag": "+1 PAIR/PASS",    "mayan": "grass",     "color": Color("#7AE582"), "desc": "Every Pass, grants +1 level to a random tableted pair."},
	{"id": "imix",        "name": "IMIX",        "category": "MAYAN",    "rarity": "RARE",   "base_price": 1800, "tag": "2x PAIR -> +1LV", "mayan": "lily",      "color": Color("#5EEAD4"), "desc": "Rolling the same pair twice in a row upgrades its Tablet (+1 Lv if held)."},
	{"id": "kan",         "name": "KAN",         "category": "MAYAN",    "rarity": "RARE",   "base_price": 1800, "tag": "2x TAB UPGRADES", "mayan": "seed",      "color": Color("#FDE047"), "desc": "Doubles ALL Tablet upgrades (+2 Lv instead of +1 from every source)."},
	{"id": "chicchan",    "name": "CHICCHAN",    "category": "MAYAN",    "rarity": "RARE",   "base_price": 1800, "tag": "FUSE SUPER RUNE", "mayan": "serpent",   "color": Color("#34D399"), "desc": "Consumes Nordic Runes into itself to forge one big single-use super Rune when triggered."},
	{"id": "lamat",       "name": "LAMAT",       "category": "MAYAN",    "rarity": "RARE",   "base_price": 1800, "tag": "DBL -> TAB +1LV", "mayan": "star4",     "color": Color("#FDE047"), "desc": "Rolling Doubles grants an instant Tablet upgrade (+ hidden +10% Tablet scaling)."},
	{"id": "chuen",       "name": "CHUEN",       "category": "MAYAN",    "rarity": "RARE",   "base_price": 1800, "tag": "2x ALL ODDS",     "mayan": "spiral",    "color": Color("#4FE3FF"), "desc": "Doubles all probability chances (caps at 100%; boosts pack luck & Tablet roll bias)."},
	{"id": "ix",          "name": "IX",          "category": "MAYAN",    "rarity": "RARE",   "base_price": 1800, "tag": "50% RUNE ECHO",   "mayan": "jaguar",    "color": Color("#F59E0B"), "desc": "Consuming a Nordic Rune has a 50% chance to generate another random Nordic Rune."},
	{"id": "etznab",      "name": "ETZNAB",      "category": "MAYAN",    "rarity": "RARE",   "base_price": 1800, "tag": "RUNE SPLIT x2",   "mayan": "diamond_x", "color": Color("#E2E8F0"), "desc": "Consumed Mythic Runes spawn 2 Rare Runes; Rare Runes spawn 2 Common Runes."},
	{"id": "ahau",        "name": "AHAU",        "category": "MAYAN",    "rarity": "MYTHIC", "base_price": 2400, "tag": "RUNE -> ALL TAB", "mayan": "sun8",      "color": Color("#FACC15"), "desc": "Consuming any Nordic Rune upgrades ALL Phoenician Tablets (+1 Lv, owned or not!)."},
	{"id": "cauac",       "name": "CAUAC",       "category": "MAYAN",    "rarity": "MYTHIC", "base_price": 2400, "tag": "PAIR -> RARE+ R", "mayan": "lightning", "color": Color("#818CF8"), "desc": "When a tableted pair is played, fills all empty Nordic Rune Pouch slots with random Rare+ Runes."},

	# --- 7. SECRET EXOTIC CAPSTONES (9 Total — Locked by Default! 0.5% Hidden Odds Once Unlocked!) ---
	{"id": "ophiuchus",      "name": "OPHIUCHUS",      "category": "WESTERN",  "rarity": "EXOTIC", "base_price": 4500, "tag": "UNCAPPED +2x STK", "tl": "29/11", "br": "17/12", "locked_by_default": true, "color": Color("#FF5CF0"), "unlock_hint": "Hold Scorpio, Sagittarius & 15x-scaled Capricorn simultaneously, then destroy Capricorn via Taurus.", "desc": "EXOTIC: Compounds an uncapped win streak by adding +2x of the previous streak on every consecutive win."},
	{"id": "azure_dragon",   "name": "AZURE DRAGON",   "category": "CHINESE",  "rarity": "EXOTIC", "base_price": 4500, "tag": "+3RD DIE / 2x",    "bl": "1", "tr": "4", "locked_by_default": true, "color": Color("#38BDF8"), "unlock_hint": "Hold Dragon, Tiger, Rooster & Snake simultaneously in an unseeded run.", "desc": "EXOTIC (Four Symbols): Adds a 3rd Player die (p3) used in scoring; Doubles & Triples pay 2x base payout."},
	{"id": "vermilion_bird", "name": "VERMILION BIRD", "category": "CHINESE",  "rarity": "EXOTIC", "base_price": 4500, "tag": "PLAYER MIN 4",     "bl": "2", "tr": "4", "locked_by_default": true, "color": Color("#F87171"), "unlock_hint": "Hold Dragon, Tiger, Rooster & Snake simultaneously in an unseeded run.", "desc": "EXOTIC (Four Symbols): Player dice cannot roll below 4 (1-3 automatically flip to 4-6)."},
	{"id": "white_tiger",    "name": "WHITE TIGER",    "category": "CHINESE",  "rarity": "EXOTIC", "base_price": 4500, "tag": "DEALER MAX 3/2",   "bl": "3", "tr": "4", "locked_by_default": true, "color": Color("#E2E8F0"), "unlock_hint": "Hold Dragon, Tiger, Rooster & Snake simultaneously in an unseeded run.", "desc": "EXOTIC (Four Symbols): Dealer dice cannot roll above 3 (4-6 flip to 1-3) and Dealer final sum is halved."},
	{"id": "black_tortoise", "name": "BLACK TORTOISE", "category": "CHINESE",  "rarity": "EXOTIC", "base_price": 4500, "tag": "LOCK PEAK + d2",   "bl": "4", "tr": "4", "locked_by_default": true, "color": Color("#5EEAD4"), "unlock_hint": "Hold Dragon, Tiger, Rooster & Snake simultaneously in an unseeded run.", "desc": "EXOTIC (Four Symbols): Locks 1 player die to its Pass peak for the entire next Pass, and steals Dealer's highest die (d2)."},
	{"id": "bhraman",        "name": "BHRAMAN",        "category": "VEDIC",    "rarity": "EXOTIC", "base_price": 4500, "tag": "COPY ALL SLOTS",   "planet": -3, "locked_by_default": true, "color": Color("#FAD987"), "unlock_hint": "Hold Rahu (loaded with 3 Rare Vedic Zodiacs) & Ketu simultaneously, then sell Rahu.", "desc": "EXOTIC: Copies the abilities of ALL other equipped Zodiacs simultaneously (cannot copy itself or another Bhraman)."},
	{"id": "banshee",        "name": "BANSHEE",        "category": "CELTIC",   "rarity": "EXOTIC", "base_price": 4500, "tag": "ALL SHOPS FREE",   "ogham": 14, "locked_by_default": true, "color": Color("#6CE6AC"), "unlock_hint": "Reach NaN (>e999), then go bankrupt ($0) inside a Shop.", "desc": "EXOTIC: Everything in every Shop is completely FREE (except table betting)."},
	{"id": "amun_ra",        "name": "AMUN-RA",        "category": "EGYPTIAN", "rarity": "EXOTIC", "base_price": 4500, "tag": "GOD MODE",         "egypt": "amun_ra", "locked_by_default": true, "color": Color("#FDE047"), "unlock_hint": "Hold Amun, Ra, Sekhmet & Thoth simultaneously against a Major Boss and win an All-In bet.", "desc": "EXOTIC: Never lose (losses become streak-saving Pushes), all Boss abilities disabled, exact Dealer dice revealed, & Dealer sum -2."},
	{"id": "hunab_ku",       "name": "HUNAB KU",       "category": "MAYAN",    "rarity": "EXOTIC", "base_price": 4500, "tag": "INFINITE SHADOW",  "mayan": "hunab", "locked_by_default": true, "color": Color("#C084FC"), "unlock_hint": "Hold Ahau & Cauac with 3+ Shadow items and consume 10+ Nordic Runes in a single Pass.", "desc": "EXOTIC: End of every Shop creates Shadow copies of 1 held Rune & 1 Tablet; all subsequent buys automatically gain Shadow (SHD)."},
]

# ==============================================================================
# 10 BOOSTER PACKS (1 per Specialty + Mega Archive + Eclipse Vault!)
# ==============================================================================
const PACKS := {
	"slate_crate":         {"id": "slate_crate",         "name": "SLATE CRATE",       "base_price": 900,  "reveal_count": 3, "pick_count": 1, "pool": "TABLET",   "owned_bonus_levels": 2, "accent": Color("#E2A63B"), "desc": "Unseal 3 Phoenician Tablets and claim 1 (owned pairs gain +2 Levels!)."},
	"mega_archive":        {"id": "mega_archive",        "name": "MEGA ARCHIVE",      "base_price": 1800, "reveal_count": 4, "pick_count": 2, "pool": "TABLET",   "owned_bonus_levels": 1, "accent": Color("#4FE3FF"), "desc": "Unseal 4 Phoenician Tablets (high Taw odds!) and claim up to 2."},
	"starlight_pack":      {"id": "starlight_pack",      "name": "STARLIGHT POUCH",   "base_price": 900,  "reveal_count": 3, "pick_count": 1, "pool": "WESTERN",  "owned_bonus_levels": 1, "accent": Color("#4FE3FF"), "desc": "Reveal 3 Blue Western Zodiacs and claim 1 for your Right Dock."},
	"menagerie_pack":      {"id": "menagerie_pack",      "name": "JADE MENAGERIE",    "base_price": 900,  "reveal_count": 3, "pick_count": 1, "pool": "CHINESE",  "owned_bonus_levels": 1, "accent": Color("#F87171"), "desc": "Reveal 3 Red Chinese Zodiacs and claim 1 for your Right Dock."},
	"vedic_lotus_pack":    {"id": "vedic_lotus_pack",    "name": "SAFFRON LOTUS",     "base_price": 1100, "reveal_count": 3, "pick_count": 1, "pool": "VEDIC",    "owned_bonus_levels": 1, "accent": Color("#E98A45"), "desc": "Reveal 3 Orange Vedic Zodiacs and claim 1 for your Right Dock."},
	"emerald_grove_pack":  {"id": "emerald_grove_pack",  "name": "EMERALD GROVE",     "base_price": 900,  "reveal_count": 3, "pick_count": 1, "pool": "CELTIC",   "owned_bonus_levels": 1, "accent": Color("#99E550"), "desc": "Reveal 3 Green Celtic Zodiacs and claim 1 for your Right Dock."},
	"papyrus_vault_pack":  {"id": "papyrus_vault_pack",  "name": "PAPYRUS CACHE",     "base_price": 900,  "reveal_count": 3, "pick_count": 1, "pool": "EGYPTIAN", "owned_bonus_levels": 1, "accent": Color("#D1B464"), "desc": "Reveal 3 Yellow Egyptian Zodiacs and claim 1 for your Right Dock."},
	"obsidian_codex_pack": {"id": "obsidian_codex_pack", "name": "TZOLKIN CODEX",     "base_price": 900,  "reveal_count": 3, "pick_count": 1, "pool": "MAYAN",    "owned_bonus_levels": 1, "accent": Color("#C084FC"), "desc": "Reveal 3 Purple Mayan Zodiacs and claim 1 for your Right Dock."},
	"futhark_pouch":       {"id": "futhark_pouch",       "name": "FUTHARK POUCH",     "base_price": 900,  "reveal_count": 3, "pick_count": 1, "pool": "RUNE",     "owned_bonus_levels": 1, "accent": Color("#CAD6EA"), "desc": "Unseal 3 Elder Futhark Nordic Runes and claim 1 for your Rune Pouch."},
	"eclipse_vault":       {"id": "eclipse_vault",       "name": "ECLIPSE VAULT",     "base_price": 1800, "reveal_count": 4, "pick_count": 2, "pool": "MIXED",    "owned_bonus_levels": 1, "accent": Color("#FAD987"), "desc": "Open 4 mixed Zodiacs, Runes & Tablets, pick 2! Seek the rarest relics."},
}

# ==============================================================================
# 10 SHOPS: 6 ZODIAC + 1 NORDIC RUNE + 1 TABLET + 2 VARIETY
# (Hidden appearance weights: Vedic has strictly lowest weight!)
# ==============================================================================
const SHOPKEEPERS := {
	"mr_west": {
		"id": "mr_west", "name": "MR. WEST", "title": "TABLETS",
		"stock_type": "TABLET", "shop_weight": 14, "packs": ["slate_crate", "mega_archive"], "accent": Color("#E2A63B"),
		"greetings": [
			"I carved these tablets in '98. +0.5x and +4% weight per level.",
			"Crack a Slate Crate—owned pairs jump two whole levels.",
			"Taw upgrades your whole slate. Pure vision, no cap.",
		],
	},
	"ducky": {
		"id": "ducky", "name": "DUCKY", "title": "MIXED",
		"stock_type": "VARIETY", "shop_weight": 15, "packs": ["eclipse_vault", "futhark_pouch"], "accent": Color("#4FE3FF"),
		"greetings": [
			"Sit down. Be humble. Or lease a relic for 20% down.",
			"Six skies, twenty-four runes—pick what feeds your engine.",
			"Swing big on the Eclipse Vault or sharpen your slate.",
		],
	},
	"frank_aqua": {
		"id": "frank_aqua", "name": "FRANK AQUA", "title": "MIXED",
		"stock_type": "VARIETY", "shop_weight": 15, "packs": ["eclipse_vault", "slate_crate"], "accent": Color("#5EE896"),
		"greetings": [
			"Nights like this... fresh stamps from every corner of the map.",
			"Velvet booth, rare editions hiding in plain sight.",
			"Mix colors on your Right Dock—synergy beats raw luck.",
		],
	},
	"ptolemy": {
		"id": "ptolemy", "name": "PTOLEMY", "title": "WESTERN",
		"stock_type": "WESTERN", "shop_weight": 10, "packs": ["starlight_pack", "eclipse_vault"], "accent": Color("#7BC9FF"),
		"greetings": [
			"The spheres align in pure geometry—stack your multipliers.",
			"Chart Capricorn sky-high, or weigh your fate with Scorpio.",
			"Twelve western constellations, mapped to the decimal.",
		],
	},
	"jackie_lee": {
		"id": "jackie_lee", "name": "JACKIE LEE", "title": "CHINESE",
		"stock_type": "CHINESE", "shop_weight": 10, "packs": ["menagerie_pack", "eclipse_vault"], "accent": Color("#E64844"),
		"greetings": [
			"Be like water—bend every die on the felt to your will.",
			"Fast hands, clean stunts, zero wasted rolls.",
			"Twelve crimson seals. Force Doubles and break the Dealer's guard.",
		],
	},
	"arya": {
		"id": "arya", "name": "ARYA", "title": "VEDIC",
		"stock_type": "VEDIC", "shop_weight": 4, "packs": ["vedic_lotus_pack", "eclipse_vault"], "accent": Color("#E98A45"),
		"greetings": [
			"Zero to infinity—copy the strongest star on your rack.",
			"Surya mirrors the summit; Chandra reflects the base.",
			"Feed Rahu wisely—what enters its orbit multiplies forever.",
		],
	},
	"balor": {
		"id": "balor", "name": "BALOR", "title": "CELTIC",
		"stock_type": "CELTIC", "shop_weight": 10, "packs": ["emerald_grove_pack", "eclipse_vault"], "accent": Color("#99E550"),
		"greetings": [
			"Unleash the Demon—emerald stamps bleed the house dry.",
			"Ivy triples its neighbors. Place your money-makers right beside it.",
			"Cashback, interest, free rerolls—let the bankroll feast.",
		],
	},
	"ramses": {
		"id": "ramses", "name": "RAMSES", "title": "EGYPTIAN",
		"stock_type": "EGYPTIAN", "shop_weight": 10, "packs": ["papyrus_vault_pack", "eclipse_vault"], "accent": Color("#D1B464"),
		"greetings": [
			"So let it be written—no Major Boss breaks my dynasty.",
			"Read the Dealer with Horus or silence the blind with Ra.",
			"Protect your streak; the plagues spare no table.",
		],
	},
	"carmen": {
		"id": "carmen", "name": "CARMEN", "title": "MAYAN",
		"stock_type": "MAYAN", "shop_weight": 10, "packs": ["obsidian_codex_pack", "futhark_pouch"], "accent": Color("#C084FC"),
		"greetings": [
			"Okay, listen—purple glyphs turn your Tablets and Runes way louder.",
			"Chuen doubles every chance on the board. Don't mess it up.",
			"Stack your Runes, level your pairs, and cash out big.",
		],
	},
	"leandoer": {
		"id": "leandoer", "name": "LEANDOER", "title": "NORDIC RUNES",
		"stock_type": "RUNE", "shop_weight": 11, "packs": ["futhark_pouch", "eclipse_vault"], "accent": Color("#CAD6EA"),
		"greetings": [
			"Frosty Elder Futhark stones—carve Zodiacs, Tablets, or Dice.",
			"Sad boys stay icy. Keep three stones ready for the Boss.",
			"Bronze to Shadow—every carved glyph leaves a cold mark.",
		],
	},
}

# ==============================================================================
# ACHIEVEMENTS / TROPHIES
# ==============================================================================
var TROPHIES: Array[Dictionary] = []

var _tablet_map: Dictionary = {}
var _tablet_pair_map: Dictionary = {}
var _zodiac_map: Dictionary = {}
var _zodiacs_by_cat: Dictionary = {}
var _rune_map: Dictionary = {}
var _runes_by_aett: Dictionary = {}
var _trophy_map: Dictionary = {}
var _trophies_by_tier: Dictionary = {}
var _boss_map: Dictionary = {}
var _die_map: Dictionary = {}
var _craps_map: Dictionary = {}


func _ready() -> void:
	TROPHIES = TrophyCatalog.build_all(
		STARTER_DICE, CRAPS_STAKES, ZODIACS, TABLETS,
		BOSSES, STANDARD_VENUES, EDITIONS, EDITION_ORDER, PACKS, NORDIC_RUNES
	)
	for t in TABLETS:
		_tablet_map[t["id"]] = t
		var p: Array = t["pair"]
		if p.size() == 2:
			_tablet_pair_map[int(p[0]) * 10 + int(p[1])] = t
	for z in ZODIACS:
		_zodiac_map[z["id"]] = z
		var cat: String = str(z["category"])
		if not _zodiacs_by_cat.has(cat):
			_zodiacs_by_cat[cat] = []
		(_zodiacs_by_cat[cat] as Array).append(z)
	for r in NORDIC_RUNES:
		_rune_map[r["id"]] = r
		var aett: String = str(r["aett"])
		if not _runes_by_aett.has(aett):
			_runes_by_aett[aett] = []
		(_runes_by_aett[aett] as Array).append(r)
	for tr in TROPHIES:
		_trophy_map[tr["id"]] = tr
		var tier: String = str(tr.get("tier", "ENGINE"))
		if not _trophies_by_tier.has(tier):
			_trophies_by_tier[tier] = []
		(_trophies_by_tier[tier] as Array).append(tr)
	for b in BOSSES: _boss_map[b["id"]] = b
	for d in STARTER_DICE: _die_map[d["id"]] = d
	for c in CRAPS_STAKES: _craps_map[c["id"]] = c


func get_tablet(id: String) -> Dictionary: return _tablet_map.get(id, {})

func get_tablet_by_pair(a: int, b: int) -> Dictionary:
	var lo := mini(a, b)
	var hi := maxi(a, b)
	return _tablet_pair_map.get(lo * 10 + hi, {})

func get_zodiac(id: String) -> Dictionary: return _zodiac_map.get(id, {})

func get_zodiacs_by_category(cat: String) -> Array:
	return _zodiacs_by_cat.get(cat, [])

func get_rune(id: String) -> Dictionary: return _rune_map.get(id, {})

func get_runes_by_aett(aett: String) -> Array:
	return _runes_by_aett.get(aett, [])

func is_exotic_zodiac(id: String) -> bool:
	return str(get_zodiac(id).get("rarity", "")) == "EXOTIC"

func get_pack(id: String) -> Dictionary: return PACKS.get(id, {})
func get_trophy(id: String) -> Dictionary: return _trophy_map.get(id, {})
func get_trophies_by_tier(tier: String) -> Array: return _trophies_by_tier.get(tier, [])
func get_boss(id: String) -> Dictionary: return _boss_map.get(id, {})

func get_bosses_by_groups(groups: Array) -> Array:
	var out: Array = []
	for b in BOSSES:
		if b["group"] in groups:
			out.append(b)
	return out

func get_starter_die(id: String) -> Dictionary: return _die_map.get(id, STARTER_DICE[0])
func get_craps(id: String) -> Dictionary: return _craps_map.get(id, CRAPS_STAKES[0])
func get_craps_by_idx(idx: int) -> Dictionary: return CRAPS_STAKES[clampi(idx, 0, CRAPS_STAKES.size() - 1)]
func get_craps_die_skin(id: String) -> String:
	var c := get_craps(id)
	var ud := str(c.get("unlocks_die", ""))
	return ud if not ud.is_empty() else "ivory"
func get_edition(id: String) -> Dictionary: return {} if id.is_empty() else EDITIONS.get(id, {})

func get_rarity_tier(rarity: String) -> int:
	match rarity:
		"RARE": return 1
		"MYTHIC": return 2
		"EXOTIC", "ULTRA": return 3
		_: return 0

func get_rarity_color(rarity: String) -> Color:
	match rarity:
		"RARE": return Color("#4FE3FF")
		"MYTHIC": return Color("#F5B841")
		"EXOTIC", "ULTRA": return Color("#FF5CF0")
		_: return Color("#B8A99A")

func get_category_color(cat: String) -> Color:
	match cat:
		"WESTERN": return Color("#7BC9FF")
		"CHINESE": return Color("#E64844")
		"VEDIC": return Color("#E98A45")
		"CELTIC": return Color("#99E550")
		"EGYPTIAN": return Color("#D1B464")
		"MAYAN": return Color("#C084FC")
		"RUNE": return Color("#CAD6EA")
		_: return Color("#E2A63B")

func get_category_card_bg(cat: String) -> Color:
	match cat:
		"WESTERN": return Color("#161934")
		"CHINESE": return Color("#2E121B")
		"VEDIC": return Color("#381D0F")
		"CELTIC": return Color("#132E21")
		"EGYPTIAN": return Color("#302614")
		"MAYAN": return Color("#261533")
		"RUNE": return Color("#1E242E")
		_: return Color("#231915")


func get_passe_quota_mult(passe_num: int) -> float:
	if passe_num <= TOTAL_PASSES:
		var cfg: Dictionary = PASSE_CONFIG[clampi(passe_num - 1, 0, PASSE_CONFIG.size() - 1)]
		return float(cfg["quota_mult"])
	var over := passe_num - TOTAL_PASSES
	return 4.50 * pow(1.22, float(over))


func get_passe_quota_floor_bn(passe_num: int) -> BigNum:
	if passe_num <= TOTAL_PASSES:
		var cfg: Dictionary = PASSE_CONFIG[clampi(passe_num - 1, 0, PASSE_CONFIG.size() - 1)]
		return BigNum.from_float(float(cfg["quota_floor"]))
	var over := passe_num - TOTAL_PASSES
	var exp_val := 10.0 + float(over) * 1.25
	var exp_i := int(floor(exp_val))
	return BigNum.from_sci(pow(10.0, exp_val - float(exp_i)), exp_i)


func get_passe_quota_bn(passe_num: int, craps_idx: int, bankroll_bn: BigNum = null) -> BigNum:
	var floor_bn := get_passe_quota_floor_bn(passe_num)
	var base_bn := floor_bn
	if bankroll_bn != null:
		if bankroll_bn.is_true_infinity():
			base_bn = BigNum.from_sci(9.99, 999)
		elif bankroll_bn.is_positive():
			var dyn_bn := bankroll_bn.mul_float(get_passe_quota_mult(passe_num))
			base_bn = BigNum.max_bn(floor_bn, dyn_bn)
	# Redesigned Craps Escalator quota stipulations: Quartz (+40%), Obsidian (+65% cumulative)
	if craps_idx >= 9:
		base_bn = base_bn.mul_float(1.65)
	elif craps_idx >= 5:
		base_bn = base_bn.mul_float(1.40)
	return base_bn.round_to_10()


func get_passe_min_stake_bn(passe_num: int, craps_idx: int) -> BigNum:
	var base_bn: BigNum
	if passe_num <= TOTAL_PASSES:
		base_bn = BigNum.from_float(float(PASSE_CONFIG[clampi(passe_num - 1, 0, PASSE_CONFIG.size() - 1)]["min_stake"]))
	else:
		base_bn = get_passe_quota_floor_bn(passe_num).mul_float(0.025)
	if craps_idx >= 2:
		base_bn = base_bn.mul_float(0.50)
	return BigNum.max_bn(BigNum.from_int(100), base_bn.round_to_10())


func get_passe_shop_scale_bn(passe_num: int) -> BigNum:
	return get_passe_quota_floor_bn(passe_num).div_float(10000.0)


func get_passe_tier_name(passe_num: int) -> String:
	if passe_num <= TOTAL_PASSES:
		return str(PASSE_CONFIG[clampi(passe_num - 1, 0, PASSE_CONFIG.size() - 1)]["tier_name"])
	return "ENDLESS // PASS %d" % passe_num


func get_standard_venue(passe_num: int) -> Dictionary:
	return STANDARD_VENUES[(passe_num - 1) % STANDARD_VENUES.size()]


func format_money(val: Variant) -> String:
	if val is BigNum:
		return (val as BigNum).format_money()
	return BigNum.from_float(float(val)).format_money()


func format_chip(val: Variant) -> String:
	if val is BigNum:
		return (val as BigNum).format_chip()
	if typeof(val) == TYPE_INT and int(val) < 0:
		return "ALL"
	return BigNum.from_float(float(val)).format_chip()
