///|
/// 截断正态分布 TruncatedNormal(mu, sigma^2; [a, b])：`N(mu, sigma^2)` 条件化在 `[a, b]` 上。
/// 覆盖 pdf / logpdf / cdf / logcdf / sf / logsf / ppf / isf 八个入口。
///
/// 精度口径：
/// - 参数 `sigma > 0` 且 `a < b`（`a`、`b` 为有限实数，支撑闭区间 `[a, b]`）；
/// - 归一化常数 `Z = Phi(B) - Phi(A)` 由 `_tn_interval` 计算：两端同处一侧尾部时改用
///   `erfc` 相减（`erfc(A/√2) - erfc(B/√2)`），避开 `Phi` 在 1 附近的相消；
/// - `cdf(x) = (Phi(z) - Phi(A)) / Z`、`sf(x) = (Phi(B) - Phi(z)) / Z` 各自算段内的
///   概率差，**上尾不与 `cdf` 相减**；
/// - `logpdf = -z²/2 - ln(2π)/2 - ln(sigma) - ln(Z)`，支撑外取 `-inf`；
/// - `ppf` / `isf` 走标准正态分位：`Phi(A) > 0.5`（区间在均值右侧）时改用上尾形式
///   `sf(z) = sf(A) - q Z`（`isf` 为 `sf(z) = sf(B) + q Z`），其余情形用下尾形式，
///   两端精确落到 `a` 与 `b`；
/// - `logcdf` / `logsf` 取 `ln(cdf)` / `ln(sf)`，深尾时受归一化常数限制。
/// `[a, b] = [-inf, +inf]` 时即退化为 `N(mu, sigma^2)`。

///|
let _tn_sqrt2 : Double = 1.4142135623730951

///|
let _tn_log_sqrt_2pi : Double = 0.9189385332046727

///|
/// 参数校验：`sigma > 0` 且 `a < b`。
fn _truncnorm_check(
  sigma : Double,
  a : Double,
  b : Double,
  name : String,
) -> Unit raise {
  if !(sigma > 0.0) {
    raise @core.OwlError::InvalidArgument("\{name}: sigma must be positive")
  }
  if !(a < b) {
    raise @core.OwlError::InvalidArgument("\{name}: a must be smaller than b")
  }
}

///|
/// `Phi(hi) - Phi(lo)`（标准化的上下界）；两端同处一侧尾部时用 `erfc` 相减，
/// 跨零点时用 `erfc` 的负半轴形式，两条路径都不做 `1 - 1` 的相消。
fn _tn_interval(
  lo : Double,
  hi : Double,
  mu : Double,
  sigma : Double,
) -> Double {
  let xs = (lo - mu) / sigma
  let ys = (hi - mu) / sigma
  if xs > 0.0 || ys < 0.0 {
    0.5 * (@maths.erfc(xs / _tn_sqrt2) - @maths.erfc(ys / _tn_sqrt2))
  } else {
    0.5 * (@maths.erfc(-ys / _tn_sqrt2) - @maths.erfc(-xs / _tn_sqrt2))
  }
}

///|
/// 截断正态分布的对数密度函数；支撑 `[a, b]` 之外返回 `-inf`。
pub fn truncated_normal_logpdf(
  x : Double,
  mu : Double,
  sigma : Double,
  a : Double,
  b : Double,
) -> Double raise {
  _truncnorm_check(sigma, a, b, "truncated_normal_logpdf")
  if x < a || x > b {
    return -1.0 / 0.0
  }
  let z = (x - mu) / sigma
  let z0 = _tn_interval(a, b, mu, sigma)
  -0.5 * z * z - _tn_log_sqrt_2pi - @math.ln(sigma) - @math.ln(z0)
}

///|
/// 截断正态分布的密度函数；支撑 `[a, b]` 之外返回 `0`。
pub fn truncated_normal_pdf(
  x : Double,
  mu : Double,
  sigma : Double,
  a : Double,
  b : Double,
) -> Double raise {
  @math.exp(truncated_normal_logpdf(x, mu, sigma, a, b))
}

///|
/// 截断正态分布的分布函数；`x <= a` 取 `0`，`x >= b` 取 `1`。
pub fn truncated_normal_cdf(
  x : Double,
  mu : Double,
  sigma : Double,
  a : Double,
  b : Double,
) -> Double raise {
  _truncnorm_check(sigma, a, b, "truncated_normal_cdf")
  if x <= a {
    return 0.0
  }
  if x >= b {
    return 1.0
  }
  _tn_interval(a, x, mu, sigma) / _tn_interval(a, b, mu, sigma)
}

///|
/// 截断正态分布的对数分布函数；`x <= a` 返回 `-inf`。
pub fn truncated_normal_logcdf(
  x : Double,
  mu : Double,
  sigma : Double,
  a : Double,
  b : Double,
) -> Double raise {
  @math.ln(truncated_normal_cdf(x, mu, sigma, a, b))
}

///|
/// 截断正态分布的上尾概率 `P(X > x | a <= X <= b)`：直接算 `[x, b]` 段，
/// 不与 `cdf` 相减。
pub fn truncated_normal_sf(
  x : Double,
  mu : Double,
  sigma : Double,
  a : Double,
  b : Double,
) -> Double raise {
  _truncnorm_check(sigma, a, b, "truncated_normal_sf")
  if x <= a {
    return 1.0
  }
  if x >= b {
    return 0.0
  }
  _tn_interval(x, b, mu, sigma) / _tn_interval(a, b, mu, sigma)
}

///|
/// 截断正态分布的对数上尾概率；`x >= b` 返回 `-inf`。
pub fn truncated_normal_logsf(
  x : Double,
  mu : Double,
  sigma : Double,
  a : Double,
  b : Double,
) -> Double raise {
  @math.ln(truncated_normal_sf(x, mu, sigma, a, b))
}

///|
/// 截断正态分布的分位数函数。`q` 必须落在 `[0, 1]`，端点分别取到 `a` 与 `b`。
pub fn truncated_normal_ppf(
  q : Double,
  mu : Double,
  sigma : Double,
  a : Double,
  b : Double,
) -> Double raise {
  _truncnorm_check(sigma, a, b, "truncated_normal_ppf")
  if q < 0.0 || q > 1.0 {
    raise @core.OwlError::InvalidArgument(
      "truncated_normal_ppf: q must be inside [0, 1]",
    )
  }
  if q <= 0.0 {
    return a
  }
  if q >= 1.0 {
    return b
  }
  let z0 = _tn_interval(a, b, mu, sigma)
  let target = if (a - mu) / sigma > 0.0 {
    gaussian_isf(
      (gaussian_sf(a, mu, sigma) - q * z0).max(0.0).min(1.0),
      mu,
      sigma,
    )
  } else {
    gaussian_ppf(
      (gaussian_cdf(a, mu, sigma) + q * z0).max(0.0).min(1.0),
      mu,
      sigma,
    )
  }
  target
}

///|
/// 截断正态分布的生存函数反函数 `isf(q)`。`q` 必须落在 `[0, 1]`，
/// 端点分别取到 `b` 与 `a`。
pub fn truncated_normal_isf(
  q : Double,
  mu : Double,
  sigma : Double,
  a : Double,
  b : Double,
) -> Double raise {
  _truncnorm_check(sigma, a, b, "truncated_normal_isf")
  if q < 0.0 || q > 1.0 {
    raise @core.OwlError::InvalidArgument(
      "truncated_normal_isf: q must be inside [0, 1]",
    )
  }
  if q <= 0.0 {
    return b
  }
  if q >= 1.0 {
    return a
  }
  let z0 = _tn_interval(a, b, mu, sigma)
  let target = if (a - mu) / sigma > 0.0 {
    gaussian_isf(
      (gaussian_sf(b, mu, sigma) + q * z0).max(0.0).min(1.0),
      mu,
      sigma,
    )
  } else {
    gaussian_ppf(
      (gaussian_cdf(b, mu, sigma) - q * z0).max(0.0).min(1.0),
      mu,
      sigma,
    )
  }
  target
}
