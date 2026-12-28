///|
/// 双曲正割分布（Hyperbolic Secant distribution，标准型）的密度与分布函数。
/// 支撑为整条实轴，标准参数（位置 0、尺度 1）。覆盖 pdf / logpdf / cdf /
/// logcdf / sf / logsf / ppf / isf 八个入口。
///
/// 口径：
/// - `pdf(x) = 1 / (2 cosh(pi x / 2))`，实现收成 `exp(-|u|) / (1 + exp(-2|u|))`
///   （`u = pi x / 2`），大 `|x|` 不溢出；
/// - `cdf(x) = (2 / pi) atan(exp(u))`：`x < 0` 取该式，`x >= 0` 取 `1 - (2 / pi) atan(exp(-u))`；
/// - `sf(x) = (2 / pi) atan(exp(-u))`：`x >= 0` 取该式，`x < 0` 取 `1 - (2 / pi) atan(exp(u))`，
///   对称中心两侧互为镜像，尾部不相减到 1；
/// - `logcdf` / `logsf`：小量一侧用 `ln(2 / pi) + ln(atan(exp(·)))`，其中 `atan(y) ~ y`
///   的小 `y` 段直接取 `u - y^2 / 3`，极小尾部不因 `exp` 下溢丢尾；近 1 一侧走 `log1p`；
/// - `ppf(q) = (2 / pi) ln(tan(pi q / 2))`、`isf(q) = -ppf(q)`（关于 0 对称的镜像），
///   端点取到 `-inf` / `+inf`。

///|
/// `pi`。
let _hypsecant_pi : Double = 3.141592653589793

///|
/// `2 / pi`。
let _hypsecant_two_over_pi : Double = 0.636619772367581343

///|
/// `pi / 2`。
let _hypsecant_half_pi : Double = 1.57079632679489662

///|
/// `ln(2 / pi)`。
let _hypsecant_ln_two_over_pi : Double = -0.451582705289454864

///|
/// `ln(atan(exp(u)))`，调用方保证 `u <= 0`；`y = exp(u)` 很小时直接用
/// `atan(y) = y - y^3 / 3` 的对数 `u - y^2 / 3`，`u` 极负时仍保持有限。
fn _hypsecant_log_atan_exp(u : Double) -> Double {
  let y = @math.exp(u)
  if y < 1.0e-8 {
    u - y * y / 3.0
  } else {
    @math.ln(@math.atan(y))
  }
}

///|
/// 双曲正割分布的对数密度函数。
pub fn hypsecant_logpdf(x : Double) -> Double {
  let u = x.abs() * _hypsecant_half_pi
  -u - @maths.log1p(@math.exp(-2.0 * u))
}

///|
/// 双曲正割分布的密度函数。
pub fn hypsecant_pdf(x : Double) -> Double {
  @math.exp(hypsecant_logpdf(x))
}

///|
/// 双曲正割分布的分布函数。
pub fn hypsecant_cdf(x : Double) -> Double {
  let u = x * _hypsecant_half_pi
  if x < 0.0 {
    _hypsecant_two_over_pi * @math.atan(@math.exp(u))
  } else {
    1.0 - _hypsecant_two_over_pi * @math.atan(@math.exp(-u))
  }
}

///|
/// 双曲正割分布的上尾概率；与 `cdf` 互为镜像，上尾直接算 `atan(exp(-u))`。
pub fn hypsecant_sf(x : Double) -> Double {
  let u = x * _hypsecant_half_pi
  if x < 0.0 {
    1.0 - _hypsecant_two_over_pi * @math.atan(@math.exp(u))
  } else {
    _hypsecant_two_over_pi * @math.atan(@math.exp(-u))
  }
}

///|
/// 双曲正割分布的对数分布函数。
pub fn hypsecant_logcdf(x : Double) -> Double {
  let u = x * _hypsecant_half_pi
  if x < 0.0 {
    _hypsecant_ln_two_over_pi + _hypsecant_log_atan_exp(u)
  } else {
    @maths.log1p(-_hypsecant_two_over_pi * @math.atan(@math.exp(-u)))
  }
}

///|
/// 双曲正割分布的对数上尾概率。
pub fn hypsecant_logsf(x : Double) -> Double {
  let u = x * _hypsecant_half_pi
  if x < 0.0 {
    @maths.log1p(-_hypsecant_two_over_pi * @math.atan(@math.exp(u)))
  } else {
    _hypsecant_ln_two_over_pi + _hypsecant_log_atan_exp(-u)
  }
}

///|
/// 双曲正割分布的分位数函数。`q` 必须落在 `[0, 1]`，
/// 端点取到 `-inf` / `+inf`。
pub fn hypsecant_ppf(q : Double) -> Double raise {
  if q < 0.0 || q > 1.0 {
    raise @core.OwlError::InvalidArgument(
      "hypsecant_ppf: q must be inside [0, 1]",
    )
  }
  if q <= 0.0 {
    return -1.0 / 0.0
  }
  if q >= 1.0 {
    return 1.0 / 0.0
  }
  _hypsecant_two_over_pi * @math.ln(@math.tan(_hypsecant_half_pi * q))
}

///|
/// 双曲正割分布的生存函数反函数 `isf(q) = -ppf(q)`（关于 0 对称的镜像），
/// 端点取到 `+inf` / `-inf`。
pub fn hypsecant_isf(q : Double) -> Double raise {
  if q < 0.0 || q > 1.0 {
    raise @core.OwlError::InvalidArgument(
      "hypsecant_isf: q must be inside [0, 1]",
    )
  }
  if q <= 0.0 {
    return 1.0 / 0.0
  }
  if q >= 1.0 {
    return -1.0 / 0.0
  }
  -_hypsecant_two_over_pi * @math.ln(@math.tan(_hypsecant_half_pi * q))
}
