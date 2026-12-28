///|
/// Moyal 分布 Moyal(mu, sigma) 的密度与分布函数。
/// `mu` 为位置参数（实数）、`sigma > 0` 为尺度参数，支撑为整条实轴。
/// 覆盖 pdf / logpdf / cdf / logcdf / sf / logsf / ppf / isf 八个入口。
///
/// 结构：取 `z = (x - mu) / sigma`、`t = exp(-z / 2)`：
/// - `f(x) = exp(-(z + exp(-z)) / 2) / (sigma sqrt(2 pi))`，`logpdf` 在对数域成型，
///   `pdf = exp(logpdf)`；
/// - `cdf = erfc(t / sqrt(2)) = 2 Phi(-t)`，`sf = erf(t / sqrt(2))`，两者互补但不互相相减；
/// - `logcdf = ln(2) + gaussian_logsf(t, 0, 1)`（大 `t` 时与 `gaussian_*` 同样在
///   `erfc` 下溢后返回 `-inf`）；`logsf = ln(erf(t / sqrt(2)))`；
/// - `ppf(q)`：由 `Phi(-t) = q / 2` 得 `t = Phi^{-1}(1 - q / 2) = gaussian_isf(q / 2)`，
///   `x = mu - 2 sigma ln(t)`；`isf(q)`：由 `Phi(t) = (1 + q) / 2` 得
///   `t = gaussian_ppf((1 + q) / 2)`，同一条 `x = mu - 2 sigma ln(t)`；
/// - 端点：`ppf(0) = isf(1) = -inf`、`ppf(1) = isf(0) = +inf`。

///|
/// `ln(sqrt(2 pi))`。
let _moyal_ln_sqrt_2pi : Double = 0.9189385332046727

///|
/// `ln 2`。
let _moyal_ln_two : Double = 0.6931471805599453

///|
/// `1 / sqrt(2)`。
let _moyal_inv_sqrt2 : Double = 0.7071067811865475

///|
/// 参数校验：`sigma > 0`。
fn _moyal_check(sigma : Double, name : String) -> Unit raise {
  if !(sigma > 0.0) {
    raise @core.OwlError::InvalidArgument("\{name}: sigma must be positive")
  }
}

///|
/// 标准化变量 `z = (x - mu) / sigma`。
fn _moyal_z(x : Double, mu : Double, sigma : Double) -> Double {
  (x - mu) / sigma
}

///|
/// Moyal 分布的对数密度函数：
/// `-0.5 ln(2 pi) - ln(sigma) - z / 2 - exp(-z) / 2`。
pub fn moyal_logpdf(x : Double, mu : Double, sigma : Double) -> Double raise {
  _moyal_check(sigma, "moyal_logpdf")
  let z = _moyal_z(x, mu, sigma)
  -_moyal_ln_sqrt_2pi - @math.ln(sigma) - 0.5 * z - 0.5 * @math.exp(-z)
}

///|
/// Moyal 分布的密度函数。
pub fn moyal_pdf(x : Double, mu : Double, sigma : Double) -> Double raise {
  @math.exp(moyal_logpdf(x, mu, sigma))
}

///|
/// Moyal 分布的分布函数 `erfc(exp(-z / 2) / sqrt(2))`。
pub fn moyal_cdf(x : Double, mu : Double, sigma : Double) -> Double raise {
  _moyal_check(sigma, "moyal_cdf")
  let t = @math.exp(-0.5 * _moyal_z(x, mu, sigma))
  @maths.erfc(t * _moyal_inv_sqrt2)
}

///|
/// Moyal 分布的对数分布函数：`ln 2 + ln Phi(-t)`，`t = exp(-z / 2)`。
pub fn moyal_logcdf(x : Double, mu : Double, sigma : Double) -> Double raise {
  _moyal_check(sigma, "moyal_logcdf")
  let t = @math.exp(-0.5 * _moyal_z(x, mu, sigma))
  _moyal_ln_two + gaussian_logsf(t, 0.0, 1.0)
}

///|
/// Moyal 分布的上尾概率 `erf(exp(-z / 2) / sqrt(2))`，不与 `cdf` 相减。
pub fn moyal_sf(x : Double, mu : Double, sigma : Double) -> Double raise {
  _moyal_check(sigma, "moyal_sf")
  let t = @math.exp(-0.5 * _moyal_z(x, mu, sigma))
  @maths.erf(t * _moyal_inv_sqrt2)
}

///|
/// Moyal 分布的对数上尾概率：`ln(erf(exp(-z / 2) / sqrt(2)))`。
pub fn moyal_logsf(x : Double, mu : Double, sigma : Double) -> Double raise {
  _moyal_check(sigma, "moyal_logsf")
  let t = @math.exp(-0.5 * _moyal_z(x, mu, sigma))
  @math.ln(@maths.erf(t * _moyal_inv_sqrt2))
}

///|
/// Moyal 分布的分位数函数。`q` 必须落在 `[0, 1]`，
/// 端点取到 `-inf` / `+inf`。
pub fn moyal_ppf(q : Double, mu : Double, sigma : Double) -> Double raise {
  _moyal_check(sigma, "moyal_ppf")
  if q < 0.0 || q > 1.0 {
    raise @core.OwlError::InvalidArgument("moyal_ppf: q must be inside [0, 1]")
  }
  if q <= 0.0 {
    return -1.0 / 0.0
  }
  if q >= 1.0 {
    return 1.0 / 0.0
  }
  let t = gaussian_isf(0.5 * q, 0.0, 1.0)
  mu - 2.0 * sigma * @math.ln(t)
}

///|
/// Moyal 分布的生存函数反函数 `isf(q)`：由 `t = Phi^{-1}((1 + q) / 2)` 与
/// `x = mu - 2 sigma ln(t)` 给出，端点取到 `+inf` / `-inf`。
pub fn moyal_isf(q : Double, mu : Double, sigma : Double) -> Double raise {
  _moyal_check(sigma, "moyal_isf")
  if q < 0.0 || q > 1.0 {
    raise @core.OwlError::InvalidArgument("moyal_isf: q must be inside [0, 1]")
  }
  if q <= 0.0 {
    return 1.0 / 0.0
  }
  if q >= 1.0 {
    return -1.0 / 0.0
  }
  let t = gaussian_ppf(0.5 + 0.5 * q, 0.0, 1.0)
  mu - 2.0 * sigma * @math.ln(t)
}
