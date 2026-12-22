class_name BossPortraits
extends RefCounted

# ==============================================================================
# BOXCARS 0.1 — 21 Non-Human Humanoid Pixel-Art Boss Entities (28x28)
# Surreal masked idols, haloed marble seraphs, horned shadow entities, geometric
# blindfolded automatons, and cosmic eclipse-headed theological figures!
# ==============================================================================

static var _cache: Dictionary = {}


static func get_boss_texture(boss_id: String) -> ImageTexture:
	if _cache.has(boss_id):
		return _cache[boss_id]

	var bdef := GameData.get_boss(boss_id)
	var group: String = str(bdef.get("group", "HEAVENLY"))
	var accent: Color = bdef.get("accent", Color("#F5B841"))
	var neon: Color = bdef.get("neon", Color("#4FE3FF"))
	var bg: Color = (bdef.get("base", Color("#1D2E4F")) as Color).darkened(0.35)

	var img := Image.create(28, 28, false, Image.FORMAT_RGBA8)
	img.fill(bg)

	# Subtle dark inner vignette frame
	for i in range(28):
		img.set_pixel(i, 0, bg.darkened(0.45))
		img.set_pixel(i, 27, bg.darkened(0.45))
		img.set_pixel(0, i, bg.darkened(0.45))
		img.set_pixel(27, i, bg.darkened(0.45))

	match group:
		"HEAVENLY":
			_draw_heavenly_entity(img, boss_id, accent, neon)
		"SIN":
			_draw_sin_entity(img, boss_id, accent, neon)
		"CARDINAL":
			_draw_cardinal_entity(img, boss_id, accent, neon)
		"THEOLOGICAL":
			_draw_theological_entity(img, boss_id, accent, neon)
		_:
			_draw_theological_entity(img, boss_id, accent, neon)

	var tex := ImageTexture.create_from_image(img)
	_cache[boss_id] = tex
	return tex


static func _px(img: Image, x: int, y: int, c: Color) -> void:
	if x >= 1 and x <= 26 and y >= 1 and y <= 26:
		img.set_pixel(x, y, c)


static func _rect(img: Image, x0: int, y0: int, w: int, h: int, c: Color) -> void:
	for y in range(y0, y0 + h):
		for x in range(x0, x0 + w):
			_px(img, x, y, c)


static func _draw_shoulders(img: Image, col: Color, trim: Color, ink: Color, y_top: int = 19) -> void:
	for y in range(y_top, 27):
		var spread := mini(11, 6 + (y - y_top))
		for x in range(14 - spread, 14 + spread):
			if x == 14 - spread or x == 13 + spread or y == y_top:
				_px(img, x, y, ink)
			elif y == y_top + 1:
				_px(img, x, y, trim)
			else:
				_px(img, x, y, col if (x + y) % 5 != 0 else col.darkened(0.12))


# 1. HEAVENLY VIRTUES — Alabaster/Marble Veiled Seraph Humanoids w/ Geometric Halos
static func _draw_heavenly_entity(img: Image, bid: String, acc: Color, neon: Color) -> void:
	var ink := Color("#121520")
	var marble := Color("#EFEAE0")
	var marble_sh := Color("#BEB6A8")
	var robe := acc.darkened(0.55)
	var gold := Color("#F5C84B")

	# Luminous celestial halo behind head
	for a in range(24):
		var ang := float(a) * TAU / 24.0
		var hx := int(round(13.5 + cos(ang) * 9.5))
		var hy := int(round(10.5 + sin(ang) * 8.0))
		_px(img, hx, hy, gold if a % 2 == 0 else acc)

	# Winged / draped shoulders
	_draw_shoulders(img, robe, gold, ink, 19)
	# Wing tips
	for i in range(4):
		_px(img, 3 + i, 18 - i, marble)
		_px(img, 24 - i, 18 - i, marble)
		_px(img, 4 + i, 19 - i, acc)
		_px(img, 23 - i, 19 - i, acc)

	# Elongated blank marble mask head (non-humanoid features — pure statue/idol!)
	for y in range(6, 19):
		var hw := 4 if (y >= 8 and y <= 14) else (3 if (y == 7 or y == 15 or y == 16) else 2)
		for x in range(14 - hw, 14 + hw):
			if x == 14 - hw or x == 13 + hw or y == 6 or y == 18:
				_px(img, x, y, ink)
			elif x >= 15:
				_px(img, x, y, marble_sh)
			else:
				_px(img, x, y, marble)

	# Unique non-human mask motif per Heavenly Virtue!
	match bid:
		"charity":
			# Glowing heart-diamond split mask + double halo star
			_rect(img, 12, 10, 4, 4, neon)
			_px(img, 13, 11, Color("#FFFFFF")); _px(img, 14, 11, Color("#FFFFFF"))
			_px(img, 13, 3, gold); _px(img, 14, 3, gold)
		"kindness":
			# Soft curved teal crescent visor across featureless face
			_rect(img, 10, 11, 8, 2, neon)
			_px(img, 11, 13, acc); _px(img, 16, 13, acc)
		"patience":
			# Hourglass carved vertically down alabaster face
			_rect(img, 12, 9, 4, 1, gold); _rect(img, 13, 10, 2, 3, neon); _rect(img, 12, 13, 4, 1, gold)
		"diligence":
			# Stacked 3-bar golden visor eyes (clockwork seraph)
			_rect(img, 11, 9, 6, 1, gold); _rect(img, 11, 11, 6, 1, neon); _rect(img, 11, 13, 6, 1, gold)
		"temperance":
			# Split Yin-Yang vertical face (ivory left / ice-blue right)
			for y in range(7, 18):
				for x in range(14, 18):
					if img.get_pixel(x, y) != ink: _px(img, x, y, acc)
			_px(img, 11, 11, ink); _px(img, 16, 11, Color("#FFFFFF"))
		"humility":
			# Bowed blank shroud with single horizontal gold bar across eyes
			_rect(img, 9, 10, 10, 2, ink)
			_rect(img, 10, 11, 8, 1, gold)
		"chastity":
			# Tall twin-pointed diamond crown + pale starlight vertical slit
			_rect(img, 13, 4, 2, 3, Color("#FFFFFF"))
			_rect(img, 13, 9, 2, 6, neon)


# 2. SEVEN SINS — Horned Obsidian/Crimson Masked Shadow Humanoids
static func _draw_sin_entity(img: Image, bid: String, acc: Color, neon: Color) -> void:
	var ink := Color("#0B070B")
	var dark := Color("#241926")
	var mask := Color("#3D2430")
	var horn := acc

	_draw_shoulders(img, Color("#1A111A"), acc.darkened(0.25), ink, 19)

	# Sharp horned silhouette (distinct per Sin!)
	for i in range(6):
		_px(img, 8 - i / 2, 8 - i, horn)
		_px(img, 19 + i / 2, 8 - i, horn)
		_px(img, 9 - i / 2, 8 - i, ink)
		_px(img, 18 + i / 2, 8 - i, ink)

	# Angular obsidian idol head
	for y in range(7, 19):
		var hw := 5 if (y >= 9 and y <= 14) else (4 if (y == 8 or y == 15) else 3)
		for x in range(14 - hw, 14 + hw):
			if x == 14 - hw or x == 13 + hw or y == 7 or y == 18:
				_px(img, x, y, ink)
			else:
				_px(img, x, y, mask if x < 14 else dark)

	# Unique glowing non-human Sin visage!
	match bid:
		"greed":
			# Gilded crown + twin hollow glowing coin eyes + dripping gold jaw
			_rect(img, 10, 5, 8, 2, Color("#FDE047"))
			_rect(img, 10, 11, 2, 2, Color("#FDE047")); _rect(img, 16, 11, 2, 2, Color("#FDE047"))
			_px(img, 12, 16, Color("#FDE047")); _px(img, 15, 17, Color("#FDE047"))
		"envy":
			# Single wide toxic-emerald cyclops slit + sharp cheek tusks
			_rect(img, 10, 11, 8, 2, Color("#34D399"))
			_rect(img, 13, 10, 2, 4, Color("#A7F3D0"))
		"wrath":
			# Cracked burning crimson skull-mask w/ blazing vertical fissure
			_rect(img, 13, 8, 2, 9, Color("#EF4444"))
			_rect(img, 10, 11, 2, 2, Color("#FDE047")); _rect(img, 16, 11, 2, 2, Color("#FDE047"))
		"sloth":
			# Heavy drooping veiled hood w/ two dim vertical teardrop slits
			_rect(img, 9, 6, 10, 4, Color("#475569"))
			_rect(img, 11, 12, 1, 3, Color("#94A3B8")); _rect(img, 16, 12, 1, 3, Color("#94A3B8"))
		"pride":
			# High sunburst spikes + glowing violet regal mask
			_px(img, 13, 3, Color("#F5B841")); _px(img, 14, 3, Color("#F5B841"))
			_px(img, 10, 4, Color("#F5B841")); _px(img, 17, 4, Color("#F5B841"))
			_rect(img, 11, 10, 6, 2, Color("#C084FC"))
			_rect(img, 12, 14, 4, 1, Color("#F5B841"))
		"gluttony":
			# Wide furnace grate jaw glowing orange inside obsidian helm
			_rect(img, 10, 10, 2, 2, Color("#FB923C")); _rect(img, 16, 10, 2, 2, Color("#FB923C"))
			_rect(img, 10, 14, 8, 3, Color("#EF4444"))
			_px(img, 12, 15, ink); _px(img, 15, 15, ink)
		"lust":
			# Split-color theatre phantom mask (magenta/obsidian) + bright rose eye
			for y in range(8, 18):
				for x in range(14, 18):
					if img.get_pixel(x, y) != ink: _px(img, x, y, Color("#F472B6"))
			_rect(img, 10, 11, 2, 2, Color("#F472B6")); _rect(img, 16, 11, 2, 2, ink)


# 3. CARDINAL VIRTUES — Geometric Brass/Sapphire Sentinel Automatons
static func _draw_cardinal_entity(img: Image, bid: String, acc: Color, neon: Color) -> void:
	var ink := Color("#0E1320")
	var steel := Color("#4B5B78")
	var brass := Color("#E2A63B")

	_draw_shoulders(img, Color("#24314A"), brass, ink, 19)

	# Geometric diamond / hexagonal automaton head
	for y in range(6, 19):
		var hw := 5 if (y >= 9 and y <= 15) else 3
		for x in range(14 - hw, 14 + hw):
			if x == 14 - hw or x == 13 + hw or y == 6 or y == 18:
				_px(img, x, y, ink)
			else:
				_px(img, x, y, steel if y < 13 else steel.darkened(0.2))

	match bid:
		"prudence":
			# Three glowing cyan oracle eyes arranged in a triangle!
			_rect(img, 13, 8, 2, 2, neon)
			_rect(img, 10, 12, 2, 2, neon); _rect(img, 16, 12, 2, 2, neon)
			_rect(img, 12, 4, 4, 2, brass)
		"justice":
			# Golden blindfold band + floating scale pans beside head!
			_rect(img, 8, 10, 12, 3, brass)
			_rect(img, 3, 12, 4, 2, neon); _rect(img, 21, 12, 4, 2, neon)
			_px(img, 5, 11, brass); _px(img, 22, 11, brass)
		"fortitude":
			# Heavy crested iron-brass T-visor colossus
			_rect(img, 12, 3, 4, 3, brass)
			_rect(img, 10, 10, 8, 2, acc)
			_rect(img, 13, 12, 2, 5, acc)


# 4. THEOLOGICAL — Cosmic Eclipse-Headed Robed Entities
static func _draw_theological_entity(img: Image, bid: String, acc: Color, neon: Color) -> void:
	var ink := Color("#080512")
	var cowl := Color("#23163D")
	var void_c := Color("#0B0718")

	# Cosmic starry aura around entity
	_px(img, 4, 5, acc); _px(img, 23, 6, neon); _px(img, 5, 15, neon); _px(img, 22, 16, acc)

	_draw_shoulders(img, cowl, acc, ink, 19)

	# Deep pointed cosmic cowl housing a floating non-human eclipse/orb head!
	for y in range(4, 19):
		var hw := mini(6, 2 + (y - 4))
		for x in range(14 - hw, 14 + hw):
			if x == 14 - hw or x == 13 + hw or y == 4 or y == 18:
				_px(img, x, y, ink)
			elif abs(x - 13.5) > float(hw) - 1.8:
				_px(img, x, y, cowl)
			else:
				_px(img, x, y, void_c)

	match bid:
		"faith":
			# Floating golden-ringed blank mirror disk + vertical celestial cross
			_rect(img, 11, 9, 6, 6, acc)
			_rect(img, 12, 10, 4, 4, void_c)
			_rect(img, 13, 8, 2, 8, Color("#FFFFFF"))
		"hope":
			# Bright radiant cyan star-core floating inside the void hood
			_rect(img, 13, 9, 2, 6, neon); _rect(img, 11, 11, 6, 2, neon)
			_rect(img, 13, 11, 2, 2, Color("#FFFFFF"))
		"lucre":
			# Twin blazing gold coin-eyes + gilded scale crown over void face
			_rect(img, 10, 6, 8, 2, Color("#F5B841"))
			_rect(img, 10, 11, 3, 3, Color("#FDE047")); _px(img, 11, 12, ink)
			_rect(img, 15, 11, 3, 3, Color("#FDE047")); _px(img, 16, 12, ink)
		"despair":
			# Hollow violet-rimmed black-hole eclipse weeping luminous vertical tears
			_rect(img, 11, 9, 6, 6, Color("#C084FC"))
			_rect(img, 12, 10, 4, 4, ink)
			_rect(img, 11, 15, 1, 4, Color("#E64844")); _rect(img, 16, 15, 1, 4, Color("#E64844"))
