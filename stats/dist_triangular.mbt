///|
/// 三角分布 Triangular(a, b, c) 的密度与分布函数。移植自 owl 的 ox_triangular 一节，
/// 覆盖 pdf / logpdf / cdf / logcdf / ppf / sf / logsf / isf 八个入口；
/// 采样仍是 `dist.mbt` 里的 `triangular_rvs`。
///
/// 精度口径：
/// - 下界 `a`、上界 `b`、众数 `c` 满足 `a < b` 且 `a <= c <= b`，支撑区间为闭区间 `[a, b]`；
/// - `c = a`（左退化）与 `c = b`（右退化）是合法参数，两个分支各自只走一条除法，
///   不做"宽 = 0"的兜底判断——那些分支在 `a <= c <= b` 下不可达；
/// - `cdf` / `sf` 两侧各自闭式，`sf` 不做 `1 - cdf` 的相减；
/// - `ppf` / `isf` 是二次式反解，`p` 落在 `[0, 1]` 时端点精确取到 `a` / `b`。

///|
/// 参数校验：`a < b` 且 `a <= c <= b`。
fn _triangular_check(
  a : Double,
  b : Double,
  c : Double,
  name : String,
) -> Unit raise {
  if !(b > a) {
    raise @core.OwlError::InvalidArgument("\{name}: b must be greater than a")
  }
  if c < a || c > b {
    raise @core.OwlError::InvalidArgument("\{name}: c must be inside [a, b]")
  }
}

///|
/// 三角分布 Triangular(a, b, c) 的密度函数；支撑区间外为 0。
pub fn triangular_pdf(
  x : Double,
  a : Double,
  b : Double,
  c : Double,
) -> Double raise {
  _triangular_check(a, b, c, "triangular_pdf")
  if x < a || x > b {
    return 0.0
  }
  let w = b - a
  if x <= c {
    if c > a {
      return 2.0 * (x - a) / (w * (c - a))
    }
    // c = a：只有 x = a 落在这里，密度取右支在 a 处的极限。
    return 2.0 / w
  }
  // x > c 且 x <= b 蕴含 c < b，分母恒正。
  2.0 * (b - x) / (w * (b - c))
}

///|
/// 三角分布 Triangular(a, b, c) 的对数密度函数；支撑区间外为 `-inf`。
pub fn triangular_logpdf(
  x : Double,
  a : Double,
  b : Double,
  c : Double,
) -> Double raise {
  let d = triangular_pdf(x, a, b, c)
  if d <= 0.0 {
    return -1.0 / 0.0
  }
  @math.ln(d)
}

///|
/// 三角分布 Triangular(a, b, c) 的分布函数。
pub fn triangular_cdf(
  x : Double,
  a : Double,
  b : Double,
  c : Double,
) -> Double raise {
  _triangular_check(a, b, c, "triangular_cdf")
  if x <= a {
    return 0.0
  }
  if x >= b {
    return 1.0
  }
  let w = b - a
  if x <= c {
    let u = x - a
    u * u / (w * (c - a))
  } else {
    let u = b - x
    1.0 - u * u / (w * (b - c))
  }
}

///|
/// 三角分布 Triangular(a, b, c) 的对数分布函数；`x <= a` 时返回 `-inf`。
pub fn triangular_logcdf(
  x : Double,
  a : Double,
  b : Double,
  c : Double,
) -> Double raise {
  _triangular_check(a, b, c, "triangular_logcdf")
  if x <= a {
    return -1.0 / 0.0
  }
  if x >= b {
    return 0.0
  }
  let w = b - a
  if x <= c {
    let u = x - a
    @math.ln(u * u / (w * (c - a)))
  } else {
    let u = b - x
    @maths.log1p(-u * u / (w * (b - c)))
  }
}

///|
/// 三角分布 Triangular(a, b, c) 的上尾概率 `1 - cdf`；按右支直接计算，不与 `cdf` 相减。
pub fn triangular_sf(
  x : Double,
  a : Double,
  b : Double,
  c : Double,
) -> Double raise {
  _triangular_check(a, b, c, "triangular_sf")
  if x <= a {
    return 1.0
  }
  if x >= b {
    return 0.0
  }
  let w = b - a
  if x <= c {
    let u = x - a
    1.0 - u * u / (w * (c - a))
  } else {
    let u = b - x
    u * u / (w * (b - c))
  }
}

///|
/// 三角分布 Triangular(a, b, c) 的对数上尾概率；`x >= b` 时返回 `-inf`。
pub fn triangular_logsf(
  x : Double,
  a : Double,
  b : Double,
  c : Double,
) -> Double raise {
  _triangular_check(a, b, c, "triangular_logsf")
  if x <= a {
    return 0.0
  }
  if x >= b {
    return -1.0 / 0.0
  }
  let w = b - a
  if x <= c {
    let u = x - a
    @maths.log1p(-u * u / (w * (c - a)))
  } else {
    let u = b - x
    @math.ln(u * u / (w * (b - c)))
  }
}

///|
/// 三角分布 Triangular(a, b, c) 的分位数函数：左半 `a + sqrt(p w (c - a))`、
/// 右半 `b - sqrt((1 - p) w (b - c))`。分界点是 `p = (c - a) / w`。
pub fn triangular_ppf(
  p : Double,
  a : Double,
  b : Double,
  c : Double,
) -> Double raise {
  _triangular_check(a, b, c, "triangular_ppf")
  if p < 0.0 || p > 1.0 {
    raise @core.OwlError::InvalidArgument(
      "triangular_ppf: p must be inside [0, 1]",
    )
  }
  let w = b - a
  if p <= (c - a) / w {
    a + @maths.sqrt(p * w * (c - a))
  } else {
    b - @maths.sqrt((1.0 - p) * w * (b - c))
  }
}

///|
/// 三角分布的生存函数反函数 `isf(p) = ppf(1 - p)`：左半 `a + sqrt((1 - p) w (c - a))`、
/// 右半 `b - sqrt(p w (b - c))`。分界点是 `p = (b - c) / w`。
pub fn triangular_isf(
  p : Double,
  a : Double,
  b : Double,
  c : Double,
) -> Double raise {
  _triangular_check(a, b, c, "triangular_isf")
  if p < 0.0 || p > 1.0 {
    raise @core.OwlError::InvalidArgument(
      "triangular_isf: p must be inside [0, 1]",
    )
  }
  let w = b - a
  if p >= (b - c) / w {
    a + @maths.sqrt((1.0 - p) * w * (c - a))
  } else {
    b - @maths.sqrt(p * w * (b - c))
  }
}
