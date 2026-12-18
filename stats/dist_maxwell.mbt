///|
/// Maxwell–Boltzmann 分布 Maxwell(sigma) 的密度与分布函数。覆盖 pdf / logpdf / cdf /
/// logcdf / ppf / sf / logsf / isf 八个入口。
///
/// 精度口径：
/// - 尺度 `sigma > 0`；支撑 `x >= 0`，`x < 0` 由 `_maxwell_clamp` 夹到 0；
/// - 记 `s = x / sigma`：`s^2 = x^2 / sigma^2` 就是 `chi2(3)`（即 `Gamma(3/2, 2)`），
///   于是四个尾量直接委托给 `gamma_cdf` / `gamma_logcdf` / `gamma_sf` / `gamma_logsf`
///   在 `shape = 1.5`、`scale = 2` 上的实现，与卡方路径逐位同源，不再另写一份级数；
/// - `pdf = sqrt(2 / pi) s^2 exp(-s^2 / 2) / sigma`、`logpdf = ln(2/pi)/2 + 2 ln s - s^2/2 - ln sigma`，
///   `logpdf` 不经过 `exp`；`x = 0` 处 `pdf = 0`、`logpdf = -inf`；
/// - `ppf(p) = sigma sqrt(chi2_ppf(p, 3))`、`isf(p) = sigma sqrt(chi2_isf(p, 3))`，
///   端点 `0` / `+inf`。

///|
/// `sqrt(2 / pi)`。
let _maxwell_sqrt_2_over_pi : Double = 0.7978845608028654

///|
/// `ln(2 / pi) / 2`，即 `ln sqrt(2 / pi)`。
let _maxwell_ln_2pi_half : Double = -0.22579135264472744

///|
/// 把 `x` 夹到 `[0, +inf)`：支撑外取 `x = 0` 的右极限。
fn _maxwell_clamp(x : Double) -> Double {
  if x < 0.0 {
    0.0
  } else {
    x
  }
}

///|
/// 参数校验：`sigma > 0`。
fn _maxwell_check(sigma : Double, name : String) -> Unit raise {
  if !(sigma > 0.0) {
    raise @core.OwlError::InvalidArgument("\{name}: sigma must be positive")
  }
}

///|
/// Maxwell 分布的密度函数：`sqrt(2 / pi) s^2 exp(-s^2 / 2) / sigma`。
pub fn maxwell_pdf(x : Double, sigma : Double) -> Double raise {
  _maxwell_check(sigma, "maxwell_pdf")
  let s = _maxwell_clamp(x) / sigma
  _maxwell_sqrt_2_over_pi * s * s * @math.exp(-0.5 * s * s) / sigma
}

///|
/// Maxwell 分布的对数密度函数：`ln(2/pi)/2 + 2 ln s - s^2/2 - ln sigma`。
pub fn maxwell_logpdf(x : Double, sigma : Double) -> Double raise {
  _maxwell_check(sigma, "maxwell_logpdf")
  let s = _maxwell_clamp(x) / sigma
  _maxwell_ln_2pi_half + 2.0 * @math.ln(s) - 0.5 * s * s - @math.ln(sigma)
}

///|
/// Maxwell 分布的分布函数：`P(3/2, s^2 / 2)`，委托给 `Gamma(3/2, 2)`。
pub fn maxwell_cdf(x : Double, sigma : Double) -> Double raise {
  _maxwell_check(sigma, "maxwell_cdf")
  let s = _maxwell_clamp(x) / sigma
  gamma_cdf(s * s, 1.5, 2.0)
}

///|
/// Maxwell 分布的对数分布函数：委托给 `Gamma(3/2, 2)`，`x = 0` 处返回 `-inf`。
pub fn maxwell_logcdf(x : Double, sigma : Double) -> Double raise {
  _maxwell_check(sigma, "maxwell_logcdf")
  let s = _maxwell_clamp(x) / sigma
  gamma_logcdf(s * s, 1.5, 2.0)
}

///|
/// Maxwell 分布的上尾概率 `1 - cdf`：委托给 `Gamma(3/2, 2)` 的上尾，不与 `cdf` 相减。
pub fn maxwell_sf(x : Double, sigma : Double) -> Double raise {
  _maxwell_check(sigma, "maxwell_sf")
  let s = _maxwell_clamp(x) / sigma
  gamma_sf(s * s, 1.5, 2.0)
}

///|
/// Maxwell 分布的对数上尾概率：委托给 `Gamma(3/2, 2)` 的对数上尾。
pub fn maxwell_logsf(x : Double, sigma : Double) -> Double raise {
  _maxwell_check(sigma, "maxwell_logsf")
  let s = _maxwell_clamp(x) / sigma
  gamma_logsf(s * s, 1.5, 2.0)
}

///|
/// Maxwell 分布的分位数函数：`sigma sqrt(chi2_ppf(p, 3))`。
/// `p` 必须落在 `[0, 1]`，端点分别取到 `0` 与 `+inf`。
pub fn maxwell_ppf(p : Double, sigma : Double) -> Double raise {
  _maxwell_check(sigma, "maxwell_ppf")
  if p < 0.0 || p > 1.0 {
    raise @core.OwlError::InvalidArgument(
      "maxwell_ppf: p must be inside [0, 1]",
    )
  }
  sigma * @maths.sqrt(gamma_ppf(p, 1.5, 2.0))
}

///|
/// Maxwell 分布的生存函数反函数 `isf(p) = ppf(1 - p)`：`sigma sqrt(chi2_isf(p, 3))`。
/// `p` 必须落在 `[0, 1]`，端点分别取到 `+inf` 与 `0`。
pub fn maxwell_isf(p : Double, sigma : Double) -> Double raise {
  _maxwell_check(sigma, "maxwell_isf")
  if p < 0.0 || p > 1.0 {
    raise @core.OwlError::InvalidArgument(
      "maxwell_isf: p must be inside [0, 1]",
    )
  }
  sigma * @maths.sqrt(gamma_isf(p, 1.5, 2.0))
}
