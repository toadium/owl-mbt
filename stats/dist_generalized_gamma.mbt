///|
/// 广义 Gamma 分布（Stacy 1962）的密度与分布函数。
/// 形状 `a > 0`、尺度 `d > 0`、幂 `p > 0`，支撑 `[0, +inf)`。
/// 覆盖 pdf / logpdf / cdf / logcdf / sf / logsf / ppf / isf 八个入口。
///
/// 结构：记 `t = (x / d)^p`：
/// - `cdf = P(a, t)`、`sf = Q(a, t)` 直接落在 `maths.gamma_p` / `maths.gamma_q` 上，
///   上尾不经过 `1 - cdf` 相减；
/// - `logpdf = ln p - ln d - ln Gamma(a) + (a p - 1) ln(x / d) - t`，`pdf = exp(logpdf)`；
/// - `ppf(q) = d * gamma_ppf(q, a, 1)^(1 / p)`、`isf(q) = d * gamma_isf(q, a, 1)^(1 / p)`；
/// - 支撑外 `x < 0` 取零密度与端点分布值；`x = 0` 按 `a p` 与 1 的大小取极限；
/// - 端点：`ppf(0) = isf(1) = 0`、`ppf(1) = isf(0) = +inf`。
///
/// 特例：`a = 1` 退化为 Weibull(shape = p, scale = d)，`p = 1` 退化为 Gamma(a, d)。

///|
/// 参数校验：`a > 0`、`d > 0`、`p > 0`。
fn _generalized_gamma_check(
  a : Double,
  d : Double,
  p : Double,
  name : String,
) -> Unit raise {
  if !(a > 0.0) {
    raise @core.OwlError::InvalidArgument("\{name}: a must be positive")
  }
  if !(d > 0.0) {
    raise @core.OwlError::InvalidArgument("\{name}: d must be positive")
  }
  if !(p > 0.0) {
    raise @core.OwlError::InvalidArgument("\{name}: p must be positive")
  }
}

///|
/// 广义 Gamma 分布的对数密度函数；`x < 0` 为 `-inf`。
pub fn generalized_gamma_logpdf(
  x : Double,
  a : Double,
  d : Double,
  p : Double,
) -> Double raise {
  _generalized_gamma_check(a, d, p, "generalized_gamma_logpdf")
  if x < 0.0 {
    return -1.0 / 0.0
  }
  if x == 0.0 {
    let ap = a * p
    if ap < 1.0 {
      return 1.0 / 0.0
    }
    if ap > 1.0 {
      return -1.0 / 0.0
    }
    return @math.ln(p) - @math.ln(d) - @maths.log_gamma(a)
  }
  let r = x / d
  let t = @maths.pow(r, p)
  @math.ln(p) -
  @math.ln(d) -
  @maths.log_gamma(a) +
  (a * p - 1.0) * @math.ln(r) -
  t
}

///|
/// 广义 Gamma 分布的密度函数。
pub fn generalized_gamma_pdf(
  x : Double,
  a : Double,
  d : Double,
  p : Double,
) -> Double raise {
  _generalized_gamma_check(a, d, p, "generalized_gamma_pdf")
  if x < 0.0 {
    return 0.0
  }
  @math.exp(generalized_gamma_logpdf(x, a, d, p))
}

///|
/// 广义 Gamma 分布的分布函数 `P(a, (x / d)^p)`。
pub fn generalized_gamma_cdf(
  x : Double,
  a : Double,
  d : Double,
  p : Double,
) -> Double raise {
  _generalized_gamma_check(a, d, p, "generalized_gamma_cdf")
  if x <= 0.0 {
    return 0.0
  }
  @maths.gamma_p(a, @maths.pow(x / d, p))
}

///|
/// 广义 Gamma 分布的对数分布函数；下溢时返回 `-inf`。
pub fn generalized_gamma_logcdf(
  x : Double,
  a : Double,
  d : Double,
  p : Double,
) -> Double raise {
  _generalized_gamma_check(a, d, p, "generalized_gamma_logcdf")
  if x <= 0.0 {
    return -1.0 / 0.0
  }
  @math.ln(@maths.gamma_p(a, @maths.pow(x / d, p)))
}

///|
/// 广义 Gamma 分布的上尾概率 `Q(a, (x / d)^p)`，不与 `cdf` 相减。
pub fn generalized_gamma_sf(
  x : Double,
  a : Double,
  d : Double,
  p : Double,
) -> Double raise {
  _generalized_gamma_check(a, d, p, "generalized_gamma_sf")
  if x <= 0.0 {
    return 1.0
  }
  @maths.gamma_q(a, @maths.pow(x / d, p))
}

///|
/// 广义 Gamma 分布的对数上尾概率；下溢时返回 `-inf`。
pub fn generalized_gamma_logsf(
  x : Double,
  a : Double,
  d : Double,
  p : Double,
) -> Double raise {
  _generalized_gamma_check(a, d, p, "generalized_gamma_logsf")
  if x <= 0.0 {
    return 0.0
  }
  @math.ln(@maths.gamma_q(a, @maths.pow(x / d, p)))
}

///|
/// 广义 Gamma 分布的分位数函数：`d * gamma_ppf(q, a, 1)^(1 / p)`。
/// `q` 必须落在 `[0, 1]`，端点取到 `0` 与 `+inf`。
pub fn generalized_gamma_ppf(
  q : Double,
  a : Double,
  d : Double,
  p : Double,
) -> Double raise {
  _generalized_gamma_check(a, d, p, "generalized_gamma_ppf")
  if q < 0.0 || q > 1.0 {
    raise @core.OwlError::InvalidArgument(
      "generalized_gamma_ppf: q must be inside [0, 1]",
    )
  }
  if q <= 0.0 {
    return 0.0
  }
  if q >= 1.0 {
    return 1.0 / 0.0
  }
  d * @maths.pow(gamma_ppf(q, a, 1.0), 1.0 / p)
}

///|
/// 广义 Gamma 分布的生存函数反函数：`d * gamma_isf(q, a, 1)^(1 / p)`。
/// `q` 必须落在 `[0, 1]`，端点取到 `+inf` 与 `0`。
pub fn generalized_gamma_isf(
  q : Double,
  a : Double,
  d : Double,
  p : Double,
) -> Double raise {
  _generalized_gamma_check(a, d, p, "generalized_gamma_isf")
  if q < 0.0 || q > 1.0 {
    raise @core.OwlError::InvalidArgument(
      "generalized_gamma_isf: q must be inside [0, 1]",
    )
  }
  if q <= 0.0 {
    return 1.0 / 0.0
  }
  if q >= 1.0 {
    return 0.0
  }
  d * @maths.pow(gamma_isf(q, a, 1.0), 1.0 / p)
}
