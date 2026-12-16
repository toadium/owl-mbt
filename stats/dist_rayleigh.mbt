///|
/// Rayleigh 分布 Rayleigh(sigma) 的密度与分布函数。移植自 owl 的 ox_rayleigh 一节，
/// 覆盖 pdf / logpdf / cdf / logcdf / ppf / sf / logsf / isf 八个入口；
/// 采样仍是 `dist.mbt` 里的 `rayleigh_rvs`。
///
/// 精度口径：
/// - 尺度 `sigma > 0`；支撑 `x >= 0`，`x < 0` 时密度与分布函数都为 0；`x = 0` 处密度为 0、`logpdf = -inf`；
/// - 全程只用 `t = x² / (2 sigma²)`：`sf = exp(-t)`、`logsf = -t`，右尾不经过 `1 - cdf`；
/// - `cdf = -expm1(-t)`，小 `t` 一侧靠 `expm1` 保有效位；
/// - `logcdf = log1p(-exp(-t))`，右尾退化为 `-exp(-t)` 而不下溢；
/// - `ppf(p) = sigma sqrt(-2 log1p(-p))`、`isf(p) = sigma sqrt(-2 ln p)`，端点 `0` / `+inf`。

///|
/// 参数校验：`sigma > 0`。
fn _rayleigh_check(sigma : Double, name : String) -> Unit raise {
  if !(sigma > 0.0) {
    raise @core.OwlError::InvalidArgument("\{name}: sigma must be positive")
  }
}

///|
/// Rayleigh 分布 Rayleigh(sigma) 的密度函数：`x / sigma² * exp(-x² / (2 sigma²))`。
pub fn rayleigh_pdf(x : Double, sigma : Double) -> Double raise {
  _rayleigh_check(sigma, "rayleigh_pdf")
  if x < 0.0 {
    return 0.0
  }
  let s2 = sigma * sigma
  x / s2 * @math.exp(-(x * x) / (2.0 * s2))
}

///|
/// Rayleigh 分布的对数密度函数：`ln x - 2 ln sigma - x² / (2 sigma²)`。
pub fn rayleigh_logpdf(x : Double, sigma : Double) -> Double raise {
  _rayleigh_check(sigma, "rayleigh_logpdf")
  if x <= 0.0 {
    return -1.0 / 0.0
  }
  @math.ln(x) - 2.0 * @math.ln(sigma) - x * x / (2.0 * sigma * sigma)
}

///|
/// Rayleigh 分布的分布函数：`1 - exp(-x² / (2 sigma²))`，小 `x` 用 `expm1` 保精度。
pub fn rayleigh_cdf(x : Double, sigma : Double) -> Double raise {
  _rayleigh_check(sigma, "rayleigh_cdf")
  if x < 0.0 {
    return 0.0
  }
  -@maths.expm1(-(x * x) / (2.0 * sigma * sigma))
}

///|
/// Rayleigh 分布的对数分布函数：`log1p(-exp(-t))`，右尾衰减为 `-exp(-t)`。
pub fn rayleigh_logcdf(x : Double, sigma : Double) -> Double raise {
  _rayleigh_check(sigma, "rayleigh_logcdf")
  if x < 0.0 {
    return -1.0 / 0.0
  }
  @maths.log1p(-@math.exp(-(x * x) / (2.0 * sigma * sigma)))
}

///|
/// Rayleigh 分布的上尾概率 `1 - cdf`：`exp(-x² / (2 sigma²))`，不做相减。
pub fn rayleigh_sf(x : Double, sigma : Double) -> Double raise {
  _rayleigh_check(sigma, "rayleigh_sf")
  if x < 0.0 {
    return 1.0
  }
  @math.exp(-(x * x) / (2.0 * sigma * sigma))
}

///|
/// Rayleigh 分布的对数上尾概率：`-x² / (2 sigma²)`，远右尾不丢位数。
pub fn rayleigh_logsf(x : Double, sigma : Double) -> Double raise {
  _rayleigh_check(sigma, "rayleigh_logsf")
  if x < 0.0 {
    return 0.0
  }
  -(x * x) / (2.0 * sigma * sigma)
}

///|
/// Rayleigh 分布的分位数函数：`sigma sqrt(-2 log1p(-p))`。
/// `p` 必须落在 `[0, 1]`，端点分别取到 `0` 与 `+inf`。
pub fn rayleigh_ppf(p : Double, sigma : Double) -> Double raise {
  _rayleigh_check(sigma, "rayleigh_ppf")
  if p < 0.0 || p > 1.0 {
    raise @core.OwlError::InvalidArgument(
      "rayleigh_ppf: p must be inside [0, 1]",
    )
  }
  sigma * @maths.sqrt(-2.0 * @maths.log1p(-p))
}

///|
/// Rayleigh 分布的生存函数反函数 `isf(p) = ppf(1 - p)`：`sigma sqrt(-2 ln p)`。
/// `p` 必须落在 `[0, 1]`，端点分别取到 `+inf` 与 `0`。
pub fn rayleigh_isf(p : Double, sigma : Double) -> Double raise {
  _rayleigh_check(sigma, "rayleigh_isf")
  if p < 0.0 || p > 1.0 {
    raise @core.OwlError::InvalidArgument(
      "rayleigh_isf: p must be inside [0, 1]",
    )
  }
  sigma * @maths.sqrt(-2.0 * @math.ln(p))
}
