///|
/// 柯西分布 Cauchy(mu, sigma) 的密度与分布函数。覆盖 pdf / logpdf / cdf /
/// logcdf / ppf / sf / logsf / isf 八个入口。
///
/// 精度口径：
/// - `sigma > 0`；支撑为整个实轴；
/// - 记 `z = (x - mu) / sigma`：`z < 0` 时 `cdf = atan(-1/z) / pi`，`z >= 0` 时
///   `cdf = 1 - atan(1/z) / pi`（`z = 0` 由 `1/0 = inf`、`atan(inf) = pi/2` 自然给 `1/2`），
///   `sf` 取对称写法；两端都不做 `0.5 +- atan(z) / pi` 的相消，尾部相对误差不放大；
/// - `logcdf` / `logsf` 直接对已是相对准确的小量取对数；
/// - `logpdf = -ln(pi sigma) - log1p(z^2)`；
/// - `ppf(p) = mu + sigma tan(pi (p - 1/2))`、`isf(p) = mu - sigma tan(pi (p - 1/2))`，
///   `p -> 0` 与 `p -> 1` 两侧分别由 `tan` 的极点取到 `-inf` 与 `+inf`。

///|
/// `pi`。
let _cauchy_pi : Double = 3.141592653589793

///|
/// 参数校验：`sigma > 0`。
fn _cauchy_check(sigma : Double, name : String) -> Unit raise {
  if !(sigma > 0.0) {
    raise @core.OwlError::InvalidArgument("\{name}: sigma must be positive")
  }
}

///|
/// 标准柯西分布函数：`z < 0` 走 `atan(-1/z)` 一侧，否则走 `1 - atan(1/z)` 一侧。
fn _cauchy_cdf_z(z : Double) -> Double {
  if z < 0.0 {
    @math.atan(-1.0 / z) / _cauchy_pi
  } else {
    1.0 - @math.atan(1.0 / z) / _cauchy_pi
  }
}

///|
/// 标准柯西上尾概率：与 `_cauchy_cdf_z` 关于原点对称。
fn _cauchy_sf_z(z : Double) -> Double {
  if z < 0.0 {
    1.0 - @math.atan(-1.0 / z) / _cauchy_pi
  } else {
    @math.atan(1.0 / z) / _cauchy_pi
  }
}

///|
/// 柯西分布的密度函数：`1 / (pi sigma (1 + z^2))`。
pub fn cauchy_pdf(x : Double, mu : Double, sigma : Double) -> Double raise {
  _cauchy_check(sigma, "cauchy_pdf")
  let z = (x - mu) / sigma
  1.0 / (_cauchy_pi * sigma * (1.0 + z * z))
}

///|
/// 柯西分布的对数密度函数：`-ln(pi sigma) - log1p(z^2)`。
pub fn cauchy_logpdf(x : Double, mu : Double, sigma : Double) -> Double raise {
  _cauchy_check(sigma, "cauchy_logpdf")
  let z = (x - mu) / sigma
  -@math.ln(_cauchy_pi * sigma) - @maths.log1p(z * z)
}

///|
/// 柯西分布的分布函数。
pub fn cauchy_cdf(x : Double, mu : Double, sigma : Double) -> Double raise {
  _cauchy_check(sigma, "cauchy_cdf")
  _cauchy_cdf_z((x - mu) / sigma)
}

///|
/// 柯西分布的对数分布函数。
pub fn cauchy_logcdf(x : Double, mu : Double, sigma : Double) -> Double raise {
  _cauchy_check(sigma, "cauchy_logcdf")
  @math.ln(_cauchy_cdf_z((x - mu) / sigma))
}

///|
/// 柯西分布的上尾概率。
pub fn cauchy_sf(x : Double, mu : Double, sigma : Double) -> Double raise {
  _cauchy_check(sigma, "cauchy_sf")
  _cauchy_sf_z((x - mu) / sigma)
}

///|
/// 柯西分布的对数上尾概率。
pub fn cauchy_logsf(x : Double, mu : Double, sigma : Double) -> Double raise {
  _cauchy_check(sigma, "cauchy_logsf")
  @math.ln(_cauchy_sf_z((x - mu) / sigma))
}

///|
/// 柯西分布的分位数函数：`mu + sigma tan(pi (p - 1/2))`。
/// `p` 必须落在 `[0, 1]`，端点取到 `-inf` 与 `+inf`。
pub fn cauchy_ppf(p : Double, mu : Double, sigma : Double) -> Double raise {
  _cauchy_check(sigma, "cauchy_ppf")
  if p < 0.0 || p > 1.0 {
    raise @core.OwlError::InvalidArgument("cauchy_ppf: p must be inside [0, 1]")
  }
  if p == 0.0 {
    -1.0 / 0.0
  } else if p == 1.0 {
    1.0 / 0.0
  } else {
    mu + sigma * @math.tan(_cauchy_pi * (p - 0.5))
  }
}

///|
/// 柯西分布的生存函数反函数 `isf(p) = ppf(1 - p)`：`mu - sigma tan(pi (p - 1/2))`。
pub fn cauchy_isf(p : Double, mu : Double, sigma : Double) -> Double raise {
  _cauchy_check(sigma, "cauchy_isf")
  if p < 0.0 || p > 1.0 {
    raise @core.OwlError::InvalidArgument("cauchy_isf: p must be inside [0, 1]")
  }
  if p == 0.0 {
    1.0 / 0.0
  } else if p == 1.0 {
    -1.0 / 0.0
  } else {
    mu - sigma * @math.tan(_cauchy_pi * (p - 0.5))
  }
}
