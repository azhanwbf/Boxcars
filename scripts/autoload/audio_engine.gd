extends Node

# ==============================================================================
# BOXCARS 1.0.0 — Adaptive Single-Theme Music & Instant-Load SFX Engine
# - Plays the official Boxcars theme everywhere in one seamless continuous loop
# - Dynamically modulates pitch/speed (pitch_scale), warmth (BGM bus LPF), and
#   volume across Menu, Setup, Standard Pass, Hot Streaks, Major Bosses, Shop,
#   Booster Packs, Debt Collector, Catalogue, Pause, Victory, NaN & Bust!
# - Preserves all 15 pre-baked analog/neo-arcade SFX untouched on Master bus.
# ==============================================================================

const BGM_BUS_NAME := "BGM"
const BASE_BGM_DB := -13.5

const SFX_PATHS := {
	"chip": "res://assets/audio/chip.wav",
	"dice_hit": "res://assets/audio/dice_hit.wav",
	"throw": "res://assets/audio/throw.wav",
	"trigger": "res://assets/audio/trigger.wav",
	"hover": "res://assets/audio/hover.wav",
	"click": "res://assets/audio/click.wav",
	"crit": "res://assets/audio/crit.wav",
	"win": "res://assets/audio/win.wav",
	"win_big": "res://assets/audio/win_big.wav",
	"push": "res://assets/audio/push.wav",
	"loss": "res://assets/audio/loss.wav",
	"shop": "res://assets/audio/shop.wav",
	"debt": "res://assets/audio/debt.wav",
	"trophy": "res://assets/audio/trophy.wav",
	"god_slayer": "res://assets/audio/god_slayer.wav",
	"bgm_theme": "res://assets/audio/bgm_theme.wav",
}

const TRIGGER_SEMITONES := [0, 2, 4, 7, 9, 12, 14, 16, 19, 21, 24]

var _sounds: Dictionary = {}
var _sfx_pool: Array[AudioStreamPlayer] = []
var _bgm_player: AudioStreamPlayer
var _bgm_bus_idx: int = -1
var _bgm_lpf: AudioEffectLowPassFilter
var _bgm_tween: Tween
var _sfx_idx: int = 0
var _muted: bool = false
var _sfx_gain_db: float = 0.0
var _sfx_silent: bool = false
var _bgm_user_db: float = BASE_BGM_DB
var _bgm_enabled: bool = true

# Adaptive Boxcars Theme state stack (base gameplay context + temporary overlays)
var _base_music_state: String = "MENU"
var _base_music_extra: Dictionary = {}
var _music_overlays: Array[Dictionary] = []
var _target_bgm_pitch: float = 0.891
var _target_bgm_vol_offset: float = -2.0
var _target_bgm_lpf: float = 6800.0
var _bgm_profile_initialized: bool = false


func _ready() -> void:
	for i in range(12):
		var p := AudioStreamPlayer.new()
		p.volume_db = -4.0
		add_child(p)
		_sfx_pool.append(p)

	_bgm_player = AudioStreamPlayer.new()
	_bgm_player.volume_db = BASE_BGM_DB - 2.0
	_bgm_player.pitch_scale = _target_bgm_pitch
	add_child(_bgm_player)

	_setup_bgm_bus()
	_load_bank()
	_apply_effective_music_state(true)
	apply_settings()


func _setup_bgm_bus() -> void:
	_bgm_bus_idx = AudioServer.get_bus_index(BGM_BUS_NAME)
	if _bgm_bus_idx == -1:
		_bgm_bus_idx = AudioServer.bus_count
		AudioServer.add_bus(_bgm_bus_idx)
		AudioServer.set_bus_name(_bgm_bus_idx, BGM_BUS_NAME)
		AudioServer.set_bus_send(_bgm_bus_idx, "Master")

	_bgm_lpf = null
	for i in range(AudioServer.get_bus_effect_count(_bgm_bus_idx)):
		var eff := AudioServer.get_bus_effect(_bgm_bus_idx, i)
		if eff is AudioEffectLowPassFilter:
			_bgm_lpf = eff as AudioEffectLowPassFilter
			break
	if _bgm_lpf == null:
		_bgm_lpf = AudioEffectLowPassFilter.new()
		_bgm_lpf.cutoff_hz = 20500.0
		_bgm_lpf.resonance = 0.52
		AudioServer.add_bus_effect(_bgm_bus_idx, _bgm_lpf)
	_bgm_player.bus = BGM_BUS_NAME


func _load_bank() -> void:
	_sounds.clear()
	for k in SFX_PATHS.keys():
		var st: AudioStream = load(SFX_PATHS[k])
		if st:
			_sounds[k] = st
	var bgm_stream: AudioStream = _sounds.get("bgm_theme")
	if bgm_stream is AudioStreamWAV:
		var wav := bgm_stream as AudioStreamWAV
		wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
		wav.loop_begin = 0
		if wav.loop_end <= 0 and wav.mix_rate > 0:
			var len_sec := wav.get_length()
			if len_sec > 0.0:
				wav.loop_end = int(round(len_sec * float(wav.mix_rate)))
	elif bgm_stream is AudioStreamMP3:
		(bgm_stream as AudioStreamMP3).loop = true
	elif bgm_stream is AudioStreamOggVorbis:
		(bgm_stream as AudioStreamOggVorbis).loop = true


func apply_settings() -> void:
	_muted = bool(SaveManager.settings.get("muted", false))
	var master := float(SaveManager.settings.get("master_vol", 0.9))
	var sfx := float(SaveManager.settings.get("sfx_vol", 0.9))
	var bgm := float(SaveManager.settings.get("bgm_vol", 0.65))
	var bgm_on := bool(SaveManager.settings.get("bgm_enabled", true))

	var sfx_lin := clampf(master * sfx, 0.0, 1.0)
	_sfx_silent = (sfx_lin <= 0.001)
	_sfx_gain_db = linear_to_db(maxf(0.0001, sfx_lin))

	var bgm_lin := clampf(master * bgm, 0.0001, 1.0)
	_bgm_enabled = (not _muted) and bgm_on and (bgm_lin > 0.001)
	_bgm_user_db = BASE_BGM_DB + linear_to_db(bgm_lin)

	if not _bgm_enabled:
		if _bgm_tween and _bgm_tween.is_valid():
			_bgm_tween.kill()
		_bgm_player.stop()
	else:
		var was_playing := _bgm_player.playing
		_start_bgm(not was_playing)
		if was_playing:
			if _bgm_tween and _bgm_tween.is_valid():
				_bgm_tween.kill()
			_bgm_player.volume_db = _bgm_user_db + _target_bgm_vol_offset
			_bgm_player.pitch_scale = _target_bgm_pitch
			if _bgm_lpf:
				_bgm_lpf.cutoff_hz = _target_bgm_lpf


func set_muted(m: bool) -> void:
	_muted = m
	SaveManager.set_muted(m)
	apply_settings()


func toggle_mute() -> void:
	set_muted(not _muted)


func is_muted() -> bool:
	return _muted


func _start_bgm(fade_in: bool = true) -> void:
	if _sounds.has("bgm_theme") and not _bgm_player.playing:
		_bgm_player.stream = _sounds["bgm_theme"]
		_bgm_player.pitch_scale = _target_bgm_pitch
		if _bgm_lpf:
			_bgm_lpf.cutoff_hz = _target_bgm_lpf
		var target_vol := _bgm_user_db + _target_bgm_vol_offset
		var instant_start := (not fade_in) or DisplayServer.get_name() == "headless" or not is_inside_tree()
		if instant_start:
			_bgm_player.volume_db = target_vol
			_bgm_player.play()
		else:
			if _bgm_tween and _bgm_tween.is_valid():
				_bgm_tween.kill()
			_bgm_player.volume_db = maxf(-68.0, target_vol - 32.0)
			_bgm_player.play()
			_bgm_tween = create_tween()
			_bgm_tween.tween_property(_bgm_player, "volume_db", target_vol, 0.70).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)


# ==============================================================================
# ADAPTIVE BOXCARS THEME CONTROLLER
# ==============================================================================
func set_music_state(state_name: String, extra: Dictionary = {}, instant: bool = false) -> void:
	_base_music_state = state_name.to_upper()
	_base_music_extra = extra.duplicate(true)
	if _music_overlays.is_empty():
		_apply_effective_music_state(instant)


func push_music_overlay(overlay_state: String, extra: Dictionary = {}, instant: bool = false) -> void:
	var key := overlay_state.to_upper()
	for i in range(_music_overlays.size() - 1, -1, -1):
		if str(_music_overlays[i].get("state", "")) == key:
			_music_overlays.remove_at(i)
	_music_overlays.append({"state": key, "extra": extra.duplicate(true)})
	_apply_effective_music_state(instant)


func pop_music_overlay(overlay_state: String, instant: bool = false) -> void:
	var key := overlay_state.to_upper()
	var removed := false
	for i in range(_music_overlays.size() - 1, -1, -1):
		if str(_music_overlays[i].get("state", "")) == key:
			_music_overlays.remove_at(i)
			removed = true
	if removed:
		_apply_effective_music_state(instant)


func clear_music_overlays(instant: bool = false) -> void:
	if _music_overlays.is_empty():
		return
	_music_overlays.clear()
	_apply_effective_music_state(instant)


func get_music_state() -> String:
	if not _music_overlays.is_empty():
		return str(_music_overlays[_music_overlays.size() - 1].get("state", _base_music_state))
	return _base_music_state


func get_base_music_state() -> String:
	return _base_music_state


func get_music_pitch() -> float:
	return _bgm_player.pitch_scale if _bgm_player else _target_bgm_pitch


func get_target_music_pitch() -> float:
	return _target_bgm_pitch


func get_bgm_lpf_cutoff() -> float:
	return _bgm_lpf.cutoff_hz if _bgm_lpf else _target_bgm_lpf


func _resolve_music_profile(state_name: String, extra: Dictionary) -> Dictionary:
	match state_name:
		"MENU":
			# -2 semitones: laid-back, warm title screen lounge groove
			return {"pitch": 0.891, "vol_db": -2.0, "lpf": 6800.0, "dur": 0.55}
		"MENU_SETUP":
			# -1 semitone: subtle lift while picking Starter Die & Craps stake
			return {"pitch": 0.944, "vol_db": -1.5, "lpf": 12000.0, "dur": 0.45}
		"CATALOGUE":
			# -3 semitones: cozy archival glow while browsing Collection, Profile & Trophies
			return {"pitch": 0.841, "vol_db": -3.5, "lpf": 2800.0, "dur": 0.35}
		"SHOP":
			# -3 semitones + warm low-pass: relaxed velvet back-room shop vibe
			return {"pitch": 0.841, "vol_db": -2.5, "lpf": 2300.0, "dur": 0.48}
		"PACK":
			# -1 semitone + brighter filter: lifting anticipation as booster cards fan out
			return {"pitch": 0.944, "vol_db": -1.0, "lpf": 5400.0, "dur": 0.35}
		"DEBT":
			# -5 semitones + dark low-pass: heavy, ominous Debt Collector pressure
			return {"pitch": 0.749, "vol_db": -1.5, "lpf": 1400.0, "dur": 0.42}
		"PAUSE":
			# -4 semitones + muffled filter: classic tucked-away pause feel
			return {"pitch": 0.794, "vol_db": -4.5, "lpf": 1350.0, "dur": 0.28}
		"TABLE":
			# Original 1.0x pitch/tempo, dynamically climbing with Pass depth, hot streaks & Chaos!
			var passe := maxi(1, int(extra.get("passe", 1)))
			var streak := maxi(0, int(extra.get("streak", 0)))
			var chaos := bool(extra.get("chaos", false))
			var p := 1.000
			if passe >= 21:
				p += 0.105
			elif passe >= 11:
				p += 0.070 + minf(0.030, float(passe - 11) * 0.003)
			elif passe >= 7:
				p += 0.045
			elif passe >= 4:
				p += 0.022
			if streak >= 15:
				p += 0.040
			elif streak >= 8:
				p += 0.026
			elif streak >= 4:
				p += 0.014
			if chaos:
				p += 0.018
			p = clampf(p, 1.000, 1.130)
			return {"pitch": p, "vol_db": 0.0, "lpf": 20500.0, "dur": 0.45}
		"BOSS":
			# +2 semitones base (1.122x), surging higher for heavy bosses, Endless & clutch quota!
			var passe := maxi(1, int(extra.get("passe", 1)))
			var group := str(extra.get("boss_group", "")).to_upper()
			var q_ratio := clampf(float(extra.get("quota_ratio", 0.0)), 0.0, 1.0)
			var chaos := bool(extra.get("chaos", false))
			var p := 1.122
			if passe >= 11 or group == "THEOLOGICAL":
				p += 0.044
			elif passe >= 8 or group == "CARDINAL" or group == "HEAVENLY":
				p += 0.028
			if q_ratio >= 0.65:
				p += 0.022
			if chaos:
				p += 0.015
			p = clampf(p, 1.122, 1.215)
			return {"pitch": p, "vol_db": 1.5, "lpf": 20500.0, "dur": 0.48}
		"NAN":
			# +4 semitones: cosmic broken-math overdrive!
			return {"pitch": 1.260, "vol_db": 1.5, "lpf": 20500.0, "dur": 0.55}
		"VICTORY":
			# +3 semitones: euphoric celebratory tempo!
			return {"pitch": 1.189, "vol_db": 1.0, "lpf": 20500.0, "dur": 0.50}
		"BUST":
			# -6 semitones + heavy muffle: dramatic slow-mo turntable wind-down
			return {"pitch": 0.707, "vol_db": -5.0, "lpf": 950.0, "dur": 0.75}
		_:
			return {"pitch": 1.000, "vol_db": 0.0, "lpf": 20500.0, "dur": 0.40}


func resolve_tempo_fade(from_pitch: float, to_pitch: float, base_dur: float) -> Dictionary:
	# Smooth fade-out -> quiet tempo/pitch switch -> fade-in envelope so speed changes never warble!
	var delta := absf(to_pitch - from_pitch)
	if delta >= 0.035:
		return {
			"use_dip": true,
			"dip_db": 34.0,
			"fade_out": clampf(base_dur * 0.78, 0.26, 0.50),
			"breath": 0.07,
			"fade_in": clampf(base_dur * 1.15, 0.36, 0.72),
		}
	elif delta >= 0.008:
		return {
			"use_dip": true,
			"dip_db": 18.0,
			"fade_out": 0.24,
			"breath": 0.04,
			"fade_in": 0.36,
		}
	return {
		"use_dip": false,
		"dip_db": 0.0,
		"fade_out": 0.0,
		"breath": 0.0,
		"fade_in": clampf(base_dur * 0.85, 0.25, 0.50),
	}


func _apply_effective_music_state(instant: bool = false) -> void:
	var eff_state := _base_music_state
	var eff_extra := _base_music_extra
	if not _music_overlays.is_empty():
		var top: Dictionary = _music_overlays[_music_overlays.size() - 1]
		eff_state = str(top.get("state", _base_music_state))
		eff_extra = top.get("extra", {})

	var prof := _resolve_music_profile(eff_state, eff_extra)
	var next_pitch := clampf(float(prof["pitch"]), 0.50, 1.50)
	var next_vol_offset := float(prof["vol_db"])
	var next_lpf := clampf(float(prof["lpf"]), 400.0, 20500.0)
	var dur := float(prof["dur"])

	var target_unchanged := _bgm_profile_initialized \
		and absf(next_pitch - _target_bgm_pitch) < 0.001 \
		and absf(next_vol_offset - _target_bgm_vol_offset) < 0.05 \
		and absf(next_lpf - _target_bgm_lpf) < 10.0

	_target_bgm_pitch = next_pitch
	_target_bgm_vol_offset = next_vol_offset
	_target_bgm_lpf = next_lpf
	_bgm_profile_initialized = true

	if _bgm_player == null:
		return
	if target_unchanged and not instant:
		return
	if _bgm_tween and _bgm_tween.is_valid():
		_bgm_tween.kill()

	var target_vol := _bgm_user_db + _target_bgm_vol_offset
	var use_instant := instant or DisplayServer.get_name() == "headless" or not is_inside_tree() or not _bgm_enabled or not _bgm_player.playing
	if use_instant:
		_bgm_player.pitch_scale = _target_bgm_pitch
		_bgm_player.volume_db = target_vol
		if _bgm_lpf:
			_bgm_lpf.cutoff_hz = _target_bgm_lpf
		return

	var env := resolve_tempo_fade(_bgm_player.pitch_scale, _target_bgm_pitch, dur)
	if bool(env["use_dip"]):
		var dip_drop := float(env["dip_db"])
		var dip_db := maxf(-68.0, minf(target_vol, _bgm_player.volume_db) - dip_drop)
		var rem_drop := maxf(0.0, _bgm_player.volume_db - dip_db)
		var out_ratio := clampf(rem_drop / maxf(1.0, dip_drop), 0.18, 1.0)
		var fade_out_sec := float(env["fade_out"]) * out_ratio
		var breath_sec := float(env["breath"])
		var fade_in_sec := float(env["fade_in"])

		_bgm_tween = create_tween()
		# 1. Fade out cleanly into quiet trough
		_bgm_tween.tween_property(_bgm_player, "volume_db", dip_db, fade_out_sec).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		# 2. Switch tempo/pitch & filter quietly at the bottom of the fade (zero loud pitch-bend!)
		_bgm_tween.tween_callback(func() -> void:
			if _bgm_player:
				_bgm_player.pitch_scale = next_pitch
			if _bgm_lpf:
				_bgm_lpf.cutoff_hz = next_lpf
		)
		# 3. Short velvet breath before rising at the new tempo
		if breath_sec > 0.0:
			_bgm_tween.tween_interval(breath_sec)
		# 4. Fade back in smoothly to target loudness
		_bgm_tween.tween_property(_bgm_player, "volume_db", target_vol, fade_in_sec).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	else:
		# Same tempo: smoothly restore/glide volume and filter without dipping
		var glide_sec := float(env["fade_in"])
		_bgm_tween = create_tween().set_parallel(true).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		_bgm_tween.tween_property(_bgm_player, "pitch_scale", next_pitch, glide_sec)
		_bgm_tween.tween_property(_bgm_player, "volume_db", target_vol, glide_sec)
		if _bgm_lpf:
			_bgm_tween.tween_property(_bgm_lpf, "cutoff_hz", next_lpf, glide_sec)


# ==============================================================================
# SFX PLAYBACK (ORIGINAL 15 ANALOG / NEO-ARCADE SOUNDS UNTOUCHED)
# ==============================================================================
func play(sfx_name: String, pitch_scale: float = 1.0, volume_db: float = -4.0) -> void:
	if _muted or _sfx_silent or not _sounds.has(sfx_name):
		return
	var p := _sfx_pool[_sfx_idx]
	_sfx_idx = (_sfx_idx + 1) % _sfx_pool.size()
	p.stream = _sounds[sfx_name]
	p.pitch_scale = clampf(pitch_scale, 0.4, 3.0)
	p.volume_db = volume_db + _sfx_gain_db
	p.play()


func play_chip(stack_index: int = 0) -> void:
	var pitch := 0.92 + float(mini(stack_index, 14)) * 0.04 + randf_range(-0.02, 0.02)
	play("chip", pitch, -3.5)


func play_dice_bounce(intensity: float = 1.0) -> void:
	var pitch := randf_range(0.85, 1.18) + (1.0 - intensity) * 0.22
	play("dice_hit", pitch, lerpf(-12.0, -2.5, clampf(intensity, 0.0, 1.0)))


func play_trigger_tick(step_index: int) -> void:
	var semi: int = TRIGGER_SEMITONES[mini(step_index, TRIGGER_SEMITONES.size() - 1)]
	var pitch := pow(2.0, float(semi) / 12.0)
	play("trigger", pitch, -2.5)


func play_ui_hover() -> void:
	play("hover", randf_range(0.96, 1.06), -14.0)


func play_score_tap(step_idx: int, total_steps: int) -> void:
	# Tactile Balatro-style pitter-patter counter tap climbing gently in pitch!
	var progress := clampf(float(step_idx) / float(maxi(1, total_steps)), 0.0, 1.0)
	var pitch := lerpf(0.92, 1.52, progress) + randf_range(-0.025, 0.025)
	var is_final := (step_idx >= total_steps)
	play("chip" if is_final else "hover", pitch, -5.5 if is_final else -8.0)


func play_ui_click() -> void:
	play("click", randf_range(0.95, 1.05), -6.0)


func play_crit_hit() -> void:
	play("crit", 1.0, -1.5)


func play_win(big: bool = false) -> void:
	play("win_big" if big else "win", 1.0, -2.0)


func play_push() -> void:
	play("push", 1.0, -5.0)


func play_loss() -> void:
	play("loss", 1.0, -4.0)


func play_shop_open() -> void:
	play("shop", 1.0, -4.0)


func play_debt_sting() -> void:
	play("debt", 1.0, -2.0)


func play_trophy() -> void:
	play("trophy", 1.0, -2.0)


func play_god_slayer() -> void:
	play("god_slayer", 1.0, -1.0)


func play_roll_throw() -> void:
	play("throw", randf_range(0.92, 1.08), -4.0)
