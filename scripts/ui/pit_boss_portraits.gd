class_name PitBossPortraits
extends RefCounted

# ==============================================================================
# BOXCARS 1.0.0 — Cohesive 28x28 Pixel-Art Portraits
# - 49 Unique Stylized Pit Boss Entities (matching Major Boss mask/emblem style)
# - 3 Redesigned Shopkeeper Busts: MR. WEST, DUCKY, FRANK AQUA (+ Debt Collector)
# ==============================================================================

static var _cache: Dictionary = {}

# Curated bespoke visual recipes for all 49 unique Pit Boss emblems:
# [bg_motif, mask_shape, mask_mat, headgear, eye_style, shoulder_style]
const PIT_BOSS_RECIPES := {
	"smuggler":    ["crt_grid",  "angular",  "obsidian",  "fedora",      "slit",          "coat"],
	"aunt":        ["rain",      "oval",     "ivory",     "diadem",      "twin_glow",     "robe"],
	"lord":        ["diamonds",  "tall",     "jade",      "pagoda",      "slit",          "collar"],
	"banker":      ["pillars",   "angular",  "brass",     "tophat",      "monocle",       "tux"],
	"sheikh":      ["rays",      "oval",     "ivory",     "keffiyeh",    "twin_glow",     "robe"],
	"hacker":      ["crt_grid",  "visor",    "obsidian",  "antennae",    "visor_bar",     "coat"],
	"general":     ["snow",      "angular",  "silver",    "officer",     "slit",          "epaulette"],
	"architect":   ["pillars",   "hex",      "ivory",     "compass",     "diamond_eye",   "collar"],
	"ai":          ["rings",     "hex",      "cobalt",    "orbit",       "diamond_eye",   "armor"],
	"arbiter":     ["void",      "tall",     "porcelain", "scales",      "shutter",       "robe"],
	"pit_boss":    ["diamonds",  "angular",  "obsidian",  "dealer_cap",  "visor_bar",     "tux"],
	"count":       ["stars",     "tall",     "porcelain", "crest",       "twin_glow",     "collar"],
	"scribe":      ["rays",      "tall",     "sandstone", "nemes",       "slit",          "robe"],
	"alchemist":   ["rings",     "hooded",   "brass",     "goggles",     "twin_glow",     "cloak"],
	"velvet":      ["rain",      "oval",     "porcelain", "beret",       "slit",          "collar"],
	"consul":      ["pillars",   "oval",     "ivory",     "laurel",      "hollow",        "robe"],
	"mask":        ["rain",      "tall",     "porcelain", "venetian",    "slit",          "cloak"],
	"ferryman":    ["crt_grid",  "hooded",   "obsidian",  "cowl",        "twin_glow",     "cloak"],
	"viper":       ["crt_grid",  "angular",  "jade",      "fang_crest",  "vertical_slit", "coat"],
	"jade_dragon": ["diamonds",  "horned",   "jade",      "dragon_horn", "twin_glow",     "collar"],
	"tycoon":      ["pillars",   "wide",     "brass",     "skyline",     "shutter",       "tux"],
	"monk":        ["halo",      "oval",     "ivory",     "halo_ring",   "three_eye",     "robe"],
	"corsair":     ["rain",      "angular",  "obsidian",  "tricorn",     "monocle",       "coat"],
	"carnival":    ["rays",      "oval",     "brass",     "plume",       "twin_glow",     "collar"],
	"catrina":     ["stars",     "skull",    "porcelain", "floral",      "hollow",        "collar"],
	"voodoo":      ["rain",      "skull",    "obsidian",  "voodoo_hat",  "x_eyes",        "coat"],
	"syndicate":   ["crt_grid",  "angular",  "silver",    "trilby",      "visor_bar",     "tux"],
	"broker":      ["pillars",   "wide",     "cobalt",    "bull_horns",  "visor_bar",     "tux"],
	"frost":       ["snow",      "angular",  "silver",    "ice_crown",   "twin_glow",     "fur"],
	"clockwork":   ["rings",     "hex",      "brass",     "gears",       "monocle",       "armor"],
	"maestro":     ["stars",     "oval",     "ivory",     "lyre",        "slit",          "tux"],
	"bunker":      ["crt_grid",  "helm",     "silver",    "weld_helm",   "visor_bar",     "armor"],
	"merchant":    ["rain",      "oval",     "brass",     "plume_cap",   "twin_glow",     "coat"],
	"matador":     ["diamonds",  "angular",  "crimson",   "montera",     "slit",          "epaulette"],
	"phantom":     ["crt_grid",  "oval",     "porcelain", "half_mask",   "monocle",       "cloak"],
	"lion":        ["rays",      "wide",     "brass",     "mane",        "vertical_slit", "fur"],
	"navigator":   ["rings",     "hex",      "cobalt",    "astrolabe",   "diamond_eye",   "coat"],
	"yeti":        ["snow",      "wide",     "silver",    "tusk_horns",  "twin_glow",     "fur"],
	"kitsune":     ["stars",     "angular",  "porcelain", "fox_ears",    "slit",          "robe"],
	"ronin":       ["crt_grid",  "angular",  "obsidian",  "kasa",        "slit",          "cloak"],
	"djinn":       ["stars",     "oval",     "cobalt",    "turban",      "three_eye",     "robe"],
	"carver":      ["pillars",   "tall",     "sandstone", "monolith",    "hollow",        "robe"],
	"watcher":     ["snow",      "hooded",   "obsidian",  "parka",       "twin_glow",     "fur"],
	"leviathan":   ["rain",      "horned",   "jade",      "trident",     "three_eye",     "armor"],
	"astronaut":   ["stars",     "helm",     "silver",    "space_dome",  "visor_bar",     "armor"],
	"colonist":    ["crt_grid",  "helm",     "sandstone", "exo_visor",   "visor_bar",     "armor"],
	"cryptarch":   ["rings",     "hooded",   "amethyst",  "saturn_ring", "diamond_eye",   "robe"],
	"harbinger":   ["void",      "horned",   "amethyst",  "void_crown",  "three_eye",     "cloak"],
	"singularity": ["void",      "hex",      "obsidian",  "black_hole",  "diamond_eye",   "cloak"],
}

const SHOPKEEPER_MONOGRAM_IDS := [
	"mr_west", "ducky", "frank_aqua", "ptolemy", "jackie_lee",
	"arya", "balor", "ramses", "carmen", "leandoer",
]

# 18x20 Handcrafted Death-Note / Blackletter / Thematic First-Letter Pixel Monograms!
# '#' = primary letter fill, '*' = highlight/ornament accent, '@' = secondary signature inlay
const KEEPER_MONOGRAMS := {
	# M — Mr. West (Gothic Old-English M w/ clean shutter-bar gold accents)
	"mr_west": [
		"..................",
		".####........####.",
		"..####......####..",
		"..##*##....##*##..",
		"..##.###..###.##..",
		"..##..######..##..",
		"..##...####...##..",
		"..##....##....##..",
		"..@@....**....@@..",
		"..##....##....##..",
		"..@@..........@@..",
		"..##..........##..",
		"..##..........##..",
		"..##..........##..",
		"..##..........##..",
		"..##..........##..",
		".####........####.",
		"#####........#####",
	],
	# D — Ducky (Crowned Old-English Blackletter D)
	"ducky": [
		"....*...*...*.....",
		"....*********.....",
		"....@@@@@@@@@.....",
		".##########.......",
		"..###....####.....",
		"..###......###....",
		"..###..*....###...",
		"..###..*....###...",
		"..###..*.....###..",
		"..###..*.....###..",
		"..###..*.....###..",
		"..###..*....###...",
		"..###..*....###...",
		"..###......###....",
		"..###....####.....",
		".##########.......",
		"#########.........",
		"..................",
	],
	# F — Frank Aqua (Tall Sleek Calligraphic Serif F w/ Channel Orange accent)
	"frank_aqua": [
		"....#############.",
		"...###*********##.",
		"..###..........##.",
		"..###.............",
		"..###.............",
		"..###....*........",
		"..###########.....",
		"..###@@@@@@@@.....",
		"..###.............",
		"..###.............",
		"..###.............",
		"..###.............",
		"..###.............",
		"..###.............",
		"..###.............",
		".#####............",
		"#######...........",
		"..................",
	],
	# P — Ptolemy (Classical Greek Astral Serif P w/ orbital star)
	"ptolemy": [
		".###########......",
		"..###*****###.....",
		"..###......###....",
		"..###.......###...",
		"..###...*...###...",
		"..###..***..###...",
		"..###...*...###...",
		"..###......###....",
		"..###########.....",
		"..###.............",
		"..###.............",
		"..###.............",
		"..###.............",
		"..###.............",
		"..###.............",
		".#####............",
		"#######...........",
		"..................",
	],
	# J — Jackie Lee (Brushed Martial Calligraphy J w/ Game-of-Death twin black slash!)
	"jackie_lee": [
		".....############.",
		"....###********##.",
		"..........###.....",
		"..........###.....",
		"..........###.....",
		".........@@@@@....",
		"..........###.....",
		".........@@@@@....",
		"..........###.....",
		"..........###.....",
		"..##......###.....",
		"..###.....###.....",
		"..###.....###.....",
		"...###...###......",
		"....#######.......",
		".....#####........",
		"..................",
		"..................",
	],
	# A — Arya (Devanagari/Lotus Pointed Arch A w/ planetary apex bindu)
	"arya": [
		"........**........",
		".......****.......",
		"........##........",
		".......####.......",
		"......##**##......",
		".....###..###.....",
		"....###....###....",
		"....##......##....",
		"...###..**..###...",
		"...############...",
		"..###@@@@@@@@###..",
		"..###........###..",
		"..##..........##..",
		".###..........###.",
		".###..........###.",
		"#####........#####",
		"..................",
		"..................",
	],
	# B — Balor (Demon King Horned Gothic B w/ crimson & white war-paint stripes!)
	"balor": [
		".##..........##...",
		"..###......###....",
		"..###########.....",
		"...###@@@@@###....",
		"...###......###...",
		"...###..**..###...",
		"...###.....###....",
		"...##########.....",
		"...###@@@@@###....",
		"...###......###...",
		"...###..**...###..",
		"...###..**...###..",
		"...###......###...",
		"...###@@@@@###....",
		"..###########.....",
		".###########......",
		"..................",
		"..................",
	],
	# R — Ramses (Monumental Chiseled Pharaonic R w/ lapis & cobra-scarab inlay)
	"ramses": [
		".############.....",
		"..###******###....",
		"..###.......###...",
		"..###..@@...###...",
		"..###..@@...###...",
		"..###.......###...",
		"..###########.....",
		"..###****###......",
		"..###.....###.....",
		"..###......###....",
		"..###.......###...",
		"..###........###..",
		"..###........###..",
		"..###........###..",
		".#####......#####.",
		"#######....#######",
		"..................",
		"..................",
	],
	# C — Carmen (Stylish Curled Blackletter Serif C w/ diamond terminals)
	"carmen": [
		".....#########....",
		"...####*****###...",
		"..###........###..",
		".###..........##..",
		".###...*......**..",
		"###...***.........",
		"###....*..........",
		"###...............",
		"###...............",
		"###...............",
		"###...............",
		"###....*..........",
		".###..........**..",
		".###..........##..",
		"..###........###..",
		"...####@@@@@###...",
		".....#########....",
		"..................",
	],
	# L — Leandoer (Iconic Death-Note Cloister-Black Old-English L on Frost Marble!)
	"leandoer": [
		"..####*...........",
		".##..###..........",
		"##...###..........",
		".....###..........",
		".....###.@........",
		".....###.@........",
		".....###.@........",
		".....###.@........",
		".....###.@........",
		".....###.@........",
		".....###.@........",
		".....###.@........",
		".....###.@.....*..",
		"....####......##..",
		"...#####.....###..",
		"..##############..",
		".####..########...",
		"..................",
	],
}

const MAT_PALETTES := {
	"ivory":     [Color("#EFEAE0"), Color("#C5BDAE"), Color("#8F877A")],
	"obsidian":  [Color("#2C2636"), Color("#1C1724"), Color("#0F0C14")],
	"brass":     [Color("#F2C45A"), Color("#B88428"), Color("#6E4B14")],
	"porcelain": [Color("#F8F5F0"), Color("#D2CED6"), Color("#948E9E")],
	"jade":      [Color("#5EE896"), Color("#238A5C"), Color("#124A34")],
	"silver":    [Color("#DCE4ED"), Color("#93A3B5"), Color("#546273")],
	"crimson":   [Color("#E65C5C"), Color("#9E262B"), Color("#571318")],
	"cobalt":    [Color("#5DA9E9"), Color("#25578A"), Color("#142E4D")],
	"sandstone": [Color("#E3AF7B"), Color("#A86E42"), Color("#613B22")],
	"amethyst":  [Color("#C084FC"), Color("#7E3AF2"), Color("#3E1A78")],
}


static func get_shopkeeper_texture(keeper_id: String, accent: Color = Color("#E2A63B"), neon: Color = Color("#4FE3FF")) -> ImageTexture:
	var key := "keeper_mono|%s" % keeper_id
	if _cache.has(key):
		return _cache[key]

	var img := Image.create(28, 28, false, Image.FORMAT_RGBA8)
	if keeper_id == "debt_collector":
		_draw_debt_collector(img, accent, neon)
	elif KEEPER_MONOGRAMS.has(keeper_id):
		_draw_shopkeeper_monogram(img, keeper_id)
	else:
		return get_pit_boss_texture(keeper_id, Color("#1E382D"), accent, neon)

	var tex := ImageTexture.create_from_image(img)
	_cache[key] = tex
	return tex


static func has_portrait(id: String) -> bool:
	return id == "debt_collector" or KEEPER_MONOGRAMS.has(id) or PIT_BOSS_RECIPES.has(id)


static func get_pit_boss_texture(emblem_id: String, base_col: Color = Color("#1E6146"), accent: Color = Color("#E2A63B"), neon: Color = Color("#4FE3FF")) -> ImageTexture:
	var key := "pit|%s|%s|%s|%s" % [emblem_id, base_col.to_html(false), accent.to_html(false), neon.to_html(false)]
	if _cache.has(key):
		return _cache[key]

	if emblem_id == "debt_collector" or KEEPER_MONOGRAMS.has(emblem_id):
		return get_shopkeeper_texture(emblem_id, accent, neon)

	var recipe: Array = PIT_BOSS_RECIPES.get(emblem_id, PIT_BOSS_RECIPES["smuggler"])
	var bg := base_col.darkened(0.40)
	var img := Image.create(28, 28, false, Image.FORMAT_RGBA8)
	_fill_framed_bg(img, bg, accent, str(recipe[0]))

	var ink := Color("#0E0C14")
	var pal: Array = MAT_PALETTES.get(str(recipe[2]), MAT_PALETTES["ivory"])
	var m_hi: Color = pal[0]
	var m_mid: Color = pal[1]
	var m_lo: Color = pal[2]

	# Shoulders & Coat/Cloak
	_draw_styled_shoulders(img, str(recipe[5]), base_col.darkened(0.55), accent, neon, ink)

	# Stylized Non-Human/Masked Head
	_draw_mask_head(img, str(recipe[1]), m_hi, m_mid, m_lo, ink)

	# Eyes / Visor / Runes
	_draw_eye_signature(img, str(recipe[4]), accent, neon, ink)

	# Iconic Bespoke Headgear / Halo / Crown
	_draw_headgear(img, str(recipe[3]), m_hi, accent, neon, ink)

	var tex := ImageTexture.create_from_image(img)
	_cache[key] = tex
	return tex


# ==============================================================================
# COHESIVE SHOPKEEPERS (28x28 — Same Tarot/Idol Visual Language as Bosses!)
# ==============================================================================

# ==============================================================================
# DEATH-NOTE-STYLE PIXEL MONOGRAM CRESTS FOR ALL 10 SHOPKEEPERS (28x28)
# Each shopkeeper gets a uniquely stylized First-Letter crest in BOXCARS pixel art!
# ==============================================================================
static func _draw_shopkeeper_monogram(img: Image, kid: String) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = hash("KEEPER_MONO::" + kid)

	var bg_lo := Color("#1E1512")
	var bg_hi := Color("#33231C")
	var rim := Color("#E2A63B")
	var fg := Color("#FAD987")
	var fg_hi := Color("#FFF7D6")
	var fg_lo := Color("#996518")
	var star_col := Color("#FAD987")
	var inlay := Color("#140F0D")
	var outline := Color("#110C0A")
	var motif := "mottle"

	match kid:
		"mr_west":
			bg_lo = Color("#211612"); bg_hi = Color("#3A271E"); rim = Color("#E2A63B")
			fg = Color("#E2A63B"); fg_hi = Color("#FFF4C2"); fg_lo = Color("#8F6118")
			star_col = Color("#FFF4C2"); inlay = Color("#18110E"); outline = Color("#0D0907")
			motif = "diamonds"
		"ducky":
			bg_lo = Color("#0F182D"); bg_hi = Color("#1B2D52"); rim = Color("#4FE3FF")
			fg = Color("#F5F0E4"); fg_hi = Color("#FFFFFF"); fg_lo = Color("#94A3B8")
			star_col = Color("#FAD987"); inlay = Color("#E2A63B"); outline = Color("#090E1A")
			motif = "pinstripe"
		"frank_aqua":
			bg_lo = Color("#0D2528"); bg_hi = Color("#18454A"); rim = Color("#5EE896")
			fg = Color("#5EE896"); fg_hi = Color("#C2FCE0"); fg_lo = Color("#1E7B50")
			star_col = Color("#FFFFFF"); inlay = Color("#FB923C"); outline = Color("#081719")
			motif = "scan"
		"ptolemy":
			bg_lo = Color("#09165E"); bg_hi = Color("#18308C"); rim = Color("#A9B9DF")
			fg = Color("#F5F2E6"); fg_hi = Color("#FFFFFF"); fg_lo = Color("#A8B8D8")
			star_col = Color("#FAD987"); inlay = Color("#4FE3FF"); outline = Color("#050A2B")
			motif = "stars"
		"jackie_lee":
			bg_lo = Color("#470B18"); bg_hi = Color("#731523"); rim = Color("#D9A83E")
			fg = Color("#FDE047"); fg_hi = Color("#FFFBEB"); fg_lo = Color("#B87E1A")
			star_col = Color("#FFFFFF"); inlay = Color("#140B0E"); outline = Color("#24040B")
			motif = "lacquer"
		"arya":
			bg_lo = Color("#D66D28"); bg_hi = Color("#F2A047"); rim = Color("#526B30")
			fg = Color("#76428A"); fg_hi = Color("#A66BC2"); fg_lo = Color("#472257")
			star_col = Color("#FDE047"); inlay = Color("#FAD987"); outline = Color("#2F163B")
			motif = "mottle"
		"balor":
			bg_lo = Color("#0D2117"); bg_hi = Color("#1D4732"); rim = Color("#99E550")
			fg = Color("#E64844"); fg_hi = Color("#FF8A85"); fg_lo = Color("#7D1A1A")
			star_col = Color("#FAF4E6"); inlay = Color("#140D0E"); outline = Color("#07120C")
			motif = "moss"
		"ramses":
			bg_lo = Color("#BFA054"); bg_hi = Color("#DAC072"); rim = Color("#223B73")
			fg = Color("#1D3461"); fg_hi = Color("#38BDF8"); fg_lo = Color("#0F1B36")
			star_col = Color("#FDE047"); inlay = Color("#C93A3A"); outline = Color("#5E4B2B")
			motif = "papyrus"
		"carmen":
			bg_lo = Color("#542B66"); bg_hi = Color("#824794"); rim = Color("#351C3C")
			fg = Color("#F472B6"); fg_hi = Color("#FBCFE8"); fg_lo = Color("#9D174D")
			star_col = Color("#FAD987"); inlay = Color("#FDE047"); outline = Color("#291130")
			motif = "amethyst"
		"leandoer":
			bg_lo = Color("#C2CFE4"); bg_hi = Color("#DEE8FB"); rim = Color("#E9E8E1")
			fg = Color("#1B2130"); fg_hi = Color("#3B4763"); fg_lo = Color("#0C0F17")
			star_col = Color("#38BDF8"); inlay = Color("#C084FC"); outline = Color("#94A3B8")
			motif = "marble"

	# 1. Thematic 28x28 Plaque Backdrop matching BOXCARS pixel aesthetics
	for y in range(28):
		for x in range(28):
			var c: Color
			if x == 0 or y == 0 or x == 27 or y == 27:
				c = rim
			elif x == 1 or y == 1 or x == 26 or y == 26:
				c = rim.darkened(0.35) if (x == 26 or y == 26) else rim.lightened(0.18)
				if motif == "papyrus" and ((x + y) % 4 < 2):
					c = Color("#FDE047")
			else:
				var n := rng.randf()
				c = bg_lo.lerp(bg_hi, n * 0.65)
				match motif:
					"diamonds":
						if (x + y) % 6 == 0 or (x - y + 28) % 6 == 0: c = bg_hi
					"pinstripe":
						if (x + y) % 4 == 0: c = bg_hi.lightened(0.08)
					"scan":
						if y % 3 == 0: c = bg_hi
					"stars":
						if ((x * 7 + y * 13) % 41) == 0: c = Color("#FAD987")
					"lacquer":
						if rng.randf() < 0.22: c = Color("#4C1538")
					"moss":
						if (x + y * 2) % 5 == 0: c = Color("#2C7457")
					"papyrus":
						if x % 3 == 0 or y % 3 == 0: c = bg_lo.darkened(0.08)
					"amethyst":
						if rng.randf() < 0.10: c = Color("#B87C45")
					"marble":
						var wave := (sin(float(x) * 0.45) + cos(float(y) * 0.45)) * 0.25 + 0.5
						c = bg_lo.lerp(bg_hi, clampf(wave * 0.6 + n * 0.4, 0.0, 1.0))
			img.set_pixel(x, y, c)

	# Corner accent dots
	for pt in [Vector2i(3, 3), Vector2i(24, 3), Vector2i(3, 24), Vector2i(24, 24)]:
		img.set_pixel(pt.x, pt.y, rim.lightened(0.25))

	# 2. Render Crisp Stylized 18x18 Monogram Centered at (5, 5) with 1px Ink Outline & Bevel!
	var grid: Array = KEEPER_MONOGRAMS[kid]
	var ox := 5
	var oy := 5
	# Outline + drop shadow pass
	for gy in range(grid.size()):
		var row: String = grid[gy]
		for gx in range(mini(18, row.length())):
			var ch := row[gx]
			if ch != ".":
				var px := ox + gx
				var py := oy + gy
				for dy in range(-1, 2):
					for dx in range(-1, 2):
						if dx == 0 and dy == 0: continue
						_px(img, px + dx, py + dy, outline)
				_px(img, px + 1, py + 2, outline)

	# Fill pass with top-to-bottom metallic/calligraphic bevel shading!
	for gy in range(grid.size()):
		var row: String = grid[gy]
		for gx in range(mini(18, row.length())):
			var ch := row[gx]
			if ch == ".":
				continue
			var px := ox + gx
			var py := oy + gy
			if ch == "*":
				_px(img, px, py, star_col)
			elif ch == "@":
				_px(img, px, py, inlay)
			else:
				var col := fg_hi if gy <= 3 else (fg if gy <= 11 else fg_lo)
				_px(img, px, py, col)


static func _draw_mr_west(img: Image, accent: Color, neon: Color) -> void:
	# MR. WEST — Sculpted obsidian-bronze hooded figure in signature gold shutter-visor shades + floating rune sparks
	var bg := Color("#1E1510")
	var ink := Color("#0D0907")
	var bronze_hi := Color("#D9A84E")
	var bronze_mid := Color("#8F6422")
	var robe := Color("#2B1F19")
	_fill_framed_bg(img, bg, accent, "pillars")

	# Twin Phoenician cyan rune sparks in top corners
	for sx in [4, 23]:
		_px(img, sx, 4, neon); _px(img, sx, 6, neon); _px(img, sx - 1, 5, accent); _px(img, sx + 1, 5, accent)

	# Broad structured hood & sculpted shoulders with brass collar chain
	_draw_styled_shoulders(img, "coat", robe, bronze_hi, neon, ink)
	# Gold chain medallion on chest
	for x in range(11, 17): _px(img, x, 21, bronze_hi)
	_rect(img, 13, 22, 2, 3, Color("#FDE047"))
	_px(img, 13, 23, neon)

	# Sculpted hood silhouette
	for y in range(4, 19):
		var hw := 6 if (y >= 7 and y <= 16) else (5 if (y == 6 or y == 17) else 3)
		for x in range(14 - hw, 14 + hw):
			if x == 14 - hw or x == 13 + hw or y == 4:
				_px(img, x, y, ink)
			elif x == 14 - hw + 1 or x == 12 + hw:
				_px(img, x, y, bronze_mid)
			else:
				_px(img, x, y, Color("#1D1614"))

	# Sculpted obsidian-brass face inside hood
	for y in range(7, 18):
		var fw := 4 if (y >= 8 and y <= 14) else (3 if y <= 16 else 2)
		for x in range(14 - fw, 14 + fw):
			_px(img, x, y, bronze_mid if x < 14 else Color("#634419"))

	# Iconic Shutter Shades (gold horizontal bars with glowing cyan visor core!)
	_rect(img, 9, 10, 10, 4, ink)
	for x in range(10, 18):
		_px(img, x, 10, Color("#FDE047"))
		_px(img, x, 12, bronze_hi)
	_rect(img, 10, 11, 3, 1, neon)
	_rect(img, 15, 11, 3, 1, neon)
	# Subtle sculpted chin line
	_rect(img, 12, 16, 4, 1, Color("#FDE047"))


static func _draw_ducky(img: Image, accent: Color, _neon: Color) -> void:
	# DUCKY — Starlit sapphire avian masquerade idol w/ golden crown, crisp gold beak mask & cyan starlight eyes
	var bg := Color("#121733")
	var ink := Color("#090B1A")
	var gold := Color("#F5B841")
	var gold_hi := Color("#FDE047")
	var cyan := Color("#4FE3FF")
	var cloak := Color("#1D254D")
	_fill_framed_bg(img, bg, cyan, "stars")

	# Royal starlight collar shoulders
	_draw_styled_shoulders(img, "collar", cloak, gold, cyan, ink)
	_px(img, 13, 22, cyan); _px(img, 14, 22, cyan)

	# 3-Point Celestial Crown on top
	_rect(img, 9, 6, 10, 2, gold)
	_px(img, 9, 4, gold_hi); _px(img, 9, 5, gold)
	_px(img, 13, 3, gold_hi); _px(img, 14, 3, gold_hi); _px(img, 13, 4, gold); _px(img, 14, 4, gold); _px(img, 13, 5, cyan); _px(img, 14, 5, cyan)
	_px(img, 18, 4, gold_hi); _px(img, 18, 5, gold)

	# Sculpted dark-sapphire / ivory avian mask head
	for y in range(8, 19):
		var hw := 5 if (y >= 9 and y <= 14) else (4 if y <= 16 else 3)
		for x in range(14 - hw, 14 + hw):
			if x == 14 - hw or x == 13 + hw:
				_px(img, x, y, ink)
			elif y <= 12:
				_px(img, x, y, Color("#EFEAE0") if x < 14 else Color("#C8C2B8"))
			else:
				_px(img, x, y, Color("#242C54"))

	# Glowing starlight cyan lens eyes
	_rect(img, 10, 10, 3, 2, ink); _px(img, 11, 10, cyan); _px(img, 11, 11, Color("#FFFFFF"))
	_rect(img, 15, 10, 3, 2, ink); _px(img, 16, 10, cyan); _px(img, 16, 11, Color("#FFFFFF"))

	# Iconic Golden Sculpted Beak Mask (geometric, crisp, idol-like!)
	for x in range(10, 18): _px(img, x, 13, ink)
	for x in range(10, 18): _px(img, x, 14, gold_hi if x < 15 else gold)
	for x in range(11, 17): _px(img, x, 15, gold)
	for x in range(12, 16): _px(img, x, 16, Color("#B8791A"))
	_px(img, 13, 17, ink); _px(img, 14, 17, ink)
	# Crown outline accents
	_px(img, 8, 6, ink); _px(img, 19, 6, ink)
	_px(img, 10, 7, accent)


static func _draw_frank_aqua(img: Image, _accent: Color, neon: Color) -> void:
	# FRANK AQUA — Crimson-jade lacquer silhouette, sculpted emerald-aqua crown hair, ivory headband & cyan slit visor
	var bg := Color("#231118")
	var ink := Color("#0E080B")
	var jade_hi := Color("#5EE896")
	var jade_mid := Color("#22B573")
	var jade_lo := Color("#126945")
	var gold := Color("#F5B841")
	var ivory := Color("#F4EFE6")
	_fill_framed_bg(img, bg, jade_hi, "diamonds")

	# Lacquer jacket shoulders with jade & gold trim
	_draw_styled_shoulders(img, "coat", Color("#331720"), jade_hi, gold, ink)
	_rect(img, 13, 21, 2, 4, gold)

	# Sculpted vibrant emerald/aqua crown hair
	for y in range(4, 10):
		var hw := 5 if y >= 6 else (4 if y == 5 else 3)
		for x in range(14 - hw, 14 + hw):
			if x == 14 - hw or x == 13 + hw or y == 4:
				_px(img, x, y, ink)
			elif (x + y) % 3 == 0:
				_px(img, x, y, jade_hi)
			else:
				_px(img, x, y, jade_mid if x < 15 else jade_lo)

	# Ivory-gold headband across brow
	_rect(img, 9, 9, 10, 2, ivory)
	_px(img, 8, 9, ink); _px(img, 19, 9, ink)
	_px(img, 13, 9, gold); _px(img, 14, 9, gold)

	# Sleek obsidian-lacquer mask lower face
	for y in range(11, 19):
		var hw := 4 if y <= 15 else (3 if y <= 17 else 2)
		for x in range(14 - hw, 14 + hw):
			if x == 14 - hw or x == 13 + hw or y == 18:
				_px(img, x, y, ink)
			else:
				_px(img, x, y, Color("#241B26") if x < 14 else Color("#18111A"))

	# Glowing aqua visor eye slit
	_rect(img, 10, 12, 8, 2, ink)
	for x in range(11, 17):
		_px(img, x, 12, neon if (x == 12 or x == 15) else jade_hi)
	# Subtle gold mouth seal
	_rect(img, 12, 16, 4, 1, gold)


static func _draw_debt_collector(img: Image, accent: Color, neon: Color) -> void:
	# THE DEBT COLLECTOR — Crimson vignette, bone skull-mask, brass monocle & glowing red glare
	var bg := Color("#2B0E12")
	var ink := Color("#0B0507")
	var bone := Color("#EFE7D4")
	var bone_sh := Color("#B8AC99")
	_fill_framed_bg(img, bg, accent, "void")
	_draw_styled_shoulders(img, "tux", Color("#1C0C10"), accent, Color("#F5B841"), ink)
	_draw_mask_head(img, "skull", bone, bone_sh, Color("#7D7366"), ink)
	_draw_headgear(img, "tophat", bone, Color("#F5B841"), accent, ink)
	# Left hollow crimson eye + Right gleaming brass monocle
	_rect(img, 10, 11, 3, 2, ink); _px(img, 11, 11, Color("#FF4A4A"))
	_rect(img, 15, 10, 4, 4, Color("#F5B841"))
	_rect(img, 16, 11, 2, 2, neon)
	_px(img, 18, 14, Color("#F5B841")); _px(img, 18, 16, Color("#F5B841"))


# ==============================================================================
# MODULAR PROCEDURAL PAINTERS (28x28, exact BossPortraits visual coherence)
# ==============================================================================

static func _px(img: Image, x: int, y: int, c: Color) -> void:
	if x >= 1 and x <= 26 and y >= 1 and y <= 26:
		img.set_pixel(x, y, c)


static func _rect(img: Image, x0: int, y0: int, w: int, h: int, c: Color) -> void:
	for y in range(y0, y0 + h):
		for x in range(x0, x0 + w):
			_px(img, x, y, c)


static func _fill_framed_bg(img: Image, bg: Color, accent: Color, motif: String) -> void:
	img.fill(bg)
	var edge := bg.darkened(0.45)
	for i in range(28):
		img.set_pixel(i, 0, edge); img.set_pixel(i, 27, edge)
		img.set_pixel(0, i, edge); img.set_pixel(27, i, edge)
	var sub := bg.lightened(0.14)
	var glow := accent.darkened(0.35)
	match motif:
		"crt_grid":
			for y in range(2, 26, 3):
				for x in range(2, 26): _px(img, x, y, bg.darkened(0.14))
		"rain":
			for k in range(6):
				var rx := 3 + k * 4
				for y in range(2 + (k % 3) * 2, 22, 5):
					_px(img, rx, y, sub); _px(img, rx, y + 1, glow)
		"stars":
			for pt in [Vector2i(4, 4), Vector2i(23, 5), Vector2i(6, 13), Vector2i(22, 14), Vector2i(14, 3), Vector2i(4, 21), Vector2i(24, 20)]:
				_px(img, pt.x, pt.y, glow)
		"halo":
			for a in range(20):
				var ang := float(a) * TAU / 20.0
				_px(img, int(round(13.5 + cos(ang) * 9.5)), int(round(11.0 + sin(ang) * 8.0)), glow)
		"pillars":
			for y in range(2, 26):
				_px(img, 4, y, sub); _px(img, 5, y, bg.darkened(0.15))
				_px(img, 22, y, bg.darkened(0.15)); _px(img, 23, y, sub)
		"diamonds":
			for y in range(3, 25, 6):
				for x in range(3, 25, 6):
					_px(img, x, y, sub); _px(img, x + 3, y + 3, glow)
		"rays":
			for r in range(2, 12):
				_px(img, 14 - r, 11 - r / 2, glow); _px(img, 14 + r, 11 - r / 2, glow)
				_px(img, 14 - r, 11, sub); _px(img, 14 + r, 11, sub)
		"rings":
			for a in range(24):
				var ang := float(a) * TAU / 24.0
				_px(img, int(round(13.5 + cos(ang) * 10.5)), int(round(12.5 + sin(ang) * 10.5)), sub)
		"snow":
			for pt in [Vector2i(3, 5), Vector2i(8, 3), Vector2i(20, 4), Vector2i(24, 9), Vector2i(5, 16), Vector2i(23, 17)]:
				_px(img, pt.x, pt.y, Color("#DCEEFF", 0.55))
		"void":
			for a in range(24):
				var ang := float(a) * TAU / 24.0
				_px(img, int(round(13.5 + cos(ang) * 9.0)), int(round(11.5 + sin(ang) * 8.5)), accent if a % 3 == 0 else glow)


static func _draw_styled_shoulders(img: Image, style: String, col: Color, trim: Color, neon: Color, ink: Color) -> void:
	for y in range(19, 27):
		var spread := mini(11, 6 + (y - 19))
		for x in range(14 - spread, 14 + spread):
			if x == 14 - spread or x == 13 + spread or y == 19:
				_px(img, x, y, ink)
			elif y == 20:
				_px(img, x, y, trim)
			else:
				_px(img, x, y, col if (x + y) % 5 != 0 else col.darkened(0.14))
	match style:
		"tux":
			_rect(img, 12, 20, 4, 6, Color("#EFEAE0"))
			_rect(img, 13, 21, 2, 5, trim)
		"epaulette":
			_rect(img, 5, 19, 4, 2, trim); _rect(img, 19, 19, 4, 2, trim)
			_px(img, 6, 19, neon); _px(img, 21, 19, neon)
		"collar":
			for i in range(4):
				_px(img, 7 + i, 17 + i, trim); _px(img, 20 - i, 17 + i, trim)
				_px(img, 6 + i, 17 + i, ink); _px(img, 21 - i, 17 + i, ink)
		"armor":
			_rect(img, 6, 20, 16, 2, trim)
			_px(img, 13, 23, neon); _px(img, 14, 23, neon)
		"fur":
			for x in range(6, 22):
				_px(img, x, 19, Color("#E3E8F0") if x % 2 == 0 else Color("#A5B4C7"))
				_px(img, x, 20, Color("#BFCBD9") if x % 2 == 1 else Color("#8596AB"))
		"cloak":
			_px(img, 13, 21, trim); _px(img, 14, 21, trim); _px(img, 13, 22, neon); _px(img, 14, 22, neon)


static func _draw_mask_head(img: Image, shape: String, hi: Color, mid: Color, lo: Color, ink: Color) -> void:
	for y in range(7, 19):
		var hw := 4
		match shape:
			"oval":    hw = 4 if (y >= 9 and y <= 15) else (3 if (y == 8 or y == 16 or y == 17) else 2)
			"angular": hw = 5 if (y >= 8 and y <= 13) else (4 if y <= 15 else (3 if y <= 17 else 2))
			"tall":    hw = 4 if (y >= 8 and y <= 16) else 3
			"hex":     hw = 5 if (y >= 10 and y <= 14) else (4 if (y == 9 or y == 15) else 2)
			"wide":    hw = 5 if (y >= 8 and y <= 16) else 4
			"horned":  hw = 4 if (y >= 9 and y <= 15) else 3
			"hooded":  hw = 5 if (y >= 8 and y <= 17) else 3
			"visor":   hw = 5 if (y >= 9 and y <= 15) else 3
			"helm":    hw = 5 if (y >= 8 and y <= 16) else 4
			"skull":   hw = 5 if (y >= 8 and y <= 13) else (3 if y <= 17 else 2)
		for x in range(14 - hw, 14 + hw):
			if x == 14 - hw or x == 13 + hw or y == 7 or y == 18:
				_px(img, x, y, ink)
			elif shape == "hooded" and (x == 14 - hw + 1 or x == 12 + hw):
				_px(img, x, y, lo)
			else:
				_px(img, x, y, hi if x < 14 else (mid if x < 14 + hw - 2 else lo))
	if shape == "skull":
		# Crisp sculpted skull teeth / jaw slits
		_px(img, 12, 17, ink); _px(img, 14, 17, ink); _px(img, 15, 17, ink)


static func _draw_eye_signature(img: Image, style: String, acc: Color, neon: Color, ink: Color) -> void:
	match style:
		"slit":
			_rect(img, 10, 11, 3, 2, ink); _rect(img, 15, 11, 3, 2, ink)
			_px(img, 11, 11, neon); _px(img, 16, 11, neon)
		"twin_glow":
			_rect(img, 10, 11, 3, 2, ink); _rect(img, 15, 11, 3, 2, ink)
			_px(img, 11, 11, acc); _px(img, 12, 11, neon); _px(img, 15, 11, neon); _px(img, 16, 11, acc)
		"monocle":
			_rect(img, 10, 11, 3, 2, ink); _px(img, 11, 11, acc)
			_rect(img, 15, 10, 4, 4, acc); _rect(img, 16, 11, 2, 2, neon)
		"visor_bar":
			_rect(img, 9, 11, 10, 3, ink)
			for x in range(10, 18): _px(img, x, 12, neon if x % 2 == 0 else acc)
		"three_eye":
			_px(img, 11, 12, ink); _px(img, 11, 11, neon)
			_px(img, 16, 12, ink); _px(img, 16, 11, neon)
			_rect(img, 13, 8, 2, 3, ink); _px(img, 13, 9, acc); _px(img, 14, 9, neon)
		"x_eyes":
			for d in [Vector2i(10, 11), Vector2i(12, 11), Vector2i(11, 12), Vector2i(10, 13), Vector2i(12, 13)]:
				_px(img, d.x, d.y, neon)
			for d in [Vector2i(15, 11), Vector2i(17, 11), Vector2i(16, 12), Vector2i(15, 13), Vector2i(17, 13)]:
				_px(img, d.x, d.y, neon)
		"hollow":
			_rect(img, 10, 11, 3, 3, ink); _rect(img, 15, 11, 3, 3, ink)
			_px(img, 11, 12, acc); _px(img, 16, 12, acc)
		"diamond_eye":
			_rect(img, 12, 10, 4, 4, ink)
			_px(img, 13, 11, neon); _px(img, 14, 11, neon); _px(img, 13, 12, Color("#FFFFFF")); _px(img, 14, 12, acc)
		"shutter":
			_rect(img, 9, 10, 10, 4, ink)
			for x in range(10, 18): _px(img, x, 10, acc); _px(img, x, 12, neon)
		"vertical_slit":
			_rect(img, 10, 10, 3, 4, ink); _rect(img, 15, 10, 3, 4, ink)
			_px(img, 11, 11, neon); _px(img, 11, 12, acc); _px(img, 16, 11, neon); _px(img, 16, 12, acc)


static func _draw_headgear(img: Image, gear: String, mat_hi: Color, acc: Color, neon: Color, ink: Color) -> void:
	match gear:
		"fedora", "trilby", "dealer_cap":
			_rect(img, 6, 7, 16, 2, ink); _rect(img, 7, 7, 14, 1, acc if gear == "dealer_cap" else Color("#2C2636"))
			_rect(img, 9, 4, 10, 3, Color("#241F2C") if gear != "dealer_cap" else acc.darkened(0.35))
			_rect(img, 9, 6, 10, 1, neon if gear == "dealer_cap" else acc)
		"tophat", "voodoo_hat":
			_rect(img, 7, 7, 14, 2, ink)
			_rect(img, 9, 2, 10, 5, Color("#18141E"))
			_rect(img, 9, 6, 10, 1, neon if gear == "voodoo_hat" else acc)
			if gear == "voodoo_hat":
				_px(img, 13, 4, Color("#EFEAE0")); _px(img, 14, 4, Color("#EFEAE0"))
		"diadem", "crest", "ice_crown", "void_crown":
			_rect(img, 9, 6, 10, 2, acc)
			for cx in [9, 13, 14, 18]: _px(img, cx, 4, neon); _px(img, cx, 5, acc)
			if gear == "void_crown":
				_px(img, 11, 3, neon); _px(img, 16, 3, neon)
		"pagoda", "monolith", "skyline":
			_rect(img, 8, 6, 12, 2, acc)
			_rect(img, 10, 4, 8, 2, acc.darkened(0.2))
			_rect(img, 12, 2, 4, 2, neon)
		"keffiyeh", "turban":
			_rect(img, 8, 4, 12, 4, mat_hi if gear == "keffiyeh" else acc)
			_rect(img, 8, 6, 12, 1, acc if gear == "keffiyeh" else neon)
			_px(img, 13, 5, neon); _px(img, 14, 5, neon)
		"antennae", "exo_visor":
			_px(img, 9, 5, acc); _px(img, 8, 3, neon); _px(img, 18, 5, acc); _px(img, 19, 3, neon)
			_rect(img, 10, 6, 8, 1, acc)
		"officer", "montera":
			_rect(img, 7, 5, 14, 3, Color("#242936") if gear == "officer" else Color("#1C1318"))
			_rect(img, 8, 7, 12, 1, acc)
			_px(img, 13, 5, neon); _px(img, 14, 5, neon)
		"compass", "astrolabe":
			_px(img, 13, 2, acc); _px(img, 14, 2, acc); _px(img, 13, 3, neon); _px(img, 14, 3, neon)
			for i in range(4): _px(img, 13 - i, 4 + i, acc); _px(img, 14 + i, 4 + i, acc)
		"orbit", "saturn_ring":
			for x in range(5, 23):
				_px(img, x, 6 if (x < 10 or x > 17) else 4, neon if x % 2 == 0 else acc)
		"scales":
			_rect(img, 6, 5, 16, 1, acc)
			_px(img, 7, 6, neon); _px(img, 7, 7, acc); _px(img, 20, 6, neon); _px(img, 20, 7, acc)
			_px(img, 13, 3, acc); _px(img, 14, 3, acc); _px(img, 13, 4, acc); _px(img, 14, 4, acc)
		"nemes":
			for y in range(6, 17):
				_px(img, 8, y, acc if y % 2 == 0 else Color("#1C2F57"))
				_px(img, 19, y, acc if y % 2 == 0 else Color("#1C2F57"))
			_rect(img, 9, 5, 10, 2, acc)
		"goggles":
			_rect(img, 8, 6, 12, 2, Color("#4D351A"))
			_rect(img, 9, 6, 4, 3, acc); _rect(img, 15, 6, 4, 3, acc)
			_px(img, 10, 7, neon); _px(img, 16, 7, neon)
		"beret", "plume_cap", "plume":
			_rect(img, 8, 5, 12, 3, acc.darkened(0.25))
			for i in range(4): _px(img, 18 + i, 5 - i, neon if i > 1 else acc)
		"laurel":
			for i in range(4):
				_px(img, 8 + i, 7 - i, acc); _px(img, 19 - i, 7 - i, acc)
				_px(img, 9 + i, 6 - i, neon if i == 3 else acc)
		"venetian", "half_mask":
			_rect(img, 9, 7, 10, 2, acc)
			_px(img, 13, 14, mat_hi); _px(img, 14, 14, mat_hi); _px(img, 13, 15, acc); _px(img, 14, 15, acc)
		"cowl", "parka":
			for y in range(5, 17):
				_px(img, 8, y, ink); _px(img, 19, y, ink)
				_px(img, 9, y, acc.darkened(0.35)); _px(img, 18, y, acc.darkened(0.35))
			_rect(img, 9, 4, 10, 2, acc.darkened(0.25))
		"fang_crest", "bull_horns", "dragon_horn", "tusk_horns":
			for i in range(5):
				_px(img, 9 - i, 7 - i, acc if i < 3 else neon)
				_px(img, 18 + i, 7 - i, acc if i < 3 else neon)
		"halo_ring", "black_hole":
			for a in range(16):
				var ang := float(a) * TAU / 16.0
				_px(img, int(round(13.5 + cos(ang) * 7.5)), int(round(6.5 + sin(ang) * 3.0)), neon if a % 2 == 0 else acc)
		"tricorn":
			_rect(img, 5, 7, 18, 2, ink)
			_rect(img, 8, 4, 12, 3, Color("#1D1924"))
			_px(img, 13, 5, acc); _px(img, 14, 5, acc)
		"floral":
			for cx in [9, 12, 15, 18]:
				_rect(img, cx, 5, 2, 2, neon if cx % 2 == 0 else acc)
		"gears":
			for cx in [7, 13, 20]:
				_rect(img, cx, 4, 3, 3, acc); _px(img, cx + 1, 5, neon)
		"lyre":
			_px(img, 10, 3, acc); _px(img, 10, 4, acc); _px(img, 10, 5, acc)
			_px(img, 17, 3, acc); _px(img, 17, 4, acc); _px(img, 17, 5, acc)
			_rect(img, 10, 6, 8, 1, acc); _px(img, 13, 4, neon); _px(img, 14, 4, neon)
		"weld_helm", "space_dome":
			_rect(img, 8, 5, 12, 2, mat_hi)
			_rect(img, 9, 4, 10, 1, acc)
		"mane":
			for a in range(18):
				var ang := float(a) * TAU / 18.0
				_px(img, int(round(13.5 + cos(ang) * 7.5)), int(round(12.5 + sin(ang) * 7.5)), acc if a % 2 == 0 else neon)
		"fox_ears":
			for i in range(4):
				_px(img, 9 + i / 2, 7 - i, mat_hi); _px(img, 10, 7 - i, neon if i < 2 else mat_hi)
				_px(img, 18 - i / 2, 7 - i, mat_hi); _px(img, 17, 7 - i, neon if i < 2 else mat_hi)
		"kasa":
			for i in range(4):
				_rect(img, 4 + i * 2, 7 - i, 20 - i * 4, 1, acc if i % 2 == 0 else acc.darkened(0.28))
		"trident":
			_px(img, 9, 3, neon); _px(img, 9, 4, acc); _px(img, 9, 5, acc)
			_px(img, 13, 2, neon); _px(img, 14, 2, neon); _px(img, 13, 3, acc); _px(img, 14, 3, acc); _px(img, 13, 4, acc); _px(img, 14, 4, acc)
			_px(img, 18, 3, neon); _px(img, 18, 4, acc); _px(img, 18, 5, acc)
			_rect(img, 9, 6, 10, 1, acc)
