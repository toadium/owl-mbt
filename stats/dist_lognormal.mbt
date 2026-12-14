///|
/// 对数正态分布 LogNormal(μ, σ) 的密度与分布函数（对数尺度参数 μ、σ > 0）。
/// - `cdf` / `sf` 直接落到 `gaussian_cdf` / `gaussian_sf` 的 `(ln x - μ)/σ` 上，两条尾不互相相减；
/// - `pdf` 走对数形式再 `exp`，σ 很小时不溢出中间量；
/// - `ppf` / `isf` 是闭式：`exp(μ + σ·Φ⁻¹(p))`，与高斯的反函数共用一套 Acklam + Newton。
/// 支撑区间 `(0, ∞)`；`x <= 0` 时密度与分布函数取 0。

///|
/// 参数校验：`sigma > 0`。
fn _lognormal_check(sigma : Double, name : String) -> Unit raise {
  if !(sigma > 0.0) {
    raise @core.OwlError::InvalidArgument("\{name}: sigma must be positive")
  }
}

///|
/// 对数正态分布 LogNormal(μ, σ) 的对数密度函数；`x <= 0` 时为 `-inf`。
pub fn lognormal_logpdf(
  x : Double,
  mu : Double,
  sigma : Double,
) -> Double raise {
  _lognormal_check(sigma, "lognormal_logpdf")
  if x <= 0.0 {
    return -1.0 / 0.0
  }
  let z = (@math.ln(x) - mu) / sigma
  -0.5 * z * z - @math.ln(x * sigma) - 0.5 * @math.ln(2.0 * 3.141592653589793)
}

///|
/// 对数正态分布 LogNormal(μ, σ) 的密度函数。
pub fn lognormal_pdf(x : Double, mu : Double, sigma : Double) -> Double raise {
  _lognormal_check(sigma, "lognormal_pdf")
  if x <= 0.0 {
    return 0.0
  }
  @math.exp(lognormal_logpdf(x, mu, sigma))
}

///|
/// 对数正态分布的分布函数 `Φ((ln x - μ)/σ)`。
pub fn lognormal_cdf(x : Double, mu : Double, sigma : Double) -> Double raise {
  _lognormal_check(sigma, "lognormal_cdf")
  if x <= 0.0 {
    return 0.0
  }
  gaussian_cdf((@math.ln(x) - mu) / sigma, 0.0, 1.0)
}

///|
/// 对数正态分布的对数分布函数；`x <= 0` 时返回 `-inf`。
pub fn lognormal_logcdf(
  x : Double,
  mu : Double,
  sigma : Double,
) -> Double raise {
  _lognormal_check(sigma, "lognormal_logcdf")
  if x <= 0.0 {
    return -1.0 / 0.0
  }
  gaussian_logcdf((@math.ln(x) - mu) / sigma, 0.0, 1.0)
}

///|
/// 对数正态分布的上尾概率 `1 - Φ((ln x - μ)/σ)`，走 `gaussian_sf` 不相减。
pub fn lognormal_sf(x : Double, mu : Double, sigma : Double) -> Double raise {
  _lognormal_check(sigma, "lognormal_sf")
  if x <= 0.0 {
    return 1.0
  }
  gaussian_sf((@math.ln(x) - mu) / sigma, 0.0, 1.0)
}

///|
/// 对数正态分布的对数上尾概率；`x <= 0` 时返回 0。
pub fn lognormal_logsf(x : Double, mu : Double, sigma : Double) -> Double raise {
  _lognormal_check(sigma, "lognormal_logsf")
  if x <= 0.0 {
    return 0.0
  }
  gaussian_logsf((@math.ln(x) - mu) / sigma, 0.0, 1.0)
}

///|
/// 对数正态分布的分位数函数 `exp(μ + σ·Φ⁻¹(p))`；`p` 必须落在 `[0, 1]`。
pub fn lognormal_ppf(p : Double, mu : Double, sigma : Double) -> Double raise {
  _lognormal_check(sigma, "lognormal_ppf")
  if p < 0.0 || p > 1.0 {
    raise @core.OwlError::InvalidArgument(
      "lognormal_ppf: p must be inside [0, 1]",
    )
  }
  if p == 0.0 {
    return 0.0
  }
  if p == 1.0 {
    return 1.0 / 0.0
  }
  @math.exp(mu + sigma * gaussian_ppf(p, 0.0, 1.0))
}

///|
/// 对数正态分布的生存函数反函数 `isf(p) = ppf(1 - p)`，走 `gaussian_isf` 不相减。
pub fn lognormal_isf(p : Double, mu : Double, sigma : Double) -> Double raise {
  _lognormal_check(sigma, "lognormal_isf")
  if p < 0.0 || p > 1.0 {
    raise @core.OwlError::InvalidArgument(
      "lognormal_isf: p must be inside [0, 1]",
    )
  }
  if p == 0.0 {
    return 1.0 / 0.0
  }
  if p == 1.0 {
    return 0.0
  }
  @math.exp(mu + sigma * gaussian_isf(p, 0.0, 1.0))
}
