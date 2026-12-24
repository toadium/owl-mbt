///|
/// Bates 分布 Bates(n, a, b)（`n` 个独立 U(a, b) 的均值）的密度与分布函数。
/// 覆盖 pdf / logpdf / cdf / logcdf / ppf / sf / logsf / isf 八个入口。
///
/// 分布的恒等式：若 `Z ~ IH(n)`（Irwin–Hall），则 `Y = a + (b - a) Z / n`
/// 服从 Bates(n, a, b)。八个入口全部经这条换算式委托给 `dist_irwin_hall.mbt`，
/// 本文件只承担参数校验与线性缩放，两条路径的数值逐位同源。
///
/// 口径：
/// - 支撑 `[a, b]`，密度在端点外为 0；
/// - `cdf(x) = IH_cdf(n (x - a) / (b - a), n)`，`pdf(x) = IH_pdf(·, n) · n / (b - a)`；
/// - `ppf(q) = a + (b - a) ppf_IH(q) / n`，`isf` 同式换 `isf_IH`（两条尾部走镜像，不相减）；
/// - `n` 必须是 ≥ 1 的整数、`b > a`，八个入口都做这两条校验（`raise`）。

///|
/// 参数校验：`n` 为 ≥ 1 的整数，且 `b > a`。
fn _bates_check(
  n : Double,
  a : Double,
  b : Double,
  name : String,
) -> Unit raise {
  if !(n >= 1.0) || n != n.floor() {
    raise @core.OwlError::InvalidArgument(
      "\{name}: n must be a positive integer",
    )
  }
  if !(b > a) {
    raise @core.OwlError::InvalidArgument("\{name}: b must be greater than a")
  }
}

///|
/// 标准化的自变量 `n (x - a) / (b - a)`，即 Bates 值在 `[0, n]` 上的像。
fn _bates_standard(x : Double, n : Double, a : Double, b : Double) -> Double {
  n * (x - a) / (b - a)
}

///|
/// Bates 分布的分布函数；支撑外取 0 / 1。
pub fn bates_cdf(
  x : Double,
  n : Double,
  a : Double,
  b : Double,
) -> Double raise {
  _bates_check(n, a, b, "bates_cdf")
  irwin_hall_cdf(_bates_standard(x, n, a, b), n)
}

///|
/// Bates 分布的对数分布函数；支撑左端外为 `-inf`。
pub fn bates_logcdf(
  x : Double,
  n : Double,
  a : Double,
  b : Double,
) -> Double raise {
  _bates_check(n, a, b, "bates_logcdf")
  irwin_hall_logcdf(_bates_standard(x, n, a, b), n)
}

///|
/// Bates 分布的生存函数；由 `Y` 的对称性直接走 Irwin–Hall 的上尾。
pub fn bates_sf(x : Double, n : Double, a : Double, b : Double) -> Double raise {
  _bates_check(n, a, b, "bates_sf")
  irwin_hall_sf(_bates_standard(x, n, a, b), n)
}

///|
/// Bates 分布的对数上尾概率；支撑右端外为 `-inf`。
pub fn bates_logsf(
  x : Double,
  n : Double,
  a : Double,
  b : Double,
) -> Double raise {
  _bates_check(n, a, b, "bates_logsf")
  irwin_hall_logsf(_bates_standard(x, n, a, b), n)
}

///|
/// Bates 分布的密度函数；支撑外为 0。
pub fn bates_pdf(
  x : Double,
  n : Double,
  a : Double,
  b : Double,
) -> Double raise {
  _bates_check(n, a, b, "bates_pdf")
  irwin_hall_pdf(_bates_standard(x, n, a, b), n) * n / (b - a)
}

///|
/// Bates 分布的对数密度函数；支撑外为 `-inf`。
pub fn bates_logpdf(
  x : Double,
  n : Double,
  a : Double,
  b : Double,
) -> Double raise {
  _bates_check(n, a, b, "bates_logpdf")
  irwin_hall_logpdf(_bates_standard(x, n, a, b), n) + @math.ln(n / (b - a))
}

///|
/// Bates 分布的分位函数；`q` 必须落在 `[0, 1]`，端点返回 `a` / `b`。
pub fn bates_ppf(
  q : Double,
  n : Double,
  a : Double,
  b : Double,
) -> Double raise {
  _bates_check(n, a, b, "bates_ppf")
  a + (b - a) * irwin_hall_ppf(q, n) / n
}

///|
/// Bates 分布的生存函数反函数；端点返回 `b` / `a`。
pub fn bates_isf(
  q : Double,
  n : Double,
  a : Double,
  b : Double,
) -> Double raise {
  _bates_check(n, a, b, "bates_isf")
  a + (b - a) * irwin_hall_isf(q, n) / n
}
