class_name BigNum
extends RefCounted

# ==============================================================================
# BOXCARS 1.0.0b2 — Arbitrary-Magnitude Number Engine
# - Displays "NaN" cleanly once value exceeds 9.99e999 (DISPLAY_NAN_EXPONENT)
# - Internally tracks real mantissa & exponent up to e32767 so subtracting,
#   wagering, shop scaling, and bankrupting post-NaN (Banshee ritual!) work!
# - Normalized form: value = m * 10^e, with 1.0 <= abs(m) < 10.0 (or m=0, e=0).
# ==============================================================================

const MAX_EXPONENT := 999
const DISPLAY_NAN_EXPONENT := 999
const INTERNAL_MAX_EXPONENT := 32767

var m: float = 0.0
var e: int = 0
var is_nan_flag: bool = false


func _init(mantissa: float = 0.0, exponent: int = 0, nan_f: bool = false) -> void:
	m = mantissa
	e = exponent
	is_nan_flag = nan_f
	_normalize()


func _normalize() -> void:
	if is_nan(m) or is_inf(m):
		is_nan_flag = true
		m = 0.0
		e = 0
		return
	if is_nan_flag and absf(m) < 1e-12:
		# Pure infinity sentinel (from make_nan())
		is_nan_flag = true
		m = 0.0
		e = 0
		return
	if absf(m) < 1e-12:
		is_nan_flag = false
		m = 0.0
		e = 0
		return
	var sign_v := -1.0 if m < 0.0 else 1.0
	var am := absf(m)
	if am >= 10.0 or am < 1.0:
		var shift := int(floor(log(am) / log(10.0)))
		e += shift
		am /= pow(10.0, float(shift))
		while am >= 10.0:
			am *= 0.1
			e += 1
		while am > 0.0 and am < 1.0:
			am *= 10.0
			e -= 1
	m = sign_v * am
	if e > INTERNAL_MAX_EXPONENT:
		is_nan_flag = true
		m = 0.0
		e = 0
	elif e > DISPLAY_NAN_EXPONENT:
		# Display as NaN, but preserve exact hidden (m, e) up to e32767!
		is_nan_flag = true
	elif e < -12:
		is_nan_flag = false
		m = 0.0
		e = 0
	else:
		is_nan_flag = false


static func zero() -> BigNum:
	return BigNum.new(0.0, 0, false)


static func make_nan() -> BigNum:
	return BigNum.new(0.0, 0, true)


static func from_float(val: float) -> BigNum:
	if is_nan(val) or is_inf(val):
		return make_nan()
	return BigNum.new(val, 0, false)


static func from_int(val: int) -> BigNum:
	return BigNum.new(float(val), 0, false)


static func from_sci(mantissa: float, exponent: int) -> BigNum:
	return BigNum.new(mantissa, exponent, false)


static func from_dict(d: Variant) -> BigNum:
	if typeof(d) == TYPE_INT or typeof(d) == TYPE_FLOAT:
		return from_float(float(d))
	if typeof(d) != TYPE_DICTIONARY:
		return zero()
	var dd: Dictionary = d
	return BigNum.new(float(dd.get("m", 0.0)), int(dd.get("e", 0)), bool(dd.get("nan", false)))


func to_dict() -> Dictionary:
	return {"m": m, "e": e, "nan": is_nan_flag}


func clone() -> BigNum:
	return BigNum.new(m, e, is_nan_flag)


func is_true_infinity() -> bool:
	return is_nan_flag and absf(m) < 1e-12


func has_finite_internal() -> bool:
	return not is_true_infinity()


func is_zero() -> bool:
	return (not is_nan_flag) and m == 0.0


func is_positive() -> bool:
	return (m > 0.0) and not is_true_infinity()


func is_negative() -> bool:
	return (m < 0.0) and not is_true_infinity()


func to_float_clamped() -> float:
	if is_nan_flag:
		return INF if (m >= 0.0) else -INF
	if m == 0.0:
		return 0.0
	if e > 300:
		return 1e300 if m > 0.0 else -1e300
	return m * pow(10.0, float(e))


func to_int_clamped() -> int:
	if is_nan_flag or e >= 18:
		return 9_000_000_000_000_000_000
	if m == 0.0:
		return 0
	return int(round(m * pow(10.0, float(e))))


func floor_whole() -> BigNum:
	if is_nan_flag or m == 0.0:
		return clone()
	if e < 0:
		return zero() if m > 0.0 else BigNum.from_int(-1)
	if e >= 14:
		return clone()
	return from_float(floor(m * pow(10.0, float(e))))


func ceil_whole() -> BigNum:
	if is_nan_flag or m == 0.0:
		return clone()
	if e < 0:
		return BigNum.from_int(1) if m > 0.0 else zero()
	if e >= 14:
		return clone()
	return from_float(ceil(m * pow(10.0, float(e))))


func round_whole() -> BigNum:
	if is_nan_flag or m == 0.0:
		return clone()
	if e < 0:
		return BigNum.from_int(1) if (m * pow(10.0, float(e)) >= 0.5) else zero()
	if e >= 14:
		return clone()
	return from_float(round(m * pow(10.0, float(e))))


func round_to_10() -> BigNum:
	if is_nan_flag or m == 0.0 or e >= 14:
		return clone()
	var v: float = m * pow(10.0, float(e))
	var sign_v: float = -1.0 if v < 0.0 else 1.0
	var r: float = float(floor(absf(v) / 10.0 + 0.5 + 1e-9)) * 10.0 * sign_v
	return from_float(r)


func floor_to_10() -> BigNum:
	if is_nan_flag or m == 0.0 or e >= 14:
		return clone()
	var v: float = m * pow(10.0, float(e))
	return from_float(float(floor(v / 10.0 + 1e-9)) * 10.0)


func ceil_to_10() -> BigNum:
	if is_nan_flag or m == 0.0 or e >= 14:
		return clone()
	var v: float = m * pow(10.0, float(e))
	return from_float(float(ceil(v / 10.0 - 1e-9)) * 10.0)


func add(other: BigNum) -> BigNum:
	if is_true_infinity() or other.is_true_infinity():
		return make_nan()
	if m == 0.0:
		return other.clone()
	if other.m == 0.0:
		return clone()
	var diff := e - other.e
	if diff > 15:
		return clone()
	if diff < -15:
		return other.clone()
	if diff >= 0:
		return BigNum.new(m + other.m * pow(10.0, float(-diff)), e, false)
	return BigNum.new(other.m + m * pow(10.0, float(diff)), other.e, false)


func sub(other: BigNum) -> BigNum:
	if is_true_infinity() or other.is_true_infinity():
		return make_nan()
	return add(BigNum.new(-other.m, other.e, false))


func mul(other: BigNum) -> BigNum:
	if is_true_infinity() or other.is_true_infinity():
		return make_nan()
	if m == 0.0 or other.m == 0.0:
		return zero()
	return BigNum.new(m * other.m, e + other.e, false)


func mul_float(f: float) -> BigNum:
	if is_true_infinity() or is_nan(f) or is_inf(f):
		return make_nan()
	if m == 0.0 or f == 0.0:
		return zero()
	return mul(from_float(f))


func div_float(f: float) -> BigNum:
	if is_true_infinity() or f == 0.0 or is_nan(f):
		return make_nan()
	return mul_float(1.0 / f)


func ratio_to(denom: BigNum) -> float:
	if is_true_infinity():
		return 1.0
	if denom.is_true_infinity() or denom.is_zero():
		return 0.0
	if m == 0.0:
		return 0.0
	var diff := e - denom.e
	if diff > 12:
		return 1e12
	if diff < -12:
		return 0.0
	return (m / denom.m) * pow(10.0, float(diff))


func cmp(other: BigNum) -> int:
	if is_true_infinity() and other.is_true_infinity():
		return 0
	if is_true_infinity():
		return 1
	if other.is_true_infinity():
		return -1
	if m == 0.0 and other.m == 0.0:
		return 0
	if m <= 0.0 and other.m > 0.0:
		return -1
	if m > 0.0 and other.m <= 0.0:
		return 1
	if m < 0.0 and other.m == 0.0:
		return -1
	if m == 0.0 and other.m < 0.0:
		return 1
	var sign_mult := 1 if m > 0.0 else -1
	if e != other.e:
		return (1 if e > other.e else -1) * sign_mult
	if absf(m - other.m) < 1e-9:
		return 0
	return (1 if m > other.m else -1)


func gt(other: BigNum) -> bool: return cmp(other) > 0
func gte(other: BigNum) -> bool: return cmp(other) >= 0
func lt(other: BigNum) -> bool: return cmp(other) < 0
func lte(other: BigNum) -> bool: return cmp(other) <= 0


static func max_bn(a: BigNum, b: BigNum) -> BigNum:
	return a.clone() if a.gte(b) else b.clone()


static func min_bn(a: BigNum, b: BigNum) -> BigNum:
	return a.clone() if a.lte(b) else b.clone()


static func lerp_bn(a: BigNum, b: BigNum, t: float) -> BigNum:
	if t <= 0.0:
		return a.clone()
	if t >= 1.0:
		return b.clone()
	if b.is_nan_flag:
		if t >= 0.96:
			return b.clone()
		var start_log := 0.0 if (a.is_zero() or a.is_negative() or a.is_nan_flag) else (float(a.e) + log(maxf(1.0, absf(a.m))) / log(10.0))
		var cur_log := lerpf(start_log, 999.0, t)
		var ei := mini(DISPLAY_NAN_EXPONENT, int(floor(cur_log)))
		return BigNum.from_sci(pow(10.0, cur_log - float(ei)), ei)
	if a.is_nan_flag:
		return b.clone()
	var both_pos_or_zero := (not a.is_negative()) and (not b.is_negative())
	var exp_span := absi(a.e - b.e)
	if both_pos_or_zero and (a.e >= 12 or b.e >= 12 or exp_span > 4):
		var la := 0.0 if a.is_zero() else (float(a.e) + log(maxf(1.0, a.m)) / log(10.0))
		var lb := 0.0 if b.is_zero() else (float(b.e) + log(maxf(1.0, b.m)) / log(10.0))
		var lc := lerpf(la, lb, t)
		if lc <= 0.01:
			return zero()
		var ei := int(floor(lc))
		return BigNum.from_sci(pow(10.0, lc - float(ei)), ei).round_to_10()
	return a.add(b.sub(a).mul_float(t)).round_to_10()


func format_money() -> String:
	if is_nan_flag or e > DISPLAY_NAN_EXPONENT:
		return "NaN"
	if m == 0.0:
		return "$0"
	var neg := m < 0.0
	var am := absf(m)
	var prefix := "-$" if neg else "$"
	if e >= 18:
		return "%s%.2fe%d" % [prefix, am, e]
	var v := am * pow(10.0, float(e))
	if e >= 15:
		return "%s%.2fQ" % [prefix, v / 1_000_000_000_000_000.0]
	if e >= 12:
		return "%s%.2fT" % [prefix, v / 1_000_000_000_000.0]
	if e >= 9:
		return "%s%.2fB" % [prefix, v / 1_000_000_000.0]
	if e >= 6:
		return "%s%.2fM" % [prefix, v / 1_000_000.0]
	if e >= 5:
		return "%s%.1fK" % [prefix, v / 1_000.0]
	var r10 := int(floor(v / 10.0 + 0.5 + 1e-9)) * 10
	if r10 >= 100000:
		return "%s%.1fK" % [prefix, float(r10) / 1_000.0]
	return prefix + _commas(r10)


func format_chip() -> String:
	if is_nan_flag or e > DISPLAY_NAN_EXPONENT:
		return "NaN"
	if is_negative():
		return "ALL"
	if e >= 18:
		return "%de%d" % [int(round(m)), e]
	var v := m * pow(10.0, float(e))
	if e >= 15:
		return "%dQ" % maxi(1, int(round(v / 1_000_000_000_000_000.0)))
	if e >= 12:
		return "%dT" % maxi(1, int(round(v / 1_000_000_000_000.0)))
	if e >= 9:
		return "%dB" % maxi(1, int(round(v / 1_000_000_000.0)))
	if e >= 6:
		return "%dM" % maxi(1, int(round(v / 1_000_000.0)))
	if e >= 3:
		return "%dK" % maxi(1, int(round(v / 1_000.0)))
	return str(int(floor(v / 10.0 + 0.5 + 1e-9)) * 10)


static func format_mult(val: float) -> String:
	if is_nan(val) or is_inf(val):
		return "NaNx"
	var av := absf(val)
	if av < 10000.0:
		return "%.2fx" % val
	var bn := BigNum.from_float(val)
	if bn.is_nan_flag:
		return "NaNx"
	if bn.e >= 12:
		return "%.2fe%dx" % [bn.m, bn.e]
	if bn.e >= 9:
		return "%.2fBx" % (val / 1_000_000_000.0)
	if bn.e >= 6:
		return "%.2fMx" % (val / 1_000_000.0)
	return "%.1fKx" % (val / 1_000.0)


static func _commas(n: int) -> String:
	var s := str(n)
	var out := ""
	var count := 0
	for i in range(s.length() - 1, -1, -1):
		if count > 0 and count % 3 == 0:
			out = "," + out
		out = s[i] + out
		count += 1
	return out
