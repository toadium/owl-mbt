///|
/// 对数 Cauchy 分布 LogCauchy(mu, sigma)（`exp(mu + sigma T)`，`T` 为标准 Cauchy）
/// 的密度与分布函数。覆盖 pdf / logpdf / cdf / logcdf / ppf / sf / logsf / isf 八个入口。
///
/// 精度口径：
/// - 位置 `mu` 任意实数、尺度 `sigma > 0`；支撑 `x > 0`，`x <= 0` 时密度与下尾都取 0；
/// - 记 `z = (ln x - mu) / sigma`：`cdf` 与 `sf` 都用 `atan` 的倒数形式
///   （`z < 0` 时 `cdf = atan(-1/z) / pi`，`z >= 0` 时 `cdf = 1 - atan(1/z) / pi`），
///   左右尾都不做 `0.5 ± atan(z)/pi` 的相消，`z -> ±inf` 时相对误差不放大；
/// - `logcdf = ln(cdf)`、`logsf = ln(sf)`，因为 `cdf` / `sf` 本身在尾部已是相对准确的小量，
///   取对数不再丢位数；
/// - `pdf = 1 / (x pi sigma (1 + z^2))`、`logpdf = -ln x - ln(pi sigma) - log1p(z^2)`；
/// - `ppf(p) = exp(mu + sigma tan(pi (p - 1/2)))`、`isf(p) = exp(mu - sigma tan(pi (p - 1/2)))`；
///   端点 `0` / `+inf`，其中 `p = 1` 一侧靠 `exp` 溢出得到 `+inf`（`tan(pi/2)` 在双精度下
///   约为 `1.6e16`，`sigma` 足够大时 `exp` 必然上溢）。

///|
/// `pi`。
let _log_cauchy_pi : Double = 3.141592653589793

///|
/// 参数校验：`sigma > 0`。
fn _log_cauchy_check(sigma : Double, name : String) -> Unit raise {
  if !(sigma > 0.0) {
    raise @core.OwlError::InvalidArgument("\{name}: sigma must be positive")
  }
}

///|
/// 标准对数 Cauchy 的分布函数：`z < 0` 走 `atan(-1/z) / pi`，`z >= 0` 走
/// `1 - atan(1/z) / pi`，两端都不与 `0.5` 相消。
fn _log_cauchy_cdf_z(z : Double) -> Double {
  if z < 0.0 {
    @math.atan(-1.0 / z) / _log_cauchy_pi
  } else {
    1.0 - @math.atan(1.0 / z) / _log_cauchy_pi
  }
}

///|
/// 标准对数 Cauchy 的上尾概率 `1 - cdf`，与 `_log_cauchy_cdf_z` 互补但不互相相减。
fn _log_cauchy_sf_z(z : Double) -> Double {
  if z < 0.0 {
    1.0 - @math.atan(-1.0 / z) / _log_cauchy_pi
  } else {
    @math.atan(1.0 / z) / _log_cauchy_pi
  }
}

///|
/// 对数 Cauchy 分布的密度函数：`1 / (x pi sigma (1 + z^2))`。
pub fn log_cauchy_pdf(x : Double, mu : Double, sigma : Double) -> Double raise {
  _log_cauchy_check(sigma, "log_cauchy_pdf")
  if x <= 0.0 {
    return 0.0
  }
  let z = (@math.ln(x) - mu) / sigma
  1.0 / (x * _log_cauchy_pi * sigma * (1.0 + z * z))
}

///|
/// 对数 Cauchy 分布的对数密度函数：`-ln x - ln(pi sigma) - log1p(z^2)`。
pub fn log_cauchy_logpdf(
  x : Double,
  mu : Double,
  sigma : Double,
) -> Double raise {
  _log_cauchy_check(sigma, "log_cauchy_logpdf")
  if x <= 0.0 {
    return -1.0 / 0.0
  }
  let z = (@math.ln(x) - mu) / sigma
  -@math.ln(x) - @math.ln(_log_cauchy_pi * sigma) - @maths.log1p(z * z)
}

///|
/// 对数 Cauchy 分布的分布函数：`0.5 + atan(z) / pi` 的反数形式，`x <= 0` 时为 0。
pub fn log_cauchy_cdf(x : Double, mu : Double, sigma : Double) -> Double raise {
  _log_cauchy_check(sigma, "log_cauchy_cdf")
  if x <= 0.0 {
    return 0.0
  }
  _log_cauchy_cdf_z((@math.ln(x) - mu) / sigma)
}

///|
/// 对数 Cauchy 分布的对数分布函数：`ln(cdf)`；`x <= 0` 时为 `-inf`。
pub fn log_cauchy_logcdf(
  x : Double,
  mu : Double,
  sigma : Double,
) -> Double raise {
  _log_cauchy_check(sigma, "log_cauchy_logcdf")
  if x <= 0.0 {
    return -1.0 / 0.0
  }
  @math.ln(_log_cauchy_cdf_z((@math.ln(x) - mu) / sigma))
}

///|
/// 对数 Cauchy 分布的上尾概率 `1 - cdf`，不与 `cdf` 相减；`x <= 0` 时为 1。
pub fn log_cauchy_sf(x : Double, mu : Double, sigma : Double) -> Double raise {
  _log_cauchy_check(sigma, "log_cauchy_sf")
  if x <= 0.0 {
    return 1.0
  }
  _log_cauchy_sf_z((@math.ln(x) - mu) / sigma)
}

///|
/// 对数 Cauchy 分布的对数上尾概率：`ln(sf)`；`x <= 0` 时为 0。
pub fn log_cauchy_logsf(
  x : Double,
  mu : Double,
  sigma : Double,
) -> Double raise {
  _log_cauchy_check(sigma, "log_cauchy_logsf")
  if x <= 0.0 {
    return 0.0
  }
  @math.ln(_log_cauchy_sf_z((@math.ln(x) - mu) / sigma))
}

///|
/// 对数 Cauchy 分布的分位数函数：`exp(mu + sigma tan(pi (p - 1/2)))`。
/// `p` 必须落在 `[0, 1]`，端点分别取到 `0` 与 `+inf`。
pub fn log_cauchy_ppf(p : Double, mu : Double, sigma : Double) -> Double raise {
  _log_cauchy_check(sigma, "log_cauchy_ppf")
  if p < 0.0 || p > 1.0 {
    raise @core.OwlError::InvalidArgument(
      "log_cauchy_ppf: p must be inside [0, 1]",
    )
  }
  @math.exp(mu + sigma * @math.tan(_log_cauchy_pi * (p - 0.5)))
}

///|
/// 对数 Cauchy 分布的生存函数反函数 `isf(p) = ppf(1 - p)`：
/// `exp(mu - sigma tan(pi (p - 1/2)))`。`p` 必须落在 `[0, 1]`，端点分别取到
/// `+inf` 与 `0`。
pub fn log_cauchy_isf(p : Double, mu : Double, sigma : Double) -> Double raise {
  _log_cauchy_check(sigma, "log_cauchy_isf")
  if p < 0.0 || p > 1.0 {
    raise @core.OwlError::InvalidArgument(
      "log_cauchy_isf: p must be inside [0, 1]",
    )
  }
  @math.exp(mu - sigma * @math.tan(_log_cauchy_pi * (p - 0.5)))
}
