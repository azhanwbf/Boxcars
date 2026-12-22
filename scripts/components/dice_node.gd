class_name DiceNode
extends Control

# ==============================================================================
# BOXCARS — 2.5D Spring-Physics Pixel-Art Die (All 15 Starter Dice + Interactive)
# Supports Obsidian click-to-reroll, Amber click-to-freeze encasement, and Orion
# 3rd-die visual display!
# ==============================================================================

signal roll_finished()
signal die_clicked(slot_idx: int)

const DIE_SIZE := Vector2(112.0, 112.0)
const DICE_SHADER: Shader = preload("res://shaders/dice_3d_tilt.gdshader")

var die_size: Vector2 = DIE_SIZE
var face_value: int = 6
var slot_index: int = 0
var is_dealer: bool = false
var is_orion_boss: bool = false
var starter_theme: String = "ivory"
var is_frozen: bool = false
var is_blind: bool = false
var clickable_hint: bool = false
static var _blind_tex: ImageTexture = null

var _tilt: Vector2 = Vector2.ZERO
var _tilt_vel: Vector2 = Vector2.ZERO
var _target_tilt: Vector2 = Vector2.ZERO

var _scale_vec: Vector2 = Vector2.ONE
var _scale_vel: Vector2 = Vector2.ZERO
var _elevation: float = 0.0
var _spin_angle: float = 0.0
var _crit_glow: float = 0.0
var _crit_color: Color = Color("#F5B841")
var _flash: float = 0.0

var _is_rolling: bool = false
var _roll_elapsed: float = 0.0
var _roll_duration: float = 0.56
var _final_value: int = 1
var _flip_accum: float = 0.0
var _bounced_1: bool = false
var _bounced_2: bool = false
var _hovered: bool = false
var _last_drawn_elev: float = -1.0
var _last_shader_tilt: Vector2 = Vector2(99.0, 99.0)
var _last_shader_flash: float = -1.0
var _last_shader_crit: float = -1.0

var _die_sprite: TextureRect
var _shader_mat: ShaderMaterial
var _tag_lbl: Label


func _ready() -> void:
	custom_minimum_size = die_size
	size = die_size
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

	_shader_mat = ShaderMaterial.new()
	_shader_mat.shader = DICE_SHADER
	_shader_mat.set_shader_parameter("rect_size", die_size)

	_die_sprite = TextureRect.new()
	_die_sprite.size = die_size
	_die_sprite.pivot_offset = die_size * 0.5
	_die_sprite.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_die_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_die_sprite.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_die_sprite.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_die_sprite.material = _shader_mat
	add_child(_die_sprite)

	_tag_lbl = UITheme.make_label("", 12, Color("#FDE047"), HORIZONTAL_ALIGNMENT_CENTER, 2)
	_tag_lbl.size = Vector2(die_size.x, 18)
	_tag_lbl.position = Vector2(0, die_size.y - 16)
	_tag_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_tag_lbl.visible = false
	add_child(_tag_lbl)

	_refresh_texture()

	mouse_entered.connect(func() -> void: _hovered = true; set_process(true))
	mouse_exited.connect(func() -> void: _hovered = false; set_process(true))
	gui_input.connect(_on_gui_input)
	set_process(false)


func set_die_pixel_size(px: float) -> void:
	var ns := Vector2(px, px)
	if die_size == ns:
		return
	die_size = ns
	custom_minimum_size = die_size
	size = die_size
	if _die_sprite:
		_die_sprite.size = die_size
		_die_sprite.pivot_offset = die_size * 0.5
	if _shader_mat:
		_shader_mat.set_shader_parameter("rect_size", die_size)
	if _tag_lbl:
		_tag_lbl.size = Vector2(die_size.x, 18)
		_tag_lbl.position = Vector2(0, die_size.y - 16)
	queue_redraw()


func _on_gui_input(ev: InputEvent) -> void:
	if MobileUI.is_primary_press(ev):
		MobileUI.haptic(16)
		die_clicked.emit(slot_index)


func _theme_key() -> String:
	if is_orion_boss:
		return "orion"
	if not starter_theme.is_empty():
		return starter_theme
	return "dealer" if is_dealer else "ivory"


func _refresh_texture() -> void:
	if _die_sprite:
		if is_blind:
			_die_sprite.texture = _get_blind_texture()
		else:
			_die_sprite.texture = PixelSprites.get_die_texture(face_value, _theme_key())


static func _get_blind_texture() -> ImageTexture:
	if _blind_tex != null:
		return _blind_tex
	var img := Image.create(32, 32, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	var outline := Color("#0B0812")
	var body_hi := Color("#30254D")
	var body_mid := Color("#1E1636")
	var body_lo := Color("#120D22")
	var gold := Color("#F5B841")
	var gold_hi := Color("#FDE047")
	var band := Color("#4D3918")
	for y in range(2, 30):
		for x in range(2, 30):
			var corner := (x < 5 and y < 5 and (5 - x) + (5 - y) > 3) or (x > 26 and y < 5 and (x - 26) + (5 - y) > 3) or (x < 5 and y > 26 and (5 - x) + (y - 26) > 3) or (x > 26 and y > 26 and (x - 26) + (y - 26) > 3)
			if corner: continue
			if x == 2 or x == 29 or y == 2 or y == 29:
				img.set_pixel(x, y, outline)
			elif x == 3 or x == 28 or y == 3 or y == 28:
				img.set_pixel(x, y, gold if (y < 16 or x < 16) else band)
			elif y == 14 or y == 17:
				img.set_pixel(x, y, gold)
			elif y == 15 or y == 16:
				img.set_pixel(x, y, band)
			elif y < 10:
				img.set_pixel(x, y, body_hi)
			elif y > 23:
				img.set_pixel(x, y, body_lo)
			else:
				img.set_pixel(x, y, body_mid)
	# Crisp golden "?" glyph centered on the veiled die
	var q_rows := [
		"..XXXX..",
		".XX..XX.",
		".XX..XX.",
		".....XX.",
		"....XX..",
		"...XX...",
		"...XX...",
		"........",
		"...XX...",
		"...XX...",
	]
	for ry in range(q_rows.size()):
		var row: String = q_rows[ry]
		for rx in range(row.length()):
			if row[rx] == "X":
				var px := 12 + rx
				var py := 11 + ry
				img.set_pixel(px + 1, py + 1, outline)
				img.set_pixel(px, py, gold_hi if ry < 5 else gold)
	_blind_tex = ImageTexture.create_from_image(img)
	return _blind_tex


func set_blind(active: bool) -> void:
	if is_blind == active:
		return
	is_blind = active
	_refresh_texture()
	queue_redraw()


func configure(dealer: bool, orion: bool = false, theme_id: String = "") -> void:
	var resolved_theme := theme_id if not theme_id.is_empty() else ("dealer" if dealer else "ivory")
	if is_dealer == dealer and is_orion_boss == orion and starter_theme == resolved_theme and _die_sprite and _die_sprite.texture != null:
		return
	is_dealer = dealer
	is_orion_boss = orion
	starter_theme = resolved_theme
	_refresh_texture()
	queue_redraw()


func set_frozen(active: bool) -> void:
	if is_frozen == active:
		return
	is_frozen = active
	if _tag_lbl:
		_tag_lbl.visible = active or clickable_hint
		if active:
			_tag_lbl.text = "AMBER"
			_tag_lbl.add_theme_color_override("font_color", Color("#F59E0B"))
	queue_redraw()


func set_clickable_hint(active: bool, txt: String = "REROLL?") -> void:
	if clickable_hint == active and (not active or (_tag_lbl and _tag_lbl.text == txt)):
		return
	clickable_hint = active
	if _tag_lbl:
		_tag_lbl.visible = active or is_frozen
		if active:
			_tag_lbl.text = txt
			_tag_lbl.add_theme_color_override("font_color", Color("#E879F9"))
		elif is_frozen:
			_tag_lbl.text = "AMBER"
			_tag_lbl.add_theme_color_override("font_color", Color("#F59E0B"))
	if active:
		set_process(true)
	queue_redraw()


func set_face(val: int, with_morph_flash: bool = false) -> void:
	var clamped := clampi(val, 1, 6)
	if face_value == clamped and not with_morph_flash and _die_sprite and _die_sprite.texture != null:
		return
	face_value = clamped
	if with_morph_flash:
		_flash = 1.0
		_scale_vec = Vector2(1.24, 0.80)
		_scale_vel = Vector2.ZERO
		_tilt_vel += Vector2(randf_range(-4.0, 4.0), randf_range(-4.0, 4.0))
		set_process(true)
	_refresh_texture()


func set_crit(active: bool, col: Color = Color("#F5B841")) -> void:
	_crit_glow = 1.0 if active else 0.0
	_crit_color = col
	if active:
		_flash = 0.85
		_scale_vec = Vector2(1.18, 1.18)
		set_process(true)
	if _shader_mat:
		_last_shader_crit = _crit_glow
		_shader_mat.set_shader_parameter("crit_glow", _crit_glow)
		_shader_mat.set_shader_parameter("crit_color", _crit_color)


func roll_to(target_val: int, delay: float = 0.0, duration: float = 0.56) -> void:
	_final_value = clampi(target_val, 1, 6)
	_roll_duration = duration
	_roll_elapsed = -delay
	_is_rolling = true
	_bounced_1 = false
	_bounced_2 = false
	_flip_accum = 0.0
	_crit_glow = 0.0
	if _shader_mat:
		_last_shader_crit = 0.0
		_shader_mat.set_shader_parameter("crit_glow", 0.0)
	set_process(true)


func punch(intensity: float = 1.0) -> void:
	_scale_vec = Vector2(1.0 + 0.18 * intensity, 1.0 - 0.14 * intensity)
	_tilt_vel += Vector2(randf_range(-3.0, 3.0), randf_range(-3.0, 3.0)) * intensity
	_flash = 0.55 * intensity
	set_process(true)


func _process(delta: float) -> void:
	var dt := minf(delta, 0.05)

	if _is_rolling:
		_roll_elapsed += dt
		if _roll_elapsed >= 0.0:
			var t := clampf(_roll_elapsed / _roll_duration, 0.0, 1.0)
			if t < 0.58:
				var u := t / 0.58
				_elevation = sin(u * PI) * 52.0
				_spin_angle = lerpf(-0.42, 0.24, u) * sin(u * PI * 2.5)
				_target_tilt = Vector2(cos(u * TAU * 2.2), sin(u * TAU * 1.9)) * 0.34
				_flip_accum += dt
				if _flip_accum >= 0.055:
					_flip_accum = 0.0
					face_value = randi_range(1, 6)
					_refresh_texture()
			elif t < 0.84:
				if not _bounced_1:
					_bounced_1 = true
					face_value = _final_value
					_refresh_texture()
					_scale_vec = Vector2(1.24, 0.78)
					_scale_vel = Vector2.ZERO
					_flash = 0.35
					AudioEngine.play_dice_bounce(1.0)
					MobileUI.haptic(20)
				var u := (t - 0.58) / 0.26
				_elevation = sin(u * PI) * 16.0
				_spin_angle = sin(u * PI) * 0.12
				_target_tilt = Vector2(cos(u * PI), -sin(u * PI)) * 0.18
			else:
				if not _bounced_2:
					_bounced_2 = true
					_scale_vec = Vector2(1.10, 0.90)
					_scale_vel = Vector2.ZERO
					AudioEngine.play_dice_bounce(0.45)
				var u := (t - 0.84) / 0.16
				_elevation = sin(u * PI) * 5.0
				_spin_angle = lerpf(_spin_angle, 0.0, dt * 18.0)
				_target_tilt = Vector2.ZERO

			if t >= 1.0:
				_is_rolling = false
				_elevation = 0.0
				_spin_angle = 0.0
				face_value = _final_value
				_refresh_texture()
				roll_finished.emit()
	else:
		_elevation = lerpf(_elevation, 0.0, dt * 15.0)
		_spin_angle = lerpf(_spin_angle, 0.0, dt * 12.0)
		if _hovered:
			var local_m := get_local_mouse_position()
			var norm := ((local_m / die_size) - Vector2(0.5, 0.5)) * 2.0
			_target_tilt = norm.clamp(Vector2(-1, -1), Vector2(1, 1)) * 0.28
		else:
			_target_tilt = Vector2.ZERO

	_tilt_vel += (_target_tilt - _tilt) * 190.0 * dt
	_tilt_vel *= exp(-16.0 * dt)
	_tilt += _tilt_vel * dt

	var target_s := Vector2(1.07, 1.07) if (_hovered and not _is_rolling) else Vector2.ONE
	_scale_vel += (target_s - _scale_vec) * 260.0 * dt
	_scale_vel *= exp(-15.0 * dt)
	_scale_vec += _scale_vel * dt

	if _flash > 0.0:
		_flash = maxf(0.0, _flash - dt * 3.8)

	_die_sprite.position = Vector2(0.0, -_elevation)
	_die_sprite.scale = _scale_vec
	_die_sprite.rotation = _spin_angle

	if (_tilt - _last_shader_tilt).length_squared() > 0.000001:
		_last_shader_tilt = _tilt
		_shader_mat.set_shader_parameter("tilt", _tilt)
	if absf(_flash - _last_shader_flash) > 0.001:
		_last_shader_flash = _flash
		_shader_mat.set_shader_parameter("flash", _flash)
	if absf(_crit_glow - _last_shader_crit) > 0.001:
		_last_shader_crit = _crit_glow
		_shader_mat.set_shader_parameter("crit_glow", _crit_glow)

	if clickable_hint or absf(_elevation - _last_drawn_elev) > 0.15:
		_last_drawn_elev = _elevation
		queue_redraw()

	# Sleep _process completely when settled flat on the felt!
	if not _is_rolling and not _hovered and not clickable_hint and _flash <= 0.001 and absf(_elevation) < 0.08 and absf(_spin_angle) < 0.002 and (_scale_vec - Vector2.ONE).length_squared() < 0.00001 and _scale_vel.length_squared() < 0.0001 and _tilt.length_squared() < 0.00001 and _tilt_vel.length_squared() < 0.0001:
		_elevation = 0.0
		_spin_angle = 0.0
		_scale_vec = Vector2.ONE
		_scale_vel = Vector2.ZERO
		_tilt = Vector2.ZERO
		_tilt_vel = Vector2.ZERO
		_flash = 0.0
		_die_sprite.position = Vector2.ZERO
		_die_sprite.scale = Vector2.ONE
		_die_sprite.rotation = 0.0
		_last_shader_tilt = Vector2.ZERO
		_last_shader_flash = 0.0
		_shader_mat.set_shader_parameter("tilt", Vector2.ZERO)
		_shader_mat.set_shader_parameter("flash", 0.0)
		if absf(_last_drawn_elev) > 0.01:
			_last_drawn_elev = 0.0
			queue_redraw()
		set_process(false)


func _draw() -> void:
	var shrink := clampf(1.0 - _elevation / 150.0, 0.58, 1.0)
	var shadow_w := (die_size.x - 12.0) * shrink
	var shadow_h := (die_size.y - 12.0) * shrink
	var off := Vector2(5.0 + _elevation * 0.14, 8.0 + _elevation * 0.20)
	var srect := Rect2((die_size - Vector2(shadow_w, shadow_h)) * 0.5 + off, Vector2(shadow_w, shadow_h))
	draw_rect(srect, Color(0.05, 0.08, 0.06, 0.45))

	if is_frozen:
		draw_rect(Rect2(Vector2(-2, -2), die_size + Vector2(4, 4)), Color("#F59E0B", 0.35), true)
		draw_rect(Rect2(Vector2(-2, -2), die_size + Vector2(4, 4)), Color("#FDE047", 0.90), false, 3.0)
	elif clickable_hint:
		var pulse := 0.55 + 0.35 * sin(float(Time.get_ticks_msec()) * 0.005)
		draw_rect(Rect2(Vector2(-3, -3), die_size + Vector2(6, 6)), Color("#E879F9", pulse), false, 3.0)
