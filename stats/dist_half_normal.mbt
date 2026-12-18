///|
/// 半正态分布 HalfNormal(sigma)（即 `|N(0, sigma^2)|`）的密度与分布函数。
/// 覆盖 pdf / logpdf / cdf / logcdf / ppf / sf / logsf / isf 八个入口。
///
/// 精度口径：
/// - 尺度 `sigma > 0`；支撑 `x >= 0`，`x < 0` 由 `_half_normal_clamp` 夹到 0，
///   取该点右极限；
/// - 记 `u = x / sigma`：`cdf = erf(u / sqrt 2)`、`sf = erfc(u / sqrt 2)`，
///   两侧各走一次误差函数（本仓 `maths.erf` / `maths.erfc`，1 ulp），互不相减；
/// - `logcdf = ln(erf(u / sqrt 2))`、`logsf = ln(erfc(u / sqrt 2))`；`u > 39.6` 时
///   `erfc` 下溢为 0、`logsf` 返回 `-inf`（该处真值已低于 1e-340，与
///   `gaussian_logsf` 同一口径）；
/// - `pdf = sqrt(2 / pi) / sigma * exp(-u^2 / 2)`、`logpdf = ln(2 / pi) / 2 - ln sigma - u^2 / 2`，
///   `logpdf` 不经过 `exp`，大 `u` 不丢精度；
/// - `ppf(p) = -sigma * Phi^-1((1 - p) / 2)`、`isf(p) = -sigma * Phi^-1(p / 2)`，
///   复用 `_gauss_ppf_std`；上尾形式让 `p -> 1` 时 `(1 - p) / 2` 仍保持满精度。

///|
/// `sqrt(2 / pi)`。
let _half_normal_sqrt_2pi_inv : Double = 0.7978845608028654

///|
/// `sqrt 2`。
let _half_normal_sqrt2 : Double = 1.4142135623730951

///|
/// `ln(2 / pi) / 2`，即 `ln sqrt(2 / pi)`。
let _half_normal_ln_2pi_half : Double = -0.22579135264472744

///|
/// 把 `x` 夹到 `[0, +inf)`：支撑外取 `x = 0` 的右极限。
fn _half_normal_clamp(x : Double) -> Double {
  if x < 0.0 {
    0.0
  } else {
    x
  }
}

///|
/// 参数校验：`sigma > 0`。
fn _half_normal_check(sigma : Double, name : String) -> Unit raise {
  if !(sigma > 0.0) {
    raise @core.OwlError::InvalidArgument("\{name}: sigma must be positive")
  }
}

///|
/// 半正态分布 HalfNormal(sigma) 的密度函数：`sqrt(2 / pi) / sigma * exp(-u^2 / 2)`。
pub fn half_normal_pdf(x : Double, sigma : Double) -> Double raise {
  _half_normal_check(sigma, "half_normal_pdf")
  let u = _half_normal_clamp(x) / sigma
  _half_normal_sqrt_2pi_inv * @math.exp(-0.5 * u * u) / sigma
}

///|
/// 半正态分布的对数密度函数：`ln(2 / pi) / 2 - ln sigma - u^2 / 2`。
pub fn half_normal_logpdf(x : Double, sigma : Double) -> Double raise {
  _half_normal_check(sigma, "half_normal_logpdf")
  let u = _half_normal_clamp(x) / sigma
  _half_normal_ln_2pi_half - @math.ln(sigma) - 0.5 * u * u
}

///|
/// 半正态分布的分布函数：`erf(u / sqrt 2)`，`x < 0` 取 0。
pub fn half_normal_cdf(x : Double, sigma : Double) -> Double raise {
  _half_normal_check(sigma, "half_normal_cdf")
  let u = _half_normal_clamp(x) / sigma
  @maths.erf(u / _half_normal_sqrt2)
}

///|
/// 半正态分布的对数分布函数：`ln(erf(u / sqrt 2))`；`u = 0` 处返回 `-inf`。
pub fn half_normal_logcdf(x : Double, sigma : Double) -> Double raise {
  _half_normal_check(sigma, "half_normal_logcdf")
  let u = _half_normal_clamp(x) / sigma
  @math.ln(@maths.erf(u / _half_normal_sqrt2))
}

///|
/// 半正态分布的上尾概率 `1 - cdf`：`erfc(u / sqrt 2)`，不与 `cdf` 相减。
pub fn half_normal_sf(x : Double, sigma : Double) -> Double raise {
  _half_normal_check(sigma, "half_normal_sf")
  let u = _half_normal_clamp(x) / sigma
  @maths.erfc(u / _half_normal_sqrt2)
}

///|
/// 半正态分布的对数上尾概率：`ln(erfc(u / sqrt 2))`；`u > 39.6` 时因 `erfc`
/// 下溢返回 `-inf`。
pub fn half_normal_logsf(x : Double, sigma : Double) -> Double raise {
  _half_normal_check(sigma, "half_normal_logsf")
  let u = _half_normal_clamp(x) / sigma
  @math.ln(@maths.erfc(u / _half_normal_sqrt2))
}

///|
/// 半正态分布的分位数函数：`-sigma * Phi^-1((1 - p) / 2)`。
/// `p` 必须落在 `[0, 1]`，端点分别取到 `0` 与 `+inf`。
pub fn half_normal_ppf(p : Double, sigma : Double) -> Double raise {
  _half_normal_check(sigma, "half_normal_ppf")
  if p < 0.0 || p > 1.0 {
    raise @core.OwlError::InvalidArgument(
      "half_normal_ppf: p must be inside [0, 1]",
    )
  }
  if p == 1.0 {
    return 1.0 / 0.0
  }
  -sigma * _gauss_ppf_std(0.5 * (1.0 - p))
}

///|
/// 半正态分布的生存函数反函数 `isf(p) = ppf(1 - p)`：`-sigma * Phi^-1(p / 2)`。
/// `p` 必须落在 `[0, 1]`，端点分别取到 `+inf` 与 `0`。
pub fn half_normal_isf(p : Double, sigma : Double) -> Double raise {
  _half_normal_check(sigma, "half_normal_isf")
  if p < 0.0 || p > 1.0 {
    raise @core.OwlError::InvalidArgument(
      "half_normal_isf: p must be inside [0, 1]",
    )
  }
  if p == 0.0 {
    return 1.0 / 0.0
  }
  -sigma * _gauss_ppf_std(0.5 * p)
}
