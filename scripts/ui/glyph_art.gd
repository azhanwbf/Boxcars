class_name GlyphArt
extends TextureRect

# ==============================================================================
# BOXCARS — Crisp Pixel-Art Sprite Display (TEXTURE_FILTER_NEAREST)
# Supports:
# - "phoenician": 32x32 square carved terracotta tablet w/ mini engraved pair dice
# - "rune": 32x32 square carved Elder Futhark Nordic Rune stone
# - "zodiac" / "zodiac_stamp": 64x32 6-world Zodiac stamp plaques w/ Edition styling
# - "starter_die": 32x32 custom Starter Die preview
# - "pack": 24x24 wax-sealed booster pack pouch / crate
# - "portrait" / "dealer": unique 28x28 character caricatures
# - "trophy": 28x28 brass chalice
# ==============================================================================

var art_kind: String = "zodiac"
var art_id: String = "aries"
var art_edition: String = ""
var primary_color: Color = Color("#E2A63B")
var secondary_color: Color = Color("#4FE3FF")
var animate_pulse: bool = false
var _t: float = 0.0


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED


func _ready() -> void:
	set_process(animate_pulse)


func setup(kind: String, id: String, col_a: Color = Color("#E2A63B"), col_b: Color = Color("#4FE3FF"), anim: bool = false, edition: String = "") -> void:
	art_kind = kind
	art_id = id
	art_edition = edition
	primary_color = col_a
	secondary_color = col_b
	animate_pulse = anim
	set_process(anim)

	match kind:
		"phoenician":
			texture = PixelSprites.get_descriptive_tablet_texture(id, col_a, col_b)
		"zodiac", "zodiac_stamp":
			texture = ZodiacStamps.get_stamp_texture(id, edition)
		"rune":
			texture = NordicRuneArt.get_rune_texture(id)
		"starter_die":
			texture = StarterDiceArt.get_die_texture(6, id)
		"pack":
			texture = PixelSprites.get_pack_texture(id)
		"portrait":
			if PitBossPortraits.has_portrait(id):
				texture = PitBossPortraits.get_shopkeeper_texture(id, col_a, col_b)
			else:
				texture = PixelSprites.get_portrait_texture(id, col_a)
		"boss":
			texture = BossPortraits.get_boss_texture(id)
		"dealer":
			if PitBossPortraits.has_portrait(id):
				texture = PitBossPortraits.get_pit_boss_texture(id, _venue_base_for_emblem(id), col_a, col_b)
			else:
				var mapped := _map_dealer_portrait(id)
				texture = PixelSprites.get_portrait_texture(mapped, col_a)
		"trophy":
			texture = PixelSprites.get_portrait_texture("trophy", col_a)
		_:
			texture = ZodiacStamps.get_stamp_texture("aries", edition)


func _venue_base_for_emblem(emblem: String) -> Color:
	for v in GameData.STANDARD_VENUES:
		if str(v.get("emblem", "")) == emblem:
			return v.get("base", Color("#1E6146"))
	return Color("#1E6146")


func _map_dealer_portrait(emblem: String) -> String:
	match emblem:
		"orion": return "orion"
		"debt_collector": return "debt_collector"
		"smuggler", "foreman", "lord", "mariachi": return "smuggler"
		"aunt", "madame", "showgirl": return "aunt"
		"banker", "aristocrat", "triad": return "banker"
		"sheikh", "ancient": return "sheikh"
		"hacker", "gamer", "architect", "algorithm": return "hacker"
		"general", "explorer": return "general"
		"ai": return "ai"
		_: return "dealer"


func _process(delta: float) -> void:
	_t += delta
	pivot_offset = size * 0.5
	rotation = sin(_t * 2.4) * 0.05
