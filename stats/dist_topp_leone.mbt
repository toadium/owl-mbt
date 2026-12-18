///|
/// Topp–Leone 分布 ToppLeone(a) 的密度与分布函数，支撑 `[0, 1]`。覆盖 pdf / logpdf / cdf /
/// logcdf / ppf / sf / logsf / isf 八个入口。
///
/// 精度口径：
/// - `a > 0`；记 `u = 1 - (1 - x)^2 = x (2 - x)`，则 `cdf = u^a`、`logcdf = a (ln x + ln(2 - x))`；
/// - `sf = -expm1(a log1p(-(1 - x)^2))`、`logsf = log1mexp(a log1p(-(1 - x)^2))`：上尾不写 `1 - cdf`，
///   `x -> 1` 时 `log1p` 的负小量经过 `expm1` 保精度；
/// - `logpdf = ln(2a) + (a - 1)(ln x + ln(2 - x)) + ln(1 - x)`，`x = 0` 且 `a = 1` 时
///   `(a - 1) * ln x` 会是 `0 * -inf`，故该端点单独成支；
/// - `ppf(p) = 1 - sqrt(1 - p^(1/a))` 收成 `-expm1(0.5 log1p(-p^(1/a)))`，
///   `isf(p)` 用 `(1 - p)^(1/a)`：`p -> 0` 一侧不丢有效位。

///|
/// 参数校验：`a > 0`。
fn _topp_leone_check(a : Double, name : String) -> Unit raise {
  if !(a > 0.0) {
    raise @core.OwlError::InvalidArgument("\{name}: a must be positive")
  }
}

///|
/// Topp–Leone 分布的密度函数，支撑外取 `0`。
pub fn topp_leone_pdf(x : Double, a : Double) -> Double raise {
  _topp_leone_check(a, "topp_leone_pdf")
  if x < 0.0 || x > 1.0 {
    return 0.0
  }
  2.0 * a * @maths.pow(x, a - 1.0) * (1.0 - x) * @maths.pow(2.0 - x, a - 1.0)
}

///|
/// Topp–Leone 分布的对数密度函数，支撑外取 `-inf`。
pub fn topp_leone_logpdf(x : Double, a : Double) -> Double raise {
  _topp_leone_check(a, "topp_leone_logpdf")
  if x < 0.0 || x > 1.0 {
    return -1.0 / 0.0
  }
  if x == 0.0 {
    // (a - 1) * ln 0 是 0 * -inf，退化支单独给值：a > 1 时密度为 0，a = 1 时为 2，
    // a < 1 时发散。
    return if a > 1.0 {
      -1.0 / 0.0
    } else if a == 1.0 {
      @math.ln(2.0)
    } else {
      1.0 / 0.0
    }
  }
  @math.ln(2.0 * a) +
  (a - 1.0) * (@math.ln(x) + @math.ln(2.0 - x)) +
  @maths.log1p(-x)
}

///|
/// Topp–Leone 分布的分布函数 `(x (2 - x))^a`。
pub fn topp_leone_cdf(x : Double, a : Double) -> Double raise {
  _topp_leone_check(a, "topp_leone_cdf")
  if x <= 0.0 {
    return 0.0
  }
  if x >= 1.0 {
    return 1.0
  }
  @maths.pow(x * (2.0 - x), a)
}

///|
/// Topp–Leone 分布的对数分布函数 `a (ln x + ln(2 - x))`。
pub fn topp_leone_logcdf(x : Double, a : Double) -> Double raise {
  _topp_leone_check(a, "topp_leone_logcdf")
  if x <= 0.0 {
    return -1.0 / 0.0
  }
  if x >= 1.0 {
    return 0.0
  }
  a * (@math.ln(x) + @math.ln(2.0 - x))
}

///|
/// Topp–Leone 分布的上尾概率 `1 - (x (2 - x))^a`，走 `expm1` 不相减。
pub fn topp_leone_sf(x : Double, a : Double) -> Double raise {
  _topp_leone_check(a, "topp_leone_sf")
  if x <= 0.0 {
    return 1.0
  }
  if x >= 1.0 {
    return 0.0
  }
  let t = 1.0 - x
  -@maths.expm1(a * @maths.log1p(-(t * t)))
}

///|
/// Topp–Leone 分布的对数上尾概率。
pub fn topp_leone_logsf(x : Double, a : Double) -> Double raise {
  _topp_leone_check(a, "topp_leone_logsf")
  if x <= 0.0 {
    return 0.0
  }
  if x >= 1.0 {
    return -1.0 / 0.0
  }
  let t = 1.0 - x
  @maths.log1mexp(a * @maths.log1p(-(t * t)))
}

///|
/// Topp–Leone 分布的分位数函数 `1 - sqrt(1 - p^(1/a))`。
/// `p` 必须落在 `[0, 1]`，端点自然取 `0` / `1`。
pub fn topp_leone_ppf(p : Double, a : Double) -> Double raise {
  _topp_leone_check(a, "topp_leone_ppf")
  if p < 0.0 || p > 1.0 {
    raise @core.OwlError::InvalidArgument(
      "topp_leone_ppf: p must be inside [0, 1]",
    )
  }
  if p == 0.0 {
    return 0.0
  }
  -@maths.expm1(0.5 * @maths.log1p(-@maths.pow(p, 1.0 / a)))
}

///|
/// Topp–Leone 分布的生存函数反函数 `ppf(1 - p)`，`(1 - p)^(1/a)` 走 `log1p`。
pub fn topp_leone_isf(p : Double, a : Double) -> Double raise {
  _topp_leone_check(a, "topp_leone_isf")
  if p < 0.0 || p > 1.0 {
    raise @core.OwlError::InvalidArgument(
      "topp_leone_isf: p must be inside [0, 1]",
    )
  }
  if p == 1.0 {
    return 0.0
  }
  -@maths.expm1(0.5 * @maths.log1p(-@math.exp(@maths.log1p(-p) / a)))
}
