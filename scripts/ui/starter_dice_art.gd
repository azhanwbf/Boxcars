class_name StarterDiceArt
extends RefCounted

# ==============================================================================
# BOXCARS — 15 Handcrafted 32x32 Pixel-Art Starter Dice (+ Dealer & Orion)
# Each die has distinct corner cuts/bevels, materials, stripes, and pip geometry!
# ==============================================================================

static var _cache: Dictionary = {}

# 5x7 Pixel Roman Numerals I - VI for Chrono Die!
const ROMANS := {
	1: ["..#..", "..#..", "..#..", "..#..", "..#..", "..#..", "..#.."],
	2: [".#.#.", ".#.#.", ".#.#.", ".#.#.", ".#.#.", ".#.#.", ".#.#."],
	3: ["#.#.#", "#.#.#", "#.#.#", "#.#.#", "#.#.#", "#.#.#", "#.#.#"],
	4: ["#.###", "#.#.#", "#.#.#", "#.#.#", "#.#.#", "#..#.", "#..#."],
	5: ["#...#", "#...#", "#...#", "#...#", ".#.#.", ".#.#.", "..#.."],
	6: ["#...#.#", "#...#.#", "#...#.#", "#...#.#", ".#.#..#", ".#.#..#", "..#...#"],
}


static func get_die_texture(face: int, theme: String = "ivory") -> ImageTexture:
	var f := clampi(face, 1, 6)
	var th := "ivory" if theme == "player" else theme
	var key := "sdie_%s_%d" % [th, f]
	if _cache.has(key):
		return _cache[key]

	var img := Image.create(32, 32, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))

	match th:
		"dealer":
			_draw_standard_die(img, f, Color("#3E4352"), Color("#2B2F3B"), Color("#1C1F28"), Color("#111319"), Color("#F6EFE0"), Color("#F04E45"), "round", "dot")
		"orion":
			_draw_standard_die(img, f, Color("#39315C"), Color("#241F3E"), Color("#151126"), Color("#0D0A18"), Color("#4FE3FF"), Color("#F5B841"), "sharp", "diamond")
		"brass":
			_draw_standard_die(img, f, Color("#FDE08D"), Color("#E2A63B"), Color("#A66E1B"), Color("#2B1A08"), Color("#3B210B"), Color("#3B210B"), "bevel", "dot")
			_add_diagonal_sheen(img, Color("#FFF7D6"), 0.35)
		"obsidian":
			_draw_standard_die(img, f, Color("#342A48"), Color("#14111D"), Color("#09070F"), Color("#040308"), Color("#C084FC"), Color("#E879F9"), "sharp", "dot")
			_add_diagonal_sheen(img, Color("#7E5BEF"), 0.22)
		"bone":
			_draw_standard_die(img, f, Color("#EAE4D6"), Color("#D6CEBE"), Color("#ACA392"), Color("#221E1B"), Color("#C92A32"), Color("#C92A32"), "chipped", "dot")
			_add_bone_pores(img, Color("#968D7D"))
		"jade":
			_draw_standard_die(img, f, Color("#40B57A"), Color("#1E7B50"), Color("#114D32"), Color("#092116"), Color("#F5C84B"), Color("#FDE047"), "round", "dot")
		"terracotta":
			_draw_standard_die(img, f, Color("#E38562"), Color("#BF5B3B"), Color("#873922"), Color("#2A120C"), Color("#F6EFE0"), Color("#F6EFE0"), "blunt", "square")
		"glass":
			_draw_glass_die(img, f)
		"chrono":
			_draw_chrono_die(img, f)
		"quartz":
			_draw_standard_die(img, f, Color("#FBCFE8"), Color("#F48FB1"), Color("#C25982"), Color("#3D1528"), Color("#FFFDF9"), Color("#FFFDF9"), "diamond", "diamond")
			_add_diagonal_sheen(img, Color("#FFFFFF"), 0.30)
		"amber":
			_draw_amber_die(img, f)
		"pyrite":
			_draw_standard_die(img, f, Color("#FEF08A"), Color("#EAB308"), Color("#A16207"), Color("#291A04"), Color("#18181B"), Color("#18181B"), "stepped", "square")
		"onyx":
			_draw_onyx_die(img, f)
		"lead":
			_draw_standard_die(img, f, Color("#94A3B8"), Color("#64748B"), Color("#475569"), Color("#1E293B"), Color("#CBD5E1"), Color("#CBD5E1"), "dented", "sunken")
		"chaos":
			_draw_chaos_die(img, f)
		"eclipse":
			_draw_eclipse_die(img, f)
		_:
			# 1. Ivory Die (clean casino baseline, rounded, black dots)
			_draw_standard_die(img, f, Color("#FFFDF5"), Color("#F4ECDA"), Color("#D4C7AC"), Color("#1A1B24"), Color("#1E202B"), Color("#1E202B"), "round", "dot")

	var tex := ImageTexture.create_from_image(img)
	_cache[key] = tex
	return tex


static func _corner_cut(x: int, y: int, shape: String) -> int:
	# Returns: 0 = outside, 1 = outline, 2 = inside
	if x < 1 or x > 30 or y < 1 or y > 30:
		return 0
	var dx := mini(x - 1, 30 - x)
	var dy := mini(y - 1, 30 - y)
	var s := dx + dy
	match shape:
		"sharp":
			if x == 1 or x == 30 or y == 1 or y == 30:
				return 1
			return 2
		"bevel":
			if s < 2: return 0
			if x == 1 or x == 30 or y == 1 or y == 30 or s == 2: return 1
			return 2
		"diamond":
			if s < 5: return 0
			if x == 1 or x == 30 or y == 1 or y == 30 or s == 5: return 1
			return 2
		"stepped":
			if (dx < 2 and dy < 4) or (dy < 2 and dx < 4):
				if dx < 2 and dy < 2: return 0
				if (dx == 0 and dy < 4) or (dy == 0 and dx < 4): return 0
			if x == 1 or x == 30 or y == 1 or y == 30 or (dx == 2 and dy <= 3) or (dy == 2 and dx <= 3):
				if dx < 2 and dy < 2: return 0
				return 1
			return 2
		"chipped":
			if s < 3: return 0
			# Uneven weathered corner chips
			if (x <= 4 and y == 1) or (x == 30 and y >= 25 and y <= 27) or (x == 1 and y >= 10 and y <= 11):
				return 0
			if x == 1 or x == 30 or y == 1 or y == 30 or s == 3: return 1
			return 2
		"dented":
			if s < 4: return 0
			if (x >= 13 and x <= 16 and y == 1) or (x == 30 and y >= 15 and y <= 17):
				return 0
			if x == 1 or x == 30 or y == 1 or y == 30 or s == 4: return 1
			return 2
		"blunt":
			if s < 2: return 0
			if x == 1 or x == 30 or y == 1 or y == 30 or s == 2: return 1
			return 2
		_:
			# standard rounded
			if s < 3: return 0
			if x == 1 or x == 30 or y == 1 or y == 30 or s == 3: return 1
			return 2


static func _draw_standard_die(img: Image, face: int, hi: Color, mid: Color, lo: Color, rim: Color, pip_col: Color, ace_col: Color, shape: String, pip_style: String) -> void:
	var bevel_w := 4 if shape == "blunt" else 3
	for y in range(1, 31):
		for x in range(1, 31):
			var st := _corner_cut(x, y, shape)
			if st == 0: continue
			if st == 1:
				img.set_pixel(x, y, rim)
			elif y >= 31 - bevel_w or x >= 31 - (bevel_w - 1):
				img.set_pixel(x, y, lo)
			elif y <= bevel_w or x <= bevel_w:
				img.set_pixel(x, y, hi)
			else:
				img.set_pixel(x, y, mid)
	_draw_pips(img, face, pip_col, ace_col, hi, pip_style)


static func _draw_glass_die(img: Image, face: int) -> void:
	var rim := Color("#EAF7FF")
	var outer := Color("#2B5C78")
	var hi := Color("#BCE7FF", 0.92)
	var mid := Color("#76C4EB", 0.78)
	var lo := Color("#4690BA", 0.85)
	for y in range(1, 31):
		for x in range(1, 31):
			var st := _corner_cut(x, y, "bevel")
			if st == 0: continue
			if st == 1:
				img.set_pixel(x, y, outer)
			elif x == 2 or x == 29 or y == 2 or y == 29:
				img.set_pixel(x, y, rim)
			elif abs((x - y) - 4) <= 2 or abs((x - y) + 7) <= 1:
				img.set_pixel(x, y, hi)
			elif y >= 27 or x >= 27:
				img.set_pixel(x, y, lo)
			else:
				img.set_pixel(x, y, mid)
	_draw_pips(img, face, Color("#FFFFFF"), Color("#FFFFFF"), Color("#D8F3FF"), "dot")


static func _draw_chrono_die(img: Image, face: int) -> void:
	var rim := Color("#24150A")
	var hi := Color("#DDA15E")
	var mid := Color("#A96B32")
	var lo := Color("#6D411A")
	# Notched gear-like rim!
	for y in range(1, 31):
		for x in range(1, 31):
			var edge := (x == 1 or x == 30 or y == 1 or y == 30)
			if edge and ((x + y) % 4 == 0):
				continue # gear notch cutouts!
			var dx := mini(x - 1, 30 - x)
			var dy := mini(y - 1, 30 - y)
			if dx + dy < 2:
				continue
			if edge or x == 2 or x == 29 or y == 2 or y == 29:
				img.set_pixel(x, y, rim if edge else hi)
			elif y >= 27 or x >= 27:
				img.set_pixel(x, y, lo)
			elif y <= 4 or x <= 4:
				img.set_pixel(x, y, hi)
			else:
				img.set_pixel(x, y, mid)
	# Cream Roman Numeral centered!
	var grid: Array = ROMANS.get(face, ROMANS[1])
	var gh := grid.size()
	var gw := (grid[0] as String).length()
	var ox := int((32 - gw * 2) / 2)
	var oy := int((32 - gh * 2) / 2)
	for gy in range(gh):
		var row: String = grid[gy]
		for gx in range(gw):
			if row[gx] == '#':
				for dy in range(2):
					for dx in range(2):
						img.set_pixel(ox + gx * 2 + dx + 1, oy + gy * 2 + dy + 1, Color("#3B210B"))
						img.set_pixel(ox + gx * 2 + dx, oy + gy * 2 + dy, Color("#FAF0D7"))


static func _draw_amber_die(img: Image, face: int) -> void:
	_draw_standard_die(img, face, Color("#FDE08D"), Color("#E68A1E"), Color("#A8520D"), Color("#2E1405"), Color("#3A1A06"), Color("#3A1A06"), "round", "dot")
	# Translucent honey glow + dark fossil inclusion speck near center!
	for y in range(11, 20):
		for x in range(11, 20):
			var d := Vector2(x - 15.5, y - 15.5).length()
			if d < 3.6 and img.get_pixel(x, y) == Color("#E68A1E"):
				img.set_pixel(x, y, Color("#F5A623"))
	# Fossil speck (avoid overwriting pip if ace)
	if face != 1:
		img.set_pixel(15, 16, Color("#592708"))
		img.set_pixel(16, 15, Color("#73340B"))
		img.set_pixel(14, 15, Color("#73340B"))


static func _draw_onyx_die(img: Image, face: int) -> void:
	_draw_standard_die(img, face, Color("#40424A"), Color("#24262C"), Color("#15161A"), Color("#0B0C0F"), Color("#FFFFFF"), Color("#FFFFFF"), "round", "dot")
	# Crisp white horizontal center band across cube (behind pips -> redraw pips on top!)
	for x in range(2, 30):
		img.set_pixel(x, 14, Color("#D9DCE3"))
		img.set_pixel(x, 15, Color("#FFFFFF"))
		img.set_pixel(x, 16, Color("#D9DCE3"))
	_draw_pips(img, face, Color("#FFFFFF"), Color("#FFFFFF"), Color("#CBD5E1"), "dot", Color("#111217"))


static func _draw_chaos_die(img: Image, face: int) -> void:
	var rim := Color("#160D1C")
	for y in range(1, 31):
		for x in range(1, 31):
			var st := _corner_cut(x, y, "round")
			if st == 0: continue
			if st == 1:
				img.set_pixel(x, y, rim)
				continue
			var is_mag := (x + y < 31)
			var hi := Color("#F472B6") if is_mag else Color("#67E8F9")
			var mid := Color("#DB2777") if is_mag else Color("#06B6D4")
			var lo := Color("#9D174D") if is_mag else Color("#0E7490")
			if y >= 27 or x >= 28:
				img.set_pixel(x, y, lo)
			elif y <= 3 or x <= 3:
				img.set_pixel(x, y, hi)
			else:
				img.set_pixel(x, y, mid)
	# Alternating white/yellow pips!
	var centers := _pip_centers(face)
	for i in range(centers.size()):
		var c: Vector2i = centers[i]
		var col := Color("#FFFFFF") if (i % 2 == 0) else Color("#FDE047")
		_paint_pip(img, c.x, c.y, 3 if face == 1 else 2, col, Color("#FFFFFF"), "dot", Color("#160D1C"))


static func _draw_eclipse_die(img: Image, face: int) -> void:
	var rim := Color("#120E0A")
	for y in range(1, 31):
		for x in range(1, 31):
			var st := _corner_cut(x, y, "round")
			if st == 0: continue
			if st == 1:
				img.set_pixel(x, y, rim)
				continue
			var is_left := (x < 16)
			var hi := Color("#2B2838") if is_left else Color("#FEF08A")
			var mid := Color("#14121C") if is_left else Color("#EAB308")
			var lo := Color("#09080E") if is_left else Color("#A16207")
			if y >= 27 or x >= 28:
				img.set_pixel(x, y, lo)
			elif y <= 3 or x <= 3:
				img.set_pixel(x, y, hi)
			else:
				img.set_pixel(x, y, mid)
	# Gold dots on black left side / black dots on gold right side!
	var centers := _pip_centers(face)
	for c in centers:
		var v: Vector2i = c
		var rad := 3 if face == 1 else 2
		if v.x < 15:
			_paint_pip(img, v.x, v.y, rad, Color("#F5C84B"), Color("#FEF08A"), "dot")
		elif v.x > 16:
			_paint_pip(img, v.x, v.y, rad, Color("#14121C"), Color("#4B455E"), "dot")
		else:
			# Split center pip!
			for py in range(v.y - rad, v.y + rad + 1):
				for px in range(v.x - rad, v.x + rad + 1):
					if absi(px - v.x) == rad and absi(py - v.y) == rad: continue
					img.set_pixel(px, py, Color("#F5C84B") if px < 16 else Color("#14121C"))


static func _add_diagonal_sheen(img: Image, col: Color, strength: float) -> void:
	for y in range(4, 27):
		for x in range(4, 27):
			if abs((x + y) - 22) <= 1 or abs((x + y) - 27) == 0:
				var cur := img.get_pixel(x, y)
				if cur.a > 0.5:
					img.set_pixel(x, y, cur.lerp(col, strength))


static func _add_bone_pores(img: Image, col: Color) -> void:
	var pts := [Vector2i(6, 15), Vector2i(13, 6), Vector2i(24, 14), Vector2i(18, 24), Vector2i(7, 23), Vector2i(23, 7)]
	for p in pts:
		img.set_pixel(p.x, p.y, col)


static func _pip_centers(face: int) -> Array:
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


static func _draw_pips(img: Image, face: int, pip_col: Color, ace_col: Color, body_hi: Color, style: String, outline_col: Color = Color(0, 0, 0, 0)) -> void:
	var centers := _pip_centers(face)
	var is_ace := (face == 1)
	for c in centers:
		var v: Vector2i = c
		var col := ace_col if is_ace else pip_col
		_paint_pip(img, v.x, v.y, 3 if is_ace else 2, col, body_hi, style, outline_col)


static func _paint_pip(img: Image, cx: int, cy: int, rad: int, col: Color, hi: Color, style: String, outline: Color = Color(0, 0, 0, 0)) -> void:
	for py in range(cy - rad - 1, cy + rad + 2):
		for px in range(cx - rad - 1, cx + rad + 2):
			if px < 2 or px > 29 or py < 2 or py > 29: continue
			var ox := absi(px - cx)
			var oy := absi(py - cy)
			var inside := false
			match style:
				"square":
					inside = (ox <= rad and oy <= rad)
				"diamond":
					inside = (ox + oy <= rad)
				_:
					inside = (ox <= rad and oy <= rad and not (ox == rad and oy == rad))
			if inside:
				if style == "sunken" and (py == cy - rad or px == cx - rad):
					img.set_pixel(px, py, Color("#334155"))
				elif py == cy + rad or px == cx + rad:
					img.set_pixel(px, py, col.darkened(0.22))
				else:
					img.set_pixel(px, py, col)
			elif outline.a > 0.1:
				# Optional crisp 1px pip outline (e.g. Onyx white dots over white band)
				var near := (ox <= rad + 1 and oy <= rad + 1 and ox + oy <= rad * 2)
				if near and ox + oy <= rad + 2:
					if img.get_pixel(px, py) == Color("#FFFFFF") or img.get_pixel(px, py) == Color("#D9DCE3"):
						img.set_pixel(px, py, outline)
	if style != "sunken" and cx - 1 >= 2 and cy - 1 >= 2:
		img.set_pixel(cx - 1, cy - 1, col.lightened(0.28))
	if cy + rad + 1 < 27 and style == "dot":
		img.set_pixel(cx, cy + rad + 1, hi)
