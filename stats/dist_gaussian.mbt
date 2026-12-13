///|
/// 高斯（正态）分布的密度与分布函数。移植自 owl_base_stats_dist_gaussian.ml，
/// 只覆盖 pdf / logpdf / cdf / logcdf / ppf / sf / logsf / isf 八个入口；
/// 采样仍是 `dist.mbt` 里的 `gaussian_rvs` / `std_gaussian_rvs`。
///
/// 精度口径：
/// - `pdf` / `logpdf` 对任意有限 `x` 稳定；`logpdf` 不经过 `exp`，大 `|z|` 不丢精度。
/// - `cdf` 用 `0.5 * erfc(-z/√2)`，`sf` 用 `0.5 * erfc(z/√2)`，两者互补但不互相相减。
/// - `logcdf` / `logsf` 直接对 `erfc` 取对数：`|z| > 37.5` 时 `erfc` 下溢为 0，
///   结果退化为 `-inf`（这一段的真实值已在 1e-300 以下，双精度无法表示）。
/// - `ppf` 用 Acklam 有理逼近 + 一步 Newton 修正，绝对误差在 `1e-12` 以内。

///|
/// 1/√(2π)。
let _gauss_inv_sqrt_2pi : Double = 0.3989422804014327

///|
/// √2。
let _gauss_sqrt2 : Double = 1.4142135623730951

///|
/// ln(√(2π))。
let _gauss_ln_sqrt_2pi : Double = 0.9189385332046727

///|
/// 参数校验：`sigma` 必须为正。
fn _gauss_check(sigma : Double, name : String) -> Unit raise {
  if sigma <= 0.0 {
    raise @core.OwlError::InvalidArgument("\{name}: sigma must be positive")
  }
}

///|
/// 标准正态分布函数 `Φ(z)`。
fn _gauss_cdf_std(z : Double) -> Double {
  0.5 * @maths.erfc(-z / _gauss_sqrt2)
}

///|
/// Acklam 逼近的下尾有理式，`r = sqrt(-2 ln p)`。
fn _gauss_tail_rational(r : Double) -> Double {
  let num = (
      (
        (
          (-0.007784894002430293 * r - 0.3223964580411365) * r -
          2.400758277161838
        ) *
        r -
        2.549732539343734
      ) *
      r +
      4.374664141464968
    ) *
    r +
    2.938163982698783
  let den = (
      ((0.007784695709041462 * r + 0.3224671290700398) * r + 2.445134137142996) *
      r +
      3.754408661907416
    ) *
    r +
    1.0
  num / den
}

///|
/// Acklam 逼近的中段有理式，`r = (p - 0.5)^2`。
fn _gauss_mid_rational(r : Double) -> Double {
  let num = (
      (
        (
          (-3.969683028665376e1 * r + 2.209460984245205e2) * r -
          2.759285104469687e2
        ) *
        r +
        1.38357751867269e2
      ) *
      r -
      3.066479806614716e1
    ) *
    r +
    2.506628277459239
  let den = (
      (
        (
          (-5.447609879822406e1 * r + 1.615858368580409e2) * r -
          1.556989798598866e2
        ) *
        r +
        6.680131188771972e1
      ) *
      r -
      1.328068155288572e1
    ) *
    r +
    1.0
  num / den
}

///|
/// 一步 Newton 修正：把 Acklam 的 1e-9 拉回 1e-15 量级。
fn _gauss_refine(z0 : Double, p : Double) -> Double {
  let err = _gauss_cdf_std(z0) - p
  let slope = _gauss_inv_sqrt_2pi * @math.exp(-0.5 * z0 * z0)
  z0 - err / slope
}

///|
/// 标准正态分位数 `Φ⁻¹(p)`：Acklam 逼近 + 一步 Newton 修正。
/// `p` 必须落在 `(0, 1)` 开区间，端点由调用方处理。
fn _gauss_ppf_std(p : Double) -> Double {
  let z0 = if p < 0.02425 {
    _gauss_tail_rational((-2.0 * @math.ln(p)).sqrt())
  } else if p <= 0.97575 {
    let q = p - 0.5
    q * _gauss_mid_rational(q * q)
  } else {
    -_gauss_tail_rational((-2.0 * @math.ln(1.0 - p)).sqrt())
  }
  _gauss_refine(z0, p)
}

///|
/// 正态分布 N(mu, sigma²) 的密度函数。
pub fn gaussian_pdf(x : Double, mu : Double, sigma : Double) -> Double raise {
  _gauss_check(sigma, "gaussian_pdf")
  let z = (x - mu) / sigma
  _gauss_inv_sqrt_2pi * @math.exp(-0.5 * z * z) / sigma
}

///|
/// 正态分布 N(mu, sigma²) 的对数密度函数；不经过 `exp`，大 `|z|` 不丢精度。
pub fn gaussian_logpdf(x : Double, mu : Double, sigma : Double) -> Double raise {
  _gauss_check(sigma, "gaussian_logpdf")
  let z = (x - mu) / sigma
  -0.5 * z * z - @math.ln(sigma) - _gauss_ln_sqrt_2pi
}

///|
/// 正态分布 N(mu, sigma²) 的分布函数。
pub fn gaussian_cdf(x : Double, mu : Double, sigma : Double) -> Double raise {
  _gauss_check(sigma, "gaussian_cdf")
  _gauss_cdf_std((x - mu) / sigma)
}

///|
/// 正态分布 N(mu, sigma²) 的对数分布函数；`|z| > 37.5` 时因 `erfc` 下溢返回 `-inf`。
pub fn gaussian_logcdf(x : Double, mu : Double, sigma : Double) -> Double raise {
  _gauss_check(sigma, "gaussian_logcdf")
  @math.ln(_gauss_cdf_std((x - mu) / sigma))
}

///|
/// 正态分布 N(mu, sigma²) 的上尾概率 `1 - cdf`；直接走 `erfc`，不与 `cdf` 相减。
pub fn gaussian_sf(x : Double, mu : Double, sigma : Double) -> Double raise {
  _gauss_check(sigma, "gaussian_sf")
  0.5 * @maths.erfc((x - mu) / sigma / _gauss_sqrt2)
}

///|
/// 正态分布 N(mu, sigma²) 的对数上尾概率；`|z| > 37.5` 时返回 `-inf`。
pub fn gaussian_logsf(x : Double, mu : Double, sigma : Double) -> Double raise {
  _gauss_check(sigma, "gaussian_logsf")
  @math.ln(0.5 * @maths.erfc((x - mu) / sigma / _gauss_sqrt2))
}

///|
/// 正态分布 N(mu, sigma²) 的分位数函数 `Φ⁻¹(p)`。
/// `p` 必须落在 `[0, 1]`；端点返回 `±inf`，与 `cdf` 的极限一致。
pub fn gaussian_ppf(p : Double, mu : Double, sigma : Double) -> Double raise {
  _gauss_check(sigma, "gaussian_ppf")
  if p < 0.0 || p > 1.0 {
    raise @core.OwlError::InvalidArgument(
      "gaussian_ppf: p must be inside [0, 1]",
    )
  }
  if p == 0.0 {
    return -1.0 / 0.0
  }
  if p == 1.0 {
    return 1.0 / 0.0
  }
  mu + sigma * _gauss_ppf_std(p)
}

///|
/// 正态分布的生存函数反函数 `isf(p) = ppf(1 - p)`。
/// `p` 必须落在 `[0, 1]`；端点返回 `±inf`。
pub fn gaussian_isf(p : Double, mu : Double, sigma : Double) -> Double raise {
  _gauss_check(sigma, "gaussian_isf")
  if p < 0.0 || p > 1.0 {
    raise @core.OwlError::InvalidArgument(
      "gaussian_isf: p must be inside [0, 1]",
    )
  }
  if p == 0.0 {
    return 1.0 / 0.0
  }
  if p == 1.0 {
    return -1.0 / 0.0
  }
  mu + sigma * _gauss_ppf_std(1.0 - p)
}
