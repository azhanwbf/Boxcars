class_name PixelSprites
extends RefCounted

# ==============================================================================
# HOUSE ODDS — Handcrafted Pixel-Art Sprite Bank (Balatro-Inspired Tactile Pixel Art)
# Generates crisp nearest-neighbor ImageTextures with 1px dark-ink outlines,
# warm 3-tone ramps, carved stone glyphs, tarot zodiac art, clay chips & 32x32 dice.
# ==============================================================================

const INK := Color("#191A22")
const CREAM := Color("#F6EFE0")
const CREAM_SHADE := Color("#DDD2BC")
const CREAM_DEEP := Color("#B8AA8F")
const WHITE_HI := Color("#FFFDF5")

static var _cache: Dictionary = {}


static func _make_tex(img: Image) -> ImageTexture:
	return ImageTexture.create_from_image(img)


# Renders an ASCII pixel grid with automatic 1px dark-ink outline & palette map
# Vectorized via PackedByteArray to avoid thousands of Image.set_pixel/get_pixel calls!
static func render_grid(grid: Array, palette: Dictionary, auto_outline: bool = true, bg_color: Color = Color(0, 0, 0, 0)) -> ImageTexture:
	var h: int = grid.size()
	var w: int = (grid[0] as String).length()
	var total := w * h
	var buf := PackedByteArray()
	buf.resize(total * 4)

	var bgr := bg_color.r8; var bgg := bg_color.g8; var bgb := bg_color.b8; var bga := bg_color.a8
	if bgr != 0 or bgg != 0 or bgb != 0 or bga != 0:
		for i in range(0, total * 4, 4):
			buf[i] = bgr; buf[i + 1] = bgg; buf[i + 2] = bgb; buf[i + 3] = bga

	for y in range(h):
		var row: String = grid[y]
		var row_off := y * w * 4
		for x in range(w):
			var ch := row[x]
			if ch != '.' and palette.has(ch):
				var c: Color = palette[ch]
				var o := row_off + x * 4
				buf[o] = c.r8; buf[o + 1] = c.g8; buf[o + 2] = c.b8; buf[o + 3] = c.a8

	if auto_outline:
		var out := buf.duplicate()
		var ir := INK.r8; var ig := INK.g8; var ib := INK.b8
		var stride := w * 4
		for y in range(h):
			var row_off := y * stride
			for x in range(w):
				var o := row_off + x * 4
				if buf[o + 3] < 26:
					var hit := (x > 0 and buf[o - 1] > 128) or (x + 1 < w and buf[o + 7] > 128) or (y > 0 and buf[o - stride + 3] > 128) or (y + 1 < h and buf[o + stride + 3] > 128)
					if hit:
						out[o] = ir; out[o + 1] = ig; out[o + 2] = ib; out[o + 3] = 255
		buf = out

	return _make_tex(Image.create_from_data(w, h, false, Image.FORMAT_RGBA8, buf))


# ==============================================================================
# 32x32 HANDCRAFTED PIXEL-ART DICE (Ivory Bone / Matte Obsidian / Orion Void)
# ==============================================================================
static func get_die_texture(face: int, theme: String = "ivory") -> ImageTexture:
	return StarterDiceArt.get_die_texture(face, theme)


static func _die_pip_centers(face: int) -> Array:
	const L := 9
	const M := 15
	const R := 21
	match face:
		1: return [Vector2i(M, M)]
		2: return [Vector2i(L, L), Vector2i(R, R)]
		3: return [Vector2i(L, L), Vector2i(M, M), Vector2i(R, R)]
		4: return [Vector2i(L, L), Vector2i(R, L), Vector2i(L, R), Vector2i(R, R)]
		5: return [Vector2i(L, L), Vector2i(R, L), Vector2i(M, M), Vector2i(L, R), Vector2i(R, R)]
		_: return [Vector2i(L, L), Vector2i(R, L), Vector2i(L, M), Vector2i(R, M), Vector2i(L, R), Vector2i(R, R)]


# ==============================================================================
# 24x24 HANDCRAFTED CLAY CASINO CHIPS (Pixel Art w/ Stripes & Inner Medallion)
# ==============================================================================
static func get_chip_texture(base_col: Color, stripe_col: Color, dark_center: bool = true) -> ImageTexture:
	var key := "chip_%s_%s_%s" % [base_col.to_html(false), stripe_col.to_html(false), str(dark_center)]
	if _cache.has(key):
		return _cache[key]

	var s := 24
	var img := Image.create(s, s, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	var center := Vector2(11.5, 11.5)

	for y in range(s):
		for x in range(s):
			var d := Vector2(x, y).distance_to(center)
			if d > 11.3:
				continue
			if d > 10.1:
				img.set_pixel(x, y, INK)
			elif d > 7.2:
				# Outer clay ring + 4 cardinal & 4 diagonal inlaid pixel stripes
				var ang := atan2(float(y) - center.y, float(x) - center.x)
				var sector := int(round((ang + PI) / (PI * 0.25))) % 2
				var is_stripe: bool = (abs(x - 11.5) <= 1.6 or abs(y - 11.5) <= 1.6)
				if is_stripe:
					img.set_pixel(x, y, stripe_col if y < 14 else stripe_col.darkened(0.14))
				else:
					var c := base_col.lightened(0.12) if (y < 9 and sector == 0) else (base_col.darkened(0.18) if y > 15 else base_col)
					img.set_pixel(x, y, c)
			elif d > 6.2:
				img.set_pixel(x, y, INK)
			else:
				if dark_center:
					img.set_pixel(x, y, Color("#262D38") if y < 11 else Color("#1D222B"))
				else:
					img.set_pixel(x, y, CREAM if y < 13 else CREAM_SHADE)

	var tex := _make_tex(img)
	_cache[key] = tex
	return tex


# ==============================================================================
# 16x16 CARVED STONE PHOENICIAN GLYPHS (All 22 Tablets!)
# ==============================================================================
static func get_phoenician_texture(glyph_id: String, fg: Color, accent: Color) -> ImageTexture:
	var key := "ph_%s_%s" % [glyph_id, fg.to_html(false)]
	if _cache.has(key):
		return _cache[key]

	var grids := {
		"aleph": [
			"................",
			"........##......",
			".......##.##....",
			"......##...##...",
			"....###....##...",
			"..###......##...",
			".##........##...",
			"..###......##...",
			"....###....##...",
			"......##...##...",
			".......##.##....",
			"........##......",
			"................",
			"................",
			"................",
			"................",
		],
		"beth": [
			"................",
			".....######.....",
			"....##....##....",
			"....##.....##...",
			".....#####.##...",
			"..........##....",
			".........##.....",
			"........##......",
			".......##.......",
			"......##........",
			".....##.........",
			"....######......",
			"................",
			"................",
			"................",
			"................",
		],
		"gimel": [
			"................",
			"......###.......",
			".....#####......",
			"....##...##.....",
			"...##.....##....",
			"..##.......##...",
			"............##..",
			"............##..",
			"............##..",
			"...........##...",
			"...........##...",
			"..........##....",
			"................",
			"................",
			"................",
			"................",
		],
		"daleth": [
			"................",
			".......##.......",
			"......####......",
			".....##..##.....",
			"....##....##....",
			"...##......##...",
			"..##........##..",
			"..##........##..",
			"..############..",
			"..############..",
			"................",
			"................",
			"................",
			"................",
			"................",
			"................",
		],
		"he": [
			"................",
			"..........##....",
			"....########....",
			"...##....##.....",
			"........##......",
			"...#######......",
			"..##....##......",
			".......##.......",
			"..#######.......",
			"......##........",
			".....##.........",
			"....##..........",
			"................",
			"................",
			"................",
			"................",
		],
		"waw": [
			"................",
			"..##........##..",
			"..##........##..",
			"...##......##...",
			"....##....##....",
			".....##..##.....",
			"......####......",
			".......##.......",
			".......##.......",
			".......##.......",
			".......##.......",
			".......##.......",
			"......####......",
			"................",
			"................",
			"................",
		],
		"zayin": [
			"................",
			"..############..",
			"..############..",
			".......##.......",
			".......##.......",
			".......##.......",
			".......##.......",
			".......##.......",
			".......##.......",
			".......##.......",
			"..############..",
			"..############..",
			"................",
			"................",
			"................",
			"................",
		],
		"heth": [
			"................",
			"...##......##...",
			"...##########...",
			"...##......##...",
			"...##......##...",
			"...##########...",
			"...##......##...",
			"...##......##...",
			"...##########...",
			"...##......##...",
			"...##......##...",
			"...##########...",
			"...##......##...",
			"................",
			"................",
			"................",
		],
		"teth": [
			"................",
			".....######.....",
			"...###....###...",
			"..##..#..#..##..",
			"..##...##...##..",
			".##....##....##.",
			".##..######..##.",
			".##....##....##.",
			"..##...##...##..",
			"..##..#..#..##..",
			"...###....###...",
			".....######.....",
			"................",
			"................",
			"................",
			"................",
		],
		"yodh": [
			"................",
			"...########.....",
			"...##....##.....",
			"........##......",
			".......##.......",
			"......######....",
			"..........##....",
			".........##.....",
			"........##......",
			"....######......",
			"................",
			"................",
			"................",
			"................",
			"................",
			"................",
		],
		"kaph": [
			"................",
			"..##...##...##..",
			"..##...##...##..",
			"...##..##..##...",
			"....##.##.##....",
			".....######.....",
			".......##.......",
			"......##........",
			".....##.........",
			"....##..........",
			"...##...........",
			"..##............",
			"................",
			"................",
			"................",
			"................",
		],
		"lamedh": [
			"................",
			"....##..........",
			"....##..........",
			"....##..........",
			"....##..........",
			"....##..........",
			"....##..........",
			"....##..........",
			"....##.....##...",
			"....##....##....",
			"....#######.....",
			".....#####......",
			"................",
			"................",
			"................",
			"................",
		],
		"mem": [
			"................",
			"...##....##.....",
			"..####..####....",
			".##..####..##...",
			"............##..",
			"...........##...",
			"..........##....",
			".........##.....",
			"........##......",
			".......##.......",
			"......##........",
			".....##.........",
			"................",
			"................",
			"................",
			"................",
		],
		"nun": [
			"................",
			"..##......##....",
			"..###....###....",
			"...###..###.....",
			"....######......",
			".........##.....",
			"........##......",
			".......##.......",
			"......##........",
			".....##.........",
			"....##..........",
			"...##...........",
			"................",
			"................",
			"................",
			"................",
		],
		"samekh": [
			"................",
			"..############..",
			".......##.......",
			"..############..",
			".......##.......",
			"..############..",
			".......##.......",
			".......##.......",
			".......##.......",
			".......##.......",
			".......##.......",
			"......####......",
			"................",
			"................",
			"................",
			"................",
		],
		"ayin": [
			"................",
			".....######.....",
			"...###....###...",
			"..##........##..",
			"..##........##..",
			".##....**....##.",
			".##...****...##.",
			".##....**....##.",
			"..##........##..",
			"..##........##..",
			"...###....###...",
			".....######.....",
			"................",
			"................",
			"................",
			"................",
		],
		"pe": [
			"................",
			".......####.....",
			".....###..##....",
			"....##....##....",
			"...##.....##....",
			"..........##....",
			"..........##....",
			".........##.....",
			".........##.....",
			"........##......",
			"........##......",
			".......##.......",
			"................",
			"................",
			"................",
			"................",
		],
		"tsade": [
			"................",
			"..##....##..##..",
			"...##..##...##..",
			"....####...##...",
			"......##..##....",
			".......####.....",
			"........##......",
			".......##.......",
			"......##........",
			"....######......",
			"................",
			"................",
			"................",
			"................",
			"................",
			"................",
		],
		"qoph": [
			"................",
			".....######.....",
			"...###.##.###...",
			"..##...##...##..",
			"..##...##...##..",
			"...###.##.###...",
			".....######.....",
			".......##.......",
			".......##.......",
			".......##.......",
			".......##.......",
			"......####......",
			"................",
			"................",
			"................",
			"................",
		],
		"resh": [
			"................",
			".......#####....",
			".....###..##....",
			"...###....##....",
			"..##......##....",
			"...###....##....",
			".....#######....",
			"..........##....",
			"..........##....",
			"..........##....",
			"..........##....",
			".........###....",
			"................",
			"................",
			"................",
			"................",
		],
		"shin": [
			"................",
			"..##........##..",
			"..##...##...##..",
			"...##..##..##...",
			"...##.####.##...",
			"....###..###....",
			"....###..###....",
			".....##..##.....",
			".....##..##.....",
			"................",
			"................",
			"................",
			"................",
			"................",
			"................",
			"................",
		],
		"taw": [
			"................",
			"....********....",
			"..***..##..***..",
			".**..##..##..**.",
			".*....####....*.",
			".*.....##.....*.",
			".*....####....*.",
			".**..##..##..**.",
			"..***..##..***..",
			"....********....",
			"................",
			"................",
			"................",
			"................",
			"................",
			"................",
		],
	}

	var g: Array = grids.get(glyph_id, grids["aleph"])
	var tex := render_grid(g, {"#": fg, "*": accent}, true)
	_cache[key] = tex
	return tex


# ==============================================================================
# 32x32 DESCRIPTIVE TABLET SQUARE (Carved Terracotta Tile + Engraved Pair Dice!)
# Matches 32x32 NordicRuneArt square stone tiles 1-to-1 for Left Dock square pouch!
# ==============================================================================
static func get_descriptive_tablet_texture(tablet_id: String, fg: Color, accent: Color) -> ImageTexture:
	var key := "dtab32_%s_%s" % [tablet_id, fg.to_html(false)]
	if _cache.has(key):
		return _cache[key]

	var tdef := GameData.get_tablet(tablet_id)
	var glyph_id: String = str(tdef.get("glyph", tablet_id))
	var pair: Array = tdef.get("pair", [])

	var img := Image.create(32, 32, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))

	var rng := RandomNumberGenerator.new()
	rng.seed = hash("TABLET32::" + tablet_id)

	# Full 32x32 carved terracotta/sandstone square matching NordicRuneArt 32x32 frame
	var rim := Color("#8C6750")
	var stone_lo := Color("#2C1E19")
	var stone_hi := Color("#463129")
	var stone_bevel_hi := Color("#62463A")
	var stone_bevel_lo := Color("#19110E")
	for y in range(32):
		for x in range(32):
			if x == 0 or x == 31 or y == 0 or y == 31:
				img.set_pixel(x, y, rim)
			elif x == 1 or y == 1:
				img.set_pixel(x, y, stone_bevel_hi)
			elif x == 30 or y == 30:
				img.set_pixel(x, y, stone_bevel_lo)
			else:
				var wave := (sin(float(x) * 0.42 + rng.randf() * 0.35) + cos(float(y) * 0.40)) * 0.25 + 0.5
				var n := clampf(wave * 0.55 + rng.randf() * 0.45, 0.0, 1.0)
				img.set_pixel(x, y, stone_lo.lerp(stone_hi, n))

	# Blit the crisp 16x16 Phoenician glyph centered cleanly in the upper-middle area with chiseled shadow
	var rune_img := get_phoenician_texture(glyph_id, fg, accent).get_image()
	var y_off := 3 if pair.size() == 2 else 6
	for y in range(16):
		for x in range(16):
			var p := rune_img.get_pixel(x, y)
			if p.a > 0.1 and (y + y_off) < 21:
				var tx := 8 + x
				var ty := y + y_off
				if tx + 1 < 30 and ty + 1 < 21:
					img.set_pixel(tx + 1, ty + 1, stone_bevel_lo)
				img.set_pixel(tx, ty, p)

	# Stamp TWO crisp engraved 7x7 ivory dice faces along the bottom showing the exact pair!
	if pair.size() == 2:
		_stamp_mini_die(img, 5, 22, int(pair[0]))
		_stamp_mini_die(img, 20, 22, int(pair[1]))
		# Clean gold/brass dash connecting the pair
		img.set_pixel(14, 25, fg)
		img.set_pixel(15, 25, fg)
		img.set_pixel(16, 25, fg)
		img.set_pixel(17, 25, fg)
	else:
		# Taw: blazing upward golden chevrons indicating "ALL TABLETS +1 LVL"!
		for dx in range(-4, 5):
			var cy := 24 + int(absi(dx) / 2)
			if cy < 30:
				img.set_pixel(16 + dx, cy, accent)
				img.set_pixel(16 + dx, cy - 1, fg)

	var tex := _make_tex(img)
	_cache[key] = tex
	return tex


static func _stamp_mini_die(img: Image, ox: int, oy: int, val: int) -> void:
	for y in range(7):
		for x in range(7):
			if x == 0 or x == 6 or y == 0 or y == 6:
				img.set_pixel(ox + x, oy + y, INK)
			else:
				img.set_pixel(ox + x, oy + y, CREAM if (x < 5 and y < 5) else CREAM_SHADE)
	var pip_col := Color("#D93A3A") if val == 1 else INK
	var pts: Array = []
	match val:
		1: pts = [Vector2i(3, 3)]
		2: pts = [Vector2i(2, 2), Vector2i(4, 4)]
		3: pts = [Vector2i(2, 2), Vector2i(3, 3), Vector2i(4, 4)]
		4: pts = [Vector2i(2, 2), Vector2i(4, 2), Vector2i(2, 4), Vector2i(4, 4)]
		5: pts = [Vector2i(2, 2), Vector2i(4, 2), Vector2i(3, 3), Vector2i(2, 4), Vector2i(4, 4)]
		_: pts = [Vector2i(2, 1), Vector2i(4, 1), Vector2i(2, 3), Vector2i(4, 3), Vector2i(2, 5), Vector2i(4, 5)]
	for p in pts:
		img.set_pixel(ox + (p as Vector2i).x, oy + (p as Vector2i).y, pip_col)


# ==============================================================================
# 24x28 SEALED BOOSTER PACK PIXEL SPRITES (Wax-Sealed Pouches & Reliquary Crates!)
# ==============================================================================
static func get_pack_texture(pack_id: String) -> ImageTexture:
	var key := "pack_%s" % pack_id
	if _cache.has(key):
		return _cache[key]

	var pal := {
		"k": INK,
		"w": Color("#FAF4E6"),
		"g": Color("#E2A63B"),
		"G": Color("#996518"),
		"h": Color("#FAD987"),
		"b": Color("#5C4030"), # Crate wood/clay
		"B": Color("#38251B"),
		"t": Color("#23687A"), # Teal archive
		"T": Color("#14404D"),
		"c": Color("#4FE3FF"),
		"n": Color("#1F2A4D"), # Midnight astral pouch
		"N": Color("#121933"),
		"r": Color("#A82830"), # Crimson jade silk
		"R": Color("#6B151B"),
		"j": Color("#38C478"), # Jade gem
		"p": Color("#4B286E"), # Eclipse violet
		"P": Color("#26123B"),
	}

	var grids := {
		"slate_crate": [
			"........................",
			"...gggggggggggggggggg...",
			"..gBBBBBBBBBBBBBBBBBBg..",
			"..gbbbbbbbbbbbbbbbbbbg..",
			"..gggggggggggggggggggg..",
			"..gBBbbbbbbggbbbbbbBBg..",
			"..gBBbbbbbbggbbbbbbBBg..",
			"..gBBbbbbbghhgbbbbbBBg..",
			"..gBBbbbbgghhggbbbbBBg..",
			"..gBBbbbgghwwhggbbbBBg..",
			"..gBBbbbbgghhggbbbbBBg..",
			"..gBBbbbbbghhgbbbbbBBg..",
			"..gBBbbbbbbggbbbbbbBBg..",
			"..gBBbbbbbbggbbbbbbBBg..",
			"..gggggggggggggggggggg..",
			"..gBBbbbbbbbbbbbbbbBBg..",
			"..gBBbwwwwbggbwwwwbBBg..",
			"..gBBbwkkwbggbwkkwbBBg..",
			"..gBBbwwwwbggbwwwwbBBg..",
			"..gBBbbbbbbbbbbbbbbBBg..",
			"..gBBBBBBBBBBBBBBBBBBg..",
			"...gggggggggggggggggg...",
			"........................",
			"........................",
		],
		"mega_archive": [
			"........................",
			"..hggggggggggggggggggh..",
			".gTTTTTTTTTTTTTTTTTTTTg.",
			".gttttttttttttttttttttg.",
			".gghhggggggccgggggghhgg.",
			".gTTttttttccccttttttTTg.",
			".gTTtttttccwwcctttttTTg.",
			".gTTttttccwwwwccttttTTg.",
			".gTTtttttccwwcctttttTTg.",
			".gTTttttttccccttttttTTg.",
			".gTTtttttttggtttttttTTg.",
			".ggggggggggccgggggggggg.",
			".gTTttttttccccttttttTTg.",
			".gTTtgggttccccgttggTTTg.",
			".gTTtgwgtggggggtgwgTTTg.",
			".gTTtgggtgghhggtgggTTTg.",
			".gTTtttttggwwggtttttTTg.",
			".gTTttttttggggttttttTTg.",
			".gTTttttttttttttttttTTg.",
			".gTTTTTTTTTTTTTTTTTTTTg.",
			"..hggggggggggggggggggh..",
			"........................",
			"........................",
			"........................",
		],
		"starlight_pack": [
			"........................",
			"....cc..gggggggg..cc....",
			"...gNNNNNNNNNNNNNNNNg...",
			"..gNnnnnnnnnnnnnnnnnNg..",
			"..gNnggggggggggggggnNg..",
			"..gNnncnnnnnnnnnncnnNg..",
			"..gNnnnnnnccccnnnnnnNg..",
			"..gNnnnnnccwwccnnnnnNg..",
			"..gNnnncccwwwwcccnnnNg..",
			"..gNnnnnnccwwccnnnnnNg..",
			"..gNnnnnnnccccnnnnnnNg..",
			"..gNnnnnnnnccnnnnnnnNg..",
			"..gNnggggggggggggggnNg..",
			"..gNnnnnnnrRRrnnnnnnNg..",
			"..gNnnnnnrrwwrrnnnnnNg..",
			"..gNnnnnnnrrrrnnnnnnNg..",
			"..gNnnnnnnnggnnnnnnnNg..",
			"..gNnnncnnnnnnnncnnnNg..",
			"..gNnnnnnnnnnnnnnnnnNg..",
			"...gNNNNNNNNNNNNNNNNg...",
			"....gggggggggggggggg....",
			"........................",
			"........................",
			"........................",
		],
		"menagerie_pack": [
			"........................",
			"....gg..jjjjjjjj..gg....",
			"...gRRRRRRRRRRRRRRRRg...",
			"..gRrrrrrrrrrrrrrrrrRg..",
			"..gRrggggggggggggggrRg..",
			"..gRrrrjjrrrrrrjjrrrRg..",
			"..gRrrrrjjjjjjjjrrrrRg..",
			"..gRrrrjjjwwwwjjjrrrRg..",
			"..gRrrjjjwwggwwjjjrrRg..",
			"..gRrrrjjjwwwwjjjrrrRg..",
			"..gRrrrrjjjjjjjjrrrrRg..",
			"..gRrrrrrrggggrrrrrrRg..",
			"..gRrggggggggggggggrRg..",
			"..gRrrrrrrggggrrrrrrRg..",
			"..gRrrrrrggwwggrrrrrRg..",
			"..gRrrrrrrggggrrrrrrRg..",
			"..gRrrrrrrrgggrrrrrrRg..",
			"..gRrrrrrrg..grrrrrrRg..",
			"..gRrrrrrrrrrrrrrrrrRg..",
			"...gRRRRRRRRRRRRRRRRg...",
			"....gggggggggggggggg....",
			"........................",
			"........................",
			"........................",
		],
		"eclipse_vault": [
			"........................",
			"..hggggggggggggggggggh..",
			".gPPPPPPPPPPPPPPPPPPPPg.",
			".gPppppppppppppppppppPg.",
			".gPpccppppggggppppccppPg",
			".gPppppppgghhggppppppPg.",
			".gPpppppgghwwhggpppppPg.",
			".gPppppghwkkkkwhgppppPg.",
			".gPppppghwkcckwhgppppPg.",
			".gPppppghwkwwkwhgppppPg.",
			".gPppppghwkcckwhgppppPg.",
			".gPppppghwkkkkwhgppppPg.",
			".gPpppppgghwwhggpppppPg.",
			".gPppppppgghhggppppppPg.",
			".gPpppccppggggppccpppPg.",
			".gPppppppppppppppppppPg.",
			".gPggggggggggggggggggPg.",
			".gPppprrrppccppjjjpppPg.",
			".gPppppppppppppppppppPg.",
			".gPPPPPPPPPPPPPPPPPPPPg.",
			"..hggggggggggggggggggh..",
			"........................",
			"........................",
			"........................",
		],
	}
	# Map new specialty packs to recolored crisp wax-sealed pouches
	var base_key := pack_id
	var custom_pal := pal.duplicate()
	match pack_id:
		"vedic_lotus_pack":
			base_key = "starlight_pack"
			custom_pal["n"] = Color("#B8581E"); custom_pal["N"] = Color("#6B2E0D"); custom_pal["c"] = Color("#F4B60D")
		"emerald_grove_pack":
			base_key = "menagerie_pack"
			custom_pal["r"] = Color("#247A4B"); custom_pal["R"] = Color("#12472A"); custom_pal["j"] = Color("#99E550")
		"papyrus_vault_pack":
			base_key = "slate_crate"
			custom_pal["b"] = Color("#B8984C"); custom_pal["B"] = Color("#7A612B"); custom_pal["w"] = Color("#FAF0D0")
		"obsidian_codex_pack":
			base_key = "eclipse_vault"
			custom_pal["p"] = Color("#6E328A"); custom_pal["P"] = Color("#351C3C"); custom_pal["c"] = Color("#C084FC")
		"futhark_pouch":
			base_key = "mega_archive"
			custom_pal["t"] = Color("#8694A8"); custom_pal["T"] = Color("#4B5566"); custom_pal["c"] = Color("#E9E8E1")

	var g: Array = grids.get(base_key, grids["slate_crate"])
	var tex := render_grid(g, custom_pal, true)
	_cache[key] = tex
	return tex


# ==============================================================================
# 16x16 HANDCRAFTED PIXEL-ART ZODIAC RELICS (All 25 Western + Chinese + Orion)
# ==============================================================================
static func get_zodiac_texture(zodiac_id: String, accent: Color) -> ImageTexture:
	var key := "zod_%s" % zodiac_id
	if _cache.has(key):
		return _cache[key]

	var hi := accent.lightened(0.32)
	var lo := accent.darkened(0.28)
	var gold := Color("#F5B841")
	var white := Color("#FAF4E6")
	var red := Color("#E84A43")
	var cyan := Color("#4BE8FF")
	var pal := {"#": accent, "+": hi, "-": lo, "*": gold, "w": white, "r": red, "c": cyan}

	var grids := {
		"aries": [
			"................",
			"..###......###..",
			".##++#....#++##.",
			".##..##..##..##.",
			"..#...####...#..",
			".....##ww##.....",
			".....#w##w#.....",
			"......####......",
			"......#--#......",
			".......##.......",
			".......##.......",
			".......##.......",
			"......####......",
			"................",
			"................",
			"................",
		],
		"taurus": [
			"................",
			"..##........##..",
			"..##........##..",
			"...###....###...",
			"....########....",
			"....#++++++#....",
			"...##w####w##...",
			"...##r####r##...",
			"...##########...",
			"....##----##....",
			".....#****#.....",
			"......*..*......",
			"......****......",
			"................",
			"................",
			"................",
		],
		"gemini": [
			"................",
			"..############..",
			"..++++++++++++..",
			"....##....##....",
			"....##....##....",
			"....##....##....",
			"....##*..*##....",
			"....##****##....",
			"....##*..*##....",
			"....##....##....",
			"....##....##....",
			"..------------..",
			"..############..",
			"................",
			"................",
			"................",
		],
		"cancer": [
			"................",
			"...##......##...",
			"..#++#....#++#..",
			"..##..####..##..",
			"...#.#++++#.#...",
			"....##w##w##....",
			"...##########...",
			"..##-######-##..",
			"..#..######..#..",
			"...#..####..#...",
			"..#..#----#..#..",
			"....#......#....",
			"................",
			"................",
			"................",
			"................",
		],
		"leo": [
			"................",
			"....*.*..*.*....",
			"...*+######+*...",
			"..*##++++++##*..",
			"..*#+#w##w#+#*..",
			"..*##########*..",
			"..*##--rr--##*..",
			"...*##----##*...",
			"....**####**....",
			"......####......",
			".....##--##.....",
			"....##....##....",
			"................",
			"................",
			"................",
			"................",
		],
		"virgo": [
			"................",
			"......****......",
			".....*++++*.....",
			"....*##ww##*....",
			".....##ww##.....",
			"....###++###....",
			"...####++####...",
			"..##.##++##.##..",
			"....###++###....",
			"....##----##....",
			"...###----###...",
			"...##########...",
			"................",
			"................",
			"................",
			"................",
		],
		"libra": [
			"................",
			".......**.......",
			".......##.......",
			"..############..",
			"..#....##....#..",
			".#.#...##...#.#.",
			".###...##...###.",
			"++++...##...++++",
			".......##.......",
			".......##.......",
			".....######.....",
			"...##########...",
			"................",
			"................",
			"................",
			"................",
		],
		"scorpio": [
			"................",
			"..##........##..",
			"..#+#......#+#..",
			"...##..##..##...",
			"....########....",
			"....#w####w#....",
			".....######.....",
			"......####......",
			".......###......",
			"........###..rr.",
			".........###.r..",
			"..........###...",
			"................",
			"................",
			"................",
			"................",
		],
		"sagittarius": [
			"................",
			"........######..",
			".........++++#..",
			"..........##.#..",
			".........##..#..",
			"........##......",
			"...##..##.......",
			"....####........",
			".....##.........",
			"....####........",
			"...##..##.......",
			"..##............",
			"................",
			"................",
			"................",
			"................",
		],
		"capricorn": [
			"................",
			"...###....###...",
			"..##..#..#..##..",
			".....######.....",
			"....##w##w##....",
			"....########....",
			".....######.....",
			"......####..##..",
			".......###.##...",
			"........####....",
			".......##..##...",
			"......##........",
			"................",
			"................",
			"................",
			"................",
		],
		"aquarius": [
			"................",
			".....######.....",
			"......####......",
			"....########....",
			"...##++++++##...",
			"...##cccccc##...",
			"....########....",
			".....######.....",
			"..cc..cc..cc....",
			".c..cc..cc..cc..",
			"..cc..cc..cc....",
			".c..cc..cc..cc..",
			"................",
			"................",
			"................",
			"................",
		],
		"pisces": [
			"................",
			"....###.........",
			"...#+++#....cc..",
			"..##w###...cc...",
			"..######..cc....",
			"...####..cc.....",
			"....##..cc..##..",
			".......cc..####.",
			"......cc..###w##",
			".....cc...#+++#.",
			"....cc.....###..",
			"................",
			"................",
			"................",
			"................",
			"................",
		],
		# CHINESE 12
		"rat": [
			"................",
			"..###......###..",
			".#+++#....#+++#.",
			".#++########++#.",
			"..############..",
			"...##w####w##...",
			"...##########...",
			"....########....",
			".....##rr##.....",
			"......####......",
			".......rr.......",
			".....-....-.....",
			"................",
			"................",
			"................",
			"................",
		],
		"ox": [
			"................",
			".##..........##.",
			".###........###.",
			"..####....####..",
			"...##########...",
			"...##+####+##...",
			"...#w######w#...",
			"...##########...",
			"....##----##....",
			"....#------#....",
			".....#****#.....",
			"......****......",
			"................",
			"................",
			"................",
			"................",
		],
		"tiger": [
			"................",
			"..##..####..##..",
			".#++########++#.",
			"..##--####--##..",
			"..############..",
			"..#w#--##--#w#..",
			"..############..",
			"...##wwrrww##...",
			"....##wwww##....",
			".....######.....",
			"......----......",
			"................",
			"................",
			"................",
			"................",
			"................",
		],
		"rabbit": [
			"................",
			"....##....##....",
			"....#r....r#....",
			"....#r....r#....",
			"....##....##....",
			"....########....",
			"...#++++++++#...",
			"...#+r++++r+#...",
			"...##########...",
			"....###rr###....",
			".....######.....",
			"................",
			"................",
			"................",
			"................",
			"................",
		],
		"dragon": [
			"................",
			"..**........**..",
			"...*###..###*...",
			"....########....",
			"...##*####*##...",
			"..############..",
			"..##rrrrrrrr##..",
			"...####**####...",
			"....########....",
			"...##++##++##...",
			"..##........##..",
			"....********....",
			"................",
			"................",
			"................",
			"................",
		],
		"snake": [
			"................",
			"......r..r......",
			".......rr.......",
			".....######.....",
			"....#*####*#....",
			"....########....",
			".....######.....",
			".......####.....",
			"....#######.....",
			"...###--###.....",
			"...#########....",
			"....#######.....",
			"................",
			"................",
			"................",
			"................",
		],
		"horse": [
			"................",
			"......##........",
			".....####.......",
			"....##+++##.....",
			"...##++w++##....",
			"..##+++++++##...",
			"..##+++###++#...",
			"..##+++###......",
			"...##++###......",
			"...##++####.....",
			"...########.....",
			"..##########....",
			"................",
			"................",
			"................",
			"................",
		],
		"goat": [
			"................",
			"..###......###..",
			".##..#....#..##.",
			"....########....",
			"...#++++++++#...",
			"...#+w++++w+#...",
			"....########....",
			".....######.....",
			"......####......",
			"......wwww......",
			".......ww.......",
			".......ww.......",
			"................",
			"................",
			"................",
			"................",
		],
		"monkey": [
			"................",
			".....######.....",
			"...##########...",
			".###+#++++#+###.",
			".#-#++++++++#-#.",
			".###+#w++w#+###.",
			"...##++++++##...",
			"....#++rr++#....",
			"....########....",
			".....######.....",
			"................",
			"................",
			"................",
			"................",
			"................",
			"................",
		],
		"rooster": [
			"................",
			".....r.rr.r.....",
			"....rrrrrrrr....",
			"....########....",
			"...###w#####**..",
			"...#########**..",
			"...#########....",
			"....###rr###....",
			".....######.....",
			"......####......",
			".....##..##.....",
			"................",
			"................",
			"................",
			"................",
			"................",
		],
		"dog": [
			"................",
			"..###......###..",
			".#--########--#.",
			".#--########--#.",
			".#--#w####w#--#.",
			".#--########--#.",
			"..#..##rr##..#..",
			".....######.....",
			"......#rr#......",
			".......rr.......",
			"................",
			"................",
			"................",
			"................",
			"................",
			"................",
		],
		"pig": [
			"................",
			"..##........##..",
			".#++########++#.",
			"..############..",
			"..##w######w##..",
			"..###++++++###..",
			"..##+#-++-#+##..",
			"..###++++++###..",
			"...##########...",
			"....########....",
			".....**..**.....",
			"................",
			"................",
			"................",
			"................",
			"................",
		],
		"orion": [
			"................",
			"..*....cc....*..",
			"......cccc......",
			"....cc****cc....",
			"...cc*....*cc...",
			"..cc*..ww..*cc..",
			"..cc*.wwww.*cc..",
			"..cc*..ww..*cc..",
			"...cc*....*cc...",
			"....cc****cc....",
			"......cccc......",
			"..*....cc....*..",
			"................",
			"................",
			"................",
			"................",
		],
	}

	var g: Array = grids.get(zodiac_id, grids["orion"])
	var tex := render_grid(g, pal, true)
	_cache[key] = tex
	return tex


# ==============================================================================
# 28x28 HANDCRAFTED PIXEL-ART CHARACTER CARICATURES
# - mr_west: Old Kanye (salt-and-pepper beard, weathered brow, shades, Yeezy hoodie, gold chain)
# - ducky: Kendrick Duck (golden duck, braided locs, diamond crown, fierce gaze, orange bill, hoodie)
# - frank_aqua: Frank Ocean from Blonde (mint-green buzzcut, shower tile backdrop, bandaged finger!)
# - debt_collector, orion, dealer, trophy
# ==============================================================================
static func get_portrait_texture(id: String, accent: Color = Color("#E2A63B")) -> ImageTexture:
	var key := "port28_%s_%s" % [id, accent.to_html(false)]
	if _cache.has(key):
		return _cache[key]

	var pal := {
		"k": Color("#140F0D"), # Deep ink outline
		"w": Color("#FAF5EA"), # Crisp white / bandage / sclera
		"v": Color("#DCD4C4"), # Off-white shade
		# Skin tones
		"m": Color("#8D5B3E"), # Rich warm brown skin (Ye / Frank)
		"M": Color("#A87353"), # Warm brown highlight
		"n": Color("#694029"), # Deep warm brown shadow
		"s": Color("#E5BE9A"), # Light skin (dealer)
		"d": Color("#BD906B"), # Light skin shade
		# Hair / beard / greys
		"h": Color("#C2C7CF"), # Silver-grey (Old Ye salt-and-pepper)
		"H": Color("#7E8591"), # Darker salt-and-pepper grey
		"e": Color("#46E37E"), # Frank Blonde vibrant green buzzcut
		"E": Color("#26B358"), # Blonde green shade
		"f": Color("#8FFAB3"), # Blonde green highlight
		# Duck / Kendrick
		"y": Color("#F7CE46"), # Duck golden yellow
		"Y": Color("#D4A124"), # Duck gold shadow
		"o": Color("#F07822"), # Duck orange bill
		"O": Color("#BD5010"), # Duck bill shade
		"l": Color("#211E26"), # Dark locs / black hoodie
		"L": Color("#3C3847"), # Locs highlight / dark suit
		# Clothes & accents
		"z": Color("#9E8D74"), # Yeezy washed sand hoodie
		"Z": Color("#756652"), # Yeezy sand shade
		"g": Color("#E8B03C"), # Antique gold / brass
		"G": Color("#A36E1A"), # Gold shade
		"r": Color("#D93E3A"), # Crimson
		"R": Color("#871E1E"), # Dark crimson
		"c": Color("#4FE3FF"), # Cyan diamond / Orion
		"t": Color("#D0E2DA"), # Blonde pale aqua shower tile
		"T": Color("#B4CCC1"), # Shower tile grout line
		"a": accent,
	}

	var grids := {
		# MR. WEST = Kanye, but OLD (receding grey buzzcut, forehead wrinkles, heavy dark shades,
		# full salt-and-pepper grey beard & stern frown, oversized sand Yeezy hoodie + gold chain!)
		"mr_west": [
			"............................",
			"............................",
			".........hhHHhhHHh..........",
			".......hHHmmmmmmHHh.........",
			"......hHmmMMMMMMmmHh........",
			"......hmmnmmmmmmnmmh........",
			".....HmmMMMMMMMMMMmmH.......",
			".....HmnnnnnnnnnnnnmH.......",
			".....hkkkkkkkkkkkkkkh.......",
			"....hkklwwkklklwwklkkh......",
			"....hkklkkkklklkkklkkh......",
			"....hkkkkkkkkkkkkkkkkh......",
			".....mmMmmmmmmmmmMMmm.......",
			".....mMMmmmMnnMmmMMmm.......",
			".....HhhmmmmmmmmmhhhH.......",
			".....HhHhhHhhhhHhhHhH.......",
			".....hHhHhhkkkkhhHhHh.......",
			"......hHhHhhHHhhHhHh........",
			".......hHhHhhhhHhHh.........",
			".......zzHhhHHhhHzz.........",
			".....zzzzzggmmggzzzzz.......",
			"....zzzzzzZggggZzzzzzz......",
			"...zzzzzZZZggggZZZzzzzz.....",
			"...zzzzzZZzzggzzZZzzzzz.....",
			"..zzzzzzZZzzzzzzZZzzzzzz....",
			"..zzzzzzZZzzzzzzZZzzzzzz....",
			"............................",
			"............................",
		],
		# DUCKY = Kendrick, but DUCK (braided dark locs + silver/cyan diamond crown, fierce gaze,
		# golden feathers, orange duck bill, dark goatee tuft, black hoodie + gold chain!)
		"ducky": [
			"............................",
			"..........c.gg.c............",
			".........gggggggg...........",
			"........lLllLLllLl..........",
			".......lLllLLllLLll.........",
			"......lLlyyyyyyyyLlL........",
			".....lLlyyyyyyyyyyLlL.......",
			".....lLlyyYYYYYYyyLlL.......",
			"....lLlyykkkkkkkkkyLlL......",
			"....lLlyykwkkykwkkyLlL......",
			"....lLlyyyYYYYYYyyyLlL......",
			".....lLlyyoooooooyLlL.......",
			".....lLlyoooooooooyLL.......",
			"......lLooOOOOOOoolL........",
			".......lyyoOOOOoyyl.........",
			"........yyylllllyy..........",
			".........yyyLLyyy...........",
			"........lllyyyyyll..........",
			"......llllggyyggllll........",
			".....lllllLggggLlllll.......",
			"....llllllLgrrgLllllll......",
			"....llllllLLggLLllllll......",
			"...lllllllLLllLLlllllll.....",
			"...lllllllLLllLLlllllll.....",
			"...lllllllLLllLLlllllll.....",
			"............................",
			"............................",
			"............................",
		],
		# FRANK AQUA = Frank Ocean from BLONDE (pale aqua shower tile backdrop, neon mint-green
		# buzzcut, warm brown skin, iconic hand with crisp WHITE BANDAGE on finger up by face, white tee!)
		"frank_aqua": [
			"TTTTTTTTTTTTTTTTTTTTTTTTTTTT",
			"ttttttTttttttTttttttTttttttt",
			"ttttttTtteeefffeettTtttttttt",
			"ttttttTteeefffffeeetTttttttt",
			"ttttttTeEEeeeeeeEEetTttttttt",
			"ttttttTeEmmmmmmmmEetTttttttt",
			"TTTTTTTTmmMMMMMMmmTTTTTTTTTT",
			"ttttttTmmMMmmmmMMmmTtttttttt",
			"ttttttTmmkkmmmmkkmmTtttttttt",
			"ttttttTmmkwmmmmwkmmTtttttttt",
			"ttttttTmmMMmmmmMMmmTtttttttt",
			"ttttttTmmmMMnnMMmmmTtttttttt",
			"TTTTTTTmmmmmmmmwwwmTTTTTTTTT",
			"ttttttTmmmmmnmwwvwwTtttttttt",
			"ttttttTmmmmmmnwwvwwTtttttttt",
			"ttttttTmmmnnnnmmwwwTtttttttt",
			"ttttttTmmmmmnmmmMMmTtttttttt",
			"ttttttTTmmmmmmmmMMmTtttttttt",
			"TTTTTTTTTmmmmmmMMmmTTTTTTTTT",
			"ttttttTwwwmmmmmmwwwwTttttttt",
			"ttttttwwwwwwmmwwwwwwTttttttt",
			"tttttwwwwwwvvvvwwwwwwTtttttt",
			"ttttwwwwwwwvvvvwwwwwwwTttttt",
			"ttttwwwwwwwwwwwwwwwwwwTttttt",
			"TTTTwwwwwwwwwwwwwwwwwwTTTTTT",
			"ttttwwwwwwwwwwwwwwwwwwTttttt",
			"ttttwwwwwwwwwwwwwwwwwwTttttt",
			"TTTTTTTTTTTTTTTTTTTTTTTTTTTT",
		],
		# DEBT COLLECTOR (towering silhouette fedora, crimson band, glowing red eyes, sharp collar)
		"debt_collector": [
			"............................",
			"............................",
			"........kkkkkkkkkkkk........",
			".......kkkkkkkkkkkkkk.......",
			"......kkkkkkkkkkkkkkkk......",
			"......rrrrrrrrrrrrrrrr......",
			"......RRRRRRRRRRRRRRRR......",
			"..kkkkkkkkkkkkkkkkkkkkkkkk..",
			"..kkkkkkkkkkkkkkkkkkkkkkkk..",
			"......kkkkkkkkkkkkkkkk......",
			"......kkkrrrkkkkrrrkkk......",
			"......kkkrwrkkkkrwrkkk......",
			"......kkkrrrkkkkrrrkkk......",
			"......kkkkkkkkkkkkkkkk......",
			".......kkkkkkkkkkkkkk.......",
			"........kkkkkkkkkkkk........",
			".......kkkkkrrrrkkkkk.......",
			"......rrrrkkwwwwkkrrrr......",
			".....rrrrrkkwrrwkkrrrrr.....",
			"....rrrrrrkkwrrwkkrrrrrr....",
			"...rrrrrrrkkkrkkkrkrrrrrr...",
			"...rrrrrrrkkkkkkkkrrrrrrr...",
			"..rrrrrrrrkkkkkkkkrrrrrrrr..",
			"..rrrrrrrrkkkkkkkkrrrrrrrr..",
			"............................",
			"............................",
			"............................",
			"............................",
		],
		# ORION (Celestial Brass Astrolabe & Singularity Eye!)
		"orion": [
			"............................",
			"............gggg............",
			".........gggGGGGggg.........",
			".......ggccccccccccgg.......",
			"......gccrrrrrrrrrrccg......",
			".....gcrrkkkkkkkkkkrrcg.....",
			"....gcrkkggccccccggkkrcg....",
			"....gcrkgcwwwwwwwwcgkrcg....",
			"...gcrkgcwccccccccwcgkrcg...",
			"...gcrkgcwcwwwwwwcwcggkcg...",
			"...gcrkgcwcwwwwwwcwcggkcg...",
			"...gcrkgcwcwwwwwwcwcggkcg...",
			"...gcrkgcwccccccccwcgkrcg...",
			"....gcrkgcwwwwwwwwcgkrcg....",
			"....gcrkkggccccccggkkrcg....",
			".....gcrrkkkkkkkkkkrrcg.....",
			"......gccrrrrrrrrrrccg......",
			".......ggccccccccccgg.......",
			".........gggGGGGggg.........",
			"............gggg............",
			"............................",
			".......c............c.......",
			".........g........g.........",
			"............................",
			"............................",
			"............................",
			"............................",
			"............................",
		],
		# UNIQUE CASINO DEALER CARICATURES (28x28 per venue archetype!)
		"smuggler": [
			"............................",
			"............................",
			".......zzzzzzzzzzzzzz.......",
			"......zzzzzzzzzzzzzzzz......",
			".....zzzzrrrrrrrrrrzzzz.....",
			"..zzzzzzzzzzzzzzzzzzzzzzzz..",
			"......mmmmmmmmmmmmmmmm......",
			"......mkkkkkkkkkkkkkkm......",
			"......mkklwwkklklwwkkm......",
			"......mkkkkkkkkkkkkkkm......",
			"......mmmMMMMMMmmmmmmm......",
			"......mmmmnnnnnnnmmmmm......",
			".......mmmmmwwwwmmmrrrr.....",
			"........mmmmmmmmmm....g.....",
			"........zzzzzzzzzz..........",
			".......zzzwwwwwwzzz.........",
			"......zzzzwwggwwzzzz........",
			".....zzzzzwwwwwwzzzzz.......",
			"....zzzzzzZwwwwZzzzzzz......",
			"...zzzzzzzZzzzzZzzzzzzz.....",
			"...zzzzzzzZzzzzZzzzzzzz.....",
			"............................",
			"............................",
			"............................",
			"............................",
			"............................",
			"............................",
			"............................",
		],
		"aunt": [
			"............................",
			"............................",
			"........kkkkkkkkkkkk........",
			"......kkkkkkkkkkkkkkkk......",
			".....kkkmmmmmmmmmmmmkkk.....",
			".....kkmmMMMMrMMMMmmkk......",
			".....kkmmMMmmrmmMMmmkk......",
			".....kkmmkkmmmmmmkkmmkk.....",
			".....kkmmkwmmmmmmwkmmkk.....",
			".....gkmMMMMMMMMMMMMmkg.....",
			".....gkmMMmnnnnnnMMmmkg.....",
			"......kmmmMwwwwwwMmmmmk.....",
			".......kmmmmmmmmmmmmmk......",
			".......rrrrrgggggrrrrr......",
			"......rrrrrgggggggrrrrr.....",
			".....rrrrrggmmmmggrrrrr.....",
			"....rrrrrrggggggggrrrrrr....",
			"...rrrrrrggrrrrrrggrrrrrr...",
			"...rrrrrrggrrrrrrggrrrrrr...",
			"..rrrrrrrggrrrrrrggrrrrrrr..",
			"............................",
			"............................",
			"............................",
			"............................",
			"............................",
			"............................",
			"............................",
			"............................",
		],
		"hacker": [
			"............................",
			"............................",
			".......llllllllllllll.......",
			"......llLllllllllllLll......",
			".....llLllccccccccLllLl.....",
			".....llssssssssssssssll.....",
			".....lccccccccccccccccl.....",
			".....lcwwwwccccccwwwwcl.....",
			".....lccccccccccccccccl.....",
			".....llssssssssssssssll.....",
			"......llssddddddddssll......",
			".......lsssswwwwssssl.......",
			"........lssssssssssl........",
			"......lllccccccccccclll.....",
			".....llllccllllllccllll.....",
			"....llllllclllllclllllll....",
			"...lllllllclrrrrcllllllll...",
			"...lllllllclllllcllllllll...",
			"..llllllllclllllclllllllll..",
			"............................",
			"............................",
			"............................",
			"............................",
			"............................",
			"............................",
			"............................",
			"............................",
			"............................",
		],
		"sheikh": [
			"............................",
			"............................",
			".......wwwwwwwwwwwwww.......",
			"......wggggggggggggggw......",
			"......wkkkkkkkkkkkkkkw......",
			".....wwrwrwrwrwrwrwrwww.....",
			".....wwmmmmmmmmmmmmmmww.....",
			".....wwmmkkmmmmmmkkmmww.....",
			".....wwmmkwmmmmmmwkmmww.....",
			".....wwmmmmMMnnMMmmmmww.....",
			".....wwmkkkmmmmmmkkkmww.....",
			".....wwmkkkkwwwwkkkkmww.....",
			".....wwmkkkkkkkkkkkkmww.....",
			".....wwwmkkkkkkkkkkmwww.....",
			"....wwwwwwkkkkkkkkwwwwww....",
			"...wwwwwwwggggggggwwwwwww...",
			"...wwwwwwwggwwwwggwwwwwww...",
			"..wwwwwwwwwwwwwwwwwwwwwwww..",
			"..wwwwwwwwwwwwwwwwwwwwwwww..",
			"............................",
			"............................",
			"............................",
			"............................",
			"............................",
			"............................",
			"............................",
			"............................",
			"............................",
		],
		"banker": [
			"............................",
			"............................",
			"........llllllllllll........",
			".......llllllllllllll.......",
			"......llllllllllllllll......",
			"......gggggggggggggggg......",
			"..llllllllllllllllllllllll..",
			"......ssssssssssssssss......",
			"......ssskkssssssgggss......",
			"......ssskksssssgccgss......",
			"......sssssssssssgggss......",
			".......ssshhhhhhhhsgss......",
			"........ssshwwwwhssgss......",
			".........ssssssssssg........",
			".......llllwwwwwwllll.......",
			"......lllllwwrrwwlllll......",
			".....llllllwrrrrwllllll.....",
			"....lllllllLwwwwLlllllll....",
			"...llllllllLLggLLllllllll...",
			"..lllllllllLLllLLlllllllll..",
			"............................",
			"............................",
			"............................",
			"............................",
			"............................",
			"............................",
			"............................",
			"............................",
		],
		"general": [
			"............................",
			"............................",
			"......HHHHHHHHHHHHHHHH......",
			".....HHHhhhhhrrhhhhhHHH.....",
			".....HHHhhhhrrrrhhhhHHH.....",
			".....HHHhhhhhrrhhhhhHHH.....",
			".....HHssssssssssssssHH.....",
			".....HHsskksssssskkssHH.....",
			".....HHssssssssssssssHH.....",
			".....HHssddddddddddssHH.....",
			"......HsshhhhhhhhhhssH......",
			".......sshhhhhhhhhhss.......",
			"........ssssssssssss........",
			"......rrrrllllllllrrrr......",
			".....gggggllwwwwllggggg.....",
			"....llllllLLwggwLLllllll....",
			"...lllllllLLllllLLlllllll...",
			"..llllllllLLllllLLllllllll..",
			"............................",
			"............................",
			"............................",
			"............................",
			"............................",
			"............................",
			"............................",
			"............................",
			"............................",
			"............................",
		],
		"ai": [
			"............................",
			"............................",
			".........hhhhhhhhhh.........",
			".......hhHHHHHHHHHHhh.......",
			"......hHkkkkkkkkkkkkHh......",
			".....hHkcccccccccccckHh.....",
			".....hHkcwwwwwwwwwwckHh.....",
			".....hHkcwccccccccwckHh.....",
			".....hHkcwcwwwwwwcwckHh.....",
			".....hHkcwccccccccwckHh.....",
			".....hHkcwwwwwwwwwwckHh.....",
			".....hHkcccccccccccckHh.....",
			"......hHkkkkkkkkkkkkHh......",
			".......hhHHHHHHHHHHhh.......",
			".........hhhhcchhhh.........",
			".......hhhhhhcchhhhhh.......",
			"......hHHHHhhcchhHHHHh......",
			".....hHHHHHccccccHHHHHh.....",
			"....hHHHHHHhHHHHhHHHHHHh....",
			"............................",
			"............................",
			"............................",
			"............................",
			"............................",
			"............................",
			"............................",
			"............................",
			"............................",
		],
		"dealer": [
			"............................",
			"............................",
			"........aaaaaaaaaaaa........",
			".......aaaaaaaaaaaaaa.......",
			"......llllllllllllllll......",
			".....llllllllllllllllll.....",
			"......ssssssssssssssss......",
			"......ssskksssssskksss......",
			"......ssskksssssskksss......",
			"......ssssssssssssssss......",
			".......sssddddddddsss.......",
			"........ssswwwwwwsss........",
			".........ssssssssss.........",
			".......llllwwwwwwllll.......",
			"......lllllwwaawwlllll......",
			".....llllllwaaaawllllll.....",
			".....llllllwwaawwllllll.....",
			"....lllllllLwwwwLlllllll....",
			"....lllllllLLwwLLlllllll....",
			"...llllllllLLggLLllllllll...",
			"...llllllllLLllLLllllllll...",
			"..lllllllllLLllLLlllllllll..",
			"..lllllllllLLllLLlllllllll..",
			"............................",
			"............................",
			"............................",
			"............................",
			"............................",
		],
		# TROPHY (Brass & Gold Engraved Chalice)
		"trophy": [
			"............................",
			"............................",
			"......gggggggggggggggg......",
			"....gggwwwgggggggggggggg....",
			"...gg.ggwwgggggggggggg.gg...",
			"...gg..ggwggggggggggg..gg...",
			"...gg..gggggggggggggg..gg...",
			"....gg.gggggggggggggg.gg....",
			".....gggggggggggggggggg.....",
			".......gggggggggggggg.......",
			"........ggggGGGGgggg........",
			"..........gggGGggg..........",
			"...........ggGGgg...........",
			"...........ggGGgg...........",
			"...........ggGGgg...........",
			"..........gggGGggg..........",
			"........gggggGGggggg........",
			".......gggggggggggggg.......",
			"......GGGGGGGGGGGGGGGG......",
			"......kkkkkkkkkkkkkkkk......",
			"............................",
			"............................",
			"............................",
			"............................",
			"............................",
			"............................",
			"............................",
			"............................",
		],
	}

	var g: Array = grids.get(id, grids["dealer"])
	# Frank Ocean's Blonde portrait fills the full tiled frame, so auto_outline=false keeps tiles crisp!
	var use_outline := (id != "frank_aqua")
	var tex := render_grid(g, pal, use_outline)
	_cache[key] = tex
	return tex
