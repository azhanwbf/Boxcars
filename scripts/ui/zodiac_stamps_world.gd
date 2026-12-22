class_name ZodiacStampsWorld
extends RefCounted

# ==============================================================================
# BOXCARS 1.0.0b2 — 64x32 Handcrafted World Zodiac Stamp Pixel Art
# Built directly from the user's 4 uploaded PNG/.ase references:
# - ORANGE VEDIC:   Mottled saffron-orange, olive-gold 1px border, horizontal
#                   solar system w/ royal-purple (#76428A) 1px highlight on the
#                   active planet (Rahu = first 4, Ketu = last 4, Bhraman = all!)
# - GREEN CELTIC:   Mottled emerald moss, bright lime (#99E550) 1px border,
#                   deep forest-pine (#005331) beveled Ogham glyphs
# - YELLOW EGYPT:   Woven papyrus-gold crosshatch w/ antique umber (#907444)
#                   border & vignette corners, dark sepia (#695634) ink glyphs
# - PURPLE MAYAN:   Mottled amethyst stone w/ warm amber flecks, dark plum
#                   (#351C3C) border & diagonal-hatched 16x16 simplified glyphs
# ==============================================================================

# 12 Egyptian + Amun-Ra crisp dark-sepia ink glyphs (centered on 64x32!)
const EGYPT_GLYPHS := {
	"eye": [
		"..........################..........",
		"......####................####......",
		"...###.........######.........###...",
		".##..........##########..........##.",
		"#...........############...##......#",
		"#...........############...##......#",
		"#......##...############...........#",
		".##....##....##########..........##.",
		"...###.........######.........###...",
		"......####................####......",
		"..........################..........",
	],
	"knot": [
		"......######......",
		"....##......##....",
		"...#..........#...",
		"...#..........#...",
		"....##......##....",
		"......######......",
		"....##########....",
		"..##....##....##..",
		".#......##......#.",
		".#.....####.....#.",
		"..#...##..##...#..",
		".....##....##.....",
		"....##......##....",
		"....##########....",
	],
	"crown": [
		"........##........",
		".......####.......",
		"......##..##......",
		".....##....##.....",
		"..#..##....##..#..",
		".##.##......##.##.",
		".####........####.",
		".##............##.",
		"..##..........##..",
		"..##############..",
		"..##############..",
	],
	"mountain": [
		"..........##..........",
		".........####.........",
		"........##..##........",
		".......##....##.......",
		"......##......##......",
		"....####.......##.....",
		"...##..##.......##....",
		"..##....##.......##...",
		".##......##.......##..",
		"######################",
	],
	"jackal": [
		"....##....##......",
		"....###..###......",
		"....########......",
		"...##..##..##.....",
		"...##########.....",
		"....##########....",
		".....#####..###...",
		".....####.........",
		"....######........",
		"...########.......",
		"..##......##......",
		"..##......##......",
	],
	"crook": [
		".####........####.",
		"##..##......##..##",
		"##...##....##...##",
		"......##..##......",
		".......####.......",
		"........##........",
		".......####.......",
		"......##..##......",
		".....##....##.....",
		"....##......##....",
		"...##........##...",
		"..##..........##..",
	],
	"moon": [
		".......######.....",
		"....###......#....",
		"..###.............",
		".###..............",
		"###...............",
		"###...............",
		"###...............",
		".###..............",
		"..###.............",
		"....###......#....",
		".......######.....",
	],
	"lioness": [
		"....##......##....",
		"...####....####...",
		"..##############..",
		".##..##....##..##.",
		".##............##.",
		".##...#....#...##.",
		"..##....##....##..",
		"...##..####..##...",
		"....##......##....",
		".....########.....",
	],
	"cat": [
		"..##........##....",
		"..###......###....",
		"..####....####....",
		"..############....",
		"..##..####..##....",
		"..############....",
		"...####..####.....",
		"....########......",
		".....######.......",
		"....##....##......",
		"...##......##.....",
	],
	"bolt": [
		"........######....",
		".......##.........",
		"......##..........",
		".....##...........",
		"....##########....",
		"...........##.....",
		"..........##......",
		".........##.......",
		"........##........",
		".......##.........",
		"......##..........",
	],
	"feathers": [
		"...####....####...",
		"..##..##..##..##..",
		".##....####....##.",
		".##..#.####.#..##.",
		".##....####....##.",
		".##..#.####.#..##.",
		"..##...####...##..",
		"..##...####...##..",
		"...##..####..##...",
		"....##########....",
		"......######......",
	],
	"sun": [
		"........##........",
		"..#.....##.....#..",
		"...#..######..#...",
		"....##......##....",
		"###.#..####..#.###",
		"....#..####..#....",
		"....##......##....",
		"...#..######..#...",
		"..#.....##.....#..",
		"........##........",
	],
	"amun_ra": [
		"........##........",
		"......######......",
		"...###..##..###...",
		".##...######...##.",
		"#....##.##.##....#",
		"#....########....#",
		"#....##.##.##....#",
		".##...######...##.",
		"...###......###...",
		"......######......",
		"........##........",
	],
}

# 20 Simplified Mayan 16x16 + Hunab Ku glyphs (rendered with #351C3C outline + hatched fill!)
const MAYAN_GLYPHS := {
	"t_wind": [
		"................",
		"..############..",
		"..############..",
		"..############..",
		"..############..",
		".....######.....",
		".....######.....",
		".....######.....",
		".....######.....",
		".....######.....",
		".....######.....",
		".....######.....",
		".....######.....",
		"................",
	],
	"lily": [
		".......##.......",
		"......####......",
		"..##..####..##..",
		".####.####.####.",
		".##############.",
		"..############..",
		"...##########...",
		"....########....",
		".....######.....",
		"....########....",
		"...##......##...",
		"................",
	],
	"crescent": [
		".....######.....",
		"...########.....",
		"..######...##...",
		".######....##...",
		".#####..........",
		".#####..........",
		".######.........",
		"..######........",
		"...########.....",
		".....######.....",
		"................",
	],
	"seed": [
		"......####......",
		".....######.....",
		"....########....",
		"...##########...",
		"...##########...",
		"...##########...",
		"....########....",
		"....########....",
		".....######.....",
		"......####......",
		".......##.......",
	],
	"serpent": [
		"...##########...",
		"..############..",
		"..####....####..",
		"..####..........",
		"...##########...",
		"....##########..",
		"..........####..",
		"..####....####..",
		"..############..",
		"...##########...",
		"................",
	],
	"skull": [
		"....########....",
		"...##########...",
		"..############..",
		"..###..##..###..",
		"..###..##..###..",
		"..############..",
		"...##########...",
		"....##.##.##....",
		"....##.##.##....",
		"....########....",
		"................",
	],
	"antler": [
		".##..........##.",
		".###..#..#..###.",
		"..#####..#####..",
		"...####..####...",
		"....########....",
		".....######.....",
		".....######.....",
		".....######.....",
		".....######.....",
		"................",
	],
	"star4": [
		".......##.......",
		"......####......",
		"..##..####..##..",
		"..##.######.##..",
		"....########....",
		".##############.",
		".##############.",
		"....########....",
		"..##.######.##..",
		"..##..####..##..",
		"......####......",
		".......##.......",
	],
	"drop": [
		".......##.......",
		"......####......",
		".....######.....",
		"....########....",
		"...##########...",
		"..############..",
		"..############..",
		"..############..",
		"...##########...",
		"....########....",
		".....######.....",
	],
	"paw": [
		"..###......###..",
		"..###..##..###..",
		".......##.......",
		"....########....",
		"...##########...",
		"..############..",
		"..############..",
		"...##########...",
		"....###..###....",
		"................",
	],
	"spiral": [
		"..############..",
		".##############.",
		".###........###.",
		".###..####..###.",
		".###..####..###.",
		".###..##....###.",
		".###..#########.",
		".###...#######..",
		".###............",
		".#############..",
		"..###########...",
	],
	"grass": [
		"..##...##...##..",
		"..###..##..###..",
		"...##..##..##...",
		"...###.##.###...",
		"....########....",
		"....########....",
		".....######.....",
		".....######.....",
		"...##########...",
		"..############..",
	],
	"reeds": [
		"...###....###...",
		"...###....###...",
		"..#####..#####..",
		"...###....###...",
		"...###....###...",
		"..#####..#####..",
		"...###....###...",
		"...###....###...",
		"..#####..#####..",
		"...###....###...",
		"...###....###...",
	],
	"jaguar": [
		".###...###...###",
		"..###...###...##",
		"...###...###...#",
		"....###...###...",
		".....###...###..",
		"..###...###...##",
		"...###...###...#",
		"....###...###...",
		".....###...###..",
		"......###...###.",
	],
	"wing": [
		"..############..",
		".##############.",
		".#############..",
		"..###########...",
		"...#########....",
		"....#######.....",
		".....#####......",
		"....######......",
		"...####.........",
		"..###...........",
	],
	"flame": [
		".......##.......",
		"......####......",
		".....######.....",
		"....########....",
		"...####..####...",
		"..#####..#####..",
		"..############..",
		"...##########...",
		"....########....",
		".....######.....",
	],
	"peak": [
		".......##.......",
		"......####......",
		".....######.....",
		"....########....",
		"...####..####...",
		"..####....####..",
		".#####....#####.",
		"################",
		"################",
		"................",
	],
	"diamond_x": [
		".......##.......",
		"......####......",
		".....######.....",
		"....########....",
		"...##########...",
		"..############..",
		"...##########...",
		"....########....",
		".....######.....",
		"......####......",
		".......##.......",
	],
	"lightning": [
		"......#######...",
		".....######.....",
		"....######......",
		"...##########...",
		"..###########...",
		".......#####....",
		"......#####.....",
		".....#####......",
		"....#####.......",
		"...####.........",
		"..###...........",
	],
	"sun8": [
		"......####......",
		"....########....",
		"...##########...",
		"..############..",
		"..###.####.###..",
		"..############..",
		"..############..",
		"..###.####.###..",
		"...##########...",
		"....########....",
		"......####......",
	],
	"hunab": [
		"....########....",
		"..############..",
		".#####....#####.",
		".####..##..####.",
		"#####.####.#####",
		"#####.####.#####",
		".####..##..####.",
		".#####....#####.",
		"..############..",
		"....########....",
	],
}


static func _set_px(buf: PackedByteArray, x: int, y: int, c: Color) -> void:
	if x < 0 or x >= 64 or y < 0 or y >= 32:
		return
	var o := (y * 64 + x) * 4
	buf[o] = c.r8; buf[o + 1] = c.g8; buf[o + 2] = c.b8; buf[o + 3] = 255


static func _blend_px(buf: PackedByteArray, x: int, y: int, c: Color, t: float) -> void:
	if x < 0 or x >= 64 or y < 0 or y >= 32:
		return
	var o := (y * 64 + x) * 4
	var it := 1.0 - t
	buf[o] = int(buf[o] * it + c.r8 * t)
	buf[o + 1] = int(buf[o + 1] * it + c.g8 * t)
	buf[o + 2] = int(buf[o + 2] * it + c.b8 * t)


# ==============================================================================
# 1. ORANGE — VEDIC SOLAR SYSTEM STAMP (sun_vedic_referece.png + purple outline!)
# ==============================================================================
static func render_vedic_stamp(buf: PackedByteArray, _zid: String, zdef: Dictionary, edition: String, rng: RandomNumberGenerator) -> void:
	var is_rev := (edition == "reverse")
	var bg_lo := Color("#1E2438") if is_rev else Color("#DC762E")
	var bg_hi := Color("#303854") if is_rev else Color("#F2A047")
	var brd_a := Color("#C9A042") if is_rev else Color("#526B30")
	var brd_b := Color("#E5BE5C") if is_rev else Color("#6B7835")
	var purp := Color("#F472B6") if is_rev else Color("#76428A")

	# Warm saffron-orange mottled base with olive-gold 1px frame
	for y in range(32):
		for x in range(64):
			var c: Color
			if x == 0 or y == 0 or x == 63 or y == 31:
				c = brd_a.lerp(brd_b, rng.randf())
			else:
				var cloud := (sin(float(x) * 0.18 + float(y) * 0.25) + cos(float(x) * 0.12 - float(y) * 0.22)) * 0.25 + 0.5
				var t := clampf(cloud * 0.65 + rng.randf() * 0.35, 0.0, 1.0)
				c = bg_lo.lerp(bg_hi, t)
				if x == 1 or y == 1 or x == 62 or y == 30:
					c = c.lerp(brd_b, 0.28)
			_set_px(buf, x, y, c)

	var p_idx: int = int(zdef.get("planet", 0))
	# -1 = Rahu (first 4 planets: 1,2,3,4), -2 = Ketu (last 4 planets: 5,6,7,8), -3 = Bhraman (ALL!)
	var hi_sun := (p_idx == 0 or p_idx == -3)

	# Sun on the left edge (exact yellow disc + warm amber rim matching reference!)
	var sun_cx := -5
	var sun_cy := 16
	var sun_r := 12.5
	var sun_col := Color("#F4B60D")
	var sun_rim := Color("#C27F0F")
	for y in range(2, 30):
		for x in range(1, 10):
			var d := sqrt(float((x - sun_cx) * (x - sun_cx) + (y - sun_cy) * (y - sun_cy)))
			if d <= sun_r:
				if d >= sun_r - 1.3 and hi_sun:
					_set_px(buf, x, y, purp)
				elif d >= sun_r - 2.2:
					_set_px(buf, x, y, sun_rim)
				else:
					_set_px(buf, x, y, sun_col)
			elif hi_sun and d <= sun_r + 1.1:
				_set_px(buf, x, y, purp)

	# 8 Planets lined up horizontally across the stamp (Mercury..Neptune)
	var planets := [
		{"idx": 1, "cx": 11, "cy": 16, "r": 1.6, "c": Color("#B8B2A8"), "ring": false}, # Budha / Mercury
		{"idx": 2, "cx": 15, "cy": 16, "r": 2.1, "c": Color("#A89890"), "ring": false}, # Shukra / Venus
		{"idx": 3, "cx": 20, "cy": 16, "r": 2.2, "c": Color("#5B8FA8"), "ring": false}, # Chandra / Earth-Moon
		{"idx": 4, "cx": 25, "cy": 16, "r": 2.0, "c": Color("#E84E24"), "ring": false}, # Mangala / Mars
		{"idx": 5, "cx": 34, "cy": 16, "r": 4.8, "c": Color("#E8C4A0"), "ring": false}, # Guru / Jupiter
		{"idx": 6, "cx": 44, "cy": 16, "r": 3.2, "c": Color("#DFBF62"), "ring": true},  # Shani / Saturn
		{"idx": 7, "cx": 52, "cy": 16, "r": 2.5, "c": Color("#88D4E8"), "ring": false}, # Grahan / Uranus
		{"idx": 8, "cx": 58, "cy": 16, "r": 2.5, "c": Color("#5C86E8"), "ring": false}, # Shunya / Neptune
	]

	for pl in planets:
		var idx: int = int(pl["idx"])
		var cx: int = int(pl["cx"])
		var cy: int = int(pl["cy"])
		var r: float = float(pl["r"])
		var pc: Color = pl["c"]
		var is_hi := (p_idx == idx) or (p_idx == -3) or (p_idx == -1 and idx >= 1 and idx <= 4) or (p_idx == -2 and idx >= 5 and idx <= 8)
		var alpha := 1.0 if is_hi else 0.72
		if bool(pl["ring"]):
			for t in range(-5, 6):
				_blend_px(buf, cx + t, cy - int(round(float(t) * 0.7)), purp if is_hi else Color("#8F7F72"), 0.85 if is_hi else 0.55)
		var ir := int(ceil(r + 2.0))
		for dy in range(-ir, ir + 1):
			for dx in range(-ir, ir + 1):
				var d := sqrt(float(dx * dx + dy * dy))
				if d <= r:
					var shade := pc.lightened(0.12) if dx < 0 else pc.darkened(0.10)
					_blend_px(buf, cx + dx, cy + dy, shade, alpha)
				elif is_hi and d <= r + 1.15:
					_set_px(buf, cx + dx, cy + dy, purp)


# ==============================================================================
# 2. GREEN — CELTIC OGHAM STAMP (rowan_reference.png!)
# ==============================================================================
static func render_celtic_stamp(buf: PackedByteArray, _zid: String, zdef: Dictionary, edition: String, rng: RandomNumberGenerator) -> void:
	var is_rev := (edition == "reverse")
	var brd_col := Color("#164E32") if is_rev else Color("#99E550")
	var bg_a := Color("#D8F2CE") if is_rev else Color("#2C7457")
	var bg_b := Color("#B8E3AC") if is_rev else Color("#40956A")
	var bg_c := Color("#EBF9E0") if is_rev else Color("#67B560")
	var glyph_col := Color("#1E5936") if is_rev else Color("#005331")
	var glyph_sh := Color("#0D2E1B") if is_rev else Color("#012717")
	var glyph_hi := Color("#40956A") if is_rev else Color("#2C7457")

	for y in range(32):
		for x in range(64):
			if x == 0 or y == 0 or x == 63 or y == 31:
				_set_px(buf, x, y, brd_col)
			else:
				var w := (sin(float(x) * 0.28) + cos(float(y) * 0.34)) * 0.25 + 0.5
				var n := clampf(w * 0.55 + rng.randf() * 0.45, 0.0, 1.0)
				var c := bg_a.lerp(bg_b, n)
				if rng.randf() < 0.22:
					c = c.lerp(bg_c, rng.randf_range(0.25, 0.55))
				_set_px(buf, x, y, c)

	# Authentic bold Ogham glyphs (1..14) with horizontal stemline & crisp pine-bevel strokes!
	var og: int = int(zdef.get("ogham", 2))
	var mask := PackedByteArray()
	mask.resize(64 * 32)
	var set_m := func(px: int, py: int) -> void:
		if px >= 3 and px <= 60 and py >= 3 and py <= 28:
			mask[py * 64 + px] = 1
	var fill_rect := func(x0: int, y0: int, w: int, h: int) -> void:
		for yy in range(y0, y0 + h):
			for xx in range(x0, x0 + w):
				set_m.call(xx, yy)

	# Group 1 (1..5): top stemline with 1..5 hanging vertical bars (matching rowan_reference.png!)
	if og >= 1 and og <= 5:
		fill_rect.call(16, 7, 32, 3)
		var spacing := 6 if og >= 4 else 8
		var total_w := (og - 1) * spacing + 4
		var sx := 32 - int(total_w / 2)
		for k in range(og):
			fill_rect.call(sx + k * spacing, 10, 4, 15)
	# Group 2 (6..10): bottom stemline with 1..5 rising vertical bars
	elif og >= 6 and og <= 10:
		var cnt := og - 5
		fill_rect.call(16, 22, 32, 3)
		var spacing := 6 if cnt >= 4 else 8
		var total_w := (cnt - 1) * spacing + 4
		var sx := 32 - int(total_w / 2)
		for k in range(cnt):
			fill_rect.call(sx + k * spacing, 7, 4, 15)
	# Group 3 (11..13): center stemline with 1..3 diagonal cross-bars
	elif og >= 11 and og <= 13:
		var cnt := og - 10
		fill_rect.call(14, 15, 36, 3)
		var sx := 32 - (cnt - 1) * 6
		for k in range(cnt):
			var cx := sx + k * 12
			for t in range(-8, 9):
				fill_rect.call(cx + int(round(float(t) * 0.45)) - 1, 16 + t, 3, 1)
	else:
		# Banshee Exotic (#14): intricate double-diamond Celtic knot Ogham!
		fill_rect.call(12, 15, 40, 3)
		for t in range(-9, 10):
			var w := 9 - absi(t)
			fill_rect.call(24 - w, 16 + t, 3, 1)
			fill_rect.call(24 + w - 2, 16 + t, 3, 1)
			fill_rect.call(40 - w, 16 + t, 3, 1)
			fill_rect.call(40 + w - 2, 16 + t, 3, 1)

	# Paint deep forest-pine glyph with top highlight & dark shadow bevel!
	for y in range(2, 30):
		for x in range(2, 62):
			if mask[y * 64 + x] == 1:
				var top_open := (mask[(y - 1) * 64 + x] == 0)
				var bot_open := (mask[(y + 1) * 64 + x] == 0) or (mask[y * 64 + (x + 1)] == 0)
				var col := glyph_hi if top_open else (glyph_sh if bot_open else glyph_col)
				_set_px(buf, x, y, col)


# ==============================================================================
# 3. YELLOW — EGYPTIAN PAPYRUS STAMP (horus_reference.png!)
# ==============================================================================
static func render_egyptian_stamp(buf: PackedByteArray, _zid: String, zdef: Dictionary, edition: String, rng: RandomNumberGenerator) -> void:
	var is_rev := (edition == "reverse")
	var brd_col := Color("#D1B464") if is_rev else Color("#907444")
	var pap_hi := Color("#4A3C26") if is_rev else Color("#D4B868")
	var pap_mid := Color("#3B2F1D") if is_rev else Color("#C8A95C")
	var pap_lo := Color("#2B2214") if is_rev else Color("#B5964D")
	var ink_col := Color("#F5E2A6") if is_rev else Color("#695634")

	# Authentic woven papyrus crosshatch + rounded darkened antique vignette corners!
	for y in range(32):
		for x in range(64):
			if x == 0 or y == 0 or x == 63 or y == 31:
				_set_px(buf, x, y, brd_col)
				continue
			var grid_h := (y % 4 == 0)
			var grid_v := (x % 4 == 0)
			var c: Color
			if grid_h and grid_v:
				c = pap_lo
			elif grid_h or grid_v:
				c = pap_mid
			else:
				c = pap_hi.lerp(pap_mid, rng.randf() * 0.35)
			# Subtle vignette near edges & rounded corners matching horus_reference.png
			var ex := mini(x, 63 - x)
			var ey := mini(y, 31 - y)
			if ex + ey <= 4:
				c = c.lerp(brd_col, 0.55)
			elif ex == 1 or ey == 1:
				c = c.lerp(brd_col, 0.25)
			_set_px(buf, x, y, c)

	var gkey := str(zdef.get("egypt", "eye"))
	var grid: Array = EGYPT_GLYPHS.get(gkey, EGYPT_GLYPHS["eye"])
	var gh := grid.size()
	var gw := (grid[0] as String).length()
	var ox := int((64 - gw) / 2)
	var oy := int((32 - gh) / 2)
	for gy in range(gh):
		var row: String = grid[gy]
		for gx in range(mini(gw, row.length())):
			if row.unicode_at(gx) == 35:
				_set_px(buf, ox + gx, oy + gy, ink_col)


# ==============================================================================
# 4. PURPLE — MAYAN AMETHYST STAMP (ik_reference.png!)
# ==============================================================================
static func render_mayan_stamp(buf: PackedByteArray, _zid: String, zdef: Dictionary, edition: String, rng: RandomNumberGenerator) -> void:
	var is_rev := (edition == "reverse")
	var brd_col := Color("#D8B4FE") if is_rev else Color("#351C3C")
	var bg_lo := Color("#EDE0F7") if is_rev else Color("#582E6B")
	var bg_hi := Color("#D5B8EC") if is_rev else Color("#8B4C99")
	var fleck_gold := Color("#7C4A22") if is_rev else Color("#B87C45")
	var hatch_a := Color("#B88CD8") if is_rev else Color("#824984")
	var hatch_b := Color("#9162B5") if is_rev else Color("#4F2C59")

	for y in range(32):
		for x in range(64):
			if x == 0 or y == 0 or x == 63 or y == 31:
				_set_px(buf, x, y, brd_col)
			else:
				var c := bg_lo.lerp(bg_hi, rng.randf())
				if rng.randf() < 0.14:
					c = c.lerp(fleck_gold, rng.randf_range(0.35, 0.72))
				elif rng.randf() < 0.16:
					c = c.lerp(brd_col, 0.30)
				_set_px(buf, x, y, c)

	var mkey := str(zdef.get("mayan", "t_wind"))
	var grid: Array = MAYAN_GLYPHS.get(mkey, MAYAN_GLYPHS["t_wind"])
	var gh := grid.size()
	var gw := (grid[0] as String).length()
	var ox := int((64 - gw) / 2)
	var oy := int((32 - gh) / 2)

	# 1px dark plum outline around every filled pixel + diagonal-hatched interior (exact ik_reference.png!)
	for gy in range(gh):
		var row: String = grid[gy]
		for gx in range(mini(gw, row.length())):
			if row.unicode_at(gx) == 35:
				var px := ox + gx
				var py := oy + gy
				for dy in range(-1, 2):
					for dx in range(-1, 2):
						if dx == 0 and dy == 0: continue
						_set_px(buf, px + dx, py + dy, brd_col)
	for gy in range(gh):
		var row: String = grid[gy]
		for gx in range(mini(gw, row.length())):
			if row.unicode_at(gx) == 35:
				var px := ox + gx
				var py := oy + gy
				var col := hatch_b if ((px + py) % 3 == 0) else hatch_a
				_set_px(buf, px, py, col)
