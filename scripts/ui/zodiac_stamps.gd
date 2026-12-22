class_name ZodiacStamps
extends RefCounted

# ==============================================================================
# BOXCARS — 64x32 Handcrafted Celestial & Lacquer Zodiac Stamp Pixel Art
# Built directly from the user's aries.ase & goat.ase references:
# - WESTERN (64x32): Mottled midnight sapphire sky, frosted border, exact gold
#   '+' real constellation stars, bold off-white astrological glyph, corner dates!
# - CHINESE (64x32): Mottled crimson-plum lacquer, textured antique gold border,
#   bold gold traditional Chinese kanji, crisp gold corner numerals (wheel-free)!
# - EDITIONS: Visual border & palette stamps for all 8 Zodiac Editions!
# ==============================================================================

static var _cache: Dictionary = {}

# Tiny 3x5 pixel numerals + '/' for astronomical date stamps & corner numbers
const MINI_DIGITS := {
	"0": ["###", "#.#", "#.#", "#.#", "###"],
	"1": [".#.", "##.", ".#.", ".#.", "###"],
	"2": ["###", "..#", "###", "#..", "###"],
	"3": ["###", "..#", "###", "..#", "###"],
	"4": ["#.#", "#.#", "###", "..#", "..#"],
	"5": ["###", "#..", "###", "..#", "###"],
	"6": ["###", "#..", "###", "#.#", "###"],
	"7": ["###", "..#", "..#", "..#", "..#"],
	"8": ["###", "#.#", "###", "#.#", "###"],
	"9": ["###", "#.#", "###", "..#", "###"],
	"/": ["..#", "..#", ".#.", "#..", "#.."],
	"I": ["###", ".#.", ".#.", ".#.", "###"],
	"N": ["#.#", "###", "###", "#.#", "#.#"],
	"F": ["###", "#..", "##.", "#..", "#.."],
}

# Real Astronomical Constellation Primary Gold '+' Star Coordinates on 64x32!
const CONSTELLATIONS := {
	"aries":       [Vector2i(7, 8), Vector2i(27, 7), Vector2i(50, 11), Vector2i(52, 24)],
	"taurus":      [Vector2i(10, 8), Vector2i(18, 13), Vector2i(25, 16), Vector2i(20, 21), Vector2i(12, 24), Vector2i(46, 8), Vector2i(53, 14)],
	"gemini":      [Vector2i(15, 7), Vector2i(46, 7), Vector2i(13, 16), Vector2i(18, 24), Vector2i(44, 16), Vector2i(49, 24)],
	"cancer":      [Vector2i(31, 6), Vector2i(31, 15), Vector2i(16, 23), Vector2i(48, 22)],
	"leo":         [Vector2i(11, 9), Vector2i(17, 6), Vector2i(15, 13), Vector2i(11, 17), Vector2i(17, 23), Vector2i(41, 14), Vector2i(53, 19)],
	"virgo":       [Vector2i(10, 12), Vector2i(20, 8), Vector2i(28, 15), Vector2i(18, 23), Vector2i(42, 13), Vector2i(53, 21)],
	"libra":       [Vector2i(32, 6), Vector2i(14, 14), Vector2i(50, 14), Vector2i(21, 24), Vector2i(43, 24)],
	"scorpio":     [Vector2i(52, 7), Vector2i(54, 13), Vector2i(50, 19), Vector2i(40, 14), Vector2i(25, 19), Vector2i(15, 24), Vector2i(10, 20), Vector2i(14, 16)],
	"sagittarius": [Vector2i(11, 14), Vector2i(19, 10), Vector2i(23, 22), Vector2i(36, 7), Vector2i(43, 14), Vector2i(40, 23), Vector2i(52, 16), Vector2i(50, 23)],
	"capricorn":   [Vector2i(10, 9), Vector2i(53, 9), Vector2i(46, 19), Vector2i(32, 25), Vector2i(18, 19)],
	"aquarius":    [Vector2i(13, 10), Vector2i(23, 8), Vector2i(28, 13), Vector2i(39, 11), Vector2i(49, 15), Vector2i(44, 22), Vector2i(53, 25)],
	"pisces":      [Vector2i(11, 14), Vector2i(17, 10), Vector2i(21, 16), Vector2i(15, 19), Vector2i(35, 18), Vector2i(49, 23), Vector2i(48, 12), Vector2i(45, 7)],
	"ophiuchus":   [Vector2i(32, 6), Vector2i(20, 12), Vector2i(44, 12), Vector2i(14, 21), Vector2i(26, 24), Vector2i(38, 24), Vector2i(50, 21)],
	"orion":       [Vector2i(14, 7), Vector2i(49, 8), Vector2i(26, 16), Vector2i(32, 15), Vector2i(38, 14), Vector2i(17, 25), Vector2i(49, 24)],
}

# Crisp Bold Western Astrological Glyphs (centered 20x18 pixel art matching aries.ase!)
const WESTERN_GLYPHS := {
	"aries": [
		"..####........####..",
		".######......######.",
		"###..###....###..###",
		"##....###..###....##",
		"##.....######.....##",
		"###.....####.....###",
		".###....####....###.",
		"..##....####....##..",
		"........####........",
		"........####........",
		".........##.........",
		".........##.........",
		".........##.........",
		".........##.........",
		".........##.........",
		".........##.........",
		".........##.........",
		".........##.........",
	],
	"taurus": [
		"##................##",
		"###..............###",
		".###............###.",
		"..####........####..",
		"....############....",
		".....###....###.....",
		"....###......###....",
		"...##..........##...",
		"...##..........##...",
		"...##..........##...",
		"...##..........##...",
		"...##..........##...",
		"....###......###....",
		".....####..####.....",
		".......######.......",
	],
	"gemini": [
		"##................##",
		".##################.",
		"...##############...",
		".....##......##.....",
		".....##......##.....",
		".....##......##.....",
		".....##......##.....",
		".....##......##.....",
		".....##......##.....",
		".....##......##.....",
		".....##......##.....",
		".....##......##.....",
		".....##......##.....",
		"...##############...",
		".##################.",
		"##................##",
	],
	"cancer": [
		"......##########....",
		"...##############...",
		"..###..........###..",
		".##..####........##.",
		".##.##..##..........",
		".##.##..##..........",
		".##..####........##.",
		"..###...........###.",
		".......####....###..",
		"......##..##..###...",
		"......##..##..##....",
		"..###..####..##.....",
		"...###########......",
		"....#########.......",
	],
	"leo": [
		".......######.......",
		".....##########.....",
		"....###......###....",
		"...##..........##...",
		"...##..........##...",
		"....##........##....",
		"..#####......###....",
		".##...##....###.....",
		"##.....##..###......",
		"##.....##..##.......",
		".##...##...##....##.",
		"..#####....###..###.",
		"............######..",
		".............####...",
	],
	"virgo": [
		"####...####...####..",
		"..###.###.##.###.##.",
		"..##..##..##..##..##",
		"..##..##..##..##..##",
		"..##..##..##..##..##",
		"..##..##..##..##..##",
		"..##..##..##..##..##",
		"..##..##..##..##.##.",
		"..##..##..##..####..",
		"..##..##..##..##.##.",
		"..##..##..##.##...##",
		".............##...##",
		"............###..##.",
		"...........##..###..",
	],
	"libra": [
		".......######.......",
		".....##########.....",
		"....###......###....",
		"...##..........##...",
		"...##..........##...",
		"....##........##....",
		"#####..........#####",
		"######........######",
		"....................",
		"....................",
		"####################",
		"####################",
	],
	"scorpio": [
		"###..####..####.........",
		"..####..####..##........",
		"..##....##....##........",
		"..##....##....##........",
		"..##....##....##........",
		"..##....##....##........",
		"..##....##....##....####",
		"..##....##....##.....###",
		"..##....##....##....####",
		"..##....##....##...##.##",
		"..##....##....##..##....",
		"..............#####.....",
		"...............###......",
	],
	"sagittarius": [
		"............########",
		"............########",
		"..............######",
		".............###..##",
		"............###...##",
		"...........###....##",
		"....##....###.......",
		".....##..###........",
		"......#####.........",
		".......###..........",
		"......#####.........",
		".....###..##........",
		"....###....##.......",
		"...###..............",
		"..###...............",
	],
	"capricorn": [
		"###.....####........",
		"..###..######.......",
		"...##.##...###......",
		"...####.....##......",
		"....##......##......",
		"....##......##......",
		"....##......##..####",
		"....##......##.##.##",
		"....##.......###..##",
		".............##...##",
		"............###..##.",
		"...........##..###..",
		".........####.......",
		"........###.........",
	],
	"aquarius": [
		"..###....###....###.",
		".#####..#####..#####",
		"##...####...####...#",
		"#.....##.....##.....",
		"....................",
		"....................",
		"..###....###....###.",
		".#####..#####..#####",
		"##...####...####...#",
		"#.....##.....##.....",
	],
	"pisces": [
		".###............###.",
		"..###..........###..",
		"...###........###...",
		"....##........##....",
		"....##........##....",
		"####################",
		"####################",
		"....##........##....",
		"....##........##....",
		"...###........###...",
		"..###..........###..",
		".###............###.",
	],
	"orion": [
		".......######.......",
		"....############....",
		"..###....##....###..",
		".##.....####.....##.",
		"##.....######.....##",
		"##..############..##",
		"##.....######.....##",
		".##.....####.....##.",
		"..###....##....###..",
		"....############....",
		".......######.......",
	],
}

# Authentic Bold Traditional Chinese Kanji Glyphs (18x20 pixel calligraphy, Goat matches goat.ase!)
const CHINESE_KANJI := {
	# 羊 (Goat — directly inspired by user's goat.ase!)
	"goat": [
		"...###......###...",
		"....###....###....",
		".....##....##.....",
		".................. ",
		".################.",
		"..##############..",
		"........##........",
		"..##############..",
		"...############...",
		"........##........",
		"........##........",
		"##################",
		".################.",
		"........##........",
		"........##........",
		"........##........",
		"........##........",
		"........##........",
		"........##........",
	],
	# 鼠 (Rat)
	"rat": [
		"..####......####..",
		".##..##....##..##.",
		".######....######.",
		".##............##.",
		".######....######.",
		".##............##.",
		"..##############..",
		"..##...##...##....",
		"..##...##...##....",
		"..##.#.##.#.##..#.",
		"..##.#.##.#.##.##.",
		"..##...##...####..",
		"..####.##....###..",
		"..##...####...###.",
		"..............###.",
	],
	# 牛 (Ox)
	"ox": [
		"........##........",
		"...##...##........",
		"...##...##........",
		"..##############..",
		"..##....##........",
		".##.....##........",
		"........##........",
		"##################",
		"##################",
		"........##........",
		"........##........",
		"........##........",
		"........##........",
		"........##........",
		"........##........",
	],
	# 虎 (Tiger)
	"tiger": [
		".......##.........",
		".......########...",
		".......##.........",
		"..##############..",
		"..##..........##..",
		"..##..#########...",
		"..##..##..........",
		"..##..##########..",
		"..##..##......##..",
		"..##..##......##..",
		"..##...##....###..",
		".##....##....##...",
		".##...##.....##.#.",
		"##...##.......###.",
		".................. ",
	],
	# 兔 (Rabbit)
	"rabbit": [
		".....####.........",
		"....##..#####.....",
		"...##......##.....",
		"..###########.....",
		"..##...##..##.....",
		"..##...##..##.....",
		"..###########.....",
		"......##..##......",
		".....##...##..##..",
		"....##....##..##..",
		"...##.....##..##..",
		"..##......##..##..",
		".##........#####..",
		".................. ",
	],
	# 龍 (Dragon)
	"dragon": [
		"...##......##.....",
		".######....#####..",
		"..#..#.....##.....",
		"########...#####..",
		"...........##.....",
		".######....#####..",
		".##..##....##.....",
		".######....##.###.",
		".##..##....##.....",
		".######....##.###.",
		".##..##....##.....",
		".##..##....##.###.",
		".##..##....##.....",
		".##.###....######.",
	],
	# 蛇 (Snake)
	"snake": [
		"..##.......##.....",
		"..##.....#######..",
		"######..##.....##.",
		"#.##.#..##.##..##.",
		"######.....##.....",
		"..##.......##.....",
		"..##.......##.##..",
		"..##.......####...",
		"..##.......##.....",
		"..##.#.....##.....",
		"######.....##..##.",
		".....#.....######.",
	],
	# 馬 (Horse)
	"horse": [
		"..#############...",
		"..##....##........",
		"..############....",
		"..##....##........",
		"..############....",
		"..##....##........",
		"..##############..",
		"..............##..",
		"..............##..",
		".##..##..##...##..",
		"##...##..##..###..",
		"..............##..",
		"............###...",
	],
	# 猴 (Monkey)
	"monkey": [
		"..##..##..######..",
		".##...##......##..",
		"###..##########...",
		".##..##...##......",
		".##..##..#######..",
		".##..##.....##....",
		".##..##..#######..",
		".##..##....###....",
		".##..##...##.##...",
		".##..##..##...##..",
		".##..##.##.....##.",
		".##..###........#.",
	],
	# 雞 (Rooster)
	"rooster": [
		".#####....##......",
		".#.#.#...########.",
		".#####...##..##...",
		"...#.....#######..",
		".#####...##..##...",
		"..###....#######..",
		"...#.....##..##...",
		".#####...########.",
		"..###........##...",
		".#...#..##.#.##...",
		"#.....###.#.###...",
	],
	# 狗 (Dog)
	"dog": [
		"...##......##.....",
		"..##......##......",
		".####....#######..",
		"..###...##....##..",
		"..##....##....##..",
		".###....####..##..",
		"##.##...#..#..##..",
		"...##...####..##..",
		"...##.........##..",
		"..###........###..",
		"..##........###...",
	],
	# 豬 (Pig)
	"pig": [
		"..##......##......",
		".###...#######....",
		".#####....##......",
		"..##..##########..",
		".###......##..##..",
		"##.##....##..##...",
		"...##...######....",
		"...##...##..##....",
		"...##...######....",
		"..###...##..##....",
		"..##....######....",
	],
}


static func _set_px(buf: PackedByteArray, x: int, y: int, r: int, g: int, b: int, a: int = 255) -> void:
	var o := (y * 64 + x) * 4
	buf[o] = r
	buf[o + 1] = g
	buf[o + 2] = b
	buf[o + 3] = a


static func _blend_px(buf: PackedByteArray, x: int, y: int, r: int, g: int, b: int, t: float) -> void:
	var o := (y * 64 + x) * 4
	var it := 1.0 - t
	buf[o] = int(buf[o] * it + r * t)
	buf[o + 1] = int(buf[o + 1] * it + g * t)
	buf[o + 2] = int(buf[o + 2] * it + b * t)


static func get_stamp_texture(zodiac_id: String, edition: String = "") -> ImageTexture:
	var key := "zstamp_%s_%s" % [zodiac_id, edition]
	if _cache.has(key):
		return _cache[key]

	var zdef := GameData.get_zodiac(zodiac_id)
	var cat: String = str(zdef.get("category", "WESTERN"))
	var buf := PackedByteArray()
	buf.resize(64 * 32 * 4)

	var rng := RandomNumberGenerator.new()
	rng.seed = hash("ZSTAMP_TEX::" + zodiac_id + "::" + edition)

	match cat:
		"CHINESE":
			_render_chinese_stamp(buf, zodiac_id, zdef, edition, rng)
		"VEDIC":
			ZodiacStampsWorld.render_vedic_stamp(buf, zodiac_id, zdef, edition, rng)
		"CELTIC":
			ZodiacStampsWorld.render_celtic_stamp(buf, zodiac_id, zdef, edition, rng)
		"EGYPTIAN":
			ZodiacStampsWorld.render_egyptian_stamp(buf, zodiac_id, zdef, edition, rng)
		"MAYAN":
			ZodiacStampsWorld.render_mayan_stamp(buf, zodiac_id, zdef, edition, rng)
		_:
			_render_western_stamp(buf, zodiac_id, zdef, edition, rng)

	if str(zdef.get("rarity", "")) == "EXOTIC":
		_apply_exotic_metallic_foil(buf)
	_apply_edition_border(buf, edition, rng)

	var img := Image.create_from_data(64, 32, false, Image.FORMAT_RGBA8, buf)
	var tex := ImageTexture.create_from_image(img)
	_cache[key] = tex
	return tex


static func _render_western_stamp(buf: PackedByteArray, zid: String, zdef: Dictionary, edition: String, rng: RandomNumberGenerator) -> void:
	var is_rev := (edition == "reverse")
	var is_orion := (zid == "orion" or zid == "ophiuchus")
	var bg_deep := Color("#E8DCC4") if is_rev else (Color("#090924") if is_orion else Color("#091660"))
	var bg_mid := Color("#D8C7A6") if is_rev else (Color("#15144A") if is_orion else Color("#12267A"))
	var bg_mist := Color("#F7F0E0") if is_rev else (Color("#273A7A") if is_orion else Color("#28439E"))
	var border_col := Color("#2B233D") if is_rev else Color("#A9B9DF")
	var glyph_col := Color("#121B4D") if is_rev else Color("#F5F2E6")
	var star_col := Color("#9A5B0A") if is_rev else Color("#E5B339")

	var dr := bg_deep.r * 255.0; var dg := bg_deep.g * 255.0; var db := bg_deep.b * 255.0
	var mr := bg_mid.r * 255.0 - dr; var mg := bg_mid.g * 255.0 - dg; var mb := bg_mid.b * 255.0 - db
	var sr := bg_mist.r * 255.0; var sg := bg_mist.g * 255.0; var sb := bg_mist.b * 255.0
	var br := border_col.r * 255.0; var bgc := border_col.g * 255.0; var bb := border_col.b * 255.0

	var o := 0
	for y in range(32):
		var ey := y if y < 16 else 31 - y
		for x in range(64):
			var n := rng.randf() * 0.85
			var r := dr + mr * n
			var g := dg + mg * n
			var b := db + mb * n
			if rng.randf() < 0.16:
				var mt := rng.randf_range(0.18, 0.45)
				r += (sr - r) * mt; g += (sg - g) * mt; b += (sb - b) * mt
			var ex := x if x < 32 else 63 - x
			var edge_d := ex if ex < ey else ey
			if edge_d == 0:
				var bt := rng.randf_range(0.55, 0.85)
				r += (br - r) * bt; g += (bgc - g) * bt; b += (bb - b) * bt
			elif edge_d == 1:
				var bt := rng.randf_range(0.18, 0.40)
				r += (br - r) * bt; g += (bgc - g) * bt; b += (bb - b) * bt
			buf[o] = int(r); buf[o + 1] = int(g); buf[o + 2] = int(b); buf[o + 3] = 255
			o += 4

	var fleck := Color("#C9D6F2") if not is_rev else Color("#6E6250")
	var fr := fleck.r8; var fg := fleck.g8; var fb := fleck.b8
	for _i in range(28):
		_blend_px(buf, rng.randi_range(3, 60), rng.randi_range(3, 28), fr, fg, fb, 0.32)

	var stars: Array = CONSTELLATIONS.get(zid, CONSTELLATIONS["aries"])
	for st in stars:
		var p: Vector2i = st
		_draw_gold_star(buf, p.x, p.y, star_col)

	var grid: Array = WESTERN_GLYPHS.get(zid, WESTERN_GLYPHS["orion"] if zid == "ophiuchus" else WESTERN_GLYPHS["aries"])
	_draw_centered_glyph(buf, grid, glyph_col, Color("#050C33", 0.55) if not is_rev else Color("#FFFDF5", 0.45))

	var tl: String = str(zdef.get("tl", "20/3"))
	var br_txt: String = str(zdef.get("br", "20/4"))
	_draw_mini_text(buf, tl, 3, 2, glyph_col, Color("#060D38"))
	var br_w := br_txt.length() * 4 - 1
	_draw_mini_text(buf, br_txt, 61 - br_w, 25, glyph_col, Color("#060D38"))


static func _render_chinese_stamp(buf: PackedByteArray, zid: String, zdef: Dictionary, edition: String, rng: RandomNumberGenerator) -> void:
	var is_rev := (edition == "reverse")
	var bg_deep := Color("#E9D7B8") if is_rev else Color("#470B18")
	var bg_mid := Color("#D6BA92") if is_rev else Color("#6E1320")
	var bg_plum := Color("#B89872") if is_rev else Color("#4C1538")
	var brd_gold := Color("#4C121D") if is_rev else Color("#BA842A")
	var brd_hi := Color("#6E1D2D") if is_rev else Color("#D9A83E")
	var kanji_col := Color("#470B18") if is_rev else Color("#E4B63B")

	var dr := bg_deep.r * 255.0; var dg := bg_deep.g * 255.0; var db := bg_deep.b * 255.0
	var mr := bg_mid.r * 255.0 - dr; var mg := bg_mid.g * 255.0 - dg; var mb := bg_mid.b * 255.0 - db
	var pr := bg_plum.r * 255.0; var pg := bg_plum.g * 255.0; var pb := bg_plum.b * 255.0
	var gr := brd_gold.r * 255.0; var gg := brd_gold.g * 255.0; var gb := brd_gold.b * 255.0
	var hr := brd_hi.r * 255.0 - gr; var hg := brd_hi.g * 255.0 - gg; var hb := brd_hi.b * 255.0 - gb

	var o := 0
	for y in range(32):
		var ey := y if y < 16 else 31 - y
		for x in range(64):
			var n := rng.randf()
			var r := dr + mr * n; var g := dg + mg * n; var b := db + mb * n
			if rng.randf() < 0.25:
				var pt := rng.randf_range(0.25, 0.55)
				r += (pr - r) * pt; g += (pg - g) * pt; b += (pb - b) * pt
			var ex := x if x < 32 else 63 - x
			var edge_d := ex if ex < ey else ey
			if edge_d == 0:
				var ht := rng.randf_range(0.2, 0.85)
				r = gr + hr * ht; g = gg + hg * ht; b = gb + hb * ht
			elif edge_d == 1:
				var gt := rng.randf_range(0.45, 0.80)
				r += (gr - r) * gt; g += (gg - g) * gt; b += (gb - b) * gt
			buf[o] = int(r); buf[o + 1] = int(g); buf[o + 2] = int(b); buf[o + 3] = 255
			o += 4

	var fallback_k := "dragon" if zid == "azure_dragon" else ("tiger" if zid == "white_tiger" else ("rooster" if zid == "vermilion_bird" else ("snake" if zid == "black_tortoise" else "goat")))
	var grid: Array = CHINESE_KANJI.get(zid, CHINESE_KANJI[fallback_k])
	_draw_centered_glyph(buf, grid, kanji_col, Color("#2A050C", 0.55) if not is_rev else Color("#FAF0D7", 0.4))

	var bl: String = str(zdef.get("bl", "7"))
	var tr: String = str(zdef.get("tr", "2"))
	_draw_mini_text(buf, bl, 3, 25, kanji_col, Color("#2A050C"))
	var tr_w := tr.length() * 4 - 1
	_draw_mini_text(buf, tr, 61 - tr_w, 2, kanji_col, Color("#2A050C"))


static func _draw_gold_star(buf: PackedByteArray, cx: int, cy: int, col: Color) -> void:
	var halo := col.darkened(0.45)
	var hi := col.lightened(0.25)
	var cr := col.r8; var cg := col.g8; var cb := col.b8
	var hr := hi.r8; var hg := hi.g8; var hb := hi.b8
	var lr := halo.r8; var lg := halo.g8; var lb := halo.b8
	for dy in range(-2, 3):
		var py := cy + dy
		if py < 2 or py > 29: continue
		var ady := absi(dy)
		for dx in range(-2, 3):
			var px := cx + dx
			if px < 2 or px > 61: continue
			var d := absi(dx) + ady
			if d == 0:
				_set_px(buf, px, py, hr, hg, hb)
			elif d == 1:
				_set_px(buf, px, py, cr, cg, cb)
			elif d == 2:
				_blend_px(buf, px, py, lr, lg, lb, 0.42)


static func _draw_centered_glyph(buf: PackedByteArray, grid: Array, col: Color, shadow: Color) -> void:
	var gh := grid.size()
	var gw := (grid[0] as String).strip_edges(false, true).length()
	var ox := int((64 - gw) / 2)
	var oy := int((32 - gh) / 2)
	var sr := shadow.r8; var sg := shadow.g8; var sb := shadow.b8; var sa := shadow.a
	var cr := col.r8; var cg := col.g8; var cb := col.b8
	for gy in range(gh):
		var row: String = grid[gy]
		var lim := mini(gw, row.length())
		var py := oy + gy
		for gx in range(lim):
			if row.unicode_at(gx) == 35: # '#'
				var px := ox + gx
				if px + 1 < 63 and py + 1 < 31:
					_blend_px(buf, px + 1, py + 1, sr, sg, sb, sa)
	for gy in range(gh):
		var row: String = grid[gy]
		var lim := mini(gw, row.length())
		var py := oy + gy
		if py < 1 or py >= 31: continue
		for gx in range(lim):
			if row.unicode_at(gx) == 35:
				var px := ox + gx
				if px >= 1 and px < 63:
					_set_px(buf, px, py, cr, cg, cb)


static func _draw_mini_text(buf: PackedByteArray, txt: String, sx: int, sy: int, col: Color, shadow: Color) -> void:
	var cx := sx
	var cr := col.r8; var cg := col.g8; var cb := col.b8
	var sr := shadow.r8; var sg := shadow.g8; var sb := shadow.b8
	for i in range(txt.length()):
		var ch := txt[i]
		var g: Array = MINI_DIGITS.get(ch, MINI_DIGITS["0"])
		for gy in range(5):
			var row: String = g[gy]
			for gx in range(3):
				if row.unicode_at(gx) == 35:
					if cx + gx + 1 < 63 and sy + gy + 1 < 31:
						_set_px(buf, cx + gx + 1, sy + gy + 1, sr, sg, sb)
					if cx + gx >= 1 and cx + gx < 63 and sy + gy >= 1 and sy + gy < 31:
						_set_px(buf, cx + gx, sy + gy, cr, cg, cb)
		cx += 4


static func _apply_exotic_metallic_foil(buf: PackedByteArray) -> void:
	# Polished liquid-chrome & champagne-gold metallic foil rim + subtle diagonal specular sheen!
	var chrome_hi := Color("#FFFFFF")
	var platinum := Color("#E2E8F0")
	var gold_foil := Color("#FDE68A")
	var rose_foil := Color("#FBCFE8")
	for y in range(32):
		var ey := y if y < 16 else 31 - y
		for x in range(64):
			var ex := x if x < 32 else 63 - x
			var edge := ex if ex < ey else ey
			var diag := float(x) * 0.72 + float(y) * 1.15
			if edge == 0:
				var band := fmod(diag, 18.0) / 18.0
				var rc := chrome_hi if band < 0.22 else (gold_foil if band < 0.56 else (platinum if band < 0.82 else rose_foil))
				_set_px(buf, x, y, rc.r8, rc.g8, rc.b8)
			elif edge == 1:
				var shine := 0.45 + 0.35 * sin(diag * 0.45)
				var ic := chrome_hi if ((x + y) % 5 == 0) else platinum
				_blend_px(buf, x, y, ic.r8, ic.g8, ic.b8, shine)
			else:
				# Crisp metallic foil diagonal specular glints baked softly over the stamp
				var s1 := absf(fmod(diag + 4.0, 26.0) - 13.0)
				if s1 < 1.35:
					_blend_px(buf, x, y, 255, 252, 238, 0.22)
				elif s1 < 2.8:
					_blend_px(buf, x, y, 226, 236, 255, 0.10)

	# Bright 4-point chrome-gold foil star glints near corners (leaving Si Ling corner digits readable!)
	for sp in [Vector2i(4, 4), Vector2i(59, 27)]:
		_set_px(buf, sp.x, sp.y, 255, 255, 255)
		for d in [Vector2i(-1, 0), Vector2i(1, 0), Vector2i(0, -1), Vector2i(0, 1)]:
			_blend_px(buf, sp.x + d.x, sp.y + d.y, 253, 230, 138, 0.85)


static func _apply_edition_border(buf: PackedByteArray, edition: String, rng: RandomNumberGenerator) -> void:
	if edition.is_empty():
		return
	var rim_col := Color("#E2A63B")
	match edition:
		"bronze": rim_col = Color("#CD7F32")
		"silver": rim_col = Color("#E2E8F0")
		"prismatic": rim_col = Color("#4FE3FF")
		"rune": rim_col = Color("#38BDF8")
		"reverse": rim_col = Color("#F472B6")
		"gold": rim_col = Color("#FDE047")
		"astral", "eternal": rim_col = Color("#C084FC")
		"shadow": rim_col = Color("#818CF8")

	var rim_hi := rim_col.lightened(0.25)
	var rr := rim_col.r8; var rg := rim_col.g8; var rb := rim_col.b8
	var is_shadow := (edition == "shadow")
	var is_prism := (edition == "prismatic")
	var is_astral := (edition == "astral" or edition == "eternal")
	var has_inner := (edition == "gold" or is_astral or edition == "rune" or is_shadow)

	for y in range(32):
		var ey := y if y < 16 else 31 - y
		for x in range(64):
			var ex := x if x < 32 else 63 - x
			var edge := ex if ex < ey else ey
			if is_shadow and edge >= 2:
				_blend_px(buf, x, y, 26, 16, 48, 0.35)
			elif edge == 0:
				if is_prism:
					var c := Color.from_hsv(fmod(float(x + y) / 36.0, 1.0), 0.78, 1.0)
					_set_px(buf, x, y, c.r8, c.g8, c.b8)
				elif is_astral:
					if (x + y) % 2 == 0:
						_set_px(buf, x, y, 250, 217, 135)
					else:
						_set_px(buf, x, y, rr, rg, rb)
				else:
					var t := rng.randf() * 0.5
					var c := rim_col.lerp(rim_hi, t)
					_set_px(buf, x, y, c.r8, c.g8, c.b8)
			elif edge == 1 and has_inner:
				_blend_px(buf, x, y, rr, rg, rb, 0.55)
