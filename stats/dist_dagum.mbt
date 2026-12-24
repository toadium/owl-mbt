///|
/// Dagum 分布 Dagum(a, p)（又称 Burr III）的密度与分布函数。
/// 覆盖 pdf / logpdf / cdf / logcdf / ppf / sf / logsf / isf 八个入口。
///
/// 闭式（`a > 0`、`p > 0`；支撑 `x > 0`）：
/// - `cdf(x) = (1 + x^(-a))^(-p)`
/// - `pdf(x) = a p x^(-a p - 1) (1 + x^(-a))^(-(p + 1))`
///
/// 数值口径：
/// - 四个尾量共用 `logcdf = -p log1p(x^(-a))` 一个核：
///   `cdf = exp(logcdf)`、`sf = -expm1(logcdf)`、`logsf = log1mexp(logcdf)`，
///   **不写 `1 - cdf` 或 `1 - sf`**，上尾 `x -> +inf` 时的小量不丢有效位；
/// - `logpdf = ln a + ln p + (-a p - 1) ln x - (p + 1) log1p(x^(-a))`，再取一次 exp；
/// - `ppf(q) = expm1(-ln q / p)^(-1/a)`、`isf(q) = expm1(-log1p(-q) / p)^(-1/a)`，
///   两侧的 `expm1` 让端点 `ppf(0) = isf(1) = 0`、`ppf(1) = isf(0) = +inf` 自然落到闭式上。

///|
/// 把 `x` 夹到 `[0, +inf)`：支撑左端外按 `x -> 0+` 的左极限取端点值。
fn _dagum_clamp(x : Double) -> Double {
  if x < 0.0 {
    0.0
  } else {
    x
  }
}

///|
/// 参数校验：`a > 0` 且 `p > 0`。
fn _dagum_check(a : Double, p : Double, name : String) -> Unit raise {
  if !(a > 0.0) {
    raise @core.OwlError::InvalidArgument("\{name}: a must be positive")
  }
  if !(p > 0.0) {
    raise @core.OwlError::InvalidArgument("\{name}: p must be positive")
  }
}

///|
/// Dagum 分布的对数分布函数 `-p log1p(x^(-a))`，四个尾量共用。
fn _dagum_logcdf(xs : Double, a : Double, p : Double) -> Double {
  -p * @maths.log1p(@maths.pow(xs, -a))
}

///|
/// Dagum 分布的对数密度函数；`x <= 0` 时为 `-inf`。
pub fn dagum_logpdf(x : Double, a : Double, p : Double) -> Double raise {
  _dagum_check(a, p, "dagum_logpdf")
  let xs = _dagum_clamp(x)
  if xs == 0.0 {
    return -1.0 / 0.0
  }
  @math.ln(a) +
  @math.ln(p) +
  (-a * p - 1.0) * @math.ln(xs) -
  (p + 1.0) * @maths.log1p(@maths.pow(xs, -a))
}

///|
/// Dagum 分布的密度函数：由 `dagum_logpdf` 取指数。
pub fn dagum_pdf(x : Double, a : Double, p : Double) -> Double raise {
  @math.exp(dagum_logpdf(x, a, p))
}

///|
/// Dagum 分布的分布函数 `(1 + x^(-a))^(-p)`。
pub fn dagum_cdf(x : Double, a : Double, p : Double) -> Double raise {
  _dagum_check(a, p, "dagum_cdf")
  @math.exp(_dagum_logcdf(_dagum_clamp(x), a, p))
}

///|
/// Dagum 分布的对数分布函数。
pub fn dagum_logcdf(x : Double, a : Double, p : Double) -> Double raise {
  _dagum_check(a, p, "dagum_logcdf")
  _dagum_logcdf(_dagum_clamp(x), a, p)
}

///|
/// Dagum 分布的上尾概率 `-expm1(logcdf)`，不与 `cdf` 相减。
pub fn dagum_sf(x : Double, a : Double, p : Double) -> Double raise {
  _dagum_check(a, p, "dagum_sf")
  -@math.expm1(_dagum_logcdf(_dagum_clamp(x), a, p))
}

///|
/// Dagum 分布的对数上尾概率 `log1mexp(logcdf)`。
pub fn dagum_logsf(x : Double, a : Double, p : Double) -> Double raise {
  _dagum_check(a, p, "dagum_logsf")
  @maths.log1mexp(_dagum_logcdf(_dagum_clamp(x), a, p))
}

///|
/// Dagum 分布的分位函数：`expm1(-ln q / p)^(-1/a)`。
/// `q` 必须落在 `[0, 1]`；端点 `ppf(0) = 0`、`ppf(1) = +inf`。
pub fn dagum_ppf(q : Double, a : Double, p : Double) -> Double raise {
  _dagum_check(a, p, "dagum_ppf")
  if q < 0.0 || q > 1.0 {
    raise @core.OwlError::InvalidArgument("dagum_ppf: q must be inside [0, 1]")
  }
  @maths.pow(@maths.expm1(-@math.ln(q) / p), -1.0 / a)
}

///|
/// Dagum 分布的生存函数反函数：`expm1(-log1p(-q) / p)^(-1/a)`。
/// 端点 `isf(0) = +inf`、`isf(1) = 0`。
pub fn dagum_isf(q : Double, a : Double, p : Double) -> Double raise {
  _dagum_check(a, p, "dagum_isf")
  if q < 0.0 || q > 1.0 {
    raise @core.OwlError::InvalidArgument("dagum_isf: q must be inside [0, 1]")
  }
  @maths.pow(@maths.expm1(-@maths.log1p(-q) / p), -1.0 / a)
}
