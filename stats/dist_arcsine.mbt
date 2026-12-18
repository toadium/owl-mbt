///|
/// 反正弦分布 Arcsine(a, b) 的密度与分布函数，支撑 `[a, b]`。覆盖 pdf / logpdf / cdf /
/// logcdf / ppf / sf / logsf / isf 八个入口。
///
/// 精度口径：
/// - `a < b`；密度按**开支撑** `(a, b)` 处理，两端不承诺取值（Beta(1/2, 1/2) 的密度在端点发散）；
/// - `cdf = 2 asin(sqrt((x - a) / (b - a))) / pi`、
///   `sf = 2 asin(sqrt((b - x) / (b - a))) / pi`——上尾取**换端**的同一形状，不写 `1 - cdf`，
///   两端附近都只在小角度上取 `asin`；
/// - `logpdf = -ln pi - (ln(x - a) + ln(b - x)) / 2`；
/// - `ppf(p) = a + (b - a) (1 - cos(pi p)) / 2`、`isf(p) = a + (b - a) (1 + cos(pi p)) / 2`：
///   用 `1 - cos` 而不是 `sin^2`，`p -> 0` 时左右两端都不丢有效位，端点自然取到 `a` / `b`。

///|
/// 参数校验：`a < b`。
fn _arcsine_check(a : Double, b : Double, name : String) -> Unit raise {
  if !(a < b) {
    raise @core.OwlError::InvalidArgument("\{name}: a must be smaller than b")
  }
}

///|
/// 反正弦分布的密度函数，开支撑外取 `0`。
pub fn arcsine_pdf(x : Double, a : Double, b : Double) -> Double raise {
  _arcsine_check(a, b, "arcsine_pdf")
  if x <= a || x >= b {
    return 0.0
  }
  1.0 / (3.141592653589793 * @maths.sqrt((x - a) * (b - x)))
}

///|
/// 反正弦分布的对数密度函数，开支撑外取 `-inf`。
pub fn arcsine_logpdf(x : Double, a : Double, b : Double) -> Double raise {
  _arcsine_check(a, b, "arcsine_logpdf")
  if x <= a || x >= b {
    return -1.0 / 0.0
  }
  -@math.ln(3.141592653589793) - 0.5 * (@math.ln(x - a) + @math.ln(b - x))
}

///|
/// 反正弦分布的分布函数 `2 asin(sqrt((x - a) / (b - a))) / pi`。
pub fn arcsine_cdf(x : Double, a : Double, b : Double) -> Double raise {
  _arcsine_check(a, b, "arcsine_cdf")
  if x <= a {
    return 0.0
  }
  if x >= b {
    return 1.0
  }
  0.6366197723675814 * @math.asin(@maths.sqrt((x - a) / (b - a)))
}

///|
/// 反正弦分布的对数分布函数。
pub fn arcsine_logcdf(x : Double, a : Double, b : Double) -> Double raise {
  _arcsine_check(a, b, "arcsine_logcdf")
  if x <= a {
    return -1.0 / 0.0
  }
  if x >= b {
    return 0.0
  }
  @math.ln(0.6366197723675814 * @math.asin(@maths.sqrt((x - a) / (b - a))))
}

///|
/// 反正弦分布的上尾概率 `2 asin(sqrt((b - x) / (b - a))) / pi`。
pub fn arcsine_sf(x : Double, a : Double, b : Double) -> Double raise {
  _arcsine_check(a, b, "arcsine_sf")
  if x <= a {
    return 1.0
  }
  if x >= b {
    return 0.0
  }
  0.6366197723675814 * @math.asin(@maths.sqrt((b - x) / (b - a)))
}

///|
/// 反正弦分布的对数上尾概率。
pub fn arcsine_logsf(x : Double, a : Double, b : Double) -> Double raise {
  _arcsine_check(a, b, "arcsine_logsf")
  if x <= a {
    return 0.0
  }
  if x >= b {
    return -1.0 / 0.0
  }
  @math.ln(0.6366197723675814 * @math.asin(@maths.sqrt((b - x) / (b - a))))
}

///|
/// 反正弦分布的分位数函数 `a + (b - a) (1 - cos(pi p)) / 2`。
/// `p` 必须落在 `[0, 1]`，端点自然取 `a` / `b`。
pub fn arcsine_ppf(p : Double, a : Double, b : Double) -> Double raise {
  _arcsine_check(a, b, "arcsine_ppf")
  if p < 0.0 || p > 1.0 {
    raise @core.OwlError::InvalidArgument(
      "arcsine_ppf: p must be inside [0, 1]",
    )
  }
  a + 0.5 * (b - a) * (1.0 - @math.cos(3.141592653589793 * p))
}

///|
/// 反正弦分布的生存函数反函数 `a + (b - a) (1 + cos(pi p)) / 2`。
pub fn arcsine_isf(p : Double, a : Double, b : Double) -> Double raise {
  _arcsine_check(a, b, "arcsine_isf")
  if p < 0.0 || p > 1.0 {
    raise @core.OwlError::InvalidArgument(
      "arcsine_isf: p must be inside [0, 1]",
    )
  }
  a + 0.5 * (b - a) * (1.0 + @math.cos(3.141592653589793 * p))
}
