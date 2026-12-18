///|
/// 半柯西分布 HalfCauchy(sigma) 的密度与分布函数，支撑 `x >= 0`。覆盖 pdf / logpdf /
/// cdf / logcdf / ppf / sf / logsf / isf 八个入口。
///
/// 精度口径：
/// - `sigma > 0`；支撑 `x >= 0`，`x < 0` 由 `_half_cauchy_clamp` 夹到 0；
/// - `cdf = 2 atan(x / sigma) / pi`；`sf = 2 atan(sigma / x) / pi`——上尾取**倒数**形式，
///   与 `cdf` 不共享 `1 - cdf` 的相消，`x -> +inf` 时相对误差不放大；
/// - `logcdf` / `logsf` 只在小角度的 `atan` 上取一次对数；
/// - `logpdf = ln(2 / (pi sigma)) - log1p((x / sigma)^2)`；
/// - `ppf(p) = sigma tan(pi p / 2)`、`isf(p) = sigma / tan(pi p / 2)`，两端由 `tan` 的极点
///   取到 `+inf`（`tan` 的浮点极点只到 1.6e16，故 `p = 1` / `p = 0` 显式返回无穷）。

///|
/// `pi`。
let _half_cauchy_pi : Double = 3.141592653589793

///|
/// `2 / pi`。
let _half_cauchy_two_over_pi : Double = 0.6366197723675814

///|
/// 把 `x` 夹到 `[0, +inf)`：支撑外取 `x = 0` 的右极限。
fn _half_cauchy_clamp(x : Double) -> Double {
  if x < 0.0 {
    0.0
  } else {
    x
  }
}

///|
/// 参数校验：`sigma > 0`。
fn _half_cauchy_check(sigma : Double, name : String) -> Unit raise {
  if !(sigma > 0.0) {
    raise @core.OwlError::InvalidArgument("\{name}: sigma must be positive")
  }
}

///|
/// 半柯西分布的密度函数：`2 / (pi sigma (1 + (x / sigma)^2))`。
pub fn half_cauchy_pdf(x : Double, sigma : Double) -> Double raise {
  _half_cauchy_check(sigma, "half_cauchy_pdf")
  let z = _half_cauchy_clamp(x) / sigma
  2.0 / (_half_cauchy_pi * sigma * (1.0 + z * z))
}

///|
/// 半柯西分布的对数密度函数：`ln(2 / (pi sigma)) - log1p((x / sigma)^2)`。
pub fn half_cauchy_logpdf(x : Double, sigma : Double) -> Double raise {
  _half_cauchy_check(sigma, "half_cauchy_logpdf")
  let z = _half_cauchy_clamp(x) / sigma
  @math.ln(2.0 / (_half_cauchy_pi * sigma)) - @maths.log1p(z * z)
}

///|
/// 半柯西分布的分布函数：`2 atan(x / sigma) / pi`。
pub fn half_cauchy_cdf(x : Double, sigma : Double) -> Double raise {
  _half_cauchy_check(sigma, "half_cauchy_cdf")
  let xs = _half_cauchy_clamp(x)
  if xs == 0.0 {
    0.0
  } else {
    _half_cauchy_two_over_pi * @math.atan(xs / sigma)
  }
}

///|
/// 半柯西分布的对数分布函数。
pub fn half_cauchy_logcdf(x : Double, sigma : Double) -> Double raise {
  _half_cauchy_check(sigma, "half_cauchy_logcdf")
  let xs = _half_cauchy_clamp(x)
  if xs == 0.0 {
    -1.0 / 0.0
  } else {
    @math.ln(_half_cauchy_two_over_pi * @math.atan(xs / sigma))
  }
}

///|
/// 半柯西分布的上尾概率：`2 atan(sigma / x) / pi`，取倒数形式而不与 `cdf` 相减。
pub fn half_cauchy_sf(x : Double, sigma : Double) -> Double raise {
  _half_cauchy_check(sigma, "half_cauchy_sf")
  let xs = _half_cauchy_clamp(x)
  if xs == 0.0 {
    1.0
  } else {
    _half_cauchy_two_over_pi * @math.atan(sigma / xs)
  }
}

///|
/// 半柯西分布的对数上尾概率。
pub fn half_cauchy_logsf(x : Double, sigma : Double) -> Double raise {
  _half_cauchy_check(sigma, "half_cauchy_logsf")
  let xs = _half_cauchy_clamp(x)
  if xs == 0.0 {
    0.0
  } else {
    @math.ln(_half_cauchy_two_over_pi * @math.atan(sigma / xs))
  }
}

///|
/// 半柯西分布的分位数函数：`sigma tan(pi p / 2)`。
/// `p` 必须落在 `[0, 1]`；`p = 1` 取 `+inf`。
pub fn half_cauchy_ppf(p : Double, sigma : Double) -> Double raise {
  _half_cauchy_check(sigma, "half_cauchy_ppf")
  if p < 0.0 || p > 1.0 {
    raise @core.OwlError::InvalidArgument(
      "half_cauchy_ppf: p must be inside [0, 1]",
    )
  }
  if p == 1.0 {
    1.0 / 0.0
  } else {
    sigma * @math.tan(0.5 * _half_cauchy_pi * p)
  }
}

///|
/// 半柯西分布的生存函数反函数 `isf(p) = ppf(1 - p)`：`sigma / tan(pi p / 2)`。
/// `p` 必须落在 `[0, 1]`；`p = 0` 取 `+inf`。
pub fn half_cauchy_isf(p : Double, sigma : Double) -> Double raise {
  _half_cauchy_check(sigma, "half_cauchy_isf")
  if p < 0.0 || p > 1.0 {
    raise @core.OwlError::InvalidArgument(
      "half_cauchy_isf: p must be inside [0, 1]",
    )
  }
  if p == 0.0 {
    1.0 / 0.0
  } else if p == 1.0 {
    0.0
  } else {
    sigma / @math.tan(0.5 * _half_cauchy_pi * p)
  }
}
